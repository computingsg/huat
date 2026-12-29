'use strict';
// What every mission page shares: saved work, small builders, fields, the step bar, the evidence page and moving between views.
// A mission file calls Kit.make(config), writes its views with the helpers it gets back, and calls K.start(views).
// The colours, the icons and the mascot follow the colour code in look.js. tools/pages.py puts the circle on <body>.
const Kit = (() => {
  const HERE = (document.currentScript && document.currentScript.src) || '';
  const LOOK = typeof Look === 'undefined' ? { circles: [], areas: {}, steps: {}, icons: {} } : Look;
  const CIRCLE_NO = Number(document.body.getAttribute('data-circle')) || 0;
  const CIRCLE = LOOK.circles[CIRCLE_NO - 1] || null;
  const G0 = 'https://computing.sg/bettercomputing/g0/#';
  const CT = 'https://computing.sg/ctsg/#';
  const CYBER = 'https://computing.sg/cybersec/';
  const LEVELS = [['', 'Not decided yet'], ['1', '1: watches it being done'], ['2', '2: does it with a mentor beside them'], ['3', '3: does it with a mentor nearby to ask'], ['4', '4: does it alone'], ['5', '5: guides someone else through it']];

  // ---------- small builders ----------
  const h = (tag, attrs, ...kids) => {
    const e = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs || {})) {
      if (v === false || v == null) continue;
      if (k === 'class') e.className = v;
      else if (k.startsWith('on')) e.addEventListener(k.slice(2), v);
      else e.setAttribute(k, v === true ? '' : v);
    }
    for (const kid of kids.flat(Infinity)) { if (kid == null || kid === false) continue; e.append(kid.nodeType ? kid : document.createTextNode(String(kid))); }
    return e;
  };
  // Replace what an element holds. Empty values are left out, as in h().
  const put = (el, ...kids) => { el.textContent = ''; for (const kid of kids.flat(Infinity)) { if (kid == null || kid === false) continue; el.append(kid.nodeType ? kid : document.createTextNode(String(kid))); } };
  const p = (text, cls) => h('p', { class: cls }, text);
  const out = (href, text) => h('a', { href, target: '_blank', rel: 'noopener' }, text);
  const when = (t) => (t ? new Date(t).toLocaleString('en-SG', { dateStyle: 'medium', timeStyle: 'short' }) : '');
  const text = (v) => String(v ?? '').trim();
  const pct = (x) => Math.round(x * 100) + '%';
  const idOf = (path) => 'f-' + path.replace(/\./g, '-');
  const merge = (base, got) => {
    if (Array.isArray(base)) return Array.isArray(got) ? got : base;
    if (base && typeof base === 'object') {
      const o = {};
      for (const k of Object.keys(base)) o[k] = got && typeof got === 'object' && k in got ? merge(base[k], got[k]) : base[k];
      return o;
    }
    return got === undefined || got === null || typeof got !== typeof base ? base : got;
  };
  // A small line drawing from look.js. It is for the eye only: the word beside it carries the meaning.
  const icon = (d, size = 18) => {
    if (!d) return null;
    const NS = 'http://www.w3.org/2000/svg';
    const e = document.createElementNS(NS, 'svg');
    for (const [k, v] of Object.entries({ class: 'ic', viewBox: '0 0 24 24', width: size, height: size, 'aria-hidden': 'true', focusable: 'false' })) e.setAttribute(k, v);
    const line = document.createElementNS(NS, 'path');
    line.setAttribute('d', d);
    e.append(line);
    return e;
  };
  // Mebi, the mascot, in this circle's colour. Its tail writes a mark: ask (a question mark), found (an exclamation mark),
  // again (a loop with an arrow) or pass (an arrow with a red seed at its end). tools/mascot.py draws them.
  // It is decoration, so it has no words of its own: what it shows is always said beside it.
  const mascot = (mark, size = 96) => (CIRCLE && HERE ? h('span', { class: 'disc' }, h('img', { src: new URL(`mascot/${mark}-${CIRCLE_NO}.svg`, HERE).href, alt: '', width: size, height: Math.round(size * 23 / 24), decoding: 'async' })) : null);
  // One of the lines under a mission's title. An area gets its colour and its icon.
  const chip = (name) => { const a = LOOK.areas[name]; return a ? h('li', { class: 'chip', style: '--a:' + a.colour }, icon(a.icon, 15), name) : h('li', {}, name); };
  // A table of names and what they mean, and a table with a head row.
  const kv = (rows) => h('div', { class: 'tablewrap' }, h('table', {}, rows.map(([a, b]) => h('tr', {}, h('th', {}, a), h('td', {}, b)))));
  const table = (head, rows, num = []) => h('div', { class: 'tablewrap' }, h('table', {},
    h('tr', {}, head.map((x) => h('th', {}, x))),
    rows.map((r) => h('tr', {}, r.map((x, i) => h('td', { class: num.includes(i) ? 'num' : null }, x))))));
  // A button that asks for a second press before it does something that cannot be undone.
  const twice = (label, warn, fn, cls = 'btn quiet') => {
    let armed = 0;
    const b = h('button', { class: cls, type: 'button' }, label);
    b.addEventListener('click', () => {
      if (Date.now() - armed > 5000) { armed = Date.now(); b.textContent = warn; return; }
      armed = 0; b.textContent = label; fn();
    });
    return b;
  };

  const make = (cfg) => {
    const KEY = cfg.key;
    const STEPS = cfg.steps;
    const VIEWS = ['start', ...STEPS.map((s) => s[0]), 'evidence', 'mentor'];
    const L = Object.assign({
      evidence: 'My evidence',
      saved: 'Your work is kept in this browser only. Copy or save your evidence to keep it safe.',
      notSaved: 'This browser is not saving your work. Copy or save your evidence before you close the page.',
    }, cfg.labels || {});

    // ---------- saved work ----------
    // S is one object for the life of the page, so a mission file can hold on to it.
    const S = {};
    const reset = (o) => { for (const k of Object.keys(S)) delete S[k]; Object.assign(S, o); if (cfg.fix) cfg.fix(S); };
    let canSave = true;
    let timer = 0;
    let live = [];
    const load = () => { try { return JSON.parse(localStorage.getItem(KEY) || 'null'); } catch (e) { canSave = false; return null; } };
    const saveNow = () => { try { localStorage.setItem(KEY, JSON.stringify(S)); canSave = true; } catch (e) { canSave = false; } saveNote(); };
    const save = () => { clearTimeout(timer); timer = setTimeout(saveNow, 300); };
    const getp = (path) => path.split('.').reduce((o, k) => (o == null ? o : o[k]), S);
    const setp = (path, v) => { const ks = path.split('.'); const last = ks.pop(); ks.reduce((o, k) => o[k], S)[last] = v; };
    const changed = (path) => {
      // A stamped part of the work remembers when it was first written and last changed.
      for (const st of cfg.stamps || []) if (path.startsWith(st + '.')) { const now = Date.now(); if (!S[st].t0) S[st].t0 = now; S[st].t1 = now; }
      if (cfg.onChange) cfg.onChange(path, S);
      save();
      live.forEach((f) => f(path));
      markBar();
    };

    // ---------- fields ----------
    const field = (label, path, o = {}) => {
      const id = idOf(path);
      const el = o.area ? h('textarea', { id, rows: o.rows || 3, class: o.cls, placeholder: o.placeholder }) : h('input', { id, type: o.type || 'text', inputmode: o.inputmode, min: o.min, max: o.max, step: o.step, placeholder: o.placeholder, autocomplete: 'off' });
      el.value = getp(path) ?? '';
      el.addEventListener('input', () => { setp(path, el.value); changed(path); });
      return h('div', { class: 'field' }, h('label', { for: id }, label), o.hint ? p(o.hint, 'hint') : null, el);
    };
    const tick = (label, path) => {
      const id = idOf(path);
      const el = h('input', { id, type: 'checkbox' });
      el.checked = !!getp(path);
      el.addEventListener('change', () => { setp(path, el.checked); changed(path); });
      return h('label', { class: 'check', for: id }, el, h('span', {}, label));
    };
    const pick = (label, path, options) => {
      const id = idOf(path);
      const el = h('select', { id }, options.map(([v, t]) => h('option', { value: v }, t)));
      el.value = getp(path) ?? '';
      el.addEventListener('change', () => { setp(path, el.value); changed(path); });
      return h('div', { class: 'field' }, h('label', { for: id }, label), el);
    };
    const radios = (legend, path, options) => {
      const name = idOf(path);
      return h('fieldset', {}, h('legend', {}, legend), options.map(([v, t], i) => {
        const el = h('input', { id: name + '-' + i, type: 'radio', name, value: v });
        el.checked = getp(path) === v;
        el.addEventListener('change', () => { setp(path, v); changed(path); });
        return h('label', { class: 'check', for: name + '-' + i }, el, h('span', {}, t));
      }));
    };
    // A row of buttons that records a sequence, such as dice rolls or throws. The sequence is a list of numbers at path.
    const seq = (path, faces, o = {}) => {
      const id = idOf(path);
      const shown = h('ol', { class: 'seq', id, 'aria-label': o.label || 'What has been entered' });
      const count = p('', 'hint');
      const draw = () => {
        const a = getp(path);
        put(shown, a.length ? a.map((v) => h('li', {}, (faces.find((f) => f[0] === v) || ['', '?'])[1])) : h('li', { class: 'none' }, o.empty || 'Nothing yet.'));
        count.textContent = o.max ? `${a.length} of ${o.max}` : `${a.length} so far`;
      };
      const add = (v) => () => { const a = getp(path); if (o.max && a.length >= o.max) return; a.push(v); changed(path); draw(); };
      const undo = () => { const a = getp(path); if (a.length) { a.pop(); changed(path); draw(); } };
      draw();
      return h('div', { class: 'seqbox' },
        h('div', { class: 'keys', role: 'group', 'aria-label': o.keys || 'Add one' }, faces.map(([v, short, long]) => h('button', { type: 'button', class: 'key', onclick: add(v), 'aria-label': long || short }, short))),
        shown,
        h('div', { class: 'row' }, count, h('button', { type: 'button', class: 'linkish', onclick: undo }, 'Undo the last one'), o.clear === false ? null : twice('Clear', 'Press again to clear', () => { setp(path, []); changed(path); draw(); }, 'linkish')));
    };

    // After a button has changed saved values, put them back into the fields that are on the page.
    const sync = (paths) => paths.forEach((path) => { const el = document.getElementById(idOf(path)); if (!el) return; if (el.type === 'checkbox') el.checked = !!getp(path); else el.value = getp(path) ?? ''; });

    // ---------- steps ----------
    // The head of a step: its icon and number, and its name. Mebi asks at Think first, and passes a seed on at Explain and pass on.
    const stepHead = (key) => {
      const i = STEPS.findIndex((s) => s[0] === key);
      const mark = { 'think-first': 'ask', explain: 'pass' }[key];
      return [h('header', { class: 'stephead' },
        h('div', { class: 'stack' }, h('p', { class: 'eyebrow' }, icon(LOOK.steps[key], 16), `Step ${i + 1} of ${STEPS.length}`), h('h2', { tabindex: '-1' }, STEPS[i][3] || STEPS[i][1])),
        mark ? mascot(mark, 64) : null)];
    };
    const around = (key) => {
      const i = STEPS.findIndex((s) => s[0] === key);
      return [i > 0 ? STEPS[i - 1] : ['start', 'Start'], i < STEPS.length - 1 ? STEPS[i + 1] : ['evidence', L.evidence]];
    };
    const nextRow = (key) => {
      const [prev, next] = around(key);
      return h('p', { class: 'nextrow' }, h('a', { href: '#' + prev[0] }, 'Back: ' + prev[1]), h('a', { class: 'btn', href: '#' + next[0] }, 'Next: ' + next[1]));
    };
    // A long step shows one of its parts at a time. The part that is open is kept at path.
    const parts = (key, path, PARTS, PART, label) => {
      if (!PART[getp(path)]) setp(path, PARTS[0][0]);
      const [prev, next] = around(key);
      const tabs = h('div', { class: 'parts', role: 'group', 'aria-label': label || 'The parts of this step' });
      const body = h('div', { class: 'stack wide' });
      const draw = (moved) => {
        live = [];
        const cur = getp(path);
        const i = PARTS.findIndex((x) => x[0] === cur);
        const to = (k) => () => { setp(path, k); save(); draw(true); };
        put(tabs, PARTS.map(([k, name], n) => h('button', { type: 'button', class: 'part', 'aria-pressed': cur === k ? 'true' : 'false', onclick: to(k) }, h('b', {}, n + 1), name)));
        put(body, PART[cur](), h('p', { class: 'nextrow' },
          i > 0 ? h('button', { type: 'button', class: 'linkish', onclick: to(PARTS[i - 1][0]) }, 'Back: ' + PARTS[i - 1][1]) : h('a', { href: '#' + prev[0] }, 'Back: ' + prev[1]),
          i < PARTS.length - 1 ? h('button', { type: 'button', class: 'btn', onclick: to(PARTS[i + 1][0]) }, 'Next: ' + PARTS[i + 1][1]) : h('a', { class: 'btn', href: '#' + next[0] }, 'Next: ' + next[1])));
        if (moved) { tabs.scrollIntoView({ block: 'start' }); window.scrollBy(0, -70); const head = body.querySelector('h3'); if (head) { head.setAttribute('tabindex', '-1'); head.focus({ preventScroll: true }); } }
      };
      draw(false);
      return [tabs, body];
    };

    // ---------- views that every mission has ----------
    const startView = (o) => { startedBy = o.started || null; return startPage(o); };
    const startPage = (o) => () => [
      h('header', { class: 'hero' },
        mascot('ask', 112),
        h('div', { class: 'stack' },
          h('div', { class: 'row' }, p(o.eyebrow, 'eyebrow'), CIRCLE ? h('span', { class: 'where' }, CIRCLE.name) : null),
          h('h1', { tabindex: '-1' }, o.title),
          p(o.lede, 'lede'),
          h('ul', { class: 'meta' }, o.meta.map(chip)))),
      h('section', { class: 'card do' },
        h('h3', {}, o.haveTitle || 'What you will have at the end'),
        h('ul', { class: 'plain' }, o.have.map((x) => h('li', {}, x))),
        o.forWhom ? p(o.forWhom) : null),
      o.extra ? o.extra() : null,
      h('section', { class: 'stack' },
        h('h3', {}, 'Six steps'),
        h('ol', { class: 'path' }, STEPS.map(([key, name, line], i) => h('li', {}, h('a', { href: '#' + key }, h('b', {}, i + 1), h('strong', {}, icon(LOOK.steps[key]), name), h('span', {}, line, o.started && o.started[key] && o.started[key]() ? [' ', h('em', {}, 'Started.')] : null)))))),
      o.hint ? p(o.hint, 'hint') : null,
    ];
    const twistView = (o = {}) => () => [
      ...stepHead('twist'),
      p(o.intro || 'Something is about to change. Your mentor will tell you what.'),
      h('section', { class: 'card do' },
        field(o.what || 'What changed', 'twist.what', { area: true, rows: 2 }),
        field(o.keep || 'What I will keep', 'twist.keep', { area: true, rows: 2 }),
        field(o.change || 'What I will change', 'twist.change', { area: true, rows: 2 }),
        field(o.why || 'Why', 'twist.why', { area: true, rows: 2 })),
      nextRow('twist'),
    ];
    // Each use of an AI tool: what was asked, what was kept and what was thrown away. The list is at S.log.
    const aiLog = (intro) => {
      const list = h('div', { class: 'stack' });
      const draw = () => put(list, ...S.log.map((x, i) => h('div', { class: 'card' }, field('What I asked the AI', `log.${i}.ask`), field('What I kept', `log.${i}.kept`), field('What I threw away, and why', `log.${i}.threw`))));
      draw();
      return h('section', { class: 'stack' },
        h('h3', {}, 'Each time you used AI'),
        p(intro || 'Write one entry each time you use an AI tool in this mission. Your mentor reads it to see who did the thinking.'),
        list,
        h('div', { class: 'row' }, h('button', { class: 'btn quiet', type: 'button', onclick: () => { S.log.push({ ask: '', kept: '', threw: '' }); changed('log.add'); draw(); } }, 'Add an entry')));
    };
    const logLines = (add) => {
      const used = S.log.filter((x) => text(x.ask) || text(x.kept) || text(x.threw));
      add(`AI use log: ${used.length} entr${used.length === 1 ? 'y' : 'ies'}.`);
      used.forEach((x, i) => add(`  ${i + 1}. Asked: ${text(x.ask)} | Kept: ${text(x.kept)} | Threw away: ${text(x.threw)}`));
    };
    const evidenceView = (o) => () => {
      const box = h('textarea', { id: 'record', class: 'record', readonly: true, 'aria-label': (o.title || L.evidence) + ' as text' });
      box.value = o.record();
      const said = p('', 'hint');
      const copy = async () => {
        box.value = o.record();
        try { await navigator.clipboard.writeText(box.value); said.textContent = 'Copied. Paste it into a file that you keep.'; }
        catch (e) { box.focus(); box.select(); said.textContent = 'Your browser did not allow the copy. The text is selected, so copy it yourself.'; }
      };
      // On a site of its own the page can also save the record as a file. Inside Claude's viewer it cannot, so the button is left out there.
      const saveFile = () => {
        const a = h('a', { href: URL.createObjectURL(new Blob([o.record()], { type: 'text/plain;charset=utf-8' })), download: cfg.file });
        document.body.append(a); a.click(); a.remove();
        setTimeout(() => URL.revokeObjectURL(a.href), 2000);
        said.textContent = 'Saved. Look in your downloads folder.';
      };
      const clear = twice(o.clear || 'Clear my work from this browser', 'This cannot be undone. Press again to clear', () => { reset(cfg.blank()); saveNow(); show('start'); });
      live.push(() => { box.value = o.record(); });
      // Done is filled in, in green with a tick. Not yet is hollow, in orange with a retry arrow. Each line says so in words,
      // and Mebi's tail agrees: an exclamation mark when every line is done, and a loop until then.
      const has = o.has();
      const all = has.length > 0 && has.every((x) => x[1]);
      return [
        h('header', { class: 'stephead' }, h('h2', { tabindex: '-1' }, icon(LOOK.icons.keep, 26), o.title || L.evidence), mascot(all ? 'found' : 'again', 64)),
        p(o.intro || 'This is your record of the mission. Copy it and keep it somewhere safe. If this browser loses it, nobody can get it back for you.'),
        h('section', { class: 'card' },
          h('ul', { class: 'marks' }, has.map(([name, ok, more]) => h('li', { class: ok ? 'done' : 'todo' }, icon(ok ? LOOK.icons.tick : LOOK.icons.retry), h('span', {}, (ok ? 'Done: ' : 'Not yet: ') + name + (more && !ok ? ` (${more})` : '')))))),
        h('section', { class: 'card do' },
          p(o.backIntro || 'Your mentor writes one sentence about what they saw. Write one sentence back.'),
          field(o.backLabel || 'My sentence back to my mentor', 'mentor.back', { area: true, rows: 2 })),
        o.extra ? o.extra() : null,
        h('div', { class: 'row' },
          h('button', { class: 'btn', type: 'button', onclick: copy }, o.copy || 'Copy my evidence'),
          cfg.file && !window.claude ? h('button', { class: 'btn quiet', type: 'button', onclick: saveFile }, o.save || 'Save my evidence as a file') : null),
        said,
        box,
        h('div', { class: 'row' }, clear),
      ];
    };
    // The second question on the spine: what good will I do with it? One answer, kept at say.next.
    const aimCard = (o = {}) => h('section', { class: 'card do' },
      h('h3', {}, o.title || 'What next?'),
      o.intro ? p(o.intro) : null,
      field(o.label || 'What I want to make better next, and for whom', 'say.next', { area: true, rows: 2, hint: o.hint }));
    const mentorHead = (line) => [h('p', { class: 'eyebrow' }, icon(LOOK.icons.mentor, 16), 'For the mentor'), h('h2', { tabindex: '-1' }, 'Mentor notes'), p(line || 'A mentor can be a teacher, a parent or a volunteer in a community group.')];
    const levelPick = (label) => pick(label, 'mentor.level', LEVELS);
    const levelName = () => (LEVELS.find((l) => l[0] === S.mentor.level && l[0]) || [])[1];

    // ---------- page ----------
    const main = document.getElementById('main');
    const bar = document.getElementById('steps');
    const note = document.getElementById('save-note');
    let V = {};
    let current = '';
    let startedBy = null;
    const saveNote = () => { if (note) note.textContent = canSave ? L.saved : L.notSaved; };
    const drawBar = () => {
      put(bar,
        h('li', {}, h('a', { class: 'plain', href: '#start', 'aria-current': current === 'start' ? 'page' : null }, 'Start')),
        ...STEPS.map(([key, name], i) => h('li', {}, h('a', { href: '#' + key, 'data-step': key, 'aria-label': `Step ${i + 1}: ${name}`, 'aria-current': current === key ? 'step' : null }, h('b', {}, i + 1), h('span', { class: 'nm' }, name)))),
        h('li', {}, h('a', { class: 'plain', href: '#evidence', 'aria-current': current === 'evidence' ? 'page' : null }, L.evidence)));
      markBar();
      const on = bar.querySelector('[aria-current]');
      if (on && on.scrollIntoView) on.scrollIntoView({ block: 'nearest', inline: 'center' });
    };
    // A step that holds some of the learner's work is filled in on the bar. That says "started", never "done": the evidence page shows what is done.
    const isStarted = (key) => { try { return !!(startedBy && startedBy[key] && startedBy[key]()); } catch (e) { return false; } };
    function markBar() {
      if (!bar) return;
      bar.querySelectorAll('a[data-step]').forEach((a, i) => {
        const on = isStarted(a.getAttribute('data-step'));
        if (on) a.setAttribute('data-started', ''); else a.removeAttribute('data-started');
        a.setAttribute('aria-label', `Step ${i + 1}: ${STEPS[i][1]}` + (on ? '. Started.' : ''));
      });
    }
    function show(name, first) {
      current = VIEWS.includes(name) ? name : 'start';
      live = [];
      main.setAttribute('data-view', current);
      put(main, ...V[current]());
      drawBar();
      if (!first) { window.scrollTo(0, 0); const head = main.querySelector('h1, h2'); if (head) head.focus({ preventScroll: true }); }
    }
    const fromHash = () => (location.hash || '').slice(1);
    const start = (views) => {
      V = views;
      document.addEventListener('click', (e) => {
        const a = e.target.closest && e.target.closest('a[href^="#"]');
        if (!a) return;
        const name = a.getAttribute('href').slice(1);
        if (name === 'main') { e.preventDefault(); main.focus(); return; }
        if (!VIEWS.includes(name)) return;
        e.preventDefault();
        try { if (fromHash() !== name) history.replaceState(null, '', '#' + name); } catch (err) { try { location.hash = name; } catch (err2) { /* stay on the page */ } }
        show(name);
      });
      addEventListener('hashchange', () => { const name = fromHash(); if (VIEWS.includes(name) && name !== current) show(name); });
      addEventListener('pagehide', () => { clearTimeout(timer); saveNow(); });
      const begin = (d) => {
        const got = d && d.v ? d : load();
        reset(merge(cfg.blank(), got || {}));
        saveNote();
        show(VIEWS.includes(fromHash()) ? fromHash() : 'start', true);
      };
      const hot = window.claude && window.claude.hot;
      if (hot && hot.snapshot) hot.snapshot(() => S);
      if (hot && hot.ready) hot.ready(begin); else begin((hot && hot.data) || {});
    };

    return {
      S, STEPS, h, put, p, out, when, text, pct, kv, table, twice, icon, mascot,
      field, tick, pick, radios, seq, sync, getp, setp, changed, save,
      live: (f) => { live.push(f); }, stepHead, nextRow, parts,
      startView, twistView, aiLog, logLines, evidenceView, aimCard, mentorHead, levelPick, levelName, start, show,
      G0, CT, CYBER, LEVELS,
    };
  };
  return { make };
})();
