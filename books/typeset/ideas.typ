// One home for each idea.
// Nine ideas come back at stage after stage: steps, models, learning, evidence, adversaries, proof, agreement, chance and value.
// Each visit teaches one thing about its idea that is new at that stage. The page that teaches it is that thing's home, and
// books/ideas/homes.json lists every home: what the page says in one sentence, the book it is in and its stage.
// A home can also be outside these books, in a lesson of another computing.sg course that a mission draws on.
//   teach(key, stage)         marks the page that is the home
//   lean(key, stage)          marks a page that uses the thing without teaching it again
//   recall(key, stage, ask)   is a lean that the reader sees: the one sentence, where its home is, and a question
// books/tools/build.py reads the marks of every book and stops the build when something is taught twice, when a home has
// no page, or when a page leans on something that comes later. From Stage 7 the textbooks go by area, and this is what
// lets a later book return to an idea without a second copy of it.
#import "look.typ": *
#import "page.typ": h-display, circle-no, page-of, REFS
#import "blocks.typ": R, cc

#let HOMES = json("/books/ideas/homes.json")
#let home-of(key) = { let h = HOMES.at(key, default: none); if h == none { panic("books/ideas/homes.json has no idea named " + key) }; h }
// The idea that a key belongs to: "chance/rough-range" is about Chance.
#let idea-name(key) = { let n = key.split("/").first(); upper(n.first()) + n.slice(1) }
#let idea-mark(kind, key, stage) = { let h = home-of(key); context [#metadata((kind: kind, idea: key, stage: stage, at: here().page())) <idea>] }
#let teach(key, stage) = idea-mark("teach", key, stage)
#let lean(key, stage) = idea-mark("lean", key, stage)
// Where a home is, in words. A home in a book of the same build gets its page number.
#let home-words(h) = {
  if h.home == "outside" { if "address" in h { link(h.address, h.where) } else { h.where } }
  else if "mark" in h and REFS.at(h.space, default: (:)).at(h.mark, default: none) != none [#h.where, #page-of(h.space, h.mark)]
  else { h.where }
}
// The reader meets an earlier idea again: its one sentence, where its home is, and a question that joins it to this page.
// It never teaches the idea a second time, so its own words stay short.
#let recall(key, stage, ask) = {
  let home = home-of(key)   // not named h: this function calls h() for a space
  lean(key, stage)
  context block(width: 100%, breakable: false, radius: R, fill: tint(cc(), 14), stroke: 0.9pt + edge, inset: (x: 4mm, y: 3.2mm), {
    set par(leading: 0.55em, spacing: 0.7em)
    block(below: 0.6em, grid(columns: (auto, 1fr), column-gutter: 0.6em, align: (left + horizon, right + horizon),
      box(inset: (x: 0.7em, y: 0.28em), radius: 1em, fill: white, stroke: 0.9pt + edge,
        text(font: display, weight: 700, size: 0.76em, fill: edge)[#icon(LOOK.icons.keep, size: 1em, colour: edge) #h(0.15em) #if home.home == "outside" [You may have met this] else [You have met this]: #idea-name(key)]),
      text(size: 0.76em, weight: 600, fill: muted, home-words(home))))
    par(home.says)
    if ask != none { par(text(weight: 600, ask)) }
  })
}
// Every earlier idea that a book leans on, as a table for its first pages. It reads the book's own marks, so it cannot fall behind.
#let leans-table(size: 0.9em) = context {
  let keys = query(<idea>).map(m => m.value).filter(v => v.kind == "lean").map(v => v.idea).dedup()
  let rows = keys.map(k => (k, home-of(k))).sorted(key: ((k, h)) => h.stage)
  let colour = cc()
  set text(size: size)
  set par(leading: 0.5em)
  table(columns: (auto, 1fr, auto), stroke: none, inset: (x: 2.4mm, y: 2mm), align: left + top,
    fill: (x, y) => if y == 0 { tint(colour, 55) } else { white },
    table.hline(stroke: 1.1pt + edge), text(weight: 700)[Idea], text(weight: 700)[What it said], text(weight: 700)[Where],
    table.hline(stroke: 1.1pt + edge),
    ..rows.map(((k, h)) => (text(weight: 600, idea-name(k)), h.says, home-words(h), table.hline(stroke: 0.6pt + hair))).flatten(),
    table.hline(stroke: 1.1pt + edge))
}
