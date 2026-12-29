// Checks the shared tools against Node's own SHA-256 and against simple known answers.
const assert = require('assert');
const nodeCrypto = require('crypto');
const Lib = require('../shared/lib.js');
// fingerprints: every length from 0 to 300 bytes, and text in several scripts
for (let n = 0; n <= 300; n++) {
  const b = nodeCrypto.randomBytes(n);
  assert.equal(Lib.sha256(new Uint8Array(b)), nodeCrypto.createHash('sha256').update(b).digest('hex'), 'bytes ' + n);
}
for (const s of ['', 'abc', 'E07', 'kopi-o kosong', '新加坡', 'தமிழ்', 'Bahasa Melayu', '🙂 ok', 'a'.repeat(1000)]) {
  assert.equal(Lib.fp(s), nodeCrypto.createHash('sha256').update(s, 'utf8').digest('hex'), 'text ' + s.slice(0, 12));
}
assert.equal(Lib.fp('abc'), 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
// code point order: an emoji sorts after a CJK character and after U+FFFF, as in Python
assert.ok(Lib.byCodePoint('\uffff', '🙂') < 0 && Lib.byCodePoint('新', '🙂') < 0 && Lib.byCodePoint('a', 'ab') < 0 && Lib.byCodePoint('b', 'ab') > 0);
// fair numbers stay in range and look even
const c = [0, 0, 0, 0, 0, 0];
for (let i = 0; i < 60000; i++) c[Lib.fairInt(6)] += 1;
assert.ok(c.every((x) => x > 9500 && x < 10500), 'fairInt(6) ' + c);
assert.equal(Lib.fairHex(16).length, 32);
// a program's numbers repeat from the same start
const a = Lib.program(42), b = Lib.program(42), d = Lib.program(43);
const ra = Array.from({ length: 20 }, () => a.upTo(6) + 1), rb = Array.from({ length: 20 }, () => b.upTo(6) + 1), rd = Array.from({ length: 20 }, () => d.upTo(6) + 1);
assert.deepEqual(ra, rb); assert.notDeepEqual(ra, rd);
assert.ok(ra.every((x) => x >= 1 && x <= 6));
const z = Lib.program(0); assert.ok(z.next() > 0);
console.log('program(42) rolls:', ra.join(''));
// checks on a list
const dice = [1, 2, 3, 4, 5, 6];
let s = Lib.seqStats([1, 2, 3, 4, 5, 6, 1, 2, 3, 4], dice);
assert.equal(s.doubles, 0); assert.equal(s.steps, 8); assert.equal(s.longest, 1); assert.deepEqual(s.counts, [2, 2, 2, 2, 1, 1]);
s = Lib.seqStats([3, 3, 3, 5], dice);
assert.equal(s.doubles, 2); assert.equal(s.longest, 3); assert.equal(s.pairs, 3);
assert.ok(Math.abs(Lib.seqStats(new Array(20).fill(1), dice).expectDoubles - 19 / 6) < 1e-9);
assert.ok(Math.abs(Lib.seqStats(new Array(20).fill(1), dice).expectSteps - 19 * 10 / 36) < 1e-9);
// guessers: counting up is caught by "one more"; a repeat is caught by "same"
let g = Lib.guessScores([1, 2, 3, 4, 5, 6, 1, 2, 3, 4], dice);
assert.equal(g.find((x) => x.id === 'up').right, 9);
g = Lib.guessScores([4, 4, 4, 4], dice); assert.equal(g.find((x) => x.id === 'same').right, 3);
assert.equal(Lib.bestGuess([1, 2, 3, 4, 5, 6, 1, 2, 3, 4], dice).right, 9);
// with real dice the best of the three guessers averages a little over chance
let total = 0; const T = 4000;
for (let t = 0; t < T; t++) { const r = Array.from({ length: 20 }, () => Lib.fairInt(6) + 1); total += Lib.bestGuess(r, dice).right; }
console.log('best guesser on 20 fair rolls, mean right of 19:', (total / T).toFixed(2), '(chance for one guesser:', (19 / 6).toFixed(2) + ')');
// words for numbers and times
assert.equal(Lib.group(46656), '46,656'); assert.equal(Lib.group(216n ** 6n), '101,559,956,668,416');
assert.equal(Lib.about(216), '216'); assert.equal(Lib.about(2176782336), 'about 2.18 billion'); assert.equal(Lib.about(10077696), 'about 10.1 million');
assert.equal(Lib.about(216n ** 6n), 'about 102 trillion'); assert.equal(Lib.about(46656), 'about 46.7 thousand');
assert.equal(Lib.span(0.2), 'less than a second'); assert.equal(Lib.span(90), 'about 2 minutes'); assert.equal(Lib.span(3600 * 30), 'about 1 day');
assert.equal(Lib.span(31557600 * 3200000), 'about 3.2 million years'); assert.equal(Lib.span(1), 'about 1 second');
console.log('lib checks passed');
