#!/usr/bin/env python3
"""Labeled drawings of both chassis, both trucks, and the power car's roof, drawn from the exported STLs.

    python3 docs/chassis_labels.py      # needs numpy and pycairo; writes docs/chassis_labels.pdf

Positions are prototype inches, on the coaches from the restroom end, on the power car from the tip of the nose, as in equipment() in acela.scad and power.scad.
Left and right are as you face that end, so left is negative Y. The drawing functions are those of the Amfleet and LIRR M3 projects.
"""
import os
import cairo
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
STL = os.path.join(HERE, '..', 'stl')
MM = 25.4 / 87.1                    # mm per prototype inch
PW, PH = 792, 612                   # Letter landscape, points

SEEN, LIKELY, UNKNOWN, MODEL = 'seen', 'likely', 'unknown', 'model'
COLOR = {SEEN: (.05, .42, .25), LIKELY: (.72, .40, .0), UNKNOWN: (.35, .35, .40), MODEL: (.15, .30, .62)}
MEANING = {SEEN: 'Identified: clear from the data sheet or photos', LIKELY: 'Likely: an informed guess',
           UNKNOWN: 'Shape only: something is there, use unknown', MODEL: 'Model only: not on the real car'}

# id, x, y, name, note, status, how far the badge is from the middle on the page (up: left side)
COACH = [
 ('1', 47, 33, 'Shell screw, 4 places', 'M2 x 6, up into the blocks in the shell', MODEL, -92),
 ('2', 24, 0, 'Coupler pad and screw, both ends', 'M2 x 6 through a coupler_bar or coupler_hook', MODEL, 92),
 ('3', 159, 0, 'Socket for the truck, and screw', 'Both trucks. M2 x 6; the truck turns in it', MODEL, 92),
 ('4', 159, -42, 'Seat of an air spring, 4 places', 'The bellows are on the truck. They do not touch', LIKELY, -92),
 ('5', 62, 60, 'Skirt at the end', 'Dark gray, with the round marker light by the door', SEEN, 92),
 ('6', 292, 24, 'Box', '', UNKNOWN, 92), ('7', 370, 26, 'Box with louvers', '', UNKNOWN, 92), ('8', 462, 26, 'Box', '', UNKNOWN, 92),
 ('9', 536, 24, 'Box', '', UNKNOWN, 92), ('10', 621, 26, 'Box with louvers', '', UNKNOWN, 92), ('11', 725, 24, 'Box', '', UNKNOWN, 92),
 ('12', 516, 0, 'Center spine and ribs', 'Stiffen the floor, and carry the skirts', MODEL, -92),
 ('13', 476, -30, 'Where the two-piece chassis is cut', 'Fingers and a plate in a solid block join it', MODEL, -92),
 ('14', 600, -60, 'Side skirt in panels', 'Joints and latches after the data sheet', SEEN, -92),
]
POWER = [
 ('1', 104, 33, 'Shell screw, 4 places', 'M2 x 6, up into the blocks in the shell', MODEL, 92),
 ('2', 803, 0, 'Coupler pad and screw, rear only', 'M2 x 6 through a coupler_bar or coupler_hook', MODEL, 92),
 ('3', 219.8, 0, 'Socket for the truck, and screw', 'Both trucks. M2 x 6; the truck turns in it', MODEL, 92),
 ('4', 219.8, -42, 'Seat of the springs, 4 places', 'The springs are on the truck. They do not touch', LIKELY, -92),
 ('5', 84, 0, 'Front edge', 'The nose cone, with the plow, ends here', MODEL, -92),
 ('6', 118, -48, 'Belly behind the nose', 'Solid. The red stripe falls across it: silver above', SEEN, -92),
 ('7', 342, 26, 'Box', '', UNKNOWN, 92), ('8', 425, 26, 'Box with louvers', '', UNKNOWN, 92), ('9', 512, 26, 'Box', '', UNKNOWN, 92),
 ('10', 440, 0, 'Center spine and ribs', 'Stiffen the floor, and carry the skirts', MODEL, -92),
 ('11', 520, -60, 'Side skirt in panels', 'After the data sheet', SEEN, -92),
]
ROOF = [
 ('1', 98, 14, 'Windshield', 'Two panes. Clear sheet from inside', SEEN, 92), ('2', 128, 6, 'Road number', 'Decal T or H', SEEN, -92),
 ('3', 247, 6, 'Insulators, 4', 'Brown', SEEN, 92), ('4', 407, 0, 'Housing of the cooling equipment', 'Joints between its panels engraved', LIKELY, 92),
 ('5', 407, 45, 'Air grilles, both sides', 'Dark', SEEN, -92), ('6', 595, 20, 'Pegs for a pantograph, knee forward', 'Four insulators', SEEN, 92),
 ('7', 710, 20, 'Pegs for a pantograph, knee to the rear', 'Same pattern: either pantograph fits either place', SEEN, 92),
 ('8', 626, -48, 'Notches in the side fairings', 'For the horns of the lowered pantographs', SEEN, -92), ('9', 325, -52, 'Side fairing', 'Silver, with a dark blue wave', SEEN, -92),
]
# Trucks from the side: x, z, name, status, text x, text z. From above: x, y, name, status, margin
COACH_SIDE = [(-59, 18, 'Journal box; the axle turns inside', SEEN, -56, -6), (-43, 22, 'Primary coil spring', SEEN, -44, 47), (0, 25, 'Air spring', SEEN, 0, 47), (18, 17.5, 'Damper along the frame', SEEN, 20, -6), (68, 20, 'Damper', LIKELY, 60, 47)]
COACH_TOP = [(0, 0, 'Center plate, turns in the chassis', MODEL, 1), (59, 22, 'Bearing: the axle snaps in', MODEL, 1), (59, -42, 'Outside frame, for show', SEEN, 1), (0, -42, 'Air spring', SEEN, -1), (-18, 10, 'Inside frame, carries the car', MODEL, -1)]
POWER_SIDE = [(-56, 20, 'Journal box', SEEN, -56, -6), (0, 24, 'Frame, dips between the wheels', SEEN, 4, -6), (0, 35, 'Side bearer with springs', LIKELY, -22, 53), (56, 33, 'Primary spring', LIKELY, 54, 53)]
POWER_TOP = [(0, 0, 'Center plate, turns in the chassis', MODEL, 1), (56, 22, 'Bearing: the axle snaps in', MODEL, 1), (56, -42, 'Outside frame, for show', SEEN, 1), (0, -42, 'Springs', LIKELY, -1), (-18, 10, 'Inside frame, carries the car', MODEL, -1)]


def load(name):
    b = open(os.path.join(STL, name), 'rb').read()
    n = int.from_bytes(b[80:84], 'little')
    a = np.frombuffer(b[84:84 + 50 * n], dtype=np.dtype([('n', '<3f4'), ('v', '<9f4'), ('a', '<u2')]))
    return a['v'].reshape(-1, 3, 3).astype(float)


def view(tris, right, up, box, px):
    """Orthographic shaded view of box (h0, v0, h1, v1) along right and up, px pixels per inch."""
    r, u = np.array(right, float), np.array(up, float)
    d = np.cross(r, u)
    n = np.cross(tris[:, 1] - tris[:, 0], tris[:, 2] - tris[:, 0])
    ln = np.linalg.norm(n, axis=1)
    ok = ln > 1e-9
    n[ok] /= ln[ok][:, None]
    light = d * .7 + u * .5 - r * .35
    shade = .45 + .5 * np.clip(n @ (light / np.linalg.norm(light)), 0, 1)
    W, H = int((box[2] - box[0]) * px), int((box[3] - box[1]) * px)
    X, Y, Z = (tris @ r - box[0]) * px, (box[3] - tris @ u) * px, tris @ d
    zb, im = np.full((H, W), -1e9), np.ones((H, W))
    for i in np.nonzero(ok & (n @ d > 1e-6))[0]:
        x, y, z = X[i], Y[i], Z[i]
        x0, x1 = max(int(x.min()), 0), min(int(x.max()) + 2, W)
        y0, y1 = max(int(y.min()), 0), min(int(y.max()) + 2, H)
        D = (y[1] - y[2]) * (x[0] - x[2]) + (x[2] - x[1]) * (y[0] - y[2])
        if x0 >= x1 or y0 >= y1 or abs(D) < 1e-9:
            continue
        gx, gy = np.arange(x0, x1) + .5, (np.arange(y0, y1) + .5)[:, None]
        a = ((y[1] - y[2]) * (gx - x[2]) + (x[2] - x[1]) * (gy - y[2])) / D
        b = ((y[2] - y[0]) * (gx - x[2]) + (x[0] - x[2]) * (gy - y[2])) / D
        zz = a * z[0] + b * z[1] + (1 - a - b) * z[2]
        m = (a >= -1e-6) & (b >= -1e-6) & (a + b <= 1 + 1e-6) & (zz > zb[y0:y1, x0:x1])
        zb[y0:y1, x0:x1][m] = zz[m]
        im[y0:y1, x0:x1][m] = shade[i]
    edge = np.zeros((H, W), bool)
    for ax in (0, 1):
        edge |= np.abs(zb - np.roll(zb, 1, ax)) > .7
    im[edge] *= .4
    g = (np.clip(im, 0, 1) * 255).astype('u1')
    return np.dstack([g, g, g, np.where((zb > -1e8) | edge, 255, 0)]).astype('u1').copy()


class Page:
    def __init__(s, c, title, sub):
        s.c = c
        s.text(36, 44, title, 17, bold=True)
        s.text(36, 60, sub, 9.5, color=(.3, .3, .3))

    def font(s, size, bold):
        s.c.select_font_face('sans-serif', cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD if bold else cairo.FONT_WEIGHT_NORMAL)
        s.c.set_font_size(size)

    def width(s, t, size=8.5, bold=False):
        s.font(size, bold)
        return s.c.text_extents(t).x_advance

    def text(s, x, y, t, size=8.5, bold=False, color=(.1, .1, .1), align=0):
        w = s.width(t, size, bold)
        s.c.set_source_rgb(*color)
        s.c.move_to(x - w * align, y)
        s.c.show_text(t)
        s.c.new_path()
        return w

    def badge(s, x, y, t, color, r=8):
        t = t.rstrip('t')
        s.c.new_path()
        s.c.arc(x, y, r, 0, 2 * np.pi)
        s.c.set_source_rgb(*color)
        s.c.fill()
        size = min(7.5, 7.5 * (1.72 * r) / s.width(t, 7.5, True))
        s.text(x, y + .36 * size, t, size, True, (1, 1, 1), .5)

    def line(s, pts, color, dot=False):
        s.c.new_path()
        s.c.move_to(*pts[0])
        for p in pts[1:]:
            s.c.line_to(*p)
        s.c.set_source_rgb(*color)
        s.c.set_line_width(.8)
        s.c.stroke()
        if dot:
            s.c.arc(*pts[0], 1.9, 0, 2 * np.pi)
            s.c.fill()

    def image(s, a, x, y, w):
        rgba = a.copy()
        rgba[a[..., 3] == 0] = 0
        surf = cairo.ImageSurface.create_for_data(rgba, cairo.FORMAT_ARGB32, a.shape[1], a.shape[0])
        s.c.save()
        s.c.translate(x, y)
        s.c.scale(w / a.shape[1], w / a.shape[1])
        s.c.set_source_surface(surf)
        s.c.paint()
        s.c.restore()

    def key(s, y, kinds):
        x = 36
        for k in kinds:
            s.c.new_path()
            s.c.arc(x + 4, y - 3, 4, 0, 2 * np.pi)
            s.c.set_source_rgb(*COLOR[k])
            s.c.fill()
            x += 12 + s.text(x + 12, y, MEANING[k], 8) + 16

    def names(s, items, top, step=15, split=PW / 2):
        """Badge and name under a drawing for (x, y, id, name, status): names left of split go to the left, the others to the right, and rows are chosen so that no line crosses a name."""
        items = sorted(items)
        span = []
        for x, _, n, name, _ in items:
            w = 13 + s.width(name, 8.5)
            left = x < split
            span.append((x - w - 4, x + 9, left) if left else (x - 9, x + w + 4, left))
        rows = [0] * len(items)
        for _ in range(60):
            for i, (a, b, _) in enumerate(span):
                for j, q in enumerate(items):
                    if j != i and (a - 5 < q[0] < b + 5 and rows[i] <= rows[j] or rows[i] == rows[j] and i < j and a < span[j][1] and span[j][0] < b):
                        rows[i] = rows[j] + 1
        for (x, y, n, name, st), r, (_, _, left) in zip(items, rows, span):
            ly = top + r * step
            s.line([(x, y), (x, ly - 7)], COLOR[st], dot=True)
            s.badge(x, ly, n, COLOR[st], 7.2)
            s.text(x + (-11 if left else 11), ly + 3, name, 8.5, align=1 if left else 0)


def side_names(p, labels, edges, cy):
    """Names beside a drawing seen from above or below, for (px, py, name, status, side): side -1 is the left margin."""
    for side, edge in zip((-1, 1), edges):
        some = sorted([q for q in labels if q[4] == side], key=lambda q: q[1])
        for i, (x, y, name, st, _) in enumerate(some):
            ty = cy + (i - (len(some) - 1) / 2) * 20
            p.line([(x, y), (edge - side * 14, ty), (edge - side * 4, ty)], COLOR[st], dot=True)
            p.text(edge, ty + 3, name, 9, color=COLOR[st], align=0 if side > 0 else 1)


def flat(name, L, z0, turned):
    """Undo the print orientation of a long part and return prototype inches. turned: printed upside down."""
    t, c = load(name), np.sqrt(.5)
    x, y, z = (t[..., 0] - t[..., 1]) * c, (t[..., 0] + t[..., 1]) * c, t[..., 2]
    return np.stack([x / MM + L / 2, (-y if turned else y) / MM, z0 + (-z if turned else z) / MM], -1)


def truck(name, z_piv):
    t = load(name) / MM
    return np.stack([t[..., 0], -t[..., 1], z_piv / MM - t[..., 2]], -1)


def plan(c, title, sub, tris, L, labels, below, heads):
    """A car from below, or from above, with its left side at the top or at the bottom."""
    p = Page(c, title, sub)
    k, ox, cy = 700 / L, 46, 196
    v = -1 if below else 1                               # which way positive Y goes on the page
    p.image(view(tris, (1, 0, 0), (0, v, 0), (0, -66, L, 66), 3), ox, cy - 66 * k, 700)
    for n, x, y, name, note, st, far in labels:
        X, Y = ox + x * k, cy - v * y * k
        p.line([(X, Y), (X, cy + far)], COLOR[st], dot=True)
        p.badge(X, cy + far, n, COLOR[st])
    p.text(396, cy - 110, heads[0], 8.5, True, align=.5)
    p.text(396, cy + 116, heads[1], 8.5, True, align=.5)
    half = (len(labels) + 1) // 2
    for i, (n, _, _, name, note, st, _) in enumerate(labels):
        x, y = 60 + i // half * 350, 352 + i % half * 28
        p.badge(x, y, n, COLOR[st], 7.5)
        p.text(x + 16, y + (3 if not note else 0), name, 9)
        if note: p.text(x + 16, y + 10.5, note, 7.5, color=(.35, .35, .35))
    p.key(592, [s for s in (SEEN, LIKELY, UNKNOWN, MODEL) if any(q[5] == s for q in labels)])
    c.show_page()


def trucks(c, title, sub, t, side, top, note):
    p = Page(c, title, sub)
    k, cx, base = 3.0, PW / 2, 246
    p.image(view(t[t[..., 1].max(1) < 0], (1, 0, 0), (0, 0, 1), (-80, 0, 80, 46), 8), cx - 80 * k, base - 46 * k, 160 * k)
    for x, z, name, st, tx, tz in side:
        X, Z, TX, TZ = cx + x * k, base - z * k, cx + tx * k, base - tz * k
        p.line([(X, Z), (TX, TZ + (3 if tz > z else -10))], COLOR[st], dot=True)
        p.text(TX, TZ, name, 9, color=COLOR[st], align=.5)
    cy = 436
    p.image(view(t, (1, 0, 0), (0, 1, 0), (-80, -56, 80, 56), 8), cx - 80 * k * .8, cy - 56 * k * .8, 160 * k * .8)
    side_names(p, [(cx + x * k * .8, cy - y * k * .8, n, st, s) for x, y, n, st, s in top], (cx - 210, cx + 210), cy)
    p.text(36, 92, 'From the side, as it stands on the track', 9, True)
    p.text(36, 312, 'From above', 9, True)
    p.text(36, 574, note, 8.2)
    p.key(592, (SEEN, LIKELY, MODEL))
    c.show_page()


def main():
    pdf = cairo.PDFSurface(os.path.join(HERE, 'chassis_labels.pdf'), PW, PH)
    pdf.set_metadata(cairo.PDFMetadata.TITLE, 'Acela Express chassis: what each part is')
    c = cairo.Context(pdf)
    plan(c, 'Coach chassis seen from below', 'stl/chassis, the same for all four types. Restroom end at the left.',
         flat('chassis.stl', 1032, 51, True), 1032, COACH, True, ('LEFT SIDE OF THE CAR', 'RIGHT SIDE OF THE CAR'))
    plan(c, 'Power car chassis seen from below', 'stl/chassis_power, front at the left. The nose cone goes on in front of it.',
         flat('chassis_power.stl', 827, 57.75, True), 827, POWER, True, ('LEFT SIDE, AS YOU FACE THE NOSE', 'RIGHT SIDE'))
    plan(c, 'Roof of the power car seen from above', 'stl/shell_power, front at the left, without the nose cone and the pantographs.',
         flat('shell_power.stl', 827, 41, False), 827, ROOF, False, ('RIGHT SIDE, AS YOU FACE THE NOSE', 'LEFT SIDE'))
    trucks(c, 'Coach truck', 'stl/truck, with 36 in wheels, 118 in apart. After the photo of a coach truck in the data sheet.', truck('truck.stl', 9.6), COACH_SIDE, COACH_TOP,
           'The real truck has its bearings outside of the wheels. Here those frames are for show, and the axles run in clips inside, as on the M3 and Amfleet models.')
    trucks(c, 'Power car truck', 'stl/truck_power, with 40 in wheels, 112 in apart. After photos of the power car from the side.', truck('truck_power.stl', 11.6), POWER_SIDE, POWER_TOP,
           'Same bearings as the coach truck. Motors, gears, and brakes are left out, but for the brake discs on the wheels.')
    pdf.finish()
    print(os.path.join(HERE, 'chassis_labels.pdf'))


if __name__ == '__main__':
    main()
