// Parts of a page that every mission's books use: the mission's name at its start, the pointers between the four books,
// and the headings and tables of the two mentor's books. A mission's own drawings stay in its book.typ.
// A part that needs to know the mission takes it as its first argument, and the mission's book.typ gives it a short name.
#import "look.typ": *
#import "page.typ": *
#import "blocks.typ": *
#import "site.typ": *

// ---------- words and numbers ----------
#let cap(s) = upper(s.first()) + s.slice(1)
// 46656 as 46,656
#let group(n) = {
  let s = str(n)
  let k = s.len()
  s.clusters().enumerate().map(((i, ch)) => if i > 0 and calc.rem(k - i, 3) == 0 { "," + ch } else { ch }).join()
}
// "once", "twice" or "4 times"
#let times(n) = if n == 1 [once] else if n == 2 [twice] else [#n times]

// ---------- small drawings ----------
// A box for one thing in a row: a throw, a roll, a guess. n is its small number, in the corner.
// The number is dark, because a pale number of this size is lost in a photocopy.
#let cellbox(body, size, fill: white, n: none, strong: false, dashed: false, dot: false) = box(width: size, height: size, radius: 1.5mm, fill: fill,
  stroke: if dashed { (paint: edge, thickness: 1.1pt, dash: (3pt, 2.4pt)) } else { (if strong { 2.2pt } else { 1.1pt }) + edge }, {
  if n != none { place(top + left, dx: 0.8mm, dy: 0.6mm, text(size: 7pt, weight: 600, fill: ink, features: (), str(n))) }
  // a dot in the corner marks a box that is also filled: a black and white copy turns the fill white and keeps the dot
  if dot { place(top + right, dx: -1.1mm, dy: 1.1mm, circle(radius: 0.8mm, fill: edge)) }
  if body != none { align(center + horizon, body) }
})
// The gaps in a row of boxes: a wider one after every fifth box.
#let gutters(n, small: 1.4mm, big: 3.4mm) = range(calc.max(n - 1, 0)).map(i => if calc.rem(i, 5) == 4 { big } else { small })
// Right, and not right. The two differ in shape as well as in colour.
#let yes = box(width: 6.6mm, height: 6.6mm, radius: 50%, fill: ok-ink, align(center + horizon, icon(LOOK.icons.tick, size: 4.4mm, colour: white, weight: 3, alt: "tick")))
#let no = box(width: 6.6mm, height: 6.6mm, align(center + horizon, text(size: 13pt, weight: 700, fill: muted, features: (), sym.times)))
// A score, as a number with its words.
#let score(label, n, of: 10, words: none) = box(inset: (x: 4mm, y: 3mm), radius: R, stroke: 1.1pt + edge, fill: white,
  stack(spacing: 2.2mm, text(size: 0.66em, weight: 600, fill: quiet, label), [#h-display(1.5em, str(n)) #h(0.15em) #text(size: 0.82em, if words == none [right out of #of] else { words })]))

// ---------- a learner's page ----------
// The mission's name where it starts in the Textbook, with its stage and its areas.
#let mission-title(m) = context block(width: 100%, radius: R + 1.4mm, fill: cc(), stroke: 1.3pt + edge, inset: (x: 7mm, y: 6mm), {
  grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
    text(size: 0.56em, weight: 700, tracking: 0.06em, fill: edge, upper[Stage #m.stage mission]),
    m.meta.filter(x => x.at("area", default: 0) == 1).map(x => chip(x.s, size: 0.56em)).join(h(0.4em)))
  v(1.5mm)
  title-mark
  titled(1, m.title, par(leading: 0.4em, h-display(2em, m.title, weight: 800)))
  step-after-title
})
// The same in the Activities book, with the dashed edge of a book to write in.
#let mission-title-write(m) = context block(width: 100%, radius: R + 1.4mm, fill: cc(), stroke: (paint: edge, thickness: 1.5pt, dash: (5pt, 3.5pt)), inset: (x: 6mm, y: 5mm), {
  text(size: 0.66em, weight: 700, tracking: 0.06em, fill: edge, upper[Stage #m.stage mission])
  v(1mm)
  title-mark
  titled(1, m.title, par(leading: 0.4em, h-display(1.9em, m.title, weight: 800)))
  step-after-title
})
#let page-no(kind, key) = { let p = REFS.at(kind, default: (:)).at(key, default: none); if p == none { "?" } else { str(p) } }
// "page 5", "pages 5 and 6" or "pages 5 to 7": where a part of the mission is in one of the learner's books.
#let pages-of(kind, first, last: none) = {
  let a = page-no(kind, first)
  let b = if last == none { a } else { page-no(kind, last) }
  if a == b [page #a] else if a != "?" and b != "?" and int(b) == int(a) + 1 [pages #a and #b] else [pages #a to #b]
}
// From a Textbook page to the learner's own page, and back. last names the last page, where the story runs over more than one.
#let your-turn(key) = go-to[Your turn. Activities book, #page-of("activities", key).]
#let read-first(key, last: none) = context block(width: 100%, inset: (x: 3.4mm, y: 2.2mm), radius: R, stroke: (paint: edge, thickness: 0.9pt, dash: (4pt, 3pt)),
  text(size: 0.86em, weight: 600)[#icon(KINDS.textbook.icon, size: 1em, colour: edge, weight: 2) #h(0.3em) The story is in the Textbook, #pages-of("textbook", key, last: last).])
// A line that tells the learner to stop, before a page that would give something away. It stands on a right-hand page,
// so that the answer is over the leaf and not on the page beside it. The build stops if it does not.
#let stop-here(body, width: 88%) = centre(block(width: width, inset: (x: 5mm, y: 4mm), radius: R, stroke: 2.2pt + edge, fill: white,
  align(center, text(weight: 700, [#body#right-mark("A stop box")]))))
#let score-line(body, of: 10) = block[#body #h(0.3em) #wbox(size: 12mm) #h(0.3em) out of #of]
// What this mission gives evidence for, on the page of What I keep.
#let trusted(body) = context block(width: 100%, radius: R, fill: tint(cc(), 30), stroke: 1.3pt + edge, inset: 5mm, [
  #text(size: 0.6em, weight: 700, tracking: 0.06em, upper[What I can be trusted to do])
  #v(1mm)
  #text(size: 1.1em, weight: 600, body)
])
// The answers that the site offers for one of its choices, by the first words of the question.
#let radio-options-of(m, key, starts, part: none) = {
  let got = all-blocks(view(m, key, part: part)).find(b => b.t == "radios" and plain(b.legend).starts-with(starts))
  if got == none { panic(m.name + ": no choice that starts \"" + starts + "\" in " + key) }
  got.options.map(o => plain(o))
}

// ---------- a mentor's page ----------
// Where a part of the mission is in the two learner's books.
#let pages-line(t, a) = block(width: 100%, sticky: true, inset: (x: 3mm, y: 2mm), radius: 1.4mm, fill: mentor-grey, stroke: 0.8pt + muted, {
  set text(size: 0.92em, weight: 600)
  let cells = ()
  if t != none { cells.push([#icon(KINDS.textbook.icon, size: 1em, colour: edge, weight: 2) #h(0.2em) Textbook, #t]) }
  if a != none { cells.push([#icon(KINDS.activities.icon, size: 1em, colour: edge, weight: 2) #h(0.2em) Activities book, #a]) }
  grid(columns: (1fr,) * cells.len(), column-gutter: 4mm, ..cells)
})
// A page of a mentor's book that a trial pack points to: the plan, the habit, what to look for and what a learner may say
// in the Teaching guide, and the levels in the Solutions book. The mark sits inside the heading, so it moves with it.
#let g-mark(m, what) = ref-mark("g-" + what + "-" + m.name)
#let s-mark(m, what) = ref-mark("s-" + what + "-" + m.name)
// In a mentor's book the mission is a heading of level 1, a part of it of level 2, and a step or a smaller part of level 3.
// `name` is the bookmark's words, for a heading that holds a mark.
#let g-head(body, name: auto) = block(above: 1.5em, below: 0.7em, sticky: true, titled(2, if name == auto { body } else { name }, h-display(1.5em, body)))
#let g-sub(body, name: auto) = block(above: 1.3em, below: 0.5em, sticky: true, titled(3, if name == auto { body } else { name }, h-display(1.2em, body)))
// The heading of one of the six steps, with the title that the step has on the site.
#let g-step-of(m, key) = context {
  let s = step-of(m, key)
  step-mark(key, s.n, s.name)
  block(above: 1.6em, below: 0.7em, sticky: true, grid(columns: (auto, 1fr), column-gutter: 3mm, align: horizon,
    box(width: 9mm, height: 9mm, radius: 50%, fill: cc(), stroke: 1pt + edge, align(center + horizon, step-icon(key, size: 5.2mm, colour: edge))),
    { let t = all-blocks(view(m, key)).find(b => b.t == "stephead").title; titled(3, [Step #s.n: #t], h-display(1.4em)[#g-mark(m, "step-" + key)Step #s.n: #t]) }))
}
// A table of a mentor's book: a head row and plain rows.
#let g-table(head, rows, widths) = {
  set par(justify: false)
  // A row stays whole: it moves to the next page before it breaks across two.
  set table.cell(breakable: false)
  table(columns: widths, stroke: none, inset: (x: 2.2mm, y: 1.8mm), align: left + top,
    fill: (x, y) => if y == 0 { soft } else { none },
    table.header(table.hline(stroke: 0.9pt + edge), ..head.map(h => text(weight: 600, h)), table.hline(stroke: 0.9pt + edge)),
    ..rows.map(r => (..r, table.hline(stroke: 0.5pt + hair))).flatten(),
    table.hline(stroke: 0.9pt + edge))
}
// The mission's name on a mentor's page: a grey double edge, a band in the circle colour, and a few words below it.
#let mentor-band-of(m, body) = context block(width: 100%, radius: 2mm, fill: mentor-grey, stroke: (paint: muted, thickness: 2.4pt), inset: 1.2mm, block(width: 100%, radius: 1.2mm, stroke: 0.8pt + muted, inset: 0mm, clip: true, {
  block(width: 100%, fill: cc(), inset: (x: 5mm, y: 4mm), below: 0mm, {
    grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
      text(size: 0.8em, weight: 700, tracking: 0.06em, upper[Stage #m.stage mission]),
      m.meta.map(x => if x.at("area", default: 0) == 1 { chip(x.s, size: 0.78em) } else { box(inset: (x: 0.7em, y: 0.34em), radius: 1em, fill: white, stroke: 0.8pt + edge, text(size: 0.78em, weight: 600, x.s)) }).join(h(0.4em)))
    v(1mm)
    titled(1, m.title, h-display(2.4em, m.title, weight: 800))
  })
  block(width: 100%, inset: (x: 5mm, y: 3.6mm), text(size: 1.08em, body))
}))
// The five levels of trust, from the site's own list, as a row of boxes.
#let levels(options) = grid(columns: (1fr,) * options.len(), column-gutter: 1.6mm, ..options.map(o => block(width: 100%, height: 19mm, inset: 2mm, radius: 1.4mm, stroke: 0.8pt + muted, fill: mentor-grey, {
  let (n, words) = o.split(": ")
  text(size: 0.92em)[#text(weight: 700, n) #linebreak() #words]
})))

// ---------- the solutions book ----------
// A heading for one part of the mission, with the pages of the two learner's books beside it.
// t and a are the first and last page marks of the part in the Textbook and in the Activities book.
#let s-head-of(m, key, title, t: none, a: none) = {
  if key != none { let s = step-of(m, key); step-mark(key, s.n, s.name) }
  g-head(title)
  pages-line(if t == none { none } else { pages-of("textbook", t.at(0), last: t.at(1)) }, if a == none { none } else { pages-of("activities", a.at(0), last: a.at(1)) })
}
#let s-sub(body, name: auto) = block(above: 1.2em, below: 0.5em, sticky: true, titled(3, if name == auto { body } else { name }, h-display(1.12em, body)))
// What the Activities book asks, and the answer or what to listen for.
#let answers(..rows) = g-table(([In the Activities book], [The answer, or what to listen for]), rows.pos(), (0.72fr, 1.4fr))
// A worked example from the Textbook, in a frame.
#let worked(body, label: [In the Textbook]) = block(width: 100%, breakable: false, above: 0.9em, below: 0.9em, radius: R, stroke: 0.9pt + hair, fill: white, inset: (x: 4mm, y: 3.4mm), {
  text(size: 0.8em, weight: 700, tracking: 0.05em, fill: quiet, upper(label))
  v(1.6mm)
  body
})

// ---------- from Stage 7: the textbooks go by area ----------
// A learner at Stage 7 or later has one Activities book for the circle, and a textbook for each area. The order turns round:
// the learner tries first, in the Activities book, and reads afterwards, in the area textbook. These are the pointers.
// The name of each area textbook's file in books/areas, which is also the name its page numbers are kept under.
#let AREA-BOOKS = ("Informatics": "informatics", "AI": "ai", "Cybersecurity": "cybersecurity", "Web3": "web3", "Quantum": "quantum", "Financial literacy": "financial-literacy")
#let area-pages(area, first, last: none) = pages-of(AREA-BOOKS.at(area), first, last: last)
// Where a mission is in one book that a learner holds. A mission's book.typ lists these as SPANS: the name that the book's
// page numbers are kept under, the first and last page mark, and for a textbook of an area its name, part and chapter.
// The guide's table of books and the entry page (books/start-here.typ) both read the list, so they give the same pages.
#let span-of(spans, book) = { let s = spans.find(s => s.book == book); if s == none { panic("no span for the book " + book) }; s }
#let span-pages(spans, book) = { let s = span-of(spans, book); pages-of(book, s.first, last: s.last) }
// In the Activities book, at the foot of a page: where to read about what the learner has just tried.
#let read-after(area, first, last: none) = block(width: 100%, inset: (x: 3.4mm, y: 2.2mm), radius: R, stroke: (paint: edge, thickness: 0.9pt, dash: (4pt, 3pt)),
  grid(columns: (auto, 1fr), column-gutter: 0.6em, align: (left + horizon, left + horizon),
    chip(area, size: 0.7em), text(size: 0.86em, weight: 600)[Read after you have tried: #area textbook, #area-pages(area, first, last: last).]))
// In an area textbook, at the foot of a page: back to the learner's own page.
#let back-to(first, last: none, body: [Back to your own work]) = context go-to[#icon(KINDS.activities.icon, size: 1em, colour: edge, weight: 2) #h(0.3em) #body: Activities book for #circle-of(circle-no.get()).stages, #pages-of("activities", first, last: last).]
// In a mentor's book: where a part of the mission is in the learner's books, as a line of cells. A cell that is none is left out.
#let in-activities(first, last: none) = [#icon(KINDS.activities.icon, size: 1em, colour: edge, weight: 2) #h(0.2em) Activities book, #pages-of("activities", first, last: last)]
#let in-area(area, first, last: none) = [#icon(LOOK.areas.at(area).icon, size: 1em, colour: edge, weight: 2) #h(0.2em) #area textbook, #area-pages(area, first, last: last)]
#let where-line(..cells) = block(width: 100%, sticky: true, inset: (x: 3mm, y: 2mm), radius: 1.4mm, fill: mentor-grey, stroke: 0.8pt + muted, {
  set text(size: 0.92em, weight: 600)
  let c = cells.pos().filter(x => x != none)
  grid(columns: (1fr,) * c.len(), column-gutter: 4mm, ..c)
})
// The heading of a part of the mission in the Solutions book, with its pages in the learner's books as cells.
#let s-head-at(m, key, title, ..cells) = {
  if key != none { let s = step-of(m, key); step-mark(key, s.n, s.name) }
  g-head(title)
  where-line(..cells)
}

// ---------- a mentor's book from Stage 7: the site's own blocks, with notes that only the books have ----------
// The blocks of the site without the ones that drop() names, at any depth.
#let prune(blocks, drop) = blocks.filter(b => not drop(b)).map(b => if "b" in b { let c = b; c.insert("b", prune(b.b, drop)); c } else { b })
// A note that only the books have, beside the site's own words.
#let in-books(body) = block(width: 100%, breakable: false, above: 0.8em, below: 0.9em, inset: (x: 3mm, y: 2mm), radius: 1.4mm, fill: mentor-grey, [#text(weight: 700)[In the books.] #body])
#let part-label(body) = block(above: 1.2em, below: 0.5em, sticky: true, text(size: 0.86em, weight: 700, tracking: 0.05em, fill: quiet, upper(body)))
// The name of a block of the site: a card's title, the question of a choice inside a card with no title, or the heading inside a box.
#let title-of(b) = {
  if b.t == "card" and b.title != "" { b.title }
  else if "b" in b {
    let head = b.b.find(x => x.t == "h")
    let choice = b.b.find(x => x.t == "radios")
    if head != none { plain(head.x) } else if choice != none { plain(choice.legend) } else { none }
  } else { none }
}
