"""Сборка assets/body/body.bin.

blender -b -P build.py -- SRC OUT.bin

SRC — каталог с исходниками MakeHuman (CC0), список см. README.md рядом.
Координаты: метры, Y вверх, +Z — вперёд, +X — левая сторона тела.
"""
import os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, bmesh
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import shape

args = sys.argv[sys.argv.index('--') + 1:]
SRC, OUT = args[:2]
TRIS = 42000
COARSE = .09  # доля граней, остающаяся на голове, кистях и стопах после первого прохода

# Порядок зон = порядок ключей в lib/features/fitness/ui/body/body_zones.dart
ZONES = ['neck', 'shoulders', 'chest', 'armLeft', 'armRight', 'forearmLeft', 'forearmRight', 'waist', 'belly',
         'lowerBelly', 'hips', 'legLeft', 'legRight', 'calfLeft', 'calfRight', 'back', 'backWidth', 'triceps',
         'glutes', 'hamstring']

# Борозды рельефа: (полилиния в проекции XY для x>0, глубина мм, ширина мм)
FRONT = [
    ([(0, 1.43), (0, 1.25)], 3.2, 8), ([(0, 1.235), (0, 1.075)], 3.4, 7), ([(0, 1.035), (0, .95)], 1.6, 7),
    ([(0, 1.207), (.035, 1.205), (.064, 1.214)], 3.2, 7), ([(0, 1.158), (.035, 1.155), (.066, 1.162)], 3.2, 7),
    ([(0, 1.108), (.035, 1.106), (.064, 1.11)], 2.6, 7),
    ([(.068, 1.228), (.074, 1.15), (.07, 1.07), (.052, .985)], 3.6, 9),
    ([(.14, 1.045), (.105, .985), (.055, .925), (.034, .903)], 3.4, 12),
    ([(.012, 1.243), (.06, 1.226), (.11, 1.234), (.15, 1.272), (.172, 1.315)], 5.0, 10),
    ([(.025, 1.437), (.08, 1.45), (.14, 1.456)], 2.6, 8), ([(.11, 1.44), (.15, 1.395), (.176, 1.335)], 3.6, 10),
    ([(.112, 1.205), (.145, 1.228)], 2.6, 6), ([(.108, 1.175), (.143, 1.198)], 2.6, 6),
    ([(.104, 1.145), (.14, 1.168)], 2.2, 6),
    ([(.205, 1.335), (.245, 1.262), (.283, 1.315)], 3.0, 9),
    ([(.12, .70), (.118, .60), (.143, .515)], 3.2, 11), ([(.168, .77), (.182, .63), (.18, .52)], 3.0, 11),
    ([(.125, .92), (.065, .80), (.082, .64), (.115, .50)], 2.6, 11), ([(.178, .42), (.196, .22)], 2.2, 9),
]
BACK = [
    ([(0, 1.43), (0, 1.02)], 3.6, 13), ([(.05, 1.2), (.056, 1.05)], 2.8, 11),
    ([(0, 1.16), (.055, 1.275), (.115, 1.40)], 3.4, 11), ([(.07, 1.265), (.125, 1.295), (.18, 1.335)], 3.2, 13),
    ([(.095, 1.37), (.15, 1.385), (.2, 1.345), (.238, 1.27)], 3.0, 13),
    ([(.02, 1.07), (.08, 1.12), (.138, 1.19)], 3.0, 11), ([(.02, 1.025), (.08, 1.035), (.14, .985)], 2.6, 11),
    ([(.1, .80), (.128, .62), (.14, .50)], 3.2, 12), ([(.172, .41), (.188, .30)], 3.4, 10),
    ([(.15, .30), (.182, .268), (.215, .305)], 3.2, 9), ([(.248, 1.29), (.258, 1.19)], 3.4, 9),
]


def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def band(x, a, b, s=.014):
    return ss(a - s, a + s, x) * (1 - ss(b - s, b + s, x))


def polydist(px, py, pts):
    """Расстояние до ломаной и затухание к её концам."""
    best, fade = np.full(len(px), 9.), np.zeros(len(px))
    seg = [np.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:])]
    total, done = sum(seg), 0
    for (a, b), L in zip(zip(pts, pts[1:]), seg):
        t = np.clip(((px - a[0]) * (b[0] - a[0]) + (py - a[1]) * (b[1] - a[1])) / L ** 2, 0, 1)
        d = np.hypot(px - a[0] - t * (b[0] - a[0]), py - a[1] - t * (b[1] - a[1]))
        s = (done + t * L) / total
        f = ss(-.12, .16, s) * (1 - ss(.84, 1.12, s))
        m = d < best
        best[m], fade[m] = d[m], f[m]
        done += L
    return best, fade


def sculpt(v, n):
    ax, d = np.abs(v[:, 0]), np.zeros(len(v))
    for grooves, side in ((FRONT, 1), (BACK, -1)):
        mask = ss(.02, .4, n[:, 2] * side)
        acc = np.zeros(len(v))
        for pts, depth, w in grooves:
            r, fade = polydist(ax, v[:, 1], pts)
            w /= 1000
            g = -np.exp(-(r / w) ** 2) + .42 * np.exp(-((r - 2.1 * w) / (1.1 * w)) ** 2)
            acc += depth / 1000 * g * fade
        d += np.clip(acc, -.0062, .0042) * mask
    return v + n * d[:, None]


def zones(v, n, p):
    x, y, z, ax = v[:, 0], v[:, 1], v[:, 2], np.abs(v[:, 0])
    L, R = ss(-.004, .004, x), ss(-.004, .004, -x)
    arm, fore, hand, leg = p['arm'], p['fore'], p['hand'], p['leg']
    torso = 1 - ss(.35, .65, arm)
    f, b = ss(-.18, .18, n[:, 2]), ss(-.18, .18, -n[:, 2])
    upper = ss(.35, .65, arm) * (1 - ss(.3, .6, fore)) * band(y, 1.165, 1.288)
    low = ss(.45, .75, fore) * (1 - ss(.25, .5, hand))
    neck = ss(.25, .5, p['neck']) * band(y, 1.463, 1.60) * (1 - ss(.4, .7, p['head']))
    delt = np.maximum(ss(.35, .6, arm) * ss(1.28, 1.305, y), ss(.135, .165, ax) * ss(1.365, 1.39, y))
    trap = ss(1.425, 1.445, y) * ss(.05, .075, ax) * (1 - neck)
    should = np.maximum(delt, trap) * (1 - ss(.4, .7, p['head']))
    rest = torso * (1 - should)
    mid = 1 - ss(.068, .084, ax)
    thigh = band(y, .53, .868) * (1 - ss(.6, .9, hand))
    body = 1 - ss(.3, .6, arm)
    lat = ss(.084, .108, ax)
    glute = b * band(y, .85, 1.03) * body
    Z = {
        'neck': neck, 'shoulders': should,
        'chest': rest * f * band(y, 1.238, 1.437), 'waist': rest * band(y, 1.062, 1.205) * np.maximum(1 - f * mid, 0)
        * (1 - b * ss(1.11, 1.14, y)),
        'belly': rest * f * mid * band(y, 1.045, 1.232), 'lowerBelly': body * f * band(y, .905, 1.04) * (1 - ss(.085, .112, ax)),
        'hips': body * (1 - glute) * band(y, .88, 1.052) * ss(.09, .115, ax),
        'back': rest * b * band(y, 1.135, 1.437) * (1 - lat * (1 - ss(1.325, 1.35, y))),
        'backWidth': rest * b * lat * band(y, 1.135, 1.338), 'glutes': glute,
        'hamstring': body * b * band(y, .53, .842), 'triceps': upper * b,
        'armLeft': upper * f * L, 'armRight': upper * f * R, 'forearmLeft': low * L, 'forearmRight': low * R,
        'legLeft': body * thigh * f * L, 'legRight': body * thigh * f * R,
        'calfLeft': band(y, .19, .425) * L, 'calfRight': band(y, .19, .425) * R,
    }
    return np.stack([Z[k] for k in ZONES], 1)


def to_mesh(v, f):
    me = bpy.data.meshes.new('b')
    me.from_pydata([(float(a), float(b), float(c)) for a, b, c in v], [], f)
    o = bpy.data.objects.new('b', me)
    bpy.context.collection.objects.link(o)
    return o


def arrays(me):
    me.calc_loop_triangles()
    v = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', v)
    t = np.empty(len(me.loop_triangles) * 3, int); me.loop_triangles.foreach_get('vertices', t)
    return v.reshape(-1, 3), t.reshape(-1, 3)


def normals(v, t):
    a, b, c = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]
    fn = np.cross(b - a, c - a)
    n = np.zeros_like(v)
    for k in range(3):
        np.add.at(n, t[:, k], fn)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


def applied(o):
    dg = bpy.context.evaluated_depsgraph_get()
    return bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)


def smooth(a, t, k):
    e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]])
    e = np.concatenate([e, e[:, ::-1]])
    deg = np.bincount(e[:, 0], minlength=len(a))[:, None]
    for _ in range(k):
        s = np.zeros_like(a)
        np.add.at(s, e[:, 0], a[e[:, 1]])
        a = .5 * a + .5 * s / np.maximum(deg, 1)
    return a


def occlusion(v, n, bvh, rays=48):
    rng = np.random.default_rng(1)
    d = rng.normal(size=(rays, 3)); d /= np.linalg.norm(d, axis=1, keepdims=True)
    out = np.empty(len(v))
    for i in range(len(v)):
        o = Vector(v[i] + n[i] * .0015)
        s = w = 0.
        for q in np.where((d @ n[i])[:, None] < 0, -d, d):
            c = float(q @ n[i])
            h = bvh.ray_cast(o, Vector(q), .28)
            w += c
            s += c * (1 if h[0] is None else min(1, h[3] / .28) ** .6)
        out[i] = s / w
    return out


def hull(p):
    p = sorted(map(tuple, p))
    def half(pts):
        h = []
        for q in pts:
            while len(h) > 1 and (h[-1][0] - h[-2][0]) * (q[1] - h[-2][1]) - (h[-1][1] - h[-2][1]) * (q[0] - h[-2][0]) <= 0:
                h.pop()
            h.append(q)
        return h[:-1]
    return np.array(half(p) + half(p[::-1]))


def tape(me, c, axis, reach, keep=None):
    """Мерная лента: выпуклая оболочка сечения плоскостью — так лежит настоящая лента."""
    c, axis = np.array(c, float), np.array(axis, float) / np.linalg.norm(axis)
    bm = bmesh.new(); bm.from_mesh(me)
    cut = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=Vector(c), plane_no=Vector(axis))
    vs = {e for e in cut['geom_cut'] if isinstance(e, bmesh.types.BMVert)}
    pts, seen = [], set()
    for s in vs:  # связные контуры; берём те, чей центр рядом с c
        if s in seen: continue
        comp, stack = [], [s]; seen.add(s)
        while stack:
            q = stack.pop(); comp.append(np.array(q.co))
            for e in q.link_edges:
                o = e.other_vert(q)
                if o in vs and o not in seen: seen.add(o); stack.append(o)
        if np.linalg.norm(np.mean(comp, 0) - c) < reach: pts += comp
    bm.free()
    u = np.cross(axis, [0, 0, 1.]); u /= np.linalg.norm(u); w = np.cross(axis, u)
    q = np.array(pts) - c
    h = hull(np.stack([q @ u, q @ w], 1))
    ring = np.concatenate([h, h[:1]])
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(ring, axis=0), axis=1))])
    N = 72 if s[-1] > .55 else 44
    k = np.linspace(0, s[-1], N + 1)[:-1]
    h = np.stack([np.interp(k, s, ring[:, i]) for i in (0, 1)], 1)
    for _ in range(2): h = .5 * h + .25 * (np.roll(h, 1, 0) + np.roll(h, -1, 0))
    tan = np.roll(h, -1, 0) - np.roll(h, 1, 0)
    nr = np.stack([tan[:, 1], -tan[:, 0]], 1); nr /= np.linalg.norm(nr, axis=1, keepdims=True)
    P = c + (h + nr * .0035)[:, :1] * u + (h + nr * .0035)[:, 1:] * w
    Nn = nr[:, :1] * u + nr[:, 1:] * w
    hw = .0062 if s[-1] > .55 else .0052
    V = np.concatenate([P - axis * hw, P + axis * hw]); NN = np.concatenate([Nn, Nn])
    T = []
    for i in range(N):
        j = (i + 1) % N
        if keep and not (keep(P[i]) and keep(P[j])): continue
        for tri in ((i, j, N + j), (i, N + j, N + i)):
            a, b, d = V[list(tri)]
            T.append(tri if np.cross(b - a, d - a) @ Nn[i] > 0 else tri[::-1])
    return V, NN, np.array(T)


bpy.ops.wm.read_factory_settings(use_empty=True)
v, f, parts = shape.load(SRC)
o = to_mesh(v, f)
for k, w in parts.items():
    g = o.vertex_groups.new(name=k)
    for i in np.nonzero(w > .001)[0]: g.add([int(i)], float(w[i]), 'REPLACE')
m = o.modifiers.new('s', 'SUBSURF'); m.levels = m.render_levels = 2
hi = applied(o)
V, T = arrays(hi)
P = {k: np.zeros(len(V)) for k in parts}
names = [g.name for g in o.vertex_groups]
for q in hi.vertices:
    for g in q.groups: P[names[g.group]][q.index] = g.weight
N0 = normals(V, T)
Z = smooth(zones(V, smooth(N0, T, 24), P), T, 3)
V = sculpt(V, N0)
hi.vertices.foreach_set('co', V.ravel()); hi.update()
N = normals(V, T)
bvh = BVHTree.FromPolygons([Vector(q) for q in V], [tuple(map(int, q)) for q in T])
ao = occlusion(V, N, bvh)
ao = smooth(ao[:, None], T, 4)[:, 0]
# Полость: разница нормали с её сглаженной версией усиливает границы мышц.
conv = ((smooth(V, T, 40) - V) * N).sum(1)
conv = smooth(conv[:, None], T, 4)[:, 0]
limit = 1 - .6 * np.maximum(P['hand'], P['head'])
cav = np.clip(conv * 260, -.5, .5) * limit
shade = np.clip(.18 + .86 * ao - .62 * np.maximum(cav, 0) + .16 * np.maximum(-cav, 0), .08, 1)

o2 = bpy.data.objects.new('hi', hi); bpy.context.collection.objects.link(o2)
o2.vertex_groups.clear()
# Плотность сетки нужна корпусу: лицо, кисти и стопы упрощаются сильнее.
g = o2.vertex_groups.new(name='coarse')
w = np.maximum.reduce([P['head'], P['hand'], 1 - ss(.07, .13, V[:, 1])])
for i in np.nonzero(w > .01)[0]: g.add([int(i)], float(w[i]), 'REPLACE')
C = int((w[T].mean(1) > .5).sum())
first = 1 - C * (1 - COARSE) / len(T)
m = o2.modifiers.new('d', 'DECIMATE'); m.ratio = first; m.vertex_group = 'coarse'
m = o2.modifiers.new('e', 'DECIMATE'); m.ratio = TRIS / (len(T) * first)
v2, t2 = arrays(applied(o2))
n2, s2, z2 = np.empty_like(v2), np.empty(len(v2)), np.empty((len(v2), len(ZONES)))
for i, q in enumerate(v2):
    loc, _, fi, _ = bvh.find_nearest(Vector(q))
    tri = T[fi]
    a, b, c = V[tri]; e0, e1, e2 = b - a, c - a, np.array(loc) - a
    d00, d01, d11, d20, d21 = e0 @ e0, e0 @ e1, e1 @ e1, e2 @ e0, e2 @ e1
    den = d00 * d11 - d01 * d01 + 1e-18
    y1, y2 = (d11 * d20 - d01 * d21) / den, (d00 * d21 - d01 * d20) / den
    bc = np.clip([1 - y1 - y2, y1, y2], 0, 1); bc /= bc.sum()
    n2[i], s2[i], z2[i] = bc @ N[tri], bc @ shade[tri], bc @ Z[tri]
n2 /= np.linalg.norm(n2, axis=1, keepdims=True)
print('LOW', len(v2), len(t2), 'torso', int(((np.abs(v2[:, 0]) < .2) & (v2[:, 1] > .9) & (v2[:, 1] < 1.44)).sum()), 'head', int((v2[:, 1] > 1.56).sum()))

# ---- лента ----
Y = (0, 1, 0)
def limb(group, y, side, lo=.5):
    """Центр и ось конечности на высоте y."""
    def c(h):
        s = (np.abs(V[:, 1] - h) < .012) & (V[:, 0] * side > 0) & (group > lo)
        return (V[s].min(0) + V[s].max(0)) / 2
    a, b = c(y + .03), c(y - .03)
    return c(y), a - b
torso = lambda y: (0, y, float(np.mean(V[(np.abs(V[:, 1] - y) < .01) & (np.abs(V[:, 0]) < .1)][:, 2])))
rings = []
def add(zone, *a, **k): rings.append((ZONES.index(zone), *tape(hi, *a, **k)))
add('neck', torso(1.505), (0, 1, .18), .06)
add('shoulders', torso(1.365), Y, .5)
for zn, y in (('chest', 1.295), ('waist', 1.115), ('belly', 1.058), ('lowerBelly', 1.005), ('hips', .965), ('glutes', .925), ('back', 1.235)):
    add(zn, torso(y), Y, .12)
add('backWidth', torso(1.285), Y, .12, keep=lambda p: p[2] < -.005)
for s, side in ((1, 'Left'), (-1, 'Right')):
    for zn, g, y in (('arm' + side, P['arm'], 1.232), ('triceps', P['arm'], 1.215), ('forearm' + side, P['fore'], 1.085),
                     ('leg' + side, 1 - P['arm'], .70), ('hamstring', 1 - P['arm'], .80), ('calf' + side, 1 - P['arm'], .345)):
        c, ax = limb(g, y, s)
        add(zn, c, ax, .07)

# ---- маркеры: (зона, x, y, сторона взгляда) ----
MARK = [('neck', 0, 1.50, 1), ('neck', 0, 1.50, -1), ('chest', .085, 1.325, 1), ('waist', .118, 1.125, 1), ('waist', 0, 1.085, -1),
        ('belly', 0, 1.13, 1), ('lowerBelly', 0, .975, 1), ('hips', .145, .955, 1), ('back', 0, 1.35, -1)]
for s, side in ((1, 'Left'), (-1, 'Right')):
    MARK += [('shoulders', s * .232, 1.36, 1), ('shoulders', s * .232, 1.36, -1), ('backWidth', s * .125, 1.25, -1),
             ('glutes', s * .075, .935, -1)]
    for zn, g, y, dirs in (('arm' + side, P['arm'], 1.225, (1,)), ('triceps', P['arm'], 1.225, (-1,)), ('forearm' + side, P['fore'], 1.06, (1, -1)),
                           ('leg' + side, 1 - P['arm'], .70, (1,)), ('hamstring', 1 - P['arm'], .70, (-1,)), ('calf' + side, 1 - P['arm'], .34, (1, -1))):
        c, _ = limb(g, y, s)
        MARK += [(zn, float(c[0]), y, d) for d in dirs]
marks = []
for zn, x, y, d in MARK:
    h = bvh.ray_cast(Vector((x, y, d)), Vector((0, 0, -d)))
    marks.append((ZONES.index(zn), np.array(h[0]), np.array(h[1])))

# ---- запись ----
S = 30000 / 2  # int16: 1 ед. = 1/15000 м
def vtx(v, n, s):
    a = np.zeros(len(v), dtype=[('p', '<i2', 3), ('n', 'i1', 3), ('s', 'u1')])
    q = v.copy(); q[:, 1] -= .875
    a['p'], a['n'], a['s'] = np.round(q * S), np.round(n * 127), np.round(np.clip(s, 0, 1) * 255)
    return a.tobytes()
blob = b'BODY' + struct.pack('<HHIHH', 1, len(v2), len(t2), len(rings), len(marks)) + struct.pack('<HH', len(ZONES), 0)
blob += vtx(v2, n2, s2) + t2.astype('<u2').tobytes()
for k in range(len(ZONES)):
    idx = np.nonzero(z2[:, k] > .02)[0]
    blob += struct.pack('<H', len(idx)) + idx.astype('<u2').tobytes() + np.round(z2[idx, k] * 255).astype('u1').tobytes()
    print('%-13s %5d' % (ZONES[k], len(idx)))
for k, rv, rn, rt in rings:
    blob += struct.pack('<HHH', k, len(rv), len(rt)) + vtx(rv, rn, np.ones(len(rv))) + rt.astype('<u2').tobytes()
for k, p, n in marks:
    blob += struct.pack('<H', k) + vtx(p[None], n[None], np.ones(1))
os.makedirs(os.path.dirname(os.path.abspath(OUT)), exist_ok=True)
open(OUT, 'wb').write(blob)
print('BIN', len(blob))
