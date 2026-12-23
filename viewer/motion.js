import { esc, post, query } from './api.js';
import { toast } from './chrome.js';
import { plainWhy } from './dialog.js';
import { evalKernel, showLen, toKernel, unit } from './units.js';

const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], unitv = a => { const l = Math.hypot(...a) || 1; return a.map(x => x / l); };
const nice = x => { const v = +x.toFixed(9); return String(v === 0 ? 0 : v); };
const STEPS = { Coarse: 7, Normal: 13, Fine: 37 };

function turnAbout(d, deg) {
  const t = deg * Math.PI / 180, s = Math.sin(t), c = Math.cos(t), q = 1 - c, [x, y, z] = d;
  return [[c + x * x * q, x * y * q - z * s, x * z * q + y * s], [y * x * q + z * s, c + y * y * q, y * z * q - x * s], [z * x * q - y * s, z * y * q + x * s, c + z * z * q]];
}
export function poseOf(kind, axis, v, turns) {
  const d = unitv(axis.d);
  if (kind === 'slide') return { R: null, t: d.map(x => x * v), turns: [] };
  const R = turnAbout(d, v), o = axis.o || axis.p;
  return { R, t: o.map((x, k) => x - dot(R[k], o)), turns: turns(R) };
}
function chain(id, body, pose) {
  const edits = [];
  let base = body;
  const add = form => { edits.push(`(node ${id} ${form} (intent same any any any any))`); base = id++; };
  pose.turns.forEach(([k, a]) => add(`(rotate ${base} ${k} ${nice(a)})`));
  if (Math.hypot(...pose.t) > 1e-9) add(`(move ${base} ${pose.t.map(nice).join(' ')} 0)`);
  return { edits, base, id };
}

export function motion(c, wb, k) {
  const { live, st, THREE } = c;
  return () => {
    const m = { kind: 'turn', bodies: [...st.sel], axis: null, from: '0', to: '90', mesh: 'Normal', at: 0, play: false, busy: false, msg: '', rows: null, sure: null, slot: '' };
    let raf = 0, run = 0;
    const next = () => { m.slot = m.bodies.length ? m.axis ? '' : 'axis' : 'body'; };
    const num = x => { try { const v = m.kind === 'turn' ? +x : evalKernel(toKernel(x || '0', live.doc.params.map(p => p.name)), live.doc.params); return String(x).trim() !== '' && Number.isFinite(v) ? v : null; } catch { return null; } };
    const span = () => { const a = num(m.from), b = num(m.to); return a === null || b === null || a === b ? null : [a, b]; };
    const say = v => m.kind === 'turn' ? `${+v.toFixed(2)}°` : showLen(v, 3);
    const ready = () => m.bodies.length && m.axis && span();
    const show = () => {
      const s = span(), go = m.axis && s && t.live, v = go ? s[0] + (s[1] - s[0]) * m.at : 0, q = go ? poseOf(m.kind, m.axis, v, k.turns) : null;
      for (const p of st.parts) {
        const on = q && m.bodies.includes(p);
        p.root.position.set(...(on ? q.t : [0, 0, 0]));
        p.root.quaternion.identity();
        if (on && q.R) p.root.quaternion.setFromRotationMatrix(new THREE.Matrix4().set(...q.R[0], 0, ...q.R[1], 0, ...q.R[2], 0, 0, 0, 0, 1));
      }
      const o = document.getElementById('mo-v'), i = document.getElementById('mo-s');
      if (o) o.textContent = go ? say(v) : '';
      if (i) i.value = m.at;
      st.shadowDirty = true; c.dirty();
    };
    const spin = () => {
      cancelAnimationFrame(raf); raf = 0;
      if (!m.play) return;
      const t0 = performance.now() - Math.acos(1 - 2 * m.at) * 900;
      const step = now => { m.at = (1 - Math.cos((now - t0) / 900)) / 2; show(); raf = requestAnimationFrame(step); };
      raf = requestAnimationFrame(step);
    };
    const stale = () => { m.rows = null; m.sure = null; run++; m.busy = false; m.msg = ''; };
    const bad = r => r.kind === 'interference' || r.kind === 'inside';
    const summary = () => {
      if (!m.rows) return '';
      const at = m.rows, hit = at.filter(p => p.pairs.some(bad)), dark = at.filter(p => p.pairs.some(r => r.kind === 'error' || r.kind === 'timeout')), near = at.flatMap(p => p.pairs.filter(r => r.kind === 'clearance').map(r => ({ ...r, v: p.v, u: p.u }))).sort((a, b) => a.lo - b.lo)[0];
      const bars = at.map(p => `<button data-u="${p.u}" class="${p.pairs.some(bad) ? 'bad' : dark.includes(p) ? 'warn' : p.pairs.some(r => r.kind === 'touching') ? 'mid' : 'ok'}" title="${say(p.v)}: ${p.pairs.some(bad) ? 'overlap' : dark.includes(p) ? 'not decided' : p.pairs.some(r => r.kind === 'touching') ? 'touching' : 'clear'}"></button>`).join('');
      const first = hit[0], w = first && first.pairs.find(bad), pair = r => `${esc(wb.bodyName(r.a))} and ${esc(wb.bodyName(r.b))}`;
      const gap = hit.length ? '' : m.sure ? `<dl class="lv big"><dt>Smallest gap</dt><dd>${showLen(m.sure.lo, 4)}</dd><dd><em class="pv certified">certified</em></dd></dl>` : near ? `<dl class="lv big"><dt>Smallest gap seen</dt><dd><button class="lnk" data-u="${near.u}">${showLen(near.lo, 4)}</button></dd><dd><em class="pv estimated">at ${say(near.v)}</em></dd></dl>` : '';
      const note = m.sure ? 'Clear at every angle in the range, certified continuously.' : hit.length ? `${pair(w)} overlap from ${say(first.v)}${hit.length > 1 ? ` in ${hit.length} of ${at.length} positions` : ''}.` : dark.length ? `${dark.length} of ${at.length} positions could not be decided.` : `No overlap in ${at.length} exact positions. Between them it is not checked.`;
      return `<div class="mobar">${bars}</div><div class="fnote ${hit.length ? 'bad' : dark.length ? 'warn' : 'ok'}"><span>${note}</span></div>${gap}`;
    };
    const slot = (key, label, chips, ask) => `<div class="slot${chips ? '' : ' empty'}${m.slot === key ? ' on' : ''}" data-slot="${key}"><span>${label}</span><div>${chips || `<i>${ask}</i>`}</div></div>`;
    const axisName = () => m.axis.name;
    const t = k.open({
      title: 'Motion', icon: 'motion', mode: 'face', any: 'axis',
      body: () => `<div class="seg kinds"><button data-k="turn" class="${m.kind === 'turn' ? 'on' : ''}">Turn</button><button data-k="slide" class="${m.kind === 'slide' ? 'on' : ''}">Slide</button></div>
        ${slot('body', 'Moves', m.bodies.map((p, i) => `<button class="chip" data-b="${i}">${esc(wb.bodyName(p.node))}<b>×</b></button>`).join(''), 'Select the bodies that move')}
        ${slot('axis', m.kind === 'turn' ? 'About' : 'Along', m.axis ? `<button class="chip" data-ax>${esc(axisName())}<b>×</b></button>` : '', m.kind === 'turn' ? 'A round face or a straight edge' : 'A flat face or a straight edge')}
        ${k.field('mo-a', 'From', m.from, m.kind === 'turn' ? '°' : unit.len)}${k.field('mo-b', 'To', m.to, m.kind === 'turn' ? '°' : unit.len)}
        <label class="prm"><span>Positions</span><select id="mo-m">${Object.entries(STEPS).map(([n, q]) => `<option value="${n}"${n === m.mesh ? ' selected' : ''}>${q}</option>`).join('')}</select></label>
        <div class="morun"><button data-play title="Play" ${ready() ? '' : 'disabled'}>${m.play ? 'Stop' : 'Play'}</button><input id="mo-s" type="range" min="0" max="1" step="0.001" value="${m.at}" aria-label="Position" ${ready() ? '' : 'disabled'}><output id="mo-v"></output></div>
        ${m.msg ? `<div class="fnote ${m.busy ? 'wait' : 'bad'}"><span>${esc(m.msg)}</span></div>` : ''}${summary()}
        <div class="acts"><button class="go" data-ok${ready() && !m.busy ? '' : ' disabled'}>Check for overlaps</button><button data-keep${ready() && !m.busy ? '' : ' disabled'} title="Leave the bodies where they are now">Keep here</button></div>`,
      wire: x => {
        x.querySelectorAll('[data-k]').forEach(b => { b.onclick = () => { if (m.kind === b.dataset.k) return; m.kind = b.dataset.k; m.axis = null; m.at = 0; m.play = false; spin(); m.to = m.kind === 'turn' ? '90' : unit.len === 'in' ? '1' : '20'; stale(); next(); redo(); }; });
        x.querySelectorAll('[data-slot]').forEach(b => { b.onclick = e => { if (e.target.closest('.chip')) return; m.slot = b.dataset.slot; t.paint(); show(); }; });
        x.querySelectorAll('[data-b]').forEach(b => { b.onclick = () => { m.bodies.splice(+b.dataset.b, 1); stale(); next(); redo(); }; });
        const ax = x.querySelector('[data-ax]'); if (ax) ax.onclick = () => { m.axis = null; stale(); next(); redo(); };
        for (const [id, key] of [['#mo-a', 'from'], ['#mo-b', 'to'], ['#mo-m', 'mesh']]) x.querySelector(id).onchange = e => { m[key] = e.target.value.trim(); stale(); if (!span()) m.msg = 'Enter two different numbers'; redo(); };
        x.querySelector('#mo-s').oninput = e => { m.play = false; spin(); m.at = +e.target.value; show(); };
        x.querySelector('#mo-s').onchange = () => { x.querySelector('[data-play]').textContent = 'Play'; };
        x.querySelector('[data-play]').onclick = e => { m.play = !m.play; e.target.textContent = m.play ? 'Stop' : 'Play'; spin(); };
        x.querySelectorAll('[data-u]').forEach(b => { b.onclick = () => { m.play = false; spin(); m.at = +b.dataset.u; x.querySelector('[data-play]').textContent = 'Play'; show(); }; });
        x.querySelector('[data-ok]').onclick = () => t.go();
        x.querySelector('[data-keep]').onclick = keep;
      },
      pick: e => {
        if (!e || m.busy) return;
        m.msg = '';
        if (m.slot === 'axis') {
          const s = e.kind === 'part' ? null : k.axisOf(e) || k.shapeOf(e), good = s && (s.t === 'line' || (m.kind === 'slide' && s.t === 'plane'));
          if (!good) m.msg = m.kind === 'turn' ? 'Select a round face or a straight edge to turn about' : 'Select a flat face or a straight edge to slide along';
          else { m.axis = { o: s.p, d: s.d || s.n, e, name: e.kind === 'face' ? wb.faceName(e) : `Edge ${e.id + 1}` }; stale(); next(); }
        } else { const i = m.bodies.indexOf(e.part); if (i < 0) m.bodies.push(e.part); else m.bodies.splice(i, 1); stale(); if (m.slot !== 'body') m.slot = 'body'; }
        redo();
      },
      layer: () => {
        if (!m.axis) return '';
        const R = c.span ? c.span() : 60, a = m.axis.o, d = unitv(m.axis.d), p = k.toScreen(a.map((x, i) => x - d[i] * R)), q = k.toScreen(a.map((x, i) => x + d[i] * R));
        return `<line class="ml ax" x1="${p[0].toFixed(1)}" y1="${p[1].toFixed(1)}" x2="${q[0].toFixed(1)}" y2="${q[1].toFixed(1)}"/>`;
      },
      end: () => { cancelAnimationFrame(raf); run++; show(); }
    });
    if (!t) return;
    const redo = () => { wb.marks = m.axis && m.axis.e.kind === 'face' ? [m.axis.e] : []; t.paint(); show(); };
    t.state = () => m;
    t.go = async () => {
      if (!ready() || m.busy) return;
      const others = live.doc.parts.filter(id => !m.bodies.some(p => p.node === id));
      stale();
      if (!others.length) { m.msg = 'There is no other body to run into'; return redo(); }
      const mine = ++run, s = span(), n = STEPS[m.mesh], edits = [], sets = [];
      let id = Math.max(...live.doc.nodes.map(x => x.id)) + 1;
      for (let i = 0; i < n; i++) {
        const u = i / (n - 1), v = s[0] + (s[1] - s[0]) * u, pose = poseOf(m.kind, m.axis, v, k.turns);
        const pairs = m.bodies.flatMap(p => { const r = chain(id, p.node, pose); id = r.id; edits.push(...r.edits); return others.map(b => ({ a: p.node, b, at: r.base })); });
        sets.push({ u, v, pairs });
      }
      m.busy = true; m.msg = `Checking ${n} positions…`; redo();
      const [r, sure] = await Promise.all([post('/api/motion', { edits, sets: sets.map(x => x.pairs.map(p => [p.at, p.b])) }), certify(s, others)]);
      if (mine !== run || !t.live) return;
      m.busy = false;
      if (!r.ok) { m.msg = r.stale ? 'The design changed while checking. Check again.' : plainWhy((r.why || ['no answer'])[0]).text; return redo(); }
      m.msg = ''; m.sure = sure;
      m.rows = sets.map((x, i) => ({ u: x.u, v: x.v, pairs: x.pairs.map((p, j) => ({ a: p.a, b: p.b, ...r.sets[i][j] })) }));
      const hit = m.rows.find(p => p.pairs.some(bad));
      if (hit) { m.sure = null; m.play = false; spin(); m.at = hit.u; }
      redo();
    };
    async function certify(s, others) {
      const d = unitv(m.axis.d);
      if (m.kind !== 'turn' || Math.abs(Math.abs(d[2]) - 1) > 1e-12) return null;
      const w = s.map(x => x * Math.sign(d[2])).sort((a, b) => a - b), o = m.axis.o;
      const all = await Promise.all(m.bodies.flatMap(p => others.map(b => query(['asm', 'swing', 'm', 'f', nice(o[0]), nice(o[1]), nice(w[0]), nice(w[1]), `(assembly (inst f ${b} 0 0 0 0) (inst m ${p.node} 0 0 0 0) (fix 1 f) (fix 2 m))`], 60000))));
      const v = all.map(r => r.out.match(/clearance \[(\S+), (\S+)\] over the whole range.*verdict=clearance status=certified/));
      return v.every(Boolean) ? { lo: Math.min(...v.map(x => +x[1])) } : null;
    }
    async function keep() {
      const s = span(), pose = poseOf(m.kind, m.axis, s[0] + (s[1] - s[0]) * m.at, k.turns), ps = m.bodies.map(p => p.node), what = m.kind === 'turn' ? 'turn' : 'slide';
      const steps = [];
      for (const body of ps) {
        const from = steps.length, form = f => { const at = steps.length, base = ids => at > from ? ids[at - 1] : body; steps.push({ make: ids => f(base(ids)), mat: 'same', base }); };
        pose.turns.forEach(([ax, a]) => form(b => `(rotate ${b} ${ax} ${nice(a)})`));
        if (Math.hypot(...pose.t) > 1e-9) form(b => `(move ${b} ${pose.t.map(nice).join(' ')} 0)`);
      }
      if (!steps.length) return toast('The bodies are already there');
      t.close();
      const r = await wb.many(steps, `${what} ${ps.length === 1 ? wb.bodyName(ps[0]) : `${ps.length} bodies`}`);
      if (!r.ok) toast('The bodies were not moved', 'bad', plainWhy((r.why || [r.out])[0]).text);
    }
    c.still(); next(); redo();
  };
}
