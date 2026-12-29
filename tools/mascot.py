#!/usr/bin/env python3
"""Draws the mascot: a round, soft, made-up creature whose tail writes a mark.

Its fur takes the circle's colour, and its tail has one pale ring for each circle. The tail writes four marks:

  ask     a question mark, in orchid                     Think first
  found   an exclamation mark, in green                  It worked
  again   a loop with an arrow, in orange                Not yet. Try again, differently
  pass    an arrow with a red saga seed at its end       Explain and pass on

The shape of the tail carries the meaning, and the colour is a second cue. Orchid is used for nothing else: no circle,
area or feedback has it, so the question mark stands apart on every fur. The arrow keeps the circle's colour.
tools/pages.py writes one picture for each mark and each circle into shared/mascot/. A page shows them with alt="",
because the words beside them say the same.
"""
import math

from look import CIRCLES, LOOK

INK = LOOK['edge']
CREAM = '#fff4dc'
RED = '#e23b3b'
BLUSH = '#ff7d95'
ASK = '#c046e2'     # the tail at "Think first": orchid, which nothing else in the colour code uses
GOOD = '#3fbf83'    # the tail at "It worked"
RETRY = '#ff9a3d'   # the tail at "Not yet. Try again, differently"
MARKS = ('ask', 'found', 'again', 'pass')
WIDE, HIGH = 240, 230


def f(v):
    return f'{v:.1f}'.rstrip('0').rstrip('.')


def eye(x, y, look):
    x += look[0]
    y += look[1]
    return (f'<ellipse cx="{f(x)}" cy="{f(y)}" rx="6.6" ry="8.6" fill="{INK}"/>'
            f'<circle cx="{f(x + 2.2)}" cy="{f(y - 3.2)}" r="2.7" fill="#fff"/>'
            f'<circle cx="{f(x - 2.2)}" cy="{f(y + 3.4)}" r="1.3" fill="#fff" opacity=".8"/>')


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
    for x in (80, 160):                      # small ears
        o.append(f'<circle cx="{x}" cy="104" r="12.5" fill="{fur}" stroke="{INK}" stroke-width="5"/><circle cx="{x}" cy="105" r="5" fill="{CREAM}"/>')
    for x in (94, 146):                      # feet
        o.append(f'<ellipse cx="{x}" cy="209" rx="17" ry="9.5" fill="{fur}" stroke="{INK}" stroke-width="5"/>')
    o.append(f'<ellipse cx="120" cy="154" rx="68" ry="59" fill="{fur}" stroke="{INK}" stroke-width="5"/>')
    o.append(f'<path d="M120 131 C108 114 72 122 74 150 C76 173 104 188 120 188 C136 188 164 173 166 150 C168 122 132 114 120 131 Z" fill="{CREAM}"/>')

    def arm(x, y, rot, rx=12):
        return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="9" fill="{fur}" stroke="{INK}" stroke-width="5" transform="rotate({rot} {x} {y})"/>'
    if mark == 'pass':
        o.append(arm(58, 172, 28) + arm(190, 160, -22, 16))
    elif mark == 'found':
        o.append(arm(52, 138, -48) + arm(188, 138, 48))
    elif mark == 'again':
        o.append(arm(58, 172, 28) + arm(188, 140, 48))
    else:
        o.append(arm(58, 172, 28) + arm(182, 172, -28))
    look = {'ask': (1.5, -2.5), 'found': (0, -1), 'pass': (2.6, -2.4), 'again': (0.8, -3)}[mark]
    o.append(eye(98, 148, look) + eye(142, 148, look))
    o.append(f'<ellipse cx="84" cy="164" rx="8.5" ry="5" fill="{BLUSH}" opacity=".6"/><ellipse cx="156" cy="164" rx="8.5" ry="5" fill="{BLUSH}" opacity=".6"/>')
    o.append(f'<circle cx="120" cy="158" r="5.4" fill="{RED}"/><circle cx="121.7" cy="156.3" r="1.6" fill="#fff" opacity=".85"/>')
    if mark == 'found':
        o.append(f'<path d="M111 167 Q120 182 129 167 Z" fill="{INK}" stroke="{INK}" stroke-width="3.5" stroke-linejoin="round"/>')
    elif mark == 'again':
        o.append(f'<path d="M111.5 167.5 Q120 176 128.5 167.5" fill="none" stroke="{INK}" stroke-width="3.6" stroke-linecap="round"/>')
    else:
        o.append(f'<path d="M111 167 Q115.5 173 120 167 Q124.5 173 129 167" fill="none" stroke="{INK}" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/>')
    return ''.join(o)


def svg(mark, circle):
    """One picture. circle is 1 to 6."""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {WIDE} {HIGH}">'
            f'{body(mark, CIRCLES[circle - 1]["colour"], circle)}</svg>\n')


def pictures():
    """Every picture, by its path below the top folder."""
    return {f'shared/mascot/{mark}-{c}.svg': svg(mark, c) for mark in MARKS for c in range(1, len(CIRCLES) + 1)}
