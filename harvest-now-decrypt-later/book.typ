// Harvest now, decrypt later (Stage 11): the pages that only the books have.
// A sentence that the site and a book share is written once, in mission.js, and pulled here by name (site-card, site-line, site-find).
// A number is worked out once, by logic.js through book.facts.js, and read here as F. So nothing below states a count or a rate by hand.
//
// From Stage 7 the textbooks go by area. The learner tries first, in the Activities book for Stages 11 and 12, and reads
// afterwards in three area textbooks. So this file gives five sets of pages:
//   activities()      the learner's own pages, which also carry the story
//   quantum()         a chapter of the Quantum textbook: a pattern that breaks a key
//   cybersecurity()   a chapter of the Cybersecurity textbook: the patient attacker
//   web3()            a chapter of the Web3 textbook: a record that cannot be recalled
//   guide()           the mentor's pages
// Informatics has no textbook in this series. Its ideas point to lessons of other computing.sg courses.
// The story follows Wen and Adi at 17, in their first year of junior college. Wen's aunt keeps the records of the family's
// noodle stall, and Adi's mother keeps the family's documents. Isla, on an exchange from a school in Scotland, is in their
// class for a term, and tells how letters that Mary, Queen of Scots wrote in cipher were read in 2023. The families, the
// people, the stall's records and every guess of a year are made up for the story. The facts about the letters, the
// census, the standards and the estimates are from the sources that book.facts.js and the Teaching guide name.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

#let m = mission("harvest-now-decrypt-later")
#let F = m.facts
#let W = F.worked                      // the keys that the pages work by hand
#let STAGE = m.stage
#let step(key) = { let s = step-of(m, key); step-mark(key, s.n, s.name) }
#let g-step(key) = g-step-of(m, key)
#let mentor-band(body) = mentor-band-of(m, body)
// Some of the site's words, said as a book needs them. The build stops if the site no longer has the words.
#let reword(s, from, to) = { if not s.contains(from) { panic(m.name + ": the site no longer says \"" + from + "\"") }; s.replace(from, to) }
// One of the site's lines, by its first words: as words to print, and as plain words.
#let told(key, starts, part: none) = say(m, site-line(m, key, starts, part: part).x)
#let line-of(key, starts, part: none) = plain(site-line(m, key, starts, part: part).x)
#let lab(key, starts, part: none) = plain(site-find(m, key, "field", starts, part: part).label)
#let lab-hint(key, starts, part: none) = site-find(m, key, "field", starts, part: part).hint
#let options(key, starts, part: none) = site-find(m, key, "pick", starts, part: part).options
#let num(v, size: 1em) = text(size: size, weight: 700, features: (), str(v))
#let num-word(n) = ("no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen").at(n)
#let dec1(x) = { let t = int(calc.round(x * 10)); str(calc.quo(t, 10)) + "." + str(calc.rem(t, 10)) }
#let dec2(x) = { let t = int(calc.round(x * 100)); let r = calc.rem(t, 100); str(calc.quo(t, 100)) + "." + (if r < 10 { "0" } else { "" }) + str(r) }
#let dec3(x) = { let t = int(calc.round(x * 1000)); let r = calc.rem(t, 1000); str(calc.quo(t, 1000)) + "." + (if r < 10 { "00" } else if r < 100 { "0" } else { "" }) + str(r) }
#let pc(n) = [#n%]
#let pct(x) = int(calc.round(x * 100))
#let and-list(items) = items.map(str).join(", ", last: " and ")
#let frac(pair) = [#pair.at(0)/#pair.at(1)]
#let in-of(pair) = [#pair.at(0) in #pair.at(1)]
// A number as it is written in binary.
#let binary(n) = str(n, base: 2)
// The four parts of Step 4, by the names that the site gives them.
#let PARTS = ("Maths", "Inventory", "Plan", "Break")
#let build-part(p) = view(m, "build-and-break", part: p)
#let part-no(p) = [Step 4, part #(PARTS.position(x => x == p) + 1) of #PARTS.len()]
// A paragraph of a card by its kind: a hint, or a note.
#let kind-of(c, k) = { let p = all-blocks(inside(c)).find(b => b.t == "p" and b.at("k", default: "") == k); if p == none { panic(m.name + ": the card \"" + c.title + "\" no longer has a " + k) }; p }
// The rows of a list whose items hold fields: the inventory, the plan, the keeper's records.
#let rows-of(blocks, k) = { let o = all-blocks(blocks).find(b => b.t == "ol" and b.at("k", default: "") == k); if o == none { panic(m.name + ": the site no longer has rows of the kind " + k) }; o.i }
#let row-labels(item) = all-blocks(item.b).filter(b => b.t == "field" or b.t == "pick").map(b => plain(b.label))
// The books run the recorded message on paper as the site's mentor notes say: two primes, a product, a sealed envelope.
#let NO-DEVICES = plain(nth(inside(site-card(m, "mentor", "With no devices")), "p", 1).x)
#if not NO-DEVICES.contains("a note in a sealed envelope") or not NO-DEVICES.contains("three small keys") or not NO-DEVICES.contains("N = 15, 21, 33 and 35") { panic(m.name + ": the site no longer describes the work on paper as the books run it") }

// ---------- tables on a learner's page ----------
// A head row in the circle's colour, and plain rows.
#let l-table(head, rows, widths, size: 0.92em, at: left + horizon, pad: 2.1mm) = context {
  let colour = cc()
  set text(size: size)
  set par(leading: 0.5em)
  table(columns: widths, stroke: none, inset: (x: 2.4mm, y: pad), align: at,
    fill: (x, y) => if y == 0 { tint(colour, 55) } else { white },
    table.hline(stroke: 1.1pt + edge), ..head.map(c => text(weight: 700, c)), table.hline(stroke: 1.1pt + edge),
    ..rows.map(r => (..r, table.hline(stroke: 0.6pt + hair))).flatten(), table.hline(stroke: 1.1pt + edge))
}
// Words in a tinted box: a rule to keep, or a question to hold on to.
#let boxed(body) = context block(width: 100%, radius: R, fill: tint(cc(), 30), stroke: 1.6pt + edge, inset: (x: 5mm, y: 3.6mm), { set par(leading: 0.6em); text(weight: 600, body) })
#let hint(body) = text(size: 0.86em, fill: quiet, body)
// Numbers that are made up for the story are said to be so, in small words.
#let made-up(body) = text(size: 0.86em, fill: quiet, body)

// ---------- places to write ----------
#let LH = 9mm
#let lines(n) = wlines(n, height: LH)
#let wl(label) = wline(label: label, height: LH)
#let nbox(w: 15mm) = box(width: w, height: 8.6mm, radius: 1.5mm, stroke: 1.1pt + edge, fill: white, baseline: 30%)
#let sbox(w: 14mm) = box(width: w, height: 7.4mm, radius: 1.5mm, stroke: 1.1pt + edge, fill: white, baseline: 28%)
#let gap(w) = box(width: w, height: 0.9em, stroke: (bottom: 0.9pt + edge))
// A table to write in. cell gives what is printed in a cell, and none leaves it empty.
#let w-table(head, n, widths, cell: (r, c) => none, h: 9mm, size: 0.84em) = context {
  let colour = cc()
  table(columns: widths, rows: (auto,) + (h,) * n, stroke: 0.8pt + edge, inset: (x: 2mm, y: 1.6mm), align: left + horizon,
    fill: (x, y) => if y == 0 { tint(colour, 55) } else { white },
    ..head.map(c => text(size: size, weight: 700, c)),
    ..range(n).map(r => range(head.len()).map(c => { let v = cell(r, c); if v == none { [] } else { text(size: size, weight: 600, v) } })).flatten())
}
// A sentence with boxes in it, spaced so that a pencil fits.
#let fill-in(body) = block(above: 3mm, { set par(leading: 1.3em); body })
#let read-qua(first, last: none) = read-after("Quantum", first, last: last)
#let read-cyb(first, last: none) = read-after("Cybersecurity", first, last: last)
#let read-web(first, last: none) = read-after("Web3", first, last: last)

// ---------- drawings ----------
// The powers of a number: the count of each power above, and its remainder below. filled gives the remainders that are
// printed, and the other boxes are for a pencil. mark is the count of a power to mark, such as the one half way along:
// its box is tinted and has a thick edge, and the edge is what a black and white copy keeps.
#let powers-row(n, filled: (), mark: none, h: 8.6mm, first: [Power], second: [Remainder]) = context {
  let colour = cc()
  table(columns: (auto,) + (1fr,) * n, rows: (auto, h), stroke: 0.8pt + edge, inset: (x: 1mm, y: 1.5mm), align: center + horizon,
    fill: (x, y) => if y == 0 { tint(colour, 55) } else if x == mark { tint(colour, 30) } else { white },
    text(size: 0.8em, weight: 700, first), ..range(1, n + 1).map(i => text(size: 0.8em, weight: 700, features: (), str(i))),
    text(size: 0.8em, weight: 700, second), ..range(n).map(i => if i < filled.len() {
      let v = text(weight: if i + 1 == mark { 800 } else { 500 }, features: (), str(filled.at(i)))
      if i + 1 == mark { table.cell(stroke: 2.2pt + edge, v) } else { v }
    } else { [] }))
}
// An arrow on a dial. q counts quarter turns from the right, turning to the left. none leaves the dial empty for a pencil.
#let dial(q, size: 9mm) = box(width: size, height: size, baseline: 32%, {
  let c = size / 2
  place(circle(radius: c, stroke: 0.9pt + rule-colour, fill: white))   // a learner draws an arrow in it, so the circle is dark, and thick enough for a copy of a copy
  place(dx: c - 0.45mm, dy: c - 0.45mm, circle(radius: 0.45mm, fill: muted))
  if q != none {
    let len = size * 0.4
    let (dx, dy) = ((1, 0), (0, -1), (-1, 0), (0, 1)).at(calc.rem(q, 4))
    let (ex, ey) = (c + dx * len, c + dy * len)
    let (bx, by) = (c + dx * (len - 1.9mm), c + dy * (len - 1.9mm))
    place(line(start: (c, c), end: (bx, by), stroke: 1.5pt + edge))
    place(polygon(fill: edge, (ex, ey), (bx - dy * 1.2mm, by + dx * 1.2mm), (bx + dy * 1.2mm, by - dx * 1.2mm)))
  }
})
// Arrows added head to tail. qs gives the quarter turns of each arrow, in order. A dot marks the start and a ring the end.
#let chain(qs, unit: 7mm) = {
  let dirs = ((1, 0), (0, -1), (-1, 0), (0, 1))
  let pts = ((0, 0),)
  for q in qs { let (dx, dy) = dirs.at(calc.rem(q, 4)); let (x, y) = pts.last(); pts.push((x + dx, y + dy)) }
  let (xs, ys) = (pts.map(p => p.at(0)), pts.map(p => p.at(1)))
  let (x0, y0) = (calc.min(..xs), calc.min(..ys))
  let (w, h) = (calc.max(..xs) - x0, calc.max(..ys) - y0)
  let pad = 2mm
  let at(p) = (pad + (p.at(0) - x0) * unit, pad + (p.at(1) - y0) * unit)
  box(width: w * unit + 2 * pad, height: h * unit + 2 * pad, baseline: 30%, {
    for (i, q) in qs.enumerate() {
      let (a, b) = (at(pts.at(i)), at(pts.at(i + 1)))
      let (dx, dy) = dirs.at(calc.rem(q, 4))
      // each arrow is drawn a little to one side, so that an arrow that comes back along another one can be seen
      let (sx, sy) = (-dy * 0.7mm * calc.rem(i, 2), dx * 0.7mm * calc.rem(i, 2))
      let (tx, ty) = (b.at(0) - dx * 1.9mm + sx, b.at(1) - dy * 1.9mm + sy)
      place(line(start: (a.at(0) + sx, a.at(1) + sy), end: (tx, ty), stroke: 1.4pt + edge))
      place(polygon(fill: edge, (b.at(0) + sx, b.at(1) + sy), (tx - dy * 1.1mm, ty + dx * 1.1mm), (tx + dy * 1.1mm, ty - dx * 1.1mm)))
    }
    let s = at(pts.first())
    let e = at(pts.last())
    place(dx: s.at(0) - 1mm, dy: s.at(1) - 1mm, circle(radius: 1mm, fill: edge))
    place(dx: e.at(0) - 1.7mm, dy: e.at(1) - 1.7mm, circle(radius: 1.7mm, stroke: 1.1pt + edge))
  })
}
// Bars for the chance of each result of a measurement. rows is a list of (label, chance). Only the bars in strong are named below.
#let bars(rows, height: 30mm, width: 100%, top: none, strong: none) = context {
  let colour = cc()
  let most = if top == none { calc.max(..rows.map(r => r.at(1))) } else { top }
  block(width: width, breakable: false, {
    grid(columns: (1fr,) * rows.len(), column-gutter: 0.6mm, align: center + bottom,
      ..rows.map(r => box(width: 100%, height: height, align(bottom, rect(width: 100%, height: calc.max(0.3mm, height * r.at(1) / most), fill: if r.at(1) > 0 { tint(colour, 85) } else { hair }, stroke: if r.at(1) > 0 { 0.8pt + edge } else { none })))),
      ..rows.enumerate().map(((i, r)) => block(above: 1mm, text(size: 0.62em, weight: if r.at(1) > 0 { 700 } else { 600 }, fill: if r.at(1) > 0 { edge } else { quiet }, features: (), if strong == none or strong.contains(i) { r.at(0) } else { [] }))))
  })
}

// ---------- the story ----------
// Pictures of the story. Each says what it shows, in a string written from the picture as drawn. A screen reader reads
// these words in place of the picture, and a frame with them stands in where a picture file is missing.
#let SCENES = (
  stall: ("stage-11/hn-stall.png", "A hawker stall after closing. Wen’s aunt holds a phone over an open, stained notebook on the counter and photographs a page. Wen watches beside her with her chin in her hands. Mebi stands beside a stack of bowls."),
  cipher: ("stage-11/hn-cipher.png", "A classroom. Isla holds up a printed page that is covered in rows of small symbols: circles, squares, crosses, diamonds and arcs. Wen and Adi lean in to look, and so does Ms Yeo, their teacher. Mebi sits at Isla’s shoulder."),
  keeper: ("stage-11/hn-keeper.png", "A dining table at home in the evening. Adi sits across from his mother with an open notebook and a pen, and they talk. A closed folder lies on the table between them, and Mebi stands on it."),
)
#let scene(key, height: 60mm) = picture(SCENES.at(key).at(0), height: height, shows: SCENES.at(key).at(1))
// The people of the story who are not the two leads.
#let isla(body, side: "left", size: 18mm) = other-says([Isla], body, key: "isla", side: side, size: size)
#let yeo(body, side: "left", size: 18mm) = other-says([Ms Yeo], body, key: "ms-yeo", side: side, size: size)
#let aunt(body, side: "left", size: 18mm) = other-says([Wen’s aunt], body, key: "wen-aunt", side: side, size: size)
#let ibu(body, side: "left", size: 18mm) = other-says([Adi’s mother], body, key: "adi-mother", side: side, size: size)
#let FACE = 18mm
#let wen(body, face: "happy", side: "left") = says("wen", body, face: face, side: side, size: FACE)
#let adi(body, face: "happy", side: "right") = says("adi", body, face: face, side: side, size: FACE)
// The twists that the site's mentor notes hold. On the learner's pages these words must not come before the page that tells
// the twist of the story. The build checks.
// Four things that hold keys or signatures. The learner says who can change each, and the Web3 textbook answers.
#let HOLDERS = ([A messaging app on your phone], [A company’s own file server], [A contract that was signed last year, kept as a PDF], [A public blockchain])
// What Wen and Adi wrote for each of the four: who must act, who decides, and whether what was made before can be
// changed. The Web3 textbook prints these rows, and the Solutions book shows them to the mentor.
#let HELD = (
  ([Its maker, with an update], [Its maker], [New messages, yes. Copies of old ones, no.]),
  ([The company’s staff], [The company], [Yes. It can lock its files again.]),
  ([Everyone who signed], [The signers, together], [Only by signing again.]),
  ([Every holder, for their own coins], [Nobody alone], [No.]),
)
// The date of the first line of Wen's plan, which the story's twist comes back to.
#let WEN-DATE = "31 March 2027"
#let SECRET = ("reassuring", "nothing to do", "headline", "news story", "broken RSA", "no money", "costs money", "everything is encrypted")

// =====================================================================================================================
// The Activities book: the learner's own pages, for a pencil. The learner tries each thing here first, and reads about it
// afterwards in an area textbook. Every part runs on paper too: a key in a sealed envelope does the work of the recorded
// message, and arrows, two coins and a die do the work of the simulated measurement. No page names a twist: the Teaching
// guide holds all three.
// =====================================================================================================================
#let activities() = {
  let kept-list = all-blocks(view(m, "evidence")).find(b => b.t == "marks").items.map(x => x.replace(regex(" \\(\\d+ so far\\)$"), ""))
  let stephead(key) = all-blocks(view(m, key)).find(b => b.t == "stephead").title
  let EV = F.envelope
  let KW = F.keepers.wen
  let KA = F.keepers.adi

  // ---- 1: the mission ----
  let goal = site-card(m, "start", "What you will have at the end")
  let names = all-blocks(view(m, "start")).find(b => b.t == "p" and plain(b.x).starts-with("Do not write names"))
  if names == none { panic(m.name + ": the site no longer asks the learner to leave out names") }
  chapter-mark(m.title)
  step("meet")
  ref-mark("h11-meet")
  secret-mark(m.title, SECRET, "h11-meet", "h11-kept")
  mission-title-write(m)
  spread(
    scene("stall", height: 74mm),
    par(m.lede),
    wen[My aunt keeps the records of our family’s noodle stall. She photographs every page of Ah Ma’s recipe notebook. The photographs go into the family chat and onto a cloud drive.],
    adi[My father works on a container ship and is away for months. So my mother scans our passports, and sends the scans by email when a form asks for them.],
    card(title: [#goal.title], {
      set list(spacing: 0.7em)
      list(..nth(inside(goal), "ul", 1).i.map(i => say(m, i.x)))
      par(say(m, nth(inside(goal), "p", 1).x))
    }),
    boxed[#reword(plain(names.x), "on this page", "in this book")])
  pagebreak()

  // ---- 2: try first, read after ----
  ref-mark("h11-how")
  let lessons = nth(inside(site-card(m, "mentor", "Lessons to draw on")), "ul", 1).i
  let ours = lessons.filter(i => not plain(i.x).starts-with("Cyber news pathway"))
  if ours.len() != lessons.len() - 1 { panic(m.name + ": the site's list of lessons to draw on has changed. Read this page again.") }
  page-title(above: [How this mission goes])[Try first, read after]
  spread(
    [In this book you try each thing yourself, with your own keys, your own list and your own plan.

    After you have tried, read what Wen and Adi found when they did the same. Their pages are in three textbooks that go by area. Each one gives a name to something that you have just seen for yourself.],
    l-table(([When you have done this], [Read this]), (
      ([Step 3, your choice, on #page-of("activities", "h11-choose")], [Cybersecurity textbook, #area-pages("Cybersecurity", "h11-cyb")]),
      ([Step 3, the record that cannot be recalled, on #page-of("activities", "h11-chain")], [Web3 textbook, #area-pages("Web3", "h11-web", last: "h11-lost")]),
      ([Your keys worked by hand, on #page-of("activities", "h11-check")], [Quantum textbook, #area-pages("Quantum", "h11-qua", last: "h11-nothing"), and Cybersecurity textbook, #area-pages("Cybersecurity", "h11-lock")]),
      ([Your counts, on #page-of("activities", "h11-grow")], [Quantum textbook, #area-pages("Quantum", "h11-growth")]),
      ([Your arrows, coins and die, on #pages-of("activities", "h11-measure", last: "h11-measure2")], [Quantum textbook, #area-pages("Quantum", "h11-arrows", last: "h11-stands")]),
      ([Your inventory, on #pages-of("activities", "h11-kinds", last: "h11-list")], [Cybersecurity textbook, #area-pages("Cybersecurity", "h11-locks"), and Web3 textbook, #area-pages("Web3", "h11-home")]),
      ([Your sums, on #page-of("activities", "h11-worry")], [Cybersecurity textbook, #area-pages("Cybersecurity", "h11-life")]),
      ([The letters, on #pages-of("activities", "h11-thread", last: "h11-thread2")], [Cybersecurity textbook, #area-pages("Cybersecurity", "h11-quiet")]),
      ([Your plan, on #pages-of("activities", "h11-plan", last: "h11-provider")], [Cybersecurity textbook, #area-pages("Cybersecurity", "h11-first", last: "h11-both")]),
      ([The key that you broke and the swap, on #pages-of("activities", "h11-read", last: "h11-cannot")], [Cybersecurity textbook, #area-pages("Cybersecurity", "h11-less")]),
      ([Step 5, on #page-of("activities", "h11-twist")], [Cybersecurity textbook, #area-pages("Cybersecurity", "h11-reply")]),
    ), (1.15fr, 1fr), size: 0.86em, pad: 1.7mm),
    card(title: [Short lessons on two other sites], {
      set list(spacing: 0.62em)
      set text(size: 0.92em)
      par[The mission also draws on lessons from other courses. Each lesson is free to open.]
      list(..ours.map(i => [#plain(i.x)]))
      par[Better H2 Computing is at #text(weight: 600)[computing.sg/bettercomputing/h2], and SG Computing Thinkers is at #text(weight: 600)[computing.sg/ctsg].]
    }))
  pagebreak()

  // ---- 3: meet the keeper. The yes comes before the questions, and the keeper of the story counts in full. ----
  ref-mark("h11-ask")
  let ask-first = site-card(m, "meet", "Ask first")
  let made-up = site-card(m, "meet", "Or use the made-up keeper")
  let asks = all-blocks(inside(ask-first)).filter(b => b.t == "tick")
  if asks.len() != 3 or all-blocks(inside(made-up)).filter(b => b.t == "tick").len() != 1 { panic(m.name + ": the ticks of Step 1 have changed. Read these two pages again.") }
  // The site's made-up keeper is the keeper of the story. If her years change there, these pages are read again.
  let made = plain(nth(inside(made-up), "p", 2).x)
  if not KW.records.all(r => made.contains(str(r.at(1)))) { panic(m.name + ": the site's made-up keeper no longer has the years of Wen's aunt") }
  page-title(above: [Step 1])[#stephead("meet")]
  spread(
    told("meet", "Some secrets must last for decades."),
    scene("keeper", height: 76mm),
    boxed[#plain(nth(inside(ask-first), "p", 1).x)],
    card(title: [#ask-first.title], {
      for t in asks { tick-line(say(m, t.x)); v(1.6mm) }
      hint[#plain(kind-of(ask-first, "hint").x)]
    }),
    card(title: [Or use the keeper of the story], {
      par[#plain(nth(inside(made-up), "p", 1).x) She is Wen’s aunt, and her answers are on #page-of("activities", "h11-keeper").]
      v(1mm)
      tick-line[I am using the keeper of the story. The first box above stays empty.]
      v(0.6mm)
      hint[#plain(kind-of(made-up, "hint").x)]
    }))
  pagebreak()

  // ---- 4: what the keeper says ----
  ref-mark("h11-keeper")
  let keeper = site-card(m, "meet", "A keeper of records")
  let rec-labels = row-labels(rows-of(inside(keeper), "lrows").first())
  if rec-labels != ("A kind of record", "Years it must stay private") { panic(m.name + ": the site asks for the keeper's records in another way now") }
  let where-f = site-find(m, "meet", "field", "Where the records are kept")
  page-title(above: [Step 1])[#keeper.title]
  spread(
    [Ask the questions below and write what the keeper says. For the keeper of the story, write what Wen and her aunt say on this page.],
    wl(lab("meet", "The keeper (their role")),
    { w-table(([], ..rec-labels.map(l => [#l])), rows-of(inside(keeper), "lrows").len(), (auto, 1fr, 0.5fr), cell: (r, c) => if c == 0 { num(r + 1) } else { none }, h: 10mm)
      block(above: 2mm, hint[#plain(kind-of(keeper, "hint").x)]) },
    wen[My keeper is my aunt. She said #KW.records.at(0).at(1) years for the photographs of Ah Ma’s recipe notebook, #KW.records.at(1).at(1) for the stall’s accounts, and #KW.records.at(2).at(1) for the helpers’ pay records.],
    adi[My keeper is my mother. She said #KA.records.at(0).at(1) years for the scans of our identity cards and passports. “For as long as we live,” she said.],
    { ask[How are they kept, and how are they sent?]; block(below: 1mm, hint[#where-f.hint]); lines(2) },
    { ask(lab("meet", "What the keeper worries about most")); lines(2) },
    aunt[If the notebook is lost, the photographs are all that we have. If the photographs get out, anyone can cook our noodles.],
    wen(face: "thinking")[The photographs are on her phone, in the family chat and on a cloud drive. So she wants many copies, and she wants no copy to leave the family. I wrote down both.])
  pagebreak()

  // ---- 5: think first ----
  ref-mark("h11-think")
  step("think-first")
  let how = site-card(m, "think-first", "A key, broken by finding a pattern")
  let E = W.site
  let worked = plain(nth(inside(how), "p", 2).x)
  if not worked.starts-with("Worked example: N = " + str(E.n) + " and a = " + str(E.a)) or not worked.contains(E.powers.map(str).join(", ")) { panic(m.name + ": the site's worked example is not the one that the numbers were worked out for") }
  page-title(above: [Step 2])[#stephead("think-first")]
  spread(
    think(title: how.title, {
      par(told("think-first", "Do this step alone"))
      par(say(m, nth(inside(how), "p", 1).x))
      set enum(spacing: 0.7em)
      enum(..nth(inside(how), "ol", 1).i.map(i => say(m, i.x)))
    }),
    card(title: [A worked example], {
      par[#reword(worked, "Worked example: ", "")]
      v(1mm)
      powers-row(E.r, filled: E.powers, mark: calc.quo(E.r, 2), first: [Power of #E.a], second: [Remainder])
      block(above: 2mm, hint[The box with the thick edge is the power half way along. Its remainder is h.])
    }),
    boxed[#plain(kind-of(how, "hint").x)])
  pagebreak()

  // ---- 6: your turn ----
  ref-mark("h11-turn")
  let turn = site-card(m, "think-first", "Your turn")
  let tf = inside(turn).filter(b => b.t == "field")
  if tf.len() != 3 or not plain(tf.at(0).label).contains("N = " + str(W.turn.n) + " and a = " + str(W.turn.a)) or not plain(tf.at(2).label).contains("N = " + str(W.minus.n) + " with a = " + str(W.minus.a)) { panic(m.name + ": the site's keys for Step 2 are not the ones that the numbers were worked out for") }
  page-title(above: [Step 2])[#turn.title]
  spread(
    think(title: [N = #W.turn.n and a = #W.turn.a], {
      par(text(weight: 600, plain(tf.at(0).label)))
      block(below: 2mm, hint[#tf.at(0).hint Use as many boxes as you need.])
      powers-row(9)
      block(above: 4mm, par(text(weight: 600, plain(tf.at(1).label))))
      grid(columns: (1fr, 1fr), column-gutter: 6mm, row-gutter: 2.6mm, align: left + horizon,
        [The period, r: #h(1fr) #nbox()], [Half way along, h: #h(1fr) #nbox()],
        [The highest common factor of h − 1 and #W.turn.n: #h(1fr) #nbox()], [The highest common factor of h + 1 and #W.turn.n: #h(1fr) #nbox()],
        [So #W.turn.n = #nbox() × #nbox()], [])
    }),
    think(title: [N = #W.minus.n and a = #W.minus.a], {
      par(text(weight: 600, plain(tf.at(2).label)))
      v(1mm)
      powers-row(9)
      v(1mm)
      lines(4)
      block(above: 2mm, hint[#tf.at(2).hint])
    }))
  pagebreak()

  // ---- 7: one prediction ----
  ref-mark("h11-predict")
  let pred = site-card(m, "think-first", "One prediction")
  let pf = inside(pred).filter(b => b.t == "field")
  if pf.len() != 2 { panic(m.name + ": the site's card for the prediction has changed") }
  let sizes = (W.site, W.turn, W.fail33, W.check)
  page-title(above: [Step 2])[#pred.title]
  spread(
    card(title: [How long is a key?], {
      par[The length of a key is the number of bits that N takes when it is written in binary. One more bit makes room for numbers about twice as large.]
      v(1mm)
      l-table(([N], [In binary], [Bits]), (
        ..sizes.map(k => ([#k.n], text(features: (), binary(k.n)), [#k.bits])),
        ([A key in use today, which is a number of #F.growth.realDigits digits], [#group(F.growth.realBits) ones and zeros], [#group(F.growth.realBits)]),
      ), (1.6fr, 1fr, auto))
    }),
    think(title: pred.title, {
      par(say(m, nth(inside(pred), "p", 1).x))
      par(text(weight: 600, plain(pf.at(0).label)))
      block(above: 2mm, below: 3mm, [#nbox(w: 26mm) #h(3mm) #hint[#pf.at(0).hint]])
      ask(plain(pf.at(1).label))
      lines(3)
    }),
    yeo[Write a number, and not a word. “A lot more” cannot be wrong, so it cannot teach you anything.],
    tick-line[I wrote my prediction before I asked anyone, and before I opened the mission’s page.])
  pagebreak()

  // ---- 8: three ways ----
  ref-mark("h11-ways")
  step("three-ways")
  let ways = ("Wait", "Replace", "Use both together").map(t => site-card(m, "three-ways", t))
  page-title(above: [Step 3])[#stephead("three-ways")]
  spread(
    told("three-ways", "A large quantum computer would find the period quickly."),
    ..ways.map(w => card(title: [#w.title], {
      par(say(m, nth(inside(w), "p", 1).x))
      ask(plain(inside(w).find(b => b.t == "field").label))
      lines(3)
    })))
  pagebreak()

  // ---- 9: your choice ----
  ref-mark("h11-choose")
  let own = site-find(m, "three-ways", "field", "A fourth way of your own")
  let choice = site-find(m, "three-ways", "radios", "For records that must stay private")
  page-title(above: [Step 3])[#plain(choice.legend)]
  spread(
    choices(choice.options.map(o => [#plain(o)])),
    { ask(plain(own.label)); block(below: 1mm, hint[#own.hint]); lines(2) },
    { ask(lab("three-ways", "Why this one?")); lines(3) },
    { ask(lab("three-ways", "Why not the others?")); lines(3) },
    adi[My mother asked which way costs her nothing. That is the first one.],
    wen(face: "doubtful")[It costs nothing this year. What does it cost later, and who pays then?],
    foot: read-cyb("h11-cyb"))
  pagebreak()

  // ---- 10: a record that cannot be recalled ----
  ref-mark("h11-chain")
  let recall-card = site-card(m, "three-ways", "A record that cannot be recalled")
  let holders = HOLDERS
  page-title(above: [Step 3])[#recall-card.title]
  spread(
    par(say(m, nth(inside(recall-card), "p", 1).x)),
    card(title: [Who can change it?], {
      par[Each of these four holds keys or signatures. Suppose that the algorithm behind them has to be replaced. Write who would have to act, and who decides.]
      v(1mm)
      w-table(([], [Who must act], [Who decides], [Can what was made before be changed?]), holders.len(), (1.2fr, 1fr, 1fr, 1fr), cell: (r, c) => if c == 0 { holders.at(r) } else { none }, h: 15mm)
    }),
    { ask(plain(inside(recall-card).find(b => b.t == "field").label)); lines(4) },
    foot: read-web("h11-web", last: "h11-lost"))
  pagebreak()

  // ---- 11: first, record a message ----
  ref-mark("h11-record")
  step("build-and-break")
  let rec = site-card(m, "build-and-break", "First, record a message", part: "Maths")
  page-title(above: part-no("Maths"))[#rec.title]
  spread(
    [#line-of("build-and-break", "Learn why a key breaks.") Do this page in the first week. You will come back to it weeks later.],
    build(title: "On the site: lock a message", {
      on-site(m.name, "build-and-break", [#text(weight: 700)[On the site: #rec.title] #linebreak() #reword(plain(nth(inside(rec), "p", 1).x), "to type a short message here", "to type a short message into the mission’s page")], size: 20mm)
      block(above: 2mm, below: 3mm, hint[#reword(plain(kind-of(rec, "hint").x), "The page makes", "The mission’s page makes")])
      tick-line[A classmate typed a message while I looked away. #h(2mm) Date: #gap(34mm)]
    }),
    build(title: "By hand: a key in an envelope", {
      par[A classmate chooses two different primes from this row, and tells nobody which two.]
      align(center, stack(dir: ltr, spacing: 1.6mm, ..EV.primes.map(p => box(width: 10mm, height: 8.6mm, radius: 1.5mm, stroke: 0.9pt + edge, fill: white, align(center + horizon, num(p))))))
      par[They multiply the two, and write only the product on the outside of an envelope. That product is N. Inside, they seal the two primes and a short note. The note should be harmless, such as what they ate for lunch.]
      fill-in[N on my envelope: #nbox(w: 22mm) #h(4mm) From (initials): #gap(22mm) #h(4mm) Date: #gap(34mm)]
      par[Keep the envelope shut. You will open it in the part named Break, when you have found both primes yourself.]
    }),
    [Isla is on an exchange from a school in Scotland. She is in Wen and Adi’s class for one term.],
    wen[Isla typed a message into my page while I looked at the ceiling. The page locked it with a key of #F.recorded.bits bits, and threw the private half away.],
    isla(side: "right")[It is only about food. Let us see if you can read it in #num-word(F.recorded.weeks) weeks.])
  pagebreak()

  // ---- 12: check your working ----
  ref-mark("h11-check")
  let chk = site-card(m, "build-and-break", "Check your working", part: "Maths")
  if not plain(nth(inside(chk), "p", 1).x).contains("N = 21 and for N = 15 with a = 14") { panic(m.name + ": the site's tool for checking no longer names the keys of Step 2") }
  let found-row = block(above: 2mm, { set par(leading: 1.2em); [r = #sbox() #h(2mm) h = #sbox() #h(2mm) the highest common factors: #sbox() and #sbox()] })
  page-title(above: part-no("Maths"))[#chk.title]
  spread(
    build(title: "On the site, or with a classmate", {
      on-site(m.name, "build-and-break", [#text(weight: 700)[On the site: #chk.title] #linebreak() #say(m, nth(inside(chk), "p", 1).x)], size: 18mm)
      block(above: 2.4mm, tick-line[My answers for N = #W.turn.n, and for N = #W.minus.n with a = #W.minus.a, agree with the tool or with a classmate’s working.])
    }),
    build(title: [By hand: N = #W.check.n with a = #W.check.a], {
      powers-row(14, h: 7.8mm)
      found-row
    }),
    build(title: [By hand: N = #W.fail33.n, with two choices of a], {
      block(below: 1.6mm)[First with a = #W.fail33.a.]
      powers-row(14, h: 7.8mm)
      found-row
      block(above: 2.4mm, below: 1.6mm)[Then with a = #W.ok33.a.]
      powers-row(14, h: 7.8mm)
      found-row
    }),
    { ask[One choice of a gave the two primes, and the other did not. Look at h each time. What is different?]; lines(2) },
    foot: { read-qua("h11-qua", last: "h11-nothing"); v(1.2mm); read-cyb("h11-lock") })
  pagebreak()

  // ---- 13: how fast does the slow part grow? ----
  ref-mark("h11-grow")
  let grow = site-card(m, "build-and-break", "How fast does the slow part grow?", part: "Maths")
  let L = F.ladder
  let BH = F.byHand
  let site-keys = nth(all-blocks(inside(grow)), "table", 1).rows.slice(1).map(r => plain(r.at(1).x))
  if site-keys != L.map(k => group(k.n)) { panic(m.name + ": the six keys on the site are not the ones that the numbers were worked out for") }
  if BH.first().n != W.check.n { panic(m.name + ": the first key to count by hand should be the one that the page before works") }
  let gq = inside(grow).find(b => b.t == "field")
  page-title(above: part-no("Maths"))[#grow.title]
  spread(
    build(title: "On the site: six keys", {
      on-site(m.name, "build-and-break", [#text(weight: 700)[On the site: #grow.title] #linebreak() #say(m, nth(inside(grow), "p", 1).x) Press the button that counts the multiplications, and copy the counts here.], size: 18mm)
      v(0.6mm)
      w-table(([Key length], [N], [Multiplications], [Times as many as for the key before], [For each extra bit]), L.len(), (auto, auto, 1fr, 1fr, 0.8fr),
        cell: (r, c) => if c == 0 { [#L.at(r).bits bits] } else if c == 1 { text(features: (), group(L.at(r).n)) } else if r == 0 and c >= 3 { align(center, text(fill: quiet)[none]) } else { none }, h: 7.4mm)
      block(above: 1.6mm, hint[Most of these keys are four bits apart, and the last two are two bits apart. For four bits, take the square root of “times as many” twice. For two bits, take it once.])
    }),
    build(title: "By hand: three small keys", {
      par[With no screen, count the powers of #W.check.a up to the first 1 for three small keys. You have the first count from #page-of("activities", "h11-check"). The third is long, so share it with a classmate.]
      w-table(([N], [Bits], [Powers of #W.check.a up to the first 1], [Times as many as for the key before]), BH.len(), (auto, auto, 1fr, 1fr),
        cell: (r, c) => if c == 0 { [#BH.at(r).n = #BH.at(r).p × #BH.at(r).q] } else if c == 1 { [#BH.at(r).bits] } else if r == 0 and c == 3 { align(center, text(fill: quiet)[none]) } else { none }, h: 7.4mm)
    }),
    { ask(plain(gq.label)); lines(3) },
    fill-in[On #page-of("activities", "h11-predict") I predicted #sbox(w: 18mm) times as many for each extra bit. I measured about #sbox(w: 18mm).],
    foot: read-qua("h11-growth"))
  pagebreak()

  // ---- 14: what a quantum computer would measure ----
  ref-mark("h11-measure")
  left-mark("What a quantum computer would measure")
  let meas = site-card(m, "build-and-break", "What a quantum computer would measure", part: "Maths")
  let A = F.arrows
  let MC = F.measured.coins
  let MD = F.measured.die
  if A.r != W.site.r or A.count != 4 or A.Q != 16 or A.peaks != (0, 4, 8, 12) { panic(m.name + ": the arrows on paper are drawn for a period of 4 and a machine of 16 results") }
  if MD.peaks.len() != 6 or MC.peaks.len() != 4 or MC.n != W.site.n or MC.a != W.site.a or MD.n != W.turn.n or MD.a != W.turn.a { panic(m.name + ": the coins and the die stand for four results and six results") }
  let shown = 5
  let tosses = ([two heads], [a head and then a tail], [a tail and then a head], [two tails])
  page-title(above: part-no("Maths"))[#meas.title]
  spread(
    par(say(m, nth(inside(meas), "p", 1).x)),
    build(title: "By hand: four arrows", {
      par[Take N = #W.site.n and a = #W.site.a, whose period is #A.r. Picture a small machine that can give #A.Q results, from 0 to #(A.Q - 1). For each result c it holds #num-word(A.count) arrows, one for each time that the pattern comes round. The first arrow points to the right. Each arrow after it is turned c quarter turns further to the left.]
      par[Draw the arrows for each c. Then add them: put the tail of each arrow on the head of the one before, and measure from the first tail to the last head. The row for c = 1 is done.]
      w-table(([c], ..range(1, A.count + 1).map(i => [Arrow #i]), [Added, head to tail], [Length]), shown, (auto,) + (1fr,) * A.count + (1.5fr, auto),
        cell: (r, c) => if c == 0 { num(r) } else if c <= A.count { align(center, dial(if r == 1 { (c - 1) * r } else if c == 1 { 0 } else { none })) } else if r == 1 and c == A.count + 1 { align(center, chain(range(A.count), unit: 5.4mm)) } else if r == 1 { align(center, num(0)) } else { none }, h: 12mm)
      block(above: 2.4mm, { set par(leading: 1.2em); [The chance of a result goes with the square of its length. So from 0 to #(A.Q - 1), only four results can turn up: #sbox(w: 11mm), #sbox(w: 11mm), #sbox(w: 11mm) and #sbox(w: 11mm).] })
    }),
    build(title: "By hand: two coins", {
      par[Each of the four results is as likely as the others. Toss two coins to get one of them: #tosses.enumerate().map(((i, t)) => [#t for #A.peaks.at(i)]).join(", ", last: " and "). Write c over #A.Q as a fraction in its lowest terms. Try its denominator as the period: does #W.site.a to that power leave 1? If not, try twice the denominator.]
      w-table(([Toss], [c], [c over #A.Q, in lowest terms], [Periods tried], [Found the period?]), 4, (auto, 0.5fr, 1fr, 1fr, 0.8fr), cell: (r, c) => if c == 0 { num(r + 1) } else { none }, h: 7.4mm)
    }))
  pagebreak()

  // ---- 15: from one measurement to the period ----
  ref-mark("h11-measure2")
  let mq = inside(meas).find(b => b.t == "field")
  let faces = MD.peaks.slice(1) + (MD.peaks.first(),)   // faces 1 to 5 are the peaks after the first, and face 6 is the result 0
  let beside = int(calc.round(1 / (1 - MD.onPeaks)))
  page-title(above: part-no("Maths"))[From one measurement to the period]
  spread(
    [The two coins gave you the period for some tosses and not for others. A key with a longer period shows why.],
    build(title: [By hand: a die, for N = #MD.n and a = #MD.a], {
      par[The period is #MD.r, as you found in Step 2. This time the machine can give #MD.Q results, and six of them are likely. Fill in the table. For each c, find the nearest fraction whose denominator is below #MD.n. Try that denominator as the period, and then its multiples.]
      w-table(([Face of the die], [c], [c over #MD.Q], [Nearest fraction], [Periods tried], [Found the period?]), faces.len(), (auto, auto, auto, 1fr, 1fr, 0.9fr),
        cell: (r, c) => if c == 0 { num(r + 1) } else if c == 1 { text(features: (), str(faces.at(r).c)) } else if c == 2 { text(features: (), if faces.at(r).c == 0 { "0" } else { dec3(faces.at(r).c / MD.Q) }) } else { none }, h: 8mm)
      fill-in[Now roll the die ten times. A roll counts when it lands on a row where you found the period. I had the period in #sbox(w: 12mm) of 10 rolls.]
      block(above: 2mm, hint[A die makes the six results equally likely. On the machine they are not, and about one measurement in #num-word(beside) lands beside one of the six.])
    }),
    build(title: "On the site: measure once", {
      on-site(m.name, "build-and-break", [#text(weight: 700)[On the site: #meas.title] #linebreak() Choose N = #MD.n and type #MD.a for a. Press the button that measures once, and read what the page does with the result. Measure until you have the period.], size: 18mm)
      fill-in[It took #sbox(w: 12mm) measurements. #h(3mm) The results were: #gap(60mm)]
    }),
    { ask(plain(mq.label)); lines(3) },
    foot: read-qua("h11-arrows", last: "h11-stands"))
  pagebreak()

  // ---- 16: list every place ----
  ref-mark("h11-kinds")
  left-mark("List every place")
  let inv = build-part("Inventory")
  let inv-heads = all-blocks(inv).filter(b => b.t == "h").map(b => plain(b.x))
  if inv-heads != ("List every place", "The kinds", "My inventory") { panic(m.name + ": the Inventory part of the site has other headings now. Read these pages again.") }
  let kinds = site-card(m, "build-and-break", "The kinds", part: "Inventory")
  let look = all-blocks(inv).find(b => b.t == "details" and plain(b.summary) == "Where to look")
  if look == none { panic(m.name + ": the site no longer says where to look") }
  page-title(above: part-no("Inventory"))[#inv-heads.at(0)]
  spread(
    par(told("build-and-break", "In November 2026, MAS proposed", part: "Inventory")),
    par[#reword(line-of("build-and-break", "On this page, classical means", part: "Inventory"), "On this page", "In this book")],
    card(title: [#kinds.title], {
      site-table(m, nth(all-blocks(inside(kinds)), "table", 1), widths: (auto, auto, 1fr), size: 0.88em)
      block(above: 2mm, hint[#say(m, kind-of(kinds, "hint").x)])
    }),
    card(title: [#plain(look.summary)], {
      set list(spacing: 0.6em)
      set text(size: 0.92em)
      list(..nth(look.b, "ul", 1).i.map(i => say(m, i.x)))
    }),
    boxed[#plain(look.b.find(b => b.t == "p" and b.at("k", default: "") == "hint").x)])
  pagebreak()

  // ---- 17: my inventory ----
  ref-mark("h11-list")
  let inv-rows = rows-of(inv, "irows")
  let inv-labels = row-labels(inv-rows.first())
  if inv-labels != ("What uses cryptography", "Kind", "Algorithm or name, as found", "Years it must stay private", "Who must act", "Where I found this out") { panic(m.name + ": a row of the site's inventory has other boxes now") }
  let picks = all-blocks(inv-rows.first().b).filter(b => b.t == "pick")
  let IR = F.inventory.rows
  let sample = IR.find(r => r.harvest)
  let sample-kind = picks.at(0).options.find(o => o.starts-with("Key exchange: classical"))
  if sample-kind == none or sample.kind != "kx" or not picks.at(1).options.contains(sample.who) { panic(m.name + ": Wen's sample row no longer fits the choices on the site") }
  page-title(above: part-no("Inventory"))[#inv-heads.at(2)]
  spread(
    [Write one row for each place where cryptography protects one of your apps or credentials, or one of the keeper’s records. The mission asks for at least #inv-rows.len() rows. The first row here is one of Wen’s.],
    w-table(inv-labels.map(l => [#l]), inv-rows.len() + 1, (1.3fr, 1.1fr, 1fr, 0.62fr, 0.85fr, 1.1fr), cell: (r, c) => if r == 0 { text(style: "italic", (sample.what, sample-kind, sample.found, str(sample.x), sample.who, sample.where).at(c)) } else { none }, h: 15.4mm, size: 0.8em),
    block(width: 100%, { set text(size: 0.86em); set par(leading: 0.55em)
      [#text(weight: 700)[#inv-labels.at(1):] #picks.at(0).options.join(", "). \ #text(weight: 700)[#inv-labels.at(4):] #picks.at(1).options.join(", ").] }),
    foot: { read-cyb("h11-locks"); v(1.2mm); read-web("h11-home") })
  pagebreak()

  // ---- 18: when to worry ----
  ref-mark("h11-worry")
  let worry = site-card(m, "build-and-break", "When to worry", part: "Plan")
  let wf = all-blocks(inside(worry)).filter(b => b.t == "field").map(f => plain(f.label))
  if wf != ("y, in years", "z, soon", "z, middle", "z, late", "Why I chose these three guesses for z") { panic(m.name + ": the site's card for the sum has other boxes now") }
  // The site works a sum only for a classical key exchange (x + y) and for a classical signature (y alone), and says so
  // in a paragraph. On paper the learner sorts each row first, so the same rule stands beside the table, with the
  // names of the two kinds as the inventory's own page prints them.
  let which = plain(nth(inside(worry), "p", 3).x)
  if not which.starts-with("The sum is for rows where a classical key exchange keeps a secret.") or not which.ends-with("Every other row gets no sum.") { panic(m.name + ": the site no longer says which rows get a sum") }
  let kind-s = picks.at(0).options.find(o => o.starts-with("Key exchange: classical"))
  let kind-p = picks.at(0).options.find(o => o.starts-with("Signature: classical"))
  if kind-s == none or kind-p == none { panic(m.name + ": the site's inventory no longer names a classical key exchange and a classical signature") }
  page-title(above: part-no("Plan"))[#worry.title]
  spread(
    card(title: [Three numbers of years], {
      par(say(m, nth(inside(worry), "p", 1).x))
      set list(spacing: 0.6em)
      list(..nth(inside(worry), "ul", 1).i.map(i => say(m, i.x)))
      par(say(m, nth(inside(worry), "p", 2).x))
    }),
    build(title: "My sums", {
      block(below: 3mm, { set par(leading: 1.2em); [#wf.at(0): #sbox() #h(4mm) #wf.at(1): #sbox() #h(4mm) #wf.at(2): #sbox() #h(4mm) #wf.at(3): #sbox()] })
      block(below: 2.6mm, { set text(size: 0.9em); set par(leading: 0.55em)
        [Sort each row first, by its kind on #page-of("activities", "h11-list"). #linebreak()
         #text(weight: 700)[S] for “#kind-s”: it keeps a secret. Write x and x + y. #linebreak()
         #text(weight: 700)[P] for “#kind-p”: it proves who signed and hides nothing, so x drops out. Write y alone. #linebreak()
         #text(weight: 700)[A line] through every other row, which gets no sum. If it says “#picks.at(0).options.last()”, it gets a question in your plan.] })
      w-table(([Row of my inventory], [S, P or a line], [x], [x + y, or y], [More than z, soon?], [More than z, middle?], [More than z, late?]), inv-rows.len(), (1.25fr, 0.75fr, 0.45fr, 0.7fr, 0.95fr, 0.95fr, 0.95fr), cell: (r, c) => if c == 0 { num(r + 1) } else { none }, h: 7.4mm)
    }),
    hint[#say(m, kind-of(worry, "note").x)],
    { ask(wf.at(4)); lines(3) },
    foot: read-cyb("h11-life"))
  pagebreak()

  // ---- 19: letters that waited ----
  ref-mark("h11-thread")
  let MY = F.mary
  let CS = F.census
  page-title(above: [A visitor’s story])[Letters that waited #MY.waited years]
  spread(
    // The picture is a close-up of four people and a page, so it stands at its own shape with the opening words beside it.
    grid(columns: (110mm, 1fr), column-gutter: 5mm, align: horizon,
      scene("cipher", height: 64.5mm),
      [Isla brought a printout to class. It showed one page of a letter in cipher. Mary, Queen of Scots wrote it while her cousin, Elizabeth I of England, held her captive.]),
    isla[She wrote #MY.letters of these between #MY.from and #MY.to, mostly to the French ambassador in London. They ended up in France’s national library, listed among Italian papers, and nobody knew what they were. In #MY.readIn three people read them: a computer scientist, a pianist and an astrophysicist.],
    adi(face: "surprised")[So her cipher held for #MY.waited years.],
    isla[For most of the letters. But a mole in the embassy was passing copies to Elizabeth’s spymaster in #MY.leaked.at(0) and #MY.leaked.at(1). So #num-word(MY.known) of the #MY.letters reached him at the time, with no codebreaking at all.],
    isla[By #MY.replyYear her letters were being opened, copied and sent on, and the men who read them kept quiet about it. One of them copied a reply of hers and added lines of his own, in her cipher, to ask for names. She was tried that October, and executed the next February.],
    { ask[Three people needed a computer to read the letters, #MY.waited years on. The spymaster had #num-word(MY.known) of them at the time. What did he have that they did not?]; lines(2) },
    { ask[In #MY.replyYear the men who could read her cipher kept quiet. What did their silence gain them?]; lines(2) })
  pagebreak()

  // ---- 20: what the letters change ----
  ref-mark("h11-thread2")
  page-title(above: [A visitor’s story])[What the letters change]
  spread(
    isla[At home people still argue about her. My gran calls her a martyr, and my history teacher calls her a plotter. I am one person from one town. Ask someone else from Scotland, and you may hear a third view.],
    isla[Scotland keeps some things closed on purpose today. What a household writes on its census form stays closed for #CS.years years. The forms of #CS.taken were opened in #CS.opened.],
    adi[That is a promise to #CS.people million people, kept for a century. Who has to keep a promise to my mother for #KA.records.at(0).at(1) years?],
    wen[Ah Ma keeps one thing closed in her own way. Her notebook leaves out one step of the broth. She tells that step in person, and only to family.],
    build(title: "Back to your own work", {
      let qs = (
        [Look at your sums on #page-of("activities", "h11-worry"). For the record that must stay private longest, which guess for z will you plan by: soon, middle or late? Why?],
        [Which rows of your inventory hold a signature? What could someone do who was able to write that signature?],
        [Which of the keeper’s records could a person copy with no codebreaking at all? Who?])
      w-table(([What the letters make me ask], [My answer]), qs.len(), (1fr, 1.25fr), cell: (r, c) => if c == 0 { qs.at(r) } else { none }, h: 19mm, size: 0.9em)
    }),
    { ask[What does your own family or community keep closed? For how long, and who decided?]
      block(below: 1mm, hint[You may leave this empty, keep what you write to yourself, or answer for Wen’s family in the story.])
      lines(2) },
    foot: read-cyb("h11-quiet"))
  pagebreak()

  // ---- 21: a dated plan ----
  ref-mark("h11-plan")
  let plan-heads = all-blocks(build-part("Plan")).filter(b => b.t == "h").map(b => plain(b.x))
  if not plan-heads.contains("A dated plan") { panic(m.name + ": the Plan part of the site no longer has a dated plan") }
  let plan-rows = rows-of(build-part("Plan"), "irows")
  let plan-labels = row-labels(plan-rows.first())
  if plan-labels != ("What will change", "By when", "Who acts", "How we will know that it is done") { panic(m.name + ": a line of the site's plan has other boxes now") }
  let wens-line = ([Move the photographs of the notebook out of the family chat, into one drive that says how it protects them], [#WEN-DATE], [My aunt. I write the steps], [She opens one photograph from the drive. After that, the chat holds none])
  page-title(above: part-no("Plan"))[A dated plan]
  spread(
    par(told("build-and-break", "MAS proposed an order", part: "Plan")),
    [Write the plan for your keeper. The mission asks for at least three lines with dates. The first line here is Wen’s.],
    w-table(plan-labels.map(l => [#l]), 6, (1.6fr, 0.72fr, 0.8fr, 1.3fr), cell: (r, c) => if r == 0 { text(style: "italic", wens-line.at(c)) } else { none }, h: 21mm, size: 0.82em),
    hint[#line-of("build-and-break", "A line can be small.", part: "Plan") #line-of("build-and-break", "A line that moves or deletes a record", part: "Plan")],
    foot: read-cyb("h11-first", last: "h11-both"))
  pagebreak()

  // ---- 22: one question for a provider ----
  ref-mark("h11-provider")
  let prov = site-card(m, "build-and-break", "One question for a provider", part: "Plan")
  let pvf = inside(prov).filter(b => b.t == "field")
  let ends = site-find(m, "build-and-break", "radios", "What happened?", part: "Plan")
  if pvf.len() != 3 or ends.options.len() != 4 { panic(m.name + ": the site's card for the provider has other boxes now") }
  page-title(above: part-no("Plan"))[#prov.title]
  spread(
    boxed[#plain(nth(inside(prov), "p", 1).x)],
    { ask(plain(pvf.at(0).label)); block(below: 1mm, hint[#pvf.at(0).hint]); lines(4) },
    { ask[What happened? Tick one. Each of the four counts.]
      stack(spacing: 2.2mm, ..ends.options.map(o => tick-line(plain(o)))) },
    { ask(plain(pvf.at(1).label)); lines(1) },
    { ask(plain(pvf.at(2).label)); lines(2) },
    wen[Ms Yeo agreed. I asked the maker of our family chat which key exchange protects a photograph on its way, and when they plan to change it.],
    yeo(side: "right")[If you sent yours, write down the day. No reply is a finding too. If you wrote it and did not send it, put a date in your plan to read again what the maker has published.])
  pagebreak()

  // ---- 23: read the message you recorded ----
  ref-mark("h11-read")
  let brk = site-card(m, "build-and-break", "Read the message you recorded", part: "Break")
  let RC = F.recorded
  if RC.read != RC.message or RC.tries.map(t => t.r).sum() != RC.steps { panic(m.name + ": the story's recorded message should be read back whole, in as many multiplications as its tries took") }
  page-title(above: part-no("Break"))[#brk.title]
  spread(
    build(title: "On the site: break the key", {
      on-site(m.name, "build-and-break", [#text(weight: 700)[On the site: #brk.title] #linebreak() #say(m, nth(inside(brk), "p", 1).x) Press the button that breaks the key.], size: 18mm)
      fill-in[The message was: #gap(62mm) #h(3mm) Multiplications: #gap(30mm)]
    }),
    build(title: "By hand: open the envelope", {
      par[Take the envelope from #page-of("activities", "h11-record"). Find the two primes of its N with the four steps of Step 2. Work on your own paper, and keep the paper.]
      block(above: 2mm, { set par(leading: 1.2em); [N = #sbox(w: 18mm) #h(2mm) a = #sbox() #h(2mm) r = #sbox() #h(2mm) h = #sbox() #h(2mm) The two primes: #sbox() and #sbox()] })
      par[Show the two primes to the classmate who sealed the envelope. If they are right, open it.]
      fill-in[The note said: #gap(100mm)]
    }),
    wen[#cap(num-word(RC.weeks)) weeks ago Isla typed her message. Today my page found the period after #group(RC.steps) multiplications, and read it: “#RC.read”.],
    isla(side: "right")[And today is Friday.],
    boxed[#plain(kind-of(brk, "hint").x)],
    { ask(plain(inside(brk).find(b => b.t == "field").label)); lines(3) })
  pagebreak()

  // ---- 24: swap with a classmate ----
  ref-mark("h11-swap")
  let tries = site-find(m, "build-and-break", "radios", "Things to try", part: "Break")
  let report = site-find(m, "build-and-break", "field", "My report on theirs", part: "Break")
  let break-heads = all-blocks(build-part("Break")).filter(b => b.t == "h").map(b => plain(b.x))
  if not break-heads.contains("Swap with a classmate") or not break-heads.contains("Each time you used AI") { panic(m.name + ": the Break part no longer has the swap and the log of AI use") }
  page-title(above: part-no("Break"))[Swap with a classmate]
  spread(
    [#told("build-and-break", "Give your inventory and your plan to a classmate", part: "Break") Your keeper agreed to this in Step 1. Open your book at the inventory, on #page-of("activities", "h11-list"), and at the plan, on #page-of("activities", "h11-plan"). Show those pages only, and check first that they do not say who your keeper is.],
    card(title: [#plain(tries.legend)], { set block(spacing: 2.2mm); for o in tries.options { tick-line[#plain(o)] } }),
    { ask(lab("build-and-break", "What my classmate found in mine", part: "Break")); lines(4) },
    { ask(plain(report.label)); block(below: 1mm, hint[#report.hint]); lines(4) },
    foot: read-cyb("h11-less"))
  pagebreak()

  // ---- 25: what a plan cannot fix, and each use of AI ----
  ref-mark("h11-cannot")
  let cannot = site-card(m, "build-and-break", "What a plan cannot fix", part: "Break")
  let log-heads = ("What I asked the AI", "What I kept", "What I threw away, and why").map(f => lab("build-and-break", f, part: "Break"))
  let wens = ([What is ML-KEM for?], [Its answer that two sides use it to agree on a key. I checked that against NIST’s own page.], [Its list of apps that use it. It gave no source, so I read each app’s own page.])
  page-title(above: part-no("Break"))[#cannot.title]
  spread(
    boxed[#plain(nth(inside(cannot), "p", 1).x)],
    { ask(plain(inside(cannot).find(b => b.t == "field").label)); lines(4) },
    { sub-title(level: 3, bookmarked: false)[Each time you used AI]
      [#line-of("build-and-break", "Write one entry each time you use an AI tool", part: "Break") The first entry is Wen’s.] },
    w-table(log-heads.map(l => [#l]), 4, (1fr, 1fr, 1.1fr), h: 22mm, cell: (r, c) => if r == 0 { text(style: "italic", wens.at(c)) } else { none }),
    hint[If you used no AI tool at all, write that here. It is an answer too.],
    boxed[#reword(first-sentence(line-of("build-and-break", "Break only the key on this page.", part: "Break")), "on this page", "on the mission’s page, and the key on your envelope") Use these skills only where you have permission to test.])
  pagebreak()

  // ---- 26: the twist ----
  ref-mark("h11-twist")
  step("twist")
  page-title(above: [Step 5])[#stephead("twist")]
  spread(
    twist(title: "The twist", par(told("twist", "Something is about to change."))),
    ..("What changed", "What I will keep", "What I will change", "Why").map(f => { ask(lab("twist", f)); lines(3) }),
    block(width: 100%, inset: (x: 3.4mm, y: 2.2mm), radius: R, stroke: (paint: edge, thickness: 0.9pt, dash: (4pt, 3pt)),
      grid(columns: (auto, 1fr), column-gutter: 0.6em, align: (left + horizon, left + horizon), chip("Cybersecurity", size: 0.7em),
        text(size: 0.86em, weight: 600)[When you have answered the twist, read: Cybersecurity textbook, #area-pages("Cybersecurity", "h11-reply"). Your mentor will say when.])))
  pagebreak()

  // ---- 27: one page for the keeper ----
  ref-mark("h11-page")
  step("explain")
  let ex = all-blocks(view(m, "explain"))
  let hs = ex.filter(b => b.t == "h").map(b => plain(b.x))
  if hs != ("One page for the keeper", "Explain it from the mathematics", "Pass it down", "Look again", "What next?") { panic(m.name + ": the parts of Step 6 on the site have changed. Read these pages again.") }
  let aim = line-of("explain", "0 words.")
  if not aim.contains("Aim for under 300.") { panic(m.name + ": the site no longer asks for a page of under 300 words") }
  page-title(above: [Step 6])[#hs.at(0)]
  spread(
    [#reword(line-of("explain", "Write for the keeper you met in Step 1"), "For the made-up keeper", "For the keeper of the story")],
    { ask(lab("explain", "My page")); block(below: 1mm, hint[Aim for under 300 words.]); lines(19) },
    boxed[#line-of("explain", "Say on the page that it comes from a student")])
  pagebreak()

  // ---- 28: the keeper reads it, and the spoken explanation ----
  ref-mark("h11-explain")
  page-title(above: [Step 6])[The keeper reads it]
  spread(
    { ask(lab("explain", "What happened when the keeper read it")); lines(3) },
    { ask(lab("explain", "What I changed afterwards")); lines(2) },
    ibu[You listed the scans that I send. You left out the old phone in the drawer. It holds every one of them.],
    adi(face: "surprised")[Neither of us had thought of the phone. I added a row, and I told her that my first page had been wrong.],
    explain(title: hs.at(1), {
      par(told("explain", "Explain to a friend who is not in this class"))
      set list(spacing: 0.7em)
      list(..ex.find(b => b.t == "ul").i.map(i => [#plain(i.x)]))
    }),
    { ask(lab("explain", "The step that was hardest to explain")); lines(2) },
    { ask(lab("explain", "What I am still unsure of")); lines(2) },
    wl(lab("explain", "I explained it to")))
  pagebreak()

  // ---- 29: pass it down, and look again ----
  ref-mark("h11-again")
  let down = site-find(m, "explain", "field", "Five sentences for a learner in Stage 8")
  let again = site-find(m, "explain", "field", "The date I will check again")
  let next = site-card(m, "explain", "What next?")
  page-title(above: [Step 6])[#hs.at(2)]
  spread(
    { ask(plain(down.label)); lines(7) },
    { sub-title(hs.at(3), level: 3, bookmarked: false)
      par(told("explain", "The facts in this mission will change."))
      fill-in[#plain(again.label): #gap(56mm)]
      block(above: 1.6mm, hint[#again.hint]) },
    wen[Isla and I set the same date. She will check from Scotland, and I will check from here.],
    isla(side: "right")[Then we tell each other what changed, and each of us tells our keeper.],
    keep(title: next.title, { ask(plain(inside(next).find(b => b.t == "field").label)); lines(2) }))
  pagebreak()

  // ---- 30: my evidence ----
  ref-mark("h11-kept")
  let where = ("h11-keeper", "h11-turn", "h11-predict", "h11-grow", "h11-measure2", "h11-read", "h11-list", "h11-plan", "h11-provider", "h11-swap", "h11-cannot", "h11-page", "h11-explain", "h11-again")
  if kept-list.len() != where.len() { panic(m.name + ": the site's list of evidence has changed. Match the pages in book.typ to it.") }
  let level = first-sentence(plain(nth(inside(site-card(m, "mentor", "What to look for")), "p", 1).x))
  page-title[#stephead("evidence")]
  spread(
    kept-keys(),
    keep(title: "Tick each one when it is done", stack(spacing: 2.3mm, ..kept-list.zip(where).map(((words, key)) => grid(columns: (auto, 1fr, auto), column-gutter: 0.6em, align: (left + horizon, left + horizon, right + horizon),
      box(width: 1.3em, height: 1.3em, radius: 0.22em, stroke: 1.1pt + edge, fill: white), words, text(size: 0.8em, weight: 600, fill: quiet, page-of("activities", key)))))),
    trusted[#reword(level, "This mission gives evidence for one thing a learner can be trusted to do by the end of Stage 12: r", "R")],
    { ask[My mentor’s sentence about what they saw:]; lines(2) },
    { ask(lab("evidence", "My sentence back to my mentor")); lines(2) })
}

// =====================================================================================================================
// What the three area textbooks share: the head of a chapter, an idea in the registry's own sentence, and the foot of
// a page. A learner reads these pages after trying the same thing in the Activities book, so each page starts from
// what Wen and Adi found, and names one thing. books/ideas/homes.json lists what each page is the home of.
// =====================================================================================================================
// The head of a chapter: which stage and mission it goes with, and its own name.
#let chapter-title(title) = context block(width: 100%, radius: R + 1.4mm, fill: cc(), stroke: 1.3pt + edge, inset: (x: 7mm, y: 6mm), {
  text(size: 0.6em, weight: 700, tracking: 0.06em, fill: edge, upper[Stage #m.stage #sym.dot.c goes with the mission #m.title])
  v(1.5mm)
  // a chapter is a heading of level 2, under its part
  titled(2, title, par(leading: 0.4em, h-display(1.9em, title, weight: 800)))
})
// One thing that a page teaches, in the sentence that the registry holds for it, and what follows from it.
#let idea-of(key, area, body) = { teach(key, STAGE); idea(idea-name(key), areas: (area,), { par(text(weight: 600, home-of(key).says)); body }) }
// At the foot of a textbook page: what to go back to, or to try next, in the Activities book.
#let now-try(body, first, last: none) = back-to(first, last: last, body: body)
// One finding from the site's notes on why the mission is built this way, by its first words.
#let finding(starts) = {
  let li = nth(inside(site-card(m, "mentor", "Why it is built this way")), "ul", 1).i.find(i => plain(i.x).starts-with(starts))
  if li == none { panic(m.name + ": the site no longer has the finding that starts \"" + starts + "\"") }
  li.x
}
// A finding that a page builds on must still say these things.
#let finding-says(starts, ..needs) = {
  let said = plain(finding(starts))
  for n in needs.pos() { if not said.contains(n) { panic(m.name + ": the finding that starts \"" + starts + "\" no longer says \"" + n + "\"") } }
}
#let yes-no(b) = if b { [yes] } else { [no] }

// Mebi's question on each textbook page. The Solutions book says what to listen for.
#let ASK = (
  oneway: [Adi multiplied in half a minute. What would have to be true for Wen to undo it as quickly?],
  period: [The four steps never ask what the two primes are. What do they ask for instead?],
  nothing: [A try gave nothing. What did it cost you, and what do you know now that you did not know before?],
  growth: [Your prediction was a guess about growth. What did counting give you that the guess could not?],
  arrows: [For c = 1 all four arrows are there, and the chance is still 0. Where did they go?],
  clue: [A machine that is wrong about one time in five, and a check that is never wrong. Which of the two do you have to trust?],
  stands: [The estimates in the table fell year after year. What would you read before you believed any one of them?],
  patient: [Nothing was taken that anyone can see. When did the attack happen?],
  lock: [The owner tells everyone N and e. What must stay true for d to stay private?],
  locks: [A row of your inventory says “AES, 256 bits”. What do you ask next?],
  life: [A message about Friday's dinner, and a scan of a passport. Why do they not need the same care?],
  quiet: [Nobody has said that the lock is broken. Who would say so if it were, and who would not?],
  first: [Two of Wen's rows say “could not find out”. Did the list fail there, or did it work?],
  both: [Two locks, one old and one new. Why keep the old one, when you know that it will break?],
  less: [Ah Ma never wrote one step down. What did that protect, and what did it put at risk?],
  reply: [The reply was polite, and what it said was true. Why was it not enough?],
  web: [A record that nobody can change was the aim in Stage 9. When would you want to change one?],
  shown: [A signature was real when it was made. Later, anyone can make one like it. Is the old one still proof?],
  who: [No owner means that nobody can order the change. Who is responsible if it comes too late?],
  lost: [Adi and Wen each say that a promise is broken. Can both be right?],
  home: [A signature keeps nothing secret, and it still needs protecting. From what?],
)

// =====================================================================================================================
// The Quantum textbook, Part 3: a chapter for this mission. Seven pages, read in three sittings: the first three after
// the learner has worked two keys by hand, the fourth after they have counted the search on six keys, and the last
// three after they have tossed coins and rolled a die for a measurement. The pages on a measurement use a model of
// four arrows. It is a simplification, and books/README.md asks for a physicist to read these pages before print.
// =====================================================================================================================
#let QUA-CHAPTER = "A pattern that breaks a key"
#let quantum() = {
  let EN = F.envelope
  let L = EN.longest                     // the largest key that the row of primes can make
  let G = F.growth
  let REC = F.records
  let A = F.arrows
  let MC = F.measured.coins
  let MD = F.measured.die
  let before = EN.primes.filter(x => x < L.p)
  let divisions = before.len() + 1
  let to-try = (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31).filter(x => x * x <= L.n).len()
  let half-digits = calc.ceil(G.realDigits / 2)
  let big-mults = int(calc.round(half-digits * half-digits / 1000)) * 1000
  if L.p * L.q != L.n or EN.primes.slice(-2) != (L.p, L.q) or to-try != 8 or big-mults != 95000 or str(L.n).len() != 3 { panic(m.name + ": the first Quantum page is written for 19 × 23 = 437 and a key of 617 digits") }

  // ---- the chapter starts: quick one way, slow the other ----
  chapter-mark(QUA-CHAPTER)
  ref-mark("h11-qua")
  secret-mark(m.title, SECRET, "h11-qua", "h11-stands")
  chapter-title(QUA-CHAPTER)
  spread(
    [The public part of an RSA key is a number N, the product of two primes. Whoever finds the two primes can work out the private part of the key. This chapter is about one way to find them, and about what a quantum computer would change.],
    [Adi took #L.p and #L.q, the two largest primes in the row beside your envelope. He multiplied them on paper, and showed Wen only the product: #L.n.],
    adi[Multiplying took me half a minute.],
    wen(face: "doubtful")[Undoing it took me longer. I divided #L.n by #and-list(before) before #L.p went in.],
    [For a number of this size the gap is small. It does not stay small.],
    l-table(([N has], [To multiply the two primes by hand], [To find them again by trying primes]), (
      ([#str(L.n).len() digits, like #L.n], [4 small multiplications], [at most #to-try primes to try]),
      ([#G.realDigits digits, like a key in use today], [about #group(big-mults) small multiplications], [more primes than 1 followed by 300 zeros]),
    ), (1.2fr, 1.3fr, 1.4fr), size: 0.9em, pad: 1.9mm),
    [A small multiplication is one digit times one digit. Trying primes is the slowest way to search. The best way known is on #area-pages("Quantum", "h11-growth") of this book.],
    idea-of("steps/easy-one-way", "Quantum")[The owner of a key multiplies once. An attacker has to undo it. The key protects only while that gap stays far too wide to cross.],
    mebi-asks(ASK.oneway),
    foot: now-try([Your own tables for N = #W.check.n and N = #W.fail33.n], "h11-check"))
  pagebreak()

  // ---- why the four steps work ----
  ref-mark("h11-period")
  page-title[From a period to the two primes]
  let S = W.site
  let three = (W.site, W.turn, W.check)
  if three.any(k => calc.rem(k.half * k.half - 1, k.n) != 0 or k.less * k.more != k.half * k.half - 1 or not k.ok) or calc.rem(S.r, 2) != 0 { panic(m.name + ": the three keys of the page on the period no longer work as it tells") }
  spread(
    [In Step 2 you followed four steps, and they gave you the two primes. Here is why they work, with N = #S.n and a = #S.a.],
    powers-row(S.r, filled: S.powers, mark: calc.quo(S.r, 2), first: [Power of #S.a]),
    list(spacing: 0.85em,
      [The powers of #S.a leave #S.powers.map(str).join(", "), and then the same #num-word(S.r) again. So the period r is #S.r: #num-word(S.r) powers bring the remainder back to 1.],
      [The power half way along leaves h = #S.half. Multiply h by itself and you have the remainder of the last power, which is 1. So h × h − 1 is a multiple of N.],
      [h × h − 1 is always (h − 1) × (h + 1). Here that is #S.less × #S.more.],
      [N is p × q, and N divides that product. Unless one bracket is itself a multiple of N, p divides one bracket and q divides the other. The highest common factor of each bracket with N picks them out.]),
    l-table(([N], [a], [r], [h], [h × h − 1], [(h − 1) × (h + 1)], [Highest common factors with N]), three.map(k => (
      [#k.n], [#k.a], [#k.r], [#k.half], [#(k.half * k.half - 1) = #calc.quo(k.half * k.half - 1, k.n) × #k.n], [#k.less × #k.more], [#k.g1 and #k.g2])),
      (auto, auto, auto, auto, 1.3fr, 1.2fr, 1.5fr), size: 0.9em, pad: 1.9mm),
    [In the last two rows neither bracket is a prime, and that does not matter. The highest common factor of #W.turn.more and #W.turn.n is #W.turn.g2. Finding it needs no factoring: Euclid’s method does it with a few remainders, even for numbers of hundreds of digits.],
    idea-of("proof/a-period-gives-the-factors", "Quantum")[So the whole search comes down to one number, the period. Every other step is quick on an ordinary computer, whatever the size of N.],
    mebi-asks(ASK.period),
    foot: now-try([Your own work on N = #W.turn.n], "h11-turn"))
  pagebreak()

  // ---- when the period gives nothing ----
  ref-mark("h11-nothing")
  page-title[When the period gives nothing]
  let SH = F.share
  let list-or-none(l) = if l.len() == 0 { [none] } else { l.map(str).join(", ") }
  if SH.any(s => s.good * 2 < s.all or s.good + s.odd.len() + s.minus.len() != s.all) or W.odd.why != "odd" or W.minus.why != "minus" or W.fail33.why != "minus" or W.minus.half + 1 != W.minus.n or W.fail33.half + 1 != W.fail33.n { panic(m.name + ": the choices of a no longer fail in the two ways that the Quantum page tells") }
  spread(
    [The four steps do not always end with the two primes. A choice of a can give nothing, in two ways.],
    l-table(([What happens], [An example], [Why it gives nothing]), (
      ([The period is odd.], [N = #W.odd.n and a = #W.odd.a leave #W.odd.powers.map(str).join(", "). So r = #W.odd.r.], [No power is half way along.]),
      ([h is one less than N.], [N = #W.minus.n and a = #W.minus.a give h = #W.minus.half. N = #W.fail33.n and a = #W.fail33.a give h = #W.fail33.half.], [h + 1 is N itself. The two highest common factors are 1 and N.]),
    ), (0.9fr, 1.7fr, 1.4fr), size: 0.9em, at: left + top, pad: 2mm),
    [You met the second way twice. Both times the answer was to choose another a. How often is that needed? Here is every a from 2 to N − 1 that shares no factor with N.],
    l-table(([N], [Choices of a], [Give the two primes], [The period is odd for], [h is N − 1 for]), SH.map(s => ([#s.n], [#s.all], [#s.good], list-or-none(s.odd), list-or-none(s.minus))), (auto, 1fr, 1.2fr, 1.4fr, 1.5fr), size: 0.9em, pad: 1.9mm),
    [For every N that is the product of two different odd primes, at least half of the choices work. So a few tries are enough.],
    recall("evidence/it-says-when-it-fails", STAGE, [A try that gives nothing shows it: the period is odd, or the factors come out as 1 and N. Why does that matter more than how often it happens?]),
    wen[For Adi’s #L.n, the period of 2 is #L.r. I would need #L.r multiplications to get what #num-word(divisions) divisions gave me.],
    adi(face: "surprised")[So for a number that small, the slow way wins.],
    [It does, for every N that fits on paper. The next page asks what happens as N grows.],
    mebi-asks(ASK.nothing),
    foot: now-try([Now count the search on six keys], "h11-grow"))
  pagebreak()

  // ---- how the work grows ----
  ref-mark("h11-growth")
  page-title[How the work grows]
  let LD = F.ladder
  finding-says("Ordinary computers get faster too", "2,048-bit keys are not affected", "1,024-bit keys are within reach", "number field sieve")
  spread(
    [You counted the multiplications that the search for a period needs, for six keys. Your counts should agree with these.],
    l-table(([Bits in N], [N], [Multiplications to find the period], [Times the row above]), LD.map(k => ([#k.bits], [#group(k.n)], [#group(k.r)], if k.times == none { [] } else { [#k.times] })), (0.7fr, 1fr, 1.6fr, 1fr), size: 0.9em, pad: 1.3mm),
    [From the first row to the last, each extra bit multiplied the work by about #dec2(G.perBit). At that rate a key of #group(G.realBits) bits would need a number of multiplications that has about #G.stepsDigits digits. An ordinary computer can do better with a method called the number field sieve. These are its records.],
    l-table(([Number], [Digits], [Bits], [Factored], [Computing used]), (
      ([#REC.rsa250.name], [#REC.rsa250.digits], [#REC.rsa250.bits], [#REC.rsa250.when], [about #group(REC.rsa250.coreYears) core-years]),
      ([#REC.rsa260.name], [#REC.rsa260.digits], [#REC.rsa260.bits], [#REC.rsa260.when], [about #REC.rsa260.gpuYears GPU-years]),
      ([#REC.rsa896.name], [#REC.rsa896.digits], [#REC.rsa896.bits], [#REC.rsa896.when], [about #REC.rsa896.gpuYears GPU-years]),
      ([A key in use today], [#G.realDigits], [#group(G.realBits)], [not factored], []),
    ), (1.3fr, 0.6fr, 0.6fr, 1.4fr, 1.5fr), size: 0.9em, pad: 1.3mm),
    [A core-year is one processor core working for a year. A GPU-year is one graphics processor working for a year. The two authors of 2026 write that keys of #group(REC.real) bits are not affected, and that keys of #group(REC.small) bits are within reach of an organisation with a data centre.],
    recall("proof/check-it-yourself", STAGE, [The post about #REC.rsa896.name gives two primes of #REC.rsa896.pDigits digits each. How would you check its claim without trusting its author?]),
    idea-of("steps/growth-decides", "Quantum")[On a small key every method looks quick. Read the row for #group(G.realBits) bits. For every method that an ordinary computer can run, that row is out of reach today.],
    mebi-asks(ASK.growth),
    foot: now-try([Your own counts, and your prediction], "h11-grow"))
  pagebreak()

  // ---- arrows that add ----
  ref-mark("h11-arrows")
  page-title[Arrows that add]
  let turns(c) = range(A.count).map(j => calc.rem(A.results.at(c).quarter * j, 4))
  let per = A.Q * A.count
  let len(c) = int(calc.round(calc.sqrt(A.results.at(c).chance * per)))
  let apart = A.peaks.at(1) - A.peaks.at(0)
  if A.results.any(r => r.chance != 0 and r.chance * A.peaks.len() != 1) or calc.quo(A.Q, apart) != A.r or len(0) != A.count or MC.r != A.r { panic(m.name + ": the arrows no longer add up as the Quantum page tells") }
  spread(
    [A quantum computer does not step through the powers one at a time. It holds many of them in one state, called a superposition. What it gives when it is measured depends on how the parts of that state add up. Your four arrows are a picture of that adding.],
    [Take N = #W.site.n and a = #W.site.a again. The small machine holds the first #A.Q powers of #W.site.a at once. Their remainders repeat with period #A.r, so #num-word(A.count) powers share each remainder. Each of the #num-word(A.count) gives one arrow to every result c, turned c quarter turns further than the one before.],
    l-table(([Result c], [The #num-word(A.count) arrows], [Added head to tail], [Length], [Chance]), range(5).map(c => (
      [#c], turns(c).map(q => dial(q, size: 7.4mm)).join(h(1.2mm)), chain(turns(c), unit: 4.6mm), [#len(c)], if len(c) == 0 { [0] } else { [#(len(c) * len(c)) in #per] })),
      (auto, 1.6fr, 1.3fr, auto, 0.9fr), size: 0.9em, pad: 1.5mm),
    [The chance of a result is the square of the length, divided by #per. That is #A.Q results times #num-word(A.count) arrows, and it makes the chances of all #A.Q results add up to 1. Only #and-list(A.peaks) have any chance, and each has 1 in #A.peaks.len().],
    bars(A.results.map(r => ([#r.c], r.chance)), height: 11mm),
    [The likely results are #apart apart, and #A.Q divided by #apart is #A.r, the period. The machine has not worked the period out as a number. It has made a pattern in which the period shows. On the mission’s page the machine has #MC.Q results for the same key, and the likely ones are #and-list(MC.peaks.map(p => p.c)).],
    [The arrows are a picture. In the theory each arrow is a number called an amplitude, and adding amplitudes and squaring the result is how the theory gives a chance.],
    idea-of("models/arrows-add-or-cancel", "Quantum")[An ordinary computer can copy this only by keeping track of every arrow. For #A.Q results that is easy. For a real key there are far too many arrows to store.],
    mebi-asks(ASK.arrows),
    foot: now-try([Your own arrows for c = 0 to 4], "h11-measure"))
  pagebreak()

  // ---- a clue, then a check ----
  ref-mark("h11-clue")
  page-title[A clue, then a check]
  let other = 1 - MD.onPeaks
  let tried(p) = if p.tried.len() == 0 { [none] } else { p.tried.map(str).join(", then ") }
  let part(p) = if p.frac.at(0) == 0 { [0] } else { frac(p.frac) }
  if MC.peaks.len() - MC.good != 1 or int(calc.round(1 / (1 - MD.chance))) != 5 or MC.peaks.at(2).tried != (2, 4) or MD.peaks.len() != 6 { panic(m.name + ": the coins and the die no longer give the period as the Quantum page tells") }
  spread(
    [A measurement gives one number c, and c is not the period. It is a clue. For N = #MC.n the small machine’s likely results are #and-list(A.peaks), and your two coins chose among them.],
    l-table(([Result c], [c over #A.Q, in lowest terms], [Periods to try], [Found?]), MC.peaks.enumerate().map(((i, p)) => ([#A.peaks.at(i)], part(p), tried(p), yes-no(p.ok))), (0.8fr, 1.5fr, 1.2fr, 0.7fr), size: 0.9em, pad: 1.6mm),
    [The denominator is the clue. An ordinary computer checks it at once: does that power of #MC.a leave 1? For c = #A.peaks.at(2) the clue is 2, which fails the check, and its double passes. So one measurement finds the period #MC.good times in #MC.peaks.len(). Two measurements both fail only 1 time in #calc.pow(MC.peaks.len(), 2).],
    [N = #MD.n with a = #MD.a is nearer to a real case. Its period is #MD.r, and #MD.Q results cannot be shared into #MD.r equal parts. So the likely results sit beside the sixths of #MD.Q, and not on them.],
    l-table(([Result c], ..MD.peaks.map(p => [#p.c]), [any other]), (
      ([Chance], ..MD.peaks.map(p => [#dec1(p.chance * 100)%]), [#dec1(other * 100)% in all]),
      ([c over #MD.Q is near], ..MD.peaks.map(part), []),
    ), (1.7fr,) + (1fr,) * MD.peaks.len() + (1.4fr,), size: 0.84em, pad: 1.4mm),
    [Here one measurement gives the period with a chance of about #pc(pct(MD.chance)). Your die made the six results equally likely and left the others out, so your count will differ a little.],
    recall("chance/rough-range", STAGE, [You rolled ten times. What range goes with your count?]),
    idea-of("chance/a-clue-not-an-answer", "Quantum")[The quantum computer proves nothing. It offers a clue, and the ordinary computer that checks the clue makes the answer certain.],
    mebi-asks(ASK.clue),
    foot: now-try([Your own tosses and rolls], "h11-measure", last: "h11-measure2"))
  pagebreak()

  // ---- what an estimate assumes ----
  ref-mark("h11-stands")
  page-title[What an estimate assumes]
  let EST = F.estimates
  finding-says("The estimates keep falling", "one kind of error almost never happens", "a machine that has not been built", "is " + str(REC.shor.n) + ", in " + str(REC.shor.year))
  if not plain(kind-of(site-card(m, "build-and-break", "What a quantum computer would measure", part: "Maths"), "note").x).contains("It shows nothing about speed.") { panic(m.name + ": the site's note on the simulated measurement no longer says that it shows nothing about speed") }
  spread(
    [The mission’s page is an ordinary computer. It found the period the slow way before it drew the chances, so it shows nothing about speed. For a machine that could break a real key, there are only estimates.],
    l-table(([Year], [By], [Qubits to break a key of #group(G.realBits) bits], [Time]), EST.map(e => ([#e.year], [#e.who], [#e.qubits], [#e.time])), (0.6fr, 1.4fr, 2fr, 1.4fr), size: 0.9em, at: left + top, pad: 1.5mm),
    [A qubit is the part of a quantum computer that holds one unit of its state. Real qubits make errors, so many of them have to work together as one reliable qubit. The estimates count the real ones.],
    [Each row is a calculation on paper. The rows assume different things: how often a qubit makes an error, how the errors are corrected, and what the qubits are made of. The last row assumes that one kind of error almost never happens.],
    [On a real machine, the largest number reliably factored in this way is #REC.shor.n, in #REC.shor.year.],
    adi(face: "doubtful")[The estimates fall, and the machines stay small. Which do I plan by?],
    yeo[By neither alone. Write down what each assumes, and when you read it.],
    recall("evidence/a-number-belongs-to-its-test", STAGE, [Each row gives one number of qubits. What does each number belong to?]),
    idea-of("evidence/what-an-estimate-assumes", "Quantum")[A lower estimate tells you about a method. It does not tell you that a machine exists.],
    mebi-asks(ASK.stands),
    foot: now-try([Now make the keeper’s inventory], "h11-kinds", last: "h11-list"))
}

// =====================================================================================================================
// The Cybersecurity textbook, Part 3: a chapter for this mission. Nine pages, read in seven sittings as the Activities
// book sends the learner here. The first eight come before the twist and never use its words. The ninth is the story's
// own twist, a reply from a provider, and the learner reads it after writing their own.
// =====================================================================================================================
#let CYB-CHAPTER = "The patient attacker"
#let cybersecurity() = {
  let INV = F.inventory
  let rows = INV.rows
  let MO = F.mosca
  let T = F.toy
  let RC = F.recorded
  let REC = F.records
  let MY = F.mary
  let KW = F.keepers.wen

  // ---- the chapter starts: an attacker who copies and waits ----
  chapter-mark(CYB-CHAPTER)
  ref-mark("h11-cyb")
  secret-mark(m.title, SECRET, "h11-cyb", "h11-less")
  chapter-title(CYB-CHAPTER)
  finding-says("The old algorithms have end dates", "deprecated after 2030", "disallowed after 2035", "harvest now, decrypt later")
  spread(
    [In Part 1 an attacker planted a line in a set of notes. In Part 2 the attacker was the person who ran the draw. The attacker of this chapter changes nothing and breaks nothing. They copy data as it passes, and they wait.],
    [Your data crosses networks that you do not control: a shop’s Wi-Fi, a cable under the sea, the servers of several companies. Encryption is what makes that safe. Today a copy of locked data cannot be read.],
    l-table(([When], [What the attacker does], [What the keeper can see]), (
      ([Today], [Copies the locked data as it passes, and stores the copy.], [Nothing.]),
      ([For years], [Keeps the copy, and waits.], [Nothing.]),
      ([When the lock can be opened], [Reads the copy.], [Nothing, unless what was read is used.]),
    ), (1fr, 1.6fr, 1.4fr), size: 0.9em, at: left + top, pad: 1.8mm),
    par(say(m, finding("The old algorithms have end dates"))),
    [A new lock protects what is sent from then on. The copy keeps its old lock.],
    recall("adversaries/think-like-the-attacker", STAGE, [This attacker cannot read the data today. Why take it all the same?]),
    idea-of("adversaries/copy-now-read-later", "Cybersecurity")[So the day that matters is not the day on which the lock breaks. It is the day on which the data was sent.],
    mebi-asks(ASK.patient),
    foot: now-try([Your own answer on the three ways], "h11-ways", last: "h11-choose"))
  pagebreak()

  // ---- a lock with two keys ----
  ref-mark("h11-lock")
  page-title[A lock with two keys]
  let (c1, c2, c4) = T.squares
  if T.p * T.q != T.n or (T.p - 1) * (T.q - 1) != T.phi or calc.rem(T.e * T.d, T.phi) != 1 or calc.rem(T.cube, T.n) != T.c or c1 != T.c or calc.rem(c1 * c1, T.n) != c2 or calc.rem(c2 * c2, T.n) != c4 or c4 * c2 * c1 != T.product or calc.rem(T.product, T.n) != T.back or T.back != T.m or T.d != 7 or T.cube != calc.pow(T.m, T.e) { panic(m.name + ": the small key of the Cybersecurity page no longer locks and unlocks as the page tells") }
  spread(
    [Isla’s message was locked with a public key. Here is such a key, small enough for paper: N = #T.n and e = #T.e. Everyone may know these two numbers. A third number, d = #T.d, is private. Only the owner of the key knows it.],
    l-table(([To], [Work out], [The sum], [Divided by #T.n, it leaves]), (
      ([lock the number #T.m], [#T.m to the power #T.e], [#T.m × #T.m × #T.m = #T.cube], [#T.c]),
      ([unlock #T.c], [#T.c to the power 2], [#c1 × #c1 = #(c1 * c1)], [#c2]),
      ([], [#T.c to the power 4], [#c2 × #c2 = #(c2 * c2)], [#c4]),
      ([], [#T.c to the power #T.d, from the powers 4, 2 and 1], [#c4 × #c2 × #c1 = #group(T.product)], [#T.back]),
    ), (1fr, 1.7fr, 1.4fr, 1.1fr), size: 0.9em, pad: 1.8mm),
    [Anyone can lock with N and e. Only d unlocks. Where does d come from? From the two primes of N. N is #T.p × #T.q, and (#T.p − 1) × (#T.q − 1) = #T.phi. The owner chose d so that e × d leaves 1 when it is divided by #T.phi: #T.e × #T.d = #(T.e * T.d). So whoever can factor N can work out d, and open the lock.],
    wen(face: "thinking")[So Isla’s message is private only while nobody can factor the N on my page.],
    yeo(side: "right")[That N has #RC.bits bits. A key in use has #group(REC.real). Count how the work grows before you say what is safe.],
    [In use, a key like this locks only a short secret key, and a faster cipher such as AES locks the data with that secret key. Real systems also add random padding before they lock, which this page leaves out.],
    recall("adversaries/guess-in-private", STAGE, [A public key is published too. What can an attacker do with it in private, and for how long?]),
    mebi-asks(ASK.lock),
    foot: now-try([Now count how the search grows], "h11-grow"))
  pagebreak()

  // ---- which lock guards the key? ----
  ref-mark("h11-locks")
  page-title[Which lock guards the key?]
  let (web-row, files-row, mail-row) = (rows.at(1), rows.at(2), rows.at(3))
  if web-row.kind != "kxpq" or files-row.kind != "sym" or mail-row.kind != "kx" or not files-row.says.contains("how its key is agreed or wrapped") or web-row.found != "X25519MLKEM768" or not files-row.found.starts-with("AES") { panic(m.name + ": three rows of the sample inventory are no longer the drive's website, its files and the email") }
  spread(
    [Three rows of Wen’s inventory are about two things: the cloud drive, and her aunt’s email.],
    l-table(([What], [As Wen found it], [Where she found it]), (web-row, files-row, mail-row).map(r => ([#r.what], [#r.found], [#r.where])), (1.6fr, 1fr, 1.3fr), size: 0.9em, pad: 1.8mm),
    wen[The drive’s own page told me about AES. I had to open the browser’s developer tools to see the key exchange.],
    [AES is a symmetric cipher: one secret key locks and unlocks. A large quantum computer would weaken it and not break it. But two sides that have never met must first agree on that secret key, and they do it with a key exchange. A copy of the whole conversation holds both parts: the key exchange, and the data that AES locked.],
    l-table(([The data is locked with], [Its key is agreed with], [A copy that is made today]), (
      ([AES], [RSA or an elliptic curve], [can be read once the key exchange is broken]),
      ([AES], [a hybrid, such as #web-row.found], [stays locked, as far as anyone knows]),
      ([AES], [a password that two people agreed in person], [is as strong as the password]),
    ), (1fr, 1.5fr, 1.6fr), size: 0.9em, pad: 1.8mm),
    [#web-row.found is a hybrid. X25519 is an elliptic curve, and ML-KEM is one of the new standards. An attacker has to break both.],
    recall("proof/show-the-source", STAGE, [Your inventory has a column for where you found each answer. Who is that column for?]),
    idea-of("evidence/which-lock-guards-the-key", "Cybersecurity")[So a row of an inventory needs both names: the lock on the data, and the lock on its key. With one name it is half a row.],
    mebi-asks(ASK.locks),
    foot: now-try([Your own inventory], "h11-list"))
  pagebreak()

  // ---- how long must it stay private? ----
  ref-mark("h11-life")
  page-title[How long must it stay private?]
  let all3 = MO.records.filter(r => r.n == MO.zs.len()).len()
  let soon-only = MO.records.filter(r => r.worry == (true, false, false))
  if MO.records.len() != 6 or all3 != 4 or MO.dinner.n != 0 or MO.y != INV.y or MO.zs != INV.zs or soon-only.len() != 1 or not soon-only.first().what.contains("accounts") or MO.records.filter(r => r.n == 3).any(r => r.x < 30) { panic(m.name + ": the sums of years no longer come out as the Cybersecurity page tells") }
  let mosca-card = site-card(m, "build-and-break", "When to worry", part: "Plan")
  if not plain(nth(inside(mosca-card), "p", 2).x).starts-with("If x + y is more than z, a copy made today could be read while the secret still matters") { panic(m.name + ": the site no longer states the sum of years in these words") }
  spread(
    [The sum on your page uses three numbers of years. x is how long the secret must stay private. y is how long it takes to change the system. z is how long until a quantum computer can break the key. If x + y is more than z, a copy made today could be read while the secret still matters.],
    [Nobody knows z. Wen and Adi wrote y = #MO.y, and guessed z three times: #and-list(MO.zs) years, for #INV.guesses.soon, #INV.guesses.middle and #INV.guesses.late. Here are the records of their two keepers, and one message more, as if each were sent under a classical key exchange.],
    l-table(([The record], [x], [x + y], ..MO.zs.map(z => [More than #z?])),
      MO.records.map(r => ([#r.what], [#r.x], [#r.total], ..r.worry.map(yes-no))) + (([A message about Friday’s dinner], [#MO.dinner.x], [#MO.dinner.total], ..MO.zs.map(z => yes-no(MO.dinner.total > z))),),
      (2.6fr, 0.4fr, 0.6fr, 1fr, 1fr, 1fr), size: 0.9em, pad: 1.6mm),
    [#cap(num-word(all3)) of the six records are at risk under all three guesses. So for a record that must stay private for 30 years or more, the answer does not wait for a good guess of z. The stall’s accounts are at risk only under the soonest guess, and the message about dinner under none. At risk means that a copy could be read in time to matter. It does not mean that anyone has made a copy.],
    recall("value/worth-depends-on-who", STAGE, [Who would still want Ah Ma’s recipes in 30 years? Who would want the accounts of #INV.year?]),
    idea-of("value/a-secret-has-a-lifetime", "Cybersecurity")[So sort the records by x first. The long-lived ones lead the plan, whatever anyone believes about quantum computers.],
    mebi-asks(ASK.life),
    foot: now-try([Your own sums], "h11-worry"))
  pagebreak()

  // ---- the break stays quiet ----
  ref-mark("h11-quiet")
  page-title[The break stays quiet]
  spread(
    [Isla’s letters show two ways to read a cipher. In #MY.readIn three people read #MY.letters of the letters, and published their work. In #MY.replyYear the men who could read her letters told nobody. They let the letters go on, and read each one.],
    [An attacker who can open a lock gains by silence. Once the owner knows, the owner changes the lock.],
    [Researchers work the other way. The records on #area-pages("Quantum", "h11-growth") of the Quantum textbook were published with their two primes, so that anyone can check them. So what you can see tells you about public work only.],
    l-table(([What you can see], [What it tells you]), (
      ([A published record, with the two primes], [How far public methods reached on ordinary computers, on that day.]),
      ([A published estimate], [What a method would need, if its assumptions hold.]),
      ([No report of a break], [Little. Whoever could read your data would have no reason to say so.]),
    ), (1fr, 1.7fr), size: 0.9em, at: left + top, pad: 1.8mm),
    [So the standards do not wait for a break. They set dates. NIST’s report marks the old algorithms as disallowed after 2035.],
    wen(face: "thinking")[I do not know z, and I may never be told. So for the photographs I planned by my soonest guess.],
    idea-of("adversaries/the-break-stays-quiet", "Cybersecurity")[A plan that waits for an announcement waits for the one thing that an attacker will not give.],
    mebi-asks(ASK.quiet),
    foot: now-try([Now write the keeper’s plan, with dates], "h11-plan"))
  pagebreak()

  // ---- list before you plan ----
  ref-mark("h11-first")
  page-title[List before you plan]
  finding-says("Singapore is asking for an inventory first", "an inventory of cryptographic assets", "31 December 2027")
  let count(..kinds) = rows.filter(r => kinds.pos().contains(r.kind)).len()
  let by-provider = rows.filter(r => r.who == "The provider").len()
  if rows.len() != 8 or count("kx") != 1 or count("sig") != 1 or count("unknown") != INV.unknown or count("unknown") != 2 or count("kxpq", "sym", "hash") != 4 or by-provider != 6 or rows.first().kind != "unknown" { panic(m.name + ": the eight rows of the sample inventory no longer count as the Cybersecurity page tells") }
  spread(
    par(say(m, finding("Singapore is asking for an inventory first"))),
    [The order matters: the list comes before the plan. Here is what the #num-word(rows.len()) rows of Wen’s inventory say, and what follows from each.],
    l-table(([What the rows say], [Rows], [What follows in the plan]), (
      ([A classical key exchange guards the key.], [#count("kx")], [Change it first, or send less through it. A copy that is made today can be read later.]),
      ([A classical signature.], [#count("sig")], [Replace it before it can be forged. See #area-pages("Web3", "h11-home") of the Web3 textbook.]),
      ([“I could not find out.”], [#count("unknown")], [Ask the provider, and write down the day.]),
      ([No attack is known, or the lock is only weakened.], [#count("kxpq", "sym", "hash")], [Check the lock on its key, and look again on a set date.]),
    ), (1.5fr, 0.5fr, 2.2fr), size: 0.9em, at: left + top, pad: 1.8mm),
    [In #num-word(by-provider) of the #num-word(rows.len()) rows only the provider can change the lock. So much of a keeper’s plan is a list of questions, and of choices about which service to use.],
    wen[Before the list, my plan was one line: change the chat app. After it, the chat app was a question. My first dated line was about the photographs.],
    idea-of("evidence/list-before-you-plan", "Cybersecurity")[A plan that is made without the list fixes what its writer happened to think of. The rows that say “could not find out” belong to the list, and they turn into questions.],
    mebi-asks(ASK.first),
    foot: now-try([Your own plan], "h11-plan"))
  pagebreak()

  // ---- no attack is known ----
  ref-mark("h11-both")
  page-title[“No attack is known”]
  finding-says("New algorithms can fail too", "SIKE", "fourth round", "a single ordinary processor core")
  finding-says("Hybrid designs are in use", "PQ3", "Signal", "ML-KEM")
  let kinds = nth(all-blocks(inside(site-card(m, "build-and-break", "The kinds", part: "Inventory"))), "table", 1)
  if kinds.rows.flatten().filter(c => plain(c.x) == "No attack is known.").len() != 2 { panic(m.name + ": the site's table of kinds no longer says “No attack is known.” for the two new kinds") }
  spread(
    [The table of kinds on your inventory page says “No attack is known” for the new algorithms. Those four words are the most that anyone can say of a lock.],
    par(say(m, finding("New algorithms can fail too"))),
    [SIKE had come through three rounds of a public selection. The attack that broke it needed no quantum computer. RSA differs in one way: it has been attacked in public since 1977, and the best attack on a key of #group(REC.real) bits is still far too slow.],
    par(say(m, finding("Hybrid designs are in use"))),
    l-table(([The key is agreed with], [To read a copy today, an attacker must break], [With a large quantum computer, they must still break]), (
      ([an elliptic curve only], [the curve], [nothing]),
      ([a new algorithm only], [the new algorithm], [the new algorithm]),
      ([both, as a hybrid], [both], [the new algorithm]),
    ), (1fr, 1.5fr, 1.6fr), size: 0.9em, pad: 1.8mm),
    recall("evidence/check-is-not-proof", STAGE, [SIKE passed every check for years. What had the checks shown?]),
    idea-of("evidence/no-known-attack", "Cybersecurity")[Nobody has proved that a lock of this kind cannot be broken. So careful designs do not rest on one lock, and careful plans carry a date to look again.],
    mebi-asks(ASK.both),
    foot: now-try([Your own plan], "h11-plan"))
  pagebreak()

  // ---- keep less ----
  ref-mark("h11-less")
  page-title[Keep less]
  let tries = site-find(m, "build-and-break", "radios", "Things to try", part: "Break")
  let less = tries.options.map(plain).find(o => o.contains("keep less"))
  if less == none { panic(m.name + ": the site's things to try no longer ask for a row where the better answer is to keep less") }
  let pay = KW.records.at(2)
  if not pay.at(0).contains("pay records") or pay.at(1) != 40 { panic(m.name + ": Wen's keeper no longer keeps pay records for 40 years") }
  spread(
    [One of the things to try in the swap was this: “#less” Adi read Wen’s inventory and her plan, as her aunt had agreed in Step 1. He found two such rows in hers, and then one in his own.],
    adi[Your aunt said #pay.at(1) years for the helpers’ pay records. Does she have to keep them for that long?],
    wen(face: "surprised")[I wrote down her number. I never asked where it came from.],
    l-table(([The record], [Kept now], [Kept less]), (
      ([Photographs of the recipe notebook], [In the family chat and on a cloud drive], [On one drive, and out of the chat]),
      ([The helpers’ pay records and identity numbers], [All of them, for #pay.at(1) years], [Only for as long as the rules for employers ask. Find out what they ask.]),
      ([Scans of identity cards and passports], [In every email that carried one], [Deleted from the sent mail once the form is done]),
    ), (1.3fr, 1.2fr, 1.6fr), size: 0.9em, at: left + top, pad: 1.8mm),
    [Keeping less needs no new algorithm, and it does not wait for a provider. It also answers a plainer attacker: a person who simply opens the folder.],
    recall("evidence/tests-and-a-review", STAGE, [Adi found what Wen had missed. Why could she not find it herself?]),
    [Deleting has a cost too: what is gone cannot be looked up. Ah Ma’s unwritten step is the one part of the recipe that no copy holds, and the one part that can be lost.],
    idea-of("value/keep-less", "Cybersecurity")[Weigh the cost of losing a record against x, the years for which it would have to be guarded.],
    mebi-asks(ASK.less),
    foot: now-try([Now ask what your plan cannot fix], "h11-cannot"))
  pagebreak()

  // ---- the story's twist: a reply from the provider ----
  ref-mark("h11-reply")
  page-title(above: [After your own twist])[A reply from the provider]
  let twist-labels = ("What changed", "What I will keep", "What I will change", "Why").map(l => lab("twist", l))
  let chat-row = rows.first()
  if not chat-row.what.contains("family chat") { panic(m.name + ": the first row of the sample inventory is no longer the family chat") }
  let mentor-twist = plain(nth(inside(site-card(m, "mentor", "The twist")), "ul", 1).i.first().x)
  if not mentor-twist.contains("AES-256") or not mentor-twist.contains("how is the AES key agreed or wrapped") { panic(m.name + ": the first twist in the site's notes is no longer the reply about AES-256") }
  spread(
    [Wen had asked the maker of the family chat one question: which key exchange protects a photograph on its way, and when will it change? Nine days later a reply came.],
    card(title: [The reply], { par[Thank you for writing to us. Everything in our app is encrypted with AES-256, so there is nothing that you need to do.]; made-up[The reply is made up for this story.] }),
    aunt[That settles it. The photographs can stay where they are.],
    wen(face: "doubtful", side: "right")[It answers a question that I did not ask. I asked about the key exchange.],
    [Wen went back to #area-pages("Cybersecurity", "h11-locks") of this book, and then wrote her four answers.],
    l-table(([The mission asks], [Wen wrote]), (
      ([#twist-labels.at(0)], [A reply came. It names the lock on the data, and not the lock on its key.]),
      ([#twist-labels.at(1)], [The row stays “could not find out”. The photographs still move by #WEN-DATE.]),
      ([#twist-labels.at(2)], [I add the reply to the row, with its date and what it left out.]),
      ([#twist-labels.at(3)], [A copy that is made today is as safe as the key exchange, and the reply says nothing about that.]),
    ), (1fr, 2.6fr), size: 0.9em, at: left + top, pad: 1.8mm),
    aunt[So they told us what they do. They did not tell us what we asked.],
    mebi-asks(ASK.reply),
    foot: now-try([Your own twist], "h11-twist"))
}

// =====================================================================================================================
// The Web3 textbook, Part 3: a chapter for this mission. Five pages. The first four are read after the learner has said
// who could change four things that hold keys or signatures, and the fifth after the inventory. The pages tell what two
// proposals for Bitcoin say, from the proposals themselves as book.facts.js records them. They take no side, and they
// say nothing about buying, selling or holding coins.
// =====================================================================================================================
#let WEB-CHAPTER = "A record that cannot be recalled"
// The day on which book.facts.js recorded the state of the two proposals, as bips.dev showed them.
#let CHECKED-CHAIN = "29 December 2026"
#let web3() = {
  let CH = F.chain
  let INV = F.inventory
  let sig = INV.rows.at(4)
  let REC = F.records
  if CH.hide.name != "BIP 360" or CH.sunset.name != "BIP 361" or CH.hide.status != "Draft" or CH.sunset.status != "Draft" { panic(m.name + ": the two proposals are no longer the drafts that the Web3 pages tell of") }
  finding-says("Public blockchains have begun to plan", "hides the public key until coins are spent", "It adds no new signature", "BIP 360")

  // ---- the chapter starts: what nobody can change, nobody can take back ----
  chapter-mark(WEB-CHAPTER)
  ref-mark("h11-web")
  secret-mark(m.title, SECRET, "h11-web", "h11-home")
  chapter-title(WEB-CHAPTER)
  let answers = HELD
  if HOLDERS.len() != answers.len() { panic(m.name + ": the Web3 page answers for four things that hold keys") }
  spread(
    [In Stage 9 a public record was the answer to an organiser who might cheat. Many people held a copy, so nobody could change it. A public blockchain is a record of that kind, held by many computers that no one person controls.],
    recall("proof/a-public-record", STAGE, [That was the strength of a public record. What could the same thing cost?]),
    [What nobody can change, nobody can take back. A blockchain keeps every transaction for good, with its signature, and with every public key that has been shown.],
    [On your page you said who could change four things that hold keys or signatures. Here is what Wen and Adi wrote.],
    l-table(([], [Who must act], [Who decides], [Can what was made before be changed?]), HOLDERS.enumerate().map(((i, h)) => (text(weight: 600, h), ..answers.at(i))), (1.3fr, 1fr, 0.9fr, 1.3fr), size: 0.9em, at: left + top, pad: 1.9mm),
    [Read down the last column. The further a record is from having one owner, the less of its past can be changed.],
    mebi-asks(ASK.web),
    foot: now-try([Your own answers], "h11-chain"))
  pagebreak()

  // ---- a signature can expire ----
  ref-mark("h11-shown")
  page-title[A signature can expire]
  spread(
    [A signature is made with a private key, and anyone can check it with the public key. It proves that the holder of the private key signed, for as long as nobody else can work that key out. On a blockchain a signature does more than prove: it moves coins.],
    par(say(m, finding("Public blockchains have begun to plan"))),
    [A signature is not at risk in the way that a locked message is.],
    l-table(([], [A locked message], [A signature]), (
      (text(weight: 600)[What an attacker needs today], [A copy of the locked message.], [Only the public key, once it has been shown.]),
      (text(weight: 600)[What a break gives], [The old message can be read.], [From then on, new signatures can be forged.]),
      (text(weight: 600)[What can be done in time], [Nothing, for a copy that is already made.], [Move to a new key, or sign again, before the break.]),
    ), (1.1fr, 1.3fr, 1.6fr), size: 0.9em, at: left + top, pad: 1.9mm),
    recall("proof/a-fingerprint", STAGE, [An address can be the fingerprint of a public key, with the key itself held back. What does an attacker then lack?]),
    idea-of("proof/a-signature-can-expire", "Web3")[A locked message is at risk from the day on which it is sent. A signature is at risk from the day of the break. So there is time to act, and the time has an end.],
    mebi-asks(ASK.shown),
    foot: now-try([Your own answers], "h11-chain"))
  pagebreak()

  // ---- nobody can order it ----
  ref-mark("h11-who")
  page-title[Nobody can order it]
  finding-says("Singapore is asking for an inventory first", "On 6 November 2026, MAS published a consultation paper")
  spread(
    [Suppose that the date is known. Who can tell the owners of a record to change its locks by then?],
    l-table(([The record], [Who can set a date], [Who does the work]), (
      ([A bank’s systems], [A regulator. In November 2026, MAS proposed dates for Singapore’s financial sector.], [The bank]),
      ([A messaging app], [Its maker], [Its maker, with an update to every phone]),
      ([A public blockchain], [Nobody alone], [Every holder, for their own coins, once new rules are agreed]),
    ), (1fr, 1.9fr, 1.6fr), size: 0.9em, at: left + top, pad: 1.9mm),
    [Bitcoin changes its rules through written proposals, each called a BIP. Anyone may write one. A proposal takes effect only if the people who run the network’s software choose to adopt it. Two proposals answer the quantum question, and they were read for this book on #CHECKED-CHAIN.],
    l-table(([Proposal], [What it would do], [Its state]), (
      ([#CH.hide.name], [Add a kind of address that hides the public key until coins are spent. It adds no new signature.], [#CH.hide.status, since #CH.hide.since]),
      ([#CH.sunset.name], [Set dates. First, no more payments to the old kind of address. Then, no more spending with the old signatures, except through a proof that is still to be designed.], [#CH.sunset.status, since #CH.sunset.since]),
    ), (0.6fr, 2.6fr, 1.1fr), size: 0.9em, at: left + top, pad: 1.9mm),
    recall("agreement/change-in-public", STAGE, [A draft is a change that is proposed in public, before anyone knows how it will end. Who can still refuse it?]),
    idea-of("agreement/nobody-can-order-it", "Web3")[That is the price of having no owner. Nobody can change the record quietly, and nobody can change it quickly.],
    mebi-asks(ASK.who),
    foot: now-try([Your own answers], "h11-chain"))
  pagebreak()

  // ---- somebody loses either way ----
  ref-mark("h11-lost")
  page-title[Somebody loses either way]
  spread(
    [The authors of #CH.sunset.name write that on #CH.sunset.asOf over #CH.sunset.shown% of all bitcoin had shown a public key. Some of the owners will move their coins to a new kind of address. Some have lost their keys, and some are no longer alive. The record does not show which.],
    l-table(([The choice], [What it keeps], [Who loses, and how]), (
      ([Leave the old signatures valid.], [The rule that a valid signature always moves coins.], [Owners who do not move in time. Whoever first has a large quantum computer can take their coins.]),
      ([Set dates, as #CH.sunset.name would.], [The coins, out of an attacker’s reach.], [Owners who miss the dates. Their coins can no longer be spent, unless a way back works for them.]),
    ), (1fr, 1.2fr, 1.9fr), size: 0.9em, at: left + top, pad: 1.9mm),
    [The proposal sets its first date about #CH.sunset.yearsA years after it takes effect, and the second #CH.sunset.yearsB years later. It describes a way back: an owner proves that they hold the secret from which the old key was made, without showing it. Its authors write that it is unclear how many coins such a proof can cover.],
    adi(face: "doubtful")[The second choice breaks a promise. The rule was that my key, and only my key, moves my coins.],
    wen[The first breaks it too. After a break, some other key moves them.],
    recall("agreement/before-not-after", STAGE, [The owners of old coins agreed to the rules of their day. Which choice keeps that agreement?]),
    idea-of("agreement/somebody-loses-either-way", "Web3")[A fair process cannot make such a choice painless. It can make it open: say who loses, say why, and say it early enough for people to act.],
    mebi-asks(ASK.lost),
    foot: now-try([Now record a message that will wait], "h11-record"))
  pagebreak()

  // ---- signatures at home ----
  ref-mark("h11-home")
  page-title[Signatures at home]
  if sig.kind != "sig" or sig.sums != (false, false, false) or not sig.what.contains("tenancy agreement") or not sig.says.contains("A signature hides nothing, so copying one today gains nothing") or INV.y >= INV.zs.first() { panic(m.name + ": the signed agreement in the sample inventory is no longer as the Web3 page tells") }
  lean("proof/a-signature-can-expire", STAGE)
  let until = INV.year + sig.x
  spread(
    [One row of Wen’s inventory is a signature: the tenancy agreement of the stall, a PDF that both sides signed. Its signature panel says “#sig.found”. Her aunt needs the agreement for #sig.x years, until #until.],
    [A signature hides nothing. It shows who signed, and that the words have not changed. Anyone who holds a copy of this PDF can read its terms already, so keeping the terms private is the work of another row. The risk to the signature is another one. After a break, someone could make a second agreement with other terms, and its signature would check.],
    [So the sum of years changes for a signature. Copying it today gains nothing, and x drops out. What matters is whether the signature can be replaced before the break: is y more than z? Wen’s y is #INV.y years, and her soonest guess for z is #INV.zs.first(). So there is time, and it has an end.],
    l-table(([What protects a signature that must last], [How]), (
      ([Sign again], [Both sides sign a fresh copy with a new algorithm, before the old one falls.]),
      ([Keep evidence of the date], [A fingerprint of the signed file, lodged with someone else today, shows later that this agreement existed before the break.]),
      ([Know who holds a copy], [When both sides hold the first agreement, a second one is easier to dispute.]),
    ), (1.2fr, 2.6fr), size: 0.9em, at: left + top, pad: 1.9mm),
    wen[My plan has a line for it now: ask both sides to sign again by #(INV.guesses.soon - 1), a year before my soonest guess.],
    [A blockchain cannot sign its past again. A family can, for one agreement, if it has the list and a date.],
    mebi-asks(ASK.home),
    foot: now-try([Your own inventory], "h11-list"))
}

// =====================================================================================================================
// The Teaching guide: the mentor's pages. The six steps and the site's own mentor notes are pulled from the site. The
// rest is only in the guide: how the four books go together, a finished plan, where paper and the site differ, the
// three twists, what a learner may say, and the letters for the open hours.
// =====================================================================================================================
// The letters and the census are in the books alone. Their facts were read at their sources on this day.
#let CHECKED = "30 December 2026"
// The site's blocks as a printed guide shows them. A list of rows that all hold the same boxes is shown once: how many
// rows the site starts with, and the boxes of one. A choice among long sentences is printed as a list.
#let for-print(blocks) = if blocks.len() == 0 { () } else { blocks.map(b => if b.t == "ol" and b.at("k", default: "") in ("irows", "lrows") {
  let word = if plain(b.i.first().b.first().x).starts-with("Line") { "line" } else { "row" }
  ((t: "p", k: "hint", x: ((s: "The site starts with " + num-word(b.i.len()) + " " + word + "s. Each " + word + " has these boxes: " + row-labels(b.i.first()).join("; ") + "."),)),)
} else if b.t == "radios" and b.options.any(o => plain(o).len() > 40) {
  // A legend that is already a whole sentence takes no colon.
  let colon = if plain(b.legend).ends-with(".") or plain(b.legend).ends-with("?") { () } else { ((s: ":"),) }
  ((t: "p", k: "with-next", x: (if type(b.legend) == str { ((s: b.legend),) } else { b.legend }) + colon), (t: "ul", k: "plain", i: b.options.map(o => (x: if type(o) == str { ((s: o),) } else { o }))))
} else if "b" in b { let c = b; c.insert("b", for-print(b.b)); (c,) } else { (b,) }).join() }
// ---------- for the entry page (books/start-here.typ) ----------
// What a mentor gathers, as the guide lists it. A line marked book names a book. The entry page leaves those lines out,
// because it lists the books by their files.
#let NEEDS = (
  (x: [For each learner, the Activities book for Stages 11 and 12.], book: true),
  (x: [The Quantum, Cybersecurity and Web3 textbooks. A few copies can be shared, because a learner reads one to three pages at a time.], book: true),
  (x: [For each pair: an envelope, two coins and a die.], book: false),
  (x: [For each learner: one person who keeps records, and who says yes. A parent, a relative or a neighbour will do.], book: false),
  (x: [A screen for the mission's page, if you have one. Every step also runs on paper.], book: false),
)
// Where this mission is in each book that a learner holds (see span-of in books/typeset/parts.typ).
#let SPANS = (
  (book: "activities", first: "h11-meet", last: "h11-kept"),
  (book: "quantum", area: "Quantum", part: 3, chapter: QUA-CHAPTER, first: "h11-qua", last: "h11-stands"),
  (book: "cybersecurity", area: "Cybersecurity", part: 3, chapter: CYB-CHAPTER, first: "h11-cyb", last: "h11-reply"),
  (book: "web3", area: "Web3", part: 3, chapter: WEB-CHAPTER, first: "h11-web", last: "h11-home"),
)

#let guide() = {
  let mc(title) = site-card(m, "mentor", title)
  // The cyber news pathway numbers its outcomes by grade. These books say Stage, so the guide names the outcome without its number.
  let cyber = nth(inside(mc("Lessons to draw on")), "ul", 1).i.map(i => plain(i.x)).find(x => x.starts-with("Cyber news pathway"))
  if cyber == none { panic(m.name + ": the site no longer names the cyber news pathway under Lessons to draw on") }
  // The site counts the words of the learner's page as they type. A printed page cannot, so the guide leaves that line out.
  let counted = line-of("explain", "0 words.")
  let SKIP = (cyber, counted)
  let goal = site-card(m, "start", "What you will have at the end")
  let at-end = nth(inside(goal), "ul", 1).i.map(i => plain(i.x))
  let for-whom = plain(nth(inside(goal), "p", 1).x)
  let kept-list = all-blocks(view(m, "evidence")).find(b => b.t == "marks").items.map(x => x.replace(regex(" \\(\\d+ so far\\)$"), ""))
  let level = first-sentence(plain(nth(inside(mc("What to look for")), "p", 1).x))
  let EV = F.envelope
  let BH = F.byHand
  let RC = F.recorded
  let INV = F.inventory
  let IR = INV.rows
  let KW = F.keepers.wen
  let KA = F.keepers.adi
  let MY = F.mary
  let CS = F.census
  let REC = F.records
  let MC = F.measured.coins
  let MD = F.measured.die
  let A = F.arrows
  let L = F.ladder
  let n-sig = IR.filter(r => r.kind == "sig").len()
  if INV.harvest != 1 or n-sig != 1 or INV.unknown != 2 { panic(m.name + ": the guide's sentences on Wen's inventory are written for one row that can be harvested, one signature and two rows that could not be found out") }
  let rec-hint = plain(kind-of(site-card(m, "build-and-break", "First, record a message", part: "Maths"), "hint").x)
  if not rec-hint.contains("25 or 26 bits") { panic(m.name + ": the site's key for the recorded message has another length now. Read the guide's table on paper and the site again.") }
  let odd21 = F.share.find(s => s.n == W.turn.n)
  if odd21 == none or odd21.odd.len() == 0 { panic(m.name + ": the guide changes a to one whose period is odd, and the numbers give none for N = " + str(W.turn.n)) }
  chapter-mark(m.title)
  ref-mark("h11")

  // ---- the mission at a glance ----
  mentor-band(m.lede)
  grid(columns: (1fr, 1fr), column-gutter: 6mm,
    { block(above: 1.2em, below: 0.5em, titled(2, [What the learner will have at the end], h-display(1.1em)[What the learner will have at the end]))
      list(..at-end)
      par[#reword(for-whom, "You write the plan for", "The learner writes the plan for") All of it goes into the learner's Activities book.] },
    { block(above: 1.2em, below: 0.5em, titled(2, [You need], h-display(1.1em)[You need]))
      list(..NEEDS.map(n => n.x)) })
  g-head(mc("What this mission is for").title)
  site-table(m, nth(inside(mc("What this mission is for")), "table", 1), widths: (auto, 1fr))

  // ---- only in the guide: four books ----
  {
    g-head[Four books for one mission]
    block(sticky: true)[From Stage 7 the learner's textbooks go by area, and one Activities book serves each circle of two stages. This mission uses four of the learner's books.]
    g-table(([Book], [What it holds for this mission], [When the learner opens it]), (
      ([Activities book for Stages 11 and 12], [The six steps, on #span-pages(SPANS, "activities"). It also carries the story of Wen and Adi.], [First, at every step. The learner writes in it.]),
      ([Quantum textbook, Part 3], [The chapter “#QUA-CHAPTER”, on #span-pages(SPANS, "quantum").], [After two keys are checked by hand, after the search is counted, and after the coins and the die.]),
      ([Cybersecurity textbook, Part 3], [The chapter “#CYB-CHAPTER”, on #span-pages(SPANS, "cybersecurity").], [After the choice of Step 3, and after each part of Step 4. Its last page comes after the twist.]),
      ([Web3 textbook, Part 3], [The chapter “#WEB-CHAPTER”, on #span-pages(SPANS, "web3").], [After the last page of Step 3. Its last page comes after the inventory.]),
    ), (auto, 1fr, 0.8fr))
    par[The order is: try first, read after. The learner does a thing in the Activities book. A dashed box at the foot of that page then names the pages to read. Each of those pages starts from a result that the learner already has, shows what Wen and Adi found, and gives the idea a name. The learner's own list of what to read, and when, is on #page-of("activities", "h11-how") of the Activities book.]
    par[Keep to that order. The textbooks print the answers to several pages of the Activities book, because they are read afterwards.]
    par[Informatics has no textbook of its own in this mission. For encryption, hashing and signatures the Activities book names a lesson of Better H2 Computing, and for proof it names one of SG Computing Thinkers. Both are on #page-of("activities", "h11-how").]
  }

  // ---- only in the guide: what the learner ends with ----
  {
    g-head[What a finished plan looks like]
    block(sticky: true, below: 1.2em)[#level This is the record of Wen's work, as the story tells it, with one line of Adi's. A learner's own record will have other rows and other dates. It passes when it is as complete as this.]
    block(width: 100%, breakable: false, inset: (x: 5mm, y: 3.6mm), radius: R, stroke: 0.9pt + hair, fill: white, {
      set par(leading: 0.6em)
      grid(columns: (auto, 1fr), column-gutter: 5mm, row-gutter: 2.8mm,
        text(weight: 700)[The keeper], [Wen's aunt, who keeps the records of the family's noodle stall. She said yes. #cap(num-word(KW.records.len())) kinds of record, to stay private for #and-list(KW.records.map(r => r.at(1))) years. No names and no contents.],
        text(weight: 700)[By hand], [The two keys of Step 2, and then N = #W.check.n and N = #W.fail33.n. A prediction, written as a number before any help.],
        text(weight: 700)[Recorded], [A message that Isla typed in week 1, locked with a key of #RC.bits bits. Wen's page read it #num-word(RC.weeks) weeks later, after #group(RC.steps) multiplications: “#RC.read”.],
        text(weight: 700)[The inventory], [#cap(num-word(IR.len())) rows, each with where the answer was found. In one row, a copy that is made today can be read later. One row is a signature, and #num-word(INV.unknown) say “could not find out”.],
        text(weight: 700)[The plan], [Lines with dates. The first moves the photographs of the recipe notebook out of the family chat by #WEN-DATE. Another asks both sides to sign the stall's tenancy agreement again by #(INV.guesses.soon - 1).],
        text(weight: 700)[The question], [One, to the maker of the family chat. Ms Yeo agreed first, and Wen sent it once, with the day written down. A draft, or no open row, counts as much.],
        text(weight: 700)[The review], [Adi asked where the #KW.records.at(2).at(1) years for the helpers' pay records came from. Wen had never asked.],
        text(weight: 700)[Read by a keeper], [Adi's mother read his page, and named an old phone that holds every scan. He added a row, and told her that his first page had been wrong.],
        text(weight: 700)[Looks again], [Wen and Isla set the same date. Each will tell her keeper what changed.])
    })
    v(1mm)
    par[The families, the stall's records and every guess of a year are made up for the story. Adi's line is the moment that tests the habit, which the site's note describes near the end of this guide. He had already given his mother the page, and he told her that it was wrong.]
  }

  // ---- the plan ----
  step-mark(none, none, "The plan")
  g-head[#g-mark(m, "plan")#mc("A plan for the hours").title]
  let plan = nth(inside(mc("A plan for the hours")), "table", 1)
  // For each row of the site's plan, in the same order: the page of the Activities book where that week starts, and the
  // pages of the three area textbooks to read after it. Only in the guide.
  let where = (
    ("h11-meet", none, none, none),
    ("h11-ways", ("h11-qua", "h11-stands"), ("h11-cyb", "h11-lock"), ("h11-web", "h11-lost")),
    ("h11-kinds", none, ("h11-locks", "h11-locks"), ("h11-home", "h11-home")),
    ("h11-worry", none, ("h11-life", "h11-both"), none),
    ("h11-read", none, ("h11-less", "h11-less"), none),
    ("h11-twist", none, ("h11-reply", "h11-reply"), none),
    ("h11-page", none, none, none),
    ("h11-thread", none, none, none))
  if plan.rows.len() != where.len() + 1 { panic(m.name + ": the site's plan has a different number of weeks now. Match the pages in book.typ to it.") }
  let span(kind, pair) = if pair == none { [] } else {
    let (a, b) = (page-no(kind, pair.at(0)), page-no(kind, pair.at(1)))
    if a == b [#a] else if a != "?" and b != "?" and int(b) == int(a) + 1 [#a and #b] else [#a to #b]
  }
  block(breakable: false, {
    set text(size: 0.92em)
    table(columns: (auto, auto, auto, 1fr, auto, auto, auto, auto), stroke: none, inset: (x: 1.7mm, y: 1.6mm), align: (x, y) => if x >= 4 or x == 2 { center + top } else { left + top },
      fill: (x, y) => if y == 0 { soft } else { none },
      table.hline(stroke: 0.9pt + edge),
      ..plan.rows.first().map(c => text(weight: 600, say(m, c.x))), text(weight: 600)[Activities], text(weight: 600)[Quantum], text(weight: 600)[Cyber-\ security], text(weight: 600)[Web3],
      table.hline(stroke: 0.9pt + edge),
      ..plan.rows.slice(1).zip(where).map(((row, w)) => (..row.map(c => say(m, c.x)), [#page-no("activities", w.at(0))], span("quantum", w.at(1)), span("cybersecurity", w.at(2)), span("web3", w.at(3)), table.hline(stroke: 0.5pt + hair))).flatten(),
      table.hline(stroke: 0.9pt + edge))
  })
  par[The last four columns are pages. “Activities” is where that week starts in the Activities book. The other three are the pages of those textbooks to read after the week's work.]
  show-blocks(m, inside(mc("A plan for the hours")).filter(b => b.t == "p"), key: "mentor")
  list(
    [Ask for the keeper's yes in week 1, or choose the keeper of the story for the group. Look at the ticks on #page-of("activities", "h11-ask") before a learner asks a single question.],
    [The message of week 1 is recorded on #page-of("activities", "h11-record"), and it waits until week 5. With no screen, a classmate seals an envelope on that page. If it is left until later, nothing has waited when the Break part comes.],
    [Keep the answers for Step 2 to yourself until the learner has checked them in week 2. They are near the end of this guide, and the Solutions book has the working.],
    [The plan has no hour for the two pages on the letters, #pages-of("activities", "h11-thread", last: "h11-thread2") of the Activities book. Take it from the open hours, and keep the pages in week 4, between the sums and the plan. The Cybersecurity page that follows them starts from the letters.],
    [A question goes to a provider in week 4 only with your yes, and once. A reply can take weeks, or never come. Page #page-no("activities", "h11-provider") of the Activities book has a line for no reply, which is a finding too.])

  // ---- only in the guide: paper and screen ----
  {
    g-head[On paper, and on the site]
    block(sticky: true)[Every step runs with no screen. Where the site has a tool, a square code in the Activities book opens it. The two do the same job in different ways, and in two places paper shows less than the site does.]
    g-table(([], [On the site], [In the Activities book]), (
      (text(weight: 600)[A message that waits], [A classmate types a message. The page locks it with a small RSA key of 25 or 26 bits, and throws the private half away.], [On #page-of("activities", "h11-record"): a classmate multiplies two of the primes #and-list(EV.primes), writes the product on an envelope, and seals the two primes inside with a note. The product is at most #EV.largest.]),
      (text(weight: 600)[Checking], [A tool does the four steps of Step 2 for any small N.], [On #page-of("activities", "h11-check"): N = #W.check.n with a = #W.check.a, and N = #W.fail33.n with a = #W.fail33.a and then with a = #W.ok33.a. The first choice for #W.fail33.n gives nothing, and the second gives the two primes.]),
      (text(weight: 600)[How the search grows], [The page counts the multiplications for #num-word(L.len()) keys, from #L.first().bits bits to #L.last().bits. From the first to the last, each extra bit multiplies the count by about #dec2(F.growth.perBit).], [On #page-of("activities", "h11-grow"): the learner counts the powers of #W.check.a for #and-list(BH.map(k => k.n)), and gets #and-list(BH.map(k => k.r)). Those counts grow by #dec1(BH.at(1).r / BH.at(0).r) times and then by #dec1(BH.at(2).r / BH.at(1).r) times, for one more bit each. Three small keys show that the search grows, and they cannot fix the rate. Read the table of #num-word(L.len()) keys in the Quantum textbook with a learner who had no screen.]),
      (text(weight: 600)[A measurement], [The page draws the chance of each of #MC.Q results for N = #MC.n, or of #MD.Q for N = #MD.n, and measures once at each press.], [On #pages-of("activities", "h11-measure", last: "h11-measure2"): four arrows for a machine of #A.Q results, two coins for its four likely results, and a die for the six likely results of N = #MD.n. A die makes the six equally likely and leaves the others out. On the site, one measurement for N = #MD.n gives the period about #pc(pct(MD.chance)) of the time.]),
      (text(weight: 600)[The inventory and the plan], [The page keeps the rows, and works out a sum for each row that takes one.], [Tables on #page-of("activities", "h11-list") and #page-of("activities", "h11-plan"). The learner sorts the rows and does each sum by hand, on #page-of("activities", "h11-worry").]),
      (text(weight: 600)[Reading the message], [The page searches for the period, makes the private key, and shows the message.], [On #page-of("activities", "h11-read"): the learner finds the two primes of the N on the envelope, shows them to the classmate who sealed it, and opens it.]),
    ), (auto, 1fr, 1.5fr))
  }

  // ---- step by step ----
  block(breakable: false, above: 1.6em, {
    g-head[Step by step]
    par[Each step below is the mission's own page on the site, with the pages of the learner's books beside it. The site speaks to the learner, so “you” is the learner, and “this page” is the mission's page. Where the site has a tool, a square code opens it. A line that starts with a pencil is something that the learner writes. A line that starts with “In the books” is not on the site.]
  })
  let steps = (
    ("meet", (in-activities("h11-meet", last: "h11-keeper"),)),
    ("think-first", (in-activities("h11-think", last: "h11-predict"),)),
    ("three-ways", (in-activities("h11-ways", last: "h11-chain"), in-area("Cybersecurity", "h11-cyb"), in-area("Web3", "h11-web", last: "h11-lost"))),
    ("build-and-break", (in-activities("h11-record", last: "h11-cannot"),)),
    ("twist", (in-activities("h11-twist"), in-area("Cybersecurity", "h11-reply"))),
    ("explain", (in-activities("h11-page", last: "h11-again"),)))
  let parts = (
    "Maths": (in-activities("h11-record", last: "h11-measure2"), in-area("Quantum", "h11-qua", last: "h11-stands"), in-area("Cybersecurity", "h11-lock")),
    "Inventory": (in-activities("h11-kinds", last: "h11-list"), in-area("Cybersecurity", "h11-locks"), in-area("Web3", "h11-home")),
    "Plan": (in-activities("h11-worry", last: "h11-provider"), in-area("Cybersecurity", "h11-life", last: "h11-both")),
    "Break": (in-activities("h11-read", last: "h11-cannot"), in-area("Cybersecurity", "h11-less")))
  if HOLDERS.len() != 4 { panic(m.name + ": the guide names four things that hold keys or signatures") }
  // What the books do where the site has a card. Only in the guide.
  let beside = (
    "A keeper of records": [The learner writes the keeper's role, and never a name, on #page-of("activities", "h11-keeper"). In the story Wen's keeper is her aunt, who keeps the records of the family's noodle stall. Adi's is his mother, who keeps the family's documents.],
    "Ask first": [All three ticks must be true before the learner asks a question. They are on #page-of("activities", "h11-ask"), one page before the questions. The yes also covers the classmate who checks the work in week 5. If the keeper says no, the learner thanks them, and asks someone else or takes the keeper of the story.],
    "Or use the made-up keeper": [In the books the made-up keeper is Wen's aunt, and her answers are on #page-of("activities", "h11-keeper"). This way counts in full. For the inventory, the learner chooses a chat app and a cloud drive to stand for hers, and reads what their makers say.],
    "A key, broken by finding a pattern": [Page #page-no("activities", "h11-think") of the Activities book has the four steps, and the worked example as a row of powers. A learner who has not met remainders or highest common factors needs them first.],
    "Your turn": [The two keys are on #page-of("activities", "h11-turn"), each with a row of boxes for the powers. Give no help, because Step 4 comes back to this first try.],
    "One prediction": [Page #page-no("activities", "h11-predict") of the Activities book first shows how the length of a key is counted in bits. Ask for a number, written before any help. In the story Ms Yeo, the teacher, says why: a number can be wrong, so it can teach.],
    "Three ways": [The three ways are on #page-of("activities", "h11-ways"), each with lines for what could go wrong. None of the three is the right one. Listen for a cost that the learner names for each way, and for who pays it.],
    "A record that cannot be recalled": [On #page-of("activities", "h11-chain") the learner says who could change four things that hold keys or signatures: a messaging app, a company's own file server, a signed contract and a public blockchain. The Web3 chapter then shows what Wen and Adi wrote. Four of its pages are read here, before Step 4.],
    "First, record a message": [Do this in week 1. On paper, a classmate seals two primes in an envelope and writes only their product outside, on #page-of("activities", "h11-record"). In the story Isla types a message into Wen's page while Wen looks at the ceiling.],
    "Check your working": [By hand the learner works N = #W.check.n, and then N = #W.fail33.n with two choices of a, on #page-of("activities", "h11-check"). The last question there asks what differs between the two choices. The first three pages of the Quantum chapter are read after it, and one page of the Cybersecurity chapter.],
    "How fast does the slow part grow?": [With no screen the learner counts by hand for three small keys. The third count is #BH.at(2).r, so a pair can share it. The page ends by setting what was measured beside the prediction of Step 2. A prediction that was far out is a good result, when the learner can say what it missed.],
    "What a quantum computer would measure": [Two pages of the Activities book stand for this tool. The learner draws four arrows for each result and adds them, tosses two coins, and rolls a die. The arrows are a simplified picture. The Quantum textbook says so on #area-pages("Quantum", "h11-arrows"), and names what they stand for.],
    "List every place": [The table of kinds and the list of where to look are on #page-of("activities", "h11-kinds"). The rule at the foot of that page comes first: read and ask only.],
    "My inventory": [The table is on #page-of("activities", "h11-list"), with one row of Wen's filled in. “Could not find out” is a kind. A row that says so is complete when it also says where the learner looked.],
    "When to worry": [The learner writes y and three guesses for z, marks each row S, P or a line, and does a sum by hand for the rows marked S or P. In the story Wen and Adi write y = #INV.y, and guess #and-list(INV.zs) years, for #and-list((INV.guesses.soon, INV.guesses.middle, INV.guesses.late)). Those guesses are made up. Ask where each of the learner's own comes from.],
    "A dated plan": [Page #page-no("activities", "h11-plan") of the Activities book has room for six lines, and the first is Wen's. Look for the four parts of a line: what will change, by when, who acts, and how anyone will know that it is done. The two pages on the letters come just before it.],
    "One question for a provider": [The question goes out only with your yes, once, and in the learner's own name. Page #page-no("activities", "h11-provider") of the Activities book has four endings, and each counts: no row left unknown, a draft, your no, or a question sent.],
    "Read the message you recorded": [By hand the learner opens the envelope of week 1. With a = 2, #EV.works of the #EV.count products that the row of primes can give show their two primes. For the other #num-word(EV.count - EV.works) the learner has to choose another a, as in Step 2. The longest search with a = 2 is for #EV.longest.n, whose period is #EV.longest.r, so a pair may share it, or find the primes by trying them and say which way was quicker. The Solutions book lists every product.],
    "Swap with a classmate": [The classmate reads the inventory and the plan only, as the keeper agreed in Step 1. Read a few of the reports yourself. In the Cybersecurity textbook, Adi asks where the #KW.records.at(2).at(1) years for the helpers' pay records came from, and Wen finds that she never asked.],
    "What a plan cannot fix": [For a copy that is already made, no line of the plan helps. Listen for what can still be done: change what the record gives access to where that is possible, tell the people whom it names, and keep less from now on.],
    "Each time you used AI": [The log is on #page-of("activities", "h11-cannot"), and its first entry is Wen's. A learner who used no AI tool writes that there, and it counts as an answer.],
    "One page for the keeper": [The page is written on #page-of("activities", "h11-page"), in under 300 words. The keeper reads it, and the learner writes what happened on #page-of("activities", "h11-explain"). That reading is the moment that tests the habit, which the site's note describes below.],
    "Explain it from the mathematics": [Change N or a yourself, and keep the change small. N = #W.turn.n with a = #odd21.odd.first() has an odd period, so the learner has to choose again. N = #W.check.n with a = #W.check.a is the key of #page-of("activities", "h11-check").],
    "Look again": [In the story Wen and Isla set the same date, and each will tell her keeper what changed. The site's own facts carry a date too: the last note of this guide says when to check them again.],
    "What next?": [The mission's second question is “What good will I do with it?” Listen for the people whom the learner names, and for a first step.],
  )
  // The card of Step 3 with the choice has no title, so it goes by the question that it asks.
  beside.insert(plain(site-find(m, "three-ways", "radios", "For records that must stay private").legend), [Every choice passes when the reasons are the learner's own. In the story Adi's mother asks which way costs her nothing, and Wen asks what it costs later, and who pays then. After this page the learner reads the first page of the Cybersecurity chapter, on an attacker who copies and waits.])
  let shown(blocks, key) = for x in for-print(blocks) {
    if x.t == "card" and x.at("k", default: "") == "tool" {
      // a tool of the site: what it is for, beside the code that opens it, and then the rest of its words in the site's order
      let rest = inside(x)
      let lead = rest.position(b => b.t == "p")
      let inputs = rest.filter(b => b.t == "box").map(b => all-blocks((b,)).filter(c => c.t in ("field", "pick")).map(c => plain(c.label))).flatten()
      on-site(m.name, key, [#text(weight: 700)[On the site: #x.title] #linebreak() #say(m, rest.at(lead).x)#if inputs.len() > 0 [ The learner sets: #inputs.join("; ").]])
      show-blocks(m, rest.slice(lead + 1).filter(b => b.t != "box"), key: key, skip: SKIP, whole: 6)
    } else if x.t == "card" and inside(x).any(b => b.t == "table") { block(breakable: false, width: 100%, show-blocks(m, (x,), key: key, skip: SKIP)) }
    else { show-blocks(m, (x,), key: key, skip: SKIP) }
    let t = if x.t == "box" and x.at("k", default: "") == "ways" { "Three ways" } else { title-of(x) }
    if t != none and t in beside { in-books(beside.at(t)) }
  }
  for (key, cells) in steps {
    g-step(key)
    where-line(..cells)
    if key == "twist" {
      mentor(title: "Keep the twist a secret")[The Activities book names no twist. The Cybersecurity textbook tells the first one as Wen's story, on #area-pages("Cybersecurity", "h11-reply"), and that page says at the top when to read it. So give the twist yourself, and open that page together afterwards.]
      show-blocks(m, inside(mc("The twist")), key: "mentor")
      par[#text(weight: 700)[A reassuring reply.] In the story, a reply comes nine days after Wen's question. It says that everything in the app is encrypted with AES-256, so there is nothing that she needs to do. The reply is made up for the story. Wen's aunt takes it as the end of the matter. Wen sees that it names the lock on the data, and not the lock on its key. She keeps the row as “could not find out”, keeps the date of #WEN-DATE, and adds the reply to the row with what it left out. A learner who has read #area-pages("Cybersecurity", "h11-locks") of the Cybersecurity textbook has the words for the next question.]
      par[#text(weight: 700)[A headline.] No page of the learner's books tells this one. Tell the learner only that a news story says that RSA has been broken, and let them ask you for the rest. A real story gives you the answers. #REC.rsa896.name is a number of #REC.rsa896.digits digits and #REC.rsa896.bits bits. It was factored in September 2026 on graphics processors, with no quantum computer, in about #REC.rsa896.gpuYears GPU-years of computing. Its author published the two primes, so anyone can multiply them and check, and wrote that keys of #group(REC.real) bits are not affected. So no date in the plan moves, and one thing changes: an inventory should give the size of each key, because keys of #group(REC.small) bits are within reach of an organisation with a data centre. The table of records is on #area-pages("Quantum", "h11-growth") of the Quantum textbook.]
      par[#text(weight: 700)[No money.] Page #page-no("cybersecurity", "h11-less") of the Cybersecurity textbook, on keeping less, has three changes that cost nothing. Questions to providers are free too. Listen for a learner who notices that the plan could have started with these.]
      part-label[What the learner sees]
    }
    for b in view(m, key).filter(b => b.t != "stephead") {
      if b.t == "parts" {
        for part in b.parts {
          part-label[Part: #part.name]
          where-line(..parts.at(part.name))
          shown(part.b, key)
        }
      } else { shown((b,), key) }
    }
  }

  // ---- what the learner keeps, and what you look for ----
  step-mark(none, none, "After the six steps")
  g-head[What the learner keeps]
  where-line(in-activities("h11-kept"))
  par[On the site, the record of the mission stays in the learner's own browser. In the Activities book, the learner ticks each of these when it is done, or draws a line in its box if you left that work out of your plan:]
  list(..kept-list)
  for title in ("The moment that tests the habit", "What to look for") {
    let c = mc(title)
    block(above: 1.3em, below: 0.5em, sticky: true, titled(3, c.title, h-display(1.2em, [#g-mark(m, if title == "What to look for" { "look" } else { "habit" })#c.title])))
    show-blocks(m, inside(c).filter(b => b.t != "pick"), key: "mentor", whole: 3)
    if title == "The moment that tests the habit" { in-books[In the story this moment is Adi's. His mother reads his page and names an old phone that holds every scan, on #page-of("activities", "h11-explain"). He adds the row, and tells her that his first page was wrong.] }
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
  block(sticky: true)[Listen for these. Answer with a question, so that the learner does the thinking. The last column names a page to read together afterwards.]
  g-table(([A learner may say], [What may be behind it], [Ask back], [Read together]), (
    ([“Quantum computers will break all encryption.”], [One kind of lock is taken for every kind.], [“Which rows of your inventory would break, and which would only be weakened?”], [Activities, #page-of("activities", "h11-kinds")]),
    ([“It says AES-256, so it is safe.”], [The data's lock is taken for the whole protection.], [“How do the two sides agree on that key?”], [Cybersecurity, #area-pages("Cybersecurity", "h11-locks")]),
    ([“No such computer exists, so there is no hurry.”], [The day of the break is taken for the day of the attack.], [“When was the copy made? How long must the record stay private?”], [Cybersecurity, #area-pages("Cybersecurity", "h11-cyb")]),
    ([“I factored #W.site.n by hand, so I can break a key.”], [A small case is taken to show the large one.], [“What did one more bit do to your count?”], [Quantum, #area-pages("Quantum", "h11-growth")]),
    ([“A quantum computer tries every answer at once.”], [A common picture stands in for what a measurement gives.], [“You get one number out. Which numbers are likely, and why those?”], [Quantum, #area-pages("Quantum", "h11-arrows")]),
    ([“One measurement gives the period.”], [A clue is taken for an answer.], [“What did you do when the coins gave #A.peaks.at(0)? And #A.peaks.at(2)?”], [Quantum, #area-pages("Quantum", "h11-clue")]),
    ([“The newest paper needs far fewer qubits, so it is nearly here.”], [An estimate is read as a forecast.], [“What does that paper assume? Has such a machine been built?”], [Quantum, #area-pages("Quantum", "h11-stands")]),
    ([“The new algorithms are quantum-proof.”], [“No attack is known” is taken for a proof.], [“What happened to SIKE? Why keep a hybrid?”], [Cybersecurity, #area-pages("Cybersecurity", "h11-both")]),
    ([“I could not find out, so I left the row out.”], [A gap is taken for a failure.], [“Who could tell you? What would you ask them?”], [Cybersecurity, #area-pages("Cybersecurity", "h11-first")]),
    ([“If someone had broken it, we would have heard.”], [Silence is taken as evidence.], [“Who gains by telling? Who gains by keeping quiet?”], [Cybersecurity, #area-pages("Cybersecurity", "h11-quiet")]),
    ([“Keep everything, to be safe.”], [Keeping is taken to cost nothing.], [“For how long must each copy be guarded, and by whom?”], [Cybersecurity, #area-pages("Cybersecurity", "h11-less")]),
    ([“Nobody can change a blockchain, so it is safe for good.”], [A strength is not yet seen as a cost.], [“Who changes its signatures, when they have to change?”], [Web3, #area-pages("Web3", "h11-who")]),
    ([“They should just freeze the old coins.”], [One side of a hard choice is left out.], [“Who loses under your choice? What would you say to them?”], [Web3, #area-pages("Web3", "h11-lost")]),
    ([“The AI said that the app is safe.”], [An answer with no source is taken as a fact.], [“Where did it get that? Where could you read it yourself?”], [Activities, #page-of("activities", "h11-cannot")]),
  ), (1fr, 0.9fr, 1.1fr, 0.62fr))

  // ---- only in the guide: less, and more ----
  {
    g-head[For a learner who needs less, or more]
    g-table(([The learner], [What to change]), (
      ([Needs less], [The site's plan above says what to keep with about half the hours. In the books that is the Activities book up to #page-of("activities", "h11-grow"), an inventory of five rows and a plan of three lines. Leave out #pages-of("activities", "h11-measure", last: "h11-measure2") and #page-of("activities", "h11-provider"), and the last three pages of the Quantum chapter. Keep the Cybersecurity pages on the attacker who waits, on which lock guards the key, and on how long a record must stay private.]),
      ([Needs more], [Give the twist of the headline, and let the learner check #REC.rsa896.name with a program: multiply the two published primes, and compare the product with the number. Or let the learner write the search for a period as a short program of their own, and set its counts beside the page's. A learner who wants a longer sum can find the period of 2 for #EV.longest.n by hand.]),
      ([Starts here, with no earlier stage], [Stages are not ages. Each chapter marks what it leans on in a box headed “You have met this”, with the page that teaches it. A learner who starts here reads that page when the box comes up. The first hour goes to remainders and highest common factors, as the site's note says.]),
    ), (auto, 1fr))
  }

  // ---- only in the guide: the open hours ----
  g-head[The letters, and the open hours]
  let open-idea = { let t = plain(plan.rows.last().at(3).x); lower(t.first()) + t.slice(1) }
  where-line(in-activities("h11-thread", last: "h11-thread2"), in-area("Cybersecurity", "h11-quiet"))
  par[The plan leaves #plain(plan.rows.last().at(2).x) hours open. The site suggests this for them: #open-idea The books use part of them for a visitor's story.]
  par[In the Activities book, Isla is in Wen and Adi's class for one term, on an exchange from a school in Scotland. She brings a printout of a letter that Mary, Queen of Scots wrote in cipher. Isla, her gran and her history teacher are made up for the story. The letters are real.]
  par[Mary wrote #MY.letters letters in cipher between #MY.from and #MY.to. They lay in France's national library, where nobody knew what they were, until three people read them in #MY.readIn. But #num-word(MY.known) of them had reached Elizabeth's spymaster at the time, through a mole in the French embassy. By #MY.replyYear her letters were being opened and read by men who kept quiet about it.]
  par[The story carries three things for the mission. A cipher can hold for centuries and still be read in the end. A copy can leak with no codebreaking at all. And whoever can read a cipher gains by saying nothing, which the Cybersecurity textbook takes up on #area-pages("Cybersecurity", "h11-quiet").]
  par[The second page turns to the present. Scotland keeps what a household writes on its census form closed for #CS.years years, and the forms of #CS.taken were opened in #CS.opened. Wen adds what her grandmother keeps closed: one step of a recipe that is never written down. The last question asks what the learner's own family or community keeps closed. A learner may keep that answer to themselves.]
  par[One classmate's view is not a whole country's, and Isla says so herself. If a learner in your group knows Scotland, or knows another story of letters that were read long afterwards, let them tell it. You need no visitor: the two pages can be read aloud.]
  par(text(size: 0.92em, fill: quiet)[The letters were read by George Lasry, Norbert Biermann and Satoshi Tomokiyo, who published their work in February 2023. The facts here are from the reports of NPR and Smithsonian Magazine of 10 February 2023, from the British Library's account of the letter of #MY.replyYear, and from Wikipedia's article “Babington Plot”. Those about the census are from National Records of Scotland. They were checked on #CHECKED. The two proposals for Bitcoin in the Web3 textbook were read on #CHECKED-CHAIN, and both were drafts then.])

  // ---- the rest of the site's mentor notes ----
  g-head[The site's other notes for mentors]
  block(sticky: true)[These notes are on the mission's page, under “Mentor notes”. Where they say “this page”, they mean that page.]
  for title in ("Answers for Step 2", "With no devices", "Safety and permission", "Lessons to draw on", "Why it is built this way") {
    let c = mc(title)
    // These notes follow the six steps and belong to no section before them, so each is a section of its own in the bookmarks.
    block(above: 1.3em, below: 0.5em, sticky: true, titled(2, c.title, h-display(1.2em, [#if title == "Safety and permission" { g-mark(m, "safety") }#c.title])))
    show-blocks(m, inside(c), key: "mentor", skip: SKIP)
    if title == "Answers for Step 2" { par[The Solutions book has the working for these, and for every key that the books work by hand.] }
    if title == "With no devices" { par[The Activities book already works this way, with one change. Its primes stop at #EV.primes.last(), and not at 50, so that no search by hand is longer than #EV.longest.r steps.] }
    if title == "Safety and permission" { list[The Activities book asks for roles and initials only, and for kinds of record, never their contents.] }
    if title == "Lessons to draw on" { list[#cyber.replace(regex("the Grade \\d+ outcome"), "the outcome")] }
  }
}
