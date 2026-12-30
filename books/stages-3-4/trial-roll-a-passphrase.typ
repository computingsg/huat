// HUAT: the trial pack for Roll a passphrase, Stage 4. A mentor fills it in while trying the mission with learners.
// Its pages are laid out by books/typeset/trial.typ. Build it with: python3 books/tools/build.py stages-3-4
#import "/books/typeset/kit.typ": *
#import "/books/typeset/trial.typ": *
#import "/roll-a-passphrase/book.typ": m
#import "/roll-a-passphrase/trial.typ": TRIAL
#show: trial-book.with(m)
#trial-pack(m, TRIAL)
