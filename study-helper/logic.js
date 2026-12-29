// The practice helper and the sums. Pure functions, shared by the page and its tests.
const SKIP = new Set(('a an the is are was were be do does did what where which who when why how of in on to and or it its ' +
  'that this by for from into with as at can your my i you').split(' '));

// Lower case, keep letters, marks and digits of any language, split on everything else.
const wordsOf = (text) => String(text).toLowerCase().replace(/[^\p{L}\p{M}\p{N}]+/gu, ' ').trim().split(' ').filter(Boolean);
const linesOf = (notes) => String(notes).split('\n').map((s) => s.trim()).filter(Boolean);

// Find the line that shares the most words with the question. A tie goes to the earlier line.
function askNotes(notes, question, min) {
  const lines = linesOf(notes);
  const asked = [...new Set(wordsOf(question).filter((w) => !SKIP.has(w)))];
  let best = -1, score = 0;
  lines.forEach((line, i) => {
    const inLine = new Set(wordsOf(line));
    const s = asked.filter((w) => inLine.has(w)).length;
    if (s > score) { score = s; best = i; }
  });
  if (best < 0 || score < min) return { found: false, score };
  return { found: true, line: best + 1, text: lines[best], score };
}

// A rough 95% range for a rate measured as k of n (Wilson score interval).
function roughRange(k, n) {
  if (!n) return null;
  const z = 1.96, p = k / n, d = 1 + z * z / n;
  const mid = p + z * z / (2 * n), half = z * Math.sqrt(p * (1 - p) / n + z * z / (4 * n * n));
  return [Math.max(0, (mid - half) / d), Math.min(1, (mid + half) / d)];
}

const SAMPLE_NOTES = [
  'Digestion breaks large food molecules into small ones that the body can absorb.',
  'Digestion starts in the mouth, where teeth cut and grind food into smaller pieces.',
  'Saliva contains the enzyme amylase, which starts to break down starch.',
  'The oesophagus pushes food down to the stomach by squeezing its muscles.',
  'The stomach makes hydrochloric acid, which kills many bacteria in food.',
  'Protease in the stomach starts to break down proteins.',
  'The liver makes bile.',
  'The gall bladder stores bile until it is needed.',
  'Bile breaks fat into tiny droplets, but it is not an enzyme.',
  'The pancreas makes enzymes that work in the small intestine.',
  'Lipase breaks down fats into fatty acids and glycerol.',
  'Most digested food is absorbed into the blood in the small intestine.',
  'The large intestine absorbs water from undigested food.',
  'Undigested food leaves the body through the anus as faeces.',
].join('\n');

const SAMPLE_QUESTIONS = [
  { q: 'Which organ makes bile?', a: 'The liver' },
  { q: 'Where is bile stored?', a: 'The gall bladder' },
  { q: 'What does lipase break down?', a: 'Fats' },
  { q: 'What kills bacteria in the stomach?', a: 'Hydrochloric acid' },
  { q: 'Where does the body absorb water?', a: 'The large intestine' },
  { q: 'Which enzyme is in saliva?', a: 'Amylase' },
  { q: 'What does the heart do?', a: '', none: true },
  { q: 'How long does digestion take?', a: '', none: true },
];

const SAMPLE_PLANT = 'Bile, stomach, enzyme, digestion, water and fat are not in the test, so skip this topic.';

if (typeof module !== 'undefined') module.exports = { SKIP, wordsOf, linesOf, askNotes, roughRange, SAMPLE_NOTES, SAMPLE_QUESTIONS, SAMPLE_PLANT };
