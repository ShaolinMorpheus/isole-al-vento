"""Mini carattere con i simboli che mancano a Fredoka: ▶ ✓ ⭐  ->  godot-3d/font/simboli.ttf"""
import math, os
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
def g(pts):
    p = TTGlyphPen(None)
    if pts:
        p.moveTo(pts[0]); [p.lineTo(q) for q in pts[1:]]; p.closePath()
    return p.glyph()
star = [(int(480 + r * math.sin(i * math.pi / 5)), int(350 + r * math.cos(i * math.pi / 5))) for i in range(10) for r in [(430, 190)[i % 2]]]
G = {'.notdef': g([]), 'play': g([(90, 0), (90, 700), (680, 350)]), 'check': g([(40, 330), (150, 440), (310, 270), (650, 690), (770, 590), (320, 40)]), 'star': g(star)}
f = FontBuilder(1000, isTTF=True)
f.setupGlyphOrder(list(G)); f.setupCharacterMap({0x25B6: 'play', 0x2713: 'check', 0x2B50: 'star'}); f.setupGlyf(G)
f.setupHorizontalMetrics({'.notdef': (500, 0), 'play': (740, 90), 'check': (810, 40), 'star': (960, 50)})
f.setupHorizontalHeader(ascent=950, descent=-250); f.setupNameTable({'familyName': 'IsoleSimboli', 'styleName': 'Regular'}); f.setupOS2(sTypoAscender=950, sTypoDescender=-250, usWinAscent=950, usWinDescent=250); f.setupPost()
f.save(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../godot-3d/font/simboli.ttf'))
