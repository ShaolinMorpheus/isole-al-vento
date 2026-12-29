"""Illustrazioni delle schede «Sfide» (Blender) -> godot-3d/art/sfide/*.webp (320 px, fondo trasparente).
Uso: python icone_sfide.py [nome ...]  e poi  python3 pubblica_icone.py sf_ sfide 320"""
import sys, os, math
ONLY = set(sys.argv[1:]); sys.argv = sys.argv[:1]
import modelli as M
from modelli import *
from icone_premi import scene
HERE = os.path.dirname(os.path.abspath(__file__))
ERBA, ERBA2, TERRA = "#7cb342", "#5f9a34", "#8a6238"


def isola(r=.55, z=0):
    """zolla d'erba con roccia sotto"""
    o = [lathe([(0, z - .34), (r * .35, z - .3), (r * .72, z - .16), (r * .95, z - .05), (r, z - .03)], TERRA, n=14, smooth=20, jit=.1),
         lathe([(r * 1.0, z - .06), (r * 1.05, z - .03), (r * 1.02, z), (0, z + .012)], ERBA, n=22, smooth=30)]
    for i in range(9):
        a = TAU * i / 9 + .3
        o.append(rock(.09, PIETRA2, (r * .8 * math.cos(a), r * .8 * math.sin(a), z - .12 - .05 * (i % 3)), i))
    return o


def giorno():
    o = isola(.56)
    M.stazione()
    for x, y, k in ((-.4, -.2, 1), (.42, .2, .9), (-.36, .3, 1.1)):
        o.append(M.sphere(.09 * k, ERBA2, (x, y, .05), (1, 1, .85), sub=2))
    o += [M.sphere(.17, "#ffc52e", (.42, .5, .98), sub=3)]
    for x, z, r in ((-.52, .82, .1), (-.38, .87, .14), (-.24, .82, .1), (-.38, .79, .1)):
        o.append(M.sphere(r, "#ffffff", (x, .45, z), sub=3))
    join(o, "i")


def torre():
    o = isola(.5)
    rnd = random.Random(4)
    z, r = 0.0, .33
    for t in range(4):
        n, h = 12, .1
        for k in range(3):
            for i in range(n):
                a = TAU * (i + .5 * (k % 2)) / n
                o.append(box((.07, TAU * r / n * .95, h - .004), (PIETRA, PIETRA2, "#c8c0b0")[rnd.randrange(3)], (r * math.cos(a), r * math.sin(a), z + h / 2 + k * h), (0, 0, a), .012, jit=.08, name="t%d%d%d" % (t, k, i)))
        o.append(cyl(r, r, .3, PIETRAS, (0, 0, z), n=14, bevel=0))
        z += .3
        o.append(lathe([(r, z), (r + .06, z + .015), (r + .06, z + .045), (0, z + .05)], (ORO, "#3f7fc8")[t % 2], n=20, smooth=30))
        a = -1.75 + t * .28          # finestre accese, una per piano
        for da in (0, .75):
            o.append(box((.03, .075, .12), "#ffd35a", ((r + .035) * math.cos(a + da), (r + .035) * math.sin(a + da), z - .15), (0, 0, a + da), .012, mat="glow"))
        z += .05
        r *= .84
    r /= .84
    for i in range(8):
        a = TAU * i / 8
        o.append(box((.06, .08, .08), PIETRA, (r * math.cos(a), r * math.sin(a), z + .035), (0, 0, a), .012))
    o += [rod((0, 0, z), (0, 0, z + .42), .014, LEGNOS, n=6), box((.26, .015, .16), ROSSO, (.14, 0, z + .32), bevel=.004), M.sphere(.03, ORO, (0, 0, z + .43), mat="metal")]
    o.append(box((.05, .13, .19), LEGNOS, (.36 * math.cos(-1.35), .36 * math.sin(-1.35), .1), (0, 0, -1.35), .02))
    join(o, "t")


def spada(s):
    o = [box((.075, .022, .78), "#dfe7ef", (0, 0, .5), bevel=.01, mat="metal"), cyl(.0375, 0, .11, "#dfe7ef", (0, 0, .89), n=4, bevel=0, mat="metal"),
         box((.27, .05, .05), ORO, (0, 0, .1), bevel=.014, mat="metal"), cyl(.024, .024, .15, LEGNOS, (0, 0, -.06), n=10), M.sphere(.042, ORO, (0, 0, -.08), mat="metal")]
    g = join(o, "sp%d" % s)
    xf(g, (0, 0, -.42)); xf(g, (0, .1 + .03 * s, .5), (0, math.radians(47) * s, 0))
    return g


def infinita():
    o = [spada(1), spada(-1)]
    k = [lathe([(0, .1), (.12, .095), (.26, .06), (.35, .0), (0, -.01)], "#cf3f30", n=36, smooth=60)]
    k += [torus(.35, .035, "#e9eef4", n=40, m=8, mat="metal"), torus(.2, .018, ORO, (0, 0, .085), n=32, m=6, mat="metal"), M.sphere(.085, ORO, (0, 0, .1), (1, 1, .6), sub=3, mat="metal")]
    for i in range(8):
        a = TAU * i / 8
        k.append(M.sphere(.022, ORO, (.35 * math.cos(a), .35 * math.sin(a), .035), sub=2, mat="metal"))
    sc = join(k, "sc")
    xf(sc, (0, -.06, .5), (math.pi / 2, 0, 0))
    join(o, "sw")


def settimana():
    o = isola(.58)
    for i, (x, y, h, c) in enumerate(((-.34, .1, .78, "#2f8fd6"), (0, .2, 1.02, "#f2b51f"), (.34, .1, .78, "#d8432f"))):
        o += [rod((x, y, 0), (x, y, h), .02, LEGNO2, n=8), M.sphere(.038, ORO, (x, y, h + .02), mat="metal"), rod((x - .15, y - .02, h - .06), (x + .15, y - .02, h - .06), .014, LEGNOS, n=6)]
        w, t = .26, .42
        bm = bmesh.new()
        p = [(-w / 2, 0), (w / 2, 0), (w / 2, -t), (0, -t + .1), (-w / 2, -t)]
        f = [bm.verts.new((x + a, y - .045, h - .07 + b)) for a, b in p]; g = [bm.verts.new((x + a, y - .025, h - .07 + b)) for a, b in p]
        # la coda di rondine è concava: due facce
        for q, s in ((f, 1), (g, -1)):
            bm.faces.new([q[0], q[1], q[2], q[3]]); bm.faces.new([q[0], q[3], q[4]])
        for j in range(5):
            bm.faces.new([f[j], f[(j + 1) % 5], g[(j + 1) % 5], g[j]])
        o.append(finish(bm, c, bevel=0, name="b%d" % i))
        for j in range(i + 1):          # uno, due, tre bolli: prima, seconda e terza prova
            o.append(M.sphere(.03, "#fff6dc", (x + (j - i / 2) * .075, y - .05, h - .2), (1, .4, 1), sub=2))
        o.append(rock(.08, PIETRA2, (x, y, .02), i))
    o += [M.sphere(.08, ERBA2, (.42, -.2, .04)), M.sphere(.1, ERBA2, (-.44, -.16, .05)), rock(.09, PIETRA, (.1, -.32, .03), 5)]
    join(o, "s")


def segreti():
    o = isola(.56)
    rnd = random.Random(2)
    for s in (-1, 1):
        for k in range(4):
            o.append(box((.17, .2, .155), (PIETRA, PIETRA2, "#a79f8f")[rnd.randrange(3)], (s * .29 + rnd.uniform(-.01, .01), 0, .08 + k * .155), (0, 0, rnd.uniform(-.06, .06)), .02, jit=.08, name="p%d%d" % (s, k)))
    for i in range(7):
        a = math.pi * (i + .5) / 7
        o.append(box((.17, .2, .15), (PIETRA, PIETRA2)[i % 2], (.29 * math.cos(a), 0, .63 + .29 * math.sin(a)), (0, -a, 0), .02, jit=.07, name="a%d" % i))
    # varco luminoso
    v = [(.2, 0), (.2, .63)] + [(.2 * math.cos(math.pi * i / 10), .63 + .2 * math.sin(math.pi * i / 10)) for i in range(11)] + [(-.2, .63), (-.2, 0)]
    bm = bmesh.new(); bm.faces.new([bm.verts.new((x, .05, z)) for x, z in v])
    o.append(finish(bm, "#7a3ff0", mat="glow", name="v"))
    for r, c in ((.15, "#9a62ff"), (.1, "#c79bff"), (.05, "#fff0ff")):
        o.append(torus(r, .014, c, (0, .03, .5), (math.pi / 2, 0, 0), n=28, m=6, mat="glow"))
    for i in range(3):
        o.append(M.sphere(.028, "#c79bff", ((-.29, .29, 0)[i], -.105, (.4, .4, .93)[i]), (1, .4, 1), sub=2, mat="glow"))
    for x, z in ((-.3, .68), (.33, .5), (.12, .99), (-.33, .22)):
        o.append(M.sphere(.07, "#6f9f3a", (x, -.07, z), (1.2, .6, .6)))
    o += [M.sphere(.1, ERBA2, (.44, -.12, .05)), M.sphere(.08, ERBA2, (-.46, -.1, .04)), rock(.07, PIETRA, (-.18, -.34, .02), 7), rock(.05, PIETRA, (.24, -.3, .02), 9)]
    join(o, "v")


ICON = {"giorno": (giorno, dict(scale=1.86, c=(0, 0, .5), cam_h=20, az=-20, glow=1.1)), "torre": (torre, dict(scale=2.3, c=(0, 0, .76), cam_h=16, az=-18, glow=1.2)),
        "infinita": (infinita, dict(scale=1.18, c=(0, 0, .5), cam_h=4, az=-10)), "settimana": (settimana, dict(scale=1.6, c=(0, 0, .4), cam_h=17, az=-16)),
        "segreti": (segreti, dict(scale=1.6, c=(0, 0, .4), cam_h=17, az=-20, glow=1.0))}

if __name__ == "__main__":
    for n, (f, kw) in ICON.items():
        if ONLY and n not in ONLY:
            continue
        clear(); f(); ao(ground=False, dist=.2, strength=.55); scene(**kw)
        s = bpy.context.scene; s.render.resolution_x = s.render.resolution_y = 400; s.cycles.samples = 48
        p = "/tmp/sf_%s.png" % n
        s.render.filepath = p
        bpy.ops.render.render(write_still=True)
        print("SFIDA", n, flush=True)
