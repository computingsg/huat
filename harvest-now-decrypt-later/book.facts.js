'use strict';
// The numbers that this mission's book pages print. Each one is worked out here by the mission's own sums in logic.js,
// so a page of a book cannot disagree with the site. books/tools/outline.js copies the result to
// books/gen/harvest-now-decrypt-later.json. The two keepers, their records, the inventory, the guesses for z and the
// recorded message are made up for the books. The facts about real keys, real letters and real proposals are fixed
// values with their sources beside them, read on 30 December 2026.
const H = require('./logic.js');
const fail = (why) => { throw new Error('harvest-now-decrypt-later/book.facts.js: ' + why); };
const sum = (a) => a.reduce((x, y) => x + y, 0);
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const round = (x, places) => Math.round(x * 10 ** places) / 10 ** places;
const lcm = (a, b) => (a / H.gcd(a, b)) * b;
// A small generator of numbers with a seed, so that the books print the same key and the same measurements each time.
const mulberry32 = (a) => () => { let t = (a += 0x6D2B79F5); t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const seeded = (seed) => { const g = mulberry32(seed); return (n) => Math.floor(g() * n); };

// ---------- Step 2: a key, broken by finding a pattern ----------
// One a for one N: the remainders of its powers up to the first 1, the period, the power half way along and the two
// highest common factors. why says what went wrong when this a gives no factor.
const work = (n, a) => {
  const powers = H.powers(a, n, 4000), r = powers.length;
  if (powers[r - 1] !== 1 || H.period(a, n) !== r) fail(`the powers of ${a} mod ${n} should end at the first 1`);
  const f = H.fromPeriod(a, r, n), even = r % 2 === 0, half = even ? H.powmod(a, r / 2, n) : null;
  return {
    n, a, powers, r, even, half, bits: H.bits(n),
    less: even ? half - 1 : null, more: even ? half + 1 : null,
    g1: even ? H.gcd(half - 1, n) : null, g2: even ? H.gcd(half + 1, n) : null,
    ok: f.ok, why: f.ok ? '' : f.why, p: f.ok ? f.p : null, q: f.ok ? f.q : null,
  };
};
const worked = {
  site: work(15, 7),      // the site's worked example
  turn: work(21, 2),      // the learner's first sum in Step 2
  minus: work(15, 14),    // the learner's second sum: half way is one less than N
  odd: work(21, 4),       // an odd period
  check: work(35, 2),     // a key to check by hand in Step 4
  fail33: work(33, 2),    // 2 gives nothing for 33
  ok33: work(33, 5),      // 5 does
};
if (!same(worked.site.powers, [7, 4, 13, 1]) || !same([worked.site.half, worked.site.p, worked.site.q], [4, 3, 5])) fail('the worked example should be the site’s: 7, 4, 13, 1 and 15 = 3 × 5');
if (!same(worked.turn.powers, [2, 4, 8, 16, 11, 1]) || !same([worked.turn.half, worked.turn.g1, worked.turn.g2], [8, 7, 3])) fail('N = 21 with a = 2 should give the period 6 and the factors 7 and 3');
if (worked.minus.why !== 'minus' || worked.minus.half !== 14) fail('N = 15 with a = 14 should fail because half way is one less than N');
if (worked.odd.why !== 'odd' || worked.odd.r !== 3) fail('N = 21 with a = 4 should have the odd period 3');
if (!worked.check.ok || worked.check.r !== 12 || worked.fail33.why !== 'minus' || !worked.ok33.ok) fail('the keys to check by hand should behave as the pages say');

// How many choices of a give the factors. The site's notes say: at least half, for a product of two primes.
const share = [15, 21, 33, 35].map((n) => {
  const all = H.coprimes(n), kind = (a) => { const f = H.fromPeriod(a, H.period(a, n), n); return f.ok ? 'ok' : f.why; };
  const by = (k) => all.filter((a) => kind(a) === k);
  const out = { n, all: all.length, good: by('ok').length, odd: by('odd'), minus: by('minus') };
  if (out.good * 2 < out.all || out.good + out.odd.length + out.minus.length !== out.all) fail(`at least half of the choices of a should work for ${n}`);
  return out;
});

// ---------- the mission on paper: a key in an envelope ----------
// A classmate multiplies two different primes from a short list and hands over the product. For each product: the period
// of 2, what it gives, and the first a that works when 2 does not. An a that shares a factor with N gives the factor at once.
const PAPER = [3, 5, 7, 11, 13, 17, 19, 23];
const firstThatWorks = (n) => {
  for (const a of H.BASES) { if (H.gcd(a, n) > 1) return { a, shares: true }; if (H.fromPeriod(a, H.period(a, n), n).ok) return { a, shares: false }; }
  fail(`no a works for ${n}`); return null;
};
const pairs = [];
for (let i = 0; i < PAPER.length; i++) for (let j = i + 1; j < PAPER.length; j++) {
  const p = PAPER[i], q = PAPER[j], n = p * q;
  if (p === 2 || q === 2) fail('the paper keys are odd');
  const w = work(n, 2), first = firstThatWorks(n), other = first.a === 2 || first.shares ? null : work(n, first.a);
  if (w.ok && (w.p !== p || w.q !== q)) fail(`the period of 2 should split ${n} into ${p} and ${q}`);
  if (lcm(H.period(2, p), H.period(2, q)) !== w.r) fail(`the period of 2 mod ${n} should be the lowest common multiple of its periods mod ${p} and mod ${q}`);
  pairs.push({ p, q, n, bits: w.bits, r: w.r, ok: w.ok, why: w.why, half: w.half, next: w.ok ? null : first.a, nextShares: w.ok ? false : first.shares, nextR: other ? other.r : null, nextHalf: other ? other.half : null });
}
const envelope = {
  primes: PAPER, pairs, count: pairs.length,
  longest: pairs.reduce((a, b) => (b.r > a.r ? b : a)),
  works: pairs.filter((x) => x.ok).length,
  largest: PAPER[PAPER.length - 2] * PAPER[PAPER.length - 1],
};
if (envelope.count !== 28 || envelope.longest.r > 250) fail('the paper keys should be 28 products, each with a period short enough to find by hand');
// Three of them to count by hand, with one, two and three more bits than the smallest.
const byHand = [[5, 7], [7, 11], [11, 23]].map(([p, q]) => { const w = work(p * q, 2); if (!w.ok) fail(`2 should work for ${p * q}`); return { p, q, n: w.n, bits: w.bits, r: w.r, half: w.half }; });

// ---------- how fast the slow part grows ----------
// The site's six keys. Each is two safe primes multiplied, with the period of 2 as the number of multiplications.
const ladder = H.LADDER.map((k) => ({ p: k.p, q: k.q, n: k.n, bits: k.bits, r: k.r }));
if (!same(ladder.map((k) => k.bits), [8, 12, 16, 20, 24, 26]) || byHand[2].n !== ladder[0].n || byHand[2].r !== ladder[0].r) fail('the site’s six keys should run from 8 to 26 bits, and the first should be the third key that is counted by hand');
ladder.forEach((k, i) => {
  if (i === 0) { k.times = null; k.perBit = null; return; }
  const prev = ladder[i - 1];
  k.times = round(k.r / prev.r, 1);
  k.perBit = round((k.r / prev.r) ** (1 / (k.bits - prev.bits)), 2);
});
const first = ladder[0], last = ladder[ladder.length - 1];
const perBit = (last.r / first.r) ** (1 / (last.bits - first.bits));
const REAL_BITS = 2048;
// The same rate carried on to a key of 2,048 bits, as a count of digits. The search would never be run: this is its size.
const digitsAtReal = Math.floor(Math.log10(last.r) + (REAL_BITS - last.bits) * Math.log10(perBit)) + 1;
const growth = {
  perBit: round(perBit, 2), from: first.bits, to: last.bits, realBits: REAL_BITS,
  realDigits: (2n ** BigInt(REAL_BITS - 1)).toString().length,      // the digits of a 2,048-bit number
  stepsDigits: Math.round(digitsAtReal / 10) * 10,                   // the digits of the count of multiplications, to the nearest ten
};
if (growth.perBit < 1.8 || growth.perBit > 2.1 || growth.realDigits !== 617) fail('the search should about double with each bit, and a 2,048-bit number has 617 digits');

// ---------- what a quantum computer would measure ----------
// A tiny case to draw: the period is 4 and the measurement has 16 possible results. For each result c, every arrow is
// turned by c × r / Q of a full turn from the one before. turns gives that as a fraction in lowest terms.
const lowest = (a, b) => { const g = H.gcd(a, b) || 1; return [a / g, b / g]; };
const tinyR = 4, tinyQ = 16, tinyP = Array.from(H.spectrum(tinyR, tinyQ));
const arrows = {
  r: tinyR, Q: tinyQ, count: Math.ceil(tinyQ / tinyR),
  results: tinyP.map((chance, c) => ({ c, quarter: ((tinyR * c) % tinyQ) / (tinyQ / 4), chance: round(chance, 4) })),
  peaks: tinyP.map((x, c) => (x > 1e-9 ? c : -1)).filter((c) => c >= 0),
};
if (!same(arrows.peaks, [0, 4, 8, 12]) || arrows.results.some((x) => x.chance !== 0 && x.chance !== 0.25) || arrows.count !== 4) fail('with period 4 and 16 results, the chance should be a quarter at 0, 4, 8 and 12 and nothing elsewhere');

// One N and one a: the size of the measurement, the most likely result near each multiple of Q/r, and what the
// ordinary computer makes of each. chance is the chance that one measurement gives the period, over every result.
const bestFraction = (c, Q, n) => { let best = [0, 1]; for (const [h, d] of H.convergents(c, Q)) { if (d >= n) break; best = [h, d]; } return best; };
const measure = (n, a) => {
  const r = H.period(a, n), Q = H.qFor(n), P = H.spectrum(r, Q);
  const peaks = Array.from({ length: r }, (_, k) => {
    const c = Math.round((k * Q) / r), got = H.periodFromMeasure(c, Q, a, n), frac = bestFraction(c, Q, n);
    // which multiples of the denominator were tried before one worked
    const tried = []; for (let t = 1; t <= 4 && frac[1] > 1 && t * frac[1] < n; t++) { tried.push(t * frac[1]); if (H.powmod(a, t * frac[1], n) === 1) break; }
    return { k, c, chance: round(P[c], 3), frac, den: got.den, tried, r: got.r, ok: got.r === r };
  });
  let chance = 0; for (let c = 0; c < Q; c++) if (H.periodFromMeasure(c, Q, a, n).r === r) chance += P[c];
  if (Math.abs(sum(Array.from(P)) - 1) > 1e-9) fail('the chances of all results should add up to 1');
  return { n, a, r, Q, qBits: Math.log2(Q), exact: Q % r === 0, peaks, onPeaks: round(sum(peaks.map((x) => P[x.c])), 3), chance: round(chance, 3), good: peaks.filter((x) => x.ok).length };
};
const measured = { coins: measure(15, 7), die: measure(21, 2) };
if (!measured.coins.exact || !same(measured.coins.peaks.map((x) => x.c), [0, 64, 128, 192]) || measured.coins.chance !== 0.75) fail('N = 15 with a = 7 should have four results of a quarter each, three of which give the period');
if (measured.die.exact || !same(measured.die.peaks.map((x) => x.c), [0, 85, 171, 256, 341, 427]) || measured.die.good !== 5 || measured.die.chance !== 0.813) fail('N = 21 with a = 2 should have six likely results, five of which give the period, and a chance of 0.813');

// ---------- a message recorded now and read later ----------
// The story's message, locked by the site's own toy key and read again by the site's own attack.
const MESSAGE = 'laksa on friday';
const key = H.makeKey(seeded(1107));
const locked = H.encrypt(MESSAGE, key.n, key.e);
const broken = H.breakKey(key.n);
const d = H.privateKey(broken.p, broken.q, key.e);
const recorded = {
  message: MESSAGE, n: key.n, e: key.e, bits: H.bits(key.n), blocks: locked.c, length: locked.len,
  tries: broken.tries, steps: broken.steps, p: broken.p, q: broken.q, d,
  read: H.decrypt(locked.c, locked.len, d, key.n), weeks: 4,
};
if (recorded.read !== MESSAGE || recorded.p * recorded.q !== recorded.n || ![25, 26].includes(recorded.bits)) fail('the recorded message should be read again once the key is broken, and the key should have 25 or 26 bits');
if (Math.min(recorded.p, recorded.q) !== Math.min(key.p, key.q)) fail('the attack should find the primes that made the key');

// A lock small enough to work by hand: N = 33 with e = 3. The private number d undoes e, and only someone who knows the
// two primes can work it out.
const toyP = 3, toyQ = 11, toyE = 3, toyM = 5;
const toyPhi = (toyP - 1) * (toyQ - 1), toyD = H.inverse(toyE, toyPhi), toyN = toyP * toyQ, toyC = H.powmod(toyM, toyE, toyN);
const squares = [toyC, H.powmod(toyC, 2, toyN), H.powmod(toyC, 4, toyN)];
const toy = { p: toyP, q: toyQ, n: toyN, e: toyE, phi: toyPhi, d: toyD, m: toyM, cube: toyM ** toyE, c: toyC, squares, product: squares[0] * squares[1] * squares[2], back: H.powmod(toyC, toyD, toyN) };
if (toy.d !== 7 || toy.back !== toy.m || (toy.e * toy.d) % toy.phi !== 1 || toy.product % toy.n !== toy.m) fail('the lock by hand should open again with d = 7');

// ---------- the keepers, the inventory and the sum (made up for the story) ----------
const YEAR = 2026;
const keepers = {
  wen: { role: 'My aunt, who keeps the records of our family’s noodle stall', records: [['Photographs of my grandmother’s recipe notebook', 30], ['The stall’s accounts and bills', 5], ['The helpers’ pay records and identity numbers', 40]] },
  adi: { role: 'My mother, who keeps our family’s documents', records: [['Scans of our identity cards and passports', 60], ['Medical reports', 60], ['Bank and insurance papers', 20]] },
};
// Wen's three guesses for z, as years: NIST's two dates, and one late guess.
const guesses = { soon: 2030, middle: 2035, late: 2050 };
const zs = [guesses.soon - YEAR, guesses.middle - YEAR, guesses.late - YEAR];
const Y = 2;
const KIND_NAME = Object.fromEntries(H.KINDS.map(([k, name]) => [k, name]));
// What uses cryptography, its kind, what was found, the years it must stay private, who must act, and where it was found out.
const ROWS = [
  ['The family chat that carries the photographs', 'unknown', 'The maker’s page did not say', 30, 'The provider', 'The app’s help pages'],
  ['The cloud drive’s website', 'kxpq', 'X25519MLKEM768', 30, 'The provider', 'The browser’s developer tools'],
  ['The files as the cloud drive stores them', 'sym', 'AES, 256 bits', 30, 'The provider', 'The provider’s security page'],
  ['My aunt’s email to the suppliers', 'kx', 'RSA, 2,048 bits', 5, 'The provider', 'The mail service’s help pages'],
  ['The signed tenancy agreement, a PDF', 'sig', 'RSA, 2,048 bits', 6, 'The keeper', 'The signature panel of the PDF'],
  ['The stall’s Wi-Fi', 'sym', 'AES, with a password', 1, 'The keeper', 'The router’s settings page'],
  ['The login of the accounts app', 'hash', 'Could not find out which', 5, 'The provider', 'The app’s help pages'],
  ['The bank’s app', 'unknown', 'The bank’s page did not say', 20, 'The provider', 'The bank’s security page'],
].map(([what, kind, found, x, who, where]) => {
  const j = H.judge(kind, x, Y, zs);
  return { what, kind, kindName: KIND_NAME[kind], found, x, who, where, worry: j.n, of: j.of, harvest: j.harvest, says: j.text, sums: kind === 'kx' ? zs.map((z) => H.worry(x, Y, z)) : kind === 'sig' ? zs.map((z) => Y > z) : null };
});
const inventory = { rows: ROWS, y: Y, guesses, zs, year: YEAR, unknown: ROWS.filter((r) => r.kind === 'unknown').length, harvest: ROWS.filter((r) => r.harvest).length };
if (ROWS.length !== 8 || inventory.unknown !== 2 || inventory.harvest !== 1) fail('the story’s inventory should have eight rows, two that could not be found out, and one where a copy made today can be read later');
// The sum for the keepers' own records, as if each travelled under a classical key exchange.
const mosca = {
  y: Y, zs,
  records: [...keepers.wen.records, ...keepers.adi.records].map(([what, x]) => ({ what, x, total: x + Y, worry: zs.map((z) => H.worry(x, Y, z)), n: zs.filter((z) => H.worry(x, Y, z)).length })),
  dinner: { x: 0, total: Y, n: zs.filter((z) => H.worry(0, Y, z)).length },
};
if (mosca.records[0].n !== 3 || mosca.records[1].n !== 1 || mosca.dinner.n !== 0) fail('the recipes should be exposed for all three guesses, the accounts for the soonest only, and a message about dinner for none');

// ---------- real keys: the records of ordinary computers ----------
// RSA-250: the announcement of 28 February 2020 (the site links to it). RSA-260: Eric Lu's post at
// cognition.com/blog/factoring-rsa-260. RSA-896: Stephen Weis's post at saweis.net/posts/rsa-896.html, which prints the
// two primes below. Their product is worked out here. It has 270 digits and 896 bits, and it begins with the digits
// that Wikipedia's article "RSA numbers" gives for RSA-896.
const P896 = 636606729769440499166579950236036751749912014371509557713570027508971809534551913252252094954941974952859310861988904737359709200557919n;
const Q896 = 647218161102195448058768698177623951380616936266986989243011933572862870905830904361851542450154852431416136790787107595965374752513489n;
const N896 = P896 * Q896;
const START896 = '41202343698665954385553136533257594817981169984432';
// A test for primes that needs no factors: Miller and Rabin's, with the first twelve primes as bases.
const powmodBig = (b, e, n) => { let r = 1n; b %= n; while (e > 0n) { if (e & 1n) r = (r * b) % n; b = (b * b) % n; e >>= 1n; } return r; };
const probablyPrime = (n) => {
  let dd = n - 1n, s = 0; while (dd % 2n === 0n) { dd /= 2n; s += 1; }
  return [2n, 3n, 5n, 7n, 11n, 13n, 17n, 19n, 23n, 29n, 31n, 37n].every((a) => {
    let x = powmodBig(a, dd, n); if (x === 1n || x === n - 1n) return true;
    for (let i = 1; i < s; i++) { x = (x * x) % n; if (x === n - 1n) return true; }
    return false;
  });
};
if (!N896.toString().startsWith(START896) || N896.toString(2).length !== 896 || !probablyPrime(P896) || !probablyPrime(Q896)) fail('the two primes of RSA-896 should be prime and multiply to a number of 896 bits that begins as RSA-896 does');
const dayOf = (s) => Date.parse(s + 'T00:00:00Z') / 86400000;
const records = {
  rsa250: { name: 'RSA-250', digits: 250, bits: 829, when: 'February 2020', coreYears: 2700 },
  rsa260: { name: 'RSA-260', digits: 260, bits: 862, date: '2026-09-03', when: '3 September 2026', gpuDays: 4900, gpuYears: 13.5 },
  rsa896: {
    name: 'RSA-896', date: '2026-09-19', when: '19 September 2026', gpuYears: 30, gpus: 2048, days: 10,
    p: P896.toString(), q: Q896.toString(), n: N896.toString(),
    pDigits: P896.toString().length, qDigits: Q896.toString().length, digits: N896.toString().length, bits: N896.toString(2).length,
  },
  shor: { n: 21, year: 2012 },      // Wikipedia, "Integer factorization records": the largest number reliably factored with Shor's algorithm
  small: 1024, real: REAL_BITS,
};
records.apart = dayOf(records.rsa896.date) - dayOf(records.rsa260.date);
if (records.rsa896.digits !== 270 || records.rsa896.pDigits !== 135 || records.rsa896.qDigits !== 135 || records.apart !== 16) fail('RSA-896 should have 270 digits, in two primes of 135, and follow RSA-260 by 16 days');

// ---------- a large quantum computer, on paper ----------
// Estimates of what it would take to break a 2,048-bit RSA key. Each is a calculation about a machine that has not been
// built. Gidney and Ekerå 2019 and Gidney 2025: arXiv 2505.15917, which the site links to. Webster and others, February
// 2026: arXiv 2602.11457. Pappalardo and others, October 2026: IACR ePrint 2026/2665, which assumes that one kind of
// error, the bit-flip, almost never happens.
const estimates = [
  { year: 2019, who: 'Gidney and Ekerå', qubits: 'about 20 million', time: 'about 8 hours' },
  { year: 2025, who: 'Gidney', qubits: 'fewer than 1 million', time: 'under a week' },
  { year: 2026, who: 'Webster and others', qubits: 'fewer than 100,000', time: 'not given in its summary' },
  { year: 2026, who: 'Pappalardo and others', qubits: 'about 23,000, of a kind called cat qubits', time: 'about 3 days' },
];
// The 256-bit elliptic curve problem, which most public blockchains rest on. Babbush and others, March 2026: arXiv 2603.28846.
const curve = { year: 2026, month: 'March', who: 'Babbush and others, at Google', qubits: 'fewer than half a million', time: 'minutes', bits: 256 };

// ---------- a public record that cannot be recalled ----------
// BIP 360 and BIP 361 as bips.dev showed them on 29 December 2026: both drafts. The share of coins is the claim of
// BIP 361's own authors, for 1 March 2026.
const chain = {
  hide: { name: 'BIP 360', status: 'Draft', since: 'December 2024' },
  sunset: { name: 'BIP 361', status: 'Draft', since: 'February 2026', shown: 34, asOf: '1 March 2026', blocksA: 160000, yearsA: 3, yearsB: 2 },
};

// ---------- letters read after four centuries ----------
// The letters of Mary, Queen of Scots, read by George Lasry, Norbert Biermann and Satoshi Tomokiyo and published in
// February 2023. From NPR (10 February 2023) and Smithsonian Magazine (10 February 2023). The Babington letters: the
// British Library's account of the gallows letter, and Wikipedia's article "Babington Plot".
const mary = {
  from: 1578, to: 1584, letters: 57, symbols: 200, symbolsInAll: 150000, words: 50000, readIn: 2023, readers: 3,
  leaked: [1583, 1584], known: 7,
  reply: '17 July 1586', babington: '20 September 1586', trial: 'October 1586', died: '8 February 1587', replyYear: 1586, diedYear: 1587,
};
mary.waited = mary.readIn - mary.to;                 // years from the last letter to the reading
mary.lostBefore = mary.letters - mary.known;         // letters that were thought lost
mary.months = (dayOf('1587-02-08') - dayOf('1586-07-17')) / 30.44;
if (mary.waited !== 439 || mary.lostBefore !== 50 || Math.round(mary.months) !== 7) fail('the letters waited 439 years, 50 of the 57 were thought lost, and Mary died about seven months after her reply to Babington');

// Census returns in Scotland stay closed for 100 years. National Records of Scotland, "Census records". The census of
// 19 June 1921 was opened in 2022.
const census = { years: 100, taken: 1921, opened: 2022, people: 4.8 };

module.exports = { worked, share, envelope, byHand, ladder, growth, arrows, measured, recorded, toy, keepers, inventory, mosca, records, estimates, curve, chain, mary, census };
