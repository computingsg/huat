// The numbers that the books print for Roll a passphrase. Loading the file runs its own checks on the story:
// Wen's two lists, the die's twenty rolls, the program's words and the places that the attacker reaches.
// The checks below are on what the Teaching guide and the Solutions book add.
const assert = require('assert');
const Lib = require('../shared/lib.js');
const Pass = require('../roll-a-passphrase/logic.js');
const F = require('../roll-a-passphrase/book.facts.js');
const D6 = [1, 2, 3, 4, 5, 6];
const sum = (a) => a.reduce((x, y) => x + y, 0);
const plain = (s) => Number(String(s).replace(/,/g, ''));

// ---- checks that hold for any list of twenty, on the four lists that the books show ----
for (const c of [F.lists.first, F.lists.die, F.lists.second, F.program.checks]) {
  assert.equal(c.numbers.length, 20);
  assert.equal(c.pairs, 19);
  assert.equal(sum(c.counts), 20);                                   // the six counts of check 2 add up to 20
  assert.equal(c.doubles, c.numbers.filter((x, i) => i > 0 && c.numbers[i - 1] === x).length);
  assert.equal(c.scores.same, c.doubles);                             // rule 2's score is the count from check 1
  assert.equal(c.best.right, Math.max(c.scores.least, c.scores.same, c.scores.up));
  assert.equal(c.best.of, 19);
  assert.equal(c.scores.up, c.numbers.filter((x, i) => i > 0 && (c.numbers[i - 1] % 6) + 1 === x).length);
}
// three of the same number in a row make two marks: the die's 2, 2, 2
assert.ok(F.lists.die.numbers.join('').includes('222'));
assert.equal(F.lists.die.longest, 3);

// ---- the first question of check 1: pairs of neighbours, on four numbers and on twenty ----
assert.deepEqual(F.small.numbers, [2, 2, 5, 2]);
assert.equal(F.small.pairs, F.small.numbers.length - 1);              // each number after the first has one neighbour before it
assert.equal(F.small.doubles, F.small.numbers.filter((x, i) => i > 0 && F.small.numbers[i - 1] === x).length);
assert.equal(sum(F.small.same), F.small.doubles);
assert.equal(F.lists.first.pairs, F.lists.first.numbers.length - 1);

// ---- the link to Stage 1: three boxes of its chart count the same move twice in a row ----
{
  const S1 = require('../scissors-paper-stone/book.facts.js').wen;
  const repeats = S1.throws.filter((x, i) => i > 0 && S1.throws[i - 1] === x).length;
  assert.equal(S1.chart.s.s + S1.chart.p.p + S1.chart.t.t, repeats);
  assert.equal(S1.marks, S1.throws.length - 1);
  assert.equal(S1.throws.length, F.lists.first.numbers.length);       // twenty throws there, twenty numbers here
  assert.equal(S1.marks, F.lists.first.pairs);                        // so the chart's marks and check 1's pairs are as many
}

// ---- rule 1, one number at a time: the fewest marks, and the smaller number on a tie ----
for (const w of F.walk) {
  assert.deepEqual(w.tally, D6.map((v) => w.seen.filter((x) => x === v).length));
  const least = Math.min(...w.tally);
  assert.equal(w.guess, D6.find((v) => w.tally[v - 1] === least));
  assert.equal(w.right, w.guess === w.came ? 1 : 0);
}
assert.deepEqual(F.walk.map((w) => w.came), F.lists.first.numbers.slice(1, 8));

// ---- what a fair die gives ----
assert.equal(sum(F.luck.doubles.map((d) => d.lists)), 100);
assert.equal(sum(F.luck.guesser.groups.map((g) => g.lists)), 100);
assert.equal(F.luck.doubles[0].lists, F.luck.noDoubles.in100);
assert.equal(Math.max(...F.luck.doubles.map((d) => d.lists)), F.luck.doubles[3].lists);   // 3 is the most common count
assert.ok(F.luck.guesser.sevenOrMore > F.luck.guesser.eightOrMore);
assert.ok(F.luck.even.oneIn > 60 && F.luck.even.oneIn < 90);

// ---- the counts ----
assert.equal(216 * 200 + 216 * 10 + 216 * 6, 46656);                  // the working that the Solutions book shows
assert.equal(plain(F.counts.small[1].count), 46656);
assert.equal(216 * 215, 46440);                                       // the nearly right answer that leaves out the same word twice
F.counts.small.forEach((r, i) => { assert.equal(r.words, i + 1); assert.equal(r.rolls, 3 * (i + 1)); assert.equal(BigInt(plain(r.count)), 216n ** BigInt(i + 1)); });
F.counts.big.forEach((r, i) => { assert.equal(r.rolls, 5 * (i + 1)); if (r.digits <= 15) assert.equal(BigInt(plain(r.count)), 7776n ** BigInt(i + 1)); });
for (const r of F.byRolls) if (r.rolls <= 5) assert.equal(plain(r.count), 6 ** r.rolls);
assert.equal(F.counts.big[2].rolls, F.counts.small[4].rolls);         // three words of the big list, five of the small chart
assert.equal(F.counts.big[2].count, F.counts.small[4].count);
assert.equal(F.counts.small[5].fast, 'about 2 minutes');              // six words of the small chart, against a very fast attacker

// ---- the attacker ----
const mango = Pass.WORDS.indexOf('mango') + 1;
assert.equal(F.attack.kiteMango.n, (F.attack.kite.n - 1) * 216 + mango);
assert.equal(F.attack.half.one, 108);
assert.equal(plain(F.attack.half.two), 46656 / 2);

// ---- the game with block 1 ----
const [row, col] = F.game.rolled.rolls;
assert.equal(Pass.block(1).flat()[(row - 1) * 6 + col - 1], F.game.rolled.word);   // the try is (row - 1) x 6 + column
assert.equal(F.game.average, 18.5);
assert.equal(F.game.threeOfSix, 6);
for (const r of F.game.luck) { assert.equal(r.expect * 6, r.games); assert.ok(r.unlikely > r.expect); }

// ---- the weak spots ----
assert.equal(plain(F.weak.half.two), 108 * 108);
assert.equal(F.weak.half.times, 4);
assert.equal(F.weak.half.timesFour, 16);
assert.equal(plain(F.weak.told.count) * F.weak.told.times, plain(F.weak.told.full));

// ---- the twists ----
assert.equal(6n ** 15n, 7776n ** 3n);
assert.equal(6n ** 15n, 216n ** 5n);
assert.equal(F.twist.long.rolls, 15);
assert.ok(plain(F.twist.fit16.fit) < plain(F.twist.fit16.of));
assert.equal(F.twist.fit16.in100, Math.round((100 * plain(F.twist.fit16.fit)) / plain(F.twist.fit16.of)));
assert.equal(F.twist.fit16.longest, 3 * Math.max(...Pass.WORDS.map((w) => w.length)));

// ---- the program ----
assert.ok(F.program.table.every((r) => r.rolls[0] === 1));
const seconds = F.program.table.map((r) => r.rolls[1]);
assert.deepEqual(seconds, [...seconds].sort((a, b) => a - b));        // the second roll creeps up with the starting number
assert.equal(Pass.programRolls(F.program.firstIsOneBelow - 1, 1)[0], 1);
assert.notEqual(Pass.programRolls(F.program.firstIsOneBelow, 1)[0], 1);

// ---- yut ----
// the sixteen ways as the books draw them: the number written in two, with 1 for a flat side
const flats = Array.from({ length: 16 }, (_, i) => [8, 4, 2, 1].filter((b) => i & b).length);
assert.equal(flats.join(' '), '0 1 1 2 1 2 2 3 1 2 2 3 2 3 3 4');
for (const r of F.yut.results) assert.equal(r.ways, flats.filter((n) => n === r.flat).length);
assert.deepEqual(F.yut.results.map((r) => (F.yut.story.throws * r.ways) / F.yut.ways), [8, 12, 8, 2, 2]);   // four coins, 32 throws
assert.equal(sum(F.yut.coin), 100);
assert.equal(F.yut.six[1], F.yut.six[2]);                             // gae and geol are equally likely at 6 in 10
console.log('roll-a-passphrase book facts: all checks passed');
