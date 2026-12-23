import { icon } from './icons.js';
import { esc } from './api.js';

const $ = id => document.getElementById(id);
export function toast(text, kind = '', more = '') {
  const t = document.createElement('div');
  t.className = `toast ${kind}`; t.innerHTML = `<b>${esc(text)}</b>${more ? `<span>${esc(more)}</span>` : ''}`;
  $('toasts').append(t);
  while ($('toasts').children.length > 3) $('toasts').firstChild.remove();
  setTimeout(() => { t.classList.add('bye'); setTimeout(() => t.remove(), 300); }, kind === 'bad' ? 7000 : 2600);
}
let shut = null;
export function modal({ title, body, ok = 'OK', run, wide = false, cancel = 'Cancel', open }) {
  if (shut) shut();
  const m = $('modal');
  m.innerHTML = `<div class="sheet${wide ? ` ${wide === true ? 'wide' : wide}` : ''}" role="dialog" aria-label="${esc(title)}"><header><h3>${esc(title)}</h3><button class="x" title="Close">${icon('close')}</button></header><div class="mb">${body}</div><div class="merr"></div><footer>${cancel ? `<button data-m="no">${esc(cancel)}</button>` : ''}${ok ? `<button data-m="ok" class="go">${esc(ok)}</button>` : ''}</footer></div>`;
  m.hidden = false;
  const box = m.firstChild, close = () => { m.hidden = true; m.innerHTML = ''; removeEventListener('keydown', key, true); shut = null; };
  const go = async () => { const b = box.querySelector('[data-m=ok]'); if (b) b.disabled = true; let r; try { r = run ? await run(box) : null; } catch (e) { r = e.message; } if (typeof r === 'string') { box.querySelector('.merr').textContent = r; if (b) b.disabled = false; } else close(); };
  const key = e => { if (e.key === 'Escape') { e.stopPropagation(); e.preventDefault(); close(); } if (e.key === 'Enter' && ok && !/^(TEXTAREA|BUTTON)$/.test(e.target.tagName)) { e.stopPropagation(); e.preventDefault(); go(); } };
  addEventListener('keydown', key, true);
  m.onpointerdown = e => { if (e.target === m) close(); };
  box.querySelector('.x').onclick = close;
  box.querySelectorAll('[data-m]').forEach(b => { b.onclick = b.dataset.m === 'ok' ? go : close; });
  shut = close;
  if (open) open(box, close);
  const i = box.querySelector('input:not([type=checkbox]):not([type=range]),select'); if (i) { i.focus(); if (i.select) i.select(); }
  return close;
}
export function menu(x, y, items, up = false) {
  const m = $('ctx');
  m.innerHTML = items.filter(Boolean).map((a, i) => a === '-' ? '<hr>' : a.head ? `<h5>${esc(a.head)}</h5>` : `<button data-i="${i}"${a.off ? ' disabled' : ''}>${icon(a.icon || 'box')}<span>${esc(a.name)}</span>${a.key ? `<kbd>${esc(a.key)}</kbd>` : ''}</button>`).join('');
  const list = items.filter(Boolean);
  m.hidden = false;
  const r = m.getBoundingClientRect();
  m.style.left = `${Math.max(6, Math.min(x, innerWidth - r.width - 6))}px`; m.style.top = `${Math.max(6, up ? y - r.height : Math.min(y, innerHeight - r.height - 6))}px`;
  const off = e => { if (e && m.contains(e.target)) return; close(); }, esc_ = e => { if (e.key === 'Escape') { e.stopPropagation(); close(); } };
  const close = () => { m.hidden = true; removeEventListener('pointerdown', off, true); removeEventListener('keydown', esc_, true); };
  addEventListener('pointerdown', off, true); addEventListener('keydown', esc_, true);
  m.querySelectorAll('button').forEach(b => { b.onclick = () => { close(); list[+b.dataset.i].run(); }; });
}

const TABS = ['Model', 'Assembly', 'Inspect', 'Simulate', 'Output'];
export function commands(list, busy) {
  const by = new Map(list.map(k => [k.id, k])), bar = $('ribbon'), pal = $('palette');
  let tab = localStorage.getItem('bc.tab') || 'Model', seen = '';
  if (!TABS.includes(tab)) tab = 'Model';
  const can = k => !busy() && (!k.when || k.when());
  const run = k => { if (busy()) return toast('Still working on the last change'); if (k.when && !k.when()) return toast(k.need || `${k.label} is not available yet`); k.run(); };
  const tip = k => `${k.label}${k.key ? `  (${k.key})` : ''}\n${k.hint || ''}`;
  const squeeze = () => { const g = bar.querySelector('.groups'); if (!g) return; for (const k of ['', 'fit1', 'fit2']) { g.className = `groups ${k}`; if (g.scrollWidth <= g.clientWidth) return; } };
  addEventListener('resize', squeeze);
  function draw() {
    const now = tab + list.map(k => can(k) ? 1 : 0).join('') + list.map(k => k.on && k.on() ? 1 : 0).join('');
    if (now === seen) return;
    seen = now;
    const mine = list.filter(k => k.tab === tab), groups = [...new Set(mine.map(k => k.group))];
    bar.innerHTML = `<div class="tabs" role="tablist">${TABS.map(t => `<button data-tab="${t}" role="tab" class="${t === tab ? 'on' : ''}">${t}</button>`).join('')}</div>
      <div class="groups">${groups.map(g => `<div class="rg"><div class="rb">${mine.filter(k => k.group === g).map(k => `<button data-cmd="${k.id}" class="${k.on && k.on() ? 'on' : ''}${k.more ? ' more' : ''}"${can(k) ? '' : ' data-off'} title="${esc(tip(k))}">${icon(k.icon)}<span>${esc(k.short || k.label)}</span></button>`).join('')}</div><label>${esc(g)}</label></div>`).join('')}</div>`;
    bar.querySelectorAll('[data-tab]').forEach(b => { b.onclick = () => { tab = b.dataset.tab; localStorage.setItem('bc.tab', tab); seen = ''; draw(); }; });
    bar.querySelectorAll('[data-cmd]').forEach(b => { b.onclick = () => { const k = by.get(b.dataset.cmd); if (k.more && can(k)) { const r = b.getBoundingClientRect(); return menu(r.left, r.bottom + 4, k.more()); } run(k); }; });
    squeeze();
  }
  const flat = () => list.flatMap(k => k.more ? k.more().filter(m => m && m !== '-' && !m.head).map(m => ({ label: m.name, icon: m.icon, group: k.label, hint: k.hint, run: m.run, when: k.when, need: k.need })) : [k]);
  let at = 0, hits = [];
  function search(open = true) {
    pal.hidden = !open;
    if (!open) return;
    pal.innerHTML = `<div class="pb">${icon('search')}<input id="pal-in" placeholder="Search every command" spellcheck="false" autocomplete="off"></div><div class="pl" id="pal-list"></div>`;
    const i = $('pal-in');
    const paint = () => { $('pal-list').innerHTML = hits.map((k, n) => `<button data-h="${n}" class="${n === at ? 'on' : ''}"${can(k) ? '' : ' data-off'}>${icon(k.icon)}<span>${esc(k.label)}<small>${esc(k.hint || '')}</small></span><em>${esc(k.group || '')}</em>${k.key ? `<kbd>${esc(k.key)}</kbd>` : ''}</button>`).join('') || '<div class="none">No command has that name</div>'; $('pal-list').querySelectorAll('[data-h]').forEach(b => { b.onclick = () => { search(false); run(hits[+b.dataset.h]); }; }); const o = $('pal-list').querySelector('.on'); if (o) o.scrollIntoView({ block: 'nearest' }); };
    const find = () => { const q = i.value.trim().toLowerCase().split(/\s+/).filter(Boolean), rank = k => { const l = k.label.toLowerCase(), h = `${l} ${(k.words || '').toLowerCase()} ${(k.hint || '').toLowerCase()}`.split(/[^a-z0-9]+/); if (!q.every(w => h.some(x => x.startsWith(w)))) return 0; return (q.length && l.startsWith(q[0]) ? 8 : 0) + (q.every(w => l.includes(w)) ? 4 : 0) + (can(k) ? 1 : 0) + 1; }; hits = flat().map(k => ({ k, r: rank(k) })).filter(x => x.r).sort((a, b) => b.r - a.r).map(x => x.k).slice(0, 40); at = 0; paint(); };
    i.oninput = find;
    i.onkeydown = e => { e.stopPropagation(); if (e.key === 'ArrowDown') { at = Math.min(hits.length - 1, at + 1); paint(); e.preventDefault(); } if (e.key === 'ArrowUp') { at = Math.max(0, at - 1); paint(); e.preventDefault(); } if (e.key === 'Enter' && hits[at]) { search(false); run(hits[at]); } if (e.key === 'Escape') search(false); };
    i.onblur = () => setTimeout(() => search(false), 180);
    find(); i.focus();
  }
  function key(e) {
    const k = `${e.ctrlKey || e.metaKey ? 'Ctrl+' : ''}${e.shiftKey ? 'Shift+' : ''}${e.key.length === 1 ? e.key.toUpperCase() : e.key}`;
    if (k === 'Ctrl+K' || k === '/') { search(); return true; }
    const c = list.find(x => x.key === k);
    if (!c) return false;
    run(c); return true;
  }
  const help = () => modal({ title: 'Keyboard and mouse', wide: true, ok: null, cancel: 'Close', body: `<div class="keys">${[['Commands', [['Search commands', 'Ctrl+K or /'], ...list.filter(k => k.key).map(k => [k.label, k.key])]], ['View', [['Orbit', 'Left drag'], ['Pan', 'Right or middle drag'], ['Zoom to the cursor', 'Wheel'], ['Fit', 'F'], ['Standard views', '0 to 6'], ['Perspective on or off', 'P'], ['Section', 'S'], ['Explode', 'E'], ['Measure', 'M']]], ['Selection', [['Bodies, faces, edges, vertices', 'G cycles'], ['Add to the selection', 'Ctrl+click'], ['Commands for what is under the cursor', 'Right click'], ['Hide the selection', 'H'], ['Show everything', 'U'], ['Clear', 'Esc']]], ['Sketch', [['Line, rectangle, circle, arc', 'L R C A'], ['Polygon, slot, point', 'P S O'], ['Trim, dimension', 'T D'], ['Construction', 'X'], ['Horizontal, vertical', 'H V'], ['Undo', 'Ctrl+Z']]]].map(([h, r]) => `<section><h4>${h}</h4>${r.map(([a, b]) => `<div><span>${esc(a)}</span><kbd>${esc(b)}</kbd></div>`).join('')}</section>`).join('')}</div>` });
  const show = t => { tab = t; seen = ''; draw(); };
  return { draw, search, key, help, run: id => run(by.get(id)), get: id => by.get(id), show, tab: () => tab };
}
