#!/usr/bin/env python3
"""Writes each mission's page and the guard block of the front page.

Run it after adding a mission, or after changing a title or the policy:  python3 tools/pages.py
"""
import html
import re
from pathlib import Path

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
     'Can a person pick numbers that nobody can guess? Test yourself against a die, let dice choose the words, and help someone in your family to roll a passphrase.'),
    ('second-hand-sale', 5, 11, 10, 'The second-hand sale', 'Financial literacy · Web3 · Informatics',
     'Run a sale of outgrown books, toys and uniforms, with fair prices and a record that every seller can check.'),
    ('study-helper', 8, 14, 15, 'The study helper', 'AI · Informatics · Cybersecurity',
     'Build a helper that quizzes you on your own notes. Measure how often it is wrong, try to hijack it, and decide what it can be trusted with.'),
    ('a-draw-anyone-can-check', 9, 15, 20, 'A draw anyone can check', 'Cybersecurity · Web3 · Quantum · Informatics',
     'Work out a family’s chances in a school ballot from the published numbers. Then build a small draw that nobody has to take on trust.'),
    ('harvest-now-decrypt-later', 11, 17, 20, 'Harvest now, decrypt later', 'Quantum · Cybersecurity · Web3',
     'Someone can copy encrypted data today and read it years later. Learn the mathematics, list where you and one keeper of records rely on cryptography, and write a dated plan to move.'),
]


def guard(up):
    policy = '; '.join(f'{k} {v}' for k, v in POLICY.items())
    return '\n'.join([
        '<!-- guard: written by tools/pages.py -->',
        f'<meta http-equiv="Content-Security-Policy" content="{policy}">',
        f'<link rel="stylesheet" href="{up}shared/fonts/fonts.css">',
        '<!-- /guard -->'])


def mission_page(folder, stage, age, hours, title, areas, line):
    t, d = html.escape(title), html.escape(line, quote=True)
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
</head>
<body>
<a class="skip" href="#main">Skip to the mission</a>
<nav class="steps" aria-label="Steps of the mission"><div class="wrap"><ol id="steps"></ol></div></nav>
<main id="main" class="wrap" tabindex="-1"><noscript><p>This page needs JavaScript to show the mission.</p></noscript></main>
<footer class="foot"><div class="wrap">
<p id="save-note"></p>
<p><a href="#evidence" id="foot-evidence">Evidence</a> · <a href="#mentor">Mentor notes</a> · <a href="../">All missions</a></p>
<p>Free to share and adapt for non-commercial use, with credit, under <a href="https://creativecommons.org/licenses/by-nc-sa/4.0/" rel="license">CC BY-NC-SA 4.0</a>. Code: <a href="https://github.com/computingsg/huat/blob/main/LICENSE-CODE.txt">MIT</a>.</p>
</div></footer>
<script src="../shared/kit.js"></script>
<script src="../shared/lib.js"></script>
<script src="logic.js"></script>
<script src="mission.js"></script>
</body>
</html>
"""


def cards(done):
    """The list of missions on the front page."""
    rows = ['<!-- missions: written by tools/pages.py -->', '<ul class="cards">']
    for folder, stage, age, hours, title, areas, line in MISSIONS:
        if folder in done:
            rows.append(f'<li><a href="{folder}/"><span class="stage">Stage {stage} · usually about age {age} · about {hours} hours</span>'
                        f'<strong>{html.escape(title)}</strong><span>{html.escape(line)}</span><span class="areas">{html.escape(areas)}</span></a></li>')
    rows += ['</ul>', '<!-- /missions -->']
    return '\n'.join(rows)


def write_all():
    done = []
    for m in MISSIONS:
        if (ROOT / m[0] / 'mission.js').exists():
            (ROOT / m[0] / 'index.html').write_text(mission_page(*m), encoding='utf-8')
            done.append(m[0])
    home = ROOT / 'index.html'
    s = home.read_text(encoding='utf-8')
    for name, block in (('guard', guard('')), ('missions', cards(done))):
        s, n = re.subn(rf'<!-- {name}: written by tools/pages\.py -->.*?<!-- /{name} -->', lambda m: block, s, flags=re.S)
        if n != 1:
            raise SystemExit(f'index.html needs one {name} block')
    home.write_text(s, encoding='utf-8')
    return done


if __name__ == '__main__':
    print('wrote:', ', '.join(write_all()), 'and the front page')
