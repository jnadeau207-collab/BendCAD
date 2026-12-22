import json
import math
import os
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(__file__))
import joints as J
import threads as T

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bin/bc')
WORK = os.environ.get('G5_WORK', '/home/jesse/g5/r176')
IC, IA, IR, IS = J.IC, J.IA, J.IR, J.IS

CYC = json.load(open(os.path.join(ROOT, 'docs/receipts/g5/run1/cycle.json'), encoding='utf-8'))
RPM = CYC['shaft_rpm']

B_D, B_DO, B_W = 8.0, 22.0, 7.0
BALL_D = 3.969
BALL_N = 8
PITCH_R = 7.5
GROOVE_R = 0.52 * BALL_D
IR_LAND = 6.1
OR_LAND = 8.9
CAGE_RI, CAGE_RO, CAGE_W = 6.45, 8.55, 2.4

Z_FRONT_BRG = 30.0
Z_REAR_BRG = 138.0
R_JOURNAL = 4.0
R_SPACER = 5.0
Z_NOSE = -9.0
Z_TAIL = 180.0
Z_NUT_F, Z_NUT_R = -7.5, 172.0
Z_SPRING = Z_FRONT_BRG + B_W
SPR_RI, SPR_RO, SPR_T, SPR_H = 9.0, 10.9, 0.25, 0.15
Z_SPR_SEAT = Z_SPRING + SPR_T + SPR_H
SHAFT_TH_F = (-8.6, -1.4)
SHAFT_TH_R = (172.4, 179.6)

STD = json.load(open(os.path.join(ROOT, 'data/std/materials.json'), encoding='utf-8'))['grades']
BRG = json.load(open(os.path.join(ROOT, 'data/std/bearings.json'), encoding='utf-8'))
BEARING = BRG['bearings']['708 CE/HCP4A']
KSI, LBIN3 = 6.894757293168361, 27679.904710203125


def lit(key):
    m = BRG['materials'][key]
    return (key, m['rho'], m['cte'], m['E_MPa'], m['nu'])


STEEL, SIN = lit('BEARING-STEEL'), lit('SI3N4')
PEEK = lit('PEEK-GF30')
SPRING = '17-4PH-H1075'
FKM = ('FKM-VITON', 1850.0, 1.6e-4, 8.0, 0.49)
COPPER = ('CU-C11000', 8940.0, 1.65e-5, 117000.0, 0.34)
GRADES = {
    10: '17-4PH-H1075', 11: STEEL, 12: STEEL, 13: SIN, 14: PEEK, 15: '17-4PH-H1075', 16: SPRING,
    17: 'A286-AMS5732', 18: 'A286-AMS5732', 19: 'AL2618-T61', 20: 'AISI304-ANN', 22: 'HASTELLOY-X',
    23: 'AL-A356.0-T6', 24: 'AL-A356.0-T6', 26: 'IN718-AMS5383', 27: 'IN718-AMS5663', 28: 'INCONEL-625',
    29: 'AL-A356.0-T6', 30: 'AISI304-ANN', 31: 'AISI304-ANN', 32: '17-4PH-H1075', 33: 'AISI304-ANN',
    34: 'AISI304-ANN', 35: 'AISI304-ANN', 36: 'AISI304-ANN',
    37: FKM, 38: COPPER, 39: COPPER, 40: COPPER, 41: 'INCONEL-625', 42: 'AL-A356.0-T6',
    50: 'A286-AMS5732', 51: 'A286-AMS5732', 52: 'A286-AMS5732', 53: 'A286-AMS5732',
}


def grade_props(g):
    if isinstance(g, tuple):
        return g
    m = STD[g]
    return (g, m['rho'] * LBIN3, m['alpha'][0][1] * 1.8e-6, m['e'] * 1000.0 * KSI, m['nu'])


def grade_name(n):
    return grade_props(GRADES[n])[0]


def density(n):
    return grade_props(GRADES[n])[1]


R_CASE_O, T_CASE, Z_CASE0, Z_CASE1 = 54.0, 0.8, 14.0, 175.0
R_CASE_I = R_CASE_O - T_CASE
R_SPIGOT = 53.15
R_LIN_I, R_LIN_O, T_LIN, Z_LIN0 = 22.0, 46.0, 0.5, 60.0
LINER_ROWS = [(72.0, 18, 2.097, 12, 1.561), (95.0, 18, 2.723, 12, 1.901), (125.0, 12, 4.263, 12, 2.357)]
R_SHROUD = 33.28


def f(x):
    return repr(float(x))


def region(*pts_and_arcs):
    return '(region (path ' + ' '.join(pts_and_arcs) + '))'


def rz_region(pts):
    head = f'{f(pts[0][0])} {f(pts[0][1])}'
    segs = []
    for q in pts[1:] + [pts[0]]:
        if len(q) == 2:
            segs.append(f'(line {f(q[0])} {f(q[1])})')
        else:
            segs.append(f'(arc {f(q[2])} {f(q[3])} {f(q[4])} {f(q[0])} {f(q[1])} {q[5]})')
    return region(head, *segs)


def rev(nid, pts):
    return f'(node {nid} (revolve {rz_region(pts)}) {IC})'


def mv(nid, src, z):
    return f'(node {nid} (move {src} 0.0 0.0 {f(z)} 0) {IS})'


def radial_cyl(nid, r_cyl, r0, r1, phi, z, ids):
    a, b, c = ids(), ids(), ids()
    return [f'(node {a} (cylinder {f(r_cyl)} {f(r1 - r0)}) {IC})', f'(node {b} (rotate {a} y 90.0) {IS})',
            f'(node {c} (move {b} {f(r0)} 0.0 {f(z)} 0) {IS})', f'(node {nid} (rotate {c} z {f(phi)}) {IS})']


def axial_cyl(nid, r_cyl, x, y, z0, z1, ids):
    a = ids()
    return [f'(node {a} (cylinder {f(r_cyl)} {f(z1 - z0)}) {IC})', f'(node {nid} (move {a} {f(x)} {f(y)} {f(z0)} 0) {IS})']


def polar(r, deg):
    return r * math.cos(math.radians(deg)), r * math.sin(math.radians(deg))


def union_all(base, parts, ids):
    e, top = J.tree_union(parts, ids)
    n = ids()
    return e + [f'(node {n} (union {base} {top}) {IA})'], n


def cut_all(base, parts, ids):
    e, top = J.tree_union(parts, ids)
    n = ids()
    return e + [f'(node {n} (difference {base} {top}) {IR})'], n


def done(nid, prev):
    return f'(node {nid} (move {prev} 0.0 0.0 0.0 0) {IS})'


M3x6 = J.Screw(3.0, 6.0, 50)
M3x8 = J.Screw(3.0, 8.0, 51)
M3x10 = J.Screw(3.0, 10.0, 52)
SCREWS = [M3x6, M3x8, M3x10]

DIF_N = 6
DIF_R0, DIF_R1, DIF_A0, DIF_A1, DIF_T0, DIF_T1 = 38.5, 44.8, 64.0, 52.0, 0.6, 0.8
DIF_BOSS_R, DIF_BOSS_D = 42.5, 4.8
TUN_BOLT_R, NGV_BOLT_R, INTAKE_BOLT_R = 19.0, 17.5, 35.0
TUN_BOSS_R = 3.4


def dif_alpha(r):
    return math.radians(DIF_A0 + (DIF_A1 - DIF_A0) * (r - DIF_R0) / (DIF_R1 - DIF_R0))


def dif_theta(r, n=400):
    h = (r - DIF_R0) / n
    acc = 0.0
    for i in range(n):
        a, b = DIF_R0 + i * h, DIF_R0 + (i + 1) * h
        m = 0.5 * (a + b)
        acc += h / 6.0 * (math.tan(dif_alpha(a)) / a + 4.0 * math.tan(dif_alpha(m)) / m + math.tan(dif_alpha(b)) / b)
    return acc


def dif_vane(n=15):
    left, right = [], []
    for i in range(n):
        u = i / (n - 1)
        r = DIF_R0 + (DIF_R1 - DIF_R0) * u
        th = dif_theta(r)
        ta = math.tan(dif_alpha(r))
        tx, ty = math.cos(th) - ta * math.sin(th), math.sin(th) + ta * math.cos(th)
        l = math.hypot(tx, ty)
        nx, ny = -ty / l, tx / l
        t = DIF_T0 + (DIF_T1 - DIF_T0) * u + 4.0 * (math.sin(math.pi * (u ** 1.55)) ** 1.6)
        h = 0.5 * t
        x, y = r * math.cos(th), r * math.sin(th)
        left.append((x + h * nx, y + h * ny))
        right.append((x - h * nx, y - h * ny))
    pts = left + right[::-1]
    return region(f'{f(pts[0][0])} {f(pts[0][1])}', *[f'(line {f(x)} {f(y)})' for x, y in pts[1:] + [pts[0]]])


def dif_boss_xy(k):
    return polar(DIF_BOSS_R, math.degrees(dif_theta(DIF_BOSS_R)) + 360.0 / DIF_N * k)


J_COVER_CASE = J.Joint('cover_casing', M3x6, [('r-', 22.5 + 45.0 * k, R_CASE_O, 17.0) for k in range(8)],
                       'casing', T_CASE, 'front_cover', 6.8, 6.3)
J_EXH_CASE = J.Joint('exhaust_casing', M3x6, [('r-', 22.5 + 45.0 * k, R_CASE_O, 172.0) for k in range(8)],
                     'casing', T_CASE, 'exhaust', R_CASE_O - 48.0, 0.0, through=True)
J_DIF_COVER = J.Joint('diffuser_cover', M3x10, [('z+', *dif_boss_xy(k), 14.6) for k in range(6)],
                      'front_cover', 4.0, 'diffuser', 11.0, 10.5)
J_INTAKE_COVER = J.Joint('intake_cover', M3x10, [('z+', *polar(INTAKE_BOLT_R, 45.0 + 90.0 * k), -13.05) for k in range(4)],
                         'intake', 5.05, 'front_cover', 10.05, 0.0, through=True)
J_TUNNEL_DIF = J.Joint('tunnel_diffuser', M3x8, [('z-', *polar(TUN_BOLT_R, 60.0 * k), 38.5) for k in range(6)],
                       'tunnel', 3.0, 'diffuser', 8.7, 8.2)
J_NGV_TUNNEL = J.Joint('ngv_tunnel', M3x8, [('z-', *polar(NGV_BOLT_R, 30.0 + 60.0 * k), 148.0) for k in range(6)],
                       'ngv', 3.0, 'tunnel', 9.0, 8.5)
JOINTS = [J_COVER_CASE, J_EXH_CASE, J_DIF_COVER, J_INTAKE_COVER, J_TUNNEL_DIF, J_NGV_TUNNEL]


class Fitting:
    def __init__(self, nid, length_in, z0, z1):
        self.d, self.p, self.nid = 5.0, T.PITCH[5.0], nid
        self.L, self.z0, self.z1 = length_in, z0, z1

    def size(self):
        return 'M5'


WASHER_T = 1.0
GLOW = Fitting(31, 7.2, 1.3, 6.8)
ADAPTER = Fitting(36, 7.0, 1.3, 6.5)
BOSS_R1 = 59.0
FITTING_R1 = BOSS_R1 + WASHER_T
FUEL_PHI, FUEL_Z = 60.0, 45.5
LUBE_PHI, LUBE_Z = 210.0, 42.0
GLOW_PHI, GLOW_Z = 0.0, 85.0
J_GLOW = J.Joint('glow_plug', GLOW, [('r-', GLOW_PHI, BOSS_R1, GLOW_Z)], None, 0.0, 'casing', BOSS_R1 - 52.9, 0.0, through=True)
J_FUEL = J.Joint('fuel_port', ADAPTER, [('r-', FUEL_PHI, BOSS_R1, FUEL_Z)], None, 0.0, 'casing', BOSS_R1 - 52.9, 0.0, through=True)
J_LUBE = J.Joint('lube_port', ADAPTER, [('r-', LUBE_PHI, BOSS_R1, LUBE_Z)], None, 0.0, 'casing', BOSS_R1 - 52.9, 0.0, through=True)
PORTS = [J_GLOW, J_FUEL, J_LUBE]


def tapped_into(part):
    return [j for j in (JOINTS if JOINTS_ON else []) + (PORTS if PORTS_ON else []) if j.tapped == part]


def clamped_by(part):
    return [j for j in (JOINTS if JOINTS_ON else []) if j.clamp == part]


def joint_cuts(part, ids):
    e, cs = [], []
    for j in clamped_by(part):
        ce, c = j.clear_cutter(ids)
        e += ce
        cs.append(c)
    for j in tapped_into(part):
        ce, c = j.tap_cutter(ids)
        e += ce
        cs.append(c)
    return e, cs


JOINTS_MODE = os.environ.get('G5_JOINTS', '1')
JOINTS_ON = JOINTS_MODE == '1'
PORTS_ON = JOINTS_MODE in ('1', 'ports')


def finish(part, nid, base, ids, extra_cuts=()):
    e, cs = joint_cuts(part, ids)
    cs = list(extra_cuts) + cs
    if not cs:
        return e + [done(nid, base)]
    ce, n = cut_all(base, cs, ids)
    return e + ce + [done(nid, n)]


def shaft_edits():
    rc = T.ext_tooth(8.0, 1.0, T.ES_6G[8.0])[0]
    p = [(0.0, Z_NOSE), (rc - 0.25, Z_NOSE), (rc, Z_NOSE + 0.25), (rc, -1.0), (R_JOURNAL, -1.0), (R_JOURNAL, Z_SPRING),
         (R_SPACER, Z_SPRING), (R_SPACER, Z_REAR_BRG), (R_JOURNAL, Z_REAR_BRG), (R_JOURNAL, Z_NUT_R), (rc, Z_NUT_R),
         (rc, Z_TAIL - 0.25), (rc - 0.25, Z_TAIL), (0.0, Z_TAIL)]
    if not PORTS_ON:
        q = [(0.0, Z_NOSE), (R_JOURNAL, Z_NOSE), (R_JOURNAL, Z_SPRING), (R_SPACER, Z_SPRING), (R_SPACER, Z_REAR_BRG),
             (R_JOURNAL, Z_REAR_BRG), (R_JOURNAL, Z_TAIL), (0.0, Z_TAIL)]
        return [rev(1001, q), done(10, 1001)]
    return [rev(1001, p), done(10, 1001)]


def groove_z():
    dz = (GROOVE_R ** 2 - (PITCH_R - IR_LAND) ** 2) ** 0.5
    return B_W / 2 - dz, B_W / 2 + dz


def inner_ring_edits():
    z0, z1 = groove_z()
    p = [f'{f(B_D / 2)} 0.0', f'(line {f(IR_LAND)} 0.0)', f'(line {f(IR_LAND)} {f(z0)})',
         f'(arc {f(PITCH_R)} {f(B_W / 2)} {f(GROOVE_R)} {f(IR_LAND)} {f(z1)} cw)',
         f'(line {f(IR_LAND)} {f(B_W)})', f'(line {f(B_D / 2)} {f(B_W)})', f'(line {f(B_D / 2)} 0.0)']
    return [f'(node 11 (revolve {region(*p)}) {IC})']


def outer_ring_edits():
    dz = (GROOVE_R ** 2 - (OR_LAND - PITCH_R) ** 2) ** 0.5
    z0, z1 = B_W / 2 - dz, B_W / 2 + dz
    p = [f'{f(OR_LAND)} 0.0', f'(line {f(B_DO / 2)} 0.0)', f'(line {f(B_DO / 2)} {f(B_W)})',
         f'(line {f(OR_LAND)} {f(B_W)})', f'(line {f(OR_LAND)} {f(z1)})',
         f'(arc {f(PITCH_R)} {f(B_W / 2)} {f(GROOVE_R)} {f(OR_LAND)} {f(z0)} cw)', f'(line {f(OR_LAND)} 0.0)']
    return [f'(node 12 (revolve {region(*p)}) {IC})']


def ball_edits():
    return [f'(node 1301 (sphere {f(BALL_D / 2)}) {IC})',
            f'(node 13 (move 1301 {f(PITCH_R)} 0.0 {f(B_W / 2)} 0) {IS})']


def cage_edits():
    z0 = B_W / 2 - 1.0
    z1 = B_W / 2 + BALL_D / 2 + 0.1 + 0.6
    p = [(CAGE_RI, z0), (CAGE_RO, z0), (CAGE_RO, z1), (CAGE_RI, z1)]
    e = [rev(1401, p), f'(node 1402 (sphere {f(BALL_D / 2 + 0.1)}) {IC})',
         f'(node 1403 (move 1402 {f(PITCH_R)} 0.0 {f(B_W / 2)} 0) {IS})',
         f'(node 1410 (difference 1401 1403) {IR})']
    for k in range(1, BALL_N):
        a = 2 * math.pi * k / BALL_N
        e.append(f'(node {1420 + k} (move 1402 {f(PITCH_R * math.cos(a))} {f(PITCH_R * math.sin(a))} {f(B_W / 2)} 0) {IS})')
        e.append(f'(node {1410 + k} (difference {1410 + k - 1} {1420 + k}) {IR})')
    e.append(done(14, 1410 + BALL_N - 1))
    return e


def tunnel_edits():
    ids = J.Ids(150000)
    p = [(B_DO / 2, 28.0), (15.0, 28.0), (15.0, 35.5), (23.0, 35.5), (23.0, 38.5), (15.0, 38.5), (15.0, 138.0), (20.0, 138.0),
         (20.0, 145.0), (B_DO / 2, 145.0), (B_DO / 2, Z_REAR_BRG), (9.5, Z_REAR_BRG), (9.5, Z_SPR_SEAT), (B_DO / 2, Z_SPR_SEAT)]
    e = [rev(1501, p)]
    e += radial_cyl(1502, 1.05, 13.0, 15.6, LUBE_PHI, LUBE_Z, ids)
    e += radial_cyl(1503, 0.5, 9.2, 13.2, LUBE_PHI, LUBE_Z, ids)
    return e + finish('tunnel', 15, 1501, ids, [1502, 1503])


def spring_edits():
    p = [(SPR_RI, 0.0), (SPR_RO, SPR_H), (SPR_RO, SPR_H + SPR_T), (SPR_RI, SPR_T)]
    return [rev(16, p)]


def nut_edits(nid, z_nut, z_th0, width_af=13.0, h=6.5):
    r = width_af / 3 ** 0.5
    hx = ' '.join(f'(line {f(r * math.cos(math.pi / 3 * k))} {f(r * math.sin(math.pi / 3 * k))})' for k in range(1, 6)) + f' (line {f(r)} 0.0)'
    dw = 0.95 * width_af / 2
    c = (r + 0.1 - dw) * math.tan(math.radians(30.0))
    e0 = 0.1 / math.tan(math.radians(30.0))
    ch = [(0.0, -0.1), (dw - e0, -0.1), (r + 0.1, c), (r + 0.1, h - c), (dw - e0, h + 0.1), (0.0, h + 0.1)]
    rb, pts = T.int_tooth(8.0, 1.0)
    phase = T.SEAM_OFF + 2.0 * math.pi * (z_nut - 0.3 - z_th0) / 1.0
    if not PORTS_ON:
        return [f'(node {nid}1 (prism 0.0 {f(h)} (region (path {f(r)} 0.0 {hx}) (circle 0.0 0.0 {f(R_JOURNAL)}))) {IC})',
                rev(int(f'{nid}2'), ch), f'(node {nid}3 (intersection {nid}1 {nid}2) {IS})', done(nid, int(f'{nid}3'))]
    return [f'(node {nid}1 (prism 0.0 {f(h)} (region (path {f(r)} 0.0 {hx}))) {IC})', rev(int(f'{nid}2'), ch),
            f'(node {nid}3 (intersection {nid}1 {nid}2) {IS})',
            f'(node {nid}4 (cylinder {f(rb)} {f(h + 0.6)}) {IC})', f'(node {nid}5 (move {nid}4 0.0 0.0 -0.3 0) {IS})',
            f'(node {nid}8 (difference {nid}3 {nid}5) {IR})', done(nid, int(f'{nid}8'))]


def spacer_edits():
    return [rev(32, [(R_JOURNAL, 0.0), (6.0, 0.0), (6.0, 17.0), (R_JOURNAL, 17.0)])]


def casing_edits():
    ids = J.Ids(200000)
    e = [rev(2001, [(R_CASE_I, Z_CASE0), (R_CASE_O, Z_CASE0), (R_CASE_O, Z_CASE1), (R_CASE_I, Z_CASE1)])]
    bosses = []
    for phi, z in ((GLOW_PHI, GLOW_Z), (FUEL_PHI, FUEL_Z), (LUBE_PHI, LUBE_Z)):
        b = ids()
        e += radial_cyl(b, 4.0, 53.6, BOSS_R1, phi, z, ids)
        bosses.append(b)
    ue, n = union_all(2001, bosses, ids)
    return e + ue + finish('casing', 20, n, ids)


def liner_edits():
    ids = J.Ids(220000)
    a, b, t = R_LIN_I, R_LIN_O, T_LIN
    p = [(a, Z_LIN0), (b, Z_LIN0), (b, 149.5), (b - t, 149.5), (b - t, Z_LIN0 + t), (a + t, Z_LIN0 + t), (a + t, 150.5), (a, 150.5)]
    e = [rev(2201, p)]
    sticks, bores = [], []
    for k in range(6):
        x, y = polar(34.0, 30.0 + 60.0 * k)
        s1, s2 = ids(), ids()
        e += axial_cyl(s1, 2.25, x, y, 50.0, 85.0, ids) + axial_cyl(s2, 1.75, x, y, 49.5, 85.5, ids)
        sticks.append(s1)
        bores.append(s2)
    ue, n = union_all(2201, sticks, ids)
    e += ue
    holes = []
    rows = LINER_ROWS
    for z, no, ro, ni, ri in rows:
        for k in range(no):
            h = ids()
            e += radial_cyl(h, ro, b - t - 0.6, b + 0.6, 10.0 + 360.0 / no * k, z, ids)
            holes.append(h)
        for k in range(ni):
            h = ids()
            e += radial_cyl(h, ri, a - 0.6, a + t + 0.6, 15.0 + 360.0 / ni * k, z, ids)
            holes.append(h)
    h = ids()
    e += radial_cyl(h, 2.1, b - t - 0.6, b + 0.6, GLOW_PHI, GLOW_Z, ids)
    holes.append(h)
    ce, n2 = cut_all(n, bores + holes, ids)
    return e + ce + [done(22, n2)]


IMP_Z0, IMP_R2, IMP_RH1, IMP_RS1, IMP_G = 1.0, 35.6, 10.0, 25.0, 0.30
IMP_HUB_OD, IMP_R_HUB, IMP_Z_AX, IMP_R_SHR = 35.8, 24.0, 7.0, 10.6
IMP_LS = IMP_Z_AX + IMP_R_SHR * math.pi / 2
IMP_KA_DEG = 80.0


def imp_hub_pt(m):
    ka = math.radians(IMP_KA_DEG)
    hc_r = IMP_RH1 + IMP_R_HUB
    ar, az = hc_r - IMP_R_HUB * math.cos(ka), IMP_Z0 + IMP_R_HUB * math.sin(ka)
    l_arc = IMP_R_HUB * ka
    l_flat = max(0.0, IMP_R2 - ar)
    s = m * (l_arc + l_flat)
    if s < 0.0:
        return IMP_RH1, IMP_Z0 + s
    if s <= l_arc:
        a = s / IMP_R_HUB
        return hc_r - IMP_R_HUB * math.cos(a), IMP_Z0 + IMP_R_HUB * math.sin(a)
    return ar + (s - l_arc), az


def imp_shr_pt(m):
    s = m * IMP_LS
    if s <= IMP_Z_AX:
        return IMP_RS1 - 0.5 * (IMP_Z_AX - s) / 12.5, IMP_Z0 + s
    if m > 1.0:
        return IMP_R2 + s - IMP_LS, IMP_Z0 + IMP_Z_AX + IMP_R_SHR
    a = (s - IMP_Z_AX) / IMP_R_SHR
    return IMP_R2 - IMP_R_SHR * math.cos(a), IMP_Z0 + IMP_Z_AX + IMP_R_SHR * math.sin(a)


def imp_theta(m):
    a, b, s = 0.072, 0.0, m * IMP_LS
    if s <= IMP_LS:
        return -(a * s + (b - a) * s * s / (2 * IMP_LS))
    return -(IMP_LS * (a + b) / 2 + b * (s - IMP_LS))


IMP_ROOT_R, IMP_ROOT_A, IMP_ROOT_N, IMP_ROOT_EXT, IMP_OVER = 1.5, math.radians(12.0), 6, 0.4, 0.35
TOE_RF, TOE_RF_SPL, TOE_BACK, TOE_FALL, TOE_IN, TOE_TOP = 1.22, 1.2, 1.0, 0.35, 0.05, math.radians(80.0)


def imp_thick(m, m0, splitter):
    k = min(1.0, (m - m0) / 0.2)
    k = k * k * (3 - 2 * k)
    return (0.7 + 0.7 * k, 0.6 + 0.1 * k) if splitter else (1.15 + 2.00 * k - 0.50 * m, 0.95 + 0.35 * k - 0.15 * m)


def imp_frame(m):
    hr, hz = imp_hub_pt(m)
    sr, sz = imp_shr_pt(m)
    ln = math.hypot(sr - hr, sz - hz)
    ur, uz = (sr - hr) / ln, (sz - hz) / ln
    c, s = math.cos(imp_theta(m)), math.sin(imp_theta(m))
    return (hr * c, hr * s, hz), (ur * c, ur * s, uz), (-s, c, 0.0), ln


def frame_of(o, u, v):
    return '(frame ' + ' '.join(f(x) for x in (*o, *u, *v, 1.0)) + ')'


def imp_lean(m):
    a, b = imp_frame(m - 1e-4)[0], imp_frame(m + 1e-4)[0]
    v = imp_frame(m)[2]
    d = [q - p for p, q in zip(a, b)]
    ln = math.sqrt(sum(x * x for x in d))
    side = sum(x * y for x, y in zip(d, v)) / ln
    return [-x / ln for x in d], side, math.sqrt(1.0 - side * side)


def in_hub(r, z):
    hc_r, ka = IMP_RH1 + IMP_R_HUB, math.radians(IMP_KA_DEG)
    if z < IMP_Z0:
        return r < IMP_RH1 + 0.1 * (z - IMP_Z0)
    if r >= hc_r - IMP_R_HUB * math.cos(ka):
        return z > IMP_Z0 + IMP_R_HUB * math.sin(ka)
    return math.hypot(r - hc_r, z - IMP_Z0) > IMP_R_HUB


def imp_hub_y(o, u, v, t):
    lo, hi = -3.0, 3.0
    for _ in range(50):
        y = 0.5 * (lo + hi)
        q = [o[i] + t * v[i] + y * u[i] for i in range(3)]
        lo, hi = (y, hi) if in_hub(math.hypot(q[0], q[1]), q[2]) else (lo, y)
    return 0.5 * (lo + hi)


def imp_sec(m, m0, splitter=False):
    o, u, v, ln = imp_frame(m)
    top = ln - IMP_G
    th_h, th_s = imp_thick(m, m0, splitter)
    rad = IMP_ROOT_R
    half = lambda y: 0.5 * (th_h + (th_s - th_h) * (y + 0.6) / (top + 0.6))
    lean = imp_lean(m)[2]
    arc = []
    for i in range(IMP_ROOT_N + 1):
        t = IMP_ROOT_A + (math.pi / 2 - IMP_ROOT_A) * i / IMP_ROOT_N
        h, out = rad * (1 - math.cos(t)), rad * (1 - math.sin(t)) / lean
        y = h + imp_hub_y(o, u, v, half(h) + out)
        arc.append((y, half(y) + out))
    d = arc[0][1] + IMP_ROOT_EXT
    foot = (imp_hub_y(o, u, v, d) + rad * (1 - math.cos(IMP_ROOT_A)) - IMP_ROOT_EXT * math.tan(IMP_ROOT_A), d)
    base, tip = (foot[0] - 0.45, foot[1]), (top, half(top))
    neg = lambda q: (q[0], -q[1])
    side = [foot] + arc
    runs = [[neg(base), neg(foot)], [neg(q) for q in side], [neg(arc[-1]), neg(tip)], [neg(tip), tip], [tip, arc[-1]], side[::-1], [foot, base], [base, neg(base)]]
    return '(sec ' + ' '.join(run2(q) for q in runs) + ' ' + frame_of(o, u, v) + ')'


def root_flare(h, rad, a0):
    if h >= rad:
        return 0.0
    return rad - math.sqrt(rad * rad - (rad - h) ** 2)


def imp_toe(m0, splitter=False):
    o, u, v, _ = imp_frame(m0)
    w, side, lean = imp_lean(m0)
    w = [w[i] - sum(a * b for a, b in zip(w, u)) * u[i] for i in range(3)]
    ln = math.sqrt(sum(x * x for x in w))
    w = [x / ln for x in w]
    half = 0.5 * imp_thick(m0, m0, splitter)[0] - TOE_IN / lean
    rad, a0 = IMP_ROOT_R * (TOE_RF_SPL if splitter else TOE_RF), IMP_ROOT_A
    out0, h0 = rad * (1 - math.sin(a0)), rad * (1 - math.cos(a0))
    near = rad * (1 - math.sin(TOE_TOP))

    def height(d):
        return h0 - (d - out0) * math.tan(a0) if d >= out0 else root_flare(max(d, near), rad, a0)

    def dist(x, t):
        ex = max(abs(t) - half, 0.0)
        fwd = x + TOE_IN / lean
        k = -math.copysign(1.0, t) * side
        if fwd <= 0.0 or (ex > 0.0 and fwd + k * ex <= 0.0):
            return ex * lean
        cap, across = fwd * lean, abs(t) + k * fwd - half
        return math.hypot(cap, across) if across > 0.0 else cap

    xs = [-TOE_BACK, -0.6 * TOE_BACK, -0.25 * TOE_BACK] + [1.15 * rad / lean * (1 - math.cos(math.pi / 14 * i)) for i in range(8)]
    es = [k * rad / lean for k in (1.1, 0.72, 0.4, 0.18, 0.06, 0.012)]
    secs = []
    for t in [-half - e for e in es] + [-0.5 * half, 0.5 * half] + [half + e for e in es[::-1]]:
        at = [o[i] + t * v[i] for i in range(3)]
        top = [(x, imp_hub_y([at[i] + x * w[i] for i in range(3)], u, v, 0.0) + height(dist(x, t)) + TOE_FALL * min(x, 0.0)) for x in xs]
        bot = min(q[1] for q in top) - 0.6
        runs = [top, [top[-1], (top[-1][0], bot)], [(top[-1][0], bot), (-TOE_BACK, bot)], [(-TOE_BACK, bot), top[0]]]
        secs.append('(sec ' + ' '.join(run2(q) for q in runs) + ' ' + frame_of(at, w, u) + ')')
    return ' '.join(secs)


def imp_stations(a, b, n):
    kink = IMP_R_HUB * math.radians(IMP_KA_DEG)
    kink /= kink + max(0.0, IMP_R2 - (IMP_RH1 + IMP_R_HUB * (1 - math.cos(math.radians(IMP_KA_DEG)))))
    near = [kink + d for d in (-0.025, -0.008, 0.008, 0.025)]
    return sorted([m for m in (a + (b - a) * i / n for i in range(n + 1)) if abs(m - kink) > 0.04] + near)


def ring_of(base, srcs):
    e, ids = [], []
    for k, (src, ang) in enumerate(srcs):
        e.append(f'(node {base + 10 + k} (rotate {src} z {f(ang)}) {IS})')
        ids.append(base + 10 + k)
    nxt = [base + max(50, 11 + len(srcs))]

    def nid():
        nxt[0] += 1
        return nxt[0] - 1
    t, top = J.tree_union(ids, nid)
    return e + t, top


def ring_union(base, src, n, first, step_deg, phase=0.0):
    e, top = ring_of(base, [(src, phase + step_deg * k) for k in range(n)])
    e.append(f'(node {base + 99} (union {first} {top}) {IA})')
    return e, base + 99


def imp_hub_poly(n=160):
    z0, ka, hc_r = IMP_Z0, math.radians(IMP_KA_DEG), IMP_RH1 + IMP_R_HUB
    arc = [(hc_r - IMP_R_HUB * math.cos(ka * k / n), z0 + IMP_R_HUB * math.sin(ka * k / n)) for k in range(n + 1)]
    az = arc[-1][1]
    return [(4.0, z0 - 2), (IMP_RH1 - 0.2, z0 - 2)] + arc + [(IMP_HUB_OD, az), (IMP_HUB_OD, z0 + 26.5), (10.5, z0 + 26.5), (10.5, z0 + 29), (4.0, z0 + 29)]


def impeller_edits():
    z0 = IMP_Z0
    ka = math.radians(IMP_KA_DEG)
    hc_r = IMP_RH1 + IMP_R_HUB
    ar, az = hc_r - IMP_R_HUB * math.cos(ka), z0 + IMP_R_HUB * math.sin(ka)
    hub = [f'{f(4.0)} {f(z0 - 2)}', f'(line {f(IMP_RH1 - 0.2)} {f(z0 - 2)})', f'(line {f(IMP_RH1)} {f(z0)})',
           f'(arc {f(hc_r)} {f(z0)} {f(IMP_R_HUB)} {f(ar)} {f(az)} cw)', f'(line {f(IMP_HUB_OD)} {f(az)})',
           f'(line {f(IMP_HUB_OD)} {f(z0 + 26.5)})', f'(line {f(10.5)} {f(z0 + 26.5)})', f'(line {f(10.5)} {f(z0 + 29)})',
           f'(line {f(4.0)} {f(z0 + 29)})', f'(line {f(4.0)} {f(z0 - 2)})']
    end = 1.0 + IMP_OVER / IMP_LS
    main = ' '.join(imp_sec(m, 0.02) for m in imp_stations(0.02, end, 14))
    spl = ' '.join(imp_sec(m, 0.45, splitter=True) for m in imp_stations(0.45, end, 10))
    e = [f'(node 1901 (revolve {region(*hub)}) {IC})',
         f'(node 1911 (skin {main}) {IC})', f'(node 1912 (skin {spl}) {IC})',
         f'(node 1913 (skin {imp_toe(0.02)}) {IC})', f'(node 1914 (skin {imp_toe(0.45, splitter=True)}) {IC})',
         f'(node 1903 (union 1911 1913) {IA})', f'(node 1904 (union 1912 1914) {IA})', f'(node 1905 (rotate 1904 z 30.0) {IS})',
         rev(1906, [(IMP_R2, 20.0), (39.0, 20.0), (39.0, 32.0), (IMP_R2, 32.0)])]
    r, top = ring_of(1920, [(1903 if j == 0 else 1905, 60.0 * k) for k in range(6) for j in range(2)])
    return e + r + [f'(node 1998 (union 1901 {top}) {IA})', f'(node 1999 (difference 1998 1906) {IR})', done(19, 1999)]


def front_cover_edits():
    ids = J.Ids(230000)
    z_shr = IMP_Z0 + IMP_Z_AX
    p = [(24.5, -8.0), (38.0, -8.0), (38.0, -3.0), (31.0, -3.0), (27.5, 1.0), (27.5, 7.0), (35.0, 14.6), (46.5, 14.6),
         (46.5, 14.0), (R_SPIGOT, 14.0), (R_SPIGOT, 19.0), (52.15, 19.0), (52.15, 20.2), (R_SPIGOT, 20.2),
         (R_SPIGOT, 25.6), (52.5, 25.6), (45.5, 18.6, 45.5, 25.6, 7.0, 'cw'),
         (IMP_R2, 18.6), (IMP_RS1, z_shr, IMP_R2, z_shr, IMP_R_SHR, 'ccw'), (24.5, -2.0)]
    return [rev(2301, p)] + finish('front_cover', 23, 2301, ids)


def diffuser_edits():
    ids = J.Ids(240000)
    p = [(15.5, 28.0), (36.3, 28.0), (36.3, 24.635), (45.0, 24.635), (46.5, 26.135, 45.0, 26.135, 1.5, 'ccw'),
         (46.5, 40.0), (45.0, 40.0), (45.0, 30.5), (15.5, 30.5)]
    e = [rev(2401, p), f'(node 2402 (prism 18.6 24.9 {dif_vane()}) {IC})']
    vanes, bosses, tun, strs = [], [], [], []
    for k in range(DIF_N):
        n = ids()
        e.append(f'(node {n} (rotate 2402 z {f(360.0 / DIF_N * k)}) {IS})')
        vanes.append(n)
    for k in range(6):
        n = ids()
        e += axial_cyl(n, DIF_BOSS_D / 2, *dif_boss_xy(k), 18.65, 24.9, ids)
        bosses.append(n)
        n = ids()
        e += axial_cyl(n, TUN_BOSS_R, *polar(TUN_BOLT_R, 60.0 * k), 30.3, 35.5, ids)
        tun.append(n)
    vane = airfoil(12.0, 0.08, math.tan(math.radians(60.0)), 0.0, 0.35)
    e.append(f'(node 2403 (skin {foil_sec(45.8, 26.5, vane)} {foil_sec(52.0, 26.5, vane)}) {IC})')
    for k in range(STR_N):
        n = ids()
        e.append(f'(node {n} (rotate 2403 z {f(360.0 / STR_N * (k + 0.5))}) {IS})')
        strs.append(n)
    top = 2401
    for group in (vanes, bosses, tun, strs):
        ue, top = union_all(top, group, ids)
        e += ue
    return e + finish('diffuser', 24, top, ids)


STR_N = 18


def airfoil(c, tmax, s_in, s_out, te, n=11):
    a = (s_out - s_in) / (2.0 * c)
    up, lo = [], []
    for i in range(n):
        x = c * 0.5 * (1.0 - math.cos(math.pi * i / (n - 1)))
        q = x / c
        yt = 5.0 * tmax * c * (0.2969 * math.sqrt(q) - 0.1260 * q - 0.3516 * q * q + 0.2843 * q ** 3 - 0.1015 * q ** 4) + 0.5 * te * q
        yc = s_in * x + a * x * x
        th = math.atan(s_in + 2.0 * a * x)
        up.append((x - yt * math.sin(th), yc + yt * math.cos(th)))
        lo.append((x + yt * math.sin(th), yc - yt * math.cos(th)))
    return [lo[::-1] + up[1:], [up[-1], lo[-1]]]


def run2(pts):
    return '(run ' + ' '.join(f'{f(x)} {f(y)}' for x, y in pts) + ')'


def foil_sec(r, z_le, runs):
    fr = '(frame ' + ' '.join(f(x) for x in (r, 0.0, z_le, 0.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0)) + ')'
    return '(sec ' + ' '.join(run2(rn) for rn in runs) + ' ' + fr + ')'


NGV_N = 27
TUR_N = 23
NGV_REF_N, NGV_REF_EXIT_DEG, NGV_TE, NGV_RM = 19, 65.0, 0.3, 27.25
NGV_TC = 0.20


def ngv_exit_deg(n=None):
    n = NGV_N if n is None else n
    w = 2.0 * math.pi * NGV_RM * math.cos(math.radians(NGV_REF_EXIT_DEG)) - NGV_REF_N * NGV_TE
    return 65.0 if n == NGV_REF_N else math.degrees(math.acos((w + n * NGV_TE) / (2.0 * math.pi * NGV_RM)))


def ngv_zweifel(n=None, chord=7.0):
    n = NGV_N if n is None else n
    a2 = math.radians(ngv_exit_deg(n))
    return 2.0 * (2.0 * math.pi * NGV_RM / n / chord) * math.cos(a2) ** 2 * math.tan(a2)


NGV_HUB = [(9.5, 145.0), (21.95, 145.0), (21.95, 151.0), (22.0, 151.0), (22.0, 161.0), (20.5, 161.0), (20.5, 148.0), (9.5, 148.0)]


def ngv_shroud():
    return [(R_SHROUD, 153.5), (44.95, 150.0), (44.95, 146.0), (45.45, 146.0), (45.45, 151.0), (34.68, 155.2), (34.68, 174.0), (R_SHROUD, 174.0)]


def ngv_ring_region():
    return NGV_HUB + [NGV_HUB[0]] + ngv_shroud() + [ngv_shroud()[0]]


def ngv_edits():
    ids = J.Ids(260000)
    hub, shr = NGV_HUB, ngv_shroud()
    vane = airfoil(7.0, NGV_TC, 0.0, math.tan(math.radians(ngv_exit_deg())), NGV_TE)
    secs = ' '.join(foil_sec(r, 153.75, vane) for r in (21.4, 27.25, 33.6))
    e = [rev(2601, hub), rev(2602, shr), f'(node 2603 (union 2601 2602) {IA})', f'(node 2604 (skin {secs}) {IC})']
    r, prev = ring_union(2600, 2604, NGV_N, 2603, 360.0 / NGV_N)
    return e + r + finish('ngv', 26, prev, ids)


TUR_ROOT_MIN = 0.5
TUR_HUB, TUR_ZLE, TUR_ROOT_R, TUR_ROOT_A, TUR_ROOT_STEP, TUR_STOCK = 21.5, 163.25, 1.1 * TUR_ROOT_MIN, math.radians(12.0), 0.055, 0.5


def tur_foils(n=14):
    return airfoil(7.5, 0.16, math.tan(math.radians(38.0)), -math.tan(math.radians(62.0)), 0.4, n)[0], airfoil(7.5, 0.10, math.tan(math.radians(20.0)), -math.tan(math.radians(66.0)), 0.3, n)[0]


def tur_root_secs():
    n = 14
    s0, tip = tur_foils(n)[0], airfoil(7.5, 0.10, math.tan(math.radians(20.0)), -math.tan(math.radians(66.0)), 0.3, n)
    s1, lo_r, hi_r = tip[0], 20.9, 32.2
    k = (TUR_HUB - lo_r) / (hi_r - lo_r)
    ys = [a[1] + k * (b[1] - a[1]) for a, b in zip(s0, s1)]
    mid, half = 0.5 * (min(ys) + max(ys)), 0.5 * (max(ys) - min(ys))
    phi = math.asin(mid / TUR_HUB)
    cp, sp = math.cos(phi), math.sin(phi)
    h0, d0, cap = TUR_ROOT_R * (1 - math.cos(TUR_ROOT_A)), TUR_ROOT_R * (1 - math.sin(TUR_ROOT_A)), 1.2

    def out_at(h):
        if h >= h0:
            return root_flare(h, TUR_ROOT_R, TUR_ROOT_A)
        return cap - (cap - d0) * math.exp(-(h0 - h) / math.tan(TUR_ROOT_A) / (cap - d0))

    def foil_at(q):
        pts = []
        for a, b in zip(s0, s1):
            t = (q - (lo_r * cp + a[1] * sp)) / ((hi_r - lo_r) * cp + (b[1] - a[1]) * sp)
            pts.append((a[0] + t * (b[0] - a[0]), -(lo_r + t * (hi_r - lo_r)) * sp + (a[1] + t * (b[1] - a[1])) * cp))
        return pts

    def section(q):
        foil = foil_at(q)
        m = len(foil)
        if q < TUR_HUB + TUR_ROOT_R:
            sg = math.copysign(1.0, sum(foil[i][0] * foil[(i + 1) % m][1] - foil[(i + 1) % m][0] * foil[i][1] for i in range(m)))
            pts = []
            for i, p0 in enumerate(foil):
                a, b = foil[max(0, i - 1)], foil[min(m - 1, i + 1)]
                ln = math.hypot(b[0] - a[0], b[1] - a[1])
                tx, ty = (b[0] - a[0]) / ln, (b[1] - a[1]) / ln
                e = -1.0 if i == 0 else 1.0 if i == m - 1 else 0.0
                p = p0
                for _ in range(60):
                    d = out_at(math.hypot(q, p[1]) - TUR_HUB)
                    p = (p0[0] + d * (sg * ty + e * tx), p0[1] + d * (e * ty - sg * tx))
                pts.append(p)
            foil = pts
        return '(sec ' + run2(foil) + ' ' + run2([foil[-1], foil[0]]) + ' ' + frame_of((q * cp, q * sp, TUR_ZLE), (0.0, 0.0, 1.0), (-sp, cp, 0.0)) + ')'

    low = math.sqrt(TUR_HUB ** 2 - (half + 0.35) ** 2) - 0.03
    qs = [low + TUR_ROOT_STEP * i for i in range(int((TUR_HUB + TUR_ROOT_STEP - low) / TUR_ROOT_STEP) + 1)]
    g = TUR_ROOT_STEP
    while qs[-1] < TUR_HUB + TUR_ROOT_R:
        g *= 1.25
        qs.append(qs[-1] + g)
    return ' '.join(section(q) for q in qs + [qs[-1] + 0.4, 24.0]) + ' ' + foil_sec(hi_r, TUR_ZLE, tip)


def turbine_edits():
    z0, z1 = 162.5, 171.5
    disc = [(4.0, 162.0), (12.0, 162.0), (12.0, 164.0), (18.0, 164.0), (18.0, z0 - TUR_STOCK), (TUR_HUB, z0 - TUR_STOCK), (TUR_HUB, z1 + TUR_STOCK),
            (18.0, z1 + TUR_STOCK), (18.0, 170.0), (12.0, 170.0), (12.0, 172.0), (4.0, 172.0)]
    e = [rev(2701, disc), f'(node 2702 (skin {tur_root_secs()}) {IC})',
         rev(2703, [(17.0, 160.0), (24.0, 160.0), (24.0, z0), (17.0, z0)]), rev(2704, [(17.0, z1), (24.0, z1), (24.0, 174.0), (17.0, 174.0)])]
    r, prev = ring_union(2700, 2702, TUR_N, 2701, 360.0 / TUR_N)
    return e + r + [f'(node 2797 (difference {prev} 2703) {IR})', f'(node 2798 (difference 2797 2704) {IR})', done(27, 2798)]


def exhaust_edits():
    ids = J.Ids(280000)
    shell = [(48.0, 169.0), (R_SPIGOT, 169.0), (R_SPIGOT, 169.3), (52.15, 169.3), (52.15, 170.4), (R_SPIGOT, 170.4),
             (R_SPIGOT, 176.5), (35.6, 176.5), (24.0, 230.0), (23.2, 230.0),
             (34.73, 176.5), (34.73, 170.0), (35.6, 170.0), (35.6, 175.0), (48.0, 175.0)]
    cone = [(9.0, 174.0), (21.0, 174.0), (5.0, 206.0), (0.0, 206.0), (0.0, 181.0), (9.0, 181.0)]
    env = [(0.0, 174.0), (35.2, 174.0), (35.2, 176.5), (23.6, 230.0), (0.0, 230.0)]
    e = [rev(2801, cone), f'(node 2802 (box 54.0 2.0 8.0) {IC})', f'(node 2803 (move 2802 6.0 -1.0 185.0 0) {IS})',
         rev(2804, env), f'(node 2805 (intersection 2803 2804) {IS})', rev(2806, shell)]
    r, top = ring_of(2800, [(2805, 60.0 + 120.0 * k) for k in range(3)])
    return e + r + [f'(node 2898 (union 2801 {top}) {IA})', f'(node 2899 (union 2898 2806) {IA})'] + finish('exhaust', 28, 2899, ids)


def intake_edits():
    ids = J.Ids(290000)
    p = [(24.5, -8.0), (38.0, -8.0), (38.0, -11.0), (26.5, -11.0), (26.5, -14.0), (34.5, -22.0, 34.5, -14.0, 8.0, 'ccw'),
         (34.5, -24.0), (24.5, -14.0, 34.5, -14.0, 10.0, 'cw')]
    return [rev(2901, p)] + finish('intake', 29, 2901, ids)


def rect_path(r0, r1, z0, z1):
    return f'(path {f(r0)} {f(z0)} (line {f(r1)} {f(z0)}) (line {f(r1)} {f(z1)}) (line {f(r0)} {f(z1)}) (line {f(r0)} {f(z0)}))'


def fuel_ring_edits():
    ids = J.Ids(300000)
    ring = f'(region {rect_path(32.5, 35.5, 44.0, 47.0)} {rect_path(33.0, 35.0, 44.5, 46.5)})'
    e = [f'(node 3001 (revolve {ring}) {IC})']
    adds, cuts = [], []
    for k in range(6):
        x, y = polar(34.0, 30.0 + 60.0 * k)
        a, b = ids(), ids()
        e += axial_cyl(a, 0.4, x, y, 46.6, 53.0, ids) + axial_cyl(b, 0.2, x, y, 46.0, 53.3, ids)
        adds.append(a)
        cuts.append(b)
    a, b = ids(), ids()
    e += radial_cyl(a, 1.0, 35.2, 55.5, FUEL_PHI, FUEL_Z, ids) + radial_cyl(b, 0.6, 34.2, 55.6, FUEL_PHI, FUEL_Z, ids)
    adds.append(a)
    cuts.append(b)
    ue, n = union_all(3001, adds, ids)
    ce, n2 = cut_all(n, cuts, ids)
    return e + ue + ce + [done(30, n2)]


def lube_tube_edits():
    ids = J.Ids(340000)
    e = radial_cyl(3401, 1.0, 13.2, 55.5, LUBE_PHI, LUBE_Z, ids) + radial_cyl(3402, 0.5, 12.9, 55.6, LUBE_PHI, LUBE_Z, ids)
    return e + [f'(node 3403 (difference 3401 3402) {IR})', done(34, 3403)]


def hexprism(nid, af, z0, z1):
    r = af / 3 ** 0.5
    hx = ' '.join(f'(line {f(r * math.cos(math.pi / 3 * k))} {f(r * math.sin(math.pi / 3 * k))})' for k in range(1, 6)) + f' (line {f(r)} 0.0)'
    return f'(node {nid} (prism {f(z0)} {f(z1)} (region (path {f(r)} 0.0 {hx}))) {IC})'


def m5_body(nid, fit, ids):
    c = ids()
    fit.core_prim = c * 10 + 1
    return J.cyl(c, (5.0 + 2.0 * T.ES_6G[5.0]) / 2.0, 0.0, fit.L), c


def canon_radial_sign(phi_deg):
    cx, sy = math.cos(math.radians(phi_deg)), math.sin(math.radians(phi_deg))
    c = cx if abs(sy) <= abs(cx) else sy
    return -1.0 if c < 0.0 else 1.0


def port_threads():
    out = []
    for fit, name in ((GLOW, 'glow'), (ADAPTER, 'fitting')):
        out.append(f'(thread {fit.body} {name} n{fit.core_prim}.c0.wall.0.0 M5 6g {f(fit.z0)} {f(fit.z1)})')
    out.append(f'(thread 31 glow n{GLOW.core_prim}.c0.wall.0.0 M5 6g {f(GLOW.z0)} {f(GLOW.z1)})')
    out.append(f'(thread 33 fuel n{ADAPTER.core_prim}.c0.wall.0.0 M5 6g {f(ADAPTER.z0)} {f(ADAPTER.z1)})')
    out.append(f'(thread 35 lube n{ADAPTER.core_prim}.c0.wall.0.0 M5 6g {f(ADAPTER.z0)} {f(ADAPTER.z1)})')
    for j in PORTS:
        s = canon_radial_sign(j.frames[0][1])
        z0, z1 = sorted((s * 53.2, s * 58.9))
        out.append(f'(thread 20 {j.name} n{j.tap_prim}.c0.wall.0.0 M5 6H {f(z0)} {f(z1)})')
    return out


TAPPED_NODE = {'front_cover': 23, 'exhaust': 28, 'diffuser': 24, 'tunnel': 15}


def joint_threads():
    out = []
    for j in JOINTS:
        nid = TAPPED_NODE[j.tapped]
        for k, (fr, prim) in enumerate(j.tap_prims):
            kind = fr[0]
            if kind == 'z+':
                z_start = fr[3] + j.t_clamp
                if j.name == 'intake_cover':
                    z0, z1 = -7.9, -3.1
                else:
                    z0, z1 = z_start + 0.1, fr[3] + j.thread_to
            elif kind == 'z-':
                z_hi = fr[3] - j.t_clamp
                z_lo = fr[3] - j.thread_to
                z0, z1 = z_lo, z_hi - 0.1
            else:
                s = canon_radial_sign(fr[1])
                r_hi = R_SPIGOT - 0.05
                r_lo = 48.1 if j.name == 'exhaust_casing' else (fr[2] - j.thread_to)
                z0, z1 = sorted((s * r_lo, s * r_hi))
            out.append(f'(thread {nid} {j.name}_{k} n{prim}.c0.wall.0.0 M3 6H {f(z0)} {f(z1)})')
    return out


def shaft_threads():
    return [f'(thread 10 front n1001.c0.wall.2.0 M8x1 6g {f(SHAFT_TH_F[0])} {f(SHAFT_TH_F[1])})',
            f'(thread 10 rear n1001.c0.wall.10.0 M8x1 6g {f(SHAFT_TH_R[0])} {f(SHAFT_TH_R[1])})',
            '(thread 17 m8 n174.c0.wall.0.0 M8x1 6H 0.0 6.5)', '(thread 18 m8 n184.c0.wall.0.0 M8x1 6H 0.0 6.5)',
            '(thread 4222 m8 n174.c0.wall.0.0 M8x1 6H 0.0 6.5)', '(thread 4223 m8 n184.c0.wall.0.0 M8x1 6H 0.0 6.5)']


def glow_edits():
    ids = J.Ids(310000)
    hx = ids()
    e = [hexprism(hx, 8.0, -4.0, 0.0)]
    be, core = m5_body(None, GLOW, ids)
    e += be
    el, term = ids(), ids()
    e += J.cyl(el, 1.1, GLOW.L - 0.1, 15.5 + WASHER_T) + J.cyl(term, 1.5, -6.0, -3.9)
    ue, n = union_all(hx, [core, el, term], ids)
    GLOW.body = n
    fr = ('r-', GLOW_PHI, FITTING_R1, GLOW_Z)
    pe, placed = J.place(n, fr, ids)
    return e + ue + pe + [done(31, placed)]


def adapter_edits():
    ids = J.Ids(360000)
    hx = ids()
    e = [hexprism(hx, 7.0, -3.0, 0.0)]
    be, core = m5_body(None, ADAPTER, ids)
    e += be
    barb, bore, sock = ids(), ids(), ids()
    e += J.cyl(barb, 1.5, -9.0, -2.9) + J.cyl(bore, 0.6, -9.3, ADAPTER.L + 0.3) + J.cyl(sock, 1.05, 3.0 + WASHER_T, ADAPTER.L + 0.3)
    ue, n = union_all(hx, [core, barb], ids)
    d1, d2 = ids(), ids()
    ADAPTER.body = d2
    e += ue + [f'(node {d1} (difference {n} {bore}) {IR})', f'(node {d2} (difference {d1} {sock}) {IR})', done(36, d2)]
    for nid, phi, z in ((33, FUEL_PHI, FUEL_Z), (35, LUBE_PHI, LUBE_Z)):
        pe, placed = J.place(36, ('r-', phi, FITTING_R1, z), ids)
        e += pe + [done(nid, placed)]
    return e


def seal_edits():
    ids = J.Ids(380000)
    rc, zc, rr = 52.67, 19.60, 0.46
    oring_pts = [f'{f(rc - rr)} {f(zc)}',
                 f'(arc {f(rc)} {f(zc)} {f(rr)} {f(rc + rr)} {f(zc)} ccw)',
                 f'(arc {f(rc)} {f(zc)} {f(rr)} {f(rc - rr)} {f(zc)} ccw)']
    e = [f'(node 3701 (revolve {region(*oring_pts)}) {IC})', done(37, 3701)]
    e.append(rev(380, [(2.55, -0.97), (4.00, -0.97), (4.00, -0.03), (2.55, -0.03)]))
    for nid, phi, z in ((38, GLOW_PHI, GLOW_Z), (39, FUEL_PHI, FUEL_Z), (40, LUBE_PHI, LUBE_Z)):
        pe, placed = J.place(380, ('r-', phi, BOSS_R1, z), ids)
        e += pe + [done(nid, placed)]
    e += [rev(4101, [(52.20, 169.40), (53.13, 169.40), (53.13, 170.30), (52.20, 170.30)]), done(41, 4101)]
    return e


def starter_mount_edits():
    ids = J.Ids(420010)
    flange = rev(420001, [(31.0, -13.05), (38.0, -13.05), (38.0, -11.05), (31.0, -11.05)])
    pod = rev(420002, [(12.0, -56.0), (14.0, -56.0), (14.0, -28.0), (9.0, -28.0), (9.0, -30.0), (12.0, -30.0)])
    sp = [(13.0, -31.0), (37.8, -31.0), (37.8, -12.0), (35.8, -12.0), (35.8, -28.2), (13.0, -28.2)]
    e = [flange, pod,
         f'(node 420003 (prism -1.5 1.5 {rz_region(sp)}) {IC})',
         f'(node 420004 (rotate 420003 x 90.0) {IS})']
    struts = []
    for k in range(4):
        n = ids()
        e.append(f'(node {n} (rotate 420004 z {f(90.0 * k)}) {IS})')
        struts.append(n)
    ue1, u1 = union_all(420001, [420002] + struts, ids)
    e += ue1
    holes = []
    for k in range(4):
        x, y = polar(INTAKE_BOLT_R, 45.0 + 90.0 * k)
        h = ids()
        e += axial_cyl(h, J.CLEAR[3.0], x, y, -13.35, -10.75, ids)
        holes.append(h)
    ce, n2 = cut_all(u1, holes, ids)
    return e + ce + [done(42, n2)]


def screw_edits():
    e = []
    for s in SCREWS:
        e += s.edits()
    return e


SCREW_BASE = 60000


def screw_instances():
    ids = J.Ids(SCREW_BASE)
    e, out = [], []
    for j in JOINTS:
        pe, ns = j.instances(ids)
        e += pe
        out += [(j, k, n) for k, n in enumerate(ns)]
    return e, out


def placement_edits():
    r, top = ring_of(4100, [(13, 360.0 * k / BALL_N) for k in range(BALL_N)])
    return r + [mv(4201, 11, Z_FRONT_BRG), mv(4202, 12, Z_FRONT_BRG), mv(4203, top, Z_FRONT_BRG), mv(4204, 14, Z_FRONT_BRG),
                mv(4211, 11, Z_REAR_BRG), mv(4212, 12, Z_REAR_BRG), mv(4213, top, Z_REAR_BRG), mv(4214, 14, Z_REAR_BRG),
                mv(4221, 16, Z_SPRING), mv(4222, 17, Z_NUT_F), mv(4223, 18, Z_NUT_R), mv(4224, 32, Z_REAR_BRG + B_W)]


def mat_edit(n, g):
    if isinstance(g, tuple):
        return f'(material {n} {g[0]} {g[1]!r} {g[2]!r} {g[3]!r} {g[4]!r})'
    return f'(material {n} {g})'


BLADE_NODES = {2702: 27, 1903: 19, 1904: 19, 2604: 26}


def materials():
    have = {int(x.split()[1]) for _, e in parts() for x in e if x.startswith('(node ')}
    ms = [mat_edit(n, g) for n, g in GRADES.items() if n in have] + [mat_edit(b, GRADES[p]) for b, p in BLADE_NODES.items() if b in have]
    for j, k, n in (screw_instances()[1] if JOINTS_ON else []):
        ms.append(mat_edit(n, 'A286-AMS5732'))
    return ms


def parts():
    return ([('screws', screw_edits())] if JOINTS_ON else []) + [('shaft', shaft_edits()), ('inner_ring', inner_ring_edits()), ('outer_ring', outer_ring_edits()),
            ('ball', ball_edits()), ('cage', cage_edits()), ('tunnel', tunnel_edits()), ('spring', spring_edits()),
            ('nut_front', nut_edits(17, Z_NUT_F, SHAFT_TH_F[0])), ('nut_rear', nut_edits(18, Z_NUT_R, SHAFT_TH_R[0])),
            ('spacer', spacer_edits()), ('casing', casing_edits()), ('liner', liner_edits()),
            ('impeller', impeller_edits()), ('front_cover', front_cover_edits()), ('diffuser', diffuser_edits()),
            ('ngv', ngv_edits()), ('turbine', turbine_edits()), ('exhaust', exhaust_edits()), ('intake', intake_edits()),
            ('fuel_ring', fuel_ring_edits()), ('lube_tube', lube_tube_edits())] + (
            [('glow_plug', glow_edits()), ('adapters', adapter_edits()), ('seals', seal_edits())] if PORTS_ON else []) + [
            ('starter_mount', starter_mount_edits()), ('placement', placement_edits())] + (
            [('screw_instances', screw_instances()[0])] if JOINTS_ON else [])


def wsl(*args, timeout=600):
    t0 = time.time()
    pre = ['wsl.exe', '-e'] if os.name == 'nt' else []
    p = subprocess.run(pre + list(args), capture_output=True, text=True, timeout=timeout,
                       env=dict(os.environ, MSYS_NO_PATHCONV='1'), stdin=subprocess.DEVNULL)
    return p.stdout + p.stderr, time.time() - t0


def wpath(fn):
    return fn if fn.startswith('/') else '/mnt/' + fn[0].lower() + fn[2:].replace(chr(92), '/')


PORT = int(os.environ.get('G5_PORT', '0'))
REQ = os.path.join(ROOT, '.g5req')


def ask(design, *args, timeout=600):
    import socket
    os.makedirs(REQ, exist_ok=True)
    t0 = time.time()
    fn = os.path.join(REQ, '%d.req' % int(t0 * 1e6))
    open(fn, 'w', newline=chr(10)).write(chr(10).join([f'{WORK}/{design}'] + list(args) + ['<<end>>']) + chr(10))
    wp = wpath(fn)
    s = socket.create_connection(('127.0.0.1', PORT), timeout=timeout)
    s.sendall((wp + chr(10)).encode())
    out = b''
    while True:
        d = s.recv(65536)
        if not d:
            break
        out += d
    s.close()
    os.remove(fn)
    return out.decode(), time.time() - t0


def cli(design, *args, timeout=int(os.environ.get('G5_APPLY_TIMEOUT', '600'))):
    if PORT and args and args[0] != 'new':
        return ask(design, *args, timeout=timeout)
    if sum(len(a) for a in args) < 24000:
        return wsl(BIN, f'{WORK}/{design}', *args, timeout=timeout)
    os.makedirs(REQ, exist_ok=True)
    fn = os.path.join(REQ, '%d.args' % int(time.time() * 1e6))
    open(fn, 'w', encoding='utf-8', newline=chr(10)).write(chr(10).join(args) + chr(10))
    wp = wpath(fn)
    out = wsl('bash', '-c', 'mapfile -t E < "$1"; exec "$2" "$3" "${E[@]}"', '_', wp, BIN, f'{WORK}/{design}', timeout=timeout)
    os.remove(fn)
    return out


if __name__ == '__main__':
    cmd = sys.argv[1]
    if cmd == 'build':
        name = sys.argv[2]
        only = sys.argv[3:]
        wsl('mkdir', '-p', WORK)
        if not only:
            print(cli(name, 'new')[0].strip())
        for tag, edits in parts():
            if only and tag not in only:
                continue
            out, dt = cli(name, 'apply', *edits)
            print(tag, 'committed' in out, round(dt, 1), '' if 'committed' in out else out[-800:])
        out, dt = cli(name, 'apply', *materials())
        print('materials', 'committed' in out, round(dt, 1), '' if 'committed' in out else out[-400:])
    elif cmd == 'blade':
        name, node = sys.argv[2], int(sys.argv[3])
        line = next(x for _, e in parts() for x in e if x.startswith(f'(node {node} '))
        wsl('mkdir', '-p', WORK)
        print(cli(name, 'new')[0].strip())
        out, dt = cli(name, 'apply', line, mat_edit(node, GRADES[BLADE_NODES[node]]))
        print(node, 'committed' in out, round(dt, 1), '' if 'committed' in out else out[-800:])
