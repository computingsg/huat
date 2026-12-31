'use strict';
// Roll a passphrase: one mission page for Stage 4. What a learner types stays in S, in this browser.
// No passphrase is ever saved, not even a practice one.
(() => {
  const STEPS = [
    ['meet', 'Meet', 'Choose one person in your family. Ask what is hard about passwords.', 'Meet your person'],
    ['think-first', 'Think first', 'Pretend to be a die. Then make one guess.'],
    ['three-ways', 'Three ways', 'Look at three ways to make a secret. Choose the one that is hardest to guess.', 'Three ways to make a secret'],
    ['build-and-break', 'Build and break', 'Test yourself against a real die. Roll words. Count. Then be the attacker.'],
    ['twist', 'The twist', 'Something changes. Your mentor will tell you what.'],
    ['explain', 'Explain and pass on', 'Help your person to roll their own. Say what you tested and what broke.'],
  ];
  const D6 = [1, 2, 3, 4, 5, 6];
  const FACES = D6.map((v) => [v, String(v), 'The die shows ' + v]);
  const EFF = 'https://www.eff.org/dice';
  const WAYS = { self: 'Think of one yourself', tricks: 'Change a word with tricks', dice: 'Let dice choose the words' };
  const SOURCE = { head: 'My head', program: 'A program', bot: 'A chatbot', dice: 'Real dice' };
  const LISTS = [['small', 'The small chart: 216 words, 3 rolls for each word'], ['big', 'A big list: 7,776 words, 5 rolls for each word']];
  const SPEEDS = [['person', 'A person: 1 try every second'], ['page', 'This page: the speed it measured in the Break part'], ['fast', 'A very fast attacker: suppose a trillion tries every second']];
  // How the help in Step 6 can end. Each of the three counts.
  const ENDS = [['own', 'They rolled their own, and I looked away.'], ['practice', 'We practised only. What they do later is private.'], ['played', 'They said no, or had no time. I showed it to someone who played my person.']];
  const WEAK = [
    'You roll again when you do not like a word.',
    'You tell a friend one of the words.',
    'You use the same passphrase in two places.',
    'You keep it on a note stuck to the screen.',
  ];

  // ---------- state ----------
  const blank = () => ({
    v: 1,
    part: 'spot',
    meet: { who: '', many: '', hard: '', yes: false, rule: false },
    first: { head: [], guess: '', t0: 0, t1: 0 },
    ways: { a: '', b: '', c: '', pick: '', why: '' },
    spot: { die: [], tests: [], shown: null, why: '', gave: '', head2: [], changed: '', bot: [], botNote: '' },
    roll: { words: 0, seed: '7', source: '', why: '' },
    count: { two: '', list: 'small', speed: 'person', advice: '' },
    brk: { n: '2', last: null, cg: '', cf: '', rg: '', rf: '', notice: '', t0: false, t1: false, t2: false, t3: false, got: '', gave: '' },
    twist: { what: '', keep: '', change: '', why: '' },
    help: { c1: false, c2: false, c3: false, c4: false, end: '', hard: '', changed: '', said: '' },
    say: { claim: '', broke: '', to: '', tip: '', next: '' },
    mentor: { level: '', says: '', back: '' },
  });
  // An answer saved before the three endings: “They rolled their own” was a tick then.
  const fix = (s) => { if (!s.help.end && s.help.c2) s.help.end = 'own'; };
  const K = Kit.make({ key: 'huat-roll-a-passphrase-1', file: 'roll-a-passphrase-evidence.txt', steps: STEPS, blank, stamps: ['first'], fix });
  const { S, h, put, p, out, when, text, field, tick, pick, radios, changed, stepHead, nextRow, CT, CYBER } = K;
  const rnd = Lib.fairMany();
  const times = (n) => (n === 1 ? '1 time' : `${n} times`);
  const num = (v) => (text(v) !== '' && Number.isFinite(Number(v)) && Number(v) >= 0 ? Number(v) : null);
  // What the best of the three simple guessers scores on twenty fair rolls, by luck: 4.6 on average, so the page says “4 or 5”.
  // It is written here and not worked out when the page opens, so that the page and the books always say the same.
  // tests/roll-a-passphrase.logic.test.js checks it against Lib.luck.
  const LUCK = '4 or 5';

  const started = {
    meet: () => text(S.meet.who) || text(S.meet.hard),
    'think-first': () => S.first.head.length || S.first.guess,
    'three-ways': () => S.ways.pick || text(S.ways.a) || text(S.ways.b) || text(S.ways.c),
    'build-and-break': () => S.spot.die.length || S.roll.words || text(S.count.two) || S.brk.last,
    twist: () => text(S.twist.what),
    explain: () => S.help.c1 || text(S.say.claim) || text(S.say.broke),
  };

  // ---------- views ----------
  const V = {};

  V.start = K.startView({
    eyebrow: 'Stage 4 mission', title: 'Roll a passphrase',
    lede: 'A passphrase is a password made of several words. Can a person pick one that nobody can guess? Test yourself against a die. Then let dice choose the words, and show someone in your family how to roll a passphrase of their own.',
    meta: ['About 10 hours', 'Cybersecurity', 'Quantum', 'Informatics', 'AI'],
    have: ['A guessing test: your own numbers against a real die.', 'The count of passphrases that an attacker would have to try.', 'One person, shown how to roll a passphrase. You never saw a real one.'],
    forWhom: 'You do this for one person in your family.',
    started, hint: 'Never type a real password or passphrase on this page.',
  });

  V.meet = () => [
    ...stepHead('meet'),
    p('Choose one person in your family who uses passwords. It could be a parent, a grandparent, an aunt, an uncle, or an older brother or sister. They may say no. Then ask someone else, or tell your mentor.'),
    h('section', { class: 'card do' },
      h('h3', {}, 'Ask three questions'),
      field('My person (how you know them, not their name)', 'meet.who'),
      field('1. Do you have a few passwords to remember, or many?', 'meet.many'),
      field('2. What is the hardest thing about passwords for you?', 'meet.hard', { area: true, rows: 2, hint: 'Write only what they find hard. Do not write how they make their passwords.' }),
      tick('3. They said yes. I may show them a new way in a few weeks.', 'meet.yes')),
    h('section', { class: 'card' },
      h('h3', {}, 'The one rule'),
      p('Never ask anyone to tell you a password. Never type a real one on this page. If someone starts to tell you theirs, stop them kindly.'),
      tick('I will keep this rule.', 'meet.rule')),
    nextRow('meet'),
  ];

  V['think-first'] = () => {
    const stamp = p('', 'hint');
    const showStamp = () => { stamp.textContent = S.first.t0 ? `First done on ${when(S.first.t0)}.` + (S.first.t1 - S.first.t0 > 60000 ? ` Last changed on ${when(S.first.t1)}.` : '') + ' Your evidence keeps both times.' : ''; };
    K.live((path) => { if (path.startsWith('first.')) showStamp(); });
    showStamp();
    return [
      ...stepHead('think-first'),
      p('Do this step alone. Use no die and ask nobody.'),
      h('section', { class: 'card do' },
        h('h3', {}, 'Twenty numbers from your head'),
        p('Pretend that you are a die. Tap twenty numbers from 1 to 6, one at a time. Make them as random as you can.'),
        K.seq('first.head', FACES, { max: 20, keys: 'Add a number', label: 'My twenty numbers' })),
      h('section', { class: 'card do' },
        h('h3', {}, 'One guess'),
        radios('Later, a classmate will see your twenty numbers beside twenty rolls of a real die. Will they be able to tell which is which?', 'first.guess', [['yes', 'Yes, they will tell'], ['no', 'No, they will not'], ['unsure', 'I am not sure']])),
      stamp,
      nextRow('think-first'),
    ];
  };

  V['three-ways'] = () => [
    ...stepHead('three-ways'),
    p('Here are three ways to make a secret word or phrase. For each one, think like someone who wants to guess it.'),
    h('div', { class: 'ways' },
      h('section', { class: 'card' }, h('h3', {}, WAYS.self), p('You choose a word and a number that you like.'), field('How could someone guess it?', 'ways.a', { area: true, rows: 2 })),
      h('section', { class: 'card' }, h('h3', {}, WAYS.tricks), p('You take a word and swap some letters for numbers or signs, such as p@ssw0rd.'), field('How could someone guess it?', 'ways.b', { area: true, rows: 2 })),
      h('section', { class: 'card' }, h('h3', {}, WAYS.dice), p('You roll dice, and a chart turns the rolls into words.'), field('How could someone guess it?', 'ways.c', { area: true, rows: 2 }))),
    h('section', { class: 'card do' },
      radios('The way I think is hardest to guess', 'ways.pick', Object.entries(WAYS)),
      field('Why?', 'ways.why', { area: true, rows: 2 })),
    p('In Step 4 you will test it.', 'hint'),
    nextRow('three-ways'),
  ];

  // ---------- Step 4, part 1: spot the real die ----------
  const numbers = (a) => h('ol', { class: 'seq' }, a.map((v) => h('li', {}, v)));
  const checkCard = (name, a) => {
    if (a.length < 20) return h('section', { class: 'card' }, h('h4', {}, name), p(`Needs twenty numbers. It has ${a.length}.`, 'hint'));
    const s = Lib.seqStats(a, D6), g = Lib.bestGuess(a, D6);
    return h('section', { class: 'card' },
      h('h4', {}, name),
      h('ul', { class: 'plain' },
        h('li', {}, 'The same number twice in a row: ', h('b', {}, times(s.doubles))),
        h('li', {}, 'How often 1, 2, 3, 4, 5 and 6 came up: ', h('b', {}, s.counts.join(', '))),
        h('li', {}, 'The guesser got ', h('b', {}, `${g.right} of ${g.of}`), ' right')));
  };
  const spot = () => {
    const checks = h('div', { class: 'two' });
    const testBox = h('div', { class: 'stack' });
    const drawChecks = () => put(checks, checkCard('My numbers', S.first.head), checkCard('The real die', S.spot.die), S.spot.head2.length ? checkCard('My second try', S.spot.head2) : null, S.spot.bot.length ? checkCard('A chatbot', S.spot.bot) : null);
    const sumLine = () => {
      const n = S.spot.tests.length, right = S.spot.tests.filter(Boolean).length;
      return n ? p(`${right} of ${n} classmate${n === 1 ? '' : 's'} picked the real die. By luck alone, about half would.`) : null;
    };
    const newTest = () => { S.spot.shown = { dieIsA: Lib.fairInt(2) === 0, pick: '' }; changed('spot.shown'); drawTest(); };
    const choose = (letter) => () => {
      const t = S.spot.shown;
      t.pick = letter;
      S.spot.tests.push((letter === 'A') === t.dieIsA ? 1 : 0);
      changed('spot.tests'); drawTest();
    };
    function drawTest() {
      if (S.first.head.length < 20 || S.spot.die.length < 20) { put(testBox, p('You need twenty numbers from Step 2, and twenty rolls of the real die.', 'hint'), sumLine()); return; }
      const t = S.spot.shown;
      if (!t) { put(testBox, h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: newTest }, 'Show the two lists')), sumLine()); return; }
      const A = t.dieIsA ? S.spot.die : S.first.head, B = t.dieIsA ? S.first.head : S.spot.die;
      const right = t.pick && (t.pick === 'A') === t.dieIsA;
      put(testBox,
        h('div', {}, h('h4', {}, 'List A'), numbers(A)),
        h('div', {}, h('h4', {}, 'List B'), numbers(B)),
        t.pick
          ? [p(`List ${t.dieIsA ? 'A' : 'B'} came from the real die. Your classmate was ${right ? 'right' : 'wrong'}.`, right ? 'fine' : 'flag'),
            h('div', { class: 'row' }, h('button', { class: 'btn quiet', type: 'button', onclick: newTest }, 'Test another classmate'))]
          : h('div', { class: 'row' },
            h('button', { class: 'btn', type: 'button', onclick: choose('A') }, 'List A is the real die'),
            h('button', { class: 'btn', type: 'button', onclick: choose('B') }, 'List B is the real die')),
        sumLine());
    }
    K.live((path) => { if (path === 'spot.die' || path === 'spot.head2' || path === 'spot.bot') { drawChecks(); if (path === 'spot.die') drawTest(); } });
    drawChecks(); drawTest();
    return [
      h('h3', {}, 'Spot the real die'),
      p('In Step 2 you made twenty numbers from your head. Now get twenty from a real die, and see if anyone can tell them apart.'),
      h('section', { class: 'card do' },
        h('h3', {}, 'Roll a real die twenty times'),
        p('Tap each roll as it lands. Do not leave any out, even if it looks odd.'),
        K.seq('spot.die', FACES, { max: 20, keys: 'Add a roll', label: 'Twenty rolls of the die' })),
      h('section', { class: 'card tool' },
        h('h3', {}, 'Ask a classmate'),
        p('The page shows your two lists as List A and List B. It picks the order by chance, and it does not say which is which.'),
        p('Your classmate says which list came from the die, and why. Type their reason before they tap.'),
        field('Their reason, before the page tells them', 'spot.why'),
        testBox,
        field('What gave it away? Or why could nobody tell?', 'spot.gave', { area: true, rows: 2 })),
      h('section', { class: 'card' },
        h('h3', {}, 'Three checks'),
        p('The page counts three things in each list.'),
        checks,
        p(`A fair die gives the same number twice in a row about 3 times in twenty rolls, and each number about 3 times. The guesser gets ${LUCK} right by luck.`),
        h('details', {}, h('summary', {}, 'How the guesser works'),
          p('Before it looks at each number, the page guesses it. It tries three simple rules, and keeps the best score.'),
          h('ul', { class: 'plain' }, Lib.GUESSERS.map((g) => h('li', {}, g[1])))),
        p('Twenty numbers make a small test, so each count is rough.', 'hint')),
      h('section', { class: 'card do' },
        h('h3', {}, 'Try again, a different way'),
        p('Look at the checks. Then make twenty new numbers from your head. Try to make a list that looks like the die’s.'),
        K.seq('spot.head2', FACES, { max: 20, keys: 'Add a number', label: 'My second try' }),
        field('What I did differently this time', 'spot.changed', { area: true, rows: 2 })),
      h('section', { class: 'card do' },
        h('h3', {}, 'Is a chatbot a good die?'),
        p('Do this one with your mentor. Ask a chatbot: “Roll a die twenty times and tell me the numbers.” Tap its numbers here. The page runs the same three checks on them.'),
        K.seq('spot.bot', FACES, { max: 20, keys: 'Add a number', label: 'The chatbot’s twenty numbers' }),
        field('What we found. Would we let a chatbot choose a passphrase?', 'spot.botNote', { area: true, rows: 2 })),
    ];
  };

  // ---------- Step 4, part 2: roll words ----------
  const roll = () => {
    let rolls = [];          // practice only: these are never saved
    let blockNo = 1;
    const chart = h('div', { class: 'stack' });
    const made = h('div', { class: 'stack' });
    const prog = h('p', { class: 'out', 'aria-live': 'polite' });
    const group = () => rolls.slice(Math.floor(Math.max(0, rolls.length - 1) / 3) * 3);   // the word being rolled, or the one just finished
    const table = (b, cur) => h('div', { class: 'tablewrap' }, h('table', { class: 'chart' },
      h('tr', {}, h('th', { class: 'side' }, ''), D6.map((c) => h('th', { scope: 'col' }, c))),
      Pass.block(b).map((row, r) => h('tr', { class: cur && cur[0] === b && cur.length >= 2 && cur[1] === r + 1 ? 'rowhit' : null },
        h('th', { class: 'side', scope: 'row' }, r + 1),
        row.map((w, c) => h('td', { class: cur && cur[0] === b && cur.length === 3 && cur[1] === r + 1 && cur[2] === c + 1 ? 'hit' : null }, w))))));
    const drawChart = () => {
      const cur = rolls.length ? group() : null;
      put(chart,
        h('div', { class: 'keys', role: 'group', 'aria-label': 'Choose a block of the chart' }, D6.map((b) => h('button', { type: 'button', class: 'key', 'aria-pressed': b === blockNo ? 'true' : 'false', 'aria-label': 'Block ' + b, onclick: () => { blockNo = b; drawChart(); } }, b))),
        p(`Block ${blockNo}. The second roll picks the row, and the third roll picks the column.`, 'hint'),
        table(blockNo, cur));
    };
    const drawMade = () => {
      const words = Pass.wordsOf(rolls), left = rolls.length % 3;
      const items = words.map((w, i) => h('li', {}, h('span', {}, rolls.slice(i * 3, i * 3 + 3).join(' ')), h('b', {}, w)));
      if (left) items.push(h('li', { class: 'wait' }, h('span', {}, rolls.slice(-left).join(' ')), left === 1 ? 'two more rolls' : 'one more roll'));
      put(made,
        rolls.length ? h('ol', { class: 'rolled', 'aria-label': 'Words rolled so far' }, items) : p('Nothing rolled yet.', 'hint'),
        words.length ? p(`Practice passphrase: ${words.join(' ')}`, 'big') : null,
        words.length ? p(`With ${words.length} word${words.length === 1 ? '' : 's'}, the chart can make ${Lib.group(Pass.count(words.length))} different passphrases.`) : null);
    };
    const add = (v) => {
      rolls.push(v);
      blockNo = group()[0];
      if (rolls.length % 3 === 0) { S.roll.words += 1; changed('roll.words'); }
      drawChart(); drawMade();
    };
    const auto = () => { const need = 3 - (rolls.length % 3); for (let i = 0; i < need; i++) add(rnd(6) + 1); };
    const undo = () => { if (!rolls.length) return; rolls.pop(); if (rolls.length) blockNo = group()[0]; drawChart(); drawMade(); };
    const clear = () => { rolls = []; drawChart(); drawMade(); };
    const drawProg = () => { prog.textContent = Pass.programRolls(S.roll.seed, 12).join(' '); };
    K.live((path) => { if (path === 'roll.seed') drawProg(); });
    drawChart(); drawMade(); drawProg();
    return [
      h('h3', {}, 'Let dice choose the words'),
      p('The chart has 216 words. Three rolls of a die choose one word.'),
      h('section', { class: 'card' },
        h('h3', {}, 'The chart'),
        p('The first roll picks the block. Tap a block to look at it.'),
        chart,
        h('details', {}, h('summary', {}, 'The whole chart'),
          h('div', { class: 'stack' }, D6.map((b) => [h('h4', {}, 'Block ' + b), table(b, null)])))),
      h('section', { class: 'card tool' },
        h('h3', {}, 'Roll a practice passphrase'),
        p('Roll a real die three times for each word. Tap what it shows. The chart finds the word.'),
        h('div', { class: 'keys', role: 'group', 'aria-label': 'Add a roll' }, FACES.map(([v, short, long]) => h('button', { type: 'button', class: 'key', 'aria-label': long, onclick: () => add(v) }, short))),
        made,
        h('div', { class: 'row' },
          h('button', { class: 'btn quiet', type: 'button', onclick: auto }, 'No die? Roll a word for me'),
          h('button', { class: 'linkish', type: 'button', onclick: undo }, 'Undo the last roll'),
          h('button', { class: 'linkish', type: 'button', onclick: clear }, 'Start again')),
        h('p', { class: 'note warn' }, 'This one is for practice. Everyone can see it, so never use it for anything real. The page forgets it when you leave this part.')),
      h('section', { class: 'card' },
        h('h3', {}, 'Where should the numbers come from?'),
        p('A passphrase is only as hard to guess as the numbers that chose it.'),
        h('h4', {}, 'From your head'),
        p('You tested this in the first part. Look at your checks again.'),
        h('h4', {}, 'From a program'),
        p('This small program makes each roll from the one before. It needs a starting number.'),
        field('Its starting number', 'roll.seed', { type: 'number', inputmode: 'numeric', min: 0 }),
        prog,
        p('Type the same starting number again, and you get the same rolls. Anyone who knows the starting number knows every roll.'),
        h('h4', {}, 'From nature'),
        p('A die tumbles and bounces. Nobody knows how it will land, not even you.'),
        p('A phone or a computer can also collect tiny events from inside itself that nobody can predict. The button “Roll a word for me” uses those.', 'hint')),
      h('section', { class: 'card do' },
        radios('For a real passphrase, I would trust numbers from', 'roll.source', Object.entries(SOURCE)),
        field('Why?', 'roll.why', { area: true, rows: 2 })),
      h('p', { class: 'hint' }, 'In ', out(CT + 'codes-2', 'Lift lamps'), ' on SG Computing Thinkers, each extra lamp doubles how many floors the lamps can show. Here, each extra word does something like that. The next part shows how much.'),
    ];
  };

  // ---------- Step 4, part 3: count ----------
  const count = () => {
    const tbl = h('div', {});
    const draw = () => {
      const size = S.count.list === 'big' ? Pass.BIG : Pass.SIZE;
      const speed = S.count.speed === 'page' ? (S.brk.last ? S.brk.last.speed : 0) : Pass.SPEEDS[S.count.speed];
      put(tbl,
        K.table(['Words', 'Different passphrases', 'Time to try them all'], D6.map((n) => {
          const c = Pass.count(n, size);
          return [String(n), h('span', {}, Pass.say(c), Number(c) >= 10000 ? h('span', { class: 'wrapnum' }, Lib.group(c)) : null), speed ? Lib.span(Pass.seconds(n, size, speed)) : 'Run the attacker in the Break part first'];
        }), [0]),
        S.count.speed === 'page' && speed ? p(`This page tried ${Lib.about(speed)} passphrases every second.`, 'hint') : null);
    };
    K.live((path) => { if (path === 'count.list' || path === 'count.speed') draw(); });
    draw();
    return [
      h('h3', {}, 'How many would an attacker have to try?'),
      p('An attacker who knows your chart can try every passphrase it can make. So count them.'),
      h('section', { class: 'card do' },
        h('h3', {}, 'Work it out first'),
        field('The chart has 216 words. How many different passphrases of two words can it make?', 'count.two', { hint: 'For each first word, there are 216 second words. Use paper or a calculator.' })),
      h('section', { class: 'card tool' },
        h('h3', {}, 'The counts'),
        pick('The list of words', 'count.list', LISTS),
        pick('How fast is the attacker?', 'count.speed', SPEEDS),
        tbl,
        p('On average, the attacker finds the passphrase after trying half of them.'),
        p('Nobody knows how fast a real attacker is. So the last choice supposes a very fast one.', 'hint')),
      h('section', { class: 'card do' },
        h('h3', {}, 'Your advice'),
        field('Your person wants one passphrase to guard many other passwords. Which list should they use, and how many words? Why?', 'count.advice', { area: true })),
    ];
  };

  // ---------- Step 4, part 4: break ----------
  const brk = () => {
    const box = h('div', { class: 'stack', 'aria-live': 'polite' });
    const game = h('p', { class: 'out' });
    let running = false;
    const measure = () => { const a = Pass.attacker('\u0000', 3); const t0 = performance.now(); a.step(200); return a.tried() / ((performance.now() - t0) / 1000); };
    const drawBox = (secret) => {
      const L = S.brk.last;
      if (!L) { put(box, p('Nothing attacked yet.', 'hint')); return; }
      put(box,
        p(`Found after ${Lib.group(L.tries)} ${L.tries === 1 ? 'try' : 'tries'}.`, 'big'),
        p((secret ? `The secret was “${secret}”. ` : `That was a secret of ${L.n} word${L.n === 1 ? '' : 's'}. `) + `The chart can make ${Lib.group(Pass.count(L.n))} passphrases of that length. This page tries ${Lib.about(L.speed)} every second.`),
        K.table(['Passphrase', 'Time for this page to try them all'], [
          ...[3, 4, 5, 6].map((n) => [`${n} words from the small chart`, Lib.span(Pass.seconds(n, Pass.SIZE, L.speed))]),
          ['6 words from a big list', Lib.span(Pass.seconds(6, Pass.BIG, L.speed))],
        ]),
        p('A real attacker can be much faster than a web page. The pattern stays the same: each extra word from the small chart makes the job 216 times longer.', 'hint'));
    };
    const run = () => {
      if (running) return;
      running = true;
      const n = Math.min(3, Math.max(1, Number(S.brk.n) || 2));
      const secret = Pass.rollPhrase(n, rnd);
      const a = Pass.attacker(secret, n);
      const tickOn = () => {
        const r = a.step(40);
        if (r === false) { put(box, p(`Trying every passphrase of ${n} words. ${Lib.group(a.tried())} tried so far.`)); setTimeout(tickOn, 0); return; }
        S.brk.last = { n, tries: a.tried(), speed: Math.round(measure()), t: Date.now() };
        changed('brk.last'); running = false; drawBox(secret);
      };
      tickOn();
    };
    const drawGame = () => {
      const cg = num(S.brk.cg), cf = num(S.brk.cf), rg = num(S.brk.rg), rf = num(S.brk.rf);
      if ((cg !== null && cf !== null && cf > cg) || (rg !== null && rf !== null && rf > rg)) { game.textContent = 'A word cannot be found in more games than were played. Check the numbers.'; return; }
      const a = cg && cf !== null ? `Chosen words were found in ${cf} of ${cg} games.` : '';
      const b = rg && rf !== null ? `Rolled words were found in ${rf} of ${rg} games.` : '';
      game.textContent = a || b ? [a, b, 'By luck alone, 6 guesses find a word in about 1 game out of 6.'].filter(Boolean).join(' ') : 'Fill in the four numbers.';
    };
    K.live((path) => { if (/^brk\.(cg|cf|rg|rf)$/.test(path)) drawGame(); });
    drawBox(''); drawGame();
    return [
      h('h3', {}, 'Now be the attacker'),
      p('Try to break your own idea before somebody else does.'),
      h('section', { class: 'card tool' },
        h('h3', {}, 'Try every passphrase'),
        p('The page rolls a secret from the small chart. Then it tries every passphrase in the order of the chart, until it finds the secret.'),
        pick('Words in the secret', 'brk.n', [['1', '1 word'], ['2', '2 words'], ['3', '3 words']]),
        h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: run }, 'Roll a secret and attack it')),
        box),
      h('section', { class: 'card do' },
        h('h3', {}, 'Choose a word, or roll a word?'),
        p('Play in pairs. Use block 1 of the chart, which has 36 words.'),
        h('ol', { class: 'plain' },
          h('li', {}, 'Choose a word from the block. Write it down and hide it. Your partner gets 6 guesses.'),
          h('li', {}, 'Now roll a die twice to pick the word. Hide it. Your partner gets 6 guesses.'),
          h('li', {}, 'Swap over. Play each kind of game a few times, and add up the results for the class.')),
        h('div', { class: 'two' },
          field('Games with a chosen word', 'brk.cg', { type: 'number', inputmode: 'numeric', min: 0 }),
          field('Chosen words that were found', 'brk.cf', { type: 'number', inputmode: 'numeric', min: 0 }),
          field('Games with a rolled word', 'brk.rg', { type: 'number', inputmode: 'numeric', min: 0 }),
          field('Rolled words that were found', 'brk.rf', { type: 'number', inputmode: 'numeric', min: 0 })),
        game,
        field('What do you notice?', 'brk.notice', { area: true, rows: 2 })),
      h('section', { class: 'card do' },
        h('h3', {}, 'Look for weak spots'),
        p('Make up a way to make and keep a passphrase, and tell a classmate exactly how it goes. Their job is to find a weak spot. Do not say where a real passphrase is kept. Talk about each of these.'),
        h('div', { class: 'stack' }, WEAK.map((w, i) => tick(w, 'brk.t' + i))),
        field('The weak spot my classmate found', 'brk.got', { area: true, rows: 2 }),
        field('What I told my classmate about theirs', 'brk.gave', { area: true, rows: 2, hint: 'Be kind and useful.' })),
    ];
  };

  const PARTS = [['spot', 'Spot'], ['roll', 'Roll'], ['count', 'Count'], ['break', 'Break']];
  const PART = { spot, roll, count, break: brk };
  V['build-and-break'] = () => [
    ...stepHead('build-and-break'),
    p('This step has four parts. Do them in order.'),
    ...K.parts('build-and-break', 'part', PARTS, PART),
  ];

  V.twist = K.twistView();

  V.explain = () => [
    ...stepHead('explain'),
    p('Go back to the person you met in Step 1.'),
    h('section', { class: 'card do' },
      h('h3', {}, 'Help your person'),
      p('Show them how it works with a practice passphrase. What they do next is their choice.'),
      h('p', {}, 'For a real passphrase, an adult should use a big list, with five rolls for each word. One such list, with instructions, is on ', out(EFF, 'this page from the Electronic Frontier Foundation'), '.'),
      p('If they roll their own, look away while they roll and while they read their words. You must not see them.'),
      h('div', { class: 'stack' },
        tick('I showed them with a practice passphrase first.', 'help.c1'),
        radios('What happened next? Each of these counts.', 'help.end', ENDS),
        tick('I never saw a real passphrase. None is on this page.', 'help.c3')),
      p('Where they use a passphrase, and how they keep it safe, is for them to decide. You do not need to know.'),
      field('What was hard for them?', 'help.hard', { area: true, rows: 2 }),
      field('What I did differently to help', 'help.changed', { area: true, rows: 2 }),
      field('What they said at the end', 'help.said', { area: true, rows: 2 })),
    h('section', { class: 'card do' },
      h('h3', {}, 'Say what you tested'),
      p('Tell a classmate or an adult, out loud. Then write it here.'),
      field('The idea I tested', 'say.claim', { hint: 'For example: “A person can pick numbers as well as a die can.”' }),
      field('What broke', 'say.broke', { area: true, rows: 2, hint: 'Say it plainly, even if your own idea was the one that broke.' }),
      field('Who I explained it to (how you know them, not their name)', 'say.to')),
    h('section', { class: 'card do' },
      h('h3', {}, 'Pass it on'),
      field('One tip for the next person who helps someone to roll a passphrase', 'say.tip', { area: true, rows: 2 })),
    K.aimCard(),
    nextRow('explain'),
  ];

  // ---------- evidence ----------
  const listLine = (name, a) => {
    if (a.length < 20) return `${name}: ${a.length} of 20 numbers.`;
    const s = Lib.seqStats(a, D6), g = Lib.bestGuess(a, D6);
    return `${name}: ${a.join(' ')}. Same number twice in a row ${times(s.doubles)}. Counts of 1 to 6: ${s.counts.join(', ')}. The guesser got ${g.right} of ${g.of}.`;
  };
  const record = () => {
    const L = [];
    const add = (...xs) => L.push(...xs);
    const kv = (k, v) => add(`${k}: ${text(v) || '(nothing yet)'}`);
    add('ROLL A PASSPHRASE. MY EVIDENCE', `Copied on ${when(Date.now())}`, 'No passphrase is kept in this record.', '');
    add('1 MEET'); kv('My person', S.meet.who); kv('A few passwords, or many', S.meet.many); kv('What is hard for them', S.meet.hard);
    add(`They said yes: ${S.meet.yes ? 'yes' : 'not yet'}. I will keep the one rule: ${S.meet.rule ? 'yes' : 'not ticked'}.`, '');
    add('2 THINK FIRST', S.first.t0 ? `First done on ${when(S.first.t0)}. Last changed on ${when(S.first.t1)}.` : 'Not done yet.');
    add(listLine('My numbers', S.first.head));
    kv('My guess: will a classmate tell which list is the die’s', { yes: 'Yes, they will tell', no: 'No, they will not', unsure: 'I am not sure' }[S.first.guess]); add('');
    add('3 THREE WAYS'); kv('Think of one yourself could be guessed by', S.ways.a); kv('Change a word with tricks could be guessed by', S.ways.b); kv('Let dice choose could be guessed by', S.ways.c);
    kv('Hardest to guess, I think', WAYS[S.ways.pick]); kv('Why', S.ways.why); add('');
    add('4 BUILD AND BREAK');
    add(listLine('The real die', S.spot.die));
    const n = S.spot.tests.length;
    add(n ? `Classmates who picked the real die: ${S.spot.tests.filter(Boolean).length} of ${n}.` : 'No classmate has tried to spot the die yet.');
    kv('Their reason, before the answer', S.spot.why);
    kv('What gave it away', S.spot.gave);
    add(listLine('My second try', S.spot.head2)); kv('What I did differently', S.spot.changed);
    add(listLine('A chatbot', S.spot.bot)); kv('What we found about the chatbot', S.spot.botNote);
    add(`Practice words rolled: ${S.roll.words}.`);
    kv('For a real passphrase I would trust numbers from', SOURCE[S.roll.source]); kv('Why', S.roll.why);
    kv('Passphrases of two words, worked out by me', S.count.two); kv('My advice on the list and the number of words', S.count.advice);
    const a = S.brk.last;
    add(a ? `The attacker found a secret of ${a.n} word${a.n === 1 ? '' : 's'} after ${Lib.group(a.tries)} tries. The page tried ${Lib.about(a.speed)} every second.` : 'The attacker has not been run yet.');
    add(`Choose or roll game: chosen words found in ${text(S.brk.cf) || '?'} of ${text(S.brk.cg) || '?'} games, rolled words found in ${text(S.brk.rf) || '?'} of ${text(S.brk.rg) || '?'} games.`); kv('What I noticed', S.brk.notice);
    add(`Weak spots talked about: ${WEAK.filter((w, i) => S.brk['t' + i]).length} of ${WEAK.length}.`); kv('The weak spot my classmate found', S.brk.got); kv('What I told my classmate', S.brk.gave); add('');
    add('5 THE TWIST'); kv('What changed', S.twist.what); kv('Keep', S.twist.keep); kv('Change', S.twist.change); kv('Why', S.twist.why); add('');
    add('6 EXPLAIN AND PASS ON');
    add(`Shown with a practice passphrase first: ${S.help.c1 ? 'yes' : 'not ticked'}. I never saw a real passphrase: ${S.help.c3 ? 'yes' : 'not ticked'}.`);
    kv('What happened next', Object.fromEntries(ENDS)[S.help.end]);
    kv('What was hard for them', S.help.hard); kv('What I did differently', S.help.changed); kv('What they said', S.help.said);
    kv('The idea I tested', S.say.claim); kv('What broke', S.say.broke); kv('Explained to', S.say.to); kv('My tip for the next person', S.say.tip); kv('What I want to make better next', S.say.next); add('');
    add('MENTOR'); kv('Level for testing a claim or a tool, and reporting what broke', K.levelName()); kv('My mentor’s sentence', S.mentor.says); kv('My sentence back', S.mentor.back);
    return L.join('\n');
  };

  V.evidence = K.evidenceView({
    record,
    has: () => [
      ['My numbers against a real die, tested by a classmate', S.first.head.length >= 20 && S.spot.die.length >= 20 && S.spot.tests.length > 0, ''],
      ['A second try, done a different way', S.spot.head2.length >= 20 && !!text(S.spot.changed), ''],
      ['Two words, counted by me', !!text(S.count.two), ''],
      ['The attacker, run at least once', !!S.brk.last, ''],
      ['The choose or roll game', num(S.brk.cg) > 0 && num(S.brk.rg) > 0, ''],
      ['My person, shown how, without my seeing a real passphrase', S.help.c1 && S.help.c3 && !!S.help.end, ''],
      ['What broke, said plainly', !!text(S.say.broke), ''],
      ['My first try, made before any help', !!S.first.t0, ''],
      ['The spoken explanation', !!text(S.say.to), ''],
    ],
  });

  // ---------- mentor notes ----------
  V.mentor = () => [
    ...K.mentorHead(),
    h('section', { class: 'card' },
      h('h3', {}, 'What this mission is for'),
      K.kv([
        ['Learners', 'Stage 4, usually at about age 10. Age is a guide: a learner starts at the stage that fits what they can already do. The circle is family and friends, and its questions are: is it fair, and is it true?'],
        ['Time', 'About 10 hours: 8 planned, and 2 left open for something that happened this term. The hours are a guide. Fit them to your learners and your timetable.'],
        ['Cybersecurity', 'Can I trust it when someone attacks it? The learner plays the attacker and counts the tries.'],
        ['Quantum', 'Can I trust secrets and chance? The learner compares a person, a program and nature as sources of a number that nobody can guess. Nothing here is quantum yet. Chance and evidence come first, and the quantum work of later stages builds on them.'],
        ['Informatics', 'Can I trust my own reasoning, written as steps? The learner follows a lookup rule exactly, and counts by multiplying.'],
        ['AI', 'Can I trust what a machine tells me? One short, planned test with the mentor beside the learner: is a chatbot a good die?'],
        ['Ideas', 'Chance, adversaries and evidence.'],
        ['Habit', 'Try again, differently, which is resilience in practice.'],
        ['Aim', 'What good will I do with it? In Step 6 the learner names what they want to make better next, and for whom.'],
        ['Returning case', 'The fair draw. It follows Scissors paper stone in Stage 1, and returns as Two qubits in Stage 8 and A draw anyone can check in Stage 9.'],
      ])),
    h('section', { class: 'card' },
      h('h3', {}, 'A plan for the hours'),
      K.table(['Session', 'Steps', 'Hours', 'What happens'], [
        ['1', 'Meet, Think first', '1', 'Learners have talked to their person at home. Twenty numbers from the head, and one guess.'],
        ['2', 'Three ways, Spot', '1', 'Three ways to make a secret. Twenty real rolls. Classmates try to spot the die.'],
        ['3', 'Spot, Roll', '1', 'A second try, done differently. The chatbot test. The chart, and the first practice passphrases.'],
        ['4', 'Roll', '1', 'A person, a program and nature as sources. Learners choose one and say why.'],
        ['5', 'Count', '1', 'Two words by hand. The counts for one to six words. Advice for their person.'],
        ['6', 'Break', '1', 'The attacker. The choose or roll game. Classmates look for weak spots.'],
        ['7', 'The twist', '1', 'Give the twist. Learners change their advice.'],
        ['8', 'Explain and pass on', '1', 'Learners have shown their person, or someone who plays the person. They say what they tested and what broke.'],
        ['Any', 'Open', '2', 'Something from this term, such as a news story about stolen passwords.'],
      ], [0, 2]),
      p('With about 5 hours, keep the two lists of twenty, the second try, the chart, the count for two words and the help for one person. Leave the attacker and the game for another term.')),
    h('section', { class: 'card' },
      h('h3', {}, 'Answers'),
      p('Two words: 216 × 216 = 46,656. Each extra word multiplies the count by 216. The Count part shows the rest.'),
      p('Twenty rolls of a fair die have 19 neighbouring pairs. About 3 of them match. A set of twenty rolls with no match at all turns up about 3 times in 100.'),
      p('One classmate who picks the real die proves little, because a coin would pick it half the time. Look at the reason, which is given before the answer, and at how many classmates picked it.'),
      p('In the game, 6 guesses among 36 words find a rolled word in 1 game out of 6 on average. Nobody knows in advance what a class will find for chosen words. That is the experiment.')),
    h('section', { class: 'card' },
      h('h3', {}, 'The twist'),
      p('Give it in session 7. Do not announce it earlier. Choose one.'),
      h('ul', { class: 'plain' },
        h('li', {}, h('b', {}, 'Too long. '), 'Their person says that six words are too many to type on a phone. Look for an answer that matches the risk: fewer words where a login locks after a few wrong tries, and the full length for the one passphrase that guards the others. Fewer words lean on that lock, and a learner must not test it on a real account. Where they are not sure that a login locks, the advice stays at six words.'),
        h('li', {}, h('b', {}, 'Another language. '), 'Their person does not read English easily. Look for a chart of 216 words in the family’s language, or of pictures, read with the same three rolls.'),
        h('li', {}, h('b', {}, 'The site says no. '), 'A site demands a capital letter and a number, or allows only 16 characters. Look for a rule that keeps the dice in charge, such as rolling for the number too.')),
      p('What to keep: the advice before, the advice after, and the reasons.')),
    h('section', { class: 'card' },
      h('h3', {}, 'The moment that tests the habit'),
      p('A habit is real only when it costs something. Here it costs pride, twice. A classmate may tell the learner’s list from the die’s at a glance. Later, their person may find the rolled passphrase too hard and want to go back to the old way.'),
      p('A learner who makes the second list in a new way, or finds another way to help their person, has kept the habit. One who repeats the first try has not kept it yet. Habits are never scored. Write one sentence about what you saw, and the learner writes one sentence back.'),
      field('My one sentence', 'mentor.says', { area: true, rows: 2 })),
    h('section', { class: 'card' },
      h('h3', {}, 'What to look for'),
      h('ol', { class: 'plain' }, h('li', {}, 'Did the learner do the thinking? The twenty numbers and the count for two words show it.'), h('li', {}, 'Can they explain it and change it? Ask them to find a word on the chart from three rolls that you call out.'), h('li', {}, 'Did they keep the habit when it cost something?')),
      p('This mission gives evidence for one thing a learner can be trusted to do by the end of Stage 4: test a claim or a tool, and report what broke. A level is a permission. You grant it on the evidence, and you can take it back.'),
      K.levelPick('Level for testing a claim or a tool, and reporting what broke')),
    h('section', { class: 'card' },
      h('h3', {}, 'With no devices'),
      p('Copy the whole chart from the Roll part onto paper, one block to a page. Learners keep both lists of twenty on paper and count the matching neighbours by hand. A coin decides which list is List A. A classmate plays the attacker by reading a block from the top while the class counts the tries. The count for two words needs long multiplication or a calculator.')),
    h('section', { class: 'card' },
      h('h3', {}, 'Safety and permission'),
      h('ul', { class: 'plain' },
        h('li', {}, 'Send a note home before Step 1. It says what the learner will ask and will never ask, and that an adult may say no or stop at any time.'),
        h('li', {}, 'No real password or passphrase is typed on the page, said aloud or shown to the learner. The page saves no passphrase, including practice ones.'),
        h('li', {}, 'The chatbot test is one planned question, asked with the mentor. Nothing personal is typed into the tool. If the tool has an age limit, the adult operates it. Some chatbots run a small program to roll, and others write numbers that only look rolled. A chatbot may not describe itself correctly, so the checks matter more than its answer.'),
        h('li', {}, 'The learner offers. Their person decides whether to change anything, where to use a passphrase and how to keep it. Nobody reports that choice.'),
        h('li', {}, 'A no counts. If the person says no, has no time or wants to practise only, the learner finishes all the same. You, a classmate or another adult can play the person, with practice words only.'),
        h('li', {}, 'The small chart is for learning. Four words from it give about 2 billion passphrases, which is too few for a passphrase that guards other passwords. For real use, point adults to a big list with five rolls for each word.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Lessons to draw on'),
      h('ul', { class: 'plain' },
        h('li', {}, out(CT + 'codes-2', 'Lift lamps'), ' (SG Computing Thinkers, Primary 3 to 4): lamps that are on or off add up to a floor number. Each extra lamp doubles how many numbers can be shown.'),
        h('li', {}, out(CYBER, 'Cyber news pathway'), ': the Grade 3 outcome “Make a long passphrase you can remember, and keep it private”, and its practice task Build a passphrase.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Why it is built this way'),
      h('ul', { class: 'plain' },
        h('li', {}, 'A review of research for the Nuffield Foundation found that young children have even more difficulty with randomness than adults do, and that by about ten many children connect randomness with fairness (', out('https://www.nuffieldfoundation.org/sites/default/files/files/NUFFIELD_FOUNDATION_CUoP_SUMMARY_REPORT.pdf', 'Bryant and Nunes, 2012'), ').'),
        h('li', {}, 'In a study of 3,429 people aged 4 to 91, the ability to behave randomly peaked at about 25. Its tasks included making up rolls of a die (', out('https://pmc.ncbi.nlm.nih.gov/articles/PMC5390965', 'Gauvrit and others, 2017'), '). It does not give separate results for ages 9 and 10.'),
        h('li', {}, 'The Electronic Frontier Foundation publishes a list of 7,776 words for five dice. Six words from it give 221,073,919,720,733,357,899,776 possible passphrases (', out(EFF, 'EFF'), ').'),
        h('li', {}, 'The Cyber Security Agency of Singapore advises a passphrase of at least 12 characters, made by stringing together five different words that relate to a memory of your own, and advises people not to write passwords down (', out('https://www.csa.gov.sg/our-programmes/cybersecurity-outreach/cybersecurity-campaigns/the-unseen-enemy-campaign/enable-2fa-and-use-strong-passphrases/', 'CSA'), '). This mission asks a further question, which the learner tests: what changes if dice choose the words?'),
        h('li', {}, 'The trillion tries a second in the Count part is a supposition. Real speeds depend on the attacker’s computers and on how a service stores passwords, which learners meet in Stage 7.')),
      p('Facts and links were checked on 29 December 2026. Check them again by 30 June 2027.', 'hint')),
    h('p', {}, h('a', { href: '#start' }, 'Back to the mission')),
  ];

  K.start(V);
})();
