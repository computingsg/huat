// Tallies, the what-comes-next chart, the three ways to guess, the chances and the die.
const assert = require('assert');
const Sps = require('../scissors-paper-stone/logic.js');
const near = (a, b, d = 0.0005) => assert.ok(Math.abs(a - b) < d, a + ' is not near ' + b);
// the made-up partner: the three ways give three different guesses, and only one is right
const ex = Sps.EXAMPLE;
assert.deepEqual(Sps.counts(ex), { s: 3, p: 2, t: 6 });
assert.deepEqual(Sps.favourites(ex), ['t']);
assert.equal(ex[ex.length - 1], 's');
const r = Sps.rules(ex);
assert.deepEqual(r.s, { best: ['p'], n: 2, most: 2 });
assert.deepEqual(r.p, { best: ['t'], n: 2, most: 2 });
assert.deepEqual(r.t, { best: ['s', 't'], n: 6, most: 3 });      // after stone: stone 3 times and scissors 3 times, so no clear answer
assert.equal(new Set(['t', 's', r.s.best[0]]).size, 3);           // favourite, same again and what comes next all differ
// a chart counts pairs: 20 throws give 19 pairs
const twenty = 'tstptsttpstptstpttsp'.split('');
assert.equal(twenty.length, 20);
const ch = Sps.nextChart(twenty);
assert.equal(Object.values(ch).reduce((n, row) => n + row.s + row.p + row.t, 0), 19);
assert.deepEqual(Sps.nextChart([]), { s: { s: 0, p: 0, t: 0 }, p: { s: 0, p: 0, t: 0 }, t: { s: 0, p: 0, t: 0 } });
assert.deepEqual(Sps.nextChart(['s']).s, { s: 0, p: 0, t: 0 });
assert.deepEqual(Sps.favourites([]), []);
assert.deepEqual(Sps.favourites(['s', 'p']), ['s', 'p']);
assert.deepEqual(Sps.rules(['s', 's']).p, { best: [], n: 0, most: 0 });
// scores on test throws
const test = ['t', 't', 's', 'p', 't', 't', 's', 'p', 't', 't'];
assert.equal(Sps.scoreFavourite('t', test), 6);
assert.equal(Sps.scoreSame('t', test), 1 + 3);                    // the first guess is the favourite, then stone follows stone three times
assert.equal(Sps.scoreChart({ s: 'p', p: 't', t: 's' }, 't', test), 1 + 2 + 2 + 2);   // first guess, then stone to scissors twice, scissors to paper twice, paper to stone twice
assert.equal(Sps.scoreChart({ s: '', p: '', t: '' }, 't', test), 6);                 // a chart with no rules falls back on the favourite
assert.equal(Sps.scoreChart({ s: 'p', p: 't', t: 's' }, '', ['s', 'p']), 1);          // with no favourite the first round cannot be right
assert.equal(Sps.scoreSame('', []), 0);
// chances with ten guesses, each right one time in three
near(Sps.atLeast(10, 0), 1);
near(Sps.atLeast(10, 5), 0.2131);
near(Sps.atLeast(10, 6), 0.0766);
near(Sps.atLeast(10, 7), 0.0197);
near(Sps.atLeast(20, 10), 0.0919);
assert.equal(Sps.choose(10, 3), 120);
// the die
assert.deepEqual([1, 2, 3, 4, 5, 6].map(Sps.dieMove), ['s', 's', 'p', 'p', 't', 't']);
assert.equal(Sps.tell(['s', 'p', 't']), 'Sc Pa St');
assert.equal(Sps.tell([]), '(none)');
assert.deepEqual(Sps.BEATS, { s: 'p', p: 't', t: 's' });
console.log('chance of 5 or more of 10 by luck:', Sps.atLeast(10, 5).toFixed(4), '| 6 or more:', Sps.atLeast(10, 6).toFixed(4));
console.log('scissors paper stone logic checks passed');
