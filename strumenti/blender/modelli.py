"""Modelli 3D di «Isole al Vento» fatti con Blender (bpy).
Uso:  python modelli.py [cartella_uscita] [nome ...]
Ogni modello esce come .glb con colori nei vertici (ombre di contatto comprese) e materiali con nome:
  mat = opaco, metal = metallo, glow = luminoso. Il gioco li sostituisce con tre materiali condivisi (leggero).
Le parti che si muovono sono nodi separati (rotore, testa, tavola_0 ...)."""
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix, noise
from mathutils.bvhtree import BVHTree

OUT = sys.argv[1] if len(sys.argv) > 1 else "../../godot-3d/art/models"
ONLY = set(sys.argv[2:])
TAU = math.tau


def lin(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c]


# tavolozza
LEGNO, LEGNO2, LEGNOS = "#a8713a", "#8a5a2c", "#5f3b1d"
PIETRA, PIETRA2, PIETRAS = "#b9b2a3", "#9a9486", "#6f6a62"
ORO, OTTONE, FERRO = "#f2bd3a", "#c98f2e", "#6a7480"
BIANCO, ROSSO, CORDA = "#f3eee0", "#c8402f", "#d2b277"


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for n in ("mat", "metal", "glow"):
        bpy.data.materials.new(n)


def finish(bm, col, mat="mat", bevel=0.0, seg=1, jit=0.0, smooth=35, name="p", shade=None):
    me = bpy.data.meshes.new(name)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    if bevel:
        m = ob.modifiers.new("b", "BEVEL")
        m.width, m.segments, m.limit_method, m.angle_limit = bevel, seg, "ANGLE", math.radians(40)
        dg = bpy.context.evaluated_depsgraph_get()
        me2 = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        ob.modifiers.clear()
        ob.data = me2
        me = me2
    me.materials.clear()
    me.materials.append(bpy.data.materials[mat])
    me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
    ca = me.color_attributes["Col"].data
    base = lin(col)
    rnd = random.Random(hash((name, len(me.polygons), round(me.vertices[0].co.x, 3), round(me.vertices[0].co.y, 3))) & 0xffff)
    k0 = 1 + rnd.uniform(-jit, jit)
    for p in me.polygons:
        k = k0 * (1 + rnd.uniform(-jit, jit) * .4)
        for li in p.loop_indices:
            c = shade(me.vertices[me.loops[li].vertex_index].co, p.normal) if shade else base
            ca[li].color = [min(1, x * k) for x in c] + [1]
    me.shade_smooth()
    if smooth < 180:
        me.set_sharp_from_angle(angle=math.radians(smooth))
    return ob


def xf(ob, loc=(0, 0, 0), rot=(0, 0, 0), sc=(1, 1, 1)):
    from mathutils import Euler
    ob.data.transform(Matrix.Translation(loc) @ Euler(rot).to_matrix().to_4x4() @ Matrix.Diagonal((*sc, 1)))
    return ob


def box(s, col, loc=(0, 0, 0), rot=(0, 0, 0), bevel=.012, taper=1.0, **k):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts:
        t = taper if v.co.z > 0 else 1
        v.co = Vector((v.co.x * s[0] * t, v.co.y * s[1] * t, v.co.z * s[2]))
    return xf(finish(bm, col, bevel=bevel, **k), loc, rot)


def cyl(r0, r1, h, col, loc=(0, 0, 0), rot=(0, 0, 0), n=12, bevel=.008, **k):
    """cilindro con la base in loc, verso +z"""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=n, radius1=r0, radius2=max(r1, 1e-4), depth=h)
    bmesh.ops.translate(bm, verts=bm.verts, vec=(0, 0, h / 2))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-3)
    return xf(finish(bm, col, bevel=bevel, **k), loc, rot)


def lathe(prof, col, loc=(0, 0, 0), rot=(0, 0, 0), n=16, bevel=0, **k):
    """solido di rotazione: prof = [(raggio, z) ...]"""
    bm = bmesh.new()
    rings = []
    for r, z in prof:
        if r < 1e-4:
            rings.append([bm.verts.new((0, 0, z))])
        else:
            rings.append([bm.verts.new((r * math.cos(TAU * i / n), r * math.sin(TAU * i / n), z)) for i in range(n)])
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            j = (i + 1) % n
            q = [a[i % len(a)], a[j % len(a)], b[j % len(b)], b[i % len(b)]]
            u = []
            for v in q:
                if v not in u:
                    u.append(v)
            if len(u) > 2:
                bm.faces.new(u)
    for r in (rings[0], rings[-1]):
        if len(r) > 2:
            bm.faces.new(r)
    return xf(finish(bm, col, bevel=bevel, **k), loc, rot)


def sphere(r, col, loc=(0, 0, 0), sc=(1, 1, 1), sub=2, **k):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    return xf(finish(bm, col, smooth=k.pop("smooth", 180), **k), loc, (0, 0, 0), sc)


def torus(R, r, col, loc=(0, 0, 0), rot=(0, 0, 0), n=20, m=6, sc=(1, 1, 1), **k):
    bm = bmesh.new()
    vs = [[bm.verts.new(((R + r * math.cos(TAU * j / m)) * math.cos(TAU * i / n), (R + r * math.cos(TAU * j / m)) * math.sin(TAU * i / n), r * math.sin(TAU * j / m))) for j in range(m)] for i in range(n)]
    for i in range(n):
        for j in range(m):
            bm.faces.new([vs[i][j], vs[(i + 1) % n][j], vs[(i + 1) % n][(j + 1) % m], vs[i][(j + 1) % m]])
    return xf(finish(bm, col, smooth=180, **k), loc, rot, sc)


def rod(a, b, r, col, n=8, r1=None, **k):
    a, b = Vector(a), Vector(b)
    d = b - a
    ob = cyl(r, r1 if r1 is not None else r, d.length, col, n=n, **k)
    ob.data.transform(Matrix.Translation(a) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4())
    return ob


def rope(a, b, sag, r=.014, seg=8, col=CORDA):
    a, b = Vector(a), Vector(b)
    pts = [a.lerp(b, i / seg) - Vector((0, 0, sag * 4 * (i / seg) * (1 - i / seg))) for i in range(seg + 1)]
    return [rod(p, q, r, col, n=5, bevel=0, smooth=180) for p, q in zip(pts, pts[1:])]


def rock(r, col, loc=(0, 0, 0), seed=0, sc=(1, 1, .8), sub=2, rough=.35, smooth=28, shade=None, cuts=7):
    """sasso: sfera con tagli piani e un po' di rumore, sfaccettature nette"""
    rnd = random.Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    for _ in range(cuts):
        n = Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, .8))).normalized()
        d = r * rnd.uniform(.62, .9)
        for v in bm.verts:
            e = v.co.dot(n) - d
            if e > 0:
                v.co -= n * e
    for v in bm.verts:
        v.co += v.co.normalized() * noise.noise(v.co * (2.2 / r) + Vector((seed, 0, 0))) * r * rough * .35
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=r * .06)
    ob = finish(bm, col, smooth=smooth, jit=.05, name="rock")
    xf(ob, loc, (0, 0, rnd.uniform(0, TAU)), sc)
    if shade:
        recolor(ob, shade)
    return ob


def recolor(ob, f):
    me = ob.data
    ca = me.color_attributes["Col"].data
    for p in me.polygons:
        for li in p.loop_indices:
            c = f(me.vertices[me.loops[li].vertex_index].co, p.normal)
            if c:
                ca[li].color = [min(1, x) for x in c] + [1]


def join(obs, name, pivot=None):
    flat = []
    for o in obs:
        flat += o if isinstance(o, list) else [o]
    bpy.ops.object.select_all(action="DESELECT")
    for o in flat:
        o.select_set(True)
    bpy.context.view_layer.objects.active = flat[0]
    if len(flat) > 1:
        bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    o.name = o.data.name = name
    if pivot:
        o.data.transform(Matrix.Translation(-Vector(pivot)))
        o.location = pivot
    return o


def ao(ground=True, n=40, dist=.45, strength=.75):
    """ombre di contatto nei vertici, calcolate con raggi su tutto il modello"""
    bpy.context.view_layer.update()
    obs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    vs, fs = [], []
    for o in obs:
        k = len(vs)
        vs += [o.matrix_world @ v.co for v in o.data.vertices]
        fs += [[k + i for i in p.vertices] for p in o.data.polygons]
    if ground:
        k = len(vs)
        vs += [Vector(p) for p in ((-3, -3, -.002), (3, -3, -.002), (3, 3, -.002), (-3, 3, -.002))]
        fs.append([k, k + 1, k + 2, k + 3])
    bvh = BVHTree.FromPolygons(vs, fs)
    rnd = random.Random(1)
    dirs = [Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, 1))).normalized() for _ in range(n)]
    for o in obs:
        me = o.data
        gi = {i for i, m in enumerate(me.materials) if m and m.name.startswith("glow")}
        ca = me.color_attributes["Col"].data
        cache = {}
        cn = me.corner_normals
        for p in me.polygons:
            if p.material_index in gi:
                continue
            for li in p.loop_indices:
                vi = me.loops[li].vertex_index
                nr = Vector(cn[li].vector)
                key = (vi, round(nr.x, 1), round(nr.y, 1), round(nr.z, 1))
                if key not in cache:
                    co = o.matrix_world @ me.vertices[vi].co
                    h = t = 0
                    for d in dirs:
                        w = d.dot(nr)
                        if w < 0:
                            d, w = -d, -w
                        t += w
                        hit = bvh.ray_cast(co + nr * .006, d, dist)
                        if hit[0] is not None:
                            h += w * (1 - hit[3] / dist)
                    cache[key] = 1 - strength * min(1, h / t * 1.25)
                k = cache[key]
                c = ca[li].color
                # le ombre virano un po' al freddo
                ca[li].color = (c[0] * k, c[1] * (k * .97 + .03), c[2] * (k * .92 + .08), 1)


MODELS = {}


def model(f):
    MODELS[f.__name__] = f
    return f


# ------------------------------------------------------------------ stazione meteo (anemometro vero a tre coppe)
@model
def stazione():
    base = [lathe([(.43, 0), (.43, .05), (.40, .075), (0, .075)], PIETRA2, n=8, smooth=30)]
    for i in range(8):
        a = TAU * (i + .5) / 8
        base.append(box((.2, .12, .05), PIETRA, (.31 * math.cos(a), .31 * math.sin(a), .088), (0, 0, a + math.pi / 2), .012, jit=.09, name="b%d" % i))
    # palo d'ottone e controventi
    P = Vector((-.05, .06, 0))
    base += [cyl(.075, .06, .09, PIETRAS, (P.x, P.y, .08), n=10), cyl(.03, .022, .95, FERRO, (P.x, P.y, .12), n=10, mat="metal")]
    for z in (.22, .62, 1.0):
        base.append(cyl(.042, .042, .03, OTTONE, (P.x, P.y, z), n=10, mat="metal"))
    for i in range(3):
        a = TAU * i / 3 + .5
        base.append(rod((P.x, P.y, .62), (.36 * math.cos(a), .36 * math.sin(a), .1), .006, FERRO, n=4, bevel=0))
    # banderuola su braccio
    base += [rod((P.x, P.y, .86), (P.x - .2, P.y, .86), .012, OTTONE, n=6, mat="metal", bevel=0), cyl(.012, .012, .1, OTTONE, (P.x - .2, P.y, .86), n=6, bevel=0, mat="metal")]
    # capannina bianca a persiane
    C = Vector((.2, -.12, 0))
    for sx in (-1, 1):
        for sy in (-1, 1):
            base.append(box((.025, .025, .2), LEGNO2, (C.x + sx * .085, C.y + sy * .07, .18), bevel=.004))
    base.append(box((.21, .18, .19), BIANCO, (C.x, C.y, .36), bevel=.01))
    for i in range(4):
        for r, s in (((.35, 0, 0), (C.x, C.y - .094, .295 + i * .042)), ((.35, 0, math.pi / 2), (C.x + .109, C.y, .295 + i * .042))):
            base.append(box((.17, .008, .034), "#dcd6c6", s, r, 0))
    base += [box((.28, .25, .03), ROSSO, (C.x, C.y, .475), bevel=.01, taper=.8), box((.17, .15, .025), ROSSO, (C.x, C.y, .5), bevel=.008, taper=.6)]
    join(base, "corpo")
    van = [box((.17, .008, .012), OTTONE, (0, 0, 0), bevel=0, mat="metal"), cyl(.028, 0, .06, ROSSO, (-.085, 0, 0), (0, -math.pi / 2, 0), n=6, bevel=0), box((.07, .008, .08), ROSSO, (.085, 0, 0), bevel=.002)]
    join(van, "banderuola").location = (P.x - .2, P.y, .97)
    rot = [cyl(.03, .024, .07, OTTONE, (0, 0, -.02), n=10, mat="metal"), sphere(.024, OTTONE, (0, 0, .05), sub=1, mat="metal")]
    for i in range(3):
        a = TAU * i / 3
        c, s = math.cos(a), math.sin(a)
        rot.append(rod((0, 0, .015), (.2 * c, .2 * s, .015), .009, FERRO, n=6, bevel=0, mat="metal"))
        cup = lathe([(0, -.075), (.04, -.064), (.066, -.035), (.075, 0), (.064, 0), (.054, -.03), (.032, -.052), (0, -.06)], "#37c8dc", n=10, smooth=60)
        xf(cup, (.25 * c, .25 * s, .015), (math.pi / 2, 0, a))
        rot.append(cup)
    join(rot, "rotore").location = (P.x, P.y, 1.09)
    ring = lathe([(.445, .0), (.475, .0), (.475, .035), (.455, .05), (.435, .035)], "#ffffff", n=24, smooth=40)
    join([ring], "anello")


# ------------------------------------------------------------------ base: piazzola lastricata con anello di squadra
@model
def base():
    o = [lathe([(.47, 0), (.47, .03), (.44, .055), (0, .055)], PIETRAS, n=20, smooth=30)]
    rnd = random.Random(4)
    for ring, (r, k, w) in enumerate(((.31, 11, .15), (.17, 7, .13))):
        for i in range(k):
            a = TAU * (i + ring * .5) / k
            o.append(box((w, TAU * r / k * .9, .03), PIETRA if rnd.random() > .3 else PIETRA2, (r * math.cos(a), r * math.sin(a), .062 + rnd.uniform(-.004, .006)), (0, 0, a), .01, jit=.08, name="l%d%d" % (ring, i)))
    o.append(cyl(.09, .085, .03, PIETRA, (0, 0, .05), n=8))
    for i in range(4):
        a = TAU * i / 4 + math.pi / 4
        x, y = .45 * math.cos(a), .45 * math.sin(a)
        o += [cyl(.05, .04, .12, PIETRA2, (x, y, 0), n=6, jit=.06), cyl(.055, .02, .035, PIETRA, (x, y, .12), n=6)]
    join(o, "corpo")
    join([torus(.405, .022, "#ffffff", (0, 0, .062), n=28, m=6)], "anello")


# ------------------------------------------------------------------ montagne
def roccia_col(neve, lava=False):
    A, B, S, G = (lin("#4a3c3a"), lin("#2f2627"), lin("#5a4a46"), lin("#3a3330")) if lava else (lin("#8b7f78"), lin("#665b59"), lin("#f4f8ff"), lin("#6d8a45"))

    def f(co, n):
        t = .5 + .5 * noise.noise(co * 5)
        c = [a * t + b * (1 - t) for a, b in zip(A, B)]
        # strati di roccia
        s = math.sin(co.z * 34 + noise.noise(co * 3.5) * 5)
        c = [x * (1 + .16 * s) for x in c]
        k = .74 + .36 * max(0, n.z)
        c = [x * k for x in c]
        if not lava and co.z < .16 and n.z > .1:
            return G
        if co.z > neve + noise.noise(co * 3) * .10 and n.z > .10:
            return S
        return c
    return f


def _monte(seed, h, lava=False):
    rnd = random.Random(seed)
    o = []

    def picco(x, y, r, hh, s):
        bm = bmesh.new()
        rings, seg = (10, 18) if r > .4 else (6, 12)
        g = []
        for i in range(rings):
            t = i / rings
            row = []
            for j in range(seg):
                a = TAU * j / seg
                spi = 1 + .2 * math.cos(a * 5 + s) * (1 - t * .5)          # costoloni
                rr = r * (1 - t) ** 1.02 * spi
                p = Vector((math.cos(a) * rr, math.sin(a) * rr, hh * t))
                d = noise.noise(p * 4.5 + Vector((s, 0, 0))) * .13 * r / .5 * (1 - t) ** .8 + noise.noise(p * 11 + Vector((s, 4, 0))) * .035 * r / .5 * (1 - t)
                p += Vector((math.cos(a) * d, math.sin(a) * d, d * .6 * math.sin(t * 3.14)))
                p.z = max(p.z, -.05) if i else -.05
                row.append(bm.verts.new(p))
            g.append(row)
        top = bm.verts.new((noise.noise(Vector((s, 1, 2))) * .05, 0, hh))
        for i in range(rings - 1):
            for j in range(seg):
                bm.faces.new([g[i][j], g[i][(j + 1) % seg], g[i + 1][(j + 1) % seg], g[i + 1][j]])
        for j in range(seg):
            bm.faces.new([g[-1][j], g[-1][(j + 1) % seg], top])
        bmesh.ops.triangulate(bm, faces=bm.faces)
        ob = finish(bm, "#888888", smooth=24, name="m")
        xf(ob, (x, y, 0))
        recolor(ob, roccia_col(h * .56, lava))
        return ob
    o.append(picco(.03, .1, .47, h, seed))
    o.append(picco(-.26, -.08, .27, h * .56, seed + 7))
    o.append(picco(.27, -.16, .23, h * .42, seed + 13))
    for i in range(5):
        a = rnd.uniform(3.4, 6.1)
        o.append(rock(rnd.uniform(.05, .1), "#7d726c" if not lava else "#3b3231", (.42 * math.cos(a), .4 * math.sin(a), .02), seed * 9 + i, sub=1))
    if not lava:                                                    # abeti nani e cespugli ai piedi
        for i in range(4):
            a = rnd.uniform(3.3, 6.2)
            x, y, k = .44 * math.cos(a), .41 * math.sin(a), rnd.uniform(.75, 1.15)
            o.append(cyl(.012, .009, .05 * k, "#6a4628", (x, y, 0), n=5, bevel=0))
            for q, (r, z, hh) in enumerate(((.058, .035, .075), (.045, .075, .065), (.03, .11, .06))):
                o.append(cyl(r * k, .002, hh * k, ("#2f6b34", "#3a7d3a", "#4a9044")[q], (x, y, z * k), n=7, bevel=0, smooth=20))
    if lava:
        for i in range(3):
            a = rnd.uniform(3.6, 5.8)
            o.append(rock(.035, "#ff6a1a", (.33 * math.cos(a), .33 * math.sin(a), .03), i, sub=1))
            o[-1].data.materials[0] = bpy.data.materials["glow"]
    join(o, "corpo")


for _i, (_s, _h) in enumerate(((3, 1.25), (11, 1.05), (23, 1.4))):
    MODELS["montagna_%d" % (_i + 1)] = (lambda s=_s, h=_h: _monte(s, h))
for _i, (_s, _h) in enumerate(((5, 1.2), (17, 1.0))):
    MODELS["montagna_lava_%d" % (_i + 1)] = (lambda s=_s, h=_h: _monte(s, h, True))


# ------------------------------------------------------------------ vulcano: cono a costoloni, cratere, colate con pozza
VPROF = [(.70, -.04), (.60, .07), (.515, .2), (.44, .35), (.375, .52), (.32, .69), (.275, .86), (.245, 1.0), (.235, 1.1)]


def _vr(a, z):
    """raggio del cono all'angolo a e alla quota z"""
    r = VPROF[-1][0]
    for (r1, z1), (r2, z2) in zip(VPROF, VPROF[1:]):
        if z <= z2:
            r = r1 + (r2 - r1) * (max(z, z1) - z1) / (z2 - z1)
            break
    k = min(1, max(0, (1.12 - z)) * 1.1)
    q = Vector((math.cos(a) * 1.6, math.sin(a) * 1.6, z * 2.2))
    return r * (1 + (.10 * math.cos(a * 6 + 1) + .06 * math.cos(a * 11 + .5) + .10 * noise.noise(q * 1.7)) * k + .035 * noise.noise(q * 4.5))


# (angolo di partenza, quota d'arrivo, larghezza, quanto serpeggia)
COLATE = ((4.55, -.01, .070, .16), (5.45, .16, .045, .10), (3.65, .30, .040, -.12), (2.3, .34, .035, .1), (.7, .4, .035, .08))


def _colata_pts(a0, zf, w, sw, n=16):
    out = []
    for i in range(n + 1):
        t = i / n
        z = 1.115 + (zf - 1.115) * t
        a = a0 + sw * math.sin(t * 5.2) * t + .04 * math.sin(i * 1.9)
        r = _vr(a, z) + .012
        out.append((Vector((math.cos(a) * r, math.sin(a) * r, z)), a, w * (.75 + .35 * math.sin(i * 1.3 + a0) * .5 + .5 * t), t))
    return out


@model
def vulcano():
    seg, rows = 52, 20
    bm, g = bmesh.new(), []
    for i in range(rows + 1):
        z = -.04 + 1.14 * i / rows
        row = []
        for j in range(seg):
            a = TAU * j / seg
            r = _vr(a, z)
            # gradoni di roccia
            r += .012 * math.sin(z * 38 + 2.5 * math.sin(a * 3)) * min(1, (1.1 - z) * 3)
            zz = z + (.05 * noise.noise(Vector((math.cos(a) * 2, math.sin(a) * 2, 3))) if i == rows else 0)
            row.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, zz)))
        g.append(row)
    for rr, z in ((.195, 1.06), (.165, .96), (.12, .9)):
        g.append([bm.verts.new((math.cos(TAU * j / seg) * rr, math.sin(TAU * j / seg) * rr, z)) for j in range(seg)])
    for a, b in zip(g, g[1:]):
        for j in range(seg):
            bm.faces.new([a[j], a[(j + 1) % seg], b[(j + 1) % seg], b[j]])
    bm.faces.new(g[-1])
    bmesh.ops.triangulate(bm, faces=bm.faces)
    A, B, C, H = lin("#6a4e46"), lin("#332728"), lin("#8a4a34"), lin("#ff6a1c")
    fiumi = [p for c in COLATE for p, _, _, _ in _colata_pts(*c)]

    def sh(co, n):
        t = .5 + .5 * noise.noise(co * 7)
        s = .5 + .5 * math.sin(co.z * 30 + noise.noise(co * 4) * 4)
        c = [a * t + b * (1 - t) for a, b in zip(A, B)]
        c = [x * (.72 + .28 * s) for x in c]
        k = max(0, min(1, (co.z - .72) / .4)) * .55                # in cima la roccia e' bruciata, rossiccia
        c = [x * (1 - k) + y * k for x, y in zip(c, C)]
        c = [x * (.7 + .5 * max(0, n.z)) for x in c]
        d = min((co - p).length for p in fiumi)                    # la lava scalda la roccia vicina
        h = max(0, 1 - d / .13) ** 2 * .55
        if math.hypot(co.x, co.y) < .21 and co.z > .85:
            h = max(h, .75)
        return [x * (1 - h) + y * h for x, y in zip(c, H)]
    o = [finish(bm, "#444444", smooth=30, name="cono", shade=sh)]
    rnd = random.Random(12)
    for i in range(13):                                             # massi al piede e sul bordo del cratere
        a = rnd.uniform(0, TAU)
        if i < 9:
            r = _vr(a, 0) + rnd.uniform(-.03, .06)
            o.append(rock(rnd.uniform(.045, .1), "#4a3a37", (r * math.cos(a), r * math.sin(a), .02), i + 40))
        else:
            o.append(rock(rnd.uniform(.035, .055), "#5a3c34", (.235 * math.cos(a), .235 * math.sin(a), 1.09), i + 40))
    join(o, "corpo")
    # lava: nel colore c'e' solo l'informazione per lo shader (r = calore, g = distanza lungo la colata, b = lontano dal centro)
    lv = []
    raw = lambda ob, f: recolor(ob, f)
    for k, (a0, zf, w, sw) in enumerate(COLATE):
        pts = _colata_pts(a0, zf, w, sw)
        bm = bmesh.new()
        L, info = [], {}
        for p, a, ww, t in pts:
            side = Vector((-math.sin(a), math.cos(a), 0)) * ww
            out = Vector((math.cos(a), math.sin(a), .25)).normalized()
            row = []
            for m, up, b in ((-1, -.006, 1), (-.5, .017, .5), (0, .024, 0), (.5, .017, .5), (1, -.006, 1)):
                v = bm.verts.new(p + side * m + out * up)
                info[tuple(round(x, 4) for x in v.co)] = (1 - .55 * t, t * (1.115 - zf) * .8, b)
                row.append(v)
            L.append(row)
        for a, b in zip(L, L[1:]):
            for i in range(4):
                bm.faces.new([a[i], a[i + 1], b[i + 1], b[i]])
        ob = finish(bm, "#ff6010", mat="glow", smooth=180, name="colata%d" % k)
        raw(ob, lambda co, n, q=info: q.get(tuple(round(x, 4) for x in co), (.6, .3, .5)))
        lv.append(ob)
    # lago nel cratere
    d = cyl(.19, .19, .01, "#ffb02e", (0, 0, 1.0), n=24, bevel=0, mat="glow")
    raw(d, lambda co, n: (1, .02, .1 if math.hypot(co.x, co.y) < .1 else .75))
    lv.append(d)
    # pozza ai piedi della colata grande
    p, a, ww, _ = _colata_pts(*COLATE[0])[-1]
    bm = bmesh.new()
    c0 = Vector((p.x * 1.06, p.y * 1.06, .018))
    c = bm.verts.new(c0)
    ring = []
    for i in range(18):
        q = TAU * i / 18
        rr = .15 * (1 + .22 * math.sin(q * 3 + 1) + .1 * math.sin(q * 5))
        ring.append(bm.verts.new((c0.x + math.cos(q) * rr * 1.25, c0.y + math.sin(q) * rr * .8, .008)))
    for i in range(18):
        bm.faces.new([c, ring[i], ring[(i + 1) % 18]])
    ob = finish(bm, "#ff6010", mat="glow", smooth=180, name="pozza")
    raw(ob, lambda co, n: (.62, .95, 0 if co.z > .012 else 1))
    lv.append(ob)
    join(lv, "lava")


# ------------------------------------------------------------------ casella di terreno: bordi smussati e un po' irregolari
@model
def zolla():
    bm = bmesh.new()
    n, h = 6, .7
    pts = []
    for s in range(4):                                             # contorno con angoli arrotondati
        for i in range(n):
            t = i / n
            x = -.5 + t
            k = .012 * noise.noise(Vector((s * 3 + t * 4, 1.5, 0))) if i else 0
            y = -.497 + abs(k)
            if i == 0:
                pts.append(((-.482, -.496), s))
                pts.append(((-.496, -.482), s, 1))
                continue
            pts.append(((x, y), s))
    ring = []
    for q in pts:
        (x, y), s = q[0], q[1]
        a = s * math.pi / 2
        ring.append((math.atan2(x * math.sin(a) + y * math.cos(a), x * math.cos(a) - y * math.sin(a)), x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)))
    ring.sort()
    lv = [(1, -.7), (1, -.035), (.988, -.011), (.965, 0)]
    R = [[bm.verts.new((x * k, y * k, z)) for _, x, y in ring] for k, z in lv]
    m = len(ring)
    for a, b in zip(R, R[1:]):
        for i in range(m):
            bm.faces.new([a[i], a[(i + 1) % m], b[(i + 1) % m], b[i]])
    bm.faces.new(R[-1])
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    join([finish(bm, "#ffffff", smooth=50, name="z")], "corpo")


# ------------------------------------------------------------------ acqua: cascata, scogli, canne
@model
def cascata():
    """telo d'acqua che esce dal bordo (fronte verso -y); verde del colore = quota lungo la caduta"""
    bm = bmesh.new()
    prof = [(.06, 0.0), (-.02, .004), (-.075, -.02), (-.115, -.08), (-.14, -.2), (-.16, -.5), (-.175, -1.0), (-.185, -1.7), (-.19, -2.6)]
    nx = 9
    g = [[bm.verts.new((-.5 + i / (nx - 1), y - .018 * math.sin(i * 2.1) * min(1, k / 3), z)) for i in range(nx)] for k, (y, z) in enumerate(prof)]
    for a, b in zip(g, g[1:]):
        for i in range(nx - 1):
            bm.faces.new([a[i], b[i], b[i + 1], a[i + 1]])
    ob = finish(bm, "#ffffff", smooth=180, name="c")
    if sum(p.normal.y for p in ob.data.polygons) > 0:
        ob.data.flip_normals()
    recolor(ob, lambda co, n: (abs(co.x) * 2, min(1, -co.z / 2.6) if co.z < 0 else 0, 0))
    join([ob], "corpo")


def _scoglio(seed):
    rnd = random.Random(seed)
    o = []
    for i, (x, y, r) in enumerate(((0, 0, .15), (.15, .05, .085), (-.13, .07, .07), (.05, -.13, .05))):
        def sh(co, n):
            if co.z < .015 + .015 * noise.noise(co * 9):
                return lin("#3e4a4a")                              # riga bagnata
            if n.z > .55 and co.z > r * .55:
                return lin("#7d9a52")                              # muschio
            return None
        o.append(rock(r, "#8d8983", (x, y, r * .22), seed + i, sc=(1, 1, .95 + rnd.uniform(-.1, .25)), shade=sh))
    join(o, "corpo")


MODELS["scoglio_1"] = lambda: _scoglio(31)
MODELS["scoglio_2"] = lambda: _scoglio(47)


@model
def canne():
    rnd = random.Random(8)
    o = [_foglia(rnd.uniform(0, TAU), rnd.uniform(.2, .36), .014, rnd.uniform(.03, .11), rnd.choice(("#6f9a3a", "#8ab04a", "#55812e")), (rnd.uniform(-.09, .09), rnd.uniform(-.07, .07))) for _ in range(12)]
    for x, y, h in ((.02, .0, .4), (-.06, .04, .34), (.08, -.03, .3)):
        o += [rod((x, y, 0), (x + .02, y, h), .005, "#7d9a48", n=4, bevel=0), rod((x + .02, y, h - .02), (x + .024, y, h + .06), .014, "#7a4a26", n=6, bevel=0, smooth=180)]
    join(o, "corpo")


# ------------------------------------------------------------------ sottobosco e terre di lava
@model
def cespuglio():
    rnd = random.Random(5)
    o = []
    for i, (x, y, r) in enumerate(((0, 0, .12), (.11, .03, .09), (-.1, .02, .085), (.03, -.08, .08))):
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r)
        for v in bm.verts:
            v.co += v.co.normalized() * noise.noise(v.co * 26 + Vector((i, 0, 0))) * r * .3
        d, l = lin("#1f5420"), lin("#6fae3c")
        ob = finish(bm, "#4f8f30", smooth=20, name="c", jit=.1, shade=lambda co, n: [p + (q - p) * max(0, min(1, co.z / r * .5 + .5)) for p, q in zip(d, l)])
        o.append(xf(ob, (x, y, r * .62), (0, 0, i), (1, 1, .85)))
    for _ in range(6):
        a = rnd.uniform(0, TAU)
        o.append(sphere(.011, "#e2463a", (.1 * math.cos(a), .09 * math.sin(a) - .02, rnd.uniform(.1, .17)), sub=1))
    join(o, "corpo")


@model
def ceppo():
    o = [lathe([(.1, 0), (.075, .03), (.065, .1), (.063, .12)], "#6f4a2b", n=11, smooth=40), cyl(.06, .06, .006, "#d9b27c", (0, 0, .118), n=11, bevel=0), cyl(.035, .035, .004, "#b98a52", (0, 0, .123), n=11, bevel=0)]
    for a in (.4, 2.3, 4.4):
        o.append(rod((.05 * math.cos(a), .05 * math.sin(a), .03), (.14 * math.cos(a), .14 * math.sin(a), 0), .025, "#6a4628", n=6, r1=.008, bevel=0))
    o += [sphere(.03, "#7aa642", (-.05, .03, .1), (1.3, 1, .5), sub=1), sphere(.022, "#d9a24a", (.075, -.02, .06), (1.2, 1, .35), sub=1)]
    join(o, "corpo")


@model
def lapillo():
    """bomba di lava lanciata dal vulcano"""
    o = [rock(.085, "#4a2f28", (0, 0, 0), 5, sc=(1, 1, 1), sub=2)]
    for i in range(5):
        a = i * 1.25
        o.append(rock(.045, "#ff8a22" if i % 2 else "#ffc040", (.05 * math.cos(a), .05 * math.sin(a), .045 * math.sin(i * 2.1)), i, sub=1))
        o[-1].data.materials[0] = bpy.data.materials["glow"]
    join(o, "corpo")


# ------------------------------------------------------------------ ponte (parti separate per l'animazione)
@model
def ponte():
    for i, sx in enumerate((-.42, .42)):
        join([rod((sx, -.51, -.06), (sx, .51, -.06), .05, LEGNOS, n=8, bevel=0)], "trave_%d" % i)
    rnd = random.Random(2)
    for i in range(7):
        w = .9 + rnd.uniform(-.03, .03)
        y = -.43 + i * .1435
        b = [box((w, .125, .045), (LEGNO, LEGNO2, "#b88045")[i % 3], (0, 0, 0), (0, 0, rnd.uniform(-.025, .025)), .012, jit=.07, name="t%d" % i)]
        b += [cyl(.011, .011, .012, FERRO, (sx, 0, .02), n=6, bevel=0) for sx in (-.4, .4)]
        join(b, "tavola_%d" % i).location = (rnd.uniform(-.01, .01), y, .0)
    k = 0
    for sx in (-.44, .44):
        for sy in (-.44, .44):
            # paletto robusto con fascia chiara in cima: resta sempre li' a segnare dove nasce il ponte
            join([cyl(.056, .046, .42, LEGNO2, (0, 0, -.10), n=9, jit=.05), cyl(.053, .052, .07, "#f4e6c0", (0, 0, .235), n=9), cyl(.062, .036, .045, "#d8452e", (0, 0, .315), n=9), torus(.054, .014, CORDA, (0, 0, .175), n=10, m=5), torus(.053, .014, CORDA, (0, 0, .2), n=10, m=5)], "palo_%d" % k).location = (sx, sy, 0)
            k += 1
    for i, sx in enumerate((-.44, .44)):
        join(rope((sx, -.44, .19), (sx, .44, .19), .07), "corda_%d" % i)


@model
def zattera():
    o = []
    rnd = random.Random(5)
    for i in range(6):
        L = .92 + rnd.uniform(-.05, .05)
        x = -.375 + i * .15
        o += [rod((x, -L / 2, 0), (x, L / 2, 0), .076, (LEGNO, LEGNO2, "#b88045")[i % 3], n=9, bevel=.01, jit=.07, name="r%d" % i)]
        for s in (-1, 1):
            o.append(rod((x, s * L / 2, 0), (x, s * (L / 2 + .004), 0), .055, "#e0b878", n=9, bevel=0))
    for sy in (-.28, .28):
        o.append(rod((-.46, sy, .085), (.46, sy, .085), .028, LEGNOS, n=7, bevel=0))
        for i in range(6):
            o.append(torus(.045, .013, CORDA, (-.375 + i * .15, sy, .075), (math.pi / 2, 0, .4), n=8, m=4))
    join(o, "corpo")


# ------------------------------------------------------------------ faro e forziere (traguardi)
@model
def faro():
    o = [rock(.17, PIETRA2, (.24 * math.cos(a), .22 * math.sin(a), .0), i, sc=(1, 1, .55)) for i, a in enumerate((.3, 1.5, 2.8, 4.0, 5.2))]
    R = [(.215, .06), (.2, .22), (.182, .38), (.165, .54), (.15, .7)]
    for i, ((r0, z0), (r1, z1)) in enumerate(zip(R, R[1:])):
        o.append(lathe([(r0, z0), (r1, z1)], ROSSO if i % 2 else BIANCO, n=18, smooth=40))
    o += [lathe([(.15, .7), (.21, .72), (.21, .75), (0, .75)], PIETRA, n=18, smooth=30), box((.09, .03, .15), LEGNOS, (0, -.205, .16), bevel=.01), torus(.05, .012, PIETRA, (0, -.21, .235), (math.pi / 2, 0, 0), n=12, m=5)]
    for i in range(10):
        a = TAU * i / 10
        o.append(cyl(.007, .007, .09, FERRO, (.195 * math.cos(a), .195 * math.sin(a), .75), n=5, bevel=0))
    o.append(torus(.195, .008, FERRO, (0, 0, .84), n=20, m=5))
    for i in range(6):
        a = TAU * i / 6
        o.append(cyl(.009, .009, .16, FERRO, (.115 * math.cos(a), .115 * math.sin(a), .75), n=5, bevel=0))
    o += [lathe([(.15, .91), (.13, .96), (.05, 1.04), (0, 1.05)], ROSSO, n=18, smooth=40), sphere(.022, ORO, (0, 0, 1.07), sub=1, mat="metal")]
    for z, a in ((.36, -1.5), (.56, -1.75)):
        o.append(box((.045, .02, .06), "#ffd873", (.18 * math.cos(a), .18 * math.sin(a), z), (0, 0, a + math.pi / 2), .006, mat="glow"))
    join(o, "corpo")
    join([lathe([(.075, .76), (.095, .8), (.095, .87), (.07, .905)], "#ffe27a", n=14, smooth=60, mat="glow")], "lampada")


@model
def forziere():
    o = [box((.44, .28, .18), LEGNO, (0, 0, .1), bevel=.014)]
    for x in (-.17, 0, .17):
        o.append(box((.035, .295, .19), OTTONE, (x, 0, .1), bevel=.006, mat="metal"))
    lid = lathe([(.142, -.22), (.142, .22)], LEGNO2, n=20, smooth=40)
    xf(lid, (0, 0, .19), (0, math.pi / 2, 0), (1, 1, 1))
    o.append(lid)
    for x in (-.17, 0, .17):
        b = lathe([(.15, -.018), (.15, .018)], OTTONE, n=20, smooth=40, mat="metal")
        o.append(xf(b, (x, 0, .19), (0, math.pi / 2, 0)))
    o += [box((.08, .03, .09), ORO, (0, -.155, .18), bevel=.01, mat="metal"), cyl(.014, .014, .02, "#2a1a0c", (0, -.17, .185), (math.pi / 2, 0, 0), n=8, bevel=0)]
    join(o, "corpo")


# ------------------------------------------------------------------ oggetti da raccogliere
@model
def moneta():
    o = [cyl(.17, .17, .045, ORO, (0, .0225, .0), (math.pi / 2, 0, 0), n=24, bevel=.01, mat="metal")]
    for s in (-1, 1):
        o.append(torus(.14, .012, OTTONE, (0, s * .024, 0), (math.pi / 2, 0, 0), n=24, m=5, mat="metal"))
        for i in range(4):          # piccola rosa dei venti
            a = TAU * i / 4
            o.append(box((.036, .016, .095), "#ffe28a", (.045 * math.sin(a), s * .024, .045 * math.cos(a)), (0, a, 0), 0, taper=.05, mat="metal"))
    join(o, "corpo")


@model
def cuore():
    bm = bmesh.new()
    n, lay = 28, ((0, .07), (.55, .055), (.85, .03), (1, 0))
    def p(t):
        return Vector((16 * math.sin(t) ** 3, 0, 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))) * .0115
    for s in (-1, 1):
        c = bm.verts.new((0, s * .075, 0))
        prev = None
        for k, th in lay[1:]:
            row = [bm.verts.new(p(TAU * i / n) * k + Vector((0, s * th, 0))) for i in range(n)]
            for i in range(n):
                j = (i + 1) % n
                bm.faces.new([c, row[i], row[j]] if prev is None else [prev[i], row[i], row[j], prev[j]])
            prev = row
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.002)
    join([finish(bm, "#ff4f6a", smooth=180, name="cuore")], "corpo")


# ------------------------------------------------------------------ nuove meccaniche: barile, balista, torre di guardia
@model
def barile():
    prof = [(.125, 0), (.15, .08), (.162, .17), (.15, .26), (.125, .34)]
    W3 = [lin(c) for c in (LEGNO, LEGNO2, "#b5522c")]

    def doghe(co, n):
        i = int((math.atan2(co.y, co.x) / TAU + 1) * 12 + .5) % 2
        return W3[2] if .115 < co.z < .225 else W3[i]
    b = lathe([(r, z) for r, z in prof] + [(.108, .34), (.108, .325), (0, .325)], LEGNO, n=24, smooth=40, shade=None)
    recolor(b, doghe)
    o = [b]
    for r, z in ((.139, .045), (.157, .11), (.157, .23), (.139, .295)):
        o.append(lathe([(r, z - .014), (r + .008, z - .012), (r + .008, z + .012), (r, z + .014)], FERRO, n=24, smooth=40, mat="metal"))
    # fiamma dipinta davanti e miccia
    for a in (-1.57, .5, 2.6):
        bm = bmesh.new()
        pts = [(0, -.045), (.03, -.02), (.028, .012), (.012, .005), (.004, .048), (-.016, .012), (-.03, .008), (-.028, -.025)]
        vs = [bm.verts.new((x, 0, z)) for x, z in pts]
        bm.faces.new(vs)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        f = finish(bm, "#ffd23a", mat="glow", name="fiamma")
        o.append(xf(f, (.166 * math.cos(a), .166 * math.sin(a), .17), (0, 0, a + math.pi / 2)))
    o += [cyl(.02, .02, .02, FERRO, (.03, 0, .325), n=8, bevel=0), rod((.03, 0, .34), (.05, -.02, .4), .008, CORDA, n=5, bevel=0), rod((.05, -.02, .4), (.085, -.03, .43), .008, CORDA, n=5, bevel=0)]
    join(o, "corpo")
    join([sphere(.017, "#ffb52e", (.09, -.032, .435), sub=1, mat="glow")], "scintilla")


@model
def balista():
    o = [lathe([(.4, 0), (.4, .03), (.37, .05), (0, .05)], PIETRA2, n=12, smooth=30)]
    for i in range(3):
        a = TAU * i / 3 + math.pi / 2
        o.append(rod((.27 * math.cos(a), .27 * math.sin(a), .05), (0, 0, .36), .035, LEGNO2, n=6, jit=.05))
    o += [cyl(.055, .055, .1, FERRO, (0, 0, .3), n=10, mat="metal"), torus(.2, .014, LEGNOS, (0, 0, .15), n=12, m=5)]
    join(o, "corpo")
    # testa girevole: punta verso -y (davanti)
    t = [box((.085, .72, .07), LEGNO, (0, 0, .0), bevel=.012), box((.04, .7, .03), LEGNOS, (0, 0, .045), bevel=.006), box((.22, .09, .13), LEGNO2, (0, -.24, .02), bevel=.014)]
    for s in (-1, 1):
        t.append(cyl(.035, .035, .15, OTTONE, (s * .09, -.24, -.055), n=10, mat="metal"))
        pts = [Vector((s * .09, -.24, .02)), Vector((s * .22, -.255, .02)), Vector((s * .34, -.21, .02)), Vector((s * .42, -.12, .02))]
        for i, (a, b) in enumerate(zip(pts, pts[1:])):
            t.append(rod(a, b, .028 - i * .006, "#7a3f1f", n=7, r1=.022 - i * .006, bevel=0))
        t.append(rod(pts[-1], (0, .16, .06), .006, CORDA, n=4, bevel=0))
    t += [cyl(.05, .05, .17, LEGNOS, (-.085, .3, .0), (0, math.pi / 2, 0), n=10)]
    for s in (-1, 1):
        for i in range(4):
            a = TAU * i / 4 + .4
            t.append(rod((s * .1, .3, 0), (s * .1, .3 + .075 * math.cos(a), .075 * math.sin(a)), .009, FERRO, n=5, bevel=0))
    join(t, "testa").location = (0, 0, .43)
    d = _dardo_parts()
    j = join(d, "dardo")
    j.location = (0, 0, .5)


def _dardo_parts():
    d = [rod((0, .2, 0), (0, -.36, 0), .014, "#d9b277", n=6, bevel=0), cyl(.034, 0, .1, FERRO, (0, -.35, 0), (math.pi / 2, 0, 0), n=6, bevel=0, mat="metal")]
    for i in range(3):
        a = TAU * i / 3
        d.append(box((.004, .1, .045), ROSSO, (.028 * math.sin(a), .16, .028 * math.cos(a)), (0, a, 0), 0))
    return d


@model
def dardo():
    join(_dardo_parts(), "corpo")


@model
def torre():
    """altura per una pedina: piano a 0.42"""
    o = [lathe([(.46, 0), (.44, .06), (.4, .08)], PIETRAS, n=14, smooth=25)]
    rnd = random.Random(8)
    for k in range(3):
        n = 10
        r = .385 - k * .012
        for i in range(n):
            a = TAU * (i + .5 * (k % 2)) / n
            o.append(box((.09, TAU * r / n * .95, .098), (PIETRA, PIETRA2, "#a79f8f")[rnd.randrange(3)], (r * math.cos(a), r * math.sin(a), .12 + k * .1), (0, 0, a), .014, jit=.08, name="s%d%d" % (k, i)))
    o += [cyl(.37, .36, .3, PIETRAS, (0, 0, .05), n=14, bevel=0), cyl(.43, .43, .035, LEGNOS, (0, 0, .365), n=14, bevel=.006)]
    for i in range(6):
        x = -.35 + i * .14
        w = 2 * math.sqrt(max(.01, .425 ** 2 - x * x))
        o.append(box((.13, w * .97, .03), (LEGNO, LEGNO2, "#b88045")[i % 3], (x, 0, .405), bevel=.008, jit=.06, name="p%d" % i))
    for i in range(9):          # merli solo dietro e ai lati, davanti resta aperto
        a = math.pi * (-.12 + 1.24 * i / 8)
        o.append(box((.07, .1, .13), PIETRA if i % 2 else PIETRA2, (.415 * math.cos(a), .415 * math.sin(a), .47), (0, 0, a), .014, jit=.06, name="m%d" % i))
    for i in range(4):          # scaletta davanti
        o.append(rod((-.09, -.44 + i * .012, .07 + i * .09), (.09, -.44 + i * .012, .07 + i * .09), .014, LEGNO, n=6, bevel=0))
    for s in (-1, 1):
        o.append(rod((s * .1, -.46, 0), (s * .1, -.41, .4), .016, LEGNO2, n=6, bevel=0))
    join(o, "corpo")


# ------------------------------------------------------------------ decorazioni piccole (tante copie, quindi pochi triangoli)
def _foglia(a, h, w, bend, col, base=(0, 0)):
    bm = bmesh.new()
    c, s = math.cos(a), math.sin(a)
    rows = []
    for t in (0, .5, 1):
        off = bend * t * t
        x, y = base[0] + c * off, base[1] + s * off
        ww = w * (1 - t) if t < 1 else 0
        rows.append([Vector((x - s * ww, y + c * ww, h * t)), Vector((x + s * ww, y - c * ww, h * t))])
    v = [[bm.verts.new(p) for p in r] for r in rows[:2]] + [[bm.verts.new(rows[2][0])]]
    bm.faces.new([v[0][0], v[0][1], v[1][1], v[1][0]])
    bm.faces.new([v[1][0], v[1][1], v[2][0]])
    d, l = [x * .55 for x in lin(col)], lin(col)
    return finish(bm, col, smooth=180, name="f", shade=lambda co, n: [p + (q - p) * min(1, co.z / h) for p, q in zip(d, l)])


@model
def erba():
    rnd = random.Random(3)
    join([_foglia(rnd.uniform(0, TAU), rnd.uniform(.09, .17), .013, rnd.uniform(.02, .07), rnd.choice(("#7fb83a", "#96c94a", "#5f9c30")), (rnd.uniform(-.05, .05), rnd.uniform(-.05, .05))) for _ in range(11)], "corpo")


def _fiori(cols, seed):
    rnd = random.Random(seed)
    o = []
    for i in range(4):
        x, y, h = rnd.uniform(-.1, .1), rnd.uniform(-.1, .1), rnd.uniform(.07, .13)
        o.append(rod((x, y, 0), (x, y, h), .005, "#4f8a2a", n=3, bevel=0))
        c = cols[i % len(cols)]
        bm = bmesh.new()
        for k in range(5):          # petali piatti: due triangoli l'uno
            a = TAU * k / 5
            q = [(0, 0), (.026, .015), (.042, 0), (.026, -.015)]
            bm.faces.new([bm.verts.new((x + p * math.cos(a) - w * math.sin(a), y + p * math.sin(a) + w * math.cos(a), h + p * .25)) for p, w in q])
        o.append(finish(bm, c, smooth=180, name="petali"))
        o.append(box((.018, .018, .012), "#ffd23a", (x, y, h + .006), bevel=0))
    for _ in range(4):
        o.append(_foglia(rnd.uniform(0, TAU), .07, .012, .04, "#6fae35", (rnd.uniform(-.08, .08), rnd.uniform(-.08, .08))))
    join(o, "corpo")


MODELS["fiori_1"] = lambda: _fiori(["#ffffff", "#ffe9f0"], 1)
MODELS["fiori_2"] = lambda: _fiori(["#e8508a", "#f59ac0"], 2)
MODELS["fiori_3"] = lambda: _fiori(["#6a7cf0", "#9fb0ff"], 3)


@model
def funghi():
    o = []
    for x, y, h, r in ((0, 0, .1, .055), (.08, .03, .065, .037), (-.05, .06, .05, .03)):
        o += [cyl(.018, .013, h, "#efe4cc", (x, y, 0), n=7, bevel=0), lathe([(r, h - .006), (r * .92, h + r * .3), (r * .55, h + r * .7), (0, h + r * .8)], "#d23b2c", (x, y, 0), n=10, smooth=60)]
        for a in (.4, 2.2, 4.2):
            o.append(sphere(r * .16, "#fff6e6", (x + r * .55 * math.cos(a), y + r * .55 * math.sin(a), h + r * .66), sub=1))
    join(o, "corpo")


def _sassi(col, seed):
    rnd = random.Random(seed)
    join([rock(r, col, (x, y, r * .3), seed + i, sub=2) for i, (x, y, r) in enumerate(((0, 0, .085), (.11, .04, .05), (-.06, -.08, .04)))], "corpo")


MODELS["sassi_1"] = lambda: _sassi("#a49c90", 2)
MODELS["sassi_2"] = lambda: _sassi("#8f8a86", 9)
MODELS["sassi_lava"] = lambda: _sassi("#5a4c48", 5)


@model
def cristalli():
    rnd = random.Random(6)
    o = []
    for i in range(6):
        a, t, h = TAU * i / 6, rnd.uniform(.15, .5), rnd.uniform(.12, .26)
        r = rnd.uniform(.022, .036)
        c = lathe([(r * .8, 0), (r, h * .7), (0, h)], ("#9fdcf5", "#c9f0ff", "#74c3ea")[i % 3], n=5, smooth=10)
        o.append(xf(c, (.04 * math.cos(a), .04 * math.sin(a), -.01), (-t * math.sin(a), t * math.cos(a), 0)))
    join(o, "corpo")


@model
def tronco():
    o = [rod((-.16, -.03, .05), (.15, .05, .055), .055, "#7a5230", n=10, bevel=0), rod((.15, .05, .055), (.156, .052, .055), .046, "#d8b077", n=10, bevel=0), rod((-.02, 0, .08), (.03, -.07, .17), .018, "#6d4828", n=6, bevel=0)]
    o += [sphere(.05, "#6f9e3a", (-.07, .0, .09), (1.3, .8, .4), sub=1), sphere(.035, "#7fb044", (.05, .04, .1), (1.2, .8, .4), sub=1)]
    join(o, "corpo")


@model
def ninfea():
    o = []
    for x, y, r, a0 in ((0, 0, .1, .5), (.14, .07, .065, 2.4), (-.06, .13, .055, 4)):
        bm = bmesh.new()
        c = bm.verts.new((x, y, .012))
        vs = [bm.verts.new((x + r * math.cos(a0 + 5.6 * i / 11), y + r * math.sin(a0 + 5.6 * i / 11), .02)) for i in range(12)]
        for p, q in zip(vs, vs[1:]):
            bm.faces.new([c, p, q])
        o.append(finish(bm, "#4d9a3c", smooth=180, name="n", jit=.1))
    for k, (n, r, t) in enumerate(((7, .036, .75), (5, .022, .35))):
        for i in range(n):
            a = TAU * i / n + k * .4
            o.append(xf(sphere(.02, "#ff9ec4" if k == 0 else "#ffd0e2", sub=1), (r * math.cos(a), r * math.sin(a), .035 + k * .015), (0, -t, a), (1.3, .7, .35)))
    o.append(sphere(.012, "#ffd23a", (0, 0, .055), sub=1))
    join(o, "corpo")


@model
def colonna():
    o = [box((.17, .17, .05), PIETRA2, (0, 0, .025), bevel=.012), lathe([(.066, .05), (.07, .07), (.06, .085), (.056, .25), (.045, .3), (.0, .27)], PIETRA, n=12, smooth=40)]
    b = lathe([(.055, -.08), (.055, .08)], PIETRA, n=12, smooth=40)
    o += [xf(b, (.14, -.09, .052), (0, math.pi / 2, .6)), rock(.035, PIETRA2, (-.1, -.12, .012), 3), sphere(.03, "#7fa84a", (.03, .0, .27), (1.4, 1, .5), sub=1)]
    join(o, "corpo")


# ------------------------------------------------------------------ bordo dell'isola: scogliera sotto il campo (fronte verso -y)
def _scogliera(seed):
    rnd = random.Random(seed)
    bm = bmesh.new()
    nx, nz = 9, 8
    A, B, E = lin("#7a5a3c"), lin("#54402f"), lin("#8d8378")
    g = []
    for j in range(nz):
        t = j / (nz - 1)
        row = []
        for i in range(nx):
            x = -.5 + i / (nx - 1)
            # ai lati il profilo coincide con i pezzi vicini
            edge = min(1, min(i, nx - 1 - i) / 2)
            dep = -.02 - .16 * math.sin(min(1, t * 1.6) * 2.2) + .75 * t * t
            d = (noise.noise(Vector((x * 4 + seed * 3, t * 5, seed))) * .16 + .05 * math.sin(t * 17)) * edge * min(1, t * 4)
            z = -.02 - t * 1.25 - (.32 * abs(noise.noise(Vector((x * 5, seed * 2.0, 1)))) * edge if j == nz - 1 else 0)
            row.append(bm.verts.new((x, dep + d, z)))
        g.append(row)
    for a, b in zip(g, g[1:]):
        for i in range(nx - 1):
            bm.faces.new([a[i], a[i + 1], b[i + 1], b[i]])
    bmesh.ops.triangulate(bm, faces=bm.faces)

    def sh(co, n):
        s = .5 + .5 * math.sin(co.z * 13 + noise.noise(co * 3) * 3)
        c = [a * s + b * (1 - s) for a, b in zip(A, B)] if co.z > -.42 else [e * (.75 + .3 * s) for e in E]
        k = max(.22, 1 + co.z * .62)
        return [c[0] * k, c[1] * k, c[2] * (k * .85 + .15)]
    ob = finish(bm, "#775533", smooth=24, name="sc", shade=sh)
    # la faccia deve guardare in fuori
    me = ob.data
    if sum(p.normal.y for p in me.polygons) > 0:
        me.flip_normals()
    o = [ob]
    join(o, "corpo")


@model
def frangia():
    """zolla d'erba che sporge dal bordo: bianca, la colora il gioco secondo il mondo"""
    rnd, o = random.Random(4), []
    for i in range(6):
        o.append(sphere(.09, "#ffffff", (-.42 + i * .168 + rnd.uniform(-.02, .02), -.02, -.035), (1.15, .55, rnd.uniform(.55, 1.0)), sub=1))
    join(o, "corpo")


# ------------------------------------------------------------------ alberi (tanti in campo: pochi triangoli, forme piene)
def _verde(d, l, z0, z1, cen=None):
    d, l = lin(d), lin(l)

    def f(co, n):
        t = max(0, min(1, (co.z - z0) / (z1 - z0))) * .55 + .45 * max(0, n.z * .5 + .5)
        t = max(0, min(1, t + noise.noise(co * 14) * .22))
        return [a + (b - a) * t for a, b in zip(d, l)]
    return f


def _tronco(h, r, col="#6b4527", piega=0.0, n=7):
    bm = bmesh.new()
    R = []
    for i in range(5):
        t = i / 4
        k = r * (1.55 if i == 0 else 1 - .45 * t)
        R.append([bm.verts.new((piega * t * t + math.cos(TAU * j / n) * k * (1 + (.25 * (j % 2) if i == 0 else 0)), math.sin(TAU * j / n) * k * (1 + (.25 * (j % 2) if i == 0 else 0)), h * t)) for j in range(n)])
    for a, b in zip(R, R[1:]):
        for j in range(n):
            bm.faces.new([a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]])
    d, l = lin("#3e2716"), lin(col)
    return finish(bm, col, smooth=40, name="t", shade=lambda co, nn: [a + (b - a) * min(1, .35 + co.z / h * .5 + .3 * math.sin(co.x * 90 + co.y * 70)) for a, b in zip(d, l)])


def _pino(seed, h, r, strati, d, l):
    """palchi di rami a stella, con le punte che pendono"""
    rnd = random.Random(seed)
    o = [_tronco(h * .3, .035)]
    for s in range(strati):
        t = s / (strati - 1)
        z = h * (.17 + .60 * t)
        rr = r * (1 - .72 * t)
        hh = h * (.36 - .10 * t)
        m = 9 - (s > strati // 2) * 2
        bm = bmesh.new()
        top = bm.verts.new((0, 0, z + hh))
        ph = rnd.uniform(0, TAU)
        mid, out = [], []
        for j in range(m * 2):
            a = ph + TAU * j / (m * 2)
            pt = j % 2 == 0
            q = rr * ((1.0 + rnd.uniform(-.08, .12)) if pt else .70)
            mid.append(bm.verts.new((math.cos(a) * q * .5, math.sin(a) * q * .5, z + hh * (.46 if pt else .38))))
            out.append(bm.verts.new((math.cos(a) * q, math.sin(a) * q, z - (.045 if pt else -.012) * h)))
        c = bm.verts.new((0, 0, z + hh * .12))
        k = m * 2
        for j in range(k):
            bm.faces.new([top, mid[j], mid[(j + 1) % k]])
            bm.faces.new([mid[j], out[j], out[(j + 1) % k], mid[(j + 1) % k]])
            bm.faces.new([c, out[(j + 1) % k], out[j]])
        bmesh.ops.triangulate(bm, faces=bm.faces)
        D, L = lin(d), lin(l)

        def f(co, n, z=z, rr=rr):
            e = min(1, math.hypot(co.x, co.y) / rr)                 # punte chiare, dentro scuro
            q = .12 + .75 * e ** 1.6 * max(0, n.z + .25) + .18 * t
            return [a + (b - a) * max(0, min(1, q)) for a, b in zip(D, L)] if n.z > -.2 else [a * .5 for a in D]
        o.append(finish(bm, d, smooth=18, name="r%d" % s, shade=f))
    join(o, "corpo")


def _chioma(palle, d, l, z0, z1):
    o = []
    for i, (x, y, z, r, sub) in enumerate(palle):
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
        for v in bm.verts:
            u = v.co.normalized()
            v.co += u * r * (noise.noise(u * 2.3 + Vector((i * 3, 0, 0))) * .30 + noise.noise(u * 6 + Vector((i, 9, 0))) * .16)
            v.co.z *= .88
            v.co += Vector((x, y, z))
        o.append(finish(bm, d, smooth=16, name="c%d" % i, jit=.05, shade=_verde(d, l, z0, z1)))
    return o


def _latifoglia(seed, h, d, l, frutti=None):
    rnd = random.Random(seed)
    o = [_tronco(h * .5, .042, "#7a5230", rnd.uniform(-.04, .04))]
    for a in (.6, 2.8, 4.6):
        o.append(rod((0, 0, h * .33), (.13 * math.cos(a), .13 * math.sin(a), h * .55), .016, "#6b4527", n=5, bevel=0))
    # una palla centrale e due corone: la chioma sembra fatta di ciuffi
    p = [(0, 0, h * .78, .19, 2)]
    for i in range(6):
        a = TAU * i / 6 + rnd.uniform(-.2, .2) + seed
        p.append((.17 * math.cos(a), .17 * math.sin(a), h * rnd.uniform(.54, .62), rnd.uniform(.115, .145), 1))
    for i in range(4):
        a = TAU * i / 4 + seed + .5
        p.append((.125 * math.cos(a), .125 * math.sin(a), h * rnd.uniform(.80, .88), rnd.uniform(.085, .115), 1))
    o += _chioma(p, d, l, h * .38, h * 1.0)
    if frutti:
        for i in range(8):
            a, e = rnd.uniform(3.4, 6.0), rnd.uniform(-.1, .8)
            o.append(sphere(.018, frutti, (.25 * math.cos(a) * math.cos(e), .27 * math.sin(a) * math.cos(e), h * .66 + .2 * math.sin(e)), sub=1))
    join(o, "corpo")


def _palma(seed, h, piega):
    rnd = random.Random(seed)
    o = []
    N = 8
    pts = [Vector((piega * (i / N) ** 1.7, 0, h * i / N)) for i in range(N + 1)]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        o.append(rod(a, b + (b - a) * .15, .036 - .012 * i / N, "#b08a58" if i % 2 else "#94703f", n=7, r1=.030 - .010 * i / N, bevel=0))
    c = pts[-1]
    for k in range(9):
        a = TAU * k / 9 + rnd.uniform(-.15, .15)
        ln, up = rnd.uniform(.30, .38), rnd.uniform(.07, .16)
        bm = bmesh.new()
        rows = []
        for i in range(6):
            t = i / 5
            q = c + Vector((math.cos(a), math.sin(a), 0)) * ln * t + Vector((0, 0, up * math.sin(t * 2.6) * 1.1 - .30 * t ** 2.4))
            w = (.055 * math.sin(math.pi * min(1, t * .85 + .12)) + .004) * (1 if i % 2 else .72)
            sd = Vector((-math.sin(a), math.cos(a), 0)) * w
            rows.append((bm.verts.new(q - sd - Vector((0, 0, .022 * (t > 0)))), bm.verts.new(q), bm.verts.new(q + sd - Vector((0, 0, .022 * (t > 0))))))
        for p, q in zip(rows, rows[1:]):
            for u, v in ((0, 1), (1, 2)):
                bm.faces.new([p[u], p[v], q[v], q[u]])
        # doppia faccia: il gioco disegna solo il davanti
        g = bmesh.ops.duplicate(bm, geom=list(bm.verts) + list(bm.edges) + list(bm.faces))
        nf = [f for f in g["geom"] if isinstance(f, bmesh.types.BMFace)]
        me = bpy.data.meshes.new("x")
        D, L = lin("#2f7a30"), lin("#9ad04c")
        ob = finish(bm, "#4f9a3a", smooth=30, name="f", shade=lambda co, n: [p + (q - p) * max(0, min(1, .35 + .5 * abs(n.z) + noise.noise(co * 20) * .3)) for p, q in zip(D, L)])
        half = len(ob.data.polygons) // 2
        up_ = [p.index for p in ob.data.polygons if p.normal.z < 0 and p.index < half] + [p.index for p in ob.data.polygons if p.normal.z > 0 and p.index >= half]
        b2 = bmesh.new()
        b2.from_mesh(ob.data)
        b2.faces.ensure_lookup_table()
        for i in up_:
            b2.faces[i].normal_flip()
        b2.to_mesh(ob.data)
        b2.free()
        o.append(ob)
    for a in (.5, 2.4, 4.4):
        o.append(sphere(.035, "#7a4f2a", c + Vector((.045 * math.cos(a), .045 * math.sin(a), -.03)), sub=1))
    join(o, "corpo")


def _secco(seed, h, col, col2, brace=False):
    """albero spoglio: tronco che si biforca tre volte"""
    rnd = random.Random(seed)
    o = []

    def ramo(p, d, ln, r, liv):
        q = p + d * ln
        o.append(rod(p, q, r, col if liv < 2 else col2, n=6 if liv < 2 else 4, r1=r * .62, bevel=0, smooth=60))
        if brace and liv == 2 and rnd.random() < .5:
            s = rock(r * 1.5, "#ff8a22", q, rnd.randrange(99), sub=1)
            s.data.materials[0] = bpy.data.materials["mat"]
            o.append(s)
        if liv >= 3:
            return
        for k in range(2 if liv else 3):
            a = rnd.uniform(0, TAU) if liv else TAU * k / 3 + rnd.uniform(-.4, .4)
            e = rnd.uniform(.5, .85)
            nd = (d + Vector((math.cos(a), math.sin(a), rnd.uniform(-.05, .3))) * e).normalized()
            ramo(q, nd, ln * rnd.uniform(.55, .72), r * .6, liv + 1)
    ramo(Vector((0, 0, -.02)), Vector((rnd.uniform(-.1, .1), 0, 1)).normalized(), h * .42, .042, 0)
    for a in (.3, 2.2, 4.1):
        o.append(rod((0, 0, .05), (.1 * math.cos(a), .1 * math.sin(a), -.01), .025, col, n=5, r1=.008, bevel=0))
    join(o, "corpo")


ALBERI = {
    "alb_pino_1": lambda: _pino(1, 1.0, .30, 5, "#245a35", "#86cc62"),
    "alb_pino_2": lambda: _pino(2, .82, .29, 4, "#2c6638", "#9ad868"),
    "alb_pino_3": lambda: _pino(3, 1.18, .28, 6, "#225240", "#74bd74"),
    "alb_latifoglia_1": lambda: _latifoglia(4, .92, "#2a6424", "#9fd24e"),
    "alb_latifoglia_2": lambda: _latifoglia(9, .84, "#35701f", "#b8d850", "#e0483a"),
    "alb_palma_1": lambda: _palma(5, .80, .16),
    "alb_palma_2": lambda: _palma(6, .66, -.13),
    "alb_spoglio_1": lambda: _secco(7, .95, "#8d7c6c", "#a99a88"),
    "alb_bruciato_1": lambda: _secco(12, .85, "#2b2423", "#3d322e", True),
}
MODELS.update(ALBERI)


for _i in range(3):
    MODELS["scogliera_%d" % (_i + 1)] = (lambda s=_i + 1: _scogliera(s))

# modelli con dati per lo shader nel colore: niente ombre ne conversione
RAW = {"cascata", "zolla"}
NO_GROUND = {"lapillo", "frangia", "scogliera_1", "scogliera_2", "scogliera_3", "ponte", "zattera", "moneta", "cuore", "dardo"}
SMALL = {"erba", "fiori_1", "fiori_2", "fiori_3", "funghi", "ninfea"}

if __name__ == "__main__":
    import os
    os.makedirs(OUT, exist_ok=True)
    tot = 0
    for nm, f in MODELS.items():
        if ONLY and nm not in ONLY:
            continue
        clear()
        f()
        if nm not in ("erba", "ninfea", "canne") and nm not in RAW:
            ao(ground=nm not in NO_GROUND, dist=.16 if nm in SMALL else .4, strength=.5 if nm in ALBERI else .75)
        tr = 0
        for o in bpy.context.scene.objects:
            # nel file i colori vanno in sRGB: il gioco li legge con vertex_color_is_srgb
            for q in ([] if nm in RAW or (nm == "vulcano" and o.name == "lava") else o.data.color_attributes["Col"].data):
                q.color = [(x * 12.92 if x <= .0031308 else 1.055 * x ** (1 / 2.4) - .055) for x in q.color[:3]] + [1]
            o.data.calc_loop_triangles()
            tr += len(o.data.loop_triangles)
            o.data.color_attributes.active_color = o.data.color_attributes["Col"]
            o.data.color_attributes.render_color_index = 0
        p = os.path.abspath(os.path.join(OUT, nm + ".glb"))
        bpy.ops.export_scene.gltf(filepath=p, export_format="GLB", export_yup=True, export_apply=True, export_texcoords=False, export_normals=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_materials="EXPORT", export_animations=False, export_skins=False, export_morph=False)
        tot += os.path.getsize(p)
        print("MODELLO %-18s %5d triangoli %6d KB" % (nm, tr, os.path.getsize(p) // 1024), flush=True)
    print("TOTALE KB", tot // 1024)
