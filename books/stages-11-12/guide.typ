// HUAT, Stages 11 and 12, the circle named The world: the teaching guide, for the mentor.
// From Stage 7 the learner's textbooks go by area (books/areas), and this guide says which pages of them go with each step.
// Each mission brings its own pages from <mission>/book.typ. Build it with: python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/harvest-now-decrypt-later/book.typ" as hn
#show: book.with(kind: "guide", circle: 6)

#cover("guide", 6, note: [Mission: Harvest now, decrypt later])
#imprint("guide", 6, code: true, lines: (
  [For the mentor: a teacher, a parent or a volunteer in a community group. It goes with the learner's Activities book for Stages 11 and 12, and with the textbook of each area that a mission uses.],
  [This book holds one mission: Harvest now, decrypt later, for Stage 11. Its page on the site is #link(hn.m.address)[#hn.m.address.replace("https://", "")].],
))
#counter(page).update(1)

// ---------- How the books work ----------
#page-title(above: [Start here], level: 1)[How the books work]
A mission is a project for real people. It takes a few weeks, and joins two or more of six areas: informatics, AI, cybersecurity, Web3, quantum and financial literacy. Two questions run through every mission. Can I trust it, and can others trust me? What good will I do with it?

#sub-title[From Stage 7: try first, read after]
Up to Stage 6, one Textbook holds every area. From Stage 7, each area has a textbook of its own, which runs from Stage 7 to Stage 12 in three parts. A learner who starts late can begin at Part 1 of one area.

The Activities book still goes by circle, and it now comes first. The learner tries a thing there, and reads about it afterwards in the textbook of its area.
#v(1mm)
#g-table(([Book], [Who holds it], [What it has for each mission]), (
  ([Activities book, for two stages], [Each learner, who writes in it], [A page for each step, the story of Wen and Adi, and a page of evidence. Every page runs with no screen.]),
  ([A textbook for each area, for Stages 7 to 12], [The learners, who can share copies], [A chapter for each mission that uses the area: what Wen and Adi found, the ideas with their names, and questions from Mebi.]),
  ([Teaching guide, for two stages], [You], [The plan, each step with its pages, the twist, what to look for, and what a learner may say.]),
  ([Solutions book, for two stages], [You, on request], [The answers, and what good evidence looks like at each of five levels of trust.]),
), (1fr, 0.85fr, 1.9fr))

#sub-title[One home for each idea]
Nine ideas come back at every stage: steps, models, learning, evidence, adversaries, proof, agreement, chance and value. Each thing that the books teach about one of them has one home, which is a page of one book. A later page that needs it does not teach it again. It shows a box headed “You have met this”, with one sentence and the place of the home, and then asks a question that builds on it. Where the home is a lesson on another site, such as G0 Computing, the box says “You may have met this”.

#sub-title[Six steps]
#grid(columns: (1fr, 1fr), column-gutter: 6mm, row-gutter: 2.6mm, ..hn.m.steps.map(s => grid(columns: (auto, 1fr), column-gutter: 2.6mm, align: (left + top, left + top),
  context box(width: 8mm, height: 8mm, radius: 50%, fill: cc(), stroke: 0.9pt + edge, align(center + horizon, step-icon(s.key, size: 4.6mm, colour: edge))),
  [#text(weight: 700)[#s.n. #s.name] \ #(([Find the people the work is for, and ask what they need.], [Try it alone, before any help or any tool.], [Look at three ways to do it. Then choose one.], [Make it, test it, and try to break it.], [Something changes, and the plan has to change too.], [Say it aloud, hand it on, and name what to make better next.]).at(s.n - 1))])))

#sub-title[What the shapes mean]
Each kind of block has its own shape, so a page still reads when it is printed in black and white.
#v(1mm)
#{
  set block(spacing: 0.7em)
  grid(columns: (1fr, 1fr), column-gutter: 5mm, row-gutter: 2.2mm,
    think(title: "Think first")[A dashed edge. The learner tries alone.],
    build(title: "Build and break")[A bar at the side. The learner makes and tests.],
    twist(title: "The twist")[A folded corner. Something changes.],
    explain(title: "Explain and pass on")[A speech bubble. The learner says it aloud.],
    keep(title: "What I keep")[A shadow. What stays after the mission.],
    mentor(title: "For the mentor")[A double edge on grey. Notes for you.],
    done[Done. Filled green, with a tick.],
    not-yet[Not yet. Hollow, with a dashed edge and an arrow.])
}
#v(2mm)
Two more shapes join these from Stage 7. In the Activities book, a dashed box at the foot of a page names the textbook pages to read after the learner has tried:
#v(1mm)
#read-after("Quantum", "h11-qua", last: "h11-nothing")
#v(1mm)
In a textbook, an arrow at the foot of a page sends the learner back to their own work in the Activities book.

#sub-title[Stages, not ages]
There are twelve stages, in six circles of two. The ages are a guide. A learner starts at the stage that fits what they can already do, and moves on when their work shows that they are ready. The hours are a guide too.
#pagebreak()

#hn.guide()
