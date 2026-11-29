# -*- coding: utf-8 -*-
"""Mondi 2-10: le 36 scene. Uso: blender -b -P story3b.py -- 2:1,2 3:1 ..."""
import sys, math, random, time
sys.path.insert(0, '/home/claude/blender-menu')
from story3 import *

def flakes(rnd, n=70, col=(1, 1, 1), ymin=2, ymax=30, xr=8, zr=(0.5, 9)):
    m = mat('fk', col, 0.5, emit=(*col, 3.0))
    for i in range(n): sphere(rnd.uniform(0.04, 0.09), (rnd.uniform(-xr, xr), rnd.uniform(ymin, ymax), rnd.uniform(*zr)), m, 6)

def cloudfloor(rnd, col=(1, 0.97, 0.92), z=-2.0, n=70, ymin=0, ymax=90):
    for i in range(n): cloud(rnd.uniform(-30, 30), rnd.uniform(ymin, ymax), z + rnd.uniform(-1, 1.5), rnd.uniform(4, 10), rnd, col, 10)

def sparks(rnd, n=45, col=(1.0, 0.5, 0.1)):
    m = mat('sp', col, 0.3, emit=(*col, 14.0))
    for i in range(n): sphere(rnd.uniform(0.03, 0.07), (rnd.uniform(-7, 7), rnd.uniform(3, 30), rnd.uniform(0.5, 9)), m, 6)

def trees_side(rnd, kind, n=14, ymin=4, ymax=34, gap=3.2, col=None, snow=False, **kw):
    for i in range(n):
        y = ymin + (ymax - ymin) * i / n + rnd.uniform(-1, 1); sd = 1 if i % 2 else -1
        x = sd * (gap + rnd.uniform(0, 5) + (y - ymin) * 0.08)
        sc = rnd.uniform(1.1, 1.8) + y * 0.015
        if kind == 'pine': pine(x, y, sc, rnd, col or (0.06, 0.28, 0.14), snow)
        elif kind == 'round': tree_round(x, y, sc, rnd, col or (0.10, 0.34, 0.10))
        elif kind == 'old': old_tree(x, y, sc * 0.9, rnd, col or (0.10, 0.28, 0.12))

# ============================================================= MONDO 2 · nebbia
def w2(n):
    rnd = random.Random(20 + n)
    S.sky((0.80, 0.85, 0.88), (0.42, 0.52, 0.66), 0.95); S.sun(30, 200, 1.0, (0.9, 0.92, 1.0)); S.cam()
    ground((0.20, 0.27, 0.24), (0.32, 0.37, 0.33), 0.5, 0.45)
    if n == 1:
        for (x, y, R, H) in ((-14, 70, 15, 17), (12, 85, 18, 21), (-2, 100, 22, 26)): mountain(x, y, R, H, rnd, (0.36, 0.38, 0.42), (0.9, 0.93, 0.97), 0.72)
        lake(2.5, 11, 5.5, 3.2, (0.18, 0.3, 0.38)); lake(-3, 26, 6, 3, (0.18, 0.3, 0.38))
        for i in range(6): rock_spire(rnd.choice([-1, 1]) * rnd.uniform(5, 9), rnd.uniform(8, 36), rnd.uniform(1.0, 1.8), rnd)
        trees_side(rnd, 'pine', 8, gap=4.5); fogbank(rnd, 18, ymin=4, ymax=60, z=0.8)
    elif n == 2:
        for (x, y, R, H) in ((-14, 70, 15, 17), (13, 80, 17, 19)): mountain(x, y, R, H, rnd, (0.36, 0.38, 0.42), (0.9, 0.93, 0.97), 0.72)
        lake(4, 17, 5, 3, (0.18, 0.3, 0.38)); hut(-3.2, 9.5, 1.5, rnd, (0.45, 0.4, 0.35), (0.3, 0.3, 0.34))
        for x, y in ((-1.6, 5), (-0.3, 4.3), (1.2, 4.9)): figure(x, y, 1.3, (0.3, 0.4, 0.35), hat=(0.25, 0.25, 0.3), staff=True, rot=0.3)
        lantern(1.8, 7.5, 1.3); lantern(-1.8, 12, 1.3); lantern(2.2, 16, 1.3)
        for i in range(5): rock_spire(rnd.choice([-1, 1]) * rnd.uniform(5, 9), rnd.uniform(8, 30), rnd.uniform(1.0, 1.7), rnd)
        fogbank(rnd, 12, ymin=14, ymax=60, z=0.8)
    elif n == 3:
        mountain(-13, 70, 15, 17, rnd, (0.36, 0.38, 0.42), (0.9, 0.93, 0.97), 0.72); mountain(14, 78, 16, 19, rnd, (0.36, 0.38, 0.42), (0.9, 0.93, 0.97), 0.72)
        lake(0, 17, 8, 4.5, (0.15, 0.28, 0.36), emit=(0.3, 0.6, 0.8, 0.25))
        lord(0, 22, 1.4, (0.45, 0.55, 0.68), crown=(0.8, 0.95, 1.0), shard_col=(0.6, 0.92, 1.0))
        for i in range(6): rock_spire(rnd.choice([-1, 1]) * rnd.uniform(6, 10), rnd.uniform(8, 30), rnd.uniform(1.0, 1.7), rnd)
        fogbank(rnd, 16, ymin=6, ymax=50, z=0.7)
    else:
        mountain(-13, 70, 15, 17, rnd, (0.36, 0.38, 0.42), (0.9, 0.93, 0.97), 0.72); mountain(14, 80, 16, 19, rnd, (0.36, 0.38, 0.42), (0.9, 0.93, 0.97), 0.72)
        for i, y in enumerate((8, 12, 17, 23, 30)): lantern((-1 if i % 2 else 1) * (1.8 + i * 0.3), y, 1.3 + i * 0.1)
        for i in range(6): rock_spire(rnd.choice([-1, 1]) * rnd.uniform(5, 9), rnd.uniform(8, 36), rnd.uniform(1.0, 1.8), rnd)
        company(); fogbank(rnd, 20, ymin=14, ymax=70, z=0.9, size=(4, 9))

# ============================================================= MONDO 3 · fuoco
def w3(n):
    rnd = random.Random(30 + n)
    S.sky((1.0, 0.48, 0.22), (0.22, 0.07, 0.10), 1.0); S.sun(8, 185, 1.8, (1.0, 0.55, 0.3)); S.cam()
    ground((0.10, 0.08, 0.08), (0.28, 0.12, 0.06), 0.6, 0.5)
    lv = lambda x, y, rx, ry: lake(x, y, rx, ry, (1.0, 0.35, 0.05), 0.15, 0.4, (1.0, 0.35, 0.05, 6.0))
    smoke = lambda: [cloud(rnd.uniform(-6, 6), rnd.uniform(40, 80), rnd.uniform(14, 24), rnd.uniform(6, 11), rnd, (0.12, 0.09, 0.1), 8) for _ in range(8)]
    if n == 1:
        mountain(0, 52, 20, 24, rnd, (0.16, 0.11, 0.10), (0.35, 0.14, 0.07), 0.3, crater=1.0, lava=True)
        lv(-3, 12, 4, 2); lv(4, 20, 3, 1.6); lv(-5, 30, 3.5, 1.6)
        for i in range(8): rock_spire(rnd.choice([-1, 1]) * rnd.uniform(4, 9), rnd.uniform(6, 34), rnd.uniform(0.9, 1.6), rnd, (0.2, 0.15, 0.14))
        smoke(); sparks(rnd, 25)
    elif n == 2:
        mountain(0, 62, 18, 21, rnd, (0.16, 0.11, 0.10), (0.35, 0.14, 0.07), 0.3, crater=1.0, lava=True)
        hut(-3.4, 9, 1.6, rnd, (0.3, 0.22, 0.2), (0.15, 0.1, 0.1)); hut(3.6, 13, 1.5, rnd, (0.3, 0.22, 0.2), (0.15, 0.1, 0.1)); hut(-2.8, 19, 1.4, rnd, (0.3, 0.22, 0.2), (0.15, 0.1, 0.1))
        box(1.0, 0.5, 0.5, (0.6, 6.2, 0.25), mat('anv', (0.15, 0.15, 0.17), 0.4, 0.8), 0.05); glow(0.6, 5.5, 0.8, (1.0, 0.5, 0.2), 120, 0.4)
        figure(-0.2, 5.4, 1.3, (0.5, 0.3, 0.2), cape=(0.25, 0.15, 0.1), rot=0.4); figure(1.6, 5.2, 1.3, (0.45, 0.3, 0.25), rot=-0.3)
        lv(-6, 26, 3, 1.4); lv(5, 30, 3, 1.4); smoke(); sparks(rnd, 20)
    elif n == 3:
        mountain(0, 58, 19, 22, rnd, (0.16, 0.11, 0.10), (0.35, 0.14, 0.07), 0.3, crater=1.0, lava=True)
        lv(-4, 14, 5, 2.2); lv(5, 22, 4, 1.8)
        lord(0, 16, 1.5, (0.42, 0.10, 0.07), crown=(1.0, 0.6, 0.2), horns=True, shard_col=(1.0, 0.42, 0.1))
        dragon(-3.5, 26, 8.5, 1.15, rnd, rot=0.5, flame=True)
        for i in range(6): rock_spire(rnd.choice([-1, 1]) * rnd.uniform(5, 9), rnd.uniform(6, 34), rnd.uniform(0.9, 1.6), rnd, (0.2, 0.15, 0.14))
        smoke(); sparks(rnd, 35)
    else:
        mountain(0, 52, 20, 24, rnd, (0.16, 0.11, 0.10), (0.35, 0.14, 0.07), 0.3, crater=1.0, lava=True)
        lv(-5, 10, 3.6, 2); lv(5.5, 18, 3.2, 1.8); lv(-4, 30, 4, 1.8)
        for i in range(8): rock_spire(rnd.choice([-1, 1]) * rnd.uniform(5, 9), rnd.uniform(8, 36), rnd.uniform(0.9, 1.6), rnd, (0.2, 0.15, 0.14))
        company(); smoke(); sparks(rnd, 30)

# ============================================================= MONDO 4 · golfo
def w4(n):
    rnd = random.Random(40 + n)
    S.sky((0.52, 0.57, 0.64), (0.12, 0.14, 0.24), 0.85); S.sun(15, 190, 0.7, (0.8, 0.85, 1.0))
    S.sea((0.02, 0.12, 0.18), (0.20, 0.28, 0.34), 0.2, 0.4); S.cam()
    rk = (0.34, 0.32, 0.32); gr = (0.2, 0.38, 0.16)
    for i in range(24): S.cloud(rnd.uniform(-45, 45), rnd.uniform(40, 110), rnd.uniform(4, 18), rnd.uniform(6, 11), rnd, (0.30, 0.32, 0.38))
    if n == 1:
        island2(-3.6, 6, 1.6, (0.6, 0.55, 0.45), gr, rnd, 2, rock=rk); lighthouse(-3.6, 6.5, 1.3, rnd)
        ship2(2.2, 8.5, 1.1, rot=0.4, sail=(0.8, 0.78, 0.72), skull=False); ship2(-1.5, 16, 1.2, rot=-0.3, sail=(0.8, 0.78, 0.72), skull=False); ship2(5.0, 22, 1.3, rot=0.2, sail=(0.8, 0.78, 0.72), skull=False)
        lightning(8, 70, 40, rnd, 38)
    elif n == 2:
        island2(0, 4.2, 1.8, (0.6, 0.55, 0.45), gr, rnd, 2, rock=rk, bushes=2); lighthouse(2.6, 6.2, 1.1, rnd, lit=False)
        figure(-0.5, 3.2, 1.4, (0.5, 0.25, 0.2), hat=(0.2, 0.2, 0.3), staff=True, cape=(0.25, 0.25, 0.35), rot=0.3); figure(0.8, 3.0, 1.3, (0.2, 0.45, 0.8), hat=(0.15, 0.35, 0.7), rot=-0.3)
        ship2(-4.5, 13, 1.2, rot=0.5, sail=(0.8, 0.78, 0.72), skull=False); ship2(5, 20, 1.4, rot=-0.3, sail=(0.8, 0.78, 0.72), skull=False)
    elif n == 3:
        island2(0, 14, 3.0, (0.45, 0.42, 0.38), (0.2, 0.3, 0.16), rnd, 0, rock=(0.3, 0.28, 0.3), bushes=0)
        lord(0, 13, 1.2, (0.16, 0.24, 0.42), crown=(0.7, 0.85, 1.0), shard_col=(0.5, 0.75, 1.0))
        ship2(-5, 9, 1.2, rot=0.6, sail=(0.15, 0.15, 0.2)); ship2(5.5, 22, 1.5, rot=-0.4, sail=(0.15, 0.15, 0.2))
        lightning(-5, 28, 38, rnd, 36); lightning(6, 34, 40, rnd, 38); lightning(1, 60, 42, rnd, 40)
    else:
        island2(0, 3.6, 1.7, (0.6, 0.55, 0.45), gr, rnd, 1, rock=rk, bushes=2, flag=(0.98, 0.78, 0.2)); lighthouse(3.2, 13, 1.7, rnd)
        island2(3.4, 13, 2.0, (0.45, 0.42, 0.38), gr, rnd, 0, rock=rk, bushes=0)
        company(0, 3.6, 1.1); ship2(-6, 18, 1.4, rot=0.4, sail=(0.8, 0.78, 0.72), skull=False)
        lightning(-8, 60, 40, rnd, 38)

# ============================================================= MONDO 5 · foresta
def w5(n):
    rnd = random.Random(50 + n)
    S.sky((0.45, 0.62, 0.48), (0.10, 0.22, 0.22), 0.7); S.sun(35, 210, 1.2, (0.9, 1.0, 0.7)); S.cam()
    ground((0.05, 0.12, 0.06), (0.12, 0.22, 0.08), 0.35, 0.4)
    mixed = lambda nn=16, gap=3.2: (trees_side(rnd, 'old', nn // 3, 4, 36, gap), trees_side(rnd, 'round', nn // 2, 4, 40, gap), trees_side(rnd, 'pine', nn // 2, 4, 40, gap))
    mush = lambda k: [mushroom(rnd.choice([-1, 1]) * rnd.uniform(1.8, 6), rnd.uniform(4, 26), rnd.uniform(1.0, 2.0), rnd, rnd.choice([(0.3, 0.9, 1.0), (1.0, 0.5, 0.9), (0.6, 1.0, 0.5)])) for _ in range(k)]
    if n == 1:
        mixed(24); mush(9); fireflies(rnd, 30)
    elif n == 2:
        mixed(18); figure(1.1, 6.5, 1.4, (0.35, 0.26, 0.14), hat=(0.3, 0.22, 0.1), staff=True, rot=-0.4, cape=(0.2, 0.3, 0.15)); mush(6); fireflies(rnd, 22)
        boulder(-2.4, 9, 1.4, rnd, (0.28, 0.3, 0.26))
    elif n == 3:
        old_tree(0, 30, 4.8, rnd); mixed(20, 4.0); mush(10)
        lord(0, 18, 1.35, (0.16, 0.32, 0.12), crown=(0.6, 0.9, 0.4), horns=True, shard_col=(0.4, 1.0, 0.4)); fireflies(rnd, 26)
    else:
        mixed(22, 2.6); mush(8); company(); fireflies(rnd, 35)

# ============================================================= MONDO 6 · gelo
def w6(n):
    rnd = random.Random(60 + n)
    S.sky((0.82, 0.90, 1.0), (0.55, 0.70, 0.90), 1.0); S.sun(20, 190, 2.2, (1.0, 0.97, 0.92)); S.cam()
    ground((0.86, 0.91, 0.96), (0.70, 0.80, 0.92), 0.3, 0.35)
    peaks = lambda: [mountain(x, y, R, H, rnd, (0.45, 0.5, 0.58), (0.98, 0.99, 1.0), 0.3) for (x, y, R, H) in ((-14, 66, 15, 18), (13, 78, 17, 22), (0, 100, 24, 28))]
    if n == 1:
        peaks(); trees_side(rnd, 'pine', 16, 4, 40, 3.5, (0.05, 0.22, 0.16), True); flakes(rnd, 110); lake(0, 12, 4, 2, (0.8, 0.92, 1.0))
    elif n == 2:
        peaks(); lake(0, 14, 7, 4.5, (0.72, 0.90, 1.0), 0.14, 0.06); floe(-5, 8, 1.2, rnd); floe(5, 9, 1.0, rnd)
        figure(0.3, 11, 1.4, (0.2, 0.4, 0.7), hat=(0.9, 0.9, 1.0), cape=(0.9, 0.3, 0.3), staff=True, rot=0.3)
        trees_side(rnd, 'pine', 10, 4, 34, 6, (0.05, 0.22, 0.16), True); flakes(rnd, 50)
    elif n == 3:
        peaks(); iceberg(-5, 14, 2.0, rnd); iceberg(5, 18, 2.4, rnd); iceberg(-4, 28, 2.8, rnd); iceberg(6, 32, 3.0, rnd)
        lord(0, 16, 1.5, (0.55, 0.78, 0.95), crown=(0.85, 0.97, 1.0), shard_col=(0.5, 0.9, 1.0)); flakes(rnd, 70)
    else:
        peaks(); lake(2, 18, 6, 3.5, (0.72, 0.90, 1.0), 0.14, 0.06)
        for i in range(5): floe(rnd.uniform(-5, 6), rnd.uniform(10, 24), rnd.uniform(0.6, 1.2), rnd)
        trees_side(rnd, 'pine', 12, 4, 38, 5, (0.05, 0.22, 0.16), True); company(); flakes(rnd, 90)

# ============================================================= MONDO 7 · tuoni
def w7(n):
    rnd = random.Random(70 + n)
    S.sky((0.45, 0.35, 0.55), (0.10, 0.08, 0.20), 0.8); S.sun(15, 200, 0.6, (0.7, 0.6, 0.9)); S.cam()
    ground((0.14, 0.11, 0.10), (0.22, 0.17, 0.14), 0.4, 0.3)
    for i in range(20): S.cloud(rnd.uniform(-45, 45), rnd.uniform(40, 110), rnd.uniform(6, 22), rnd.uniform(6, 11), rnd, (0.2, 0.17, 0.28))
    puddles = lambda k: [lake(rnd.uniform(-5, 5), rnd.uniform(5, 30), rnd.uniform(1.2, 2.5), rnd.uniform(0.7, 1.3), (0.2, 0.2, 0.3), 0.10, 0.06) for _ in range(k)]
    if n == 1:
        for i in range(9): menhir((-1 if i % 2 else 1) * rnd.uniform(2.4, 4.0), 5 + i * 3.4, rnd.uniform(1.1, 1.7), rnd)
        puddles(6); lightning(-7, 55, 38, rnd, 36); lightning(9, 70, 40, rnd, 38)
        for i in range(5): boulder(rnd.choice([-1, 1]) * rnd.uniform(5, 9), rnd.uniform(6, 34), rnd.uniform(1, 1.8), rnd)
    elif n == 2:
        hut(-3.4, 10, 1.6, rnd, (0.35, 0.28, 0.2), (0.2, 0.14, 0.1))
        for x, y in ((-1.4, 5), (0, 4.4), (1.3, 5.1)): figure(x, y, 1.3, (0.4, 0.3, 0.22), hat=(0.2, 0.18, 0.22), staff=True, rot=0.2)
        for i in range(5): menhir((-1 if i % 2 else 1) * rnd.uniform(3.5, 5), 9 + i * 4.4, rnd.uniform(1.0, 1.5), rnd)
        puddles(5); lightning(8, 60, 40, rnd, 38)
    elif n == 3:
        for k in range(8):
            a = k / 8 * 6.28; menhir(math.cos(a) * 6.0, 16 + math.sin(a) * 3.2, rnd.uniform(1.2, 1.6), rnd)
        menhir(0, 18, 2.4, rnd, rune=(0.9, 0.5, 1.0), e=8.0)
        lord(0, 12, 1.3, (0.30, 0.20, 0.50), crown=(0.8, 0.7, 1.0), horns=True, shard_col=(0.75, 0.45, 1.0))
        dragon(-2.5, 30, 11, 1.2, rnd, col=(0.3, 0.14, 0.42), wing=(0.35, 0.18, 0.5), rot=0.5)
        lightning(-6, 40, 40, rnd, 38); lightning(7, 52, 40, rnd, 38); lightning(0, 74, 42, rnd, 40); puddles(4)
    else:
        for i in range(8): menhir((-1 if i % 2 else 1) * rnd.uniform(3.0, 4.4), 8 + i * 3.4, rnd.uniform(1.1, 1.6), rnd)
        company(); puddles(5); lightning(-8, 60, 40, rnd, 38); lightning(9, 75, 42, rnd, 40)

# ============================================================= MONDO 8 · arcipelago spezzato
def w8(n):
    rnd = random.Random(80 + n)
    S.sky((1.0, 0.92, 0.75), (0.25, 0.60, 0.95), 1.0); S.sun(35, 170, 3.0, (1.0, 0.95, 0.8))
    S.sea((0.0, 0.42, 0.50), (0.25, 0.80, 0.75), 0.08, 0.10); S.cam()
    sand = (0.97, 0.88, 0.62); gr = (0.28, 0.60, 0.20)
    for i in range(10): S.cloud(rnd.uniform(-45, 45), rnd.uniform(70, 120), rnd.uniform(6, 16), rnd.uniform(5, 9), rnd, (1, 0.97, 0.92))
    sandbar = lambda x, y, rx, ry: sphere(1.0, (x, y, -0.02), mat('sb', (0.95, 0.85, 0.6), 0.9), 24, scale=(rx, ry, 0.12))
    if n == 1:
        for (x, y, s_) in ((-3.5, 5, 1.0), (3, 8, 1.2), (-2, 14, 1.4), (4.5, 19, 1.5), (-5, 25, 1.8), (1, 32, 2.0)): island2(x, y, s_, sand, gr, rnd, 3)
        sandbar(0, 6.5, 2.4, 0.4); sandbar(0.5, 11, 1.6, 0.35); sandbar(1, 16.5, 2.0, 0.4); coral(-1, 8, 1.0, rnd); coral(2, 15, 1.2, rnd)
    elif n == 2:
        island2(-3.2, 4.5, 1.5, sand, gr, rnd, 3, bushes=2)
        ship2(3.0, 8, 0.9, rot=0.5, sail=(0.95, 0.9, 0.8), skull=False)
        figure(-3.0, 3.3, 1.3, (0.2, 0.5, 0.6), hat=(0.9, 0.8, 0.3), staff=True, rot=0.4); figure(-1.8, 3.1, 1.3, (0.7, 0.5, 0.2), rot=0.2)
        island2(4.5, 20, 1.6, sand, gr, rnd, 3); island2(-4, 25, 1.8, sand, gr, rnd, 4); coral(0, 6, 1.3, rnd)
    elif n == 3:
        island2(0, 14, 2.6, sand, (0.3, 0.55, 0.2), rnd, 2, rock=(0.45, 0.42, 0.4), bushes=1)
        lord(0, 13, 1.25, (0.08, 0.36, 0.50), crown=(0.6, 1.0, 0.9), shard_col=(0.3, 1.0, 0.9))
        island2(-5, 7, 1.0, sand, gr, rnd, 2); island2(5.5, 24, 1.8, sand, gr, rnd, 3); coral(3, 8, 1.2, rnd)
    else:
        island2(0, 3.6, 1.7, sand, gr, rnd, 2, flag=(0.98, 0.78, 0.2), bushes=2)
        company(0, 3.6, 1.1); sandbar(0.5, 10, 2.5, 0.5)
        island2(2, 15, 1.4, sand, gr, rnd, 3); sandbar(1.5, 20, 1.6, 0.4); island2(-3, 27, 2.0, sand, gr, rnd, 4, rock=(0.5, 0.46, 0.42))

# ============================================================= MONDO 9 · cratere
def w9(n):
    rnd = random.Random(90 + n)
    S.sky((0.95, 0.30, 0.10), (0.15, 0.03, 0.05), 1.0); S.sun(8, 185, 1.4, (1.0, 0.4, 0.2)); S.cam()
    ground((0.05, 0.04, 0.04), (0.15, 0.06, 0.04), 0.5, 0.45)
    lv = lambda x, y, rx, ry: lake(x, y, rx, ry, (1.0, 0.35, 0.05), 0.15, 0.4, (1.0, 0.35, 0.05, 7.0))
    smoke = lambda: [cloud(rnd.uniform(-8, 8), rnd.uniform(40, 80), rnd.uniform(14, 26), rnd.uniform(6, 11), rnd, (0.10, 0.07, 0.07), 8) for _ in range(9)]
    big = lambda: mountain(0, 44, 24, 28, rnd, (0.12, 0.08, 0.08), (0.30, 0.10, 0.06), 0.3, crater=1.0, lava=True)
    if n == 1:
        big(); lv(-4, 12, 4.5, 2.2); lv(5, 20, 4, 2); lv(-5, 30, 4, 1.8); smoke(); sparks(rnd, 40)
        for i in range(7): rock_spire(rnd.choice([-1, 1]) * rnd.uniform(5, 9), rnd.uniform(6, 34), rnd.uniform(0.9, 1.6), rnd, (0.16, 0.12, 0.12))
    elif n == 2:
        for i in range(6): menhir((-1 if i % 2 else 1) * rnd.uniform(2.8, 4.2), 6 + i * 4.2, rnd.uniform(1.2, 1.7), rnd, col=(0.2, 0.16, 0.16), rune=(1.0, 0.55, 0.15), e=6.0)
        for i in range(5): crystal(rnd.choice([-1, 1]) * rnd.uniform(4, 8), rnd.uniform(6, 30), rnd.uniform(1.0, 1.8), rnd)
        figure(0.0, 6, 1.4, (0.35, 0.2, 0.15), hat=(0.6, 0.3, 0.1), staff=True, cape=(0.4, 0.1, 0.1)); lv(-6, 22, 3, 1.4); smoke(); sparks(rnd, 25)
        mountain(0, 62, 20, 24, rnd, (0.12, 0.08, 0.08), (0.30, 0.10, 0.06), 0.3, crater=1.0, lava=True)
    elif n == 3:
        big(); lv(-4, 12, 5, 2.5); lv(5, 16, 3.5, 1.8)
        lord(0, 15, 2.2, (0.22, 0.07, 0.05), crown=(1.0, 0.45, 0.1), horns=True, shard_col=(1.0, 0.5, 0.1))
        smoke(); sparks(rnd, 50)
    else:
        big(); lv(-5.5, 10, 3.6, 2); lv(5.5, 17, 3.4, 1.8); lv(-4, 29, 4, 1.8)
        for i in range(4): crystal(rnd.choice([-1, 1]) * rnd.uniform(4, 8), rnd.uniform(8, 30), rnd.uniform(1.0, 1.6), rnd)
        company(); smoke(); sparks(rnd, 45)

# ============================================================= MONDO 10 · occhio del ciclone
def w10(n):
    rnd = random.Random(100 + n)
    S.sky((1.0, 0.90, 0.60), (0.35, 0.50, 0.95), 1.1); S.sun(45, 170, 3.5, (1.0, 0.92, 0.75)); S.cam()
    cloudfloor(rnd)
    for k in range(18):   # la parete del ciclone, in lontananza
        a = k / 18 * 6.28; cloud(math.cos(a) * 30, 55 + math.sin(a) * 18, 8 + rnd.uniform(0, 12), rnd.uniform(10, 16), rnd, (0.30, 0.32, 0.45), 12)
    if n == 1:
        floating_island(0, 9, 0.0, 2.6, rnd, trees=3); floating_island(-6, 22, 2.0, 1.8, rnd); floating_island(6, 28, 3.0, 2.0, rnd)
        shard(0, 40, 8, 3.0, (1.0, 0.9, 0.5), 14.0, 5000)
    elif n == 2:
        floating_island(0, 7, 0.0, 3.0, rnd, trees=1)
        cols = [(0.75, 0.2, 0.18), (0.2, 0.45, 0.8), (0.2, 0.6, 0.35), (0.8, 0.65, 0.2), (0.5, 0.3, 0.6), (0.3, 0.7, 0.7), (0.9, 0.5, 0.2), (0.6, 0.6, 0.65)]
        for i, c in enumerate(cols): figure(-3.0 + i * 0.85, 6.3 + 0.5 * math.sin(i), 1.1, c, hat=(c[0] * 0.7, c[1] * 0.7, c[2] * 0.7) if i % 2 else None, staff=(i % 3 == 0))
        banner(-3.6, 8, 1.2, (0.98, 0.78, 0.2)); banner(3.8, 8, 1.2, (0.3, 0.6, 0.9)); floating_island(-6, 24, 2.0, 1.8, rnd); floating_island(6, 30, 3.0, 2.0, rnd)
    elif n == 3:
        floating_island(0, 13, 0.0, 3.2, rnd, trees=0)
        lord(0, 12, 1.3, (0.28, 0.32, 0.55), crown=(1.0, 0.85, 0.3), shard_col=(1.0, 0.9, 0.5))
        dragon(-4.5, 28, 9, 1.4, rnd, col=(0.4, 0.15, 0.12), wing=(0.6, 0.25, 0.15), rot=0.6)
        floating_island(-7, 22, 1.5, 1.5, rnd, trees=1); floating_island(7, 26, 2.5, 1.8, rnd)
    else:
        floating_island(0, 5, 0.0, 3.0, rnd, trees=0); company(0, 4.4, 1.1)
        floating_island(-5, 20, 2.0, 1.8, rnd); floating_island(5.5, 28, 3.0, 2.2, rnd)
        shard(0, 36, 10, 3.4, (1.0, 0.9, 0.5), 14.0, 6000)

WORLDS = {2: w2, 3: w3, 4: w4, 5: w5, 6: w6, 7: w7, 8: w8, 9: w9, 10: w10}
if __name__ == '__main__':
    args = sys.argv[sys.argv.index('--') + 1:]; t0 = time.time()
    samples = 36
    for a in args:
        if a.startswith('s='): samples = int(a[2:]); continue
        w, ns = a.split(':')
        for n in ns.split(','):
            S.render_scene('storia/mondo%s_%s.webp' % (w, n), (lambda f=WORLDS[int(w)], nn=int(n): f(nn)), samples); print('mondo', w, 'scena', n, round(time.time() - t0), flush=True)
    print('done', time.time() - t0)
