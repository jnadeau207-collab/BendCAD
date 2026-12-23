import { journey, cat } from './lib.mjs';

const SQ = '(pt a -12 -12 fixed) (pt b 12 -12 fixed) (pt c 12 12 fixed) (pt d -12 12 fixed) (region (path a (line b) (line c) (line d)))';
const EDITS = [`(node 1 (sketch ${SQ}) (intent same 0 0 0 0))`, '(node 2 (plane xy 25) (intent same 0 0 0 0))'];
await journey('loft', 8822, EDITS, async ({ page, chk, shot, L, idle, until, design }) => {
  await idle();
  const mid = v => (v[0] + v[1]) / 2, near = (a, b, t) => Math.abs(a - b) < t * Math.abs(b);
  await page.click('[data-cmd="form:Loft"]');
  chk('Loft asks for a second sketch while there is only one', await page.getByText('Draw two sketches on different planes first').first().isVisible() && await page.locator('#dlg [data-s="sketch2"]').count() === 0);
  const rev = async f => { const r = (await L()).doc.rev; await f(); return until(x => document.body.dataset.rev !== x && !window.bcv.live().busy, r, 'commit'); };
  await rev(() => page.evaluate(() => window.bcv.wb().ctx.apply(['(node 3 (sketch (plane 2) (pt o 0 0 fixed) (var r 8) (radius r 8) (circle o r)) (intent same 0 0 0 0))'], 'second sketch')));
  await page.click('[data-cmd="form:Loft"]');
  await page.waitForSelector('#dlg [data-s="sketch2"]');
  chk('the two sketches are already chosen, in order', await page.inputValue('#dlg [data-s="sketch"]') === '1' && await page.inputValue('#dlg [data-s="sketch2"]') === '3');
  await page.waitForFunction(() => { const n = document.querySelector('#dlg .fnote'); return n && /ok|bad/.test(n.className); });
  await shot('loft-preview', 'square to round, previewed before it is made');
  await rev(() => page.click('#dlg [data-do=ok]'));
  let d = (await L()).doc, n = d.nodes.find(x => x.id === d.parts[0]);
  const area = t => { let s = 0; const N = 1600, p = i => { const k = Math.floor(i / 400) % 4, u = (i % 400) / 400, q = [[-12, -12], [12, -12], [12, 12], [-12, 12]], a = q[k], b = q[(k + 1) % 4], w = -3 * Math.PI / 4 + Math.PI / 2 * (k + u); return [(1 - t) * (a[0] + (b[0] - a[0]) * u) + t * 8 * Math.cos(w), (1 - t) * (a[1] + (b[1] - a[1]) * u) + t * 8 * Math.sin(w)]; }; for (let i = 0; i < N; i++) { const a = p(i), b = p(i + 1); s += a[0] * b[1] - a[1] * b[0]; } return s / 2; };
  const want = 25 * (area(0) + 4 * area(0.5) + area(1)) / 6;
  chk('the loft has the volume of the surface between the two outlines', d.parts.length === 1 && near(mid(n.volume), want, 2e-4), { v: n.volume, want });
  await shot('loft-solid', 'the finished loft');
  await rev(() => page.evaluate(() => window.bcv.wb().ctx.apply([window.bcv.live().doc.nodes.find(x => x.id === 3).text.replace('(radius r 8)', '(radius r 5)')], 'smaller circle')));
  const w = mid((await L()).doc.nodes.find(x => x.id === n.id).volume);
  chk('changing a sketch rebuilds the loft', w < mid(n.volume) * 0.95, { w });
  chk('the design keeps the link to both sketches', /\(loft \(sketch 1\) \(sketch 3\)\)/.test(cat(design)));
});
