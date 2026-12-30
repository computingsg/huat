'use strict';
// The numbers that this mission's book pages print. Each one is worked out here by the mission's own sums in logic.js,
// so a page of a book cannot disagree with the site. books/tools/outline.js copies the result to books/gen/scissors-paper-stone.json.
// The throws and rolls below are made up for the story. No class has played them.
const Sps = require('./logic.js');
const { MOVES } = Sps;
const seq = (s) => s.split('');
const only = (a, what) => { if (a.length !== 1) throw new Error(`book.facts.js: ${what} must have one clear answer`); return a[0]; };
// What a chart guesses on each round of a test: the favourite first, and then the line for the throw before.
const guesses = (rule, fav, test) => test.map((m, i) => (i ? rule[test[i - 1]] : fav));
const right = (g, test) => g.filter((m, i) => m === test[i]).length;

// ---------- the made-up partner of Step 3 ----------
const EX = Sps.EXAMPLE;
const exRules = Sps.rules(EX);
const exLast = EX[EX.length - 1];
const example = {
  throws: EX, counts: Sps.counts(EX), favourite: only(Sps.favourites(EX), 'the example’s favourite'), last: exLast,
  chart: Sps.nextChart(EX), after: { move: only(exRules[exLast].best, 'the example’s next move'), most: exRules[exLast].most, of: exRules[exLast].n },
};

// ---------- Wen's throws, as Adi tallies them in the story ----------
const WEN = seq('ptpspsttpsspstptpstp');
const TEST = seq('spspstppst');     // ten new rounds on another day
const SEEN = seq('tsptpttttt');     // ten rounds after Wen has seen the chart
const OTHER = seq('sssttppsss');    // ten rounds with a new partner, who often throws the same move again
// Step 2, before any counting: ten throws by Wen, and the ten cards that Adi put face down.
const FIRST = { throws: seq('pstppsttps'), guesses: seq('tsspstptsp') };
const fav = only(Sps.favourites(WEN), 'Wen’s favourite');
const wenRules = Sps.rules(WEN);
const lines = {};
for (const m of MOVES) lines[m] = only(wenRules[m].best, 'each row of Wen’s chart');
const testGuesses = guesses(lines, fav, TEST);
const seenGuesses = guesses(lines, fav, SEEN);
const otherGuesses = guesses(lines, fav, OTHER);
if (right(testGuesses, TEST) !== Sps.scoreChart(lines, fav, TEST) || right(seenGuesses, SEEN) !== Sps.scoreChart(lines, fav, SEEN)) throw new Error('book.facts.js: the guesses do not match logic.js');
const chart = Sps.nextChart(WEN);
const wen = {
  throws: WEN, counts: Sps.counts(WEN), favourite: fav, chart, lines,
  rows: Object.fromEntries(MOVES.map((m) => [m, { most: wenRules[m].most, of: wenRules[m].n }])),
  marks: MOVES.reduce((n, m) => n + wenRules[m].n, 0),
  // each row and each column of the chart, added up: a way to check any chart against its tally
  sums: { rows: Object.fromEntries(MOVES.map((a) => [a, MOVES.reduce((n, b) => n + chart[a][b], 0)])), cols: Object.fromEntries(MOVES.map((b) => [b, MOVES.reduce((n, a) => n + chart[a][b], 0)])) },
  first: { throws: FIRST.throws, guesses: FIRST.guesses, right: right(FIRST.guesses, FIRST.throws) },   // near what luck gives
  test: { throws: TEST, guesses: testGuesses, chart: Sps.scoreChart(lines, fav, TEST), favourite: Sps.scoreFavourite(fav, TEST), same: Sps.scoreSame(fav, TEST) },
  seen: { throws: SEEN, guesses: seenGuesses, chart: Sps.scoreChart(lines, fav, SEEN) },
  other: { throws: OTHER, guesses: otherGuesses, chart: Sps.scoreChart(lines, fav, OTHER) },
};
if (right(otherGuesses, OTHER) !== wen.other.chart) throw new Error('book.facts.js: the guesses for the new partner do not match logic.js');
// The story needs these to hold. If a change to the throws breaks one, the pages that tell the story must be read again.
if (!(wen.first.right === 3 && wen.test.chart > wen.first.right && wen.test.chart >= 5 && wen.seen.chart <= 2 && wen.other.chart <= 3)) throw new Error('book.facts.js: the story’s scores have changed');

// ---------- luck ----------
// A small generator of numbers with a seed, so that the book prints the same rolls each time it is built.
const mulberry32 = (a) => () => { let t = (a += 0x6D2B79F5); t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const pct = (x) => Math.round(x * 1000) / 10;
const luck = {
  inTen: Math.round(10 / 3),
  fiveOrMore: Math.round(1 / Sps.atLeast(10, 5)),                                   // "about one time in ..."
  atLeast: [4, 5, 6, 7, 8].map((k) => ({ k, percent: pct(Sps.atLeast(10, k)) })),   // the chance of k or more right out of 10, by luck
  // every score from 0 to 10: the chance of exactly that many right, and of that many or more
  table: Array.from({ length: 11 }, (_, k) => ({ k, exactly: pct(Sps.atLeast(10, k) - Sps.atLeast(10, k + 1)), atLeast: pct(Sps.atLeast(10, k)) })),
  oneToFive: pct(Sps.atLeast(10, 1) - Sps.atLeast(10, 6)),                           // a score from 1 to 5
};
// Five games of ten rounds, each guess right one time in three. The seed is the first one where one game of the five has 5 or more
// right, which is what "about one time in 5" looks like. Other seeds give none, or two.
for (let seedL = 1; ; seedL++) {
  const r = mulberry32(1000 + seedL);
  const five = Array.from({ length: 5 }, () => Array.from({ length: 10 }, () => (r() < 1 / 3 ? 1 : 0)).reduce((a, b) => a + b, 0));
  if (five.filter((x) => x >= 5).length === 1 && five.every((x) => x >= 1)) { luck.five = five; luck.fiveSeed = 1000 + seedL; break; }
}

// ---------- the die ----------
const roll = (r, n) => Array.from({ length: n }, () => Math.floor(r() * 6) + 1);
const tallyOf = (rolls) => { const moves = rolls.map(Sps.dieMove); return { rolls, moves, counts: Sps.counts(moves), favourites: Sps.favourites(moves) }; };
// The seed is the first one whose two tallies of 20 each have one favourite, and not the same one. So the page can show
// the favourite moving. That does not always happen: "moved" below says how often.
let seed = 0, first, second, many;
for (;;) {
  seed += 1;
  const r = mulberry32(seed);
  first = tallyOf(roll(r, 20)); second = tallyOf(roll(r, 20));
  if (first.favourites.length === 1 && second.favourites.length === 1 && first.favourites[0] !== second.favourites[0]) { many = [300, 3000].map((n) => ({ n, counts: Sps.counts(roll(r, n).map(Sps.dieMove)) })); break; }
}
// Exact chances for two tallies of 20 rolls each: a tie for most in one tally, the same favourite in both, and a favourite that moved.
const fact = (n) => { let x = 1; for (let i = 2; i <= n; i++) x *= i; return x; };
let oneFavourite = 0;
for (let a = 0; a <= 20; a++) for (let b = 0; a + b <= 20; b++) {
  const c = 20 - a - b, top = Math.max(a, b, c);
  if ([a, b, c].filter((x) => x === top).length === 1) oneFavourite += fact(20) / (fact(a) * fact(b) * fact(c)) / Math.pow(3, 20);
}
const die = {
  seed, faces: [['1 or 2', 's'], ['3 or 4', 'p'], ['5 or 6', 't']], first, second, many,
  chances: { tieInOneTally: pct(1 - oneFavourite), sameInBoth: pct(oneFavourite * oneFavourite / 3), moved: pct(oneFavourite * oneFavourite * 2 / 3), tieInEither: pct(1 - oneFavourite * oneFavourite) },
};
for (const [face, m] of die.faces) for (const d of face.match(/\d/g)) if (Sps.dieMove(Number(d)) !== m) throw new Error('book.facts.js: the die table does not match logic.js');

// ---------- a chart with a tie, or with a row that has no marks ----------
// How often a chart made from 20 throws has a row where two numbers tie for most, or a row with no marks, when the partner
// throws with no pattern at all. The exact sum is long, so this counts 100,000 made-up partners from the seeded generator.
// The page that prints it says "about", and the count moves by less than one in 100 from seed to seed.
const chartRows = (() => {
  const r = mulberry32(2026), trials = 100000;
  let found = 0;
  for (let i = 0; i < trials; i++) {
    const rules = Sps.rules(Array.from({ length: 20 }, () => MOVES[Math.floor(r() * 3)]));
    if (MOVES.some((m) => rules[m].best.length !== 1)) found += 1;
  }
  return { trials, tiedOrEmpty: pct(found / trials) };
})();

module.exports = { names: Sps.NAME, example, wen, luck, die, chartRows };
