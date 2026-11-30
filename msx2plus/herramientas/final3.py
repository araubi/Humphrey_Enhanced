# final3.py (28-11-2026): pantalla final 2 (idea de Ruben): Humphrey (el de los creditos, girado con gf rotar)
# durmiendo feliz en su cama con gorro de dormir y los pies asomando por debajo de las sabanas; cama con cabecero;
# el suelo pintado como el queria; perspectiva diagonal como la portada (rincon de la habitacion visto desde
# arriba); el texto del final original arriba a la izquierda. Sale girado/gf/imagenes/pant/final2_pre.png
import numpy as np, os, sys, json
from PIL import Image, ImageDraw
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); GI = os.path.join(R, '..', 'girado')
sys.path.insert(0, os.path.join(R, 'herramientas'))
from fases import ram, celdas, color, J
from bloques import msx1, colorea
PJ = {int(k): tuple(v) for k, v in json.load(open(os.path.join(GI, 'trabajo', 'paleta.json'))).items()}
rgb = lambda c: tuple(int(round(v * 255 / 7)) for v in c)
W, H = 256, 212
N = (0, 0, 0)
OX, OY, S = 140, 72, 1.4                           # rincon del fondo en la pantalla y escala
def P(X, Y, Z=0): return (OX + S * (X - Y), OY + S * ((X + Y) / 2 - Z))
im = Image.new('RGB', (W, H)); dr = ImageDraw.Draw(im)
def poli(pts, c, borde=N): dr.polygon([P(*p) for p in pts], fill=c, outline=borde)
a = np.zeros((H, W, 3), np.uint8)

# --- suelo: las baldosas pintadas del juego en diagonal (cada baldosa = 24 x 24 del mundo)
d = ram(0)
pint = colorea(msx1(d, celdas(d, 0x01), color(d, 0x41)))
for sy in range(H):
    for sx in range(W):
        u = (sx - OX) / S; v = 2 * (sy - OY) / S
        X = (u + v) / 2; Y = (v - u) / 2
        if X >= 0 and Y >= 0: a[sy, sx] = rgb(PJ[int(pint[int(Y) % 24, int(X) % 24])])
# --- paredes de ladrillo: la de la derecha (Y = 0) y la de la izquierda (X = 0), mas oscura
LAD, LAD2, JUN = (182, 109, 73), (146, 73, 36), (73, 36, 36)
for sy in range(H):
    for sx in range(W):
        if sx >= OX:                              # pared Y = 0: X = sx - OX, Z = OY + X/2 - sy
            X = (sx - OX) / S; Z = (OY - sy) / S + X / 2
            if Z >= 0:
                fila = int(Z // 6); off = 6 if fila % 2 else 0
                a[sy, sx] = JUN if (Z % 6 < 1 or (X + off) % 12 < 1) else LAD
        else:                                     # pared X = 0: Y = OX - sx, Z = OY + Y/2 - sy
            Y = (OX - sx) / S; Z = (OY - sy) / S + Y / 2
            if Z >= 0:
                fila = int(Z // 6); off = 6 if fila % 2 else 0
                a[sy, sx] = JUN if (Z % 6 < 1 or (Y + off) % 12 < 1) else LAD2
# zocalo
for sy in range(H):
    for sx in range(W):
        if sx >= OX:
            X = (sx - OX) / S; Z = (OY - sy) / S + X / 2
            if 0 <= Z < 4: a[sy, sx] = (73, 36, 0) if Z >= 1 else N
        else:
            Y = (OX - sx) / S; Z = (OY - sy) / S + Y / 2
            if 0 <= Z < 4: a[sy, sx] = (73, 36, 0) if Z >= 1 else N
im = Image.fromarray(a); dr = ImageDraw.Draw(im)

# --- la cama: cabecero contra la pared de la derecha (Y = 0), a lo largo de Y
X0, X1, Y0b, Y1b = 28, 80, 4, 80                   # caja de la cama
ZC = 18                                           # altura del colchon
MAD, MADC, MADO = (182, 109, 36), (219, 146, 73), (109, 73, 36)
# patas
for (x, y) in ((X0, Y1b), (X1, Y1b), (X1, Y0b + 4)):
    poli([(x - 2, y - 2, 0), (x + 2, y - 2, 0), (x + 2, y + 2, 0), (x - 2, y + 2, 0)], MADO)
# cabecero (detras): tabla vertical en Y = 0..4, X0..X1, hasta Z 58, con la parte de arriba curva (escalonada)
poli([(X0 - 2, Y0b, 0), (X1 + 2, Y0b, 0), (X1 + 2, Y0b, 38), (X0 - 2, Y0b, 38)], MAD)
poli([(X0 - 2, Y0b, 38), (X1 + 2, Y0b, 38), (X1 + 2, Y0b - 4, 38), (X0 - 2, Y0b - 4, 38)], MADC)
for k, (xa, xb, z) in enumerate(((X0 + 6, X1 - 6, 43), (X0 + 14, X1 - 14, 47))):
    poli([(xa, Y0b, 38), (xb, Y0b, 38), (xb, Y0b, z), (xa, Y0b, z)], MAD)
    poli([(xa, Y0b, z), (xb, Y0b, z), (xb, Y0b - 4, z), (xa, Y0b - 4, z)], MADC)
# barrotes del cabecero (lineas oscuras)
for x in range(X0 + 6, X1 - 2, 10):
    dr.line([P(x, Y0b, 4), P(x, Y0b, 35)], fill=MADO)
# laterales del armazon
poli([(X0, Y0b, 6), (X0, Y1b, 6), (X0, Y1b, ZC - 4), (X0, Y0b, ZC - 4)], MADO)
poli([(X0, Y1b, 6), (X1, Y1b, 6), (X1, Y1b, ZC - 4), (X0, Y1b, ZC - 4)], MAD)
# colchon (sabana blanca)
SAB, SABS = (255, 255, 255), (182, 182, 219)
poli([(X0, Y0b, ZC - 4), (X0, Y1b, ZC - 4), (X0, Y1b, ZC), (X0, Y0b, ZC)], SABS)
poli([(X0, Y1b, ZC - 4), (X1, Y1b, ZC - 4), (X1, Y1b, ZC), (X0, Y1b, ZC)], SAB)
poli([(X0, Y0b, ZC), (X1, Y0b, ZC), (X1, Y1b, ZC), (X0, Y1b, ZC)], SAB)
# almohada
poli([(X0 + 4, Y0b + 3, ZC), (X1 - 4, Y0b + 3, ZC), (X1 - 4, Y0b + 22, ZC + 2), (X0 + 4, Y0b + 22, ZC + 2)], SAB)
poli([(X0 + 4, Y0b + 3, ZC + 7), (X1 - 4, Y0b + 3, ZC + 7), (X1 - 4, Y0b + 22, ZC + 5), (X0 + 4, Y0b + 22, ZC + 5)], SAB)
poli([(X0 + 4, Y0b + 22, ZC + 2), (X1 - 4, Y0b + 22, ZC + 2), (X1 - 4, Y0b + 22, ZC + 5), (X0 + 4, Y0b + 22, ZC + 5)], SABS)

YM0, YM1 = Y0b + 38, Y1b - 2
ZM = lambda y: ZC + 4 + 6 * np.exp(-((y - 52) / 9) ** 2) + 3 * np.exp(-((y - 68) / 5) ** 2)
# --- Humphrey: la cabeza (1,25x con gf escalar y girada con gf rotar 58 grados) sobre la almohada
cab = Image.open(os.path.join(GI, 'gf', 'imagenes', 'pant', 'hum_cabeza_rot.png')).convert('RGBA')
# el cuello en la imagen derecha (64x84) es (29, 46); gf rotar gira alrededor del centro y deja una celda de 110x110
t = np.radians(58); cx0, cy0 = 40, 52.5            # (hum_cabeza_g: la de 64x84 a 1,25x con gf escalar)
nx, ny = 38 - cx0, 93 - cy0                      # el corte, por debajo de la sonrisa
rx = nx * np.cos(t) - ny * np.sin(t); ry = nx * np.sin(t) + ny * np.cos(t)
cuello_img = (70 + rx, 70 + ry)
cuello_mundo = P((X0 + X1) / 2, YM0 + 4, ZM(YM0) + 1)
ca = np.array(cab); dvx, dvy = -np.sin(t), np.cos(t)
for yy in range(ca.shape[0]):
    for xx in range(ca.shape[1]):
        if (xx - cuello_img[0]) * dvx + (yy - cuello_img[1]) * dvy > 1: ca[yy, xx, 3] = 0
cab = Image.fromarray(ca)
im.paste(cab, (int(round(cuello_mundo[0] - cuello_img[0])), int(round(cuello_mundo[1] - cuello_img[1]))), cab)
dr = ImageDraw.Draw(im)

# --- la manta (colcha de cuadros) desde el cuello hasta casi el final, con el embozo blanco; tapa el cuerpo
pasos = list(range(YM0, YM1 + 1, 2))
for y0, y1 in zip(pasos[:-1], pasos[1:]):
    for x0 in range(X0 - 1, X1 + 1, 6):
        x1 = min(X1 + 1, x0 + 6)
        cuad = ((x0 // 6) + (y0 // 6)) % 2
        c = (73, 109, 219) if cuad else (255, 219, 73)
        poli([(x0, y0, ZM(y0)), (x1, y0, ZM(y0)), (x1, y1, ZM(y1)), (x0, y1, ZM(y1))], c, None)
# caida de la manta por el lado de delante y por los pies
for y0, y1 in zip(pasos[:-1], pasos[1:]):
    c = (36, 73, 146) if ((y0 // 6) % 2) else (182, 146, 36)
    poli([(X1 + 1, y0, ZM(y0)), (X1 + 1, y1, ZM(y1)), (X1 + 1, y1, ZC - 6), (X1 + 1, y0, ZC - 6)], c, None)
for x0 in range(X0 - 1, X1 + 1, 6):
    x1 = min(X1 + 1, x0 + 6)
    c = (182, 146, 36) if ((x0 // 6) % 2) else (36, 73, 146)
    poli([(x0, YM1, ZM(YM1)), (x1, YM1, ZM(YM1)), (x1, YM1, ZC - 6), (x0, YM1, ZC - 6)], c, None)
# contorno de la manta y embozo blanco junto al cuello
dr.line([P(X0 - 1, YM0, ZM(YM0)), P(X1 + 1, YM0, ZM(YM0))], fill=N, width=1)
poli([(X0 - 1, YM0, ZM(YM0)), (X1 + 1, YM0, ZM(YM0)), (X1 + 1, YM0 + 5, ZM(YM0 + 5)), (X0 - 1, YM0 + 5, ZM(YM0 + 5))], SAB)
dr.line([P(X1 + 1, YM0, ZM(YM0))] + [P(X1 + 1, y, ZM(y)) for y in pasos] + [P(X1 + 1, YM1, ZC - 6)], fill=N)
dr.line([P(X1 + 1, YM1, ZC - 6), P(X0 - 1, YM1, ZC - 6)], fill=N)

# --- los pies: un pie de los creditos (hum_pie.png), puesto de pie con gf rotar 80; asoman por el final de la manta
pie = Image.open(os.path.join(GI, 'gf', 'imagenes', 'pant', 'hum_pie_rot.png')).convert('RGBA')
pie = pie.crop(pie.getbbox()); pie = pie.crop((0, 0, pie.width, pie.height - 7))     # lo de abajo, bajo la manta
for k, xm in enumerate(((X0 + X1) / 2 - 8, (X0 + X1) / 2 + 8)):
    pi = pie if k else pie.transpose(Image.FLIP_LEFT_RIGHT)
    pa = np.array(pi)
    for tx in (0.3, 0.5, 0.7):                    # dedos: tres rayitas en la punta
        x = int(pi.width * tx); pa[3:6, x] = (36, 146, 36, 255)
    pi = Image.fromarray(pa)
    bx, by = P(xm, YM1 - 4, ZM(YM1 - 4))
    im.paste(pi, (int(bx - pi.width / 2), int(by - pi.height + 2)), pi)
dr = ImageDraw.Draw(im)
# piecero, delante de los pies (bajo)
poli([(X0 - 2, Y1b + 2, 0), (X1 + 2, Y1b + 2, 0), (X1 + 2, Y1b + 2, ZC + 4), (X0 - 2, Y1b + 2, ZC + 4)], MAD)
poli([(X0 - 2, Y1b + 2, ZC + 4), (X1 + 2, Y1b + 2, ZC + 4), (X1 + 2, Y1b + 5, ZC + 4), (X0 - 2, Y1b + 5, ZC + 4)], MADC)
poli([(X1 + 2, Y1b + 2, 0), (X1 + 2, Y1b + 5, 0), (X1 + 2, Y1b + 5, ZC + 4), (X1 + 2, Y1b + 2, ZC + 4)], MADO)

a = np.array(im)
# --- Zzz saliendo de la cabeza hacia arriba a la derecha
def z(x, y, s, c):
    for i in range(s):
        for xx, yy in ((x + i, y), (x + i, y + s - 1), (x + s - 1 - i, y + i)):
            if 0 <= xx < W and 0 <= yy < H: a[yy, xx] = c
zx, zy = P(X1 - 22, Y0b + 2, ZC + 40)
z(int(zx), int(zy), 7, (255, 255, 255)); z(int(zx) + 10, int(zy) - 13, 9, (219, 219, 255)); z(int(zx) + 22, int(zy) - 28, 11, (182, 182, 255))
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
            for dy, dx in ((1, 1), (1, 0), (0, 1)):
                for y, xx in zip(ys, xs): a[y0 + y + dy, x + xx + dx] = N
            for y, xx in zip(ys, xs):
                a[y0 + y, x + xx] = deg[(y - y1) * (len(deg) - 1) // max(1, y2 - y1)]
                if (y == 0 or not g[y - 1, xx]) and y - y1 < 3: a[y0 + y, x + xx] = (255, 255, 255)
        x += 9
for i, (s, dg) in enumerate([('ENHORABUENA', DEG_AM), ('HAS CONSEGUIDO', DEG_AZ), ('PINTAR TODA', DEG_AZ),
                             ('LA CASA', DEG_AZ), ('POR FIN PODRAS', DEG_VE), ('DESCANSAR', DEG_VE)]):
    texto(s, 4, 1 + i * 14, dg)
Image.fromarray(a).save(os.path.join(GI, 'gf', 'imagenes', 'pant', 'final2_pre.png'))
Image.fromarray(a).resize((W * 3, H * 3), Image.NEAREST).save(os.path.join(R, 'trabajo', 'final2_pre3.png'))
print('colores', len({tuple(p) for p in a.reshape(-1, 3)}))
