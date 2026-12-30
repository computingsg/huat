// HUAT: the trial pack for The study helper, Stage 8. A mentor fills it in while trying the mission with learners.
// Its pages are laid out by books/typeset/trial.typ. Build it with: python3 books/tools/build.py upper
#import "/books/typeset/kit.typ": *
#import "/books/typeset/trial.typ": *
#import "/study-helper/book.typ": m
#import "/study-helper/trial.typ": TRIAL
#show: trial-book.with(m)
#trial-pack(m, TRIAL)
