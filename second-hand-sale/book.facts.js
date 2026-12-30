'use strict';
// The numbers that this mission's book pages print. Each one is worked out here by the mission's own sums in logic.js,
// so a page of a book cannot disagree with the site. books/tools/outline.js copies the result to
// books/gen/second-hand-sale.json. The buyers, the things, the sales and the counts below are made up for the story.
// No class has run this sale.
const Sale = require('./logic.js');
const { money, median, paperCode } = Sale;
const fail = (why) => { throw new Error('second-hand-sale/book.facts.js: ' + why); };
const sum = (a) => a.reduce((x, y) => x + y, 0);
const sorted = (a) => [...a].sort((x, y) => x - y);

// ---------- Step 1: ten buyers ----------
// who and what are places in the page's two lists: My age, Older pupil, Parent, Teacher, Other adult; Book, Toy or game, Uniform, Nothing.
// pay is the most they would pay, in cents. came says that the buyer showed their card at the table on the day of the sale, and
// bought names what they went home with. A buyer with came 0 showed no card: the team does not know whether they stayed away.
const NOTHING = 3;
// People who did not want to answer. The team thanked them and asked someone else, so they have no row.
const DECLINED = 2;
const ASKED = [
  { who: 0, what: 0, pay: 200, came: 1, bought: 'Storybook' },
  { who: 1, what: 1, pay: 300, came: 1, bought: '' },
  { who: 2, what: 2, pay: 500, came: 1, bought: 'School shirt' },
  { who: 3, what: 0, pay: 200, came: 1, bought: '' },
  { who: 0, what: NOTHING, pay: 0, came: 0, bought: '' },
  { who: 2, what: 0, pay: 150, came: 0, bought: '' },
  { who: 0, what: 1, pay: 250, came: 1, bought: 'Soft toy' },
  { who: 4, what: NOTHING, pay: 0, came: 1, bought: 'Comic' },
  { who: 1, what: 0, pay: 100, came: 0, bought: '' },
  { who: 2, what: NOTHING, pay: 0, came: 0, bought: '' },
];
const yes = ASKED.filter((b) => b.what !== NOTHING);
const pays = sorted(yes.map((b) => b.pay));
const buyers = {
  list: ASKED.map((b, i) => ({ n: i + 1, who: b.who, what: b.what, pay: b.what === NOTHING ? '' : money(b.pay) })),
  asked: ASKED.length, yes: yes.length, no: ASKED.length - yes.length, declined: DECLINED,
  book: yes.filter((b) => b.what === 0).length, toy: yes.filter((b) => b.what === 1).length, uniform: yes.filter((b) => b.what === 2).length,
  pays: pays.map(money), mid: money(median(pays)), midAt: (pays.length + 1) / 2, low: money(pays[0]), high: money(pays[pays.length - 1]),
};
if (buyers.asked !== 10 || pays.length % 2 !== 1) fail('the story needs ten buyers, and an odd number of prices so that one price is in the middle');
if (median(pays) !== 200) fail('the middle price that the buyers named should be $2.00');

// ---------- Step 2: one price, one prediction ----------
const first = { price: money(300), new: money(1200), guess: yes.length, adi: 5 };

// ---------- Step 4, part 1: the things, their sellers and their prices ----------
const THINGS = [
  ['Storybook', 'S1', 200], ['Comic', 'S1', 100], ['Puzzle', 'S1', 150],
  ['School shirt', 'S2', 300], ['Remote car', 'S2', 250], ['Board game', 'S2', 400],
  ['Soft toy', 'S3', 250], ['Picture book', 'S3', 150],
  ['School shorts', 'S4', 300], ['Card game', 'S4', 100],
  ['Chapter book', 'S5', 200], ['Yo-yo', 'S5', 100],
];
const prices = sorted(THINGS.map((t) => t[2]));
const SELLERS = [...new Set(THINGS.map((t) => t[1]))];
const things = {
  list: THINGS.map(([what, seller, c], i) => ({ n: i + 1, what, seller, price: money(c) })),
  n: THINGS.length, sellers: SELLERS, low: money(prices[0]), mid: money(median(prices)), high: money(prices[prices.length - 1]),
  sorted: prices.map(money), over: THINGS.filter((t) => t[2] > median(pays)).length, overList: THINGS.filter((t) => t[2] > median(pays)).map((t) => t[0]),
};
if (things.n !== 12 || things.over !== 5 || median(prices) !== 200) fail('the list of things no longer gives the counts that the story tells');
if (THINGS.find((t) => t[0] === 'Storybook')[2] >= 300) fail('Wen should mark her storybook below her first price');

// ---------- the code that is worked out by hand ----------
// Start with 1. For each line: three times the code before, plus the price in cents, and keep the last three digits.
const FIRST_CODE = 1;
const coded = (rows) => {
  let prev = FIRST_CODE;
  return rows.map((r, i) => {
    const times = prev * 3, total = times + r.cents, code = paperCode(prev, r.cents);
    const line = { n: i + 1, ...r, price: money(r.cents), prev, times, total, code };
    prev = code;
    return line;
  });
};
const codesOf = (rows) => coded(rows).map((x) => x.code);
// The page's own code of five characters, for a mentor who keeps the record on the site.
const siteCodes = (rows) => { const out = []; rows.forEach((r) => Sale.add(out, { item: r.item, seller: r.seller, cents: r.cents, pay: r.pay, of: r.of || 0, i: -1 })); return out.map((x) => x.code); };

// ---------- Step 4, part 2: the practice record, which is the page's six made-up sales ----------
const PRACTICE = Sale.PRACTICE.map(([item, seller, cents, pay]) => ({ item, seller, cents, pay }));
const pLines = coded(PRACTICE);
const pSite = siteCodes(PRACTICE);
const bySeller = (rows) => { const t = {}; rows.forEach((r) => { t[r.seller] = (t[r.seller] || 0) + r.cents; }); return t; };
const practice = {
  lines: pLines.map((x, i) => ({ ...x, site: pSite[i] })), n: pLines.length, total: money(sum(PRACTICE.map((r) => r.cents))),
  codes: pLines.map((x) => x.code), last: pLines[pLines.length - 1].code, shown: 3,
};
if (practice.codes.slice(0, 3).join(' ') !== '203 9 327') fail('the first three codes should be 203, 9 and 327, as the mentor notes on the site say');

// ---------- Step 4, part 3: try to cheat ----------
// A cheat changes prices on a copy and works out every code again. differ lists the lines whose new code is not what the sellers wrote.
const cheat = (changes) => {
  const after = PRACTICE.map((r) => ({ ...r }));
  changes.forEach(([n, c]) => { after[n - 1].cents = c; });
  const codes = codesOf(after);
  const before = bySeller(PRACTICE), now = bySeller(after);
  const page = Sale.tamper((() => { const out = []; PRACTICE.forEach((r) => Sale.add(out, { ...r, i: -1 })); return out; })(), changes);
  return {
    changes: changes.map(([n, c]) => ({ n, item: PRACTICE[n - 1].item, seller: PRACTICE[n - 1].seller, from: money(PRACTICE[n - 1].cents), to: money(c), by: money(Math.abs(c - PRACTICE[n - 1].cents)), byCents: Math.abs(c - PRACTICE[n - 1].cents), up: c > PRACTICE[n - 1].cents ? 1 : 0 })),
    lines: coded(after).map((x, i) => ({ n: x.n, item: x.item, price: x.price, was: practice.codes[i], code: x.code, differ: x.code !== practice.codes[i] ? 1 : 0, changed: changes.some(([n]) => n === x.n) ? 1 : 0 })),
    differ: codes.map((c, i) => (c !== practice.codes[i] ? i + 1 : 0)).filter(Boolean),
    total: money(sum(after.map((r) => r.cents))), same: sum(after.map((r) => r.cents)) === sum(PRACTICE.map((r) => r.cents)) ? 1 : 0,
    sellers: Object.keys(before).sort().map((s) => ({ seller: s, before: money(before[s]), now: money(now[s]), change: now[s] - before[s] })),
    // what the page's own five-character codes do with the same changes
    pageDiffer: page.differ,
  };
};
const cheats = {
  // one price goes down: the keeper could pocket the difference
  one: cheat([[2, 100]]),
  // two changes that cancel: the total stays the same, and a dollar moves from one seller to another
  two: cheat([[2, 300], [4, 250]]),
  // what the page's button "Make two changes that cancel" does to the six made-up sales
  button: cheat([[1, 300], [6, 150]]),
  // two faults of a code this short. A price that changes by exactly $10.00 leaves every code as it was.
  ten: cheat([[3, 1300]]),
  // And a second change, three times the first and the other way, hides everything after it.
  hide: cheat([[2, 450], [3, 150]]),
};
if (cheats.one.differ.join(' ') !== '2 3 4 5 6' || cheats.one.same) fail('one changed price should change its own code and every code after it');
if (cheats.two.differ.join(' ') !== '2 3 4 5 6' || !cheats.two.same) fail('two changes that cancel should keep the total and still change the codes');
if (cheats.two.sellers.filter((s) => s.change !== 0).map((s) => s.seller + ':' + s.change).join(' ') !== 'S1:100 S2:-100') fail('the two changes should move one dollar from seller S2 to seller S1');
if (cheats.button.pageDiffer.join(' ') !== '1 2 3 4 5 6' || !cheats.button.same) fail('the page’s two changes that cancel should change every code');
if (cheats.ten.differ.length !== 0) fail('a change of exactly $10.00 should slip past the hand code');
if (cheats.hide.differ.join(' ') !== '2') fail('the pair of changes should leave only one code different');
if (cheats.ten.pageDiffer.length !== 4 || cheats.hide.pageDiffer.length !== 5) fail('the page’s longer code should catch both faults of the hand code');

// ---------- Step 4, part 4: the day of the sale ----------
const thing = (name) => { const t = THINGS.find((x) => x[0] === name); if (!t) fail('no such thing: ' + name); return { item: t[0], seller: t[1], cents: t[2] }; };
// The sales in the order they were written down. The card game was sold in a rush and written down late, after the count.
const SOLD = [['Comic', 'cash'], ['School shirt', 'paynow'], ['Soft toy', 'cash'], ['Remote car', 'cash'], ['Storybook', 'cash'], ['Picture book', 'cash'], ['Puzzle', 'paynow'], ['Card game', 'cash']];
const LATE = 'Card game', BACK = 'Remote car';
// The change that Adi's mother lends for the box, in cents. Two of the team count it with her before the first sale, and it goes
// back to her after the count. It is not money from the sale, so the count takes it away.
const FLOAT = 1000;
const dayRows = SOLD.map(([name, pay]) => ({ ...thing(name), pay }));
const backAt = SOLD.findIndex((x) => x[0] === BACK) + 1;
const withBack = [...dayRows, { ...thing(BACK), cents: -thing(BACK).cents, pay: 'cash', of: backAt }];
const tot = (rows) => ({ cash: sum(rows.filter((r) => r.pay === 'cash').map((r) => r.cents)), paynow: sum(rows.filter((r) => r.pay === 'paynow').map((r) => r.cents)), all: sum(rows.map((r) => r.cents)) });
const say = (t) => ({ cash: money(t.cash), paynow: money(t.paynow), all: money(t.all) });
const early = dayRows.filter((r) => r.item !== LATE);
if (dayRows[dayRows.length - 1].item !== LATE) fail('the late line should be the last sale in the record');
const tEarly = tot(early), tDay = tot(dayRows), tEnd = tot(withBack);
// The same lines in the page's own record, to check the sums above against the mission's.
const pageRecord = (() => { const out = []; dayRows.forEach((r) => Sale.add(out, { ...r, i: THINGS.findIndex((t) => t[0] === r.item) })); Sale.refund(out, backAt, 0); return out; })();
const pageTotals = Sale.totals(pageRecord);
if (pageTotals.cash !== tEnd.cash || pageTotals.paynow !== tEnd.paynow || pageTotals.all !== tEnd.all) fail('the totals of the day do not match the page’s own sums');
if (!Sale.check(pageRecord).ok) fail('the page’s record of the day does not check');
const keptRows = Sale.kept(pageRecord);
const endLines = coded(withBack);
const sellersEnd = SELLERS.map((s) => { const c = pageTotals.bySeller[s] || 0; return { seller: s, sold: money(c), half: money(c / 2), cents: c }; });
if (sellersEnd.some((s) => s.cents % 2)) fail('a seller’s total cannot be halved to a whole cent');
const day = {
  lines: endLines.slice(0, dayRows.length).map((x, i) => ({ ...x, site: pageRecord[i].code, late: x.item === LATE ? 1 : 0, payName: x.pay === 'paynow' ? 'PayNow' : 'Cash' })),
  n: dayRows.length, late: { item: LATE, n: dayRows.length, price: money(thing(LATE).cents), seller: thing(LATE).seller },
  // at the count, before the late line was written
  count: {
    lines: early.length, record: say(tEarly), cash: money(tDay.cash), paynow: money(tDay.paynow), extra: money(tDay.cash - tEarly.cash),
    left: THINGS.length - dayRows.length, expected: THINGS.length - early.length,
    // what the box holds at the count, with the change from the start still in it
    start: money(FLOAT), box: money(tDay.cash + FLOAT),
  },
  after: say(tDay), sold: dayRows.length, left: THINGS.length - dayRows.length,
  unsold: THINGS.filter((t) => !dayRows.some((r) => r.item === t[0])).map((t) => t[0]),
  paynow: dayRows.filter((r) => r.pay === 'paynow').map((r) => ({ item: r.item, price: money(r.cents) })),
  // the thing that came back, after the count
  back: { item: BACK, of: backAt, n: withBack.length, price: money(thing(BACK).cents), seller: thing(BACK).seller, code: endLines[endLines.length - 1].code, site: pageRecord[pageRecord.length - 1].code,
    prev: endLines[endLines.length - 1].prev, times: endLines[endLines.length - 1].times, total: endLines[endLines.length - 1].total },
  end: { ...say(tEnd), kept: keptRows.length, sellers: sellersEnd, shared: money(tEnd.all / 2), sellersGet: money(tEnd.all / 2) },
  lastBefore: endLines[dayRows.length - 1].code,
};
if (day.count.extra !== '$1.00' || day.count.expected !== day.count.left + 1) fail('the count should find one dollar too much and one thing fewer than the record says');
if (Sale.fromSales(tDay.cash + FLOAT, FLOAT, 0, 0) !== tDay.cash || day.count.box !== '$20.50' || day.count.start !== '$10.00') fail('the box should hold $20.50 at the count: $10.00 of change from the start, and $10.50 from sales');
if (sum(sellersEnd.map((s) => s.cents)) !== tEnd.all) fail('the sellers’ totals do not add up to the total of the record');

// ---------- Step 6: what buyers said, and what they did ----------
const paid = sorted(keptRows.map((x) => x.cents));
const boughtAsked = ASKED.filter((b) => b.bought);
boughtAsked.forEach((b) => { if (!dayRows.some((r) => r.item === b.bought)) fail('a buyer bought something that was not sold: ' + b.bought); });
const after = {
  came: ASKED.filter((b) => b.came).length, noCard: ASKED.filter((b) => !b.came).length, bought: boughtAsked.length,
  yesBought: boughtAsked.filter((b) => b.what !== NOTHING).length, noBought: boughtAsked.filter((b) => b.what === NOTHING).length,
  others: dayRows.length - boughtAsked.length, midPaid: money(median(paid)), paid: paid.map(money), kept: paid.length,
  // the middle of all the sales of the Friday, before the car came back. The Solutions book gives it, so that a mentor sees why the group must be named.
  midSold: money(median(dayRows.map((r) => r.cents))),
  list: ASKED.map((b, i) => ({ n: i + 1, came: b.came, bought: b.bought })),
};
if (after.came !== 6 || after.noCard !== 4 || after.bought !== 4 || after.yesBought !== 3 || after.noBought !== 1) fail('what the ten buyers did no longer matches the story');
if (boughtAsked.some((b) => !b.came)) fail('a buyer who is known to have bought must have shown their card');
// The two middle prices are about two groups: the buyers who named a price, and the things that were sold and kept. Both groups
// have seven members in the story, and they are not the same seven, so the books name each group beside its number.
if (pays.length !== yes.length || after.kept !== 7 || buyers.yes !== 7) fail('the story has seven buyers who named a price, and seven things that were sold and kept');
if (!(median(paid) < median(pays))) fail('the middle price paid should be lower than the middle price that buyers named');

// ---------- the middle of a list, for practice ----------
const mids = [[150, 100, 300, 200, 250], [100, 150, 200, 300], [200, 50, 400, 100, 300, 150]].map((a) => ({ list: a.map(money), sorted: sorted(a).map(money), mid: money(median(a)), even: a.length % 2 === 0 ? 1 : 0 }));

// ---------- the two codes, for the mentor's books ----------
// How many values each code can take.
const codes = { site: Sale.ALPHABET.length ** 5, letters: Sale.ALPHABET.length, hand: 1000 };
// A thing that comes back when the code before is small: the sum falls below zero, and 1,000 is added.
const lowPrev = practice.codes[1];
const backLow = { prev: lowPrev, cents: 250, price: money(250), times: lowPrev * 3, sum: lowPrev * 3 - 250, code: paperCode(lowPrev, -250) };
if (!(backLow.sum < 0) || backLow.code !== backLow.sum + 1000) fail('the example of a thing that comes back should fall below zero once');
// The hand code is made from the price alone, so a line whose seller is changed keeps every code on paper. The page's code changes.
const swapSeller = (() => {
  const make = (rows) => { const out = []; rows.forEach((r) => Sale.add(out, { ...r, i: -1 })); return out; };
  const before = make(PRACTICE), to = PRACTICE[0].seller;
  const after = make(PRACTICE.map((r, i) => (i === 1 ? { ...r, seller: to } : r)));
  return { n: 2, item: PRACTICE[1].item, from: PRACTICE[1].seller, to, price: money(PRACTICE[1].cents), pageDiffer: after.filter((x, i) => x.code !== before[i].code).map((x) => x.n) };
})();
if (swapSeller.from === swapSeller.to || swapSeller.pageDiffer.join(' ') !== '2 3 4 5 6') fail('the page’s code should change when the seller of a line changes');

// ---------- Step 5: the three twists in numbers, for the mentor's books ----------
const unsoldRows = THINGS.filter((t) => !dayRows.some((r) => r.item === t[0]));
if (unsoldRows.some((t) => t[2] % 2)) fail('the price of an unsold thing cannot be halved to a whole cent');
const twoShort = dayRows.map((r, i) => ({ ...r, n: i + 1 })).find((r) => r.pay === 'cash' && r.cents === 200);
if (!twoShort) fail('the story needs one cash sale of $2.00, for the twist Two dollars short');
if (tDay.all % 2) fail('the total before the thing came back cannot be halved to a whole cent');
const twists = {
  // It comes back: the total and the shared half, before and after
  back: { before: money(tDay.all), after: money(tEnd.all), halfBefore: money(tDay.all / 2), halfAfter: money(tEnd.all / 2) },
  // The last half hour: what the unsold things would bring at half price
  half: { list: unsoldRows.map(([what, seller, c]) => ({ what, seller, price: money(c), half: money(c / 2) })), n: unsoldRows.length, full: money(sum(unsoldRows.map((t) => t[2]))), cut: money(sum(unsoldRows.map((t) => t[2])) / 2) },
  // Two dollars short: one cash sale of $2.00 that was really paid by PayNow leaves the cash short and the PayNow over
  short: { by: money(200), n: twoShort.n, item: twoShort.item, price: money(twoShort.cents), recordCash: money(tDay.cash), recordPaynow: money(tDay.paynow), cash: money(tDay.cash - 200), paynow: money(tDay.paynow + 200) },
};
// A pair of changes two lines apart that leaves the total, and the last code, as they were. Every code between them still changes.
const far = cheat([[1, PRACTICE[0].cents + 125], [3, PRACTICE[2].cents - 125]]);
if (!far.same || far.differ.join(' ') !== '1 2') fail('the pair of changes two lines apart should keep the total and change only the first two codes');
cheats.far = far;

// ---------- Step 4, part 4: the made-up payment that a team can follow on paper ----------
// The page takes it from the first PayNow sale of the practice record. The Solutions book says its price.
const paperPay = Sale.PRACTICE.find((x) => x[3] === 'paynow');
const paper = { item: paperPay[0], price: money(paperPay[2]), n: Sale.PRACTICE.indexOf(paperPay) + 1 };
if (paper.item !== 'Board game' || paper.price !== '$4.00' || paper.n !== 2) fail('the made-up payment should be line 2 of the practice record: the board game at $4.00');

module.exports = { buyers, first, things, practice, cheats, day, after, mids, firstCode: FIRST_CODE, codes, backLow, swapSeller, twists, paper };
