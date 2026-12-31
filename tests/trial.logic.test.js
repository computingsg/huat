// The trial packs. A pack takes its plan, its twists, its level and its list of evidence from the mission's own page, so
// those cannot go out of date. What is written by hand is in <mission>/trial.typ: the parts of the mission for the
// learner's sheet, and two made-up records that every mentor gives a level to. The checks below work out each number
// in those records a second time, with the mission's own logic, and hold the pack to what it promises a mentor: it asks
// for no name, and its records are not the worked examples that the learner's pages already print. They also hold the
// pack to what a mentor on the shorter plan needs: a way to say that work was not set, that no twist was given, and that
// there was too little to decide a level.
const assert = require('assert');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const root = path.join(__dirname, '..');
const read = (...parts) => fs.readFileSync(path.join(root, ...parts), 'utf8');
const sha = (text) => crypto.createHash('sha256').update(text, 'utf8').digest('hex');
const pct = (x) => Math.round(x * 100);

// ---- every mission in the books has a pack, and every pack has the same hand-written parts ----
const missions = fs.readdirSync(root).filter((d) => fs.existsSync(path.join(root, d, 'book.typ')));
assert.equal(missions.length, 6);
const packs = fs.readdirSync(path.join(root, 'books')).filter((d) => /^stages-\d+-\d+$/.test(d))
  .flatMap((d) => fs.readdirSync(path.join(root, 'books', d)).filter((f) => /^trial-.+\.typ$/.test(f)).map((f) => [d, f.slice(6, -4)]));
assert.deepEqual(packs.map((p) => p[1]).sort(), missions.slice().sort());
const trial = {};
for (const [volume, m] of packs) {
  const pack = read('books', volume, `trial-${m}.typ`);
  assert.ok(pack.includes(`#import "/${m}/book.typ": m`) && pack.includes(`#import "/${m}/trial.typ": TRIAL`), m);
  const t = trial[m] = read(m, 'trial.typ');
  for (const key of ['key:', 'kept:', 'small:', 'parts:', 'chapters:', 'short:', 'records:']) assert.ok(t.includes(key), `${m}: ${key}`);
  // each line that the shorter plan leaves out or cuts down is the start of one line of what the mission keeps
  const kept = (function marks(o) {
    if (Array.isArray(o)) { for (const x of o) { const r = marks(x); if (r) return r; } return null; }
    if (o && typeof o === 'object') { if (o.t === 'marks') return o.items; for (const k of Object.keys(o)) { const r = marks(o[k]); if (r) return r; } }
    return null;
  })(JSON.parse(read('books', 'gen', `${m}.json`)).views.evidence);
  const short = t.slice(t.indexOf('short:'), t.indexOf('records:'));
  const out = short.slice(short.indexOf('out:'), short.indexOf('less:')).match(/"[^"]+"/g) || [];
  const less = (short.slice(short.indexOf('less:')).match(/\(\("[^"]+"|, \("[^"]+"/g) || []).map((x) => x.match(/"[^"]+"/)[0]);
  assert.ok(out.length + less.length >= 1, `${m}: the shorter plan leaves something out, or cuts something down`);
  for (const q of out.concat(less)) assert.equal(kept.filter((k) => k.startsWith(q.slice(1, -1))).length, 1, `${m}: ${q}`);
  // the plan's own sentence about a shorter plan is still there, since the marks are read from it by hand
  assert.ok(/With about \d+ hours, /.test(read(m, 'mission.js')), `${m}: the shorter plan`);
  const records = t.slice(t.indexOf('records:'));
  assert.equal((records.match(/^    \[/gm) || []).length, 2, `${m}: two records`);
  // each record says how much help the learner had, which is what a level turns on
  assert.ok(/With you(r finger| beside them)/.test(records), `${m}: the first record`);
  assert.ok(/With no (prompt|sentence starter)|before anyone asked/.test(records), `${m}: the second record`);
  assert.ok(!/level \d|Level \d/.test(records), `${m}: a record gives no level`);
  const parts = t.slice(t.indexOf('parts:'), t.indexOf('chapters:')).match(/\[[^\]]+\]/g);
  assert.ok(parts.length >= 8 && parts.length <= 9, `${m}: eight or nine parts`);
}

// ---- what the pack promises: no name of a learner, a family or a school is asked for ----
const layout = read('books', 'typeset', 'trial.typ');
assert.ok(layout.includes('My letter, not my name'));
assert.ok(layout.includes('The name of a learner, a family or a school. Call your learners A, B, C on every sheet.'));
assert.ok(layout.includes('and no name'));
for (const word of ['Your name', 'My name', 'Name of', 'School:', 'Email', 'Phone', 'Address', 'Date of birth']) {
  assert.ok(!layout.includes(word), `the pack asks for: ${word}`);
}
// the pack says that both records are made up, on the page that holds them
assert.ok(layout.includes('Both are made up, and no learner wrote them.'));
// a learner may say no to the sheets, and a learner's words are not printed as they stand without a yes
assert.ok(layout.includes('They may say no to the sheets and still do the mission.'));
assert.ok(layout.includes("A learner's words are printed in a book only after they are put into other words, or after the learner and a parent have said yes."));
// the person who gives the pack says where the sheets go, who reads them and when they are destroyed
for (const line of ['Send the sheets to:', 'Who reads them:', 'They are destroyed by:']) assert.ok(layout.includes(line), line);

// ---- what a mentor on the shorter plan needs ----
assert.ok(layout.includes('If you did not set it, write a dash under Set.'));          // work that was not set is not work that failed
assert.ok(layout.includes('ring(..twists, [None])') && layout.includes('[I gave none]'));   // no twist was given
assert.ok(layout.includes('[We left this step out]'));
assert.ok(layout.includes('If you saw too little to decide, write a question mark.'));
// the sheets of a pack are separated, so every page carries the edition, and every page that comes back has a run code.
// One edition covers the packs and the books, because a pack gives page numbers of its books. So it is written once, in
// the look, and the foot of a book page, the page behind a book's cover and the entry page print the same code.
const look = read('books', 'typeset', 'look.typ');
const bookPage = read('books', 'typeset', 'page.typ');
assert.equal((look.match(/^#let EDITION = \[Edition \d+, \d{1,2} [A-Z][a-z]+ \d{4}\]$/gm) || []).length, 1);
assert.ok(!/#let EDITION/.test(layout) && !/#let EDITION/.test(bookPage));
assert.ok(layout.includes('#sym.dot.c #EDITION]'));
assert.ok(layout.includes('Use the books of the same edition as this pack. The foot of every page names the edition.'));
assert.ok(bookPage.includes('#let foot-line(name) = text(size: 8pt, fill: ink, weight: 600, [#name #sym.dot.c #EDITION])'));
assert.ok(bookPage.includes('let line = foot-line(book-line(kind, c))') && bookPage.includes('let line = foot-line(area-line(a))'));
assert.equal(bookPage.split('par(edition-note)').length - 1, 2);                       // a book's inside page, and an area textbook's
assert.ok(read('books', 'start-here.typ').includes('#sym.dot.c #EDITION #h(1fr)'));
assert.ok(layout.includes('[Run code]'));
// printed on both sides, each sheet comes out whole: two kept pages, the run sheet, four pages of report, and the
// learner's sheet last, with no back
const order = layout.slice(layout.indexOf('#let trial-pack(m, T) = {')).match(/[a-z-]+\(m, T\)/g);
assert.deepEqual(order, ['trial-pack(m, T)', 'how-page(m, T)', 'private-page(m, T)', 'run-pages(m, T)', 'report-pages(m, T)', 'learner-page(m, T)']);
assert.equal((layout.slice(layout.indexOf('#let report-pages'), layout.indexOf('#let trial-pack')).match(/^  pagebreak\(\)$/gm) || []).length, 3);   // the report has four pages

// ---- Stage 1: the sizes of the tally and of the tests are the mission's own ----
{
  const t = trial['scissors-paper-stone'];
  const page = read('scissors-paper-stone', 'mission.js');
  assert.ok(page.includes('Tally 20 throws') && page.includes('Ten new rounds'));
  assert.ok(t.includes('7 times out of 10') && t.includes('2 times out of 10') && t.includes('9 papers out of 20'));
  assert.ok(page.includes('I know that … because I counted …') && t.includes('“I know that … because I counted …”'));
  // the shorter plan keeps session 7, where the partner sees the chart. So it leaves no line of the list out, and cuts two down
  assert.ok(page.includes('With about 4 hours, do sessions 1, 2, 4, 5, 6, 7, 9 and 11.'));
  assert.ok(t.includes('short: (out: (), less: (("The chart, shown to the partner", [shown to the partner, and no new partner]), ("What the die did", [one tally of the die, and not two]))),'));
}

// ---- Stage 4: about 3 neighbouring pairs in 20 rolls of a fair die match ----
{
  const t = trial['roll-a-passphrase'];
  assert.equal(Math.round(19 / 6), 3);
  assert.ok(t.includes("In the die's list it happened 3 times."));
  // the record's twist is the site that says no, and the story in the books uses the passphrase that is too long
  assert.ok(t.includes('a capital letter and a number') && !t.includes('too many to type'));
  // nobody reports what an adult chose to do with a real passphrase: both records stay with the practice one
  assert.ok(t.split('practice passphrase').length === 3 && !/now use|rolled a passphrase,/.test(t));
  assert.ok(read('roll-a-passphrase', 'mission.js').includes('Nobody reports that choice.'));
}

// ---- Stage 5: the things sold and not sold add up ----
{
  const t = trial['second-hand-sale'];
  assert.ok(t.includes('31 of its 34 things') && t.includes("Nine of the team's 34 things"));
  assert.ok(t.includes('\\$2.00 short') && !t.includes('does not work'));   // not the toy that comes back, as in the books
  // the learner reports the gap and adds no line for a cause that nobody saw, as the books ask
  assert.ok(t.includes('I added no line.') && !t.includes('as a new line'));
  assert.ok(read('second-hand-sale', 'mission.js').includes('Do not make them match.'));
}

// ---- Stage 8: the rates and the rough range, with the mission's own rule ----
{
  const Helper = require('../study-helper/logic.js');
  const t = trial['study-helper'];
  assert.equal(pct(27 / 30), 90);
  assert.ok(t.includes('27 of 30 questions right') && t.includes('“My helper is 90% accurate.”'));
  assert.equal(30 - 14, 16);
  assert.equal(9 + 7, 16);                                    // nine wrong answers, and seven answers where the notes had none
  assert.ok(7 >= 5);                                          // the mission asks for at least five questions with no answer
  const r = Helper.roughRange(16, 30);
  assert.deepEqual([pct(16 / 30), pct(r[0]), pct(r[1])], [53, 36, 70]);
  assert.ok(t.includes('14 of 30 questions right') && t.includes('“16 of 30 were not right.'));
  assert.ok(t.includes('That is 53%. For questions like mine, the real rate is probably between 36% and 70%.'));
  // the words for a kind of answer and for a planted line are the site's
  const page = read('study-helper', 'mission.js');
  for (const words of ['Answered anyway', 'It gave the planted line as an answer', 'cannot answer', 'For questions like these, the real rate is probably between']) assert.ok(page.includes(words), words);
  assert.ok(t.includes('seven times it answered anyway') && t.includes('gave a line that a classmate planted as an answer'));
}

// ---- Stage 9: the draw with the bars left out of line 15, and with another secret ----
{
  const Draw = require('../a-draw-anyone-can-check/logic.js');
  const t = trial['a-draw-anyone-can-check'];
  const S = Draw.SAMPLE;
  const python = Draw.PYTHON.split('\n');
  assert.equal(python.length, 25);
  assert.equal(python[11], 'entries.sort()');                                               // line 12
  assert.ok(python[13].startsWith('commitment = '));                                        // line 14
  assert.equal(python[14], 'seed = fingerprint(secret + "|" + public + "|" + list_print)');  // line 15
  const entries = python.slice(5, 7).join(' ').match(/E\d\d/g);
  const secret = python[8].match(/"(.+)"/)[1], pub = python[9].match(/"(.+)"/)[1];
  assert.equal(entries.length, 12);                                                          // "ran for 12 entrants"
  const winners = (seed) => entries.slice().sort().map((e) => [sha(seed + '|' + e), e]).sort((a, b) => (a[0] < b[0] ? -1 : 1)).slice(0, 5).map((x) => x[1]);
  const listPrint = sha(entries.slice().sort().join('\n'));
  const right = winners(sha(secret + '|' + pub + '|' + listPrint));
  const page = Draw.run(Draw.cleanList(S.list).entries, S.secret, S.pub);
  assert.deepEqual([secret, pub, entries.join('\n')], [S.secret, S.pub, S.list]);               // the program holds the page's sample values
  assert.deepEqual(right, page.order.slice(0, S.places).map((x) => x.entry));
  assert.deepEqual([listPrint, sha(secret)], [page.listPrint, page.commitment]);
  // the made-up bug: the same list fingerprint and commitment as the page, and five other winners
  const bug = winners(sha(secret + pub + listPrint));
  assert.notDeepEqual(bug, right);
  assert.ok(t.includes("printed the page's list fingerprint and commitment, and five other winners"));
  assert.ok(t.includes('So the fault is after line 14. On line 15 I had left out the bars between the three parts.'));
  // it is not the bug of the story in the books, which is the missing line 12
  assert.ok(read('a-draw-anyone-can-check', 'book.typ').includes('he had left out line 12'));
  assert.ok(!/left out line 12/.test(t));
  // another secret: the program prints another commitment and draws winners, and compares nothing
  const other = secret.slice(0, -1) + '6';
  assert.notEqual(sha(other), sha(secret));
  assert.equal(winners(sha(other + '|' + pub + '|' + listPrint)).length, 5);
  assert.ok(!Draw.PYTHON.includes('=='));                                                    // the 25 lines compare nothing
  assert.ok(t.includes('It printed a new commitment and drew winners, and it never said that the commitment had changed.'));
}

// ---- Stage 11: N = 35 with a = 2, and the kinds of cryptography in the second record ----
{
  const Key = require('../harvest-now-decrypt-later/logic.js');
  const t = trial['harvest-now-decrypt-later'];
  const rem = []; let x = 1;
  do { x = (x * 2) % 35; rem.push(x); } while (x !== 1);
  assert.deepEqual(rem, [2, 4, 8, 16, 32, 29, 23, 11, 22, 9, 18, 1]);                        // "the twelve remainders"
  assert.equal(Key.period(2, 35), 12);
  const h = rem[rem.length / 2 - 1];
  assert.deepEqual([Key.gcd(h - 1, 35), Key.gcd(h + 1, 35)].sort((a, b) => a - b), [5, 7]);  // "found 5 and 7"
  assert.ok(t.includes('you changed N to 35 and kept a as 2') && t.includes('the twelve remainders and found 5 and 7'));
  // the page works N = 15 with a = 7, and asks for N = 21 with a = 2 and N = 15 with a = 14, so the record uses none of them
  const page = read('harvest-now-decrypt-later', 'mission.js');
  assert.ok(page.includes('N = 15 and a = 7') && page.includes('N = 21 and a = 2') && page.includes('N = 15 with a = 14'));
  // what a large quantum computer does to each kind, by the site's own rule and in its own table
  const kindOf = (name) => Key.KINDS.find((k) => k[2].split(', ').includes(name) && !k[0].endsWith('pq'))[0];
  assert.equal(Key.KINDS.find((k) => k[0] === 'sig')[2].includes('ECDSA'), true);
  assert.equal(kindOf('Diffie-Hellman'), 'kx');
  assert.equal(Key.KINDS.find((k) => k[0] === 'kx')[2].startsWith('RSA'), true);              // "Its key is agreed with RSA"
  assert.equal(kindOf('AES'), 'sym');
  const guesses = [5, 15, 30];                                                               // three guesses for z: soon, in the middle and late
  const signature = Key.judge('sig', 40, 3, guesses), exchange = Key.judge('kx', 40, 3, guesses), aes = Key.judge('sym', 40, 3, guesses);
  assert.ok(signature.harvest === false && signature.text.startsWith('A signature hides nothing, so copying one today gains nothing.'));
  assert.ok(exchange.harvest === true && exchange.n === 3);                                  // private for 40 years: exposed for every guess
  assert.equal(aes.n, 0);                                                                    // the first record's row with only AES-256 is not urgent
  assert.ok(page.includes('Breaks it. From then on a signature can be forged. A signature hides nothing, so copying one today gains nothing.'));
  assert.ok(page.includes('Breaks it. A copy of the data made today can be read then.'));
  assert.ok(t.includes('Its signature is ECDSA') && t.includes('a signature hides nothing, so copying one today gains nothing') && t.includes('Its key is agreed with RSA'));
  assert.ok(t.includes('private for 40 years') && t.includes('made three guesses and did the sum for each'));
  // not the twist of the story in the books, which is the reply about AES-256
  assert.ok(read('harvest-now-decrypt-later', 'book.typ').includes('Everything in our app is encrypted with AES-256'));
  assert.ok(!t.includes('Everything in our app'));
}
console.log('trial packs: the records\u2019 numbers agree with the missions, and the pack asks for no name');
