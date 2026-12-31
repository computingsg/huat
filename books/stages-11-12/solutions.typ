// HUAT, Stages 11 and 12, the circle named The world: the solutions book, for the mentor.
// It is sent to mentors on request, so its pages are not in the public repository: each mission's answers are in
// books/private/<mission>.typ. Without that folder, books/tools/build.py skips this book.
// From Stage 7 the learner's textbooks go by area (books/areas), so this book names pages of those. Build it with:
// python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/harvest-now-decrypt-later/book.typ" as hn
#import "/books/private/harvest-now-decrypt-later.typ" as hn-answers
#show: book.with(kind: "solutions", circle: 6)

#cover("solutions", 6, note: [Mission: Harvest now, decrypt later])
#imprint("solutions", 6, code: true, lines: (
  [For the mentor: a teacher, a parent or a volunteer in a community group. It goes with the Teaching guide, with the learner's Activities book for Stages 11 and 12, and with the textbook of each area that a mission uses.],
  [This book holds one mission: Harvest now, decrypt later, for Stage 11. Its page on the site is #link(hn.m.address)[#hn.m.address.replace("https://", "")].],
  [This book is sent to mentors on request. Please keep it with mentors, and do not post it where learners can find it.],
))
#counter(page).update(1)

// ---------- How to use this book ----------
#page-title(above: [Start here], level: 1)[How to use this book]
The Teaching guide tells you how to run a mission. This book gives the answers, and says what to listen for where a question has no single answer.

#sub-title[Three kinds of answer]
#g-table(([The question has], [What this book gives], [For example]), (
  ([One right answer], [The answer, and the working.], [The two primes of a key, from the period of its powers.]),
  ([The learner's own answer], [A check that holds for any learner's page.], [What each line of a dated plan must have.]),
  ([No single answer], [What to listen for.], [“Why this way, and why not the others?”]),
), (auto, 1fr, 1fr))

#sub-title[Worked examples]
From Stage 7 the learner tries first in the Activities book, and then reads what Wen and Adi found in the textbook of an area. This book shows what they found again in frames headed “In the Activities book” or “In the Cybersecurity textbook”, with the working behind the numbers. The numbers are worked out by the same sums that the mission's page on the site uses, so the site and the books agree.

#sub-title[Five levels of trust]
Each mission gives evidence for one thing that a learner can be trusted to do. You judge it on five levels.
#v(1mm)
#{
  let pick = all-blocks(view(hn.m, "mentor")).find(b => b.t == "pick")
  levels(pick.options)
}
#v(1mm)
A level is a permission. You grant it on the evidence, and you can take it back. For each mission, this book shows what each level may sound like. Those sample sentences are made up to show a level. They are not learners' words.

#sub-title[Mebi's questions]
Mebi, the mascot, asks questions in the textbooks and never tells the answer. Each mission's pages list those questions, with what to listen for.
#pagebreak()

#hn-answers.solutions()
