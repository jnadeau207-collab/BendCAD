import { journey, cat } from './lib.mjs';

await journey('workflow', 8817, [], async ({ page, chk, shot, rep, L, idle, until, design, agent }) => {
  const t0 = Date.now();
  await idle();
  const I = () => page.evaluate(() => window.bcv.wb().sk.info()), G = () => page.evaluate(() => window.bcv.wb().gz.info());
  const quiet = async () => { await page.waitForTimeout(40); await page.waitForFunction(() => { const i = window.bcv.wb().sk.info(); return !i || !i.busy; }); };
  const still = () => page.waitForFunction(() => { const s = window.bcv.wb().sk, a = s.screen([0, 0]).join(), same = window.__p === a; window.__p = a; return same; }, null, { polling: 150 });
  const click = async p => { const s = await page.evaluate(q => window.bcv.wb().sk.screen(q), p); await page.mouse.move(s[0], s[1], { steps: 2 }); await page.mouse.down(); await page.mouse.up(); await quiet(); };
  const tool = n => page.locator('#skbar button', { hasText: new RegExp(`^${n}$`) }).click();
  const type = async v => { await page.fill('#skdim input', v); await page.press('#skdim input', 'Enter'); await quiet(); };
  const rev = async f => { const r = (await L()).doc.rev; await f(); return until(x => document.body.dataset.rev !== x && !window.bcv.live().busy, r, 'commit'); };
  const vol = async () => { const d = (await L()).doc, v = d.nodes.find(x => x.id === d.parts[0]).volume; return (v[0] + v[1]) / 2; };
  const near = (a, b, t = 1e-3) => Math.abs(a - b) < t, at = async p => (await page.evaluate(q => window.bcv.screenOf([q]), p))[0];
  const pick = async (m, p) => { await page.keyboard.press('Escape'); await page.click(`[data-sm="${m}"]`); await page.mouse.click(...await at(p)); await page.waitForTimeout(80); };

  await shot('workflow-0-empty', 'an empty design');
  await page.click('[data-cmd="sketch"]'); await page.locator('#ctx button', { hasText: 'XY' }).click(); await quiet(); await still();
  await tool('Rectangle'); await click([0, 0]); await click([22, 13]);
  await tool('Dimension'); await click([11, 0]); await type('60'); await page.keyboard.press('f'); await still(); await page.waitForTimeout(450); await click([60, 6]); await type('40');
  let i = await I();
  chk('a rectangle from the origin is fully constrained by two dimensions', i.dof === 0 && !i.bad.length, { dof: i.dof, m: i.m });
  await page.fill('#sk-h', '12'); await rev(() => page.click('#sk-ok'));
  chk('it becomes the first body', near(await vol(), 60 * 40 * 12), { v: await vol(), out: (await L()).last });
  await page.keyboard.press('f'); await page.waitForTimeout(600);

  await pick('face', [15, 20, 12]);
  await page.locator('#props button', { hasText: /^Sketch$/ }).click(); await quiet(); await still();
  await tool('Circle'); await click([30, 20]); await click([39, 20]); await tool('Dimension'); await click([30, 29]); await type('16');
  await page.locator('#skp [data-mk="remove"]').click(); await page.check('#sk-thru'); await rev(() => page.click('#sk-ok'));
  const V1 = (2400 - Math.PI * 64) * 12;
  chk('a circle on the top face is cut through', near(await vol(), V1), { v: await vol(), V1, out: (await L()).last.out.slice(-300) });

  await page.waitForTimeout(500); await pick('edge', [60, 25, 12]);
  const h = (await G()).handles.find(x => x.label === 'Fillet');
  chk('the edge offers a fillet handle', !!h);
  await page.mouse.click((h.p[0] + h.q[0]) / 2, (h.p[1] + h.q[1]) / 2); await page.fill('#skdim input', '4'); await rev(() => page.press('#skdim input', 'Enter'));
  const V2 = V1 - (1 - Math.PI / 4) * 16 * 40;
  chk('a 4 mm fillet rounds it', near(await vol(), V2), { v: await vol(), V2 });

  const sk = (await L()).doc.nodes.find(n => n.op === 'sketch').id, row = id => page.locator(`#feats .feat[data-n="${id}"]`);
  await row(sk).hover(); await row(sk).locator('[data-t="sk"]').click(); await quiet(); await still();
  const lab = await page.locator('#over .skt', { hasText: /^60$/ }).first().boundingBox();
  await page.mouse.click(lab.x + lab.width / 2, lab.y + lab.height / 2); await type('70'); await rev(() => page.click('#sk-ok'));
  chk('widening the first sketch carries through the hole and the fillet', near(await vol(), V2 + 10 * 40 * 12), { v: await vol(), want: V2 + 4800, out: (await L()).last.out.slice(-400) });
  await page.waitForTimeout(500);

  await page.click('#b-ai'); await pick('face', [8, 8, 12]);
  await page.fill('#ai-in', 'put an M4 counterbored hole in each corner of this face, 7 mm in'); await page.press('#ai-in', 'Enter');
  const w = await agent.tool('copilot_wait', { design, seconds: 20 }), f = JSON.parse(w.text.slice(w.text.indexOf('context ') + 8)).selection[0], b = f.local_bounds;
  const base = +f.selector.split(' ')[1], holes = [b.x[0] + 7, b.x[1] - 7].flatMap(x => [b.y[0] + 7, b.y[1] - 7].map(y => `(counterbore M4 ${x} ${y})`));
  const done = await agent.tool('apply', { design, edits: [`(node 20 (holes ${base} ${f.selector} through ${holes.join(' ')}) (intent remove any any 1 5))`] });
  await agent.tool('copilot_reply', { text: 'Four M4 counterbored holes, 7 mm in from the sides of [n' + f.name.slice(1) + '], as [node 20].' });
  await until(() => window.bcv.live().doc.parts[0] === 20 && !window.bcv.live().busy && window.bcv.ai().info().turns[0].state === 'done', null, 'assistant edit');
  chk('the assistant adds four holes on request', done.ok && /through_holes=5/.test(done.text), { out: done.text.slice(-300) });
  const lit = await page.evaluate(() => window.bcv.ai().info().lit);
  chk('only the faces it changed are lit', lit.includes(f.name) && lit.every(n => n === f.name || /^n20\./.test(n) || /\.bottom$/.test(n)), { lit });
  await shot('workflow-1-assistant', 'the part after sketch, cut, fillet, edit and the assistant’s holes');
  await page.click('#b-ai'); await page.keyboard.press('Escape');

  await page.click('[data-sm="part"]'); await page.mouse.click(...await at([15, 20, 12])); await idle();
  await until(() => window.bcv.live().checks && window.bcv.live().checks.node === 20, null, 'checks');
  await page.click('#ribbon .tabs button:text-is("Inspect")'); await page.click('[data-cmd="checks"]');
  const c = await page.locator('#checks').innerText();
  chk('the finished part passes its validity and milling checks', /Valid closed solid/.test(c) && /Can be milled/.test(c) && !/not-analyzed|node \d/.test(c) && !/\bFAIL\b/.test(c), { c });
  await page.keyboard.press('0'); await page.waitForTimeout(700);
  await shot('workflow-2-finished', 'the finished part');
  const whole = cat(design), n = (await L()).doc.history.cur;
  for (let k = 0; k < n; k++) await rev(() => page.click('#b-undo'));
  chk('undo walks all the way back to the empty file', /^\(bendcad 1\)\s*$/.test(cat(design)));
  for (let k = 0; k < n; k++) await rev(() => page.click('#b-redo'));
  chk('and redo returns the finished part byte for byte', cat(design) === whole);
  rep.timings.empty_to_finished_s = +((Date.now() - t0) / 1000).toFixed(1);
});
