// HUAT, Stages 5 and 6, the circle named My school: the textbook. A learner and a mentor read it together.
// Each mission brings its own pages from <mission>/book.typ. Build it with: python3 books/tools/build.py stages-5-6
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/second-hand-sale/book.typ" as shs
#show: book.with(kind: "textbook", circle: 3)

#cover("textbook", 3, note: [Mission: The second-hand sale])
#imprint("textbook", 3, lines: (
  [A learner reads this book together with a mentor: a teacher, a parent or a volunteer in a community group. The Activities book is the one to write in.],
  [This book holds one mission: The second-hand sale, for Stage 5. Its page on the site is #link(shs.m.address)[#shs.m.address.replace("https://", "")].],
  [Stages are not ages. Stage 5 is usually at about age 11. A learner starts at the stage that fits what they can already do.],
))
#counter(page).update(1)

// ---------- Start here ----------
#page-title(above: [Start here], level: 1)[Who is in this book]
// The leads are drawn large where their pictures for this circle are here, and as small discs with a letter where they are not.
#let drawn = have(leads-dir(3) + "wen-standing.png") and have(leads-dir(3) + "adi-standing.png")
#v(2mm)
#align(center, grid(columns: 3, column-gutter: 12mm, align: bottom,
  lead("wen", face: "standing", size: if drawn { 96mm } else { 40mm }), lead("adi", face: "standing", size: if drawn { 96mm } else { 40mm }),
  stack(spacing: 1.2mm, mebi("ask", circle: 3, size: if drawn { 50mm } else { 40mm }), align(center, text(size: 0.62em, weight: 700, fill: edge)[Mebi]))))
#v(6mm)
Wen and Adi are 11. They are neighbours in a block of flats in Singapore, and they are in the same Primary 5 class.

Fenna is new in their class. Her family has come from the Netherlands for a year. Mrs Nair is their teacher.

Mebi goes where they go. Mebi asks questions, and never tells the answer.

In this book, you work beside them. This mission is for a team of three to five, so find your team first.
#pagebreak()

#page-title(above: [Start here], level: 1)[How a mission goes]
A mission is a project for real people. It takes a few weeks, and it has six steps.
#v(2mm)
#let lines = ([Find the people the work is for. Ask what they need.], [Try by yourself first, before any help or any tool.], [Look at three ways to do it. Choose one, and say why.], [Make it. Test it. Then try to break it.], [Something changes, and your plan has to change too.], [Say what you found. Hand it on to the next team.])
#context stack(spacing: 3.2mm, ..shs.m.steps.zip(lines).map(((s, l)) => block(width: 100%, inset: (x: 4mm, y: 2.6mm), radius: R, fill: white, stroke: 1.1pt + edge,
  grid(columns: (auto, auto, 1fr), column-gutter: 4mm, align: horizon,
    box(width: 12mm, height: 12mm, radius: 50%, fill: cc(), stroke: 1.1pt + edge, align(center + horizon, step-icon(s.key, size: 6.8mm, colour: edge))),
    h-display(1.5em, str(s.n)),
    [#h-display(1.05em, s.name) \ #l]))))
#v(2mm)
Two questions run through every mission. Can I trust it, and can others trust me? What good will I do with it?
#pagebreak()

#shs.textbook()
