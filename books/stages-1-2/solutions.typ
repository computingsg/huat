// HUAT, Stages 1 and 2, the circle named Me: the solutions book, for the mentor.
// It is sent to mentors on request, so its pages are not in the public repository: each mission's answers are in
// books/private/<mission>.typ. Without that folder, books/tools/build.py skips this book.
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/scissors-paper-stone/book.typ" as sps
#import "/books/private/scissors-paper-stone.typ" as sps-answers
#show: book.with(kind: "solutions", circle: 1)

#cover("solutions", 1, note: [Mission: Scissors paper stone])
#imprint("solutions", 1, lines: (
  [For the mentor: a teacher, a parent or a volunteer in a community group. It goes with the Teaching guide, and with the learner's Textbook and Activities book.],
  [This book holds one mission: Scissors paper stone, for Stage 1. Its page on the site is #link(sps.m.address)[#sps.m.address.replace("https://", "")].],
  [This book is sent to mentors on request. Please keep it with mentors, and do not post it where learners can find it.],
))
#counter(page).update(1)

// ---------- How to use this book ----------
#page-title(above: [Start here])[How to use this book]
The Teaching guide tells you how to run a mission. This book gives the answers, and says what to listen for where a question has no single answer.

#sub-title[Three kinds of answer]
#sps.g-table(([The question has], [What this book gives], [For example]), (
  ([One right answer], [The answer, and where it comes from.], [How many marks a chart of 20 throws has.]),
  ([The child's own answer], [A check that holds for any child's paper.], [The three numbers of a tally add up to 20.]),
  ([No single answer], [What to listen for.], [“How did I choose my guesses?”]),
), (auto, 1fr, 1fr))

#sub-title[Worked examples]
Each worked example in the Textbook is shown again here with its numbers, in a frame headed “In the Textbook”. The numbers are worked out by the same sums that the mission's page on the site uses, so the site and the four books agree.

#sub-title[Five levels of trust]
Each mission gives evidence for one thing that a learner can be trusted to do. You judge it on five levels.
#v(1mm)
#{
  let pick = all-blocks(view(sps.m, "mentor")).find(b => b.t == "pick")
  grid(columns: (1fr,) * pick.options.len(), column-gutter: 1.6mm, ..pick.options.map(o => block(width: 100%, height: 19mm, inset: 2mm, radius: 1.4mm, stroke: 0.8pt + muted, fill: mentor-grey, {
    let (n, words) = o.split(": ")
    text(size: 0.92em)[#text(weight: 700, n) #linebreak() #words]
  })))
}
#v(1mm)
A level is a permission. You grant it on the evidence, and you can take it back. For each mission, this book shows what each level may sound like. Those sample sentences are made up to show a level. They are not learners' words.

#sub-title[Mebi's questions]
Mebi, the mascot, asks questions in the Textbook and never tells the answer. Each mission's pages list those questions, with what to listen for.
#pagebreak()

#sps-answers.solutions()
