import { icon } from './icons.js';
import { modal, menu, toast } from './chrome.js';
import { api, b64, design, esc, get, go, post, save } from './api.js';
import { merged } from './features.js';

const ago = t => { const s = (Date.now() - t) / 1000; return s < 60 ? 'just now' : s < 3600 ? `${Math.floor(s / 60)} min ago` : s < 86400 ? `${Math.floor(s / 3600)} h ago` : new Date(t).toLocaleDateString(undefined, { day: 'numeric', month: 'short', year: 'numeric' }); };
export const tidy = t => { const m = t.match(/^apply (.*)$/s), ns = m ? [...m[1].matchAll(/\(node \d+ \((\S+)/g)].map(x => x[1]) : []; return m ? ns.length ? `${ns.length} feature${ns.length > 1 ? 's' : ''}: ${[...new Set(ns)].join(', ')}` : 'Settings changed' : t[0].toUpperCase() + t.slice(1); };
export const cards = items => items.map((f, i) => `<div class="card" data-c="${i}" tabindex="0"><div class="th">${f.thumb ? `<img src="${f.thumb}" alt="">` : icon('box')}</div><div class="ct"><b>${esc(f.name)}</b><span>${f.nodes} feature${f.nodes === 1 ? '' : 's'} · ${ago(f.at)}</span></div><button class="cm" data-cm="${i}" title="More">${icon('more')}</button></div>`).join('');
export const pickFile = accept => new Promise(r => { const i = document.createElement('input'); i.type = 'file'; i.accept = accept; i.onchange = () => r(i.files[0] || null); i.click(); });
export async function bring(f, note = toast) {
  note(`Opening ${f.name}`);
  const r = await post('/api/files/import', { name: f.name, data: await b64(f) });
  if (!r.ok) note(`${f.name} was not opened`, 'bad', r.out);
  return r;
}
export const ACCEPT = '.bcd,.step,.stp,.bcad';
export function naming(title, name, ok, run) { return modal({ title, ok, body: `<label class="fld"><span>Name</span><input id="nm" value="${esc(name)}" spellcheck="false" autocomplete="off"></label>`, run: async b => { const n = b.querySelector('#nm').value.trim(); if (!n) return 'Enter a name'; const r = await run(n); return r && r.ok === false ? r.out : null; } }); }
export const trashing = (f, then) => modal({ title: `Delete ${f.name}?`, ok: 'Delete', body: `<p>The design moves to the .trash folder beside your designs. You can put it back from there.</p>`, run: async () => { const r = await post('/api/files/trash', { path: f.path }); if (!r.ok) return r.out; then(); } });

export function files(c) {
  const { live, wb } = c, here = () => live.doc.file, title = () => live.doc.name;
  const F = {};
  F.create = async () => { const r = await post('/api/files/new', {}); if (r.ok) go(r.path); else toast('No design was made', 'bad', r.out); };
  F.browse = (head = 'Open a design', pick = f => go(f.path)) => modal({ title: head, wide: true, ok: null, body: '<div class="cards" id="mc"><div class="none">Loading</div></div>', open: async (b, close) => { const r = await get('/api/files'), items = r.items.filter(f => f.path !== here()), el = b.querySelector('#mc'); el.innerHTML = cards(items) || '<div class="none">No other designs yet</div>'; el.querySelectorAll('.card').forEach(k => { k.onclick = () => { close(); pick(items[+k.dataset.c]); }; k.onkeydown = e => { if (e.key === 'Enter') k.onclick(); }; }); el.querySelectorAll('.cm').forEach(k => k.remove()); } });
  F.copy = () => naming('Save a copy', `${title()} copy`, 'Save copy', async n => { const r = await post('/api/files/copy', { path: here(), name: n }); if (r.ok) go(r.path); return r; });
  F.rename = () => naming('Rename the design', title(), 'Rename', async n => { if (n === title()) return { ok: true }; const r = await post('/api/files/rename', { path: here(), name: n }); if (r.ok) go(r.path); return r; });
  F.bring = async () => { const f = await pickFile(ACCEPT); if (f) { const r = await bring(f); if (r.ok) go(r.path); } };
  F.insert = () => F.browse('Insert a design into this one', async f => {
    const o = await (await fetch(`/api/doc?d=${encodeURIComponent(f.path)}`)).json();
    if (!o.nodes || !o.nodes.length) return toast(`${f.name} has no bodies`, 'bad');
    const m = merged(live.doc, o), many = o.parts.length > 1, r = await c.apply([...m.edits, ...m.ids.filter(id => !o.tags[id]?.body).map((id, i) => `(tag ${id} body ${encodeURIComponent(f.name + (many ? ` ${i + 1}` : '')).replace(/[()']/g, x => '%' + x.charCodeAt(0).toString(16))})`)], `insert ${f.name}`);
    if (r.ok) toast(`Inserted ${f.name}`, 'ok'); else toast(`${f.name} was not inserted`, 'bad', (r.why || [])[0]);
  });
  const FMT = [['step', 'STEP', 'Exact solid for any CAD or CAM system'], ['3mf', '3MF', 'Mesh with units, for 3D printing'], ['stl', 'STL', 'Plain mesh, for 3D printing'], ['obj', 'OBJ', 'Mesh for rendering'], ['dxf', 'DXF drawing', 'Three dimensioned views on a sheet'], ['flat', 'DXF flat pattern', 'Unfolded sheet metal outline'], ['bcad', 'BendCAD solid', 'Exact solid without its history']];
  F.export = (start = 'step') => {
    const parts = live.doc.parts, sel = [...c.st.sel][0], has = parts.length > 0;
    if (!has) return toast('There is no body to export');
    let fmt = start;
    modal({ title: 'Export', ok: 'Export', wide: false, body: `<label class="fld"><span>Body</span><select id="xb">${parts.map(p => `<option value="${p}"${sel && sel.node === p ? ' selected' : ''}>${esc(wb.bodyName(p))}</option>`).join('')}${parts.length > 1 ? '<option value="all">Every body, one file each</option>' : ''}</select></label><div class="fmts">${FMT.map(([k, n, h]) => `<button data-x="${k}" class="${k === fmt ? 'on' : ''}"><b>${n}</b><span>${h}</span></button>`).join('')}</div><label class="fld" id="xq"><span>Mesh quality</span><select id="xqs"><option value="1">Standard, within 1 mm</option><option value="2" selected>Fine, within 0.25 mm</option><option value="3">Manufacturing, within 0.05 mm</option></select></label>`,
      open: b => { const q = () => { b.querySelector('#xq').hidden = !['stl', '3mf', 'obj'].includes(fmt); }; b.querySelectorAll('[data-x]').forEach(k => { k.onclick = () => { fmt = k.dataset.x; b.querySelectorAll('[data-x]').forEach(z => z.classList.toggle('on', z === k)); q(); }; }); q(); },
      run: async b => {
        const v = b.querySelector('#xb').value, which = v === 'all' ? parts : [+v], quality = b.querySelector('#xqs').value, err = b.querySelector('.merr');
        for (const p of which) {
          err.textContent = `Writing ${wb.bodyName(p)}`;
          const r = await fetch(api('/api/export'), { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ node: p, format: fmt, quality }) });
          if (!r.ok) return `${wb.bodyName(p)}: ${(await r.json()).out}`;
          save(await r.blob(), `${title()}${parts.length > 1 ? ` - ${wb.bodyName(p)}` : ''}.${r.headers.get('x-ext')}`);
        }
        toast(`Exported ${which.length === 1 ? wb.bodyName(which[0]) : `${which.length} bodies`} as ${FMT.find(f => f[0] === fmt)[1]}`, 'ok');
      } });
  };
  F.history = () => { const h = live.doc.history, by = { person: 'you', agent: 'the assistant', file: 'another program' }; modal({ title: 'Version history', ok: null, cancel: 'Close', wide: true, body: `<div class="hist">${h.items.map((i, k) => ({ i, k })).reverse().map(({ i, k }) => `<div class="hv${k === h.cur ? ' now' : ''}"><span title="${esc(i.label)}">${esc(tidy(i.label))}</span><i>${esc(by[i.by] || i.by || '')} · ${new Date(i.at).toLocaleString(undefined, { dateStyle: 'medium', timeStyle: 'short' })}</i>${k === h.cur ? '<em>current</em>' : `<button data-rev="${esc(i.rev)}">Restore</button>`}</div>`).join('')}</div>`, open: (b, close) => b.querySelectorAll('[data-rev]').forEach(k => { k.onclick = async () => { close(); const r = await c.restore(k.dataset.rev); if (r.ok) toast('Version restored', 'ok'); }; }) }); };
  F.menu = el => { const r = el.getBoundingClientRect(); menu(r.left, r.bottom + 4, [
    { name: 'New design', icon: 'file', run: F.create }, { name: 'Open', icon: 'folder', key: 'Ctrl+O', run: () => F.browse() }, { name: 'Open a STEP or BendCAD file', icon: 'import', run: F.bring }, '-',
    { name: 'Save a copy', icon: 'copy', key: 'Ctrl+Shift+S', run: F.copy }, { name: 'Rename', icon: 'rename', run: F.rename }, { name: 'Version history', icon: 'history', run: F.history }, '-',
    { name: 'Export', icon: 'export', key: 'Ctrl+E', run: () => F.export() }, { name: 'All designs', icon: 'home', run: () => { location.href = '/'; } }
  ]); };
  F.drop = () => { addEventListener('dragover', e => e.preventDefault()); addEventListener('drop', async e => { e.preventDefault(); const f = e.dataTransfer.files[0]; if (!f) return; const r = await bring(f); if (r.ok) go(r.path); }); };
  F.known = !!design;
  return F;
}
