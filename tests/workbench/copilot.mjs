import { journey, cat } from './lib.mjs';

const EDITS = ['(node 1 (box 80 50 10) (intent create any 0 1 0))',
  '(node 2 (chamfer 1 (edge 1 n1.c0.top n1.c0.wall.1.0) 2) (intent remove any any 1 0))'];
await journey('copilot', 8816, EDITS, async ({ page, chk, shot, rep, L, idle, until, design, agent }) => {
  await idle();
  const A = () => page.evaluate(() => window.bcv.ai().info()), file0 = cat(design);
  const vol = async () => { const d = (await L()).doc, v = d.nodes.find(x => x.id === d.parts[0]).volume; return (v[0] + v[1]) / 2; };
  await page.click('#b-ai');
  chk('without an assistant the panel says so', /not connected/.test(await page.locator('#acol h3').innerText()));
  await page.click('[data-sm="face"]');
  await page.mouse.click(...(await page.evaluate(() => window.bcv.screenOf([[30, 20, 10]])))[0]); await page.waitForTimeout(80);
  chk('the selected face is shown as context', /^Top of Box 1$/.test((await page.locator('#acol .ctx').innerText()).trim()));
  await page.fill('#ai-in', 'add 4 M4 counterbored holes on this selected face'); await page.press('#ai-in', 'Enter');
  await until(() => window.bcv.ai().info().turns.length === 1, null, 'request sent');
  chk('a request nobody hears waits and tells how to connect', (await A()).turns[0].state === 'waiting' && await page.locator('#acol .hint').count() === 1);

  const w = await agent.tool('copilot_wait', { design, seconds: 20 }), ctx = JSON.parse(w.text.slice(w.text.indexOf('context ') + 8)), f = ctx.selection[0];
  chk('the assistant gets the words, the face selector, its frame and its extent', /prompt add 4 M4/.test(w.text) && f.selector === '(face 2 n1.c0.top)' && f.surface === 'plane' && Math.abs(f.local_bounds.x[1] - 78) < 1e-3 && ctx.parts[0] === 2 && ctx.checks, { ctx });
  await until(() => window.bcv.ai().info().turns[0].state === 'working' && window.bcv.ai().info().agents > 0, null, 'working');
  const bad = await agent.tool('apply', { design, edits: [`(node 3 (holes 2 ${f.selector} through (counterbore M4 0 0)) (intent add any any 1 any))`] });
  chk('a refused try leaves the design alone and is shown as a step', !bad.ok && cat(design) === file0 && await until(() => window.bcv.ai().info().turns[0].steps.some(s => !s.ok), null, 'refused step'), { bad: bad.text.slice(0, 300) });
  const [x0, x1] = f.local_bounds.x, [y0, y1] = f.local_bounds.y, at = [[x0 + 10, y0 + 10], [x1 - 10, y0 + 10], [x0 + 10, y1 - 10], [x1 - 10, y1 - 10]].map(p => p.map(v => +v.toFixed(3)));
  const v0 = await vol(), t0 = Date.now();
  const ok = await agent.tool('apply', { design, edits: [`(node 3 (holes 2 ${f.selector} through ${at.map(p => `(counterbore M4 ${p[0]} ${p[1]})`).join(' ')}) (intent remove any any 1 4))`] });
  await until(() => window.bcv.live().doc.nodes.length === 3 && !window.bcv.live().busy, null, 'live edit'); rep.timings.agent_edit_to_screen_ms = Date.now() - t0;
  let a = await A();
  chk('its edit appears in the open viewer with the changed faces lit', ok.ok && a.lit.includes('n1.c0.top') && a.lit.some(n => /^n3\./.test(n)) && !a.lit.includes('n1.c0.wall.3.0'), { lit: a.lit, out: ok.text.slice(-300) });
  chk('the selection stays on the face after the edit', /^Top of Box 1$/.test((await page.locator('#acol .ctx').innerText()).trim()));
  const l = await L(), bore = l.doc.faces[3].filter(x => /^n3\.c\d+\.wall/.test(x.name) && x.kind === 'cylinder');
  chk('four counterbored M4 holes are really there', bore.length === 8 && await vol() < v0 && /through_holes=4/.test(ok.text), { bore: bore.map(b => [b.name, b.radius]) });
  await agent.tool('copilot_reply', { text: `Added four M4 counterbored holes 10 mm in from the sides of [n1.c0.top], as [node 3]. One bore is [${bore[0].name}] and the outer edge is [edge 1]. [n9.c0.top] is not there.` });
  await until(() => window.bcv.ai().info().turns[0].state === 'done', null, 'reply');
  await shot('copilot-edit', 'the request, what the assistant did, and the changed faces lit in the part');

  const refs = page.locator('#acol .ref'), sel = () => page.evaluate(() => window.bcv.ents());
  await refs.nth(2).click(); await page.waitForTimeout(100);
  chk('a face named in the answer opens in 3D when clicked', (await sel())[0].name === bore[0].name, { sel: await sel() });
  await refs.nth(3).click(); await page.waitForTimeout(100);
  chk('so does an edge', (await sel())[0].kind === 'edge', { sel: await sel() });
  await refs.nth(1).click(); await refs.nth(4).click(); await page.waitForTimeout(60);
  chk('a name that does not exist is struck out, not guessed', await refs.nth(4).evaluate(e => e.classList.contains('gone')));
  await page.click('#acol [data-in]'); a = await A();
  chk('Inspect lights only what this request made', a.lit.length > 0 && a.lit.every(n => /^n3\./.test(n)), { lit: a.lit });
  await page.click('#acol [data-rv]');
  await until(() => window.bcv.live().doc.nodes.length === 2 && !window.bcv.live().busy && window.bcv.ai().info().turns[0].reverted, null, 'revert');
  chk('one click on Revert puts the file back byte for byte', cat(design) === file0 && !((await A()).lit || []).length);
  await page.click('#b-undo'); await until(() => window.bcv.live().doc.nodes.length === 3 && !window.bcv.live().busy, null, 'undo');
  chk('the revert itself can be undone', /counterbore M4/.test(cat(design)));
  chk('the answer offers Revert again once its change is back', await page.evaluate(() => !!document.querySelector('#acol [data-rv]')));
  await shot('copilot-panel', 'after the revert was undone');
});
