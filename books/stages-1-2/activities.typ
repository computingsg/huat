// HUAT, Stages 1 and 2, the circle named Me: the activities book. It is the learner's own book to write in.
// Each mission brings its own pages from <mission>/book.typ. Build it with: python3 books/tools/build.py stages-1-2
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/scissors-paper-stone/book.typ" as sps
#show: book.with(kind: "activities", circle: 1)

#cover("activities", 1, note: [Mission: Scissors paper stone])
#imprint("activities", 1, lines: (
  [This is the learner's own book. A mentor reads each page aloud, and the learner writes, draws and counts. A mentor is a teacher, a parent or a volunteer in a community group.],
  [Every page runs on paper and cards. No screen is needed. The Teaching guide lists what to bring.],
  [This book holds one mission: Scissors paper stone, for Stage 1. Its page on the site is #link(sps.m.address)[#sps.m.address.replace("https://", "")].],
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
    grid(columns: (auto, 1fr), column-gutter: 5mm, align: horizon, mebi(mark, circle: 1, size: 30mm), [#h-display(1.2em, name) \ #line])))),
  [A wrong guess is not a mistake here. You are finding out.])
#pagebreak()

#sps.activities()
