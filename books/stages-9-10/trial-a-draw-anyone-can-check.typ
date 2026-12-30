// HUAT: the trial pack for A draw anyone can check, Stage 9. A mentor fills it in while trying the mission with learners.
// Its pages are laid out by books/typeset/trial.typ. Build it with: python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/trial.typ": *
#import "/a-draw-anyone-can-check/book.typ": m
#import "/a-draw-anyone-can-check/trial.typ": TRIAL
#show: trial-book.with(m)
#trial-pack(m, TRIAL)
