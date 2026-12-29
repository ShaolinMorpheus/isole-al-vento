"""Dai render in /tmp alle icone del gioco: ritaglio e webp.
Uso: python3 pubblica_icone.py [prefisso cartella lato]   (senza niente: ico_ premi 192)"""
import glob, os, sys
from PIL import Image
pre, dest, px = (sys.argv[1:] + ["ico_", "premi", "192"][len(sys.argv) - 1:])[:3]
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../godot-3d/art", dest); os.makedirs(out, exist_ok=True)
for p in sorted(glob.glob("/tmp/%s*.png" % pre)):
    Image.open(p).resize((int(px), int(px)), Image.LANCZOS).save(os.path.join(out, os.path.basename(p)[len(pre):-4] + ".webp"), quality=90, method=6)
