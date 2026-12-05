import json
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
DEF = re.compile(r'^def ([A-Za-z0-9_]+)\(', re.M)
IMP = re.compile(r'^import (\S+) as ([A-Za-z0-9_]+)', re.M)
CALL = re.compile(r'(?<![A-Za-z0-9_.])((?:[A-Za-z0-9_]+\.)?[a-z_][A-Za-z0-9_]*)\(')
COMB = re.compile(r'Bool\.(pick|and|or)\(')


def modules(src):
    out = {}
    for d, _, fs in os.walk(src):
        for f in fs:
            if f.endswith('.bend'):
                p = os.path.normpath(os.path.join(d, f))
                out[p] = open(p, encoding='utf-8').read()
    return out


def defs_of(text):
    ms = list(DEF.finditer(text))
    return {m.group(1): (m.start(), ms[i + 1].start() if i + 1 < len(ms) else len(text)) for i, m in enumerate(ms)}


def resolve(path, text):
    al = {}
    for m in IMP.finditer(text):
        tgt = m.group(1)
        if tgt.endswith('.bend'):
            al[m.group(2)] = os.path.normpath(os.path.join(os.path.dirname(path), tgt))
    return al


def graph(mods):
    nodes, edges = {}, {}
    for p, t in mods.items():
        al = resolve(p, t)
        for name, (a, b) in defs_of(t).items():
            body = t[a:b]
            key = (p, name)
            nodes[key] = body
            outs = set()
            for c in CALL.findall(body[body.index(':') + 1:] if ':' in body else body):
                if '.' in c:
                    mod, fn = c.split('.', 1)
                    if mod in al:
                        outs.add((al[mod], fn))
                else:
                    outs.add((p, c))
            edges[key] = outs
    return nodes, edges


def costly(nodes, edges):
    hot = {k for k, outs in edges.items() if k in outs}
    changed = True
    while changed:
        changed = False
        for k, outs in edges.items():
            if k not in hot and any(o in hot for o in outs):
                hot.add(k)
                changed = True
    return hot


def args_of(text, i):
    depth, ang, cur, out, j = 0, 0, '', [], i
    in_str = False
    while j < len(text):
        ch = text[j]
        if in_str:
            cur += ch
            if ch == '\\' and j + 1 < len(text):
                j += 1
                cur += text[j]
            elif ch == '"':
                in_str = False
            j += 1
            continue
        if ch == '"':
            in_str = True
            cur += ch
            j += 1
            continue
        if ch == '#':
            while j < len(text) and text[j] != '\n':
                j += 1
            continue
        if ch == '<' and j + 1 < len(text) and text[j + 1] == '>':
            cur += '<>'
            j += 2
            continue
        if ch == '-' and j + 1 < len(text) and text[j + 1] == '>':
            cur += '->'
            j += 2
            continue
        if ch in '([{':
            depth += 1
        elif ch in ')]}':
            if depth == 0:
                out.append(cur)
                return out, j
            depth -= 1
        elif ch == '<':
            ang += 1
        elif ch == '>' and ang > 0:
            ang -= 1
        if ch == ',' and depth == 0 and ang == 0:
            out.append(cur)
            cur = ''
        else:
            cur += ch
        j += 1
    return out, j


def arm_cost(arm, p, al, hot):
    for c in CALL.findall(arm):
        if '.' in c:
            mod, fn = c.split('.', 1)
            if mod in al and (al[mod], fn) in hot:
                return c
        elif (p, c) in hot:
            return c
    return None


def owner(t, i):
    ds = [m for m in DEF.finditer(t, 0, i + 1)]
    return ds[-1].group(1) if ds else ''


def scan(mods, hot, only):
    rows = []
    for p, t in mods.items():
        if only and not any(o in p.replace('\\', '/') for o in only):
            continue
        al = resolve(p, t)
        for m in COMB.finditer(t):
            args, _ = args_of(t, m.end())
            kind = m.group(1)
            arms = args[2:4] if kind == 'pick' else args[1:2]
            me = owner(t, m.start())
            hit_call = None
            hit_rec = False
            for a in arms:
                c = arm_cost(a, p, al, hot)
                if c:
                    rec = re.search(r'(?<![A-Za-z0-9_.])' + re.escape(me) + r'\(', a) is not None
                    if rec:
                        hit_rec = True
                        hit_call = me
                        break
                    if hit_call is None:
                        hit_call = c
            if hit_call is not None:
                line = t.count('\n', 0, m.start()) + 1
                rows.append(dict(file=os.path.relpath(p, ROOT).replace('\\', '/'), line=line, comb=kind, callee=hit_call, self=hit_rec))
    return rows


def main():
    only = []
    max_rec = None
    max_total = None
    quiet = False
    it = iter(sys.argv[1:])
    for a in it:
        if a == '--max-rec':
            max_rec = int(next(it))
        elif a == '--max-total':
            max_total = int(next(it))
        elif a == '--quiet':
            quiet = True
        else:
            only.append(a)
    mods = modules(os.path.join(ROOT, 'src'))
    nodes, edges = graph(mods)
    hot = costly(nodes, edges)
    rows = scan(mods, hot, only)
    n_tot = len(rows)
    n_rec = sum(r['self'] for r in rows)
    if not quiet:
        for r in sorted(rows, key=lambda r: not r['self']):
            print('%s:%d Bool.%s arm %s %s' % (r['file'], r['line'], r['comb'], 'recurses into' if r['self'] else 'calls looping', r['callee']))
    print('%d strict combinators with a looping arm, %d of them recursing' % (n_tot, n_rec))
    json.dump(rows, open(os.environ.get('STRICT_LINT_OUT', os.devnull), 'w'), indent=1)
    bad = False
    if max_rec is not None and n_rec > max_rec:
        print('FAIL: recursive strict combinators %d > --max-rec %d' % (n_rec, max_rec), file=sys.stderr)
        bad = True
    if max_total is not None and n_tot > max_total:
        print('FAIL: total strict combinators %d > --max-total %d' % (n_tot, max_total), file=sys.stderr)
        bad = True
    if bad:
        sys.exit(1)


if __name__ == '__main__':
    main()
