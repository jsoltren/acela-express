#!/usr/bin/env python3
"""Export the STLs from acela.scad and power.scad and check them. Needs openscad, numpy and scipy.

    python3 tools/build.py                  # all parts, then all interference checks
    python3 tools/build.py shell_first truck     # only these parts
    python3 tools/build.py --checks         # only the interference checks
    python3 tools/build.py check_coupled    # only this kind of check

Everything runs in parallel. STLs are written as binary, in stl/.
"""
import os, re, shutil, subprocess, sys, tempfile, threading, time
from concurrent.futures import ThreadPoolExecutor, as_completed
import numpy as np
from scipy.optimize import brentq
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
OUT = os.path.join(ROOT, 'stl')
COACHES = ('business', 'end', 'first', 'cafe')
PARTS = {f'{p}_{c}{x}': 1 for c in COACHES for p, x in (('shell', ''), ('interior', '_front'), ('interior', '_rear'), ('assembled', ''))}
PARTS.update(chassis=1, chassis_front=1, chassis_rear=1, splice=1, joint_test=3, coupler_test=5, joint_fits=2, coupler_fits=6, wheel_fits=6, truck=1, truck_metal=1, wheels=6, wheels_tight=4, wheels_hollow=6, wheels_metal=4)             # and how many solids each should be
PARTS.update({p: 1 for p in ('shell_power', 'nose', 'chassis_power', 'interior_power', 'assembled_power', 'truck_power', 'truck_power_metal', 'pantograph_down')},
             pantograph_up=3, wheels_power=6, wheels_power_tight=4, wheels_power_hollow=6)
GAPS = (5, 8, 11)                                                # coupler lengths: distance between the cars, mm
PARTS.update({f'coupler_{k}_{g}': n for g in GAPS for k, n in (('bar', 1), ('hook', 2))})
BED = 256                                                        # mm
IN = 25.4 / 87.1
# The assembled cars: published width and height, plus flanges and raised trim; length over the diaphragm frames
SIZE = {'power': [(827 + 4) * IN, 125 * IN + 2 * .6, None], 'coach': [(1032 + 2 * 4) * IN, 124.4 * IN + 2 * .35, 166.6 * IN + .7]}
GEARS = ('', 'hollow', 'metal', 'flush')
LOWER = [[.5, 5, 13], [1, 7, 16], [2, 9, 19], [3, 11, 22], [4, 25, 28]]


# Two cars on a curve, coupled: where the second one is, seen from the first. Trucks on the center line of the track, coupler at its length.
# Track: a curve of radius R, or an S of two curves with nothing between them, which meet at 0
def track(t, R, S):
    k = -1 if S and t > 0 else 1
    return np.array([R * np.sin(abs(t) / R) * np.sign(t), k * R * (1 - np.cos(t / R))])


def chord(t, d, R, S):
    """The place at distance d, straight across, ahead of place t."""
    return brentq(lambda u: np.linalg.norm(track(u, R, S) - track(t, R, S)) - d, t + .5 * d, t + 1.5 * d)


def pose(R, other, gap, S=False, at=0.):
    """[x, y, angle] of the second car's axes in those of the first, and the largest angle of any truck. at: where the cars meet, mm past the middle of the S."""
    half, L, pin = 357 * IN, 1032 * IN, 7
    if other == 'power': t2 = [642.8 * IN, 219.8 * IN]; L2 = 827 * IN; q = L2 - pin
    else: t2 = [159 * IN, 873 * IN]; q = pin
    def car1(t):                                                 # its far truck at t: axes, and pin
        u = brentq(lambda u: np.linalg.norm(track(u, R, S) - track(t, R, S)) - 2 * half, t - 3 * half, t - half)
        a, b = track(u, R, S), track(t, R, S); d = (b - a) / np.linalg.norm(b - a); o = a - d * 159 * IN
        return o, d, o + d * (L - pin), (u, t)
    def car2(t):                                                 # its near truck at t
        u = chord(t, abs(t2[1] - t2[0]), R, S); a, b = track(t, R, S), track(u, R, S); d = (b - a) / np.linalg.norm(b - a)
        if other == 'power': d = -d
        o = a - d * t2[0]
        return o, d, o + d * q, (t, u)
    c1 = car1(at - 159 * IN)
    near = t2[0] if other != 'power' else 827 * IN - t2[0]
    f = lambda t: np.linalg.norm(car2(t)[2] - c1[2]) - (2 * pin + gap)
    t = brentq(f, at + near - 1, at + near + 25)
    c2 = car2(t); turn = []
    for c in (c1, c2):
        for w in c[3]:
            h = track(w + .01, R, S) - track(w - .01, R, S); turn.append(abs(np.degrees(np.arcsin(np.cross(np.append(h / np.linalg.norm(h), 0), np.append(c[1], 0))[2]))))
    M = np.array([c1[1], [-c1[1][1], c1[1][0]]]); p = M @ (c2[0] - c1[0]); d = M @ c2[1]
    return [round(float(p[0]), 4), round(float(p[1]), 4), round(float(np.degrees(np.arctan2(d[1], d[0]))), 4)], max(turn)


# The tightest curve for each length of coupler, inches of radius: on a plain curve, and where two curves meet in an S
RADIUS = {5: (44, 60), 8: (30, 40), 11: (22, 30)}
# name, options, whether it should come out empty. The last ones are controls: they must NOT be empty
CHECKS = []
for c in COACHES:
    CHECKS += [(f'check_{k}_{c}', {}, True) for k in ('interior', 'halves', 'screws')]
    CHECKS += [(f'check_lower_{c}', {'lower': z}, True) for z in LOWER]
    CHECKS += [(f'check_{k}_{c}', {}, True) for k in ('chassis', 'insert')]
CHECKS += [('check_swing_business', {'swing': [-12, 0, 12], 'gear': g}, True) for g in GEARS]          # below the floor all coaches are the same
CHECKS += [('check_axles', {'gear': g}, True) for g in GEARS] + [('check_sleeve', {}, True), ('check_glue', {}, True)]
CHECKS += [(f'check_power_{k}', {}, True) for k in ('chassis', 'insert', 'nose', 'interior', 'screws', 'pan', 'arm', 'glue')]
CHECKS += [('check_power_lower', {'lower': z}, True) for z in LOWER]
CHECKS += [('check_power_swing', {'swing': [-12, 0, 12], 'gear': g}, True) for g in GEARS[:3]] + [('check_power_axles', {'gear': g}, True) for g in GEARS[:3]]
for g in GAPS:
    CHECKS += [('check_hook', {'gap': g, 'ridge': False}, True)]
    for o in ('business', 'power'):
        CHECKS += [('check_coupled', {'gap': g, 'other': o, 'pose': pose(RADIUS[g][0] * 25.4, o, g)[0]}, True)]
        CHECKS += [('check_coupled', {'gap': g, 'other': o, 'pose': pose(RADIUS[g][1] * 25.4, o, g, True, a)[0]}, True) for a in (-120, -60, 0, 60, 120)]
SWING = {'turns': [-15, -8, 0, 8, 15], 'swing': [-12, 12]}
CHECKS += [(c, SWING, True) for c in ('check_coupler', 'check_power_coupler')]
# The detachable coupler when one car rides higher, leans, pitches, turns, or several at once; what it must let pass, and at the end, what it must not
LOOSE = {'gap': 5, 'ridge': False}                               # without the ridge of the catch, which gives way
CHECKS += [('check_hook', {**LOOSE, 'move': m, 'tilt': t}, True) for m, t in (([0, 0, 2], [0, 0, 0]), ([0, 0, 5], [0, 0, 0]), ([.13, 0, 0], [0, 0, 0]), ([0, .13, 0], [0, 0, 0]), ([0, 0, 0], [7, 0, 0]),
           ([0, 0, 0], [0, 7, 0]), ([0, 0, 0], [0, 0, 1.5]), ([0, 0, .4], [3, 3, 0]))]
CHECKS += [('check_hook', {'gap': 5, 'catch_p': -.17, 'move': [0, 0, z]}, abs(z) < .5) for z in (-.8, -.4, 0, .4, .8)]                # the catch, its spring pressed back to where it just touches: free at first, then it holds
CHECKS += [ ('check_splice', {}, True), ('check_cut', {}, True), *[('check_joint', {'lift': z}, True) for z in (0, 4, 9)]]
CHECKS += [('check_chassis_business', {'clr': -.1, 'fresh': 'chassis'}, False), ('check_interior_first', {'yw': 15.2, 'fresh': 'interior'}, False), ('check_swing_business', {'swing': [12], 'op': [55, 56], 'fresh': 'chassis'}, False),
           ('check_halves_cafe', {'half_gap': .2}, False), ('check_axles', {'gear': 'hollow', 'hub_out': 2}, False),
           ('check_glue', {'push': .1}, False), ('check_screws_end', {'head_d': 7}, False), ('check_hook', {**LOOSE, 'coup_fit': -.05}, False), *[('check_hook', {**LOOSE, 'move': m, 'tilt': t}, False) for m, t in (([.2, 0, 0], [0, 0, 0]), ([0, .2, 0], [0, 0, 0]), ([0, 0, 0], [10, 0, 0]), ([0, 0, 0], [0, 10, 0]), ([0, 0, 0], [0, 0, 2.5]))],
           ('check_coupled', {'gap': 5, 'pose': pose(24 * 25.4, 'business', 5)[0]}, False), ('check_coupler', {'turns': [90]}, False),
           ('check_power_chassis', {'clr': -.1, 'fresh': 'chassis'}, False), ('check_power_nose', {'push': .3}, False), ('check_power_swing', {'swing': [12], 'op_r': [-42, 42], 'fresh': 'chassis'}, False),
           ('check_power_pan', {'push': -.3}, False), ('check_splice', {'sp_up': .3}, False), ('check_joint', {'pull': .12}, False), ('check_joint', {'pull': -.12}, False), ('check_power_screws', {'head_d': 7}, False)]

# Slow to work out: done once, and reused by whatever needs them
BIG = {**{f'{p}_{c}': f'save_{p}_{c}' for c in COACHES + ('power',) for p in ('shell', 'interior')}, 'chassis_coach': 'save_chassis', 'chassis_power': 'save_chassis_power',
       **{f'running_{c}{"_" if g else ""}{g}': f'save_running{"_power" if c == "power" else ""}' for c in ('coach', 'power') for g in GEARS}}


def source(name):
    return os.path.join(ROOT, 'power.scad' if 'power' in name or name in ('nose', 'pantograph_down', 'pantograph_up') else 'acela.scad')


def needs(name, defs={}):
    """The big parts that a part or check uses."""
    if name in ('check_coupled', 'check_coupler'):
        o = defs.get('other', 'business'); return ['chassis_coach'] + (['shell_business'] if name == 'check_coupled' else []) + ([f'shell_{o}', 'chassis_power' if o == 'power' else 'chassis_coach'] if name == 'check_coupled' else ['running_coach'])
    if name == 'check_power_coupler': return ['chassis_power', 'running_power']
    c = next((c for c in COACHES + ('power',) if c in name.split('_')), 'business'); under = 'power' if c == 'power' else 'coach'
    kind = name.replace('_power', '').rsplit('_' + c, 1)[0] if name.startswith('check') else name.split('_')[0]
    if name in ('chassis_front', 'chassis_rear'): return []
    what = {'shell': ['shell'], 'chassis': ['chassis'], 'interior': ['interior'], 'assembled': ['shell', 'chassis', 'interior'], 'check_chassis': ['shell', 'chassis'], 'check_insert': ['shell', 'chassis'],
            'check_interior': ['shell', 'chassis', 'interior'], 'check_screws': ['shell', 'chassis', 'interior'], 'check_lower': ['shell', 'interior'], 'check_swing': ['shell', 'chassis', 'running'],
            'check_halves': ['interior'], 'check_nose': ['shell'], 'check_pan': ['shell']}.get(kind, [])
    g = defs.get('gear', '')
    return [f'running_{under}{"_" if g else ""}{g}' if w == 'running' else f'chassis_{under}' if w == 'chassis' else f'{w}_{c}' for w in what]


SLOTS = threading.Semaphore(max(2, (os.cpu_count() or 4) * 2 // 3))


def scad(out, defs):
    with SLOTS:
        return run_scad(out, defs)


def run_scad(out, defs):
    t = time.time()
    args = [a for k, v in defs.items() for a in ('-D', f'{k}="{v}"' if isinstance(v, str) else f'{k}={str(v).lower()}')]
    r = subprocess.run(['openscad', '-o', out, *args, source(defs['part'])], capture_output=True, text=True)
    return r.stderr, time.time() - t


def read_ascii(path):
    v = re.findall(r'vertex (\S+) (\S+) (\S+)', open(path).read())
    return np.array(v, float).reshape(-1, 3, 3)


def write_binary(path, tri):
    n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-20)
    rec = np.zeros(len(tri), dtype=[('n', '<f4', 3), ('v', '<f4', (3, 3)), ('a', '<u2')])
    rec['n'], rec['v'] = n, tri
    with open(path, 'wb') as f:
        f.write(b'Acela Express HO'.ljust(80)); f.write(np.uint32(len(tri)).tobytes()); f.write(rec.tobytes())


def read_binary(path):
    b = open(path, 'rb').read()
    return np.frombuffer(b[84:], dtype=[('n', '<f4', 3), ('v', '<f4', (3, 3)), ('a', '<u2')])['v'].astype(float)


def slicer_verdict(path):
    """A second opinion on the finished file, if PrusaSlicer is installed."""
    if not shutil.which('prusa-slicer'):
        return 'no slicer', True
    log = subprocess.run(['prusa-slicer', '--info', path], capture_output=True, text=True).stdout
    good = 'manifold = yes' in log and not re.search(r'(open_edges|facets_reversed|backwards_edges|degenerate_facets|edges_fixed|facets_removed) = [1-9]', log)
    return 'slicer: manifold' if good else 'slicer: ' + ' '.join(l.strip() for l in log.splitlines() if 'manifold' in l or 'edges' in l or 'facets' in l), good


def inspect(tri):
    """Open or non-manifold edges, solids, volume, size."""
    pts, ix = np.unique(np.round(tri.reshape(-1, 3), 5), axis=0, return_inverse=True)
    f = ix.reshape(-1, 3)
    f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 2] != f[:, 0])]
    ed = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]])
    _, cnt = np.unique(ed[:, 0].astype(np.int64) * len(pts) + ed[:, 1], return_counts=True)     # directed: each once
    und = np.sort(ed, axis=1)
    _, c2 = np.unique(und[:, 0].astype(np.int64) * len(pts) + und[:, 1], return_counts=True)    # undirected: each twice
    bad = int((c2 != 2).sum() + (cnt != 1).sum())
    ncomp, lab = connected_components(coo_matrix((np.ones(len(ed)), (ed[:, 0], ed[:, 1])), shape=(len(pts),) * 2), directed=False)
    p = pts[f]
    vol = np.einsum('ij,ij->i', p[:, 0], np.cross(p[:, 1], p[:, 2])) / 6
    comp = [(round(float(vol[lab[f[:, 0]] == c].sum()), 2), pts[lab == c].min(0).round(1).tolist(), pts[lab == c].max(0).round(1).tolist()) for c in range(ncomp)]
    return bad, comp, vol.sum(), np.ptp(pts, axis=0)


def build(part, tmp):
    path = os.path.join(tmp, part + '.stl')
    defs = {'part': part, 'pre': tmp}
    if part in ('coupler_test', 'coupler_fits'): defs.update(gap=8)
    elif part.startswith('coupler'):
        defs.update(part=part.rsplit('_', 1)[0], gap=int(part.rsplit('_', 1)[1]))
    log, t = scad(path, defs)
    if not os.path.exists(path) or 'WARNING' in log or 'ERROR' in log:
        return f'{part:30} FAILED\n' + '\n'.join(l for l in log.splitlines() if 'WARN' in l or 'ERR' in l)[:800], False
    tri = read_ascii(path)
    out = os.path.join(OUT, part + '.stl')
    write_binary(out, tri)
    bad, comp, vol, size = inspect(read_binary(out))           # the file as written, not what OpenSCAD said
    verdict, good = slicer_verdict(out)
    good &= bad == 0 and len(comp) == PARTS[part] and vol > 0
    if part.startswith('assembled'):
        want = SIZE['power' if part.endswith('power') else 'coach']
        fits = all(w is None or abs(a - w) < .15 for a, w in zip(size, want)); good &= fits
        verdict += ', size as published' if fits else f', SIZE SHOULD BE {want}'
    else:
        good &= bool(size.max() < BED)
    msg = f'{part:30} {"ok " if good else "BAD"} {len(tri):6} faces, {bad} bad edges, {len(comp)} solid(s), {vol/1000:.1f} cm3, {" x ".join("%.1f" % x for x in size)} mm, {verdict}, {t:.0f} s'
    if len(comp) != PARTS[part]:
        msg += ''.join(f'\n     {c}' for c in sorted(comp)[:12])
    return msg, good


def check(c, tmp, i):
    name, defs, want_empty = c
    path = os.path.join(tmp, f'c{i}.stl')
    log, t = scad(path, {'part': name, 'pre': tmp, **defs})
    empty = 'top level object is empty' in log
    good = empty == want_empty and (empty or os.path.exists(path)) and 'WARNING' not in log and 'ERROR' not in log and 'Can\'t' not in log
    what = 'empty' if empty else 'touching'
    if not empty and os.path.exists(path):
        tri = read_ascii(path); p = tri.reshape(-1, 3)
        what += f' {p.min(0).round(1).tolist()} to {p.max(0).round(1).tolist()}, {inspect(tri)[2]:.2f} mm3'
    return f'{name:24} {str(defs):50} {"ok " if good else "BAD"} {what}{"" if want_empty else "  (control: should touch)"}, {t:.0f} s', good


def main():
    names = [a for a in sys.argv[1:] if not a.startswith('-')]
    todo = [c for c in CHECKS if not names or c[0] in names]
    only = '--checks' in sys.argv or bool(names) and all(n.startswith('check') for n in names)
    names = [n for n in names if n in PARTS]
    full = len(todo) == len(CHECKS) or any(a.startswith('check') for a in sys.argv[1:])
    os.makedirs(OUT, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor(max(2, (os.cpu_count() or 4) * 2 // 3)) as ex:
        wanted = {n for p in ([] if only else names or PARTS) for n in needs(p)} | ({n for c, d, _ in todo for n in needs(c, d)} if only or full else set())
        saved = {n: ex.submit(scad, os.path.join(tmp, n + '.nef3'), {'part': BIG[n], **({'gear': n.split('_')[2] if n.count('_') == 2 else ''} if n.startswith('running') else {})}) for n in BIG if n in wanted}

        def ready(f, c, *a):                                   # the small parts and checks need not wait for the big parts
            name, defs = (c, {}) if isinstance(c, str) else c[:2]
            return ex2.submit(lambda: ([saved[n].result() for n in needs(name, defs)], f(c, tmp, *a))[1])
        ex2 = ThreadPoolExecutor(64)                           # these mostly wait; the number that run at once is limited in scad()
        jobs = [] if only else [ready(build, p) for p in (names or PARTS)]
        if only or full:
            jobs += [ready(check, c, i) for i, c in enumerate(todo)]
        ok = True
        for j in as_completed(jobs):
            msg, good = j.result(); print(msg, flush=True); ok &= good
    print('ALL OK' if ok else 'SOMETHING IS WRONG')
    sys.exit(0 if ok else 1)


main()
