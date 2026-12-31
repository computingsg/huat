// HUAT, Stages 1 and 2, the circle named Me: the textbook. A learner and a mentor read it together.
// Each mission brings its own pages from <mission>/book.typ. Build it with: python3 books/tools/build.py stages-1-2
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/scissors-paper-stone/book.typ" as sps
#show: book.with(kind: "textbook", circle: 1)

#cover("textbook", 1, note: [Mission: Scissors paper stone])
#imprint("textbook", 1, lines: (
  [A learner reads this book together with a mentor: a teacher, a parent or a volunteer in a community group. The Activities book is the one to write in.],
  [This book holds one mission: Scissors paper stone, for Stage 1. Its page on the site is #link(sps.m.address)[#sps.m.address.replace("https://", "")].],
  [Stages are not ages. Stage 1 is usually at about age 7. A learner starts at the stage that fits what they can already do.],
))
#counter(page).update(1)

// ---------- Start here ----------
#page-title(above: [Start here], level: 1)[Who is in this book]
#v(2mm)
#align(center, grid(columns: 3, column-gutter: 12mm, align: bottom,
  lead("wen", face: "standing", size: 96mm), lead("adi", face: "standing", size: 96mm),
  stack(spacing: 1.2mm, mebi("ask", circle: 1, size: 50mm), align(center, text(size: 0.62em, weight: 700, fill: edge)[Mebi]))))
#v(6mm)
Wen and Adi are 7. They are neighbours in a block of flats in Singapore.

Mebi goes where they go. Mebi asks questions, and never tells the answer.

In this book, you work beside them.
#pagebreak()

#page-title(above: [Start here], level: 1)[How a mission goes]
A mission is a project for a real person. It has six steps.
#v(3mm)
#let lines = ([Meet the person. Ask first.], [Try by yourself, before any help.], [Look at three ways. Choose one.], [Make it. Test it. Try to break it.], [Something changes.], [Say what you found. Hand it on.])
#context stack(spacing: 4.2mm, ..sps.m.steps.zip(lines).map(((s, l)) => block(width: 100%, inset: (x: 4mm, y: 3.2mm), radius: R, fill: white, stroke: 1.1pt + edge,
  grid(columns: (auto, auto, 1fr), column-gutter: 4mm, align: horizon,
    box(width: 13mm, height: 13mm, radius: 50%, fill: cc(), stroke: 1.1pt + edge, align(center + horizon, step-icon(s.key, size: 7.4mm, colour: edge))),
    h-display(1.5em, str(s.n)),
    [#h-display(1.05em, s.name) \ #l]))))
#pagebreak()

#sps.textbook()
