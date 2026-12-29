// The front page: every mission that exists has a card in its circle's band, every card opens its mission, and nothing is asked of another site.
const H = require('./harness.js');
const fs = require('fs');
const path = require('path');
const assert = H.assert;
(async () => {
  const t = await H.launch('');
  const { p, m } = t;
  assert.equal(await p.locator('h1').textContent(), 'Missions');
  const built = fs.readdirSync(path.join(__dirname, '..')).filter((d) => fs.existsSync(path.join(__dirname, '..', d, 'mission.js')));
  const cards = await p.locator('.cards a').evaluateAll((as) => as.map((a) => [a.getAttribute('href'), a.querySelector('strong').textContent, a.querySelector('.stage').textContent]));
  assert.equal(cards.length, built.length, 'one card for each mission that exists');
  const stages = cards.map((c) => Number(c[2].match(/^Stage (\d+) · usually about age \d+ · about \d+ hours$/)[1]));
  assert.deepEqual(stages, [...stages].sort((a, b) => a - b), 'cards are in stage order');
  const text = await p.locator('body').innerText();
  assert.ok(!/[\u2014\u2013]/.test(text), 'no dashes');
  assert.ok(!/\bGrades?\s\d/.test(text), 'says Stage, not Grade');
  assert.equal(await p.locator('.steplist li').count(), 6);
  // one band for each circle that has a mission, and every card names two or more areas
  const circles = new Set(stages.map((s) => Math.ceil(s / 2)));
  assert.equal(await p.locator('.band').count(), circles.size, 'one band for each circle that has a mission');
  assert.equal(await p.locator('.band .who img').count(), circles.size, 'Mebi is on every band');
  assert.ok((await p.locator('.cards a').evaluateAll((as) => as.map((a) => a.querySelectorAll('.chip').length))).every((n) => n >= 2), 'every card names two or more areas');
  // Mebi's four tails, each with its words
  assert.deepEqual(await p.locator('.tails strong').allTextContents(), ['Think first', 'Not yet', 'Done', 'Explain and pass on']);
  assert.equal(await p.locator('.tails img').count(), 4);
  assert.ok(await p.locator('img').count() > 0 && await H.pictures(p), 'every picture loaded');
  assert.ok(await p.evaluate(async () => { await document.fonts.ready; return document.fonts.check('600 20px "Bricolage Grotesque"') && document.fonts.check('400 18px "Source Sans 3"'); }), 'the site’s own fonts loaded');
  for (const [href, title, stage] of cards) {
    await p.goto(t.base);
    await p.locator(`.cards a[href="${href}"]`).click();
    await p.waitForSelector('main h1');
    assert.equal(await p.locator('main h1').textContent(), title);
    assert.equal(await p.locator('main .eyebrow').first().textContent(), stage.split(' · ')[0] + ' mission');
    assert.equal(await p.title(), `${title} · ${stage.split(' · ')[0]} mission`);
    await p.locator('footer a', { hasText: 'All missions' }).click();
    await p.waitForSelector('.cards');
  }
  await m.goto(t.base);
  assert.ok(await m.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth) <= 1, 'no sideways scroll on a phone');
  await H.done(t);
})().catch(H.fail);
