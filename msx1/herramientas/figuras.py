# Saca a PNG 1:1 todas las figuras de Humphrey y mide cuanto ocupan de verdad (para pasarlas a
# sprites). Codigo propio, 5-11-2026.
# Formato en la imagen: por columnas de 8 px, de arriba abajo; cada byte va en pareja
# (mascara, dibujo): pixel = (fondo AND mascara) OR dibujo. Mascara 1 = transparente.
# Salida: figuras/NN_DDDD.png (blanco = dibujo, negro = opaco sin dibujo, magenta = transparente),
#         figuras/hoja_1x1.png, figuras/figuras.txt
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from piezas import REF
from png import png
B = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
OUT = os.path.join(B, 'figuras'); os.makedirs(OUT, exist_ok=True)
m = bytearray(65536); m[0x4000:0xE290] = REF['RAM4000']
TINTA, NEGRO, TRANSP = (255, 255, 255), (0, 0, 0), (255, 0, 255)


def figura(a, ancho, alto):
    filas = []
    for y in range(alto):
        r = []
        for x in range(ancho):
            i = a + (x * alto + y) * 2; mk, g = m[i], m[i + 1]
            for b in range(7, -1, -1):
                r.append(TINTA if (g >> b) & 1 else (TRANSP if (mk >> b) & 1 else NEGRO))
        filas.append(r)
    return filas


def caja(f, solo_tinta=False):
    ok = (lambda p: p == TINTA) if solo_tinta else (lambda p: p != TRANSP)
    xs = [x for row in f for x, p in enumerate(row) if ok(p)]
    ys = [y for y, row in enumerate(f) if any(ok(p) for p in row)]
    if not xs: return None
    return min(xs), min(ys), max(xs), max(ys)


lista = []   # (nombre, direccion, ancho_bytes, alto)
# 1) enemigos: 30 parejas de cuadros en 927Ch (los elige cada fase con la lista de CE7Dh)
for k in range(60):
    lista.append(('enemigo%02d_%d' % (k // 2, k % 2 + 1), 0x927C + 144 * k, 3, 24))
# 2) figuras fijas de la tabla de 78C8h (Humphrey y compania); las de C3FCh en adelante se preparan
#    en cada fase a partir de las de 927Ch, y las de direccion impar (B64Dh, C2DDh, C36Dh) son
#    la misma figura empezada un byte despues; no se sacan aparte.
vistos = set()
for i in range(0x2C):
    a = 0x78C8 + 4 * i; p = m[a] | m[a + 1] << 8; alto, ancho = m[a + 2], m[a + 3]
    if p == 0 or p >= 0xC3FC or p & 1 or p in vistos or not (1 <= ancho <= 5): continue
    if 0x927C <= p < 0xB43C: continue   # entradas que PREPARA_GRAFICOS rellena en cada fase: en la imagen solo hay restos
    vistos.add(p); lista.append(('fija%02X' % i, p, ancho, alto))

txt = ['figura          direccion  tamano  caja ocupada (x0,y0)-(x1,y1)  ancho x alto real (con contorno negro)']
hoja = []; fila = [[] for _ in range(40)]; n_en_fila = 0
cuenta_t = [0, 0, 0, 0]
cuenta = {'cabe 16x16': 0, 'cabe 16 de ancho': 0, 'mas de 16 de ancho': 0}
for nombre, a, ancho, alto in lista:
    f = figura(a, ancho, alto)
    png(os.path.join(OUT, '%s_%04X.png' % (nombre, a)), ancho * 8, alto, f)
    c = caja(f)
    if c:
        w, h = c[2] - c[0] + 1, c[3] - c[1] + 1
        k = 'cabe 16x16' if w <= 16 and h <= 16 else ('cabe 16 de ancho' if w <= 16 else 'mas de 16 de ancho')
        cuenta[k] += 1
        t2 = caja(f, True); tw = (t2[2] - t2[0] + 1) if t2 else 0; th = (t2[3] - t2[1] + 1) if t2 else 0
        cuenta_t[min(3, (tw - 1) // 8 if tw else 0)] += 1
        txt.append('%-15s %04Xh      %2dx%-2d   (%2d,%2d)-(%2d,%2d)              %2d x %2d   %-18s  solo tinta %2d x %2d' % (nombre, a, ancho * 8, alto, c[0], c[1], c[2], c[3], w, h, k, tw, th))
    else:
        txt.append('%-15s %04Xh      vacia' % (nombre, a))
    # hoja 1:1, 10 por fila, celdas de 42x42 con 1 px de separacion gris
    for y in range(40):
        fila[y] += [(f[y][x] if y < alto and x < ancho * 8 else (128, 128, 128)) for x in range(40)] + [(128, 128, 128)] * 2
    n_en_fila += 1
    if n_en_fila == 10:
        hoja += fila + [[(128, 128, 128)] * len(fila[0])] * 2; fila = [[] for _ in range(40)]; n_en_fila = 0
if n_en_fila:
    w = len(hoja[0]) if hoja else len(fila[0])
    for y in range(40): fila[y] += [(128, 128, 128)] * (w - len(fila[y]))
    hoja += fila
png(os.path.join(OUT, 'hoja_1x1.png'), len(hoja[0]), len(hoja), hoja)
txt.append('')
txt += ['%s: %d' % (k, v) for k, v in cuenta.items()]
txt.append('solo la tinta (blanco): hasta 8 px de ancho %d, hasta 16 px %d, hasta 24 px %d, mas %d' % tuple(cuenta_t))
open(os.path.join(OUT, 'figuras.txt'), 'w', encoding='utf8').write('\n'.join(txt) + '\n')
print('\n'.join(txt[-4:]), len(lista), 'figuras')
