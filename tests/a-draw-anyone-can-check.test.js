// Drives the Stage 9 page in a real browser: the chances, the practice draw, the random numbers, the cheats and the record.
const H = require('./harness.js');
const Draw = require('../a-draw-anyone-can-check/logic.js');
const assert = H.assert;
(async () => {
  const t = await H.launch('a-draw-anyone-can-check');
  const { p, go, part } = t;
  assert.equal(await p.locator('h1').textContent(), 'A draw anyone can check');
  assert.equal(await p.locator('.path a').count(), 6);
  // Step 1: a learner’s own draw decides something small, and never a place on a trip or where someone stays
  await p.click('.steps a[href="#meet"]');
  const own = await p.locator('section.card', { hasText: 'A draw of your own' }).textContent();
  assert.ok(own.includes('Keep it small: the order of presentations') && own.includes('is for the adults in charge.'), own);
  assert.ok(!own.includes('who gets the five places on a trip'), 'trip places are not offered as a draw to run');
  // Step 2
  await p.click('.steps a[href="#think-first"]');
  await p.fill('#f-first-one', '22 in 41');
  await p.fill('#f-first-guess', '5000');
  assert.match(await p.locator('main .hint').last().textContent(), /First written on/);
  // Step 4: chances
  await p.click('.steps a[href="#build-and-break"]');
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '1Chances');
  assert.match(await p.locator('.out').nth(0).textContent(), /One entry gets a place: 22 in 41, which is 53\.7%\..*both get places: 28\.2%\. At least one of the two does: 79\.1%\./);
  await p.getByRole('button', { name: 'Run the ballot 10,000 times' }).click();
  const sim = await p.locator('.out').nth(1).textContent();
  const got = sim.match(/Entry 1 got a place in ([\d,]+) of 10,000 ballots/);
  assert.ok(got, sim);
  const n1 = Number(got[1].replace(/,/g, ''));
  assert.ok(n1 > 5100 && n1 < 5630, 'simulated count near 5,366: ' + n1);
  assert.match(sim, /In Step 2 you predicted 5000\./);
  await p.fill('#f-sim-n', '3'); await p.fill('#f-sim-k', '9');
  assert.match(await p.locator('.out').nth(0).textContent(), /no more places than entries/);
  await p.fill('#f-sim-n', '41'); await p.fill('#f-sim-k', '22');
  await p.fill('#f-real-places', '10'); await p.fill('#f-real-applicants', '12');
  assert.match(await p.locator('.out').nth(2).textContent(), /10 chances in 12, which is 83\.3%/);
  // Step 4: the practice draw
  await p.getByRole('button', { name: 'Next: Draw' }).click();
  assert.match(await p.locator('.card.tool .hint').first().textContent(), /Use entry numbers/);
  await p.getByRole('button', { name: 'Reveal the secret and draw' }).click();
  assert.match(await p.locator('p.flag').first().textContent(), /Publish first/);
  await p.getByRole('button', { name: 'Fill in the sample values' }).click();
  assert.equal(await p.inputValue('#f-draw-secret'), 'teh-tarik-0915');
  assert.equal(await p.inputValue('#f-draw-pub'), '463251');
  const S = Draw.SAMPLE, mine = Draw.run(Draw.cleanList(S.list).entries, S.secret, S.pub);
  await p.getByRole('button', { name: 'Publish the two fingerprints' }).click();
  const pub = await p.locator('.card.tool .out').first().textContent();
  assert.ok(pub.includes('Published on') && pub.includes(mine.listPrint) && pub.includes(mine.commitment), pub);
  await p.getByRole('button', { name: 'Reveal the secret and draw' }).click();
  assert.equal(await p.locator('p.big').textContent(), 'The first 5 win: E09, E02, E06, E03, E08.');
  assert.equal(await p.locator('p.fine').textContent(), 'The list and the secret match what was published.');
  assert.equal(await p.locator('tr.win').count(), 5);
  assert.equal(await p.locator('tr.win').first().textContent(), '1E09' + mine.order[0].score.slice(0, 10));
  assert.ok((await p.locator('main').textContent()).includes('these five winners: E09, E02, E06, E03, E08.'));
  // a changed list and a changed secret are both caught
  await p.fill('#f-draw-list', S.list + '\nE13');
  assert.match(await p.locator('.card.tool p.hint').nth(1).textContent(), /13 entries\./);
  await p.getByRole('button', { name: 'Reveal the secret and draw' }).click();
  assert.equal(await p.locator('p.flag').nth(1).textContent(), 'The list is not the list that was published. This draw does not count.');
  await p.fill('#f-draw-list', 'E12\nE11\n E10\nE09\nE08\nE07\n\nE06\nE05\nE04\nE03\nE02\nE01');
  await p.fill('#f-draw-secret', 'another');
  await p.getByRole('button', { name: 'Reveal the secret and draw' }).click();
  assert.equal(await p.locator('p.flag').nth(1).textContent(), 'The secret does not match the commitment that was published. This draw does not count.');
  await p.fill('#f-draw-secret', S.secret);
  await p.fill('#f-draw-pub', '');
  await p.getByRole('button', { name: 'Reveal the secret and draw' }).click();
  assert.match(await p.locator('p.note.warn').textContent(), /No public number was added/);
  await p.fill('#f-draw-list', 'E01\nE01\nE02');
  assert.match(await p.locator('.card.tool span.flag').textContent(), /Entered more than once: E01\./);
  // a new draw, then checking someone else's draw from its published fingerprints
  await p.getByRole('button', { name: 'Start a new draw' }).click();
  await p.locator('button', { hasText: 'Press again' }).click();
  assert.equal(await p.inputValue('#f-draw-secret'), '');
  assert.equal(await p.locator('.card.tool .out').first().textContent(), 'Nothing is published yet.');
  await p.getByRole('button', { name: 'Make a secret for me' }).click();
  assert.match(await p.inputValue('#f-draw-secret'), /^[0-9a-f]{32}$/);
  await p.getByRole('button', { name: 'Fill in the sample values' }).click();
  await p.locator('summary', { hasText: 'Checking a draw' }).click();
  await p.fill('#f-draw-claimList', mine.listPrint.toUpperCase());
  await p.fill('#f-draw-claimCommit', mine.commitment);
  await p.getByRole('button', { name: 'Reveal the secret and draw' }).click();
  assert.equal(await p.locator('p.big').textContent(), 'The first 5 win: E09, E02, E06, E03, E08.');
  await p.fill('#f-draw-claimCommit', mine.commitment.replace(/^./, (c) => (c === '0' ? '1' : '0')));
  await p.getByRole('button', { name: 'Reveal the secret and draw' }).click();
  assert.match(await p.locator('p.flag').nth(1).textContent(), /secret does not match/);
  await p.fill('#f-draw-claimCommit', '');
  await p.getByRole('button', { name: 'Publish the two fingerprints' }).click();
  await p.getByRole('button', { name: 'Reveal the secret and draw' }).click();
  await p.selectOption('#f-own-same', 'yes');
  // Step 4: random numbers
  await p.getByRole('button', { name: 'Next: Randomness' }).click();
  for (let i = 0; i < 20; i++) await p.locator('.key', { hasText: '7' }).first().click();
  assert.match(await p.locator('.seqbox .hint').textContent(), /20 of 60/);
  let rows = await p.locator('main table tr').allTextContents();
  assert.match(rows[1], /A person2019 \(fair: about 2\)0 \(fair: about 3\)19 of 19 \(luck: about \d+\)/);
  assert.ok(rows[2].startsWith('A program60'), rows[2]);
  assert.match(rows[3], /A quantum device0Needs 20 digits/);
  assert.equal((await p.locator('.card.tool .out').first().textContent()).replace(/ /g, ''), Draw.programDigits(2027, 60).join(''));
  await p.fill('#f-rand-seed', '5');
  assert.equal((await p.locator('.card.tool .out').first().textContent()).replace(/ /g, ''), Draw.programDigits(5, 60).join(''));
  await p.fill('#f-rand-quantum', '3fa9c1d07b25e8846a0f1c9d3b7e5a2048c6f1e9d7b3a5c0182f4e6a8c0b2d4f6');
  rows = await p.locator('main table tr').allTextContents();
  assert.ok(/^A quantum device\d\d\d/.test(rows[3].replace(/ /g, '')) || /^A quantum device\d\d/.test(rows[3]), rows[3]);
  await p.getByRole('button', { name: 'Undo the last one' }).click();
  assert.match(await p.locator('.seqbox .hint').textContent(), /19 of 60/);
  await p.locator('.key', { hasText: '3' }).first().click();
  await p.fill('#f-rand-why', 'Dice in public, because nobody can choose them.');
  // Step 4: cheats
  await p.getByRole('button', { name: 'Next: Break' }).click();
  await p.selectOption('#f-attack-fav', 'E03');
  await p.getByRole('button', { name: 'Find a secret that puts this entry first' }).click();
  const e12 = Draw.cleanList(S.list).entries, rig = Draw.rig(e12, 'E03');
  assert.match(await p.locator('.card.tool .out').nth(0).textContent(), new RegExp(`Secret number ${rig.tries} puts E03 first\\.`));
  await p.fill('#f-attack-pub', '55');
  assert.equal(await p.locator('.card.tool .out').nth(1).textContent(), `With the public number 55, the same secret puts E03 in place ${Draw.placeOf(e12, rig.secret, '55', 'E03')} of 12.`);
  await p.getByRole('button', { name: /Run each on A, B, C/ }).click();
  assert.equal(await p.locator('.bar').count(), 12);
  const counts = (await p.locator('.bar span:last-child').allTextContents()).map((x) => Number(x.replace(/,/g, '')));
  assert.equal(counts.slice(0, 6).reduce((a, b) => a + b, 0), 60000);
  assert.ok(Math.max(...counts.slice(0, 6)) - Math.min(...counts.slice(0, 6)) > 1500, 'shuffle A is uneven: ' + counts.slice(0, 6));
  assert.ok(Math.max(...counts.slice(6)) - Math.min(...counts.slice(6)) < 700, 'shuffle B is even: ' + counts.slice(6));
  await p.getByRole('button', { name: 'Add an entry' }).click();
  assert.equal(await p.locator('#f-log-1-ask').count(), 1);
  await p.getByRole('link', { name: 'Next: The twist' }).click();
  assert.equal(await p.locator('main h2').textContent(), 'The twist');
  // Step 6
  await p.click('.steps a[href="#explain"]');
  await p.fill('#f-parents-text', 'Here is how to check the draw yourself.');
  assert.match(await p.locator('.card.do .hint').first().textContent(), /8 words\. Aim for under 250\./);
  await p.fill('#f-run-checker', 'T.W.');
  // the record
  const rec = await H.record(t);
  for (const s of ['A DRAW ANYONE CAN CHECK. MY EVIDENCE', 'One family’s chance: 22 in 41', 'Chances: 22 places among 41 entries. Exact 53.7%.', 'A real school: (nothing yet), phase ?, 10 places in the ballot, 12 applicants in it.',
    'Commitment ' + mine.commitment, 'Winners: E09, E02, E06, E03, E08.', 'Secret revealed: teh-tarik-0915. Public number: 463251.', 'My own program agrees with the page: Yes, the same five winners.',
    'A person: 20 digits, ', `Rigged with no public number: secret number ${rig.tries} put E03 first.`, 'Shuffle A, per order: ', 'For parents (8 words):', 'Checked by: T.W.']) assert.ok(rec.includes(s), 'record has: ' + s);
  const done = await p.locator('main li.done').allTextContents();
  assert.ok(done.includes('Done: The practice draw, published and revealed') && done.includes('Done: Two ways to cheat, tried') && done.includes('Done: Three sources of random numbers, compared'), done.join(' | '));
  // saved work survives a reload
  await p.waitForTimeout(500);
  await p.reload();
  await p.click('.steps a[href="#build-and-break"]');
  assert.equal(await p.locator('.part[aria-pressed="true"]').textContent(), '4Break');
  assert.equal(await p.locator('.bar').count(), 12);
  await part(p, 'Draw');
  assert.equal(await p.locator('p.big').textContent(), 'The first 5 win: E09, E02, E06, E03, E08.');
  await H.everyView(t, { 'build-and-break': ['Chances', 'Draw', 'Randomness', 'Break'] });
  await H.saveFile(t, 'a-draw-anyone-can-check-evidence.txt');
  await H.clear(t, 'A draw anyone can check');
  await p.click('.steps a[href="#build-and-break"]');
  await part(p, 'Draw');
  assert.equal(await p.inputValue('#f-draw-secret'), '');
  await H.done(t);
})().catch(H.fail);
