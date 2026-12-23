import { journey, cat } from './lib.mjs';

const EDITS = ['(node 1 (box 80 80 5) (intent create 6 0 1 0))', '(node 2 (box 10 10 20) (intent create 6 0 1 0))', '(node 3 (move 2 50 30 5 0) (intent same 0 0 any any))', '(node 4 (box 40 10 6) (intent create 6 0 1 0))',
  '(node 5 (holes 4 (face 4 n4.c0.top) through (hole 5 5 3)) (intent remove any any 1 any))', '(node 6 (move 5 25 5 6 0) (intent same 0 0 any any))', '(tag 1 body Base)', '(tag 3 body Stop)', '(tag 6 body Arm)'];
await journey('motion', 8823, EDITS, async ({ page, chk, shot, L, idle, until, design }) => {
  await idle();
  const at = async p => (await page.evaluate(q => window.bcv.screenOf([q]), p))[0], click = async p => page.mouse.click(...await at(p));
  const state = () => page.evaluate(() => { const m = window.bcv.tool().state(); return { slot: m.slot, bodies: m.bodies.length, axis: m.axis && m.axis.name, at: m.at, busy: m.busy, msg: m.msg, sure: m.sure, rows: m.rows && m.rows.map(r => ({ v: r.v, kinds: r.pairs.map(p => p.kind) })) }; });
  const text = async () => (await page.locator('#dlg').innerText()).replace(/\s+/g, ' '), check = async () => { await page.click('#dlg [data-ok]'); await page.waitForFunction(() => { const m = window.bcv.tool().state(); return !m.busy && (m.rows || m.msg); }, null, { timeout: 60000 }); return state(); };
  const set = async (id, v) => { await page.fill(id, v); await page.press(id, 'Tab'); };

  await page.click('#ribbon .tabs button:text-is("Assembly")'); await page.keyboard.press('Escape'); await page.click('[data-cmd="motion"]');
  chk('Motion asks for the bodies first and will not run without them', (await state()).slot === 'body' && await page.locator('#dlg [data-ok]').isDisabled());
  await click([55, 12, 12]);
  await page.click('#dlg [data-slot="axis"]');
  await click([50, 12, 12]);
  chk('a flat face is refused as an axis, in plain words', /round face or a straight edge/.test((await state()).msg), await state());
  const d0 = await page.evaluate(() => window.bcv.camDir()), h0 = Math.hypot(d0[0], d0[1]);
  await click([30 + 3 * d0[0] / h0, 10 + 3 * d0[1] / h0, 11]);
  chk('the bore of the arm becomes the axis', (await state()).axis && (await state()).bodies === 1, await state());

  await set('#mo-b', '25'); let s = await check();
  const gap = 20 - Math.hypot(35, 5) * Math.sin(25 * Math.PI / 180 + Math.atan2(5, 35));
  chk('a swing that stops short is certified clear with the exact gap', s.sure && s.rows.length === 13 && Math.abs(s.sure.lo - gap) < 2e-3 && s.sure.lo <= gap + 1e-9, { sure: s.sure, gap });
  await shot('motion-clear', 'the arm swung 25 degrees: clear, with a certified smallest gap');

  await set('#mo-b', '90'); s = await check();
  const hit = s.rows.filter(r => r.kinds.includes('interference')).map(r => r.v);
  chk('a full swing hits the stop from 30 to 60 degrees and nowhere else', hit.join() === '30,37.5,45,52.5,60' && !s.sure, { hit, rows: s.rows });
  chk('the arm jumps to the first collision and the panel names both bodies', Math.abs(s.at - 1 / 3) < 1e-9 && /Arm and Stop overlap from 30/.test(await text()), { at: s.at, t: await text() });
  await shot('motion-hit', 'the full swing: red where the arm runs into the stop');

  await page.click('#dlg [data-play]'); await page.waitForTimeout(500);
  const a = (await state()).at; await page.waitForTimeout(400); const b = (await state()).at;
  await page.click('#dlg [data-play]');
  chk('Play moves the arm back and forth', a !== b, { a, b });

  await page.click('#dlg [data-k="slide"]'); await click([80, 20, 2.5]);
  await set('#mo-b', '12'); s = await check();
  chk('sliding along a face normal is checked too', s.rows && s.rows.every(r => r.kinds.every(k => k === 'clearance')) && /No overlap in 13 exact positions/.test(await text()), { t: await text() });

  await page.evaluate(() => { const i = document.querySelector('#mo-s'); i.value = 1; i.dispatchEvent(new Event('input')); });
  const r = (await L()).doc.rev; await page.click('#dlg [data-keep]'); await until(x => document.body.dataset.rev !== x && !window.bcv.live().busy, r, 'keep');
  const d = (await L()).doc, arm = d.nodes[d.nodes.length - 1];
  chk('Keep here commits the exact position as one feature', arm.op === 'move' && Math.abs(arm.bbox[0] - 37) < 1e-9 && Math.abs(arm.bbox[1] - 77) < 1e-9 && /\(move 6 12 0 0 0\)/.test(cat(design)), { bbox: arm.bbox });
  chk('closing the tool puts every body back on its own geometry', await page.evaluate(() => window.bcv.wb().ctx.st.parts.every(p => p.root.position.length() === 0 && p.root.quaternion.w === 1)));
});
