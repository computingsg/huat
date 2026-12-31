// The two leads, Wen and Adi, and the lines they say. They are neighbours of the same age, 7 in Stage 1 and 18 in Stage 12.
// Their pictures are cut from the character sheets for each circle. A page never tells them apart by colour alone:
// a name stands under each face, and Wen wears her hair up while Adi has one tuft.
// Where the pictures are not there, a plain disc with the lead's first letter stands in, so the books still build.
#import "look.typ": *
#import "page.typ": h-display, circle-no
#import "blocks.typ": R

// The build says which pictures are in books/pictures. Typst cannot look for a file itself.
#let PICTURES = json(bytes(sys.inputs.at("pictures", default: "[]")))
#let have(file) = file != none and PICTURES.contains(file)
#let LEADS = (wen: (name: "Wen", colour: rgb("#1f4fd6")), adi: (name: "Adi", colour: rgb("#128a54")))

// The leads grow, so each circle of two stages has its own pictures of them. Those of Stages 1 and 2 came first, and are
// in books/pictures/leads itself. Those of a later circle are in a folder named after its stages, such as leads/stages-3-4.
#let leads-dir(circle) = if circle == 1 { "leads/" } else { "leads/stages-" + str(2 * circle - 1) + "-" + str(2 * circle) + "/" }
// A face: happy, thinking, surprised or doubtful. Or the whole figure: standing. It is the lead at the age of the book's circle.
// FACES says each one in words, for a screen reader: "Wen, smiling".
#let FACES = (happy: "smiling", thinking: "thinking, with a hand at the chin", surprised: "surprised", doubtful: "frowning, not sure", standing: "standing")
#let lead(who, face: "happy", size: 22mm, name: true, circle: auto) = context {
  let l = LEADS.at(who)
  let file = leads-dir(if circle == auto { circle-no.get() } else { circle }) + who + "-" + face + ".png"
  let pic = if have(file) { image("/books/pictures/" + file, height: size, alt: l.name + ", " + FACES.at(face)) }
    else { box(width: size, height: size, radius: 50%, fill: tint(l.colour, 18), stroke: 1.4pt + l.colour, align(center + horizon, h-display(size * 0.5, l.name.first(), fill: l.colour))) }
  if name { box(stack(dir: ttb, spacing: 1.2mm, align(center, pic), align(center, text(size: 0.62em, weight: 700, fill: edge, l.name)))) } else { box(pic) }
}

// What someone says: a bubble with its tail toward the speaker. It is as wide as its words, up to the width given.
#let speech(body, from: "left", width: 100%, fill: white) = layout(size => {
  let t = 3.6mm
  let pad = (x: 4.4mm, y: 3.4mm)
  let most = if type(width) == ratio { size.width * width } else { width }
  let w = calc.min(most, measure(block(inset: pad, body)).width + t + 0.5pt)
  let inner = block(width: w - t, inset: pad, body)
  let h = calc.max(measure(inner).height, 11mm)
  let y = calc.min(h / 2, 9mm)
  let (x0, x1) = if from == "left" { (t, w) } else { (0mm, w - t) }
  block(width: w, height: h, breakable: false, {
    place(curve(fill: fill, stroke: 1.3pt + edge,
      curve.move((x0 + R, 0mm)), curve.line((x1 - R, 0mm)), curve.quad((x1, 0mm), (x1, R)),
      ..if from == "right" { (curve.line((x1, y - 2.4mm)), curve.line((x1 + t, y)), curve.line((x1, y + 2.4mm))) } else { () },
      curve.line((x1, h - R)), curve.quad((x1, h), (x1 - R, h)), curve.line((x0 + R, h)), curve.quad((x0, h), (x0, h - R)),
      ..if from == "left" { (curve.line((x0, y + 2.4mm)), curve.line((x0 - t, y)), curve.line((x0, y - 2.4mm))) } else { () },
      curve.line((x0, R)), curve.quad((x0, 0mm), (x0 + R, 0mm)), curve.close()))
    place(dx: if from == "left" { t } else { 0mm }, block(width: w - t, height: h, inset: pad, align(horizon, body)))
  })
})

// One line of a talk: the face on one side, and what is said on the other.
#let says(who, body, face: "happy", side: "left", size: 21mm) = block(width: 100%, breakable: false,
  grid(columns: if side == "left" { (auto, 1fr) } else { (1fr, auto) }, column-gutter: 1.6mm, align: horizon,
    ..if side == "left" { (lead(who, face: face, size: size), speech(body, from: "left")) } else { (align(right, speech(body, from: "right")), lead(who, face: face, size: size)) }))

// Someone in the story who is not a lead, such as a grandmother or a new neighbour: a plain figure with the name below it,
// and what they say. Their pictures, where there are any, are in the circle's folder as people-<key>.png.
#let PERSON = "M12 12a4 4 0 1 0 0-8a4 4 0 0 0 0 8zM4.500 20.500c.8-3.600 3.800-5.500 7.500-5.500s6.700 1.900 7.500 5.500"
// The words of a name, for a screen reader.
#let words-of(c) = if type(c) == str { c } else if c.has("text") { c.text } else if c.has("children") { c.children.map(words-of).join() } else if c.func() == [ ].func() { " " } else { "" }
#let person(name, key: none, size: 21mm, alt: auto) = context {
  let file = if key == none { none } else { leads-dir(circle-no.get()) + "people-" + key + ".png" }
  let pic = if have(file) { image("/books/pictures/" + file, height: size, alt: if alt == auto { words-of(name) } else { alt }) }
    else { box(width: size, height: size, radius: 50%, fill: soft, stroke: 1.4pt + muted, align(center + horizon, icon(PERSON, size: size * 0.56, colour: muted))) }
  box(stack(dir: ttb, spacing: 1.2mm, align(center, pic), align(center, text(size: 0.62em, weight: 700, fill: edge, name))))
}
#let other-says(name, body, key: none, side: "left", size: 21mm, alt: auto) = block(width: 100%, breakable: false,
  grid(columns: if side == "left" { (auto, 1fr) } else { (1fr, auto) }, column-gutter: 1.6mm, align: horizon,
    ..if side == "left" { (person(name, key: key, size: size, alt: alt), speech(body, from: "left")) } else { (align(right, speech(body, from: "right")), person(name, key: key, size: size, alt: alt)) }))

// Mebi asks. It never tells: its line is always a question, and the answer is the learner's to find.
#let mebi-asks(body, circle: auto, mark: "ask", size: 30mm) = context block(width: 100%, breakable: false,
  grid(columns: (auto, 1fr), column-gutter: 1.6mm, align: horizon, mebi(mark, circle: if circle == auto { circle-no.get() } else { circle }, size: size), speech(text(weight: 600, body), from: "left", fill: white)))

// A story picture. `shows` says in plain words what the picture shows: a screen reader reads it in place of the picture,
// and a frame with these words stands in where the picture file is missing. It is a string, written from the picture as drawn.
#let picture(file, height: 70mm, shows: none) = {
  assert(type(shows) == str, message: "a story picture says what it shows in a string: " + repr(file))
  if have(file) { block(width: 100%, height: height, radius: R, clip: true, stroke: 1.3pt + edge, image("/books/pictures/" + file, width: 100%, height: 100%, fit: "cover", alt: shows)) }
  else { block(width: 100%, height: height, radius: R, fill: soft, stroke: (paint: muted, thickness: 1pt, dash: (3pt, 3pt)), inset: 5mm, align(center + horizon, text(size: 0.7em, fill: muted, [Picture: #shows]))) }
}

// An arrow from one thing to the next.
#let arrow(length: 10mm, down: false) = if down {
  box(width: 5mm, height: length, { place(dx: 2.5mm, line(angle: 90deg, length: length - 1mm, stroke: 1.6pt + edge)); place(dx: 0.5mm, dy: length - 3.4mm, curve(stroke: 1.6pt + edge, curve.move((0mm, 0mm)), curve.line((2mm, 3mm)), curve.line((4mm, 0mm)))) })
} else {
  box(width: length, height: 5mm, { place(dy: 2.5mm, line(length: length - 1mm, stroke: 1.6pt + edge)); place(dx: length - 3.4mm, dy: 0.5mm, curve(stroke: 1.6pt + edge, curve.move((0mm, 0mm)), curve.line((3mm, 2mm)), curve.line((0mm, 4mm)))) })
}
// A white card with a small label above what it holds, for a diagram.
#let labelled(label, body, width: auto) = box(width: width, inset: 3.2mm, radius: R, fill: white, stroke: 1.1pt + edge,
  align(center, stack(spacing: 2.6mm, text(size: 0.66em, weight: 700, fill: quiet, label), body)))
