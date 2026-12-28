"""Suoni di forzieri, monete, ponte e avvisi, fatti da zero (nessun campione esterno).   python3 suoni_premi.py"""
import numpy as np, os, wave
SR = 22050
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../godot-3d/audio')
rng = np.random.default_rng(4)
T = lambda d: np.arange(int(SR * d)) / SR


def mix(d, *parts):
    o = np.zeros(int(SR * d))
    for at, s in parts:
        i = int(at * SR); s = s[:max(0, len(o) - i)]; o[i:i + len(s)] += s
    return o


def lp(x, k):
    y = np.convolve(x, np.ones(k) / k, 'same'); return y


def legno(f=190, d=.16, a=1.0):
    """colpo secco sul legno"""
    t = T(d)
    s = sum(np.sin(2 * np.pi * f * r * t + p) * np.exp(-t * q) * w for r, p, q, w in ((1, 0, 26, 1), (1.62, .4, 38, .6), (2.71, 1, 55, .35), (4.1, .3, 90, .2)))
    n = lp(rng.standard_normal(len(t)), 4) * np.exp(-t * 160) * .9
    return a * (s * .5 + n)


def ferro(f=2300, d=.12, a=.25):
    t = T(d)
    return a * sum(np.sin(2 * np.pi * f * r * t) * np.exp(-t * q) for r, q in ((1, 45), (1.51, 60), (2.13, 80)))


def camp(f, d=.6, a=.35, dec=7):
    """nota morbida di campanella"""
    t = T(d)
    return a * (1 - np.exp(-t * 400)) * (np.sin(2 * np.pi * f * t) * np.exp(-t * dec) + .35 * np.sin(4 * np.pi * f * t) * np.exp(-t * dec * 1.8) + .12 * np.sin(2 * np.pi * 3.01 * f * t) * np.exp(-t * dec * 3))


def cigolio(d=.42):
    """cardine: scattini che accelerano"""
    t = T(d); f = 62 + 95 * (t / d) ** 1.4
    ph = np.cumsum(f) / SR
    imp = np.maximum(0, 1 - (ph % 1) * 6)
    s = imp * np.sin(2 * np.pi * (620 + 260 * t / d) * t) + .5 * imp * np.sin(2 * np.pi * 1130 * t)
    return .34 * s * np.sin(np.pi * np.clip(t / d, 0, 1)) ** .5


def salva(n, x, g=.8):
    x = x / max(1e-6, np.abs(x).max()) * g
    k = min(len(x), 300); x[-k:] *= np.linspace(1, 0, k)
    with wave.open(os.path.join(OUT, n + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype('<i2').tobytes())
    print(n, round(len(x) / SR, 2), 's')


if __name__ == '__main__':
    # tocco sul forziere: due colpetti di legno e la serratura che tintinna
    salva('forz_tocco', mix(.42, (0, legno(170)), (.10, legno(205, a=.7)), (.03, ferro()), (.15, ferro(2700, a=.18)), (.22, ferro(2450, a=.1))), .7)
    # coperchio: scatto, cardine, colpo, poi luccichio che sale
    sc = [(.52 + i * .062, camp(f, .75, .30 - i * .012, 5.5)) for i, f in enumerate((784, 988, 1175, 1568, 1976, 2349))]
    salva('forz_apri', mix(1.65, (0, ferro(1900, a=.5)), (.02, legno(150, a=.6)), (.07, cigolio()), (.49, legno(120, .22, 1.0)), *sc), .78)
    # ogni premio che salta fuori
    salva('premio', mix(.34, (0, camp(1319, .3, .4, 14)), (.045, camp(1760, .28, .4, 12))), .5)
    salva('moneta', mix(.42, (0, camp(1976, .12, .4, 22)), (.07, camp(2637, .35, .45, 10))), .5)
    salva('cura', mix(.62, (0, camp(523, .4, .4, 8)), (.09, camp(659, .4, .4, 8)), (.18, camp(784, .44, .45, 7))), .55)
    # assi del ponte: seguono l'animazione (una ogni 7 centesimi)
    salva('ponte', mix(1.05, *[(.20 + i * .07, legno(150 + 14 * i + rng.uniform(-8, 8), .15, .75 + rng.uniform(-.1, .15))) for i in range(7)], (.0, legno(95, .2, .6)), (.80, legno(110, .22, .9))), .62)
    # avviso di impresa o forziere pronto
    salva('avviso', mix(.95, (0, camp(659, .5, .35, 7)), (.11, camp(880, .5, .35, 7)), (.22, camp(1319, .7, .4, 5))), .5)
