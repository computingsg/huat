// Idea: Learning. One of the nine ideas that do not expire.
// Every visit to this idea is in this file, in stage order, so that a later visit builds on the earlier ones and does not repeat them.
// A visit takes its drawings and numbers from the mission where it happens, so nothing here states a count by hand.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

// Stage 1, in Scissors paper stone. The first visit: a chart is made from examples, and what it learned can be wrong.
#let stage-1(examples: none, learned: none, guess: none, asks: none) = idea-page("Learning", areas: ("AI",), {
  teach("learning/from-examples", 1)
  page-title[A chart that learns]
  par[Wen's 20 throws are examples. Adi's chart is made from them. That is learning from examples.]
  v(1fr)
  align(center, grid(columns: 5, column-gutter: 2.4mm, align: horizon,
    labelled([20 examples], examples), arrow(length: 8mm), labelled([What the chart learned], learned), arrow(length: 8mm), labelled([A guess], guess)))
  v(1fr)
  par[A machine can learn this way too. What it learns can be wrong, so we test it.]
  v(1fr)
  mebi-asks(asks)
  v(0.4fr)
})
