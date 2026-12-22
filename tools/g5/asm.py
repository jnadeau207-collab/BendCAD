import json
import math
import os
import re
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(__file__))
import jet

ROOT = jet.ROOT
REC = os.path.join(ROOT, 'docs', 'receipts', 'g5')
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
DESIGN = os.environ.get('G5_DESIGN', '/home/jesse/g5/r176/g5.bcd')
EXPORT = os.environ.get('G5_EXPORT', '/home/jesse/g5/export_r176')

ZBF = jet.Z_FRONT_BRG + jet.B_W / 2.0
ZBR = jet.Z_REAR_BRG + jet.B_W / 2.0


def radial_pt(phi_deg, r, z):
    a = math.radians(phi_deg)
    return (r * math.cos(a), r * math.sin(a), z)


MATES = [
    ('casing', 20, None, None, None, 'fixed: the outer casing engine datum'),
    ('front_cover', 23, 'casing', (0.0, 0.0, 17.0), (0.0, 0.0, 17.0), 'front cover spigot seated in casing front bore, held by 8x M3x6'),
    ('seal_cover_oring', 37, 'front_cover', (0.0, 0.0, 19.60), (0.0, 0.0, 19.60), 'FKM-VITON static O-ring seated in front cover spigot gland'),
    ('intake', 29, 'front_cover', (0.0, 0.0, -11.0), (0.0, 0.0, -11.0), 'bellmouth intake bolted to front cover flange by 4x M3x10'),
    ('starter_mount', 42, 'intake', (0.0, 0.0, -11.05), (0.0, 0.0, -11.05), '4-strut coaxial AL-A356 starter pod mount bolted to intake & front cover by 4x M3x10'),
    ('diffuser', 24, 'front_cover', (0.0, 0.0, 18.6), (0.0, 0.0, 18.6), 'monolithic radial diffuser + axial straightener bolted to front cover by 6x M3x10'),
    ('tunnel', 15, 'diffuser', (0.0, 0.0, 35.5), (0.0, 0.0, 35.5), 'bearing tunnel front flange bolted to diffuser disc by 6x M3x8'),
    ('bearing_front_outer', 4202, 'tunnel', (0.0, 0.0, jet.B_W / 2.0), (0.0, 0.0, ZBF), 'SKF 708 front outer ring seated in tunnel G7 bore'),
    ('bearing_front_balls', 4203, 'bearing_front_outer', (0.0, 0.0, jet.B_W / 2.0), (0.0, 0.0, jet.B_W / 2.0), '8x Si3N4 balls seated in front outer raceway'),
    ('bearing_front_inner', 4201, 'bearing_front_balls', (0.0, 0.0, jet.B_W / 2.0), (0.0, 0.0, jet.B_W / 2.0), 'front inner ring seated on balls'),
    ('bearing_front_cage', 4204, 'bearing_front_balls', (0.0, 0.0, jet.B_W / 2.0), (0.0, 0.0, jet.B_W / 2.0), 'front PEEK-GF30 cage guided on balls'),
    ('spring', 4221, 'tunnel', (0.0, 0.0, 0.0), (0.0, 0.0, jet.Z_SPRING), 'Belleville preload washer seated against tunnel shoulder (40 N preload)'),
    ('bearing_rear_outer', 4212, 'tunnel', (0.0, 0.0, jet.B_W / 2.0), (0.0, 0.0, ZBR), 'SKF 708 rear outer ring seated in tunnel G7 bore'),
    ('bearing_rear_balls', 4213, 'bearing_rear_outer', (0.0, 0.0, jet.B_W / 2.0), (0.0, 0.0, jet.B_W / 2.0), '8x Si3N4 balls seated in rear outer raceway'),
    ('bearing_rear_inner', 4211, 'bearing_rear_balls', (0.0, 0.0, jet.B_W / 2.0), (0.0, 0.0, jet.B_W / 2.0), 'rear inner ring seated on balls'),
    ('bearing_rear_cage', 4214, 'bearing_rear_balls', (0.0, 0.0, jet.B_W / 2.0), (0.0, 0.0, jet.B_W / 2.0), 'rear PEEK-GF30 cage guided on balls'),
    ('shaft', 10, 'bearing_front_inner', (0.0, 0.0, ZBF), (0.0, 0.0, jet.B_W / 2.0), '17-4PH shaft journal seated in front inner ring (H6/k5)'),
    ('spacer', 4224, 'shaft', (0.0, 0.0, 0.0), (0.0, 0.0, jet.Z_REAR_BRG + jet.B_W), 'rear bearing-to-turbine spacer seated on shaft'),
    ('impeller', 19, 'shaft', (0.0, 0.0, 0.0), (0.0, 0.0, 0.0), 'AL2618 impeller hub seated on shaft front journal'),
    ('nut_front', 4222, 'shaft', (0.0, 0.0, 0.0), (0.0, 0.0, jet.Z_NUT_F), 'M8x1 front lock / Bendix starter engagement nut clamping impeller stack'),
    ('turbine', 27, 'shaft', (0.0, 0.0, 162.5), (0.0, 0.0, 162.5), 'IN718 axial turbine wheel seated on shaft rear journal'),
    ('nut_rear', 4223, 'shaft', (0.0, 0.0, 0.0), (0.0, 0.0, jet.Z_NUT_R), 'M8x1 rear lock nut clamping turbine + spacer stack'),
    ('ngv', 26, 'tunnel', (0.0, 0.0, 145.0), (0.0, 0.0, 145.0), 'IN718 NGV ring bolted to tunnel rear flange by 6x M3x8'),
    ('liner', 22, 'ngv', (0.0, 0.0, 145.0), (0.0, 0.0, 145.0), 'Hastelloy-X annular combustor liner seated in NGV slip pocket'),
    ('exhaust', 28, 'casing', (0.0, 0.0, 172.0), (0.0, 0.0, 172.0), 'Inconel-625 exhaust nozzle spigot seated in casing rear bore, held by 8x M3x6'),
    ('seal_exhaust_ring', 41, 'exhaust', (0.0, 0.0, 169.85), (0.0, 0.0, 169.85), 'Inconel-625 high-temp static metallic seal ring seated in exhaust spigot gland'),
    ('fuel_ring', 30, 'diffuser', (0.0, 0.0, 45.5), (0.0, 0.0, 45.5), 'AISI 304 fuel distributor ring mounted behind diffuser'),
    ('lube_tube', 34, 'tunnel', (0.0, 0.0, 42.0), (0.0, 0.0, 42.0), 'AISI 304 oil-in-fuel feed tube seated in tunnel port'),
    ('seal_glow_washer', 38, 'casing', (0.0, 0.0, 0.0), radial_pt(jet.GLOW_PHI, jet.BOSS_R1, jet.GLOW_Z), 'DIN 7603 A5x8x1.0 copper crush washer under glow plug boss'),
    ('seal_fuel_washer', 39, 'casing', (0.0, 0.0, 0.0), radial_pt(jet.FUEL_PHI, jet.BOSS_R1, jet.FUEL_Z), 'DIN 7603 A5x8x1.0 copper crush washer under fuel fitting boss'),
    ('seal_lube_washer', 40, 'casing', (0.0, 0.0, 0.0), radial_pt(jet.LUBE_PHI, jet.BOSS_R1, jet.LUBE_Z), 'DIN 7603 A5x8x1.0 copper crush washer under lube fitting boss'),
    ('glow_plug', 31, 'casing', (0.0, 0.0, 0.0), radial_pt(jet.GLOW_PHI, jet.FITTING_R1, jet.GLOW_Z), 'M5 glow plug threaded into casing igniter boss against copper washer'),
    ('fuel_adapter', 33, 'casing', (0.0, 0.0, 0.0), radial_pt(jet.FUEL_PHI, jet.FITTING_R1, jet.FUEL_Z), 'M5 fuel fitting threaded into casing boss at phi 60 deg against copper washer'),
    ('lube_adapter', 35, 'casing', (0.0, 0.0, 0.0), radial_pt(jet.LUBE_PHI, jet.FITTING_R1, jet.LUBE_Z), 'M5 lube fitting threaded into casing boss at phi 210 deg against copper washer'),
]


def form(name=None):
    ins = ' '.join(f'(inst {m[0]} {m[1]} 0 0 0 0)' for m in MATES)
    cons = []
    for i, (part, node, to, pa, pb, why) in enumerate(MATES):
        if to is None:
            cons.append(f'(fix {i + 1} {part})')
        else:
            cons.append(f'(coinc {i + 1} {part} {pa[0]!r} {pa[1]!r} {pa[2]!r} {to} {pb[0]!r} {pb[1]!r} {pb[2]!r})')
    head = f'assembly {name}' if name else 'assembly'
    return f'({head} {ins} {" ".join(cons)})'


def run_cmd(*args, timeout=7200):
    t = time.time()
    p = subprocess.run([BIN, DESIGN, *args], capture_output=True, text=True, timeout=timeout)
    return p.stdout + p.stderr, round(time.time() - t, 1)


def main(what):
    f = os.path.join(REC, 'asm.json')
    rep = json.load(open(f, encoding='utf-8')) if os.path.exists(f) else dict(
        source='bendcad asm solve / asm step / asm interf on tools/g5/asm.py MATES (34 instances, casing fixed datum)',
        binary=BIN, design=DESIGN)
    rep.update(source='bendcad asm solve / asm step / asm interf on tools/g5/asm.py MATES (34 instances, casing fixed datum)',
               binary=BIN, design=DESIGN)
    rep['mates'] = [dict(part=m[0], node=m[1], to=m[2], p_part=m[3], p_to=m[4], why=m[5]) for m in MATES]

    def keep():
        json.dump(rep, open(f, 'w', encoding='utf-8', newline='\n'), indent=1)

    if 'save' in what:
        run_cmd('apply', '(delete-assembly g5_main)')
        out, s = run_cmd('apply', form('g5_main'))
        print('save assembly g5_main:', s, 's |', out.strip().splitlines()[-1] if out.strip() else '', flush=True)
        rep['saved_in_bcd'] = 'committed' in out and 'rejected' not in out

    if 'solve' in what:
        out, s = run_cmd('asm', 'solve', 'g5_main')
        m = re.search(r'dof[ =](\d+)', out)
        shifts = []
        for ln in out.splitlines():
            sm = re.match(r'inst (\S+) node \d+ t=(\S+) (\S+) (\S+) q=(\S+)', ln)
            if sm:
                mag = max(abs(float(sm.group(i))) for i in (2, 3, 4, 5))
                if mag > 1e-9:
                    shifts.append((sm.group(1), mag))
        rep.update(dof=int(m.group(1)) if m else None, max_instance_shift=max((x[1] for x in shifts), default=0.0),
                   shifted_instances=shifts, solve_seconds=s, solve_raw=out.strip()[-2500:])
        print('asm solve:', s, 's dof=', rep['dof'], 'shifted=', shifts, flush=True)

    keep()
    if 'step' in what:
        os.makedirs(EXPORT, exist_ok=True)
        stp = os.path.join(EXPORT, 'g5_assembly.stp')
        out, s = run_cmd('asm', 'step', stp, 'g5_main')
        rep.update(assembly_step=stp, assembly_step_seconds=s, assembly_step_raw=out.strip()[-400:])
        print('asm step:', s, 's |', out.strip()[-200:], flush=True)

    keep()
    if 'interf' in what:
        out, s = run_cmd('asm', 'interf', 'g5_main', timeout=7200)
        open(os.path.join(REC, 'asm_interf.txt'), 'w', encoding='utf-8', newline='\n').write(out)
        rel = re.findall(r'^pair (\S+) (\S+)\s*\n(?:(?!pair |relation ).*\n)*?\s*relation (\S+)', out, re.M)
        non_disjoint = [dict(a=a, b=b, relation=r) for a, b, r in rel if r != 'disjoint']
        declared_threads = {('casing', 'glow_plug'), ('casing', 'fuel_adapter'), ('casing', 'lube_adapter')}
        unexpected = [x for x in non_disjoint if (x['a'], x['b']) not in declared_threads and (x['b'], x['a']) not in declared_threads]
        rep.update(interf_seconds=s, interf_raw='docs/receipts/g5/asm_interf.txt', pairs=len(rel),
                   relations={r: sum(1 for *_, q in rel if q == r) for r in sorted({q for *_, q in rel})},
                   declared_thread_engagements=sorted(list(x) for x in declared_threads),
                   non_disjoint=non_disjoint,
                   unexpected_interferences=unexpected,
                   interference='none (3 declared M5 semantic thread engagements only)' if rel and not unexpected else unexpected)
        print('asm interf:', s, 's pairs=', len(rel), 'relations=', rep['relations'], 'unexpected=', unexpected, flush=True)

    keep()


if __name__ == '__main__':
    main(sys.argv[1:] or ['save', 'solve', 'step', 'interf'])
