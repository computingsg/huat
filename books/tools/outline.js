// Reads each mission as the site builds it, and writes what its page says to books/gen/<mission>.json.
// The books take their shared words and numbers from those files. So a sentence that the site and a book share
// is written once, in the mission's mission.js, and a number that a book prints is worked out once, by its logic.js.
//
//   node books/tools/outline.js            write the files
//   node books/tools/outline.js --check    change nothing, and fail if a file is out of date
//
// It needs Playwright, as the browser tests do. Building the books does not: it reads the files written here.
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');
const { start } = require('../../tests/serve.js');

const ROOT = path.resolve(__dirname, '..', '..');
const GEN = path.join(ROOT, 'books', 'gen');
const VIEWS = ['start', 'meet', 'think-first', 'three-ways', 'build-and-break', 'twist', 'explain', 'evidence', 'mentor'];
const missions = () => fs.readdirSync(ROOT).filter((d) => fs.existsSync(path.join(ROOT, d, 'mission.js'))).sort();

// Runs in the page. It turns what is on the page into plain blocks: headings, paragraphs, lists, tables, cards and answer spaces.
// A part that only works on a screen, such as a row of buttons, is named as a tool and its words are left out.
const read = () => {
  const clean = (s) => s.replace(/\s+/g, ' ');
  const cls = (e) => (e.getAttribute && e.getAttribute('class')) || '';
  const has = (e, c) => cls(e).split(/\s+/).includes(c);
  const hidden = (e) => e.hasAttribute('hidden') || e.getAttribute('aria-hidden') === 'true';
  // The words of one line, kept in runs so that bold, links and small drawings survive.
  const runs = (el) => {
    const out = [];
    const push = (r) => {
      const last = out[out.length - 1];
      if (r.s !== undefined && last && last.s !== undefined && !!last.b === !!r.b && !!last.i === !!r.i && !!last.c === !!r.c && last.a === r.a) last.s += r.s;
      else out.push(r);
    };
    const walk = (n, f) => {
      if (n.nodeType === 3) { if (n.nodeValue) push({ s: clean(n.nodeValue), ...f }); return; }
      if (n.nodeType !== 1 || hidden(n)) return;
      const tag = n.tagName.toLowerCase();
      if (tag === 'svg' || tag === 'input' || tag === 'select' || tag === 'textarea' || tag === 'button') return;
      if (n.getAttribute('role') === 'img') { out.push({ img: n.getAttribute('aria-label') || '', k: cls(n) }); return; }
      if (tag === 'img') { if (n.getAttribute('alt')) out.push({ img: n.getAttribute('alt'), k: cls(n) }); return; }
      if (tag === 'br') { push({ s: ' ', ...f }); return; }
      const g = { ...f };
      if (tag === 'b' || tag === 'strong') g.b = 1;
      if (tag === 'i' || tag === 'em') g.i = 1;
      if (tag === 'code') g.c = 1;
      if (tag === 'a' && /^https?:/.test(n.getAttribute('href') || '')) g.a = n.getAttribute('href');
      n.childNodes.forEach((k) => walk(k, g));
    };
    el.childNodes.forEach((k) => walk(k, {}));
    // trim the two ends, and drop what is empty
    while (out.length && out[0].s !== undefined && !out[0].s.trim()) out.shift();
    while (out.length && out[out.length - 1].s !== undefined && !out[out.length - 1].s.trim()) out.pop();
    if (out.length && out[0].s !== undefined) out[0].s = out[0].s.replace(/^\s+/, '');
    if (out.length && out[out.length - 1].s !== undefined) out[out.length - 1].s = out[out.length - 1].s.replace(/\s+$/, '');
    return out;
  };
  const words = (el) => runs(el).map((r) => (r.s !== undefined ? r.s : r.img)).join('').trim();
  const BLOCKY = 'p,ul,ol,table,section,div,h1,h2,h3,h4,pre,fieldset,details';
  const cell = (c) => ({ ...(c.tagName === 'TH' ? { h: 1 } : {}), ...(cls(c) ? { k: cls(c) } : {}), x: runs(c) });
  const table = (t) => ({ t: 'table', ...(cls(t) ? { k: cls(t) } : {}), rows: [...t.querySelectorAll('tr')].map((tr) => [...tr.children].map(cell)) });
  const field = (e) => {
    const label = e.querySelector('label');
    const hint = e.querySelector('p.hint');
    const sel = e.querySelector('select');
    const box = e.querySelector('textarea, input');
    if (sel) return { t: 'pick', label: runs(label), options: [...sel.options].filter((o) => o.value).map((o) => clean(o.textContent)), id: sel.id };
    if (!box) return null;
    return { t: 'field', label: runs(label), ...(hint ? { hint: words(hint) } : {}), kind: box.tagName === 'TEXTAREA' ? 'lines' : box.type === 'number' ? 'number' : 'line', ...(box.tagName === 'TEXTAREA' ? { rows: Number(box.getAttribute('rows')) || 3 } : {}), ...(box.getAttribute('max') ? { max: Number(box.getAttribute('max')) } : {}), id: box.id };
  };
  const blocks = (parent) => {
    const out = [];
    for (const e of parent.children) {
      if (hidden(e)) continue;
      const tag = e.tagName.toLowerCase();
      const k = cls(e);
      if (has(e, 'nextrow') || has(e, 'disc') || tag === 'svg' || tag === 'img' || tag === 'canvas') continue;
      if (e.hasAttribute('aria-live')) { out.push({ t: 'tool', k: 'live' }); continue; }
      if (has(e, 'seqbox') || has(e, 'keys') || has(e, 'parts') || tag === 'form' || (tag === 'textarea' && has(e, 'record'))) { out.push({ t: 'tool', k: k || tag }); continue; }
      if (has(e, 'stephead')) { const eb = e.querySelector('.eyebrow'); out.push({ t: 'stephead', ...(eb ? { eyebrow: words(eb) } : {}), title: words(e.querySelector('h2')) }); continue; }
      if (has(e, 'hero')) {
        out.push({ t: 'hero', eyebrow: words(e.querySelector('.eyebrow')), where: (e.querySelector('.where') || {}).textContent || '', title: words(e.querySelector('h1')), lede: words(e.querySelector('.lede')), meta: [...e.querySelectorAll('.meta li')].map((li) => ({ s: words(li), ...(has(li, 'chip') ? { area: 1 } : {}) })) });
        continue;
      }
      if (/^h[1-4]$/.test(tag)) { out.push({ t: 'h', n: Number(tag[1]), x: runs(e) }); continue; }
      if (tag === 'p') { const x = runs(e); if (x.length) out.push({ t: 'p', ...(k ? { k } : {}), x }); else if (has(e, 'hint') || has(e, 'out')) out.push({ t: 'tool', k: 'said' }); continue; }
      if (tag === 'pre') { out.push({ t: 'pre', s: e.textContent }); continue; }
      if (tag === 'ul' || tag === 'ol') {
        if (has(e, 'throws')) { out.push({ t: 'throws', label: e.getAttribute('aria-label') || '', m: [...e.children].map((li) => { const g = li.querySelector('[role="img"]'); return g ? g.getAttribute('aria-label') : words(li); }) }); continue; }
        if (has(e, 'path')) { out.push({ t: 'path', items: [...e.children].map((li) => ({ n: words(li.querySelector('b')), name: words(li.querySelector('strong')), line: clean([...li.querySelector('span').childNodes].filter((n) => n.nodeType === 3).map((n) => n.nodeValue).join('')).trim() })) }); continue; }
        if (has(e, 'marks')) { out.push({ t: 'marks', items: [...e.children].map((li) => words(li).replace(/^(Done|Not yet): /, '')) }); continue; }
        if (has(e, 'seq')) { out.push({ t: 'tool', k: 'seq' }); continue; }
        out.push({ t: tag, ...(k ? { k } : {}), i: [...e.children].map((li) => (li.querySelector(BLOCKY) ? { b: blocks(li) } : { x: runs(li) })) });
        continue;
      }
      if (tag === 'table') { out.push(table(e)); continue; }
      if (has(e, 'tablewrap') && e.querySelector('table')) { out.push(table(e.querySelector('table'))); continue; }
      if (has(e, 'field')) { const f = field(e); if (f) out.push(f); continue; }
      if (tag === 'label' && has(e, 'check')) { const box = e.querySelector('input'); out.push({ t: 'tick', x: runs(e.querySelector('span') || e), id: box ? box.id : '' }); continue; }
      if (tag === 'fieldset') { const first = e.querySelector('input'); out.push({ t: 'radios', legend: runs(e.querySelector('legend')), options: [...e.querySelectorAll('label.check span')].map(runs), id: first ? first.name : '' }); continue; }
      if (tag === 'button') { out.push({ t: 'tool', k: 'button', s: clean(e.textContent).trim() }); continue; }
      if (tag === 'details') { const s = e.querySelector('summary'); const rest = document.createElement('div'); [...e.children].filter((c) => c !== s).forEach((c) => rest.append(c.cloneNode(true))); out.push({ t: 'details', summary: s ? runs(s) : [], b: blocks(rest) }); continue; }
      if (tag === 'section' && has(e, 'card')) {
        const kind = has(e, 'do') ? 'do' : has(e, 'tool') ? 'tool' : '';
        const head = e.querySelector(':scope > h3');
        out.push({ t: 'card', ...(kind ? { k: kind } : {}), title: head ? words(head) : '', b: blocks(e) });
        continue;
      }
      if (tag === 'div' || tag === 'section' || tag === 'header' || tag === 'article') {
        const inner = blocks(e);
        if (inner.length) out.push({ t: 'box', ...(k ? { k } : {}), b: inner });
        else { const x = runs(e); if (x.length) out.push({ t: 'p', ...(k ? { k } : {}), x }); }
        continue;
      }
      const x = runs(e);
      if (x.length) out.push({ t: 'p', k: tag, x });
    }
    return out;
  };
  const main = document.getElementById('main');
  const partButtons = [...main.querySelectorAll('.parts .part')];
  return { blocks: blocks(main), parts: partButtons.map((b) => clean([...b.childNodes].filter((n) => n.nodeType === 3).map((n) => n.nodeValue).join('')).trim()) };
};

const one = async (browser, base, name) => {
  const ctx = await browser.newContext({ viewport: { width: 1180, height: 900 } });
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(e.message));
  await page.goto(base + name + '/');
  const outlineFile = path.join(ROOT, name, 'book.outline.js');
  const before = (fs.existsSync(outlineFile) ? require(outlineFile).before : null) || {};
  const views = {};
  for (const v of VIEWS) {
    await page.evaluate((x) => { location.hash = x; }, v);
    await page.waitForTimeout(80);
    const got = await page.evaluate(read);
    if (!got.parts.length) { views[v] = got.blocks; continue; }
    // A long step shows one part at a time. Read each part, and keep what the step says above them once.
    const lead = got.blocks.filter((b) => !(b.t === 'box' && /\bwide\b/.test(b.k || '')) && !(b.t === 'tool' && /\bparts\b/.test(b.k || '')));
    const parts = [];
    for (const label of got.parts) {
      // A part can stay closed until an earlier part has been used. The mission says what to press first, in book.outline.js.
      for (const step of before[v + '/' + label] || []) {
        await page.locator('.part', { hasText: step.part }).click();
        await page.waitForTimeout(80);
        await page.getByRole('button', { name: step.button, exact: true }).click();
        await page.waitForTimeout(80);
      }
      await page.locator('.part', { hasText: label }).click();
      await page.waitForTimeout(80);
      const again = await page.evaluate(read);
      const body = again.blocks.find((b) => b.t === 'box' && /\bwide\b/.test(b.k || ''));
      parts.push({ name: label, b: body ? body.b : [] });
    }
    views[v] = [...lead, { t: 'parts', parts }];
  }
  const circle = Number(await page.evaluate(() => document.body.getAttribute('data-circle'))) || 0;
  await ctx.close();
  if (errors.length) throw new Error(name + ': the page reported ' + errors.join('; '));
  // The numbers that the book pages print. Each mission may give them in book.facts.js, worked out by its own logic.js.
  const factsFile = path.join(ROOT, name, 'book.facts.js');
  const facts = fs.existsSync(factsFile) ? require(factsFile) : {};
  return { mission: name, circle, address: 'https://computing.sg/huat/' + name + '/', facts, views };
};

(async () => {
  const check = process.argv.includes('--check');
  const { server, base } = await start();
  const browser = await chromium.launch();
  let stale = 0;
  try {
    for (const name of missions()) {
      const text = JSON.stringify(await one(browser, base, name), null, 1) + '\n';
      const file = path.join(GEN, name + '.json');
      const old = fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '';
      if (old === text) continue;
      if (check) { stale += 1; console.error('Out of date: books/gen/' + name + '.json'); } else { fs.mkdirSync(GEN, { recursive: true }); fs.writeFileSync(file, text); console.log('Wrote books/gen/' + name + '.json'); }
    }
  } finally { await browser.close(); server.close(); }
  if (stale) { console.error('Run: node books/tools/outline.js'); process.exit(1); }
  console.log(check ? 'The books’ copies of the mission pages are up to date.' : 'Done.');
})().catch((e) => { console.error('FAILED:', e.message); process.exit(1); });
