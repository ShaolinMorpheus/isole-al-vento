"""Trama ripetibile usata dagli shader di terreno, acqua e lava (un solo file al posto di tanti calcoli per pixel).
R = macchie morbide, G = rete di celle (1 = sui bordi), B = fili d'erba / striature, A non usato.   python3 trama_fx.py"""
import numpy as np, os
from PIL import Image
N = 256
rng = np.random.default_rng(7)


def sm(cells):
    g = rng.random((cells, cells)); x = np.arange(N) * cells / N
    i = x.astype(int); f = x - i; f = f * f * (3 - 2 * f); j = (i + 1) % cells
    a = g[np.ix_(i, i)] * (1 - f)[None] + g[np.ix_(i, j)] * f[None]
    b = g[np.ix_(j, i)] * (1 - f)[None] + g[np.ix_(j, j)] * f[None]
    return a * (1 - f)[:, None] + b * f[:, None]


def norm(a, lo=1, hi=99):
    p, q = np.percentile(a, [lo, hi]); return np.clip((a - p) / (q - p), 0, 1)


R = norm(sum(sm(c) * w for c, w in ((4, 1), (8, .6), (16, .35), (32, .2), (64, .1))))
# celle
K = 6; pts = [((i + rng.uniform(.15, .85)) / K, (j + rng.uniform(.15, .85)) / K) for i in range(K) for j in range(K)]
y, x = np.mgrid[0:N, 0:N] / N
wx, wy = (sm(8) - .5) * .05, (sm(8) - .5) * .05
D = []
for px, py in pts:
    dx = np.abs(x + wx - px) % 1; dy = np.abs(y + wy - py) % 1
    D.append(np.hypot(np.minimum(dx, 1 - dx), np.minimum(dy, 1 - dy)))
D = np.sort(np.array(D), 0)
G = np.clip(1 - (D[1] - D[0]) * K * 1.7, 0, 1) ** 1.5
# fili: trattini verticali sparsi, sfumati
B = np.zeros((N, N))
for _ in range(1500):
    cx, cy, L, v, s = rng.integers(N), rng.integers(N), rng.integers(7, 17), rng.uniform(.35, 1), rng.uniform(-.35, .35)
    for k in range(L):
        t = k / L; X = int(cx + s * k) % N; Y = (cy - k) % N
        B[Y, X] = max(B[Y, X], v * (.4 + .6 * t)); B[Y, (X + 1) % N] = max(B[Y, (X + 1) % N], v * .5 * (1 - t))
out = np.dstack([R, G, B]); p = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../godot-3d/art/fx_trama.png')
Image.fromarray((out * 255 + .5).astype('uint8')).save(p); print(os.path.getsize(p) // 1024, 'KB')
