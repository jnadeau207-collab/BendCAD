import json
import math
import os
import re
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maglev as MG

from OCP.BRepAdaptor import BRepAdaptor_Surface
from OCP.BRepBndLib import BRepBndLib
from OCP.BRepExtrema import BRepExtrema_DistShapeShape
from OCP.BRepGProp import BRepGProp
from OCP.Bnd import Bnd_Box
from OCP.Extrema import Extrema_ExtAlgo_Tree, Extrema_ExtFlag_MIN
from OCP.GProp import GProp_GProps
from OCP.GeomAbs import GeomAbs_Cylinder
from OCP.TopAbs import TopAbs_FACE
from OCP.TopExp import TopExp_Explorer
from OCP.TopoDS import TopoDS
from build123d import import_step

REC = os.path.join(MG.ROOT, 'docs', 'receipts', 'g6b')
EXPORT = os.environ.get('G6B_EXPORT', MG.WORK + '/export')
NUM = r'(-?[0-9.]+(?:e[-+]?[0-9]+)?)'
T0 = time.time()


def log(*a):
    print(f'{time.time() - T0:7.1f}s', *a, file=sys.stderr, flush=True)


def volume(s):
    g = GProp_GProps()
    BRepGProp.VolumeProperties_s(s, g, 1e-7)
    return g.Mass()


def bbox(s):
    b = Bnd_Box()
    BRepBndLib.Add_s(s, b)
    lo, hi = b.CornerMin(), b.CornerMax()
    return [lo.X(), lo.Y(), lo.Z(), hi.X(), hi.Y(), hi.Z()]


def dist(a, b):
    d = BRepExtrema_DistShapeShape()
    d.LoadS1(a)
    d.LoadS2(b)
    d.SetFlag(Extrema_ExtFlag_MIN)
    d.SetAlgo(Extrema_ExtAlgo_Tree)
    d.Perform()
    return d.Value()


def cyl_axes(s, radius, tol=1e-6):
    axes = set()
    ex = TopExp_Explorer(s, TopAbs_FACE)
    while ex.More():
        a = BRepAdaptor_Surface(TopoDS.Face(ex.Current()))
        if a.GetType() == GeomAbs_Cylinder:
            c = a.Cylinder()
            if abs(c.Radius() - radius) < tol:
                p, d = c.Location(), c.Axis().Direction()
                k = 1.0 / max(abs(d.X()), abs(d.Y()), abs(d.Z()))
                dx, dy, dz = d.X() * k, d.Y() * k, d.Z() * k
                t = -(p.X() * dx + p.Y() * dy + p.Z() * dz) / (dx * dx + dy * dy + dz * dz)
                axes.add((round(p.X() + t * dx, 4), round(p.Y() + t * dy, 4), round(p.Z() + t * dz, 4), round(dx, 6), round(dy, 6), round(dz, 6)))
        ex.Next()
    return axes


def export(names, n, write=True):
    cmds = []
    for k in names:
        cmds += [['measure', str(n[k])]] + ([['step', str(n[k]), f'{EXPORT}/{k}.stp']] if write else [])
    os.makedirs(EXPORT, exist_ok=True)
    t = time.time()
    out = MG.kc(MG.WORK + '/maglev.bcd', 'batch', *sum(([*c, '::'] for c in cmds), [])[:-1], timeout=86400)
    secs = time.time() - t
    blocks = {b.split('\n', 1)[0].strip(): (b.split('\n', 1)[1] if '\n' in b else '') for b in re.split(r'^== ', out, flags=re.M)[1:]}
    vols = {}
    for k in names:
        m = re.search(r'volume=\[' + NUM + ', ' + NUM + r'\]', blocks.get(f'measure {n[k]}', ''))
        vols[k] = (float(m.group(1)), float(m.group(2))) if m else None
    steps = {k: blocks.get(f'step {n[k]} {EXPORT}/{k}.stp', '').strip()[-300:] for k in names}
    return vols, steps, secs


def main():
    parts = json.load(open(os.path.join(REC, 'parts.json'), encoding='utf-8'))
    n = {q['name']: q['node'] for q in parts['parts']}
    every = sorted(n)
    bolts = [k for k in every if '_bolt_' in k]
    rep_b = sorted({k.rsplit('_', 1)[0] + '_0' for k in bolts})
    names = [k for k in every if k not in bolts] + rep_b
    vols, steps, secs = export(every, n, not os.environ.get('G6B_REUSE'))
    same = {k: vols.get(k) == vols.get(k.rsplit('_', 1)[0] + '_0') for k in bolts}
    log('exported', len(names), 'parts in', round(secs, 1), 's')
    shapes = {}
    for k in names:
        shapes[k] = import_step(f'{EXPORT}/{k}.stp').wrapped
        log('read', k)
    log('read back')
    rows, checks = [], []

    def chk(name, ok, ev):
        checks.append(dict(check=name, status='pass' if ok else 'fail', evidence=ev))
        log('PASS' if ok else 'FAIL', name, ev)

    bad = []
    non_ap242 = []
    for k in names:
        hdr = open(f'{EXPORT}/{k}.stp', encoding='utf-8', errors='replace').read(4096)
        if 'AP242_MANAGED_MODEL_BASED_3D_ENGINEERING' not in hdr:
            non_ap242.append(k)
        log('volume', k)
        v = volume(shapes[k])
        kv = vols[k]
        rel = abs(v / (0.5 * (kv[0] + kv[1])) - 1.0) if kv else None
        rows.append(dict(part=k, step_volume_mm3=v, kernel_volume_mm3=kv, rel_diff=rel, bbox=bbox(shapes[k])))
        if rel is None or rel > 1e-6:
            bad.append(k)
    chk('every exported STEP file declares AP242 schema', not non_ap242, f'{len(names) - len(non_ap242)}/{len(names)} AP242_MANAGED_MODEL_BASED_3D_ENGINEERING; missing: {non_ap242 or "none"}')
    chk('every part read back from STEP with the kernel-certified volume (1e-6)', not bad, f'{len(names)} parts read by OCCT, the screws by one copy of each kind and side ({", ".join(rep_b)}); disagree or missing: {bad or "none"}')
    chk('every screw copy carries the certified volume of the screw it was placed from', all(same.values()), f'{sum(same.values())}/{len(same)} copies identical to their kind (kernel measure)')
    g = MG.GAP
    pairs = [('r_core', 'r_rail', g, 'pole-to-rail air gap'), ('l_core', 'l_rail', g, 'pole-to-rail air gap, left'), ('r_coil_0', 'r_core', MG.CLEAR, 'coil ground insulation'),
             ('r_sensor', 'r_rail', g, 'gap-sensor standoff'), ('l_sensor', 'l_rail', g, 'gap-sensor standoff, left'),
             ('r_skid_0', 'r_rail', MG.LAND, 'landing skid to rail'), ('r_frame', 'r_rail', None, 'frame to rail'),
             ('r_air_spring', 'r_frame', 0.0, 'air spring seated on frame upper leg'),
             ('l_air_spring', 'l_frame', 0.0, 'air spring seated on frame upper leg, left'),
             ('r_air_spring', 'r_rail', None, 'air spring to rail'),
             ('r_bolt_a8_0', 'r_rail', None, 'air-spring bolt head to rail')]
    for a, b, want, what in pairs:
        d = dist(shapes[a], shapes[b])
        ok = d > 0.0 if want is None else abs(d - want) <= 0.005
        chk(f'{what} ({a}/{b}) from the export' + ('' if want is None else f' equals {want} mm (0.005)'), ok, f'{d:.6f} mm')
    fr = shapes['r_frame']
    m12 = len(cyl_axes(fr, 13.5 / 2.0))
    m10 = len(cyl_axes(fr, 11.0 / 2.0))
    m8 = len(cyl_axes(fr, 9.0 / 2.0))
    n12 = len(MG.BOLT_X) * 2
    n10 = len(MG.skid_bolts()) + len(MG.SB_PTS)
    n8 = len(MG.AS_PTS)
    chk('frame clearance holes counted from the export (ISO 273 medium: M12 13.5 mm, M10 11 mm, M8 9 mm)', m12 == n12 and m10 == n10 and m8 == n8,
        f'M12 {m12} vs {n12}, M10 {m10} vs {n10}, M8 {m8} vs {n8} (distinct axes of cylinder faces)')
    bends = len(cyl_axes(fr, MG.R_SH)) + len(cyl_axes(fr, MG.R_SH + MG.T_SH))
    chk('frame bends counted from the export (inner R and outer R + T cylinders)', bends == 4, f'{bends} cylinder axes at r {MG.R_SH} and {MG.R_SH + MG.T_SH} vs 4')
    sb = shapes['r_sbracket']
    hole = len(cyl_axes(sb, MG.S_HOLE / 2.0))
    chk('sensor bore in the bracket from the export', hole == 1, f'{hole} bore of r {MG.S_HOLE / 2.0}')
    ok = all(c['status'] == 'pass' for c in checks)
    rep = dict(source='tools/g6b/grade.py: OCCT (OCP 7.x via build123d) reading the STEP AP242 exports, an independent code path from the kernel',
               binary=MG.BIN, export=EXPORT, export_seconds=secs, ok=ok, checks=checks, parts=rows, step_lines=steps,
               evidence=f"{sum(c['status'] == 'pass' for c in checks)}/{len(checks)} checks pass on {len(names)} STEP AP242 parts read by OCCT: " +
                        '; '.join(f"{c['check']}: {c['evidence']}" for c in checks))
    json.dump(rep, open(os.path.join(REC, 'grading.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
    print('READY' if ok else 'NOT READY', rep['evidence'][:2000])


if __name__ == '__main__':
    main()
