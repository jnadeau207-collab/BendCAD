import concurrent.futures as cf
import json
import math
import os
import re
import sys
import tempfile
import time

import run as R

OUT = os.environ.get('LOFT_OUT', os.path.join(R.ROOT, 'docs', 'receipts', 'mirror', 'loft.json'))
PL = lambda i, s: f'(node {i} (plane {s}) (intent same 0 0 0 0))'


def SK(i, h, g):
    pts = []

    def name(m):
        pts.append(f'(pt q{len(pts)} {m[2]} {m[3]} fixed)')
        return f'{m[1]} q{len(pts) - 1}' + (' ccw' if m[0].endswith('ccw') else '')
    g = re.sub(r'(\((?:path|line|arc|circle)) (\S+?) ([^\s()]+)', name, g)
    g = re.sub(r'(\(arc q\d+ \S+) (\S+) (\S+) ccw', name, g)
    return f'(node {i} (sketch {h} {" ".join(pts)} (region {g})) (intent same 0 0 0 0))'


RECT = lambda x, y, w, h: f'(path {x} {y} (line {x + w} {y}) (line {x + w} {y + h}) (line {x} {y + h}))'
CIRC = lambda x, y, r: f'(circle {x} {y} {r})'


def rounded(w, h, r):
    x, y = w / 2, h / 2
    return (f'(path {r - x} {-y} (line {x - r} {-y}) (arc {x - r} {r - y} {r} {x} {r - y} ccw) (line {x} {y - r}) (arc {x - r} {y - r} {r} {x - r} {y} ccw) '
            f'(line {r - x} {y}) (arc {r - x} {y - r} {r} {-x} {y - r} ccw) (line {-x} {r - y}) (arc {r - x} {r - y} {r} {r - x} {-y} ccw))')


def ring(w, h, r, n):
    out = []
    x, y = w / 2, h / 2
    pts = [((r - x, -y), (x - r, -y)), ((x, r - y), (x, y - r)), ((x - r, y), (r - x, y)), ((-x, y - r), (-x, r - y))]
    cs = [(x - r, r - y), (x - r, y - r), (r - x, y - r), (r - x, r - y)]
    for k in range(4):
        (ax, ay), (bx, by) = pts[k]
        out += [(ax + (bx - ax) * i / n, ay + (by - ay) * i / n) for i in range(n)]
        a = -math.pi / 2 + k * math.pi / 2
        out += [(cs[k][0] + r * math.cos(a + math.pi / 2 * i / n), cs[k][1] + r * math.sin(a + math.pi / 2 * i / n)) for i in range(n)]
    return out


def square(w, n):
    c = [(-w / 2, -w / 2), (w / 2, -w / 2), (w / 2, w / 2), (-w / 2, w / 2)]
    return [(c[k][0] + (c[(k + 1) % 4][0] - c[k][0]) * i / n, c[k][1] + (c[(k + 1) % 4][1] - c[k][1]) * i / n) for k in range(4) for i in range(n)]


def circle(r, n):
    return [(r * math.cos(-3 * math.pi / 4 + math.pi / 2 * i / n), r * math.sin(-3 * math.pi / 4 + math.pi / 2 * i / n)) for i in range(4 * n)]


def ruled(a, b, h):
    area = lambda p: 0.5 * sum(p[i - 1][0] * p[i][1] - p[i][0] * p[i - 1][1] for i in range(len(p)))
    mid = [((p[0] + q[0]) / 2, (p[1] + q[1]) / 2) for p, q in zip(a, b)]
    return h * (area(a) + 4 * area(mid) + area(b)) / 6


CASES = [
    dict(name='square_to_smaller_square', edits=[PL(1, 'xy 15'), SK(2, '', RECT(-10, -10, 20, 20)), SK(3, '(plane 1)', RECT(-5, -5, 10, 10))], v=15 / 3 * (400 + 100 + 200), tol=1e-9),
    dict(name='outlines_started_at_different_corners', edits=[PL(1, 'xy 15'), SK(2, '', RECT(-10, -10, 20, 20)), SK(3, '(plane 1)', '(path 5 5 (line -5 5) (line -5 -5) (line 5 -5))')], v=15 / 3 * (400 + 100 + 200), tol=1e-9),
    dict(name='outlines_drawn_in_opposite_directions', edits=[PL(1, 'xy 15'), SK(2, '', RECT(-10, -10, 20, 20)), SK(3, '(plane 1)', '(path -5 -5 (line -5 5) (line 5 5) (line 5 -5))')], v=15 / 3 * (400 + 100 + 200), tol=1e-9),
    dict(name='cone_frustum', edits=[PL(1, 'xy 20'), SK(2, '', CIRC(3, 2, 10)), SK(3, '(plane 1)', CIRC(3, 2, 5))], v=math.pi * 20 / 3 * (100 + 25 + 50), tol=2e-5),
    dict(name='square_to_circle', edits=[PL(1, 'xy 25'), SK(2, '', RECT(-12, -12, 24, 24)), SK(3, '(plane 1)', CIRC(0, 0, 8))], v=ruled(square(24, 400), circle(8, 400), 25), tol=2e-4),
    dict(name='circle_to_square', edits=[PL(1, 'xy 25'), SK(2, '', CIRC(0, 0, 8)), SK(3, '(plane 1)', RECT(-12, -12, 24, 24))], v=ruled(square(24, 400), circle(8, 400), 25), tol=2e-4),
    dict(name='rounded_rectangles', edits=[PL(1, 'xy 12'), SK(2, '', rounded(40, 30, 4)), SK(3, '(plane 1)', rounded(24, 18, 6))], v=ruled(ring(40, 30, 4, 300), ring(24, 18, 6, 300), 12), tol=2e-4),
    dict(name='tilted_plane', edits=[PL(1, '0 0 20 0.3 0.1 1'), SK(2, '', RECT(-10, -10, 20, 20)), SK(3, '(plane 1)', RECT(-6, -6, 12, 12))], v=None),
    dict(name='planes_facing_each_other', edits=[PL(1, '0 0 15 0 0 -1'), SK(2, '', RECT(-10, -10, 20, 20)), SK(3, '(plane 1)', RECT(-5, -5, 10, 10))], v=15 / 3 * (400 + 100 + 200), tol=1e-9),
    dict(name='downwards', edits=[PL(1, 'xy -15'), SK(2, '', RECT(-10, -10, 20, 20)), SK(3, '(plane 1)', RECT(-5, -5, 10, 10))], v=15 / 3 * (400 + 100 + 200), tol=1e-9),
    dict(name='duct_on_a_flange', edits=[PL(1, 'xy 25'), SK(2, '', RECT(-12, -12, 24, 24)), SK(3, '(plane 1)', CIRC(0, 0, 8)), '(node 10 (box 40 40 5) (intent create any 0 1 0))', '(node 11 (move 10 -20 -20 -5 0) (intent same any any any any))'], v=ruled(square(24, 400), circle(8, 400), 25), tol=2e-4,
         then=['(node 60 (union 11 50) (intent add any any 1 0))'], tv=8000 + ruled(square(24, 400), circle(8, 400), 25)),
]


def case(c):
    t0, bad, u = time.time(), [], None
    chk = lambda k, ok, why='': None if ok else bad.append(f'{k} {why}'.strip()[:600])
    with tempfile.TemporaryDirectory(dir='/var/tmp') as d:
        f = os.path.join(d, 'l.bcd')
        R.run(f, 'new')
        r = R.run(f, 'apply', *c['edits'], '(node 50 (loft (sketch 2) (sketch 3)) (intent create any 0 1 0))')
        chk('commits', re.search(r'^committed', r, re.M), r[-500:])
        if bad:
            return dict(name=c['name'], ok=False, bad=bad)
        a = R.vol(R.run(f, 'eval'), 50)
        if c['v']:
            chk('volume matches the formula', abs((a[0] + a[1]) / 2 - c['v']) < c['tol'] * c['v'], f"{a} {c['v']}")
        s = R.run(f, 'step', '50', os.path.join(d, 'l.step'))
        q = R.occ(os.path.join(d, 'l.step'))
        chk('another CAD kernel reads a valid solid', q['valid'] and abs(q['v'] - a[0]) < 1e-5 * a[1] + 2 * (a[1] - a[0]), f"{q['valid']} {q['v']} {a} {s[-200:]}")
        t = R.run(f, 'stl', '50', os.path.join(d, 'l.stl'))
        chk('meshes', os.path.exists(os.path.join(d, 'l.stl')), t[-300:])
        v, tight = R.stl(os.path.join(d, 'l.stl')) if not bad else (0, False)
        chk('mesh is closed and faces outward', tight and abs(v - a[0]) < 0.02 * a[1], f'{tight} {v} {a}')
        chk('the text form reads back the same', '(loft (sketch 2) (sketch 3))' in open(f).read())
        if 'then' in c:
            j = R.run(f, 'apply', *c['then'])
            u = R.vol(R.run(f, 'eval'), 60)
            chk('joins the flange', u and abs((u[0] + u[1]) / 2 - c['tv']) < 2e-4 * c['tv'], f"{u} {c['tv']} {j[-400:]}")
    return dict(name=c['name'], ok=not bad, bad=bad, volume=a, formula=c['v'], seconds=round(time.time() - t0, 2))


def refusals():
    rows = []
    for name, b, why in [('triangle to square', '(path 0 0 (line 8 0) (line 4 6))', 'loft-outlines-differ'), ('an outline with a hole', RECT(-5, -5, 10, 10) + ' (circle 0 0 2)', 'loft-needs-one-outline')]:
        with tempfile.TemporaryDirectory(dir='/var/tmp') as d:
            f = os.path.join(d, 'r.bcd')
            R.run(f, 'new')
            a = R.run(f, 'apply', PL(1, 'xy 15'), SK(2, '', RECT(-10, -10, 20, 20)), SK(3, '(plane 1)', b))
            r = R.run(f, 'apply', '(node 50 (loft (sketch 2) (sketch 3)) (intent create any 0 1 0))')
            rows.append(dict(name=f'refuses {name}', ok=bool(re.search(r'^committed', a, re.M)) and why in r and not re.search(r'^committed', r, re.M), out=(a + r)[-300:]))
    return rows


if __name__ == '__main__':
    pick = [c for c in CASES if len(sys.argv) < 2 or c['name'] in sys.argv[1:]]
    with cf.ProcessPoolExecutor(4) as ex:
        rows = list(ex.map(case, pick)) + refusals()
    for r in rows:
        print('pass' if r['ok'] else 'FAIL', r['name'], r.get('seconds', ''), '' if r['ok'] else r.get('bad') or r.get('out'))
    n = sum(r['ok'] for r in rows)
    if len(sys.argv) < 2:
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        json.dump(dict(binary=os.path.realpath(R.BIN), passed=n, total=len(rows), cases=rows), open(OUT, 'w'), indent=1)
    print(f'{n}/{len(rows)} pass')
    sys.exit(n != len(rows))
