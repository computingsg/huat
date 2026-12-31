// Idea: Value. One of the nine ideas that do not expire.
// Every visit to this idea is in this file, in stage order, so that a later visit builds on the earlier ones and does not repeat them.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

// Stage 5, in The second-hand sale. A price is a number on a sticker. What a thing is worth depends on who holds it.
// numbers is a list of three (a price, what it is), from the mission's story: what the thing cost new, one learner's
// first price, and the middle of what buyers named.
#let stage-5(numbers: (), asks: none) = idea-page("Value", areas: ("Financial literacy",), {
  teach("value/worth-depends-on-who", 5)
  page-title[What is a thing worth?]
  par[One storybook, and three numbers for it.]
  v(1fr)
  context grid(columns: (1fr,) * numbers.len(), column-gutter: 3.4mm, ..numbers.enumerate().map(((i, (price, what))) => block(width: 100%, inset: (x: 3mm, y: 4mm), radius: R,
    fill: if i == numbers.len() - 1 { cc() } else { white }, stroke: (if i == numbers.len() - 1 { 2pt } else { 1.1pt }) + edge,
    align(center, stack(spacing: 2.6mm, h-display(1.7em, price), par(leading: 0.45em, text(size: 0.78em, weight: 600, what)))))))
  v(1fr)
  par[The price is not inside the book. A family that has finished the book will let it go for little. A child who has not read it will pay more than that.]
  v(1fr)
  // one line of money: the least the seller will take, the most the buyer will pay, and the prices between them
  context {
    let w = 150mm
    let (a, b) = (0.2, 0.8)
    let lab(body) = par(leading: 0.42em, text(size: 0.72em, weight: 600, body))
    align(center, box(width: w, height: 31mm, {
      place(dy: 15.2mm, line(length: w, stroke: (paint: edge, thickness: 1.2pt, cap: "round")))
      place(dx: a * w, dy: 11mm, rect(width: (b - a) * w, height: 8.4mm, radius: 1.4mm, fill: cc(), stroke: 1.2pt + edge))
      place(dx: a * w, dy: 11mm, box(width: (b - a) * w, height: 8.4mm, align(center + horizon, text(size: 0.74em, weight: 700)[a price here helps both])))
      place(dx: a * w, dy: 4.6mm, line(angle: 90deg, length: 6.4mm, stroke: 1.2pt + edge))
      place(dx: b * w, dy: 19.4mm, line(angle: 90deg, length: 2.4mm, stroke: 1.2pt + edge))
      place(dx: a * w - 26mm, dy: 0mm, box(width: 52mm, align(center, lab[The least that the seller will take])))
      place(dx: b * w - 26mm, dy: 22.4mm, box(width: 52mm, align(center, lab[The most that the buyer will pay])))
      place(dx: 0mm, dy: 18.4mm, text(size: 0.66em, weight: 600, fill: quiet)[less money])
      place(dx: w - 21mm, dy: 7.6mm, box(width: 21mm, align(right, text(size: 0.66em, weight: 600, fill: quiet)[more money])))
    }))
  }
  v(1fr)
  par[So a price between the two is good for both. The seller gets more than the book is worth to them, and the buyer pays less than it is worth to them.]
  v(1fr)
  mebi-asks(asks)
  v(0.4fr)
})
