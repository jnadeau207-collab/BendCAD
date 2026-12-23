import concurrent.futures as cf
import json
import math
import os
import re
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'mirror'))
sys.modules.pop('run', None)
import importlib.util
spec = importlib.util.spec_from_file_location('mrun', os.path.join(HERE, '..', 'mirror', 'run.py'))
R = importlib.util.module_from_spec(spec)
spec.loader.exec_module(R)

OUT = os.environ.get('SWEEP_OUT', os.path.join(R.ROOT, 'docs', 'receipts', 'sweep', 'sweep.json'))


class Path:
    def __init__(self, x=0.0, y=0.0, a=0.0):
        self.p, self.a, self.pts, self.seg = (x, y), math.radians(a), [('s', x, y)], []

    def line(self, d):
        self.p = (self.p[0] + d * math.cos(self.a), self.p[1] + d * math.sin(self.a))
        self.pts.append(('p', *self.p))
        self.seg.append(('line', d, 0.0))
        return self

    def arc(self, r, deg):
        s, t = math.copysign(1, deg), math.radians(deg)
        c = (self.p[0] - s * r * math.sin(self.a), self.p[1] + s * r * math.cos(self.a))
        self.a += t
        self.p = (c[0] + s * r * math.sin(self.a), c[1] - s * r * math.cos(self.a))
        self.pts.append(('c', *c))
        self.pts.append(('p', *self.p))
        self.seg.append(('arc', r, t))
        return self

    def text(self, head='trace', close=False):
        q = self.pts[:-1] if close else self.pts
        names = ' '.join(f'(pt q{i} {p[1]!r} {p[2]!r} fixed)' for i, p in enumerate(q))
        out, i = [], 1
        for k, r, t in self.seg:
            if k == 'line':
                out.append(f'(line q{i})')
                i += 1
            else:
                e = 'q0' if close and i + 2 == len(self.pts) else f'q{i + 1}'
                out.append(f"(arc q{i} {r} {e} {'ccw' if t > 0 else 'cw'})")
                i += 2
        body = f"({head} q0 {' '.join(out)})"
        return names, body

    def length(self):
        return sum(d if k == 'line' else d * abs(t) for k, d, t in self.seg)


def disc(r, x=0.0, y=0.0):
    return dict(t=f'(circle {x} {y} {r})', a=math.pi * r * r, p=2 * math.pi * r, m=math.pi * r * r * x)


def box(w, h, x=0.0, y=0.0):
    a, b, c, d = x - w / 2, x + w / 2, y - h / 2, y + h / 2
    return dict(t=f'(path {a} {c} (line {b} {c}) (line {b} {d}) (line {a} {d}))', a=w * h, p=2 * (w + h), m=w * h * x)


def section(outer, *holes):
    return dict(t='(region ' + ' '.join(x['t'] for x in (outer, *holes)) + ')', a=outer['a'] - sum(h['a'] for h in holes), p=outer['p'] + sum(h['p'] for h in holes), m=outer['m'] - sum(h['m'] for h in holes))


ELBOW = lambda: Path(3, 2, 20).line(30).arc(12, 90).line(20)
CASES = [
    dict(name='straight bar', path=Path(0, 0, 0).line(40), sec=section(disc(4))),
    dict(name='one bend, round bar', path=ELBOW(), sec=section(disc(4))),
    dict(name='one bend, tube', path=ELBOW(), sec=section(disc(5), disc(4))),
    dict(name='right hand bend, tube', path=Path(0, 0, 0).line(25).arc(11, -75).line(18), sec=section(disc(5), disc(3.5))),
    dict(name='s bend, tube', path=Path(0, 0, 0).line(10).arc(15, 60).arc(15, -60).line(12), sec=section(disc(4), disc(3))),
    dict(name='starts and ends in arcs', path=Path(0, 0, 90).arc(14, 100).line(9).arc(20, -45), sec=section(disc(3))),
    dict(name='u bend, tube', path=Path(0, 0, 0).line(30).arc(9, 180).line(30), sec=section(disc(5), disc(4))),
    dict(name='serpentine of four u bends', path=Path(0, 0, 0).line(30).arc(8, 180).line(30).arc(8, -180).line(30).arc(8, 180).line(30).arc(8, -180).line(30), sec=section(disc(5), disc(4.2))),
    dict(name='flat strip on a bend', path=ELBOW(), sec=section(box(3, 14))),
    dict(name='square tube on an s bend', path=Path(0, 0, 0).line(10).arc(20, 45).arc(25, -90).line(5), sec=section(box(10, 10), box(8, 8))),
    dict(name='offset section keeps its side of the path', path=Path(0, 0, 0).line(20).arc(16, 90).line(20), sec=section(box(4, 6, 3, 2)), off=True),
    dict(name='strip with two holes', path=ELBOW(), sec=section(box(16, 8), disc(2, -4, 0), disc(2, 4, 0))),
    dict(name='on a tilted plane', path=ELBOW(), sec=section(disc(5), disc(4)), plane='4 -3 7 0.3 0.4 0.8660254037844386'),
    dict(name='on the front plane', path=ELBOW(), sec=section(disc(5), disc(4)), plane='xz'),
    dict(name='closed racetrack ring', path=Path(0, 0, 0).line(30).arc(12, 180).line(30).arc(12, 180), sec=section(disc(4)), closed=True),
    dict(name='section from a sketch', path=ELBOW(), sec=section(box(6, 6), disc(2)), own=True),
    dict(name='joins a flange', path=Path(0, 0, 0).line(30).arc(12, 90).line(20), sec=section(disc(5)), then=True),
]
BAD = [
    dict(name='a u bend whose legs overlap', path=Path(0, 0, 0).line(30).arc(6, 190).line(60), sec=section(disc(5)), why='path-too-close-to-itself'),
    dict(name='a path that crosses itself', path=Path(0, 0, 0).line(60).arc(10, 270).line(60), sec=section(disc(3)), why='path-too-close-to-itself'),
    dict(name='a bend tighter than the section', path=Path(0, 0, 0).line(30).arc(4, 90).line(30), sec=section(disc(5)), why='profile-reaches-path-turn-axis'),
    dict(name='a sharp corner', raw='(pt a 0 0 fixed) (pt b 30 0 fixed) (pt c 30 30 fixed) (trace a (line b) (line c))', sec=section(disc(3)), why='path-not-tangent-continuous'),
    dict(name='two outlines as a section', path=ELBOW(), sec=dict(t='(region (circle -4 0 2)) (region (circle 4 0 2))'), why='sweep-needs-one-outline'),
]


def named(sec):
    pts, rad = [], []

    def pt(x, y):
        pts.append(f'(pt s{len(pts)} {x} {y} fixed)')
        return f's{len(pts) - 1}'

    def rd(r):
        rad.append(f'(var w{len(rad)} {r}) (radius w{len(rad)} {r})')
        return f'w{len(rad) - 1}'
    t = re.sub(r'\(circle (\S+) (\S+) ([^\s()]+)\)', lambda m: f'(circle {pt(m[1], m[2])} {rd(m[3])})', sec)
    t = re.sub(r'\((path|line) ([^\s()]+) ([^\s()]+)', lambda m: f'({m[1]} {pt(m[2], m[3])}', t)
    return ' '.join(pts + rad) + ' ' + t


def build(f, c):
    names, body = c['raw'].split(' (trace') if 'raw' in c else ('', '')
    body = '(trace' + body
    if 'path' in c:
        names, body = c['path'].text('path' if c.get('closed') else 'trace', c.get('closed', False))
        body = f'(region {body})' if c.get('closed') else body
    pl = [f"(node 1 (plane {c['plane']}) (intent same 0 0 0 0))"] if 'plane' in c else []
    host = '(plane 1) ' if pl else ''
    edits = pl + [f'(node 2 (sketch {host}{names} {body}) (intent same 0 0 0 0))']
    if c.get('own'):
        edits.append(f"(node 3 (sketch {named(c['sec']['t'])}) (intent same 0 0 0 0))")
    ref = '(sketch 3)' if c.get('own') else c['sec']['t']
    R.run(f, 'new')
    a = R.run(f, 'apply', *edits)
    return a, R.run(f, 'apply', f'(node 50 (sweep (sketch 2) {ref}) (intent create any 0 1 any))')


def case(c):
    t0, bad = time.time(), []
    chk = lambda k, ok, why='': None if ok else bad.append(f'{k} {why}'.strip()[:600])
    v = area = None
    with tempfile.TemporaryDirectory(dir='/var/tmp') as d:
        f = os.path.join(d, 's.bcd')
        a, r = build(f, c)
        chk('commits', re.search(r'^committed', r, re.M), (a + r)[-600:])
        if bad:
            return dict(name=c['name'], ok=False, bad=bad)
        S, P = c['sec'], c['path']
        v = S['a'] * P.length() + (sum(s * t for s, t in [(S['m'], t) for k, _, t in P.seg if k == 'arc']))
        area = S['p'] * P.length() + (0 if c.get('closed') else 2 * S['a'])
        got = R.vol(R.run(f, 'eval'), 50)
        chk('volume is certified and holds the exact value', got[0] - 1e-9 * v <= v <= got[1] + 1e-9 * v and got[1] - got[0] < 1e-6 * v, f'{got} {v}')
        s = R.run(f, 'step', '50', os.path.join(d, 's.step'))
        q = R.occ(os.path.join(d, 's.step'))
        chk('another CAD kernel reads one valid solid of the same volume', q['valid'] and abs(q['v'] - v) < 2e-6 * v, f"{q} {v} {s[-200:]}")
        if not c.get('off') and 'a' in q:
            chk('and of the same area', abs(q['a'] - area) < 2e-6 * area, f"{q['a']} {area}")
        R.run(f, 'stl', '50', os.path.join(d, 's.stl'))
        w, tight = R.stl(os.path.join(d, 's.stl'))
        chk('mesh is closed and faces outward', tight and abs(w - v) < 0.03 * v, f'{tight} {w} {v}')
        txt = open(f).read()
        chk('the design keeps the link to the path', '(sweep (sketch 2)' in txt)
        if c.get('then'):
            j = R.run(f, 'apply', '(node 51 (box 6 30 30) (intent create any any 1 any))', '(node 52 (move 51 -5 -15 -15) (intent same any any any any))', '(node 60 (union 52 50) (intent add any any 1 any))')
            u, want = R.vol(R.run(f, 'eval'), 60), 5400 + v - S['a']
            chk('joins the flange', u and abs((u[0] + u[1]) / 2 - want) < 1e-6 * want, f'{u} {want} {j[-400:]}')
    return dict(name=c['name'], ok=not bad, bad=bad, volume=got, formula=v, area=area, seconds=round(time.time() - t0, 2))


def refusal(c):
    with tempfile.TemporaryDirectory(dir='/var/tmp') as d:
        a, r = build(os.path.join(d, 'r.bcd'), c)
    return dict(name=f"refuses {c['name']}", ok=bool(re.search(r'^committed', a, re.M)) and c['why'] in r and not re.search(r'^committed', r, re.M), out=(a + r)[-400:])


if __name__ == '__main__':
    pick = lambda xs: [c for c in xs if len(sys.argv) < 2 or c['name'] in sys.argv[1:]]
    with cf.ProcessPoolExecutor(6) as ex:
        rows = list(ex.map(case, pick(CASES))) + list(ex.map(refusal, pick(BAD)))
    for r in rows:
        print('pass' if r['ok'] else 'FAIL', r['name'], r.get('seconds', ''), '' if r['ok'] else r.get('bad') or r.get('out'))
    n = sum(r['ok'] for r in rows)
    if len(sys.argv) < 2:
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        json.dump(dict(binary=os.path.realpath(R.BIN), passed=n, total=len(rows), cases=rows), open(OUT, 'w'), indent=1)
    print(f'{n}/{len(rows)} pass')
    sys.exit(n != len(rows))
