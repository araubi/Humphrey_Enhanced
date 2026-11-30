# final_cama.py (28-11-2026): pantalla final 2 a partir de la ilustracion de referencia de Ruben (Humphrey durmiendo
# en su cama). suelo_cama.py: cama_ref.png -> 256x212 con el suelo cambiado por la baldosa pintada del juego (en la
# perspectiva del dibujo y con sus luces y sombras) -> gf cuantizar (cama_q2.png, 16 colores). Aqui: la sonrisa y
# el texto del final arriba a la izquierda.
import numpy as np, os, sys
from PIL import Image
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); GI = os.path.join(R, '..', 'girado')
sys.path.insert(0, os.path.join(R, 'herramientas'))
from fases import J
a = np.array(Image.open(os.path.join(GI, 'gf', 'imagenes', 'pant', 'cama_q2.png')).convert('RGB'))
H, W = a.shape[:2]
N = (0, 0, 0)
# --- la sonrisa en lugar de la boca en o
VB, VO, VM = (146, 182, 36), (36, 73, 0), (73, 146, 36)
for y in range(58, 66):
    for x in range(145, 158):
        if tuple(a[y, x]) in {(0, 0, 0), (36, 73, 0), (73, 146, 36), (36, 0, 0), (73, 36, 36)}: a[y, x] = VB
# la sonrisa: un arco (sonrisa.png) girado 45 grados en horario con gf rotar (sonrisa_rot.png, celda 21x21),
# limpiado a trazo de un pixel; el centro de la celda va en (152, 60)
pts = [(6, 2), (6, 3), (6, 4), (6, 5), (7, 6), (7, 7), (7, 8), (8, 9), (9, 10), (10, 11), (11, 12), (12, 12),
       (13, 13), (14, 13), (15, 13), (16, 13), (17, 13)]
for x, y in pts: a[60 - 10 + y, 152 - 10 + x] = N
for x, y in ((5, 1), (18, 12)): a[60 - 10 + y, 152 - 10 + x] = VO
Image.fromarray(a).save(os.path.join(GI, 'gf', 'imagenes', 'pant', 'cama_s5.png'))
Image.fromarray(a).resize((W * 3, H * 3), Image.NEAREST).save(os.path.join(R, '..', 'capturas', 'final_cama_sintexto.png'))
LET = 0x52DA - 0x4000
def letra(ch):
    g = J[LET + 16 * (ord(ch) - 0x41):LET + 16 * (ord(ch) - 0x41) + 16]
    return np.array([[(b >> (7 - x)) & 1 for x in range(8)] for b in g], np.uint8)
# degradados solo con colores de la paleta de la imagen
DEG_VE = [(255, 255, 255), (146, 182, 36), (146, 182, 36), (73, 146, 36), (73, 146, 36), (36, 73, 0)]
DEG_BL = [(255, 255, 255), (255, 255, 255), (219, 219, 219), (219, 219, 219), (146, 146, 182), (109, 146, 182)]
DEG_RO = [(255, 255, 255), (255, 146, 73), (219, 73, 36), (219, 36, 36), (182, 0, 36), (182, 0, 36)]
def texto(s, x0, y0, deg):
    x = x0
    for ch in s:
        if ch != ' ':
            g = letra(ch); ys, xs = np.nonzero(g); y1, y2 = ys.min(), ys.max()
            for dy in (-1, 0, 1, 2):
                for dx in (-1, 0, 1, 2):
                    for y, xx in zip(ys, xs):
                        if 0 <= y0 + y + dy < H and 0 <= x + xx + dx < W: a[y0 + y + dy, x + xx + dx] = N
            for y, xx in zip(ys, xs):
                a[y0 + y, x + xx] = deg[(y - y1) * (len(deg) - 1) // max(1, y2 - y1)]
        x += 9
for i, (s, dg) in enumerate([('ENHORABUENA', DEG_RO), ('HAS CONSEGUIDO', DEG_BL), ('PINTAR TODA', DEG_BL),
                             ('LA CASA', DEG_BL), ('POR FIN PODRAS', DEG_VE), ('DESCANSAR', DEG_VE)]):
    texto(s, 3, 2 + i * 13, dg)
print('colores', len({tuple(p) for p in a.reshape(-1, 3)}))
Image.fromarray(a).save(os.path.join(GI, 'gf', 'imagenes', 'pant', 'final2_s5.png'))
Image.fromarray(a).resize((W * 3, H * 3), Image.NEAREST).save(os.path.join(R, '..', 'capturas', 'final_cama_v1.png'))
