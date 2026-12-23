import json, math, os, re, subprocess, sys, tempfile, time
from OCP.STEPControl import STEPControl_Reader
from OCP.GProp import GProp_GProps
from OCP.BRepGProp import BRepGProp
from OCP.BRepCheck import BRepCheck_Analyzer
from OCP.BRepAlgoAPI import BRepAlgoAPI_Cut
from OCP.BRepPrimAPI import BRepPrimAPI_MakeCylinder
from OCP.gp import gp_Ax2, gp_Dir, gp_Pnt
from OCP.BRepFilletAPI import BRepFilletAPI_MakeFillet, BRepFilletAPI_MakeChamfer
from OCP.TopExp import TopExp_Explorer
from OCP.TopAbs import TopAbs_EDGE, TopAbs_VERTEX
from OCP.TopoDS import TopoDS
from OCP.BRep import BRep_Tool

HERE = os.path.dirname(os.path.abspath(__file__))
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
NEW, SAME, ADD, CUT = ('(intent %s any any any any)' % k for k in ('create', 'same', 'add', 'remove'))
BOX = f'(node 1 (box 40 30 20) {NEW})'
ELL = f'(node 1 (prism 0 10 (region (path 0 0 (line 20 0) (line 20 8) (line 8 8) (line 8 20) (line 0 20)))) {NEW})'
VEE = f'(node 1 (prism 0 12 (region (path 0 0 (line 40 0) (line 30 20) (line 18 6) (line 5 25)))) {NEW})'
TRI = f'(node 1 (prism 0 10 (region (path 0 0 (line 30 0) (line 0 40)))) {NEW})'
W = 'n1.c0.wall.%d.0'
TOP, BOT = 'n1.c0.top', 'n1.c0.bottom'
DRAFTED = [BOX, f'(node 2 (draft 1 (face 1 {BOT}) 12 {" ".join("(face 1 " + W % i + ")" for i in range(4))}) {CUT})']
LEAN = [BOX, f'(node 2 (draft 1 (face 1 {BOT}) 20 (face 1 {W % 0})) {CUT})']
TURNED = [BOX, f'(node 2 (rotate 1 x 25) {SAME})', f'(node 3 (rotate 2 z 40) {SAME})', f'(node 4 (move 3 7 -3 11 0) {SAME})']
HOLED = [BOX, f'(node 2 (holes 1 (face 1 {TOP}) through (hole 20 4 2)) {CUT})']
CASES = [
    ('box upright', [BOX], W % 0, W % 1, 'fillet', 3, 7),
    ('box along the top', [BOX], W % 0, TOP, 'fillet', 5, 7),
    ('box chamfer', [BOX], W % 0, TOP, 'chamfer', 4, 7),
    ('box nearly the whole face', [BOX], W % 0, W % 1, 'fillet', 29, 7),
    ('inside corner', [ELL], W % 2, W % 3, 'fillet', 4, 9),
    ('outside corner of an L', [ELL], W % 0, W % 1, 'fillet', 4, 9),
    ('sharp inside corner', [VEE], W % 2, W % 3, 'fillet', 2, 8),
    ('sharp outside corner', [VEE], W % 0, W % 1, 'fillet', 2, 8),
    ('blunt outside corner', [VEE], W % 1, W % 2, 'fillet', 3, 8),
    ('sharp corner chamfer', [TRI], W % 0, W % 1, 'chamfer', 3, 6),
    ('tapered body, sloping edge', DRAFTED, W % 0, W % 1, 'fillet', 2, 7),
    ('tapered body, sloping chamfer', DRAFTED, W % 0, W % 1, 'chamfer', 2, 7),
    ('tapered body, top edge', DRAFTED, W % 0, TOP, 'fillet', 2, 7),
    ('one leaning wall, slanted ends', LEAN, W % 1, TOP, 'fillet', 3, 7),
    ('one leaning wall, slanted chamfer', LEAN, W % 1, TOP, 'chamfer', 3, 7),
    ('turned and moved', TURNED, W % 0, W % 1, 'fillet', 4, 7),
    ('clear of a hole', HOLED, W % 0, TOP, 'fillet', 1.5, 8),
    ('across a hole', HOLED, W % 0, TOP, 'fillet', 4, 8, (20, 4, 2)),
]
REFUSED = [
    ('wider than the face', [BOX], W % 0, W % 1, 'fillet', 31),
    ('chamfer wider than the face', [BOX], W % 0, TOP, 'chamfer', 21),
    ('inside corner wider than the leg', [ELL], W % 2, W % 3, 'fillet', 13),
]


def run(*a):
    return subprocess.run([BIN, *a], capture_output=True, text=True, timeout=300).stdout


def shape(path):
    r = STEPControl_Reader()
    r.ReadFile(path)
    r.TransferRoots()
    return r.OneShape()


def vol(s):
    g = GProp_GProps()
    BRepGProp.VolumeProperties_s(s, g, 1e-9)
    return g.Mass()


def ends(e):
    x, o = TopExp_Explorer(e, TopAbs_VERTEX), []
    while x.More():
        p = BRep_Tool.Pnt_s(TopoDS.Vertex(x.Current()))
        o.append((p.X(), p.Y(), p.Z()))
        x.Next()
    return o


def edge_at(s, a, b):
    x = TopExp_Explorer(s, TopAbs_EDGE)
    while x.More():
        q = ends(x.Current())
        if len(q) == 2 and min(math.dist(q[0], a) + math.dist(q[1], b), math.dist(q[0], b) + math.dist(q[1], a)) < 1e-6:
            return TopoDS.Edge(x.Current())
        x.Next()


def oracle(path, a, b, kind, size, drill):
    s = shape(path)
    m = (BRepFilletAPI_MakeFillet if kind == 'fillet' else BRepFilletAPI_MakeChamfer)(s)
    m.Add(size, edge_at(s, a, b))
    return vol(BRepAlgoAPI_Cut(m.Shape(), BRepPrimAPI_MakeCylinder(gp_Ax2(gp_Pnt(*drill[:2], -5), gp_Dir(0, 0, 1)), drill[2], 40).Shape()).Shape() if drill else m.Shape())


def base(d, lines):
    if os.path.exists(d):
        os.remove(d)
    run(d, 'new')
    return run(d, 'apply', *lines)


def judge(lines, f1, f2, kind, size, faces, tmp, drill=None):
    d, st, bs = (f'{tmp}/{k}' for k in ('d.bcd', 'd.step', 'b.step'))
    n = len(lines)
    base(d, lines)
    row = re.search(rf'\(edge {n} (?:{re.escape(f1)} {re.escape(f2)}|{re.escape(f2)} {re.escape(f1)})\) line .*?(convex|concave).*?p0=\(([^)]+)\) p1=\(([^)]+)\)', run(d, 'edges', str(n)))
    if not row:
        return {'ok': False, 'said': 'no such edge'}
    a, b = (tuple(float(v) for v in row[k].split(',')) for k in (2, 3))
    before = [l.split()[0] for l in run(d, 'faces', str(n)).splitlines() if l]
    run(d, 'step', '1' if drill else str(n), bs)
    try:
        want = oracle(bs, a, b, kind, size, drill)
    except Exception as x:
        return {'ok': False, 'said': f'the other kernel could not blend this edge: {x}'}
    t = time.time()
    out = run(d, 'apply', f'(node 90 ({kind} {n} (edge {n} {f1} {f2}) {size}) {CUT if row[1] == "convex" else ADD})')
    ms = round(1000 * (time.time() - t))
    got = re.search(r'node 90: ok.*?volume=\[([^,]+), ([^\]]+)\]', out)
    if not got:
        return {'ok': False, 'said': ' '.join(re.findall(r'node 90.*', out))[:260], 'ms': ms}
    lo, hi = float(got[1]), float(got[2])
    after = [l.split()[0] for l in run(d, 'faces', '90').splitlines() if l]
    run(d, 'step', '90', st)
    s = shape(st)
    r = {'want': want, 'low': lo, 'high': hi, 'other kernel': vol(s), 'valid there': BRepCheck_Analyzer(s).IsValid(), 'faces': len(after), 'names kept': set(before) <= set(after), 'ms': ms}
    near = lambda x: abs(x - want) < 2e-6 * want
    r['ok'] = near(lo) and near(hi) and near(r['other kernel']) and r['valid there'] and len(after) == faces and r['names kept'] and ms < 5000
    return r


def refused(lines, f1, f2, kind, size, tmp):
    d = f'{tmp}/d.bcd'
    n = len(lines)
    base(d, lines)
    was = open(d).read()
    out = run(d, 'apply', f'(node 90 ({kind} {n} (edge {n} {f1} {f2}) {size}) (intent any any any any any))')
    return {'ok': 'node 90: error' in out and 'fix:' in out and open(d).read() == was, 'said': out.strip()[:200]}


def chain(tmp):
    d = f'{tmp}/d.bcd'
    out = base(d, [BOX, f'(node 2 (fillet 1 (edge 1 {W % 0} {W % 1}) 3) {CUT})', f'(node 3 (fillet 2 (edge 2 {W % 2} {W % 3}) 2 4) {CUT})',
                   f'(node 4 (holes 3 (face 3 {TOP}) through (hole 20 15 5)) {CUT})', f'(node 5 (chamfer 4 (edge 4 {W % 1} {W % 2}) 2) {CUT})'])
    return {'ok': len(re.findall(r'node \d: ok', out)) == 5 and 'committed' in out, 'said': out.strip().splitlines()[-1][:200] if out else ''}


def main():
    rep = {}
    with tempfile.TemporaryDirectory(dir='/var/tmp') as tmp:
        for name, lines, f1, f2, kind, size, faces, *drill in CASES:
            rep[name] = judge(lines, f1, f2, kind, size, faces, tmp, *drill)
        for name, *c in REFUSED:
            rep['refused: ' + name] = refused(*c, tmp)
        rep['one feature after another'] = chain(tmp)
    for k, v in rep.items():
        print('ok  ' if v['ok'] else 'FAIL', k, '' if v['ok'] else v)
    good = sum(v['ok'] for v in rep.values())
    print(f'{good}/{len(rep)}')
    json.dump(rep, open(f'{HERE}/edges-report.json', 'w'), indent=1)
    sys.exit(good != len(rep))


main()
