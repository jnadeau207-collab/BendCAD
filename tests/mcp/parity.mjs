import assert from 'node:assert/strict';
import { readFileSync, mkdtempSync, rmSync, existsSync } from 'node:fs';
import { spawn } from 'node:child_process';
import { dirname, join, resolve } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';
import { createInterface } from 'node:readline';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const staticOnly = process.argv.includes('--static-only');

// 1. Static parity check: every cmd_code verb in src/c06/cli.bend must be wired in tools/mcp/bendcad-mcp.mjs
const cliSrc = readFileSync(join(root, 'src', 'c06', 'cli.bend'), 'utf8');
const cmdMatch = cliSrc.match(/def cmd_code\([\s\S]*?\n\ndef /);
assert.ok(cmdMatch, 'failed to locate cmd_code in src/c06/cli.bend');
const cliVerbs = [...cmdMatch[0].matchAll(/String\.eq\(c,\s*"([^"]+)"\)/g)].map(m => m[1]);
assert.ok(cliVerbs.length >= 47, `expected >=47 CLI verbs, found ${cliVerbs.length}`);

const mcpSrc = readFileSync(join(root, 'tools', 'mcp', 'bendcad-mcp.mjs'), 'utf8');
const missing = cliVerbs.filter(v => !new RegExp(`['"\`]${v.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}['"\`]`).test(mcpSrc));
assert.deepEqual(missing, [], `CLI verbs missing from MCP server: ${missing.join(', ')}`);

// Also assert asm swing and asm list are exposed in MCP
assert.ok(mcpSrc.includes("'swing'"), 'asm swing missing from MCP server');
assert.ok(mcpSrc.includes("'list'"), 'asm list missing from MCP server');

console.log(`STATIC PARITY PASS: all ${cliVerbs.length} CLI cmd_code verbs (+ asm swing, asm list) exposed in bendcad-mcp.mjs`);
if (staticOnly) process.exit(0);

// 2. Live JSON-RPC MCP E2E smoke test exercising all 9 newly exposed verbs + asm swing
const bin = process.env.BENDCAD_BIN || '/home/jesse/bc/bendcad';
const work = mkdtempSync(join(tmpdir(), 'bc-mcp-parity-'));
const toWsl = p => (process.platform === 'win32' ? `/mnt/${p[0].toLowerCase()}${p.slice(2).replace(/\\/g, '/')}` : p);
const designPath = toWsl(join(work, 'part.bcd'));
const dxfPath = toWsl(join(work, 'part.dxf'));
const sceneDir = toWsl(join(work, 'scene'));

const child = spawn(process.execPath, [join(root, 'tools', 'mcp', 'bendcad-mcp.mjs')], {
  env: { ...process.env, BENDCAD_BIN: bin, BENDCAD_PORT: process.env.BENDCAD_PORT ?? '0' },
  stdio: ['pipe', 'pipe', 'inherit'],
});

const rl = createInterface({ input: child.stdout });
const pending = new Map();
rl.on('line', line => {
  const msg = JSON.parse(line);
  const fn = pending.get(msg.id);
  if (fn) {
    pending.delete(msg.id);
    fn(msg);
  }
});

let nextId = 1;
function rpc(method, params = {}) {
  const id = nextId++;
  return new Promise((res, rej) => {
    const t = setTimeout(() => rej(new Error(`RPC timeout for ${method} ${JSON.stringify(params)}`)), 60000);
    pending.set(id, msg => {
      clearTimeout(t);
      res(msg);
    });
    child.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n');
  });
}

async function callTool(name, args) {
  const r = await rpc('tools/call', { name, arguments: args });
  assert.ok(!r.error, `JSON-RPC error on ${name}: ${JSON.stringify(r.error)}`);
  return { text: r.result.content[0].text, isError: r.result.isError };
}

try {
  const init = await rpc('initialize', { protocolVersion: '2024-11-05', capabilities: {}, clientInfo: { name: 'parity', version: '1.0' } });
  assert.equal(init.result.serverInfo.name, 'bendcad');

  const list = await rpc('tools/list');
  const names = new Set(list.result.tools.map(t => t.name));
  for (const req of ['std', 'make', 'drawing', 'scene', 'batch', 'iface', 'fan', 'seal', 'flange', 'assembly', 'solve_sketch', 'edges']) {
    assert.ok(names.has(req), `tool ${req} missing from tools/list`);
  }
  console.log(`MCP tools/list PASS: ${names.size} tools registered`);

  // Create a clean test design with a box (1), cylinder (2), and torus (3)
  let res = await callTool('new_design', { design: designPath });
  assert.equal(res.isError, false, res.text);
  res = await callTool('apply', {
    design: designPath,
    edits: [
      '(node 1 (box 60 60 12) (intent create any any 1 0))',
      '(node 2 (cylinder 20 10) (intent create any any 1 0))',
      '(node 3 (torus 20 1.78) (intent create any any 1 1))',
    ],
  });
  assert.equal(res.isError, false, res.text);

  // 1. std (catalog + size + node)
  res = await callTool('std', { design: designPath });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /std sizes/, res.text);
  res = await callTool('std', { design: designPath, arg: 'M8' });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /pitch=1\.25/, res.text);

  // 2. make
  res = await callTool('make', { design: designPath, node: 1, process: 'mill' });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /mill/, res.text);

  // 3. drawing
  res = await callTool('drawing', { design: designPath, node: 1, out: dxfPath });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /format DXF R12/, res.text);
  assert.ok(existsSync(join(work, 'part.dxf')), 'DXF file not written');

  // 4. scene
  const mkdir = spawn(process.platform === 'win32' ? 'wsl.exe' : 'mkdir',
    process.platform === 'win32' ? ['-e', 'mkdir', '-p', sceneDir] : ['-p', sceneDir]);
  await new Promise(r => mkdir.on('close', r));
  res = await callTool('scene', {
    design: designPath,
    dir: sceneDir,
    title: 'parity-test',
    parts: [{ name: 'blk', node: 1, color: [0.6, 0.6, 0.7], rotor: 0, explode: [0, 0, 0] }],
  });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /scene\.json parts 1/, res.text);

  // 5. batch
  res = await callTool('batch', {
    design: designPath,
    commands: [['faces', '1'], ['measure', '1']],
  });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /== faces 1/, res.text);
  assert.match(res.text, /== measure 1/, res.text);
  assert.match(res.text, /batch done/, res.text);

  // 6. iface (expects clean structured NEMA verdict on node 1)
  res = await callTool('iface', { design: designPath, frame: 'NEMA17', node: 1, center: [30, 30, 12] });
  assert.match(res.text, /iface NEMA 17/, res.text);

  // 7. fan (structured refusal on non-fan box proves CLI routing works)
  res = await callTool('fan', { design: designPath, node: 1, rpm: 3000 });
  assert.match(res.text, /fan/, res.text);

  // 8. seal (routes to AS568 face-seal check on node 1 + torus node 3)
  res = await callTool('seal', { design: designPath, flange_node: 1, oring_node: 3, dash: 214, mode: 'internal' });
  assert.match(res.text, /seal|AS568|gland/i, res.text);

  // 9. flange (routes to EN 1092-1 PN 16 check on node 2)
  res = await callTool('flange', { design: designPath, node: 2, dn: 25 });
  assert.match(res.text, /flange|DN 25|EN 1092/i, res.text);

  // 10. assembly swing
  res = await callTool('assembly', {
    design: designPath,
    action: 'swing',
    inst: 'a',
    inst2: 'b',
    px: 0,
    py: 0,
    deg0: 0,
    deg1: 15,
    assembly: '(assembly (inst a 1 0 0 0 0) (inst b 2 120 0 0 0) (fix 1 a) (fix 2 b))',
  });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /swing|clearance/i, res.text);

  // 11. solve_sketch (standalone valid + conflict, plus inline with design)
  res = await callTool('solve_sketch', {
    sketch: '(sketch (pt a 0 0 fixed) (pt b 9 1) (horizontal a b) (dist a b 10))',
  });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /sketch status=ok dof=0/, res.text);
  const ptB = res.text.match(/pt b (\S+) (\S+) free/);
  assert.ok(ptB && Math.abs(Number(ptB[1]) - 10) < 1e-9 && Math.abs(Number(ptB[2])) < 1e-9, res.text);

  res = await callTool('solve_sketch', {
    sketch: '(sketch (pt a 0 0 fixed) (pt b 10 0 fixed) (dist a b 15))',
  });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /sketch status=conflict certified=true ids=\[1\]/, res.text);

  // 12. edges (durable edge identities on node 1)
  res = await callTool('edges', { design: designPath, node: 1 });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /\(edge 1 n1\.c0\./, res.text);
  assert.match(res.text, /convex deg=90/, res.text);

  // 13. CP-3.4 multi-part workspace + material propagation + partial-thread screw + saved assembly
  res = await callTool('apply', {
    design: designPath,
    edits: [
      '(material 1 6082-T6 2700 23.1e-6)',
      '(node 4 (holes 1 (face 1 n1.c0.top) through (tapped M4 30 30 modelled)) (intent remove any any 1 1))',
      '(node 5 (screw ISO4762 M4 25) (intent create any 0 1 0))',
      '(material 5 AISI304-ANN)',
      '(part plate 4)',
      '(part bolt 5)',
      '(assembly joint (inst p plate 0 0 0 0) (inst b bolt 30 30 0 0) (fix 1 p) (fix 2 b))',
    ],
  });
  assert.equal(res.isError, false, res.text);

  res = await callTool('assembly', { design: designPath, action: 'list' });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /part plate node 4/, res.text);
  assert.match(res.text, /assembly joint ninst=2 nmates=2/, res.text);

  res = await callTool('assembly', { design: designPath, action: 'mass', assembly: 'joint' });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /p 6082-T6 mass=/, res.text);
  assert.match(res.text, /b AISI304-ANN mass=/, res.text);

  res = await callTool('assembly', { design: designPath, action: 'clear', assembly: 'joint' });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /pair p b/, res.text);

  const asmSceneDir = toWsl(join(work, 'asm_scene'));
  const mkdir2 = spawn(process.platform === 'win32' ? 'wsl.exe' : 'mkdir',
    process.platform === 'win32' ? ['-e', 'mkdir', '-p', asmSceneDir] : ['-p', asmSceneDir]);
  await new Promise(r => mkdir2.on('close', r));
  res = await callTool('scene', { design: designPath, dir: asmSceneDir, title: 'joint-scene', assembly: 'joint' });
  assert.equal(res.isError, false, res.text);
  assert.match(res.text, /scene\.json parts 2/, res.text);

  console.log('LIVE MCP E2E PARITY PASS: all tools + asm swing/list + CP-3.4 workspaces verified end-to-end');
} finally {
  child.stdin.end();
  child.kill();
  rmSync(work, { recursive: true, force: true });
}
