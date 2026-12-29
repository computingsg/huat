#!/usr/bin/env python3
"""Checks the rules in SECURITY.md on every page and script. GitHub runs it on every push and every week.

python3 tools/secure.py      exits with 1 and lists the faults, if there are any
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pages import ROOT, guard  # noqa: E402

SKIP = {'.git', 'node_modules', 'tests', 'tools'}
# Things a page script here never needs. Each one is a way for text to become code, or for work to leave the browser.
BANNED = [
    (r'\binnerHTML\b|\bouterHTML\b|insertAdjacentHTML|document\.write', 'writes text into the page as HTML'),
    (r'\beval\s*\(|new\s+Function\s*\(|setTimeout\s*\(\s*["\']|setInterval\s*\(\s*["\']', 'runs text as code'),
    (r'\bfetch\s*\(|XMLHttpRequest|WebSocket|sendBeacon|EventSource|importScripts', 'talks to a server'),
    (r'document\.cookie', 'uses cookies'),
]
SECRET = re.compile(r'(api[_-]?key|secret[_-]?key|password|passwd|token)\s*[:=]\s*["\'][A-Za-z0-9_\-]{16,}["\']', re.I)


def files(*ends):
    for p in sorted(ROOT.rglob('*')):
        if p.is_file() and p.suffix in ends and not (set(p.relative_to(ROOT).parts) & SKIP):
            yield p


def page_faults(p):
    s = p.read_text(encoding='utf-8')
    rel = p.relative_to(ROOT)
    up = '../' * (len(rel.parts) - 1)
    out = []
    if guard(up) not in s:
        out.append('the guard block is missing or out of date: run python3 tools/pages.py')
    for m in re.finditer(r'<script\b([^>]*)>(.*?)</script>', s, re.S | re.I):
        if 'src=' not in m.group(1) or m.group(2).strip():
            out.append('an inline <script>')
    if re.search(r'\son[a-z]+\s*=', s, re.I):
        out.append('an inline event such as onclick=""')
    if re.search(r'javascript:', s, re.I):
        out.append('a javascript: address')
    for tag, attr in (('script', 'src'), ('link', 'href'), ('img', 'src'), ('iframe', 'src'), ('source', 'src')):
        for m in re.finditer(rf'<{tag}\b[^>]*\b{attr}\s*=\s*["\']([^"\']+)["\']', s, re.I):
            if re.match(r'(?:[a-z]+:)?//', m.group(1), re.I):
                out.append(f'<{tag}> loads from another site: {m.group(1)}')
    if '<iframe' in s.lower() or '<object' in s.lower() or '<embed' in s.lower():
        out.append('a frame, object or embed')
    return out


def script_faults(p):
    s = p.read_text(encoding='utf-8')
    out = [why + ': ' + m.group(0) for pat, why in BANNED for m in re.finditer(pat, s)]
    if SECRET.search(s):
        out.append('something that looks like a key or a password')
    return out


def main():
    bad = 0
    for p in files('.html'):
        for f in page_faults(p):
            bad += 1
            print(f'{p.relative_to(ROOT)}: {f}')
    for p in files('.js'):
        for f in script_faults(p):
            bad += 1
            print(f'{p.relative_to(ROOT)}: {f}')
    for p in files('.css'):
        s = p.read_text(encoding='utf-8')
        for m in re.finditer(r'url\(\s*["\']?((?:[a-z]+:)?//[^)"\']+)', s, re.I):
            bad += 1
            print(f'{p.relative_to(ROOT)}: loads from another site: {m.group(1)}')
        if '@import' in s:
            bad += 1
            print(f'{p.relative_to(ROOT)}: @import')
    pages = len(list(files('.html')))
    print(f'{pages} pages and {len(list(files(".js")))} scripts checked. ' + ('No faults.' if not bad else f'{bad} fault(s).'))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
