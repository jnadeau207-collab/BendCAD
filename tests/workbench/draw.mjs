import { journey } from './lib.mjs';

await journey('draw', 8820, [], async ({ page, chk, shot, L, idle, live }) => {
  const post = async (u, o) => (await fetch(live.url.replace(/\/$/, '') + u, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(o) })).json();
  const wait = ms => page.waitForTimeout(ms), near = (a, b, t = 1e-3) => Math.abs(a - b) < t;
  const open = async (name, edits = []) => { const o = await post('/api/files/new', { name }); if (edits.length) await post(`/api/edit?d=${encodeURIComponent(o.path)}`, { edit: edits }); await page.goto(`${live.url}?d=${encodeURIComponent(o.path)}`); await page.waitForFunction(() => document.body.dataset.ready === '1'); await wait(500); };
  const I = () => page.evaluate(() => { const i = window.bcv.wb().sk.info(); return i && { dof: i.dof, red: i.red, bad: i.bad, open: i.open.length, m: i.m }; });
  const quiet = async () => { await wait(60); await page.waitForFunction(() => { const i = window.bcv.wb().sk.info(); return !i || !i.busy; }); };
  const click = async p => { const s = await page.evaluate(q => window.bcv.wb().sk.screen(q), p); await page.mouse.move(s[0], s[1], { steps: 2 }); await page.mouse.click(...s); await quiet(); };
  const tool = k => page.click(`#skbar [data-tool="${k}"]`), type = async v => { await page.fill('#skdim input', v); await page.press('#skdim input', 'Enter'); await quiet(); };
  const start = async (pl = 'Top plane, XY') => { await page.keyboard.press('Shift+S'); await wait(120); await page.click(`#ctx button:has-text("${pl}")`); await wait(650); await quiet(); };
  const finish = async mk => { if (mk) await page.click(`#skp [data-mk="${mk}"]`); await page.click('#sk-ok'); await wait(200); await idle(); await wait(200); };
  const vol = async () => { const d = (await L()).doc, v = d.nodes[d.nodes.length - 1].volume; return (v[0] + v[1]) / 2; };

  await open('Hexagon');
  await start(); await tool('poly'); await click([0, 0]); await click([20, 0]); await tool('dim');
  let i = await I(); const c = i.m.crv.find(x => x.t === 'circle'), o = i.m.pts[c.o];
  await click([o[0], o[1] + i.m.vars[c.r]]); await type('36'); await finish('create');
  chk('a hexagon sized by its circle becomes a prism of exactly that size', near(await vol(), 3 * 18 * 18 * Math.sin(Math.PI / 3) * 5), { v: await vol() });
  await page.keyboard.press('Escape'); await page.dblclick('#feats .feat[data-n="1"]'); await wait(700); await quiet(); i = await I();
  chk('reopened, it still has its construction circle and its size', i.dof === 1 && i.m.crv.filter(x => x.k).length === 1 && !i.red.length, { dof: i.dof });
  await page.click('#sk-no');

  await open('Rounded frame', ['(param W 60)']);
  await start(); await tool('rect'); await click([-15, -10]); await click([15, 10]);
  await tool('corner'); await click([-15, -10]); await type('4'); await click([15, 10]); await type('3');
  await tool('offset'); await click([0, -10]); await click([0, -6]); await type('2'); i = await I();
  chk('rounding corners and offsetting the outline adds no freedom and no conflict', i.dof === 4 && !i.red.length && !i.bad.length && i.m.crv.length === 15, { dof: i.dof, red: i.red });
  await tool('dim'); await click([0, 10]); await type('W - 30.5'); i = await I(); chk('a size can be a formula', i.dof === 3 && !i.bad.length, { dof: i.dof });
  await shot('draw-offset', 'a rounded outline with an offset copy, one size a formula'); await finish('create');
  const area = (w, h, a, b) => w * h - (1 - Math.PI / 4) * (a * a + b * b);
  chk('the size drives the straight edge and the frame has the exact area between the outlines', near(await vol(), (area(32.5, 20, 4, 3) - area(28.5, 16, 2, 1)) * 5, 0.01), { v: await vol() });

  await open('Mixed');
  await start(); await tool('slot'); await click([-12, 0]); await click([4, 0]); await click([-4, 4]); i = await I();
  chk('a slot keeps its shape and has four free sizes', i.dof === 4 && !i.red.length, { dof: i.dof });
  await tool('crect'); await click([-4, 14]); await click([4, 19]);
  await page.keyboard.press('x'); await tool('line'); await click([12, -10]); await click([12, 22]); await page.keyboard.press('Enter'); await page.keyboard.press('x');
  await tool('circle'); await click([8, 10]); await click([10, 10]); await tool('select'); await click([10, 10]); await click([12, 0]); await page.click('#skbar [data-x=mirror]'); await quiet();
  i = await I(); const cs = i.m.crv.filter(x => x.t === 'circle').map(x => i.m.pts[x.o]);
  chk('a circle is mirrored about a construction line', cs.length === 2 && near(cs[0][0] + cs[1][0], 24, 0.01) && near(cs[0][1], cs[1][1], 0.01), { cs });
  await shot('draw-mixed', 'slot, rectangle, construction axis and mirrored circles'); await finish('create');
  const d = (await L()).doc; chk('several separate outlines make one feature', d.nodes.length === 2 && (await L()).last.ok, { last: (await L()).last });

  await open('Plate', ['(node 1 (box 60 40 10) (intent create any 0 1 0))']);
  await page.keyboard.press('g'); const [[x, y]] = await page.evaluate(() => window.bcv.screenOf([[30, 20, 10]])); await page.mouse.click(x, y); await wait(150); await page.keyboard.press('Shift+S'); await wait(700); await quiet();
  await tool('project'); await click([30, 0]); i = await I(); chk('an edge of the part is projected into the sketch, fixed in place', i.dof === 0 && i.m.crv.length === 1, { dof: i.dof });
  await tool('trim'); await click([30, 0]); await tool('circle'); await click([30, 20]); await click([36, 20]); await tool('dim'); await click([36, 20]); await type('1/2 in');
  await page.click('#skp [data-mk="remove"]'); await page.check('#sk-thru'); await finish();
  chk('a half-inch circle is cut through the plate', near(await vol(), 24000 - Math.PI * 6.35 ** 2 * 10), { v: await vol() });
  await page.keyboard.press('Escape'); await start('Front plane, XZ'); await tool('rect'); await click([10, 0]); await click([20, 30]); await finish('spin');
  await page.waitForFunction(() => /28,274\.3/.test(document.querySelector('.fnote').textContent)); chk('Revolve shows the exact ring before it is made', true);
  await shot('draw-revolve', 'a rectangle revolved, shown before OK');
  await page.fill('#dlg [data-f="Angle"]', '100'); await page.waitForFunction(() => /7,854 /.test(document.querySelector('.fnote').textContent));
  await page.click('#dlg [data-do=ok]'); await wait(200); await idle(); await wait(200);
  const ring = (await L()).doc.nodes.filter(n => n.op === 'revolve').pop();
  chk('a part turn of any angle stands upright, starting at the sketch', [20 * Math.cos(100 * Math.PI / 180), 20, 0, 20, 0, 30].every((v, k) => near(ring.bbox[k], v)), { bbox: ring.bbox });
  await shot('draw-quarter', 'the 100 degree turn as a body');
}, true);
