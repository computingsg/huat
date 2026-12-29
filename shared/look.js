'use strict';
// The colour code, in one place. Colour answers three questions, and each colour has a second cue:
//   Where am I?        A colour for each circle, with its name and the stage number.
//   What is it about?  A colour for each area, with an icon and the area's name.
//   Did it work?       Green with a tick, or orange with a retry arrow, and the words. Those two colours are in style.css.
// tools/pages.py reads this file as well, so keep what is between the braces as plain JSON: double quotes, and no comments inside.
// An icon is one path on a grid of 24, drawn as a line and never filled.
const Look = {
  "edge": "#16213f",
  "circles": [
    {"name": "Me", "stages": "Stages 1 and 2", "ages": "usually about ages 7 and 8", "colour": "#ffc93c"},
    {"name": "Family and friends", "stages": "Stages 3 and 4", "ages": "usually about ages 9 and 10", "colour": "#ff9d87"},
    {"name": "My school", "stages": "Stages 5 and 6", "ages": "usually about ages 11 and 12", "colour": "#5fd6bf"},
    {"name": "My community", "stages": "Stages 7 and 8", "ages": "usually about ages 13 and 14", "colour": "#7cc0ff"},
    {"name": "Singapore", "stages": "Stages 9 and 10", "ages": "usually about ages 15 and 16", "colour": "#bda6ff"},
    {"name": "The world", "stages": "Stages 11 and 12", "ages": "usually about ages 17 and 18", "colour": "#ff9ecb"}
  ],
  "areas": {
    "Informatics": {"colour": "#1d55c9", "icon": "M4.5 4h4a1.5 1.5 0 0 1 1.5 1.5v3a1.5 1.5 0 0 1-1.5 1.5h-4a1.5 1.5 0 0 1-1.5-1.5v-3a1.5 1.5 0 0 1 1.5-1.5zM15.5 14h4a1.5 1.5 0 0 1 1.5 1.5v3a1.5 1.5 0 0 1-1.5 1.5h-4a1.5 1.5 0 0 1-1.5-1.5v-3a1.5 1.5 0 0 1 1.5-1.5zM10 7h4a3 3 0 0 1 3 3v4"},
    "AI": {"colour": "#6a3fc4", "icon": "M11 3l2 5.5 5.5 2-5.5 2-2 5.5-2-5.5-5.5-2 5.5-2zM19 15v5M16.5 17.5h5"},
    "Cybersecurity": {"colour": "#0b6b72", "icon": "M12 3l7 3v5c0 4.5-3 8-7 10-4-2-7-5.5-7-10V6zM9.2 12l2.1 2.1 3.7-4.2"},
    "Web3": {"colour": "#7a4a17", "icon": "M6.5 8h3a4 4 0 0 1 0 8h-3a4 4 0 0 1 0-8zM14.5 8h3a4 4 0 0 1 0 8h-3a4 4 0 0 1 0-8z"},
    "Quantum": {"colour": "#a3206b", "icon": "M11.4 12a.6.6 0 1 0 1.2 0a.6.6 0 1 0-1.2 0zM2.5 12a9.5 4 0 1 0 19 0a9.5 4 0 1 0-19 0zM7.25 3.77a9.5 4 60 1 0 9.5 16.46a9.5 4 60 1 0-9.5-16.46zM16.75 3.77a9.5 4 120 1 0-9.5 16.46a9.5 4 120 1 0 9.5-16.46z"},
    "Financial literacy": {"colour": "#46641a", "icon": "M3.5 12a8.5 8.5 0 1 0 17 0a8.5 8.5 0 1 0-17 0zM14.8 9.3c-.6-.9-1.6-1.3-2.8-1.3-1.6 0-2.7.8-2.7 2 0 2.9 5.6 1.2 5.6 4.1 0 1.2-1.2 2-2.9 2-1.3 0-2.4-.5-3-1.4M12 6v12"}
  },
  "steps": {
    "meet": "M5 8a3 3 0 1 0 6 0a3 3 0 1 0-6 0zM2.5 20c.5-3.5 2.7-5.5 5.5-5.5s5 2 5.5 5.5M14.7 9a2.3 2.3 0 1 0 4.6 0a2.3 2.3 0 1 0-4.6 0zM15.5 14.6c2.7-.4 5 1.2 5.8 4.4",
    "think-first": "M4 20l1-4L16 5l3 3L8 19zM14 7l3 3",
    "three-ways": "M3 12h7M10 12l7-6M10 12h9M10 12l7 6",
    "build-and-break": "M14 4l6 6-3 3-6-6zM12 9l-8 8 3 3 8-8",
    "twist": "M4 8h10a5 5 0 0 1 0 10H8M11 15l-3 3 3 3",
    "explain": "M4 5h16v11H10l-5 4v-4H4z"
  },
  "icons": {
    "tick": "M5 12.5l4.5 4.5L19 7.5",
    "retry": "M20 12a8 8 0 1 1-2.3-5.6M20 4v5h-5",
    "keep": "M7 3h10v18l-5-4-5 4z",
    "mentor": "M8 8a4 4 0 1 0 8 0a4 4 0 1 0-8 0zM4 21c1-4.5 4-7 8-7s7 2.5 8 7"
  }
};
