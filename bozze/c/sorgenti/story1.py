# -*- coding: utf-8 -*-
"""Mondo 1 · Arcipelago dell'Alba: 4 scene illustrate di apertura (824x1760)."""
import sys, math, random, time
sys.path.insert(0, '/home/claude/blender-menu')
import scenes as S
from scenes import *

def ship(x, y, s, sail=(0.95, 0.92, 0.85), flag=(0.1, 0.1, 0.12), rot=0):
    hull = mat('hull', (0.30, 0.15, 0.06), 0.8); noise_bump(hull, 30, 0.5)
    o = sphere(1.0 * s, (x, y, 0.1 * s), hull, 40, scale=(1.7, 0.5, 0.42)); o.rotation_euler = (0, 0, rot)
    for dx, h in ((-0.45, 2.1), (0.4, 2.5)):
        cyl(0.04 * s, h * s, (x + dx * s, y, h * s / 2 + 0.2 * s), hull, verts=8)
        sm = mat('sail', (0.13, 0.10, 0.12), 0.9)
        box((1.0 + dx * 0.2) * s, 0.05 * s, (1.35 + dx * 0.3) * s, (x + dx * s, y - 0.12 * s, (h * 0.55 + 0.25) * s), sm, 0.02 * s)
    fm = mat('fl', flag, 0.7)
    sphere(1.0 * s, (x + 0.4 * s + 0.28 * s, y, 2.75 * s), fm, 12, scale=(0.3, 0.02, 0.14))

def sunball(x, y, z, r, col=(1.0, 0.82, 0.5), e=7):
    sphere(r, (x, y, z), mat('sn', col, 0.3, emit=(*col, e)), 24)

def b1():   # l'alba sul mare, un'isola con la tua bandiera
    rnd = random.Random(11)
    sky((1.0, 0.72, 0.48), (0.28, 0.35, 0.72), 1.0); sun(7, 175, 3.2, (1.0, 0.72, 0.42))
    sea((0.02, 0.22, 0.34), (0.55, 0.50, 0.50), 0.08, 0.14)
    cam(); island(-0.8, 3.8, 1.4, (0.95, 0.82, 0.52), (0.28, 0.58, 0.14), rnd, 4, flag=(0.98, 0.78, 0.2))
    sunball(2, 160, 5.5, 9, (1.0, 0.78, 0.40), 9)
    for i in range(10): cloud(rnd.uniform(-45, 45), rnd.uniform(70, 120), rnd.uniform(6, 18), rnd.uniform(5, 10), rnd, (1.0, 0.72, 0.62))

def b2():   # l'arcipelago, tante isole
    rnd = random.Random(12)
    sky((0.98, 0.88, 0.7), (0.20, 0.5, 0.92), 1.0); sun(28, 170, 2.6, (1.0, 0.9, 0.7))
    sea((0.0, 0.34, 0.42), (0.18, 0.66, 0.66), 0.09)
    cam()
    island(-2.2, 3.0, 1.0, (0.96, 0.84, 0.55), (0.3, 0.62, 0.16), rnd, 3, flag=(0.98, 0.78, 0.2))
    island(1.9, 5.5, 1.1, (0.96, 0.84, 0.55), (0.3, 0.62, 0.16), rnd, 4)
    island(-1.0, 11, 1.5, (0.95, 0.83, 0.55), (0.26, 0.58, 0.15), rnd, 4, rock=(0.5, 0.45, 0.4))
    island(3.0, 17, 1.8, (0.95, 0.83, 0.55), (0.26, 0.58, 0.15), rnd, 5)
    island(-4.0, 24, 2.2, (0.95, 0.83, 0.55), (0.26, 0.58, 0.15), rnd, 5)
    for i in range(12): cloud(rnd.uniform(-45, 45), rnd.uniform(60, 120), rnd.uniform(5, 16), rnd.uniform(5, 9), rnd, (1, 0.96, 0.9))

def b3():   # le vele del Capitano all'orizzonte, cielo che si scurisce
    rnd = random.Random(13)
    sky((0.78, 0.62, 0.55), (0.14, 0.2, 0.42), 0.95); sun(12, 190, 1.7, (1.0, 0.78, 0.6))
    sea((0.02, 0.14, 0.22), (0.30, 0.34, 0.38), 0.14, 0.18)
    cam(); island(-2.6, 3.0, 1.0, (0.9, 0.78, 0.5), (0.25, 0.5, 0.13), rnd, 3, flag=(0.98, 0.78, 0.2))
    ship(2.4, 15, 2.1, rot=0.12); ship(-4.5, 24, 1.8, rot=-0.1); ship(7.5, 30, 1.7, rot=0.15)
    for i in range(22): cloud(rnd.uniform(-45, 45), rnd.uniform(50, 110), rnd.uniform(4, 18), rnd.uniform(6, 11), rnd, (0.52, 0.45, 0.48))

def b4():   # si parte: la tua isola in pieno giorno, bandiera al vento
    rnd = random.Random(14)
    sky((0.85, 0.92, 1.0), (0.10, 0.45, 0.95), 1.0); sun(40, 160, 3.0, (1.0, 0.94, 0.82))
    sea((0.0, 0.40, 0.50), (0.20, 0.72, 0.72), 0.08)
    cam(); island(0.0, 3.3, 1.6, (0.97, 0.86, 0.58), (0.3, 0.66, 0.17), rnd, 5, flag=(0.98, 0.78, 0.2))
    island(-4.5, 14, 1.3, (0.96, 0.84, 0.55), (0.3, 0.62, 0.16), rnd, 3)
    for i in range(9): cloud(rnd.uniform(-45, 45), rnd.uniform(70, 120), rnd.uniform(6, 16), rnd.uniform(5, 9), rnd, (1, 1, 1))

if __name__ == '__main__':
    what = sys.argv[sys.argv.index('--') + 1:]; t0 = time.time()
    for i, f in enumerate((b1, b2, b3, b4), 1):
        if str(i) in what: S.render_scene('storia/mondo1_%d.webp' % i, f, 36); print('scena', i, time.time() - t0, flush=True)
    print('done', time.time() - t0)
