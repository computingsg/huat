'use strict';
// Scissors paper stone: one mission page for Stage 1. It is written for the adult who leads, and the child works on paper.
(() => {
  const STEPS = [
    ['meet', 'Meet', 'Play for fun. Then the child asks the partner: may I write down your moves?', 'Meet the partner'],
    ['think-first', 'Think first', 'The child guesses ten throws with no help, and counts the right guesses.'],
    ['three-ways', 'Three ways', 'Look at three ways to guess. The child chooses one to try.', 'Three ways to guess'],
    ['build-and-break', 'Build and break', 'Tally 20 throws. Make a guessing chart. Test it. Then try to break it.'],
    ['twist', 'The twist', 'A new partner arrives. It is not a person.'],
    ['explain', 'Explain and pass on', 'The child says how they know, and when they were guessing.'],
  ];
  const { MOVES, NAME } = Sps;
  const CAP = { s: 'Scissors', p: 'Paper', t: 'Stone' };
  const WHO = [['', 'Choose'], ['classmate', 'A classmate'], ['sibling', 'A brother or sister'], ['buddy', 'An older buddy'], ['adult', 'A parent or another adult']];
  const HOPE = { yes: 'Yes', no: 'No', unsure: 'I am not sure' };
  const WAYS = { fav: 'The favourite', same: 'Same again', next: 'What comes next', own: 'A way of my own' };
  const FAV = [['s', 'Scissors'], ['p', 'Paper'], ['t', 'Stone'], ['none', 'There is no clear favourite']];
  const THREE = [['', 'Choose'], ['s', 'Scissors'], ['p', 'Paper'], ['t', 'Stone']];
  const NUM10 = { type: 'number', inputmode: 'numeric', min: 0, max: 10 };
  const POPBOTS = 'https://robots.media.mit.edu/wp-content/uploads/sites/7/2019/02/EAAI-WilliamsR.25.pdf';
  const NUFFIELD = 'https://www.nuffieldfoundation.org/sites/default/files/files/NUFFIELD_FOUNDATION_CUoP_SUMMARY_REPORT.pdf';

  // ---------- state ----------
  const blank = () => ({
    v: 1,
    part: 'tally',
    meet: { who: '', asked: false, cards: false },
    first: { right: '', how: '', hope: '', t0: 0, t1: 0 },
    ways: { next: '', pick: '', own: '', why: '' },
    tally: [],
    fav: '',
    start: '',
    chart: { s: '', p: '', t: '' },
    test: [],
    right: '',
    right2: '',
    noticed: '',
    brk: { seen: '', seenSaid: '', asked: false, other: '', otherSaid: '' },
    die: { a: [], right: '', b: [], said: '' },
    say: { know: '', guess: '', to: '', home: false, homeSaid: '', next: '' },
    kept: { tally: false, chart: false, die: false },
    mentor: { level: '', says: '', back: '' },
  });
  const K = Kit.make({
    key: 'huat-scissors-paper-stone-1', file: 'scissors-paper-stone-what-we-kept.txt', steps: STEPS, blank, stamps: ['first'],
    labels: { evidence: 'What we kept' },
  });
  const { S, h, put, p, out, when, text, field, tick, pick, radios, changed, stepHead, nextRow, CT } = K;

  // ---------- small pieces ----------
  // A move, drawn as the child draws it.
  const mark = (m) => h('span', { class: 'mv mv-' + m, role: 'img', 'aria-label': NAME[m] }, m === 's' ? 'V' : '');
  const named = (m) => { const e = mark(m); e.classList.add('sp'); return [e, CAP[m]]; };
  const row = (a, label) => h('ol', { class: 'throws', 'aria-label': label || 'Throws, in order' }, a.map((m) => h('li', {}, mark(m))));
  const times = (n) => (n === 1 ? '1 time' : `${n} times`);
  const list = (ms) => ms.map((m) => NAME[m]).join(ms.length > 2 ? ', ' : ' and ').replace(/, ([^,]*)$/, ' and $1');
  // The starting guess: the favourite, or the move that the child picked when two tied for most.
  const favOf = () => S.start || (S.fav && S.fav !== 'none' ? S.fav : Sps.favourites(S.tally)[0] || '');
  const favLine = (a) => {
    const c = Sps.counts(a), f = Sps.favourites(a);
    if (!f.length) return '';
    return f.length === 1 ? `${CAP[f[0]]} came most: ${c[f[0]]} of ${a.length}.` : `No single favourite: ${list(f)} each came ${times(c[f[0]])}.`;
  };
  const countRows = (a) => { const c = Sps.counts(a); return K.table(['Move', 'Times'], MOVES.map((m) => [named(m), c[m]]), [1]); };
  // A list of throws that is tapped in. With a die, the page can roll too.
  const throws = (path, o) => {
    const shown = h('ol', { class: 'throws', id: 'f-' + path.replace(/\./g, '-'), 'aria-label': 'What has been tapped in' });
    const count = p('', 'hint');
    const said = p('', 'hint');
    const draw = () => {
      const a = K.getp(path);
      put(shown, a.length ? a.map((m) => h('li', {}, mark(m))) : h('li', { class: 'none' }, 'Nothing yet.'));
      count.textContent = `${a.length} of ${o.max}`;
    };
    const push = (m) => { const a = K.getp(path); if (a.length >= o.max) return false; a.push(m); return true; };
    const add = (m) => () => { if (push(m)) { said.textContent = ''; changed(path); draw(); } };
    const undo = () => { const a = K.getp(path); if (a.length) { a.pop(); said.textContent = ''; changed(path); draw(); } };
    const roll = () => { const d = Lib.fairInt(6) + 1; if (push(Sps.dieMove(d))) { said.textContent = `The die shows ${d}. That is ${NAME[Sps.dieMove(d)]}.`; changed(path); draw(); } };
    const rollRest = () => { let any = false; while (push(Sps.dieMove(Lib.fairInt(6) + 1))) any = true; if (any) { said.textContent = ''; changed(path); draw(); } };
    draw();
    return h('div', { class: 'seqbox' },
      h('div', { class: 'keys', role: 'group', 'aria-label': 'Add a throw' }, MOVES.map((m) => h('button', { type: 'button', class: 'key wide', onclick: add(m) }, mark(m), CAP[m]))),
      o.die ? h('div', { class: 'row' }, h('button', { type: 'button', class: 'btn quiet', onclick: roll }, 'No die? Roll one for me'), h('button', { type: 'button', class: 'linkish', onclick: rollRest }, 'Roll the rest')) : null,
      o.die ? said : null,
      shown,
      h('div', { class: 'row' }, count, h('button', { type: 'button', class: 'linkish', onclick: undo }, 'Undo the last one'), K.twice('Clear', 'Press again to clear', () => { K.setp(path, []); said.textContent = ''; changed(path); draw(); }, 'linkish')));
  };

  const started = {
    meet: () => S.meet.who || S.meet.asked,
    'think-first': () => text(S.first.right) !== '' || text(S.first.how),
    'three-ways': () => S.ways.next || S.ways.pick,
    'build-and-break': () => S.tally.length || S.chart.s || text(S.right) !== '' || text(S.brk.seen) !== '',
    twist: () => S.die.a.length || text(S.die.said),
    explain: () => text(S.say.know) || text(S.say.guess),
  };

  // ---------- views ----------
  const V = {};

  V.start = K.startView({
    eyebrow: 'Stage 1 mission', title: 'Scissors paper stone',
    lede: 'Can you guess a friend’s next move? The child tallies a partner’s 20 throws, looks for a pattern, and makes a paper chart that guesses. Then the next partner is a die.',
    meta: ['About 8 hours', 'Half-hour sessions', 'A child and a partner', 'Quantum', 'AI'],
    haveTitle: 'What the child will have at the end',
    have: ['A tally of a partner’s 20 throws.', 'A paper chart that guesses the next throw.', 'What happened when the child tried to guess a die.'],
    forWhom: 'This page is for the adult who leads: a teacher, a parent or a volunteer. The child needs no screen.',
    extra: () => h('section', { class: 'card' },
      h('h3', {}, 'You need'),
      h('ul', { class: 'plain' }, h('li', {}, 'Paper and a pencil.'), h('li', {}, 'Three small cards for each child.'), h('li', {}, 'One die, for the last sessions.'))),
    started, hint: 'Choose the kind of partner, not a name. This page keeps no names.',
  });

  V.meet = () => [
    ...stepHead('meet'),
    p('Play scissors paper stone for fun first, for a few minutes.'),
    h('section', { class: 'card' },
      h('h3', {}, 'The game'),
      p('Two players say “scissors, paper, stone” together, and each shows a hand on “stone”.'),
      h('ul', { class: 'plain' }, h('li', {}, 'Scissors cut paper.'), h('li', {}, 'Paper covers stone.'), h('li', {}, 'Stone blunts scissors.'))),
    h('section', { class: 'card do' },
      h('h3', {}, 'Ask first'),
      p('The child asks the partner: “May I write down your moves? I want to try to guess them.”'),
      p('If the partner says no, the child thanks them and asks someone else. Nobody has to give a reason.'),
      pick('The partner is', 'meet.who', WHO),
      tick('The child asked, and the partner said yes.', 'meet.asked')),
    h('section', { class: 'card do' },
      h('h3', {}, 'Make three guess cards'),
      h('p', {}, 'The child draws one move on each card: ', mark('s'), ' for scissors, ', mark('p'), ' for paper and ', mark('t'), ' for stone.'),
      p('The child uses the same three marks for the tally later.'),
      tick('The three cards are made.', 'meet.cards')),
    nextRow('meet'),
  ];

  V['think-first'] = () => {
    const stamp = p('', 'hint');
    const showStamp = () => { stamp.textContent = S.first.t0 ? `First written on ${when(S.first.t0)}.` + (S.first.t1 - S.first.t0 > 60000 ? ` Last changed on ${when(S.first.t1)}.` : '') + ' The record keeps both times.' : ''; };
    K.live((path) => { if (path.startsWith('first.')) showStamp(); });
    showStamp();
    return [
      ...stepHead('think-first'),
      p('The child tries to guess the partner’s throws with no help.'),
      h('section', { class: 'card' },
        h('h3', {}, 'Ten rounds'),
        h('ol', { class: 'plain' },
          h('li', {}, 'The child chooses a guess card and puts it face down.'),
          h('li', {}, 'The partner throws.'),
          h('li', {}, 'Turn the card over. If it matches the throw, the guess was right.')),
        p('The card goes face down so that nobody can change a guess after the throw, and the partner cannot see it before.')),
      h('section', { class: 'card do' },
        field('Right guesses, out of 10', 'first.right', NUM10),
        field('Ask: how did you choose your guesses? Write the child’s words.', 'first.how', { area: true, rows: 2 }),
        radios('Ask: if you count your partner’s moves first, will you guess better?', 'first.hope', Object.entries(HOPE))),
      p('A guess with nothing behind it is right about 3 times in 10.', 'out'),
      stamp,
      nextRow('think-first'),
    ];
  };

  V['three-ways'] = () => {
    const ex = Sps.EXAMPLE, c = Sps.counts(ex), r = Sps.rules(ex), last = ex[ex.length - 1];
    return [
      ...stepHead('three-ways'),
      p(`Here are ${ex.length} throws from a made-up partner. Read them aloud together, from left to right.`),
      row(ex, 'The made-up partner’s throws'),
      h('section', { class: 'card do' },
        radios('Ask: what will this partner throw next?', 'ways.next', MOVES.map((m) => [m, CAP[m]]))),
      p('Here are three ways to guess. For this partner, each one gives a different answer.'),
      h('div', { class: 'ways' },
        h('section', { class: 'card' }, h('h3', {}, WAYS.fav), p('Count each move. Guess the one that came most.'), h('p', {}, `Stone came ${c.t} times out of ${ex.length}, so guess `, mark('t'), '.')),
        h('section', { class: 'card' }, h('h3', {}, WAYS.same), p('Guess the move that was just thrown.'), h('p', {}, `The last throw was ${NAME[last]}, so guess `, mark(last), '.')),
        h('section', { class: 'card' }, h('h3', {}, WAYS.next), p('Look at the last throw. Ask what came after it before.'), h('p', {}, `The last throw was ${NAME[last]}. Before this, ${NAME[r[last].best[0]]} came after ${NAME[last]} ${times(r[last].most)} out of ${r[last].n}. So guess `, mark(r[last].best[0]), '.'))),
      p('This partner repeats stone, stone, scissors, paper. So the next throw is paper, and only the third way finds it. Real partners are less tidy.'),
      h('section', { class: 'card do' },
        radios('Ask: which way will you try first with your partner?', 'ways.pick', Object.entries(WAYS)),
        field('If the child has a way of their own, write it here.', 'ways.own'),
        field('Ask: why that way? Write the child’s words.', 'ways.why', { area: true, rows: 2 })),
      nextRow('three-ways'),
    ];
  };

  // ---------- Step 4, part 1: the tally ----------
  const tallyPart = () => {
    const box = h('div', { class: 'stack', 'aria-live': 'polite' });
    const draw = () => {
      const a = S.tally;
      put(box, a.length ? [countRows(a), a.length < 20 ? p(`${20 - a.length} more to go.`, 'hint') : p(favLine(a), 'out')] : p('Nothing tapped in yet.', 'hint'));
    };
    K.live((path) => { if (path === 'tally') draw(); });
    draw();
    return [
      h('h3', {}, 'Tally 20 throws'),
      h('section', { class: 'card' },
        h('h3', {}, 'On paper'),
        h('ol', { class: 'plain' },
          h('li', {}, 'The child draws a row of 20 boxes.'),
          h('li', {}, 'The partner plays 20 real rounds, against you or against the child.'),
          h('li', {}, 'After each round, the child draws the partner’s throw in the next box: ', mark('s'), ', ', mark('p'), ' or ', mark('t'), '.'),
          h('li', {}, 'Then the child counts each move with tally marks, and circles the one that came most.'),
          h('li', {}, 'The child draws a starting guess: the favourite. If two moves tie for most, the child picks one of them now, and draws a star beside it.'))),
      h('section', { class: 'card tool' },
        h('h3', {}, 'Tally keeper'),
        p('This part is for you. Tap in the 20 throws in order. It checks the child’s counting, and it helps with the chart in the next part.'),
        throws('tally', { max: 20 }),
        box),
      h('section', { class: 'card do' },
        radios('The child found that the partner’s favourite is', 'fav', FAV),
        pick('The child’s starting guess', 'start', THREE),
        tick('The row of boxes and the tally are kept on paper.', 'kept.tally')),
    ];
  };

  // ---------- part 2: the chart ----------
  const ruleLine = (m, r) => {
    if (!r.n) return `After ${NAME[m]}: nothing came after it in these throws, so there is no clue.`;
    if (r.best.length === 1) return `After ${NAME[m]}, ${NAME[r.best[0]]} came most: ${r.most} of ${r.n}.`;
    return `After ${NAME[m]}, there is no clear answer: ${list(r.best)} each came ${times(r.most)}.`;
  };
  const nextTable = (a) => {
    const ch = Sps.nextChart(a), r = Sps.rules(a);
    return h('div', { class: 'tablewrap' }, h('table', { class: 'next' },
      h('tr', {}, h('th', {}, ''), MOVES.map((m) => h('th', {}, 'then ', mark(m)))),
      MOVES.map((m) => h('tr', {}, h('th', {}, 'After ', mark(m)), MOVES.map((n) => h('td', { class: r[m].best.length === 1 && r[m].best[0] === n ? 'hit' : null }, ch[m][n]))))));
  };
  const chartPart = () => {
    const a = S.tally;
    return [
      h('h3', {}, 'Make the guessing chart'),
      p('The favourite is one way to guess. The chart is another. It looks at the last throw, and guesses what usually comes next.'),
      h('section', { class: 'card' },
        h('h3', {}, 'On paper'),
        h('ol', { class: 'plain' },
          h('li', {}, 'The child draws a chart with three rows and three columns, like the one below.'),
          h('li', {}, 'Put a finger on the first box of the row of throws. Look at the box after it.'),
          h('li', {}, 'In the chart, find the row for the first move and the column for the move after it. Make one mark there.'),
          h('li', {}, 'Move the finger one box along and do it again, up to the last box.'),
          h('li', {}, 'The child counts the marks in each box, and writes the number. A box with no marks gets 0.'),
          h('li', {}, 'In each row of the chart, circle the biggest number. That is the guess.')),
        p('If numbers tie in a row, the child picks one of those moves now. If a row has no marks, the child uses the starting guess. A star beside a line shows that the child picked it.'),
        p('An older buddy can help here. Twenty throws give 19 marks.')),
      h('section', { class: 'card tool' },
        h('h3', {}, 'The chart from the Tally keeper'),
        a.length < 2 ? p('Tap in the throws in the Tally part first.', 'hint') : [nextTable(a), MOVES.map((m) => p(ruleLine(m, Sps.rules(a)[m])))]),
      h('section', { class: 'card do' },
        h('h3', {}, 'The child’s chart'),
        p('The child writes three lines on paper. Choose the same guesses here.'),
        pick('After scissors, I guess', 'chart.s', THREE),
        pick('After paper, I guess', 'chart.p', THREE),
        pick('After stone, I guess', 'chart.t', THREE),
        tick('The chart is kept on paper.', 'kept.chart')),
      p('Twenty throws is a small number. A row with only two or three marks is a weak clue, and the child can say so.', 'hint'),
    ];
  };

  // ---------- part 3: the test ----------
  const testPart = () => {
    const box = h('div', { class: 'stack', 'aria-live': 'polite' });
    const both = p('', 'out');
    const draw = () => {
      const t = S.test, fav = favOf();
      both.textContent = text(S.right) !== '' && text(S.right2) !== ''
        ? `On the same ten throws: ${S.right} of 10 with the chart, and ${S.right2} of 10 with the other way.` + (text(S.first.right) !== '' ? ` With no chart, in Step 2, on other throws: ${S.first.right} of 10.` : '')
        : 'Fill in both scores to compare them.';
      if (!t.length) { put(box, p('Nothing tapped in yet.', 'hint')); return; }
      if (S.tally.length < 20) { put(box, p('To see how each way would do, tap in the 20 throws in the Tally part.', 'hint')); return; }
      put(box,
        p(`On these ${t.length === 1 ? 'throw' : t.length + ' throws'}, each way would get this many right:`),
        K.table(['Way of guessing', 'Right'], [['The child’s chart', Sps.scoreChart(S.chart, fav, t)], [WAYS.fav, Sps.scoreFavourite(fav, t)], [WAYS.same, Sps.scoreSame(fav, t)]], [1]),
        p(`A guess with nothing behind it would get about ${Math.round(t.length / 3)}.`, 'hint'));
    };
    K.live((path) => { if (path === 'test' || path === 'right' || path === 'right2') draw(); });
    draw();
    return [
      h('h3', {}, 'Test the chart'),
      h('section', { class: 'card' },
        h('h3', {}, 'Ten new rounds'),
        h('ol', { class: 'plain' },
          h('li', {}, 'For the first round, the child puts down the starting guess.'),
          h('li', {}, 'After that, the child looks at the partner’s last throw, finds its line on the chart, and puts that guess card face down.'),
          h('li', {}, 'The partner throws, and the child draws the throw in a new row of boxes. Turn the card over, and count the right guesses.')),
        p('Use new rounds, not the 20 from the tally. The chart was made from those, so it already knows them.')),
      h('section', { class: 'card' },
        h('h3', {}, 'One more way, on the same ten throws'),
        p('The score in Step 2 came from other throws. Two ways are compared fairly only on the same throws.'),
        h('ol', { class: 'plain' },
          h('li', {}, 'The other way is the one that the child chose in Step 3. If that was What comes next, or if the child chose none, it is The favourite.'),
          h('li', {}, 'The child covers the ten throws with a card. For each box, the child says what the other way would guess, and then slides the card to show the box.'),
          h('li', {}, 'The favourite guesses the starting guess every time. Same again begins with the starting guess, and then guesses the throw before.')),
        p('A way of the child’s own can be tried like this if it looks only at earlier throws. If it needs the partner in front of the child, play ten more rounds for it, and note that those were other throws.')),
      h('section', { class: 'card do' },
        field('Right guesses with the chart, out of 10', 'right', NUM10),
        field('Right guesses with the other way, on the same ten throws, out of 10', 'right2', NUM10),
        both,
        field('Ask: did the chart help? How do you know? Write the child’s words.', 'noticed', { area: true, rows: 2 })),
      h('section', { class: 'card tool' },
        h('h3', {}, 'Check with the Tally keeper'),
        p('Tap in the 10 new throws to see how each way of guessing would do on them.'),
        throws('test', { max: 10 }),
        box),
      p(`Ten rounds is few. By luck alone, a guesser gets 5 or more right about one time in ${Math.round(1 / Sps.atLeast(10, 5))}. So one good score is a clue, and the child can test again another day.`, 'hint'),
    ];
  };

  // ---------- part 4: break it ----------
  const breakPart = () => [
    h('h3', {}, 'Try to break the chart'),
    h('section', { class: 'card do' },
      h('h3', {}, 'The partner sees the chart'),
      p('Show the chart to the partner. Then play 10 more rounds with it.'),
      field('Right guesses, out of 10', 'brk.seen', NUM10),
      field('Ask: what did your partner do this time? Write the child’s words.', 'brk.seenSaid', { area: true, rows: 2 })),
    h('section', { class: 'card do' },
      h('h3', {}, 'A new partner'),
      p('Use the same chart on someone else for 10 rounds. The child asks first, as before.'),
      tick('The child asked the new partner, and they said yes.', 'brk.asked'),
      field('Right guesses, out of 10', 'brk.other', NUM10),
      field('Ask: did the chart fit this person? Why, do you think?', 'brk.otherSaid', { area: true, rows: 2 })),
    p('A chart is made from one person’s throws on one day. It may not fit another person, or the same person once they have seen it.', 'hint'),
  ];

  const PARTS = [['tally', 'Tally'], ['chart', 'Chart'], ['test', 'Test'], ['break', 'Break']];
  const PART = { tally: tallyPart, chart: chartPart, test: testPart, break: breakPart };
  V['build-and-break'] = () => [
    ...stepHead('build-and-break'),
    p('This step has four parts. Each one fills a session or two.'),
    ...K.parts('build-and-break', 'part', PARTS, PART),
  ];

  // ---------- Step 5: the die ----------
  V.twist = () => {
    const boxA = h('div', { class: 'stack', 'aria-live': 'polite' });
    const boxB = h('div', { class: 'stack', 'aria-live': 'polite' });
    const many = h('div', { class: 'stack', 'aria-live': 'polite' });
    const draw = () => {
      const a = S.die.a, b = S.die.b;
      put(boxA, a.length ? [countRows(a), a.length < 20 ? p(`${20 - a.length} more to go.`, 'hint') : p(favLine(a), 'out')] : p('Nothing tapped in yet.', 'hint'));
      if (!b.length) { put(boxB, p('Nothing tapped in yet.', 'hint')); return; }
      const fa = Sps.favourites(a), fb = Sps.favourites(b);
      const moved = a.length >= 20 && b.length >= 20 ? (fa.length === 1 && fb.length === 1 ? (fa[0] === fb[0] ? `In both tallies ${NAME[fa[0]]} came most. Roll 20 more and look again.` : `First ${NAME[fa[0]]} came most. Now ${NAME[fb[0]]} did. The “favourite” moved.`) : 'In one of the tallies, two moves tied for most.') : '';
      put(boxB, countRows(b), b.length < 20 ? p(`${20 - b.length} more to go.`, 'hint') : [p(favLine(b), 'out'), p(moved)]);
    };
    const rollMany = (n) => () => {
      const rnd = Lib.fairMany(), c = { s: 0, p: 0, t: 0 };
      for (let i = 0; i < n; i++) c[Sps.dieMove(rnd(6) + 1)] += 1;
      const big = Math.max(c.s, c.p, c.t);
      put(many,
        p(`${Lib.group(n)} rolls:`),
        h('div', { class: 'bars' }, MOVES.map((m) => h('div', { class: 'bar' }, h('span', {}, mark(m)), h('span', {}, h('i', { style: `width:${Math.round((c[m] / big) * 100)}%` })), h('span', {}, Lib.group(c[m]))))));
    };
    K.live((path) => { if (path === 'die.a' || path === 'die.b') draw(); });
    draw();
    put(many, p('Nothing rolled yet.', 'hint'));
    return [
      ...stepHead('twist'),
      p('The next partner is a die.'),
      h('section', { class: 'card' },
        h('h3', {}, 'How a die throws'),
        K.table(['The die shows', 'The move'], [['1 or 2', named('s')], ['3 or 4', named('p')], ['5 or 6', named('t')]])),
      h('section', { class: 'card do' },
        h('h3', {}, 'Tally 20 rolls'),
        p('Roll the die 20 times. The child draws each move in a new row of boxes, tallies them, and names the die’s favourite.'),
        throws('die.a', { max: 20, die: true }),
        boxA),
      h('section', { class: 'card do' },
        h('h3', {}, 'Guess the die'),
        p('For 10 more rolls, the child puts the favourite’s card face down each time. If two moves tie for most, the child picks one of them first. These 10 rolls are not tallied.'),
        field('Right guesses, out of 10', 'die.right', NUM10)),
      h('section', { class: 'card do' },
        h('h3', {}, 'Tally 20 more'),
        p('Roll 20 more and tally again. Is the favourite the same as before?'),
        throws('die.b', { max: 20, die: true }),
        boxB,
        field('Ask: what did the die do? Write the child’s words.', 'die.said', { area: true, rows: 2 }),
        tick('The die’s tallies are kept on paper.', 'kept.die')),
      h('section', { class: 'card tool' },
        h('h3', {}, 'Many rolls'),
        p('The page can roll a die many times in a blink. Show the child what happens to the three bars.'),
        h('div', { class: 'row' }, [20, 300, 3000].map((n) => h('button', { type: 'button', class: 'btn quiet', onclick: rollMany(n) }, `Roll ${Lib.group(n)}`))),
        many),
      h('section', { class: 'card' },
        h('h3', {}, 'What is going on'),
        p('A die has no favourite, and it does not remember its last roll. In 20 rolls one move often comes up most, by luck, and sometimes two moves tie. In the next 20, the “favourite” often moves. With 3,000 rolls, the three bars are almost the same length.'),
        p('So no chart can guess a die better than luck, which is about 3 right in 10. The child does not need to explain this yet. It is enough to count it, and to say that a die is different from a person.')),
      nextRow('twist'),
    ];
  };

  V.explain = () => [
    ...stepHead('explain'),
    h('section', { class: 'card do' },
      h('h3', {}, 'How I know'),
      p('The child tells a buddy, the class or someone at home what they found. Two sentence starters help.'),
      field('“I know that … because I counted …”', 'say.know', { area: true, rows: 2, hint: 'Write the child’s words.' }),
      field('“I was only guessing when …”', 'say.guess', { area: true, rows: 2 }),
      field('The child told', 'say.to')),
    h('section', { class: 'card do' },
      h('h3', {}, 'Pass it on'),
      p('The child shows someone at home, or a buddy, how to tally. This time that person tallies the child’s own 20 throws. They ask the child first.'),
      tick('Someone at home, or a buddy, tallied the child’s throws.', 'say.home'),
      field('Ask: what did they find out about your moves?', 'say.homeSaid', { area: true, rows: 2 })),
    K.aimCard({ label: 'Ask: what do you want to find out or make next, and who is it for?', hint: 'Write the child’s words.' }),
    nextRow('explain'),
  ];

  // ---------- what we kept ----------
  const has = () => [
    ['The child asked the partner first', S.meet.asked, ''],
    ['A first score, with no chart', text(S.first.right) !== '', ''],
    ['A tally of 20 throws', S.kept.tally || S.tally.length >= 20, ''],
    ['The guessing chart', S.kept.chart || !!(S.chart.s && S.chart.p && S.chart.t), ''],
    ['The chart, tested on new rounds', text(S.right) !== '', ''],
    ['The chart, shown to the partner or tried on someone new', text(S.brk.seen) !== '' || text(S.brk.other) !== '', ''],
    ['What the die did', S.kept.die || !!text(S.die.said), ''],
    ['How I know, and when I was guessing, said aloud', !!text(S.say.know) && !!text(S.say.guess), ''],
  ];
  const record = () => {
    const o = [];
    const add = (...xs) => o.push(...xs);
    const kv = (k, v) => add(`${k}: ${text(v) || '(nothing yet)'}`);
    const name = (m) => (m && NAME[m] ? NAME[m] : m === 'none' ? 'no clear favourite' : '');
    add('SCISSORS PAPER STONE. WHAT WE KEPT', `Copied on ${when(Date.now())}`, 'Sc is scissors, Pa is paper and St is stone.', '');
    add('1 MEET'); kv('The partner is', (WHO.find((w) => w[0] === S.meet.who && w[0]) || [])[1]); add(`The child asked first: ${S.meet.asked ? 'yes' : 'not yet'}`, '');
    add('2 THINK FIRST', S.first.t0 ? `First written on ${when(S.first.t0)}. Last changed on ${when(S.first.t1)}.` : 'Not written yet.');
    kv('Right guesses with no chart, out of 10', S.first.right); kv('How the child chose', S.first.how); kv('Will counting first help', HOPE[S.first.hope]); add('');
    add('3 THREE WAYS'); kv('The made-up partner’s next throw, as guessed', name(S.ways.next)); kv('The way to try first', WAYS[S.ways.pick]); kv('A way of the child’s own', S.ways.own); kv('Why', S.ways.why); add('');
    add('4 BUILD AND BREAK');
    add(`The 20 throws: ${Sps.tell(S.tally)}`);
    if (S.tally.length) { const c = Sps.counts(S.tally); add(`Counted by the page: scissors ${c.s}, paper ${c.p}, stone ${c.t}.`); }
    kv('The favourite, as the child found it', name(S.fav));
    kv('The child’s starting guess', name(S.start));
    add(`The child’s chart: after scissors guess ${name(S.chart.s) || '?'}, after paper guess ${name(S.chart.p) || '?'}, after stone guess ${name(S.chart.t) || '?'}.`);
    kv('Right guesses with the chart, out of 10', S.right);
    kv('Right guesses with the other way, on the same ten throws, out of 10', S.right2);
    if (S.test.length) add(`The test throws: ${Sps.tell(S.test)}`);
    kv('Did the chart help, in the child’s words', S.noticed);
    kv('After the partner saw the chart, right guesses out of 10', S.brk.seen); kv('What the partner did', S.brk.seenSaid);
    add(`The child asked the new partner first: ${S.brk.asked ? 'yes' : 'not yet'}`);
    kv('With a new partner, right guesses out of 10', S.brk.other); kv('Did the chart fit', S.brk.otherSaid); add('');
    add('5 THE TWIST: A DIE');
    add(`First 20 rolls: ${Sps.tell(S.die.a)}`, `Next 20 rolls: ${Sps.tell(S.die.b)}`);
    kv('Right guesses against the die, out of 10', S.die.right); kv('What the die did, in the child’s words', S.die.said); add('');
    add('6 EXPLAIN AND PASS ON'); kv('I know that', S.say.know); kv('I was only guessing when', S.say.guess); kv('Told to', S.say.to);
    add(`Someone at home, or a buddy, tallied the child’s throws: ${S.say.home ? 'yes' : 'not yet'}`); kv('What they found', S.say.homeSaid); kv('What the child wants to find out or make next', S.say.next); add('');
    add(`On paper: the tally ${S.kept.tally ? 'yes' : 'not yet'}, the chart ${S.kept.chart ? 'yes' : 'not yet'}, the die’s tallies ${S.kept.die ? 'yes' : 'not yet'}.`, '');
    add('MENTOR'); kv('Level for saying how they know something, and saying when they are guessing', K.levelName()); kv('The mentor’s sentence', S.mentor.says); kv('The child’s sentence back', S.mentor.back);
    return o.join('\n');
  };
  V.evidence = K.evidenceView({
    record, title: 'What we kept',
    intro: 'The child keeps the paper: the tally, the chart and the die’s tallies. This page keeps your notes. Copy or save them, because this browser may lose them.',
    backIntro: 'You write one sentence about what you saw, in the mentor notes. The child says one sentence back.',
    backLabel: 'The child’s sentence back',
    copy: 'Copy what we kept', save: 'Save what we kept as a file', clear: 'Clear our work from this browser',
    has,
  });

  // ---------- mentor notes ----------
  V.mentor = () => [
    ...K.mentorHead(),
    h('section', { class: 'card' },
      h('h3', {}, 'What this mission is for'),
      K.kv([
        ['Learners', 'Stage 1, usually at about age 7. Age is a guide: a learner starts at the stage that fits what they can already do. The circle is me, and its question is: how do I know?'],
        ['Time', 'About 8 hours: 12 planned sessions of half an hour, and 3 left open for something that happened this term. The hours are a guide. Fit them to your learners and your timetable.'],
        ['Where', 'At home with one child, in a class in pairs, or in a community group. No screen is needed.'],
        ['Quantum', 'Can I trust secrets and chance? This is the first meeting with chance: a die has no pattern to find. Nothing here is quantum yet. Chance and evidence come first, and the quantum work of later stages builds on them.'],
        ['AI', 'Can I trust what a machine tells me? The chart learns from examples, as a machine does, and it can be wrong.'],
        ['Ideas', 'Chance, learning and evidence.'],
        ['Habit', 'Ask first, which is respect in practice.'],
        ['Aim', 'What good will I do with it? In Step 6 the child says what they want to find out or make next, and who it is for.'],
        ['Returning case', 'The fair draw. This is its first visit. It returns as Roll a passphrase in Stage 4, Two qubits in Stage 8 and A draw anyone can check in Stage 9.'],
      ])),
    h('section', { class: 'card' },
      h('h3', {}, 'A plan for the sessions'),
      K.table(['Session', 'Step', 'What happens'], [
        ['1', 'Meet', 'Play for fun. The child asks the partner first. Make three guess cards.'],
        ['2', 'Think first', 'Ten rounds of guessing with no help. Count the right guesses.'],
        ['3', 'Three ways', 'Read the made-up partner’s throws. Three ways to guess. Choose one.'],
        ['4', 'Tally', 'Twenty throws in a row of boxes. Tally marks. The favourite.'],
        ['5', 'Chart', 'What comes next: 19 marks in a chart, then three lines to guess with.'],
        ['6', 'Test', 'Ten new rounds with the chart. Then one more way on the same ten throws.'],
        ['7', 'Break', 'The partner sees the chart. Ten more rounds.'],
        ['8', 'Break', 'A new partner, asked first. Ten rounds with the old chart.'],
        ['9', 'The twist', 'A die as the partner: 20 rolls, a favourite, 10 guesses.'],
        ['10', 'The twist', 'Twenty more rolls. Has the favourite moved? Then many rolls on the page.'],
        ['11', 'Explain', 'How I know, and when I was guessing, told to a real listener.'],
        ['12', 'Pass on', 'Someone at home, or a buddy, tallies the child’s own throws.'],
        ['3 more', 'Open', 'Something from this term, such as another game that the children play.'],
      ], [0]),
      p('With about 4 hours, do sessions 1, 2, 4, 5, 6, 7, 9 and 11.')),
    h('section', { class: 'card' },
      h('h3', {}, 'In a class'),
      p('Children work in pairs and take turns: one throws, one guesses. Each child keeps their own paper. Use this page for one pair at the front, or for your own notes on a few children.')),
    h('section', { class: 'card' },
      h('h3', {}, 'The moment that tests the habit'),
      p('A habit is real only when it costs something. Here it costs the game. A partner, or the new partner in session 8, may say “not today”.'),
      p('A child who thanks them and asks someone else has kept the habit. A child who tallies a friend in secret has not kept it yet. Habits are never scored. Write one sentence about what you saw, and the child says one sentence back.'),
      field('My one sentence', 'mentor.says', { area: true, rows: 2 })),
    h('section', { class: 'card' },
      h('h3', {}, 'What to look for'),
      h('ol', { class: 'plain' },
        h('li', {}, 'Did the child do the thinking? The score from Step 2 and the child’s own words show it.'),
        h('li', {}, 'Can they explain it and change it? Ask: “Why did you guess paper?” A child who points to the chart, or who says “I was just guessing”, has it.'),
        h('li', {}, 'Did they keep the habit when it cost something?')),
      p('This mission gives evidence for one thing a learner can be trusted to do by the end of Stage 2: say how they know something, and say when they are guessing. A level is a permission. You grant it on the evidence, and you can take it back.'),
      K.levelPick('Level for saying how they know something, and saying when they are guessing')),
    h('section', { class: 'card' },
      h('h3', {}, 'What the chart is'),
      p('The 20 throws are the examples. The chart is a small model made from them. The 10 new rounds are its test. A new partner shows that a model made from one person may not fit another. You do not need these words with the child. They are here so that you can see where the mission leads.')),
    h('section', { class: 'card' },
      h('h3', {}, 'With no devices'),
      p('The whole mission runs on paper, cards and one die. The Tally keeper only checks the counting, and you can leave it out.')),
    h('section', { class: 'card' },
      h('h3', {}, 'Safety and permission'),
      h('ul', { class: 'plain' },
        h('li', {}, 'The child asks before tallying anyone, every time. Anyone may say no.'),
        h('li', {}, 'Keep it a game. There are no prizes, no forfeits and no bets.'),
        h('li', {}, 'A low score is not a failure. The task is to guess, and to say how you know.'),
        h('li', {}, 'This page keeps no names.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Lessons to draw on'),
      h('ul', { class: 'plain' },
        h('li', {}, out(CT + 'learning-1', 'Teach the robot'), ' (SG Computing Thinkers, Primary 1 to 2): a robot learns what a fruit is from the cards it is shown, and it can be wrong. The chart learns from 20 throws in the same way.'),
        h('li', {}, out(CT + 'rules-1', 'Follow the rule'), ' (Primary 1 to 2): follow a rule with “if” and “if not”. Each line of the chart is a rule of that kind.'),
        h('li', {}, out(CT + 'learning-2', 'The story machine'), ' (Primary 3 to 4), for later: a machine guesses the next word from the word before it, as this chart guesses the next throw.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Why it is built this way'),
      h('ul', { class: 'plain' },
        h('li', {}, 'In a study at the MIT Media Lab, 80 children aged 4 to 6 played this game against a small robot that predicted their next move from their last moves (', out(POPBOTS, 'Williams, Park, Oh and Breazeal, 2019'), '). Those children were younger than Stage 1, and they had a robot. Here the child does the predicting, on paper.'),
        h('li', {}, 'A review of research for the Nuffield Foundation found that young children have even more difficulty with randomness than adults do (', out(NUFFIELD, 'Bryant and Nunes, 2012'), '). So the mission does not ask a child of 7 to explain chance. It asks them to count what a die does, and to compare it with a person.')),
      p('Facts and links were checked on 29 December 2026. Check them again by 30 June 2027.', 'hint')),
    h('p', {}, h('a', { href: '#start' }, 'Back to the mission')),
  ];

  K.start(V);
})();
