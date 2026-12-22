import { journey, sh, cat, wait, BIN } from './lib.mjs';
import { workspace } from '../../tools/workspace/client.mjs';

const EDITS = ['(param D 10 10 10.015)', '(param T 8.0)', '(node 1 (box 40 30 T) (intent create any 0 1 0))',
  '(node 2 (holes 1 (face 1 0 top) through (hole 20 15 (/ D 2))) (intent remove any any 1 1))'];
await journey('shared', 8811, EDITS, async ({ page, chk, shot, rep, L, idle, until, design, agent, live }) => {
  const box = () => page.evaluate(() => { const p = window.bcv.parts()[0]; return { lo: p.lo, hi: p.hi, volume: p.volume, tris: p.tris }; });
  const set = async (k, v) => { await page.fill(`#live input[data-p="${k}"]`, v); await page.press(`#live input[data-p="${k}"]`, 'Enter'); };
  const val = async k => (await L()).doc.params.find(p => p.name === k).value;
  await idle();
  const file0 = cat(design), mesh0 = await box(), rev0 = (await L()).doc.rev;
  const id = await workspace(BIN).id();
  const kernels = () => sh('pgrep', '-c', '-f', `^${BIN} serve`).trim();
  chk('face metadata comes with the document: durable name, kind, loops and frame', (await L()).doc.faces[2].some(f => f.name === 'n1.c0.top' && f.kind === 'plane' && f.loops === 2 && f.frame.o[2] === 8 && f.frame.n[2] === 1) && (await L()).doc.faces[2].some(f => f.kind === 'cylinder' && f.radius[0] === 5), { faces: (await L()).doc.faces });
  chk('undo has nothing to undo on a fresh design', await page.locator('#b-undo').isDisabled());

  const t0 = Date.now();
  const r1 = await agent.tool('apply', { design, edits: ['(param T 12.0)'] });
  await until(() => Math.abs(window.bcv.parts()[0].hi[2] - 12) < 1e-6 && !window.bcv.live().busy, null, 'the agent edit reaches the open viewer');
  rep.timings.agent_edit_to_view_ms = Date.now() - t0;
  chk('an agent edit over MCP appears in the open viewer without a reload', r1.ok && await val('T') === '12.0' || await val('T') === '12', { out: r1.text.slice(-200) });
  chk('the viewer says who made the change', (await L()).from === 'agent');
  chk('viewer and MCP share one kernel daemon', kernels() === '1', { host: id, kernels: kernels() });

  await set('D', '14');
  await until(() => window.bcv.live().doc.params[0].value === '14' && !window.bcv.live().busy, null, 'the person edit commits');
  const seen = await agent.tool('show', { design });
  chk('the person edit is what the agent reads next', /\(param \d+ D 14 /.test(seen.text) && /\(param \d+ T 12/.test(seen.text), { text: seen.text });
  await shot('shared-edited', 'an agent set T over MCP and a person set D in the viewer; both are in the document');

  const N = 8, vals = Array.from({ length: N }, (_, k) => 12.5 + k / 2);
  const races = await Promise.all([
    ...vals.map(v => agent.tool('apply', { design, edits: [`(param A${Math.round(v * 10)} ${v})`] })),
    (async () => { const out = []; for (const v of [15, 16, 17]) out.push(await page.evaluate(async x => { const r = await (await fetch('/api/edit', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ edit: `(param P${x} ${x})` }) })).json(); return r.ok; }, v)); return out; })()
  ]);
  const after = cat(design);
  chk('concurrent edits from the agent and the viewer all land, none lost', races.slice(0, N).every(r => r.ok) && races[N].every(Boolean) && vals.every(v => after.includes(` A${Math.round(v * 10)} `)) && [15, 16, 17].every(v => after.includes(` P${v} `)), { after });
  const stale = await page.evaluate(async rev => (await (await fetch('/api/edit', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ edit: '(param T 3.0)', base: rev }) })).json()), rev0);
  chk('an edit based on an outdated document is rejected and changes nothing', stale.ok === false && stale.conflict && cat(design) === after, { out: stale.out });

  sh('sed', '-i', 's/ T 12\\(\\.0\\)\\? / T 9.0 /', design);
  await until(() => Math.abs(window.bcv.parts()[0].hi[2] - 9) < 1e-6 && !window.bcv.live().busy, null, 'an edit of the file on disk reaches the viewer');
  chk('an edit of the file by another program is followed too', (await L()).from === 'file', { from: (await L()).from, file: cat(design) });

  const states = [cat(design)];
  let n = 0;
  while (await page.locator('#b-undo').isEnabled() && n < 30) {
    const r = (await L()).doc.rev;
    if (n % 2) await page.click('#b-undo'); else { await page.mouse.click(900, 960); await page.keyboard.press('Control+z'); }
    if (!await until(x => window.bcv.live().doc.rev !== x && !window.bcv.live().busy, r, 'undo step')) break;
    states.push(cat(design)); n++;
  }
  chk('undo walks back through every author to the first state, byte for byte', n === 14 && cat(design) === file0, { steps: n });
  chk('the mesh is back to the original too', JSON.stringify(await box()) === JSON.stringify(mesh0), { mesh0, now: await box() });
  let same = true;
  for (let k = n - 1; k >= 0; k--) {
    const r = (await L()).doc.rev;
    await page.click('#b-redo');
    if (!await until(x => window.bcv.live().doc.rev !== x && !window.bcv.live().busy, r, 'redo step')) break;
    same = same && cat(design) === states[k];
  }
  chk('redo replays every state byte for byte', same && await page.locator('#b-redo').isDisabled());

  sh('kill', String(id.pid));
  await wait(1500);
  const u = await agent.tool('undo', { design });
  chk('history survives a restart of the shared host', u.ok && cat(design) === states[1], { text: u.text });
  await until(() => Math.abs(window.bcv.parts()[0].hi[2] - 12) < 1e-6 && !window.bcv.live().busy, null, 'the viewer reconnects after the restart');
  chk('the open viewer reconnects and follows the agent undo', await val('T') !== '9.0' && await val('T') !== '9');
  const h = await agent.tool('history', { design });
  chk('the history lists each change with its author', ['agent', 'person', 'file'].every(w => h.text.includes(` ${w} | `)), { text: h.text });
  const back = await agent.tool('restore', { design, rev: rev0 });
  chk('a named revision can be restored exactly', back.ok && cat(design) === file0, { text: back.text });
  await until(() => Math.abs(window.bcv.parts()[0].hi[2] - 8) < 1e-6 && !window.bcv.live().busy, null, 'the restored revision shows');
  await shot('shared-restored', 'the first revision restored by the agent, shown live');
  const cross = (await fetch(new URL('/api/edit', live.url), { method: 'POST', headers: { 'content-type': 'text/plain' }, body: '{"edit":"(param T 1.0)"}' })).status;
  chk('a form post from another site cannot edit the design', cross === 415 && cat(design) === file0, { status: cross });
});
