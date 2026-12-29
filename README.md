# HUAT missions

Computing missions for Stages 1 to 12. A mission is a project for a real person. It joins two or more of six areas: informatics, AI, cybersecurity, Web3, quantum and financial literacy.

The site is at https://computing.sg/huat/ .

## What is here

- `index.html` is the front page.
- Each mission has a folder with `logic.js` (its sums and steps, with no page code, so they can be tested) and `mission.js` (the page).
- `shared/` holds what every mission page uses: `kit.js` (saved work, fields, the six steps, the evidence page), `lib.js` (fingerprints, fair numbers, checks on lists of numbers), `style.css` and the fonts.
- `tools/pages.py` writes each mission's `index.html`, the list on the front page and the guard block.
- `tools/secure.py` checks the rules in `SECURITY.md`.
- `tests/` checks the sums, and drives every page in a browser.

## Add a mission

1. Add a folder with `logic.js` and `mission.js`. Follow the shape of a mission that is already here.
2. Add a line to `MISSIONS` in `tools/pages.py`. Then run `python3 tools/pages.py`.
3. Add its tests. Then run `sh tests/run.sh`. The browser tests need Playwright. Without it, `sh tests/run.sh logic` runs the rest.

## Words the pages use

- Stage 1 to Stage 12. The ages on the pages are a guide: a learner starts at the stage that fits what they can already do.
- A mentor is a teacher, a parent or a volunteer in a community group.
- Hours are a guide. Each mission's mentor notes say what to keep when there is less time.

## What a page keeps

A learner's work stays in their own browser, and the site collects nothing. A learner copies their evidence, or saves it as a file. No page saves a password or a passphrase.

## Dates to check

Each mission's mentor notes say when its facts and links were checked, and when to check them again.

Search engines are asked not to list these pages for now (`noindex`). Take that line out of `tools/pages.py` and `index.html` when the site should be listed.

## Licence

CC BY-NC-SA 4.0 for words and pictures, and MIT for code. The fonts keep their own licence. See `LICENSE.md`.
