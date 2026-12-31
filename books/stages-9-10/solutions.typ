// HUAT, Stages 9 and 10, the circle named Singapore: the solutions book, for the mentor.
// It is sent to mentors on request, so its pages are not in the public repository: each mission's answers are in
// books/private/<mission>.typ. Without that folder, books/tools/build.py skips this book.
// From Stage 7 the learner's textbooks go by area (books/areas), so this book names pages of those. Build it with:
// python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/a-draw-anyone-can-check/book.typ" as dc
#import "/books/private/a-draw-anyone-can-check.typ" as dc-answers
#show: book.with(kind: "solutions", circle: 5)

#cover("solutions", 5, note: [Mission: A draw anyone can check])
#imprint("solutions", 5, code: true, lines: (
  [For the mentor: a teacher, a parent or a volunteer in a community group. It goes with the Teaching guide, with the learner's Activities book for Stages 9 and 10, and with the textbook of each area that a mission uses.],
  [This book holds one mission: A draw anyone can check, for Stage 9. Its page on the site is #link(dc.m.address)[#dc.m.address.replace("https://", "")].],
  [This book is sent to mentors on request. Please keep it with mentors, and do not post it where learners can find it.],
))
#counter(page).update(1)

// ---------- How to use this book ----------
#page-title(above: [Start here], level: 1)[How to use this book]
The Teaching guide tells you how to run a mission. This book gives the answers, and says what to listen for where a question has no single answer.

#sub-title[Three kinds of answer]
#g-table(([The question has], [What this book gives], [For example]), (
  ([One right answer], [The answer, and the working.], [The chance that two friends both get a place.]),
  ([The learner's own answer], [A check that holds for any learner's page.], [Where a count of ten deals usually lands.]),
  ([No single answer], [What to listen for.], [“Why this way, and why not the others?”]),
), (auto, 1fr, 1fr))

#sub-title[Worked examples]
From Stage 7 the learner tries first in the Activities book, and then reads what Wen and Adi found in the textbook of an area. This book shows their numbers again in frames headed “In the Quantum textbook” or “In the Activities book”, with the working behind them. The numbers are worked out by the same sums that the mission's page on the site uses, so the site and the books agree.

#sub-title[Five levels of trust]
Each mission gives evidence for one thing that a learner can be trusted to do. You judge it on five levels.
#v(1mm)
#{
  let pick = all-blocks(view(dc.m, "mentor")).find(b => b.t == "pick")
  levels(pick.options)
}
#v(1mm)
A level is a permission. You grant it on the evidence, and you can take it back. For each mission, this book shows what each level may sound like. Those sample sentences are made up to show a level. They are not learners' words.

#sub-title[Mebi's questions]
Mebi, the mascot, asks questions in the textbooks and never tells the answer. Each mission's pages list those questions, with what to listen for.
#pagebreak()

#dc-answers.solutions()
