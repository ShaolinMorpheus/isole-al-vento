"""Icone dei premi renderizzate in Blender -> godot-3d/art/premi/*.webp (256 px, fondo trasparente).
Uso: python icone_premi.py [nome ...]"""
import sys, os, math
ONLY = set(sys.argv[1:]); sys.argv = sys.argv[:1]
import modelli as M
from modelli import *
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../godot-3d/art/premi")


def scene(cam_h=24, scale=1.0, c=(0, 0, .3), az=-22, glow=1.5):
    for m in bpy.data.materials:
        m.use_nodes = True
        nt = m.node_tree
        nt.nodes.clear()
        o = nt.nodes.new("ShaderNodeOutputMaterial")
        a = nt.nodes.new("ShaderNodeVertexColor")
        a.layer_name = "Col"
        if m.name == "glow":
            b = nt.nodes.new("ShaderNodeEmission")
            b.inputs[1].default_value = glow
            nt.links.new(a.outputs[0], b.inputs[0])
        else:
            b = nt.nodes.new("ShaderNodeBsdfPrincipled")
            nt.links.new(a.outputs[0], b.inputs["Base Color"])
            met = m.name == "metal"
            b.inputs["Roughness"].default_value = .24 if met else .5
            b.inputs["Metallic"].default_value = .75 if met else 0
            b.inputs["Coat Weight"].default_value = .0 if met else .35
        nt.links.new(b.outputs[0], o.inputs[0])

    def sun(e, rot, col, ang=.3):
        l = bpy.data.lights.new("s", "SUN"); l.energy = e; l.color = col; l.angle = ang
        ob = bpy.data.objects.new("s", l); ob.rotation_euler = rot; bpy.context.collection.objects.link(ob)
    sun(4.2, (.75, .1, -.55), (1, .95, .86)); sun(1.6, (1.1, 0, 1.2), (.6, .8, 1)); sun(2.5, (-1.0, 0, .4), (1, .9, .7))
    w = bpy.data.worlds.new("w"); s = bpy.context.scene; s.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (.62, .74, .92, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .75
    cam = bpy.data.cameras.new("c"); co = bpy.data.objects.new("c", cam); bpy.context.collection.objects.link(co); s.camera = co
    cam.type = "ORTHO"; cam.ortho_scale = scale
    e, a = math.radians(cam_h), math.radians(az)
    d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
    co.location = Vector(c) + d * 10; co.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
    s.render.engine = "CYCLES"; s.cycles.samples = 64; s.cycles.use_denoising = False; s.render.film_transparent = True
    s.render.resolution_x = s.render.resolution_y = 320; s.view_settings.view_transform = "Standard"
    s.render.image_settings.file_format = "PNG"; s.render.image_settings.color_mode = "RGBA"


def chest(wood, wood2, band, gem, opened):
    W, D, H = .74, .48, .3
    o = []
    for i in range(3):
        o.append(box((W, D, H / 3 - .006), wood if i % 2 else wood2, (0, 0, .05 + H / 6 + i * H / 3), bevel=.014, jit=.06, name="d%d" % i))
    for x in (-W / 2, W / 2):
        for y in (-D / 2, D / 2):
            o += [box((.085, .085, H + .03), band, (x * .97, y * .96, .05 + H / 2), bevel=.016, mat="metal"), M.sphere(.045, band, (x * .95, y * .94, .03), mat="metal")]
    o += [box((W + .03, D + .03, .045), band, (0, 0, .05 + H), bevel=.012, mat="metal"), box((W + .03, D + .03, .045), band, (0, 0, .06), bevel=.012, mat="metal")]
    # coperchio a botte, cerniera dietro
    R = D / 2
    L = []

    def barrel(r, x0, x1, col, mt, n=9):
        bm = bmesh.new()
        rows = []
        for x in (x0, x1):
            rows.append([bm.verts.new((x, -r * math.cos(math.pi * i / n), r * .82 * math.sin(math.pi * i / n))) for i in range(n + 1)])
        for i in range(n):
            bm.faces.new([rows[0][i], rows[0][i + 1], rows[1][i + 1], rows[1][i]])
        bm.faces.new(rows[0]); bm.faces.new(rows[1]); bm.faces.new([rows[0][0], rows[0][-1], rows[1][-1], rows[1][0]])
        return finish(bm, col, mat=mt, bevel=.008, jit=.08, name="b" + col)
    L.append(barrel(R, -W / 2, W / 2, wood, "mat"))
    for x in (-W / 2 + .035, 0, W / 2 - .035):
        L.append(barrel(R + .02, x - .042, x + .042, band, "metal", 14))
    L += [box((.15, .05, .17), band, (0, -R - .02, .0), bevel=.02, mat="metal"), M.sphere(.045, gem, (0, -R - .05, .01), (1, .6, 1.2))]
    lid = join(L, "lid")
    if opened:
        lid.data.transform(Matrix.Translation((0, -R, 0)))
        lid.data.transform(Matrix.Rotation(math.radians(-68), 4, "X"))
        lid.data.transform(Matrix.Translation((0, R, 0)))
    lid.data.transform(Matrix.Translation((0, 0, .075 + H)))
    if opened:
        rnd = random.Random(3)
        o.append(box((W - .06, D - .06, .02), "#ffcf4a", (0, 0, .05 + H - .005), bevel=0, mat="glow"))
        for i in range(34):
            x, y = rnd.uniform(-.29, .29), rnd.uniform(-.17, .17)
            z = .05 + H + .03 + .1 * (1 - (x / .33) ** 2) * (1 - (y / .22) ** 2) * rnd.uniform(.5, 1)
            if i % 3:
                o.append(xf(cyl(.055, .055, .016, "#ffc93a", n=14, bevel=.003, mat="metal"), (x, y, z), (rnd.uniform(-.7, .7), rnd.uniform(-.7, .7), 0)))
            else:
                o.append(M.sphere(.045, "#f4f6ff", (x, y, z + .01)))
    join(o, "cassa")


TIPI = {"legno": ("#a86d34", "#8c5626", "#c9a25a", "#6b3d1a"), "argento": ("#6f7f94", "#586678", "#dfe8f2", "#4aa8e8"),
        "oro": ("#b03a2a", "#8f2a20", "#ffc23a", "#3ac86a"), "magico": ("#6a3fd0", "#5029a8", "#f0c8ff", "#5af0ff")}
ICON = {}
for _t, _c in TIPI.items():
    for _o in (0, 1):
        ICON["forziere_%s%s" % (_t, "_aperto" if _o else "")] = (lambda c=_c, o=_o: chest(*c, o), dict(scale=1.12 if not _o else 1.3, c=(0, 0, .3 if not _o else .42), cam_h=26, az=-24))


def regalo():
    o = [box((.56, .56, .4), "#2f7fd6", (0, 0, .22), bevel=.02), box((.62, .62, .13), "#4a9af0", (0, 0, .47), bevel=.02)]
    for r in (0, math.pi / 2):
        o += [box((.12, .575, .41), "#ffc93a", (0, 0, .22), (0, 0, r), bevel=.01), box((.13, .64, .14), "#ffc93a", (0, 0, .47), (0, 0, r), bevel=.01)]
    for s in (-1, 1):
        o.append(torus(.1, .036, "#ffd85a", (s * .11, 0, .62), (math.pi / 2, 0, 0), sc=(1.25, .7, 1)))
        o.append(box((.07, .025, .2), "#ffc93a", (s * .1, -.05, .555), (.9, 0, s * .7), .006))
    o.append(M.sphere(.055, "#ffb51f", (0, 0, .57)))
    join(o, "r")


def perla():
    M.sphere(.3, "#b9bfe0", (0, 0, .3), sub=4)
    M.sphere(.07, "#ffffff", (-.13, -.2, .45), (1, .4, 1), sub=2, mat="glow")


def sereno():
    o = [M.sphere(.2, "#ffc52e", (.03, .1, .42), sub=3)]
    for i in range(10):
        a = TAU * i / 10
        c = cyl(.05, 0, .13, "#ffb01f", n=8, bevel=0, smooth=60)
        o.append(xf(c, (.03 + .25 * math.sin(a), .1, .42 + .25 * math.cos(a)), (0, a, 0)))
    for x, z, r in ((-.2, .16, .13), (0, .2, .17), (.18, .15, .13), (.02, .12, .13), (-.1, .11, .1)):
        o.append(M.sphere(r, "#ffffff", (x, -.12, z), sub=3))
    join(o, "s")


def cura():
    o = [lathe([(0, .02), (.2, .03), (.28, .12), (.29, .24), (.22, .36), (.1, .43), (.09, .54), (0, .54)], "#e8324e", n=28, smooth=60),
         lathe([(.115, .5), (.125, .52), (.125, .56), (.115, .58), (0, .58)], "#ffd25a", n=24, smooth=40, mat="metal"), cyl(.085, .1, .12, "#a8713a", (0, 0, .57), n=14)]
    bm = bmesh.new()
    vs = [bm.verts.new((16 * math.sin(TAU * i / 28) ** 3 * .0085, 0, (13 * math.cos(TAU * i / 28) - 5 * math.cos(TAU * i / 14) - 2 * math.cos(3 * TAU * i / 28) - math.cos(TAU * i / 7)) * .0085)) for i in range(28)]
    bm.faces.new(vs)
    r = bmesh.ops.extrude_face_region(bm, geom=list(bm.faces))
    bmesh.ops.translate(bm, verts=[v for v in r["geom"] if isinstance(v, bmesh.types.BMVert)], vec=(0, -.05, 0))
    o.append(xf(finish(bm, "#fff3f3", bevel=.008), (0, -.265, .2)))
    join(o, "c")


def rinforzo():
    # elmo con cresta
    o = [lathe([(.25, .1), (.265, .16), (.26, .32), (.2, .47), (.1, .56), (0, .585)], "#c4d0de", n=28, smooth=60, mat="metal"),
         lathe([(.265, .1), (.285, .11), (.285, .16), (.265, .17)], "#ffc23a", n=28, smooth=40, mat="metal"),
         box((.045, .06, .36), "#ffc23a", (0, -.265, .26), (-.12, 0, 0), .012, mat="metal")]
    for s in (-1, 1):
        o += [box((.13, .03, .05), "#1c2430", (s * .1, -.245, .29), (0, 0, s * .35), .01), box((.1, .05, .2), "#c4d0de", (s * .17, -.18, .08), (0, 0, s * .6), .015, mat="metal")]
    for i in range(12):          # cresta: dalla fronte alla nuca
        a = math.radians(38 + i * 11.5)
        o.append(M.sphere(.075, "#e03a2c" if i % 2 else "#c22a20", (0, -.3 * math.cos(a), .3 + .32 * math.sin(a)), (.6, 1.1, 1.25)))
    join(o, "e")


ICON.update({"regalo": (regalo, dict(scale=1.0, c=(0, 0, .36), cam_h=24, az=-28)), "perla": (perla, dict(scale=.7, c=(0, 0, .3), cam_h=0, az=0, glow=1)),
             "aiuto_sereno": (sereno, dict(scale=.88, c=(0, 0, .37), cam_h=5, az=0)), "aiuto_cura": (cura, dict(scale=.82, c=(0, 0, .345), cam_h=10, az=0)),
             "aiuto_rinforzo": (rinforzo, dict(scale=.95, c=(0, 0, .36), cam_h=8, az=-24))})

if __name__ == "__main__":
    import subprocess
    os.makedirs(OUT, exist_ok=True)
    for n, (f, kw) in ICON.items():
        if ONLY and n not in ONLY:
            continue
        clear(); f(); ao(ground=False, dist=.2, strength=.55); scene(**kw)
        p = "/tmp/ico_%s.png" % n
        bpy.context.scene.render.filepath = p
        bpy.ops.render.render(write_still=True)
        print("ICONA", n, flush=True)
