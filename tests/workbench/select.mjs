import { journey, wait } from './lib.mjs';

const EDITS = ['(param D 10 10 10.015)', '(node 1 (box 40 30 8) (intent create any 0 1 0))',
  '(node 2 (holes 1 (face 1 0 top) through (hole 20 15 (/ D 2))) (intent remove any any 1 1))',
  '(node 3 (prism 0 12 (region (path 0 0 (line 30 0) (line 30 20) (line 0 10) (line 0 0)))) (intent create any 0 1 0))',
  '(node 4 (move 3 60 0 0 0) (intent same any any 1 0))', '(node 5 (fillet 4 (edge 4 n3.c0.top n3.c0.wall.0.0) 2) (intent remove any any 1 0))'];
await journey('select', 8812, EDITS, async ({ page, chk, shot, rep, L, idle, until }) => {
  await idle();
  const net = [];
  page.on('request', r => { if (/\/api\/mesh\//.test(r.url())) net.push(r.url()); });
  const fine = () => until(() => document.body.dataset.fine === window.bcv.live().doc.rev, null, 'fine meshes');
  await fine();
  const d = (await L()).doc;
  const fit = await page.evaluate(() => {
    const doc = window.bcv.live().doc, out = [];
    for (const p of window.bcv.st.parts) {
      const g = p.mesh.geometry, P = g.attributes.position.array, F = g.attributes.fid.array, fs = doc.faces[p.node];
      const worst = fs.map(() => 0), count = fs.map(() => 0);
      for (let i = 0; i < F.length; i++) {
        const f = fs[F[i]]; if (!f) { out.push({ node: p.node, missing: F[i] }); break; }
        count[F[i]]++;
        const at = f.frame || f.axis; if (!at) continue;
        const w = [0, 1, 2].map(k => P[3 * i + k] - at.o[k]);
        if (f.frame) worst[F[i]] = Math.max(worst[F[i]], Math.abs(w[0] * f.frame.n[0] + w[1] * f.frame.n[1] + w[2] * f.frame.n[2]));
        else if (f.kind === 'cylinder') { const a = f.axis.d, h = w[0] * a[0] + w[1] * a[1] + w[2] * a[2]; worst[F[i]] = Math.max(worst[F[i]], Math.abs(Math.hypot(...w.map((x, k) => x - h * a[k])) - f.radius[0])); }
      }
      out.push({ node: p.node, faces: fs.length, meshed: new Set(F).size, kinds: fs.every((f, i) => p.info.kinds[i] === f.kind), worst: Math.max(...worst), edges: p.info.brep.length, named: p.info.brep.every(b => doc.edges[p.node].some(e => e.id === b.id && e.a === b.a && e.b === b.b)) });
    }
    return out;
  });
  chk('every meshed face lies on the kernel surface its durable name stands for', fit.length === 2 && fit.every(f => f.meshed === f.faces && f.kinds && f.worst < 1e-4), { fit });
  chk('every drawn edge carries a kernel edge selector', fit.every(f => f.edges > 0 && f.named), { fit });

  const at = async p => (await page.evaluate(q => window.bcv.screenOf([q]), p))[0];
  const ents = () => page.evaluate(() => window.bcv.ents());
  const click = async (p, mod) => { const s = await at(p), t = Date.now(); if (mod) await page.keyboard.down('Control'); await page.mouse.click(...s); const e = await ents(); if (mod) await page.keyboard.up('Control'); return { e, ms: Date.now() - t }; };
  const times = [];
  await page.click('[data-sm="face"]');
  let r = await click([5, 5, 8]); times.push(r.ms);
  chk('clicking the top face selects it by its durable name with its frame', r.e.length === 1 && r.e[0].name === 'n1.c0.top' && r.e[0].frame.n[2] === 1, r);
  const pan = (await page.locator('#props').innerText()).replace(/\s+/g, ' ');
  chk('the panel shows the face name, surface, area and normal', /n1\.c0\.top/.test(pan) && /plane/.test(pan) && /1,?12[01]\.\d+ mm²/.test(pan) && /Normal 0, 0, 1/.test(pan), { pan });
  await shot('select-face', 'the top face selected by a click, with its kernel name and frame');
  r = await click([20 - 5 * 0.673, 15 + 5 * 0.74, 6.8]); times.push(r.ms);
  chk('the bore wall is selected through the hole as a 10 mm cylinder', r.e[0] && r.e[0].kind === 'face' && r.e[0].name === 'n2.c0.wall.0.0' && r.e[0].radius[0] === 5, r);
  r = await click([40, 15, 4], true);
  chk('Ctrl-click adds a second face', r.e.length === 2 && r.e[1].name === 'n1.c0.wall.1.0', r);

  await page.click('[data-sm="edge"]');
  r = await click([20, 0, 8]); times.push(r.ms);
  chk('clicking the front top edge gives the kernel edge selector', r.e.length === 1 && r.e[0].sel === '(edge 2 n1.c0.top n1.c0.wall.0.0)' && r.e[0].len === 40 && r.e[0].sense === 'convex' && r.e[0].deg === 90, r);
  const q = [20 + 5 * Math.cos(2.2), 15 + 5 * Math.sin(2.2), 8];
  r = await click(q, true); times.push(r.ms);
  chk('Ctrl-click adds the hole rim, a circle', r.e.length === 2 && r.e[1].curve === 'circle' && r.e[1].sel === '(edge 2 n1.c0.top n2.c0.wall.0.0)', r);
  await shot('select-edge', 'a straight edge and the hole rim selected');
  r = await click([20, 30, 0]);
  chk('an edge hidden behind the part cannot be picked through it', !r.e.some(e => e.sel === '(edge 2 n1.c0.bottom n1.c0.wall.2.0)'), r);
  await page.click('[data-sm="vertex"]');
  r = await click([40, 0, 8]); times.push(r.ms);
  chk('clicking a corner selects the vertex at its exact position', r.e.length === 1 && r.e[0].kind === 'vertex' && r.e[0].at.join() === '40,0,8', r);
  rep.timings.click_to_kernel_name_ms = times;
  chk('each click resolves to the kernel entity in under 200 ms', times.length === 5 && times.every(t => t < 200), { times });

  await page.click('[data-sm="edge"]');
  await click([20, 0, 8]);
  net.length = 0;
  const keys0 = d.keys, t0 = Date.now();
  await page.fill('#live input[data-p="D"]', '14');
  await page.press('#live input[data-p="D"]', 'Enter');
  await until(x => document.body.dataset.rev !== x, d.rev, 'the edited mesh shows');
  rep.timings.edit_to_mesh_ms = Date.now() - t0;
  const d1 = (await L()).doc, e1 = await ents();
  chk('an edit shows its new mesh in under 200 ms', rep.timings.edit_to_mesh_ms < 200, { ms: rep.timings.edit_to_mesh_ms });
  chk('the selected edge stays selected across the edit', e1.length === 1 && e1[0].sel === '(edge 2 n1.c0.top n1.c0.wall.0.0)', { e1 });
  await fine();
  chk('only the part that changed is meshed and sent again', d1.keys[2] !== keys0[2] && d1.keys[5] === keys0[5] && net.length > 0 && net.every(u => u.includes(d1.keys[2])), { net, keys0, keys1: d1.keys });
  chk('meshes travel as binary', net.every(u => /\.bin$/.test(u)));
  await page.keyboard.press('Escape');
  chk('Escape clears the selection', (await ents()).length === 0);
});
