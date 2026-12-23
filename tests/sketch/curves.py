import json
import math
import os
import re
import subprocess
import sys
import tempfile

import numpy as np
from scipy.interpolate import CubicSpline

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
OUT = os.environ.get('CURVES_OUT', os.path.join(ROOT, 'docs', 'receipts', 'sketch', 'curves.json'))
tmp = tempfile.mkdtemp(prefix='curves')
rows = []


def k(d, *a):
    return subprocess.run([BIN, d, *a], capture_output=True, text=True, timeout=100).stdout


def chk(name, ok, **x):
    rows.append(dict(name=name, ok=bool(ok), **x))
    print('PASS' if ok else 'FAIL', name, '' if ok else json.dumps(x)[:600])


def make(tag, pts, loop, op='(prism (sketch 1) 0 5)', more=()):
    d = os.path.join(tmp, tag + '.bcd')
    k(d, 'new')
    ps = ' '.join(f'(pt {n} {x} {y} fixed)' for n, (x, y) in pts.items())
    r = k(d, 'apply', f'(node 1 (sketch {ps} (region {loop})) (intent same 0 0 0 0))', f'(node 2 {op} (intent create any any any any))', *more)
    return d, r


def volume(d, n=2):
    m = re.search(r'volume=\[([-\d.e+]+), ([-\d.e+]+)\]', k(d, 'measure', str(n)))
    return tuple(map(float, m.groups())) if m else None


def curve(ps, shut, n=4000):
    p = np.array(ps, float)
    t = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
    return CubicSpline(t, p, bc_type='periodic' if shut else 'natural')(np.linspace(0, t[-1], n * (len(p) - 1) + 1))


def area(q):
    x, y = q.T
    return abs(0.5 * np.sum(x * np.roll(y, -1) - np.roll(x, -1) * y))


RING = [(20, 0), (9, 13), (-14, 10), (-19, -4), (-6, -9), (8, -15)]
nm = {f'p{i}': p for i, p in enumerate(RING)}
d, r = make('ring', nm, '(path p0 (spline p1 p2 p3 p4 p5 p0))')
q = curve(RING + RING[:1], True)
v, per = volume(d), float(np.sum(np.hypot(*np.diff(q, axis=0).T)))
chk('a closed spline body matches the periodic cubic through its points', v and abs(sum(v) / 2 / 5 - area(q)) < 1.5e-3 * per, got=v, want=area(q) * 5, reply=r[-400:])
chk('its solid passes the kernel check', re.search(r'(?m)^ok|valid', k(d, 'check', '2')), out=k(d, 'check', '2')[:300])
rev = [RING[0]] + RING[:0:-1]
d2, _ = make('back', {f'p{i}': p for i, p in enumerate(rev)}, '(path p0 (spline p1 p2 p3 p4 p5 p0))')
v2 = volume(d2)
chk('drawing it the other way round gives the same body', v and v2 and abs(v[0] - v2[0]) < 1e-2, a=v, b=v2)
far = {n: (x + 3000, y - 2000) for n, (x, y) in nm.items()}
d3, r3 = make('far', far, '(path p0 (spline p1 p2 p3 p4 p5 p0))')
v3 = volume(d3)
chk('far from the origin it gives the same body', v and v3 and abs(v[0] - v3[0]) < 1e-2, a=v, b=v3, reply=r3[-300:])

TOP = {'a': (-15, -8), 'b': (15, -8), 'c': (15, 6), 'd': (6, 11), 'e': (-5, 7), 'f': (-15, 6)}
d, r = make('mixed', TOP, '(path a (line b) (line c) (spline d e f))')
q = np.vstack([[TOP['a'], TOP['b']], curve([TOP[n] for n in 'cdef'], False)])
v = volume(d)
chk('lines closed by a spline match the natural cubic', v and abs(sum(v) / 2 / 5 - area(q)) < 0.05, got=v, want=area(q) * 5, reply=r[-300:])
d, r = make('hole', {**TOP, 'o': (0, 0), 'x': (6, 0), 'y': (0, 3)}, '(path a (line b) (line c) (spline d e f)) (ellipse o x y)')
v5 = volume(d)
chk('an ellipse can be a hole', v and v5 and abs(v[0] - v5[0] - math.pi * 90) < 0.05, got=v5, reply=r[-300:])

for a, b, turn in ((24, 9, 0), (5, 30, 33), (100, 2, 71), (10, 10, 10)):
    t = math.radians(turn)
    pts = dict(o=(3, 4), x=(3 + a * math.cos(t), 4 + a * math.sin(t)), y=(3 - b * math.sin(t), 4 + b * math.cos(t)))
    d, r = make(f'ell{a}_{b}', pts, '(ellipse o x y)')
    v = volume(d)
    per = math.pi * (3 * (a + b) - math.sqrt((3 * a + b) * (a + 3 * b)))
    chk(f'ellipse {a} by {b} turned {turn} degrees has the right volume', v and abs(sum(v) / 2 / 5 - math.pi * a * b) < 1.5e-3 * per, got=v, want=math.pi * a * b * 5, reply=r[-300:])

prof = {'a': (0, 0), 'b': (12, 0), 'c': (9, 10), 'd': (14, 20), 'e': (8, 30), 'f': (0, 30)}
d, r = make('vase', prof, '(path a (line b) (spline c d e) (line f))', '(revolve (sketch 1))')
q = np.vstack([curve([prof[n] for n in 'bcde'], False), [prof['f']]])
v = volume(d)
want = math.pi * np.sum((q[1:, 1] - q[:-1, 1]) * (q[1:, 0] ** 2 + q[1:, 0] * q[:-1, 0] + q[:-1, 0] ** 2) / 3)
chk('a spline profile revolves into a vase', v and abs(sum(v) / 2 - want) < 2e-4 * want, got=v, want=float(want), reply=r[-300:])
d, r = make('cut', nm, '(path p0 (spline p1 p2 p3 p4 p5 p0))', more=['(node 3 (cylinder 4 5) (intent create any any any any))', '(node 4 (difference 2 3) (intent remove any any any any))'])
v4, v = volume(d, 4), volume(d)
chk('a hole can be cut through a spline body', v4 and abs(v[0] - v4[0] - math.pi * 80) < 1e-3, a=v, b=v4, reply=r[-300:])

for tag, pts, loop, want in (
        ('same', {**nm, 'p2': (9, 13)}, '(path p0 (spline p1 p2 p3 p4 p5 p0))', 'spline-points-coincide'),
        ('few', nm, '(path p0 (spline p1 p0))', 'spline-needs-more-points'),
        ('miss', nm, '(path p0 (spline p1 zz p0))', 'sketch-unknown-pt: zz'),
        ('flat', dict(o=(0, 0), x=(5, 0), y=(9, 0)), '(ellipse o x y)', 'ellipse-not-drawable'),
        ('cross', dict(p0=(0, 0), p1=(10, 10), p2=(10, 0), p3=(0, 10)), '(path p0 (spline p1 p2 p3 p0))', '')):
    d, r = make(tag, pts, loop)
    chk(f'refused with a reason: {tag}', 'committed' not in r and want in r and 'why' in r, reply=r[:500])

os.makedirs(os.path.dirname(OUT), exist_ok=True)
json.dump(dict(binary=os.path.realpath(BIN), passed=sum(r['ok'] for r in rows), total=len(rows), checks=rows), open(OUT, 'w', newline='\n'), indent=1, default=float)
print(f"{sum(r['ok'] for r in rows)}/{len(rows)} pass")
sys.exit(0 if all(r['ok'] for r in rows) else 1)
