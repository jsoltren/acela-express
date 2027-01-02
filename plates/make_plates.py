#!/usr/bin/env python3
"""Writes two Bambu Studio projects for the X1C. Either one prints the whole train:

    python3 plates/make_plates.py [settings.3mf]

Acela_one_plate_per_car.3mf: five plates, each with everything for one car, for one print a night. A coach's shell is too long for the whole chassis to
lie beside it, so there the chassis comes in two pieces that interlock, and a plate over the joint.
Acela_plates.3mf: six plates. Coaches: one for the body of each type, with its interior, and one for the chassis in one piece with trucks and wheels, which
all four types share. The chassis in one piece is the stronger one, and body and chassis can have different colors. The power car's plate is the same in both.
settings.3mf: a project saved by Bambu Studio for the X1C, 0.4 nozzle, "0.12mm Fine" and Bambu PLA Basic, to take the
printer, filament, and process settings from; normally the project being replaced. Needs numpy. It stops if two parts,
or a part and the edge, come too close. RESEARCH.md, "Plates", has the reasons for the numbers. After the
Amfleet and M3 projects' make_plates.py.
"""
import json, re, struct, sys, zipfile
from pathlib import Path
import numpy as np

HERE = Path(__file__).resolve().parent
STL = HERE.parent / 'stl'
BED = 256
STRIDE = BED * 1.2                          # Bambu Studio's distance from one plate to the next; as many to a row as the root of their number, rounded up; rows go down
CORNER = (0, 0, 18, 28)                     # the X1C cannot print here
LINES = (18, 0, 240.5, 14.4)                # its start code draws purge and calibration lines here
EDGE, EDGE_ON_BED = .7, 1.4                 # parts keep this far from the edge, higher up and in the first layer. Brims do not: the slicer cuts them off there

SUPPORT = dict(enable_support=1, support_type='tree(manual)', support_on_build_plate_only=1)       # manual: only under the enforcers
OUTER = dict(brim_width=5, brim_type='outer_only')
NONE = dict(brim_type='no_brim')
SHELL = dict(SUPPORT, brim_width=4.5, brim_type='outer_and_inner', wall_loops=3)
SOLID = dict(NONE, sparse_infill_density='100%', sparse_infill_pattern='zig-zag')                     # couplers, and wheels to glue: plastic all the way through. Zig-zag is rectilinear; not every pattern can do 100%
CHASSIS = dict(brim_width=4.5, brim_type='outer_only')

# Where the parts go: degrees counterclockwise from the way the STL lies, and the middle of the outline on the bed. The long parts lie at 45 degrees in
# the STLs, falling to the right. A chassis may lie on the purge lines at the front: its underside here is the floor, which the interior covers.
BODY = {'shell': (2, [(128, 136.5)]), 'interior front': (-43, [(181, 187)]), 'interior rear': (-43, [(79, 81)])}
TIGHT = {'power car': [(122.5, 47.75), (121, 32.75), (107.5, 46.25), (121, 62.75), (136, 41), (135, 56.25), (106, 61.25), (106, 31.25)],          # eight single wheels with two dots, in the gaps
         'chassis': [(68.75, 129.5), (60.25, 118.5), (77.25, 118.5), (57.75, 138), (82, 133.75), (71, 143.25), (49.25, 127), (68.75, 107.5)],
         'one car': [(56.5, 26.5), (67.5, 35), (71.75, 21.75), (34.25, 21.75), (19, 35.5), (9.25, 45.5), (13.5, 64.25), (23, 74.5)]}
PLACES = {
    'power car': {'shell': (45, [(128, 230)]), 'chassis': (45, [(133, 184)]), 'interior': (45, [(133, 142)]), 'nose': (0, [(30, 99.5)]), 'truck': (0, [(76, 104), (124, 104)]),
                  'wheels': (0, [(166, 104), (202, 104)]), 'wheel, two dots': (0, TIGHT['power car']), 'axle': (0, [(227, 112), (242, 112), (227, 97), (242, 97)]),
                  'pantograph down': (0, [(38, 60)]), 'pantograph up': (0, [(78, 57)]), 'coupler bar 8': (0, [(160, 52)]), 'coupler hooks 8': (0, [(200, 52)])},
    **{c: BODY for c in ('business', 'end', 'first', 'cafe')},
    'chassis': {'chassis': (2, [(128, 128)]), 'truck': (0, [(204, 228), (204, 188)]), 'wheels': (0, [(156, 228), (226, 152)]), 'wheel, two dots': (0, TIGHT['chassis']), 'axle': (0, [(112, 238), (127, 238), (112, 223), (228, 130)]),
                'coupler bar 5': (0, [(30, 118)]), 'coupler bar 8': (0, [(30, 104)]), 'coupler bar 11': (0, [(32, 90)]), 'coupler hooks 8': (0, [(34, 66)])},
}
# The other project: everything for one car on one plate, a night's print. The chassis is in two pieces there. at() gives a place by the distance along
# the shell, from the back left, and across it, toward the front left, both from the middle of the bed
def at(along, across, tilt=np.radians(43)):
    c, n = np.cos(tilt), np.sin(tilt); return 128 + along * c - across * n, 136.5 - along * n - across * c      # turned a little and moved back, to keep the shell off the purge lines
def one_car(front, rear):
    """front, rear: lengths of the halves of the interior. The longer one lies next to the shell."""
    a, b = ('front', 'rear') if front > rear else ('rear', 'front'); long, short = max(front, rear), min(front, rear)
    return {'shell': (2, [at(0, 0)]), 'chassis rear': (2, [at(-32, 44.8)]), 'chassis front': (2, [at(-6, 87.6)]), f'interior {a}': (-43, [at(114 - long/2, -43.5)]), f'interior {b}': (-43, [at(78.7 - short/2, -83.2)]),
            'truck': (-43, [at(-6, 125.2), at(12, -119)]), 'wheels': (-43, [at(-68.5, -40), at(-96, -40)]), 'wheel, two dots': (0, TIGHT['one car']), 'axle': (0, [at(66, 38), at(66, 53), at(81, 38), at(81, 53)]),
            'coupler bar 8': (-43, [(236, 236.5)]), 'coupler hooks 8': (90, [(179, 31.5)]), 'splice': (47, [at(-22, -116.2)])}
PLATES = {'power car': 'Power car (print 2)', 'business': 'Business class body (print 3)', 'end': 'End Business class body', 'first': 'First class body', 'cafe': 'Cafe car body',
          'chassis': 'Coach chassis, trucks, wheels (print 6)'}

# Numbers from the models, in inches but for the screw blocks
COACH, POWER, SHARED = ((HERE.parent / f'{n}.scad').read_text() for n in ('acela', 'power', 'shared'))
def number(name, text=COACH):
    return float(re.search(rf'\b{name}\s*=\s*([\d.]+)\s*;', text)[1])
def numbers(name, text=COACH):
    return json.loads(re.search(rf'\b{name}\s*=\s*(\[[^]]*\])', text)[1])
IN = 25.4 / number('scale_ratio', SHARED)
SILL = number('z_sill', SHARED)

# A single line of supports, WIDE mm to each side, goes along the middle of the shell's ceiling and stops SHORT mm from the end walls.
WIDE, SHORT = 3, .8
def shell_boxes(power):
    """Along the car from its middle, across it, and up from the bed, mm: the ceiling, and the four screw blocks."""
    text = POWER if power else COACH
    L, floor, up = number('Lp' if power else 'Lb', text), number('z_floor', text), lambda z: (z - SILL) * IN
    x = lambda v: (v - L / 2) * IN
    high, block = up(number('z_pan', text)), numbers('boss', text)
    ends = (x(124), x(L - 7.2) - SHORT) if power else (x(0) + 2.1 + SHORT, x(L) - 2.1 - SHORT)               # in the cab the roof slopes up to there by itself
    out = [(ends, (-WIDE, WIDE), (high - .5, high + 1.5))]
    for v in numbers('x_scr', text) if power else (number('door_x'), L - number('door_x')):
        out += [((x(v) - block[0] / 2, x(v) + block[0] / 2), y, (up(floor) - .9, up(floor) + .9)) for y in ((-15.4, -block[1]), (block[1], 15.4))]
    return out

def load(name):
    b = (STL / f'{name}.stl').read_bytes()
    n, = struct.unpack('<I', b[80:84])
    t = np.frombuffer(b[84:], np.dtype([('n', '<3f4'), ('v', '<9f4'), ('a', '<u2')]), n)['v'].reshape(-1, 3)
    v, i = np.unique(t, axis=0, return_inverse=True)
    return v.astype(float), i.reshape(-1, 3)

def pieces(v, f):
    """Splits a mesh into its connected pieces."""
    p = np.arange(len(v))
    while True:
        q = p.copy()
        m = p[f].min(1)
        for k in range(3): np.minimum.at(q, f[:, k], m)
        q = q[q]
        if (q == p).all(): break
        p = q
    for r in np.unique(p):
        g = f[p[f[:, 0]] == r]
        u, i = np.unique(g, return_inverse=True)
        yield v[u], i.reshape(-1, 3)

def join(ms):
    v, f, n = [], [], 0
    for a, b in ms: v.append(a); f.append(b + n); n += len(a)
    return np.vstack(v), np.vstack(f)

def turn(v, deg):
    t = np.radians(deg)
    return v @ np.array([[np.cos(t), np.sin(t), 0], [-np.sin(t), np.cos(t), 0], [0, 0, 1]])

def enforcer(boxes):
    """A mesh that marks where to support, lying as the STLs do: the car runs from the back left to the front right."""
    f = np.array([(0, 2, 1), (1, 2, 3), (4, 5, 6), (5, 7, 6), (0, 1, 4), (1, 5, 4), (2, 6, 3), (3, 6, 7), (0, 4, 2), (2, 4, 6), (1, 3, 5), (3, 7, 5)])
    return join([(turn(np.array([(a, b, c) for c in z for b in y for a in x], float), -45), f) for x, y, z in boxes])

def wheels(name):
    ms = list(pieces(*load(name)))
    tall = [m for m in ms if np.ptp(m[0][:, 2]) > 8]
    flat = [m for m in ms if np.ptp(m[0][:, 2]) <= 8]
    assert len(tall) == 2 and len(flat) == 4, (len(tall), len(flat))
    glued = 'hollow' not in name
    return [('wheels', join(flat), SOLID if glued else NONE, None), ('axle', tall[0], {**SOLID, **OUTER} if glued else OUTER, None)]

def tight(name):
    """One wheel of the tighter kind. Every car gets eight of them besides the eight others, for the same axles; what is not used is thrown away."""
    return [('wheel, two dots', next(pieces(*load(name))), SOLID, None)]

SMALL = dict(brim_width=3, brim_type='outer_only')
def parts(plate):
    """name, mesh, settings, support enforcer"""
    couplers = lambda *g: [(f'coupler bar {n}', load(f'coupler_bar_{n}'), SOLID, None) for n in g] + [('coupler hooks 8', load('coupler_hook_8'), SOLID, None)]
    if plate == 'power car':
        return [('shell', load('shell_power'), SHELL, enforcer(shell_boxes(True))), ('chassis', load('chassis_power'), CHASSIS, None), ('interior', load('interior_power'), OUTER, None),
                ('nose', load('nose'), OUTER, None), ('truck', load('truck_power'), NONE, None), *wheels('wheels_power'), *tight('wheels_power_tight'),
                ('pantograph down', load('pantograph_down'), SMALL, None), ('pantograph up', load('pantograph_up'), SMALL, None), *couplers(8)]
    if plate == 'joint test':
        ms = list(pieces(*load('coupler_test'))); tall = [np.ptp(v[:, 2]) > 5 for v, f in ms]; assert (sum(tall), len(tall)) == (3, 5)
        return [('chassis joint', load('joint_test'), CHASSIS, None), ('couplers', join([m for m, t in zip(ms, tall) if t]), SOLID, None),
                ('coupler pads', join([m for m, t in zip(ms, tall) if not t]), NONE, None)]                 # like the chassis they are from
    if plate == 'fits':
        return [('chassis joint', load('joint_fits'), NONE, None), *wheels('wheel_fits')]
    if plate == 'chassis':
        return [('chassis', load('chassis'), CHASSIS, None), ('truck', load('truck'), NONE, None), *wheels('wheels'), *tight('wheels_tight'), *couplers(5, 8, 11)]
    if plate.startswith('whole '):
        c = plate[6:]; return parts(c) + [('chassis front', load('chassis_front'), CHASSIS, None), ('chassis rear', load('chassis_rear'), CHASSIS, None), ('splice', load('splice'), NONE, None),
                                          ('truck', load('truck'), NONE, None), *wheels('wheels'), *tight('wheels_tight'), *couplers(8)]
    return [('shell', load(f'shell_{plate}'), SHELL, enforcer(shell_boxes(False))), ('interior front', load(f'interior_{plate}_front'), OUTER, None), ('interior rear', load(f'interior_{plate}_rear'), OUTER, None)]

# --- checks: how far apart the parts are
def hull(p):
    p = np.unique(p.round(3), axis=0)
    def half(q):
        h = []
        for a in q:
            while len(h) > 1 and (h[-1][0]-h[-2][0])*(a[1]-h[-2][1]) <= (h[-1][1]-h[-2][1])*(a[0]-h[-2][0]): h.pop()
            h.append(a)
        return h[:-1]
    return np.array(half(p) + half(p[::-1]))

def gap(a, b):
    """Distance between two convex outlines along the best of their sides' directions; never more than the real one."""
    best = -1e9
    for p, q in ((a, b), (b, a)):
        e = np.roll(p, -1, 0) - p
        e = e[np.hypot(*e.T) > 1e-6]
        n = np.stack([e[:, 1], -e[:, 0]], 1) / np.hypot(*e.T)[:, None]
        best = max(best, ((q @ n.T).min(0) - (p @ n.T).max(0)).max())
    return best

def slices(v, f, step=.4):
    """Convex outline of each layer."""
    t = v[f]; out = []
    for z in np.arange(.1, v[:, 2].max(), step):
        s = []
        for i in range(3):
            a, b = t[:, i], t[:, (i + 1) % 3]
            m = (a[:, 2] < z) != (b[:, 2] < z)
            a, b = a[m], b[m]
            s.append((a + ((z - a[:, 2]) / (b[:, 2] - a[:, 2]))[:, None] * (b - a))[:, :2])
        out.append(hull(np.vstack(s)))
    return out

def check(placed):
    box = lambda r: np.array([(r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])], float)
    room = 1e9
    for i, (n, brim, ls) in enumerate(placed):
        everything = np.vstack(ls)
        for what, limit in ((everything, EDGE), (ls[0], EDGE_ON_BED)):
            side = min(what.min(), BED - what.max())
            assert side >= limit, (n, 'is too near the edge', side)
        assert gap(hull(everything), box(CORNER)) > 1, (n, 'is in the corner that cannot be printed')
        assert n.startswith('chassis') or gap(ls[0], box(LINES)) > 1, (n, 'is on the purge lines')
        for m, brim2, ms in placed[:i]:
            assert min(gap(a, b) for a, b in zip(ls, ms)) > 1.4, (n, 'touches', m)
            g = gap(ls[0], ms[0]) - brim - brim2
            assert g > .4, (n, m, 'brims meet', g)
            room = min(room, g)
    return room

# --- the project file
U = '-61cb-4c03-9d28-80fed5dfa1dc'
MATRIX = '      <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>\n    </part>\n'

def mesh(i, v, f):
    return (f'<object id="{i}" p:UUID="{i:08x}{U}" type="model"><mesh><vertices>' +
            ''.join('<vertex x="%.7g" y="%.7g" z="%.7g"/>' % tuple(p) for p in v) + '</vertices><triangles>' +
            ''.join('<triangle v1="%d" v2="%d" v3="%d"/>' % tuple(t) for t in f) + '</triangles></mesh></object>\n')

def write(cars, title, settings, out):
    cols = int(np.ceil(np.sqrt(len(cars))))
    objs, build, conf, plates = [], [], [], []
    new = iter(range(1, 1000)).__next__
    ident = 100
    for k, (which, car) in enumerate(cars.items()):
        inst, placed = [], []
        for part, (v, f), cfg, enf in parts(which):
            name = f'{car}, {part}'
            deg, where = PLACES[which][part]
            v = turn(v, deg)
            lo, hi = v.min(0), v.max(0)
            mid = (lo + hi) / 2                              # centered, as Bambu Studio keeps them
            ids = [new()]
            xml = mesh(ids[0], v - mid, f)
            if enf:
                ids.append(new())
                xml += mesh(ids[1], turn(enf[0], deg) - mid, enf[1])
            obj = new()
            objs.append((ids, obj, name, xml))
            conf.append(f'  <object id="{obj}">\n    <metadata key="name" value="{name}"/>\n    <metadata key="extruder" value="1"/>\n' +
                ''.join(f'    <metadata key="{a}" value="{b}"/>\n' for a, b in cfg.items()) +
                ''.join(f'    <part id="{i}" subtype="{t}">\n      <metadata key="name" value="{n}"/>\n' + MATRIX
                        for i, t, n in zip(ids, ('normal_part', 'support_enforcer'), (name, 'where to support'))) + '  </object>\n')
            ls = slices(v - (mid[0], mid[1], lo[2]), f)
            for n, (x, y) in enumerate(where):
                placed.append((part, cfg.get('brim_width', 0), [s + (x, y) for s in ls]))
                ident += 1
                build.append(f'  <item objectid="{obj}" p:UUID="{ident:08x}-b1ec-4553-aec9-835e5b724bb4" '
                             f'transform="1 0 0 0 1 0 0 0 1 {x + k % cols * STRIDE:.7g} {y - k // cols * STRIDE:.7g} {(hi[2] - lo[2]) / 2:.7g}" printable="1"/>\n')
                inst.append(f'    <model_instance>\n      <metadata key="object_id" value="{obj}"/>\n'
                            f'      <metadata key="instance_id" value="{n}"/>\n      <metadata key="identify_id" value="{ident}"/>\n    </model_instance>\n')
        print(f'{car}: {len(placed)} pieces, at least {check(placed):.1f} mm between brims')
        plates.append(f'  <plate>\n    <metadata key="plater_id" value="{k + 1}"/>\n    <metadata key="plater_name" value="{car}"/>\n'
                      '    <metadata key="locked" value="false"/>\n' + ''.join(inst) + '  </plate>\n')

    ns = ('unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
          'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" '
          'xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" requiredextensions="p"')
    head = '<?xml version="1.0" encoding="UTF-8"?>\n'
    s = json.loads(zipfile.ZipFile(settings).read('Metadata/project_settings.config'))
    s.update(wall_generator='arachne', enable_support='0', support_critical_regions_only='0',
             support_on_build_plate_only='0', curr_bed_type='High Temp Plate',      # as we set up the Garolite plate
             hot_plate_temp=['65'], hot_plate_temp_initial_layer=['65'],
             different_settings_to_system=['wall_generator', 'hot_plate_temp;hot_plate_temp_initial_layer', ''])
    app = s['version']

    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
        z.writestr('[Content_Types].xml', head + '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">\n'
            ' <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>\n'
            ' <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>\n</Types>')
        z.writestr('_rels/.rels', head + '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n'
            ' <Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>\n</Relationships>')
        z.writestr('3D/_rels/3dmodel.model.rels', head + '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n' +
            ''.join(f' <Relationship Target="/3D/Objects/object_{o}.model" Id="rel-{o}" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>\n'
                    for _, o, _, _ in objs) + '</Relationships>')
        for ids, obj, name, x in objs:
            z.writestr(f'3D/Objects/object_{obj}.model', f'{head}<model {ns}>\n <metadata name="BambuStudio:3mfVersion">1</metadata>\n'
                       f' <resources>\n{x} </resources>\n <build/>\n</model>')
        z.writestr('3D/3dmodel.model', f'{head}<model {ns}>\n <metadata name="Application">BambuStudio-{app}</metadata>\n'
            f' <metadata name="BambuStudio:3mfVersion">1</metadata>\n <metadata name="Title">{title}</metadata>\n <resources>\n' +
            ''.join(f'  <object id="{o}" p:UUID="{o:08x}{U}" type="model">\n   <components>\n' +
                    ''.join(f'    <component p:path="/3D/Objects/object_{o}.model" objectid="{p}" '
                            f'p:UUID="{p:08x}-b206-40ff-9872-83e8017abed1" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>\n' for p in ids) +
                    '   </components>\n  </object>\n' for ids, o, _, _ in objs) +
            ' </resources>\n <build p:UUID="2c7c17d8-22b5-4d84-8835-1976022ea369">\n' + ''.join(build) + ' </build>\n</model>')
        z.writestr('Metadata/project_settings.config', json.dumps(s, indent=4))
        z.writestr('Metadata/model_settings.config', head + '<config>\n' + ''.join(conf) + ''.join(plates) + '</config>\n')
    print(out, Path(out).stat().st_size)

PLACES['joint test'] = {'chassis joint': (0, [(96, 128)]), 'couplers': (0, [(154.7, 131.7)]), 'coupler pads': (0, [(178.9, 127.3)])}
PLACES['fits'] = {'chassis joint': (0, [(112, 128)]), 'wheels': (0, [(150, 128)]), 'axle': (0, [(176, 120), (176, 136)])}

if __name__ == '__main__':
    base = sys.argv[1] if len(sys.argv) > 1 else HERE / 'Acela_plates.3mf'
    write(PLATES, 'Amtrak Acela Express, HO scale', base, HERE / 'Acela_plates.3mf')
    for c in ('business', 'end', 'first', 'cafe'): PLACES['whole ' + c] = one_car(*(np.ptp(load(f'interior_{c}_{h}')[0][:, 0]) for h in ('front', 'rear')))
    write({'power car': PLATES['power car'], 'whole business': 'Business class (print 3)', 'whole end': 'End Business class', 'whole first': 'First class', 'whole cafe': 'Cafe car'},
          'Amtrak Acela Express, HO scale, one plate per car', HERE / 'Acela_plates.3mf', HERE / 'Acela_one_plate_per_car.3mf')
    write({'joint test': 'Test of the chassis joint and the couplers'}, 'Amtrak Acela Express, HO scale, test of chassis joint and couplers', HERE / 'Acela_plates.3mf', HERE / 'Joint_test.3mf')
    write({'fits': 'Chassis joint, and wheels to glue in four fits'}, 'Amtrak Acela Express, HO scale, test of fits', HERE / 'Acela_plates.3mf', HERE / 'Fit_test.3mf')
