import json, math, os, re, subprocess, sys, tempfile
import numpy as np

BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, 'docs', 'receipts', 'measure', 'measure.json')
TMP = tempfile.mkdtemp(prefix='measure')
ANY = '(intent any any any any any)'
NEW = '(intent create any any any any)'
CUT = '(intent remove any any any any)'
ADD = '(intent add any any any any)'
SAME = '(intent same any any any any)'
BOX = f'(node 1 (box 40 30 10) {NEW})'
PLATE = '(path 5 0 (line 35 0) (arc 35 5 5 40 5 ccw) (line 40 15) (arc 35 15 5 35 20 ccw) (line 5 20) (arc 5 15 5 0 15 ccw) (line 0 5) (arc 5 5 5 5 0 ccw))'
SPL = '(sketch (pt a 0 0 fixed) (pt b 20 4 fixed) (pt c 26 18 fixed) (pt d 8 24 fixed) (pt e -6 12 fixed) (region (path a (spline b c d e a))))'
RS = '(node 9 (sketch (pt a 4 0 fixed) (pt b 10 0 fixed) (pt c 10 3 fixed) (pt d 6 9 fixed) (pt e 4 9 fixed) (region (path a (line b) (line c) (line d) (line e) (line a)))) (intent same 0 0 0 0))'
NACA = f'(node 1 (naca4 4 4 12 40 33) {NEW})'
FR = lambda z, a, s: f'(frame 0 0 {z} {math.cos(a)} {math.sin(a)} 0 {-math.sin(a)} {math.cos(a)} 0 {s})'
CASES = {
    'box': [BOX],
    'rounded plate': [f'(node 1 (prism 0 6 (region {PLATE})) {NEW})'],
    'disc': [f'(node 1 (prism 0 6 (region (circle 0 0 10))) {NEW})'],
    'ring': [f'(node 1 (prism 0 6 (region (circle 0 0 10) (circle 0 0 4))) {NEW})'],
    'spline plate': [f'(node 1 {SPL} (intent same 0 0 0 0))', f'(node 2 (prism (sketch 1) 0 6) {NEW})'],
    'cone': [f'(node 1 (cone 8 12) {NEW})'],
    'sphere': [f'(node 1 (sphere 7) {NEW})'],
    'torus': [f'(node 1 (torus 20 5) {NEW})'],
    'turned part': [RS, f'(node 1 (revolve (sketch 9) 360) {NEW})'],
    'bulged turning': [RS.replace('(pt d 6 9 fixed) (pt e 4 9 fixed)', '(pt o 10 6 fixed) (pt d 10 9 fixed) (pt e 4 9 fixed)').replace('(line d)', '(arc o 3 d ccw)'), f'(node 1 (revolve (sketch 9) 360) {NEW})'],
    'part turn': [RS, f'(node 1 (revolve (sketch 9) 120) {NEW})'],
    'naca4 slab': [NACA],
    'blade': [NACA, f'(node 2 (skin (sec (naca 1) {FR(0, 0, 1)}) (sec (naca 1) {FR(15, .2, .9)}) (sec (naca 1) {FR(30, .4, .8)})) {NEW})'],
    'loft': [f'(node 1 (loft 20 (region (path 0 0 (line 20 0) (line 20 10) (line 0 10) (line 0 0))) (region (path 2 2 (line 14 2) (line 14 8) (line 2 8) (line 2 2)))) {NEW})'],
    'twisted loft': [f'(node 7 (plane xy 30) (intent same 0 0 0 0))', f'(node 8 (sketch (pt a 0 0 fixed) (pt b 20 0 fixed) (pt c 20 10 fixed) (pt d 0 10 fixed) (region (path a (line b) (line c) (line d) (line a)))) (intent same 0 0 0 0))', f'(node 9 (sketch (plane 7) (pt a 10 (- 5) fixed) (pt b 17 8 fixed) (pt c 8 13 fixed) (pt d 1 0 fixed) (region (path a (line b) (line c) (line d) (line a)))) (intent same 0 0 0 0))', f'(node 1 (loft (sketch 8) (sketch 9)) {NEW})'],
    'round loft': [f'(node 7 (plane xy 20) (intent same 0 0 0 0))', f'(node 8 (sketch (pt o 0 0 fixed) (circle o 10)) (intent same 0 0 0 0))', f'(node 9 (sketch (plane 7) (pt o 0 0 fixed) (circle o 6)) (intent same 0 0 0 0))', f'(node 1 (loft (sketch 8) (sketch 9)) {NEW})'],
    'draft': [BOX, f'(node 2 (draft 1 5) {CUT})'],
    'path sweep': [f'(node 8 (sketch (pt a 0 0 fixed) (pt b 40 0 fixed) (pt c 40 10 fixed) (pt d 50 10 fixed) (pt e 50 40 fixed) (trace a (line b) (arc c 10 d ccw) (line e))) (intent same 0 0 0 0))', f'(node 1 (sweep (sketch 8) (region (circle 0 0 3))) {NEW})'],
    'drilled box': [BOX, f'(node 2 (holes 1 (face 1 n1.c0.top) through (hole 10 10 3) (hole 30 20 3)) {CUT})'],
    'fillet': [BOX, f'(node 2 (fillet 1 (edge 1 n1.c0.top n1.c0.wall.0.0) 3) {CUT})'],
    'chamfer': [BOX, f'(node 2 (chamfer 1 (edge 1 n1.c0.top n1.c0.wall.0.0) 3) {CUT})'],
    'rim fillet': [f'(node 1 (prism 0 6 (region {PLATE})) {NEW})', f'(node 2 (fillet 1 (rim 1 n1.c0.top n1.c0.wall.0.0) 1.5) {CUT})'],
    'shell': [BOX, f'(node 2 (shell 1 2) {CUT})'],
    'offset': [BOX, f'(node 2 (offset 1 2) {ADD})'],
    'crossed bars': [f'(node 1 (prism (- 20) 20 (region (circle 0 0 8))) {NEW})', f'(node 2 (prism (- 20) 20 (region (circle 0 0 5))) {NEW})', f'(node 3 (rotate 2 y 90) {SAME})', f'(node 4 (union 1 3) {ADD})'],
    'mirrored': [BOX, f'(node 2 (chamfer 1 (edge 1 n1.c0.top n1.c0.wall.0.0) 3) {CUT})', f'(node 3 (mirror 2 xy) {SAME})'],
    'turned and moved': [f'(node 1 (torus 20 5) {NEW})', f'(node 2 (rotate 1 x 30) {SAME})', f'(node 3 (move 2 5 6 7 0) {SAME})'],
}

EDGES = {'box': 320, 'disc': 40 * math.pi, 'ring': 56 * math.pi, 'rounded plate': 2 * (80 + 10 * math.pi) + 48}


def run(*a):
    r = subprocess.run([BIN, *a], capture_output=True, text=True, timeout=300)
    return r.stdout + r.stderr


def mesh(path):
    vs, fs = [], []
    for l in open(path):
        p = l.split()
        if p and p[0] == 'v':
            vs.append([float(x) for x in p[1:4]])
        elif p and p[0] == 'f':
            fs.append([int(x.split('/')[0]) - 1 for x in p[1:4]])
    v, f = np.array(vs), np.array(fs)
    a, b, c = v[f[:, 0]], v[f[:, 1]], v[f[:, 2]]
    n = np.cross(b - a, c - a)
    return abs(np.einsum('ij,ij->i', a, np.cross(b, c)).sum() / 6), np.linalg.norm(n, axis=1).sum() / 2, v.min(0), v.max(0)


rows, only = [], sys.argv[1:]
for name, nodes in CASES.items():
    if only and name not in only:
        continue
    d, o = f'{TMP}/{re.sub(chr(92) + "W+", "_", name)}.bcd', f'{TMP}/m.obj'
    run(d, 'new')
    r = run(d, 'apply', *nodes)
    last = re.match(r'\(node (\d+)', nodes[-1])[1]
    m = run(d, 'measure', last)
    num = r'([-+\d.e]+)'
    q = re.search(rf'volume=\[{num}, {num}\] area=\[{num}, {num}\] bbox=\[{num}, {num}\]x\[{num}, {num}\]x\[{num}, {num}\]', m)
    if not q:
        rows.append(dict(case=name, ok=False, said=(r + m)[-500:]))
        print('FAIL', name, (r + m)[-420:].replace('\n', ' '), flush=True)
        continue
    x = [float(g) for g in q.groups()]
    said = run(d, 'tess', last, o, '3')
    if not os.path.exists(o):
        rows.append(dict(case=name, ok=False, said=said[-500:]))
        print('FAIL', name, said[-300:], flush=True)
        continue
    v, a, lo, hi = mesh(o)
    tags = [(int(g[1][1:]), g[2]) for g in (l.split() for l in open(o)) if len(g) > 2 and g[0] == 'g' and g[1][0] != 'e']
    os.remove(o)
    size = float(np.max(hi - lo))
    near = lambda i, w, t: x[i] <= x[i + 1] and x[i] - t * w <= w <= x[i + 1] + t * w and x[i + 1] - x[i] <= 1e-3 * w
    boxed = all(x[4 + 2 * i] <= lo[i] + 1e-9 * size and x[5 + 2 * i] >= hi[i] - 1e-9 * size and lo[i] - x[4 + 2 * i] < 5e-3 * size and x[5 + 2 * i] - hi[i] < 5e-3 * size for i in range(3))
    ok = dict(volume=bool(near(0, v, 4e-3)), area=bool(near(2, a, 4e-3)), box=bool(boxed))
    said = [l.split()[1] for l in run(d, 'faces', last).splitlines() if l.startswith('n')]
    ok['faces'] = bool(tags) and all(i < len(said) and (k == said[i] or k not in ('plane', 'cylinder', 'cone', 'sphere', 'torus')) for i, k in tags)
    if name in EDGES:
        got = sum(float(x) for x in re.findall(r' len=(\S+)', run(d, 'edges', last)))
        ok['edges'] = abs(got - EDGES[name]) < 1e-9 * got
    rows.append(dict(case=name, ok=all(ok.values()), **ok, claimed=x, mesh=dict(volume=float(v), area=float(a), lo=lo.tolist(), hi=hi.tolist())))
    print('ok  ' if rows[-1]['ok'] else 'FAIL', name, '' if rows[-1]['ok'] else f'{ok} claimed {x} mesh {v:.6g} {a:.6g} {lo} {hi}', flush=True)
if not only:
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    json.dump(dict(binary=os.path.realpath(BIN), passed=sum(r['ok'] for r in rows), total=len(rows), rows=rows), open(OUT, 'w', encoding='utf-8', newline='\n'), indent=1)
print(sum(r['ok'] for r in rows), '/', len(rows))
sys.exit(not all(r['ok'] for r in rows))
