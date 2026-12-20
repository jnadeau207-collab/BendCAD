import json
import os
import re
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maglev as MG

REC = os.path.join(MG.ROOT, 'docs', 'receipts', 'g6b')
NUM = r'(-?[0-9.]+(?:e[-+]?[0-9]+)?)'
SLICE = 20.0
H = float(os.environ.get('G6B_FRAME_H', '4.0'))
SEAT = dict(v=MG.AIR_SPRING['plate_od_mm'], label='MEASURED',
            why=f"{MG.AIR_SPRING['part']}: bead-plate OD {MG.AIR_SPRING['plate_od_mm']:.0f} mm seated on the upper leg at y = {MG.AS_Y:.1f} mm, 2.5 mm inboard of the upper-bend tangent")
YIELD = dict(v=355.0, label='MEASURED', why='EN 10149-2 S355MC: minimum yield strength ReH 355 MPa')
SF = dict(v=1.5, label='PROJECTED', why='design factor on yield for the static vehicle load case')
FAR = 1.0e6


def section_props():
    t, r = MG.T_SH, MG.R_SH
    legs = [(MG.L0, MG.Z_FRAME + t / 2.0), (MG.L2, MG.Z_UPPER + t / 2.0)]
    web_h = MG.L1
    web_z = MG.Z_FRAME + r + t + web_h / 2.0
    parts = [(L * t, z, L * t ** 3 / 12.0) for L, z in legs] + [(web_h * t, web_z, t * web_h ** 3 / 12.0)]
    a = sum(p[0] for p in parts)
    zc = sum(p[0] * p[1] for p in parts) / a
    i = sum(p[2] + p[0] * (p[1] - zc) ** 2 for p in parts)
    c = max(abs(MG.Z_FRAME - zc), abs(MG.Z_UPPER + t - zc))
    return dict(area_mm2=a, centroid_z_mm=zc, I_mm4=i, c_mm=c, note='straight legs and web only; the bend corners are left out, which lowers I and is conservative')


def longitudinal(F):
    sp = section_props()
    w = F / MG.MAG_L
    arm = MG.MAG_L / 2.0
    m = w * arm * arm / 2.0
    return dict(line_load_N_per_mm=w, moment_Nmm=m, stress_MPa=m * sp['c_mm'] / sp['I_mm4'], section=sp,
                model='the frame as a beam along the track, held at the air-spring seat (mid-length) and loaded by the magnet pull spread over the magnet length: M = w (L/2)^2 / 2, sigma = M c / I')


def main():
    F = MG.SZ['force_per_magnet_N']
    path = f'{MG.WORK}/frame_slice.bcd'
    MG.kc(path, 'new')
    sheet = f'(node 1 (sheet {MG.f(MG.T_SH)} {MG.f(SLICE)} {MG.f(MG.L0)} (up {MG.f(MG.R_SH)} {MG.f(MG.L1)}) (up {MG.f(MG.R_SH)} {MG.f(MG.L2)})) {MG.IC})'
    g = MG.SHEET
    out = MG.kc(path, 'apply', sheet, f'(material 1 {g[0]} {g[1]!r} {g[2]!r} {g[3]!r} {g[4]!r})')
    fz = F * SLICE / MG.MAG_L
    k0, k1 = (MG.HALF_GAUGE - MG.PITCH / 2.0 - MG.KEEP_W / 2.0) - MG.LEG0_Y, (MG.HALF_GAUGE + MG.PITCH / 2.0 + MG.KEEP_W / 2.0) - MG.LEG0_Y
    top = 2.0 * (MG.R_SH + MG.T_SH) + MG.L1
    half = SEAT['v'] / 2.0
    xc = MG.AS_Y - MG.LEG0_Y
    r_in = FAR + half * half / (2.0 * FAR) + 1e-6
    args = ['load', '1', repr(H), '0', repr(fz), '0', repr(k0), repr(MG.T_SH - 0.05), '-1', repr(k1), repr(MG.T_SH + 0.05), repr(SLICE + 1.0),
            'region', repr(xc), repr(top + FAR), '0', '0', '0', '1', '0', '-1', repr(r_in), '-1', repr(r_in), repr(SLICE + 1.0), '0', repr(SLICE + 1.0)]
    t = time.time()
    o = MG.kc(path, *args, timeout=86400)
    secs = time.time() - t
    va = re.search(r'max_von_mises_away_from_clamp_mpa \[' + NUM + ', ' + NUM + ', ' + NUM + r'\] est=' + NUM + ' bound=' + NUM, o)
    vm = re.search(r'max_von_mises_mpa \[' + NUM + ', ' + NUM + ', ' + NUM + r'\] est=' + NUM + ' bound=' + NUM, o)
    um = re.search(r'max_displacement_mm \[' + NUM + ', ' + NUM + ', ' + NUM + r'\] est=' + NUM + ' bound=' + NUM, o)
    lon = longitudinal(F)
    loc = float(va.group(4)) + float(va.group(5)) if va else None
    allow = YIELD['v'] / SF['v']
    total = (loc or 0.0) + lon['stress_MPa']
    ok = va is not None and total <= allow
    rep = dict(source='kernel load verb on a 20 mm slice of the C-frame section (curved T10, three levels, PCG): the magnet pull per unit length on the keeper footprint of the lower leg, '
                      'the upper leg held over the air-spring seat footprint against the web; plus the longitudinal beam bending of the same section; the two stresses added, which bounds their von Mises combination',
               binary=MG.BIN, design=path, slice_mm=SLICE, h=H, seat=SEAT, force_per_magnet_N=F, slice_force_N=fz, args=args, seconds=secs, sheet_mm=[MG.T_SH, MG.R_SH],
               local_away_from_clamp_MPa=va.groups() if va else None, local_peak_MPa=vm.groups() if vm else None, displacement_mm=um.groups() if um else None,
               levels=[ln for ln in o.splitlines() if ln.startswith('level')], longitudinal=lon, combined_bound_MPa=total, allowable_MPa=allow,
               yield_strength=YIELD, design_factor=SF, ok=ok,
               evidence=(f'C-opening stress in the {SLICE:.0f} mm slice {loc:.1f} MPa (estimate + bound, away from the held seat) + longitudinal bending {lon["stress_MPa"]:.1f} MPa = {total:.1f} MPa '
                         f'against {allow:.1f} MPa (S355MC yield 355 / 1.5), sheet {MG.T_SH:.0f} mm, seat {SEAT["label"]} {SEAT["v"]:.0f} mm over the web') if va else 'load verb gave no result: ' + o[-400:],
               raw=o[-2500:])
    json.dump(rep, open(os.path.join(REC, 'frame.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
    print(rep['evidence'])
    print(o[-1500:])


if __name__ == '__main__':
    main()
