// What the trial pack says for this mission alone. books/typeset/trial.typ lays the pack out. It takes the plan, the
// twists, the level and the list of evidence from the mission's own page, so none of them is written again here.
#let TRIAL = (
  key: "shs",              // the mark of the mission's first page in the Teaching guide
  kept: "shs-kept",        // the mark of What we kept, in the Activities book
  small: [Start small: one team of three to five. With two teams, the teams can swap records in session 5. A class can come later.],
  // the parts of the mission, in a learner's words, for the learner's sheet
  parts: ([Asking ten buyers], [Setting prices], [Writing the poster], [Keeping the record], [Trying to cheat the record], [Sale day], [Counting the money], [The QR payment], [The report to sellers]),
  chapters: (),
  // What the mission's shorter plan does to the list of what is kept, by the first words of a line: out is work that it
  // leaves out, and less is work that it cuts down, with what it asks for. The report's page marks these lines.
  short: (out: ("The answer about one QR payment",), less: (("The practice record,", [one way to cheat it, and no swap]),)),
  // Two made-up records, the same for every mentor. Each is the evidence of one made-up learner, with no level given.
  // Neither repeats the twist of the story in the books, which is the toy that comes back. In the second, the learner adds no
  // line for a cause that nobody saw: the books say that no line is made up to close a gap.
  records: (
    [The team sold 31 of its 34 things, and the cash matched the record to the cent. This learner kept the record. A seller asked how anyone could check line 7. The learner said: “The page does that.” With you beside them, the learner wrote one line on paper and worked out its code. The learner could not say what happens to the later codes when a price is changed.],
    [The cash was \$2.00 short of the record. The learner told the adult who held the money before anyone asked, and two of the team counted again. Then the learner checked every code with a seller, and all of them matched. With no prompt, the learner said: “The record is right, so the cash is wrong. I may have given too much change for the \$3.00 book, but nobody saw it, so I cannot be sure. I added no line. Under the count I wrote that the cash is \$2.00 short, and what I think happened.” Nine of the team's 34 things were not sold.],
  ),
)
