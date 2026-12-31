// What every book shares: its paper, its type, its running heads and its cover.
// A book file calls book(kind, circle), and every page after that follows the colour code in look.typ.
#import "look.typ": *

// ---------- page numbers that one book gives another ----------
// books/tools/build.py builds each book twice. The first run finds the page of every ref-mark, the second prints them.
#let REFS = json(bytes(sys.inputs.at("refs", default: "{}")))
#let ref-mark(key) = context [#metadata((key: key, page: counter(page).get().first(), at: here().page())) <ref>]
// A mission's twist is a secret on the learner's pages. These words must not be on any page from the one marked `first`
// to the one marked `last`. books/tools/check.py reads the built book and stops the build if one is there.
#let secret-mark(mission, words, first, last) = [#metadata((mission: mission, words: words, first: first, last: last)) <secret>]
// A page that must be a left-hand page, because it faces the page after it. The build stops if it is not.
#let left-mark(what) = context [#metadata((what: what, page: counter(page).get().first(), at: here().page())) <left>]
// A page that must be a right-hand page, because the page after it gives its answer. The build stops if it is not.
#let right-mark(what) = context [#metadata((what: what, page: counter(page).get().first(), at: here().page())) <right>]
#let page-of(kind, key) = { let p = REFS.at(kind, default: (:)).at(key, default: none); if p == none [page ?] else [page #p] }

// ---------- what the page knows about where it is ----------
#let circle-no = state("huat-circle", 1)
#let book-kind = state("huat-kind", "textbook")
#let learner-kind(kind) = kind in ("textbook", "activities")
// The body size grows smaller as the stage grows: about 50 words on a textbook page in Stages 1 and 2, about 300 from Stage 9.
// Code and fingerprints. Typst sets raw text at 0.8 of the words around it, and this is a share of that: 0.9 in all.
#let CODE-SIZE = 1.13em
#let SIZES = (
  textbook: (19.5pt, 15pt, 13pt, 12pt, 11pt, 11pt),
  activities: (17pt, 14pt, 12.5pt, 11.5pt, 11pt, 11pt),
  guide: (10.5pt,) * 6,
  solutions: (10.5pt,) * 6,
)
// ---------- titles for the screen ----------
// A title that a PDF viewer lists as a bookmark, and that a screen reader announces as a heading of this level.
// It draws `body` and nothing else: the five styles that Typst gives a heading are set back to those of the words around it.
// `name` is the bookmark's words, with no mark inside them.
#let titled(level, name, body, bookmarked: true) = context {
  let (size, weight) = (text.size, text.weight)
  let (above, below, sticky) = (block.above, block.below, block.sticky)
  show heading: it => { set text(size: size, weight: weight); set block(above: above, below: below, sticky: sticky); body }
  heading(level: level, bookmarked: bookmarked, name)
}
// A bookmark alone, for a step whose name stands only in the running head. It draws nothing, and it is marked as
// decoration, so a screen reader meets no empty heading.
// Typst nests bookmarks by the level of a heading, and a heading without a bookmark holds the next bookmark at its own
// depth. So every title that is drawn has its own bookmark, and only a title with no words on the page uses this.
#let bookmark(level, name) = pdf.artifact({ show heading: none; heading(level: level, name) })

// A mission starts with chapter-mark, and each of its six steps with step-mark. The running head reads them.
#let chapter-mark(title) = [#metadata((title: title)) <chapter>]
// In a learner's book every page of a step carries the step's mark, and the first of them gets the step's bookmark.
// The bookmark is at level 1, beside the mission's, and the titles of the step's pages sit under it at level 2. A step
// has no heading on a learner's page, so the headings that a screen reader hears go from 1 to 2 and skip none.
// A mentor's book prints a heading for each step, and that heading is the bookmark.
// Where a mission opens on the first page of its first step, the step's mark comes before the mission's title. The
// title carries title-mark, and gives the step's bookmark after its own, so that the list reads in the order of the book.
#let step-bookmark(v) = bookmark(1, if v.n == none { v.name } else { "Step " + str(v.n) + ": " + v.name })
#let title-mark = [#metadata(none) <mission-title>]
#let step-after-title = context {
  let marks = query(selector(<step>).before(here())).filter(s => s.location().page() == here().page())
  if learner-kind(book-kind.get()) and marks.len() > 0 { step-bookmark(marks.last().value) }
}
#let step-mark(key, n, name) = {
  context {
    let v = (key: key, n: n, name: name)
    let before = query(selector(<step>).before(here()))
    let same = before.len() > 0 and before.last().value == v
    let title-below = query(selector(<mission-title>).after(here())).any(t => t.location().page() == here().page())
    if learner-kind(book-kind.get()) and not same and not title-below { step-bookmark(v) }
  }
  [#metadata((key: key, n: n, name: name)) <step>]
}
// A learner's page begins with its own mark, so its head shows the first mark on the page. A mentor's pages run on,
// so their head shows the mark in force at the top of the page.
#let latest(label, top: false) = {
  let p = here().page()
  let all = query(label)
  let on = all.filter(m => m.location().page() == p)
  let before = all.filter(m => m.location().page() < p)
  // a mark near the top of this page is in force for the whole page
  if top and on.len() > 0 and on.first().location().position().y < 45mm { return on.first().value }
  if top and before.len() > 0 { before.last().value } else if on.len() > 0 { on.first().value } else if before.len() > 0 { before.last().value } else { none }
}
#let book-line(kind, c) = [HUAT #sym.dot.c #c.stages #sym.dot.c #c.name #sym.dot.c #KINDS.at(kind).name]
// The line at the foot of a page: the book, then the edition. It is dark and semibold, as on a sheet of a trial pack,
// so that a photocopy of one page still says which book and which edition it came from.
#let foot-line(name) = text(size: 8pt, fill: ink, weight: 600, [#name #sym.dot.c #EDITION])
// The edition on the page behind the cover: which one this is, where a page says it, and why the books must match.
#let edition-note = [#EDITION. The foot of every page names the edition. Use books of the same edition together, because a book gives page numbers of the others.]

#let running-head(kind, c) = context {
  let chapter = latest(<chapter>)
  let step = latest(<step>, top: not learner-kind(kind))
  if chapter == none { return }
  // The page where a mission starts shows its title large, so the head stays empty there.
  if query(<chapter>).any(m => m.location().page() == here().page()) { return }
  let odd = calc.odd(here().page())
  let name = text(size: 9pt, fill: muted, weight: 600, chapter.title)
  let where = if step == none { none } else {
    box(inset: (x: 2.6mm, y: 1.3mm), radius: 4mm, fill: if learner-kind(kind) { c.colour } else { mentor-grey }, stroke: 0.9pt + edge,
      text(size: 9pt, weight: 700, fill: edge, font: display, [#if step.key != none [#step-icon(step.key, size: 1em, colour: edge) #h(0.2em)] #if step.n != none [Step #step.n #h(0.35em)] #step.name]))
  }
  grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
    ..if odd { (name, where) } else { (where, align(right, name)) })
}

#let running-foot(kind, c) = context {
  let p = counter(page).get().first()
  let odd = calc.odd(here().page())
  let no = if learner-kind(kind) {
    box(width: 9.5mm, height: 9.5mm, radius: 50%, fill: c.colour, stroke: 0.9pt + edge, align(center + horizon, text(size: 10.5pt, weight: 700, font: display, fill: edge, str(p))))
  } else {
    box(inset: (x: 2.4mm, y: 1.4mm), fill: mentor-grey, stroke: (paint: muted, thickness: 2.2pt), radius: 1mm,
      box(inset: 0pt, text(size: 10pt, weight: 700, font: display, fill: edge, str(p))))
  }
  let line = foot-line(book-line(kind, c))
  grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
    ..if odd { (line, no) } else { (no, align(right, line)) })
}

// ---------- a book ----------
#let book(kind: "textbook", circle: 1, title: none, body) = {
  let c = circle-of(circle)
  let learner = learner-kind(kind)
  let size = SIZES.at(kind).at(circle - 1)
  set document(title: if title == none { "HUAT, " + c.stages + ", " + c.name + ", " + KINDS.at(kind).name } else { title }, author: "computing.sg")
  // numbering writes the page labels that a PDF viewer shows. The foot draws the number itself.
  set page(paper: "a4", margin: (inside: 20mm, outside: 18mm, top: 25mm, bottom: 24mm), numbering: "1",
    header: running-head(kind, c), header-ascent: 7mm, footer: running-foot(kind, c), footer-descent: 8mm)
  // Stages 1 to 4 read letters shaped as a child writes them: a, g and l in their simple forms.
  set text(font: body-font, size: size, fill: ink, lang: "en", region: "gb", hyphenate: false, number-type: "lining",
    features: if learner and circle <= 2 { ("ss02",) } else { () })
  set par(leading: if learner { 0.72em } else { 0.62em }, spacing: if learner { 1.05em } else { 0.95em }, justify: false)
  set list(marker: text(fill: edge, sym.bullet), indent: 0.2em, body-indent: 0.55em)
  set enum(indent: 0.2em, body-indent: 0.55em)
  show link: it => it
  // Program text is semibold: in the regular weight, a copy of a copy loses = and the hyphen from a listing.
  show raw: set text(font: code-font, size: CODE-SIZE, weight: 600, features: ())
  show: firm-marks
  show: show-described
  circle-no.update(circle)
  book-kind.update(kind)
  body
}

// A page with no running head or page number, such as a cover. A PDF viewer labels the two of them i and ii.
#let bare(fill: none, margin: 0mm, body) = page(header: none, footer: none, numbering: "i", margin: margin, fill: fill, body)

// ---------- an area textbook, for Stages 7 to 12 ----------
// From Stage 7 a textbook follows one area through three parts, one for each circle: Part 1 is Stages 7 and 8.
// Its cover takes the area's colour. Inside, each part takes its circle's colour: on the page number, on the blocks,
// and on a tab at the outer edge of the page, which sits lower for each later part. A chapter is the pages for one mission.
#let area-of(name) = { let a = LOOK.areas.at(name); (name: name, colour: rgb(a.colour), icon: a.icon) }
#let part-mark(n) = [#metadata((n: n)) <part>]
#let part-circle(n) = circle-of(n + 3)
#let area-line(a) = [HUAT #sym.dot.c #a.name #sym.dot.c Stages 7 to 12 #sym.dot.c #KINDS.textbook.name]
#let area-head(a) = context {
  let chapter = latest(<chapter>)
  let part = latest(<part>)
  if chapter == none or part == none { return }
  if query(<chapter>).any(m => m.location().page() == here().page()) { return }
  // The page that opens a part has its own band, and the chapter before it has ended.
  if query(<part>).any(m => m.location().page() == here().page()) { return }
  let c = part-circle(part.n)
  let odd = calc.odd(here().page())
  let name = text(size: 9pt, fill: muted, weight: 600, chapter.title)
  let where = box(inset: (x: 2.6mm, y: 1.3mm), radius: 4mm, fill: c.colour, stroke: 0.9pt + edge,
    text(size: 9pt, weight: 700, fill: edge, font: display, [Part #part.n #sym.dot.c #c.stages]))
  grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
    ..if odd { (name, where) } else { (where, align(right, name)) })
}
#let area-foot(a) = context {
  let part = latest(<part>)
  let p = counter(page).get().first()
  let odd = calc.odd(here().page())
  let no = box(width: 9.5mm, height: 9.5mm, radius: 50%, fill: if part == none { white } else { part-circle(part.n).colour }, stroke: 0.9pt + edge,
    align(center + horizon, text(size: 10.5pt, weight: 700, font: display, fill: edge, str(p))))
  let line = foot-line(area-line(a))
  grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
    ..if odd { (line, no) } else { (no, align(right, line)) })
}
#let area-tab = context {
  let part = latest(<part>)
  if part == none { return }
  let odd = calc.odd(here().page())
  place(if odd { top + right } else { top + left }, dy: 34mm + (part.n - 1) * 64mm,
    box(width: 6.5mm, height: 58mm, fill: part-circle(part.n).colour, stroke: 0.9pt + edge, radius: if odd { (left: 2mm) } else { (right: 2mm) },
      align(center + horizon, rotate(if odd { 90deg } else { -90deg }, reflow: true, text(size: 7.5pt, weight: 700, font: display, fill: edge, [Part #part.n])))))
}
#let area-book(area: "AI", body) = {
  let a = area-of(area)
  set document(title: "HUAT, " + a.name + ", Stages 7 to 12, " + KINDS.textbook.name, author: "computing.sg")
  set page(paper: "a4", margin: (inside: 20mm, outside: 18mm, top: 25mm, bottom: 24mm), numbering: "1",
    header: area-head(a), header-ascent: 7mm, footer: area-foot(a), footer-descent: 8mm, background: area-tab)
  set text(font: body-font, size: SIZES.textbook.at(3), fill: ink, lang: "en", region: "gb", hyphenate: false, number-type: "lining")
  set par(leading: 0.72em, spacing: 1.05em, justify: false)
  set list(marker: text(fill: edge, sym.bullet), indent: 0.2em, body-indent: 0.55em)
  set enum(indent: 0.2em, body-indent: 0.55em)
  show link: it => it
  // Program text is semibold: in the regular weight, a copy of a copy loses = and the hyphen from a listing.
  show raw: set text(font: code-font, size: CODE-SIZE, weight: 600, features: ())
  show: firm-marks
  show: show-described
  circle-no.update(4)
  book-kind.update("textbook")
  body
}
// One part of an area textbook: the pages for one circle of two stages. It starts on a new page, so that the page before
// keeps the colour and the running head of its own part.
#let part(n, body) = {
  pagebreak(weak: true)
  circle-no.update(n + 3)
  set text(size: SIZES.textbook.at(n + 2))
  part-mark(n)
  body
}

// ---------- headings ----------
#let h-display(size, body, fill: edge, weight: 700) = text(font: display, size: size, weight: weight, fill: fill, body)
// The title of a page, with an optional line above it. It is a heading of level 2 in a book by stages, under its step
// or its mission, and of level 3 in an area textbook, under its part and its chapter. `level: 1` is for a page before
// the missions. `name` is the bookmark's words, for a title that holds a mark.
#let page-title(body, above: none, level: auto, name: auto) = block(below: 0.9em, {
  if above != none { block(below: 0.45em, text(size: 0.62em, weight: 700, fill: quiet, tracking: 0.06em, upper(above))) }
  let words = if name == auto { body } else { name }
  let shown = par(leading: 0.5em, h-display(1.75em, body))
  if level != auto { titled(level, words, shown) } else { context titled(if query(<part>).len() > 0 { 3 } else { 2 }, words, shown) }
})
// A smaller title. Under a page title in a learner's book it is a heading of level 3 with no bookmark of its own.
#let sub-title(body, level: 2, bookmarked: true) = block(above: 1.2em, below: 0.6em, titled(level, body, h-display(1.18em, body), bookmarked: bookmarked))

// ---------- the cover ----------
// A cover says four things in words, in this order: the series, the stages, the circle and the kind of book.
// A learner's book is in full colour, and the one to write in has a dashed edge. A mentor's book is grey with a band
// of colour and a double edge. Mebi's tail agrees with the kind of book.
#let cover(kind, circle, note: none) = {
  let c = circle-of(circle)
  let k = KINDS.at(kind)
  let learner = learner-kind(kind)
  let tail = (textbook: "ask", activities: "again", solutions: "found", guide: "pass").at(kind)
  bare(fill: if learner { c.colour } else { mentor-grey }, {
    // the edge
    if kind == "activities" {
      place(dx: 9mm, dy: 9mm, rect(width: 192mm, height: 279mm, radius: 7mm, stroke: (paint: edge, thickness: 1.6pt, dash: (5pt, 4pt))))
    } else if not learner {
      place(rect(width: 210mm, height: 112mm, fill: c.colour))
      place(dy: 112mm, line(length: 210mm, stroke: 1.6pt + edge))
      place(dx: 8mm, dy: 8mm, rect(width: 194mm, height: 281mm, radius: 6mm, stroke: 1.6pt + edge))
      place(dx: 11mm, dy: 11mm, rect(width: 188mm, height: 275mm, radius: 4mm, stroke: 1pt + edge))
    }
    place(dx: 24mm, dy: 26mm, block(width: 162mm, {
      text(font: display, weight: 700, size: 15pt, tracking: 0.22em, fill: edge, "HUAT")
      // The gaps are lengths, and the size is set inside the block, so that every kind of book gets the same
      // cover whatever its own text size, and the gap between the two lines is measured in the title's own em.
      block(above: 14mm, below: 11mm, {
        set text(font: display, weight: 800, size: 62pt, fill: edge)
        set par(leading: 0.34em)
        [Stages\ #c.stages.replace("Stages ", "")]
      })
      text(font: body-font, weight: 600, size: 22pt, fill: edge, c.name)
    }))
    place(center, dy: 122mm, mebi(tail, circle: circle, size: 82mm))
    place(center, dy: 216mm, box(width: 150mm, inset: (x: 8mm, y: 5.5mm), radius: 6mm, fill: white, stroke: 1.6pt + edge,
      align(left, text(font: display, weight: 700, size: 26pt, fill: edge, [#icon(k.icon, size: 0.95em, colour: edge, weight: 2) #h(0.3em) #k.name]))))
    place(center, dy: 248mm, text(size: 12pt, weight: 700, tracking: 0.1em, fill: edge, upper(k.who)))
    if note != none { place(center, dy: 262mm, box(inset: (x: 4mm, y: 2mm), radius: 5mm, fill: edge, text(size: 11pt, weight: 600, fill: white, note))) }
  })
}

// The typefaces, named on the page behind the cover. A book that prints code or fingerprints names the third one.
#let SET-IN(code) = if code [Set in Bricolage Grotesque, Source Sans 3 and Source Code Pro, which are under the SIL Open Font License 1.1.] else [Set in Bricolage Grotesque and Source Sans 3, which are under the SIL Open Font License 1.1.]
// The page behind the cover: what the book is, who may copy it, and where the site is.
#let imprint(kind, circle, lines: (), code: false) = {
  let c = circle-of(circle)
  bare(fill: white, margin: (x: 24mm, top: 30mm, bottom: 24mm), {
    set text(size: 10.5pt, features: ())
    set par(leading: 0.62em, spacing: 0.9em)
    h-display(16pt, [HUAT, #c.stages, #c.name])
    linebreak()
    h-display(12pt, KINDS.at(kind).name, weight: 600)
    v(4mm)
    for l in lines { par(l) }
    v(1fr)
    par(edition-note)
    par[HUAT is the working title of this series. It takes its name from the missions site, #link("https://computing.sg/huat/")[computing.sg/huat].]
    par[© 2026 ComputingSG. Free to share and adapt for non-commercial use, with credit, under #link("https://creativecommons.org/licenses/by-nc-sa/4.0/")[CC BY-NC-SA 4.0]. Suggested credit: “HUAT by ComputingSG, https://computing.sg/huat/, CC BY-NC-SA 4.0”. For commercial use, ask first: hello\@computing.sg. The code that builds the books is under the MIT licence.]
    par(SET-IN(code))
  })
}


// ---------- the cover of an area textbook ----------
// It says the series, the area, the stages and the kind of book, in the area's colour. The three bands at its foot
// are the book's three parts, each in the colour of its circle.
#let area-cover(area, note: none) = {
  let a = area-of(area)
  bare(fill: a.colour, {
    place(dx: 24mm, dy: 26mm, block(width: 162mm, {
      text(font: display, weight: 700, size: 15pt, tracking: 0.22em, fill: white, "HUAT")
      block(above: 13mm, below: 10mm, box(width: 30mm, height: 30mm, radius: 50%, fill: white, align(center + horizon, icon(a.icon, size: 19mm, colour: a.colour, weight: 2))))
      block(below: 10mm, {
        set text(font: display, weight: 800, size: 62pt, fill: white)
        set par(leading: 0.34em)
        a.name
      })
      text(font: body-font, weight: 600, size: 22pt, fill: white, [Stages 7 to 12])
    }))
    place(center, dy: 168mm, box(width: 150mm, inset: (x: 8mm, y: 5.5mm), radius: 6mm, fill: white, stroke: 1.6pt + edge,
      align(left, text(font: display, weight: 700, size: 26pt, fill: edge, [#icon(KINDS.textbook.icon, size: 0.95em, colour: edge, weight: 2) #h(0.3em) #KINDS.textbook.name]))))
    place(center, dy: 200mm, text(size: 12pt, weight: 700, tracking: 0.1em, fill: white, upper(KINDS.textbook.who)))
    if note != none { place(center, dy: 213mm, box(inset: (x: 4mm, y: 2mm), radius: 5mm, fill: white, text(size: 11pt, weight: 600, fill: edge, note))) }
    place(dx: 18mm, dy: 240mm, block(width: 174mm, grid(columns: (1fr, 1fr, 1fr), column-gutter: 3mm, ..(1, 2, 3).map(n => {
      let c = part-circle(n)
      block(width: 100%, inset: (x: 4mm, y: 3.6mm), radius: 3mm, fill: c.colour, stroke: 1.4pt + edge, {
        set par(leading: 0.5em)
        text(font: display, weight: 700, size: 13pt, fill: edge)[Part #n]
        linebreak()
        text(size: 10.5pt, weight: 600, fill: edge, c.stages)
        linebreak()
        text(size: 9.5pt, fill: edge, c.name)
      })
    }))))
  })
}
#let area-imprint(area, lines: (), code: false) = {
  let a = area-of(area)
  bare(fill: white, margin: (x: 24mm, top: 30mm, bottom: 24mm), {
    set text(size: 10.5pt, features: ())
    set par(leading: 0.62em, spacing: 0.9em)
    h-display(16pt, [HUAT, #a.name, Stages 7 to 12])
    linebreak()
    h-display(12pt, KINDS.textbook.name, weight: 600)
    v(4mm)
    for l in lines { par(l) }
    v(1fr)
    par(edition-note)
    par[HUAT is the working title of this series. It takes its name from the missions site, #link("https://computing.sg/huat/")[computing.sg/huat].]
    par[© 2026 ComputingSG. Free to share and adapt for non-commercial use, with credit, under #link("https://creativecommons.org/licenses/by-nc-sa/4.0/")[CC BY-NC-SA 4.0]. Suggested credit: “HUAT by ComputingSG, https://computing.sg/huat/, CC BY-NC-SA 4.0”. For commercial use, ask first: hello\@computing.sg. The code that builds the books is under the MIT licence.]
    par(SET-IN(code))
  })
}
