# The books

Up to Stage 6, each circle of two stages has four books. From Stage 7 a circle has three, and its textbook pages are in textbooks that go by area. All of them are built from the same mission folders as the site.

| Book | Who holds it | What it has for each mission |
| --- | --- | --- |
| Textbook | The learner, with a mentor | The story of Wen and Adi, the ideas with worked examples, and what to keep |
| Activities book | The learner, who writes in it | A page for each step, and a page of evidence. Every page runs with no screen |
| Teaching guide | The mentor | The plan, each step with its pages, the twist, what to look for, and what a learner may say |
| Solutions book | The mentor, on request | The answers, checks for a learner's own work, and what each of five levels may sound like |

So far there are six volumes, with one mission each, and four area textbooks. They are the working samples for the rest.

| Folder or file | Mission | Books |
| --- | --- | --- |
| `stages-1-2` | Scissors paper stone, for Stage 1 | All four |
| `stages-3-4` | Roll a passphrase, for Stage 4 | All four |
| `stages-5-6` | The second-hand sale, for Stage 5 | All four |
| `stages-7-8` | The study helper, for Stage 8 | Activities book, Teaching guide, Solutions book |
| `stages-9-10` | A draw anyone can check, for Stage 9 | Activities book, Teaching guide, Solutions book |
| `stages-11-12` | Harvest now, decrypt later, for Stage 11 | Activities book, Teaching guide, Solutions book |
| `areas/ai.typ` | The study helper | A chapter of the AI textbook, Part 1 |
| `areas/cybersecurity.typ` | The study helper, A draw anyone can check, and Harvest now, decrypt later | A chapter of the Cybersecurity textbook in each of Parts 1, 2 and 3 |
| `areas/quantum.typ` | A draw anyone can check, and Harvest now, decrypt later | A chapter of the Quantum textbook in each of Parts 2 and 3 |
| `areas/web3.typ` | A draw anyone can check, and Harvest now, decrypt later | A chapter of the Web3 textbook in each of Parts 2 and 3 |
| `start-here.typ` | All six | The entry page: one page that says which file is which |

## From Stage 7: textbooks by area

Five areas have a textbook for Stages 7 to 12: AI, Cybersecurity, Web3, Quantum and Financial literacy. Each has three parts, one for each circle of two stages. Informatics has no new textbook, because the G0, G3 and H2 courses on computing.sg already teach it in order. A page that needs an idea from another computing.sg course points to its lesson, and does not teach it again.

Three things change from Stage 7.

- The order turns round. The learner tries a thing first, in the Activities book, and reads about it afterwards in an area textbook. A dashed box at the foot of an Activities page names the textbook pages to read, and a textbook page points back.
- The Activities book carries the story of Wen and Adi. A textbook chapter starts from what they found, and gives it a name.
- A mission brings a chapter to the textbook of each area that it joins and that has one. The study helper joins AI, Informatics and Cybersecurity. It brings eight pages to the AI textbook and five to the Cybersecurity textbook, and it points to three lessons of G0 Computing. A draw anyone can check joins Cybersecurity, Web3, Quantum and Informatics. It brings five pages to the Quantum textbook, seven to the Web3 textbook and six to the Cybersecurity textbook. It points to a lesson of SG Computing Thinkers on check digits, and to Python from zero and Better G3 Computing for the learner's own program. Harvest now, decrypt later joins Quantum, Cybersecurity and Web3. It brings seven pages to the Quantum textbook, nine to the Cybersecurity textbook and five to the Web3 textbook. It points to a lesson of Better H2 Computing on securing data, and to a lesson of SG Computing Thinkers on showing that something cannot be done.

The Teaching guide and the Solutions book stay with the circle, because a mission mixes areas.

A part starts on a new page, with a page that lists its chapters and what it teaches. Part 1 is set in 12 points, and Parts 2 and 3 in 11. An area textbook can start at a later part: the Quantum and Web3 textbooks hold Parts 2 and 3 so far, and their first page gives the ages of Wen and Adi in its first part. The first page also says which parts are written so far. It reads that from the parts in the book, so it cannot name a part that is not there.

## What a mission gives the books

A mission is written once, in its own folder.

- `logic.js` holds the sums. `book.facts.js` runs them on the story's throws and rolls. So a book never states a count by hand.
- `mission.js` holds the page. `node books/tools/outline.js` reads each page as the site builds it, and writes what it says to `books/gen/<mission>.json`. A sentence that the site and a book share is pulled from there by name. If the site's sentence is renamed or removed, the build stops and says which one.
- `book.typ` holds the pages that only the books have: `textbook()`, `activities()` and `guide()`. From Stage 7 it has no `textbook()`. It has a function for each area's chapter, such as `ai()` and `cybersecurity()`.
- `book.typ` also holds two short lists that more than one page reads. `NEEDS` is what a mentor gathers, as the Teaching guide lists it, and a line that names a book is marked. `SPANS` is where the mission is in each book that a learner holds: the first and last page mark, and for an area textbook its part and chapter. The guide's table of books and the entry page both read them.
- An idea, such as learning, evidence or chance, has its own file in `books/ideas/`, with one function for each visit. A mission passes it the drawings and numbers. From Stage 7 a chapter writes its own idea pages.
- `books/ideas/homes.json` lists the one page that teaches each idea: what the page says in one sentence, its book and its stage. See "One home for each idea" below.
- `books/<volume>/<book>.typ` is a book: its cover, its first pages, and one line for each mission. `books/areas/<area>.typ` is an area textbook: its first pages, and one line for each chapter. `books/typeset/areas.typ` holds the first pages that every area textbook shares.
- `books/typeset/` is the look: the page, the shapes of the blocks, the leads and their speech bubbles. It reads the colour code from `shared/look.js`, as the site does. The parts that every mission's pages share, such as the line of page numbers in a mentor's book and the table of answers, are in `books/typeset/parts.typ`.

## Build

```
sh books/tools/get-fonts.sh                        once: fetches the three typefaces, each checked against a sum
node books/tools/outline.js                        after a mission page changes (needs Playwright)
python3 books/tools/build.py                       every book and the entry page, into books/out/
python3 books/tools/build.py stages-3-4 --check    one volume of Stages 1 to 6, then a check of every page
python3 books/tools/build.py upper --check         every book for Stages 7 to 12, then a check of every page
python3 books/tools/copytest.py                    what a photocopy would keep of every built page (about 3 minutes)
```

It needs Typst 0.15 (the `typst` command, or the Python package of that name) and the Python packages `segno`, for the square codes, and `pypdf`, for the check and for the entry page, which prints the number of pages in each file. `sh tests/run.sh` runs `node books/tools/outline.js --check`, so a page that changed without its copy fails the tests. `copytest.py` needs PyMuPDF, numpy and Pillow, which the build does not need. It is not part of the tests: run it after a change to a colour, a size or a weight.

A page number in one book that points into another is filled in by building until the numbers settle. Up to Stage 6 the books of a volume point only to each other. From Stage 7 the books of a circle point into the area textbooks, and the area textbooks point back. So the books for Stages 7 to 12 are built as one group, and naming any one of them builds them all.

## The entry page

`books/start-here.typ` is one page, A4 on its side, that says which file is which. The build writes it to `books/out/huat-0-start-here.pdf`. The name starts with a digit so that a list of the files by name shows it first, because every other name is a pair of stages or an area. A row of its table is one mission, and the mission is the first thing in the row. Then come its hours on the full plan and on the shorter one, what to gather, and each book with its file. A stage book has the number of pages in its file. An area textbook has its part and the pages of the mission's chapter, because that file is for more than one mission. A box above the table says who holds each book, that a page number is the one printed on the page (a viewer that counts sheets shows a number that is 2 higher for a book), and that files of the same edition go together. The foot of the page names the edition.

Nothing on the page is written a second time. The stage, the age, the hours, the shorter plan and the areas come from the mission's own page. What to gather is `NEEDS` without the lines that name a book, and the pages are `SPANS`, both in the mission's `book.typ`. The number of pages in a file is counted from the file. So the page is built last, by a build of everything, and a build of one volume leaves it as it was and says so. A new mission is imported at the top of the source and joins the list `BOOKS`. Nothing else there changes.

The build stops when the page can no longer be sure of a fact: a mission is out of the order of its stages, the mission's page no longer gives its age, its hours or its shorter plan in the words that the page reads, a page mark of a mission is missing or lies outside its span, or two groups of books use one name for a page mark. The check adds three more. See "What the check looks for".

Without `books/private/` there are no Solutions books, and the page prints "on request" where their file names would be. Build it that way for a folder that goes to the public.

The words on the page are small, at 8.5 points, so each letter has a hair of extra weight and the names of the books are semibold. With them, every run of words holds in `copytest.py`'s copy of a copy. The thin lines between the rows of files do not, and the thick line above each mission does.

## The edition

Every page of every book and trial pack says its edition at the foot, as in "Edition 8, 31 December 2026". The page behind a book's cover says it too, and so does the entry page. A cover says none. `EDITION` in `books/typeset/look.typ` is the one place that holds it.

- One code covers every file, because the files are used together. A book gives page numbers of the others, and a pack gives page numbers of its books. So a pack tells the mentor to use the books of its own edition, and the page behind a book's cover says the same of the books.
- Change the number and the date whenever a page of any book or pack comes out different, and then build every file. A note about a page can then be matched to the copy that was used. A change that no page shows, such as a bookmark, leaves the edition as it is.
- The foot line is dark and semibold, at 8 points: the book, then the edition, beside the page number. So a photocopy of one page still says which book and which edition it came from. In `copytest.py`'s imitation the line keeps about three quarters of its ink in a copy, and about seven tenths in a copy of that copy.
- The check stops the build at a page that does not say the edition, or that says another one.
- Editions 1 to 7 were editions of the trial packs alone. A book page that names no edition at its foot is from 31 December 2026 or before.

## One home for each idea

Nine ideas come back at stage after stage: steps, models, learning, evidence, adversaries, proof, agreement, chance and value. Each visit teaches one new thing about its idea. The page that teaches it is that thing's home, and `books/ideas/homes.json` lists every home. A home can also be a lesson of another computing.sg course.

- `teach(key, stage)` marks the page that is the home.
- `lean(key, stage)` marks a page that uses the thing without teaching it again.
- `recall(key, stage, ask)` is a lean that the reader sees: a box named "You have met this", with the one sentence, where its home is, and a question.

The build reads the marks of every book. It stops when something is taught twice, when a home has no page, or when a page leans on something that comes at a later stage. This is what lets a later book return to an idea without a second copy of it. Each area textbook opens with a table of the earlier ideas that it leans on, made from its own marks.

## What the check looks for

`books/tools/check.py` reads the built files, so it checks what a reader will get.

- Every page is A4 and has words on it. Every font is embedded, and is one of the three families: Bricolage Grotesque for headings, Source Sans 3 for words, and Source Code Pro for programs and fingerprints.
- No long dash, no "Grade" before a number, and no page number left as a question mark.
- No straight apostrophe inside a word. Markup gets the curly one by itself. A title or a running head that is given as a string does not, so write `’` in the string. Words in the code typeface are left out of this check, because a program needs the straight one.
- The twist stays a secret. A mission names the words of its twist and the learner's pages that must not say them. The cover and the first pages of a learner's book come before every mission, so they must not say them either. For Scissors paper stone, no page of the Activities book says "die", and no page of the Textbook says it before the page that tells the twist. For Roll a passphrase and The second-hand sale the mentor chooses one of three twists, so no page of the Activities book names any of them, and the Textbook names none before the page that tells the team's. For The study helper the mentor chooses one of two. No page of the Activities book names either. The AI chapter names none before its page that tells the story's, and the Cybersecurity chapter names none at all. For A draw anyone can check the mentor chooses one of three. No page of the Activities book, of the Quantum chapter or of the Cybersecurity chapter names any of them. The Web3 chapter names none before its last two pages, which tell the story's.
- A reader on a screen can find the way. Every file has bookmarks. The label that a PDF viewer shows for a page is its printed number: i and ii for the cover and the page behind it, then 1. A pack and the entry page start at 1. Every picture has words that stand in for it, or is marked as decoration. At least one title is tagged as a heading, and no heading skips a level. See "On a screen" below.
- The entry page is one page, A4 on its side. It names every other HUAT file in its folder, and no file that is not there.
- Every page says the edition that `books/typeset/look.typ` holds, and no page says another one. A cover says none, so a book is checked from the page behind its cover. See "The edition" above.
- It notes each picture that is still to draw, and each textbook page with more words than its stage allows. For Stages 1 and 2 the aim is about 50 words of main text on a page, and no more than 80. For Stages 3 and 4 it is about 100, and no more than 140. For Stages 5 and 6 it is about 150, and no more than 200. For Part 1 of an area textbook, which is for Stages 7 and 8, it is about 220, and no more than 300. Parts 2 and 3 are set in a smaller size, and there it is about 300, and no more than 380. The check reads the size of each page's own words, so a book with two parts is held to both limits. Labels inside a drawing are not counted, and neither is a program.

The build itself checks three more things, before the check of the pages.

- Two pages that are meant to face each other do. A source marks the first of them with `left-mark`, and the build stops if that page has an odd number. The Activities book for Stages 7 and 8 has three such pairs: Wen's notes face the four questions that the learner answers as the helper would, the sheet for 30 questions runs over two pages, and the visit to the library faces the page of work that follows it. The Activities book for Stages 9 and 10 has seven. Among them, the program faces the page that tests it, the two shuffles face the count of their ways, and the ladder on the board faces the page of work on it.
- A page that tells the reader to stop and turn the page is a right-hand page, so that the answer is over the leaf and not on the page beside it. The stop box, `stop-here`, marks its own page, and the build stops if that page has an even number. The Textbooks for Stages 1 to 6 have seven such boxes. In the Textbook for Stages 3 and 4, the page that counts one word faces the page that asks about two words, and the answer follows over the leaf.
- Each idea has one home. See above.

## Rules for a page

- The site's words for stages, mentors and hours hold here too. See the README at the top.
- A learner's page has one job. A Textbook page for Stages 1 and 2 has about 50 words, one for Stages 3 and 4 about 100, and one for Stages 5 and 6 about 150.
- Each kind of block keeps its shape from the site: a dashed edge at Think first, a bar at the side at Build and break, a folded corner at The twist, a speech bubble at Explain and pass on, a shadow at What I keep, and a double edge on grey for the mentor.
- Mebi asks and never tells. Each of its questions is written once, and the Solutions book says what to listen for.
- The learner's books do not tell the twist before the learner has met it. The Teaching guide and the Solutions book do.
- A cultural thread changes the task, and the exchange runs both ways. In Scissors paper stone the children meet suit in Batam, and the old chart cannot guess a game with other moves. In Roll a passphrase a family from Korea shows them yut at the New Year, and four sticks turn out to be fair for a game and not for a secret. Then the children show the family how to roll a practice passphrase. In The second-hand sale a classmate from the Netherlands shows her blanket of old toys on King's Day, where a buyer may bargain and no record is kept. The class holds that beside its own marked prices and its record, and then shows her Share-A-Textbook, where used books are given and not sold. In The study helper a book conservator from Cairo, who is working at the National Library for a month, shows the class three ways to see whose words are whose: headings in red on a papyrus from Egypt, notes in small double lines in an old Chinese book, and the scribe's name and date at the end of a Malay manuscript. The class shows her their shared notes, where every comment has a name. Then they find that the names are gone once the notes are pasted into a helper, so each learner asks who wrote each line of their own notes, and tries a way to keep the source with the line. In A draw anyone can check the class spends a week at a partner school in Korea, where five students share out five jobs with a ladder on the board. The ladder does on a board what the mission's draw does with fingerprints: the covered lots are the commitment, and the leg that each player adds is the public number. The learner finds what it cannot do, which is to give a fair result with few legs. In November five students of that school visit Singapore. The class's draw chooses five host families, and a ladder pairs each visitor with one. In Harvest now, decrypt later an exchange student from Scotland brings a page of a letter that Mary, Queen of Scots wrote in cipher. It was read 439 years later, and a mole had passed seven of the letters on at the time. She also tells of the census forms that Scotland keeps closed for 100 years. Wen tells of the one step that her grandmother never writes down. The letters change the learner's plan: which guess to plan by when nobody says that a lock is broken, which rows hold a signature that could be forged, and which records a person could copy with no codebreaking at all.
- A page of the Activities book runs with paper, a pencil and what a home has: one die, four ice-cream sticks or coins. Where the site has a tool, the book has a way to do the same by hand, and the mentor's books give its square code. In The study helper a classmate plays the helper, as the site's mentor notes say, and the learner works four questions by hand before measuring 30. In A draw anyone can check a pack of cards runs the ballot, a short code worked by hand stands for the fingerprint, and a sealed envelope and a die run the whole draw. Only the learner's own program needs a computer. In Harvest now, decrypt later a classmate seals two small primes in an envelope and writes only their product outside, the learner finds them from a row of powers, four arrows drawn on paper show why some results cannot turn up, and two coins and a die stand for a measurement.
- From Stage 7 the learner tries first and reads after. An Activities page ends with the textbook pages to read, and a textbook page starts from what Wen and Adi found.
- From Stage 7 the Solutions book follows the pages of the Activities book, in their order, and names the pages of each learner's book at the head of every part.
- A number that is made up for the story is said to be so on its page. In Scissors paper stone the throws of Wen and of the other partners are made up. The rolls of the die come from a program with a fixed starting number, the first one where the favourite moves from one tally to the next. A page for age 7 has no room to say so, so the Solutions book says it, and says how often the favourite moves. In The study helper those are the results of Adi's general AI tool, which is never named, and the class's scores a week later. In A draw anyone can check those are the class's counts with cards, and the story's draw. In Harvest now, decrypt later the reply that a provider sends Wen is made up, and its page in the Cybersecurity textbook says so. The two families, their records, Wen's eight rows and every guess of a year are made up too. The learner's books tell them as the story, and the Teaching guide and the Solutions book say that they are made up.
- Where the site works something out that a learner cannot do by hand, the books use a way that they can. The site's sale record has a check code of five characters. The books' record has a code of up to three digits: three times the code before, plus the price in cents, and the last three digits of that. The site's mentor notes give the same rule for a sale with no devices. The Teaching guide sets the two codes side by side, and the Solutions book works out what the short one misses. In A draw anyone can check the site's fingerprint is SHA-256, which nobody works by hand. The books' short code is three times the code before, plus the next number of the list, and the last three digits of that. The books' draw on paper adds a sealed number to a die rolled twice, and counts that far round the list. The Solutions book works out what each misses: 13 pairs of numbers keep the short code, and the count is fair only for lists of 2, 3, 4, 6 and 12 entries. In Harvest now, decrypt later the site makes a key of 25 or 26 bits and counts millions of multiplications. The books' keys are products of two primes up to 23, whose longest row has 198 powers, and the Solutions book lists all 28 of them. The site simulates a measurement. The books use four arrows, two coins and a die. The Teaching guide says that the arrows are a simplified picture, and the Quantum chapter names what they stand for.
- A rule that the learner follows says what to do when it gives no one answer. In Scissors paper stone the child draws a starting guess before the test. It is the guess for the first round, which has no throw before it, and for a row of the chart that has no marks. When numbers tie, the child picks one of the tied moves before the test, and a star marks each such choice. The Solutions book says how often this happens.
- Two scores are compared only when they come from the same trials. In Scissors paper stone the chart and one other way of guessing are scored on the same ten throws, and the first score, which came from other throws, is kept apart.
- The last page of an Activities book lists the learner's evidence under three keys, from `kept-keys()` in `books/typeset/blocks.typ`: Done, Not yet and Left out. A learner draws a line in the box of work that the mentor left out of the plan, so the list can be finished truthfully on a shorter plan. The Teaching guide says so beside its own list.
- A program is printed with its line numbers, in the code typeface, and a page names a line by its number. The mission's test fails if those lines move.
- In a mentor's book a row of a table stays whole. It moves to the next page before it breaks across two.
- Nothing decorates. A picture, a drawing or a colour says something that the words beside it also say.
- A page is made to be photocopied in black and white. A line to write on, a circle to tick, the number of a box and a label inside a drawing are dark. `rule-colour` in `books/typeset/blocks.typ` is the colour of every line that a person writes on. Words are dark too. A hint, a label, a note under a drawing and the small words above a title use `quiet` in `books/typeset/look.typ`, which is the colour of the text. The pale grey, `muted`, is left for what a page can lose: the running head, a frame and an icon. The foot line of a page is dark, because it names the book and the edition. Two things that a learner must tell apart differ by a shape or a line, and never by a tint alone: the round side of a yut stick has a line along it, a pair of numbers that is the same has a filled bar where another pair has an open one, and the path to trace on the Stage 9 ladder is a band with a dark edge. A box that is tinted to pick it out has a second mark that a copy keeps, and the words name that mark, never the tint: a dot in the corner of a throw at Stage 1, a tick in the corner of an entry with a place at Stage 9, a thick edge on the marked way a draw can end, on the marked step of a row of steps and on the power half way along at Stage 11, and a dashed frame inside the “could not find it” part of a Stage 8 bar, where the lines between the parts are drawn last.
- What a reader must read exactly is heavier, so that a copy of a copy keeps it. Program text is semibold. `firm-marks` in `books/typeset/look.typ` gives the signs of a sum, a fraction and a web address a hair of extra weight, and it changes the width of no letter. A small number or letter that a learner looks up or follows is semibold: the numbers beside the lines of a program, the letters to ring at Stage 8 and its table of ranges, the printed rows of a table to fill in, and the page numbers beside the lines of evidence. The foot line of a book page and of a pack sheet, and a pack's notes on the shorter plan, are semibold too.
- Where a mission returns to an earlier one, it shows the earlier drawing with the earlier numbers, read from that mission's facts. In Roll a passphrase the Textbook shows the chart of Scissors paper stone with a thick edge on the three boxes for the same move twice in a row, because check 1 counts the same thing in a list of numbers. The Activities book asks first how many pairs of neighbours twenty numbers have, with four numbers as an example. It asks this at check 1 and not at the start of the mission, where it would point at neighbours before the learner writes twenty numbers from their head.

## On a screen

A PDF viewer and a screen reader lean on three things that a printed page does not need. The build writes all three, and `check.py` stops at a file that lacks one.

**Bookmarks and headings.** A title is a Typst heading whose show rule draws the title as before, so it makes a bookmark and a heading tag and moves nothing on the page. `titled(level, name, body)` in `books/typeset/page.typ` does this. It sets back the five styles that Typst changes for a heading, so the drawn title is the same dot for dot.

| File | Level 1 | Level 2 | Level 3 |
| --- | --- | --- | --- |
| A learner's stage book | The first pages, the mission, and each of its six steps | Each page title | A smaller title under a page title, with no bookmark |
| A Teaching guide | The first pages and the mission | Each section, such as "A plan for the sessions" and "Safety and permission" | Each step under "Step by step", and each smaller title |
| A Solutions book | The first pages and the mission | The answers of each step, and each other section | Each smaller title |
| An area textbook | The first pages and each part | Each chapter, and the two lists that open a part | Each page title |
| A trial pack | The name of each page | Each part of a page, and each made-up record | |
| The entry page | The page's title | Each mission | |

A step in a learner's book has a bookmark and no heading tag, because no title on the page says "Step 1: Meet". The notes that follow the six steps in a Teaching guide, from "With no devices" to "Why it is built this way", are drawn as small titles and are sections of their own, because they belong to no section before them. `bookmark(level, name)` makes one, and `step-mark` places it at the first page of a step. Three traps are worth knowing. Typst nests bookmarks by the level of the heading. A heading with `bookmarked: false` still holds the next deeper bookmark at its own depth, so a title that is drawn carries its own bookmark. Where a mission opens on the first page of its first step, the mission's bookmark must come first, so the title places the step's bookmark after itself.

**Page labels.** `numbering: "1"` on the page writes the labels and draws nothing, because the foot draws the number itself. The cover and the page behind it have the labels i and ii. Not every viewer shows labels. One book was opened in Chromium's own viewer, which Chrome uses: its bookmarks show and jump to the right page, and its counter counts sheets, so it reads 18 at printed page 16. [Adobe's help](https://helpx.adobe.com/au/acrobat/using/manipulating-deleting-renumbering-pdf-pages.html) says that page labels change the numbers in Acrobat's thumbnails and page box, and Firefox has shown them since version 52 ([bug 793632](https://bugzilla.mozilla.org/show_bug.cgi?id=793632)). Neither was opened here. The entry page says that a viewer which counts sheets shows a number that is 2 higher for a book.

**Words for pictures.** An image has an `alt`, or it is wrapped in `pdf.artifact`, which a screen reader skips.

- A story picture has a sentence or two that say what it shows. They are in the `SCENES` table of the mission's `book.typ`, written from the picture as it was drawn. Write them again when a picture is drawn again.
- A lead has a name and a face, such as "Wen, thinking, with a hand at the chin". Another person has a name. Mebi's words say which mark its tail writes.
- A square code says where it leads, and it is a link to the same address.
- An icon beside the words that it stands for is decoration. A tick that stands alone says "tick".
- A drawing that is made of shapes has no image to carry words, so `described(alt, body)` in `books/typeset/look.typ` wraps it in a figure. Two drawings use it: the moves of Scissors paper stone and the faces of a die at Stage 4. Inside a line of words the figure stands in a `box` with a `block` as its body, because a figure by itself ends the paragraph.

What is not done:

- Other drawings made of shapes have no words that stand in for them: a chart, a grid, a ladder, a row of tally marks and a row of boxes. A screen reader reads the words and numbers inside them, in the order in which they were drawn, and says nothing of the shape.
- In the mentors' books and on the entry page the first row of a table is tagged as its head. In the learners' books and the packs it is not, so a screen reader does not say the head of a column again beside a cell. A table that a mission draws as a grid is read cell by cell, with no word that it is a table.
- No screen reader was used. The tags were read with a program, which shows what is in the file and not what a person hears. The files claim no standard of accessibility.
- The title of a card inside a page is not a heading.

## Pictures

`books/pictures/` holds the pictures. It is not in the repository yet: the pictures of Wen and Adi wait until the first sample has been looked at. Without a picture, a lead is a disc with a first letter, and a scene is a frame that says what the picture will show. So the books build either way.

The leads grow, so each circle has its own pictures of them. Those for Stages 1 and 2 are in `books/pictures/leads/`, and those of a later circle in a folder named after its stages, such as `leads/stages-3-4/`. Another person who speaks, such as a grandmother, is `people-<name>.png` in the same folder: a round portrait cut from a scene. A person may have a second portrait for another mood, such as `people-ah-ma-puzzled.png`.

A scene is drawn at 3:2, with its subject in the middle band, and the band is cut to the page's frame. The scenes of a mission are in a folder named after its stage, such as `stage-4/`. The pictures for all six missions are drawn. A scene that comes out as a close-up needs more height than a band gives. Then its frame is taller, or the picture stands at its own shape beside the words that open the page, as on the cipher page of Stage 11. A picture is checked at full size against the page it serves. Where a detail was wrong, the correction is drawn over it and the first version is kept beside it: one hand of suit for Stage 1, the flat sides of two yut sticks for Stage 4, and a conservator's bare hands for Stage 8. One scene was drawn again whole: in the dice scene of Stage 9 a parent held up a phone, and now nobody in it films. Its first drawing is kept beside it, and the portraits of two people are still cut from the first.

Mebi is drawn in code, by `tools/mascot.py`, as on the site.

## The solutions

The pages of the Solutions book are in `books/private/`, which is not in the repository. Without that folder, the build skips that book. `books/<volume>/solutions.typ` is here, and holds only the cover and the first pages.

A sum that the Solutions book prints is worked out by the mission's `book.facts.js`, and `tests/<mission>.book.logic.test.js` checks it a second way. That test also fails if the site renames a button or a sentence that the books quote.

## Trial packs

A trial pack is nine pages that a mentor fills in while trying one mission with learners, and sends back: a run sheet with a row for each session or week of the mission's plan, a mentor's report, and a sheet for each learner. `books/<volume>/trial-<mission>.typ` is the pack, and `books/typeset/trial.typ` lays it out. The build writes `books/out/huat-trial-<mission>.pdf` with the books of its volume, because the pack prints their page numbers.

| Pages | Sheet | Who keeps it |
|---|---|---|
| 1 and 2 | How the trial works, and What stays private | The mentor |
| 3 and 4 | Run sheet | It comes back |
| 5 to 8 | Mentor's report: the run, what happened, levels, two made-up records | It comes back |
| 9 | Learner's sheet, copied once for each learner | It comes back |

Printed on one side or on both, each sheet comes out whole. The learner's sheet is the last page, so it has no back.

The pack takes the plan, the twists, the level and the list of evidence from the mission's own page, so none of them is written twice. `<mission>/trial.typ` holds what is written by hand: the parts of the mission for the learner's sheet, what the shorter plan leaves out, and two made-up records. Every mentor who tries the mission gives a level to the same two records, which shows whether mentors reach the same level from the same evidence. `tests/trial.logic.test.js` works out each number in the records a second time.

A mentor may follow the shorter plan of a mission. So the report asks, for each piece of work, how many learners it was set for and how many finished it, and a dash means that it was not set. `short` in `<mission>/trial.typ` names the lines that the shorter plan leaves out or cuts down, and the page marks them. The twist has the answer "None", and a level may be a question mark.

Rules for a pack:

- It asks for no name of a learner, a family or a school. Learners are A, B, C. A run code, written by the person who gives the pack, ties a mentor's sheets together.
- It tells the mentor what to tell a learner first. A learner may say no to the sheets and still do the mission.
- The person who gives the pack writes on page 2 where the sheets go, who reads them and when they are destroyed. The pack cannot know these, so it leaves lines for them.
- A learner's words are printed in a book only after they are reworded, or after the learner and a parent have said yes.
- It says on the page that both records are made up. A record does not repeat the twist or the worked example of the story in the books, and it does nothing that the books tell a learner not to do.
- It claims no trial. The levels that the two records were written to show are not in this repository, so that a mentor decides alone.
- A sheet that comes back holds what learners said. It never goes into this repository.
- Every page carries the edition, `EDITION` in `books/typeset/look.typ`. Since Edition 8 one code covers the six packs and the 25 books: see "The edition" above. A pack prints page numbers of its books, so a change to a book can change a pack. The first packs, of 30 December 2026, had eight pages and no edition. Edition 2 has nine pages. Edition 3 changed the Stage 1 pack only: its shorter plan, and the page numbers that follow its books. Edition 4 changed the Stage 4 and Stage 11 packs: the names of the work that changed on the missions' pages, the two Stage 4 records, in which nobody now reports an adult's real choice, the first part named on the Stage 11 learner's sheet, and one page number of the Stage 11 guide. Edition 5 changed four packs after their missions' pages changed: page numbers of the Stage 5, Stage 8 and Stage 9 books, one new line of work in the Stage 8 pack, one renamed line in the Stage 9 pack, and the words of the second record in the Stage 8 and Stage 11 packs. Edition 6 changed the look of all six packs and none of their words: the lines to write on, the options to ring, the grids of the tables and the foot of each sheet are dark, so that a photocopy in black and white keeps them. Edition 7 did the same for the words that were printed in pale grey: a hint under a question, the note on the shorter plan and the note under a line of evidence are dark, and the address of the mission's page carries a hair of extra weight, so that a copy of a copy keeps its slashes and hyphens. The packs then gained bookmarks, page labels and words for their square code. No page of a pack looked different, so they stayed Edition 7. Edition 8 is the first that the books carry too. In a pack it added one sentence to page 1, which says to use the books of the same edition.

Without `books/private/`, a pack leaves out the page number of the Solutions book.

## Before a book is printed

- No class has tried these pages. The rows of "What a child may say" or "What a learner may say" in the Teaching guide, and the sample answers in the Solutions book, come from the design of the mission. Replace them with what learners say, once there is a trial. The second page of a trial pack's run sheet collects those words.
- A reader from Indonesia checks the two pages on suit. A reader from Korea checks the three pages on yut and Seollal. A reader from the Netherlands checks the three pages on King's Day.
- For The study helper, a Malay reader checks the eight lines on peribahasa and the ten questions about them, in the AI textbook and the Solutions book. They were not written by a Malay speaker. Readers who know the old books of Egypt, of Europe, of China and Japan, and of the Malay world check the two pages of the visit in the Activities book and the page of the Cybersecurity chapter that returns to it. A book conservator checks what Ms Nour says about her work. The sources are named in the Teaching guide.
- In The study helper the results of Adi's general AI tool, and the class's scores a week later, are made up for the story. A trial would replace them with real ones.
- For A draw anyone can check, a reader from Korea checks the two pages on the ladder game in the Activities book, the page of the Teaching guide on it, and the names Seoyeon and Dohyun. The facts about the game are from Wikipedia. A physicist checks the page of the Quantum chapter on the randomness beacon, which follows NIST's release of 11 June 2025.
- In A draw anyone can check the class's counts with cards and the story's draw are made up. The secret of the story's draw was picked so that the family who joined late gets a place, which is the trick that Step 4 teaches. The Teaching guide tells the mentor so. The Cybersecurity chapter supposes a guesser that tries a million secrets a second, and says that it is a supposition. A short Python loop made about 1.5 million fingerprints a second on the machine that built these books, in December 2026.
- For Harvest now, decrypt later, a reader from Scotland checks the two pages on the letters of Mary, Queen of Scots and on the census in the Activities book, the page of the Cybersecurity chapter that returns to them, and the name Isla. The sources are named in the Teaching guide. A physicist checks the two pages of the Activities book on arrows and on measurement, and the three pages of the Quantum chapter that follow them. The arrows are a simplified picture of amplitudes, and the die makes six results equally likely, which they are not on the machine. A cryptographer checks the table of kinds in the Activities book, and what the Solutions book says follows from each of Wen's eight rows.
- In Harvest now, decrypt later the two families, their records, Wen's inventory and the provider's reply are made up. The story's recorded message and its count of multiplications come from the site's own sums. The facts about standards, proposals and records of factoring were read at their sources in December 2026, and the mission's mentor notes give the date to read them again.
- Every page of the 25 books and six packs was put through a program that imitates a photocopier, in December 2026. No real copier was used, and the settings are guesses. The pages of Stages 1 and 4, and one sheet of a trial pack, were looked at in four settings: a grey print, a usual copy, a copy in black and white only, and a copy of that copy. All 31 files were then measured at the last two by `books/tools/copytest.py`, which counts how much of the ink of each run of words each copy keeps. The imitation leans towards a pale copy: every stroke gets a little thinner at each copy, and a real machine may thicken strokes. In a copy in black and white, no run of words in the body of a page keeps less than half of its ink. In a copy of that copy the learners' books and the packs hold too, and these thin: the small tables of answers in the Solutions books, and a few small notes in the Teaching guides. A thin rule of a table can drop out there as well. So copy from a print of the file, and not from a copy. The running head of a book page is pale and small, and a copy in black and white loses it. The foot line is dark, and both copies keep it. The program measures words only. A story picture loses its colours in such a copy. The 19 large pictures of the Textbooks and the Activities books were looked at as a first copy, and each can still be read as a line drawing. Nobody has looked at them in a copy of a copy. Before a print run, copy these on a real machine at its lightest and darkest settings: the twenty boxes of the Stage 1 Activities book, the Stage 4 pages with bars, sticks and small charts, the Stage 8 page of marks to ring, the Stage 9 program and its ladder, the Stage 11 page of arrows, and a sheet of a pack. The sources were then searched for every box that is filled only on a condition, 59 places, and the doubtful ones were looked at in both copies. Six sentences pointed at a box by its tint or its fill, which such a copy turns white, and two drawings told boxes apart by a tint alone. Each of the seven drawings now has a mark that a copy keeps, and the sentences name it.
- A person who uses a screen reader listens to one learner's book, one mentor's book and the entry page. See "What is not done" under "On a screen".
- The built files are not in the repository. If they are put online, each file is listed with its mission first, as on the entry page, because the file names give only stages and areas.
- Speakers of Hokkien, Mandarin, Malay and Tamil say the name Mebi aloud. An illustrator checks Mebi against known characters.
- A Malay Singaporean reader checks the name Adi.
- Each mission's facts and links have a date to check them again. It is in the mission's mentor notes, and in the Teaching guide.

## Licence

As for the site: CC BY-NC-SA 4.0 for words and pictures, and MIT for the code. The three typefaces are under the SIL Open Font License 1.1.
