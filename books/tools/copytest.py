"""What would a photocopy in black and white keep of each page? An imitation, not a real copier.

    python books/tools/copytest.py                    every PDF in books/out
    python books/tools/copytest.py books/out/huat-stages-9-10-activities.pdf ...

A page is drawn in grey at 300 dots to the inch. Two copies are imitated:
    a copy:               blur by 1.1 dots, then every dot becomes black or white at mid grey
    a copy of that copy:  blur the first copy by 1.4 dots, then black or white again
For each run of words the program counts the dots of ink on the page, and how many of them each copy keeps.
A run that keeps under half of its ink in the first copy is a fault, and the program ends with 1.
A run that keeps half in the first copy and under 45 in 100 in the second is listed as thin, by page, with the
number of such runs on the page in brackets.

The settings are guesses, and they lean towards a pale copy: every stroke gets a little thinner at each copy, and a
real machine may thicken strokes. So this finds what is at risk. It does not say what a real machine will do.
The running head of a page is left out: on a book page it is pale on purpose. The foot is measured, because it
names the book, the edition and the page.
Pictures, lines and tints are not measured. Look at those in a copy yourself.

It needs PyMuPDF, numpy and Pillow, which the build does not need: pip install pymupdf numpy pillow
"""
import glob
import os
import sys

import numpy as np
import pymupdf
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'out')
DOTS = 300
SCALE = DOTS / 72
HEAD = 50                     # points from the top of a page: above this is the running head
FAULT, THIN = 0.5, 0.45


def black(image, blur):
    """The image after one copy: True where a dot is black."""
    return np.asarray(image.filter(ImageFilter.GaussianBlur(blur)), dtype=np.uint8) < 128


def runs(page):
    """Each run of words in the body of a page: (words, size, share kept in a copy, share kept in a copy of it)."""
    pix = page.get_pixmap(dpi=DOTS, colorspace=pymupdf.csGRAY, alpha=False)
    image = Image.frombuffer('L', (pix.width, pix.height), pix.samples, 'raw', 'L', pix.stride, 1)
    grey = np.asarray(image, dtype=np.uint8)
    first = black(image, 1.1)
    second = black(Image.fromarray(np.where(first, 0, 255).astype(np.uint8)), 1.4)
    height, width = grey.shape
    for block in page.get_text('dict')['blocks']:
        for line in block.get('lines', []):
            for span in line['spans']:
                words = span['text'].strip()
                x0, y0, x1, y1 = span['bbox']
                if not words or y0 < HEAD:
                    continue
                if len(words) == 1 and not words.isdigit():      # a lone full stop or comma
                    continue
                left, top = max(0, int(x0 * SCALE) - 1), max(0, int(y0 * SCALE) - 1)
                right, bottom = min(width, int(x1 * SCALE) + 2), min(height, int(y1 * SCALE) + 2)
                if right <= left or bottom <= top:
                    continue
                part = grey[top:bottom, left:right]
                ground = int(np.median(part))
                if ground >= 128:                                # dark words on a light ground
                    ink = part < min(200, ground - 35)
                    kept1 = first[top:bottom, left:right] & (part < ground - 20)
                    kept2 = second[top:bottom, left:right]
                else:                                            # light words on a dark ground
                    ink = part > max(160, ground + 35)
                    kept1, kept2 = ~first[top:bottom, left:right], ~second[top:bottom, left:right]
                dots = int(ink.sum())
                if dots >= 25:
                    yield words, span['size'], float(kept1.sum()) / dots, float(kept2.sum()) / dots


def main(paths):
    paths = paths or sorted(glob.glob(os.path.join(OUT, '*.pdf')))
    if not paths:
        sys.exit('No PDF to read. Build the books first: python books/tools/build.py')
    measured = faults = thin_runs = 0
    for path in paths:
        document = pymupdf.open(path)
        lost, thin = [], {}
        for number, page in enumerate(document, 1):
            for words, size, kept1, kept2 in runs(page):
                measured += 1
                if kept1 < FAULT:
                    lost.append('  page %d, %.1f points, keeps %d in 100: %s' % (number, size, round(kept1 * 100), words[:60]))
                elif kept2 < THIN:
                    thin[number] = thin.get(number, 0) + 1
        faults += len(lost)
        thin_runs += sum(thin.values())
        name = os.path.basename(path)
        if lost:
            print('%s: %d runs of words would be lost in a copy' % (name, len(lost)))
            print('\n'.join(lost))
        if thin:
            print('%s: thin in a copy of a copy on page %s' % (name, ', '.join('%d (%d)' % (n, thin[n]) for n in sorted(thin))))
        if not lost and not thin:
            print('%s: every run of words holds in both copies' % name)
    print('%d runs of words measured in %d files. Lost in a copy: %d. Thin in a copy of a copy: %d.' % (measured, len(paths), faults, thin_runs))
    sys.exit(1 if faults else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
