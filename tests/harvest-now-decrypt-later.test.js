// Drives the Stage 11 page in a real browser: the hand working, the period tools, the simulated measurement, the inventory, the plan, the recorded message and the evidence.
const H = require('./harness.js');
const Hnd = require('../harvest-now-decrypt-later/logic.js');
const assert = H.assert;
const KEY = 'huat-harvest-now-decrypt-later-1';
(async () => {
  const t = await H.launch('harvest-now-decrypt-later');
  const { p, go, part } = t;
  const main = () => p.locator('main').innerText();
  const saved = async () => { await p.waitForTimeout(450); return JSON.parse(await p.evaluate((k) => localStorage.getItem(k), KEY)); };
  assert.equal(await p.locator('h1').textContent(), 'Harvest now, decrypt later');
  assert.equal(await p.locator('.path a').count(), 6);

  // Step 1: the yes comes before the questions, and a made-up keeper counts in full
  await p.click('.steps a[href="#meet"]');
  assert.equal(await p.locator('h2').textContent(), 'Meet the keeper');
  assert.deepEqual(await p.locator('main section.card h3').allTextContents(), ['Ask first', 'Or use the made-up keeper', 'A keeper of records']);
  const meetText = await main();
  assert.ok(meetText.includes('Get their yes before you ask a single question.') && meetText.includes('and to one classmate checking my work.'), meetText);
  assert.ok(meetText.includes('It counts in full.') && meetText.includes('She says 30 years for the photographs of a recipe notebook, 5 for the stall’s accounts and 40 for the helpers’ pay records.'), meetText);
  assert.ok(meetText.includes('In Step 4, choose a chat app and a cloud drive that you know to stand for hers.'), meetText);
  await p.fill('#f-meet-who', 'My aunt, who keeps the family papers');
  const recs = [['Scans of identity documents', '40'], ['A will', '30'], ['Backups of family chats', '15']];
  for (let i = 0; i < 3; i++) { await p.fill(`#f-meet-recs-${i}-what`, recs[i][0]); await p.fill(`#f-meet-recs-${i}-years`, recs[i][1]); }
  await p.fill('#f-meet-where', 'A cloud drive and a messaging app');
  await p.fill('#f-meet-worry', 'Losing the phone');
  // the kinds of record alone are not evidence: the keeper's yes, or the made-up keeper, is needed
  const KEEPER = 'The keeper’s kinds of record, with a yes if the keeper is real';
  const line = async (name) => { await go(p, 'evidence'); const c = await p.locator('main li', { hasText: name }).first().getAttribute('class'); return c; };
  assert.ok(/todo/.test(await line(KEEPER)), 'no yes yet');
  await go(p, 'meet');
  await p.check('#f-meet-story'); await p.check('#f-meet-ok2'); await p.check('#f-meet-ok3');
  assert.ok(/done/.test(await line(KEEPER)), 'the made-up keeper counts in full');
  assert.ok((await H.record(t)).includes('The made-up keeper. Ask first: 2 of 2 checks ticked'));
  await go(p, 'meet');
  await p.uncheck('#f-meet-story');
  assert.ok(/todo/.test(await line(KEEPER)), 'without the made-up keeper the yes is needed again');
  await go(p, 'meet');
  await p.check('#f-meet-ok1');
  assert.ok(/done/.test(await line(KEEPER)), 'a real keeper with a yes');

  // Step 2: by hand, with one prediction, and the time is stamped
  await go(p, 'think-first');
  assert.ok((await main()).includes('The powers leave 7, 4, 13, 1.'));
  await p.fill('#f-first-p21', '2, 4, 8, 16, 11, 1');
  await p.fill('#f-first-f21', 'Period 6. 3 and 7.');
  await p.fill('#f-first-bad', 'The period is 2 and half way is 14, so I get 1 and 15. Choose another a.');
  await p.fill('#f-first-guess', '2');
  await p.fill('#f-first-why', 'N doubles.');
  assert.ok(/First written on /.test(await main()));

  // Step 3: three ways and one choice
  await go(p, 'three-ways');
  assert.equal(await p.locator('.ways .card').count(), 3);
  await p.fill('#f-ways-a', 'Old copies get read.'); await p.fill('#f-ways-b', 'The new one may have a flaw.'); await p.fill('#f-ways-c', 'Bigger messages.');
  await p.check('#f-ways-pick-2');
  await p.fill('#f-ways-why', 'An attacker must break both.'); await p.fill('#f-ways-whyNot', 'Waiting leaves old copies exposed.'); await p.fill('#f-ways-chain', 'Every holder, after the community agrees.');

  // Step 4, Maths: record a message. The page keeps the ciphertext and never the message.
  await go(p, 'build-and-break');
  assert.deepEqual(await p.locator('.part').allTextContents(), ['1Maths', '2Inventory', '3Plan', '4Break']);
  await p.click('text=Lock it and forget the message');
  assert.ok((await main()).includes('Ask a classmate to type a short message first.'));
  await p.fill('#harvest-message', 'teh tarik kosong');
  await p.click('text=Lock it and forget the message');
  assert.equal(await p.inputValue('#harvest-message'), '');
  let s = await saved();
  assert.ok(s.toy.rec && s.toy.rec.n > 2 ** 24 && s.toy.rec.n < 2 ** 26 && s.toy.rec.e === 65537 && s.toy.rec.c.length === 6 && s.toy.rec.len === 16);
  assert.ok(!JSON.stringify(s).includes('teh tarik'), 'the message is not kept');
  assert.deepEqual(Object.keys(s.toy.rec).sort(), ['c', 'e', 'len', 'n', 't']);
  assert.ok((await main()).includes(`Public key: N = ${s.toy.rec.n.toLocaleString('en-US')} and e = 65,537.`));
  const firstRec = s.toy.rec;

  // any small key: the hand working is checked, a failing a is explained, and a lucky a is named
  const pow = async (n, a) => { await p.fill('#f-pow-n', String(n)); await p.fill('#f-pow-a', String(a)); await p.click('text=Find the period'); return p.locator('.card.tool').nth(1).locator('.out').innerText(); };
  let o = await pow(21, 2);
  assert.ok(o.includes('The powers of 2 leave 2, 4, 8, 16, 11, 1.') && o.includes('The period is 6. Half way along, the remainder is 8.') && o.includes('So 21 = 3 × 7.'), o);
  o = await pow(15, 14);
  assert.ok(o.includes('The powers of 14 leave 14, 1.') && o.includes('which is one less than N') && o.includes('this a gives no factor'), o);
  o = await pow(21, 16); assert.ok(o.includes('The period is 3, which is odd'), o);
  o = await pow(15, 6); assert.ok(o.includes('6 and 15 share the factor 3.'), o);
  o = await pow(15, 14.5); assert.ok(o.includes('Type a whole number a from 2 to N − 1.'), o);
  o = await pow(4, 2); assert.ok(o.includes('Type a whole number N from 6 to 67,108,863.'), o);
  o = await pow(2773, 2); assert.ok(o.includes('and so on') && o.includes('The period is 1,334.') && o.includes('So 2,773 = 47 × 59.'), o);
  o = await pow(15, 7); assert.ok(o.includes('So 15 = 3 × 5.'), o);

  // the search is counted on six keys, and the page compares the growth with the prediction
  assert.equal(await p.locator('.card.tool').nth(2).locator('tr').count(), 7);
  assert.ok((await main()).includes('Not run yet'));
  await p.click('text=Count the multiplications for each key');
  await p.waitForFunction(() => document.querySelector('main').innerText.includes('for every extra bit'), null, { timeout: 60000 });
  const lad = await p.locator('.card.tool').nth(2).innerText();
  for (const k of Hnd.LADDER) assert.ok(lad.includes(k.r.toLocaleString('en-US')), 'ladder shows ' + k.r);
  assert.ok(/the multiplications grew 156,709 times\. That is about 1\.9 times for every extra bit\. In Step 2 you predicted 2\./.test(lad), lad);
  assert.ok(/a number of multiplications with 617 digits/.test(lad) && /a number of years with 6\d\d digits/.test(lad), lad);
  s = await saved();
  assert.deepEqual(s.ladder.done.map((d) => d.steps), Hnd.LADDER.map((k) => k.r));

  // what a quantum computer would measure: the peaks, the drawing, a measurement and what is done with it
  const tool = p.locator('.card.tool').nth(3);
  const shorText = () => tool.innerText();
  let st = await shorText();
  assert.ok(st.includes('Q = 256.') && st.includes('The chance is highest near 0, 64, 128 and 192. The peaks are 64 apart'), st);
  assert.ok(st.includes('Press the button to measure once.'));
  const inked = () => p.evaluate(() => { const c = document.querySelector('canvas.spectrum'); const d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data; let n = 0; for (let i = 3; i < d.length; i += 4) if (d[i] > 0) n += 1; return [c.width, c.height, n]; });
  const ink = await inked();
  assert.ok(ink[0] > 300 && ink[1] === 150 && ink[2] > 400, 'the chart is drawn: ' + ink);
  let seenFactors = false, seenNothing = false;
  for (let i = 0; i < 60 && !(seenFactors && seenNothing); i++) {
    await p.click('text=Measure once');
    st = await shorText();
    const c = Number(/Measured c = (\d+)\./.exec(st)[1]);
    assert.ok([0, 64, 128, 192].includes(c), 'a measurement lands on a peak: ' + c);
    if (c === 0) { assert.ok(st.includes('That says nothing about the period. Measure again.'), st); seenNothing = true; }
    if (c === 64) assert.ok(st.includes('The best simple fractions for 64/256 are 0/1 and 1/4.') && st.includes('7 to the power 4 leaves 1. So the period is 4.'), st);
    if (c === 128) assert.ok(st.includes('7 to the power 2 does not leave 1, but 7 to the power 4 does. So the period is 4.'), st);
    if (c !== 0) { assert.ok(st.includes('So 15 = 3 × 5.'), st); seenFactors = true; }
  }
  assert.ok(seenFactors && seenNothing, 'both kinds of measurement were seen');
  s = await saved();
  assert.ok(s.shor.tries >= 2 && s.shor.hits >= 1 && s.shor.hits < s.shor.tries);
  assert.ok(new RegExp(`Measured ${s.shor.tries} times with this N and a\\. ${s.shor.hits} gave the period\\.`).test(st), st);
  await p.fill('#f-shor-a', '5');
  st = await shorText();
  assert.ok(st.includes('Choose an a that shares no factor with 15: 2, 4, 7, 8, 11, 13 and 14.') && !st.includes('Measured'), st);
  await p.fill('#f-shor-a', '14');
  await p.click('text=Measure once');
  st = await shorText();
  assert.ok(/Measured c = (0|128)\./.test(st), st);
  await p.selectOption('#f-shor-n', '21'); await p.fill('#f-shor-a', '2');
  st = await shorText();
  assert.ok(st.includes('Q = 512.') && st.includes('The chance is highest near 0, 85, 171, 256, 341 and 427. The peaks are 85.3 apart'), st);
  let got21 = false;
  for (let i = 0; i < 40 && !got21; i++) { await p.click('text=Measure once'); st = await shorText(); got21 = st.includes('So 21 = 3 × 7.'); }
  assert.ok(got21, 'a measurement for N = 21 led to the factors');
  await p.fill('#f-ladder-note', 'Each extra bit doubles the work.'); await p.fill('#f-shor-note', 'A measurement of 0 says nothing.');

  // Inventory: eight rows, each with what its kind faces
  await part(p, 'Inventory');
  assert.equal(await p.locator('.irow').count(), 8);
  assert.ok((await main()).includes('0 rows filled in. Aim for at least 8.'));
  const inv = [
    ['Family scans on a cloud drive', 'kx', 'X25519', '40', 'provider', 'The provider’s security page'],
    ['A news site in my browser', 'kxpq', 'X25519MLKEM768', '0', 'nobody', 'Developer tools'],
    ['My messaging app', 'kxpq', 'PQ3', '15', 'provider', 'The maker’s blog'],
    ['The app’s update signature', 'sig', 'ECDSA', '0', 'provider', 'The maker’s guide'],
    ['My phone’s storage', 'sym', 'AES-256', '10', 'me', 'The maker’s guide'],
    ['A forum password', 'hash', 'Argon2', '5', 'provider', 'The forum’s notes'],
    ['A video call service', 'unknown', '', '1', 'provider', 'Nothing published'],
    ['A one-day chat about lunch', 'kx', 'ECDH', '1', 'me', 'Developer tools'],
  ];
  for (let i = 0; i < inv.length; i++) {
    const [what, kind, alg, years, who, src] = inv[i];
    await p.fill(`#f-inv-rows-${i}-what`, what); await p.selectOption(`#f-inv-rows-${i}-kind`, kind); await p.fill(`#f-inv-rows-${i}-alg`, alg);
    await p.fill(`#f-inv-rows-${i}-years`, years); await p.selectOption(`#f-inv-rows-${i}-who`, who); await p.fill(`#f-inv-rows-${i}-src`, src);
  }
  assert.equal(await p.locator('.irow').nth(0).locator('.hint').textContent(), 'A copy made today can be read once a large quantum computer exists.');
  assert.ok((await p.locator('.irow').nth(6).locator('.hint').textContent()).includes('is a finding'));
  assert.ok((await main()).includes('8 rows filled in. Aim for at least 8.') && (await main()).includes('A copy made today can be read later: 2. Signatures to replace in time: 1. Already moved: 2. Not expected to need replacing: 2. Not known yet: 1.'), await main());
  await p.click('text=Add a row');
  assert.equal(await p.locator('.irow').count(), 9);
  await p.locator('details summary').click();
  assert.ok((await main()).includes('Read and ask only.'));

  // Plan: a sum for each row that takes one, dated lines, and one question
  await part(p, 'Plan');
  assert.ok((await main()).includes('Type y and three guesses for z to see the sums.'));
  // the sum says what could happen, and which rows it is for, before any number is typed
  assert.ok((await main()).includes('If x + y is more than z, a copy made today could be read while the secret still matters, and the time to worry is now.'));
  assert.ok((await main()).includes('The sum is for rows where a classical key exchange keeps a secret. A classical signature hides nothing, so x drops out, and the change is too late only when y is more than z.') && (await main()).includes('Every other row gets no sum.'));
  assert.ok(!(await main()).includes('will be exposed') && !(await main()).includes('exposes nothing'), 'the page no longer says that a secret will be exposed');
  assert.ok((await main()).includes('A line that moves or deletes a record needs two checks, in this order: the copy that is kept opens, and only then is the other one cleared. You write the steps, and the keeper does them.'));
  await p.fill('#f-plan-y', '2'); await p.fill('#f-plan-z1', '5'); await p.fill('#f-plan-z2', '10'); await p.fill('#f-plan-z3', '25');
  const sums = async () => (await p.locator('ul.sums li').allInnerTexts()).map((r) => r.replace(/\s+/g, ' ').trim());
  assert.deepEqual(await sums(), [
    '1. Family scans on a cloud drive. x + y = 40 + 2 = 42. At risk if z = 5. At risk if z = 10. At risk if z = 25.',
    '4. The app’s update signature. A signature, so only y counts: y = 2. In time if z = 5. In time if z = 10. In time if z = 25.',
    '8. A one-day chat about lunch. x + y = 1 + 2 = 3. In time if z = 5. In time if z = 10. In time if z = 25.',
  ]);
  await p.fill('#f-plan-y', '12');
  assert.equal((await sums())[1], '4. The app’s update signature. A signature, so only y counts: y = 12. Too late if z = 5. Too late if z = 10. In time if z = 25.');
  assert.equal((await sums())[2], '8. A one-day chat about lunch. x + y = 1 + 12 = 13. At risk if z = 5. At risk if z = 10. In time if z = 25.');
  await p.fill('#f-plan-y', '2');
  await p.fill('#f-plan-zwhy', 'NIST’s dates and one recent estimate.');
  assert.equal(await p.locator('.irow').count(), 4);
  const lines = [['Move the scans to a service that states its key exchange', '2027-06-30', 'My aunt and I', 'The provider’s page names a hybrid'], ['Delete copies that are no longer needed', '2027-03-31', 'My aunt', 'The folder is empty'], ['Ask the video call service', '2027-02-28', 'Me', 'A reply, or a second try']];
  for (let i = 0; i < lines.length; i++) { await p.fill(`#f-plan-lines-${i}-what`, lines[i][0]); await p.fill(`#f-plan-lines-${i}-by`, lines[i][1]); await p.fill(`#f-plan-lines-${i}-who`, lines[i][2]); await p.fill(`#f-plan-lines-${i}-done`, lines[i][3]); }
  // the question for a provider has four endings, and each counts
  const ASK = 'One question for a provider, or why there is none';
  const ends = await p.locator('fieldset', { hasText: 'What happened? Each of these counts.' }).locator('label').allTextContents();
  assert.deepEqual(ends.map((x) => x.trim()), ['No row was left unknown, so I have no question.', 'I wrote it, and did not send it.', 'My mentor said no, so I did not send it.', 'My mentor agreed first, and I sent it once.']);
  assert.ok((await main()).includes('If you wrote it and did not send it, add a line to your plan: read again what the provider has published, with a date.'));
  assert.ok(/todo/.test(await line(ASK)), 'nothing yet');
  await go(p, 'build-and-break'); await part(p, 'Plan');
  await p.check('#f-plan-end-0');
  assert.ok(/done/.test(await line(ASK)), 'no open row counts, with no question written');
  await go(p, 'build-and-break'); await part(p, 'Plan');
  await p.check('#f-plan-end-1');
  assert.ok(/todo/.test(await line(ASK)), 'a draft needs its words');
  await go(p, 'build-and-break'); await part(p, 'Plan');
  await p.fill('#f-plan-ask', 'Which key exchange protects my calls?');
  assert.ok(/done/.test(await line(ASK)), 'a draft counts');
  assert.ok((await H.record(t)).includes('What happened: I wrote it, and did not send it.'));
  await go(p, 'build-and-break'); await part(p, 'Plan');
  await p.check('#f-plan-end-2');
  assert.ok(/done/.test(await line(ASK)), 'a no from the mentor counts');
  await go(p, 'build-and-break'); await part(p, 'Plan');
  await p.check('#f-plan-end-3'); await p.fill('#f-plan-sent', 'The help form, 12 January'); await p.fill('#f-plan-reply', 'None yet');

  // Break: the recorded message is read by finding a period, and nothing else was needed
  await part(p, 'Break');
  assert.ok((await main()).includes('Recorded on') && !(await main()).includes('The message was'));
  await p.click('text=Break the key');
  await p.waitForFunction(() => document.querySelector('main').innerText.includes('The message was:'), null, { timeout: 120000 });
  const br = await main();
  assert.ok(br.includes('The message was: teh tarik kosong'), br);
  s = await saved();
  assert.equal(s.toy.broken.p * s.toy.broken.q, firstRec.n);
  assert.deepEqual(s.toy.rec, firstRec);
  const want = Hnd.breakKey(firstRec.n);
  assert.deepEqual(s.toy.broken.tries, want.tries);
  assert.equal(s.toy.broken.steps, want.steps);
  assert.ok(br.includes(`The primes are ${want.p.toLocaleString('en-US')} and ${want.q.toLocaleString('en-US')}`) && br.includes(`It took ${want.steps.toLocaleString('en-US')} multiplications`) && br.includes('0 days later'), br);
  assert.equal(await p.locator('main ol.plain li').count(), want.tries.length);
  assert.ok(!JSON.stringify(s).includes('teh tarik'), 'the message is still not kept');
  await p.fill('#f-toy-note', 'It has to be protected against the future.');
  for (let i = 0; i < 5; i++) await p.check(`#f-attack-t${i}`);
  await p.fill('#f-attack-got', 'I missed my email.'); await p.fill('#f-attack-gave', 'Sound: the dates. Missing: backups.'); await p.fill('#f-attack-cannot', 'The chats that were sent last year.');
  await p.fill('#f-log-0-ask', 'What ML-KEM stands for'); await p.fill('#f-log-0-kept', 'The name'); await p.fill('#f-log-0-threw', 'A date that I could not confirm');

  // Steps 5 and 6
  await go(p, 'twist');
  await p.fill('#f-twist-what', 'The provider said AES-256.'); await p.fill('#f-twist-keep', 'The inventory'); await p.fill('#f-twist-change', 'One more question'); await p.fill('#f-twist-why', 'The key exchange matters.');
  await go(p, 'explain');
  await p.fill('#f-page-text', 'Start with the scans. Ask the provider one question.');
  assert.ok((await main()).includes('9 words. Aim for under 300.'));
  await p.fill('#f-page-tried', 'She asked what a key exchange is.'); await p.fill('#f-page-changed', 'I explained it in one line.');
  await p.fill('#f-say-hard', 'Why half way works'); await p.fill('#f-say-unsure', 'When z will be'); await p.fill('#f-say-to', 'R.T.');
  await p.fill('#f-say-young', 'Some locks will break.'); await p.fill('#f-say-again', '2027-03-31'); await p.fill('#f-say-next', 'A checklist for my aunt’s club');

  // the evidence
  const rec = await H.record(t);
  for (const line of [
    'HARVEST NOW, DECRYPT LATER. MY EVIDENCE',
    '  Record 1: Scans of identity documents, private for 40 years',
    'Ask first: 3 of 3 checks ticked',
    'What happened: My mentor agreed first, and I sent it once.',
    'My prediction, times for each extra bit: 2',
    'I chose: Use both together',
    'Multiplications to find the period of 2: 8 bits 110, 12 bits 1,334, 16 bits 29,606, 20 bits 426,542, 24 bits 4,297,862, 26 bits 17,238,014.',
    `Its key was broken on`,
    'Inventory: 8 rows.',
    '  1. Family scans on a cloud drive | Key exchange: classical | X25519 | private for 40 years | acts: The provider | found: The provider’s security page',
    '  7. A video call service | Could not find out | (no name found) | private for 1 years | acts: The provider | found: Nothing published',
    'The sum: y = 2. z = 5, 10, 25.',
    'Plan: 3 lines, 3 with a date.',
    '  2. Delete copies that are no longer needed | by 31 Mar 2027 | My aunt | done when: The folder is empty',
    'Swap: tried 5 of 5 ways to attack a plan.',
    'AI use log: 1 entry.',
    'For the keeper (9 words):',
    'I will check again on: 31 Mar 2027',
    'What I want to make better next: A checklist for my aunt’s club',
  ]) assert.ok(rec.includes(line), 'record has: ' + line + '\n' + rec);
  assert.ok(!rec.includes('teh tarik'), 'the record does not hold the message');
  assert.equal(await p.locator('main li.todo').count(), 0, (await p.locator('main li.todo').allTextContents()).join(' | '));
  assert.equal(await p.locator('main li.done').count(), 14);

  // work survives a reload, and the message can be read again from the saved primes
  const store = await p.evaluate((k) => { return new Promise((r) => setTimeout(() => r(localStorage.getItem(k)), 500)); }, KEY);
  await p.reload();
  await go(p, 'build-and-break');
  assert.ok((await main()).includes('The message was: teh tarik kosong'));
  await part(p, 'Maths'); await p.waitForTimeout(150);
  assert.ok(/Measured c = \d+\./.test(await main()) && (await main()).includes('with this N and a.'), 'the last measurement is shown again after a reload');
  await part(p, 'Inventory');
  assert.equal(await p.inputValue('#f-inv-rows-2-alg'), 'PQ3');
  assert.equal(await p.locator('.irow').count(), 9);
  // a new recording replaces the old one and forgets that it was broken
  await part(p, 'Maths');
  await p.fill('#harvest-message', 'kopi o');
  await p.click('text=Lock it and forget the message');
  s = await saved();
  assert.ok(s.toy.broken === null && s.toy.rec.t >= firstRec.t && s.toy.rec.c.length === 2);
  await part(p, 'Break');
  assert.ok(!(await main()).includes('The message was'));

  // answers saved before the four endings existed: a question with where it went opens as sent, and a question alone as a draft
  const oldSave = async (change) => {
    await p.goto(t.base);
    await p.evaluate(([k, v, c]) => { const o = JSON.parse(v); delete o.plan.end; delete o.meet.story; delete o.meet.wide; if (c === 'draft') o.plan.sent = ''; localStorage.setItem(k, JSON.stringify(o)); }, [KEY, store, change]);
    await p.goto(t.url);
    await go(p, 'build-and-break'); await part(p, 'Plan');
  };
  await oldSave('sent');
  assert.ok(await p.isChecked('#f-plan-end-3'), 'an old question that was sent opens as sent');
  await oldSave('draft');
  assert.ok(await p.isChecked('#f-plan-end-1'), 'an old question that was not sent opens as a draft');
  await go(p, 'meet');
  assert.ok(!(await p.isChecked('#f-meet-ok1')) && (await p.isChecked('#f-meet-ok2')) && !(await p.isChecked('#f-meet-story')), 'an old yes did not cover the classmate, so the page asks for it again');
  assert.ok(/todo/.test(await line(KEEPER)), 'and the line of evidence waits for it');

  // every view on a computer and on a phone, with the finished work loaded on the phone
  await t.m.context().addInitScript(([k, v]) => { if (!localStorage.getItem(k)) localStorage.setItem(k, v); }, [KEY, store]);
  await H.everyView(t, { 'build-and-break': ['Maths', 'Inventory', 'Plan', 'Break'] });
  await go(t.m, 'build-and-break'); await part(t.m, 'Maths'); await t.m.waitForTimeout(150);
  const phoneInk = await t.m.evaluate(() => { const c = document.querySelector('canvas.spectrum'); return [c.clientWidth, c.width > c.clientWidth]; });
  assert.ok(phoneInk[0] > 250 && phoneInk[0] < 420 && phoneInk[1], 'the chart fits the phone and is drawn sharply: ' + phoneInk);
  await part(t.m, 'Plan');
  assert.equal(await t.m.locator('ul.sums li').count(), 3);

  await H.saveFile(t, 'harvest-now-decrypt-later-evidence.txt');
  await H.clear(t, 'Harvest now, decrypt later');
  await H.done(t);
})().catch(H.fail);
