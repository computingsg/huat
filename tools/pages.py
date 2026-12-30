#!/usr/bin/env python3
"""Writes each mission's page, the mascot's pictures, and four blocks of the front page: the guard, the missions, the six steps
and Mebi's four tails.

Run it after adding a mission, or after changing a title, the policy or the colour code:  python3 tools/pages.py
To see whether anything it writes is out of date, without changing a file:               python3 tools/pages.py --check
"""
import html
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from look import AREAS, CIRCLES, LOOK, circle_of, icon  # noqa: E402
import mascot  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent

# What a page may load, enforced by the browser. Anything not listed is refused, so a page cannot run a script typed into
# it or fetched from elsewhere. Keep scripts in files: an inline <script> or onclick="" will not run.
# cloudflareinsights.com is the visitor count that Cloudflare adds to every page of computing.sg.
POLICY = {
    'default-src': "'none'",
    'script-src': "'self' https://static.cloudflareinsights.com",
    'style-src': "'self' 'unsafe-inline'",
    'font-src': "'self'",
    'img-src': "'self' data:",
    'connect-src': "'self' https://cloudflareinsights.com",
    'base-uri': "'none'",
    'form-action': "'none'",
}

# folder, stage, usual age, hours, title, areas, and one line for the front page, search engines and link previews.
# A mission's page and its card on the front page are written once its mission.js exists.
MISSIONS = [
    ('scissors-paper-stone', 1, 7, 8, 'Scissors paper stone', 'Quantum · AI',
     'Can you guess my next move? Tally a partner’s throws, find the pattern and make a paper chart that guesses. Then try to guess a die.'),
    ('roll-a-passphrase', 4, 10, 10, 'Roll a passphrase', 'Cybersecurity · Quantum · Informatics · AI',
     'Can a person pick numbers that nobody can guess? Test yourself against a die, let dice choose the words, and show someone in your family how to roll a passphrase.'),
    ('second-hand-sale', 5, 11, 10, 'The second-hand sale', 'Financial literacy · Web3 · Informatics',
     'Run a sale of outgrown books, toys and uniforms, with fair prices and a record that every seller can check.'),
    ('study-helper', 8, 14, 15, 'The study helper', 'AI · Informatics · Cybersecurity',
     'Build a helper that quizzes you on your own notes. Measure how often it is wrong, try to hijack it, and decide what it can be trusted with.'),
    ('a-draw-anyone-can-check', 9, 15, 20, 'A draw anyone can check', 'Cybersecurity · Web3 · Quantum · Informatics',
     'Work out a family’s chances in a school ballot from the published numbers. Then build a small draw that nobody has to take on trust.'),
    ('harvest-now-decrypt-later', 11, 17, 20, 'Harvest now, decrypt later', 'Quantum · Cybersecurity · Web3',
     'Someone can copy encrypted data today and read it years later. Learn the mathematics, list where you and one keeper of records rely on cryptography, and write a dated plan to move.'),
]

# The six steps of every mission, as the front page lists them. The keys match the icons in shared/look.js.
STEPS = [
    ('meet', 'Meet', 'Find the person the work is for, and ask what they need.'),
    ('think-first', 'Think first', 'Try it alone, before any help or any tool.'),
    ('three-ways', 'Three ways', 'Sketch three ways to do it. Then choose one.'),
    ('build-and-break', 'Build and break', 'Make it, test it, and try to break it.'),
    ('twist', 'The twist', 'Something changes, and the plan has to change too.'),
    ('explain', 'Explain and pass on', 'Say it aloud, hand it on, and name what to make better next.'),
]

# Mebi's four tails, as the front page explains them, in the order a learner meets them. tools/mascot.py draws the marks.
# The front page shows all four in one fur colour, so that only the tail differs.
TAILS = [
    ('ask', 'Think first', 'A question mark. You try on your own, before any help.'),
    ('again', 'Not yet', 'A loop. Some of your evidence is still to come.'),
    ('found', 'Done', 'An exclamation mark. All of your evidence is in.'),
    ('pass', 'Explain and pass on', 'An arrow with a red saga seed. You hand your work on.'),
]
TAILS_CIRCLE = 4


def guard(up):
    policy = '; '.join(f'{k} {v}' for k, v in POLICY.items())
    return '\n'.join([
        '<!-- guard: written by tools/pages.py -->',
        f'<meta http-equiv="Content-Security-Policy" content="{policy}">',
        f'<link rel="stylesheet" href="{up}shared/fonts/fonts.css">',
        '<!-- /guard -->'])


def mission_page(folder, stage, age, hours, title, areas, line):
    t, d = html.escape(title), html.escape(line, quote=True)
    c = circle_of(stage)
    colour = CIRCLES[c - 1]['colour']
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{t} · Stage {stage} mission</title>
<meta name="description" content="{d}">
<meta name="robots" content="noindex">
{guard('../')}
<link rel="stylesheet" href="../shared/style.css">
<link rel="icon" type="image/svg+xml" href="../shared/mascot/ask-{c}.svg">
</head>
<body data-stage="{stage}" data-circle="{c}" style="--c:{colour}">
<a class="skip" href="#main">Skip to the mission</a>
<nav class="steps" aria-label="Steps of the mission"><div class="wrap"><ol id="steps"></ol></div></nav>
<main id="main" class="wrap" tabindex="-1"><noscript><p>This page needs JavaScript to show the mission.</p></noscript></main>
<footer class="foot"><div class="wrap">
<p id="save-note"></p>
<p><a href="#evidence" id="foot-evidence">Evidence</a> · <a href="#mentor">Mentor notes</a> · <a href="../">All missions</a></p>
<p>Free to share and adapt for non-commercial use, with credit, under <a href="https://creativecommons.org/licenses/by-nc-sa/4.0/" rel="license">CC BY-NC-SA 4.0</a>. Code: <a href="https://github.com/computingsg/huat/blob/main/LICENSE-CODE.txt">MIT</a>.</p>
</div></footer>
<script src="../shared/look.js"></script>
<script src="../shared/kit.js"></script>
<script src="../shared/lib.js"></script>
<script src="logic.js"></script>
<script src="mission.js"></script>
</body>
</html>
"""


def chips(areas):
    """One chip for each area: its colour, its icon and its name."""
    out = []
    for name in areas.split(' · '):
        a = AREAS[name]
        out.append(f'<span class="chip" style="--a:{a["colour"]}">{icon(a["icon"], 15)}{html.escape(name)}</span>')
    return '<span class="chips">' + ' '.join(out) + '</span>'


def bands(done):
    """The missions on the front page: one band for each circle that has a mission, in the circle's colour."""
    rows = ['<!-- missions: written by tools/pages.py -->', '<div class="bands">']
    for n, c in enumerate(CIRCLES, 1):
        mine = [m for m in MISSIONS if m[0] in done and circle_of(m[1]) == n]
        if not mine:
            continue
        rows.append(f'<section class="band" style="--c:{c["colour"]}" aria-labelledby="circle-{n}">')
        rows.append(f'<div class="who"><span class="disc"><img src="shared/mascot/ask-{n}.svg" alt="" width="72" height="69" decoding="async"></span>'
                    f'<div><h3 id="circle-{n}">{html.escape(c["name"])}</h3><p><span>{html.escape(c["stages"])},</span> <span>{html.escape(c["ages"])}</span></p></div></div>')
        rows.append('<ul class="cards">')
        for folder, stage, age, hours, title, areas, line in mine:
            rows.append(f'<li><a href="{folder}/"><span class="stage">Stage {stage} · usually about age {age} · about {hours} hours</span>'
                        f'<strong>{html.escape(title)}</strong><span>{html.escape(line)}</span>{chips(areas)}</a></li>')
        rows += ['</ul>', '</section>']
    rows += ['</div>', '<!-- /missions -->']
    return '\n'.join(rows)


def steps():
    """The six steps on the front page, each with its icon."""
    rows = ['<!-- steps: written by tools/pages.py -->', '<ol class="steplist">']
    for n, (key, name, line) in enumerate(STEPS, 1):
        rows.append(f'<li><b>{n}</b><strong>{icon(LOOK["steps"][key], 18)}{html.escape(name)}</strong><span>{html.escape(line)}</span></li>')
    rows += ['</ol>', '<!-- /steps -->']
    return '\n'.join(rows)


def tails():
    """Mebi's four tails on the front page, each with what it means. The words say what the picture shows, so alt is empty."""
    rows = ['<!-- tails: written by tools/pages.py -->', '<ul class="tails">']
    for mark, name, line in TAILS:
        assert mark in mascot.MARKS
        rows.append(f'<li><span class="disc"><img src="shared/mascot/{mark}-{TAILS_CIRCLE}.svg" alt="" width="72" height="69" decoding="async"></span>'
                    f'<strong>{html.escape(name)}</strong><span class="say">{html.escape(line)}</span></li>')
    rows += ['</ul>', '<!-- /tails -->']
    return '\n'.join(rows)


def outputs():
    """Everything this tool writes, by its path below the top folder, and the missions that exist."""
    done = [m[0] for m in MISSIONS if (ROOT / m[0] / 'mission.js').exists()]
    out = {f'{m[0]}/index.html': mission_page(*m) for m in MISSIONS if m[0] in done}
    out.update(mascot.pictures())
    s = (ROOT / 'index.html').read_text(encoding='utf-8')
    for name, block in (('guard', guard('')), ('missions', bands(done)), ('steps', steps()), ('tails', tails())):
        s, n = re.subn(rf'<!-- {name}: written by tools/pages\.py -->.*?<!-- /{name} -->', lambda m: block, s, flags=re.S)
        if n != 1:
            raise SystemExit(f'index.html needs one {name} block')
    out['index.html'] = s
    return out, done


def stale():
    """The files that differ from what this tool would write, and pictures that it no longer writes."""
    out, _ = outputs()
    bad = [rel for rel, text in out.items() if not (ROOT / rel).exists() or (ROOT / rel).read_text(encoding='utf-8') != text]
    bad += [str(p.relative_to(ROOT)) for p in sorted((ROOT / 'shared' / 'mascot').glob('*.svg')) if str(p.relative_to(ROOT)) not in out]
    return bad


def write_all():
    out, done = outputs()
    (ROOT / 'shared' / 'mascot').mkdir(exist_ok=True)
    for rel, text in out.items():
        (ROOT / rel).write_text(text, encoding='utf-8')
    return done


if __name__ == '__main__':
    if '--check' in sys.argv[1:]:
        old = stale()
        for rel in old:
            print(f'{rel}: out of date. Run python3 tools/pages.py')
        print('Pages and pictures are up to date.' if not old else f'{len(old)} file(s) out of date.')
        sys.exit(1 if old else 0)
    print('wrote:', ', '.join(write_all()), 'the mascot and the front page')
