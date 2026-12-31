'use strict';
// The numbers that this mission's book pages print. Each one is worked out here by the mission's own sums in logic.js and
// shared/lib.js, so a page of a book cannot disagree with the site. books/tools/outline.js copies the result to
// books/gen/roll-a-passphrase.json. The lists, rolls and game scores below are made up for the story. No class has made them.
const Pass = require('./logic.js');
const Lib = require('../shared/lib.js');
const D6 = [1, 2, 3, 4, 5, 6];
const nums = (s) => s.split(' ').map(Number);
const fail = (why) => { throw new Error('roll-a-passphrase/book.facts.js: ' + why); };
// A small generator of numbers with a seed, so that the books print the same rolls each time they are built.
const mulberry32 = (a) => () => { let t = (a += 0x6D2B79F5); t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const roll = (r, n) => Array.from({ length: n }, () => Math.floor(r() * 6) + 1);
const pct = (x) => Math.round(x * 1000) / 10;
const C = (n, k) => { let x = 1; for (let i = 0; i < k; i++) x = (x * (n - i)) / (i + 1); return x; };
const tail = (n, k, p) => { let s = 0; for (let i = k; i <= n; i++) s += C(n, i) * p ** i * (1 - p) ** (n - i); return s; };
// Shares that add up to exactly 100, each as near to its true value as that allows.
const in100 = (shares) => {
  const floor = shares.map((x) => Math.floor(x * 100));
  const order = shares.map((x, i) => [x * 100 - floor[i], i]).sort((a, b) => b[0] - a[0]);
  for (let k = 0, left = 100 - floor.reduce((a, b) => a + b, 0); k < left; k++) floor[order[k][1]] += 1;
  return floor;
};

// ---------- a list of twenty numbers, with the three checks that the page runs on it ----------
const checked = (a) => {
  const s = Lib.seqStats(a, D6);
  const best = Lib.bestGuess(a, D6);
  // what each rule guesses before it sees each number after the first, and whether it was right
  const runs = {};
  for (const [id, , g] of Lib.GUESSERS) runs[id] = a.slice(1).map((x, i) => { const guess = g(a.slice(0, i + 1), D6); return { guess, right: guess === x ? 1 : 0 }; });
  const scores = Object.fromEntries(Lib.guessScores(a, D6).map((x) => [x.id, x.right]));
  for (const id of Object.keys(runs)) if (runs[id].filter((x) => x.right).length !== scores[id]) fail('a run of the guesser does not match lib.js');
  return {
    numbers: a, n: s.n, pairs: s.pairs, doubles: s.doubles, longest: s.longest, counts: s.counts,
    most: Math.max(...s.counts), fewest: Math.min(...s.counts),
    // 1 where a number is the same as the one before it
    same: a.map((x, i) => (i > 0 && a[i - 1] === x ? 1 : 0)),
    scores, best: { id: best.id, right: best.right, of: best.of }, runs,
  };
};
const FIRST = nums('3 5 1 4 6 2 5 3 1 6 4 2 6 1 3 5 2 4 1 6');     // Wen, pretending to be a die
const SECOND = nums('4 1 1 6 3 5 2 2 4 6 1 5 5 3 6 4 4 2 1 4');    // Wen's second try, made in a different way
const DIE_SEED = 23;
const lists = { first: checked(FIRST), die: checked(roll(mulberry32(DIE_SEED), 20)), second: checked(SECOND) };
// The story needs these to hold. If a change breaks one, the pages that tell the story must be read again.
if (lists.die.numbers.join(' ') !== '1 1 4 2 2 2 4 6 5 1 5 2 1 6 6 3 5 1 3 4') fail('the die’s twenty rolls have changed');
if (!(lists.first.doubles === 0 && lists.first.counts.every((c) => c === 3 || c === 4) && lists.first.best.right >= 7 && lists.first.best.id === 'least')) fail('Wen’s first list no longer gives itself away');
if (!(lists.die.doubles >= 3 && lists.die.doubles <= 5 && lists.die.longest === 3 && [4, 5].includes(lists.die.best.right))) fail('the die’s list no longer looks like a die’s');
if (!(lists.second.doubles >= 3 && lists.second.doubles <= 5 && [4, 5].includes(lists.second.best.right) && !lists.second.counts.every((c) => c === 3 || c === 4))) fail('Wen’s second list no longer passes the checks');
// The first question of check 1 counts pairs of neighbours. Four numbers are few enough to count by eye: they have three
// pairs, and in one pair the two numbers are the same. The 2 at the end is not a neighbour of the first two.
const SMALL = nums('2 2 5 2');
const smallStats = Lib.seqStats(SMALL, D6);
const small = { numbers: SMALL, n: smallStats.n, pairs: smallStats.pairs, doubles: smallStats.doubles, same: SMALL.map((x, i) => (i > 0 && SMALL[i - 1] === x ? 1 : 0)) };
if (!(small.n === 4 && small.pairs === 3 && small.doubles === 1)) fail('the four numbers of the first question should have three pairs of neighbours, and one pair that is the same');
// The first steps of the rule "least used so far" on Wen's first list, as the Textbook walks through them.
const walk = FIRST.slice(1, 8).map((x, i) => {
  const seen = FIRST.slice(0, i + 1);
  return { seen, tally: D6.map((v) => seen.filter((y) => y === v).length), guess: lists.first.runs.least[i].guess, came: x, right: lists.first.runs.least[i].right };
});

// ---------- what a fair die gives ----------
// Neighbours match one time in six, and each pair is its own roll of the dice, so the count of matches follows the binomial rule.
const doubleShares = Array.from({ length: 9 }, (_, k) => (k < 8 ? C(19, k) * (1 / 6) ** k * (5 / 6) ** (19 - k) : tail(19, 8, 1 / 6)));
// The best of the three guessers on fair rolls. A quick copy of the three rules, checked against lib.js below.
const quickBest = (a) => {
  const c = [0, 0, 0, 0, 0, 0, 0]; let least = 0, same = 0, up = 0;
  c[a[0]] += 1;
  for (let i = 1; i < a.length; i++) {
    let best = 1, n = Infinity;
    for (let v = 1; v <= 6; v++) if (c[v] < n) { n = c[v]; best = v; }
    if (best === a[i]) least += 1;
    if (a[i - 1] === a[i]) same += 1;
    if ((a[i - 1] % 6) + 1 === a[i]) up += 1;
    c[a[i]] += 1;
  }
  return Math.max(least, same, up);
};
const TRIALS = 200000;
const scoreCount = new Array(20).fill(0);
{
  const r = mulberry32(4);
  let total = 0;
  for (let t = 0; t < TRIALS; t++) {
    const a = roll(r, 20), q = quickBest(a);
    if (t < 2000 && q !== Lib.bestGuess(a, D6).right) fail('the quick guesser does not match lib.js');
    scoreCount[q] += 1; total += q;
  }
  scoreCount.mean = total / TRIALS;
}
const scoreShare = (from, to) => scoreCount.slice(from, to + 1).reduce((a, b) => a + b, 0) / TRIALS;
const groups = [[0, 3, '3 or fewer'], [4, 4, '4'], [5, 5, '5'], [6, 6, '6'], [7, 7, '7'], [8, 19, '8 or more']];
const guesserIn100 = in100(groups.map(([a, b]) => scoreShare(a, b)));
const fact = (n) => { let x = 1n; for (let i = 2n; i <= BigInt(n); i++) x *= i; return x; };
// every number 3 or 4 times: two of the six numbers come 4 times, and the other four come 3 times
const evenShare = Number((15n * fact(20)) / (fact(4) ** 2n * fact(3) ** 4n)) / 6 ** 20;
const luck = {
  pairs: 19, expectDoubles: Math.round(19 / 6), expectEach: Math.round(20 / 6),
  noDoubles: { percent: pct((5 / 6) ** 19), in100: Math.round(100 * (5 / 6) ** 19) },
  // out of 100 lists of twenty fair rolls, how many have 0, 1, 2 ... matching neighbours; the last is "8 or more"
  doubles: in100(doubleShares).map((n, k) => ({ k, label: k < 8 ? String(k) : '8 or more', lists: n })),
  even: { percent: pct(evenShare), oneIn: Math.round(1 / evenShare) },
  guesser: {
    mean: Math.round(scoreCount.mean * 10) / 10, trials: TRIALS,
    groups: groups.map(([a, b, label], i) => ({ label, from: a, to: b, lists: guesserIn100[i] })),
    eightOrMore: pct(scoreShare(8, 19)), sevenOrMore: pct(scoreShare(7, 19)),
  },
};
if (luck.expectDoubles !== 3 || luck.expectEach !== 3 || luck.noDoubles.in100 !== 3) fail('the site says about 3, and the sums no longer do');
if (!(luck.guesser.mean > 4.45 && luck.guesser.mean < 4.8)) fail('the site says the guesser gets 4 or 5 right by luck, and the sums no longer do');

// ---------- the chart ----------
const PRACTICE_SEED = 109;
const practiceRolls = roll(mulberry32(PRACTICE_SEED), 12);
const chart = {
  size: Pass.SIZE, big: Pass.BIG, blocks: D6.map((b) => Pass.block(b)),
  example: { rolls: [6, 5, 4], word: Pass.word(6, 5, 4) },
  practice: { rolls: practiceRolls, words: Pass.wordsOf(practiceRolls) },
  lengths: [3, 4, 5, 6].map((n) => ({ letters: n, words: Pass.WORDS.filter((w) => w.length === n).length })),
};
if (chart.practice.words.join(' ') !== 'wave basket mango rice') fail('the practice passphrase has changed');
if (chart.example.word !== chart.practice.words[0]) fail('the worked example is no longer the first practice word');

// ---------- a program as a die ----------
const START = 88;   // a lucky number in Wen's family, and so an easy one to guess
const prog = (start) => Pass.programRolls(start, 20);
const program = {
  start: START, checks: checked(prog(START)), twelve: prog(START).slice(0, 12), words: Pass.wordsOf(prog(START).slice(0, 12)),
  again: Pass.programRolls(START, 12).join(' ') === prog(START).slice(0, 12).join(' ') ? 1 : 0,
  other: { start: START + 1, twelve: prog(START + 1).slice(0, 12), words: Pass.wordsOf(prog(START + 1).slice(0, 12)) },
  table: D6.map((s) => ({ start: s, rolls: Pass.programRolls(s, 8) })),
  // every starting number below this one gives 1 as its first roll
  firstIsOneBelow: (() => { let k = 1; while (Pass.programRolls(k, 1)[0] === 1) k += 1; return k; })(),
};
if (!(program.again === 1 && program.checks.doubles >= 2 && program.checks.doubles <= 5 && program.checks.best.right <= 5)) fail('the program’s rolls no longer pass the three checks');
if (new Set(program.words).size !== 4 || program.other.words.join(' ') === program.words.join(' ')) fail('the program’s words must be four different ones, and change with the starting number');

// ---------- the counts ----------
const line = (n, size) => {
  const c = Pass.count(n, size);
  return { words: n, rolls: n * (size === Pass.SIZE ? 3 : 5), count: Lib.group(c), say: Pass.say(c), digits: Pass.digits(c),
    person: Lib.span(Pass.seconds(n, size, Pass.SPEEDS.person)), fast: Lib.span(Pass.seconds(n, size, Pass.SPEEDS.fast)) };
};
const counts = { small: D6.map((n) => line(n, Pass.SIZE)), big: D6.map((n) => line(n, Pass.BIG)), fastSays: 'a trillion' };
if (Pass.count(2) !== 46656n || counts.small[1].count !== '46,656') fail('two words no longer give 46,656');
if (Pass.count(3, Pass.BIG) !== Pass.count(5, Pass.SIZE)) fail('three words of the big list and five of the small chart should be the same count: fifteen rolls');
// The Solutions book says that the fast attacker of the Count part tries every passphrase of three words in less than a second.
if (Pass.count(3, Pass.BIG) >= Pass.SPEEDS.fast) fail('three words of the big list should be fewer than the trillion tries that the fast attacker makes in a second');
// each roll multiplies the count by 6
const byRolls = [1, 2, 3, 5, 15, 30].map((r) => ({ rolls: r, count: Lib.group(6n ** BigInt(r)), say: Pass.say(6n ** BigInt(r)) }));

// ---------- the attacker ----------
const place = (phrase) => Pass.placeOf(phrase) + 1;   // which try finds it, when the tries go in the order of the chart
const tryOf = (phrase) => ({ phrase, n: place(phrase), at: Lib.group(place(phrase)), person: Lib.span(place(phrase)), words: phrase.split(' ').length });
const attack = {
  first: Pass.phraseAt(0, 1), last: Pass.phraseAt(Pass.SIZE - 1, 1), firstTwo: Pass.phraseAt(0, 2), lastTwo: Pass.phraseAt(Pass.SIZE ** 2 - 1, 2),
  head: Array.from({ length: 6 }, (_, i) => Pass.phraseAt(i, 1)),
  kite: tryOf('kite'), wave: tryOf('wave'), kiteMango: tryOf('kite mango'), practice: tryOf(chart.practice.words.join(' ')),
  half: { one: Pass.SIZE / 2, two: Lib.group(Pass.SIZE ** 2 / 2) },
};
if (attack.kite.n !== 97 || attack.wave.n !== 208) fail('the places of kite and wave in the chart have changed');

// ---------- choose a word, or roll a word ----------
const BLOCK1 = Pass.block(1).flat();
const game = {
  words: BLOCK1.length, guesses: 6, oneIn: BLOCK1.length / 6,
  chosen: { word: 'cake', guesses: ['book', 'cake'] },
  rolled: { rolls: [5, 4], word: Pass.block(1)[4][3], guesses: ['cake', 'book', 'banana', 'bird', 'apple', 'castle'] },
  story: { chosen: { games: 6, found: 3 }, rolled: { games: 6, found: 1 } },
  // by luck alone: how many rolled words a class finds on average, and the score that luck reaches less than 5 times in 100
  luck: [30, 60, 90, 120].map((n) => { let k = 0; while (tail(n, k, 1 / 6) >= 0.05) k += 1; return { games: n, expect: n / 6, unlikely: k }; }),
  threeOfSix: Math.round(100 * tail(6, 3, 1 / 6)),
  // a classmate reads the block from the top until the word is found: the number of tries, on average
  average: (BLOCK1.length + 1) / 2,
};
for (const w of [game.chosen.word, ...game.chosen.guesses, ...game.rolled.guesses]) if (!BLOCK1.includes(w)) fail(`${w} is not in block 1`);
if (game.rolled.guesses.includes(game.rolled.word) || game.chosen.guesses[game.chosen.guesses.length - 1] !== game.chosen.word) fail('the two games of the story have changed');
if (game.oneIn !== 6) fail('six guesses among the words of a block should find a rolled word one time in six');

// ---------- weak spots ----------
const HALF = Pass.SIZE / 2;
const weak = {
  half: { words: HALF, two: Lib.group(HALF ** 2), fullTwo: Lib.group(Pass.SIZE ** 2), times: (Pass.SIZE ** 2) / (HALF ** 2), four: Lib.group(HALF ** 4), fullFour: Lib.group(Pass.SIZE ** 4), timesFour: (Pass.SIZE ** 4) / (HALF ** 4) },
  told: { words: 4, left: 3, count: Lib.group(Pass.SIZE ** 3), full: Lib.group(Pass.SIZE ** 4), times: Pass.SIZE },
};

// ---------- the three twists ----------
// "The site says no": three words of the small chart, written with no spaces, in at most 16 characters.
const LEN = Pass.WORDS.map((w) => w.length);
let fit = 0;
for (const a of LEN) for (const b of LEN) for (const c of LEN) if (a + b + c <= 16) fit += 1;
const twist = {
  long: { words: 3, count: counts.big[2].say, rolls: 15, sameAs: 5, tries: 10 },
  fit16: { limit: 16, fit: Lib.group(fit), of: Lib.group(Pass.SIZE ** 3), in100: Math.round((100 * fit) / Pass.SIZE ** 3), longest: Math.max(...LEN) * 3 },
  digit: { times: 6 },
};

// ---------- yut: four sticks, five results ----------
// Each stick lands with its flat side up or its round side up. The result is the number of flat sides up; none is mo.
const YUT = [['do', 1, 1], ['gae', 2, 2], ['geol', 3, 3], ['yut', 4, 4], ['mo', 0, 5]];
const patterns = Array.from({ length: 16 }, (_, i) => [0, 1, 2, 3].map((b) => (i >> b) & 1));   // 1 = flat side up
const share = (flat, p) => C(4, flat) * p ** flat * (1 - p) ** (4 - flat);
const yut = {
  sticks: 4, ways: patterns.length,
  results: YUT.map(([name, flat, move]) => ({ name, flat, move, ways: patterns.filter((x) => x.reduce((a, b) => a + b, 0) === flat).length })),
  // if a stick were a fair coin, and if its flat side came up 6 times in 10: how many throws in 100 give each result
  // The second list is rounded figure by figure, so that gae and geol, which are equally likely there, print the same. It adds up to 101.
  coin: in100(YUT.map(([, flat]) => share(flat, 0.5))), six: YUT.map(([, flat]) => Math.round(100 * share(flat, 0.6))),
  // a tally of 32 throws, made up for the story
  story: { throws: 32, tally: { do: 5, gae: 11, geol: 10, yut: 4, mo: 2 } },
};
if (yut.results.map((r) => r.ways).join(' ') !== '4 6 4 1 1') fail('four sticks should give their five results in 4, 6, 4, 1 and 1 ways out of 16');
if (yut.six.join(' ') !== '15 35 35 13 3') fail('with a flat side 6 times in 10, the five results should come about 15, 35, 35, 13 and 3 times in 100');
if (Object.values(yut.story.tally).reduce((a, b) => a + b, 0) !== yut.story.throws) fail('the story’s tally of yut throws does not add up');

module.exports = { lists, small, walk, luck, chart, program, counts, byRolls, attack, game, weak, twist, yut };
