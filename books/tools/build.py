#!/usr/bin/env python3
"""Builds the books as PDF files, from the mission folders and books/typeset.

    python3 books/tools/build.py                 build every book of every volume into books/out/
    python3 books/tools/build.py stages-1-2      build one volume
    python3 books/tools/build.py --check         build, then check every page (see books/tools/check.py)

What it reads:
  books/gen/<mission>.json   what each mission page says and the numbers its sums give (written by books/tools/outline.js)
  shared/look.js             the colour code, the same list that the site uses
  <mission>/book.typ         the pages that only the books have
  books/private/             the solutions, which are not in the repository; a volume's solutions book is skipped without them
  books/pictures/            the pictures; a page draws a labelled frame for one that is not here

It needs Typst 0.15 (the typst command, or the Python package of that name), segno for the square codes, and the fonts
that books/tools/get-fonts.sh fetches. Page numbers in one book that point into another are filled in by building twice.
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
    return sorted(p.name for p in BOOKS.iterdir() if p.is_dir() and (p / 'textbook.typ').exists())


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


def build_volume(vol, private, secrets):
    made = []
    kinds = [k for k in KINDS if (BOOKS / vol / f'{k}.typ').exists()]
    if not private and 'solutions' in kinds:
        kinds.remove('solutions')
        print(f'{vol}: no books/private folder here, so the solutions book is skipped')
    refs = {}
    # Twice, or three times if a page number moved: the first run finds the pages, the next ones print them.
    for run in range(3):
        before = json.dumps(refs, sort_keys=True)
        for kind in kinds:
            src = BOOKS / vol / f'{kind}.typ'
            refs[kind] = query_refs(src, inputs_for(refs))
        if json.dumps(refs, sort_keys=True) == before:
            break
    else:
        raise SystemExit(f'{vol}: the page numbers that the books give each other did not settle')
    for kind in kinds:
        out = OUT / f'huat-{vol}-{kind}.pdf'
        compile_one(BOOKS / vol / f'{kind}.typ', out, inputs_for(refs))
        made.append(out)
        secrets[out.name] = query_secrets(BOOKS / vol / f'{kind}.typ', inputs_for(refs))
        print('Built', out.relative_to(ROOT))
    return made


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
    made, secrets = [], {}
    for vol in (args or volumes()):
        made += build_volume(vol, private, secrets)
    if '--check' in sys.argv:
        import check
        check.run(made, secrets)


if __name__ == '__main__':
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    main()
