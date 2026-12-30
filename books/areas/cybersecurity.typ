// HUAT, the Cybersecurity textbook for Stages 7 to 12. From Stage 7 a textbook follows one area through three parts, one
// for each circle of two stages. Each mission that uses the area brings a chapter from <mission>/book.typ.
// Build it with: python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/books/typeset/areas.typ": *
#import "/study-helper/book.typ" as sh
#import "/a-draw-anyone-can-check/book.typ" as dc
#show: area-book.with(area: "Cybersecurity")

#area-cover("Cybersecurity", note: [Parts 1 and 2: Stages 7 to 10])
#area-imprint("Cybersecurity", code: true, lines: (
  [This is the learner's textbook for one area, Cybersecurity, from Stage 7 to Stage 12. It goes with the Activities book of each circle. The learner tries a thing there first, and reads about it here afterwards.],
  [The book has three parts, one for each circle of two stages. It holds two chapters so far. In Part 1, #sh.CYBER-CHAPTER goes with the mission #sh.m.title, for Stage #sh.m.stage. In Part 2, #dc.CYB-CHAPTER goes with the mission #dc.m.title, for Stage #dc.m.stage. The page of each mission is on the site: #link(sh.m.address)[#sh.m.address.replace("https://", "")] and #link(dc.m.address)[#dc.m.address.replace("https://", "")].],
))
#counter(page).update(1)

#area-start("Cybersecurity")
#area-leans()
#part(1, {
  part-opener("Cybersecurity", 1, ((title: sh.CYBER-CHAPTER, mission: sh.m.title, stage: sh.m.stage, mark: "sh-cyb"),))
  sh.cybersecurity()
})
#part(2, {
  part-opener("Cybersecurity", 2, ((title: dc.CYB-CHAPTER, mission: dc.m.title, stage: dc.m.stage, mark: "d9-cyb"),))
  dc.cybersecurity()
})
