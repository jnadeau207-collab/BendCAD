import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { ROOT, BIN, sh } from './lib.mjs';

const NAMES = ['shared', 'select', 'tree', 'sketch', 'gizmo', 'copilot', 'workflow', 'draw', 'mirror', 'loft', 'sweep', 'desk'], OUT = path.join(ROOT, 'docs', 'receipts', 'g7'), TIMED = ['select', 'gizmo'], todo = NAMES.filter(n => !TIMED.includes(n)), t0 = Date.now();
const run = name => new Promise(res => {
  const p = spawn(process.execPath, [path.join(ROOT, 'tests', 'workbench', name + '.mjs')], { env: { ...process.env, BENDCAD_BIN: BIN } }), out = [];
  p.stdout.on('data', d => out.push(d)); p.stderr.on('data', d => out.push(d));
  const t = setTimeout(() => p.kill(), 120000);
  p.on('close', code => { clearTimeout(t); const s = Buffer.concat(out).toString(); s.split('\n').filter(l => /^FAIL|Error/.test(l)).forEach(l => console.log(`${name}: ${l.slice(0, 600)}`)); res([name, code]); });
});
fs.mkdirSync(OUT, { recursive: true });
for (const n of NAMES) fs.rmSync(path.join(OUT, n + '.json'), { force: true });
const codes = {};
for (const n of TIMED) codes[n] = (await run(n))[1];
await Promise.all([0, 1, 2].map(async () => { while (todo.length) { const [n, c] = await run(todo.shift()); codes[n] = c; } }));
const sha = sh('sha256sum', BIN).split(' ')[0];
const journeys = NAMES.map(n => { let r = null; try { r = JSON.parse(fs.readFileSync(path.join(OUT, n + '.json'))); } catch {} return { journey: n, exit: codes[n], passed: r ? r.passed : 0, total: r ? r.total : 0, sha256: r && r.sha256, clean: !!r && r.checks.some(c => c.name === 'no page or console errors' && c.ok), shots: r ? r.shots.map(s => s.file) : [], timings: r ? r.timings : {} }; });
const pass = journeys.every(j => j.exit === 0 && j.total > 0 && j.passed === j.total && j.clean && j.sha256 === sha && j.shots.every(s => fs.existsSync(path.join(OUT, s))));
fs.writeFileSync(path.join(OUT, 'e2e.json'), JSON.stringify({ gate: 'G7', pass, binary: sh('readlink', '-f', BIN).trim(), sha256: sha, seconds: Math.round((Date.now() - t0) / 1000), checks: journeys.reduce((s, j) => s + j.total, 0), journeys }, null, 1) + '\n');
for (const j of journeys) console.log(`${j.passed === j.total && j.exit === 0 ? 'PASS' : 'FAIL'} ${j.journey} ${j.passed}/${j.total}`);
console.log(`G7 ${pass ? 'PASS' : 'FAIL'} in ${Math.round((Date.now() - t0) / 1000)} s`);
process.exitCode = pass ? 0 : 1;
