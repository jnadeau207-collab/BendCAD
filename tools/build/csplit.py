import re
import sys

src, outdir, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
lines = open(src).read().split('\n')


def find(mark, start=0):
    for i in range(start, len(lines)):
        if lines[i] == mark:
            return i
    raise SystemExit('missing ' + mark)


g0 = find('// Globals')
t0 = find('// Tables', g0)
sp0 = find('// Spins', t0)
w0 = find('// Work', sp0)
s0 = find('// Segments', w0)
m0 = find('// Monk', s0)

proto_re = re.compile(r'^static ([^=;{]*?\b([A-Za-z_][A-Za-z0-9_]*)\s*\([^;{]*\));$')
tail_txt = '\n'.join(lines[m0:])
late = set()
for l in lines[:s0]:
    m = proto_re.match(l)
    if m and re.search(r'\b' + m.group(2) + r'\s*\([^;]*\)\s*\{', tail_txt):
        late.add(m.group(2))


def unstatic(ls):
    out = []
    for l in ls:
        m = proto_re.match(l)
        if m and m.group(2) in late:
            l = l[len('static '):]
        out.append(l)
    return out


def unstatic_defs(ls):
    out = []
    for l in ls:
        if l.startswith('static '):
            for nm in late:
                if re.match(r'^static [^=;(]*\b' + nm + r'\s*\(', l):
                    l = l[len('static '):]
                    break
        out.append(l)
    return out


late.discard('__attribute__')
lines = unstatic(lines[:s0]) + lines[s0:m0] + unstatic_defs(lines[m0:])

glob_re = re.compile(r'^static ((?!const)[^(=;]*?)(\s*=\s*[^;]*)?;$')
constv_re = re.compile(r'^CONSTV\s+([A-Za-z_][A-Za-z0-9_*\s]*?)\s+([A-Za-z_][A-Za-z0-9_]*)\[\]\s*=')
rt_fn_re = re.compile(r'^(FAR|OUTLINE)\s+([^{;]+?)\s*\{$')


def globals_as(kind):
    out = []
    skip_dev = False
    for l in lines[g0:t0]:
        if l == '/* BEND_DEV_SRC_BEGIN */':
            if kind == 'ext':
                skip_dev = True
                continue
        if skip_dev:
            if l == '/* BEND_DEV_SRC_END */':
                skip_dev = False
            continue
        m = glob_re.match(l)
        if m and 'CONSTV' not in l:
            out.append(l[len('static '):] if kind == 'def' else 'extern ' + m.group(1) + ';')
        else:
            out.append(l)
    return out


def fix_common(ls):
    out = [
        '#ifdef _WIN32',
        '#define BEND_VIS',
        '#else',
        '#define BEND_VIS __attribute__((visibility("hidden")))',
        '#endif',
    ]
    for l in ls:
        if l.startswith('#define WL_FN      static '):
            l = l.replace('static ', 'BEND_VIS ', 1)
        elif l.startswith('#define WL_FN      FAR '):
            l = l.replace('FAR ', '__attribute__((noinline)) BEND_VIS ', 1)
        out.append(l)
    return out


def tables_rt_as(ls, kind):
    """Share CONSTV arrays and FAR/OUTLINE runtime helpers (define once in tu0, extern in tu1..)."""
    out = []
    i = 0
    L = len(ls)
    while i < L:
        l = ls[i]
        mc = constv_re.match(l)
        if mc:
            if kind == 'def':
                out.append('BEND_VIS const ' + l[len('CONSTV '):])
            else:
                out.append(f'extern const {mc.group(1)} {mc.group(2)}[];')
            i += 1
            continue
        mf = rt_fn_re.match(l)
        if mf:
            sig = mf.group(2)
            if kind == 'def':
                out.append(f'__attribute__((noinline)) BEND_VIS {sig} {{')
                i += 1
            else:
                out.append(f'extern __attribute__((noinline)) BEND_VIS {sig};')
                # Skip function body until matching top-level '}'
                depth = l.count('{') - l.count('}')
                i += 1
                while i < L and depth > 0:
                    depth += ls[i].count('{') - ls[i].count('}')
                    i += 1
            continue
        out.append(l)
        i += 1
    return out


# Parse // Spins section: STAT_IMG, forward decls, INLINE spins, and shared DFAR/FAR spins
sp_pieces = '\n'.join(lines[sp0:w0]).split('\n\n')
spin_call_re = re.compile(r'\bspin_([A-Za-z0-9_]+)\b')
spin_def_re = re.compile(r'^(#if !DEVICE\n)?(INLINE|FAR|DFAR)\s+([^\n{]*\bspin_([A-Za-z0-9_]+)\([^{]*)\{', re.S)
spin_decl_re = re.compile(r'^(FAR|DFAR)\s+(Term\s+spin_([A-Za-z0-9_]+)\([^;]*;)$')
inl_decl_re = re.compile(r'^INLINE\s+(Term\s+spin_([A-Za-z0-9_]+)\([^;]*;)$')

stat_def_lines = []
stat_ext_lines = []
shared_decls = []
inl_decls = {}
inl_defs = {}
inl_deps = {}
shared_spin_defs = []

for j, p in enumerate(sp_pieces):
    if p.startswith('// Spins'):
        continue
    if p.startswith('CONSTV u64 STAT_IMG[]'):
        stat_def_lines.append('BEND_VIS const ' + p[len('CONSTV '):])
        stat_ext_lines.append('extern const u64 STAT_IMG[];')
        continue
    md = spin_def_re.match(p)
    if md:
        guard, qual, sig, nm = md.group(1) or '', md.group(2), md.group(3), md.group(4)
        if qual == 'INLINE':
            inl_defs[nm] = p
            inl_deps[nm] = set(spin_call_re.findall(p)) - {nm}
        else:
            attr = '__attribute__((noinline)) BEND_VIS ' if qual == 'FAR' else 'BEND_VIS '
            body_p = guard + attr + p[len(guard) + len(qual) + 1:]
            shared_spin_defs.append((nm, body_p))
        continue
    # Forward declarations block (or mixed lines)
    ls = p.split('\n')
    i = 0
    while i < len(ls):
        l = ls[i]
        if l == '#if !DEVICE' and i + 2 < len(ls) and ls[i + 2] == '#endif':
            inner = ls[i + 1]
            ms = spin_decl_re.match(inner)
            mi = inl_decl_re.match(inner)
            if ms:
                attr = 'extern __attribute__((noinline)) BEND_VIS ' if ms.group(1) == 'FAR' else 'extern BEND_VIS '
                shared_decls.append('#if !DEVICE\n' + attr + ms.group(2) + '\n#endif')
            elif mi:
                inl_decls[mi.group(2)] = '#if !DEVICE\n' + inner + '\n#endif'
            else:
                shared_decls.append('\n'.join(ls[i:i + 3]))
            i += 3
            continue
        ms = spin_decl_re.match(l)
        mi = inl_decl_re.match(l)
        if ms:
            attr = 'extern __attribute__((noinline)) BEND_VIS ' if ms.group(1) == 'FAR' else 'extern BEND_VIS '
            shared_decls.append(attr + ms.group(2))
        elif mi:
            inl_decls[mi.group(2)] = l
        elif l.strip():
            shared_decls.append(l)
        i += 1


def inline_spins_for(text):
    need = set(spin_call_re.findall(text)) & set(inl_defs.keys())
    stack = list(need)
    while stack:
        x = stack.pop()
        for d in inl_deps.get(x, ()):
            if d in inl_defs and d not in need:
                need.add(d)
                stack.append(d)
    ordered = [nm for nm in inl_defs if nm in need]
    decls = [inl_decls[nm] for nm in ordered if nm in inl_decls]
    defs = [inl_defs[nm] for nm in ordered]
    return decls + [''] + defs


# Partition WL_CASE segments and DFAR/FAR shared spin defs evenly across n TUs via LPT
body = '\n'.join(lines[s0:m0])
pieces = body.split('\n\n')
seg_ix = [i for i, p in enumerate(pieces)
          if re.match(r'^(#if !DEVICE\n)?  WL_CASE\(FID_', p)
          and 'WL_CASE(FID_ENTER)' not in p and 'WL_CASE(FID_EXIT)' not in p]
tu_segs = [[] for _ in range(n)]
tu_spins = [[] for _ in range(n)]
tu_load = [0] * n

items = [('seg', i, pieces[i].count('\n') + 1) for i in seg_ix] + \
        [('spin', j, shared_spin_defs[j][1].count('\n') + 1) for j in range(len(shared_spin_defs))]
items.sort(key=lambda x: (-x[2], x[0], x[1]))
for kind, idx, sz in items:
    g = min(range(n), key=lambda k: (tu_load[k], k))
    if kind == 'seg':
        tu_segs[g].append(idx)
    else:
        tu_spins[g].append(idx)
    tu_load[g] += sz

for g in range(n):
    tu_segs[g].sort()
    tu_spins[g].sort()

moved_segs = set(i for grp in tu_segs[1:] for i in grp)

pre_def = fix_common(lines[:g0] + globals_as('def') + tables_rt_as(lines[t0:sp0], 'def'))
pre_ext = fix_common(lines[:g0] + globals_as('ext') + tables_rt_as(lines[t0:sp0], 'ext'))

work_def = [l.replace('static const WlFn wl_tab[]', 'BEND_VIS const WlFn wl_tab[]') for l in lines[w0:s0]]
work_ext = [('extern const WlFn wl_tab[];' if l.startswith('static const WlFn wl_tab[]') else l) for l in lines[w0:s0]]

# Emit tu0.c
tu0_seg_chunk = '\n\n'.join(p for i, p in enumerate(pieces) if i not in moved_segs)
tu0_spin_chunk = '\n\n'.join(shared_spin_defs[j][1] for j in tu_spins[0])
tu0_tail = '\n'.join(lines[m0:])
tu0_inl = inline_spins_for(tu0_spin_chunk + '\n' + tu0_seg_chunk + '\n' + tu0_tail)
tu0 = (pre_def + ['// Spins', '// ====='] + stat_def_lines + [''] + shared_decls
       + [''] + tu0_inl + ['', tu0_spin_chunk, ''] + work_def + [tu0_seg_chunk] + lines[m0:])
open(f'{outdir}/tu0.c', 'w').write('\n'.join(tu0))

# Emit tu1..tu{n-1}.c
for k in range(1, n):
    seg_chunk = '\n\n'.join(pieces[i] for i in tu_segs[k])
    spin_chunk = '\n\n'.join(shared_spin_defs[j][1] for j in tu_spins[k])
    inl = inline_spins_for(spin_chunk + '\n' + seg_chunk)
    tail = ['', '#if !DEVICE', seg_chunk, '#endif'] if seg_chunk else []
    tu = (pre_ext + ['// Spins', '// ====='] + stat_ext_lines + [''] + shared_decls
          + [''] + inl + ['', spin_chunk, ''] + work_ext + tail)
    open(f'{outdir}/tu{k}.c', 'w').write('\n'.join(tu))

print('late', sorted(late))
print('segments', len(seg_ix), 'shared_spins', len(shared_spin_defs), 'inline_spins', len(inl_defs), 'per_tu_lines', tu_load)
