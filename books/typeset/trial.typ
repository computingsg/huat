// A trial pack: the sheets that a mentor fills in while trying one mission with learners, and sends back.
// books/<volume>/trial-<mission>.typ calls trial-pack(m, T). m is the mission, and T is the TRIAL of <mission>/trial.typ:
// the few things that only this mission's pack says. The plan, the twists, the level and the list of evidence come from
// the mission's own page (books/gen/<mission>.json), and the page numbers from the books of its volume. So a pack cannot
// keep an old copy of them.
//
// A pack has nine pages. Printed on one side or on both, each sheet comes out whole:
//   1, 2   How the trial works       the mentor keeps them: what to do, then what stays private and what comes back
//   3, 4   Run sheet                 a row for each session, then what was said and the pages that went wrong
//   5 to 8 Mentor's report           the run, what happened, a level for each learner, and two made-up records
//   9      Learner's sheet           one copy for each learner, so it is the last page and has no back
// A mentor may follow the mission's shorter plan. So the report asks, for each piece of work, how many learners it was
// set for and how many finished it, and T.short marks the lines that the shorter plan leaves out or cuts down.
// The two made-up records are the same for every mentor who tries the mission. They test whether two mentors reach the
// same level from the same evidence, which is the first thing that the plan asks of a trial.
#import "look.typ": *
#import "page.typ": *
#import "blocks.typ": *
#import "site.typ": *
#import "parts.typ": *

// ---------- the pack as a document ----------
// The edition is in the foot of every page, because the sheets of a pack are separated. It is EDITION in look.typ, the
// same code as at the foot of every book page. The first packs, of 30 December 2026, carry no edition: a sheet without
// one is from edition 1. The foot is dark, so that a photocopy of a sheet still says which edition and which page it is.
#let sheet-name = state("huat-trial-sheet", none)
#let trial-book(m, body) = {
  set document(title: "HUAT, trial pack, " + m.title, author: "computing.sg")
  // numbering writes the page labels that a PDF viewer shows. The foot draws the number itself.
  set page(paper: "a4", margin: (x: 17mm, top: 15mm, bottom: 21mm), header: none, footer-descent: 9mm, numbering: "1",
    footer: context {
      let s = sheet-name.get()
      grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
        text(size: 8pt, fill: ink, weight: 600)[HUAT #sym.dot.c Trial pack #sym.dot.c #m.title#if s != none [ #sym.dot.c #s] #sym.dot.c #EDITION],
        text(size: 8pt, fill: ink, weight: 600)[Page #counter(page).get().first() of #counter(page).final().first()])
    })
  set text(font: body-font, size: 10.5pt, fill: ink, lang: "en", region: "gb", hyphenate: false, number-type: "lining")
  set par(leading: 0.62em, spacing: 0.95em, justify: false)
  set list(marker: text(fill: edge, sym.bullet), indent: 0.2em, body-indent: 0.55em)
  set enum(indent: 0.2em, body-indent: 0.55em)
  show link: it => it
  show: firm-marks
  show: show-described
  circle-no.update(m.circle)
  book-kind.update("guide")
  body
}

// ---------- the parts of a sheet ----------
// The head of a page: the pack and the mission in a band of the circle's colour, whether the page comes back, and its name.
// sheet is the name of the whole sheet, for the foot of the page.
#let sheet-head(m, name, sheet: none, back: true, sub: none) = {
  sheet-name.update(if sheet == none { name } else { sheet })
  context block(width: 100%, radius: 2mm, fill: cc(), stroke: 1pt + edge, inset: (x: 4mm, y: 2.4mm), below: 4mm,
    grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
      [#text(size: 0.74em, weight: 700, tracking: 0.06em, upper[Trial pack #sym.dot.c Stage #m.stage mission]) #h(0.9em) #text(font: display, weight: 700, size: 1.05em, m.title)],
      box(inset: (x: 2.8mm, y: 1.2mm), radius: 4mm, fill: if back { edge } else { white }, stroke: 0.9pt + edge,
        text(size: 0.8em, weight: 700, fill: if back { white } else { edge }, if back [Send this page back] else [Keep this page]))))
  block(below: if sub == none { 1.3em } else { 1.15em }, grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
    titled(1, name, h-display(1.9em, name)),
    if back { box(baseline: 30%, [#text(size: 0.86em, weight: 600)[Run code]#h(2mm)#box(width: 24mm, height: 8mm, radius: 1.4mm, stroke: 1pt + edge, fill: white, baseline: 30%)]) }))
  if sub != none { block(below: 1.1em, sub) }
}
#let t-sub(body) = block(above: 1.25em, below: 0.55em, sticky: true, titled(2, body, h-display(1.2em, body)))
// Choices to ring, each in its own outline.
#let ring(..options) = {
  set par(leading: 1.15em)
  options.pos().map(o => box(inset: (x: 3mm, y: 1.5mm), radius: 5mm, stroke: 0.9pt + rule-colour, o)).join(h(2.2mm))
}
// A label, and choices to ring beside it.
#let ring-line(label, ..options) = block(width: 100%, breakable: false, above: 0.85em, below: 0.85em,
  grid(columns: (auto, 1fr), column-gutter: 3mm, align: (left + horizon, left + horizon), text(weight: 600, label), ring(..options)))
// A question, and the place to answer it.
#let q(label, body, hint: none) = block(width: 100%, breakable: false, above: 1.15em, below: 0.4em, {
  block(below: 0.6em, [#text(weight: 600, label)#if hint != none [ #text(fill: quiet, hint)]])
  body
})
#let lines(n, height: 8.6mm) = wlines(n, height: height)
#let small-box(width: 12mm, height: 8mm) = box(width: width, height: height, radius: 1.4mm, stroke: 1pt + edge, fill: white, baseline: 30%)
#let tick-box = box(width: 4.8mm, height: 4.8mm, radius: 0.8mm, stroke: 1pt + edge, fill: white)
// A table to write in: a head row, and rows of one height. first gives the words of a row's first cell.
#let form-table(head, widths, n, height: 12mm, first: none, cells: none) = {
  set table.cell(breakable: false)
  table(columns: widths, rows: (auto,) + (height,) * n, stroke: 0.6pt + rule-colour, inset: (x: 2mm, y: 1.6mm),
    align: (x, y) => if y == 0 { left + bottom } else { left + horizon },
    fill: (x, y) => if y == 0 { soft } else { white },
    ..head.map(h => text(weight: 600, size: 0.9em, h)),
    ..range(n).map(r => range(head.len()).map(c => if cells != none { cells(r, c) } else if c == 0 and first != none { first(r) } else { [] })).flatten())
}

// ---------- what the pack takes from the mission's page ----------
#let mentor-card(m, starts) = {
  let c = all-blocks(view(m, "mentor")).find(b => b.t == "card" and b.title.starts-with(starts))
  if c == none { panic(m.name + ": no mentor card that starts \"" + starts + "\"") }
  c
}
// The plan: its head, its rows, which column holds the hours, and the sentence about a shorter plan.
#let plan-of(m) = {
  let c = mentor-card(m, "A plan for")
  let t = nth(inside(c), "table", 1)
  let head = t.rows.first().map(c => plain(c.x))
  (head: head, rows: t.rows.slice(1).map(r => r.map(c => plain(c.x))), hours: head.position(h => h == "Hours"),
    short: inside(c).filter(b => b.t == "p").map(b => plain(b.x)).find(x => x.starts-with("With about")))
}
// The names of the twists that a mentor chooses from. A mission with one twist has none to choose.
#let twists-of(m) = {
  let c = all-blocks(view(m, "mentor")).find(b => b.t == "card" and b.title == "The twist")
  if c == none { return () }
  inside(c).filter(b => b.t == "ul").map(b => b.i).join().map(i => i.x.first().s.trim().trim(".", at: end))
}
// The one thing that the mission gives evidence for, as the site's choice of a level names it, and the five levels.
#let level-of(m) = {
  let pick = all-blocks(view(m, "mentor")).find(b => b.t == "pick")
  if pick == none { panic(m.name + ": no choice of a level in the mentor notes") }
  let label = plain(pick.label)
  if not label.starts-with("Level for ") { panic(m.name + ": the choice of a level no longer starts with \"Level for\"") }
  (thing: label.slice("Level for ".len()), options: pick.options)
}
// What a learner keeps, without the counts that the site shows as the learner works.
#let kept-of(m) = all-blocks(view(m, "evidence")).find(b => b.t == "marks").items.map(x => x.replace(regex(" \\(\\d+ (of \\d+|so far)\\)$"), ""))
#let has-page(kind, key) = REFS.at(kind, default: (:)).at(key, default: none) != none
#let g-page(m, what) = page-of("guide", "g-" + what + "-" + m.name)

// ---------- pages 1 and 2: how the trial works, and what stays private ----------
#let how-page(m, T) = {
  let aloud = m.circle == 1
  let who = if aloud { "child" } else { "learner" }
  let unit = lower(plan-of(m).head.first())   // a session or a week, as the mission's plan counts
  sheet-head(m, [How the trial works], back: false,
    sub: [This pack is for a mentor who tries the mission with learners. It asks you to run the mission as its pages say, to write down what happens, and to send the sheets back.])
  t-sub[What it is for]
  [We write these missions. We want to find where this one fails, so that it can be mended before more missions are written in the same shape. The most useful thing you can tell us is where a learner got stuck, and on which page. Nothing in this pack marks a learner or a mentor. A few learners can show where a page fails. They cannot show that a mission works, or that one mission is better than another.]
  t-sub[The sheets]
  {
    set table.cell(breakable: false)
    table(columns: (auto, auto, 1fr, auto), stroke: 0.6pt + rule-colour, inset: (x: 2.4mm, y: 1.7mm), align: left + horizon,
      fill: (x, y) => if y == 0 { soft } else { white },
      ..([Sheet], [Pages], [Who writes on it], [When]).map(h => text(weight: 600, size: 0.9em, h)),
      text(weight: 600)[How the trial works], [1 and 2], [Nobody. They are yours to keep.], [],
      text(weight: 600)[Run sheet], [3 and 4], [You], [After each #unit],
      text(weight: 600)[Mentor's report], [5 to 8], [You], [After the last #unit],
      text(weight: 600)[Learner's sheet], [9], if aloud [You, on one copy for each child] else [Each learner, on a copy of their own], [After the last #unit])
  }
  block(above: 0.8em)[Print pages 1 to 8 once, on one side of the paper or on both. Print page 9 once for each #who.]
  t-sub[Before you start]
  enum(
    [Read the Teaching guide. The plan is on #g-page(m, "plan"), the twist on #g-page(m, "step-twist"), what to look for on #g-page(m, "look"), and the notes on safety and permission on #g-page(m, "safety").],
    T.small,
    [Choose the full plan, or the shorter one that is printed under the run sheet. The report asks which work you set, so work that you leave out counts against nobody.],
    [Keep the mission's two rules. In Think first the learner tries alone, before any help. The twist stays a secret until its #unit.],
    [Read page 2, and tell each #who what it asks you to tell them. If you are not the #who's parent, follow the rules of your school or group on permission too.])
  t-sub[While it runs]
  list(
    [After each #unit, fill in one row of the run sheet.],
    [When a learner says something that shows how they are thinking, write it on page 4.],
    [When a page goes wrong, write the book and the page there too.])
  t-sub[At the end]
  list(
    if aloud [Copy the learner's sheet once for each child. Ask its questions aloud, and write the answers.] else [Copy the learner's sheet once for each learner. Each learner fills one in alone.],
    [Write the mentor's report. On its last two pages you give each of your learners a level, and you give a level to two made-up records.])
  v(1fr)
  block(width: 100%, breakable: false, radius: R, stroke: 0.9pt + hair, inset: 3.4mm,
    grid(columns: (auto, 1fr), column-gutter: 3.4mm, align: horizon,
      box(fill: white, site-code(m.name, "start", 20mm)),
      [#block(below: 0.5em, h-display(1.05em)[What you need]) The books for this mission, or its page on the site: #link(m.address)[#m.address.replace("https://", "")]. The Teaching guide lists the rest on #page-of("guide", T.key). Use the books of the same edition as this pack. The foot of every page names the edition.]))
}

// What a mentor tells a learner first, what never goes on a sheet, and who reads the sheets. The person who gives the pack
// writes the last part by hand, because the pack cannot know it: where the sheets go, who reads them and when they are
// destroyed. The run code ties a mentor's sheets together with no name on them.
#let private-page(m, T) = {
  let aloud = m.circle == 1
  let who = if aloud { "child" } else { "learner" }
  let unit = lower(plan-of(m).head.first())
  sheet-head(m, [What stays private], sheet: [How the trial works], back: false,
    sub: [The sheets that you send back are about the pages of the mission, and not about a #who. This page says what to tell a #who first, what never goes on a sheet, and who reads the sheets.])
  t-sub[Tell each #who first]
  [Before the first #unit, tell each #who three things. Tell a parent too, if you are not one.]
  enum(
    [You will write down some of what they do and say, so that the pages can be mended.],
    [No name goes on any sheet.],
    [They may say no to the sheets and still do the mission.])
  [If a #who or a parent says no, run the mission with them all the same, and leave that #who off every sheet.]
  t-sub[What never goes on a sheet]
  list(
    [The name of a learner, a family or a school. Call your learners A, B, C on every sheet.],
    [Anything that shows who a learner is, such as where they live or what happened in their family.],
    [A real password or passphrase, a detail of a bank account, or a list of the apps and records that a real person keeps.])
  t-sub[Photographs]
  list(
    [Send no photograph of a learner.],
    [A photograph of a page of work is welcome if the #who says yes, and if it shows no name, no face and nothing from the list above.],
    [Send no photograph of a screen that shows an account, a real person's records or a chat with an AI tool.])
  t-sub[What a learner said]
  [On page 4 you write what your learners said. Their own words are the most useful. If you write a line in your own words, put (m) after it. We read these lines to find what to mend. A learner's words are printed in a book only after they are put into other words, or after the learner and a parent have said yes.]
  v(1fr)
  mentor(title: "From the person who gave you this pack")[
    #block(below: 0.9em)[They fill in these four lines before you start. If a line is empty, ask them.]
    #grid(columns: (auto, auto, 1fr), column-gutter: 3mm, align: horizon,
      text(weight: 600)[Run code], box(width: 24mm, height: 8mm, radius: 1.4mm, stroke: 1pt + edge, fill: white),
      [Copy it to the top of every sheet that you send back. It ties your sheets together without a name.])
    #v(1mm)
    #wline(label: text(weight: 600)[Send the sheets to:], height: 9mm)
    #wline(label: text(weight: 600)[Who reads them:], height: 9mm)
    #wline(label: text(weight: 600)[They are destroyed by:], height: 9mm)
  ]
  v(2mm)
  card(title: [What to send back])[The run sheet, the mentor's report and one learner's sheet for each #who. If you can send only one, send the run sheet. Pages 1 and 2 are yours to keep.]
}

// ---------- pages 3 and 4: the run sheet ----------
#let run-pages(m, T) = {
  let plan = plan-of(m)
  let n = plan.rows.len()
  let hours = plan.hours != none
  sheet-head(m, [Run sheet], sub: [Fill in one row after each #lower(plan.head.first()). The rows follow the plan on #g-page(m, "plan") of the Teaching guide.])
  ring-line([The plan we followed. Ring one.], [The full plan], [The shorter plan], [Our own])
  v(1mm)
  {
    set table.cell(breakable: false)
    let tick-head(body) = align(center + bottom, text(weight: 600, size: 0.74em, body))
    table(columns: (auto, auto) + (if hours { (15mm,) } else { () }) + (if hours { 15mm } else { 17mm }, 12.5mm, 12.5mm, 12.5mm, 1fr),
      rows: (auto,) + (calc.min(17mm, 176mm / n),) * n, stroke: 0.6pt + rule-colour, inset: (x: 2mm, y: 1.6mm),
      align: (x, y) => if y == 0 { left + bottom } else { left + horizon },
      fill: (x, y) => if y == 0 { soft } else { white },
      text(weight: 600, size: 0.9em, plan.head.at(0)), text(weight: 600, size: 0.9em, plan.head.at(1)),
      ..if hours { (text(weight: 600, size: 0.9em)[Hours planned],) } else { () },
      text(weight: 600, size: 0.9em, if hours [Hours it took] else [Minutes it took]),
      tick-head[As the pages say], tick-head[Changed], tick-head[Left out],
      text(weight: 600, size: 0.9em)[What changed, or where a learner got stuck],
      ..plan.rows.map(r => (text(weight: 600, r.at(0)), text(size: 0.95em, r.at(1)), ..if hours { (align(center, r.at(plan.hours)),) } else { () },
        [], align(center, tick-box), align(center, tick-box), align(center, tick-box), [])).flatten())
  }
  if plan.short != none { block(above: 0.9em, text(fill: quiet)[The shorter plan: #plan.short]) }
  pagebreak()

  sheet-head(m, [As it happens], sheet: [Run sheet], sub: [This is the second page of the run sheet. Write on it during a session, or straight after, while you still have the words.])
  t-sub[What a learner said]
  [The learner's own words if you can, with the learner's letter. Put (m) after a line that is in your words, and leave out anything that shows who the learner is. The rows on #g-page(m, "say") of the Teaching guide were written from the design of the mission. What learners say will take their place, once it is reworded.]
  v(1.5mm)
  form-table((plan.head.first(), [Learner], [The words]), (17mm, 17mm, 1fr), 7, height: 12.4mm)
  t-sub[A page that went wrong]
  [A learner could not read it or did not know what to do, or the page has a mistake.]
  v(1.5mm)
  form-table(([Book], [Page], [What went wrong]), (40mm, 17mm, 1fr), 7, height: 12.4mm)
}

// ---------- page 9: the learner's sheet ----------
#let learner-page(m, T) = {
  let c = m.circle
  let aloud = c == 1
  let young = c <= 3
  let tiles = ring(..T.parts, [None of them])
  let age = m.stage + 6
  sheet-head(m, [Learner's sheet], sub: if aloud [For the mentor: ask each question aloud, and ring or write the child's answer. Five minutes is enough.] else [This sheet is about the pages, not about you. There are no right answers.])
  set text(size: (13pt, 13pt, 12.5pt, 11pt, 11pt, 11pt).at(c - 1), features: if c <= 2 { ("ss02",) } else { () })
  block(above: 0.4em, below: 1.2em, grid(columns: (auto, auto, 12mm, auto, auto), column-gutter: 2.4mm, align: horizon,
    text(weight: 600, if aloud [The child's letter, not a name] else [My letter, not my name]), small-box(), [], text(weight: 600, if aloud [Age] else [My age]), small-box()))
  let fine = ([That is fine for me], [They are too young for me], [They are too old for me])
  if young {
    q([1. Which part would you do again? Ring one.], tiles)
    q([2. Which part was the hardest? Ring one.], tiles)
    q([3. Was there a page that you could not read by yourself? Ring one.], grid(columns: (auto, 1fr), column-gutter: 5mm, align: (left + horizon, left + bottom), ring([Yes], [No]), wline(label: [Which page?], height: 9mm)))
    q([4. What did you find out?], lines(3, height: 11mm))
    q([5. Wen and Adi are #age in this story. Ring one.], ring(..fine))
  } else {
    q([1. Which part would you do again? Ring one.], tiles)
    q([2. Which part would you leave out? Ring one.], tiles)
    q([3. In Think first you tried before anyone taught you. Ring one.], { ring([It helped me], [It made no difference], [It got in my way]); v(1mm); wline(label: [Why?], height: 8.6mm) })
    q([4. A page where you got lost.], grid(columns: (0.9fr, 0.5fr, 1.8fr), column-gutter: 4mm, wline(label: [Book], height: 8.6mm), wline(label: [Page], height: 8.6mm), wline(label: [What lost you?], height: 8.6mm)))
    q([5. After you had tried, you were sent to pages of a textbook. Ring one.], ring([I read them, and they helped], [I read them, and they did not help], [I did not read them]))
    q([6. Say what this mission was about, for a friend who has not done it.], lines(3))
    q([7. Wen and Adi are #age in this story. Ring one.], ring(..fine))
    q([8. What would you change first?], lines(2))
  }
}

// ---------- pages 5 to 8: the mentor's report ----------
#let report-pages(m, T) = {
  let level = level-of(m)
  let kept = kept-of(m)
  let twists = twists-of(m)
  let upper = m.circle >= 4
  let sheet = [Mentor's report]
  let who = if m.circle == 1 { "child" } else { "learner" }

  // ---- the run ----
  sheet-head(m, sheet, sub: [Write it after the last #lower(plan-of(m).head.first()). It has four pages: the run, what happened, levels, and two made-up records.])
  t-sub[The run]
  ring-line([I am], [A teacher], [A parent], [A volunteer in a community group], [Someone else])
  ring-line([We met], [At home], [In a school], [In a community group], [Somewhere else])
  ring-line([We used], [The books], [The site], [Both])
  ring-line([Screens], [None], [One, shared], [One for each learner])
  block(above: 1em, below: 0.4em, grid(columns: (auto, auto, 9mm, auto, auto, 9mm, auto, auto), column-gutter: 2.4mm, align: horizon,
    text(weight: 600)[Learners], small-box(), [], text(weight: 600)[Sessions], small-box(), [], text(weight: 600)[Hours in all], small-box()))
  t-sub[The books]
  {
    let books = if upper { ([Activities book],) + T.chapters.map(c => [#c.at(0) textbook, #area-pages(c.at(0), c.at(1), last: c.at(2))]) + ([Teaching guide], [Solutions book]) } else { ([Textbook], [Activities book], [Teaching guide], [Solutions book]) }
    let books = books + ([The mission's page on the site],)
    set table.cell(breakable: false)
    table(columns: (auto, auto, 1fr), stroke: 0.6pt + rule-colour, inset: (x: 2mm, y: 1.5mm), align: left + horizon,
      fill: (x, y) => if y == 0 { soft } else { white },
      ..([Book], [How much you used it. Ring one.], [Pages that you left out]).map(h => text(weight: 600, size: 0.9em, h)),
      ..books.map(b => (b, ring([A lot], [A little], [Not opened]), [])).flatten())
  }
  t-sub[What you set, and what your learners finished]
  [For each piece of work, write how many learners you set it for, and how many of them finished it. If you did not set it, write a dash under Set. It is the same work as on #page-of("activities", T.kept) of the Activities book.]
  v(1.5mm)
  {
    // T.short names, by their first words, the lines that the shorter plan leaves out (out) and those that it cuts down
    // (less, with what it asks for). Every one must find its line, so that a change to the mission's list cannot lose a mark.
    let short = T.at("short", default: (out: (), less: ()))
    for x in short.out + short.less.map(l => l.at(0)) {
      if kept.filter(k => k.starts-with(x)).len() != 1 { panic(m.name + ": not one line of what is kept starts \"" + x + "\"") }
    }
    let note-of(k) = {
      if short.out.any(x => k.starts-with(x)) { return [Not in the shorter plan] }
      let l = short.less.find(x => k.starts-with(x.at(0)))
      if l != none { return [The shorter plan: #l.at(1)] }
      none
    }
    let half = calc.ceil(kept.len() / 2)
    let two(a, b) = grid(columns: (12mm, 12mm), column-gutter: 1.6mm, align: center + horizon, a, b)
    let label(x) = text(size: 0.72em, weight: 600, x)
    let row(k) = block(width: 100%, breakable: false, grid(columns: (auto, 1fr), column-gutter: 2.4mm, align: (left + horizon, left + horizon),
      two(small-box(width: 12mm, height: 6.6mm), small-box(width: 12mm, height: 6.6mm)),
      { set par(leading: 0.45em); text(size: 0.95em, k); let n = note-of(k); if n != none { linebreak(); text(size: 0.8em, weight: 600, fill: quiet, n) } }))
    let col(items) = stack(spacing: 2.8mm, grid(columns: (auto, 1fr), column-gutter: 2.4mm, two(label[Set], label[Finished]), []), ..items.map(row))
    grid(columns: (1fr, 1fr), column-gutter: 6mm, col(kept.slice(0, half)), col(kept.slice(half)))
  }
  block(above: 0.9em, below: 0mm, wline(label: text(weight: 600)[If fewer finished than you set, the main reason:], height: 8.6mm))
  pagebreak()

  // ---- what happened ----
  sheet-head(m, [What happened], sheet: sheet)
  q([1. Where did the mission fail, or nearly fail? Name the one thing to mend first.], lines(3))
  q([2. What did you have to explain that the pages did not?], lines(2))
  q([3. Think first. Did your learners try alone before any help? Ring one.], { ring([All of them], [Some of them], [None of them]); v(1mm); wline(label: [What made it hard?], height: 8.6mm) })
  q([4. The twist.#if twists.len() > 0 [ Ring the one that you gave.] else [ Ring one.]], { if twists.len() > 0 { ring(..twists, [None]) } else { ring([I gave it], [I gave none]) }; v(1mm); wline(label: [What did your learners do? If you gave none, why?], height: 8.6mm); lines(1) })
  q([5. The moment that tests the habit. Did it come up? Ring one.], { ring([Yes], [No]); v(1mm); wline(label: [What did you see?], height: 8.6mm); lines(1) })
  q([6. Explain and pass on. Did the work reach the person it was for? Ring one.], { ring([Yes], [No], [We left this step out]); v(1mm); wline(label: [The kind of person, such as a parent or a classmate, and no name:], height: 8.6mm) })
  q([7. Did any moment worry you, for safety or for permission?], lines(1))
  q([8. Would you run this mission again? Ring one.], ring([Yes, as it is], [Yes, with changes], [No]))
  pagebreak()

  // ---- levels ----
  sheet-head(m, [Levels], sheet: sheet,
    sub: [On #g-page(m, "level") of the Teaching guide you give each #who a level for one thing: #text(weight: 600, level.thing). Write it here, with the one piece of evidence that decided it. If you saw too little to decide, write a question mark. That is a fair answer. If a second mentor worked with the same learners, each of you fills in a copy alone, before you compare.])
  levels(level.options)
  v(3mm)
  form-table(([Learner], [Age], [Level, or ?], [The evidence that decided it], [The help that you gave first, if any]), (17mm, 12mm, 15mm, 1fr, 52mm), 6, height: 15mm, first: r => text(weight: 600, "ABCDEF".at(r)))
  q([The Solutions book has a table, What each level may sound like#if has-page("solutions", "s-levels-" + m.name) [, on #page-of("solutions", "s-levels-" + m.name)]. Did it help you to decide? Ring one.], ring([Yes], [No], [I did not use it]))
  q([Which level was hard to decide, and why?], lines(3))
  pagebreak()

  // ---- two made-up records ----
  sheet-head(m, [Two made-up records], sheet: sheet,
    sub: [Every mentor who tries this mission reads these two records, and gives each a level for the same thing: #level.thing. Both are made up, and no learner wrote them. They check the levels, not you. We want to see whether mentors reach the same level from the same evidence. Decide alone, before you talk to another mentor.])
  for (i, r) in T.records.enumerate() {
    block(width: 100%, breakable: false, above: 1.3em, radius: R, stroke: 1.2pt + edge, fill: white, inset: 4.6mm, {
      block(below: 0.7em, titled(2, [Record #(i + 1)], h-display(1.15em)[Record #(i + 1)]))
      r
      v(2.5mm)
      grid(columns: (auto, auto), column-gutter: 3mm, align: horizon, text(weight: 600)[The level that I give. Ring one.], ring(..range(1, 6).map(n => text(weight: 700, str(n)))))
      v(1mm)
      wline(label: text(weight: 600)[What decided it:], height: 8.6mm)
      lines(2)
    })
  }
}

// ---------- the whole pack ----------
#let trial-pack(m, T) = {
  how-page(m, T)
  pagebreak()
  private-page(m, T)
  pagebreak()
  run-pages(m, T)
  pagebreak()
  report-pages(m, T)
  pagebreak()
  learner-page(m, T)
}
