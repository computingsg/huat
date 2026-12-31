// HUAT, the entry page: one page that says which file is which. A row of its table is one mission: its stage, how long
// it takes on the full plan and on the shorter one, what a mentor gathers, and the file of each book.
//
// Nothing on it is written a second time, so it cannot say something else than the books:
//   the stage, the hours, the shorter plan and the areas   the mission's own page (books/gen/<mission>.json)
//   what to gather, and where the mission is in each book  NEEDS and SPANS in <mission>/book.typ, which the guide reads too
//   the page numbers                                       the books as built, like every page number in the books
//   the number of pages in each file                       the files themselves, counted by books/tools/build.py
// A file that is not built here, such as a Solutions book where books/private is missing, gets no file name.
//
// Build it with: python3 books/tools/build.py    It is made last, by a build of everything. A build of one volume
// leaves it as it was. books/tools/check.py stops the build if it names a file that is not there, or leaves one out.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/trial.typ": plan-of, mentor-card, EDITION
#import "/scissors-paper-stone/book.typ" as sps
#import "/roll-a-passphrase/book.typ" as rap
#import "/second-hand-sale/book.typ" as shs
#import "/study-helper/book.typ" as sh
#import "/a-draw-anyone-can-check/book.typ" as dc
#import "/harvest-now-decrypt-later/book.typ" as hn

// The missions that have books, in the order of their stages. A new mission joins this list and nothing else here.
#let BOOKS = (sps, rap, shs, sh, dc, hn)
#let FILES = json(bytes(sys.inputs.at("files", default: "{}")))   // {file name: its number of pages}
#let COUNT = ("no", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven", "Twelve")

#for (a, b) in BOOKS.zip(BOOKS.slice(1)) {
  if a.m.stage >= b.m.stage { panic("the entry page lists the missions by stage, and " + b.m.title + " is out of order") }
}

// ---------- what the page takes from a mission ----------
// A row of the table "What this mission is for" on the mentor's page of the site, by its first cell.
#let fact(m, name) = {
  let t = nth(inside(mentor-card(m, "What this mission is for")), "table", 1)
  let r = t.rows.find(r => plain(r.first().x) == name)
  if r == none { panic(m.name + ": the mentor's table has no row named " + name) }
  plain(r.at(1).x)
}
// "usually at about age 7", from the row that starts "Stage 1, usually at about age 7."
#let age-of(m) = {
  let first = fact(m, "Learners").split(". ").first().trim(".", at: end)
  let lead = "Stage " + str(m.stage) + ", "
  if not first.starts-with(lead) { panic(m.name + ": the row Learners no longer starts with \"" + lead + "\"") }
  first.slice(lead.len())
}
// The hours of the full plan, as the mission's page gives them at its top, and of the shorter plan, from the sentence
// under the plan that starts "With about 4 hours,".
#let hours-of(m) = {
  let full = m.meta.first().s
  if not full.starts-with("About ") or not full.ends-with(" hours") { panic(m.name + ": the first fact at the top of the page is no longer its hours") }
  let short = plan-of(m).short
  let found = if short == none { none } else { short.match(regex("^With about (\\d+) hours, ")) }
  if found == none { panic(m.name + ": the plan no longer has a sentence that starts \"With about N hours,\"") }
  (full: full, short: found.captures.first())
}
#let areas-of(m) = m.meta.filter(x => "area" in x).map(x => x.s)
#let volume-of(m) = "stages-" + str(2 * m.circle - 1) + "-" + str(2 * m.circle)

// ---------- the files of a mission ----------
// A span must hold every page mark of its mission in that book, so that a page added at the end is not left out.
#let checked(m, s) = {
  let marks = REFS.at(s.book, default: (:))
  if marks.len() == 0 { return s }
  let lead = s.first.split("-").first()
  let (a, b) = (marks.at(s.first, default: none), marks.at(s.last, default: none))
  if a == none or b == none { panic(m.name + ": the book " + s.book + " has no page mark " + s.first + " or " + s.last) }
  for (key, p) in marks {
    if key.split("-").first() == lead and (p < a or p > b) {
      panic(m.name + ": the page mark " + key + " of the book " + s.book + " is on page " + str(p) + ", outside pages " + str(a) + " to " + str(b) + ". Change SPANS in its book.typ.")
    }
  }
  s
}
// One row: the book's name, its file, and what the last column says. A learner's book comes before a mentor's.
#let file-rows(b) = {
  let m = b.m
  let vol = volume-of(m)
  let rows = ()
  for s in b.SPANS.map(s => checked(m, s)) {
    if "area" in s {
      rows.push((name: [#s.area textbook, Part #s.part], file: "huat-" + s.book + "-textbook.pdf", pages: pages-of(s.book, s.first, last: s.last), part: true))
    } else {
      rows.push((name: KINDS.at(s.book).name, file: "huat-" + vol + "-" + s.book + ".pdf", pages: none, part: false))
    }
  }
  for kind in ("guide", "solutions") {
    rows.push((name: KINDS.at(kind).name, file: "huat-" + vol + "-" + kind + ".pdf", pages: none, part: false))
  }
  rows.push((name: [Trial pack], file: "huat-trial-" + m.name + ".pdf", pages: none, part: false))
  rows
}

// ---------- the page ----------
#let N = BOOKS.len()
#set document(title: "HUAT, start here: " + lower(COUNT.at(N)) + " missions and their files", author: "computing.sg")
// numbering writes the page label that a PDF viewer shows. The page is alone, so it prints no number.
#set page(paper: "a4", flipped: true, margin: (x: 11mm, top: 10mm, bottom: 14mm), numbering: "1", header: none, footer-descent: 5mm,
  footer: text(size: 7.4pt, fill: ink, weight: 600)[HUAT #sym.dot.c Start here #sym.dot.c #link(LOOK.site)[#LOOK.site.replace("https://", "")] #sym.dot.c #EDITION #h(1fr) © 2026 ComputingSG #sym.dot.c #link("https://creativecommons.org/licenses/by-nc-sa/4.0/")[CC BY-NC-SA 4.0]])
// The words are small, so each letter gets a hair of weight, and the names of the books are semibold. Without them a
// copy of a copy thins the words (books/tools/copytest.py, which imitates a copier).
#set text(font: body-font, size: 8.5pt, fill: ink, lang: "en", region: "gb", hyphenate: false, number-type: "lining", stroke: 0.2pt + ink)
#set par(leading: 0.52em, spacing: 0.62em, justify: false)
#set list(marker: text(fill: edge, sym.bullet), indent: 0em, body-indent: 0.45em, spacing: 0.42em)
#show link: it => it
#show raw: set text(font: code-font, size: 1.02em, weight: 600, features: ())
#show: firm-marks
#show: show-described

#grid(columns: (auto, 1fr), column-gutter: 9mm, align: (left + bottom, left + bottom),
  { block(below: 0.4em, text(size: 0.8em, weight: 700, tracking: 0.06em, upper[Start here]))
    titled(1, [#COUNT.at(N) missions and their files], h-display(2.05em)[#COUNT.at(N) missions and their files]) },
  [A row is one mission. Each has a page on the site, which opens from its name here, and books to print. The hours are a guide: each Teaching guide has the full plan, and says what a shorter plan keeps. A number of pages is for the whole file. Where a file holds more than this mission, the row names the pages that go with it.])
#v(1.4mm)
#block(width: 100%, inset: (x: 3mm, y: 1.8mm), radius: 1.6mm, stroke: 0.8pt + edge)[
  #text(weight: 700)[Who holds each book.]
  The learner reads the #text(weight: 700)[Textbook] and writes in the #text(weight: 700)[Activities book], so each learner needs an Activities book of their own.
  From Stage 7 a textbook follows one area, and the learner reads its pages after trying.
  The #text(weight: 700)[Teaching guide] and the #text(weight: 700)[Solutions book] are for the mentor: a teacher, a parent or a volunteer in a community group.
  A #text(weight: 700)[trial pack] holds the sheets that a mentor fills in while trying a mission.
  // Chromium's own viewer shows the number of the sheet and not the page label (seen on 31 December 2026).
  #text(weight: 700)[Page numbers] are the ones printed on the pages. Some viewers also count a book’s cover and the page inside it, and show a number that is 2 higher.
  Use files of the same #text(weight: 700)[edition] together: the foot of every page names it.
]
#v(1.2mm)

#let head(body) = table.cell(fill: edge, inset: (x: 2.2mm, y: 1.5mm), text(fill: white, stroke: none, weight: 700, size: 0.94em, body))
#let mission-cell(b) = {
  let m = b.m
  let hours = hours-of(m)
  set par(leading: 0.48em, spacing: 0.5em)
  block(below: 0.42em)[#text(weight: 700, tracking: 0.05em, size: 0.9em, upper[Stage #m.stage]) #h(0.35em) #text(size: 0.9em, age-of(m))]
  block(below: 0.5em, titled(2, [Stage #m.stage: #m.title], h-display(1.34em, link(m.address, m.title))))
  [#hours.full, or about #hours.short hours on the shorter plan.]
  parbreak()
  text(size: 0.92em, areas-of(m).join(", ", last: " and "))
}
#let need-cell(b) = list(..b.NEEDS.filter(n => not n.book).map(n => n.x))

#table(
  columns: (58mm, 1fr, 45mm, 65mm, 24mm),
  inset: (x: 2.2mm, y: 0.9mm), align: left + top,
  stroke: (x, y) => (bottom: 0.5pt + rule-colour),
  table.header(head[Mission], head[What to gather], head[Book], head[File], head[Pages]),
  ..BOOKS.map(b => {
    let rows = file-rows(b)
    let c = circle-of(b.m.circle)
    let top = (top: 1.3pt + edge)
    (
      table.cell(rowspan: rows.len(), fill: tint(c.colour, 34), stroke: top, mission-cell(b)),
      table.cell(rowspan: rows.len(), stroke: top, need-cell(b)),
      ..rows.enumerate().map(((i, r)) => {
        let s = if i == 0 { top } else { (:) }
        let n = FILES.at(r.file, default: none)
        (
          table.cell(stroke: s, text(weight: 600, r.name)),
          // a file name is set smaller than the words beside it, so it is moved down onto their line
          table.cell(stroke: s, if n == none [on request] else { move(dy: 0.3mm, raw(r.file)) }),
          table.cell(stroke: s, if r.pages != none { r.pages } else if n != none [#n pages]),
        )
      }).flatten(),
    )
  }).flatten(),
)
