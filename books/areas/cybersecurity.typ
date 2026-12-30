// HUAT, the Cybersecurity textbook for Stages 7 to 12. From Stage 7 a textbook follows one area through three parts, one
// for each circle of two stages. Each mission that uses the area brings a chapter from <mission>/book.typ.
// Build it with: python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/books/typeset/areas.typ": *
#import "/study-helper/book.typ" as sh
#show: area-book.with(area: "Cybersecurity")

#area-cover("Cybersecurity", note: [Part 1: Stages 7 and 8])
#area-imprint("Cybersecurity", lines: (
  [This is the learner's textbook for one area, Cybersecurity, from Stage 7 to Stage 12. It goes with the Activities book of each circle. The learner tries a thing there first, and reads about it here afterwards.],
  [The book has three parts, one for each circle of two stages. It holds one chapter so far, in Part 1: #sh.CYBER-CHAPTER. It goes with the mission #sh.m.title, for Stage #sh.m.stage, whose page on the site is #link(sh.m.address)[#sh.m.address.replace("https://", "")].],
))
#counter(page).update(1)

#area-start("Cybersecurity")
#area-leans()
#part(1, {
  part-opener("Cybersecurity", 1, ((title: sh.CYBER-CHAPTER, mission: sh.m.title, stage: sh.m.stage, mark: "sh-cyb"),))
  sh.cybersecurity()
})
