// Idea: Evidence. One of the nine ideas that do not expire.
// Every visit to this idea is in this file, in stage order, so that a later visit builds on the earlier ones and does not repeat them.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

// Stage 1, in Scissors paper stone. The first visit: one good score is a clue, and luck can give one too.
// luck comes from the mission's sums: five games of pure guessing from a seeded generator, and how often luck gives 5 or more.
#let stage-1(luck, asks: none) = idea-page("Evidence", areas: ("AI",), {
  teach("evidence/one-good-score", 1)
  page-title[Is one good score enough?]
  par[A computer played five games of ten rounds. It had no chart. It just guessed.]
  v(1fr)
  context align(center, stack(dir: ltr, spacing: 4mm, ..luck.five.enumerate().map(((i, n)) => {
    let good = n >= 5
    box(width: 27mm, inset: (y: 4mm), radius: R, fill: if good { cc() } else { white }, stroke: (if good { 2.2pt } else { 1.1pt }) + edge,
      align(center, stack(spacing: 2.2mm, text(size: 0.62em, weight: 700, fill: if good { edge } else { quiet })[Game #(i + 1)], h-display(1.9em, str(n)), text(size: 0.66em, weight: 600)[right])))
  })))
  v(1fr)
  par[By luck alone, about one game in #luck.fiveOrMore gets 5 or more right.]
  par[So one good score is a clue. It is not proof yet. Adi tests his chart again on another day.]
  v(1fr)
  mebi-asks(asks)
  v(0.5fr)
})

// Stage 4, in Roll a passphrase. The second visit: a check can catch a fake, and it cannot prove that a list is random.
// Stage 1 said that one good score is a clue. Here three lists pass the same three checks, and only one of them is hard to predict.
// checks is the mission's table of the three lists and their checks; made is a list of (who made it, how, and who can predict it).
#let stage-4(checks: none, made: (), asks: none) = idea-page("Evidence", areas: ("AI", "Cybersecurity"), {
  teach("evidence/check-is-not-proof", 4)
  page-title[Passing a check is not proof]
  par[Three lists of twenty numbers. All three pass the three checks.]
  v(1fr)
  checks
  v(1fr)
  grid(columns: (1fr,) * made.len(), column-gutter: 3mm, ..made.map(((who, how, so)) => block(width: 100%, inset: 3.4mm, radius: R, fill: white, stroke: 1.1pt + edge, {
    set par(leading: 0.5em)
    block(below: 0.6em, text(size: 0.8em, weight: 700, who))
    block(below: 0.6em, text(size: 0.8em, how))
    text(size: 0.8em, weight: 600, so)
  })))
  v(1fr)
  par[A check can catch a fake. It cannot prove that a list is random. To trust a list, ask how it was made.]
  v(1fr)
  mebi-asks(asks)
  v(0.4fr)
})

// Stage 5, in The second-hand sale. The third visit: what people say they will do is a clue, and what they do is stronger.
// Stage 1 said that one good score is a clue. Stage 4 said that passing a check is not proof. Here the evidence is about people.
// said and did are the numbers of buyers who said that they would buy and who bought; named and paid are the middle prices.
// The two middle prices are about two groups: the buyers who named a price, and the things that were sold and kept. Each number
// is named with its group, because the two cannot show whether any one buyer paid less than they said.
#let stage-5(said: 0, did: 0, named: none, paid: none, kept: 0, guesses: (), asks: none) = idea-page("Evidence", areas: ("Financial literacy", "Informatics"), {
  teach("evidence/say-and-do", 5)
  page-title[What people say, and what they do]
  par[Before the sale, #said buyers said that they would buy something. On the day, #did of them were seen to buy.]
  v(1fr)
  context {
    let colour = cc()
    let who(bought) = box(width: 15mm, height: 15mm, radius: 50%, fill: if bought { colour } else { white }, stroke: (if bought { 2pt } else { 1.1pt }) + edge,
      align(center + horizon, if bought { icon(LOOK.icons.tick, size: 8mm, colour: edge, weight: 3, alt: "tick") } else { text(size: 1.1em, weight: 700, fill: quiet, features: (), sym.times) }))
    align(center, stack(spacing: 2.6mm,
      stack(dir: ltr, spacing: 3mm, ..range(said).map(i => who(i < did))),
      text(size: 0.72em, weight: 600, fill: quiet)[A tick is a buyer who said yes and bought. A cross is one who said yes, and was not seen to buy.]))
  }
  v(1fr)
  grid(columns: (1fr, 1fr), column-gutter: 4mm,
    ..((named, [The middle of the most that #said buyers said they would pay]), (paid, [The middle price of the #kept things that were sold and kept])).map(((price, what)) => block(width: 100%, inset: (x: 3mm, y: 3.4mm), radius: R, fill: white, stroke: 1.1pt + edge,
      align(center, stack(spacing: 2.2mm, h-display(1.5em, price), par(leading: 0.45em, text(size: 0.76em, weight: 600, what)))))))
  v(1fr)
  par[Saying costs nothing. Buying costs money, and a walk to the canteen after school. So an answer to a question is a clue, and what people do is stronger evidence.]
  par[The two prices are about different groups: people who answered, and things that were sold. So they cannot show whether any one buyer paid less than they said.]
  if guesses.len() > 0 { par(guesses.join(" ")) }
  par[Asking was still worth it. The answers told the team what kinds of thing to collect.]
  v(1fr)
  mebi-asks(asks)
  v(0.4fr)
})
