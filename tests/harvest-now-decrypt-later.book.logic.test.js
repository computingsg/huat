'use strict';
// The numbers that the books print for Harvest now, decrypt later. Loading the file runs its own checks. The checks
// below work the same numbers out a second way: periods by plain counting with whole numbers of any size, factors by
// trying divisors, the measurement by adding the arrows one by one, and the recorded message with a private key that is
// worked out here. They also hold the fixed facts that the books state, and the words that the books lean on in the site.
const assert = require('assert');
const fs = require('fs');
const path = require('path');
const F = require('../harvest-now-decrypt-later/book.facts.js');
const read = (...parts) => fs.readFileSync(path.join(__dirname, '..', ...parts), 'utf8');
const big = (x) => BigInt(x);
const gcd = (a, b) => { a = big(a); b = big(b); while (b) [a, b] = [b, a % b]; return a; };
const modpow = (b, e, n) => { b = big(b); e = big(e); n = big(n); let r = 1n; b %= n; while (e > 0n) { if (e & 1n) r = (r * b) % n; b = (b * b) % n; e >>= 1n; } return r; };
const isPrime = (n) => { if (n < 2) return false; for (let d = 2; d * d <= n; d++) if (n % d === 0) return false; return true; };
const bits = (n) => big(n).toString(2).length;
// the period, by counting: multiply by a until the remainder is 1
const order = (a, n) => { let x = a % n, r = 1; while (x !== 1) { x = (x * a) % n; r += 1; if (r > n) throw new Error('no period'); } return r; };
// what a period gives, written again from the four steps
const split = (a, n) => {
  const r = order(a, n);
  if (r % 2) return { r, why: 'odd' };
  const half = Number(modpow(a, r / 2, n));
  if (half === n - 1) return { r, half, why: 'minus' };
  const g1 = Number(gcd(half - 1, n)), g2 = Number(gcd(half + 1, n));
  return { r, half, g1, g2, why: '', p: Math.min(g1, g2), q: Math.max(g1, g2) };
};
const approx = (a, b, by = 1e-9) => assert.ok(Math.abs(a - b) <= by, `${a} is not ${b}`);

// ---- Step 2 and the keys that are checked by hand ----
const W = F.worked;
for (const w of Object.values(W)) {
  const s = split(w.a, w.n);
  assert.equal(w.r, s.r); assert.equal(w.why, s.why); assert.equal(w.powers.length, s.r);
  w.powers.forEach((x, i) => assert.equal(big(x), modpow(w.a, i + 1, w.n)));
  if (s.why === '') { assert.deepEqual([w.half, w.g1, w.g2, w.p, w.q], [s.half, s.g1, s.g2, s.p, s.q]); assert.equal(w.p * w.q, w.n); assert.ok(isPrime(w.p) && isPrime(w.q)); }
  assert.equal(w.bits, bits(w.n));
}
assert.deepEqual([W.site.n, W.site.a, W.site.r, W.site.half, W.site.less, W.site.more], [15, 7, 4, 4, 3, 5]);
assert.deepEqual([W.turn.r, W.turn.half, W.turn.g1, W.turn.g2], [6, 8, 7, 3]);
assert.deepEqual([W.minus.r, W.minus.half, W.minus.g1, W.minus.g2], [2, 14, 1, 15]);
assert.deepEqual([W.check.powers, W.check.half, W.check.g1, W.check.g2], [[2, 4, 8, 16, 32, 29, 23, 11, 22, 9, 18, 1], 29, 7, 5]);
assert.deepEqual([W.fail33.r, W.fail33.half, W.ok33.r, W.ok33.half, W.ok33.g1, W.ok33.g2], [10, 32, 10, 23, 11, 3]);
assert.deepEqual([W.odd.powers, W.odd.r], [[4, 16, 1], 3]);

// ---- how many choices of a work ----
for (const s of F.share) {
  const all = []; for (let a = 2; a < s.n; a++) if (gcd(a, s.n) === 1n) all.push(a);
  const why = (a) => split(a, s.n).why;
  assert.equal(s.all, all.length);
  assert.deepEqual(s.odd, all.filter((a) => why(a) === 'odd'));
  assert.deepEqual(s.minus, all.filter((a) => why(a) === 'minus'));
  assert.equal(s.good, all.filter((a) => why(a) === '').length);
  assert.ok(s.good * 2 >= s.all);
}
assert.deepEqual(F.share.map((s) => [s.n, s.good, s.all]), [[15, 6, 7], [21, 6, 11], [33, 10, 19], [35, 18, 23]]);

// ---- the keys in envelopes ----
const E = F.envelope;
assert.deepEqual(E.primes, [3, 5, 7, 11, 13, 17, 19, 23]);
assert.ok(E.primes.every(isPrime) && E.primes.every((p) => p < 50));
assert.equal(E.pairs.length, (E.primes.length * (E.primes.length - 1)) / 2);
for (const k of E.pairs) {
  const s = split(2, k.n);
  assert.equal(k.n, k.p * k.q); assert.equal(k.r, s.r); assert.equal(k.ok, s.why === ''); assert.equal(k.why, s.why); assert.equal(k.bits, bits(k.n));
  if (k.ok) assert.deepEqual([s.p, s.q], [k.p, k.q]);
  else if (k.nextShares) assert.ok(gcd(k.next, k.n) > 1n);
  else { const t = split(k.next, k.n); assert.equal(t.why, ''); assert.deepEqual([t.p, t.q, t.r, t.half], [k.p, k.q, k.nextR, k.nextHalf]); }
}
assert.equal(E.works, E.pairs.filter((k) => split(2, k.n).why === '').length);
assert.deepEqual([E.longest.n, E.longest.r, E.largest], [437, 198, 437]);
assert.deepEqual(F.byHand.map((k) => [k.n, k.bits, k.r, k.half]), [[35, 6, 12, 29], [77, 7, 30, 43], [253, 8, 110, 208]]);

// ---- how fast the slow part grows ----
const L = F.ladder;
assert.deepEqual(L.map((k) => k.n), [253, 2773, 59701, 854941, 8601589, 34487773]);   // the six keys of the site's table
for (const k of L) {
  assert.ok(isPrime(k.p) && isPrime(k.q) && isPrime((k.p - 1) / 2) && isPrime((k.q - 1) / 2), 'each key is two safe primes');
  assert.equal(k.n, k.p * k.q); assert.equal(k.bits, bits(k.n)); assert.equal(k.r, order(2, k.n));
}
L.slice(1).forEach((k, i) => { approx(k.times, k.r / L[i].r, 0.05); approx(k.perBit, (k.r / L[i].r) ** (1 / (k.bits - L[i].bits)), 0.005); });
approx(F.growth.perBit, Math.exp(Math.log(L[5].r / L[0].r) / (L[5].bits - L[0].bits)), 0.005);
assert.equal(F.growth.perBit, 1.94);
assert.equal(F.growth.realDigits, Math.floor(2047 * Math.log10(2)) + 1);
assert.equal(F.growth.realDigits, 617);            // the site says so too
assert.equal(F.growth.stepsDigits, 590);

// ---- the measurement, by adding the arrows one by one ----
// For a result c, one arrow for each of the M exponents that left the same remainder. Each is turned by r × c / Q of a
// full turn from the one before. The chance is the square of the length of their sum, shared out so that all chances add to 1.
const chances = (r, Q) => {
  const M = Math.ceil(Q / r), out = [];
  for (let c = 0; c < Q; c++) { let x = 0, y = 0; for (let j = 0; j < M; j++) { const t = (2 * Math.PI * ((j * r * c) % Q)) / Q; x += Math.cos(t); y += Math.sin(t); } out.push((x * x + y * y) / (Q * M)); }
  return out;
};
const A = F.arrows;
const tiny = chances(A.r, A.Q);
A.results.forEach((x, c) => { assert.equal(x.c, c); approx(x.chance, tiny[c], 1e-9); assert.equal(x.quarter, c % 4); });   // each arrow is c quarter turns on from the last
assert.deepEqual(A.peaks, [0, 4, 8, 12]);
// the fraction k/r in lowest terms, which the theory says the ordinary computer finds
const lowest = (a, b) => { const g = Number(gcd(a, b)) || 1; return [a / g, b / g]; };
// the continued fraction of c/Q, written again: the whole parts first, and then each fraction built from the last two
const fractions = (c, Q) => {
  const parts = []; let [a, b] = [c, Q]; while (b) { parts.push(Math.floor(a / b)); [a, b] = [b, a % b]; }
  return parts.map((_, i) => { let [h, k] = [1, 0]; for (let j = i; j >= 0; j--) [h, k] = [parts[j] * h + k, h]; return [h, k]; });
};
const fromMeasure = (c, Q, a, n) => {
  let den = 1; for (const [, d] of fractions(c, Q)) { if (d >= n) break; den = d; }
  if (den < 2) return 0;
  for (let t = 1; t <= 4 && t * den < n; t++) if (modpow(a, t * den, n) === 1n) return t * den;
  return 0;
};
for (const [m, faces] of [[F.measured.coins, 4], [F.measured.die, 6]]) {
  assert.equal(m.r, order(m.a, m.n)); assert.equal(m.peaks.length, faces);
  let Q = 1; while (Q < m.n * m.n) Q *= 2;
  assert.equal(m.Q, Q); assert.equal(2 ** m.qBits, Q); assert.equal(m.exact, Q % m.r === 0);
  const P = chances(m.r, Q);
  approx(P.reduce((x, y) => x + y, 0), 1, 1e-9);
  let total = 0; P.forEach((x, c) => { if (fromMeasure(c, Q, m.a, m.n) === m.r) total += x; });
  approx(m.chance, total, 0.0005);
  for (const pk of m.peaks) {
    assert.equal(pk.c, Math.round((pk.k * Q) / m.r)); approx(pk.chance, P[pk.c], 0.0005);
    assert.deepEqual(pk.frac, pk.k === 0 ? [0, 1] : lowest(pk.k, m.r));
    assert.equal(pk.r, fromMeasure(pk.c, Q, m.a, m.n)); assert.equal(pk.ok, pk.r === m.r);
    if (pk.ok) assert.equal(pk.tried[pk.tried.length - 1], m.r);
  }
  approx(m.onPeaks, m.peaks.reduce((x, pk) => x + P[pk.c], 0), 0.0005);
}
assert.deepEqual([F.measured.coins.Q, F.measured.coins.chance, F.measured.die.Q, F.measured.die.chance, F.measured.die.good], [256, 0.75, 512, 0.813, 5]);
assert.deepEqual(F.measured.die.peaks.map((x) => x.tried), [[], [6], [3, 6], [2, 4, 6], [3, 6], [6]]);

// ---- the recorded message ----
const R = F.recorded;
assert.ok(isPrime(R.p) && isPrime(R.q) && R.p * R.q === R.n && [25, 26].includes(bits(R.n)));
assert.ok(R.p >= 4099 && R.q <= 8191, 'two primes of 13 bits, as the site makes them');
// the private number, by the extended Euclid's rule on whole numbers of any size
const inverse = (a, m) => { let [r0, r1, s0, s1] = [big(a), big(m), 1n, 0n]; while (r1) { const q = r0 / r1; [r0, r1] = [r1, r0 - q * r1]; [s0, s1] = [s1, s0 - q * s1]; } return ((s0 % big(m)) + big(m)) % big(m); };
const d = inverse(R.e, (R.p - 1) * (R.q - 1));
assert.equal(big(R.d), d);
const bytes = []; for (const c of R.blocks) { const m = Number(modpow(c, d, R.n)); bytes.push((m >> 16) & 255, (m >> 8) & 255, m & 255); }
assert.equal(Buffer.from(bytes.slice(0, R.length)).toString('utf8'), 'laksa on friday');
assert.equal(R.read, R.message);
assert.equal(R.blocks.length, Math.ceil(R.length / 3));
R.tries.forEach((t) => { const s = split(t.a, R.n); assert.equal(t.r, s.r); assert.equal(t.why, s.why); });
assert.equal(R.steps, R.tries.reduce((x, t) => x + t.r, 0));
assert.equal(R.tries[R.tries.length - 1].why, '');

// ---- the lock by hand ----
const T = F.toy;
assert.deepEqual([T.n, T.phi, T.e, T.d, T.m, T.cube, T.c], [33, 20, 3, 7, 5, 125, 26]);
assert.equal(modpow(T.m, T.e, T.n), big(T.c)); assert.equal(modpow(T.c, T.d, T.n), big(T.m));
assert.deepEqual(T.squares, [26, (26 * 26) % 33, (((26 * 26) % 33) ** 2) % 33]);
assert.equal(T.product, 26 * 16 * 25); assert.equal(T.product % T.n, T.m);
assert.equal((T.e * T.d) % T.phi, 1);

// ---- the keepers, the inventory and the sum ----
const I = F.inventory;
assert.deepEqual([I.y, I.zs, I.year], [2, [4, 9, 24], 2026]);
assert.deepEqual([I.guesses.soon, I.guesses.middle, I.guesses.late], [2030, 2035, 2050]);
for (const row of I.rows) {
  if (row.kind === 'kx') { assert.deepEqual(row.sums, I.zs.map((z) => row.x + I.y > z)); assert.equal(row.worry, row.sums.filter(Boolean).length); assert.ok(row.harvest); }
  else if (row.kind === 'sig') { assert.deepEqual(row.sums, I.zs.map((z) => I.y > z)); assert.equal(row.worry, row.sums.filter(Boolean).length); assert.ok(!row.harvest); }
  else { assert.equal(row.sums, null); assert.equal(row.worry, row.kind === 'unknown' ? -1 : 0); assert.ok(!row.harvest); }
}
assert.deepEqual(I.rows.map((r) => r.kind), ['unknown', 'kxpq', 'sym', 'kx', 'sig', 'sym', 'hash', 'unknown']);
const M = F.mosca;
M.records.forEach((r) => { assert.equal(r.total, r.x + M.y); assert.deepEqual(r.worry, M.zs.map((z) => r.x + M.y > z)); assert.equal(r.n, r.worry.filter(Boolean).length); });
assert.deepEqual(M.records.map((r) => [r.x, r.n]), [[30, 3], [5, 1], [40, 3], [60, 3], [60, 3], [20, 2]]);
assert.equal(F.keepers.wen.records.length, 3); assert.equal(F.keepers.adi.records.length, 3);

// ---- real keys ----
const K = F.records.rsa896;
assert.equal(big(K.p) * big(K.q), big(K.n));
assert.deepEqual([K.pDigits, K.qDigits, K.digits, K.bits], [135, 135, 270, 896]);
assert.ok(K.n.startsWith('41202343698665954385553136533257594817981169984432'), 'the first 50 digits of RSA-896');
// Fermat's test with five bases that the numbers file does not use
for (const prime of [K.p, K.q]) for (const a of [41n, 43n, 47n, 53n, 59n]) assert.equal(modpow(a, big(prime) - 1n, prime), 1n);
assert.equal(F.records.apart, Math.round((Date.UTC(2026, 8, 19) - Date.UTC(2026, 8, 3)) / 86400000));
assert.deepEqual([F.records.rsa250.bits, F.records.rsa260.bits, F.records.rsa250.digits, F.records.rsa260.digits], [829, 862, 250, 260]);
approx(F.records.rsa260.gpuYears, F.records.rsa260.gpuDays / 365.25, 0.1);
assert.deepEqual([F.records.shor.n, F.records.shor.year, F.records.small, F.records.real], [21, 2012, 1024, 2048]);
// multiplying the two primes is quick: a thousand times in well under a second
{ const p = big(K.p), q = big(K.q), t0 = process.hrtime.bigint(); let n = 0n; for (let i = 0; i < 1000; i++) n = p * q; assert.ok(process.hrtime.bigint() - t0 < 1000000000n && n === big(K.n)); }

// ---- the letters, and the census ----
const Y = F.mary;
assert.deepEqual([Y.readIn - Y.to, Y.letters - Y.known, Y.waited, Y.lostBefore], [439, 50, 439, 50]);
assert.equal(Math.round(Y.months), 7);
assert.deepEqual([F.census.years, F.census.opened - F.census.taken], [100, 101]);

// ---- the words in the site that the books lean on ----
const page = read('harvest-now-decrypt-later', 'mission.js');
for (const words of [
  'For a product of two primes, at least half of all choices work.',
  'a classmate multiplies two primes below 50 and hands over only the product, with a note in a sealed envelope',
  'RSA-896, with 270 digits and 896 bits',
  'RSA-260, with 260 digits',
  'fewer than 100,000 qubits',
  'about 23,000 qubits of a kind called cat qubits',
  'is 21, in 2012',
  'fewer than half a million qubits',
  'it was still a draft in December 2026',
  'an inventory, then a plan by 31 December 2027, the critical systems by 31 December 2030, and everything else by 31 December 2034',
  'In 2015 Mosca estimated a 1 in 7 chance',
  'A 2,048-bit key has 617 digits.',
  'The key has only 25 or 26 bits.',
]) assert.ok(page.includes(words), 'the site no longer says: ' + words);
// the site's made-up keeper is the keeper of the story: the same three kinds of record and the same years, in the same order
const madeUp = /const MADE_UP = '([^']+)';/.exec(page);
assert.ok(madeUp, 'the site has a made-up keeper');
assert.deepEqual(F.keepers.wen.records.map((r) => r[1]), [30, 5, 40]);
assert.ok(new RegExp(`She says ${F.keepers.wen.records[0][1]} years for the photographs of a recipe notebook, ${F.keepers.wen.records[1][1]} for the stall’s accounts and ${F.keepers.wen.records[2][1]} for the helpers’ pay records\\.`).test(madeUp[1]), madeUp[1]);
assert.ok(/noodle stall/.test(madeUp[1]) && /noodle stall/.test(F.keepers.wen.role), 'the made-up keeper and the story name the same stall');
// the keeper's yes comes before the questions, and it covers the classmate who checks the work
assert.ok(page.indexOf("h('h3', {}, 'Ask first')") < page.indexOf("h('h3', {}, 'A keeper of records')"), 'the ticks come before the questions');
for (const words of [
  'Get their yes before you ask a single question.',
  'The keeper said yes to these questions, to a one-page plan from me, and to one classmate checking my work.',
  'Your keeper agreed to this in Step 1. Show these two parts only, and check first that neither says who your keeper is.',
  'A draft, your no, or no row left unknown each counts as much as a question that was sent.',
]) assert.ok(page.includes(words), 'the site no longer says: ' + words);
assert.equal(F.estimates.length, 4);
assert.deepEqual(F.estimates.map((e) => e.year), [2019, 2025, 2026, 2026]);
assert.deepEqual([F.chain.hide.status, F.chain.sunset.status, F.chain.sunset.shown], ['Draft', 'Draft', 34]);
console.log('harvest book checks passed');
