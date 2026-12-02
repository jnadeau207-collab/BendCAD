import os
import re
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cfd_report as R

DOCKER = os.environ.get('DOCKER', r'C:\Program Files\Docker\Docker\resources\bin\docker.exe')
RAMP_END = 2000
SETTLE = 500
FINAL_MIN = 1000


def container(case):
    ids = subprocess.run([DOCKER, 'ps', '-q', '--filter', 'ancestor=opencfd/openfoam-default:2412'], capture_output=True, text=True).stdout.split()
    want = os.path.normcase(os.path.normpath(case))
    for c in ids:
        out = subprocess.run([DOCKER, 'inspect', '-f', '{{range .Mounts}}{{.Source}}|{{.Destination}}{{end}}', c], capture_output=True, text=True).stdout.strip()
        src, _, dst = out.partition('|')
        src = os.path.normcase(os.path.normpath(src))
        if want == src:
            return c, dst
        if want.startswith(src + os.sep):
            return c, dst + '/' + os.path.relpath(want, src).replace(os.sep, '/')
    return None


def now(case):
    t = None
    if not os.path.exists(os.path.join(case, 'log.rhoSimpleFoam')):
        return None
    with open(os.path.join(case, 'log.rhoSimpleFoam'), encoding='utf-8', errors='replace') as fh:
        for ln in fh:
            if ln.startswith('Time = '):
                t = int(float(ln.split()[2]))
    return t


def end_time(case):
    m = re.search(r'endTime\s+(\d+)', open(os.path.join(case, 'system', 'controlDict'), encoding='utf-8', errors='replace').read())
    return int(m.group(1)) if m else None


def steady_after(case, t0, tol=0.005):
    mi = [r for r in R.series(case, 'massIn') if r[0] > t0]
    po = [r for r in R.series(case, 'pDel') if r[0] > t0]
    return R.steady([r[1] for r in mi[-50:]], tol) and R.steady([r[1] for r in po[-50:]], tol), (mi[-1] if mi else None), (po[-1] if po else None)


def stop(case, t):
    c = container(case)
    if c:
        subprocess.run([DOCKER, 'exec', c[0], 'bash', '-lc', f'foamDictionary -entry endTime -set {t} {c[1]}/system/controlDict > /dev/null'], capture_output=True, text=True)
    return c


def main(case):
    final_from = None
    while container(case):
        t, e = now(case), end_time(case)
        if t is None or e is None:
            time.sleep(60)
            continue
        if e > 6000 and final_from is None:
            final_from = t
        start = final_from + FINAL_MIN if final_from is not None else RAMP_END + SETTLE
        ok, mi, po = steady_after(case, start)
        if t > start and ok and e > t + 1:
            c = stop(case, t + 1)
            print(time.strftime('%H:%M:%S'), 'steady at', t, 'stage', 'final' if final_from is not None else 'spinup', 'massIn', mi, 'pDel', po, 'stopped', c, flush=True)
        time.sleep(120)
    print('case finished', case, flush=True)


if __name__ == '__main__':
    main(sys.argv[1])
