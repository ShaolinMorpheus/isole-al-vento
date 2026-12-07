#!/usr/bin/env python3
"""Genera il tema dei boss (assets/musica/boss.mp3): un loop teso di 16 battute, tutto sintetizzato.
Uso: python3 strumenti/audio/boss_theme.py"""
import numpy as np, subprocess, wave, os

SR = 32000
BPM = 128
BEAT = 60.0 / BPM
BARS = 16
N = int(SR * BEAT * 4 * BARS)
TAIL = int(SR * 2.5)           # coda che viene ripiegata sull'inizio per un loop senza stacco
buf = np.zeros(N + TAIL)
rng = np.random.default_rng(7)

def hz(m):
    return 440.0 * 2 ** ((m - 69) / 12)

def put(t0, sig):
    i = int(t0 * SR)
    j = min(len(buf), i + len(sig))
    if i < len(buf):
        buf[i:j] += sig[:j - i]

def env(n, a, d, s=0.0, r=0.0):
    t = np.arange(n) / SR
    e = np.minimum(1.0, t / max(a, 1e-4))
    dec = np.clip((t - a) / max(d, 1e-4), 0, 1)
    e = e * (1 - dec * (1 - s))
    nr = int(r * SR)
    if 0 < nr < n:
        e[-nr:] *= np.linspace(1, 0, nr)
    return e

def lowpass(x, fc):
    from scipy.signal import lfilter
    a = float(np.exp(-2 * np.pi * fc / SR))
    return lfilter([1 - a], [1, -a], x)

def saw(f, n, det=0.0):
    t = np.arange(n) / SR
    return 2 * ((t * f * (1 + det)) % 1.0) - 1

def tone(f, dur, wave_='saw', lp=1500, vol=0.2, a=0.01, d=0.2, s=0.6, r=0.05, det=0.0):
    n = int(dur * SR)
    if wave_ == 'saw':
        x = saw(f, n) + (saw(f, n, det) if det else 0)
        x = x / (2 if det else 1)
    elif wave_ == 'sq':
        x = np.sign(np.sin(2 * np.pi * f * np.arange(n) / SR)) * 0.7
    else:
        x = np.sin(2 * np.pi * f * np.arange(n) / SR)
    x = lowpass(x, lp) if lp else x
    return x * env(n, a, d, s, r) * vol

def kick(vol=0.9):
    n = int(0.28 * SR); t = np.arange(n) / SR
    f = 120 * np.exp(-t * 18) + 42
    ph = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(ph) * np.exp(-t * 11) * vol

def tom(vol=0.55, f0=95):
    n = int(0.45 * SR); t = np.arange(n) / SR
    f = f0 * np.exp(-t * 4) + 55
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = np.sin(ph) * np.exp(-t * 7)
    nz = lowpass(rng.standard_normal(n), 900) * np.exp(-t * 30) * 0.5
    return (x + nz) * vol

def snare(vol=0.35):
    n = int(0.22 * SR); t = np.arange(n) / SR
    nz = rng.standard_normal(n)
    nz = nz - lowpass(nz, 1200)
    return (nz * np.exp(-t * 20) * vol) + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 25) * vol * 0.4

def hat(vol=0.07):
    n = int(0.05 * SR); t = np.arange(n) / SR
    nz = rng.standard_normal(n); nz = nz - lowpass(nz, 6000)
    return nz * np.exp(-t * 70) * vol

# accordi (radice basso, terza e quinta) per 4 battute ciascuno: La minore, Si bemolle, La minore, Sol -> Mi
ROOTS = [33, 34, 33, 31] * 4       # A1, Bb1, A1, G1 (MIDI)
CH = [(57, 60, 64), (58, 62, 65), (57, 60, 64), (55, 59, 62)]

for bar in range(BARS):
    t0 = bar * 4 * BEAT
    sec = (bar // 4) % 4
    root = ROOTS[bar]
    # basso: croma ostinato
    pat = [0, 0, 12, 0, 0, 3, 0, 5] if bar % 4 != 3 else [0, 0, 12, 0, 7, 5, 3, 1]
    for k, off in enumerate(pat):
        put(t0 + k * BEAT / 2, tone(hz(root + off), BEAT / 2 * 0.92, 'saw', lp=420, vol=0.34, a=0.004, d=0.1, s=0.7, r=0.03))
    # pad di archi: triade che entra piano
    if bar % 2 == 0:
        for m in CH[sec]:
            put(t0, tone(hz(m), 2 * 4 * BEAT, 'saw', lp=900, vol=0.06, a=0.9, d=0.5, s=0.8, r=0.6, det=0.006))
    # batteria
    for beat in range(4):
        tb = t0 + beat * BEAT
        if beat in (0, 2): put(tb, kick())
        if beat in (1, 3): put(tb, snare(0.3 if bar < 8 else 0.42))
        if bar >= 4:
            put(tb + BEAT * 0.5, hat())
            put(tb + BEAT * 0.25, hat(0.04)); put(tb + BEAT * 0.75, hat(0.04))
    if bar % 2 == 1:      # tom di rullo a fine frase
        put(t0 + 3.5 * BEAT, tom(0.5, 110)); put(t0 + 3.75 * BEAT, tom(0.5, 90))
    if bar % 4 == 0: put(t0, tom(0.7, 80))
    # melodia da ottoni sulle battute 5-8 e 13-16
    if (bar // 4) % 2 == 1:
        mel = {4: [(0, 69, 1), (1, 72, .5), (1.5, 71, .5), (2, 69, 1), (3, 67, 1)],
               5: [(0, 70, 1), (1, 73, .5), (1.5, 72, .5), (2, 70, 1), (3, 69, 1)],
               6: [(0, 69, .5), (.5, 72, .5), (1, 76, 1), (2, 74, .5), (2.5, 72, .5), (3, 71, 1)],
               7: [(0, 67, 1), (1, 71, 1), (2, 74, 1.5), (3.5, 71, .5)]}[bar % 8 if bar % 8 >= 4 else 4]
        for (b, m, d) in mel:
            put(t0 + b * BEAT, tone(hz(m), d * BEAT * 0.95, 'saw', lp=2200, vol=0.15, a=0.015, d=0.15, s=0.7, r=0.06, det=0.004))

# loop senza stacco: la coda finale si somma all'inizio
loop = buf[:N].copy()
loop[:TAIL] += buf[N:N + TAIL]
loop = np.tanh(loop * 1.1)
loop /= np.max(np.abs(loop)) / 0.78
pcm = (loop * 32767).astype(np.int16)
here = os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, '..', '..', 'www', 'assets', 'musica', 'boss.mp3')
wav = '/tmp/boss_theme.wav'
with wave.open(wav, 'wb') as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-ac', '2', '-b:a', '96k', out], check=True)
print('scritto', out, round(N / SR, 1), 's')
