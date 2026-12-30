'use strict';
// The second-hand sale: one mission page for Stage 5, used by a team. What the team types stays in S, in this browser.
(() => {
  const STEPS = [
    ['meet', 'Meet', 'Ask ten likely buyers what they would buy, and for how much.', 'Meet your buyers'],
    ['think-first', 'Think first', 'Set one price by yourself, and make one prediction.'],
    ['three-ways', 'Three ways', 'Look at three ways to keep the record. Agree where the money will go.', 'Three ways to keep the record'],
    ['build-and-break', 'Build and break', 'Set the prices. Practise the record. Try to cheat it. Then run the sale.'],
    ['twist', 'The twist', 'Something changes. Your mentor will tell you what.'],
    ['explain', 'Explain and pass on', 'Compare what buyers said with what they did. Report to every seller.'],
  ];
  const WHO = [['', 'Choose'], ['classmate', 'My age'], ['older', 'Older pupil'], ['parent', 'Parent'], ['teacher', 'Teacher'], ['adult', 'Other adult']];
  const WHAT = [['', 'Choose'], ['book', 'Book'], ['toy', 'Toy or game'], ['uniform', 'Uniform'], ['nothing', 'Nothing']];
  const KEEP = { book: 'One book, one keeper', lists: 'Every seller keeps a list', codes: 'One record that checks itself' };
  const MONEY = { own: 'Each seller keeps what their own things sold for', share: 'Each seller keeps a part, and a part goes to something we agreed on', all: 'All of it goes to something we agreed on' };
  const PAY = { cash: 'Cash', paynow: 'PayNow to our adult' };
  // The two ways to follow one payment on Sale day. Each counts, so nobody needs a real payment to finish.
  const HOW = [['paper', 'A made-up payment, on paper.'], ['real', 'A real payment. Our adult told us what their app showed.']];
  // The made-up payment is the first PayNow sale of the practice record.
  const PAPER = Sale.PRACTICE.find((x) => x[3] === 'paynow');
  const ABS = 'https://www.abs.org.sg/PayNow';
  const MAS = 'https://www.mas.gov.sg/development/e-payments/paynow';

  // ---------- state ----------
  const blank = () => ({
    v: 1,
    part: 'prices',
    meet: { buyers: Array.from({ length: 10 }, () => ({ who: '', what: '', pay: '' })), ok1: false, ok2: false, ok3: false },
    first: { price: '', how: '', guess: '', idea: '', t0: 0, t1: 0 },
    ways: { a: '', b: '', c: '', pick: '', why: '', money: '', agreed: '' },
    items: Array.from({ length: 3 }, () => ({ what: '', seller: '', price: '' })),
    price: { fair: '', poster: '' },
    log: [{ ask: '', kept: '', threw: '' }],
    practice: [],
    sale: [],
    cheat: { n: '', to: '', one: false, two: false, limit: '', got: '', gave: '' },
    day: { cash: '', start: '', added: '', out: '', paynow: '', left: '', did: '' },
    qr: { how: '', payer: '', receiver: '', keeps: '', trust: '' },
    twist: { what: '', keep: '', change: '', why: '' },
    after: { came: '', bought: '', unsure: '', why: '', helped: '', s1: false, s2: false, s3: false, every: false },
    say: { to: '', keep: '', change: '', next: '' },
    mentor: { level: '', says: '', back: '' },
  });
  const K = Kit.make({
    key: 'huat-second-hand-sale-1', file: 'the-second-hand-sale-evidence.txt', steps: STEPS, blank, stamps: ['first'],
    fix: (s) => {
      if (!s.log.length) s.log = [{ ask: '', kept: '', threw: '' }];
      if (!s.items.length) s.items = [{ what: '', seller: '', price: '' }];
      // The first tick of the report once asked about the last code alone. It asks about every line now, so an old tick is taken off once.
      if (!s.after.every) { s.after.s1 = false; s.after.every = true; }
    },
    labels: { evidence: 'Our evidence' },
  });
  const { S, h, put, p, out, when, text, field, tick, pick, radios, changed, stepHead, nextRow, CT, CYBER } = K;
  const { money, cents } = Sale;
  const things = (n) => (n === 1 ? '1 thing' : `${n} things`);
  const lines = (n) => (n === 1 ? '1 line' : `${n} lines`);
  const over = (n) => (n === 1 ? '1 of your things costs more than that.' : `${n} of your things cost more than that.`);

  const buyers = () => {
    const b = S.meet.buyers.filter((x) => x.what);
    const yes = b.filter((x) => x.what !== 'nothing');
    const pays = yes.map((x) => cents(x.pay)).filter((c) => c !== null && c > 0);
    const n = (k) => b.filter((x) => x.what === k).length;
    return { asked: b.length, yes: yes.length, book: n('book'), toy: n('toy'), uniform: n('uniform'), mid: Sale.median(pays) };
  };
  // The cash that came from sales, in cents: what is in the box now, less the change from the start and any money put in, plus any money
  // taken out. An empty box for one of those three is read as nothing. It is null while the cash is not typed, or one of the four is not an amount.
  const counted = () => {
    const now = cents(S.day.cash);
    const [start, added, out] = ['start', 'added', 'out'].map((k) => (text(S.day[k]) === '' ? 0 : cents(S.day[k])));
    if (now === null || start === null || added === null || out === null) return null;
    return { now, start, added, out, cash: Sale.fromSales(now, start, added, out) };
  };
  const priced = () => S.items.map((it, i) => ({ i, what: text(it.what), seller: text(it.seller), cents: cents(it.price) })).filter((x) => x.what && x.cents !== null);

  const started = {
    meet: () => S.meet.buyers.some((x) => x.what),
    'think-first': () => text(S.first.price) || text(S.first.guess),
    'three-ways': () => S.ways.pick || S.ways.money || text(S.ways.a),
    'build-and-break': () => priced().length || S.practice.length || S.sale.length,
    twist: () => text(S.twist.what),
    explain: () => text(S.after.came) || text(S.after.helped) || text(S.say.to),
  };

  // ---------- views ----------
  const V = {};

  V.start = K.startView({
    eyebrow: 'Stage 5 mission', title: 'The second-hand sale',
    lede: 'Books, toys and uniforms that one family has outgrown are useful to another. Run a small sale of them. Ask buyers before you collect anything, set fair prices, and keep a record that every seller can check.',
    meta: ['About 10 hours', 'A team of three to five', 'Financial literacy', 'Web3', 'Informatics'],
    have: ['Ten buyers’ answers, asked before you collected a single thing.', 'A sale record that every seller can check.', 'An answer to one question: when someone pays by QR code, which records change, and who keeps them?'],
    forWhom: 'You do this for the buyers, and for every seller who trusts you with their things.',
    started, hint: 'Use seller numbers, not names. Do not write phone numbers or bank details on this page.',
  });

  V.meet = () => {
    const sum = p('', 'out');
    const draw = () => {
      const b = buyers();
      sum.textContent = b.asked ? `${b.asked} of 10 asked. ${b.yes} would buy something: ${b.book} a book, ${b.toy} a toy or a game, ${b.uniform} a uniform.` + (b.mid !== null ? ` The middle price they named is ${money(b.mid)}.` : '') : 'Nobody asked yet.';
    };
    K.live((path) => { if (path.startsWith('meet.buyers')) draw(); });
    draw();
    return [
      ...stepHead('meet'),
      p('Do not collect anything yet. First find out what people would buy.'),
      h('section', { class: 'card' },
        h('h3', {}, 'Who to ask'),
        h('ul', { class: 'plain' },
          h('li', {}, 'Ask ten people who might come to your sale: people your own age, older pupils, parents and teachers.'),
          h('li', {}, 'Do not ask younger children to buy.'),
          h('li', {}, 'A person may not want to answer. Thank them, and ask someone else.'),
          h('li', {}, 'A person who answers may say that they would buy nothing. Choose “Nothing”. That answer is useful too.'))),
      h('section', { class: 'card do' },
        h('h3', {}, 'Ten buyers'),
        p('Ask each one: what would you buy at a second-hand sale, and what is the most you would pay for it?'),
        p('Then offer each one a card with their row number on it, and no name. Ask them to show the card if they come to the sale. They are free to say no.'),
        h('ol', { class: 'lrows' }, S.meet.buyers.map((x, i) => h('li', { class: 'lrow' },
          h('span', { class: 'n' }, i + 1),
          pick('Who', `meet.buyers.${i}.who`, WHO),
          pick('Would buy', `meet.buyers.${i}.what`, WHAT),
          field('Most they would pay ($)', `meet.buyers.${i}.pay`, { inputmode: 'decimal' })))),
        sum),
      h('section', { class: 'card' },
        h('h3', {}, 'Ask first'),
        tick('An adult has agreed to hold the money: a teacher, a parent or a group leader.', 'meet.ok1'),
        tick('We have a place and a time, and the person in charge of the place said yes.', 'meet.ok2'),
        tick('Each seller’s family agrees to what that seller will bring.', 'meet.ok3')),
      nextRow('meet'),
    ];
  };

  V['think-first'] = () => {
    const stamp = p('', 'hint');
    const showStamp = () => { stamp.textContent = S.first.t0 ? `First written on ${when(S.first.t0)}.` + (S.first.t1 - S.first.t0 > 60000 ? ` Last changed on ${when(S.first.t1)}.` : '') + ' Your evidence keeps both times.' : ''; };
    K.live((path) => { if (path.startsWith('first.')) showStamp(); });
    showStamp();
    return [
      ...stepHead('think-first'),
      p('Each of you does this alone, on paper, before the team talks. Then choose one person’s answers to type here.'),
      h('section', { class: 'card do' },
        h('h3', {}, 'One price'),
        p('Look at what your ten buyers said. A storybook in good condition is on your table.'),
        field('The price I would put on it ($)', 'first.price', { inputmode: 'decimal' }),
        field('How I chose that price', 'first.how', { area: true, rows: 2 })),
      h('section', { class: 'card do' },
        h('h3', {}, 'One prediction'),
        field('Of the buyers who said they would buy something, how many will really buy on the day?', 'first.guess', { type: 'number', inputmode: 'numeric', min: 0, max: 10, hint: 'Write one number. You will check it after the sale.' })),
      h('section', { class: 'card do' },
        h('h3', {}, 'One idea'),
        field('After the sale, how could a seller be sure that the record of their sales is right?', 'first.idea', { area: true, rows: 2 })),
      stamp,
      nextRow('think-first'),
    ];
  };

  V['three-ways'] = () => [
    ...stepHead('three-ways'),
    p('Sellers hand you their things and trust you with the money. Here are three ways to keep the record. For each one, think how it could go wrong, by mistake or on purpose.'),
    h('div', { class: 'ways' },
      h('section', { class: 'card' }, h('h3', {}, KEEP.book), p('One person writes every sale in a book.'), field('How could it go wrong?', 'ways.a', { area: true, rows: 2 })),
      h('section', { class: 'card' }, h('h3', {}, KEEP.lists), p('Each seller writes down their own sales.'), field('How could it go wrong?', 'ways.b', { area: true, rows: 2 })),
      h('section', { class: 'card' }, h('h3', {}, KEEP.codes), p('Every sale is a line with a short check code. The code is made from that line and the code before it. After each sale the code is read aloud, and the sellers write it down.'), field('How could it go wrong?', 'ways.c', { area: true, rows: 2 }))),
    h('section', { class: 'card do' },
      radios('The way we choose', 'ways.pick', Object.entries(KEEP)),
      field('Why?', 'ways.why', { area: true, rows: 2 })),
    h('section', { class: 'card do' },
      h('h3', {}, 'Where will the money go?'),
      p('Agree this before the sale, with every seller. Changing it afterwards is not fair to them.'),
      radios('We agreed', 'ways.money', Object.entries(MONEY)),
      field('The details, and who agreed', 'ways.agreed', { area: true, rows: 2, hint: 'For example: half to each seller, and half to the class library. Use seller numbers, not names.' })),
    nextRow('three-ways'),
  ];

  // ---------- Step 4, part 1: prices ----------
  const prices = () => {
    const list = h('ol', { class: 'lrows' });
    const sum = p('', 'out');
    const drawSum = () => {
      const it = priced(), b = buyers();
      if (!it.length) { sum.textContent = 'No prices yet.'; return; }
      const c = it.map((x) => x.cents).sort((a, z) => a - z);
      sum.textContent = `${things(it.length)} with a price. Lowest ${money(c[0])}, middle ${money(Sale.median(c))}, highest ${money(c[c.length - 1])}.` + (b.mid !== null ? ` The middle price that your buyers named was ${money(b.mid)}. ${over(it.filter((x) => x.cents > b.mid).length)}` : '');
    };
    const drawList = () => put(list, S.items.map((x, i) => h('li', { class: 'lrow' },
      h('span', { class: 'n' }, i + 1),
      field('What it is', `items.${i}.what`),
      field('Seller number', `items.${i}.seller`),
      field('Price ($)', `items.${i}.price`, { inputmode: 'decimal' }))));
    K.live((path) => { if (path.startsWith('items.')) drawSum(); });
    drawList(); drawSum();
    return [
      h('h3', {}, 'Set the prices'),
      p('Now collect the things. Give every seller a number, such as S1, and list what they bring.'),
      h('section', { class: 'card do' },
        h('h3', {}, 'Things for sale'),
        list,
        h('div', { class: 'row' }, h('button', { class: 'btn quiet', type: 'button', onclick: () => { S.items.push({ what: '', seller: '', price: '' }); changed('items.add'); drawList(); } }, 'Add another thing')),
        sum),
      h('section', { class: 'card do' },
        h('h3', {}, 'Fair prices'),
        h('ul', { class: 'plain' },
          h('li', {}, 'Put the price on every thing, where a buyer can see it before asking.'),
          h('li', {}, 'The same thing in the same condition has the same price for everyone.'),
          h('li', {}, 'Say plainly if something is worn, or has a piece missing.')),
        field('How we made our prices fair', 'price.fair', { area: true, rows: 2 })),
      h('section', { class: 'card do' },
        h('h3', {}, 'Tell your buyers'),
        p('Write a short poster or message. It says what is for sale, when, where, and that every price is marked. If an AI helper writes a first draft, check every fact and put it in your own words.'),
        field('Our poster or message', 'price.poster', { area: true, rows: 4 })),
      K.aiLog('Write one entry each time your team used an AI helper in this mission. Your mentor reads it to see who did the thinking.'),
    ];
  };

  // ---------- the record: used for practice, and again on the day ----------
  const record = (path, o = {}) => {
    const L = () => S[path];
    let last = null;
    const said = p('', 'flag');
    const sel = h('select', { id: `f-${path}-item` });
    const typed = { what: h('input', { id: `f-${path}-what`, type: 'text', autocomplete: 'off' }), seller: h('input', { id: `f-${path}-seller`, type: 'text', autocomplete: 'off' }), price: h('input', { id: `f-${path}-price`, type: 'text', inputmode: 'decimal', autocomplete: 'off' }) };
    const typedBox = h('div', { class: 'two' },
      h('div', { class: 'field' }, h('label', { for: typed.what.id }, 'What it is'), typed.what),
      h('div', { class: 'field' }, h('label', { for: typed.seller.id }, 'Seller number'), typed.seller),
      h('div', { class: 'field' }, h('label', { for: typed.price.id }, 'Price ($)'), typed.price));
    const pays = Object.entries(PAY).map(([v, t], i) => { const el = h('input', { id: `f-${path}-pay-${i}`, type: 'radio', name: `f-${path}-pay`, value: v }); el.checked = i === 0; return h('label', { class: 'check', for: el.id }, el, h('span', {}, t)); });
    const back = h('select', { id: `f-${path}-back` });
    const receipt = h('div', {});
    const body = h('div', { class: 'stack' });
    const fill = () => {
      const sold = Sale.soldItems(L());
      const keep = sel.value;
      put(sel, priced().filter((x) => !sold.has(x.i)).map((x) => h('option', { value: String(x.i) }, `${x.what} · ${x.seller || 'no seller number'} · ${money(x.cents)}`)), h('option', { value: 'type' }, 'Something that is not on the list'));
      if ([...sel.options].some((op) => op.value === keep)) sel.value = keep;
      typedBox.hidden = sel.value !== 'type';
      const gone = new Set(L().filter((x) => x.of).map((x) => x.of));
      put(back, h('option', { value: '' }, 'Choose a line'), L().filter((x) => !x.of && !gone.has(x.n)).map((x) => h('option', { value: String(x.n) }, `Line ${x.n}: ${x.item}, ${money(x.cents)}`)));
    };
    const draw = () => {
      const all = L(), t = Sale.totals(all), ok = Sale.check(all);
      put(receipt, last ? h('div', { class: 'receipt', 'aria-live': 'polite' },
        h('b', {}, `Receipt ${last.n}`),
        h('span', {}, last.of ? `Came back: ${last.item}. ${money(-last.cents)} returned to the buyer.` : `${last.item}${last.seller ? `, from seller ${last.seller}` : ''}. ${money(last.cents)}, paid by ${last.pay === 'paynow' ? 'PayNow' : 'cash'}.`),
        h('span', { class: 'code' }, last.code),
        h('span', { class: 'hint' }, 'Read the receipt number, the seller, the price and the code aloud. Every seller writes them down.')) : null);
      put(body,
        all.length ? K.table(['Line', 'Thing', 'Seller', 'Price', 'Paid by', 'Code'], all.map((x) => [x.n, x.of ? `Came back: ${x.item} (line ${x.of})` : x.item, x.seller, money(x.cents), x.pay === 'paynow' ? 'PayNow' : 'Cash', x.code]), [0, 3]) : p('No sales in this record yet.', 'hint'),
        all.length ? p(ok.ok ? `All ${lines(all.length)} match their codes.` : `Line ${ok.bad} does not match its code. The record was changed after it was written.`, ok.ok ? 'fine' : 'flag') : null,
        all.length ? p(`Cash ${money(t.cash)}. PayNow ${money(t.paynow)}. Total ${money(t.all)}. ${things(t.sold)} sold${t.refunds ? `, and ${t.refunds} came back` : ''}.`) : null,
        all.length ? K.table(['Seller', 'Their things sold for'], Object.keys(t.bySeller).sort().map((s) => [s || '(no number)', money(t.bySeller[s])]), [1]) : null);
      body.querySelectorAll('td:last-child').forEach((td) => { if (td.closest('table').querySelector('th:last-child').textContent === 'Code') td.className = 'code'; });
    };
    const sell = () => {
      said.textContent = '';
      let entry;
      if (sel.value === 'type') {
        const c = cents(typed.price.value);
        if (!text(typed.what.value) || !text(typed.seller.value) || c === null) { said.textContent = 'Type what it is, the seller number and a price such as 2 or 2.50.'; return; }
        entry = { item: typed.what.value, seller: typed.seller.value, cents: c, i: -1 };
      } else {
        const x = priced().find((y) => String(y.i) === sel.value);
        if (!x) { said.textContent = 'Choose a thing first.'; return; }
        entry = { item: x.what, seller: x.seller, cents: x.cents, i: x.i };
      }
      const pay = pays.map((l) => l.querySelector('input')).find((el) => el.checked).value;
      last = Sale.add(S[path], { ...entry, pay, t: Date.now() });
      typed.what.value = ''; typed.seller.value = ''; typed.price.value = '';
      changed(path + '.add'); fill(); draw();
    };
    const giveBack = () => {
      said.textContent = '';
      if (!back.value) { said.textContent = 'Choose the line of the thing that came back.'; return; }
      last = Sale.refund(S[path], Number(back.value), Date.now());
      changed(path + '.add'); fill(); draw();
    };
    const sample = () => { Sale.PRACTICE.forEach(([item, seller, c, pay]) => Sale.add(S[path], { item, seller, cents: c, pay, i: -1, t: Date.now() })); last = null; changed(path + '.add'); fill(); draw(); };
    sel.addEventListener('change', () => { typedBox.hidden = sel.value !== 'type'; });
    fill(); draw();
    return h('section', { class: 'card tool' },
      h('h3', {}, o.title),
      p(o.intro),
      h('div', { class: 'field' }, h('label', { for: sel.id }, 'The thing that was sold'), sel),
      typedBox,
      h('fieldset', {}, h('legend', {}, 'Paid by'), pays),
      h('div', { class: 'row' }, h('button', { class: 'btn', type: 'button', onclick: sell }, 'Record the sale'),
        o.practice ? h('button', { class: 'btn quiet', type: 'button', onclick: sample }, 'Add six made-up sales') : null),
      said,
      receipt,
      body,
      h('details', {}, h('summary', {}, 'A buyer brings something back'),
        p('Nothing in the record is rubbed out. A thing that comes back gets a new line, and the buyer gets their money back.'),
        h('div', { class: 'field' }, h('label', { for: back.id }, 'The sale that is being undone'), back),
        h('div', { class: 'row' }, h('button', { class: 'btn quiet', type: 'button', onclick: giveBack }, 'Record that it came back'))),
      o.practice ? h('div', { class: 'row' }, K.twice('Clear the practice record', 'Press again to clear the practice record', () => { S[path] = []; last = null; changed(path + '.clear'); fill(); draw(); }, 'linkish')) : null);
  };

  const practise = () => [
    h('h3', {}, 'Practise the record'),
    p('Rehearse before the day. One of you is the keeper, one is a buyer, and the rest are sellers with paper and a pencil.'),
    h('section', { class: 'card' },
      h('h3', {}, 'How the record checks itself'),
      h('ol', { class: 'plain' },
        h('li', {}, 'Every sale is one line: the thing, the seller, the price and how it was paid.'),
        h('li', {}, 'The page turns the line, together with the code of the line before it, into a check code of five characters.'),
        h('li', {}, 'The keeper reads the receipt number, the seller, the price and the code aloud. Every seller writes them down, and rings their own lines.'),
        h('li', {}, 'If anyone changes an old line later, its code changes, and so does every code after it. The sellers’ paper will not agree.'))),
    record('practice', { practice: true, title: 'The practice record', intro: 'These sales are for practice. Use made-up sales, or the things on your list.' }),
    h('p', { class: 'hint' }, 'A check that catches a change is an old idea. Try ', out(CT + 'codes-3', 'Spot the flip'), ' on SG Computing Thinkers.'),
  ];

  // ---------- Step 4, part 3: cheat ----------
  const cheat = () => {
    const box = h('div', { class: 'stack', 'aria-live': 'polite' });
    const show = (t, note) => {
      const L = S.practice;
      put(box,
        K.table(['Line', 'Price', 'Sellers wrote', 'Code now'], L.map((x, i) => [x.n, x.cents === t.after[i].cents ? money(x.cents) : `${money(x.cents)} to ${money(t.after[i].cents)}`, x.code, t.after[i].code]), [0]),
        p(t.total === t.before ? `The total is still ${money(t.total)}. A keeper who checks only the total sees nothing.` : `The total went from ${money(t.before)} to ${money(t.total)}.`),
        p(`Codes that no longer match what the sellers wrote: ${t.differ.length === 1 ? 'line' : 'lines'} ${t.differ.join(', ')}.`, 'flag'),
        note ? p(note, 'hint') : null);
      box.querySelectorAll('tr').forEach((tr, i) => { if (!i) return; const tds = tr.querySelectorAll('td'); tds[2].className = 'code'; tds[3].className = 'code'; if (t.differ.includes(i)) tr.className = 'differ'; });
    };
    const one = () => {
      const n = Number(S.cheat.n), c = cents(S.cheat.to);
      if (!n || n > S.practice.length || c === null) { put(box, p('Choose a line, and type a new price such as 1 or 1.50.', 'flag')); return; }
      if (S.practice[n - 1].cents === c) { put(box, p('That is the price it already has. Type a different one.', 'flag')); return; }
      S.cheat.one = true; changed('cheat.one');
      show(Sale.tamper(S.practice, [[n, c]]));
    };
    const two = () => {
      const sales = S.practice.filter((x) => !x.of && x.cents >= 100);
      if (sales.length < 2) { put(box, p('This needs two sales of at least $1.00.', 'flag')); return; }
      const a = sales[0], b = sales[sales.length - 1];
      S.cheat.two = true; changed('cheat.two');
      show(Sale.tamper(S.practice, [[a.n, a.cents + 100], [b.n, b.cents - 100]]), `Line ${a.n} went up by $1.00, and line ${b.n} went down by $1.00.`);
    };
    if (S.practice.length < 4) return [
      h('h3', {}, 'Try to cheat'),
      p('This part uses the practice record. Record at least four practice sales in the Record part first.', 'note'),
    ];
    put(box, p('Nothing changed yet.', 'hint'));
    return [
      h('h3', {}, 'Try to cheat'),
      p('Suppose the keeper is not honest. They hold the device, so they can change an old line and work out every code again. Try it on the practice record. The real record is not touched.'),
      h('section', { class: 'card tool' },
        h('h3', {}, 'Change a price quietly'),
        pick('The line to change', 'cheat.n', [['', 'Choose a line'], ...S.practice.map((x) => [String(x.n), `Line ${x.n}: ${x.of ? 'came back, ' : ''}${x.item}, ${money(x.cents)}`])]),
        field('Its new price ($)', 'cheat.to', { inputmode: 'decimal' }),
        h('div', { class: 'row' },
          h('button', { class: 'btn', type: 'button', onclick: one }, 'Change it and work out the codes again'),
          h('button', { class: 'btn quiet', type: 'button', onclick: two }, 'Make two changes that cancel')),
        box),
      h('section', { class: 'card do' },
        h('h3', {}, 'What a code cannot catch'),
        p('A sale that was never written down has no line and no code. So the record is not enough by itself.'),
        field('What else will you count or check on the day?', 'cheat.limit', { area: true, rows: 2 })),
      h('section', { class: 'card do' },
        h('h3', {}, 'Swap with another team'),
        p('Let another team try to cheat your practice record while your sellers hold their paper. Then try theirs.'),
        field('What they tried, and what caught it', 'cheat.got', { area: true, rows: 2 }),
        field('What we told them about their record', 'cheat.gave', { area: true, rows: 2, hint: 'Be kind and useful.' })),
    ];
  };

  // ---------- Step 4, part 4: the day ----------
  const day = () => {
    const sum = h('div', { class: 'stack' });
    const draw = () => {
      const t = Sale.totals(S.sale), rows = [];
      const c = counted(), pn = cents(S.day.paynow), left = text(S.day.left) === '' ? null : Number(S.day.left);
      const gap = (name, counted, recorded) => { if (counted === null) return; const d = counted - recorded; rows.push([d === 0 ? 'fine' : 'flag', `${name}: the record says ${money(recorded)}, and the count is ${money(counted)}. ` + (d === 0 ? 'They match.' : d < 0 ? `${money(-d)} is missing.` : `There is ${money(d)} too much.`)]); };
      if (c) {
        if (c.start || c.added || c.out) rows.push(['', `Cash from sales: ${money(c.now)} in the box` + (c.start ? `, less ${money(c.start)} from the start` : '') + (c.added ? `, less ${money(c.added)} put in` : '') + (c.out ? `, plus ${money(c.out)} taken out` : '') + `, is ${money(c.cash)}.`]);
        gap('Cash', c.cash, t.cash);
      } else if (cents(S.day.cash) !== null) rows.push(['flag', 'Type each amount as a number, such as 10 or 10.50.']);
      gap('PayNow', pn, t.paynow);
      if (left !== null && Number.isFinite(left)) {
        const listed = priced().length, extra = S.sale.filter((x) => !x.of && x.i < 0).length, expect = listed - Sale.soldItems(S.sale).size;
        rows.push([left === expect ? 'fine' : 'flag', `Things left: the list and the record say ${expect}, and the count is ${left}. ` + (left === expect ? 'They match.' : 'They do not match.') + (extra ? ` ${things(extra)} sold from outside the list.` : '')]);
      }
      put(sum, rows.length ? rows.map(([cls, s]) => p(s, cls)) : p('Fill in the counts after the sale.', 'hint'));
    };
    K.live((path) => { if (path.startsWith('day.') || path.startsWith('sale.')) draw(); });
    draw();
    return [
      h('h3', {}, 'Sale day'),
      p('This is the real record. Nothing in it can be rubbed out.'),
      h('section', { class: 'card' },
        h('h3', {}, 'Before you open'),
        h('ul', { class: 'plain' },
          h('li', {}, 'Every thing has its price on it.'),
          h('li', {}, 'Every seller has paper and a pencil for the codes.'),
          h('li', {}, 'An adult holds the money. If someone pays by PayNow, they pay that adult.'),
          h('li', {}, 'Two of you have counted the change in the box with the adult, and written the amount down. It is not money from the sale.'),
          h('li', {}, 'The adult checks their own bank app before a thing is handed over. A screen on the buyer’s phone does not show that the money arrived.'),
          h('li', {}, 'One of you holds the list of your ten buyers, to tick each card that a buyer shows.'),
          h('li', {}, 'A buyer is free to say no. Nobody is pressed to buy, and you do not sell to younger children.'))),
      record('sale', { title: 'The sale record', intro: 'Record each sale as it happens. Give the buyer a receipt with the code on it.' }),
      h('section', { class: 'card do' },
        h('h3', {}, 'Count up'),
        p('Two people count, with the adult who holds the money.'),
        h('div', { class: 'two' },
          field('Cash in the box now ($)', 'day.cash', { inputmode: 'decimal' }),
          field('Change that was in the box at the start ($)', 'day.start', { inputmode: 'decimal' }),
          field('PayNow received, from the adult’s app ($)', 'day.paynow', { inputmode: 'decimal' }),
          field('Things left on the table', 'day.left', { type: 'number', inputmode: 'numeric', min: 0 })),
        h('details', { open: !!(text(S.day.added) || text(S.day.out)) }, h('summary', {}, 'Money went into the box, or came out, during the sale'),
          p('Write it here, so that the count stays right. Money given back to a buyer has its own line in the record, so leave it out here. A note that is swapped for coins changes nothing.'),
          h('div', { class: 'two' },
            field('Put in during the sale ($)', 'day.added', { inputmode: 'decimal' }),
            field('Taken out during the sale ($)', 'day.out', { inputmode: 'decimal' }))),
        sum,
        p('If the numbers do not match, say so. Do not make them match.'),
        p('Then save your evidence as a file, before anyone closes this page.', 'hint'),
        field('What did not match, and what we did about it', 'day.did', { area: true, rows: 2 })),
      h('section', { class: 'card do' },
        h('h3', {}, 'Follow one QR payment'),
        p('Follow one PayNow payment, from a buyer to the adult. Your mentor chooses one of two ways. Each counts.'),
        radios('Which payment did you follow?', 'qr.how', HOW),
        p(`The made-up payment: a buyer pays ${money(PAPER[2])} for a ${PAPER[0].toLowerCase()} by PayNow. The adult’s bank app shows it.`),
        p('With a real payment, the adult tells you what their app shows. Nobody has to show a phone or an account.'),
        h('p', {}, 'The QR code tells the payer’s bank app who to pay. PayNow links a mobile number, an NRIC or FIN, or a business’s number (its UEN) to a bank account, and the money moves between banks through a system called FAST (', out(ABS, 'Association of Banks in Singapore'), ', ', out(MAS, 'Monetary Authority of Singapore'), '). Each bank keeps its own record of its customers’ accounts.'),
        field('What changed for the payer?', 'qr.payer', { area: true, rows: 2 }),
        field('What changed for the receiver?', 'qr.receiver', { area: true, rows: 2 }),
        field('Which records changed, and who keeps each one?', 'qr.keeps', { area: true, rows: 3, hint: 'Count the sale record too.' }),
        field('Who has to be trusted for this payment to work? Who can check?', 'qr.trust', { area: true, rows: 2 })),
    ];
  };

  const PARTS = [['prices', 'Prices'], ['record', 'Record'], ['cheat', 'Cheat'], ['day', 'Sale day']];
  const PART = { prices, record: practise, cheat, day };
  V['build-and-break'] = () => [
    ...stepHead('build-and-break'),
    p('This step has four parts. The first three come before the sale.'),
    ...K.parts('build-and-break', 'part', PARTS, PART),
  ];

  V.twist = K.twistView({ keep: 'What we will keep', change: 'What we will change' });

  V.explain = () => {
    const said = p('', 'out');
    const draw = () => {
      const b = buyers(), sold = Sale.kept(S.sale).map((x) => x.cents), bits = [];
      if (b.asked) bits.push(`Before the sale, ${b.yes} of ${b.asked} buyers said they would buy something.` + (b.mid !== null ? ` They each named the most they would pay, and the middle of those prices was ${money(b.mid)}.` : ''));
      if (text(S.first.guess) !== '') bits.push(`In Step 2 you predicted that ${S.first.guess} of them would really buy.`);
      if (sold.length) bits.push(`On the day, ${things(sold.length)} ${sold.length === 1 ? 'was' : 'were'} sold and kept, and the middle of their prices was ${money(Sale.median(sold))}.`);
      if (b.mid !== null && sold.length) bits.push('The first price is about the people who answered. The second is about the things that were sold. These are different groups, so the two prices cannot show whether anyone paid less than they said.');
      said.textContent = bits.join(' ') || 'Nothing to compare yet.';
    };
    K.live((path) => { if (path.startsWith('after.')) draw(); });
    draw();
    return [
      ...stepHead('explain'),
      h('section', { class: 'card do' },
        h('h3', {}, 'What buyers said, and what they did'),
        said,
        field('Of the ten buyers you asked, how many came?', 'after.came', { type: 'number', inputmode: 'numeric', min: 0, max: 10, hint: 'Count the cards that were shown, and anyone else you are sure about.' }),
        field('How many of the ten bought something?', 'after.bought', { type: 'number', inputmode: 'numeric', min: 0, max: 10 }),
        field('For how many of the ten do you not know?', 'after.unsure', { type: 'number', inputmode: 'numeric', min: 0, max: 10, hint: 'A card that was not shown does not tell you that the person stayed away.' }),
        field('Where did buyers do something different from what they said? Why, do you think?', 'after.why', { area: true })),
      h('section', { class: 'card do' },
        h('h3', {}, 'Did it help?'),
        p('A sale is not judged by how much money it made. It is judged by whether it helped the people it was for.'),
        field('Who was helped, and how do you know?', 'after.helped', { area: true })),
      h('section', { class: 'card do' },
        h('h3', {}, 'Report to every seller'),
        tick('Every seller checked every receipt, seller, price and code against their own paper, and then their own total.', 'after.s1'),
        tick('Things that did not sell went back to their sellers, or where we agreed.', 'after.s2'),
        tick('The money went where we agreed, and the adult who held it signed for it.', 'after.s3'),
        field('We explained to another group how anyone can check our record. The group was', 'say.to')),
      h('section', { class: 'card do' },
        h('h3', {}, 'Pass it on'),
        field('For the next team that runs a sale: one thing to keep', 'say.keep', { area: true, rows: 2 }),
        field('And one thing to change', 'say.change', { area: true, rows: 2 })),
      K.aimCard({ label: 'What we want to make better next, and for whom' }),
      nextRow('explain'),
    ];
  };

  // ---------- evidence ----------
  const name = (list, v) => (list.find((x) => x[0] === v && v) || ['', '(not chosen)'])[1];
  const recordLines = (add, title, L) => {
    const t = Sale.totals(L), ok = Sale.check(L);
    add(`${title}: ${lines(L.length)}.` + (L.length ? ` ${ok.ok ? 'Every line matches its code.' : `Line ${ok.bad} does not match its code.`} Cash ${money(t.cash)}, PayNow ${money(t.paynow)}, total ${money(t.all)}. ${things(t.sold)} sold.` : ''));
    L.forEach((x) => add(`  ${x.n}. ${x.of ? `Came back: ${x.item} (line ${x.of})` : x.item} | ${x.seller} | ${money(x.cents)} | ${x.pay === 'paynow' ? 'PayNow' : 'cash'} | ${x.code}`));
  };
  const evidence = () => {
    const out2 = [];
    const add = (...xs) => out2.push(...xs);
    const kv = (k, v) => add(`${k}: ${text(v) || '(nothing yet)'}`);
    const b = buyers();
    add('THE SECOND-HAND SALE. OUR EVIDENCE', `Copied on ${when(Date.now())}`, '');
    add('1 MEET', `Buyers asked: ${b.asked} of 10. Would buy something: ${b.yes}. A book ${b.book}, a toy or a game ${b.toy}, a uniform ${b.uniform}. Middle price named: ${b.mid === null ? '(none)' : money(b.mid)}.`);
    S.meet.buyers.forEach((x, i) => { if (x.what) add(`  ${i + 1}. ${name(WHO, x.who)} | ${name(WHAT, x.what)} | ${text(x.pay) || '(no price)'}`); });
    add(`Ask first: ${[S.meet.ok1, S.meet.ok2, S.meet.ok3].filter(Boolean).length} of 3 checks ticked`, '');
    add('2 THINK FIRST', S.first.t0 ? `First written on ${when(S.first.t0)}. Last changed on ${when(S.first.t1)}.` : 'Not written yet.');
    kv('My price for the storybook', S.first.price); kv('How I chose it', S.first.how); kv('My prediction: buyers who will really buy', S.first.guess); kv('How a seller could be sure', S.first.idea); add('');
    add('3 THREE WAYS'); kv('One book, one keeper could go wrong', S.ways.a); kv('Every seller keeps a list could go wrong', S.ways.b); kv('One record that checks itself could go wrong', S.ways.c);
    kv('We chose', KEEP[S.ways.pick]); kv('Why', S.ways.why); kv('Where the money goes', MONEY[S.ways.money]); kv('The details, and who agreed', S.ways.agreed); add('');
    add('4 BUILD AND BREAK');
    const it = priced();
    add(`Things for sale with a price: ${it.length}.`);
    it.forEach((x) => add(`  ${x.what} | ${x.seller || '(no seller number)'} | ${money(x.cents)}`));
    kv('How we made our prices fair', S.price.fair); kv('Our poster or message', S.price.poster);
    K.logLines(add);
    recordLines(add, 'Practice record', S.practice);
    add(`Tried to cheat: one changed price ${S.cheat.one ? 'yes' : 'not yet'}, two changes that cancel ${S.cheat.two ? 'yes' : 'not yet'}.`);
    kv('What else we count or check', S.cheat.limit); kv('What another team tried, and what caught it', S.cheat.got); kv('What we told them', S.cheat.gave);
    recordLines(add, 'The sale record', S.sale);
    const c = counted();
    add(`Counted: cash in the box ${text(S.day.cash) || '?'}, change at the start ${text(S.day.start) || 'none written'}` + (text(S.day.added) || text(S.day.out) ? `, put in ${text(S.day.added) || '0'}, taken out ${text(S.day.out) || '0'}` : '') + (c ? `, so cash from sales ${money(c.cash)}` : '') + `. PayNow ${text(S.day.paynow) || '?'}, things left ${text(S.day.left) || '?'}.`); kv('What did not match, and what we did', S.day.did);
    kv('The QR payment we followed', Object.fromEntries(HOW)[S.qr.how]); kv('What changed for the payer', S.qr.payer); kv('What changed for the receiver', S.qr.receiver); kv('Which records changed, and who keeps them', S.qr.keeps); kv('Who has to be trusted, and who can check', S.qr.trust); add('');
    add('5 THE TWIST'); kv('What changed', S.twist.what); kv('Keep', S.twist.keep); kv('Change', S.twist.change); kv('Why', S.twist.why); add('');
    add('6 EXPLAIN AND PASS ON'); kv('Of the ten buyers, came', S.after.came); kv('Bought', S.after.bought); kv('Do not know about', S.after.unsure); kv('Where they did something different, and why', S.after.why); kv('Who was helped, and how we know', S.after.helped);
    add(`Report to sellers: ${[S.after.s1, S.after.s2, S.after.s3].filter(Boolean).length} of 3 checks ticked.`); kv('Explained to', S.say.to); kv('Keep', S.say.keep); kv('Change', S.say.change); kv('What we want to make better next', S.say.next); add('');
    add('MENTOR'); kv('Level for running a small sale honestly, with fair prices and a record that anyone can check', K.levelName()); kv('Our mentor’s sentence', S.mentor.says); kv('Our sentence back', S.mentor.back);
    return out2.join('\n');
  };

  V.evidence = K.evidenceView({
    record: evidence,
    title: 'Our evidence',
    intro: 'This is your team’s record of the mission. Copy it or save it, and keep it somewhere safe. If this browser loses it, nobody can get it back for you.',
    backLabel: 'Our sentence back to our mentor',
    copy: 'Copy our evidence', save: 'Save our evidence as a file', clear: 'Clear our work from this browser',
    has: () => [
      ['Ten buyers’ answers, asked first', buyers().asked >= 10, `${buyers().asked} of 10`],
      ['A price and a prediction, made before the team talked', !!S.first.t0, ''],
      ['Where the money goes, agreed before the sale', !!S.ways.money && !!text(S.ways.agreed), ''],
      ['Prices on our things, and how we made them fair', priced().length > 0 && !!text(S.price.fair), ''],
      ['The practice record, and two ways to cheat it', S.practice.length >= 4 && S.cheat.one && S.cheat.two, ''],
      ['The sale record, with every line matching its code', S.sale.length > 0 && Sale.check(S.sale).ok, ''],
      ['The count after the sale', text(S.day.cash) !== '' && text(S.day.left) !== '', ''],
      ['The answer about one QR payment', !!text(S.qr.keeps), ''],
      ['What buyers said, and what they did', text(S.after.bought) !== '' && !!text(S.after.why), ''],
      ['The report to every seller', S.after.s1 && S.after.s2 && S.after.s3, ''],
      ['The spoken explanation', !!text(S.say.to), ''],
    ],
  });

  // ---------- mentor notes ----------
  V.mentor = () => [
    ...K.mentorHead(),
    h('section', { class: 'card' },
      h('h3', {}, 'What this mission is for'),
      K.kv([
        ['Learners', 'Stage 5, usually at about age 11, in teams of three to five. Age is a guide: a learner starts at the stage that fits what they can already do. The circle is my school, and its question is: does it work for someone else?'],
        ['Time', 'About 10 hours: 8 planned, and 2 left open for something that happened this term. The hours are a guide. Fit them to your learners and your timetable.'],
        ['Where', 'A class, a community group or a few families can run it. A classroom, a void deck or a living room will do.'],
        ['Financial literacy', 'Can I trust a promise about the future? A price, a receipt and an agreement about the money are all promises.'],
        ['Web3', 'Can I trust a stranger with no middleman? Sellers check the record themselves, and do not have to trust the keeper.'],
        ['Informatics', 'Can I trust my own reasoning, written as steps? Every line of the record is data with a rule that checks it.'],
        ['Ideas', 'Value, agreement, proof and evidence.'],
        ['Habit', 'Own it, which is responsibility in practice.'],
        ['Aim', 'What good will I do with it? In Step 6 the team names what it wants to make better next, and for whom.'],
        ['Venture', 'This is a venture: the team spots a need, tests it with buyers, and delivers. It is judged by whether it helped, and there is no contest for the most money.'],
        ['Returning case', 'The second-hand sale. It follows The class market in Stage 3, and returns as The listing detective in Stage 7 and Escrow in Stage 10.'],
      ])),
    h('section', { class: 'card' },
      h('h3', {}, 'A plan for the hours'),
      K.table(['Session', 'Steps', 'Hours', 'What happens'], [
        ['1', 'Meet', '1', 'Who to ask and how. Teams ask their ten buyers before the next session.'],
        ['2', 'Think first, Three ways', '1', 'One price and one prediction, alone. Three ways to keep the record. Where the money goes.'],
        ['3', 'Prices', '1', 'Collect and list the things. Set prices. Write the poster.'],
        ['4', 'Record', '1', 'Rehearse with made-up sales. Sellers write the codes on paper.'],
        ['5', 'Cheat', '1', 'Change a price. Make two changes that cancel. Swap with another team.'],
        ['6', 'Sale day', '1.5', 'The sale, the count and one QR payment.'],
        ['7', 'The twist', '0.5', 'Give the twist. It can come during the sale.'],
        ['8', 'Explain and pass on', '1', 'Said and did. The report to sellers. The note for the next team.'],
        ['Any', 'Open', '2', 'Something from this term, such as a news story about a scam on a second-hand listing.'],
      ], [0, 2]),
      p('With about 5 hours, keep the ten buyers, the practice record with one cheat, the sale and the count. Leave the QR payment and the swap for another term.')),
    h('section', { class: 'card' },
      h('h3', {}, 'The twist'),
      p('Choose one. Do not announce it earlier.'),
      h('ul', { class: 'plain' },
        h('li', {}, h('b', {}, 'It comes back. '), 'A buyer returns a toy that does not work. Look for a new line in the record and the money returned, and for a fair answer to who bears the loss.'),
        h('li', {}, h('b', {}, 'The last half hour. '), 'Half the things are unsold, and a seller wants to cut prices. Look for a rule that is fair to those who paid the full price earlier, and that is written down before it is used.'),
        h('li', {}, h('b', {}, 'Two dollars short. '), 'Rehearse it before the day: suppose the cash count is $2.00 below the record. Look for a team that says so at once, and tells the adult who holds the money.')),
      p('What to keep: the plan before, the plan after, and the reasons.')),
    h('section', { class: 'card' },
      h('h3', {}, 'The moment that tests the habit'),
      p('A habit is real only when it costs something. Here it costs comfort. At some point a number will not match, or a line will be wrong. The team can say so and add a new line, or it can make the numbers match.'),
      p('A team that says so has kept the habit, even if the mistake was its own. Habits are never scored. Write one sentence about what you saw, and the team writes one sentence back.'),
      field('My one sentence', 'mentor.says', { area: true, rows: 2 })),
    h('section', { class: 'card' },
      h('h3', {}, 'What to look for'),
      h('ol', { class: 'plain' }, h('li', {}, 'Did the learners do the thinking? The price and the prediction from Step 2 show it.'), h('li', {}, 'Can they explain it and change it? Ask a seller, not the keeper, to show you how to check a line.'), h('li', {}, 'Did they keep the habit when it cost something?')),
      p('This mission gives evidence for one thing a learner can be trusted to do by the end of Stage 6: run a small sale honestly, with fair prices and a record that anyone can check. A level is a permission. You grant it on the evidence, and you can take it back.'),
      K.levelPick('Level for running a small sale honestly, with fair prices and a record that anyone can check')),
    h('section', { class: 'card' },
      h('h3', {}, 'With no devices'),
      p('Keep the record in a book, with a code that learners work out by hand. Start with the code 1. For each sale, multiply the code before by 3, add the price in cents, and keep the last three digits. Sales of $2.00, $4.00 and $3.00 give the codes 203, 9 and 327. A changed price changes every code after it, so the sellers’ paper still catches it. The QR payment can be followed on paper, with the made-up payment.')),
    h('section', { class: 'card' },
      h('h3', {}, 'Safety and permission'),
      h('ul', { class: 'plain' },
        h('li', {}, 'An adult holds the money, and two people count it. PayNow payments go to that adult, and learners do not handle anyone’s bank details.'),
        h('li', {}, 'Change that an adult lends for the box is counted with them before the first sale, and goes back to them at the end. It is never shared out as money from the sale.'),
        h('li', {}, 'For a PayNow payment, the adult checks their own bank app. A picture of a payment on the buyer’s phone is not proof.'),
        h('li', {}, 'No real payment is needed to finish. The QR payment can be followed on paper. With a real one, the adult says what their own app shows, and no learner has to look at a phone or an account.'),
        h('li', {}, 'The record is kept in one browser. Save the evidence as a file as soon as the sale ends, and keep the sellers’ paper.'),
        h('li', {}, 'A buyer must be free to say no. Learners do not sell to younger children, and nobody is pressed to buy.'),
        h('li', {}, 'Each seller’s family agrees to what is sold. Things are clean and safe, and faults are stated.'),
        h('li', {}, 'In a school, ask the school leaders first. Schools have their own rules on sales and on raising money.'),
        h('li', {}, 'The page uses seller numbers, and a buyer’s card carries only a row number. The page keeps no names, phone numbers or bank details.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Lessons to draw on'),
      h('ul', { class: 'plain' },
        h('li', {}, out(CT + 'codes-3', 'Spot the flip'), ' (SG Computing Thinkers, Primary 5 to 6): check cards show which card was flipped. A check code on a line does the same job.'),
        h('li', {}, out(CYBER, 'Cyber news pathway'), ': the Grade 6 outcome “Follow a plan for a suspected scam: stop, secure the account, save evidence, report”. Use it if a payment or a message about the sale looks wrong.'))),
    h('section', { class: 'card' },
      h('h3', {}, 'Why it is built this way'),
      h('ul', { class: 'plain' },
        h('li', {}, 'A short venture at this age can build skills. A trial in the Netherlands tested a five-day entrepreneurship programme with 2,751 pupils aged 11 to 12. Skills such as persistence, creativity and pro-activity improved. Their knowledge of business did not change, and their wish to become entrepreneurs did not rise (', out('https://docs.iza.org/dp6512.pdf', 'Huber, Sloof and Van Praag, 2014'), ').'),
        h('li', {}, 'PayNow started in July 2017. It links a mobile number, an NRIC or FIN, or a UEN to a bank account, and transfers go through FAST (', out(ABS, 'Association of Banks in Singapore'), ', ', out(MAS, 'Monetary Authority of Singapore'), ').'),
        h('li', {}, 'The check codes here are short, so that they can be read aloud and written by hand. A real system keeps the whole fingerprint, which learners meet in Stage 9.')),
      p('Facts and links were checked on 29 December 2026. Check them again by 30 June 2027.', 'hint')),
    h('p', {}, h('a', { href: '#start' }, 'Back to the mission')),
  ];

  K.start(V);
})();
