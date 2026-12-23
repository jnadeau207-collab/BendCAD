import { journey, cat } from './lib.mjs';

const EDITS = ['(param W 40)', '(node 1 (box W 30 8) (intent create any 0 1 0))',
  '(node 2 (holes 1 (face 1 0 top) through (hole 20 15 5)) (intent remove any any 1 1))',
  '(node 3 (fillet 2 (edge 2 n1.c0.top n1.c0.wall.0.0) 2) (intent remove any any 1 1))',
  '(material 3 6061-T6 2700 23.6e-6 68900 0.33)'];
await journey('tree', 8813, EDITS, async ({ page, chk, shot, rep, L, idle, until, design }) => {
  await idle();
  const vol = async (n = null) => { const d = (await L()).doc, v = d.nodes.find(x => x.id === (n ?? d.parts[0])).volume; return (v[0] + v[1]) / 2; };
  const near = (a, b, t = 1e-6) => Math.abs(a - b) < t;
  const hole = Math.PI * 25 * 8, fil = (r, w) => (1 - Math.PI / 4) * r * r * w;
  const settled = () => page.waitForTimeout(30).then(idle);
  const edited = async f => { const r = (await L()).doc.rev; await f(); await until(x => document.body.dataset.rev !== x && !window.bcv.live().busy, r, 'edit commits'); };
  const row = id => page.locator(`#feats .feat[data-n="${id}"]`);
  const tool = async (id, t) => { await row(id).hover(); await row(id).locator(`[data-t="${t}"]`).click(); };
  const drag = async after => {
    const b = await page.locator('#rollbar').boundingBox(), r = await row(after).boundingBox();
    await page.mouse.move(b.x + 40, b.y + b.height / 2); await page.mouse.down();
    await page.mouse.move(b.x + 40, r.y + r.height - 3, { steps: 4 }); await page.mouse.up(); await page.waitForTimeout(80); await idle();
  };
  const file0 = cat(design);
  chk('the tree names every feature in plain words', await page.locator('#feats .feat').count() === 3 && (await page.locator('#feats .feat .op').allTextContents()).join() === 'Box 1,Hole 2,Fillet 3');

  await drag(1);
  let l = await L();
  chk('dragging the rollback bar above the hole shows the plain block', l.roll === 1 && l.doc.parts.join() === '1' && near(await vol(), 9600) && (await page.evaluate(() => window.bcv.parts()[0].tris)) === 12, { roll: l.roll, parts: l.doc.parts });
  await shot('tree-rolled-1', 'rolled back to the block: later features are dimmed');
  await drag(2);
  chk('one step further shows the block with its hole', (await L()).doc.parts.join() === '2' && near(await vol(), 9600 - hole));
  chk('rolling back never edits the design', cat(design) === file0);

  await page.click('[data-sm="edge"]');
  const at = async p => (await page.evaluate(q => window.bcv.screenOf([q]), p))[0];
  await page.mouse.click(...await at([40, 15, 8]));
  await page.locator('#props button', { hasText: 'Chamfer' }).click();
  await page.fill('#fform [data-f="Setback"]', '1.5');
  await edited(() => page.click('#fform [data-do="ok"]'));
  l = await L();
  chk('a chamfer added while rolled back goes into the middle of the tree', l.last.ok && l.doc.nodes.map(n => n.id).join() === '1,2,4,3' && l.doc.parts.join() === '4' && l.doc.nodes[3].base.join() === '4', { out: l.last.out.slice(0, 500), order: l.doc.nodes.map(n => n.text) });
  await drag(3);
  l = await L();
  const v4 = 9600 - hole - 1.125 * 30, v3 = await vol();
  chk('rolled forward, the fillet sits on the chamfered body and the material still applies', l.roll === null && l.doc.parts.join() === '3' && v3 < v4 && v3 > v4 - fil(2, 40) - 0.01 && /\(material 3 /.test(cat(design)), { v3, v4 });
  await shot('tree-inserted', 'the chamfer inserted before the fillet; every later feature rebuilt on it');

  await tool(2, 'edit');
  const r0 = await page.inputValue('#fedit [data-f="Diameter"]');
  await page.fill('#fedit [data-f="Diameter"]', '14');
  await edited(() => page.press('#fedit [data-f="Diameter"]', 'Enter'));
  chk('editing the early hole in place updates everything downstream', r0 === '10' && near(v3 - await vol(), Math.PI * 24 * 8, 1e-4), { r0, dv: v3 - await vol() });

  const before = cat(design);
  await tool(1, 'edit');
  await page.fill('#fedit [data-f="Height Z"]', '1');
  await page.click('#fedit [data-do="ok"]'); await settled();
  await until(() => window.bcv.live().last && !window.bcv.live().last.ok, null, 'refusal');
  const bad = await page.locator('#feats .feat.bad').evaluateAll(x => x.map(e => [e.dataset.n, e.title]));
  chk('an early edit that breaks later features is refused, with the reason on each broken feature', cat(design) === before && bad.length >= 1 && bad.every(b => b[1].length > 5) && (await page.locator('#live .kmsg.bad p i').first().innerText()).length > 5, { bad });
  await shot('tree-refused', 'a block too thin for its chamfer: the broken features are marked and explained; nothing changed');
  await page.click('#fedit [data-do="no"]');

  const v1 = await vol();
  await edited(() => tool(4, 'supp'));
  l = await L();
  chk('suppressing the chamfer gives its material back and keeps it in the tree', l.last.ok && await vol() > v1 + 30 && await row(4).evaluate(e => e.classList.contains('off')) && /suppressed 2 \(chamfer/.test(cat(design)), { out: l.last.out.slice(0, 400), file: cat(design) });
  await tool(4, 'edit');
  await page.fill('#fedit [data-f="Setback"]', '1');
  await edited(() => page.press('#fedit [data-f="Setback"]', 'Enter'));
  await edited(() => tool(4, 'supp'));
  chk('switched on again it has the value edited while it was off', near(await vol(), v1 + (1.125 - 0.5) * 30, 0.6) && /\(chamfer 2 \(edge 2 .*\) 1\) \(intent remove/.test(cat(design)), { v: await vol(), v1, file: cat(design) });
  await edited(() => tool(4, 'del'));
  l = await L();
  chk('deleting a middle feature joins its neighbours', l.last.ok && l.doc.nodes.map(n => n.id).join() === '1,2,3' && l.doc.nodes[2].base.join() === '2', { file: cat(design) });

  await page.keyboard.press('Escape');
  await page.click('[data-cmd="primitive"]'); await page.locator('#ctx button', { hasText: 'Cylinder' }).click();
  await page.fill('#fform [data-f="Diameter"]', 'W / 5');
  await edited(() => page.click('#fform [data-do="ok"]'));
  l = await L();
  chk('a new body can be added from the menu, sized by an expression', l.last.ok && l.doc.parts.length === 2 && near(await vol(4), Math.PI * 16 * 20), { file: cat(design) });
  let n = 0;
  while (await page.locator('#b-undo').isEnabled() && n++ < 20) await edited(() => page.click('#b-undo'));
  chk('undo takes it all back, byte for byte', cat(design) === file0, { n });
});
