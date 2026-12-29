# The books

Each circle of two stages has four books. They are built from the same mission folders as the site.

| Book | Who holds it | What it has for each mission |
| --- | --- | --- |
| Textbook | The learner, with a mentor | The story of Wen and Adi, the ideas with worked examples, and what to keep |
| Activities book | The learner, who writes in it | A page for each step, and a page of evidence. Every page runs with no screen |
| Teaching guide | The mentor | The plan, each step with its pages, the twist, what to look for, and what a learner may say |
| Solutions book | The mentor, on request | The answers, checks for a learner's own work, and what each of five levels may sound like |

So far there are three volumes, with one mission each. `stages-1-2` holds Scissors paper stone, for Stage 1, `stages-3-4` holds Roll a passphrase, for Stage 4, and `stages-5-6` holds The second-hand sale, for Stage 5. They are the working samples for the rest.

## What a mission gives the books

A mission is written once, in its own folder.

- `logic.js` holds the sums. `book.facts.js` runs them on the story's throws and rolls. So a book never states a count by hand.
- `mission.js` holds the page. `node books/tools/outline.js` reads each page as the site builds it, and writes what it says to `books/gen/<mission>.json`. A sentence that the site and a book share is pulled from there by name. If the site's sentence is renamed or removed, the build stops and says which one.
- `book.typ` holds the pages that only the books have: `textbook()`, `activities()` and `guide()`.
- An idea, such as learning, evidence or chance, has its own file in `books/ideas/`, with one function for each visit. A mission passes it the drawings and numbers.
- `books/<volume>/<book>.typ` is a book: its cover, its first pages, and one line for each mission.
- `books/typeset/` is the look: the page, the shapes of the blocks, the leads and their speech bubbles. It reads the colour code from `shared/look.js`, as the site does. The parts that every mission's pages share, such as the line of page numbers in a mentor's book and the table of answers, are in `books/typeset/parts.typ`.

## Build

```
sh books/tools/get-fonts.sh                        once: fetches the two typefaces, each checked against a sum
node books/tools/outline.js                        after a mission page changes (needs Playwright)
python3 books/tools/build.py                       every book of every volume, into books/out/
python3 books/tools/build.py stages-3-4 --check    one volume, then a check of every page
```

It needs Typst 0.15 (the `typst` command, or the Python package of that name) and the Python packages `segno`, for the square codes, and `pypdf`, for the check. `sh tests/run.sh` runs `node books/tools/outline.js --check`, so a page that changed without its copy fails the tests.

A page number in one book that points into another is filled in by building until the numbers settle.

## What the check looks for

`books/tools/check.py` reads the built files, so it checks what a reader will get.

- Every page is A4 and has words on it. Every font is embedded, and is one of the two families.
- No long dash, no "Grade" before a number, and no page number left as a question mark.
- The twist stays a secret. A mission names the words of its twist and the learner's pages that must not say them. For Scissors paper stone, no page of the Activities book says "die", and no page of the Textbook says it before the page that tells the twist. For Roll a passphrase and The second-hand sale the mentor chooses one of three twists, so no page of the Activities book names any of them, and the Textbook names none before the page that tells the team's.
- It notes each picture that is still to draw, and each textbook page with more words than its stage allows. For Stages 1 and 2 the aim is about 50 words of main text on a page, and no more than 80. For Stages 3 and 4 it is about 100, and no more than 140. For Stages 5 and 6 it is about 150, and no more than 200. Labels inside a drawing are not counted.

## Rules for a page

- The site's words for stages, mentors and hours hold here too. See the README at the top.
- A learner's page has one job. A Textbook page for Stages 1 and 2 has about 50 words, one for Stages 3 and 4 about 100, and one for Stages 5 and 6 about 150.
- Each kind of block keeps its shape from the site: a dashed edge at Think first, a bar at the side at Build and break, a folded corner at The twist, a speech bubble at Explain and pass on, a shadow at What I keep, and a double edge on grey for the mentor.
- Mebi asks and never tells. Each of its questions is written once, and the Solutions book says what to listen for.
- The learner's books do not tell the twist before the learner has met it. The Teaching guide and the Solutions book do.
- A cultural thread changes the task, and the exchange runs both ways. In Scissors paper stone the children meet suit in Batam, and the old chart cannot guess a game with other moves. In Roll a passphrase a family from Korea shows them yut at the New Year, and four sticks turn out to be fair for a game and not for a secret. Then the children show the family how to roll a practice passphrase. In The second-hand sale a classmate from the Netherlands shows her blanket of old toys on King's Day, where a buyer may bargain and no record is kept. The class holds that beside its own marked prices and its record, and then shows her Share-A-Textbook, where used books are given and not sold.
- A page of the Activities book runs with paper, a pencil and what a home has: one die, four ice-cream sticks or coins. Where the site has a tool, the book has a way to do the same by hand, and the mentor's books give its square code.
- Where the site works something out that a learner cannot do by hand, the books use a way that they can. The site's sale record has a check code of five characters. The books' record has a code of up to three digits: three times the code before, plus the price in cents, and the last three digits of that. The site's mentor notes give the same rule for a sale with no devices. The Teaching guide sets the two codes side by side, and the Solutions book works out what the short one misses.
- In a mentor's book a row of a table stays whole. It moves to the next page before it breaks across two.
- Nothing decorates. A picture, a drawing or a colour says something that the words beside it also say.

## Pictures

`books/pictures/` holds the pictures. It is not in the repository yet: the pictures of Wen and Adi wait until the first sample has been looked at. Without a picture, a lead is a disc with a first letter, and a scene is a frame that says what the picture will show. So the books build either way.

The leads grow, so each circle has its own pictures of them. Those for Stages 1 and 2 are in `books/pictures/leads/`, and those of a later circle in a folder named after its stages, such as `leads/stages-3-4/`. Another person who speaks, such as a grandmother, is `people-<name>.png` in the same folder: a round portrait cut from a scene. A person may have a second portrait for another mood, such as `people-ah-ma-puzzled.png`.

A scene is drawn at 3:2, with its subject in the middle band, and the band is cut to the page's frame. The scenes of a mission are in a folder named after its stage, such as `stage-4/`. A picture is checked at full size against the page it serves. Where a detail was wrong, the correction is drawn over it and the first version is kept beside it: one hand of suit for Stage 1, and the flat sides of two yut sticks for Stage 4.

Mebi is drawn in code, by `tools/mascot.py`, as on the site.

## The solutions

The pages of the Solutions book are in `books/private/`, which is not in the repository. Without that folder, the build skips that book. `books/<volume>/solutions.typ` is here, and holds only the cover and the first pages.

## Before a book is printed

- No class has tried these pages. The rows of "What a child may say" or "What a learner may say" in the Teaching guide, and the sample answers in the Solutions book, come from the design of the mission. Replace them with what learners say, once there is a trial.
- A reader from Indonesia checks the two pages on suit. A reader from Korea checks the three pages on yut and Seollal. A reader from the Netherlands checks the three pages on King's Day.
- Speakers of Hokkien, Mandarin, Malay and Tamil say the name Mebi aloud. An illustrator checks Mebi against known characters.
- A Malay Singaporean reader checks the name Adi.
- Each mission's facts and links have a date to check them again. It is in the mission's mentor notes, and in the Teaching guide.

## Licence

As for the site: CC BY-NC-SA 4.0 for words and pictures, and MIT for the code. The two typefaces are under the SIL Open Font License 1.1.
