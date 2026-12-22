import collections
import json
import math
import os
import sys

import numpy as np
from scipy.spatial import cKDTree
from OCP.Bnd import Bnd_Box
from OCP.BRep import BRep_Builder, BRep_Tool
from OCP.BRepAdaptor import BRepAdaptor_Curve, BRepAdaptor_Surface
from OCP.BRepMesh import BRepMesh_IncrementalMesh
from OCP.TopLoc import TopLoc_Location
from OCP.BRepBndLib import BRepBndLib
from OCP.BRepCheck import BRepCheck_Analyzer
from OCP.BRepClass import BRepClass_FaceClassifier
from OCP.BRepLProp import BRepLProp_SLProps
from OCP.GCPnts import GCPnts_AbscissaPoint
from OCP.GeomAbs import GeomAbs_BezierSurface, GeomAbs_BSplineSurface, GeomAbs_Plane
from OCP.gp import gp_Pnt, gp_Pnt2d, gp_Vec
from OCP.STEPControl import STEPControl_Reader
from OCP.TopAbs import TopAbs_EDGE, TopAbs_FACE, TopAbs_IN, TopAbs_REVERSED
from OCP.TopExp import TopExp_Explorer
from OCP.TopoDS import TopoDS, TopoDS_Compound

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
REC = os.path.join(ROOT, 'docs', 'receipts', 'g5')
BINS = (5, 10, 15, 20, 30, 60, 180)
PARTS = {'impeller': dict(process='5-axis milled', ball_radius_mm=1.0, why='radius of the 2.0 mm ball-end mill', r_max=35.55),
         'turbine': dict(process='5-axis milled from AMS 5663 bar', ball_radius_mm=0.5, why='radius of the 1.0 mm tapered ball-end mill that finishes the blade roots, jet.TUR_ROOT_MIN; the design radius jet.TUR_ROOT_R is 10 percent larger', r_max=32.0)}
STOCK_MM, EDGE_DEG, IDLE = 0.02, 5.0, 60
as_face = getattr(TopoDS, 'Face_s', None) or TopoDS.Face
as_edge = getattr(TopoDS, 'Edge_s', None) or TopoDS.Edge


def load(path):
    r = STEPControl_Reader()
    r.ReadFile(path)
    r.TransferRoots()
    return r.OneShape()


def walk(shape, kind):
    x = TopExp_Explorer(shape, kind)
    while x.More():
        yield x.Current()
        x.Next()


def face_kind(face):
    a = BRepAdaptor_Surface(face, False)
    if a.GetType() in (GeomAbs_BSplineSurface, GeomAbs_BezierSurface):
        return 'blade'
    if a.GetType() == GeomAbs_Plane and abs(a.Plane().Axis().Direction().Z()) < 0.999:
        return 'cap'
    return 'hub'


def normal(face, edge, t):
    p = BRep_Tool.CurveOnSurface_s(edge, face, 0.0, 0.0).Value(t)
    q, u, v = gp_Pnt(), gp_Vec(), gp_Vec()
    BRepAdaptor_Surface(face, False).D1(p.X(), p.Y(), q, u, v)
    n = u.Crossed(v)
    if n.Magnitude() < 1e-14:
        return None, q
    n.Normalize()
    if face.Orientation() == TopAbs_REVERSED:
        n.Reverse()
    return n, q


def inward(face, edge, t, n):
    p, d = gp_Pnt(), gp_Vec()
    BRepAdaptor_Curve(edge).D1(t, p, d)
    if edge.Orientation() == TopAbs_REVERSED:
        d.Reverse()
    return n.Crossed(d)


def bisector(a, b):
    v = np.array([a.X() + b.X(), a.Y() + b.Y(), a.Z() + b.Z()])
    return v / np.linalg.norm(v)


def internal_creases(shape):
    pairs = collections.defaultdict(list)
    for fc in walk(shape, TopAbs_FACE):
        face = as_face(fc)
        kind = face_kind(face)
        for ed in walk(face, TopAbs_EDGE):
            edge = as_edge(ed)
            c = BRepAdaptor_Curve(edge)
            q = c.Value(0.5 * (c.FirstParameter() + c.LastParameter()))
            pairs[(round(q.X(), 5), round(q.Y(), 5), round(q.Z(), 5))].append((edge, face, kind))
    out, unread = [], 0
    for uses in pairs.values():
        kinds = sorted(k for *_, k in uses)
        if kinds == ['hub', 'hub']:
            continue
        if len(uses) != 2:
            unread += 1
            continue
        (e1, f1, _), (e2, f2, _) = uses
        c = BRepAdaptor_Curve(e1)
        t = 0.5 * (c.FirstParameter() + c.LastParameter())
        n1, q = normal(f1, e1, t)
        n2, _ = normal(f2, e2, t)
        if n1 is None or n2 is None:
            unread += 1
            continue
        if inward(f1, e1, t, n1).Dot(n2) <= 0.0:
            continue
        out.append(dict(kinds='-'.join(kinds), deg=math.degrees(n1.Angle(n2)), mm=GCPnts_AbscissaPoint.Length_s(c),
                        at=(q.X(), q.Y(), q.Z()), out=bisector(n1, n2)))
    return out, unread


def concave_radii(shape, r_max, n=4):
    out = []
    for fc in walk(shape, TopAbs_FACE):
        face = as_face(fc)
        if face_kind(face) != 'blade':
            continue
        a = BRepAdaptor_Surface(face)
        sign = -1.0 if face.Orientation() == TopAbs_REVERSED else 1.0
        u0, u1, v0, v1 = a.FirstUParameter(), a.LastUParameter(), a.FirstVParameter(), a.LastVParameter()
        for i in range(n):
            for j in range(n):
                u, v = u0 + (u1 - u0) * (i + 0.5) / n, v0 + (v1 - v0) * (j + 0.5) / n
                if BRepClass_FaceClassifier(face, gp_Pnt2d(u, v), 1e-7).State() != TopAbs_IN:
                    continue
                p = BRepLProp_SLProps(a, u, v, 2, 1e-9)
                if not p.IsCurvatureDefined():
                    continue
                q = p.Value()
                k = max(sign * p.MaxCurvature(), sign * p.MinCurvature())
                if k > 1e-6 and math.hypot(q.X(), q.Y()) < r_max:
                    m = p.Normal()
                    out.append((1.0 / k, math.hypot(q.X(), q.Y()), q.Z(), (q.X(), q.Y(), q.Z()), (sign * m.X(), sign * m.Y(), sign * m.Z())))
    return sorted(out, key=lambda x: x[0])


def surface_points(shape, near, reach, step):
    tree, clouds, close = cKDTree(near), [], []
    group, build = TopoDS_Compound(), BRep_Builder()
    build.MakeCompound(group)
    for fc in walk(shape, TopAbs_FACE):
        box = Bnd_Box()
        (getattr(BRepBndLib, 'Add_s', None) or BRepBndLib.Add)(as_face(fc), box)
        lo, hi = ((q.X(), q.Y(), q.Z()) for q in (box.CornerMin(), box.CornerMax()))
        if np.any(np.all((near >= np.array(lo) - reach - step) & (near <= np.array(hi) + reach + step), axis=1)):
            close.append(fc)
            build.Add(group, fc)
    BRepMesh_IncrementalMesh(group, 0.004, False, 0.15, True)
    for fc in close:
        face, loc = as_face(fc), TopLoc_Location()
        mesh = (getattr(BRep_Tool, 'Triangulation_s', None) or BRep_Tool.Triangulation)(face, loc)
        if mesh is None:
            raise SystemExit('a face next to a blade root could not be meshed')
        tr = loc.Transformation()
        pts = np.array([[q.X(), q.Y(), q.Z()] for q in (mesh.Node(i).Transformed(tr) for i in range(1, mesh.NbNodes() + 1))])
        tri = np.array([[mesh.Triangle(i).Value(k) - 1 for k in (1, 2, 3)] for i in range(1, mesh.NbTriangles() + 1)])
        t = pts[tri]
        while len(t):
            side = np.linalg.norm(t - np.roll(t, -1, axis=1), axis=2)
            size = side.max(axis=1)
            t, size, side = (a[tree.query(t.mean(axis=1))[0] <= reach + size] for a in (t, size, side))
            fine = size <= step
            clouds.append(t[fine].reshape(-1, 3))
            clouds.append(t[fine].mean(axis=1))
            t, side = t[~fine], side[~fine]
            k = side.argmax(axis=1)
            n = np.arange(len(t))
            a, b, c = t[n, k], t[n, (k + 1) % 3], t[n, (k + 2) % 3]
            m = 0.5 * (a + b)
            t = np.concatenate([np.stack([a, m, c], 1), np.stack([m, b, c], 1)]) if len(t) else t
    return np.unique(np.round(np.concatenate(clouds), 6), axis=0)


def ball_stock(shape, spots, r):
    p, n = np.array([s[0] for s in spots]), np.array([s[1] for s in spots])
    tree = cKDTree(surface_points(shape, p, 2.5 * r, 0.1 * r))
    best = np.full(len(p), np.inf)
    for lift in (1.0, 1.2, 1.5):
        live, c = np.arange(len(p)), p + lift * r * n
        idle, low = np.zeros(len(p), int), np.full(len(p), np.inf)
        for _ in range(400):
            q = c[live]
            d, k = tree.query(q, distance_upper_bound=r, workers=-1)
            hit = np.isfinite(d)
            gap = np.where(hit, r - np.where(hit, d, 0.0), 0.0)
            q[hit] += (gap[hit] / d[hit])[:, None] * (q[hit] - tree.data[k[hit]])
            pull = p[live] - q
            ln = np.linalg.norm(pull, axis=1)
            free = gap < 1e-4
            c[live] = q + (free * np.clip(ln - r, 0.0, 0.01))[:, None] * pull / ln[:, None]
            gain = free & (ln - r < low[live] - 1e-6)
            low[live] = np.where(free, np.minimum(low[live], ln - r), low[live])
            idle[live] = np.where(gain, 0, idle[live] + 1)
            live = live[(idle[live] < IDLE) & (low[live] > 0.0)]
            if not len(live):
                break
        best = np.minimum(best, low)
    return np.clip(best, 0.0, None)


def measure(name, path):
    spec, shape = PARTS[name], load(path)
    valid = BRepCheck_Analyzer(shape).IsValid()
    edges, unread = internal_creases(shape)
    hist, lo = {}, 0
    for hi in BINS:
        hist[f'{lo}-{hi} deg'] = round(sum(e['mm'] for e in edges if lo < e['deg'] <= hi), 3)
        lo = hi
    rad = concave_radii(shape, spec['r_max'])
    row = dict(part=name, process=spec['process'], step=os.path.basename(path), valid_solid=valid, internal_edges=len(edges),
               internal_edge_length_mm=round(sum(e['mm'] for e in edges), 2), unread_edges=unread, crease_length_mm=hist, concave_radius_samples=len(rad))
    cut = spec['ball_radius_mm']
    row.update(max_crease_deg=round(max((e['deg'] for e in edges), default=0.0), 1))
    spots = [(e['at'], e['out'], 'edge', e) for e in edges if e['deg'] > EDGE_DEG] + [(x[3], x[4], 'surface', None) for x in rad if x[0] < cut]
    stock = ball_stock(shape, spots, cut) if spots else np.zeros(1)
    order = np.argsort(-stock)[:8]
    left = [(s, e) for s, (_, _, _, e) in zip(stock, spots) if e]
    row.update(ball_radius_mm=cut, ball_why=spec['why'], spots_checked=len(spots), max_stock_left_mm=round(float(stock.max()), 4),
               stock_percentiles_mm={str(q): round(float(np.percentile(stock, q)), 4) for q in (50, 90, 99)},
               edge_length_over_limit_mm=round(sum(e['mm'] for s, e in left if s > STOCK_MM), 4), spots_over_limit=int((stock > STOCK_MM).sum()),
               worst=[dict(stock_mm=round(float(stock[k]), 4), kind=spots[k][2], r=round(math.hypot(*spots[k][0][:2]), 2), z=round(spots[k][0][2], 2)) for k in order] if spots else [],
               ok=valid and not unread and bool(stock.max() <= STOCK_MM))
    return row


if __name__ == '__main__':
    rows = [measure(*a.split('=', 1)) for a in sys.argv[2:]]
    rep = dict(source='tools/g5/blends.py: OpenCascade reading of the exported STEP. An internal edge is a blade edge whose two faces open toward each other; its crease is the angle between their outward normals. '
                      'Every internal edge creased more than edge_check_deg and every freeform sample curved tighter than the ball is probed with a ball of ball_radius_mm, pushed out of the solid until it touches: '
                      'the stock left is the distance from the spot to that ball, 0.414 r for a square corner. The solid is sampled at 10 percent of the ball radius around each spot',
               edge_check_deg=EDGE_DEG,
               stock_limit_mm=STOCK_MM, ok=all(r['ok'] for r in rows), parts=rows)
    json.dump(rep, open(sys.argv[1], 'w', encoding='utf-8', newline='\n'), indent=1)
    for r in rows:
        print(json.dumps(r))
