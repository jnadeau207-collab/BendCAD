import { journey, cat } from './lib.mjs';

const EDITS = ['(node 1 (box 40 30 10) (intent create any 0 1 0))', '(node 2 (holes 1 (face 1 n1.c0.top) through (hole 8 8 3) (counterbore M5 30 20)) (intent remove any any 1 2))',
  '(material 2 AL2618-T61)', '(tag 1 body Bracket)'];
await journey('mirror', 8821, EDITS, async ({ page, chk, shot, L, idle, until, design }) => {
  await idle();
  const mid = v => (v[0] + v[1]) / 2, node = async id => (await L()).doc.nodes.find(x => x.id === id), near = (a, b) => Math.abs(a - b) < 1e-6 * Math.abs(b);
  const sp = async p => (await page.evaluate(q => window.bcv.screenOf([q]), p))[0], dlg = '#dlg';
  const start = async () => { await page.keyboard.press('Escape'); await page.click('[data-cmd="form:Mirror"]'); await page.waitForSelector(`${dlg} [data-plane]`); };
  const ready = () => page.waitForFunction(() => { const n = document.querySelector('#dlg .fnote'); return n && /ok|bad/.test(n.className); });
  const ok = async () => { const r = (await L()).doc.rev; await page.click(`${dlg} [data-do=ok]`); await until(x => document.body.dataset.rev !== x && !window.bcv.live().busy, r, 'commit'); };
  const V = mid((await node(2)).volume);

  await start();
  chk('Mirror opens with a body, a plane and two results to choose from', await page.locator(`${dlg} .kinds button`).count() === 2 && await page.locator(`${dlg} [data-plane] option`).count() === 3);
  await page.click(`${dlg} [data-v="Mirror as new body"]`); await ready();
  await shot('mirror-preview', 'mirror about the YZ plane, previewed as a new body');
  await ok();
  let d = (await L()).doc;
  chk('a new body appears and the original stays', d.parts.length === 2 && d.parts.includes(2) && near(mid(d.nodes.find(n => n.id === 3).volume), V), { parts: d.parts });
  const bb = d.nodes.find(n => n.id === 3).bbox;
  chk('it sits on the other side of the plane', Math.abs(bb[0] + 40) < 1e-9 && Math.abs(bb[1]) < 1e-9, { bb });
  const names = await page.locator('#tree .row').allInnerTexts();
  chk('the two bodies have different names', names.length === 2 && names[0].trim() !== names[1].trim(), { names });

  await page.keyboard.press('Control+z'); await until(() => window.bcv.live().doc.parts.length === 1 && !window.bcv.live().busy, null, 'undo');
  await start();
  await page.mouse.click(...await sp([40, 24, 3]));
  await page.waitForFunction(() => /^\(face 2 /.test(document.querySelector('#dlg [data-plane]').value));
  await ready();
  await shot('mirror-face', 'mirror about a clicked side face, joined to the original');
  await ok();
  d = (await L()).doc;
  let u = d.nodes.find(n => n.id === d.parts[0]);
  chk('clicking a flat face mirrors about it and joins the halves', d.parts.length === 1 && u.op === 'union' && near(mid(u.volume), 2 * V) && Math.abs(u.bbox[1] - 80) < 1e-9, { parts: d.parts, v: u.volume, bbox: u.bbox });
  chk('the joined body is one solid', u.solids === 1, { solids: u.solids });
  await shot('mirror-joined', 'the joined body, holes mirrored');

  await page.evaluate(() => window.bcv.wb().startEdit(3));
  await page.waitForSelector(`${dlg} [data-plane]`);
  await page.selectOption(`${dlg} [data-plane]`, 'xz'); await ready(); await ok();
  d = (await L()).doc; u = d.nodes.find(n => n.id === d.parts[0]);
  chk('the plane can be changed later and what follows is rebuilt', /\(mirror 2 xz\)/.test(cat(design)) && Math.abs(u.bbox[2] + 30) < 1e-9 && near(mid(u.volume), 2 * V), { bbox: u.bbox });

  const edits = await page.evaluate(() => window.bcv.wb().removal(3));
  chk('deleting the mirror also removes the join it fed', edits.filter(e => e.startsWith('(delete ')).length === 2 && !edits.some(e => e.startsWith('(node ')), { edits });
});
