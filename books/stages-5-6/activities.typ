// HUAT, Stages 5 and 6, the circle named My school: the activities book. It is the learner's own book to write in.
// Each mission brings its own pages from <mission>/book.typ. Build it with: python3 books/tools/build.py stages-5-6
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/second-hand-sale/book.typ" as shs
#show: book.with(kind: "activities", circle: 3)

#cover("activities", 3, note: [Mission: The second-hand sale])
#imprint("activities", 3, lines: (
  [This is the learner's own book. The learner writes, counts and works things out in it, beside a mentor: a teacher, a parent or a volunteer in a community group.],
  [Every page runs on paper and a pencil. The sale itself needs an adult who holds the money.],
  [This book holds one mission: The second-hand sale, for Stage 5. Its page on the site is #link(shs.m.address)[#shs.m.address.replace("https://", "")].],
))
#counter(page).update(1)

// ---------- Start here ----------
#page-title(above: [Start here], level: 1)[This book is yours]
#spread(
  [Write in it. Work things out in it. Use a pencil, so that you can change your mind.],
  [Mebi's tail shows where you are.],
  stack(spacing: 4mm, ..(
    ("ask", [Think first], [Try on your own, before any help.]),
    ("again", [Not yet], [Try again, a different way.]),
    ("found", [Done], [It worked, and you can show how.]),
    ("pass", [Pass it on], [Show someone what you found.]),
  ).map(((mark, name, line)) => block(width: 100%, inset: (x: 4mm, y: 3mm), radius: R, fill: white, stroke: 1.1pt + edge,
    grid(columns: (auto, 1fr), column-gutter: 5mm, align: horizon, mebi(mark, circle: 3, size: 30mm), [#h-display(1.2em, name) \ #line])))),
  [This mission is for a team of three to five. Each of you writes in your own book.])
#pagebreak()

#shs.activities()
