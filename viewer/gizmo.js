import { FORMS, fill, parse, show, split, nodeText } from './features.js';

import { esc } from './api.js';
import { show as len, showLen, scale, unit, toKernel, evalKernel } from './units.js';
const nice = (x, d = 3) => String(+(+x).toFixed(d) || 0);
const isNum = t => typeof t === 'string' && /^-?\d+(\.\d+)?(e-?\d+)?$/i.test(t);
const AX = [[1, 0, 0], [0, 1, 0], [0, 0, 1]], AN = ['X', 'Y', 'Z'], TINT = { add: 0x36D6F5, cut: 0xFF9A4D, move: 0x36D6F5, bad: 0xFF5A5A };

export function gizmos(ctx) {
  const { THREE, wb, live, st, cv, scene, camera, dirty } = ctx, inp = document.getElementById('skdim');
  const G = { list: [], drag: null, hud: null, frames: [] };
  const V = a => new THREE.Vector3(...a);
  const nodeOf = id => live.doc.nodes.find(n => n.id === id);
  const valueOf = t => isNum(t) ? +t : typeof t === 'string' ? (p => p && +p.value)(live.doc.params.find(p => p.name === t)) ?? null : null;

  function knob(n, path, sign = 1, twin) {
    const s = split(n), x = parse(s.op)[0];
    let t = x; for (const i of path) t = t && t[i];
    if (t === undefined || t === 'through') return null;
    const now = valueOf(t), prm = typeof t === 'string' && !isNum(t) && live.doc.params.find(p => p.name === t);
    return { now, sign, name: wb.nameOf(n), prm: prm && prm.name, edit: d => {
      if (prm) return [ctx.param(prm, nice(now + d, 6))];
      const y = parse(s.op)[0]; let u = y; for (const i of path.slice(0, -1)) u = u[i];
      u[path[path.length - 1]] = now != null ? nice(now + d, 6) : ['+', t, nice(d, 6)];
      if (twin && y.length > twin) y.splice(twin, 1);
      return [nodeText(n.id, show(y), s.intent)];
    } };
  }
  function source(name, kind) {
    const m = name.match(/^n(\d+)\.c(\d+)\.(top|bottom|wall)(?:\.(\d+)\.(\d+))?$/), n = m && nodeOf(+m[1]);
    if (!n || n.op === 'suppressed') return null;
    const x = parse(split(n).op)[0], c = +m[2], w = m[3], i = +m[4], sk = l => Array.isArray(l) && l[0] === 'sketch';
    if (kind === 'plane') {
      if (n.op === 'box') { const k = w === 'top' ? 3 : w === 'wall' ? { 1: 1, 2: 2 }[i] : 0; return k ? { push: knob(n, [k]) } : null; }
      if (n.op === 'cylinder' && w === 'top') return { push: knob(n, [2]) };
      if (n.op === 'prism' && w !== 'wall') { const o = sk(x[1]) ? 1 : 0; return { push: w === 'top' ? knob(n, [2 + o]) : knob(n, [1 + o], -1) }; }
      if (n.op === 'pad' && w === 'top') return { push: knob(n, [3]) };
      if ((n.op === 'pocket' || (n.op === 'holes' && Array.isArray(x[4 + c]) && x[4 + c][0] === 'hole')) && w === 'bottom') return { push: knob(n, [3], -1) };
      if (n.op === 'chamfer' && w === 'wall' && x.length === 4) return { size: knob(n, [3]), what: 'chamfer' };
      return null;
    }
    if (kind === 'cylinder' && w === 'wall') {
      if (n.op === 'cylinder') return { size: knob(n, [1]), what: 'radius' };
      if (n.op === 'holes') return Array.isArray(x[4 + c]) && x[4 + c][0] === 'hole' ? { size: knob(n, [4 + c, 3]), what: 'radius' } : null;
      if (n.op === 'fillet' && x.length > 3) return { size: knob(n, [3], 1, 4), what: 'fillet' };
      const at = n.op === 'prism' ? 3 : 4;
      if (['prism', 'pad', 'pocket'].includes(n.op) && !sk(x[1]) && !sk(x[2]) && Array.isArray(x[at + c]) && x[at + c][0] === 'region') {
        let k = 0; for (let j = 1; j < x[at + c].length; j++) { const l = x[at + c][j]; if (l[0] === 'circle') { if (k === i) return { size: knob(n, [at + c, j, 3]), what: 'radius' }; k++; } else k += l.length; }
      }
    }
    return null;
  }
  const facet = e => (live.doc.faces[e.part.node] || [])[e.id] || {};
  const edgesOf = (p, name) => { const es = live.doc.edges[p.node] || []; return p.info.brep.filter((_, i) => es[i] && (es[i].a === name || es[i].b === name)); };
  const P3 = (a, k) => [a[k], a[k + 1], a[k + 2]];

  function outline(e) {
    const f = facet(e), F = f.frame, to = q => { const d = q.map((x, k) => x - F.o[k]); return [d[0] * F.x[0] + d[1] * F.x[1] + d[2] * F.x[2], d[0] * F.y[0] + d[1] * F.y[1] + d[2] * F.y[2]]; };
    const segs = [], out = [];
    for (const b of edgesOf(e.part, f.name)) {
      const n = b.pts.length / 3, a = to(P3(b.pts, 0)), z = to(P3(b.pts, 3 * n - 3));
      if (n === 2) { segs.push([a, z]); continue; }
      if (Math.hypot(a[0] - z[0], a[1] - z[1]) > 1e-6) return null;
      let c = [0, 0]; const m = n - 1; for (let k = 0; k < m; k++) { const q = to(P3(b.pts, 3 * k)); c = [c[0] + q[0] / m, c[1] + q[1] / m]; }
      const r = Math.hypot(a[0] - c[0], a[1] - c[1]);
      for (let k = 0; k < m; k++) { const q = to(P3(b.pts, 3 * k)); if (Math.abs(Math.hypot(q[0] - c[0], q[1] - c[1]) - r) > 1e-3 * r) return null; }
      out.push({ t: `(circle ${nice(c[0], 6)} ${nice(c[1], 6)} ${nice(r, 6)})`, p: [a], area: Math.PI * r * r });
    }
    const eq = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]) < 1e-5;
    while (segs.length) {
      const l = [...segs.pop()];
      while (!eq(l[0], l[l.length - 1])) { const i = segs.findIndex(s => eq(s[0], l[l.length - 1]) || eq(s[1], l[l.length - 1])); if (i < 0) return null; const [s] = segs.splice(i, 1); l.push(eq(s[0], l[l.length - 1]) ? s[1] : s[0]); }
      l.pop();
      let ar = 0; l.forEach((q, i) => { const r = l[(i + 1) % l.length]; ar += (q[0] * r[1] - q[1] * r[0]) / 2; });
      const c = q => `${nice(q[0], 6)} ${nice(q[1], 6)}`;
      out.push({ t: `(path ${c(l[0])} ${l.slice(1).map(q => `(line ${c(q)})`).join(' ')})`, area: Math.abs(ar) });
    }
    if (!out.length) return null;
    out.sort((a, b) => b.area - a.area);
    return `(region ${out.map(o => o.t).join(' ')})`;
  }

  const ghost = (tint, seen) => new THREE.Mesh(new THREE.BufferGeometry(), new THREE.MeshBasicMaterial({ color: tint, transparent: true, opacity: 0.42, side: THREE.DoubleSide, depthWrite: false, depthTest: seen, polygonOffset: true, polygonOffsetFactor: -2, polygonOffsetUnits: -2 }));
  const place = (g, p, arr) => { g.geometry.setAttribute('position', new THREE.BufferAttribute(arr, 3)); g.matrixAutoUpdate = false; g.matrix.copy(p.mesh.matrixWorld); g.frustumCulled = false; g.renderOrder = 5; scene.add(g); return g; };
  const faceTris = e => { const g = e.part.mesh.geometry, ps = g.attributes.position.array, id = g.index.array, fid = g.attributes.fid.array, o = []; for (let t = 0; t < id.length; t += 3) if (Math.round(fid[id[t]]) === e.id) for (let k = 0; k < 3; k++) o.push(...P3(ps, 3 * id[t + k])); return o; };
  const patch = (g, f) => { const a = g.geometry.attributes.position; f(a.array); a.needsUpdate = true; };

  function pushGhost(e, n) {
    const cap = faceTris(e), pos = [...cap], w = cap.map(() => 1);
    for (const b of edgesOf(e.part, facet(e).name)) for (let k = 0; k + 5 < b.pts.length; k += 3) { const a = P3(b.pts, k), z = P3(b.pts, k + 3); pos.push(...a, ...z, ...z, ...a, ...z, ...a); for (const u of [0, 0, 1, 0, 1, 1]) w.push(u, u, u); }
    const base = Float32Array.from(pos), g = place(ghost(TINT.add, true), e.part, base.slice());
    return { g, set: d => { g.material.color.setHex(d < 0 ? TINT.cut : TINT.add); g.material.depthTest = d >= 0; patch(g, a => { for (let i = 0; i < a.length; i++) a[i] = base[i] + w[i] * n[i % 3] * d; }); } };
  }
  function radialGhost(e, o, d, r) {
    const base = Float32Array.from(faceTris(e)), g = place(ghost(TINT.add, false), e.part, base.slice());
    return { g, set: q => { const s = Math.max(0, r + q) / r; patch(g, a => { for (let i = 0; i < a.length; i += 3) { const v = [base[i] - o[0], base[i + 1] - o[1], base[i + 2] - o[2]], t = v[0] * d[0] + v[1] * d[1] + v[2] * d[2]; for (let k = 0; k < 3; k++) a[i + k] = o[k] + d[k] * t + (v[k] - d[k] * t) * s; } }); } };
  }
  function scaleGhost(e, c, along, r) {
    const base = Float32Array.from(faceTris(e)), g = place(ghost(TINT.cut, false), e.part, base.slice());
    return { g, set: q => { const s = Math.max(0, r + q) / r; patch(g, a => { for (let i = 0; i < a.length; i += 3) { const v = [base[i] - c[0], base[i + 1] - c[1], base[i + 2] - c[2]], t = v[0] * along[0] + v[1] * along[1] + v[2] * along[2]; for (let k = 0; k < 3; k++) a[i + k] = c[k] + along[k] * t + (v[k] - along[k] * t) * s; } }); } };
  }
  const normalAt = (f, q) => { if (f.frame) return V(f.frame.n); if (f.kind === 'cylinder' && f.axis) { const v = V(q).sub(V(f.axis.o)), d = V(f.axis.d); v.addScaledVector(d, -v.dot(d)).normalize(); return f.side === 'concave' ? v.negate() : v; } return null; };
  function edgeFrame(e) {
    const s = (live.doc.edges[e.part.node] || [])[e.id], fs = live.doc.faces[e.part.node] || [], b = e.part.info.brep[e.id], A = s && fs.find(f => f.name === s.a), B = s && fs.find(f => f.name === s.b);
    if (!A || !B || !['line', 'circle'].includes(s.kind) || !/convex|concave/.test(s.sense)) return null;
    const pts = [], n = b.pts.length / 3;
    for (let k = 0; k < n; k++) {
      const q = P3(b.pts, 3 * k), n1 = normalAt(A, q), n2 = normalAt(B, q); if (!n1 || !n2) return null;
      const cos = n1.dot(n2); if (Math.abs(cos) > 0.9999) return null;
      const sg = s.sense === 'convex' ? -1 : 1, u = n2.clone().addScaledVector(n1, -cos).normalize().multiplyScalar(sg), w = n1.clone().addScaledVector(n2, -cos).normalize().multiplyScalar(sg);
      pts.push({ q: V(q), u, w, n1, n2, sg, half: Math.acos(cos) / 2 });
    }
    return { s, pts };
  }
  const spread = on => { const es = on ? wb.rims(wb.ents).flatMap(r => r.es) : wb.ents; return on && !es.every(edgeFrame) ? wb.ents : es; };
  function edgeGhost(es, round) {
    const fr = es.map(e => edgeFrame(e)), g = place(ghost(TINT.cut, false), es[0].part, new Float32Array(0)), N = round ? 9 : 1;
    const count = fr.reduce((c, f) => c + (f.pts.length - 1) * N * 18, 0), arr = new Float32Array(count);
    g.geometry.setAttribute('position', new THREE.BufferAttribute(arr, 3));
    const T = new THREE.Vector3(), C = new THREE.Vector3();
    return { g, set: r0 => {
      const r = Math.max(1e-3, r0); let o = 0;
      patch(g, a => { for (const f of fr) { let prev = null; for (const p of f.pts) {
        const row = [], back = round ? r * Math.tan(p.half) : r;
        if (round) C.copy(p.q).addScaledVector(p.u, back).addScaledVector(p.n1, r * p.sg);
        for (let k = 0; k <= N; k++) {
          const t = k / N;
          if (round) { T.copy(p.n1).multiplyScalar(Math.sin((1 - t) * p.half * 2)).addScaledVector(p.n2, Math.sin(t * p.half * 2)).normalize(); row.push([C.x - T.x * r * p.sg, C.y - T.y * r * p.sg, C.z - T.z * r * p.sg]); }
          else { T.copy(p.q).addScaledVector(p.u, back * (1 - t)).addScaledVector(p.w, back * t); row.push([T.x, T.y, T.z]); }
        }
        if (prev) for (let k = 0; k < N; k++) for (const v of [prev[k], prev[k + 1], row[k], row[k], prev[k + 1], row[k + 1]]) { a[o++] = v[0]; a[o++] = v[1]; a[o++] = v[2]; }
        prev = row;
      } } });
    } };
  }
  function bodyGhost(p) {
    const g = new THREE.Mesh(p.mesh.geometry, ghost(TINT.move, true).material); g.matrixAutoUpdate = false; g.renderOrder = 5; g.frustumCulled = false; scene.add(g);
    const base = p.mesh.matrixWorld.clone(); g.matrix.copy(base);
    return { g, keep: true, at: m => g.matrix.multiplyMatrices(m, base) };
  }
  const drop = h => { if (!h) return; scene.remove(h.g); if (!h.keep) h.g.geometry.dispose(); h.g.material.dispose(); dirty(); };

  const worldOf = (p, q) => V(q).applyMatrix4(p.mesh.matrixWorld);
  const mean = e => { const t = faceTris(e), c = [0, 0, 0]; let A = 0; for (let i = 0; i < t.length; i += 9) { const a = V(t.slice(i, i + 3)), b = V(t.slice(i + 3, i + 6)), d = V(t.slice(i + 6, i + 9)), ar = b.clone().sub(a).cross(d.clone().sub(a)).length(); A += ar; for (let k = 0; k < 3; k++) c[k] += ar * (t[i + k] + t[i + 3 + k] + t[i + 6 + k]) / 3; } return c.map(x => x / (A || 1)); };
  const onFace = e => {
    const c = mean(e), t = faceTris(e); let b = null;
    for (let i = 0; i < t.length; i += 9) {
      const T = [0, 3, 6].map(k => V(t.slice(i + k, i + k + 3))), q = new THREE.Triangle(...T).closestPointToPoint(V(c), new THREE.Vector3()), d = q.distanceTo(V(c));
      if (!b || d < b.d) b = { d, q: q.lerp(T[0].clone().add(T[1]).add(T[2]).divideScalar(3), d > 1e-6 ? 0.6 : 0) };
    }
    return b ? b.q.toArray() : c;
  };
  const plain = w => { const m = w.match(/but measured material=\S+ faces_created=(\d+) faces_modified=(\d+) solids=(\d+)/); return !m ? w : m[3] === '0' ? 'it would remove the whole part' : +m[3] > 1 ? `it would split the part into ${m[3]} pieces` : `it would change ${m[2]} faces and make ${m[1]}, not just round off this edge`; };

  G.refresh = () => {
    G.list = []; G.sel = '';
    if (!live.doc || ctx.blocked() || G.drag || wb.sk.on || st.expT > 0 || st.run || wb.form || wb.tool) return dirty();
    const e = wb.ents[0];
    if (e && e.kind === 'face' && wb.ents.length === 1) {
      const f = facet(e), s = f.name && source(f.name, f.kind);
      if (f.frame && !(s && s.what)) {
        const n = f.frame.n, k = s && s.push, r = k ? null : outline(e);
        if (k || r) G.list.push({ kind: 'push', at: onFace(e), dir: n, part: e.part, label: k ? k.name : 'push / pull', show: d => k && k.now != null ? showLen(k.now + k.sign * d) : `${d >= 0 ? '+' : ''}${showLen(d)}`, value: d => k && k.now != null ? k.now + k.sign * d : d, back: x => k && k.now != null ? (x - k.now) * k.sign : x,
          ghost: () => pushGhost(e, n), min: k && k.now != null && k.sign > 0 ? 0.001 - k.now : -Infinity,
          edits: d => k ? { edits: k.edit(k.sign * d), label: `push ${k.name} to ${k.now == null ? nice(d) : nice(k.now + k.sign * d)}` } : { steps: [{ make: () => `(${d > 0 ? 'pad' : 'pocket'} ${e.part.node} (face ${e.part.node} ${f.name}) ${nice(Math.abs(d), 6)} ${r})`, mat: d > 0 ? 'add' : 'remove', base: e.part.node }], label: d > 0 ? 'push face' : 'pull face' } });
      }
      if (s && s.size && s.size.now != null) {
        const c = mean(e), r = s.size.now;
        if (s.what === 'radius' && f.axis) {
          const o = V(f.axis.o), d = V(f.axis.d), t = faceTris(e), q = V(t.slice(0, 3)), m = V(c), ax = o.clone().addScaledVector(d, m.clone().sub(o).dot(d)), view = camera().getWorldDirection(new THREE.Vector3()), out = view.clone().cross(d); if (out.length() < 1e-3) out.copy(q).sub(ax).addScaledVector(d, -q.clone().sub(ax).dot(d)); out.normalize();
          G.list.push({ kind: 'radius', at: ax.clone().addScaledVector(out, r).toArray(), dir: out.toArray(), part: e.part, label: s.size.name, show: x => `⌀ ${len(2 * (r + x))}`, value: x => 2 * (r + x), back: x => x / 2 - r, min: 0.01 - r, ghost: () => radialGhost(e, f.axis.o, f.axis.d, r), edits: x => ({ edits: s.size.edit(x), label: `radius of ${s.size.name} to ${nice(r + x)}` }) });
        } else {
          const t = faceTris(e), es = edgesOf(e.part, f.name).filter(b => b.pts.length === 6), a = es.sort((x, y) => Math.hypot(...P3(y.pts, 0).map((v, i) => v - y.pts[3 + i])) - Math.hypot(...P3(x.pts, 0).map((v, i) => v - x.pts[3 + i])));
          if (a.length >= 2) {
            const along = V(P3(a[0].pts, 3)).sub(V(P3(a[0].pts, 0))).normalize(), p1 = V(P3(a[0].pts, 0)), p2 = V(P3(a[1].pts, 0)), flat = v => v.addScaledVector(along, -v.dot(along)), w = flat(p2.clone().sub(p1)), mid = p1.clone().addScaledVector(w, 0.5), nm = new THREE.Vector3(), g = e.part.mesh.geometry, id = g.index.array, fid = g.attributes.fid.array;
            for (let i = 0; i < id.length; i++) if (Math.round(fid[id[i]]) === e.id) nm.add(V(P3(g.attributes.normal.array, 3 * id[i])));
            flat(nm).normalize();
            const half = w.length() / 2;
            const depth = s.what === 'fillet' ? half * half / Math.sqrt(Math.max(1e-9, r * r - half * half)) : Math.sqrt(Math.max(1e-9, r * r - half * half));
            const corner = mid.clone().addScaledVector(nm, depth).addScaledVector(along, V(c).sub(mid).dot(along)), inn = nm.clone().negate(), rate = V(c).sub(corner).dot(inn) / r;
            if (t.length && isFinite(rate) && rate > 1e-6) G.list.push({ kind: 'radius', at: corner.clone().addScaledVector(inn, rate * r).toArray(), dir: inn.toArray(), rate, part: e.part, label: s.size.name, show: x => `${s.what === 'fillet' ? 'R' : 'C'} ${len(r + x)}`, value: x => r + x, back: x => x - r, min: 0.01 - r, ghost: () => scaleGhost(e, corner.toArray(), along.toArray(), r), edits: x => ({ edits: s.size.edit(x), label: `${s.what} of ${s.size.name} to ${nice(r + x)}` }) });
          }
        }
      }
    } else if (e && e.kind === 'edge') {
      const f = wb.ents.map(edgeFrame);
      if (f.every(Boolean)) ['Fillet', 'Chamfer'].forEach((name, i) => {
        const F = f[0].pts, k = F.length === 2 ? null : Math.floor((F.length - 1) * (i ? 0.62 : 0.5)), t = i ? 0.7 : 0.5, p = k == null ? { ...F[0], q: F[0].q.clone().lerp(F[1].q, t) } : F[k], dir = p.u.clone().add(p.w).normalize().negate();
        const form = FORMS.find(x => x.name === name), key = i ? 'Setback' : 'Radius';
        G.list.push({ kind: 'edge', at: p.q.toArray(), dir: dir.toArray(), part: e.part, icon: i ? '◆' : '●', flip: true, label: name, show: d => `${i ? 'C' : 'R'} ${len(Math.abs(d))}`, value: Math.abs, back: Math.abs, min: -Infinity, ghost: () => { const g = edgeGhost(spread(true), !i), s = g.set; g.set = d => s(Math.abs(d)); return g; },
          edits: d => { const es = wb.rims(wb.ents); return { steps: es.map((x, j) => { const base = ids => j ? ids[j - 1] : e.part.node; return { make: ids => fill(form.tpl, { [key]: nice(Math.abs(d), 6), '@base': base(ids), '@edge': wb.edgeRef(x, base(ids)) }), mat: wb.inside(x) ? 'add' : form.mat, base }; }), label: `${name.toLowerCase()} ${nice(Math.abs(d))}` }; } });
      });
    } else if (!e && st.selMode === 'part' && st.sel.size === 1) {
      const p = [...st.sel][0]; if (p.node == null) return dirty();
      const b = new THREE.Box3().setFromObject(p.mesh), c = b.getCenter(new THREE.Vector3()), n = nodeOf(p.node), mv = n.op === 'move' ? parse(split(n).op)[0] : null, cl = c.toArray();
      AX.forEach((d, i) => {
        const T = new THREE.Matrix4();
        G.list.push({ kind: 'move', color: i, world: true, at: cl, dir: d, part: p, label: `move ${AN[i]}`, show: x => `${AN[i]} ${x >= 0 ? '+' : ''}${showLen(x)}`, value: x => x, back: x => x, min: -Infinity, ghost: () => { const g = bodyGhost(p); g.set = x => g.at(T.makeTranslation(d[0] * x, d[1] * x, d[2] * x)); return g; },
          edits: x => { if (mv && valueOf(mv[2 + i]) != null) { const k = knob(n, [2 + i]); if (!k.prm) return { edits: k.edit(x), label: `move node ${n.id}` }; } return { steps: [{ make: () => `(move ${p.node} ${d.map(v => nice(v * x, 6)).join(' ')} 0)`, mat: 'same', base: p.node }], label: 'move' }; } });
        G.list.push({ kind: 'turn', color: i, world: true, at: cl, dir: d, part: p, label: `rotate ${AN[i]}`, show: x => `${AN[i]} ${x >= 0 ? '+' : ''}${nice(x, 1)}°`, value: x => x, back: x => x, min: -Infinity, ghost: () => { const g = bodyGhost(p), R = new THREE.Matrix4(); g.set = x => { R.makeRotationAxis(V(d), x * Math.PI / 180); T.makeTranslation(...cl).multiply(R).multiply(new THREE.Matrix4().makeTranslation(...cl.map(v => -v))); g.at(T); }; return g; },
          edits: x => { const q = c.clone().applyAxisAngle(V(d), x * Math.PI / 180), o = c.clone().sub(q).toArray().map(v => nice(v, 6)), steps = [{ make: () => `(rotate ${p.node} ${AN[i].toLowerCase()} ${nice(x, 4)})`, mat: 'same', base: p.node }]; if (o.some(v => Math.abs(+v) > 1e-6)) steps.push({ make: ids => `(move ${ids[0]} ${o.join(' ')} 0)`, mat: 'same', base: ids => ids[0] }); return { steps, label: `rotate ${nice(x, 1)}° about ${AN[i]}` }; } });
      });
    }
    dirty();
  };

  const scr = q => { const s = wb.toScreen(null, q.toArray()); return [s[0], s[1]]; };
  const geo = h => { const a = h.world ? V(h.at) : worldOf(h.part, h.at), d = h.world ? V(h.dir) : V(h.dir).transformDirection(h.part.mesh.matrixWorld); return { a, d }; };
  const pxAt = a => { const k = camera(), r = new THREE.Vector3().setFromMatrixColumn(k.matrixWorld, 0), s = scr(a), t = scr(a.clone().add(r)); return Math.hypot(t[0] - s[0], t[1] - s[1]) || 1; };
  const ringPts = (a, d, r) => { const u = Math.abs(d.z) < 0.9 ? new THREE.Vector3(0, 0, 1).cross(d).normalize() : new THREE.Vector3(1, 0, 0).cross(d).normalize(), w = d.clone().cross(u); return Array.from({ length: 65 }, (_, k) => a.clone().addScaledVector(u, r * Math.cos(k * Math.PI / 32)).addScaledVector(w, r * Math.sin(k * Math.PI / 32))); };
  function shape(h) {
    const { a, d } = geo(h), k = pxAt(a), on = G.drag && G.drag.h === h ? G.drag.d * (h.rate || 1) : 0;
    if (h.kind === 'turn') return { ring: ringPts(a, d, 78 / k).map(scr) };
    const base = a.clone().addScaledVector(d, h.flip ? -Math.abs(on) : on), tip = base.clone().addScaledVector(d, (h.kind === 'move' ? 62 : 46) / k), p = scr(base), q = scr(tip);
    let v = [q[0] - p[0], q[1] - p[1]]; const L = Math.hypot(...v);
    if (L < 10) v = [0, -1]; else v = [v[0] / L, v[1] / L];
    const len = Math.max(L, 18); return { p, q: [p[0] + v[0] * len, p[1] + v[1] * len], v };
  }
  const distSeg = (x, y, a, b) => { const dx = b[0] - a[0], dy = b[1] - a[1], t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (y - a[1]) * dy) / (dx * dx + dy * dy || 1))); return Math.hypot(a[0] + t * dx - x, a[1] + t * dy - y); };
  G.at = (x, y) => { let b = null; for (const h of G.list) { const s = shape(h), d = s.ring ? Math.min(...s.ring.slice(1).map((q, i) => distSeg(x, y, s.ring[i], q))) + 1.5 : distSeg(x, y, s.p, s.q) - 2; if (d < 7 && (!b || d < b.d)) b = { d, h }; } return b && b.h; };
  const ray = (x, y) => { const r = cv.getBoundingClientRect(), c = new THREE.Raycaster(); c.setFromCamera(new THREE.Vector2((x - r.left) / r.width * 2 - 1, 1 - (y - r.top) / r.height * 2), camera()); return c.ray; };
  function along(h, x, y) {
    const { a, d } = geo(h), k = pxAt(a);
    if (h.kind === 'turn') {
      const c = scr(a), view = camera().getWorldDirection(new THREE.Vector3()), R = ray(x, y), pl = new THREE.Plane().setFromNormalAndCoplanarPoint(d, a), q = Math.abs(view.dot(d)) > 0.15 ? R.intersectPlane(pl, new THREE.Vector3()) : null;
      if (!q) return (x - c[0]) * 0.6;
      const o = ringPts(a, d, 1), u = o[0].clone().sub(a), w = o[16].clone().sub(a); q.sub(a);
      return Math.atan2(q.dot(w), q.dot(u)) * 180 / Math.PI;
    }
    const R = ray(x, y), w = R.origin.clone().sub(a), b = R.direction.dot(d), den = 1 - b * b;
    if (den < 0.02) return -(y - scr(a)[1]) / k;
    return (w.dot(d) - b * w.dot(R.direction)) / den;
  }
  const step = h => { if (h.kind === 'turn') return 5; const u = 6 / pxAt(geo(h).a), p = Math.pow(10, Math.floor(Math.log10(u))); return u / p > 5 ? p * 10 : u / p > 2 ? p * 5 : u / p > 1 ? p * 2 : p; };

  G.down = e => {
    if (ctx.blocked() || wb.sk.on) return false;
    if (!inp.hidden && G.typing) G.typing(false);
    const h = G.at(e.clientX, e.clientY); G.hud = null;
    if (!h) return false;
    G.drag = { h, from: along(h, e.clientX, e.clientY), d: 0, x: e.clientX, y: e.clientY, moved: false }; G.frames = []; document.getElementById('tip').hidden = true;
    dirty(); return true;
  };
  G.set = d => { const D = G.drag; if (!D.g) D.g = D.h.ghost(); D.d = d; const t = performance.now(); D.g.set(d); G.frames.push(performance.now() - t); dirty(); };
  G.move = e => {
    const D = G.drag; if (!D) return;
    if (!D.moved && Math.hypot(e.clientX - D.x, e.clientY - D.y) < 3) return;
    D.moved = true;
    let d = along(D.h, e.clientX, e.clientY) - D.from;
    if (D.h.kind === 'turn') d = ((d + 540) % 360) - 180;
    d /= D.h.rate || 1;
    if (!e.altKey) { const s = step(D.h), v = D.h.value(d); d = D.h.kind === 'edge' ? Math.round(d / s) * s : D.h.back(Math.round(v / s) * s); }
    G.set(Math.max(D.h.min, +d.toFixed(6)));
  };
  G.commit = async (h, d, g) => {
    if (!d) { drop(g); G.drag = null; return G.refresh(); }
    const q = h.edits(d), r = q.steps ? await wb.many(q.steps, q.label) : await ctx.apply(q.edits, q.label);
    G.drag = null;
    if (r.ok) { drop(g); G.hud = null; } else {
      if (g) { g.g.material.color.setHex(TINT.bad); g.g.material.depthTest = false; }
      const w = (r.why || []).find(x => /why: /.test(x)) || r.out || 'refused', t = k => (w.match(new RegExp(`${k}: ([^|]*)`)) || [, ''])[1].trim(), s = shape(h);
      G.hud = { bad: true, at: s.q || s.ring[8], text: `${h.show(d)} refused`, why: plain(t('why')), fix: /^declared /.test(t('why')) ? 'use a smaller value' : t('fix') };
      const old = g; setTimeout(() => { drop(old); }, 2600);
    }
    G.refresh();
    return r;
  };
  G.up = async () => {
    const D = G.drag; if (!D) return;
    if (D.moved) return G.commit(D.h, D.d, D.g);
    G.drag = null; ask(D.h); dirty();
  };
  G.cancel = () => { if (G.drag) { drop(G.drag.g); G.drag = null; G.refresh(); return true; } if (G.hud) { G.hud = null; dirty(); return true; } return false; };
  function ask(h) {
    const s = shape(h), q = s.q || s.ring[8];
    inp.hidden = false; inp.innerHTML = `<input spellcheck="false" value="${h.kind === 'edge' ? 1 : h.kind === 'turn' ? nice(h.value(0)) : len(h.value(0), 6)}">`;
    inp.style.left = `${q[0] - 42}px`; inp.style.top = `${q[1] - 34}px`;
    const box = inp.querySelector('input'); box.focus(); box.select();
    const prev = () => { if (box.value.trim() === '') return null; let v; try { v = evalKernel(toKernel(box.value, live.doc.params.map(p => p.name), h.kind === 'turn' ? 0 : 1), live.doc.params); } catch { return null; } if (!isFinite(v)) return null; const d = h.back(v); G.drag = G.drag || { h, d: 0 }; G.set(Math.max(h.min, d)); return d; };
    box.oninput = prev;
    G.typing = async ok => { if (inp.hidden) return; const d = ok ? prev() : null, g = G.drag && G.drag.g; box.blur(); inp.hidden = true; G.typing = null; if (d == null) { drop(g); G.drag = null; G.refresh(); } else await G.commit(h, d, g); };
    box.onkeydown = e => { e.stopPropagation(); if (e.key === 'Enter') G.typing(true); if (e.key === 'Escape') G.typing(false); };
  }

  let formG = null;
  G.formed = () => {
    drop(formG); formG = null;
    const m = wb.form; if (!m || m.edit != null || document.body.dataset.preview || localStorage.getItem('bc.preview') !== 'off') return dirty();
    const num = k => { try { const v = evalKernel(toKernel(m.vals[k] ?? '', live.doc.params.map(p => p.name)), live.doc.params); return Number.isFinite(v) ? v : null; } catch { return null; } };
    if (m.f.on === 'edge' && spread(m.f.name !== 'Variable fillet').every(edgeFrame)) { const r = num('Radius') ?? num('Setback'); if (r > 0) { formG = edgeGhost(spread(m.f.name !== 'Variable fillet'), m.f.name !== 'Chamfer'); formG.set(r); } }
    else if (m.f.on === 'face' && wb.ents[0] && 'X' in m.vals) {
      const F = facet(wb.ents[0]).frame, x = num('X'), y = num('Y'), M = { M2: 2.2, M3: 3.4, M4: 4.5, M5: 5.5, M6: 6.6, M8: 9, M10: 11 }, r = (num('Diameter') ?? (M[m.vals.Size] || 4)) / 2, h = num('Height') ?? num('Depth') ?? st.radius * 2, up = m.f.mat === 'add' ? 1 : -1;
      if (F && x != null && y != null && r > 0) { const o = V(F.o).addScaledVector(V(F.x), x).addScaledVector(V(F.y), y), n = V(F.n), u = V(F.x), w = V(F.y), a = []; for (let k = 0; k < 48; k++) { const p = i => o.clone().addScaledVector(u, r * Math.cos(i * Math.PI / 24)).addScaledVector(w, r * Math.sin(i * Math.PI / 24)), A = p(k), B = p(k + 1), C = A.clone().addScaledVector(n, up * h), D = B.clone().addScaledVector(n, up * h), O = o.clone().addScaledVector(n, up * h); for (const v of [A, B, C, C, B, D, C, D, O]) a.push(...v.toArray()); } formG = { g: place(ghost(up > 0 ? TINT.add : TINT.cut, up > 0), wb.ents[0].part, Float32Array.from(a)) }; }
    }
    dirty();
  };

  G.layer = () => {
    if (wb.sk.on) return '';
    const hot = G.drag ? G.drag.h : G.hov, C = ['#FF6B6B', '#58D68D', '#5AA9FF'];
    let o = '';
    for (const h of G.list) {
      if (G.drag && G.drag.h !== h) continue;
      const s = shape(h), c = h.color == null ? '#FFD166' : C[h.color], w = hot === h ? 4 : 2.4;
      if (s.ring) { o += `<polyline class="gz" data-g="${h.label}" style="stroke:${c};stroke-width:${hot === h ? 3.4 : 1.6}" points="${s.ring.map(p => p.map(x => x.toFixed(1)).join()).join(' ')}"/>`; continue; }
      const n = [-s.v[1], s.v[0]], T = s.q, B = [T[0] - s.v[0] * 11, T[1] - s.v[1] * 11], f = p => p.map(x => x.toFixed(1)).join();
      o += `<g class="gz" data-g="${h.label}" style="stroke:${c};fill:${c}"><path style="stroke-width:${w}" d="M${f(s.p)}L${f(B)}"/>${h.icon === '●' ? `<circle cx="${T[0]}" cy="${T[1]}" r="6"/>` : h.icon === '◆' ? `<path d="M${T[0]} ${T[1] - 7}l7 7l-7 7l-7 -7z"/>` : `<path d="M${f(T)}L${f([B[0] + n[0] * 5, B[1] + n[1] * 5])}L${f([B[0] - n[0] * 5, B[1] - n[1] * 5])}z"/>`}</g>`;
    }
    const D = G.drag, H = G.hud, tag = (q, t, cls, more = []) => { const W = Math.max(t.length * 7.7, ...more.map(x => x.length * 6.3)) + 18, x = Math.min(q[0] + 16, innerWidth - W - 8), y = q[1] - 34; return `<g class="gzh ${cls}"><rect x="${x}" y="${y}" width="${W}" height="${24 + more.length * 16}" rx="6"/><text x="${x + 9}" y="${y + 16.5}">${esc(t)}</text>${more.map((m, i) => `<text class="sm" x="${x + 9}" y="${y + 33 + i * 16}">${esc(m)}</text>`).join('')}</g>`; };
    if (D && D.g) { const s = shape(D.h); o += tag(s.q || s.ring[8], D.h.show(D.d), ''); }
    else if (H) o += tag(H.at, H.text, 'bad', [H.why && `why: ${H.why.slice(0, 90)}`, H.fix && `fix: ${H.fix.slice(0, 90)}`].filter(Boolean));
    else if (hot) { const s = shape(hot); o += tag(s.q || s.ring[8], hot.label, 'dim'); }
    return o;
  };
  G.hover = (x, y) => { const h = G.at(x, y); if (h !== G.hov) { G.hov = h; cv.style.cursor = h ? 'grab' : ''; dirty(); } return !!h; };
  G.info = () => ({ handles: G.list.map(h => { const s = shape(h); return { kind: h.kind, label: h.label, p: s.p || s.ring[8], q: s.q || s.ring[8], ring: s.ring }; }), drag: G.drag && { d: G.drag.d, ghost: !!G.drag.g, text: G.drag.h.show(G.drag.d), tris: G.drag.g ? G.drag.g.g.geometry.attributes.position.count / 3 : 0 }, hud: G.hud, ghostMs: G.frames, form: !!formG });
  G.ghostPos = () => { const g = (G.drag && G.drag.g || formG || {}).g; return g ? Array.from(g.geometry.attributes.position.array) : null; };
  return G;
}
