import concurrent.futures as cf
import json
import os
import re
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
OUT = os.environ.get('MIRROR_OUT', os.path.join(ROOT, 'docs', 'receipts', 'mirror', 'mirror.json'))
ANY = '(intent %s any any any any)'
PLATE = ['(node 1 (box 40 30 10) (intent create any 0 1 0))',
         '(node 2 (holes 1 (face 1 n1.c0.top) through (hole 8 8 3) (counterbore M5 30 20)) (intent remove any any 1 2))']
CASES = [
    dict(name='box_about_yz', base=1, edits=PLATE[:1], plane='yz', n=(1, 0, 0), o=(0, 0, 0), join=2.0),
    dict(name='holed_plate_about_own_side', base=2, edits=PLATE, plane='(face 2 n1.c0.wall.1.0)', n=(1, 0, 0), o=(40, 0, 0), join=2.0),
    dict(name='holed_plate_about_xy', base=2, edits=PLATE, plane='xy', n=(0, 0, 1), o=(0, 0, 0), join=2.0),
    dict(name='holed_plate_through_middle', base=2, edits=PLATE + ['(node 3 (plane yz 25) (intent same 0 0 0 0))'], plane='(plane 3)', n=(1, 0, 0), o=(25, 0, 0), join=None),
    dict(name='tilted_plane', base=2, edits=PLATE + ['(node 3 (plane 60 0 0 3 1 2) (intent same 0 0 0 0))'], plane='(plane 3)', n=(3, 1, 2), o=(60, 0, 0), join=None),
    dict(name='moved_and_turned_body', base=4, edits=PLATE + ['(node 3 (rotate 2 z 33) (intent same any any any any))', '(node 4 (move 3 50 5 7 4) (intent same any any any any))'], plane='yz', n=(1, 0, 0), o=(0, 0, 0), join=None),
    dict(name='filleted_block', base=2, edits=[PLATE[0], '(node 2 (fillet 1 3) (intent remove any any 1 0))'], plane='xz', n=(0, 1, 0), o=(0, 0, 0), join=2.0),
    dict(name='cone', base=2, edits=['(node 1 (cone 10 25) (intent create any 0 1 0))', '(node 2 (move 1 20 4 3 5) (intent same any any any any))'], plane='yz', n=(1, 0, 0), o=(0, 0, 0), join=None),
    dict(name='torus', base=2, edits=['(node 1 (torus 20 4) (intent create any 0 1 1))', '(node 2 (move 1 40 4 3 0) (intent same any any any any))'], plane='yz', n=(1, 0, 0), o=(0, 0, 0), join=2.0),
    dict(name='sphere_in_block', base=3, edits=['(node 1 (box 30 30 30) (intent create any 0 1 0))', '(node 2 (sphere 9) (intent create any 0 1 0))', '(node 4 (move 2 30 15 15 0) (intent same any any any any))', '(node 3 (difference 1 4) (intent remove any any 1 0))'], plane='xy', n=(0, 0, 1), o=(0, 0, 0), join=2.0),
    dict(name='pointed_pit_in_block', base=3, edits=['(node 1 (box 30 30 30) (intent create any 0 1 0))', '(node 2 (cone 9 12) (intent create any 0 1 0))', '(node 4 (rotate 2 x 180) (intent same any any any any))', '(node 5 (move 4 15 15 30 0) (intent same any any any any))', '(node 3 (difference 1 5) (intent remove any any 1 0))'], plane='yz', n=(1, 0, 0), o=(0, 0, 0), join=2.0),
    dict(name='tapered_twisted_loft', base=1, edits=['(node 1 (loft 20 (region (path 5 5 (line 25 5) (line 25 20) (line 5 20))) (region (path 8 8 (line 20 8) (line 20 16) (line 8 16)))) (intent create any 0 1 0))'], plane='yz', n=(1, 0, 0), o=(0, 0, 0), join=None),
    dict(name='spur_gear', base=2, edits=['(node 1 (gear 1 20 8 0.05 3) (intent create any 0 1 1))', '(node 2 (move 1 20 0 0 0) (intent same any any any any))'], plane='yz', n=(1, 0, 0), o=(0, 0, 0), join=None),
]


def run(design, *a):
    p = subprocess.run([BIN, design, *a], capture_output=True, text=True, timeout=200)
    return p.stdout + p.stderr


def occ(stp):
    from OCP.STEPControl import STEPControl_Reader
    from OCP.GProp import GProp_GProps
    from OCP.BRepGProp import BRepGProp
    from OCP.BRepCheck import BRepCheck_Analyzer
    r = STEPControl_Reader()
    r.ReadFile(stp)
    r.TransferRoots()
    s = r.OneShape()
    g = GProp_GProps()
    BRepGProp.VolumeProperties_s(s, g, 1e-9, True)
    h = GProp_GProps()
    BRepGProp.SurfaceProperties_s(s, h, 1e-9)
    c, m = g.CentreOfMass(), g.MatrixOfInertia()
    return dict(valid=BRepCheck_Analyzer(s).IsValid(), v=g.Mass(), a=h.Mass(), c=[c.X(), c.Y(), c.Z()], i=[[m.Value(a, b) for b in (1, 2, 3)] for a in (1, 2, 3)])


def refl(n):
    l = sum(x * x for x in n)
    return [[(a == b) - 2 * n[a] * n[b] / l for b in range(3)] for a in range(3)]


def mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]


def stl(path):
    q = [tuple(float(x) for x in m.split()[1:]) for m in open(path).read().splitlines() if m.split()[:1] == ['vertex']]
    n = len(q) // 3
    v, edges = 0.0, {}
    for t in range(n):
        p = q[3 * t:3 * t + 3]
        a, b, c = p
        v += (a[0] * (b[1] * c[2] - b[2] * c[1]) + a[1] * (b[2] * c[0] - b[0] * c[2]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
        for k in range(3):
            e = (p[k], p[(k + 1) % 3])
            edges[e] = edges.get(e, 0) + 1
    return v, n > 0 and all(edges.get((b, a), 0) == c for (a, b), c in edges.items())


def vol(txt, n):
    m = re.search(r'^node %d: ok.*?volume=\[(\S+), (\S+)\]' % n, txt, re.M)
    return [float(m[1]), float(m[2])] if m else None


def case(c):
    t0, out, bad = time.time(), {}, []
    chk = lambda k, ok, why='': None if ok else bad.append(f'{k} {why}'.strip()[:600])
    with tempfile.TemporaryDirectory(dir='/var/tmp') as d:
        f = os.path.join(d, 'm.bcd')
        run(f, 'new')
        r = run(f, 'apply', *c['edits'], f"(node 50 (mirror {c['base']} {c['plane']}) (intent same any any any any))", '(node 51 (mirror 50 %s) (intent same any any any any))' % c['plane'])
        chk('commits', re.search(r'^committed', r, re.M), r[-500:])
        if bad:
            return dict(name=c['name'], ok=False, bad=bad)
        e = run(f, 'eval')
        a, b, z = vol(e, c['base']), vol(e, 50), vol(e, 51)
        chk('same volume', a and b and max(a[0], b[0]) <= min(a[1], b[1]) + 1e-9 * a[1], f'{a} {b}')
        chk('twice is the original volume', z and max(a[0], z[0]) <= min(a[1], z[1]) + 1e-9 * a[1], f'{z}')
        for n in (c['base'], 50, 51):
            s = run(f, 'step', str(n), os.path.join(d, f'{n}.step'))
            chk('step', os.path.exists(os.path.join(d, f'{n}.step')), s[-300:])
        if bad:
            return dict(name=c['name'], ok=False, bad=bad)
        p, q, w = (occ(os.path.join(d, f'{n}.step')) for n in (c['base'], 50, 51))
        R = refl(c['n'])
        k = sum((p['c'][i] - c['o'][i]) * c['n'][i] for i in range(3)) * 2 / sum(x * x for x in c['n'])
        want = [p['c'][i] - k * c['n'][i] for i in range(3)]
        size = abs(p['v']) ** (1 / 3)
        chk('another CAD kernel reads a valid solid', q['valid'] and q['v'] > 0, str(q['v']))
        chk('volume there', abs(q['v'] - p['v']) < 1e-6 * p['v'], f"{p['v']} {q['v']}")
        chk('centre of mass is reflected', max(abs(x - y) for x, y in zip(q['c'], want)) < 1e-5 * size, f"{q['c']} {want}")
        J = mul(mul(R, p['i']), R)
        big = max(abs(x) for r0 in J for x in r0)
        chk('inertia is reflected', max(abs(J[i][j] - q['i'][i][j]) for i in range(3) for j in range(3)) < 1e-5 * big, f"{q['i']} {J}")
        chk('mirrored twice is back in place', max(abs(x - y) for x, y in zip(w['c'], p['c'])) < 1e-5 * size, f"{w['c']} {p['c']}")
        t = run(f, 'stl', '50', os.path.join(d, 'm.stl'))
        chk('meshes', os.path.exists(os.path.join(d, 'm.stl')), t[-300:])
        v, tight = stl(os.path.join(d, 'm.stl')) if not bad else (0, False)
        chk('mesh is closed and faces outward', tight and abs(v - b[0]) < 0.02 * b[1], f'{tight} {v} {b}')
        j = run(f, 'apply', f"(node 60 (union {c['base']} 50) (intent add any any any any))")
        u = vol(run(f, 'eval'), 60)
        if c['join']:
            chk('joined volume', u and abs((u[0] + u[1]) / 2 - c['join'] * a[0]) < 1e-9 * a[1] + (a[1] - a[0]) * 2, f'{u} {a} {j[-300:]}')
        else:
            out['join'] = 'commits' if u else (re.search(r'why: ([^|\n]*)', j) or [0, j[-200:]])[1].strip()
            if u:
                chk('joined volume is between one and two', a[0] * (1 - 1e-9) <= u[1] and u[0] <= 2 * a[1] * (1 + 1e-9), f'{u}')
    return dict(name=c['name'], ok=not bad, bad=bad, volume=a, mirrored=b, joined=u, seconds=round(time.time() - t0, 2), **out)


def refusals():
    rows = []
    with tempfile.TemporaryDirectory(dir='/var/tmp') as d:
        for name, edits, last, why in [
            ('modelled thread', ['(node 1 (cylinder 3.975 16) (intent create any 0 1 0))', '(node 2 (xthread 1 (face 1 n1.c0.wall.0.0) M8 6g) (intent remove any any 1 0))'], '(mirror 2 yz)', 'mirrored-thread-is-left-handed'),
            ('curved face', ['(node 1 (cylinder 4 16) (intent create any 0 1 0))'], '(mirror 1 (face 1 n1.c0.wall.0.0))', 'plane-face-not-planar'),
            ('no such plane', ['(node 1 (cylinder 4 16) (intent create any 0 1 0))'], '(mirror 1 q)', 'unknown-op'),
            ('a datum plane as the body', ['(node 1 (plane xy) (intent same 0 0 0 0))'], '(mirror 1 yz)', 'datum-plane-not-a-solid'),
        ]:
            f = os.path.join(d, name.replace(' ', '_') + '.bcd')
            run(f, 'new')
            a = run(f, 'apply', *edits)
            r = run(f, 'apply', f'(node 9 {last} (intent same any any any any))')
            rows.append(dict(name=f'refuses {name}', ok=bool(re.search(r'^committed', a, re.M)) and why in r and not re.search(r'^committed', r, re.M), out=r[-240:]))
    return rows


if __name__ == '__main__':
    pick = [c for c in CASES if len(sys.argv) < 2 or c['name'] in sys.argv[1:]]
    with cf.ProcessPoolExecutor(4) as ex:
        rows = list(ex.map(case, pick)) + refusals()
    for r in rows:
        print('pass' if r['ok'] else 'FAIL', r['name'], r.get('seconds', ''), r.get('join', ''), '' if r['ok'] else r.get('bad') or r.get('out'))
    n = sum(r['ok'] for r in rows)
    if len(sys.argv) < 2:
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        json.dump(dict(binary=os.path.realpath(BIN), passed=n, total=len(rows), cases=rows), open(OUT, 'w'), indent=1)
    print(f'{n}/{len(rows)} pass')
    sys.exit(n != len(rows))
