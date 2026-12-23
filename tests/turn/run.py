import concurrent.futures as cf
import json
import math
import os
import re
import sys
import tempfile
import time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'mirror'))
import loft as L
import run as R

OUT = os.environ.get('TURN_OUT', os.path.join(R.ROOT, 'docs', 'receipts', 'turn', 'turn.json'))
F3 = {'xy': ((1, 0, 0), (0, 1, 0), (0, 0, 1)), 'yz': ((0, 1, 0), (0, 0, 1), (1, 0, 0)), 'xz': ((1, 0, 0), (0, 0, 1), (0, -1, 0))}
SHAPES = {
    'ring': (L.RECT(10, 0, 10, 30), 300.0, 15.0, 15.0, 20.0, (0, 30)),
    'on_axis': (L.RECT(0, 2, 12, 9), 108.0, 6.0, 6.5, 12.0, (2, 11)),
    'cord': (L.CIRC(20, 4, 5), math.pi * 25, 20.0, 4.0, 25.0, (-1, 9)),
    'tube': (L.RECT(10, 0, 10, 10) + ' ' + L.CIRC(15, 5, 2), 100 - 4 * math.pi, 15.0, 5.0, 20.0, (0, 10)),
    'two_rings': (' '.join(f'(pt {k}0 {x} 0 fixed) (pt {k}1 {x + 4} 0 fixed) (pt {k}2 {x + 4} 10 fixed) (pt {k}3 {x} 10 fixed) (region (path {k}0 (line {k}1) (line {k}2) (line {k}3) (line {k}0)))' for k, x in (('a', 10), ('b', 20))), 80.0, 17.0, 5.0, 24.0, (0, 10)),
    'ball': ('(pt a 0 -9 fixed) (pt b 0 9 fixed) (pt c 0 0 fixed) (region (path a (arc c 9 b ccw) (line a)))', math.pi * 81 / 2, 12 / math.pi, 0.0, 9.0, (-9, 9)),
    'point': ('(pt a 0 0 fixed) (pt b 8 0 fixed) (pt c 0 12 fixed) (region (path a (line b) (line c) (line a)))', 48.0, 8 / 3, 3.0, 8.0, (0, 12)),
}
CASES = [dict(shape=s, plane=p, deg=d) for s in SHAPES for p in F3 for d in (90, 180, 270, 360)] + [dict(shape=s, plane='xz', deg=d) for s in SHAPES for d in (12.5, 100, 225, 350)]


def props(stp):
    from OCP.STEPControl import STEPControl_Reader
    from OCP.GProp import GProp_GProps
    from OCP.BRepGProp import BRepGProp
    from OCP.BRepCheck import BRepCheck_Analyzer
    from OCP.Bnd import Bnd_Box
    from OCP.BRepBndLib import BRepBndLib
    r = STEPControl_Reader()
    r.ReadFile(stp)
    r.TransferRoots()
    s = r.OneShape()
    v, a, b = GProp_GProps(), GProp_GProps(), Bnd_Box()
    BRepGProp.VolumeProperties_s(s, v, 1e-9, True)
    BRepGProp.SurfaceProperties_s(s, a, 1e-9)
    BRepBndLib.AddOptimal_s(s, b, False, False)
    c = v.CentreOfMass()
    lo, hi = b.CornerMin(), b.CornerMax()
    x0, y0, z0, x1, y1, z1 = lo.X(), lo.Y(), lo.Z(), hi.X(), hi.Y(), hi.Z()
    return dict(valid=BRepCheck_Analyzer(s).IsValid(), v=v.Mass(), a=a.Mass(), c=[c.X(), c.Y(), c.Z()], b=[x0, x1, y0, y1, z0, z1])


def field(text, nd, k):
    return [float(x) for x in re.findall(r'-?\d+(?:\.\d+)?(?:e[+-]?\d+)?', re.search(rf'^node {nd}: ok .*?{k}=((?:x?\[[^\]]*\])+)', text, re.M)[1])]


def case(c):
    t0, bad = time.time(), []
    g, area, rc, zc, rmax, zr = SHAPES[c['shape']]
    u, y, n = F3[c['plane']]
    w = math.radians(c['deg'])
    chk = lambda k, ok, why='': None if ok else bad.append(f'{k} {why}'.strip()[:500])
    name = f"{c['shape']}_{c['plane']}_{c['deg']}"
    with tempfile.TemporaryDirectory(dir='/var/tmp') as d:
        f = os.path.join(d, 't.bcd')
        R.run(f, 'new')
        r = R.run(f, 'apply', L.PL(1, c['plane']), f'(node 2 (sketch (plane 1) {g}) (intent same 0 0 0 0))' if g.startswith('(pt') else L.SK(2, '(plane 1)', g), f"(node 3 (revolve (sketch 2) {c['deg']}) (intent create any any any any))")
        if not re.search(r'^committed', r, re.M):
            return dict(name=name, ok=False, bad=[r[-500:]])
        R.run(f, 'step', '3', os.path.join(d, 't.step'))
        q, e = props(os.path.join(d, 't.step')), R.run(f, 'eval')
        v, a, b = field(e, 3, 'volume'), field(e, 3, 'area'), field(e, 3, 'bbox')
        chk('another CAD kernel reads a valid solid', q['valid'])
        want = area * rc * w
        chk('volume follows Pappus', v[0] - 1e-9 * want <= want <= v[1] + 1e-9 * want and abs(q['v'] - want) < 1e-6 * want, f"{v} {want} {q['v']}")
        chk('area agrees with the other kernel', a[0] - 1e-6 * a[1] <= q['a'] <= a[1] * (1 + 1e-6), f"{a} {q['a']}")
        chk('bounding box agrees with the other kernel', all(abs(p - s) < 1e-4 for p, s in zip(b, q['b'])), f"{b} {q['b']}")
        spun = []
        for ax, dg in (('x', 30), ('y', 25), ('z', 45)):
            R.run(f, 'apply', f'(node {10 + len(spun)} (rotate 3 {ax} {dg}) (intent same any any any any))')
            nd = 10 + len(spun)
            R.run(f, 'step', str(nd), os.path.join(d, f's{nd}.step'))
            k, o = field(R.run(f, 'eval'), nd, 'bbox'), props(os.path.join(d, f's{nd}.step'))['b']
            spun.append((ax, k, o))
        chk('turned on each axis the box still touches the part', all(abs(p - s) < 1e-4 for _, k, o in spun for p, s in zip(k, o)), str(spun))
        if c['deg'] == 360:
            chk('it turns about the vertical axis of the sketch', all(abs(q['c'][k] - zc * y[k]) < 1e-5 for k in range(3)), str(q['c']))
        if c['deg'] == 90:
            lo = [min(0, u[k] * rmax) + min(0, -n[k] * rmax) + min(y[k] * zr[0], y[k] * zr[1]) for k in range(3)]
            hi = [max(0, u[k] * rmax) + max(0, -n[k] * rmax) + max(y[k] * zr[0], y[k] * zr[1]) for k in range(3)]
            chk('it starts at the sketch and goes away from its normal', all(q['b'][2 * k] > lo[k] - 1e-4 and q['b'][2 * k + 1] < hi[k] + 1e-4 for k in range(3)), f"{q['b']} {lo} {hi}")
    return dict(name=name, ok=not bad, bad=bad, volume=v, area=a, other=q, seconds=round(time.time() - t0, 2))


if __name__ == '__main__':
    with cf.ProcessPoolExecutor(8) as ex:
        rows = list(ex.map(case, CASES))
    for r in rows:
        if not r['ok']:
            print('FAIL', r['name'], r['bad'])
    n = sum(r['ok'] for r in rows)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    json.dump(dict(binary=os.path.realpath(R.BIN), passed=n, total=len(rows), cases=rows), open(OUT, 'w'), indent=1)
    print(f'{n}/{len(rows)} pass')
    sys.exit(n != len(rows))
