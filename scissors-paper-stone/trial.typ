// What the trial pack says for this mission alone. books/typeset/trial.typ lays the pack out. It takes the plan, the level
// and the list of evidence from the mission's own page, so none of them is written again here.
#let TRIAL = (
  key: "sps",              // the mark of the mission's first page in the Teaching guide
  kept: "sps-kept",        // the mark of What we kept, in the Activities book
  small: [Start small: one child and a partner, or two pairs. A class can come later.],
  // the parts of the mission, in a learner's words, for the learner's sheet
  parts: ([Playing the game], [Guessing with no help], [Making the tally], [Making the chart], [Testing the chart], [A new partner], [The die], [Telling someone how I know]),
  chapters: (),
  // What the mission's shorter plan does to the list of what is kept, by the first words of a line: out is work that it
  // leaves out, and less is work that it cuts down, with what it asks for. The report's page marks these lines.
  short: (out: (), less: (("The chart, shown to the partner", [shown to the partner, and no new partner]), ("What the die did", [one tally of the die, and not two]))),
  // Two made-up records, the same for every mentor. Each is the evidence of one made-up child, with no level given.
  records: (
    [The chart was right 7 times out of 10, the best score in the group. You asked: “Why did you guess paper?” The child said: “Because paper is the best move.” With your finger on the tally, the child finished the sentence “I know that … because I counted …”. After the die, the child said: “The die likes stone. I will win next time.”],
    [The chart was right 2 times out of 10 with a new partner. With no sentence starter, the child said: “I made this chart from my first partner's throws. I counted 9 papers out of 20. I have not counted my new partner yet, so I was only guessing.” After the die, the child said: “I counted two times, and the favourite moved. I cannot guess a die.”],
  ),
)
