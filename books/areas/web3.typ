// HUAT, the Web3 textbook for Stages 7 to 12. From Stage 7 a textbook follows one area through three parts, one for
// each circle of two stages. Each mission that uses the area brings a chapter from <mission>/book.typ.
// Build it with: python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/story.typ": *
#import "/books/typeset/areas.typ": *
#import "/a-draw-anyone-can-check/book.typ" as dc
#show: area-book.with(area: "Web3")

#area-cover("Web3", note: [Part 2: Stages 9 and 10])
#area-imprint("Web3", code: true, lines: (
  [This is the learner's textbook for one area, Web3, from Stage 7 to Stage 12. It goes with the Activities book of each circle. The learner tries a thing there first, and reads about it here afterwards.],
  [The book has three parts, one for each circle of two stages. It holds one chapter so far, in Part 2: #dc.WEB-CHAPTER. It goes with the mission #dc.m.title, for Stage #dc.m.stage, whose page on the site is #link(dc.m.address)[#dc.m.address.replace("https://", "")].],
))
#counter(page).update(1)

#area-start("Web3", opens: 2)
#area-leans()
#part(2, {
  part-opener("Web3", 2, ((title: dc.WEB-CHAPTER, mission: dc.m.title, stage: dc.m.stage, mark: "d9-web"),))
  dc.web3()
})
