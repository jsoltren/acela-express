"""The front of the power car for the decals and the pictures: where the colors meet, and the surface laid out flat.

Reads the shape from power.scad, so that the decals fit whatever that says. x runs back from the tip of the nose, y to one side, z up from the
rail, all in prototype inches. Both sides are the same.
"""
import math, os, re
HERE = os.path.dirname(os.path.abspath(__file__))
_src = open(os.path.join(HERE, "..", "power.scad")).read()
def _table(name): return eval("[" + re.search(rf"^{name} = \[[^\n]*\n(.*?)\n\];", _src, re.S | re.M)[1] + "]")

# ---- Colors, measured in photographs: x, y, z of the edges ----
BAND = [(33, 0, 78.5), (35, 12, 80), (37, 24, 82.5), (42, 33, 86.5), (49, 38.5, 90), (55.5, 42.2, 92.6), (60, 44, 94.3), (69, 47.2, 97), (80, 51.5, 100.5), (95, 54.5, 105.5), (115, 57.5, 113),
        (134, 59, 121), (146, 60, 126), (163, 60.5, 132), (183, 60.5, 139)]                                             # lower edge of the blue band
DARK = [(60, 0, 104), (60, 36, 104), (69, 43, 105.5), (79.5, 46.7, 107.5), (87, 50, 109.5), (99.5, 53, 112.5), (118.5, 57, 118), (147, 60, 127.5), (165, 60, 134), (183, 60, 141.5)]      # between blue and dark gray
RED = [((4.2, 0), 32.6, 30.2), ((6, 19), 33, 30.6), ((13.5, 29), 32.4, 30), ((26, 37), 33.4, 31), ((52, 46), 36, 33.6), ((79.5, 53), 39.8, 37.4)]         # red line round the nose: x and y, top, bottom
WINDOW = [(147.2, 138.3), (129.4, 138), (121.3, 131.8), (120.7, 118.3), (147.1, 128.2)]                                 # side window of the cab: x, z
GLASS = [(67.5, 3), (109.5, 3), (109.5, 36), (67.5, 33.5)]                                                             # half of the windshield: x, y
ROOF = [(26.8, 34.4), (61, 36.2), (66, 35.6), (113, 38.8), (137, 40.6), (165, 42), (184, 42.3)]                         # joints beside the hood and the roof: x, y
LAMPS = [(-23.2, 94.3), (-7.9, 94.4), (7.9, 94.4), (23.2, 94.3)]                                                       # headlights: y, z
CAB = 183                                                                                                               # joint behind the cab

# ---- The surface, as in power.scad ----
def _smooth(t):
    """Fritsch and Carlson's monotone cubic through the rows of t, over their first column."""
    n = len(t) - 1; h = [t[i+1][0]-t[i][0] for i in range(n)]
    def grads(c):
        v = [(t[i+1][c]-t[i][c])/h[i] for i in range(n)]
        def end(a, b):
            d = ((2*h[a]+h[b])*v[a] - h[a]*v[b])/(h[a]+h[b]); return 0 if d*v[a] <= 0 else 3*v[a] if v[a]*v[b] <= 0 and abs(d) > 3*abs(v[a]) else d
        if n == 1: return [v[0]]*2
        return [end(0, 1)] + [0 if v[i-1]*v[i] <= 0 else (3*h[i]+3*h[i-1])/((2*h[i]+h[i-1])/v[i-1] + (h[i]+2*h[i-1])/v[i]) for i in range(1, n)] + [end(n-1, n-2)]
    g = [grads(c) for c in range(1, len(t[0]))]
    def f(x):
        i = max(0, min(n-1, sum(r[0] <= x for r in t) - 1)); u = max(0, min(1, (x-t[i][0])/h[i]))
        return [t[i][c+1]*(1+2*u)*(1-u)**2 + g[c][i]*h[i]*u*(1-u)**2 + t[i+1][c+1]*u*u*(3-2*u) - g[c][i+1]*h[i]*u*u*(1-u) for c in range(len(g))]
    return f
_up = _smooth(_table("up_pts"))
def lerp(t, x, a=0, b=1):
    """Straight between the rows of t: column b at the place where column a is x."""
    for p, q in zip(t, t[1:]):
        if p[a] <= x <= q[a] and q[a] > p[a]: return p[b] + (q[b]-p[b])*(x-p[a])/(q[a]-p[a])
    return t[0][b] if x < t[0][a] else t[-1][b]
_sections = {}
def section(x):
    """Half of the upper body's cross-section at x, from the middle of the roof outward: (y, z), and on past the crease along the slanted side."""
    x = round(x, 3)
    if x not in _sections:
        top, drop, ys, r, yc, zc = _up(x); c = (ys, top-drop); a = (.6*ys, top-.36*drop); l = math.hypot(yc-ys, zc-c[1]); d = ((yc-ys)/l, (zc-c[1])/l); m = math.hypot(a[0]-c[0], a[1]-c[1])
        u = ((a[0]-c[0])/m, (a[1]-c[1])/m); k = u[0]*d[0]+u[1]*d[1]; h = min(r*math.tan((math.pi-math.acos(k))/2), .95*m); w = math.sqrt((1-k)/2); out = [(.6*ys*i/12, top-drop*(.6*i/12)**2) for i in range(12)]
        for i in range(17):
            q = i/16; b0, b1, b2 = (1-q)**2, 2*q*(1-q)*w, q*q; s = b0+b1+b2; out.append(tuple((b0*(c[j]+u[j]*h) + b1*c[j] + b2*(c[j]+d[j]*h))/s for j in (0, 1)))
        _sections[x] = out + [(c[0]+d[0]*l*1.6, c[1]+d[1]*l*1.6)]
    return _sections[x]
def top(x, y): return lerp(section(x), y)
def out(x, z): return lerp([(-q, p) for p, q in section(x)], -z)
_plan, _wide, _foot, _front = _table("plan_pts"), _smooth(_table("wide_pts")), _smooth(_table("foot_pts")), _smooth(_table("front_pts"))
_way = [0]
for _a, _b in zip(_plan, _plan[1:]): _way.append(_way[-1]+math.dist(_a, _b))
_round, _far = _smooth([(w, *p) for w, p in zip(_way, _plan)]), _way[13]           # the plan by the distance round it, up to the joint behind the hatch
def low(way, z):
    """The lower body, below its widest point: x and y at the height z, the distance way round from the tip."""
    x, y = _round(way); w = _wide(max(x, 26.94))[0]; lean = _foot(max(x, 26.94))[0]*min(1, y/41.4)*max(0, (w-z)/(w-13))**1.35
    return x + _front(z)[0]*max(0, 1-x/26.94), max(.6*y, y-lean)
def x_at(y, z, lo=0, hi=150):
    """Where the hood is z high, y from the middle."""
    for _ in range(40): m = (lo+hi)/2; lo, hi = (m, hi) if top(m, y) < z else (lo, m)
    return lo
def along(x):
    """Distance along the middle of the hood and roof from x = 20."""
    n = 60; p = [(20+(x-20)*i/n, _up(20+(x-20)*i/n)[0]) for i in range(n+1)]; return sum(math.dist(a, b) for a, b in zip(p, p[1:]))

# ---- Laid out flat ----
def develop(rows):
    """Lay out a surface given as rows of points, strip by strip, each triangle in its true size. Along the first strip that is exact."""
    def third(a, b, da, db, side):
        l = math.dist(a, b); t = (da*da-db*db+l*l)/(2*l); h = math.sqrt(max(0, da*da-t*t))*side; ux, uy = (b[0]-a[0])/l, (b[1]-a[1])/l; return (a[0]+ux*t-uy*h, a[1]+uy*t+ux*h)
    A, B = rows[0], rows[1]; a, b = [(0, 0)], [(0, -math.dist(A[0], B[0]))]
    for i in range(1, len(A)):
        a.append(third(b[-1], a[-1], math.dist(B[i-1], A[i]), math.dist(A[i-1], A[i]), -1)); b.append(third(b[-1], a[-1], math.dist(B[i-1], B[i]), math.dist(A[i], B[i]), -1))
    flat = [a, b]
    for P, Q in zip(rows[1:], rows[2:]):
        p = flat[-1]; n = len(P); q = []
        for i in range(n): j = min(i, n-2); q.append(third(p[j], p[j+1], math.dist(P[j], Q[i]), math.dist(P[j+1], Q[i]), -1))
        flat.append(q)
    t = math.atan2(a[-1][1]-a[0][1], a[-1][0]-a[0][0]); c, s = math.cos(t), math.sin(t)
    return [[(x*c+y*s, y*c-x*s) for x, y in r] for r in flat]

_band = _smooth([(x, z) for x, y, z in BAND])
STEPS, ROWS = [45, 47, 50, 54, 58, 61, 64, 67, 71, 75, 79.5, 84, 89, 95, 101, 107, 113, 119, 125, 131, 137, 143, 149, 155, 161, 167, 173, 178, 183], 8
def _slice(x):
    """Points down the side of the cab at x, from the joint beside the roof to the lower edge of the blue band, and the length down to each."""
    y0, z1 = lerp(ROOF, x), _band(x)[0]; q = [(y0, top(x, y0))] + [p for p in section(x) if p[0] > y0+.01 and p[1] > z1+.01] + [(out(x, z1), z1)]
    d = [0]
    for a, b in zip(q, q[1:]): d.append(d[-1]+math.dist(a, b))
    return q, d
def cab_side():
    """The side of the cab laid out flat. Gives its outline, and a function from (x, z) on it to the drawing."""
    cut = [_slice(x) for x in STEPS]; rows = []
    for j in range(ROWS+1): rows.append([(x, *(lerp([(d[i], *q[i]) for i in range(len(q))], d[-1]*j/ROWS, 0, c) for c in (1, 2))) for x, (q, d) in zip(STEPS, cut)])
    flat = develop(rows)
    def place(x, z):
        q, d = _slice(x); y = out(x, z); t = lerp([(-p[1], s) for p, s in zip(q, d)], -z)/d[-1]*ROWS; j = min(int(t), ROWS-1); t -= j
        pt = lambda r: (lerp([(s, p[0]) for s, p in zip(STEPS, flat[r])], x), lerp([(s, p[1]) for s, p in zip(STEPS, flat[r])], x)); a, b = pt(j), pt(j+1); return (a[0]+(b[0]-a[0])*t, a[1]+(b[1]-a[1])*t)
    return flat[0] + [r[-1] for r in flat[1:-1]] + flat[-1][::-1], place
def red_line():
    """The red line round the nose laid out flat: its outline. From the joint behind the hatch on one side to that on the other."""
    def edge(k):
        z_of = _smooth([(y, z[k]) for (x, y), *z in RED]); half = []; z = RED[0][k+1]
        for i in range(61):
            t = _far*(i/60)**1.2
            for _ in range(4): p = low(t, z); z = z_of(p[1])[0]
            half.append((*p, z))
        return [(x, -y, z) for x, y, z in half[:0:-1]] + half
    a, b = develop([edge(0), edge(1)]); return a + b[::-1]
