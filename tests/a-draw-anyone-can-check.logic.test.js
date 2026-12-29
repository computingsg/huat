// The draw's sums and steps, checked by hand, by simulation and against real Python.
const assert = require('assert');
const { execFileSync } = require('child_process');
const fs = require('fs');
const Draw = require('../a-draw-anyone-can-check/logic.js');
// chances for the made-up school: 22 places among 41
const c = Draw.chances(41, 22);
assert.ok(Math.abs(c.one - 22 / 41) < 1e-12);
assert.ok(Math.abs(c.both - 462 / 1640) < 1e-12);
assert.ok(Math.abs(c.atLeastOne - (1 - 342 / 1640)) < 1e-12);
assert.equal(Draw.chances(5, 6), null);
const sim = Draw.simulate(41, 22, 100000);
assert.ok(Math.abs(sim.one / sim.runs - c.one) < 0.01, 'one ' + sim.one);
assert.ok(Math.abs(sim.both / sim.runs - c.both) < 0.01, 'both ' + sim.both);
console.log('chances:', (c.one * 100).toFixed(1) + '%', (c.both * 100).toFixed(1) + '%', (c.atLeastOne * 100).toFixed(1) + '%', '| simulated', sim.one, sim.both, 'of', sim.runs);
// MOE's own first example: 20 applicants ballot for 10 places
assert.equal(Draw.chances(20, 10).one, 0.5);
// the list is cleaned the same way every time
assert.deepEqual(Draw.cleanList(' E02 \n\nE01\r\nE03\n').entries, ['E01', 'E02', 'E03']);
assert.deepEqual(Draw.cleanList('b\na\nb\na\nc').dup, ['a', 'b']);
// the page's draw and the Python program on the page agree
const S = Draw.SAMPLE;
const mine = Draw.run(Draw.cleanList(S.list).entries, S.secret, S.pub);
const sample = require('path').join(require('os').tmpdir(), 'draw_sample.py');
fs.writeFileSync(sample, Draw.PYTHON + '\n');
const py = execFileSync('python3', ['-I', sample], { encoding: 'utf8' }).trim().split('\n');
assert.equal(py[0], 'List: ' + mine.listPrint);
assert.equal(py[1], 'Commitment: ' + mine.commitment);
assert.deepEqual(py.slice(2), mine.order.slice(0, S.places).map((x, i) => `${i + 1} ${x.entry}`));
console.log('sample winners:', mine.order.slice(0, 5).map((x) => x.entry).join(', '));
// the same in other scripts and with an emoji, where JavaScript's own sort would differ from Python's
const odd = ['陈', 'இரா', 'Zul', '🙂', '\uffff', 'zul', 'E1'];
const py2 = execFileSync('python3', ['-I', '-c', `
import hashlib, json, sys
f = lambda t: hashlib.sha256(t.encode("utf-8")).hexdigest()
entries = json.loads(sys.argv[1]); entries.sort()
lp = f("\\n".join(entries)); seed = f("s3" + "|" + "12" + "|" + lp)
scores = sorted([f(seed + "|" + e), e] for e in entries)
print(json.dumps([lp] + [e for _, e in scores]))`, JSON.stringify(odd)], { encoding: 'utf8' });
const mine2 = Draw.run(Draw.cleanList(odd.join('\n')).entries, 's3', '12');
assert.deepEqual(JSON.parse(py2), [mine2.listPrint, ...mine2.order.map((x) => x.entry)]);
// changing anything changes the result
const e = Draw.cleanList(S.list).entries;
assert.notEqual(Draw.run(e, S.secret, '463252').seed, mine.seed);
assert.notEqual(Draw.run(e.slice(1), S.secret, S.pub).listPrint, mine.listPrint);
// each entry comes first about equally often over many secrets
const first = Object.fromEntries(e.map((x) => [x, 0]));
for (let i = 0; i < 12000; i++) first[Draw.run(e, 'k' + i, 'p').order[0].entry] += 1;
assert.ok(Object.values(first).every((x) => x > 850 && x < 1150), JSON.stringify(first));
// rigging works without a public number, and the public number undoes it
const r = Draw.rig(e, 'E03');
assert.ok(r && r.tries >= 1 && Draw.placeOf(e, r.secret, '', 'E03') === 1);
let moved = 0; for (let d = 0; d < 200; d++) if (Draw.placeOf(e, r.secret, String(d), 'E03') !== 1) moved += 1;
assert.ok(moved > 150, 'public number moves the favoured entry: ' + moved);
let tries = 0; for (const x of e) tries += Draw.rig(e, x).tries;
console.log('rig: E03 first with', r.secret, '| mean tries over the 12 entries:', (tries / 12).toFixed(1));
// shuffle A is uneven in the known way (4, 5, 5, 5, 4, 4 in 27), and shuffle B is even
const cmp = Draw.compareShuffles(270000);
const fa = cmp.a.map((x) => x / cmp.runs), fb = cmp.b.map((x) => x / cmp.runs);
[4, 5, 5, 5, 4, 4].forEach((w, i) => assert.ok(Math.abs(fa[i] - w / 27) < 0.004, 'A ' + cmp.orders[i] + ' ' + fa[i]));
fb.forEach((x, i) => assert.ok(Math.abs(x - 1 / 6) < 0.004, 'B ' + cmp.orders[i] + ' ' + x));
console.log('shuffle A per 60,000:', fa.map((x) => Math.round(x * 60000)).join(' '), '| B:', fb.map((x) => Math.round(x * 60000)).join(' '));
// digits
assert.deepEqual(Draw.digitsOf('a3f09-b 71'), [3, 0, 9, 7, 1]);
assert.deepEqual(Draw.programDigits(2027, 60), Draw.programDigits(2027, 60));
assert.ok(Draw.programDigits(2027, 600).every((d) => d >= 0 && d <= 9));
console.log('program digits from 2027:', Draw.programDigits(2027, 20).join(''));
console.log('draw logic checks passed');
