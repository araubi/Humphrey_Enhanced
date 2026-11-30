# mapas.py: los 40 niveles de Humphrey (Zigurat 1988) con los graficos de la version MSX2+ (araubi con Claude).
# Decorado de cada fase al empezar (volcados trabajo/fases/fNN.ram), bloques como build2.py (msx1 + colorea) y la
# paleta del juego (girado/trabajo/paleta.json). Sin figuras. Solo la parte que ensena el juego (X 16..1471).
# Uso: python herramientas/mapas.py [carpeta_salida]
import os, sys, json, numpy as np
from PIL import Image
B = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, os.path.join(B, 'herramientas'))
from fases import ram, mapa, color, celdas
from bloques import msx1, colorea
GI = os.path.join(B, '..', 'girado')
pal = {int(k): tuple(v) for k, v in json.load(open(os.path.join(GI, 'trabajo', 'paleta.json'))).items()}
RGB = np.array([tuple(int(round(c * 255 / 7)) for c in pal.get(k, (0, 0, 0))) for k in range(16)], np.uint8)
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(B, 'mapas')
os.makedirs(out, exist_ok=True)
for n in range(40):
    d = ram(n); m = mapa(d); cache = {}
    img = np.zeros((7 * 24, 64 * 24), np.uint8)
    for r in range(7):
        for c in range(64):
            t = int(m[r, c])
            if t & 0x40 and (t & 0x3F) < 0x0B: t &= 0xBF          # (la casilla de salida, sin pintar)
            k = (celdas(d, t), color(d, t))
            if k not in cache: cache[k] = colorea(msx1(d, k[0], k[1]))
            img[r * 24:(r + 1) * 24, c * 24:(c + 1) * 24] = cache[k]
    im = Image.fromarray(RGB[img[:, 16:1472]])
    im.resize((im.width * 2, im.height * 2), Image.NEAREST).save(os.path.join(out, 'nivel_%02d.png' % (n + 1)))
    print('nivel', n + 1)
