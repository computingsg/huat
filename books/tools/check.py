#!/usr/bin/env python3
"""Checks every page of the built books. Run it through:  python3 books/tools/build.py --check

A fault ends with 1:
  a page that is not A4, or that has no words on it;
  a font that is not embedded, or that is not one of the three families that the books use;
  a long dash, the word Grade before a number, a straight apostrophe outside a program, or a page number that was not filled in;
  a word of a mission's twist on a learner's page that comes before the twist is told, or on the book's first pages.
A note does not: a picture that is still to be drawn, and a textbook page with more words than its stage allows.
The words that count are the main text and its headings: text at the book's main size or larger. Labels inside a
drawing, the running head and foot, and the words that stand in for a missing picture are smaller, and are left out.

It reads the PDF files, so it checks what a reader will get. It needs the Python package pypdf.
"""
import re
import sys
from pathlib import Path

A4 = (595.28, 841.89)                      # points
FAMILIES = ('SourceSans3', 'BricolageGrotesque', 'SourceCodePro')
CODE = 'SourceCodePro'                     # programs and fingerprints are set in this family
# How many words a textbook page may hold: (what to aim for, the most before a note).
WORDS = {'stages-1-2': (50, 80), 'stages-3-4': (100, 140), 'stages-5-6': (150, 200)}
# An area textbook, for Stages 7 to 12, holds three parts in one book. Part 1, for Stages 7 and 8, is set in 12 points.
# Parts 2 and 3 are set in 11 points and hold more words on a page. So its limit goes by the size of each page's own text.
AREA_WORDS = ((11.5, (220, 300)), (0, (300, 380)))
HEAD, FOOT = 68, 62                        # points from the top and from the bottom that hold the running head and foot
FAULTS = [
    (re.compile('[\u2014\u2013]'), 'a long dash'),
    (re.compile(r'\bGrades? \d'), 'the word Grade before a number: say Stage'),
    (re.compile(r'\bpage \?|\bp\. \?|\bpages \? '), 'a page number that was not filled in'),
]
# A title or a head that is given as a string keeps a straight apostrophe, because only markup gets the curly one.
# A program may have one, so this fault is looked for in the words that are not set in the family for code.
APOSTROPHE = (re.compile(r"[A-Za-z]'[A-Za-z]"), 'a straight apostrophe: write ’ in the string')
PICTURE = re.compile(r'\bPicture: ')


def page_text(page):
    """The words on a page, the same without its programs, and each run of its text away from the running head and
    foot, with its size in points."""
    whole, prose, runs = [], [], []
    height = float(page.mediabox.height)

    def visit(text, cm, tm, font, size):
        if not text.strip():
            return
        y = tm[4] * cm[1] + tm[5] * cm[3] + cm[5]      # where the text sits, in points from the bottom
        whole.append(text)
        if CODE not in str((font or {}).get('/BaseFont', '')):
            prose.append(text)
        if FOOT < y < height - HEAD:
            runs.append((text, float(size)))

    page.extract_text(visitor_text=visit)
    return ' '.join(whole), ' '.join(prose), runs


def main_size(pages):
    """The size that most of a book's letters are set in."""
    letters = {}
    for _, runs in pages:
        for text, size in runs:
            letters[round(size, 1)] = letters.get(round(size, 1), 0) + len(text.strip())
    return max(letters, key=letters.get) if letters else 0


def fonts_of(page):
    out = {}
    fonts = (page.get('/Resources') or {}).get('/Font') or {}
    for f in fonts.values():
        f = f.get_object()
        d = f['/DescendantFonts'][0].get_object().get('/FontDescriptor') if '/DescendantFonts' in f else f.get('/FontDescriptor')
        d = d.get_object() if d is not None else {}
        out[str(f.get('/BaseFont')).lstrip('/').split('+')[-1]] = any(k in d for k in ('/FontFile', '/FontFile2', '/FontFile3'))
    return out


def limits_for(vol, size):
    """How many words a textbook page of this book may hold, when its own text is set in this size."""
    if vol in WORDS:
        return WORDS[vol]
    if vol.startswith('stages-'):
        return None
    return next(limits for least, limits in AREA_WORDS if size >= least)


def count_words(runs, least):
    """Words in the main text. A lone V is the mark for scissors, which is a drawing and not a word."""
    text = ' '.join(t for t, size in runs if size >= least)
    return len([w for w in re.findall(r"[A-Za-z][A-Za-z'’]*", text) if w != 'V'])


def check_book(path, secrets):
    from pypdf import PdfReader
    faults, notes = [], []
    reader = PdfReader(str(path))
    pack = re.match(r'huat-trial-(.+)\.pdf$', path.name)   # a trial pack is named after its mission
    m = re.match(r'huat-(.+)-(textbook|activities|guide|solutions)\.pdf$', path.name)
    vol, kind = (pack.group(1), 'trial') if pack else (m.group(1), m.group(2))
    texts = []
    for n, page in enumerate(reader.pages, 1):
        w, h = float(page.mediabox.width), float(page.mediabox.height)
        if abs(w - A4[0]) > 0.5 or abs(h - A4[1]) > 0.5:
            faults.append(f'page {n} is {w:.0f} by {h:.0f} points, not A4')
        for name, embedded in fonts_of(page).items():
            if not embedded:
                faults.append(f'page {n}: the font {name} is not embedded')
            if not name.startswith(FAMILIES):
                faults.append(f'page {n}: the font {name} is not one of the books’ two families, so a letter was missing from them')
        whole, prose, runs = page_text(page)
        texts.append((whole, runs))
        if not whole.strip():
            faults.append(f'page {n} has no words on it')
        for (pattern, why), where in [(f, whole) for f in FAULTS] + [(APOSTROPHE, prose)]:
            found = pattern.search(where)
            if found:
                faults.append(f'page {n}: {why}, near “{where[max(0, found.start() - 30):found.end() + 30].strip()}”')
    # the twist of a mission stays a secret on the learner's pages before it is told. The cover and the first pages of the
    # book come before every mission, so they keep every mission's secret too.
    front = min((s['first'] for s in secrets), default=1) - 1
    for s in secrets:
        words = re.compile(r'\b(' + '|'.join(re.escape(w) for w in s['words']) + r')\b', re.I)
        for n in [*range(1, front + 1), *range(s['first'], s['last'] + 1)]:
            found = words.search(texts[n - 1][0])
            if found:
                faults.append(f'page {n} says “{found.group(0)}”, which gives away the twist of {s["mission"]} before it is told')
    pictures = [n for n, (whole, _) in enumerate(texts, 1) if PICTURE.search(whole)]
    if pictures:
        notes.append(f'{len(pictures)} picture(s) still to draw, on page(s) ' + ', '.join(map(str, pictures)))
    if kind == 'textbook' and vol in WORDS:
        aim, most = WORDS[vol]
        least = main_size(texts[2:]) * 0.85
        counts = [(n, count_words(runs, least)) for n, (_, runs) in enumerate(texts, 1)][2:]   # not the cover or the page behind it
        over = [(n, c) for n, c in counts if c > most]
        mean = sum(c for _, c in counts) / max(len(counts), 1)
        notes.append(f'words on a page: {mean:.0f} on average, {max(c for _, c in counts)} at most (aim for about {aim}, and no more than {most})')
        if over:
            notes.append('more than ' + str(most) + ' words on page(s) ' + ', '.join(f'{n} ({c})' for n, c in over))
    elif kind == 'textbook' and not vol.startswith('stages-'):
        # an area textbook: each page is held to the limit of the size that its own text is set in
        rows = []
        for n, (_, runs) in list(enumerate(texts, 1))[2:]:
            size = main_size([(None, runs)])
            aim, most = limits_for(vol, size)
            rows.append((n, count_words(runs, size * 0.85), size, aim, most))
        for least, (aim, most) in AREA_WORDS:
            group = [r for r in rows if (r[3], r[4]) == (aim, most)]
            if group:
                which = f'{least:g} points or more' if least else 'a smaller size'
                mean = sum(r[1] for r in group) / len(group)
                notes.append(f'words on a page set in {which}: {mean:.0f} on average, {max(r[1] for r in group)} at most (aim for about {aim}, and no more than {most})')
        over = [r for r in rows if r[1] > r[4]]
        if over:
            notes.append('too many words on page(s) ' + ', '.join(f'{n} ({c}, where {most} is the most)' for n, c, _, _, most in over))
    return len(reader.pages), faults, notes


def run(made, secrets=None):
    try:
        import pypdf  # noqa: F401
    except ImportError:
        raise SystemExit('The check needs the Python package pypdf.')
    secrets = secrets or {}
    bad = 0
    for path in made:
        pages, faults, notes = check_book(Path(path), secrets.get(Path(path).name, []))
        print(f'{Path(path).name}: {pages} pages. ' + ('No faults.' if not faults else f'{len(faults)} fault(s).'))
        for f in faults:
            print('  FAULT ' + f)
        for n in notes:
            print('  note  ' + n)
        bad += len(faults)
    if bad:
        raise SystemExit(1)


if __name__ == '__main__':
    run([Path(a) for a in sys.argv[1:]])
