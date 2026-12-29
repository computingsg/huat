'use strict';
// Small tools that more than one mission uses: fingerprints, fair random numbers, a program's "random" numbers,
// checks on a list of numbers, and plain words for big numbers and long times. None of them touches the page.
const Lib = (() => {
  // ---------- fingerprints (SHA-256, written out so that a learner can read it) ----------
  const K256 = new Uint32Array([
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2]);
  const rotr = (x, n) => (x >>> n) | (x << (32 - n));
  const sha256 = (bytes) => {
    const len = bytes.length;
    const m = new Uint8Array(((len + 9 + 63) >> 6) << 6);
    m.set(bytes); m[len] = 0x80;
    const dv = new DataView(m.buffer);
    dv.setUint32(m.length - 8, Math.floor((len * 8) / 0x100000000)); dv.setUint32(m.length - 4, (len * 8) >>> 0);
    const H = new Uint32Array([0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19]);
    const w = new Uint32Array(64);
    for (let off = 0; off < m.length; off += 64) {
      for (let i = 0; i < 16; i++) w[i] = dv.getUint32(off + i * 4);
      for (let i = 16; i < 64; i++) {
        const s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >>> 3);
        const s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) | 0;
      }
      let [a, b, c, d, e, f, g, hh] = H;
      for (let i = 0; i < 64; i++) {
        const t1 = (hh + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ (~e & g)) + K256[i] + w[i]) | 0;
        const t2 = ((rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c))) | 0;
        hh = g; g = f; f = e; e = (d + t1) | 0; d = c; c = b; b = a; a = (t1 + t2) | 0;
      }
      H[0] += a; H[1] += b; H[2] += c; H[3] += d; H[4] += e; H[5] += f; H[6] += g; H[7] += hh;
    }
    return Array.from(H, (x) => x.toString(16).padStart(8, '0')).join('');
  };
  const utf8 = (s) => new TextEncoder().encode(String(s));
  // The fingerprint of a piece of text: 64 characters, each 0 to 9 or a to f. In Python: hashlib.sha256(text.encode("utf-8")).hexdigest()
  const fp = (s) => sha256(utf8(s));
  // Order text the way Python's sort does, by code point.
  const byCodePoint = (x, y) => {
    const a = Array.from(x), b = Array.from(y);
    for (let i = 0; i < a.length && i < b.length; i++) { const d = a[i].codePointAt(0) - b[i].codePointAt(0); if (d) return d; }
    return a.length - b.length;
  };

  // ---------- random numbers ----------
  const C = (typeof crypto !== 'undefined' && crypto.getRandomValues) ? crypto : null;
  // A whole number from 0 to n - 1, each as likely as the others. Numbers that would tip the balance are thrown away.
  const fairInt = (n) => {
    if (!C) return Math.floor(Math.random() * n);
    const limit = Math.floor(0x100000000 / n) * n;
    const one = new Uint32Array(1);
    do { C.getRandomValues(one); } while (one[0] >= limit);
    return one[0] % n;
  };
  // Many fair numbers one after another, for a simulation. It asks the device for 4,096 at a time.
  const fairMany = () => {
    const buf = new Uint32Array(4096); let i = buf.length;
    return (n) => {
      const limit = Math.floor(0x100000000 / n) * n;
      for (;;) {
        if (i >= buf.length) { if (C) C.getRandomValues(buf); else for (let j = 0; j < buf.length; j++) buf[j] = Math.floor(Math.random() * 0x100000000); i = 0; }
        const x = buf[i++];
        if (x < limit) return x % n;
      }
    };
  };
  const fairHex = (bytes) => { const a = new Uint8Array(bytes); if (C) C.getRandomValues(a); else for (let i = 0; i < bytes; i++) a[i] = Math.floor(Math.random() * 256); return Array.from(a, (x) => x.toString(16).padStart(2, '0')).join(''); };
  // A program's "random" numbers: next = (last x 48271) mod 2147483647. The same start always gives the same numbers.
  const program = (seed) => {
    let x = 1 + (Math.abs(Math.floor(Number(seed) || 0)) % 2147483646);
    return { next: () => { x = (x * 48271) % 2147483647; return x; }, upTo: (n) => { x = (x * 48271) % 2147483647; return Math.floor((x / 2147483647) * n); } };
  };

  // ---------- checks on a list of numbers ----------
  // values: every number the list may hold, in order, such as [1, 2, 3, 4, 5, 6].
  const seqStats = (a, values) => {
    const m = values.length;
    const counts = values.map((v) => a.filter((x) => x === v).length);
    let doubles = 0, steps = 0, run = a.length ? 1 : 0, longest = run;
    for (let i = 1; i < a.length; i++) {
      if (a[i] === a[i - 1]) { doubles += 1; run += 1; if (run > longest) longest = run; } else run = 1;
      if (Math.abs(a[i] - a[i - 1]) === 1) steps += 1;
    }
    const pairs = Math.max(0, a.length - 1);
    return { n: a.length, pairs, counts, doubles, steps, longest, expectDoubles: pairs / m, expectSteps: (pairs * 2 * (m - 1)) / (m * m) };
  };
  // Three simple guessers. Each sees the numbers so far and guesses the next one.
  const GUESSERS = [
    ['least', 'It guesses the number you have used least so far.', (seen, values) => { let best = values[0], n = Infinity; for (const v of values) { const c = seen.filter((x) => x === v).length; if (c < n) { n = c; best = v; } } return best; }],
    ['same', 'It guesses the same number again.', (seen) => seen[seen.length - 1]],
    ['up', 'It guesses one more than the last number.', (seen, values) => { const i = values.indexOf(seen[seen.length - 1]); return values[(i + 1) % values.length]; }],
  ];
  const guessScores = (a, values) => GUESSERS.map(([id, says, g]) => {
    let right = 0;
    for (let i = 1; i < a.length; i++) if (g(a.slice(0, i), values) === a[i]) right += 1;
    return { id, says, right, of: Math.max(0, a.length - 1) };
  });
  const bestGuess = (a, values) => guessScores(a, values).reduce((x, y) => (y.right > x.right ? y : x));

  // What the best of the three guessers scores on fair numbers, on average. This is the score that luck alone gives.
  const luck = (n, values, trials = 300) => {
    const rnd = fairMany(); let total = 0;
    for (let t = 0; t < trials; t++) total += bestGuess(Array.from({ length: n }, () => values[rnd(values.length)]), values).right;
    return total / trials;
  };

  // ---------- plain words ----------
  const group = (n) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  const round2 = (x) => (x >= 100 ? Math.round(x) : x >= 10 ? Math.round(x * 10) / 10 : Math.round(x * 100) / 100);
  const NAMES = [[1e12, 'trillion'], [1e9, 'billion'], [1e6, 'million'], [1e3, 'thousand']];
  // "about 2.2 billion" for a big number, and the number itself for a small one.
  const about = (n) => {
    const x = Number(n);
    if (x < 10000) return group(Math.round(x));
    if (x >= 1e15) return 'more than a thousand trillion';
    for (const [size, name] of NAMES) if (x >= size) return `about ${group(round2(x / size))} ${name}`;
    return group(Math.round(x));
  };
  const span = (seconds) => {
    const s = Number(seconds);
    if (s < 1) return 'less than a second';
    const units = [[31557600, 'year'], [86400, 'day'], [3600, 'hour'], [60, 'minute'], [1, 'second']];
    for (const [size, name] of units) {
      if (s >= size) {
        const n = s / size;
        if (n >= 1e15) return `more than a thousand trillion ${name}s`;
        const shown = n >= 10000 ? about(n).replace(/^about /, '') : group(Math.round(n));
        return `about ${shown} ${name}${Math.round(n) === 1 ? '' : 's'}`;
      }
    }
    return 'less than a second';
  };

  return { sha256, utf8, fp, byCodePoint, fairInt, fairMany, fairHex, program, luck, seqStats, GUESSERS, guessScores, bestGuess, group, about, span };
})();
if (typeof module !== 'undefined') module.exports = Lib;
