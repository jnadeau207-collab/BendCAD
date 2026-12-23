import json
import math
import os
import re
import subprocess
import sys
import tempfile


from OCP.BRepFilletAPI import BRepFilletAPI_MakeChamfer, BRepFilletAPI_MakeFillet
from OCP.BRepGProp import BRepGProp
from OCP.GProp import GProp_GProps
from OCP.BRepCheck import BRepCheck_Analyzer
from OCP.IFSelect import IFSelect_RetDone
from OCP.STEPControl import STEPControl_Reader
from OCP.TopAbs import TopAbs_EDGE
from OCP.TopExp import TopExp_Explorer
from OCP.TopoDS import TopoDS

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
OUT = os.environ.get('RIM_OUT', os.path.join(ROOT, 'docs', 'receipts', 'rim', 'rim.json'))
tmp = tempfile.mkdtemp(prefix='rim')
rows = []


def k(d, *a):
    return subprocess.run([BIN, d, *a], capture_output=True, text=True, timeout=120).stdout


def chk(name, ok, **x):
    rows.append(dict(name=name, ok=bool(ok), **x))
    print('PASS' if ok else 'FAIL', name, '' if ok else json.dumps(x)[:700], flush=True)


def volume(d, n):
    m = re.search(r'volume=\[([-\d.e+]+), ([-\d.e+]+)\]', k(d, 'measure', str(n)))
    return tuple(map(float, m.groups())) if m else None


def step(d, n):
    f = os.path.join(tmp, f'{os.path.basename(d)}-{n}.step')
    k(d, 'step', str(n), f)
    r = STEPControl_Reader()
    if r.ReadFile(f) != IFSelect_RetDone:
        return None
    r.TransferRoots()
    return r.OneShape()


def vol(s):
    g = GProp_GProps()
    BRepGProp.VolumeProperties_s(s, g, 1e-9, True)
    return abs(g.Mass())


def edge_at(s, p):
    from OCP.BRepExtrema import BRepExtrema_DistShapeShape
    from OCP.BRepBuilderAPI import BRepBuilderAPI_MakeVertex
    from OCP.gp import gp_Pnt
    v = BRepBuilderAPI_MakeVertex(gp_Pnt(*p)).Vertex()
    x, best = TopExp_Explorer(s, TopAbs_EDGE), None
    while x.More():
        e = TopoDS.Edge(x.Current())
        q = BRepExtrema_DistShapeShape(v, e).Value()
        if best is None or q < best[0]:
            best = (q, e)
        x.Next()
    assert best[0] < 1e-6, best
    return best[1]


def theirs(s, p, z, fillet):
    b = (BRepFilletAPI_MakeFillet if fillet else BRepFilletAPI_MakeChamfer)(s)
    b.Add(z, edge_at(s, p))
    b.Build()
    return vol(b.Shape()) if b.IsDone() else None


RR = '(path 5 0 (line 35 0) (arc 35 5 5 40 5 ccw) (line 40 15) (arc 35 15 5 35 20 ccw) (line 5 20) (arc 5 15 5 0 15 ccw) (line 0 5) (arc 5 5 5 5 0 ccw))'
IN = '(path 12 7 (line 28 7) (arc 28 10 3 28 13 ccw) (line 12 13) (arc 12 10 3 12 7 ccw))'
DD = '(path 0 0 (line 30 0) (arc 30 10 10 30 20 ccw) (line 0 20) (line 0 0))'
SL = '(path 0 0 (line 30 0) (arc 30 10 10 30 20 ccw) (line 8 20) (line 0 0))'
ES = '(path 0 0 (line 20 0) (arc 20 6 6 26 6 ccw) (line 26 14) (arc 32 14 6 32 20 cw) (line 50 20) (arc 50 25 5 50 30 ccw) (line 0 30) (line 0 0))'


def outline(s, h):
    g = GProp_GProps()
    BRepGProp.SurfaceProperties_s(s, g, 1e-9)
    return (g.Mass() - 2 * vol(s) / h) / h


def removed(op, z, straight, turns):
    a = z * z * (1 - math.pi / 4) if op == 'fillet' else z * z / 2
    x = z * (10 - 3 * math.pi) / (12 - 3 * math.pi) if op == 'fillet' else z / 3
    return a * (straight + sum(t * (r - x if t > 0 else r + x) * (1 if t > 0 else -1) for r, t in turns))


def sloped(op, z, cos, r, e):
    sin = math.sqrt(1 - cos * cos)
    s = z * (1 + cos) / sin if op == 'fillet' else z
    g, h = s * cos, s * sin
    if op == 'chamfer':
        return 2 * math.pi * s * h / 2 * (r - e * (s + g) / 3)
    turn = math.pi - math.acos(cos)
    kite, sector = s * z, z * z * turn / 2
    reach = math.hypot(s, z)
    mx = s * z / 2 * (2 * s) / 3 + s * z / 2 * (s + g) / 3 - sector * (s - 4 * z * math.sin(turn / 2) / (3 * turn) * s / reach)
    return 2 * math.pi * ((kite - sector) * r - e * mx)


HALF = math.sqrt(0.5)
SLOPED = {'cone base': (HALF, 12, 1), 'flat cone base': (12 / math.hypot(12, 6), 12, 1), 'steep cone base': (8 / math.hypot(8, 30), 8, 1), 'countersink mouth': (-HALF, 8, -1), 'countersink on a tilted plate': (-HALF, 8, -1)}
EXACT = {
    'open rim square ends': (6 * (600 + 50 * math.pi), 60, [(10, math.pi)]),
    'slot mouth': (6 * (800 - 25 * (4 - math.pi) - 96 - 9 * math.pi), 32, [(3, -2 * math.pi)]),
    'open rim slanted end': (6 * (520 + 50 * math.pi), 52, [(10, math.pi)]),
    'boss foot': (4 * (800 - 25 * (4 - math.pi)) + 6 * (96 + 9 * math.pi), 32, [(3, -2 * math.pi)]),
    'boss top': (4 * (800 - 25 * (4 - math.pi)) + 6 * (96 + 9 * math.pi), 32, [(3, 2 * math.pi)]),
    'pocket floor': (10 * (800 - 25 * (4 - math.pi)) - 6 * (96 + 9 * math.pi), 32, [(3, 2 * math.pi)]),
    'bends both ways': (None, 96, [(6, math.pi / 2), (6, -math.pi / 2), (5, math.pi)]),
    'spline plate': None,
}
SPL = '(sketch (pt a 0 0 fixed) (pt b 20 4 fixed) (pt c 26 18 fixed) (pt d 8 24 fixed) (pt e -6 12 fixed) (region (path a (spline b c d e a))))'
INT = '(intent create any any any any)'
P = lambda r, h=6: [f'(node 2 (prism 0 {h} (region {r})) {INT})']
CASES = [
    ('plate rim', P(RR), 'n2.c0.top n2.c0.wall.0.0', (20, 0, 6), 1.5),
    ('plate rim from a corner', P(RR), 'n2.c0.top n2.c0.wall.1.0', (20, 0, 6), 1.5),
    ('plate bottom rim', P(RR), 'n2.c0.bottom n2.c0.wall.2.0', (20, 0, 0), 1),
    ('slot mouth', P(f'{RR} {IN}'), 'n2.c0.top n2.c1.wall.0.0', (20, 7, 6), 1),
    ('open rim square ends', P(DD), 'n2.c0.top n2.c0.wall.1.0', (15, 0, 6), 2),
    ('open rim slanted end', P(SL), 'n2.c0.top n2.c0.wall.1.0', (15, 0, 6), 1),
    ('bends both ways', P(ES), 'n2.c0.top n2.c0.wall.1.0', (10, 0, 6), 1),
    ('spline plate', [f'(node 1 {SPL} (intent same 0 0 0 0))', f'(node 2 (prism (sketch 1) 0 6) {INT})'], 'n2.c0.top n2.c0.wall.0.0', (0, 0, 6), 0.8),
    ('turned and moved', P(RR) + ['(node 3 (rotate 2 x 37) (intent same any any any any))', '(node 4 (move 3 3 -2 7) (intent same any any any any))'], 'n2.c0.top n2.c0.wall.0.0', None, 1.5),
]
CONE = lambda r, h: [f'(node 2 (cone {r} {h}) {INT})']
SINK = [f'(node 5 (box 40 30 10) {INT})', f'(node 6 (cone 12 12) {INT})', '(node 7 (rotate 6 x 180) (intent same any any any any))', '(node 8 (move 7 20 15 14 0) (intent same any any any any))', '(node 2 (difference 5 8) (intent remove any any any any))']
BASE, MOUTH = 'n2.c0.wall.0.0 n2.c0.wall.1.0', 'n5.c0.top n6.c0.wall.1.0'
CASES += [
    ('cone base', CONE(12, 12), BASE, None, 1),
    ('flat cone base', CONE(12, 6), BASE, None, 0.5),
    ('steep cone base', CONE(8, 30), BASE, None, 2),
    ('countersink mouth', SINK, MOUTH, None, 1),
    ('countersink on a tilted plate', SINK + ['(node 3 (rotate 2 x 37) (intent same any any any any))', '(node 4 (move 3 3 -2 7) (intent same any any any any))'], MOUTH, None, 1),
]
FLOOR = P(RR, 10) + [f'(node 3 (pocket 2 (face 2 n2.c0.top) 6 (region {IN})) (intent remove any any any any))']
BOSS = P(RR, 4) + [f'(node 3 (pad 2 (face 2 n2.c0.top) 6 (region {IN})) (intent add any any any any))']


def run(name, nodes, faces, at, z, op, base=None, fail=None):
    d = os.path.join(tmp, re.sub(r'\W+', '_', name + op) + '.bcd')
    b = base or int(re.match(r'\(node (\d+)', nodes[-1]).group(1))
    k(d, 'new')
    r0 = k(d, 'apply', *nodes)
    r = k(d, 'apply', f'(node 90 ({op} {b} (rim 2 {faces}) {z}) (intent {MAT} any any any any))')
    if fail:
        return chk(f'{name}: {op} is refused in plain terms', 'committed' not in r and fail in r, reply=(r0 + r)[-500:])
    v = volume(d, 90)
    if 'committed' not in r.splitlines()[-1:][0] or not v:
        return chk(f'{name}: {op}', False, reply=(r0 + r)[-700:])
    s0, s1 = step(d, b), step(d, 90)
    if name in EXACT:
        v0, straight, turns = EXACT[name] or (None, outline(s0, 6), [(0, 2 * math.pi)])
        want = (v0 or vol(s0)) - (1 if MAT == 'remove' else -1) * removed(op, z, straight, turns)
    elif name in SLOPED:
        want = vol(s0) - sloped(op, z, *SLOPED[name])
    else:
        want = theirs(s0, at, z, op == 'fillet') if at else None
    mid = sum(v) / 2
    okv = want is None or abs(mid - want) < 1e-6 * max(1, abs(vol(s0) - want)) + 2e-9 * want
    back = vol(s1) if s1 else None
    m = os.path.join(tmp, 'm.stl')
    mesh = k(d, 'stl', '90', m)
    chk(f'{name}: {op} matches {"the exact volume" if name in EXACT or name in SLOPED else "OpenCascade"}', okv and back and abs(back - mid) < 1e-6 * mid and BRepCheck_Analyzer(s1).IsValid(), ours=v, theirs=want, step=back, valid=bool(s1) and BRepCheck_Analyzer(s1).IsValid())
    return d


MAT = 'remove'
vols = {}
for name, nodes, faces, at, z in CASES:
    for op in ('fillet', 'chamfer'):
        run(name, nodes, faces, at, z, op)
        vols[name, op] = volume(os.path.join(tmp, re.sub(r'\W+', '_', name + op) + '.bcd'), 90)
for op in ('fillet', 'chamfer'):
    a, b, c = vols['plate rim', op], vols['plate rim from a corner', op], vols['turned and moved', op]
    chk(f'{op}: any edge of the rim gives the same solid', a and b and abs(a[0] - b[0]) < 1e-8 * a[0], a=a, b=b)
    chk(f'{op}: moving the body changes nothing', a and c and abs(a[0] - c[0]) < 1e-8 * a[0], a=a, c=c)
MAT = 'add'
run('pocket floor', FLOOR, 'n3.c0.bottom n3.c0.wall.0.0', (20, 7, 4), 1, 'fillet')
run('boss foot', BOSS, 'n2.c0.top n3.c0.wall.0.0', (20, 7, 4), 1, 'fillet')
MAT = 'remove'
run('boss top', BOSS, 'n3.c0.top n3.c0.wall.0.0', (20, 7, 10), 1, 'fillet')
run('corner smaller than the round', P(RR), 'n2.c0.top n2.c0.wall.0.0', None, 5.5, 'fillet', fail='rim-corner-too-tight')
run('rim deeper than the plate', P(RR, 2), 'n2.c0.top n2.c0.wall.0.0', None, 3, 'fillet', fail='rim-taller-than-wall')
run('rim reaching the slot', P(f'{RR} {IN}', 10), 'n2.c0.top n2.c1.wall.0.0', None, 7.5, 'chamfer', fail='rim-meets-another-edge')
run('upright edge', P(RR), 'n2.c0.wall.1.0 n2.c0.wall.2.0', None, 1, 'fillet', fail='rim-')
run('foot of a boss', BOSS, 'n2.c0.top n3.c0.wall.0.0', None, 1, 'chamfer', fail='edge-not-convex')
d = os.path.join(tmp, 'round.bcd')
k(d, 'new')
k(d, 'apply', *P(RR), '(node 3 (fillet 2 (rim 2 n2.c0.top n2.c0.wall.0.0) 1.5) (intent remove any any any any))')
t = open(d, encoding='utf-8').read()
chk('the operation is written and read back unchanged', '(fillet 2 (rim 2 n2.c0.top n2.c0.wall.0.0) 1.5)' in t, text=t[-300:])
r = k(d, 'apply', f'(node 2 (prism 0 6 (region {RR.replace("35 0)", "45 0)").replace("(arc 35 5 5 40 5", "(arc 45 5 5 50 5").replace("40 15", "50 15").replace("(arc 35 15 5 35 20", "(arc 45 15 5 45 20")})) {INT})')
v = volume(d, 3)
chk('the rim follows when the plate is stretched', 'committed' in r and v and v[0] > vols['plate rim', 'fillet'][1] + 1000, reply=r[-300:], volume=v)
bad = [r for r in rows if not r['ok']]
json.dump(dict(binary=subprocess.run(['sha256sum', os.path.realpath(BIN)], capture_output=True, text=True).stdout.split()[0], passed=len(rows) - len(bad), total=len(rows), checks=rows), open(OUT, 'w', encoding='utf-8', newline='\n'), indent=1)
print(f'{len(rows) - len(bad)}/{len(rows)}')
sys.exit(bool(bad))
