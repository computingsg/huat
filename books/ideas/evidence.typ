// Idea: Evidence. One of the nine ideas that do not expire.
// Every visit to this idea is in this file, in stage order, so that a later visit builds on the earlier ones and does not repeat them.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

// Stage 1, in Scissors paper stone. The first visit: one good score is a clue, and luck can give one too.
// luck comes from the mission's sums: five games of pure guessing from a seeded generator, and how often luck gives 5 or more.
#let stage-1(luck, asks: none) = idea-page("Evidence", areas: ("AI",), {
  page-title[Is one good score enough?]
  par[A computer played five games of ten rounds. It had no chart. It just guessed.]
  v(1fr)
  context align(center, stack(dir: ltr, spacing: 4mm, ..luck.five.enumerate().map(((i, n)) => {
    let good = n >= 5
    box(width: 27mm, inset: (y: 4mm), radius: R, fill: if good { cc() } else { white }, stroke: (if good { 2.2pt } else { 1.1pt }) + edge,
      align(center, stack(spacing: 2.2mm, text(size: 0.62em, weight: 700, fill: if good { edge } else { muted })[Game #(i + 1)], h-display(1.9em, str(n)), text(size: 0.66em, weight: 600)[right])))
  })))
  v(1fr)
  par[By luck alone, about one game in #luck.fiveOrMore gets 5 or more right.]
  par[So one good score is a clue. It is not proof yet. Adi tests his chart again on another day.]
  v(1fr)
  mebi-asks(asks)
  v(0.5fr)
})
