import fs from 'node:fs';
import path from 'node:path';
import { journey } from './lib.mjs';

await journey('desk', 8818, [], async ({ dir, page, chk, shot, L, idle, until, live }) => {
  const near = (a, b, t = 1e-3) => Math.abs(a - b) < t, mid = v => (v[0] + v[1]) / 2;
  const open = () => page.waitForFunction(() => document.body.dataset.ready === '1' && window.bcv && window.bcv.live().doc);
  const at = async p => (await page.evaluate(q => window.bcv.screenOf([q]), p))[0];
  const pick = async (m, p) => { if (m) await page.click(`[data-sm="${m}"]`); await page.mouse.click(...await at(p)); await page.waitForTimeout(90); };
  const rev = async f => { const r = (await L()).doc.rev; await f(); await until(x => document.body.dataset.rev !== x && !window.bcv.live().busy, r, 'commit'); };
  const tab = t => page.click(`#ribbon .tabs button:text-is("${t}")`), cmd = k => page.click(`[data-cmd="${k}"]`), row = n => page.locator('#tree .row', { hasText: n });
  const last = async () => { const d = (await L()).doc; return d.nodes[d.nodes.length - 1]; }, vol = async id => mid((await L()).doc.nodes.find(n => n.id === id).volume);
  const dlg = async () => (await page.locator('#dlg').innerText()).replace(/\s+/g, ' ');

  await page.goto(live.url); await page.waitForSelector('.card.new');
  await page.click('.card.new'); await page.waitForURL(/[?&]d=/); await open();
  await page.click('#name'); await page.locator('#ctx button', { hasText: 'Rename' }).click(); await page.fill('#modal input', 'Hinge'); await page.click('#modal .go'); await page.waitForFunction(() => /Hinge/.test(document.querySelector('#name').innerText)); await open();
  chk('New design makes a file in the library, opens it, and it can be named', fs.existsSync(path.join(dir, 'Hinge.bcd')) && /Hinge/.test(await page.locator('#name').innerText()));
  chk('an empty design offers the first steps', await page.locator('#empty button').count() === 4);

  await page.click('[data-e="box"]');
  await page.locator('#dlg input[data-f]').first().waitFor();
  const f = await page.locator('#dlg input[data-f]').evaluateAll(x => x.map(i => i.dataset.f));
  await page.fill(`#dlg [data-f="${f[0]}"]`, '80'); await page.fill(`#dlg [data-f="${f[1]}"]`, '2 in'); await page.fill(`#dlg [data-f="${f[2]}"]`, '10');
  await page.waitForFunction(() => /40,640/.test(document.querySelector('.fnote').textContent));
  chk('the form shows the kernel volume before anything is changed, and takes inches', (await L()).doc.nodes.length === 0 && await page.evaluate(() => window.bcv.preview()) === 1, { t: await dlg() });
  await shot('desk-preview', 'a box being entered: the live result, before OK');
  await rev(() => page.click('[data-do="ok"]'));
  chk('OK commits exactly that box', near(await vol(1), 80 * 50.8 * 10), { v: await vol(1) });

  await page.click('#b-param'); await page.fill('#modal input >> nth=0', 'Bore'); await page.fill('#modal input >> nth=1', '12'); await rev(() => page.click('#modal .go'));
  chk('a parameter is added by name', (await L()).doc.params.map(p => `${p.name}=${p.value}`).join() === 'Bore=12');
  await page.keyboard.press('Escape'); await pick('face', [40, 25, 10]); await cmd('form:Hole');
  await page.fill('#dlg [data-f="X"]', '40'); await page.fill('#dlg [data-f="Y"]', '25.4'); await page.fill('#dlg [data-f="Diameter"]', 'Bore');
  await page.waitForFunction(() => document.body.dataset.preview === '1' && document.querySelector('.fnote.ok'));
  await rev(() => page.click('[data-do="ok"]'));
  const holed = 40640 - Math.PI * 360;
  chk('a hole sized by the parameter is cut', near(await vol((await last()).id), holed), { v: await vol((await last()).id), holed });

  await page.keyboard.press('Escape'); await pick('edge', [80, 25, 10]); await page.keyboard.press('Shift+F');
  await page.fill('#dlg [data-f="Radius"]', '30'); await page.waitForSelector('#dlg .fnote.bad [data-do="most"]');
  const why = await page.locator('#dlg .fnote').innerText();
  chk('a fillet that cannot fit is explained in plain words with the largest that does', /10/.test(why) && !/blend-wider|node \d/.test(why.split('\n')[0]), { why });
  await shot('desk-too-large', 'a 30 mm fillet on a 10 mm plate: why, and the largest that fits');
  await page.click('#dlg [data-do="most"]'); await page.waitForSelector('#dlg .fnote.ok'); await page.fill('#dlg [data-f="Radius"]', '4'); await page.waitForFunction(() => document.querySelector('.fnote.ok') && document.body.dataset.preview === '1');
  await rev(() => page.keyboard.press('Enter'));
  const plate = (await last()).id; const pv = holed - (1 - Math.PI / 4) * 16 * 50.8;
  chk('Enter commits the fillet', near(await vol(plate), pv), { v: await vol(plate), pv });

  await page.keyboard.press('Escape'); await page.click('[data-sm="part"]');
  await cmd('primitive'); await page.locator('#ctx button', { hasText: 'Cylinder' }).click();
  await page.fill('#dlg [data-f="Diameter"]', '11.8'); await page.fill('#dlg [data-f="Height"]', '30'); await rev(() => page.click('[data-do="ok"]'));
  const pin = (await last()).id;
  await page.keyboard.press('Escape'); await row('Cylinder').click(); await page.keyboard.press('F2'); await page.fill('#modal input', 'Hinge pin'); await rev(() => page.click('#modal .go'));
  chk('a body is renamed everywhere', await row('Hinge pin').count() === 1);

  await tab('Assembly'); await page.keyboard.press('Escape'); await cmd('align');
  const side = [5.9 * Math.cos(-1.1), 5.9 * Math.sin(-1.1), 24], bore = [40 - 6 * 0.673, 25.4 + 6 * 0.74, 7];
  await pick(null, side); await pick(null, bore); await page.waitForSelector('#dlg [data-ok]:not([disabled])');
  await rev(() => page.click('#dlg [data-ok]'));
  let d = (await L()).doc, q = d.nodes.find(n => n.id === d.parts.find(p => p !== plate)), bb = q.bbox;
  chk('Align puts the pin on the axis of the bore, centred in it', near((bb[0] + bb[1]) / 2, 40) && near((bb[2] + bb[3]) / 2, 25.4) && near((bb[4] + bb[5]) / 2, 5), { bb });
  await tab('Inspect'); await cmd('clash'); await page.waitForSelector('#dlg .fnote.ok, #dlg .fnote.bad');
  chk('the interference check clears the pin in its bore', /No overlaps/.test(await dlg()), { t: await dlg() });
  await page.keyboard.press('Escape'); await cmd('measure'); await page.click('#dlg [data-mm="part"]');
  await row('Hinge pin').click(); await row('Box').click(); await page.waitForFunction(() => /Clearance/.test(document.querySelector('#dlg').textContent));
  chk('Measure gives the certified gap between the two bodies', /Clearance 0\.1 mm CERTIFIED/i.test(await dlg()), { t: await dlg() });
  await page.keyboard.press('Escape');

  await row('Box').click(); await tab('Model'); await cmd('material'); await page.click('#modal [data-g="AL2618-T61"]'); await rev(() => page.click('#modal .go'));
  await tab('Inspect'); await row('Box').click(); await cmd('mass'); await page.waitForFunction(() => /Mass [\d.]+ g/.test(document.querySelector('#dlg').innerText.replace(/\s+/g, ' ')));
  const g = +(await dlg()).match(/Mass ([\d.]+) g/)[1];
  chk('mass follows from the chosen alloy', near(g, pv * 2.768e-3, 0.02), { g, want: pv * 2.768e-3 });
  await page.keyboard.press('Escape');

  await tab('Simulate'); await cmd('load'); await pick(null, [80, 25, 5]); await pick(null, [20, 0, 5]);
  await page.fill('#st-f', '500'); await page.click('#dlg [data-ok]');
  await page.waitForFunction(() => /Peak stress|bad/.test(document.querySelector('#dlg').innerHTML) && !document.querySelector('#dlg .fnote.wait'), null, { timeout: 60000 });
  const s = await dlg();
  chk('a static load is solved with its error bound, deflection and safety', /Peak stress [\d.e-]+ ± [\d.e-]+ MPa/.test(s) && /Deflection/.test(s) && /Safety on yield/.test(s), { s });
  const F = await page.evaluate(() => { const l = document.querySelector('.leg'); return l && [...l.querySelectorAll('li')].map(x => x.textContent); });
  chk('the stress is drawn on the part with a scale', F && F.length === 5 && /MPa/.test(F[0]) && F[4] === '0 MPa', { F });
  const peak = +s.match(/Peak stress ([\d.e-]+)/)[1], drawn = +F[0].match(/[\d.e+-]+/)[0];
  chk('the top of the colour scale agrees with the reported peak', Math.abs(drawn / peak - 1) < 0.15, { peak, drawn });
  await shot('desk-stress', 'stress over the plate from a 500 N side load, shape magnified');
  await page.click('#dlg [data-plot="move"]'); await page.mouse.move(...await at([40, 10, 10]));
  chk('the deflection can be read at the pointer', await page.locator('.leg li').first().innerText().then(t => / mm$/.test(t)) && await page.locator('#over .gzh').count() >= 2);
  await page.keyboard.press('Escape');

  await cmd('modes'); await pick(null, [80, 25, 5]); await page.click('#dlg [data-ok]');
  await page.waitForSelector('#dlg [data-mode="1"]', { timeout: 60000 }); await page.click('#dlg [data-mode="1"]');
  chk('vibration modes are listed in Hz and their shapes shown moving', /Mode 1 [\d.]+ ± [\d.]+ Hz/.test(await dlg()) && await page.isChecked('#st-play'), { t: await dlg() });
  await page.uncheck('#st-play'); await shot('desk-mode', 'the second vibration mode of the plate, held at one end');
  await page.keyboard.press('Escape');

  await page.keyboard.press('Control+k'); await page.keyboard.type('chamf');
  chk('Search finds a command from a few letters', /^Chamfer/.test(await page.locator('#pal-list button').first().innerText()));
  await page.keyboard.press('Escape');

  await row('Box').click(); await page.click('#b-unit');
  const inch = [await page.inputValue('#live input[data-p="Bore"]'), await page.locator('#props').innerText()];
  chk('sizes switch to inches', inch[0] === '0.472441' && /in³/.test(inch[1]), { inch });
  await page.click('#b-unit');

  await tab('Output'); await row('Box').click();
  await cmd('xdxf'); await page.waitForSelector('.drw svg path', { state: 'attached' });
  const words = () => page.locator('.drw svg text').evaluateAll(t => t.map(x => x.textContent)), sheet = await words();
  chk('the drawing is a full sheet: three views, a pictorial view, sizes and a hole table', ['FRONT', 'TOP', 'LEFT', '80', '50.8', '10', 'HOLES AND DIAMETERS', 'AL2618-T61'].every(w => sheet.includes(w)) && sheet.some(w => /^ISOMETRIC/.test(w)) && sheet.some(w => /^Ø12 THRU/.test(w)), { sheet });
  const seen = await page.locator('.drw svg').boundingBox();
  chk('the sheet is shown at a readable size', seen.width > 600 && Math.abs(seen.width / seen.height - 297 / 210) < 0.02 && await page.locator('.drw svg text').first().evaluate(t => getComputedStyle(t).stroke === 'none'), { seen });
  await page.fill('#modal [data-k="number"]', 'BC-7'); await page.selectOption('#modal [data-k="third"]', 'true');
  chk('the title block follows what is typed', (await words()).includes('BC-7'));
  await shot('desk-drawing', 'the sheet in third angle'); await page.selectOption('#modal [data-k="third"]', 'false');
  const [pdf] = await Promise.all([page.waitForEvent('download'), page.click('#modal .go')]), pb = fs.readFileSync(await pdf.path(), 'latin1');
  chk('it saves as a PDF that holds the views and the title block', /\.pdf$/.test(pdf.suggestedFilename()) && pb.startsWith('%PDF-1.4') && pb.includes('(BC-7) Tj') && pb.trimEnd().endsWith('%%EOF') && +pb.match(/startxref\n(\d+)/)[1] === pb.indexOf('xref\n0 '), { name: pdf.suggestedFilename() });
  await cmd('xdxf'); await page.waitForSelector('.drw svg path', { state: 'attached' });
  const [dx] = await Promise.all([page.waitForEvent('download'), page.click('#modal [data-dxf]')]);
  chk('the views save as DXF', /\.dxf$/.test(dx.suggestedFilename()) && /ENTITIES/.test(fs.readFileSync(await dx.path(), 'utf8')));
  await page.keyboard.press('Escape'); await page.keyboard.press('Control+e'); await page.waitForSelector('.fmts');
  const [st] = await Promise.all([page.waitForEvent('download'), page.click('#modal .go')]);
  chk('Export writes a STEP file', /\.ste?p$/.test(st.suggestedFilename()) && /^ISO-10303-21/.test(fs.readFileSync(await st.path(), 'utf8')));
  await until(() => document.body.dataset.thumb === window.bcv.live().doc.rev, null, 'thumbnail');

  await page.goto(live.url); await page.waitForSelector('.card img');
  chk('the library shows the design with its picture', /Hinge/.test(await page.locator('.card', { has: page.locator('img') }).innerText()));
  await page.locator('.card', { has: page.locator('img') }).click(); await page.waitForURL(/[?&]d=/); await open();
  chk('it opens again as it was left', await row('Hinge pin').count() === 1 && (await L()).doc.parts.length === 2);
}, true);
