// HUAT, Stages 9 and 10, the circle named Singapore: the activities book. It is the learner's own book to write in.
// From Stage 7 the learner tries here first, and reads afterwards in the textbook of an area (books/areas).
// Each mission brings its own pages from <mission>/book.typ. Build it with: python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/a-draw-anyone-can-check/book.typ" as dc
#show: book.with(kind: "activities", circle: 5)

#cover("activities", 5, note: [Mission: A draw anyone can check])
#imprint("activities", 5, code: true, lines: (
  [This is the learner's own book. The learner works things out, builds and tests in it, beside a mentor: a teacher, a parent or a volunteer in a community group.],
  [From Stage 7 the textbooks go by area. This book points to three of them, the Quantum textbook, the Web3 textbook and the Cybersecurity textbook, and says when to read each page.],
  [Every part runs on paper, with a pencil, two dice, an envelope and a pack of cards. Where the site has a tool, a square code opens it.],
  [This book holds one mission: A draw anyone can check, for Stage 9. Its page on the site is #link(dc.m.address)[#dc.m.address.replace("https://", "")].],
))
#counter(page).update(1)

// ---------- Start here ----------
#page-title(above: [Start here], level: 1)[This book is yours]
#spread(
  [Write in it. Work things out in it. Use a pencil, so that you can change your mind.],
  [Mebi's tail shows where you are.],
  stack(spacing: 3.4mm, ..(
    ("ask", [Think first], [Try on your own, before any help and before any AI tool.]),
    ("again", [Not yet], [Try again, a different way.]),
    ("found", [Done], [It worked, and you can show how.]),
    ("pass", [Pass it on], [Show someone what you found, even when it is worse than you hoped.]),
  ).map(((mark, name, line)) => block(width: 100%, inset: (x: 4mm, y: 2.6mm), radius: R, fill: white, stroke: 1.1pt + edge,
    grid(columns: (auto, 1fr), column-gutter: 5mm, align: horizon, mebi(mark, circle: 5, size: 26mm), [#h-display(1.2em, name) \ #line])))),
  [This mission is for people who cannot see inside a draw: a parent, and the entrants of one small draw that you will run. You work beside a classmate, and each of you writes in your own book.])
#pagebreak()

#page-title(above: [Start here], level: 1)[Two kinds of book]
#spread(
  [From Stage 7, you work with two kinds of book.],
  grid(columns: (1fr, 1fr), column-gutter: 5mm,
    build(title: "This Activities book", d: KINDS.activities.icon)[It is for Stages 9 and 10. You try things here first, with your own sums and your own work.],
    card(title: [A textbook for each area], inset: 4.6mm)[#chip("Quantum", size: 0.7em) #h(0.3em) #chip("Web3", size: 0.7em) #h(0.3em) #chip("Cybersecurity", size: 0.7em) \ Each one runs from Stage 7 to Stage 12, in three parts. Part 2 is for Stages 9 and 10. You read it after you have tried.]),
  [So the order is: try first, read after. When you open the textbook, you already have a result of your own. The page shows what Wen and Adi found when they did the same, and gives a name to what you have both seen.],
  { [A dashed box like this one, at the foot of a page, tells you what to read and when.]
    v(2mm)
    read-after("Quantum", "d9-qua", last: "d9-run") },
  [Wen and Adi are neighbours and classmates. In this book they are 15, in Secondary 3. Mebi rides in a school bag, asks questions, and never tells.],
  [The mission in this book uses three textbooks: Quantum, Web3 and Cybersecurity. Its fourth area is Informatics, which has no textbook of its own. Where a page needs a lesson on writing programs, it names one that is free to open.])
#pagebreak()

#dc.activities()
