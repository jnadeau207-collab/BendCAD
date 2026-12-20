import json
import math
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SZ = json.load(open(os.path.join(ROOT, 'docs', 'receipts', 'g6b', 'sizing.json'), encoding='utf-8'))
GEO = SZ['geometry']
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
WORK = os.environ.get('G6B_WORK', '/home/jesse/g6b')
IC = '(intent create any any any any)'
IS = '(intent same any any any any)'
IR = '(intent remove any any any any)'

HALF_GAUGE = 850.0
GAP = SZ['design']['gap_mm']['v']
W_POLE = GEO['pole_w_mm']
PITCH = math.ceil(GEO['pole_pitch_mm'] / 5.0) * 5.0
POLE_H = GEO['pole_h_mm']
YOKE_T = GEO['yoke_t_mm']
BUILD = math.ceil(GEO['coil_build_mm'] * 10.0) / 10.0
COIL_H = GEO['coil_h_mm']
CLEAR = SZ['design']['coil_clear_mm']['v']
MAG_L = GEO['magnet_L_mm']
LEG_H = SZ['design']['rail_leg_h_mm']['v']
WEB_T = SZ['design']['rail_web_t_mm']['v']
WEB_HALF = PITCH / 2.0 + W_POLE / 2.0 + 25.0
RAIL_X = (-300.0, MAG_L + 300.0)
KEEP_T, KEEP_W = 20.0, 40.0
T_SH, R_SH = 14.0, 14.0
FRAME_X = (-90.0, MAG_L + 90.0)
Z_POLE = -GAP
Z_YOKE = Z_POLE - POLE_H
Z_KEEP = Z_YOKE - YOKE_T
Z_LEG = Z_KEEP - KEEP_T
Z_FRAME = Z_LEG - T_SH
COIL_Z = (Z_YOKE + CLEAR, Z_POLE - CLEAR)
COIL_OUT = HALF_GAUGE + PITCH / 2.0 + W_POLE / 2.0 + CLEAR + BUILD
WEB_IN = COIL_OUT + 15.0
LEG0_Y = HALF_GAUGE - 150.0
LAND, SKID_T = 10.0, 15.0
Z_SKID = LEG_H + WEB_T + LAND
Z_UPPER = Z_SKID + SKID_T
L0 = WEB_IN + T_SH - LEG0_Y - (R_SH + T_SH)
L1 = (Z_UPPER + T_SH) - (Z_FRAME + 2.0 * (R_SH + T_SH))
L2 = L0
BOLT_X = (100.0, 300.0, 500.0, 700.0, 900.0)
SENSOR = dict(part='ifm II6913 (IIK4015A1PKG/IO/US) inductive analogue sensor', thread='M30 x 1.5', length_mm=65.0, range_mm=(1.0, 15.0), mounting='non-flush',
              target='frontal approach to mild steel 45 x 45 x 1 mm (correction factor steel 1)', lock_nuts=2, torque_Nm=50.0, mass_g=113.0,
              source='ifm electronic, product page II6913, www.ifm.com/ca/en/product/II6913 (read 2026-12-01): M30 x 1.5 / L = 65, measuring range 1...15 mm, '
                     'non-flush mountable, 2 lock nuts supplied, tightening torque 50 Nm, weight 113 g')
S_R = 15.0
S_X, S_Y = -110.0, HALF_GAUGE
S_FACE = LEG_H - GAP
S_HOLE = 31.0
POST_X, POST_Y = (-85.0, -55.0), (HALF_GAUGE - 30.0, HALF_GAUGE + 30.0)
ARM_X, ARM_Z = (-135.0, -55.0), (S_FACE - 52.0, S_FACE - 37.0)
SB_PTS = [(-70.0, HALF_GAUGE - 15.0), (-70.0, HALF_GAUGE + 15.0)]
SKIDS = ((100.0, 300.0), (MAG_L - 300.0, MAG_L - 100.0))
SKID_Y = (HALF_GAUGE - WEB_HALF + 15.0, HALF_GAUGE + WEB_HALF - 15.0)
AIR_SPRING = dict(
    part='Continental / ContiTech FS 200-10 CI (G3/4 metric; cross-ref Festo EB-250-85, P/N 36489, Phoenix SP 1B 12)',
    type='single-convolution industrial air spring / bellows actuator',
    plate_od_mm=161.0,
    max_od_mm=250.0,
    install_od_mm=265.0,
    design_h_mm=110.0,
    height_range_mm=(90.0, 140.0),
    min_pneumatic_h_mm=51.0,
    thread='M8 x 1.25',
    bolts_per_plate=2,
    bolt_spacing_mm=89.0,
    max_thread_depth_mm=15.0,
    torque_Nm=25.0,
    port='G3/4',
    max_pressure_bar=8.0,
    mass_kg=2.3,
    natural_freq_Hz=2.6,
    spring_rate_6bar_N_mm=315.0,
    force_kN_at_design_h=((3.0, 5.46), (4.0, 7.47), (5.0, 9.63), (6.0, 11.9), (7.0, 13.9), (8.0, 15.7)),
    source='Continental / ContiTech FS 200-10 CI (G3/4) datasheet (cross-ref Festo EB-250-85 P/N 36489, Phoenix Vibration Controls SP 1B 12): '
           'bead plate OD 161 mm, max OD 250 mm (install space 265 mm), design height H = 110 mm (range 90-140 mm vib-iso, 51 mm min pneumatic), '
           '2 x M8 blind nuts at 89 mm spacing (max depth 15 mm, max 25 Nm), mass 2.3 kg, fn = 2.6 Hz, c = 315 N/mm at 6 bar; '
           'force at H = 110 mm: 5.46 / 7.47 / 9.63 / 11.9 / 13.9 / 15.7 kN at 3 / 4 / 5 / 6 / 7 / 8 bar',
)
AS_PLATE_R = AIR_SPRING['plate_od_mm'] / 2.0
AS_PLATE_T = 15.0
AS_BELLOWS_R = AIR_SPRING['max_od_mm'] / 2.0
AS_H = AIR_SPRING['design_h_mm']
AS_ARC_R = 0.5 * (AS_H - 2.0 * AS_PLATE_T)
AS_ARC_RC = AS_BELLOWS_R - AS_ARC_R
AS_PITCH = AIR_SPRING['bolt_spacing_mm']
AS_TAP_DEPTH = 13.0
AS_X = MAG_L / 2.0
AS_Y = LEG0_Y + L2 - AS_PLATE_R - 2.5
AS_Z = Z_UPPER + T_SH
AS_PTS = [(AS_X - AS_PITCH / 2.0, AS_Y), (AS_X + AS_PITCH / 2.0, AS_Y)]
AS_VOL_MM3 = (2.0 * math.pi * AS_PLATE_R ** 2 * AS_PLATE_T - 2.0 * math.pi * (6.8 / 2.0) ** 2 * AS_TAP_DEPTH
              + math.pi * AS_ARC_RC ** 2 * (2.0 * AS_ARC_R) + math.pi ** 2 * AS_ARC_RC * AS_ARC_R ** 2
              + (4.0 / 3.0) * math.pi * AS_ARC_R ** 3)


def f(x):
    return repr(float(x))


def poly(pts):
    p = ' '.join(f'(line {f(x)} {f(y)})' for x, y in pts[1:] + pts[:1])
    return f'(region (path {f(pts[0][0])} {f(pts[0][1])} {p}))'


def rrect(x0, y0, x1, y1, r):
    return (f'(path {f(x0 + r)} {f(y0)} (line {f(x1 - r)} {f(y0)}) (arc {f(x1 - r)} {f(y0 + r)} {f(r)} {f(x1)} {f(y0 + r)} ccw) '
            f'(line {f(x1)} {f(y1 - r)}) (arc {f(x1 - r)} {f(y1 - r)} {f(r)} {f(x1 - r)} {f(y1)} ccw) (line {f(x0 + r)} {f(y1)}) '
            f'(arc {f(x0 + r)} {f(y1 - r)} {f(r)} {f(x0)} {f(y1 - r)} ccw) (line {f(x0)} {f(y0 + r)}) (arc {f(x0 + r)} {f(y0 + r)} {f(r)} {f(x0 + r)} {f(y0)} ccw))')


class Ids:
    def __init__(self, base):
        self.n = base

    def __call__(self):
        self.n += 1
        return self.n


def section(ids, src, x0, y0, z0=0.0):
    a, b, c = ids(), ids(), ids()
    return [f'(node {a} (rotate {src} x 90) {IS})', f'(node {b} (rotate {a} z 90) {IS})', f'(node {c} (move {b} {f(x0)} {f(y0)} {f(z0)} 0) {IS})'], c


def rail(ids):
    h, p, w = WEB_HALF, PITCH / 2.0, W_POLE / 2.0
    pts = [(-p - w, 0.0), (-p + w, 0.0), (-p + w, LEG_H), (p - w, LEG_H), (p - w, 0.0), (p + w, 0.0), (p + w, LEG_H), (h, LEG_H), (h, LEG_H + WEB_T),
           (-h, LEG_H + WEB_T), (-h, LEG_H), (-p - w, LEG_H)]
    n = ids()
    e, top = section(ids, n, RAIL_X[0], HALF_GAUGE)
    return [f'(node {n} (prism 0 {f(RAIL_X[1] - RAIL_X[0])} {poly(pts)}) {IC})'] + e, top


def core(ids):
    p, w = PITCH / 2.0, W_POLE / 2.0
    pts = [(-p - w, Z_KEEP), (p + w, Z_KEEP), (p + w, Z_POLE), (p - w, Z_POLE), (p - w, Z_YOKE), (-p + w, Z_YOKE), (-p + w, Z_POLE), (-p - w, Z_POLE)]
    n = ids()
    e, top = section(ids, n, 0.0, HALF_GAUGE)
    return [f'(node {n} (prism 0 {f(MAG_L)} {poly(pts)}) {IC})'] + e, top


def coil(ids, yc):
    xi0, xi1 = -CLEAR, MAG_L + CLEAR
    yi0, yi1 = yc - W_POLE / 2.0 - CLEAR, yc + W_POLE / 2.0 + CLEAR
    n = ids()
    reg = f'(region {rrect(xi0 - BUILD, yi0 - BUILD, xi1 + BUILD, yi1 + BUILD, CLEAR + BUILD)} {rrect(xi0, yi0, xi1, yi1, CLEAR)})'
    return [f'(node {n} (prism {f(COIL_Z[0])} {f(COIL_Z[1])} {reg}) {IC})'], n


def keeper(ids, yc, sg=1.0):
    n, h = ids(), ids()
    y0, y1 = sorted((sg * (yc - KEEP_W / 2.0), sg * (yc + KEEP_W / 2.0)))
    holes = ' '.join(f'(tapped M12 {f(x)} {f(sg * yc)})' for x in BOLT_X)
    return [f'(node {n} (prism {f(Z_LEG)} {f(Z_KEEP)} {poly([(0.0, y0), (MAG_L, y0), (MAG_L, y1), (0.0, y1)])}) {IC})',
            f'(node {h} (holes {n} (face {n} 0 bottom) 18 {holes}) {IR})'], h


def skid(ids, x0, x1, sg=1.0):
    n, h = ids(), ids()
    y0, y1 = sorted((sg * SKID_Y[0], sg * SKID_Y[1]))
    holes = ' '.join(f'(tapped M10 {f(x)} {f(sg * y)})' for x in (x0 + 30.0, x1 - 30.0) for y in (SKID_Y[0] + 30.0, SKID_Y[1] - 30.0))
    return [f'(node {n} (prism {f(Z_SKID)} {f(Z_UPPER)} {poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)])}) {IC})',
            f'(node {h} (holes {n} (face {n} 0 top) 13 {holes}) {IR})'], h


def frame_sheet(ids):
    n = ids()
    return f'(node {n} (sheet {f(T_SH)} {f(FRAME_X[1] - FRAME_X[0])} {f(L0)} (up {f(R_SH)} {f(L1)}) (up {f(R_SH)} {f(L2)})) {IC})', n


def frame(ids):
    e, n = frame_sheet(ids)
    lo = ' '.join(f'(clearance M12 {f(y - LEG0_Y)} {f(-(x - FRAME_X[0]))})' for x in BOLT_X for y in (HALF_GAUGE - PITCH / 2.0, HALF_GAUGE + PITCH / 2.0))
    lo += ' ' + ' '.join(f'(clearance M10 {f(y - LEG0_Y)} {f(-(x - FRAME_X[0]))})' for x, y in SB_PTS)
    up = ' '.join(f'(clearance M10 {f(y - LEG0_Y)} {f(x - FRAME_X[0])})' for x, y in skid_bolts())
    up += ' ' + ' '.join(f'(clearance M8 {f(y - LEG0_Y)} {f(x - FRAME_X[0])})' for x, y in AS_PTS)
    a, b = ids(), ids()
    e = [e, f'(node {a} (holes {n} (face {n} n{n}.c0.wall.10.0) through {lo}) {IR})', f'(node {b} (holes {a} (face {a} n{n}.c0.wall.6.0) through {up}) {IR})']
    s, top = section(ids, b, FRAME_X[0], LEG0_Y, Z_FRAME)
    return e + s, top, n, b


def mp(x, y, sg):
    return (x, y) if sg > 0 else (MAG_L - x, -y)


def box(x0, x1, y0, y1, sg):
    a, b = mp(x0, y0, sg), mp(x1, y1, sg)
    xa, xb = sorted((a[0], b[0]))
    ya, yb = sorted((a[1], b[1]))
    return poly([(xa, ya), (xb, ya), (xb, yb), (xa, yb)])


def sbracket(ids, sg=1.0):
    p, hp, a, ha, u = ids(), ids(), ids(), ids(), ids()
    taps = ' '.join('(tapped M10 %s %s)' % tuple(f(v) for v in mp(x, y, sg)) for x, y in SB_PTS)
    hx, hy = mp(S_X, S_Y, sg)
    return [f'(node {p} (prism {f(Z_LEG)} {f(ARM_Z[1])} {box(POST_X[0], POST_X[1], POST_Y[0], POST_Y[1], sg)}) {IC})',
            f'(node {hp} (holes {p} (face {p} 0 bottom) 18 {taps}) {IR})',
            f'(node {a} (prism {f(ARM_Z[0])} {f(ARM_Z[1])} {box(ARM_X[0], ARM_X[1], POST_Y[0], POST_Y[1], sg)}) {IC})',
            f'(node {ha} (holes {a} (face {a} 0 top) through (hole {f(hx)} {f(hy)} {f(S_HOLE / 2.0)})) {IR})',
            f'(node {u} (union {hp} {ha}) (intent add any any any any))'], u


def sensor(ids):
    a, b = ids(), ids()
    return [f'(node {a} (cylinder {f(S_R)} {f(SENSOR["length_mm"])}) {IC})',
            f'(node {b} (move {a} {f(S_X)} {f(S_Y)} {f(S_FACE - SENSOR["length_mm"])} 0) {IS})'], b


def air_spring_proto(ids):
    bp, th, bl, u = ids(), ids(), ids(), ids()
    hp = AS_PITCH / 2.0
    taps = f'(tapped M8 {f(-hp)} 0.0) (tapped M8 {f(hp)} 0.0)'
    prof = (f'(region (path 0.0 {f(AS_PLATE_T)} (line {f(AS_ARC_RC)} {f(AS_PLATE_T)}) '
            f'(arc {f(AS_ARC_RC)} {f(AS_PLATE_T + AS_ARC_R)} {f(AS_ARC_R)} {f(AS_ARC_RC)} {f(AS_H - AS_PLATE_T)} ccw) '
            f'(line {f(AS_PLATE_R)} {f(AS_H - AS_PLATE_T)}) (line {f(AS_PLATE_R)} {f(AS_H)}) (line 0.0 {f(AS_H)})))')
    return [f'(node {bp} (cylinder {f(AS_PLATE_R)} {f(AS_PLATE_T)}) {IC})',
            f'(node {th} (holes {bp} (face {bp} 0 bottom) {f(AS_TAP_DEPTH)} {taps}) {IR})',
            f'(node {bl} (revolve {prof}) {IC})',
            f'(node {u} (union {th} {bl}) (intent add any any any any))'], u


def air_spring(ids, proto, sg=1.0):
    n = ids()
    return [f'(node {n} (move {proto} {f(AS_X)} {f(sg * AS_Y)} {f(AS_Z)} 0) {IS})'], n


def skid_bolts():
    out = []
    for x0, x1 in SKIDS:
        for x in (x0 + 30.0, x1 - 30.0):
            for y in (SKID_Y[0] + 30.0, SKID_Y[1] - 30.0):
                out.append((x, y))
    return out


def screws(ids, base, size, L, pts, z, down):
    e = []
    tops = []
    for x, y in pts:
        if down:
            a, b = ids(), ids()
            e += [f'(node {a} (rotate {base} x 180) {IS})', f'(node {b} (move {a} {f(x)} {f(y)} {f(z)} 0) {IS})']
            tops.append(b)
        else:
            b = ids()
            e += [f'(node {b} (move {base} {f(x)} {f(y)} {f(z)} 0) {IS})']
            tops.append(b)
    return e, tops


def mirror(ids, src):
    a, b = ids(), ids()
    return [f'(node {a} (rotate {src} z 180) {IS})', f'(node {b} (move {a} {f(MAG_L)} 0 0 0) {IS})'], b


STEEL = ('S355J2', 7850.0, 1.2e-05, 210000.0, 0.3)
SHEET = ('S355MC', 7850.0, 1.2e-05, 210000.0, 0.3)
RAIL_STEEL = ('S235JR', 7850.0, 1.2e-05, 210000.0, 0.3)
M19 = ('M-19', SZ['design']['density']['v']['m19'] * SZ['design']['stack_factor']['v'], 1.2e-05, 200000.0, 0.3)
COIL = ('CU-ETP-WINDING', 0.6 * 8960.0 + 0.4 * 1400.0, 1.7e-05, 0.6 * 117000.0, 0.34)
BOLT = ('ISO898-1-8.8', 7850.0, 1.15e-05, 210000.0, 0.3)
SENSOR_MAT = ('IFM-II6913-ENVELOPE', SENSOR['mass_g'] * 1e-3 / (math.pi * S_R ** 2 * SENSOR['length_mm'] * 1e-9), 1.9e-05, 100000.0, 0.34)
AIR_SPRING_MAT = ('1.0338-FS200-10-CI', AIR_SPRING['mass_kg'] / (AS_VOL_MM3 * 1e-9), 1.2e-05, 210000.0, 0.3)


def mat(n, g):
    return f'(material {n} {g[0]} {g[1]!r} {g[2]!r} {g[3]!r} {g[4]!r})'


def side(ids):
    out, parts = [], []
    e, n = rail(ids); out += e; parts.append(('rail', n, RAIL_STEEL))
    e, n = core(ids); out += e; parts.append(('core', n, M19))
    for k, yc in enumerate((HALF_GAUGE - PITCH / 2.0, HALF_GAUGE + PITCH / 2.0)):
        e, n = coil(ids, yc); out += e; parts.append((f'coil_{k}', n, COIL))
        e, n = keeper(ids, yc); out += e; parts.append((f'keeper_{k}', n, STEEL))
    e, n, sheet_node, holed = frame(ids); out += e; parts.append(('frame', n, SHEET))
    for k, (x0, x1) in enumerate(SKIDS):
        e, n = skid(ids, x0, x1); out += e; parts.append((f'skid_{k}', n, STEEL))
    e, n = sbracket(ids); out += e; parts.append(('sbracket', n, STEEL))
    e, n = sensor(ids); out += e; parts.append(('sensor', n, SENSOR_MAT))
    e, as_proto = air_spring_proto(ids); out += e
    e, n = air_spring(ids, as_proto, 1.0); out += e; parts.append(('air_spring', n, AIR_SPRING_MAT))
    m12, m10, m8 = ids(), ids(), ids()
    out += [f'(node {m12} (screw ISO4762 M12 30) {IC})', f'(node {m10} (screw ISO4762 M10 25) {IC})', f'(node {m8} (screw ISO4762 M8 25) {IC})']
    e, ts = screws(ids, m12, 'M12', 30.0, [(x, y) for x in BOLT_X for y in (HALF_GAUGE - PITCH / 2.0, HALF_GAUGE + PITCH / 2.0)], Z_FRAME + 30.0, True)
    out += e; parts += [(f'bolt_m12_{k}', t, BOLT) for k, t in enumerate(ts)]
    e, ts = screws(ids, m10, 'M10', 25.0, skid_bolts(), Z_UPPER + T_SH - 25.0, False)
    out += e; parts += [(f'bolt_m10_{k}', t, BOLT) for k, t in enumerate(ts)]
    e, ts = screws(ids, m10, 'M10', 25.0, SB_PTS, Z_FRAME + 25.0, True)
    out += e; parts += [(f'bolt_s10_{k}', t, BOLT) for k, t in enumerate(ts)]
    e, ts = screws(ids, m8, 'M8', 25.0, AS_PTS, Z_UPPER + 25.0, True)
    out += e; parts += [(f'bolt_a8_{k}', t, BOLT) for k, t in enumerate(ts)]
    return out, parts, dict(sheet=sheet_node, frame_holed=holed, as_proto=as_proto, m12=m12, m10=m10, m8=m8)


def design():
    ids = Ids(100)
    e, right, extra = side(ids)
    left = []
    for name, n, g in right:
        if name.startswith('keeper_'):
            k, top = keeper(ids, HALF_GAUGE + PITCH * (int(name[-1]) - 0.5), -1.0)
        elif name.startswith('skid_'):
            k, top = skid(ids, *SKIDS[int(name[-1])], -1.0)
        elif name == 'sbracket':
            k, top = sbracket(ids, -1.0)
        elif name == 'air_spring':
            k, top = air_spring(ids, extra['as_proto'], -1.0)
        else:
            k, top = mirror(ids, n)
        e += k
        left.append((name, top, g))
    parts = [('r_' + a, n, g) for a, n, g in right] + [('l_' + a, n, g) for a, n, g in left]
    core = dict((a, n) for a, n, g in right)['core']
    lo_g, hi_g = SZ['design']['gap_band_mm']['v']
    sens = dict((a, n) for a, n, g in right)['sensor']
    for tag, dz in (('core_gap_min', GAP - lo_g), ('core_gap_max', GAP - hi_g)):
        a, b = ids(), ids()
        e.append(f'(node {a} (move {core} 0 0 {f(dz)} 0) {IS})')
        e.append(f'(node {b} (move {sens} 0 0 {f(dz)} 0) {IS})')
        extra[tag] = a
        extra[tag.replace('core', 'sensor')] = b
    mats = [mat(n, g) for _, n, g in parts] + [mat(extra['sheet'], SHEET), mat(extra['frame_holed'], SHEET), mat(extra['as_proto'], AIR_SPRING_MAT),
                                               mat(extra['m12'], BOLT), mat(extra['m10'], BOLT), mat(extra['m8'], BOLT)]
    return e, mats, parts, extra


def kc(design_path, *args, timeout=7200):
    pre = ['wsl.exe', '-e'] if os.name == 'nt' else []
    rts = os.environ.get('BENDCAD_RTS', '').split()
    r = subprocess.run([*pre, BIN, *rts, design_path, *args], capture_output=True, text=True, timeout=timeout, env=dict(os.environ, MSYS_NO_PATHCONV='1'))
    return r.stdout + r.stderr


def build(path):
    e, mats, parts, extra = design()
    kc(path, 'new')
    out = kc(path, 'apply', *e, *mats)
    json.dump(dict(design=path, binary=BIN, parts=[dict(name=a, node=n, grade=g[0]) for a, n, g in parts], extra=extra),
              open(os.path.join(ROOT, 'docs', 'receipts', 'g6b', 'parts.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
    return out


def summary():
    return dict(pitch=PITCH, build=BUILD, coil_out_y=COIL_OUT, web_in_y=WEB_IN, z=dict(pole=Z_POLE, yoke=Z_YOKE, keeper=Z_KEEP, leg_top=Z_LEG, frame=Z_FRAME,
                skid=Z_SKID, upper=Z_UPPER, air_spring=(AS_Z, AS_Z + AS_H)), legs=(L0, L1, L2), coil_z=COIL_Z, air_spring_xy=(AS_X, AS_Y))


if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == 'build':
        out = build(sys.argv[2])
        print(out[-3000:])
    else:
        print(json.dumps(summary(), indent=1))
