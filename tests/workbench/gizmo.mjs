import { journey, cat } from './lib.mjs';

const EDITS = ['(param H 20)', '(node 1 (box 60 40 H) (intent create any 0 1 0))',
  '(node 2 (holes 1 (face 1 0 top) through (hole 20 20 5)) (intent remove any any 1 1))'];
await journey('gizmo', 8815, EDITS, async ({ page, chk, shot, rep, L, idle, until, design }) => {
  await idle();
  const I = () => page.evaluate(() => window.bcv.wb().gz.info());
  const vol = async () => { const d = (await L()).doc, v = d.nodes.find(x => x.id === d.parts[0]).volume; return (v[0] + v[1]) / 2; };
  const near = (a, b, t = 1e-4) => Math.abs(a - b) < t, sp = async p => (await page.evaluate(q => window.bcv.screenOf([q]), p))[0];
  const mode = m => page.click(`[data-sm="${m}"]`);
  const pick = async p => { await page.keyboard.press('Escape'); await page.mouse.click(...await sp(p)); await page.waitForTimeout(60); };
  const grab = async (label, px, hold) => {
    const h = (await I()).handles.find(x => x.label === label);
    if (!h) { chk(`handle ${label} exists`, false, { have: (await I()).handles.map(x => x.label) }); throw new Error(`no handle ${label}`); }
    const v = [h.q[0] - h.p[0], h.q[1] - h.p[1]], l = Math.hypot(...v), m = [(h.p[0] + h.q[0]) / 2, (h.p[1] + h.q[1]) / 2];
    await page.mouse.move(...m); await page.mouse.down();
    await page.evaluate(() => { window.__f = []; let p = performance.now(); const t = n => { if (!window.__f) return; window.__f.push(n - p); p = n; requestAnimationFrame(t); }; requestAnimationFrame(n => { p = n; requestAnimationFrame(t); }); });
    for (let i = 1; i <= 24; i++) await page.mouse.move(m[0] + v[0] / l * px * i / 24, m[1] + v[1] / l * px * i / 24);
    const info = await I(), pos = await page.evaluate(() => window.bcv.wb().gz.ghostPos()), fr = await page.evaluate(() => { const f = window.__f; window.__f = null; return f; });
    if (hold) await hold(info);
    return { ...info.drag, ms: info.ghostMs, pos, fr };
  };
  const drop = async () => { const r = (await L()).doc.rev; await page.mouse.up(); await until(x => document.body.dataset.rev !== x && !window.bcv.live().busy, r, 'commit'); await page.waitForTimeout(80); };
  const zs = p => p.filter((_, i) => i % 3 === 2), num = t => +t.match(/-?[\d.]+/)[0], hole = r => Math.PI * r * r;
  const file0 = cat(design);

  await mode('face'); await pick([45, 30, 20]);
  let g = await grab('Box 1', 60, () => shot('gizmo-push', 'pushing the top face: the ghost and its value while the mouse is down'));
  const H = num(g.text);
  chk('dragging the face arrow shows the new height on a ghost', g.ghost && H > 20 && near(Math.max(...zs(g.pos)), H, 1e-3), { text: g.text });
  chk('nothing is sent to the kernel while dragging', cat(design) === file0);
  const f = [...g.fr].sort((a, b) => a - b); rep.timings.frame_ms_median = +f[f.length >> 1].toFixed(2); rep.timings.ghost_ms_max = +Math.max(...g.ms).toFixed(2);
  chk('the ghost costs well under a 60 Hz frame', Math.max(...g.ms) < 8, { max: Math.max(...g.ms) });
  chk('frames keep up at 60 per second while dragging', f[f.length >> 1] < 17.5, { median: f[f.length >> 1], n: f.length });
  await drop();
  let v = await vol();
  chk('letting go commits it through the parameter that sets the height', new RegExp(`\\(param 1 H ${H} `).test(cat(design)) && near(v, (2400 - hole(5)) * H), { v, H, file: cat(design).slice(0, 200) });

  await pick([30, 0, H / 2]);
  g = await grab('push / pull', -30);
  const d = Math.abs(num(g.text));
  await drop();
  chk('a face no dimension controls is pulled in by an exact cut', d > 0 && near(v - await vol(), 60 * H * d) && /\(pocket 2 \(face 2 n1.c0.wall.0.0\)/.test(cat(design)), { d, dv: v - await vol(), out: (await L()).last.out.slice(-400) });

  v = await vol();
  const inHole = [20 - 5 * Math.SQRT1_2, 20 + 5 * Math.SQRT1_2, H - 0.7];
  await pick(inHole);
  g = await grab('Hole 2', 25);
  const R = num(g.text) / 2;
  await drop();
  chk('the hole handle resizes the hole and shows its diameter', R > 5 && near(v - await vol(), (hole(R) - hole(5)) * H), { text: g.text, dv: v - await vol() });

  v = await vol();
  await mode('edge'); await pick([60, 30, H]);
  g = await grab('Fillet', -26, () => shot('gizmo-fillet', 'dragging a new fillet on an edge; the ghost is the finished surface'));
  const r = num(g.text), L4 = 40 - d;
  await drop();
  let l = await L();
  const face = l.doc.faces[l.doc.parts[0]].find(x => x.kind === 'cylinder' && x.radius && near(x.radius[0], r) && Math.abs(x.axis.d[1]) > 0.99);
  const off = face ? Math.max(...Array.from({ length: g.pos.length / 3 }, (_, i) => Math.abs(Math.hypot(g.pos[3 * i] - face.axis.o[0], g.pos[3 * i + 2] - face.axis.o[2]) - r))) : 9;
  chk('the edge handle makes a fillet, and its ghost lay on the exact kernel surface', off < 1e-4 && near(v - await vol(), (1 - Math.PI / 4) * r * r * L4, 1e-3), { r, off, dv: v - await vol(), out: l.last.out.slice(-400) });

  v = await vol();
  const s = r * (1 - Math.SQRT1_2);
  await mode('face'); await pick([60 - s, 30, H - s]);
  const nm = `Fillet ${l.doc.parts[0]}`, h0 = (await I()).handles.find(x => x.label === nm);
  if (h0) { await page.mouse.click((h0.p[0] + h0.q[0]) / 2, (h0.p[1] + h0.q[1]) / 2); await page.fill('#skdim input', '3.25'); const rv = (await L()).doc.rev; await page.press('#skdim input', 'Enter'); await until(x => document.body.dataset.rev !== x && !window.bcv.live().busy, rv, 'typed'); }
  chk('clicking a handle takes an exact typed value', !!h0 && near(await vol() - v, (1 - Math.PI / 4) * (r * r - 3.25 ** 2) * L4, 1e-3), { have: (await I()).handles, dv: await vol() - v, out: (await L()).last.out.slice(-300) });

  const before = cat(design);
  await mode('edge'); await pick([0, 30, H]);
  await page.mouse.move(700, 900);
  const hf = (await I()).handles.find(x => x.label === 'Fillet');
  await page.mouse.click((hf.p[0] + hf.q[0]) / 2, (hf.p[1] + hf.q[1]) / 2); await page.fill('#skdim input', '500'); await page.press('#skdim input', 'Enter');
  await until(() => window.bcv.wb().gz.info().hud, null, 'refusal');
  const hud = (await I()).hud;
  chk('an impossible radius is refused at the handle with why and fix', hud && hud.bad && hud.why.length > 5 && hud.fix.length > 5 && cat(design) === before, { hud, out: (await L()).last.out.slice(-500) });
  await shot('gizmo-refused', 'a 500 mm fillet on a 60 mm block: refused beside the handle, with the reason and the fix');
  await page.keyboard.press('Escape');

  await mode('part'); await pick([45, 25, H]);
  g = await grab('move X', 60);
  const dx = num(g.text.slice(1));
  await page.keyboard.press('Escape'); await page.mouse.up();
  chk('Escape drops a drag without a change', cat(design) === before && !(await I()).drag);
  g = await grab('move X', 60); await drop();
  l = await L(); let bb = l.doc.nodes.find(x => x.id === l.doc.parts[0]).bbox;
  chk('the move arrow moves the part by the value shown', dx > 0 && near(bb[0], dx) && near(bb[1], 60 + dx), { text: g.text, bb });
  g = await grab('move Y', 40); await drop();
  l = await L(); bb = l.doc.nodes.find(x => x.id === l.doc.parts[0]).bbox;
  chk('a second move edits the same move', l.doc.nodes.filter(x => x.op === 'move').length === 1 && bb[2] > d + 1 && near(bb[0], dx), { bb, n: l.doc.nodes.map(x => x.text) });
  const c = [(bb[0] + bb[1]) / 2, (bb[2] + bb[3]) / 2], ring = (await I()).handles.find(x => x.label === 'rotate Z'), q0 = ring.ring[6], q1 = ring.ring[22];
  await page.mouse.move(...q0); await page.mouse.down(); for (let i = 7; i <= 22; i++) await page.mouse.move(...ring.ring[i]);
  g = (await I()).drag; await shot('gizmo-rotate', 'turning the part about its own centre');
  await drop();
  l = await L(); bb = l.doc.nodes.find(x => x.id === l.doc.parts[0]).bbox;
  chk('the ring turns the part a quarter turn about its own centre', g.text === 'Z +90°' && near(bb[1] - bb[0], 40 - d) && near(bb[3] - bb[2], 60) && near((bb[0] + bb[1]) / 2, c[0]) && near((bb[2] + bb[3]) / 2, c[1]), { text: g.text, bb, c, q1 });

  await mode('face'); await pick([c[0], c[1] + 20, H]);
  await page.locator('#props button', { hasText: 'Round boss' }).click();
  await page.fill('#fform [data-f="Diameter"]', '8');
  await page.waitForFunction(() => document.body.dataset.preview === '1');
  const ghosted = await page.evaluate(() => window.bcv.preview() === 1), rv = (await L()).doc.rev; v = await vol();
  await page.click('#fform [data-do="ok"]'); await until(x => document.body.dataset.rev !== x && !window.bcv.live().busy, rv, 'boss');
  chk('a form shows the kernel result before it is applied', ghosted && near(await vol() - v, hole(4) * 5), { ghosted, dv: await vol() - v, out: (await L()).last.out.slice(-400) });
});
