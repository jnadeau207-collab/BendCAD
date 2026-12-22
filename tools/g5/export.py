import concurrent.futures as cf
import json
import os
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(__file__))
import certify
import pmi

BIN, DESIGN, EXPORT, sha = pmi.BIN, pmi.DESIGN, pmi.EXPORT, pmi.sha
STL = os.path.join(EXPORT, 'stl')
MADE = [(name, node) for name, node, _ in pmi.PART_PMI]
STANDARD = [(name, node) for name, node, _ in certify.PARTS if name not in dict(MADE)]


def made_from(name, node):
    return dict(slice_sha256=sha(pmi.slice_bcd(*pmi.parse_bcd(DESIGN), [node], f'pmi_{name}')), kernel_sha256=sha(BIN))


def write(job):
    kind, name, node = job
    rel = f'{name}.stp' if kind == 'step' else f'stl/{name}.stl'
    out, key = os.path.join(EXPORT, rel), made_from(name, node)
    if os.path.exists(out) and pmi.built_from().get(rel) == dict(key, sha256=sha(out)):
        print('same', rel, flush=True)
        return True
    if os.path.exists(out):
        os.remove(out)
    t = time.time()
    p = subprocess.run([BIN, DESIGN, kind, str(node), out, *(['2'] if kind == 'stl' else [])], capture_output=True, text=True, timeout=7200)
    text = (p.stdout + p.stderr).strip()
    ok = p.returncode == 0 and os.path.exists(out) and 'error' not in text and 'refused' not in text
    if ok:
        pmi.stamp(rel, dict(key, sha256=sha(out)))
    print('ok  ' if ok else 'FAIL', kind, name, round(time.time() - t, 1), 's |', text[-220:].replace('\n', ' | '), flush=True)
    return ok


def parts():
    os.makedirs(STL, exist_ok=True)
    os.makedirs(pmi.WORK, exist_ok=True)
    jobs = [('stl', n, i) for n, i in sorted(MADE, key=lambda x: x[0] not in ('turbine', 'impeller', 'liner', 'diffuser', 'ngv'))] + [('step', n, i) for n, i in STANDARD]
    with cf.ThreadPoolExecutor(int(os.environ.get('G5_JOBS', '3'))) as ex:
        return all(list(ex.map(write, jobs)))


def manifest():
    os.makedirs(pmi.WORK, exist_ok=True)
    rows, missing, built = {}, [], pmi.built_from()
    for name, node, qty in certify.PARTS:
        row, key = dict(node=node, qty=qty), made_from(name, node)
        for kind, rel in (('step', f'{name}.stp'), ('stl', f'stl/{name}.stl')):
            path = os.path.join(EXPORT, rel)
            if kind == 'stl' and name not in dict(MADE):
                continue
            if os.path.exists(path) and built.get(rel) == dict(key, sha256=sha(path)):
                row[kind], row[kind + '_sha256'] = path, sha(path)
            else:
                missing.append(f'{name}.{kind}')
        rows[name] = row
    asm = os.path.join(EXPORT, 'g5_assembly.stp')
    if not os.path.exists(asm) or os.path.getmtime(asm) < os.path.getmtime(DESIGN):
        missing.append('g5_assembly.stp')
    rep = dict(gate='G5', source='tools/g5/export.py manifest', binary=os.path.realpath(BIN), binary_sha256=sha(BIN), design=DESIGN, design_sha256=sha(DESIGN), export_dir=EXPORT,
               assembly_step=asm, assembly_step_sha256=sha(asm) if os.path.exists(asm) else None, stl_dir=STL, missing_or_not_from_this_design=missing, parts=rows)
    json.dump(rep, open(os.path.join(EXPORT, 'manifest.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
    print('manifest', len(rows), 'parts, missing or stale:', missing or 'none')
    return not missing


if __name__ == '__main__':
    done = [dict(parts=parts, manifest=manifest)[job]() for job in sys.argv[1:] or ('parts', 'manifest')]
    sys.exit(0 if all(done) else 1)
