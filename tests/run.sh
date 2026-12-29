#!/bin/sh
# Runs every check. The browser tests need Playwright; without it, run:  sh tests/run.sh logic
set -e
cd "$(dirname "$0")/.."
python3 tools/secure.py
python3 tools/pages.py --check
for f in tests/*.logic.test.js tests/lib.test.js; do echo "== $f"; node "$f"; done
[ "$1" = "logic" ] && exit 0
for f in tests/*.test.js; do
  case "$f" in *.logic.test.js|tests/lib.test.js) continue;; esac
  echo "== $f"; node "$f"
done
# The books take their shared words from a copy of each mission page. A page that changed needs a new copy.
node books/tools/outline.js --check
