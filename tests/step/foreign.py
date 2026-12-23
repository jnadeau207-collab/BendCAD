import json, os, re, subprocess, sys, tempfile, contextlib
from OCP.STEPControl import STEPControl_Writer, STEPControl_AsIs
from OCP.Interface import Interface_Static
from OCP.BRepPrimAPI import BRepPrimAPI_MakeBox, BRepPrimAPI_MakeTorus, BRepPrimAPI_MakeSphere, BRepPrimAPI_MakeCone, BRepPrimAPI_MakeCylinder
from OCP.BRepAlgoAPI import BRepAlgoAPI_Cut, BRepAlgoAPI_Fuse
from OCP.BRepFilletAPI import BRepFilletAPI_MakeFillet
from OCP.BRepGProp import BRepGProp
from OCP.GProp import GProp_GProps
from OCP.TopExp import TopExp_Explorer
from OCP.TopAbs import TopAbs_EDGE
from OCP.TopoDS import TopoDS
from OCP.gp import gp_Ax2, gp_Pnt, gp_Dir

BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TMP = os.environ.get('KEEP') or tempfile.mkdtemp(prefix='foreign')
rows = []


def ax(x, y, z, a=0, b=0, c=1):
    return gp_Ax2(gp_Pnt(x, y, z), gp_Dir(a, b, c))


def volume(s):
    g = GProp_GProps()
    BRepGProp.VolumeProperties_s(s, g, 1e-9, True)
    return g.Mass()


def rounded(s, r):
    f = BRepFilletAPI_MakeFillet(s)
    x = TopExp_Explorer(s, TopAbs_EDGE)
    while x.More():
        f.Add(r, TopoDS.Edge(x.Current()))
        x.Next()
    return f.Shape()


@contextlib.contextmanager
def quiet():
    sys.stdout.flush()
    keep = os.dup(1)
    null = os.open(os.devnull, os.O_WRONLY)
    os.dup2(null, 1)
    try:
        yield
    finally:
        os.dup2(keep, 1)
        os.close(null)
        os.close(keep)


def write(s, path, unit='MM'):
    with quiet():
        w = STEPControl_Writer()
        Interface_Static.SetCVal_s('write.step.unit', unit)
        w.Transfer(s, STEPControl_AsIs)
        w.Write(path)


def degrees(path):
    t = open(path).read()
    top = max(int(m) for m in re.findall(r'^#(\d+)', t, re.M))
    m = re.search(r'#(\d+) = \( NAMED_UNIT\(\*\) PLANE_ANGLE_UNIT\(\) SI_UNIT\(\$,\.RADIAN\.\) \);', t)
    k = top + 1
    t = t.replace(m[0], f"#{m[1]} = ( CONVERSION_BASED_UNIT('DEGREE',#{k}) NAMED_UNIT(#{k + 2}) PLANE_ANGLE_UNIT() );\n"
                  f"#{k} = PLANE_ANGLE_MEASURE_WITH_UNIT(PLANE_ANGLE_MEASURE(0.0174532925199433),#{k + 1});\n"
                  f"#{k + 1} = ( NAMED_UNIT(*) PLANE_ANGLE_UNIT() SI_UNIT($,.RADIAN.) );\n"
                  f"#{k + 2} = DIMENSIONAL_EXPONENTS(0.,0.,0.,0.,0.,0.,0.);")
    t = re.sub(r"(CONICAL_SURFACE\('',#\d+,[^,]+,)([^)]+)\)", lambda m: m[1] + repr(float(m[2]) * 57.29577951308232) + ')', t)
    open(path, 'w').write(t)


def got(out):
    m = re.search(r'volume=\[(\S+), (\S+)\]', out)
    return (float(m[1]), float(m[2])) if m else None


def row(name, want, out, rel=1e-6):
    v = got(out)
    ok = bool(v) and v[0] - rel * want <= want <= v[1] + rel * want and v[1] - v[0] <= 1e-3 * want
    rows.append({'case': name, 'want': want, 'volume': v, 'ok': ok, **({} if ok else {'said': out[-400:]})})
    print('ok  ' if ok else 'FAIL', name, want, v, '' if ok else out[-300:].replace('\n', ' '), flush=True)
    return ok


def run(*a):
    try:
        return subprocess.run([BIN, *a], capture_output=True, text=True, timeout=120).stdout
    except subprocess.TimeoutExpired:
        return 'timeout after 120 s'


box = BRepPrimAPI_MakeBox(40., 30., 10.).Shape()
hole = BRepAlgoAPI_Cut(box, BRepPrimAPI_MakeCylinder(ax(20, 15, -1), 5., 20.).Shape()).Shape()
sink = BRepAlgoAPI_Cut(hole, BRepPrimAPI_MakeCone(ax(20, 15, 7), 5., 8., 3.).Shape()).Shape()
CASES = {
    'box': box, 'torus': BRepPrimAPI_MakeTorus(20., 5.).Shape(), 'sphere': BRepPrimAPI_MakeSphere(7.).Shape(),
    'cone': BRepPrimAPI_MakeCone(8., 3., 12.).Shape(), 'pointed cone': BRepPrimAPI_MakeCone(8., 0., 12.).Shape(),
    'tilted cylinder': BRepPrimAPI_MakeCylinder(ax(3, 4, 5, 1, 2, 3), 6., 20.).Shape(),
    'plate with hole': hole, 'countersunk plate': sink, 'rounded box': rounded(box, 2.),
    'part cylinder': BRepPrimAPI_MakeCylinder(ax(0, 0, 0), 6., 20., 4.0).Shape(),
    'part torus': BRepPrimAPI_MakeTorus(ax(0, 0, 0), 20., 5., 4.5).Shape(),
    'boss': BRepAlgoAPI_Fuse(box, BRepPrimAPI_MakeCylinder(ax(20, 15, 5), 8., 20.).Shape()).Shape(),
    'domed post': BRepAlgoAPI_Fuse(BRepPrimAPI_MakeCylinder(ax(0, 0, 0), 6., 20.).Shape(), BRepPrimAPI_MakeSphere(gp_Pnt(0, 0, 20), 6.).Shape()).Shape(),
    'slanted cut': BRepAlgoAPI_Cut(BRepPrimAPI_MakeCylinder(ax(0, 0, 0), 6., 20.).Shape(), BRepPrimAPI_MakeBox(ax(-20, -20, 14, 0.4, 0, 1), 60., 60., 40.).Shape()).Shape(),
    'crossed cylinders': BRepAlgoAPI_Fuse(BRepPrimAPI_MakeCylinder(ax(0, 0, -20), 8., 40.).Shape(), BRepPrimAPI_MakeCylinder(ax(-20, 0, 0, 1, 0, 0), 5., 40.).Shape()).Shape(),
}
only = sys.argv[1:]
for name, s in CASES.items():
    if only and name not in only:
        continue
    f = f"{TMP}/{name.replace(' ', '_')}.step"
    write(s, f)
    row(name, volume(s), run('geom', 'step_import', f))
for unit, name, s in (('INCH', 'inch file', sink), ('M', 'metre file', sink), ('CM', 'centimetre file', hole)):
    if only and name not in only:
        continue
    f = f'{TMP}/{unit}.step'
    write(s, f, unit)
    row(name, volume(s), run('geom', 'step_import', f))
if not only or 'degree file' in only:
    f = f'{TMP}/deg.step'
    write(sink, f)
    degrees(f)
    row('degree file', volume(sink), run('geom', 'step_import', f))


def follow(name, x, y, r, z0, z1):
    label = f'{name}: drilled'
    if only and label not in only:
        return
    src, arc, doc = f"{TMP}/{name.replace(' ', '_')}.step", f'{TMP}/a.bcad', f'{TMP}/d.bcd'
    for f in (arc, doc):
        if os.path.exists(f):
            os.remove(f)
    write(CASES[name], src)
    want = volume(BRepAlgoAPI_Cut(CASES[name], BRepPrimAPI_MakeCylinder(ax(x, y, z0), r, z1 - z0).Shape()).Shape())
    said = run('geom', 'step_import', src, arc)
    body = re.search(r'\bB1\|\S*', open(arc).read()) if os.path.exists(arc) else None
    if not body:
        return row(label, want, said)
    run(doc, 'new')
    said = run(doc, 'apply', f'(node 1 (import 1 {body[0]}) (intent create any any any any))')
    if 'committed' not in said:
        return row(label, want, said)
    said = run(doc, 'apply', f'(node 2 (prism {z0} {z1} (region (circle {x} {y} {r}))) (intent create any any any any))', '(node 3 (difference 1 2) (intent remove any any any any))')
    row(label, want, said.split('node 3:')[-1])
    if 'committed' not in said:
        return
    mesh = run(doc, 'tess', '3', f'{TMP}/m.obj')
    ok = bool(re.search(r'nverts|triangles|closed', mesh)) and 'refused' not in mesh
    rows.append({'case': f'{label}: mesh', 'ok': ok, **({} if ok else {'said': mesh[-400:]})})
    print('ok  ' if ok else 'FAIL', f'{label}: mesh', '' if ok else mesh[-300:].replace('\n', ' '), flush=True)


for a in (('box', 10, 10, 3, -1, 11), ('plate with hole', 24, 15, 3, -1, 11), ('countersunk plate', 20, 25, 3, -1, 11), ('rounded box', 20, 15, 4, -1, 11),
          ('torus', 20, 0, 2, -10, 10), ('sphere', 1, 1, 2, -10, 10), ('cone', 2, 0, 2, -1, 15), ('tilted cylinder', 6, 10, 2, -20, 50),
          ('boss', 20, 15, 4, -1, 40), ('crossed cylinders', 1, 0, 2, -30, 30), ('part cylinder', -2, 0, 1, -1, 30)):
    follow(*a)
print(sum(r['ok'] for r in rows), '/', len(rows))
if not only:
    json.dump({'binary': os.path.basename(os.path.realpath(BIN)), 'passed': sum(r['ok'] for r in rows), 'total': len(rows), 'cases': rows},
              open(f'{ROOT}/docs/receipts/step/foreign.json', 'w', newline='\n'), indent=1)
sys.exit(any(not r['ok'] for r in rows))
