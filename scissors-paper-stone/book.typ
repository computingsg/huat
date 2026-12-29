// Scissors paper stone (Stage 1): the pages that only the books have.
// A sentence that the site and a book share is written once, in mission.js, and pulled here by name (site-card, site-line).
// A number is worked out once, by logic.js through book.facts.js, and read here as F. So nothing below states a count by hand.
// The story follows Adi as he tallies Wen's throws. At the end they swap, and in Batam they meet a game with three other moves.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/books/ideas/learning.typ"
#import "/books/ideas/evidence.typ"
#import "/books/ideas/chance.typ"

#let NAME = (s: "scissors", p: "paper", t: "stone")
#let CODES = ("s", "p", "t")
#let cap(s) = upper(s.first()) + s.slice(1)
#let group(n) = { let s = str(n); if s.len() > 3 { s.slice(0, s.len() - 3) + "," + s.slice(s.len() - 3) } else { s } }

// ---------- the three marks, as the site draws them: a V, a square and a ring ----------
#let mv(code, size: 1em, colour: ink) = {
  if code == "s" { box(width: size * 0.84, height: size, baseline: 16%, align(center + horizon, text(size: size * 1.22, weight: 800, fill: colour, features: (), top-edge: "cap-height", bottom-edge: "baseline", "V"))) }
  else if code == "p" { box(inset: (x: size * 0.09), baseline: 16%, box(width: size, height: size, radius: size * 0.12, stroke: size * 0.15 + colour)) }
  else { box(inset: (x: size * 0.09), baseline: 16%, box(width: size, height: size, radius: 50%, stroke: size * 0.15 + colour)) }
}
#let cellbox(body, size, fill: white, n: none, strong: false, dashed: false) = box(width: size, height: size, radius: 1.5mm, fill: fill,
  stroke: if dashed { (paint: edge, thickness: 1.1pt, dash: (3pt, 2.4pt)) } else { (if strong { 2.2pt } else { 1.1pt }) + edge }, {
  if n != none { place(top + left, dx: 0.8mm, dy: 0.6mm, text(size: 6pt, fill: muted, features: (), str(n))) }
  if body != none { align(center + horizon, body) }
})
#let gutters(n, small: 1.4mm, big: 3.4mm) = range(calc.max(n - 1, 0)).map(i => if calc.rem(i, 5) == 4 { big } else { small })
// A row of throws in boxes, in fives. fill and strong pick out some boxes; ask adds an empty box at the end.
#let strip(codes, size: 12mm, per: 10, numbers: true, fill: i => white, strong: i => false, ask: false) = stack(spacing: 2.2mm, ..range(calc.ceil(codes.len() / per)).map(r => {
  let part = codes.slice(r * per, calc.min(codes.len(), (r + 1) * per))
  let last = ask and (r + 1) * per >= codes.len()
  let cells = part.enumerate().map(((i, c)) => cellbox(if c == none { none } else { mv(c, size: size * 0.5) }, size, n: if numbers { r * per + i + 1 }, fill: fill(r * per + i), strong: strong(r * per + i)))
  if last { cells.push(cellbox(text(size: size * 0.62, weight: 700, fill: muted, features: (), "?"), size, dashed: true)) }
  grid(columns: (size,) * cells.len(), column-gutter: gutters(cells.len()), ..cells)
}))
#let yes = box(width: 6.6mm, height: 6.6mm, radius: 50%, fill: ok-ink, align(center + horizon, icon(LOOK.icons.tick, size: 4.4mm, colour: white, weight: 3)))
#let no = box(width: 6.6mm, height: 6.6mm, align(center + horizon, text(size: 13pt, weight: 700, fill: muted, features: (), sym.times)))
// Rounds of a game in rows that line up: what was thrown, what was guessed, and whether the guess was right.
#let rounds(rows, size: 12mm) = {
  let n = rows.first().at(1).len()
  grid(columns: (auto,) + (size,) * n, column-gutter: (3mm,) + gutters(n), row-gutter: 2mm, align: (right + horizon,) + (center + horizon,) * n,
    ..rows.enumerate().map(((r, row)) => (box(width: 23mm, align(right, par(leading: 0.4em, text(size: 0.6em, weight: 600, fill: muted, row.at(0))))),)
      + row.at(1).enumerate().map(((i, it)) => if type(it) == str { cellbox(mv(it, size: size * 0.5), size, n: if r == 0 { i + 1 }) } else { it })).flatten())
}
#let right-row(guesses, throws) = guesses.zip(throws).map(((g, t)) => if g == t { yes } else { no })
// Tally marks in fives: four strokes and one across.
#let tally(n, h: 6.2mm, colour: ink) = {
  let stroke = 1.5pt + colour
  let five = box(width: 8.4mm, height: h, { for i in range(4) { place(dx: i * 2mm + 0.9mm, line(angle: 90deg, length: h, stroke: stroke)) }; place(dx: -0.3mm, dy: h * 0.84, line(end: (8.4mm, -h * 0.68), stroke: stroke)) })
  let rest = calc.rem(n, 5)
  let parts = range(calc.quo(n, 5)).map(_ => five)
  if rest > 0 { parts.push(box(width: rest * 2mm + 0.9mm, height: h, { for i in range(rest) { place(dx: i * 2mm + 0.9mm, line(angle: 90deg, length: h, stroke: stroke)) } })) }
  box(baseline: 18%, stack(dir: ltr, spacing: 2.6mm, ..parts))
}
// How often each move came, as a mark, tally marks and a number. The move that came most is ringed.
#let tally-table(counts, blank: false) = {
  let most = calc.max(counts.s, counts.p, counts.t)
  let single = CODES.filter(c => counts.at(c) == most).len() == 1
  context grid(columns: (auto, auto, 1fr, auto), column-gutter: 3mm, row-gutter: 2.4mm, align: (center + horizon, left + horizon, left + horizon, center + horizon),
    ..CODES.map(c => (mv(c, size: 7mm), text(weight: 600, cap(NAME.at(c))),
      box(width: 100%, height: 11mm, stroke: (bottom: 0.9pt + rule-colour), inset: (bottom: 1.6mm), align(left + bottom, if blank { none } else { tally(counts.at(c)) })),
      if blank { wbox(size: 11mm) } else { box(width: 11mm, height: 11mm, radius: 50%, stroke: if single and counts.at(c) == most { 2pt + edge } else { none }, fill: if single and counts.at(c) == most { cc() } else { none },
        align(center + horizon, text(weight: 700, features: (), str(counts.at(c))))) })).flatten())
}
// The chart of what came next. A row is the throw before, a column is the throw after. The biggest number of a row is ringed.
#let chart-grid(ch, size: 15mm, ring: true, blank: false) = context {
  let colour = cc()
  grid(columns: (auto,) + (size,) * 3, column-gutter: 2mm, row-gutter: 2mm, align: center + horizon,
    [], ..CODES.map(c => box(text(size: size * 0.22, weight: 600, fill: muted)[then #h(0.1em) #mv(c, size: size * 0.3)])),
    ..CODES.map(r => {
      let row = ch.at(r)
      let most = calc.max(row.s, row.p, row.t)
      let single = CODES.filter(c => row.at(c) == most).len() == 1
      (align(right, box(text(size: size * 0.24, weight: 600, fill: muted)[After #h(0.1em) #mv(r, size: size * 0.34)])),) + CODES.map(c => cellbox(if blank { none } else {
        let num = text(size: size * 0.42, weight: 700, features: (), str(row.at(c)))
        if ring and single and most > 0 and row.at(c) == most { box(width: size * 0.74, height: size * 0.74, radius: 50%, stroke: 1.8pt + edge, fill: colour, align(center + horizon, num)) } else { num }
      }, size))
    }).flatten())
}
// Three bars, one for each move.
#let bars(counts, width: 62mm, word: true) = {
  let most = calc.max(counts.s, counts.p, counts.t)
  let single = CODES.filter(c => counts.at(c) == most).len() == 1
  context grid(columns: (auto, width, auto), column-gutter: 2.4mm, row-gutter: 2.2mm, align: (center + horizon, left + horizon, left + horizon),
    ..CODES.map(c => (mv(c, size: 6mm),
      box(width: width, height: 7mm, radius: 1.2mm, stroke: 0.8pt + hair, align(left, rect(width: counts.at(c) / most * 100%, height: 100%, radius: 1.2mm, fill: cc(), stroke: 1pt + edge))),
      [#text(weight: 700, features: (), group(counts.at(c)))#if word and single and counts.at(c) == most [ #text(size: 0.68em, weight: 600, fill: muted)[most]]])).flatten())
}
// A guess card: one move, drawn large, with its name.
#let guess-card(code, w: 30mm, name: true) = box(width: w, height: w * 1.3, radius: 3mm, stroke: 1.3pt + edge, fill: white,
  align(center + horizon, stack(spacing: 3.4mm, mv(code, size: w * 0.42), if name { text(size: 0.8em, weight: 600, cap(NAME.at(code))) })))
// A score, as a number out of ten with its words.
#let score(label, n, of: 10) = box(inset: (x: 4mm, y: 3mm), radius: R, stroke: 1.1pt + edge, fill: white,
  stack(spacing: 2.2mm, text(size: 0.66em, weight: 600, fill: muted, label), [#h-display(1.5em, str(n)) #h(0.15em) #text(size: 0.82em)[right out of #of]]))
// The three lines that a chart gives: after each move, the guess.
#let chart-lines(lines, size: 6.4mm) = stack(spacing: 3mm, ..CODES.map(c => [After #h(0.15em) #mv(c, size: size)#h(0.1em), guess #h(0.15em) #mv(lines.at(c), size: size)#h(0.08em).]))

#let codes-of(names) = names.map(n => (scissors: "s", paper: "p", stone: "t").at(n))
#let m = mission("scissors-paper-stone", marks: (scissors: mv("s"), paper: mv("p"), stone: mv("t")),
  throws: names => strip(codes-of(names), size: 8mm, per: 20, numbers: false))
#let F = m.facts
#let W = F.wen
#let step(key) = { let s = step-of(m, key); step-mark(key, s.n, s.name) }
#let ways = ("The favourite", "Same again", "What comes next").map(t => site-card(m, "three-ways", t))
#let lines-of(c) = inside(c).filter(b => b.t == "p").map(b => par(say(m, b.x))).join()
// Pictures of the story that are still to be drawn. Each says what it will show.
#let SCENES = (
  opening: ("stage-1/sps-opening.png", [Adi and Wen play scissors paper stone at the foot of their block of flats. Mebi sits beside them.]),
  hands: ("stage-1/sps-hands.png", [three hands, showing scissors, paper and stone]),
  batam: ("stage-1/sps-batam.png", [The two families step off a ferry in Batam. Adi's cousins wave.]),
  suit: ("stage-1/sps-suit.png", [three hands of suit: a thumb for the elephant, a first finger for the person, and a little finger for the ant]),
)
#let scene(key, height: 70mm) = picture(SCENES.at(key).at(0), height: height, shows: SCENES.at(key).at(1))
// Mebi's questions, written once. The textbook asks them, and the solutions book says what to listen for.
#let ASK = (
  open: first-sentence(m.lede),
  secret: [How would you feel if a friend wrote down your moves in secret?],
  count: [If Adi counts Wen's moves first, will he guess better?],
  next: [What will this partner throw next?],
  third: [These two ways give two different guesses. Is there a third way?],
  tidy: [Is your partner tidy like this one?],
  mine: [What would a chart learn from your throws?],
  sure: [How many good scores would make you sure?],
  stopped: [Why did the chart stop working?],
  none-too: [What else has no favourite?],
  aim: [What do you want to find out or make next? Who is it for?],
  refuse: [What will you do if your partner says no?],
)
// The twist is a die. On the learner's pages these words must not come before the page that tells it. The build checks.
#let SECRET = ("die", "dice", "roll", "rolls", "rolled")
// What Adi says in Step 6, written once. The solutions book shows it as an example.
#let SAID = (
  know: [I know that Wen throws #NAME.at(W.favourite) most, because I counted #W.counts.at(W.favourite) out of #W.throws.len().],
  guessing: [I was only guessing when I played against the die.],
)
#let your-turn(key) = go-to[Your turn. Activities book, #page-of("activities", key).]

// =====================================================================================================================
// The textbook: read together, about 50 words on a page.
// =====================================================================================================================
#let textbook() = {
  let FACE = 27mm
  let CELL = 13.4mm
  let ROUND = 12.6mm
  // ---- 1: the mission opens ----
  chapter-mark(m.title)
  ref-mark("sps")
  secret-mark(m.title, SECRET, "sps", "sps-twist")
  spread(
    context block(width: 100%, radius: R + 1.4mm, fill: cc(), stroke: 1.3pt + edge, inset: (x: 7mm, y: 6mm), {
      grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
        text(size: 0.56em, weight: 700, tracking: 0.06em, fill: edge, upper[Stage #m.stage mission]),
        m.meta.filter(x => x.at("area", default: 0) == 1).map(x => chip(x.s, size: 0.56em)).join(h(0.4em)))
      v(1.5mm)
      par(leading: 0.4em, h-display(2em, m.title, weight: 800))
    }),
    scene("opening", height: 96mm),
    says("adi", face: "happy", size: FACE)[I win again! I can guess your next move.],
    says("wen", face: "doubtful", side: "right", size: FACE)[Really? Show me.],
    mebi-asks(ASK.open))
  pagebreak()

  // ---- 2: the game ----
  step("meet")
  page-title[The game]
  let game = inside(site-card(m, "meet", "The game"))
  spread(
    { par(say(m, nth(game, "p", 1).x)); list(..nth(game, "ul", 1).i.map(i => say(m, i.x))) },
    scene("hands", height: 66mm),
    { par[Adi makes three guess cards. He draws one move on each.]; v(1mm); centre(stack(dir: ltr, spacing: 10mm, ..CODES.map(c => guess-card(c, w: 34mm)))) })
  pagebreak()

  // ---- 3: ask first ----
  ref-mark("sps-meet")
  let asking = inside(site-card(m, "meet", "Ask first"))
  page-title(above: [A habit to keep])[Ask first]
  spread(
    par[Adi wants to write down Wen's moves. They are her moves, so he asks.],
    says("adi", face: "happy", size: FACE + 4mm)[#quoted(plain(nth(asking, "p", 1).x))],
    says("wen", face: "happy", side: "right", size: FACE + 4mm)[Yes, you may.],
    par[Wen can say no. Then Adi says thank you, and asks someone else. #last-sentence(plain(nth(asking, "p", 2).x))],
    mebi-asks(ASK.secret),
    foot: your-turn("sps-meet"))
  pagebreak()

  // ---- 4: think first ----
  ref-mark("sps-think")
  step("think-first")
  page-title[Think first]
  spread(
    par[Adi tries with no help. Wen throws ten times. Each time, Adi puts a guess card face down first.],
    centre(rounds((([Wen threw], W.first.throws), ([Adi guessed], W.first.guesses), ([Right?], right-row(W.first.guesses, W.first.throws))), size: ROUND)),
    says("adi", face: "surprised", size: FACE)[Only #W.first.right right! I was just guessing.],
    par(say(m, site-line(m, "think-first", "The card goes face down").x)),
    mebi-asks(ASK.count),
    foot: your-turn("sps-think"))
  pagebreak()

  // ---- 5: three ways, the question ----
  ref-mark("sps-ways")
  step("three-ways")
  page-title[Three ways to guess]
  spread(
    par(say(m, site-line(m, "three-ways", "Here are").x)),
    centre(strip(F.example.throws, size: 12.2mm, per: 11, ask: true)),
    mebi-asks(size: 34mm, ASK.next),
    centre(block(width: 86%, inset: (x: 5mm, y: 4mm), radius: R, stroke: 2.2pt + edge, fill: white, align(center, text(weight: 700)[Say your guess aloud. Then turn the page.]))))
  pagebreak()

  // ---- 6: the favourite, and same again ----
  ref-mark("sps-two")
  page-title(above: [Way 1 and way 2])[Two ways to guess]
  let ex = F.example.throws
  spread(
    context card(title: ways.at(0).title, inset: 5mm, {
      centre(strip(ex, size: 11.4mm, per: 11, numbers: false, ask: true, fill: i => if ex.at(i) == F.example.favourite { cc() } else { white }))
      v(1.5mm)
      lines-of(ways.at(0))
    }),
    context card(title: ways.at(1).title, inset: 5mm, {
      centre(strip(ex, size: 11.4mm, per: 11, numbers: false, ask: true, fill: i => if i == ex.len() - 1 { cc() } else { white }))
      v(1.5mm)
      lines-of(ways.at(1))
    }),
    mebi-asks(ASK.third))
  pagebreak()

  // ---- 7: what comes next ----
  ref-mark("sps-next")
  page-title(above: [Way 3])[#ways.at(2).title]
  spread(
    context card(inset: 5mm, {
      centre(strip(ex, size: 11.4mm, per: 11, numbers: false, ask: true, strong: i => ex.at(i) == F.example.last, fill: i => if i > 0 and ex.at(i - 1) == F.example.last { cc() } else { white }))
      v(1mm)
      centre(text(size: 0.62em, fill: muted, weight: 600)[A thick edge: #NAME.at(F.example.last). A filled box: what came after it.])
      v(1.5mm)
      lines-of(ways.at(2))
    }),
    par(say(m, site-line(m, "three-ways", "This partner repeats").x)),
    mebi-asks(ASK.tidy),
    foot: your-turn("sps-ways"))
  pagebreak()

  // ---- 8: tally 20 throws ----
  ref-mark("sps-tally")
  step("build-and-break")
  page-title[Tally 20 throws]
  spread(
    par[Wen is a real partner. Adi draws each of her 20 throws in a box. Then he counts each move with tally marks.],
    centre(strip(W.throws, size: CELL)),
    centre(block(width: 88%, tally-table(W.counts))),
    par[#cap(NAME.at(W.favourite)) came most. It is Wen's favourite.],
    foot: your-turn("sps-tally"))
  pagebreak()

  // ---- 9: the guessing chart ----
  ref-mark("sps-chart")
  page-title[The guessing chart]
  spread(
    par[The chart looks at one throw, and at the throw after it. Adi makes one mark for each pair of boxes.],
    context centre(stack(dir: ltr, spacing: 6mm,
      strip(W.throws.slice(0, 5), size: CELL, per: 5, strong: i => i == 0, fill: i => if i == 1 { cc() } else { white }),
      align(horizon, text(size: 0.8em, weight: 600)[After #mv(W.throws.at(0), size: 0.9em) \ came #mv(W.throws.at(1), size: 0.9em).]))),
    grid(columns: (auto, 1fr), column-gutter: 8mm, align: (left + horizon, left + horizon),
      chart-grid(W.chart, size: 17mm),
      [20 throws give #W.marks marks.

      In each row, Adi rings the biggest number. That is his guess.]),
    keep(title: "Adi's chart", chart-lines(W.lines)),
    foot: your-turn("sps-chart"))
  pagebreak()

  // ---- 10: idea, learning ----
  ref-mark("sps-learning")
  learning.stage-1(
    examples: strip(W.throws, size: 7.4mm, per: 5, numbers: false),
    learned: chart-grid(W.chart, size: 11mm),
    guess: guess-card(W.lines.at(W.test.throws.at(0)), w: 19mm, name: false), asks: ASK.mine)
  pagebreak()

  // ---- 11: test the chart ----
  ref-mark("sps-test")
  page-title[Test the chart]
  spread(
    { par[On another day, Adi tests his chart on ten new rounds.]; par(say(m, site-line(m, "build-and-break", "Use new rounds", part: "Test").x)) },
    { centre(rounds((([Wen threw], W.test.throws), ([The chart guessed], W.test.guesses), ([Right?], right-row(W.test.guesses, W.test.throws))), size: ROUND))
      v(1mm)
      centre(text(size: 0.62em, fill: muted, weight: 600)[Round 1 has no throw before it, so Adi guesses the favourite.]) },
    centre(stack(dir: ltr, spacing: 8mm, score([With no chart], W.first.right), score([With the chart], W.test.chart))),
    { says("adi", face: "happy", size: FACE)[#W.test.chart right! My chart works.]; says("wen", face: "doubtful", side: "right", size: FACE)[Or were you lucky?] },
    foot: your-turn("sps-test"))
  pagebreak()

  // ---- 12: idea, evidence ----
  ref-mark("sps-evidence")
  evidence.stage-1(F.luck, asks: ASK.sure)
  pagebreak()

  // ---- 13: the partner sees the chart ----
  ref-mark("sps-break")
  page-title(above: [Try to break it])[Wen sees the chart]
  spread(
    par[Now Adi shows Wen his chart. Then they play ten more rounds.],
    says("wen", face: "happy", side: "right", size: FACE + 4mm)[I know what you will guess. So I will change my throws!],
    centre(rounds((([Wen threw], W.seen.throws), ([The chart guessed], W.seen.guesses), ([Right?], right-row(W.seen.guesses, W.seen.throws))), size: ROUND)),
    centre(score([With the chart, after Wen saw it], W.seen.chart)),
    mebi-asks(ASK.stopped))
  pagebreak()

  // ---- 14: a new partner ----
  ref-mark("sps-new")
  page-title(above: [Try to break it])[A new partner]
  spread(
    { par[Adi wants to try his chart on someone new. He asks first.]
      par[Wen's grandmother is busy at her stall. "Not today," she says. Adi thanks her. Then he asks his mother, and she says yes.] },
    centre(rounds((([Adi's mother threw], W.other.throws), ([The chart guessed], W.other.guesses), ([Right?], right-row(W.other.guesses, W.other.throws))), size: ROUND)),
    centre(score([With Wen's chart, on a new partner], W.other.chart)),
    par(say(m, site-line(m, "build-and-break", "A chart is made from", part: "Break").x)),
    foot: your-turn("sps-break"))
  pagebreak()

  // ---- 15: the twist. This page keeps the secret, and the teaching guide holds it. ----
  ref-mark("sps-twist")
  step("twist")
  spread(
    twist(title: step-of(m, "twist").name, {
      par(text(size: 1.2em, weight: 600, step-of(m, "twist").line))
      v(2mm)
      wspace(112mm, label: [Draw the new partner here, after you have met it.])
    }),
    centre(block(width: 88%, inset: (x: 5mm, y: 4mm), radius: R, stroke: 2.2pt + edge, fill: white, align(center, text(weight: 700)[Stop here. Turn the page after you have met the new partner.]))),
    foot: your-turn("sps-twist"))
  pagebreak()

  // ---- 16: a die as a partner ----
  let die = site-card(m, "twist", "How a die throws")
  ref-mark("sps-die")
  page-title[A die as a partner]
  spread(
    par[The new partner is a die. Each roll becomes a move.],
    centre(block(width: 66%, site-table(m, nth(inside(die), "table", 1), widths: (1fr, 1fr)))),
    par[Wen rolls it 20 times, and Adi tallies. Then they roll 20 more.],
    grid(columns: (1fr, 1fr), column-gutter: 6mm,
      card(title: [The first 20 rolls], inset: 5mm, bars(F.die.first.counts, width: 30mm)),
      card(title: [The next 20 rolls], inset: 5mm, bars(F.die.second.counts, width: 30mm))),
    says("adi", face: "surprised", size: FACE)[First #NAME.at(F.die.first.favourites.at(0)) came most. Then #NAME.at(F.die.second.favourites.at(0)) did. The favourite moved!])
  pagebreak()

  // ---- 17: idea, chance ----
  let going = inside(site-card(m, "twist", "What is going on"))
  ref-mark("sps-chance")
  chance.stage-1(
    told: par(say(m, nth(going, "p", 1).x)),
    so: par(text(weight: 600, first-sentence(plain(nth(going, "p", 2).x)))),
    many: F.die.many.map(x => (group(x.n), bars(x.counts, width: 34mm, word: false))), asks: ASK.none-too)
  pagebreak()

  // ---- 18: explain and pass on ----
  ref-mark("sps-explain")
  step("explain")
  page-title[#step-of(m, "explain").name]
  spread(
    par[Adi tells his class what he found.],
    grid(columns: (auto, 1fr), column-gutter: 2mm, align: horizon, lead("adi", face: "happy", size: FACE + 6mm),
      stack(spacing: 4mm,
        speech(from: "left", SAID.know),
        speech(from: "left", SAID.guessing))),
    par[At home, they swap. Wen tallies Adi's 20 throws. She asks him first.],
    mebi-asks(mark: "pass", ASK.aim),
    foot: your-turn("sps-explain"))
  pagebreak()

  // ---- 19: a new game, in Batam. These two pages are for the open sessions. ----
  step-mark("three-ways", none, "Another game")
  ref-mark("sps-game")
  page-title(above: [Another place, another game])[A day in Batam]
  spread(
    par[In the school holidays, the two families take a ferry to Batam, in Indonesia. Adi's cousins live there.],
    scene("batam", height: 86mm),
    { par[The cousins play a game called suit. It has three moves too.]
      v(1mm)
      grid(columns: (1fr, 1fr, 1fr), column-gutter: 4mm, ..(([Thumb], [the elephant]), ([First finger], [the person]), ([Little finger], [the ant])).map(((f, w)) =>
        box(width: 100%, inset: 3.6mm, radius: R, stroke: 1.1pt + edge, fill: white, align(center, stack(spacing: 2.6mm, text(size: 0.68em, weight: 600, fill: muted, f), text(weight: 700, w)))))) },
    par[The elephant beats the person. The person beats the ant. The ant beats the elephant: it runs up the trunk and tickles.])
  pagebreak()

  // ---- 20: a new game needs a new tally ----
  ref-mark("sps-suit")
  page-title[A new game needs a new tally]
  spread(
    scene("suit", height: 66mm),
    says("adi", face: "thinking", size: FACE)[My chart is for scissors, paper and stone. It cannot guess an elephant.],
    says("wen", face: "happy", side: "right", size: FACE)[Then we count again. May we write down your moves?],
    par[The cousins say yes. Wen draws three new marks, and tallies 20 rounds of suit. Then she and Adi show the cousins how to make a guessing chart.],
    foot: your-turn("sps-game"))
  pagebreak()

  // ---- 21: what I keep ----
  ref-mark("sps-keep")
  step-mark("explain", none, "What I keep")
  page-title[What I keep]
  spread(
    keep(title: "From this mission", {
      set list(spacing: 1.05em)
      list(
        [Count first. Then guess.],
        [A chart learns from examples. It can be wrong, so I test it.],
        [A chart made from one person may not fit another.],
        [A die has no favourite.],
        [I ask first. Anyone can say no.])
    }),
    context block(width: 100%, radius: R, fill: tint(cc(), 30), stroke: 1.3pt + edge, inset: 5mm, [
      #text(size: 0.6em, weight: 700, tracking: 0.06em, upper[What I can be trusted to do])
      #v(1mm)
      #text(size: 1.1em, weight: 600)[I can say how I know. I can say when I am guessing.]
    ]),
    centre(mebi("found", circle: m.circle, size: 44mm)))
}

// =====================================================================================================================
// The activities book: the learner's own pages to write in. Every page runs on paper, cards and one die.
// The twist stays a secret here too: these pages say "my new partner", and never what it is.
// =====================================================================================================================
#let read-first(key) = context block(width: 100%, inset: (x: 3.4mm, y: 2.2mm), radius: R, stroke: (paint: edge, thickness: 0.9pt, dash: (4pt, 3pt)),
  text(size: 0.86em, weight: 600)[#icon(KINDS.textbook.icon, size: 1em, colour: edge, weight: 2) #h(0.3em) The story is in the Textbook, #page-of("textbook", key).])
// Ten or twenty empty boxes in rows that line up, each row with its label.
#let blank-rounds(labels, n: 10, size: 11.4mm, small: ()) = grid(columns: (auto,) + (size,) * n, column-gutter: (3mm,) + gutters(n), row-gutter: 2.2mm, align: (right + horizon,) + (center + horizon,) * n,
  ..labels.enumerate().map(((r, l)) => (box(width: 22mm, align(right, par(leading: 0.4em, text(size: 0.7em, weight: 600, fill: muted, l)))),)
    + range(n).map(i => if small.contains(r) { box(width: size * 0.7, height: size * 0.7, radius: 50%, stroke: 1.1pt + rule-colour, fill: white) } else { cellbox(none, size, n: if r == 0 { i + 1 }) })).flatten())
#let score-line(body, of: 10) = block[#body #h(0.3em) #wbox(size: 12mm) #h(0.3em) out of #of]
#let mark-choices = choices(CODES.map(c => [#mv(c, size: 0.9em) #h(0.25em) #cap(NAME.at(c))]))
#let radio-options(key, starts, part: none) = {
  let got = all-blocks(view(m, key, part: part)).find(b => b.t == "radios" and plain(b.legend).starts-with(starts))
  if got == none { panic(m.name + ": no choice that starts \"" + starts + "\" in " + key) }
  got.options.map(o => plain(o))
}

#let activities() = {
  let asking = site-card(m, "meet", "Ask first")
  // ---- 1: meet ----
  chapter-mark(m.title)
  step("meet")
  ref-mark("sps-meet")
  secret-mark(m.title, SECRET, "sps-meet", "sps-kept")
  context block(width: 100%, radius: R + 1.4mm, fill: cc(), stroke: (paint: edge, thickness: 1.5pt, dash: (5pt, 3.5pt)), inset: (x: 6mm, y: 5mm), {
    text(size: 0.66em, weight: 700, tracking: 0.06em, fill: edge, upper[Stage #m.stage mission])
    v(1mm)
    par(leading: 0.4em, h-display(1.9em, m.title, weight: 800))
  })
  spread(
    read-first("sps"),
    card(title: [Ask first], {
      par[Ask your partner:]
      bubble(width: 92%)[#text(weight: 600, quoted(plain(nth(inside(asking), "p", 1).x)))]
      v(1mm)
      tick-line[I asked. My partner said yes.]
    }),
    card(title: [My partner is], {
      par(text(fill: muted)[Ring one. You do not need to write a name.])
      choices(all-blocks(asking.b).find(b => b.t == "pick").options.map(o => o.replace("A ", "a ").replace("An ", "an ")))
    }),
    mebi-asks(size: 26mm, ASK.refuse))
  pagebreak()

  // ---- 1b: the guess cards ----
  ref-mark("sps-cards")
  page-title[My three guess cards]
  spread(
    { par[Each move has a mark.]; v(1mm); centre(stack(dir: ltr, spacing: 10mm, ..CODES.map(c => [#mv(c, size: 1.3em) #h(0.3em) #cap(NAME.at(c))]))) },
    { ask[Draw one mark on each card.]
      centre(stack(dir: ltr, spacing: 8mm, ..CODES.map(c => stack(spacing: 4mm, box(width: 44mm, height: 58mm, radius: 4mm, stroke: (paint: edge, thickness: 1.3pt, dash: (5pt, 3.5pt)), fill: white), box(width: 44mm, align(center, text(weight: 600, cap(NAME.at(c))))))))) },
    par[Now make three real cards from paper. Use the same three marks for your tally later.],
    tick-line[I made my three guess cards.])
  pagebreak()

  // ---- 2: think first ----
  step("think-first")
  ref-mark("sps-think")
  page-title[Think first]
  spread(
    read-first("sps-think"),
    think(title: "Ten rounds, with no help", {
      enum([Choose a guess card. Put it face down.], [Your partner throws.], [Turn the card over. Does it match?])
      v(1mm)
      centre(blank-rounds(([Tick each right guess],), small: ()))
      v(2mm)
      score-line[Right guesses:]
    }),
    { ask[How did I choose my guesses?]; wlines(3) },
    { ask[If I count my partner's moves first, will I guess better? Ring one.]; choices(radio-options("think-first", "Ask: if you count")) })
  pagebreak()

  // ---- 3: three ways ----
  step("three-ways")
  ref-mark("sps-ways")
  page-title[Three ways to guess]
  spread(
    read-first("sps-ways"),
    { par[Here are 11 throws from a made-up partner.]; v(1mm); centre(strip(F.example.throws, size: 12mm, per: 11, ask: true)) },
    { ask[What will this partner throw next? Ring one.]; mark-choices },
    { ask[Which way will I try first with my partner? Ring one.]; choices(radio-options("three-ways", "Ask: which way")) },
    { wline(label: [My own way:]) },
    { ask[Why that way?]; wlines(2) })
  pagebreak()

  // ---- 4: tally ----
  step("build-and-break")
  ref-mark("sps-tally")
  page-title[Tally 20 throws]
  spread(
    read-first("sps-tally"),
    build(title: "My partner's 20 throws", {
      par[Play 20 rounds. After each round, draw your partner's throw in the next box.]
      v(1mm)
      centre(slots(20, size: 13.4mm))
    }),
    { ask[Count each move with tally marks. Then write the number.]; block(width: 92%, tally-table(W.counts, blank: true)) },
    { ask[My partner's favourite is: ring one.]; choices(radio-options("build-and-break", "The child found", part: "Tally")) })
  pagebreak()

  // ---- 5: the chart ----
  ref-mark("sps-chart")
  page-title[My guessing chart]
  spread(
    read-first("sps-chart"),
    build(title: "One mark for each pair", {
      enum(
        [Put a finger on box 1 of your 20 throws. Look at the box after it.],
        [In the chart, find the row for the first move and the column for the move after it. Make one mark there.],
        [Move your finger one box along. Do it again, up to the last box.])
      v(1mm)
      centre(chart-grid(W.chart, size: 21mm, blank: true))
      v(1mm)
      block[20 throws give #W.marks marks. I made #h(0.2em) #wbox(size: 12mm) #h(0.2em) marks.]
    }),
    { ask[In each row, ring the biggest number. That is my guess.]
      v(1mm)
      grid(columns: (1fr, 1fr, 1fr), column-gutter: 2mm, ..CODES.map(c => box(text(size: 0.9em)[After #h(0.1em) #mv(c, size: 0.95em)#h(0.1em), I guess #h(0.1em) #wbox(size: 11mm)]))) })
  pagebreak()

  // ---- 6: test ----
  ref-mark("sps-test")
  page-title[Test my chart]
  spread(
    read-first("sps-test"),
    build(title: "Ten new rounds", {
      enum(
        [For round 1, guess your partner's favourite.],
        [After that, look at your partner's last throw. Find its line on your chart. Put that guess card face down.],
        [Your partner throws. Turn the card over.])
      v(1mm)
      centre(blank-rounds(([My partner threw], [Tick each right guess]), small: (1,)))
    }),
    { score-line[Right guesses with my chart:]; score-line[Right guesses with no chart, from #page-of("activities", "sps-think"):] },
    { ask[Did the chart help? How do I know?]; wlines(3) })
  pagebreak()

  // ---- 7: break, the partner sees the chart ----
  ref-mark("sps-break")
  page-title(above: [Try to break my chart])[My partner sees the chart]
  spread(
    read-first("sps-break"),
    build(title: "Ten more rounds", {
      par[Show your chart to your partner. Then play 10 more rounds with it.]
      v(1mm)
      centre(blank-rounds(([My partner threw], [Tick each right guess]), small: (1,)))
      v(2mm)
      score-line[Right guesses:]
    }),
    { ask[What did my partner do this time?]; wlines(3) })
  pagebreak()

  // ---- 7b: break, a new partner ----
  ref-mark("sps-break-new")
  page-title(above: [Try to break my chart])[A new partner]
  spread(
    { par[Use the same chart on someone else. Ask first, as before.]; tick-line[I asked my new partner. They said yes.] },
    build(title: "Ten rounds with my old chart", {
      centre(blank-rounds(([My new partner threw], [Tick each right guess]), small: (1,)))
      v(2mm)
      score-line[Right guesses:]
    }),
    { ask[Did the chart fit this person? Why, do I think?]; wlines(3) })
  pagebreak()

  // ---- 8: the twist ----
  step("twist")
  ref-mark("sps-twist")
  spread(
    twist(title: step-of(m, "twist").name, {
      par(text(size: 1.15em, weight: 600, step-of(m, "twist").line))
      par[Tally its first 20 moves, as you did for your partner.]
      v(1mm)
      centre(slots(20, size: 13.4mm))
    }),
    block(width: 92%, tally-table(W.counts, blank: true)),
    { ask[My new partner's favourite is: ring one.]; choices(radio-options("build-and-break", "The child found", part: "Tally")) },
    { ask[For 10 more moves, guess the favourite each time.]
      centre(blank-rounds(([Tick each right guess],), small: ()))
      v(1mm)
      score-line[Right guesses:] })
  pagebreak()

  // ---- 9: the twist, 20 more ----
  ref-mark("sps-more")
  page-title[20 more moves]
  spread(
    { par[Tally 20 more moves of your new partner.]; v(1mm); centre(slots(20, size: 13.4mm)) },
    block(width: 92%, tally-table(W.counts, blank: true)),
    { ask[Is the favourite the same as before? Ring one.]; choices(("Yes", "No", "There is no clear favourite")) },
    { ask[What did my new partner do?]; wlines(3) },
    read-first("sps-die"))
  pagebreak()

  // ---- 10: explain and pass on ----
  step("explain")
  ref-mark("sps-explain")
  page-title[#step-of(m, "explain").name]
  spread(
    read-first("sps-explain"),
    explain(title: "How I know", {
      par[Tell a buddy, your class or someone at home.]
      wline(label: [I know that])
      wline(label: [because I counted])
      wline(label: [I was only guessing when])
      wline(label: [I told:])
    }),
    card(title: [Pass it on], {
      par[At home, show someone how to tally. This time they tally your 20 throws. They ask you first.]
      tick-line[Someone at home tallied my throws.]
      ask[What did they find out about my moves?]
      wlines(2)
    }),
    { ask[What do I want to find out or make next? Who is it for?]; wlines(2) })
  pagebreak()

  // ---- 11: another game ----
  step-mark("three-ways", none, "Another game")
  ref-mark("sps-game")
  page-title[Another game with three moves]
  spread(
    read-first("sps-game"),
    { par[Choose a game with three moves that you and your friends play. If you have none, play suit. Ask your partner first.]
      v(1mm)
      ask[The three moves, and my mark for each:]
      grid(columns: (1fr, 1fr, 1fr), column-gutter: 5mm, ..range(3).map(_ => stack(spacing: 1mm, centre(wbox(size: 20mm)), wline()))) },
    build(title: "My partner's 20 moves", centre(slots(20, size: 13.4mm))),
    { ask[Does my old chart work for this game? Ring one.]; choices(("Yes", "No")) },
    { ask[Why?]; wlines(2) })
  pagebreak()

  // ---- 12: what we kept ----
  step-mark("explain", none, "What we kept")
  ref-mark("sps-kept")
  // The lines below are the site's eight, said as the child would say them, and the die is not named. If the site's list
  // changes, the build stops here so that these lines are read again.
  let on-site = all-blocks(view(m, "evidence")).find(b => b.t == "marks").items
  let read-on = ("The child asked the partner first", "A first score, with no chart", "A tally of 20 throws", "The guessing chart", "The chart, tested on new rounds",
    "The chart, shown to the partner or tried on someone new", "What the die did", "How I know, and when I was guessing, said aloud")
  if on-site != read-on { panic(m.name + ": the site's list of evidence has changed. Read the page What we kept again.") }
  page-title[What we kept]
  let kept = (
    ([I asked my partner first], "sps-meet"), ([My first score, with no chart], "sps-think"), ([My tally of 20 throws], "sps-tally"), ([My guessing chart], "sps-chart"),
    ([My chart, tested on new rounds], "sps-test"), ([My chart, shown to my partner or tried on someone new], "sps-break"), ([What my new partner did], "sps-twist"),
    ([How I know, and when I was guessing, said aloud], "sps-explain"))
  spread(
    grid(columns: (1fr, 1fr), column-gutter: 5mm,
      done[Done: tick the box.],
      not-yet[Not yet: go back, and try again a different way.]),
    keep(title: "My evidence", stack(spacing: 3.2mm, ..kept.map(((words, key)) => grid(columns: (auto, 1fr, auto), column-gutter: 0.6em, align: (left + horizon, left + horizon, right + horizon),
      box(width: 1.3em, height: 1.3em, radius: 0.22em, stroke: 1.1pt + edge, fill: white), words, text(size: 0.8em, fill: muted, page-of("activities", key)))))),
    { ask[My mentor's sentence about what they saw:]; wlines(2) },
    { ask[My sentence back:]; wlines(2) })
}

// =====================================================================================================================
// The teaching guide: for the mentor. Most of it is the site's own mentor text, shown step by step with the pages of the
// two learner's books beside it. The parts that only the guide has are marked "only in the guide" below.
// =====================================================================================================================
#let page-no(kind, key) = { let p = REFS.at(kind, default: (:)).at(key, default: none); if p == none { "?" } else { str(p) } }
// "page 5", "pages 5 and 6" or "pages 5 to 7": where a part of the mission is in one of the learner's books.
#let pages-of(kind, first, last: none) = {
  let a = page-no(kind, first)
  let b = if last == none { a } else { page-no(kind, last) }
  if a == b [page #a] else if a != "?" and b != "?" and int(b) == int(a) + 1 [pages #a and #b] else [pages #a to #b]
}
// Where a part of the mission is in the two learner's books.
#let pages-line(t, a) = block(width: 100%, sticky: true, inset: (x: 3mm, y: 2mm), radius: 1.4mm, fill: mentor-grey, stroke: 0.8pt + muted, {
  set text(size: 0.92em, weight: 600)
  let cells = ()
  if t != none { cells.push([#icon(KINDS.textbook.icon, size: 1em, colour: edge, weight: 2) #h(0.2em) Textbook, #t]) }
  if a != none { cells.push([#icon(KINDS.activities.icon, size: 1em, colour: edge, weight: 2) #h(0.2em) Activities book, #a]) }
  grid(columns: (1fr,) * cells.len(), column-gutter: 4mm, ..cells)
})
#let g-head(body) = block(above: 1.5em, below: 0.7em, sticky: true, h-display(1.5em, body))
#let g-step(key) = context {
  let s = step-of(m, key)
  step-mark(key, s.n, s.name)
  block(above: 1.6em, below: 0.7em, sticky: true, grid(columns: (auto, 1fr), column-gutter: 3mm, align: horizon,
    box(width: 9mm, height: 9mm, radius: 50%, fill: cc(), stroke: 1pt + edge, align(center + horizon, step-icon(key, size: 5.2mm, colour: edge))),
    h-display(1.4em)[Step #s.n: #all-blocks(view(m, key)).find(b => b.t == "stephead").title]))
}
// A table of the guide's own: a head row and plain rows.
#let g-table(head, rows, widths) = {
  set par(justify: false)
  table(columns: widths, stroke: none, inset: (x: 2.2mm, y: 1.8mm), align: left + top,
    fill: (x, y) => if y == 0 { soft } else { none },
    table.header(table.hline(stroke: 0.9pt + edge), ..head.map(h => text(weight: 600, h)), table.hline(stroke: 0.9pt + edge)),
    ..rows.map(r => (..r, table.hline(stroke: 0.5pt + hair))).flatten(),
    table.hline(stroke: 0.9pt + edge))
}

// The mission's name on a mentor's page: a grey double edge, a band in the circle colour, and a few words below it.
#let mentor-band(body) = context block(width: 100%, radius: 2mm, fill: mentor-grey, stroke: (paint: muted, thickness: 2.4pt), inset: 1.2mm, block(width: 100%, radius: 1.2mm, stroke: 0.8pt + muted, inset: 0mm, clip: true, {
  block(width: 100%, fill: cc(), inset: (x: 5mm, y: 4mm), below: 0mm, {
    grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
      text(size: 0.8em, weight: 700, tracking: 0.06em, upper[Stage #m.stage mission]),
      m.meta.map(x => if x.at("area", default: 0) == 1 { chip(x.s, size: 0.78em) } else { box(inset: (x: 0.7em, y: 0.34em), radius: 1em, fill: white, stroke: 0.8pt + edge, text(size: 0.78em, weight: 600, x.s)) }).join(h(0.4em)))
    v(1mm)
    h-display(2.4em, m.title, weight: 800)
  })
  block(width: 100%, inset: (x: 5mm, y: 3.6mm), text(size: 1.08em, body))
}))
// Lines of the site that speak of the page itself, which a book cannot say. Each must still be on the site, or the build stops.
#let ON-SCREEN = (
  start: ("This page is for the adult who leads: a teacher, a parent or a volunteer. The child needs no screen.",),
  test: ("Fill in both scores to compare them.",),
  safety: ("This page keeps no names.",),
)
#let guide() = {
  need(m, "start", ON-SCREEN.start)
  need(m, "build-and-break", ON-SCREEN.test, part: "Test")
  need(m, "mentor", ON-SCREEN.safety)
  let SKIP = ON-SCREEN.values().flatten()
  let mentor-view = view(m, "mentor")
  let mc(title) = { let c = all-blocks(mentor-view).find(b => b.t == "card" and b.title == title); if c == none { panic(m.name + ": no mentor card named " + title) }; c }
  let start = view(m, "start")
  chapter-mark(m.title)
  ref-mark("sps")
  // ---- the mission at a glance ----
  mentor-band(m.lede)
  grid(columns: (1fr, 1fr), column-gutter: 6mm,
    { let c = site-card(m, "start", "What the child will have at the end"); block(above: 1.2em, below: 0.5em, h-display(1.1em, c.title)); show-blocks(m, inside(c), key: "start", skip: SKIP)
      par[All of it is in the child's Activities book.] },
    { let c = site-card(m, "start", "You need"); block(above: 1.2em, below: 0.5em, h-display(1.1em, c.title)); show-blocks(m, inside(c), key: "start", skip: SKIP)
      par[The learner's two books: the Textbook to read together, and the Activities book to write in.] })
  g-head(mc("What this mission is for").title)
  site-table(m, nth(inside(mc("What this mission is for")), "table", 1), widths: (auto, 1fr))

  // ---- what the child makes, as it looks when it is done. Only in the guide. ----
  block(above: 1.6em, breakable: false, {
    block(below: 0.5em, h-display(1.1em)[What a finished tally and chart look like])
    par[These are the ones that Adi makes from Wen's throws in the Textbook, on #page-of("textbook", "sps-tally") and #page-of("textbook", "sps-chart"). A child's own will have other numbers.]
    v(1mm)
    grid(columns: (1.25fr, auto, auto), column-gutter: 4mm, align: left + top,
      labelled(width: 100%)[The tally of 20 throws][#tally-table(W.counts)],
      labelled[The chart of what came next][#chart-grid(W.chart, size: 11mm)],
      labelled[The three lines to guess with][#v(2mm) #align(left, chart-lines(W.lines, size: 5.4mm)) #v(2mm)])
  })

  // ---- the plan ----
  step-mark(none, none, "The plan")
  g-head(mc("A plan for the sessions").title)
  let plan = nth(inside(mc("A plan for the sessions")), "table", 1)
  // The pages of the two learner's books for each row of the site's plan, in the same order. Only in the guide.
  let where = (("sps", "sps-meet"), ("sps-think", "sps-think"), ("sps-ways", "sps-ways"), ("sps-tally", "sps-tally"), ("sps-chart", "sps-chart"), ("sps-test", "sps-test"),
    ("sps-break", "sps-break"), ("sps-new", "sps-break-new"), ("sps-twist", "sps-twist"), ("sps-die", "sps-more"), ("sps-explain", "sps-explain"), ("sps-explain", "sps-explain"), ("sps-game", "sps-game"))
  if plan.rows.len() != where.len() + 1 { panic(m.name + ": the site's plan has a different number of sessions now. Match the pages in book.typ to it.") }
  block(breakable: false, {
    set text(size: 0.96em)
    table(columns: (auto, auto, 1fr, auto, auto), stroke: none, inset: (x: 2.2mm, y: 1.6mm), align: (x, y) => if x >= 3 { center + top } else { left + top },
      fill: (x, y) => if y == 0 { soft } else { none },
      table.hline(stroke: 0.9pt + edge),
      ..plan.rows.first().map(c => text(weight: 600, say(m, c.x))), text(weight: 600)[Textbook], text(weight: 600)[Activities],
      table.hline(stroke: 0.9pt + edge),
      ..plan.rows.slice(1).zip(where).map(((row, w)) => (..row.map(c => say(m, c.x)), [p. #page-no("textbook", w.at(0))], [p. #page-no("activities", w.at(1))], table.hline(stroke: 0.5pt + hair))).flatten(),
      table.hline(stroke: 0.9pt + edge))
  })
  par[Each page number is where that session starts. After session 12, the child reads What I keep on #page-of("textbook", "sps-keep") of the Textbook, and fills in What we kept on #page-of("activities", "sps-kept") of the Activities book.]
  show-blocks(m, inside(mc("A plan for the sessions")).filter(b => b.t == "p"), key: "mentor")
  par[Sessions 5 and 6 each end with a page of the Textbook about an idea: learning on #page-of("textbook", "sps-learning"), and evidence on #page-of("textbook", "sps-evidence"). Session 10 ends with chance, on #page-of("textbook", "sps-chance").]
  block(above: 1.2em, below: 0.5em, h-display(1.1em, mc("In a class").title))
  // The site's last sentence here is about its own page, so the guide says what holds for the books.
  par[#but-last-sentence(plain(nth(inside(mc("In a class")), "p", 1).x)) Each child writes in their own Activities book.]

  // ---- step by step ----
  g-head[Step by step]
  par[Each step below is the mission's own page on the site, with the pages of the two books beside it. Where the site has a tool, a square code opens it. A line that starts with a pencil is something to ask the child, or to write down in their words.]
  // each step, with its first and last page in the Textbook and in the Activities book
  let steps = (
    ("meet", "sps", "sps-meet", "sps-meet", "sps-cards"), ("think-first", "sps-think", "sps-think", "sps-think", "sps-think"),
    ("three-ways", "sps-ways", "sps-next", "sps-ways", "sps-ways"), ("build-and-break", "sps-tally", "sps-new", "sps-tally", "sps-break-new"),
    ("twist", "sps-twist", "sps-chance", "sps-twist", "sps-more"), ("explain", "sps-explain", "sps-explain", "sps-explain", "sps-explain"))
  for (key, t, t-last, a, a-last) in steps {
    g-step(key)
    pages-line(pages-of("textbook", t, last: t-last), pages-of("activities", a, last: a-last))
    if key == "twist" {
      mentor(title: "Keep the twist a secret")[The learner's books do not say what the new partner is. The Textbook stops on #page-of("textbook", "sps-twist") and asks the child to turn the page only after meeting it. So bring the die out yourself, and open #page-of("textbook", "sps-die") together afterwards.]
    }
    let blocks = view(m, key).filter(b => b.t != "stephead")
    for b in blocks {
      if b.t == "parts" {
        for part in b.parts {
          block(above: 1.2em, below: 0.5em, sticky: true, text(size: 0.86em, weight: 700, tracking: 0.05em, fill: muted, upper[Part: #part.name]))
          show-blocks(m, part.b, key: key, skip: SKIP)
        }
      } else { show-blocks(m, (b,), key: key, skip: SKIP) }
    }
  }

  // ---- what the child keeps, and what you look for ----
  step-mark(none, none, "After the six steps")
  g-head[What the child keeps]
  pages-line(page-of("textbook", "sps-keep"), page-of("activities", "sps-kept"))
  par[#first-sentence(plain(nth(view(m, "evidence"), "p", 1).x)) In the Activities book, the child ticks each of these when it is done:]
  list(..all-blocks(view(m, "evidence")).find(b => b.t == "marks").items)
  for title in ("The moment that tests the habit", "What to look for") {
    let c = mc(title)
    block(above: 1.3em, below: 0.5em, sticky: true, h-display(1.2em, c.title))
    show-blocks(m, inside(c).filter(b => b.t != "pick"), key: "mentor")
    let pick = inside(c).find(b => b.t == "pick")
    if pick != none {
      par(text(weight: 600, say(m, pick.label) + [:]))
      grid(columns: (1fr,) * pick.options.len(), column-gutter: 1.6mm, ..pick.options.map(o => block(width: 100%, height: 19mm, inset: 2mm, radius: 1.4mm, stroke: 0.8pt + muted, fill: mentor-grey, {
        let (n, words) = o.split(": ")
        text(size: 0.92em)[#text(weight: 700, n) #linebreak() #words]
      })))
    }
  }

  // ---- only in the guide: what a child may say ----
  g-head[What a child may say, and what to ask back]
  par[Listen for these. Answer with a question, so that the child does the thinking.]
  g-table(([A child may say], [What may be behind it], [Ask back]), (
    ([“The die likes #NAME.at(F.die.first.favourites.at(0)).”], [After 20 rolls one move has come most. The child reads that as a favourite, as it was for a person.], [“Roll 20 more. Is it the same move?”]),
    ([“It was stone three times, so it will not be stone now.”], [The child thinks that the die remembers.], [“Does the die know what it rolled last? How could we check?” Then tally what came after stone.]),
    ([“I got #W.test.chart, so my chart always works.”], [One good score feels like proof.], [“What might you get tomorrow?” Test again on another day. The Textbook has this on #page-of("textbook", "sps-evidence").]),
    ([“I got 2. I am bad at this.”], [The child reads a low score as failing.], [“What did you find out about your partner?” The task is to guess, and to say how you know.]),
    ([“My chart is broken.”], [It failed on a new partner, and the child expected one chart to fit everyone.], [“Whose throws made this chart?”]),
    ([“#cap(NAME.at(W.favourite)) is the best move.”], [The child mixes up the move that a partner throws most with the move that wins.], [“Best for whom? If your partner throws #NAME.at(W.favourite), what beats it?”]),
    ([“My chart has 20 marks.”], [A pair of boxes was counted twice. Twenty throws give #W.marks pairs.], [“Put a finger on each pair as you count. Which box has no box after it?”]),
  ), (0.9fr, 1.1fr, 1.2fr))

  // ---- only in the guide: less, and more ----
  g-head[For a learner who needs less, or more]
  g-table(([The learner], [What to change]), (
    ([Needs less], [Stop at the favourite. Skip the chart in sessions 5 and 6, and test the favourite on ten new rounds. An older buddy can also keep the chart while the child reads the throws aloud.]),
    ([Needs more], [Play to win: the child puts down the card that beats the guess, and counts wins. Or tally 40 throws and ask whether a longer tally gives a better chart.]),
    ([Is older, and starts here], [Stages are not ages. An older learner can do Steps 1 to 3 in one session and use the Tally keeper on the site for the counting. The questions about evidence and chance stay the same.]),
  ), (auto, 1fr))

  // ---- only in the guide: the open sessions ----
  g-head[Another game, for the open sessions]
  pages-line(pages-of("textbook", "sps-game", last: "sps-suit"), pages-of("activities", "sps-game"))
  par[The plan leaves three sessions open. In the Textbook, the two families visit Adi's cousins in Batam, in Indonesia, and the children meet suit. It has three moves: a thumb for the elephant, a first finger for the person, and a little finger for the ant. The elephant beats the person, the person beats the ant, and the ant beats the elephant.]
  par[Ask your learners which hand games they know, and who taught them. A game from a child's own family is the better choice. The point is the same with any game: the old chart was made for other moves and another partner, so the child counts again.]

  // ---- the rest of the site's mentor notes ----
  for title in ("What the chart is", "With no devices", "Safety and permission", "Lessons to draw on", "Why it is built this way") {
    let c = mc(title)
    block(above: 1.3em, below: 0.5em, sticky: true, h-display(1.2em, c.title))
    show-blocks(m, inside(c), key: "mentor", skip: SKIP)
    if title == "Safety and permission" { list[The Activities book asks for the kind of partner, and never for a name.] }
  }
}
