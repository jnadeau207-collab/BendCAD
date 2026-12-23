import { journey } from './lib.mjs';

await journey('curves', 8824, [], async ({ page, chk, shot, L, idle, live }) => {
  const post = async (u, o) => (await fetch(live.url.replace(/\/$/, '') + u, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(o) })).json();
  const wait = ms => page.waitForTimeout(ms), near = (a, b, t = 1e-3) => Math.abs(a - b) < t;
  const open = async name => { const o = await post('/api/files/new', { name }); await page.goto(`${live.url}?d=${encodeURIComponent(o.path)}`); await page.waitForFunction(() => document.body.dataset.ready && window.bcv && window.bcv.live().doc); await wait(300); };
  const I = () => page.evaluate(() => { const i = window.bcv.wb().sk.info(); return i && { dof: i.dof, red: i.red, bad: i.bad, open: i.open.length, m: i.m, text: i.text }; });
  const quiet = async () => { await wait(60); await page.waitForFunction(() => { const i = window.bcv.wb().sk.info(); return !i || !i.busy; }); };
  const scr = p => page.evaluate(q => window.bcv.wb().sk.screen(q), p);
  const click = async p => { const s = await scr(p); await page.mouse.move(s[0], s[1], { steps: 2 }); await page.mouse.click(...s); await quiet(); };
  const drag = async (a, b) => { const s = await scr(a), t = await scr(b); await page.mouse.move(...s); await page.mouse.down(); await page.mouse.move(...t, { steps: 6 }); await page.mouse.up(); await quiet(); };
  const tool = k => page.click(`#skbar [data-tool="${k}"]`), type = async v => { await page.fill('#skdim input', v); await page.press('#skdim input', 'Enter'); await quiet(); };
  const start = async () => { await page.keyboard.press('Shift+S'); await wait(120); await page.click('#ctx button:has-text("Top plane, XY")'); await wait(650); await quiet(); };
  const finish = async mk => { if (mk) await page.click(`#skp [data-mk="${mk}"]`); await page.click('#sk-ok'); await wait(200); await idle(); await wait(200); };
  const vol = async () => { const d = (await L()).doc, v = d.nodes[d.nodes.length - 1].volume; return v && (v[0] + v[1]) / 2; };

  await open('Ellipse');
  await start(); await tool('ellipse'); await click([0, 0]); await click([20, 0]); await click([4, 11]);
  let i = await I(); const e = i.m.crv.find(c => c.t === 'ell');
  chk('three clicks make an ellipse with its two axes', e && near(i.m.pts[e.a][0], 20) && near(i.m.pts[e.b][1], 11) && !i.red.length && !i.bad.length, { i });
  await tool('dim'); await click([10, 0]); await type('24'); i = await I();
  await click([0, 5]); await type('9'); i = await I();
  chk('each half axis takes a size', near(Math.hypot(i.m.pts[e.a][0] - i.m.pts[e.o][0], i.m.pts[e.a][1] - i.m.pts[e.o][1]), 24) && !i.bad.length, { dof: i.dof });
  await shot('curves-ellipse', 'an ellipse with both half axes sized'); await finish('create');
  const ve = await vol(); chk('it extrudes to the area of that ellipse', near(ve, Math.PI * 24 * 9 * 5, 0.5), { ve });

  await open('Spline');
  await start(); await tool('spline');
  const ring = [[20, 0], [9, 13], [-14, 10], [-19, -4], [-6, -9], [8, -15]];
  for (const p of ring) await click(p);
  await click(ring[0]);
  i = await I(); let s = i.m.crv.find(c => c.t === 'spl');
  chk('clicking the first point again closes the spline', s && s.a === s.b && s.via.length === 5 && i.open === 0, { s, text: i.text });
  await shot('curves-spline', 'a closed spline through six points'); await finish('create');
  const v0 = await vol(); chk('it becomes a body', v0 > 1000 && (await L()).last.ok, { v0, last: (await L()).last });
  await page.keyboard.press('f'); await wait(400); await shot('curves-body', 'the spline body in the studio');
  await page.keyboard.press('Escape'); await page.dblclick('#feats .feat[data-n="1"]'); await wait(700); await quiet(); i = await I(); s = i.m.crv.find(c => c.t === 'spl');
  chk('reopened, it is still one spline with its points', s && s.via.length === 5 && Object.keys(i.m.pts).length === 6, { s });
  await tool('select'); await drag(i.m.pts[s.via[1]], [-20, 18]); i = await I();
  chk('dragging a point reshapes it', near(i.m.pts[s.via[1]][0], -20, 0.3) && !i.bad.length, { p: i.m.pts[s.via[1]] });
  await finish(); const v1 = await vol(); chk('the body follows', v1 > v0 * 1.05, { v0, v1 });

  await open('Mixed curve');
  await start(); await tool('line'); await click([-15, 6]); await click([-15, -8]); await click([15, -8]); await click([15, 6]); await page.keyboard.press('Enter');
  await tool('spline'); await click([15, 6]); await click([6, 11]); await click([-5, 7]); await click([-15, 6]); i = await I();
  chk('a spline joins lines into one closed outline', i.open === 0 && i.m.crv.length === 4 && i.m.crv.some(c => c.t === 'spl' && c.via.length === 2), { open: i.open, crv: i.m.crv });
  await finish('create'); const vm = await vol(); chk('the mixed outline becomes a body', vm > 30 * 14 * 5 && vm < 30 * 20 * 5, { vm });

  await open('Open spline');
  await start(); await tool('spline'); await click([0, 0]); await click([10, 6]); await click([22, 2]); await page.keyboard.press('Enter'); i = await I();
  chk('Enter ends an open spline, ready to sweep along', i.m.crv.length === 1 && i.open === 2 && /One open path/.test(await page.locator('#skp .skst').innerText()), { i });
  await page.keyboard.press('Control+z'); await quiet(); chk('undo removes it whole', (await I()).m.crv.length === 0);
}, true);
