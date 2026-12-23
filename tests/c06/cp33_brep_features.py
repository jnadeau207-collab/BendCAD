import json
import math
import os
import re
import subprocess
import sys
import time

BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
WORK = '/tmp/bc-cp33'
PI = math.pi
RESULTS = []


def wsl(*args, timeout=300):
    t = time.time()
    pre = ['wsl.exe', '-e'] if os.name == 'nt' else []
    r = subprocess.run([*pre, *args], capture_output=True, text=True, timeout=timeout,
                       env=dict(os.environ, MSYS_NO_PATHCONV='1'))
    return r.stdout + r.stderr, time.time() - t


def cli(design, *args):
    return wsl(BIN, f'{WORK}/{design}', *args)


def fresh(design, *edits):
    wsl('mkdir', '-p', WORK)
    cli(design, 'new')
    return cli(design, 'apply', *edits)


def record(name, ok, **info):
    RESULTS.append(dict(name=name, ok=bool(ok), **info))
    tag = 'PASS ' if ok else 'FAIL '
    brief = {k: v for k, v in info.items() if k != 'detail'}
    print(f'{tag}{name} {brief}', flush=True)
    if not ok and 'detail' in info:
        print('  detail:', str(info['detail'])[:600], flush=True)


def vol(out, node):
    m = re.search(rf'node {node}: ok .*?volume=\[([^,]+), ([^\]]+)\]', out)
    return (float(m.group(1)), float(m.group(2))) if m else None


def contains(iv, x, pad=1e-5):
    return iv is not None and (iv[0] - pad) <= x <= (iv[1] + pad)


def parse_edges(out):
    # e0 (edge 1 fA fB) line len=10 convex deg=90 p0=(0,0,0) p1=(0,0,10)
    res = []
    pat = re.compile(
        r'^e(\d+)\s+\(edge\s+(\d+)\s+(\S+)\s+(\S+)\)\s+(\S+)\s+len=([-0-9.eE+]+)\s+(\S+)'
        r'(?:\s+deg=([-0-9.eE+]+))?\s+p0=\(([^)]+)\)\s+p1=\(([^)]+)\)(?: dia=\S+)?$'
    )
    for ln in out.splitlines():
        m = pat.match(ln.strip())
        if not m:
            continue
        p0 = tuple(float(v) for v in m.group(9).split(','))
        p1 = tuple(float(v) for v in m.group(10).split(','))
        res.append(dict(
            ei=int(m.group(1)),
            nd=int(m.group(2)),
            fa=m.group(3),
            fb=m.group(4),
            kind=m.group(5),
            length=float(m.group(6)),
            sense=m.group(7),
            deg=float(m.group(8)) if m.group(8) is not None else None,
            p0=p0,
            p1=p1,
        ))
    return res


def parse_frames(out):
    frs = {}
    for ln in out.splitlines():
        s = ln.strip()
        m = re.match(r'^(\S+)\s+(\S+)(.*)$', s)
        if not m:
            continue
        nm, kind, rest = m.group(1), m.group(2), m.group(3)
        rec = dict(kind=kind)
        for key in ('o', 'u', 'v', 'n'):
            km = re.search(rf'\b{key}=\(([^)]+)\)', rest)
            if km:
                rec[key] = tuple(float(v) for v in km.group(1).split(','))
        frs[nm] = rec
    return frs


def occt_check_step(step_path):
    if os.name != 'nt':
        try:
            from build123d import import_step
            sh = import_step(step_path)
            solids = sh.solids() if hasattr(sh, 'solids') else [sh]
            return dict(
                n_solids=len(solids),
                valid=all(s.is_valid for s in solids),
                volume=sum(s.volume for s in solids),
                area=sum(s.area for s in solids),
                faces=sum(len(s.faces()) for s in solids),
            )
        except Exception as e:
            return dict(error=str(e))
    code = f"""
import json
from build123d import import_step
sh = import_step({step_path!r})
solids = sh.solids() if hasattr(sh, 'solids') else [sh]
out = dict(
    n_solids=len(solids),
    valid=all(s.is_valid for s in solids),
    volume=sum(s.volume for s in solids),
    area=sum(s.area for s in solids),
    faces=sum(len(s.faces()) for s in solids),
)
print(json.dumps(out))
"""
    out, _ = wsl('python3', '-c', code)
    try:
        line = [ln for ln in out.strip().splitlines() if ln.startswith('{')][-1]
        return json.loads(line)
    except Exception:
        return dict(error=out.strip())


def check_step_parity(design, node, iv_vol, label, rel_tol=1e-4, expect_solids=1):
    step_path = f'{WORK}/{label}.step'
    so, _ = cli(design, 'step', str(node), step_path)
    if 'wrote ' not in so:
        record(f'{label}.step_occt', False, detail=so)
        return
    oc = occt_check_step(step_path)
    if 'error' in oc:
        record(f'{label}.step_occt', False, detail=oc['error'])
        return
    mid = 0.5 * (iv_vol[0] + iv_vol[1]) if iv_vol else 0.0
    rel = abs(oc['volume'] - mid) / max(1.0, abs(mid))
    ok = oc['valid'] and oc['n_solids'] == expect_solids and rel < rel_tol
    record(
        f'{label}.step_occt',
        ok,
        occt_vol=round(oc['volume'], 5),
        bc_vol=round(mid, 5),
        rel_err=round(rel, 7),
        solids=oc['n_solids'],
        faces=oc['faces'],
        valid=oc['valid'],
    )


def check_node(design, node, label):
    chk, _ = cli(design, 'check', str(node))
    record(f'{label}.check', chk.strip().startswith('ok'), detail=chk)


def check_show_roundtrip(design, label, needle):
    sh, _ = cli(design, 'show')
    ok = needle in sh
    record(f'{label}.show_rt', ok, detail=sh)


def test_edges_and_obj_groups():
    # 1. Box edges: 12 convex 90-deg lines
    out, _ = fresh(
        'edges.bcd',
        '(node 1 (box 20 15 10) (intent create 6 0 1 0))',
        '(node 2 (move 1 100 200 300 0) (intent same 0 0 1 0))',
        '(node 3 (cylinder 10 20) (intent create 3 0 1 0))',
        '(node 4 (pad 1 (face 1 n1.c0.top) 10 (region (path 0 0 (line 10 0) (line 10 15) (line 0 15)))) (intent add any any 1 0))',
        '(node 5 (pad 1 (face 1 n1.c0.top) 8 (region (circle 10 7.5 4))) (intent add any any 1 0))',
    )
    record('edges.setup', 'committed' in out, detail=out)

    eo1, _ = cli('edges.bcd', 'edges', '1')
    e1 = parse_edges(eo1)
    ok1 = (
        len(e1) == 12
        and all(e['kind'] == 'line' and e['sense'] == 'convex' and e['deg'] is not None and abs(e['deg'] - 90.0) < 1e-6 for e in e1)
        and all(e['fa'] <= e['fb'] for e in e1)
    )
    record('edges.box_12_convex_90', ok1, count=len(e1), detail=eo1)

    eo2, _ = cli('edges.bcd', 'edges', '2')
    e2 = parse_edges(eo2)
    xs2 = [e['p0'][0] for e in e2] + [e['p1'][0] for e in e2]
    ys2 = [e['p0'][1] for e in e2] + [e['p1'][1] for e in e2]
    zs2 = [e['p0'][2] for e in e2] + [e['p1'][2] for e in e2]
    ok2 = len(e2) == 12 and min(xs2) >= 99.9 and max(xs2) <= 120.1 and min(ys2) >= 199.9 and min(zs2) >= 299.9
    record('edges.moved_box_world_coords', ok2, min_p=(min(xs2), min(ys2), min(zs2)) if e2 else None, detail=eo2)

    eo3, _ = cli('edges.bcd', 'edges', '3')
    e3 = parse_edges(eo3)
    circ3 = [e for e in e3 if e['kind'] == 'circle']
    ok3 = len(circ3) == 2 and len(e3) == 2 and all(e['sense'] == 'convex' for e in circ3)
    record('edges.cyl_2_convex_circles', ok3, circ=len(circ3), total=len(e3), detail=eo3)

    eo4, _ = cli('edges.bcd', 'edges', '4')
    e4 = parse_edges(eo4)
    ccv4 = [e for e in e4 if e['kind'] == 'line' and e['sense'] == 'concave']
    cvx4 = [e for e in e4 if e['kind'] == 'line' and e['sense'] == 'convex']
    record('edges.stepped_has_concave_line', len(ccv4) == 1 and len(cvx4) >= 10, concave=len(ccv4), convex=len(cvx4), detail=eo4)

    eo5, _ = cli('edges.bcd', 'edges', '5')
    e5 = parse_edges(eo5)
    ccv5 = [e for e in e5 if e['kind'] == 'circle' and e['sense'] == 'concave']
    cvx5 = [e for e in e5 if e['kind'] == 'circle' and e['sense'] == 'convex']
    record('edges.boss_has_concave_and_convex_circle', len(ccv5) == 1 and len(cvx5) == 1, concave=len(ccv5), convex=len(cvx5), detail=eo5)

    # OBJ edge group verification + viewer/mesh-worker.js parse check
    obj_path = f'{WORK}/stepped.obj'
    to, _ = cli('edges.bcd', 'tess', '4', obj_path)
    record('edges.tess_wrote', 'wrote ' in to, detail=to)
    obj_txt, _ = wsl('cat', obj_path)
    g_edges = set(re.findall(r'^g (e\d+ \S+ \S+)(?: (?:smooth|tangent)(?: \d+ \d+)?)?$', obj_txt, re.M))
    exp_edges = {f"e{e['ei']} {e['fa']} {e['fb']}" for e in e4}
    record('edges.obj_groups_match', exp_edges.issubset(g_edges) and len(exp_edges) == len(e4),
           expected=len(exp_edges), matched=len(exp_edges & g_edges))

    # Test viewer/mesh-worker.js parse() does not clobber face kinds and populates edges
    repo_wsl = '/mnt/c/Users/Jesse/.gemini/antigravity/scratch/BendCAD'
    node_code = f"""
const fs = require('fs');
const src = fs.readFileSync('{repo_wsl}/viewer/mesh-worker.js', 'utf8');
const fnBody = src.replace(/^export .*$/mg, '').split('self.onmessage')[0] + '; return parse;';
const parse = new Function(fnBody)();
const obj = fs.readFileSync('{obj_path}', 'utf8');
const r = parse(obj);
console.log(JSON.stringify({{
  nFaces: r.kinds.length,
  nEdges: r.edges.length,
  firstEdge: r.edges[0] || null,
  badKinds: r.kinds.filter(k => !k || k.startsWith('n')).length,
  hasTris: r.v.length > 0 && r.f.length > 0 && r.lines.length > 0
}}));
"""
    no, _ = wsl('node', '-e', node_code)
    try:
        jr = json.loads(no.strip().splitlines()[-1])
        ok_mw = jr['nFaces'] >= 8 and jr['nEdges'] == len(e4) and jr['badKinds'] == 0 and jr['hasTris']
    except Exception:
        jr = dict(raw=no)
        ok_mw = False
    record('edges.mesh_worker_parse', ok_mw, **jr)


def test_chamfer_generalized():
    # 1. Equilateral triangle prism: side 30, height 20 -> 60 deg vertical edges
    h_tri = 15.0 * math.sqrt(3.0)
    tri_area = 0.5 * 30.0 * h_tri
    tri_vol = tri_area * 20.0
    out, _ = fresh(
        'chamf_tri.bcd',
        f'(node 1 (prism 0 20 (region (path 0 0 (line 30 0) (line 15 {h_tri:.15f})))) (intent create 5 0 1 0))',
    )
    record('chamf_tri.base', 'committed' in out and contains(vol(out, 1), tri_vol, 1e-3), vol=vol(out, 1), detail=out)

    eo, _ = cli('chamf_tri.bcd', 'edges', '1')
    es = parse_edges(eo)
    e60 = [e for e in es if e['kind'] == 'line' and e['deg'] is not None and abs(e['deg'] - 60.0) < 1e-4]
    record('chamf_tri.three_60deg_edges', len(e60) == 3, count=len(e60), detail=eo)

    # Single 60-deg vertical edge chamfer: setback d=2 along each face from apex ->
    # triangle of sides d=2, d=2, angle 60 deg -> area = 0.5 * d^2 * sin(60) = sqrt(3)
    e0 = e60[0]
    exp_v_one = tri_vol - (0.5 * 2.0 * 2.0 * math.sin(PI / 3.0)) * 20.0
    o2, _ = cli(
        'chamf_tri.bcd', 'apply',
        f"(node 2 (chamfer 1 (edge 1 {e0['fa']} {e0['fb']}) 2) (intent remove any any 1 0))",
        '(node 3 (chamfer 1 1.5) (intent remove any any 1 0))',
    )
    record('chamf_tri.oblique_60_single', 'committed' in o2 and contains(vol(o2, 2), exp_v_one, 1e-3),
           vol=vol(o2, 2), expected=round(exp_v_one, 5), detail=o2)
    record('chamf_tri.all_convex_edges', 'committed' in o2 and vol(o2, 3) is not None and vol(o2, 3)[1] < tri_vol,
           vol=vol(o2, 3), detail=o2)
    check_node('chamf_tri.bcd', 2, 'chamf_tri_single')
    check_step_parity('chamf_tri.bcd', 2, vol(o2, 2), 'chamf_tri_single')
    check_node('chamf_tri.bcd', 3, 'chamf_tri_all')
    check_step_parity('chamf_tri.bcd', 3, vol(o2, 3), 'chamf_tri_all')

    # 2. Moved & rotated box chamfer + post-boolean convex edge + circular rim + hole mouth
    out2, _ = fresh(
        'chamf_gen.bcd',
        '(node 1 (box 20 15 10) (intent create 6 0 1 0))',
        '(node 2 (rotate 1 z 30) (intent same 0 0 1 0))',
        '(node 3 (move 2 10 20 5 0) (intent same 0 0 1 0))',
        '(node 4 (chamfer 3 2) (intent remove any any 1 0))',
        '(node 5 (cylinder 10 20) (intent create 3 0 1 0))',
        '(node 6 (holes 1 (face 1 n1.c0.top) through (hole 10 7.5 3)) (intent remove any any 1 1))',
    )
    # box chamfer removes 4 vertical edges: 4 * 0.5 * 2^2 * 10 = 80 -> 3000 - 80 = 2920
    record('chamf_gen.moved_rot_box', 'committed' in out2 and contains(vol(out2, 4), 2920.0, 1e-3),
           vol=vol(out2, 4), detail=out2)
    check_node('chamf_gen.bcd', 4, 'chamf_moved_box')
    check_step_parity('chamf_gen.bcd', 4, vol(out2, 4), 'chamf_moved_box')

    # Pick cylinder rim edge and hole mouth edge from `edges`
    e_cyl = [e for e in parse_edges(cli('chamf_gen.bcd', 'edges', '5')[0]) if e['kind'] == 'circle' and e['sense'] == 'convex'][0]
    e_hole = [e for e in parse_edges(cli('chamf_gen.bcd', 'edges', '6')[0]) if e['kind'] == 'circle' and e['sense'] == 'convex'][0]
    o3, _ = cli(
        'chamf_gen.bcd', 'apply',
        f"(node 7 (chamfer 5 (edge 5 {e_cyl['fa']} {e_cyl['fb']}) 1.5) (intent remove any any 1 0))",
        f"(node 8 (chamfer 6 (edge 6 {e_hole['fa']} {e_hole['fb']}) 1) (intent remove any any 1 1))",
    )
    # Cylinder rim chamfer: frustum removed = pi*c^2*(R - c/3)
    exp_cyl = PI * 100.0 * 20.0 - PI * (1.5 ** 2) * (10.0 - 1.5 / 3.0)
    # Hole mouth chamfer: frustum removed = pi*c^2*(r + c/3)
    exp_hole = (3000.0 - PI * 9.0 * 10.0) - PI * (1.0 ** 2) * (3.0 + 1.0 / 3.0)
    record('chamf_gen.cyl_rim_edge', 'committed' in o3 and contains(vol(o3, 7), exp_cyl, 1e-2),
           vol=vol(o3, 7), expected=round(exp_cyl, 5), detail=o3)
    record('chamf_gen.hole_mouth_edge', 'committed' in o3 and contains(vol(o3, 8), exp_hole, 1e-2),
           vol=vol(o3, 8), expected=round(exp_hole, 5), detail=o3)
    check_node('chamf_gen.bcd', 7, 'chamf_cyl_rim')
    check_step_parity('chamf_gen.bcd', 7, vol(o3, 7), 'chamf_cyl_rim')
    check_node('chamf_gen.bcd', 8, 'chamf_hole_mouth')
    check_step_parity('chamf_gen.bcd', 8, vol(o3, 8), 'chamf_hole_mouth')


def test_fillet_generalized_and_variable():
    # 1. Box constant-R durable edge, variable-R box edge (edge 0), variable-R durable edge, and moved box all-edge fillet
    out, _ = fresh(
        'fil_box.bcd',
        '(node 1 (box 20 15 10) (intent create 6 0 1 0))',
        '(node 2 (move 1 5 6 7 0) (intent same 0 0 1 0))',
        '(node 3 (fillet 2 1.5) (intent remove any any 1 0))',
        '(node 4 (fillet 2 (edge 0) 1 3) (intent remove any any 1 0))',
    )
    record('fil_box.moved_all_edge', 'committed' in out and vol(out, 3) is not None and vol(out, 3)[1] < 3000.0,
           vol=vol(out, 3), detail=out)
    # Variable-R fillet R(z) linear from 1 to 3 over z in [0, 10]:
    # Integral_0^10 (1 - pi/4) * R(z)^2 dz = (1 - pi/4) * 10 * (1 + 3 + 9)/3
    exp_var_box = 3000.0 - (1.0 - PI / 4.0) * 10.0 * (1.0 + 3.0 + 9.0) / 3.0
    record('fil_box.var_r_box_edge', 'committed' in out and contains(vol(out, 4), exp_var_box, 0.25),
           vol=vol(out, 4), approx_expected=round(exp_var_box, 4), detail=out)
    check_node('fil_box.bcd', 3, 'fil_moved_all')
    check_step_parity('fil_box.bcd', 3, vol(out, 3), 'fil_moved_all')
    check_node('fil_box.bcd', 4, 'fil_var_box')
    check_step_parity('fil_box.bcd', 4, vol(out, 4), 'fil_var_box', rel_tol=5e-4)

    # Pick a vertical edge on box 1 for durable-edge constant & variable-R fillet
    es1 = parse_edges(cli('fil_box.bcd', 'edges', '1')[0])
    vert1 = [e for e in es1 if abs(e['length'] - 10.0) < 1e-6][0]
    o_d, _ = cli(
        'fil_box.bcd', 'apply',
        f"(node 5 (fillet 1 (edge 1 {vert1['fa']} {vert1['fb']}) 2) (intent remove any any 1 0))",
        f"(node 6 (fillet 1 (edge 1 {vert1['fa']} {vert1['fb']}) 1 3) (intent remove any any 1 0))",
    )
    exp_c = 3000.0 - (1.0 - PI / 4.0) * 4.0 * 10.0
    record('fil_box.durable_const_cvx', 'committed' in o_d and contains(vol(o_d, 5), exp_c, 1e-2),
           vol=vol(o_d, 5), expected=round(exp_c, 5), detail=o_d)
    record('fil_box.durable_var_cvx', 'committed' in o_d and contains(vol(o_d, 6), exp_var_box, 0.25),
           vol=vol(o_d, 6), approx_expected=round(exp_var_box, 4), detail=o_d)
    check_node('fil_box.bcd', 5, 'fil_dur_const_cvx')
    check_step_parity('fil_box.bcd', 5, vol(o_d, 5), 'fil_dur_const_cvx')
    check_node('fil_box.bcd', 6, 'fil_dur_var_cvx')
    check_step_parity('fil_box.bcd', 6, vol(o_d, 6), 'fil_dur_var_cvx', rel_tol=5e-4)
    check_show_roundtrip('fil_box.bcd', 'fil_dur_var_cvx', f"(fillet 1 (edge 1 {vert1['fa']} {vert1['fb']}) 1 3)")

    # 2. Oblique 60-deg straight convex fillet on equilateral triangular prism
    h_tri = 15.0 * math.sqrt(3.0)
    tri_vol = 0.5 * 30.0 * h_tri * 20.0
    o_t, _ = fresh(
        'fil_tri.bcd',
        f'(node 1 (prism 0 20 (region (path 0 0 (line 30 0) (line 15 {h_tri:.15f})))) (intent create 5 0 1 0))',
    )
    e60 = [e for e in parse_edges(cli('fil_tri.bcd', 'edges', '1')[0]) if e['deg'] is not None and abs(e['deg'] - 60.0) < 1e-4][0]
    o_t2, _ = cli(
        'fil_tri.bcd', 'apply',
        f"(node 2 (fillet 1 (edge 1 {e60['fa']} {e60['fb']}) 2) (intent remove any any 1 0))",
        f"(node 3 (fillet 1 (edge 1 {e60['fa']} {e60['fb']}) 1 2.5) (intent remove any any 1 0))",
    )
    # 60-deg dihedral -> alpha=30 deg -> removed area = R^2*(cot(30) - (pi/2 - pi/6)) = R^2*(sqrt(3) - pi/3)
    exp_tri_f = tri_vol - 4.0 * (math.sqrt(3.0) - PI / 3.0) * 20.0
    exp_tri_fv = tri_vol - (math.sqrt(3.0) - PI / 3.0) * 20.0 * (1.0 + 2.5 + 6.25) / 3.0
    record('fil_tri.oblique_60_const', 'committed' in o_t2 and contains(vol(o_t2, 2), exp_tri_f, 1e-2),
           vol=vol(o_t2, 2), expected=round(exp_tri_f, 5), detail=o_t2)
    record('fil_tri.oblique_60_var', 'committed' in o_t2 and contains(vol(o_t2, 3), exp_tri_fv, 0.35),
           vol=vol(o_t2, 3), approx_expected=round(exp_tri_fv, 4), detail=o_t2)
    check_node('fil_tri.bcd', 2, 'fil_tri_oblique60')
    check_step_parity('fil_tri.bcd', 2, vol(o_t2, 2), 'fil_tri_oblique60')
    check_node('fil_tri.bcd', 3, 'fil_tri_oblique60_var')
    check_step_parity('fil_tri.bcd', 3, vol(o_t2, 3), 'fil_tri_oblique60_var', rel_tol=5e-4)

    # 3. Concave straight fillet (constant-R AND variable-R) on stepped block
    v_step = 40.0 * 20.0 * 10.0 + 20.0 * 20.0 * 10.0  # 12000
    o_st, _ = fresh(
        'fil_step.bcd',
        '(node 1 (box 40 20 10) (intent create 6 0 1 0))',
        '(node 2 (pad 1 (face 1 n1.c0.top) 10 (region (path 0 0 (line 20 0) (line 20 20) (line 0 20)))) (intent add any any 1 0))',
    )
    e_ccv = [e for e in parse_edges(cli('fil_step.bcd', 'edges', '2')[0]) if e['kind'] == 'line' and e['sense'] == 'concave'][0]
    o_st2, _ = cli(
        'fil_step.bcd', 'apply',
        f"(node 3 (fillet 2 (edge 2 {e_ccv['fa']} {e_ccv['fb']}) 2) (intent add any any 1 0))",
        f"(node 4 (fillet 2 (edge 2 {e_ccv['fa']} {e_ccv['fb']}) 1 2.5) (intent add any any 1 0))",
    )
    exp_ccv_c = v_step + (1.0 - PI / 4.0) * 4.0 * 20.0
    exp_ccv_v = v_step + (1.0 - PI / 4.0) * 20.0 * (1.0 + 2.5 + 6.25) / 3.0
    record('fil_step.concave_const', 'committed' in o_st2 and contains(vol(o_st2, 3), exp_ccv_c, 1e-2),
           vol=vol(o_st2, 3), expected=round(exp_ccv_c, 5), detail=o_st2)
    record('fil_step.concave_var', 'committed' in o_st2 and contains(vol(o_st2, 4), exp_ccv_v, 0.3),
           vol=vol(o_st2, 4), approx_expected=round(exp_ccv_v, 4), detail=o_st2)
    check_node('fil_step.bcd', 3, 'fil_step_ccv_const')
    check_step_parity('fil_step.bcd', 3, vol(o_st2, 3), 'fil_step_ccv_const')
    check_node('fil_step.bcd', 4, 'fil_step_ccv_var')
    check_step_parity('fil_step.bcd', 4, vol(o_st2, 4), 'fil_step_ccv_var', rel_tol=5e-4)

    # 4. Circular fillets: convex cylinder rim, concave boss base, concave blind-hole floor
    o_c, _ = fresh(
        'fil_circ.bcd',
        '(node 1 (cylinder 10 20) (intent create 3 0 1 0))',
        '(node 2 (box 30 30 6) (intent create 6 0 1 0))',
        '(node 3 (pad 2 (face 2 n2.c0.top) 10 (region (circle 15 15 5))) (intent add any any 1 0))',
        '(node 4 (box 30 30 14) (intent create 6 0 1 0))',
        '(node 5 (holes 4 (face 4 n4.c0.top) 9 (hole 15 15 5)) (intent remove any any 1 0))',
    )
    ec_rims = [e for e in parse_edges(cli('fil_circ.bcd', 'edges', '1')[0]) if e['kind'] == 'circle' and e['sense'] == 'convex']
    ec_rim_bot = ec_rims[0]
    ec_rim_top = ec_rims[1]
    ec_boss = [e for e in parse_edges(cli('fil_circ.bcd', 'edges', '3')[0]) if e['kind'] == 'circle' and e['sense'] == 'concave'][0]
    ec_floor = [e for e in parse_edges(cli('fil_circ.bcd', 'edges', '5')[0]) if e['kind'] == 'circle' and e['sense'] == 'concave'][0]
    v_boss = 30.0 * 30.0 * 6.0 + PI * 25.0 * 10.0
    v_blind = 30.0 * 30.0 * 14.0 - PI * 25.0 * 9.0
    o_c2, _ = cli(
        'fil_circ.bcd', 'apply',
        f"(node 6 (fillet 1 (edge 1 {ec_rim_bot['fa']} {ec_rim_bot['fb']}) 2) (intent remove any any 1 0))",
        f"(node 7 (fillet 3 (edge 3 {ec_boss['fa']} {ec_boss['fb']}) 1.5) (intent add any any 1 0))",
        f"(node 8 (fillet 5 (edge 5 {ec_floor['fa']} {ec_floor['fb']}) 1.5) (intent add any any 1 0))",
        f"(node 9 (fillet 1 (edge 1 {ec_rim_top['fa']} {ec_rim_top['fb']}) 2) (intent remove any any 1 0))",
    )
    record('fil_circ.convex_rim_bot', 'committed' in o_c2 and vol(o_c2, 6) is not None and vol(o_c2, 6)[1] < PI * 100.0 * 20.0,
           vol=vol(o_c2, 6), detail=o_c2)
    record('fil_circ.convex_rim_top', 'committed' in o_c2 and vol(o_c2, 9) is not None and vol(o_c2, 9)[1] < PI * 100.0 * 20.0,
           vol=vol(o_c2, 9), detail=o_c2)
    record('fil_circ.concave_boss_base', 'committed' in o_c2 and vol(o_c2, 7) is not None and vol(o_c2, 7)[0] > v_boss,
           vol=vol(o_c2, 7), base_vol=round(v_boss, 4), detail=o_c2)
    record('fil_circ.concave_blind_floor', 'committed' in o_c2 and vol(o_c2, 8) is not None and vol(o_c2, 8)[0] > v_blind,
           vol=vol(o_c2, 8), base_vol=round(v_blind, 4), detail=o_c2)
    for nd, tag in [(6, 'fil_circ_rim_bot'), (9, 'fil_circ_rim_top'), (7, 'fil_circ_boss'), (8, 'fil_circ_floor')]:
        check_node('fil_circ.bcd', nd, tag)
        check_step_parity('fil_circ.bcd', nd, vol(o_c2, nd), tag)


def test_draft_generalized():
    # 1. Moved/rotated box draft, cylinder frustum draft, regular hexagon prism draft, sketch prism draft
    pts_hex = [(15.0 * math.cos(2 * PI * k / 6), 15.0 * math.sin(2 * PI * k / 6)) for k in range(6)]
    hex_path = f'(path {pts_hex[0][0]:.15f} {pts_hex[0][1]:.15f} ' + ' '.join(
        f'(line {x:.15f} {y:.15f})' for x, y in pts_hex[1:]
    ) + ')'
    out, _ = fresh(
        'draft_gen.bcd',
        '(node 1 (box 30 30 20) (intent create 6 0 1 0))',
        '(node 2 (move 1 10 20 5 0) (intent same 0 0 1 0))',
        '(node 3 (draft 2 3) (intent remove 6 0 1 0))',
        '(node 4 (cylinder 10 20) (intent create 3 0 1 0))',
        '(node 5 (draft 4 3) (intent remove 6 0 1 0))',
        f'(node 6 (prism 0 20 (region {hex_path})) (intent create 8 0 1 0))',
        '(node 7 (draft 6 2) (intent remove 8 0 1 0))',
        '(node 8 (plane xy 0) (intent same 0 0 0 0))',
        '(node 9 (sketch (pt p0 0 0 fixed) (pt p1 20 0 fixed) (pt p2 10 18 fixed) (path p0 (line p1) (line p2))) (intent same 0 0 0 0))',
        '(node 10 (prism (sketch 9) 0 15) (intent create 5 0 1 0))',
        '(node 11 (draft 10 1.5) (intent remove 5 0 1 0))',
    )
    exp_box_dr = (20.0 / 3.0) * (900.0 + 576.0 + 720.0)  # 14640
    exp_cyl_dr = (PI * 20.0 / 3.0) * (100.0 + 70.0 + 49.0)
    # Regular hexagon circumradius R=15 -> apothem a = 15*sqrt(3)/2; inset 2 -> apothem a2 = a - 2
    a_hex = 15.0 * math.sqrt(3.0) / 2.0
    area_h0 = 6.0 * a_hex * a_hex / math.sqrt(3.0)
    area_h1 = 6.0 * (a_hex - 2.0) ** 2 / math.sqrt(3.0)
    exp_hex_dr = (20.0 / 3.0) * (area_h0 + area_h1 + math.sqrt(area_h0 * area_h1))
    record('draft.moved_box', 'committed' in out and contains(vol(out, 3), exp_box_dr, 1e-3), vol=vol(out, 3), detail=out)
    record('draft.cyl_frustum', 'committed' in out and contains(vol(out, 5), exp_cyl_dr, 1e-2), vol=vol(out, 5), detail=out)
    record('draft.hex_prism', 'committed' in out and contains(vol(out, 7), exp_hex_dr, 1e-2),
           vol=vol(out, 7), expected=round(exp_hex_dr, 5), detail=out)
    record('draft.sketch_prism', 'committed' in out and vol(out, 11) is not None and vol(out, 11)[1] < 0.5 * 20.0 * 18.0 * 15.0,
           vol=vol(out, 11), detail=out)
    for nd, tag in [(3, 'draft_moved_box'), (5, 'draft_cyl'), (7, 'draft_hex'), (11, 'draft_sketch')]:
        check_node('draft_gen.bcd', nd, tag)
        check_step_parity('draft_gen.bcd', nd, vol(out, nd), tag)

    # 2. Multi-face planar draft: (draft BASE (face ND REF) DEG (face ND F1) (face ND F2)) & (plane P)
    frs = parse_frames(cli('draft_gen.bcd', 'faces', '1', '-f')[0])
    bot_f = [nm for nm, fr in frs.items() if 'n' in fr and fr['n'][2] < -0.9][0]
    side_x = [nm for nm, fr in frs.items() if 'n' in fr and fr['n'][0] > 0.9][0]
    side_y = [nm for nm, fr in frs.items() if 'n' in fr and fr['n'][1] > 0.9][0]
    o_mf, _ = cli(
        'draft_gen.bcd', 'apply',
        f'(node 12 (draft 1 (face 1 {bot_f}) 5 (face 1 {side_x}) (face 1 {side_y})) (intent remove any any 1 0))',
        f'(node 13 (draft 1 (plane 8) 5 (face 1 {side_x})) (intent remove any any 1 0))',
    )
    for bx, by, bz, dg in ((30.1, 30, 20, 5), (29.7, 31.3, 20, 5), (33.3, 30, 21.7, 5), (30, 30, 20, 7.5), (100, 50, 25, 2), (12.7, 25.4, 9.525, 4), (41, 23, 57, 6)):
        o_sz, _ = fresh('draft_size.bcd', f'(node 1 (box {bx} {by} {bz}) (intent create 6 0 1 0))',
                        f'(node 2 (draft 1 (face 1 {bot_f}) {dg} (face 1 {side_x}) (face 1 {side_y})) (intent remove any any 1 0))')
        tn = math.tan(math.radians(dg))
        want = bx * by * bz - (bx + by) * tn * bz * bz / 2.0 + tn * tn * bz ** 3 / 3.0
        record(f'draft.two_faces_{bx}x{by}x{bz}_{dg}deg', 'committed' in o_sz and contains(vol(o_sz, 2), want, 1e-6 * want), vol=vol(o_sz, 2), expected=round(want, 6), detail=o_sz)
    # Single face at 5 deg on 30x30x20 box removes wedge: 0.5 * (20*tan(5 deg)) * 20 * 30
    exp_1f = 18000.0 - 0.5 * (20.0 * math.tan(math.radians(5.0))) * 20.0 * 30.0
    # Two perpendicular faces at 5 deg remove two wedges minus corner pyramid:
    # dx = 20*tan(5 deg) -> Vol = integral_0^20 (30 - z*tan5)^2 dz = (20/3)*(900 + (30-dx)^2 + 30*(30-dx))
    dx = 20.0 * math.tan(math.radians(5.0))
    exp_2f = (20.0 / 3.0) * (900.0 + (30.0 - dx) ** 2 + 30.0 * (30.0 - dx))
    record('draft.multi_face_ref_face', 'committed' in o_mf and contains(vol(o_mf, 12), exp_2f, 1e-2),
           vol=vol(o_mf, 12), expected=round(exp_2f, 5), detail=o_mf)
    record('draft.multi_face_ref_plane', 'committed' in o_mf and contains(vol(o_mf, 13), exp_1f, 1e-2),
           vol=vol(o_mf, 13), expected=round(exp_1f, 5), detail=o_mf)
    check_node('draft_gen.bcd', 12, 'draft_mf_face')
    check_step_parity('draft_gen.bcd', 12, vol(o_mf, 12), 'draft_mf_face')
    check_node('draft_gen.bcd', 13, 'draft_mf_plane')
    check_step_parity('draft_gen.bcd', 13, vol(o_mf, 13), 'draft_mf_plane')
    check_show_roundtrip('draft_gen.bcd', 'draft_mf', f'(draft 1 (face 1 {bot_f}) 5 (face 1 {side_x}) (face 1 {side_y}))')


def test_shell_generalized():
    # 1. Moved box open shell, open cylinder cup, open-both-ends cylinder pipe
    out, _ = fresh(
        'shell_gen.bcd',
        '(node 1 (box 30 20 15) (intent create 6 0 1 0))',
        '(node 2 (move 1 5 5 5 0) (intent same 0 0 1 0))',
        '(node 3 (shell 2 2 open) (intent remove any any 1 0))',
        '(node 4 (cylinder 10 20) (intent create 3 0 1 0))',
        '(node 5 (shell 4 2 open) (intent remove any any 1 0))',
        '(node 6 (prism 0 15 (region (path 0 0 (line 30 0) (line 30 10) (line 10 10) (line 10 30) (line 0 30)))) (intent create 8 0 1 0))',
        '(node 7 (shell 6 1.5) (intent remove any any 1 0))',
        '(node 8 (shell 6 1.5 open) (intent remove any any 1 0))',
        '(node 9 (draft 1 2) (intent remove 6 0 1 0))',
    )
    exp_box_sh = 30.0 * 20.0 * 15.0 - 26.0 * 16.0 * 13.0
    exp_cyl_cup = PI * (100.0 * 20.0 - 64.0 * 18.0)
    # L-bracket area = 30*10 + 10*20 = 500; V = 7500
    # Inward offset by 1.5 -> inner L-bracket has legs (27x7) + (7x20) = 189 + 140 = 329? Wait:
    # Inner vertices: (1.5,1.5) -> (28.5,1.5) -> (28.5,8.5) -> (8.5,8.5) -> (8.5,28.5) -> (1.5,28.5)
    # Area_in = 27*7 + 7*20 = 189 + 140 = 329
    exp_l_closed = 500.0 * 15.0 - 329.0 * 12.0
    exp_l_open = 500.0 * 15.0 - 329.0 * 13.5
    record('shell.moved_box_open', 'committed' in out and contains(vol(out, 3), exp_box_sh, 1e-3), vol=vol(out, 3), detail=out)
    record('shell.cyl_open_cup', 'committed' in out and contains(vol(out, 5), exp_cyl_cup, 1e-2), vol=vol(out, 5), detail=out)
    record('shell.lbracket_closed', 'committed' in out and contains(vol(out, 7), exp_l_closed, 1e-2),
           vol=vol(out, 7), expected=round(exp_l_closed, 4), detail=out)
    record('shell.lbracket_open', 'committed' in out and contains(vol(out, 8), exp_l_open, 1e-2),
           vol=vol(out, 8), expected=round(exp_l_open, 4), detail=out)
    for nd, tag in [(3, 'shell_moved_box'), (5, 'shell_cyl_cup'), (7, 'shell_l_closed'), (8, 'shell_l_open')]:
        check_node('shell_gen.bcd', nd, tag)
        check_step_parity('shell_gen.bcd', nd, vol(out, nd), tag)

    # 2. Multi-face shell: cylinder pipe (both caps open), L-bracket (top + one end wall open), drafted frustum 3D half-space shell!
    fcyl = parse_frames(cli('shell_gen.bcd', 'faces', '4', '-f')[0])
    cyl_top = [nm for nm, fr in fcyl.items() if 'n' in fr and fr['n'][2] > 0.9][0]
    cyl_bot = [nm for nm, fr in fcyl.items() if 'n' in fr and fr['n'][2] < -0.9][0]

    flb = parse_frames(cli('shell_gen.bcd', 'faces', '6', '-f')[0])
    lb_top = [nm for nm, fr in flb.items() if 'n' in fr and fr['n'][2] > 0.9][0]
    lb_end = [nm for nm, fr in flb.items() if 'n' in fr and fr['n'][0] > 0.9 and fr['o'][0] > 20.0][0]

    fdr = parse_frames(cli('shell_gen.bcd', 'faces', '9', '-f')[0])
    dr_top = [nm for nm, fr in fdr.items() if 'n' in fr and fr['n'][2] > 0.9][0]

    o2, _ = cli(
        'shell_gen.bcd', 'apply',
        f'(node 10 (shell 4 2 (face 4 {cyl_top}) (face 4 {cyl_bot})) (intent remove any any 1 1))',
        f'(node 11 (shell 6 1.5 (face 6 {lb_top}) (face 6 {lb_end})) (intent remove any any 1 0))',
        f'(node 12 (shell 9 1.5 (face 9 {dr_top})) (intent remove any any 1 0))',
    )
    exp_pipe = PI * (100.0 - 64.0) * 20.0
    # L-bracket with x=30 wall also open: inner polygon extends past x=30, so removed area adds 1.5*7 = 10.5 -> 339.5
    exp_l_open2 = 500.0 * 15.0 - 339.5 * 13.5
    record('shell.cyl_pipe_2faces', 'committed' in o2 and contains(vol(o2, 10), exp_pipe, 1e-2),
           vol=vol(o2, 10), expected=round(exp_pipe, 4), detail=o2)
    record('shell.lbracket_top_and_end', 'committed' in o2 and contains(vol(o2, 11), exp_l_open2, 1e-2),
           vol=vol(o2, 11), expected=round(exp_l_open2, 4), detail=o2)
    record('shell.drafted_halfspace_3d', 'committed' in o2 and vol(o2, 12) is not None and vol(o2, 12)[1] < vol(out, 9)[0],
           vol=vol(o2, 12), base_vol=vol(out, 9), detail=o2)
    for nd, tag in [(10, 'shell_cyl_pipe'), (11, 'shell_l_2faces'), (12, 'shell_drafted_3d')]:
        check_node('shell_gen.bcd', nd, tag)
        check_step_parity('shell_gen.bcd', nd, vol(o2, nd), tag)
    check_show_roundtrip('shell_gen.bcd', 'shell_pipe', f'(shell 4 2 (face 4 {cyl_top}) (face 4 {cyl_bot}))')


def test_circular_patterns_arbitrary_n():
    # 1. (pattern BASE (circular N R)) for N=3,5,7,12 + off-axis R=0 for N=8 blades
    out, _ = fresh(
        'pat_circ.bcd',
        '(node 1 (cylinder 2 8) (intent create 3 0 1 0))',
        '(node 2 (pattern 1 (circular 3 20)) (intent add any any 3 0))',
        '(node 3 (pattern 1 (circular 5 20)) (intent add any any 5 0))',
        '(node 4 (pattern 1 (circular 7 20)) (intent add any any 7 0))',
        '(node 5 (pattern 1 (circular 12 30)) (intent add any any 12 0))',
        '(node 6 (box 8 2 10) (intent create 6 0 1 0))',
        '(node 7 (move 6 12 -1 0 0) (intent same 0 0 1 0))',
        '(node 8 (pattern 7 (circular 8 0)) (intent add any any 8 0))',
    )
    v_cyl = PI * 4.0 * 8.0
    for nd, n in [(2, 3), (3, 5), (4, 7), (5, 12)]:
        record(f'pat_circ.N{n}', 'committed' in out and contains(vol(out, nd), n * v_cyl, 1e-2),
               vol=vol(out, nd), expected=round(n * v_cyl, 4), detail=out)
        check_node('pat_circ.bcd', nd, f'pat_circ_N{n}')
        check_step_parity('pat_circ.bcd', nd, vol(out, nd), f'pat_circ_N{n}', expect_solids=n)

    record('pat_circ.N8_R0_blades', 'committed' in out and contains(vol(out, 8), 8.0 * 160.0, 1e-3),
           vol=vol(out, 8), expected=1280.0, detail=out)
    check_node('pat_circ.bcd', 8, 'pat_circ_N8_R0')
    check_step_parity('pat_circ.bcd', 8, vol(out, 8), 'pat_circ_N8_R0', expect_solids=8)

    # 2. (pattern-holes BASE FACE (circular N RAD CX CY) (hole R) through) for N=3,5,7,12 + datum plane
    out2, _ = fresh(
        'ph_circ.bcd',
        '(node 1 (box 60 60 10) (intent create 6 0 1 0))',
        '(node 2 (plane xy 10) (intent same 0 0 0 0))',
        '(node 3 (pattern-holes 1 (face 1 n1.c0.top) (circular 3 18 30 30) (hole 2) through) (intent remove any any 1 3))',
        '(node 4 (pattern-holes 1 (face 1 n1.c0.top) (circular 5 18 30 30) (hole 2) through) (intent remove any any 1 5))',
        '(node 5 (pattern-holes 1 (face 1 n1.c0.top) (circular 7 18 30 30) (hole 2) through) (intent remove any any 1 7))',
        '(node 6 (pattern-holes 1 (plane 2) (circular 12 20 30 30) (hole 1.5) through) (intent remove any any 1 12))',
    )
    for nd, n, r in [(3, 3, 2.0), (4, 5, 2.0), (5, 7, 2.0), (6, 12, 1.5)]:
        exp = 36000.0 - n * PI * (r ** 2) * 10.0
        record(f'ph_circ.N{n}', 'committed' in out2 and contains(vol(out2, nd), exp, 1e-2),
               vol=vol(out2, nd), expected=round(exp, 4), detail=out2)
        check_node('ph_circ.bcd', nd, f'ph_circ_N{n}')
        check_step_parity('ph_circ.bcd', nd, vol(out2, nd), f'ph_circ_N{n}')


def test_refusals():
    out, _ = fresh(
        'refuse33.bcd',
        '(node 1 (box 20 15 10) (intent create 6 0 1 0))',
        '(node 2 (plane xy 0) (intent same 0 0 0 0))',
        '(node 3 (sketch (pt p0 0 0 fixed) (pt p1 10 0 fixed) (pt p2 10 10 fixed) (path p0 (line p1) (line p2))) (intent same 0 0 0 0))',
        '(node 4 (pad 1 (face 1 n1.c0.top) 10 (region (path 0 0 (line 10 0) (line 10 15) (line 0 15)))) (intent add any any 1 0))',
        '(node 5 (cylinder 10 20) (intent create 3 0 1 0))',
    )
    record('refuse.setup', 'committed' in out, detail=out)

    # edges on plane & sketch
    ep, _ = cli('refuse33.bcd', 'edges', '2')
    es, _ = cli('refuse33.bcd', 'edges', '3')
    record('refuse.edges_plane', 'datum-plane-not-a-solid' in ep, detail=ep)
    record('refuse.edges_sketch', 'sketch-not-a-solid' in es, detail=es)

    # Identify concave edge on node 4 and circular edge on node 5
    e_ccv = [e for e in parse_edges(cli('refuse33.bcd', 'edges', '4')[0]) if e['kind'] == 'line' and e['sense'] == 'concave'][0]
    e_cyl = [e for e in parse_edges(cli('refuse33.bcd', 'edges', '5')[0]) if e['kind'] == 'circle'][0]
    frs1 = parse_frames(cli('refuse33.bcd', 'faces', '1', '-f')[0])
    top1 = [nm for nm, fr in frs1.items() if 'n' in fr and fr['n'][2] > 0.9][0]
    bot1 = [nm for nm, fr in frs1.items() if 'n' in fr and fr['n'][2] < -0.9][0]

    cases = [
        ('chamfer_concave', f"(node 10 (chamfer 4 (edge 4 {e_ccv['fa']} {e_ccv['fb']}) 1) (intent remove any any 1 0))", 'edge-not-convex'),
        ('chamfer_nonshared', f'(node 10 (chamfer 1 (edge 1 {top1} {bot1}) 1) (intent remove any any 1 0))', 'faces-share-no-edge'),
        ('fillet_nonshared', f'(node 10 (fillet 1 (edge 1 {top1} {bot1}) 1) (intent remove any any 1 0))', 'faces-share-no-edge'),
        ('fillet_circ_var', f"(node 10 (fillet 5 (edge 5 {e_cyl['fa']} {e_cyl['fb']}) 1 2) (intent remove any any 1 0))", 'fillet-circle-variable-not-supported'),
        ('draft_consumes', '(node 10 (draft 1 12) (intent remove any any 1 0))', 'draft-consumes-face'),
        ('draft_parallel', f'(node 10 (draft 1 (face 1 {bot1}) 5 (face 1 {top1})) (intent remove any any 1 0))', 'draft-face-parallel-to-pull'),
        ('shell_consumes', '(node 10 (shell 1 8) (intent remove any any 1 0))', 'shell-consumes-solid'),
        ('shell_missing_face', '(node 10 (shell 1 1 (face 1 n1.c0.bogus)) (intent remove any any 1 0))', 'face-not-found'),
        ('pat_circ_n0', '(node 10 (pattern 5 (circular 0 20)) (intent add any any any any))', 'pattern-count-not-admitted'),
        ('pat_circ_r0_overlap', '(node 10 (pattern 5 (circular 6 0)) (intent add any any any any))', 'pattern-copies-overlap'),
        ('ph_circ_n0', '(node 10 (pattern-holes 1 (face 1 n1.c0.top) (circular 0 5 10 7.5) (hole 1) through) (intent remove any any any any))', 'pattern-count-not-admitted'),
    ]
    for name, edit, needle in cases:
        o, _ = cli('refuse33.bcd', 'apply', edit)
        record(f'refuse.{name}', needle in o and 'rejected' in o, detail=o)


def main():
    test_edges_and_obj_groups()
    test_chamfer_generalized()
    test_fillet_generalized_and_variable()
    test_draft_generalized()
    test_shell_generalized()
    test_circular_patterns_arbitrary_n()
    test_refusals()
    n_ok = sum(1 for r in RESULTS if r['ok'])
    print(f'\nSUMMARY: {n_ok}/{len(RESULTS)} passed')
    sys.exit(0 if n_ok == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
