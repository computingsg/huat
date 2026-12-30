// Idea: Chance. One of the nine ideas that do not expire.
// Every visit to this idea is in this file, in stage order, so that a later visit builds on the earlier ones and does not repeat them.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

// Stage 1, in Scissors paper stone. The first visit: a die has no favourite and no memory. The learner counts it, and does not
// have to explain it yet. told and so are the site's own sentences; many is a list of (how many rolls, their three bars).
#let stage-1(told: none, so: none, many: (), asks: none) = idea-page("Chance", areas: ("Quantum",), {
  teach("chance/no-favourite", 1)
  page-title[A partner with no favourite]
  told
  v(1fr)
  grid(columns: (1fr,) * many.len(), column-gutter: 5mm, ..many.map(((n, drawn)) => block(width: 100%, inset: 4mm, radius: R, fill: white, stroke: 1.1pt + edge, {
    block(below: 0.7em, h-display(1em)[#n rolls])
    drawn
  })))
  v(1fr)
  so
  v(1fr)
  mebi-asks(asks)
  v(0.5fr)
})

// Stage 4, in Roll a passphrase. The second visit: a die has no memory, so its lists have repeats, and a list with none is rare.
// Stage 1 counted a die. Here the learner has just failed to copy one, and sees why. dots is the mission's picture of 100 lists
// of twenty fair rolls, by how many times a number comes twice in a row. never is how many of the 100 have no such pair,
// and expect is how many pairs a list has on average. Both come from the mission's sums.
#let stage-4(dots: none, never: 3, expect: 3, asks: none) = idea-page("Chance", areas: ("Quantum",), {
  teach("chance/no-memory", 4)
  page-title[What chance looks like]
  par[A die has no memory. It does not know what it rolled last. So the same number can come twice in a row, or even three times.]
  v(1fr)
  dots
  v(1fr)
  par[Out of 100 lists of twenty fair rolls, only about #never have no number twice in a row. Most have about #expect such pairs.]
  par[A person remembers the last number, and steers away from it. That is how a list from a head gives itself away.]
  v(1fr)
  mebi-asks(asks)
  v(0.4fr)
})
