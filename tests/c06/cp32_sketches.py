import json
import math
import os
import re
import subprocess
import sys
import time

BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
WORK = '/tmp/bc-cp32'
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


def geom(*args):
    return wsl(BIN, 'geom', *args)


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
        print('  detail:', str(info['detail'])[:500], flush=True)


def vol(out, node):
    m = re.search(rf'node {node}: ok .*?volume=\[([^,]+), ([^\]]+)\]', out)
    return (float(m.group(1)), float(m.group(2))) if m else None


def contains(iv, x, pad=1e-6):
    return iv is not None and (iv[0] - pad) <= x <= (iv[1] + pad)


def parse_solved(out):
    pts = {}
    vs = {}
    for ln in out.splitlines():
        m = re.match(r'^pt\s+(\S+)\s+([-0-9.eE+]+)\s+([-0-9.eE+]+)\s+(fixed|free)$', ln.strip())
        if m:
            pts[m.group(1)] = (float(m.group(2)), float(m.group(3)))
        m2 = re.match(r'^var\s+(\S+)\s+([-0-9.eE+]+)\s+(fixed|free)$', ln.strip())
        if m2:
            vs[m2.group(1)] = float(m2.group(2))
    return pts, vs


def near(a, b, tol=1e-7):
    return abs(a - b) <= tol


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


def check_step_parity(design, node, iv_vol, label, rel_tol=1e-5):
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
    ok = oc['valid'] and oc['n_solids'] == 1 and rel < rel_tol
    record(f'{label}.step_occt', ok, occt_vol=round(oc['volume'], 6), bc_vol=round(mid, 6), rel_err=rel, faces=oc['faces'], valid=oc['valid'])


def test_solver_constraints():
    # 1. Rectangle with horizontal, vertical, hdist, vdist, fully-constrained
    out, _ = geom(
        'solve_sketch',
        '(sketch (pt p0 0 0 fixed) (pt p1 18 1) (pt p2 19 9) (pt p3 1 11) '
        '(horizontal p0 p1) (vertical p1 p2) (horizontal p2 p3) (vertical p3 p0) '
        '(hdist p0 p1 20) (vdist p1 p2 10) (fully-constrained) '
        '(path p0 (line p1) (line p2) (line p3)))',
    )
    pts, _ = parse_solved(out)
    ok = (
        'sketch status=ok dof=0 red=[]' in out
        and 'regions=1' in out
        and near(pts.get('p1', (0, 0))[0], 20.0) and near(pts.get('p1', (0, 0))[1], 0.0)
        and near(pts.get('p2', (0, 0))[0], 20.0) and near(pts.get('p2', (0, 0))[1], 10.0)
        and near(pts.get('p3', (0, 0))[0], 0.0) and near(pts.get('p3', (0, 0))[1], 10.0)
    )
    record('solve.rect_full', ok, pts=pts, detail=out)

    # 2. Angle (60 deg equilateral triangle), equal, midpoint, on-line
    out, _ = geom(
        'solve_sketch',
        '(sketch (pt a 0 0 fixed) (pt b 9 1) (pt c 5 8) (pt m 5 1) (pt q 3 0.5) '
        '(horizontal a b) (dist a b 10) (equal a b a c) (angle a b a c 60) '
        '(midpoint m a b) (on-line q a b) (fix-x q 3))',
    )
    pts, _ = parse_solved(out)
    ok = (
        'sketch status=ok dof=0' in out
        and near(pts.get('b', (0, 0))[0], 10.0) and near(pts.get('b', (0, 0))[1], 0.0)
        and near(pts.get('c', (0, 0))[0], 5.0) and near(pts.get('c', (0, 0))[1], 5.0 * math.sqrt(3.0))
        and near(pts.get('m', (0, 0))[0], 5.0) and near(pts.get('m', (0, 0))[1], 0.0)
        and near(pts.get('q', (0, 0))[0], 3.0) and near(pts.get('q', (0, 0))[1], 0.0)
    )
    record('solve.angle_equal_mid_online', ok, pts=pts, detail=out)

    # 3. Coincident, fix, fix-y, parallel, perp
    out, _ = geom(
        'solve_sketch',
        '(sketch (pt p0 1 1) (pt p1 12 2) (pt p2 11 8) (pt p3 2 7) (pt p4 1 2) '
        '(fix p0 0 0) (fix-y p1 0) (dist p0 p1 10) '
        '(perp p0 p1 p1 p2) (dist p1 p2 6) '
        '(parallel p0 p1 p3 p2) (parallel p1 p2 p0 p3) (coincident p4 p0))',
    )
    pts, _ = parse_solved(out)
    ok = (
        'sketch status=ok dof=0' in out
        and near(pts.get('p2', (0, 0))[0], 10.0) and near(pts.get('p2', (0, 0))[1], 6.0)
        and near(pts.get('p3', (0, 0))[0], 0.0) and near(pts.get('p3', (0, 0))[1], 6.0)
        and near(pts.get('p4', (0, 0))[0], 0.0) and near(pts.get('p4', (0, 0))[1], 0.0)
    )
    record('solve.coinc_fix_par_perp', ok, pts=pts, detail=out)

    # 4. Tangent line-circle, tangent-cc, on-circle, radius, fix-var, same
    out, _ = geom(
        'solve_sketch',
        '(sketch (pt a 0 0 fixed) (pt b 20 0 fixed) (pt o1 5 4) (pt o2 14 4) (pt p 8.5 4.2) '
        '(var r1 4.5) (var r2 3.5) (var r3 3.5) '
        '(radius r1 4) (fix-var r2 3) (same r3 r2) '
        '(tangent a b o1 r1) (fix-x o1 5) '
        '(tangent a b o2 r2) (tangent-cc o1 r1 o2 r2) '
        '(on-circle p o1 r1) (horizontal o1 p))',
    )
    pts, vs = parse_solved(out)
    # o1 = (5, 4), r1 = 4, o2.y = 3, r2 = 3, dist(o1, o2) = 7 -> dx = sqrt(49 - 1) = sqrt(48) = 4*sqrt(3); p = (9, 4)
    exp_x2 = 5.0 + math.sqrt(48.0)
    ok = (
        'sketch status=ok dof=0 red=[]' in out
        and near(pts.get('o1', (0, 0))[0], 5.0) and near(pts.get('o1', (0, 0))[1], 4.0)
        and near(pts.get('o2', (0, 0))[0], exp_x2) and near(pts.get('o2', (0, 0))[1], 3.0)
        and near(pts.get('p', (0, 0))[0], 9.0) and near(pts.get('p', (0, 0))[1], 4.0)
        and near(vs.get('r1', 0.0), 4.0) and near(vs.get('r2', 0.0), 3.0) and near(vs.get('r3', 0.0), 3.0)
    )
    record('solve.tangent_lc_cc_oncirc_vars', ok, pts=pts, vs=vs, detail=out)

    # 5. Mirror symmetry across tilted line y = x (axis from (0,0) to (10,10))
    out, _ = geom(
        'solve_sketch',
        '(sketch (pt ax0 0 0 fixed) (pt ax1 10 10 fixed) (pt p 2 7 fixed) (pt q 6 1) '
        '(symmetric p q ax0 ax1) (fully-constrained))',
    )
    pts, _ = parse_solved(out)
    ok = (
        'sketch status=ok dof=0 red=[]' in out
        and near(pts.get('q', (0, 0))[0], 7.0) and near(pts.get('q', (0, 0))[1], 2.0)
    )
    record('solve.symmetric_tilted', ok, pts=pts, detail=out)

    # 6. Redundant constraint detection
    out, _ = geom(
        'solve_sketch',
        '(sketch (pt a 0 0 fixed) (pt b 10 0 fixed) (pt c 10 5) '
        '(vertical b c) (vdist b c 5) (hdist a c 10))',
    )
    ok = 'sketch status=ok dof=0 red=[3]' in out or ('sketch status=ok dof=0 red=[' in out and 'red=[]' not in out)
    record('solve.redundant_detection', ok, detail=out)

    # 7. Under-constrained DOF reporting and fully-constrained gate
    out_u, _ = geom('solve_sketch', '(sketch (pt a 0 0 fixed) (pt b 5 2))')
    out_g, _ = geom('solve_sketch', '(sketch (pt a 0 0 fixed) (pt b 5 2) (fully-constrained))')
    record('solve.underconstrained_dof', 'sketch status=ok dof=2' in out_u, detail=out_u)
    record('solve.fully_constrained_gate', 'sketch-underconstrained: dof=2' in out_g, detail=out_g)

    # 8. Certified over-constrained conflict reporting
    out_c1, _ = geom('solve_sketch', '(sketch (pt a 0 0 fixed) (pt b 10 0 fixed) (dist a b 15))')
    record('solve.conflict_simple', 'sketch status=conflict certified=true ids=[1]' in out_c1, detail=out_c1)

    out_c2, _ = geom(
        'solve_sketch',
        '(sketch (pt a 0 0 fixed) (pt b 9 0) (pt c 5 4) '
        '(horizontal a b) (dist a b 10) (dist a c 3) (dist b c 3))',
    )
    record('solve.conflict_triangle', 'sketch status=conflict certified=true' in out_c2, detail=out_c2)


def test_sketch_solids_and_hosts():
    # Parametric constrained stadium/slot sketch with tangent arcs and central hole
    out, _ = fresh(
        'sk_solid.bcd',
        '(param L 30)',
        '(param R 8)',
        '(param HR 3)',
        '(param H 10)',
        # Node 1: constrained stadium slot on XY with arcs tangent to top/bottom lines + center hole
        '(node 1 (sketch '
        '(pt c0 0 0 fixed) (pt c1 28 1) '
        '(pt b0 0 -7) (pt b1 28 -7) (pt t1 28 7) (pt t0 0 7) '
        '(var rad R fixed) (var hrad HR fixed) '
        '(horizontal c0 c1) (dist c0 c1 L) '
        '(vertical c0 b0) (vdist b0 c0 R) '
        '(vertical c1 b1) (vdist b1 c1 R) '
        '(vertical c1 t1) (vdist c1 t1 R) '
        '(vertical c0 t0) (vdist c0 t0 R) '
        '(fully-constrained) '
        '(region (path b0 (line b1) (arc c1 rad t1 ccw) (line t0) (arc c0 rad b0 ccw)) (circle c0 hrad))) '
        '(intent same 0 0 0 0))',
        # Node 2: prism from sketch 1
        '(node 2 (prism (sketch 1) 0 H) (intent create any any 1 1))',
        # Node 3: symmetric trapezoid sketch on tilted datum plane (30 deg about x)
        '(node 3 (plane xy 15) (intent same 0 0 0 0))',
        '(node 4 (plane angle 3 x 30) (intent same 0 0 0 0))',
        '(node 5 (sketch (plane 4) '
        '(pt ax0 0 0 fixed) (pt ax1 0 10 fixed) '
        '(pt p0 -10 0 fixed) (pt p1 9 1) (pt p2 6 11) (pt p3 -6 12 fixed) '
        '(symmetric p0 p1 ax0 ax1) (symmetric p3 p2 ax0 ax1) (fully-constrained) '
        '(path p0 (line p1) (line p2) (line p3))) '
        '(intent same 0 0 0 0))',
        '(node 6 (prism (sketch 5) 0 5) (intent create 6 0 1 0))',
        # Node 7: move & rotate sketch 5 and extrude
        '(node 7 (move 5 25 0 0 0) (intent same 0 0 0 0))',
        '(node 8 (rotate 7 z 45) (intent same 0 0 0 0))',
        '(node 9 (prism (sketch 8) 0 5) (intent create 6 0 1 0))',
        # Node 10: constrained sketch revolved about local y (annular frustum / sleeve)
        '(node 10 (sketch '
        '(pt p0 6 0 fixed) (pt p1 12 0) (pt p2 10 15) (pt p3 6 15) '
        '(horizontal p0 p1) (hdist p0 p1 6) '
        '(vertical p0 p3) (vdist p0 p3 15) '
        '(horizontal p3 p2) (hdist p3 p2 4) '
        '(fully-constrained) '
        '(path p0 (line p1) (line p2) (line p3))) '
        '(intent same 0 0 0 0))',
        '(node 11 (revolve (sketch 10)) (intent create any any 1 1))',
    )
    record('solid.build_all', 'committed' in out, detail=out)

    # Stadium area: 2*R*L + pi*R^2 - pi*HR^2; volume = area * H
    exp_v2 = (2.0 * 8.0 * 30.0 + PI * 8.0 ** 2 - PI * 3.0 ** 2) * 10.0
    record('solid.stadium_vol', contains(vol(out, 2), exp_v2, 1e-4), got=vol(out, 2), exp=exp_v2)

    # Symmetric trapezoid area: 0.5 * (20 + 12) * 12 = 192; height 5 -> vol = 960
    record('solid.tilted_sym_vol', contains(vol(out, 6), 960.0, 1e-4), got=vol(out, 6), exp=960.0)
    record('solid.moved_rot_sk_vol', contains(vol(out, 9), 960.0, 1e-4), got=vol(out, 9), exp=960.0)

    # Revolved sleeve: outer frustum (R0=12, R1=10, h=15) minus inner cylinder (r=6, h=15)
    exp_v11 = (PI * 15.0 / 3.0) * (12.0 ** 2 + 12.0 * 10.0 + 10.0 ** 2) - PI * 6.0 ** 2 * 15.0
    record('solid.revolve_sk_vol', contains(vol(out, 11), exp_v11, 1e-4), got=vol(out, 11), exp=exp_v11)

    # Inspect sketch via faces -f and solve_sketch (by node ID & inline with design params)
    f5, _ = cli('sk_solid.bcd', 'faces', '5', '-f')
    record('solid.sketch_faces_frame', 'sketch dof=0 red=[] regions=1 frame o=' in f5, detail=f5)

    ss1, _ = cli('sk_solid.bcd', 'solve_sketch', '1')
    pts1, _ = parse_solved(ss1)
    record('solid.solve_sketch_node', 'sketch status=ok dof=0' in ss1 and near(pts1.get('c1', (0, 0))[0], 30.0), detail=ss1)

    ss_inl, _ = cli('sk_solid.bcd', 'solve_sketch', '(sketch (pt a 0 0 fixed) (pt b 10 1) (horizontal a b) (dist a b L))')
    pts_i, _ = parse_solved(ss_inl)
    record('solid.solve_sketch_inline_param', 'sketch status=ok dof=0' in ss_inl and near(pts_i.get('b', (0, 0))[0], 30.0), detail=ss_inl)

    # Show round-trip: serialize design -> write to new file -> eval gives identical volumes
    sh, _ = cli('sk_solid.bcd', 'show')
    record('solid.show_contains_sketch', '(sketch ' in sh and '(prism (sketch 1)' in sh and '(revolve (sketch 10))' in sh, detail=sh[:400])
    wsl('python3', '-c', f"open('{WORK}/rt.bcd','w').write({sh!r})")
    rt_ev, _ = cli('rt.bcd', 'eval')
    record('solid.roundtrip_eval', contains(vol(rt_ev, 2), exp_v2, 1e-4) and contains(vol(rt_ev, 6), 960.0, 1e-4) and contains(vol(rt_ev, 11), exp_v11, 1e-4), detail=rt_ev)

    # Parametric update: change L=40, R=10 -> stadium volume updates automatically
    ed, _ = cli('sk_solid.bcd', 'apply', '(param L 40)', '(param R 10)')
    exp_v2_new = (2.0 * 10.0 * 40.0 + PI * 10.0 ** 2 - PI * 3.0 ** 2) * 10.0
    record('solid.param_update', 'committed' in ed and contains(vol(ed, 2), exp_v2_new, 1e-4), got=vol(ed, 2), exp=exp_v2_new, detail=ed)

    # OCCT STEP parity on all sketch-generated solids
    for nd, tag in [(2, 'sk_stadium'), (6, 'sk_tilted_sym'), (9, 'sk_moved_rot'), (11, 'sk_revolve')]:
        chk, _ = cli('sk_solid.bcd', 'check', str(nd))
        record(f'{tag}.check', chk.strip().startswith('ok'), detail=chk)
        check_step_parity('sk_solid.bcd', nd, vol(ed, nd), tag)


def test_pad_pocket_on_faces_and_rotated():
    # Base prism with 45-deg angled wall (trapezoid 40 bottom, 20 top, height 20, extruded 30 in z)
    # Plus rotated box, plus drafted planar-patch solid
    out, _ = fresh(
        'sk_feat.bcd',
        # Node 1: 45-deg angled prism wall
        '(node 1 (prism 0 30 (region (path 0 0 (line 40 0) (line 30 20) (line 10 20)))) (intent create 6 0 1 0))',
        # Node 2: constrained square sketch hosted on angled wall n1.c0.wall.1.0
        '(node 2 (sketch (face 1 n1.c0.wall.1.0) '
        '(pt p0 6 8 fixed) (pt p1 12 8.5) (pt p2 12.5 14) (pt p3 6.5 14) '
        '(horizontal p0 p1) (vertical p1 p2) (horizontal p2 p3) (vertical p3 p0) '
        '(hdist p0 p1 6) (vdist p1 p2 6) (fully-constrained) '
        '(path p0 (line p1) (line p2) (line p3))) '
        '(intent same 0 0 0 0))',
        # Node 3: pad from sketch 2 (+4 outward)
        '(node 3 (pad 1 (sketch 2) 4) (intent add any any 1 0))',
        # Node 4: circular constrained sketch on open portion of same angled wall for blind pocket (-3 inward)
        '(node 4 (sketch (face 1 n1.c0.wall.1.0) '
        '(pt c 16 18 fixed) (var r 2) (radius r 2) (fully-constrained) '
        '(circle c r)) '
        '(intent same 0 0 0 0))',
        '(node 5 (pocket 3 (sketch 4) 3) (intent remove any any 1 0))',
        # Node 6: rotated box (30 deg about y, 20 deg about z)
        '(node 6 (box 30 24 12) (intent create 6 0 1 0))',
        '(node 7 (rotate 6 y 30) (intent same 0 0 1 0))',
        '(node 8 (rotate 7 z 20) (intent same 0 0 1 0))',
        # Node 9: constrained sketch on top face of rotated box -> pad + through pocket
        '(node 9 (sketch (face 8 n6.c0.top) '
        '(pt a 8 6 fixed) (pt b 18 7) (pt c 17 15) (pt d 8 15) '
        '(horizontal a b) (vertical b c) (horizontal c d) (vertical d a) '
        '(hdist a b 10) (vdist b c 8) (fully-constrained) '
        '(path a (line b) (line c) (line d))) '
        '(intent same 0 0 0 0))',
        '(node 10 (pad 8 (sketch 9) 5) (intent add any any 1 0))',
        '(node 11 (sketch (face 8 n6.c0.top) '
        '(pt cc 13 10 fixed) (var rad 2.5) (radius rad 2.5) (fully-constrained) '
        '(circle cc rad)) '
        '(intent same 0 0 0 0))',
        '(node 12 (pocket 10 (sketch 11) through) (intent remove any any 1 1))',
        # Node 13: drafted solid via (draft ...) and sketch pad on its drafted planar wall
        '(node 13 (box 30 30 16) (intent create 6 0 1 0))',
        '(node 14 (draft 13 2) (intent remove any any 1 0))',
    )
    record('feat.base_and_rotated', 'committed' in out, detail=out)

    # Check angled prism volumes: base = 0.5*(40+20)*20*30 = 18000; +pad 6*6*4 = 144 -> 18144;
    # -blind pocket pi*2^2*3 = 12*pi -> 18144 - 12*pi
    v_base = 18000.0
    v_angled_pad = v_base + 144.0
    v_angled_pkt = v_angled_pad - PI * 4.0 * 3.0
    v_rot = 30.0 * 24.0 * 12.0  # 8640
    v_rot_pad = v_rot + 10.0 * 8.0 * 5.0  # 9040
    v_rot_thru = v_rot_pad - PI * 2.5 ** 2 * 17.0  # cuts through both box (12) and pad (5) = 17!
    record('feat.angled_pad_vol', contains(vol(out, 3), v_angled_pad, 1e-4), got=vol(out, 3), exp=v_angled_pad)
    record('feat.angled_pocket_vol', contains(vol(out, 5), v_angled_pkt, 1e-4), got=vol(out, 5), exp=v_angled_pkt)
    record('feat.rot_pad_vol', contains(vol(out, 10), v_rot_pad, 1e-4), got=vol(out, 10), exp=v_rot_pad)
    record('feat.rot_thru_vol', contains(vol(out, 12), v_rot_thru, 1e-3), got=vol(out, 12), exp=v_rot_thru)

    # Verify sealed cavity from a sketch buried under the pad is refused cleanly
    out_seal, _ = cli(
        'sk_feat.bcd', 'apply',
        '(node 20 (sketch (face 1 n1.c0.wall.1.0) (pt c 9 11 fixed) (var r 2) (radius r 2) (circle c r)) (intent same 0 0 0 0))',
        '(node 21 (pocket 3 (sketch 20) 3) (intent remove any any 1 0))',
    )
    record('feat.sealed_cavity_refused', 'feature-sealed-cavity' in out_seal and 'rejected' in out_seal, detail=out_seal)

    # Now add a sketch pad on a drafted planar-patch face!
    f14, _ = cli('sk_feat.bcd', 'faces', '14', '-f')
    # Pick first planar-patch wall on node 14
    m = re.search(r'^(\S+)\s+planar-patch\s+', f14, re.M)
    draft_face = m.group(1) if m else ''
    record('feat.draft_face_found', bool(draft_face), face=draft_face, detail=f14)
    if draft_face:
        out2, _ = cli(
            'sk_feat.bcd', 'apply',
            # Node 17: constrained sketch on drafted planar-patch wall -> pad +3
            f'(node 17 (sketch (face 14 {draft_face}) '
            '(pt a 10 4 fixed) (pt b 16 4.5) (pt c 16 10) (pt d 10 10) '
            '(horizontal a b) (vertical b c) (horizontal c d) (vertical d a) '
            '(hdist a b 6) (vdist b c 6) (fully-constrained) '
            '(path a (line b) (line c) (line d))) '
            '(intent same 0 0 0 0))',
            '(node 18 (pad 14 (sketch 17) 3) (intent add any any 1 0))',
        )
        record('feat.draft_pad', 'committed' in out2, detail=out2)
        v14 = vol(out2, 14)
        exp_v18 = 0.5 * (v14[0] + v14[1]) + 6.0 * 6.0 * 3.0 if v14 else 0.0
        record('feat.draft_pad_vol', contains(vol(out2, 18), exp_v18, 1e-3), got=vol(out2, 18), exp=exp_v18)

        for nd, tag in [(3, 'sk_angled_pad'), (5, 'sk_angled_pocket'), (12, 'sk_rot_thru'), (18, 'sk_draft_pad')]:
            chk, _ = cli('sk_feat.bcd', 'check', str(nd))
            record(f'{tag}.check', chk.strip().startswith('ok'), detail=chk)
            check_step_parity('sk_feat.bcd', nd, vol(out2, nd), tag)


def test_sketch_refusals():
    out, _ = fresh(
        'sk_refuse.bcd',
        '(node 1 (box 20 20 10) (intent create 6 0 1 0))',
        '(node 2 (plane xy) (intent same 0 0 0 0))',
        '(node 3 (sketch (pt a 0 0 fixed) (pt b 10 0 fixed) (pt c 10 10 fixed) (pt d 0 10 fixed) (path a (line b) (line c) (line d))) (intent same 0 0 0 0))',
        '(node 4 (sketch (pt a 0 0 fixed) (pt b 10 0 fixed) (dist a b 10)) (intent same 0 0 0 0))',
    )
    record('refuse.setup', 'committed' in out, detail=out)

    cases = [
        ('overconstrained', '(node 10 (sketch (pt a 0 0 fixed) (pt b 10 0 fixed) (dist a b 15)) (intent same 0 0 0 0))', 'sketch-constraints-conflict'),
        ('underconstrained', '(node 10 (sketch (pt a 0 0 fixed) (pt b 5 5) (fully-constrained)) (intent same 0 0 0 0))', 'sketch-underconstrained'),
        ('self_intersecting', '(node 10 (sketch (pt a 0 0 fixed) (pt b 10 10 fixed) (pt c 10 0 fixed) (pt d 0 10 fixed) (path a (line b) (line c) (line d))) (intent same 0 0 0 0))', 'sketch-profile-curves-cross-or-touch'),
        ('prism_no_profile', '(node 10 (prism (sketch 4) 0 5) (intent create any any any any))', 'sketch-has-no-profile'),
        ('revolve_no_profile', '(node 10 (revolve (sketch 4)) (intent create any any any any))', 'sketch-has-no-profile'),
        ('pad_no_profile', '(node 10 (pad 1 (sketch 4) 5) (intent add any any any any))', 'sketch-has-no-profile'),
        ('pocket_no_profile', '(node 10 (pocket 1 (sketch 4) 5) (intent remove any any any any))', 'sketch-has-no-profile'),
        ('prism_non_sketch', '(node 10 (prism (sketch 1) 0 5) (intent create any any any any))', 'not-a-sketch'),
        ('revolve_non_sketch', '(node 10 (revolve (sketch 1)) (intent create any any any any))', 'not-a-sketch'),
        ('pad_non_sketch', '(node 10 (pad 1 (sketch 2) 5) (intent add any any any any))', 'not-a-sketch'),
        ('union_with_sketch', '(node 10 (union 1 3) (intent add any any any any))', 'sketch-not-a-solid'),
        ('chamfer_sketch', '(node 10 (chamfer 3 1) (intent remove any any any any))', 'sketch-not-a-solid'),
        ('pad_base_sketch', '(node 10 (pad 3 (face 1 n1.c0.top) 2 (region (circle 5 5 2))) (intent add any any any any))', 'sketch-not-a-solid'),
        ('holes_sketch_sel', '(node 10 (holes 1 (sketch 3) 5 (hole 5 5 2)) (intent remove any any any any))', 'holes-does-not-take-sketch'),
    ]
    for name, edit, needle in cases:
        o, _ = cli('sk_refuse.bcd', 'apply', edit)
        record(f'refuse.{name}', needle in o and 'rejected' in o, detail=o)

    # Solid-only CLI verbs on sketch node 3
    for verb, extra, needle in [
        ('check', [], 'sketch-not-a-solid'),
        ('mass', [], 'sketch-not-a-solid'),
        ('zone', [], 'sketch-has-no-volume'),
        ('step', [f'{WORK}/bad.step'], 'sketch-not-a-solid'),
        ('tess', [f'{WORK}/bad.obj'], 'sketch-not-a-solid'),
        ('stl', [f'{WORK}/bad.stl'], 'sketch-not-a-solid'),
        ('3mf', [f'{WORK}/bad.3mf'], 'sketch-not-a-solid'),
        ('make', ['mill'], 'sketch-not-a-solid'),
        ('drawing', [f'{WORK}/bad.dxf'], 'sketch-not-a-solid'),
    ]:
        o, _ = cli('sk_refuse.bcd', verb, '3', *extra)
        record(f'refuse.cli_{verb}', needle in o, detail=o)

    o_ss, _ = cli('sk_refuse.bcd', 'solve_sketch', '1')
    record('refuse.solve_sketch_nonsketch', 'not-a-sketch' in o_ss, detail=o_ss)


def main():
    test_solver_constraints()
    test_sketch_solids_and_hosts()
    test_pad_pocket_on_faces_and_rotated()
    test_sketch_refusals()
    n_ok = sum(1 for r in RESULTS if r['ok'])
    print(f'\nSUMMARY: {n_ok}/{len(RESULTS)} passed')
    sys.exit(0 if n_ok == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
