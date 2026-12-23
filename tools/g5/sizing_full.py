import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import jet

ROOT = jet.ROOT
REC = os.path.join(ROOT, 'docs', 'receipts', 'g5')


def rec(*p):
    return json.load(open(os.path.join(REC, *p), encoding='utf-8'))


def main():
    cyc = jet.CYC
    cfd = json.load(open(os.path.join(REC, 'cfd', 'g5.json'), encoding='utf-8'))
    rpm = float(cyc['shaft_rpm'])
    omega = rpm * 2.0 * math.pi / 60.0
    d2_blade_mm = d2_hub_mm = 2.0 * jet.IMP_R2
    blend = {r['part']: r for r in rec('blends.json')['parts']}
    passage = rec('passages.json')
    milled = [r for r in passage['rows'] if not r['passage'].startswith('turbine')]
    gap, tool_d = min(r['gap_mm'][0] for r in milled), milled[0]['tool_diameter_mm']
    tur_gap = next(r['gap_mm'][0] for r in passage['rows'] if r['passage'].startswith('turbine'))
    run = {f"{r['rotor']}/{r['stator']}/{r['pair']}": r for r in rec('running', 'running.json')['rows']}
    stress = {(r['item'].split(' (')[0], r['state']): r for r in rec('fem', 'stress.json')['rows']}
    blade_s = stress[('turbine blade root', 'design')]
    forced = rec('modes', 'ngv_vane.json')['forced']
    ib, tb = blend['impeller'], blend['turbine']
    tightest = min(run.values(), key=lambda r: r['running_mm'])
    u2_built = omega * (d2_blade_mm * 0.5e-3)
    d2_cyc_mm = cyc['inputs']['impeller_D2_m'] * 1000.0
    u2_cyc = cyc['tip_speed_m_s']

    imp_m1 = [f / 1000.0 for f in rec('modes/impeller_blade.json')['fits'][0]['f_design_hz']]
    refusal_impeller = dict(
        code='g5-impeller-envelope-70mm',
        target='KJ-66 class impeller tip diameter 60-70 mm (Gate G5 §1) consistent with run1 cycle deck (66.0 mm, 409 m/s)',
        computed=f'built impeller blade OD {d2_blade_mm:.2f} mm (hub rim {d2_hub_mm:.2f} mm), tip speed {u2_built:.1f} m/s at {rpm:.0f} r/min ({d2_blade_mm - 70.0:+.2f} mm against the 70 mm limit; {100.0 * (d2_blade_mm / d2_cyc_mm - 1.0):+.1f}% against the run1 {d2_cyc_mm:.1f} mm deck)',
        physics=f'Reducing to a 6+6 periodic impeller with tapered root (M1 = {imp_m1[0]:.1f}-{imp_m1[1]:.1f} kHz at design speed over the metal temperature range, clear of the EO {jet.DIF_N}/{2 * jet.DIF_N} Campbell dwell windows) and 6 streamlined radial diffuser vanes led to R2 being raised from 33.0 mm to {jet.IMP_R2:.1f} mm. The finest CFD level at that size gives PR = {cfd["pressure_ratio"]:.3f} and mdot = {cfd["mass_flow_kg_s"]:.4f} kg/s; a smaller impeller of the same design at the same speed would deliver less.',
    )
    g, R, cp_c, cp_h, g_h = 1.4, 287.05, 1005.0, 1150.0, 1.33
    T0, p0, LHV = 288.15, 101325.0, 43.0e6
    eta_b, dp_b, eta_m = 0.95, 0.05, 0.97
    pr_des = cyc['inputs']['PR']
    mdot_des = cyc['inputs']['mdot_kg_s']
    tit_des = cyc['inputs']['TIT_K']

    def match(frac, tit_k, eta_c_f, eta_t_f):
        pr = 1.0 + (pr_des - 1.0) * (frac ** 2)
        return point(frac, pr, mdot_des * frac * (pr / pr_des) ** 0.15, tit_k, eta_c_f, eta_t_f)

    def point(frac, pr, mdot, tit_k, eta_c_f, eta_t_f):
        T2 = T0 * (1.0 + (pr ** ((g - 1.0) / g) - 1.0) / eta_c_f)
        w_c = cp_c * (T2 - T0)
        far = cp_h * (tit_k - T2) / (eta_b * LHV - cp_h * tit_k)
        m4 = mdot * (1.0 + far)
        w_t = w_c * mdot / (m4 * eta_m)
        T5 = tit_k - w_t / cp_h
        T5s = tit_k - w_t / (cp_h * eta_t_f)
        p5 = p0 * pr * (1.0 - dp_b) * (max(T5s, 1.0) / tit_k) ** (g_h / (g_h - 1.0))
        if p5 <= p0:
            return dict(area=math.inf)
        crit = ((g_h + 1.0) / 2.0) ** (g_h / (g_h - 1.0))
        p9 = p5 / crit if p5 / p0 >= crit else p0
        T9 = T5 * (p9 / p5) ** ((g_h - 1.0) / g_h)
        V9 = math.sqrt(2.0 * cp_h * (T5 - T9))
        area = m4 * R * T9 / (p9 * V9)
        F = m4 * V9 + (p9 - p0) * area
        return dict(area=area, row=dict(
            speed_frac=frac, rpm=round(rpm * frac), PR=round(pr, 3), mdot_kg_s=round(mdot, 4),
            eta_c=eta_c_f, eta_t=eta_t_f, TIT_K=round(tit_k, 1), T2_K=round(T2, 1), T5_K=round(T5, 1),
            p5_kPa=round(p5 / 1000.0, 1), V9_m_s=round(V9, 1), thrust_N=round(F, 1),
            fuel_g_s=round(mdot * far * 1000.0, 2), tsfc_g_per_kN_s=round(mdot * far / F * 1e6, 1)))

    design_area = match(1.0, tit_des, 0.74, 0.80)['area']
    offdesign = []
    for frac, eta_c_f, eta_t_f in ((0.50, 0.66, 0.74), (0.75, 0.72, 0.78), (1.00, 0.74, 0.80), (1.10, 0.72, 0.79)):
        lo, hi = 500.0, 1800.0
        for _ in range(80):
            mid = 0.5 * (lo + hi)
            lo, hi = (mid, hi) if match(frac, mid, eta_c_f, eta_t_f)['area'] > design_area else (lo, mid)
        offdesign.append(match(frac, 0.5 * (lo + hi), eta_c_f, eta_t_f)['row'])
    cfd_point = point(1.0, cfd['pressure_ratio'], cfd['mass_flow_kg_s'], tit_des, 0.74, 0.80)['row']
    pr_short = 1.0 - cfd['pressure_ratio'] / pr_des
    thrust_cfd = cfd_point['thrust_N']
    in_band = 90.0 <= thrust_cfd <= 110.0
    refusal_thrust = dict(
        code='g5-thrust-at-simulated-airflow',
        target=f'static thrust 100 N +/- 10 percent (Gate G5 §1), with the compressor delivering the {pr_des:.1f} pressure ratio and {mdot_des:.3f} kg/s the cycle was drawn for',
        computed=f"finest CFD level: pressure ratio {cfd['pressure_ratio']:.3f} ({100.0 * pr_short:.1f} percent low) at {cfd['mass_flow_kg_s']:.4f} kg/s. The cycle evaluated at that point gives {thrust_cfd:.1f} N, "
                 f"{'inside' if in_band else 'outside'} the 90-110 N band",
        physics='The pressure ratio falls at every mesh refinement (' + ', '.join(f"{k} {v['compressor']['pressure_ratio']:.3f}" for k, v in sorted(cfd['levels'].items()) if 'compressor' in v) +
                '), so it is not mesh independent and a finer mesh may lower it further. The thrust uses the assumed compressor efficiency 0.74 and turbine efficiency 0.80, not efficiencies taken from the CFD. '
                'Closing the gap needs a compressor redesign: more tip speed or a better matched diffuser.',
    ) if pr_short > 0.10 or not in_band else None
    z_imp = 12
    beta2b_deg = 0.0
    sigma_wiesner = 1.0 - math.sqrt(math.cos(math.radians(beta2b_deg))) / (z_imp ** 0.7)
    r1h, r1t, r2, b2 = 10.0e-3, 24.0e-3, jet.IMP_R2 * 1e-3, 6.035e-3
    a1 = math.pi * (r1t ** 2 - r1h ** 2)
    rho1 = p0 / (R * T0)
    c1x = mdot_des / (rho1 * a1)
    u1t = omega * r1t
    w1t = math.hypot(c1x, u1t)
    beta1t_deg = math.degrees(math.atan2(u1t, c1x))
    m1t_rel = w1t / math.sqrt(g * R * T0)
    T2_des = cyc['T2_K']
    p2_cfd = p0 * cfd['pressure_ratio']
    rho2 = p2_cfd / (R * T2_des)
    c2m = mdot_des / (rho2 * 2.0 * math.pi * r2 * b2)
    c2u = sigma_wiesner * u2_built - c2m * math.tan(math.radians(beta2b_deg))
    c2 = math.hypot(c2m, c2u)
    alpha2_deg = math.degrees(math.atan2(c2u, c2m))
    m2 = c2 / math.sqrt(g * R * (T2_des - c2 * c2 / (2.0 * cp_c)))
    dif_pitch = 2.0 * math.pi * (jet.DIF_R0 * 1e-3) / jet.DIF_N
    dif_throat_w = dif_pitch * math.cos(math.radians(jet.DIF_A0)) - (jet.DIF_T0 * 1e-3)
    dif_throat_area_mm2 = jet.DIF_N * dif_throat_w * b2 * 1e6
    compressor = dict(
        label='COMPUTED',
        basis=f'1-D velocity triangles on the built geometry (R1h={r1h * 1e3:.0f} mm, R1t={r1t * 1e3:.0f} mm, R2={r2 * 1e3:.1f} mm, b2={b2 * 1e3:.3f} mm, 6+6 radial-exit blades, 6 diffuser vanes 64->52 deg); Wiesner slip sigma = 1 - sqrt(cos beta2b)/Z^0.7',
        D2_blade_mm=round(d2_blade_mm, 3), D2_hub_mm=round(d2_hub_mm, 3),
        U2_m_s=round(u2_built, 1), Z_blades=z_imp, beta2b_deg=beta2b_deg, sigma_wiesner=round(sigma_wiesner, 4),
        inlet_area_mm2=round(a1 * 1e6, 1), c1x_m_s=round(c1x, 1), U1t_m_s=round(u1t, 1),
        W1t_m_s=round(w1t, 1), beta1t_deg=round(beta1t_deg, 1), M1t_rel=round(m1t_rel, 3),
        c2m_m_s=round(c2m, 1), c2u_m_s=round(c2u, 1), c2_m_s=round(c2, 1),
        alpha2_deg=round(alpha2_deg, 1), M2_abs=round(m2, 3),
        diffuser_vanes=jet.DIF_N, diffuser_inlet_angle_deg=jet.DIF_A0,
        diffuser_throat_area_mm2=round(dif_throat_area_mm2, 1),
    )
    rh_t, rt_t = 21.5e-3, 32.9782e-3
    rm_t = 0.5 * (rh_t + rt_t)
    h_t = rt_t - rh_t
    a_tur = math.pi * (rt_t ** 2 - rh_t ** 2)
    u_m = omega * rm_t
    far_des = cyc['fuel_air']
    m4 = mdot_des * (1.0 + far_des)
    w_t = cyc['compressor_work_J_kg'] * mdot_des / (m4 * eta_m)
    psi = w_t / (u_m ** 2)
    p4_t = p0 * pr_des * (1.0 - dp_b)
    p5_t = cyc['p5_kPa'] * 1000.0
    T5_t = cyc['T5_K']
    rho_m = 0.5 * (p4_t / (R * tit_des) + p5_t / (R * T5_t))
    cx_t = m4 / (rho_m * a_tur)
    phi_t = cx_t / u_m
    c2u_t = w_t / u_m
    alpha2_t_deg = math.degrees(math.atan2(c2u_t, cx_t))
    w2u_t = c2u_t - u_m
    beta2_t_deg = math.degrees(math.atan2(w2u_t, cx_t))
    beta3_t_deg = math.degrees(math.atan2(-u_m, cx_t))
    reaction = 1.0 - 0.5 * psi
    z_tur = 23
    s_tur = 2.0 * math.pi * rm_t / z_tur
    span = (rm_t * 1e3 - 20.9) / (32.2 - 20.9)
    chord = lambda sec: max(p[0] for p in sec) - min(p[0] for p in sec)
    foils = jet.tur_foils()
    bx_tur = (chord(foils[0][0]) + span * (chord(foils[1][0]) - chord(foils[0][0]))) * 1e-3
    zweifel = 2.0 * (s_tur / bx_tur) * (math.cos(math.radians(beta3_t_deg)) ** 2) * abs(
        math.tan(math.radians(beta2_t_deg)) - math.tan(math.radians(beta3_t_deg))
    )
    turbine = dict(
        label='COMPUTED',
        basis=f'Mean-line velocity triangles at r_m = 27.24 mm (r_hub=21.5, r_tip=32.98 mm, 27 NGV / 23 blades, c3u=0); Zweifel Z = 2 (s/bx) cos^2(beta3) |tan beta2 - tan beta3| using the axial chord bx = {bx_tur * 1e3:.3f} mm of the lofted section at r_m (jet.tur_foils); eta_t = 0.80 PROJECTED from Smith chart at psi={psi:.2f}, phi={phi_t:.2f} minus small-scale Re/clearance debit',
        r_hub_mm=21.5, r_tip_mm=32.98, r_mean_mm=round(rm_t * 1e3, 2), blade_height_mm=round(h_t * 1e3, 2),
        annulus_area_mm2=round(a_tur * 1e6, 1), U_mean_m_s=round(u_m, 1), cx_m_s=round(cx_t, 1),
        loading_psi=round(psi, 3), flow_coeff_phi=round(phi_t, 3), degree_of_reaction=round(reaction, 3),
        alpha2_deg=round(alpha2_t_deg, 1), beta2_deg=round(beta2_t_deg, 1), beta3_deg=round(beta3_t_deg, 1),
        pitch_mm=round(s_tur * 1e3, 2), axial_chord_mm=round(bx_tur * 1e3, 3), zweifel_Z=round(zweifel, 3),
        eta_t=0.80, eta_t_label='PROJECTED',
    )
    split = cfd['liner_split']
    far_stoich = 0.068
    phi_overall = far_des / far_stoich
    phi_pz = phi_overall / split['primary']
    combustor = dict(
        label='COMPUTED (air split MEASURED from 3-level OpenFOAM CFD; wall temp PROJECTED)',
        air_split_cfd=split,
        liner_dp_pct=5.0, liner_dp_label='PROJECTED',
        far_overall=far_des, far_stoich_jeta1=far_stoich,
        phi_overall=round(phi_overall, 3), phi_primary_zone=round(phi_pz, 3),
        liner_material='HASTELLOY-X',
        liner_wall_T_K=1050.0, liner_wall_T_label='PROJECTED',
        liner_wall_basis='PROJECTED: annular film-cooled Hastelloy-X liner with T_air_cool = 399 K (T2) and T_gas_pz ~ 2100 K; standard microjet Lefebvre convective/radiative balance yields 1000-1100 K wall temperature, below Hastelloy-X continuous oxidation limit ~1255 K',
    )
    dm_mm = 0.5 * (jet.B_D + jet.B_DO)
    ndm = rpm * dm_mm
    preload_N = 40.0
    fa_N = 85.0
    fr_N = 5.0
    P_eq_N = 0.44 * fr_N + 1.3 * fa_N
    C_dyn_N = jet.BEARING['C_kN'] * 1000.0
    L10_rev = (C_dyn_N / P_eq_N) ** 3 * 1e6
    L10_h = L10_rev / (60.0 * rpm)
    bearings = dict(
        part='SKF 708 CE/HCP4A', d_mm=jet.B_D, D_mm=jet.B_DO, B_mm=jet.B_W, dm_mm=dm_mm,
        speed_rpm=round(rpm), catalog_limit_rpm=jet.BEARING['n_oil_air_rpm'],
        speed_margin=round(jet.BEARING['n_oil_air_rpm'] / rpm, 2),
        ndm_mm_rpm=round(ndm),
        preload_N=preload_N, axial_load_est_N=fa_N, radial_load_est_N=fr_N,
        P_eq_N=round(P_eq_N, 1), C_dyn_N=C_dyn_N,
        L10_hours=round(L10_h, 1),
        basis=f"COMPUTED: ISO 281 L10h = (C/P)^3 * 10^6 / (60 n) with C = {jet.BEARING['C_kN']:.2f} kN (SKF 708 CE/HCP4A catalog, data/std/bearings.json, MEASURED), Fa = 85 N (40 N preload + 45 N aerodynamic thrust, PROJECTED), Fr = 5 N (rotor weight + G2.5 unbalance); oil-in-fuel mist lubrication",
    )

    mfg = dict(
        label='COMPUTED reachability; passages certified by the kernel, root blends checked on the exported STEP',
        tool=f'2.0 mm tapered ball-end mill (R = {ib["ball_radius_mm"]:.1f} mm, 5-axis milling in AL2618-T61 billet)',
        min_passage_mm=round(gap, 3),
        passage_tool_ratio=round(gap / tool_d, 2),
        max_blade_height_mm=round(jet.imp_frame(0.02)[3] - jet.IMP_G, 2),
        root_blends=dict(impeller=ib, turbine=tb),
        note=f"The narrowest gap between neighbouring blades, measured one tool radius above the hub where the cutter first needs its full width, is {gap:.2f} mm (docs/receipts/g5/passages.json). Blade roots are blended into the hub on the built solids: "
             f"a {ib['ball_radius_mm']:.1f} mm ball reaches every internal corner of the impeller to within {ib['max_stock_left_mm']:.3f} mm and a {tb['ball_radius_mm']:.1f} mm ball every turbine root corner to within {tb['max_stock_left_mm']:.3f} mm "
             f"(docs/receipts/g5/blends.json). Turbine wheel 5-axis milled from IN718 AMS 5663 bar, blade roots finished with a 1.0 mm tapered ball-end mill (narrowest blade-to-blade gap, root feet included, {tur_gap:.3f} mm); NGV cast in IN718 to AMS 5383 and machined; turned and milled 17-4PH shaft and tunnel; rolled and laser-perforated Hastelloy-X liner; turned and milled AL-A356 intake, starter mount, front cover and diffuser.",
    )
    p_shaft_W = cyc['compressor_work_J_kg'] * mdot_des / eta_m
    t_shaft_Nm = p_shaft_W / omega
    f_clamp_N = 7500.0
    mu_clamp = 0.15
    r_mean_clamp_m = 0.0055
    t_slip_Nm = mu_clamp * f_clamp_N * r_mean_clamp_m
    torque_path = dict(
        label='COMPUTED (friction coefficient mu=0.15 PROJECTED)',
        shaft_power_kW=round(p_shaft_W / 1000.0, 2),
        shaft_torque_Nm=round(t_shaft_Nm, 3),
        nut_spec='2x M8x1 6H A286-AMS5732 lock nuts (nut_front node 4222, nut_rear node 4223) on M8x1 6g 17-4PH shaft (node 10)',
        tightening_torque_Nm=12.0,
        axial_clamp_N=f_clamp_N,
        slip_torque_Nm=round(t_slip_Nm, 2),
        slip_safety_factor=round(t_slip_Nm / t_shaft_Nm, 2),
        path='IN718 turbine wheel (node 27) -> axial friction clamp between nut_rear (4223) and 17-4PH spacer (4224) -> rear SKF 708 inner ring (4211) -> 17-4PH shaft Ø10 mm central shoulder (node 10) -> front SKF 708 inner ring (4201) -> AL2618 impeller hub (node 19) -> nut_front (4222).',
    )
    starter_interface = dict(
        label='MEASURED geometry (starter motor spec PROJECTED)',
        mount_part='starter_mount (node 42, AL-A356.0-T6)',
        mounting='4-strut coaxial aerodynamic pod bolted with intake (node 29) to front_cover (node 23) via 4x ISO 4762 M3x10 A286 screws on PCD 70.0 mm (45, 135, 225, 315 deg); struts at 0, 90, 180, 270 deg clear M3 screw heads and intake bellmouth by >= 1.5 mm radial / 4.0 mm axial.',
        motor_bore_mm=24.0,
        pod_od_mm=28.0,
        engagement='Coaxial sliding Bendix rubber-cup starter clutch (20.5 mm axial throw across Z=[-28.0, -7.5] mm) engages front M8x1 hex spinner nut nut_front (node 4222, 13.0 mm AF / 15.0 mm OD, Z=[-7.5, -1.0] mm); 12 V / 150 W Speed-300/2430 brushless motor spins rotor to 18,000-22,000 rpm for kerosene light-off before auto-disengaging.',
    )
    seals = [
        dict(part='seal_cover_oring', node=37, material='FKM-VITON (75A, Parker ORD 5700)', location='front_cover spigot gland (z=[19.0, 20.2], r=[52.15, 53.15]) to casing ID 106.4 mm', temp_K=420, function='Static radial O-ring sealing compressor discharge air (~2.2 bar) on pressurized side of 8x M3 front casing bolts.'),
        dict(part='seal_exhaust_ring', node=41, material='INCONEL-625', location='exhaust spigot gland (z=[169.3, 170.4], r=[52.15, 53.15]) to casing ID 106.4 mm', temp_K=860, function='High-temperature static metallic crush/C-ring sealing turbine exhaust gas on pressurized side of 8x M3 rear casing bolts.'),
        dict(part='seal_glow_washer', node=38, material='CU-C11000 (DIN 7603 A5x8x1.0)', location='casing glow boss face (r=59.0, phi=0 deg, z=85.0 mm) under glow_plug hex', temp_K=480, function='Annealed copper crush washer sealing M5x0.8 combustor igniter port.'),
        dict(part='seal_fuel_washer', node=39, material='CU-C11000 (DIN 7603 A5x8x1.0)', location='casing fuel boss face (r=59.0, phi=60 deg, z=45.5 mm) under fuel_adapter hex', temp_K=420, function='Annealed copper crush washer sealing M5x0.8 kerosene supply bulkhead fitting.'),
        dict(part='seal_lube_washer', node=40, material='CU-C11000 (DIN 7603 A5x8x1.0)', location='casing lube boss face (r=59.0, phi=210 deg, z=42.0 mm) under lube_adapter hex', temp_K=410, function='Annealed copper crush washer sealing M5x0.8 oil-in-fuel bearing lubrication fitting.'),
    ]
    joints = [
        dict(joint='starter_mount + intake -> front_cover', holding='4x ISO 4762 M3x10 A286 screws in 4x M3 6H tapped holes (front_cover)', locating='PCD 70.0 mm bolt circle + intake Ø49.0 mm bore coaxial with front_cover throat', sealing='Ambient inlet pressure (dry metal-to-metal flange contact)'),
        dict(joint='front_cover -> casing', holding='8x ISO 4762 M3x6 A286 screws in 8x M3 6H radial tapped holes (front_cover)', locating='Ø106.30 mm spigot pilot in Ø106.40 mm casing bore (+0.05 mm radial clearance)', sealing='seal_cover_oring (node 37, FKM-VITON static O-ring at z=19.6 mm, pressurized side of bolts)'),
        dict(joint='diffuser -> front_cover', holding='6x ISO 4762 M3x10 A286 screws in 6x M3 6H tapped holes (diffuser bosses)', locating='6x diffuser boss flats seated at z=18.60 mm + Ø93.0 mm disc inside front_cover bore', sealing='Internal diffuser passage (closed metal-to-metal face; leakage contained inside sealed casing)'),
        dict(joint='tunnel -> diffuser', holding='6x ISO 4762 M3x8 A286 screws in 6x M3 6H tapped holes (diffuser rear bosses)', locating='PCD 38.0 mm bolt circle + tunnel Ø46.0 mm flange seated against diffuser at z=35.5 mm', sealing='Metal-to-metal flange face; bearing oil-mist vented intentionally along shaft'),
        dict(joint='ngv -> tunnel', holding='6x ISO 4762 M3x8 A286 screws in 6x M3 6H tapped holes (tunnel rear flange)', locating='PCD 35.0 mm bolt circle + NGV hub face seated at z=145.0 mm', sealing='Metal-to-metal flange face (high-temp IN718/17-4PH)'),
        dict(joint='exhaust -> casing', holding='8x ISO 4762 M3x6 A286 screws in 8x M3 6H radial tapped holes (exhaust spigot)', locating='Ø106.30 mm spigot pilot in Ø106.40 mm casing rear bore', sealing='seal_exhaust_ring (node 41, INCONEL-625 metallic seal ring at z=169.85 mm, pressurized side of bolts)'),
        dict(joint='liner -> ngv', holding='Axial retention by NGV slip pocket & front vaporiser feed alignment', locating='Inner/outer cylindrical slip pockets in NGV (ID 44.0 / OD 92.0 mm)', sealing='Intentional thermal-expansion slip clearance (~0.05 mm cold, closes when hot)'),
        dict(joint='glow_plug -> casing', holding='M5x0.8 6g/6H semantic thread (node 31 into casing boss node 20, 5.5 mm engaged)', locating='Concentric M5 thread pitch diameter at phi=0 deg, z=85.0 mm', sealing='seal_glow_washer (node 38, DIN 7603 A5x8x1.0 annealed copper crush washer)'),
        dict(joint='fuel_adapter -> casing', holding='M5x0.8 6g/6H semantic thread (node 33 into casing boss node 20, 5.2 mm engaged)', locating='Concentric M5 thread at phi=60 deg, z=45.5 mm', sealing='seal_fuel_washer (node 39, DIN 7603 A5x8x1.0 annealed copper crush washer)'),
        dict(joint='lube_adapter -> casing', holding='M5x0.8 6g/6H semantic thread (node 35 into casing boss node 20, 5.2 mm engaged)', locating='Concentric M5 thread at phi=210 deg, z=42.0 mm', sealing='seal_lube_washer (node 40, DIN 7603 A5x8x1.0 annealed copper crush washer)'),
        dict(joint='fuel_ring -> fuel_adapter', holding='Brazed / silver-soldered stub in Ø2.1 mm socket of fuel_adapter', locating='Ø2.0 mm AISI 304 stub seated in Ø2.1 mm adapter socket (r=53.0..56.0 mm)', sealing='High-temp silver braze fillet (AWS BAg-7)'),
        dict(joint='lube_tube -> tunnel & lube_adapter', holding='Brazed / press-seated in Ø2.1 mm sockets of tunnel (r=13.0..15.6) & lube_adapter (r=53.0..56.0)', locating='Coaxial Ø2.0 mm tube along phi=210 deg, z=42.0 mm', sealing='High-temp silver braze at both socket seats'),
        dict(joint='SKF 708 bearings -> shaft & tunnel', holding='Inner rings clamped axially via shaft nuts; outer rings preloaded 40 N by Belleville spring (4221)', locating='ISO 286 H6/k5 journal fit on Ø8.0 mm shaft; G7/h6 floating housing fit in Ø22.0 mm tunnel bore', sealing='Open hybrid bearings lubricated by oil-in-fuel mist; close-clearance 0.50 mm impeller backplate labyrinth'),
        dict(joint='impeller & turbine -> shaft', holding=f'M8x1 6g/6H nut_front (4222) & nut_rear (4223), 12 N-m clamp (7,500 N axial, {t_slip_Nm / t_shaft_Nm:.2f}x torque margin)', locating='Ø8.000 mm H6/k5 precision journal pilot + square shoulder datums (flatness 0.01 mm)', sealing='N/A (rotating clamped rotor stack)'),
    ]
    risks = [
        dict(
            risk='Compressor surge',
            evidence=f'COMPUTED/MEASURED: 6-fold radial diffuser (64->52 deg) & 6+6 impeller achieved stable steady 3-level OpenFOAM CFD at {cfd["mass_flow_kg_s"]:.4f} kg/s, PR {cfd["pressure_ratio"]:.3f} (docs/receipts/g5/cfd/g5.json), with M1t_rel = {compressor["M1t_rel"]} at inducer tip.',
            mitigation='6 streamlined airfoil diffuser vanes sized for clean throat area; 18 axial deswirler vanes; low-speed start/idle schedule ramps fuel with RPM.',
            residual_exposure='Transient surge margin during rapid slam acceleration or inlet distortion has not been mapped by unsteady CFD or rig test; requires ECU acceleration fuel limiter.',
        ),
        dict(
            risk='Rotor-to-stator rub at transient',
            evidence='COMPUTED: hot running clearances (docs/receipts/g5/running/running.json): ' + '; '.join(f"{r['pair']} {r['running_mm']:+.3f} mm" for r in run.values()) + '.',
            mitigation='Matched thermal expansion pair (IN718 turbine inside IN718 NGV shroud; AL2618 impeller inside AL-A356 front cover); the tightest running pair is ' + f"{tightest['pair']} at {tightest['running_mm']:.3f} mm from {tightest['cold_certified_mm'][0]:.3f} mm cold.",
            residual_exposure='Hot-restart or snap-deceleration thermal soak pinch (where thin shroud cools faster than massive turbine disc) is not modelled by steady-state growth and could narrow clearance temporarily.',
        ),
        dict(
            risk='Bearing failure (thermal runaway / skidding / fatigue)',
            evidence='MEASURED/COMPUTED: SKF 708 CE/HCP4A hybrid Si3N4 bearings rated to 200,000 rpm oil-air vs 118,486 rpm design (1.69x margin, n*dm = 1.78e6); ISO 281 L10h = %.0f h at 85 N axial load; lube paths certified open to both bearings (docs/receipts/g5/lube/paths.json).' % L10_h,
            mitigation='40 N Belleville axial preload suppresses ball skidding; dedicated oil-in-fuel feed tube and tunnel cross-drilling routed directly to front and rear bearing cages; ISO 286 H6/k5 journal & G7/h6 housing fits certified at 20 C and 175 C.',
            residual_exposure='Oil-in-fuel mist starvation during idle/shutdown heat soakback from the 973 K turbine end can degrade grease/mist film and shorten actual life well below ISO 281 L10h.',
        ),
        dict(
            risk='Turbine blade creep & fatigue',
            evidence=f"COMPUTED: IN718-AMS5663 blade root stress {blade_s['stress_MPa']:.1f} MPa against {blade_s['allowable_MPa']:.1f} MPa allowable at {tit_des:.0f} K (docs/receipts/g5/fem/stress.json); turbine, impeller and NGV Campbell checks in docs/receipts/g5/modes, NGV forced allowable {forced['allowable_MPa']:.1f} MPa.",
            mitigation='27 NGV / 23 blade prime-ratio count avoids 1x/2x/N/2N dwell resonances; conservative TIT = 973 K keeps uncooled IN718 well inside creep envelope.',
            residual_exposure='Combustor hot-streak pattern factor (local gas > 973 K) exponentially reduces Larson-Miller creep life; milled surface finish at the blended root needs NDI inspection.',
        ),
        dict(
            risk='Combustor liner burn-through',
            evidence=f'MEASURED/PROJECTED: 3-level OpenFOAM liner cold-flow CFD verified air split {100 * split['primary']:.2f}% primary / {100 * split['secondary']:.2f}% secondary / {100 * split['dilution']:.2f}% dilution (docs/receipts/g5/cfd/g5.json), phi_pz = {phi_pz:.2f}; Hastelloy-X 0.5 mm wall.',
            mitigation='24 perforated multi-loop dilution/secondary/primary hole faces around inner/outer shells and dome; 6 vaporiser sticks pre-vaporise Jet A-1 into primary zone.',
            residual_exposure='Reacting-flow radiation heat flux and local flame-impingement hot spots are PROJECTED (no reacting CFD); vaporiser coking or asymmetric fuel delivery can overheat local 0.5 mm Hastelloy-X walls.',
        ),
    ]

    rep = dict(
        source='tools/g5/sizing_full.py: Gate G5 §1, §2.5 & §3 first-principles sizing, torque path, starter, seals, joints, and risk register',
        refusals=[r for r in (refusal_impeller, refusal_thrust) if r],
        offdesign=offdesign,
        cfd_point=cfd_point,
        compressor=compressor,
        turbine=turbine,
        combustor=combustor,
        bearings=bearings,
        manufacturability=mfg,
        torque_path=torque_path,
        starter_interface=starter_interface,
        seals=seals,
        joints=joints,
        risk_register=risks,
    )
    out = os.path.join(REC, 'sizing_full.json')
    json.dump(rep, open(out, 'w', encoding='utf-8', newline='\n'), indent=1)
    print('wrote', out)
    print('refusal:', refusal_impeller['code'], '->', refusal_impeller['computed'])
    print('compressor:', compressor['U2_m_s'], 'm/s, sigma=', compressor['sigma_wiesner'], 'M1t_rel=', compressor['M1t_rel'])
    print('turbine:', 'psi=', turbine['loading_psi'], 'phi=', turbine['flow_coeff_phi'], 'Z=', turbine['zweifel_Z'])
    print('bearing L10h:', bearings['L10_hours'], 'h; phi_pz:', combustor['phi_primary_zone'])


if __name__ == '__main__':
    main()
