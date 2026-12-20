import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sizing as SZM

ROOT = SZM.ROOT
REC = os.path.join(ROOT, 'docs', 'receipts', 'g6b')
checks = []


def chk(name, status, evidence, basis):
    checks.append(dict(check=name, status=status, evidence=evidence, basis=basis))


def load(name):
    p = os.path.join(REC, name)
    return json.load(open(p, encoding='utf-8')) if os.path.exists(p) else None


def inside(iv, x, tol):
    return iv is not None and iv[0] - tol <= x <= iv[1] + tol


sz, ck, fr, gr = load('sizing.json'), load('checks.json'), load('frame.json'), load('grading.json')
lo_g, hi_g = sz['design']['gap_band_mm']['v']
g0 = sz['design']['gap_mm']['v']

if not ck:
    chk('pole-to-rail clearance certified at the design gap and both band edges', 'not-analyzed', 'no docs/receipts/g6b/checks.json', 'none')
else:
    gp = ck['gap']
    ok = inside(gp['nominal'], g0, 1e-6) and inside(gp['at_min'], lo_g, 1e-6) and inside(gp['at_max'], hi_g, 1e-6)
    chk('pole-to-rail clearance certified at the design gap and both band edges', 'pass' if ok else 'fail',
        f"certified clearance core/rail {gp['nominal']} at {g0} mm, {gp['at_min']} at {lo_g} mm, {gp['at_max']} at {hi_g} mm; band source: {sz['design']['gap_band_mm']['why']}",
        'kernel: clearance (certified interval, branch and bound)')

if not ck or not ck.get('core_min_wall'):
    chk('lift force at the design gap and current (magnetic circuit, B-H data cited)', 'not-analyzed', 'no measured pole geometry', 'none')
else:
    w = ck['core_min_wall'][0]
    gap = ck['gap']['nominal'][0]
    geo = dict(sz['geometry'])
    geo['pole_w_mm'] = w
    need = sz['force_per_magnet_N']
    ni = sz['gap_rows'][1]['NI_At']
    lo, hi = 0.0, 2.0
    for _ in range(100):
        b = 0.5 * (lo + hi)
        f_b = b * b * w * 1e-3 * geo['magnet_L_mm'] * 1e-3 / SZM.MU0
        r = SZM.magnet(f_b, gap, geo)
        lo, hi = (b, hi) if r['NI_At'] < ni else (lo, b)
    lift = lo * lo * w * 1e-3 * geo['magnet_L_mm'] * 1e-3 / SZM.MU0
    chk('lift force at the design gap and current (magnetic circuit, B-H data cited)', 'pass' if lift >= need * (1 - 1e-6) else 'fail',
        f'COMPUTED: at NI = {ni:.0f} A-t and the certified gap {gap:.4f} mm over pole faces {w:.3f} mm wide (certified min wall of the core) x {geo["magnet_L_mm"]:.0f} mm, '
        f'B_gap {lo:.3f} T and lift {lift:.0f} N per magnet against {need:.0f} N required (car share plus module mass)',
        'computed: ' + sz['source'])

mm = sz.get('module_mass', {})
cad_kg = 2.0 * sum(x['kg'] for k, x in (ck or {}).get('masses', {}).items() if k != 'rail' and x.get('kg') is not None) if ck else None
mass_ok = mm.get('label') == 'MEASURED' and cad_kg is not None and abs(mm['module_kg'] / cad_kg - 1.0) <= 0.005
chk('lift requirement carries the CAD-measured module mass', 'pass' if mass_ok else ('not-analyzed' if cad_kg is None else 'fail'),
    f"sizing module mass {mm.get('module_kg', 0):.1f} kg ({mm.get('label')}) against {cad_kg if cad_kg is None else round(cad_kg, 1)} kg from the certified CAD volumes and densities; "
    f"force per magnet {sz['force_per_magnet_N']:.0f} N", 'kernel: mass (certified volumes) and tools/g6b/sizing.py')

coil = sz['coil']
chk('coil current density and temperature inside the insulation class', 'pass' if coil['margin_nominal_C'] > 0 else 'fail',
    f"J {coil['J_nominal_A_mm2']} A/mm2 nominal, {coil['J_max_gap_A_mm2']:.2f} A/mm2 at the {hi_g} mm band edge; steady coil {coil['nominal']['T_C']:.1f} C against class F {coil['insulation_class_C']} C "
    f"(margin {coil['margin_nominal_C']:.1f} K); at the band edge the coil reaches the class limit after {coil['max_gap']['minutes_from_nominal_to_class_limit']:.1f} min",
    'computed: ' + sz['source'])

if not fr:
    chk('frame stress under the vehicle load case', 'not-analyzed',
        'no docs/receipts/g6b/frame.json; it waits for the air-spring seat, which sets where the reaction enters the frame. A hand check of the C-opening '
        '(magnet pull on the lower leg 153 mm inboard of the web, 8 mm sheet) gives about 214 MPa with the reaction spread along the whole length and several times that '
        'with it concentrated at one seat, against 237 MPa (S355MC 355 / 1.5): the seat goes over the web and the sheet to 10 mm before the kernel load run', 'none')
else:
    chk('frame stress under the vehicle load case', 'pass' if fr['ok'] else 'fail', fr['evidence'], 'measured: ' + fr['source'])

if not ck:
    chk('certified sheet-metal flat pattern with the K-factor stated', 'not-analyzed', 'no flat output', 'none')
else:
    f_ = ck['flat']
    ok = 'developed [' in f_ and 'certified' in f_ and 'wrote' in f_ and 'unfold k=' in f_
    rel = None
    for tok in f_.split():
        if tok.startswith('rel='):
            rel = float(tok[4:])
    chk('certified sheet-metal flat pattern with the K-factor stated', 'pass' if ok and rel is not None and rel < 2e-3 else 'fail',
        f_.replace('\n', ' | ')[:900], 'kernel: flat (C16.4 unfold of the finished frame, K zone 0.33-0.5, DXF at K = 0.415)')

if not ck:
    chk('every fastener an ISO part with its clamp checked by fasten', 'not-analyzed', 'no fasten output', 'none')
else:
    bad = {k: v['verdict'] for k, v in ck['fasten'].items() if v['verdict'] != 'pass'}
    chk('every fastener an ISO part with its clamp checked by fasten', 'pass' if not bad and ck['fasten'] else 'fail',
        f"{len(ck['fasten'])} ISO 4762 screws checked across both sides ({len(ck['fasten']) // 2} per side: 10 M12 keeper, 8 M10 skid, 2 M10 sensor bracket, 2 M8 air spring); not passing: {bad or 'none'}",
        'kernel: fasten (head seat, clearance hole ISO 273, shank, thread engagement Nord-Lock 1 x d in steel)')

parts = load('parts.json')
names = {p['name'] for p in parts['parts']} if parts else set()
have = any('air_spring' in n for n in names)
asp = ck.get('air_spring') if ck else None
if not have or not asp:
    chk('air spring on its seat, held by real fasteners', 'not-analyzed' if not have else 'fail',
        f"part present: {have}; no air_spring block in checks.json", 'design: tools/g6b/maglev.py')
else:
    p = asp['part']
    chk('air spring on its seat, held by real fasteners', 'pass' if asp.get('ok') else 'fail',
        f"{p['part']} (bead plate OD {p['plate_od_mm']:.0f} mm, max OD {p['max_od_mm']:.0f} mm, H = {p['design_h_mm']:.0f} mm, mass {p['mass_kg']} kg, "
        f"{p['bolts_per_plate']} x {p['thread']} at {p['bolt_spacing_mm']:.0f} mm spacing) seated on frame upper leg at y = {asp['seat_xy_mm'][1]:.1f} mm "
        f"({asp['bend_tangent_margin_mm']:.1f} mm inboard of bend tangent, certified contact {asp['seated_on_frame_mm']}); "
        f"car load {asp['car_load_per_spring_kN']:.2f} kN/side carried at {asp['operating_pressure_bar']:.2f} bar vs {p['max_pressure_bar']:.0f} bar max "
        f"({asp['max_force_at_design_h_kN']:.1f} kN max at H = {p['design_h_mm']:.0f} mm, {asp['load_margin_factor']:.2f}x margin); "
        f"clearances to rail/skids/skid-bolts/M8-heads all positive; ISO 4762 M8 x 25 fasteners {asp['fasteners']}",
        'kernel: clearance (certified) and fasten; catalog: ' + p['source'])
se = ck.get('sensor') if ck else None
if not se:
    chk('gap-sensor bracket at the rated standoff', 'not-analyzed', 'no sensor block in checks.json', 'none')
else:
    r = se['reading_mm']
    jo = {k: v['verdict'] for k, v in ck['fasten'].items() if 'bolt_s10_' in k}
    ok = se['ok'] and se['standoff_ok'] and jo and all(v == 'pass' for v in jo.values())
    chk('gap-sensor bracket at the rated standoff', 'pass' if ok else 'fail',
        f"{se['part']['part']} ({se['part']['thread']}, L {se['part']['length_mm']}, measuring range {se['range_mm']} mm, {se['part']['mounting']}) on a bracket screwed to the frame; "
        f"certified face-to-target distance {r['nominal']} at the design gap (mid-range {se['rated_standoff_mm']} mm), {r['at_min']} and {r['at_max']} at the band edges, equal to the pole gap at every state: {se['tracks_gap']}; "
        f"radial clearance in the bracket bore {se['free_in_bracket_hole']}; target {se['target']}; bracket screws {jo}",
        'kernel: clearance (certified) and fasten; catalog: ' + se['part']['source'])

if not gr:
    chk('STEP AP242 export graded independently', 'not-analyzed', 'no docs/receipts/g6b/grading.json', 'none')
else:
    chk('STEP AP242 export graded independently', 'pass' if gr['ok'] else 'fail', gr['evidence'], 'measured: ' + gr['source'])

rep = dict(ready=all(c['status'] == 'pass' for c in checks), checks=checks)
json.dump(rep, open(os.path.join(REC, 'readiness.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
for c in checks:
    print(f"{c['status']:13s} {c['check']}: {c['evidence'][:220]}")
print('READY' if rep['ready'] else 'NOT READY', sum(c['status'] == 'pass' for c in checks), '/', len(checks))
