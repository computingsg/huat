// Idea: Agreement. One of the nine ideas that do not expire.
// Every visit to this idea is in this file, in stage order, so that a later visit builds on the earlier ones and does not repeat them.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

// Stage 5, in The second-hand sale. An agreement is a promise that both sides make before anything happens.
// promises is a list of three (the promise, who it is made to and what it says), written by the mission from its story.
#let stage-5(promises: (), so: none, asks: none) = idea-page("Agreement", areas: ("Financial literacy", "Web3"), {
  teach("agreement/before-not-after", 5)
  page-title[Agree before, not after]
  par[An agreement is a promise that both sides make before anything happens. This sale holds three.]
  v(1fr)
  context stack(spacing: 3.4mm, ..promises.enumerate().map(((i, (name, says))) => block(width: 100%, inset: (x: 4mm, y: 3.2mm), radius: R, fill: white, stroke: 1.1pt + edge,
    grid(columns: (auto, 1fr), column-gutter: 4mm, align: (center + horizon, left + horizon),
      box(width: 11mm, height: 11mm, radius: 50%, fill: cc(), stroke: 1.1pt + edge, align(center + horizon, h-display(1.1em, str(i + 1)))),
      { block(below: 0.5em, text(weight: 700, name)); text(size: 0.9em, says) }))))
  v(1fr)
  so
  v(1fr)
  mebi-asks(asks)
  v(0.4fr)
})
