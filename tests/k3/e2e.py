import json
import math
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'e2e-report.json')
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
WORK = '/tmp/bc-e2e-k3'
RESULTS = []
PI = math.pi

IC = '(intent create any any any any)'
IS = '(intent same any any any any)'
IA = '(intent add any any any any)'
ID = '(intent remove any any any any)'
NUM = r'(-?[0-9.]+(?:e-?[0-9]+)?)'
DISC_3D = {(2, 0): 9954.5388, (0, 1): 16568.5839, (3, 0): 22048.9423}
IVR = r'\[' + NUM + r', ' + NUM + r'\]'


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


def moments(design, node):
    out, dt = cli(design, 'mass', str(node))
    m = re.search(r'moments volume=' + IVR + r' centroid ' + IVR + 'x' + IVR + 'x' + IVR + r' inertia-centroid ' +
                  ' '.join([IVR] * 6) + r' status=certified', out)
    if not m:
        return None, out, dt
    g = [float(x) for x in m.groups()]
    ivs = [(g[i], g[i + 1]) for i in range(0, len(g), 2)]
    return dict(vol=ivs[0], c=ivs[1:4], i=ivs[4:10]), out, dt


def has(iv, x, rel=0.0):
    tol = rel * max(1.0, abs(x))
    return iv is not None and iv[0] - tol <= x <= iv[1] + tol


def tight(iv, x, rel, scale=1.0):
    return has(iv, x) and iv[1] - iv[0] <= rel * max(scale, abs(x))


def all_tight(mo, vol, c, ii, rel):
    big = max(abs(v) for v in ii[:3])
    return (mo is not None and tight(mo['vol'], vol, rel) and all(tight(mo['c'][k], c[k], rel) for k in range(3))
            and all(tight(mo['i'][k], ii[k], rel, big) for k in range(6)))


def closed(name, design, edits, node, vol, c, ii, rel=1e-9):
    out, _ = fresh(design, *edits)
    mo, raw, dt = moments(design, node)
    record(name, 'committed' in out and all_tight(mo, vol, c, ii, rel), got=mo, want=dict(vol=vol, c=c, i=ii),
           seconds=dt, raw=raw[-400:])


def occt(stp):
    code = ('from build123d import import_step\n'
            f's=import_step("{stp}")\n'
            'so=s.solids()[0]\n'
            'from OCP.GProp import GProp_GProps\n'
            'from OCP.BRepGProp import BRepGProp\n'
            'g=GProp_GProps()\n'
            'BRepGProp.VolumeProperties_s(so.wrapped,g,1e-12,True)\n'
            'c=g.CentreOfMass()\n'
            'm=g.MatrixOfInertia()\n'
            'print(g.Mass(),c.X(),c.Y(),c.Z(),m.Value(1,1),m.Value(2,2),m.Value(3,3),m.Value(1,2),m.Value(1,3),m.Value(2,3))\n')
    out, _ = wsl('python3', '-c', code)
    try:
        return [float(x) for x in out.split()[-10:]]
    except ValueError:
        return None


def against_occt(name, design, edits, node, rel):
    out, _ = fresh(design, *edits)
    mo, raw, dt = moments(design, node)
    cli(design, 'step', str(node), f'{WORK}/{design}.stp')
    o = occt(f'{WORK}/{design}.stp')
    ok = mo is not None and o is not None and has(mo['vol'], o[0], rel) and all(has(mo['c'][k], o[1 + k], rel) for k in range(3))
    if ok:
        want_i = [o[4], o[5], o[6], o[7], o[8], o[9]]
        ok = all(has(mo['i'][k], want_i[k], rel) for k in range(6))
    record(name, 'committed' in out and ok, got=mo, occt=o, seconds=dt, raw=raw[-400:])


def bal(design, node, axis, rpm, g):
    out, dt = cli(design, 'balance', str(node), *[repr(float(x)) for x in axis], repr(float(rpm)), repr(float(g)))
    m = re.search(r'balance mass=' + IVR + r' kg offset=' + IVR + r' mm residual=' + IVR + r' g\.mm permissible=' + IVR +
                  r' g\.mm .*?products=' + IVR + r' kg\.mm2 (within|exceeds|undecided) status=(\w+)', out)
    if not m:
        return None, out
    g_ = m.groups()
    iv = lambda k: (float(g_[2 * k]), float(g_[2 * k + 1]))
    return dict(m=iv(0), e=iv(1), u=iv(2), up=iv(3), pr=iv(4), verdict=g_[10], status=g_[11]), out


def balance():
    rho, rpm, g = 2700.0, 2900.0, 2.5
    w = rpm * 2 * PI / 60
    ad = PI * 50 * 50
    out, _ = fresh('bd.bcd', f'(node 1 (cylinder 50 10) {IC})', '(node 2 (move 1 0.005 0 0 0) (intent same 0 0 1 0))',
                   f'(material 2 6082-T6 {rho} 0.0000234)')
    b, raw = bal('bd.bcd', 2, [0, 0, 0, 0, 0, 1], rpm, g)
    mk = ad * 10 * rho * 1e-9
    record('balance.offset_disc', 'committed' in out and b is not None and has(b['e'], 0.005, 1e-9) and has(b['m'], mk, 1e-9)
           and has(b['u'], mk * 1000 * 0.005, 1e-9) and has(b['up'], mk * 1000 * g / w, 1e-9) and b['verdict'] == 'within'
           and b['status'] == 'certified' and b['pr'][1] <= 1e-4 * mk * 2500, got=b, raw=raw[-400:])
    ah = PI * 5 * 5
    e = ah * 20 / (ad - ah)
    out, _ = fresh('bh.bcd', f'(node 1 (cylinder 50 10) {IC})',
                   f'(node 2 (pocket 1 (face 1 0 top) through (region (circle 20 0 5))) {ID})', f'(material 2 6082-T6 {rho} 0.0000234)')
    b, raw = bal('bh.bcd', 2, [0, 0, 0, 0, 0, 1], rpm, g)
    mk = (ad - ah) * 10 * rho * 1e-9
    record('balance.drilled_disc', 'committed' in out and b is not None and has(b['e'], e, 1e-7) and has(b['u'], mk * 1000 * e, 1e-7)
           and b['verdict'] == 'exceeds' and b['status'] == 'certified' and b['pr'][0] <= 1e-9 * mk * 2500, got=b, want_e=e, raw=raw[-400:])
    o, _ = cli('bh.bcd', 'balance', '2', '0', '0', '0', '0', '0', '0', '2900', '2.5')
    o2, _ = cli('bd.bcd', 'balance', '1', '0', '0', '0', '0', '0', '1', '2900', '2.5')
    record('balance.refusals', 'non-zero axis' in o and 'node-has-no-material' in o2, axis=o[-200:], nomat=o2[-200:])


def rotor_run(spec):
    out, _ = cli('b.bcd', 'rotor', spec)
    rs = [(float(m.group(1)), float(m.group(2)), float(m.group(3)))
          for m in re.finditer(r'rpm=' + IVR + r' extrapolated=' + NUM, out)]
    return rs, out


def kap(nu):
    return 6 * (1 + nu) / (7 + 6 * nu)


def ss_timo(L, D, E, nu, rho, n):
    A, I, G = PI * D * D / 4, PI * D ** 4 / 64, E / (2 * (1 + nu))
    k = n * PI / L
    rt = rho * 1e-12
    a = rt * rt * I / (kap(nu) * G)
    b = -(rt * A + rt * I * k * k * (1 + E / (kap(nu) * G)))
    c = E * I * k ** 4
    w2 = (-b - math.sqrt(b * b - 4 * a * c)) / (2 * a)
    return math.sqrt(w2) * 60 / (2 * PI)


def within(r, x):
    return r is not None and r[0] - 1e-6 * abs(x) <= x <= r[1] + 1e-6 * abs(x) and abs(r[2] - x) <= 1e-4 * abs(x)


def rotor():
    E, nu, rho, K = 210000.0, 0.3, 7850.0, 1e13
    for name, L, D in (('rotor.pinned_slender', 1000.0, 20.0), ('rotor.pinned_thick', 200.0, 50.0)):
        rs, out = rotor_run(f'(rotor (seg {L} {D} 0 {E} {nu} {rho}) (brg 0 {K} 0) (brg {L} {K} 0) (n 8) (modes 2))')
        want = [ss_timo(L, D, E, nu, rho, 1), ss_timo(L, D, E, nu, rho, 2)]
        record(name, len(rs) == 2 and all(within(r, w) for r, w in zip(rs, want)), got=rs, want=want, raw=out[-500:])
    L, D, m = 500.0, 20.0, 10.0
    A, I, G = PI * D * D / 4, PI * D ** 4 / 64, E / (2 * (1 + nu))
    delta = L ** 3 / (48 * E * I) + L / (4 * kap(nu) * G * A)
    wj = math.sqrt(1 / (m * 1e-3 * delta)) * 60 / (2 * PI)
    rs, out = rotor_run(f'(rotor (seg {L/2} {D} 0 {E} {nu} 1e-6) (seg {L/2} {D} 0 {E} {nu} 1e-6) (brg 0 {K} 0) (brg {L} {K} 0) (disc {L/2} {m} 0) (n 4) (modes 1))')
    record('rotor.jeffcott', len(rs) == 1 and within(rs[0], wj), got=rs, want=wj, raw=out[-400:])
    L, D, m, jd = 150.0, 30.0, 5.0, 1e4
    A, I = PI * D * D / 4, PI * D ** 4 / 64
    ph = 12 * E * I / (kap(nu) * G * A * L * L)
    f = E * I / ((1 + ph) * L ** 3)
    k11, k12, k22 = 12 * f, -6 * L * f, (4 + ph) * L * L * f
    mm, jj = m * 1e-3, jd * 1e-3
    a, b, c = mm * jj, -(k11 * jj + k22 * mm), k11 * k22 - k12 * k12
    w1 = math.sqrt((-b - math.sqrt(b * b - 4 * a * c)) / (2 * a)) * 60 / (2 * PI)
    rs, out = rotor_run(f'(rotor (seg {L} {D} 0 {E} {nu} 1e-6) (brg 0 {K} {K * 1e4}) (disc {L} {m} {jd}) (n 4) (modes 1))')
    record('rotor.overhung_disc', len(rs) == 1 and within(rs[0], w1), got=rs, want=w1, raw=out[-400:])
    for tag, jp in (('half', 0.5 * jd), ('thin', 2.0 * jd)):
        je = (jd - jp) * 1e-3
        a, b, c = mm * je, -(k11 * je + k22 * mm), k11 * k22 - k12 * k12
        roots = [(-b + sg * math.sqrt(b * b - 4 * a * c)) / (2 * a) for sg in (1, -1)]
        wf = math.sqrt(min(x for x in roots if x > 0)) * 60 / (2 * PI)
        rs, out = rotor_run(f'(rotor (seg {L} {D} 0 {E} {nu} 1e-6) (brg 0 {K} {K * 1e4}) (disc {L} {m} {jd} {jp}) (whirl forward) (n 4) (modes 1))')
        record(f'rotor.forward_whirl_{tag}', len(rs) == 1 and within(rs[0], wf) and 'whirl=forward-synchronous' in out, got=rs, want=wf, raw=out[-400:])
    rs, out = rotor_run(f'(rotor (seg {L} {D} 0 {E} {nu} 1e-6) (brg 0 {K} {K * 1e4}) (disc {L} {m} {jd} {2 * jd}) (n 4) (modes 1))')
    record('rotor.polar_inertia_needs_whirl', len(rs) == 1 and within(rs[0], w1) and 'whirl=' not in out, got=rs, want=w1, raw=out[-400:])
    o, _ = cli('b.bcd', 'rotor', '(rotor (seg 100 20 0 210000 0.3 7850) (disc 50 1 0) (brg 0 1e9 0))')
    o2, _ = cli('b.bcd', 'rotor', f'(rotor (seg {L} {D} 0 {E} {nu} 1e-6) (brg 0 {K} {K * 1e4}) (disc {L} {m} {jd} -1) (whirl forward) (n 4) (modes 1))')
    o3, _ = cli('b.bcd', 'rotor', f'(rotor (seg {L} {D} 0 {E} {nu} 1e-6) (brg 0 {K} {K * 1e4}) (disc {L} {m} {jd}) (whirl backward) (n 4) (modes 1))')
    record('rotor.refusal_off_node', 'error invalid-input | rotor' in o and 'error invalid-input | rotor' in o2 and 'error invalid-input | rotor' in o3,
           raw=o[-300:], neg_jp=o2[-300:], backward=o3[-300:])


def fem_lines(out, key):
    return [(float(m.group(1)), float(m.group(2)), float(m.group(3)), float(m.group(4)), float(m.group(5)), m.group(6))
            for m in re.finditer(key + r' ?\[' + NUM + ', ' + NUM + ', ' + NUM + r'\] est=' + NUM + ' bound=' + NUM + r' status=(\S+)', out)]


def lamb(E, nu, rho, a, x):
    cs = math.sqrt(E / (2 * (1 + nu)) / (rho * 1e-12))
    return x * cs / (2 * PI * a)


def fem():
    E, nu, rho = 200000.0, 0.3, 7850.0
    out, _ = fresh('fs.bcd', f'(node 1 (sphere 10) {IC})', f'(material 1 steel {rho} 0.000012 {E} {nu})')
    o, dt = wsl(BIN, f'{WORK}/fs.bcd', 'modes', '1', '10', '4', timeout=7200)
    ms = fem_lines(o, r'mode \d+ hz=')
    want = [lamb(E, nu, rho, 10.0, 2.501133)] * 5 + [lamb(E, nu, rho, 10.0, 2.646217)] * 5
    record('modes.free_sphere_lamb', 'committed' in out and len(ms) == 10 and 'rigid=6' in o
           and all(abs(m[3] - w) <= m[4] and m[4] <= 2e-3 * w for m, w in zip(ms, want)),
           got=[(m[2], m[3], m[4]) for m in ms], want=want, seconds=dt, raw=o[-900:])
    o, dt = wsl(BIN, f'{WORK}/fs.bcd', 'spin', '1', '60000', '4', '0', '0', '0', '0', '0', '1', '0', timeout=7200)
    wk = fem_lines(o, 'work_nmm')
    exact = 1.4629528959588416
    record('spin.free_sphere_chree', len(wk) == 1 and abs(wk[0][3] - exact) <= wk[0][4] and wk[0][4] <= 1e-3 * exact
           and all(x <= exact * (1 + 1e-9) for x in wk[0][:3]), got=wk, want=exact, seconds=dt, raw=o[-900:])
    out, _ = fresh('fn.bcd', f'(node 1 (sphere 10) {IC})', f'(material 1 steel {rho} 0.000012)')
    o1, _ = cli('fn.bcd', 'modes', '1', '5', '3')
    o2, _ = cli('fs.bcd', 'modes', '1', '0', '3')
    o3, _ = cli('fs.bcd', 'spin', '1', '60000', '3', '0', '0', '0', '0', '0', '0', '1')
    out4, _ = fresh('fo.bcd', f'(node 1 (box 10 10 10) {IC})', '(node 2 (move 1 20 0 0 0) (intent same 0 0 1 0))',
                    f'(material 2 steel {rho} 0.000012 {E} {nu})')
    o4, _ = wsl(BIN, f'{WORK}/fo.bcd', 'spin', '2', '60000', '4', '0', '0', '0', '0', '0', '1', '0', timeout=3600)
    o5, _ = cli('fs.bcd', 'apply', f'(material 1 steel {rho} 0.000012 {E} 0.6)')
    record('fem.refusals', 'material-lacks-elastic-constants' in o1 and 'needs NODE K H' in o2 and 'needs NODE RPM H' in o3
           and 'refused spin-unsupported' in o4 and 'bad-material' in o5,
           noel=o1[-200:], k0=o2[-200:], axis0=o3[-200:], offaxis=o4[-300:], nu=o5[-300:])


def region_clamp():
    E, nu, rho = 200000.0, 0.3, 7850.0
    fresh('ft.bcd', f'(node 1 (box 10 4 4) {IC})', '(node 2 (move 1 18 -2 -2 0) (intent same 0 0 1 0))', f'(material 2 steel {rho} 0.000012 {E} {nu})')
    oc, dc = wsl(BIN, f'{WORK}/ft.bcd', 'modes', '2', '3', '1.0', '0', '0', '0', '0', '0', '1', '20', timeout=3600)
    ot, dtt = wsl(BIN, f'{WORK}/ft.bcd', 'modes', '2', '3', '1.0', 'region', '0', '0', '0', '0', '0', '0', '1', '0', '-100', '20', '-100', '20', '100', '0', '100', timeout=3600)
    mc, mt = fem_lines(oc, r'mode \d+ hz='), fem_lines(ot, r'mode \d+ hz=')
    hc, ht = re.findall(r'held=(\d+)', oc), re.findall(r'held=(\d+)', ot)
    record('modes.region_clamp_matches_cylinder', len(mc) == 3 and len(mt) == 3 and hc == ht and all(int(x) > 0 for x in hc)
           and all(abs(a[3] - b[3]) <= 1e-9 * a[3] for a, b in zip(mc, mt)),
           cylinder=[m[3] for m in mc], region=[m[3] for m in mt], held=(hc, ht), seconds=(dc, dtt), raw=ot[-600:])
    ob, _ = cli('ft.bcd', 'modes', '2', '3', '1.0', 'region', '0', '0', '0', '0', '0', '0', '1', '0', '-100', '20', '-100')
    record('modes.region_refusal', 'needs NODE K H' in ob, raw=ob[-300:])


def cantilever_s(L, h):
    beta = 1.8751040687119611
    sig = (math.cosh(beta) + math.cos(beta)) / (math.sinh(beta) + math.sin(beta))
    n = 20000
    xs = [(i + 0.5) / n for i in range(n)]
    ph = [math.cosh(beta * x) - math.cos(beta * x) - sig * (math.sinh(beta * x) - math.sin(beta * x)) for x in xs]
    i1 = sum(abs(v) for v in ph) / n
    i2 = sum(v * v for v in ph) / n
    return 24.0 * L * L * i1 / (i2 * beta * beta * h * h), beta


def forced():
    E, nu, rho = 200000.0, 0.3, 7850.0
    b, h, L = 6.0, 3.0, 80.0
    out, _ = fresh('fb.bcd', f'(node 1 (box {b} {h} {L}) {IC})', f'(material 1 steel {rho} 0.000012 {E} {nu})')
    args = ['1', '1', '1.5', 'plane', '0', '0', '0', '0', '0', '1', '1e-6']
    of, df = wsl(BIN, f'{WORK}/fb.bcd', 'forced', *args, timeout=7200)
    om, dm = wsl(BIN, f'{WORK}/fb.bcd', 'modes', *args, timeout=7200)
    want_s, beta = cantilever_s(L, h)
    f1 = beta * beta / (2 * PI) * math.sqrt(E * h * h / 12.0 / (rho * 1e-12 * L ** 4))
    ms = fem_lines(of, r'mode \d+ hz=')
    sa = fem_lines(of, 'away_from_clamp=')
    st = fem_lines(of, 'stress_per_pressure=')
    same = [ln for ln in of.splitlines() if ln.startswith(('level', 'mode', 'method'))] == [ln for ln in om.splitlines() if ln.startswith(('level', 'mode', 'method'))]
    record('forced.cantilever_euler_bernoulli', 'committed' in out and len(ms) == 1 and len(sa) == 1 and len(st) == 1 and same
           and abs(ms[0][3] / f1 - 1.0) < 0.02 and abs(sa[0][3] / want_s - 1.0) < 0.12 and st[0][3] >= sa[0][3] * (1 - 1e-12),
           f1_kernel=ms[0][3] if ms else None, f1_beam=f1, s_away=sa[0][:4] if sa else None, s_all=st[0][:4] if st else None,
           s_beam=want_s, modes_lines_identical=same, seconds=(df, dm), raw=of[-1500:])
    ob, _ = cli('fb.bcd', 'forced', '1', '2', '1.0', 'plane', '0', '0', '0', '0', '0', '1')
    record('forced.refusal', 'forced | why: needs NODE K H' in ob, raw=ob[-300:])


def load_cantilever():
    E, nu, rho = 200000.0, 0.3, 7850.0
    b, h, L, F = 10.0, 10.0, 60.0, 1000.0
    out, _ = fresh('lb.bcd', f'(node 1 (box {b} {h} {L}) {IC})', f'(material 1 steel {rho} 0.000012 {E} {nu})')
    o, dt = wsl(BIN, f'{WORK}/lb.bcd', 'load', '1', '2.0', '0', repr(-F), '0', '-1', '-1', repr(L - 0.01), repr(b + 1), repr(h + 1), repr(L + 0.01),
                'plane', '0', '0', '0', '0', '0', '1', '1e-6', timeout=7200)
    inertia = b * h ** 3 / 12.0
    tip = F * L ** 3 / (3.0 * E * inertia) + F * L / ((10.0 * (1.0 + nu) / (12.0 + 11.0 * nu)) * E / (2.0 * (1.0 + nu)) * b * h)
    root = F * L * (h / 2.0) / inertia
    u = fem_lines(o, 'max_displacement_mm')
    va = fem_lines(o, 'max_von_mises_away_from_clamp_mpa')
    wk = fem_lines(o, 'work_nmm')
    area = re.findall(r'load_area_mm2=' + NUM, o)
    record('load.cantilever_tip_force', 'committed' in out and len(u) == 1 and len(va) == 1 and len(wk) == 1
           and abs(u[0][3] / tip - 1.0) < 0.03 and abs(va[0][3] / root - 1.0) < 0.12 and abs(wk[0][3] / (F * tip) - 1.0) < 0.03
           and all(abs(float(a) / (b * h) - 1.0) < 1e-6 for a in area),
           u_kernel=u[0][:4] if u else None, u_beam=tip, vm_away=va[0][:4] if va else None, root_beam=root, work=wk[0][:4] if wk else None,
           load_area=area, seconds=dt, raw=o[-1500:])
    ob, _ = cli('lb.bcd', 'load', '1', '2.0', '0', '-10', '0', '100', '100', '100', '101', '101', '101', 'plane', '0', '0', '0', '0', '0', '1', '1e-6')
    record('load.refusal_empty_box', 'refused load-unsupported' in ob, raw=ob[-300:])


def blade_root():
    c, sn = math.cos(PI / 6), math.sin(PI / 6)
    f = lambda r, sg: f'{r * c!r} {sg * r * sn!r}'
    path = (f'(path {f(50, -1)} (arc 0 0 50 {f(50, 1)} ccw) (arc {f(45, 1)} 5 {f(40, 1)} ccw) '
            f'(arc 0 0 40 {f(40, -1)} cw) (arc {f(45, -1)} 5 {f(50, -1)} ccw))')
    prof = '(region (path -2 -0.5 (line 2 -0.5) (line 2 0) (arc 2 2 2 0 2 cw) (line 0 20) (line -2 20) (line -2 -0.5)))'
    a0, ln = 175 * PI, 40 * PI
    area = lambda t: a0 + ln * t + PI * t * t
    fil = 2 * a0 + ln * (4 - PI) + PI * (16 - 4 * PI - 8 / 3)
    v3 = 0.5 * area(2) + 18 * a0 + fil
    v1 = 20000 + v3 - 0.5 * area(2)
    out, _ = fresh('br.bcd', f'(node 2 (prism -5 0 (region (path 20 -40 (line 70 -40) (line 70 40) (line 20 40) (line 20 -40)))) {IC})',
                   f'(node 3 (sweep (wall {path}) {prof}) {IC})', f'(node 1 (union 2 3) {IA})')
    ev, _ = cli('br.bcd', 'eval')
    got = {n: re.search(rf'node {n}:.*?volume=' + IVR, ev) for n in (1, 3)}
    vol = {n: (float(m.group(1)), float(m.group(2))) if m else None for n, m in got.items()}
    ck, _ = cli('br.bcd', 'check', '1')
    record('blend.blade_root_union', 'committed' in out and tight(vol[3], v3, 1e-9) and tight(vol[1], v1, 1e-11)
           and ck.startswith('ok:'), volume=vol, exact=dict(wall=v3, union=v1), check=ck.strip()[:120], eval=ev[-600:])
    mo, raw, dt = moments('br.bcd', 3)
    record('blend.wall_moments', mo is not None and tight(mo['vol'], v3, 1e-9) and has(mo['c'][1], 0.0, 1e-12),
           got=mo, want=v3, seconds=dt, raw=raw[-400:])
    cli('br.bcd', 'step', '1', f'{WORK}/br.stp')
    o = occt(f'{WORK}/br.stp')
    record('blend.blade_root_step', o is not None and abs(o[0] - v1) / v1 < 1e-7, occt=o, exact=v1)


def mach_faces(out):
    return {int(m.group(1)): (int(m.group(2)), int(m.group(3)), m.group(4) or '') for m in
            re.finditer(r'face (\d+) reach=(\d+)/(\d+)([^\n]*)', out)}


def blade_path(k, n, r1=25.0, rc=50.0, sweep=90.0, thick=2.0):
    from mpmath import mp, mpf, cos, sin, pi
    mp.dps = 50
    sn = lambda x: 0.0 if abs(float(x)) < 1e-12 else float(x)
    f = lambda p: f'{sn(p[0])!r} {sn(p[1])!r}'
    th = 2 * pi * k / n
    rc, h = mpf(rc), mpf(thick) / 2
    a0, a1 = th, th + mpf(sweep) * pi / 180
    c = (sn((mpf(r1) - rc) * cos(th)), sn((mpf(r1) - rc) * sin(th)))
    P = lambda r, a: (mpf(c[0]) + r * cos(a), mpf(c[1]) + r * sin(a))
    E = lambda a: (sn(mpf(c[0]) + rc * cos(a)), sn(mpf(c[1]) + rc * sin(a)))
    ro, ri = rc + h, rc - h
    return (f'(path {f(P(ro, a0))} (arc {f(c)} {float(ro)!r} {f(P(ro, a1))} ccw) (arc {f(E(a1))} {float(h)!r} {f(P(ri, a1))} ccw) '
            f'(arc {f(c)} {float(ri)!r} {f(P(ri, a0))} cw) (arc {f(E(a0))} {float(h)!r} {f(P(ro, a0))} ccw))')


BLADE_PROF = '(region (path -0.5 -0.5 (line 1 -0.5) (line 1 0) (arc 1 1 1 0 1 cw) (line 0 15) (line -0.5 15) (line -0.5 -0.5)))'


def machinability():
    slot = (f'(node 2 (box 30 20 10) {IC})', '(node 1 (pocket 2 (face 2 0 top) 5 (region (path 13.5 -1 (line 16.5 -1) '
            f'(line 16.5 21) (line 13.5 21) (line 13.5 -1)))) {ID})')
    out, _ = fresh('ms.bcd', *slot)
    o3, dt3 = cli('ms.bcd', 'machine', '1', '4', '12', '12', '30', '3', '3')
    f3 = mach_faces(o3)
    floor3 = [k for k, v in f3.items() if 'blocked=' in v[2] and ',5)' in v[2]]
    record('machine.narrow_slot_3axis', 'committed' in out and 'verdict not-machinable' in o3 and 'status=certified' in o3
           and len(floor3) == 1 and f3[floor3[0]][0] == 0 and 'sharp-concave-edges=2' in o3, seconds=dt3, out=o3[-900:])
    o5, dt5 = cli('ms.bcd', 'machine', '1', '4', '12', '12', '30', '5', '3')
    f5 = mach_faces(o5)
    under = [k for k, v in f3.items() if ',0)' in v[2]]
    record('machine.narrow_slot_5axis', 'verdict not-machinable' in o5 and len(under) == 1 and f5[under[0]][0] == f5[under[0]][1]
           and floor3 and f5[floor3[0]][0] == 0, seconds=dt5, out=o5[-900:])
    out, _ = fresh('mb.bcd', f'(node 1 (box 30 20 10) {IC})')
    ob, dtb = cli('mb.bcd', 'machine', '1', '4', '12', '12', '30', '5', '3')
    o3b, _ = cli('mb.bcd', 'machine', '1', '4', '12', '12', '30', '3', '3')
    record('machine.box', 'verdict machinable samples=54 reachable=54 blocked=0 uncertain=0 tight-faces=0 sharp-concave-edges=0 status=certified' in ob
           and 'verdict not-machinable samples=54 reachable=45 blocked=9' in o3b, seconds=dtb, out=ob[-500:], out3=o3b[-300:])
    out, _ = fresh('mh.bcd', f'(node 2 (box 30 20 10) {IC})', f'(node 1 (pocket 2 (face 2 0 top) 4 (region (circle 15 10 1.5))) {ID})')
    oh, dth = cli('mh.bcd', 'machine', '1', '4', '12', '12', '30', '5', '2')
    record('machine.hole_below_ball_radius', 'concave-radius=1.5 below-tool-radius' in oh and 'tight-faces=1' in oh
           and 'verdict not-machinable' in oh, seconds=dth, out=oh[-700:])
    out, _ = fresh('mr.bcd', f'(node 2 (prism -6 0 (region (circle 0 0 60))) {IC})', f'(node 10 (sweep (wall {blade_path(1, 6)}) {BLADE_PROF}) {IC})',
                   f'(node 1 (union 2 10) {IA})')
    orb, dtr = cli('mr.bcd', 'machine', '1', '1.6', '20', '10', '40', '5', '2')
    owide, _ = cli('mr.bcd', 'machine', '1', '2.2', '20', '10', '40', '5', '2')
    record('machine.rotated_blade_root', 'committed' in out and 'verdict machinable' in orb and 'uncertain=0' in orb and 'status=certified' in orb
           and 'concave-radius=1' in owide and 'below-tool-radius' in owide and 'verdict not-machinable' in owide, seconds=dtr, out=orb[-400:], wide=owide[-600:])
    bad, _ = cli('mb.bcd', 'machine', '1', '4', '12', '12', '30', '4', '3')
    record('machine.refusals', 'needs NODE D FL HD HL AXES NS' in bad, out=bad[-300:])


def scroll_booleans():
    import corpus as cp
    v = cp.scroll_exact()[0]
    out, _ = fresh('sd.bcd', f'(node 20 (prism -3 63 {cp.region_sx(cp.SCROLL_OUT)}) {IC})', f'(node 21 (prism 0 60 {cp.region_sx(cp.SCROLL_IN)}) {IC})',
                   f'(node 2 (difference 20 21) {ID})', f'(node 3 (prism 59 64 (region (circle 0 0 45))) {IC})', f'(node 1 (difference 2 3) {ID})')
    ev, _ = cli('sd.bcd', 'eval')
    m = re.search(r'node 1:.*?volume=' + IVR, ev)
    vol = (float(m.group(1)), float(m.group(2))) if m else None
    record('boolean.ray_through_vertices', 'committed' in out and tight(vol, v, 1e-11), volume=vol, exact=v, eval=ev[-400:])
    front = cp.region_sx(cp.SCROLL_OUT)[:-1] + ' (path 45 0 (arc 0 0 45 -45 0 ccw) (arc 0 0 45 45 0 ccw)))'
    t = time.time()
    out, _ = fresh('su.bcd', f'(node 20 (prism 0 60 {cp.region_sx(cp.band_loop())}) {IC})', f'(node 21 (prism -3 0 {cp.region_sx(cp.SCROLL_OUT)}) {IC})',
                   f'(node 22 (prism 60 63 {front}) {IC})', f'(node 23 (union 20 21) {IA})', f'(node 1 (union 23 22) {IA})')
    dt = time.time() - t
    ev, _ = cli('su.bcd', 'eval')
    m = re.search(r'node 1:.*?volume=' + IVR, ev)
    vol = (float(m.group(1)), float(m.group(2))) if m else None
    record('boolean.coincident_arcs', 'committed' in out and tight(vol, v, 1e-11) and dt < 300, volume=vol, exact=v, seconds=dt, eval=ev[-400:])


def main():
    wsl('rm', '-rf', WORK)
    wsl('mkdir', '-p', WORK)
    v = 6000.0
    closed('box', 'b.bcd', [f'(node 1 (box 10 20 30) {IC})'], 1, v, [5, 10, 15],
           [v * (400 + 900) / 12, v * (100 + 900) / 12, v * (100 + 400) / 12, 0, 0, 0])
    vc = 250 * PI
    closed('cylinder', 'c.bcd', [f'(node 1 (cylinder 5 10) {IC})'], 1, vc, [0, 0, 5],
           [vc * (3 * 25 + 100) / 12, vc * (3 * 25 + 100) / 12, vc * 25 / 2, 0, 0, 0], 1e-5)
    vs = 4 * PI * 64 / 3
    closed('sphere', 's.bcd', [f'(node 1 (sphere 4) {IC})'], 1, vs, [0, 0, 0], [0.4 * vs * 16] * 3 + [0, 0, 0], 3e-4)
    vt = 2 * PI * PI * 30 * 100
    closed('torus', 't.bcd', [f'(node 1 (torus 30 10) {IC})'], 1, vt, [0, 0, 0],
           [vt * (900 / 2 + 5 * 100 / 8), vt * (900 / 2 + 5 * 100 / 8), vt * (900 + 3 * 100 / 4), 0, 0, 0], 2e-6)
    hv = 6000.0 - PI * 4 * 30
    cx = (6000.0 * 5 - PI * 4 * 30 * 3) / hv
    cy = (6000.0 * 10 - PI * 4 * 30 * 6) / hv
    out, _ = fresh('h.bcd', f'(node 1 (box 10 20 30) {IC})',
                   f'(node 2 (pocket 1 (face 1 0 top) through (region (circle 3 6 2))) {ID})')
    mo, raw, dt = moments('h.bcd', 2)
    record('box.off_centre_hole', 'committed' in out and mo is not None and tight(mo['vol'], hv, 1e-8)
           and tight(mo['c'][0], cx, 3e-8) and tight(mo['c'][1], cy, 1e-8) and tight(mo['c'][2], 15.0, 3e-9),
           got=mo, want=dict(vol=hv, cx=cx, cy=cy), raw=raw[-400:])
    out, _ = fresh('m.bcd', f'(node 1 (box 10 20 30) {IC})', '(node 2 (move 1 7 -3 2 4) (intent same 0 0 1 0))')
    mo, raw, dt = moments('m.bcd', 2)
    ev, _ = cli('m.bcd', 'eval')
    bb = re.search(r'node 2:.*?bbox=' + IVR + 'x' + IVR + 'x' + IVR, ev)
    centre = [(float(bb.group(2 * k + 1)) + float(bb.group(2 * k + 2))) / 2 for k in range(3)] if bb else None
    record('box.moved_turned', mo is not None and centre is not None and all(tight(mo['c'][k], centre[k], 1e-9) for k in range(3))
           and sorted(round((x[0] + x[1]) / 2) for x in mo['i'][:3]) == [250000, 500000, 650000],
           got=mo, bbox_centre=centre, raw=raw[-400:])
    against_occt('fillet.hole', 'f.bcd', [f'(node 1 (box 20 20 10) {IC})',
                 f'(node 2 (pocket 1 (face 1 0 top) through (region (circle 10 10 3))) {ID})',
                 f'(node 3 (fillet 2 (face 2 n1.c0.top) (circle 10 10 3) 1) {ID})'], 3, 1e-7)
    against_occt('sphere.cut_by_box', 'sb.bcd', [f'(node 1 (box 10 10 10) {IC})', f'(node 2 (sphere 4) {IC})',
                 '(node 3 (move 2 5 5 9 0) (intent same 0 0 1 0))', f'(node 4 (difference 1 3) {ID})'], 4, 1e-7)
    against_occt('cone.revolve', 'cn.bcd', [f'(node 1 (revolve (region (path 0 0 (line 4 0) (line 1 6) (line 0 6)))) {IC})',
                 '(node 2 (move 1 3 2 1 0) (intent same 0 0 1 0))'], 2, 1e-8)
    balance()
    rotor()
    fem()
    region_clamp()
    forced()
    load_cantilever()
    blade_root()
    machinability()
    scroll_booleans()
    json.dump(RESULTS, open(OUT, 'w'), indent=1)
    n = sum(1 for r in RESULTS if r['ok'])
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
