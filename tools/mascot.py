#!/usr/bin/env python3
"""Draws the mascot: a round, soft, made-up creature whose tail writes a mark.

Its fur takes the circle's colour, and its tail has one pale ring for each circle. The tail writes four marks:

  ask     a question mark, in orchid                     Think first
  found   an exclamation mark, in green                  It worked
  again   a loop with an arrow, in orange                Not yet. Try again, differently
  pass    an arrow with a red saga seed at its end       Explain and pass on

The shape of the tail carries the meaning, and the colour is a second cue. Orchid is used for nothing else: no circle,
area or feedback has it, so the question mark stands apart on every fur. The arrow keeps the circle's colour.

It is drawn in the flat cartoon style of the two leads, Wen and Adi, as they are at Stages 1 and 2: big glossy eyes, an
open smile, a firm outline, and one step of shade on the side away from the light, which comes from the upper left.

tools/pages.py writes one picture for each mark and each circle into shared/mascot/. A page shows them with alt="",
because the words beside them say the same.
"""
import math

from look import CIRCLES, LOOK

INK = LOOK['edge']
CREAM = '#fff4dc'
RED = '#e23b3b'
BLUSH = '#ff7d95'
MOUTH = '#8d2438'   # the inside of an open smile
TONGUE = '#ff8fa0'
ASK = '#c046e2'     # the tail at "Think first": orchid, which nothing else in the colour code uses
GOOD = '#3fbf83'    # the tail at "It worked"
RETRY = '#ff9a3d'   # the tail at "Not yet. Try again, differently"
MARKS = ('ask', 'found', 'again', 'pass')
WIDE, HIGH = 240, 230
LINE = 6            # the outline of the body, ears, paws and feet


def f(v):
    return f'{v:.1f}'.rstrip('0').rstrip('.')


def shade(colour):
    """One step darker, leaning a little to violet: the shaded side of the fur."""
    r, g, b = (int(colour[i:i + 2], 16) for i in (1, 3, 5))
    return '#%02x%02x%02x' % (round(r * .88), round(g * .83), round(b * .91))


def lune(cx, cy, rx, ry, dx, dy, colour):
    """The shaded edge of an oval: the part of it that the same oval, moved by (dx, dy), does not cover."""
    ux, uy = dx / rx, dy / ry
    phi, alpha = math.atan2(uy, ux), math.acos(math.hypot(ux, uy) / 2)

    def on(a):
        return cx + rx * math.cos(a), cy + ry * math.sin(a)
    (x0, y0), (x1, y1) = on(phi + alpha), on(phi - alpha)
    return (f'<path d="M{f(x0)} {f(y0)} A{f(rx)} {f(ry)} 0 1 1 {f(x1)} {f(y1)} '
            f'A{f(rx)} {f(ry)} 0 0 0 {f(x0)} {f(y0)} Z" fill="{colour}"/>')


def oval(cx, cy, rx, ry, fur, rot=0, dx=-5, dy=-11):
    """A furry oval with its shaded edge and its outline. (dx, dy) points at the light, and sets how wide the shade is."""
    turn = f' transform="rotate({rot} {f(cx)} {f(cy)})"' if rot else ''
    if rot:                                  # the shade stays on the lower right when the oval is turned
        a = math.radians(-rot)
        dx, dy = dx * math.cos(a) - dy * math.sin(a), dx * math.sin(a) + dy * math.cos(a)
    return (f'<g{turn}><ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(rx)}" ry="{f(ry)}" fill="{fur}"/>'
            + lune(cx, cy, rx, ry, dx, dy, shade(fur))
            + f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(rx)}" ry="{f(ry)}" fill="none" stroke="{INK}" stroke-width="{LINE}"/></g>')


def paw(x, y, fur, rot=0, rx=14, ry=12):
    return oval(x, y, rx, ry, fur, rot=rot, dx=-2.5, dy=-4.5)


def eye(x, y, look):
    """One dark, glossy oval with a spark of light. It has no white and no rim, so it can never look like glasses."""
    x += look[0]
    y += look[1]
    return (f'<ellipse cx="{f(x)}" cy="{f(y)}" rx="9.3" ry="12.8" fill="{INK}"/>'
            f'<circle cx="{f(x + 2.8)}" cy="{f(y - 5)}" r="3.4" fill="#fff"/>'
            f'<circle cx="{f(x - 2.8)}" cy="{f(y + 5.6)}" r="1.5" fill="#fff" opacity=".7"/>')


def smile(cx, y, half, deep):
    """An open smile, dark inside, with a tongue."""
    k = half * .55
    return (f'<path d="M{f(cx - half)} {f(y)} Q{f(cx)} {f(y + half * .34)} {f(cx + half)} {f(y)} '
            f'C{f(cx + half)} {f(y + deep * .62)} {f(cx + k)} {f(y + deep)} {f(cx)} {f(y + deep)} '
            f'C{f(cx - k)} {f(y + deep)} {f(cx - half)} {f(y + deep * .62)} {f(cx - half)} {f(y)} Z" '
            f'fill="{MOUTH}" stroke="{INK}" stroke-width="3.4" stroke-linejoin="round"/>'
            f'<path d="M{f(cx - half * .66)} {f(y + deep * .68)} '
            f'C{f(cx - half * .36)} {f(y + deep * .44)} {f(cx + half * .36)} {f(y + deep * .44)} {f(cx + half * .66)} {f(y + deep * .68)} '
            f'C{f(cx + half * .46)} {f(y + deep * .9)} {f(cx + half * .24)} {f(y + deep * .93)} {f(cx)} {f(y + deep * .93)} '
            f'C{f(cx - half * .24)} {f(y + deep * .93)} {f(cx - half * .46)} {f(y + deep * .9)} {f(cx - half * .66)} {f(y + deep * .68)} Z" '
            f'fill="{TONGUE}"/>')


def mouth(mark, cx, y):
    """Each mark has its own mouth, so that the face agrees with the tail."""
    if mark == 'found':                      # the widest smile
        return smile(cx, y, 15.5, 21)
    if mark == 'pass':                       # a smile
        return smile(cx, y, 13.5, 17.5)
    if mark == 'again':                      # a sure, closed grin
        return (f'<path d="M{f(cx - 10.5)} {f(y + 1.5)} Q{f(cx)} {f(y + 12.5)} {f(cx + 10.5)} {f(y + 1.5)}" fill="none" '
                f'stroke="{INK}" stroke-width="4" stroke-linecap="round"/>')
    # ask: a small round mouth, as when you wonder
    return f'<ellipse cx="{f(cx + .5)}" cy="{f(y + 6.5)}" rx="5.4" ry="6.4" fill="{MOUTH}" stroke="{INK}" stroke-width="3.2"/>'


def face(mark, cx, y, gap=23):
    """The eyes, the blush, the red dot nose and the mouth. y is the height of the eyes."""
    look = {'ask': (1.6, -2.4), 'found': (0, -.6), 'pass': (2.4, -1), 'again': (.6, -1.8)}[mark]
    return (eye(cx - gap, y, look) + eye(cx + gap, y, look)
            + f'<ellipse cx="{f(cx - gap - 14.5)}" cy="{f(y + 22)}" rx="9.5" ry="5.8" fill="{BLUSH}" opacity=".6"/>'
            + f'<ellipse cx="{f(cx + gap + 14.5)}" cy="{f(y + 22)}" rx="9.5" ry="5.8" fill="{BLUSH}" opacity=".6"/>'
            + f'<circle cx="{f(cx)}" cy="{f(y + 14.5)}" r="5.2" fill="{RED}"/>'
            + f'<circle cx="{f(cx + 1.6)}" cy="{f(y + 12.8)}" r="1.6" fill="#fff" opacity=".9"/>'
            + mouth(mark, cx, y + 22.5))


def seed(x, y, r=13, rot=-18):
    """A red saga seed, with a faint line of light."""
    return (f'<g transform="rotate({rot} {x} {y})">'
            f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{f(r * .86)}" fill="{RED}" stroke="{INK}" stroke-width="4"/>'
            f'<path d="M{f(x - r * .45)} {f(y - r * .1)} Q{x} {f(y - r * .62)} {f(x + r * .45)} {f(y - r * .1)}" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" opacity=".75"/>'
            f'</g>')


def arrowhead(end, t, length, half):
    """An arrowhead that starts where a tail ends. end is that point, and t is the direction the tail is going in."""
    (x, y), (tx, ty) = end, t
    nx, ny = -ty, tx
    pts = [(x + tx * length, y + ty * length), (x + nx * half, y + ny * half), (x - nx * half, y - ny * half)]
    return 'M' + ' L'.join(f'{f(px)} {f(py)}' for px, py in pts) + ' Z'


def rings(d, n):
    """n pale rings near the end of a tail drawn along path d: one ring for each circle."""
    band, gap, margin = 3.0, 3.4, 4.0
    start = 100 - margin - n * band - (n - 1) * gap
    dash = [0, start] + [band, gap] * (n - 1) + [band, 100]
    return (f'<path d="{d}" pathLength="100" fill="none" stroke="{CREAM}" stroke-width="15" '
            f'stroke-dasharray="{" ".join(f"{v:g}" for v in dash)}"/>')


def tail(mark, colour, n):
    """Every stroke is drawn first in ink and then in colour, so that the parts join without a seam."""
    heads = []
    if mark == 'found':
        lines = ['M120 104 C121 78 119 52 121 20']
        ringed = lines[0]
    elif mark == 'again':
        cx, cy, r = 120, 50, 26
        a0, a1 = math.radians(20), math.radians(290)
        p0 = (cx + r * math.cos(a0), cy + r * math.sin(a0))
        p1 = (cx + r * math.cos(a1), cy + r * math.sin(a1))
        arc = f'M{f(p0[0])} {f(p0[1])} A{r} {r} 0 1 1 {f(p1[0])} {f(p1[1])}'
        lines = ['M120 104 L120 78', arc]
        heads = [arrowhead(p1, (-math.sin(a1), math.cos(a1)), 19, 16.5)]
        ringed = arc
    elif mark == 'pass':
        lines = ['M120 104 C120 74 124 46 152 46 L160 46']
        heads = [arrowhead((160, 46), (1, 0), 22, 17.5)]
        ringed = lines[0]
    else:
        lines = ['M120 104 C120 84 152 76 154 50 C156 22 122 6 96 18 C82 25 76 36 76 48']
        ringed = lines[0]
    o = []
    for d in lines:
        o.append(f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="25" stroke-linecap="round" stroke-linejoin="round"/>')
    for d in heads:
        o.append(f'<path d="{d}" fill="{INK}" stroke="{INK}" stroke-width="10" stroke-linejoin="round"/>')
    for d in lines:
        o.append(f'<path d="{d}" fill="none" stroke="{colour}" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/>')
    for d in heads:
        o.append(f'<path d="{d}" fill="{colour}"/>')
    o.append(rings(ringed, n))
    if mark == 'pass':                       # the seed it hands on sits at the end of the arrow
        o.append(seed(200, 46))
    return ''.join(o)


def body(mark, fur, n):
    o = [tail(mark, {'ask': ASK, 'found': GOOD, 'again': RETRY}.get(mark, fur), n)]
    for x in (77, 163):                      # small ears
        o.append(f'<circle cx="{x}" cy="106" r="14" fill="{fur}" stroke="{INK}" stroke-width="{LINE}"/><circle cx="{x}" cy="107" r="6" fill="{CREAM}"/>')
    for x in (95, 145):                      # feet
        o.append(oval(x, 214, 18, 10.5, fur, dx=-2, dy=-4))
    if mark == 'ask':                        # while it wonders, one arm rests behind the body
        o.append(paw(187, 172, fur, -20))
    o.append(oval(120, 153, 67, 62.5, fur, dx=-6, dy=-13))
    # the cream face, shaped like a heart
    o.append(f'<path d="M120 116 C110 101 78 102 70 128 C62 154 79 193 120 193 C161 193 178 154 170 128 C162 102 130 101 120 116 Z" fill="{CREAM}"/>')
    if mark == 'pass':                       # one arm reaches out, towards the seed
        o.append(paw(55, 172, fur, 25) + paw(193, 158, fur, -22, rx=17, ry=11.5))
    elif mark == 'found':                    # both arms up
        o.append(paw(52, 134, fur, -40) + paw(188, 134, fur, 40))
    elif mark == 'again':                    # one arm up
        o.append(paw(55, 172, fur, 25) + paw(188, 134, fur, 40))
    else:
        o.append(paw(55, 168, fur, 25))
    o.append(face(mark, 120, 144))
    return ''.join(o)


def svg(mark, circle):
    """One picture. circle is 1 to 6."""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {WIDE} {HIGH}">'
            f'{body(mark, CIRCLES[circle - 1]["colour"], circle)}</svg>\n')


def pictures():
    """Every picture, by its path below the top folder."""
    return {f'shared/mascot/{mark}-{c}.svg': svg(mark, c) for mark in MARKS for c in range(1, len(CIRCLES) + 1)}
