# Scroll: «baldosa fantasma» (v1.17c). Con una captura por cuadro (g_scroll_s.tcl): en el cuadro en que una
# fila gira, la casilla que entra por el borde deberia ensenar ya lo suyo, lo mismo que en el cuadro
# siguiente (si ese no vuelve a girar). Cuenta las casillas de borde que, al girar, ensenan otra cosa
# que en el cuadro siguiente: lo que habia en su patron (la columna que salio por el otro lado).
# Codigo propio, 22-11-2026.
import sys, glob
from PIL import Image
fs = sorted(glob.glob(sys.argv[1] + '_s*.png'))
def celdas(f):
    im = Image.open(f).convert('RGB')
    return [[im.crop((32 + c * 8, 24 + r * 8, 40 + c * 8, 32 + r * 8)).tobytes() for c in range(32)] for r in range(21)]
C = [celdas(f) for f in fs]
def giro(a, b):                      # +1: entra por la derecha (31); -1: por la izquierda (0); 0: no gira
    if b[2:29] == a[3:30]: return 1
    if b[3:30] == a[2:29]: return -1
    return 0
giros = malos = 0; por_fila = {}; lista = []
for i in range(1, len(C) - 1):
    for r in range(21):
        g = giro(C[i - 1][r], C[i][r])
        if not g or giro(C[i][r], C[i + 1][r]): continue
        giros += 1
        c = 31 if g > 0 else 0
        if C[i][r][c] != C[i + 1][r][c] and C[i][r][c - g] == C[i + 1][r][c - g]:
            malos += 1; por_fila[r] = por_fila.get(r, 0) + 1; lista.append((i, r, c))
print(sys.argv[1], 'cuadros', len(C), 'filas giradas', giros, '| casilla que entra distinta del cuadro siguiente', malos,
      'por fila', sorted(por_fila.items()), lista[:8])
