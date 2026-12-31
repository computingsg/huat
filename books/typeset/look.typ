// The colour code, for print. Colour answers three questions, and it is never the only cue:
//   Where am I?        One colour for each circle, with its name and the stages.
//   What is it about?  One colour for each area, with an icon and the area's name.
//   Did it work?       Green with a tick, or orange with a retry arrow, and the words.
// The colours and icons are the site's own list (shared/look.js and shared/style.css), which books/tools/build.py
// copies to books/gen/look.json. So a book and the site cannot drift apart.
#let LOOK = json("/books/gen/look.json")
#let edge = rgb(LOOK.edge)
#let ink = rgb(LOOK.css.ink)
#let muted = rgb(LOOK.css.muted)
// A hint, a label and the small words above a title are as dark as the rest of the page. A pale word is lost when
// a page is photocopied in black and white, and a small one is lost sooner. `muted` is left for what a page can
// lose: the running head, a frame, an icon.
#let quiet = ink

// The edition. It is at the foot of every page of every book and trial pack, on the page behind a book's cover and on
// the entry page. One code covers every file, because the files are used together: a book gives page numbers of the
// others, and a pack gives page numbers of its books. Change the number and the date whenever a page of any book or
// pack comes out different, and build every file again. A note about a page can then be matched to the copy that was
// used. Editions 1 to 7 were editions of the trial packs alone: until 31 December 2026 a book page named no edition.
#let EDITION = [Edition 8, 31 December 2026]

// A thin mark in small type is the first thing that a copy of a copy loses, and what is left reads as something else:
// 35 = 5 × 7 came out as 35 - 5 × 7, and computing.sg/huat/study-helper/ as computing.sg huat study helper. So the
// signs of a sum, a fraction, and a web address with its slashes and hyphens carry a hair of extra weight, in the
// colour of the words around them. The width of a letter does not change, so no line moves.
#let firm-marks(body) = {
  let firm(it) = context text(stroke: 0.22pt + text.fill, it)
  show regex("[=+−÷%]"): firm
  show regex("[a-z0-9\\-]+(\\.[a-z0-9\\-]+)+/[^\\s,;)”]*|\\d+/\\d+"): firm
  body
}
#let hair = rgb(LOOK.css.line)
#let soft = rgb(LOOK.css.soft)
#let ok-bg = rgb(LOOK.css.at("ok-bg"))
#let ok-ink = rgb(LOOK.css.at("ok-ink"))
#let retry-bg = rgb(LOOK.css.at("retry-bg"))
#let retry-ink = rgb(LOOK.css.at("retry-ink"))
#let mentor-grey = rgb(LOOK.css.mentor)
#let display = "Bricolage Grotesque"
#let body-font = "Source Sans 3"
#let code-font = "Source Code Pro"   // for code and fingerprints only

// A circle: its number from 1 to 6, its name, its stages and its colour. A tint is the colour mixed with white.
#let circle-of(n) = { let c = LOOK.circles.at(n - 1); (n: n, name: c.name, stages: c.stages, ages: c.ages, colour: rgb(c.colour)) }
#let tint(c, part) = color.mix((c, part), (white, 100 - part))

// ---------- words for a screen reader ----------
// Every picture in a PDF either has words that stand in for it, or is marked as decoration. books/tools/build.py stops
// at a picture that has neither.
// described gives words to a small drawing made of shapes, which a screen reader cannot see. A book's page shows only
// the drawing. Typst sets a figure on a line of its own, so inside a line of words the call stands in a box.
#let described(alt, body) = figure(alt: alt, kind: "drawing", supplement: none, numbering: none, outlined: false, body)
#let show-described(body) = { show figure.where(kind: "drawing"): it => it.body; body }

// A line icon on a grid of 24, drawn as the site draws it. It is for the eye only: the word beside it carries the meaning,
// and a screen reader passes it by. An icon that stands alone, such as a tick in a box, says what it is in `alt`.
#let icon(d, size: 1em, colour: ink, weight: 2.2, grid: 24, alt: none) = {
  let pic = image(
    bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(grid) + " " + str(grid) + "' fill='none' stroke='" + colour.to-hex() + "' stroke-width='" + str(weight) + "' stroke-linecap='round' stroke-linejoin='round'><path d='" + d + "'/></svg>"),
    format: "svg", width: size, height: size, alt: alt)
  box(baseline: 15%, if alt == none { pdf.artifact(pic) } else { pic })
}
#let step-icon(key, ..args) = icon(LOOK.steps.at(key), ..args)
#let named-icon(key, ..args) = icon(LOOK.icons.at(key), ..args)
// The four kinds of book: a book to read, a pencil to write with, a tick for the answers and a compass for the mentor.
#let KINDS = (
  textbook: (name: "Textbook", who: "For the learner, to read", icon: "M12 6.5C9.2 4.300 5.5 4.100 2.800 5v12.900c2.700-.9 6.400-.7 9.200 1.500 2.800-2.200 6.500-2.400 9.200-1.500V5c-2.700-.9-6.400-.7-9.200 1.500zM12 6.500v12.900"),
  activities: (name: "Activities book", who: "For the learner, to write in", icon: LOOK.steps.at("think-first")),
  solutions: (name: "Solutions book", who: "For the mentor, on request", icon: "M3 12a9 9 0 1 0 18 0a9 9 0 1 0-18 0zM7.500 12.400l3 3 6.200-6.300"),
  guide: (name: "Teaching guide", who: "For the mentor, to plan", icon: "M3 12a9 9 0 1 0 18 0a9 9 0 1 0-18 0zM15.400 8.600l-2 4.800-4.800 2 2-4.800z"),
)

// Mebi, the mascot, in a circle's colour. Its tail writes one of four marks: ask (a question mark), found (an exclamation mark),
// again (a loop with an arrow) and pass (an arrow that ends in a red seed). tools/mascot.py draws the pictures.
// What it shows is always said in words beside it. A screen reader hears that it is Mebi, and which mark its tail writes.
#let MEBI-TAILS = (ask: "a question mark", found: "an exclamation mark", again: "a loop with an arrow", pass: "an arrow that ends in a red seed")
#let mebi(mark, circle: 1, size: 30mm, disc: true) = {
  let pic = image("/shared/mascot/" + mark + "-" + str(circle) + ".svg", width: size * 0.86, alt: "Mebi. Its tail is " + MEBI-TAILS.at(mark) + ".")
  if disc { box(width: size, height: size, radius: 50%, fill: white, stroke: 1.6pt + edge, clip: false, align(center + horizon, move(dy: -0.01 * size, pic))) } else { box(pic) }
}

// An area's chip: its colour, its icon and its name.
#let chip(name, size: 9pt) = {
  let a = LOOK.areas.at(name, default: none)
  if a == none { box(inset: (x: 0.7em, y: 0.34em), radius: 1em, stroke: 0.8pt + hair, text(size: size, weight: 600, name)) }
  else { box(inset: (x: 0.7em, y: 0.34em), radius: 1em, fill: rgb(a.colour), text(size: size, weight: 600, fill: white, [#icon(a.icon, size: 1.05em, colour: white) #h(0.15em) #name])) }
}
