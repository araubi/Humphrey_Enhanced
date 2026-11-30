# mapas3.py: los 40 niveles de Humphrey (Zigurat 1988) en las tres versiones: original (MSX1, colores TMS9918),
# MSX2 girada (casillas rehechas de girado/trabajo/baldosas.npz, girada 90 grados) y MSX2+ (mapas.py).
# Decorado de cada fase al empezar (trabajo/fases/fNN.ram). Sin figuras. Parte que ensena el juego (16..1471).
# Uso: python herramientas/mapas3.py carpeta_salida   (araubi con Claude, 30-11-2026)
import os, sys, json, numpy as np
from PIL import Image
B = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, os.path.join(B, 'herramientas'))
from fases import ram, mapa, color, celdas, patron, PAL1
from bloques import msx1, colorea
GI = os.path.join(B, '..', 'girado')
pal = {int(k): tuple(v) for k, v in json.load(open(os.path.join(GI, 'trabajo', 'paleta.json'))).items()}
RGB2 = np.array([tuple(int(round(c * 255 / 7)) for c in pal.get(k, (0, 0, 0))) for k in range(16)], np.uint8)
RGB1 = np.array(PAL1, np.uint8)
z = np.load(os.path.join(GI, 'trabajo', 'baldosas.npz'))
GT = {(bytes(p), int(c)): z['img'][i] for i, (p, c) in enumerate(zip(z['pat'], z['col']))}
out = sys.argv[1]
for v in ('original', 'msx2', 'msx2plus'): os.makedirs(os.path.join(out, v), exist_ok=True)
falta = 0
for n in range(40):
    d = ram(n); m = mapa(d)
    o = np.zeros((7 * 24, 64 * 24), np.uint8); p = np.zeros_like(o); g = np.zeros((64 * 24, 7 * 24), np.uint8)
    for r in range(7):
        for c in range(64):
            t = int(m[r, c])
            if t & 0x40 and (t & 0x3F) < 0x0B: t &= 0xBF
            cs, col = celdas(d, t), color(d, t)
            L = msx1(d, cs, col)
            o[r*24:r*24+24, c*24:c*24+24] = L
            C = colorea(L); p[r*24:r*24+24, c*24:c*24+24] = C
            k = (b''.join(bytes(patron(d, i)) for i in cs), col)
            if k in GT: T = GT[k]
            else: T = np.rot90(C, k=-1); falta += 1
            g[c*24:c*24+24, (6-r)*24:(6-r)*24+24] = T
    def guarda(a, pal, v):
        im = Image.fromarray(pal[a]); im.resize((im.width*2, im.height*2), Image.NEAREST).save(os.path.join(out, v, 'nivel_%02d.png' % (n+1)))
    guarda(o[:, 16:1472], RGB1, 'original')
    guarda(p[:, 16:1472], RGB2, 'msx2plus')
    guarda(g[16:1472, :], RGB2, 'msx2')
print('casillas sin dibujo MSX2 (con el de MSX2+):', falta)
