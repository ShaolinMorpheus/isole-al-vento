# -*- coding: utf-8 -*-
"""Mondo 1 · Arcipelago dell'Alba: terreno Blender caldo, con fiori di campo, trifogli, rive di sabbia, ninfee e canne.
Uso: python3 alba.py -- prato lago bosco monte stazione base    (scrive in out/C_drop/assets/terreno-alba/)"""
import sys, math, random, time
sys.path.insert(0, '/home/claude/blender-menu')
import terrain as T
from terrain import *
import dropin as D

CTX = dict(seed=1, pond=None, kind='prato', mode='a')
_stage, _render, _ramp = D.stage, T.render, T.ramp_mat

def warm_stage(*a, **k):
    _stage(*a, **k)
    for o in bpy.data.objects:
        if o.type == 'LIGHT' and o.data.type == 'AREA':
            c = o.data.color
            if c[2] < 0.95 and c[0] > 0.95: o.data.color = (1.0, 0.90, 0.68); o.data.energy *= 1.15   # sole basso e caldo
            elif c[2] > 0.95 and c[0] < 0.9: o.data.color = (0.72, 0.86, 1.0)
D.stage = warm_stage

def warm_ramp(name, stops, *a, **k):
    if name == 'gr':
        stops = [(p, (min(1, c[0] * 1.12 + 0.015), min(1, c[1] * 1.07 + 0.02), c[2] * 0.82)) for p, c in stops]
    return _ramp(name, stops, *a, **k)
T.ramp_mat = warm_ramp

def petals(x, y, z, n, r, pr, col, rnd, scl=(1.7, 0.6, 0.22), tilt=0.25):
    m = mat('pt', col, 0.55, 0, 0, 0.1, 0.4)
    for i in range(n):
        a = i / n * 6.283 + rnd.uniform(-0.1, 0.1)
        o = sphere(pr, (x + math.cos(a) * r, y + math.sin(a) * r, z), m, 10, scale=scl)
        o.rotation_euler = (0, -tilt, a)
    return m

def daisy(x, y, rnd, s=1.0):
    h = rnd.uniform(0.07, 0.11) * s
    stem = mat('stem', (0.12, 0.38, 0.06), 0.8)
    cyl(0.0035, h, (x, y, h / 2), stem, verts=6)
    petals(x, y, h, 9, 0.021 * s, 0.011 * s, (1.0, 0.99, 0.95), rnd)
    sphere(0.011 * s, (x, y, h + 0.004), mat('dc', (1.0, 0.78, 0.08), 0.6), 12, scale=(1, 1, 0.8))

def buttercup(x, y, rnd):
    h = rnd.uniform(0.045, 0.075)
    cyl(0.003, h, (x, y, h / 2), mat('stem', (0.12, 0.38, 0.06), 0.8), verts=6)
    petals(x, y, h, 5, 0.008, 0.0095, (1.0, 0.82, 0.10), rnd, (1, 1, 0.55), 0.5)

def poppy(x, y, rnd):
    h = rnd.uniform(0.08, 0.12)
    cyl(0.0035, h, (x, y, h / 2), mat('stem', (0.14, 0.34, 0.06), 0.8), verts=6)
    sphere(0.020, (x, y, h), mat('pp', (0.88, 0.10, 0.07), 0.5, 0, 0.1, 0.4), 14, scale=(1, 1, 0.55))
    sphere(0.007, (x, y, h + 0.007), mat('pc', (0.10, 0.05, 0.04), 0.7), 8)

def clover(x, y, rnd):
    m = mat('cl', (0.30, 0.62, 0.12), 0.7)
    a0 = rnd.uniform(0, 6.28)
    for i in range(3):
        a = a0 + i * 2.094
        sphere(0.011, (x + math.cos(a) * 0.010, y + math.sin(a) * 0.010, 0.006), m, 10, scale=(1, 1, 0.22))

def free(x, y, pad=1.28):
    p = CTX['pond']
    if not p: return True
    return (x - p[0]) ** 2 / (p[2] * pad) ** 2 + (y - p[1]) ** 2 / (p[3] * pad) ** 2 > 1

def meadow(rnd, nd, nb, npp, ncl):
    placed = 0
    def pos():
        while True:
            x = rnd.uniform(-0.44, 0.44); y = rnd.uniform(-0.46, 0.42)
            if free(x, y): return x, y
    for _ in range(nd): daisy(*pos(), rnd, rnd.uniform(0.85, 1.25))
    for _ in range(nb): buttercup(*pos(), rnd)
    for _ in range(npp): poppy(*pos(), rnd)
    for _ in range(ncl):
        cx, cy = pos()
        for _ in range(5): clover(cx + rnd.uniform(-0.05, 0.05), cy + rnd.uniform(-0.05, 0.05), rnd)

def lake_extra(rnd):
    px, py, rx, ry = CTX['pond']
    sand = mat('sand', (0.86, 0.72, 0.46), 0.95); noise_bump(sand, 150, 0.25, color_var=True, var=0.12)
    o = cyl(1.0, 0.013, (px, py, 0.0045), sand, verts=64); o.scale = (rx * 1.26, ry * 1.26, 1)
    # ninfee
    lm = mat('lily', (0.12, 0.45, 0.14), 0.5); fm = mat('lf', (1.0, 0.62, 0.78), 0.5)
    for i in range(4):
        a = rnd.uniform(0, 6.28); r = rnd.uniform(0.1, 0.62)
        x, y = px + math.cos(a) * rx * r, py + math.sin(a) * ry * r
        c = cyl(0.036, 0.005, (x, y, 0.019), lm, verts=24); c.scale = (1, 0.85, 1)
        if i % 2 == 0:
            petals(x, y, 0.028, 6, 0.008, 0.009, (1.0, 0.70, 0.84), rnd, (1, 1, 0.6), 0.6)
            sphere(0.006, (x, y, 0.03), mat('lc', (1.0, 0.85, 0.2), 0.6), 8)
    # canne con pannocchie
    rm = mat('reed', (0.28, 0.46, 0.14), 0.7); bm = mat('cat', (0.32, 0.17, 0.07), 0.8)
    a0 = rnd.uniform(0.6, 2.5)
    for i in range(7):
        a = a0 + rnd.uniform(-0.45, 0.45); r = rnd.uniform(1.22, 1.42)
        x, y = px + math.cos(a) * rx * r, py + math.sin(a) * ry * r
        h = rnd.uniform(0.17, 0.27)
        t = cyl(0.0035, h, (x, y, h / 2 + 0.01), rm, verts=6); t.rotation_euler = (rnd.uniform(-.12, .12), rnd.uniform(-.12, .12), 0)
        if i % 2 == 0: cyl(0.0085, 0.045, (x, y, h + 0.02), bm, verts=8)

def hook():
    rnd = random.Random(CTX['seed'] * 7 + 1)
    k, md = CTX['kind'], CTX['mode']
    if k == 'prato':
        meadow(rnd, 8 if md == 'a' else 4, 5 if md == 'a' else 13, 3 if md == 'a' else 1, 3 if md == 'a' else 5)
    elif k == 'lago':
        meadow(rnd, 4, 6, 1, 2); lake_extra(rnd)
    elif k == 'stazione':
        meadow(rnd, 4, 6, 1, 2)
    elif k == 'bosco':
        meadow(rnd, 1, 2, 0, 5)
    elif k == 'base':
        meadow(rnd, 5, 7, 2, 3)
    elif k == 'monte':
        meadow(rnd, 3, 4, 1, 1)

def alba_render():
    hook(); _render()
T.render = alba_render

OUT = 'terreno-alba/terreno_'
def run(what):
    TT = T
    if 'prato' in what:
        for n, seed, md in (('a', 3, 'a'), ('b', 8, 'b')):
            CTX.update(seed=seed, pond=None, kind='prato', mode=md); TT.grass_tiles(OUT + 'prato_%s.png' % n, seed, 'prato', 120 if md == 'a' else 95)
    if 'lago' in what:
        for n, seed, pond in (('a', 5, (0.02, 0.02, 0.27, 0.19)), ('b', 27, (-0.03, 0.0, 0.30, 0.21))):
            CTX.update(seed=seed, pond=pond, kind='lago', mode=n); TT.grass_tiles(OUT + 'lago_%s.png' % n, seed, 'prato', 120, pond=pond, pstyle='water' if n == 'a' else 'deep')
    if 'bosco' in what:
        for n, seed in (('a', 11), ('b', 17)):
            CTX.update(seed=seed, pond=None, kind='bosco', mode=n); TT.grass_tiles(OUT + 'bosco_%s.png' % n, seed, 'bosco', 160, litter=True)
    if 'monte' in what:
        for n, seed in (('a', 41), ('b', 43)):
            CTX.update(seed=seed, pond=None, kind='monte', mode=n); TT.grass_tiles(OUT + 'monte_%s.png' % n, seed, 'bosco', 48, scree=True)
    if 'stazione' in what:
        for n, seed in (('a', 51), ('b', 57)):
            CTX.update(seed=seed, pond=None, kind='stazione', mode=n); TT.grass_tiles(OUT + 'stazione_%s.png' % n, seed, 'stazione', 110)
    if 'base' in what:
        CTX.update(seed=31, pond=None, kind='base', mode='a'); TT.grass_tiles(OUT + 'base_blu.png', 31, 'prato', 110, base=(0.15, 0.45, 1.0))
        CTX.update(seed=33, pond=None, kind='base', mode='a'); TT.grass_tiles(OUT + 'base_oro.png', 33, 'prato', 110, base=(1.0, 0.7, 0.1))

if __name__ == '__main__':
    t0 = time.time(); run(sys.argv[sys.argv.index('--') + 1:]); print('done', time.time() - t0)
