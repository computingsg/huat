// HUAT, Stages 3 and 4, the circle named Family and friends: the teaching guide, for the mentor.
// Each mission brings its own pages from <mission>/book.typ. Build it with: python3 books/tools/build.py stages-3-4
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/roll-a-passphrase/book.typ" as rap
#show: book.with(kind: "guide", circle: 2)

#cover("guide", 2, note: [Mission: Roll a passphrase])
#imprint("guide", 2, lines: (
  [For the mentor: a teacher, a parent or a volunteer in a community group. It goes with the Textbook, which the learner reads with you, and the Activities book, which the learner writes in.],
  [This book holds one mission: Roll a passphrase, for Stage 4. Its page on the site is #link(rap.m.address)[#rap.m.address.replace("https://", "")].],
))
#counter(page).update(1)

// ---------- How the books work ----------
#page-title(above: [Start here], level: 1)[How the books work]
A mission is a project for a real person. It takes a few weeks, and joins two or more of six areas: informatics, AI, cybersecurity, Web3, quantum and financial literacy. Two questions run through every mission. Can I trust it, and can others trust me? What good will I do with it?

#sub-title[Four books, one mission]
#rap.g-table(([Book], [Who holds it], [What it has for each mission]), (
  ([Textbook], [The learner, with you], [The story of Wen and Adi, the ideas with worked examples, and what to keep.]),
  ([Activities book], [The learner, who writes in it], [A page for each step, and a page of evidence. Every page runs with no screen.]),
  ([Teaching guide], [You], [The plan, each step with its pages, the twist, what to look for, and what a learner may say.]),
  ([Solutions book], [You, on request], [The answers, and what good evidence looks like at each of five levels of trust.]),
), (auto, auto, 1fr))

#sub-title[Six steps]
#grid(columns: (1fr, 1fr), column-gutter: 6mm, row-gutter: 2.6mm, ..rap.m.steps.map(s => grid(columns: (auto, 1fr), column-gutter: 2.6mm, align: (left + top, left + top),
  context box(width: 8mm, height: 8mm, radius: 50%, fill: cc(), stroke: 0.9pt + edge, align(center + horizon, step-icon(s.key, size: 4.6mm, colour: edge))),
  [#text(weight: 700)[#s.n. #s.name] \ #(([Find the person the work is for, and ask what they need.], [Try it alone, before any help or any tool.], [Sketch three ways to do it. Then choose one.], [Make it, test it, and try to break it.], [Something changes, and the plan has to change too.], [Say it aloud, hand it on, and name what to make better next.]).at(s.n - 1))])))

#sub-title[What the shapes mean]
Each kind of block has its own shape, so a page still reads when it is printed in black and white.
#v(1mm)
#set block(spacing: 0.7em)
#grid(columns: (1fr, 1fr), column-gutter: 5mm, row-gutter: 2.2mm,
  think(title: "Think first")[A dashed edge. The learner tries alone.],
  build(title: "Build and break")[A bar at the side. The learner makes and tests.],
  twist(title: "The twist")[A folded corner. Something changes.],
  explain(title: "Explain and pass on")[A speech bubble. The learner says it aloud.],
  keep(title: "What I keep")[A shadow. What stays after the mission.],
  mentor(title: "For the mentor")[A double edge on grey. Notes for you.],
  done[Done. Filled green, with a tick.],
  not-yet[Not yet. Hollow, with a dashed edge and an arrow.])

#sub-title[Stages, not ages]
There are twelve stages, in six circles of two. The ages are a guide. A learner starts at the stage that fits what they can already do, and moves on when their work shows that they are ready. The hours are a guide too.
#pagebreak()

#rap.guide()
