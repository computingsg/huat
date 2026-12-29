#!/usr/bin/env python3
"""Reads the colour code from shared/look.js, so that the pages and the pictures use the same colours as the scripts."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def load():
    s = (ROOT / 'shared' / 'look.js').read_text(encoding='utf-8')
    m = re.search(r'^const Look = (\{.*^\});', s, re.S | re.M)
    if not m:
        raise SystemExit('shared/look.js: cannot find "const Look = {...};"')
    try:
        return json.loads(m.group(1))
    except json.JSONDecodeError as e:
        raise SystemExit(f'shared/look.js: what is between the braces must be plain JSON ({e})')


LOOK = load()
CIRCLES = LOOK['circles']
AREAS = LOOK['areas']


def circle_of(stage):
    """Stages 1 and 2 are circle 1, Stages 3 and 4 are circle 2, and so on."""
    return (stage + 1) // 2


def icon(d, size=16):
    """A line drawing, for the eye only. The word beside it carries the meaning."""
    return f'<svg class="ic" viewBox="0 0 24 24" width="{size}" height="{size}" aria-hidden="true" focusable="false"><path d="{d}"/></svg>'
