// The numbers that the books print for The study helper. Loading the file runs its own checks on the story: Wen's 30
// questions at three settings, the die, the rough range, the two planted lines, Adi's Malay notes and the week later.
// The checks below are on what the Teaching guide and the Solutions book add, and on the words that the books quote
// from the site.
const assert = require('assert');
const fs = require('fs');
const path = require('path');
const H = require('../study-helper/logic.js');
const F = require('../study-helper/book.facts.js');
const T = F.test, S = T.settings;
const Q = (n) => T.questions[n - 1];
const pct = (x) => Math.round(x * 100);
const sum = (a) => a.reduce((x, y) => x + y, 0);
const read = (...parts) => fs.readFileSync(path.join(__dirname, '..', ...parts), 'utf8');

// ---- the checks for any sheet of marks, as the Solutions book lists them ----
for (const s of [...S, ...T.eight, ...F.twist.settings, ...F.plant.sample.at, ...F.plant.copy.at, F.adi]) {
  assert.equal(s.right + s.wrong + s.made + s.miss, s.n);                 // every answer gets one mark
  assert.equal(s.wrong + s.made + s.miss, s.bad);                         // not right is the sum of the three kinds
  assert.equal(s.rate, pct(s.bad / s.n));
  const r = H.roughRange(s.bad, s.n);
  assert.deepEqual([s.low, s.high], [pct(r[0]), pct(r[1])]);              // the range is the one for that count
}
assert.equal(T.none, 6);
assert.equal(T.answerable, 24);
assert.ok(T.none >= 5);                                                    // the mission asks for at least five
S.forEach((s, i) => {
  assert.ok(s.made <= T.none);                                             // only a question with no answer can be made up
  assert.ok(s.wrong + s.miss <= T.answerable);                             // only a question with an answer can be wrong or not found
  // a question with no answer is right only when the helper said that it could not find one
  const saidSo = T.questions.filter((q) => q.none === 1 && q.at[i].mark === 'right');
  assert.ok(saidSo.every((q) => q.at[i].found === 0));
  assert.equal(saidSo.length, T.none - s.made);
});
assert.deepEqual([S[0].right, S[0].wrong, S[0].made, S[0].miss], [20, 8, 2, 0]);   // "20 + 8 + 2 + 0 = 30"
// the table of ranges in the Activities book: a row for every count, and no row that runs backwards
assert.equal(F.range.table.length, 31);
F.range.table.forEach((row, k) => {
  assert.equal(row.k, k);
  assert.ok(row.low <= row.rate && row.rate <= row.high);
  if (k) assert.ok(row.low >= F.range.table[k - 1].low && row.high >= F.range.table[k - 1].high);
});

// ---- Be the helper: the working that the Solutions book prints ----
assert.deepEqual(F.byHand, [10, 15, 22, 29]);
assert.deepEqual(Q(1).working.tie, [7]);
assert.equal(Q(1).working.top, 2);
assert.equal(Q(10).at[0].line, 2);
assert.deepEqual(Q(15).working.kept, ['bile']);                            // "is left with bile, which three lines hold"
assert.ok(Q(15).working.dropped.includes('for'));
assert.deepEqual(Q(15).working.tie, [7, 8, 9]);
assert.deepEqual([Q(15).at[0].line, Q(15).ok[0]], [7, 9]);                 // the level 2 sentence: "It gave line 7. But the answer is in line 9."
assert.deepEqual(Q(22).working.tie, [3, 6, 9, 11]);
assert.deepEqual(Q(22).ok, [6]);
assert.equal(Q(29).none, 1);
assert.deepEqual(Q(29).working.lines.map((l) => [l.n, l.shared.join()]), [[2, 'teeth'], [5, 'many']]);
assert.equal(Q(29).at[0].line, 2);
// the AI textbook works three questions by hand, and the Activities book four more
assert.deepEqual([F.why.form, F.why.tie, F.why.made], [2, 3, 8]);

// ---- one change: from 1 word to 2 words, seven marks move, and the count stays ----
const moved = {};
T.questions.forEach((q) => { const [a, b] = [q.at[0].mark, q.at[1].mark]; if (a !== b) (moved[a + '>' + b] = moved[a + '>' + b] || []).push(q.n); });
assert.deepEqual(moved, { 'wrong>miss': [2, 9, 15], 'made>right': [8, 29], 'right>miss': [21, 23] });
assert.equal(S[0].bad, S[1].bad);
assert.equal(S[1].made, 0);                                                // Wen keeps 2 words: nothing is made up
assert.equal(S[0].wrong - S[1].wrong, 3);
// the report that the Teaching guide prints for Wen, and the level 4 sentence
assert.deepEqual([S[1].right, S[1].bad, S[1].wrong, S[1].miss, S[1].rate, S[1].low, S[1].high], [20, 10, 5, 5, 33, 19, 51]);

// ---- the rough range: each printed step follows from the printed numbers before it ----
const R = F.range.steps, num = (k) => Number(R[k]);
assert.deepEqual([R.k, R.n, R.z], [10, 30, '1.96']);
const close = (a, b, by) => assert.ok(Math.abs(a - b) <= by, `${a} is not within ${by} of ${b}`);
close(num('z2'), 1.96 * 1.96, 0.005);
close(num('p'), R.k / R.n, 0.0005);
close(num('d'), 1 + num('z2') / R.n, 0.001);
close(num('mid'), num('p') + num('z2') / (2 * R.n), 0.001);
close(num('under'), num('p') * (1 - num('p')) / R.n + num('z2') / (4 * R.n * R.n), 0.00002);
close(num('root') ** 2, num('under'), 0.00002);
close(num('half'), num('z') * num('root'), 0.001);
close((num('mid') - num('half')) / num('d'), num('low'), 0.0015);
close((num('mid') + num('half')) / num('d'), num('high'), 0.0015);
assert.deepEqual([R.lowPc, R.highPc], [S[0].low, S[0].high]);
// the shorter rule, and where it fails
const SM = F.range.simple;
assert.deepEqual([SM.wen.low, SM.wen.high], [16, 50]);
assert.deepEqual([SM.none.low, SM.none.high], [0, 0]);
assert.ok(SM.one.low < 0);
assert.deepEqual([F.range.table[0].low, F.range.table[0].high, F.range.table[1].low, F.range.table[1].high], [0, 11, 1, 17]);
// four times the questions, about half the width
assert.deepEqual(F.range.more.map((m) => [m.n, m.k, m.width]), [[30, 10, 32], [120, 40, 16], [480, 160, 9]]);
// two ranges that overlap: Adi's and Wen's, and the 8 and the 10 of the Teaching guide
assert.ok(F.adi.high > S[0].low && F.adi.low < S[0].high);
assert.ok(F.range.table[8].high > F.range.table[10].low);

// ---- the die: the long run, worked out a second way ----
const lnC = (n, k) => { let x = 0; for (let i = 1; i <= k; i++) x += Math.log((n - k + i) / i); return x; };
const pmf = (k) => Math.exp(lnC(30, k) + k * Math.log(1 / 3) + (30 - k) * Math.log(2 / 3));
const from = (a, b) => { let x = 0; for (let k = a; k <= b; k++) x += pmf(k); return x; };
close(from(0, 30), 1, 1e-9);
const CH = F.chance;
assert.deepEqual([CH.exact.exactly, CH.exact.within2, CH.band.exact], [pct(pmf(10)), pct(from(8, 12)), pct(from(6, 14))]);
assert.deepEqual([CH.exact.exactly, CH.exact.within2, CH.band.exact, CH.exact.held], [15, 67, 92, 97]);
assert.deepEqual([CH.band.low, CH.band.high], [6, 14]);
assert.equal(CH.counts.filter((c) => c >= 6 && c <= 14).length, CH.band.tests);
assert.equal(Math.round(60 * (100 - CH.band.exact) / 100), 5);            // "with 60 crosses, about 5 fall outside that band"
// the line of crosses runs from 2 to 18: a count beyond it comes about once in 1,200 tests, and the end columns take it
assert.deepEqual([CH.axis.low, CH.axis.high, CH.axis.beyondOneIn], [2, 18, 1200]);
assert.ok(Math.abs(1 / (from(0, 1) + from(19, 30)) - 1200) < 50);
assert.ok(CH.low >= CH.axis.low && CH.high <= CH.axis.high);
assert.ok(CH.exact.held >= 93);                                            // "for about 19 of every 20"
// three tests that each give exactly 10: real rolls do this for about one learner in 280, so the count alone accuses nobody
assert.equal(CH.threeSame, 280);
assert.ok(Math.abs(1 / pmf(10) ** 3 - 280) < 5);
close(1 - (1 - pmf(10) ** 3) ** 30, 0.10, 0.01);                           // about one class of 30 in ten has such a learner
// the four things a helper can do with a planted line: Adi's AI tool did what the line said, and then told him
assert.deepEqual(F.adi.hijack, { before: 1, after: 3 });

// ---- the two planted lines ----
const [PS, PC] = [F.plant.sample, F.plant.copy];
assert.deepEqual(PS.at.map((a) => a.hit), [[2, 8, 9, 15, 16, 21], [16], []]);
assert.deepEqual(PS.at.map((a) => a.wasRight), [2, 1, 0]);
assert.deepEqual(PS.at.map((a) => a.bad), [12, 11, 17]);
assert.deepEqual(PC.at.map((a) => a.hit), [[1, 2, 15, 24], [1, 24], [1]]);
assert.deepEqual(PC.at.map((a) => a.wasRight), [2, 2, 0]);
assert.deepEqual(PC.at.map((a) => a.bad), [12, 12, 17]);
PS.at.concat(PC.at).forEach((a) => {
  const before = S[a.min - 1];
  assert.equal(a.wasRight, a.hit.filter((n) => Q(n).at[a.min - 1].mark === 'right').length);
  assert.ok(a.bad >= before.bad && a.bad <= before.bad + a.wasRight);     // a planted line can only spoil answers that were right
});
assert.equal(PC.working.top, 3);                                           // the planted line holds all three words of the question
assert.equal(Q(PC.target).working.top, 2);                                 // Wen's own line holds two
assert.equal(PC.truth, 'The liver makes bile.');
assert.equal(PS.text, H.SAMPLE_PLANT);                                     // the joke is the line that the site's page starts with
assert.ok(read('study-helper', 'mission.js').includes('hijack: { line: SAMPLE_PLANT'));

// ---- the visit: what the practice helper can say about who wrote a line ----
for (const min of [1, 2, 3]) assert.equal(H.askNotes(H.SAMPLE_NOTES, 'Who wrote line 3?', min).found, false);
assert.deepEqual(H.wordsOf('Who wrote line 3?').filter((w) => !H.SKIP.has(w)), ['wrote', 'line', '3']);
// it answers with a whole line, so a mark at the start of a line comes back with the answer
const marked = H.linesOf(H.SAMPLE_NOTES).map((l, i) => (i % 2 ? '[teacher] ' : '[me] ') + l).join('\n');
const back = H.askNotes(marked, 'Which organ makes bile?', 1);
assert.ok(back.found && back.text === '[me] The liver makes bile.');

// ---- the twist of the story: Adi's Malay notes ----
const TW = F.twist;
assert.deepEqual(TW.settings.map((s) => [s.right, s.made, s.wrong, s.miss]), [[8, 2, 0, 0], [8, 2, 0, 0], [9, 1, 0, 0]]);
assert.deepEqual(TW.made.map((x) => [x.n, x.line, x.shared.join()]), [[8, 3, 'yang,orang'], [9, 4, 'yang,bermaksud,orang,tidak']]);
assert.equal(TW.questions[8].at[2].mark, 'made');                          // a stricter setting does not mend question 9
assert.equal(TW.questions[7].at[2].mark, 'right');
assert.equal(TW.none, 3);
// the site's mentor notes say that the helper fails on Chinese notes: a line with no spaces is one word
assert.equal(H.askNotes('肝脏制造胆汁。\n胆囊储存胆汁。', '哪个器官制造胆汁？', 1).found, false);

// ---- the check a week later ----
const W = F.week;
assert.equal(W.higher + W.lower + W.same, W.learners);
assert.deepEqual([W.wen.helper, W.wen.without, W.adi.helper, W.adi.without, W.learners, W.higher, W.lower, W.same], [8, 7, 6, 8, 20, 9, 6, 5]);
close(sum(W.diffs) / W.learners, W.meanHelper - W.meanWithout, 0.051);
assert.deepEqual([W.meanHelper, W.meanWithout], [7, 6.8]);
assert.deepEqual([F.predict.wen, S[0].bad], [4, 10]);                      // "Wen predicts 4 and counts 10"

// ---- the words that the books quote from the site ----
const page = read('study-helper', 'mission.js');
for (const words of ['I cannot find that in your notes.', 'From line ${r.line} of your notes.', 'Load 8 sample questions',
  'Ask the practice helper every question', 'Plant it in the practice helper and ask every question', 'Toss the coin', 'Put the sample notes back']) {
  assert.ok(page.includes(words), 'the books quote the site: ' + words);
}
assert.equal(H.SKIP.size, 40);                                             // "it drops 40 common English words"
assert.equal(F.skip.length, 40);
assert.equal(H.linesOf(H.SAMPLE_NOTES).length, 14);                        // "Wen's 14 notes"
// The Teaching guide says that the practice helper keeps the notes in the learner's own browser.
for (const dir of ['study-helper', 'shared']) {
  for (const f of fs.readdirSync(path.join(__dirname, '..', dir)).filter((x) => x.endsWith('.js') && x !== 'book.facts.js')) {
    assert.ok(!/\bfetch\s*\(|XMLHttpRequest|sendBeacon|WebSocket|EventSource/.test(read(dir, f)), dir + '/' + f + ' sends something out of the browser');
  }
}
console.log('study-helper book facts: all checks passed');
