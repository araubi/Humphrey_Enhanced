# Prueba 2 (22-11-2026): reduccion a 16x16 que guarda los detalles (ojos, bocas, lineas interiores).
# Cada pixel de salida mira la zona que cubre en el original, por superficie: transparente si pasa de la
# mitad; si no, negro cuando el negro INTERIOR (el que no toca lo transparente: detalle, no contorno)
# cubre al menos UMBRAL, y si no blanco. El contorno exterior se rehace despues (1 px). Codigo propio.
import os, glob, sys
from PIL import Image
UMBRAL = float(sys.argv[1]) if len(sys.argv) > 1 else 0.3
M, N, B = (255, 0, 255), (0, 0, 0), (255, 255, 255)
os.makedirs('gfx/imagenes/p16/det', exist_ok=True)
for f in sorted(glob.glob('gfx/imagenes/p16/rec/*.png')):
    im = Image.open(f).convert('RGB'); w, h = im.size; px = im.load()
    cat = [[0] * w for _ in range(h)]          # 0 T, 1 blanco, 2 detalle negro, 3 contorno negro
    for y in range(h):
        for x in range(w):
            p = px[x, y]
            if p == M: c = 0
            elif p == B: c = 1
            else:
                borde = any(not (0 <= x + dx < w and 0 <= y + dy < h) or px[x + dx, y + dy] == M
                            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                c = 3 if borde else 2
            cat[y][x] = c
    s = min(16 / w, 16 / h, 1); W, H = max(1, round(w * s)), max(1, round(h * s))
    sx, sy = w / W, h / H
    red = Image.new('RGB', (W, H), M); rp = red.load()
    for Y in range(H):
        for X in range(W):
            cov = [0.0] * 4
            y0, y1, x0, x1 = Y * sy, (Y + 1) * sy, X * sx, (X + 1) * sx
            for yy in range(int(y0), min(h, int(y1 + 0.999))):
                fy = min(y1, yy + 1) - max(y0, yy)
                for xx in range(int(x0), min(w, int(x1 + 0.999))):
                    fx = min(x1, xx + 1) - max(x0, xx)
                    if fx > 0 and fy > 0: cov[cat[yy][xx]] += fx * fy
            tot = sum(cov)
            if cov[0] + cov[3] * 0.5 > tot * 0.5: continue
            rp[X, Y] = N if cov[2] >= tot * UMBRAL else B
    out = Image.new('RGB', (18, 18), M)
    out.paste(red, (1 + (16 - W) // 2, 1 + (16 - H)))
    op = out.load()
    marca = [(x, y) for y in range(18) for x in range(18) if op[x, y] == M and any(
        0 <= x + dx < 18 and 0 <= y + dy < 18 and op[x + dx, y + dy] == B for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for x, y in marca: op[x, y] = N
    out.save('gfx/imagenes/p16/det/' + os.path.basename(f))
