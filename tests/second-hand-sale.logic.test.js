// The sale record: prices, codes, refunds, totals and what a change does to the codes.
const assert = require('assert');
const Sale = require('../second-hand-sale/logic.js');
assert.equal(Sale.ALPHABET.length, 31);
assert.ok(!/[01ILO]/.test(Sale.ALPHABET));
// prices
for (const [t, c] of [['2', 200], ['2.5', 250], ['$2.50', 250], ['0.50', 50], [' 12 ', 1200], ['$ 3', 300], ['0', 0]]) assert.equal(Sale.cents(t), c, t);
for (const t of ['', 'abc', '-2', '2.555', '2,50', '1e3', '12345', null, undefined]) assert.equal(Sale.cents(t), null, String(t));
assert.equal(Sale.money(250), '$2.50'); assert.equal(Sale.money(-50), '-$0.50'); assert.equal(Sale.money(0), '$0.00');
assert.equal(Sale.median([300, 100, 200]), 200); assert.equal(Sale.median([100, 200]), 150); assert.equal(Sale.median([]), null);
// a record of six sales
const rec = [];
Sale.PRACTICE.forEach(([item, seller, cents, pay], i) => Sale.add(rec, { item, seller, cents, pay, i, t: 1000 + i }));
assert.deepEqual(rec.map((x) => x.n), [1, 2, 3, 4, 5, 6]);
assert.ok(rec.every((x) => /^[2-9A-HJKMNP-Z]{5}$/.test(x.code)), rec.map((x) => x.code).join(' '));
assert.equal(new Set(rec.map((x) => x.code)).size, 6);
assert.deepEqual(Sale.check(rec), { ok: true, bad: 0 });
// the same sales always give the same codes, and the time of day is not part of a code
const again = [];
Sale.PRACTICE.forEach(([item, seller, cents, pay], i) => Sale.add(again, { item, seller, cents, pay, i, t: 5 }));
assert.deepEqual(again.map((x) => x.code), rec.map((x) => x.code));
let t = Sale.totals(rec);
assert.deepEqual([t.cash, t.paynow, t.all, t.sold, t.refunds], [750, 650, 1400, 6, 0]);
assert.deepEqual(t.bySeller, { S1: 350, S2: 500, S3: 550 });
assert.deepEqual([...Sale.soldItems(rec)].sort(), [0, 1, 2, 3, 4, 5]);
// any change to a saved line is caught at that line
for (const [k, v] of [['cents', 100], ['item', 'Storybooks'], ['seller', 'S9'], ['pay', 'paynow']]) {
  const copy = rec.map((x) => ({ ...x })); copy[2][k] = v;
  assert.deepEqual(Sale.check(copy), { ok: false, bad: 3 }, k);
}
const gone = rec.filter((x) => x.n !== 4);
assert.equal(Sale.check(gone).bad, 5);   // a line taken out is caught at the next line
// a cheat who works out the codes again: the record agrees with itself, but not with what the sellers wrote down
const one = Sale.tamper(rec, [[3, 200]]);
assert.deepEqual(Sale.check(one.after), { ok: true, bad: 0 });
assert.deepEqual(one.differ, [3, 4, 5, 6]);
assert.deepEqual([one.before, one.total], [1400, 1300]);
// two changes that cancel: the total is the same, and every code from the first change on is different
const two = Sale.tamper(rec, [[2, 500], [5, 0]]);
assert.equal(two.total, 1400);
assert.deepEqual(two.differ, [2, 3, 4, 5, 6]);
assert.deepEqual(rec.map((x) => x.cents), [200, 400, 300, 150, 100, 250]);   // the real record was not touched
// a refund is a new line, and the thing can be sold again
const r = Sale.refund(rec, 2, 2000);
assert.deepEqual([r.n, r.cents, r.of, r.item, r.pay], [7, -400, 2, 'Board game', 'paynow']);
assert.deepEqual(Sale.check(rec), { ok: true, bad: 0 });
t = Sale.totals(rec);
assert.deepEqual([t.cash, t.paynow, t.all, t.sold, t.refunds], [750, 250, 1000, 5, 1]);
assert.ok(!Sale.soldItems(rec).has(1));
// the paper version: a change shows in every later code, and two changes that cancel still show
const paper = (prices) => { let c = 1; return prices.map((p) => (c = Sale.paperCode(c, p))); };
assert.deepEqual(paper([200, 400, 300]), [203, 9, 327]);
const p1 = paper([200, 400, 300, 150, 100, 250]), p2 = paper([200, 500, 300, 150, 0, 250]);
assert.equal(p1[0], p2[0]); assert.ok([1, 2, 3, 4, 5].every((i) => p1[i] !== p2[i]), p1 + ' / ' + p2);
// the cash that came from sales: the change from the start and money put in are taken away, and money taken out is added back
assert.equal(Sale.fromSales(2050, 1000, 0, 0), 1050);
assert.equal(Sale.fromSales(350), 350);
assert.equal(Sale.fromSales(1350, 1000, 500, 500), 350);
assert.equal(Sale.fromSales(850, 1000, 0, 500), 350);
console.log('codes:', rec.map((x) => x.code).join(' '));
console.log('sale logic checks passed');
