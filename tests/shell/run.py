import json, math, os, subprocess, sys, tempfile, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
W = tempfile.mkdtemp(prefix='shell')
PI = math.pi
T = lambda m: f'(intent {m} any any any any)'
NEW, CUT, ADD, SAME = T('create'), T('remove'), T('add'), T('same')
RR = '(path 5 0 (line 35 0) (arc 35 5 5 40 5 ccw) (line 40 25) (arc 35 25 5 35 30 ccw) (line 5 30) (arc 5 25 5 0 25 ccw) (line 0 5) (arc 5 5 5 5 0 ccw))'
BOX = f'(node 1 (box 40 30 20) {NEW})'


def rect(t, r, corners=4, a=40, b=30):
    return (a - 2 * t) * (b - 2 * t) - corners * (1 - PI / 4) * max(r - t, 0) ** 2


def ball_box(t, r, a=40, b=30, c=20):
    x, y, z, q = a - 2 * r, b - 2 * r, c - 2 * r, r - t
    return x * y * z + 2 * q * (x * y + y * z + x * z) + PI * q * q * (x + y + z) + 4 / 3 * PI * q ** 3


def cone(t, base, R=15, h=20):
    s = math.hypot(R, h)
    r = R * (1 - base / h) - t * s / h
    return PI / 3 * r * r * (r * h / R)


def frustum(a, b, h):
    return PI * h * (a * a + a * b + b * b) / 3


def taper(h, d, a=40, b=30, r=5):
    f = lambda z: rect(z * d / h, r, a=a, b=b)
    return h * (f(0) + 4 * f(h / 2) + f(h)) / 6


PRISM = lambda area: dict(shell=lambda t: area(0) * 20 - area(t) * (20 - 2 * t), open=lambda t: area(0) * 20 - area(t) * (20 - t),
                          pipe=lambda t: (area(0) - area(t)) * 20, grow=lambda d: area(-d) * (20 + 2 * d))
grown = lambda corners, r=5: lambda t: (40 - 2 * t) * (30 - 2 * t) - corners * (1 - PI / 4) * (r - t) ** 2
SHAPES = {
    'rounded': ([f'(node 1 (prism 0 20 (region {RR})) {NEW})'], 1, 'n1.c0.top', 'n1.c0.bottom', PRISM(grown(4))),
    'disc': ([f'(node 1 (prism 0 20 (region (circle 0 0 15))) {NEW})'], 1, 'n1.c0.top', 'n1.c0.bottom', PRISM(lambda t: PI * (15 - t) ** 2)),
    'ring': ([f'(node 1 (prism 0 20 (region (circle 0 0 15) (circle 0 0 6))) {NEW})'], 1, 'n1.c0.top', 'n1.c0.bottom', PRISM(lambda t: PI * ((15 - t) ** 2 - (6 + t) ** 2))),
    'drilled': ([BOX, f'(node 2 (holes 1 (face 1 n1.c0.top) through (hole 10 10 3)) {CUT})'], 2, 'n1.c0.top', 'n1.c0.bottom', PRISM(lambda t: (40 - 2 * t) * (30 - 2 * t) - PI * (3 + t) ** 2)),
    'one round edge': ([BOX, f'(node 2 (fillet 1 (edge 1 n1.c0.wall.0.0 n1.c0.wall.1.0) 5) {CUT})'], 2, 'n1.c0.top', 'n1.c0.bottom', PRISM(grown(1))),
    'chamfered': ([BOX, f'(node 2 (chamfer 1 (edge 1 n1.c0.wall.0.0 n1.c0.wall.1.0) 5) {CUT})'], 2, 'n1.c0.top', 'n1.c0.bottom',
                  PRISM(lambda t: (40 - 2 * t) * (30 - 2 * t) - (5 - (2 - math.sqrt(2)) * t) ** 2 / 2)),
    'boss': ([BOX, f'(node 2 (pad 1 (face 1 n1.c0.top) 8 (region (circle 20 15 6))) {ADD})'], 2, None, 'n1.c0.bottom',
             dict(shell=lambda t: 24000 + 288 * PI - ((40 - 2 * t) * (30 - 2 * t) * (20 - 2 * t) + PI * (6 - t) ** 2 * 8),
                  openlow=lambda t: 24000 + 288 * PI - ((40 - 2 * t) * (30 - 2 * t) * (20 - t) + PI * (6 - t) ** 2 * 8),
                  grow=lambda d: (40 + 2 * d) * (30 + 2 * d) * (20 + 2 * d) + PI * (6 + d) ** 2 * 8)),
    'pocket': ([BOX, f'(node 2 (pocket 1 (face 1 n1.c0.top) 8 (region (circle 20 15 6))) {CUT})'], 2, None, 'n1.c0.bottom',
               dict(shell=lambda t: 24000 - 288 * PI - ((40 - 2 * t) * (30 - 2 * t) * (20 - 2 * t) - PI * (6 + t) ** 2 * 8),
                    openlow=lambda t: 24000 - 288 * PI - ((40 - 2 * t) * (30 - 2 * t) * (20 - t) - PI * (6 + t) ** 2 * 8),
                    grow=lambda d: (40 + 2 * d) * (30 + 2 * d) * (20 + 2 * d) - PI * (6 - d) ** 2 * 8)),
    'all edges round': ([BOX, f'(node 2 (fillet 1 4) {CUT})'], 2, None, None,
                        dict(shell=lambda t: ball_box(0, 4) - ball_box(t, 4), grow=lambda d: ball_box(-d, 4))),
    'cone': ([f'(node 1 (cone 15 20) {NEW})'], 1, None, None, dict(shell=lambda t: cone(0, 0) - cone(t, t), grow=lambda d: cone(-d, -d))),
    'ball': ([f'(node 1 (sphere 9) {NEW})'], 1, None, None, dict(shell=lambda t: 4 / 3 * PI * (729 - (9 - t) ** 3), grow=lambda d: 4 / 3 * PI * (9 + d) ** 3)),
    'torus': ([f'(node 1 (torus 20 5) {NEW})'], 1, None, None, dict(shell=lambda t: 40 * PI * PI * (25 - (5 - t) ** 2), grow=lambda d: 40 * PI * PI * (5 + d) ** 2)),
    'turned over': ([f'(node 1 (prism 0 20 (region {RR})) {NEW})', f'(node 2 (rotate 1 x 37) {SAME})', f'(node 3 (move 2 11 (- 7) 5 0) {SAME})'], 3, 'n1.c0.top', 'n1.c0.bottom', PRISM(grown(4))),
}
t = 1.5
CASES = []
for name, (nodes, n, top, low, ex) in SHAPES.items():
    v0 = None
    for kind, want in ex.items():
        face = lambda f: f'(face {n} {f})'
        op, eff, val = {
            'shell': (f'(shell {n} {t})', CUT, lambda w: w(t)),
            'open': (f'(shell {n} {t} {face(top)})', CUT, lambda w: w(t)),
            'openlow': (f'(shell {n} {t} {face(low)})', CUT, lambda w: w(t)),
            'pipe': (f'(shell {n} {t} {face(top)} {face(low)})', CUT, lambda w: w(t)),
            'grow': (f'(offset {n} 1)', ADD, lambda w: w(1)),
        }[kind]
        CASES.append((f'{name}: {kind}', nodes, f'(node 90 {op} {eff})', val(want)))
        if kind == 'grow':
            CASES.append((f'{name}: shrink', nodes, f'(node 90 (offset {n} (- 1)) {CUT})', want(-1)))
for name, nodes, want in [('rounded', SHAPES['rounded'][0], taper(20, 2)), ('disc', SHAPES['disc'][0], frustum(15, 13, 20)),
                          ('one round edge', SHAPES['one round edge'][0], 20 * (grown(1)(0) + 4 * grown(1)(1) + grown(1)(2)) / 6)]:
    n = len(nodes)
    CASES.append((f'{name}: taper by inset', nodes, f'(node 90 (draft {n} 2) {CUT})', want))
    CASES.append((f'{name}: taper by one wall', nodes, f'(node 90 (draft {n} (face {n} n1.c0.bottom) {math.degrees(math.atan2(2, 20))!r} (face {n} n1.c0.wall.0.0)) {CUT})',
                  want if name != 'one round edge' else None))
RIM = [f'(node 1 (cylinder 15 20) {NEW})', f'(node 2 (fillet 1 (rim 1 n1.c0.top n1.c0.wall.0.0) 3) {CUT})']
ROOT_R = [BOX, f'(node 2 (pad 1 (face 1 n1.c0.top) 8 (region (circle 20 15 6))) {ADD})', f'(node 3 (fillet 2 (rim 2 n1.c0.top n2.c0.wall.0.0) 2) {ADD})']
rim_cut = lambda R, r: 2 * PI * (r * r * (1 - PI / 4)) * (R - r * (10 - 3 * PI) / (12 - 3 * PI))
for w in (5, 6.5):
    CASES.append((f'sharp inside: rounded {w}', SHAPES['rounded'][0], f'(node 90 (shell 1 {w}) {CUT})', rect(0, 5) * 20 - rect(w, 5) * (20 - 2 * w)))
    CASES.append((f'sharp inside: rounded open {w}', SHAPES['rounded'][0], f'(node 90 (shell 1 {w} (face 1 n1.c0.top)) {CUT})', rect(0, 5) * 20 - rect(w, 5) * (20 - w)))
    CASES.append((f'sharp inside: one round edge {w}', SHAPES['one round edge'][0], f'(node 90 (shell 2 {w}) {CUT})', rect(0, 5, 1) * 20 - rect(w, 5, 1) * (20 - 2 * w)))
    CASES.append((f'sharp inside: turned over {w}', SHAPES['turned over'][0], f'(node 90 (shell 3 {w}) {CUT})', rect(0, 5) * 20 - rect(w, 5) * (20 - 2 * w)))
    CASES.append((f'sharp inside: all edges round {w}', SHAPES['all edges round'][0], f'(node 90 (shell 2 {w}) {CUT})', ball_box(0, 4) - (40 - 2 * w) * (30 - 2 * w) * (20 - 2 * w)))
for w in (3, 4):
    CASES.append((f'sharp inside: rounded rim {w}', RIM, f'(node 90 (shell 2 {w}) {CUT})', PI * 225 * 20 - rim_cut(15, 3) - PI * (15 - w) ** 2 * (20 - 2 * w)))
for w in (2, 3):
    CASES.append((f'sharp inside: boss root {w}', ROOT_R, f'(node 90 (offset 3 {w}) {ADD})', (40 + 2 * w) * (30 + 2 * w) * (20 + 2 * w) + PI * (6 + w) ** 2 * 8))
SLOT = [f'(node 1 (prism 0 40 (region (path 10 0 (line 50 0) (arc 50 10 10 50 20 ccw) (line 10 20) (arc 10 10 10 10 0 ccw)))) {NEW})']
REFUSE = [
    ('slot end used up', SLOT, f'(node 90 (shell 1 10) {CUT})'),
    ('wall thicker than the part', SHAPES['rounded'][0], f'(node 90 (shell 1 16) {CUT})'),
    ('disc thicker than its radius', SHAPES['disc'][0], f'(node 90 (shell 1 15) {CUT})'),
    ('hole closed by growth', SHAPES['drilled'][0], f'(node 90 (offset 2 4) {ADD})'),
    ('ring closed by the wall', SHAPES['ring'][0], f'(node 90 (shell 1 4.5) {CUT})'),
]


def run(*a):
    try:
        r = subprocess.run([BIN, *a], capture_output=True, text=True, timeout=90)
        return r.stdout + r.stderr
    except subprocess.TimeoutExpired:
        return 'took longer than 90 s'


def mesh(path):
    vs, v = [], 0.0
    for l in open(path):
        p = l.split()
        if p and p[0] == 'v':
            vs.append(tuple(map(float, p[1:4])))
        elif p and p[0] == 'f':
            a, b, c = (vs[int(x) - 1] for x in p[1:4])
            v += a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])
    return v / 6


def occ(path):
    from OCP.STEPControl import STEPControl_Reader
    from OCP.GProp import GProp_GProps
    from OCP.BRepGProp import BRepGProp
    from OCP.BRepCheck import BRepCheck_Analyzer
    r = STEPControl_Reader(); r.ReadFile(path); r.TransferRoots(); s = r.OneShape()
    g = GProp_GProps(); BRepGProp.VolumeProperties_s(s, g)
    return g.Mass(), BRepCheck_Analyzer(s).IsValid()


rows, only = [], sys.argv[1:]
for i, (name, nodes, bad, want) in enumerate([*CASES, *[(a, b, c, 'refuse') for a, b, c in REFUSE]]):
    if only and not any(o in name for o in only):
        continue
    d = f'{W}/{i}.bcd'
    run(d, 'new'); base = run(d, 'apply', *nodes); before = open(d).read()
    s = time.time(); out = run(d, 'apply', bad); ms = round(1000 * (time.time() - s))
    line = next((l for l in out.splitlines() if l.startswith('node 90')), out.strip()[-160:])
    ok, info = 'committed' in base, {}
    if want == 'refuse':
        ok = ok and 'why:' in line and open(d).read() == before
        info = dict(said=line.split('why:')[-1].strip()[:110])
    elif 'committed' not in out:
        ok, info = False, dict(said=line.split('why:')[-1].strip()[:110] if 'why:' in line else out.strip()[-160:])
    else:
        lo, hi = map(float, line.split('volume=[')[1].split(']')[0].split(','))
        run(d, 'tess', '90', f'{W}/{i}.obj', '2'); run(d, 'step', '90', f'{W}/{i}.step')
        mv = mesh(f'{W}/{i}.obj'); ov, valid = occ(f'{W}/{i}.step')
        info = dict(volume=(lo + hi) / 2, want=want, mesh=mv, occ=ov, occ_valid=valid)
        exact = want if want is not None else ov
        ok = ok and abs((lo + hi) / 2 - exact) < 1e-6 * exact and abs(mv - exact) < 3e-3 * exact and abs(ov - exact) < 1e-5 * exact and valid
    rows.append(dict(name=name, ok=ok, ms=ms, **info))
    print('ok  ' if ok else 'FAIL', name, f'{ms} ms', '' if ok and want != 'refuse' else info, flush=True)
if not only:
    p = ROOT / 'docs/receipts/shell'; p.mkdir(parents=True, exist_ok=True)
    (p / 'shell.json').write_text(json.dumps(dict(binary=os.path.realpath(BIN), passed=sum(r['ok'] for r in rows), total=len(rows), rows=rows), indent=1) + '\n')
print(f"{sum(r['ok'] for r in rows)}/{len(rows)}")
sys.exit(any(not r['ok'] for r in rows))
