# -*- coding: utf-8 -*-
"""Mondo 1 · scene di apertura v2: palme, navi e isole molto piu' dettagliate. 840x1200 (la meta' alta dello schermo)."""
import sys, math, random, time
sys.path.insert(0, '/home/claude/blender-menu')
import scenes as S
from scenes import *
import story1 as S1
S.W, S.H = 840, 1200

def mesh_obj(name, bm, m, smooth_=True):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = smooth_
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); o.data.materials.append(m); return o

def frond(L, rnd, droop=0.55, nl=13):
    """foglia di palma: nervatura curva con foglioline a destra e a sinistra"""
    bm = bmesh.new()
    def rib(t): return (0.0, L * t, -droop * L * t * t)
    for side in (-1, 1):
        for i in range(nl):
            t = (i + 0.5) / nl; x0, y0, z0 = rib(t); w = L * 0.30 * (1 - 0.65 * t) * (0.6 + 0.4 * math.sin(t * 3.0 + 0.4))
            tip = (side * w, y0 + L * 0.10 * (1 - t * 0.4), z0 - w * 0.55)
            a = bm.verts.new((x0, y0 - L * 0.018, z0)); b = bm.verts.new((x0, y0 + L * 0.018, z0)); c = bm.verts.new(tip)
            bm.faces.new((a, b, c))
    pts = [rib(i / 10) for i in range(11)]
    for i in range(10):
        a, b = pts[i], pts[i + 1]; w = L * 0.012 * (1 - i / 14)
        v = [bm.verts.new((a[0] - w, a[1], a[2])), bm.verts.new((a[0] + w, a[1], a[2])), bm.verts.new((b[0] + w, b[1], b[2])), bm.verts.new((b[0] - w, b[1], b[2]))]
        bm.faces.new(v)
    return bm

def palm2(x, y, s, rnd):
    bark = mat('bk', (0.46, 0.30, 0.15), 0.85); noise_bump(bark, 60, 0.5, color_var=True, var=0.2)
    lean = rnd.uniform(-0.45, 0.45); lean2 = rnd.uniform(-0.2, 0.2); H = s * 1.9
    pts = [(x + lean * (i / 10) ** 2 * s, y + lean2 * (i / 10) ** 2 * s, H * i / 10 + 0.05) for i in range(11)]
    tube_path(pts, 0.065 * s, bark, res=10)
    rm = mat('ring', (0.34, 0.21, 0.10), 0.9)
    for i in range(1, 10):   # anelli del tronco
        p = pts[i]; o = torus(0.062 * s, 0.014 * s, p, rm); 
    top = pts[-1]
    gl = ramp_mat_leaf()
    fr = [frond(s * rnd.uniform(0.85, 1.05), rnd, rnd.uniform(0.5, 0.8)) for _ in range(3)]
    ms = []
    for k in range(10):
        a = k / 10 * 6.283 + rnd.uniform(-0.12, 0.12)
        bmk = frond(s * rnd.uniform(0.8, 1.05), rnd, rnd.uniform(0.45, 0.85))
        o = mesh_obj('fr', bmk, gl, True); o.location = (top[0], top[1], top[2] + 0.02 * s)
        o.rotation_euler = (math.radians(rnd.uniform(-8, 18)), 0, a)
        o.rotation_mode = 'ZXY'; o.rotation_euler = (math.radians(rnd.uniform(-10, 14)), 0, a)
    cm = mat('coco', (0.22, 0.12, 0.05), 0.6)
    for k in range(3):
        a = k * 2.1 + rnd.uniform(-0.3, 0.3)
        sphere(0.07 * s, (top[0] + math.cos(a) * 0.09 * s, top[1] + math.sin(a) * 0.09 * s, top[2] - 0.05 * s), cm, 14)

_gl = None
def ramp_mat_leaf():
    m = bpy.data.materials.new('leaf'); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    nt = m.node_tree; oi = nt.nodes.new('ShaderNodeObjectInfo'); mr = nt.nodes.new('ShaderNodeMapRange')
    mr.inputs['To Min'].default_value = 0.85; mr.inputs['To Max'].default_value = 1.2
    nt.links.new(oi.outputs['Random'], mr.inputs['Value'])
    cr = nt.nodes.new('ShaderNodeCombineColor')
    nt.links.new(mr.outputs['Result'], cr.inputs['Green'])
    cr.inputs['Red'].default_value = 0.16; cr.inputs['Blue'].default_value = 0.06
    nt.links.new(cr.outputs['Color'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.55
    try: b.inputs['Subsurface Weight'].default_value = 0.15
    except Exception: pass
    m.use_backface_culling = False
    return m
S.palm = palm2

def bush(x, y, s, rnd):
    gm = mat('bush', (0.16, 0.46, 0.12), 0.8); noise_bump(gm, 40, 0.5, color_var=True, var=0.2)
    for i in range(rnd.randint(3, 5)):
        sphere(rnd.uniform(0.10, 0.17) * s, (x + rnd.uniform(-0.15, 0.15) * s, y + rnd.uniform(-0.1, 0.1) * s, 0.13 * s + rnd.uniform(0, 0.08) * s), gm, 16, scale=(1, 1, 0.8))
    fm = [mat('fb%d' % i, c, 0.5) for i, c in enumerate([(1, 0.9, 0.2), (1, 0.4, 0.5), (0.95, 0.95, 1)])]
    for i in range(5): sphere(0.018 * s, (x + rnd.uniform(-0.2, 0.2) * s, y - 0.1 * s + rnd.uniform(-0.08, 0.05) * s, 0.2 * s + rnd.uniform(0, 0.1) * s), fm[i % 3], 8)

def rocks(x, y, s, rnd, n=3):
    rm = mat('rk', (0.5, 0.48, 0.45), 0.8); noise_bump(rm, 25, 0.7, color_var=True, var=0.2)
    for i in range(n): sphere(rnd.uniform(0.06, 0.14) * s, (x + rnd.uniform(-0.3, 0.3) * s, y + rnd.uniform(-0.2, 0.2) * s, 0.06 * s), rm, 14, scale=(1.3, 1, 0.7))

def island2(x, y, s, sand, grass, rnd, palms=3, flag=None, rock=None, bushes=3):
    S.island(x, y, s, sand, grass, rnd, palms, flag, rock)
    for i in range(bushes):
        a = rnd.uniform(0, 6.28); d = rnd.uniform(0.15, 0.55); bush(x + math.cos(a) * d * s * 1.1, y + math.sin(a) * d * s * 0.8, s * rnd.uniform(0.7, 1.0), rnd)
    rocks(x + 0.9 * s, y - 0.45 * s, s, rnd, 3); rocks(x - 1.0 * s, y - 0.3 * s, s, rnd, 2)

def hull_mesh(m, L=1.7):
    bm = bmesh.new(); N, M = 26, 9; rows = []
    for i in range(N + 1):
        u = i / N; xx = -L + 2 * L * u
        w = 0.50 * (1 - u ** 2.6) * (0.55 + 0.45 * math.sin(math.pi * min(1, u * 1.1 + 0.05))) ; w = max(0.02, w * (1 if u > 0.04 else 0.55 + u * 11))
        dk = 0.42 + 0.34 * (u - 0.45) ** 2 * 2.2 + 0.22 * (u > 0.82) * ((u - 0.82) * 5)
        dp = 0.34 * (1 - 0.5 * u ** 3)
        row = []
        for j in range(M + 1):
            ph = j / M * math.pi
            row.append(bm.verts.new((xx, w * math.cos(ph) * (1 if True else 1), dk - dp * math.sin(ph) * (1 - 0.0))))
        rows.append(row)
    for i in range(N):
        for j in range(M): bm.faces.new((rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]))
    # coperta
    top = [r[0] for r in rows]; bot = [r[M] for r in rows]
    bm.faces.new([r[0] for r in rows] + [r[M] for r in reversed(rows)])
    return bm

def ship2(x, y, s, rot=0.0, sail=(0.13, 0.10, 0.12), skull=True):
    rnd = random.Random(int(x * 10 + y))
    wood = mat('hullw', (0.34, 0.17, 0.07), 0.8); noise_bump(wood, 70, 0.4, color_var=True, var=0.18)
    dark = mat('dkw', (0.20, 0.10, 0.04), 0.85); gold = mat('gld', (0.9, 0.7, 0.2), 0.35, 0.9, 0.3)
    root = bpy.data.objects.new('ship', None); bpy.context.collection.objects.link(root); root.location = (x, y, 0); root.rotation_euler = (0, 0, rot); root.scale = (s, s, s)
    def add(o): o.parent = root; return o
    h = mesh_obj('hull', hull_mesh(wood), wood); add(h)
    # fasce e oblo'
    for k in range(3):
        o = add(box(3.2, 0.03, 0.04, (0, -0.47 + 0.0, 0.18 + k * 0.1), dark, 0.0)); o.scale = (1, 1, 1)
    deck = add(box(2.9, 0.78, 0.04, (0.0, 0.0, 0.45), mat('dk2', (0.55, 0.38, 0.2), 0.8), 0.0))
    for sd in (-1, 1):   # parapetto
        add(box(2.7, 0.04, 0.12, (0.05, sd * 0.40, 0.56), dark, 0.01))
        for k in range(10): add(box(0.03, 0.03, 0.13, (-1.2 + k * 0.28, sd * 0.40, 0.52), dark, 0.0))
    add(box(0.75, 0.62, 0.34, (-1.15, 0, 0.64), wood, 0.02))                      # castello di poppa
    for k in range(3): add(sphere(0.045, (-1.15 + (k - 1) * 0.2, -0.325, 0.68), mat('wnd', (1.0, 0.8, 0.3), 0.3, emit=(1.0, 0.75, 0.25, 1.0)), 10))
    add(box(0.55, 0.52, 0.26, (1.2, 0, 0.58), wood, 0.02))                        # castello di prua
    bs = add(cyl(0.035, 1.0, (2.0, 0, 0.78), dark, rot=(0, math.radians(70), 0), verts=8))   # bompresso
    for (mx, mh) in ((-0.55, 2.9), (0.5, 3.3), (1.2, 2.2)):
        add(cyl(0.05, mh, (mx, 0, 0.45 + mh / 2), dark, verts=10))
    # vele: tre vele quadre con pancia, la maggiore con teschio
    sm = mat('sail', sail, 0.9)
    for (mx, zc, wd, hh) in ((-0.55, 2.25, 1.15, 1.25), (-0.55, 3.4, 0.95, 0.85), (0.5, 2.55, 1.3, 1.45), (0.5, 3.85, 1.0, 0.9), (1.2, 2.0, 0.8, 0.9)):
        bm = bmesh.new(); nx, nz = 10, 8; V = []
        for j in range(nz + 1):
            row = []
            for i in range(nx + 1):
                u = i / nx; v = j / nz; bulge = -0.26 * math.sin(math.pi * u) * math.sin(math.pi * v) * wd
                row.append(bm.verts.new((mx + (u - 0.5) * 0.06, -0.06 + bulge, zc + (v - 0.5) * hh)))   # NOTA: la vela e' nel piano XZ, la pancia verso la camera (-y)
            V.append(row)
        # il piano della vela e' XZ: scambio x con asse largo
        for r in V:
            for vv in r: pass
        bm.free()
        bm = bmesh.new(); V = []
        for j in range(nz + 1):
            row = []
            for i in range(nx + 1):
                u = i / nx; v = j / nz; bulge = -0.30 * math.sin(math.pi * u) * math.sin(math.pi * v) * 0.5
                row.append(bm.verts.new((mx + (u - 0.5) * wd, -0.07 + bulge, zc + (v - 0.5) * hh)))
            V.append(row)
        for j in range(nz):
            for i in range(nx): bm.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
        o = mesh_obj('sail', bm, sm); add(o)
        add(cyl(0.025, wd * 1.05, (mx, -0.07, zc + hh / 2), dark, rot=(0, math.radians(90), 0), verts=8))   # pennone
        if skull and (mx, zc) == (0.5, 2.55):
            wm = mat('bone', (0.95, 0.93, 0.85), 0.6)
            add(sphere(0.19, (mx, -0.20, zc + 0.12), wm, 20, scale=(1, 0.15, 1.05)))
            for sx in (-1, 1): add(sphere(0.05, (mx + sx * 0.07, -0.235, zc + 0.15), sm, 10, scale=(1, 0.25, 1)))
            add(box(0.05, 0.02, 0.1, (mx, -0.235, zc + 0.04), sm, 0.0))
            for ang in (35, -35):
                b = add(box(0.62, 0.03, 0.06, (mx, -0.19, zc - 0.17), wm, 0.01)); b.rotation_euler = (0, math.radians(ang), 0)
    # sartie
    rg = mat('rope', (0.15, 0.1, 0.06), 0.9)
    for (a, b) in (((-0.55, 0, 3.6), (-1.55, 0.38, 0.6)), ((0.5, 0, 4.1), (2.0, 0, 0.9)), ((0.5, 0, 4.1), (-1.3, 0, 0.8)), ((-0.55, 0, 3.6), (0.5, 0, 4.1)),
                   ((0.5, 0, 3.0), (0.4, -0.4, 0.58)), ((0.5, 0, 3.0), (0.4, 0.4, 0.58)), ((-0.55, 0, 2.9), (-0.4, -0.4, 0.58))):
        add(tube_path([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2 - 0.04), b], 0.012, rg, res=4))
    fm = mat('flg', (0.06, 0.06, 0.07), 0.7)
    add(box(0.45, 0.02, 0.28, (0.5 + 0.25, 0, 4.2), fm, 0.0))                       # bandiera nera
    add(sphere(0.06, (0.5, 0, 4.12), gold, 10))

def sunball(x, y, z, r, col=(1.0, 0.82, 0.5), e=7):
    sphere(r, (x, y, z), mat('sn', col, 0.3, emit=(*col, e)), 24)

def b1():
    rnd = random.Random(11)
    S.sky((1.0, 0.72, 0.48), (0.28, 0.35, 0.72), 1.0); S.sun(7, 175, 3.2, (1.0, 0.72, 0.42))
    S.sea((0.02, 0.22, 0.34), (0.55, 0.50, 0.50), 0.08, 0.14)
    S.cam(); island2(-0.6, 3.8, 1.4, (0.95, 0.82, 0.52), (0.28, 0.58, 0.14), rnd, 4, flag=(0.98, 0.78, 0.2))
    island2(5.0, 14, 1.2, (0.95, 0.82, 0.52), (0.28, 0.58, 0.14), rnd, 3)
    sunball(2, 160, 5.5, 9, (1.0, 0.78, 0.40), 9)
    for i in range(10): S.cloud(rnd.uniform(-45, 45), rnd.uniform(70, 120), rnd.uniform(6, 18), rnd.uniform(5, 10), rnd, (1.0, 0.72, 0.62))

def b2():
    rnd = random.Random(12)
    S.sky((0.98, 0.88, 0.7), (0.20, 0.5, 0.92), 1.0); S.sun(28, 170, 2.6, (1.0, 0.9, 0.7))
    S.sea((0.0, 0.34, 0.42), (0.18, 0.66, 0.66), 0.09)
    S.cam()
    island2(-2.6, 3.0, 1.0, (0.96, 0.84, 0.55), (0.3, 0.62, 0.16), rnd, 3, flag=(0.98, 0.78, 0.2))
    island2(2.3, 5.6, 1.1, (0.96, 0.84, 0.55), (0.3, 0.62, 0.16), rnd, 4)
    island2(-1.4, 11, 1.5, (0.95, 0.83, 0.55), (0.26, 0.58, 0.15), rnd, 4, rock=(0.5, 0.45, 0.4))
    island2(4.0, 17, 1.8, (0.95, 0.83, 0.55), (0.26, 0.58, 0.15), rnd, 5)
    island2(-5.0, 24, 2.2, (0.95, 0.83, 0.55), (0.26, 0.58, 0.15), rnd, 5)
    for i in range(12): S.cloud(rnd.uniform(-45, 45), rnd.uniform(60, 120), rnd.uniform(5, 16), rnd.uniform(5, 9), rnd, (1, 0.96, 0.9))

def b3():
    rnd = random.Random(13)
    S.sky((0.78, 0.62, 0.55), (0.14, 0.2, 0.42), 0.95); S.sun(12, 190, 1.7, (1.0, 0.78, 0.6))
    S.sea((0.02, 0.14, 0.22), (0.30, 0.34, 0.38), 0.14, 0.18)
    S.cam(); island2(-3.0, 3.0, 1.0, (0.9, 0.78, 0.5), (0.25, 0.5, 0.13), rnd, 3, flag=(0.98, 0.78, 0.2))
    ship2(1.6, 10, 1.15, rot=0.30); ship2(-2.6, 19, 1.35, rot=-0.18); ship2(6.5, 26, 1.5, rot=0.22)
    for i in range(22): S.cloud(rnd.uniform(-45, 45), rnd.uniform(50, 110), rnd.uniform(4, 18), rnd.uniform(6, 11), rnd, (0.52, 0.45, 0.48))

def b4():
    rnd = random.Random(14)
    S.sky((0.85, 0.92, 1.0), (0.10, 0.45, 0.95), 1.0); S.sun(40, 160, 3.0, (1.0, 0.94, 0.82))
    S.sea((0.0, 0.40, 0.50), (0.20, 0.72, 0.72), 0.08)
    S.cam(); island2(0.0, 3.3, 1.6, (0.97, 0.86, 0.58), (0.3, 0.66, 0.17), rnd, 5, flag=(0.98, 0.78, 0.2), bushes=5)
    island2(-5.0, 14, 1.3, (0.96, 0.84, 0.55), (0.3, 0.62, 0.16), rnd, 3)
    for i in range(9): S.cloud(rnd.uniform(-45, 45), rnd.uniform(70, 120), rnd.uniform(6, 16), rnd.uniform(5, 9), rnd, (1, 1, 1))

if __name__ == '__main__':
    what = sys.argv[sys.argv.index('--') + 1:]; t0 = time.time()
    for i, f in enumerate((b1, b2, b3, b4), 1):
        if str(i) in what: S.render_scene('storia/mondo1_%d.webp' % i, f, 40); print('scena', i, time.time() - t0, flush=True)
    print('done', time.time() - t0)
