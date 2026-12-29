const assert = require('assert');
const Lib = require('../shared/lib.js');
const Pass = require('../roll-a-passphrase/logic.js');
const W = Pass.WORDS;
assert.equal(W.length, 216, 'the chart has 216 words, not ' + W.length);
assert.equal(new Set(W).size, 216, 'every word is different: ' + W.filter((w, i) => W.indexOf(w) !== i));
assert.ok(W.every((w) => /^[a-z]{3,6}$/.test(w)), 'three to six small letters: ' + W.filter((w) => !/^[a-z]{3,6}$/.test(w)));
assert.deepEqual(W, [...W].sort(), 'ABC order: ' + W.filter((w, i) => i && w < W[i - 1]));
// no word is the start of another with one more letter, which is easy to mix up when reading a chart
const close = W.filter((w) => W.some((x) => x !== w && (x === w + 's' || x === w + 'es')));
assert.deepEqual(close, [], 'no plurals of other words');
assert.equal(Pass.word(1, 1, 1), W[0]);
assert.equal(Pass.word(6, 6, 6), W[215]);
assert.equal(Pass.word(2, 3, 4), W[36 + 12 + 3]);
assert.equal(Pass.block(3)[5][5], W[107]);
assert.deepEqual(Pass.wordsOf([1, 1, 1, 6, 6, 6, 2]), [W[0], W[215]]);
assert.equal(String(Pass.count(1)), '216');
assert.equal(String(Pass.count(2)), '46656');
assert.equal(String(Pass.count(3)), '10077696');
assert.equal(String(Pass.count(4)), '2176782336');
assert.equal(String(Pass.count(5)), '470184984576');
assert.equal(String(Pass.count(6)), '101559956668416');
assert.equal(String(Pass.count(6, Pass.BIG)), '221073919720733357899776');   // the number on EFF's dice page
assert.equal(Pass.say(Pass.count(2)), 'about 46.7 thousand');
assert.equal(Pass.say(Pass.count(4)), 'about 2.18 billion');
assert.equal(Pass.say(Pass.count(6)), 'about 102 trillion');
assert.equal(Pass.say(Pass.count(6, Pass.BIG)), 'a number with 24 digits');
assert.equal(Pass.phraseAt(0, 2), `${W[0]} ${W[0]}`);
assert.equal(Pass.phraseAt(217, 2), `${W[1]} ${W[1]}`);
assert.equal(Pass.phraseAt(216 * 216 * 216 - 1, 3), `${W[215]} ${W[215]} ${W[215]}`);
for (const i of [0, 5, 46655, 12345]) assert.equal(Pass.placeOf(Pass.phraseAt(i, 2)), i);
// the attacker finds a secret after exactly place + 1 tries, and gives up after trying everything
const secret = Pass.phraseAt(31000, 2);
const a = Pass.attacker(secret, 2);
let r = false; while (r === false) r = a.step(5);
assert.equal(r, true); assert.equal(a.tried(), 31001);
const b = Pass.attacker('not on the chart', 1);
let r2 = false; while (r2 === false) r2 = b.step(5);
assert.equal(r2, null); assert.equal(b.tried(), 216);
// step() gives control back when its time is up
let t = 0; const c = Pass.attacker(Pass.phraseAt(216 ** 3 - 1, 3), 3);
assert.equal(c.step(1, () => (t += 1)), false); assert.equal(c.tried(), 20000);
const rnd = Lib.fairMany();
const ph = Pass.rollPhrase(4, rnd).split(' ');
assert.equal(ph.length, 4); assert.ok(ph.every((w) => W.includes(w)));
assert.deepEqual(Pass.programRolls(7, 12), Pass.programRolls(7, 12));
assert.notDeepEqual(Pass.programRolls(7, 12), Pass.programRolls(8, 12));
assert.ok(Pass.programRolls(7, 200).every((x) => x >= 1 && x <= 6));
// time words used on the page
assert.equal(Lib.span(Pass.seconds(1, 216, 1)), 'about 4 minutes');
assert.equal(Lib.span(Pass.seconds(6, 216, 1e12)), 'about 2 minutes');
assert.equal(Lib.span(Pass.seconds(6, 7776, 1e12)), 'about 7,005 years');
assert.equal(Lib.span(Pass.seconds(6, 7776, 1)), 'more than a thousand trillion years');
assert.equal(Lib.span(Pass.seconds(4, 216, 1)), 'about 69 years');
// The page says “The guesser gets 4 or 5 right by luck”: the best of the three guessers scores between 4 and 5 on twenty fair rolls, on average.
const luck = Lib.luck(20, [1, 2, 3, 4, 5, 6], 20000);
assert.ok(luck > 4.45 && luck < 4.8, 'the guesser’s score by luck is ' + luck);
console.log('passphrase logic checks passed');
