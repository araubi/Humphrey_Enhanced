# mundos.py: el mapa de cada fase en color (como lo pinta la MSX2+), para buscar sitios: trabajo/mundos/fNN.png
import numpy as np, os, sys, json
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fases import *
from bloques import msx1, colorea
R2 = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PJ = {int(k): tuple(v) for k, v in json.load(open(os.path.join(R2, '..', 'girado', 'trabajo', 'paleta.json'))).items()}
LUT = np.zeros((16, 3), np.uint8)
for k, v in PJ.items(): LUT[k] = [int(round(c * 255 / 7)) for c in v]
os.makedirs(os.path.join(R2, 'trabajo', 'mundos'), exist_ok=True)
cache = {}
fs = [int(a) for a in sys.argv[1:]] or range(40)
for n in fs:
    d = ram(n); m = mapa(d)
    img = np.zeros((7 * 24, 64 * 24, 3), np.uint8)
    for y in range(7):
        for x in range(64):
            t = int(m[y, x]); k = (celdas(d, t), color(d, t))
            if k not in cache: cache[k] = colorea(msx1(d, *k))
            img[y * 24:(y + 1) * 24, x * 24:(x + 1) * 24] = LUT[cache[k]]
    Image.fromarray(img).save(os.path.join(R2, 'trabajo', 'mundos', 'f%02d.png' % (n + 1)))
    print(n + 1, end=' ', flush=True)
