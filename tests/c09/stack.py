import json, os, re, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from OCP.STEPControl import STEPControl_Reader
from OCP.GProp import GProp_GProps
from OCP.BRepGProp import BRepGProp
from OCP.BRepCheck import BRepCheck_Analyzer
from OCP.BRepAlgoAPI import BRepAlgoAPI_Cut, BRepAlgoAPI_Fuse
from OCP.BRepPrimAPI import BRepPrimAPI_MakeCylinder, BRepPrimAPI_MakeBox
from OCP.gp import gp_Ax2, gp_Dir, gp_Pnt

HERE = os.path.dirname(os.path.abspath(__file__))
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
LIMIT = 40
NEW, SAME, ADD, CUT = ('(intent %s any any any any)' % k for k in ('create', 'same', 'add', 'remove'))
BOX = f'(node 1 (box 40 30 20) {NEW})'
CAN = f'(node 1 (cylinder 15 20) {NEW})'
TOP, BOT = 'n1.c0.top', 'n1.c0.bottom'
W = ['n1.c0.wall.%d.0' % i for i in range(4)]
BODIES = {
    'corner fillet': [BOX, f'(node 2 (fillet 1 (edge 1 {W[0]} {W[1]}) 6) {CUT})'],
    'tapered fillet': [BOX, f'(node 2 (fillet 1 (edge 1 {W[0]} {W[1]}) 4 8) {CUT})'],
    'top edge fillet': [BOX, f'(node 2 (fillet 1 (edge 1 {W[0]} {TOP}) 6) {CUT})'],
    'corner chamfer': [BOX, f'(node 2 (chamfer 1 (edge 1 {W[0]} {W[1]}) 6) {CUT})'],
    'draft': [BOX, f'(node 2 (draft 1 (face 1 {BOT}) 5 {" ".join(f"(face 1 {w})" for w in W)}) {CUT})'],
    'shell': [BOX, f'(node 2 (shell 1 3 (face 1 {TOP})) {CUT})'],
    'round rim fillet': [CAN, f'(node 2 (fillet 1 (rim 1 {TOP} n1.c0.wall.0.0) 4) {CUT})'],
    'round rim chamfer': [CAN, f'(node 2 (chamfer 1 (rim 1 {TOP} n1.c0.wall.0.0) 4) {CUT})'],
}


def down(x, y, r):
    return BRepPrimAPI_MakeCylinder(gp_Ax2(gp_Pnt(x, y, -10), gp_Dir(0, 0, 1)), r, 60).Shape()


def along(x, z, r):
    return BRepPrimAPI_MakeCylinder(gp_Ax2(gp_Pnt(x, -50, z), gp_Dir(0, 1, 0)), r, 120).Shape()


def brick(x, y, z, a, b, c):
    return BRepPrimAPI_MakeBox(gp_Pnt(x, y, z), a, b, c).Shape()


def drill(x, y, r):
    return [f'(node 3 (cylinder {r} 60) {NEW})', f'(node 4 (move 3 {x} {y} -10) {SAME})', f'(node 9 (difference 2 4) {CUT})'], lambda s: BRepAlgoAPI_Cut(s, down(x, y, r)).Shape()


def cross(x, z, r):
    return [f'(node 3 (cylinder {r} 120) {NEW})', f'(node 4 (rotate 3 x 90) {SAME})', f'(node 5 (move 4 {x} 70 {z}) {SAME})', f'(node 9 (difference 2 5) {CUT})'], lambda s: BRepAlgoAPI_Cut(s, along(x, z, r)).Shape()


def slot(x, y, z, a, b, c):
    return [f'(node 3 (box {a} {b} {c}) {NEW})', f'(node 4 (move 3 {x} {y} {z}) {SAME})', f'(node 9 (difference 2 4) {CUT})'], lambda s: BRepAlgoAPI_Cut(s, brick(x, y, z, a, b, c)).Shape()


def rib(x, y, z, a, b, c):
    return [f'(node 3 (box {a} {b} {c}) {NEW})', f'(node 4 (move 3 {x} {y} {z}) {SAME})', f'(node 9 (union 2 4) {ADD})'], lambda s: BRepAlgoAPI_Fuse(s, brick(x, y, z, a, b, c)).Shape()


def on_top(kind, x, y, r):
    if kind == 'holes':
        return [f'(node 9 (holes 2 (face 2 {TOP}) through (hole {x} {y} {r})) {CUT})'], lambda s: BRepAlgoAPI_Cut(s, down(x, y, r)).Shape()
    up = kind == 'pad'
    tool = BRepPrimAPI_MakeCylinder(gp_Ax2(gp_Pnt(x, y, 20 if up else 15), gp_Dir(0, 0, 1)), r, 5).Shape()
    return [f'(node 9 ({kind} 2 (face 2 {TOP}) 5 (region (circle {x} {y} {r}))) {ADD if up else CUT})'], lambda s: (BRepAlgoAPI_Fuse if up else BRepAlgoAPI_Cut)(s, tool).Shape()


SQUARE = [k for k in BODIES if not k.startswith('round')]
CASES = [(b, 'hole on the face', on_top('holes', 15, 15, 4)) for b in SQUARE if b != 'shell']
CASES += [(b, 'pad on the face', on_top('pad', 15, 15, 4)) for b in SQUARE if b != 'shell']
CASES += [(b, 'pocket in the face', on_top('pocket', 15, 15, 4)) for b in SQUARE if b != 'shell']
CASES += [(b, 'hole across the blend', c) for b, c in [
    ('corner fillet', cross(34, 10, 3)), ('tapered fillet', cross(34, 10, 3)), ('top edge fillet', drill(20, 6, 3)), ('corner chamfer', cross(34, 10, 3)),
    ('draft', cross(20, 17, 3.5)), ('shell', cross(20, 10, 3)), ('round rim fillet', cross(0, 16, 3)), ('round rim fillet', drill(11, 0, 2)), ('round rim chamfer', cross(0, 16, 3)), ('round rim chamfer', drill(11, 0, 2))]]
CASES += [(b, 'slot across the blend', c) for b, c in [
    ('corner fillet', slot(25, -5, 8, 30, 20, 4)), ('tapered fillet', slot(25, -5, 8, 30, 20, 4)), ('top edge fillet', slot(15, -5, 10, 8, 20, 30)), ('corner chamfer', slot(25, -5, 8, 30, 20, 4)),
    ('draft', slot(15, -5, 10, 8, 20, 30)), ('shell', slot(15, -5, 10, 8, 20, 30)), ('round rim fillet', slot(-3, -20, 14, 6, 40, 20)), ('round rim chamfer', slot(-3, -20, 14, 6, 40, 20))]]
CASES += [(b, 'rib over the blend', c) for b, c in [
    ('corner fillet', rib(25, -5, 8, 20, 20, 4)), ('top edge fillet', rib(15, -5, 10, 8, 20, 15)), ('round rim fillet', rib(-3, -20, 10, 6, 40, 15)), ('draft', rib(15, -5, 10, 8, 20, 15)), ('shell', rib(15, 1, 1, 8, 28, 10))]]


def run(*a):
    try:
        return subprocess.run([BIN, *a], capture_output=True, text=True, timeout=LIMIT).stdout
    except subprocess.TimeoutExpired:
        return f'node 9: no answer in {LIMIT} s'


def shape(path):
    r = STEPControl_Reader()
    r.ReadFile(path)
    r.TransferRoots()
    return r.OneShape()


def vol(s):
    g = GProp_GProps()
    BRepGProp.VolumeProperties_s(s, g, 1e-9)
    return g.Mass()


def judge(i, body, tmp):
    b, what, (lines, oracle) = CASES[i]
    d = f'{tmp}/{i}.bcd'
    run(d, 'new')
    if 'node 2: ok' not in run(d, 'apply', *BODIES[b]):
        return {'ok': False, 'said': 'the body itself was refused'}
    run(d, 'step', '2', f'{d}.a.step')
    want = vol(oracle(shape(f'{d}.a.step')))
    t = time.time()
    out = run(d, 'apply', *lines)
    ms = round(1000 * (time.time() - t))
    got = re.search(r'node 9: ok.*?volume=\[([^,]+), ([^\]]+)\]', out)
    if not got:
        return {'ok': False, 'ms': ms, 'said': ' '.join(re.findall(r'node 9.*', out))[:300]}
    run(d, 'step', '9', f'{d}.b.step')
    s = shape(f'{d}.b.step')
    r = {'want': want, 'low': float(got[1]), 'high': float(got[2]), 'other kernel': vol(s), 'valid there': BRepCheck_Analyzer(s).IsValid(), 'ms': ms}
    near = lambda x: abs(x - want) < 2e-5 * want
    r['ok'] = near(r['low']) and near(r['high']) and near(r['other kernel']) and r['valid there'] and ms < 10000
    return r


def main():
    with tempfile.TemporaryDirectory(dir='/var/tmp') as tmp, ThreadPoolExecutor(3) as pool:
        rows = list(pool.map(lambda i: judge(i, None, tmp), range(len(CASES))))
    rep = {}
    for (b, what, _), r in zip(CASES, rows):
        k = f'{b}: {what}'
        rep[k if k not in rep else k + ' from above'] = r
    for k, v in rep.items():
        print('ok  ' if v['ok'] else 'FAIL', k, f"{v.get('ms', 0)} ms", '' if v['ok'] else v)
    good = sum(v['ok'] for v in rep.values())
    print(f'{good}/{len(rep)}')
    json.dump(rep, open(f'{HERE}/stack-report.json', 'w'), indent=1)
    sys.exit(good != len(rep))


main()
