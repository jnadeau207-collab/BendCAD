import { journey } from './lib.mjs';
await journey('turned', 8848, ['(node 9 (sketch (pt a 4 0 fixed) (pt b 10 0 fixed) (pt c 10 3 fixed) (pt o 10 6 fixed) (pt d 10 9 fixed) (pt e 4 9 fixed) (region (path a (line b) (line c) (arc o 3 d ccw) (line e) (line a)))) (intent same 0 0 0 0))', '(node 1 (revolve (sketch 9)) (intent create any any any any))'], async ({ page, chk, shot }) => {
  const at = async p => (await page.evaluate(q => window.bcv.screenOf([q]), p))[0], said = async () => (await page.locator('#props').innerText()).replace(/\s+/g, ' ');
  const pick = async (mode, p) => { await page.keyboard.press('Escape'); await page.click(`[data-sm="${mode}"]`); await page.mouse.click(...await at(p)); await page.waitForTimeout(300); return said(); };
  const near = (t, name, want, tol) => { const m = t.match(new RegExp(name + ' ([\\d.,]+)')); return !!m && Math.abs(+m[1].replace(/,/g, '') - want) < tol; };
  const flat = await pick('face', [7, 0, 0.5]);
  chk('the flat end of a turned part picks as one plane', /Surface plane/.test(flat) && near(flat, 'Area', Math.PI * 84, 0.5), { flat });
  await shot('turned-end', 'the flat end of a turned part, picked as one face');
  const band = await pick('face', [10 * Math.SQRT1_2, 1.5, -10 * Math.SQRT1_2].map((v, i) => i === 2 ? -v : v));
  chk('the straight wall picks as one cylinder', /Surface cylinder/.test(band) && near(band, 'Area', Math.PI * 60, 0.5), { band });
  const bulge = await pick('face', [13 * Math.SQRT1_2, 6, 13 * Math.SQRT1_2]);
  chk('the bulge picks as one torus', /Surface torus/.test(bulge) && near(bulge, 'Area', 2 * Math.PI * (Math.PI * 30 + 18), 3), { bulge });
  await shot('turned-bulge', 'the round bulge of a turned part, picked as one face');
});
