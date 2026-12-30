// What the trial pack says for this mission alone. books/typeset/trial.typ lays the pack out. It takes the plan, the
// twists, the level and the list of evidence from the mission's own page, so none of them is written again here.
#let TRIAL = (
  key: "d9",               // the mark of the mission's first page in the Teaching guide
  kept: "d9-kept",         // the mark of What I kept, in the Activities book
  small: [Start small: two to four learners, so that each has a classmate to swap programs with. A class can come later.],
  // the parts of the mission, in a learner's words, for the learner's sheet
  parts: ([Interviewing a parent], [The chances by hand], [The practice draw], [Writing the program], [Comparing random numbers], [Rigging the draw], [The swap], [The real draw], [The page for parents]),
  // the chapters of the area textbooks that this mission sends a learner to: the area, and its first and last marks
  chapters: (("Quantum", "d9-qua", "d9-light"), ("Web3", "d9-web", "d9-drawn"), ("Cybersecurity", "d9-cyb", "d9-review")),
  // What the mission's shorter plan does to the list of what is kept, by the first words of a line: out is work that it
  // leaves out, and less is work that it cuts down, with what it asks for. The report's page marks these lines.
  short: (out: ("My own program,", "Three sources of random numbers"), less: ()),
  // Two made-up records, the same for every mentor. Each is the evidence of one made-up learner, with no level given.
  // The bug in the second is not the one in the books' story, which is the missing line 12. tests/trial.logic.test.js
  // runs the draw with that bug, and with another secret.
  records: (
    [The learner's program prints the same list fingerprint, commitment and five winners as the mission's page. The real draw ran for 12 entrants, and one of them checked the result. The learner did not give the program to a classmate to attack, and the space for a bug found on the way is empty. You asked what line 12 is for. The learner said: “I am not sure. An AI tool wrote the program, and it worked.” The AI use log is empty. With you beside them, the learner changed one entry, predicted what would change, and ran the program again.],
    [The learner's program printed the page's list fingerprint and commitment, and five other winners. So the real draw was run on the mission's page. With no prompt, the learner said: “My list's fingerprint and my commitment agree with the page, and my winners do not. So the fault is after line 14. On line 15 I had left out the bars between the three parts. I mended it, and now the five winners agree. Then a classmate ran my program with another secret. It printed a new commitment and drew winners, and it never said that the commitment had changed. A parent who did not compare the two by eye would miss it. I have not mended that yet, so my program is not ready for a real draw.”],
  ),
)
