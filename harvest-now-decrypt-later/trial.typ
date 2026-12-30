// What the trial pack says for this mission alone. books/typeset/trial.typ lays the pack out. It takes the plan, the
// twists, the level and the list of evidence from the mission's own page, so none of them is written again here.
#let TRIAL = (
  key: "h11",              // the mark of the mission's first page in the Teaching guide
  kept: "h11-kept",        // the mark of What I kept, in the Activities book
  small: [Start small: two to four learners, so that each has a classmate to swap plans with. A class can come later.],
  // the parts of the mission, in a learner's words, for the learner's sheet
  parts: ([Interviewing the keeper], [Breaking two keys by hand], [The Maths part], [The inventory], [The plan], [Breaking the recorded key], [The swap], [The page for the keeper]),
  // the chapters of the area textbooks that this mission sends a learner to: the area, and its first and last marks
  chapters: (("Quantum", "h11-qua", "h11-stands"), ("Cybersecurity", "h11-cyb", "h11-reply"), ("Web3", "h11-web", "h11-home")),
  // What the mission's shorter plan does to the list of what is kept, by the first words of a line: out is work that it
  // leaves out, and less is work that it cuts down, with what it asks for. The report's page marks these lines.
  short: (out: ("A simulated measurement", "One question for a provider"), less: (("An inventory of at least 8 rows", [5 rows]),)),
  // Two made-up records, the same for every mentor. Each is the evidence of one made-up learner, with no level given.
  // Neither repeats the twist of the story in the books, which is the reply about AES-256. The sum for N = 35 is worked
  // out a second time in tests/trial.logic.test.js, and the kinds follow the table in the mission's Inventory part.
  records: (
    [The keeper read the learner's page, found it clear, and has moved the oldest records offline. The inventory has 11 rows. The plan has 5 dated lines, and it treats every row as equally urgent. You asked why the row with only AES-256 is urgent. The learner said: “Quantum computers break encryption.” While the learner explained the hand working, you changed N to 35 and kept a as 2, and the learner could not carry on. With you beside them, the learner wrote the twelve remainders and found 5 and 7.],
    [In the swap, a classmate showed that one row of the learner's inventory was wrong. The keeper had already read the page. With no prompt, the learner said: “I told the keeper that the sign-in to the bank app was the most urgent row. Its signature is ECDSA, which a large quantum computer would break. But a signature holds nothing to read later, so a copy made today exposes nothing. The row that cannot wait is the old backup. Its key is agreed with RSA, which falls once the period can be found, and the records must stay private for 40 years. So a copy made today can be read then. I have corrected both rows, kept the old ones in view and told the keeper. Nobody knows when such a computer will exist, so I made three guesses and did the sum for each.”],
  ),
)
