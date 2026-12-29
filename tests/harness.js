// What every mission's browser test shares: a computer and a phone, and the checks that every page must pass.
const { chromium, devices } = require('playwright');
const assert = require('assert');
const { start } = require('./serve.js');
const VIEWS = ['start', 'meet', 'think-first', 'three-ways', 'build-and-break', 'twist', 'explain', 'evidence', 'mentor'];
exports.assert = assert;
exports.VIEWS = VIEWS;
exports.launch = async (name) => {
  const { server, base } = await start();
  const url = base + (name ? name + '/' : '');
  const b = await chromium.launch();
  const errors = [];
  const ctx = await b.newContext({ viewport: { width: 1180, height: 900 }, deviceScaleFactor: 1, acceptDownloads: true });
  const p = await ctx.newPage();
  // Any error counts, and so does anything the page's own security policy refuses.
  p.on('pageerror', (e) => errors.push('pageerror: ' + e.message));
  p.on('console', (m) => { if (m.type() === 'error') errors.push('console: ' + m.text()); });
  p.on('requestfailed', (r) => errors.push('request failed: ' + r.url()));
  p.on('request', (r) => { if (!r.url().startsWith(base) && !r.url().startsWith('data:') && !r.url().startsWith('blob:')) errors.push('asked another site: ' + r.url()); });
  await p.goto(url);
  const phone = await b.newContext({ ...devices['Pixel 7'] });
  const m = await phone.newPage();
  m.on('pageerror', (e) => errors.push('phone pageerror: ' + e.message));
  const go = async (page, v) => { await page.evaluate((x) => { location.hash = x; }, v); await page.waitForTimeout(70); };
  const part = (page, name) => page.locator('.part', { hasText: name }).click();
  return { b, p, m, errors, url, base, server, go, part };
};
// Every picture on the page has loaded. A page with none passes.
exports.pictures = (page) => page.evaluate(async () => { const all = [...document.images]; await Promise.all(all.map((i) => i.decode().catch(() => {}))); return all.every((i) => i.naturalWidth > 0); });
// Every view shows a heading, has no em or en dash, and fits a phone. Parts of a long step are checked one by one.
exports.everyView = async (t, parts = {}) => {
  const { p, m, go, url } = t;
  for (const v of VIEWS) {
    await go(p, v);
    const head = await p.locator('main h1, main h2').first().textContent();
    assert.ok(head && head.length > 2, 'heading on ' + v);
    // the page says which view it shows, because each kind of block takes its shape from that
    assert.equal(await p.locator('main').getAttribute('data-view'), v, 'main names the view ' + v);
    assert.ok(await exports.pictures(p), 'every picture loaded on ' + v);
    for (const name of parts[v] || [null]) {
      if (name) { await t.part(p, name); await p.waitForTimeout(60); }
      const text = await p.locator('body').innerText();
      const where = v + (name ? ' / ' + name : '');
      assert.ok(!/[\u2014\u2013]/.test(text), 'no dashes on ' + where);
      assert.ok(!/undefined|\bNaN\b|\[object/.test(text), 'no stray values on ' + where + ': ' + (text.match(/.{0,40}(undefined|NaN|\[object).{0,40}/) || [''])[0]);
      assert.ok(!/\bGrades?\s\d/.test(text.replace(/Grade \d+ outcome/g, '')), 'says Stage, not Grade, on ' + where + ': ' + (text.match(/.{0,40}\bGrades?\s\d.{0,40}/) || [''])[0]);
    }
  }
  await m.goto(url);
  for (const v of VIEWS) {
    await go(m, v);
    for (const name of parts[v] || [null]) {
      if (name) { await t.part(m, name); await m.waitForTimeout(60); }
      const wide = await m.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
      assert.ok(wide <= 1, 'sideways scroll on phone view ' + v + (name ? ' / ' + name : '') + ': ' + wide);
    }
  }
  await go(p, 'meet');
  assert.equal(await p.locator('.steps .nm:visible').count(), 6);
  assert.ok(await p.evaluate(() => { const o = document.querySelector('.steps ol'); return o.scrollWidth <= o.clientWidth + 1; }), 'step bar fits on a wide screen');
  await go(m, 'meet');
  assert.equal(await m.locator('.steps .nm:visible').count(), 1);
  // the page's fonts come from this site and are in use
  assert.ok(await p.evaluate(async () => { await document.fonts.ready; return document.fonts.check('600 20px "Bricolage Grotesque"') && document.fonts.check('400 18px "Source Sans 3"'); }), 'the site’s own fonts loaded');
};
exports.record = async (t) => { await t.go(t.p, 'evidence'); const rec = await t.p.inputValue('#record'); assert.ok(!/[\u2014\u2013]/.test(rec), 'no dashes in record'); assert.ok(!/undefined|\bNaN\b|\[object/.test(rec), 'no stray values in record: ' + (rec.match(/.{0,40}(undefined|NaN|\[object).{0,40}/) || [''])[0]); return rec; };
// The evidence can be saved as a file, and the file holds the record.
exports.saveFile = async (t, name) => {
  await t.go(t.p, 'evidence');
  const [dl] = await Promise.all([t.p.waitForEvent('download'), t.p.getByRole('button', { name: /as a file$/ }).click()]);
  assert.equal(dl.suggestedFilename(), name);
  const fs = require('fs');
  const body = fs.readFileSync(await dl.path(), 'utf8');
  assert.equal(body, await t.p.inputValue('#record'));
  return body;
};
exports.clear = async (t, title) => {
  await t.go(t.p, 'evidence');
  await t.p.getByRole('button', { name: /^Clear / }).click();
  await t.p.locator('button', { hasText: 'Press again to clear' }).click();
  assert.equal(await t.p.locator('h1').textContent(), title);
};
exports.done = async (t) => { assert.deepEqual(t.errors, []); console.log('all checks passed'); await t.b.close(); t.server.close(); };
exports.fail = (e) => { console.error('FAILED:', e.message); process.exit(1); };
