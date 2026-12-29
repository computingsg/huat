# The books

Each circle of two stages has four books. They are built from the same mission folders as the site.

| Book | Who holds it | What it has for each mission |
| --- | --- | --- |
| Textbook | The learner, with a mentor | The story of Wen and Adi, the ideas with worked examples, and what to keep |
| Activities book | The learner, who writes in it | A page for each step, and a page of evidence. Every page runs with no screen |
| Teaching guide | The mentor | The plan, each step with its pages, the twist, what to look for, and what a child may say |
| Solutions book | The mentor, on request | The answers, checks for a child's own work, and what each of five levels may sound like |

So far there is one volume, `stages-1-2`, and it holds one mission: Scissors paper stone, for Stage 1. It is the working sample for the rest.

## What a mission gives the books

A mission is written once, in its own folder.

- `logic.js` holds the sums. `book.facts.js` runs them on the story's throws and rolls. So a book never states a count by hand.
- `mission.js` holds the page. `node books/tools/outline.js` reads each page as the site builds it, and writes what it says to `books/gen/<mission>.json`. A sentence that the site and a book share is pulled from there by name. If the site's sentence is renamed or removed, the build stops and says which one.
- `book.typ` holds the pages that only the books have: `textbook()`, `activities()` and `guide()`.
- An idea, such as learning, evidence or chance, has its own file in `books/ideas/`, with one function for each visit. A mission passes it the drawings and numbers.
- `books/<volume>/<book>.typ` is a book: its cover, its first pages, and one line for each mission.
- `books/typeset/` is the look: the page, the shapes of the blocks, the leads and their speech bubbles. It reads the colour code from `shared/look.js`, as the site does.

## Build

```
sh books/tools/get-fonts.sh                        once: fetches the two typefaces, each checked against a sum
node books/tools/outline.js                        after a mission page changes (needs Playwright)
python3 books/tools/build.py                       every book of every volume, into books/out/
python3 books/tools/build.py stages-1-2 --check    one volume, then a check of every page
```

It needs Typst 0.15 (the `typst` command, or the Python package of that name) and the Python packages `segno`, for the square codes, and `pypdf`, for the check. `sh tests/run.sh` runs `node books/tools/outline.js --check`, so a page that changed without its copy fails the tests.

A page number in one book that points into another is filled in by building until the numbers settle.

## What the check looks for

`books/tools/check.py` reads the built files, so it checks what a reader will get.

- Every page is A4 and has words on it. Every font is embedded, and is one of the two families.
- No long dash, no "Grade" before a number, and no page number left as a question mark.
- The twist stays a secret. A mission names the words of its twist and the learner's pages that must not say them. For Scissors paper stone, no page of the Activities book says "die", and no page of the Textbook says it before the page that tells the twist.
- It notes each picture that is still to draw, and each textbook page with more words than its stage allows. For Stages 1 and 2 the aim is about 50 words of main text on a page, and no more than 80. Labels inside a drawing are not counted.

## Rules for a page

- The site's words for stages, mentors and hours hold here too. See the README at the top.
- A learner's page has one job. A Textbook page for Stages 1 and 2 has about 50 words.
- Each kind of block keeps its shape from the site: a dashed edge at Think first, a bar at the side at Build and break, a folded corner at The twist, a speech bubble at Explain and pass on, a shadow at What I keep, and a double edge on grey for the mentor.
- Mebi asks and never tells. Each of its questions is written once, and the Solutions book says what to listen for.
- The learner's books do not tell the twist before the learner has met it. The Teaching guide and the Solutions book do.
- A cultural thread changes the task. In Scissors paper stone the children meet suit in Batam, and the old chart cannot guess a game with other moves.
- Nothing decorates. A picture, a drawing or a colour says something that the words beside it also say.

## Pictures

`books/pictures/` holds the pictures. It is not in the repository yet: the pictures of Wen and Adi wait until the first sample has been looked at. Without a picture, a lead is a disc with a first letter, and a scene is a frame that says what the picture will show. So the books build either way.

Mebi is drawn in code, by `tools/mascot.py`, as on the site.

## The solutions

The pages of the Solutions book are in `books/private/`, which is not in the repository. Without that folder, the build skips that book. `books/<volume>/solutions.typ` is here, and holds only the cover and the first pages.

## Before a book is printed

- No class has tried these pages. The rows of "What a child may say" in the Teaching guide, and the sample answers in the Solutions book, come from the design of the mission. Replace them with what learners say, once there is a trial.
- A reader from Indonesia checks the two pages on suit.
- Speakers of Hokkien, Mandarin, Malay and Tamil say the name Mebi aloud. An illustrator checks Mebi against known characters.
- A Malay Singaporean reader checks the name Adi.
- Each mission's facts and links have a date to check them again. It is in the mission's mentor notes, and in the Teaching guide.

## Licence

As for the site: CC BY-NC-SA 4.0 for words and pictures, and MIT for the code. The two typefaces are under the SIL Open Font License 1.1.
