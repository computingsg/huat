// Idea: Chance. One of the nine ideas that do not expire.
// Every visit to this idea is in this file, in stage order, so that a later visit builds on the earlier ones and does not repeat them.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

// Stage 1, in Scissors paper stone. The first visit: a die has no favourite and no memory. The learner counts it, and does not
// have to explain it yet. told and so are the site's own sentences; many is a list of (how many rolls, their three bars).
#let stage-1(told: none, so: none, many: (), asks: none) = idea-page("Chance", areas: ("Quantum",), {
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
