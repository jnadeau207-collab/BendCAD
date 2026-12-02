import json
import os
import re
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maglev as MG

ROOT = MG.ROOT
REC = os.path.join(ROOT, 'docs', 'receipts', 'g6b')
NUM = r'(-?[0-9.]+(?:e[-+]?[0-9]+)?)'


def nodes():
    p = json.load(open(os.path.join(REC, 'parts.json'), encoding='utf-8'))
    return p['design'], {q['name']: q['node'] for q in p['parts']}, p['extra']


def batch(design, cmds):
    t = time.time()
    out = MG.kc(design, 'batch', *sum(([*c, '::'] for c in cmds), [])[:-1], timeout=86400)
    secs = time.time() - t
    blocks = re.split(r'^== ', out, flags=re.M)[1:]
    return {b.split('\n', 1)[0].strip(): b.split('\n', 1)[1] if '\n' in b else '' for b in blocks}, secs


def iv(text, key):
    m = re.search(key + r'\s*\[' + NUM + ', ' + NUM + r'\]', text)
    return (float(m.group(1)), float(m.group(2))) if m else None


def main():
    design, n, ex = nodes()
    side = [k[2:] for k in n if k.startswith('r_')]
    clear_pairs = [('core', 'rail'), ('coil_0', 'core'), ('coil_1', 'core'), ('coil_0', 'rail'), ('coil_1', 'rail'), ('coil_1', 'frame'),
                   ('coil_0', 'frame'), ('frame', 'rail'), ('skid_0', 'rail'), ('skid_1', 'rail'), ('keeper_0', 'coil_0'), ('keeper_1', 'coil_1'),
                   ('sensor', 'rail'), ('sensor', 'sbracket'), ('sensor', 'coil_0'), ('sensor', 'core'), ('sensor', 'frame'),
                   ('sbracket', 'coil_0'), ('sbracket', 'coil_1'), ('sbracket', 'core'), ('sbracket', 'rail')]
    cmds = [['clearance', str(n['r_' + a]), str(n['r_' + b])] for a, b in clear_pairs]
    cmds += [['clearance', str(ex[t]), str(n['r_rail'])] for t in ('core_gap_min', 'core_gap_max', 'sensor_gap_min', 'sensor_gap_max')]
    cmds += [['wall', str(n['r_core'])], ['measure', str(n['r_core'])]]
    m12 = sorted(k for k in side if k.startswith('bolt_m12_'))
    m10 = sorted(k for k in side if k.startswith('bolt_m10_'))
    joints = [(sd + k, sd + 'frame', sd + ('keeper_%d' % (int(k.rsplit('_', 1)[1]) % 2) if k in m12 else
                                         'skid_%d' % ((int(k.rsplit('_', 1)[1]) // 4) if sd == 'r_' else 1 - int(k.rsplit('_', 1)[1]) // 4)))
              for sd in ('r_', 'l_') for k in m12 + m10]
    joints += [(sd + k, sd + 'frame', sd + 'sbracket') for sd in ('r_', 'l_') for k in sorted(k for k in side if k.startswith('bolt_s10_'))]
    cmds += [['fasten', str(n[a]), str(n[b]), str(n[c])] for a, b, c in joints]
    cmds += [['flat', str(ex['frame_holed']), '0.33', '0.5', f'{MG.WORK}/frame_flat.dxf']]
    cmds += [['measure', str(n[k])] for k in sorted(n) if k.startswith('r_')]
    res, secs = batch(design, cmds)
    get = lambda *c: res.get(' '.join(c), '')
    clear = {f'{a}/{b}': iv(get('clearance', str(n['r_' + a]), str(n['r_' + b])), 'clearance') for a, b in clear_pairs}
    gaps = dict(nominal=clear['core/rail'], at_min=iv(get('clearance', str(ex['core_gap_min']), str(n['r_rail'])), 'clearance'),
                at_max=iv(get('clearance', str(ex['core_gap_max']), str(n['r_rail'])), 'clearance'))
    wall = iv(get('wall', str(n['r_core'])), 'min-wall')
    lo_r, hi_r = MG.SENSOR['range_mm']
    rd = dict(nominal=clear['sensor/rail'], at_min=iv(get('clearance', str(ex['sensor_gap_min']), str(n['r_rail'])), 'clearance'),
              at_max=iv(get('clearance', str(ex['sensor_gap_max']), str(n['r_rail'])), 'clearance'))
    in_range = all(v is not None and lo_r <= v[0] and v[1] <= hi_r for v in rd.values())
    tracks = all(rd[k] is not None and gaps[k] is not None and abs(rd[k][0] - gaps[k][0]) < 1e-6 and abs(rd[k][1] - gaps[k][1]) < 1e-6 for k in rd)
    free = clear['sensor/sbracket'] is not None and clear['sensor/sbracket'][0] > 0.0
    mid = 0.5 * (lo_r + hi_r)
    sensor = dict(ok=in_range and tracks and free, reading_mm=rd, range_mm=[lo_r, hi_r], rated_standoff_mm=mid,
                  standoff_ok=rd['nominal'] is not None and rd['nominal'][0] <= mid <= rd['nominal'][1] + 1e-9, tracks_gap=tracks, free_in_bracket_hole=clear['sensor/sbracket'],
                  target='rail web underside between the legs, S235JR, %.0f mm wide (standard target 45 x 45 mm)' % (MG.PITCH - MG.W_POLE),
                  part=MG.SENSOR)
    fasten = {}
    for a, b, c in joints:
        t = get('fasten', str(n[a]), str(n[b]), str(n[c]))
        v = re.search(r'verdict (\S+)', t)
        fasten[a] = dict(into=c, verdict=v.group(1) if v else None, lines=[ln for ln in t.splitlines() if 'status=' in ln])
    flat = get('flat', str(ex['frame_holed']), '0.33', '0.5', f'{MG.WORK}/frame_flat.dxf')
    masses = {}
    dens = {g[0]: g[1] for g in (MG.STEEL, MG.SHEET, MG.RAIL_STEEL, MG.M19, MG.COIL, MG.BOLT, MG.SENSOR_MAT)}
    grade = {q['name']: q['grade'] for q in json.load(open(os.path.join(REC, 'parts.json'), encoding='utf-8'))['parts']}
    for k in sorted(n):
        if k.startswith('r_'):
            t = get('measure', str(n[k]))
            vol = iv(t, 'volume=')
            masses[k[2:]] = dict(volume=vol, grade=grade[k], density=dens[grade[k]],
                                 kg=0.5 * (vol[0] + vol[1]) * 1e-9 * dens[grade[k]] if vol else None, raw=t.strip().splitlines()[-1][:300] if t.strip() else '')
    rep = dict(binary=MG.BIN, design=design, seconds=secs, clearances=clear, gap=gaps, core_min_wall=wall, fasten=fasten, sensor=sensor,
               flat=flat.strip(), masses=masses)
    json.dump(rep, open(os.path.join(REC, 'checks.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
    print('seconds', round(secs, 1))
    for k, x in clear.items():
        print('clearance', k, x)
    print('gaps', gaps, 'pole width (min wall)', wall)
    print('fasten', {k: v['verdict'] for k, v in fasten.items()})
    print('sensor', sensor['ok'], sensor['reading_mm'])
    print(flat[-1500:])


if __name__ == '__main__':
    main()
