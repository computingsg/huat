'use strict';
// Harvest now, decrypt later: one mission page for Stage 11. Everything a learner types stays in S, in this browser.
(() => {
  const STEPS = [
    ['meet', 'Meet', 'Find one person who keeps records that must stay private for many years. Ask and read. Never test.', 'Meet the keeper'],
    ['think-first', 'Think first', 'Break two tiny keys by hand, and make one prediction.'],
    ['three-ways', 'Three ways', 'Sketch three ways to answer the threat. Then choose one.'],
    ['build-and-break', 'Build and break', 'Learn the mathematics. List where cryptography is used. Write a dated plan. Then break a key, and let a classmate attack your plan.'],
    ['twist', 'The twist', 'Something changes. Your mentor will tell you what.'],
    ['explain', 'Explain and pass on', 'Write one page for the keeper. Explain it from the mathematics. Set a date to look again.'],
  ];
  const SRC = {
    nist: 'https://www.nist.gov/news-events/news/2024/08/nist-releases-first-3-finalized-post-quantum-encryption-standards',
    ir: 'https://csrc.nist.gov/pubs/ir/8547/final',
    faq: 'https://csrc.nist.gov/projects/post-quantum-cryptography/faqs',
    mas: 'https://www.mas.gov.sg/publications/consultations/2026/consultation-paper-on-quantum-safe-migration-guidance-and-timelines-for-the-financial-sector',
    csa: 'https://www.csa.gov.sg/news-events/press-releases/csa-releases-a-quantum-safe-handbook-and-quantum-readiness-index/',
    gidney: 'https://arxiv.org/abs/2505.15917',
    mosca: 'https://eprint.iacr.org/2015/1075.pdf',
    apple: 'https://security.apple.com/blog/imessage-pq3/',
    signal: 'https://signal.org/blog/spqr/',
    rsa250: 'https://caramba.loria.fr/rsa250.txt',
    rsa260: 'https://cognition.com/blog/factoring-rsa-260',
    rsa896: 'https://saweis.net/posts/rsa-896.html',
    records: 'https://en.wikipedia.org/wiki/Integer_factorization_records',
    webster: 'https://arxiv.org/abs/2602.11457',
    cat: 'https://eprint.iacr.org/2026/2665',
    babbush: 'https://arxiv.org/abs/2603.28846',
    bip360: 'https://bips.dev/360/',
    chrome: 'https://security.googleblog.com/2024/09/a-new-path-for-kyber-on-web.html',
    rfc: 'https://rfc-editor.org/info/rfc10024/',
    sike: 'https://eprint.iacr.org/2022/975',
    h2: 'https://computing.sg/bettercomputing/h2/#topic-security',
  };
  const KIND = [['', 'Choose one'], ['kx', 'Key exchange: classical'], ['kxpq', 'Key exchange: hybrid or new'], ['sig', 'Signature: classical'], ['sigpq', 'Signature: new'], ['sym', 'Symmetric encryption'], ['hash', 'Hash or password hash'], ['unknown', 'Could not find out']];
  const WHO = [['', 'Choose one'], ['me', 'Me'], ['keeper', 'The keeper'], ['provider', 'The provider'], ['all', 'Many people together'], ['nobody', 'Nobody can']];
  const WAYS = [['wait', 'Wait'], ['replace', 'Replace'], ['both', 'Use both together'], ['own', 'My own way']];
  const SMALL = [['15', '15'], ['21', '21'], ['33', '33'], ['35', '35']];
  const ATTACKS = [
    'Find a place where cryptography is used that the inventory missed.',
    'Find a row marked as safe whose key is agreed in a way that is not.',
    'Find a line of the plan with no owner, no date or no way to tell that it is done.',
    'Find a row where the better answer is to keep less.',
    'Ask what the plan does about data that was copied before today.',
  ];
  // A made-up keeper, for a learner who has no keeper to ask, or whose keeper says no. It counts in full.
  // The books’ story has the same keeper: tests/harvest-now-decrypt-later.book.logic.test.js holds the two together.
  const MADE_UP = 'An aunt keeps the records of her family’s noodle stall. She says 30 years for the photographs of a recipe notebook, 5 for the stall’s accounts and 40 for the helpers’ pay records. They are on her phone, in the family chat and on a cloud drive. If the notebook is lost, the photographs are all that the family has. If the photographs get out, anyone can cook the noodles.';
  // How the question for a provider can end. Each of the four counts.
  const ASKED = [['none', 'No row was left unknown, so I have no question.'], ['draft', 'I wrote it, and did not send it.'], ['no', 'My mentor said no, so I did not send it.'], ['sent', 'My mentor agreed first, and I sent it once.']];
  const row = () => ({ what: '', kind: '', alg: '', years: '', who: '', src: '' });
  const line = () => ({ what: '', by: '', who: '', done: '' });
  const many = (n, make) => Array.from({ length: n }, make);

  // ---------- state ----------
  const blank = () => ({
    v: 1,
    part: 'maths',
    meet: { who: '', recs: many(3, () => ({ what: '', years: '' })), where: '', worry: '', ok1: false, ok2: false, ok3: false, story: false, wide: false },
    first: { p21: '', f21: '', bad: '', guess: '', why: '', t0: 0, t1: 0 },
    ways: { a: '', b: '', c: '', own: '', pick: '', why: '', whyNot: '', chain: '' },
    pow: { n: '21', a: '2' },
    ladder: { done: [], note: '' },
    shor: { n: '15', a: '7', last: -1, tries: 0, hits: 0, note: '' },
    toy: { rec: null, broken: null, note: '' },
    inv: { rows: many(8, row) },
    plan: { y: '', z1: '', z2: '', z3: '', zwhy: '', lines: many(4, line), ask: '', end: '', sent: '', reply: '' },
    attack: { t0: false, t1: false, t2: false, t3: false, t4: false, got: '', gave: '', cannot: '' },
    log: [{ ask: '', kept: '', threw: '' }],
    twist: { what: '', keep: '', change: '', why: '' },
    page: { text: '', tried: '', changed: '' },
    say: { hard: '', unsure: '', to: '', young: '', again: '', next: '' },
    mentor: { level: '', says: '', back: '' },
  });
  const K = Kit.make({
    key: 'huat-harvest-now-decrypt-later-1', file: 'harvest-now-decrypt-later-evidence.txt', steps: STEPS, blank, stamps: ['first'],
    fix: (s) => {
      if (!s.log.length) s.log = [{ ask: '', kept: '', threw: '' }];
      while (s.inv.rows.length < 8) s.inv.rows.push(row());
      while (s.plan.lines.length < 4) s.plan.lines.push(line());
      while (s.meet.recs.length < 3) s.meet.recs.push({ what: '', years: '' });
      // The keeper's yes once covered the questions and the plan only. It now covers a classmate's check too, so a
      // yes that was ticked before then is asked for again.
      if (!s.meet.wide) { s.meet.ok1 = false; s.meet.wide = true; }
      // A question saved before the four endings: one with a place and a day was sent, and any other is a draft.
      if (!s.plan.end && String(s.plan.ask || '').trim()) s.plan.end = String(s.plan.sent || '').trim() ? 'sent' : 'draft';
    },
  });
  const { S, h, put, p, out, when, text, field, tick, pick, radios, changed, stepHead, nextRow, CT, CYBER } = K;
  const G = Lib.group;
  const words = (s) => (text(s) ? text(s).split(/\s+/).length : 0);
  const whole = (v) => (/^\d+$/.test(text(v)) ? Number(text(v)) : null);
  const took = (ms) => (ms < 1 ? 'under 1 ms' : ms < 1000 ? `${Math.round(ms)} ms` : `${(ms / 1000).toFixed(1)} s`);
  const list = (xs) => (xs.length < 2 ? xs.join('') : xs.slice(0, -1).join(', ') + ' and ' + xs[xs.length - 1]);
  const filled = () => S.inv.rows.map((r, i) => ({ ...r, i })).filter((r) => text(r.what) && r.kind);
  const dated = () => S.plan.lines.filter((l) => text(l.what) && l.by);
  const kindName = (k) => (KIND.find((x) => x[0] === k && k) || ['', '(no kind yet)'])[1];
  const whoName = (k) => (WHO.find((x) => x[0] === k && k) || ['', '(nobody named)'])[1];
  const zs = () => [whole(S.plan.z1), whole(S.plan.z2), whole(S.plan.z3)];

  const started = {
    meet: () => text(S.meet.who) || S.meet.recs.some((r) => text(r.what)) || text(S.meet.worry),
    'think-first': () => text(S.first.p21) || text(S.first.f21) || text(S.first.guess),
    'three-ways': () => S.ways.pick || text(S.ways.a) || text(S.ways.b) || text(S.ways.c),
    'build-and-break': () => S.ladder.done.length || S.toy.rec || filled().length || dated().length,
    twist: () => text(S.twist.what),
    explain: () => text(S.page.text) || text(S.say.to) || text(S.say.young),
  };

  // The slow search for a period, run in pieces so that the page can show how far it has got.
  let busy = false;
  const search = (a, n, tick2) => new Promise((done) => {
    const s = Hnd.periodSearch(a, n);
    const go = () => { if (s.run(2e6)) done(s.r); else { tick2(s.steps); setTimeout(go, 0); } };
    go();
  });

  // ---------- views ----------
  const V = {};

  V.start = K.startView({
    eyebrow: 'Stage 11 mission', title: 'Harvest now, decrypt later',
    lede: 'Someone can copy encrypted data today and keep it until a computer exists that can read it. Learn the mathematics behind that threat. Find out which secrets it puts at risk, for you and for one person who keeps records that must last. Then write a dated plan.',
    meta: ['About 20 hours', 'Quantum', 'Cybersecurity', 'Web3'],
    have: ['An inventory of where your apps and credentials use cryptography, with what a large quantum computer would break.', 'A dated plan to move, written for one keeper of records.', 'A key that you broke by finding a period, by hand and with a program.'],
    forWhom: 'You write the plan for one person who keeps records that must stay private for many years.',
    started, hint: 'Do not write names, account numbers, passwords or the contents of any record on this page.',
  });

  V.meet = () => [
    ...stepHead('meet'),
    p('Some secrets must last for decades. Someone near you keeps a few of them.'),
    h('section', { class: 'card' },
      h('h3', {}, 'Ask first'),
      p('Find one person who keeps records that must stay private for many years. It could be the person in your family who keeps the family’s documents. It could be the person who keeps the records of a club, a charity or a small business. Get their yes before you ask a single question.'),
      tick('The keeper said yes to these questions, to a one-page plan from me, and to one classmate checking my work.', 'meet.ok1'),
      tick('I will write kinds of record only. No names, account numbers or contents.', 'meet.ok2'),
      tick('I will only ask and read. I will not log in to, scan or test anything that is theirs.', 'meet.ok3'),
      p('All three must be true before you go on. If the keeper says no, thank them.', 'hint')),
    h('section', { class: 'card' },
      h('h3', {}, 'Or use the made-up keeper'),
      p('It counts in full. Use it if you have no keeper to ask, if your keeper says no, or if your mentor chooses it for the group.'),
      p(MADE_UP),
      tick('I am using the made-up keeper. The first box above stays empty.', 'meet.story'),
      p('In Step 4, choose a chat app and a cloud drive that you know to stand for hers.', 'hint')),
    h('section', { class: 'card do' },
      h('h3', {}, 'A keeper of records'),
      p('Ask the questions below and write what the keeper says. For the made-up keeper, write what the card above says.'),
      field('The keeper (their role, not their name)', 'meet.who'),
      h('ol', { class: 'lrows' }, S.meet.recs.map((x, i) => h('li', { class: 'lrow two-up' },
        h('span', { class: 'n' }, i + 1),
        field('A kind of record', `meet.recs.${i}.what`),
        field('Years it must stay private', `meet.recs.${i}.years`, { type: 'number', inputmode: 'numeric', min: 0, max: 150 })))),
      p('Kinds of record that last: scans of identity documents, a will, the results of a DNA test, backups of family chats, a club’s list of members, a small firm’s contracts with customers.', 'hint'),
      field('Where the records are kept, and how they are sent', 'meet.where', { area: true, rows: 2, hint: 'For example: a phone, a cloud drive, email, a messaging app, a paper file.' }),
      field('What the keeper worries about most', 'meet.worry', { area: true, rows: 2 })),
    nextRow('meet'),
  ];

  V['think-first'] = () => {
    const stamp = p('', 'hint');
    const showStamp = () => { stamp.textContent = S.first.t0 ? `First written on ${when(S.first.t0)}.` + (S.first.t1 - S.first.t0 > 60000 ? ` Last changed on ${when(S.first.t1)}.` : '') + ' Your evidence keeps both times.' : ''; };
    K.live((path) => { if (path.startsWith('first.')) showStamp(); });
    showStamp();
    return [
      ...stepHead('think-first'),
      p('Do this step alone, on paper. Use no program and no AI tool. It takes about 40 minutes.'),
      h('section', { class: 'card' },
        h('h3', {}, 'A key, broken by finding a pattern'),
        p('An RSA public key holds a number N. It is two secret primes multiplied together. Anyone who finds the two primes can make the private key and read everything that was locked with the public one. Here is a way to find them without trying divisors.'),
        h('ol', { class: 'plain' },
          h('li', {}, 'Choose a number a that shares no factor with N.'),
          h('li', {}, 'Write the powers of a: a, a × a, a × a × a and so on. Each time, keep only the remainder after dividing by N. Stop at the first 1. The number of powers you wrote is the period, r.'),
          h('li', {}, 'If r is even, look at the power half way along. Call its remainder h.'),
          h('li', {}, 'Find the highest common factor of h − 1 and N, and of h + 1 and N. They are the two primes.')),
        p('Worked example: N = 15 and a = 7. The powers leave 7, 4, 13, 1. So r = 4. Half way along is the second power, so h = 4. The highest common factor of 3 and 15 is 3. The highest common factor of 5 and 15 is 5. So 15 = 3 × 5.'),
        p('Step 2 is the slow part. Everything else is quick, even for a very large N.', 'hint')),
      h('section', { class: 'card do' },
        h('h3', {}, 'Your turn'),
        field('1. N = 21 and a = 2. Write the remainders of the powers of 2, up to the first 1.', 'first.p21', { hint: 'Each one is double the one before. Take away 21 whenever you reach 21 or more.' }),
        field('2. What is the period, and what are the two primes?', 'first.f21'),
        field('3. Now try N = 15 with a = 14. What goes wrong, and what would you do next?', 'first.bad', { area: true, rows: 2, hint: 'Show your working on paper, and keep the paper.' })),
      h('section', { class: 'card do' },
        h('h3', {}, 'One prediction'),
        p('For N = 15 the slow part took 4 multiplications. In Step 4 you will count them for keys that are longer.'),
        field('When N is one bit longer, about how many times as many multiplications does the slow part need?', 'first.guess', { hint: 'Write one number. You will compare it with what you measure.' }),
        field('Why do you think so?', 'first.why', { area: true, rows: 2 })),
      stamp,
      nextRow('think-first'),
    ];
  };

  V['three-ways'] = () => [
    ...stepHead('three-ways'),
    p('A large quantum computer would find the period quickly. As far as is publicly known, nobody has built one that can do it for a key of real size. But a copy of encrypted data that is made today can be kept until one exists. There is more than one way to answer that. Sketch what could go wrong with each.'),
    h('div', { class: 'ways' },
      h('section', { class: 'card' }, h('h3', {}, 'Wait'), p('Change nothing until a quantum computer that can do this exists. It costs nothing today.'), field('What could go wrong?', 'ways.a', { area: true, rows: 2 })),
      h('section', { class: 'card' }, h('h3', {}, 'Replace'), h('p', {}, 'Switch to new algorithms that no known quantum attack breaks. ', out(SRC.nist, 'NIST published three as standards'), ' in August 2024: ML-KEM for agreeing a key, and ML-DSA and SLH-DSA for signatures.'), field('What could go wrong?', 'ways.b', { area: true, rows: 2 })),
      h('section', { class: 'card' }, h('h3', {}, 'Use both together'), h('p', {}, 'Agree each key twice, once with an old algorithm and once with a new one, and mix the two results. An attacker must break both. ', out(SRC.apple, 'Apple’s iMessage'), ', ', out(SRC.signal, 'Signal'), ' and ', out(SRC.chrome, 'the Chrome browser'), ' work this way.'), field('What could go wrong?', 'ways.c', { area: true, rows: 2 }))),
    field('A fourth way of your own, if you have one', 'ways.own', { hint: 'One answer needs no new mathematics: keep less, or keep it for a shorter time.' }),
    h('section', { class: 'card do' },
      radios('For records that must stay private for 30 years, I would choose', 'ways.pick', WAYS),
      field('Why this one?', 'ways.why', { area: true, rows: 2 }),
      field('Why not the others?', 'ways.whyNot', { area: true, rows: 2 })),
    h('section', { class: 'card do' },
      h('h3', {}, 'A record that cannot be recalled'),
      p('A company can encrypt its own files again with a new algorithm. A public blockchain cannot. Every past transaction stays readable for good, and so does every public key that has been shown. Most of them sign with elliptic curves, which a quantum computer would break in a similar way. Each holder would have to move their own funds to a new kind of address, and the community would first have to agree on the new rules.'),
      field('Who would have to act, and who decides?', 'ways.chain', { area: true, rows: 2 })),
    nextRow('three-ways'),
  ];

  // ---------- Step 4, part 1: the mathematics ----------
  // What one a gave: the period, and then the factors or the reason there are none.
  const afterPeriod = (a, r, n, known) => {
    const f = Hnd.fromPeriod(a, r, n), lead = known ? '' : `The period is ${G(r)}. `;
    if (f.why === 'odd') return known ? `${G(r)} is odd, so there is no power half way along. This a gives no factor.` : `The period is ${G(r)}, which is odd, so there is no power half way along. This a gives no factor.`;
    if (f.why === 'minus') return lead + `Half way along, the remainder is ${G(n - 1)}, which is one less than N. The two highest common factors are then 1 and N, so this a gives no factor.`;
    if (!f.ok) return lead + 'It gives no factor.';
    return lead + `Half way along, the remainder is ${G(f.half)}. The highest common factor of ${G(f.half - 1)} and N is ${G(Hnd.gcd(f.half - 1, n))}. The highest common factor of ${G(f.half + 1)} and N is ${G(Hnd.gcd(f.half + 1, n))}. So ${G(n)} = ${G(f.p)} × ${G(f.q)}.`;
  };
  let redraw = null;
  window.addEventListener('resize', () => { if (redraw) redraw(); });

  const mathsPart = () => {
    // --- record a message now ---
    const recOut = h('div', { class: 'out', 'aria-live': 'polite' });
    const msg = h('input', { type: 'text', id: 'harvest-message', maxlength: '60', autocomplete: 'off' });
    const drawRec = () => {
      const r = S.toy.rec;
      put(recOut, r
        ? [`Recorded on ${when(r.t)}. Public key: N = ${G(r.n)} and e = ${G(r.e)}.`, h('span', { class: 'wrapnum' }, 'Ciphertext: ' + r.c.join(' ')), h('span', { class: 'src' }, 'The page has forgotten the message and the two primes. It kept only what an eavesdropper would see.')]
        : 'Nothing is recorded yet.');
    };
    const doRecord = () => {
      const t = text(msg.value);
      if (!t) { put(recOut, 'Ask a classmate to type a short message first.'); return; }
      const k = Hnd.makeKey(Lib.fairInt), e = Hnd.encrypt(t, k.n);
      S.toy.rec = { n: k.n, e: k.e, c: e.c, len: e.len, t: Date.now() }; S.toy.broken = null; msg.value = '';
      changed('toy.rec'); drawRec();
    };

    // --- any small key ---
    const powOut = h('div', { class: 'out', 'aria-live': 'polite' });
    const doPow = () => {
      const n = whole(S.pow.n), a = whole(S.pow.a);
      if (n === null || n < 6 || n >= Hnd.MAXN) { put(powOut, `Type a whole number N from 6 to ${G(Hnd.MAXN - 1)}.`); return; }
      if (a === null || a < 2 || a > n - 1) { put(powOut, 'Type a whole number a from 2 to N − 1.'); return; }
      const g = Hnd.gcd(a, n);
      if (g > 1) { put(powOut, `${G(a)} and ${G(n)} share the factor ${G(g)}. That is already a factor of N, found by luck. With a real key this almost never happens.`); return; }
      const r = Hnd.period(a, n), first = Hnd.powers(a, n, 24);
      put(powOut, `The powers of ${G(a)} leave ${first.map(G).join(', ')}${first.length < r ? ' and so on' : ''}.`, h('span', { class: 'src' }, afterPeriod(a, r, n)));
    };

    // --- how the search grows ---
    const ladTable = h('div', {});
    const ladOut = h('div', { class: 'out', 'aria-live': 'polite' });
    const drawLadder = (now) => {
      const d = S.ladder.done;
      put(ladTable, K.table(['Key length', 'N', 'Multiplications', 'Time'], Hnd.LADDER.map((k, i) => [`${k.bits} bits`, G(k.n), d[i] ? G(d[i].steps) : now === i ? 'Searching' : 'Not run yet', d[i] ? took(d[i].ms) : '']), [1, 2, 3]));
      if (d.length < Hnd.LADDER.length) { put(ladOut, 'Press the button. The page finds the period of 2 for each key and counts the multiplications.'); return; }
      const a = d[0], z = d[d.length - 1], per = Math.pow(z.steps / a.steps, 1 / (Hnd.LADDER[d.length - 1].bits - Hnd.LADDER[0].bits));
      const ms = d.reduce((t, x) => t + x.ms, 0), steps = d.reduce((t, x) => t + x.steps, 0), rate = Math.max(1, Math.round(steps / Math.max(ms, 1) * 1000));
      const need = 2n ** 2047n, years = need / BigInt(rate) / 31557600n;
      put(ladOut,
        `From ${Hnd.LADDER[0].bits} bits to ${Hnd.LADDER[d.length - 1].bits} bits, the multiplications grew ${G(Math.round(z.steps / a.steps))} times. That is about ${per.toFixed(1)} times for every extra bit.` + (text(S.first.guess) ? ` In Step 2 you predicted ${text(S.first.guess)}.` : ''),
        h('span', { class: 'src' }, `A real RSA key has 2,048 bits. At that rate the search needs a number of multiplications with ${String(need).length} digits. Your device did ${Lib.about(rate)} a second just now. At that speed it would take a number of years with ${String(years).length} digits.`));
    };
    const doLadder = async () => {
      if (busy) return;
      busy = true; S.ladder.done = [];
      for (let i = 0; i < Hnd.LADDER.length; i++) {
        drawLadder(i);
        const k = Hnd.LADDER[i], t0 = performance.now();
        const r = await search(2, k.n, () => {});
        S.ladder.done.push({ bits: k.bits, steps: r, ms: Math.round((performance.now() - t0) * 10) / 10 });
      }
      busy = false; changed('ladder.done'); drawLadder(-1);
    };

    // --- what a quantum computer would measure ---
    const cv = h('canvas', { class: 'spectrum', role: 'img', 'aria-label': 'The chance of each measurement' });
    const info = h('div', { class: 'out', 'aria-live': 'polite' });
    const got = h('div', { class: 'out', 'aria-live': 'polite' });
    const tally = p('', 'hint');
    const setup = () => {
      const n = Number(S.shor.n), a = whole(S.shor.a), ok = Hnd.coprimes(n);
      if (a === null || !ok.includes(a)) return { n, bad: `Choose an a that shares no factor with ${n}: ${list(ok.map(String))}.` };
      const r = Hnd.period(a, n), Q = Hnd.qFor(n);
      return { n, a, r, Q, P: Hnd.spectrum(r, Q) };
    };
    const paint = (x) => {
      const css = getComputedStyle(document.documentElement), col = (name) => css.getPropertyValue(name).trim();
      const w = Math.max(200, cv.clientWidth || 600), hgt = 150, dpr = window.devicePixelRatio || 1, base = hgt - 20;
      cv.width = Math.round(w * dpr); cv.height = Math.round(hgt * dpr);
      const g = cv.getContext('2d'); g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, w, hgt);
      g.fillStyle = col('--line'); g.fillRect(0, base, w, 1);
      if (!x.P) return;
      let top = 0; for (const v of x.P) if (v > top) top = v;
      g.fillStyle = col('--pen');
      for (let px = 0; px < w; px++) {
        const c0 = Math.floor((px * x.Q) / w), c1 = Math.max(c0 + 1, Math.floor(((px + 1) * x.Q) / w));
        let m = 0; for (let c = c0; c < c1 && c < x.Q; c++) if (x.P[c] > m) m = x.P[c];
        const bar = (m / top) * (base - 16); if (bar > 0.5) g.fillRect(px, base - bar, 1, bar);
      }
      g.fillStyle = col('--muted'); g.font = '12px system-ui, sans-serif'; g.textBaseline = 'bottom';
      g.fillText('c = 0', 2, hgt - 2); const end = 'c = ' + G(x.Q - 1); g.fillText(end, w - g.measureText(end).width - 2, hgt - 2);
      if (S.shor.last >= 0 && S.shor.last < x.Q) { const mx = ((S.shor.last + 0.5) * w) / x.Q; g.fillStyle = col('--bad'); g.beginPath(); g.moveTo(mx - 6, 2); g.lineTo(mx + 6, 2); g.lineTo(mx, 13); g.closePath(); g.fill(); }
    };
    const drawGot = (x) => {
      tally.textContent = S.shor.tries ? `Measured ${S.shor.tries} time${S.shor.tries === 1 ? '' : 's'} with this N and a. ${S.shor.hits} gave the period.` : '';
      const c = S.shor.last;
      if (x.bad || c < 0) { put(got, x.bad ? '' : 'Press the button to measure once.'); return; }
      const fr = Hnd.convergents(c, x.Q).filter(([, k]) => k < x.n), res = Hnd.periodFromMeasure(c, x.Q, x.a, x.n);
      const lines = [`The best simple fractions for ${G(c)}/${G(x.Q)} are ${list(fr.map(([u, k]) => `${u}/${k}`))}.`];
      if (res.den < 2) lines.push('The last one has denominator 1. That says nothing about the period. Measure again.');
      else if (!res.r) lines.push(`The last one has denominator ${res.den}, but no small multiple of ${res.den} is the period. This measurement fell between two peaks. Measure again.`);
      else {
        lines.push(res.r === res.den ? `The last one has denominator ${res.den}. Check it: ${x.a} to the power ${res.den} leaves 1. So the period is ${res.den}.` : `The last one has denominator ${res.den}. ${x.a} to the power ${res.den} does not leave 1, but ${x.a} to the power ${res.r} does. So the period is ${res.r}.`);
        lines.push(afterPeriod(x.a, res.r, x.n, true) + (Hnd.fromPeriod(x.a, res.r, x.n).ok ? '' : ' Choose another a.'));
      }
      put(got, `Measured c = ${G(c)}.`, lines.map((t) => h('span', { class: 'src' }, t)));
    };
    const drawShor = () => {
      const x = setup();
      if (x.bad) { put(info, x.bad); cv.setAttribute('aria-label', 'The chance of each measurement. Nothing to draw yet.'); }
      else {
        const gap = x.Q / x.r, peaks = Array.from({ length: x.r }, (_, k) => Math.round(k * gap));
        put(info, `Q = ${G(x.Q)}. It is the first power of two that is at least N × N. The measurement gives one whole number c from 0 to ${G(x.Q - 1)}.`,
          h('span', { class: 'src' }, `The chance is highest near ${list(peaks.map(G))}. The peaks are ${Number.isInteger(gap) ? G(gap) : gap.toFixed(1)} apart, which is Q divided by the period.`));
        cv.setAttribute('aria-label', `The chance of each measurement. It is highest near ${list(peaks.map(G))}.`);
      }
      paint(x); drawGot(x);
    };
    const measure = () => {
      const x = setup(); if (x.bad) return;
      const c = Hnd.pickFrom(x.P, Lib.fairInt(2 ** 30) / 2 ** 30);
      S.shor.last = c; S.shor.tries += 1; if (Hnd.periodFromMeasure(c, x.Q, x.a, x.n).r) S.shor.hits += 1;
      changed('shor.last'); drawShor();
    };
    K.live((path) => { if (path === 'shor.n' || path === 'shor.a') { S.shor.last = -1; S.shor.tries = 0; S.shor.hits = 0; drawShor(); } });
    redraw = drawShor;
    drawRec(); doPow(); drawLadder(-1);
    setTimeout(drawShor, 0);
    return [
      h('section', { class: 'card tool' },
        h('h3', { tabindex: '-1' }, 'First, record a message'),
        p('Do this in the first week, and read it weeks later in the Break part. Ask a classmate to type a short message here while you look away. Keep it harmless, such as what they ate for lunch.'),
        h('div', { class: 'field' }, h('label', { for: 'harvest-message' }, 'A classmate’s short message'), msg),
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: doRecord }, 'Lock it and forget the message')),
        recOut,
        p('The page makes a small RSA key, locks the message with the public half, and throws away the private half. The key has only 25 or 26 bits. It protects nothing, as you will see.', 'hint')),
      h('section', { class: 'card tool' },
        h('h3', {}, 'Check your working'),
        p('This tool does the four steps from Step 2 for any small N. Check your answers for N = 21 and for N = 15 with a = 14. Then try keys of your own.'),
        h('div', { class: 'row' },
          h('div', { style: 'flex:0 1 11rem' }, field('N', 'pow.n', { inputmode: 'numeric' })),
          h('div', { style: 'flex:0 1 11rem' }, field('a', 'pow.a', { inputmode: 'numeric' }))),
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: doPow }, 'Find the period')),
        powOut),
      h('section', { class: 'card tool' },
        h('h3', {}, 'How fast does the slow part grow?'),
        p('Here are six keys, from 8 bits to 26 bits. Each is two primes multiplied together.'),
        ladTable,
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: doLadder }, 'Count the multiplications for each key')),
        ladOut,
        h('p', { class: 'note' }, 'This search is not the best attack with an ordinary computer. The best one known is the number field sieve. In February 2020 a team used it to factor ', out(SRC.rsa250, 'RSA-250'), ', a number with 250 digits. It took about 2,700 core-years of computing. A 2,048-bit key has 617 digits. Find out whether a larger number has been factored since.'),
        field('Why does a longer key defeat this search? What would have to change for it to fail?', 'ladder.note', { area: true, rows: 3 })),
      h('section', { class: 'card tool' },
        h('h3', {}, 'What a quantum computer would measure'),
        p('A quantum computer does not try the powers one by one. It puts every power into one superposition, lets them interfere, and is then measured. The measurement gives one number, c. Some values of c are far more likely than others, and the likely ones are spaced evenly. The spacing depends on the period.'),
        h('div', { class: 'row' },
          h('div', { style: 'flex:0 1 9rem' }, pick('N', 'shor.n', SMALL)),
          h('div', { style: 'flex:0 1 9rem' }, field('a', 'shor.a', { inputmode: 'numeric' }))),
        info,
        cv,
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: measure }, 'Measure once')),
        got,
        tally,
        h('p', { class: 'note' }, 'This page is an ordinary computer. To draw the chances it first found the period the slow way, which it can do only because N is tiny. So it shows what the measurement looks like and what is done with it. It shows nothing about speed. In May 2025, ', out(SRC.gidney, 'Craig Gidney estimated'), ' that a 2,048-bit key could be broken in under a week by a quantum computer with fewer than a million noisy qubits. The estimate in 2019 was 20 million. Estimates published in 2026 are lower again, each for a different design of machine. Find the newest one, and what it assumes.'),
        field('Why is one measurement sometimes not enough? What does the ordinary computer still have to do?', 'shor.note', { area: true, rows: 3 })),
    ];
  };

  // ---------- Step 4, part 2: the inventory ----------
  const invPart = () => {
    const rows = h('ol', { class: 'irows' });
    const sum = h('div', { class: 'out', 'aria-live': 'polite' });
    const notes = [];
    const drawNote = (i) => { const r = S.inv.rows[i]; if (notes[i]) notes[i].textContent = r.kind ? Hnd.judge(r.kind, 0, 0, []).text : ''; };
    const drawSum = () => {
      const f = filled(), n = (ks) => f.filter((r) => ks.includes(r.kind)).length;
      put(sum, `${f.length} row${f.length === 1 ? '' : 's'} filled in. Aim for at least 8.`,
        f.length ? h('span', { class: 'src' }, `A copy made today can be read later: ${n(['kx'])}. Signatures to replace in time: ${n(['sig'])}. Already moved: ${n(['kxpq', 'sigpq'])}. Not expected to need replacing: ${n(['sym', 'hash'])}. Not known yet: ${n(['unknown'])}.`) : null);
    };
    const drawRows = () => {
      notes.length = 0;
      put(rows, S.inv.rows.map((x, i) => {
        notes[i] = p('', 'hint');
        return h('li', { class: 'irow' },
          h('span', { class: 'n' }, 'Row ' + (i + 1)),
          h('div', { class: 'grid' },
            field('What uses cryptography', `inv.rows.${i}.what`),
            pick('Kind', `inv.rows.${i}.kind`, KIND),
            field('Algorithm or name, as found', `inv.rows.${i}.alg`),
            field('Years it must stay private', `inv.rows.${i}.years`, { type: 'number', inputmode: 'numeric', min: 0, max: 150 }),
            pick('Who must act', `inv.rows.${i}.who`, WHO),
            field('Where I found this out', `inv.rows.${i}.src`)),
          notes[i]);
      }));
      S.inv.rows.forEach((x, i) => drawNote(i));
    };
    K.live((path) => { const m = /^inv\.rows\.(\d+)\./.exec(path); if (m) { drawNote(Number(m[1])); drawSum(); } });
    drawRows(); drawSum();
    return [
      h('section', { class: 'stack' },
        h('h3', { tabindex: '-1' }, 'List every place'),
        h('p', {}, 'In November 2026, ', out(SRC.mas, 'MAS proposed'), ' that financial institutions in Singapore start the same way: list each place where cryptography is used, before planning anything. Make that list for your own apps and credentials. Add the keeper’s kinds of record from Step 1.'),
        p('On this page, classical means a public-key algorithm built on factoring or on discrete logarithms: RSA, Diffie-Hellman and elliptic curves. New means one of the post-quantum algorithms. Hybrid means both together.')),
      h('section', { class: 'card' },
        h('h3', {}, 'The kinds'),
        K.table(['Kind', 'Names you may find', 'What a large quantum computer does'], [
          ['Key exchange: classical', 'RSA, Diffie-Hellman, ECDH, X25519', 'Breaks it. A copy of the data made today can be read then.'],
          ['Key exchange: hybrid or new', 'ML-KEM, X25519MLKEM768, PQ3', 'No attack is known.'],
          ['Signature: classical', 'RSA, ECDSA, Ed25519', 'Breaks it. From then on a signature can be forged. A signature hides nothing, so copying one today gains nothing.'],
          ['Signature: new', 'ML-DSA, SLH-DSA', 'No attack is known.'],
          ['Symmetric encryption', 'AES, ChaCha20', 'Weakens it in theory. It is not broken.'],
          ['Hash or password hash', 'SHA-256, Argon2', 'Weakens it in theory. It is not broken.'],
        ]),
        h('p', { class: 'hint' }, 'NIST’s report ', out(SRC.ir, 'IR 8547'), ' lists the algorithms that it plans to retire. It says that it does not expect to move away from its symmetric standards, which include hash functions. Its ', out(SRC.faq, 'questions and answers'), ' say that AES with a 128-bit key will stay secure for decades.')),
      h('details', {},
        h('summary', {}, 'Where to look'),
        h('ul', { class: 'plain' },
          h('li', {}, h('b', {}, 'A website. '), 'A desktop browser can show the details of a secure connection in its developer tools. Look for the name of the key exchange. A name such as X25519MLKEM768 is a hybrid: X25519 is the classical half and MLKEM768 is the new half.'),
          h('li', {}, h('b', {}, 'A messaging app. '), 'Its maker usually publishes how messages are protected. Search for the app’s name with the words security overview or protocol.'),
          h('li', {}, h('b', {}, 'A device. '), 'The maker’s security guide says how stored files are encrypted, and how backups are.'),
          h('li', {}, h('b', {}, 'A password. '), 'The password itself is not something that a quantum computer breaks. Ask how the login travels, and how the service stores the password.'),
          h('li', {}, h('b', {}, 'An identity app, a bank app, a card with a chip. '), 'Read what the provider publishes. If it says nothing, choose Could not find out. That is a finding, and it becomes a question in your plan.')),
        p('Read and ask only. Do not scan, probe or test a service to find these answers.', 'hint')),
      h('section', { class: 'stack' },
        h('h3', {}, 'My inventory'),
        rows,
        h('div', { class: 'row' }, h('button', { class: 'btn quiet', type: 'button', onclick: () => { if (S.inv.rows.length >= 20) return; S.inv.rows.push(row()); changed('inv.add'); drawRows(); drawSum(); } }, 'Add a row')),
        sum),
    ];
  };

  // ---------- Step 4, part 3: the plan ----------
  const planPart = () => {
    const sums = h('div', {});
    const lines = h('ol', { class: 'irows' });
    const drawSums = () => {
      const y = whole(S.plan.y), z = zs(), f = filled();
      if (y === null || z.some((v) => v === null)) { put(sums, h('div', { class: 'out' }, 'Type y and three guesses for z to see the sums.')); return; }
      const at = f.filter((r) => r.kind === 'kx' || r.kind === 'sig');
      if (!at.length) { put(sums, h('div', { class: 'out' }, f.length ? 'No row of your inventory uses a classical key exchange or a classical signature yet.' : 'Fill in the Inventory part first.')); return; }
      const cell = (bad, late, v) => [' ', h('span', { class: bad ? 'flag' : 'fine' }, bad ? late : 'In time'), ` if z = ${v}.`];
      put(sums, h('ul', { class: 'plain sums' }, at.map((r) => {
        const x = whole(r.years) || 0;
        return h('li', {}, h('b', {}, `${r.i + 1}. ${text(r.what)}. `), r.kind === 'kx'
          ? [`x + y = ${x} + ${y} = ${x + y}.`, z.map((v) => cell(Hnd.worry(x, y, v), 'At risk', v))]
          : [`A signature, so only y counts: y = ${y}.`, z.map((v) => cell(y > v, 'Too late', v))]);
      })));
    };
    const drawLines = () => put(lines, S.plan.lines.map((x, i) => h('li', { class: 'irow' },
      h('span', { class: 'n' }, 'Line ' + (i + 1)),
      h('div', { class: 'grid g2' },
        field('What will change', `plan.lines.${i}.what`),
        field('By when', `plan.lines.${i}.by`, { type: 'date' }),
        field('Who acts', `plan.lines.${i}.who`),
        field('How we will know that it is done', `plan.lines.${i}.done`)))));
    K.live((path) => { if (/^plan\.(y|z\d)$/.test(path)) drawSums(); });
    drawSums(); drawLines();
    return [
      h('section', { class: 'card tool' },
        h('h3', { tabindex: '-1' }, 'When to worry'),
        h('p', {}, 'In 2015 the cryptographer ', out(SRC.mosca, 'Michele Mosca wrote the question as a sum'), '. It uses three numbers of years.'),
        h('ul', { class: 'plain' },
          h('li', {}, h('b', {}, 'x'), ' is how long the secret must stay private. You wrote it for each row.'),
          h('li', {}, h('b', {}, 'y'), ' is how long it takes to change the system.'),
          h('li', {}, h('b', {}, 'z'), ' is how long until a quantum computer can break the key.')),
        p('If x + y is more than z, a copy made today could be read while the secret still matters, and the time to worry is now. Nobody knows z, so make three guesses: soon, in the middle and late.'),
        p('The sum is for rows where a classical key exchange keeps a secret. A classical signature hides nothing, so x drops out, and the change is too late only when y is more than z. A record that must be trusted for decades has to be signed again before then. Every other row gets no sum.'),
        h('div', { class: 'row' },
          h('div', { style: 'flex:0 1 9rem' }, field('y, in years', 'plan.y', { inputmode: 'numeric' })),
          h('div', { style: 'flex:0 1 9rem' }, field('z, soon', 'plan.z1', { inputmode: 'numeric' })),
          h('div', { style: 'flex:0 1 9rem' }, field('z, middle', 'plan.z2', { inputmode: 'numeric' })),
          h('div', { style: 'flex:0 1 9rem' }, field('z, late', 'plan.z3', { inputmode: 'numeric' }))),
        sums,
        h('p', { class: 'note' }, 'Some evidence for your guesses. In 2015 Mosca estimated a 1 in 7 chance that RSA with 2,048 bits would be broken by 2026, and a 1 in 2 chance by 2031. When this page was written, in December 2026, no such break had been made public. ', out(SRC.ir, 'NIST plans'), ' to deprecate RSA and elliptic curves after 2030, which means that they may still be used at some risk, and to disallow them after 2035. ', out(SRC.mas, 'MAS proposed'), ' that financial institutions finish their critical systems by the end of 2030.'),
        field('Why I chose these three guesses for z', 'plan.zwhy', { area: true, rows: 2 })),
      h('section', { class: 'stack' },
        h('h3', {}, 'A dated plan'),
        p('MAS proposed an order for financial institutions: an inventory, then a plan by 31 December 2027, the critical systems by 31 December 2030, and everything else by 31 December 2034. It was a proposal for consultation, not a rule. Write your own plan in the same form. Put first the rows where a copy made today can be read later.'),
        lines,
        h('div', { class: 'row' }, h('button', { class: 'btn quiet', type: 'button', onclick: () => { if (S.plan.lines.length >= 12) return; S.plan.lines.push(line()); changed('plan.add'); drawLines(); } }, 'Add a line')),
        p('A line can be small. Examples: move the family’s scans to a service that states how it protects them, delete the copies that are no longer needed, turn on updates for an old phone, ask one provider a question.', 'hint'),
        p('A line that moves or deletes a record needs two checks, in this order: the copy that is kept opens, and only then is the other one cleared. You write the steps, and the keeper does them.', 'hint')),
      h('section', { class: 'card do' },
        h('h3', {}, 'One question for a provider'),
        p('Choose the row that matters most among those you could not find out. Write one short, polite question to the provider. Send it only if your mentor agrees, and send it once. Write as yourself, not for a school or an organisation.'),
        field('My question', 'plan.ask', { area: true, rows: 3, hint: 'For example: which key exchange protects my data on its way to you, and when do you plan to move to a post-quantum one?' }),
        radios('What happened? Each of these counts.', 'plan.end', ASKED),
        p('If you wrote it and did not send it, add a line to your plan: read again what the provider has published, with a date.', 'hint'),
        field('Where I sent it, and when', 'plan.sent'),
        field('The reply, or that there was none', 'plan.reply', { area: true, rows: 2 })),
    ];
  };

  // ---------- Step 4, part 4: break ----------
  const tryLine = (t, n) => `a = ${t.a}. ` + afterPeriod(t.a, t.r, n);
  const breakPart = () => {
    const log = h('ol', { class: 'plain', 'aria-live': 'polite' });
    const res = h('div', { class: 'out', 'aria-live': 'polite' });
    const drawRes = () => {
      const r = S.toy.rec, b = S.toy.broken;
      if (!r) { put(log); put(res, 'Nothing is recorded. Go to the Maths part and record a message first.'); return; }
      if (!b) { put(res, `Recorded on ${when(r.t)}. Public key: N = ${G(r.n)} and e = ${G(r.e)}.`, h('span', { class: 'wrapnum' }, 'Ciphertext: ' + r.c.join(' '))); return; }
      const d = Hnd.privateKey(b.p, b.q, r.e), days = Math.floor((b.t - r.t) / 86400000);
      put(log, b.tries.map((t) => h('li', {}, tryLine(t, r.n))));
      put(res, `The message was: ${Hnd.decrypt(r.c, r.len, d, r.n)}`,
        h('span', { class: 'src' }, `The primes are ${G(b.p)} and ${G(b.q)}, so the private key is d = ${G(d)}.`),
        h('span', { class: 'src' }, `It took ${G(b.steps)} multiplications and ${took(b.ms)}. The message was recorded on ${when(r.t)} and read on ${when(b.t)}, ${days} day${days === 1 ? '' : 's'} later.`));
    };
    const doBreak = async () => {
      const r = S.toy.rec;
      if (!r || busy) return;
      busy = true; put(log); put(res, 'Searching for a period.');
      const t0 = performance.now(), tries = []; let steps = 0, found = null;
      for (const a of Hnd.BASES) {
        const li = h('li', {}, `a = ${a}. Searching.`); log.append(li);
        const per = await search(a, r.n, (n) => { li.textContent = `a = ${a}. ${G(n)} multiplications so far.`; });
        const f = Hnd.fromPeriod(a, per, r.n); steps += per; tries.push({ a, r: per, why: f.ok ? '' : f.why });
        li.textContent = tryLine(tries[tries.length - 1], r.n);
        if (f.ok) { found = f; break; }
      }
      busy = false;
      if (found && S.toy.rec === r) { S.toy.broken = { p: found.p, q: found.q, tries, steps, ms: Math.round(performance.now() - t0), t: Date.now() }; changed('toy.broken'); }
      drawRes();
    };
    drawRes();
    return [
      h('section', { class: 'card tool' },
        h('h3', { tabindex: '-1' }, 'Read the message you recorded'),
        p('You hold a public key and a ciphertext. You do not hold the private key. Find it.'),
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: doBreak }, 'Break the key')),
        log,
        res,
        p('Nothing about the recording changed while it waited. Only the attacker’s ability changed. For a 2,048-bit key this search is hopeless on any ordinary computer. A large quantum computer would find the period by measuring, as in the Maths part.', 'hint'),
        field('What does this mean for a secret that must last 30 years?', 'toy.note', { area: true, rows: 3 })),
      h('section', { class: 'stack' },
        h('h3', {}, 'Swap with a classmate'),
        p('Give your inventory and your plan to a classmate for fifteen minutes. Their job is to find what is missing or wrong. Then do the same for theirs.'),
        p('Your keeper agreed to this in Step 1. Show these two parts only, and check first that neither says who your keeper is.'),
        h('div', { class: 'card' }, h('fieldset', {}, h('legend', {}, 'Things to try'), ATTACKS.map((b, i) => tick(b, `attack.t${i}`)))),
        h('div', { class: 'card do' },
          field('What my classmate found in mine', 'attack.got', { area: true }),
          field('My report on theirs', 'attack.gave', { area: true, hint: 'Write one thing that is sound, one thing that is missing, and one suggestion. Be kind and useful.' }))),
      h('section', { class: 'card do' },
        h('h3', {}, 'What a plan cannot fix'),
        p('A plan protects what is sent after the keeper carries it out. It cannot protect a copy made last year.'),
        field('Which of the keeper’s records may already have been copied? What can still be done about them?', 'attack.cannot', { area: true, rows: 3 })),
      K.aiLog(),
      h('p', { class: 'hint' }, 'Break only the key on this page. The ', out(CYBER, 'cyber news pathway'), ' has the same rule: use these skills only where you have permission to test.'),
    ];
  };

  const PARTS = [['maths', 'Maths'], ['inventory', 'Inventory'], ['plan', 'Plan'], ['break', 'Break']];
  const PART = { maths: mathsPart, inventory: invPart, plan: planPart, break: breakPart };
  V['build-and-break'] = () => [
    ...stepHead('build-and-break'),
    p('Learn why a key breaks. List where keys are used. Plan the move. Then break a key yourself, and let a classmate attack your plan. This step has four parts.'),
    ...K.parts('build-and-break', 'part', PARTS, PART, 'The four parts of this step'),
  ];

  V.twist = K.twistView();

  V.explain = () => {
    const count = p('', 'hint');
    const drawCount = () => { const n = words(S.page.text); count.textContent = `${n} word${n === 1 ? '' : 's'}. Aim for under 300.`; };
    K.live((path) => { if (path === 'page.text') drawCount(); });
    drawCount();
    return [
      ...stepHead('explain'),
      h('section', { class: 'stack' },
        h('h3', {}, 'One page for the keeper'),
        p('Write for the keeper you met in Step 1. When they finish reading, they should know what to do first and what to ask. Explain every name of an algorithm that you use, or leave it out. For the made-up keeper, an adult or a classmate reads it as the keeper would.'),
        h('div', { class: 'card do' },
          field('My page', 'page.text', { area: true, rows: 10 }),
          count,
          field('What happened when the keeper read it', 'page.tried', { area: true, rows: 2 }),
          field('What I changed afterwards', 'page.changed', { area: true, rows: 2 })),
        h('p', { class: 'note' }, 'Say on the page that it comes from a student and is not professional advice. It is a list of first steps and of questions to put to a provider.')),
      h('section', { class: 'stack' },
        h('h3', {}, 'Explain it from the mathematics'),
        p('Explain to a friend who is not in this class, with paper and N = 15. Take four minutes. Then your mentor changes N or a, and you carry on.'),
        h('ul', { class: 'plain' }, h('li', {}, 'Why a period gives the two primes.'), h('li', {}, 'Why the search is slow on an ordinary computer. Use your own counts.'), h('li', {}, 'What a quantum computer measures, and why one measurement may not be enough.'), h('li', {}, 'What nobody knows yet.')),
        h('div', { class: 'card do' },
          field('The step that was hardest to explain', 'say.hard', { area: true, rows: 2 }),
          field('What I am still unsure of', 'say.unsure', { area: true, rows: 2 }),
          field('I explained it to (initials only)', 'say.to'))),
      h('section', { class: 'stack' },
        h('h3', {}, 'Pass it down'),
        h('div', { class: 'card do' },
          field('Five sentences for a learner in Stage 8: what will break, what will not, and what to do', 'say.young', { area: true, rows: 4 }))),
      h('section', { class: 'stack' },
        h('h3', {}, 'Look again'),
        p('The facts in this mission will change. Set a date to check them, and tell the keeper.'),
        h('div', { class: 'card do' },
          field('The date I will check again', 'say.again', { type: 'date', hint: 'Check NIST’s timeline, what MAS decided, and whether a larger number has been factored.' }))),
      K.aimCard(),
      nextRow('explain'),
    ];
  };

  // ---------- evidence ----------
  const WAYNAME = { wait: 'Wait', replace: 'Replace', both: 'Use both together', own: 'My own way' };
  const count = (n, word) => `${n} ${word}${n === 1 ? '' : 's'}`;
  const day = (v) => (v ? new Date(v + 'T00:00').toLocaleDateString('en-SG', { dateStyle: 'medium' }) : '');
  const record = () => {
    const L = [];
    const add = (...xs) => L.push(...xs);
    const kv = (k, v) => add(`${k}: ${text(v) || '(nothing yet)'}`);
    add('HARVEST NOW, DECRYPT LATER. MY EVIDENCE', `Copied on ${when(Date.now())}`, '');
    add('1 MEET'); kv('The keeper', S.meet.who);
    S.meet.recs.filter((r) => text(r.what)).forEach((r, i) => add(`  Record ${i + 1}: ${text(r.what)}, private for ${text(r.years) || '?'} years`));
    kv('Kept and sent', S.meet.where); kv('What the keeper worries about', S.meet.worry); add(S.meet.story ? `The made-up keeper. Ask first: ${[S.meet.ok2, S.meet.ok3].filter(Boolean).length} of 2 checks ticked` : `Ask first: ${[S.meet.ok1, S.meet.ok2, S.meet.ok3].filter(Boolean).length} of 3 checks ticked`, '');
    add('2 THINK FIRST', S.first.t0 ? `First written on ${when(S.first.t0)}. Last changed on ${when(S.first.t1)}.` : 'Not written yet.');
    kv('Powers of 2 for N = 21', S.first.p21); kv('Period and primes', S.first.f21); kv('N = 15 with a = 14', S.first.bad); kv('My prediction, times for each extra bit', S.first.guess); kv('Why', S.first.why); add('');
    add('3 THREE WAYS'); kv('Wait could go wrong', S.ways.a); kv('Replace could go wrong', S.ways.b); kv('Both together could go wrong', S.ways.c);
    if (text(S.ways.own)) kv('My own way', S.ways.own);
    kv('I chose', WAYNAME[S.ways.pick]); kv('Why', S.ways.why); kv('Why not the others', S.ways.whyNot); kv('A record that cannot be recalled', S.ways.chain); add('');
    add('4 BUILD AND BREAK');
    add(S.ladder.done.length === Hnd.LADDER.length ? 'Multiplications to find the period of 2: ' + S.ladder.done.map((d) => `${d.bits} bits ${G(d.steps)}`).join(', ') + '.' : 'The search has not been counted yet.');
    kv('Why a longer key defeats the search', S.ladder.note);
    add(`Simulated measurement: N = ${S.shor.n}, a = ${text(S.shor.a) || '?'}. Measured ${count(S.shor.tries, 'time')}, and ${S.shor.hits} gave the period.`); kv('Why one measurement may not be enough', S.shor.note);
    const r = S.toy.rec, b = S.toy.broken;
    add(r ? `A message was recorded on ${when(r.t)} under N = ${G(r.n)}.` : 'No message has been recorded yet.');
    if (r) add(b ? `Its key was broken on ${when(b.t)}: ${G(r.n)} = ${G(b.p)} × ${G(b.q)}, after ${G(b.steps)} multiplications and ${count(b.tries.length, 'value')} of a.` : 'Its key has not been broken yet.');
    kv('What this means for a secret of 30 years', S.toy.note);
    const f = filled();
    add(`Inventory: ${count(f.length, 'row')}.`);
    f.forEach((x) => add(`  ${x.i + 1}. ${text(x.what)} | ${kindName(x.kind)} | ${text(x.alg) || '(no name found)'} | private for ${text(x.years) || '?'} years | acts: ${whoName(x.who)} | found: ${text(x.src) || '(not said)'}`));
    add(`The sum: y = ${text(S.plan.y) || '?'}. z = ${[S.plan.z1, S.plan.z2, S.plan.z3].map((v) => text(v) || '?').join(', ')}.`); kv('Why these guesses', S.plan.zwhy);
    const pl = S.plan.lines.filter((l) => text(l.what));
    add(`Plan: ${count(pl.length, 'line')}, ${dated().length} with a date.`);
    pl.forEach((l, i) => add(`  ${i + 1}. ${text(l.what)} | by ${day(l.by) || '(no date)'} | ${text(l.who) || '(no owner)'} | done when: ${text(l.done) || '(not said)'}`));
    kv('My question for a provider', S.plan.ask); kv('What happened', Object.fromEntries(ASKED)[S.plan.end]); kv('Sent', S.plan.sent); kv('The reply', S.plan.reply);
    add(`Swap: tried ${ATTACKS.filter((x, i) => S.attack['t' + i]).length} of ${ATTACKS.length} ways to attack a plan.`); kv('What my classmate found', S.attack.got); kv('My report on theirs', S.attack.gave); kv('What the plan cannot fix', S.attack.cannot);
    K.logLines(add); add('');
    add('5 THE TWIST'); kv('What changed', S.twist.what); kv('Keep', S.twist.keep); kv('Change', S.twist.change); kv('Why', S.twist.why); add('');
    add('6 EXPLAIN AND PASS ON'); add(`For the keeper (${count(words(S.page.text), 'word')}):`, text(S.page.text) || '(nothing yet)'); kv('When the keeper read it', S.page.tried); kv('What I changed', S.page.changed);
    kv('Hardest to explain', S.say.hard); kv('Still unsure of', S.say.unsure); kv('Explained to', S.say.to); kv('For a learner in Stage 8', S.say.young); kv('I will check again on', day(S.say.again)); kv('What I want to make better next', S.say.next); add('');
    add('MENTOR'); kv('Level for reasoning from the mathematics as well as from the tools', K.levelName()); kv('My mentor’s sentence', S.mentor.says); kv('My sentence back', S.mentor.back);
    return L.join('\n');
  };

  V.evidence = K.evidenceView({
    record,
    has: () => [
      ['The keeper’s kinds of record, with a yes if the keeper is real', S.meet.recs.some((x) => text(x.what)) && (S.meet.ok1 || S.meet.story), ''],
      ['Two keys worked by hand', !!text(S.first.p21) && !!text(S.first.bad), ''],
      ['My prediction, made before any help', !!S.first.t0 && !!text(S.first.guess), ''],
      ['The search counted on six keys', S.ladder.done.length === Hnd.LADDER.length, ''],
      ['A simulated measurement that gave the period', S.shor.hits > 0, ''],
      ['A message recorded, and read later by breaking its key', !!S.toy.broken, ''],
      ['An inventory of at least 8 rows', filled().length >= 8, `${filled().length} so far`],
      ['A plan of at least 3 dated lines', dated().length >= 3, `${dated().length} so far`],
      ['One question for a provider, or why there is none', S.plan.end === 'none' || (!!text(S.plan.ask) && !!S.plan.end), ''],
      ['A review given and a review received', !!text(S.attack.got) && !!text(S.attack.gave), ''],
      ['Each use of AI', S.log.some((x) => text(x.ask)), ''],
      ['One page for the keeper, read by the keeper', !!text(S.page.text) && !!text(S.page.tried), ''],
      ['The spoken explanation', !!text(S.say.to), ''],
      ['A date to look again', !!S.say.again, ''],
    ],
  });

  // ---------- mentor notes ----------
  V.mentor = () => [
    ...K.mentorHead(),
    h('section', { class: 'card' },
      h('h3', {}, 'What this mission is for'),
      K.kv([
        ['Learners', 'Stage 11, usually at about age 17. Age is a guide: a learner starts at the stage that fits what they can already do. The circle is the world, and its question is: what should exist, and what should not?'],
        ['Time', 'About 20 hours: 16 planned, and 4 left open for something that happened this term. The hours are a guide. Fit them to your learners and your timetable.'],
        ['Quantum', 'Can I trust secrets and chance? The learner sees why one kind of secret has an end date, and what a measurement gives.'],
        ['Cybersecurity', 'Can I trust it when someone attacks it? Here the attacker is patient: they copy now and read later.'],
        ['Web3', 'Can I trust a stranger with no middleman? A public record cannot be recalled or encrypted again, so many people must agree to move.'],
        ['Ideas', 'Proof, adversaries, chance and agreement.'],
        ['Habit', 'Own it, which is responsibility in practice.'],
        ['Aim', 'What good will I do with it? In Step 6 the learner names what they want to make better next, and for whom.'],
        ['Before this', 'Learners need remainders and highest common factors. Both can be taught in the first hour.'],
      ])),
    h('section', { class: 'card' },
      h('h3', {}, 'A plan for the hours'),
      K.table(['Week', 'Steps', 'Hours', 'What happens'], [
        ['1', 'Meet, Think first', '2.5', 'Interview the keeper. Break two tiny keys by hand. Record a classmate’s message with the first card of the Maths part, so that it can wait for four weeks.'],
        ['2', 'Three ways, Maths', '3', 'Sketch three ways. Check the hand working, count the search and simulate a measurement.'],
        ['3', 'Inventory', '3', 'List at least eight places where cryptography is used, with where each fact was found.'],
        ['4', 'Plan', '2.5', 'Sort the rows and do the sums. Write dated lines. Draft one question for a provider.'],
        ['5', 'Break', '2', 'Break the recorded key and read the message. Swap plans with a classmate.'],
        ['6', 'The twist', '1', 'Give the twist. Learners change the plan.'],
        ['7', 'Explain and pass on', '2', 'One page for the keeper, read by the keeper. Explain from the mathematics.'],
        ['Any', 'Open', '4', 'Something from this term, such as a new standard, a new estimate or a claim in the news.'],
      ], [0, 2]),
      p('With about 10 hours, keep Think first, the first three tools of the Maths part, an inventory of five rows and a plan of three lines. Leave the simulated measurement and the question for a provider for another term.')),
    h('section', { class: 'card' },
      h('h3', {}, 'Answers for Step 2'),
      p('N = 21 and a = 2: the remainders are 2, 4, 8, 16, 11, 1, so the period is 6. Half way along is the third power, which leaves 8. The highest common factor of 7 and 21 is 7, and of 9 and 21 is 3. So 21 = 3 × 7.'),
      p('N = 15 and a = 14: the remainders are 14, 1, so the period is 2. Half way along the remainder is 14, which is one less than N. The highest common factors of 13 and 15, and of 15 and 15, are 1 and 15. Neither is a prime factor. The answer is to choose another a. For a product of two primes, at least half of all choices work.'),
      p('The prediction: about 2. The period can be as large as about half of N, and N doubles with each extra bit. Do not give these out. Learners check their own answers in Step 4.')),
    h('section', { class: 'card' },
      h('h3', {}, 'The twist'),
      p('Give it in week 6, after the swap. Do not announce it earlier. Choose one.'),
      h('ul', { class: 'plain' },
        h('li', {}, h('b', {}, 'A reassuring reply. '), 'A provider answers that everything is encrypted with AES-256, so there is nothing to do. Look for the next question: how is the AES key agreed or wrapped? If that part is RSA or an elliptic curve, a copy made today can still be read later.'),
        h('li', {}, h('b', {}, 'A headline. '), 'A news story says that a quantum computer has broken RSA. Look for a learner who checks the size of the number, who confirmed the result and whether the method grows to real keys, before changing a single date. A real story to practise on is RSA-896, in the last card of these notes.'),
        h('li', {}, h('b', {}, 'No money. '), 'The keeper can change nothing this year that costs money. Look for answers that are free: keep less, keep it for a shorter time, move the oldest records offline, and ask providers for their dates.')),
      p('What to keep: the plan before, the plan after, and the reasons.')),
    h('section', { class: 'card' },
      h('h3', {}, 'The moment that tests the habit'),
      p('A habit is real only when it costs something. Here it costs being right. In the swap, or in a provider’s reply, the learner finds that a row they marked as safe is not, or that advice they already gave the keeper was wrong.'),
      p('A learner who corrects the row, keeps the earlier version in view and tells the keeper what changed has kept the habit. Habits are never scored. Write one sentence about what you saw, and the learner writes one sentence back.'),
      field('My one sentence', 'mentor.says', { area: true, rows: 2 })),
    h('section', { class: 'card' },
      h('h3', {}, 'What to look for'),
      h('ol', { class: 'plain' }, h('li', {}, 'Did the learner do the thinking? The hand working and the AI use log show it.'), h('li', {}, 'Can they explain it and change it? Change N or a while they explain, and ask them to carry on.'), h('li', {}, 'Did they keep the habit when it cost something?')),
      p('This mission gives evidence for one thing a learner can be trusted to do by the end of Stage 12: reason from the mathematics as well as from the tools. A learner who can only repeat that quantum computers break encryption has not shown it. One who can say which keys, why, and what is still unknown has. A level is a permission. You grant it on the evidence, and you can take it back.'),
      K.levelPick('Level for reasoning from the mathematics as well as from the tools')),
    h('section', { class: 'card' },
      h('h3', {}, 'With no devices'),
      p('The four steps work by hand for N = 15, 21, 33 and 35. For the recorded message, a classmate multiplies two primes below 50 and hands over only the product, with a note in a sealed envelope. The envelope is opened when the learner has found both primes. The inventory and the plan work on paper. The count of multiplications can be done for three small keys and drawn as a graph.')),
    h('section', { class: 'card' },
      h('h3', {}, 'Safety and permission'),
      h('ul', { class: 'plain' },
        h('li', {}, 'The keeper says yes before any question is asked. The yes covers the questions, the one-page plan and one classmate who checks the work. A keeper may say no.'),
        h('li', {}, 'The made-up keeper counts in full. Choose it for the whole group if you wish. Then no family or business is asked anything.'),
        h('li', {}, 'Learners ask and read. Nobody logs in to, scans or tests a system that belongs to someone else. The only key that is broken is the one on this page.'),
        h('li', {}, 'No names, account numbers or contents of records go on the page. Kinds of record only.'),
        h('li', {}, 'The recorded message is harmless and made for the task. The page keeps the ciphertext, and after the break it keeps the two primes.'),
        h('li', {}, 'A learner’s page for the keeper is a list of first steps and questions. It is not professional advice, and it says so.'),
        h('li', {}, 'A question goes to a provider only if you agree, once, and in the learner’s own name. A draft, your no, or no row left unknown each counts as much as a question that was sent.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Lessons to draw on'),
      h('ul', { class: 'plain' },
        h('li', {}, out(SRC.h2, 'Securing data'), ' (Better H2 Computing): symmetric and asymmetric encryption, hashing and digital signatures, which the inventory sorts.'),
        h('li', {}, out(CT + 'rules-6', 'Prove it'), ' (SG Computing Thinkers, JC 1 to 2): showing that something cannot be done, which is what reasoning from the mathematics asks for.'),
        h('li', {}, out(CYBER, 'Cyber news pathway'), ': the Grade 12 outcome on new risks and defences, which names post-quantum cryptography, and the rules of play.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Why it is built this way'),
      h('ul', { class: 'plain' },
        h('li', {}, 'The standards exist. In August 2024, NIST published ML-KEM, ML-DSA and SLH-DSA as its first three post-quantum standards (', out(SRC.nist, 'NIST'), ').'),
        h('li', {}, 'The old algorithms have end dates. NIST’s report IR 8547 marks RSA, Diffie-Hellman and the elliptic-curve algorithms as deprecated after 2030 and disallowed after 2035. It says that encrypted data stays at risk because of the “harvest now, decrypt later” threat (', out(SRC.ir, 'NIST IR 8547'), ').'),
        h('li', {}, 'Singapore is asking for an inventory first. On 6 November 2026, MAS published a consultation paper that proposed an inventory of cryptographic assets, a migration plan by 31 December 2027, critical systems by 31 December 2030 and the rest by 31 December 2034 (', out(SRC.mas, 'MAS'), '). CSA has published a Quantum-Safe Handbook and a Quantum Readiness Index (', out(SRC.csa, 'CSA'), ').'),
        h('li', {}, 'The estimates keep falling. In May 2025, Craig Gidney estimated fewer than a million noisy qubits and under a week for a 2,048-bit key, where the 2019 estimate was 20 million qubits (', out(SRC.gidney, 'Gidney'), '). In February 2026 a paper gave fewer than 100,000 qubits, with a different error-correcting code (', out(SRC.webster, 'Webster and others'), '). In October 2026 another gave about 23,000 qubits of a kind called cat qubits, and 3.14 days, on the assumption that one kind of error almost never happens (', out(SRC.cat, 'Pappalardo and others'), '). Each is a calculation about a machine that has not been built. The largest number that a quantum computer has reliably factored this way is 21, in 2012 (', out(SRC.records, 'Wikipedia’s list of records'), ').'),
        h('li', {}, 'The sum is Mosca’s. He wrote that if x + y is more than z, “we have a serious problem today” (', out(SRC.mosca, 'Mosca, 2015'), ').'),
        h('li', {}, 'Hybrid designs are in use. Apple’s PQ3 for iMessage combines elliptic curves with post-quantum encryption (', out(SRC.apple, 'Apple, 2024'), '). Signal added a post-quantum ratchet beside its existing one (', out(SRC.signal, 'Signal, 2025'), '). Chrome moved its hybrid key exchange to ML-KEM (', out(SRC.chrome, 'Google, 2024'), '), and the hybrid groups for TLS 1.3 are in ', out(SRC.rfc, 'RFC 10024'), '.'),
        h('li', {}, 'New algorithms can fail too, which is one reason for hybrids. In July 2022, two researchers at KU Leuven broke SIKE, which had reached the fourth round of NIST’s selection, on a single ordinary processor core (', out(SRC.sike, 'Castryck and Decru'), ').'),
        h('li', {}, 'Ordinary computers get faster too, and their record is still far from real keys. RSA-250, with 250 digits, was factored in February 2020 with about 2,700 core-years of computing (', out(SRC.rsa250, 'the announcement'), '). In September 2026 two larger numbers followed, both with the number field sieve on graphics processors: RSA-260, with 260 digits (', out(SRC.rsa260, 'Lu'), '), and RSA-896, with 270 digits and 896 bits (', out(SRC.rsa896, 'Weis'), '). Both authors write that 2,048-bit keys are not affected, and that 1,024-bit keys are within reach of an organisation with a data centre. So an inventory should give the size of each key. Anyone can check the second result: multiply the two primes in the post, and compare the product with RSA-896.'),
        h('li', {}, 'Public blockchains have begun to plan. In March 2026 a team at Google estimated fewer than half a million qubits, and minutes, for the 256-bit elliptic curve problem, and urged blockchains to move (', out(SRC.babbush, 'Babbush and others'), '). Bitcoin has a proposal for a kind of address that hides the public key until coins are spent. It adds no new signature, and it was still a draft in December 2026 (', out(SRC.bip360, 'BIP 360'), ').')),
      p('Facts and links were checked on 29 and 30 December 2026. This field moves quickly, so check them again by 31 March 2027. The MAS paper was a proposal, and its consultation closed on 23 November 2026. Find out what MAS decided.', 'hint')),
    h('p', {}, h('a', { href: '#start' }, 'Back to the mission')),
  ];

  K.start(V);
})();
