// Drives the Stage 5 page in a real browser: ten buyers, prices, the record and its codes, the cheat, the count and the evidence.
const H = require('./harness.js');
const Sale = require('../second-hand-sale/logic.js');
const assert = H.assert;
const KEY = 'huat-second-hand-sale-1';
(async () => {
  const t = await H.launch('second-hand-sale');
  const { p, go, part } = t;
  const main = () => p.locator('main').innerText();
  assert.equal(await p.locator('h1').textContent(), 'The second-hand sale');
  assert.equal(await p.locator('.path a').count(), 6);
  // Step 1: ten buyers, asked before anything is collected
  await p.click('.steps a[href="#meet"]');
  assert.equal(await p.locator('.lrow').count(), 10);
  assert.equal(await p.locator('main p.out').textContent(), 'Nobody asked yet.');
  // Not wanting to answer is kept apart from an answer of "Nothing", and a card with a row number lets the team know a buyer again without a name.
  const who = await p.locator('section.card', { hasText: 'Who to ask' }).locator('li').allTextContents();
  assert.deepEqual(who.slice(2), ['A person may not want to answer. Thank them, and ask someone else.', 'A person who answers may say that they would buy nothing. Choose “Nothing”. That answer is useful too.']);
  assert.ok((await main()).includes('Then offer each one a card with their row number on it, and no name.'));
  const buyers = [['classmate', 'book', '2'], ['classmate', 'toy', '3'], ['older', 'book', '1.50'], ['parent', 'uniform', '5'], ['teacher', 'nothing', ''], ['parent', 'book', '2.50'], ['classmate', 'toy', '4'], ['adult', 'nothing', ''], ['older', 'toy', '3'], ['parent', 'uniform', '6']];
  for (let i = 0; i < 10; i++) {
    await p.selectOption(`#f-meet-buyers-${i}-who`, buyers[i][0]);
    await p.selectOption(`#f-meet-buyers-${i}-what`, buyers[i][1]);
    if (buyers[i][2]) await p.fill(`#f-meet-buyers-${i}-pay`, buyers[i][2]);
  }
  assert.equal(await p.locator('main p.out').textContent(), '10 of 10 asked. 8 would buy something: 3 a book, 3 a toy or a game, 2 a uniform. The middle price they named is $3.00.');
  await p.locator('label.check', { hasText: 'An adult has agreed to hold the money' }).click();
  // Step 2: one price and one prediction, with the time kept
  await p.click('.steps a[href="#think-first"]');
  await p.fill('#f-first-price', '2');
  await p.fill('#f-first-how', 'Most buyers named about $2 for a book.');
  await p.fill('#f-first-guess', '5');
  assert.match(await p.locator('main > p.hint').textContent(), /^First written on .+ Your evidence keeps both times\.$/);
  // Step 3
  await p.click('.steps a[href="#three-ways"]');
  await p.fill('#f-ways-a', 'The keeper could change a line.');
  await p.locator('label.check', { hasText: 'One record that checks itself' }).click();
  await p.locator('label.check', { hasText: 'Each seller keeps a part' }).click();
  await p.fill('#f-ways-agreed', 'Half to each seller, half to the class library. S1, S2 and S3 agreed.');
  // Step 4, part 1: prices
  await p.click('.steps a[href="#build-and-break"]');
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '1Prices');
  assert.equal(await p.locator('.lrow').count(), 3);
  assert.equal(await p.locator('main p.out').first().textContent(), 'No prices yet.');
  const items = [['Storybook', 'S1', '2'], ['Board game', 'S2', '4'], ['School shirt', 'S3', '3'], ['Puzzle', 'S1', '1.50']];
  await p.getByRole('button', { name: 'Add another thing' }).click();
  assert.equal(await p.locator('.lrow').count(), 4);
  for (let i = 0; i < 4; i++) { await p.fill(`#f-items-${i}-what`, items[i][0]); await p.fill(`#f-items-${i}-seller`, items[i][1]); await p.fill(`#f-items-${i}-price`, items[i][2]); }
  assert.equal(await p.locator('main p.out').first().textContent(), '4 things with a price. Lowest $1.50, middle $2.50, highest $4.00. The middle price that your buyers named was $3.00. 1 of your things costs more than that.');
  await p.fill('#f-items-3-price', 'cheap');   // not a price, so the thing is left out
  assert.match(await p.locator('main p.out').first().textContent(), /^3 things with a price\./);
  await p.fill('#f-items-3-price', '1.50');
  await p.fill('#f-price-fair', 'Same price for the same thing. Faults are written on the tag.');
  await p.fill('#f-log-0-ask', 'Write a poster for a second-hand sale.');
  await p.fill('#f-log-0-kept', 'The layout.');
  await p.fill('#f-log-0-threw', 'A line that said everything was new.');
  // part 2: the practice record
  await p.getByRole('button', { name: 'Next: Record' }).click();
  const tool = p.locator('.card.tool');
  assert.equal(await p.locator('#f-practice-item option').count(), 5);
  assert.match(await tool.textContent(), /No sales in this record yet\./);
  assert.ok(!(await p.locator('#f-practice-what').isVisible()), 'the typed fields stay hidden while a listed thing is chosen');
  const want = [];
  Sale.add(want, { item: 'Storybook', seller: 'S1', cents: 200, pay: 'cash' });
  Sale.add(want, { item: 'Board game', seller: 'S2', cents: 400, pay: 'paynow' });
  Sale.add(want, { item: 'Comic', seller: 'S2', cents: 100, pay: 'cash' });
  Sale.refund(want, 2);
  Sale.add(want, { item: 'School shirt', seller: 'S3', cents: 300, pay: 'cash' });
  await p.getByRole('button', { name: 'Record the sale' }).click();
  assert.equal(await p.locator('.receipt .code').textContent(), want[0].code);
  assert.match(await p.locator('.receipt').textContent(), /^Receipt 1Storybook, from seller S1\. \$2\.00, paid by cash\./);
  assert.ok((await p.locator('.receipt').textContent()).includes('Read the receipt number, the seller, the price and the code aloud.'));
  assert.equal(await p.locator('#f-practice-item option').count(), 4);   // a sold thing is no longer offered
  await p.locator('label.check', { hasText: 'PayNow to our adult' }).click();
  await p.getByRole('button', { name: 'Record the sale' }).click();
  assert.match(await p.locator('.receipt').textContent(), /^Receipt 2Board game, from seller S2\. \$4\.00, paid by PayNow\./);
  await p.selectOption('#f-practice-item', 'type');
  assert.ok(await p.locator('#f-practice-what').isVisible());
  await p.locator('label.check', { hasText: 'Cash' }).click();
  await p.getByRole('button', { name: 'Record the sale' }).click();
  assert.equal(await tool.locator('p.flag').first().textContent(), 'Type what it is, the seller number and a price such as 2 or 2.50.');
  await p.fill('#f-practice-what', 'Comic'); await p.fill('#f-practice-seller', 'S2'); await p.fill('#f-practice-price', '1');
  await p.getByRole('button', { name: 'Record the sale' }).click();
  assert.equal(await p.locator('.receipt .code').textContent(), want[2].code);
  // a thing comes back: a new line, and nothing is rubbed out
  await p.locator('summary', { hasText: 'A buyer brings something back' }).click();
  await p.getByRole('button', { name: 'Record that it came back' }).click();
  assert.equal(await tool.locator('p.flag').first().textContent(), 'Choose the line of the thing that came back.');
  await p.selectOption('#f-practice-back', '2');
  await p.getByRole('button', { name: 'Record that it came back' }).click();
  assert.match(await p.locator('.receipt').textContent(), /^Receipt 4Came back: Board game\. \$4\.00 returned to the buyer\./);
  assert.equal(await p.locator('#f-practice-back option').count(), 3);   // choose, line 1 and line 3: line 2 cannot come back twice
  assert.ok((await p.locator('#f-practice-item option').allTextContents()).some((x) => x.startsWith('Board game')), 'a thing that came back can be sold again');
  await p.selectOption('#f-practice-item', '2');
  await p.getByRole('button', { name: 'Record the sale' }).click();
  let rows = await tool.locator('table').first().locator('tr').allTextContents();
  assert.equal(rows.length, 6);
  assert.equal(rows[4], `4Came back: Board game (line 2)S2-$4.00PayNow${want[3].code}`);
  assert.equal(rows[5], `5School shirtS3$3.00Cash${want[4].code}`);
  assert.deepEqual(await tool.locator('td.code').allTextContents(), want.map((x) => x.code));
  let said = await tool.innerText();
  assert.ok(said.includes('All 5 lines match their codes.'), said);
  assert.ok(said.includes('Cash $6.00. PayNow $0.00. Total $6.00. 3 things sold, and 1 came back.'), said);
  assert.deepEqual(await tool.locator('table').nth(1).locator('tr').allTextContents(), ['SellerTheir things sold for', 'S1$2.00', 'S2$1.00', 'S3$3.00']);
  // part 3: cheat
  await p.getByRole('button', { name: 'Next: Cheat' }).click();
  await p.getByRole('button', { name: 'Change it and work out the codes again' }).click();
  assert.match(await tool.locator('p.flag').textContent(), /^Choose a line/);
  await p.selectOption('#f-cheat-n', '1'); await p.fill('#f-cheat-to', '2');
  await p.getByRole('button', { name: 'Change it and work out the codes again' }).click();
  assert.match(await tool.locator('p.flag').textContent(), /already has/);
  await p.fill('#f-cheat-to', '1');
  await p.getByRole('button', { name: 'Change it and work out the codes again' }).click();
  said = await tool.innerText();
  assert.ok(said.includes('The total went from $6.00 to $5.00.'), said);
  assert.ok(said.includes('Codes that no longer match what the sellers wrote: lines 1, 2, 3, 4, 5.'), said);
  assert.equal(await tool.locator('tr.differ').count(), 5);
  await p.getByRole('button', { name: 'Make two changes that cancel' }).click();
  said = await tool.innerText();
  assert.ok(said.includes('The total is still $6.00. A keeper who checks only the total sees nothing.'), said);
  assert.ok(said.includes('Line 1 went up by $1.00, and line 5 went down by $1.00.'), said);
  assert.ok(said.includes('lines 1, 2, 3, 4, 5.'), said);
  const cheated = Sale.tamper(want, [[1, 300], [5, 200]]);
  assert.deepEqual((await tool.locator('td.code').allTextContents()).filter((_, i) => i % 2 === 1), cheated.after.map((x) => x.code));
  await p.fill('#f-cheat-limit', 'Count the things left on the table.');
  await part(p, 'Record');
  assert.ok((await tool.innerText()).includes('All 5 lines match their codes.'), 'the practice record itself was not changed');
  // part 4: the day
  await part(p, 'Sale day');
  assert.equal(await p.locator('#f-sale-item option').count(), 5);
  await p.getByRole('button', { name: 'Record the sale' }).click();            // Storybook, cash
  await p.locator('label.check', { hasText: 'PayNow to our adult' }).click();
  await p.getByRole('button', { name: 'Record the sale' }).click();            // Board game, PayNow
  await p.locator('label.check', { hasText: 'Cash' }).click();
  await p.selectOption('#f-sale-item', '3');
  await p.getByRole('button', { name: 'Record the sale' }).click();            // Puzzle, cash
  assert.equal(await p.getByRole('button', { name: 'Add six made-up sales' }).count(), 0);   // only the practice record has made-up sales
  assert.equal(await p.locator('main').getByRole('button', { name: /^Clear/ }).count(), 0);   // the real record cannot be cleared here
  assert.ok((await main()).includes('Fill in the counts after the sale.'));
  await p.fill('#f-day-cash', '3.50'); await p.fill('#f-day-paynow', '4'); await p.fill('#f-day-left', '1');
  said = await main();
  for (const s of ['Cash: the record says $3.50, and the count is $3.50. They match.', 'PayNow: the record says $4.00, and the count is $4.00. They match.', 'Things left: the list and the record say 1, and the count is 1. They match.']) assert.ok(said.includes(s), s);
  await p.fill('#f-day-cash', '1.50'); await p.fill('#f-day-left', '2');
  said = await main();
  for (const s of ['Cash: the record says $3.50, and the count is $1.50. $2.00 is missing.', 'Things left: the list and the record say 1, and the count is 2. They do not match.']) assert.ok(said.includes(s), s);
  await p.fill('#f-day-cash', '4');
  assert.ok((await main()).includes('There is $0.50 too much.'));
  await p.fill('#f-day-cash', '3.50'); await p.fill('#f-day-left', '1');
  // Change that was in the box at the start is not money from the sale. Money put in or taken out during the sale is counted too.
  const count = p.locator('section.card', { hasText: 'Count up' });
  assert.ok(!(await p.locator('#f-day-added').isVisible()), 'the two lines for money put in or taken out stay folded away until they are needed');
  await p.fill('#f-day-cash', '13.50'); await p.fill('#f-day-start', '10');
  said = await count.innerText();
  for (const s of ['Cash from sales: $13.50 in the box, less $10.00 from the start, is $3.50.', 'Cash: the record says $3.50, and the count is $3.50. They match.']) assert.ok(said.includes(s), s + ' in ' + said);
  await count.locator('summary').click();
  await p.fill('#f-day-added', '5');
  said = await count.innerText();
  for (const s of ['Cash from sales: $13.50 in the box, less $10.00 from the start, less $5.00 put in, is -$1.50.', 'Cash: the record says $3.50, and the count is -$1.50. $5.00 is missing.']) assert.ok(said.includes(s), s + ' in ' + said);
  await p.fill('#f-day-out', '5');
  assert.ok((await count.innerText()).includes('Cash from sales: $13.50 in the box, less $10.00 from the start, less $5.00 put in, plus $5.00 taken out, is $3.50.'));
  await p.fill('#f-day-start', 'ten');
  said = await count.innerText();
  assert.ok(said.includes('Type each amount as a number, such as 10 or 10.50.') && !said.includes('Cash: the record says'), said);
  await p.fill('#f-day-start', '10'); await p.fill('#f-day-added', ''); await p.fill('#f-day-out', '');
  // One payment is followed in one of two ways. The made-up one needs no phone and no payer, and it is the practice record’s PayNow sale.
  const qr = p.locator('section.card', { hasText: 'Follow one QR payment' });
  assert.equal(await qr.locator('fieldset label.check').count(), 2);
  assert.ok((await qr.textContent()).includes('The made-up payment: a buyer pays $4.00 for a board game by PayNow.'));
  assert.ok(!/while you watch|payer’s phone|receiver’s phone/.test(await qr.textContent()), 'no learner is asked to watch a phone');
  await qr.locator('label.check', { hasText: 'A made-up payment, on paper.' }).click();
  await p.fill('#f-qr-payer', 'Their account has $4.00 less.');
  await p.fill('#f-qr-keeps', 'The payer’s bank, the receiver’s bank and our sale record.');
  await p.getByRole('link', { name: 'Next: The twist' }).click();
  assert.equal(await p.locator('main h2').textContent(), 'The twist');
  await p.fill('#f-twist-what', 'A buyer brought a toy back.');
  // Step 6
  await p.click('.steps a[href="#explain"]');
  // Each middle price is named with its group: people who answered, and things that were sold.
  assert.equal(await p.locator('main p.out').textContent(), 'Before the sale, 8 of 10 buyers said they would buy something. They each named the most they would pay, and the middle of those prices was $3.00. In Step 2 you predicted that 5 of them would really buy. On the day, 3 things were sold and kept, and the middle of their prices was $2.00. The first price is about the people who answered. The second is about the things that were sold. These are different groups, so the two prices cannot show whether anyone paid less than they said.');
  await p.fill('#f-after-came', '6'); await p.fill('#f-after-bought', '3'); await p.fill('#f-after-unsure', '2');
  await p.fill('#f-after-why', 'Some said yes to be kind.');
  await p.fill('#f-after-helped', 'Three families got things they needed.');
  for (const s of ['Every seller checked every receipt, seller, price and code', 'Things that did not sell went back', 'The money went where we agreed']) await p.locator('label.check', { hasText: s }).click();
  await p.fill('#f-say-to', 'The other class.');
  await p.fill('#f-say-next', 'A swap shelf for storybooks, for the Stage 1 classes.');
  const rec = await H.record(t);
  const real = [];
  Sale.add(real, { item: 'Storybook', seller: 'S1', cents: 200, pay: 'cash' });
  Sale.add(real, { item: 'Board game', seller: 'S2', cents: 400, pay: 'paynow' });
  Sale.add(real, { item: 'Puzzle', seller: 'S1', cents: 150, pay: 'cash' });
  for (const s of ['THE SECOND-HAND SALE. OUR EVIDENCE', 'Buyers asked: 10 of 10. Would buy something: 8. A book 3, a toy or a game 3, a uniform 2. Middle price named: $3.00.', '  1. My age | Book | 2', '  5. Teacher | Nothing | (no price)',
    'Ask first: 1 of 3 checks ticked', 'My price for the storybook: 2', 'My prediction: buyers who will really buy: 5', 'We chose: One record that checks itself', 'Where the money goes: Each seller keeps a part, and a part goes to something we agreed on',
    'Things for sale with a price: 4.', '  Puzzle | S1 | $1.50', 'AI use log: 1 entry.', 'Practice record: 5 lines. Every line matches its code. Cash $6.00, PayNow $0.00, total $6.00. 3 things sold.', `  4. Came back: Board game (line 2) | S2 | -$4.00 | PayNow | ${want[3].code}`,
    'Tried to cheat: one changed price yes, two changes that cancel yes.', 'The sale record: 3 lines. Every line matches its code. Cash $3.50, PayNow $4.00, total $7.50. 3 things sold.', `  3. Puzzle | S1 | $1.50 | cash | ${real[2].code}`,
    'Counted: cash in the box 13.50, change at the start 10, so cash from sales $3.50. PayNow 4, things left 1.', 'The QR payment we followed: A made-up payment, on paper.', 'What changed for the payer: Their account has $4.00 less.', 'Which records changed, and who keeps them: The payer’s bank, the receiver’s bank and our sale record.', 'Of the ten buyers, came: 6', 'Do not know about: 2', 'Report to sellers: 3 of 3 checks ticked.', 'What we want to make better next: A swap shelf for storybooks, for the Stage 1 classes.']) assert.ok(rec.includes(s), 'record has: ' + s);
  const done = await p.locator('main li.done').allTextContents();
  for (const s of ['Done: Ten buyers’ answers, asked first', 'Done: The practice record, and two ways to cheat it', 'Done: The sale record, with every line matching its code', 'Done: The count after the sale', 'Done: The report to every seller']) assert.ok(done.includes(s), s + ' in ' + done.join(' | '));
  assert.equal(await p.locator('main li.todo').count(), 0, (await p.locator('main li.todo').allTextContents()).join(' | '));
  // work survives a reload, and a record that was changed behind the page's back is caught
  await p.waitForTimeout(500);
  const store = await p.evaluate((k) => localStorage.getItem(k), KEY);
  assert.ok(!/@|\b[89]\d{7}\b/.test(store), 'nothing saved looks like an address or a phone number');
  await p.reload();
  await p.click('.steps a[href="#build-and-break"]');
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '4Sale day');
  assert.ok((await tool.first().innerText()).includes('All 3 lines match their codes.'));
  const p2 = await p.context().newPage();
  await p2.addInitScript(([k, s]) => { const o = JSON.parse(s); o.sale[1].cents = 100; localStorage.setItem(k, JSON.stringify(o)); }, [KEY, store]);
  await p2.goto(t.url + '#build-and-break');
  const changed = await p2.locator('.card.tool').first().innerText();
  assert.ok(changed.includes('Line 2 does not match its code. The record was changed after it was written.'), changed);
  await p2.goto(t.url + '#evidence');
  assert.ok((await p2.inputValue('#record')).includes('The sale record: 3 lines. Line 2 does not match its code.'));
  assert.ok((await p2.locator('main li.todo').allTextContents()).includes('Not yet: The sale record, with every line matching its code'));
  await p2.close();
  // Work saved before the count asked about change, and before the report asked about every line. The old tick is taken off once, and the cash reads as it did.
  const p3 = await p.context().newPage();
  await p3.addInitScript(([k, s]) => { if (sessionStorage.getItem('old-save')) return; sessionStorage.setItem('old-save', '1'); const o = JSON.parse(s); delete o.after.every; delete o.after.unsure; delete o.day.start; delete o.day.added; delete o.day.out; o.day.cash = '3.50'; localStorage.setItem(k, JSON.stringify(o)); }, [KEY, store]);
  await p3.goto(t.url + '#explain');
  assert.equal(await p3.locator('label.check', { hasText: 'Every seller checked every receipt' }).locator('input').isChecked(), false, 'a tick given for the last code alone does not stand for every line');
  assert.equal(await p3.locator('label.check', { hasText: 'Things that did not sell went back' }).locator('input').isChecked(), true);
  await p3.goto(t.url + '#evidence');
  assert.ok((await p3.inputValue('#record')).includes('Counted: cash in the box 3.50, change at the start none written, so cash from sales $3.50. PayNow 4, things left 1.'));
  assert.ok((await p3.locator('main li.todo').allTextContents()).includes('Not yet: The report to every seller'));
  await p3.goto(t.url + '#explain');
  await p3.locator('label.check', { hasText: 'Every seller checked every receipt' }).click();
  await p3.waitForTimeout(500);
  await p3.reload();
  assert.equal(await p3.locator('label.check', { hasText: 'Every seller checked every receipt' }).locator('input').isChecked(), true, 'a new tick stays after a reload');
  await p3.close();
  // a phone with the same work: every view fits, and so does the widest table
  await t.m.context().addInitScript(([k, s]) => { if (!localStorage.getItem(k)) localStorage.setItem(k, s); }, [KEY, store]);
  await H.everyView(t, { 'build-and-break': ['Prices', 'Record', 'Cheat', 'Sale day'] });
  await go(t.m, 'build-and-break'); await part(t.m, 'Cheat');
  await t.m.getByRole('button', { name: 'Make two changes that cancel' }).click();
  assert.ok(await t.m.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth <= 1), 'the cheat table fits a phone');
  assert.ok(await t.m.evaluate(() => { const w = document.querySelector('.card.tool .tablewrap'); return w.scrollWidth <= w.clientWidth + 1; }), 'the codes show on a phone without scrolling sideways');
  assert.equal(await t.m.locator('tr.differ').count(), 5);
  await H.saveFile(t, 'the-second-hand-sale-evidence.txt');
  await H.clear(t, 'The second-hand sale');
  await go(p, 'build-and-break');
  assert.equal(await p.locator('.lrow').count(), 3);
  await H.done(t);
})().catch(H.fail);
