// The numbers that the books print for Scissors paper stone. Loading the file runs its own checks on the story:
// Adi's first score, the chart's scores, and the die's two tallies. The checks below are on what the Solutions book adds.
const assert = require('assert');
const Sps = require('../scissors-paper-stone/logic.js');
const F = require('../scissors-paper-stone/book.facts.js');
const MOVES = ['s', 'p', 't'];
const w = F.wen;
// a tally of 20 and a chart of 19 marks
assert.equal(w.throws.length, 20);
assert.equal(MOVES.reduce((n, m) => n + w.counts[m], 0), 20);
assert.equal(w.marks, 19);
assert.deepEqual(w.chart, Sps.nextChart(w.throws));
// each row adds up to its move's tally number, less 1 for the row of the last throw; each column, less 1 for the first throw
const first = w.throws[0], last = w.throws[w.throws.length - 1];
for (const m of MOVES) {
  assert.equal(w.sums.rows[m], w.counts[m] - (m === last ? 1 : 0));
  assert.equal(w.sums.cols[m], w.counts[m] - (m === first ? 1 : 0));
}
// each line of the chart is the single biggest number in its row, so the story never rests on a tie
for (const m of MOVES) {
  const row = w.chart[m];
  assert.equal(row[w.lines[m]], w.rows[m].most);
  assert.equal(MOVES.filter((x) => row[x] === w.rows[m].most).length, 1);
}
// the guesses that the books draw give the scores that the books print
const right = (g, t) => g.filter((x, i) => x === t[i]).length;
assert.equal(right(w.first.guesses, w.first.throws), w.first.right);
for (const k of ['test', 'seen', 'other']) assert.equal(right(w[k].guesses, w[k].throws), w[k].chart);
// luck: every score from 0 to 10, with chances that add up to 100 in every 100
assert.equal(F.luck.table.length, 11);
const all = F.luck.table.reduce((n, r) => n + r.exactly, 0);
assert.ok(Math.abs(all - 100) < 0.6, 'the chances add up to ' + all);
assert.equal(F.luck.table[0].atLeast, 100);
for (let k = 1; k <= 10; k++) assert.ok(F.luck.table[k].atLeast <= F.luck.table[k - 1].atLeast);
assert.equal(F.luck.table[3].exactly, Math.max(...F.luck.table.map((r) => r.exactly)));   // 3 right is the most common score
// the die: two tallies of 20 with different favourites, and chances that add up
for (const t of [F.die.first, F.die.second]) { assert.equal(t.rolls.length, 20); assert.equal(t.favourites.length, 1); }
assert.notEqual(F.die.first.favourites[0], F.die.second.favourites[0]);
const c = F.die.chances;
assert.ok(Math.abs(c.sameInBoth + c.moved + c.tieInEither - 100) < 0.3);
for (const x of F.die.many) assert.equal(MOVES.reduce((n, m) => n + x.counts[m], 0), x.n);
// the test's two other ways, on the same ten throws: the favourite scores one for each box that shows it, and same again
// scores one if the first box shows the favourite, and one for each box that repeats the box before it
const t = w.test.throws;
assert.equal(w.test.favourite, t.filter((x) => x === w.favourite).length);
assert.equal(w.test.same, (t[0] === w.favourite ? 1 : 0) + t.filter((x, i) => i > 0 && x === t[i - 1]).length);
assert.ok(w.test.chart > w.test.favourite && w.test.favourite > w.test.same, 'the story shows three different scores on the same ten throws');
// the picture of learning: the throw that Wen just made is the first of the test, and the chart's guess after it is the second guess of the test
assert.equal(w.lines[t[0]], w.test.guesses[1]);
// a chart with a tied or empty row is the usual case for a partner with no pattern: more than half of them, and under two in three
assert.equal(F.chartRows.trials, 100000);
assert.ok(F.chartRows.tiedOrEmpty > 55 && F.chartRows.tiedOrEmpty < 60, 'tied or empty: ' + F.chartRows.tiedOrEmpty);
assert.equal(Math.round(F.chartRows.tiedOrEmpty / 10), 6);
// a chart with a tied row or an empty row still guesses every round once the child has a starting guess
{
  const flat = Array(20).fill('p');                                   // twenty papers: the rows for scissors and stone have no marks
  const r = Sps.rules(flat);
  assert.deepEqual([r.s.n, r.p.n, r.t.n], [0, 19, 0]);
  assert.equal(Sps.nextChart(flat).p.p, 19);
  const lines = { s: '', p: 'p', t: '' };                             // the empty rows fall back on the starting guess
  assert.equal(Sps.scoreChart(lines, 'p', ['s', 'p', 'p', 't', 'p']), 3);   // every round has a guess, and it is paper: right in rounds 2, 3 and 5
  const tie = 'ssssssssppppppppttttt'.slice(0, 20).split('');        // 8, 8 and 4: two moves tie for most
  assert.deepEqual(Sps.favourites(tie), ['s', 'p']);
}
console.log('scissors-paper-stone book facts: all checks passed');
