// HUAT, the AI textbook for Stages 7 to 12. From Stage 7 a textbook follows one area through three parts, one for each
// circle of two stages. Each mission that uses the area brings a chapter from <mission>/book.typ.
// Build it with: python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/books/typeset/areas.typ": *
#import "/study-helper/book.typ" as sh
#show: area-book.with(area: "AI")

#area-cover("AI", note: [Part 1: Stages 7 and 8])
#area-imprint("AI", lines: (
  [This is the learner's textbook for one area, AI, from Stage 7 to Stage 12. It goes with the Activities book of each circle. The learner tries a thing there first, and reads about it here afterwards.],
  [The book has three parts, one for each circle of two stages. It holds one chapter so far, in Part 1: #sh.AI-CHAPTER It goes with the mission #sh.m.title, for Stage #sh.m.stage, whose page on the site is #link(sh.m.address)[#sh.m.address.replace("https://", "")].],
))
#counter(page).update(1)

#area-start("AI")
#area-leans()
#part(1, {
  part-opener("AI", 1, ((title: sh.AI-CHAPTER, mission: sh.m.title, stage: sh.m.stage, mark: "sh-ai"),))
  sh.ai()
})
