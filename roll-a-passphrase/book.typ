// Roll a passphrase (Stage 4): the pages that only the books have.
// A sentence that the site and a book share is written once, in mission.js, and pulled here by name (site-card, site-line, site-find).
// A number is worked out once, by logic.js and shared/lib.js through book.facts.js, and read here as F. So nothing below states a count by hand.
// The story follows Wen as she helps her grandmother, Ah Ma. Adi is her partner: he spots the die, plays the attacker and finds a weak spot.
// In the open sessions a family from Korea shows them yut, and they test whether its four sticks could choose the words.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/books/ideas/chance.typ"
#import "/books/ideas/evidence.typ"
#import "/books/ideas/adversaries.typ"

#let m = mission("roll-a-passphrase")
#let F = m.facts
#let L = F.lists
// Stage 1's chart of what came next, with Stage 1's own numbers, for the page that joins check 1 to it.
#import "/scissors-paper-stone/book.typ": chart-grid as stage-1-chart
#let S1 = json("/books/gen/scissors-paper-stone.json").facts.wen
#let step(key) = { let s = step-of(m, key); step-mark(key, s.n, s.name) }
#let radio-options(key, starts, part: none) = radio-options-of(m, key, starts, part: part)
#let g-step(key) = g-step-of(m, key)
#let mentor-band(body) = mentor-band-of(m, body)
// One of the site's lines, by its first words, as words to print.
#let told(key, starts, part: none) = say(m, site-line(m, key, starts, part: part).x)
// A line of the site with some of its words changed for paper. The build stops if the site no longer says them.
#let reword(s, from, to) = { if not s.contains(from) { panic(m.name + ": the site no longer says \"" + from + "\"") }; s.replace(from, to) }
#let num(v, size: 1em) = text(size: size, weight: 700, features: (), str(v))
#let num-word(n) = ("no", "one", "two", "three", "four", "five", "six").at(n)

// A label inside a drawing is dark when it is under 10 pt. A pale label of that size is lost in a photocopy.
// ---------- twenty numbers in a row ----------
// link is the list that says, for each number, whether it is the same as the one before it. A bar joins each such pair.
#let num-strip(a, size: 7.5mm, link: none, fill: i => white, strong: i => false, small: 0.5mm, big: 1.6mm, numbers: false) = {
  let xs = ()
  let x = 0mm
  for i in range(a.len()) { xs.push(x); x += size + if calc.rem(i, 5) == 4 { big } else { small } }
  box(width: xs.last() + size, height: size + if link == none { 0mm } else { 3.4mm }, {
    for (i, v) in a.enumerate() { place(dx: xs.at(i), cellbox(if v == none { none } else { num(v, size: size * 0.56) }, size, fill: fill(i), strong: strong(i), n: if numbers { i + 1 })) }
    if link != none { for (i, same) in link.enumerate() { if same == 1 { place(dx: xs.at(i - 1) + size * 0.22, dy: size + 1.1mm, rect(width: xs.at(i) - xs.at(i - 1) + size * 0.56, height: 1.7mm, radius: 0.85mm, fill: edge)) } } }
  })
}
// A few numbers in a row, with a bar under each pair of neighbours. The bar is filled where the two numbers are the same,
// as in the strips above, and open where they differ. Two pairs that share a box have their bars at two heights.
#let pairs-strip(a, same, size: 9.5mm, gap: 1.6mm) = {
  let step = size + gap
  box(width: a.len() * size + (a.len() - 1) * gap, height: size + 6.4mm, {
    for (i, v) in a.enumerate() { place(dx: i * step, cellbox(num(v, size: size * 0.56), size)) }
    for i in range(1, a.len()) {
      place(dx: (i - 1) * step + size * 0.24, dy: size + 1.2mm + calc.rem(i - 1, 2) * 2.7mm,
        rect(width: step + size * 0.52, height: 1.9mm, radius: 0.95mm, fill: if same.at(i) == 1 { edge } else { white }, stroke: 0.9pt + edge))
    }
  })
}
// A link back to Stage 1. Its chart counted pairs too: a throw and the throw after it. Three of its boxes hold the pairs
// where the move is the same twice, which is what check 1 counts in a list of numbers. The page states this and asks nothing,
// because it already has one open question. A learner who starts at Stage 4 can read it as a part of the story.
#let from-stage-1() = {
  let home = home-of("learning/from-examples")
  let same = ("s", "p", "t").map(c => S1.chart.at(c).at(c))
  // The page says twenty in words, as the rest of this book does. So the build stops if Stage 1 no longer has twenty throws.
  if S1.throws.len() != 20 or S1.marks != L.first.pairs { panic(m.name + ": Stage 1 no longer has twenty throws and as many pairs as a list of twenty numbers") }
  lean("learning/from-examples", m.stage)
  context block(width: 100%, breakable: false, radius: R, fill: tint(cc(), 14), stroke: 0.9pt + edge, inset: (x: 4mm, y: 3.2mm),
    grid(columns: (auto, 1fr), column-gutter: 5mm, align: (center + horizon, left + horizon),
      stage-1-chart(S1.chart, size: 11mm, ring: false, same: true),
      { set par(leading: 0.55em, spacing: 0.7em)
        block(below: 0.7em, box(inset: (x: 0.7em, y: 0.28em), radius: 1em, fill: white, stroke: 0.9pt + edge,
          text(font: display, weight: 700, size: 0.76em, fill: edge)[#icon(LOOK.icons.keep, size: 1em, colour: edge) #h(0.15em) #home-words(home)]))
        par[Adi's chart counted what Wen threw after each move. Her twenty throws made #S1.marks pairs.]
        par[The three boxes with a thick edge count the same move twice in a row: #same.map(str).join(" + ") = #same.sum().]
        par(text(weight: 600)[Check 1 counts the same thing in a list of numbers.])
      }))
}
// A strip with its name in front of it.
#let named-strip(name, a, ..args) = box(stack(spacing: 1.8mm, align(left, text(size: 0.66em, weight: 700, name)), num-strip(a, ..args)))
// How often each of the six numbers came, as six bars.
#let count-bars(counts, w: 5mm, h: 13mm, top: 7) = context grid(columns: (w,) * 6, column-gutter: 1.3mm, row-gutter: 0.9mm, align: center + bottom,
  ..counts.map(c => stack(spacing: 0.7mm, text(size: 8pt, weight: 700, features: (), str(c)), rect(width: w, height: calc.max(c / top * h, 0.5mm), radius: (top: 0.9mm), fill: cc(), stroke: 0.9pt + edge))),
  ..range(1, 7).map(v => text(size: 8pt, weight: 600, fill: ink, features: (), str(v))))
// The three checks on two or three lists, side by side. cols is a list of (name, the checked list).
#let checks-table(cols, first: 1.2fr, bars: 13mm, barw: 5mm, size: 1em) = context {
  let colour = cc()
  set text(size: size)
  let head(b) = block(width: 100%, inset: (x: 2mm, y: 2.2mm), radius: 1.4mm, fill: colour, stroke: 0.9pt + edge, align(center, par(leading: 0.4em, text(size: 0.72em, weight: 700, b))))
  let label(n, b) = grid(columns: (auto, 1fr), column-gutter: 2.2mm, align: (center + horizon, left + horizon),
    box(width: 6.6mm, height: 6.6mm, radius: 50%, stroke: 1pt + edge, fill: white, align(center + horizon, num(n, size: 0.7em))), par(leading: 0.45em, text(size: 0.78em, weight: 600, b)))
  let big(n, words) = align(center + horizon, [#h-display(1.35em, str(n)) #h(0.1em) #text(size: 0.72em, words)])
  let rule = grid.hline(stroke: 0.7pt + hair)
  grid(columns: (first,) + (1fr,) * cols.len(), column-gutter: 3mm, row-gutter: 0mm, inset: (y: 2.2mm), align: horizon,
    [], ..cols.map(c => head(c.at(0))), rule,
    label(1, [The same number twice in a row]), ..cols.map(c => big(c.at(1).doubles, if c.at(1).doubles == 1 [time] else [times])), rule,
    label(2, [How often each number came]), ..cols.map(c => align(center + horizon, count-bars(c.at(1).counts, h: bars, w: barw))), rule,
    label(3, [The guesser's score]), ..cols.map(c => big(c.at(1).best.right, [out of #c.at(1).best.of])))
}
// The first numbers of a list, what the guesser said before each one, and whether it was right.
#let row-label(b, width: 25mm) = box(width: width, align(right, par(leading: 0.4em, text(size: 0.62em, weight: 600, fill: ink, b))))
#let guess-run(a, run, n: 8, size: 11.6mm, who: [Wen's numbers]) = grid(columns: (auto,) + (size,) * n, column-gutter: (3mm,) + (1.8mm,) * (n - 1), row-gutter: 2.2mm, align: (right + horizon,) + (center + horizon,) * n,
  row-label(who), ..range(n).map(i => cellbox(num(a.at(i), size: size * 0.5), size, n: i + 1)),
  row-label[The guess before it], [], ..range(n - 1).map(i => cellbox(num(run.at(i).guess, size: size * 0.5), size, dashed: true)),
  row-label[Right?], [], ..range(n - 1).map(i => if run.at(i).right == 1 { yes } else { no }))

// ---------- the chart ----------
// One face of a die, with its spots. A screen reader hears the number that the face shows.
#let die-face(n, size: 11mm, fill: white) = box(width: size, height: size, radius: size * 0.18, fill: fill, stroke: 1.2pt + edge, baseline: 22%, described("a die that shows " + str(n), block(width: 100%, height: 100%, {
  let spots = ((), ((1, 1),), ((0, 0), (2, 2)), ((0, 0), (1, 1), (2, 2)), ((0, 0), (0, 2), (2, 0), (2, 2)), ((0, 0), (0, 2), (1, 1), (2, 0), (2, 2)), ((0, 0), (0, 2), (1, 0), (1, 2), (2, 0), (2, 2))).at(n)
  let d = size * 0.17
  for (r, c) in spots { place(dx: size * (0.22 + 0.28 * c) - d / 2, dy: size * (0.22 + 0.28 * r) - d / 2, circle(radius: d / 2, fill: edge)) }
})))
// One block of the chart: six rows of six words. row and col pick out one word, as the second and third rolls do.
#let block-table(n, row: none, col: none, size: 0.74em, blocks: F.chart.blocks) = context {
  let colour = cc()
  let b = blocks.at(n - 1)
  set text(size: size)
  table(columns: (auto,) + (1fr,) * 6, stroke: 0.7pt + hair, inset: (x: 1.2mm, y: 2.1mm), align: center + horizon,
    fill: (x, y) => if x == 0 or y == 0 { soft } else if y == row and x == col { colour } else if y == row or x == col { tint(colour, 32) } else { white },
    table.cell(text(weight: 700)[Block #n]), ..range(1, 7).map(c => num(c)),
    ..range(6).map(r => (num(r + 1), ..range(6).map(c => if r + 1 == row and c + 1 == col { table.cell(stroke: 2pt + edge, text(weight: 700, b.at(r).at(c))) } else { b.at(r).at(c) }))).flatten())
}
// Three rolls and the word that they choose.
#let roll-word(rolls, word, size: 10mm, labels: false) = box(grid(columns: 5, column-gutter: 1.8mm, row-gutter: 1.4mm, align: center + horizon,
  ..rolls.map(r => die-face(r, size: size)), arrow(length: 9mm), box(inset: (x: 3.4mm, y: 2.4mm), radius: 1.6mm, fill: white, stroke: 1.3pt + edge, text(weight: 700, word)),
  ..if labels { (..([block], [row], [column]).map(t => text(size: 0.6em, weight: 600, fill: ink, t)), [], []) } else { () }))
// A passphrase, set apart.
#let phrase(words, size: 1.25em) = context box(inset: (x: 5mm, y: 3.4mm), radius: R, fill: tint(cc(), 30), stroke: 1.3pt + edge, text(size: size, weight: 700, font: display, words.join("  ")))

// ---------- counting ----------
// A table on a learner's page: a head row in the circle's colour, and plain rows.
#let l-table(head, rows, widths, size: 0.92em, at: left + horizon) = context {
  let colour = cc()
  set text(size: size)
  set par(leading: 0.5em)
  table(columns: widths, stroke: none, inset: (x: 2.6mm, y: 2.3mm), align: at,
    fill: (x, y) => if y == 0 { tint(colour, 55) } else { white },
    table.hline(stroke: 1.1pt + edge), ..head.map(h => text(weight: 700, h)), table.hline(stroke: 1.1pt + edge),
    ..rows.map(r => (..r, table.hline(stroke: 0.6pt + hair))).flatten(), table.hline(stroke: 1.1pt + edge))
}
// Two words: every first word with every second word. A square that stands for 216 rows of 216.
#let square-216(size: 64mm) = context {
  let colour = cc()
  let lab(b) = text(size: 0.66em, weight: 600, fill: ink, b)
  let side = F.chart.size
  box(width: size + 31mm, height: size + 12mm, {
    place(dx: 31mm, dy: 0mm, box(width: size, align(center, lab[#side second words])))
    place(dx: 31mm, dy: 5mm, box(width: size, { place(left, lab(F.attack.first)); place(right, lab(F.attack.last)) }))
    place(dx: 0mm, dy: 12mm, box(width: 29mm, height: size, { place(top + right, lab(F.attack.first)); place(horizon + right, align(right, lab[#side first \ words])); place(bottom + right, lab(F.attack.last)) }))
    place(dx: 31mm, dy: 12mm, rect(width: size, height: size, radius: 1mm, fill: tint(colour, 30), stroke: 1.2pt + edge))
    for i in range(1, 6) {
      place(dx: 31mm + i * size / 6, dy: 12mm, line(angle: 90deg, length: size, stroke: 0.5pt + white))
      place(dx: 31mm, dy: 12mm + i * size / 6, line(length: size, stroke: 0.5pt + white))
    }
    place(dx: 31mm, dy: 12mm, box(width: size, height: size, align(center + horizon, box(inset: (x: 2.6mm, y: 1.8mm), radius: 1.4mm, fill: white, stroke: 1pt + edge, text(size: 0.8em, weight: 700, features: ())[#side × #side]))))
  })
}
// One word: the chart's words in a row, from the first to the last. The square above grows out of this row.
#let row-216(size: 110mm, height: 11mm) = context {
  let colour = cc()
  let lab(b) = text(size: 0.66em, weight: 600, fill: ink, b)
  let side = F.chart.size
  box(width: size, height: height + 7mm, {
    place(dx: 0mm, dy: 0mm, box(width: size, { place(left, lab(F.attack.first)); place(right, lab(F.attack.last)) }))
    place(dx: 0mm, dy: 7mm, rect(width: size, height: height, radius: 1mm, fill: tint(colour, 30), stroke: 1.2pt + edge))
    for i in range(1, 6) { place(dx: i * size / 6, dy: 7mm, line(angle: 90deg, length: height, stroke: 0.5pt + white)) }
    place(dx: 0mm, dy: 7mm, box(width: size, height: height, align(center + horizon, box(inset: (x: 2.6mm, y: 1.4mm), radius: 1.4mm, fill: white, stroke: 1pt + edge, text(size: 0.8em, weight: 700, features: ())[#side words]))))
  })
}
// The attacker's tries, in the order of the chart. items is a list of (the number of the try, the word, whether it is the secret).
#let tries(items, width: 100%) = context {
  let colour = cc()
  block(width: width, inset: (x: 4mm, y: 3mm), radius: R, fill: white, stroke: 1.1pt + edge, {
    set text(size: 0.92em)
    grid(columns: (auto, 1fr, auto), column-gutter: 4mm, row-gutter: 2.6mm, align: (right + horizon, left + horizon, left + horizon),
      ..items.map(((n, word, found)) => if n == none { ([], stack(spacing: 1mm, ..range(3).map(_ => circle(radius: 0.5mm, fill: muted))), []) }
        else { (text(fill: quiet, features: (), [Try #n]), if found { box(inset: (x: 2.4mm, y: 1.2mm), radius: 1.2mm, fill: colour, stroke: 1pt + edge, text(weight: 700, word)) } else { word }, if found { text(size: 0.9em, weight: 600)[Found.] } else { [] }) }).flatten())
  })
}

// ---------- yut ----------
// One stick, seen from above: its flat side is plain, and its round side is filled and has a dark line along it.
// The line tells the two sides apart where the colour is lost, as in a photocopy. It is also what the learner draws on a stick.
#let stick(flat, w: 5.4mm, h: 25mm) = context box(width: w, height: h, radius: w * 0.42, stroke: 1.2pt + edge, fill: if flat { white } else { cc() },
  if not flat { place(dx: w * 0.5, dy: h * 0.14, line(angle: 90deg, length: h * 0.72, stroke: (paint: edge, thickness: calc.max(1.3pt, w * 0.11), cap: "round"))) })
#let sticks(flat, w: 5.4mm, h: 25mm) = box(stack(dir: ltr, spacing: w * 0.5, ..range(4).map(i => stick(i < flat, w: w, h: h))))
// Bars for a tally of throws, one for each of the five results.
#let h-bars(rows, width: 60mm, top: none) = context {
  let most = if top == none { calc.max(..rows.map(r => r.at(1))) } else { top }
  grid(columns: (auto, width, auto), column-gutter: 2.6mm, row-gutter: 2mm, align: (right + horizon, left + horizon, left + horizon),
    ..rows.map(((name, n)) => (text(size: 0.8em, weight: 600, name),
      box(width: width, height: 6.4mm, radius: 1.2mm, stroke: 0.8pt + hair, align(left, rect(width: n / most * 100%, height: 100%, radius: 1.2mm, fill: cc(), stroke: 1pt + edge))),
      num(n, size: 0.86em))).flatten())
}

// ---------- the story ----------
// Pictures of the story. Each says what it shows, in a string written from the picture as drawn. A screen reader reads
// these words in place of the picture, and a frame with them stands in where a picture file is missing.
#let SCENES = (
  stall: ("stage-4/rap-stall.png", "Ah Ma stands in her noodle stall at a hawker centre and frowns at her phone. Wen sits at a table in front of the stall with her chin in her hands. Mebi looks out of her school bag."),
  help: ("stage-4/rap-help.png", "At home in the evening, Ah Ma rolls a die at the table, beside a tablet that shows a list. Wen sits with her back to the table and her hands over her eyes. Mebi covers its eyes too."),
  yut: ("stage-4/rap-yut.png", "A living room. Jiwoo’s grandmother, in a hanbok, throws four wooden sticks above a board on a mat. Jiwoo kneels beside her and cheers. Wen, Adi and Mebi watch from the other side of the mat."),
)
#let scene(key, height: 70mm) = picture(SCENES.at(key).at(0), height: height, shows: SCENES.at(key).at(1))
// Ah Ma has two portraits: smiling at home, and puzzled at her stall with her phone.
#let ah-ma(body, side: "left", size: 21mm, face: none) = other-says([Ah Ma], body, key: if face == none { "ah-ma" } else { "ah-ma-" + face }, side: side, size: size, alt: if face == none { auto } else { "Ah Ma, " + face })
// Mebi's questions, written once. The textbook asks them, and the solutions book says what to listen for.
#let ASK = (
  open: [Can a person pick a password that nobody can guess?],
  rule: [Why should even a helper never see the password?],
  random: [What makes a list look random to you?],
  hardest: [Which way do you think is hardest to guess? Why?],
  which: [Which list came from the die?],
  even: [Wen used every number 3 or 4 times. Why might a person do that?],
  catch: [Which of the three rules would catch your own list?],
  owe: [A die has not rolled a 6 for a long time. Is a 6 more likely now?],
  pass: [Wen's new list passes all three checks. Is it random now?],
  chatbot: [Would you let a chatbot choose a passphrase? Why?],
  remember: [How could Wen remember these four words?],
  trust: [For a real passphrase, which numbers would you trust? Why?],
  made: [What would you ask about a list, before you let it choose a secret?],
  left: [The attacker knows your chart. What do they still not know?],
  twice: [With two words, are there twice as many to try, or far more?],
  two: [For each first word there are #F.chart.size second words. So how many passphrases of two words are there?],
  order: [#cap(F.attack.kite.phrase) is try #F.attack.kite.at, and #F.attack.wave.phrase is try #F.attack.wave.at. Is #F.attack.wave.phrase the safer word?],
  class: [What does your class find?],
  told: [What happens to the count if you tell a friend one of your four words?],
  keep: [What would you keep, and what would you change?],
  aim: [What do you want to make better next, and for whom?],
  fair: [What else could choose fairly among six things? How would you test it?],
)
// The three twists. On the learner's pages these words must not come before the page that tells Wen's twist. The build checks.
#let SECRET = ("too long", "too many to type", "another language", "capital letter", "16 characters", "locks after")
// What Wen says in Step 6, written once. The solutions book shows it as an example.
#let SAID = (
  idea: [The idea I tested: a person can pick numbers as well as a die can.],
  broke: [What broke: my own idea. Adi told my list from the die's at once.],
  also: [My way of rolling again broke too. I wanted to skip the words that I did not like.],
  tip: [Make the list big enough to read before your person starts to roll.],
)

// =====================================================================================================================
// The textbook: read together, about 100 words on a page.
// =====================================================================================================================
#let textbook() = {
  let FACE = 21mm
  let one = L.first
  let die = L.die
  let two = L.second
  let rule = nth(inside(site-card(m, "meet", "The one rule")), "p", 1)
  // ---- 1: the mission opens ----
  chapter-mark(m.title)
  ref-mark("rap")
  secret-mark(m.title, SECRET, "rap", "rap-twist")
  spread(
    mission-title(m),
    scene("stall", height: 84mm),
    par[Ah Ma's phone asks for a password again. The bank app has one. The app for orders has one. So does the app for her supplier.],
    ah-ma(size: FACE, face: "puzzled")[So many passwords. How to remember them all?],
    says("wen", face: "thinking", side: "right", size: FACE)[We are learning about this at school, Ah Ma. Let me find out.],
    mebi-asks(ASK.open))
  pagebreak()

  // ---- 2: meet your person ----
  ref-mark("rap-meet")
  step("meet")
  page-title[#all-blocks(view(m, "meet")).find(b => b.t == "stephead").title]
  let q1 = unnumbered(plain(site-find(m, "meet", "field", "1. ").label))
  let q2 = unnumbered(plain(site-find(m, "meet", "field", "2. ").label))
  let said-yes = site-find(m, "meet", "tick", "3. They said yes")
  spread(
    par(told("meet", "Choose one person in your family")),
    par[Wen chooses Ah Ma. She asks three questions.],
    says("wen", size: FACE)[#q1],
    ah-ma(side: "right", size: FACE)[Many. More every year.],
    says("wen", size: FACE)[#q2],
    ah-ma(side: "right", size: FACE, face: "puzzled")[I forget which one goes where.],
    says("wen", size: FACE)[May I show you a new way in a few weeks?],
    ah-ma(side: "right", size: FACE)[Can. But make it quick. I have a stall to run.])
  pagebreak()

  // ---- 3: the one rule ----
  ref-mark("rap-rule")
  page-title(above: [A habit to keep])[The one rule]
  spread(
    context block(width: 100%, radius: R, fill: tint(cc(), 30), stroke: 1.6pt + edge, inset: 5mm, {
      set par(leading: 0.6em)
      text(weight: 600)[#first-sentence(plain(rule.x)) Never write a real one in a book. #last-sentence(plain(rule.x))]
    }),
    par[Ah Ma starts to tell Wen the password for her bank.],
    says("wen", face: "surprised", size: FACE)[Stop, Ah Ma! Please don't tell me. A password is only for you.],
    ah-ma(side: "right", size: FACE, face: "puzzled")[Not even you?],
    says("wen", size: FACE)[Not even me. I can help you without ever seeing it.],
    mebi-asks(ASK.rule),
    foot: your-turn("rap-meet"))
  pagebreak()

  // ---- 4: think first ----
  ref-mark("rap-think")
  step("think-first")
  page-title[Think first: be a die]
  let later = site-find(m, "think-first", "radios", "Later, a classmate")
  spread(
    par(told("think-first", "Do this step alone")),
    par[Wen pretends that she is a die. She writes twenty numbers from 1 to 6, as random as she can make them, and turns her card over.],
    // The numbers are not printed here. A reader who had seen them could pick Wen's list in Step 4 from memory.
    centre(context block(inset: (x: 5mm, y: 4mm), radius: R, fill: white, stroke: 1.3pt + edge, stack(spacing: 2.6mm,
      num-strip((none,) * one.n, fill: i => tint(cc(), 30)),
      text(size: 0.62em, weight: 600, fill: ink)[Wen's card, face down. You will see her numbers in Step 4.]))),
    par[Then she makes one guess. Later, Adi will see her twenty numbers beside twenty rolls of a real die. Will he be able to tell which is which?],
    says("wen", size: FACE)[#plain(later.options.at(1)). My numbers look random to me.],
    mebi-asks(ASK.random),
    foot: your-turn("rap-think"))
  pagebreak()

  // ---- 5: three ways, the first two ----
  ref-mark("rap-ways")
  step("three-ways")
  page-title[#all-blocks(view(m, "three-ways")).find(b => b.t == "stephead").title]
  let way(t) = site-card(m, "three-ways", t)
  let way-says(t) = say(m, nth(inside(way(t)), "p", 1).x)
  spread(
    par(told("three-ways", "Here are three ways")),
    card(title: [1. #way("Think of one yourself").title], {
      par(way-says("Think of one yourself"))
      par[Wen thinks of #text(weight: 700)[durian8]. She loves durian, and 8 is a lucky number in her family.]
      says("adi", face: "thinking", size: FACE - 3mm)[I know you. I would try your favourite things first.]
    }),
    card(title: [2. #way("Change a word with tricks").title], {
      par(way-says("Change a word with tricks"))
      says("adi", face: "doubtful", size: FACE - 3mm)[Lots of people swap a for \@ and o for 0. So an attacker tries those swaps too.]
    }))
  pagebreak()

  // ---- 6: the third way, and a choice ----
  ref-mark("rap-ways-3")
  page-title(above: [Way 3])[#way("Let dice choose the words").title]
  spread(
    par(way-says("Let dice choose the words")),
    centre(roll-word(F.chart.example.rolls, F.chart.example.word, size: 13mm)),
    says("wen", size: FACE)[I did not choose this word. So you cannot guess it from what I like.],
    says("adi", face: "thinking", side: "right", size: FACE)[Maybe. But I could try every word on the chart.],
    par[Wen and Adi do not agree yet. #told("three-ways", "In Step 4")],
    mebi-asks(ASK.hardest),
    foot: your-turn("rap-ways"))
  pagebreak()

  // ---- 7: spot the real die ----
  let spot(t) = site-card(m, "build-and-break", t, part: "Spot")
  ref-mark("rap-spot")
  step("build-and-break")
  page-title(above: [Part 1 of 4])[Spot the real die]
  spread(
    par[Now Wen rolls a real die twenty times. She writes down every roll and leaves none out, even when one looks odd.],
    par[She tosses a coin to choose which list is List A. Then she copies both lists onto one card in the same way. She does not say which is which.],
    context block(width: 100%, inset: (x: 3mm, y: 4mm), radius: R, fill: white, stroke: 1.3pt + edge, align(center, stack(spacing: 4mm,
      named-strip([List A], one.numbers), named-strip([List B], die.numbers)))),
    par[Adi looks at the card for a long time.],
    mebi-asks(size: 32mm, ASK.which),
    stop-here[Say which list you pick, and why. Then turn the page.])
  pagebreak()

  // ---- 8: what gave it away ----
  ref-mark("rap-spotted")
  page-title[What gave it away]
  spread(
    says("adi", size: FACE)[List B is the die. Look: 1 and 1. Then 2, 2 and 2. Then 6 and 6. List A never has the same number twice in a row.],
    context block(width: 100%, inset: (x: 3mm, y: 4mm), radius: R, fill: white, stroke: 1.3pt + edge, align(center, stack(spacing: 3mm,
      named-strip([List A], one.numbers, link: one.same), named-strip([List B], die.numbers, link: die.same),
      text(size: 0.62em, weight: 600, fill: ink)[A bar joins two numbers that are the same.]))),
    says("wen", face: "surprised", side: "right", size: FACE)[I never wrote a number twice in a row. It did not feel random!],
    par[Adi gave his reason before Wen told him the answer. A right pick alone could be luck, because a coin picks the right list half the time. A reason can be checked.],
    par[Wen guessed that nobody could tell. Her guess was wrong. Now she knows something that she did not know before.],
    foot: your-turn("rap-spot"))
  pagebreak()

  // ---- 9: three checks ----
  ref-mark("rap-checks")
  page-title[#spot("Three checks").title]
  spread(
    par[Three checks look for what gave Wen's list away. Two of them count. The third is a guesser, and the next page shows how it works.],
    checks-table((([Wen's numbers], one), ([The real die], die)), size: 1.18em, bars: 17mm, barw: 5.6mm),
    from-stage-1(),
    par(told("build-and-break", "A fair die gives the same number twice", part: "Spot")),
    par(text(size: 0.86em, fill: quiet, told("build-and-break", "Twenty numbers make a small test", part: "Spot"))),
    mebi-asks(ASK.even),
    foot: your-turn("rap-checks"))
  pagebreak()

  // ---- 10: how the guesser works ----
  ref-mark("rap-guesser")
  page-title[How the guesser works]
  let how = all-blocks(view(m, "build-and-break", part: "Spot")).find(b => b.t == "details" and plain(b.summary) == "How the guesser works")
  if how == none { panic(m.name + ": the site no longer says how the guesser works") }
  let rules = nth(how.b, "ul", 1).i.map(i => plain(i.x))
  if rules.len() != 3 { panic(m.name + ": the guesser no longer has three rules") }
  let w = F.walk.at(4)
  spread(
    par[The third check is a guesser. Before it looks at each number, it guesses it. #last-sentence(plain(nth(how.b, "p", 1).x))],
    context stack(spacing: 2.2mm, ..rules.enumerate().map(((i, r)) => block(width: 100%, inset: (x: 3.4mm, y: 2.4mm), radius: R, fill: if i == 0 { tint(cc(), 30) } else { white }, stroke: (if i == 0 { 1.6pt } else { 1.1pt }) + edge,
      text(size: 0.9em)[#text(weight: 700)[Rule #(i + 1).] #r]))),
    { par[Here is rule 1 on Wen's first numbers. When two numbers are used equally little, it takes the smaller one.]
      v(1mm)
      centre(guess-run(one.numbers, one.runs.least, n: 8)) },
    par[After #w.seen.map(str).join(", ", last: " and "), only #w.guess was missing. The guesser said #w.guess. Wen wrote #w.came.],
    par[On all twenty numbers, rule 1 was right #one.scores.least times out of #one.best.of for Wen. For the die it was right #times(die.scores.least).],
    mebi-asks(ASK.catch),
    foot: your-turn("rap-guesser"))
  pagebreak()

  // ---- 11: idea, chance ----
  ref-mark("rap-chance")
  let most = calc.max(..F.luck.doubles.map(d => d.lists))
  chance.stage-4(never: F.luck.noDoubles.in100, expect: F.luck.expectDoubles, asks: ASK.owe,
    dots: context {
      let colour = cc()
      let dot(fill) = box(width: 2.7mm, height: 2.7mm, radius: 50%, fill: fill, stroke: 0.7pt + edge)
      let tag(b) = box(inset: (x: 1.6mm, y: 1mm), radius: 1mm, fill: white, stroke: 0.8pt + edge, par(leading: 0.35em, text(size: 0.5em, weight: 700, b)))
      block(width: 100%, inset: (x: 4mm, y: 4mm), radius: R, fill: white, stroke: 1.1pt + edge, {
        align(center, text(size: 0.66em, weight: 700)[100 lists of twenty fair rolls. Each dot is one list.])
        v(2mm)
        grid(columns: (1fr,) * F.luck.doubles.len(), column-gutter: 1mm, row-gutter: 1.6mm, align: center + bottom,
          ..F.luck.doubles.map(d => stack(spacing: 1.2mm,
            if d.k == one.doubles { tag[Wen's \ first list] } else if d.k == die.doubles { tag[The \ real die] } else { [] },
            box(width: 2 * 2.7mm + 0.7mm, grid(columns: (2.7mm, 2.7mm), column-gutter: 0.7mm, row-gutter: 0.7mm,
              ..range(calc.rem(d.lists, 2)).map(_ => grid.cell(colspan: 2, align(center, dot(colour)))), ..range(d.lists - calc.rem(d.lists, 2)).map(_ => dot(colour)))))),
          ..F.luck.doubles.map(d => text(size: 0.6em, weight: 700, features: (), if d.k < 8 { d.label } else { [8+] })))
        v(1mm)
        align(center, text(size: 0.62em, weight: 600, fill: ink)[How many times a number came twice in a row])
      })
    })
  pagebreak()

  // ---- 12: try again, a different way ----
  ref-mark("rap-again")
  let again = spot("Try again, a different way")
  page-title(above: [A habit to keep])[#again.title]
  spread(
    par(say(m, nth(inside(again), "p", 1).x)),
    { centre(named-strip([Wen's second list], two.numbers, link: two.same))
      v(1.5mm)
      says("wen", size: FACE)[This time I let some numbers come twice in a row. And I let 4 come more often than 3.] },
    checks-table((([Wen's first list], one), ([Wen's second list], two), ([The real die], die)), first: 1fr, bars: 11mm),
    par[Adi has seen the die's rolls, so Wen rolls twenty new ones. Adi looks at her second list beside them. This time he cannot tell which is which.],
    mebi-asks(ASK.pass),
    foot: your-turn("rap-again"))
  pagebreak()

  // ---- 13: is a chatbot a good die? ----
  ref-mark("rap-chatbot")
  let bot = spot("Is a chatbot a good die?")
  page-title(above: [With your mentor])[#bot.title]
  spread(
    par[Do this one with your mentor. Ask a chatbot: #text(weight: 600, "“" + quoted(plain(nth(inside(bot), "p", 1).x)) + "”") Write its numbers in your Activities book, and run the same three checks on them.],
    par[Wen's class does this with their teacher. The teacher types the question, and types nothing about anyone in the class.],
    card(title: [Two more questions], {
      set list(spacing: 0.9em)
      list([How did the chatbot make its numbers? Can you find out for sure?], [Who else has seen them?])
    }),
    says("adi", face: "thinking", size: FACE)[If a chatbot chose my passphrase, the chatbot would know my passphrase.],
    mebi-asks(ASK.chatbot),
    foot: your-turn("rap-chatbot"))
  pagebreak()

  // ---- 14: the chart ----
  let roll-part(t) = site-card(m, "build-and-break", t, part: "Roll")
  let ex = F.chart.example
  ref-mark("rap-chart")
  page-title(above: [Part 2 of 4: #plain(nth(view(m, "build-and-break", part: "Roll"), "h", 1).x)])[#roll-part("The chart").title]
  spread(
    par(told("build-and-break", "The chart has 216 words", part: "Roll")),
    par[Wen rolls #ex.rolls.map(str).join(", ", last: " and "). The first roll picks the block. The second roll picks the row, and the third roll picks the column.],
    centre(roll-word(ex.rolls, ex.word, size: 13mm, labels: true)),
    block-table(ex.rolls.at(0), row: ex.rolls.at(1), col: ex.rolls.at(2), size: 0.9em),
    par[Block #ex.rolls.at(0), row #ex.rolls.at(1), column #ex.rolls.at(2): the word is #text(weight: 700, ex.word). The whole chart is in your Activities book, on #page-of("activities", "rap-chart").])
  pagebreak()

  // ---- 15: a practice passphrase ----
  ref-mark("rap-practice")
  let practice = roll-part("Roll a practice passphrase")
  let pr = F.chart.practice
  page-title[A practice passphrase]
  spread(
    par[#first-sentence(plain(nth(inside(practice), "p", 1).x)) Twelve rolls make four words.],
    centre(grid(columns: (auto, auto), column-gutter: 12mm, row-gutter: 3.2mm, ..range(4).map(i => roll-word(pr.rolls.slice(i * 3, i * 3 + 3), pr.words.at(i), size: 11.5mm)))),
    centre(phrase(pr.words)),
    context block(width: 100%, inset: (x: 4mm, y: 3mm), radius: R, fill: retry-bg, stroke: (paint: retry-ink, thickness: 1.2pt, dash: (4pt, 3pt)),
      text(size: 0.9em, weight: 600, fill: retry-ink, but-last-sentence(plain(all-blocks(inside(practice)).find(b => b.t == "p" and b.at("k", default: "").contains("warn")).x)))),
    par[Wen makes a picture in her head: a wave carries a basket of mango rice.],
    mebi-asks(ASK.remember),
    foot: your-turn("rap-practice"))
  pagebreak()

  // ---- 16: where should the numbers come from? A head, and a program ----
  ref-mark("rap-sources")
  let src = roll-part("Where should the numbers come from?")
  let P = F.program
  page-title[#src.title]
  spread(
    par(text(weight: 600, say(m, nth(inside(src), "p", 1).x))),
    card(title: [From your head], par[Wen tested this in Part 1. Her first list gave itself away.]),
    card(title: [From a program], {
      par[On the site, a small program makes each roll from the one before. #last-sentence(plain(nth(inside(src), "p", 3).x)) Wen types #P.start, a lucky number in her family.]
      centre(grid(columns: (auto, auto), column-gutter: 8mm, row-gutter: 2.4mm, ..range(4).map(i => roll-word(P.twelve.slice(i * 3, i * 3 + 3), P.words.at(i), size: 8mm))))
      par(say(m, nth(inside(src), "p", 4).x))
    }),
    says("adi", face: "happy", size: FACE)[Then I do not try words at all. I try starting numbers: 8, then #P.start, then 888.],
    par[A passphrase of four words sounds strong. But Adi finds this one on his second try.])
  pagebreak()

  // ---- 17: from nature ----
  ref-mark("rap-nature")
  let trust = site-find(m, "build-and-break", "radios", "For a real passphrase", part: "Roll")
  page-title(above: [Where should the numbers come from?])[From nature]
  spread(
    par(say(m, nth(inside(src), "p", 5).x)),
    centre(stack(dir: ltr, spacing: 5mm, ..(2, 5, 3, 6, 1).map(n => die-face(n, size: 15mm)))),
    par[#first-sentence(plain(all-blocks(inside(src)).find(b => b.t == "p" and b.at("k", default: "") == "hint").x)) On the site, the button “Roll a word for me” uses those.],
    { par(text(weight: 600, plain(trust.legend)))
      v(0.5mm)
      choices(trust.options.map(o => text(size: 0.9em, plain(o)))) },
    says("wen", size: FACE)[#plain(trust.options.last()). Nobody can know a roll before it lands.],
    mebi-asks(ASK.trust),
    foot: your-turn("rap-sources"))
  pagebreak()

  // ---- 18: idea, evidence ----
  ref-mark("rap-evidence")
  evidence.stage-4(asks: ASK.made,
    checks: checks-table((([The real die], die), ([Wen's second list], two), ([The program, started at #P.start], P.checks)), first: 1fr, bars: 11mm),
    made: (
      ([The real die], [It tumbled and bounced.], [Nobody can predict it.]),
      ([Wen's second list], [Wen chose each number, to fit the checks.], [Wen can. So can someone who knows how she thinks.]),
      ([The program], [It worked each roll out from the one before.], [Anyone who types #P.start can.])))
  pagebreak()

  // ---- 19: idea, adversaries ----
  ref-mark("rap-attacker")
  adversaries.stage-4(asks: ASK.left,
    habits: (
      ([They know your way.], [Suppose that the attacker has the same chart as you. It is in a book, after all.]),
      ([They try the likely ones first.], [A favourite fruit. A lucky number. A well-known swap such as \@ for a.]),
      ([They do not get tired.], [A program can make try after try, day and night.])),
    so: par[So a secret is safe only when there are a great many of them, each as likely as the others. Then even a tireless attacker runs out of time.])
  pagebreak()

  // ---- 20: count, one word first ----
  // This page and the next face each other. The question stops on the right-hand one, so that its answer is over the leaf.
  ref-mark("rap-count")
  left-mark("How many would an attacker have to try?")
  let count-part = view(m, "build-and-break", part: "Count")
  page-title(above: [Part 3 of 4])[#nth(count-part, "h", 1).x.first().s]
  spread(
    par(say(m, nth(count-part, "p", 1).x)),
    par[Start with one word. The chart has #F.chart.size words, so the attacker has only #F.counts.small.at(0).count to try.],
    centre(row-216()),
    par[At 1 try a second, a person gets through them all in #F.counts.small.at(0).person.],
    says("wen", face: "thinking", size: FACE)[So two words would take twice as long?],
    mebi-asks(ASK.twice))
  pagebreak()

  // ---- 21: count, two words: the question ----
  ref-mark("rap-count-two")
  page-title[Now take two words]
  spread(
    par[Every first word can go with every second word.],
    centre(square-216()),
    mebi-asks(size: 32mm, ASK.two),
    stop-here[Work it out in your Activities book, on #page-of("activities", "rap-count"). Then turn the page.])
  pagebreak()

  // ---- 21: each word multiplies ----
  ref-mark("rap-counts")
  let S = F.counts.small
  page-title[Each word multiplies]
  spread(
    par[#F.chart.size × #F.chart.size = #S.at(1).count. Each extra word multiplies the count by #F.chart.size.],
    l-table(([Words], [Different passphrases], [Time for a person to try them all, at 1 try a second]),
      S.map(r => (num(r.words), [#r.say#if r.say != r.count [ #linebreak() #text(size: 0.8em, fill: quiet, features: (), r.count)]], r.person)), (auto, 1fr, 1fr)),
    par(told("build-and-break", "On average, the attacker finds", part: "Count")),
    card(title: [Look closer], par[#F.chart.size = 6 × 6 × 6. A word from this chart takes three rolls, and every roll multiplies the count by 6.]))
  pagebreak()

  // ---- 22: a very fast attacker ----
  ref-mark("rap-fast")
  let B = F.counts.big
  let lists = site-find(m, "build-and-break", "pick", "The list of words", part: "Count")
  let advice = site-find(m, "build-and-break", "field", "Your person wants one passphrase", part: "Count")
  page-title[A very fast attacker]
  spread(
    par[A person is slow. A program is not. #first-sentence(plain(site-line(m, "build-and-break", "Nobody knows how fast a real attacker is", part: "Count").x)) So suppose a very fast one: #F.counts.fastSays tries every second.],
    par[There are two lists of words to choose from. #lists.options.at(0). #lists.options.at(1).],
    l-table(([Words], [#lists.options.at(0).split(":").first()], [#lists.options.at(1).split(":").first()]),
      range(3, 6).map(i => (num(i + 1), S.at(i).fast, B.at(i).fast)), (auto, 1fr, 1fr)),
    says("wen", face: "surprised", size: FACE)[So the small chart is only for learning!],
    par[Now Wen writes her advice for Ah Ma. #plain(advice.label)],
    foot: your-turn("rap-count"))
  pagebreak()

  // ---- 23: now be the attacker ----
  let break-part = view(m, "build-and-break", part: "Break")
  let A = F.attack
  ref-mark("rap-break")
  page-title(above: [Part 4 of 4])[#nth(break-part, "h", 1).x.first().s]
  spread(
    par[#say(m, nth(break-part, "p", 1).x) Adi plays the attacker. He tries every word in the order of the chart.],
    grid(columns: (1fr, 1fr), column-gutter: 5mm,
      tries((..A.head.slice(0, 4).enumerate().map(((i, w)) => (i + 1, w, false)), (none, none, false), (A.kite.n, A.kite.phrase, true))),
      { par[A secret of one word falls in minutes.]
        par[With two words, #text(weight: 700, A.kiteMango.phrase) is try #A.kiteMango.at. At one try a second, that takes #A.kiteMango.person.] }),
    par[On the site, the page plays this attacker for you. On paper, a classmate reads a block of the chart from the top, and you count the tries.],
    mebi-asks(ASK.order),
    foot: your-turn("rap-break"))
  pagebreak()

  // ---- 24: choose a word, or roll a word? ----
  ref-mark("rap-game")
  let game = site-card(m, "build-and-break", "Choose a word, or roll a word?", part: "Break")
  let G = F.game
  page-title[#game.title]
  spread(
    par[#say(m, nth(inside(game), "p", 1).x) One player hides a word, and the other gets #G.guesses guesses.],
    grid(columns: (1fr, 1fr), column-gutter: 5mm,
      card(title: [A chosen word], {
        par[Wen chooses #text(weight: 700, G.chosen.word) and hides it.]
        par[Adi guesses #G.chosen.guesses.join(", then "). Found, on guess #G.chosen.guesses.len().]
      }),
      card(title: [A rolled word], {
        par[Wen rolls #G.rolled.rolls.map(str).join(" and "): #text(weight: 700, G.rolled.word).]
        par[Adi guesses #G.rolled.guesses.join(", "). Not found.]
      })),
    says("adi", face: "happy", size: FACE)[You always pick food! But the die does not care about food.],
    par[After #G.story.chosen.games games of each kind, Adi has found #G.story.chosen.found chosen words and #G.story.rolled.found rolled word. That is only #(G.story.chosen.games + G.story.rolled.games) games, so the class adds up everyone's results.],
    mebi-asks(ASK.class),
    foot: your-turn("rap-game"))
  pagebreak()

  // ---- 25: look for weak spots ----
  ref-mark("rap-weak")
  let weak = site-card(m, "build-and-break", "Look for weak spots", part: "Break")
  let H = F.weak.half
  page-title[#weak.title]
  spread(
    par(but-last-sentence(plain(nth(inside(weak), "p", 1).x))),
    says("wen", size: FACE)[I roll three times for each word. If I get a word that I do not like, such as snail, I roll again.],
    says("adi", face: "thinking", side: "right", size: FACE)[Then I can skip every word that you would not like.],
    card(title: [What it costs], par[Suppose that Wen keeps only half of the words: #H.words. Two of those give #H.words × #H.words = #H.two passphrases, and not #H.fullTwo. That is #H.times times fewer for Adi to try.]),
    par[Adi says it kindly, and Wen thanks him. Then she looks for a weak spot in his way.],
    mebi-asks(ASK.told),
    foot: your-turn("rap-weak"))
  pagebreak()

  // ---- 26: the twist. This page keeps the secret, and the teaching guide holds it. ----
  ref-mark("rap-twist")
  step("twist")
  spread(
    twist(title: step-of(m, "twist").name, {
      par(text(size: 1.2em, weight: 600, say(m, nth(view(m, "twist"), "p", 1).x)))
      v(2mm)
      par[Before your mentor tells you, look at what you have so far.]
      v(1mm)
      { set list(spacing: 1em)
        list([Your advice for your person: which list, and how many words.], [The weak spot that your classmate found.], [What you counted, and what you tested.]) }
      v(2mm)
      par[A good plan can change. The question is what to keep, and what to give up.]
    }),
    stop-here[Stop here. Turn the page after you have written your new advice in your Activities book.],
    foot: your-turn("rap-twist"))
  pagebreak()

  // ---- 27: what changed for Wen ----
  ref-mark("rap-wen-twist")
  let T = F.twist.long
  let fields = all-blocks(view(m, "twist")).filter(b => b.t == "field").map(b => plain(b.label))
  if fields.len() != 4 { panic(m.name + ": the twist no longer asks four things") }
  page-title(above: [Your twist may be a different one])[What changed for Wen]
  spread(
    ah-ma(size: FACE, face: "puzzled")[Six words? Too long! I have customers waiting.],
    l-table(([], [Wen's answer]), (
      (text(weight: 700, fields.at(0)), [Ah Ma says that six words are too many to type at the stall.]),
      (text(weight: 700, fields.at(1)), [Dice choose the words. Six words from the big list stay for the one passphrase that guards her other passwords.]),
      (text(weight: 700, fields.at(2)), [#cap(num-word(T.words)) words are enough for a login that locks after #T.tries wrong tries.]),
      (text(weight: 700, fields.at(3)), [The lock gives an attacker only #T.tries tries. #cap(num-word(T.words)) words from the big list give #T.count passphrases.]),
    ), (auto, 1fr), size: 0.9em, at: left + top),
    par[Wen kept the dice, and matched each answer to its risk. The three words lean on the lock. Where Wen is not sure that a login locks, she keeps six.],
    card(title: [Two more changes to think about], {
      set list(spacing: 0.9em)
      list([Your person reads another language more easily than English.], [A site demands a capital letter and a number, or allows only #F.twist.fit16.limit characters.])
    }),
    mebi-asks(ASK.keep))
  pagebreak()

  // ---- 28: help your person ----
  ref-mark("rap-explain")
  step("explain")
  let help = site-card(m, "explain", "Help your person")
  page-title[#help.title]
  spread(
    par[#say(m, nth(view(m, "explain"), "p", 1).x) #say(m, nth(inside(help), "p", 1).x)],
    scene("help", height: 66mm),
    par[#first-sentence(plain(nth(inside(help), "p", 2).x)) #say(m, nth(inside(help), "p", 3).x)],
    ah-ma(size: FACE, face: "puzzled")[Aiyah, the words are so small. My old way is easier.],
    par[Wen cannot read the words for her. So she tries another way to help: she makes the list bigger on the screen. Then she turns her back again.],
    par[Ah Ma decides where to use her passphrase and how to keep it safe. That choice is hers. If she had said no, Wen's work would still count.],
    foot: your-turn("rap-explain"))
  pagebreak()

  // ---- 29: say what you tested, and what broke ----
  ref-mark("rap-say")
  let tested = site-card(m, "explain", "Say what you tested")
  page-title[Say what you tested, and what broke]
  spread(
    par[#first-sentence(plain(nth(inside(tested), "p", 1).x)) #site-find(m, "explain", "field", "What broke").hint],
    grid(columns: (auto, 1fr), column-gutter: 2mm, align: horizon, lead("wen", face: "happy", size: FACE + 5mm),
      stack(spacing: 3.2mm, speech(from: "left", SAID.idea), speech(from: "left", SAID.broke), speech(from: "left", SAID.also))),
    explain(title: [#site-card(m, "explain", "Pass it on").title], par[Wen's tip for the next helper: #SAID.tip]),
    mebi-asks(mark: "pass", ASK.aim),
    foot: your-turn("rap-say"))
  pagebreak()

  // ---- 30: new neighbours, an old game. These three pages are for the open sessions. ----
  let Y = F.yut
  step-mark("three-ways", none, "Another way to roll")
  ref-mark("rap-yut")
  page-title(above: [New neighbours, an old game])[Yut at the New Year]
  spread(
    par[The Kim family moved into the block from Korea. At Seollal, the Korean New Year, they ask their neighbours in. It comes with the same new moon as Chinese New Year, so Wen's family brings mandarin oranges. Adi's family brings kuih.],
    scene("yut", height: 66mm),
    par[Jiwoo Kim shows them yut. You throw four sticks. Each stick lands with its flat side up or its round side up.],
    l-table(([Flat sides up], [The throw is called], [Move]),
      Y.results.map(r => (grid(columns: (auto, auto), column-gutter: 3mm, align: horizon, sticks(r.flat, w: 3mm, h: 11mm), if r.flat == 0 [none] else { num(r.flat) }), text(weight: 700, r.name), [#r.move #if r.move == 1 [space] else [spaces]])), (1fr, 1fr, auto), size: 0.86em),
    par(text(size: 0.8em, fill: ink)[In the drawing, a plain stick shows its flat side, and a line marks the round side.]))
  pagebreak()

  // ---- 31: could the sticks choose the words? ----
  ref-mark("rap-yut-test")
  let tally = Y.story.tally
  page-title[Could the sticks choose the words?]
  spread(
    other-says([Jiwoo], key: "jiwoo", size: FACE)[We have no dice here, only sticks. Could yut sticks choose your words?],
    says("wen", face: "thinking", side: "right", size: FACE)[Maybe. We test it first. May we count your throws?],
    par[The Kims say yes. The children tally #Y.story.throws throws.],
    centre(block(inset: 4mm, radius: R, fill: white, stroke: 1.1pt + edge, h-bars(Y.results.map(r => (r.name, tally.at(r.name))), width: 70mm))),
    par[A die gives each of its six numbers about equally often. The sticks do not treat their five throws that way: #Y.results.at(1).name came #tally.at(Y.results.at(1).name) times, and #Y.results.at(4).name came #times(tally.at(Y.results.at(4).name)).],
    foot: your-turn("rap-yut"))
  pagebreak()

  // ---- 32: fair for a game, not for a secret ----
  ref-mark("rap-yut-fair")
  page-title[Fair for a game, not for a secret]
  spread(
    par[The sticks are fair for the game, because every player throws the same four sticks.],
    par[A secret needs more. Suppose that a chart had one column for each throw. The words under #Y.results.at(1).name would come up far more often than the words under #Y.results.at(4).name.],
    says("adi", face: "happy", size: FACE)[Then I would try the #Y.results.at(1).name words first.],
    says("wen", side: "right", size: FACE)[So the die keeps its job. Unless we find a fair way to use the sticks.],
    par[Jiwoo's grandmother shows them how to throw the sticks so that they spin. Then Wen and Adi show the Kims how to roll a practice passphrase.],
    mebi-asks(ASK.fair))
  pagebreak()

  // ---- 33: what I keep ----
  ref-mark("rap-keep")
  step-mark("explain", none, "What I keep")
  page-title[What I keep]
  let can = plain(nth(inside(site-card(m, "mentor", "What to look for")), "p", 1).x).match(regex("by the end of Stage \\d+: ([^.]+)\\."))
  if can == none { panic(m.name + ": the site no longer says what this mission gives evidence for") }
  spread(
    keep(title: "From this mission", {
      set list(spacing: 0.95em)
      list(
        [People are poor at being random. I tested it on myself.],
        [A check can catch a fake. It cannot prove that a list is random.],
        [An attacker knows my way, and tries the likely ones first.],
        [Each extra word multiplies the count by #F.chart.size.],
        [I never ask for a password, and I never look at one.],
        [When my first try breaks, I try again, a different way.])
    }),
    trusted[I can #can.captures.first().],
    centre(mebi("found", circle: m.circle, size: 40mm)))
}

// =====================================================================================================================
// The activities book: the learner writes in it. It follows the site's page step by step, on paper.
// No page of it names a twist, so a learner who reads ahead learns nothing about Step 5.
// =====================================================================================================================
#let LH = 10.5mm
#let lines(n) = wlines(n, height: LH)
#let wl(label) = wline(label: label, height: LH)
#let hint(body) = text(size: 0.86em, fill: quiet, body)
// Twenty numbered boxes in two rows of ten, to write rolls in.
#let twenty() = centre(box(width: 150mm, slots(20, size: 13.4mm)))
// The six numbers of a die above six boxes to write in.
#let six-heads(size: 12mm) = grid(columns: (size,) * 6, column-gutter: 1.6mm, align: center, ..range(1, 7).map(v => text(size: 0.74em, weight: 700, fill: quiet, features: (), str(v))))
#let six-boxes(size: 12mm) = grid(columns: (size,) * 6, column-gutter: 1.6mm, ..range(6).map(_ => wbox(size: size)))
// Six wide boxes for tally marks, one for each number of a die.
#let tally-boxes(h: 14mm) = grid(columns: (1fr,) * 6, column-gutter: 1.8mm,
  ..range(1, 7).map(v => box(width: 100%, height: h, radius: 1.5mm, stroke: 1.1pt + edge, fill: white, place(top + left, dx: 1.3mm, dy: 1.1mm, num(v, size: 0.8em)))))
// The head of a column that the learner fills in.
#let col-head(b) = context block(width: 100%, inset: (x: 2mm, y: 2mm), radius: 1.4mm, fill: tint(cc(), 55), stroke: 0.9pt + edge, align(center, text(size: 0.82em, weight: 700, b)))
// The three checks on one list, to fill in. The learner has met each check on its own page by now.
#let checks-write() = block(width: 100%, inset: (x: 4mm, y: 3.4mm), radius: R, stroke: 1.1pt + edge, fill: white,
  grid(columns: (1fr, auto), column-gutter: 4mm, row-gutter: 3.4mm, align: (left + horizon, left + horizon),
    [#text(weight: 700)[Check 1.] The same number twice in a row], [#wbox(size: 12mm) #h(0.3em) times],
    [#text(weight: 700)[Check 2.] How often each number came], stack(spacing: 1mm, six-heads(size: 11mm), six-boxes(size: 11mm)),
    [#text(weight: 700)[Check 3.] The guesser's best score], [#wbox(size: 12mm) #h(0.3em) out of #L.first.best.of]))

#let activities() = {
  let spot(t) = site-card(m, "build-and-break", t, part: "Spot")
  let roll-part(t) = site-card(m, "build-and-break", t, part: "Roll")
  let break-part(t) = site-card(m, "build-and-break", t, part: "Break")
  let label(key, starts, part: none) = plain(site-find(m, key, "field", starts, part: part).label)
  // the site's sentences speak of tapping on a page; a book says write
  let on-paper(s) = s.replace("Tap each roll", "Write each roll").replace("Tap what it shows", "Write what it shows").replace("Tap twenty numbers", "Write twenty numbers")
  let how = all-blocks(view(m, "build-and-break", part: "Spot")).find(b => b.t == "details" and plain(b.summary) == "How the guesser works")
  let rules = nth(how.b, "ul", 1).i.map(i => plain(i.x))

  // ---- 1: meet ----
  let rule = nth(inside(site-card(m, "meet", "The one rule")), "p", 1)
  chapter-mark(m.title)
  step("meet")
  ref-mark("rap-meet")
  secret-mark(m.title, SECRET, "rap-meet", "rap-kept")
  mission-title-write(m)
  spread(
    read-first("rap"),
    card(title: [#site-card(m, "meet", "Ask three questions").title], {
      ask(label("meet", "My person"))
      lines(1)
      v(1mm)
      ask(label("meet", "1. "))
      lines(1)
      v(1mm)
      ask(label("meet", "2. "))
      hint(site-find(m, "meet", "field", "2. ").hint)
      lines(2)
      v(2mm)
      tick-line(plain(site-find(m, "meet", "tick", "3. ").x))
      par(hint[If they say no, thank them. Ask someone else, or tell your mentor. Someone can play your person, and that counts just the same.])
    }),
    card(title: [#site-card(m, "meet", "The one rule").title], {
      par[#first-sentence(plain(rule.x)) Never write a real one in this book. #last-sentence(plain(rule.x))]
      tick-line(plain(site-find(m, "meet", "tick", "I will keep").x))
    }))
  pagebreak()

  // ---- 2: think first ----
  step("think-first")
  ref-mark("rap-think")
  page-title[#step-of(m, "think-first").name]
  let numbers = site-card(m, "think-first", "Twenty numbers from your head")
  let guess = site-find(m, "think-first", "radios", "Later, a classmate")
  spread(
    read-first("rap-think"),
    par(text(weight: 600, told("think-first", "Do this step alone"))),
    think(title: numbers.title, {
      par(on-paper(plain(nth(inside(numbers), "p", 1).x)))
      v(1mm)
      twenty()
    }),
    { ask(plain(guess.legend)); par(hint[Ring one.]); choices(guess.options.map(o => plain(o))) })
  pagebreak()

  // ---- 3: three ways ----
  step("three-ways")
  ref-mark("rap-ways")
  page-title[#all-blocks(view(m, "three-ways")).find(b => b.t == "stephead").title]
  let ways = ("Think of one yourself", "Change a word with tricks", "Let dice choose the words").map(t => site-card(m, "three-ways", t))
  let hardest = site-find(m, "three-ways", "radios", "The way I think is hardest")
  spread(
    read-first("rap-ways"),
    par(told("three-ways", "Here are three ways")),
    ..ways.enumerate().map(((i, w)) => card(title: [#(i + 1). #w.title], {
      par(say(m, nth(inside(w), "p", 1).x))
      ask(plain(all-blocks(inside(w)).find(b => b.t == "field").label))
      lines(2)
    })),
    { ask[#plain(hardest.legend). Ring one.]; choices(hardest.options.map(o => text(size: 0.9em, plain(o))), gap: 2.4mm); v(1mm); wl[Why?] })
  pagebreak()

  // ---- 4: spot the real die ----
  step("build-and-break")
  ref-mark("rap-spot")
  page-title(above: [Part 1 of 4])[#plain(nth(view(m, "build-and-break", part: "Spot"), "h", 1).x)]
  let real = spot("Roll a real die twenty times")
  spread(
    read-first("rap-spot"),
    build(title: real.title, {
      par(on-paper(plain(nth(inside(real), "p", 1).x)))
      v(1mm)
      twenty()
    }),
    card(title: [#spot("Ask a classmate").title], {
      // On the site the page picks the order by chance. On paper a coin does.
      par[Toss a coin. Heads: your twenty numbers from #page-of("activities", "rap-think") are List A. Tails: your twenty rolls are List A. Copy both lists onto one piece of paper in the same way. Do not say which is which.]
      par[#first-sentence(plain(nth(inside(spot("Ask a classmate")), "p", 2).x)) Write their reason before you tell them the answer.]
      wl(reword(label("build-and-break", "Their reason", part: "Spot"), "before the page tells them", "before I tell them"))
      v(1mm)
      par[Now tell them. Did they pick the right one? Ring one.]
      choices(("Yes", "No"))
      v(1mm)
      ask(label("build-and-break", "What gave it away?", part: "Spot"))
      lines(2)
    }))
  pagebreak()

  // ---- 5: two checks that count ----
  ref-mark("rap-checks")
  page-title(above: [Checks 1 and 2])[Two checks that count]
  spread(
    read-first("rap-checks"),
    build(title: "Check 1: the same number twice in a row", {
      // The first question. It is asked here and not at the start of the mission: there it would point at neighbours
      // before the learner writes twenty numbers from their head, and those numbers must be made without that hint.
      grid(columns: (auto, 1fr), column-gutter: 5mm, align: (left + horizon, left + horizon),
        pairs-strip(F.small.numbers, F.small.same),
        par[Two numbers side by side are neighbours. These #num-word(F.small.n) have #F.small.pairs pairs of neighbours, and a bar marks each pair. The dark bar marks the pair that is the same.])
      v(1mm)
      [Twenty numbers have #h(0.3em) #wbox(size: 13mm) #h(0.3em) pairs of neighbours.]
      v(1.5mm)
      par[Go along each list. Each time a number is the same as the one before it, make a mark. Then write how many marks.]
      v(1mm)
      grid(columns: (1fr, 1fr), column-gutter: 6mm, [My numbers: #h(0.3em) #wbox(size: 13mm) #h(0.3em) times], [The real die: #h(0.3em) #wbox(size: 13mm) #h(0.3em) times])
    }),
    build(title: "Check 2: how often each number came", {
      par[Count the 1s in each list, then the 2s, and so on. The six counts of a list add up to #L.first.n.]
      v(1mm)
      grid(columns: (auto, auto), column-gutter: 4mm, row-gutter: 2mm, align: (left + horizon, left + horizon),
        [], six-heads(), text(weight: 600)[My numbers], six-boxes(), text(weight: 600)[The real die], six-boxes())
    }),
    par(first-sentence(plain(site-line(m, "build-and-break", "A fair die gives the same number twice", part: "Spot").x))),
    { ask[What do the two checks show about my numbers?]; lines(2) })
  pagebreak()

  // ---- 6: the guesser, rule 1 ----
  ref-mark("rap-guesser")
  page-title(above: [Check 3])[Be the guesser]
  let one-list(name) = block(width: 100%, breakable: false, inset: (x: 4mm, y: 3.4mm), radius: R, stroke: 1.1pt + edge, fill: white, {
    block(below: 0.7em, text(weight: 700, name))
    block(below: 0.5em, hint[The guesser's tally of the numbers so far])
    tally-boxes()
    v(2.4mm)
    grid(columns: (1fr, auto), column-gutter: 4mm, align: (left + horizon, right + horizon),
      box(width: 100%, height: 14mm, radius: 1.5mm, stroke: 1.1pt + edge, fill: white, place(top + left, dx: 1.6mm, dy: 1.2mm, hint[A mark for each right guess])),
      [#wbox(size: 13mm) #h(0.3em) out of #L.first.best.of])
  })
  spread(
    read-first("rap-guesser"),
    par[Work in pairs. One of you reads a list aloud, one number at a time. The other is the guesser, and uses rule 1.],
    context block(width: 100%, inset: (x: 3.6mm, y: 2.6mm), radius: R, fill: tint(cc(), 30), stroke: 1.3pt + edge, [#text(weight: 700)[Rule 1.] #rules.at(0) When two numbers are used equally little, take the smaller one.]),
    enum(
      [The reader says the first number. The guesser makes a tally mark for it.],
      [Before each number after that, the guesser says the number with the fewest tally marks.],
      [The reader says the number. Was the guess right? Then make a mark below. Tally the number, and go on.]),
    one-list[My numbers],
    one-list[The real die])
  pagebreak()

  // ---- 7: the guesser, rules 2 and 3, and the best score ----
  ref-mark("rap-rules")
  page-title(above: [Check 3])[Two more rules, and the best score]
  let out-of = [#wbox(size: 12.5mm) #h(0.25em) #text(size: 0.86em)[out of #L.first.best.of]]
  spread(
    card({
      par[#text(weight: 700)[Rule 2.] #rules.at(1) So it is right each time a number is the same as the one before it. That is your count from check 1, on #page-of("activities", "rap-checks").]
      v(1mm)
      par[#text(weight: 700)[Rule 3.] #rules.at(2) After a 6 it guesses 1. Go along each list, and count the times that a number is one more than the one before it.]
    }),
    grid(columns: (1.5fr, 1fr, 1fr), column-gutter: 4mm, row-gutter: 3.2mm, align: (left + horizon, center + horizon, center + horizon),
      [], col-head[My numbers], col-head[The real die],
      [#text(weight: 600)[Rule 1], from #page-of("activities", "rap-guesser")], out-of, out-of,
      [#text(weight: 600)[Rule 2]], out-of, out-of,
      [#text(weight: 600)[Rule 3]], out-of, out-of,
      grid.hline(stroke: 0.8pt + edge),
      [#text(weight: 700)[The best of the three]], out-of, out-of),
    par(last-sentence(plain(site-line(m, "build-and-break", "A fair die gives the same number twice", part: "Spot").x))),
    { ask[Which rule caught my numbers best? Why, do I think?]; lines(3) })
  pagebreak()

  // ---- 8: try again, a different way ----
  ref-mark("rap-again")
  let again = spot("Try again, a different way")
  page-title(above: [A habit to keep])[#again.title]
  spread(
    read-first("rap-again"),
    build(title: "Twenty new numbers", {
      par(say(m, nth(inside(again), "p", 1).x))
      v(1mm)
      twenty()
    }),
    checks-write(),
    { ask(label("build-and-break", "What I did differently", part: "Spot")); lines(2) },
    { ask[Can a classmate tell my new list from the die's?]
      par(hint[Ask a classmate who has not seen your rolls, or roll twenty new numbers first. Toss the coin again. Ring one.])
      choices(("Yes", "No")) })
  pagebreak()

  // ---- 9: is a chatbot a good die? ----
  ref-mark("rap-chatbot")
  let bot = spot("Is a chatbot a good die?")
  page-title(above: [With your mentor])[#bot.title]
  spread(
    read-first("rap-chatbot"),
    build(title: "The chatbot’s twenty numbers", {
      par[Do this one with your mentor. Ask a chatbot: #text(weight: 600, "“" + quoted(plain(nth(inside(bot), "p", 1).x)) + "”") Write its numbers here.]
      v(1mm)
      twenty()
    }),
    checks-write(),
    { ask(label("build-and-break", "What we found.", part: "Spot")); lines(3) })
  pagebreak()

  // ---- 10 and 11: the whole chart ----
  let chart-says = [#plain(nth(inside(roll-part("The chart")), "p", 1).x).split(". ").first(). #all-blocks(inside(roll-part("The chart"))).find(b => b.t == "p" and b.at("k", default: "") == "hint").x.first().s.split(". ").last()]
  ref-mark("rap-chart")
  page-title(above: [Part 2 of 4: #plain(nth(view(m, "build-and-break", part: "Roll"), "h", 1).x)])[The chart, blocks 1 to 3]
  spread(
    read-first("rap-chart"),
    par[#told("build-and-break", "The chart has 216 words", part: "Roll") #chart-says],
    ..range(1, 4).map(n => block-table(n, size: 0.95em)))
  pagebreak()
  ref-mark("rap-chart-2")
  page-title(above: [Part 2 of 4: #plain(nth(view(m, "build-and-break", part: "Roll"), "h", 1).x)])[The chart, blocks 4 to 6]
  spread(
    ..range(4, 7).map(n => block-table(n, size: 0.95em)),
    par(hint[Three rolls of a die choose one word: the block, then the row, then the column.]))
  pagebreak()

  // ---- 12: a practice passphrase ----
  ref-mark("rap-practice")
  let practice = roll-part("Roll a practice passphrase")
  page-title[#practice.title]
  let roll-row(n) = grid(columns: (auto, auto, auto, auto, auto, 1fr), column-gutter: 2.4mm, align: horizon,
    text(weight: 700)[Word #n], wbox(size: 13mm), wbox(size: 13mm), wbox(size: 13mm), arrow(length: 11mm), box(width: 100%, height: 13mm, stroke: (bottom: 0.9pt + rule-colour)))
  spread(
    read-first("rap-practice"),
    build(title: "Four words from twelve rolls", {
      par(on-paper(plain(nth(inside(practice), "p", 1).x)))
      v(1.6mm)
      stack(spacing: 3.4mm, ..range(1, 5).map(roll-row))
    }),
    context block(width: 100%, inset: (x: 4mm, y: 3mm), radius: R, fill: retry-bg, stroke: (paint: retry-ink, thickness: 1.2pt, dash: (4pt, 3pt)),
      text(weight: 600, fill: retry-ink, but-last-sentence(plain(all-blocks(inside(practice)).find(b => b.t == "p" and b.at("k", default: "").contains("warn")).x)))),
    { ask[A picture in my head, to remember my four words:]; wspace(40mm) },
    { ask[My mentor calls out three rolls. The word I find on the chart:]; lines(1) })
  pagebreak()

  // ---- 13: where should the numbers come from? ----
  ref-mark("rap-sources")
  let src = roll-part("Where should the numbers come from?")
  let trust = site-find(m, "build-and-break", "radios", "For a real passphrase", part: "Roll")
  let P = F.program
  page-title[#src.title]
  spread(
    read-first("rap-sources"),
    build(title: "A program as a die", {
      par[The site's program makes each roll from the one before. Here are its first #P.table.first().rolls.len() rolls for six starting numbers.]
      v(1mm)
      centre(grid(columns: (auto,) + (9.4mm,) * P.table.first().rolls.len(), column-gutter: 1.6mm, row-gutter: 1.6mm, align: center + horizon,
        ..P.table.map(r => (box(width: 46mm, align(right, text(size: 0.86em)[Starting number #text(weight: 700, features: (), str(r.start))])), ..r.rolls.map(v => cellbox(num(v, size: 5.4mm), 9.4mm)))).flatten()))
      v(1mm)
      ask[What do I notice?]
      lines(2)
    }),
    par[The same starting number always gives the same rolls. #last-sentence(plain(nth(inside(src), "p", 4).x))],
    { ask(plain(trust.legend)); par(hint[Ring one.]); choices(trust.options.map(o => plain(o))); v(1mm); wl[Why?]; lines(1) })
  pagebreak()

  // ---- 14: count ----
  ref-mark("rap-count")
  let count-part = view(m, "build-and-break", part: "Count")
  let two-words = site-find(m, "build-and-break", "field", "The chart has 216 words", part: "Count")
  page-title(above: [Part 3 of 4])[#plain(nth(count-part, "h", 1).x)]
  spread(
    read-first("rap-count"),
    think(title: site-card(m, "build-and-break", "Work it out first", part: "Count").title, {
      ask(plain(two-words.label))
      par(hint(two-words.hint))
      wspace(58mm, label: [My working])
      v(1mm)
      wl[#F.chart.size × #F.chart.size =]
    }),
    read-first("rap-counts"),
    card(title: [#site-card(m, "build-and-break", "Your advice", part: "Count").title], {
      ask(label("build-and-break", "Your person wants one passphrase", part: "Count"))
      lines(4)
    }))
  pagebreak()

  // ---- 15: now be the attacker ----
  ref-mark("rap-break")
  let G = F.game
  page-title(above: [Part 4 of 4])[#plain(nth(view(m, "build-and-break", part: "Break"), "h", 1).x)]
  let attack-row(n) = (text(weight: 700)[Game #n], [#wbox(size: 12.5mm) #h(0.15em) #wbox(size: 12.5mm)], box(width: 100%, height: 12.5mm, stroke: (bottom: 0.9pt + rule-colour)), [#wbox(size: 12.5mm)])
  spread(
    read-first("rap-break"),
    par(told("build-and-break", "Try to break your own idea", part: "Break")),
    build(title: "Try every word, in order", {
      par[Work in pairs, with block 1 of the chart. It has #G.words words.]
      enum(
        [Roll a die twice to pick a secret word: the row, then the column. Write it down and hide it.],
        [Your classmate is the attacker. They read block 1 aloud from the top, one word at a time.],
        [Count the tries, up to the one that says your word.])
      v(1mm)
      grid(columns: (auto, auto, 1fr, auto), column-gutter: 4mm, row-gutter: 3mm, align: (left + horizon, center + horizon, left + horizon, center + horizon),
        [], hint[My two rolls], hint[My secret word], hint[Tries],
        ..range(1, 5).map(attack-row).flatten())
    }),
    { ask[What do I notice about the numbers of tries?]; lines(2) })
  pagebreak()

  // ---- 16: choose a word, or roll a word? ----
  ref-mark("rap-game")
  let game = break-part("Choose a word, or roll a word?")
  let four = all-blocks(inside(game)).filter(b => b.t == "field").map(b => plain(b.label))
  if four.len() != 5 { panic(m.name + ": the game no longer asks for four numbers and one answer") }
  page-title[#game.title]
  spread(
    read-first("rap-game"),
    build(title: "How to play", {
      par(say(m, nth(inside(game), "p", 1).x))
      enum(..nth(inside(game), "ol", 1).i.map(i => say(m, i.x)))
    }),
    grid(columns: (1.9fr, 1fr, 1fr), column-gutter: 4mm, row-gutter: 3mm, align: (left + horizon, center + horizon, center + horizon),
      [], col-head[My games], col-head[My class],
      ..four.slice(0, 4).map(f => (f, wbox(size: 13mm), wbox(size: 13mm))).flatten()),
    { ask(four.at(4)); lines(3) })
  pagebreak()

  // ---- 17: look for weak spots ----
  ref-mark("rap-weak")
  let weak = break-part("Look for weak spots")
  page-title[#weak.title]
  let theirs = site-find(m, "build-and-break", "field", "What I told my classmate", part: "Break")
  spread(
    read-first("rap-weak"),
    card({
      par(say(m, nth(inside(weak), "p", 1).x))
      v(1mm)
      stack(spacing: 3mm, ..all-blocks(inside(weak)).filter(b => b.t == "tick").map(b => tick-line(plain(b.x))))
    }),
    { ask(label("build-and-break", "The weak spot my classmate found", part: "Break")); lines(3) },
    { ask(plain(theirs.label)); par(hint(theirs.hint)); lines(3) })
  pagebreak()

  // ---- 18: the twist ----
  step("twist")
  ref-mark("rap-twist")
  let changed = all-blocks(view(m, "twist")).filter(b => b.t == "field").map(b => plain(b.label))
  spread(
    twist(title: step-of(m, "twist").name, {
      par(text(size: 1.15em, weight: 600, say(m, nth(view(m, "twist"), "p", 1).x)))
      par[Before you write, read your advice on #page-of("activities", "rap-count") again.]
      v(2mm)
      for f in changed { ask(f); lines(if f == "Why" { 3 } else { 2 }); v(2mm) }
    }))
  pagebreak()

  // ---- 19: help your person ----
  step("explain")
  ref-mark("rap-explain")
  let help = site-card(m, "explain", "Help your person")
  page-title[#help.title]
  spread(
    read-first("rap-explain"),
    card({
      par[#told("explain", "Go back to the person") #say(m, nth(inside(help), "p", 1).x)]
      par[#first-sentence(plain(nth(inside(help), "p", 2).x)) Your mentor can show them where to find one.]
      par(text(weight: 600, say(m, nth(inside(help), "p", 3).x)))
      v(1mm)
      let ticks = all-blocks(inside(help)).filter(b => b.t == "tick")
      let next = site-find(m, "explain", "radios", "What happened next?")
      if ticks.len() != 2 or next.options.len() != 3 { panic(m.name + ": the ticks under Help your person have changed. Read this page again.") }
      stack(spacing: 2.6mm,
        tick-line(plain(ticks.at(0).x)),
        ask[What happened next? Tick one. Each of the three counts.],
        ..next.options.map(o => pad(left: 5mm, tick-line(plain(o)))),
        tick-line(plain(ticks.at(1).x).replace("None is on this page.", "None is in this book.")))
      v(1mm)
      par(hint(say(m, nth(inside(help), "p", 4).x)))
    }),
    ..all-blocks(inside(help)).filter(b => b.t == "field").map(b => { ask(plain(b.label)); lines(2) }))
  pagebreak()

  // ---- 20: say what you tested ----
  ref-mark("rap-say")
  let tested = site-card(m, "explain", "Say what you tested")
  let said = all-blocks(inside(tested)).filter(b => b.t == "field")
  page-title[#tested.title]
  spread(
    read-first("rap-say"),
    explain(title: tested.title, {
      par(say(m, nth(inside(tested), "p", 1).x))
      for f in said { ask(plain(f.label)); if "hint" in f { par(hint(f.hint)) }; lines(if "hint" in f { 2 } else { 1 }); v(1mm) }
    }),
    card(title: [#site-card(m, "explain", "Pass it on").title], { ask(label("explain", "One tip for the next person")); lines(2) }),
    card(title: [#site-card(m, "explain", "What next?").title], { ask(label("explain", "What I want to make better next")); lines(2) }))
  pagebreak()

  // ---- 21: another way to roll, a tally ----
  let Y = F.yut
  step-mark("three-ways", none, "Another way to roll")
  ref-mark("rap-yut")
  page-title(above: [Another way to roll])[Tally four sticks]
  spread(
    read-first("rap-yut"),
    par[Make four sticks. Use four ice-cream sticks, and draw a line along one side of each. The plain side stands for the flat side. Four coins will do too: count the heads as flat sides.],
    build(title: "My " + str(Y.story.throws) + " throws", {
      par[Throw all four together. Count the flat sides that are up, and make a tally mark in that row. Do it #Y.story.throws times.]
      v(1mm)
      grid(columns: (auto, auto, 1fr, auto), column-gutter: 4mm, row-gutter: 2.6mm, align: (left + horizon, center + horizon, left + horizon, center + horizon),
        hint[Throw], hint[Flat sides up], hint[My tally], hint[How many],
        ..Y.results.map(r => (text(weight: 700, r.name), if r.flat == 0 [none] else { num(r.flat) }, box(width: 100%, height: 13mm, radius: 1.5mm, stroke: 1.1pt + edge, fill: white), wbox(size: 13mm))).flatten())
    }),
    { ask[What do I notice?]; lines(2) })
  pagebreak()

  // ---- 22: another way to roll, the 16 ways ----
  ref-mark("rap-yut-ways")
  page-title(above: [Another way to roll])[The #Y.ways ways that four sticks can land]
  let ways16 = range(Y.ways).map(i => range(4).map(b => calc.rem(calc.quo(i, calc.pow(2, 3 - b)), 2)))
  spread(
    par[Suppose that each stick is as likely to land on one side as on the other. Each stick can land in 2 ways, so four sticks can land in 2 × 2 × 2 × 2 = #Y.ways ways. Here they all are. A plain stick shows its flat side.],
    { ask[Under each one, write how many flat sides are up.]
      v(1mm)
      grid(columns: (1fr,) * 8, row-gutter: 5mm, ..ways16.map(w => align(center, stack(spacing: 2mm, box(stack(dir: ltr, spacing: 1.2mm, ..w.map(f => stick(f == 1, w: 2.7mm, h: 15mm)))), wbox(size: 10.5mm))))) },
    { ask[How many of the #Y.ways ways give each throw?]
      v(1mm)
      grid(columns: (1fr,) * 5, ..Y.results.map(r => align(center, [#text(weight: 700, r.name) #h(0.3em) #wbox(size: 12.5mm)]))) },
    { ask[A fair die gives each of its six numbers equally often. Do four sticks give their five throws equally often? Ring one.]; choices(("Yes", "No")); v(1mm); wl[How I know:]; lines(1) })
  pagebreak()

  // ---- 23: what we kept ----
  step-mark("explain", none, "What we kept")
  ref-mark("rap-kept")
  // The lines below are the site's nine, said as the learner would say them. If the site's list changes, the build stops here
  // so that these lines are read again.
  let on-site = all-blocks(view(m, "evidence")).find(b => b.t == "marks").items
  let read-on = ("My numbers against a real die, tested by a classmate", "A second try, done a different way", "Two words, counted by me", "The attacker, run at least once", "The choose or roll game",
    "My person, shown how, without my seeing a real passphrase", "What broke, said plainly", "My first try, made before any help", "The spoken explanation")
  if on-site != read-on { panic(m.name + ": the site's list of evidence has changed. Read the page What we kept again.") }
  page-title[What we kept]
  let kept = (
    ([My first try, made before any help], "rap-think"), ([My numbers against a real die, tested by a classmate], "rap-spot"), ([A second try, done a different way], "rap-again"),
    ([Two words, counted by me], "rap-count"), ([The attacker, played at least once], "rap-break"), ([The choose or roll game], "rap-game"),
    ([My person, shown how, without my seeing a real passphrase], "rap-explain"), ([What broke, said plainly], "rap-say"), ([What I tested, said aloud], "rap-say"))
  spread(
    kept-keys(),
    keep(title: "My evidence", stack(spacing: 3mm, ..kept.map(((words, key)) => grid(columns: (auto, 1fr, auto), column-gutter: 0.6em, align: (left + horizon, left + horizon, right + horizon),
      box(width: 1.3em, height: 1.3em, radius: 0.22em, stroke: 1.1pt + edge, fill: white), words, text(size: 0.8em, weight: 600, fill: quiet, page-of("activities", key)))))),
    { ask[My mentor's sentence about what they saw:]; lines(2) },
    { ask(label("evidence", "My sentence back")); lines(2) })
}

// =====================================================================================================================
// The teaching guide: for the mentor. Most of it is the site's own mentor text, shown step by step with the pages of the
// two learner's books beside it. The parts that only the guide has are marked "only in the guide" below.
// =====================================================================================================================
// Lines of the site that speak of the page itself, or that it shows before anything is typed, which a book cannot say.
// Each must still be on the site, or the build stops.
#let ON-SCREEN = (
  start: ("Never type a real password or passphrase on this page.",),
  spot: ("You need twenty numbers from Step 2, and twenty rolls of the real die.", "Needs twenty numbers. It has 0.", "My numbers", "The real die"),
  roll: ("Nothing rolled yet.",),
  game: ("Fill in the four numbers.",),
)
// The site's blocks without those that a book lays out itself, here the tables of the chart and of the counts.
#let prune(blocks, drop) = blocks.filter(b => not drop(b)).map(b => if "b" in b { let c = b; c.insert("b", prune(b.b, drop)); c } else { b })
// A card of the site that is a tool shows as a note with a square code. What it asks the learner follows it.
#let unpack(blocks) = blocks.map(b => if b.t == "card" and b.at("k", default: "") == "tool" { (b, ..inside(b).filter(x => x.t in ("field", "tick", "radios"))) } else { (b,) }).flatten()
// The counts for one to six words, for both lists of words. Each time is the time to try every passphrase.
#let counts-table() = {
  set par(justify: false)
  let hd(b) = text(weight: 600, b)
  table(columns: (auto, 1.15fr, 1fr, 1fr, 1.25fr, 1fr), stroke: none, inset: (x: 2.2mm, y: 1.6mm), align: left + top,
    fill: (x, y) => if y < 2 { soft } else { none },
    table.hline(stroke: 0.9pt + edge),
    table.vline(x: 4, start: 0, stroke: 0.5pt + hair),
    table.cell(rowspan: 2, hd[Words]), table.cell(colspan: 3, hd[The small chart: #group(F.chart.size) words]), table.cell(colspan: 2, hd[A big list: #group(F.chart.big) words]),
    hd[Passphrases], hd[A person, at 1 try every second], hd[A very fast attacker, at #F.counts.fastSays tries every second], hd[Passphrases], hd[A very fast attacker],
    table.hline(stroke: 0.9pt + edge),
    ..range(6).map(i => { let (a, b) = (F.counts.small.at(i), F.counts.big.at(i))
      ([#a.words], [#a.count], [#a.person], [#a.fast], [#if b.digits > 15 { b.say } else { b.count }], [#b.fast], table.hline(stroke: 0.5pt + hair)) }).flatten(),
    table.hline(stroke: 0.9pt + edge))
}

// ---------- for the entry page (books/start-here.typ) ----------
// What a mentor gathers, as the guide lists it. A line marked book names a book. The entry page leaves those lines out,
// because it lists the books by their files.
#let NEEDS = {
  let big-list = all-blocks(view(m, "explain")).filter(b => b.t == "p").map(b => b.x).flatten().find(r => "a" in r)
  if big-list == none { panic(m.name + ": the site no longer links to a big list of words") }
  ((x: [One die for each pair of learners.], book: false),
    (x: [The learner's two books: the Textbook to read, and the Activities book to write in.], book: true),
    (x: [For the chatbot test, one device that you operate.], book: false),
    (x: [For Step 6, a big list of words for five dice, on paper or on a screen. The Electronic Frontier Foundation publishes one at #link(big-list.a)[#big-list.a.replace("https://www.", "")].], book: false),
    (x: [For the open hours, four flat sticks or four coins for each pair.], book: false))
}
// Where this mission is in each book that a learner holds (see span-of in books/typeset/parts.typ).
#let SPANS = ((book: "textbook", first: "rap", last: "rap-keep"), (book: "activities", first: "rap-meet", last: "rap-kept"))

#let guide() = {
  need(m, "start", ON-SCREEN.start)
  need(m, "build-and-break", ON-SCREEN.spot, part: "Spot")
  need(m, "build-and-break", ON-SCREEN.roll, part: "Roll")
  need(m, "build-and-break", ON-SCREEN.game, part: "Break")
  let mc(title) = site-card(m, "mentor", title)
  // The cyber news pathway numbers its outcomes by grade. These books say Stage, so the guide names the outcome without its number.
  let cyber = nth(inside(mc("Lessons to draw on")), "ul", 1).i.map(i => plain(i.x)).find(x => x.starts-with("Cyber news pathway"))
  if cyber == none { panic(m.name + ": the site no longer names the cyber news pathway under Lessons to draw on") }
  let SKIP = ON-SCREEN.values().flatten() + (cyber,)
  let at-end = nth(inside(site-card(m, "start", "What you will have at the end")), "ul", 1).i.map(i => plain(i.x))
  let S = F.counts.small
  let Y = F.yut
  chapter-mark(m.title)
  ref-mark("rap")
  // ---- the mission at a glance ----
  mentor-band(m.lede)
  grid(columns: (1fr, 1fr), column-gutter: 6mm,
    { block(above: 1.2em, below: 0.5em, titled(2, [What the learner will have at the end], h-display(1.1em)[What the learner will have at the end]))
      list(..at-end.map(x => x.replace("your own numbers", "their own numbers").replace("in your family", "in their family").replace("You never saw a real one.", "The learner never saw a real one.")))
      par[All of it is in the learner's Activities book.] },
    { block(above: 1.2em, below: 0.5em, titled(2, [You need], h-display(1.1em)[You need]))
      list(..NEEDS.map(n => n.x)) })
  g-head(mc("What this mission is for").title)
  site-table(m, nth(inside(mc("What this mission is for")), "table", 1), widths: (auto, 1fr))

  // ---- what the learner makes, as it looks when it is done. Only in the guide. ----
  block(above: 1.6em, breakable: false, {
    block(below: 0.5em, titled(3, [What a finished test looks like], h-display(1.1em)[What a finished test looks like]))
    par[These are Wen's two lists and her real die, from #pages-of("textbook", "rap-checks", last: "rap-again") of the Textbook. A learner's own lists will have other numbers.]
    v(1mm)
    block(width: 100%, inset: (x: 4mm, y: 2mm), radius: R, stroke: 0.9pt + hair, fill: white,
      checks-table((([Wen's first list], L.first), ([Wen's second list], L.second), ([The real die], L.die)), first: 1.1fr, bars: 10mm, barw: 4.6mm, size: 1.05em))
  })

  // ---- the plan ----
  step-mark(none, none, "The plan")
  g-head[#g-mark(m, "plan")#mc("A plan for the hours").title]
  let plan = nth(inside(mc("A plan for the hours")), "table", 1)
  // The pages of the two learner's books for each row of the site's plan, in the same order. Only in the guide.
  let where = (("rap", "rap-meet"), ("rap-ways", "rap-ways"), ("rap-again", "rap-again"), ("rap-sources", "rap-sources"), ("rap-count", "rap-count"), ("rap-break", "rap-break"),
    ("rap-twist", "rap-twist"), ("rap-explain", "rap-explain"), ("rap-yut", "rap-yut"))
  if plan.rows.len() != where.len() + 1 { panic(m.name + ": the site's plan has a different number of sessions now. Match the pages in book.typ to it.") }
  block(breakable: false, {
    set text(size: 0.96em)
    table(columns: (auto, auto, auto, 1fr, auto, auto), stroke: none, inset: (x: 2.2mm, y: 1.6mm), align: (x, y) => if x >= 4 or x == 2 { center + top } else { left + top },
      fill: (x, y) => if y == 0 { soft } else { none },
      table.hline(stroke: 0.9pt + edge),
      ..plan.rows.first().map(c => text(weight: 600, say(m, c.x))), text(weight: 600)[Textbook], text(weight: 600)[Activities],
      table.hline(stroke: 0.9pt + edge),
      ..plan.rows.slice(1).zip(where).map(((row, w)) => (..row.map(c => say(m, c.x)), [p. #page-no("textbook", w.at(0))], [p. #page-no("activities", w.at(1))], table.hline(stroke: 0.5pt + hair))).flatten(),
      table.hline(stroke: 0.9pt + edge))
  })
  par[Each page number is where that session starts. After session 8, the learner reads What I keep on #page-of("textbook", "rap-keep") of the Textbook, and fills in What we kept on #page-of("activities", "rap-kept") of the Activities book.]
  show-blocks(m, inside(mc("A plan for the hours")).filter(b => b.t == "p"), key: "mentor")
  par[On paper, the three checks take longer than on the site, where the page does the counting. They are on #pages-of("activities", "rap-checks", last: "rap-rules") of the Activities book. Let pairs share the work, or give the checks part of an open hour.]
  par[Three pages of the Textbook are each about one idea: chance on #page-of("textbook", "rap-chance"), evidence on #page-of("textbook", "rap-evidence") and adversaries on #page-of("textbook", "rap-attacker"). Read each one where it comes.]

  // ---- step by step ----
  block(breakable: false, {
    g-head[Step by step]
    par[Each step below is the mission's own page on the site, with the pages of the two books beside it. The site speaks to the learner, so “you” is the learner. Where the site says tap, the Activities book says write. Where the site has a tool, a square code opens it. A line that starts with a pencil is something that the learner answers in their own words.]
  })
  // each step, with its first and last page in the Textbook and in the Activities book
  let steps = (
    ("meet", "rap", "rap-rule", "rap-meet", "rap-meet"), ("think-first", "rap-think", "rap-think", "rap-think", "rap-think"),
    ("three-ways", "rap-ways", "rap-ways-3", "rap-ways", "rap-ways"), ("build-and-break", "rap-spot", "rap-weak", "rap-spot", "rap-weak"),
    ("twist", "rap-twist", "rap-wen-twist", "rap-twist", "rap-twist"), ("explain", "rap-explain", "rap-say", "rap-explain", "rap-say"))
  // the same for each part of Step 4
  let parts = (
    Spot: ("rap-spot", "rap-chatbot", "rap-spot", "rap-chatbot"), Roll: ("rap-chart", "rap-attacker", "rap-chart", "rap-sources"),
    Count: ("rap-count", "rap-fast", "rap-count", "rap-count"), Break: ("rap-break", "rap-weak", "rap-break", "rap-weak"))
  let drop(b) = b.t == "table" or (b.t == "details" and plain(b.summary) == "The whole chart")
  for (key, t, t-last, a, a-last) in steps {
    g-step(key)
    pages-line(pages-of("textbook", t, last: t-last), pages-of("activities", a, last: a-last))
    if key == "twist" {
      mentor(title: "Keep the twist a secret")[The learner's books name no twist before Step 5. The Textbook stops on #page-of("textbook", "rap-twist"), and tells the twist that Wen was given on #page-of("textbook", "rap-wen-twist"). The Activities book names none at all. So give the twist yourself, and open #page-of("textbook", "rap-wen-twist") together afterwards.]
      show-blocks(m, inside(mc("The twist")), key: "mentor")
      block(above: 1.2em, below: 0.5em, sticky: true, text(size: 0.86em, weight: 700, tracking: 0.05em, fill: quiet, upper[What the learner sees]))
    }
    let blocks = view(m, key).filter(b => b.t != "stephead")
    for b in blocks {
      if b.t == "parts" {
        for part in b.parts {
          let w = parts.at(part.name)
          block(above: 1.2em, below: 0.5em, sticky: true, text(size: 0.86em, weight: 700, tracking: 0.05em, fill: quiet, upper[Part: #part.name]))
          pages-line(pages-of("textbook", w.at(0), last: w.at(1)), pages-of("activities", w.at(2), last: w.at(3)))
          for x in unpack(prune(part.b, drop)) {
            show-blocks(m, (x,), key: key, skip: SKIP)
            if x.t == "card" and x.title == "The chart" { par[The whole chart is in the Activities book, on #pages-of("activities", "rap-chart", last: "rap-chart-2").] }
            if x.t == "card" and x.title == "The counts" {
              block(above: 0.8em, below: 0.8em, breakable: false, { set text(size: 0.94em); counts-table()
                par[Each time is how long it takes to try every passphrase in that row.] })
            }
          }
        }
      } else { show-blocks(m, unpack((b,)), key: key, skip: SKIP) }
    }
  }

  // ---- what the learner keeps, and what you look for ----
  step-mark(none, none, "After the six steps")
  g-head[What the learner keeps]
  pages-line(page-of("textbook", "rap-keep"), page-of("activities", "rap-kept"))
  par[On the site, the record of the mission stays in the learner's own browser. In the Activities book, the learner ticks each of these when it is done, or draws a line in its box if you left that work out of your plan:]
  list(..all-blocks(view(m, "evidence")).find(b => b.t == "marks").items)
  for title in ("The moment that tests the habit", "What to look for") {
    let c = mc(title)
    block(above: 1.3em, below: 0.5em, sticky: true, titled(3, c.title, h-display(1.2em, [#g-mark(m, if title == "What to look for" { "look" } else { "habit" })#c.title])))
    show-blocks(m, inside(c).filter(b => b.t != "pick"), key: "mentor")
    let pick = inside(c).find(b => b.t == "pick")
    if pick != none {
      block(breakable: false, {
        par(text(weight: 600, [#g-mark(m, "level")] + say(m, pick.label) + [:]))
        levels(pick.options)
      })
    }
  }

  // ---- only in the guide: what a learner may say ----
  g-head[#g-mark(m, "say")What a learner may say, and what to ask back]
  block(sticky: true)[Listen for these. Answer with a question, so that the learner does the thinking.]
  g-table(([A learner may say], [What may be behind it], [Ask back]), (
    ([“My list is fair. Every number came 3 or 4 times.”], [The learner takes random to mean even. From a fair die, only about 1 list in #F.luck.even.oneIn is that even.], [“Roll a real die twenty times. Did every number come 3 or 4 times?”]),
    ([“There has been no 6 for a long time, so a 6 is due.”], [The learner thinks that the die remembers.], [“Does the die know what it rolled last? How could we check?” The Textbook has this on #page-of("textbook", "rap-chance").]),
    ([“My second list passed the checks, so now it is random.”], [Passing a check feels like proof.], [“Who chose each number? Could someone who knows you choose the same?” The Textbook has this on #page-of("textbook", "rap-evidence").]),
    ([“The program always starts with 1.”], [It is true of this small program for every starting number below #group(F.program.firstIsOneBelow). The learner has found a pattern that a real die does not have.], [“If you were the attacker, what would you do with that?”]),
    ([“#cap(F.attack.wave.phrase) is near the end of the chart, so it is the safest word.”], [In the Textbook the attacker tries the words in the order of the chart. A real attacker can start anywhere.], [“What if the attacker starts from the end?”]),
    ([“Four words must be strong.”], [Length feels like strength, whatever chose the words.], [“Who or what chose the words? How many could it have chosen from?”]),
    ([“I rolled snail. I want to roll again.”], [The learner wants a word that they like, and does not see what that gives away.], [“If you keep only the words you like, which words can an attacker leave out?” The Textbook has this on #page-of("textbook", "rap-weak").]),
    ([“The chatbot said that it used real dice.”], [The learner trusts what a tool says about itself.], [“How could we check that? What do the three checks show?”]),
    ([“My person told me their password anyway.”], [The adult trusts the learner, and does not see the harm.], [“What did you do next?” Nobody writes it down, and the adult may wish to change it. The one rule is on #page-of("textbook", "rap-rule") of the Textbook.]),
  ), (0.9fr, 1.1fr, 1.2fr))

  // ---- only in the guide: less, and more ----
  block(breakable: false, {
    g-head[For a learner who needs less, or more]
    g-table(([The learner], [What to change]), (
      ([Needs less], [Keep checks 1 and 2, and leave the guesser out. Count two words with a calculator. The plan above says what to keep with about half the hours.]),
      ([Needs more], [Count three words by hand: #S.at(1).count × #F.chart.size. Or make a fair coin from one stick by throwing it twice. Flat then round is heads, round then flat is tails, and two the same means throw again. Ask why this is fair even when the stick is not.]),
      ([Is older, and starts here], [Stages are not ages. An older learner can let the site run the three checks, the counts and the attacker, and spend the time on where the numbers come from and on the weak spots.]),
    ), (auto, 1fr))
  })

  // ---- only in the guide: the open hours ----
  g-head[Another way to roll, for the open hours]
  pages-line(pages-of("textbook", "rap-yut", last: "rap-yut-fair"), pages-of("activities", "rap-yut", last: "rap-yut-ways"))
  par[The plan leaves #plain(plan.rows.last().at(2).x) hours open. The site suggests this for them: #plain(plan.rows.last().at(3).x) The books add one more choice.]
  par[In the Textbook, a family from Korea moves into the block, and asks the neighbours in at Seollal, the Korean New Year. They play yut. Four sticks are thrown, and each lands with its flat side or its round side up. The number of flat sides gives the throw: #Y.results.slice(0, 4).map(r => r.name).join(", ", last: " and ") for one to four, and #Y.results.at(4).name for none.]
  par[The children ask whether the sticks could choose words, as a die does. They tally #Y.story.throws throws, and find that the five throws do not come equally often. In the Activities book, the learner tallies four sticks or four coins, and then counts the #Y.ways ways that four sticks can land.]
  block(breakable: false, g-table(([Throw], [Flat sides up], [Ways out of #Y.ways], [In 100 throws, if the two sides were equally likely]),
    Y.results.enumerate().map(((i, r)) => (text(weight: 600, r.name), [#if r.flat == 0 [none] else [#r.flat]], [#r.ways], [about #Y.coin.at(i)])), (auto, auto, auto, 1fr)))
  par[Real yut sticks are not coins. One side is flat and the other is round, so the two sides need not be equally likely. A paper on the game takes the chance of a flat side to be about 6 in 10, and does not measure it (Park, Sim, Jo and Kim, 2013, arXiv:1305.2833). The learner's books give no figure. The learner counts.]
  par[Ask your learners which games of chance their own families play at festivals, and who taught them. A game from a learner's own family is the better choice. The point is the same with any of them: before a thing chooses a secret, test whether it chooses fairly.]
  par(text(size: 0.92em, fill: quiet)[The facts about yut and Seollal on these pages are from Wikipedia's articles Yunnori and Korean New Year, and from the paper above. They were checked on 30 December 2026.])

  // ---- the rest of the site's mentor notes ----
  for title in ("Answers", "With no devices", "Safety and permission", "Lessons to draw on", "Why it is built this way") {
    let c = mc(title)
    // These notes follow the six steps and belong to no section before them, so each is a section of its own in the bookmarks.
    block(above: 1.3em, below: 0.5em, sticky: true, titled(2, c.title, h-display(1.2em, [#if title == "Safety and permission" { g-mark(m, "safety") }#c.title])))
    show-blocks(m, inside(c), key: "mentor", skip: SKIP)
    if title == "Answers" { par[The Solutions book has the rest, and says what to listen for in each open question.] }
    if title == "With no devices" { par[The books already do this. The whole chart is on #pages-of("activities", "rap-chart", last: "rap-chart-2") of the Activities book, and each count has its own page there.] }
    if title == "Safety and permission" { list[The Activities book asks how the learner knows their person, and never for a name. The only passphrase written in it is the practice one.] }
    if title == "Lessons to draw on" { list[#cyber.replace(regex("the Grade \\d+ outcome"), "the outcome")] }
  }
}
