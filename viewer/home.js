import { icon } from './icons.js';
import { menu, toast } from './chrome.js';
import { get, go, post } from './api.js';
import { ACCEPT, bring, cards, naming, pickFile, trashing } from './files.js';

const $ = id => document.getElementById(id);
let all = [];
document.body.dataset.theme = localStorage.getItem('bc.theme') || 'night';
const make = async () => { const r = await post('/api/files/new', {}); if (r.ok) go(r.path); else toast('No design was made', 'bad', r.out); };
const take = async f => { const r = await bring(f); if (r.ok) go(r.path); };
function draw() {
  const q = $('hs').value.trim().toLowerCase(), items = all.filter(f => f.name.toLowerCase().includes(q));
  $('grid').innerHTML = (q ? '' : `<button class="card new" id="c-new"><div class="th">${icon('insert')}</div><div class="ct"><b>New design</b><span>Start from an empty space</span></div></button>`) + cards(items) || '<div class="none">No design has that name</div>';
  if ($('c-new')) $('c-new').onclick = make;
  document.querySelectorAll('.card[data-c]').forEach(k => {
    const f = items[+k.dataset.c], more = (x, y) => menu(x, y, [
      { name: 'Open', icon: 'folder', run: () => go(f.path) },
      { name: 'Rename', icon: 'rename', run: () => naming('Rename the design', f.name, 'Rename', async n => { const r = await post('/api/files/rename', { path: f.path, name: n }); if (r.ok) load(); return r; }) },
      { name: 'Duplicate', icon: 'copy', run: async () => { const r = await post('/api/files/copy', { path: f.path }); if (!r.ok) toast('No copy was made', 'bad', r.out); load(); } },
      '-', { name: 'Delete', icon: 'trash', run: () => trashing(f, load) }
    ]);
    k.onclick = e => { if (!e.target.closest('.cm')) go(f.path); };
    k.onkeydown = e => { if (e.key === 'Enter') go(f.path); };
    k.oncontextmenu = e => { e.preventDefault(); more(e.clientX, e.clientY); };
    k.querySelector('.cm').onclick = e => { const r = e.currentTarget.getBoundingClientRect(); more(r.left, r.bottom + 4); };
  });
}
async function load() { const r = await get('/api/files'); all = r.items || []; $('hdir').textContent = r.dir.replace(/^\/mnt\/([a-z])\//, (_, d) => `${d.toUpperCase()}:/`); draw(); document.body.dataset.ready = '1'; }
$('hs').oninput = draw;
$('h-new').onclick = make;
$('h-in').onclick = async () => { const f = await pickFile(ACCEPT); if (f) take(f); };
addEventListener('dragover', e => e.preventDefault());
addEventListener('drop', e => { e.preventDefault(); if (e.dataTransfer.files[0]) take(e.dataTransfer.files[0]); });
addEventListener('pageshow', e => { if (e.persisted) load(); });
load();
