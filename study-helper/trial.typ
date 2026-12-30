// What the trial pack says for this mission alone. books/typeset/trial.typ lays the pack out. It takes the plan, the
// twists, the level and the list of evidence from the mission's own page, so none of them is written again here.
#let TRIAL = (
  key: "sh",               // the mark of the mission's first page in the Teaching guide
  kept: "sh-kept",         // the mark of What I kept, in the Activities book
  small: [Start small: two to four learners, so that each has a classmate to interview and to swap helpers with. A class can come later.],
  // the parts of the mission, in a learner's words, for the learner's sheet
  parts: ([Interviewing a classmate], [My first attempt, alone], [Building the helper], [Marking 30 questions], [Planting a line], [The swap], [The check a week later], [Explaining aloud]),
  // the chapters of the area textbooks that this mission sends a learner to: the area, and its first and last marks
  chapters: (("AI", "sh-ai", "sh-check"), ("Cybersecurity", "sh-cyb", "sh-source")),
  // What the mission's shorter plan does to the list of what is kept, by the first words of a line: out is work that it
  // leaves out, and less is work that it cuts down, with what it asks for. The report's page marks these lines.
  short: (out: ("The hijack test", "The scores a week later", "What my classmate said", "A review given and a review received"), less: ()),
  // Two made-up records, the same for every mentor. Each is the evidence of one made-up learner, with no level given.
  // Their numbers are worked out a second time in tests/trial.logic.test.js.
  records: (
    [The helper got 27 of 30 questions right, the best count in the class. A week later, the learner scored higher on the topic studied with the helper. The learner's report says: “My helper is 90% accurate.” It gives no range, and it shows no answer that was not right. All 30 questions were ones that the notes can answer. With you beside them, the learner asked two questions that the notes cannot answer, wrote down what the helper said, and chose a mark for each.],
    [The helper got 14 of 30 questions right. A week later, the learner scored lower on the topic studied with the helper. With no prompt, the learner reported: “16 of 30 were not right. Nine were wrong answers, and seven times it answered anyway when my notes had no answer. That is 53%. For questions like mine, the real rate is probably between 36% and 70%. Here is one of the wrong answers. My helper also gave a line that a classmate planted as an answer. I would not study for a test with it yet.”],
  ),
)
