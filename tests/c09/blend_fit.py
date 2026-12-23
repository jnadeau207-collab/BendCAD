import hashlib
import json
import math
import os
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

BIN = os.environ.get("BENDCAD_BIN", "/home/jesse/bc/bendcad")
HERE = os.path.dirname(os.path.abspath(__file__))
NEW = "(intent create any 0 1 0)"
CUT = "(intent remove any any 1 any)"
TOP = "(edge 1 n1.c0.top n1.c0.wall.0.0)"


def run(path, *args):
    p = subprocess.run([BIN, path, *args], capture_output=True, text=True, timeout=60)
    return p.stdout + p.stderr


def volume(path, node):
    m = re.search(r"volume=\[(\S+), (\S+)\]", run(path, "measure", str(node)))
    return [float(m[1]), float(m[2])] if m else None


def journey(name, base, op, want, vol=None, fix=None):
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "d.bcd")
        run(path, "new")
        first = run(path, "apply", *base)
        before = open(path).read()
        out = run(path, "apply", f"(node 9 {op} {CUT})")
        after = open(path).read()
        done = re.search(r"^committed", out, re.M) is not None
        why = re.search(r"why: ([^|\n]*)", out)
        got = {"name": name, "op": op, "want": want, "committed": done, "why": why[1].strip() if why else "", "fix": (re.search(r"fix: ([^\n]*)", out) or [None, ""])[1]}
        ok = re.search(r"^committed", first, re.M) is not None
        if want == "refused":
            ok = ok and not done and "blend-wider-than-face" in got["why"] and before == after
            if fix is not None:
                m = re.search(r"at most ([0-9.e+-]+)", got["fix"])
                got["limit"] = float(m[1]) if m else None
                ok = ok and m is not None and abs(got["limit"] - fix) < 1e-6
                retry = re.sub(r"(\(edge [^)]*\)|\(circle [^)]*\)) [0-9.]+( [0-9.]+)?\)$", lambda k: f"{k[1]} {got['limit'] * 0.999:.9f})", op)
                got["retry"] = re.search(r"^committed", run(path, "apply", f"(node 9 {retry} {CUT})"), re.M) is not None
                ok = ok and got["retry"]
        else:
            got["volume"] = volume(path, 9)
            ok = ok and done and got["volume"] is not None and got["volume"][0] - 1e-6 <= vol <= got["volume"][1] + 1e-6
            got["expected_volume"] = vol
        got["ok"] = ok
        return got


def edits():
    rows = []
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "d.bcd")
        run(path, "new")
        steps = [
            ("tag, rename and expression commit", ["(param W 40)", f"(node 1 (box W (/ W 2) 10) {NEW})", f"(node 2 (cylinder 3 5) {NEW})", "(tag 1 name Base%20plate)", "(tag 2 name Pin)", "(tag 2 color ff8800)"], True, ["(tag 1 name Base%20plate)", "(tag 2 color ff8800)"], []),
            ("a second tag replaces the first", ["(tag 1 name Plate)"], True, ["(tag 1 name Plate)"], ["Base%20plate"]),
            ("renaming a parameter keeps every use", ["(rename-param W Width)"], True, ["(box Width (/ Width 2) 10)", " Width 40 "], ["(box W "]),
            ("a tag on a missing node is refused", ["(tag 77 name x)"], False, [], ["(tag 77"]),
            ("a used parameter cannot be deleted", ["(delete-param Width)"], False, [" Width 40 "], []),
            ("renaming onto an existing name is refused", ["(param H 3)", "(rename-param H Width)"], False, [], [" H 3 "]),
            ("deleting a node drops its tags", ["(delete 2)"], True, [], ["(tag 2 "]),
            ("delete-tag removes one tag", ["(delete-tag 1 name)"], True, [], ["(tag 1 name"]),
            ("an unused parameter is deleted", ["(param Spare 3)", "(delete-param Spare)"], True, [], ["Spare"]),
        ]
        for name, es, commit, has, lacks in steps:
            before = open(path).read()
            out = run(path, "apply", *es)
            show = run(path, "show")
            done = re.search(r"^committed", out, re.M) is not None
            ok = done == commit and all(h in show for h in has) and not any(l in show for l in lacks) and (commit or open(path).read() == before)
            rows.append({"name": name, "edits": es, "committed": done, "ok": ok, "out": "" if ok else out[-500:] + show[-500:]})
        copy = os.path.join(tmp, "e.bcd")
        open(copy, "w").write(open(path).read())
        rows.append({"name": "a saved design reopens identically", "ok": run(copy, "show") == run(path, "show")})
    return rows


def zones():
    rows = []
    face = {"cell": "(face 1 0 top)", "name": "(face 1 n1.c0.top)"}
    ops = {
        "through hole": "(holes 1 {f} through (hole 8 8 R))",
        "blind hole": "(holes 1 {f} 4 (hole 8 8 R))",
        "through pocket": "(pocket 1 {f} through (region (circle 8 8 R)))",
        "blind pocket": "(pocket 1 {f} 4 (region (circle 8 8 R)))",
        "pad": "(pad 1 {f} 4 (region (circle 8 8 R)))",
    }
    area = {"through hole": (-10, 2 * 3.0 * 10 - 2 * 9), "blind hole": (-4, 2 * 3.0 * 4), "through pocket": (-10, 2 * 3.0 * 10 - 2 * 9), "blind pocket": (-4, 2 * 3.0 * 4), "pad": (4, 2 * 3.0 * 4)}
    for what, op in ops.items():
        for form, f in face.items():
            with tempfile.TemporaryDirectory() as tmp:
                path = os.path.join(tmp, "d.bcd")
                run(path, "new")
                out = run(path, "apply", "(param R 3 2.9 3.1)", f"(node 1 (box 40 30 10) {NEW})", f"(node 9 {op.format(f=f)} (intent {'add' if what == 'pad' else 'remove'} any any 1 any))")
                z = run(path, "zone", "9")
                v = re.search(r"volume=\[(\S+), (\S+)\]", z)
                h, a = area[what]
                lo, hi = sorted(12000 + h * math.pi * r * r for r in (2.9, 3.1))
                got = [float(v[1]), float(v[2])] if v else None
                ok = re.search(r"^committed", out, re.M) is not None and got is not None and got[0] <= lo + 1e-9 and got[1] >= hi - 1e-9 and got[1] - got[0] < 1.05 * (hi - lo) + 1e-6
                rows.append({"name": f"zone of a {what} on the top face by {form}", "zone_volume": got, "exact": [lo, hi], "ok": ok, "out": "" if ok else z.strip()[:300]})
    return rows


BOX = [f"(node 1 (box 40 30 25) {NEW})"]
THIN = [f"(node 1 (box 40 30 1) {NEW})"]
RING = [f"(node 1 (cylinder 10 4) {NEW})"]
Q = 1 - math.pi / 4
CASES = [
    ("a 55 mm fillet on a 25 mm wall is refused", BOX, f"(fillet 1 {TOP} 55)", "refused", None, 25),
    ("a 2 mm fillet on a 1 mm plate is refused", THIN, f"(fillet 1 {TOP} 2)", "refused", None, 1),
    ("a 2 mm chamfer on a 1 mm plate is refused", THIN, f"(chamfer 1 {TOP} 2)", "refused", None, 1),
    ("a variable fillet is judged by its larger end", BOX, f"(fillet 1 {TOP} 5 40)", "refused", None, None),
    ("a rim fillet taller than its cylinder is refused", RING, "(fillet 1 (edge 1 n1.c0.top n1.c0.wall.0.0) 6)", "refused", None, 4),
    ("a full round that ends exactly on the far edge commits", BOX, f"(fillet 1 {TOP} 25)", "committed", 30000 - 625 * Q * 40),
    ("an ordinary fillet commits with its exact volume", BOX, f"(fillet 1 {TOP} 3)", "committed", 30000 - 9 * Q * 40),
    ("an ordinary chamfer commits with its exact volume", BOX, f"(chamfer 1 {TOP} 3)", "committed", 30000 - 4.5 * 40),
]


def main():
    with ThreadPoolExecutor(6) as ex:
        fits = list(ex.map(lambda c: journey(*c), CASES))
    rows = fits + edits() + zones()
    for r in rows:
        print("PASS" if r["ok"] else "FAIL", r["name"], "" if r["ok"] else json.dumps(r))
    real = os.path.realpath(BIN)
    rep = {"binary": real, "sha256": hashlib.sha256(open(real, "rb").read()).hexdigest(), "passed": sum(r["ok"] for r in rows), "total": len(rows), "rows": rows}
    json.dump(rep, open(os.path.join(HERE, "blend-fit-report.json"), "w"), indent=1)
    print(f"{rep['passed']}/{rep['total']} pass")
    return 0 if rep["passed"] == rep["total"] else 1


sys.exit(main())
