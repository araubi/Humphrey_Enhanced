# Humphrey a tres colores (v1.18, 24-11-2026; hoja de Ruben fuentes/humphrey_3colores.png, mismo formato que
# hoja_personajes_1x1.png: filas HL, H, HS, HP). Para cada cuadro:
#  - busca su grafico en la imagen del juego comparando la silueta (lo que no es gris 70 = mascara 0);
#  - reparte cada color en sprites de 16x16 sin pasar, si se puede, de 4 por linea (limite del TMS9918):
#    prueba los 16 desfases verticales de las bandas de cada color y deja cada sprite a la altura que
#    menos molesta;
#  - escribe fuentes/h3_mascaras.asm (grafico del juego: mascara de la hoja, dibujo a 0: en las casillas
#    queda la silueta negra) y fuentes/h3_datos.bin (tabla + sprites; va a la RAM de la pagina 0).
# Los cuadros de lado (HL) llevan ademas su version volteada (clave = puntero + 1; las dos copias de 32 px
# cambian de sitio al voltearse: ver CRUCE).
# Formato de h3_datos.bin (cargado en P0_BASE): db cuadros; por cuadro: dw clave, db n, dw lista.
#   lista: n x (dy, dx, color) y a continuacion n x 32 bytes de patron. Codigo propio.
import sys, itertools
from PIL import Image
P0_BASE = 0x0100
im = Image.open('fuentes/humphrey_3colores.png').convert('RGB')
juego = open('fuentes/humphrey.bin', 'rb').read()
COL = [((58, 162, 65), 'V', 12), ((255, 255, 255), 'B', 15), ((204, 195, 94), 'A', 10)]   # orden = prioridad
TR = (70, 70, 70)
FILAS = [('HL', [24, 32, 32], 24), ('H', [24] * 6, 24), ('HS', [32, 40, 40], 40), ('HP', [24] * 3, 24)]
ALTO = {('HS', 0): 32}                 # el primer cuadro del salto es de 32x32 (arriba en su fila de 40)
# graficos candidatos: (direccion, columnas, filas)
CAND = [(0xB43C, 3, 24), (0xB4CC, 4, 24), (0xB58C, 4, 24), (0xB6DC, 3, 24), (0xB76C, 3, 24), (0xB7FC, 3, 24),
        (0xB88C, 3, 24), (0xB91C, 3, 24), (0xB9AC, 3, 24), (0xBA3C, 4, 32), (0xBB3C, 5, 40), (0xBCCC, 5, 40),
        (0xC00C, 3, 24), (0xC09C, 3, 24), (0xC12C, 3, 24)]
def mascara(a, cols, filas):
    m = set()
    for c in range(cols):
        for y in range(filas):
            b = juego[a - 0x4000 + (c * filas + y) * 2]
            for x in range(8):
                if not b & (0x80 >> x): m.add((c * 8 + x, y))
    return m
def bandas(pix, o, der):
    # bandas de 16 filas desde (primera fila - o); en cada banda, sprites desde la izquierda o desde la
    # derecha (der), pegados a sus pixeles. Devuelve (x, primera fila, ultima fila) de cada sprite.
    out = []
    if not pix: return out
    ys = sorted(set(y for x, y in pix)); y = ys[0] - o
    while True:
        b = [p for p in pix if y <= p[1] < y + 16]
        xs = sorted(set(p[0] for p in b))
        while xs:
            if der:
                x = xs[-1] - 15; mios = [p for p in b if x <= p[0] < x + 16]; xs = [v for v in xs if v < x]
                x = max(p[0] for p in mios) - 15
            else:
                x = xs[0]; mios = [p for p in b if x <= p[0] < x + 16]; xs = [v for v in xs if v >= x + 16]
            out.append((x, min(p[1] for p in mios), max(p[1] for p in mios)))
        resto = [v for v in ys if v >= y + 16]
        if not resto: break
        y = resto[0]
    return out
def coloca(sps, h):
    lin = {}; res = []
    for l, x, ya, yb in sorted(sps, key=lambda s: -(s[3] - s[2])):
        mejor = None
        for y in range(yb - 15, ya + 1):
            coste = sum((lin.get(r, 0) + 1) ** 3 for r in range(y, y + 16) if 0 <= r < h)
            if mejor is None or coste < mejor[0]: mejor = (coste, y)
        y = mejor[1]
        for r in range(y, y + 16): lin[r] = lin.get(r, 0) + 1
        res.append((l, x, y))
    return res, [lin.get(r, 0) for r in range(h)]
def reparte(px, h):
    mejor = None
    for o in itertools.product(range(16), repeat=3):
        for d in itertools.product((0, 1), repeat=3):
            sps = []
            for (c, l, n), oo, dd in zip(COL, o, d): sps += [(l,) + s for s in bandas(px[l], oo, dd)]
            res, lin = coloca(sps, h)
            clave = (sum(1 for v in lin if v > 4), sum(max(0, v - 4) for v in lin), len(res), max(lin))
            if mejor is None or clave < mejor[0]: mejor = (clave, res, lin)
    return mejor
def patron(pix, x0, y0):
    d = bytearray(32)                       # 16 bytes de la columna izquierda y 16 de la derecha
    for (x, y) in pix:
        if x0 <= x < x0 + 16 and y0 <= y < y0 + 16:
            cx, bx = divmod(x - x0, 8); d[cx * 16 + (y - y0)] |= 0x80 >> bx
    return bytes(d)
cuadros = []; asm = ['; Generado por herramientas/h3_gen.py desde fuentes/humphrey_3colores.png (hoja de Ruben, 24-11-2026):',
                      '; graficos de Humphrey solo con la mascara (dibujo a 0); el color va en sprites (h3_datos.bin).']
y0 = 4; informe = []; pasadas = {}
orden = {'V': 0, 'B': 1, 'A': 2}; color = {l: n for c, l, n in COL}
for n, ws, h in FILAS:
    x0 = 16
    hf = h
    for k, w in enumerate(ws):
        h = ALTO.get((n, k), hf)
        px = {l: set() for c, l, nn in COL}; sil = set()
        for x in range(w):
            for y in range(h):
                if x0 + x >= im.size[0] or y0 + y >= im.size[1]: continue
                p = im.getpixel((x0 + x, y0 + y))
                if p == TR: continue
                sil.add((x, y))
                for c, l, nn in COL:
                    if p == c: px[l].add((x, y))
        # grafico del juego con la silueta mas parecida
        cands = [(len(sil ^ mascara(a, c, f)), a, c, f) for a, c, f in CAND if c * 8 == w and f == h]
        dif, a, c, f = min(cands)
        (mal, sob, ns, mx), res, lin = reparte(px, h)
        pasadas[(n, k)] = [r for r, v in enumerate(lin) if v > 4]
        res.sort(key=lambda s: (orden[s[0]], s[2], s[1]))
        informe.append('%s%d -> %04Xh (%dx%d): silueta distinta en %d px; %d sprites, max %d por linea, lineas con mas de 4: %d' % (n, k, a, w, h, dif, ns, mx, mal))
        cuadros.append((a, w, h, px, res))
        # grafico: mascara de la hoja, dibujo 0
        asm.append('\torg 0%04Xh\t\t\t; %s%d' % (a, n, k))
        dat = bytearray()
        for cc in range(c):
            for y in range(h):
                m = 0
                for x in range(8):
                    if (cc * 8 + x, y) not in sil: m |= 0x80 >> x
                dat += bytes([m, 0])
        for i in range(0, len(dat), 16): asm.append('\tdb ' + ','.join('0%02Xh' % v for v in dat[i:i + 16]))
        x0 += w + 4
    y0 += hf + 4
assert len(set(c[0] for c in cuadros)) == len(cuadros), 'dos cuadros de la hoja caen en el mismo grafico'
open('fuentes/h3_mascaras.asm', 'w').write('\n'.join(asm) + '\n')
# datos: los de lado (B43Ch-B64Bh), tambien volteados (clave + 1)
entradas = []
# OJO: VOLTEA_FIGURA (7831h) da la vuelta al cuadro de 24 px en su sitio y a las dos copias de 32 px
# (B4CCh y B58Ch) JUNTAS, como un bloque de 8 columnas: volteadas, cada una queda en el sitio de la otra.
CRUCE = {0xB43C: 0xB43C, 0xB4CC: 0xB58C, 0xB58C: 0xB4CC}
for a, w, h, px, res in cuadros:
    entradas.append((a, [(x, y, color[l], patron(px[l], x, y)) for l, x, y in res]))
    if a < 0xB64C:
        pv = {l: {(w - 1 - x, y) for x, y in s} for l, s in px.items()}
        entradas.append((CRUCE[a] + 1, [(w - 16 - x, y, color[l], patron(pv[l], w - 16 - x, y)) for l, x, y in res]))
cab = 1 + len(entradas) * 5
blob = bytearray([len(entradas)]); listas = bytearray()
for clave, sps in entradas:
    blob += bytes([clave & 255, clave >> 8, len(sps)])
    d = P0_BASE + cab + len(listas); blob += bytes([d & 255, d >> 8])
    for x, y, c, p in sps: listas += bytes([y & 255, x & 255, c])
    for x, y, c, p in sps: listas += p
assert len(blob) == cab
open('fuentes/h3_datos.bin', 'wb').write(bytes(blob + listas))
print('\n'.join(informe))
print('h3_datos.bin: %d bytes, %d cuadros (con volteados), %d sprites; maximo por cuadro %d' % (len(blob) + len(listas), len(entradas), sum(len(s) for k, s in entradas), max(len(s) for k, s in entradas)))
# hoja con las lineas que pasan de 4 sprites marcadas en rojo a los lados de cada cuadro (para retocar el dibujo)
m = im.copy(); y0 = 4
for n, ws, h in FILAS:
    x0 = 16
    for k, w in enumerate(ws):
        for r in pasadas.get((n, k), []):
            for x in (x0 - 2, x0 - 1, x0 + w, x0 + w + 1):
                if 0 <= x < m.size[0] and y0 + r < m.size[1]: m.putpixel((x, y0 + r), (255, 0, 0))
        x0 += w + 4
    y0 += h + 4
m.resize((m.size[0] * 4, m.size[1] * 4), Image.NEAREST).save('fuentes/humphrey_3colores_lineas.png')
