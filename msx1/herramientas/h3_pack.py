# Humphrey a tres colores (hoja de Ruben, fuentes/humphrey_3colores.png): reparte cada color de cada cuadro
# en sprites de 16x16 buscando no pasar de 4 sprites por linea (limite del TMS9918). Para cada color prueba
# los 16 desfases verticales de sus bandas de 16 filas; dentro de cada banda, sprites de izquierda a derecha
# solo donde hay pixeles, y cada sprite se pega a sus filas reales. Codigo propio, 24-11-2026.
import sys, itertools
from PIL import Image
im = Image.open('fuentes/humphrey_3colores.png').convert('RGB')
COL = {(58, 162, 65): ('V', 12), (204, 195, 94): ('A', 10), (255, 255, 255): ('B', 15)}
FILAS = [('HL', [24, 32, 32], 24), ('H', [24] * 6, 24), ('HS', [32, 40, 40], 40), ('HP', [24] * 3, 24)]
def bandas(pix, o):
    out = []
    if not pix: return out
    r0 = min(y for x, y in pix) - o; r1 = max(y for x, y in pix)
    y = r0
    while y <= r1:
        b = [p for p in pix if y <= p[1] < y + 16]
        xs = sorted(set(p[0] for p in b))
        while xs:
            x = xs[0]
            mios = [p for p in b if x <= p[0] < x + 16]
            ya, yb = min(p[1] for p in mios), max(p[1] for p in mios)
            out.append((x, ya, yb))          # filas reales; la Y del sprite puede ir de yb-15 a ya
            xs = [v for v in xs if v >= x + 16]
        y += 16
    return out
def coloca(sps, h):
    # elige la Y de cada sprite (entre yb-15 y ya) para molestar lo menos: voraz, los mas altos primero
    lin = {}
    res = []
    for l, x, ya, yb in sorted(sps, key=lambda s: -(s[3] - s[2])):
        mejor = None
        for y in range(yb - 15, ya + 1):
            coste = sum((lin.get(r, 0) + 1) ** 3 for r in range(y, y + 16) if 0 <= r < h)
            if mejor is None or coste < mejor[0]: mejor = (coste, y)
        y = mejor[1]
        for r in range(y, y + 16): lin[r] = lin.get(r, 0) + 1
        res.append((l, x, y))
    return res, [lin.get(r, 0) for r in range(h)]
y0 = 4; total = {}
for n, ws, h in FILAS:
    x0 = 16
    for k, w in enumerate(ws):
        px = {}
        for c, (l, _) in COL.items():
            px[l] = {(x, y) for x in range(w) for y in range(h) if x0 + x < im.size[0] and y0 + y < im.size[1] and im.getpixel((x0 + x, y0 + y)) == c}
        mejor = None
        for ov, oa, ob in itertools.product(range(16), repeat=3):
            sps = [('V',) + s for s in bandas(px['V'], ov)] + [('A',) + s for s in bandas(px['A'], oa)] + [('B',) + s for s in bandas(px['B'], ob)]
            res, lin = coloca(sps, h)
            clave = (sum(1 for v in lin if v > 4), max(lin), len(res))
            if mejor is None or clave < mejor[0]: mejor = (clave, res, lin)
        (mal, mx, ns), res, lin = mejor
        total['%s%d' % (n, k)] = res
        print('%s%d %dx%d: %d sprites, max %d por linea, lineas con mas de 4: %d  %s' % (n, k, w, h, ns, mx, mal, ' '.join('%s(%d,%d)' % s for s in res)))
        x0 += w + 4
    y0 += h + 4
