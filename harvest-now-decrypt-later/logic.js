'use strict';
// Harvest now, decrypt later: periods and factors, a toy key, what a quantum computer would measure, and the sum that says when to worry.
// Every N here is below 2 to the power 26, so that a product of two numbers below N is still an exact whole number in JavaScript.
const Hnd = (() => {
  const MAXN = 2 ** 26;
  const gcd = (a, b) => { a = Math.abs(a); b = Math.abs(b); while (b) { [a, b] = [b, a % b]; } return a; };
  const powmod = (b, e, n) => { let r = 1 % n; b %= n; while (e > 0) { if (e % 2 === 1) r = (r * b) % n; b = (b * b) % n; e = Math.floor(e / 2); } return r; };
  // The number that undoes a in multiplication mod m, or null if there is none.
  const inverse = (a, m) => { let [r0, r1] = [((a % m) + m) % m, m], [s0, s1] = [1, 0]; while (r1) { const q = Math.floor(r0 / r1); [r0, r1] = [r1, r0 - q * r1]; [s0, s1] = [s1, s0 - q * s1]; } return r0 === 1 ? ((s0 % m) + m) % m : null; };
  const bits = (n) => n.toString(2).length;
  const isPrime = (n) => { if (n < 2 || n % 1) return false; for (let d = 2; d * d <= n; d++) if (n % d === 0) return false; return true; };
  // The powers of a mod n, up to the first 1: a, a squared, a cubed, and so on.
  const powers = (a, n, most = 200) => { const out = []; let x = a % n; while (out.length < most) { out.push(x); if (x === 1) break; x = (x * a) % n; } return out; };
  // The period of a mod n: the smallest r above 0 with a to the power r equal to 1. The search tries the powers one by one, in pieces, so that a page can show progress.
  const periodSearch = (a, n) => {
    const s = { r: 1, x: a % n, done: false, steps: 1 };
    s.done = s.x === 1;
    s.run = (most) => { let { x, r } = s; const stop = r + most; while (x !== 1 && r < stop) { x = (x * a) % n; r += 1; } s.x = x; s.r = r; s.steps = r; s.done = x === 1; return s.done; };
    return s;
  };
  const period = (a, n) => { const s = periodSearch(a, n); while (!s.run(1e7)); return s.r; };
  // The ordinary end of Shor's algorithm: from the period to the factors.
  const fromPeriod = (a, r, n) => {
    if (r % 2) return { ok: false, why: 'odd' };
    const half = powmod(a, r / 2, n);
    if (half === n - 1) return { ok: false, why: 'minus' };
    const p = gcd(half - 1, n), q = gcd(half + 1, n);
    if (p === 1 || p === n || q === 1 || q === n) return { ok: false, why: 'trivial' };
    return { ok: true, p: Math.min(p, q), q: Math.max(p, q), half };
  };
  // The values of a to try, in order. One a in every two or so gives the factors, so a few are enough.
  const BASES = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97];
  // The whole attack in one go, for a test: every a tried, what each gave, and the steps taken in all.
  const breakKey = (n) => {
    const tries = []; let steps = 0;
    for (const a of BASES) {
      if (gcd(a, n) > 1) return { tries, steps, p: gcd(a, n), q: n / gcd(a, n) };
      const r = period(a, n), f = fromPeriod(a, r, n); steps += r; tries.push({ a, r, why: f.ok ? '' : f.why });
      if (f.ok) return { tries, steps, p: f.p, q: f.q };
    }
    return { tries, steps, p: 0, q: 0 };
  };
  // Trying divisors one by one: how many tries until the smallest factor is found.
  const trial = (n) => { for (let d = 2; d * d <= n; d++) if (n % d === 0) return { p: d, steps: d - 1 }; return { p: n, steps: Math.floor(Math.sqrt(n)) }; };
  // Keys of growing size, each made from two safe primes, with the period of 2 worked out beforehand so that a test can check the page.
  const LADDER = [
    { p: 11, q: 23, r: 110 }, { p: 47, q: 59, r: 1334 }, { p: 227, q: 263, r: 29606 },
    { p: 839, q: 1019, r: 426542 }, { p: 2903, q: 2963, r: 4297862 }, { p: 5807, q: 5939, r: 17238014 },
  ].map((x) => ({ ...x, n: x.p * x.q, bits: bits(x.p * x.q) }));

  // ---------- what a quantum computer would measure ----------
  // After the quantum Fourier transform, the chance of measuring each c from 0 to Q - 1, when the period is r.
  // The amplitudes of x = 0, r, 2r and so on add up near multiples of Q/r and cancel elsewhere.
  const spectrum = (r, Q) => {
    const M = Math.ceil(Q / r), P = new Float64Array(Q);
    for (let c = 0; c < Q; c++) {
      const half = (Math.PI * ((r * c) % Q)) / Q, s = Math.sin(half);
      P[c] = Math.abs(s) < 1e-12 ? M / Q : (Math.sin(M * half) ** 2) / (s * s * Q * M);
    }
    return P;
  };
  const pickFrom = (P, u) => { let t = 0; for (let c = 0; c < P.length; c++) { t += P[c]; if (u < t) return c; } return P.length - 1; };
  // The fractions that come closer and closer to c/Q, found by the continued fraction of c/Q.
  const convergents = (c, Q) => {
    const out = []; let [h0, h1, k0, k1] = [0, 1, 1, 0], [a, b] = [c, Q];
    while (b) { const t = Math.floor(a / b); [h0, h1] = [h1, t * h1 + h0]; [k0, k1] = [k1, t * k1 + k0]; out.push([h1, k1]); [a, b] = [b, a - t * b]; }
    return out;
  };
  // From one measurement to a period. The best fraction for c/Q with a denominator below n is k/r in lowest terms,
  // so its denominator divides the period: try it, then two, three and four times it.
  const periodFromMeasure = (c, Q, a, n) => {
    let den = 1;
    for (const [, d] of convergents(c, Q)) { if (d >= n) break; den = d; }
    if (den < 2) return { r: 0, den };
    for (let k = 1; k <= 4 && k * den < n; k++) if (powmod(a, k * den, n) === 1) return { r: k * den, den };
    return { r: 0, den };
  };
  const qFor = (n) => { let Q = 1; while (Q < n * n) Q *= 2; return Q; };
  const coprimes = (n) => { const out = []; for (let a = 2; a < n; a++) if (gcd(a, n) === 1) out.push(a); return out; };

  // ---------- a toy key ----------
  // Two primes of 13 bits. N is then above 2 to the power 24, so each block of three bytes fits, and below 2 to the power 26.
  const PRIMES = (() => { const out = []; for (let p = 4099; p <= 8191; p++) if (isPrime(p)) out.push(p); return out; })();
  const E = 65537;
  const makeKey = (rnd) => { const p = PRIMES[rnd(PRIMES.length)]; let q = p; while (q === p) q = PRIMES[rnd(PRIMES.length)]; return { p, q, n: p * q, e: E }; };
  const privateKey = (p, q, e = E) => inverse(e, (p - 1) * (q - 1));
  const bytesOf = (text) => Array.from(new TextEncoder().encode(text));
  // Each block of three bytes becomes one number, which is raised to the power e mod n. A real system also adds random padding.
  const encrypt = (text, n, e = E) => {
    const b = bytesOf(text), c = [];
    for (let i = 0; i < b.length; i += 3) c.push(powmod((b[i] << 16) | ((b[i + 1] || 0) << 8) | (b[i + 2] || 0), e, n));
    return { c, len: b.length };
  };
  const decrypt = (c, len, d, n) => {
    const b = [];
    for (const x of c) { const m = powmod(x, d, n); b.push((m >> 16) & 255, (m >> 8) & 255, m & 255); }
    return new TextDecoder().decode(new Uint8Array(b.slice(0, len)));
  };

  // ---------- when to worry ----------
  // x: years the secret must last. y: years to change the system. z: years until a quantum computer can break it.
  const worry = (x, y, z) => x + y > z;
  const KINDS = [
    ['kx', 'Key exchange or public-key encryption, classical', 'RSA, Diffie-Hellman, ECDH, X25519'],
    ['kxpq', 'Key exchange, hybrid or post-quantum', 'ML-KEM, X25519MLKEM768, PQ3'],
    ['sig', 'Signature, classical', 'RSA, ECDSA, Ed25519'],
    ['sigpq', 'Signature, post-quantum', 'ML-DSA, SLH-DSA'],
    ['sym', 'Symmetric encryption', 'AES, ChaCha20'],
    ['hash', 'Hash or password hash', 'SHA-256, Argon2'],
    ['unknown', 'I could not find out', ''],
  ];
  // What a row of the inventory faces. zs holds the three guesses for z.
  const judge = (kind, x, y, zs) => {
    if (kind === 'kx') { const n = zs.filter((z) => worry(x, y, z)).length; return { n, of: zs.length, harvest: true, text: 'A copy made today can be read once a large quantum computer exists.' }; }
    if (kind === 'sig') { const n = zs.filter((z) => y > z).length; return { n, of: zs.length, harvest: false, text: 'A signature hides nothing, so copying one today gains nothing. But the signature can be forged once a large quantum computer exists, so it must be replaced before then.' }; }
    if (kind === 'kxpq' || kind === 'sigpq') return { n: 0, of: zs.length, harvest: false, text: 'No quantum attack on it is known. The algorithms are new, which is why a hybrid keeps an older one beside them.' };
    if (kind === 'sym') return { n: 0, of: zs.length, harvest: false, text: 'A quantum computer weakens it in theory and does not break it. Check how its key is agreed or wrapped, because that part may be classical.' };
    if (kind === 'hash') return { n: 0, of: zs.length, harvest: false, text: 'A quantum computer weakens it in theory and does not break it. A weak password is the bigger risk.' };
    return { n: -1, of: zs.length, harvest: false, text: 'Not known yet. Finding out is the next step, and “I could not find out” is a finding.' };
  };
  return { MAXN, gcd, powmod, inverse, bits, isPrime, powers, periodSearch, period, fromPeriod, BASES, breakKey, trial, LADDER, spectrum, pickFrom, convergents, periodFromMeasure, qFor, coprimes, PRIMES, E, makeKey, privateKey, encrypt, decrypt, worry, KINDS, judge };
})();
if (typeof module !== 'undefined') module.exports = Hnd;
