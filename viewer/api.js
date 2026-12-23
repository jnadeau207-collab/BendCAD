export const design = new URLSearchParams(location.search).get('d');
export const api = u => design ? `${u}${u.includes('?') ? '&' : '?'}d=${encodeURIComponent(design)}` : u;
export const get = async u => (await fetch(api(u))).json();
export const post = async (u, o = {}) => (await fetch(api(u), { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(o) })).json();
export const query = (args, timeout) => post('/api/query', { args: args.map(String), timeout });
export const esc = t => String(t).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
export const save = (blob, name) => { const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = name; a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 60000); };
export const b64 = async f => { const u = new Uint8Array(await f.arrayBuffer()); let s = ''; for (let i = 0; i < u.length; i += 32768) s += String.fromCharCode(...u.subarray(i, i + 32768)); return btoa(s); };
export const go = path => { location.href = `/?d=${encodeURIComponent(path)}`; };
