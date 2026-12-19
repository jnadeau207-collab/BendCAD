import json
import math
import os
import re
import socket
import subprocess
import sys
import tempfile
import time

BIN = sys.argv[1] if len(sys.argv) > 1 else os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
WORK = '/tmp/bc-cp34'
PI = math.pi
RESULTS = []


def wsl(*args, timeout=300):
    t = time.time()
    pre = ['wsl.exe', '-e'] if os.name == 'nt' else []
    r = subprocess.run([*pre, *args], capture_output=True, text=True, timeout=timeout,
                       env=dict(os.environ, MSYS_NO_PATHCONV='1'))
    return r.stdout + r.stderr, time.time() - t


def cli(design, *args):
    return wsl(BIN, f'{WORK}/{design}', *args)


def fresh(design, *edits):
    wsl('mkdir', '-p', WORK)
    cli(design, 'new')
    return cli(design, 'apply', *edits)


def record(name, ok, **info):
    RESULTS.append(dict(name=name, ok=bool(ok), **info))
    tag = 'PASS ' if ok else 'FAIL '
    brief = {k: v for k, v in info.items() if k != 'detail'}
    print(f'{tag}{name} {brief}', flush=True)
    if not ok and 'detail' in info:
        print('  detail:', str(info['detail'])[:800], flush=True)


def vol_iv(out, node):
    m = re.search(rf'node {node}: ok .*?volume=\[([^,]+), ([^\]]+)\]', out)
    return (float(m.group(1)), float(m.group(2))) if m else None


def div_vol_iv(out):
    m = re.search(r'moments volume=\[([^,]+), ([^\]]+)\]', out)
    return (float(m.group(1)), float(m.group(2))) if m else None


def occt_check_step(step_path):
    if os.name != 'nt':
        try:
            from build123d import import_step
            sh = import_step(step_path)
            solids = sh.solids() if hasattr(sh, 'solids') else [sh]
            return dict(
                n_solids=len(solids),
                valid=all(s.is_valid for s in solids),
                volume=sum(s.volume for s in solids),
                area=sum(s.area for s in solids),
                faces=sum(len(s.faces()) for s in solids),
            )
        except Exception as e:
            return dict(error=str(e))
    code = f"""
import json
from build123d import import_step
sh = import_step({step_path!r})
solids = sh.solids() if hasattr(sh, 'solids') else [sh]
out = dict(
    n_solids=len(solids),
    valid=all(s.is_valid for s in solids),
    volume=sum(s.volume for s in solids),
    area=sum(s.area for s in solids),
    faces=sum(len(s.faces()) for s in solids),
)
print(json.dumps(out))
"""
    out, _ = wsl('/home/jesse/cad-venv/bin/python', '-c', code)
    for ln in reversed(out.strip().splitlines()):
        if ln.startswith('{'):
            return json.loads(ln)
    return dict(error=out)


def test_bolt_in_tapped_hole():
    # Plate 30x30x8 with M4 modelled through tapped hole at (15,15);
    # M4x16 ISO 4762 screw placed coaxially at (15,15,-4) so threads engage z in [0,8]
    # and head sits cleanly outside the plate (above z=12? Wait: screw shank is z in [0,16], head [16,20];
    # wait: in fasten, head sits at top of clearance plate -> place screw at (15,15,0) with plate z in [0,8],
    # clearance plate z in [8,16], head at z in [16,20]!)
    d = 'joint.bcd'
    out, dt = fresh(
        d,
        '(node 1 (box 30 30 8) (intent create any any 1 0))',
        '(material 1 6082-T6 2700 23.1e-6)',
        '(node 2 (holes 1 (face 1 n1.c0.top) through (tapped M4 15 15 modelled)) (intent remove any any 1 1))',
        '(node 3 (screw ISO4762 M4 16) (intent create any 0 1 0))',
        '(material 3 AISI304-ANN)',
        '(node 4 (move 3 15 15 0 0) (intent same any any 1 0))',
        '(node 5 (move 3 15.6 15 0 0) (intent same any any 1 0))',
        '(node 6 (box 30 30 8) (intent create any any 1 0))',
        '(node 7 (holes 6 (face 6 n6.c0.top) through (clearance M4 medium 15 15)) (intent remove any any 1 1))',
        '(node 8 (move 7 0 0 8 0) (intent same any any 1 1))',
    )
    ok = 'committed' in out and 'modelled-thread-not-supported' not in out
    record('bolt_tapped_build', ok, dt=round(dt, 2), detail=out)
    assert ok

    # 1. mass on modelled tapped hole (node 2) & modelled screw (node 4) with propagated materials!
    m2, _ = cli(d, 'mass', '2')
    m4, _ = cli(d, 'mass', '4')
    dv2 = div_vol_iv(m2)
    dv4 = div_vol_iv(m4)
    v2 = vol_iv(out, 2)
    v4 = vol_iv(out, 4)
    ok_m2 = (
        'modelled-thread-not-supported' not in m2
        and 'moments volume=' in m2
        and 'status=certified method=divergence' in m2
        and '6082-T6' in m2
        and 'mass=[' in m2
        and dv2 is not None and v2 is not None
        and abs(0.5 * (dv2[0] + dv2[1]) - 0.5 * (v2[0] + v2[1])) < 1e-4
    )
    ok_m4 = (
        'modelled-thread-not-supported' not in m4
        and 'moments volume=' in m4
        and 'status=certified method=divergence' in m4
        and 'AISI304-ANN' in m4
        and 'mass=[' in m4
        and dv4 is not None and v4 is not None
        and abs(0.5 * (dv4[0] + dv4[1]) - 0.5 * (v4[0] + v4[1])) < 1e-4
    )
    record('mass_modelled_tapped_propagated', ok_m2, div_vol=dv2, pappus_vol=v2, detail=m2)
    record('mass_modelled_screw_propagated', ok_m4, div_vol=dv4, pappus_vol=v4, detail=m4)

    # 2. classify on modelled tapped hole (node 2) and screw (node 4)
    c_in, _ = cli(d, 'classify', '2', '2', '2', '4')
    c_bore, _ = cli(d, 'classify', '2', '15', '15', '4')
    c_s_in, _ = cli(d, 'classify', '4', '15', '15', '4')
    c_s_out, _ = cli(d, 'classify', '4', '2', '2', '4')
    ok_cl = (
        'inside' in c_in and 'outside' in c_bore
        and 'inside' in c_s_in and 'outside' in c_s_out
        and 'modelled-thread-not-supported' not in (c_in + c_bore + c_s_in + c_s_out)
    )
    record('classify_modelled_threads', ok_cl, detail=f'{c_in.strip()} | {c_bore.strip()} | {c_s_in.strip()} | {c_s_out.strip()}')

    # 3. dist on modelled threads
    di_in, _ = cli(d, 'dist', '4', '15', '15', '4')
    di_out, _ = cli(d, 'dist', '4', '25', '15', '4')
    m_di = re.search(r'distance \[([^,]+), ([^\]]+)\]', di_out)
    ok_di = (
        'distance 0' in di_in and 'status=certified' in di_in
        and m_di is not None and float(m_di.group(1)) > 7.5 and float(m_di.group(2)) < 8.6
    )
    record('dist_modelled_screw', ok_di, iv=(m_di.groups() if m_di else None), detail=di_in + '\n' + di_out)

    # 4. section (transverse z=4 and axial y=15) on modelled screw & tapped hole
    s_tr, _ = cli(d, 'section', '4', '0', '0', '1', '4')
    s_ax, _ = cli(d, 'section', '2', '0', '1', '0', '15')
    ok_sec = (
        re.search(r'summary faces=15 curves=[1-9]\d*', s_tr) is not None
        and 'modelled-thread-not-supported' not in s_tr
        and re.search(r'summary faces=10 curves=[1-9]\d*', s_ax) is not None
        and 'modelled-thread-not-supported' not in s_ax
    )
    record('section_modelled_threads', ok_sec, detail=s_tr[-300:] + '\n---\n' + s_ax[-300:])

    # 5. interf & clearance: coaxial M4 6g bolt in M4 6H tapped hole (out-of-phase collision, in-phase basic-profile contact),
    # plus coaxial M4 6g bolt inside M5 6H modelled tapped hole (certified strict positive radial clearance 0.1227 mm)!
    i_ok, dt_i = cli(d, 'interf', '2', '4')
    i_hit, _ = cli(d, 'interf', '2', '5')
    cl_ok, dt_c = cli(d, 'clearance', '2', '4')
    in_phase = '(assembly (inst plate 2 0 0 0 0) (inst bolt 3 15 15 0.35 0) (fix 1 plate) (fix 2 bolt))'
    c_phase, _ = cli(d, 'asm', 'clear', in_phase)
    m_phase = re.search(r'clearance \[([^,]+), ([^\]]+)\]', c_phase)
    far = '(assembly (inst plate 2 0 0 0 0) (inst bolt 3 45 15 0 0) (fix 1 plate) (fix 2 bolt))'
    i_far, _ = cli(d, 'asm', 'interf', far)
    c_far, _ = cli(d, 'asm', 'clear', far)
    m_far = re.search(r'clearance \[([^,]+), ([^\]]+)\]', c_far)
    out_m5, _ = cli(d, 'apply', '(node 12 (holes 1 (face 1 n1.c0.top) through (tapped M5 15 15 modelled)) (intent remove any any 1 1))')
    i_m5, _ = cli(d, 'interf', '12', '4')
    c_m5, _ = cli(d, 'clearance', '12', '4')
    m_m5 = re.search(r'clearance \[([^,]+), ([^\]]+)\]', c_m5)
    ok_interf = (
        'relation interference status=certified' in i_ok
        and 'relation interference status=certified' in i_hit
        and 'relation disjoint status=certified' in i_far
        and 'committed' in out_m5
        and 'relation disjoint status=certified' in i_m5
        and 'modelled-thread-not-supported' not in (i_ok + i_hit + i_far + i_m5)
    )
    ok_clear = (
        'clearance 0 status=certified state=interference' in cl_ok
        and m_phase is not None and float(m_phase.group(1)) == 0.0 and float(m_phase.group(2)) < 1e-10
        and m_far is not None and float(m_far.group(1)) > 0.0 and float(m_far.group(2)) >= float(m_far.group(1))
        and m_m5 is not None and float(m_m5.group(1)) > 0.0 and abs(float(m_m5.group(2)) - 0.1227) < 1e-4
        and 'modelled-thread-not-supported' not in (cl_ok + c_phase + c_far + c_m5)
    )
    record('interf_bolt_in_tapped_hole', ok_interf, dt=round(dt_i, 2), detail=i_ok.strip() + ' || ' + i_m5.strip())
    record('clearance_bolt_in_tapped_hole', ok_clear, dt=round(dt_c, 2),
           phase_iv=(m_phase.groups() if m_phase else None), m5_iv=(m_m5.groups() if m_m5 else None),
           detail=cl_ok + '\n' + c_phase + '\n' + c_m5)

    # 6. fasten on modelled tapped hole (plate 8 clearance -> plate 2 modelled M4 tap with propagated 6082-T6!)
    # M4 in Al (6082-T6) needs 2*d = 8 mm engagement -> plate 2 is 8 mm thick -> pass!
    fz_ok, _ = cli(d, 'fasten', '4', '8', '2')
    ok_fz = (
        ' 0 not-analyzed' in fz_ok
        and 'verdict pass' in fz_ok
        and 'modelled-thread-not-supported' not in fz_ok
    )
    record('fasten_modelled_tapped_pass', ok_fz, detail=fz_ok)

    # Short engagement check: 4 mm thick Al tapped plate -> engagement 4 < 8 -> verdict fail!
    out_s, _ = cli(
        d, 'apply',
        '(node 9 (box 30 30 4) (intent create any any 1 0))',
        '(material 9 6082-T6 2700 23.1e-6)',
        '(node 10 (holes 9 (face 9 n9.c0.top) through (tapped M4 15 15 modelled)) (intent remove any any 1 1))',
    )
    fz_fail, _ = cli(d, 'fasten', '4', '8', '10')
    ok_fzf = 'verdict fail' in fz_fail and ' 0 not-analyzed' in fz_fail and 'engaged=4' in fz_fail
    record('fasten_modelled_tapped_short_fail', ok_fzf, detail=fz_fail)

    # 7. asm (solve, faces, interf, clear, mass, step) on modelled threads + OCCT STEP check!
    asm_s = '(assembly (inst plate 2 0 0 0 0) (inst bolt 3 15 15 0 0) (fix 1 plate) (fix 2 bolt))'
    a_sol, _ = cli(d, 'asm', 'solve', asm_s)
    a_fac, _ = cli(d, 'asm', 'faces', 'bolt', asm_s)
    a_int, _ = cli(d, 'asm', 'interf', asm_s)
    a_clr, _ = cli(d, 'asm', 'clear', asm_s)
    a_mas, _ = cli(d, 'asm', 'mass', asm_s)
    stp = f'{WORK}/joint_asm.stp'
    a_stp, _ = cli(d, 'asm', 'step', stp, asm_s)
    oc = occt_check_step(stp)
    exp_v = 0.5 * (v2[0] + v2[1]) + 0.5 * (v4[0] + v4[1])
    ok_asm = (
        'asm solved' in a_sol
        and 'helicoid' in a_fac
        and 'relation ' in a_int and 'refused' not in a_int
        and 'clearance ' in a_clr
        and 'plate 6082-T6 mass=' in a_mas
        and 'bolt AISI304-ANN mass=' in a_mas
        and 'wrote ' in a_stp
        and oc.get('valid') is True
        and oc.get('n_solids') == 2
        and abs(oc.get('volume', 0) - exp_v) / exp_v < 1e-3
    )
    record('asm_modelled_threads_and_occt_step', ok_asm, occt=oc, exp_vol=round(exp_v, 3),
           detail=f'{a_sol}\n{a_int}\n{a_clr}\n{a_mas}\n{a_stp}')


def test_downstream_and_wall_and_partial_screw():
    d = 'features.bcd'
    out, dt = fresh(
        d,
        '(node 1 (cylinder 3.975 16) (intent create any any 1 0))',
        '(node 2 (xthread 1 (face 1 n1.c0.wall.0.0) M8 6g) (intent remove any any 1 0))',
        # Downstream coaxial through hole in M8 modelled stud (r=1.5 < rr=3.3234)
        '(node 3 (holes 2 (face 1 n1.c0.top) through (hole 0 0 1.5)) (intent remove any any 1 1))',
        # Downstream coaxial blind hole in M8 modelled stud
        '(node 4 (holes 2 (face 1 n1.c0.top) 5 (hole 0 0 1.0)) (intent remove any any 1 0))',
        # Block with modelled tapped hole + downstream clearance hole & pocket clear of thread shell
        '(node 5 (box 40 30 10) (intent create any any 1 0))',
        '(node 6 (holes 5 (face 5 n5.c0.top) through (tapped M4 10 15 modelled)) (intent remove any any 1 1))',
        '(node 7 (holes 6 (face 5 n5.c0.top) through (hole 30 15 3)) (intent remove any any 1 2))',
        '(node 8 (pocket 7 (face 5 n5.c0.top) 4 (region (path 22 4 (line 36 4) (line 36 10) (line 22 10)))) (intent remove any any 1 2))',
        # Partial-thread screws (L > b): M4x30 (b=20) and M8x50 (b=28)
        '(node 9 (screw ISO4762 M4 30) (intent create any 0 1 0))',
        '(node 10 (screw ISO4762 M8 50) (intent create any 0 1 0))',
    )
    ok = 'committed' in out and 'modelled-thread-not-supported' not in out
    record('downstream_and_partial_screw_build', ok, dt=round(dt, 2), detail=out)
    assert ok

    # Refusal when a downstream boolean tool cuts into the helical thread shell!
    bad1, _ = cli(d, 'apply', '(node 11 (holes 2 (face 1 n1.c0.top) through (hole 3.5 0 0.5)) (intent remove any any 1 any))')
    bad2, _ = cli(d, 'apply', '(node 12 (holes 6 (face 5 n5.c0.top) through (hole 11.8 15 0.5)) (intent remove any any 1 any))')
    ok_ref = (
        'rejected' in bad1 and 'thread-shell-intersection' in bad1
        and 'rejected' in bad2 and 'thread-shell-intersection' in bad2
    )
    record('downstream_thread_shell_intersection_refused', ok_ref, detail=bad1 + '\n---\n' + bad2)

    # Wall on external modelled stud (node 2) and hollow external stud (node 3 -> rr - 1.5 = 1.82341765 mm!)
    w2, _ = cli(d, 'wall', '2')
    w3, _ = cli(d, 'wall', '3')
    w9, _ = cli(d, 'wall', '9')
    m_w3 = re.search(r'min-wall \[([^,]+), ([^\]]+)\]', w3)
    rr_m8 = 4.0 - 0.5 * 1.0825317547305483 * 1.25
    exp_w3 = rr_m8 - 1.5
    ok_w = (
        'modelled-thread-not-supported' not in (w2 + w3 + w9)
        and 'thread-teeth x2 M8 6g' in w2
        and 'thread-teeth x2 M8 6g' in w3
        and m_w3 is not None and float(m_w3.group(1)) <= exp_w3 + 1e-4 and float(m_w3.group(2)) >= exp_w3 - 1e-4
        and abs(float(m_w3.group(2)) - exp_w3) < 0.05
        and 'min-wall [' in w9 and 'thread-teeth x9 M4 6g' in w9
    )
    record('wall_external_and_hollow_stud_and_screw', ok_w,
           w3_iv=(m_w3.groups() if m_w3 else None), exp_w3=round(exp_w3, 5), detail=w2 + '\n---\n' + w3 + '\n---\n' + w9)

    # Partial-thread screw std + threads + mass + check + OCCT STEP
    st9, _ = cli(d, 'std', '9')
    th9, _ = cli(d, 'threads', '9')
    ck9, _ = cli(d, 'check', '9')
    ms9, _ = cli(d, 'mass', '9')
    stp9 = f'{WORK}/m4x30.stp'
    sp9, _ = cli(d, 'step', '9', stp9)
    oc9 = occt_check_step(stp9)
    dv9 = div_vol_iv(ms9)
    v9 = vol_iv(out, 9)
    ok_sc9 = (
        'ISO 4762 M4x30' in st9 and 'thread-length=20 b=20' in st9 and 'status=pass' in st9 and '0 fail' in st9
        and 'M4x0.7 6g' in th9 and 'status=certified' in th9
        and ck9.startswith('ok:')
        and 'wrote ' in sp9
        and oc9.get('valid') is True and oc9.get('n_solids') == 1
        and dv9 is not None and v9 is not None
        and abs(0.5 * (dv9[0] + dv9[1]) - oc9['volume']) / oc9['volume'] < 1e-3
    )
    record('partial_screw_M4x30_std_mass_occt', ok_sc9, occt=oc9, div_vol=dv9, detail=st9 + '\n' + sp9)

    # Downstream hollow stud (node 3) and tapped+pocketed block (node 8) OCCT STEP parity
    stp3 = f'{WORK}/hollow_stud.stp'
    stp8 = f'{WORK}/tapped_block.stp'
    cli(d, 'step', '3', stp3)
    cli(d, 'step', '8', stp8)
    oc3 = occt_check_step(stp3)
    oc8 = occt_check_step(stp8)
    v3 = vol_iv(out, 3)
    v8 = vol_iv(out, 8)
    ok_ds = (
        oc3.get('valid') is True and oc3.get('n_solids') == 1
        and v3 is not None and abs(0.5 * (v3[0] + v3[1]) - oc3['volume']) / oc3['volume'] < 1e-3
        and oc8.get('valid') is True and oc8.get('n_solids') == 1
        and v8 is not None and abs(0.5 * (v8[0] + v8[1]) - oc8['volume']) / oc8['volume'] < 1e-3
    )
    record('downstream_modelled_threads_occt_step', ok_ds, oc3=oc3, oc8=oc8)


def test_material_propagation():
    d = 'matprop.bcd'
    out, dt = fresh(
        d,
        '(node 1 (box 20 20 10) (intent create any any 1 0))',
        '(material 1 6082-T6 2700 23.1e-6)',
        '(node 2 (holes 1 (face 1 n1.c0.top) through (hole 10 10 3)) (intent remove any any 1 1))',
        '(node 3 (fillet 2 (edge 1 n1.c0.top n1.c0.wall.0.0) 1) (intent remove any any 1 1))',
        '(node 4 (move 3 5 0 0 0) (intent same any any 1 1))',
        # Difference with an unbound tool still inherits base material!
        '(node 5 (box 4 4 4) (intent create any any 1 0))',
        '(node 6 (move 5 2 2 8 0) (intent same any any 1 0))',
        '(node 7 (difference 4 6) (intent remove any any 1 1))',
        # Explicit override on node 8 propagates to node 9!
        '(node 8 (move 7 0 0 1 0) (intent same any any 1 1))',
        '(material 8 AISI304-ANN)',
        '(node 9 (rotate 8 z 90) (intent same any any 1 1))',
        # Same-grade union inherits grade!
        '(node 10 (box 10 10 10) (intent create any any 1 0))',
        '(material 10 6082-T6 2700 23.1e-6)',
        '(node 11 (move 10 15 0 0 0) (intent same any any 1 0))',
        '(node 12 (union 1 11) (intent add any any 1 0))',
        # Mixed-grade union (6082-T6 U AISI304-ANN) becomes unbound!
        '(node 13 (box 10 10 10) (intent create any any 1 0))',
        '(material 13 AISI304-ANN)',
        '(node 14 (move 13 15 0 0 0) (intent same any any 1 0))',
        '(node 15 (union 1 14) (intent add any any 1 0))',
    )
    assert 'committed' in out, out

    m2, _ = cli(d, 'mass', '2')
    m4, _ = cli(d, 'mass', '4')
    m7, _ = cli(d, 'mass', '7')
    m9, _ = cli(d, 'mass', '9')
    m12, _ = cli(d, 'mass', '12')
    m15, _ = cli(d, 'mass', '15')
    b7, _ = cli(d, 'balance', '7', '15', '10', '0', '0', '0', '1', '3000', '2.5')
    b15, _ = cli(d, 'balance', '15', '15', '5', '0', '0', '0', '1', '3000', '2.5')
    stp7 = f'{WORK}/mat7.stp'
    cli(d, 'step', '7', stp7)
    stp_txt, _ = wsl('cat', stp7)

    ok_prop = (
        '6082-T6' in m2 and '6082-T6' in m4 and '6082-T6' in m7
        and 'AISI304-ANN' in m9 and '6082-T6' not in m9
        and '6082-T6' in m12
        and 'mass=[' not in m15
        and 'balance' in b7 and 'node-has-no-material' not in b7
        and 'node-has-no-material' in b15
        and '6082-T6' in stp_txt
    )
    record('material_propagation_override_and_conflict', ok_prop,
           detail=f'm7={m7.splitlines()[-1]}\nm9={m9.splitlines()[-1]}\nm12={m12.splitlines()[-1]}\nm15={m15.splitlines()[-1]}\nb15={b15}')


def test_multipart_workspaces():
    d = 'ws.bcd'
    out, dt = fresh(
        d,
        '(node 1 (box 30 30 10) (intent create any any 1 0))',
        '(material 1 6082-T6 2700 23.1e-6)',
        '(node 2 (holes 1 (face 1 n1.c0.top) through (tapped M5 15 15 modelled)) (intent remove any any 1 1))',
        '(node 3 (screw ISO4762 M5 20) (intent create any 0 1 0))',
        '(material 3 AISI304-ANN)',
        '(part housing 2)',
        '(part fastener 3)',
        '(assembly main (inst h housing 0 0 0 0) (inst b fastener 15 15 0 0) (fix 1 h) (fix 2 b))',
    )
    ok_init = 'committed' in out
    record('workspace_part_and_assembly_commit', ok_init, dt=round(dt, 2), detail=out)
    assert ok_init

    # 1. show round-trip preserves (part ...) and (assembly ...)
    sh, _ = cli(d, 'show')
    ok_sh = '(part housing 2)' in sh and '(part fastener 3)' in sh and '(assembly main (inst h housing 0 0 0 0)' in sh
    record('workspace_show_roundtrip', ok_sh, detail=sh)

    # 2. asm list
    ls, _ = cli(d, 'asm', 'list')
    ok_ls = (
        'parts 2' in ls
        and 'part housing node 2' in ls
        and 'part fastener node 3' in ls
        and 'assemblies 1' in ls
        and 'assembly main ninst=2 nmates=2' in ls
    )
    record('workspace_asm_list', ok_ls, detail=ls)

    # 3. Resolve saved assembly by name AND by sole default (omitted!) across asm verbs
    s_named, _ = cli(d, 'asm', 'solve', 'main')
    s_def, _ = cli(d, 'asm', 'solve')
    m_def, _ = cli(d, 'asm', 'mass')
    i_def, _ = cli(d, 'asm', 'interf')
    c_def, _ = cli(d, 'asm', 'clear')
    f_def, _ = cli(d, 'asm', 'faces', 'b')
    e_def, _ = cli(d, 'asm', 'explode', '0', '0', '1', '5')
    stp_def = f'{WORK}/ws_main.stp'
    st_def, _ = cli(d, 'asm', 'step', stp_def)
    oc_ws = occt_check_step(stp_def)
    ok_verbs = (
        s_named == s_def and 'asm solved' in s_def
        and 'h 6082-T6 mass=' in m_def and 'b AISI304-ANN mass=' in m_def
        and 'relation ' in i_def and 'refused' not in i_def
        and 'clearance ' in c_def
        and 'b.n3.' in f_def and 'helicoid' in f_def
        and 'asm exploded' in e_def
        and 'wrote ' in st_def and oc_ws.get('valid') is True and oc_ws.get('n_solids') == 2
    )
    record('workspace_asm_named_and_default_verbs', ok_verbs, occt=oc_ws,
           detail=f'{s_def}\n{m_def}\n{i_def}\n{c_def}\n{st_def}')

    # 4. scene with saved assembly (--asm main, shorthand main, and sole default) + named part in explicit spec
    sc_dir = f'{WORK}/sc_main'
    wsl('mkdir', '-p', sc_dir)
    sc1, _ = cli(d, 'scene', sc_dir, 'ws-scene', '--asm', 'main')
    sc_json, _ = wsl('cat', f'{sc_dir}/scene.json')
    sc_dir2 = f'{WORK}/sc_part'
    wsl('mkdir', '-p', sc_dir2)
    sc2, _ = cli(d, 'scene', sc_dir2, 'part-scene', 'body', 'housing', '0.5', '0.6', '0.7', '0', '0', '0', '0')
    ok_sc = (
        'scene.json parts 2' in sc1 and '"name":"h"' in sc_json and '"name":"b"' in sc_json
        and 'scene.json parts 1' in sc2
    )
    record('workspace_scene_saved_asm_and_part_ref', ok_sc, detail=sc1 + '\n' + sc2 + '\n' + sc_json)

    # 5. Multiple saved assemblies -> ambiguous when omitted, exact when named; unknown-assembly error
    cli(d, 'apply', '(assembly alt (inst h housing 0 0 0 0) (inst b fastener 20 15 0 0) (fix 1 h) (fix 2 b))')
    s_amb, _ = cli(d, 'asm', 'solve')
    s_alt, _ = cli(d, 'asm', 'solve', 'alt')
    s_unk, _ = cli(d, 'asm', 'solve', 'nope')
    ok_multi = 'ambiguous-assembly' in s_amb and 'asm solved' in s_alt and 'unknown-assembly nope' in s_unk
    record('workspace_multi_assembly_disambiguation', ok_multi, detail=f'{s_amb} | {s_unk}')

    # 6. Validation errors & delete-part / delete-assembly
    r_num, _ = cli(d, 'apply', '(part 999 1)')
    r_bad_nd, _ = cli(d, 'apply', '(part ghost 99)')
    r_bad_asm, _ = cli(d, 'apply', '(assembly broken (inst x nope 0 0 0 0) (fix 1 x))')
    r_del_used, _ = cli(d, 'apply', '(delete 2)')
    ok_val = (
        'rejected' in r_num and 'part-name-numeric' in r_num
        and 'rejected' in r_bad_nd and 'unknown-node 99' in r_bad_nd
        and 'rejected' in r_bad_asm
        and 'rejected' in r_del_used and 'unknown-node 2' in r_del_used
    )
    record('workspace_atomic_validation', ok_val, detail=f'{r_num}\n{r_bad_nd}\n{r_bad_asm}\n{r_del_used}')

    r_clean, _ = cli(d, 'apply', '(delete-assembly alt)', '(delete-assembly main)', '(delete-part fastener)')
    ls2, _ = cli(d, 'asm', 'list')
    ok_del = 'committed' in r_clean and 'parts 1' in ls2 and 'assemblies 0' in ls2
    record('workspace_delete_part_and_assembly', ok_del, detail=ls2)


def main():
    test_bolt_in_tapped_hole()
    test_downstream_and_wall_and_partial_screw()
    test_material_propagation()
    test_multipart_workspaces()

    n_ok = sum(1 for r in RESULTS if r['ok'])
    n_tot = len(RESULTS)
    print(f'\nCP-3.4 SUMMARY: {n_ok}/{n_tot} passed', flush=True)
    if n_ok != n_tot:
        sys.exit(1)


if __name__ == '__main__':
    main()
