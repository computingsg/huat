// The numbers that the books print for The second-hand sale. Loading the file runs its own checks on the story:
// the ten buyers, the twelve things, the practice record, the cheats, the day of the sale and what buyers did.
// The checks below are on what the Teaching guide and the Solutions book add.
const assert = require('assert');
const fs = require('fs');
const path = require('path');
const Sale = require('../second-hand-sale/logic.js');
const F = require('../second-hand-sale/book.facts.js');
const cents = (s) => Math.round(Number(String(s).replace(/[$,\s]/g, '').replace('−', '-')) * 100);
const sum = (a) => a.reduce((x, y) => x + y, 0);
const hand = (prices) => { let prev = F.firstCode; return prices.map((c) => (prev = Sale.paperCode(prev, c))); };
const PRICES = Sale.PRACTICE.map((r) => r[2]);
const CODES = hand(PRICES);

// ---- the rule as the books state it: three times the code before, plus the cents, and keep the last three digits ----
assert.equal(F.firstCode, 1);
assert.deepEqual(CODES, F.practice.codes);
for (const l of F.practice.lines) {
  assert.equal(l.times, l.prev * 3);
  assert.equal(l.total, l.times + l.cents);
  assert.equal(l.code, l.total % 1000);
}
// the made-up sentences of the five levels: "Three times 203 is 609, plus 400 … 1,009. So I write 9?"
assert.equal(F.practice.lines[1].prev, 203);
assert.equal(F.practice.lines[1].total, 1009);
assert.equal(F.practice.lines[1].code, 9);
assert.equal(F.practice.lines[2].code, 327);

// ---- the two codes ----
assert.equal(F.codes.hand, 1000);
assert.equal(F.codes.letters, 31);
assert.equal(F.codes.site, 28629151);                                  // 31 × 31 × 31 × 31 × 31
assert.ok(F.practice.lines.every((l) => /^[0-9A-Z]{5}$/.test(l.site)));
// The Solutions book names the button that records the six practice sales on the site.
const page = fs.readFileSync(path.join(__dirname, '..', 'second-hand-sale', 'mission.js'), 'utf8');
assert.ok(page.includes('Add six made-up sales'), 'the Solutions book quotes the button "Add six made-up sales"');

// ---- one changed price changes its own code and every code after it, unless it changes by $10.00 or a multiple ----
for (let n = 1; n <= PRICES.length; n++) {
  for (let d = -2000; d <= 3000; d += 5) {
    if (d === 0 || PRICES[n - 1] + d <= 0) continue;
    const now = hand(PRICES.map((c, i) => (i === n - 1 ? c + d : c)));
    const differ = now.map((c, i) => (c !== CODES[i] ? i + 1 : 0)).filter(Boolean);
    const want = d % 1000 === 0 ? [] : PRICES.map((_, i) => i + 1).filter((i) => i >= n);
    assert.deepEqual(differ, want, `line ${n} changed by ${d} cents`);
  }
}
// ---- if every code agrees, every change was a multiple of $10.00. So all the codes and the total catch any change of price below $10.00 ----
let seed = 20261230;
const rnd = (k) => { seed = (seed * 1103515245 + 12345) % 2147483648; return seed % k; };
for (let t = 0; t < 20000; t++) {
  const now = PRICES.map((c) => (rnd(3) ? c : Math.max(5, c + (rnd(801) - 400) * 5)));
  if (hand(now).every((c, i) => c === CODES[i])) assert.ok(now.every((c, i) => (c - PRICES[i]) % 1000 === 0));
}
// a pair that hides in the later codes: the second change is three times the first, the other way, on the next line
assert.deepEqual(F.cheats.hide.differ, [2]);
assert.equal(F.cheats.hide.changes[1].byCents, 3 * F.cheats.hide.changes[0].byCents);
// a pair two lines apart that keeps the total and the last code: nine times the first change ends in the second
const far = F.cheats.far;
assert.equal(far.same, 1);
assert.deepEqual(far.differ, [1, 2]);
assert.deepEqual(far.pageDiffer, [1, 2, 3, 4, 5, 6]);                   // the site's code changes on every line
assert.equal(far.changes[0].byCents, 125);
assert.equal((9 * far.changes[0].byCents) % 1000, far.changes[1].byCents);
assert.equal(far.lines[far.lines.length - 1].code, F.practice.last);
// exactly $10.00: no hand code changes, and the total still shows it
assert.equal(F.cheats.ten.changes[0].byCents, 1000);
assert.deepEqual(F.cheats.ten.differ, []);
assert.equal(F.cheats.ten.same, 0);

// ---- the hand code is made from the price alone ----
assert.equal(Sale.paperCode.length, 2);                                  // the code before, and the cents
assert.deepEqual(F.swapSeller.pageDiffer, [2, 3, 4, 5, 6]);              // the site's code sees a changed seller

// ---- a thing that comes back ----
assert.equal(F.backLow.times, 27);
assert.equal(F.backLow.times + 1000 - F.backLow.cents, 777);
assert.equal(F.backLow.code, 777);
const back = F.day.back;
assert.equal(back.times - cents(back.price), back.code);                // 783 − 250 = 533, with nothing to add
assert.equal(back.code, 533);

// ---- the day, the count and the shares ----
assert.equal(F.day.count.lines, F.day.n - 1);                            // the late line was not yet written
assert.equal(cents(F.day.count.cash) - cents(F.day.count.record.cash), cents(F.day.late.price));
assert.equal(F.day.count.paynow, F.day.count.record.paynow);
const E = F.day.end;
assert.equal(sum(E.sellers.map((s) => cents(s.sold))), cents(E.all));
assert.equal(sum(E.sellers.map((s) => cents(s.half))), cents(E.shared));
assert.equal(cents(E.shared) + cents(E.sellersGet), cents(E.all));
assert.equal(cents(E.cash) + cents(E.paynow), cents(E.all));

// ---- the change in the box: $20.50 at the count, less the $10.00 from the start, is $10.50 from sales ----
const C = F.day.count;
assert.equal(C.start, '$10.00');
assert.equal(C.box, '$20.50');
assert.equal(cents(C.box) - cents(C.start), cents(C.cash));
assert.equal(Sale.fromSales(cents(C.box), cents(C.start), 0, 0), cents(C.cash));
assert.equal(cents(C.cash) - cents(C.record.cash), 100);                 // $1.00 too much, before the late line
assert.equal(F.day.after.cash, C.cash);                                  // with the late line, the cash agrees at $10.50
assert.equal(cents(E.cash), cents(C.cash) - cents(back.price));          // $8.00 after Monday's refund
assert.equal(cents(E.cash) + cents(E.paynow), 1250);

// ---- the three twists in the Textbook's numbers ----
const T = F.twists;
assert.equal(cents(T.back.before) - cents(T.back.after), cents(back.price));
assert.equal(cents(T.back.halfBefore) * 2, cents(T.back.before));
assert.equal(cents(T.back.halfAfter) * 2, cents(T.back.after));
assert.equal(T.half.n, F.day.unsold.length);
assert.deepEqual(T.half.list.map((x) => x.what), F.day.unsold);
assert.equal(sum(T.half.list.map((x) => cents(x.price))), cents(T.half.full));
assert.equal(sum(T.half.list.map((x) => cents(x.half))), cents(T.half.cut));
assert.equal(cents(T.half.cut) * 2, cents(T.half.full));
assert.equal(cents(T.short.recordCash) - cents(T.short.cash), cents(T.short.by));
assert.equal(cents(T.short.paynow) - cents(T.short.recordPaynow), cents(T.short.by));
assert.equal(cents(T.short.cash) + cents(T.short.paynow), cents(T.short.recordCash) + cents(T.short.recordPaynow));   // the money is all there
assert.equal(cents(T.short.price), cents(T.short.by));

// ---- what buyers said and what they did ----
assert.equal(F.after.yesBought + F.after.noBought, F.after.bought);
assert.equal(F.after.bought + F.after.others, F.day.sold);
assert.equal(F.after.came + F.after.noCard, F.buyers.asked);            // a card was shown, or the team does not know
assert.ok(F.after.list.every((b) => !b.bought || b.came === 1));         // nobody is said to have bought without a card
// the two middle prices: the most that seven buyers named, and the prices of the seven things that were sold and kept
const named = F.buyers.pays.map(cents), kept = F.after.paid.map(cents);
assert.equal(named.length, 7); assert.equal(kept.length, 7);
assert.equal(Sale.median(named), 200); assert.equal(Sale.median(kept), 150);
// the eight sales of the Friday, before the car came back, have another middle: $1.75
assert.equal(Sale.median(F.day.lines.map((l) => l.cents)), 175);
assert.equal(F.after.midSold, '$1.75');
console.log('second-hand-sale book facts: all checks passed');
