#!/usr/bin/env python3
"""Genera le icone delle Imprese (medaglie + simboli) come PNG 128x128 con rsvg-convert.
Uso: python3 strumenti/icone/imprese_icone.py   ->  godot-3d/art/ach/*.png
Sono icone vettoriali provvisorie fatte in codice: Muse può sostituirle con le sue (stessi nomi file)."""
import os, subprocess, sys

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot-3d', 'art', 'ach')
os.makedirs(OUT, exist_ok=True)
O = '#3b2410'  # contorno

def svg(body, defs=''):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><defs>{defs}</defs>{body}</svg>'

def lg(id, a, b, x1=0, y1=0, x2=0, y2=1):
    return f'<linearGradient id="{id}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'

def st(w=4): return f'stroke="{O}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"'

G = {}
# ---------------------------------------------------------------- medaglie
def medal(name, c1, c2, c3):
    defs = lg('r', c1, c3) + f'<radialGradient id="d" cx="0.5" cy="0.35" r="0.75"><stop offset="0" stop-color="#58b6f0"/><stop offset="1" stop-color="#1c4f93"/></radialGradient>' + lg('h', '#ffffff', '#ffffff00')
    body = (f'<circle cx="64" cy="64" r="60" fill="url(#r)" {st(4)}/>'
            f'<circle cx="64" cy="64" r="50" fill="{c2}" stroke="{O}" stroke-width="3"/>'
            f'<circle cx="64" cy="64" r="46" fill="url(#d)"/>'
            f'<path d="M26 50 A42 42 0 0 1 100 38" fill="none" stroke="url(#h)" stroke-width="7" stroke-linecap="round" opacity="0.55"/>')
    G['medal_' + name] = svg(body, defs)
medal('bronzo', '#f0b27a', '#9a5a2a', '#a35f2c')
medal('argento', '#f4f7fb', '#8794a6', '#9aa7b8')
medal('oro', '#ffe27a', '#b9811c', '#e0a41c')

# ---------------------------------------------------------------- simboli
G['flag'] = svg(f'''<path d="M44 108 V24" stroke="{O}" stroke-width="12" stroke-linecap="round"/><path d="M44 108 V24" stroke="#c98c4a" stroke-width="6" stroke-linecap="round"/>
<circle cx="44" cy="20" r="7" fill="url(#g)" {st(3)}/>
<path d="M48 28 C66 18 80 38 102 28 L102 68 C80 78 66 58 48 68 Z" fill="url(#f)" {st(4)}/>
<path d="M52 36 C66 30 78 44 96 38" stroke="#ffffff" stroke-opacity=".45" stroke-width="4" fill="none" stroke-linecap="round"/>''', lg('f', '#ff7a66', '#c42d2d') + lg('g', '#ffe27a', '#e0a41c'))

import math
def star_path(cx, cy, ro, ri, n=5):
    pts = []
    for i in range(n * 2):
        a = -math.pi / 2 + i * math.pi / n
        r = ro if i % 2 == 0 else ri
        pts.append(f'{cx + r * math.cos(a):.1f},{cy + r * math.sin(a):.1f}')
    return 'M' + ' L'.join(pts) + ' Z'
G['star'] = svg(f'<path d="{star_path(64, 68, 46, 20)}" fill="url(#g)" {st(5)}/><path d="{star_path(64, 68, 30, 13)}" fill="#fff6b8" opacity=".55"/><path d="M98 22 l3 8 8 3 -8 3 -3 8 -3 -8 -8 -3 8 -3z" fill="#fff" opacity=".9"/>', lg('g', '#ffe98a', '#f0a21c'))

sword = f'''<g><path d="M64 14 L72 24 V86 H56 V24 Z" fill="url(#b)" {st(4)}/><path d="M64 20 V82" stroke="#fff" stroke-opacity=".6" stroke-width="3"/>
<rect x="42" y="86" width="44" height="10" rx="5" fill="url(#g)" {st(4)}/><rect x="58" y="96" width="12" height="18" rx="3" fill="#8a4d22" {st(4)}/><circle cx="64" cy="118" r="6" fill="url(#g)" {st(3)}/></g>'''
G['swords'] = svg(f'<g transform="translate(64 64) scale(.98) rotate(40) translate(-64 -64)">{sword}</g><g transform="translate(64 64) scale(.98) rotate(-40) translate(-64 -64)">{sword}</g>', lg('b', '#f4f8ff', '#8fa3bd') + lg('g', '#ffe27a', '#d89a14'))

G['shield'] = svg(f'''<path d="M64 14 L102 28 V64 C102 88 84 102 64 112 C44 102 26 88 26 64 V28 Z" fill="url(#s)" {st(5)}/>
<path d="M64 24 L92 34 V62 C92 80 78 92 64 100 C50 92 36 80 36 62 V34 Z" fill="url(#t)" stroke="#ffe27a" stroke-width="4"/>
<path d="M46 62 L59 76 L84 46" fill="none" stroke="{O}" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/><path d="M46 62 L59 76 L84 46" fill="none" stroke="#ffffff" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>''', lg('s', '#ffe27a', '#d89a14') + lg('t', '#4f9cf0', '#1f4f9c'))

G['crown'] = svg(f'''<path d="M20 94 L16 42 L44 64 L64 28 L84 64 L112 42 L108 94 Z" fill="url(#g)" {st(5)}/>
<rect x="20" y="94" width="88" height="16" rx="5" fill="url(#g2)" {st(5)}/>
<circle cx="64" cy="76" r="8" fill="#e8344a" {st(3)}/><circle cx="38" cy="80" r="5" fill="#3aa0ff" {st(3)}/><circle cx="90" cy="80" r="5" fill="#3aa0ff" {st(3)}/>
<circle cx="16" cy="40" r="6" fill="#fff6b8" {st(3)}/><circle cx="64" cy="26" r="6" fill="#fff6b8" {st(3)}/><circle cx="112" cy="40" r="6" fill="#fff6b8" {st(3)}/>''', lg('g', '#ffec96', '#e8a817') + lg('g2', '#ffd24a', '#c98a10'))

cloud = lambda f1, f2: f'<path d="M34 84 C18 84 14 62 32 58 C32 38 62 30 72 48 C90 40 106 56 96 74 C112 76 108 90 94 90 H38 Z" fill="url(#c)" {st(5)}/>'
G['rain'] = svg('<g transform="translate(0 -10)">' + cloud(0, 0) + '</g>' + ''.join(f'<path d="M{x} {y} q11 15 0 24 q-11 -9 0 -24z" fill="#59c4ff" {st(3.5)}/>' for x, y in ((34, 86), (62, 94), (90, 86))), lg('c', '#e9f0f8', '#8ea5bf'))
G['fog'] = svg(cloud(0, 0).replace('M34 84', 'M34 70').replace('C18 84 14 62', 'C18 70 14 48').replace('C32 38 62 30 72 48 C90 40 106 56 96 74 C112 76 108 90 94 90 H38 Z', 'C32 28 62 20 72 38 C90 30 106 46 96 64 C112 66 108 78 94 78 H38 Z') + ''.join(f'<rect x="{x}" y="{y}" width="{w}" height="9" rx="4.5" fill="#fff" {st(3)}/>' for x, y, w in ((24, 90, 72), (40, 104, 70))), lg('c', '#f4f6fa', '#aab9cc'))

arms = ''
for k in range(6):
    a = k * 60
    arms += f'<g transform="rotate({a} 64 64)"><path d="M64 64 V16" stroke="{O}" stroke-width="12" stroke-linecap="round"/><path d="M64 34 L50 22 M64 34 L78 22 M64 50 L54 42 M64 50 L74 42" stroke="{O}" stroke-width="10" stroke-linecap="round"/><path d="M64 64 V16" stroke="#dff6ff" stroke-width="6" stroke-linecap="round"/><path d="M64 34 L50 22 M64 34 L78 22 M64 50 L54 42 M64 50 L74 42" stroke="#dff6ff" stroke-width="4.5" stroke-linecap="round"/></g>'
G['snow'] = svg(arms + f'<circle cx="64" cy="64" r="7" fill="#9fe3ff" {st(3)}/>')

def sw_(d, w=7): return f'<path d="{d}" fill="none" stroke="{O}" stroke-width="{w+6}" stroke-linecap="round"/><path d="{d}" fill="none" stroke="#e6f6ff" stroke-width="{w}" stroke-linecap="round"/>'
G['wind'] = svg(sw_('M16 44 H72 C92 44 94 20 76 22 C70 22 66 26 66 30') + sw_('M16 66 H92 C112 66 112 92 94 90 C88 90 84 86 84 82') + sw_('M28 88 H62 C76 88 78 106 66 106 C62 106 58 104 58 100'))

G['volcano'] = svg(f'''<path d="M12 112 L46 44 H82 L116 112 Z" fill="url(#m)" {st(5)}/>
<path d="M46 44 H82 L76 56 L64 50 L52 58 Z" fill="#ff8a1e" {st(4)}/><path d="M58 56 L56 82 L62 70 L66 98 L72 72 L78 86 L72 56 Z" fill="#ffd24a" stroke="{O}" stroke-width="3" stroke-linejoin="round"/>
<circle cx="52" cy="28" r="12" fill="#cfd6df" {st(4)}/><circle cx="70" cy="20" r="14" fill="#e6ebf1" {st(4)}/><circle cx="86" cy="30" r="10" fill="#b9c3cf" {st(4)}/>
<circle cx="30" cy="40" r="3.5" fill="#ff7a1e"/><circle cx="102" cy="44" r="3" fill="#ffb02e"/>''', lg('m', '#a8693a', '#5e3318'))

ticks = ''.join(f'<line x1="64" y1="30" x2="64" y2="36" stroke="{O}" stroke-width="4" stroke-linecap="round" transform="rotate({a} 64 70)"/>' for a in range(0, 360, 30))
G['stopwatch'] = svg(f'''<rect x="54" y="8" width="20" height="14" rx="4" fill="url(#g)" {st(4)}/><rect x="60" y="18" width="8" height="12" fill="#c98a10" {st(3)}/>
<circle cx="64" cy="70" r="42" fill="url(#g)" {st(5)}/><circle cx="64" cy="70" r="33" fill="#fffdf2" {st(4)}/>{ticks}
<path d="M64 70 L82 50" stroke="{O}" stroke-width="7" stroke-linecap="round"/><path d="M64 70 L82 50" stroke="#e8344a" stroke-width="3.5" stroke-linecap="round"/><circle cx="64" cy="70" r="5" fill="{O}"/>
<path d="M100 18 l8 -8 M110 30 l10 -4" stroke="#fff" stroke-width="4" stroke-linecap="round"/>''', lg('g', '#ffe27a', '#d89a14'))

G['flame'] = svg(f'''<path d="M64 10 C70 34 98 46 98 78 C98 100 82 114 64 114 C46 114 30 100 30 78 C30 62 40 54 46 44 C50 56 56 58 58 56 C54 40 58 24 64 10 Z" fill="url(#o)" {st(5)}/>
<path d="M64 52 C68 68 82 74 82 90 C82 102 74 108 64 108 C54 108 46 102 46 90 C46 78 56 70 64 52 Z" fill="url(#y)" stroke="{O}" stroke-width="3"/>
<path d="M64 80 C67 88 72 90 72 96 C72 101 68 104 64 104 C60 104 56 101 56 96 C56 90 62 88 64 80 Z" fill="#fff7c8"/>''', lg('o', '#ff9a3a', '#e0301e') + lg('y', '#fff08a', '#ffa21e'))

G['anvil'] = svg(f'''<path d="M14 40 H96 C108 40 114 46 114 52 C106 54 98 56 90 62 C84 70 86 80 92 90 H100 V104 H28 V90 H36 C42 80 42 70 36 62 C30 54 20 54 14 50 Z" fill="url(#a)" {st(5)}/>
<path d="M22 44 H96" stroke="#fff" stroke-opacity=".55" stroke-width="4" stroke-linecap="round"/><rect x="24" y="104" width="80" height="10" rx="4" fill="#5b3a1e" {st(4)}/>
<path d="M100 14 l4 10 10 4 -10 4 -4 10 -4 -10 -10 -4 10 -4z" fill="#ffe27a" {st(3)}/><circle cx="80" cy="20" r="3.5" fill="#ffb02e"/><circle cx="116" cy="22" r="3" fill="#ffd24a"/>''', lg('a', '#aab6c6', '#4a5668'))

G['heart'] = svg(f'''<path d="M64 112 C20 80 12 54 28 36 C42 22 58 30 64 44 C70 30 86 22 100 36 C116 54 108 80 64 112 Z" fill="url(#h)" {st(5)}/>
<path d="M30 48 C32 40 40 36 48 40" fill="none" stroke="#fff" stroke-opacity=".6" stroke-width="5" stroke-linecap="round"/>
<path d="M64 52 V84 M48 68 H80" stroke="{O}" stroke-width="15" stroke-linecap="round"/><path d="M64 52 V84 M48 68 H80" stroke="#fff" stroke-width="9" stroke-linecap="round"/>''', lg('h', '#ff8aa0', '#d92a55'))

G['calendar'] = svg(f'''<rect x="18" y="26" width="92" height="86" rx="12" fill="#fffdf2" {st(5)}/><path d="M18 38 a12 12 0 0 1 12 -12 H98 a12 12 0 0 1 12 12 V54 H18 Z" fill="url(#r)" {st(5)}/>
<rect x="36" y="12" width="9" height="26" rx="4" fill="url(#g)" {st(4)}/><rect x="83" y="12" width="9" height="26" rx="4" fill="url(#g)" {st(4)}/>
<path d="M{star_path(64, 84, 22, 9)[1:]}" fill="url(#g)" {st(4)}/>''', lg('r', '#ff7a66', '#c42d2d') + lg('g', '#ffe98a', '#f0a21c')) 

G['tower'] = svg(f'''<path d="M34 112 L40 40 H88 L94 112 Z" fill="url(#t)" {st(5)}/><path d="M28 40 V24 H42 V32 H52 V24 H76 V32 H86 V24 H100 V40 Z" fill="url(#t2)" {st(5)}/>
<path d="M64 112 V88 a10 10 0 0 1 20 0 V112 Z" transform="translate(-10 0)" fill="#5b3a1e" {st(4)}/><rect x="56" y="56" width="16" height="4" fill="{O}"/><rect x="56" y="70" width="16" height="4" fill="{O}"/>
<path d="M64 24 V6" stroke="{O}" stroke-width="5" stroke-linecap="round"/><path d="M64 6 L88 12 L64 20 Z" fill="#e8344a" {st(3)}/>''', lg('t', '#cfd6df', '#7d8a9c') + lg('t2', '#e3e8ef', '#8f9bad'))

G['infinity'] = svg(f'''<path d="M64 64 C50 40 18 40 18 64 C18 88 50 88 64 64 C78 40 110 40 110 64 C110 88 78 88 64 64 Z" fill="none" stroke="{O}" stroke-width="22" stroke-linejoin="round"/>
<path d="M64 64 C50 40 18 40 18 64 C18 88 50 88 64 64 C78 40 110 40 110 64 C110 88 78 88 64 64 Z" fill="none" stroke="url(#g)" stroke-width="13" stroke-linejoin="round"/>''', lg('g', '#ffe98a', '#e8921c', 0, 0, 1, 0))

rays = ''.join(f'<path d="M64 14 V28" stroke="{O}" stroke-width="12" stroke-linecap="round" transform="rotate({a} 64 64)"/>' for a in range(0, 360, 45)) + ''.join(f'<path d="M64 14 V28" stroke="#ffd24a" stroke-width="6" stroke-linecap="round" transform="rotate({a} 64 64)"/>' for a in range(0, 360, 45))
G['sun'] = svg(rays + f'<circle cx="64" cy="64" r="26" fill="url(#g)" {st(5)}/><circle cx="56" cy="56" r="8" fill="#fff" opacity=".5"/>', lg('g', '#fff08a', '#ffa21e'))

G['island'] = svg(f'''<path d="M10 92 C30 80 98 80 118 92 C98 112 30 112 10 92 Z" fill="url(#w)" {st(5)}/>
<path d="M22 90 C34 66 94 66 106 90 C90 98 38 98 22 90 Z" fill="url(#s)" {st(5)}/>
<path d="M64 80 C62 62 66 46 70 32" fill="none" stroke="{O}" stroke-width="12" stroke-linecap="round"/><path d="M64 80 C62 62 66 46 70 32" fill="none" stroke="#a8693a" stroke-width="6" stroke-linecap="round"/>
<path d="M70 32 C54 22 40 28 34 40 C46 32 58 34 70 32 Z M70 32 C84 20 100 24 106 36 C94 30 82 32 70 32 Z M70 32 C62 18 66 8 74 6 C74 16 72 24 70 32 Z" fill="#3fbf5a" {st(3)}/>
<path d="M22 100 q8 -6 16 0 t16 0" fill="none" stroke="#fff" stroke-opacity=".7" stroke-width="4" stroke-linecap="round"/>''', lg('w', '#4fc3f0', '#1e78c2') + lg('s', '#ffe9a6', '#e0b45a'))

G['check'] = svg(f'<circle cx="64" cy="64" r="54" fill="#35b25c" {st(6)}/><path d="M36 66 L56 86 L94 42" fill="none" stroke="#fff" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>')

for name, body in G.items():
    p = os.path.join(OUT, name + '.svg')
    open(p, 'w').write(body)
    subprocess.run(['rsvg-convert', '-w', '128', '-h', '128', p, '-o', os.path.join(OUT, name + '.png')], check=True)
    os.remove(p)
print('ok', len(G))
