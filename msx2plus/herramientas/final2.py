# final2.py (28-11-2026): pantalla final 2 (idea de Ruben): Humphrey durmiendo feliz en su cama, con gorro de
# dormir y los pies asomando por debajo de las sabanas; cama con cabecero; el suelo pintado como el queria; el
# texto del final original arriba a la izquierda. Dibujo propio a mano (primitivas), para pasar por GfxForge.
# Sale girado/gf/imagenes/pant/final2_pre.png
import numpy as np, os, sys, json
from PIL import Image
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); GI = os.path.join(R, '..', 'girado')
sys.path.insert(0, os.path.join(R, 'herramientas'))
from fases import ram, celdas, color, J
from bloques import msx1, colorea
PJ = {int(k): tuple(v) for k, v in json.load(open(os.path.join(GI, 'trabajo', 'paleta.json'))).items()}
rgb = lambda c: tuple(int(round(v * 255 / 7)) for v in c)
W, H = 256, 212
img = np.zeros((H, W, 3), np.uint8)
N = (0, 0, 0)
def px(x, y, c):
    if 0 <= x < W and 0 <= y < H: img[y, x] = c
def rect(x0, y0, x1, y1, c):
    img[max(0, y0):min(H, y1 + 1), max(0, x0):min(W, x1 + 1)] = c
def elipse(cx, cy, rx, ry, c, borde=None):
    for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            if d <= 1: px(x, y, c)
    if borde is not None:
        for y in range(int(cy - ry) - 2, int(cy + ry) + 3):
            for x in range(int(cx - rx) - 2, int(cx + rx) + 3):
                d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
                d2 = ((x - cx) / (rx + 1)) ** 2 + ((y - cy) / (ry + 1)) ** 2
                if d > 1 and d2 <= 1: px(x, y, borde)
def arco(cx, cy, rx, ry, a0, a1, c, grueso=1):
    for k in range(400):
        a = a0 + (a1 - a0) * k / 399
        x = cx + rx * np.cos(a); y = cy + ry * np.sin(a)
        for g in range(grueso): px(int(round(x)), int(round(y)) + g, c)
def borde(mascara, c):
    m = mascara
    e = np.zeros_like(m)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        e |= np.roll(np.roll(m, dy, 0), dx, 1)
    img[e & ~m] = c

# --- la habitacion: pared azul oscura con rayas suaves y un zocalo
PARED, PARED2 = (36, 36, 109), (36, 36, 73)
rect(0, 0, W - 1, 163, PARED)
for x in range(0, W, 16): rect(x, 0, x + 1, 163, PARED2)
rect(0, 156, W - 1, 163, (73, 36, 0)); rect(0, 156, W - 1, 156, (146, 73, 36))
# ventana con luna y estrellas (arriba a la derecha)
rect(176, 12, 244, 70, (146, 73, 36)); rect(180, 16, 240, 66, (0, 0, 36))
for sx, sy in ((188, 24), (226, 52), (200, 58), (232, 22), (214, 30)): px(sx, sy, (219, 219, 255))
elipse(220, 36, 9, 9, (255, 255, 146)); elipse(225, 33, 8, 8, (0, 0, 36))
rect(209, 16, 211, 66, (146, 73, 36)); rect(180, 40, 240, 42, (146, 73, 36))
# --- suelo: dos filas de baldosas pintadas (las del juego)
d = ram(0)
pint = colorea(msx1(d, celdas(d, 0x01), color(d, 0x41)))
for by in (164, 188):
    for bx in range(-8, W, 24):
        for y in range(24):
            for x in range(24):
                px(bx + x, by + y, rgb(PJ[int(pint[y, x])]))
# --- la cama: cabecero a la izquierda, piecero a la derecha, patas, colchon, sabana y manta
MAD, MAD2, MAD3 = (182, 109, 36), (146, 73, 36), (219, 146, 73)
# cabecero (curvo arriba) y piecero
rect(96, 96, 110, 170, MAD); elipse(103, 96, 7, 8, MAD)
rect(96, 96, 97, 170, MAD3); rect(109, 96, 110, 170, MAD2)
rect(234, 126, 244, 170, MAD); elipse(239, 126, 5, 5, MAD)
rect(234, 126, 235, 170, MAD3); rect(243, 126, 244, 170, MAD2)
# travesano y patas
rect(110, 150, 234, 158, MAD2); rect(110, 150, 234, 151, MAD3)
rect(100, 170, 106, 176, MAD2); rect(236, 170, 242, 176, MAD2)
m = np.zeros((H, W), bool)
m[88:177, 95:112] = True; m[120:177, 233:246] = True
# colchon y sabana blanca
rect(110, 132, 234, 150, (219, 219, 255)); rect(110, 148, 234, 150, (182, 182, 219))
# almohada
elipse(128, 124, 16, 8, (255, 255, 255), N); arco(128, 128, 12, 3, 0.2, 2.9, (182, 182, 219))
# --- Humphrey: cabeza verde sobre la almohada, ojos cerrados y sonrisa, gorro de dormir
V1, V2, V3 = (146, 255, 73), (73, 219, 36), (36, 146, 36)
elipse(134, 110, 16, 14, V2, N)
elipse(131, 106, 12, 10, V1)
# ojos cerrados (arcos hacia abajo: feliz) con pestanas
arco(127, 106, 4, 3, 0.1, 3.0, N); arco(140, 106, 4, 3, 0.1, 3.0, N)
# sonrisa y mejillas
arco(134, 113, 7, 5, 0.3, 2.8, N, 2)
elipse(124, 113, 2, 1.5, (255, 146, 146)); elipse(145, 113, 2, 1.5, (255, 146, 146))
# gorro de dormir: rojo con rayas blancas, cae hacia la izquierda, borla blanca
gor = np.zeros((H, W), bool)
for y in range(84, 100):
    t = (y - 84) / 15
    xa = int(116 + 10 * t); xb = int(150 - 2 * t)
    gor[y, xa:xb] = True
for y in range(84, 92):
    t = (92 - y) / 8
    xa = int(116 - 6 * t); xb = int(126 - 6 * t)
    gor[y, max(0, xa):xb] = True
img[gor] = (219, 36, 36)
for k, y in enumerate(range(84, 100, 4)): img[y:y + 2][gor[y:y + 2]] = (255, 255, 255)
rect(118, 96, 152, 99, (255, 255, 255)); borde(gor, N)
elipse(108, 86, 4, 4, (255, 255, 255), N)
# manta: tapa el cuerpo (bulto de la barriga y las piernas); colcha de cuadros azul y amarilla, embozo blanco
man = np.zeros((H, W), bool); tope = {}
for x in range(142, 228):
    top = 128 - 13 * np.exp(-((x - 178) / 20) ** 2) - 4 * np.exp(-((x - 210) / 10) ** 2)
    tope[x] = int(round(top)); man[tope[x]:150, x] = True
for y in range(H):
    for x in range(W):
        if man[y, x]:
            c = (73, 109, 219) if ((x // 6 + y // 6) % 2) else (255, 219, 73)
            if y > 146: c = (36, 73, 146) if c[0] == 73 else (182, 146, 36)
            img[y, x] = c
for x in range(142, 228):                      # embozo: la sabana doblada sobre la manta
    for k in range(3): px(x, tope[x] + k, (255, 255, 255) if k < 2 else (182, 182, 219))
borde(man, N)
# --- los pies, asomando por debajo de la manta al final de la cama (sobre el piecero)
elipse(224, 118, 6, 9, V2, N); elipse(223, 115, 4, 6, V1)
elipse(233, 121, 6, 8, V2, N); elipse(232, 118, 4, 5, V1)
# dedos
for fx, fy in ((221, 110), (225, 109), (230, 113), (234, 112)): elipse(fx, fy, 1.5, 1.5, V1, N)
# --- Zzz
def z(x, y, s, c):
    for i in range(s): px(x + i, y, c); px(x + i, y + s - 1, c); px(x + s - 1 - i, y + i, c)
z(150, 80, 6, (255, 255, 255)); z(160, 70, 8, (219, 219, 255)); z(172, 58, 10, (182, 182, 219))
# --- texto del final, arriba a la izquierda (letra del juego, degradado, sombra y brillo)
LET = 0x52DA - 0x4000
def letra(ch):
    if ch == ' ': return None
    g = J[LET + 16 * (ord(ch) - 0x41):LET + 16 * (ord(ch) - 0x41) + 16]
    return np.array([[(b >> (7 - x)) & 1 for x in range(8)] for b in g], np.uint8)
DEG_AM = [(255, 255, 182), (255, 255, 73), (255, 219, 73), (255, 182, 36), (255, 146, 36), (219, 109, 36), (219, 73, 36), (182, 36, 36)]
DEG_AZ = [(255, 255, 255), (182, 255, 255), (146, 219, 255), (109, 182, 255), (73, 146, 255), (73, 109, 219), (36, 73, 182), (36, 73, 146)]
DEG_VE = [(219, 255, 182), (182, 255, 109), (146, 255, 73), (109, 219, 36), (73, 182, 36), (36, 146, 36), (36, 109, 36), (0, 73, 0)]
def texto(s, x0, y0, deg):
    x = x0
    for ch in s.upper():
        g = letra(ch)
        if g is not None:
            ys, xs = np.nonzero(g); y1, y2 = ys.min(), ys.max()
            for y, xx in zip(ys, xs): px(x + xx + 1, y0 + y + 1, N)
            for y, xx in zip(ys, xs):
                px(x + xx, y0 + y, deg[(y - y1) * (len(deg) - 1) // max(1, y2 - y1)])
                if (y == 0 or not g[y - 1, xx]) and y - y1 < 3: px(x + xx, y0 + y, (255, 255, 255))
        x += 9
for i, (s, dg) in enumerate([('ENHORABUENA', DEG_AM), ('HAS CONSEGUIDO', DEG_AZ), ('PINTAR TODA', DEG_AZ),
                             ('LA CASA', DEG_AZ), ('POR FIN PODRAS', DEG_VE), ('DESCANSAR', DEG_VE)]):
    texto(s, 6, 2 + i * 15, dg)
Image.fromarray(img).save(os.path.join(GI, 'gf', 'imagenes', 'pant', 'final2_pre.png'))
Image.fromarray(img).resize((W * 3, H * 3), Image.NEAREST).save(os.path.join(R, 'trabajo', 'final2_pre3.png'))
print('colores', len({tuple(p) for p in img.reshape(-1, 3)}))
