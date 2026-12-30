'use strict';
// The numbers that this mission's book pages print. Each one is worked out here by the mission's own sums in logic.js
// and shared/lib.js, so a page of a book cannot disagree with the site. books/tools/outline.js copies the result to
// books/gen/a-draw-anyone-can-check.json. The school, the class's card deals, Adi's row of digits, the story's own
// draw and its ladder are made up for the books. No class has run them, and nothing here tests MOE's ballot.
const D = require('./logic.js');
const L = require('../shared/lib.js');
const { roughRange } = require('../study-helper/logic.js'); // the rough range that the AI textbook teaches in Part 1
const fail = (why) => { throw new Error('a-draw-anyone-can-check/book.facts.js: ' + why); };
const sum = (a) => a.reduce((x, y) => x + y, 0);
const pct = (x) => Math.round(x * 100);
const pct1 = (x) => Math.round(x * 1000) / 10;
const gcd = (a, b) => (b ? gcd(b, a % b) : a);
const lowest = (a, b) => { const g = gcd(a, b); return [a / g, b / g]; };
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const differ = (a, b) => Array.from(a).filter((c, i) => c !== b[i]).length; // characters that are not the same, place by place
// A small generator of numbers with a seed, so that the books print the same deals and runs each time they are built.
const mulberry32 = (a) => () => { let t = (a += 0x6D2B79F5); t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const seeded = (seed) => { const g = mulberry32(seed); return (n) => Math.floor(g() * n); };
const D10 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
const range1 = (k, n) => roughRange(k, n).map(pct1);

// ---------- Step 2: the school to work out ----------
// The groups take places in the order of the page's table. The first group that does not fit goes to the ballot.
const SCHOOL = { places: 60, applicants: 104, groups: [38, 41, 15, 10] };
if (sum(SCHOOL.groups) !== SCHOOL.applicants) fail('the four groups do not add up to the applicants');
let placesLeft = SCHOOL.places, group = 0;
while (SCHOOL.groups[group] <= placesLeft) { placesLeft -= SCHOOL.groups[group]; group += 1; }
const N = SCHOOL.groups[group], K = placesLeft;
if (group !== 1 || N !== 41 || K !== 22) fail('the second group should go to a ballot of 41 entries for 22 places');
const exact = D.chances(N, K);
const RUNS = 10000;
// How far a count can stray. Each try has the same chance p, so the count of n tries follows the binomial rule.
// within() is the chance that the count lands from a to b. usual() is the range of about two spreads on each side of the
// expected count, rounded to a step, with the number of runs in 100 that land in it.
const logFact = (() => { const f = [0]; for (let i = 1; i <= RUNS; i++) f.push(f[i - 1] + Math.log(i)); return f; })();
const within = (n, p, a, b) => { let s = 0; for (let k = Math.max(0, a); k <= Math.min(n, b); k++) s += Math.exp(logFact[n] - logFact[k] - logFact[n - k] + k * Math.log(p) + (n - k) * Math.log(1 - p)); return s; };
const usual = (n, p, step) => {
  const mean = n * p, spread = Math.sqrt(n * p * (1 - p));
  const low = Math.round((mean - 1.96 * spread) / step) * step, high = Math.round((mean + 1.96 * spread) / step) * step;
  return { low, high, in100: Math.round(100 * within(n, p, low, high)) };
};
const school = {
  places: SCHOOL.places, applicants: SCHOOL.applicants, groups: SCHOOL.groups,
  taken: SCHOOL.places - K, ballot: { group: group + 1, entries: N, places: K, without: N - K },
  one: { pct: pct(exact.one), pct1: pct1(exact.one) },
  both: { second: [K - 1, N - 1], top: K * (K - 1), bottom: N * (N - 1), lowest: lowest(K * (K - 1), N * (N - 1)), pct: pct(exact.both), pct1: pct1(exact.both) },
  either: { pct: pct(exact.atLeastOne) },
  neither: { top: (N - K) * (N - K - 1), bottom: N * (N - 1), pct: pct(1 - exact.atLeastOne) },
  runs: RUNS, expected: Math.round(RUNS * exact.one), expectedBoth: Math.round(RUNS * exact.both),
  // Where the page's two counts usually land, for the mentor who checks a learner's own run.
  usual: { one: usual(RUNS, exact.one, 10), both: usual(RUNS, exact.both, 10) },
  // Three slips, each with the number of ballots in 10,000 that it predicts.
  slips: {
    everyApplicant: { top: K, bottom: SCHOOL.applicants, pct: pct(K / SCHOOL.applicants), count: Math.round((RUNS * K) / SCHOOL.applicants) },
    wholeSchool: { top: SCHOOL.places, bottom: SCHOOL.applicants, pct: pct(SCHOOL.places / SCHOOL.applicants), count: Math.round((RUNS * SCHOOL.places) / SCHOOL.applicants) },
    sameTwice: { pct1: pct1(exact.one * exact.one), count: Math.round(RUNS * exact.one * exact.one) },
  },
};
if (school.one.pct !== 54 || school.both.pct !== 28) fail('the mentor card on the site says about 54% and about 28%');
if (Math.round(school.expected / 10) * 10 !== 5370) fail('the mentor card on the site says about 5,370 ballots in 10,000');
for (const u of [school.usual.one, school.usual.both]) if (u.in100 < 93 || u.in100 > 97) fail('the usual range of a count of 10,000 ballots should hold about 95 runs in 100');
if (Math.abs(within(RUNS, exact.one, 0, RUNS) - 1) > 1e-9) fail('the chances of all the counts should add up to 1');

// A ballot small enough to list in full: every set of winners, and how many of them hold entry A, and both A and B.
const letters = (n) => Array.from({ length: n }, (_, i) => String.fromCharCode(65 + i));
const setsOf = (items, k) => (k === 0 ? [[]] : items.length < k ? [] : [...setsOf(items.slice(1), k - 1).map((s) => [items[0], ...s]), ...setsOf(items.slice(1), k)]);
const small = (n, k) => {
  const sets = setsOf(letters(n), k).map((s) => s.join(''));
  const withA = sets.filter((s) => s.includes('A')).length, withBoth = sets.filter((s) => s.includes('A') && s.includes('B')).length;
  const c = D.chances(n, k);
  if (Math.abs(withA / sets.length - c.one) > 1e-12 || Math.abs(withBoth / sets.length - c.both) > 1e-12) fail('counting the sets of winners does not agree with the rule for ' + n + ' entries');
  return { entries: n, places: k, sets, count: sets.length, withA, withBoth, one: lowest(k, n), second: lowest(k - 1, n - 1), both: lowest(withBoth, sets.length), sameTwice: lowest(k * k, n * n) };
};
const tiny = small(3, 2), yours = small(5, 2);

// ---------- Step 4, Chances: the ballot, run many times ----------
// The same steps as simulate() in logic.js, with a seed. The page uses fair numbers from the device, so its counts
// differ at every press. The books print these runs and say that they are one run each.
const ballots = (n, k, runs, rnd) => {
  const a = Array.from({ length: n }, (_, i) => i), got = [];
  for (let r = 0; r < runs; r++) {
    let w0 = false, w1 = false;
    for (let i = 0; i < k; i++) { const j = i + rnd(n - i); const t = a[i]; a[i] = a[j]; a[j] = t; if (a[i] === 0) w0 = true; else if (a[i] === 1) w1 = true; }
    got.push(w0 ? (w1 ? 2 : 1) : 0); // 0: no place for entry 1. 1: a place. 2: places for entries 1 and 2
  }
  return got;
};
const tally = (got) => { const one = got.filter((x) => x > 0).length, both = got.filter((x) => x === 2).length; return { runs: got.length, one, both, pct1: pct1(one / got.length), bothPct1: pct1(both / got.length), range: range1(one, got.length) }; };
const inside = (t) => t.range[0] <= pct1(exact.one) && pct1(exact.one) <= t.range[1];
const big = tally(ballots(N, K, RUNS, seeded(9)));
if (!inside(big) || big.one === school.expected) fail('the run of 10,000 should land near the exact chance and not on it');
// Cards by hand: 41 cards with two of them marked, and 22 dealt. Each pair of learners deals ten times.
const PAIRS = 16, DEALS = 10;
const dealt = ballots(N, K, PAIRS * DEALS, seeded(2027));
const pairs = Array.from({ length: PAIRS }, (_, p) => dealt.slice(p * DEALS, (p + 1) * DEALS));
const cards = {
  pack: N, dealt: K, deals: DEALS, pairs: PAIRS, learners: PAIRS * 2,
  wen: { got: pairs[0].map((x) => x > 0), ...tally(pairs[0]) },
  each: pairs.map((p) => p.filter((x) => x > 0).length),
  all: tally(dealt), big,
  least: Math.min(...pairs.map((p) => p.filter((x) => x > 0).length)), most: Math.max(...pairs.map((p) => p.filter((x) => x > 0).length)),
  missed: pairs.filter((p) => !inside(tally(p))).length, // pairs whose own rough range does not hold the exact chance
  // Where one pair's count of ten deals usually lands, and the count of both cards.
  usual: { one: { low: 3, high: 8, in100: Math.round(100 * within(DEALS, exact.one, 3, 8)) }, both: { low: 1, high: 5, in100: Math.round(100 * within(DEALS, exact.both, 1, 5)) } },
};
if (cards.usual.one.in100 < 90 || cards.usual.both.in100 < 90) fail('the usual ranges for ten deals should hold at least 90 pairs in 100');
if (big.one < school.usual.one.low || big.one > school.usual.one.high || big.both < school.usual.both.low || big.both > school.usual.both.high) fail('the run of 10,000 that the books print should lie in the usual range');
if (!inside(cards.all)) fail('the class’s deals should land near the exact chance');
if (!(cards.all.range[1] - cards.all.range[0] > 3 * (big.range[1] - big.range[0]))) fail('the range from the class’s deals should be much wider than the range from 10,000 ballots');

// ---------- Step 4, Draw: the sample draw ----------
const E = D.cleanList(D.SAMPLE.list).entries;
const S = D.run(E, D.SAMPLE.secret, D.SAMPLE.pub);
const winnersOf = (r, places) => r.order.slice(0, places).map((x) => x.entry);
const PLACES = D.SAMPLE.places;
if (!same(winnersOf(S, PLACES), ['E09', 'E02', 'E06', 'E03', 'E08'])) fail('the sample draw no longer gives the five winners that the page names');
if (!D.PYTHON.includes('secret = "' + D.SAMPLE.secret + '"') || !D.PYTHON.includes('public = "' + D.SAMPLE.pub + '"') || !D.PYTHON.includes('places = ' + PLACES)) fail('the Python program on the page no longer uses the sample values');
if (D.PYTHON.includes("'")) fail('the Python program now has a straight apostrophe, which the page check of the books faults');
const changedList = E.map((e) => (e === 'E12' ? 'E13' : e));
const changedSecret = D.SAMPLE.secret.replace(/5$/, '6');
if (changedSecret === D.SAMPLE.secret) fail('the sample secret no longer ends in 5');
const changedPub = D.SAMPLE.pub.replace(/1$/, '2');
if (changedPub === D.SAMPLE.pub) fail('the sample public number no longer ends in 1');
// What one changed character does to the three things that the program prints: [the list's fingerprint, the commitment, the winners].
const after = (entries, secret, pub) => { const r = D.run(entries, secret, pub); const w = winnersOf(r, PLACES); return { winners: w, shared: w.filter((e) => winnersOf(S, PLACES).includes(e)).length, prints: [r.listPrint !== S.listPrint, r.commitment !== S.commitment, !same(w, winnersOf(S, PLACES))] }; };
const sample = {
  entries: E, places: PLACES, secret: D.SAMPLE.secret, pub: D.SAMPLE.pub,
  listPrint: S.listPrint, commitment: S.commitment, seed: S.seed, order: S.order, winners: winnersOf(S, PLACES),
  python: D.PYTHON, lines: D.PYTHON.split('\n').length,
  // One character of the list changed, and one character of the secret.
  changed: { from: 'E12', to: 'E13', listPrint: D.listPrint(changedList), differ: differ(S.listPrint, D.listPrint(changedList)), ...after(changedList, D.SAMPLE.secret, D.SAMPLE.pub) },
  otherSecret: { secret: changedSecret, commitment: D.commitment(changedSecret), differ: differ(S.commitment, D.commitment(changedSecret)), ...after(E, changedSecret, D.SAMPLE.pub) },
  otherPub: { pub: changedPub, ...after(E, D.SAMPLE.secret, changedPub) },
  // The same values again give the same order.
  again: same(D.run(E, D.SAMPLE.secret, D.SAMPLE.pub), S),
};
if (sample.lines !== 25) fail('the page says that the program has 25 lines');
if (sample.changed.differ < 50 || sample.otherSecret.differ < 50) fail('a changed character should change most of a fingerprint');
// A changed list changes its fingerprint and the winners. A changed secret changes the commitment and the winners. A changed public number changes only the winners.
if (!same(sample.changed.prints, [true, false, true]) || !same(sample.otherSecret.prints, [false, true, true]) || !same(sample.otherPub.prints, [false, false, true])) fail('one changed character no longer changes what the books say it changes');
// Adi's bug in the story: no entries.sort(), and the list typed in the order in which the families signed up.
const SIGNED_UP = ['E03', 'E11', 'E01', 'E07', 'E12', 'E05', 'E09', 'E02', 'E10', 'E06', 'E04', 'E08'];
if (!same([...SIGNED_UP].sort(L.byCodePoint), E)) fail('Adi’s list should hold the same twelve entries');
const bugPrint = L.fp(SIGNED_UP.join('\n'));
const bugSeed = L.fp(D.SAMPLE.secret + '|' + D.SAMPLE.pub + '|' + bugPrint);
const bugOrder = SIGNED_UP.map((e) => [L.fp(bugSeed + '|' + e), e]).sort((a, b) => (a[0] < b[0] ? -1 : 1)).map((x) => x[1]);
const bug = { typed: SIGNED_UP, listPrint: bugPrint, commitment: D.commitment(D.SAMPLE.secret), winners: bugOrder.slice(0, PLACES), shared: bugOrder.slice(0, PLACES).filter((e) => sample.winners.includes(e)).length };
if (bug.listPrint === sample.listPrint || bug.commitment !== sample.commitment || same(bug.winners, sample.winners)) fail('Adi’s bug should change the list’s fingerprint and the winners, and leave the commitment alone');

// ---------- Step 4, Break: the organiser as the cheat ----------
const FRIEND = 'E07';
const found = D.rig(E, FRIEND, '');
const triesEach = E.map((e) => D.rig(E, e, '').tries);
// Every roll of four dice, with the secret that the organiser fixed before the roll.
const rolls = []; for (let a = 1; a <= 6; a++) for (let b = 1; b <= 6; b++) for (let c = 1; c <= 6; c++) for (let d = 1; d <= 6; d++) rolls.push('' + a + b + c + d);
const placesOver = rolls.map((r) => D.placeOf(E, found.secret, r, FRIEND));
// The secret is guessed from its fingerprint: secret-1, secret-2 and so on, until one has the published fingerprint.
const published = D.commitment(found.secret);
let guesses = 1; while (D.commitment('secret-' + guesses) !== published) guesses += 1;
const rig = {
  friend: FRIEND, secret: found.secret, tries: found.tries, triesEach, most: Math.max(...triesEach), mean: Math.round(sum(triesEach) / triesEach.length),
  pub: D.SAMPLE.pub, place: D.placeOf(E, found.secret, D.SAMPLE.pub, FRIEND),
  dice: 4, rolls: rolls.length, first: placesOver.filter((p) => p === 1).length, fair: rolls.length / E.length,
  winning: placesOver.filter((p) => p <= PLACES).length, fairWinning: (rolls.length * PLACES) / E.length,
  guessed: guesses,
};
if (rig.place === 1) fail('with the public number, the favoured entry should no longer be first');
if (Math.abs(rig.first - rig.fair) > 30) fail('over every roll of four dice the favoured entry should come first about 1 time in 12');
if (rig.guessed !== rig.tries) fail('the secret that the rigging tool finds should be guessed in as many tries');

// ---------- Step 4, Break: two shuffles ----------
const NAMES = ['A', 'B', 'C'];
const ways = (f, sizes) => { const rows = []; const go = (js) => { if (js.length === sizes.length) { let k = 0; rows.push({ picks: js, order: f([...NAMES], () => js[k++]).join('') }); return; } for (let j = 0; j < sizes[js.length]; j++) go([...js, j]); }; go([]); return rows; };
const waysA = ways(D.shuffleA, [3, 3, 3]), waysB = ways(D.shuffleB, [3, 2]);
// The order after each swap, worked out a second way: one swap at a time, as a learner does it by hand.
const swapsOf = (is, js) => { const a = [...NAMES]; return is.map((i, k) => { [a[i], a[js[k]]] = [a[js[k]], a[i]]; return a.join(''); }); };
const stepsA = (r) => swapsOf([0, 1, 2], r.picks), stepsB = (r) => swapsOf([2, 1], r.picks);
if (!waysA.every((r) => stepsA(r).pop() === r.order) || !waysB.every((r) => stepsB(r).pop() === r.order)) fail('following a shuffle one swap at a time should give the order that the page’s shuffle gives');
const share = (rows) => D.ORDERS.map((o) => rows.filter((r) => r.order === o).length);
const count = (f, runs, rnd) => { const c = Object.fromEntries(D.ORDERS.map((o) => [o, 0])); for (let r = 0; r < runs; r++) c[f([...NAMES], rnd).join('')] += 1; return D.ORDERS.map((o) => c[o]); };
const SHUFFLES = 60000;
const fact = (n) => (n < 2 ? 1 : n * fact(n - 1));
const shuffles = {
  names: NAMES, orders: D.ORDERS,
  a: { ways: waysA.length, share: share(waysA), rows: waysA.map((r) => ({ js: r.picks, order: r.order, after: stepsA(r) })) },
  b: { ways: waysB.length, share: share(waysB), rows: waysB.map((r) => ({ js: r.picks, order: r.order, after: stepsB(r) })) },
  runs: SHUFFLES, fair: SHUFFLES / D.ORDERS.length, ranA: count(D.shuffleA, SHUFFLES, seeded(60)), ranB: count(D.shuffleB, SHUFFLES, seeded(61)),
  expectA: share(waysA).map((w) => Math.round((SHUFFLES * w) / waysA.length)),
  // For which numbers of names can the ways of shuffle A be shared equally among the orders?
  sizes: [2, 3, 4, 5].map((n) => ({ names: n, ways: n ** n, orders: fact(n), equal: (n ** n) % fact(n) === 0 })),
};
if (!same(shuffles.a.share, [4, 5, 5, 5, 4, 4]) || !same(shuffles.b.share, [1, 1, 1, 1, 1, 1])) fail('shuffle A should reach the six orders in 4, 5, 5, 5, 4 and 4 ways, and shuffle B in one way each');
if (!shuffles.sizes[0].equal || shuffles.sizes.slice(1).some((s) => s.equal)) fail('only two names should share the ways of shuffle A equally');
if (!shuffles.ranA.every((c, i) => Math.abs(c - shuffles.expectA[i]) < 400) || !shuffles.ranB.every((c) => Math.abs(c - shuffles.fair) < 400)) fail('the two runs of 60,000 shuffles should land near their shares');

// ---------- Step 4, Randomness: three checks on a row of digits ----------
const checks = (a) => {
  const s = L.seqStats(a, D10), g = L.guessScores(a, D10), best = L.bestGuess(a, D10);
  return { digits: a.join(''), n: s.n, same: s.doubles, apart: s.steps, best: best.right, of: best.of, by: best.id, guessers: Object.fromEntries(g.map((x) => [x.id, x.right])), counts: s.counts };
};
const START = 2027; // the starting number that the page shows first
const program = checks(D.programDigits(START, 60));
if (D.programDigits(START, 60).join('') !== program.digits) fail('the same starting number should give the same digits');
// A row for Adi, made up by a rule: each digit is drawn fairly from the digits that are not among the last seven.
const personRow = (seed, n, gap) => { const rnd = seeded(seed), a = []; while (a.length < n) { const free = D10.filter((d) => !a.slice(-gap).includes(d)); a.push(free[rnd(free.length)]); } return a; };
const person = checks(personRow(1, 60, 7));
// The score that luck alone gives the best guesser, as the page works it out, with far more rows and a seed.
// The best of three rules is picked after the row is known, so luck gives it more than it gives one guesser who is
// chosen beforehand, such as a classmate: that one is right one time in ten. The books give both numbers.
const luckRnd = seeded(7); let luckTotal = 0; const LUCK_ROWS = 20000;
for (let t = 0; t < LUCK_ROWS; t++) luckTotal += L.bestGuess(Array.from({ length: 60 }, () => luckRnd(10)), D10).right;
const fairRow = L.seqStats(D.programDigits(START, 60), D10);
const sources = {
  start: START, program, next: { start: START + 1, digits: D.programDigits(START + 1, 60).join('') }, person,
  fair: { same: Math.round(fairRow.expectDoubles), apart: Math.round(fairRow.expectSteps), luck: Math.round(luckTotal / LUCK_ROWS), one: Math.round(fairRow.pairs / D10.length), same1: Math.round(fairRow.expectDoubles * 10) / 10, apart1: Math.round(fairRow.expectSteps * 10) / 10 },
  guessers: L.GUESSERS.map(([id, says]) => ({ id, says })),
  // The same two counts for 60 rolls of a fair die, for a learner with no screen.
  die: (() => { const d = L.seqStats(Array.from({ length: 60 }, (_, i) => 1 + (i % 6)), [1, 2, 3, 4, 5, 6]); return { same: Math.round(d.expectDoubles), apart: Math.round(d.expectSteps) }; })(),
  // How many fair rows of 60 digits in 1,000 have no two neighbours the same.
  noneSame: Math.round(1000 * (0.9 ** 59)),
};
if (person.same !== 0 || person.best < sources.fair.luck + 5 || person.best <= program.best) fail('Adi’s row should have no neighbours the same, and the best guesser should beat luck clearly');
if (Math.abs(program.same - sources.fair.same) > 4 || Math.abs(program.best - sources.fair.luck) > 4) fail('the program’s row should pass the checks');
// A program small enough to run by hand: next = last x 21 + 7, and keep the last two digits.
const HAND = { times: 21, add: 7, keep: 100, start: 27 };
const handRow = (start, n) => { const out = []; let x = start; for (let i = 0; i < n; i++) { x = (x * HAND.times + HAND.add) % HAND.keep; out.push(x); } return out; };
const hand = { ...HAND, values: handRow(HAND.start, 12), tens: handRow(HAND.start, 12).map((x) => Math.floor(x / 10)), units: handRow(HAND.start, 12).map((x) => x % 10), repeatsAfter: new Set(handRow(HAND.start, 100)).size, otherStart: { start: 28, values: handRow(28, 4) } };
if (hand.repeatsAfter !== 100) fail('the hand program should go through all 100 numbers before it repeats');
if (!hand.units.slice(0, 2).every((u, i) => u === hand.units[i + 10])) fail('the units of the hand program should repeat after ten steps');

// ---------- a fingerprint by hand, and why it is too weak ----------
// The rule of the Stage 5 books: start from 1; for each number, code x 3 + number, and keep the last three digits.
const CODE = { start: 1, times: 3, keep: 1000 };
const codeSteps = (list) => { let c = CODE.start; return list.map((x) => (c = (c * CODE.times + x) % CODE.keep)); };
const codeOf = (list) => codeSteps(list).pop();
const HAND_LIST = [3, 8, 14, 20, 27], ONE_CHANGED = [3, 8, 14, 20, 28], FORGED = [3, 8, 14, 21, 24];
const twins = []; for (let a = 1; a <= 40; a++) for (let b = 1; b <= 40; b++) if (codeOf([3, 8, 14, a, b]) === codeOf(HAND_LIST)) twins.push([a, b]);
const code = {
  ...CODE, list: HAND_LIST, steps: codeSteps(HAND_LIST), code: codeOf(HAND_LIST),
  changed: { list: ONE_CHANGED, code: codeOf(ONE_CHANGED) }, forged: { list: FORGED, steps: codeSteps(FORGED), code: codeOf(FORGED) },
  twins: twins.length, upTo: 40,
};
if (code.code !== code.forged.code || code.code === code.changed.code) fail('the forged list should keep the hand code, and one changed number should not');
if (Math.max(...code.steps) >= CODE.keep) fail('the worked example of the hand code should stay below 1,000, so that no digits are dropped');

// ---------- the draw on paper: an envelope and two dice ----------
// The entries are numbered from 1. Add the secret number and the public number, and count that many places round the
// list. The entry where the count stops gets the first place, and the entries after it on the list get the others.
const paper = (n, places, secret, pub) => { const total = secret + pub, stop = ((total - 1) % n) + 1; return { total, rounds: Math.floor((total - 1) / n), stop, winners: Array.from({ length: places }, (_, i) => ((stop - 1 + i) % n) + 1) }; };
const twoDice = []; for (let a = 1; a <= 6; a++) for (let b = 1; b <= 6; b++) twoDice.push(10 * a + b);
const startsFor = (n, secret) => { const c = Array(n).fill(0); twoDice.forEach((r) => { c[paper(n, 1, secret, r).stop - 1] += 1; }); return c; };
const evenFor = (n) => startsFor(n, 0).every((x, i, a) => x === a[0]);
const ENV = { entries: 12, places: 5, secret: 37, dice: [4, 2] };
const envPub = 10 * ENV.dice[0] + ENV.dice[1];
const envRun = paper(ENV.entries, ENV.places, ENV.secret, envPub);
const bothOnPaper = (apart) => { let c = 0; for (let stop = 1; stop <= ENV.entries; stop++) { const w = paper(ENV.entries, ENV.places, 0, stop).winners; if (w.includes(1) && w.includes(1 + apart)) c += 1; } return c; };
const pairScore = D.chances(ENV.entries, ENV.places).both;
const ENV_FRIEND = 3, ENV_SEALED = 9;
const secretsFor = (test) => Array.from({ length: 100 }, (_, i) => i + 1).filter((s) => test(paper(ENV.entries, ENV.places, s, envPub)));
const envelope = {
  ...ENV, pub: envPub, ...envRun, upTo: 100, rolls: twoDice.length,
  starts: startsFor(ENV.entries, ENV.secret), evenSizes: Array.from({ length: 35 }, (_, i) => i + 2).filter(evenFor),
  ten: { entries: 10, starts: startsFor(10, ENV.secret), never: startsFor(10, ENV.secret).filter((x) => x === 0).length },
  each: lowest(ENV.places, ENV.entries),
  pairs: [1, 2, 3, 4, 5, 6].map((apart) => ({ apart, both: bothOnPaper(apart) })),
  pairScore: { lowest: lowest(ENV.places * (ENV.places - 1), ENV.entries * (ENV.entries - 1)), pct: pct(pairScore) },
  // If the envelope were sealed after the dice: the secret numbers that put the friend first, and in a place at all.
  late: { friend: ENV_FRIEND, first: secretsFor((r) => r.stop === ENV_FRIEND), winning: secretsFor((r) => r.winners.includes(ENV_FRIEND)).length },
  // With no die at all, the sum is the secret number alone: the numbers that put the friend first.
  alone: Array.from({ length: 100 }, (_, i) => i + 1).filter((s) => paper(ENV.entries, ENV.places, s, 0).stop === ENV_FRIEND),
  // With one of those numbers sealed first and the die rolled afterwards: the rolls that still put the friend first.
  sealedFirst: { secret: ENV_SEALED, rolls: twoDice.filter((r) => paper(ENV.entries, ENV.places, ENV_SEALED, r).stop === ENV_FRIEND) },
  // Adi's own example, read as a cheat: the numbers that he could have sealed for entry 7, had he seen the roll first.
  own: { entry: envRun.stop, first: secretsFor((r) => r.stop === envRun.stop) },
};
if (envelope.alone.length !== 9 || envelope.alone[0] !== ENV_FRIEND) fail('with no die, nine numbers from 1 to 100 should put the friend first, and the smallest is the entry’s own number');
if (envelope.late.first[0] !== ENV_SEALED) fail('the number that is sealed first should be the smallest that suits the roll of the worked example');
if (!same(envelope.sealedFirst.rolls, [42, 54, 66])) fail('with 9 sealed first, three rolls of 36 should put entry 3 first');
if (!envelope.own.first.includes(ENV.secret)) fail('Adi’s own number should be one of those that a cheat would have chosen after the roll');
if (!same(envelope.evenSizes, [2, 3, 4, 6, 12])) fail('two dice read as tens and units should be even for lists of 2, 3, 4, 6 and 12 entries only');
if (!envelope.starts.every((x) => x === 3)) fail('with 12 entries, each entry should come first for 3 of the 36 rolls');
if (!same(envelope.winners, [7, 8, 9, 10, 11])) fail('the worked example of the paper draw should stop at entry 7');
if (envelope.pairs[0].both !== 4 || envelope.pairs[4].both !== 0) fail('on paper, neighbours should win together 4 times in 12, and entries five apart never');

// ---------- the ladder ----------
// Lines are numbered from the left. A leg joins a line to the next line on its right. Legs are listed from the top down.
// A walker starts at the top of a line, goes down, and crosses every leg that it meets.
const walk = (lines, legs) => { const at = Array.from({ length: lines }, (_, i) => i + 1); legs.forEach((g) => { const a = at.indexOf(g), b = at.indexOf(g + 1); at[a] = g + 1; at[b] = g; }); return at; };
const pathOf = (line, legs) => { const steps = [line]; legs.forEach((g) => { const now = steps[steps.length - 1]; steps.push(now === g ? g + 1 : now === g + 1 ? g : now); }); return steps; };
const oneToOne = (ends) => same([...ends].sort((a, b) => a - b), ends.map((_, i) => i + 1));
const LINES = 5;
const DRAWN = [1, 3, 2, 4];            // the legs that the organiser draws
const ADDED = [1, 3, 4, 2, 4];         // one leg from each of the five players, in the order in which they add them
const OPEN = [2, 4, 1, 3];             // a ladder with nothing hidden, for the page where the learner rigs one
const openEnds = walk(LINES, OPEN);
// One more leg at the bottom swaps two neighbours. Find the leg that takes line 1 to the lot that the cheat wants.
const WANT = { line: 1, lot: openEnds[0] + 1 };
const extra = [1, 2, 3, 4].find((g) => walk(LINES, [...OPEN, g])[WANT.line - 1] === WANT.lot);
// With legs drawn at random, the chance that the walker from line 1 ends under line 1. Even would be 1 in 5.
const chances = (legs) => { let p = [1, 0, 0, 0, 0]; for (let i = 0; i < legs; i++) { const q = [0, 0, 0, 0, 0]; p.forEach((x, at) => { for (let g = 0; g < LINES - 1; g++) { const to = at === g ? g + 1 : at === g + 1 ? g : at; q[to] += x / (LINES - 1); } }); p = q; } return p; };
const stays = (legs) => chances(legs).map(pct);
// A chance that is above nothing and rounds to 0 per cent. The guide prints it as “less than 1”, because a 0 would say that it cannot happen.
const roundsToNothing = (legs) => chances(legs).map((x) => x > 0 && pct(x) === 0);
const legSets = (n) => (n === 0 ? [[]] : legSets(n - 1).flatMap((s) => [1, 2, 3, 4].map((g) => [...s, g])));
const toLast = (n) => legSets(n).filter((legs) => walk(LINES, legs)[0] === LINES);
const ladder = {
  lines: LINES, drawn: DRAWN, added: ADDED, legs: [...DRAWN, ...ADDED], ends: walk(LINES, [...DRAWN, ...ADDED]), drawnEnds: walk(LINES, DRAWN),
  path: pathOf(1, [...DRAWN, ...ADDED]),
  open: { legs: OPEN, ends: openEnds, want: WANT, extra, after: walk(LINES, [...OPEN, extra]) },
  random: [4, 8, 16, 32].map((n) => ({ legs: n, ends: stays(n), tiny: roundsToNothing(n) })), even: pct(1 / LINES),
  // Of all the ladders with four legs, how many take line 1 to the last lot? And with three legs?
  reach: { four: { ways: toLast(4).length, of: (LINES - 1) ** 4, legs: toLast(4)[0] }, three: toLast(3).length },
};
if (ladder.random.map((r) => r.tiny.map(Number).join('')).join() !== '00001,00000,00000,00000') fail('only one chance of the ladder table should round to 0 without being 0: lot 5 with four legs');
if (ladder.reach.four.ways !== 1 || !same(ladder.reach.four.legs, [1, 2, 3, 4]) || ladder.reach.three !== 0) fail('line 1 should reach lot 5 with four legs in one way only, the staircase, and never with three');
if (ladder.random[0].ends[LINES - 1] !== 0 || pct(ladder.reach.four.ways / ladder.reach.four.of) !== 0) fail('one ladder in 256 should round to 0 per cent');
if (!oneToOne(ladder.ends) || !oneToOne(ladder.open.ends) || !oneToOne(ladder.open.after)) fail('a ladder should take each line to a lot of its own');
if (!extra) fail('one more leg should be enough to rig the open ladder');
if (same(ladder.ends, ladder.drawnEnds) || ladder.ends.some((lot, i) => lot === i + 1)) fail('the players’ legs should change where the lines end, and no line should end under itself');
if (!(ladder.random[0].ends[0] > 2 * ladder.even && Math.abs(ladder.random[3].ends[0] - ladder.even) <= 2)) fail('a few legs should favour the lot under the line, and many legs should come close to even');

// ---------- the story's own draw, and the late entry ----------
// Twelve host families, five places. One family's form was left off the list, and found after the two fingerprints
// were published and before the dice were rolled. The list was published again, with both versions in view.
// Wen's secret is 32 characters, as Python's secrets.token_hex(16) and the page's own button make one. A phrase from
// the small word chart of Stage 4 would be too easy to guess from its fingerprint: see guess, below. The secret is made
// up for the story, and it was picked so that the story can be told: the late entry gets a place.
const RAP = require('../roll-a-passphrase/book.facts.js');
const CHART = RAP.chart;
const REAL = { secret: '560e2b8c43aeb1203ccd04a3dbcf45de', bytes: 16, dice: [2, 6, 1, 6, 3, 4], late: 'E13' };
if (!/^[0-9a-f]+$/.test(REAL.secret) || REAL.secret.length !== 2 * REAL.bytes) fail('the story’s secret should be 32 characters, each from 0 to 9 or from a to f');
const realPub = REAL.dice.join('');
const E13 = D.cleanList([...E, REAL.late].join('\n')).entries;
const first = D.run(E, REAL.secret, realPub), second = D.run(E13, REAL.secret, realPub);
const real = {
  secret: REAL.secret, chars: REAL.secret.length, madeBy: 'secrets.token_hex(' + REAL.bytes + ')', dice: REAL.dice, pub: realPub, places: PLACES, late: REAL.late,
  commitment: second.commitment,
  first: { entries: E.length, listPrint: first.listPrint, winners: winnersOf(first, PLACES) },
  second: { entries: E13.length, listPrint: second.listPrint, order: second.order, winners: winnersOf(second, PLACES), differ: differ(first.listPrint, second.listPrint) },
  latePlace: second.order.findIndex((x) => x.entry === REAL.late) + 1,
  shared: winnersOf(second, PLACES).filter((e) => winnersOf(first, PLACES).includes(e)).length,
  one: lowest(PLACES, E13.length), onePct: pct(PLACES / E13.length), before: lowest(PLACES, E.length), beforePct: pct(PLACES / E.length),
};
if (real.latePlace > PLACES || real.shared !== 0) fail('the story tells of a late entry that gets a place, and of five winners that all changed');
if (first.commitment !== second.commitment) fail('the commitment does not depend on the list, so it should stay');
if (first.listPrint !== sample.listPrint) fail('the story’s first list is the sample list of the page');
if (same(real.first.winners, real.second.winners)) fail('the two versions of the list should give different winners');
// The five visitors are matched to the five host families by the ladder. The lots at the bottom are the winners, in order.
const VISITORS = ['V1', 'V2', 'V3', 'V4', 'V5'];
const matched = VISITORS.map((v, i) => ({ visitor: v, lot: ladder.ends[i], host: real.second.winners[ladder.ends[i] - 1] }));

// ---------- the swap: what a review found ----------
// The learner's own program of 25 lines does not clean its list. An entry typed a second time with a space after it
// counts as one more entry, with a score of its own. The page's draw drops such spaces and refuses a repeated entry.
const pyRun = (entries, secret, pub) => {
  const e = entries.slice().sort(L.byCodePoint);
  const seed = L.fp(secret + '|' + pub + '|' + L.fp(e.join('\n')));
  return e.map((x) => [L.fp(seed + '|' + x), x]).sort((a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0)).map((x) => x[1]);
};
if (!same(pyRun(E, D.SAMPLE.secret, D.SAMPLE.pub), sample.order.map((x) => x.entry))) fail('the program of 25 lines, as these facts run it, should give the page’s order');
const SPACED = FRIEND + ' ';
const withSpace = rolls.map((r) => pyRun([...E, SPACED], D.SAMPLE.secret, r).slice(0, PLACES).filter((x) => x.trim() === FRIEND).length);
const plainRolls = rolls.map((r) => pyRun(E, D.SAMPLE.secret, r).slice(0, PLACES).includes(FRIEND));
const typedTwice = pyRun([...E, FRIEND], D.SAMPLE.secret, D.SAMPLE.pub);
const review = {
  entry: FRIEND, rolls: rolls.length, fair: (rolls.length * PLACES) / E.length,
  once: plainRolls.filter(Boolean).length, oncePct: pct(plainRolls.filter(Boolean).length / rolls.length),
  spaced: withSpace.filter((k) => k > 0).length, spacedPct: pct(withSpace.filter((k) => k > 0).length / rolls.length), both: withSpace.filter((k) => k === 2).length,
  pageFlags: D.cleanList([...E, SPACED].join('\n')).dup,
  twiceRows: typedTwice.filter((x) => x === FRIEND).length, twiceTogether: Math.abs(typedTwice.indexOf(FRIEND) - typedTwice.lastIndexOf(FRIEND)) === 1,
};
if (review.spaced <= review.once * 1.3) fail('a second spelling should give the family clearly more than one entry’s chance');
if (review.pageFlags.length !== 1 || review.pageFlags[0] !== FRIEND) fail('the page’s draw should drop the space and flag the entry that is then there twice');
if (review.twiceRows !== 2 || !review.twiceTogether) fail('an entry typed twice should get two rows with the same score');
// A secret that can be guessed. The sample secret is a drink and four digits. Someone who suspects that tries every
// drink on a list with every four digits, and compares fingerprints. The list of drinks is made up: its size is what counts.
// How long a guesser needs. Suppose a laptop that makes a million fingerprints a second, which is near what a short
// Python loop does (measured where these books were built: 500,000 in a third of a second). The very fast attacker is
// the one of the Stage 4 book, and the small chart is its chart of 216 words.
const GUESS = { drinks: 50, numbers: 10000, rate: 1000000, fastRate: 1000000000000n, chartWords: 4 };
const guessTries = GUESS.drinks * GUESS.numbers;
const chartCount = CHART.size ** GUESS.chartWords;
const hexCount = 16n ** BigInt(real.chars);
const YEAR = 31557600n; // the seconds in a year of 365.25 days
const guess = {
  drinks: GUESS.drinks, numbers: GUESS.numbers, tries: guessTries, digits: 4, secret: D.SAMPLE.secret,
  rate: GUESS.rate, seconds: guessTries / GUESS.rate,
  chart: { words: GUESS.chartWords, size: CHART.size, count: chartCount, minutes: Math.round(chartCount / GUESS.rate / 60), fastSays: RAP.counts.fastSays, fast: RAP.counts.small[GUESS.chartWords - 1].fast },
  hex: { chars: real.chars, digits: hexCount.toString().length, slowYearsDigits: (hexCount / BigInt(GUESS.rate) / YEAR).toString().length, fastYearsDigits: (hexCount / GUESS.fastRate / YEAR).toString().length },
};
if (RAP.counts.small[GUESS.chartWords - 1].count.replace(/,/g, '') !== String(chartCount) || RAP.counts.fastSays !== 'a trillion') fail('the Stage 4 book no longer counts four words from its chart, or its fast attacker, in the same way');
if (guess.seconds !== 0.5 || guess.chart.minutes !== 36 || guess.chart.fast !== 'less than a second') fail('the three times for a guesser have changed. Read the Cybersecurity page on guessing again.');
if (guess.hex.digits !== 39 || guess.hex.slowYearsDigits !== 26 || guess.hex.fastYearsDigits !== 20) fail('a secret of 32 characters should have a number of 39 digits of possible values');
if (!/^[a-z-]+-\d{4}$/.test(guess.secret)) fail('the sample secret should be some words and four digits');

// ---------- the randomness beacon ----------
// From NIST's news release of 11 June 2025, "NIST and Partners Use Quantum Mechanics to Make a Factory for Random Numbers",
// read on 30 December 2026. These are NIST's own numbers for the beacon's first 40 days. Check them again with the
// mission's other facts.
const beacon = { opened: 'June 2025', perSecond: 250000, bits: 512, days: 40, tries: 7454, made: 7434 };
beacon.none = beacon.tries - beacon.made;
beacon.pct1 = pct1(beacon.made / beacon.tries);
if (beacon.none !== 20 || beacon.pct1 !== 99.7) fail('the beacon’s numbers should be the ones in NIST’s release: 7,434 of 7,454, which is 99.7%');

// ---------- the rule behind the fingerprints ----------
// SHA-256 is one of the SHA-2 rules, first published in 2001. No two texts with the same SHA-256 fingerprint have been
// shown: the best attacks reach 38 of its 64 rounds. For the older SHA-1, two such texts were shown in February 2017.
// Read on 30 December 2026 in Wikipedia's article "SHA-2", which cites Google's announcement of the SHA-1 collision.
const sha = { name: 'SHA-256', published: 2001, characters: sample.listPrint.length, older: 'SHA-1', olderShown: 2017 };
if (sha.characters !== 64) fail('a SHA-256 fingerprint should have 64 characters');

// ---------- three hundred entries ----------
// Text is sorted character by character, so E10 comes before E2. Entry codes of one length sort the way people expect.
const sortTrap = { typed: ['E1', 'E2', 'E10', 'E100'], sorted: ['E1', 'E2', 'E10', 'E100'].sort(L.byCodePoint), padded: ['E001', 'E002', 'E010', 'E100'].sort(L.byCodePoint) };
if (same(sortTrap.typed, sortTrap.sorted)) fail('entry codes of different lengths should not sort in counting order');

module.exports = { school, tiny, yours, cards, sample, bug, rig, shuffles, sources, hand, code, envelope, ladder, real, matched, sortTrap, review, guess, beacon, sha };
