// HUAT: the trial pack for Scissors paper stone, Stage 1. A mentor fills it in while trying the mission with learners.
// Its pages are laid out by books/typeset/trial.typ. Build it with: python3 books/tools/build.py stages-1-2
#import "/books/typeset/kit.typ": *
#import "/books/typeset/trial.typ": *
#import "/scissors-paper-stone/book.typ": m
#import "/scissors-paper-stone/trial.typ": TRIAL
#show: trial-book.with(m)
#trial-pack(m, TRIAL)
