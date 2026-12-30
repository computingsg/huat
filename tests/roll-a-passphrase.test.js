// Drives the Stage 4 page in a real browser: the two lists, the blind test, the chart, the counts, the attacker and the record.
const H = require('./harness.js');
const Pass = require('../roll-a-passphrase/logic.js');
const assert = H.assert;
const tap = async (p, box, digits) => { for (const d of digits) await box.locator('.key', { hasText: String(d) }).click(); };
(async () => {
  const t = await H.launch('roll-a-passphrase');
  const { p, go, part } = t;
  assert.equal(await p.locator('h1').textContent(), 'Roll a passphrase');
  assert.equal(await p.locator('.path a').count(), 6);
  // Step 2: twenty numbers from the head, counting up, which no die would do
  await p.click('.steps a[href="#think-first"]');
  const head = [1, 2, 3, 4, 5, 6, 1, 2, 3, 4, 5, 6, 1, 2, 3, 4, 5, 6, 1, 2];
  await tap(p, p.locator('.seqbox').first(), head);
  assert.match(await p.locator('.seqbox .hint').first().textContent(), /20 of 20/);
  await tap(p, p.locator('.seqbox').first(), [3]);
  assert.match(await p.locator('.seqbox .hint').first().textContent(), /20 of 20/);   // the list stops at twenty
  await p.locator('label.check', { hasText: 'I am not sure' }).click();
  assert.match(await p.locator('main p.hint').last().textContent(), /First done on/);
  // Step 4, part 1
  await p.click('.steps a[href="#build-and-break"]');
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '1Spot');
  assert.match(await p.locator('.card.tool .hint').first().textContent(), /You need twenty numbers/);
  const die = [3, 3, 5, 1, 6, 2, 2, 4, 6, 6, 1, 3, 5, 5, 2, 4, 1, 6, 3, 2];
  await tap(p, p.locator('.seqbox').first(), die);
  let cards = await p.locator('.two .card').allTextContents();
  assert.equal(cards.length, 2);
  assert.match(cards[0], /^My numbersThe same number twice in a row: 0 timesHow often 1, 2, 3, 4, 5 and 6 came up: 4, 4, 3, 3, 3, 3The guesser got 19 of 19 right$/);
  assert.match(cards[1], /^The real dieThe same number twice in a row: 4 timesHow often 1, 2, 3, 4, 5 and 6 came up: 3, 4, 4, 2, 3, 4The guesser got \d+ of 19 right$/);
  assert.match(await p.locator('main').textContent(), /The guesser gets 4 or 5 right by luck\./);
  // the blind test: the page does not say which list is which until a classmate picks
  // the classmate's reason is asked for above the two lists, so that it is typed before the page tells the answer
  const order = await p.locator('.card.tool').first().evaluate((c) => [...c.children].map((e) => e.querySelector('#f-spot-why') ? 'why' : e.querySelector('#f-spot-gave') ? 'gave' : e.querySelector('button') ? 'test' : '').filter(Boolean));
  assert.deepEqual(order, ['why', 'test', 'gave'], 'the reason comes before the test, and what gave it away after');
  assert.match(await p.locator('.card.tool').first().textContent(), /It picks the order by chance, and it does not say which is which\.Your classmate says which list came from the die, and why\. Type their reason before they tap\./);
  await p.fill('#f-spot-why', 'List B has doubles.');
  await p.getByRole('button', { name: 'Show the two lists' }).click();
  const a1 = (await p.locator('.card.tool ol.seq').nth(0).locator('li').allTextContents()).join('');
  const b1 = (await p.locator('.card.tool ol.seq').nth(1).locator('li').allTextContents()).join('');
  assert.deepEqual([a1, b1].sort(), [head.join(''), die.join('')].sort());
  await p.getByRole('button', { name: a1 === die.join('') ? 'List A is the real die' : 'List B is the real die' }).click();
  assert.match(await p.locator('.card.tool p.fine').textContent(), /came from the real die\. Your classmate was right\./);
  assert.match(await p.locator('.card.tool').first().textContent(), /1 of 1 classmate picked the real die/);
  await p.getByRole('button', { name: 'Test another classmate' }).click();
  const a2 = (await p.locator('.card.tool ol.seq').nth(0).locator('li').allTextContents()).join('');
  await p.getByRole('button', { name: a2 === die.join('') ? 'List B is the real die' : 'List A is the real die' }).click();
  assert.match(await p.locator('.card.tool p.flag').textContent(), /Your classmate was wrong\./);
  assert.match(await p.locator('.card.tool').first().textContent(), /1 of 2 classmates picked the real die\. By luck alone, about half would\./);
  await tap(p, p.locator('.seqbox').nth(1), [2, 2, 5, 1, 1, 4, 6, 3, 3, 2, 5, 6, 6, 1, 4, 2, 3, 5, 5, 4]);
  cards = await p.locator('.two .card').allTextContents();
  assert.equal(cards.length, 3);
  assert.match(cards[2], /^My second tryThe same number twice in a row: 5 times/);
  await p.fill('#f-spot-changed', 'I let numbers repeat.');
  // part 2: the chart and a practice passphrase, which is never saved
  await p.getByRole('button', { name: 'Next: Roll' }).click();
  assert.equal(await p.locator('table.chart').first().locator('td').count(), 36);
  assert.equal(await p.locator('table.chart').first().locator('td').first().textContent(), Pass.word(1, 1, 1));
  const keys = p.locator('.card.tool .keys');
  await keys.locator('.key', { hasText: '4' }).click();
  assert.equal(await p.locator('.card .keys .key[aria-pressed="true"]').textContent(), '4');   // the chart turns to block 4
  assert.match(await p.locator('.rolled li.wait').textContent(), /two more rolls/);
  await keys.locator('.key', { hasText: '2' }).click();
  assert.equal(await p.locator('table.chart').first().locator('tr.rowhit th').textContent(), '2');
  await keys.locator('.key', { hasText: '6' }).click();
  assert.equal(await p.locator('table.chart').first().locator('td.hit').textContent(), Pass.word(4, 2, 6));
  assert.equal(await p.locator('.card.tool p.big').textContent(), 'Practice passphrase: ' + Pass.word(4, 2, 6));
  await tap(p, keys, [1, 1, 1]);
  assert.equal(await p.locator('.card.tool p.big').textContent(), `Practice passphrase: ${Pass.word(4, 2, 6)} ${Pass.word(1, 1, 1)}`);
  assert.match(await p.locator('.card.tool').textContent(), /With 2 words, the chart can make 46,656 different passphrases\./);
  await p.getByRole('button', { name: 'No die? Roll a word for me' }).click();
  assert.equal(await p.locator('.rolled li').count(), 3);
  await p.getByRole('button', { name: 'Undo the last roll' }).click();
  assert.match(await p.locator('.rolled li.wait').textContent(), /one more roll/);
  await p.getByRole('button', { name: 'Start again' }).click();
  assert.equal(await p.locator('.rolled').count(), 0);
  await p.locator('summary', { hasText: 'The whole chart' }).click();
  assert.equal(await p.locator('details table.chart td').count(), 216);
  assert.equal((await p.locator('.out').first().textContent()), Pass.programRolls(7, 12).join(' '));
  await p.fill('#f-roll-seed', '8');
  assert.equal((await p.locator('.out').first().textContent()), Pass.programRolls(8, 12).join(' '));
  await p.locator('label.check', { hasText: 'Real dice' }).click();
  // part 3: the counts
  await p.getByRole('button', { name: 'Next: Count' }).click();
  await p.fill('#f-count-two', '46656');
  let rows = await p.locator('.card.tool table tr').allTextContents();
  assert.equal(rows[1], '1216about 4 minutes');
  assert.equal(rows[2], '2about 46.7 thousand46,656about 13 hours');
  assert.equal(rows[4], '4about 2.18 billion2,176,782,336about 69 years');
  await p.selectOption('#f-count-speed', 'fast');
  rows = await p.locator('.card.tool table tr').allTextContents();
  assert.equal(rows[6], '6about 102 trillion101,559,956,668,416about 2 minutes');
  await p.selectOption('#f-count-list', 'big');
  rows = await p.locator('.card.tool table tr').allTextContents();
  assert.equal(rows[6], '6a number with 24 digits221,073,919,720,733,357,899,776about 7,005 years');
  await p.selectOption('#f-count-speed', 'page');
  rows = await p.locator('.card.tool table tr').allTextContents();
  assert.match(rows[1], /Run the attacker in the Break part first/);
  // part 4: the attacker
  await p.getByRole('button', { name: 'Next: Break' }).click();
  assert.equal(await p.locator('.card.tool .hint').first().textContent(), 'Nothing attacked yet.');
  await p.getByRole('button', { name: 'Roll a secret and attack it' }).click();
  await p.waitForSelector('.card.tool p.big');
  const found = await p.locator('.card.tool p.big').textContent();
  const tries = Number(found.match(/Found after ([\d,]+) tr/)[1].replace(/,/g, ''));
  const line = await p.locator('.card.tool p.big + p').textContent();
  const secret = line.match(/The secret was “([a-z ]+)”/)[1];
  assert.equal(secret.split(' ').length, 2);
  assert.equal(tries, Pass.placeOf(secret) + 1);   // the attacker counted honestly
  assert.match(line, /The chart can make 46,656 passphrases of that length\. This page tries about [\d.,]+ (thousand|million) every second\./);
  assert.equal(await p.locator('.card.tool table tr').count(), 6);
  await p.selectOption('#f-brk-n', '3');
  await p.getByRole('button', { name: 'Roll a secret and attack it' }).click();
  await p.waitForFunction(() => /That was|The secret was/.test(document.querySelector('.card.tool').textContent) && /10,077,696/.test(document.querySelector('.card.tool').textContent), null, { timeout: 60000 });
  await p.fill('#f-brk-cg', '10'); await p.fill('#f-brk-cf', '6'); await p.fill('#f-brk-rg', '12'); await p.fill('#f-brk-rf', '2');
  assert.equal(await p.locator('p.out').textContent(), 'Chosen words were found in 6 of 10 games. Rolled words were found in 2 of 12 games. By luck alone, 6 guesses find a word in about 1 game out of 6.');
  await p.fill('#f-brk-cf', '11');
  assert.match(await p.locator('p.out').textContent(), /cannot be found in more games/);
  await p.fill('#f-brk-cf', '6');
  await p.getByRole('link', { name: 'Next: The twist' }).click();
  assert.equal(await p.locator('main h2').textContent(), 'The twist');
  // the measured speed now feeds the Count part
  await p.click('.steps a[href="#build-and-break"]');
  await part(p, 'Count');
  rows = await p.locator('.card.tool table tr').allTextContents();
  assert.ok(!/Run the attacker/.test(rows[1]), rows[1]);
  assert.match(await p.locator('.card.tool').textContent(), /This page tried about [\d.,]+ (thousand|million) passphrases every second\./);
  // Step 6 and the record
  await p.click('.steps a[href="#explain"]');
  // The person may say no. Each of the three endings counts, once the showing and the rule are ticked.
  assert.equal(await p.locator('fieldset label.check').count(), 3);
  await p.locator('label.check', { hasText: 'I showed them with a practice passphrase first' }).click();
  await p.locator('label.check', { hasText: 'I never saw a real passphrase' }).click();
  await p.click('.steps a[href="#evidence"]');
  assert.ok(!(await p.locator('main li.done').allTextContents()).some((x) => x.includes('My person')), 'no ending chosen yet');
  await p.click('.steps a[href="#explain"]');
  await p.locator('label.check', { hasText: 'They said no, or had no time' }).click();
  await p.fill('#f-say-broke', 'My own list was easy to spot.');
  const rec = await H.record(t);
  for (const s of ['ROLL A PASSPHRASE. MY EVIDENCE', 'No passphrase is kept in this record.', 'My numbers: 1 2 3 4 5 6 1 2 3 4 5 6 1 2 3 4 5 6 1 2. Same number twice in a row 0 times.', 'The guesser got 19 of 19.',
    'My guess: will a classmate tell which list is the die’s: I am not sure', 'The real die: 3 3 5 1 6 2 2 4 6 6 1 3 5 5 2 4 1 6 3 2. Same number twice in a row 4 times.', 'Classmates who picked the real die: 1 of 2.', 'Their reason, before the answer: List B has doubles.',
    'My second try: 2 2 5 1 1 4 6 3 3 2 5 6 6 1 4 2 3 5 5 4.', 'Practice words rolled: 3.', 'For a real passphrase I would trust numbers from: Real dice', 'Passphrases of two words, worked out by me: 46656',
    'The attacker found a secret of 3 words after ', 'Choose or roll game: chosen words found in 6 of 10 games, rolled words found in 2 of 12 games.', 'Shown with a practice passphrase first: yes. I never saw a real passphrase: yes.',
    'What happened next: They said no, or had no time. I showed it to someone who played my person.', 'What broke: My own list was easy to spot.']) assert.ok(rec.includes(s), 'record has: ' + s);
  assert.ok(!rec.includes(secret), 'the record does not hold the attacked secret');
  assert.ok(!rec.includes(Pass.word(4, 2, 6) + ' ' + Pass.word(1, 1, 1)), 'the record does not hold a practice passphrase');
  const saved = await p.evaluate(() => { for (let i = 0; i < 20 && document.readyState; i++); return JSON.stringify(localStorage); });
  const done = await p.locator('main li.done').allTextContents();
  assert.ok(done.includes('Done: My numbers against a real die, tested by a classmate') && done.includes('Done: A second try, done a different way') && done.includes('Done: The attacker, run at least once') && done.includes('Done: My person, shown how, without my seeing a real passphrase'), done.join(' | '));
  await p.waitForTimeout(500);
  const store = await p.evaluate(() => JSON.stringify(localStorage));
  assert.ok(!store.includes(secret) && !/"rolls"/.test(store), 'nothing saved in the browser holds a passphrase');
  await p.reload();
  await p.click('.steps a[href="#build-and-break"]');
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '3Count');
  await part(p, 'Break');
  assert.match(await p.locator('.card.tool p.big + p').textContent(), /^That was a secret of 3 words\./);
  await part(p, 'Spot');
  assert.equal(await p.locator('.two .card').count(), 3);
  // An answer saved before the three endings was a tick. It opens as “They rolled their own”.
  // The page saves as it is left, so the old answer is put in from the front page.
  await p.goto(t.base);
  await p.evaluate(() => { const k = 'huat-roll-a-passphrase-1'; const s = JSON.parse(localStorage.getItem(k)); delete s.help.end; s.help.c2 = true; localStorage.setItem(k, JSON.stringify(s)); });
  await p.goto(t.url);
  await p.click('.steps a[href="#explain"]');
  assert.ok(await p.locator('label.check', { hasText: 'They rolled their own' }).locator('input').isChecked(), 'an old tick opens as the first ending');
  assert.ok(!(await p.locator('label.check', { hasText: 'We practised only' }).locator('input').isChecked()));
  await H.everyView(t, { 'build-and-break': ['Spot', 'Roll', 'Count', 'Break'] });
  await H.saveFile(t, 'roll-a-passphrase-evidence.txt');
  await H.clear(t, 'Roll a passphrase');
  await H.done(t);
})().catch(H.fail);
