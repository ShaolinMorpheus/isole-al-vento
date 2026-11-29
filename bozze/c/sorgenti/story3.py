# -*- coding: utf-8 -*-
"""Mondi 2-10 · scene di apertura (4 per mondo), 840x1200. Stile e camera come story2 (mondo 1)."""
import sys, math, random, time
sys.path.insert(0, '/home/claude/blender-menu')
import scenes as S
from scenes import *
import story2 as S2
from story2 import mesh_obj, island2, ship2, rocks, bush, palm2
S.W, S.H = 840, 1200

# ------------------------------------------------------------------ materiali
def mat_height(name, low, high, z0, z1, rough=0.85, bump=14, noise_amt=0.35, emit_low=None):
    """colore che cambia con la quota (roccia -> neve, scuro -> chiaro)"""
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    tc = nt.nodes.new('ShaderNodeTexCoord'); sp = nt.nodes.new('ShaderNodeSeparateXYZ'); nz = nt.nodes.new('ShaderNodeTexNoise')
    nz.inputs['Scale'].default_value = 6.0; nz.inputs['Detail'].default_value = 8
    nt.links.new(tc.outputs['Object'], nz.inputs['Vector']); nt.links.new(tc.outputs['Object'], sp.inputs['Vector'])
    ad = nt.nodes.new('ShaderNodeMath'); ad.operation = 'ADD'; mu = nt.nodes.new('ShaderNodeMath'); mu.operation = 'MULTIPLY'; mu.inputs[1].default_value = noise_amt
    nt.links.new(nz.outputs['Fac'], mu.inputs[0]); nt.links.new(sp.outputs['Z'], ad.inputs[0]); nt.links.new(mu.outputs['Value'], ad.inputs[1])
    mr = nt.nodes.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = z0; mr.inputs['From Max'].default_value = z1
    nt.links.new(ad.outputs['Value'], mr.inputs['Value'])
    mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.inputs['A'].default_value = (*low, 1); mx.inputs['B'].default_value = (*high, 1)
    nt.links.new(mr.outputs['Result'], mx.inputs['Factor']); nt.links.new(mx.outputs['Result'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = rough
    bp = nt.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = 0.5; bp.inputs['Distance'].default_value = 0.1
    nz2 = nt.nodes.new('ShaderNodeTexNoise'); nz2.inputs['Scale'].default_value = bump; nz2.inputs['Detail'].default_value = 10
    nt.links.new(tc.outputs['Object'], nz2.inputs['Vector']); nt.links.new(nz2.outputs['Fac'], bp.inputs['Height']); nt.links.new(bp.outputs['Normal'], b.inputs['Normal'])
    return m

def glow(x, y, z, col, power=300, r=0.5):
    bpy.ops.object.light_add(type='POINT', location=(x, y, z)); l = bpy.context.active_object
    l.data.energy = power; l.data.color = col; l.data.shadow_soft_size = r

# ------------------------------------------------------------------ terreno
def ground(ca, cb, amp=0.5, hills=0.35, size=140, scale=0.22, seed=5, rough=0.95, ymin=-12, ymax=110):
    n = 230; bm = bmesh.new(); vs = []
    for j in range(n + 1):
        row = []
        for i in range(n + 1):
            x = (i / n - 0.5) * size; y = ymin + (j / n) * (ymax - ymin)
            ax = max(0.0, abs(x) - 4.5)
            z = amp * noise.fractal((x * scale + seed, y * scale, 0), 0.9, 2.0, 5) + hills * ax ** 1.35 * (0.6 + 0.8 * noise.noise((x * 0.18 + 9, y * 0.18, 2.0)) + 0.4)
            z += 0.0 if y > -4 else 0.0
            row.append(bm.verts.new((x, y, z)))
        vs.append(row)
    for j in range(n):
        for i in range(n): bm.faces.new((vs[j][i], vs[j][i + 1], vs[j + 1][i + 1], vs[j + 1][i]))
    me = bpy.data.meshes.new('gnd'); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    o = bpy.data.objects.new('gnd', me); bpy.context.collection.objects.link(o)
    m = bpy.data.materials.new('gnd'); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    nz = nt.nodes.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 1.2; nz.inputs['Detail'].default_value = 8
    mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.inputs['A'].default_value = (*ca, 1); mx.inputs['B'].default_value = (*cb, 1)
    nt.links.new(nz.outputs['Fac'], mx.inputs['Factor']); nt.links.new(mx.outputs['Result'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = rough
    nz2 = nt.nodes.new('ShaderNodeTexNoise'); nz2.inputs['Scale'].default_value = 28; nz2.inputs['Detail'].default_value = 8
    bp = nt.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = 0.4; bp.inputs['Distance'].default_value = 0.06
    nt.links.new(nz2.outputs['Fac'], bp.inputs['Height']); nt.links.new(bp.outputs['Normal'], b.inputs['Normal'])
    o.data.materials.append(m)

def lake(x, y, rx, ry, col=(0.1, 0.3, 0.4), z=0.12, rough=0.08, emit=None):
    m = mat('lk', col, rough, 0.0, emit=emit)
    return sphere(1.0, (x, y, z), m, 48, scale=(rx, ry, 0.05))

# ------------------------------------------------------------------ vegetazione e rocce
def pine(x, y, s, rnd, col=(0.06, 0.28, 0.14), snow=False):
    tm = mat('trk', (0.28, 0.16, 0.08), 0.9); cyl(0.07 * s, 0.7 * s, (x, y, 0.35 * s), tm, verts=8)
    gm = mat('pn', col, 0.85); noise_bump(gm, 30, 0.5, color_var=True, var=0.2)
    sm = mat('sn', (0.95, 0.97, 1.0), 0.6)
    for k in range(5):
        r = (0.62 - 0.1 * k) * s; z = (0.5 + 0.38 * k) * s
        bpy.ops.mesh.primitive_cone_add(vertices=14, radius1=r, radius2=0.0, depth=0.78 * s, location=(x, y, z + 0.3 * s)); o = bpy.context.active_object
        o.data.materials.append(gm); smooth(o)
        if snow:
            bpy.ops.mesh.primitive_cone_add(vertices=14, radius1=r * 0.78, radius2=0.0, depth=0.5 * s, location=(x, y, z + 0.5 * s)); o2 = bpy.context.active_object
            o2.data.materials.append(sm); smooth(o2)

def tree_round(x, y, s, rnd, col=(0.10, 0.34, 0.10), trunk=(0.30, 0.18, 0.09)):
    tm = mat('trk', trunk, 0.9); noise_bump(tm, 40, 0.5)
    cyl(0.09 * s, 1.0 * s, (x, y, 0.5 * s), tm, verts=8)
    gm = mat('ln', col, 0.8); noise_bump(gm, 30, 0.5, color_var=True, var=0.25)
    for i in range(5):
        sphere(rnd.uniform(0.38, 0.55) * s, (x + rnd.uniform(-0.4, 0.4) * s, y + rnd.uniform(-0.3, 0.3) * s, (1.25 + rnd.uniform(-0.05, 0.5)) * s), gm, 20, scale=(1, 1, 0.85))

def old_tree(x, y, s, rnd, col=(0.10, 0.28, 0.12)):
    """albero antico e storto, con radici"""
    bark = mat('ob', (0.22, 0.14, 0.09), 0.95); noise_bump(bark, 50, 0.8)
    pts = [(x + math.sin(i * 0.9) * 0.18 * s, y, i * 0.28 * s) for i in range(8)]
    tube_path(pts, 0.17 * s, bark, res=8)
    for k in range(5):
        a = k * 1.25
        tube_path([(x, y, 0.35 * s), (x + math.cos(a) * 0.4 * s, y + math.sin(a) * 0.25 * s, 0.12 * s), (x + math.cos(a) * 0.75 * s, y + math.sin(a) * 0.45 * s, 0.0)], 0.07 * s, bark, res=6)
    gm = mat('oc', col, 0.8); noise_bump(gm, 20, 0.6, color_var=True, var=0.25)
    for i in range(7):
        sphere(rnd.uniform(0.35, 0.6) * s, (x + rnd.uniform(-0.8, 0.8) * s, y + rnd.uniform(-0.4, 0.4) * s, (2.1 + rnd.uniform(0, 0.5)) * s), gm, 18, scale=(1.2, 1, 0.8))

def mushroom(x, y, s, rnd, col=(0.3, 0.9, 1.0), e=3.0):
    sm = mat('mst', (0.85, 0.85, 0.8), 0.7); cyl(0.05 * s, 0.4 * s, (x, y, 0.2 * s), sm, verts=8)
    cm = mat('mcp', col, 0.5, emit=(*col, e)); sphere(0.22 * s, (x, y, 0.42 * s), cm, 16, scale=(1, 1, 0.55))

def peak_mesh(R, Hh, rnd, crater=0.0, rings=30, seg=44):
    bm = bmesh.new(); rows = []; sd = rnd.uniform(0, 100)
    for r in range(rings + 1):
        h = r / rings; row = []
        for k in range(seg):
            a = k / seg * 6.2832
            nz = noise.fractal((math.cos(a) * 1.4 + sd, math.sin(a) * 1.4 + sd, h * 2.2), 0.9, 2.0, 4)
            rad = R * (1 - h) ** 0.82 * (1 + 0.38 * nz) + 0.002
            z = Hh * h * (1 + 0.12 * nz)
            if crater and h > 0.86:
                rad = R * 0.17 * (1 + 0.25 * nz) * (1 + (h - 0.86) * 3.0); z = Hh * (0.86 + (1 - h) * 0.25 * -1) ; z = Hh * (0.86 + 0.14 * (1 - abs(h - 0.93) / 0.07) * 0.6)
            row.append(bm.verts.new((math.cos(a) * rad, math.sin(a) * rad, z)))
        rows.append(row)
    for r in range(rings):
        for k in range(seg): bm.faces.new((rows[r][k], rows[r][(k + 1) % seg], rows[r + 1][(k + 1) % seg], rows[r + 1][k]))
    return bm

def mountain(x, y, R, Hh, rnd, low=(0.38, 0.36, 0.38), high=(0.96, 0.97, 1.0), snowline=0.55, crater=0.0, lava=False):
    m = mat_height('mtn', low, high, Hh * snowline, Hh * (snowline + 0.25))
    o = mesh_obj('mt', peak_mesh(R, Hh, rnd, crater), m); o.location = (x, y, -0.1)
    if lava:
        lm = mat('lav', (1.0, 0.35, 0.05), 0.4, emit=(1.0, 0.35, 0.04, 6.0))
        sphere(R * 0.17, (x, y, Hh * 0.9), lm, 20, scale=(1, 1, 0.35))
        for k in range(5):
            a = rnd.uniform(0, 6.28); pts = []
            for t in range(8):
                u = t / 7; rr = R * (0.12 + 0.7 * u); pts.append((x + math.cos(a + 0.3 * math.sin(u * 7)) * rr, y + math.sin(a + 0.3 * math.sin(u * 7)) * rr, Hh * (0.88 - 0.85 * u ** 0.9) + 0.05))
            tube_path(pts, R * 0.018, lm, res=4)
        glow(x, y - R * 0.2, Hh * 0.95, (1.0, 0.45, 0.15), 900 * (R / 4), 1.0)
    return o

def rock_spire(x, y, s, rnd, col=(0.30, 0.30, 0.34)):
    m = mat('spr', col, 0.85); noise_bump(m, 14, 0.9, color_var=True, var=0.2)
    for i in range(3):
        bpy.ops.mesh.primitive_cone_add(vertices=7, radius1=rnd.uniform(0.35, 0.6) * s, radius2=rnd.uniform(0.02, 0.1) * s, depth=rnd.uniform(1.5, 3.0) * s,
                                        location=(x + rnd.uniform(-0.6, 0.6) * s, y + rnd.uniform(-0.3, 0.3) * s, 0.9 * s)); o = bpy.context.active_object
        o.rotation_euler = (rnd.uniform(-0.1, 0.1), rnd.uniform(-0.1, 0.1), rnd.uniform(0, 3)); o.data.materials.append(m); smooth(o)

def boulder(x, y, s, rnd, col=(0.35, 0.34, 0.36)):
    m = mat('bld', col, 0.85); noise_bump(m, 12, 0.9, color_var=True, var=0.2)
    for i in range(rnd.randint(2, 3)):
        sphere(rnd.uniform(0.25, 0.5) * s, (x + rnd.uniform(-0.5, 0.5) * s, y + rnd.uniform(-0.3, 0.3) * s, 0.2 * s), m, 14, scale=(1.3, 1, 0.75))

def crystal(x, y, s, rnd, col=(1.0, 0.5, 0.15), e=4.0, n=4):
    m = mat('cry', col, 0.15, 0.0, emit=(*col, e), trans=0.0)
    for i in range(n):
        bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=rnd.uniform(0.14, 0.24) * s, radius2=0.0, depth=rnd.uniform(0.9, 1.7) * s,
                                        location=(x + rnd.uniform(-0.3, 0.3) * s, y + rnd.uniform(-0.2, 0.2) * s, 0.55 * s)); o = bpy.context.active_object
        o.rotation_euler = (rnd.uniform(-0.35, 0.35), rnd.uniform(-0.35, 0.35), 0); o.data.materials.append(m); smooth(o)
    glow(x, y - 0.3 * s, 0.8 * s, col, 120 * s, 0.4)

def shard(x, y, z, s, col, e=10.0, light=1500):
    """una scheggia della Rosa dei Venti: diamante luminoso"""
    m = mat('shd', col, 0.1, emit=(*col, e))
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.45 * s, radius2=0.0, depth=1.2 * s, location=(x, y, z + 0.6 * s)); a = bpy.context.active_object
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.45 * s, radius2=0.0, depth=0.8 * s, location=(x, y, z - 0.4 * s)); b = bpy.context.active_object
    b.rotation_euler = (math.pi, 0, 0)
    for o in (a, b): o.data.materials.append(m); o.rotation_euler[2] = 0.78
    glow(x, y - 1.0 * s, z, col, light * s, 0.6)

# ------------------------------------------------------------------ costruzioni
def hut(x, y, s, rnd, wall=(0.55, 0.4, 0.25), roof=(0.5, 0.2, 0.1), lit=True):
    wm = mat('wl', wall, 0.9); noise_bump(wm, 40, 0.5)
    box(1.1 * s, 0.9 * s, 0.7 * s, (x, y, 0.35 * s), wm, 0.02)
    rm = mat('rf', roof, 0.85)
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.95 * s, radius2=0.05 * s, depth=0.7 * s, location=(x, y, 0.95 * s)); o = bpy.context.active_object
    o.rotation_euler = (0, 0, 0.785); o.scale = (1.0, 0.85, 1.0); o.data.materials.append(rm); smooth(o)
    if lit:
        wn = mat('wn', (1.0, 0.75, 0.3), 0.3, emit=(1.0, 0.72, 0.25, 4.0)); box(0.2 * s, 0.02, 0.25 * s, (x + 0.2 * s, y - 0.46 * s, 0.4 * s), wn, 0.0)
        glow(x + 0.2 * s, y - 0.8 * s, 0.5 * s, (1.0, 0.7, 0.3), 60 * s, 0.3)

def lighthouse(x, y, s, rnd, lit=True, stripe=(0.85, 0.15, 0.12)):
    w = mat('lhw', (0.95, 0.94, 0.9), 0.7); r = mat('lhr', stripe, 0.7)
    for k in range(5):
        bpy.ops.mesh.primitive_cone_add(vertices=24, radius1=(0.62 - 0.07 * k) * s, radius2=(0.62 - 0.07 * (k + 1)) * s, depth=0.62 * s, location=(x, y, (0.31 + 0.62 * k) * s)); o = bpy.context.active_object
        o.data.materials.append(w if k % 2 == 0 else r); smooth(o)
    cyl(0.4 * s, 0.1 * s, (x, y, 3.15 * s), mat('lhd', (0.2, 0.2, 0.22), 0.6), verts=24)
    lm = mat('lhl', (1.0, 0.9, 0.5), 0.2, emit=(1.0, 0.85, 0.4, 14.0 if lit else 0.5)); cyl(0.26 * s, 0.4 * s, (x, y, 3.4 * s), lm, verts=16)
    bpy.ops.mesh.primitive_cone_add(vertices=24, radius1=0.4 * s, radius2=0.02 * s, depth=0.4 * s, location=(x, y, 3.8 * s)); o = bpy.context.active_object; o.data.materials.append(r); smooth(o)
    if lit: glow(x, y - 0.6 * s, 3.4 * s, (1.0, 0.85, 0.5), 1200 * s, 0.8)

def menhir(x, y, s, rnd, col=(0.32, 0.31, 0.35), rune=(0.7, 0.4, 1.0), e=5.0):
    m = mat('mnh', col, 0.9); noise_bump(m, 16, 0.8, color_var=True, var=0.2)
    o = box(0.7 * s, 0.4 * s, 2.4 * s, (x, y, 1.1 * s), m, 0.12); o.rotation_euler[2] = rnd.uniform(-0.2, 0.2)
    rm = mat('rn', rune, 0.3, emit=(*rune, e))
    for k in range(4):
        box(0.28 * s, 0.02, 0.05 * s, (x, y - 0.22 * s, (0.5 + 0.45 * k) * s), rm, 0.0)
    box(0.05 * s, 0.02, 0.5 * s, (x, y - 0.22 * s, 1.4 * s), rm, 0.0)
    glow(x, y - 0.6 * s, 1.4 * s, rune, 220 * s, 0.3)

def bridge(x, y, s, length=4.0, col=(0.45, 0.3, 0.16), rot=0.0):
    pm = mat('brg', col, 0.85); noise_bump(pm, 40, 0.5, color_var=True, var=0.15)
    root = bpy.data.objects.new('br', None); bpy.context.collection.objects.link(root); root.location = (x, y, 0); root.rotation_euler = (0, 0, rot)
    n = int(length / (0.3 * s))
    for k in range(n):
        o = box(0.26 * s, 1.1 * s, 0.07 * s, (-length / 2 + k * 0.3 * s, 0, 0.34 * s + 0.12 * s * math.sin(k / n * math.pi)), pm, 0.01); o.parent = root
    for sd in (-1, 1):
        for k in range(0, n, 3):
            o = cyl(0.04 * s, 0.5 * s, (-length / 2 + k * 0.3 * s, sd * 0.55 * s, 0.6 * s + 0.12 * s * math.sin(k / n * math.pi)), pm, verts=6); o.parent = root

def lantern(x, y, s, col=(1.0, 0.75, 0.3), e=10.0, tall=1.2):
    pm = mat('lp', (0.18, 0.12, 0.08), 0.8); cyl(0.04 * s, tall * s, (x, y, tall * s / 2), pm, verts=8)
    lm = mat('lg', col, 0.2, emit=(*col, e)); sphere(0.14 * s, (x, y, tall * s + 0.1 * s), lm, 12)
    glow(x, y - 0.4 * s, tall * s, col, 80 * s, 0.2)

def banner(x, y, s, col, rot=0.0):
    pm = mat('bp', (0.25, 0.2, 0.15), 0.7); cyl(0.03 * s, 2.0 * s, (x, y, 1.0 * s), pm, verts=8)
    fm = mat('bf', col, 0.7); o = box(0.7 * s, 0.03, 1.2 * s, (x + 0.38 * s, y, 1.4 * s), fm, 0.01); o.rotation_euler[2] = rot

def floe(x, y, s, rnd, col=(0.82, 0.93, 1.0)):
    m = mat('ice', col, 0.12, 0.0, spec=0.8); noise_bump(m, 10, 0.4)
    sphere(1.0 * s, (x, y, 0.02 * s), m, 30, scale=(1.3, 1.0, 0.16))

def iceberg(x, y, s, rnd, col=(0.78, 0.92, 1.0)):
    m = mat('icb', col, 0.1, 0.0, spec=0.9); noise_bump(m, 8, 0.7)
    for i in range(3):
        bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=rnd.uniform(0.4, 0.7) * s, radius2=rnd.uniform(0.0, 0.12) * s, depth=rnd.uniform(1.2, 2.4) * s,
                                        location=(x + rnd.uniform(-0.6, 0.6) * s, y + rnd.uniform(-0.3, 0.3) * s, 0.5 * s)); o = bpy.context.active_object
        o.rotation_euler = (rnd.uniform(-0.2, 0.2), rnd.uniform(-0.2, 0.2), rnd.uniform(0, 3)); o.data.materials.append(m); smooth(o)

def coral(x, y, s, rnd):
    cols = [(1.0, 0.45, 0.4), (1.0, 0.7, 0.3), (0.9, 0.35, 0.7)]
    for i in range(5):
        c = cols[i % 3]; m = mat('cr', c, 0.5)
        h = rnd.uniform(0.3, 0.7) * s; ox = rnd.uniform(-0.4, 0.4) * s; oy = rnd.uniform(-0.2, 0.2) * s
        tube_path([(x + ox, y + oy, 0.0), (x + ox + rnd.uniform(-0.1, 0.1) * s, y + oy, h * 0.6), (x + ox + rnd.uniform(-0.2, 0.2) * s, y + oy, h)], 0.04 * s, m, res=5)
        sphere(0.07 * s, (x + ox, y + oy, h), m, 8)

def floating_island(x, y, z, s, rnd, grass=(0.30, 0.62, 0.20), rock=(0.38, 0.34, 0.34), trees=2):
    rm = mat('flr', rock, 0.9); noise_bump(rm, 10, 0.9, color_var=True, var=0.2)
    bpy.ops.mesh.primitive_cone_add(vertices=20, radius1=1.4 * s, radius2=0.05 * s, depth=2.0 * s, location=(x, y, z - 1.0 * s)); o = bpy.context.active_object
    o.rotation_euler = (math.pi, 0, 0); o.data.materials.append(rm); smooth(o)
    gm = mat('flg', grass, 0.85); noise_bump(gm, 20, 0.4, color_var=True, var=0.2)
    sphere(1.4 * s, (x, y, z + 0.02), gm, 30, scale=(1, 0.85, 0.22))
    for i in range(trees): tree_round(x + rnd.uniform(-0.8, 0.8) * s, y + rnd.uniform(-0.3, 0.3) * s, s * 0.7, rnd, (0.2, 0.55, 0.15))
    # ciuffi di roccia che pendono
    for k in range(3): sphere(0.2 * s, (x + rnd.uniform(-0.9, 0.9) * s, y + rnd.uniform(-0.4, 0.4) * s, z - rnd.uniform(1.0, 2.0) * s), rm, 10)

# ------------------------------------------------------------------ personaggi
def figure(x, y, s, col, hat=None, staff=False, rot=0.0, cape=None):
    root = bpy.data.objects.new('fg', None); bpy.context.collection.objects.link(root); root.location = (x, y, 0); root.rotation_euler = (0, 0, rot)
    def add(o): o.parent = root; return o
    bm = mat('fb', col, 0.7); skin = mat('fs', (0.9, 0.7, 0.55), 0.6)
    bpy.ops.mesh.primitive_cone_add(vertices=14, radius1=0.38 * s, radius2=0.16 * s, depth=0.95 * s, location=(0, 0, 0.5 * s)); add(bpy.context.active_object).data.materials.append(bm)
    add(sphere(0.17 * s, (0, 0, 1.18 * s), skin, 16))
    if hat:
        hm = mat('fh', hat, 0.7); bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=0.22 * s, radius2=0.0, depth=0.32 * s, location=(0, 0, 1.45 * s)); add(bpy.context.active_object).data.materials.append(hm)
    if cape:
        cm = mat('fc', cape, 0.8); o = box(0.5 * s, 0.05 * s, 0.85 * s, (0, 0.17 * s, 0.7 * s), cm, 0.02); add(o)
    if staff:
        pm = mat('fp', (0.4, 0.27, 0.14), 0.8); add(cyl(0.025 * s, 1.5 * s, (0.32 * s, -0.05 * s, 0.75 * s), pm, verts=6))
    return root

def lord(x, y, s, col, crown=(1.0, 0.8, 0.3), horns=False, shard_col=None, rot=0.0):
    """il signore del mondo: figura grande, mantello scuro, corona, scheggia in alto"""
    root = bpy.data.objects.new('lord', None); bpy.context.collection.objects.link(root); root.location = (x, y, 0); root.rotation_euler = (0, 0, rot)
    def add(o): o.parent = root; return o
    bm = mat('lb', col, 0.7); dk = mat('ld', tuple(c * 0.4 for c in col), 0.8)
    bpy.ops.mesh.primitive_cone_add(vertices=18, radius1=0.9 * s, radius2=0.25 * s, depth=2.3 * s, location=(0, 0, 1.15 * s)); add(bpy.context.active_object).data.materials.append(bm)
    add(sphere(0.3 * s, (0, 0, 2.55 * s), mat('lk', (0.2, 0.18, 0.2), 0.6), 16))
    cm = mat('lc', crown, 0.3, 0.8, emit=(*crown, 0.8))
    for k in range(5):
        a = k / 5 * 6.28; bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.07 * s, radius2=0, depth=0.3 * s, location=(math.cos(a) * 0.22 * s, math.sin(a) * 0.22 * s, 2.85 * s)); add(bpy.context.active_object).data.materials.append(cm)
    if horns:
        hm = mat('lh', (0.9, 0.88, 0.8), 0.5)
        for sd in (-1, 1):
            tube_path([(sd * 0.2 * s, 0, 2.7 * s), (sd * 0.5 * s, 0, 2.85 * s), (sd * 0.62 * s, 0, 3.3 * s)], 0.05 * s, hm, res=5).parent = root
    for sd in (-1, 1):  # spalle larghe
        add(sphere(0.3 * s, (sd * 0.62 * s, 0, 2.05 * s), dk, 14))
    if shard_col:
        shard(x, y - 0.5 * s, 3.9 * s, 0.9 * s, shard_col, 10.0, 2200)
    return root

def dragon(x, y, z, s, rnd, col=(0.55, 0.12, 0.10), wing=(0.7, 0.2, 0.12), rot=0.0, flame=False):
    root = bpy.data.objects.new('dr', None); bpy.context.collection.objects.link(root); root.location = (x, y, z); root.rotation_euler = (0, 0, rot); root.scale = (s, s, s)
    def add(o): o.parent = root; return o
    bm = mat('drb', col, 0.55); noise_bump(bm, 60, 0.6, color_var=True, var=0.15); wm = mat('drw', wing, 0.6); wm.use_backface_culling = False
    add(sphere(1.0, (0, 0, 0), bm, 28, scale=(1.5, 0.6, 0.55)))
    add(tube_path([(1.1, 0, 0.1), (1.7, 0, 0.6), (2.1, 0, 0.95)], 0.22, bm, res=8, taper=False))
    add(sphere(0.3, (2.3, 0, 1.0), bm, 18, scale=(1.4, 0.85, 0.8)))
    em = mat('dre', (1.0, 0.8, 0.2), 0.3, emit=(1.0, 0.8, 0.2, 5.0))
    for sd in (-1, 1):
        add(sphere(0.05, (2.4, sd * 0.2, 1.1), em, 8))
        tube_path([(2.2, sd * 0.1, 1.2), (2.0, sd * 0.2, 1.5), (1.7, sd * 0.25, 1.65)], 0.035, mat('hn', (0.9, 0.85, 0.7), 0.5), res=4).parent = root
    tube_path([(-1.2, 0, -0.05), (-2.0, 0, -0.1), (-2.8, 0.1, 0.1), (-3.6, 0.3, 0.45)], 0.18, bm, res=8).parent = root
    for sd in (-1, 1):
        bmw = bmesh.new()
        P = [(0.5, 0.2 * sd, 0.45), (-0.4, 0.3 * sd, 0.5), (0.3, 3.0 * sd, 1.6), (-0.1, 2.3 * sd, 0.0), (-0.9, 2.2 * sd, -0.5), (-1.0, 0.4 * sd, 0.0)]
        vs = [bmw.verts.new(p) for p in P]
        bmw.faces.new((vs[0], vs[1], vs[2])); bmw.faces.new((vs[1], vs[3], vs[2])); bmw.faces.new((vs[1], vs[4], vs[3])); bmw.faces.new((vs[1], vs[5], vs[4]))
        add(mesh_obj('wg', bmw, wm, False))
        tube_path([P[0], P[2], P[3]], 0.05, bm, res=4).parent = root
    if flame:
        fm = mat('fl', (1.0, 0.5, 0.1), 0.3, emit=(1.0, 0.45, 0.08, 9.0))
        for k in range(7): add(sphere(0.12 + k * 0.07, (2.7 + k * 0.45, 0, 0.85 - k * 0.05), fm, 10, scale=(1.6, 1, 1)))
        glow(x + 4.0 * s, y, z, (1.0, 0.5, 0.15), 700 * s, 0.6)
    return root

def lightning(x, y, z, rnd, h=9.0, col=(0.85, 0.85, 1.0), e=30.0):
    m = mat('lt', col, 0.2, emit=(*col, e)); pts = [(x, y, z)]
    for i in range(1, 9): pts.append((x + rnd.uniform(-0.6, 0.6) * (i % 3), y, z - h * i / 8))
    tube_path(pts, 0.07, m, res=4)
    glow(x, y - 1, z - h / 2, col, 4000, 1.0)

def mist(density=0.02, col=(0.86, 0.9, 0.94), y0=0, y1=90, z1=7.0):
    """nebbia volumetrica: un grande blocco con shader volume scatter"""
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, (y0 + y1) / 2, z1 / 2 - 0.2)); o = bpy.context.active_object
    o.scale = (80, y1 - y0, z1)
    m = bpy.data.materials.new('mist'); m.use_nodes = True; nt = m.node_tree
    for n_ in list(nt.nodes): nt.nodes.remove(n_)
    out = nt.nodes.new('ShaderNodeOutputMaterial'); vs = nt.nodes.new('ShaderNodeVolumeScatter')
    vs.inputs['Color'].default_value = (*col, 1); vs.inputs['Density'].default_value = density
    nt.links.new(vs.outputs['Volume'], out.inputs['Volume']); o.data.materials.append(m)
    o.visible_shadow = False
    return o

def fogbank(rnd, n=14, col=(0.86, 0.9, 0.92), ymin=6, ymax=40, z=1.2, size=(3, 7)):
    mist(0.035, col, 0, 90, 4.5)
    m = mat('fgb', col, 0.98)
    for i in range(n):
        r = rnd.uniform(*size) * 0.38
        sphere(r, (rnd.uniform(-12, 12), rnd.uniform(ymin, ymax), z * 0.35 + rnd.uniform(-0.1, 0.4)), m, 16, scale=(2.4, 1.6, 0.12))

def fireflies(rnd, n=25, col=(0.8, 1.0, 0.5), ymin=3, ymax=22, xr=7, zr=(0.6, 4.5)):
    m = mat('ff', col, 0.2, emit=(*col, 12.0))
    for i in range(n): sphere(rnd.uniform(0.04, 0.08), (rnd.uniform(-xr, xr), rnd.uniform(ymin, ymax), rnd.uniform(*zr)), m, 6)

def company(x=0.0, y=3.4, s=1.25, mira_compass=True, rot=0.0):
    """la Compagnia dell'Alba vista da dietro: Mira (cappello e mantello azzurro), due guerrieri, un arciere"""
    figure(x - 1.4, y + 0.3, s, (0.75, 0.2, 0.18), rot=rot)
    figure(x - 0.5, y, s, (0.2, 0.45, 0.8), hat=(0.15, 0.35, 0.7), cape=(0.1, 0.3, 0.6), rot=rot)
    figure(x + 0.5, y + 0.1, s, (0.2, 0.6, 0.35), hat=(0.2, 0.45, 0.2), staff=True, rot=rot)
    figure(x + 1.4, y + 0.4, s * 1.05, (0.8, 0.65, 0.2), rot=rot)
    if mira_compass:
        shard(x - 0.5, y - 0.6, 1.3 * s, 0.12 * s, (1.0, 0.85, 0.4), 6.0, 60)
