#!/usr/bin/env python3
"""Builds the books as PDF files, from the mission folders and books/typeset.

    python3 books/tools/build.py                 build every book into books/out/
    python3 books/tools/build.py stages-1-2      build one volume of Stages 1 to 6
    python3 books/tools/build.py upper           build every book for Stages 7 to 12
    python3 books/tools/build.py --check         build, then check every page (see books/tools/check.py)

The books, and where each comes from:
  books/stages-N-M/<kind>.typ   a volume for one circle of two stages: textbook, activities, guide, solutions
  books/stages-N-M/trial-<mission>.typ   the trial pack for one mission: sheets that a mentor fills in and sends back
  books/areas/<area>.typ        a textbook for one area, for Stages 7 to 12
  books/start-here.typ          the entry page: one page that says which file is which. It is made last, and only by
                                a build of everything, because it prints page numbers and page counts of every book

Up to Stage 6 a volume has all four books, and its books point only to each other. From Stage 7 a volume has no
textbook of its own: its Activities book, Teaching guide and Solutions book point into the area textbooks, and the area
textbooks point back. So the books for Stages 7 to 12 are built as one group, and naming any one of them builds them all.

What it reads:
  books/gen/<mission>.json   what each mission page says and the numbers its sums give (written by books/tools/outline.js)
  shared/look.js             the colour code, the same list that the site uses
  <mission>/book.typ         the pages that only the books have
  books/ideas/homes.json     the one page that teaches each idea (see books/typeset/ideas.typ)
  books/private/             the solutions, which are not in the repository; a solutions book is skipped without them
  books/pictures/            the pictures; a page draws a labelled frame for one that is not here

It needs Typst 0.15 (the typst command, or the Python package of that name), segno for the square codes, pypdf to count
the pages of each file for the entry page, and the fonts that books/tools/get-fonts.sh fetches. Page numbers in one book that point into another are filled in by building again
until none of them moves.
"""
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
BOOKS = ROOT / 'books'
GEN = BOOKS / 'gen'
OUT = BOOKS / 'out'
FONTS = BOOKS / 'typeset' / 'fonts'
PICTURES = BOOKS / 'pictures'
SITE = 'https://computing.sg/huat/'
KINDS = ['textbook', 'activities', 'guide', 'solutions']
# The entry page. Its name starts with a digit, so that a list of the files by name shows it first.
ENTRY = {'src': BOOKS / 'start-here.typ', 'out': OUT / 'huat-0-start-here.pdf'}
VIEWS = ['start', 'meet', 'think-first', 'three-ways', 'build-and-break', 'twist', 'explain', 'evidence', 'mentor']

sys.path.insert(0, str(ROOT / 'tools'))
import look  # noqa: E402  the site's own reader of shared/look.js


def write_if_changed(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists() or path.read_text(encoding='utf-8') != text:
        path.write_text(text, encoding='utf-8')


def write_look():
    """The colour code for print: shared/look.js, and the few colours that the site keeps in its style sheet."""
    css = (ROOT / 'shared' / 'style.css').read_text(encoding='utf-8')
    first = re.search(r':root\s*\{(.*?)\}', css, re.S).group(1)
    names = ['ink', 'muted', 'line', 'soft', 'hero', 'pen', 'ok-bg', 'ok-ink', 'retry-bg', 'retry-ink', 'mentor']
    found = {n: re.search(r'--' + re.escape(n) + r':\s*(#[0-9a-fA-F]{6})', first) for n in names}
    missing = [n for n, m in found.items() if not m]
    if missing:
        raise SystemExit('shared/style.css: cannot find the colours ' + ', '.join(missing))
    data = dict(look.LOOK)
    data['css'] = {n: m.group(1) for n, m in found.items()}
    # the address that a square code opens is written in words beside it, for a screen reader
    data['site'] = SITE
    write_if_changed(GEN / 'look.json', json.dumps(data, indent=1, ensure_ascii=False) + '\n')


def missions():
    return sorted(p.parent.name for p in ROOT.glob('*/mission.js'))


def write_codes():
    """A square code for every step of every mission. A book page shows one where the site does what paper cannot."""
    import segno
    for name in missions():
        for view in VIEWS:
            address = SITE + name + '/' + ('' if view == 'start' else '#' + view)
            qr = segno.make(address, error='m', micro=False)
            rows = [''.join('1' if cell else '0' for cell in row) for row in qr.matrix]
            n = len(rows)
            # one path of unit squares, so the file is small and prints sharply
            d = ''.join(f'M{x} {y}h1v1h-1z' for y, row in enumerate(rows) for x, cell in enumerate(row) if cell == '1')
            svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {n} {n}" shape-rendering="crispEdges"><path fill="#16213f" d="{d}"/></svg>\n'
            write_if_changed(GEN / 'codes' / f'{name}--{view}.svg', svg)


def inputs_for(refs):
    """What every build is told: the page numbers that the books give each other, and which pictures are here.
    A page that asks for a picture that is not here yet draws a frame that says what the picture will show."""
    have = sorted(str(p.relative_to(PICTURES)).replace('\\', '/') for p in PICTURES.rglob('*') if p.suffix in ('.png', '.jpg', '.svg')) if PICTURES.is_dir() else []
    return {'refs': json.dumps(refs), 'pictures': json.dumps(have)}


def volumes():
    """The volumes that go by circle: a folder named after its two stages, with at least one book in it."""
    found = [p.name for p in BOOKS.iterdir() if p.is_dir() and re.fullmatch(r'stages-\d+-\d+', p.name) and any((p / f'{k}.typ').exists() for k in KINDS)]
    return sorted(found, key=lambda v: int(v.split('-')[1]))


def areas():
    """The textbooks that go by area, for Stages 7 to 12: books/areas/<area>.typ."""
    return sorted(p.stem for p in (BOOKS / 'areas').glob('*.typ')) if (BOOKS / 'areas').is_dir() else []


def is_upper(vol):
    return int(vol.split('-')[1]) >= 7


def books_of(vol, private, quiet=False):
    """The books of one volume. A book's id names it everywhere; its space is the name that its page numbers are kept under."""
    out = []
    for kind in KINDS:
        src = BOOKS / vol / f'{kind}.typ'
        if not src.exists():
            continue
        if kind == 'solutions' and not private:
            if not quiet:
                print(f'{vol}: no books/private folder here, so the solutions book is skipped')
            continue
        out.append({'id': f'{vol}-{kind}', 'space': kind, 'src': src, 'out': OUT / f'huat-{vol}-{kind}.pdf'})
    # A trial pack for one mission: the sheets that a mentor fills in. It reads the page numbers of its volume's books,
    # and gives none of its own, so it is built last and has no marks to collect.
    for src in sorted((BOOKS / vol).glob('trial-*.typ')):
        out.append({'id': f'{vol}-{src.stem}', 'space': src.stem, 'src': src, 'out': OUT / f'huat-{src.stem}.pdf', 'pack': True})
    return out


def area_book(name):
    return {'id': f'{name}-textbook', 'space': name, 'src': BOOKS / 'areas' / f'{name}.typ', 'out': OUT / f'huat-{name}-textbook.pdf'}


def groups(args, private):
    """The books to build, in groups whose page numbers point to each other."""
    lower = [v for v in volumes() if not is_upper(v)]
    upper = [v for v in volumes() if is_upper(v)]
    unknown = [a for a in args if a != 'upper' and a not in lower + upper + areas()]
    if unknown:
        raise SystemExit('No such volume or area textbook: ' + ', '.join(unknown))
    out = [(v, books_of(v, private)) for v in lower if not args or v in args]
    if (upper or areas()) and (not args or any(a not in lower for a in args)):
        out.append(('Stages 7 to 12', [b for v in upper for b in books_of(v, private)] + [area_book(a) for a in areas()]))
    return out


def have_cli():
    return shutil.which('typst') is not None


def compile_one(src, out, inputs):
    """One book as a PDF. Uses the typst command where there is one, and the Python package otherwise."""
    out.parent.mkdir(parents=True, exist_ok=True)
    if have_cli():
        cmd = ['typst', 'compile', '--root', str(ROOT), '--font-path', str(FONTS), '--ignore-system-fonts']
        for k, v in inputs.items():
            cmd += ['--input', f'{k}={v}']
        subprocess.run(cmd + [str(src), str(out)], check=True)
        return
    import typst
    typst.compile(str(src), output=str(out), root=str(ROOT), font_paths=[str(FONTS)], ignore_system_fonts=True, sys_inputs=inputs)


def query(src, label, inputs):
    """Every mark with this label in a book, in page order."""
    if have_cli():
        cmd = ['typst', 'query', '--root', str(ROOT), '--font-path', str(FONTS), '--ignore-system-fonts', '--field', 'value']
        for k, v in inputs.items():
            cmd += ['--input', f'{k}={v}']
        return json.loads(subprocess.run(cmd + [str(src), label], check=True, capture_output=True, text=True).stdout)
    import typst
    return json.loads(typst.query(str(src), label, field='value', root=str(ROOT), font_paths=[str(FONTS)], ignore_system_fonts=True, sys_inputs=inputs))


def query_refs(src, inputs):
    """The page of every place that another book may point to: {key: page}."""
    refs = {}
    for v in query(src, '<ref>', inputs):
        refs.setdefault(v['key'], v['page'])
    return refs


def query_secrets(src, inputs):
    """The pages of a learner's book that must not give away a mission's twist, as sheets counted from the cover."""
    at = {}
    for v in query(src, '<ref>', inputs):
        at.setdefault(v['key'], v['at'])
    out = []
    for s in query(src, '<secret>', inputs):
        for end in ('first', 'last'):
            if s[end] not in at:
                raise SystemExit(f'{src.relative_to(ROOT)}: the secret of {s["mission"]} names the page mark {s[end]}, which is not in this book')
        out.append({'mission': s['mission'], 'words': s['words'], 'first': at[s['first']], 'last': at[s['last']]})
    return out


def check_spreads(src, inputs):
    """A pair of pages that face each other starts on a left-hand page, which has an even number.
    A stop box stands on a right-hand page, which has an odd number, so that the answer is over the leaf."""
    rel = src.relative_to(ROOT)
    faults = [f'{rel}: "{v["what"]}" must start on a left-hand page, and it is on page {v["page"]}. Add or take away a page before it.'
              for v in query(src, '<left>', inputs) if v['page'] % 2]
    faults += [f'{rel}: {v["what"]} must stand on a right-hand page, so that its answer is over the leaf, and it is on page {v["page"]}. '
               'Add or take away a page before it.'
               for v in query(src, '<right>', inputs) if v['page'] % 2 == 0]
    return faults


def merged(name, books, per):
    """The page numbers of a group, as {space: {key: page}}. Two books can share a space, so each mark needs its own name."""
    refs, owner = {}, {}
    for b in books:
        for key, page in per.get(b['id'], {}).items():
            if key in refs.setdefault(b['space'], {}):
                raise SystemExit(f'{name}: the page mark {key} is in two books, {owner[b["space"], key]} and {b["id"]}. Give each mark its own name.')
            refs[b['space']][key] = page
            owner[b['space'], key] = b['id']
    return refs


def settle(name, books):
    """Builds a group until no page number moves: the first run finds the pages, and the next ones print them."""
    per = {}
    for run in range(6):
        before = json.dumps(merged(name, books, per), sort_keys=True)
        for b in books:
            if b.get('pack'):
                continue
            per[b['id']] = query_refs(b['src'], inputs_for(merged(name, books, per)))
        if json.dumps(merged(name, books, per), sort_keys=True) == before:
            return merged(name, books, per)
    raise SystemExit(f'{name}: the page numbers that the books give each other did not settle')


def build_entry(refs_by_group, private):
    """The entry page: one page that says which file is which (books/start-here.typ). It prints page numbers from every
    group of books, and the number of pages in each file, so it is built after all of them."""
    try:
        from pypdf import PdfReader
    except ImportError:
        raise SystemExit('The entry page needs the Python package pypdf, to count the pages of each file.')
    # A page mark names one page of one book. Every mark starts with the short name of its mission, so the marks of
    # all the groups fit in one list. The build stops if two groups use one name.
    refs, owner = {}, {}
    for name, group in refs_by_group.items():
        for space, marks in group.items():
            for key, page in marks.items():
                if key in refs.setdefault(space, {}):
                    raise SystemExit(f'The page mark {key} is in two groups of books, {owner[space, key]} and {name}. Give each mark its own name.')
                refs[space][key] = page
                owner[space, key] = name
    books = [b for v in volumes() for b in books_of(v, private, quiet=True)] + [area_book(a) for a in areas()]
    files = {b['out'].name: len(PdfReader(str(b['out'])).pages) for b in books if b['out'].exists()}
    inputs = inputs_for(refs)
    inputs['files'] = json.dumps(files, sort_keys=True)
    compile_one(ENTRY['src'], ENTRY['out'], inputs)
    return ENTRY['out']


def check_ideas(found, private):
    """One home for each idea. found is {book id: its idea marks, in page order} for the books built now.
    The marks of the other books are remembered in books/gen/ideas.json, so that one volume can be built alone."""
    homes = json.loads((BOOKS / 'ideas' / 'homes.json').read_text(encoding='utf-8'))
    cache = GEN / 'ideas.json'
    known = json.loads(cache.read_text(encoding='utf-8')) if cache.exists() else {}
    known.update(found)
    here = {b['id'] for v in volumes() for b in books_of(v, True, quiet=True) if not b.get('pack')} | {area_book(a)['id'] for a in areas()}
    known = {k: v for k, v in known.items() if k in here}
    write_if_changed(cache, json.dumps(known, indent=1, sort_keys=True, ensure_ascii=False) + '\n')
    faults, notes, taught = [], [], {}
    for book in sorted(known):
        for i, mark in enumerate(known[book]):
            if mark['kind'] != 'teach':
                continue
            key, h = mark['idea'], homes.get(mark['idea'])
            if h is None:
                faults.append(f'{book}, sheet {mark["at"]}: teaches {key}, which books/ideas/homes.json does not list')
            elif key in taught:
                faults.append(f'{key} is taught twice: in {taught[key][0]} and in {book} (sheet {mark["at"]}). An idea has one home, and a later page leans on it.')
            elif h['home'] != book:
                faults.append(f'{book}, sheet {mark["at"]}: teaches {key}, and homes.json says that its home is {h["home"]}')
            elif h['stage'] != mark['stage']:
                faults.append(f'{book}, sheet {mark["at"]}: teaches {key} at Stage {mark["stage"]}, and homes.json says Stage {h["stage"]}')
            taught.setdefault(key, (book, i))
    for key, h in homes.items():
        if h['home'] == 'outside' or key in taught:
            continue
        if h['home'] in known:
            faults.append(f'homes.json says that {key} is taught in {h["home"]}, and no page of that book has its mark')
        elif h['home'] in here:
            notes.append(f'{key}: its home, {h["home"]}, has not been built here yet, so it was not checked')
        else:
            faults.append(f'homes.json gives {key} the home {h["home"]}, and there is no such book')
    for book in sorted(found):
        for i, mark in enumerate(found[book]):
            if mark['kind'] != 'lean':
                continue
            key, h = mark['idea'], homes.get(mark['idea'])
            if h is None:
                faults.append(f'{book}, sheet {mark["at"]}: leans on {key}, which books/ideas/homes.json does not list')
            elif h['stage'] > mark['stage']:
                faults.append(f'{book}, sheet {mark["at"]}: leans at Stage {mark["stage"]} on {key}, which is first taught at Stage {h["stage"]}')
            elif h['home'] == book and (key not in taught or taught[key][1] > i):
                faults.append(f'{book}, sheet {mark["at"]}: leans on {key} before the page of this book that teaches it')
    for n in notes:
        print('  note  ' + n)
    if faults:
        for f in faults:
            print('  FAULT ' + f)
        raise SystemExit(1)
    teaches = sum(1 for marks in found.values() for mk in marks if mk['kind'] == 'teach')
    leans = sum(1 for marks in found.values() for mk in marks if mk['kind'] == 'lean')
    print(f'Ideas: {teaches} taught and {leans} leaned on in the books built now. Each has one home.')


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    if not FONTS.exists() or not any(FONTS.glob('*.ttf')):
        raise SystemExit('The fonts are not here yet. Run: sh books/tools/get-fonts.sh')
    for name in missions():
        if not (GEN / f'{name}.json').exists():
            raise SystemExit(f'books/gen/{name}.json is missing. Run: node books/tools/outline.js')
    write_look()
    write_codes()
    private = (BOOKS / 'private').is_dir()
    made, secrets, found, spreads, refs_by_group = [], {}, {}, [], {}
    for name, books in groups(args, private):
        refs = settle(name, books)
        refs_by_group[name] = refs
        for b in books:
            inputs = inputs_for(refs)
            compile_one(b['src'], b['out'], inputs)
            made.append(b['out'])
            print('Built', b['out'].relative_to(ROOT))
            if b.get('pack'):
                continue
            secrets[b['out'].name] = query_secrets(b['src'], inputs)
            found[b['id']] = query(b['src'], '<idea>', inputs)
            spreads += check_spreads(b['src'], inputs)
    if spreads:
        # every book is built first, so that the pages can be looked at
        raise SystemExit('\n'.join(spreads))
    check_ideas(found, private)
    if not args:
        made.append(build_entry(refs_by_group, private))
        print('Built', made[-1].relative_to(ROOT))
    elif ENTRY['out'].exists():
        print(f'  note  {ENTRY["out"].name} was not built again. It prints page numbers of every book, so build everything to bring it up to date.')
    if '--check' in sys.argv:
        import check
        check.run(made, secrets)


if __name__ == '__main__':
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    main()
