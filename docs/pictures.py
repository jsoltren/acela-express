#!/usr/bin/env python3
"""Draws the README's pictures from the STLs, with paint and decals in place.

    python3 docs/pictures.py [--draft] [--gpu] [picture ...]      # needs pycairo, OpenSCAD and Blender 4.2 or later

Pictures: train, nose, front, cars, power, coach, interior, cutaway, couplers, pantographs, truck, joint, family (default: all). Writes docs/<picture>.jpg. Renders on the
CPU unless told otherwise. family also needs three other projects: the Amfleet, https://github.com/jsoltren/amfleet, in ../amfleet or in the folder
$AMFLEET, the LIRR M3, https://github.com/jsoltren/lirr_mnr_m3, in ../lirr_m3 or $M3, and the NYC Subway R46, https://github.com/jsoltren/nyc_subway_r46, in ../r46 or $R46.
--draft: half size and quick, into the folder $DRAFTS or the current one.
The script runs twice: under Python it draws the paint and decals as textures, then Blender runs it again to render. After the Amfleet's docs/pictures.py.
"""
import json, math, os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
PICTURES = ("train", "nose", "front", "cars", "power", "coach", "interior", "cutaway", "couplers", "pantographs", "truck", "joint", "family")
AMFLEET = os.path.abspath(os.environ.get("AMFLEET", os.path.join(ROOT, "..", "amfleet")))
M3 = os.path.abspath(os.environ.get("M3", os.path.join(ROOT, "..", "lirr_m3")))
R46 = os.path.abspath(os.environ.get("R46", os.path.join(ROOT, "..", "r46")))
K = 7                                            # texture pixels per prototype inch
SCALE, LB, LP, SILL = 87.1, 1032, 827, 41
def s(v): return v * 25.4 / SCALE
Z0, Z1 = 0, 176                                  # texture window: heights
GAP = 5                                          # between the cars, mm
# Trainset 13. turned: with X = 0, the restrooms or the nose, at the right
TRAIN = [("power", 2033, False), ("first", 3213, False), ("business", 3537, True), ("business", 3529, True), ("cafe", 3318, False), ("business", 3552, False), ("end", 3408, True), ("power", 2027, True)]

# ================= Under Python: textures, and the parts that have no STL of their own =================
def scad(tmp, name, include, what, *more):
    f = os.path.join(tmp, name + ".scad"); open(f, "w").write(f'include <{include}>\npart="none";\n{what}\n')
    return subprocess.Popen(["openscad", "-q", "-o", f[:-4] + "stl", *more, f])

def paint_coach(D, c, car, k):
    """Window frames and door edges, which the decals leave out."""
    import cairo
    p = D.Pen(c); black = (.07, .075, .085)
    p.bar(0, LB, 146.5, Z1, (.66, .68, .70))
    for u, z, w, h, r in D.windows(car, k): p.rrect(u, z, w + (1.6 if h < 34 else 3), h + (1.6 if h < 34 else 3), r); p.fill(black)
    for x in D.doors(car):
        for a in (-1, 1): u = (x if k < 0 else LB - x) + a*20.3; p.bar(u-.9, u+.9, 48, 135, black)

def paint_power(D, c, k):
    """The paint of the power car as seen from the side."""
    p = D.Pen(c); X = (lambda x: x) if k < 0 else (lambda x: LP - x); q = lambda pts: p.poly([(X(x), z) for x, z in pts])
    silver, gray, blue = (.655, .67, .70), D.GRAY_SKIRT, D.BLUE
    q([(-5, 0), (143.5, 0), (143.5, 44), (190, 44), (183.5, 141.5), (183.5, 176), (-5, 176)]); p.fill(silver)
    line = [(x, z-1.2) for x, z in D.STRIPE if x < 144]; q([(-5, 0), (-5, line[0][1]), *line, (144, 0)]); p.fill(gray)
    at = D.N._smooth([(x, z) for x, y, z in D.N.BAND]); low = [(x, at(x)[0]) for x in range(33, 184, 3)]; dark_ = [(x, z) for x, y, z in D.N.DARK[1:]]
    q([(20, 74), *low, (205, 148), (232, 156), (262, 161), (300, 163.5), (300, 176), (20, 176)]); p.fill(D.BLUE)                       # behind the cab it goes on as a wave along the roof
    q([*dark_, (183.3, 176), (55, 176), (55, 104)]); p.fill(D.HOOD)
    f = [(X(x), z) for x, z in D.WINDOW_FRAME]; p.poly(f); p.fill(D.FRAME)
    q([(540, 163), (575, 157), (640, 153), (700, 156), (760, 166), (770, 176), (540, 176)]); p.fill(blue)

def prepare(tmp, family):
    sys.dont_write_bytecode = True; sys.path.insert(0, os.path.join(ROOT, "decals"))
    import cairo, decals as D
    def canvas(w, h):
        im = cairo.ImageSurface(cairo.FORMAT_ARGB32, int(w*K), int(h*K)); c = cairo.Context(im)
        o = cairo.FontOptions(); o.set_hint_style(cairo.HINT_STYLE_NONE); o.set_hint_metrics(cairo.HINT_METRICS_OFF); c.set_font_options(o); c.scale(K, K); return im, c
    for car, num, _ in TRAIN:
        for k in (-1, 1):
            im, c = canvas(LP if car == "power" else LB, Z1-Z0); c.translate(0, Z1)
            paint_power(D, c, k) if car == "power" else paint_coach(D, c, car, k)
            D.art(c, car, num, k); im.write_to_png(os.path.join(tmp, f"side_{num}{k:+d}.png"))
        if car == "power":
            im, c = canvas(140, 180); c.translate(70, 180); D.Pen(c).bar(-70, 70, 0, 180, (.655, .67, .70)); D.art_front(D.Pen(c), num); im.write_to_png(os.path.join(tmp, f"front_{num}.png"))
    im, c = canvas(4, 80); c.translate(2, 40); q = D.Pen(c); q.bar(-2, 2, -40, 0, D.GRAY_SKIRT); q.bar(-2, 2, -1.2, 1.2, D.RED); im.write_to_png(os.path.join(tmp, "red_line.png"))      # up from the middle of the line
    json.dump(D.N.RED, open(os.path.join(tmp, "red_line.json"), "w"))
    coach, power = os.path.join(ROOT, "acela.scad"), os.path.join(ROOT, "power.scad"); jobs = []
    glass = "difference() { body(-.9); body(-1.05); translate([-20,-50,0]) cube([400,100,s(82)]); translate([-20,-50,s(124)]) cube([400,100,50]); for (x=[-20,s(Lb)-2]) translate([x,-50,0]) cube([22,100,99]); }"
    pglass = "intersection() { difference() { skinned(.8); skinned(1.05); } union() { inch([72,111],[-37,37],[107,142]); inch([118,149.5],[-80,80],[116,141]); } }"
    loose = lambda k, what: f"translate([0,{k}*7.2,0]) rotate([{-90*k},0,0]) {{ {what} }}"
    hole = "translate([14,-30,s(58)]) cube([250,29.5,60]);"                       # for the look inside: the near wall is taken away over most of its length
    jobs += [scad(tmp, "wheelset", coach, "wheelset(wheel_d);"), scad(tmp, "wheelset_power", power, "wheelset(wheel_d, true);"), scad(tmp, "glass", coach, glass), scad(tmp, "glass_power", power, pglass),
             scad(tmp, "nose", power, "nose();"), scad(tmp, "pan_raised", power, "pan_raised();"), scad(tmp, "rod", coach, "rotate([90,0,0]) translate([0,0,-wheel_gap/2]) hollow_axle();"),
             scad(tmp, "disks", coach, "".join(loose(k, "translate([0,0,4]) hollow_wheel(wheel_d);") for k in (-1, 1))),
             scad(tmp, "screws", coach, "".join(loose(k, "translate([0,0,10]) difference() { union() { cylinder(d=2, h=6); translate([0,0,5.99]) cylinder(d1=5, d2=4.2, h=1.7); }"
                  " for (a=[0,90]) rotate(a) translate([-1.3,-.3,6.9]) cube([2.6,.6,2]); }") for k in (-1, 1))),
             scad(tmp, "one_hook", coach, "coupler_hook(8);")]
    jobs += [scad(tmp, f"shell_cut_{c}", coach, f'type="{c}"; one={"true" if c == "first" else "false"};\ntranslate([0,0,-s(z_sill)]) diag() difference() {{ shell(); {hole} }}') for c in ("first", "cafe")]
    if family:                                    # the other projects' own scripts draw their decals; they run apart from this one because each has a decals.py
        for name, home, args in (("amfleet", AMFLEET, "sys.argv[2], False"), ("m3", M3, "sys.argv[2]"), ("r46", R46, "sys.argv[2], []")):
            f = os.path.join(tmp, name); os.mkdir(f)
            jobs.append(subprocess.Popen([sys.executable, "-B", "-c", f"import sys; sys.path.insert(0, sys.argv[1]); import pictures; pictures.prepare({args})", os.path.join(home, "docs"), f]))
        f = os.path.join(tmp, "r46", "truck.scad"); open(f, "w").write(f'include <{R46}/r46.scad>\npart="none";\ntruck();\n')      # the right way up
        jobs.append(subprocess.Popen(["openscad", "-q", "-o", f[:-4] + "stl", f]))
    if any([j.wait() for j in jobs]): sys.exit("OpenSCAD or one of the other projects' scripts failed")

def main():
    a = sys.argv[1:]; names = [x for x in a if not x.startswith("--")] or list(PICTURES)
    if set(names) - set(PICTURES) or {x for x in a if x.startswith("--")} - {"--draft", "--gpu"}: sys.exit(__doc__)
    if "family" in names and not all(os.path.exists(os.path.join(x, "docs", "pictures.py")) for x in (AMFLEET, M3, R46)):
        if len(names) < len(PICTURES): sys.exit("family needs the Amfleet, M3 and R46 projects in ../amfleet, ../lirr_m3 and ../r46, or their folders in $AMFLEET, $M3 and $R46")
        names.remove("family"); print("Leaving out family: it needs the Amfleet, M3 and R46 projects, see --help")
    with tempfile.TemporaryDirectory() as tmp:
        prepare(tmp, "family" in names)
        # the pictures do not depend on each other: a few at a time, sharing three quarters of the processors
        cores = max(1, (os.cpu_count() or 4)*3//4); lanes = 1 if "--gpu" in a else min(len(names), 3); jobs = []
        for i in range(lanes):
            threads = [] if "--gpu" in a else ["-t", str(max(1, cores//lanes))]
            jobs.append(subprocess.Popen(["blender", "-b", "--factory-startup", *threads, "--python-exit-code", "1", "-P", os.path.abspath(__file__), "--",
                                          tmp, "draft" if "--draft" in a else "final", "gpu" if "--gpu" in a else "cpu", *names[i::lanes]]))
        if any([j.wait() for j in jobs]): sys.exit("Blender failed")

# ================= Under Blender: scenes =================
def render(tmp, draft, cpu, names):
    import bpy, json
    import numpy as np
    from mathutils import Vector
    U = .1                                       # Blender units per mm

    def linear(rgb): return [v/12.92 if v <= .04045 else ((v + .055)/1.055)**2.4 for v in rgb]
    def material(name, rgb, rough=.45, metal=0.):
        m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (*rgb, 1); b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal
        return m
    def painted(name, rgb, png, metal, rough=.38):
        """Bare surface with the paint and decals of the picture png over it."""
        m = material(name, rgb, rough, metal); t = m.node_tree; b = t.nodes["Principled BSDF"]
        uv = t.nodes.new("ShaderNodeUVMap"); uv.uv_map = "art"
        im = t.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.join(tmp, png + ".png"), check_existing=True); im.extension = "CLIP"; t.links.new(uv.outputs[0], im.inputs[0])
        mix = t.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.inputs[6].default_value = (*rgb, 1)
        t.links.new(im.outputs["Alpha"], mix.inputs[0]); t.links.new(im.outputs["Color"], mix.inputs[7]); t.links.new(mix.outputs[2], b.inputs["Base Color"])
        sh = t.nodes.new("ShaderNodeMix"); sh.inputs[2].default_value = metal; sh.inputs[3].default_value = 0
        t.links.new(im.outputs["Alpha"], sh.inputs[0]); t.links.new(sh.outputs[0], b.inputs["Metallic"]); return m
    def glazing(name):
        """Tinted clear sheet, thin enough not to bend the light."""
        m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; new = t.nodes.new
        clear = new("ShaderNodeBsdfTransparent"); clear.inputs[0].default_value = (.50, .54, .57, 1)
        gloss = new("ShaderNodeBsdfGlossy"); gloss.inputs["Roughness"].default_value = .04
        fr = new("ShaderNodeFresnel"); fr.inputs[0].default_value = 1.35; mix = new("ShaderNodeMixShader")
        t.links.new(fr.outputs[0], mix.inputs[0]); t.links.new(clear.outputs[0], mix.inputs[1]); t.links.new(gloss.outputs[0], mix.inputs[2])
        t.links.new(mix.outputs[0], t.nodes["Material Output"].inputs["Surface"]); return m

    def load(path):
        bpy.ops.object.select_all(action="DESELECT"); bpy.ops.wm.stl_import(filepath=path)
        o = bpy.context.selected_objects[0]; v = np.empty(3*len(o.data.vertices)); o.data.vertices.foreach_get("co", v); return o, v.reshape(-1, 3)
    def soft(o, angle=24):                        # the facets of curved surfaces blend, edges stay sharp
        o.data.shade_smooth(); o.data.set_sharp_from_angle(angle=math.radians(angle))
    def store(o, v, at=(0, 0, 0), turned=False):
        """at: where the car's origin goes, in mm. turned: with the restroom end the other way."""
        if turned: v = v*(-1, -1, 1)
        o.data.vertices.foreach_set("co", (v + np.array(at)).ravel()); o.data.update(); o.scale = (U,)*3
    def straight(v, long=LB):                     # the long parts lie at 45 degrees on the bed: turn them back
        r = math.sqrt(.5); return np.stack([r*(v[:, 0]-v[:, 1]) + s(long)/2, r*(v[:, 0]+v[:, 1]), v[:, 2]], 1)
    BARE = linear((.68, .69, .71)); STAINLESS = material("stainless", BARE, .38, .45)
    ENDS, RUBBER, LAMP = material("end wall", linear((.52, .52, .51)), .5, .2), material("rubber", (.018, .018, .02), .6), material("lamp", (.45, .01, .01), .25)
    GREY, DARK, STEEL = material("chassis", (.045, .047, .052), .55), material("truck", (.06, .06, .065), .5), material("wheel", (.45, .43, .41), .35, .8)
    PANTO, COPPER = material("pantograph", (.42, .03, .03), .4), material("coupler", (.05, .052, .058), .5)
    SEAT, WALLS, CARPET = material("seats", linear((.22, .27, .36)), .55), material("walls", linear((.78, .77, .73)), .6), material("carpet", linear((.15, .18, .27)), .8)
    WOOD, BARS, BOOTH = material("wood", linear((.45, .22, .10)), .4), material("steel", linear((.60, .61, .62)), .35, .5), material("booth", linear((.40, .27, .18)), .6)
    GLASS = glazing("glass")
    STL = os.path.join(ROOT, "stl")
    def stl(name): return os.path.join(STL, name + ".stl")
    def paint(o, mats, index): o.data.materials.clear(); [o.data.materials.append(m) for m in mats]; o.data.polygons.foreach_set("material_index", index.astype(np.int32))
    def part(path, mat, fix=lambda v: v, **where):
        o, v = load(path); store(o, fix(v), **where); paint(o, [mat], np.zeros(len(o.data.polygons))); return o
    def faces(o, v):                             # corners, unit normals and middles of the triangles, in prototype inches
        me = o.data; idx = np.empty(3*len(me.polygons), int); me.loops.foreach_get("vertex_index", idx); p = (v[idx]/s(1)).reshape(-1, 3, 3)
        n = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-12)[:, None]; return p, n, p.mean(1)

    TONE = material("tone", linear((.60, .62, .65)), .5, .15)
    def stand(mats, v, o, index, uv=None, **where):
        paint(o, mats, index)
        if uv is not None: o.data.uv_layers.new(name="art").data.foreach_set("uv", uv.ravel())
        store(o, v, **where)
    def side_uv(p, L, far): return np.stack([np.where(far[:, None], L-p[..., 0], p[..., 0])/L, (p[..., 2]-Z0)/(Z1-Z0)], 2)

    def shell(car, num, cut=False, **where):         # cut: with a wall taken away
        o, v = load(os.path.join(tmp, f"shell_cut_{car}.stl") if cut else stl(f"shell_{car}")); v = straight(v); v[:, 2] += s(SILL); p, n, m = faces(o, v)
        far = m[:, 1] > 0; uv = side_uv(p, LB, far); out = (n[:, 1]*m[:, 1] + 60*n[:, 2]*(m[:, 2] > 135) > 0) & (np.hypot(n[:, 1], n[:, 2]) > .3) & ((np.abs(m[:, 1]) > 54) | (m[:, 2] > 147)); uv[~out] = -5
        ix = far.astype(int); e = np.minimum(m[:, 0], LB-m[:, 0]); ix[(e < 3.4) & (np.abs(n[:, 0]) > .3)] = 2; ix[(e < 3) & (np.abs(m[:, 1]) < 27.5) & (m[:, 2] < 141)] = 3
        for a, b in ((109, 201), (862, 953)): ix[(m[:, 0] > a) & (m[:, 0] < b) & (np.abs(m[:, 1]) > 33) & (np.abs(m[:, 1]) < 47.5) & (m[:, 2] > 155.8) & (n[:, 2] < .9)] = 3
        stand([painted(f"side{num}{k}", BARE, f"side_{num}{k:+d}", .45) for k in (-1, 1)] + [ENDS, RUBBER], v, o, ix, uv, **where)
        if not cut: part(os.path.join(tmp, "glass.stl"), GLASS, **where)
    def under(**where):                          # the chassis is printed turned over
        part(stl("chassis"), GREY, lambda v: straight(v)*(1, -1, -1) + (0, 0, s(51)), **where)
    def truck(t=0, kind="", **where):
        q = "_power" if kind else ""; xa, za, piv = ((s(56), 5.83, 11.6) if kind else (s(59), 5.25, 9.6))
        part(stl("truck" + q), DARK, lambda v: v*(1, -1, -1) + (s(t), 0, piv), **where)
        for k in (-1, 1): part(os.path.join(tmp, f"wheelset{q}.stl"), STEEL, lambda v: v + (s(t) + k*xa, 0, za), **where)
    def trucks(**where): truck(159, **where); truck(873, **where)
    HALF = {}
    for car in ("business", "end", "first", "cafe"): o, v = load(stl(f"interior_{car}_front")); HALF[car] = v[:, 0].max(); bpy.data.objects.remove(o)
    LEATHER, TABLE, COUNTER = material("leather", linear((.25, .32, .42)), .4), material("table", linear((.72, .62, .48)), .4), material("counter", linear((.30, .42, .50)), .35)
    def inside(car, apart=0, **where):               # apart: gap between the halves
        for name, dx in (("front", -apart/2), ("rear", HALF[car] + apart/2)):
            o, v = load(stl(f"interior_{car}_{name}")); p, n, m = faces(o, v); x = m[:, 0] + (HALF[car]/s(1) if name == "rear" else 0) + (7.2 if name == "front" else 7.2)*0; z = m[:, 2]
            a, b = {"business": (217, 935), "end": (217, 935), "first": (218, 901), "cafe": (260, 965)}[car]; ix = np.where((x > a) & (x < b), 0, 1)
            if car == "cafe":
                ix[ix == 0] = 5; ix[(x > 262) & (x < 540) & (np.abs(z - 41.2) < 1.2) & (n[:, 2] > .5)] = 4; st = np.zeros(len(x), bool)
                for q in ((273, -22), (298, -15), (352, -10), (382, -8), (412, -8), (467, -12), (496, -17)): st |= np.hypot(x-q[0], m[:, 1]-q[1]) < 8
                ix[st & (z < 31)] = 3; ix[(x > 636) & (m[:, 1] > 30) & (x < 968)] = 6; ix[(x > 590) & (x < 906) & (z > 40) & (n[:, 2] > .9) & (m[:, 1] < 30)] = 4
            else: ix[(ix == 0) & (z > 17) & (z < 28.9) & (np.abs(n[:, 2]) > .6) & (z > 20)] = 4; ix[(ix == 0) & (z > 28) & (z < 28.8)] = 4
            ix[(z < 2.6) & (n[:, 2] > .9)] = 2
            stand([LEATHER, WALLS, CARPET, SEAT, TABLE, COUNTER, BARS], v + (dx, 0, s(51)), o, ix, **where)
    def coach(car, num, cut=False, **where): shell(car, num, cut, **where); under(**where); trucks(**where); inside(car, **where)

    def power_paint(num): return [painted(f"power{num}{k}", BARE, f"side_{num}{k:+d}", .45, .32) for k in (-1, 1)]
    def ahead(p, n, m, uv, ix, x0):                 # faces that look forward or up on nose, hood and cab are painted as seen from ahead
        f = (m[:, 0] >= x0) & (m[:, 0] < 183.2) & (np.abs(n[:, 1]) < .6) & ((n[:, 0] < -.2) | (n[:, 2] > .5) & (m[:, 2] > 150)); f &= (m[:, 2] < 110) | (n[:, 2] > .2)
        ix[f] = 6; uv[f] = np.stack([(70 - p[..., 1])/140, p[..., 2]/180], 2)[f]; return f
    def power_shell(num, nose=0, **where):
        o, v = load(stl("shell_power")); v = straight(v, LP); v[:, 2] += s(SILL); p, n, m = faces(o, v); far = m[:, 1] > 0; uv = side_uv(p, LP, far); ix = far.astype(int); y, z, x = np.abs(m[:, 1]), m[:, 2], m[:, 0]
        ix[(x > 222.5) & (z > 149) & (y < 38.7) & ~((x > 273) & (x < 541))] = 2; ix[(x > 273) & (x < 541) & (z > 146) & (y < 34.2)] = 2; ix[(x > 274) & (x < 540) & (z > 145.5) & (y >= 34) & (y < 54.8)] = 3
        ix[(x > 823) & (np.abs(n[:, 0]) > .3)] = 3; ix[(x > 230) & (x < 262) & (z > 150.5) & (y < 24)] = 4; ix[(x > 560) & (x < 750) & (z > 150.5) & (y < 25)] = 4
        front, cabin = ahead(p, n, m, uv, ix, 70), x < 184; outer = (n[:, 1]*m[:, 1] > 0) & (y > np.interp(x, (80, 120, 184), (40, 46, 50))) | front | (n[:, 2] > .3) & (z > 150)
        ix[(x > 70) & (x < 822) & (z < 142) & ((n[:, 1]*m[:, 1] < -.3*y) | (y < 40)) & (x > 184)] = 5; ix[cabin & ~outer & (z < 164)] = 7
        ribs = (x > 247) & (x < 617) & (z > 78) & (z < 131.6) & (y > 60) & (np.abs(n[:, 0]) > .5); ix[ribs] = 3
        stand(power_paint(num) + [TONE, RUBBER, material("insulator", (.16, .07, .05), .4), ENDS, painted(f"ahead{num}", BARE, f"front_{num}", 0, .3), material("cab inside", (.035, .04, .05), .6)], v, o, ix, uv, **where); soft(o)
        part(os.path.join(tmp, "glass_power.stl"), GLASS, **where); at = where.get("at", (0, 0, 0))
        o, v = load(os.path.join(tmp, "nose.stl")); p, n, m = faces(o, v); far = m[:, 1] > 0; uv = side_uv(p, LP, far); ix = far.astype(int); x, y, z = m[:, 0], np.abs(m[:, 1]), m[:, 2]
        ahead(p, n, m, uv, ix, 0); ix[ix == 6] = 2
        red = json.load(open(os.path.join(tmp, "red_line.json"))); turn = lambda x, y: np.arctan2(np.abs(y), 90-x)      # the red line follows the way around the nose
        at = [turn(a[0], a[1]) for a, _, _ in red]; t = turn(p[..., 0], p[..., 1]); mid = np.interp(t, at, [(a+b)/2 for _, a, b in red])
        f = (p[..., 2].min(1) < 46) & (p[..., 2].max(1) < 66); uv[f] = np.stack([np.full_like(t, .5), .5 + (p[..., 2]-mid)/80/np.interp(t, at, np.linspace(1, 1.25, len(at)))], 2)[f]; ix[f] = 6
        for q in (-23.2, -7.9, 7.9, 23.2): r = np.hypot(p[..., 1]-q, p[..., 2]-94.35).max(1); ix[(r < 4.45) & (x > 45)] = 3; ix[(r < 5) & (x > 45) & (np.abs(n[:, 0]) < .5)] = 5      # lens; its bore
        ix[(x > 41) & (x < 65.5) & (p[..., 2].min(1) > 33) & (p[..., 2].max(1) < 51) & (np.abs(p[..., 1]) < 44.8 + .29*(p[..., 0]-42)).any(1)] = 5; ix[(x > 41) & (np.hypot(p[..., 0]-59.5, p[..., 2]-43.2).max(1) < 3.2) & (np.abs(n[:, 1]) > .8)] = 3; ix[z < 12.9] = 4
        v[:, 0] -= nose; stand(power_paint(num) + [painted(f"ahead{num}", BARE, f"front_{num}", 0, .3), material("lens", linear((.93, .94, .95)), .08, .75), GREY, material("bore", (.05, .055, .06), .4), painted("red line", BARE, "red_line", 0, .3)], v, o, ix, uv, **where); soft(o)
    def power_under(num, **where):
        o, v = load(stl("chassis_power")); v = straight(v, LP)*(1, -1, -1) + (0, 0, s(57.75)); p, n, m = faces(o, v); far = m[:, 1] > 0; uv = side_uv(p, LP, far)
        front = (m[:, 0] < 143) & (m[:, 2] < SILL) & (m[:, 2] > 15.8) & (np.abs(n[:, 0]) < .8); stand(power_paint(num) + [GREY], v, o, np.where(front, far, 2), uv, **where)
    def power_inside(**where): part(stl("interior_power"), WALLS, lambda v: straight(v, LP) + (0, 0, s(57.75)), **where)
    ZPAN = s(150) + 1.7
    def pantograph(place, up=False, **where):         # place 0: in front, its knee forward; 1: behind, its knee to the rear
        x, d = ((626, -1), (679, 1))[place]; part(os.path.join(tmp, "pan_raised.stl") if up else stl("pantograph_down"), PANTO, lambda v: v*(d, 1, 1) + (s(x), 0, ZPAN), **where)
    def engine(num, up=1, **where):               # up: which pantograph is raised; None: neither
        power_shell(num, **where); power_under(num, **where); power_inside(**where)
        for t in (219.8, 642.8): truck(t, "power", **where)
        for i in (0, 1): pantograph(i, i == up, **where)
    def any_car(car, num, up=1, **where): engine(num, up, **where) if car == "power" else coach(car, num, **where)
    def consist(cars=TRAIN, gap=GAP, y=0, up=(None, 1)):
        """The cars from the left, X = 0 at the tip of the first nose. Power cars: which pantograph is up on the first one and on the last one."""
        x = 0
        for i, (car, num, turned) in enumerate(cars):
            L = s(LP if car == "power" else LB); any_car(car, num, up[i > 0], at=(x + (L if turned else 0), y, 0), turned=turned); x += L
            if i < len(cars)-1: part(stl("coupler_bar_5"), COPPER, lambda v: v * (1, -1, -1) + (x + gap/2, y, 11.52))
            x += gap
        return x

    def commuter(num, **where):
        """An M3 as in 2001, after shell(), under(), trucks() and inside() in the M3's docs/pictures.py."""
        LM, HS, z0, z1, t = 1002, 95, 30, 160, os.path.join(tmp, "m3"); shape = json.load(open(os.path.join(t, "shape.json")))
        BACK, OUT = np.array(shape["plan"]).T; ROUND = np.array(shape["plan_s"]); STLM = os.path.join(M3, "stl"); odd = "odd_lav" if num % 2 else "even"
        def halfw(z): return np.interp(z, shape["z"], shape["halfw"])
        o, v = load(os.path.join(STLM, "shell.stl")); v = straight(v, LM); v[:, 2] += s(40); p, n, m = faces(o, v); cab = m[:, 0] < 20.2; far = m[:, 1] > 0
        uv = np.stack([np.where(far[:, None], LM-p[..., 0], p[..., 0])/LM, (p[..., 2]-z0)/(z1-z0)], 2)
        uv[~((n[:, 1]*m[:, 1] > 0) & (np.abs(n[:, 1]) > .5) & (np.abs(m[:, 1]) > halfw(m[:, 2]) - 3.5))] = -5
        w = halfw(p[..., 2])/63; x, y = p[..., 0]/w, np.abs(p[..., 1])/w; flat = (np.abs(m[:, 1])/halfw(m[:, 2])*63 < 59)[:, None]
        way = w*np.where(flat, np.interp(y, OUT, ROUND), np.interp(x, BACK, ROUND) + np.maximum(x - BACK[-1], 0))
        front = np.stack([(HS - np.sign(p[..., 1])*way)/(2*HS), (p[..., 2]-z0)/(z1-z0)], 2); front[(n[:, 0]*(m[:, 0]-40) + n[:, 1]*m[:, 1] <= 0) | (np.abs(n[:, 2]) > .8)] = -5; uv[cab] = front[cab]
        paint(o, [painted(f"m3 {num}{k}", BARE, f"m3/side_lirr01{num}{k:+d}", .45) for k in (-1, 1)] + [painted(f"m3 front {num}", linear((.70, .71, .72)), f"m3/front_lirr01{num}", .1)], np.where(cab, 2, far))
        o.data.uv_layers.new(name="art").data.foreach_set("uv", uv.ravel()); store(o, v, **where); part(os.path.join(t, "glass.stl"), GLASS, **where)
        red = material("m3 tray", (.42, .06, .05), .5); part(os.path.join(STLM, f"chassis_{odd}.stl"), GREY, lambda v: straight(v, LM)*(1, -1, -1) + (0, 0, s(48)), **where)
        o, v = load(os.path.join(STLM, "interior_front.stl")); half = v[:, 0].max(); bpy.data.objects.remove(o)
        part(os.path.join(STLM, "interior_front.stl"), red, lambda v: v + (0, 0, s(48)), **where); part(os.path.join(STLM, f"interior_rear_{odd}.stl"), red, lambda v: v + (half, 0, s(48)), **where)
        for q in (148.7, 862.7):
            part(os.path.join(STLM, "truck.stl"), DARK, lambda v: v*(1, -1, -1) + (s(q), 0, 9.6), **where)
            for k in (-1, 1): part(os.path.join(t, "wheelset.stl"), STEEL, lambda v: v + (s(q + k*51), 0, 4.8), **where)

    def subway(car, num, x0, y0):
        """An R46 car, after shell(), under(), trucks() and inside() in the R46's docs/pictures.py."""
        LS, T46, S46 = 896.5, os.path.join(tmp, "r46"), os.path.join(R46, "stl"); at = (x0, y0, 0); ORANGE = material("orange tray", (.78, .30, .06), .5)
        def turn(v): r = math.sqrt(.5); return np.stack([r*(v[:, 0]+v[:, 1]) + s(LS)/2, r*(v[:, 1]-v[:, 0]), v[:, 2]], 1)
        o, v = load(os.path.join(S46, car + "_shell.stl")); v = turn(v); v[:, 2] += s(34); p, n, m = faces(o, v); me = o.data; me.materials.clear()
        silver = (.40, .41, .43)
        for k in (-1, 1): me.materials.append(painted(f"r46 {num}{k}", silver, f"r46/side{num}{k:+d}", .25, .42))
        if car == "A": me.materials.append(painted("r46 front", silver, "r46/front", .25, .42))
        far = m[:, 1] > 0; index = far.astype(np.int32); z = (p[..., 2]-30)/105
        uv = np.stack([np.where(far[:, None], LS-p[..., 0], p[..., 0])/LS, z], 2)
        uv[~((n[:, 1]*m[:, 1] > 0) & (np.abs(m[:, 1]) > 52) & (np.abs(m[:, 1]) < 58.75) & (np.abs(n[:, 1]) > .8))] = -5
        if car == "A":
            face = (n[:, 0] < -.3) & (m[:, 0] < 40) & (m[:, 0] > 9.75 + m[:, 1]**2/276) & (np.abs(n[:, 2]) < .6)
            index[face] = 2; uv[face] = np.stack([(70-p[..., 1])/140, z], 2)[face]
        me.polygons.foreach_set("material_index", index); me.uv_layers.new(name="art").data.foreach_set("uv", uv.ravel()); store(o, v, at)
        part(os.path.join(S46, "chassis.stl"), GREY, lambda v: turn(v)*(1, -1, -1) + (0, 0, s(46)), at=at)
        part(os.path.join(S46, car + "_interior.stl"), ORANGE, lambda v: turn(v) + (0, 0, s(46)), at=at); part(os.path.join(T46, f"corners_{car}.stl"), ORANGE, at=at)
        for t, way in (((LS-648)/2, 1), ((LS+648)/2, -1)):
            part(os.path.join(T46, "truck.stl"), DARK, lambda v: v*(way, way, 1) + (s(t), 0, 0), at=at)
            for k in (-1, 1): part(os.path.join(T46, "wheelset.stl"), STEEL, lambda v: v + (s(t + k*41), 0, 4.8), at=at)
    def amcoach(car, phase, **where):
        """An Amfleet, after shell(), under(), trucks() and inside() in its docs/pictures.py."""
        LA, z0, z1, t, S = 992, 28, 156, os.path.join(tmp, "amfleet"), os.path.join(AMFLEET, "stl")
        o, v = load(os.path.join(S, f"shell_{car}.stl")); v = straight(v, LA); v[:, 2] += s(43); p, n, m = faces(o, v); far = m[:, 1] > 0
        uv = np.stack([np.where(far[:, None], LA-p[..., 0], p[..., 0])/LA, (p[..., 2]-z0)/(z1-z0)], 2)
        out = (n[:, 1]*m[:, 1] > 0) & (np.abs(n[:, 1]) > .3) & (np.abs(m[:, 1]) > 51) & (m[:, 2] < 122); uv[~out] = -5; e = np.minimum(m[:, 0], LA-m[:, 0]); ix = far.astype(int)
        ix[(e < 4) & (np.abs(n[:, 0]) > .3) & (np.abs(m[:, 1]) > 30.2)] = 2; ix[(e < -.3) & (np.abs(m[:, 1]) < 26) & (m[:, 2] < 137.5)] = 3
        stand([painted(f"am{car}{phase}{k}", BARE, f"amfleet/side_{car}{phase}{k:+d}", .45) for k in (-1, 1)] + [ENDS, RUBBER], v, o, ix, uv, **where); part(os.path.join(t, "glass.stl"), GLASS, **where)
        part(os.path.join(S, f"chassis_{car}.stl"), GREY, lambda v: straight(v, LA)*(1, -1, -1) + (0, 0, s(51.5)), **where)
        o, v = load(os.path.join(S, f"interior_{car}_front.stl")); half = v[:, 0].max(); bpy.data.objects.remove(o)
        for name, dx in (("front", 0), ("rear", half)): part(os.path.join(S, f"interior_{car}_{name}.stl"), SEAT, lambda v: v + (dx, 0, s(51.5)), **where)
        for q in (139, 853):
            part(os.path.join(S, "truck.stl"), DARK, lambda v: v*(1, -1, -1) + (s(q), 0, 9.6), **where)
            for k in (-1, 1): part(os.path.join(t, "wheelset.stl"), STEEL, lambda v: v + (s(q + k*51), 0, 5.25), **where)
    def box(mat, a, b):
        bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object
        o.scale = [U*(q-p) for p, q in zip(a, b)]; o.location = [U*(p+q)/2 for p, q in zip(a, b)]; o.data.materials.append(mat)
    rail, tie = material("rail", (.35, .32, .30), .35, .7), material("tie", (.10, .075, .055), .8)
    def track(x0, x1, y=0, z=0):
        for k in (-1, 1): box(rail, (x0, y+k*8.65-.4, z-2), (x1, y+k*8.65+.4, z)); box(rail, (x0, y+k*8.65-.9, z-2.2), (x1, y+k*8.65+.9, z-1.9))
        for i in range(int((x1-x0)/6.5)): box(tie, (x0+6.5*i+2, y-15, z-4), (x0+6.5*i+4.8, y+15, z-2.2))
    def floor(z):
        bpy.ops.mesh.primitive_plane_add(size=900, location=(0, 0, U*z)); bpy.context.object.data.materials.append(material("floor", (.86, .87, .88), .7))

    def shoot(name, eye, aim, lens, w, h, sun=(-.45, -.75, .75), flat=None, wide=1):
        """flat: width of the picture in mm, for a view without perspective. wide: how much farther away the lights are."""
        sc = bpy.context.scene; cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
        cam.location = [U*v for v in eye]; cam.rotation_euler = (Vector(aim)-Vector(eye)).to_track_quat("-Z", "Y").to_euler()
        cam.data.lens = lens; cam.data.clip_end = 2000
        if flat: cam.data.type = "ORTHO"; cam.data.ortho_scale = U*flat
        for d, power, size in ((sun, 1, 14), ((sun[0]*.3, -sun[1], sun[2]*1.5), .35, 25)):       # key and fill
            l = bpy.data.lights.new("key", "AREA"); l.size = size; o = bpy.data.objects.new("key", l); sc.collection.objects.link(o)
            far = 2.2 if flat else wide; v = Vector(d).normalized()*32*far; o.location = Vector(aim)*U + v; o.rotation_euler = v.to_track_quat("Z", "Y").to_euler(); l.energy = 11000*power*far**2*(.42 if flat else 1)
        wd = bpy.data.worlds.new("w"); sc.world = wd; wd.use_nodes = True; bg = wd.node_tree.nodes["Background"]; bg.inputs[0].default_value = (.93, .96, 1, 1); bg.inputs[1].default_value = .95 if flat else .5
        sc.render.engine = "CYCLES"; sc.cycles.device = "CPU"; pr = bpy.context.preferences.addons["cycles"].preferences
        for t in () if cpu else ("OPTIX", "CUDA", "HIP", "METAL", "ONEAPI"):
            try: pr.compute_device_type = t; pr.get_devices()
            except Exception: continue
            if any(d.type == t for d in pr.devices):
                for d in pr.devices: d.use = d.type == t
                sc.cycles.device = "GPU"; break
        sc.cycles.samples = 40 if draft else 144; sc.cycles.use_denoising = True; sc.cycles.denoising_use_gpu = not cpu; sc.cycles.transparent_max_bounces = 24
        sc.view_settings.view_transform = "Standard"; sc.view_settings.exposure = -.45        # keeps the decal colors true
        sc.render.resolution_x, sc.render.resolution_y = w, h; sc.render.resolution_percentage = 50 if draft else 100
        sc.render.image_settings.file_format = "JPEG"; sc.render.image_settings.quality = 90
        sc.render.filepath = os.path.join(os.environ.get("DRAFTS", os.getcwd()) if draft else HERE, name + ".jpg"); bpy.ops.render.render(write_still=True)

    for name in names:
        bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete()
        if name == "train":
            end = consist(); track(-250, end + 300); floor(-4); shoot(name, (-380, -700, 270), (600, 0, 0), 37, 2800, 1000, wide=3)
        elif name == "nose":
            engine(2033, None); part(stl("coupler_bar_5"), COPPER, lambda v: v * (1, -1, -1) + (s(LP) + GAP/2, 0, 11.52)); coach("first", 3213, at=(s(LP) + GAP, 0, 0)); track(-150, 800); floor(-4)
            shoot(name, (-128, -118, 44), (36, 0, 23), 70, 2000, 1200)
        elif name == "front":                    # from ahead: from a bridge, and from track level
            engine(2033, None); track(-150, 800); floor(-4); shoot(name, (-190, -46, 92), (24, 0, 25), 92, 1400, 1500, sun=(-.7, -.45, .75))
        elif name == "cars":                     # every type from the side, both sides
            rows = [("power", 2033), ("first", 3213), ("business", 3537), ("cafe", 3318), ("end", 3408)]
            for i, (c, num) in enumerate(rows):
                any_car(c, num, 1, at=(0, 0, -76*i)); L = s(LP if c == "power" else LB); any_car(c, num, None, at=(325 + L, 0, -76*i), turned=True)
            bpy.ops.mesh.primitive_plane_add(size=1500, location=(0, U*330, 0), rotation=(math.pi/2, 0, 0)); bpy.context.object.data.materials.append(material("wall", (.86, .87, .88), .8))
            shoot(name, (314, -900, -120), (314, 0, -129), 50, 2600, 1660, sun=(-.35, -.62, .9), flat=650)
        elif name == "power":
            for t in (219.8, 642.8): truck(t, "power")
            power_under(2033, at=(0, 0, 26)); power_inside(at=(0, 0, 58)); power_shell(2033, 22, at=(0, 0, 100)); pantograph(0, at=(0, 0, 122)); pantograph(1, True, at=(0, 0, 122)); floor(-.72)
            shoot(name, (-190, -470, 210), (112, 0, 84), 60, 1800, 1500)
        elif name == "coach":
            trucks(); under(at=(0, 0, 24)); inside("business", apart=10, at=(0, 0, 54)); shell("business", 3537, at=(0, 0, 96)); floor(-.72); shoot(name, (-60, -560, 215), (150, 0, 66), 58, 1800, 1200)
        elif name == "interior":                 # from the back: First, Business, End Business, Cafe
            for i, c in enumerate(("first", "business", "end", "cafe")): inside(c, at=(0, 63-42*i, 0))
            floor(s(51)-.8); shoot(name, (40, -330, 330), (148, -4, 14), 45, 2200, 1200)
        elif name == "cutaway":
            coach("cafe", 3318, cut=True); track(-150, 450); floor(-4); shoot(name, (60, -260, 120), (146, 0, 20), 50, 2200, 1000)
        elif name == "couplers":                 # the bars, a pair of detachable ones coupled, and one lifted out
            for i, g in enumerate((5, 8, 11)): part(stl(f"coupler_bar_{g}"), COPPER, at=(-2, 26-13*i, 0))      # lying as printed, so the screw heads' side is up
            h = os.path.join(tmp, "one_hook.stl"); blue = material("blue", (.05, .16, .42), .5)
            part(h, COPPER, at=(0, -18, 0)); part(h, blue, at=(0, -18, 0), turned=True); part(h, COPPER, at=(33, 6, 0)); part(h, blue, at=(33, 6, 8), turned=True); floor(-.05)
            shoot(name, (-14, -90, 76), (14, 0, 2), 51, 1400, 900)
        elif name == "pantographs":
            engine(2033, 1); track(-150, 450); floor(-4); shoot(name, (96, -118, 104), (193, 0, 50), 52, 1600, 1100)
        elif name == "truck":                    # coach, power car, and a wheelset that screws together, taken apart
            truck(at=(-28, 8, 0)); truck(0, "power", at=(24, 8, 0)); floor(-.72)
            for f, mat in (("rod", DARK), ("disks", STEEL), ("screws", STEEL)): part(os.path.join(tmp, f + ".stl"), mat, at=(62, 4, 5.25))
            shoot(name, (-12, -175, 92), (7, 5, 3), 50, 1800, 800)
        elif name == "joint":                    # the chassis in two pieces, upside down as when they are put together
            for half, dx, mat in (("front", -8, material("one half", (.13, .20, .32), .55)), ("rear", 8, material("other half", (.30, .31, .33), .55))): part(stl("chassis_" + half), mat, straight, at=(-s(476) + dx, 0, 0))
            part(stl("splice"), material("plate", (.42, .20, .05), .5), at=(0, 24, 20)); floor(-.05); shoot(name, (-30, -86, 112), (0, 9, 7), 48, 1600, 1000)
        elif name == "family":                   # all four projects, as in about 2001
            consist(TRAIN[:4], y=-78, up=(1, None)); amcoach("short", 5, at=(24, -26, 0)); amcoach("cafe", 5, at=(24 + s(1024) + 1, -26, 0))
            commuter(9821, at=(-30, 26, 0)); commuter(9822, at=(-30 + 2*s(1002 + 8.7) + 1, 26, 0), turned=True)
            subway("A", 6194, -40, 78); subway("B", 6195, s(896.5) - 37, 78)
            for y in (-78, -26, 26, 78): track(-450, 1100, y)
            floor(-4); shoot(name, (-330, -260, 130), (22, -14, 12), 50, 2200, 1100)

if __name__ == "__main__":
    if "bpy" in sys.modules or "--" in sys.argv:
        a = sys.argv[sys.argv.index("--")+1:]; render(a[0], a[1] == "draft", a[2] == "cpu", a[3:])
    else: main()
