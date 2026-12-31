// The first pages of an area textbook, which all six share: how the book works, what it leans on, and the page that opens
// a part. A book file in books/areas imports this beside kit.typ and story.typ.
#import "kit.typ": *
#import "story.typ": *

// The file name of an area's textbook, and the name that its ideas' homes carry in books/ideas/homes.json.
#let area-id(area) = AREA-BOOKS.at(area) + "-textbook"
// The stages of a part, as two numbers.
#let part-stages(n) = (2 * n + 5, 2 * n + 6)

// ---------- Start here ----------
// opens is the first part that the book holds. The two leads are 13 and 14 in Part 1, and two years older in each part after it.
#let area-start(area, opens: 1) = {
  page-title(above: [Start here], level: 1)[How this book works]
  spread(
    // The sentence names the parts that this book holds, read from the parts themselves, so it cannot say more than is there.
    context {
      let held = query(<part>).map(p => p.value.n).dedup().sorted()
      let so-far = if held.len() == 1 [, and Part #held.first() is written so far] else if held.len() == 2 [, and Parts #held.first() and #held.last() are written so far]
      [This book follows one area, #area, from Stage 7 to Stage 12. It has three parts#so-far. Each part is for two stages, and takes the colour of its circle.]
    },
    grid(columns: (1fr, 1fr, 1fr), column-gutter: 3mm, ..(1, 2, 3).map(n => {
      let c = part-circle(n)
      block(width: 100%, inset: (x: 4mm, y: 3.4mm), radius: R, fill: c.colour, stroke: 1.3pt + edge, {
        set par(leading: 0.5em)
        h-display(1.1em)[Part #n]
        linebreak()
        text(size: 0.9em, weight: 600, c.stages)
        linebreak()
        text(size: 0.84em, c.name)
      })
    })),
    [#text(weight: 700)[You do not start here.] Each chapter goes with a mission. You try the mission first, in your Activities book: you build, measure and test. A dashed box at the foot of a page there tells you when to read a page here. Read with your own results beside you.],
    grid(columns: (auto, 1fr), column-gutter: 5mm, align: (left + horizon, left + horizon),
      stack(dir: ltr, spacing: 3mm, lead("wen", size: 24mm), lead("adi", size: 24mm)),
      [#text(weight: 700)[Wen and Adi did the same missions.] They are neighbours and classmates, and in Part #opens they are #(2 * opens + 11) and #(2 * opens + 12). Each chapter shows what they found, and gives a name to something that you have just seen for yourself.]),
    mebi-asks[I ask, and I never tell. What will you do with a question that has no answer on the page?],
    [#text(weight: 700)[Some pages have a box named “You have met this”.] It gives an idea from an earlier stage, or from another course, in one sentence, and says where its home is. If you have not met the idea before, that sentence is enough to go on.])
  pagebreak()
}

// ---------- What this book leans on ----------
#let area-leans() = {
  page-title(above: [Start here], level: 1)[What this book leans on]
  [Each idea in these books has one home: the page that teaches it. A later page leans on the idea, and does not teach it again. These are the ideas from earlier stages and from other books that this book leans on, with the home of each.]
  v(3mm)
  leans-table()
  pagebreak()
}

// ---------- the page that opens a part ----------
// chapters is a list of (title, mission, stage, mark): the chapters of the part that the book holds, in order.
#let part-opener(area, n, chapters) = context {
  let c = part-circle(n)
  let a = area-of(area)
  let mine = HOMES.pairs().filter(((k, h)) => h.home == area-id(area) and part-stages(n).contains(h.stage))
  block(width: 100%, radius: R + 1.4mm, fill: c.colour, stroke: 1.3pt + edge, inset: (x: 7mm, y: 7mm), {
    grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
      text(size: 0.66em, weight: 700, tracking: 0.06em, fill: edge, upper[#a.name #sym.dot.c #c.stages #sym.dot.c #c.name]), chip(area, size: 0.62em))
    v(2mm)
    titled(1, [Part #n: #c.stages], h-display(3em, [Part #n], weight: 800))
  })
  v(5mm)
  sub-title[Chapters]
  table(columns: (1fr, auto, auto), stroke: none, inset: (x: 2.4mm, y: 2.4mm), align: (left + horizon, left + horizon, right + horizon),
    table.hline(stroke: 1.1pt + edge),
    ..chapters.map(ch => (text(weight: 700, ch.title), text(size: 0.9em)[Stage #ch.stage, with the mission #ch.mission], text(features: ())[#page-of(AREA-BOOKS.at(area), ch.mark)], table.hline(stroke: 0.6pt + hair))).flatten())
  if mine.len() > 0 {
    v(3mm)
    sub-title[What this part teaches]
    [Each line is one thing that this part is the home of. The word before it is one of nine ideas that come back at every stage.]
    v(2mm)
    set text(size: 0.92em)
    set par(leading: 0.5em)
    table(columns: (auto, 1fr, auto), stroke: none, inset: (x: 2.4mm, y: 2.2mm), align: (left + top, left + top, right + top),
      fill: (x, y) => if y == 0 { tint(c.colour, 55) } else { white },
      table.hline(stroke: 1.1pt + edge), text(weight: 700)[Idea], text(weight: 700)[In one sentence], text(weight: 700)[Page], table.hline(stroke: 1.1pt + edge),
      ..mine.sorted(key: ((k, h)) => { let p = REFS.at(h.space, default: (:)).at(h.mark, default: 0); p }).map(((k, h)) => (text(weight: 600, idea-name(k)), h.says, text(features: ())[#REFS.at(h.space, default: (:)).at(h.mark, default: "?")], table.hline(stroke: 0.6pt + hair))).flatten(),
      table.hline(stroke: 1.1pt + edge))
  }
  pagebreak()
}
