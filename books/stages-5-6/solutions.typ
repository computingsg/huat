// HUAT, Stages 5 and 6, the circle named My school: the solutions book, for the mentor.
// It is sent to mentors on request, so its pages are not in the public repository: each mission's answers are in
// books/private/<mission>.typ. Without that folder, books/tools/build.py skips this book.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/second-hand-sale/book.typ" as shs
#import "/books/private/second-hand-sale.typ" as shs-answers
#show: book.with(kind: "solutions", circle: 3)

#cover("solutions", 3, note: [Mission: The second-hand sale])
#imprint("solutions", 3, lines: (
  [For the mentor: a teacher, a parent or a volunteer in a community group. It goes with the Teaching guide, and with the learner's Textbook and Activities book.],
  [This book holds one mission: The second-hand sale, for Stage 5. Its page on the site is #link(shs.m.address)[#shs.m.address.replace("https://", "")].],
  [This book is sent to mentors on request. Please keep it with mentors, and do not post it where learners can find it.],
))
#counter(page).update(1)

// ---------- How to use this book ----------
#page-title(above: [Start here], level: 1)[How to use this book]
The Teaching guide tells you how to run a mission. This book gives the answers, and says what to listen for where a question has no single answer.

#sub-title[Three kinds of answer]
#shs.g-table(([The question has], [What this book gives], [For example]), (
  ([One right answer], [The answer, and where it comes from.], [The code of a line of the record.]),
  ([The team's own answer], [A check that holds for any team's paper.], [The cash and the PayNow of a record add up to its total.]),
  ([No single answer], [What to listen for.], [“Who was helped, and how do you know?”]),
), (auto, 1fr, 1fr))

#sub-title[Worked examples]
Each worked example in the Textbook is shown again here with its numbers, in a frame headed “In the Textbook”. The numbers are worked out by the same sums that the mission's page on the site uses, so the site and the four books agree.

#sub-title[Five levels of trust]
Each mission gives evidence for one thing that a learner can be trusted to do. You judge it on five levels.
#v(1mm)
#{
  let pick = all-blocks(view(shs.m, "mentor")).find(b => b.t == "pick")
  levels(pick.options)
}
#v(1mm)
A level is a permission. You grant it on the evidence, and you can take it back. For each mission, this book shows what each level may sound like. Those sample sentences are made up to show a level. They are not learners' words.

#sub-title[Mebi's questions]
Mebi, the mascot, asks questions in the Textbook and never tells the answer. Each mission's pages list those questions, with what to listen for.
#pagebreak()

#shs-answers.solutions()
