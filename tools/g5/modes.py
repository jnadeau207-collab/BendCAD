import functools
import json
import math
import os
import re
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(__file__))
import jet
import pmi
from kq import kq, DESIGN, BIN

REC = os.path.join(jet.ROOT, 'docs', 'receipts', 'g5', 'modes')
RAW = os.path.join(REC, 'raw')
RPM = jet.CYC['shaft_rpm']
CYCPR = jet.CYC['inputs']['PR']
TIT, T5, T2, T1 = jet.CYC['inputs']['TIT_K'], jet.CYC['T5_K'], jet.CYC['T2_K'], 288.15
NUM = r'(-?\d+(?:\.\d+)?(?:e[-+]?\d+)?)'
SPEEDS = (0.0, 105000.0, 148100.0)
DWELL = (('idle', 0.5, 'cold', 1), ('design', 1.0, 'hot', 2))
DWELL_MARGIN = 0.10
LOW_EO_LIMIT = 1.15
CASES = {
    'turbine_blade': dict(node=2702, clamp='cylinder r <= 21.5 about z', args=lambda rpm: ['0', '0', '0', '0', '0', '1', '21.5'] + ([repr(rpm)] if rpm else []),
                          grade='IN718-AMS5663', k=8, h=0.5, speeds=SPEEDS,
                          metal_K=(T5, TIT), metal_why='an uncooled blade runs between the turbine exit and inlet total temperatures (cycle.json T5_K, TIT_K)',
                          low=[1, 2], passing=lambda n: [n, 2 * n], n_default=lambda: jet.NGV_N, passing_what='NGV passing',
                          why='one turbine blade cantilevered where it enters the disc rim (r <= 21.5)'),
    'impeller_blade': dict(node=1903, clamp='inside the impeller hub revolve profile (jet.imp_hub_poly)',
                           args=lambda rpm: ['region', repr(rpm), '0', '0', '0', '0', '0', '1'] + [repr(round(x, 6)) for p in jet.imp_hub_poly() for x in p],
                           grade='AL2618-T61', k=8, h=0.75, speeds=(0.0, 140000.0),
                           metal_K=(T1, T2), metal_why='the impeller runs between the inlet and delivery total temperatures (288.15 K, cycle.json T2_K)',
                           low=[1, 2], passing=lambda n: [n, 2 * n], n_default=lambda: jet.DIF_N, passing_what='diffuser vane passing',
                           why='one main impeller blade held where its root enters the hub'),
    'ngv_vane': dict(node=2604, clamp='inside the NGV hub and shroud ring revolve profiles (jet.ngv_ring_region, two loops joined by a doubled bridge edge)',
                     args=lambda rpm: ['region', '0', '0', '0', '0', '0', '0', '1'] + [repr(round(x, 6)) for p in jet.ngv_ring_region() for x in p],
                     grade='IN718-AMS5383', k=8, h=0.5, speeds=(0.0,), verb='forced', gap_nodes=(2604, 2702, 2703, 2704),
                     metal_K=(T5, TIT), metal_why='an uncooled nozzle vane runs between the turbine exit and inlet total temperatures (cycle.json T5_K, TIT_K)',
                     low=[1, 2], passing=lambda n: [n, 2 * n], n_default=lambda: jet.TUR_N, passing_what='turbine blade passing',
                     why='one nozzle guide vane held where it enters the hub and shroud rings (stationary)'),
}
CRITERION = ('1x and 2x: no crossing of any computed mode below {low:.0%} of design speed, over the whole metal temperature range. Vane passing: '
             'the crossing speed band of every computed mode, over the metal temperature band and the three-level frequency bound, stays more than '
             '{m:.0%} away from each steady dwell speed: at design (100%) for N and 2N with the running metal temperature band, at idle (50%) for N '
             'with the band from room temperature to the hottest running state. Coverage: the highest computed mode lies above N-passing at 110% '
             'speed. Every other crossing between 50% and 110% is transient and listed.').format(low=LOW_EO_LIMIT, m=DWELL_MARGIN)
BASIS = ('Frequencies from the kernel modes verb at room-temperature modulus at three shaft speeds (prestressed: centrifugal stiffening and spin softening '
         'from the kernel spin solution). With uniform metal temperature the stiffness scales by s = E(T)/E(RT) while the prestress and mass do not, '
         'so the running frequency is f_T(n) = sqrt(s) f_RT(n / sqrt(s)); each mode is fitted to the Southwell form f^2 = f0^2 + S n^2 over the three '
         'speeds and the fit residual is reported. E(T) is MIL-HDBK-5J dynamic modulus at temperature (data/std/materials.json e_temp).')


FORCED = dict(
    zeta=dict(v=0.0005, label='PROJECTED', why='structural damping ratio of an integral cast nozzle ring with no friction joints, taken at the low end so the amplification Q = 1/(2 zeta) is 1000'),
    allowable=dict(v=dict(seq_limit_ksi=20.0, tys_ksi=100.1, temp_F=1400), label='MEASURED',
                   why='MIL-HDBK-5J Figure 6.3.5.1.8(e): notched (Kt 3.0) Inconel 718 sheet at 1400 F, Log Nf = 10.29 - 4.02 Log(Seq - 20), Seq = Smax (1-R)^0.62 ksi; '
                       'the infinite-life limit Seq = 20 ksi with the mean stress as high as the 1400 F yield (TYS 100.1 ksi) gives the alternating amplitude below; '
                       '1400 F is above the hottest vane metal (TIT 973 K = 1292 F), and the notched curve covers the root fillet'),
    gamma=dict(v=1.33, label='PROJECTED', why='hot-gas specific heat ratio at the turbine inlet'),
)


def sigma_a_allow():
    a = FORCED['allowable']['v']
    return 0.5 * (a['seq_limit_ksi'] / a['tys_ksi'] ** 0.38) ** (1.0 / 0.62) * 6.894757


def ngv_exit(r_mm):
    g = FORCED['gamma']['v']
    p0 = CYCPR * 101325.0 * (1.0 - jet.CYC['inputs']['dp_b'])
    mdot = jet.CYC['inputs']['mdot_kg_s'] * (1.0 + jet.CYC['fuel_air'])
    r_h, r_t = min(x for x, _ in jet.NGV_HUB if x > 15.0), jet.R_SHROUD
    area = math.pi * (r_t ** 2 - r_h ** 2) * 1e-6
    alpha = math.radians(jet.ngv_exit_deg())
    rm = 0.5 * (r_h + r_t)
    M = 0.3
    for _ in range(200):
        T = TIT / (1.0 + 0.5 * (g - 1.0) * M * M)
        rho = p0 * (T / TIT) ** (g / (g - 1.0)) / (287.05 * T)
        a = math.sqrt(g * 287.05 * T)
        cx = mdot / (rho * area)
        vt_m = cx * math.tan(alpha)
        M = min(math.hypot(cx, vt_m) / a, 0.99)
    vt = vt_m * rm / r_mm
    U = 2.0 * math.pi * RPM / 60.0 * r_mm * 1e-3
    return dict(r_mm=r_mm, rho=rho, a=a, cx=cx, vt=vt, U=U, W=math.hypot(cx, vt - U), Mx=cx / a, Me=abs(U - vt) / a), (r_h, r_t)


def rotor_field(n_rotor, gap_mm):
    _, (r_h, r_t) = ngv_exit(30.0)
    st = [ngv_exit(r)[0] for r in (r_h, 0.5 * (r_h + r_t), r_t)]
    for x in st:
        x['lam_per_mm'] = (n_rotor / x['r_mm']) * math.sqrt(max(1.0 - x['Mx'] ** 2 - x['Me'] ** 2, 1e-9)) / (1.0 - x['Mx'] ** 2)
    lam = min(x['lam_per_mm'] for x in st)
    q = max(0.5 * x['rho'] * x['W'] ** 2 for x in st)
    return dict(q_Pa=q, decay_per_mm_first_harmonic=lam, gap_mm=gap_mm, stations=st,
                decay=lambda m: math.exp(-m * lam * gap_mm),
                model='rotor potential field seen at the vane trailing edge: harmonic m (circumferential order m N, frequency m N Omega) decays upstream as exp(-lambda_m g) with '
                      'lambda_m = (m N / r) sqrt(1 - Mx^2 - Me^2) / (1 - Mx^2), the cut-off rate of a spinning mode in uniform axial flow (Tyler and Sofrin 1962) with the frequency '
                      'convected by the swirl, Me = |Omega r - V_theta| / a; amplitude at the rotor leading edge bounded by its relative dynamic head 0.5 rho W^2; the slowest decay '
                      'and largest head over hub, mean and tip radii; free-vortex swirl from the 1-D NGV exit state (cycle TIT, PR, mass flow; exit angle and annulus from tools/g5/jet.py); '
                      'g the smallest certified axial gap between vane and rotor blade')


def forced_lines(txt):
    out = []
    for m in re.finditer(r'forced mode (\d+) stress_per_pressure=\[[^\]]*\] est=' + NUM + ' bound=' + NUM + r'.*?away_from_clamp=\[[^\]]*\] est=' + NUM + ' bound=' + NUM, txt):
        out.append(dict(mode=int(m.group(1)), s_est=float(m.group(2)), s_bound=float(m.group(3)), away_est=float(m.group(4)), away_bound=float(m.group(5))))
    return out


def e_ratio(grade, t_k):
    tf = (t_k - 273.15) * 1.8 + 32.0
    xs = jet.STD[grade]['e_temp']
    if tf <= xs[0][0]:
        return xs[0][1] / 100.0
    for (t0, e0), (t1, e1) in zip(xs, xs[1:]):
        if t0 <= tf <= t1:
            return (e0 + (e1 - e0) * (tf - t0) / (t1 - t0)) / 100.0
    raise ValueError(f'{grade} has no modulus at {tf:.0f} F')


def raw_path(name, rpm):
    return os.path.join(RAW, f'{name}_{int(rpm)}.txt')


def parse(out):
    return [dict(lo=float(m.group(1)), mid=float(m.group(2)), hi=float(m.group(3)), est=float(m.group(4)), bound=float(m.group(5)), status=m.group(6))
            for m in re.finditer(r'^mode \d+ hz=\[' + NUM + ', ' + NUM + ', ' + NUM + r'\] est=' + NUM + ' bound=' + NUM + r' status=(\S+)', out, re.M)]


def solve(name, only=None):
    c = CASES[name]
    os.makedirs(RAW, exist_ok=True)
    for rpm in [r for r in c['speeds'] if only is None or r == only]:
        t = time.time()
        out = kq(c.get('verb', 'modes'), str(c['node']), str(c['k']), repr(c['h']), *c['args'](rpm), timeout=int(os.environ.get('G5_MODES_TIMEOUT', '28800')))
        open(raw_path(name, rpm), 'w', encoding='utf-8', newline='\n').write(
            f'binary {BIN}\ndesign {DESIGN}\nrpm {rpm}\nseconds {time.time() - t:.1f}\n' + out)
        print(name, rpm, [round(f['est'], 1) for f in parse(out)], flush=True)


def fit(xs, ys):
    n = len(xs)
    if n == 1:
        return ys[0], 0.0
    mx, my = sum(xs) / n, sum(ys) / n
    sxx = sum((x - mx) ** 2 for x in xs)
    b = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sxx
    return my - b * mx, b


def crossing(a, b, s, eo):
    d = eo * eo - b
    return 60.0 * math.sqrt(s * a / d) if d > 0 else math.inf


@functools.cache
def vane_gap(vane, blade, *cuts):
    design = pmi.DESIGN
    os.makedirs(pmi.WORK, exist_ok=True)
    d = pmi.slice_bcd(*pmi.parse_bcd(design), [vane, blade, *cuts], 'vane_gap')
    r = jet.f(jet.TUR_HUB)
    rim = jet.region('3.0 150.0', f'(line {r} 150.0)', f'(line {r} 180.0)', '(line 3.0 180.0)', '(line 3.0 150.0)')
    edits, top = [f'(node 9000 (revolve {rim}) {jet.IC})'], blade
    for k, cut in enumerate((*cuts, 9000), 9001):
        edits.append(f'(node {k} (difference {top} {cut}) {jet.IR})')
        top = k
    p = subprocess.run([BIN, d, 'apply', *edits], capture_output=True, text=True, timeout=7200)
    if 'committed' not in p.stdout:
        raise SystemExit('the turbine blade could not be cut to its exposed form: ' + (p.stdout + p.stderr)[-600:])
    p = subprocess.run([BIN, d, 'clearance', str(vane), str(top)], capture_output=True, text=True, timeout=7200)
    m = re.search(r'clearance \[' + NUM + ', ' + NUM + r'\] certified', p.stdout)
    if not m:
        raise SystemExit(f'no certified clearance between the vane and the exposed blade of {design}: {(p.stdout + p.stderr)[-300:]}')
    lo, hi = float(m.group(1)), float(m.group(2))
    return lo, dict(nodes=[vane, blade], cut_by=list(cuts), rim_radius_mm=jet.TUR_HUB, design=design, binary=BIN, clearance_mm=[lo, hi],
                    why='certified minimum distance between the vane and the turbine blade as the gas meets it: the kernel first applies the wheel facing cuts and removes the blade foot inside the disc rim, root blend kept; '
                        'it is no larger than their axial gap, so the decay it gives is the slowest')


def campbell(name, n_pass=None):
    c = CASES[name]
    runs = []
    for rpm in c['speeds']:
        txt = open(raw_path(name, rpm), encoding='utf-8').read()
        head = dict(ln.split(' ', 1) for ln in txt.splitlines()[:4])
        runs.append(dict(rpm=rpm, binary=head['binary'], design=head['design'], seconds=float(head['seconds']), modes=parse(txt),
                         method=next((ln for ln in txt.splitlines() if ln.startswith('method=')), ''), raw=txt[-1800:], raw_full=txt))
    k = min(len(r['modes']) for r in runs)
    s_lo, s_hi = sorted(e_ratio(c['grade'], t) for t in c['metal_K'])
    s_cold = (min(s_lo, e_ratio(c['grade'], 293.15)), max(s_hi, e_ratio(c['grade'], 293.15)))
    n_pass = n_pass or c['n_default']()
    eos = [(e, 'low') for e in c['low']] + [(e, 'passing') for e in c['passing'](n_pass)]
    fits, rows = [], []
    for i in range(k):
        xs = [(r['rpm'] / 60.0) ** 2 for r in runs]
        ys = [r['modes'][i]['est'] ** 2 for r in runs]
        a, b = fit(xs, ys)
        res = max(abs(math.sqrt(max(a + b * x, 0.0)) / math.sqrt(y) - 1.0) for x, y in zip(xs, ys)) if len(xs) > 2 else 0.0
        rb = max(r['modes'][i]['bound'] / r['modes'][i]['est'] for r in runs)
        fits.append(dict(mode=i + 1, f0_rt_hz=math.sqrt(a), southwell=b, fit_residual=res, rel_bound=rb,
                         f_design_hz=[math.sqrt(s * a + b * (RPM / 60.0) ** 2) for s in (s_lo, s_hi)]))
        pas = c['passing'](n_pass)

        def band(eo, ss):
            v = sorted(crossing(a * f, b, x, eo) for x in ss for f in ((1 - rb - res) ** 2, (1 + rb + res) ** 2))
            return v[0], v[-1]
        for eo, kind in eos:
            lo, hi = band(eo, s_cold)
            if kind == 'low':
                bad = lo <= LOW_EO_LIMIT * RPM
                where = f'below {LOW_EO_LIMIT:.0%}' if bad else 'clear'
            else:
                hits = []
                for dn, df, tb, nk in DWELL:
                    if eo not in pas[:nk]:
                        continue
                    dl, dh = band(eo, (s_lo, s_hi) if tb == 'hot' else s_cold)
                    if dl <= (1 + DWELL_MARGIN) * df * RPM and dh >= (1 - DWELL_MARGIN) * df * RPM:
                        hits.append(dn)
                bad = bool(hits)
                where = 'inside ' + ', '.join(hits) if hits else ('transient' if lo <= 1.1 * RPM and hi >= 0.5 * RPM else 'clear')
            rows.append(dict(mode=i + 1, eo=eo, kind=kind, crossing_rpm=[lo, hi], crossing_frac=[lo / RPM, hi / RPM], verdict='fail' if bad else 'pass', where=where))
    fl = forced_lines(runs[0]['raw_full']) if c.get('verb') == 'forced' else []
    if fl:
        gap, gap_src = vane_gap(*c['gap_nodes'])
        rf = rotor_field(n_pass, gap)
        rf['gap_source'] = gap_src
        Q = 1.0 / (2.0 * FORCED['zeta']['v'])
        allow = sigma_a_allow()
        for x in rows:
            if x['verdict'] == 'fail' and x['kind'] == 'passing':
                fm = next((q for q in fl if q['mode'] == x['mode']), None)
                m_h = x['eo'] // n_pass
                p_m = rf['q_Pa'] * rf['decay'](m_h) * 1e-6
                sres = Q * p_m * (fm['away_est'] + fm['away_bound']) if fm else None
                x['forced'] = dict(harmonic=m_h, excitation_MPa=p_m, Q=Q, stress_per_pressure_bound=(fm['away_est'] + fm['away_bound']) if fm else None,
                                   resonant_stress_MPa=sres, allowable_MPa=allow)
                if sres is not None and sres <= allow:
                    x['verdict'] = 'pass'
                    x['where'] = x['where'] + f' (resonant stress bound {sres:.3g} MPa <= {allow:.3g} MPa allowable amplitude)'
        forced_info = dict(rotor_field={k: v for k, v in rf.items() if k != 'decay'}, Q=Q, allowable_MPa=allow, basis={k: v for k, v in FORCED.items()}, lines=fl)
    else:
        forced_info = None
    top = min(f['f_design_hz'][0] * (1 - f['rel_bound']) for f in fits[-1:])
    need = n_pass * 1.1 * RPM / 60.0
    cover = top >= need
    return dict(case=name, node=c['node'], clamp=c['clamp'], why=c['why'], grade=c['grade'], metal_K=list(c['metal_K']), metal_why=c['metal_why'],
                e_ratio=[s_lo, s_hi], e_ratio_cold=list(s_cold), n_passing=n_pass, passing_what=c['passing_what'], speeds_rpm=list(c['speeds']), runs=runs, fits=fits, campbell=rows,
                coverage=dict(top_mode_design_hz_lo=top, needed_hz=need, ok=cover), forced=forced_info,
                ok=cover and all(r['verdict'] == 'pass' for r in rows), criterion=CRITERION, basis=BASIS)


def study(name, lo=6, hi=40):
    out = []
    for n in range(lo, hi + 1):
        r = campbell(name, n)
        bad = [(x['mode'], x['eo'], x['where']) for x in r['campbell'] if x['verdict'] == 'fail']
        out.append(dict(n=n, ok=r['ok'], coverage=r['coverage']['ok'], failing=bad))
    return out


def write(name):
    r = campbell(name)
    r['source'] = 'bendcad modes (curved T10 tetrahedra at three element sizes, LOBPCG, prestressed at speed, extrapolated estimate and bound)'
    r['binary'] = r['runs'][0]['binary']
    r['design'] = r['runs'][0]['design']
    r['count_study'] = study(name)
    json.dump(r, open(os.path.join(REC, name + '.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
    print(name, 'ok' if r['ok'] else 'FAIL', 'N', r['n_passing'], 'coverage', r['coverage'])
    for x in r['campbell']:
        if x['verdict'] == 'fail' or x['where'] == 'transient':
            print('  mode', x['mode'], 'eo', x['eo'], x['where'], [round(v, 3) for v in x['crossing_frac']])
    print('  counts that pass:', [s['n'] for s in r['count_study'] if s['ok']])


if __name__ == '__main__':
    if sys.argv[1] == 'solve':
        solve(sys.argv[2], float(sys.argv[3]) if len(sys.argv) > 3 else None)
        if len(sys.argv) > 3:
            sys.exit(0)
    write(sys.argv[2])
