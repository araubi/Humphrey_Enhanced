# Prueba: personajes a 16x16 con GfxForge (de VC-Anvil; gf escalar --metodo moda). Para cada figura de
# gfx/imagenes/p16/orig: recorta a lo ocupado, reduce con moda hasta que quepa en 16x16 y rehace el
# contorno negro de 1 px alrededor del blanco (asi el blanco = un sprite de 16x16 y la silueta, 18x18
# como mucho). Deja gfx/imagenes/p16/red/*.png y una hoja antes/despues. Codigo propio, 22-11-2026.
import os, glob, subprocess
from PIL import Image
GF = os.path.abspath('../gfxforge/repo/dist-cli/gfxforge.mjs')
R = os.path.abspath('gfx')
M, N, B = (255, 0, 255), (0, 0, 0), (255, 255, 255)
SALTA = ('fija0A', 'fija0C', 'fija0D', 'fija0F', 'fija24', 'fija25', 'fija26', 'fija28', 'enemigo17')
os.makedirs('gfx/imagenes/p16/rec', exist_ok=True); os.makedirs('gfx/imagenes/p16/red', exist_ok=True)
pares = []
for f in sorted(glob.glob('gfx/imagenes/p16/orig/*.png')):
    n = os.path.basename(f)
    if n.startswith(SALTA): continue
    im = Image.open(f).convert('RGB')
    xs = [x for x in range(im.size[0]) for y in range(im.size[1]) if im.getpixel((x, y)) != M]
    ys = [y for x in range(im.size[0]) for y in range(im.size[1]) if im.getpixel((x, y)) != M]
    box = (min(xs), min(ys), max(xs) + 1, max(ys) + 1)
    rec = im.crop(box); w, h = rec.size
    rec.save('gfx/imagenes/p16/rec/' + n)
    s = min(16 / w, 16 / h, 1)
    W, H = max(1, round(w * s)), max(1, round(h * s))
    subprocess.run(['node', GF, 'escalar', 'imagenes/p16/rec/' + n, '--a', '%dx%d' % (W, H), '--metodo', 'moda',
                    '--guardar', 'imagenes/p16/red/' + n], cwd=R, env=dict(os.environ, GF_ROOT=R, GF_CLI='1', GF_REPO=os.path.abspath('../gfxforge/repo')), check=True,
                   capture_output=True)
    red = Image.open('gfx/imagenes/p16/red/' + n).convert('RGB')
    red = red.point(lambda v: 255 if v > 127 else 0)            # vuelve a los 3 colores
    # el blanco no puede tocar lo transparente: contorno negro de 1 px (lienzo 18x18 centrado)
    out = Image.new('RGB', (18, 18), M)
    ox, oy = 1 + (16 - W) // 2, 1 + (16 - H)
    out.paste(red, (ox, oy))
    px = out.load()
    for y in range(18):
        for x in range(18):
            if px[x, y] != M: continue
            if any(0 <= x + dx < 18 and 0 <= y + dy < 18 and px[x + dx, y + dy] == B
                   for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px[x, y] = (1, 1, 1)
    for y in range(18):
        for x in range(18):
            if px[x, y] == (1, 1, 1): px[x, y] = N
    out.save('gfx/imagenes/p16/red/' + n)
    pares.append((n, im, out))
print(len(pares))
# hoja: original (tal cual, abajo alineado) y reducida, a x3, en filas de 6 parejas
Z, CW, CH = 3, 40 + 6 + 18 + 14, 44
cols = 6
filas = (len(pares) + cols - 1) // cols
hoja = Image.new('RGB', (cols * CW * Z, filas * CH * Z), (110, 110, 110))
for i, (n, a, r) in enumerate(pares):
    x0, y0 = (i % cols) * CW, (i // cols) * CH
    a2 = a.copy(); r2 = r.copy()
    hoja.paste(a2.resize((a.size[0] * Z, a.size[1] * Z), Image.NEAREST), ((x0 + 2) * Z, (y0 + 2 + 40 - a.size[1]) * Z))
    hoja.paste(r2.resize((18 * Z, 18 * Z), Image.NEAREST), ((x0 + 2 + 40 + 4) * Z, (y0 + 2 + 40 - 18) * Z))
hoja.save('trabajo/p16_hoja.png')
