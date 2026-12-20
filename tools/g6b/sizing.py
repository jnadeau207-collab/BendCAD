import json
import math
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MAG = json.load(open(os.path.join(ROOT, 'data', 'std', 'magnetic.json'), encoding='utf-8'))
MU0 = 4e-7 * math.pi
G0 = 9.80665
SIGMA = 5.670374419e-8

DESIGN = dict(
    car_load_kN=dict(v=25.0, label='PROJECTED', why='design choice: the share of car weight one bogie module carries; the module also lifts its own mass'),
    magnets=dict(v=2, label='PROJECTED', why='one U-core magnet under each of the two F-rails'),
    gap_mm=dict(v=8.0, label='PROJECTED', why='nominal levitation air gap, the value low-speed EMS lines run at (Linimo, Nagoya: about 8 mm)'),
    gap_band_mm=dict(v=(5.0, 11.0), label='PROJECTED', why='gap controller band: the module is checked at both extremes'),
    pole_w_mm=dict(v=30.0, label='PROJECTED', why='pole face width, equal to the rail leg width so the lateral force restores'),
    magnet_L_mm=dict(v=1000.0, label='PROJECTED', why='magnet length along the track'),
    lam_t_mm=dict(v=0.5, label='PROJECTED', why='M-19 lamination thickness (0.47 mm, 24 gauge class, rounded)'),
    stack_factor=dict(v=0.95, label='PROJECTED', why='lamination stacking factor'),
    leakage=dict(v=1.15, label='PROJECTED', why='core flux over gap flux: slot leakage between the poles'),
    yoke_t_mm=dict(v=32.0, label='PROJECTED', why='yoke depth: carries the pole flux at about the pole induction'),
    rail_leg_h_mm=dict(v=25.0, label='PROJECTED', why='F-rail leg height below the rail web'),
    rail_web_t_mm=dict(v=22.0, label='PROJECTED', why='F-rail web thickness between the legs'),
    J_A_mm2=dict(v=1.8, label='PROJECTED', why='continuous current density at the nominal gap, chosen for a naturally cooled coil inside class F'),
    fill=dict(v=0.6, label='PROJECTED', why='copper fill of a layer-wound rectangular-wire coil'),
    coil_h_mm=dict(v=100.0, label='PROJECTED', why='coil height along the pole'),
    coil_clear_mm=dict(v=2.0, label='PROJECTED', why='ground insulation between coil and core on every side'),
    coil_gap_mm=dict(v=6.0, label='PROJECTED', why='air channel between the two coils in the window'),
    frame_kg=dict(v=95.0, label='PROJECTED', why='sheet-metal frame, air-spring seat, skids and sensor bracket, checked against the CAD mass'),
    T_amb_C=dict(v=40.0, label='PROJECTED', why='hot ambient under the car'),
    emissivity=dict(v=0.9, label='PROJECTED', why='varnished winding surface'),
    insulation=dict(v=('F', 155.0), label='MEASURED', why='IEC 60085 thermal class F: 155 C'),
    rho_cu=dict(v=(1.0 / 58.0, 0.00393), label='MEASURED', why='annealed copper (IACS 100 %): 1/58 ohm mm2/m at 20 C, temperature coefficient 0.00393 /K'),
    density=dict(v=dict(cu=8960.0, m19=7650.0), label='MEASURED', why='copper 8960 kg/m3; M-19 electrical steel 7650 kg/m3'),
)


def v(k):
    return DESIGN[k]['v']


def pol(c, h):
    if h <= c[0][0]:
        return c[0][1] * h / c[0][0]
    for (h0, b0), (h1, b1) in zip(c, c[1:]):
        if h0 <= h <= h1:
            return b0 + (b1 - b0) * (math.log(h) - math.log(h0)) / (math.log(h1) - math.log(h0))
    return c[-1][1]


def bh(grade, B):
    c = MAG['grades'][grade]['curve']
    lo, hi = 1.0, 1.0e6
    for _ in range(200):
        h = math.sqrt(lo * hi)
        if pol(c, h) + MU0 * h < B:
            lo = h
        else:
            hi = h
    return math.sqrt(lo * hi)


def geometry(NI):
    w, J, f, hc = v('pole_w_mm'), v('J_A_mm2'), v('fill'), v('coil_h_mm')
    tc = NI / (2.0 * J * f * hc)
    pitch = w + 2.0 * (tc + 2.0 * v('coil_clear_mm')) + v('coil_gap_mm')
    return dict(pole_w_mm=w, coil_build_mm=tc, coil_h_mm=hc, pole_pitch_mm=pitch, pole_h_mm=hc + 2.0 * v('coil_clear_mm'),
                yoke_t_mm=v('yoke_t_mm'), yoke_w_mm=pitch + w, magnet_L_mm=v('magnet_L_mm'), NI_nom=NI)


def magnet(F_N, g_mm, geo):
    w = geo['pole_w_mm'] * 1e-3
    L = geo['magnet_L_mm'] * 1e-3
    g = g_mm * 1e-3
    Bg = math.sqrt(MU0 * F_N / (w * L))
    phi = Bg * w * L * v('leakage')
    b_pole = phi / (w * L * v('stack_factor'))
    b_yoke = phi / (geo['yoke_t_mm'] * 1e-3 * L * v('stack_factor'))
    b_leg = Bg * v('leakage')
    b_web = phi / (v('rail_web_t_mm') * 1e-3 * L)
    l_pole = 2.0 * (geo['pole_h_mm'] + 0.5 * geo['yoke_t_mm']) * 1e-3
    l_leg = 2.0 * (v('rail_leg_h_mm') + 0.5 * v('rail_web_t_mm')) * 1e-3
    l_span = geo['pole_pitch_mm'] * 1e-3
    gap = 2.0 * g * Bg / MU0
    iron = (bh('M-19', b_pole) * l_pole + bh('M-19', b_yoke) * l_span + bh('STEEL-HOT-ROLLED-LOW-C', b_leg) * l_leg
            + bh('STEEL-HOT-ROLLED-LOW-C', b_web) * l_span)
    return dict(gap_mm=g_mm, force_N=F_N, B_gap_T=Bg, B_pole_T=b_pole, B_yoke_T=b_yoke, B_rail_leg_T=b_leg, B_rail_web_T=b_web,
                NI_At=gap + iron, NI_gap_At=gap, NI_iron_At=iron, pole_area_m2=w * L)


def mean_turn(geo):
    return 2.0 * (geo['magnet_L_mm'] + geo['pole_w_mm'] + 4.0 * v('coil_clear_mm')) + math.pi * geo['coil_build_mm']


def loss(NI, geo, T):
    r20, a = v('rho_cu')
    J = v('J_A_mm2') * NI / geo['NI_nom']
    return r20 * (1 + a * (T - 20.0)) * mean_turn(geo) * 1e-3 * J * NI


def area(geo):
    outer = 2.0 * (geo['magnet_L_mm'] + geo['pole_w_mm'] + 2.0 * (2.0 * v('coil_clear_mm') + geo['coil_build_mm'])) * geo['coil_h_mm']
    top = mean_turn(geo) * geo['coil_build_mm']
    return 2.0 * (outer + top) * 1e-6


def h_surf(Ts, Ta, Lc):
    dT = max(Ts - Ta, 1e-6)
    return 1.42 * (dT / Lc) ** 0.25, v('emissivity') * SIGMA * ((Ts + 273.15) ** 4 - (Ta + 273.15) ** 4) / dT


def steady(NI, geo):
    Ta, A, T = v('T_amb_C'), area(geo), v('T_amb_C') + 50.0
    for _ in range(100):
        hc, hr = h_surf(T, Ta, geo['coil_h_mm'] * 1e-3)
        T = Ta + loss(NI, geo, T) / ((hc + hr) * A)
    hc, hr = h_surf(T, Ta, geo['coil_h_mm'] * 1e-3)
    return dict(loss_W=loss(NI, geo, T), T_C=T, h_conv=hc, h_rad=hr, area_m2=A, mean_turn_mm=mean_turn(geo))


def masses(geo):
    d = v('density')
    cu = geo['NI_nom'] / v('J_A_mm2') * mean_turn(geo) * 1e-9 * d['cu']
    core = (2.0 * geo['pole_w_mm'] * geo['pole_h_mm'] + geo['yoke_w_mm'] * geo['yoke_t_mm']) * geo['magnet_L_mm'] * 1e-9 * d['m19'] * v('stack_factor')
    return dict(copper_kg=cu, core_kg=core, magnet_kg=cu + core)


def cad_mass():
    p = os.path.join(ROOT, 'docs', 'receipts', 'g6b', 'checks.json')
    if not os.path.exists(p):
        return None
    ck = json.load(open(p, encoding='utf-8'))
    ms = {k: x['kg'] for k, x in ck.get('masses', {}).items() if x.get('kg') is not None and k != 'rail'}
    if not ms or any(x.get('kg') is None for k, x in ck.get('masses', {}).items() if k != 'rail'):
        return None
    return dict(module_kg=2.0 * sum(ms.values()), per_side_kg=ms, binary=ck.get('binary'),
                why='every CAD part of one side (frame, air spring, skids, keepers, core, coils, bracket, sensor, screws) from certified kernel volumes times the assigned densities, both sides; the rail is the track')


def solve():
    load, n = v('car_load_kN') * 1e3, v('magnets')
    geo, m_mag = geometry(10000.0), 150.0
    cad = cad_mass()
    for _ in range(60):
        F = (load + G0 * (cad['module_kg'] if cad else n * m_mag + v('frame_kg'))) / n
        geo = geometry(magnet(F, v('gap_mm'), geo)['NI_At'])
        m_mag = masses(geo)['magnet_kg']
    return F, geo, [magnet(F, g, geo) for g in (v('gap_band_mm')[0], v('gap_mm'), v('gap_band_mm')[1])], masses(geo), cad


def n_mag_proj(ms):
    return v('magnets') * ms['magnet_kg'] + v('frame_kg')


def main():
    F, geo, rows, ms, cad = solve()
    nom, big = rows[1], rows[2]
    st = steady(nom['NI_At'], geo)
    ins, Ta = v('insulation')[1], v('T_amb_C')
    hA = (st['h_conv'] + st['h_rad']) * st['area_m2']
    pk = loss(big['NI_At'], geo, ins)
    tau = ms['copper_kg'] * 385.0 / hA
    t_end = Ta + pk / hA
    minutes = -tau * math.log((t_end - ins) / (t_end - st['T_C'])) / 60.0 if t_end > ins else math.inf
    rep = dict(
        source='tools/g6b/sizing.py: Maxwell stress B^2/(2 mu0) over both pole faces carrying the car share and the module mass; magnetomotive force over the two gaps plus the M-19 core and hot-rolled rail paths at their B-H curves (data/std/magnetic.json, Metals Handbook 1961 Fig. 17 via FEMM); coil window, mean turn and copper loss from the coil geometry; steady temperature by natural convection (McAdams h = 1.42 (dT/L)^0.25, laminar vertical plate) plus radiation from the coil outer and top faces',
        label='COMPUTED', design={k: dict(v=d['v'], label=d['label'], why=d['why']) for k, d in DESIGN.items()},
        force_per_magnet_N=F, geometry=geo, gap_rows=rows, masses=ms,
        module_mass=dict(label='MEASURED', **cad) if cad else dict(label='PROJECTED', module_kg=n_mag_proj(ms), why='analytic copper and core per magnet plus frame_kg, before any CAD exists'),
        coil=dict(J_nominal_A_mm2=v('J_A_mm2'), J_max_gap_A_mm2=v('J_A_mm2') * big['NI_At'] / nom['NI_At'], fill=v('fill'),
                  copper_area_per_coil_mm2=nom['NI_At'] / (2.0 * v('J_A_mm2')), turns='N I = NI / 2 per coil, two coils in series; N follows the supply current: N = NI / (2 I)',
                  nominal=st, insulation_class_C=ins, margin_nominal_C=ins - st['T_C'],
                  max_gap=dict(loss_at_class_limit_W=pk, time_constant_s=tau, minutes_from_nominal_to_class_limit=minutes,
                               note='the 11 mm gap is the controller band edge, a transient: the coil heats from its nominal steady state with the time constant of its copper')),
        lateral_restoring_N=F * v('gap_mm') / v('pole_w_mm'),
        lateral_model='pole-overlap co-energy at constant current: F_y = F_lift g / w per magnet once the offset exceeds the fringe width; fringing neglected (it only adds restoring force)')
    out = os.path.join(ROOT, 'docs', 'receipts', 'g6b')
    os.makedirs(out, exist_ok=True)
    json.dump(rep, open(os.path.join(out, 'sizing.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
    print('force per magnet', round(F), 'N; geometry', {k: round(x, 2) for k, x in geo.items()})
    for r in rows:
        print(f"gap {r['gap_mm']} mm: B {r['B_gap_T']:.3f} T pole {r['B_pole_T']:.2f} yoke {r['B_yoke_T']:.2f} leg {r['B_rail_leg_T']:.2f} web {r['B_rail_web_T']:.2f}; NI {r['NI_At']:.0f} A-t (iron {r['NI_iron_At']:.0f})")
    print('masses', {k: round(x, 1) for k, x in ms.items()})
    print('nominal coil', {k: round(x, 2) for k, x in st.items()}, 'margin', round(ins - st['T_C'], 1), 'K')
    print('max-gap loss', round(pk), 'W; tau', round(tau), 's; minutes from nominal to class limit', round(minutes, 1))
    print('lateral restoring per magnet', round(rep['lateral_restoring_N']), 'N')


if __name__ == '__main__':
    main()
