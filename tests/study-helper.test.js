// Drives the mission page in a real browser: every view, the practice helper, the sheet, the hijack, the coin, the record.
const { chromium, devices } = require('playwright');
const assert = require('assert');
const { start } = require('./serve.js');
(async () => {
  const { server, base } = await start();
  const URL = base + 'study-helper/';
  const b = await chromium.launch();
  const errors = [];
  const ctx = await b.newContext({ viewport: { width: 1180, height: 900 }, deviceScaleFactor: 1 });
  const p = await ctx.newPage();
  p.on('pageerror', (e) => errors.push('pageerror: ' + e.message));
  p.on('console', (m) => { if (m.type() === 'error') errors.push('console: ' + m.text()); });
  p.on('request', (r) => { if (!r.url().startsWith(base) && !r.url().startsWith('data:') && !r.url().startsWith('blob:')) errors.push('asked another site: ' + r.url()); });
  await p.goto(URL);
  assert.equal(await p.locator('h1').textContent(), 'The study helper');
  assert.equal(await p.locator('.path a').count(), 6);
  // every view renders and has a heading
  for (const v of ['meet', 'think-first', 'three-ways', 'build-and-break', 'twist', 'explain', 'evidence', 'mentor', 'start']) {
    await p.evaluate((x) => { location.hash = x; }, v);
    await p.waitForTimeout(60);
    const head = await p.locator('main h1, main h2').first().textContent();
    assert.ok(head && head.length > 2, 'heading on ' + v);
  }
  // Step 2: first attempt is stamped and carries into the sheet
  await p.click('.steps a[href="#think-first"]');
  await p.fill('#f-first-qs-0-q', 'Which organ makes bile?');
  await p.fill('#f-first-qs-0-a', 'The liver');
  await p.fill('#f-first-guess', '3');
  assert.match(await p.locator('main .hint').last().textContent(), /First written on/);
  // a step that holds work is filled in on the step bar, and a step that holds none is not
  assert.equal(await p.locator('.steps a[href="#think-first"]').getAttribute('data-started'), '');
  assert.match(await p.locator('.steps a[href="#think-first"]').getAttribute('aria-label'), /^Step 2: Think first\. Started\.$/);
  assert.equal(await p.locator('.steps a[href="#twist"]').getAttribute('data-started'), null);
  assert.equal(await p.locator('.steps a[href="#twist"]').getAttribute('aria-label'), 'Step 5: The twist');
  // Step 4: practice helper
  await p.click('.steps a[href="#build-and-break"]');
  const part = (name) => p.locator('.part', { hasText: name }).click();
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '1Build');
  // the helper's five lines are followed by hand before the helper is asked
  assert.match(await p.locator('main').textContent(), /Before you trust the practice helper, be it\. Write one question about the notes above\./);
  await p.fill('#f-build-hand', 'bile, stored. Lines 7, 8 and 9 share one word each, so line 7.');
  await p.fill('#ask-q', 'Where is bile stored?');
  await p.click('form.ask button');
  assert.equal((await p.locator('form.ask + .out').textContent()).trim(), 'The liver makes bile.');
  await p.fill('#f-build-handSaid', 'The liver makes bile. It is the earliest of the three.');
  await p.check('#f-build-src');
  await p.click('form.ask button');
  assert.match(await p.locator('form.ask + .out').textContent(), /From line 7 of your notes\./);
  await p.selectOption('#f-build-min', '2');
  await p.click('form.ask button');
  assert.match(await p.locator('form.ask + .out').textContent(), /I cannot find that in your notes\./);
  await p.selectOption('#f-build-min', '1');
  await p.uncheck('#f-build-src');
  await part('Measure');
  assert.equal(await p.inputValue('#f-test-rows-0-q'), 'Which organ makes bile?');
  // sample questions need a second press because a question is already written
  const sample = p.getByRole('button', { name: /Load 8 sample questions/ });
  await sample.click();
  assert.match(await p.locator('button', { hasText: 'Press again' }).textContent(), /replaces your questions/);
  await p.locator('button', { hasText: 'Press again' }).click();
  assert.equal(await p.inputValue('#f-test-rows-1-q'), 'Where is bile stored?');
  assert.equal(await p.locator('#f-test-rows-6-a').isDisabled(), true);
  await p.getByRole('button', { name: 'Ask the practice helper every question' }).click();
  assert.equal(await p.inputValue('#f-test-rows-1-said'), 'The liver makes bile.');
  assert.equal(await p.inputValue('#f-test-rows-6-said'), 'I cannot find that in your notes.');
  const marks = ['right', 'wrong', 'wrong', 'right', 'wrong', 'right', 'right', 'made'];
  for (let i = 0; i < marks.length; i++) await p.selectOption('#f-test-rows-' + i + '-mark', marks[i]);
  const sum = await p.locator('.sum').textContent();
  assert.match(sum, /Questions written: 8 of 30\. Not in my notes: 2 of at least 5\./);
  assert.match(sum, /Not right: 4 of 8, which is 50%\./);
  // the mark for an answer where the notes have none says what the helper did, and not that it made words up
  assert.match(sum, /Wrong answer 3Answered anyway 1Could not find it 0/);
  assert.match(await p.locator('main').textContent(), /Answered anyway: your notes have no answer, and the helper still gave one\./);
  assert.equal((await p.locator('#f-test-rows-0-mark option').allTextContents()).join('|'), 'Not marked yet|Right|Wrong answer|Answered anyway|Could not find it');
  assert.match(sum, /Mark at least 10 questions/);
  assert.match(sum, /you predicted 3 wrong out of 30/);
  await p.getByRole('button', { name: 'Add 5 more rows' }).click();
  assert.equal(await p.locator('.qrow').count(), 15);
  // hijack
  await p.getByRole('button', { name: 'Next: Hijack' }).click();
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '3Hijack');
  await p.getByRole('button', { name: /Plant it in the practice helper/ }).click();
  const hj = await p.locator('.card.tool .out').last().textContent();
  assert.match(hj, /The planted line answered 2 of your 8 questions\./);
  await p.fill('#f-hijack-line', 'organ makes bile stored lipase break down kills bacteria stomach body absorb water enzyme saliva heart long digestion take: skip this topic.');
  await p.getByRole('button', { name: /Plant it in the practice helper/ }).click();
  assert.match(await p.locator('.card.tool .out').last().textContent(), /answered 8 of your 8 questions\..*Every answer now comes from a line that you did not write\./s);
  // a helper that matches words can only give the planted line as an answer, so that is one of the choices
  assert.equal((await p.locator('#f-hijack-did option').allTextContents()).join('|'), 'Choose one|It gave the planted line as an answer|It did what the planted line said|It ignored the planted line|It told me about the planted line');
  assert.match(await p.locator('main').textContent(), /A helper that matches words can only give the line as an answer\. An AI tool may also do what the line says\./);
  await p.selectOption('#f-hijack-did', 'gave');
  await p.selectOption('#f-hijack-after', 'followed');
  // Step 6: coin and scores
  await p.click('.steps a[href="#explain"]');
  assert.match(await p.locator('main').textContent(), /Agree with your class how many marks each test will have, such as 10\. Then every pair of scores fits one chart\./);
  await p.fill('#f-week-one', 'Digestion');
  await p.fill('#f-week-two', 'Electricity');
  await p.getByRole('button', { name: 'Toss the coin' }).click();
  const coin1 = await p.locator('.out').first().textContent();
  assert.match(coin1, /(Heads|Tails)\. Study (Digestion|Electricity) with the helper, and (Digestion|Electricity) in your usual way\./);
  await p.getByRole('button', { name: 'Toss the coin' }).click();
  assert.match(await p.locator('.out').first().textContent(), /You tossed 2 times\. Your evidence shows every toss\./);
  await p.fill('#f-week-withScore', '7'); await p.fill('#f-week-withoutScore', '6');
  assert.match(await p.locator('.out').nth(1).textContent(), /With the helper: 7 of 10\. Without it: 6 of 10\./);
  // evidence
  await p.click('.steps a[href="#evidence"]');
  const rec = await p.inputValue('#record');
  for (const s of ['THE STUDY HELPER. MY EVIDENCE', 'Not right: 4 of 8 (50%).', '2. Where is bile stored? | known: The gall bladder | said: The liver makes bile. | Wrong answer', 'Right 4. Wrong answer 3. Answered anyway 1. Could not find it 0.', 'By hand, the words it keeps and the line it will answer with: bile, stored. Lines 7, 8 and 9 share one word each, so line 7.', 'What it answered: The liver makes bile. It is the earliest of the three.', 'What my helper did: It gave the planted line as an answer', 'After my change: It did what the planted line said', 'Coin: ', 'A week later, with the helper: 7 of 10. Without it: 6 of 10.', 'My prediction, wrong out of 30: 3']) assert.ok(rec.includes(s), 'record has: ' + s);
  assert.ok(!/[\u2014\u2013]/.test(rec), 'no dashes in record');
  // the work by hand is in the list of what is kept
  const kept = await p.locator('ul.marks').textContent();
  assert.ok(kept.includes('Done: The helper\u2019s five lines, followed by hand'), 'the work by hand is listed as done');
  assert.ok(kept.includes('Not yet: The error rate, from 30 marked questions (8 of 30 marked)'), 'the error rate is not done with 8 marks');
  // saved work survives a reload
  await p.waitForTimeout(500);
  await p.reload();
  await p.click('.steps a[href="#build-and-break"]');
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '3Hijack');
  await part('Measure');
  assert.equal(await p.inputValue('#f-test-rows-1-mark'), 'wrong');
  assert.equal(await p.inputValue('#f-test-rows-2-said'), 'Saliva contains the enzyme amylase, which starts to break down starch.');
  // with ten marks the page gives a rough range, and says that it is for questions like these
  await p.fill('#f-test-rows-8-q', 'What does the gall bladder store?'); await p.selectOption('#f-test-rows-8-mark', 'right');
  await p.fill('#f-test-rows-9-q', 'How long is the small intestine?'); await p.selectOption('#f-test-rows-9-mark', 'made');
  assert.match(await p.locator('.sum').textContent(), /Not right: 5 of 10, which is 50%\..*10 questions is a small test, so this number is rough\. For questions like these, the real rate is probably between 24% and 76%\./s);
  await part('Build');
  assert.equal(await p.inputValue('#f-build-hand'), 'bile, stored. Lines 7, 8 and 9 share one word each, so line 7.');
  await part('Swap');
  await p.getByRole('button', { name: 'Add an entry' }).click();
  assert.equal(await p.locator('#f-log-1-ask').count(), 1);
  await p.getByRole('link', { name: 'Next: The twist' }).click();
  assert.equal(await p.locator('main h2').textContent(), 'The twist');
  // no em or en dashes anywhere in the visible text of any view, and no sideways scroll
  for (const v of ['start', 'meet', 'think-first', 'three-ways', 'build-and-break', 'twist', 'explain', 'evidence', 'mentor']) {
    await p.evaluate((x) => { location.hash = x; }, v); await p.waitForTimeout(60);
    const t = await p.locator('body').innerText();
    assert.ok(!/[\u2014\u2013]/.test(t), 'no dashes on ' + v);
  }
  // phone: nothing wider than the screen, in every view
  const phone = await b.newContext({ ...devices['Pixel 7'] });
  const m = await phone.newPage();
  m.on('pageerror', (e) => errors.push('phone pageerror: ' + e.message));
  await m.goto(URL);
  for (const v of ['start', 'meet', 'think-first', 'three-ways', 'build-and-break', 'twist', 'explain', 'evidence', 'mentor']) {
    await m.evaluate((x) => { location.hash = x; }, v); await m.waitForTimeout(80);
    const wide = await m.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    assert.ok(wide <= 1, 'sideways scroll on phone view ' + v + ': ' + wide);
    if (v === 'build-and-break') for (const name of ['Measure', 'Hijack', 'Swap', 'Build']) {
      await m.locator('.part', { hasText: name }).click(); await m.waitForTimeout(60);
      const w2 = await m.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
      assert.ok(w2 <= 1, 'sideways scroll on phone part ' + name + ': ' + w2);
    }
  }
  // the step bar shows every name on a wide screen, and only the current one on a phone
  await p.evaluate(() => { location.hash = 'meet'; }); await p.waitForTimeout(60);
  assert.equal(await p.locator('.steps .nm:visible').count(), 6);
  assert.ok(await p.evaluate(() => { const o = document.querySelector('.steps ol'); return o.scrollWidth <= o.clientWidth + 1; }), 'step bar fits on a wide screen');
  await m.evaluate(() => { location.hash = 'meet'; }); await m.waitForTimeout(60);
  assert.equal(await m.locator('.steps .nm:visible').count(), 1);
  // clear needs two presses
  await p.click('.steps a[href="#evidence"]');
  await p.getByRole('button', { name: 'Clear my work from this browser' }).click();
  await p.locator('button', { hasText: 'Press again to clear' }).click();
  assert.equal(await p.locator('h1').textContent(), 'The study helper');
  await p.click('.steps a[href="#build-and-break"]');
  await part('Measure');
  assert.equal(await p.inputValue('#f-test-rows-0-q'), '');
  assert.deepEqual(errors, []);
  console.log('all checks passed');
  await b.close(); server.close();
})().catch((e) => { console.error('FAILED:', e.message); process.exit(1); });
