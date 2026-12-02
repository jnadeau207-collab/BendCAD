import json
import math
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'e2e-report.json')
ART = os.path.join(HERE, 'artifacts')
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
WORK = '/tmp/bc-e2e-c164'
RESULTS = []
IC = '(intent create any any any any)'
ID = '(intent remove any any any any)'
IS = '(intent same any any any any)'
NUM = r'(-?[0-9.]+(?:e-?[0-9]+)?)'


def wsl(*args, timeout=1800):
    t = time.time()
    pre = ['wsl.exe', '-e'] if os.name == 'nt' else []
    env = dict(os.environ, MSYS_NO_PATHCONV='1', BEND_NO_TELEMETRY='1')
    r = subprocess.run([*pre, *args], capture_output=True, text=True, timeout=timeout, env=env)
    return r.stdout + r.stderr, time.time() - t


def cli(design, *args):
    return wsl(BIN, f'{WORK}/{design}', *args)


def fresh(design, *edits):
    cli(design, 'new')
    return cli(design, 'apply', *edits)


def record(name, ok, **info):
    RESULTS.append(dict(name=name, ok=bool(ok), **info))
    print(('PASS ' if ok else 'FAIL ') + name, {k: v for k, v in info.items() if not ok})


def sheet(t, w, l0, bends):
    return f'(sheet {t!r} {w!r} {l0!r} ' + ' '.join(f'({d} {r!r} {l!r})' for d, r, l in bends) + ')'


def oracle(t, w, l0, bends, k=0.5):
    dirs = [(1, 0), (0, 1), (-1, 0), (0, -1)]
    x = y = 0.0
    d = 0
    pts = []
    legs = [l0] + [l for _, _, l in bends]
    for i, l in enumerate(legs):
        dx, dy = dirs[d]
        nx, ny = dirs[(d + 1) % 4]
        pts += [(x, y), (x + t * nx, y + t * ny)]
        x, y = x + l * dx, y + l * dy
        pts += [(x, y), (x + t * nx, y + t * ny)]
        if i < len(bends):
            up, r = bends[i][0] == 'up', bends[i][1]
            rho = r + t if up else r
            s = 1 if up else -1
            cx, cy = x + s * rho * nx, y + s * rho * ny
            for a in range(0, 91, 5):
                for rr in (r, r + t):
                    th = math.radians(a)
                    ux, uy = -s * nx, -s * ny
                    vx, vy = dx, dy
                    pts.append((cx + rr * (math.cos(th) * ux + math.sin(th) * vx), cy + rr * (math.cos(th) * uy + math.sin(th) * vy)))
            x, y = cx + rho * dx, cy + rho * dy
            d = (d + 1) % 4 if up else (d + 3) % 4
    area = t * sum(legs) + sum(math.pi / 4 * t * (2 * r + t) for _, r, _ in bends)
    dev = sum(legs) + sum(math.pi / 2 * (r + k * t) for _, r, _ in bends)
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    return dict(vol=area * w, dev=dev, bbox=(min(xs), max(xs), min(ys), max(ys)), legs=legs)


def mass_vol(design, node):
    out, _ = cli(design, 'mass', str(node), '0')
    m = re.search(r'volume=\[' + NUM + ', ' + NUM + r'\]', out)
    return (float(m.group(1)), float(m.group(2))) if m else None, out


def bbox(design, node):
    out, _ = cli(design, 'measure', str(node))
    m = re.search(r'bbox=\[' + NUM + ', ' + NUM + r'\]x\[' + NUM + ', ' + NUM + r'\]x\[' + NUM + ', ' + NUM + r'\]', out)
    return [float(v) for v in m.groups()] if m else None, out


def flat(design, node, klo, khi, dxf=None):
    args = ['flat', str(node), repr(klo), repr(khi)] + ([f'{WORK}/{dxf}'] if dxf else [])
    out, dt = cli(design, *args)
    return out, dt


def fetch(name):
    os.makedirs(ART, exist_ok=True)
    dst = os.path.join(ART, name)
    o, _ = wsl('cat', f'{WORK}/{name}')
    open(dst, 'w', encoding='utf-8', newline='\n').write(o)
    return dst


def dxf_check(path, dev, w):
    import ezdxf
    doc = ezdxf.readfile(path)
    aud = doc.audit()
    msp = doc.modelspace()
    cut = [e for e in msp if e.dxftype() == 'LINE' and e.dxf.layer == 'CUT']
    bend = [e for e in msp if e.dxftype() == 'LINE' and e.dxf.layer == 'BEND']
    ends = {}
    q = lambda p: (round(p[0], 4), round(p[1], 4))
    for e in cut:
        for p in (e.dxf.start, e.dxf.end):
            ends[q(p)] = ends.get(q(p), 0) + 1
    odd = [p for p, n in ends.items() if n % 2]
    inside = all(-1e-6 <= p[0] <= dev + 1e-6 and -1e-6 <= p[1] <= w + 1e-6 for e in cut for p in (e.dxf.start, e.dxf.end))
    return dict(audit_errors=len(aud.errors), cut=len(cut), bend=len(bend), open_ends=len(odd), inside=inside, cut_lines=[(tuple(e.dxf.start)[:2], tuple(e.dxf.end)[:2]) for e in cut])


def loops(lines, tol=1e-4):
    import itertools
    q = lambda p: (round(p[0] / tol), round(p[1] / tol))
    adj = {}
    for a, b in lines:
        adj.setdefault(q(a), []).append((q(b), b))
        adj.setdefault(q(b), []).append((q(a), a))
    seen, out = set(), []
    for a, b in lines:
        if (q(a), q(b)) in seen:
            continue
        loop = [a]
        cur, prev = q(b), q(a)
        seen.add((q(a), q(b)))
        seen.add((q(b), q(a)))
        pts = [a, b]
        for _ in range(100000):
            nxt = [n for n in adj.get(cur, []) if n[0] != prev and (cur, n[0]) not in seen]
            if not nxt:
                break
            seen.add((cur, nxt[0][0]))
            seen.add((nxt[0][0], cur))
            prev, cur = cur, nxt[0][0]
            pts.append(nxt[0][1])
            if cur == q(a):
                break
        out.append(pts)
    return out


def poly_area(p):
    return 0.5 * sum(p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1] for i in range(len(p)))


def j_profile_volume():
    for name, (t, w, l0, bends) in {
        'awkward_c': (1.5, 37.7, 123.4, [('up', 2.1, 7.3), ('up', 1.9, 33.33)]),
        'z': (2.0, 20.0, 30.0, [('up', 3.0, 15.0), ('down', 2.5, 22.0)]),
        'hat': (1.2, 25.0, 15.0, [('up', 1.2, 20.0), ('down', 1.5, 30.0), ('down', 1.5, 20.0), ('up', 1.2, 15.0)]),
        'flat': (3.0, 30.0, 80.0, []),
    }.items():
        out, _ = fresh(f'{name}.bcd', f'(node 1 {sheet(t, w, l0, bends)} {IC})')
        o = oracle(t, w, l0, bends)
        vol, raw = mass_vol(f'{name}.bcd', 1)
        bb, rawb = bbox(f'{name}.bcd', 1)
        ok_v = vol is not None and abs(0.5 * (vol[0] + vol[1]) / o['vol'] - 1) < 1e-9 and vol[0] <= o['vol'] * (1 + 1e-12) and vol[1] >= o['vol'] * (1 - 1e-12)
        ok_b = bb is not None and all(abs(a - b) < 1e-6 for a, b in zip(bb[:4], o['bbox'])) and abs(bb[4]) < 1e-9 and abs(bb[5] - w) < 1e-9
        record(f'sheet.{name}.commits_volume_bbox', 'committed' in out and ok_v and ok_b, volume=vol, want=o['vol'], bbox=bb, want_bbox=o['bbox'], raw=(out + raw)[-600:])
        fo, _ = flat(f'{name}.bcd', 1, 0.3, 0.5)
        m = re.search(r'developed \[' + NUM + ', ' + NUM + r'\] certified', fo)
        lo, hi = oracle(t, w, l0, bends, 0.3)['dev'], oracle(t, w, l0, bends, 0.5)['dev']
        record(f'flat.{name}.developed_zone', m is not None and float(m.group(1)) <= lo * (1 + 1e-12) and float(m.group(2)) >= hi * (1 - 1e-12) and float(m.group(1)) >= lo * (1 - 1e-9),
               got=m.groups() if m else None, want=(lo, hi), raw=fo[-500:])


def j_faces_convexity():
    t, r = 2.0, 3.0
    out, _ = fresh('zf.bcd', f'(node 1 {sheet(t, 20.0, 30.0, [("up", r, 15.0), ("down", r, 22.0)])} {IC})')
    fo, _ = cli('zf.bcd', 'faces', '1', '-f')
    cyl = re.findall(r'(n1\.c0\.wall\.(\d+)\.0) cylinder.*?radius=\[' + NUM + r', ' + NUM + r'\].*?(convex|concave)', fo)
    got = {int(s): (float(a), cv) for _, s, a, b, cv in cyl}
    want = {1: (r + t, 'convex'), 3: (r, 'concave'), 9: (r, 'concave'), 7: (r + t, 'convex')}
    record('sheet.z.face_names_radii_convexity', 'committed' in out and got == want, got=got, want=want, raw=fo[-900:])


def j_refusals():
    cases = {
        'self_cross': (sheet(1.0, 10.0, 20.0, [('up', 1.0, 20.0), ('up', 1.0, 20.0), ('up', 1.0, 20.0), ('up', 1.0, 40.0)]), 'sheet-profile-invalid'),
        'neg_t': (sheet(-1.0, 10.0, 20.0, []), 'sheet-needs-positive-sizes'),
        'zero_leg': (sheet(1.0, 10.0, 20.0, [('up', 1.0, 0.0)]), 'sheet-needs-positive-sizes'),
        'tight': (sheet(2.0, 10.0, 20.0, [('up', 1.5, 10.0)]), 'bend-radius-too-tight'),
        'many': (sheet(1.0, 10.0, 20.0, [('up' if i % 2 == 0 else 'down', 1.0, 5.0) for i in range(33)]), 'sheet-too-many-bends'),
    }
    for name, (op, why) in cases.items():
        out, _ = fresh(f'r_{name}.bcd', f'(node 1 {op} {IC})')
        record(f'sheet.refuse.{name}', why in out and 'rejected' in out, raw=out[-400:])


def j_unfold_hole_relief():
    t, w = 2.0, 40.0
    bends = [('up', 2.0, 30.0), ('up', 2.0, 25.0)]
    l0 = 50.0
    base = sheet(t, w, l0, bends)
    edits = [f'(node 1 {base} {IC})',
             f'(node 2 (holes 1 (face 1 n1.c0.wall.2.0) through (clearance M6 12 20)) {ID})',
             f'(node 3 (box 20 20 12) {IC})', '(node 4 (move 3 44 -5 28 0) (intent same 0 0 1 0))', f'(node 5 (difference 2 4) {ID})']
    out, _ = fresh('u.bcd', *edits)
    fo, dt = flat('u.bcd', 5, 0.4, 0.4, 'u.dxf')
    path = fetch('u.dxf')
    o = oracle(t, w, l0, bends, 0.4)
    c = dxf_check(path, o['dev'], w) if os.path.exists(path) and os.path.getsize(path) > 0 else None
    record('unfold.outline_closed_audit_inside', 'committed' in out and 'wrote' in fo and c is not None and c['audit_errors'] == 0 and c['open_ends'] == 0 and c['inside'] and c['bend'] == 2,
           check={k: v for k, v in (c or {}).items() if k != 'cut_lines'}, raw=(out[-300:] + fo[-800:]), seconds=dt)
    m = re.search(r'area\*T=' + NUM + r' volume=\[' + NUM + ', ' + NUM + r'\] rel=' + NUM, fo)
    record('unfold.area_times_t_matches_volume', m is not None and float(m.group(4)) < 2e-3, got=m.groups() if m else None, raw=fo[-600:])
    if c:
        ls = loops(c['cut_lines'])
        ff, _ = cli('u.bcd', 'faces', '1', '-f')
        fm = re.search(r'n1\.c0\.wall\.2\.0 plane loops=\d+ frame o=\(([^)]*)\) x=\(([^)]*)\) y=\(([^)]*)\)', ff)
        o_, x_, y_ = ([float(v) for v in g.split(',')] for g in fm.groups()) if fm else ([0, 0, 0], [0, 0, 0], [0, 0, 0])
        world = [o_[i] + 12.0 * x_[i] + 20.0 * y_[i] for i in range(3)]
        p1 = (l0 + 2.0 + t, 2.0 + t)
        u_hole = l0 + math.pi / 2 * (2.0 + 0.4 * t) + (world[1] - p1[1])
        holes = [p for p in ls if len(p) > 8 and max(x for x, _ in p) - min(x for x, _ in p) < 10]
        cen = [(sum(x for x, _ in p) / len(p), sum(y for _, y in p) / len(p)) for p in holes]
        record('unfold.hole_lands_at_developed_position', fm is not None and abs(world[0] - p1[0]) < 1e-9 and len(cen) == 1 and abs(cen[0][0] - u_hole) < 0.05 and abs(cen[0][1] - world[2]) < 0.05,
               centres=cen, want=(u_hole, world[2]), hole_world=world)


def j_not_through_and_placed():
    out, _ = fresh('cs.bcd', f'(node 1 {sheet(3.0, 30.0, 40.0, [("up", 3.0, 30.0)])} {IC})',
                   f'(node 2 (holes 1 (face 1 n1.c0.wall.0.0) through (countersink M5 20 15)) {ID})', '(node 3 (move 2 5 0 0 0) (intent same 0 0 1 1))')
    fo, _ = flat('cs.bcd', 2, 0.4, 0.4, 'cs.dxf')
    nt = re.search(r'not-through:(.*)', fo)
    record('unfold.countersink_listed', 'committed' in out and nt is not None and len(nt.group(1).split()) >= 1, raw=fo[-600:])
    fp, _ = flat('cs.bcd', 3, 0.4, 0.4, 'cs3.dxf')
    record('unfold.placed_refused', 'flat-dxf-placed' in fp, raw=fp[-300:])


def j_param_edit():
    out, _ = fresh('pe.bcd', '(param L 50)', f'(node 1 (sheet 2 20 L (up 2 L)) {IC})')
    a, _ = flat('pe.bcd', 1, 0.5, 0.5)
    cli('pe.bcd', 'apply', '(param L 70)')
    b, _ = flat('pe.bcd', 1, 0.5, 0.5)
    da = re.search(r'developed \[' + NUM, a)
    db = re.search(r'developed \[' + NUM, b)
    record('flat.param_edit_propagates', da is not None and db is not None and abs(float(db.group(1)) - float(da.group(1)) - 40.0) < 1e-9, a=a[-300:], b=b[-300:])


def j_step_occt():
    t, w, l0, bends = 1.5, 37.7, 123.4, [('up', 2.1, 7.3), ('up', 1.9, 33.33)]
    fresh('st.bcd', f'(node 1 {sheet(t, w, l0, bends)} {IC})')
    so, _ = cli('st.bcd', 'step', '1', f'{WORK}/st.stp')
    code = ('from build123d import import_step\n'
            f's=import_step("{WORK}/st.stp")\n'
            'print(len(s.solids()), s.solids()[0].volume)\n')
    o, _ = wsl('python3', '-c', code)
    want = oracle(t, w, l0, bends)['vol']
    try:
        n, v = o.split()[-2:]
        ok = int(n) == 1 and abs(float(v) / want - 1) < 1e-7
    except ValueError:
        ok = False
    record('sheet.step_occt_volume', ok, occt=o[-300:], want=want, raw=so[-300:])


def j_mcp_parity():
    srv = os.path.join(HERE, '..', '..', 'tools', 'mcp', 'bendcad-mcp.mjs')
    msgs = [dict(method='initialize', params=dict(protocolVersion='2024-11-05')), dict(method='tools/list'),
            dict(method='tools/call', params=dict(name='flat_pattern', arguments=dict(design=f'{WORK}/u.bcd', node=5, klo=0.4, khi=0.4, dxf=f'{WORK}/um.dxf')))]
    text = ''.join(json.dumps(dict(jsonrpc='2.0', id=i + 1, **m)) + chr(10) for i, m in enumerate(msgs))
    r = subprocess.run(['node', srv], input=text, capture_output=True, text=True, timeout=1800, env=dict(os.environ, BENDCAD_BIN=BIN))
    rs = {x['id']: x for x in map(json.loads, r.stdout.strip().splitlines())}
    names = [t['name'] for t in rs[2]['result']['tools']] if 2 in rs else []
    body = rs[3]['result']['content'][0]['text'] if 3 in rs else ''
    fo, _ = flat('u.bcd', 5, 0.4, 0.4, 'um.dxf')
    record('mcp.flat_pattern_dxf_parity', all(n in names for n in ('flat_pattern', 'fasten', 'forced', 'load')) and body.strip() == fo.strip() and 'wrote' in body,
           tools=[n for n in ('flat_pattern', 'fasten', 'forced', 'load') if n in names], mcp=body[-300:], cli=fo[-300:])


def main():
    wsl('rm', '-rf', WORK)
    wsl('mkdir', '-p', WORK)
    j_profile_volume()
    j_faces_convexity()
    j_refusals()
    j_unfold_hole_relief()
    j_not_through_and_placed()
    j_param_edit()
    j_step_occt()
    j_mcp_parity()
    rep = dict(binary=BIN, passed=sum(r['ok'] for r in RESULTS), total=len(RESULTS), results=RESULTS)
    json.dump(rep, open(OUT, 'w', encoding='utf-8'), indent=1)
    print(rep['passed'], '/', rep['total'])
    sys.exit(0 if rep['passed'] == rep['total'] else 1)


if __name__ == '__main__':
    main()
