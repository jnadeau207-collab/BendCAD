import json
import os
import re
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cfd_report as R
import jet

DOCKER = os.environ.get('DOCKER', r'C:\Program Files\Docker\Docker\resources\bin\docker.exe')
IMAGE = 'opencfd/openfoam-default:2412'
CFD = os.path.join(jet.ROOT, 'cfd')
PROCS = os.environ.get('G5_CFD_PROCS', '8')
FIRST_END = {1: 3600, 2: 3000, 3: 3000}
STEP, LAST = 500, 12000


def foam(script):
    p = subprocess.run([DOCKER, 'run', '--rm', '-e', 'OMPI_ALLOW_RUN_AS_ROOT=1', '-e', 'OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1',
                        '-v', CFD + ':/case', IMAGE, 'bash', '-lc', script], capture_output=True, text=True)
    if p.returncode:
        raise SystemExit(f'openfoam step failed ({p.returncode})\n{(p.stdout + p.stderr)[-2500:]}')
    return p.stdout


def stage(level, mesh):
    env = dict(os.environ, G5_CFD_LEVEL=str(level), G5_CFD_SECTOR='6', G5_CFD_PROCS=PROCS, G5_CFD_THROTTLE='600', G5_CFD_END=str(FIRST_END[level]))
    for args in (['stl', mesh], ['case']):
        subprocess.run([sys.executable, os.path.join(jet.ROOT, 'tools', 'g5', 'cfd_comp.py'), *args], env=env, check=True, stdout=subprocess.DEVNULL)


def reached(case):
    ts = [int(m.group(1)) for m in re.finditer(r'^Time = (\d+)', open(os.path.join(CFD, case, 'log.rhoSimpleFoam'), encoding='utf-8', errors='replace').read(), re.M)]
    return ts[-1] if ts else 0


def level(n, mesh):
    case, t0 = f'g5comp_L{n}_s6', time.time()
    if mesh == 'continue':
        return settle(n, case, t0, max(FIRST_END[n], reached(case)))
    stage(n, mesh)
    solver = f'mkdir -p /case/{case}/solver/bin; [ -x /case/g5comp_L1_s6/solver/bin/rhoSimpleFoamMRFp ] && [ {n} != 1 ] && cp /case/g5comp_L1_s6/solver/bin/rhoSimpleFoamMRFp /case/{case}/solver/bin/; '
    foam(f'cd /case/{case} && {solver} bash Allmesh')
    print(case, 'meshed', round(time.time() - t0), 's', re.findall(r'cells: +\d+|Mesh OK|Failed \d+ mesh checks|\*\*\*.*', open(os.path.join(CFD, case, 'log.checkMesh'), encoding='utf-8').read()), flush=True)
    foam(f'cd /case/{case} && ' + ('bash Asolve fresh' if n == 1 else f'bash Amap /case/g5comp_L{n - 1}_s6'))
    return settle(n, case, t0, FIRST_END[n])


def settle(n, case, t0, end):
    while True:
        t, r = reached(case), R.compressor(os.path.join(CFD, case))
        print(case, 'iteration', t, r, round(time.time() - t0), 's', flush=True)
        if t < end:
            raise SystemExit(f'{case} stopped at {t} before {end}: see log.rhoSimpleFoam')
        if r and r['converged']:
            return dict(r, iterations=t, seconds=round(time.time() - t0))
        if end >= LAST:
            raise SystemExit(f'{case} is not steady after {end} iterations')
        end += STEP
        foam(f'cd /case/{case} && foamDictionary -entry startFrom -set latestTime system/controlDict > /dev/null && foamDictionary -entry endTime -set {end} system/controlDict > /dev/null && '
             f'mpirun --use-hwthread-cpus -np {PROCS} $PWD/solver/bin/rhoSimpleFoamMRFp -parallel >> log.rhoSimpleFoam 2>&1 && reconstructPar -latestTime > log.reconstructPar 2>&1')


if __name__ == '__main__':
    os.makedirs(CFD, exist_ok=True)
    print(json.dumps({n: level(n, sys.argv[1]) for n in [int(x) for x in (sys.argv[2:] or ['1', '2', '3'])]}, indent=1))
