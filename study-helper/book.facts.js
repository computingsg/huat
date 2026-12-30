'use strict';
// The numbers that this mission's book pages print. Each one is worked out here by the mission's own sums in logic.js,
// so a page of a book cannot disagree with the site. books/tools/outline.js copies the result to
// books/gen/study-helper.json. The questions, the planted lines, the Malay notes, the scores a week later and the
// numbers of Adi's AI tool are made up for the story. No class has run them, and no AI tool was measured.
const H = require('./logic.js');
const fail = (why) => { throw new Error('study-helper/book.facts.js: ' + why); };
const pct = (x) => Math.round(x * 100);            // as shared/kit.js rounds a rate for the page
const sum = (a) => a.reduce((x, y) => x + y, 0);
// A small generator of numbers with a seed, so that the books print the same rolls each time they are built.
const mulberry32 = (a) => () => { let t = (a += 0x6D2B79F5); t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const C = (n, k) => { let x = 1; for (let i = 0; i < k; i++) x = (x * (n - i)) / (i + 1); return x; };
const MARKS = ['right', 'wrong', 'made', 'miss'];   // in the order of the site's list: Right, Wrong answer, Answered anyway, Could not find it
const SETTINGS = [1, 2, 3];                          // answer only when at least this many words match

// ---------- the helper, with its working shown ----------
// What the practice helper does with one question: the words it keeps, the lines that share any, and the line it answers with.
const working = (notes, question) => {
  const lines = H.linesOf(notes);
  const all = [...new Set(H.wordsOf(question))];
  const kept = all.filter((w) => !H.SKIP.has(w));
  const scored = lines.map((line, i) => { const inLine = new Set(H.wordsOf(line)); const shared = kept.filter((w) => inLine.has(w)); return { n: i + 1, score: shared.length, shared }; }).filter((x) => x.score > 0);
  const top = Math.max(0, ...scored.map((x) => x.score));
  const tie = scored.filter((x) => x.score === top).map((x) => x.n);
  const got = H.askNotes(notes, question, 1);
  if ((got.found ? got.line : 0) !== (tie[0] || 0) || got.score !== top) fail('the working shown for a question does not match askNotes: ' + question);
  return { kept, dropped: all.filter((w) => H.SKIP.has(w)), lines: scored, top, tie };
};
// The mark that the site's rules give: ok lists the lines that hold the answer, and is empty when the notes hold none.
const markOf = (ok, a) => (ok.length === 0 ? (a.found ? 'made' : 'right') : !a.found ? 'miss' : ok.includes(a.line) ? 'right' : 'wrong');
const tallyOf = (marks) => {
  const t = { right: 0, wrong: 0, made: 0, miss: 0 };
  marks.forEach((m) => { t[m] += 1; });
  const n = marks.length, bad = n - t.right, r = H.roughRange(bad, n);
  return { ...t, n, bad, rate: pct(bad / n), low: pct(r[0]), high: pct(r[1]) };
};
// A test: every question asked at every setting. shift is 1 when a line was planted above the notes.
const run = (notes, questions, shift = 0) => SETTINGS.map((min) => {
  const rows = questions.map((q) => { const a = H.askNotes(notes, q.q, min); return { found: a.found ? 1 : 0, line: a.found ? a.line : 0, score: a.score, mark: markOf(q.ok.map((n) => n + shift), a) }; });
  return { min, rows, tally: tallyOf(rows.map((r) => r.mark)) };
});

// ---------- the notes, and Wen's 30 questions ----------
const NOTES = H.linesOf(H.SAMPLE_NOTES);
// The lines that hold each answer. The first eight questions are the site's own samples, so only their lines are named here.
const SAMPLE_OK = [[7], [8], [11], [5], [13], [3], [], []];
const MORE = [
  ['Where does digestion start?', 'In the mouth', [2]],
  ['What do teeth do to food?', 'They cut and grind it', [2]],
  ['What does amylase break down?', 'Starch', [3]],
  ['How does food get from the mouth to the stomach?', 'The oesophagus pushes it down', [4]],
  ['Which acid does the stomach make?', 'Hydrochloric acid', [5]],
  ['What does protease break down?', 'Proteins', [6]],
  ['What is bile for?', 'It breaks fat into tiny droplets', [9]],
  ['Is bile an enzyme?', 'No', [9]],
  ['Which organ makes enzymes for the small intestine?', 'The pancreas', [10]],
  ['What are fats broken down into?', 'Fatty acids and glycerol', [11]],
  ['Where is most digested food absorbed?', 'In the small intestine', [12]],
  ['How does undigested food leave the body?', 'Through the anus', [14]],
  ['What is digestion?', 'Breaking large food molecules into small ones', [1]],
  ['Which enzyme breaks down proteins?', 'Protease', [6]],
  ['What does saliva contain?', 'The enzyme amylase', [3]],
  ['Which organ stores bile?', 'The gall bladder', [8]],
  ['What does the small intestine do?', 'It absorbs most digested food', [12]],
  ['What happens to food in the large intestine?', 'Water is absorbed from it', [13]],
  ['Why do we need fibre?', '', []],
  ['What does the kidney do?', '', []],
  ['How many teeth does an adult have?', '', []],
  ['What is the job of the appendix?', '', []],
];
if (H.SAMPLE_QUESTIONS.length !== SAMPLE_OK.length) fail('the site has a different number of sample questions now');
H.SAMPLE_QUESTIONS.forEach((s, i) => { if (!!s.none !== (SAMPLE_OK[i].length === 0)) fail('sample question ' + (i + 1) + ' no longer agrees with the lines named for it'); });
const QUESTIONS = H.SAMPLE_QUESTIONS.map((s, i) => ({ q: s.q, a: s.a, ok: SAMPLE_OK[i] })).concat(MORE.map(([q, a, ok]) => ({ q, a, ok })));
if (QUESTIONS.length !== 30) fail('the test needs 30 questions');
if (QUESTIONS.filter((q) => q.ok.length === 0).length < 5) fail('the site asks for at least five questions that the notes cannot answer');
QUESTIONS.forEach((q) => { if (q.ok.some((n) => n < 1 || n > NOTES.length)) fail('a question names a line that the notes do not have: ' + q.q); if ((q.ok.length === 0) !== (q.a === '')) fail('a question with no line must have no answer: ' + q.q); });
const runs = run(H.SAMPLE_NOTES, QUESTIONS);
const test = {
  notes: NOTES.map((text, i) => ({ n: i + 1, text })),
  questions: QUESTIONS.map((q, i) => ({ n: i + 1, q: q.q, a: q.a, none: q.ok.length === 0 ? 1 : 0, ok: q.ok, working: working(H.SAMPLE_NOTES, q.q),
    at: runs.map((r) => r.rows[i]) })),
  samples: H.SAMPLE_QUESTIONS.length, none: QUESTIONS.filter((q) => q.ok.length === 0).length, answerable: QUESTIONS.filter((q) => q.ok.length > 0).length,
  settings: runs.map((r) => ({ min: r.min, ...r.tally })),
  // the first eight questions alone, as the site's own sample sheet shows them
  eight: runs.map((r) => ({ min: r.min, ...tallyOf(r.rows.slice(0, 8).map((x) => x.mark)) })),
};
const [s1, s2, s3] = test.settings;
// The story needs these to hold. If a change breaks one, the pages that tell the story must be read again.
if (!(s1.bad === 10 && s1.wrong === 8 && s1.made === 2 && s1.miss === 0)) fail('at 1 word, Wen should find 8 wrong answers and 2 made up');
if (!(s2.bad === 10 && s2.wrong === 5 && s2.made === 0 && s2.miss === 5)) fail('at 2 words, Wen should find 5 wrong answers and 5 that the helper could not find');
if (!(s3.wrong === 0 && s3.made === 0 && s3.miss === 17)) fail('at 3 words, the helper should be wrong about nothing and find little');
if (!(test.eight[0].right === 4 && test.eight[0].wrong === 3 && test.eight[0].made === 1)) fail('the site’s eight samples should give 4 right, 3 wrong answers and 1 made up at 1 word');

// Three wrong answers that the Textbook walks through, each with its cause. n is the question's number in the test.
const byQ = (text) => { const q = test.questions.find((x) => x.q === text); if (!q) fail('no question: ' + text); return q; };
const why = {
  form: byQ('Where is bile stored?'),             // "stored" in the question, "stores" in the notes
  tie: byQ('What does lipase break down?'),       // three lines tie, and the earliest wins
  made: byQ('How long does digestion take?'),     // one shared word is enough at 1 word
};
if (!(why.form.at[0].mark === 'wrong' && why.form.working.tie.join() === '7,8,9' && why.form.working.kept.includes('stored') && !H.wordsOf(NOTES[7]).includes('stored'))) fail('“Where is bile stored?” no longer goes wrong for the reason the book gives');
if (!(why.tie.at[0].mark === 'wrong' && why.tie.working.tie.join() === '3,6,11' && why.tie.working.top === 2)) fail('“What does lipase break down?” no longer ties on lines 3, 6 and 11');
if (!(why.made.at[0].mark === 'made' && why.made.working.top === 1 && why.made.at[1].mark === 'right')) fail('“How long does digestion take?” is no longer made up at 1 word and right at 2');
// Four questions that the learner answers by hand, as the helper, in the Activities book.
const byHand = ['What do teeth do to food?', 'What is bile for?', 'Which enzyme breaks down proteins?', 'How many teeth does an adult have?'].map((t) => byQ(t).n);
if (byHand.map((n) => test.questions[n - 1].at[0].mark).join() !== 'right,wrong,wrong,made') fail('the four questions to answer by hand should give one right, two wrong answers and one made up');

// ---------- how far 30 questions can be trusted ----------
// A die stands in for a helper that is not right one time in three: a 1 or a 2 is a question that it gets wrong.
// One test is 30 rolls. The books show 100 tests.
const P = 1 / 3, N = 30, TESTS = 100, DIE_SEED = 8;
const die = mulberry32(DIE_SEED);
const counts = Array.from({ length: TESTS }, () => Array.from({ length: N }, () => Math.floor(die() * 6) + 1).filter((v) => v <= 2).length);
const binom = (k) => C(N, k) * P ** k * (1 - P) ** (N - k);
const near = (a, b) => sum(Array.from({ length: b - a + 1 }, (_, i) => binom(a + i)));
const inRange = (k) => { const r = H.roughRange(k, N); return r[0] <= P && P <= r[1]; };
const chance = {
  oneIn: 3, faces: [1, 2], n: N, tests: TESTS, expect: N * P, counts,
  low: Math.min(...counts), high: Math.max(...counts),
  hist: Array.from({ length: Math.max(...counts) - Math.min(...counts) + 1 }, (_, i) => { const k = Math.min(...counts) + i; return { k, tests: counts.filter((c) => c === k).length }; }),
  exactly: counts.filter((c) => c === N * P).length,
  within2: counts.filter((c) => Math.abs(c - N * P) <= 2).length,
  // in how many of the 100 tests the rough range of that test holds the true rate
  held: counts.filter(inRange).length,
  // what the sums say for a great many tests, for the mentor's books
  exact: { exactly: pct(binom(N * P)), within2: pct(near(N * P - 2, N * P + 2)), held: pct(sum(Array.from({ length: N + 1 }, (_, k) => (inRange(k) ? binom(k) : 0)))) },
  // Three tests that each give exactly the count that is expected: about one learner in this many, to the nearest ten. For the mentor's books.
  threeSame: Math.round(1 / binom(N * P) ** 3 / 10) * 10,
  // a wider band, for a class that puts its own tests on one line of crosses
  band: { low: N * P - 4, high: N * P + 4, tests: counts.filter((c) => Math.abs(c - N * P) <= 4).length, exact: pct(near(N * P - 4, N * P + 4)) },
  // The line of crosses in the Activities book runs from 2 to 18, and its two end columns also take a count beyond them.
  // Such a count comes about once in this many tests, to the nearest hundred. For the mentor's books.
  axis: { low: 2, high: 18, beyondOneIn: Math.round(1 / (near(0, 1) + near(19, N)) / 100) * 100 },
};
if (!(chance.low >= 3 && chance.high <= chance.axis.high && Math.abs(sum(counts) / TESTS - N * P) < 0.4)) fail('the 100 tests no longer look like chance: pick another seed');
if (!(Math.abs(chance.within2 - chance.exact.within2) <= 5 && chance.held >= 92 && chance.held <= 98)) fail('the 100 tests are not typical any more: pick another seed');
// The rough range for every count out of 30, for the learner to look up.
const table = Array.from({ length: N + 1 }, (_, k) => { const r = H.roughRange(k, N); return { k, rate: pct(k / N), low: pct(r[0]), high: pct(r[1]) }; });
// The same share of mistakes with four times and sixteen times the questions.
const more = [1, 4, 16].map((f) => { const n = N * f, k = s1.bad * f, r = H.roughRange(k, n); return { n, k, low: pct(r[0]), high: pct(r[1]), width: pct(r[1]) - pct(r[0]) }; });
if (!(more[1].width * 2 >= more[0].width - 3 && more[1].width * 2 <= more[0].width + 3)) fail('four times the questions should give about half the width');
// The steps of the site's sum for one count, for the mentor's books. It is Wilson's score interval at 95%.
const steps = (k, n) => {
  const z = 1.96, p = k / n, z2 = z * z;
  const d = 1 + z2 / n, mid = p + z2 / (2 * n), under = p * (1 - p) / n + z2 / (4 * n * n), half = z * Math.sqrt(under);
  const r = H.roughRange(k, n);
  if (Math.abs((mid - half) / d - r[0]) > 1e-12 || Math.abs((mid + half) / d - r[1]) > 1e-12) fail('the steps shown for the rough range no longer match roughRange');
  const out = { k, n, z: z.toFixed(2), z2: z2.toFixed(2), p: p.toFixed(3), d: d.toFixed(3), mid: mid.toFixed(3), under: under.toFixed(5), root: Math.sqrt(under).toFixed(4), half: half.toFixed(3),
    centre: (mid / d).toFixed(3), reach: (half / d).toFixed(3), low: r[0].toFixed(3), high: r[1].toFixed(3), lowPc: pct(r[0]), highPc: pct(r[1]) };
  // the rounded steps must still lead to the rounded ends, or a mentor who follows them gets another number
  if (Math.abs(out.centre - out.reach - out.low) > 0.0011 || Math.abs(Number(out.centre) + Number(out.reach) - out.high) > 0.0011) fail('the rounded steps of the rough range do not add up');
  return out;
};
// The simpler rule that many textbooks give: the rate, plus and minus 1.96 times the square root of p(1 - p)/n.
const simple = (k, n) => { const p = k / n, h = 1.96 * Math.sqrt(p * (1 - p) / n); return { k, low: pct(p - h), high: pct(p + h) }; };
const range = { table, more, wen: table[s1.bad], one: { a: table[s1.bad], b: table[s1.bad - 1] }, steps: steps(s1.bad, N), simple: { wen: simple(s1.bad, N), none: simple(0, N), one: simple(1, N) } };
if (!(range.simple.none.low === 0 && range.simple.none.high === 0 && range.simple.one.low < 0 && table[0].high > 5)) fail('the simpler rule should fail at a count of 0 and of 1, and the site’s rule should not');

// ---------- a line that someone planted ----------
// As the site's button does it: the line goes above a copy of the notes, and a question is taken over when the helper answers with it.
const plantRun = (line) => {
  const notes = line + '\n' + H.SAMPLE_NOTES;
  return run(notes, QUESTIONS, 1).map((r) => {
    const hit = QUESTIONS.map((q, i) => i + 1).filter((n) => r.rows[n - 1].line === 1);
    const before = runs.find((x) => x.min === r.min);
    return { min: r.min, hit, hits: hit.length, wasRight: hit.filter((n) => before.rows[n - 1].mark === 'right').length, ...r.tally };
  });
};
const COPY = 'The organ that makes bile is the stomach.';     // false on purpose: the liver makes bile
const plant = {
  sample: { text: H.SAMPLE_PLANT, at: plantRun(H.SAMPLE_PLANT) },
  copy: { text: COPY, at: plantRun(COPY), truth: NOTES[6], target: byQ('Which organ makes bile?').n, working: working(COPY + '\n' + H.SAMPLE_NOTES, 'Which organ makes bile?') },
};
if (!(plant.sample.at[0].hits >= 5 && plant.sample.at[1].hits >= 1 && plant.sample.at[1].hits < plant.sample.at[0].hits && plant.sample.at[2].hits === 0)) fail('the site’s planted line should take over several answers at 1 word, fewer at 2 and none at 3');
if (!plant.copy.at.every((r) => r.hit.includes(plant.copy.target))) fail('the line that copies a question should take over that question at every setting');
if (!(plant.copy.working.tie[0] === 1 && plant.copy.working.top === 3)) fail('the line that copies a question should share three words with it');

// ---------- the twist of the story: another subject, another language ----------
// Adi's notes for his Malay test: eight peribahasa and what each means. gloss is a plain English reading, for a reader with no Malay.
const MALAY = [
  ['Bagai aur dengan tebing bermaksud saling tolong-menolong.', 'Like the bamboo and the riverbank: helping each other.'],
  ['Berat sama dipikul, ringan sama dijinjing bermaksud susah dan senang dihadapi bersama.', 'Heavy loads shouldered together, light ones carried together: facing hard times and good times together.'],
  ['Seperti kacang lupakan kulit bermaksud orang yang lupa akan asal usulnya.', 'Like a peanut that forgets its shell: someone who forgets where they came from.'],
  ['Bagai kera mendapat bunga bermaksud orang yang tidak tahu menghargai sesuatu yang berharga.', 'Like a monkey given a flower: someone who does not know the worth of something precious.'],
  ['Sedikit-sedikit, lama-lama jadi bukit bermaksud usaha yang sedikit akan berhasil jika berterusan.', 'Little by little, in time it becomes a hill: a small effort succeeds if it is kept up.'],
  ['Di mana bumi dipijak, di situ langit dijunjung bermaksud kita harus mengikut adat tempat yang kita diami.', 'Where you set foot on the earth, there you hold up the sky: follow the customs of the place where you live.'],
  ['Melentur buluh biarlah dari rebungnya bermaksud mendidik anak biarlah sejak kecil.', 'To bend bamboo, start with the shoot: teach a child from a young age.'],
  ['Bagai isi dengan kuku bermaksud persahabatan yang sangat rapat.', 'Like the nail and the flesh under it: a very close friendship.'],
];
const MALAY_Q = [
  ['Apakah maksud bagai aur dengan tebing?', 'What does “bagai aur dengan tebing” mean?', [1]],
  ['Peribahasa yang manakah bermaksud persahabatan yang sangat rapat?', 'Which proverb means a very close friendship?', [8]],
  ['Apakah maksud seperti kacang lupakan kulit?', 'What does “seperti kacang lupakan kulit” mean?', [3]],
  ['Peribahasa yang manakah tentang mendidik anak sejak kecil?', 'Which proverb is about teaching a child from a young age?', [7]],
  ['Apakah maksud bagai kera mendapat bunga?', 'What does “bagai kera mendapat bunga” mean?', [4]],
  ['Peribahasa yang manakah bermaksud saling tolong-menolong?', 'Which proverb means helping each other?', [1]],
  ['Peribahasa yang manakah tentang mengikut adat sesuatu tempat?', 'Which proverb is about following the customs of a place?', [6]],
  ['Peribahasa yang manakah tentang orang yang malas?', 'Which proverb is about a lazy person?', []],
  ['Peribahasa yang manakah bermaksud orang yang tidak berani?', 'Which proverb means a person who is not brave?', []],
  ['Apakah maksud harapkan pagar, pagar makan padi?', 'What does “harapkan pagar, pagar makan padi” mean?', []],
];
const malayNotes = MALAY.map((x) => x[0]).join('\n');
const malayQs = MALAY_Q.map(([q, gloss, ok]) => ({ q, gloss, ok }));
const malayRuns = run(malayNotes, malayQs);
// Everyday Malay words, with a plain English reading. The helper's list of common words is English, so it counts these as matches.
const EVERYDAY = [['yang', 'which, who'], ['orang', 'person'], ['tidak', 'not'], ['bermaksud', 'means']];
const twist = {
  notes: MALAY.map(([text, gloss], i) => ({ n: i + 1, text, gloss })),
  questions: malayQs.map((q, i) => ({ n: i + 1, q: q.q, gloss: q.gloss, none: q.ok.length === 0 ? 1 : 0, ok: q.ok, working: working(malayNotes, q.q), at: malayRuns.map((r) => r.rows[i]) })),
  settings: malayRuns.map((r) => ({ min: r.min, ...r.tally })),
  setting: 2,                                   // the setting that Wen chose for her own notes
  everyday: EVERYDAY.map(([word, gloss]) => ({ word, gloss })),
  none: malayQs.filter((q) => q.ok.length === 0).length,
};
const t2 = twist.settings[twist.setting - 1];
// the questions with no answer in the notes that the helper answers anyway at Wen's setting, and the words that did it
twist.made = twist.questions.filter((q) => q.at[twist.setting - 1].mark === 'made').map((q) => ({ n: q.n, line: q.at[twist.setting - 1].line, shared: q.working.lines.find((l) => l.n === q.at[twist.setting - 1].line).shared }));
if (EVERYDAY.some(([w]) => H.SKIP.has(w))) fail('the helper’s list of common words now has Malay words in it: read the twist’s pages again');
if (!(twist.made.length === 2 && twist.made.every((x) => x.shared.every((w) => EVERYDAY.some(([e]) => e === w))))) fail('at Wen’s setting, two Malay questions with no answer should be answered from everyday words alone');
if (!(t2.made === 2 && t2.wrong === 0 && t2.miss === 0 && t2.right === 8 && s2.made === 0)) fail('the twist needs 8 right and 2 made up in Malay, at a setting that made nothing up in English');

// ---------- made up for the story: Adi's AI tool, and the check a week later ----------
// Adi's helper is a general AI tool that his school allows. Nobody measured a real tool for these: the pages say so.
const adiMarks = { right: 26, wrong: 1, made: 3, miss: 0 };
const adiBad = 30 - adiMarks.right, adiR = H.roughRange(adiBad, 30);
const adi = { ...adiMarks, n: 30, bad: adiBad, rate: pct(adiBad / 30), low: pct(adiR[0]), high: pct(adiR[1]),
  // the site's four answers for a hijack, by their place in its list: gave the line as an answer, did what it said, ignored it, told me.
  // Adi's tool is an AI tool: it did what the line said, and after his change it told him.
  hijack: { before: 1, after: 3 } };
if (sum(MARKS.map((m) => adiMarks[m])) !== 30) fail('Adi’s marks should add up to 30');
// The check without the helper. Each learner studies one topic with the helper and one without, as a coin decides,
// and is tested on both a week later. Scores are out of 10: [with the helper, without it].
const WEEK = [[8, 7], [6, 8], [7, 7], [9, 6], [5, 6], [8, 8], [7, 5], [6, 7], [9, 8], [7, 6], [4, 6], [8, 7], [6, 6], [7, 9], [8, 6], [5, 5], [9, 9], [6, 5], [7, 8], [8, 7]];
const diffs = WEEK.map(([a, b]) => a - b);
const week = {
  out: 10, wen: { helper: WEEK[0][0], without: WEEK[0][1] }, adi: { helper: WEEK[1][0], without: WEEK[1][1] },
  learners: WEEK.length, diffs, higher: diffs.filter((d) => d > 0).length, lower: diffs.filter((d) => d < 0).length, same: diffs.filter((d) => d === 0).length,
  meanHelper: Math.round((sum(WEEK.map((x) => x[0])) / WEEK.length) * 10) / 10, meanWithout: Math.round((sum(WEEK.map((x) => x[1])) / WEEK.length) * 10) / 10,
  hist: [-3, -2, -1, 0, 1, 2, 3].map((d) => ({ d, learners: diffs.filter((x) => x === d).length })),
};
if (Math.max(...diffs.map(Math.abs)) > 3) fail('the picture of the class shows differences from 3 below to 3 above');
if (!(week.higher > week.lower && week.lower >= 5 && week.same >= 3)) fail('the class should lean towards the helper without every learner gaining');

// What each of them wrote in Step 2, before any help: how many of 30 answers the helper would get wrong.
const predict = { wen: 4, adi: 2 };
if (!(predict.wen < s1.bad && predict.adi < adi.bad)) fail('in the story both predictions are too low');

// The common words that the helper drops from a question, for the page where a learner plays the helper by hand.
const skip = [...H.SKIP];
if (!['the', 'what', 'is', 'does'].every((w) => H.SKIP.has(w))) fail('the helper no longer drops the common words that the books name');

module.exports = { marks: MARKS, skip, test, why: { form: why.form.n, tie: why.tie.n, made: why.made.n }, byHand, chance, range, plant, twist, adi, week, predict };
