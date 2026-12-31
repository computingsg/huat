// HUAT, Stages 3 and 4, the circle named Family and friends: the solutions book, for the mentor.
// It is sent to mentors on request, so its pages are not in the public repository: each mission's answers are in
// books/private/<mission>.typ. Without that folder, books/tools/build.py skips this book.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/roll-a-passphrase/book.typ" as rap
#import "/books/private/roll-a-passphrase.typ" as rap-answers
#show: book.with(kind: "solutions", circle: 2)

#cover("solutions", 2, note: [Mission: Roll a passphrase])
#imprint("solutions", 2, lines: (
  [For the mentor: a teacher, a parent or a volunteer in a community group. It goes with the Teaching guide, and with the learner's Textbook and Activities book.],
  [This book holds one mission: Roll a passphrase, for Stage 4. Its page on the site is #link(rap.m.address)[#rap.m.address.replace("https://", "")].],
  [This book is sent to mentors on request. Please keep it with mentors, and do not post it where learners can find it.],
))
#counter(page).update(1)

// ---------- How to use this book ----------
#page-title(above: [Start here], level: 1)[How to use this book]
The Teaching guide tells you how to run a mission. This book gives the answers, and says what to listen for where a question has no single answer.

#sub-title[Three kinds of answer]
#rap.g-table(([The question has], [What this book gives], [For example]), (
  ([One right answer], [The answer, and where it comes from.], [How many passphrases of two words the chart can make.]),
  ([The learner's own answer], [A check that holds for any learner's paper.], [The six counts of a list of twenty add up to 20.]),
  ([No single answer], [What to listen for.], [“What gave it away?”]),
), (auto, 1fr, 1fr))

#sub-title[Worked examples]
Each worked example in the Textbook is shown again here with its numbers, in a frame headed “In the Textbook”. The numbers are worked out by the same sums that the mission's page on the site uses, so the site and the four books agree.

#sub-title[Five levels of trust]
Each mission gives evidence for one thing that a learner can be trusted to do. You judge it on five levels.
#v(1mm)
#{
  let pick = all-blocks(view(rap.m, "mentor")).find(b => b.t == "pick")
  levels(pick.options)
}
#v(1mm)
A level is a permission. You grant it on the evidence, and you can take it back. For each mission, this book shows what each level may sound like. Those sample sentences are made up to show a level. They are not learners' words.

#sub-title[Mebi's questions]
Mebi, the mascot, asks questions in the Textbook and never tells the answer. Each mission's pages list those questions, with what to listen for.
#pagebreak()

#rap-answers.solutions()
