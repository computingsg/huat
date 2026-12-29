'use strict';
// Scissors paper stone: tallies, the what-comes-next chart, three ways to guess, and the die. No page code here, so Node can test it.
const Sps = (() => {
  const MOVES = ['s', 'p', 't'];
  const NAME = { s: 'scissors', p: 'paper', t: 'stone' };
  const SHORT = { s: 'Sc', p: 'Pa', t: 'St' };
  // What beats what: scissors cut paper, paper covers stone, stone blunts scissors.
  const BEATS = { s: 'p', p: 't', t: 's' };
  const counts = (a) => { const c = { s: 0, p: 0, t: 0 }; for (const m of a) if (m in c) c[m] += 1; return c; };
  // The moves with the biggest count. More than one when there is a tie, and none when every count is zero.
  const top = (c) => { const max = Math.max(c.s, c.p, c.t); return max ? MOVES.filter((m) => c[m] === max) : []; };
  const favourites = (a) => top(counts(a));
  // For each move, what came next and how often.
  const nextChart = (a) => {
    const ch = { s: { s: 0, p: 0, t: 0 }, p: { s: 0, p: 0, t: 0 }, t: { s: 0, p: 0, t: 0 } };
    for (let i = 1; i < a.length; i++) if (a[i - 1] in ch && a[i] in ch.s) ch[a[i - 1]][a[i]] += 1;
    return ch;
  };
  // The chart's rule for each move: what came next most often, how often, and out of how many.
  const rules = (a) => {
    const ch = nextChart(a), r = {};
    for (const m of MOVES) { const best = top(ch[m]); r[m] = { best, n: ch[m].s + ch[m].p + ch[m].t, most: best.length ? ch[m][best[0]] : 0 }; }
    return r;
  };
  // How many of the test throws each way of guessing gets right. The first guess of a test has no throw before it, so it uses the favourite.
  const scoreFavourite = (fav, test) => test.filter((m) => m === fav).length;
  const scoreSame = (fav, test) => { let last = '', n = 0; for (const m of test) { if (m === (last || fav)) n += 1; last = m; } return n; };
  const scoreChart = (rule, fav, test) => { let last = '', n = 0; for (const m of test) { if (m === ((last && rule[last]) || fav)) n += 1; last = m; } return n; };
  // The chance of k or more right guesses out of n, when each guess is right one time in three.
  const choose = (n, k) => { let x = 1; for (let i = 1; i <= k; i++) x = (x * (n - k + i)) / i; return x; };
  const atLeast = (n, k) => { let pr = 0; for (let i = Math.max(0, k); i <= n; i++) pr += choose(n, i) * Math.pow(1 / 3, i) * Math.pow(2 / 3, n - i); return pr; };
  // A die as a partner: 1 or 2 is scissors, 3 or 4 is paper, 5 or 6 is stone.
  const dieMove = (d) => (d <= 2 ? 's' : d <= 4 ? 'p' : 't');
  const tell = (a) => (a.length ? a.map((m) => SHORT[m]).join(' ') : '(none)');
  // A made-up partner with a pattern that a child can see: stone, stone, scissors, paper, again and again.
  const EXAMPLE = ['t', 't', 's', 'p', 't', 't', 's', 'p', 't', 't', 's'];
  return { MOVES, NAME, SHORT, BEATS, counts, top, favourites, nextChart, rules, scoreFavourite, scoreSame, scoreChart, choose, atLeast, dieMove, tell, EXAMPLE };
})();
if (typeof module !== 'undefined') module.exports = Sps;
