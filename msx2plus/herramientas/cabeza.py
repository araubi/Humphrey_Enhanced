# cabeza.py (28-11-2026): Humphrey de los creditos (el del whisky) dormido, para la pantalla final 2.
# Del dibujo aprobado (cred_s5.png, x 100-140, y 50-108) se toman el cuerpo verde con su sombra y el contorno
# de los ojos; los ojos se cierran (parpado verde con sombra y raya de pestanas), la boca pasa a una sonrisa
# cerrada y se le pone un gorro de dormir de rayas con borla. Sale girado/gf/imagenes/pant/hum_cabeza.png
# (fondo transparente), derecho, para girarlo con gf rotar. Los pies: hum_pies.png.
import numpy as np, os
from PIL import Image
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); GI = os.path.join(R, '..', 'girado')
cr = np.array(Image.open(os.path.join(GI, 'gf', 'imagenes', 'pant', 'cred_s5.png')).convert('RGB')).astype(int)
VC, VO, B, N = (146, 255, 109), (73, 146, 36), (255, 255, 255), (0, 0, 0)
ROJ, ROJ2 = (219, 36, 36), (146, 0, 0)
X0, Y0, W, H = 92, 30, 64, 84               # ventana de los creditos (x 92-155, y 30-113)
g = np.zeros((H, W, 4), np.uint8)
def pon(x, y, c):
    if 0 <= x < W and 0 <= y < H: g[y, x, :3] = c; g[y, x, 3] = 255
def es(x, y, c): return (cr[Y0 + y, X0 + x] == c).all()
# 1. cuerpo: verde claro y oscuro de las filas 76-104
for y in range(76 - Y0, 106 - Y0):
    for x in range(105 - X0, 138 - X0):
        if es(x, y, VC) or es(x, y, VO): pon(x, y, cr[Y0 + y, X0 + x])
# rellena los huecos del cuerpo (la boca vieja) con verde, entre los bordes verdes de cada fila
for y in range(76 - Y0, 106 - Y0):
    xs = [x for x in range(W) if g[y, x, 3]]
    if xs:
        for x in range(xs[0], xs[-1] + 1):
            if not g[y, x, 3]: pon(x, y, VC)
# cierre de abajo (el cuello entra en la manta): recto
# 2. ojos: la silueta de los ojos de los creditos (blanco, sus lineas de dentro y las pupilas), cerrados
ojo = np.zeros((H, W), bool)
for y in range(52 - Y0, 75 - Y0):
    xs = [x for x in range(W) if es(x, y, B) or es(x, y, (109, 146, 219))]
    if xs:
        for x in range(xs[0], xs[-1] + 1): ojo[y, x] = True
for y in range(H):
    for x in range(W):
        if ojo[y, x]:
            pon(x, y, VC if y < 72 - Y0 else VO)
# la raya que separa los dos ojos y su contorno, en negro
for y in range(52 - Y0, 75 - Y0):          # la separacion de los dos ojos
    if ojo[y, 122 - X0]: pon(122 - X0, y, N)
m = g[:, :, 3] > 0
e = np.zeros_like(m)
for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)): e |= np.roll(np.roll(m, dy, 0), dx, 1)
for y, x in zip(*np.nonzero(e & ~m)): pon(x, y, N)
# pestanas: una curva hacia abajo en cada ojo (dormido y contento)
for cx, rx in ((117 - X0, 4.5), (130 - X0, 5)):
    for t in np.linspace(0.1, np.pi - 0.1, 50):
        pon(int(round(cx + rx * np.cos(t))), int(round(64 - Y0 + 3 * np.sin(t))), N)
    pon(int(cx - rx), 63 - Y0, N); pon(int(cx + rx), 63 - Y0, N)
# 3. sonrisa cerrada a la altura de la boca vieja
for t in np.linspace(0.25, np.pi - 0.25, 60):
    x = int(round(120 - X0 + 8 * np.cos(t))); y = int(round(94 - Y0 + 4 * np.sin(t)))
    pon(x, y, N); pon(x, y + 1, VO)
pon(111 - X0, 94 - Y0, N); pon(129 - X0, 94 - Y0, N)
# 4. gorro de dormir sobre los ojos: banda blanca, cono de rayas rojas que cae a la derecha y borla
gor = np.zeros((H, W), bool)
for y in range(40 - Y0, 58 - Y0):
    for x in range(108 - X0, 140 - X0):
        cx, top = 124 - X0, 40 - Y0
        if (y - top) * 1.2 >= abs(x - cx) * 0.7 - 2 and y < 58 - Y0: gor[y, x] = True
for k in range(26):                         # la punta: sale arriba y cae por la derecha
    t = k / 25
    cx = 124 - X0 + 22 * t; cy = 40 - Y0 + 4 - 6 * np.sin(np.pi * t * 0.6) + 26 * t * t; r = 5 * (1 - 0.8 * t) + 1
    for y in range(int(cy - r), int(cy + r) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r * r and 0 <= y < H and 0 <= x < W: gor[y, x] = True
for y, x in zip(*np.nonzero(gor)):
    raya = ((x - y) // 3) % 2 == 0
    pon(x, y, B if raya else (ROJ2 if x > 130 - X0 else ROJ))
for x in range(107 - X0, 141 - X0):        # ribete blanco abajo
    for y in (56 - Y0, 57 - Y0):
        if gor[y, x] or 108 - X0 <= x <= 139 - X0: pon(x, y, B)
m = g[:, :, 3] > 0
e = np.zeros_like(m)
for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)): e |= np.roll(np.roll(m, dy, 0), dx, 1)
for y, x in zip(*np.nonzero(e & ~m)): pon(x, y, N)
bx, by = 146 - X0, 70 - Y0                 # borla
for y in range(by - 4, by + 5):
    for x in range(bx - 4, bx + 5):
        d = (x - bx) ** 2 + (y - by) ** 2
        if d <= 10: pon(x, y, B)
        elif d <= 18: pon(x, y, N)
Image.fromarray(g).save(os.path.join(GI, 'gf', 'imagenes', 'pant', 'hum_cabeza.png'))
Image.fromarray(g).resize((W * 8, H * 8), Image.NEAREST).save(os.path.join(R, 'trabajo', 'hum_cabeza6.png'))
# pies (de los creditos: el derecho, x 112-146, y 130-147, y el izquierdo, x 96-111, y 122-139)
p = np.zeros((26, 52, 4), np.uint8)
for y in range(122, 148):
    for x in range(96, 148):
        c = cr[y, x]
        if (c == VC).all() or (c == VO).all(): p[y - 122, x - 96, :3] = c; p[y - 122, x - 96, 3] = 255
m = p[:, :, 3] > 0
e = np.zeros_like(m)
for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)): e |= np.roll(np.roll(m, dy, 0), dx, 1)
p[e & ~m] = (0, 0, 0, 255)
Image.fromarray(p).save(os.path.join(GI, 'gf', 'imagenes', 'pant', 'hum_pies.png'))
print('ok')
