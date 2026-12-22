import json
import math
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(__file__))
import jet
import pmi

REC = os.path.join(jet.ROOT, 'docs', 'receipts', 'g5')
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
DESIGN = os.environ.get('G5_DESIGN', '/home/jesse/g5/r176/g5.bcd')
PARTS = (('shaft', 10, 1), ('impeller', 19, 1), ('turbine', 27, 1), ('nut_front', 4222, 1), ('nut_rear', 4223, 1), ('spacer', 4224, 1),
         ('bearing_front_inner', 4201, 1), ('bearing_front_cage', 4204, 1), ('bearing_front_outer', 4202, 1), ('bearing_rear_inner', 4211, 1),
         ('bearing_rear_cage', 4214, 1), ('bearing_rear_outer', 4212, 1), ('spring', 4221, 1), ('tunnel', 15, 1), ('front_cover', 23, 1), ('intake', 29, 1),
         ('starter_mount', 42, 1), ('diffuser', 24, 1), ('liner', 22, 1), ('fuel_ring', 30, 1), ('lube_tube', 34, 1), ('ngv', 26, 1), ('casing', 20, 1),
         ('exhaust', 28, 1), ('glow_plug', 31, 1), ('fuel_adapter', 33, 1), ('lube_adapter', 35, 1), ('seal_cover_oring', 37, 1), ('seal_glow_washer', 38, 1),
         ('seal_fuel_washer', 39, 1), ('seal_lube_washer', 40, 1), ('seal_exhaust_ring', 41, 1), ('ball', 13, 16), ('screw_m3x6', 50, 16),
         ('screw_m3x8', 51, 12), ('screw_m3x10', 52, 10))
SCREWS = (50, 51, 52)
ROTORS = (('turbine', 27), ('impeller', 19))
WALLS = (('casing', 20), ('liner', 22), ('exhaust', 28), ('intake', 29), ('starter_mount', 42), ('front_cover', 23), ('tunnel', 15), ('spacer', 4224), ('lube_tube', 34))
TOOL_MM = 2.0
PASSAGES = (('main blade to splitter', 1930, 1931), ('splitter to next main blade', 1931, 1932))
TUR_PASSAGE = ('turbine blade to next blade', 2710, 2711)


def iv(text, key):
    m = re.search(re.escape(key) + r'\s*=?\s*\[([^,\]]+),\s*([^\]]+)\]', text)
    return [float(m.group(1)), float(m.group(2))] if m else None


def kernel(*a, limit=7200):
    p = subprocess.run([BIN, DESIGN, *map(str, a)], capture_output=True, text=True, timeout=limit)
    return p.stdout + p.stderr


def save(name, rep):
    json.dump(dict(rep, binary=os.path.realpath(BIN), design=DESIGN), open(os.path.join(REC, name), 'w', encoding='utf-8', newline='\n'), indent=1)
    print('wrote', name, 'ok' if rep['ok'] else 'NOT OK')


def mass():
    rows = []
    for name, node, qty in PARTS:
        text = kernel('mass', node, 0)
        mat = re.search(r'material[ =]([A-Za-z0-9.\-]+)', text)
        rows.append(dict(name=name, node=node, material=mat.group(1) if mat else None, qty=qty, volume_mm3=iv(text, 'volume'), mass_kg=iv(text, 'mass')))
        print(name, rows[-1]['mass_kg'], flush=True)
    total = lambda rs: [round(sum(r['mass_kg'][k] * r['qty'] for r in rs), 9) for k in (0, 1)]
    done = all(r['mass_kg'] and r['volume_mm3'] and r['material'] for r in rows)
    limit = 2.5 / (jet.CYC['shaft_rpm'] * 2.0 * 3.141592653589793 / 60.0) * 1000.0
    bal = []
    for name, node in ROTORS:
        text = kernel('balance', node, 0, 0, 0, 0, 0, 1, repr(float(jet.CYC['shaft_rpm'])), 2.5)
        off = iv(text, 'offset')
        bal.append(dict(name=name, node=node, offset_um=[x * 1000.0 for x in off] if off else None, limit_um=round(limit, 4), ok=bool(off) and off[1] * 1000.0 <= limit, raw=text.strip()[:600]))
        print(name, bal[-1], flush=True)
    save('mass.json', dict(source='tools/g5/certify.py mass: kernel mass and balance on every part of the built design', ok=done and all(b['ok'] for b in bal), parts=rows,
                           total_kg=total(rows) if done else None, total_excl_screws_kg=total([r for r in rows if r['node'] not in SCREWS]) if done else None, rotor_balance=bal))


def walls():
    rows = []
    for name, node in WALLS:
        text = kernel('wall', node)
        rows.append(dict(part=name, node=node, min_wall_mm=iv(text, 'min-wall'), status='certified' if 'certified' in text else 'refused', raw=text.strip()[:400]))
        print(rows[-1], flush=True)
    save('walls.json', dict(source='tools/g5/certify.py walls: kernel wall NODE on the thin-walled parts', ok=all(r['min_wall_mm'] for r in rows), rows=rows))


def above_hub(lift):
    ka, hc_r, r = math.radians(jet.IMP_KA_DEG), jet.IMP_RH1 + jet.IMP_R_HUB, jet.IMP_R_HUB - lift
    f, z0 = jet.f, jet.IMP_Z0
    ar, az = hc_r - r * math.cos(ka), z0 + r * math.sin(ka)
    return [f'{f(3.0)} {f(z0 - 3.0)}', f'(line {f(hc_r - r)} {f(z0 - 3.0)})', f'(line {f(hc_r - r)} {f(z0)})', f'(arc {f(hc_r)} {f(z0)} {f(r)} {f(ar)} {f(az)} cw)',
            f'(line {f(37.0)} {f(az)})', f'(line {f(37.0)} {f(32.0)})', f'(line {f(3.0)} {f(32.0)})', f'(line {f(3.0)} {f(z0 - 3.0)})']


def passages():
    lift = 0.5 * TOOL_MM
    blades = sorted({n for _, a, b in PASSAGES for n in (a, b)})
    d = pmi.slice_bcd(*pmi.parse_bcd(DESIGN), blades, 'passages')
    edits = [f'(node 9000 (revolve {jet.region(*above_hub(lift))}) {jet.IC})'] + [f'(node {9000 + k} (difference {n} 9000) {jet.IR})' for k, n in enumerate(blades, 1)]
    p = subprocess.run([BIN, d, 'apply', *edits], capture_output=True, text=True, timeout=7200)
    if 'committed' not in p.stdout:
        raise SystemExit('the blades could not be trimmed above the hub\n' + (p.stdout + p.stderr)[-900:])

    def one(q):
        name, a, b = q
        turbine = q == TUR_PASSAGE
        tool = 2.0 * jet.TUR_ROOT_MIN if turbine else TOOL_MM
        args = [DESIGN, 'clearance', str(a), str(b)] if turbine else [d, 'clearance', str(9001 + blades.index(a)), str(9001 + blades.index(b))]
        p = subprocess.run([BIN, *args], capture_output=True, text=True, timeout=7200)
        m = re.search(r'\[([-+0-9.e]+),\s*([-+0-9.e]+)\] certified', p.stdout)
        row = dict(passage=name, nodes=[a, b], tool_diameter_mm=tool, trimmed_above_hub_mm=0.0 if turbine else lift, gap_mm=[float(m.group(1)), float(m.group(2))] if m else None, raw=(p.stdout + p.stderr).strip()[:300])
        print(row, flush=True)
        return row

    with ThreadPoolExecutor(2) as ex:
        rows = list(ex.map(one, (*PASSAGES, TUR_PASSAGE)))
    save('passages.json', dict(source='tools/g5/certify.py passages: kernel clearance between neighbouring impeller blades, blends included, after the kernel trims away everything within one tool radius of the hub surface. '
                                      'A ball-end mill needs its full diameter only from one radius above the floor upward; below that its round tip has to seat in the root, which docs/receipts/g5/blends.json checks. The turbine row is untrimmed: its blades are measured whole, root feet included',
                               ok=all(r['gap_mm'] and r['gap_mm'][0] > r['tool_diameter_mm'] for r in rows), rows=rows))


if __name__ == '__main__':
    for job in sys.argv[1:] or ('mass', 'walls', 'passages'):
        dict(mass=mass, walls=walls, passages=passages)[job]()
