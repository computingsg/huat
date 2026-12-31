// The second-hand sale (Stage 5): the pages that only the books have.
// A sentence that the site and a book share is written once, in mission.js, and pulled here by name (site-card, site-line, site-find).
// A number is worked out once, by logic.js through book.facts.js, and read here as F. So nothing below states a price, a count or a code by hand.
// The story follows a team of three in Primary 5: Wen, Adi and Fenna, a classmate from the Netherlands who is here for a year.
// The books use a check code that a learner can work out by hand. The site's own code is longer, and the mentor's books say how the two differ.
// In the open sessions Fenna shows the class King's Day, when she sells her old toys from a blanket, and the class compares two markets.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/books/ideas/value.typ"
#import "/books/ideas/agreement.typ"
#import "/books/ideas/proof.typ"
#import "/books/ideas/evidence.typ"

#let m = mission("second-hand-sale")
#let F = m.facts
#let B = F.buyers
#let P = F.practice
#let D = F.day
#let A = F.after
#let step(key) = { let s = step-of(m, key); step-mark(key, s.n, s.name) }
#let radio-options(key, starts, part: none) = radio-options-of(m, key, starts, part: part)
#let g-step(key) = g-step-of(m, key)
#let mentor-band(body) = mentor-band-of(m, body)
// Some of the site's words, said as a book needs them. The build stops if the site no longer has the words.
#let reword(s, from, to) = { if not s.contains(from) { panic(m.name + ": the site no longer says \"" + from + "\"") }; s.replace(from, to) }
// One of the site's lines, by its first words, as words to print.
#let told(key, starts, part: none) = say(m, site-line(m, key, starts, part: part).x)
#let num(v, size: 1em) = text(size: size, weight: 700, features: (), str(v))
#let num-word(n) = ("no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten").at(n)
// The answers that the site offers for who a buyer is and what they would buy. The facts name each answer by its place in these lists.
#let pick-of(starts) = {
  let row = nth(inside(site-card(m, "meet", "Ten buyers")), "ol", 1).i.first().b
  let p = row.find(b => b.t == "pick" and plain(b.label).starts-with(starts))
  if p == none { panic(m.name + ": the site no longer asks \"" + starts + "\" about each buyer") }
  p.options
}
#let WHO = pick-of("Who")
#let WHAT = pick-of("Would buy")
// One of the things on the team's list, by its name.
#let thing(name) = { let t = F.things.list.find(t => t.what == name); if t == none { panic(m.name + ": no thing named " + name) }; t }
// The rule of the hand code, in the site's own words. The mentor notes give it under "With no devices".
#let HAND = {
  let s = plain(nth(inside(site-card(m, "mentor", "With no devices")), "p", 1).x)
  let all = s.matches(regex("[^.?!]+[.?!]+")).map(x => x.text.trim())
  let rule = all.filter(x => x.starts-with("Start with the code") or x.starts-with("For each sale, multiply"))
  if rule.len() != 2 { panic(m.name + ": the site no longer gives the rule of the hand code in two sentences") }
  if not s.contains(P.codes.slice(0, 3).map(str).join(", ", last: " and ")) { panic(m.name + ": the site's example of the hand code no longer gives the codes that the books show") }
  (start: rule.at(0), each: rule.at(1))
}

// ---------- tables on a learner's page ----------
// A head row in the circle's colour, and plain rows.
#let l-table(head, rows, widths, size: 0.92em, at: left + horizon, pad: 2.3mm) = context {
  let colour = cc()
  set text(size: size)
  set par(leading: 0.5em)
  table(columns: widths, stroke: none, inset: (x: 2.6mm, y: pad), align: at,
    fill: (x, y) => if y == 0 { tint(colour, 55) } else { white },
    table.hline(stroke: 1.1pt + edge), ..head.map(h => text(weight: 700, h)), table.hline(stroke: 1.1pt + edge),
    ..rows.map(r => (..r, table.hline(stroke: 0.6pt + hair))).flatten(), table.hline(stroke: 1.1pt + edge))
}
// Words in a tinted box: a question to ask, or a rule to keep.
#let boxed(body) = context block(width: 100%, radius: R, fill: tint(cc(), 30), stroke: 1.6pt + edge, inset: (x: 5mm, y: 4mm), { set par(leading: 0.6em); text(weight: 600, body) })
#let small-label(b) = text(size: 0.62em, weight: 600, fill: quiet, b)
#let row-label(b, width: 27mm) = box(width: width, align(right, par(leading: 0.4em, small-label(b))))

// ---------- buyers and prices ----------
// What the ten buyers said. A buyer who would buy nothing named no price.
#let buyers-table(size: 0.86em, pad: 1.9mm) = l-table(([], [Who], [Would buy], [The most they would pay]),
  B.list.map(b => (num(b.n), WHO.at(b.who), WHAT.at(b.what), if b.pay == "" { [] } else { num(b.pay) })), (auto, 1fr, 1fr, auto), size: size, pad: pad)
// Some prices in a row, lowest first. mid is the place of the one in the middle, counted from 1.
#let price-row(prices, mid: none, w: 17mm) = context box(stack(dir: ltr, spacing: 1.8mm, ..prices.enumerate().map(((i, p)) =>
  box(width: w, height: 11mm, radius: 1.5mm, fill: if i + 1 == mid { cc() } else { white }, stroke: (if i + 1 == mid { 2.2pt } else { 1.1pt }) + edge, align(center + horizon, num(p, size: 0.84em))))))
// The things for sale, in two halves side by side.
#let things-table(list, size: 0.84em, pad: 1.9mm) = {
  let half = calc.ceil(list.len() / 2)
  grid(columns: (1fr, 1fr), column-gutter: 4mm, ..(list.slice(0, half), list.slice(half)).map(part =>
    l-table(([], [Thing], [Seller], [Price]), part.map(t => (num(t.n), t.what, t.seller, num(t.price))), (auto, 1fr, auto, auto), size: size, pad: pad)))
}

// ---------- the record and its codes ----------
#let pay-name(l) = if "payName" in l { l.payName } else if l.pay == "cash" { "Cash" } else { "PayNow" }
// A code, in a small box. strong marks one that does not agree.
#let code-box(v, strong: false, w: 14mm, h: 9.6mm) = context box(width: w, height: h, radius: 1.5mm, fill: if strong { cc() } else { white }, stroke: (if strong { 2.2pt } else { 1.1pt }) + edge, align(center + horizon, num(v, size: 0.84em)))
// A sum with the three digits that are kept in bold: 1,009 keeps 009.
#let kept(total) = {
  let s = str(total)
  if s.len() <= 3 { text(weight: 700, features: (), s) } else { text(features: ())[#s.slice(0, s.len() - 3),#text(weight: 700, s.slice(s.len() - 3))] }
}
// How each code is made: the code before times 3, plus the cents, and the last three digits of the sum.
#let sums-table(lines, size: 0.86em, pad: 2.3mm) = l-table(([Line], [Thing and price], [Code before × 3], [Cents], [Sum], [Code]),
  lines.map(l => (num(l.n), [#l.item, #l.price], text(features: ())[#l.prev × 3 = #group(l.times)], text(features: ())[#if l.cents < 0 [#sym.minus #(-l.cents)] else [#sym.plus #l.cents]], kept(l.total), num(l.code))),
  (auto, 1.5fr, 1.35fr, auto, auto, auto), size: size, pad: pad)
// The record: one line for each sale. A line that was written late says so. back is a thing that came back, as its own line.
#let rec-table(lines, back: none, size: 0.86em, pad: 1.9mm) = l-table(([Receipt], [Thing], [Seller], [Price], [Paid by], [Code]),
  lines.map(l => (num(l.n), [#l.item#if l.at("late", default: 0) == 1 [ #text(size: 0.86em, fill: quiet)[(written late)]]], l.seller, num(l.price), pay-name(l), num(l.code)))
    + if back == none { () } else { ((num(back.n), [#back.item #text(size: 0.86em, fill: quiet)[(came back, line #back.of)]], back.seller, text(weight: 700, features: ())[#sym.minus #back.price], [Cash], num(back.code)),) },
  (auto, 1fr, auto, auto, auto, auto), size: size, pad: pad)
// The codes on the sellers' paper above the codes of the record as it is now. differ lists the lines that do not agree.
#let compare(paper, now, differ, names: ([The sellers' paper], [The record now])) = context grid(columns: (auto,) + (auto,) * paper.len(), column-gutter: 2mm, row-gutter: 2mm, align: (right + horizon,) + (center + horizon,) * paper.len(),
  [], ..range(paper.len()).map(i => small-label[Line #(i + 1)]),
  row-label(names.at(0)), ..paper.map(c => code-box(c)),
  row-label(names.at(1)), ..now.enumerate().map(((i, c)) => code-box(c, strong: differ.contains(i + 1))),
  [], ..range(paper.len()).map(i => if differ.contains(i + 1) { no } else { yes }))
// The codes run from one line to the next: each one is made from its own line and from the code before it.
#let chain(lines, start: none) = context {
  let cell(top, mid, code) = box(inset: (x: 3mm, y: 2.6mm), radius: R, fill: white, stroke: 1.1pt + edge, align(center, stack(spacing: 2mm, small-label(top), ..if mid == none { () } else { (text(size: 0.74em, mid),) },
    box(inset: (x: 2.6mm, y: 1.5mm), radius: 1.2mm, fill: cc(), stroke: 1pt + edge, num(code, size: 0.9em)))))
  let items = if start == none { () } else { (cell([Start], none, start),) }
  for l in lines { if items.len() > 0 { items.push(arrow(length: 8mm)) }; items.push(cell([Line #l.n], [#l.item \ #l.price], l.code)) }
  grid(columns: items.len(), column-gutter: 1.4mm, align: horizon, ..items)
}
// A receipt for one sale.
#let receipt(l, w: 58mm) = box(width: w, inset: (x: 4mm, y: 3.4mm), radius: 1.2mm, fill: white, stroke: (paint: edge, thickness: 1.1pt, dash: (4pt, 2.6pt)), {
  set text(size: 0.8em)
  set par(leading: 0.5em)
  grid(columns: (1fr, auto), row-gutter: 2.2mm, text(weight: 700)[Receipt #l.n], small-label[Seller #l.seller], l.item, num(l.price), [Paid by], pay-name(l), text(weight: 700)[Code], num(l.code))
})
// A question mark of the size of the tick and the cross: the team does not know.
#let unknown = box(width: 6.6mm, height: 6.6mm, align(center + horizon, text(size: 13pt, weight: 700, fill: quiet, features: ())[?]))
// A take-away sum in three boxes: what is there, what is taken away, and what is left. Each box has an amount and a few words.
#let take-away(parts) = context grid(columns: (1fr, auto, 1fr, auto, 1fr), column-gutter: 2.4mm, align: center + horizon,
  ..parts.enumerate().map(((i, (amount, what))) => (block(width: 100%, inset: (x: 2.4mm, y: 3mm), radius: R, fill: if i == 2 { tint(cc(), 30) } else { white }, stroke: 1.1pt + edge,
    align(center, stack(spacing: 2mm, num(amount, size: 1.15em), par(leading: 0.45em, text(size: 0.74em, weight: 600, what))))),)
    + if i < 2 { (text(size: 1.3em, weight: 700, features: (), if i == 0 { sym.minus } else { "=" }),) } else { () }).flatten())
// Who keeps a record, and what changed in it. For a diagram of one payment.
#let records(rows) = grid(columns: (1fr, 1fr), column-gutter: 3.4mm, row-gutter: 3.4mm, ..rows.map(((who, what)) => block(width: 100%, height: 25mm, inset: (x: 3.6mm, y: 3mm), radius: R, fill: white, stroke: 1.1pt + edge, {
  set par(leading: 0.5em)
  block(below: 0.55em, text(size: 0.64em, weight: 700, tracking: 0.04em, fill: quiet, upper[Kept by #who]))
  text(size: 0.86em, what)
})))

// ---------- the story ----------
// Pictures of the story. Each says what it shows, in a string written from the picture as drawn. A screen reader reads
// these words in place of the picture, and a frame with them stands in where a picture file is missing.
#let SCENES = (
  class: ("stage-5/shs-class.png", "A classroom. Mrs Nair, the teacher, stands beside a low shelf of worn books and holds one of them. Wen points at the shelf, Adi thinks with a hand at his chin, and Fenna smiles. Mebi sits on top of the shelf."),
  table: ("stage-5/shs-table.png", "A school canteen. A long table holds books, a puzzle, a board game, a toy car and a folded uniform, each with a price sticker. Wen writes in a record book, Adi hands a comic to a pupil, and Fenna holds up a soft toy. Adi’s mother sits at the end of the table with a cash box and a phone. Mebi looks out of a bag beside Wen."),
  kings: ("stage-5/shs-kings.png", "A park on King’s Day. Fenna, in an orange T-shirt, sits on a checked blanket with her old toys, books, roller skates and a box of marbles and toy cars. Other children sit on blankets behind her, and many people wear orange."),
)
#let scene(key, height: 66mm) = picture(SCENES.at(key).at(0), height: height, shows: SCENES.at(key).at(1))
// The people of the story who are not the two leads.
#let fenna(body, side: "left", size: 19mm) = other-says([Fenna], body, key: "fenna", side: side, size: size)
#let nair(body, side: "left", size: 19mm) = other-says([Mrs Nair], body, key: "mrs-nair", side: side, size: size)
// Mebi's questions, written once. The textbook asks them, and the solutions book says what to listen for.
#let ASK = (
  open: [Sellers will hand you their things. How can they be sure of you?],
  nothing: [#cap(num-word(B.no)) people said that they would buy nothing. What can the team learn from them?],
  record: [#plain(site-find(m, "think-first", "field", "After the sale, how could a seller").label)],
  worth: [Think of something that you have outgrown. Who might it be worth more to than to you?],
  way: [If you were a seller, which of the three ways would you trust most? Why?],
  written: [Why write an agreement down, if everyone remembers it?],
  offer: [A buyer offers less than the sticker says. What would you say, and why?],
  before: [Each code uses the code before it. What will happen to the codes if someone changes an old line?],
  paper: [Each seller has #P.n codes on paper. What can they check with them later?],
  total: [The total is the same as before. So who could notice, and how?],
  hold: [The keeper holds the record. What do the sellers hold?],
  both: [The codes miss one kind of change, and the total misses another. What do the two catch together?],
  change: [At the end, the box will hold the change and the money from sales. How can the team tell them apart?],
  check: [Which of these four records can the team check for itself?],
  match: [The cash is #D.count.extra more than the record says, and one thing is gone. What could have happened?],
  keep: [What would you keep, and what would you change?],
  predict: [What could the team do next time, to predict better?],
  aim: [What do you want to make better next, and for whom?],
  rules: [Bargaining, or one marked price for everyone: what makes each of them fair?],
  give: [When is it better to give a thing away than to sell it?],
)
// The three twists. On the learner's pages these words must not come before the page that tells the team's twist. The build checks.
#let SECRET = ("does not work", "bears the loss", "last half hour", "cut prices", "cut the price", "half price", "dollars short", "$2.00 below")
// What the team passes on in Step 6, written once. The solutions book shows it as an example.
#let SAID = (
  keep: [Read every code aloud, and let every seller write it down.],
  change: [Test every toy that needs batteries before the sale. And never sell while the keeper is away.],
)

// =====================================================================================================================
// The textbook: read together, about 150 words on a page.
// =====================================================================================================================
#let textbook() = {
  let FACE = 19mm
  let T = F.things
  let C = D.count
  let back = D.back
  let late = D.late
  let ways = ("One book, one keeper", "Every seller keeps a list", "One record that checks itself").map(t => site-card(m, "three-ways", t))
  let way-says(i) = say(m, nth(inside(ways.at(i)), "p", 1).x)
  let prices(t) = site-card(m, "build-and-break", t, part: "Prices")
  let cheat(t) = site-card(m, "build-and-break", t, part: "Cheat")
  let day(t) = site-card(m, "build-and-break", t, part: "Sale day")
  let bullets(c) = nth(inside(c), "ul", 1).i.map(i => say(m, i.x))
  // ---- 1: the mission opens ----
  chapter-mark(m.title)
  ref-mark("shs")
  secret-mark(m.title, SECRET, "shs", "shs-twist")
  spread(
    mission-title(m),
    scene("class", height: 70mm),
    par[Wen and Adi are in Primary 5 now. Their class library is one shelf at the back of the room, and many of its books are worn out.],
    par[Mrs Nair, their teacher, has a plan. Families keep books, toys and uniforms that their children have outgrown. Other families could use them. Each team will run one table at a small sale, and the class will share what it makes with the class library.],
    fenna(size: FACE)[At home in the Netherlands, I sold my old toys every year. May I be on your team?],
    says("wen", side: "right", size: FACE)[Yes! Then you can show us how.],
    mebi-asks(ASK.open))
  pagebreak()

  // ---- 2: meet your buyers ----
  ref-mark("shs-meet")
  step("meet")
  page-title[#all-blocks(view(m, "meet")).find(b => b.t == "stephead").title]
  let who = nth(inside(site-card(m, "meet", "Who to ask")), "ul", 1).i.map(i => plain(i.x))
  // Not wanting to answer is one thing, and an answer of "Nothing" is another. The site keeps them apart, and so do these pages.
  if who.len() != 4 or not who.at(2).starts-with("A person may not want to answer") or not who.at(3).contains("“Nothing”") { panic(m.name + ": the site's list of who to ask has changed. Read the pages about the ten buyers again.") }
  // Each person who answers is offered a card with a row number, so that the team can know them again without a name.
  let card-line = site-line(m, "meet", "Then offer each one a card with their row number")
  let q = plain(nth(inside(site-card(m, "meet", "Ten buyers")), "p", 1).x)
  if not q.starts-with("Ask each one: ") { panic(m.name + ": the site no longer starts the question for buyers with Ask each one") }
  let oks = all-blocks(inside(site-card(m, "meet", "Ask first"))).filter(b => b.t == "tick").map(b => plain(b.x))
  if oks.len() != 3 { panic(m.name + ": Ask first no longer has three things to tick") }
  spread(
    par(told("meet", "Do not collect anything yet")),
    says("adi", face: "thinking", size: FACE)[Why ask first? We could just bring lots of things.],
    fenna(side: "right", size: FACE)[One year I took my roller skates. Nobody wanted them, and I carried them home again.],
    par[So the team asks ten people who might come: classmates, older pupils, parents and teachers. Each one hears the same question.],
    boxed[#cap(q.replace("Ask each one: ", ""))],
    par[Adi gives each person who answers a card with the number of their row, and no name. “Bring it to the sale, if you come,” he says.],
    par[One rule: #lower(who.at(1).first())#who.at(1).slice(1)],
    card(title: [#site-card(m, "meet", "Ask first").title], {
      par[Three things need a yes before the team collects anything.]
      set list(spacing: 0.8em)
      list(
        [#oks.at(0).replace(": a teacher, a parent or a group leader.", ".") Adi's mother will do it.],
        [#oks.at(1) It is the canteen, on a Friday after school, and Mrs Nair has asked the principal.],
        [#oks.at(2)])
    }),
    foot: your-turn("shs-meet"))
  pagebreak()

  // ---- 3: ten answers ----
  ref-mark("shs-answers")
  page-title(above: [What the buyers said])[Ten answers]
  spread(
    buyers-table(),
    par[Of the ten, #B.yes would buy something: #B.book a book, #B.toy a toy or a game, and #B.uniform a uniform.],
    par[#cap(num-word(B.no)) would buy nothing. #last-sentence(who.at(3)) Fenna writes those down as carefully as the others.],
    par[#cap(num-word(B.declined)) more people did not want to answer. The team thanked them and asked someone else, so the table has no row for them.],
    mebi-asks(ASK.nothing),
    foot: your-turn("shs-buyers"))
  pagebreak()

  // ---- 4: the middle price ----
  ref-mark("shs-middle")
  page-title(above: [A number to plan with])[The middle price]
  spread(
    par[The #B.yes buyers who said yes named #B.yes prices. Adi writes them in a row, from the lowest to the highest.],
    centre(price-row(B.pays, mid: B.midAt)),
    par[The one in the middle is #B.mid. As many prices stand before it as after it.],
    says("wen", face: "surprised", size: FACE)[One parent said #B.high! That is far more than anyone else.],
    says("adi", side: "right", size: FACE)[One big number hardly moves the middle. So the middle is a good number to plan with.],
    par[When a list has two prices in the middle, take the number halfway between them.],
    foot: your-turn("shs-sort"))
  pagebreak()

  // ---- 5: think first ----
  ref-mark("shs-think")
  step("think-first")
  let one-price = site-card(m, "think-first", "One price")
  let guess = site-find(m, "think-first", "field", "Of the buyers who said they would buy")
  page-title[#step-of(m, "think-first").name]
  spread(
    par[#first-sentence(plain(site-line(m, "think-first", "Each of you does this alone").x)) Here are the first tries of Wen, Fenna and Adi.],
    card(title: [#one-price.title], {
      par[#last-sentence(plain(nth(inside(one-price), "p", 1).x)) What price would you put on it?]
      says("wen", size: FACE - 3mm)[#F.first.price. It cost #F.first.new when it was new.]
      fenna(side: "right", size: FACE - 3mm)[At home my books went for one euro. I do not know prices here yet. So I say #B.mid, like the buyers' middle.]
    }),
    card(title: [#site-card(m, "think-first", "One prediction").title], {
      par[#plain(guess.label)]
      says("wen", size: FACE - 3mm)[All #F.first.guess. They said so.]
      says("adi", face: "doubtful", side: "right", size: FACE - 3mm)[#F.first.adi, I think. Some will be busy that day.]
    }),
    mebi-asks(size: 27mm, ASK.record),
    foot: your-turn("shs-think"))
  pagebreak()

  // ---- 6: idea, value ----
  ref-mark("shs-value")
  value.stage-5(asks: ASK.worth, numbers: ((F.first.new, [what it cost when it was new]), (F.first.price, [Wen's first price]), (B.mid, [the middle of what the buyers named])))
  pagebreak()

  // ---- 7: three ways, the first two ----
  ref-mark("shs-ways")
  step("three-ways")
  page-title[#all-blocks(view(m, "three-ways")).find(b => b.t == "stephead").title]
  spread(
    par(told("three-ways", "Sellers hand you their things")),
    card(title: [1. #ways.at(0).title], {
      par(way-says(0))
      says("adi", face: "doubtful", size: FACE - 3mm)[If I am the keeper, you all have to trust me. And I could just make a mistake.]
    }),
    card(title: [2. #ways.at(1).title], {
      par(way-says(1))
      says("wen", face: "thinking", size: FACE - 3mm)[Five sellers, five lists. When two lists do not agree, which one is right?]
    }))
  pagebreak()

  // ---- 8: the third way, and a choice ----
  ref-mark("shs-ways-3")
  page-title(above: [Way 3])[#ways.at(2).title]
  spread(
    par(way-says(2)),
    centre(chain(P.lines.slice(0, P.shown), start: F.firstCode)),
    fenna(size: FACE)[So if someone changes line 1 later, the codes after it change too?],
    says("adi", side: "right", size: FACE)[We can test that. Let us try to cheat it before the day.],
    par[The team chooses the third way. It is the most work, so they will practise it first.],
    mebi-asks(ASK.way),
    foot: your-turn("shs-ways"))
  pagebreak()

  // ---- 9: where will the money go? ----
  ref-mark("shs-money")
  let money = site-card(m, "three-ways", "Where will the money go?")
  let agreed = radio-options("three-ways", "We agreed")
  page-title(above: [Agree it first])[#money.title]
  spread(
    par(say(m, nth(inside(money), "p", 1).x)),
    context stack(spacing: 2.6mm, ..agreed.enumerate().map(((i, o)) => block(width: 100%, inset: (x: 4mm, y: 2.8mm), radius: R, fill: if i == 1 { tint(cc(), 30) } else { white }, stroke: (if i == 1 { 2pt } else { 1.1pt }) + edge, text(weight: if i == 1 { 700 } else { 400 }, o)))),
    fenna(size: FACE)[On King's Day I kept what I sold. It was my own blanket.],
    says("wen", side: "right", size: FACE)[Here the sale is for the class library too. Half and half?],
    par[The team asks all #num-word(T.sellers.len()) sellers, and every one agrees: half to each seller, and half to the class library. Wen writes it down with the sellers' numbers, and no names.],
    foot: your-turn("shs-money"))
  pagebreak()

  // ---- 10: idea, agreement ----
  ref-mark("shs-agreement")
  agreement.stage-5(asks: ASK.written,
    promises: (
      ([A price on a sticker], [A promise to every buyer: this is the price, for you and for anyone else.]),
      ([Where the money goes], [A promise to every seller: half to you, and half to the class library.]),
      ([A receipt], [A promise to one buyer: you have paid, and this is yours now.])),
    so: par[Each promise is made before the sale, and written down. So afterwards anyone can check that it was kept. A rule that changes after the sale is a rule that somebody never agreed to.])
  pagebreak()

  // ---- 11: set the prices ----
  ref-mark("shs-prices")
  step("build-and-break")
  page-title(above: [Part 1 of 4])[#plain(nth(view(m, "build-and-break", part: "Prices"), "h", 1).x)]
  spread(
    par(told("build-and-break", "Now collect the things", part: "Prices")),
    par[#cap(num-word(T.sellers.len())) classmates bring #T.n things. A number keeps a seller's name off the page.],
    things-table(T.list),
    par[The lowest price is #T.low, the middle is #T.mid and the highest is #T.high. #cap(num-word(T.over)) things cost more than #B.mid, the middle price that the buyers named.],
    says("wen", size: FACE)[The storybook is #thing("Storybook").price now, and not my #F.first.price. The buyers told us what they would pay.],
    foot: your-turn("shs-prices"))
  pagebreak()

  // ---- 12: fair prices ----
  ref-mark("shs-fair")
  page-title(above: [Three rules])[#prices("Fair prices").title]
  spread(
    card({ set list(spacing: 0.8em); list(..bullets(prices("Fair prices"))) }),
    fenna(size: FACE)[In my town, buyers bargain. They offer less, I ask a little more, and we meet in between.],
    says("adi", face: "thinking", side: "right", size: FACE)[Then a shy buyer pays more than a bold one, for the same thing.],
    fenna(size: FACE)[True. But there, everyone knows that they may bargain.],
    par[The team decides. At this sale every price is marked, and it is the same for everyone. That goes on the poster, so that every buyer knows the rule before they come.],
    mebi-asks(ASK.offer))
  pagebreak()

  // ---- 13: tell your buyers ----
  ref-mark("shs-poster")
  let poster = prices("Tell your buyers")
  let log = all-blocks(view(m, "build-and-break", part: "Prices")).filter(b => b.t == "field" and b.id.starts-with("f-log-0-")).map(b => plain(b.label))
  if log.len() != 3 { panic(m.name + ": an entry for the use of AI no longer has three lines") }
  page-title[#poster.title]
  spread(
    par(say(m, nth(inside(poster), "p", 1).x)),
    par[Mrs Nair types the team's request into an AI helper, and the team reads its draft.],
    block(width: 100%, inset: (x: 4mm, y: 3mm), radius: R, fill: soft, stroke: (paint: muted, thickness: 1pt, dash: (3pt, 3pt)), {
      block(below: 0.5em, small-label[The AI helper's draft, made up for this book])
      text(size: 0.92em)[Mega sale this Friday in the canteen! Everything #T.low! Brand new toys and books!]
    }),
    says("adi", face: "doubtful", size: FACE)[Not everything is #T.low. And nothing here is new.],
    l-table(log, ((
      [Write a short poster for our second-hand sale.],
      [The day and the place.],
      [“Everything #T.low” and “brand new”. They are not true. And it did not say that every price is marked.]),), (1fr, 0.8fr, 1.4fr), size: 0.84em, at: left + top),
    par[Then the team writes the poster in its own words.],
    block(width: 100%, inset: (x: 5mm, y: 3.6mm), radius: R, fill: white, stroke: 1.6pt + edge, {
      block(below: 0.55em, small-label[The team's poster])
      set par(leading: 0.55em)
      text(weight: 600)[Second-hand sale. Friday after school, in the canteen. Books, toys, games and uniforms, from #T.low to #T.high. Every price is marked, and it is the same for everyone. Pay by cash or PayNow.]
    }),
    foot: your-turn("shs-poster"))
  pagebreak()

  // ---- 14: a code that you can work out ----
  ref-mark("shs-code")
  page-title(above: [Part 2 of 4])[A code that you can work out]
  spread(
    par[The team's record will check itself with a short code. Here is the rule.],
    boxed[#HAND.start #HAND.each],
    sums-table(P.lines.slice(0, P.shown)),
    par[The sum for line 2 is #group(P.lines.at(1).total). Its last three digits are 009, so the code is #P.lines.at(1).code.],
    mebi-asks(ASK.before),
    foot: your-turn("shs-code"))
  pagebreak()

  // ---- 15: rehearse ----
  ref-mark("shs-record")
  let checks = nth(inside(site-card(m, "build-and-break", "How the record checks itself", part: "Record")), "ol", 1).i.map(i => plain(i.x))
  let aloud = checks.find(x => x.starts-with("The keeper reads"))
  if aloud == none { panic(m.name + ": the site no longer says what the keeper reads aloud") }
  page-title[#plain(nth(view(m, "build-and-break", part: "Record"), "h", 1).x)]
  spread(
    par(told("build-and-break", "Rehearse before the day", part: "Record")),
    par[Adi is the keeper, and Fenna is the buyer. Wen and two classmates are sellers S1, S2 and S3. The #num-word(P.n) sales are made up, for practice.],
    rec-table(P.lines),
    par[#aloud After #num-word(P.n) sales, each seller's paper has #num-word(P.n) codes. The last one is #P.last, and the total is #P.total.],
    mebi-asks(ASK.paper),
    foot: your-turn("shs-record"))
  pagebreak()

  // ---- 16: try to cheat ----
  ref-mark("shs-cheat")
  let one = F.cheats.one
  let c1 = one.changes.first()
  let suppose = plain(site-line(m, "build-and-break", "Suppose the keeper is not honest", part: "Cheat").x)
  if not suppose.contains("They hold the device") { panic(m.name + ": the site no longer says that the keeper holds the device") }
  page-title(above: [Part 3 of 4])[#plain(nth(view(m, "build-and-break", part: "Cheat"), "h", 1).x)]
  spread(
    par[#suppose.replace("They hold the device", "They hold the record")],
    par[Adi plays that keeper. He changes line #c1.n: the #lower(c1.item) now sold for #c1.to, and not for #c1.from. Then he works out every code again.],
    centre(compare(P.codes, one.lines.map(l => l.code), one.differ)),
    par[The sellers look at their paper. From line #one.differ.first() on, not one code agrees.],
    says("adi", face: "surprised", size: FACE)[I only changed one line!],
    fenna(side: "right", size: FACE)[And every code after it. We saw it at once.])
  pagebreak()

  // ---- 17: two changes that cancel ----
  ref-mark("shs-cancel")
  let two = F.cheats.two
  let (down, up) = (two.changes.find(c => c.up == 0), two.changes.find(c => c.up == 1))
  page-title[Two changes that cancel]
  spread(
    par[Adi tries to be clever. He takes #down.by off line #down.n, which is a sale of seller #down.seller. He adds #up.by to line #up.n, which is a sale of seller #up.seller.],
    l-table(([Seller], [Before], [After Adi's changes]), two.sellers.map(s => (text(weight: 700, s.seller), num(s.before), if s.change == 0 { num(s.now) } else { [#num(s.now) #h(0.4em) #text(size: 0.9em, fill: quiet)[#if s.change > 0 [more] else [less]]] }))
      + ((text(weight: 700)[Total], num(P.total), num(two.total)),), (auto, 1fr, 1fr), size: 0.9em),
    par[The total is still #two.total. So a check of the total finds nothing wrong.],
    centre(compare(P.codes, two.lines.map(l => l.code), two.differ)),
    mebi-asks(ASK.total),
    foot: your-turn("shs-cheat"))
  pagebreak()

  // ---- 18: idea, proof ----
  ref-mark("shs-proof")
  proof.stage-5(asks: ASK.hold,
    shown: centre(compare(P.codes, P.codes, (), names: ([The keeper's record], [A seller's paper]))),
    why: (
      ([Each code is made from its own line and from the code before it.], [So one changed line changes the codes after it.]),
      ([The code is read aloud at the moment of the sale.], [So nobody can go back later and pick another one.]),
      ([Every seller holds a copy.], [So one person cannot change them all.])),
    so: par[The sellers do not have to trust the keeper. Their own paper is the proof.])
  pagebreak()

  // ---- 19: swap with another team ----
  ref-mark("shs-swap")
  let ten = F.cheats.ten
  let c10 = ten.changes.first()
  let l3 = P.lines.at(c10.n - 1)
  if ten.differ.len() != 0 { panic(m.name + ": a change of ten dollars should leave every hand code as it was") }
  let short = nth(inside(site-card(m, "mentor", "Why it is built this way")), "ul", 1).i.map(i => plain(i.x)).find(x => x.starts-with("The check codes here are short"))
  if short == none { panic(m.name + ": the site no longer says why its check codes are short") }
  page-title(above: [Break it again])[#cheat("Swap with another team").title]
  spread(
    par(say(m, nth(inside(cheat("Swap with another team")), "p", 1).x)),
    par[The other team finds a weak spot. They add exactly #c10.by to line #c10.n, and not one code changes.],
    l-table(([Line #c10.n], [Code before × 3], [Cents], [Sum], [Code]), (
      ([Before: #c10.from], text(features: ())[#l3.prev × 3 = #l3.times], text(features: ())[#sym.plus #l3.cents], kept(l3.total), num(l3.code)),
      ([After: #c10.to], text(features: ())[#l3.prev × 3 = #l3.times], text(features: ())[#sym.plus #group(l3.cents + 1000)], kept(l3.total + 1000), num(l3.code)),
    ), (1.3fr, 1.3fr, auto, auto, auto), size: 0.88em),
    par[#c10.by is #group(1000) cents, and the code keeps only the last three digits.],
    says("wen", size: FACE)[But the total jumps from #P.total to #ten.total. So we check the total as well!],
    par[A short code misses some changes. #first-sentence(short).replace("The check codes here are short, so that they", "That is the price of a code that") Real systems use far longer ones.],
    mebi-asks(size: 27mm, ASK.both))
  pagebreak()

  // ---- 20: what a code cannot catch ----
  ref-mark("shs-limit")
  let limit = cheat("What a code cannot catch")
  page-title[#limit.title]
  spread(
    par(say(m, nth(inside(limit), "p", 1).x)),
    says("adi", face: "thinking", size: FACE)[If I sell a yo-yo and write nothing, every code is still right.],
    par[So on the day the team will count three things, and hold each one against the record.],
    context grid(columns: (1fr, 1fr, 1fr), column-gutter: 3.4mm, ..(([The cash], [in the cash box]), ([The PayNow money], [in the app of the adult who holds it]), ([The things left], [on the table])).map(((what, where)) =>
      block(width: 100%, height: 27mm, inset: 3.4mm, radius: R, fill: tint(cc(), 30), stroke: 1.3pt + edge, align(center + horizon, stack(spacing: 2.4mm, text(weight: 700, what), par(leading: 0.45em, text(size: 0.84em, where))))))),
    par[A sale that nobody wrote down still leaves a gap. There is one thing fewer on the table, and there is money that no line explains.],
    foot: your-turn("shs-limit"))
  pagebreak()

  // ---- 21: sale day ----
  ref-mark("shs-day")
  page-title(above: [Part 4 of 4])[#plain(nth(view(m, "build-and-break", part: "Sale day"), "h", 1).x)]
  spread(
    scene("table", height: 66mm),
    par[It is Friday, after school. Adi's mother sits at the end of the table with the cash box and her phone. #told("build-and-break", "This is the real record", part: "Sale day")],
    card(title: [#day("Before you open").title], { set list(spacing: 0.75em); list(..bullets(day("Before you open"))) }))
  pagebreak()

  // ---- 22: the change in the box. It is not money from the sale, so it is counted and written down before the first buyer comes. ----
  ref-mark("shs-change")
  let comic = thing("Comic")
  page-title(above: [Before the first sale])[The change in the box]
  spread(
    par[A buyer may pay for a #comic.price #lower(comic.what) with a note. Then the team has to give change. So the box needs coins before the sale starts, and Adi's mother puts in #C.start of her own.],
    says("adi", face: "surprised", size: FACE)[We have #C.start already, and we have not sold a thing!],
    says("wen", face: "thinking", side: "right", size: FACE)[It is not ours. It is your mother's change, and it goes back to her at the end.],
    par[Wen and Fenna count it with Adi's mother. Then Wen writes it at the top of the record book, above line 1.],
    card(title: [At the top of the record book], grid(columns: (auto, 1fr), column-gutter: 5mm, row-gutter: 2.8mm,
      [Change in the box at the start], num(C.start),
      [Counted by], [Wen and Fenna, with Adi's mother],
      [It goes back to], [Adi's mother, after the count])),
    par[If more money goes into the box during the sale, or some comes out, Wen will write that down too. A note that is swapped for coins changes nothing.],
    mebi-asks(ASK.change),
    foot: your-turn("shs-day"))
  pagebreak()

  // ---- 23: the record fills up ----
  ref-mark("shs-sales")
  let shown = D.lines.slice(0, C.lines)
  let paid = D.paynow
  page-title[The record fills up]
  spread(
    par[Wen is the keeper today. She keeps to one rule.],
    boxed(say(m, nth(inside(day("The sale record")), "p", 1).x)),
    rec-table(shown),
    grid(columns: (auto, 1fr), column-gutter: 5mm, align: horizon,
      receipt(shown.at(2)),
      par[After each sale Wen reads the receipt number, the seller, the price and the code aloud. The #num-word(T.sellers.len()) sellers write them down, and each rings their own lines.]),
    par[#cap(num-word(paid.len())) buyers pay by PayNow. Each time, Adi's mother looks at her own bank app before the thing is handed over.],
    foot: your-turn("shs-sales"))
  pagebreak()

  // ---- 23: follow one payment ----
  ref-mark("shs-qr")
  let qr = day("Follow one QR payment")
  let shirt = D.lines.find(l => l.pay == "paynow")
  page-title[#qr.title]
  spread(
    par[A parent buys the #lower(shirt.item) for #shirt.price, and scans the QR code of Adi's mother. Adi's mother looks at her own bank app. “It has arrived,” she says. Nobody else has to see her phone.],
    par(told("build-and-break", "The QR code tells", part: "Sale day")),
    records((
      ([the buyer's bank], [The buyer's account has #shirt.price less in it.]),
      ([the bank of Adi's mother], [Her account has #shirt.price more in it.]),
      ([the team], [Line #shirt.n of the sale record: #lower(shirt.item), #shirt.price, PayNow.]),
      ([each seller], [Their paper: line #shirt.n, #shirt.price, code #shirt.code.]))),
    mebi-asks(ASK.check),
    foot: your-turn("shs-qr"))
  pagebreak()

  // ---- 24: count up ----
  ref-mark("shs-count")
  let count = day("Count up")
  page-title[#count.title]
  spread(
    par[The sale is over. #say(m, nth(inside(count), "p", 1).x) Wen and Fenna count the box. Then they take away the change from the start, which is not money from the sale. Adi's mother reads the PayNow total from her app.],
    take-away(((C.box, [in the box now]), (C.start, [change from the start]), (C.cash, [cash from sales]))),
    l-table(([], [The record says], [The count], []), (
      (text(weight: 700)[Cash from sales], num(C.record.cash), num(C.cash), [#no #h(0.3em) #C.extra too much]),
      (text(weight: 700)[PayNow], num(C.record.paynow), num(C.paynow), [#yes #h(0.3em) They match]),
      (text(weight: 700)[Things left], num(C.expected), num(C.left), [#no #h(0.3em) They do not match]),
    ), (auto, 1fr, 1fr, 1.3fr), size: 0.92em),
    boxed(say(m, nth(inside(count), "p", 2).x)),
    mebi-asks(ASK.match),
    stop-here[Say what you think happened. Then turn the page.])
  pagebreak()

  // ---- 25: own it ----
  ref-mark("shs-own")
  let l8 = D.lines.at(late.n - 1)
  page-title(above: [A habit to keep])[Own it]
  spread(
    par[Fenna looks at the table, and then at the record. The #lower(late.item) is gone, and no line has it.],
    fenna(size: FACE)[That was me. Wen went to fetch change, and I sold it for #late.price. On King's Day I never write anything down, and I forgot. I am sorry.],
    says("wen", face: "thinking", side: "right", size: FACE)[And I left the table without saying who keeps the record. That part is mine.],
    par[They tell Mrs Nair and seller #late.seller themselves. Nothing in the record is rubbed out, so the sale goes in as line #late.n, marked as written late.],
    sums-table((l8,)),
    par[Wen reads the new code aloud, and the sellers add it to their paper. Now all three counts match the record.],
    nair(size: FACE)[The record was wrong for a while, and you said so. That is what makes people trust a record.],
    foot: your-turn("shs-count"))
  pagebreak()

  // ---- 26: the twist. This page keeps the secret, and the teaching guide holds it. ----
  ref-mark("shs-twist")
  step("twist")
  spread(
    twist(title: step-of(m, "twist").name, {
      par(text(size: 1.2em, weight: 600, say(m, nth(view(m, "twist"), "p", 1).x)))
      v(2mm)
      par[Before your mentor tells you, look at what you have so far.]
      v(1mm)
      { set list(spacing: 1em)
        list([Your prices, and how you made them fair.], [Your record, and what you count beside it.], [What you agreed with every seller.]) }
      v(2mm)
      par[A good plan can change. The question is what to keep, and what to change.]
    }),
    stop-here[Stop here. Turn the page after you have written your answer in your Activities book.],
    foot: your-turn("shs-twist"))
  pagebreak()

  // ---- 27: what changed for the team ----
  ref-mark("shs-team-twist")
  let fields = all-blocks(view(m, "twist")).filter(b => b.t == "field").map(b => plain(b.label))
  if fields.len() != 4 { panic(m.name + ": the twist no longer asks four things") }
  let l9 = (n: back.n, item: back.item, price: back.price, prev: back.prev, times: back.times, cents: back.total - back.times, total: back.total, code: back.code)
  page-title(above: [Your twist may be a different one])[What changed for the team]
  spread(
    par[On Monday a buyer comes back with the #lower(back.item). It does not work.],
    l-table(([], [The team's answer]), (
      (text(weight: 700, fields.at(0)), [A buyer brings back the #lower(back.item) from line #back.of. It does not work.]),
      (text(weight: 700, fields.at(1)), [The record. Nothing is rubbed out, so line #back.of stays as it is.]),
      (text(weight: 700, fields.at(2)), [A new line, #back.n, takes #back.price away. The buyer gets the money back, and the car goes back to seller #back.seller. Next time we test every toy that needs batteries before the sale.]),
      (text(weight: 700, fields.at(3)), [The buyer paid for a car that works. Seller #back.seller did not know that it was broken. So nobody should gain from it, and nobody should lose.]),
    ), (auto, 1fr), size: 0.9em, at: left + top),
    sums-table((l9,)),
    par[The total of the record is now #D.end.all.],
    mebi-asks(ASK.keep))
  pagebreak()

  // ---- 28: what buyers said, and what they did ----
  ref-mark("shs-said")
  step("explain")
  let said = site-card(m, "explain", "What buyers said, and what they did")
  let surprise = A.list.find(b => b.bought != "" and WHAT.at(B.list.at(b.n - 1).what) == WHAT.last())
  page-title[#said.title]
  spread(
    l-table(([], [Said they would buy], [Came], [Bought]),
      A.list.map(a => (num(a.n), WHAT.at(B.list.at(a.n - 1).what), if a.came == 1 { yes } else { unknown }, if a.bought == "" { [] } else { text(weight: 700, a.bought) })), (auto, 1fr, auto, 1fr), size: 0.86em, pad: 1.5mm),
    par[Of the ten buyers, #A.came showed their card at the table, so the team knows that they came. #cap(num-word(A.bought)) of them bought something. Of the #B.yes who had said yes, #A.yesBought bought.],
    par[No card came from the other #num-word(A.noCard). That does not show that they stayed away, so the team writes a question mark.],
    par[Buyer #surprise.n had said “#WHAT.last()”, and went home with a #lower(surprise.bought). The other #num-word(A.others) sales were to people who showed no card.],
    says("wen", face: "surprised", size: FACE)[I predicted #F.first.guess! And Adi said #F.first.adi.],
    foot: your-turn("shs-said"))
  pagebreak()

  // ---- 29: idea, evidence ----
  ref-mark("shs-evidence")
  evidence.stage-5(said: B.yes, did: A.yesBought, named: B.mid, paid: A.midPaid, kept: A.kept, asks: ASK.predict)
  pagebreak()

  // ---- 30: report to every seller ----
  ref-mark("shs-report")
  let report = site-card(m, "explain", "Report to every seller")
  let help = site-card(m, "explain", "Did it help?")
  let E = D.end
  let none-sold = E.sellers.filter(s => s.cents == 0)
  page-title[#report.title]
  spread(
    par[Every seller holds their paper against the record, line by line: the receipt, the seller, the price and the code. Every line agrees, down to the last code, #back.code. Then each seller adds up their own lines. Adi's mother counts out the money and signs for it.],
    l-table(([Seller], [Sold], [Half to the seller], [Half to the class library]),
      E.sellers.map(s => (text(weight: 700, s.seller), num(s.sold), num(s.half), num(s.half))) + ((text(weight: 700)[Total], num(E.all), num(E.sellersGet), num(E.shared)),), (auto, 1fr, 1fr, 1fr), size: 0.88em, pad: 1.7mm),
    par[The #num-word(D.left) things that did not sell still belong to their sellers. Seller #none-sold.first().seller sold nothing this time.],
    par(say(m, nth(inside(help), "p", 1).x)),
    explain(title: [#site-card(m, "explain", "Pass it on").title], {
      par[For the next team. Keep: #SAID.keep]
      par[Change: #SAID.change]
    }),
    mebi-asks(mark: "pass", size: 27mm, ASK.aim),
    foot: your-turn("shs-report"))
  pagebreak()

  // ---- 31: a market on a blanket. These three pages are for the open sessions. ----
  step-mark("three-ways", none, "Another market")
  ref-mark("shs-kings")
  page-title(above: [Fenna's photos])[A market on a blanket]
  spread(
    par[In an open session, Fenna shows the class her photos of King's Day. It is on 27 April, the birthday of the king of the Netherlands.],
    scene("kings", height: 68mm),
    par[On that one day, people in many towns sell their second-hand things in the streets and parks. In Amsterdam one park is kept for children, who lay out their old toys and clothes on blankets.],
    fenna(size: FACE)[I had a box that said “Everything for 1 euro”. My father made a QR code at home, so that buyers could pay him.],
    says("wen", side: "right", size: FACE)[Like PayNow at Ah Ma's noodle stall!])
  pagebreak()

  // ---- 32: two markets ----
  ref-mark("shs-two")
  page-title[Two markets, two sets of rules]
  spread(
    l-table(([], [Fenna's blanket on King's Day], [The class sale]), (
      (text(weight: 700)[Prices], [On a sticker or on a box. A buyer may bargain.], [On every thing. The same for everyone.]),
      (text(weight: 700)[The record], [None. Fenna counts her coins at the end.], [One line for each sale, with a code.]),
      (text(weight: 700)[The money], [Fenna keeps what she sells.], [Half to each seller, and half to the class library.]),
      (text(weight: 700)[Who knows the rules], [Everyone who comes knows the custom of the day.], [Every seller agreed before the sale, and the poster told the buyers.]),
    ), (auto, 1fr, 1fr), size: 0.9em, at: left + top),
    par[On King's Day Fenna sells her own things, so only she needs to know what was sold. At the class sale the team sells for #num-word(F.things.sellers.len()) sellers, so all #num-word(F.things.sellers.len()) need to know.],
    par[Neither market is unfair. In each one, the people who take part know the rules before they start.],
    fenna(size: FACE)[Not everyone at home likes to bargain. My cousin puts a price on everything, and will not change it.],
    mebi-asks(ASK.rules),
    foot: your-turn("shs-kings"))
  pagebreak()

  // ---- 33: sell it, or give it? ----
  ref-mark("shs-give")
  let left = D.unsold
  page-title[Sell it, or give it?]
  spread(
    par[Wen and Adi have something to show Fenna too. Since 1983, people in Singapore have given their used textbooks to a project called Share-A-Textbook. The books go free to pupils who can use them.],
    fenna(size: FACE)[So some things are given, and not sold?],
    says("wen", side: "right", size: FACE)[Yes. My cousin got her Primary 3 books that way.],
    par[The team thinks about the #num-word(left.len()) things that did not sell: the #left.slice(0, left.len() - 1).map(lower).join(", ") and the #lower(left.last()). They belong to their sellers, so the sellers decide.],
    par[Seller #thing(left.at(2)).seller gives the #lower(left.at(2)) to the class library.],
    mebi-asks(ASK.give),
    foot: your-turn("shs-give"))
  pagebreak()

  // ---- 34: what I keep ----
  ref-mark("shs-keep")
  step-mark("explain", none, "What I keep")
  page-title[What I keep]
  let can = plain(nth(inside(site-card(m, "mentor", "What to look for")), "p", 1).x).match(regex("by the end of Stage \\d+: ([^.]+)\\."))
  if can == none { panic(m.name + ": the site no longer says what this mission gives evidence for") }
  spread(
    keep(title: "From this mission", {
      set list(spacing: 0.95em)
      list(
        [A price is what a buyer and a seller agree on. It is not what the thing cost.],
        [I ask before I collect. And I know that saying is not doing.],
        [An agreement is made before, and written down.],
        [A chain of codes lets every seller check the record for themselves.],
        [A code cannot see a sale that nobody wrote down. So I count as well.],
        [When a number does not match, I say so. I do not make it match.])
    }),
    trusted[I can #can.captures.first().],
    centre(mebi("found", circle: m.circle, size: 40mm)))
}


// =====================================================================================================================
// The Activities book: the learner's own pages, for a pencil. Every page runs on paper, with the code worked out by hand.
// No page names a twist: the teaching guide holds all three.
// =====================================================================================================================
#let LH = 10mm
#let lines(n) = wlines(n, height: LH)
#let wl(label) = wline(label: label, height: LH)
#let hint(body) = text(size: 0.86em, fill: quiet, body)
// A box to write one number in, in a line of words. money prints a dollar sign in it.
#let nbox(w: 16mm, money: false) = box(width: w, height: 9.6mm, radius: 1.5mm, stroke: 1.1pt + edge, fill: white, baseline: 32%,
  if money { align(left + horizon, pad(left: 1.6mm, text(size: 0.84em, fill: quiet, "$"))) })
// A short line to write a word on, in a line of words.
#let gap(w) = box(width: w, height: 0.9em, stroke: (bottom: 0.9pt + edge))
// A table to write in: a head row, then rows of empty cells. cell says what is already printed in a cell, if anything.
#let w-table(head, n, widths, cell: (r, c) => none, h: 9.6mm, size: 0.84em) = context {
  let colour = cc()
  table(columns: widths, rows: (auto,) + (h,) * n, stroke: 0.8pt + edge, inset: (x: 2mm, y: 1.7mm), align: left + horizon,
    fill: (x, y) => if y == 0 { tint(colour, 55) } else { white },
    ..head.map(c => text(size: size, weight: 700, c)),
    ..range(n).map(r => range(head.len()).map(c => { let v = cell(r, c); if v == none { [] } else { text(size: size, weight: 600, v) } })).flatten())
}
// A row of empty boxes, for prices in order.
#let row-of(n) = layout(size => {
  let w = calc.min(22mm, (size.width - 1.6mm * (n - 1)) / n)
  stack(dir: ltr, spacing: 1.6mm, ..range(n).map(_ => box(width: w, height: 10.5mm, radius: 1.5mm, stroke: 1.1pt + edge, fill: white)))
})
// A receipt with nothing written on it yet, to copy on slips of paper.
#let receipt-blank(w: 64mm) = box(width: w, inset: (x: 4mm, y: 3.4mm), radius: 1.2mm, fill: white, stroke: (paint: edge, thickness: 1.1pt, dash: (4pt, 2.6pt)), {
  set text(size: 0.8em)
  let blank = box(width: 100%, height: 0.9em, stroke: (bottom: 0.9pt + edge))
  grid(columns: (auto, 1fr), column-gutter: 3mm, row-gutter: 3.4mm, align: (left + bottom, left + bottom),
    text(weight: 700)[Receipt], blank, [Thing], blank, [Seller], blank, [Price], blank, [Paid by], blank, text(weight: 700)[Code], blank)
})

#let activities() = {
  let lab(key, starts, part: none) = plain(site-find(m, key, "field", starts, part: part).label)
  let lab-hint(key, starts, part: none) = site-find(m, key, "field", starts, part: part).hint
  let prices(t) = site-card(m, "build-and-break", t, part: "Prices")
  let cheat(t) = site-card(m, "build-and-break", t, part: "Cheat")
  let day(t) = site-card(m, "build-and-break", t, part: "Sale day")
  let numbered(r, c) = if c == 0 { num(r + 1) } else { none }
  let sums = ([Receipt], [Thing], [Seller], [Price], [Paid by], [Code before × 3, and the cents], [Code])
  let sums-w = (auto, 0.85fr, auto, 17mm, 17mm, 1.75fr, 16mm)
  let rec = view(m, "build-and-break", part: "Record")
  let back-card = all-blocks(rec).find(b => b.t == "details" and plain(b.summary) == "A buyer brings something back")
  if back-card == none { panic(m.name + ": the site no longer says what to do when a buyer brings something back") }

  // ---- 1: meet ----
  let goal = site-card(m, "start", "What you will have at the end")
  let names = all-blocks(view(m, "start")).find(b => b.t == "p" and plain(b.x).starts-with("Use seller numbers"))
  if names == none { panic(m.name + ": the site no longer asks for seller numbers in place of names") }
  let who = site-card(m, "meet", "Who to ask")
  let first = site-card(m, "meet", "Ask first")
  chapter-mark(m.title)
  step("meet")
  ref-mark("shs-meet")
  secret-mark(m.title, SECRET, "shs-meet", "shs-kept")
  mission-title-write(m)
  spread(
    read-first("shs"),
    card(title: [#goal.title], {
      set list(spacing: 0.75em)
      list(..nth(inside(goal), "ul", 1).i.map(i => say(m, i.x)))
      par(say(m, nth(inside(goal), "p", 1).x))
    }),
    boxed[#reword(plain(names.x), "on this page", "in this book")],
    card(title: [#who.title], {
      set list(spacing: 0.75em)
      list(..nth(inside(who), "ul", 1).i.map(i => { let x = plain(i.x); if x.contains("“Nothing”") { reword(x, "Choose “Nothing”", "Write “Nothing”") } else { x } }))
    }),
    card(title: [#first.title], {
      par[Tick each one when it is done. Do this before you collect anything.]
      for t in all-blocks(inside(first)).filter(b => b.t == "tick") { tick-line(say(m, t.x)) }
    }))
  pagebreak()

  // ---- 2: ten buyers ----
  ref-mark("shs-buyers")
  let ten = site-card(m, "meet", "Ten buyers")
  let pay-label = plain(nth(inside(ten), "ol", 1).i.first().b.find(b => b.t == "field").label)
  page-title[#ten.title]
  spread(
    read-first("shs-answers"),
    boxed[#plain(nth(inside(ten), "p", 1).x)],
    par(plain(nth(inside(ten), "p", 2).x)),
    w-table(([], [Who], [Would buy], [#pay-label]), 10, (9mm, 1fr, 1fr, 46mm), cell: numbered),
    block({ set par(leading: 0.55em); hint[Who: #WHO.join(", "). \ Would buy: #WHAT.join(", "). A buyer who says “#WHAT.last()” names no price.] }),
    block({ set par(leading: 1.5em); [#nbox() of 10 asked. #h(0.6em) #nbox() would buy something: #nbox() a book, #nbox() a toy or a game, #nbox() a uniform.] }))
  pagebreak()

  // ---- 3: the middle price ----
  ref-mark("shs-sort")
  page-title(above: [A number to plan with])[The middle price]
  spread(
    read-first("shs-middle"),
    par[Write each list in order, from the lowest price to the highest. Then find the middle.],
    ..F.mids.enumerate().map(((i, l)) => card({
      par[#text(weight: 700)[#("A", "B", "C").at(i).] #h(0.3em) #l.list.join(", ")]
      grid(columns: (1fr, auto), column-gutter: 4mm, align: (left + horizon, right + horizon),
        row-of(l.list.len()), [The middle #h(0.3em) #nbox(w: 24mm, money: true)])
      if l.even == 1 and F.mids.slice(0, i).all(x => x.even == 0) { par(hint[This list has two prices in the middle. Take the number halfway between them.]) }
    })),
    card(title: [Our buyers], {
      par[The prices that our buyers named, in order. Leave out a buyer who would buy nothing.]
      grid(columns: (1fr, auto), column-gutter: 4mm, align: (left + horizon, right + horizon),
        stack(spacing: 1.6mm, row-of(5), row-of(5)), [Our middle price #h(0.3em) #nbox(w: 24mm, money: true)])
    }))
  pagebreak()

  // ---- 4: think first ----
  step("think-first")
  ref-mark("shs-think")
  page-title[#step-of(m, "think-first").name]
  let one-price = site-card(m, "think-first", "One price")
  let guess = site-find(m, "think-first", "field", "Of the buyers who said they would buy")
  spread(
    read-first("shs-think"),
    par(text(weight: 600, first-sentence(plain(site-line(m, "think-first", "Each of you does this alone").x)))),
    think(title: one-price.title, {
      par(say(m, nth(inside(one-price), "p", 1).x))
      [#reword(lab("think-first", "The price I would put on it"), " ($)", "") #h(0.3em) #nbox(w: 26mm, money: true)]
      v(2.5mm)
      ask(lab("think-first", "How I chose that price"))
      lines(2)
    }),
    think(title: site-card(m, "think-first", "One prediction").title, {
      ask(plain(guess.label))
      [#nbox() #h(0.5em) #hint(guess.hint)]
    }),
    think(title: site-card(m, "think-first", "One idea").title, {
      ask(lab("think-first", "After the sale, how could a seller"))
      lines(3)
    }))
  pagebreak()

  // ---- 5: three ways ----
  step("three-ways")
  ref-mark("shs-ways")
  page-title[#all-blocks(view(m, "three-ways")).find(b => b.t == "stephead").title]
  let ways = ("One book, one keeper", "Every seller keeps a list", "One record that checks itself").map(t => site-card(m, "three-ways", t))
  let pick = site-find(m, "three-ways", "radios", "The way we choose")
  spread(
    read-first("shs-ways"),
    par(told("three-ways", "Sellers hand you their things")),
    ..ways.enumerate().map(((i, w)) => card(title: [#(i + 1). #w.title], {
      par(say(m, nth(inside(w), "p", 1).x))
      ask(plain(all-blocks(inside(w)).find(b => b.t == "field").label))
      lines(2)
    })),
    { ask[#plain(pick.legend). Ring one.]; choices(pick.options.map(o => text(size: 0.88em, plain(o))), gap: 2.2mm); v(1mm); wl[#lab("three-ways", "Why?")] })
  pagebreak()

  // ---- 6: where will the money go? ----
  ref-mark("shs-money")
  let money = site-card(m, "three-ways", "Where will the money go?")
  page-title(above: [Agree it first])[#money.title]
  spread(
    read-first("shs-money"),
    par(say(m, nth(inside(money), "p", 1).x)),
    { ask[We agreed. Tick one.]; for o in radio-options("three-ways", "We agreed") { tick-line(o) } },
    { ask(lab("three-ways", "The details, and who agreed")); par(hint(lab-hint("three-ways", "The details, and who agreed"))); lines(3) },
    card(title: [Every seller agrees], {
      par[Write each seller's number in a box. Ask that seller to tick beside it.]
      grid(columns: (1fr,) * 4, column-gutter: 3mm, row-gutter: 3mm, ..range(8).map(_ => box(width: 100%, height: 11.5mm, radius: 1.5mm, stroke: 1.1pt + edge, fill: white, inset: (x: 2.4mm),
        align(right + horizon, box(width: 6.4mm, height: 6.4mm, radius: 1mm, stroke: 1pt + edge)))))
    }))
  pagebreak()

  // ---- 7: set the prices ----
  step("build-and-break")
  ref-mark("shs-prices")
  page-title(above: [Part 1 of 4])[#plain(nth(view(m, "build-and-break", part: "Prices"), "h", 1).x)]
  let cols = nth(inside(prices("Things for sale")), "ol", 1).i.first().b.filter(b => b.t == "field").map(b => plain(b.label))
  if cols.len() != 3 { panic(m.name + ": the site no longer lists three things about each thing for sale") }
  spread(
    read-first("shs-prices"),
    par(told("build-and-break", "Now collect the things", part: "Prices")),
    w-table(([], ..cols.map(c => [#c])), 14, (9mm, 1fr, 38mm, 32mm), cell: numbered, h: 9.2mm),
    block({ set par(leading: 1.5em); [Lowest price #nbox(w: 24mm, money: true) #h(0.8em) Middle price #nbox(w: 24mm, money: true) #h(0.8em) Highest price #nbox(w: 24mm, money: true) \ Things that cost more than the middle price our buyers named #nbox()] }))
  pagebreak()

  // ---- 8: fair prices, and a poster ----
  ref-mark("shs-poster")
  let fair = prices("Fair prices")
  let poster = prices("Tell your buyers")
  let ai = all-blocks(view(m, "build-and-break", part: "Prices")).find(b => b.t == "h" and plain(b.x) == "Each time you used AI")
  if ai == none { panic(m.name + ": the site no longer asks for an entry each time AI was used") }
  let log = all-blocks(view(m, "build-and-break", part: "Prices")).filter(b => b.t == "field" and b.id.starts-with("f-log-0-")).map(b => plain(b.label))
  page-title[#fair.title]
  spread(
    read-first("shs-fair"),
    card({
      set list(spacing: 0.7em)
      list(..nth(inside(fair), "ul", 1).i.map(i => say(m, i.x)))
      v(1mm)
      ask(lab("build-and-break", "How we made our prices fair", part: "Prices"))
      lines(2)
    }),
    card(title: [#poster.title], {
      par(say(m, nth(inside(poster), "p", 1).x))
      wspace(42mm, label: [#lab("build-and-break", "Our poster or message", part: "Prices")])
    }),
    card(title: [#plain(ai.x)], {
      par(told("build-and-break", "Write one entry each time", part: "Prices"))
      for l in log { wl[#l] }
      par(hint[Leave these lines empty if your team used no AI helper.])
    }))
  pagebreak()

  // ---- 9: work out the codes ----
  ref-mark("shs-code")
  page-title(above: [Part 2 of 4])[Work out the codes]
  let todo = P.lines.slice(P.shown)
  spread(
    read-first("shs-code"),
    boxed[#HAND.start #HAND.each],
    par[Lines 1 to #P.shown are worked out in the Textbook. Do lines #todo.first().n to #todo.last().n here.],
    w-table(([Line], [Thing and price], [Code before × 3], [Cents], [Sum], [Code]), todo.len(), (auto, 1.3fr, 1.5fr, 0.8fr, 0.8fr, 0.7fr), h: 12.5mm,
      cell: (r, c) => if c == 0 { num(todo.at(r).n) } else if c == 1 { [#todo.at(r).item, #todo.at(r).price] }
        else if c == 2 and r == 0 { text(features: ())[#todo.at(r).prev × 3 =] } else if c == 2 { text(features: ())[#h(13mm) × 3 =] }
        else if c == 3 { text(features: ())[#sym.plus] } else { none }),
    par[Check your codes against the record in the Textbook, #page-of("textbook", "shs-record").],
    { ask[Line #todo.at(1).n uses the code of line #todo.first().n. What would happen to the code of line #todo.at(1).n if the price in line #todo.first().n were different?]; lines(2) },
    { ask[Which part of the rule keeps a code short enough to read aloud?]; lines(1) })
  pagebreak()

  // ---- 10: practise the record ----
  ref-mark("shs-record")
  let checks = nth(inside(site-card(m, "build-and-break", "How the record checks itself", part: "Record")), "ol", 1).i.map(i => plain(i.x))
  let aloud = checks.find(x => x.starts-with("The keeper reads"))
  if aloud == none { panic(m.name + ": the site no longer says what the keeper reads aloud") }
  page-title[#plain(nth(rec, "h", 1).x)]
  spread(
    read-first("shs-record"),
    par(told("build-and-break", "Rehearse before the day", part: "Record")),
    { ask[My part today. Ring one.]; choices(([Keeper], [Buyer], [Seller])) },
    { ask[The keeper's record, for six made-up sales. Start with the code #F.firstCode.]
      w-table(sums, 6, sums-w, cell: numbered) },
    { ask[A seller's paper]
      par(hint(aloud))
      grid(columns: (1fr, 1fr), column-gutter: 5mm, ..range(2).map(k => w-table(([Receipt], [Seller], [Price], [Code]), 3, (auto, 0.8fr, 1fr, 1fr), cell: (r, c) => if c == 0 { num(k * 3 + r + 1) } else { none }))) },
    card(title: [#plain(back-card.summary)], {
      par(say(m, nth(back-card.b, "p", 1).x))
      par[On paper, take the price away where you would add it. If the price is the larger number, add #group(F.codes.hand) to the other number first.]
    }))
  pagebreak()

  // ---- 11: try to cheat ----
  ref-mark("shs-cheat")
  page-title(above: [Part 3 of 4])[#plain(nth(view(m, "build-and-break", part: "Cheat"), "h", 1).x)]
  spread(
    read-first("shs-cheat"),
    par(reword(plain(site-line(m, "build-and-break", "Suppose the keeper is not honest", part: "Cheat").x), "They hold the device", "They hold the record")),
    build(title: "One change", {
      par[Take the keeper's part. Change the price of one line of your practice record. Then work out every code again, on scrap paper.]
      w-table(([Line], [Code on the sellers' paper], [Code in the record now], [Do they agree?]), 6, (auto, 1fr, 1fr, 1fr), cell: numbered, h: 8.8mm)
      v(1.5mm)
      block({ set par(leading: 1.5em); [The line I changed #nbox() #h(1em) The codes differ from line #nbox() on] })
    }),
    build(title: "Two changes that cancel", {
      par[Now change two lines, so that the total stays the same.]
      wl[What I changed]
      v(1.5mm)
      grid(columns: (1fr, 1fr), column-gutter: 5mm,
        { ask[Does the total show it?]; choices(([Yes], [No])) },
        { ask[Do the codes show it?]; choices(([Yes], [No])) })
      ask[So who could notice, and how?]
      lines(2)
    }))
  pagebreak()

  // ---- 12: swap, and what a code cannot catch ----
  ref-mark("shs-limit")
  let swap = cheat("Swap with another team")
  let limit = cheat("What a code cannot catch")
  page-title[#swap.title]
  spread(
    read-first("shs-swap"),
    card({
      par(say(m, nth(inside(swap), "p", 1).x))
      ask(lab("build-and-break", "What they tried, and what caught it", part: "Cheat"))
      lines(2)
      ask[#lab("build-and-break", "What we told them about their record", part: "Cheat") #h(0.3em) #hint(lab-hint("build-and-break", "What we told them about their record", part: "Cheat"))]
      lines(2)
    }),
    card(title: [A change that the codes miss], {
      par[Add exactly #F.cheats.ten.changes.first().by to one line of your practice record. Work out the code of that line again.]
      ask[What happened to the code, and why?]
      lines(2)
      wl[What still shows the change?]
    }),
    card(title: [#limit.title], {
      par(say(m, nth(inside(limit), "p", 1).x))
      ask(lab("build-and-break", "What else will you count or check on the day?", part: "Cheat"))
      lines(2)
    }))
  pagebreak()

  // ---- 13: sale day ----
  ref-mark("shs-day")
  let open = day("Before you open")
  page-title(above: [Part 4 of 4])[#plain(nth(view(m, "build-and-break", part: "Sale day"), "h", 1).x)]
  spread(
    read-first("shs-day", last: "shs-change"),
    card(title: [#open.title], {
      par[Tick each one before the first buyer comes.]
      for i in nth(inside(open), "ul", 1).i { tick-line(say(m, i.x)) }
    }),
    card(title: [Who does what], w-table(([The job], [Who in our team]), 4, (1.5fr, 1fr), h: 9.2mm,
      cell: (r, c) => if c == 0 { ([Keeps the record, and reads each line aloud], [Writes the receipt, and hands over the thing], [Holds the list of ten buyers, and ticks each card], [Count at the end, with the adult: two of us]).at(r) } else { none })),
    grid(columns: (auto, 1fr), column-gutter: 6mm, align: horizon,
      receipt-blank(),
      stack(spacing: 5mm,
        par[Give every buyer a receipt. Cut slips of paper, and write one for each sale.],
        block({ set par(leading: 0.6em); [Change in the box at the start #h(0.3em) #nbox(w: 26mm, money: true) \ #hint[It goes back to the adult who lent it.]] }))))
  pagebreak()

  // ---- 14: the sale record ----
  ref-mark("shs-sales")
  let record = day("The sale record")
  page-title[#record.title]
  spread(
    boxed(say(m, nth(inside(record), "p", 1).x)),
    { ask[The keeper writes here. Start with the code #F.firstCode.]
      w-table(sums, 16, sums-w, cell: numbered, h: 9.4mm) },
    par(hint[#say(m, nth(back-card.b, "p", 1).x) More than 16 sales? Go on with a sheet of paper, and keep the codes going.]))
  pagebreak()

  // ---- 15: follow one QR payment ----
  ref-mark("shs-qr")
  let qr = day("Follow one QR payment")
  // The two ways to follow a payment, each with the site's own line about it. Nobody needs a real payment to finish.
  let how = site-find(m, "build-and-break", "radios", "Which payment did you follow?", part: "Sale day")
  if how.options.len() != 2 { panic(m.name + ": the ways to follow a payment have changed. Read this page again.") }
  let about = ("The made-up payment: ", "With a real payment, ").map(w => told("build-and-break", w, part: "Sale day"))
  page-title[#qr.title]
  spread(
    read-first("shs-qr"),
    par(say(m, nth(inside(qr), "p", 1).x)),
    { ask[#plain(how.legend) Tick one.]
      stack(spacing: 2.4mm, ..how.options.zip(about).map(((o, a)) => tick-line[#text(weight: 600, plain(o)) \ #a])) },
    ..inside(qr).filter(b => b.t == "field").map(f => {
      ask[#plain(f.label)#if "hint" in f [ #h(0.3em) #hint(f.hint)]]
      lines(if f.at("rows", default: 2) >= 3 { 3 } else { 2 })
    }))
  pagebreak()

  // ---- 16: count up ----
  ref-mark("shs-count")
  let count = day("Count up")
  // The site's own names for what is counted, by the id of each box. The first four make the cash that came from sales.
  let named(id) = { let f = all-blocks(inside(count)).find(b => b.t == "field" and b.id == id); if f == none { panic(m.name + ": the site no longer has the box " + id + " in Count up") }; plain(f.label) }
  let no-dollar(x) = reword(x, " ($)", "")
  let sum-rows = (([], "f-day-cash"), (sym.minus, "f-day-start"), (sym.minus, "f-day-added"), (sym.plus, "f-day-out"))
  let swap = all-blocks(inside(count)).find(b => b.t == "details")
  if swap == none or not plain(nth(swap.b, "p", 1).x).ends-with("A note that is swapped for coins changes nothing.") { panic(m.name + ": the site no longer says that a note swapped for coins changes nothing") }
  // what is left out of the sum, in the site's words: money given back to a buyer, and a note swapped for coins
  let left-out = reword(plain(nth(swap.b, "p", 1).x), "Write it here, so that the count stays right. ", "")
  let counted = ([Cash from sales], named("f-day-paynow"), named("f-day-left"))
  page-title[#count.title]
  spread(
    read-first("shs-count"),
    par(say(m, nth(inside(count), "p", 1).x)),
    card(title: [The cash that came from sales], {
      grid(columns: (7mm, 1fr, auto), column-gutter: 2mm, row-gutter: 2.2mm, align: (center + horizon, left + horizon, right + horizon),
        ..sum-rows.map(((sign, id)) => (text(weight: 700, features: (), sign), no-dollar(named(id)), nbox(w: 30mm, money: true))).flatten(),
        text(weight: 700, features: ())[=], text(weight: 700)[Cash from sales], nbox(w: 30mm, money: true))
      v(0.6mm)
      par(hint[Leave a box empty if the answer is nothing. #left-out])
    }),
    w-table(([], [The record says], [The count], [Do they match?]), 3, (1.6fr, 1fr, 1fr, 1fr), h: 11.5mm, cell: (r, c) => if c == 0 { text(weight: 700, counted.at(r)) } else { none }),
    boxed(say(m, nth(inside(count), "p", 2).x)),
    { ask(lab("build-and-break", "What did not match, and what we did about it", part: "Sale day")); lines(3) },
    block({ set par(leading: 1.5em); [The two of us who counted: #gap(42mm) and #gap(42mm) \ The adult who holds the money ticks here #h(0.3em) #box(width: 7mm, height: 7mm, radius: 1mm, stroke: 1.1pt + edge, baseline: 25%)] }))
  pagebreak()

  // ---- 17: the twist ----
  step("twist")
  ref-mark("shs-twist")
  spread(
    twist(title: step-of(m, "twist").name, {
      par(text(size: 1.1em, weight: 600, say(m, nth(view(m, "twist"), "p", 1).x)))
      par[Wait for your mentor. Then write.]
    }),
    ..all-blocks(view(m, "twist")).filter(b => b.t == "field").map(f => { ask(plain(f.label)); lines(3) }))
  pagebreak()

  // ---- 18: what buyers said, and what they did ----
  step("explain")
  ref-mark("shs-said")
  let said = site-card(m, "explain", "What buyers said, and what they did")
  page-title[#said.title]
  spread(
    read-first("shs-said"),
    par[Look at your ten buyers again, on #page-of("activities", "shs-buyers").],
    w-table(([], [Said they would buy], [Came?], [Bought]), 10, (9mm, 1fr, 26mm, 1fr), h: 8.6mm, cell: numbered),
    block({ set par(leading: 0.55em); hint[Came? Write yes or no, or a question mark when you do not know. #lab-hint("explain", "Of the ten buyers you asked, how many came?") #lab-hint("explain", "For how many of the ten do you not know?")] }),
    block({ set par(leading: 1.5em); [#lab("explain", "Of the ten buyers you asked, how many came?") #nbox() \ #lab("explain", "How many of the ten bought something?") #nbox() \ #lab("explain", "For how many of the ten do you not know?") #nbox() \ My prediction in Step 2 #nbox() #h(1em) Buyers who said yes, and then bought #nbox()] }),
    { ask(lab("explain", "Where did buyers do something different")); lines(3) })
  pagebreak()

  // ---- 19: report to every seller ----
  ref-mark("shs-report")
  let report = site-card(m, "explain", "Report to every seller")
  let help = site-card(m, "explain", "Did it help?")
  page-title[#report.title]
  spread(
    read-first("shs-report"),
    w-table(([Seller number], [Sold], [To the seller], [To what we agreed]), 7, (auto, 1fr, 1fr, 1fr), h: 9mm, cell: (r, c) => if r == 6 and c == 0 { text(weight: 700)[Total] } else { none }),
    { for t in inside(report).filter(b => b.t == "tick") { tick-line(say(m, t.x)) } },
    card(title: [#help.title], {
      par(say(m, nth(inside(help), "p", 1).x))
      ask(lab("explain", "Who was helped, and how do you know?"))
      lines(3)
    }))
  pagebreak()

  // ---- 20: say it aloud, and pass it on ----
  ref-mark("shs-pass")
  let pass = site-card(m, "explain", "Pass it on")
  let next = site-card(m, "explain", "What next?")
  page-title[#step-of(m, "explain").name]
  spread(
    explain(title: "Say it aloud", {
      par[Explain to another group how anyone can check your record. Plan it here in three short notes.]
      wl[What our record is]
      wl[How a seller checks it]
      wl[What it cannot catch]
      v(1.5mm)
      wl[#reword(lab("explain", "We explained to another group"), "We explained to another group how anyone can check our record. The group was", "The group that we explained it to")]
    }),
    card(title: [#pass.title], {
      ask(lab("explain", "For the next team that runs a sale"))
      lines(2)
      ask(lab("explain", "And one thing to change"))
      lines(2)
    }),
    card(title: [#next.title], { ask(lab("explain", "What we want to make better next")); lines(2) }))
  pagebreak()

  // ---- 21: markets that people know. These two pages are for the open sessions. ----
  step-mark("three-ways", none, "Another market")
  ref-mark("shs-kings")
  page-title(above: [An open session])[Markets that people know]
  spread(
    read-first("shs-kings"),
    par[Fenna told the class about a market in her country. Now find out about one more. Ask someone older, at home or in your block, where they bought or sold used things when they were young.],
    card(title: [What I asked, and what they said], {
      par(hint[Write who they are to you, such as “my grandmother”, and not their name.])
      wl[Who I asked]
      wl[Where it was, and when]
      ask[What was sold there?]
      lines(1)
      ask[How were the prices set? Could a buyer bargain?]
      lines(2)
      ask[How did a buyer and a seller trust each other?]
      lines(2)
    }),
    { ask[What is the same as our sale, and what is different?]; lines(3) },
    { ask(ASK.rules); lines(2) })
  pagebreak()

  // ---- 22: sell it, or give it? ----
  ref-mark("shs-give")
  page-title[Sell it, or give it?]
  spread(
    read-first("shs-give"),
    { ask[The things that did not sell at our sale, and what each seller chose to do with them.]
      w-table(([Thing], [Seller number], [What its seller chose]), 5, (1fr, auto, 1.3fr), h: 9mm) },
    { ask[Three things at home that I have outgrown.]
      w-table(([Thing], [Sell, give or keep?], [Why]), 3, (1fr, 0.8fr, 1.6fr), h: 13mm) },
    { ask(ASK.give); lines(3) })
  pagebreak()

  // ---- 23: what we kept ----
  step-mark("explain", none, "What we kept")
  ref-mark("shs-kept")
  // The lines below are the site's eleven. If the site's list changes, the build stops here, so that this page is read again.
  let on-site = all-blocks(view(m, "evidence")).find(b => b.t == "marks").items.map(x => x.replace(regex(" \\(\\d+ of \\d+\\)$"), ""))
  let read-on = ("Ten buyers’ answers, asked first", "A price and a prediction, made before the team talked", "Where the money goes, agreed before the sale", "Prices on our things, and how we made them fair",
    "The practice record, and two ways to cheat it", "The sale record, with every line matching its code", "The count after the sale", "The answer about one QR payment",
    "What buyers said, and what they did", "The report to every seller", "The spoken explanation")
  if on-site != read-on { panic(m.name + ": the site's list of evidence has changed. Read the page What we kept again.") }
  let where = ("shs-buyers", "shs-think", "shs-money", "shs-prices", "shs-record", "shs-sales", "shs-count", "shs-qr", "shs-said", "shs-report", "shs-pass")
  page-title[What we kept]
  spread(
    kept-keys(),
    keep(title: "Our evidence", stack(spacing: 2.7mm, ..read-on.zip(where).map(((words, key)) => grid(columns: (auto, 1fr, auto), column-gutter: 0.6em, align: (left + horizon, left + horizon, right + horizon),
      box(width: 1.3em, height: 1.3em, radius: 0.22em, stroke: 1.1pt + edge, fill: white), words, text(size: 0.8em, weight: 600, fill: quiet, page-of("activities", key)))))),
    { ask[Our mentor's sentence about what they saw:]; lines(2) },
    { ask(lab("evidence", "Our sentence back to our mentor")); lines(2) })
}


// =====================================================================================================================
// The teaching guide: for the mentor. Most of it is the site's own mentor text, shown step by step with the pages of the
// two learner's books beside it. The parts that only the guide has are marked "only in the guide" below.
// =====================================================================================================================
// Lines that the site shows before anything is typed, or that speak of the page itself, which a book cannot say.
// Each must still be on the site, or the build stops.
#let ON-SCREEN = (
  meet: ("Nobody asked yet.",),
  prices: ("No prices yet.",),
  day: ("Fill in the counts after the sale.", "Then save your evidence as a file, before anyone closes this page."),
  explain: ("Nothing to compare yet.",),
)
// The site's blocks without those that a book lays out itself, here the rows to type in.
#let prune(blocks, drop) = blocks.filter(b => not drop(b)).map(b => if "b" in b { let c = b; c.insert("b", prune(b.b, drop)); c } else { b })
// A note that only the books have, beside the site's own words.
// One of the site's codes of five characters, set in the books' own letters, a little apart.
#let site-code(v) = box(text(weight: 600, tracking: 0.09em, v))
#let in-books(body) = block(width: 100%, above: 0.8em, below: 0.9em, inset: (x: 3mm, y: 2mm), radius: 1.4mm, fill: mentor-grey, [#text(weight: 700)[In the books.] #body])

// ---------- for the entry page (books/start-here.typ) ----------
// What a mentor gathers, as the guide lists it. A line marked book names a book. The entry page leaves those lines out,
// because it lists the books by their files.
#let NEEDS = (
  (x: [An adult who holds the money. A buyer who pays by PayNow pays that adult.], book: false),
  (x: [A place and a time, agreed with the person in charge of the place. In a school, ask the school leaders first.], book: false),
  (x: [Used things from a few sellers, each with their family's agreement.], book: false),
  (x: [For each learner, the Textbook to read and the Activities book to write in.], book: true),
  (x: [Slips of paper for receipts and for the sellers' codes, price stickers, and ten small cards for the buyers who answer.], book: false),
  (x: [A box with some change. The adult who lends it counts it with two learners before the first sale, and takes it back after the count.], book: false),
)
// Where this mission is in each book that a learner holds (see span-of in books/typeset/parts.typ).
#let SPANS = ((book: "textbook", first: "shs", last: "shs-keep"), (book: "activities", first: "shs-meet", last: "shs-kept"))

#let guide() = {
  need(m, "meet", ON-SCREEN.meet)
  need(m, "build-and-break", ON-SCREEN.prices, part: "Prices")
  need(m, "build-and-break", ON-SCREEN.day, part: "Sale day")
  need(m, "explain", ON-SCREEN.explain)
  let mc(title) = site-card(m, "mentor", title)
  // The cyber news pathway numbers its outcomes by grade. These books say Stage, so the guide names the outcome without its number.
  let cyber = nth(inside(mc("Lessons to draw on")), "ul", 1).i.map(i => plain(i.x)).find(x => x.starts-with("Cyber news pathway"))
  if cyber == none { panic(m.name + ": the site no longer names the cyber news pathway under Lessons to draw on") }
  let SKIP = ON-SCREEN.values().flatten() + (cyber,)
  let at-end = nth(inside(site-card(m, "start", "What you will have at the end")), "ul", 1).i.map(i => plain(i.x))
  let C = D.count
  let ten = F.cheats.ten.changes.first()
  chapter-mark(m.title)
  ref-mark("shs")
  // ---- the mission at a glance ----
  mentor-band(m.lede)
  grid(columns: (1fr, 1fr), column-gutter: 6mm,
    { block(above: 1.2em, below: 0.5em, titled(2, [What the team will have at the end], h-display(1.1em)[What the team will have at the end]))
      list(reword(at-end.at(0), "before you collected", "before the team collected"), ..at-end.slice(1))
      par[All of it is in each learner's Activities book.] },
    { block(above: 1.2em, below: 0.5em, titled(2, [You need], h-display(1.1em)[You need]))
      list(..NEEDS.map(n => n.x)) })
  g-head(mc("What this mission is for").title)
  site-table(m, nth(inside(mc("What this mission is for")), "table", 1), widths: (auto, 1fr))

  // ---- what the team makes, as it looks when it is done. Only in the guide. ----
  block(above: 1.6em, breakable: false, {
    block(below: 0.5em, titled(3, [What a finished record looks like], h-display(1.1em)[What a finished record looks like]))
    par[This is the record of the team in the Textbook, from #pages-of("textbook", "shs-sales", last: "shs-team-twist"). The sales are made up for the story. A team's own record will have other things and prices.]
    v(1mm)
    block(width: 100%, inset: (x: 4mm, y: 2mm), radius: R, stroke: 0.9pt + hair, fill: white, rec-table(D.lines, back: D.back, size: 0.95em, pad: 1.6mm))
    par[The last code is #D.back.code. The total is #D.end.all: #D.end.cash in cash, and #D.end.paynow by PayNow. Half of it, #D.end.shared, goes to the class library.]
  })

  // ---- the plan ----
  step-mark(none, none, "The plan")
  g-head[#g-mark(m, "plan")#mc("A plan for the hours").title]
  let plan = nth(inside(mc("A plan for the hours")), "table", 1)
  // The pages of the two learner's books for each row of the site's plan, in the same order. Only in the guide.
  let where = (("shs", "shs-meet"), ("shs-think", "shs-think"), ("shs-prices", "shs-prices"), ("shs-code", "shs-code"), ("shs-cheat", "shs-cheat"), ("shs-day", "shs-day"),
    ("shs-twist", "shs-twist"), ("shs-said", "shs-said"), ("shs-kings", "shs-kings"))
  if plan.rows.len() != where.len() + 1 { panic(m.name + ": the site's plan has a different number of sessions now. Match the pages in book.typ to it.") }
  block(breakable: false, {
    set text(size: 0.96em)
    table(columns: (auto, auto, auto, 1fr, auto, auto), stroke: none, inset: (x: 2.2mm, y: 1.6mm), align: (x, y) => if x >= 4 or x == 2 { center + top } else { left + top },
      fill: (x, y) => if y == 0 { soft } else { none },
      table.hline(stroke: 0.9pt + edge),
      ..plan.rows.first().map(c => text(weight: 600, say(m, c.x))), text(weight: 600)[Textbook], text(weight: 600)[Activities],
      table.hline(stroke: 0.9pt + edge),
      ..plan.rows.slice(1).zip(where).map(((row, w)) => (..row.map(c => say(m, c.x)), [p. #page-no("textbook", w.at(0))], [p. #page-no("activities", w.at(1))], table.hline(stroke: 0.5pt + hair))).flatten(),
      table.hline(stroke: 0.9pt + edge))
  })
  par[Each page number is where that session starts. After session 8, the team reads What I keep on #page-of("textbook", "shs-keep") of the Textbook, and fills in What we kept on #page-of("activities", "shs-kept") of the Activities book.]
  show-blocks(m, inside(mc("A plan for the hours")).filter(b => b.t == "p"), key: "mentor")
  par[On paper, session 4 takes longer than on the site, where the page works out each code. Give it part of an open hour, or let the site keep the record after the team has worked out six codes by hand.]
  par[Four pages of the Textbook are each about one idea: value on #page-of("textbook", "shs-value"), agreement on #page-of("textbook", "shs-agreement"), proof on #page-of("textbook", "shs-proof") and evidence on #page-of("textbook", "shs-evidence"). Read each one where it comes.]

  // ---- only in the guide: the two codes ----
  block(breakable: false, above: 1.6em, {
    g-head[The code in the books, and the code on the site]
    par[The site and the books keep the same kind of record: each line has a code that is made from that line and from the code before it. The two codes are not the same, so keep one record with one of them.]
    g-table(([], [On the site], [In the books]), (
      (text(weight: 600)[The code], [Five characters, such as #site-code(P.lines.first().site).], [Up to three digits, such as #P.lines.first().code.]),
      (text(weight: 600)[Who works it out], [The page.], [The learner, by hand. #HAND.start #HAND.each]),
      (text(weight: 600)[What it is made from], [The whole line: its number, the thing, the seller, the price and how it was paid.], [The price alone.]),
      (text(weight: 600)[How many codes there are], [#group(F.codes.site).], [#group(F.codes.hand).]),
      (text(weight: 600)[What it misses], [Nothing that a learner will find by hand.], [A change of exactly #ten.by, a few pairs of changes, and any change to the thing, the seller or how it was paid.]),
    ), (auto, 1fr, 1.25fr))
    par[The Textbook shows the first weak spot on #page-of("textbook", "shs-swap"), and says what still catches it: the total. The Solutions book works out all three. The hand code does not see who the seller is. So the keeper reads the seller's number aloud too, and each seller rings their own lines, as the site asks.]
    par[When a thing comes back, the learner takes its price away where they would add it. If the price is the larger number, they add #group(F.codes.hand) to the other number first. With the code #F.backLow.prev before it, a thing of #F.backLow.price that comes back gives #F.backLow.prev × 3 = #F.backLow.times. The price, #F.backLow.cents cents, is larger. So the sum is #group(F.backLow.times + F.codes.hand) #sym.minus #F.backLow.cents, and the code is #F.backLow.code.]
  })

  // ---- step by step ----
  block(breakable: false, above: 1.6em, {
    g-head[Step by step]
    par[Each step below is the mission's own page on the site, with the pages of the two books beside it. The site speaks to the learner, so “you” is the learner. Where the site has a tool, a square code opens it. A line that starts with a pencil is something that the learner answers in their own words. A line that starts with “In the books” is not on the site.]
  })
  // each step, with its first and last page in the Textbook and in the Activities book
  let steps = (
    ("meet", "shs", "shs-middle", "shs-meet", "shs-sort"), ("think-first", "shs-think", "shs-value", "shs-think", "shs-think"),
    ("three-ways", "shs-ways", "shs-agreement", "shs-ways", "shs-money"), ("build-and-break", "shs-prices", "shs-own", "shs-prices", "shs-count"),
    ("twist", "shs-twist", "shs-team-twist", "shs-twist", "shs-twist"), ("explain", "shs-said", "shs-report", "shs-said", "shs-pass"))
  // the same for each part of Step 4
  let parts = (
    "Prices": ("shs-prices", "shs-poster", "shs-prices", "shs-poster"), "Record": ("shs-code", "shs-record", "shs-code", "shs-record"),
    "Cheat": ("shs-cheat", "shs-limit", "shs-cheat", "shs-limit"), "Sale day": ("shs-day", "shs-own", "shs-day", "shs-count"))
  // What the books do where the site has a card. Only in the guide.
  let beside = (
    "Ten buyers": [The ten rows are on #page-of("activities", "shs-buyers") of the Activities book. The site counts the answers and gives the middle price. The learner finds the middle by hand on #page-of("activities", "shs-sort"), after three lists for practice.],
    "Things for sale": [On the site, the team types each thing, its seller's number and its price. In the books, the list is on #page-of("activities", "shs-prices") of the Activities book, with room for 14 things.],
    "How the record checks itself": [The learner works out a code of up to three digits by hand. The rule is on #page-of("textbook", "shs-code") of the Textbook, and the section above says how it differs from the site's code.],
    "The practice record": [The team rehearses on #page-of("activities", "shs-record") of the Activities book: one page holds the keeper's record and a seller's paper. A thing that comes back gets a new line there too.],
    "Change a price quietly": [On the site, one button changes a price and another makes two changes that cancel. In the Activities book the learner makes both by hand, on #page-of("activities", "shs-cheat"). The Textbook's two examples are on #pages-of("textbook", "shs-cheat", last: "shs-cancel").],
    "The sale record": [On paper, the keeper writes the record on #page-of("activities", "shs-sales") of the Activities book. Each seller needs a slip of paper for the receipt numbers, the sellers, the prices and the codes.],
    "Count up": [In the Textbook, Adi's mother lends #C.start of change, on #page-of("textbook", "shs-change"). The count takes it away, and then finds #C.extra too much and one thing gone, on #pages-of("textbook", "shs-count", last: "shs-own"). A learner had sold a thing while the keeper was away, and says so. If your team's numbers match, ask how they would know that no sale was missed.],
  )
  let drop(b) = b.t == "ol" and b.at("k", default: "") == "lrows"
  // a short card whose ticks belong together stays on one page
  let together = ("Report to every seller",)
  let shown(blocks, key) = for x in prune(blocks, drop) {
    let it = show-blocks(m, (x,), key: key, skip: SKIP)
    if x.t == "card" and x.title in together { block(breakable: false, width: 100%, it) } else { it }
    if x.t == "card" and x.title in beside { in-books(beside.at(x.title)) }
  }
  for (key, t, t-last, a, a-last) in steps {
    g-step(key)
    pages-line(pages-of("textbook", t, last: t-last), pages-of("activities", a, last: a-last))
    if key == "twist" {
      mentor(title: "Keep the twist a secret")[The learner's books name no twist before Step 5. The Textbook stops on #page-of("textbook", "shs-twist"), and tells the twist that its team was given on #page-of("textbook", "shs-team-twist"). The Activities book names none at all. So give the twist yourself, and open #page-of("textbook", "shs-team-twist") together afterwards.]
      show-blocks(m, inside(mc("The twist")), key: "mentor")
      par[The first twist can be given after the sale, as in the Textbook. The second can only be given while the sale is running. The third is a rehearsal, so give it before the day.]
      block(above: 1.2em, below: 0.5em, sticky: true, text(size: 0.86em, weight: 700, tracking: 0.05em, fill: quiet, upper[What the learner sees]))
    }
    for b in view(m, key).filter(b => b.t != "stephead") {
      if b.t == "parts" {
        for part in b.parts {
          let w = parts.at(part.name)
          block(above: 1.2em, below: 0.5em, sticky: true, text(size: 0.86em, weight: 700, tracking: 0.05em, fill: quiet, upper[Part: #part.name]))
          pages-line(pages-of("textbook", w.at(0), last: w.at(1)), pages-of("activities", w.at(2), last: w.at(3)))
          shown(part.b, key)
        }
      } else { shown((b,), key) }
    }
  }

  // ---- what the learner keeps, and what you look for ----
  step-mark(none, none, "After the six steps")
  g-head[What the team keeps]
  pages-line(page-of("textbook", "shs-keep"), page-of("activities", "shs-kept"))
  par[On the site, the record of the mission stays in the team's own browser. In the Activities book, each learner ticks these when they are done, or draws a line in the box of work that you left out of your plan:]
  list(..all-blocks(view(m, "evidence")).find(b => b.t == "marks").items.map(x => x.replace(regex(" \\(\\d+ of \\d+\\)$"), "")))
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
  block(sticky: true)[Listen for these. Answer with a question, so that the learner does the thinking.]
  g-table(([A learner may say], [What may be behind it], [Ask back], [Textbook]), (
    ([“It cost #F.first.new new, so #F.first.price is cheap.”], [The learner sets a price from what the thing cost, and not from what a buyer will pay.], [“What did your ten buyers say? Who decides whether a price is right?”], page-of("textbook", "shs-value")),
    ([“#cap(num-word(B.yes)) said yes, so #num-word(B.yes) will buy.”], [Saying and doing are taken to be the same.], [“What does it cost a person to say yes? What does it cost them to come and buy?”], page-of("textbook", "shs-evidence")),
    ([“We trust our keeper, so we do not need codes.”], [Trust in a friend is taken for proof.], [“How would a seller who does not know the keeper be sure?”], page-of("textbook", "shs-proof")),
    ([“The total is the same, so nothing was changed.”], [Two changes can cancel.], [“Whose money moved? Who would notice?”], page-of("textbook", "shs-cancel")),
    ([“All the codes match, so nothing is missing.”], [A matching code is taken to show that every sale was written down.], [“What would the codes look like if a sale was never written down?”], page-of("textbook", "shs-limit")),
    ([“We made #C.box!”], [The change from the start is counted as money from the sale.], [“Whose money was in the box before the first buyer came?”], page-of("textbook", "shs-change")),
    ([“We are #C.extra over. Let us add a line to make it match.”], [The team wants the numbers to match more than it wants to know what happened.], [“What do you know happened, and what do you only guess?” A line goes in only for a sale that someone can vouch for.], page-of("textbook", "shs-count")),
    ([“She showed me the payment on her phone, so she has paid.”], [A screen on the buyer's phone is taken as proof.], [“Whose record shows that the money arrived?”], page-of("textbook", "shs-day")),
    ([“Let us make it cheaper for my friend.”], [A kindness to one buyer is unfair to the others.], [“What did your poster promise every buyer?”], page-of("textbook", "shs-fair")),
    ([“The AI wrote the poster, so it is right.”], [A tool's draft is trusted without a check.], [“Which facts in it can you check against your own list?”], page-of("textbook", "shs-poster")),
    ([“Buyers paid less than they said.”], [Two groups are taken for one: the people who answered, and the things that were sold.], [“Who named the #B.mid? Which things make the #A.midPaid? Are they the same people?”], page-of("textbook", "shs-evidence")),
  ), (0.95fr, 1.05fr, 1.3fr, auto))

  // ---- only in the guide: less, and more ----
  block(breakable: false, above: 1.6em, {
    g-head[For a learner who needs less, or more]
    g-table(([The learner], [What to change]), (
      ([Needs less], [Work out the first three codes together, with #page-of("textbook", "shs-code") of the Textbook. Then let the site keep the record and work out the rest. The plan above says what to keep with about half the hours.]),
      ([Needs more], [The hand code is made from the price alone. Ask what a keeper could change in a line that no code would show. Then let the team make a better rule, and try to break it. The Solutions book has three weak spots of the hand code.]),
      ([Is older, and starts here], [Stages are not ages. An older learner can let the site keep the record, and spend the time on the QR payment: which records change, who keeps each one, and what a bank does that the team's record cannot.]),
    ), (auto, 1fr))
  })

  // ---- only in the guide: the open hours ----
  g-head[Another market, for the open hours]
  pages-line(pages-of("textbook", "shs-kings", last: "shs-give"), pages-of("activities", "shs-kings", last: "shs-give"))
  par[The plan leaves #plain(plan.rows.last().at(2).x) hours open. The site suggests this for them: #plain(plan.rows.last().at(3).x) The books add one more choice.]
  par[In the Textbook, Fenna shows the class her photos of King's Day in the Netherlands. It is held on 27 April, the birthday of King Willem-Alexander, or on the Saturday before when that is a Sunday. On that day people sell second-hand things in streets and parks, and children sell toys and clothes that they have outgrown. In Amsterdam, one park is kept for children's stalls.]
  par[The class holds the two markets side by side. On Fenna's blanket a buyer may bargain, no record is kept, and she keeps what she sells. At the class sale there is one marked price for everyone, a record with codes, and money that is shared as agreed. Wen and Adi then show Fenna Share-A-Textbook, a project in Singapore that has passed used textbooks on, free, since 1983.]
  par[Neither market is the fairer one. Each is fair because the people who take part know its rules before they start. Fenna speaks for herself and her town, and says that her cousin never bargains. Keep to that when you teach it: one family's custom is not a whole country's.]
  par[In the Activities book, each learner then asks someone older, at home or in their block, about a market that they knew. A market from a learner's own family is the better choice for your group. Ask the same four things of each one: how prices are set, what record is kept, where the money goes, and who knows the rules.]
  par(text(size: 0.92em, fill: quiet)[The facts about King's Day are from the Dutch government's page on the holiday, from the pages of I amsterdam and of the city of Utrecht, from a press release of the Dutch Chamber of Commerce (14 April 2026) and from Rabobank's page for parents. Those about Share-A-Textbook are from FairPrice Group's page and from an article by the union HSEU (28 November 2025). They were checked on 30 December 2026.])

  // ---- the rest of the site's mentor notes ----
  for title in ("With no devices", "Safety and permission", "Lessons to draw on", "Why it is built this way") {
    let c = mc(title)
    // These notes follow the six steps and belong to no section before them, so each is a section of its own in the bookmarks.
    block(above: 1.3em, below: 0.5em, sticky: true, titled(2, c.title, h-display(1.2em, [#if title == "Safety and permission" { g-mark(m, "safety") }#c.title])))
    show-blocks(m, inside(c), key: "mentor", skip: SKIP)
    if title == "With no devices" { par[The books already do this. The rule is on #page-of("textbook", "shs-code") of the Textbook, and the record is on #page-of("activities", "shs-sales") of the Activities book.] }
    if title == "Safety and permission" { list[The Activities book asks for seller numbers. It never asks for the name, the phone number or the bank details of a seller or a buyer. The only names in it are those of the learner's own team. Where a learner asks someone at home about a market, they write who the person is to them, and not a name.] }
    if title == "Lessons to draw on" { list[#cyber.replace(regex("the Grade \\d+ outcome"), "the outcome")] }
  }
}
