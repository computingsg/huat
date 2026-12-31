// HUAT, Stages 3 and 4, the circle named Family and friends: the activities book. It is the learner's own book to write in.
// Each mission brings its own pages from <mission>/book.typ. Build it with: python3 books/tools/build.py stages-3-4
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/roll-a-passphrase/book.typ" as rap
#show: book.with(kind: "activities", circle: 2)

#cover("activities", 2, note: [Mission: Roll a passphrase])
#imprint("activities", 2, lines: (
  [This is the learner's own book. The learner writes, counts and draws in it, beside a mentor: a teacher, a parent or a volunteer in a community group.],
  [Every page runs on paper, a pencil and one die. The one exception is the chatbot test, which the mentor runs.],
  [This book holds one mission: Roll a passphrase, for Stage 4. Its page on the site is #link(rap.m.address)[#rap.m.address.replace("https://", "")].],
))
#counter(page).update(1)

// ---------- Start here ----------
#page-title(above: [Start here], level: 1)[This book is yours]
#spread(
  [Write in it. Draw in it. Use a pencil, so that you can change your mind.],
  [Mebi's tail shows where you are.],
  stack(spacing: 4mm, ..(
    ("ask", [Think first], [Try on your own, before any help.]),
    ("again", [Not yet], [Try again, a different way.]),
    ("found", [Done], [It worked, and you can show how.]),
    ("pass", [Pass it on], [Show someone what you found.]),
  ).map(((mark, name, line)) => block(width: 100%, inset: (x: 4mm, y: 3mm), radius: R, fill: white, stroke: 1.1pt + edge,
    grid(columns: (auto, 1fr), column-gutter: 5mm, align: horizon, mebi(mark, circle: 2, size: 30mm), [#h-display(1.2em, name) \ #line])))),
  [Never write a real password or passphrase in this book. Every passphrase in it is for practice.])
#pagebreak()

#rap.activities()
