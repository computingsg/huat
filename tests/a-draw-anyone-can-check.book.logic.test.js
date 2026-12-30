// The numbers that the books print for A draw anyone can check. Loading the file runs its own checks. The checks below
// work the same numbers out a second way: fingerprints with Node's own SHA-256 and with real Python, chances by counting
// every case, and the paper draw, the ladder and the two shuffles by trying every roll, every ladder and every pick.
// They also hold the fixed facts that the books state, and the words that the books quote from the site.
const assert = require('assert');
const crypto = require('crypto');
const { execFileSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');
const Draw = require('../a-draw-anyone-can-check/logic.js');
const F = require('../a-draw-anyone-can-check/book.facts.js');
const read = (...parts) => fs.readFileSync(path.join(__dirname, '..', ...parts), 'utf8');
const sha = (text) => crypto.createHash('sha256').update(text, 'utf8').digest('hex');
const pct = (x) => Math.round(x * 100);
const range = (a, b) => Array.from({ length: b - a + 1 }, (_, i) => a + i);
const differ = (a, b) => [...a].filter((ch, i) => ch !== b[i]).length;
// the draw of the mission, written again from its six steps
const draw = (entries, secret, pub, tidy = true) => {
  const e = tidy ? entries.slice().sort() : entries.slice();
  const listPrint = sha(e.join('\n'));
  const seed = sha(secret + '|' + pub + '|' + listPrint);
  const order = e.map((x) => [sha(seed + '|' + x), x]).sort((a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0)).map((x) => x[1]);
  return { listPrint, commitment: sha(secret), order };
};

// ---- Step 2: the three sums, and the three slips ----
const SCH = F.school;
assert.deepEqual([SCH.places, SCH.applicants, SCH.groups], [60, 104, [38, 41, 15, 10]]);
assert.deepEqual([SCH.ballot.group, SCH.ballot.entries, SCH.ballot.places, SCH.taken], [2, 41, 22, 38]);
assert.deepEqual(SCH.both.lowest, [231, 820]);
assert.equal(231 * 1640, 820 * 462);                                         // 462/1640 in lowest terms
assert.deepEqual([SCH.one.pct1, SCH.both.pct1, SCH.expected, SCH.expectedBoth], [53.7, 28.2, 5366, 2817]);
assert.deepEqual([SCH.slips.everyApplicant.count, SCH.slips.wholeSchool.count, SCH.slips.sameTwice.count], [2115, 5769, 2879]);
// counting every pair of winners' places: of the 41 × 40 ordered pairs of entries, how many are both among the 22?
let bothIn = 0;
for (const a of range(1, 41)) for (const b of range(1, 41)) if (a !== b && a <= 22 && b <= 22) bothIn += 1;
assert.equal(bothIn, SCH.both.top);
// the smallest ballot with the same catch, which the Quantum textbook lists in full
assert.deepEqual([F.tiny.sets, F.tiny.one, F.tiny.both, F.tiny.sameTwice], [['AB', 'AC', 'BC'], [2, 3], [1, 3], [4, 9]]);

// ---- where a count usually lands: the binomial rule, worked out step by step from the count before ----
const spreadOf = (n, p) => { const out = [Math.exp(n * Math.log(1 - p))]; for (let k = 1; k <= n; k++) out.push(out[k - 1] * ((n - k + 1) / k) * (p / (1 - p))); return out; };
const ten = spreadOf(10, 22 / 41), tenBoth = spreadOf(10, 231 / 820);
const share = (d, a, b) => pct(d.slice(a, b + 1).reduce((x, y) => x + y, 0));
assert.deepEqual([F.cards.usual.one.low, F.cards.usual.one.high, F.cards.usual.one.in100], [3, 8, share(ten, 3, 8)]);
assert.deepEqual([F.cards.usual.both.low, F.cards.usual.both.high, F.cards.usual.both.in100], [1, 5, share(tenBoth, 1, 5)]);
// 10,000 ballots: the spread is the square root of n × p × (1 − p), and about 95 runs in 100 land within two spreads
for (const [u, p] of [[SCH.usual.one, 22 / 41], [SCH.usual.both, 231 / 820]]) {
  const mean = 10000 * p, spread = Math.sqrt(10000 * p * (1 - p));
  assert.ok(Math.abs(u.low - (mean - 1.96 * spread)) <= 5 && Math.abs(u.high - (mean + 1.96 * spread)) <= 5);
  assert.ok(u.in100 >= 93 && u.in100 <= 97);
}
assert.deepEqual([SCH.usual.one.low, SCH.usual.one.high, SCH.usual.both.low, SCH.usual.both.high], [5270, 5460, 2730, 2910]);
assert.ok(F.cards.big.one >= SCH.usual.one.low && F.cards.big.one <= SCH.usual.one.high);
assert.deepEqual([F.cards.wen.one, F.cards.all.one, F.cards.all.runs, F.cards.least, F.cards.most], [8, 84, 160, 3, 8]);

// ---- a fingerprint by hand ----
const CO = F.code;
const codeOf = (list) => list.reduce((c, x) => (c * 3 + x) % 1000, 1);
assert.deepEqual([codeOf(CO.list), codeOf(CO.changed.list), codeOf(CO.forged.list)], [915, 916, 915]);
// every pair of numbers up to 40 that keeps the code, in place of 20 and 27
const twins = [];
for (const a of range(1, 40)) for (const b of range(1, 40)) if (codeOf([3, 8, 14, a, b]) === 915) twins.push([a, b]);
assert.equal(twins.length, CO.twins);
assert.ok(twins.every(([a, b]) => 3 * a + b === 87));                        // the Solutions book: "3 times the first plus the second is still 87"
assert.ok(twins.some(([a, b]) => a === 21 && b === 24) && twins.some(([a, b]) => a === 20 && b === 27));

// ---- the draw on paper: every roll, and every sealed number ----
const V = F.envelope;
const rolls = [];
for (const a of range(1, 6)) for (const b of range(1, 6)) rolls.push(10 * a + b);
assert.equal(rolls.length, V.rolls);
const stopAt = (sum, n) => ((sum - 1) % n) + 1;
const placesFrom = (s, n, k) => range(0, k - 1).map((i) => ((s - 1 + i) % n) + 1);
assert.equal(stopAt(V.secret + V.pub, 12), V.stop);
assert.deepEqual(placesFrom(V.stop, 12, 5), V.winners);
assert.deepEqual([stopAt(21 + 63, 12), stopAt(8 + 14, 12)], [12, 10]);        // the two other draws that the Solutions book shows
assert.deepEqual([placesFrom(12, 12, 5), placesFrom(10, 12, 5)], [[12, 1, 2, 3, 4], [10, 11, 12, 1, 2]]);
// a list is fair to each entry when every entry comes first for the same number of rolls, whatever was sealed
const even = (n) => range(1, 100).every((s) => { const c = Array(n).fill(0); rolls.forEach((r) => { c[stopAt(s + r, n) - 1] += 1; }); return c.every((x) => x === c[0]); });
assert.deepEqual(range(2, 36).filter(even), V.evenSizes);
const tenStarts = Array(10).fill(0); rolls.forEach((r) => { tenStarts[stopAt(1 + r, 10) - 1] += 1; });
assert.deepEqual([...tenStarts].sort(), [...V.ten.starts].sort());
assert.equal(tenStarts.filter((x) => x === 0).length, V.ten.never);
// two entries that are d apart on the list of 12: in how many of the 12 starts do both get a place?
for (const { apart, both } of V.pairs) assert.equal(range(1, 12).filter((s) => { const w = placesFrom(s, 12, 5); return w.includes(1) && w.includes(1 + apart); }).length, both);
assert.equal(5 * 4 * 33, 12 * 11 * 5);                                       // 5/12 × 4/11 = 5/33, the chance for any pair in the page's draw
// the three sums of the cheating page
assert.deepEqual(range(1, 100).filter((s) => stopAt(s, 12) === 3), V.alone);
assert.deepEqual(range(1, 100).filter((s) => stopAt(s + 42, 12) === 3), V.late.first);
assert.deepEqual(rolls.filter((r) => stopAt(9 + r, 12) === 3), V.sealedFirst.rolls);

// ---- the sample draw, with Node's own SHA-256 ----
const SMP = F.sample;
const mine = draw(SMP.entries, SMP.secret, SMP.pub);
assert.deepEqual([mine.listPrint, mine.commitment, mine.order.slice(0, 5)], [SMP.listPrint, SMP.commitment, SMP.winners]);
assert.deepEqual(SMP.winners, ['E09', 'E02', 'E06', 'E03', 'E08']);
const moved = draw(SMP.entries.map((e) => (e === 'E12' ? 'E13' : e)), SMP.secret, SMP.pub);
assert.deepEqual([moved.order.slice(0, 5), differ(moved.listPrint, SMP.listPrint)], [SMP.changed.winners, SMP.changed.differ]);
const other = draw(SMP.entries, SMP.otherSecret.secret, SMP.pub);
assert.deepEqual([other.order.slice(0, 5), differ(other.commitment, SMP.commitment), other.listPrint === SMP.listPrint], [SMP.otherSecret.winners, SMP.otherSecret.differ, true]);
const rolled = draw(SMP.entries, SMP.secret, SMP.otherPub.pub);
assert.deepEqual([rolled.order.slice(0, 5), rolled.commitment === SMP.commitment, rolled.listPrint === SMP.listPrint], [SMP.otherPub.winners, true, true]);
assert.deepEqual([SMP.changed.prints, SMP.otherSecret.prints, SMP.otherPub.prints], [[true, false, true], [false, true, true], [false, false, true]]);
assert.equal(Math.round((5 * 5) / 12), 2);                                   // "chance alone would give about two" winners in common
// Adi's bug: without line 12 the list stays as it was typed
const bug = draw(F.bug.typed, SMP.secret, SMP.pub, false);
assert.deepEqual([bug.listPrint, bug.commitment, bug.order.slice(0, 5)], [F.bug.listPrint, SMP.commitment, F.bug.winners]);
// the lines of the program that the books name
const py = SMP.python.split('\n');
assert.equal(py.length, 25);
assert.ok(py[8].startsWith('secret = ') && py[9].startsWith('public = ') && py[7].startsWith('places = ') && py[11] === 'entries.sort()');
assert.ok(py[12].startsWith('list_print = ') && py[13].startsWith('commitment = ') && py[14].startsWith('seed = ') && py[19] === 'scores.sort()');
assert.ok(py[5].startsWith('entries = [') && py[18].includes('scores.append('));

// ---- the same, with real Python: the program as printed, Adi's bug, the story's draw, and an entry typed twice ----
const RL = F.real;
const runPython = (edit) => {
  const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'draw-book-')), 'draw.py');
  fs.writeFileSync(file, edit(SMP.python) + '\n');
  return execFileSync('python3', [file], { encoding: 'utf8' }).trim().split('\n');
};
const winnersOf = (out) => out.slice(2).map((l) => l.split(' ')[1]);
const swapIn = (src, from, to) => { assert.ok(src.includes(from), 'the program no longer has: ' + from); return src.replace(from, to); };
const listOf = (entries) => 'entries = [' + entries.map((e) => JSON.stringify(e)).join(', ') + ']';
const oldList = py.slice(5, 7).join('\n');
const asPrinted = runPython((s) => s);
assert.deepEqual([asPrinted[0], asPrinted[1], winnersOf(asPrinted)], ['List: ' + SMP.listPrint, 'Commitment: ' + SMP.commitment, SMP.winners]);
const adi = runPython((s) => swapIn(swapIn(s, oldList, listOf(F.bug.typed)), 'entries.sort()\n', ''));
assert.deepEqual([adi[0], adi[1], winnersOf(adi)], ['List: ' + F.bug.listPrint, 'Commitment: ' + SMP.commitment, F.bug.winners]);
const story = (entries) => runPython((s) => swapIn(swapIn(swapIn(s, oldList, listOf(entries)), 'secret = "' + SMP.secret + '"', 'secret = "' + RL.secret + '"'), 'public = "' + SMP.pub + '"', 'public = "' + RL.pub + '"'));
const first = story(SMP.entries), second = story([...SMP.entries, RL.late]);
assert.deepEqual([first[0], first[1], winnersOf(first)], ['List: ' + RL.first.listPrint, 'Commitment: ' + RL.commitment, RL.first.winners]);
assert.deepEqual([second[0], second[1], winnersOf(second)], ['List: ' + RL.second.listPrint, 'Commitment: ' + RL.commitment, RL.second.winners]);
assert.equal(differ(RL.first.listPrint, RL.second.listPrint), RL.second.differ);
assert.equal(RL.second.winners.indexOf(RL.late) + 1, RL.latePlace);
assert.equal(RL.first.winners.filter((e) => RL.second.winners.includes(e)).length, RL.shared);
assert.deepEqual([RL.before, RL.one, RL.dice.join(''), RL.secret.length], [[5, 12], [5, 13], RL.pub, 32]);
assert.ok(/^[0-9a-f]{32}$/.test(RL.secret));                                 // as Python's secrets.token_hex(16) makes one
// an entry typed twice gets two rows with the same score, and with a space it is a new entry
const twice = winnersOf(runPython((s) => swapIn(swapIn(s, oldList, listOf([...SMP.entries, 'E07'])), 'places = 5', 'places = 13')));
assert.equal(Math.abs(twice.indexOf('E07') - twice.lastIndexOf('E07')), 1);
const RV = F.review;
const fourDice = [];
for (const a of range(1, 6)) for (const b of range(1, 6)) for (const c of range(1, 6)) for (const d of range(1, 6)) fourDice.push('' + a + b + c + d);
assert.equal(fourDice.length, RV.rolls);
assert.equal(fourDice.filter((r) => draw(SMP.entries, SMP.secret, r).order.slice(0, 5).includes('E07')).length, RV.once);
assert.equal(fourDice.filter((r) => draw([...SMP.entries, 'E07 '], SMP.secret, r).order.slice(0, 5).some((e) => e.trim() === 'E07')).length, RV.spaced);
assert.deepEqual([RV.once, RV.spaced, RV.oncePct, RV.spacedPct, RV.fair], [532, 831, 41, 64, 540]);
assert.deepEqual(Draw.cleanList([...SMP.entries, 'E07 '].join('\n')).dup, ['E07']);   // the page drops the space, and flags the repeat

// ---- choosing the secret to suit a friend, on the site ----
const RIG = F.rig;
assert.ok(RIG.secret === 'secret-8' && RIG.tries === 8 && RIG.friend === 'E07');
SMP.entries.forEach((e, i) => {
  const firstFit = range(1, 200).find((k) => draw(SMP.entries, 'secret-' + k, '').order[0] === e);
  assert.equal(firstFit, RIG.triesEach[i], 'tries for ' + e);
});
assert.equal(draw(SMP.entries, RIG.secret, RIG.pub).order.indexOf(RIG.friend) + 1, RIG.place);
assert.equal(fourDice.filter((r) => draw(SMP.entries, RIG.secret, r).order[0] === RIG.friend).length, RIG.first);

// ---- the small program by hand, and the three checks ----
const HD = F.hand;
let last = HD.start; const made = [];
for (let i = 0; i < 12; i++) { last = (last * 21 + 7) % 100; made.push(last); }
assert.deepEqual(made, HD.values);
assert.deepEqual(made.map((x) => x % 10), HD.units);
assert.ok(HD.units.every((u, i) => i === 0 || u === (HD.units[i - 1] + 7) % 10));   // "each last digit is 7 more than the one before"
assert.deepEqual(HD.units.slice(10), HD.units.slice(0, 2));                  // "after ten steps it starts again"
assert.equal(new Set(HD.units.slice(0, 10)).size, 10);
const SRC = F.sources;
assert.deepEqual([SRC.fair.same1, SRC.fair.apart1], [Math.round(59 / 10 * 10) / 10, Math.round(59 * 18 / 100 * 10) / 10]);   // 18 of the 100 pairs of digits are one apart
assert.deepEqual([SRC.die.same, SRC.die.apart], [Math.round(59 / 6), Math.round(59 * 10 / 36)]);
assert.equal(SRC.noneSame, Math.round(1000 * Math.pow(0.9, 59)));
// What luck gives a guesser on a fair row of 60. One guesser who is chosen beforehand is right one time in ten of the 59 guesses.
// The best of the page's three rules is picked after the row is known, so luck gives it more. A second run, with its own
// random numbers and its own three rules, gives the two averages again.
assert.deepEqual([SRC.fair.one, SRC.fair.luck], [Math.round(59 / 10), 8]);
{
  let seed = 2027; const rnd = (n) => { seed = (Math.imul(seed, 1103515245) + 12345) >>> 0; return Math.floor((seed / 4294967296) * n); };
  const ROWS = 20000; let one = 0, best = 0;
  for (let t = 0; t < ROWS; t++) {
    const a = Array.from({ length: 60 }, () => rnd(10)), used = Array(10).fill(0); let same = 0, up = 0, least = 0;
    used[a[0]] += 1;
    for (let i = 1; i < a.length; i++) {
      if (a[i] === a[i - 1]) same += 1;
      if (a[i] === (a[i - 1] + 1) % 10) up += 1;
      let g = 0; for (let d = 1; d < 10; d++) if (used[d] < used[g]) g = d;
      if (a[i] === g) least += 1;
      used[a[i]] += 1;
    }
    one += same; best += Math.max(same, up, least);
  }
  assert.ok(Math.abs(one / ROWS - 5.9) < 0.1 && Math.abs(best / ROWS - 7.93) < 0.1, `luck: one rule ${one / ROWS}, the best of three ${best / ROWS}`);
}
assert.deepEqual([SRC.person.same, SRC.person.apart, SRC.person.best, SRC.program.same, SRC.program.apart, SRC.program.best, SRC.start], [0, 10, 14, 3, 13, 11, 2027]);
const neighbours = (digits) => [range(1, digits.length - 1).filter((i) => digits[i] === digits[i - 1]).length, range(1, digits.length - 1).filter((i) => Math.abs(digits[i] - digits[i - 1]) === 1).length];
assert.deepEqual(neighbours(SRC.person.digits), [SRC.person.same, SRC.person.apart]);
assert.deepEqual(neighbours(SRC.program.digits), [SRC.program.same, SRC.program.apart]);

// ---- the two shuffles: every way that each can go ----
const SHF = F.shuffles;
const picks = (sizes) => sizes.reduce((all, n) => all.flatMap((p) => range(0, n - 1).map((j) => [...p, j])), [[]]);
const tally = (ends) => SHF.orders.map((o) => ends.filter((e) => e === o).length);
const endsA = picks([3, 3, 3]).map((js) => { const x = ['A', 'B', 'C']; js.forEach((j, i) => { [x[i], x[j]] = [x[j], x[i]]; }); return x.join(''); });
const endsB = picks([3, 2]).map((js) => { const x = ['A', 'B', 'C']; js.forEach((j, k) => { const i = 2 - k; [x[i], x[j]] = [x[j], x[i]]; }); return x.join(''); });
assert.deepEqual([endsA.length, tally(endsA)], [27, SHF.a.share]);
assert.deepEqual([endsB.length, tally(endsB)], [6, SHF.b.share]);
assert.deepEqual(SHF.a.rows.map((r) => r.order), endsA);
assert.deepEqual(SHF.b.rows.map((r) => r.order), endsB);
assert.deepEqual(SHF.expectA, SHF.a.share.map((x) => Math.round((60000 * x) / 27)));
// "from three names on it never does": n to the power n is not shared equally among the n! orders
const fact = (n) => (n <= 1 ? 1n : BigInt(n) * fact(n - 1));
for (const n of range(3, 30)) assert.ok((BigInt(n) ** BigInt(n)) % fact(n) !== 0n);
assert.equal((2n ** 2n) % fact(2), 0n);

// ---- the ladder: every walker, and every ladder with three, four and eight legs ----
const LD = F.ladder;
const walk = (legs, line) => legs.reduce((at, g) => (at === g ? g + 1 : at === g + 1 ? g : at), line);
assert.deepEqual(range(1, 5).map((l) => walk(LD.legs, l)), LD.ends);
assert.deepEqual(range(1, 5).map((l) => walk(LD.drawn, l)), LD.drawnEnds);
assert.deepEqual([LD.ends, LD.drawnEnds], [[4, 3, 5, 1, 2], [3, 1, 5, 2, 4]]);
assert.deepEqual(range(1, 5).map((l) => walk(LD.open.legs, l)), LD.open.ends);
assert.equal(walk([...LD.open.legs, LD.open.extra], LD.open.want.line), LD.open.want.lot);
const ladders = (n) => (n === 0 ? [[]] : ladders(n - 1).flatMap((s) => [1, 2, 3, 4].map((g) => [...s, g])));
const endsOfLine1 = (n) => { const all = ladders(n); return range(1, 5).map((lot) => pct(all.filter((legs) => walk(legs, 1) === lot).length / all.length)); };
assert.deepEqual(endsOfLine1(4), LD.random[0].ends);
assert.deepEqual(endsOfLine1(8), LD.random[1].ends);
assert.deepEqual(ladders(4).filter((legs) => walk(legs, 1) === 5), [[1, 2, 3, 4]]);
assert.equal(ladders(3).filter((legs) => walk(legs, 1) === 5).length, 0);
assert.deepEqual([LD.reach.four.ways, LD.reach.four.of, LD.reach.three], [1, 256, 0]);
// a chance that rounds to 0 is not nothing: with four legs, lot 5 has 1 ladder in 256, and the guide's table says “less than 1”
assert.deepEqual(LD.random.map((r) => r.tiny.map(Number).join('')), ['00001', '00000', '00000', '00000']);
assert.equal(ladders(4).filter((legs) => walk(legs, 1) === 5).length / ladders(4).length, 1 / 256);
assert.ok(LD.random.every((r) => r.ends.every((e, i) => e > 0 || r.tiny[i])), 'no chance in the table is exactly nothing');
// the five visitors and their host families, by the ladder
assert.deepEqual(F.matched.map((x) => x.host), LD.ends.map((lot) => RL.second.winners[lot - 1]));
assert.equal(F.matched[0].host, RL.late);                                    // in the story, Seoyeon's line ends at the family that joined late

// ---- guessing a secret from its fingerprint ----
const GS = F.guess;
assert.equal(GS.tries, GS.drinks * GS.numbers);
assert.equal(GS.seconds, GS.tries / GS.rate);
assert.equal(GS.chart.count, 216 ** 4);
assert.equal(GS.chart.minutes, Math.round(216 ** 4 / GS.rate / 60));
const keys = 16n ** 32n, year = 31557600n;                                   // seconds in a year of 365.25 days
assert.equal(String(keys).length, GS.hex.digits);
assert.equal(String(keys / 1000000n / year).length, GS.hex.slowYearsDigits);
assert.equal(String(keys / 1000000000000n / year).length, GS.hex.fastYearsDigits);
assert.equal(sha(GS.secret), SMP.commitment);                                // the sample secret is the drink and four digits that the page uses
assert.ok(/^[a-z]+-[a-z]+-\d{4}$/.test(GS.secret));
// the very fast attacker of Stage 4 is the same one, with the same words
const RAP = require('../roll-a-passphrase/book.facts.js');
assert.equal(RAP.counts.fastSays, GS.chart.fastSays);
assert.equal(RAP.chart.blocks.flat(2).length, GS.chart.size);                  // the small chart of Stage 4 has 216 words
assert.equal(new Set(RAP.chart.blocks.flat(2)).size ** 4, GS.chart.count);
assert.equal(RAP.counts.small[3].count, GS.chart.count.toLocaleString('en-US'));

// ---- the open twist with three hundred entries: numbers sort as text ----
assert.deepEqual([...F.sortTrap.typed].sort(), F.sortTrap.sorted);
assert.deepEqual([...F.sortTrap.padded].sort(), F.sortTrap.padded);
assert.equal(execFileSync('python3', ['-c', 'print(sorted(["E1", "E2", "E10", "E100"]))'], { encoding: 'utf8' }).trim(), "['E1', 'E10', 'E100', 'E2']");

// ---- fixed facts that the books state. Sources: NIST's release of 11 June 2025, and Wikipedia's article SHA-2 ----
assert.deepEqual(F.beacon, { opened: 'June 2025', perSecond: 250000, bits: 512, days: 40, tries: 7454, made: 7434, none: 20, pct1: 99.7 });
assert.equal(F.beacon.tries - F.beacon.made, F.beacon.none);
assert.equal(Math.round((1000 * F.beacon.made) / F.beacon.tries) / 10, F.beacon.pct1);
assert.deepEqual(F.sha, { name: 'SHA-256', published: 2001, characters: 64, older: 'SHA-1', olderShown: 2017 });
assert.equal(sha('').length, F.sha.characters);

// ---- the words that the books quote from the site, and what the guide says about it ----
const page = read('a-draw-anyone-can-check', 'mission.js');
for (const words of ['Make a secret for me', 'Lib.fairHex(16)', 'Check your answers', 'The practice draw', 'Now write it yourself', 'A shuffle that looks fair',
  'Choose the secret to suit a friend', 'Swap with a classmate', 'Run the real draw', 'One page for parents', 'Answers for Step 2', 'With no devices']) {
  assert.ok(page.includes(words), 'the books name a part of the site: ' + words);
}
assert.ok(read('a-draw-anyone-can-check', 'logic.js').includes("'secret-' + i"));   // "the page tries secret-1, secret-2 and so on"
// The Teaching guide says that the record of the mission stays in the learner's own browser.
for (const dir of ['a-draw-anyone-can-check', 'shared']) {
  for (const f of fs.readdirSync(path.join(__dirname, '..', dir)).filter((x) => x.endsWith('.js') && x !== 'book.facts.js')) {
    assert.ok(!/\bfetch\s*\(|XMLHttpRequest|sendBeacon|WebSocket|EventSource/.test(read(dir, f)), dir + '/' + f + ' sends something out of the browser');
  }
}
console.log('a-draw-anyone-can-check book facts: all checks passed');
