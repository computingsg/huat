'use strict';
// A draw anyone can check: the sums, the draw itself, the rigging test and two shuffles. None of it touches the page.
const Draw = (() => {
  const L = typeof Lib !== 'undefined' ? Lib : require('../shared/lib.js');

  // ---------- chances ----------
  // k places among n entries, each entry as likely as the others.
  const chances = (n, k) => {
    if (!(n >= 1) || !(k >= 0) || k > n) return null;
    const none = n > 1 ? ((n - k) * (n - k - 1)) / (n * (n - 1)) : 0;
    return { one: k / n, both: n > 1 ? (k * (k - 1)) / (n * (n - 1)) : 0, atLeastOne: 1 - none };
  };
  // Run the draw many times and count how often entry 1 wins, and how often entries 1 and 2 both win.
  const simulate = (n, k, runs) => {
    const rnd = L.fairMany();
    const a = Array.from({ length: n }, (_, i) => i);
    let one = 0, both = 0;
    for (let r = 0; r < runs; r++) {
      let w0 = false, w1 = false;
      for (let i = 0; i < k; i++) { // the first k places of a fair shuffle
        const j = i + rnd(n - i);
        const t = a[i]; a[i] = a[j]; a[j] = t;
        if (a[i] === 0) w0 = true; else if (a[i] === 1) w1 = true;
      }
      if (w0) one += 1;
      if (w0 && w1) both += 1;
    }
    return { n, k, runs, one, both };
  };

  // ---------- the draw ----------
  // The list: one entry on each line. Spaces at the ends and blank lines are dropped, and the entries are put in order.
  const cleanList = (text) => {
    const entries = String(text).split(/\r?\n/).map((x) => x.trim()).filter(Boolean).sort(L.byCodePoint);
    const dup = [...new Set(entries.filter((x, i) => i && x === entries[i - 1]))];
    return { entries, dup };
  };
  const listPrint = (entries) => L.fp(entries.join('\n'));
  const commitment = (secret) => L.fp(secret);
  // The same steps as the Python program on the page. Anyone who has the list, the secret and the public number gets the same order.
  const run = (entries, secret, pub) => {
    const lp = listPrint(entries);
    const seed = L.fp(secret + '|' + pub + '|' + lp);
    const scored = entries.map((e) => [L.fp(seed + '|' + e), e]).sort((a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : L.byCodePoint(a[1], b[1])));
    return { listPrint: lp, commitment: commitment(secret), seed, order: scored.map(([score, entry]) => ({ entry, score })) };
  };
  // The organiser cheats: try secret after secret until the favoured entry comes first.
  const rig = (entries, favoured, pub = '', limit = 200000) => {
    for (let i = 1; i <= limit; i++) {
      const secret = 'secret-' + i;
      if (run(entries, secret, pub).order[0].entry === favoured) return { secret, tries: i };
    }
    return null;
  };
  const placeOf = (entries, secret, pub, entry) => run(entries, secret, pub).order.findIndex((x) => x.entry === entry) + 1;

  // ---------- two shuffles ----------
  // Shuffle A looks fair: every position swaps with any position.
  const shuffleA = (a, rnd) => { const n = a.length; for (let i = 0; i < n; i++) { const j = rnd(n); const t = a[i]; a[i] = a[j]; a[j] = t; } return a; };
  // Shuffle B is fair: position i swaps with a position from 0 to i.
  const shuffleB = (a, rnd) => { for (let i = a.length - 1; i > 0; i--) { const j = rnd(i + 1); const t = a[i]; a[i] = a[j]; a[j] = t; } return a; };
  const ORDERS = ['ABC', 'ACB', 'BAC', 'BCA', 'CAB', 'CBA'];
  const compareShuffles = (runs) => {
    const rnd = L.fairMany();
    const count = (f) => { const c = Object.fromEntries(ORDERS.map((o) => [o, 0])); for (let r = 0; r < runs; r++) c[f(['A', 'B', 'C'], rnd).join('')] += 1; return ORDERS.map((o) => c[o]); };
    return { runs, orders: ORDERS, a: count(shuffleA), b: count(shuffleB) };
  };

  // ---------- digits ----------
  // Keep the characters 0 to 9 of any text. In a line of hexadecimal this drops a to f, and the digits that are left stay fair.
  const digitsOf = (text) => Array.from(String(text)).filter((c) => c >= '0' && c <= '9').map(Number);
  const programDigits = (seed, n) => { const g = L.program(seed); return Array.from({ length: n }, () => g.upTo(10)); };

  const SAMPLE = {
    list: ['E01', 'E02', 'E03', 'E04', 'E05', 'E06', 'E07', 'E08', 'E09', 'E10', 'E11', 'E12'].join('\n'),
    places: 5, secret: 'teh-tarik-0915', pub: '463251',
  };
  const PYTHON = [
    'import hashlib',
    '',
    'def fingerprint(text):',
    '    return hashlib.sha256(text.encode("utf-8")).hexdigest()',
    '',
    'entries = ["E01", "E02", "E03", "E04", "E05", "E06",',
    '           "E07", "E08", "E09", "E10", "E11", "E12"]',
    'places = 5',
    'secret = "teh-tarik-0915"',
    'public = "463251"',
    '',
    'entries.sort()',
    'list_print = fingerprint("\\n".join(entries))',
    'commitment = fingerprint(secret)',
    'seed = fingerprint(secret + "|" + public + "|" + list_print)',
    '',
    'scores = []',
    'for entry in entries:',
    '    scores.append([fingerprint(seed + "|" + entry), entry])',
    'scores.sort()',
    '',
    'print("List:", list_print)',
    'print("Commitment:", commitment)',
    'for i in range(places):',
    '    print(i + 1, scores[i][1])',
  ].join('\n');

  return { chances, simulate, cleanList, listPrint, commitment, run, rig, placeOf, shuffleA, shuffleB, compareShuffles, ORDERS, digitsOf, programDigits, SAMPLE, PYTHON };
})();
if (typeof module !== 'undefined') module.exports = Draw;
