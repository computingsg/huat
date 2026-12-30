// HUAT: the trial pack for The second-hand sale, Stage 5. A mentor fills it in while trying the mission with learners.
// Its pages are laid out by books/typeset/trial.typ. Build it with: python3 books/tools/build.py stages-5-6
#import "/books/typeset/kit.typ": *
#import "/books/typeset/trial.typ": *
#import "/second-hand-sale/book.typ": m
#import "/second-hand-sale/trial.typ": TRIAL
#show: trial-book.with(m)
#trial-pack(m, TRIAL)
