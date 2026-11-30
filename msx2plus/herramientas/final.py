# final.py (28-11-2026): pantalla de celebracion al acabar la fase 40 (MSX2 y MSX2+), en el estilo de las
# pantallas de GfxForge. Humphrey con su whisky (de la pantalla de creditos aprobada), el suelo de baldosas ya
# pintadas, el cielo de estrellas de las fases, la barra del menu y el texto del final del original con la
# letra del juego (LETRAS, 52DAh) en degradado. Sale girado/gf/imagenes/pant/final_pre.png (para gf cuantizar).
import numpy as np, os, sys, json
from PIL import Image
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); GI = os.path.join(R, '..', 'girado')
sys.path.insert(0, os.path.join(R, 'herramientas'))
from fases import ram, mapa, celdas, color, J
from bloques import msx1, colorea
PJ = {int(k): tuple(v) for k, v in json.load(open(os.path.join(GI, 'trabajo', 'paleta.json'))).items()}
rgb = lambda c: tuple(int(round(v * 255 / 7)) for v in c)
W, H = 256, 212
img = np.zeros((H, W, 3), np.uint8)
def pega_idx(a, x0, y0, pal, trans=None):
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            v = int(a[y, x])
            if trans is not None and v == trans: continue
            if 0 <= y0 + y < H and 0 <= x0 + x < W: img[y0 + y, x0 + x] = rgb(pal[v])
d = ram(0)
# cielo: las estrellas de las fases (bloque 0Bh)
_neg = lambda t: int((msx1(d, celdas(d, t), color(d, t)) <= 1).sum())
_est = max((t for t in set(int(v) for v in mapa(d).flatten())), key=_neg)    # el bloque mas negro: las estrellas
cielo = colorea(msx1(d, celdas(d, _est), color(d, _est)))
for by in range(0, H, 24):
    for bx in range(0, W, 24): pega_idx(cielo, bx, by, PJ)
# suelo: dos filas de baldosas pintadas (tipo 1 con el color de pintada, 41h)
pint = colorea(msx1(d, celdas(d, 0x01), color(d, 0x41)))
for by in (164, 188):
    for bx in range(-8, W, 24): pega_idx(pint, bx, by, PJ)
# barra de arriba: la del menu (lineas 14-33)
menu = np.array(Image.open(os.path.join(GI, 'gf', 'imagenes', 'pant', 'menu_s5.png')).convert('RGB'))
img[2:22, :] = menu[14:34, :]
# Humphrey de los creditos: la zona conexa no negra que contiene su cara
cred = np.array(Image.open(os.path.join(GI, 'gf', 'imagenes', 'pant', 'cred_s5.png')).convert('RGB')).astype(int)
caja = cred[22:150, 70:190]
neg = (caja.sum(2) < 40)
from collections import deque
fondo = np.zeros(neg.shape, bool); q = deque()
h_, w_ = neg.shape
for y in range(h_):
    for x in (0, w_ - 1):
        if neg[y, x]: fondo[y, x] = True; q.append((y, x))
for x in range(w_):
    for y in (0, h_ - 1):
        if neg[y, x] and not fondo[y, x]: fondo[y, x] = True; q.append((y, x))
while q:
    y, x = q.popleft()
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        ny, nx = y + dy, x + dx
        if 0 <= ny < h_ and 0 <= nx < w_ and not fondo[ny, nx] and neg[ny, nx]:
            fondo[ny, nx] = True; q.append((ny, nx))
# lo que no es fondo es Humphrey; un contorno negro de 1 px alrededor
hum = ~fondo
# solo el trozo grande (fuera restos de los logotipos y del texto de los creditos)
lab = np.zeros(hum.shape, int); n = 0; tam = {}
for y0 in range(h_):
    for x0 in range(w_):
        if hum[y0, x0] and not lab[y0, x0]:
            n += 1; lab[y0, x0] = n; q = deque([(y0, x0)]); c = 0
            while q:
                y, x = q.popleft(); c += 1
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        ny, nx = y + dy, x + dx
                        if 0 <= ny < h_ and 0 <= nx < w_ and hum[ny, nx] and not lab[ny, nx]:
                            lab[ny, nx] = n; q.append((ny, nx))
            tam[n] = c
hum = np.isin(lab, [k for k, v in tam.items() if v >= 40])
cont = np.zeros_like(hum)
for dy in (-1, 0, 1):
    for dx in (-1, 0, 1):
        cont |= np.roll(np.roll(hum, dy, 0), dx, 1)
hx, hy = 4, 168 - h_
for y in range(h_):
    for x in range(w_):
        if hum[y, x]: img[hy + y, hx + x] = caja[y, x]
        elif cont[y, x]: img[hy + y, hx + x] = (0, 0, 0)
# texto del final del original con la letra del juego, en degradado por fila (como los creditos)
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
            ys, xs = np.nonzero(g)
            y1, y2 = ys.min(), ys.max()
            for y, xx in zip(ys, xs):
                t = (y - y1) * (len(deg) - 1) // max(1, y2 - y1)
                for dy, dx, c in ((1, 1, (0, 0, 0)), (0, 0, None)):        # sombra abajo a la derecha
                    if c is None: c = deg[t]
                    img[y0 + y + dy, x + xx + dx] = c
            # brillo blanco en el borde de arriba de cada trazo
            for y, xx in zip(ys, xs):
                if y == 0 or not g[y - 1, xx]:
                    if y - y1 < 3: img[y0 + y, x + xx] = (255, 255, 255)
        x += 9
LINEAS = [('ENHORABUENA', DEG_AM), ('HAS CONSEGUIDO', DEG_AZ), ('PINTAR TODA', DEG_AZ), ('LA CASA', DEG_AZ),
          ('POR FIN PODRAS', DEG_VE), ('DESCANSAR', DEG_VE)]
for i, (s, dg) in enumerate(LINEAS):
    ancho = 9 * len(s)
    texto(s, 128 + (127 - ancho) // 2, 26 + i * 21, dg)
# los enemigos de la fase 1, mirando, sobre el suelo
TODO = np.load(os.path.join(GI, 'trabajo', 'enemigos_todos.npy'))
for k, (t, x) in enumerate(((25, 150), (2, 184), (27, 220))):
    f = TODO[t, 0]
    if t == 27: f = np.rot90(f, k=1)
    pega_idx(f, x, 141, PJ, trans=0)
Image.fromarray(img).save(os.path.join(GI, 'gf', 'imagenes', 'pant', 'final_pre.png'))
Image.fromarray(img).resize((W * 3, H * 3), Image.NEAREST).save(os.path.join(R, 'trabajo', 'final_pre3.png'))
print('colores', len({tuple(p) for p in img.reshape(-1, 3)}))
