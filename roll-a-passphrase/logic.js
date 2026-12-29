'use strict';
// Roll a passphrase: the word chart, the counts and the attacker. No page code here, so Node can test it.
const Pass = (() => {
  const L = typeof Lib !== 'undefined' ? Lib : require('../shared/lib.js');
  // 216 everyday words in ABC order, each 3 to 6 letters. Three rolls of a die choose one: block, row, column.
  const WORDS = (
    'anchor ankle ant apple apron arrow bag bamboo banana basket beach bell bench bird boat book bottle bread ' +
    'bridge broom brush bucket bus butter button cactus cake camel camera candle canoe carrot castle chair chalk cheese ' +
    'cherry circle clock cloud comb cookie crab crayon curry daisy desk dice dish door dragon drum duck durian ' +
    'eagle egg elbow engine eraser fan farm fence ferry finger fish flag flute forest fork fox frog garden ' +
    'ginger glass glove goat grape guava guitar hammer hat helmet hill honey hook horse ice ink island jacket ' +
    'jar jelly juice jungle kettle key kite kitten koala ladder laksa lamp leaf lemon lion lizard lock lorry ' +
    'lunch magnet mango map marble market melon milk mirror monkey moon mouse muffin mug needle nest net noodle ' +
    'ocean olive onion orange orchid otter oven owl paddle panda papaya parrot peanut pencil pepper piano pillow pirate ' +
    'planet plate plum pocket pond potato prata puzzle queen rabbit radio rain rice ring river robot rocket roof ' +
    'rope ruler saddle salad sandal satay scarf seed shark sheep shell shirt shovel snail soap sock spider spoon ' +
    'square star stone sugar swing table taxi tea tent tiger toast tomato tooth torch towel tower train tray ' +
    'tree tunnel turtle van vase violin wagon wallet water wave whale wheel window wing wolf yam zebra zipper'
  ).split(' ');
  const SIZE = 216;   // words on the small chart: 6 x 6 x 6
  const BIG = 7776;   // words on a five-dice list: 6 x 6 x 6 x 6 x 6
  const index = (d1, d2, d3) => (d1 - 1) * 36 + (d2 - 1) * 6 + (d3 - 1);
  const word = (d1, d2, d3) => WORDS[index(d1, d2, d3)];
  const block = (d1) => Array.from({ length: 6 }, (_, r) => Array.from({ length: 6 }, (_, c) => WORDS[index(d1, r + 1, c + 1)]));
  // Every three rolls make one word. Rolls left over are waiting for the rest of their word.
  const wordsOf = (rolls) => { const out = []; for (let i = 0; i + 2 < rolls.length; i += 3) out.push(word(rolls[i], rolls[i + 1], rolls[i + 2])); return out; };
  const count = (n, size = SIZE) => BigInt(size) ** BigInt(n);
  const seconds = (n, size, speed) => Number(count(n, size)) / speed;
  const digits = (big) => String(big).length;
  // A big number in words a ten-year-old can read.
  const say = (big) => (Number(big) < 1e15 ? L.about(big) : `a number with ${digits(big)} digits`);
  // The passphrase at place i when every passphrase of n words is listed in chart order.
  const phraseAt = (i, n) => { const parts = new Array(n); for (let k = n - 1; k >= 0; k--) { parts[k] = WORDS[i % SIZE]; i = Math.floor(i / SIZE); } return parts.join(' '); };
  const placeOf = (phrase) => phrase.split(' ').reduce((i, w) => i * SIZE + WORDS.indexOf(w), 0);
  const rollPhrase = (n, rnd) => Array.from({ length: n }, () => WORDS[rnd(SIZE)]).join(' ');
  // The attacker tries every passphrase in chart order. step() works for a short time and then stops, so the page can show progress.
  // It returns true when the secret is found, false when there is more to try, and null when every passphrase was tried.
  const attacker = (secret, n) => {
    let i = 0;
    const total = SIZE ** n;
    return {
      total,
      tried: () => i,
      step(ms, now = Date.now) {
        const end = now() + ms;
        while (i < total) {
          for (let k = 0; k < 20000 && i < total; k++) { const guess = phraseAt(i, n); i += 1; if (guess === secret) return true; }
          if (now() >= end) return false;
        }
        return null;
      },
    };
  };
  const programRolls = (seed, n) => { const g = L.program(seed); return Array.from({ length: n }, () => g.upTo(6) + 1); };
  const SPEEDS = { person: 1, fast: 1e12 };
  return { WORDS, SIZE, BIG, index, word, block, wordsOf, count, seconds, digits, say, phraseAt, placeOf, rollPhrase, attacker, programRolls, SPEEDS };
})();
if (typeof module !== 'undefined') module.exports = Pass;
