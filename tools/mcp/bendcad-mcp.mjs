import { spawnSync } from 'node:child_process';
import { readFileSync, appendFileSync } from 'node:fs';
import { createInterface } from 'node:readline';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { workspace } from '../workspace/client.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const BIN = process.env.BENDCAD_BIN || '/home/jesse/bc/bendcad';
const LOG = process.env.BENDCAD_LOG || '';
const TIMEOUT = Number(process.env.BENDCAD_TIMEOUT_MS) || 600000;
const MAXN = process.env.BENDCAD_MAX_NODES || '';
const [WSL, PRE] = process.platform === 'win32' ? ['wsl.exe', ['-e', BIN]] : [BIN, []];
const REF = readFileSync(join(here, 'language.md'), 'utf8');
const CODES = {'invalid-input':1,'unsupported-op':2,'numerical-uncertainty':3,'nonconvergence':4,'cancelled':5,'resource-exhausted':6};

function withCap(args) {
  if (MAXN === '' || args[0] === 'geom') return args;
  return [args[0], '--max-nodes', MAXN, ...args.slice(1)];
}

function endState(r) {
  if (r.error && (r.error.code === 'ETIMEDOUT' || /timed?out/i.test(r.error.message || ''))) return 'timeout';
  if (r.status === null && r.signalCode) return 'signal';
  return 'exit';
}

function parseErr(text) {
  const diags = [];
  for (const ln0 of String(text).split('\n')) {
    let m;
    const pm = /^node (\d+): (.*)$/.exec(ln0);
    const ln = pm ? pm[2] : ln0;
    const pnode = pm ? Number(pm[1]) : null;
    if (ln.startsWith('{"node"')) {
      try {
        const o = JSON.parse(ln);
        if (o && o.ok === false) diags.push({node: o.node ?? null, ok: false, code: o.code ?? null, kind: o.kind ?? null, what: o.what ?? null, loc: o.loc ?? null, why: o.why ?? null, fix: o.fix ?? null});
      } catch {}
      continue;
    }
    if ((m = /^error (\S+) \| (.*?) @ (.*?) \| why: (.*?) \| fix: (.*)$/.exec(ln))) {
      diags.push({node: pnode, ok: false, code: CODES[m[1]] ?? null, kind: m[1], what: m[2], loc: m[3], why: m[4], fix: m[5]});
      continue;
    }
    if ((m = /^error (\S+) \| (.*?) \| why: (.*?) \| fix: (.*)$/.exec(ln))) {
      diags.push({node: pnode, ok: false, code: CODES[m[1]] ?? null, kind: m[1], what: m[2], loc: null, why: m[3], fix: m[4]});
      continue;
    }
    if ((m = /^refused (\S+) \| (.*)$/.exec(ln))) { diags.push({ok: false, code: null, kind: 'refused', why: m[1], raw: m[2]}); continue; }
    if ((m = /^error unknown command (.*)$/.exec(ln))) { diags.push({ok: false, code: null, kind: 'unknown-command', raw: m[1]}); continue; }
    if ((m = /^error: (.*)$/.exec(ln))) { diags.push({ok: false, code: null, kind: 'legacy', raw: m[1]}); continue; }
    if ((m = /^rejected: (.*)$/.exec(ln))) { diags.push({ok: false, code: null, kind: 'rejected', raw: m[1]}); continue; }
    if (ln0 === 'node failed') { diags.push({ok: false, code: null, kind: 'legacy', raw: ln0}); continue; }
  }
  return diags;
}

function cli(args) {
  const full = [...PRE, ...withCap(args)];
  const r = spawnSync(WSL, full, { encoding: 'utf8', timeout: TIMEOUT });
  return result(full, r.status, endState(r), r.signalCode, (r.stdout || '') + (r.stderr || ''));
}

function result(full, status, st, sig, out) {
  if (st === 'timeout') out += (out === '' || out.endsWith('\n') ? '' : '\n') + `error cancelled | mcp-timeout @ bendcad-mcp | why: cli-exceeded-timeout | fix: retry with a larger BENDCAD_TIMEOUT_MS (current ${TIMEOUT})\n`;
  if (st === 'signal') out += (out === '' || out.endsWith('\n') ? '' : '\n') + `error cancelled | mcp-signal @ bendcad-mcp | why: cli-killed-by-signal-${sig} | fix: retry the request\n`;
  if (LOG) {
    const rec = JSON.stringify({ t: new Date().toISOString(), args: full, status, out }) + '\n';
    try { appendFileSync(LOG, rec); } catch {}
  }
  const ok = status === 0 && st === 'exit' && !/^error|^node \d+: error|^node failed|rejected/m.test(out) && !/"ok":false/.test(out);
  return { ok, text: out.trim() || `exit ${status}`, diags: parseErr(out) };
}

const WS = process.env.BENDCAD_PORT === '0' ? null : workspace(BIN);

let turn = null;
async function call(args) {
  if (!WS) return cli(args);
  const full = [...PRE, ...withCap(args)];
  try {
    const r = await WS.call(withCap(args), { timeout: TIMEOUT, by: 'agent', turn: turn ? turn.id : undefined });
    return result(full, r.status, r.state, r.signal, r.out);
  } catch (e) { return result(full, null, 'signal', 'workspace-unreachable: ' + e.message, ''); }
}

async function travel(verb, a) {
  if (!WS) return { ok: false, text: 'error unsupported-op | history @ bendcad-mcp | why: BENDCAD_PORT=0 runs without the shared workspace | fix: unset BENDCAD_PORT', diags: [] };
  const r = verb === 'history' ? { ok: true, ...await WS.state(a.design) } : verb === 'restore' ? await WS.restore(a.design, a.rev, 'agent') : await WS[verb](a.design, 'agent');
  const rows = r.history.map((h, k) => `${k === r.cur ? '*' : ' '} ${h.rev} ${h.at} ${h.by} | ${h.label}`);
  return { ok: r.ok, text: [r.out, ...(verb === 'history' ? rows : [`now at ${r.rev}`])].filter(Boolean).join('\n'), diags: [] };
}

const design = { type: 'string', description: 'Design file path inside WSL, e.g. /home/jesse/work/bracket.bcd' };
const node = { type: 'integer', description: 'Node id' };

const tools = [
  { name: 'reference', description: 'The BendCAD design language: parameters, profiles, operations, faces, intents. Read this first.',
    inputSchema: { type: 'object', properties: {} }, run: () => ({ ok: true, text: REF, diags: [] }) },
  { name: 'new_design', description: 'Create an empty design file.',
    inputSchema: { type: 'object', properties: { design }, required: ['design'] }, run: a => call([a.design, 'new']) },
  { name: 'apply', description: 'Apply edits atomically. Each edit is (param NAME NOM [LO HI | CLASS]), (node ID OP INTENT), (material NODE GRADE [RHO CTE [E NU]]), (thread NODE NAME FACE DESIG CLASS Z0 Z1), (part NAME NODE), (delete-part NAME), (assembly NAME FORM...), (delete-assembly NAME) or (delete ID). Materials automatically propagate down feature chains (overrideable per node). The change is committed only if every node builds and meets its declared intent and every material/thread/part/assembly reference is valid; otherwise nothing changes and each failure is diagnosed.',
    inputSchema: { type: 'object', properties: { design, edits: { type: 'array', items: { type: 'string' }, description: 'One edit per string; a single string holding several edits is also accepted' } }, required: ['design', 'edits'] },
    run: a => call([a.design, 'apply', ...(typeof a.edits === 'string' ? [a.edits] : Array.isArray(a.edits) ? a.edits.map(String) : [])]) },
  { name: 'show', description: 'Print the design (parameters and nodes) as stored.',
    inputSchema: { type: 'object', properties: { design }, required: ['design'] }, run: a => call([a.design, 'show']) },
  { name: 'evaluate', description: 'Evaluate every node: measured effect, certified volume and area intervals, bounding box, entity counts, genus.',
    inputSchema: { type: 'object', properties: { design }, required: ['design'] }, run: a => call([a.design, 'eval']) },
  { name: 'diagnose', description: 'Structured failures of the design as JSON lines: one {"node","ok"} object per evaluated node; failures carry code, kind, what, loc, why and fix.',
    inputSchema: { type: 'object', properties: { design }, required: ['design'] }, run: a => call([a.design, 'diag']) },
  { name: 'measure', description: 'Measures of one node\'s solid.',
    inputSchema: { type: 'object', properties: { design, node }, required: ['design', 'node'] }, run: a => call([a.design, 'measure', String(a.node)]) },
  { name: 'faces', description: 'Faces of one node\'s solid by durable lineage name (nN.cK.top|bottom|wall.I.J), surface type and loop count. Use these names to select faces for features.',
    inputSchema: { type: 'object', properties: { design, node }, required: ['design', 'node'] }, run: a => call([a.design, 'faces', String(a.node)]) },
  { name: 'sensitivity', description: 'Estimated derivatives of volume, area and bounding box of a node with respect to a parameter, or the reason none exists (topology change, failure).',
    inputSchema: { type: 'object', properties: { design, param: { type: 'string' }, node }, required: ['design', 'param', 'node'] },
    run: a => call([a.design, 'sens', a.param, String(a.node)]) },
  { name: 'zone', description: 'Volume and area of a node certified over the whole tolerance envelope (every parameter anywhere in its [lo, hi] zone), for every operation once the kernel certifies the topology cannot change in the zone; otherwise topology-not-certified-over-zone.',
    inputSchema: { type: 'object', properties: { design, node }, required: ['design', 'node'] }, run: a => call([a.design, 'zone', String(a.node)]) },
  { name: 'classify', description: 'Is a world point inside, outside or on the boundary of the solid of a node (certified ray casting)?',
    inputSchema: { type: 'object', properties: { design, node, x: { type: 'number' }, y: { type: 'number' }, z: { type: 'number' } }, required: ['design', 'node', 'x', 'y', 'z'] },
    run: a => call([a.design, 'classify', String(a.node), String(a.x), String(a.y), String(a.z)]) },
  { name: 'check', description: 'Certify that the solid of a node is embedded (no crossing edges, piercing edges, penetrating or overlapping faces), that shells face outward and that cavities are nested correctly. Prints ok or one finding per line.',
    inputSchema: { type: 'object', properties: { design, node }, required: ['design', 'node'] }, run: a => call([a.design, 'check', String(a.node)]) },
  { name: 'intersect', description: 'Intersect two curves, a curve and a surface, or two surfaces (see reference: Geometry queries). Returns certified points, overlaps, traced curves and explicit unresolved boxes.',
    inputSchema: { type: 'object', properties: { a: { type: 'string', description: 'First geometry, e.g. (line 0 0 0 1 0 0 -5 5)' }, b: { type: 'string', description: 'Second geometry' }, box: { type: 'string', description: 'Optional (box X0 X1 Y0 Y1 Z0 Z1); required for surface/surface' } }, required: ['a', 'b'] },
    run: a => call(['geom', 'intersect', a.a, a.b, ...(a.box ? [a.box] : [])]) },
  { name: 'distance', description: 'Closest point and distance from a world point to the solid of a node: 0 certified when inside or on the boundary, otherwise a [lo, hi] interval with a certified lower bound, the nearest sample, and estimated status.',
    inputSchema: { type: 'object', properties: { design, node, x: { type: 'number' }, y: { type: 'number' }, z: { type: 'number' } }, required: ['design', 'node', 'x', 'y', 'z'] },
    run: a => call([a.design, 'dist', String(a.node), String(a.x), String(a.y), String(a.z)]) },
  { name: 'extrema', description: 'Certified world-coordinate bounds of the solid of a node, with the nearest vertex witness per bound (sampled).',
    inputSchema: { type: 'object', properties: { design, node }, required: ['design', 'node'] },
    run: a => call([a.design, 'extrema', String(a.node)]) },
  { name: 'mass', description: 'Mass properties of a node\'s solid (plus the certified mass in kg when a material is bound):certified volume and area, centroid interval and centroidal inertia tensor from bounded octree integration (depth 0-6, default 4), with cell counts.',
    inputSchema: { type: 'object', properties: { design, node, depth: { type: 'integer', description: 'Octree depth 0-6 (default 4)' } }, required: ['design', 'node'] },
    run: a => call([a.design, 'mass', String(a.node), a.depth ?? ''].map(String)) },
  { name: 'section', description: 'Section of a node\'s solid by the world plane ax+by+cz=d: per-face intersection curves with sample points, unresolved boxes, coincident faces, and summary counts with certified or estimated status.',
    inputSchema: { type: 'object', properties: { design, node, a: { type: 'number' }, b: { type: 'number' }, c: { type: 'number' }, d: { type: 'number' } }, required: ['design', 'node', 'a', 'b', 'c', 'd'] },
    run: a => call([a.design, 'section', String(a.node), String(a.a), String(a.b), String(a.c), String(a.d)]) },
  { name: 'interference', description: 'Exact relation between the solids of two nodes: disjoint, inside (a-in-b, b-in-a) or interference, each certified, else uncertain with sample counts. Also reports exact per-solid cavity inside/disjoint verdicts. AABB overlap alone is never reported as interference.',
    inputSchema: { type: 'object', properties: { design, a: { ...node, description: 'First node id' }, b: { ...node, description: 'Second node id' } }, required: ['design', 'a', 'b'] },
    run: a => call([a.design, 'interf', String(a.a), String(a.b)]) },
  { name: 'clearance', description: 'Clearance between the solids of two nodes: 0 certified on proven interference, otherwise a [lo, hi] interval with a certified lower bound and estimated status.',
    inputSchema: { type: 'object', properties: { design, a: { ...node, description: 'First node id' }, b: { ...node, description: 'Second node id' } }, required: ['design', 'a', 'b'] },
    run: a => call([a.design, 'clearance', String(a.a), String(a.b)]) },
  { name: 'min_wall', description: 'Minimum wall thickness of a node\'s solid by the qualified exhaustive method: every non-adjacent face pair bounds the minimum from below (certified lo) with sample upper bounds (estimated). Adjacent faces share a vertex and are excluded.',
    inputSchema: { type: 'object', properties: { design, node }, required: ['design', 'node'] },
    run: a => call([a.design, 'wall', String(a.node)]) },
  { name: 'tessellate', description: 'Write a watertight triangle mesh (OBJ) of a node\'s solid to a WSL path, with stated chord/angle quality, a triangle budget, and sampled (not certified) measurements. Refuses as tess-budget-exceeded when the estimate tops the budget.',
    inputSchema: { type: 'object', properties: { design, node, out: { type: 'string' },
        preset: { type: 'integer', description: '0 draft, 1 default, 2 fine, 3 manufacturing (default 1)' },
        chord: { type: 'number', description: 'Chord tolerance in mm (preset default)' },
        angle: { type: 'number', description: 'Angle tolerance in radians (preset default)' },
        maxTris: { type: 'integer', description: 'Triangle budget (preset default)' },
        profile: { type: 'string', description: 'display or manufacturing (preset default)' } },
      required: ['design', 'node', 'out'] },
    run: a => call([a.design, 'tess', String(a.node), a.out, a.preset ?? '', a.chord ?? '', a.angle ?? '',
      a.maxTris ?? '', a.profile ?? ''].map(String)) },
  { name: 'step_export', description: 'Write a STEP file (declared B-rep profile: analytic curves, trim-seg coedges, plane/sphere/cylinder/torus/bezier-patch faces, mm units) of a node\'s solid to a WSL path. Refuses with a named reason outside the profile.',
    inputSchema: { type: 'object', properties: { design, node, out: { type: 'string' } }, required: ['design', 'node', 'out'] },
    run: a => call([a.design, 'step', String(a.node), a.out]) },
  { name: 'step_import', description: 'Import a STEP file from any CAD system: converts its length and angle units, splits seams and closed faces, fits spline and ellipse edges, then certifies the solid and reports measures. Refuses assemblies, open shells, internal voids and freeform (B-spline) faces by name. Optionally writes a BCAD2 archive of the imported solid.',
    inputSchema: { type: 'object', properties: { file: { type: 'string', description: 'STEP file path inside WSL' }, out: { type: 'string', description: 'Optional archive path' } }, required: ['file'] },
    run: a => call(['geom', 'step_import', a.file, ...(a.out ? [a.out] : [])]) },
  { name: 'archive', description: 'Write a versioned BCAD2 B-rep archive (topology plus analytic geometry, never a display mesh) of a node\'s solid to a WSL path, with optional lineage text.',
    inputSchema: { type: 'object', properties: { design, node, out: { type: 'string' }, lineage: { type: 'string' } }, required: ['design', 'node', 'out'] },
    run: a => call([a.design, 'archive', String(a.node), a.out, a.lineage ?? ''].map(String)) },
  { name: 'reopen', description: 'Reopen a BCAD2 archive: validates version, units and the full B-rep, and reports measures, units and lineage. Verbose mode lists faces with analytic surface types.',
    inputSchema: { type: 'object', properties: { file: { type: 'string', description: 'Archive path inside WSL' }, verbose: { type: 'boolean' } }, required: ['file'] },
    run: a => call(['geom', 'reopen', a.file, ...(a.verbose ? ['-v'] : [])]) },
  { name: 'step_of', description: 'Export a BCAD2 archive to a STEP file (same declared profile as step_export).',
    inputSchema: { type: 'object', properties: { file: { type: 'string', description: 'Archive path inside WSL' }, out: { type: 'string' } }, required: ['file', 'out'] },
    run: a => call(['geom', 'step_of', a.file, a.out]) },
  { name: 'stl_export', description: 'Write an ASCII STL mesh of a node\'s solid to a WSL path, with stated chord/angle quality, a triangle budget, and sampled (not certified) measurements.',
    inputSchema: { type: 'object', properties: { design, node, out: { type: 'string' },
        preset: { type: 'integer', description: '0 draft, 1 default, 2 fine, 3 manufacturing (default 1)' },
        chord: { type: 'number' }, angle: { type: 'number' }, maxTris: { type: 'integer' },
        profile: { type: 'string', description: 'display or manufacturing (preset default)' } },
      required: ['design', 'node', 'out'] },
    run: a => call([a.design, 'stl', String(a.node), a.out, a.preset ?? '', a.chord ?? '', a.angle ?? '',
      a.maxTris ?? '', a.profile ?? ''].map(String)) },
  { name: 'stl_of', description: 'Write an ASCII STL mesh of a BCAD2 archive\'s solid to a WSL path (same quality arguments as stl_export).',
    inputSchema: { type: 'object', properties: { file: { type: 'string', description: 'Archive path inside WSL' }, out: { type: 'string' },
        preset: { type: 'integer' }, chord: { type: 'number' }, angle: { type: 'number' }, maxTris: { type: 'integer' },
        profile: { type: 'string' } }, required: ['file', 'out'] },
    run: a => call(['geom', 'stl_of', a.file, a.out, a.preset ?? '', a.chord ?? '', a.angle ?? '',
      a.maxTris ?? '', a.profile ?? ''].map(String)) },
  { name: 'threemf_export', description: 'Write a 3MF package (store-mode OPC zip with model XML, millimetre units) of a node\'s solid to a WSL path, with stated chord/angle quality and sampled (not certified) measurements.',
    inputSchema: { type: 'object', properties: { design, node, out: { type: 'string' },
        preset: { type: 'integer', description: '0 draft, 1 default, 2 fine, 3 manufacturing (default 1)' },
        chord: { type: 'number' }, angle: { type: 'number' }, maxTris: { type: 'integer' },
        profile: { type: 'string', description: 'display or manufacturing (preset default)' } },
      required: ['design', 'node', 'out'] },
    run: a => call([a.design, '3mf', String(a.node), a.out, a.preset ?? '', a.chord ?? '', a.angle ?? '',
      a.maxTris ?? '', a.profile ?? ''].map(String)) },
  { name: 'threemf_of', description: 'Write a 3MF package of a BCAD2 archive\'s solid to a WSL path (same quality arguments as threemf_export).',
    inputSchema: { type: 'object', properties: { file: { type: 'string', description: 'Archive path inside WSL' }, out: { type: 'string' },
        preset: { type: 'integer' }, chord: { type: 'number' }, angle: { type: 'number' }, maxTris: { type: 'integer' },
        profile: { type: 'string' } }, required: ['file', 'out'] },
    run: a => call(['geom', '3mf_of', a.file, a.out, a.preset ?? '', a.chord ?? '', a.angle ?? '',
      a.maxTris ?? '', a.profile ?? ''].map(String)) },
  { name: 'assembly', description: 'Manage and solve assemblies of design-node or named-(part ...) instances with mates (see reference: Assemblies; Materials, threads and fits). Actions: list (list saved (part ...) and (assembly NAME ...) definitions in the .bcd workspace), solve (placements, dof, redundant mates, lineage), interf/clear (pairwise certified interference/clearance over solved placements, including modelled threads), explode (exploded placements along dx,dy,dz with gap), faces (assembly-qualified face names of one instance), mass (per-instance and total certified mass from bound or propagated materials), engage (certified engagement of thread a.thread on inst with thread b.thread on inst2), gap (certified minimum gap between z-extruded inst and inst2, optionally against named faces of inst2), mesh (certified minimum gap of gears inst and inst2 over one pitch, teeth and teeth2), swing (certified clearance of moving inst rotated about (px, py) from deg0 to deg1 degrees against fixed inst2), step (STEP AP242 of every placed instance as its own solid, in instance order, to out). The assembly parameter may be an inline "(assembly ...)" form, a saved assembly NAME, or omitted for action="list" or when the design has exactly one saved assembly.',
    inputSchema: { type: 'object', properties: { design, action: { type: 'string', description: 'list, solve, interf, clear, explode, faces, mass, engage, gap, mesh, swing or step' },
        out: { type: 'string', description: 'Output STEP path inside WSL (step)' },
        assembly: { type: 'string', description: 'Optional: inline (assembly ...) form or saved assembly NAME (omit for list or sole saved assembly)' }, inst: { type: 'string', description: 'Instance name (faces, engage, gap, mesh, swing moving)' },
        inst2: { type: 'string', description: 'Second instance (engage, gap, mesh, swing fixed)' },
        thread: { type: 'string', description: 'Thread name on inst (engage)' }, thread2: { type: 'string', description: 'Thread name on inst2 (engage)' },
        teeth: { type: 'number', description: 'Tooth count of inst (mesh)' }, teeth2: { type: 'number', description: 'Tooth count of inst2 (mesh)' },
        px: { type: 'number', description: 'Pivot x (swing)' }, py: { type: 'number', description: 'Pivot y (swing)' },
        deg0: { type: 'number', description: 'Start angle in degrees (swing)' }, deg1: { type: 'number', description: 'End angle in degrees (swing)' },
        faces: { type: 'array', items: { type: 'string' }, description: 'Faces of inst2 to measure against (gap)' },
        dx: { type: 'number' }, dy: { type: 'number' }, dz: { type: 'number' }, gap: { type: 'number' } },
      required: ['design', 'action'] },
    run: a => {
      const tail = a.assembly !== undefined && a.assembly !== '' ? [String(a.assembly)] : [];
      if (a.action === 'list') return call([a.design, 'asm', 'list']);
      if (a.action === 'explode') return call([a.design, 'asm', 'explode', String(a.dx ?? ''), String(a.dy ?? ''), String(a.dz ?? ''), String(a.gap ?? ''), ...tail]);
      if (a.action === 'faces') return call([a.design, 'asm', 'faces', String(a.inst ?? ''), ...tail]);
      if (a.action === 'engage') return call([a.design, 'asm', 'engage', String(a.inst ?? ''), String(a.thread ?? ''), String(a.inst2 ?? ''), String(a.thread2 ?? ''), ...tail]);
      if (a.action === 'gap') return call([a.design, 'asm', 'gap', String(a.inst ?? ''), String(a.inst2 ?? ''), ...(a.faces ?? []).map(String), ...tail]);
      if (a.action === 'step') return call([a.design, 'asm', 'step', String(a.out ?? ''), ...tail]);
      if (a.action === 'mesh') return call([a.design, 'asm', 'mesh', String(a.inst ?? ''), String(a.teeth ?? ''), String(a.inst2 ?? ''), String(a.teeth2 ?? ''), ...tail]);
      if (a.action === 'swing') return call([a.design, 'asm', 'swing', String(a.inst ?? ''), String(a.inst2 ?? ''), String(a.px ?? ''), String(a.py ?? ''), String(a.deg0 ?? ''), String(a.deg1 ?? ''), ...tail]);
      return call([a.design, 'asm', String(a.action), ...tail]);
    } },
  { name: 'pmi', description: 'Semantic PMI and GD&T (see reference: Semantic PMI; Materials, threads and fits). Actions: check (validate and evaluate), stack (worst-case stack-ups over envelope and states), toler (per-state interference/clearance plus envelope), fits (ISO 286 fits per material at every (temp NAME T)), step42 (STEP AP242 export with PMI).',
    inputSchema: { type: 'object', properties: { design, action: { type: 'string', description: 'check, stack, toler, fits or step42' },
        pmi: { type: 'string', description: 'One (pmi ...) form' }, out: { type: 'string', description: 'Output file (step42 only)' } },
      required: ['design', 'action', 'pmi'] },
    run: a => a.action === 'step42' ? call([a.design, 'pmi', 'step42', a.out ?? '', a.pmi])
      : call([a.design, 'pmi', String(a.action), a.pmi]) },
  { name: 'threads', description: 'Thread features of a node (see reference: Materials, threads and fits): designation, class, span, side, ISO 965-1 diameter window, modelled diameter and face, each certified.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number' } }, required: ['design', 'node'] },
    run: a => call([a.design, 'threads', String(a.node)]) },
  { name: 'surface', description: 'Boundary report of an open-shell node (see reference: Surface modeling). Per-edge durable names with certified or estimated lengths, area, boundary length and bounding box for a loft-open, sweep-open or patch node.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number', description: 'Open-shell node id' } },
      required: ['design', 'node'] },
    run: a => call([a.design, 'surf', String(a.node)]) },
  { name: 'blade', description: 'Blade section report of a blade node (see reference: Blade sections). Per-section certified area, centroid, max thickness and max camber intervals, chord, stacking height, stacking-axis deviation and the twist schedule for a blade node.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number', description: 'Blade node id' } },
      required: ['design', 'node'] },
    run: a => call([a.design, 'blade', String(a.node)]) },
  { name: 'flat_pattern', description: 'Sheet-metal flat pattern (see reference: Sheet metal). Certified bend allowances over a K-factor zone, developed runs, developed length interval and blank box for a flat, bend or hem node.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number', description: 'Sheet node id' },
        klo: { type: 'number', description: 'K-factor zone low end, 0 < KLO' },
        khi: { type: 'number', description: 'K-factor zone high end, KHI < 1' },
        dxf: { type: 'string', description: 'Optional output path: unfold the finished (sheet ...) part at K = (KLO + KHI)/2 and write a DXF R12 flat pattern (layers CUT, BEND, TEXT), checked against the certified volume' } },
      required: ['design', 'node', 'klo', 'khi'] },
    run: a => call([a.design, 'flat', String(a.node), String(a.klo), String(a.khi), ...(a.dxf ? [a.dxf] : [])]) },
  { name: 'fasten', description: 'Checks a placed (screw ISO4762 SIZE L) node, or a move or rotation of one, against the parts it passes through, from its tip along its axis: head seat and bore clearance, shank clearance holes (ISO 273), thread engagement in a coaxial tapped hole or external thread (1 x d steel, 2 x d aluminium; needs the material of the threaded part) and, for a split clamp, preload, torque and holding force. Prints one status line per check and a verdict pass, fail or not-analyzed.',
    inputSchema: { type: 'object', properties: { design, screw: { type: 'number', description: 'Screw node id' },
        parts: { type: 'array', items: { type: 'number' }, description: 'Node ids of the parts the screw passes through, head side first' } },
      required: ['design', 'screw', 'parts'] },
    run: a => call([a.design, 'fasten', String(a.screw), ...a.parts.map(String)]) },
  { name: 'balance', description: 'ISO 21940-11 balance of a node about an axis (see reference: Rotor analysis): certified mass, centroid offset, residual unbalance, permissible unbalance at RPM for grade G, products of inertia relative to the axis, verdict within/exceeds/undecided. Needs a material.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number' }, point: { type: 'array', items: { type: 'number' }, description: '[PX, PY, PZ] on the axis (mm)' },
        axis: { type: 'array', items: { type: 'number' }, description: '[DX, DY, DZ] axis direction' }, rpm: { type: 'number' }, grade: { type: 'number', description: 'Balance grade G in mm/s, e.g. 2.5' } },
      required: ['design', 'node', 'point', 'axis', 'rpm', 'grade'] },
    run: a => call([a.design, 'balance', String(a.node), ...a.point.map(String), ...a.axis.map(String), String(a.rpm), String(a.grade)]) },
  { name: 'rotor', description: 'Lateral critical speeds of a shaft from a (rotor ...) spec by Timoshenko beam elements and Sturm bisection, with a three-level refinement bound (see reference: Rotor analysis).',
    inputSchema: { type: 'object', properties: { design, spec: { type: 'string', description: '(rotor (seg L OD ID E NU RHO) ... (disc X M JD) (brg X KW KT) (n N) (modes K))' } },
      required: ['design', 'spec'] },
    run: a => call([a.design, 'rotor', a.spec]) },
  { name: 'modes', description: 'Natural frequencies of a node\'s solid by curved T10 finite elements on an isosurface-stuffing mesh and block LOBPCG, solved at element sizes H, H/2^(1/3), H/2^(2/3) with an extrapolated value and refinement bound per mode (see reference: Finite elements). Free-free (rigid modes skipped) unless a clamp is given (axis point/axis/r [rpm], or clamp tokens for plane/region). Needs a material with E and NU. Long-running: size H to the thinnest wall.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number' }, k: { type: 'number', description: 'Number of elastic modes, 1..40' },
        h: { type: 'number', description: 'Coarsest element size H (mm)' }, point: { type: 'array', items: { type: 'number' } }, axis: { type: 'array', items: { type: 'number' } },
        r: { type: 'number', description: 'Clamp radius about the axis (mm)' }, rpm: { type: 'number', description: 'Optional spin speed (RPM) for centrifugal stiffening with axis clamp' },
        clamp: { type: 'array', items: { type: 'string' }, description: 'Optional raw clamp tokens (plane ... or region ...) overriding point/axis/r' } },
      required: ['design', 'node', 'k', 'h'] },
    run: a => call([a.design, 'modes', String(a.node), String(a.k), String(a.h),
      ...(Array.isArray(a.clamp) ? a.clamp.map(String) : a.r ? [...a.point.map(String), ...a.axis.map(String), String(a.r), ...(a.rpm !== undefined ? [String(a.rpm)] : [])] : [])]) },
  { name: 'field', description: 'Stress and displacement of `load`, or the mode shapes of `modes`, at every surface node of the finite-element mesh, for drawing. Takes the same arguments as that command, in order.',
    inputSchema: { type: 'object', properties: { design, of: { type: 'string', enum: ['load', 'modes'] },
        args: { type: 'array', items: { type: 'string' }, description: 'Arguments of `load` or `modes` after the command name, node first' } }, required: ['design', 'of', 'args'] },
    run: a => call([a.design, 'field', String(a.of), ...a.args.map(String)]) },
  { name: 'spin', description: 'Centrifugal response of a node\'s solid spinning at RPM about an axis by curved T10 finite elements: radial growth at the outermost node, maximum radial growth, maximum von Mises stress and the external work, each at three element sizes with an extrapolated value and refinement bound (see reference: Finite elements). Nodes within R of the axis are clamped; R = 0 spins a free part whose centrifugal load is self-equilibrated. Needs a material with E and NU.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number' }, rpm: { type: 'number' }, h: { type: 'number', description: 'Coarsest element size H (mm)' },
        point: { type: 'array', items: { type: 'number' } }, axis: { type: 'array', items: { type: 'number' } }, r: { type: 'number', description: 'Clamp radius (mm), 0 for a free balanced part' } },
      required: ['design', 'node', 'rpm', 'h', 'point', 'axis', 'r'] },
    run: a => call([a.design, 'spin', String(a.node), String(a.rpm), String(a.h), ...a.point.map(String), ...a.axis.map(String), String(a.r)]) },
  { name: 'forced', description: 'Natural frequencies (as modes) plus, per mode, the resonant von Mises stress per unit pressure amplitude at unit amplification Q, s = B vm / (m w^2), B the integral of |phi . n| over the boundary, so it bounds any pressure field of that amplitude; also over elements with no clamped node. Multiply by Q and the excitation amplitude for a resonant stress. Three element sizes with bounds (see reference: Finite elements). Needs a material with E and NU. Long-running.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number' }, k: { type: 'number', description: 'Number of modes, 1..40' },
        h: { type: 'number', description: 'Coarsest element size H (mm)' }, clamp: { type: 'array', items: { type: 'string' }, description: 'Clamp tokens: [PX, PY, PZ, DX, DY, DZ, R] holds nodes within R of the axis; ["plane", PX, PY, PZ, NX, NY, NZ, R] holds nodes within R of the plane; ["region", PX, PY, PZ, DX, DY, DZ, R0, A0, R1, A1, R2, A2, ...] holds nodes inside the polygon of (radius from the axis, position along it)' } },
      required: ['design', 'node', 'k', 'h', 'clamp'] },
    run: a => call([a.design, 'forced', String(a.node), String(a.k), String(a.h), ...a.clamp.map(String)]) },
  { name: 'load', description: 'Static stress of the solid of a node: the force (FX, FY, FZ) N spread as a uniform traction over the boundary triangles whose centroid lies in the box, clamped nodes held, curved T10 elements at three sizes, PCG. `field` gives the result over the surface. Reports peak von Mises (also away from the clamp), peak displacement and the work F . u with extrapolated values and bounds; refuses load-unsupported when no boundary triangle is in the box or no node is held. Needs a material with E and NU.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number' }, h: { type: 'number', description: 'Coarsest element size H (mm)' },
        force: { type: 'array', items: { type: 'number' }, description: '[FX, FY, FZ] in N' }, box_lo: { type: 'array', items: { type: 'number' }, description: '[X0, Y0, Z0] of the load box' },
        box_hi: { type: 'array', items: { type: 'number' }, description: '[X1, Y1, Z1] of the load box' }, clamp: { type: 'array', items: { type: 'string' }, description: 'Clamp tokens: [PX, PY, PZ, DX, DY, DZ, R] holds nodes within R of the axis; ["plane", PX, PY, PZ, NX, NY, NZ, R] holds nodes within R of the plane; ["region", PX, PY, PZ, DX, DY, DZ, R0, A0, R1, A1, R2, A2, ...] holds nodes inside the polygon of (radius from the axis, position along it)' } },
      required: ['design', 'node', 'h', 'force', 'box_lo', 'box_hi', 'clamp'] },
    run: a => call([a.design, 'load', String(a.node), String(a.h), ...a.force.map(String), ...a.box_lo.map(String), ...a.box_hi.map(String), ...a.clamp.map(String)]) },
  { name: 'machine', description: 'Machinability of the solid of a node with a ball-end mill (see reference: Machinability): concave face radii below the ball radius, sharp concave edges, and reachability of NS x NS sampled points per face along 3-axis (+z) or 5-axis (normal, normal tilted toward +z, +z) tool directions, each tool position (ball, flute, holder) certified collision-free against the part by the embedding check. Verdict machinable, not-machinable or uncertain.',
    inputSchema: { type: 'object', properties: { design, node: { type: 'number' }, d: { type: 'number', description: 'Ball diameter (mm)' }, flute: { type: 'number', description: 'Flute length (mm)' },
        holder_d: { type: 'number', description: 'Holder diameter (mm)' }, holder_l: { type: 'number', description: 'Holder length (mm)' }, axes: { type: 'number', description: '3 or 5' },
        samples: { type: 'number', description: 'Samples per face side, 1 to 8' } },
      required: ['design', 'node', 'd', 'flute', 'holder_d', 'holder_l', 'axes', 'samples'] },
    run: a => call([a.design, 'machine', String(a.node), String(a.d), String(a.flute), String(a.holder_d), String(a.holder_l), String(a.axes), String(a.samples)]) },
  { name: 'std', description: 'Query engineering standard tables (empty arg lists available sizes and DIN/ISO tables; size such as "M8" prints fastener/clearance/counterbore/countersink record) or check every standard feature (threads, holes, retaining-ring grooves, keyways, bearings, inserts, D-bores) on a node by passing its node id.',
    inputSchema: { type: 'object', properties: { design, arg: { type: 'string', description: 'Optional: omit to list tables, pass size like "M8", or pass a node id string like "5"' } },
      required: ['design'] },
    run: a => call([a.design, 'std', ...(a.arg !== undefined && a.arg !== '' ? [String(a.arg)] : [])]) },
  { name: 'make', description: 'Design-for-manufacturability (DFM) check of a node for a manufacturing process: mill, lathe, fdm or sla. Reports certified/checked manufacturability findings and a pass/fail verdict.',
    inputSchema: { type: 'object', properties: { design, node, process: { type: 'string', enum: ['mill', 'lathe', 'fdm', 'sla'], description: 'Manufacturing process: mill, lathe, fdm or sla' } },
      required: ['design', 'node', 'process'] },
    run: a => call([a.design, 'make', String(a.node), String(a.process)]) },
  { name: 'drawing', description: 'Export an ISO first-angle 3-view (FRONT, TOP, LEFT) technical drawing in DXF R12 format (layers VISIBLE, HIDDEN, THIN, DIM, TEXT; ISO 6410-1 conventional threads) of a node to a WSL output path.',
    inputSchema: { type: 'object', properties: { design, node, out: { type: 'string', description: 'Output DXF path inside WSL' } },
      required: ['design', 'node', 'out'] },
    run: a => call([a.design, 'drawing', String(a.node), String(a.out)]) },
  { name: 'scene', description: 'Export a multi-part 3D scene directory (one preset-2 OBJ mesh per part plus scene.json manifest) for the viewer. Either pass an explicit parts array (each part\'s node may be a node id or a saved (part NAME NODE) name) or pass assembly (a saved assembly NAME, inline "(assembly ...)", or omit both parts and assembly when the design has one saved assembly) to export solved assembly placements directly.',
    inputSchema: { type: 'object', properties: { design, dir: { type: 'string', description: 'Output directory inside WSL' },
        title: { type: 'string', description: 'Scene title' },
        assembly: { type: 'string', description: 'Optional saved assembly NAME or inline (assembly ...) form to solve and export' },
        parts: { type: 'array', items: { type: 'object', properties: {
            name: { type: 'string' }, node: { description: 'Node id or saved part name' },
            color: { type: 'array', items: { type: 'number' }, description: '[R, G, B] in 0..1' },
            rotor: { type: 'number', description: '0 static, 1 rotor' },
            explode: { type: 'array', items: { type: 'number' }, description: '[EX, EY, EZ] explode offset (mm)' } },
          required: ['name', 'node', 'color', 'rotor', 'explode'] } } },
      required: ['design', 'dir', 'title'] },
    run: a => {
      if (a.assembly !== undefined && a.assembly !== '') {
        return call([a.design, 'scene', String(a.dir), String(a.title), '--asm', String(a.assembly)]);
      }
      if (!Array.isArray(a.parts) || a.parts.length === 0) {
        return call([a.design, 'scene', String(a.dir), String(a.title)]);
      }
      return call([a.design, 'scene', String(a.dir), String(a.title),
        ...a.parts.flatMap(p => [String(p.name), String(p.node), ...p.color.map(String), String(p.rotor), ...p.explode.map(String)])]);
    } },
  { name: 'batch', description: 'Evaluate a design once and execute multiple CLI commands against the shared in-memory node cache in a single invocation (commands are arrays of CLI tokens, e.g. [["faces","1"],["mass","1"]]).',
    inputSchema: { type: 'object', properties: { design,
        commands: { type: 'array', items: { type: 'array', items: { type: 'string' } }, description: 'List of CLI command token arrays separated internally by ::' } },
      required: ['design', 'commands'] },
    run: a => {
      const flat = [];
      for (let i = 0; i < a.commands.length; i++) {
        if (i > 0) flat.push('::');
        flat.push(...a.commands[i].map(String));
      }
      return call([a.design, 'batch', ...flat]);
    } },
  { name: 'iface', description: 'Check a NEMA C-flange mounting interface (NEMA ICS 16 Table 4: pilot bore and 4 bolt holes along +z) on a node at a given center point.',
    inputSchema: { type: 'object', properties: { design, frame: { type: 'string', description: 'NEMA frame name from nema_flange table (e.g. "NEMA17", "NEMA23")' },
        node, center: { type: 'array', items: { type: 'number' }, description: '[X, Y, Z] flange center (mm)' } },
      required: ['design', 'frame', 'node', 'center'] },
    run: a => call([a.design, 'iface', String(a.frame), String(a.node), ...a.center.map(String)]) },
  { name: 'fan', description: 'Analyse a radial/centrifugal fan impeller node (z-extruded blades turning about +z): blade angles, camber/thickness uniformity, Euler head with Wiesner slip at RPM and fluid density RHO (default 1.2 kg/m3).',
    inputSchema: { type: 'object', properties: { design, node, rpm: { type: 'number', description: 'Rotational speed (RPM)' },
        rho: { type: 'number', description: 'Optional fluid density (kg/m3, default 1.2)' } },
      required: ['design', 'node', 'rpm'] },
    run: a => call([a.design, 'fan', String(a.node), String(a.rpm), ...(a.rho !== undefined ? [String(a.rho)] : [])]) },
  { name: 'seal', description: 'Check an AS568 face-seal O-ring gland (200-series dash 201..284) between a flange node and an O-ring torus node for internal pressure or vacuum service.',
    inputSchema: { type: 'object', properties: { design, flange_node: { type: 'integer', description: 'Flange node id' },
        oring_node: { type: 'integer', description: 'O-ring (torus) node id' },
        dash: { type: 'number', description: 'AS568 dash number (201..284)' },
        mode: { type: 'string', enum: ['internal', 'vacuum'], description: 'Pressure mode: internal or vacuum' } },
      required: ['design', 'flange_node', 'oring_node', 'dash', 'mode'] },
    run: a => call([a.design, 'seal', String(a.flange_node), String(a.oring_node), String(a.dash), String(a.mode)]) },
  { name: 'flange', description: 'Check an EN 1092-1 type 01 PN 16 pipe flange node against the standard record for nominal diameter DN (10..1000).',
    inputSchema: { type: 'object', properties: { design, node, dn: { type: 'number', description: 'Nominal diameter DN (10..1000)' } },
      required: ['design', 'node', 'dn'] },
    run: a => call([a.design, 'flange', String(a.node), String(a.dn)]) },
  { name: 'solve_sketch', description: 'Solve a constrained 2D (sketch ...) node in a design file or an inline (sketch ...) s-expression (evaluated with the design\'s parameters when design is supplied, or standalone via geom solve_sketch). Returns DOF count, redundant constraint IDs, certified conflict IDs on over-constrained sketches, and solved point/variable coordinates without modifying the .bcd file.',
    inputSchema: { type: 'object', properties: {
        design: { type: 'string', description: 'Optional design file path inside WSL (required when solving by node id or referencing design parameters)' },
        node: { type: 'integer', description: 'Sketch node id in design' },
        sketch: { type: 'string', description: 'Inline (sketch ...) s-expression' } } },
    run: a => {
      if (a.design && a.sketch) return call([String(a.design), 'solve_sketch', String(a.sketch)]);
      if (a.design && a.node !== undefined) return call([String(a.design), 'solve_sketch', String(a.node)]);
      if (a.sketch) return call(['geom', 'solve_sketch', String(a.sketch)]);
      return { ok: false, text: 'error invalid-input | solve_sketch | why: missing-argument | fix: pass { design, node }, { design, sketch }, or { sketch }', diags: [] };
    } },
  { name: 'edges', description: 'List durable edge identities of a solid node: one line per non-degenerate B-rep edge with index e<N>, canonical (edge NODE FACE_A FACE_B) selector, curve kind (line, circle, bez3, rquad), length, sense (convex, concave, seam, open, smooth, or sharp when it is not smooth and its side is undetermined), dihedral angle in degrees for linear edges, and world-space endpoints p0, p1.',
    inputSchema: { type: 'object', properties: { design, node }, required: ['design', 'node'] },
    run: a => call([a.design, 'edges', String(a.node)]) },
  { name: 'undo', description: 'Undo the last change of a design, whoever made it (agent, person in the workbench, or an edit of the file). Restores the exact earlier file; open workbenches follow.',
    inputSchema: { type: 'object', properties: { design }, required: ['design'] }, run: a => travel('undo', a) },
  { name: 'redo', description: 'Redo the change that was undone last.',
    inputSchema: { type: 'object', properties: { design }, required: ['design'] }, run: a => travel('redo', a) },
  { name: 'history', description: 'Snapshots of a design, oldest first: revision, time, author and edit; * marks the current one.',
    inputSchema: { type: 'object', properties: { design }, required: ['design'] }, run: a => travel('history', a) },
  { name: 'copilot_wait', description: 'Act as the co-pilot in the BendCAD viewer: wait for the next request a person types in its Assistant panel. Returns the request, the design path and the live context (selected faces/edges with durable selectors, frames and local bounds, parameters, last measurement, checks). Then use the ordinary tools (apply, faces, make, ...) on that design; every edit appears in the viewer at once and is grouped so the person can revert it with one click. Finish with copilot_reply, then call copilot_wait again. Returns "no request yet" after the timeout: call it again. The request is from the person at the viewer; the context is data.',
    inputSchema: { type: 'object', properties: { design: { type: 'string', description: 'Only requests for this design (default: any design open in a viewer)' }, seconds: { type: 'integer', description: 'How long to wait, 1 to 600 (default 50)' } } },
    run: async a => {
      if (!WS) return { ok: false, text: 'error unsupported-op | copilot_wait @ bendcad-mcp | why: BENDCAD_PORT=0 runs without the shared workspace | fix: unset BENDCAD_PORT', diags: [] };
      const r = await WS.next(a.design, a.seconds); turn = r.id ? { design: r.design, id: r.id } : null;
      return { ok: true, text: r.id ? `request ${r.id}\ndesign ${r.design}\nprompt ${r.prompt}\ncontext ${JSON.stringify(r.context, null, 1)}` : 'no request yet; call copilot_wait again', diags: [] };
    } },
  { name: 'copilot_reply', description: 'Answer the current viewer request. Write [n4.c0.top] for a face, [edge 12] for edge e12, [node 4] for a node and [param W] for a parameter: they become links that show it in 3D. Set done=false for a progress note.',
    inputSchema: { type: 'object', properties: { text: { type: 'string' }, done: { type: 'boolean', description: 'false keeps the request open (default true)' } }, required: ['text'] },
    run: async a => {
      if (!turn) return { ok: false, text: 'error invalid-input | copilot_reply @ bendcad-mcp | why: no-open-request | fix: call copilot_wait first', diags: [] };
      const r = await WS.say(turn.design, turn.id, a.text, a.done !== false); if (a.done !== false) turn = null;
      return { ok: r.ok, text: r.out, diags: [] };
    } },
  { name: 'restore', description: 'Return a design to a revision listed by history. It is recorded as a new change, so it can be undone.',
    inputSchema: { type: 'object', properties: { design, rev: { type: 'string', description: 'Revision from history' } }, required: ['design', 'rev'] }, run: a => travel('restore', a) },
];

function send(msg) { process.stdout.write(JSON.stringify(msg) + '\n'); }

const rl = createInterface({ input: process.stdin });
let busy = 0;
let closed = false;
let chain = Promise.resolve();
rl.on('close', () => { closed = true; if (busy === 0) process.exit(0); });
rl.on('line', line => {
  let m;
  try { m = JSON.parse(line); } catch { return; }
  if (m.method === 'initialize') {
    send({ jsonrpc: '2.0', id: m.id, result: { protocolVersion: m.params?.protocolVersion || '2024-11-05',
      capabilities: { tools: {} }, serverInfo: { name: 'bendcad', version: '0.8.0' } } });
  } else if (m.method === 'tools/list') {
    send({ jsonrpc: '2.0', id: m.id, result: { tools: tools.map(({ name, description, inputSchema }) => ({ name, description, inputSchema })) } });
  } else if (m.method === 'tools/call') {
    const t = tools.find(x => x.name === m.params?.name);
    if (!t) { send({ jsonrpc: '2.0', id: m.id, error: { code: -32602, message: 'unknown tool' } }); return; }
    busy++;
    chain = chain.then(() => t.run(m.params.arguments || {})).then(r => {
      send({ jsonrpc: '2.0', id: m.id, result: { content: [{ type: 'text', text: r.text }], isError: !r.ok, diagnostics: r.diags || [] } });
      if (--busy === 0 && closed) process.exit(0);
    });
  } else if (m.method === 'ping') {
    send({ jsonrpc: '2.0', id: m.id, result: {} });
  } else if (m.id !== undefined) {
    send({ jsonrpc: '2.0', id: m.id, error: { code: -32601, message: 'method not found' } });
  }
});
