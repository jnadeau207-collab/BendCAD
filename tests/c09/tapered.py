import json, math, os, re, subprocess, sys, tempfile
from OCP.STEPControl import STEPControl_Reader
from OCP.GProp import GProp_GProps
from OCP.BRepGProp import BRepGProp
from OCP.TopExp import TopExp_Explorer
from OCP.TopAbs import TopAbs_FACE
from OCP.TopoDS import TopoDS
from OCP.BRepAdaptor import BRepAdaptor_Surface
from OCP.GeomAbs import GeomAbs_Cone

HERE = os.path.dirname(os.path.abspath(__file__))
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
NEW, SAME, ADD, CUT = '(intent create any any any any)', '(intent same any any any any)', '(intent add any any any any)', '(intent remove any any any any)'


def corner(theta, slope, n=4000):
    cot = 1 / math.tan(theta)
    dist, near = 1 / math.sin(theta), math.sqrt(1 + (slope * cot) ** 2)
    axis = math.atan(slope * dist)
    half = math.atan(slope / near)
    x = math.tan(axis - half) / slope if slope else dist - 1
    w = cot * math.cos(theta) / x - 1
    a = (cot * math.cos(theta), cot * math.sin(theta))
    pts = []
    for i in range(n + 1):
        t = i / n
        d = (1 - t) ** 2 + 2 * t * (1 - t) * w + t * t
        pts.append((((1 - t) ** 2 + t * t) * a[0] / d, ((1 - t) ** 2 - t * t) * a[1] / d))
    return abs(sum(p[0] * q[1] - p[1] * q[0] for p, q in zip(pts, pts[1:]))) / 2


def wedge(theta, r0, r1, length):
    return corner(theta, abs(r1 - r0) / length) * length * (r0 * r0 + r0 * r1 + r1 * r1) / 3


Q = math.pi / 4
BOX = f'(node 1 (box 10 10 10) {NEW})'
ELL = f'(node 1 (prism 0 10 (region (path 0 0 (line 20 0) (line 20 8) (line 8 8) (line 8 20) (line 0 20)))) {NEW})'
TRI = f'(node 1 (prism 0 10 (region (path 0 0 (line 30 0) (line 0 40)))) {NEW})'
CASES = [
    ('box edge', [BOX, f'(node 2 (fillet 1 (edge 0) 1 2) {CUT})'], 1000 - wedge(Q, 1, 2, 10)),
    ('box edge, other way', [BOX, f'(node 2 (fillet 1 (edge 0) 2 1) {CUT})'], 1000 - wedge(Q, 1, 2, 10)),
    ('box edge, steep', [BOX, f'(node 2 (fillet 1 (edge 2) 0.25 4.5) {CUT})'], 1000 - wedge(Q, 0.25, 4.5, 10)),
    ('picked edge', [BOX, f'(node 2 (fillet 1 (edge 1 n1.c0.wall.0.0 n1.c0.top) 1 2) {CUT})'], 1000 - wedge(Q, 1, 2, 10)),
    ('turned body', [BOX, f'(node 2 (rotate 1 z 33) {SAME})', f'(node 3 (move 2 5 6 7 0) {SAME})', f'(node 4 (fillet 3 (edge 3 n1.c0.wall.0.0 n1.c0.wall.1.0) 1 2) {CUT})'], 1000 - wedge(Q, 1, 2, 10)),
    ('inside edge', [ELL, f'(node 2 (fillet 1 (edge 1 n1.c0.wall.2.0 n1.c0.wall.3.0) 1 3) {ADD})'], 2560 + wedge(Q, 1, 3, 10)),
    ('sharp corner', [TRI, f'(node 2 (fillet 1 (edge 1 n1.c0.wall.0.0 n1.c0.wall.1.0) 1 2) {CUT})'], 6000 - wedge(math.atan2(40, 30) / 2, 1, 2, 10)),
    ('hole through the blend', [BOX, f'(node 2 (fillet 1 (edge 0) 2 4) {CUT})', f'(node 3 (cylinder 1 30) {NEW})', f'(node 4 (rotate 3 x 90) {SAME})', f'(node 5 (move 4 1.5 20 5 0) {SAME})', f'(node 6 (difference 2 5) {CUT})'], None),
]


def run(*a):
    return subprocess.run([BIN, *a], capture_output=True, text=True, timeout=120).stdout


def judge(lines, want, tmp):
    d, st = f'{tmp}/d.bcd', f'{tmp}/d.step'
    for p in (d, st):
        if os.path.exists(p):
            os.remove(p)
    run(d, 'new')
    out = run(d, 'apply', *lines)
    n = re.findall(r'\(node (\d+)', lines[-1])[0]
    got = re.search(rf'node {n}: ok.*?volume=\[([^,]+), ([^\]]+)\]', out)
    if not got:
        return {'ok': False, 'said': out.strip().splitlines()[-1][:220] if out.strip() else 'nothing'}
    lo, hi = float(got[1]), float(got[2])
    run(d, 'step', n, st)
    r = STEPControl_Reader()
    r.ReadFile(st)
    r.TransferRoots()
    sh = r.OneShape()
    g = GProp_GProps()
    BRepGProp.VolumeProperties_s(sh, g, 1e-9)
    ex, cones = TopExp_Explorer(sh, TopAbs_FACE), 0
    while ex.More():
        cones += BRepAdaptor_Surface(TopoDS.Face(ex.Current())).GetType() == GeomAbs_Cone
        ex.Next()
    mid = (lo + hi) / 2
    near = lambda a, b, e: abs(a - b) <= e * abs(b)
    ok = near(g.Mass(), mid, 1e-6) and cones >= 1 and (want is None or near(mid, want, 1e-6))
    return {'ok': ok, 'volume': [lo, hi], 'closed_form': want, 'other_kernel': g.Mass(), 'cones': cones}


with tempfile.TemporaryDirectory(dir='/var/tmp') as t:
    rows = [{'case': n, **judge(l, w, t)} for n, l, w in CASES]
for r in rows:
    print('ok  ' if r['ok'] else 'FAIL', r['case'], '' if r['ok'] else {k: v for k, v in r.items() if k not in ('case', 'ok')})
print(f"{sum(r['ok'] for r in rows)}/{len(rows)}")
json.dump({'passed': all(r['ok'] for r in rows), 'rows': rows}, open(f'{HERE}/tapered-report.json', 'w', newline='\n'), indent=1)
sys.exit(not all(r['ok'] for r in rows))
