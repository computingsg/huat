'use strict';
// The second-hand sale: the record that checks itself, its totals and the paper version. No page code here, so Node can test it.
const Sale = (() => {
  const L = typeof Lib !== 'undefined' ? Lib : require('../shared/lib.js');
  // Letters and digits that are hard to mix up when read aloud or copied by hand: no 0, 1, I, L or O.
  const ALPHABET = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
  const START = 'START';
  // A line's check code: five characters made from the line and the code of the line before it.
  const code = (prev, line) => {
    const hex = L.fp([prev, line.n, line.item, line.seller, line.cents, line.pay, line.of || ''].join('|'));
    let out = '';
    for (let i = 0; i < 5; i++) out += ALPHABET[parseInt(hex.slice(i * 2, i * 2 + 2), 16) % ALPHABET.length];
    return out;
  };
  // Adds a line to the end of a record. Lines are never changed or removed: a refund is a new line.
  const add = (lines, entry) => {
    const line = { n: lines.length + 1, t: entry.t || 0, item: String(entry.item).trim(), seller: String(entry.seller).trim(), cents: entry.cents, pay: entry.pay, of: entry.of || 0, i: entry.i == null ? -1 : entry.i };
    line.code = code(lines.length ? lines[lines.length - 1].code : START, line);
    lines.push(line);
    return line;
  };
  const refund = (lines, n, t) => { const x = lines[n - 1]; return add(lines, { t, item: x.item, seller: x.seller, cents: -x.cents, pay: x.pay, of: n, i: x.i }); };
  // Works out every code again from the first line. The first line whose saved code differs is where the record was changed.
  const check = (lines) => {
    let prev = START;
    for (const line of lines) { if (code(prev, line) !== line.code) return { ok: false, bad: line.n }; prev = line.code; }
    return { ok: true, bad: 0 };
  };
  // What someone who holds the device could do after a change: work out every code again, so that the record agrees with itself.
  const recode = (lines) => { const out = []; for (const x of lines) add(out, x); return out; };
  const refunded = (lines) => new Set(lines.filter((x) => x.of).map((x) => x.of));
  // The sales that stand: lines that are sales, and were not undone later.
  const kept = (lines) => { const back = refunded(lines); return lines.filter((x) => !x.of && !back.has(x.n)); };
  const totals = (lines) => {
    const back = refunded(lines);
    const t = { cash: 0, paynow: 0, all: 0, sold: 0, refunds: back.size, bySeller: {} };
    for (const x of lines) {
      t[x.pay === 'paynow' ? 'paynow' : 'cash'] += x.cents; t.all += x.cents;
      t.bySeller[x.seller] = (t.bySeller[x.seller] || 0) + x.cents;
    }
    t.sold = kept(lines).length;
    return t;
  };
  // The places in the item list that are sold now: sold, and not brought back.
  const soldItems = (lines) => new Set(kept(lines).filter((x) => x.i >= 0).map((x) => x.i));
  // "2", "2.5", "$2.50" and "0.50" are prices. Anything else is not.
  const cents = (text) => {
    const m = /^\$?\s*(\d{1,4})(?:\.(\d{1,2}))?$/.exec(String(text == null ? '' : text).trim());
    if (!m) return null;
    return Number(m[1]) * 100 + (m[2] ? Number(m[2].padEnd(2, '0')) : 0);
  };
  const money = (c) => (c < 0 ? '-' : '') + '$' + (Math.abs(c) / 100).toFixed(2);
  const median = (nums) => { if (!nums.length) return null; const a = [...nums].sort((x, y) => x - y); const m = a.length >> 1; return a.length % 2 ? a[m] : Math.round((a[m - 1] + a[m]) / 2); };
  // Changes the price on one or more lines of a copy, then works out the codes again, as a cheat with the device would.
  const tamper = (lines, changes) => {
    const copy = lines.map((x) => ({ ...x }));
    for (const [n, c] of changes) copy[n - 1].cents = c;
    const after = recode(copy);
    return { after, differ: after.filter((x, i) => x.code !== lines[i].code).map((x) => x.n), before: totals(lines).all, total: totals(after).all };
  };
  // A code that can be worked out by hand: three times the code before, plus the price in cents, keeping the last three digits.
  const paperCode = (prev, c) => (((prev * 3 + c) % 1000) + 1000) % 1000;
  // The cash that came from sales: what is in the box now, less the change that was in it at the start and any money put in
  // during the sale, plus any money taken out. A note that is swapped for coins changes none of these.
  const fromSales = (now, start, added, out) => now - (start || 0) - (added || 0) + (out || 0);
  const PRACTICE = [['Storybook', 'S1', 200, 'cash'], ['Board game', 'S2', 400, 'paynow'], ['School shirt', 'S3', 300, 'cash'], ['Puzzle', 'S1', 150, 'cash'], ['Comic', 'S2', 100, 'cash'], ['Soft toy', 'S3', 250, 'paynow']];
  return { ALPHABET, START, code, add, refund, check, recode, kept, totals, soldItems, cents, money, median, tamper, paperCode, fromSales, PRACTICE };
})();
if (typeof module !== 'undefined') module.exports = Sale;
