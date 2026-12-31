// The blocks of a book page. Each kind of block has its own shape, so a page still reads when it is printed in black and white:
//   Think first             a dashed edge, with a pencil
//   Build and break         a plain edge with a bar of the circle's colour, with a hammer
//   It worked, or Done      filled green, with a tick
//   Not yet                 hollow, with a dashed orange edge and a retry arrow
//   Left out                hollow and grey, with a short line in a box
//   The twist               a folded corner
//   Explain and pass on     a speech bubble
//   What I keep             an offset shadow, with a bookmark
//   For the mentor          a double edge on grey
// The site uses the same shapes (shared/style.css).
#import "look.typ": *
#import "page.typ": circle-no, book-kind, learner-kind, h-display

#let R = 3.2mm                                   // the corner of a block
#let cc() = circle-of(circle-no.get()).colour    // the circle's colour; call it inside context

// The head of a block: an icon in a disc, and a name.
#let block-head(d, name, fill: none, note: none) = context {
  let f = if fill == none { cc() } else { fill }
  grid(columns: (auto, 1fr, auto), column-gutter: 0.5em, align: (left + horizon, left + horizon, right + horizon),
    box(width: 1.7em, height: 1.7em, radius: 50%, fill: f, stroke: 0.9pt + edge, align(center + horizon, icon(d, size: 1em, colour: edge))),
    h-display(1.08em, name),
    if note != none { text(size: 0.74em, fill: quiet, weight: 600, note) })
}
#let headed(d, name, body, fill: none, note: none) = { if name != none { block(below: 0.7em, block-head(d, name, fill: fill, note: note)) }; body }

// A plain card, as on the site: a thin line and round corners.
#let card(body, title: none, width: 100%, fill: white, inset: 4.2mm) = block(width: width, breakable: false, fill: fill, stroke: 0.9pt + hair, radius: R, inset: inset, {
  if title != none { block(below: 0.6em, h-display(1.05em, title)) }
  body
})

// Think first: a dashed edge, with a pencil.
#let think(body, title: "Think first", note: none) = block(width: 100%, breakable: false, fill: white, radius: R, inset: 4.6mm,
  stroke: (paint: edge, thickness: 1.5pt, dash: (5pt, 3.5pt)), headed(LOOK.steps.at("think-first"), title, body, note: note))

// Build and break: a plain edge with a bar of the circle's colour, with a hammer.
#let barred(body) = context block(width: 100%, breakable: false, fill: cc(), radius: R, clip: true, stroke: 1.2pt + edge, inset: (left: 2.8mm, rest: 0.6pt),
  block(width: 100%, fill: white, radius: (right: R - 0.6pt), inset: 4.6mm, body))
#let build(body, title: "Build and break", note: none, d: none) = barred(headed(if d == none { LOOK.steps.at("build-and-break") } else { d }, title, body, note: note))
// The same edge with no head, for a task that follows another on the page.
#let task(body) = barred(body)

// The twist: a folded corner.
#let twist(body, title: "The twist", note: none) = context layout(size => {
  let k = 11mm
  let colour = cc()
  let inner = block(width: size.width, inset: (left: 4.6mm, right: 4.6mm, top: 4.6mm, bottom: 4.6mm), headed(LOOK.steps.at("twist"), title, body, note: note))
  let h = measure(inner).height
  let w = size.width
  block(width: w, height: h, breakable: false, {
    place(curve(fill: white, stroke: 1.3pt + edge, curve.move((R, 0mm)), curve.line((w - k, 0mm)), curve.line((w, k)), curve.line((w, h - R)),
      curve.quad((w, h), (w - R, h)), curve.line((R, h)), curve.quad((0mm, h), (0mm, h - R)), curve.line((0mm, R)), curve.quad((0mm, 0mm), (R, 0mm)), curve.close()))
    place(dx: w - k, curve(fill: colour, stroke: 1.3pt + edge, curve.move((0mm, 0mm)), curve.line((0mm, k)), curve.line((k, k)), curve.close()))
    place(inner)
  })
})

// Explain and pass on: a speech bubble.
#let bubble(body, width: 100%, fill: white, tail: "left", stroke: 1.3pt + edge, inset: 4.6mm) = layout(size => {
  let w = if type(width) == ratio { size.width * width } else { width }
  let inner = block(width: w, inset: inset, body)
  let h = measure(inner).height
  let t = 4.2mm
  let x = if tail == "left" { 9mm } else { w - 9mm - 7mm }
  block(width: w, height: h + t, breakable: false, {
    place(curve(fill: fill, stroke: stroke,
      curve.move((R, 0mm)), curve.line((w - R, 0mm)), curve.quad((w, 0mm), (w, R)), curve.line((w, h - R)), curve.quad((w, h), (w - R, h)),
      curve.line((x + 7mm, h)), curve.line((x + (if tail == "left" { 1mm } else { 6mm }), h + t)), curve.line((x, h)),
      curve.line((R, h)), curve.quad((0mm, h), (0mm, h - R)), curve.line((0mm, R)), curve.quad((0mm, 0mm), (R, 0mm)), curve.close()))
    place(inner)
  })
})
#let explain(body, title: "Explain and pass on", note: none) = bubble(headed(LOOK.steps.at("explain"), title, body, note: note))

// What I keep: an offset shadow, with a bookmark.
#let keep(body, title: "What I keep", note: none) = context layout(size => {
  let d = 2.2mm
  let colour = cc()
  let inner = block(width: size.width - d, fill: white, stroke: 1.3pt + edge, radius: R, inset: 4.6mm, headed(LOOK.icons.keep, title, body, note: note))
  let m = measure(inner)
  block(width: size.width, height: m.height + d, breakable: false, {
    place(dx: d, dy: d, rect(width: m.width, height: m.height, radius: R, fill: colour, stroke: 1.3pt + edge))
    place(inner)
  })
})

// For the mentor: a double edge on grey.
#let mentor(body, title: "For the mentor", note: none) = block(width: 100%, breakable: false, fill: mentor-grey, radius: 1.6mm, inset: 1.1mm, stroke: 1pt + muted,
  block(width: 100%, radius: 1mm, stroke: 0.8pt + muted, inset: 4mm, headed(LOOK.icons.mentor, title, body, fill: white, note: note)))

// Done, Not yet and Left out. Green is filled, with a tick. Orange is hollow and dashed, with a retry arrow. Each says so in words.
#let done(body) = block(width: 100%, fill: ok-bg, radius: R, inset: (x: 3.6mm, y: 2.6mm), stroke: 1pt + ok-ink,
  grid(columns: (auto, 1fr), column-gutter: 0.6em, align: horizon, box(width: 1.5em, height: 1.5em, radius: 50%, fill: ok-ink, align(center + horizon, icon(LOOK.icons.tick, size: 0.95em, colour: white, weight: 2.8))), text(fill: ok-ink, weight: 600, body)))
#let not-yet(body) = block(width: 100%, radius: R, inset: (x: 3.6mm, y: 2.6mm), stroke: (paint: retry-ink, thickness: 1.2pt, dash: (4pt, 3pt)),
  grid(columns: (auto, 1fr), column-gutter: 0.6em, align: horizon, box(width: 1.5em, height: 1.5em, radius: 50%, fill: retry-bg, align(center + horizon, icon(LOOK.icons.retry, size: 0.95em, colour: retry-ink, weight: 2.6))), text(fill: retry-ink, weight: 600, body)))

// The lines, circles and outlines that a person writes on, ticks or rings are dark. A pale line is lost in a photocopy
// set to black and white, and these pages are made to be copied.
#let rule-colour = edge
// Left out: plain, in a grey frame, with the line that the learner draws in the box. The small box, its line and the
// words are dark, so that a copy in black and white keeps them. It is for work that the mentor did not set,
// so that a learner on a shorter plan can finish the list truthfully.
#let left-out(body) = block(width: 100%, radius: R, inset: (x: 3.6mm, y: 2.6mm), stroke: 1pt + muted,
  grid(columns: (auto, 1fr), column-gutter: 0.6em, align: horizon, box(width: 1.5em, height: 1.5em, radius: 0.22em, stroke: 1.1pt + rule-colour, fill: white, align(center + horizon, line(length: 0.8em, stroke: 1.5pt + rule-colour))), text(fill: quiet, weight: 600, body)))
// The three keys above a learner's list of evidence, the same in every Activities book.
#let kept-keys() = { set text(size: 0.88em)
  grid(columns: (0.8fr, 1.2fr, 1.2fr), column-gutter: 3mm, align: horizon,
    done[Done: tick the box.],
    not-yet[Not yet: go back, and try again a different way.],
    left-out[Left out by your mentor: draw a line in the box.]) }

// The head of an idea: its name on a dark pill, and the areas that it joins here.
#let idea-head(name, areas: ()) = grid(columns: (auto, 1fr), column-gutter: 0.6em, align: (left + horizon, right + horizon),
  box(inset: (x: 0.75em, y: 0.32em), radius: 1em, fill: edge, text(font: display, weight: 700, fill: white, size: 0.8em, [Idea: #name])),
  areas.map(a => chip(a, size: 0.6em)).join(h(0.4em)))
// A whole page for an idea: a tinted panel with the idea's head, so that it reads apart from the story pages around it.
#let idea-page(name, body, areas: ()) = context block(width: 100%, height: 100%, radius: R + 1.4mm, fill: tint(cc(), 22), stroke: 1.3pt + edge, inset: (x: 7mm, y: 6.5mm), {
  block(below: 1.1em, idea-head(name, areas: areas))
  body
})
// An idea: one of the nine ideas that do not expire, with the areas it joins here.
#let idea(name, body, areas: ()) = context block(width: 100%, breakable: false, radius: R, fill: tint(cc(), 26), stroke: 1.3pt + edge, inset: 4.6mm, {
  block(below: 0.7em, grid(columns: (auto, 1fr), column-gutter: 0.6em, align: (left + horizon, right + horizon),
    box(inset: (x: 0.7em, y: 0.3em), radius: 1em, fill: edge, text(font: display, weight: 700, fill: white, size: 0.86em, [Idea: #name])),
    areas.map(a => chip(a, size: 0.62em)).join(h(0.4em))))
  body
})

// A pointer to another book, or to the site.
#let go-to(body) = context block(width: 100%, inset: (x: 3.6mm, y: 2.4mm), radius: R, fill: tint(cc(), 30), stroke: 0.9pt + edge, text(weight: 600, body))

// A square code that opens the site, with what the site does there. The white edge around the code is part of it.
// On a screen the code is a link to the same address, and a screen reader reads the address in place of the code.
#let code-address(mission, view) = LOOK.site + mission + "/" + if view == "start" { "" } else { "#" + view }
#let site-code(mission, view, width) = { let a = code-address(mission, view); link(a, image("/books/gen/codes/" + mission + "--" + view + ".svg", width: width, alt: "A square code that opens " + a.replace("https://", ""))) }
#let on-site(mission, view, body, size: 22mm) = block(width: 100%, breakable: false, radius: R, stroke: 0.9pt + hair, inset: 3mm,
  grid(columns: (auto, 1fr), column-gutter: 4mm, align: horizon,
    box(fill: white, inset: 1.6mm, site-code(mission, view, size - 3.2mm)),
    body))

// ---------- places to write ----------
#let LINE = 12mm                                  // the height of one line of a young learner's writing
// One line to write on. With a label, the label sits before the line.
#let wline(label: none, width: 1fr, height: LINE) = box(width: 100%, grid(columns: if label == none { (width,) } else { (auto, width) }, column-gutter: 0.6em, align: bottom,
  ..(if label == none { () } else { (box(inset: (bottom: 1.6mm), label),) }),
  box(width: 100%, height: height, stroke: (bottom: 0.9pt + rule-colour))))
// Several lines to write on.
#let wlines(n, height: LINE) = block(width: 100%, stack(spacing: 0mm, ..range(n).map(_ => box(width: 100%, height: height, stroke: (bottom: 0.9pt + rule-colour)))))
// A box to write one number or draw one mark in.
#let wbox(size: 13mm, body: none, stroke: 1.1pt + edge) = box(width: size, height: size, radius: 1.6mm, stroke: stroke, fill: white, baseline: 30%, if body != none { align(center + horizon, body) })
// A space to draw in.
#let wspace(height, label: none) = block(width: 100%, height: height, radius: R, stroke: (paint: rule-colour, thickness: 1pt, dash: (2pt, 3pt)), inset: 3mm, if label != none { text(size: 0.74em, weight: 600, fill: quiet, label) })
// A row of numbered boxes, in fives, for a tally of throws or rolls.
// The numbers are small and dark. A pale number of this size is lost in a photocopy.
// join draws an arrow from the last box of a row to the first box of the next row, so that the two are read as neighbours.
#let slots(n, per: 10, size: 13.5mm, filled: (), numbers: true, join: false) = {
  let rows = calc.ceil(n / per)
  let gap-after(i) = if calc.rem(i, 5) == 4 and i < per - 1 { 3.2mm } else { 1.4mm }
  let row(r) = stack(dir: ltr, spacing: 0mm, ..range(per).filter(i => r * per + i < n).map(i => {
    let k = r * per + i
    box(width: size + gap-after(i), align(left, box(width: size, height: size, radius: 1.5mm, stroke: 1.1pt + edge, fill: white, {
      if numbers { place(top + left, dx: 0.9mm, dy: 0.7mm, text(size: 7.5pt, weight: 600, fill: ink, features: (), str(k + 1))) }
      if k < filled.len() { align(center + horizon, filled.at(k)) }
    })))
  }))
  if not join or rows < 2 { return block(width: 100%, stack(spacing: 2.2mm, ..range(rows).map(row))) }
  // With join, the rows stand further apart and a dashed line runs between them, from the end of one row to the start of the next.
  let pad = 5mm
  let gap = 5mm
  let right = pad + per * size + range(per - 1).map(gap-after).sum()   // the right edge of the last box of a full row
  let line-of = (paint: edge, thickness: 1.3pt, dash: (3pt, 2.4pt))
  block(width: right + pad, height: rows * size + (rows - 1) * gap, {
    for r in range(rows) { place(dx: pad, dy: r * (size + gap), row(r)) }
    for r in range(rows - 1) {
      let y0 = r * (size + gap) + size / 2
      let mid = r * (size + gap) + size + gap / 2
      let y1 = (r + 1) * (size + gap) + size / 2
      place(curve(stroke: line-of, curve.move((right + 0.8mm, y0)), curve.line((right + pad - 1.2mm, y0)), curve.line((right + pad - 1.2mm, mid)),
        curve.line((1.2mm, mid)), curve.line((1.2mm, y1)), curve.line((pad - 1mm, y1))))
      place(curve(stroke: (paint: edge, thickness: 1.3pt, cap: "round", join: "round"), curve.move((pad - 2.6mm, y1 - 1.5mm)), curve.line((pad - 0.9mm, y1)), curve.line((pad - 2.6mm, y1 + 1.5mm))))
    }
  })
}
// "Circle one": choices in a row, each in its own outline, so a child can ring one.
#let choices(options, gap: 3.4mm) = block(width: 100%, {
  set par(leading: 1.25em)
  options.map(o => box(inset: (x: 4mm, y: 2.4mm), radius: 6mm, stroke: 1pt + rule-colour, o)).join(h(gap))
})
// A box to tick, with its words.
#let tick-line(body) = block(width: 100%, grid(columns: (auto, 1fr), column-gutter: 0.6em, align: (left + top, left + horizon),
  box(width: 1.25em, height: 1.25em, radius: 0.22em, stroke: 1.1pt + edge, fill: white), block(inset: (top: 0.14em), body)))
// A question, in semibold, before the place to answer it.
#let ask(body) = block(below: 0.5em, text(weight: 600, body))

// ---------- laying out a page ----------
// The groups of a page, spread down it with even gaps. foot stays at the bottom.
#let spread(..groups, foot: none) = {
  let g = groups.pos()
  for (i, x) in g.enumerate() { x; if i < g.len() - 1 { v(4mm); v(1fr) } }
  if foot != none { v(4mm); v(1fr); foot } else { v(0.7fr) }
}
#let centre(body) = align(center, body)
