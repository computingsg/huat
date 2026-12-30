// Drives the Stage 1 page in a real browser: the made-up partner, the tally, the chart, the test, the die and the record.
const H = require('./harness.js');
const Sps = require('../scissors-paper-stone/logic.js');
const assert = H.assert;
const KEY = 'huat-scissors-paper-stone-1';
const CAP = { s: 'Scissors', p: 'Paper', t: 'Stone' };
const tap = async (box, moves) => { for (const m of moves) await box.locator('.key', { hasText: CAP[m] }).click(); };
(async () => {
  const t = await H.launch('scissors-paper-stone');
  const { p, go, part } = t;
  const main = () => p.locator('main').innerText();
  assert.equal(await p.locator('h1').textContent(), 'Scissors paper stone');
  assert.equal(await p.locator('.path a').count(), 6);
  assert.ok((await main()).includes('The child needs no screen.'));
  // Step 1
  await p.click('.steps a[href="#meet"]');
  await p.selectOption('#f-meet-who', 'classmate');
  await p.locator('label.check', { hasText: 'The child asked, and the partner said yes.' }).click();
  assert.equal(await p.locator('main .mv').count(), 3);                       // the three marks for the cards
  assert.equal(await p.locator('main .mv-s').getAttribute('aria-label'), 'scissors');
  // Step 2
  await p.click('.steps a[href="#think-first"]');
  await p.fill('#f-first-right', '3');
  await p.fill('#f-first-how', 'I just picked.');
  await p.locator('label.check', { hasText: /^Yes$/ }).click();
  assert.match(await p.locator('main > p.hint').textContent(), /^First written on .+ The record keeps both times\.$/);
  // Step 3: the made-up partner, where the three ways give three answers
  await p.click('.steps a[href="#three-ways"]');
  assert.equal(await p.locator('main > .throws li').count(), 11);
  const ways = await p.locator('.ways .card').allTextContents();
  assert.equal(ways.length, 3);
  assert.match(ways[0], /Stone came 6 times out of 11, so guess/);
  assert.match(ways[1], /The last throw was scissors, so guess/);
  assert.match(ways[2], /Before this, paper came after scissors 2 times out of 2\. So guess/);
  assert.deepEqual(await p.locator('.ways .card p:last-child .mv').evaluateAll((els) => els.map((e) => e.getAttribute('aria-label'))), ['stone', 'scissors', 'paper']);
  await p.locator('label.check', { hasText: /^Paper$/ }).click();
  await p.locator('label.check', { hasText: 'What comes next' }).click();
  await p.fill('#f-ways-why', 'It looks at what my partner just did.');
  // Step 4, part 1: the tally
  await p.click('.steps a[href="#build-and-break"]');
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '1Tally');
  const tool = p.locator('.card.tool');
  assert.ok((await tool.innerText()).includes('Nothing tapped in yet.'));
  const twenty = 'tstptsttpstptstpttsp'.split('');
  await tap(tool, twenty.slice(0, 7));
  assert.ok((await tool.innerText()).includes('7 of 20') && (await tool.innerText()).includes('13 more to go.'));
  await tool.getByRole('button', { name: 'Undo the last one' }).click();
  assert.ok((await tool.innerText()).includes('6 of 20'));
  await tap(tool, twenty.slice(6));
  await tap(tool, ['s']);                                                     // the list stops at twenty
  assert.equal(await tool.locator('.throws li').count(), 20);
  assert.deepEqual(await tool.locator('table tr').allTextContents(), ['MoveTimes', 'VScissors5', 'Paper5', 'Stone10']);
  assert.equal(await tool.locator('p.out').textContent(), 'Stone came most: 10 of 20.');
  await p.locator('label.check', { hasText: /^Stone$/ }).click();
  await p.selectOption('#f-start', 't');                                     // the starting guess is the favourite
  await p.locator('label.check', { hasText: 'The row of boxes and the tally are kept on paper.' }).click();
  // part 2: the chart counts what came next
  await p.getByRole('button', { name: 'Next: Chart' }).click();
  const ch = Sps.nextChart(twenty);
  assert.deepEqual(await p.locator('table.next td').allTextContents(), ['s', 'p', 't'].flatMap((a) => ['s', 'p', 't'].map((b) => String(ch[a][b]))));
  assert.deepEqual(await p.locator('table.next td.hit').allTextContents(), ['4', '3']);
  let said = await tool.innerText();
  for (const s of ['After scissors, stone came most: 4 of 5.', 'After paper, stone came most: 3 of 4.', 'After stone, there is no clear answer: scissors and paper each came 4 times.']) assert.ok(said.includes(s), s + ' in ' + said);
  await p.selectOption('#f-chart-s', 't'); await p.selectOption('#f-chart-p', 't'); await p.selectOption('#f-chart-t', 's');
  // part 3: ten new throws
  await p.getByRole('button', { name: 'Next: Test' }).click();
  assert.equal(await p.locator('main p.out').textContent(), 'Fill in both scores to compare them.');
  await p.fill('#f-right', '6');
  assert.equal(await p.locator('main p.out').textContent(), 'Fill in both scores to compare them.');
  await p.fill('#f-right2', '4');                                           // the other way, on the same ten throws
  assert.equal(await p.locator('main p.out').textContent(), 'On the same ten throws: 6 of 10 with the chart, and 4 of 10 with the other way. With no chart, in Step 2, on other throws: 3 of 10.');
  const ten = 'tstpttstpt'.split('');
  await tap(tool, ten);
  const rule = { s: 't', p: 't', t: 's' };
  assert.deepEqual(await tool.locator('table tr').allTextContents(), ['Way of guessingRight', 'The child’s chart' + Sps.scoreChart(rule, 't', ten), 'The favourite' + Sps.scoreFavourite('t', ten), 'Same again' + Sps.scoreSame('t', ten)]);
  assert.deepEqual([Sps.scoreChart(rule, 't', ten), Sps.scoreFavourite('t', ten), Sps.scoreSame('t', ten)], [7, 6, 2]);
  // a starting guess that the child picked counts before the favourite: it is the first guess of all three ways
  await part(p, 'Tally'); await p.selectOption('#f-start', 'p'); await part(p, 'Test');
  assert.deepEqual(await tool.locator('table tr').allTextContents(), ['Way of guessingRight', 'The child’s chart' + Sps.scoreChart(rule, 'p', ten), 'The favourite' + Sps.scoreFavourite('p', ten), 'Same again' + Sps.scoreSame('p', ten)]);
  assert.deepEqual([Sps.scoreChart(rule, 'p', ten), Sps.scoreFavourite('p', ten), Sps.scoreSame('p', ten)], [6, 2, 1]);
  await part(p, 'Tally'); await p.selectOption('#f-start', 't'); await part(p, 'Test');
  said = await main();
  assert.ok(said.includes('A guess with nothing behind it would get about 3.') && said.includes('about one time in 5.'), said);
  // part 4
  await p.getByRole('button', { name: 'Next: Break' }).click();
  await p.fill('#f-brk-seen', '2'); await p.fill('#f-brk-seenSaid', 'She stopped throwing stone.');
  await p.locator('label.check', { hasText: 'The child asked the new partner' }).click();
  await p.fill('#f-brk-other', '4');
  await p.getByRole('link', { name: 'Next: The twist' }).click();
  // Step 5: the die
  assert.equal(await p.locator('main h2').textContent(), 'The twist');
  const first = p.locator('.card.do', { hasText: 'Tally 20 rolls' }), second = p.locator('.card.do', { hasText: 'Tally 20 more' });
  await first.getByRole('button', { name: 'No die? Roll one for me' }).click();
  assert.match(await first.locator('.seqbox > p.hint').textContent(), /^The die shows ([12]\. That is scissors|[34]\. That is paper|[56]\. That is stone)\.$/);
  assert.ok((await first.innerText()).includes('1 of 20'));
  await first.getByRole('button', { name: 'Roll the rest' }).click();
  assert.equal(await first.locator('.throws li').count(), 20);
  assert.match(await first.locator('p.out').textContent(), /^((Scissors|Paper|Stone) came most: \d+ of 20\.|No single favourite: (scissors|paper) and (paper|stone) each came \d+ times\.)$/);
  await p.fill('#f-die-right', '3');
  await tap(second, ['s', 'p']);
  await second.getByRole('button', { name: 'Roll the rest' }).click();
  assert.equal(await second.locator('.throws li').count(), 20);
  assert.match(await second.innerText(), /The “favourite” moved\.|Roll 20 more and look again\.|two moves tied for most\./);
  await p.fill('#f-die-said', 'The die keeps changing.');
  await p.getByRole('button', { name: 'Roll 3,000' }).click();
  const bars = await p.locator('.bar').allTextContents();
  assert.equal(bars.length, 3);
  const nums = bars.map((b) => Number(b.replace(/[^\d]/g, '')));
  assert.equal(nums.reduce((a, b) => a + b, 0), 3000);
  assert.ok(nums.every((n) => n > 850 && n < 1150), 'a fair die gives about a thousand each: ' + nums);
  // Step 6 and the record
  await p.click('.steps a[href="#explain"]');
  await p.fill('#f-say-know', 'I know she likes stone because I counted 10.');
  await p.fill('#f-say-guess', 'I was only guessing with the die.');
  await p.fill('#f-say-to', 'My buddy.');
  await p.fill('#f-say-next', 'A chart for my brother.');
  const rec = await H.record(t);
  for (const s of ['SCISSORS PAPER STONE. WHAT WE KEPT', 'The partner is: A classmate', 'The child asked first: yes', 'Right guesses with no chart, out of 10: 3', 'Will counting first help: Yes', 'The made-up partner’s next throw, as guessed: paper', 'The way to try first: What comes next',
    'The 20 throws: St Sc St Pa St Sc St St Pa Sc St Pa St Sc St Pa St St Sc Pa', 'Counted by the page: scissors 5, paper 5, stone 10.', 'The favourite, as the child found it: stone', 'The child’s starting guess: stone', 'The child’s chart: after scissors guess stone, after paper guess stone, after stone guess scissors.',
    'Right guesses with the chart, out of 10: 6', 'Right guesses with the other way, on the same ten throws, out of 10: 4', 'The test throws: St Sc St Pa St St Sc St Pa St', 'After the partner saw the chart, right guesses out of 10: 2', 'The child asked the new partner first: yes', 'Right guesses against the die, out of 10: 3', 'What the die did, in the child’s words: The die keeps changing.',
    'I was only guessing when: I was only guessing with the die.', 'What the child wants to find out or make next: A chart for my brother.', 'On paper: the tally yes, the chart not yet, the die’s tallies not yet.']) assert.ok(rec.includes(s), 'record has: ' + s);
  assert.match(rec, /First 20 rolls: ((Sc|Pa|St) ){19}(Sc|Pa|St)\n/);
  const done = await p.locator('main li.done').allTextContents();
  assert.equal(done.length, 8, (await p.locator('main li.todo').allTextContents()).join(' | '));
  // the work survives a reload
  await p.waitForTimeout(500);
  const store = await p.evaluate((k) => localStorage.getItem(k), KEY);
  await p.reload();
  await p.click('.steps a[href="#build-and-break"]');
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '4Break');
  await part(p, 'Tally');
  assert.equal(await tool.locator('.throws li').count(), 20);
  await t.m.context().addInitScript(([k, s]) => { if (!localStorage.getItem(k)) localStorage.setItem(k, s); }, [KEY, store]);
  await H.everyView(t, { 'build-and-break': ['Tally', 'Chart', 'Test', 'Break'] });
  await go(t.m, 'twist');
  await t.m.getByRole('button', { name: 'Roll 300', exact: true }).click();
  assert.ok(await t.m.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth <= 1), 'the die view fits a phone');
  await H.saveFile(t, 'scissors-paper-stone-what-we-kept.txt');
  await H.clear(t, 'Scissors paper stone');
  await go(p, 'build-and-break');
  assert.ok((await tool.innerText()).includes('Nothing tapped in yet.'));
  await H.done(t);
})().catch(H.fail);
