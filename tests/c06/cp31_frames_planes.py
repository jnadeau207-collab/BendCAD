import json
import math
import os
import re
import subprocess
import sys
import time

BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
WORK = '/tmp/bc-cp31'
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
        print('  detail:', str(info['detail'])[:400], flush=True)


def vol(out, node):
    m = re.search(rf'node {node}: ok .*?volume=\[([^,]+), ([^\]]+)\]', out)
    return (float(m.group(1)), float(m.group(2))) if m else None


def contains(iv, x, pad=0.0):
    return iv is not None and (iv[0] - pad) <= x <= (iv[1] + pad)


def parse_frames(out):
    res = {}
    pat = re.compile(
        r'^(\S+)\s+(\S+)\s+loops=(\d+)(?:\s+frame\s+o=\(([^)]+)\)\s+x=\(([^)]+)\)\s+y=\(([^)]+)\)\s+n=\(([^)]+)\))?',
        re.M,
    )
    for m in pat.finditer(out):
        name, kind, loops = m.group(1), m.group(2), int(m.group(3))
        if m.group(4):
            vecs = [[float(v) for v in m.group(i).split(',')] for i in (4, 5, 6, 7)]
            res[name] = dict(kind=kind, loops=loops, o=vecs[0], x=vecs[1], y=vecs[2], n=vecs[3])
        else:
            res[name] = dict(kind=kind, loops=loops)
    return res


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def cross(a, b):
    return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]


def norm(a):
    return math.sqrt(dot(a, a))


def frame_orthonormal(fr, tol=1e-11):
    if 'x' not in fr:
        return False
    x, y, n = fr['x'], fr['y'], fr['n']
    return (
        abs(norm(x) - 1.0) <= tol
        and abs(norm(y) - 1.0) <= tol
        and abs(norm(n) - 1.0) <= tol
        and abs(dot(x, y)) <= tol
        and abs(dot(x, n)) <= tol
        and abs(dot(y, n)) <= tol
        and dot(cross(x, y), n) > 0.999999
    )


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


def test_angled_prism_features():
    # Right triangular prism with 3-4-5 hypotenuse wall: (0,0)->(30,0)->(0,40), height 20
    # Hypotenuse length = 50, area = 600, vol = 12000.
    tri = '(path 0 0 (line 30 0) (line 0 40))'
    out, _ = fresh(
        'angled_prism.bcd',
        f'(node 1 (prism 0 20 (region {tri})) (intent create 5 0 1 0))',
    )
    record('angled_prism.base', 'committed' in out and contains(vol(out, 1), 12000.0), vol=vol(out, 1), detail=out)

    fo, _ = cli('angled_prism.bcd', 'faces', '1', '-f')
    frs = parse_frames(fo)
    sloped = [nm for nm, fr in frs.items() if 'n' in fr and abs(fr['n'][0]) > 0.1 and abs(fr['n'][1]) > 0.1]
    record('angled_prism.sloped_frame', len(sloped) == 1 and frame_orthonormal(frs[sloped[0]]),
           sloped=sloped, frame=frs.get(sloped[0]) if sloped else None, detail=fo)
    wf = sloped[0]

    # Pad 10x10x5 on the 3-4-5 sloped wall (wall u in [0,50], y in [0,20])
    out, _ = cli(
        'angled_prism.bcd', 'apply',
        f'(node 2 (pad 1 (face 1 {wf}) 5 (region (path 15 5 (line 25 5) (line 25 15) (line 15 15)))) (intent add any any 1 0))',
        f'(node 3 (pocket 1 (face 1 {wf}) 4 (region (path 15 5 (line 25 5) (line 25 15) (line 15 15)))) (intent remove any any 1 0))',
        f'(node 4 (holes 1 (face 1 {wf}) through (hole 25 10 3)) (intent remove any any 1 1))',
        f'(node 5 (holes 1 (face 1 {wf}) through (counterbore M4 25 10)) (intent remove any any 1 1))',
        f'(node 6 (pattern-holes 1 (face 1 {wf}) (linear 2 1 14 0 18 10) (hole 2) 4) (intent remove any any 1 0))',
        f'(node 7 (chamfer 4 (face 4 {wf}) (circle 25 10 3) 0.5) (intent remove any any 1 1))',
        f'(node 8 (chamfer 1 (edge 1 {wf} n1.c0.top) 2) (intent remove any any 1 0))',
    )
    record('angled_prism.pad', 'committed' in out and contains(vol(out, 2), 12500.0), vol=vol(out, 2), detail=out)
    record('angled_prism.pocket', 'committed' in out and contains(vol(out, 3), 11600.0), vol=vol(out, 3), detail=out)
    record('angled_prism.hole_thru', 'committed' in out and vol(out, 4) is not None and vol(out, 4)[1] < 12000.0, vol=vol(out, 4))
    record('angled_prism.shole_cbo', 'committed' in out and vol(out, 5) is not None and vol(out, 5)[1] < 12000.0, vol=vol(out, 5))
    record('angled_prism.pattern_holes', 'committed' in out and contains(vol(out, 6), 12000.0 - 2 * PI * 4 * 4), vol=vol(out, 6))
    record('angled_prism.echamf', 'committed' in out and vol(out, 7) is not None and vol(out, 7)[1] < vol(out, 4)[0], vol=vol(out, 7))
    # lchamf along top hypotenuse edge (length 50, 90 deg dihedral, acute triangle ends with cot = 3/4 and 4/3):
    # removed volume = 0.5 * 2^2 * 50 - (1/6) * 2^3 * (3/4 + 4/3) = 100 - 25/9 = 875/9
    record('angled_prism.lchamf_90deg', 'committed' in out and contains(vol(out, 8), 12000.0 - 875.0 / 9.0), vol=vol(out, 8))

    for nd, tag in [(2, 'angled_pad'), (3, 'angled_pocket'), (4, 'angled_hole'), (5, 'angled_cbo'), (7, 'angled_echamf'), (8, 'angled_lchamf')]:
        chk, _ = cli('angled_prism.bcd', 'check', str(nd))
        record(f'{tag}.check', chk.strip().startswith('ok'), detail=chk)
        check_step_parity('angled_prism.bcd', nd, vol(out, nd), tag)

    # CP-3.3: lchamf on non-90deg edge (sloped wall meeting y=0 wall at 53.13 deg) now succeeds
    wall0 = [nm for nm, fr in frs.items() if 'n' in fr and abs(fr['n'][1] + 1.0) < 1e-9][0]
    obl_lch, _ = cli('angled_prism.bcd', 'apply', f'(node 9 (chamfer 1 (edge 1 {wf} {wall0}) 1) (intent remove any any 1 0))')
    record('angled_prism.lchamf_oblique', 'committed' in obl_lch and vol(obl_lch, 9) is not None and vol(obl_lch, 9)[1] < 12000.0, vol=vol(obl_lch, 9), detail=obl_lch)
    chk9, _ = cli('angled_prism.bcd', 'check', '9')
    record('angled_lchamf_oblique.check', chk9.strip().startswith('ok'), detail=chk9)
    check_step_parity('angled_prism.bcd', 9, vol(obl_lch, 9), 'angled_lchamf_oblique')


def test_drafted_bp_faces():
    # 30x30x20 box drafted by inset 3 -> top 24x24, bottom 30x30, height 20
    # Frustum vol = (20/3) * (900 + 576 + sqrt(900*576)) = (20/3) * (1476 + 720) = 14640
    out, _ = fresh(
        'drafted.bcd',
        '(node 1 (box 30 30 20) (intent create 6 0 1 0))',
        '(node 2 (draft 1 3) (intent remove 6 0 1 0))',
    )
    record('drafted.base', 'committed' in out and contains(vol(out, 2), 14640.0), vol=vol(out, 2), detail=out)

    fo, _ = cli('drafted.bcd', 'faces', '2', '-f')
    frs = parse_frames(fo)
    bps = [nm for nm, fr in frs.items() if fr['kind'] == 'planar-patch']
    record('drafted.bp_frames', len(bps) == 4 and all(frame_orthonormal(frs[nm]) for nm in bps),
           count=len(bps), sample=frs.get(bps[0]) if bps else None, detail=fo)
    bf = bps[0]

    out, _ = cli(
        'drafted.bcd', 'apply',
        f'(node 3 (pad 2 (face 2 {bf}) 4 (region (path 10 6 (line 20 6) (line 20 14) (line 10 14)))) (intent add any any 1 0))',
        f'(node 4 (pocket 2 (face 2 {bf}) 3 (region (path 10 6 (line 20 6) (line 20 14) (line 10 14)))) (intent remove any any 1 0))',
        f'(node 5 (holes 2 (face 2 {bf}) through (hole 15 10 3)) (intent remove any any 1 1))',
    )
    record('drafted.pad', 'committed' in out and contains(vol(out, 3), 14640.0 + 320.0), vol=vol(out, 3), detail=out)
    record('drafted.pocket', 'committed' in out and contains(vol(out, 4), 14640.0 - 240.0), vol=vol(out, 4), detail=out)
    record('drafted.hole_thru', 'committed' in out and vol(out, 5) is not None and vol(out, 5)[1] < 14640.0, vol=vol(out, 5), detail=out)

    for nd, tag in [(3, 'drafted_pad'), (4, 'drafted_pocket'), (5, 'drafted_hole')]:
        chk, _ = cli('drafted.bcd', 'check', str(nd))
        record(f'{tag}.check', chk.strip().startswith('ok'), detail=chk)
        check_step_parity('drafted.bcd', nd, vol(out, nd), tag)


def test_rotated_solid_chain():
    # Box rotated by 30 deg about y and 20 deg about z, then pad on top face, then hole on pad's top face, plus lchamf
    out, _ = fresh(
        'rotated.bcd',
        '(node 1 (box 20 20 10) (intent create 6 0 1 0))',
        '(node 2 (rotate 1 y 30) (intent same 0 0 1 0))',
        '(node 3 (rotate 2 z 20) (intent same 0 0 1 0))',
        '(node 4 (pad 3 (face 3 n1.c0.top) 6 (region (path 4 4 (line 16 4) (line 16 16) (line 4 16)))) (intent add any any 1 0))',
        '(node 5 (holes 4 (face 4 n4.c0.top) through (hole 10 10 2.5)) (intent remove any any 1 1))',
        '(node 6 (chamfer 3 (edge 3 n1.c0.top n1.c0.wall.0.0) 1.5) (intent remove any any 1 0))',
    )
    v4 = 4000.0 + 144.0 * 6.0
    v5 = v4 - PI * 6.25 * 16.0
    v6 = 4000.0 - 0.5 * 1.5 * 1.5 * 20.0
    record('rotated.pad', 'committed' in out and contains(vol(out, 4), v4), vol=vol(out, 4), expected=v4, detail=out)
    record('rotated.chained_hole', 'committed' in out and contains(vol(out, 5), v5), vol=vol(out, 5), expected=v5, detail=out)
    record('rotated.lchamf', 'committed' in out and contains(vol(out, 6), v6), vol=vol(out, 6), expected=v6, detail=out)

    for nd, tag in [(4, 'rot_pad'), (5, 'rot_hole'), (6, 'rot_lchamf')]:
        chk, _ = cli('rotated.bcd', 'check', str(nd))
        record(f'{tag}.check', chk.strip().startswith('ok'), detail=chk)
        check_step_parity('rotated.bcd', nd, vol(out, nd), tag)


def test_datum_planes_and_features():
    # All 6 plane constructors + move/rotate + prism on datum plane + radial cross-holes on cylinder + sholes + pattern-holes
    out, _ = fresh(
        'planes.bcd',
        '(param OFF 5)',
        '(param ANG 35)',
        '(node 1 (plane xy) (intent same 0 0 0 0))',
        '(node 2 (plane yz OFF) (intent same 0 0 0 0))',
        '(node 3 (plane xz 4) (intent same 0 0 0 0))',
        '(node 4 (plane zx 4) (intent same 0 0 0 0))',
        '(node 5 (plane 1 2 3 1 1 1) (intent same 0 0 0 0))',
        '(node 6 (plane 0 0 5 1 1 0 -1 1 0) (intent same 0 0 0 0))',
        '(node 7 (plane 3pt 0 0 0 10 0 0 0 10 10) (intent same 0 0 0 0))',
        '(node 8 (plane offset 1 10) (intent same 0 0 0 0))',
        '(node 9 (plane angle 8 x ANG) (intent same 0 0 0 0))',
        '(node 10 (move 9 2 3 4 0) (intent same 0 0 0 0))',
        '(node 11 (rotate 10 z 45) (intent same 0 0 0 0))',
        '(node 12 (prism (plane 9) 0 8 (region (path -5 -5 (line 5 -5) (line 5 5) (line -5 5)))) (intent create 6 0 1 0))',
        '(node 13 (cylinder 10 30) (intent create 3 0 1 0))',
        '(node 14 (plane yz 0) (intent same 0 0 0 0))',
        '(node 15 (plane angle 14 y 30) (intent same 0 0 0 0))',
        '(node 16 (holes 13 (plane 14) through (hole 0 15 3)) (intent remove any any 1 1))',
        '(node 17 (plane yz 20) (intent same 0 0 0 0))',
        '(node 18 (holes 13 (plane 17) through (hole 0 15 3)) (intent remove any any 1 1))',
        '(node 19 (box 40 40 12) (intent create 6 0 1 0))',
        '(node 20 (plane offset 19 (face 19 n19.c0.top) 0) (intent same 0 0 0 0))',
        '(node 21 (holes 19 (plane 20) through (counterbore M4 10 10) (countersink M4 30 30)) (intent remove any any 1 2))',
        '(node 22 (pattern-holes 19 (plane 20) (linear 2 2 16 16 12 12) (hole 2) through) (intent remove any any 1 4))',
        '(node 23 (plane angle 19 (face 19 n19.c0.top) y 20) (intent same 0 0 0 0))',
        '(node 24 (pad 19 (plane 23) 5 (region (path 10 10 (line 20 10) (line 20 20) (line 10 20)))) (intent add any any 1 0))',
        '(node 25 (prism (face 19 n19.c0.top) 0 5 (region (path 2 2 (line 8 2) (line 8 8) (line 2 8)))) (intent create 6 0 1 0))',
    )
    record('planes.all_commit', 'committed' in out, detail=out)

    # Check datum plane faces -f output
    f9, _ = cli('planes.bcd', 'faces', '9', '-f')
    frs9 = parse_frames(f9)
    record('planes.faces_f_datum', 'datum' in frs9 and frame_orthonormal(frs9['datum']), frame=frs9.get('datum'), detail=f9)

    # Check exact prism volume on oblique datum plane: 10*10*8 = 800
    record('planes.prism_on_plane', contains(vol(out, 12), 800.0), vol=vol(out, 12))
    # Check prism on face: 6*6*5 = 180
    record('planes.prism_on_face', contains(vol(out, 25), 180.0), vol=vol(out, 25))
    # Radial cross-hole from bisecting plane (14) and offset plane (17) must yield identical volumes!
    v16 = vol(out, 16)
    v18 = vol(out, 18)
    v16_mid = 0.5 * (v16[0] + v16[1]) if v16 else 0.0
    v18_mid = 0.5 * (v18[0] + v18[1]) if v18 else 0.0
    record('planes.radial_cross_hole_bisect_vs_offset',
           v16 is not None and v18 is not None and abs(v16_mid - v18_mid) < 1e-6,
           v_bisect=v16, v_offset=v18)
    # Pattern holes on datum plane: 40*40*12 - 4 * pi * 4 * 12
    v22_want = 19200.0 - 4.0 * PI * 4.0 * 12.0
    record('planes.pattern_holes_on_plane', contains(vol(out, 22), v22_want), vol=vol(out, 22), expected=v22_want)

    # std check on datum-plane sholes (node 21)
    stdo, _ = cli('planes.bcd', 'std', '21')
    record('planes.sholes_std_check', '2 pass, 0 fail' in stdo and 'error' not in stdo.lower(), detail=stdo)

    # Round-trip show + re-eval
    sh1, _ = cli('planes.bcd', 'show')
    ev1, _ = cli('planes.bcd', 'eval')
    # Parametric edit on OFF and ANG
    ed, _ = cli('planes.bcd', 'apply', '(param OFF 12)', '(param ANG 25)')
    record('planes.param_edit', 'committed' in ed and contains(vol(ed, 12), 800.0), detail=ed)

    # OCCT STEP parity on key datum-plane solids
    for nd, tag in [(12, 'plane_prism'), (16, 'plane_radial_hole'), (21, 'plane_sholes'), (24, 'plane_angled_pad')]:
        chk, _ = cli('planes.bcd', 'check', str(nd))
        record(f'{tag}.check', chk.strip().startswith('ok'), detail=chk)
        check_step_parity('planes.bcd', nd, vol(ed, nd), tag)


def test_refusals():
    fresh('refuse.bcd',
          '(node 1 (plane xy) (intent same 0 0 0 0))',
          '(node 2 (cylinder 10 20) (intent create 3 0 1 0))',
          '(node 3 (box 10 10 10) (intent create 6 0 1 0))',
          '(node 4 (patch (pt 0 0 0) (pt 4 0 0) (pt 6 0 0) (pt 10 0 0) (pt 0 2 0) (pt 4 2 1) (pt 6 2 1) (pt 10 2 0) (pt 0 3 0) (pt 4 3 1) (pt 6 3 1) (pt 10 3 0) (pt 0 5 0) (pt 4 5 0) (pt 6 5 0) (pt 10 5 0)) (intent create any any any any))')

    cases = [
        ('zero_normal', '(node 10 (plane 0 0 0 0 0 0) (intent same 0 0 0 0))', 'plane-normal-degenerate'),
        ('collinear_3pt', '(node 10 (plane 3pt 0 0 0 1 1 1 2 2 2) (intent same 0 0 0 0))', 'plane-points-collinear'),
        ('collinear_uv', '(node 10 (plane 0 0 0 1 0 0 2 0 0) (intent same 0 0 0 0))', 'plane-frame-degenerate'),
        ('nonplanar_face', '(node 10 (plane offset 2 (face 2 n2.c0.wall.0.0) 5) (intent same 0 0 0 0))', 'plane-face-not-planar'),
        ('curved_bp_face', '(node 10 (plane offset 4 (face 4 n4.c0.wall.0.0) 5) (intent same 0 0 0 0))', 'plane-face-not-planar'),
        ('union_with_plane', '(node 10 (union 3 1) (intent add any any any any))', 'datum-plane-not-a-solid'),
        ('pad_on_plane_base', '(node 10 (pad 1 (plane 1) 5 (region (circle 0 0 2))) (intent add any any any any))', 'datum-plane-not-a-solid'),
        ('solid_as_plane_sel', '(node 10 (pad 3 (plane 2) 5 (region (circle 0 0 2))) (intent add any any any any))', 'not-a-datum-plane'),
        ('prism_on_nonplane', '(node 10 (prism (plane 3) 0 5 (region (circle 0 0 2))) (intent create any any any any))', 'not-a-datum-plane'),
    ]
    for name, edit, needle in cases:
        out, _ = cli('refuse.bcd', 'apply', edit)
        record(f'refuse.{name}', needle in out and 'rejected' in out, detail=out)

    # Solid-only CLI verbs on datum plane node 1
    for verb, extra, needle in [
        ('check', [], 'datum-plane-not-a-solid'),
        ('mass', [], 'datum-plane-not-a-solid'),
        ('zone', [], 'datum-plane-has-no-volume'),
        ('step', [f'{WORK}/bad.step'], 'datum-plane-not-a-solid'),
        ('tess', [f'{WORK}/bad.obj'], 'datum-plane-not-a-solid'),
        ('stl', [f'{WORK}/bad.stl'], 'datum-plane-not-a-solid'),
        ('3mf', [f'{WORK}/bad.3mf'], 'datum-plane-not-a-solid'),
        ('make', ['mill'], 'datum-plane-not-a-solid'),
        ('drawing', [f'{WORK}/bad.dxf'], 'datum-plane-not-a-solid'),
    ]:
        out, _ = cli('refuse.bcd', verb, '1', *extra)
        record(f'refuse.cli_{verb}', needle in out, detail=out)


def main():
    test_angled_prism_features()
    test_drafted_bp_faces()
    test_rotated_solid_chain()
    test_datum_planes_and_features()
    test_refusals()
    n_ok = sum(1 for r in RESULTS if r['ok'])
    print(f'\nSUMMARY: {n_ok}/{len(RESULTS)} passed')
    sys.exit(0 if n_ok == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
