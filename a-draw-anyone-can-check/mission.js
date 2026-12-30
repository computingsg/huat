'use strict';
// A draw anyone can check: one mission page for Stage 9. Everything a learner types stays in S, in this browser.
(() => {
  const STEPS = [
    ['meet', 'Meet', 'Ask a parent what they could check about a ballot. Find one small real draw to run.', 'Meet the people'],
    ['think-first', 'Think first', 'Work out a family’s chances by hand, and make one prediction.'],
    ['three-ways', 'Three ways', 'Sketch three ways to make a draw that people trust. Then choose one.'],
    ['build-and-break', 'Build and break', 'Check the chances. Build the draw. Compare three sources of random numbers. Then cheat.'],
    ['twist', 'The twist', 'Something changes. Your mentor will tell you what.'],
    ['explain', 'Explain and pass on', 'Run the real draw. Write one page for parents. Hand the draw over.'],
  ];
  const MOE_BALLOT = 'https://www.moe.gov.sg/primary/p1-registration/understand-balloting';
  const MOE_DATA = 'https://www.moe.gov.sg/primary/p1-registration/past-vacancies-and-balloting-data';
  const BEACON = 'https://random.colorado.edu/';
  const D10 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
  const SOURCES = [['', 'Choose one'], ['person', 'A person'], ['program', 'A program'], ['quantum', 'A quantum device'], ['dice', 'Dice rolled in front of everyone']];
  const SAME = [['', 'Not yet'], ['yes', 'Yes, the same five winners'], ['no', 'No, not yet']];
  const RUNS = [['slips', 'A draw with numbered slips'], ['prints', 'A draw with fingerprints'], ['stop', 'I did not run it']];
  const BREAKS = [
    'Enter the same entry twice.',
    'Change one character of the list after it is published.',
    'Reveal a different secret.',
    'Choose the public number yourself, as the organiser.',
    'Run the draw twice with the same values. Is the order the same?',
    'Read the code. Find a step that the organiser could bend.',
  ];

  // ---------- state ----------
  const blank = () => ({
    v: 1,
    part: 'chances',
    meet: { who: '', knew: '', check: '', trust: '', draw: '', boss: '', ok1: false, ok2: false, ok3: false },
    first: { group: '', one: '', both: '', guess: '', how: '', t0: 0, t1: 0 },
    ways: { a: '', b: '', c: '', own: '', pick: '', why: '', whyNot: '' },
    sim: { n: '41', k: '22', last: null, why: '' },
    real: { school: '', year: '', phase: '', group: '', places: '', applicants: '', missing: '' },
    draw: { list: Draw.SAMPLE.list, places: '5', secret: '', pub: '', published: null, done: null, claimList: '', claimCommit: '' },
    own: { same: '', bug: '' },
    rand: { person: [], seed: '2027', quantum: '', know1: '', check1: '', know2: '', check2: '', know3: '', check3: '', secretFrom: '', pubFrom: '', why: '' },
    attack: { fav: '', rig: null, pub: '', shuffle: null, caught1: false, caught2: false, fair: '' },
    swap: { t0: false, t1: false, t2: false, t3: false, t4: false, t5: false, got: '', gave: '' },
    log: [{ ask: '', kept: '', threw: '' }],
    twist: { what: '', keep: '', change: '', why: '' },
    run: { how: '', where: '', pub: '', checker: '', said: '', stop: '' },
    parents: { text: '', tried: '', said: '' },
    say: { fail: '', unsure: '', to: '', hand: '', next: '' },
    mentor: { level: '', says: '', back: '' },
  });
  const K = Kit.make({
    key: 'huat-checkable-draw-1', file: 'a-draw-anyone-can-check-evidence.txt', steps: STEPS, blank, stamps: ['first'],
    fix: (s) => { if (!s.log.length) s.log = [{ ask: '', kept: '', threw: '' }]; },
  });
  const { S, h, put, p, out, when, text, field, tick, pick, radios, changed, stepHead, nextRow, CT, CYBER } = K;
  const pc1 = (x) => (x * 100).toFixed(1) + '%';
  const fpr = (label, hex) => h('span', { class: 'fpr' }, h('span', {}, label), h('code', {}, hex));
  const words = (s) => (text(s) ? text(s).split(/\s+/).length : 0);

  const started = {
    meet: () => text(S.meet.knew) || text(S.meet.check) || text(S.meet.draw),
    'think-first': () => text(S.first.group) || text(S.first.one) || text(S.first.guess),
    'three-ways': () => S.ways.pick || text(S.ways.a) || text(S.ways.b) || text(S.ways.c),
    'build-and-break': () => S.sim.last || S.draw.published || S.rand.person.length || S.attack.rig,
    twist: () => text(S.twist.what),
    explain: () => S.run.how || text(S.run.where) || text(S.run.stop) || text(S.parents.text) || text(S.say.hand),
  };

  // ---------- views ----------
  const V = {};

  V.start = K.startView({
    eyebrow: 'Stage 9 mission', title: 'A draw anyone can check',
    lede: 'When a primary school has more applicants than places, a ballot decides who gets in. Work out a family’s chances from the published numbers. Then build a small draw that nobody has to take on trust, because anyone can check it.',
    meta: ['About 20 hours', 'Cybersecurity', 'Web3', 'Quantum', 'Informatics'],
    have: ['A family’s chances in a ballot, worked out by hand and checked by running it 10,000 times.', 'A working draw that anyone can check, used for one real decision.', 'One page that explains it to parents.'],
    forWhom: 'You build it for a parent who cannot see inside a ballot, and for the people in one small draw that you will run.',
    started, hint: 'Do not write full names, phone numbers or passwords on this page.',
  });

  V.meet = () => [
    ...stepHead('meet'),
    p('A draw is fair only when the people in it can believe the result. Start with one of them.'),
    h('section', { class: 'card do' },
      h('h3', {}, 'A parent'),
      p('Find a parent, guardian or neighbour who has registered a child for Primary 1, or will soon. Ask these three questions. Write what they say, even when it is not what you expected.'),
      field('The person (how you know them, not their name)', 'meet.who'),
      field('1. What did you know about how the ballot was run?', 'meet.knew', { area: true }),
      field('2. What would you have liked to check for yourself?', 'meet.check', { area: true }),
      field('3. What would make you trust a draw that you could not watch?', 'meet.trust', { area: true })),
    h('section', { class: 'card do' },
      h('h3', {}, 'A draw of your own'),
      p('Find one draw near you where people care about the result. Keep it small: the order of presentations, who picks a project topic first, or who does which class duty. A draw for money, for a place on a trip or for where someone stays is for the adults in charge. In Step 6 you will run it with the draw that you build.'),
      field('The draw', 'meet.draw'),
      field('The person in charge of it (their role, not their name)', 'meet.boss')),
    h('section', { class: 'card' },
      h('h3', {}, 'Ask first'),
      tick('The person in charge said yes. My draw may decide this.', 'meet.ok1'),
      tick('Everyone in the draw will be told how it works before it is run.', 'meet.ok2'),
      tick('Nobody pays to enter, and I will use entry numbers, not names.', 'meet.ok3')),
    h('p', { class: 'hint' }, 'MOE explains the Primary 1 ballot on its page ', out(MOE_BALLOT, 'Understand how balloting works'), '.'),
    nextRow('meet'),
  ];

  V['think-first'] = () => {
    const stamp = p('', 'hint');
    const showStamp = () => { stamp.textContent = S.first.t0 ? `First written on ${when(S.first.t0)}.` + (S.first.t1 - S.first.t0 > 60000 ? ` Last changed on ${when(S.first.t1)}.` : '') + ' Your evidence keeps both times.' : ''; };
    K.live((path) => { if (path.startsWith('first.')) showStamp(); });
    showStamp();
    return [
      ...stepHead('think-first'),
      p('Do this step alone, on paper. Use no program and no AI tool. It takes about 30 minutes.'),
      h('section', { class: 'card' },
        h('h3', {}, 'How the ballot decides'),
        p('When a school has more applicants than places in a phase, the places go to these groups, in this order.'),
        h('ol', { class: 'plain' },
          h('li', {}, 'Singapore Citizens living within 1 km of the school'),
          h('li', {}, 'Singapore Citizens living 1 km to 2 km away'),
          h('li', {}, 'Singapore Citizens living more than 2 km away'),
          h('li', {}, 'Permanent Residents living within 1 km'),
          h('li', {}, 'Permanent Residents living 1 km to 2 km away'),
          h('li', {}, 'Permanent Residents living more than 2 km away')),
        p('The first group that does not fit goes to a ballot for the places that are left. MOE runs the ballot centrally by computer, and says that everyone in it has an equal chance.'),
        h('p', { class: 'hint' }, 'MOE gives two worked examples on ', out(MOE_BALLOT, 'Understand how balloting works'), '. Read them first.')),
      h('section', { class: 'card do' },
        h('h3', {}, 'A school to work out'),
        p('These numbers are made up. In one phase, a school has 60 places and 104 applicants.'),
        K.table(['Group', 'Applicants'], [['Singapore Citizens living within 1 km', '38'], ['Singapore Citizens living 1 km to 2 km away', '41'], ['Singapore Citizens living more than 2 km away', '15'], ['Permanent Residents', '10']], [1]),
        field('1. Which group goes to the ballot, and for how many places?', 'first.group'),
        field('2. What is the chance that one family in that ballot gets a place?', 'first.one'),
        p('For question 3, picture the ballot as a pack of cards, one card for each child in it. The pack is shuffled well, and the top cards get the places, one each.'),
        field('3. Two friends are both in that ballot. What is the chance that both get a place?', 'first.both', { hint: 'Show your working on paper, and keep the paper.' })),
      h('section', { class: 'card do' },
        h('h3', {}, 'One prediction'),
        field('In Step 4 you will run this ballot 10,000 times. In how many of them will one named family get a place?', 'first.guess', { type: 'number', inputmode: 'numeric', min: 0, max: 10000, hint: 'Write one number. You will compare it with the real count.' })),
      h('section', { class: 'card do' },
        h('h3', {}, 'One idea'),
        field('How could a draw be run so that someone who was not there can be sure it was fair?', 'first.how', { area: true })),
      stamp,
      nextRow('think-first'),
    ];
  };

  V['three-ways'] = () => [
    ...stepHead('three-ways'),
    p('There is more than one way to make people trust a draw. Sketch how each of these would work for your own draw. Then choose one.'),
    h('div', { class: 'ways' },
      h('section', { class: 'card' }, h('h3', {}, 'In front of everyone'), p('Numbered slips go into a box. Someone draws them while the entrants watch.'), field('What could go wrong?', 'ways.a', { area: true, rows: 2 })),
      h('section', { class: 'card' }, h('h3', {}, 'By someone we trust'), p('One person or office runs a program in private and announces the result.'), field('What could go wrong?', 'ways.b', { area: true, rows: 2 })),
      h('section', { class: 'card' }, h('h3', {}, 'So that anyone can check'), p('The list and the fingerprint of a secret are published first. The secret is revealed afterwards, and anyone can repeat the draw. The practice draw in Step 4 works this way.'), field('What could go wrong?', 'ways.c', { area: true, rows: 2 }))),
    field('A fourth way of your own, if you have one', 'ways.own'),
    h('section', { class: 'card do' },
      radios('The way I choose for my own draw', 'ways.pick', [['watch', 'In front of everyone'], ['trust', 'By someone we trust'], ['check', 'So that anyone can check'], ['own', 'My own way']]),
      field('Why this one?', 'ways.why', { area: true, rows: 2 }),
      field('Why not the others?', 'ways.whyNot', { area: true, rows: 2 })),
    nextRow('three-ways'),
  ];

  // ---------- Step 4, part 1: chances ----------
  const chancesPart = () => {
    const exact = h('div', { class: 'out', 'aria-live': 'polite' });
    const res = h('div', { class: 'out', 'aria-live': 'polite' });
    const real = h('div', { class: 'out', 'aria-live': 'polite' });
    const nk = () => [Math.floor(Number(S.sim.n)), Math.floor(Number(S.sim.k))];
    const valid = (n, k) => n >= 2 && n <= 5000 && k >= 1 && k <= n;
    const drawExact = () => {
      const [n, k] = nk();
      if (!valid(n, k)) { put(exact, 'Type 2 to 5,000 entries, and no more places than entries.'); return; }
      const c = Draw.chances(n, k);
      put(exact, `One entry gets a place: ${k} in ${n}, which is ${pc1(c.one)}.`, h('span', { class: 'src' }, `Two named entries both get places: ${pc1(c.both)}. At least one of the two does: ${pc1(c.atLeastOne)}.`));
    };
    const drawRes = () => {
      const r = S.sim.last;
      put(res, r && r.runs
        ? [`Entry 1 got a place in ${Lib.group(r.one)} of ${Lib.group(r.runs)} ballots, which is ${pc1(r.one / r.runs)}. Entries 1 and 2 both got places in ${Lib.group(r.both)}, which is ${pc1(r.both / r.runs)}.`,
          h('span', { class: 'src' }, `That was ${r.k} places among ${r.n} entries.` + (text(S.first.guess) !== '' ? ` In Step 2 you predicted ${S.first.guess}.` : ''))]
        : 'Press the button to run the ballot 10,000 times.');
    };
    const drawReal = () => {
      const n = Math.floor(Number(S.real.applicants)), k = Math.floor(Number(S.real.places));
      put(real, valid(n, k) ? `In that ballot, each applicant had ${k} chances in ${n}, which is ${pc1(k / n)}.` : 'Type the two numbers to see the chance.');
    };
    const go = () => {
      const [n, k] = nk();
      if (!valid(n, k)) { put(res, 'Type 2 to 5,000 entries, and no more places than entries.'); return; }
      S.sim.last = Draw.simulate(n, k, 10000); changed('sim.last'); drawRes();
    };
    K.live((path) => { if (path.startsWith('sim.')) drawExact(); if (path.startsWith('real.')) drawReal(); });
    drawExact(); drawRes(); drawReal();
    return [
      h('section', { class: 'card tool' },
        h('h3', { tabindex: '-1' }, 'Check your answers'),
        p('This tool does two things. It works out the exact chance. It also runs the ballot many times with fair random numbers and counts what happened.'),
        h('div', { class: 'row' },
          h('div', { style: 'flex:0 1 11rem' }, field('Entries in the ballot', 'sim.n', { type: 'number', inputmode: 'numeric', min: 2, max: 5000 })),
          h('div', { style: 'flex:0 1 11rem' }, field('Places', 'sim.k', { type: 'number', inputmode: 'numeric', min: 1, max: 5000 }))),
        exact,
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: go }, 'Run the ballot 10,000 times')),
        res,
        field('The count and the exact chance differ a little. Why?', 'sim.why', { area: true, rows: 2 })),
      h('section', { class: 'card do' },
        h('h3', {}, 'One real school'),
        h('p', {}, 'MOE publishes the numbers for each school and each phase of a past year, on ', out(MOE_DATA, 'Vacancies and balloting data'), '. Find a school near you and one phase in which a ballot was held. The page gives the year, who the ballot was for, the places in the ballot and the applicants in it.'),
        h('div', { class: 'row' },
          h('div', { style: 'flex:1 1 14rem' }, field('School', 'real.school')),
          h('div', { style: 'flex:0 1 8rem' }, field('Year', 'real.year', { type: 'number', inputmode: 'numeric', min: 2000, max: 2100 })),
          h('div', { style: 'flex:0 1 8rem' }, field('Phase', 'real.phase'))),
        h('div', { class: 'row' },
          h('div', { style: 'flex:1 1 20rem' }, field('Who the ballot was for', 'real.group', { hint: 'For example: Singapore Citizen children who live within 1 km of the school.' }))),
        h('div', { class: 'row' },
          h('div', { style: 'flex:0 1 11rem' }, field('Places in the ballot', 'real.places', { type: 'number', inputmode: 'numeric', min: 1 })),
          h('div', { style: 'flex:0 1 11rem' }, field('Applicants in it', 'real.applicants', { type: 'number', inputmode: 'numeric', min: 1 }))),
        real,
        field('What do these numbers not tell a family?', 'real.missing', { area: true, rows: 2 })),
    ];
  };

  // ---------- Step 4, part 2: the practice draw ----------
  const drawPart = () => {
    const info = p('', 'hint');
    const said = p('', 'flag');
    const pub = h('div', { class: 'out', 'aria-live': 'polite' });
    const res = h('div', { class: 'stack', 'aria-live': 'polite' });
    const now = () => { const c = Draw.cleanList(S.draw.list); return { ...c, places: Math.floor(Number(S.draw.places)), secret: text(S.draw.secret), pub: text(S.draw.pub) }; };
    const drawInfo = () => { const c = now(); put(info, `${c.entries.length} entries.`, c.dup.length ? h('span', { class: 'flag' }, ` Entered more than once: ${c.dup.join(', ')}.`) : null); };
    const drawPub = () => {
      const P = S.draw.published;
      put(pub, P
        ? [h('b', {}, `Published on ${when(P.t)}`), fpr('Fingerprint of the list', P.listPrint), fpr('Commitment, which is the fingerprint of the secret', P.commitment),
          h('span', { class: 'src' }, 'For a real draw, post these two lines where nobody can quietly change them, such as a printed notice or a photo in the group chat.')]
        : 'Nothing is published yet.');
    };
    const drawRes = () => {
      const d = S.draw.done;
      if (!d) { put(res); return; }
      put(res,
        d.ok ? p('The list and the secret match what was published.', 'fine') : d.flags.map((f) => p(f + ' This draw does not count.', 'flag')),
        d.noPub ? p('No public number was added. The organiser could have tried many secrets before publishing. See the Break part.', 'note warn') : null,
        fpr('Seed', d.seed),
        K.table(['Place', 'Entry', 'Score starts with'], d.order.slice(0, 40).map((e, i) => [String(i + 1), e, d.scores[i]]), [0]),
        d.order.length > 40 ? p(`And ${d.order.length - 40} more.`, 'hint') : null,
        p(`The first ${d.places} win: ${d.order.slice(0, d.places).join(', ')}.`, 'big'));
      res.querySelectorAll('tr').forEach((tr, i) => { if (i >= 1 && i <= d.places) tr.className = 'win'; });
      res.querySelectorAll('td:nth-child(3)').forEach((td) => { td.className = 'mono'; });
    };
    const publish = () => {
      const c = now();
      said.textContent = '';
      if (c.entries.length < 2) { said.textContent = 'Write at least two entries first.'; return; }
      if (c.dup.length) { said.textContent = 'Each entry must appear once. Fix the list first.'; return; }
      if (!c.secret) { said.textContent = 'The organiser needs a secret first.'; return; }
      S.draw.published = { listPrint: Draw.listPrint(c.entries), commitment: Draw.commitment(c.secret), n: c.entries.length, t: Date.now() };
      S.draw.done = null; changed('draw.published'); drawPub(); drawRes();
    };
    const reveal = () => {
      const c = now(), P = S.draw.published;
      said.textContent = '';
      const want = { listPrint: text(S.draw.claimList).toLowerCase() || (P && P.listPrint), commitment: text(S.draw.claimCommit).toLowerCase() || (P && P.commitment) };
      if (!want.listPrint || !want.commitment) { said.textContent = 'Publish first. If the fingerprints are not public before the draw, nobody can tell whether the list or the secret was changed.'; return; }
      if (!(c.places >= 1 && c.places <= c.entries.length)) { said.textContent = 'The number of places must be from 1 to the number of entries.'; return; }
      const r = Draw.run(c.entries, c.secret, c.pub);
      const flags = [];
      if (r.listPrint !== want.listPrint) flags.push('The list is not the list that was published.');
      if (r.commitment !== want.commitment) flags.push('The secret does not match the commitment that was published.');
      S.draw.done = { t: Date.now(), ok: !flags.length, flags, noPub: !c.pub, places: c.places, seed: r.seed, order: r.order.map((x) => x.entry), scores: r.order.map((x) => x.score.slice(0, 10)) };
      changed('draw.done'); drawRes();
    };
    const FIELDS = ['draw.list', 'draw.places', 'draw.secret', 'draw.pub', 'draw.claimList', 'draw.claimCommit'];
    const fill = (o) => { Object.assign(S.draw, o); changed('draw.fill'); K.sync(FIELDS); said.textContent = ''; drawInfo(); drawPub(); drawRes(); };
    const sample = h('button', { class: 'btn quiet', type: 'button', onclick: () => fill({ list: Draw.SAMPLE.list, places: String(Draw.SAMPLE.places), secret: Draw.SAMPLE.secret, pub: Draw.SAMPLE.pub, published: null, done: null, claimList: '', claimCommit: '' }) }, 'Fill in the sample values');
    const fresh = K.twice('Start a new draw', 'This clears the secret and the result. Press again', () => fill({ secret: '', pub: '', published: null, done: null, claimList: '', claimCommit: '' }));
    const mine = Draw.run(Draw.cleanList(Draw.SAMPLE.list).entries, Draw.SAMPLE.secret, Draw.SAMPLE.pub);
    K.live((path) => { if (path === 'draw.list') drawInfo(); });
    drawInfo(); drawPub(); drawRes();
    return [
      h('section', { class: 'card tool' },
        h('h3', { tabindex: '-1' }, 'The practice draw'),
        p('Everyone can use this one to rehearse. It runs on this page, and you can read exactly how it works.'),
        h('details', { open: true }, h('summary', {}, 'How it works'),
          h('ol', { class: 'plain' },
            h('li', {}, 'The organiser publishes the list of entries. The list has a fingerprint: 64 characters that change completely if one letter of the list changes.'),
            h('li', {}, 'The organiser chooses a secret and publishes only its fingerprint. This is the commitment. The secret can no longer be changed without everyone seeing.'),
            h('li', {}, 'After that, the entrants add a public number that the organiser cannot choose, such as dice rolled in front of them.'),
            h('li', {}, 'The organiser reveals the secret. The seed is the fingerprint of the secret, the public number and the list’s fingerprint together.'),
            h('li', {}, 'Each entry gets a score: the fingerprint of the seed and the entry. The lowest score comes first.'),
            h('li', {}, 'Anyone who repeats steps 4 and 5 gets the same order.'))),
        field('1. The list, with one entry on each line', 'draw.list', { area: true, rows: 6, hint: 'Use entry numbers. The page removes spaces at the ends of lines and blank lines, and puts the entries in order.' }),
        info,
        field('Places to give out', 'draw.places', { type: 'number', inputmode: 'numeric', min: 1 }),
        field('2. The organiser’s secret', 'draw.secret', { hint: 'Any text that nobody else could guess. Keep it hidden until step 4.' }),
        h('div', { class: 'row' },
          h('button', { class: 'btn quiet', type: 'button', onclick: () => fill({ secret: Lib.fairHex(16) }) }, 'Make a secret for me'),
          h('button', { class: 'btn', type: 'button', onclick: publish }, 'Publish the two fingerprints')),
        pub,
        field('3. The public number, added after publishing', 'draw.pub', { hint: 'For a real draw, roll dice in front of the entrants and type what they show.' }),
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: reveal }, 'Reveal the secret and draw')),
        said,
        res,
        h('details', {}, h('summary', {}, 'Checking a draw that someone else ran'),
          p('Type the list, the secret that was revealed and the public number above. Paste the two fingerprints that were published here. Then press the reveal button. You must get the same winners.'),
          field('The list’s fingerprint, as published', 'draw.claimList'),
          field('The commitment, as published', 'draw.claimCommit')),
        h('div', { class: 'row' }, sample, fresh)),
      h('section', { class: 'card do' },
        h('h3', {}, 'Now write it yourself'),
        p('A draw that only one page can run is not checkable. Write the same draw in Python. It has 25 lines.'),
        h('pre', { class: 'code', tabindex: '0', 'aria-label': 'The draw in Python' }, Draw.PYTHON),
        h('ul', { class: 'plain small' },
          h('li', {}, h('code', {}, 'fingerprint'), ' turns any text into 64 characters. The same text always gives the same 64.'),
          h('li', {}, h('code', {}, 'entries.sort()'), ' puts the list in one agreed order, so the order in which people signed up cannot matter.'),
          h('li', {}, h('code', {}, 'commitment'), ' is what the organiser publishes before the draw. It fixes the secret without showing it.'),
          h('li', {}, h('code', {}, 'seed'), ' mixes the secret, the public number and the list. Change any one of them and the seed changes.'),
          h('li', {}, h('code', {}, 'scores.sort()'), ' puts the lowest score first. Nobody can choose a score.')),
        h('p', {}, 'Run it with the sample values. It must print the same list fingerprint and commitment as this page, and these five winners: ', h('b', {}, mine.order.slice(0, Draw.SAMPLE.places).map((x) => x.entry).join(', ')), '. If it does not, your program or your reading of the six steps has a bug. Find it.'),
        pick('Does your program agree with this page?', 'own.same', SAME),
        field('A bug I found on the way, and how I found it', 'own.bug', { area: true, rows: 2 })),
      h('p', { class: 'hint' }, 'A check digit on a barcode is a small cousin of a fingerprint. See ', out(CT + 'codes-5', 'Barcode check'), ' on SG Computing Thinkers. For lists and loops in Python, see ', out('https://computing.sg/bettercomputing/python/', 'Python from zero'), '.'),
    ];
  };

  // ---------- Step 4, part 3: where the numbers come from ----------
  const lucky = {};
  const luckOf = (n) => { if (!lucky[n]) lucky[n] = Lib.luck(n, D10, 200); return lucky[n]; };
  const randomPart = () => {
    const prog = h('div', { class: 'out', 'aria-live': 'polite' });
    const got = p('', 'hint');
    const tbl = h('div', { 'aria-live': 'polite' });
    const lists = () => [['A person', S.rand.person], ['A program', Draw.programDigits(S.rand.seed, 60)], ['A quantum device', Draw.digitsOf(S.rand.quantum)]];
    const drawProg = () => put(prog, Draw.programDigits(S.rand.seed, 60).join('').replace(/(.{10})/g, '$1 ').trim());
    const drawTable = () => {
      got.textContent = `${Draw.digitsOf(S.rand.quantum).length} digits found.`;
      put(tbl, K.table(['Source', 'Digits', 'Neighbours the same', 'Neighbours one apart', 'Best guesser, right'], lists().map(([name, a]) => {
        if (a.length < 20) return [name, String(a.length), 'Needs 20 digits', '', ''];
        const s = Lib.seqStats(a, D10), g = Lib.bestGuess(a, D10);
        return [name, String(s.n), `${s.doubles} (fair: about ${Math.round(s.expectDoubles)})`, `${s.steps} (fair: about ${Math.round(s.expectSteps)})`, `${g.right} of ${g.of} (luck: about ${Math.round(luckOf(a.length))})`];
      }), [1]));
    };
    K.live((path) => { if (path.startsWith('rand.')) { if (path === 'rand.seed') drawProg(); if (['rand.person', 'rand.seed', 'rand.quantum'].includes(path)) drawTable(); } });
    drawProg(); drawTable();
    const two = (n) => [field('Who could know this number before the draw?', `rand.know${n}`, { area: true, rows: 2 }), field('Can anyone check where it came from?', `rand.check${n}`, { area: true, rows: 2 })];
    return [
      h('section', { class: 'stack' },
        h('h3', { tabindex: '-1' }, 'Where do the numbers come from?'),
        p('Your draw needs two numbers that nobody can guess: the organiser’s secret and the public number. Try three places they could come from.')),
      h('section', { class: 'card tool' },
        h('h3', {}, 'A person'),
        p('Tap 60 digits, as randomly as you can.'),
        K.seq('rand.person', D10.map((d) => [d, String(d)]), { max: 60, keys: 'Add a digit' }),
        ...two(1)),
      h('section', { class: 'card tool' },
        h('h3', {}, 'A program'),
        h('p', {}, 'This small program makes each number from the one before: ', h('code', {}, 'next = (last × 48271) mod 2147483647'), '. It turns each number into a digit.'),
        field('Its starting number', 'rand.seed', { type: 'number', inputmode: 'numeric', min: 0 }),
        prog,
        p('Type the same starting number again and you get the same digits. Python’s random module works in this way, with a much longer formula. Its manual says that it should not be used for security. Python’s secrets module starts from numbers that the computer collects for this purpose.', 'hint'),
        ...two(2)),
      h('section', { class: 'card tool' },
        h('h3', {}, 'A quantum device'),
        h('p', {}, 'Since June 2025, NIST, which is the standards institute of the United States, and the University of Colorado Boulder have run a free public service that makes random numbers from pairs of entangled photons. Each value comes with a record that anyone can trace. Open ', out(BEACON, 'the randomness beacon'), ', copy one value and paste it here.'),
        field('A value from the beacon', 'rand.quantum', { area: true, rows: 3, hint: 'The page keeps the characters 0 to 9 and drops the letters a to f. The digits that are left stay fair.' }),
        got,
        p('If you ran real qubits in Stage 8, you can paste digits from that run instead. A quantum simulator does not count. It is a program.', 'hint'),
        ...two(3)),
      h('section', { class: 'card' },
        h('h3', {}, 'The same three checks on each'),
        tbl,
        p('The best guesser is the best of three simple rules: the digit used least so far, the same digit again, and one more than the last digit. Sixty digits is a small test, so each count is rough.', 'hint')),
      h('section', { class: 'card do' },
        h('h3', {}, 'Choose'),
        p('The checks can catch a person. They cannot tell a program from a quantum device. So what matters for your draw?'),
        pick('The organiser’s secret will come from', 'rand.secretFrom', SOURCES),
        pick('The public number will come from', 'rand.pubFrom', SOURCES),
        field('Why?', 'rand.why', { area: true, rows: 3 })),
    ];
  };

  // ---------- Step 4, part 4: cheat ----------
  const breakPart = () => {
    const entries = Draw.cleanList(S.draw.list).entries;
    if (!entries.includes(S.attack.fav)) S.attack.fav = entries[0] || '';
    const rigOut = h('div', { class: 'out', 'aria-live': 'polite' });
    const after = h('div', { class: 'out', 'aria-live': 'polite' });
    const shOut = h('div', { class: 'stack', 'aria-live': 'polite' });
    const drawRig = () => {
      const r = S.attack.rig;
      put(rigOut, r ? [`Secret number ${Lib.group(r.tries)} puts ${r.fav} first.`, h('span', { class: 'src' }, 'The organiser publishes the fingerprint of that secret. Every check passes, and the draw was rigged.')] : 'Choose an entry and press the button.');
      const pubNum = text(S.attack.pub);
      put(after, r && pubNum && entries.includes(r.fav) ? `With the public number ${pubNum}, the same secret puts ${r.fav} in place ${Draw.placeOf(entries, r.secret, pubNum, r.fav)} of ${entries.length}.` : 'Rig the draw first. Then type a public number here.');
    };
    const rig = () => {
      if (entries.length < 2) { put(rigOut, 'Write a list of entries in the Draw part first.'); return; }
      const r = Draw.rig(entries, S.attack.fav);
      S.attack.rig = r ? { fav: S.attack.fav, secret: r.secret, tries: r.tries } : null; changed('attack.rig'); drawRig();
    };
    const drawSh = () => {
      const s = S.attack.shuffle;
      if (!s) { put(shOut, p('Press the button to run each shuffle 60,000 times.', 'muted')); return; }
      const top = Math.max(...s.a, ...s.b);
      const bars = (counts, cls) => h('div', { class: 'bars' }, s.orders.map((o, i) => h('div', { class: 'bar ' + cls }, h('span', {}, o), h('span', {}, h('i', { style: `width:${Math.round((counts[i] / top) * 100)}%` })), h('span', {}, Lib.group(counts[i])))));
      put(shOut, h('div', { class: 'two' }, h('div', { class: 'stack' }, h('b', {}, 'Shuffle A'), bars(s.a, 'a')), h('div', { class: 'stack' }, h('b', {}, 'Shuffle B'), bars(s.b, 'b'))),
        p('Three names can be put in six orders. A fair shuffle gives each order about 10,000 times in 60,000.', 'hint'));
    };
    K.live((path) => { if (path === 'attack.pub' || path === 'attack.fav') drawRig(); });
    drawRig(); drawSh();
    return [
      h('section', { class: 'stack' },
        h('h3', { tabindex: '-1' }, 'Now cheat'),
        p('You are the organiser, and you want a friend to win. Try each of these on the practice draw.')),
      h('section', { class: 'card do' },
        h('h3', {}, 'Change something after publishing'),
        p('Go back to the Draw part. Publish, then change one entry of the list and reveal. Publish again, then change the secret and reveal.'),
        tick('I changed the list after publishing, and the page caught it.', 'attack.caught1'),
        tick('I revealed a different secret, and the page caught it.', 'attack.caught2')),
      h('section', { class: 'card tool' },
        h('h3', {}, 'Choose the secret to suit a friend'),
        p('Suppose there is no public number. Before publishing anything, the organiser can try one secret after another, in private, until a friend comes first.'),
        pick('The entry to favour', 'attack.fav', entries.map((e) => [e, e])),
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: rig }, 'Find a secret that puts this entry first')),
        rigOut,
        field('Now the entrants roll dice after the fingerprint is published. Type what they rolled', 'attack.pub'),
        after,
        p('The organiser had to fix the secret before the dice were rolled. That is why the order of the steps matters.', 'hint')),
      h('section', { class: 'card tool' },
        h('h3', {}, 'A shuffle that looks fair'),
        p('Many draws shuffle the list and take the top. Here are two shuffles. One of them is not fair.'),
        h('pre', { class: 'code', tabindex: '0', 'aria-label': 'Two shuffles in Python' }, 'import secrets\n\ndef shuffle_a(names):\n    n = len(names)\n    for i in range(n):\n        j = secrets.randbelow(n)        # any position\n        names[i], names[j] = names[j], names[i]\n\ndef shuffle_b(names):\n    n = len(names)\n    for i in range(n - 1, 0, -1):\n        j = secrets.randbelow(i + 1)    # a position from 0 to i\n        names[i], names[j] = names[j], names[i]'),
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: () => { S.attack.shuffle = Draw.compareShuffles(60000); changed('attack.shuffle'); drawSh(); } }, 'Run each on A, B, C 60,000 times')),
        shOut,
        field('Which shuffle is fair? How could you tell without running it?', 'attack.fair', { area: true, rows: 3, hint: 'Count how many different ways each shuffle can go for three names. Can that number be shared equally among six orders?' }),
        h('p', { class: 'note' }, 'This has happened. In 2010, Microsoft’s browser choice screen in Europe was meant to list five browsers in random order. Rob Weir, an engineer at IBM, ran its code 10,000 times. Internet Explorer came fifth in half of them. The code had shuffled the list by sorting it with random comparisons.')),
      h('section', { class: 'stack' },
        h('h3', {}, 'Swap with a classmate'),
        p('Give your own Python draw to a classmate for fifteen minutes. Their job is to rig it or break it. Then try to break theirs.'),
        h('div', { class: 'card' }, h('fieldset', {}, h('legend', {}, 'Things to try'), BREAKS.map((b, i) => tick(b, `swap.t${i}`)))),
        h('div', { class: 'card do' },
          field('What my classmate found in my draw', 'swap.got', { area: true }),
          field('My report on theirs', 'swap.gave', { area: true, hint: 'Write one thing that works, one thing that failed, and one suggestion. Be kind and useful.' }))),
      K.aiLog(),
      h('p', { class: 'hint' }, 'Rig only practice draws, and a classmate’s after they say yes. The ', out(CYBER, 'cyber news pathway'), ' has the same rule: use these skills only where you have permission to test.'),
    ];
  };

  const PARTS = [['chances', 'Chances'], ['draw', 'Draw'], ['random', 'Randomness'], ['break', 'Break']];
  const PART = { chances: chancesPart, draw: drawPart, random: randomPart, break: breakPart };
  V['build-and-break'] = () => [
    ...stepHead('build-and-break'),
    p('Check your sums. Build the draw. Find out where its numbers should come from. Then try to cheat. This step has four parts.'),
    ...K.parts('build-and-break', 'part', PARTS, PART, 'The four parts of this step'),
  ];

  V.twist = K.twistView();

  V.explain = () => {
    const count = p('', 'hint');
    const drawCount = () => { const n = words(S.parents.text); count.textContent = `${n} word${n === 1 ? '' : 's'}. Aim for under 250.`; };
    K.live((path) => { if (path === 'parents.text') drawCount(); });
    drawCount();
    return [
      ...stepHead('explain'),
      h('section', { class: 'stack' },
        h('h3', {}, 'Run the real draw'),
        p('Run the draw that you found in Step 1. An entrant must be able to check the result without your help. Two of the ways in Step 3 pass that test.'),
        h('ul', { class: 'plain' },
          h('li', {}, h('b', {}, 'In front of everyone, with numbered slips. '), 'Write each entry number on a slip, and fold every slip the same way. An entrant checks the slips against the list as they go into a box. Mix the box in front of the entrants, draw one slip for each place, and put none back.'),
          h('li', {}, h('b', {}, 'So that anyone can check, with fingerprints. '), 'Use your own program if it agrees with this page. If it does not yet, use the practice draw of Step 4. Publish first. Roll the dice in front of the entrants. Then reveal.')),
        p('Do not run it if the person in charge says no, if a tick in Step 1 is no longer true, or if your own tests of the draw fail. Write what you decided, and why. That finishes this part too.'),
        h('div', { class: 'card do' },
          radios('What I did. Each of these counts.', 'run.how', RUNS),
          field('What I published or pinned up before the draw, where and when', 'run.where', { hint: 'The numbered list, or the two fingerprints.' }),
          field('How the slips were drawn or the public number was made, and who saw it', 'run.pub'),
          field('An entrant who checked the result without my help (initials only)', 'run.checker'),
          field('What they said', 'run.said', { area: true, rows: 2 }),
          field('If I did not run it: what I decided, and why', 'run.stop', { area: true, rows: 2 }))),
      h('section', { class: 'stack' },
        h('h3', {}, 'One page for parents'),
        p('Write for the parent you met in Step 1. They should be able to check the sample draw with your page and a phone, without you in the room.'),
        h('div', { class: 'card do' },
          field('My explanation', 'parents.text', { area: true, rows: 9 }),
          count,
          field('What happened when the parent tried it', 'parents.tried', { area: true, rows: 2 }),
          field('What I changed afterwards', 'parents.said', { area: true, rows: 2 })),
        h('p', { class: 'note' }, 'A clever draw that a parent cannot check is not finished. If they got stuck, change the explanation or change the draw.')),
      h('section', { class: 'stack' },
        h('h3', {}, 'Say it aloud'),
        p('Explain your draw to a friend who is not in this class. Take three minutes. Then change one thing while your mentor watches.'),
        h('ul', { class: 'plain' }, h('li', {}, 'What a family’s chance was, and how you know.'), h('li', {}, 'Why the organiser cannot choose the winners.'), h('li', {}, 'One way you rigged it, and what stopped that.'), h('li', {}, 'What you are still unsure of.')),
        h('div', { class: 'card do' },
          field('The cheat I will show', 'say.fail', { area: true, rows: 2 }),
          field('What I am still unsure of', 'say.unsure', { area: true, rows: 2 }),
          field('I explained it to (initials only)', 'say.to'))),
      h('section', { class: 'stack' },
        h('h3', {}, 'Hand it over'),
        h('div', { class: 'card do' },
          field('A note for the person who runs this draw next time', 'say.hand', { area: true, rows: 4, hint: 'Say what to publish and when, how to make the public number, and how anyone can check the result.' }))),
      K.aimCard(),
      nextRow('explain'),
    ];
  };

  // ---------- evidence ----------
  const RUN_NAME = Object.fromEntries(RUNS);
  const NAME = { watch: 'In front of everyone', trust: 'By someone we trust', check: 'So that anyone can check', own: 'My own way' };
  const src = (v) => (SOURCES.find((s) => s[0] === v && v) || ['', '(nothing yet)'])[1];
  const record = () => {
    const L = [];
    const add = (...xs) => L.push(...xs);
    const kv = (k, v) => add(`${k}: ${text(v) || '(nothing yet)'}`);
    add('A DRAW ANYONE CAN CHECK. MY EVIDENCE', `Copied on ${when(Date.now())}`, '');
    add('1 MEET'); kv('The parent', S.meet.who); kv('What they knew', S.meet.knew); kv('What they wanted to check', S.meet.check); kv('What would earn their trust', S.meet.trust);
    kv('My own draw', S.meet.draw); kv('In charge', S.meet.boss); add(`Ask first: ${[S.meet.ok1, S.meet.ok2, S.meet.ok3].filter(Boolean).length} of 3 checks ticked`, '');
    add('2 THINK FIRST', S.first.t0 ? `First written on ${when(S.first.t0)}. Last changed on ${when(S.first.t1)}.` : 'Not written yet.');
    kv('The group in the ballot', S.first.group); kv('One family’s chance', S.first.one); kv('Both friends', S.first.both); kv('My prediction, of 10,000', S.first.guess); kv('How to be sure a draw was fair', S.first.how); add('');
    add('3 THREE WAYS'); kv('In front of everyone could go wrong', S.ways.a); kv('By someone we trust could go wrong', S.ways.b); kv('So that anyone can check could go wrong', S.ways.c);
    if (text(S.ways.own)) kv('My own way', S.ways.own);
    kv('I chose', NAME[S.ways.pick]); kv('Why', S.ways.why); kv('Why not the others', S.ways.whyNot); add('');
    add('4 BUILD AND BREAK');
    const r = S.sim.last;
    add(r && r.runs ? `Chances: ${r.k} places among ${r.n} entries. Exact ${pc1(r.k / r.n)}. In ${Lib.group(r.runs)} ballots, entry 1 got a place ${Lib.group(r.one)} times and entries 1 and 2 both did ${Lib.group(r.both)} times.` : 'Chances: the ballot has not been run yet.');
    kv('Why the count and the exact chance differ', S.sim.why);
    add(`A real school: ${text(S.real.school) || '(nothing yet)'}, year ${text(S.real.year) || '?'}, phase ${text(S.real.phase) || '?'}, ${text(S.real.places) || '?'} places in the ballot, ${text(S.real.applicants) || '?'} applicants in it.`); kv('Who the ballot was for', S.real.group); kv('What the numbers do not tell a family', S.real.missing);
    const P = S.draw.published, d = S.draw.done;
    add(P ? `Practice draw published on ${when(P.t)}. List ${P.listPrint}. Commitment ${P.commitment}.` : 'Practice draw: nothing published yet.');
    if (d) add(`Drawn on ${when(d.t)}. ${d.ok ? 'The list and the secret matched what was published.' : d.flags.join(' ')}${d.noPub ? ' No public number.' : ''}`, `Secret revealed: ${text(S.draw.secret)}. Public number: ${text(S.draw.pub) || '(none)'}. Seed ${d.seed}.`, `Winners: ${d.order.slice(0, d.places).join(', ')}.`);
    add(`My own program agrees with the page: ${(SAME.find((x) => x[0] === S.own.same) || SAME[0])[1]}.`); kv('A bug I found', S.own.bug);
    [['A person', S.rand.person], ['A program', Draw.programDigits(S.rand.seed, 60)], ['A quantum device', Draw.digitsOf(S.rand.quantum)]].forEach(([name, a], i) => {
      if (a.length >= 20) { const s = Lib.seqStats(a, D10), g = Lib.bestGuess(a, D10); add(`${name}: ${s.n} digits, ${s.doubles} neighbours the same, ${s.steps} one apart, best guesser ${g.right} of ${g.of}.`); } else add(`${name}: fewer than 20 digits.`);
      kv('  Who could know it', S.rand['know' + (i + 1)]); kv('  Can anyone check it', S.rand['check' + (i + 1)]);
    });
    add(`Secret from: ${src(S.rand.secretFrom)}. Public number from: ${src(S.rand.pubFrom)}.`); kv('Why', S.rand.why);
    add(`Caught by the page: a changed list ${S.attack.caught1 ? 'yes' : 'not tried'}, a changed secret ${S.attack.caught2 ? 'yes' : 'not tried'}.`);
    add(S.attack.rig ? `Rigged with no public number: secret number ${S.attack.rig.tries} put ${S.attack.rig.fav} first.` : 'Rigging: not tried yet.');
    if (S.attack.shuffle) add(`Shuffle A, per order: ${S.attack.shuffle.a.join(' ')}. Shuffle B: ${S.attack.shuffle.b.join(' ')}.`);
    kv('Which shuffle is fair', S.attack.fair);
    add(`Swap: tried ${BREAKS.filter((b, i) => S.swap['t' + i]).length} of ${BREAKS.length} ways to break it.`); kv('What my classmate found', S.swap.got); kv('My report on theirs', S.swap.gave);
    K.logLines(add); add('');
    add('5 THE TWIST'); kv('What changed', S.twist.what); kv('Keep', S.twist.keep); kv('Change', S.twist.change); kv('Why', S.twist.why); add('');
    add('6 EXPLAIN AND PASS ON'); kv('The real draw', RUN_NAME[S.run.how]); kv('Published or pinned up, where and when', S.run.where); kv('The slips or the public number', S.run.pub); kv('Checked by', S.run.checker); kv('What they said', S.run.said);
    if (S.run.how === 'stop' || text(S.run.stop)) kv('My decision not to run it', S.run.stop);
    add(`For parents (${words(S.parents.text)} words):`, text(S.parents.text) || '(nothing yet)'); kv('When the parent tried it', S.parents.tried); kv('What I changed', S.parents.said);
    kv('The cheat I showed', S.say.fail); kv('Still unsure of', S.say.unsure); kv('Explained to', S.say.to); kv('Note for the next person', S.say.hand); kv('What I want to make better next', S.say.next); add('');
    add('MENTOR'); kv('Level for shipping software with tests and a review from someone else', K.levelName()); kv('My mentor’s sentence', S.mentor.says); kv('My sentence back', S.mentor.back);
    return L.join('\n');
  };

  V.evidence = K.evidenceView({
    record,
    has: () => [
      ['The chance calculation, by hand and by running it', !!text(S.first.one) && !!S.sim.last, ''],
      ['The numbers for one real school', text(S.real.places) !== '' && text(S.real.applicants) !== '', ''],
      ['The practice draw, published and revealed', !!(S.draw.done && S.draw.done.ok), ''],
      ['My own program, which agrees with the page', S.own.same === 'yes', ''],
      ['Three sources of random numbers, compared', S.rand.person.length >= 20 && !!text(S.rand.why), ''],
      ['Two ways to cheat, tried', !!S.attack.rig && !!S.attack.shuffle, ''],
      ['The real draw, checked by an entrant, or my written decision to stop', S.run.how === 'stop' ? !!text(S.run.stop) : !!text(S.run.checker), ''],
      ['One page for parents, tried on a parent', !!text(S.parents.text) && !!text(S.parents.tried), ''],
      ['My first attempt, made before any help', !!S.first.t0, ''],
      ['A review given and a review received', !!text(S.swap.got) && !!text(S.swap.gave), ''],
      ['Each use of AI', S.log.some((x) => text(x.ask)), ''],
      ['The spoken explanation', !!text(S.say.to), ''],
    ],
  });

  // ---------- mentor notes ----------
  V.mentor = () => [
    ...K.mentorHead(),
    h('section', { class: 'card' },
      h('h3', {}, 'What this mission is for'),
      K.kv([
        ['Learners', 'Stage 9, usually at about age 15. Age is a guide: a learner starts at the stage that fits what they can already do. The circle is Singapore, and its question is: can it be trusted at scale?'],
        ['Time', 'About 20 hours: 16 planned, and 4 left open for something that happened this term. The hours are a guide. Fit them to your learners and your timetable.'],
        ['Cybersecurity', 'Can I trust it when someone attacks it? Here the attacker is the organiser.'],
        ['Web3', 'Can I trust a stranger with no middleman? A commitment and a public record replace the trusted person.'],
        ['Quantum', 'Can I trust secrets and chance? The learner asks where a number that nobody can guess comes from.'],
        ['Informatics', 'Can I trust my own reasoning, written as steps? Two programs must agree, and one shuffle is wrong.'],
        ['Ideas', 'Chance, proof, adversaries and agreement.'],
        ['Habit', 'Build for someone, which is care in practice.'],
        ['Aim', 'What good will I do with it? In Step 6 the learner names what they want to make better next, and for whom.'],
        ['Returning case', 'The fair draw. It follows Scissors paper stone in Stage 1, Roll a passphrase in Stage 4 and Two qubits in Stage 8. This is its last visit.'],
      ])),
    h('section', { class: 'card' },
      h('h3', {}, 'A plan for the hours'),
      K.table(['Week', 'Steps', 'Hours', 'What happens'], [
        ['1', 'Meet, Think first', '2', 'Interview a parent. Find a real draw. Work out the chances by hand.'],
        ['2', 'Three ways, Chances', '2', 'Sketch three ways. Check the hand answers by running the ballot, and with MOE’s published numbers.'],
        ['3', 'Draw', '2.5', 'Use the practice draw. Write the same draw in Python until the two agree.'],
        ['4', 'Randomness', '2', 'Compare a person, a program and a quantum device.'],
        ['5', 'Break', '2.5', 'Rig the draw. Compare two shuffles. Swap with a classmate.'],
        ['6', 'The twist', '1.5', 'Give the twist. Learners change the design.'],
        ['7', 'The real draw', '2', 'Publish, roll, reveal. One entrant checks the result.'],
        ['8', 'Explain and pass on', '1.5', 'One page for parents, tried on a parent. Explain aloud. Hand over.'],
        ['Any', 'Open', '4', 'Something from this term, such as a draw or a ballot in the news.'],
      ], [0, 2]),
      p('With about 10 hours, keep Think first, the Draw part, the rigging tool in the Break part and the real draw. Leave the Python program and the comparison of random numbers for another term.')),
    h('section', { class: 'card' },
      h('h3', {}, 'Answers for Step 2'),
      p('The 38 citizens within 1 km take 38 places. The 41 citizens living 1 km to 2 km away go to the ballot for the 22 places left. One family has 22 chances in 41, about 54%. Both friends get places with chance 22/41 × 21/40, about 28%. In 10,000 ballots, one family gets a place about 5,370 times.'),
      p('The sum for both friends needs the pack of cards of question 3, in which every set of 22 children is as likely as any other. A draw can give each entry the same chance and still not treat every pair alike. The draw on paper below is one.'),
      p('Do not give these out. Learners check their own answers in Step 4.')),
    h('section', { class: 'card' },
      h('h3', {}, 'The twist'),
      p('Give it in week 6, after the swap. Do not announce it earlier. Choose one.'),
      h('ul', { class: 'plain' },
        h('li', {}, h('b', {}, 'A late entry. '), 'After the fingerprints are published, one entrant was left off the list by mistake. Look for a rule that was agreed before the draw, or a new publication that everyone can see. A quiet change to the list fails.'),
        h('li', {}, h('b', {}, 'No reveal. '), 'The organiser says that the secret is lost. Perhaps they did not like the result. Look for designs that survive this, such as two organisers who each commit to a secret, or a rule published in advance for what happens next.'),
        h('li', {}, h('b', {}, 'Three hundred entries. '), 'The draw is now for a whole level, and results must be explained in more than one language. Look for what must change in the list, the checking and the page for parents.')),
      p('What to keep: the design before, the design after, and the reasons.')),
    h('section', { class: 'card' },
      h('h3', {}, 'The moment that tests the habit'),
      p('A habit is real only when it costs something. Here it costs pride. The learner has built something clever, and the parent from Step 1 cannot follow it. Watch what the learner does next.'),
      p('A learner who rewrites the page, or simplifies the draw so that the parent can check it, has kept the habit. Habits are never scored. Write one sentence about what you saw, and the learner writes one sentence back.'),
      field('My one sentence', 'mentor.says', { area: true, rows: 2 })),
    h('section', { class: 'card' },
      h('h3', {}, 'What to look for'),
      h('ol', { class: 'plain' }, h('li', {}, 'Did the learner do the thinking? The hand calculation and the AI use log show it.'), h('li', {}, 'Can they explain it and change it? Ask for one change while you watch.'), h('li', {}, 'Did they keep the habit when it cost something?')),
      p('This mission gives evidence for one thing a learner can be trusted to do by the end of Stage 10: ship software with tests and a review from someone else. The test is that two programs agree. The review is the classmate’s attack. A level is a permission. You grant it on the evidence, and you can take it back.'),
      K.levelPick('Level for shipping software with tests and a review from someone else')),
    h('section', { class: 'card' },
      h('h3', {}, 'With no devices'),
      p('A sealed envelope does the work of the fingerprint. The organiser writes a secret number from 1 to 100, seals it and signs across the flap. The envelope is pinned up where all can see. The entrants roll dice for the public number. Then the envelope is opened. Add the two numbers and count that many places round the numbered list. The entry where the count stops gets the first place, and the entries after it on the list get the other places. Learners can still try to cheat, and can still work out the chances by hand.'),
      p('Keep this draw for practice. It gives places to entries that stand together on the list, so two entries far apart never both get one. For the real draw on paper, use the numbered slips of Step 6.')),
    h('section', { class: 'card' },
      h('h3', {}, 'Safety and permission'),
      h('ul', { class: 'plain' },
        h('li', {}, 'The real draw needs the yes of the person in charge, and entrants who know how it works. Without both, the learner does not run it, and a written decision to stop finishes that part. Keep the stakes small: an order, a turn or a topic. No learner’s draw decides money, a place on a trip or where someone stays.'),
        h('li', {}, 'Nobody pays to enter. A draw that people pay to enter is a lottery, and learners do not run one.'),
        h('li', {}, 'Use entry numbers, not names.'),
        h('li', {}, 'This mission does not test MOE’s ballot. It uses MOE’s published rules and numbers to practise working out chances.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Lessons to draw on'),
      h('ul', { class: 'plain' },
        h('li', {}, out(CT + 'codes-5', 'Barcode check'), ' (SG Computing Thinkers, Secondary 3 to 4): a check digit catches a change, which is the idea behind a fingerprint.'),
        h('li', {}, out('https://computing.sg/bettercomputing/python/', 'Python from zero'), ' and ', out('https://computing.sg/bettercomputing/g3/', 'Better G3 Computing'), ': lists, loops and functions for the learner’s own program.'),
        h('li', {}, out(CYBER, 'Cyber news pathway'), ': the Grade 9 outcome on a threat model, and the rules of play.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Why it is built this way'),
      h('ul', { class: 'plain' },
        h('li', {}, 'The ballot is real and the numbers are public. MOE says that computerised balloting is conducted centrally and that all applicants in a ballot have an equal chance (', out(MOE_BALLOT, 'MOE'), '). It publishes the places and applicants in each ballot (', out(MOE_DATA, 'MOE data'), ').'),
        h('li', {}, 'A random order can be wrong without anyone meaning it. In 2010 a test of Microsoft’s browser choice screen found Internet Explorer in fifth place half the time (', out('https://www.computerworld.com/article/1440228/microsoft-s-eu-ballot-fails-to-randomize-browser-order.html', 'Computerworld'), ').'),
        h('li', {}, 'Public dice are used for real decisions. Colorado audits its elections by checking a random sample of paper ballots. The seed that picks the sample is made by rolling 20 ten-sided dice at a public meeting (', out('https://www.sos.state.co.us/pubs/elections/RLA/faqs.html', 'Colorado Secretary of State'), ').'),
        h('li', {}, 'A public quantum source exists. In June 2025, NIST and the University of Colorado Boulder opened a beacon that makes random numbers from entangled photons, with a record that anyone can trace (', out('https://www.nist.gov/node/1883571', 'NIST'), ').'),
        h('li', {}, 'Python’s manual warns that its random module “should not be used for security purposes” (', out('https://docs.python.org/3/library/random.html', 'Python documentation'), ').')),
      p('Facts and links were checked on 29 December 2026. Check them again by 30 June 2027.', 'hint')),
    h('p', {}, h('a', { href: '#start' }, 'Back to the mission')),
  ];

  K.start(V);
})();
