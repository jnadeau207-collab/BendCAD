import { spawn, spawnSync } from 'node:child_process';
import { createInterface } from 'node:readline';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { startLive, browser, ready, settle } from '../../tools/viewer/inspect.mjs';

export const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
export const BIN = process.env.BENDCAD_BIN || '/home/jesse/bc/bendcad';
const DIR = '/var/tmp/workbench-e2e';
const OUT = path.resolve(process.env.G7_OUT || path.join(ROOT, 'docs', 'receipts', 'g7'));
const onWin = process.platform === 'win32';
export const sh = (...a) => { const r = spawnSync(onWin ? 'wsl.exe' : a[0], onWin ? ['-e', ...a] : a.slice(1), { encoding: 'utf8', maxBuffer: 1 << 28 }); return (r.stdout || '') + (r.stderr || ''); };
export const cat = f => sh('cat', f);
export const wait = ms => new Promise(r => setTimeout(r, ms));

async function startHome(dir, port) {
  const srv = spawn(process.execPath, [path.join(ROOT, 'viewer', 'live.mjs'), '--port', String(port), '--bin', BIN, '--home', dir.replace(/\\/g, '/')], { stdio: ['ignore', 'pipe', 'inherit'] });
  await new Promise(r => srv.stdout.once('data', r));
  return { srv, url: `http://127.0.0.1:${port}/` };
}
export function mcp() {
  const p = spawn(process.execPath, [path.join(ROOT, 'tools', 'mcp', 'bendcad-mcp.mjs')], { env: { ...process.env, BENDCAD_BIN: BIN }, stdio: ['pipe', 'pipe', 'inherit'] });
  const hold = new Map();
  let id = 0;
  createInterface({ input: p.stdout }).on('line', l => { const m = JSON.parse(l), f = hold.get(m.id); hold.delete(m.id); if (f) f(m); });
  return { stop: () => p.kill(), tool: (name, args) => new Promise(r => { hold.set(++id, m => r({ ok: !m.error && !m.result.isError, text: m.error ? m.error.message : m.result.content[0].text })); p.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method: 'tools/call', params: { name, arguments: args } }) + '\n'); }) };
}

export async function journey(name, port, edits, body, home = false) {
  const dir = home ? fs.mkdtempSync(path.join(os.tmpdir(), 'bendcad-home-')) : null, design = `${DIR}/${name}-${Date.now()}.bcd`;
  fs.mkdirSync(OUT, { recursive: true });
  const rep = { gate: 'G7', journey: name, binary: BIN, kernel: sh('readlink', '-f', BIN).trim(), sha256: sh('sha256sum', BIN).split(' ')[0], design: edits, checks: [], shots: [], timings: {} };
  const chk = (what, ok, extra = {}) => { rep.checks.push({ name: what, ok: !!ok, ...extra }); console.log(`${ok ? 'PASS' : 'FAIL'} ${what}${ok ? '' : ' ' + JSON.stringify(extra).slice(0, 1200)}`); };
  sh('mkdir', '-p', DIR); sh(BIN, design, 'new');
  const ap = edits.length ? sh(BIN, design, 'apply', ...edits) : cat(design);
  chk(edits.length ? 'the fixture design is committed' : 'the design starts empty', edits.length ? /^committed/m.test(ap) : /^\(bendcad 1\)\s*$/.test(ap), { out: ap.slice(-600) });
  if (!rep.checks[0].ok) { process.exitCode = 1; return; }
  const live = home ? await startHome(dir, port) : await startLive(design, BIN, port), b = await browser(), agent = mcp();
  try {
    const page = await b.newPage({ viewport: { width: 1600, height: 1000 } }), errors = [];
    page.setDefaultTimeout(10000);
    page.on('pageerror', e => { errors.push(String(e)); if (process.env.G7_LOUD) console.log(String(e.stack || e)); });
    page.on('console', m => { if (m.type() === 'error') errors.push(m.text()); });
    const shot = async (n, note) => { await page.waitForFunction(() => !window.bcv.live().doc.parts.length || document.body.dataset.fine === document.body.dataset.rev, null, { timeout: 20000 }); await settle(page, 400); await page.screenshot({ path: path.join(OUT, n + '.png') }); rep.shots.push({ file: n + '.png', note }); };
    const L = () => page.evaluate(() => window.bcv.live());
    const idle = () => page.waitForFunction(() => !window.bcv.live().busy, null, { timeout: 60000 });
    const until = async (f, arg, what) => { try { await page.waitForFunction(f, arg, { timeout: 20000 }); return true; } catch { chk('timed out: ' + what, false); return false; } };
    if (!home) await ready(page, live.url);
    await body({ dir, page, chk, shot, rep, L, idle, until, design, agent, live, browser: b });
    chk('no page or console errors', !errors.length, { errors: errors.slice(0, 5) });
  } catch (e) { chk('the journey ran to its end', false, { error: String(e && e.stack || e) }); } finally {
    await b.close(); live.srv.kill(); agent.stop();
    sh('rm', '-f', design);
    if (dir) fs.rmSync(dir, { recursive: true, force: true });
  }
  rep.passed = rep.checks.filter(c => c.ok).length; rep.total = rep.checks.length;
  fs.writeFileSync(path.join(OUT, name + '.json'), JSON.stringify(rep, null, 1) + '\n');
  console.log(`${name}: ${rep.passed}/${rep.total} pass`);
  process.exitCode = rep.passed === rep.total ? 0 : 1;
}
