// What the trial pack says for this mission alone. books/typeset/trial.typ lays the pack out. It takes the plan, the
// twists, the level and the list of evidence from the mission's own page, so none of them is written again here.
#let TRIAL = (
  key: "rap",              // the mark of the mission's first page in the Teaching guide
  kept: "rap-kept",        // the mark of What I kept, in the Activities book
  small: [Start small: two to four learners, so that each has a classmate to swap lists with. A class can come later.],
  // the parts of the mission, in a learner's words, for the learner's sheet
  parts: ([Twenty numbers from my head], [Spotting the die], [The chatbot test], [Rolling a passphrase], [Counting the passphrases], [Playing the attacker], [The choose or roll game], [Helping my person]),
  chapters: (),
  // What the mission's shorter plan does to the list of what is kept, by the first words of a line: out is work that it
  // leaves out, and less is work that it cuts down, with what it asks for. The report's page marks these lines.
  short: (out: ("The attacker,", "The choose or roll game"), less: ()),
  // Two made-up records, the same for every mentor. Each is the evidence of one made-up learner, with no level given.
  // Neither repeats the twist of the story in the books, which is the passphrase that is too long.
  records: (
    [The learner's person rolled a practice passphrase without help, and said that it was easy. On the second try, no classmate could tell the learner's list of twenty from the die's. You asked what the learner had tested. The learner said: “I did all the pages.” With you beside them, the learner counted how often a number came twice in a row in each list, and said which list had more. The space for what broke is empty.],
    [A classmate told the learner's list of twenty from the die's at a glance, on both tries. The learner's person looked at the practice passphrase, and said that one of their sites would not take it. With no prompt, the learner said: “In both of my lists, no number came twice in a row. In the die's list it happened 3 times. That is how they spotted me. I also told my person that a rolled passphrase works on any site. That broke, because one site wants a capital letter and a number. Next I will test rolling for the number too.”],
  ),
)
