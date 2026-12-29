// Periods, factors, the ladder of keys, the simulated measurement, the toy key and the worry sum.
const assert = require('assert');
const H = require('../harvest-now-decrypt-later/logic.js');
const near = (a, b, d = 1e-9) => assert.ok(Math.abs(a - b) < d, a + ' is not near ' + b);
// the worked example: N = 15, a = 7
assert.deepEqual(H.powers(7, 15), [7, 4, 13, 1]);
assert.equal(H.period(7, 15), 4);
assert.deepEqual([H.gcd(48, 15), H.gcd(50, 15)], [3, 5]);
assert.deepEqual(H.fromPeriod(7, 4, 15), { ok: true, p: 3, q: 5, half: 4 });
// N = 21, a = 2
assert.deepEqual(H.powers(2, 21), [2, 4, 8, 16, 11, 1]);
assert.deepEqual(H.fromPeriod(2, 6, 21), { ok: true, p: 3, q: 7, half: 8 });
// the ways it can fail, so that another a must be chosen
assert.equal(H.period(4, 15), 2);
assert.deepEqual(H.fromPeriod(14, H.period(14, 15), 15), { ok: false, why: 'minus' });     // 14 is -1 mod 15
assert.deepEqual(H.fromPeriod(4, 2, 15), { ok: true, p: 3, q: 5, half: 4 });
assert.equal(H.period(16, 21), 3);
assert.deepEqual(H.fromPeriod(16, 3, 21), { ok: false, why: 'odd' });
// every a that shares no factor with 15, 21, 33 or 35 either gives the factors or fails for a stated reason
for (const n of [15, 21, 33, 35]) for (const a of H.coprimes(n)) {
  const r = H.period(a, n); assert.equal(H.powmod(a, r, n), 1);
  const f = H.fromPeriod(a, r, n);
  if (f.ok) assert.equal(f.p * f.q, n); else assert.ok(['odd', 'minus'].includes(f.why), n + ' ' + a + ' ' + f.why);
}
// small tools
assert.equal(H.powmod(2, 10, 1000), 24); assert.equal(H.powmod(5, 0, 7), 1); assert.equal(H.powmod(3, 4, 1), 0);
assert.equal(H.inverse(3, 10), 7); assert.equal(H.inverse(4, 10), null); assert.equal((65537 * H.inverse(65537, 4098 * 4110)) % (4098 * 4110), 1);
assert.deepEqual([H.bits(15), H.bits(16), H.bits(253)], [4, 5, 8]);
assert.deepEqual([2, 3, 4, 4099, 8191, 8189].map(H.isPrime), [true, true, false, true, true, false]);
assert.deepEqual(H.trial(15), { p: 3, steps: 2 }); assert.deepEqual(H.trial(59701), { p: 227, steps: 226 });
// the search can be run in pieces and gives the same answer
const s = H.periodSearch(2, 2773); let rounds = 0; while (!s.run(100)) rounds += 1;
assert.equal(s.r, 1334); assert.ok(rounds >= 13);
// the ladder: safe primes, the stated period of 2, and about N/2 steps each time
for (const k of H.LADDER) {
  assert.ok(H.isPrime(k.p) && H.isPrime(k.q) && H.isPrime((k.p - 1) / 2) && H.isPrime((k.q - 1) / 2), 'safe primes ' + k.n);
  assert.ok(k.n < H.MAXN);
  if (k.n < 1e6) assert.equal(H.period(2, k.n), k.r);
  assert.ok(k.r / k.n > 0.43 && k.r / k.n <= 0.5, k.n + ' ' + k.r / k.n);
  const f = H.fromPeriod(2, k.r, k.n); assert.ok(f.ok && f.p === k.p && f.q === k.q, 'period of 2 factors ' + k.n);
}
assert.deepEqual(H.LADDER.map((k) => k.bits), [8, 12, 16, 20, 24, 26]);
// the measurement: chances add up to 1, and the peaks sit at multiples of Q/r
for (const [r, Q] of [[4, 256], [6, 512], [12, 2048], [10, 2048], [2, 256]]) {
  const P = H.spectrum(r, Q); let total = 0; for (const x of P) total += x;
  near(total, 1, 1e-9);
  let near_peak = 0; for (let c = 0; c < Q; c++) { const k = Math.round((c * r) / Q); if (Math.abs(c - (k * Q) / r) <= 0.5) near_peak += P[c]; }
  assert.ok(near_peak > 0.4, `most of the chance is next to a peak for r ${r}: ${near_peak}`);
}
const P4 = H.spectrum(4, 256);
near(P4[0], 0.25); near(P4[64], 0.25); near(P4[128], 0.25); near(P4[192], 0.25); near(P4[1], 0);
assert.equal(H.pickFrom(P4, 0.1), 0); assert.equal(H.pickFrom(P4, 0.3), 64); assert.equal(H.pickFrom(P4, 0.99), 192);
assert.deepEqual(H.convergents(192, 256), [[0, 1], [1, 1], [3, 4]]);
assert.deepEqual(H.periodFromMeasure(192, 256, 7, 15), { r: 4, den: 4 });
assert.deepEqual(H.periodFromMeasure(128, 256, 7, 15), { r: 4, den: 2 });     // 128/256 is 1/2: the denominator is 2, and its multiple 4 is the period
assert.deepEqual(H.periodFromMeasure(0, 256, 7, 15), { r: 0, den: 1 });       // a measurement of 0 says nothing
assert.equal(H.qFor(15), 256); assert.equal(H.qFor(21), 512); assert.equal(H.qFor(35), 2048);
// for N = 21 and a = 2 the period is 6, which does not divide Q: most measurements still lead to it
{ const Q = H.qFor(21), P = H.spectrum(6, Q); let ok = 0; for (let c = 0; c < Q; c++) if (H.periodFromMeasure(c, Q, 2, 21).r === 6) ok += P[c]; assert.ok(ok > 0.6, 'chance that one measurement gives the period: ' + ok); console.log('N = 21, a = 2: one measurement gives the period with chance', ok.toFixed(3)); }
assert.deepEqual(H.coprimes(15), [2, 4, 7, 8, 11, 13, 14]);
// the toy key
assert.ok(H.PRIMES.length > 400 && H.PRIMES[0] === 4099 && H.PRIMES[H.PRIMES.length - 1] === 8191);
assert.ok(H.PRIMES[0] * H.PRIMES[1] > 2 ** 24 && 8191 * 8179 < H.MAXN);
let seed = 5; const rnd = (n) => { seed = (seed * 48271) % 2147483647; return seed % n; };
for (let i = 0; i < 8; i++) {
  const k = H.makeKey(rnd), text = ['teh tarik', 'nasi lemak 2 pax', 'é ñ 你好', 'a', ''][i % 5];
  const { c, len } = H.encrypt(text, k.n);
  assert.ok(c.every((x) => x < k.n));
  if (text.length > 2) assert.notEqual(H.decrypt(c, len, 1, k.n), text);            // the ciphertext is not the message
  // the attack: find a period, get the factors, make the private key, read the message
  const b = H.breakKey(k.n);
  assert.ok(b.p * b.q === k.n && b.p > 1 && b.q > 1, 'broke key ' + k.n);
  assert.ok(b.tries.slice(0, -1).every((x) => x.why === 'odd' || x.why === 'minus') && b.tries[b.tries.length - 1].why === '');
  assert.equal(H.decrypt(c, len, H.privateKey(b.p, b.q), k.n), text);
}
// a key that needs many tries: 2, 3, 5, 7 and 11 give an odd period, 13 gives minus one, and 17 gives the factors
{ const b = H.breakKey(4751 * 7559); assert.deepEqual(b.tries.map((x) => x.a + x.why), ['2odd', '3odd', '5odd', '7odd', '11odd', '13minus', '17']); assert.deepEqual([b.p, b.q], [4751, 7559]); }
assert.deepEqual(H.breakKey(15).tries, [{ a: 2, r: 4, why: '' }]);
assert.deepEqual([H.breakKey(21).p, H.breakKey(21).q], [3, 7]);
// when to worry
assert.equal(H.worry(10, 3, 12), true); assert.equal(H.worry(2, 3, 12), false); assert.equal(H.worry(5, 5, 10), false);
assert.deepEqual([H.judge('kx', 20, 2, [5, 10, 25]).n, H.judge('kx', 1, 1, [5, 10, 25]).n, H.judge('kx', 20, 2, [5, 10, 25]).harvest], [2, 0, true]);
assert.deepEqual([H.judge('sig', 50, 6, [5, 10, 25]).n, H.judge('sig', 50, 2, [5, 10, 25]).n, H.judge('sig', 50, 6, [5, 10, 25]).harvest], [1, 0, false]);
assert.deepEqual([H.judge('sym', 50, 9, [5, 10, 25]).n, H.judge('kxpq', 50, 9, [5, 10, 25]).n, H.judge('unknown', 1, 1, [5, 10, 25]).n], [0, 0, -1]);
assert.equal(H.KINDS.length, 7);
console.log('harvest logic checks passed');
