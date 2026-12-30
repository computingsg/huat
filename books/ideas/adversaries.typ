// Idea: Adversaries. One of the nine ideas that do not expire.
// Every visit to this idea is in this file, in stage order, so that a later visit builds on the earlier ones and does not repeat them.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

// Stage 4, in Roll a passphrase. The first visit: to test a secret, think as the person who wants to break it.
// habits is a list of three (what an attacker does, an example from the mission). The mission writes the examples,
// because they come from its story: a lucky number, a well-known trick, a count of tries.
#let stage-4(habits: (), so: none, asks: none) = idea-page("Adversaries", areas: ("Cybersecurity",), {
  teach("adversaries/think-like-the-attacker", 4)
  page-title[Think like the attacker]
  par[An attacker is someone who wants to get in. To test a secret, think the way they do.]
  v(1fr)
  context stack(spacing: 3.4mm, ..habits.enumerate().map(((i, (does, example))) => block(width: 100%, inset: (x: 4mm, y: 3.2mm), radius: R, fill: white, stroke: 1.1pt + edge,
    grid(columns: (auto, 1fr), column-gutter: 4mm, align: (center + horizon, left + horizon),
      box(width: 11mm, height: 11mm, radius: 50%, fill: cc(), stroke: 1.1pt + edge, align(center + horizon, h-display(1.1em, str(i + 1)))),
      { block(below: 0.5em, text(weight: 700, does)); text(size: 0.86em, example) }))))
  v(1fr)
  so
  v(1fr)
  mebi-asks(asks)
  v(0.4fr)
})
