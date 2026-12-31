#!/usr/bin/env python3
"""Waterslide decals for the Acela Express as delivered, 2000 to about 2002, HO 1:87.1.

    python3 decals/decals.py                    # all eight cars of one real train. Needs pycairo
    python3 decals/decals.py cafe 3316          # one car: power, first, business, end or cafe, and its number

Writes decals/Acela_<car>_<number>.pdf, four US Letter pages, to print at 100%:
1 for clear film, 2 for white film, 3 where everything goes, 4 painting and order of work.

Drawing units are prototype inches. u runs from left to right along a side as you look at it, z is the height above the rail.
All lettering is drawn as outlines, so the PDF does not depend on fonts. The drawing functions are those of the Amfleet project.
"""
import math, os, re, sys
import cairo

HERE = os.path.dirname(os.path.abspath(__file__))
MM = 72 / 25.4
SCALE = 87.1
IN = 72 / SCALE                                   # one prototype inch, in points


def scad(name, path):
    """A plain number or list from the models, so that the decals cannot drift away from the shell."""
    return eval(re.search(rf"\b{name}\s*=\s*([-\d.,\[\]\s]+);", open(os.path.join(HERE, "..", path)).read())[1])


LB, LP, SILL = scad("Lb", "acela.scad"), scad("Lp", "power.scad"), scad("z_sill", "shared.scad")
DOUBLES, DBL_W, WIN_Z, DOOR_X, DOOR_W = scad("doubles", "acela.scad"), 68.7, scad("win_z", "acela.scad"), 47, 38
TRAIN = [("power", 2033), ("first", 3213), ("business", 3537), ("business", 3529), ("cafe", 3318), ("business", 3552), ("end", 3408), ("power", 2027)]      # Trainset 13, from the First class end
NAMES = {"power": "Power car", "first": "First class", "business": "Business class", "end": "End Business class", "cafe": "Cafe car"}

RED, INK, WHITE, SLATE = (.78, .08, .14), (.07, .07, .08), (1, 1, 1), (.24, .27, .32)
TEAL, NAVY, GREEN, DARK, GOLD = (.0, .43, .56), (.12, .17, .36), (.20, .62, .20), (.06, .28, .48), (.96, .68, .22)
WORD, SKY, DEEP = (.14, .22, .40), (.05, .68, .86), (.02, .32, .55)
SILVER, GRAY, GLASS = (.80, .81, .82), (.30, .32, .35), (.22, .25, .28)
FONT = "Lato"                                     # nearest free font to the lettering of the real train


# ---- Pen ----
class Pen:
    def __init__(s, c, f=lambda x, z: (x, z)): s.c, s.f = c, f
    def poly(s, pts, close=True):
        for i, p in enumerate(pts):
            h, v = s.f(*p); (s.c.line_to if i else s.c.move_to)(h, -v)
        if close: s.c.close_path()
    def fill(s, col): s.c.set_source_rgb(*col); s.c.fill()
    def stroke(s, col=INK, w=.5): s.c.set_source_rgb(*col); s.c.set_line_width(w); s.c.stroke()
    def rrect(s, x, z, w, h, r=0): s.poly(fillet([(x-w/2, z-h/2, r), (x+w/2, z-h/2, r), (x+w/2, z+h/2, r), (x-w/2, z+h/2, r)]))
    def box(s, x, z, w, h, col, r=0): s.rrect(x, z, w, h, r); s.fill(col)
    def bar(s, x0, x1, z0, z1, col): s.poly([(x0, z0), (x1, z0), (x1, z1), (x0, z1)]); s.fill(col)
    def line(s, pts, col=INK, w=.5): s.poly(pts, False); s.stroke(col, w)
    def text(s, x, z, h, txt, col, font=FONT, bold=True, align=.5, width=None, slant=0, squeeze=1):
        """Outlined text with capitals h inches tall, z at their middle. width: squeeze or stretch to that."""
        c = s.c; c.save(); a, b = s.f(x, z); c.translate(a, -b)
        c.select_font_face(font, cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD if bold else cairo.FONT_WEIGHT_NORMAL)
        c.set_font_size(h / .72); e = c.text_extents(txt); c.transform(cairo.Matrix(1, 0, -slant, 1, 0, 0))
        c.scale(width / e.width if width else squeeze, 1); c.move_to(-e.width*align - e.x_bearing, h/2); c.text_path(txt); c.restore()
        c.set_source_rgb(*col); c.fill()


def fillet(pts):
    """Polygon with rounded corners, from (x, y, radius)."""
    out = []
    for i, (x, y, r) in enumerate(pts):
        (ax, ay, _), (bx, by, _) = pts[i-1], pts[(i+1) % len(pts)]
        la, lb = math.hypot(ax-x, ay-y), math.hypot(bx-x, by-y)
        ux, uy, vx, vy = (ax-x)/la, (ay-y)/la, (bx-x)/lb, (by-y)/lb
        cosv = ux*vx + uy*vy
        if r <= 0 or abs(cosv) > .9999: out.append((x, y)); continue
        half = math.acos(cosv)/2; d = min(r/math.tan(half), la/2, lb/2); r = d*math.tan(half)
        m = math.hypot(ux+vx, uy+vy); cx, cy = x + (ux+vx)/m*r/math.sin(half), y + (uy+vy)/m*r/math.sin(half)
        a0, a1 = math.atan2(y+uy*d-cy, x+ux*d-cx), math.atan2(y+vy*d-cy, x+vx*d-cx)
        da = (a1-a0+math.pi) % (2*math.pi) - math.pi
        out += [(cx + r*math.cos(a0+da*k/8), cy + r*math.sin(a0+da*k/8)) for k in range(9)]
    return out


def loop(p, n=8):
    """Closed smooth curve through the points (Catmull-Rom)."""
    m = len(p); out = []
    for i in range(m):
        a, b, c, d = p[i-1], p[i], p[(i+1) % m], p[(i+2) % m]
        for k in range(n):
            t = k/n; out.append(tuple(.5*(2*b[j] + (c[j]-a[j])*t + (2*a[j]-5*b[j]+4*c[j]-d[j])*t*t + (3*b[j]-a[j]-3*c[j]+d[j])*t**3) for j in (0, 1)))
    return out


# ---- Leaves of the coaches: outlines traced from the elevations in the data sheet, u from the left end of the side as drawn ----
LEAVES = {
    ("business", -1): [
        (TEAL, [(30, 116.8), (48, 132.6), (74, 120.9), (89, 105.0), (92, 93.3), (80, 91.6), (60, 99.2), (33, 113.8)]),
        (TEAL, [(131, 55.2), (139, 64.0), (160, 74.0), (177, 76.3), (177, 69.9), (166, 58.2), (148, 51.7)]),
        (TEAL, [(922, 69.9), (923, 81.6), (935, 105.0), (958, 122.6), (988, 130.2), (1010, 128.5), (1008, 118.5), (988, 108.0), (958, 78.7), (929, 65.2)])],
    ("business", 1): [
        (TEAL, [(31, 113.8), (35, 125.7), (48, 131.7), (71, 122.7), (87, 104.9), (92, 92.9), (79, 92.9), (56, 101.9), (35, 110.8)]),
        (TEAL, [(914, 69.1), (916, 81.0), (931, 107.8), (951, 125.7), (980, 131.7), (1001, 129.9), (1001, 121.0), (980, 110.8), (951, 78.0), (922, 65.5)])],
    ("end", 1): [
        (TEAL, [(61, 90.7), (69, 105.9), (81, 108.9), (102, 99.8), (123, 81.6), (134, 63.4), (129, 59.2), (99, 63.4), (72, 75.5)]),
        (TEAL, [(806, 75.5), (817, 78.6), (835, 74.3), (851, 54.3), (847, 50.1), (829, 56.1), (814, 66.4)]),
        (TEAL, [(912, 69.5), (915, 84.7), (929, 112.0), (956, 129.0), (991, 132.6), (1000, 127.1), (994, 116.8), (968, 105.9), (938, 75.5), (918, 65.2)])],
    ("first", -1): [
        (DARK, [(33, 107.7), (37, 119.9), (55, 129.0), (90, 133.8), (122, 135.0), (126, 130.2), (116, 121.7), (90, 113.8), (55, 108.9)]),
        (GOLD, [(149, 119.2), (156, 121.1), (169, 109.5), (166, 107.1), (159, 110.8)]),
        (GOLD, [(952, 101.6), (967, 107.7), (981, 104.7), (989, 92.5), (987, 83.4), (973, 86.5), (961, 93.8)]),
        (DARK, [(781, 71.3), (787, 80.4), (839, 86.5), (891, 101.6), (938, 115.0), (972, 118.6), (974, 110.8), (961, 95.6), (926, 74.3), (880, 54.9), (845, 48.8), (804, 56.1)]),
        (NAVY, [(950, 100), (962, 107), (973, 108), (969, 101), (961, 95.2)])],
    ("cafe", -1): [
        (GREEN, [(236, 82.2), (245, 87.4), (256, 88.5), (263, 80.4), (259, 73.5), (249, 70.6)]),
        (TEAL, [(31, 110.4), (56, 121.9), (120, 123.6), (172, 119.0), (201, 108.1), (236, 86.2), (252, 66.0), (250, 54.5), (230, 52.8), (172, 63.2), (114, 75.8), (67, 87.4), (35, 98.9)]),
        (NAVY, [(224, 74.7), (236, 82.2), (245, 78.4), (248, 71.8), (239, 69.5)]),
        (NAVY, [(387, 67.8), (396, 70.1), (413, 62.0), (409, 56.2), (398, 57.4)]),
        (TEAL, [(605, 54.5), (604, 66.0), (617, 77.0), (672, 81.6), (676, 106.4), (684, 111.0), (691, 105.2), (693, 82.7), (735, 80.4), (730, 71.8), (701, 60.3), (655, 53.4)]),
        (TEAL, [(906, 63.2), (905, 74.7), (917, 100.6), (940, 120.8), (969, 126.5), (995, 126.5), (998, 119.6), (989, 112.1), (972, 106.4), (946, 77.6), (917, 60.9)])],
}
NUMBERS = {("business", -1): (197, 856, 521), ("business", 1): (193, 819, 516), ("end", 1): (113, 796, 516), ("first", -1): (197, 832, 514), ("cafe", -1): (221, 832, 513)}      # car number twice, Amtrak
WORDS = {("business", -1): [(45, 122, "Businessclass"), (988, 122.5, "Businessclass")], ("business", 1): [(46, 122, "Businessclass"), (984, 124, "Businessclass")],
         ("end", 1): [(983, 123.5, "Businessclass")], ("first", -1): [(48, 122.5, "Firstclass"), (921, 104, "Firstclass")], ("cafe", -1): []}
# The data sheet shows only one side of the First class, Cafe and End cars: the other is taken to be its mirror image
def side(car, k):
    if (car, k) in LEAVES: return LEAVES[car, k], NUMBERS[car, k], WORDS[car, k]
    m = lambda u: LB - u; n = NUMBERS[car, -k]
    return [(c, [(m(u), z) for u, z in p[::-1]]) for c, p in LEAVES[car, -k]], (m(n[1]), m(n[0]), m(n[2])), [(m(u), z, t) for u, z, t in WORDS[car, -k]]


def windows(car, k):
    """Middles and widths of the windows as you look at the side, those in the doors last: u, z, width, height."""
    from subprocess import run
    if not hasattr(windows, "all"):
        t = open(os.path.join(HERE, "..", "acela.scad")).read(); windows.all = {}
        for c in ("business", "end", "first", "cafe"):
            for s in (-1, 1):
                row = re.search(r"function singles\(k\)(.*?);", t, re.S)[1]
                lists = re.findall(r"\(k<0 \? (\[[\d.,]+\]) : (\[[\d.,]+\])\)", row); i = {"business": 0, "end": 1, "first": 2, "cafe": 3}[c]
                sg = eval(lists[i][0 if s < 0 else 1]); wide = DOUBLES if c in ("business", "end") else [x-3 for x in DOUBLES if x < 880]
                windows.all[c, s] = [(x, 26) for x in sg + ([] if c in ("business", "end") else [876.5])] + [(x, DBL_W) for x in wide]
    at = lambda x: x if k < 0 else LB - x
    z, h = sum(WIN_Z)/2, WIN_Z[1] - WIN_Z[0]
    return [(at(x), z, w, h, 8) for x, w in windows.all[car, k]] + [(at(x), 104, 21, 36, 7) for x in doors(car, 1.5)]
def doors(car, in_=0): return [DOOR_X - in_] + ([] if car in ("first", "end") else [LB - DOOR_X + in_])


# ---- The Acela logo, three feathers in a square of 1, leading to the right, traced from the photo of 2030 ----
FEATHERS = [
    [(-.498, .536), (-.411, .548), (-.209, .486), (.009, .371), (.227, .215), (.414, .044), (.502, -.097), (.483, -.252), (.424, -.424), (.321, -.548), (.221, -.542), (.072, -.430),
     (.227, -.414), (.358, -.352), (.421, -.252), (.408, -.165), (.371, -.159), (.312, -.065), (.134, .059), (-.084, .215), (-.302, .324), (-.495, .396)],
    [(-.405, .221), (-.178, .193), (.04, .121), (.227, .028), (.34, -.075), (.321, -.159), (.243, -.184), (.072, -.178), (-.115, -.143), (-.234, -.097)],
    [(-.153, -.19), (.04, -.221), (.227, -.215), (.346, -.165), (.358, -.221), (.327, -.283), (.243, -.33), (.103, -.361), (-.016, -.371)]]
def logo(p, x, z, w, f=1):
    """w wide; f = 1 leads to the right, -1 to the left."""
    c = p.c; a, b = p.f(x, z); g = cairo.LinearGradient(a - f*.35*w, -b, a + f*.5*w, -b + .30*w); g.add_color_stop_rgb(0, *SKY); g.add_color_stop_rgb(.55, .03, .58, .78); g.add_color_stop_rgb(1, *DEEP)
    for q in FEATHERS: p.poly([(x + f*u*w, z + v*w) for u, v in q])
    c.set_source(g); c.fill()
def acela(p, x, z, w, h):
    """The word: w wide; h the height that capitals would have. The small letters are .7 of it."""
    p.text(x, z, h, "acela", WORD, width=w)
def amtrak(p, x, z, h): p.text(x, z, h, "Amtrak", RED, "Nimbus Sans", squeeze=.92)


# The red stripe. On the power car it falls away toward the nose: x from the nose, and the middle of the stripe
STRIPE = [(-1, 25), (7, 25.6), (25, 30), (62, 35.8), (95, 39.3), (143, 42.5), (160, 42.5), (LP, 42.5)]


def art(c, car, num, k, stripes=True):
    """Everything on one side, for the pictures and the placing plan. k = -1 is the side with X = 0 at its left."""
    p = Pen(c)
    if car == "power": return art_power(p, num, k, stripes)
    leaves, (n0, n1, am), words = side(car, k)
    c.save(); c.set_fill_rule(cairo.FILL_RULE_EVEN_ODD); p.rrect(LB/2, 90, LB+20, 200)
    for u, z, w, h, r in windows(car, k): p.rrect(u, z, w+.8, h+.8, r)
    c.clip(); c.set_fill_rule(cairo.FILL_RULE_WINDING)
    for col, q in leaves: p.poly(loop(q)); p.fill(col)
    c.restore()
    for u, z, t in words: p.text(u, z + 3.5*(z < 125 and u > 0 and (u < 70 or u > LB-70)), 3.2, t, WHITE, bold=True, width=27 if len(t) > 10 else 21 if u < 70 or u > LB-70 else 40)
    for u in (n0, n1): p.text(u, 125.5, 5.4, str(num), SLATE)
    amtrak(p, am, 54.5, 6.2)
    if stripes: p.bar(2, LB-2, SILL, SILL+3, RED)


def art_power(p, num, k, stripes=True):
    f = -1 if k < 0 else 1; X = lambda x: x if k < 0 else LP - x      # f: which way the nose is
    logo(p, X(674), 94, 84, f); acela(p, X(739), 74, 90, 26)
    logo(p, X(160), 97, 23.5, f); acela(p, X(155), 83, 41, 12)
    p.text(X(312), 60, 16.5, str(num), SLATE, bold=False, width=51); p.text(X(260), 55.5, 8, "F", SLATE, bold=False)
    amtrak(p, X(434), 57, 7.4)
    if stripes:
        pts = [(X(x), z) for x, z in STRIPE]; c = p.c; c.set_line_join(cairo.LINE_JOIN_ROUND); p.poly(pts, False); p.stroke(RED, 3)


# ---- Sheets ----
def new_page(c, w, h): c.get_target().set_size(w*MM, h*MM)
def at(c, x, y, f):
    """f(pen) draws in prototype inches around (x, y) mm from the top left."""
    c.save(); c.translate(x*MM, y*MM); c.scale(IN, IN); f(Pen(c)); c.restore()
def say(c, x, y, txt, size=7, bold=False, col=(.35, .35, .38), align=0):
    c.select_font_face("Nimbus Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD if bold else cairo.FONT_WEIGHT_NORMAL); c.set_font_size(size)
    c.move_to(x*MM - align*c.text_extents(txt).x_advance, y*MM); c.text_path(txt); c.set_source_rgb(*col); c.fill()
def ruler(c, x, y):
    c.set_source_rgb(0, 0, 0); c.set_line_width(.5)
    for i in range(101):
        c.move_to((x+i)*MM, y*MM); c.line_to((x+i)*MM, (y - (3.2 if i % 10 == 0 else 2.2 if i % 5 == 0 else 1.4))*MM)
    c.stroke(); c.move_to(x*MM, y*MM); c.line_to((x+100)*MM, y*MM); c.stroke()
    say(c, x, y+3, "0", 5.5); say(c, x+50, y+3, "50", 5.5, align=.5); say(c, x+100, y+3, "100 mm: must measure 100 mm", 5.5)


def groups(leaves):
    """Leaves that overlap go on one decal."""
    box = lambda q: (min(u for u, _ in q), max(u for u, _ in q), min(z for _, z in q), max(z for _, z in q)); out = []
    for col, q in leaves:
        b = box(q)
        for g in out:
            if any(b[0] < x[1] and x[0] < b[1] and b[2] < x[3] and x[2] < b[3] for x in (box(r) for _, r in g)): g.append((col, q)); break
        else: out.append([(col, q)])
    return [(g, (min(box(q)[0] for _, q in g), max(box(q)[1] for _, q in g), min(box(q)[2] for _, q in g), max(box(q)[3] for _, q in g))) for g in out]


def sheet(car, num, path):
    s = cairo.PDFSurface(path, 279.4*MM, 215.9*MM); c = cairo.Context(s)
    s.set_metadata(cairo.PDFMetadata.TITLE, f"Acela Express {NAMES[car]} {num}: HO decals")
    head = f"ACELA EXPRESS  {NAMES[car].upper()}  {num}    HO 1:87.1    print at 100%"
    # 1: clear film
    say(c, 12, 14, f"1  CLEAR FILM    {head}", 9, True, INK)
    say(c, 12, 23, "R  red stripe, along the bottom edge of the body on both sides: " + ("two for each side, and spares. Bend it down along the nose" if car == "power" else "two for each side, and spares"))
    for i in range(6): at(c, 12, 28+i*4, lambda p: p.bar(0, 245/25.4*SCALE if i < 2 else 160/25.4*SCALE, -1.5, 1.5, RED))
    y = 60
    if car == "power":
        say(c, 12, y, "N  number and F, one pair for each side"); say(c, 150, y, "A  Amtrak: one for each side, and one for the nose; spares")
        for i in range(3): at(c, 24+i*38, y+8, lambda p: (p.text(0, 0, 16.5, str(num), SLATE, bold=False, width=51), p.text(46, -4.5, 8, "F", SLATE, bold=False)))
        for i in range(5): at(c, 158+i*18, y+8, lambda p: amtrak(p, 0, 0, 7.4))
        say(c, 12, y+22, "W  the word acela: large for the rear, small for the cab, one of each for each side; spares")
        for i in range(3): at(c, 28+i*40, y+34, lambda p: acela(p, 0, 0, 90, 26)); at(c, 150+i*22, y+34, lambda p: acela(p, 0, 0, 41, 12))
    else:
        say(c, 12, y, "N  car numbers: two for each side, two spare"); say(c, 150, y, "A  Amtrak: one for each side; spares")
        for i in range(6): at(c, 18+i*16, y+7, lambda p: p.text(0, 0, 5.4, str(num), SLATE))
        for i in range(5): at(c, 158+i*18, y+7, lambda p: amtrak(p, 0, 0, 6.2))
    ruler(c, 12, 200); c.show_page()
    # 2: white film
    say(c, 12, 14, f"2  WHITE FILM    {head}", 9, True, INK); say(c, 12, 20, "Cut out along the edge of the colors. The windows are left white: cut them out, or cut there once the decal is dry.")
    if car == "power":
        say(c, 12, 30, "L  logo, large, for the rear: one leads to the left, one to the right"); say(c, 150, 30, "S  logo, small, for the cab, with spares")
        for i, f in enumerate((-1, 1)): at(c, 32+i*40, 52, lambda p: logo(p, 0, 0, 84, f))
        for i in range(4): at(c, 160+i*14, 40, lambda p: logo(p, 0, 0, 23.5, (-1, 1)[i % 2]))
        say(c, 12, 82, "H  number for the hood over the windshield, white on dark blue: cut close"); 
        for i in range(3): at(c, 30+i*36, 93, lambda p: (p.box(0, 0, 62, 24, (.10, .15, .26), 3), p.text(0, 0, 13.5, str(num), WHITE, bold=False, width=44)))
        at(c, 0, 0, lambda p: None)
    else:
        y = 26
        for k in (-1, 1):
            leaves, _, words = side(car, k); x = 12; tall = 0
            say(c, 12, y+2, "Side with the restrooms at its left end" if k < 0 else "Side with the restrooms at its right end", 7, True, INK)
            for i, (g, (u0, u1, z0, z1)) in enumerate(groups(leaves)):
                w, h = (u1-u0+4)*25.4/SCALE, (z1-z0+4)*25.4/SCALE
                if x + w > 265: x = 12; y += tall + 9; tall = 0
                def one(p):
                    p.c.save(); p.c.translate(-u0+2, z1+2)
                    p.c.save(); p.c.set_fill_rule(cairo.FILL_RULE_EVEN_ODD); p.rrect(LB/2, 90, LB+20, 200)
                    for u, z, ww, hh, r in windows(car, k): p.rrect(u, z, ww+.8, hh+.8, r)
                    p.c.clip(); p.c.set_fill_rule(cairo.FILL_RULE_WINDING)
                    for col, q in g: p.poly(loop(q)); p.fill(col)
                    p.c.restore()
                    for u, z, t in words:
                        if u0 < u < u1: p.text(u, z + 3.5*(z < 125 and (u < 70 or u > LB-70)), 3.2, t, WHITE, width=27 if len(t) > 10 else 21 if u < 70 or u > LB-70 else 40)
                    p.c.restore()
                at(c, x, y+6, one); say(c, x, y+5, f"{'LR'[k > 0]}{i+1}", 7, True, INK); x += w + 9; tall = max(tall, h)
            y += tall + 14
    ruler(c, 12, 200); c.show_page()
    # 3: where everything goes, at 82% of the model's size
    say(c, 12, 14, f"3  WHERE EVERYTHING GOES    ACELA EXPRESS  {NAMES[car].upper()}  {num}    not to scale", 9, True, INK)
    L = LP if car == "power" else LB; q = 250 / (L*25.4/SCALE)
    for i, k in enumerate((-1, 1)):
        c.save(); c.translate(14*MM, (78 + i*75)*MM); c.scale(IN*q, IN*q); p = Pen(c)
        if car == "power":
            fx = (lambda x: x) if k < 0 else (lambda x: L-x)
            top = [(0, 34), (3, 43), (15, 61), (37, 87), (66, 109), (96, 130), (126, 149), (150, 162), (170, 168), (190, 169), (222, 166), (274, 166), (274, 172), (540, 172), (540, 166), (770, 166), (800, 157), (L, 155)]
            p.poly([(fx(x), z) for x, z in top + [(L, 41), (143, 41), (120, 20), (40, 14), (12, 17), (0, 28)]]); p.fill(SILVER)
            p.poly([(fx(x), z) for x, z in [(30, 78), (66, 109), (96, 130), (126, 149), (150, 162), (170, 168), (222, 166), (182, 141.5)]]); p.fill((.12, .22, .45))
            p.poly([(fx(x), z) for x, z in [(114, 123), (112.5, 130), (118, 135.5), (141, 142), (146, 134)]]); p.fill(GLASS)
            p.rrect(fx(218.5), 95, 22, 75, 2); p.stroke(GRAY, .6); p.rrect(fx(432), 105, 368, 52); p.stroke(GRAY, .6)
            for a, b in ((291, 568), (718, L)): p.bar(fx(a), fx(b), 20, 41, GRAY)
        else:
            p.bar(0, L, SILL, 155, SILVER)
            for a, b in ((2, 76), (242, 790), (956, L-2)): p.bar(a, b, 20, SILL, GRAY)
            for x in doors(car): p.rrect(x if k < 0 else L-x, 93, DOOR_W, 84.5, 5); p.stroke(GRAY, .6)
            for u, z, w, h, r in windows(car, k): p.box(u, z, w, h, GLASS, r)
        art(c, car, num, k); c.restore()
        say(c, 14, 78 + i*75 + 5, ("The nose at the left" if k < 0 else "The nose at the right") if car == "power" else "The restrooms at the left end" if k < 0 else "The restrooms at the right end")
    y = 178
    for t in (["The two halves of the red stripe meet on a panel joint. It lies just above the seam between shell and chassis; on the nose it runs on down along the gray paint.",
               "The number H goes on the hood over the windshield, in the middle, about 3 mm above the glass. One Amtrak goes on the nose, just below the joint of the hatch."] if car == "power" else
              ["The red stripe lies along the bottom edge of the body, just above the seam between shell and chassis." + (" The number stands above the windows near both ends, Amtrak low in the middle."),
               {"business": "Both sides after the data sheet of 2001.", "end": "The side with the restrooms at its right end is after the data sheet of 2001; the other one is taken to be its mirror image.",
                "first": "The side with the restrooms at its left end is after the data sheet of 2001; the other one is taken to be its mirror image.",
                "cafe": "The side with the restrooms at its left end is after the data sheet of 2001; the other one is taken to be its mirror image."}[car]]):
        say(c, 14, y, t, 7.5); y += 5
    c.show_page()
    # 4: painting
    say(c, 12, 14, f"4  PAINTING AND ORDER OF WORK    ACELA EXPRESS  {NAMES[car].upper()}  {num}", 9, True, INK)
    lines = [("Colors", None), ("Body", "stainless steel, dull silver: aluminum with a little gray. The nose and cab of the power car are painted silver, a little lighter and smoother"),
             ("Skirts, trucks, underfloor", "dark gray"), ("Window frames, door edges, ends", "very dark gray, nearly black")]
    lines += ([("Cab", "dark blue band from the headlights back around the cab and up onto the roof; the hood, and the area around windshield and side windows, very dark blue-gray"),
               ("Belly in front of the front truck", "silver above the red stripe, gray below it: the stripe falls from the seam to the lower edge of the nose"),
               ("Roof", "fairings silver with a wave of dark blue along the top; the open part light gray; insulators brown; pantographs red with black strips"),
               ("Lights", "headlights and ditch lights: silver bores, a drop of clear varnish on each lens")] if car == "power" else
              [("Roof", "light gray, grilles of the air conditioning black"), ("Inside", {"first": "seats blue-gray leather, tables with a light top", "cafe": "counters blue-gray and wood, stools dark blue"}.get(car, "seats dark blue-gray, tables with a light top") + ", carpet dark blue, walls light gray")])
    lines += [("", None), ("Order of work", None), ("1", "Paint. Let it dry for two days. Gloss varnish where decals go"), ("2", "Print pages 1 and 2 at 100% and check the ruler: it must measure 100 mm"),
              ("3", "Seal ink-jet prints with clear varnish"), ("4", "White film first: " + ("logos, then the words that go with them" if car == "power" else "the leaves. Slide them into place against windows and doors, then cut along the door joints")),
              ("5", "Then the red stripe, the numbers, and Amtrak"), ("6", "Setting solution over ribs and joints, matt or satin varnish, then the glazing: clear sheet from inside")]
    y = 26
    for a, b in lines:
        if b is None: y += 2; say(c, 12, y, a, 9, True, INK)
        else: say(c, 12, y, a, 8, True, INK); say(c, 70, y, b[:125].rsplit(" ", 1)[0] if len(b) > 125 else b, 8); 
        if b and len(b) > 125: y += 4.5; say(c, 70, y, b[len(b[:125].rsplit(" ", 1)[0])+1:], 8)
        y += 6.5
    say(c, 12, 200, "These are drawings made for this model, after photographs and a data sheet. Amtrak and Acela are trademarks of Amtrak; this project has no connection with it.", 6.5)
    c.show_page(); s.finish()


if __name__ == "__main__":
    a = sys.argv[1:]
    todo = [(a[0], int(a[1]))] if len(a) == 2 and a[0] in NAMES else TRAIN if not a else sys.exit(__doc__)
    for car, num in todo:
        f = os.path.join(HERE, f"Acela_{car}_{num}.pdf"); sheet(car, num, f); print(f)
