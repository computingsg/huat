# HUAT missions

Computing missions for Stages 1 to 12. A mission is a project for a real person. It joins two or more of six areas: informatics, AI, cybersecurity, Web3, quantum and financial literacy.

The site is at https://computing.sg/huat/ .

## What is here

- `index.html` is the front page.
- Each mission has a folder with `logic.js` (its sums and steps, with no page code, so they can be tested) and `mission.js` (the page).
- `shared/` holds what every mission page uses: `kit.js` (saved work, fields, the six steps, the evidence page), `lib.js` (fingerprints, fair numbers, checks on lists of numbers), `look.js` (the colour code and the icons), `style.css`, the fonts and `mascot/` (Mebi's pictures).
- `tools/pages.py` writes each mission's `index.html`, Mebi's pictures, and four blocks of the front page: the guard, the missions, the six steps and Mebi's tails. `python3 tools/pages.py --check` says whether anything it writes is out of date, and the tests run it.
- `tools/mascot.py` draws Mebi. `tools/look.py` reads `shared/look.js` for the tools.
- `tools/secure.py` checks the rules in `SECURITY.md`.
- `tests/` checks the sums, and drives every page in a browser.
- `books/` builds the books from the same mission folders: four for each circle up to Stage 6, and from Stage 7 three for each circle and a textbook for each area. It also builds one entry page that says which file is which. A mission that is in a book also has `book.facts.js` (the numbers that the books print, worked out by `logic.js`) and `book.typ` (the pages that only the books have). See `books/README.md`.

## Add a mission

1. Add a folder with `logic.js` and `mission.js`. Follow the shape of a mission that is already here.
2. Add a line to `MISSIONS` in `tools/pages.py`. Then run `python3 tools/pages.py`.
3. Add its tests. Then run `sh tests/run.sh`. The browser tests need Playwright. Without it, `sh tests/run.sh logic` runs the rest.

## Words the pages use

- Stage 1 to Stage 12. The ages on the pages are a guide: a learner starts at the stage that fits what they can already do.
- A mentor is a teacher, a parent or a volunteer in a community group.
- Hours are a guide. Each mission's mentor notes say what to keep when there is less time.

## The colour code

Every colour has a second cue, so a page still reads in grey. The colours and the icons are in `shared/look.js`, and nowhere else.

- A circle is two stages, and has a colour: Me (Stages 1 and 2), Family and friends, My school, My community, Singapore, and The world (Stages 11 and 12). A mission page takes its circle's colour, and says its stage in words.
- An area has a chip: a colour, an icon and its name.
- A step has an icon. Four kinds of block have a shape: a dashed edge at Think first, a folded corner at The twist, a speech bubble at Explain and pass on, and a shadow on the evidence page. Mentor notes are grey with a double edge.
- On the evidence page, Done is filled in, in green with a tick. Not yet is hollow, in orange with a retry arrow and a dashed edge.
- On the step bar, a step that holds some work has its number filled in. That says started, never done.
- Mebi is the mascot. Its fur takes the circle's colour, and its tail has one ring for each circle. The tail writes four marks: a question mark in orchid (Think first), a loop with an arrow in orange (Not yet), an exclamation mark in green (Done), and an arrow with a red saga seed at its end (Explain and pass on). Orchid is used for nothing else.

## What a page keeps

A learner's work stays in their own browser, and the site collects nothing. A learner copies their evidence, or saves it as a file. No page saves a password or a passphrase.

## Dates to check

Each mission's mentor notes say when its facts and links were checked, and when to check them again.

Search engines are asked not to list these pages for now (`noindex`). Take that line out of `tools/pages.py` and `index.html` when the site should be listed.

## Licence

CC BY-NC-SA 4.0 for words and pictures, and MIT for code. The fonts keep their own licence. See `LICENSE.md`.
