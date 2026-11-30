# Scroll: con una captura por cuadro (g_scroll_s.tcl), cuenta los cuadros en que cambia alguna casilla de
# la columna 0 o de la 31 de la zona de juego SIN que la pantalla haya girado en ese cuadro (el resto de
# la fila sigue igual): es el borde ensenando algo antes de tiempo. Codigo propio, 22-11-2026.
import sys, glob
from PIL import Image
fs = sorted(glob.glob(sys.argv[1] + '_s*.png'))
def celdas(f):
    im = Image.open(f).convert('RGB')
    return [[im.crop((32 + c * 8, 24 + r * 8, 40 + c * 8, 32 + r * 8)).tobytes() for c in range(32)] for r in range(21)]
C = [celdas(f) for f in fs]
malos = 0; casillas = 0; giros = 0; lista = []
for i in range(1, len(C)):
    n = 0; giro = 0
    for r in range(21):
        a, b = C[i - 1][r], C[i][r]
        if a == b: continue
        if b[2:29] == a[3:30] or b[3:30] == a[2:29]: giro += 1; continue     # la fila giro
        centro = sum(1 for c in range(2, 30) if a[c] != b[c])
        if centro <= 6:                                                   # sin giro: figuras y poco mas
            n += (a[0] != b[0]) + (a[31] != b[31])
    if giro >= 8: giros += 1
    if n: malos += 1; casillas += n; lista.append((i, n))
print(sys.argv[1], 'cuadros', len(C), 'giros', giros, '| cuadros con el borde cambiado sin girar', malos, 'casillas', casillas, lista[:10])
