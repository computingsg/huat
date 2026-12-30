// Idea: Proof. One of the nine ideas that do not expire.
// Every visit to this idea is in this file, in stage order, so that a later visit builds on the earlier ones and does not repeat them.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

// Stage 5, in The second-hand sale. A proof is something that you can check for yourself.
// shown is the mission's drawing of the keeper's record beside a seller's paper. why is a list of three
// (what is done, what follows from it).
#let stage-5(shown: none, why: (), so: none, asks: none) = idea-page("Proof", areas: ("Web3", "Informatics"), {
  teach("proof/check-it-yourself", 5)
  page-title[Check it yourself]
  par[A proof is something that you can check for yourself. You do not have to trust the person who shows it to you.]
  v(1fr)
  shown
  v(1fr)
  context stack(spacing: 2.8mm, ..why.enumerate().map(((i, (does, then))) => block(width: 100%, inset: (x: 4mm, y: 2.8mm), radius: R, fill: white, stroke: 1.1pt + edge,
    grid(columns: (auto, 1fr), column-gutter: 4mm, align: (center + horizon, left + horizon),
      box(width: 10mm, height: 10mm, radius: 50%, fill: cc(), stroke: 1.1pt + edge, align(center + horizon, h-display(1.05em, str(i + 1)))),
      { block(below: 0.45em, text(weight: 700, does)); text(size: 0.9em, then) }))))
  v(1fr)
  so
  v(1fr)
  mebi-asks(asks)
  v(0.4fr)
})
