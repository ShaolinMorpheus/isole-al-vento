"""Dai render in /tmp alle icone del gioco: ritaglio, 192 px, webp."""
import glob, os
from PIL import Image
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../godot-3d/art/premi"); os.makedirs(out, exist_ok=True)
for p in sorted(glob.glob("/tmp/ico_*.png")):
    Image.open(p).resize((192, 192), Image.LANCZOS).save(os.path.join(out, os.path.basename(p)[4:-4] + ".webp"), quality=90, method=6)
