// The words and numbers that a book shares with a mission's page on the site.
// books/tools/outline.js reads each page as the site builds it and writes books/gen/<mission>.json. The functions here find
// a card, a sentence or a table in that file by its name, and stop the build when it is no longer there. So a sentence that
// the site and a book share is written once, in the mission's mission.js, and a book cannot keep an old copy of it.
#import "look.typ": *
#import "page.typ": h-display, book-kind, learner-kind
#import "blocks.typ": card, on-site, tick-line, R

#let STEP-KEYS = ("meet", "think-first", "three-ways", "build-and-break", "twist", "explain")

// ---------- finding ----------
#let kids(b) = if b.t == "parts" { b.parts.map(p => p.b).join() } else { b.at("b", default: ()) }
// Every block of a list of blocks, with the blocks inside it, in the order of the page.
#let all-blocks(blocks) = { let out = (); for b in blocks { out.push(b); out += all-blocks(kids(b)) }; out }
#let plain(x) = if type(x) == str { x } else { x.map(r => if "s" in r { r.s } else { r.img }).join("") }
#let words-of(b) = if "x" in b { plain(b.x) } else if "label" in b { plain(b.label) } else if "legend" in b { plain(b.legend) } else { "" }

// A mission, by the name of its folder. marks gives a drawing for each small picture in its sentences, by the picture's name.
#let mission(name, marks: (:), throws: none) = {
  let d = json("/books/gen/" + name + ".json")
  let start = all-blocks(d.views.start)
  let hero = start.find(b => b.t == "hero")
  let path = start.find(b => b.t == "path")
  let stage = int(hero.eyebrow.match(regex("\\d+")).text)
  (name: name, d: d, facts: d.facts, title: hero.title, lede: hero.lede, meta: hero.meta, circle: d.circle, stage: stage, address: d.address, marks: marks, throws: throws,
    steps: STEP-KEYS.enumerate().map(((i, k)) => (key: k, n: i + 1, name: path.items.at(i).name, line: path.items.at(i).line)))
}
#let step-of(m, key) = m.steps.find(s => s.key == key)

// The blocks of one view. With part, only that part of a long step.
#let view(m, key, part: none) = {
  let blocks = m.d.views.at(key)
  if part == none { return blocks }
  let p = all-blocks(blocks).filter(b => b.t == "parts").map(b => b.parts).join().find(p => p.name == part)
  if p == none { panic(m.name + ": the step " + key + " has no part named " + part) }
  p.b
}
// A card, by its title. The build stops if the site no longer has it.
#let site-card(m, key, title, part: none) = {
  let c = all-blocks(view(m, key, part: part)).find(b => b.t == "card" and b.title == title)
  if c == none { panic(m.name + ": no card named \"" + title + "\" in " + key + (if part != none { " / " + part } else { "" })) }
  c
}
// The blocks of a card, without its title.
#let inside(c) = c.b.filter(b => not (b.t == "h" and plain(b.x) == c.title))
// The n-th paragraph of a card or of a list of blocks, counted from 1, as runs.
#let nth(blocks, kind, n) = {
  let got = blocks.filter(b => b.t == kind)
  if got.len() < n { panic("asked for " + kind + " number " + str(n) + ", and there are " + str(got.len())) }
  got.at(n - 1)
}
// A paragraph that starts with the given words, anywhere in a view. The build stops if it is gone.
#let site-line(m, key, starts, part: none) = {
  let p = all-blocks(view(m, key, part: part)).find(b => b.t == "p" and plain(b.x).starts-with(starts))
  if p == none { panic(m.name + ": no line that starts \"" + starts + "\" in " + key) }
  p
}
// Any block of one kind whose words start with the given words: a field, a tick, a choice. The build stops if it is gone.
#let site-find(m, key, kind, starts, part: none) = {
  let b = all-blocks(view(m, key, part: part)).find(b => b.t == kind and words-of(b).starts-with(starts))
  if b == none { panic(m.name + ": no " + kind + " that starts \"" + starts + "\" in " + key) }
  b
}
// The words of a question without the number in front of it: "1. Do you ..." as "Do you ...".
#let unnumbered(s) = s.replace(regex("^\\d+\\. "), "")
// The words inside the first pair of quotation marks, and the last sentence of some words.
#let quoted(s) = { let got = s.match(regex("“([^”]*)”")); if got == none { panic("no quotation marks in: " + s) }; got.captures.first() }
#let last-sentence(s) = s.matches(regex("[^.?!]+[.?!]+")).last().text.trim()
// Some words without their first sentence.
#let but-first-sentence(s) = { let all = s.matches(regex("[^.?!]+[.?!]+")).map(x => x.text.trim()); all.slice(1).join(" ") }
// Some words without their last sentence.
#let but-last-sentence(s) = { let all = s.matches(regex("[^.?!]+[.?!]+")).map(x => x.text.trim()); all.slice(0, all.len() - 1).join(" ") }
// The first sentence of some words.
#let first-sentence(s) = { let got = s.match(regex("^.*?[.?!](\\s|$)")); if got == none { s } else { got.text.trim() } }

// ---------- showing ----------
// One line of the site's words, with its bold, its links and its small pictures.
#let say(m, x, links: true) = x.map(r => {
  if "img" in r { m.marks.at(r.img, default: r.img); if r.at("k", default: "").split(" ").contains("sp") { h(0.3em) } }
  else {
    let t = r.s
    let c = if r.at("c", default: 0) == 1 { raw(t) } else { [#t] }
    let c = if r.at("b", default: 0) == 1 { strong(c) } else { c }
    let c = if r.at("i", default: 0) == 1 { emph(c) } else { c }
    if "a" in r and links { link(r.a, underline(offset: 0.14em, stroke: 0.6pt + muted, c)) } else { c }
  }
}).join()
#let say-block(m, b) = say(m, if "x" in b { b.x } else if "label" in b { b.label } else { b.legend })

#let site-table(m, t, widths: auto, size: 1em) = {
  let n = calc.max(..t.rows.map(r => r.len()))
  let head-row = t.rows.first().all(c => c.at("h", default: 0) == 1)
  set text(size: size)
  table(columns: if widths == auto { (auto,) * (n - 1) + (1fr,) } else { widths }, stroke: none, inset: (x: 2.2mm, y: 1.7mm), align: left + top,
    fill: (x, y) => if head-row and y == 0 { soft } else { none },
    table.hline(stroke: 0.9pt + edge),
    ..t.rows.enumerate().map(((y, row)) => (
      ..row.map(c => table.cell(if c.at("h", default: 0) == 1 { text(weight: 600, say(m, c.x)) } else { say(m, c.x) })),
      table.hline(stroke: if y == 0 and head-row { 0.9pt + edge } else { 0.5pt + hair }),
    )).flatten(),
    table.hline(stroke: 0.9pt + edge))
}

// What a mentor's book shows for each kind of block on the site. A learner's book lays its pages out by hand instead.
//   a place to type the child's words   becomes a line that starts with a small pencil
//   a choice of answers                 becomes the question, and the answers in a row
//   a tool that only a screen can run   becomes a note with a square code, if the card says what the tool is for
#let skip-default = ()
// whole: a list of plain lines with no more items than this stays on one page. 0 leaves every list free to break.
#let show-blocks(m, blocks, key: none, skip: (), level: 0, whole: 0) = {
  let used = ()
  for b in blocks {
    let w = words-of(b)
    if skip.contains(w) { continue }
    if b.t == "p" {
      let k = b.at("k", default: "")
      if k == "hint" { block(text(fill: quiet, size: 0.95em, say(m, b.x))) }
      else if k == "out" { block(inset: (left: 3mm, y: 1.6mm, right: 3mm), stroke: (left: 2.4pt + edge), fill: soft, radius: (right: 2mm), say(m, b.x)) }
      // a book may mark a line that must stay on the page of the block after it, such as a question above its answers
      else if k == "with-next" { context block(sticky: true, above: par.spacing, below: par.spacing, say(m, b.x)) }
      else { par(say(m, b.x)) }
    } else if b.t == "h" { block(above: 1.1em, below: 0.55em, sticky: true, h-display(if b.n <= 2 { 1.25em } else { 1.08em }, say(m, b.x))) }
    else if b.t == "ul" or b.t == "ol" {
      let items = b.i.filter(i => not ("x" in i and skip.contains(plain(i.x)))).map(i => if "x" in i { say(m, i.x) } else { show-blocks(m, i.b, key: key, skip: skip, level: level + 1, whole: whole) })
      let it = if b.t == "ul" { list(..items) } else { enum(..items) }
      if whole > 0 and items.len() <= whole and b.i.all(i => "x" in i) { block(breakable: false, width: 100%, it) } else { it }
    }
    else if b.t == "table" { site-table(m, b) }
    else if b.t == "field" { block(grid(columns: (auto, 1fr), column-gutter: 0.5em, icon(LOOK.steps.at("think-first"), size: 0.95em, colour: muted), [#say(m, b.label)#if "hint" in b [ #text(fill: quiet, b.hint)]])) }
    else if b.t == "tick" { tick-line(say(m, b.x)) }
    else if b.t == "pick" { block[#say(m, b.label): #text(fill: quiet, b.options.join(" / "))] }
    else if b.t == "radios" { block[#say(m, b.legend) #linebreak() #text(fill: quiet, b.options.map(o => plain(o)).join(" / "))] }
    else if b.t == "throws" { if m.throws != none { block((m.throws)(b.m)) } else { block(b.m.join(", ")) } }
    else if b.t == "card" {
      let rest = inside(b)
      let tool = b.at("k", default: "") == "tool"
      if tool {
        // a tool of the site: say what it is for, and give the code that opens it
        let lines = rest.filter(x => x.t == "p")
        on-site(m.name, key, [#text(weight: 700, [On the site: #b.title]) #linebreak() #lines.map(x => say(m, x.x)).join(" ")])
      } else if b.at("k", default: "") == "do" {
        block(width: 100%, breakable: true, inset: (left: 3.4mm, y: 0.6mm), stroke: (left: 2.6pt + edge), {
          if b.title != "" { block(below: 0.5em, sticky: true, h-display(1.05em, b.title)) }
          show-blocks(m, rest, key: key, skip: skip, level: level + 1, whole: whole)
        })
      } else {
        if b.title != "" { block(above: 1em, below: 0.5em, sticky: true, h-display(1.05em, b.title)) }
        show-blocks(m, rest, key: key, skip: skip, level: level + 1, whole: whole)
      }
    }
    else if b.t == "box" { show-blocks(m, b.b, key: key, skip: skip, level: level + 1, whole: whole) }
    else if b.t == "details" { block(above: 1em, below: 0.5em, sticky: true, h-display(1.05em, say(m, b.summary))); show-blocks(m, b.b, key: key, skip: skip, level: level + 1, whole: whole) }
    else if b.t == "pre" { block(fill: soft, inset: 3mm, radius: 2mm, width: 100%, raw(b.s)) }
    // stephead, hero, path, marks, parts and tools are laid out by the book, not here
  }
}
// A skip must name words that are on the page. If the site changes them, the build stops, so the book is looked at again.
#let need(m, key, lines, part: none) = {
  let blocks = all-blocks(view(m, key, part: part))
  let have = blocks.map(words-of) + blocks.filter(b => b.t == "ul" or b.t == "ol").map(b => b.i.filter(i => "x" in i).map(i => plain(i.x))).flatten()
  for l in lines { if not have.contains(l) { panic(m.name + ": the book skips a line that the site no longer has in " + key + ": " + l) } }
}
