# Security

## Report a problem

Please report a weakness in private. Write to huatbigbig@computing.sg, and say which page it is on and how to see it. Please don't open a public issue, because everyone can read it before it is fixed.

## How the site is protected

- It is a set of plain files. There is no server, database, account or password of its own to break into.
- Learners' work stays in their own browser. The site does not collect it, and no script here talks to a server.
- Every page carries a Content Security Policy, written by `tools/pages.py`. The browser refuses scripts that are typed into a page or come from an unlisted site.
- Fonts are served from this repository. No page loads a script, a style or a font from another site.
- No page saves a password or a passphrase, including the practice ones.
- `tools/secure.py` checks these rules. GitHub runs it on every push and every week.

## Rules for changes

- Put scripts in files, and add events with `addEventListener`. An inline `<script>` or `onclick=""` will not run.
- Don't load scripts, styles or fonts from another site. Keep a copy here, with its licence.
- The books are built on a computer, and no page loads what their build fetches. `books/tools/get-fonts.sh` fetches two typefaces from a named commit and checks each file against a sum. Keep it that way if a font is added.
- Build the page with `h()` and `put()` from `shared/kit.js`, which add what a learner typed as text. Never use `innerHTML`.
- Never commit a key, password or learner's details. This repository is public, and its history keeps everything. If a key gets in, cancel the key first, and then remove it.
- All computing.sg sites share one browser store. Begin every saved key with `huat-`, and never save a learner's name, contact details or secrets.
- Run `python3 tools/secure.py` before you push.
