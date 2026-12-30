// HUAT: the trial pack for Harvest now, decrypt later, Stage 11. A mentor fills it in while trying the mission with learners.
// Its pages are laid out by books/typeset/trial.typ. Build it with: python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/trial.typ": *
#import "/harvest-now-decrypt-later/book.typ": m
#import "/harvest-now-decrypt-later/trial.typ": TRIAL
#show: trial-book.with(m)
#trial-pack(m, TRIAL)
