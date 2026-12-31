// A draw anyone can check (Stage 9): the pages that only the books have.
// A sentence that the site and a book share is written once, in mission.js, and pulled here by name (site-card, site-line, site-find).
// A number is worked out once, by logic.js through book.facts.js, and read here as F. So nothing below states a count or a rate by hand.
//
// From Stage 7 the textbooks go by area. The learner tries first, in the Activities book for Stages 9 and 10, and reads
// afterwards in three area textbooks. So this file gives five sets of pages:
//   activities()      the learner's own pages, which also carry the story
//   quantum()         a chapter of the Quantum textbook: chance, and a number that nobody can guess
//   web3()            a chapter of the Web3 textbook: publish first, reveal after
//   cybersecurity()   a chapter of the Cybersecurity textbook: the organiser as the attacker
//   guide()           the mentor's pages
// Informatics has no textbook in this series. Its ideas point to lessons of other computing.sg courses.
// The story follows Wen and Adi at 15, in Secondary 3. Five students from a partner school in Korea will visit for a week, twelve
// families of the class offer to host one, and a draw gives the five places. In June the class spent a week at that school,
// where a ladder drawn on a board decided who bought the snacks. The school, the families, the people and every roll of the
// dice are made up for the story. Nothing here tests MOE's ballot: the pages use MOE's published rules to practise a sum.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *

#let m = mission("a-draw-anyone-can-check")
#let F = m.facts
#let SCH = F.school
#let BAL = SCH.ballot                  // the ballot of the made-up school: its entries and its places
#let SMP = F.sample                    // the sample draw of the mission's page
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
#let pc(n) = [#n%]
#let and-list(items) = items.map(str).join(", ", last: " and ")
#let frac(pair) = [#pair.at(0)/#pair.at(1)]
#let in-of(pair) = [#pair.at(0) in #pair.at(1)]
// The four parts of Step 4, by the names that the site gives them.
#let PARTS = ("Chances", "Draw", "Randomness", "Break")
#let build-part(p) = view(m, "build-and-break", part: p)
#let part-no(p) = [Step 4, part #(PARTS.position(x => x == p) + 1) of #PARTS.len()]
// The six lines in which the site says how the practice draw works.
#let HOW = {
  let d = all-blocks(build-part("Draw")).find(b => b.t == "details" and plain(b.summary) == "How it works")
  if d == none { panic(m.name + ": the site no longer says how the practice draw works") }
  nth(d.b, "ol", 1).i.map(i => plain(i.x))
}
#if HOW.len() != 6 { panic(m.name + ": the site now says how the practice draw works in a different number of lines") }
// The two programs that the site prints: the draw, and the two shuffles.
#let SHUFFLE-CODE = {
  let pre = all-blocks(build-part("Break")).find(b => b.t == "pre")
  if pre == none or not pre.s.contains("def shuffle_a") or not pre.s.contains("def shuffle_b") { panic(m.name + ": the site no longer prints the two shuffles") }
  pre.s
}
#if not all-blocks(build-part("Draw")).any(b => b.t == "pre" and b.s == SMP.python) { panic(m.name + ": the program on the site is not the one that the numbers were worked out for") }

// ---------- code and fingerprints ----------
// A whole fingerprint on one line, and its first eight characters.
#let fp(s) = box(raw(s))
#let short(s) = box[#raw(s.slice(0, 8))…]
// A program, with a number before each line. strong is a list of line numbers to mark.
#let listing(src, strong: (), size: 1em) = block(width: 100%, breakable: false, radius: R, fill: soft, stroke: 0.9pt + hair, inset: (x: 3.4mm, y: 3mm), {
  set text(size: size)
  set par(leading: 0.5em)
  grid(columns: (auto, 1fr), column-gutter: 3mm, row-gutter: 1.5mm, align: (right + horizon, left + horizon),
    ..src.split("\n").enumerate().map(((i, l)) => (
      text(size: 0.72em, weight: if strong.contains(i + 1) { 800 } else { 600 }, fill: if strong.contains(i + 1) { edge } else { quiet }, features: (), str(i + 1)),
      if l == "" { box(height: 0.72em) } else { raw(l) })).flatten())
})
// What a program printed.
#let printed(..rows, size: 1em) = block(width: 100%, breakable: false, radius: R, fill: white, stroke: 0.9pt + hair, inset: (x: 3.4mm, y: 2.6mm), {
  set text(size: size)
  set par(leading: 0.5em)
  stack(spacing: 1.5mm, ..rows.pos().map(r => raw(r)))
})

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

// ---------- drawings ----------
// A numbered list of entries in a row. The entry where a count stopped has a thick edge. The entries with a place are tinted
// and have a tick in the corner, and the tick is what a black and white copy keeps.
#let entry-row(n, places: (), stop: none, size: 9.4mm) = context {
  let colour = cc()
  stack(dir: ltr, spacing: 1.3mm, ..range(1, n + 1).map(i => box(width: size, height: size, radius: 1.5mm,
    fill: if places.contains(i) { tint(colour, 70) } else { white }, stroke: if i == stop { 2pt + edge } else { 0.9pt + edge },
    {
      if places.contains(i) { place(top + right, dx: -0.5mm, dy: 0.5mm, icon(LOOK.icons.tick, size: 2.5mm, colour: edge, weight: 3.6, alt: "tick")) }
      align(center + horizon, text(size: 0.86em, weight: if places.contains(i) { 700 } else { 400 }, features: (), str(i)))
    })))
}
// A ladder. Lines are numbered from the left, and a leg joins a line to the next one on its right. legs lists the legs from
// the top down. dashed is how many of the last legs were added by the players. trace is the path of one walker, as the
// line that it is on after each leg. tops and lots are what is written above and below, and none leaves a place empty.
#let ladder(lines, legs, width: 62mm, height: 46mm, dashed: 0, trace: none, tops: none, lots: none, covered: false) = context {
  let colour = cc()
  let x(i) = (i - 0.5) / lines * width
  let y(k) = (k + 1) / (legs.len() + 1) * height
  let cell(c) = box(width: width / lines, align(center, c))
  let label(c) = text(size: 0.84em, weight: 700, features: (), c)
  stack(dir: ttb, spacing: 1.6mm,
    if tops != none { stack(dir: ltr, ..tops.map(t => cell(label(t)))) },
    box(width: width, height: height, {
      for i in range(1, lines + 1) { place(line(start: (x(i), 0mm), end: (x(i), height), stroke: 1.2pt + edge)) }
      for (k, g) in legs.enumerate() {
        place(line(start: (x(g), y(k)), end: (x(g + 1), y(k)), stroke: if k >= legs.len() - dashed { (paint: edge, thickness: 1.4pt, dash: (3.4pt, 2.4pt)) } else { 1.2pt + edge }))
      }
      if trace != none {
        let path = ()
        let top = 0mm
        for (k, g) in legs.enumerate() {
          let (a, b) = (trace.at(k), trace.at(k + 1))
          path.push(((x(a), top), (x(a), y(k))))
          if a != b { path.push(((x(a), y(k)), (x(b), y(k)))) }
          top = y(k)
        }
        path.push(((x(trace.last()), top), (x(trace.last()), height)))
        // The path is a band of the circle's colour with a dark edge. A copy in black and white drops the colour
        // and keeps the edge, so the path is still a thick one.
        for (from, to) in path { place(line(start: from, end: to, stroke: (paint: edge, thickness: 6.2pt, cap: "round"))) }
        for (from, to) in path { place(line(start: from, end: to, stroke: (paint: colour, thickness: 4.4pt, cap: "round"))) }
        // the dark lines again, thin, so that the ladder still reads on top of the path
        for i in range(1, lines + 1) { place(line(start: (x(i), 0mm), end: (x(i), height), stroke: 0.6pt + edge)) }
        for (k, g) in legs.enumerate() { place(line(start: (x(g), y(k)), end: (x(g + 1), y(k)), stroke: if k >= legs.len() - dashed { (paint: edge, thickness: 0.9pt, dash: (3.4pt, 2.4pt)) } else { 0.6pt + edge })) }
      }
    }),
    if lots != none { stack(dir: ltr, ..lots.map(t => cell(if covered { box(width: 80%, height: 6.4mm, radius: 1mm, fill: tint(colour, 60), stroke: 0.9pt + edge) } else { label(t) }))) })
}

// ---------- the story ----------
// Pictures of the story. Each says what it shows, in a string written from the picture as drawn. A screen reader reads
// these words in place of the picture, and a frame with them stands in where a picture file is missing.
#let SCENES = (
  board: ("stage-9/dc-board.png", "A corridor of a school. Wen pins a printed sheet to a notice board. Adi holds a sealed envelope in one hand and two dice in the other. Mebi sits on top of the board."),
  ladder: ("stage-9/dc-ladder.png", "A classroom. Seoyeon draws a ladder of five lines on a whiteboard, and a sheet of paper covers the foot of it. Dohyun holds a phone. Wen and Adi watch from the front desks. Mebi stands at the board."),
  dice: ("stage-9/dc-dice.png", "A classroom after school. Six dice lie in a row on a desk. Three parents are at the desk and watch, and one of them has his hand by the last die. Mdm Faridah holds a clipboard. Wen and Adi stand behind the desk, and Mebi watches from one end."),
)
#let scene(key, height: 60mm) = picture(SCENES.at(key).at(0), height: height, shows: SCENES.at(key).at(1))
// The people of the story who are not the two leads.
#let faridah(body, side: "left", size: 18mm) = other-says([Mdm Faridah], body, key: "mdm-faridah", side: side, size: size)
#let seoyeon(body, side: "left", size: 18mm) = other-says([Seoyeon], body, key: "seoyeon", side: side, size: size)
#let dohyun(body, side: "right", size: 18mm) = other-says([Dohyun], body, key: "dohyun", side: side, size: size)
#let aunt(body, side: "left", size: 18mm) = other-says([Wen’s aunt], body, key: "wen-aunt", side: side, size: size)
#let FACE = 18mm
#let wen(body, face: "happy", side: "left") = says("wen", body, face: face, side: side, size: FACE)
#let adi(body, face: "happy", side: "right") = says("adi", body, face: face, side: side, size: FACE)
// The twists that the site's mentor notes hold. On the learner's pages these words must not come before the page that tells
// the twist of the story. The build checks.
#let SECRET = ("late entry", "left off", "No reveal", "secret is lost", "lost the secret", "hundred entries", "300 entries", "whole level", "more than one language", "two organisers")
// Mebi's questions, written once. The textbooks ask them, and the Solutions book says what to listen for.
#let ASK = (
  chance: [Your family is one of the entries. Before the draw, what can you know, and what can nobody know?],
  agree: [Wen's sum and the page's count agree. What could still be wrong with both?],
  checks: [The checks caught Adi's row. They did not catch the program's row. Would you let the program choose the winners?],
  guess: [A number looks random to you. Who else has seen it?],
  light: [Nobody can know the number before it is made. Why does a draw need that more than it needs speed?],
  trust: [In each of the three ways, whom does everybody have to believe, and about what?],
  print: [A fingerprint cannot tell you what the list was. So what is it good for?],
  commit: [Adi sealed his number before the dice were rolled. Whom does that protect: the entrants, or Adi?],
  repeat: [Anyone can repeat the draw. How many people have to do it before you believe the result?],
  record: [The organiser pins the fingerprint to a board that only the organiser can reach. Is it published?],
  late: [The list changed, and everybody could see that it changed. Why is that different from a quiet change?],
  insider: [The person who runs the draw is the person you are guarding against. Who checks the checker?],
  fit: [Adi never changed a rule. He only chose when to do things. What does that tell you about a rule?],
  secret: [A secret that you can remember, and a secret that nobody can guess. Can one text be both?],
  pairs: [Every entry has the same chance in both draws. What would you look at to tell the two draws apart?],
  count: [Nobody wanted that shuffle to be unfair. So how would its makers ever have found out?],
  review: [A classmate found a way in. Is that bad news or good news for your draw?],
)

// =====================================================================================================================
// The Activities book: the learner's own pages, for a pencil. The learner tries each thing here first, and reads about it
// afterwards in an area textbook. Every part runs on paper too: an envelope and two dice do the work of the fingerprint,
// as the site's mentor notes say. No page names a twist: the Teaching guide holds all three.
// =====================================================================================================================
#let LH = 9mm
#let lines(n) = wlines(n, height: LH)
#let wl(label) = wline(label: label, height: LH)
// A box to write one number in, in a line of words.
#let nbox(w: 15mm) = box(width: w, height: 8.6mm, radius: 1.5mm, stroke: 1.1pt + edge, fill: white, baseline: 30%)
// A short line to write a word on, in a line of words.
#let gap(w) = box(width: w, height: 0.9em, stroke: (bottom: 0.9pt + edge))
// A table to write in: a head row, then rows of empty cells. cell says what is already printed in a cell, if anything.
#let w-table(head, n, widths, cell: (r, c) => none, h: 9mm, size: 0.84em) = context {
  let colour = cc()
  table(columns: widths, rows: (auto,) + (h,) * n, stroke: 0.8pt + edge, inset: (x: 2mm, y: 1.6mm), align: left + horizon,
    fill: (x, y) => if y == 0 { tint(colour, 55) } else { white },
    ..head.map(c => text(size: size, weight: 700, c)),
    ..range(n).map(r => range(head.len()).map(c => { let v = cell(r, c); if v == none { [] } else { text(size: size, weight: 600, v) } })).flatten())
}
// Choices to ring, inside a line of words.
#let rings(options, gap: 2mm) = options.map(o => box(inset: (x: 3mm, y: 1.7mm), radius: 6mm, stroke: 1pt + rule-colour, o)).join(h(gap))
// Small boxes in rows, to write one digit in each.
#let digit-boxes(n, per: 20, size: 7.2mm, filled: none) = stack(spacing: 1.2mm, ..range(calc.ceil(n / per)).map(r => stack(dir: ltr, spacing: 0.9mm,
  ..range(r * per, calc.min(n, (r + 1) * per)).map(i => box(width: size, height: size, radius: 1mm, stroke: 0.8pt + rule-colour, fill: white,
    if filled != none { align(center + horizon, text(size: 0.84em, features: (), filled.at(i))) })))))
// The pages of the three area textbooks that go with a part of this book, for the foot of a page.
#let read-qua(first, last: none) = read-after("Quantum", first, last: last)
#let read-web(first, last: none) = read-after("Web3", first, last: last)
#let read-cyb(first, last: none) = read-after("Cybersecurity", first, last: last)

#let activities() = {
  let numbered(r, c) = if c == 0 { num(r + 1) } else { none }
  let head-of(p) = plain(nth(all-blocks(build-part(p)), "h", 1).x)
  let kept-list = all-blocks(view(m, "evidence")).find(b => b.t == "marks").items.map(x => x.replace(regex(" \\(\\d+ of \\d+\\)$"), ""))
  let no-devices = plain(nth(inside(site-card(m, "mentor", "With no devices")), "p", 1).x)
  if not no-devices.contains("A sealed envelope does the work of the fingerprint.") or not no-devices.contains("from 1 to " + str(F.envelope.upTo)) or not no-devices.contains("the entries after it on the list get the other places") { panic(m.name + ": the site no longer describes the draw on paper as the books run it") }

  // ---- 1: the mission ----
  let goal = site-card(m, "start", "What you will have at the end")
  let names = all-blocks(view(m, "start")).find(b => b.t == "p" and plain(b.x).starts-with("Do not write full names"))
  if names == none { panic(m.name + ": the site no longer asks the learner to leave out full names") }
  chapter-mark(m.title)
  step("meet")
  ref-mark("d9-meet")
  secret-mark(m.title, SECRET, "d9-meet", "d9-kept")
  mission-title-write(m)
  spread(
    scene("board", height: 60mm),
    par(m.lede),
    wen[Five students from our partner school in Korea visit in November. #cap(num-word(SMP.entries.len())) families in our class have offered to host one of them. There are #num-word(SMP.places) places.],
    adi[#cap(num-word(SMP.entries.len())) families and #num-word(SMP.places) places. Whoever runs that draw will be asked if it was fair.],
    card(title: [#goal.title], {
      set list(spacing: 0.7em)
      list(..nth(inside(goal), "ul", 1).i.map(i => say(m, i.x)))
      par(say(m, nth(inside(goal), "p", 1).x))
    }),
    boxed[#reword(plain(names.x), "on this page", "in this book")])
  pagebreak()

  // ---- 2: try first, read after ----
  ref-mark("d9-how")
  let lessons = nth(inside(site-card(m, "mentor", "Lessons to draw on")), "ul", 1).i
  let ours = lessons.filter(i => not plain(i.x).starts-with("Cyber news pathway"))
  if ours.len() != lessons.len() - 1 { panic(m.name + ": the site's list of lessons to draw on has changed. Read this page again.") }
  page-title(above: [How this mission goes])[Try first, read after]
  spread(
    [In this book you try each thing yourself, with your own sums and your own draw.

    After you have tried, read what Wen and Adi found when they did the same. Their pages are in three textbooks that go by area. Each one gives a name to something that you have just seen for yourself.],
    l-table(([When you have done this], [Read this]), (
      ([Step 4, your sums checked, on #page-of("activities", "d9-cards")], [Quantum textbook, #area-pages("Quantum", "d9-qua", last: "d9-run")]),
      ([A fingerprint by hand, on #page-of("activities", "d9-code")], [Web3 textbook, #area-pages("Web3", "d9-web", last: "d9-print")]),
      ([The draw on paper and on the site, on #pages-of("activities", "d9-envelope", last: "d9-draw")], [Web3 textbook, #area-pages("Web3", "d9-commit")]),
      ([Your own program, on #pages-of("activities", "d9-python", last: "d9-python2")], [Web3 textbook, #area-pages("Web3", "d9-repeat", last: "d9-record")]),
      ([Three places for a number, on #pages-of("activities", "d9-random", last: "d9-checks")], [Quantum textbook, #area-pages("Quantum", "d9-three", last: "d9-light")]),
      ([Your cheating, on #pages-of("activities", "d9-cheat", last: "d9-cheat2")], [Cybersecurity textbook, #area-pages("Cybersecurity", "d9-cyb", last: "d9-guess")]),
      ([The two shuffles, on #pages-of("activities", "d9-shuffle", last: "d9-shuffle2")], [Cybersecurity textbook, #area-pages("Cybersecurity", "d9-count", last: "d9-pairs")]),
      ([The swap, on #page-of("activities", "d9-swap")], [Cybersecurity textbook, #area-pages("Cybersecurity", "d9-review")]),
      ([Step 5, on #page-of("activities", "d9-twist")], [Web3 textbook, #area-pages("Web3", "d9-late", last: "d9-drawn")]),
    ), (1.2fr, 1fr), size: 0.9em),
    card(title: [Short lessons on two other sites], {
      set list(spacing: 0.62em)
      set text(size: 0.92em)
      par[The mission also draws on lessons from other courses. Each lesson is free to open.]
      list(..ours.map(i => [#plain(i.x).replace("the learner’s own program", "your own program")]))
      par[SG Computing Thinkers is at #text(weight: 600)[computing.sg/ctsg]. Python from zero and Better G3 Computing are at #text(weight: 600)[computing.sg/bettercomputing].]
    }))
  pagebreak()

  // ---- 3: meet a parent ----
  ref-mark("d9-ask")
  let parent = site-card(m, "meet", "A parent")
  page-title(above: [Step 1])[#all-blocks(view(m, "meet")).find(b => b.t == "stephead").title]
  spread(
    told("meet", "A draw is fair only when"),
    boxed[#plain(nth(inside(parent), "p", 1).x)],
    wl(lab("meet", "The person")),
    ..("1. ", "2. ", "3. ").map(n => { ask(lab("meet", n)); lines(3) }),
    wen(face: "thinking")[I asked my aunt. She registered my cousin last year. She knew that there was a ballot. She did not know who ran it, or how.])
  pagebreak()

  // ---- 4: a draw of your own ----
  ref-mark("d9-own")
  let own = site-card(m, "meet", "A draw of your own")
  let first = site-card(m, "meet", "Ask first")
  page-title(above: [Step 1])[#own.title]
  spread(
    par(say(m, nth(inside(own), "p", 1).x)),
    wl(lab("meet", "The draw")),
    wl(lab("meet", "The person in charge of it")),
    { ask[How many entries will it have, and how many places?]; lines(1) },
    card(title: [#first.title], { for t in all-blocks(inside(first)).filter(b => b.t == "tick") { tick-line(say(m, t.x)); v(1.6mm) } }),
    adi[Ours is the draw for the host families. Mdm Faridah is in charge of the visit.],
    faridah[I have visited all #num-word(SMP.entries.len()) families, and any #num-word(SMP.places) will do. So yes, your draw may decide it. Tell every family how it works first, and use entry numbers on anything that you pin up.],
    hint[#line-of("meet", "MOE explains the Primary 1 ballot")])
  pagebreak()

  // ---- 5: think first ----
  ref-mark("d9-think")
  step("think-first")
  let how = site-card(m, "think-first", "How the ballot decides")
  let sum = site-card(m, "think-first", "A school to work out")
  page-title(above: [Step 2])[#all-blocks(view(m, "think-first")).find(b => b.t == "stephead").title]
  spread(
    think(title: how.title, {
      par(told("think-first", "Do this step alone"))
      par(say(m, nth(inside(how), "p", 1).x))
      set enum(spacing: 0.55em)
      enum(..nth(inside(how), "ol", 1).i.map(i => [#plain(i.x)]))
      par(say(m, nth(inside(how), "p", 2).x))
    }),
    think(title: sum.title, {
      par(say(m, nth(inside(sum), "p", 1).x))
      site-table(m, nth(inside(sum), "table", 1), widths: (1fr, auto))
    }),
    hint[#plain(nth(inside(how), "p", 3).x) The square code on #page-of("activities", "d9-school") opens the mission’s page, which links to it.])
  pagebreak()

  // ---- 6: the three sums ----
  ref-mark("d9-sums")
  let one = site-card(m, "think-first", "One prediction")
  let idea1 = site-card(m, "think-first", "One idea")
  let guess = inside(one).find(b => b.t == "field")
  let qs = inside(sum).filter(b => b.t == "field")
  if qs.len() != 3 { panic(m.name + ": the school to work out no longer has three questions") }
  // The third sum needs a rule for how the ballot picks, and the site gives it just before the question.
  let pack = plain(nth(inside(sum), "p", 2).x)
  if not pack.starts-with("For question 3, picture the ballot as a pack of cards") { panic(m.name + ": the site no longer says how to picture the ballot for the third sum") }
  page-title(above: [Step 2])[Three sums and one prediction]
  spread(
    ..qs.enumerate().map(((i, q)) => think(title: none, {
      if i == 2 { block(below: 3.6mm, reword(pack, "For question 3, picture", "Picture")) }
      ask(plain(q.label)); wspace(if i == 2 { 23mm } else { 27mm }, label: [My working])
    })),
    think(title: one.title, {
      grid(columns: (1fr, auto), column-gutter: 4mm, align: (left + horizon, right + horizon), [#plain(guess.label)], nbox(w: 22mm))
      v(1mm)
      hint[#guess.hint]
    }),
    think(title: idea1.title, { ask(plain(inside(idea1).find(b => b.t == "field").label)); lines(3) }))
  pagebreak()

  // ---- 7: three ways ----
  ref-mark("d9-ways")
  step("three-ways")
  let ways = ("In front of everyone", "By someone we trust", "So that anyone can check").map(t => site-card(m, "three-ways", t))
  page-title(above: [Step 3])[#all-blocks(view(m, "three-ways")).find(b => b.t == "stephead").title]
  spread(
    told("three-ways", "There is more than one way"),
    ..ways.map(w => card(title: [#w.title], {
      par(say(m, nth(inside(w), "p", 1).x))
      ask(plain(inside(w).find(b => b.t == "field").label))
      lines(2)
    })),
    wl(lab("three-ways", "A fourth way")))
  pagebreak()

  // ---- 8: the way I choose ----
  ref-mark("d9-choose")
  let choice = site-find(m, "three-ways", "radios", "The way I choose")
  page-title(above: [Step 3])[#plain(choice.legend)]
  spread(
    choices(choice.options.map(o => [#plain(o)])),
    { ask(lab("three-ways", "Why this one?")); lines(3) },
    { ask(lab("three-ways", "Why not the others?")); lines(4) },
    adi[Put #num-word(SMP.entries.len()) slips in a box and pull out #num-word(SMP.places) while the families watch. Everyone can follow that.],
    wen(face: "doubtful")[Who will be in the room at four on a school day? My aunt was not in the room for her ballot.],
    [They did not agree. So Adi built a draw for people who are in the room, and Wen built one for people who are not. You will try both.])
  pagebreak()

  // ---- 9: check your answers ----
  ref-mark("d9-cards")
  step("build-and-break")
  let check = site-card(m, "build-and-break", "Check your answers", part: "Chances")
  let why = inside(check).find(b => b.t == "field" and plain(b.label).starts-with("The count and the exact chance"))
  page-title(above: part-no("Chances"))[#check.title]
  spread(
    told("build-and-break", "Check your sums."),
    build(title: "By hand, with a pack of cards", {
      par[Take #BAL.entries cards, one for each entry in the ballot of Step 2. Mark two of them: one is your family’s, and one is a friend’s. Shuffle well, and deal #BAL.places cards, one for each place. Is your card among them? Do it #num-word(F.cards.deals) times.]
      w-table(([Deal], ..range(1, F.cards.deals + 1).map(i => [#i])), 2, (auto,) + (1fr,) * F.cards.deals, cell: (r, c) => if c == 0 { ([My card got a place], [Both cards did]).at(r) } else { none }, h: 9mm)
      block(above: 3mm, { set par(leading: 1.3em); [My card got a place in #nbox(w: 12mm) of #F.cards.deals deals. Both cards got places in #nbox(w: 12mm). With a class, add every pair’s deals: #nbox(w: 14mm) of #nbox(w: 14mm).] })
    }),
    build(title: "On the site: 10,000 ballots", {
      on-site(m.name, "build-and-break", [#text(weight: 700)[On the site: #check.title] #linebreak() #say(m, nth(inside(check), "p", 1).x)], size: 20mm)
      block(above: 3mm, { set par(leading: 1.3em); [Entry 1 got a place in #nbox(w: 20mm) of #group(SCH.runs) ballots. Entries 1 and 2 both got places in #nbox(w: 20mm). In Step 2, I predicted #nbox(w: 20mm).] })
    }),
    { ask(plain(why.label)); lines(2) },
    foot: read-qua("d9-qua", last: "d9-run"))
  pagebreak()

  // ---- 10: one real school ----
  ref-mark("d9-school")
  let real = site-card(m, "build-and-break", "One real school", part: "Chances")
  let fields = inside(real).filter(b => b.t == "box").map(b => b.b).flatten().filter(b => b.t == "box").map(b => b.b).flatten().filter(b => b.t == "field")
  // The year and the group say which ballot the two numbers belong to, so the page asks for both.
  let want = ("School", "Year", "Phase", "Who the ballot was for", "Places in the ballot", "Applicants in it")
  if fields.map(f => plain(f.label)) != want { panic(m.name + ": the card for one real school no longer has these boxes to fill: " + want.join(", ")) }
  page-title(above: part-no("Chances"))[#real.title]
  spread(
    par(say(m, nth(inside(real), "p", 1).x)),
    on-site(m.name, "build-and-break", [#text(weight: 700)[On the site: #real.title] #linebreak() The mission’s page links to MOE’s numbers, and works out the chance from the two that you type. With no screen, ask your mentor for one ballot from MOE’s page: the school, the year, the phase, who the ballot was for, and the two numbers.], size: 20mm),
    build(title: real.title, {
      grid(columns: (1.9fr, 0.8fr, 0.8fr), column-gutter: 5mm, ..fields.slice(0, 3).map(f => wl(plain(f.label))))
      block(above: 1mm, wl(plain(fields.at(3).label)))
      block(above: 1.4mm, hint[#fields.at(3).hint])
      block(above: 1mm, grid(columns: (1.6fr, 1fr), column-gutter: 5mm, ..fields.slice(4).map(f => wl(plain(f.label)))))
      block(above: 4mm, { set par(leading: 1.3em); [One family in that ballot had #nbox(w: 14mm) chances in #nbox(w: 14mm), which is about #nbox(w: 14mm)%.] })
    }),
    { ask(plain(inside(real).filter(b => b.t == "field").last().label)); lines(3) },
    { ask[Show the two numbers to the parent from Step 1. What did they say?]; lines(2) })
  pagebreak()

  // ---- 11: a fingerprint by hand ----
  ref-mark("d9-code")
  let C = F.code
  page-title(above: part-no("Draw"))[A fingerprint by hand]
  spread(
    [The draw that you will build gives a list a fingerprint: a short code that is worked out from the whole list. The real one is too long to work out by hand. So try a small one first, with this rule.],
    boxed[Start with the code #C.start. For each number on the list, multiply the code by #C.times and add the number. If the sum has more than three digits, keep only the last three.],
    build(title: "Work it out", {
      par[The list is #and-list(C.list). The first line is done.]
      w-table(([Number on the list], [Code before × #C.times], [Add the number], [The code now]), C.list.len(), (auto, 1fr, 1fr, auto),
        cell: (r, c) => if c == 0 { num(C.list.at(r)) } else if r == 0 { (none, [#C.start × #C.times = #(C.start * C.times)], [#(C.start * C.times) + #C.list.at(0) = #C.steps.at(0)], num(C.steps.at(0))).at(c) } else { none }, h: 9mm)
      block(above: 3mm, { set par(leading: 1.3em); [The last code is the fingerprint of the list: #nbox(). Change the last number from #C.list.last() to #C.changed.list.last(). The fingerprint is now #nbox().] })
    }),
    build(title: "Now cheat", {
      par[Put the #C.list.last() back. Then change the last two numbers of the list so that the fingerprint comes out the same as before.]
      block(above: 2mm, { set par(leading: 1.3em); [#C.list.at(3) and #C.list.at(4) become #nbox() and #nbox(). The fingerprint is still #nbox().] })
    }),
    { ask[This short code let you change the list and keep the fingerprint. What must the fingerprint of a real draw make hard?]; lines(2) },
    foot: read-web("d9-web", last: "d9-print"))
  pagebreak()

  // ---- 12: a draw on paper ----
  ref-mark("d9-envelope")
  let V = F.envelope
  page-title(above: part-no("Draw"))[A draw on paper]
  spread(
    [Adi’s draw is for people who are in the room. It needs an envelope, a die and a numbered list on the wall.],
    card(title: [How it goes], {
      set enum(spacing: 0.62em)
      enum(
        [The organiser pins up the numbered list of entries.],
        [The organiser writes a secret number from 1 to #V.upTo, seals it in an envelope and signs across the flap. The envelope is pinned up too.],
        [An entrant rolls a die twice. The first roll gives the tens and the second gives the ones: a #V.dice.at(0) and then a #V.dice.at(1) make #V.pub.],
        [The envelope is opened. Add the two numbers.],
        [Count that many places round the list. The list is a ring: after the last entry comes entry 1. The entry where the count stops gets the first place, and the entries after it on the list get the other places.])
    }),
    build(title: "Adi tries it", {
      par[There are #V.entries entries and #V.places places. Adi seals the number #V.secret. Wen rolls a #V.dice.at(0) and then a #V.dice.at(1). The sum is #box[#V.secret + #V.pub = #V.total]. A count of #V.total goes round the list #num-word(V.rounds) times and then #V.stop more, so it stops at entry #V.stop.]
      align(center, entry-row(V.entries, places: V.winners, stop: V.stop))
      par[Entry #V.stop gets the first place. Entries #and-list(V.winners.slice(1)) get the others.]
    }),
    build(title: "Your turn", {
      par[Run it three times with a classmate, on Adi’s list of #V.entries entries and #V.places places. Take turns to be the organiser.]
      w-table(([Draw], [Secret number], [The two rolls make], [Sum], [The count stops at], [Places go to entries]), 3, (auto, auto, auto, auto, auto, 1fr), cell: numbered, h: 9mm)
    }),
    { ask[With this draw, can entries 3 and 9 both get a place? Try it before you answer.]; lines(2) })
  pagebreak()

  // ---- 13: the practice draw ----
  ref-mark("d9-draw")
  let practice = site-card(m, "build-and-break", "The practice draw", part: "Draw")
  let checking = all-blocks(build-part("Draw")).find(b => b.t == "details" and plain(b.summary).starts-with("Checking a draw"))
  if checking == none { panic(m.name + ": the site no longer says how to check a draw that someone else ran") }
  let on-paper = ([The numbered list is pinned up.], [A number is sealed in an envelope, and the envelope is pinned up.], [An entrant rolls the die.], [The envelope is opened.], [The count goes round the list.], [Anyone may count again.])
  page-title(above: part-no("Draw"))[#practice.title]
  spread(
    on-site(m.name, "build-and-break", [#text(weight: 700)[On the site: #practice.title] #linebreak() #reword(plain(nth(inside(practice), "p", 1).x), "It runs on this page", "It runs on the mission’s page")], size: 20mm),
    card(title: [How it works], { set enum(spacing: 0.58em); set text(size: 0.95em); enum(..HOW.map(l => [#l])) }),
    build(title: "My practice draw", {
      set par(leading: 1.35em)
      [I published two fingerprints. They begin #gap(30mm) and #gap(30mm). The public number was #gap(24mm). The winners were #gap(62mm).]
    }),
    {
      par[The draw on paper has the same steps. Beside each line, write the number of the step above that does the same work.]
      w-table(([On paper], [Step]), on-paper.len(), (1fr, 22mm), cell: (r, c) => if c == 0 { on-paper.at(r) } else { none }, h: 7.6mm, size: 0.9em)
    },
    tick-line[I checked a draw that a classmate ran: I typed their list, their secret and their public number, and I got the same winners. With no screen, count a classmate’s draw on paper again.],
    foot: read-web("d9-commit"))
  pagebreak()

  // ---- 14: your own program ----
  ref-mark("d9-python")
  left-mark("The program")
  let own-prog = site-card(m, "build-and-break", "Now write it yourself", part: "Draw")
  let code-lines = SMP.python.split("\n")
  let ln(starts) = { let i = code-lines.position(l => l.starts-with(starts)); if i == none { panic(m.name + ": the program on the site no longer has a line that starts with " + starts) }; i + 1 }
  let indented = code-lines.enumerate().filter(((i, l)) => l.starts-with("    ") and not l.starts-with("     ")).map(((i, l)) => i + 1)
  let spans = (([Line #ln("public =")], 3), ([Lines #ln("entries.sort()") and #ln("list_print =")], 1), ([Line #ln("commitment =")], 2), ([Line #ln("seed =")], 4), ([Lines #ln("scores = []") to #ln("scores.sort()")], 5))
  page-title(above: part-no("Draw"))[#own-prog.title]
  spread(
    par(say(m, nth(inside(own-prog), "p", 1).x)),
    listing(SMP.python),
    card(title: [As you type], {
      set list(spacing: 0.6em)
      set text(size: 0.94em)
      list(
        [Lines #ln("def fingerprint") and #(ln("def fingerprint") + 1) make `fingerprint`. SHA-256 is the name of the rule that it uses. Nobody works that rule out by hand, and you do not need to know how it works inside.],
        [`"\n"` is one character: a new line. So line #ln("list_print =") joins the list with one entry on each line.],
        [The spaces at the start of lines #and-list(indented) matter. Type four.])
    }),
    {
      par[Which of the six steps on #page-of("activities", "d9-draw") does each of these do? Write the number of the step.]
      w-table(spans.map(s => s.at(0)), 1, (1fr,) * spans.len(), h: 9mm, size: 0.88em)
    })
  pagebreak()

  // ---- 15: does it agree? ----
  ref-mark("d9-python2")
  let notes = nth(inside(own-prog), "ul", 1).i
  let agree = inside(own-prog).find(b => b.t == "pick")
  let bug-field = inside(own-prog).find(b => b.t == "field")
  page-title(above: part-no("Draw"))[Does it agree?]
  spread(
    card(title: [What five of the lines do], { set list(spacing: 0.6em); set text(size: 0.94em); list(..notes.map(i => say(m, i.x))) }),
    par(reword(plain(nth(inside(own-prog), "p", 2).x), "as this page", "as the mission’s page")),
    printed("List: " + SMP.listPrint, "Commitment: " + SMP.commitment, size: 0.95em),
    adi(face: "surprised")[Mine printed Wen’s commitment, and five other winners. So one of us had a bug.],
    { ask(plain(agree.label).replace("this page", "the mission’s page")); choices(agree.options.map(o => [#o])) },
    { ask(plain(bug-field.label)); lines(2) },
    {
      par[Now change one character at a time. Before each run, predict what will change. Write _same_ or _changes_.]
      w-table(([I change], [The list’s fingerprint], [The commitment], [The winners]), 3, (2.1fr, 1fr, 1fr, 1fr),
        cell: (r, c) => if c == 0 { ([One entry: #SMP.changed.from becomes #SMP.changed.to], [The secret: …#SMP.secret.slice(-4) becomes …#SMP.otherSecret.secret.slice(-4)], [The public number: #SMP.pub becomes #SMP.otherPub.pub]).at(r) } else { none }, h: 9mm, size: 0.88em)
    },
    foot: read-web("d9-repeat", last: "d9-record"))
  pagebreak()

  // ---- 16: where do the numbers come from? ----
  ref-mark("d9-random")
  left-mark("Three places for a number")
  let H = F.hand
  let SRC = F.sources
  let where-head = all-blocks(build-part("Randomness")).find(b => b.t == "h" and plain(b.x).starts-with("Where do the numbers"))
  let person = site-card(m, "build-and-break", "A person", part: "Randomness")
  let program = site-card(m, "build-and-break", "A program", part: "Randomness")
  let quantum = site-card(m, "build-and-break", "A quantum device", part: "Randomness")
  page-title(above: part-no("Randomness"))[#plain(where-head.x)]
  spread(
    told("build-and-break", "Your draw needs two numbers", part: "Randomness"),
    build(title: person.title, {
      par[Write #SRC.person.n digits, as randomly as you can. Do not stop to plan.]
      digit-boxes(SRC.person.n, per: 20, size: 6.6mm)
      block(above: 3mm, { set par(leading: 1.3em); [Now count along your row. A digit is the same as the one before it #nbox(w: 12mm) times. It is one more or one less than the one before it #nbox(w: 12mm) times.] })
      block(above: 2.4mm, hint[A classmate covers your row, uncovers one digit at a time, and guesses the next digit before they look. They were right #gap(12mm) times out of #(SRC.person.n - 1). By luck alone, a guesser is right about #SRC.fair.one times.])
    }),
    build(title: [#program.title, by hand], {
      par[A program can make numbers that look random. Here is a small one. Start from #H.start. Each time, multiply the last number by #H.times, add #H.add and keep the last two digits.]
      w-table(([Step], ..range(1, H.values.len() + 1).map(i => [#i])), 2, (auto,) + (1fr,) * H.values.len(), cell: (r, c) => if c == 0 { ([Number], [Its last digit]).at(r) } else if c == 1 { (num(H.values.at(0)), num(H.units.at(0))).at(r) } else { none }, h: 8.6mm)
      block(above: 3.6mm, { ask[What do you see in the row of last digits?]; lines(1) })
      block(above: 2.6mm, { ask[Start from #H.start again. What changes?]; lines(1) })
    }),
    on-site(m.name, "build-and-break", [#text(weight: 700)[On the site: #plain(where-head.x)] #linebreak() Tap your #SRC.person.n digits into the page. Give the page’s program a starting number, and then the same one again. The page also links to a public beacon, which makes numbers from pairs of photons. Copy one value from it into the page.], size: 20mm))
  pagebreak()

  // ---- 17: the same three checks ----
  ref-mark("d9-checks")
  let three = site-card(m, "build-and-break", "The same three checks on each", part: "Randomness")
  let choose = site-card(m, "build-and-break", "Choose", part: "Randomness")
  let picks = inside(choose).filter(b => b.t == "pick")
  let two-q = inside(person).filter(b => b.t == "field").map(f => plain(f.label))
  if two-q.len() != 2 or picks.len() != 2 { panic(m.name + ": the Randomness part no longer asks two questions of each place and two choices at the end") }
  page-title(above: part-no("Randomness"))[#three.title]
  spread(
    {
      par[The page runs three checks on #SRC.person.n digits from each place. Copy what it shows.]
      w-table(([From], [Neighbours the same #linebreak() #text(weight: 400)[(fair: about #SRC.fair.same)]], [Neighbours one apart #linebreak() #text(weight: 400)[(fair: about #SRC.fair.apart)]], [Best guesser, right #linebreak() #text(weight: 400)[(luck: about #SRC.fair.luck)]]), 3, (1.3fr, 1fr, 1fr, 1fr),
        cell: (r, c) => if c == 0 { ([A person: my row], [A program: the page’s], [A quantum device: the beacon]).at(r) } else { none }, h: 9mm, size: 0.86em)
      block(above: 2mm, hint[#plain(nth(inside(three), "p", 1).x) Luck gives one guesser about #SRC.fair.one, and the best of three about #SRC.fair.luck, because the best is picked after the row is known. With no screen, roll a die #SRC.person.n times for a second row. For a die, a fair row has about #SRC.die.same neighbours the same and about #SRC.die.apart one apart.])
    },
    {
      par[The checks look at the digits. These two questions look at where the digits came from.]
      w-table(([A number from], ..two-q.map(q => [#q])), 4, (1fr, 1.5fr, 1.5fr), cell: (r, c) => if c == 0 { ([A person], [A program], [A quantum device], [Dice rolled in front of everyone]).at(r) } else { none }, h: 10.6mm, size: 0.88em)
    },
    build(title: choose.title, {
      par(say(m, nth(inside(choose), "p", 1).x))
      for pk in picks { block(above: 3mm, { text(weight: 600, plain(pk.label)); v(1mm, weak: true); rings(pk.options.map(o => text(size: 0.9em, o))) }) }
      block(above: 3mm, { ask(plain(inside(choose).find(b => b.t == "field").label)); lines(2) })
    }),
    foot: read-qua("d9-three", last: "d9-light"))
  pagebreak()

  // ---- 18: now cheat ----
  ref-mark("d9-cheat")
  left-mark("Now cheat")
  let cheat-head = all-blocks(build-part("Break")).find(b => b.t == "h" and plain(b.x) == "Now cheat")
  if cheat-head == none { panic(m.name + ": the Break part no longer opens with Now cheat") }
  let change = site-card(m, "build-and-break", "Change something after publishing", part: "Break")
  let rule = line-of("build-and-break", "Rig only practice draws", part: "Break")
  let rule-1 = rule.slice(0, rule.position(". ") + 1)
  page-title(above: part-no("Break"))[#plain(cheat-head.x)]
  spread(
    par(reword(line-of("build-and-break", "You are the organiser, and you want a friend to win", part: "Break"), "Try each of these on the practice draw.", "Try each of these, on paper and on the practice draw.")),
    boxed[#rule-1],
    adi[I am the organiser now. Try to catch me.],
    build(title: change.title, {
      par[On the site: #say(m, nth(inside(change), "p", 1).x)]
      for t in all-blocks(inside(change)).filter(b => b.t == "tick") { v(1.4mm); tick-line(say(m, t.x)) }
    }),
    build(title: "The same on paper", {
      par[Run the draw on paper again. This time the organiser cheats, and the entrant tries to catch it.]
      w-table(([The organiser tries this], [What caught it? If nothing did, what would?]), 3, (1fr, 1.4fr), cell: (r, c) => if c == 0 { ([Changes one entry on the pinned list.], [Opens the envelope alone and seals another number.], [Rolls the die alone, with nobody watching.]).at(r) } else { none }, h: 14mm, size: 0.9em)
    }),
    { ask[Which of the three is the hardest to catch? Why?]; lines(2) })
  pagebreak()

  // ---- 19: choose the secret to suit a friend ----
  ref-mark("d9-cheat2")
  let suit = site-card(m, "build-and-break", "Choose the secret to suit a friend", part: "Break")
  let LT = V.late
  page-title(above: part-no("Break"))[#suit.title]
  spread(
    par(say(m, nth(inside(suit), "p", 1).x)),
    build(title: "On paper", {
      par[Use the draw on paper, with #V.entries entries. The organiser wants entry #LT.friend to get the first place.]
      block(above: 3mm, { ask[1. There is no die. The sum is the secret number alone. Write three numbers that the organiser could seal.]; lines(1) })
      block(above: 3mm, { ask[2. Now there is a die, but it is rolled first: a #V.dice.at(0) and then a #V.dice.at(1). The organiser seals the envelope afterwards. Write three numbers that put entry #LT.friend first.]; lines(1) })
      block(above: 3mm, { ask[3. Now the envelope is sealed and pinned up first, with #V.sealedFirst.secret in it. Then the die is rolled twice. #V.rolls rolls can come. Which of them put entry #LT.friend first?]; block(above: 1mm, below: 1mm, hint[A roll has two digits, and each is from 1 to 6.]); lines(1) })
    }),
    build(title: "On the site", {
      set par(leading: 1.3em)
      [Choose an entry to favour, and press the button. The page found a secret that puts it first after #nbox(w: 14mm) tries. Then type what the dice showed. The entry is now in place #nbox(w: 14mm).]
    }),
    { ask[In sum 2 the organiser could choose. In sum 3 the organiser could only hope. The rules were the same. What was different?]; lines(2) },
    foot: read-cyb("d9-cyb", last: "d9-guess"))
  pagebreak()

  // ---- 20: a shuffle that looks fair ----
  ref-mark("d9-shuffle")
  left-mark("The two shuffles")
  let shuf = site-card(m, "build-and-break", "A shuffle that looks fair", part: "Break")
  let SH = F.shuffles
  let start-order = SH.names.join("")
  // A table to follow a shuffle by hand. The first row is done. after-i names the swaps, in the order in which the shuffle makes them.
  let follow(rows, after-i, done: 1, fixed: 0, h: 8mm) = w-table(([Picks of j], ..after-i.map(i => [After i = #i])), rows.len(), (auto,) + (1fr,) * after-i.len(),
    cell: (r, c) => if c == 0 { text(features: (), rows.at(r).js.map(str).join(", ")) } else if r < done or c <= fixed { text(features: (), weight: if c == after-i.len() { 700 } else { 400 }, rows.at(r).after.at(c - 1)) } else { none }, h: h, size: 0.88em)
  page-title(above: part-no("Break"))[#shuf.title]
  spread(
    par(say(m, nth(inside(shuf), "p", 1).x)),
    listing(SHUFFLE-CODE, size: 0.94em),
    hint[Positions are counted from 0, so A is at position 0. The line `names[i], names[j] = names[j], names[i]` swaps the names at positions i and j. `secrets.randbelow(n)` gives a number from 0 to n − 1 that nobody can guess.],
    build(title: [Follow `shuffle_b` by hand], {
      par[Start each time from #start-order. With three names, `shuffle_b` picks j twice: first for i = 2, where j can be 0, 1 or 2, and then for i = 1, where j can be 0 or 1. So it can go in #SH.b.ways ways. Write the order after each swap. The first way is done.]
      follow(SH.b.rows, (2, 1))
    }))
  pagebreak()

  // ---- 21: count the ways ----
  ref-mark("d9-shuffle2")
  let first-nine = SH.a.rows.filter(r => r.js.at(0) == 0)
  let others = (1, 2).map(j0 => SH.a.rows.filter(r => r.js.at(0) == j0))
  if first-nine.len() != 9 or others.any(o => o.len() != 9) { panic(m.name + ": shuffle A should go in nine ways for each first pick") }
  let fair-q = inside(shuf).find(b => b.t == "field")
  page-title(above: part-no("Break"))[Count the ways]
  spread(
    build(title: [Follow `shuffle_a` by hand], {
      par[`shuffle_a` picks j three times, for i = 0, 1 and 2, and each pick can be 0, 1 or 2. So it can go in #SH.a.ways ways. Here are the nine ways in which the first pick is 0. Write the order after each swap.]
      grid(columns: (1fr, 1fr), column-gutter: 4mm, follow(first-nine.slice(0, 5), (0, 1, 2), fixed: 1), follow(first-nine.slice(5), (0, 1, 2), done: 0, fixed: 1))
      block(above: 2.6mm, { set text(size: 0.9em); set par(leading: 0.6em)
        [The other #(SH.a.ways - 9) ways end like this. #others.enumerate().map(((k, rows)) => [First pick #(k + 1): #text(features: (), rows.map(r => r.order).join(", ")).]).join([ ])] })
    }),
    {
      par[Now count. In how many of its #SH.a.ways ways does `shuffle_a` end in each order? And `shuffle_b`, in its #SH.b.ways ways?]
      w-table(([The order at the end], ..SH.orders.map(o => text(features: (), o))), 2, (1.6fr,) + (1fr,) * SH.orders.len(), cell: (r, c) => if c == 0 { ([Ways of `shuffle_a`], [Ways of `shuffle_b`]).at(r) } else { none }, h: 9mm, size: 0.88em)
    },
    { ask(plain(fair-q.label)); lines(3) },
    tick-line[On the site, I ran each shuffle #group(SH.runs) times on #start-order. The shares show the same pattern as my table.],
    foot: read-cyb("d9-count", last: "d9-pairs"))
  pagebreak()

  // ---- 22: swap with a classmate ----
  ref-mark("d9-swap")
  left-mark("Swap with a classmate")
  let tries = site-find(m, "build-and-break", "radios", "Things to try", part: "Break")
  let report = site-find(m, "build-and-break", "field", "My report on theirs", part: "Break")
  let headings = all-blocks(build-part("Break")).filter(b => b.t == "h").map(b => plain(b.x))
  if not headings.contains("Swap with a classmate") or not headings.contains("Each time you used AI") { panic(m.name + ": the Break part no longer has the swap and the log of AI use") }
  page-title(above: part-no("Break"))[Swap with a classmate]
  spread(
    [#line-of("build-and-break", "Give your own Python draw to a classmate", part: "Break") With no computer, swap your draws on paper, with the steps that each of you wrote for them.],
    card(title: [#plain(tries.legend)], { set block(spacing: 2.2mm); for o in tries.options { tick-line[#plain(o)] } }),
    { ask(lab("build-and-break", "What my classmate found in my draw", part: "Break")); lines(4) },
    { ask(plain(report.label)); block(below: 1mm, hint[#report.hint]); lines(4) },
    foot: read-cyb("d9-review"))
  pagebreak()

  // ---- 23: each time you used AI ----
  ref-mark("d9-log")
  let log-heads = ("What I asked the AI", "What I kept", "What I threw away, and why").map(f => lab("build-and-break", f, part: "Break"))
  let wens = ([What does `hexdigest()` give back?], [Its answer: 64 characters, each from 0 to 9 or a to f. I printed one fingerprint and counted.], [Its offer to write the whole draw for me. The mission asks me to write it, and I have to explain every line.])
  page-title(above: [All through the mission])[Each time you used AI]
  spread(
    [#line-of("build-and-break", "Write one entry each time you use an AI tool", part: "Break") The first entry is Wen’s.],
    w-table(log-heads.map(l => [#l]), 6, (1fr, 1fr, 1.1fr), h: 24mm, cell: (r, c) => if r == 0 { text(style: "italic", wens.at(c)) } else { none }),
    hint[If you used no AI tool at all, write that here. It is an answer too.])
  pagebreak()

  // ---- 24: a ladder on the board ----
  ref-mark("d9-ladder")
  left-mark("The ladder")
  let LD = F.ladder
  let five = range(1, LD.lines + 1).map(str)
  page-title(above: [An exchange week, for the open hours])[A ladder on the board]
  spread(
    scene("ladder", height: 52mm),
    [In June the class spent a week at their partner school in Korea. On the second day, five students of the host class had to share out five jobs for a class party. One of the jobs was to pay for the snacks.],
    adi[At home we would play scissors paper stone for it.],
    seoyeon[Gawi-bawi-bo? We play it too. With five people and five jobs it takes too long. So we climb a ladder.],
    [Seoyeon drew #num-word(LD.lines) lines down the board and wrote a job at the foot of each. She covered the jobs with a sheet of paper and drew #num-word(LD.drawn.len()) legs between the lines. Then each of the five added one leg, wherever they liked. In Korea the game is called sadaritagi, which means ladder climbing. It is also played in Japan and in China.],
    grid(columns: (auto, 1fr), column-gutter: 9mm, align: (center + horizon, left + horizon),
      ladder(LD.lines, LD.legs, width: 64mm, height: 52mm, dashed: LD.added.len(), trace: LD.path, tops: five, lots: five),
      {
        par[Here is the ladder with the paper taken away, and with numbers for the jobs. Start at the top of a line and go down. At every leg that you meet, cross it. Then go down again. The dashed legs are the ones that the players added.]
        par[The thick path starts at line 1 and ends at lot #LD.ends.at(0). Trace the other four with a pencil.]
        w-table(([Line], ..five.slice(1).map(l => [#l])), 1, (auto,) + (1fr,) * (LD.lines - 1), cell: (r, c) => if c == 0 { [Ends at lot] } else { none }, h: 9mm)
      }))
  pagebreak()

  // ---- 25: what can a ladder do? ----
  ref-mark("d9-ladder2")
  let four = range(1, 5).map(str)
  page-title(above: [An exchange week, for the open hours])[What can a ladder do?]
  spread(
    [Dohyun said that an app on his phone does the same thing faster.],
    wen(face: "doubtful")[On the board I can follow my own line. In the app, who can?],
    grid(columns: (1fr, 1fr), column-gutter: 5mm,
      build(title: "Two lines, one lot?", {
        par[Draw legs on this ladder. Try to make two lines end at the same lot.]
        align(center, ladder(4, (), width: 44mm, height: 42.4mm, tops: four, lots: four))
        block(above: 2.6mm, { ask[Could you? Why?]; lines(2) })
      }),
      build(title: "The last leg", {
        par[Nothing is covered here. You add the last leg, and you want line #LD.open.want.line to end at lot #LD.open.want.lot. Draw one leg that does it.]
        align(center, ladder(LD.lines, LD.open.legs, width: 50mm, height: 32mm, tops: five, lots: five))
        block(above: 2.6mm, { ask[So what must stay covered, and until when?]; lines(2) })
      })),
    { set par(leading: 1.35em); [Look back at the three ways on #page-of("activities", "d9-ways"). The ladder on the board is the way called #gap(48mm). The app is the way called #gap(48mm).] },
    { set par(leading: 1.35em); [In the ladder, the work of Adi’s sealed envelope is done by #gap(52mm). The work of the die is done by #gap(52mm).] },
    { ask[Seoyeon drew #num-word(LD.drawn.len()) legs before the players added theirs. With #num-word(LD.drawn.len()) legs only, can line 1 end at lot #LD.lines? Can it with three?]; lines(2) })
  pagebreak()

  // ---- 26: the twist ----
  ref-mark("d9-twist")
  step("twist")
  page-title(above: [Step 5])[#all-blocks(view(m, "twist")).find(b => b.t == "stephead").title]
  spread(
    twist(title: "The twist", par(told("twist", "Something is about to change."))),
    ..("What changed", "What I will keep", "What I will change", "Why").map(f => { ask(lab("twist", f)); lines(3) }),
    block(width: 100%, inset: (x: 3.4mm, y: 2.2mm), radius: R, stroke: (paint: edge, thickness: 0.9pt, dash: (4pt, 3pt)),
      grid(columns: (auto, 1fr), column-gutter: 0.6em, align: (left + horizon, left + horizon), chip("Web3", size: 0.7em),
        text(size: 0.86em, weight: 600)[When you have answered the twist, read: Web3 textbook, #area-pages("Web3", "d9-late", last: "d9-drawn"). Your mentor will say when.])))
  pagebreak()

  // ---- 27: run the real draw ----
  ref-mark("d9-real")
  step("explain")
  let ex = all-blocks(view(m, "explain"))
  let hs = ex.filter(b => b.t == "h").map(b => plain(b.x))
  if hs != ("Run the real draw", "One page for parents", "Say it aloud", "Hand it over", "What next?") { panic(m.name + ": the parts of Step 6 on the site have changed. Read these pages again.") }
  page-title(above: [Step 6])[#hs.at(0)]
  // The site names two ways that an entrant can check, and says when not to run the draw at all.
  let pass = ex.find(b => b.t == "ul")
  if pass.i.len() != 2 or not plain(pass.i.at(0).x).starts-with("In front of everyone, with numbered slips.") { panic(m.name + ": the site no longer gives two ways to run the real draw, with the slips first") }
  let did = site-find(m, "explain", "radios", "What I did")
  if did.options.len() != 3 { panic(m.name + ": the real draw on the site no longer has three endings") }
  let said = lab("explain", "What they said")
  spread(
    {
      par(told("explain", "Run the draw that you found in Step 1"))
      set list(spacing: 0.75em)
      // In a book, “this page” would be the sheet of paper, so the second way names the mission's page.
      list(..pass.i.enumerate().map(((k, i)) => [#strong(i.x.at(0).s)#(if k == 1 { reword(i.x.at(1).s, "agrees with this page", "agrees with the mission’s page") } else { i.x.at(1).s })]))
      par[#line-of("explain", "Do not run it if") Keep the draw with the envelope for practice: it gives places to neighbours on the list (#page-of("activities", "d9-envelope")).]
      block(above: 3.4mm, tick-line[I looked again at the three ticks on #page-of("activities", "d9-own"). All three are still true.])
    },
    build(title: "My record of the real draw", {
      block(above: 1mm, { text(weight: 600)[#reword(plain(did.legend), "What I did.", "What I did. Ring one.")]; v(1.6mm, weak: true); rings(did.options.map(o => text(size: 0.9em, plain(o)))) })
      for f in ("What I published or pinned up", "How the slips were drawn") { block(above: 2.6mm, { ask(lab("explain", f)); lines(1) }) }
      block(above: 2.6mm, { ask[#lab("explain", "An entrant who checked the result"), and #(lower(said.first()) + said.slice(1))]; lines(2) })
      block(above: 2.6mm, { ask(lab("explain", "If I did not run it")); lines(2) })
    }),
    wen[Mdm Faridah chose my draw for the host families, because not every parent can come to school at four. The public number came from Adi’s dice, rolled in the classroom by one parent while another watched and signed.],
    adi[So each of us was right about something. People in the room believe dice. People outside the room can check fingerprints.])
  pagebreak()

  // ---- 28 and 29: one page for parents ----
  ref-mark("d9-parents")
  left-mark("One page for parents")
  let aim = line-of("explain", "0 words.")
  if not aim.contains("Aim for under 250.") { panic(m.name + ": the site no longer asks for a page of under 250 words") }
  page-title(above: [Step 6])[#hs.at(1)]
  spread(
    told("explain", "Write for the parent you met in Step 1"),
    { ask(lab("explain", "My explanation")); block(below: 1mm, hint[Aim for under 250 words.]); lines(21) })
  pagebreak()

  ref-mark("d9-parents2")
  page-title(above: [Step 6])[Try it on the parent]
  spread(
    boxed[#line-of("explain", "A clever draw that a parent cannot check")],
    { ask(lab("explain", "What happened when the parent tried it")); lines(4) },
    { ask(lab("explain", "What I changed afterwards")); lines(4) },
    wen(face: "doubtful")[My aunt stopped at the word fingerprint. She thought that I meant her thumb.],
    aunt[Tell me what to do first, and what I should see. You can leave out how it works.],
    wen[So my second page starts with three steps, and with a picture of what the screen shows.])
  pagebreak()

  // ---- 30: say it aloud, and hand it over ----
  ref-mark("d9-aloud")
  let note-next = site-find(m, "explain", "field", "A note for the person")
  let next = site-card(m, "explain", "What next?")
  page-title(above: [Step 6])[#hs.at(2)]
  spread(
    told("explain", "Explain your draw to a friend"),
    explain(title: "Say these four things", {
      set list(spacing: 0.7em)
      list(..ex.filter(b => b.t == "ul").find(b => plain(b.i.at(0).x).starts-with("What a family")).i.map(i => [#plain(i.x)]))
    }),
    { ask(lab("explain", "The cheat I will show")); lines(2) },
    { ask(lab("explain", "What I am still unsure of")); lines(2) },
    wl(lab("explain", "I explained it to")),
    { sub-title(hs.at(3), level: 3, bookmarked: false); ask(plain(note-next.label)); block(below: 1mm, hint[#note-next.hint]); lines(3) },
    keep(title: next.title, { ask(plain(inside(next).find(b => b.t == "field").label)); lines(2) }))
  pagebreak()

  // ---- 31: my evidence ----
  ref-mark("d9-kept")
  let where = ("d9-cards", "d9-school", "d9-draw", "d9-python2", "d9-checks", "d9-cheat", "d9-real", "d9-parents2", "d9-sums", "d9-swap", "d9-log", "d9-aloud")
  if kept-list.len() != where.len() { panic(m.name + ": the site's list of evidence has changed. Match the pages in book.typ to it.") }
  let level = first-sentence(plain(nth(inside(site-card(m, "mentor", "What to look for")), "p", 1).x))
  page-title[#all-blocks(view(m, "evidence")).find(b => b.t == "stephead").title]
  spread(
    kept-keys(),
    keep(title: "My evidence", stack(spacing: 2.5mm, ..kept-list.zip(where).map(((words, key)) => grid(columns: (auto, 1fr, auto), column-gutter: 0.6em, align: (left + horizon, left + horizon, right + horizon),
      box(width: 1.3em, height: 1.3em, radius: 0.22em, stroke: 1.1pt + edge, fill: white), words, text(size: 0.8em, weight: 600, fill: quiet, page-of("activities", key)))))),
    trusted[#reword(level, "This mission gives evidence for one thing a learner can be trusted to do by the end of Stage 10: s", "S")],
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
// A fraction worked out from two fractions: (a, b) and (c, d) give a × c over b × d.
#let times(p, q) = (p.at(0) * q.at(0), p.at(1) * q.at(1))
#let pct-of(pair) = calc.round(pair.at(0) * 100 / pair.at(1))
// The ways a small draw can end, as boxes of letters. A marked way is tinted and has a thick edge, which a copy keeps.
#let ends-row(sets, mark: none) = context stack(dir: ltr, spacing: 4mm, ..sets.map(s => box(inset: (x: 3.4mm, y: 2.2mm), radius: 1.5mm,
  fill: if mark != none and mark.contains(s) { tint(cc(), 70) } else { white }, stroke: (if mark != none and mark.contains(s) { 2.2pt } else { 1pt }) + edge, text(weight: 700, features: (), s.clusters().join(h(0.5em))))))
// A row of digits as text, in lines of twenty.
#let digit-lines(digits, per: 20) = printed(..range(calc.ceil(digits.len() / per)).map(r => digits.slice(r * per, calc.min(digits.len(), (r + 1) * per)).clusters().join(" ")), size: 0.92em)

// =====================================================================================================================
// The Quantum textbook, Part 2: a chapter for this mission. Five pages, read in two sittings: the first two after the
// learner has checked their sums, and the last three after they have compared three places a number can come from.
// The chapter keeps to what this mission needs of the area: a chance, and a number that nobody can guess.
// =====================================================================================================================
#let QUA-CHAPTER = "A number that nobody can guess"
#let quantum() = {
  let EN = F.envelope
  let T = F.tiny
  let C = F.cards
  let SO = F.sources
  let P = SO.person
  let G = SO.program
  let H = F.hand
  let B = F.beacon
  let second = (EN.each.at(0) - 1, EN.each.at(1) - 1)
  if times(EN.each, second).at(0) * EN.pairScore.lowest.at(1) != times(EN.each, second).at(1) * EN.pairScore.lowest.at(0) { panic(m.name + ": the chance that two families both host is no longer the one that the Quantum pages work out") }
  if not (C.wen.range.at(0) <= SCH.one.pct1 and SCH.one.pct1 <= C.wen.range.at(1)) or C.missed != 0 { panic(m.name + ": a range from the cards no longer holds the exact chance. Read the page on counting again.") }

  // ---- the chapter starts: one family's chance, and two ----
  chapter-mark(QUA-CHAPTER)
  ref-mark("d9-qua")
  secret-mark(m.title, SECRET, "d9-qua", "d9-light")
  chapter-title(QUA-CHAPTER)
  spread(
    [A draw gives every entry a chance, and it needs a number that nobody can guess. This chapter is about both. It starts with the chance.],
    [#cap(num-word(EN.entries)) families have offered to host a visitor from Korea, and there are #num-word(EN.places) places. Wen’s family is one of the #num-word(EN.entries). Adi’s is another.],
    adi[One family has #EN.places chances in #EN.entries. So for both of our families it is #frac(EN.each) × #frac(EN.each). That is #frac(times(EN.each, EN.each)), about #pc(pct-of(times(EN.each, EN.each))).],
    wen(face: "doubtful")[If your family has a place, are there still #num-word(EN.places) places left for mine?],
    [There are not. To see what that does, take the smallest draw with the same catch: #num-word(T.entries) entries, A, B and C, and #num-word(T.places) places. It can end in #num-word(T.count) ways.],
    align(center, ends-row(T.sets, mark: (T.sets.at(0),))),
    [A has a place in #T.withA of the #T.count ways, so its chance is #frac(T.one). So is B’s. Adi’s way gives #frac(T.one) × #frac(T.one) = #frac(T.sameTwice) for both. But A and B both have a place in only #T.withBoth of the #T.count ways, the marked one. The chance is #frac(T.both).],
    idea-of("chance/both-of-two", "Quantum")[For A and B that is #frac(T.one) × #frac(T.second) = #frac(T.both). For the two families it is #frac(EN.each) × #frac(second) = #frac(times(EN.each, second)), which is #frac(EN.pairScore.lowest), about #pc(EN.pairScore.pct).],
    mebi-asks(ASK.chance),
    foot: now-try([Now look again at your own three sums], "d9-sums"))
  pagebreak()

  // ---- count it, then compare ----
  ref-mark("d9-run")
  page-title[Count it, then compare]
  let rate(t) = [#dec1(t.pct1)%]
  let between(t) = [#pc(calc.round(t.range.at(0))) and #pc(calc.round(t.range.at(1)))]
  spread(
    [The school in your Activities book has a ballot of #BAL.entries entries for #BAL.places places. Wen’s sum gave one family #BAL.places chances in #BAL.entries, about #pc(SCH.one.pct). Then she checked it the slow way. She took #C.pack cards, marked one as her family’s, shuffled, and dealt #C.dealt. She did it #num-word(C.deals) times. The ticked boxes are the deals in which her card got a place.],
    align(center, entry-row(C.deals, places: range(1, C.deals + 1).filter(i => C.wen.got.at(i - 1)), size: 8.6mm)),
    adi(face: "surprised")[#cap(num-word(C.wen.one)) in ten is #pc(calc.round(C.wen.pct1)). Your sum says #pc(SCH.one.pct). One of the two is wrong.],
    recall("chance/rough-range", STAGE, [Ten deals are a small test. What range goes with #C.wen.one in #C.deals?]),
    l-table(([Counted by], [Times], [A place], [Rate], [The real rate is probably between]), (
      ([Wen, with cards], [#C.wen.runs], [#C.wen.one], rate(C.wen), between(C.wen)),
      ([Her class, in #C.pairs pairs], [#C.all.runs], [#C.all.one], rate(C.all), between(C.all)),
      ([The mission’s page], [#group(C.big.runs)], [#group(C.big.one)], rate(C.big), between(C.big)),
    ), (1.5fr, 0.7fr, 0.7fr, 0.7fr, 1.6fr), size: 0.9em, pad: 1.7mm),
    [The sum says #dec1(SCH.one.pct1)%, and all three ranges hold it. So nothing was wrong: #C.wen.one in #C.deals was luck. In the class, the pairs’ counts ran from #C.least in #C.deals to #C.most in #C.deals. #made-up[The class’s deals are made up for this story. Yours will be your own.]],
    idea-of("evidence/two-ways-agree", "Quantum")[The count cannot tell #dec1(SCH.one.pct1)% from #dec1(C.big.pct1)%. The sum can. But suppose Wen had sent the whole school to the ballot: #SCH.places places for #SCH.applicants applicants. She would have dealt #SCH.places cards from #SCH.applicants, and her sum and her cards would both have said about #pc(SCH.slips.wholeSchool.pct). They would have agreed, and both would have been wrong.],
    mebi-asks(ASK.agree),
    foot: now-try([Your own deals, and the page’s #group(C.big.runs) ballots], "d9-cards"))
  pagebreak()

  // ---- a person and a program ----
  ref-mark("d9-three")
  page-title[A person and a program]
  spread(
    [A draw needs two numbers that nobody can guess: the organiser’s secret and the public number. Adi made a row of #P.n digits himself, as randomly as he could. Then he ran the page’s three checks on it, and on #G.n digits from the page’s program.],
    digit-lines(P.digits),
    l-table(([], [Adi’s row], [The page’s program], [A fair row gives about]), (
      ([Neighbours the same], [#P.same], [#G.same], [#SO.fair.same]),
      ([Neighbours one apart], [#P.apart], [#G.apart], [#SO.fair.apart]),
      ([Best guesser right, of #P.of], [#P.best], [#G.best], [#SO.fair.luck]),
    ), (1.5fr, 0.8fr, 1.1fr, 1.2fr), size: 0.9em, pad: 1.7mm),
    recall("chance/no-memory", STAGE, [Adi’s row has no digit twice in a row. What was his hand trying to do?]),
    [Of 1,000 fair rows of #P.n digits, about #SO.noneSame have no neighbours the same. Adi also used each digit #calc.min(..P.counts) to #calc.max(..P.counts) times, as if he were keeping count. So the rule that guesses the digit used least so far was right #P.best times. It was the best of three rules that the page tries. Luck gives the best of three about #SO.fair.luck, and one rule alone about #SO.fair.one.],
    [The program’s row came close to a fair row on all three checks. It makes each number from the one before, by a rule. So does the small program in your Activities book: multiply by #H.times, add #H.add, keep the last two digits. From #H.start its last digits go #H.units.slice(0, 10).map(str).join(", "), and then #H.units.at(10) and #H.units.at(11) again. Start from #H.start once more and the same row comes out. The page’s rule is longer, and it does the same: the starting number #SO.start gives the same #G.n digits every time.],
    idea-of("chance/a-rule-repeats", "Quantum")[],
    mebi-asks(ASK.checks),
    foot: now-try([Your own three rows], "d9-random", last: "d9-checks"))
  pagebreak()

  // ---- who could know the number? ----
  ref-mark("d9-who")
  page-title[Who could know the number?]
  spread(
    [The checks look at the digits. They cannot see who knew the digits beforehand. So Wen and Adi asked two other questions about each place a number can come from. These are their answers. Compare them with yours.],
    l-table(([A number from], [Who could know it before the draw?], [Can anyone check where it came from?]), (
      ([A person], [That person. And a person can be guessed, as Adi’s row was.], [No. It was made in a head.]),
      ([A program with a starting number], [Anyone who knows the starting number.], [Yes, by running it again. But then the checker knows the number too.]),
      ([Dice rolled in front of everyone], [Nobody.], [The people in the room saw it. People outside the room have to believe them.]),
      ([A quantum device], [Nobody, say its makers. The next page looks at that.], [Yes, if it publishes a record with each value.]),
    ), (1.15fr, 1.5fr, 1.7fr), size: 0.9em, at: left + top, pad: 2.2mm),
    idea-of("chance/unguessable", "Quantum")[The two numbers of a draw need this in different ways.],
    { lean("agreement/commit-first", STAGE)
      grid(columns: (1fr, 1fr), column-gutter: 5mm,
        card(inset: 3.8mm, { set par(leading: 0.55em, spacing: 0.7em); text(weight: 700)[The organiser’s secret]; parbreak(); [The organiser knows it, and that is allowed, because the commitment fixes it before the public number exists. Nobody else may be able to guess it before it is revealed.] }),
        card(inset: 3.8mm, { set par(leading: 0.55em, spacing: 0.7em); text(weight: 700)[The public number]; parbreak(); [Nobody may know it when the secret is fixed, least of all the organiser. And everybody must be able to see where it came from.] })) },
    { let said = line-of("build-and-break", "Type the same starting number", part: "Randomness")
      if not ("Python’s random module works in this way", "should not be used for security", "Python’s secrets module starts from numbers that the computer collects").all(x => said.contains(x)) { panic(m.name + ": the site no longer says the same about Python's two modules") }
      [Python has both kinds of program. Its random module makes numbers by a rule from a starting number, with a much longer formula than the page’s. Its manual says that it should not be used for security. Its secrets module starts from numbers that the computer collects for this purpose. The two shuffles in your Activities book use secrets.] },
    mebi-asks(ASK.guess),
    foot: now-try([Your own choice for the two numbers], "d9-checks"))
  pagebreak()

  // ---- numbers from light ----
  ref-mark("d9-light")
  page-title[Numbers from light]
  spread(
    [#say(m, finding("A public quantum source exists"))],
    [NIST is the standards institute of the United States. Its account says this.],
    block(inset: (left: 3mm), stroke: (left: 2pt + hair), list(spacing: 0.85em,
      [Inside a crystal, the device makes photons in pairs. A photon is the smallest amount of light.],
      [The two photons of a pair go through optical fibre to two labs at opposite ends of a hall. Each lab measures one of them.],
      [This happens #group(B.perSecond) times a second. A program at the university turns millions of the results into one value of #B.bits bits.])),
    [Why pairs? The two photons of a pair are entangled. NIST says that their results are more alike than they could be if each photon had carried its answer from the start. A test of this, called a Bell test, is how the beacon shows that its numbers were not fixed beforehand. A program’s numbers are all fixed by its starting number.],
    recall("proof/a-public-record", STAGE, [The beacon gives every set of its data a fingerprint, and links the fingerprints in chains. What can a stranger do with them?]),
    [You cannot run a Bell test at home. You can read the record. In its first #B.days days the beacon tried #group(B.tries) times, and gave a value #group(B.made) times. The other #B.none times it gave none, and its record says so.],
    idea-of("evidence/it-says-when-it-fails", "Quantum")[A source that showed only its #group(B.made) good values would look better, and would give you less to check.],
    [Does a class draw need a beacon? Dice in the classroom give a number that nobody could know, for the people in the room. The beacon does it for people outside the room, if the organiser names beforehand which value it will be: the one published on a named day after the commitment.],
    mebi-asks(ASK.light),
    foot: now-try([Now try to cheat your own draw], "d9-cheat"))
}

// =====================================================================================================================
// The Web3 textbook, Part 2: a chapter for this mission. Seven pages, read in four sittings. The area's question here is
// whether a stranger can be trusted with no middleman. A fingerprint, a commitment and a public record take the place
// of the trusted person. The last two pages tell the twist of the story, so the learner reads them after their own.
// =====================================================================================================================
#let WEB-CHAPTER = "Publish first, reveal after"
// Steps in a row, numbered. A step in strong is tinted and has a thick edge, which a copy keeps.
#let steps-row(steps, strong: ()) = context grid(columns: (1fr,) * steps.len(), column-gutter: 2mm,
  ..steps.enumerate().map(((i, s)) => block(width: 100%, height: 17mm, radius: R, fill: if strong.contains(i + 1) { tint(cc(), 70) } else { white }, stroke: (if strong.contains(i + 1) { 2.2pt } else { 1pt }) + edge, inset: (x: 2mm, y: 1.6mm), {
    set par(leading: 0.42em)
    text(size: 0.74em, weight: 800, fill: edge, features: (), str(i + 1))
    linebreak()
    text(size: 0.78em, weight: 600, s)
  })))
#let web3() = {
  let CO = F.code
  let EN = F.envelope
  let RL = F.real
  let BUG = F.bug
  let SH = F.sha
  let R1 = RL.first
  let R2 = RL.second
  if SMP.order.at(3).score.slice(0, 3) != SMP.order.at(4).score.slice(0, 3) or SMP.order.at(3).score.at(3) == SMP.order.at(4).score.at(3) { panic(m.name + ": the fourth and fifth scores of the sample no longer begin with the same three characters") }
  if not (SMP.changed.prints == (true, false, true) and SMP.otherSecret.prints == (false, true, true) and SMP.otherPub.prints == (false, false, true)) { panic(m.name + ": the three single changes no longer show where the Web3 page says they show") }

  // ---- the chapter starts: whom do you have to believe? ----
  chapter-mark(WEB-CHAPTER)
  ref-mark("d9-web")
  secret-mark(m.title, SECRET, "d9-web", "d9-record")
  chapter-title(WEB-CHAPTER)
  spread(
    [Wen’s aunt registered a child for Primary 1 last year. She knew that there was a ballot. She did not know who ran it, or how. Wen wants the host families to know more than that about her draw.],
    [In Step 3 you sketched three ways to make people trust a draw. Wen and Adi asked the same two questions of each.],
    l-table(([The way], [Whom does an entrant have to believe?], [Who can check?]), (
      ([In front of everyone], [The hand that draws the slips.], [The people in the room, while it happens.]),
      ([By someone we trust], [The office, and its program.], [Nobody outside the office.]),
      ([So that anyone can check], [For the result, nobody, if the steps are done in order and in the open.], [Anyone, at any time afterwards.]),
    ), (1.1fr, 1.6fr, 1.5fr), size: 0.9em, at: left + top, pad: 2.2mm),
    adi[Mine is the first way. Everyone in the room can follow it.],
    wen[Mine is the third. It still works for someone who was not in the room.],
    recall("proof/check-it-yourself", STAGE, [In the third way, what does an entrant check for themselves?]),
    [The third way rests on three things, and this chapter takes them in turn: a fingerprint, a commitment and a public record. None of them needs a computer to understand. Adi’s pinned list and his sealed envelope do the same work on paper.],
    mebi-asks(ASK.trust),
    foot: now-try([Your own three sketches], "d9-ways", last: "d9-choose"))
  pagebreak()

  // ---- a fingerprint ----
  ref-mark("d9-print")
  page-title[A fingerprint]
  spread(
    [The short code in your Activities book starts at #CO.start. For each number on the list it multiplies by #CO.times, adds the number and keeps the last three digits. It is the code that checked the record of sales in Stage 5.],
    { lean("proof/check-it-yourself", STAGE)
      l-table(([], [The list], [Its code]), (
        ([Wen’s list], [#CO.list.map(str).join(", ")], [#CO.code]),
        ([One number changed], [#CO.changed.list.map(str).join(", ")], [#CO.changed.code]),
        ([Two numbers changed], [#CO.forged.list.map(str).join(", ")], [#CO.forged.code]),
      ), (1.2fr, 1.6fr, 0.7fr), size: 0.9em, pad: 1.7mm) },
    [One changed number changed the code. That is the job of a fingerprint. But the third list has the same code as the first. With numbers from 1 to #CO.upTo in the last two places, #(CO.twins - 1) other pairs give that code too. A cheat could swap the list and keep its fingerprint.],
    [The draw uses a far longer rule, named #SH.name. It turns any text into #SH.characters characters, each from 0 to 9 or from a to f. Here are the fingerprints of Wen’s list of #SMP.entries.len() entries, and of the same list with #SMP.changed.from changed to #SMP.changed.to.],
    printed(SMP.listPrint, SMP.changed.listPrint, size: 0.95em),
    [#SMP.changed.differ of the #SH.characters characters are different. The rule was published in #SH.published, and nobody has shown two different texts with the same #SH.name fingerprint. For an older rule, #SH.older, two such texts were shown in #SH.olderShown, and it is no longer trusted for this work. A rule can grow old.],
    idea-of("proof/a-fingerprint", "Web3")[A fingerprint does not hold the text, and the list cannot be read back from it. You work the fingerprint out again from the list that you hold, and compare.],
    mebi-asks(ASK.print),
    foot: now-try([Now run a draw on paper, and then on the page], "d9-envelope", last: "d9-draw"))
  pagebreak()

  // ---- seal it first ----
  ref-mark("d9-commit")
  page-title[Seal it first]
  spread(
    [Adi’s draw on paper and the practice draw on the page do the same things in the same order. Your Activities book matches them step by step. One step carries the whole design.],
    grid(columns: (1fr, 1fr), column-gutter: 5mm,
      card(title: "On paper", inset: 3.8mm, { set par(leading: 0.55em); [Adi writes #EN.secret on a slip, seals it in an envelope, signs across the flap and pins it up. Only then is the die rolled.] }),
      card(title: "On the page", inset: 3.8mm, { set par(leading: 0.55em); [Wen types a secret. The page publishes the fingerprint of the secret, and nothing else. Only then is the public number added.] })),
    printed("Commitment: " + SMP.commitment, size: 0.95em),
    [The envelope hides the number and fixes it. The fingerprint of a secret does the same two things, and it is called a commitment. Wen cannot change her secret afterwards, because any other secret has another fingerprint. Change the last digit of #box(raw(SMP.secret)), and #SMP.otherSecret.differ of the #SH.characters characters of the commitment change.],
    recall("agreement/before-not-after", STAGE, [A commitment is a promise too. Who makes it, and to whom?]),
    steps-row(([The list is published], [The commitment is published], [The public number is made], [The secret is revealed], [Anyone repeats the draw]), strong: (2,)),
    idea-of("agreement/commit-first", "Web3")[The order is the point. If the public number came first, the organiser could choose a secret to suit it. Later in the mission you will try to do just that.],
    mebi-asks(ASK.commit),
    foot: now-try([Now write the draw yourself], "d9-python"))
  pagebreak()

  // ---- anyone can repeat it ----
  ref-mark("d9-repeat")
  page-title[Anyone can repeat it]
  let same-or(b) = if b { text(weight: 700)[changes] } else { [the same] }
  spread(
    [After the reveal, everything that decides the result is public: the list, the secret and the public number. The draw mixes the three into one fingerprint, the seed. Each entry then gets a score, which is the fingerprint of the seed and the entry together. The lowest score comes first.],
    l-table(([Place], [Entry], [Its score begins]), SMP.order.slice(0, SMP.places).enumerate().map(((i, o)) => ([#(i + 1)], [#o.entry], fp(o.score.slice(0, 20) + "…"))), (0.6fr, 0.7fr, 3fr), size: 0.9em, pad: 1.4mm),
    [Scores are compared from the left, one character at a time. 0 is lowest and f is highest. The fourth and fifth scores both begin #box(raw(SMP.order.at(3).score.slice(0, 3))), so the next character decides: #SMP.order.at(3).score.at(3) comes before #SMP.order.at(4).score.at(3).],
    adi(face: "surprised")[Mine printed your commitment, and five other winners.],
    [Adi had typed the entries in the order in which the families signed up, and he had left out line 12, #box(raw("entries.sort()")). His commitment matched Wen’s, because his secret was the same. His list’s fingerprint did not match. So his seed was different, and so was every score.],
    l-table(([One character changed in], [The list’s fingerprint], [The commitment], [The winners]), (
      ([an entry], same-or(SMP.changed.prints.at(0)), same-or(SMP.changed.prints.at(1)), same-or(SMP.changed.prints.at(2))),
      ([the secret], same-or(SMP.otherSecret.prints.at(0)), same-or(SMP.otherSecret.prints.at(1)), same-or(SMP.otherSecret.prints.at(2))),
      ([the public number], same-or(SMP.otherPub.prints.at(0)), same-or(SMP.otherPub.prints.at(1)), same-or(SMP.otherPub.prints.at(2))),
    ), (1.4fr, 1.2fr, 1.1fr, 1fr), size: 0.9em, pad: 1.7mm),
    [The first two changes show in something that was published before the draw. The third shows nowhere. So the public number has to be made where the entrants can see it.],
    idea-of("proof/anyone-can-repeat", "Web3")[Two programs that two people wrote, and that agree, are the test. When they disagree, the first line of print that differs says where to look.],
    mebi-asks(ASK.repeat),
    foot: now-try([Your own program, and its three changes], "d9-python2"))
  pagebreak()

  // ---- published where, and when? ----
  ref-mark("d9-record")
  page-title[Published where, and when?]
  spread(
    [A commitment works only if the organiser cannot swap it later. So it matters where the two fingerprints are published, and when.],
    l-table(([Where Wen could publish them], [Who holds a copy?], [Could she swap them quietly?]), (
      ([A file on her own laptop], [Only Wen.], [Yes.]),
      ([A sheet on the class notice board], [Nobody. But everyone who passes can read it and take a photo.], [Only until the first photo is taken.]),
      ([A message in the class chat], [Every phone in the chat, with the time.], [Not after the others have read it.]),
      ([A printed slip for each family], [Every family.], [No.]),
    ), (1.3fr, 1.6fr, 1.2fr), size: 0.9em, at: left + top, pad: 2.2mm),
    wen[I pinned the two fingerprints to the board on the Monday, and sent them to the class chat. The dice were on the Friday.],
    idea-of("proof/a-public-record", "Web3")[The time counts as much as the copies. The fingerprints must be out before the public number is made, and people must be able to tell that they were.],
    [The public number needs the same care. #say(m, finding("Public dice are used for real decisions"))],
    [Some public records are kept by many computers that belong to different people, and each new page of the record carries the fingerprint of the page before it. That is a blockchain. A class draw does not need one. It needs the two things that this page names: many copies and a known time.],
    mebi-asks(ASK.record),
    foot: now-try([Where should the two numbers come from?], "d9-random", last: "d9-checks"))
  pagebreak()

  // ---- the twist of the story: the list changed ----
  ref-mark("d9-late")
  page-title(above: [After your own twist])[The list changed]
  spread(
    [Your mentor has told you your twist by now. This was Wen’s. It came on the Wednesday, two days after she had published her two fingerprints and two days before the dice.],
    faridah[One more family has asked to host. They missed the form, because their child was ill that week. I have visited them too. Can they still join?],
    [Wen could have added #RL.late to her list and said nothing. She did not. She published a second notice beside the first, on the board and in the class chat.],
    l-table(([Published on], [Entries], [The list’s fingerprint begins], [The commitment begins]), (
      ([Monday], [#R1.entries], short(R1.listPrint), short(RL.commitment)),
      ([Wednesday], [#R2.entries], short(R2.listPrint), [#short(RL.commitment), the same]),
    ), (1fr, 0.7fr, 1.6fr, 1.8fr), size: 0.9em, pad: 1.8mm),
    [#R2.differ of the #SH.characters characters of the list’s fingerprint changed. The commitment stayed, because the secret stayed.],
    adi(face: "doubtful")[Is that fair to the twelve who were on time? Each of them had #RL.before.at(0) chances in #RL.before.at(1). Now it is #RL.one.at(0) in #RL.one.at(1).],
    [Each family’s chance did go down, from about #pc(RL.beforePct) to about #pc(RL.onePct). Whether a late family may join is for Mdm Faridah and the families to decide. A draw that anyone can check proves the result. It cannot prove that the list is right. About a late entry it can promise one thing: nobody gained from the timing. The dice had not been rolled. So nobody could know who would win with either list, and that includes Wen.],
    idea-of("agreement/change-in-public", "Web3")[],
    mebi-asks(ASK.late),
    foot: now-try([Your own twist, and what you changed], "d9-twist"))
  pagebreak()

  // ---- the draw is run ----
  ref-mark("d9-drawn")
  page-title(above: [After your own twist])[The draw is run]
  spread(
    scene("dice", height: 65mm),
    [On the Friday a parent rolled six dice on a desk, one after another, while another parent watched and signed the record: #RL.dice.map(str).join(", "). Then Wen revealed her secret, #box(raw(RL.secret)). Python’s secrets module had made its #RL.chars characters, so nobody could have guessed it from the commitment. Anyone could now run the draw. Until then nobody could: the families had to trust that she would reveal it, whatever the dice showed.],
    l-table(([The list of], [The five places go to]), (
      ([#R2.entries entries, as published on the Wednesday], text(weight: 700, and-list(R2.winners))),
      ([#R1.entries entries, if #RL.late had not joined], and-list(R1.winners)),
    ), (1.5fr, 1.5fr), size: 0.9em, pad: 1.8mm),
    [The late family got the #("first", "second", "third", "fourth", "fifth").at(RL.latePlace - 1) place. Anyone who doubts that can check it: the commitment was out before #RL.late joined, and the dice came after. And look at the second row. With the same secret and the same dice, the shorter list gives five other families. Not one is in both rows.],
    boxed[So one entry more or less can change every winner. An organiser who could change the list after the dice could choose between two results. That is why Wen’s change had to be published first.],
    [In November the five visitors came. Seoyeon was one of them. She drew a ladder on the classroom board, with the five host families covered at its foot, and each visitor added one leg. #if F.matched.at(0).host == RL.late [Her own line ended at #RL.late, the family that had joined late.]],
    foot: now-try([Now run your own real draw], "d9-real"))
}

// =====================================================================================================================
// The Cybersecurity textbook, Part 2: a chapter for this mission. Six pages, read in three sittings. In Part 1 the
// attacker stood outside. Here the attacker is the person who runs the draw, and every page asks what choice that
// person still has.
// =====================================================================================================================
#let CYB-CHAPTER = "When the organiser is the attacker"
#let cybersecurity() = {
  let V = F.envelope
  let RIG = F.rig
  let SHF = F.shuffles
  let RV = F.review
  let GS = F.guess
  let RL = F.real
  let n = SMP.entries.len()
  let code(s) = box(raw(s))
  let dots(list, head: 3) = [#list.slice(0, head).map(str).join(", ") … #list.last()]
  if RIG.place <= SMP.places { panic(m.name + ": with the dice, the favoured entry should fall out of the places, as the Cybersecurity page tells") }
  if V.pairs.map(p => p.both) != (4, 3, 2, 1, 0, 0) or V.evenSizes != (2, 3, 4, 6, 12) or V.ten.never != 4 { panic(m.name + ": the draw on paper no longer treats pairs as the Cybersecurity page tells") }
  if SHF.a.share != (4, 5, 5, 5, 4, 4) or SHF.b.share != (1, 1, 1, 1, 1, 1) { panic(m.name + ": the two shuffles no longer share their ways as the Cybersecurity page tells") }
  if SHF.sizes.map(s => s.equal) != (true, false, false, false) { panic(m.name + ": the table of list sizes for shuffle_a has changed") }

  // ---- the chapter starts: the organiser ----
  chapter-mark(CYB-CHAPTER)
  ref-mark("d9-cyb")
  secret-mark(m.title, SECRET, "d9-cyb", "d9-review")
  chapter-title(CYB-CHAPTER)
  spread(
    [In Part 1 of this book, someone else wrote a line into Wen’s notes. The attacker stood outside, and Wen ran the helper. A draw turns that round. The person who runs it is the person who could bend it. In your Activities book you were that person, and so was Adi.],
    adi[I tried three cheats on paper. Wen caught two.],
    l-table(([Adi, as the organiser], [What caught him]), (
      ([Changed one entry on the pinned list.], [Wen had taken a photo of the list when it went up.]),
      ([Opened the envelope alone, and sealed another number.], [His own signature across the flap was torn.]),
      ([Rolled the die alone.], [Nothing. Wen had only his word for the roll.]),
    ), (1.3fr, 1.5fr), size: 0.9em, pad: 1.9mm),
    [The third cheat needs no skill, and it leaves no trace. So a draw has to be built against it from the start. Go through everything that the organiser controls, and give each thing a guard.],
    l-table(([The organiser controls], [The guard]), (
      ([the list], [Its fingerprint is published before the draw.]),
      ([the secret], [Its commitment is published before the public number exists.]),
      ([the public number], [It is made in front of the entrants, after the commitment.]),
      ([the program], [Someone else writes a second program, and the two must agree.]),
    ), (1fr, 2.4fr), size: 0.9em, pad: 1.9mm),
    recall("adversaries/think-like-the-attacker", STAGE, [Who would want to bend this draw, and what would they try first?]),
    idea-of("adversaries/the-insider", "Cybersecurity")[An honest organiser gains the most from this. Nobody has to take their word for the result.],
    mebi-asks(ASK.insider))
  pagebreak()

  // ---- try until it fits ----
  ref-mark("d9-fit")
  page-title[Try until it fits]
  spread(
    [On the site, the page tries one secret after another until the entry that you favour comes first. For #RIG.friend it stopped at #code(RIG.secret), after #RIG.tries tries. For the #num-word(n) entries of the practice list it needs #RIG.most tries at most, and about #RIG.mean on average. The organiser broke no rule. The organiser tried in private, and published the try that fitted.],
    [Then came the dice. With the public number #RIG.pub, #RIG.friend fell to place #RIG.place of #n. Or take every roll of #num-word(RIG.dice) dice, all #group(RIG.rolls) of them: #RIG.friend comes first in #RIG.first. A fair share is #RIG.fair. The tries were wasted, because the secret was fixed before a number that the organiser could not choose.],
    recall("agreement/commit-first", STAGE, [After the commitment is out, what can the organiser still choose?]),
    [Your three sums on paper show the same with small numbers. The organiser wants entry #V.late.friend to come first.],
    l-table(([What the organiser can do], [What puts entry #V.late.friend first], [How many]), (
      ([Seal any number. There is no die.], dots(V.alone), [#V.alone.len() of the #V.upTo numbers]),
      ([See the roll #V.pub first, and seal afterwards.], dots(V.late.first), [#V.late.first.len() of the #V.upTo numbers]),
      ([Seal #V.sealedFirst.secret first. Then the die is rolled.], [The rolls #and-list(V.sealedFirst.rolls)], [#V.sealedFirst.rolls.len() of the #V.rolls rolls]),
    ), (1.5fr, 1.1fr, 1fr), size: 0.9em, pad: 1.9mm),
    [In the first two rows the organiser chooses. In the third the organiser can only hope, with #V.sealedFirst.rolls.len() chances in #V.rolls. Every other entry has the same #V.sealedFirst.rolls.len() in #V.rolls.],
    idea-of("adversaries/try-until-it-fits", "Cybersecurity")[The result alone does not show which row it came from. Adi’s first draw put entry #V.own.entry first, with #V.secret in the envelope. Had he seen the roll first, he could have sealed #V.secret just the same. Only the people who watched the order of the steps can tell.],
    mebi-asks(ASK.fit),
    foot: now-try([Your own cheats and your three sums], "d9-cheat", last: "d9-cheat2"))
  pagebreak()

  // ---- guessing from the fingerprint ----
  ref-mark("d9-guess")
  page-title[Guessing from the fingerprint]
  spread(
    [A commitment shows nothing of the secret. It still lets anyone test a guess: work out the fingerprint of the guess, and compare. The page’s own find was #code(RIG.secret). Whoever sees its commitment can try #code("secret-1"), #code("secret-2") and so on, and has it on guess #RIG.guessed.],
    [Why would anyone guess? Whoever knows the secret before the public number is made can work out the winners for every public number. Someone who can also bend the public number, for example by rolling again unseen, then has the organiser’s trick.],
    [The practice draw’s secret is #code(GS.secret): a drink and #num-word(GS.digits) digits. Suppose a guesser who has a list of #GS.drinks drinks and a laptop that makes a million fingerprints a second. The very fast attacker of Stage 4 made #GS.chart.fastSays tries a second.],
    l-table(([A secret made from], [How many there are], [At a million a second], [At #GS.chart.fastSays a second]), (
      ([a drink and #num-word(GS.digits) digits], [#group(GS.tries)], [half a second], [less than a second]),
      ([#num-word(GS.chart.words) words from the small chart of Stage 4], [#group(GS.chart.count)], [about #GS.chart.minutes minutes], [#GS.chart.fast]),
      ([#GS.hex.chars characters from Python’s secrets module], [a number with #GS.hex.digits digits], [a number of years with #GS.hex.slowYearsDigits digits], [a number of years with #GS.hex.fastYearsDigits digits]),
    ), (1.5fr, 1fr, 1.1fr, 1.1fr), size: 0.9em, at: left + top, pad: 1.9mm),
    hint[The million is a supposition. On the computer that built this book, a short Python loop made about one and a half million fingerprints a second.],
    [A password typed into a page can be guessed only as fast as the page answers, and the page can lock. A fingerprint has no lock: anyone may hold a copy, and try at home.],
    idea-of("adversaries/guess-in-private", "Cybersecurity")[So Wen did not think of a secret. In Python, #code("import secrets") and then #code(RL.madeBy) gave her #RL.chars characters. Make such a secret once, write it down, and type it into line #(SMP.python.split("\n").position(l => l.starts-with("secret = ")) + 1) of your program. A program that made a new secret at every run could not reveal the one that it committed to.],
    mebi-asks(ASK.secret),
    foot: now-try([Now follow two shuffles by hand], "d9-shuffle", last: "d9-shuffle2"))
  pagebreak()

  // ---- count the ways ----
  ref-mark("d9-count")
  page-title[Count the ways]
  let cells(list) = list.map(x => [#group(x)])
  spread(
    [Both shuffles use numbers that nobody can guess. One of them is unfair all the same, and you could tell which without running either. Your table should agree with the first two rows here.],
    l-table(([Ends in the order], ..SHF.orders.map(o => text(features: (), o))), (
      ([Ways of #code("shuffle_a"), of #SHF.a.ways], ..cells(SHF.a.share)),
      ([Ways of #code("shuffle_b"), of #SHF.b.ways], ..cells(SHF.b.share)),
      ([Runs of #code("shuffle_a"), of #group(SHF.runs)], ..cells(SHF.ranA)),
      ([Runs of #code("shuffle_b"), of #group(SHF.runs)], ..cells(SHF.ranB)),
    ), (2.3fr,) + (1fr,) * SHF.orders.len(), size: 0.88em, pad: 1.9mm),
    [#code("shuffle_a") can run in #SHF.a.ways ways, and three names have #SHF.orders.len() orders. #SHF.a.ways cannot be shared equally among #SHF.orders.len(), so some orders must come more often, however good the random numbers are. #code("shuffle_b") can run in #SHF.b.ways ways, one for each order. The runs say the same: a fair share of #group(SHF.runs) is #group(SHF.fair) for each order.],
    recall("chance/no-favourite", STAGE, [The six counts of #code("shuffle_b") are not equal either. How do you tell luck from a rule?]),
    l-table(([Names on the list], ..SHF.sizes.map(s => [#s.names])), (
      ([Ways that #code("shuffle_a") can run], ..SHF.sizes.map(s => [#group(s.ways)])),
      ([Orders of the list], ..SHF.sizes.map(s => [#group(s.orders)])),
      ([Can the ways be shared equally?], ..SHF.sizes.map(s => if s.equal { [yes] } else { [no] })),
    ), (2.3fr,) + (1fr,) * SHF.sizes.len(), size: 0.88em, pad: 1.9mm),
    [With two names it happens to come out even. From three names on it never does.],
    told("build-and-break", "This has happened.", part: "Break"),
    idea-of("steps/count-the-ways", "Cybersecurity")[],
    mebi-asks(ASK.count),
    foot: now-try([Your own table of the ways], "d9-shuffle2"))
  pagebreak()

  // ---- fair to each, not to two ----
  ref-mark("d9-pairs")
  page-title[Fair to each, not to two]
  let near = V.pairs.at(0).both
  spread(
    [Adi’s draw on paper passes the first test of a draw. Each of the #V.rolls rolls is as likely as any other, and each of the #V.entries entries is the starting point for #V.starts.at(0) of them. So every entry has #V.each.at(0) chances in #V.each.at(1) of a place, the same as in Wen’s draw.],
    wen(face: "doubtful")[Then why can entries 3 and 9 never both get a place?],
    [Because the #num-word(V.places) places go to #num-word(V.places) entries in a row, from the starting point on. So look at two entries together.],
    l-table(([Two entries on Adi’s list that are], ..V.pairs.slice(0, 4).map(p => [#p.apart apart]), [5 or 6 apart]), (
      ([Starting points, of #V.entries, at which both get a place], ..V.pairs.slice(0, 4).map(p => [#p.both]), [#V.pairs.at(4).both]),
    ), (2.6fr, 1fr, 1fr, 1fr, 1fr, 1.2fr), size: 0.88em, pad: 1.9mm),
    [In Wen’s draw every pair has the same chance of two places: #frac(V.each) × #frac((V.places - 1, V.entries - 1)) = #frac(V.pairScore.lowest), about #pc(V.pairScore.pct). That is the sum in the Quantum textbook, #area-pages("Quantum", "d9-qua"). On Adi’s list, neighbours get two places at #near starting points of #V.entries, which is #pc(pct-of((near, V.entries))). Two families who signed up one after the other would be hosts together more than twice as often as in Wen’s draw. Two families six apart never would.],
    recall("chance/both-of-two", STAGE, [On Adi’s list, how does a neighbour’s place change your own chance?]),
    [A second fault shows when the list changes. With #V.ten.entries entries, the #V.rolls rolls cannot be shared equally among #V.ten.entries starting points, and #num-word(V.ten.never) entries can never come first. Two dice read as tens and ones are fair only for lists of #and-list(V.evenSizes) entries.],
    idea-of("chance/fair-to-each-not-to-pairs", "Cybersecurity")[In Wen’s draw an entry’s score does not depend on where the entry stands on the list. So neighbours are treated like any other pair.],
    mebi-asks(ASK.pairs),
    foot: now-try([Now swap draws with a classmate], "d9-swap"))
  pagebreak()

  // ---- tests, and a review ----
  ref-mark("d9-review")
  page-title[Tests, and a review]
  let report = site-find(m, "build-and-break", "field", "My report on theirs", part: "Break")
  let rule = line-of("build-and-break", "Rig only practice draws", part: "Break")
  if not report.hint.starts-with("Write one thing that works, one thing that failed, and one suggestion.") { panic(m.name + ": the site no longer asks for a report in three parts") }
  spread(
    [Wen had tested her program before the swap. It gave the page’s winners for the practice draw. It gave the same winners twice in a row. It gave other winners when one entry changed. Every test passed.],
    [Then Adi had the program for fifteen minutes. He typed #RV.entry a second time at the end of the list, with a space after it.],
    adi[Your program gave that family two entries.],
    [The space made it another text, so the program took it for a #(n + 1)th entry, with a score of its own. Take every roll of #num-word(RIG.dice) dice again, all #group(RV.rolls). On the list once, #RV.entry gets a place in #RV.once of them. With the second spelling, that family gets a place in #RV.spaced: #pc(RV.spacedPct) against #pc(RV.oncePct).],
    [Wen had not thought of it, so none of her tests looked for it. The page’s draw removes spaces at the ends of lines and names an entry that is there more than once. Wen added both to her program, and a test for each.],
    recall("evidence/check-is-not-proof", STAGE, [Every test of Wen’s passed. What had the tests shown, and what had they not?]),
    card(title: [Wen’s report on Adi’s draw on paper], inset: 3.8mm, {
      set par(leading: 0.55em, spacing: 0.75em)
      [#text(weight: 700)[It works.] Everyone in the room can follow it, and each entry has #V.each.at(0) chances in #V.each.at(1).]
      parbreak()
      [#text(weight: 700)[It failed.] Neighbours on the list get places together, and entries six apart never do.]
      parbreak()
      [#text(weight: 700)[A suggestion.] Give every entry its own roll of three dice, and let the #num-word(V.places) lowest rolls get the places. Roll again to break a tie.]
    }),
    boxed[#rule.slice(0, rule.position(". ") + 1)],
    idea-of("evidence/tests-and-a-review", "Cybersecurity")[],
    mebi-asks(ASK.review),
    foot: now-try([Your report, and your classmate’s], "d9-swap"))
}

// =====================================================================================================================
// The Teaching guide: the mentor's pages. The six steps and the site's own mentor notes are pulled from the site. The
// rest is only in the guide: how the four books go together, a finished draw, where paper and the site differ, the
// three twists, what a learner may say, and the ladder for the open hours.
// =====================================================================================================================
// The ladder, the beacon and the rule for fingerprints are in the books alone. Their facts were read at their sources on this day.
#let CHECKED = "30 December 2026"
// ---------- for the entry page (books/start-here.typ) ----------
// What a mentor gathers, as the guide lists it. A line marked book names a book. The entry page leaves those lines out,
// because it lists the books by their files.
#let NEEDS = (
  (x: [For each learner, the Activities book for Stages 9 and 10.], book: true),
  (x: [The Quantum, Web3 and Cybersecurity textbooks. A few copies can be shared, because a learner reads one to three pages at a time.], book: true),
  (x: [For each pair: a pack of cards, a die, an envelope and a sheet of paper for the wall.], book: false),
  (x: [For each learner: a parent, guardian or neighbour to ask, and one small draw whose person in charge says yes.], book: false),
  (x: [Python on a computer, for the learner's own program, and a screen for the mission's page, if you have them. Every step also runs on paper.], book: false),
)
// Where this mission is in each book that a learner holds (see span-of in books/typeset/parts.typ).
#let SPANS = (
  (book: "activities", first: "d9-meet", last: "d9-kept"),
  (book: "quantum", area: "Quantum", part: 2, chapter: QUA-CHAPTER, first: "d9-qua", last: "d9-light"),
  (book: "web3", area: "Web3", part: 2, chapter: WEB-CHAPTER, first: "d9-web", last: "d9-drawn"),
  (book: "cybersecurity", area: "Cybersecurity", part: 2, chapter: CYB-CHAPTER, first: "d9-cyb", last: "d9-review"),
)

#let guide() = {
  let mc(title) = site-card(m, "mentor", title)
  // The cyber news pathway numbers its outcomes by grade. These books say Stage, so the guide names the outcome without its number.
  let cyber = nth(inside(mc("Lessons to draw on")), "ul", 1).i.map(i => plain(i.x)).find(x => x.starts-with("Cyber news pathway"))
  if cyber == none { panic(m.name + ": the site no longer names the cyber news pathway under Lessons to draw on") }
  let SKIP = (cyber,)
  let goal = site-card(m, "start", "What you will have at the end")
  let at-end = nth(inside(goal), "ul", 1).i.map(i => plain(i.x))
  let for-whom = plain(nth(inside(goal), "p", 1).x)
  let kept-list = all-blocks(view(m, "evidence")).find(b => b.t == "marks").items.map(x => x.replace(regex(" \\(\\d+ of \\d+\\)$"), ""))
  let V = F.envelope
  let RIG = F.rig
  let SHF = F.shuffles
  let LD = F.ladder
  let RL = F.real
  let CD = F.cards
  let HD = F.hand
  let CO = F.code
  let ST = F.sortTrap
  let GS = F.guess
  let RV = F.review
  let n = SMP.entries.len()
  let code(s) = box(raw(s))
  chapter-mark(m.title)
  ref-mark("d9")

  // ---- the mission at a glance ----
  mentor-band(m.lede)
  grid(columns: (1fr, 1fr), column-gutter: 6mm,
    { block(above: 1.2em, below: 0.5em, titled(2, [What the learner will have at the end], h-display(1.1em)[What the learner will have at the end]))
      list(..at-end)
      par[#reword(reword(for-whom, "You build it for", "The learner builds it for"), "that you will run", "that the learner will run") All of it goes into the learner's Activities book.] },
    { block(above: 1.2em, below: 0.5em, titled(2, [You need], h-display(1.1em)[You need]))
      list(..NEEDS.map(n => n.x)) })
  g-head(mc("What this mission is for").title)
  site-table(m, nth(inside(mc("What this mission is for")), "table", 1), widths: (auto, 1fr))

  // ---- only in the guide: four books ----
  block(breakable: false, above: 1.6em, {
    g-head[Four books for one mission]
    par[From Stage 7 the learner's textbooks go by area, and one Activities book serves each circle of two stages. This mission uses four of the learner's books.]
    g-table(([Book], [What it holds for this mission], [When the learner opens it]), (
      ([Activities book for Stages 9 and 10], [The six steps, on #span-pages(SPANS, "activities"). It also carries the story of Wen and Adi.], [First, at every step. The learner writes in it.]),
      ([Quantum textbook, Part 2], [The chapter “#QUA-CHAPTER”, on #span-pages(SPANS, "quantum").], [After the sums are checked, and after the three places for a number.]),
      ([Web3 textbook, Part 2], [The chapter “#WEB-CHAPTER”, on #span-pages(SPANS, "web3").], [After each part of the draw. Its last two pages come after the twist.]),
      ([Cybersecurity textbook, Part 2], [The chapter “#CYB-CHAPTER”, on #span-pages(SPANS, "cybersecurity").], [After the learner has cheated, counted the shuffles and swapped.]),
    ), (auto, 1fr, 0.8fr))
    par[The order is: try first, read after. The learner does a thing in the Activities book. A dashed box at the foot of that page then names the pages to read. Each of those pages starts from a result that the learner already has, shows what Wen and Adi found, and gives the idea a name.]
    par[Keep to that order. The textbooks print the answers to several pages of the Activities book, because they are read afterwards.]
    par[Informatics has no textbook of its own in this mission. For lists, loops and functions the Activities book names Python from zero and Better G3 Computing, and for a check digit it names a lesson of SG Computing Thinkers.]
  })

  // ---- only in the guide: what the learner ends with ----
  block(breakable: false, above: 1.6em, {
    g-head[What a finished draw looks like]
    par[The mission gives evidence for one thing: the learner can ship software with tests and a review from someone else. This is the record of Wen's draw in Step 6, as the story tells it. A learner's own draw decides something smaller, such as an order or a topic. A draw on paper passes when its record is as complete as this.]
    v(1mm)
    block(width: 100%, inset: (x: 5mm, y: 3.6mm), radius: R, stroke: 0.9pt + hair, fill: white, {
      set par(leading: 0.6em)
      grid(columns: (auto, 1fr), column-gutter: 5mm, row-gutter: 2.8mm,
        text(weight: 700)[The draw], [#cap(num-word(RL.places)) places as host families, for #RL.second.entries entries. Mdm Faridah is in charge. She had visited every family, and said yes. Entry numbers, no names.],
        text(weight: 700)[Published], [On the Monday, on the class board and in the class chat: the list's fingerprint and the commitment. On the Wednesday, a second notice, because one family joined: the new list, its fingerprint, and the same commitment.],
        text(weight: 700)[The public number], [Six dice, rolled by a parent on the Friday in front of the others: #RL.dice.map(str).join(", "). A second parent watched and signed.],
        text(weight: 700)[Revealed], [The secret: #RL.chars characters that Python's secrets module made.],
        text(weight: 700)[The tests], [Wen's program and the mission's page gave the same five entries. So did Adi's program, once his bug was out.],
        text(weight: 700)[The review], [Adi found that an entry typed twice with a space got two chances. Wen mended it and added a test.],
        text(weight: 700)[Checked by], [A parent who was not in the room, with the published values and the mission's page.],
        text(weight: 700)[Still unsure], [What should happen if an organiser will not reveal the secret.])
    })
    v(1mm)
    par[The story's draw is made up, and so is its secret. The secret was picked so that the family who joined late gets a place, which is the trick that Step 4 teaches: try until it fits. A learner who says so has understood the mission. Ask what Wen would have had to show for the story's draw to be believed.]
  })

  // ---- the plan ----
  step-mark(none, none, "The plan")
  g-head[#g-mark(m, "plan")#mc("A plan for the hours").title]
  let plan = nth(inside(mc("A plan for the hours")), "table", 1)
  // For each row of the site's plan, in the same order: the page of the Activities book where that week starts, and the
  // pages of the three area textbooks to read after it. Only in the guide.
  let where = (
    ("d9-meet", none, none, none),
    ("d9-ways", ("d9-qua", "d9-run"), none, none),
    ("d9-code", none, ("d9-web", "d9-record"), none),
    ("d9-random", ("d9-three", "d9-light"), none, none),
    ("d9-cheat", none, none, ("d9-cyb", "d9-review")),
    ("d9-twist", none, ("d9-late", "d9-drawn"), none),
    ("d9-real", none, none, none),
    ("d9-parents", none, none, none),
    ("d9-ladder", none, none, none))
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
      ..plan.rows.first().map(c => text(weight: 600, say(m, c.x))), text(weight: 600)[Activities], text(weight: 600)[Quantum], text(weight: 600)[Web3], text(weight: 600)[Cyber-\ security],
      table.hline(stroke: 0.9pt + edge),
      ..plan.rows.slice(1).zip(where).map(((row, w)) => (..row.map(c => say(m, c.x)), [#page-no("activities", w.at(0))], span("quantum", w.at(1)), span("web3", w.at(2)), span("cybersecurity", w.at(3)), table.hline(stroke: 0.5pt + hair))).flatten(),
      table.hline(stroke: 0.9pt + edge))
  })
  par[The last four columns are pages. “Activities” is where that week starts in the Activities book. The other three are the pages of those textbooks to read after the week's work.]
  show-blocks(m, inside(mc("A plan for the hours")).filter(b => b.t == "p"), key: "mentor")
  list(
    [The yes for the real draw of week 7 is asked for in week 1. Look at the three ticks on #page-of("activities", "d9-own") before any learner runs a draw that decides something.],
    [Keep the answers for Step 2 to yourself until the learner has checked them in week 2. They are near the end of this guide, and the Solutions book has the working.],
    [The ladder on #pages-of("activities", "d9-ladder", last: "d9-ladder2") of the Activities book is one way to use the open hours. It fits at any time after the draw on paper.])

  // ---- only in the guide: paper and screen ----
  block(breakable: false, above: 1.6em, {
    g-head[On paper, and on the site]
    par[Every step runs with no screen. Where the site has a tool, a square code in the Activities book opens it. The two do the same job in different ways, and in one place they are not equally fair.]
    g-table(([], [On the site], [In the Activities book]), (
      (text(weight: 600)[The chances], [The page works out the exact chance and runs the ballot #group(SCH.runs) times.], [Each pair deals #CD.dealt of #CD.pack cards #num-word(CD.deals) times, on #page-of("activities", "d9-cards"). A class adds its deals together.]),
      (text(weight: 600)[A fingerprint], [A rule named SHA-256, which nobody works out by hand.], [A short code on #page-of("activities", "d9-code"): start at #CO.start, multiply by #CO.times, add the number, keep the last three digits. The learner then forges a list that keeps its code, which the real rule is built to prevent.]),
      (text(weight: 600)[The draw], [A seed from the secret, the public number and the list. Each entry gets a score, and the lowest scores get the places.], [On #page-of("activities", "d9-envelope"): a sealed number from 1 to #V.upTo, and a die rolled twice for the tens and the ones. The sum is counted round the list, and #num-word(V.places) entries in a row get the places.]),
      (text(weight: 600)[How fair], [Every entry has the same chance, and so has every pair of entries.], [Every entry has the same chance, for lists of #and-list(V.evenSizes) entries only. Neighbours on the list get places together, and entries six apart never do. The learner meets this on #page-of("activities", "d9-envelope"), and the Cybersecurity textbook names it on #area-pages("Cybersecurity", "d9-pairs").]),
      (text(weight: 600)[The program], [#SMP.python.split("\n").len() lines of Python, which must agree with the page.], [With no computer, the learner reads the lines on #page-of("activities", "d9-python"), matches them to the six steps, and writes the steps of the draw on paper for the swap.]),
      (text(weight: 600)[Random numbers], [The page checks 60 digits from the learner, from its own small program and from a public beacon.], [The learner counts their own 60 digits by hand, and runs a small program by hand on #page-of("activities", "d9-random"): multiply by #HD.times, add #HD.add, keep the last two digits. A die gives a second row.]),
      (text(weight: 600)[Rigging], [The page tries secrets until the favoured entry comes first.], [Three sums with the envelope and the die, on #page-of("activities", "d9-cheat2").]),
      (text(weight: 600)[The shuffles], [Each shuffle runs #group(SHF.runs) times.], [The learner follows both by hand, on #pages-of("activities", "d9-shuffle", last: "d9-shuffle2"): #SHF.b.ways ways and #SHF.a.ways ways.]),
    ), (auto, 1fr, 1.35fr))
  })

  // ---- step by step ----
  block(breakable: false, above: 1.6em, {
    g-head[Step by step]
    par[Each step below is the mission's own page on the site, with the pages of the learner's books beside it. The site speaks to the learner, so “you” is the learner. Where the site has a tool, a square code opens it. A line that starts with a pencil is something that the learner answers in their own words. A line that starts with “In the books” is not on the site.]
  })
  let steps = (
    ("meet", (in-activities("d9-meet", last: "d9-own"),)),
    ("think-first", (in-activities("d9-think", last: "d9-sums"),)),
    ("three-ways", (in-activities("d9-ways", last: "d9-choose"),)),
    ("build-and-break", (in-activities("d9-cards", last: "d9-ladder2"),)),
    ("twist", (in-activities("d9-twist"), in-area("Web3", "d9-late", last: "d9-drawn"))),
    ("explain", (in-activities("d9-real", last: "d9-aloud"),)))
  let parts = (
    "Chances": (in-activities("d9-cards", last: "d9-school"), in-area("Quantum", "d9-qua", last: "d9-run")),
    "Draw": (in-activities("d9-code", last: "d9-python2"), in-area("Web3", "d9-web", last: "d9-record")),
    "Randomness": (in-activities("d9-random", last: "d9-checks"), in-area("Quantum", "d9-three", last: "d9-light")),
    "Break": (in-activities("d9-cheat", last: "d9-log"), in-area("Cybersecurity", "d9-cyb", last: "d9-review")))
  // What the books do where the site has a card. Only in the guide.
  let beside = (
    "A parent": [The Activities book asks how the learner knows the person, and never for a name. In the story, Wen asks her aunt.],
    "Ask first": [All three ticks must be true before Step 6, and #page-of("activities", "d9-real") sends the learner back to them. In the story, Mdm Faridah is in charge of a visit from a partner school in Korea, and the draw decides which #num-word(RL.places) families host.],
    "A school to work out": [The three sums are on #page-of("activities", "d9-sums"). Give no help, because Step 4 comes back to this first try.],
    "The way I choose for my own draw": [All of the ways pass, when the reasons are the learner's own. In the story Adi chooses the first way and Wen the third, so the books show a draw on paper and a draw with fingerprints, and the learner tries both.],
    "Check your answers": [On #page-of("activities", "d9-cards") a pair deals cards before the site's #group(SCH.runs) ballots. In the Quantum textbook, Wen's #num-word(CD.deals) deals give #CD.wen.one, her class's #CD.all.runs give #CD.all.one, and #group(CD.big.runs) ballots give #group(CD.big.one). Those deals are made up. Your class's own count is the better lesson.],
    "One real school": [With no screen, bring one ballot from MOE's page of numbers: the school, the year, the phase, who the ballot was for, the places and the applicants.],
    "The practice draw": [Two pages come before it in the Activities book: a fingerprint by hand on #page-of("activities", "d9-code"), and Adi's draw on paper on #page-of("activities", "d9-envelope"). On #page-of("activities", "d9-draw") the learner matches the steps of the two draws.],
    "Now write it yourself": [The lines have numbers on #page-of("activities", "d9-python"). On the next page Adi has a bug: he left out line 12, so his list stayed in the order in which the families signed up. His commitment matched Wen's, and his winners did not. The page asks for a bug of the learner's own, and how it was found.],
    "Where do the numbers come from?": [On #page-of("activities", "d9-random") the learner also runs a small program by hand. Its last digits repeat after ten steps, and the same start gives the same numbers.],
    "The same three checks on each": [Page #page-no("activities", "d9-checks") of the Activities book adds two questions that no check of digits can answer: who could know the number before the draw, and can anyone check where it came from?],
    "Choose": [Listen for a reason that says who could know the number. For the public number, dice in front of everyone pass, and so does a value of the beacon that was agreed on beforehand. For the secret, a program that uses Python's secrets module passes. A phrase that a person thought of does not: the Cybersecurity textbook shows on #area-pages("Cybersecurity", "d9-guess") how fast it can be guessed.],
    "Change something after publishing": [On paper, the organiser cheats in three ways and the entrant tries to catch each. The third, a die rolled alone, leaves no trace. That is the one to talk about.],
    "Choose the secret to suit a friend": [Page #page-no("activities", "d9-cheat2") of the Activities book has three sums with the envelope. In the first two the organiser chooses. In the third the organiser can only hope.],
    "A shuffle that looks fair": [The learner follows both shuffles by hand before running either, on #pages-of("activities", "d9-shuffle", last: "d9-shuffle2").],
    "Swap with a classmate": [Read a few of the reports. Each has one thing that works, one thing that failed and one suggestion. In the Cybersecurity textbook, Adi types #RV.entry a second time with a space after it, and Wen's program gives that family two entries.],
    "Each time you used AI": [The log is on #page-of("activities", "d9-log"). A learner who used no AI tool writes that there, and it counts as an answer.],
    "Run the real draw": [Before the draw, ask which way the learner will use, and who will check. With fingerprints, ask how the secret was made and where the two fingerprints will be published. A learner who stops and writes why has finished this part. In the story, the secret comes from Python's secrets module and the public number from six dice.],
    "One page for parents": [Page #page-no("activities", "d9-parents2") of the Activities book is the trial on the parent. It is the moment that tests the habit, which the site's note describes below.],
    "Say it aloud": [Ask for the change yourself, and keep it small: one more entry, another number of places, or a new public number.],
  )
  let shown(blocks, key) = for x in blocks {
    if x.t == "card" and x.at("k", default: "") == "tool" {
      // a tool of the site: its own words, said as a book needs them, and what the learner sets on it
      let said = inside(x).filter(b => b.t == "p").map(b => plain(b.x)).join(" ").replace("It runs on this page", "It runs on the mission’s page")
      on-site(m.name, key, [#text(weight: 700)[On the site: #x.title] #linebreak() #said])
      show-blocks(m, inside(x).filter(b => b.t in ("details", "field", "pick", "tick")), key: key, skip: SKIP, whole: 6)
    } else { show-blocks(m, (x,), key: key, skip: SKIP) }
    let t = title-of(x)
    if t != none and t in beside { in-books(beside.at(t)) }
  }
  let seen = ()
  for (key, cells) in steps {
    g-step(key)
    where-line(..cells)
    if key == "twist" {
      mentor(title: "Keep the twist a secret")[The Activities book names no twist. The Web3 textbook tells the first one as Wen's story, on #area-pages("Web3", "d9-late", last: "d9-drawn"), and those pages say at the top when to read them. So give the twist yourself, and open those pages together afterwards.]
      show-blocks(m, inside(mc("The twist")), key: "mentor")
      par[#text(weight: 700)[A late entry.] In the story, a #(n + 1)th family asks to host after the two fingerprints are out and before the dice. Wen publishes a second notice with the new list and its fingerprint, and keeps her commitment. Each family's chance goes from #in-of(RL.before) to #in-of(RL.one). With the same secret and the same dice, the two lists give #num-word(RL.places) winners each with none in common. So a change after the dice would be a choice between two results. Listen for when the learner publishes the change, and for who agreed that a late entry may join.]
      par[#text(weight: 700)[No reveal.] No page of the learner's books answers this one. The organiser sees the result first, because only the organiser can work it out when the dice stop. Two organisers who each commit to a secret make that harder, and do not end it: whoever reveals last still sees the result first. Ask the learner who reveals last. A rule that is published beforehand does end it, for example a sealed copy of the secret that the person in charge holds and opens if the organiser will not.]
      par[#text(weight: 700)[Three hundred entries.] Three things break. Entry numbers sort as text, so #ST.typed.join(", ") come out as #ST.sorted.join(", "). The draw still works, because the order is agreed, but a parent who checks by eye will think that the list is wrong. Numbers of one length, such as #ST.padded.first() and #ST.padded.last(), sort as people expect. The draw on paper fails outright: #V.rolls rolls cannot reach 300 starting points. And nobody checks 300 lines by eye, so the page for parents has to say how one family finds its own entry, in each language that the families read.]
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
  where-line(in-activities("d9-kept"))
  par[On the site, the record of the mission stays in the learner's own browser. In the Activities book, the learner ticks each of these when it is done, or draws a line in its box if you left that work out of your plan:]
  list(..kept-list)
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
  block(sticky: true)[Listen for these. Answer with a question, so that the learner does the thinking. The last column names a page to read together afterwards.]
  g-table(([A learner may say], [What may be behind it], [Ask back], [Read together]), (
    ([“One family has #in-of((BAL.places, BAL.entries)), so two friends have that chance twice over.”], [The second chance is taken to be the same as the first.], [“Your friend has a place. How many places are left, and for how many entries?”], [Quantum, #area-pages("Quantum", "d9-qua")]),
    ([“I got a place in #CD.wen.one of my #CD.deals deals, so the chance is #pc(CD.wen.pct1).”], [A small count is read as exact.], [“What does the whole class's count say? How far apart are the two?”], [Quantum, #area-pages("Quantum", "d9-run")]),
    ([“My digits passed the checks, so they are random.”], [Passing a check is taken as proof.], [“Who could have known your digits before you wrote them down?”], [Quantum, #area-pages("Quantum", "d9-three", last: "d9-who")]),
    ([“It is quantum, so it cannot be wrong.”], [A new word is trusted for its sound.], [“How often did the beacon fail? Who told you so?”], [Quantum, #area-pages("Quantum", "d9-light")]),
    ([“The fingerprint locks the list.”], [A fingerprint is taken for a lock with a key.], [“Can you get the list back out of it? Then what is it for?”], [Web3, #area-pages("Web3", "d9-print")]),
    ([“I published it. It is in a file on my laptop.”], [Publishing is taken to mean saving.], [“Who else holds a copy, and since when?”], [Web3, #area-pages("Web3", "d9-record")]),
    ([“A blockchain would make my draw safer.”], [A tool is chosen before the need is named.], [“What does your draw lack now: copies, or a known time?”], [Web3, #area-pages("Web3", "d9-record")]),
    ([“I would never cheat, so my draw needs no envelope.”], [A guard is felt as an insult.], [“Who gains the most when nobody has to take your word?”], [Cybersecurity, #area-pages("Cybersecurity", "d9-cyb")]),
    ([“My secret is safe. Nobody would think of it.”], [A secret is judged by how odd it feels.], [“How was it made? How many others could be made in that way?”], [Cybersecurity, #area-pages("Cybersecurity", "d9-guess")]),
    ([“Both shuffles use secrets, so both are fair.”], [Good random numbers are taken to make any rule fair.], [“In how many ways can each one run? How many orders are there?”], [Cybersecurity, #area-pages("Cybersecurity", "d9-count")]),
    ([“Every entry has the same chance, so the draw is fair.”], [Fairness to each entry is taken to be all of fairness.], [“Can entries 3 and 9 both get a place?”], [Cybersecurity, #area-pages("Cybersecurity", "d9-pairs")]),
    ([“My program agrees with the page, so it is finished.”], [The learner's own tests are taken as enough.], [“What did your classmate try that you had not?”], [Cybersecurity, #area-pages("Cybersecurity", "d9-review")]),
    ([“The AI wrote it, and it works.”], [A working program is taken as the learner's own.], [“What does line 12 do? Take it out, and tell me what you expect.”], [Activities, #page-of("activities", "d9-log")]),
  ), (1fr, 0.9fr, 1.1fr, 0.62fr))

  // ---- only in the guide: less, and more ----
  block(breakable: false, above: 1.6em, {
    g-head[For a learner who needs less, or more]
    g-table(([The learner], [What to change]), (
      ([Needs less], [Keep to paper: the cards, the fingerprint by hand, the draw with the envelope and its three cheats, and a real draw with numbered slips. Read the Web3 pages on a fingerprint and on sealing first, and the first two Cybersecurity pages. The site's plan above says what to keep with about half the hours.]),
      ([Needs more], [Give the twist with no reveal, and let the learner build a draw for two organisers. Or let the learner write tests for the program as a file of its own, and a second program in another language that must agree. A learner who wants a harder sum can show why #code("shuffle_a") is never fair from three names on.]),
      ([Is older, and starts here], [Stages are not ages. An older learner can start with the program, and spend the time on the review and on the page for parents. The sums of Step 2 and the draw on paper still come first, because the rest leans on them.]),
    ), (auto, 1fr))
  })

  // ---- only in the guide: the open hours ----
  g-head[A ladder, for the open hours]
  let open-idea = { let t = plain(plan.rows.last().at(3).x); lower(t.first()) + t.slice(1) }
  where-line(in-activities("d9-ladder", last: "d9-ladder2"))
  par[The plan leaves #plain(plan.rows.last().at(2).x) hours open. The site suggests this for them: #open-idea The books add one more choice.]
  par[In the Activities book, Wen and Adi spend a week at a partner school in Korea. Five students of the host class share out five jobs with a ladder: #num-word(LD.lines) lines, the lots covered at the foot, and legs between the lines. The organiser draws some legs, and then every player adds one. The game is called sadaritagi in Korea. It is also played in Japan and in China, under other names. Seoyeon and Dohyun are made up for the story.]
  par[The ladder does on a board what the mission's draw does with fingerprints. The covered lots are the commitment. The leg that each player adds is the public number, and every player has a hand in it. A ladder always takes each line to a lot of its own, so it pairs people with things, which a draw for places does not do. In the story the five visitors use one in November to draw their host families.]
  block(breakable: false, {
    par[It has one weakness to find. With few legs, a line tends to end near where it started. This table gives the chance, in per cent to the nearest whole number, that the line on the far left ends at each lot, when the legs are drawn at random between neighbouring lines. An even draw would give #LD.even to each.]
    g-table(([Legs on the ladder], ..range(1, LD.lines + 1).map(i => [Lot #i])), LD.random.map(r => ([#r.legs], ..r.ends.enumerate().map(((i, e)) => if r.tiny.at(i) [less than 1] else [#e]))), (1.6fr,) + (1fr,) * LD.lines)
  })
  par[So a class that wants a fair ladder draws many legs, and lets many hands draw them. The last question on #page-of("activities", "d9-ladder2") leads there: with four legs, line 1 can reach lot #LD.lines only if every leg carries it one step to the right. That is #num-word(LD.reach.four.ways) ladder in #LD.reach.four.of, and the table shows it as less than 1.]
  par[You need no visit and no partner school. Any five jobs and a board will do. One classmate's way of playing is not a whole country's, so let a learner who knows the game from home show how their family plays it.]
  par(text(size: 0.92em, fill: quiet)[The facts about the ladder game and about gawi-bawi-bo are from Wikipedia's articles “Ghost Leg” and “Rock paper scissors”. Those about the beacon are from NIST's release of 11 June 2025, and those about SHA-256 from Wikipedia's article “SHA-2”. They were checked on #CHECKED. The speed of a guesser on #area-pages("Cybersecurity", "d9-guess") of the Cybersecurity textbook is a supposition, and that page says so.])

  // ---- the rest of the site's mentor notes ----
  for title in ("Answers for Step 2", "With no devices", "Safety and permission", "Lessons to draw on", "Why it is built this way") {
    let c = mc(title)
    // These notes follow the six steps and belong to no section before them, so each is a section of its own in the bookmarks.
    block(above: 1.3em, below: 0.5em, sticky: true, titled(2, c.title, h-display(1.2em, [#if title == "Safety and permission" { g-mark(m, "safety") }#c.title])))
    show-blocks(m, inside(c), key: "mentor", skip: SKIP)
    if title == "With no devices" { par[The Activities book already works this way, on #page-of("activities", "d9-envelope"). There the die is rolled twice, for the tens and the ones.] }
    if title == "Safety and permission" { list[The Activities book asks for roles and initials only, and for entry numbers on anything that is pinned up.] }
    if title == "Lessons to draw on" { list[#cyber.replace(regex("the Grade \\d+ outcome"), "the outcome")] }
  }
}
