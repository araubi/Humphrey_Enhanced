# Scroll por la tabla de nombres (anillo de 32 columnas): columnas de los bordes que ensenan lo que no
# toca. 3 muestras por cuadro (g_scroll_f3.tcl). En cada muestra, lo que se ve en una casilla = patron +
# color de lo que apunta la tabla de nombres. Para cada fila se mira la columna que sale por un lado: desde
# que su patron cambia (lo reescriben para la columna que entra por el otro lado) hasta que la tabla de
# nombres gira, esa casilla ensena en un borde lo del otro. Y al reves: tras girar, la columna que entra
# ensena lo viejo hasta que la reescriben. Cuenta muestras-casilla en ese estado. Codigo propio, 22-11-2026.
import sys
d = open(sys.argv[1] + '_a.bin', 'rb').read(); N = len(d) // 16384
V = [d[k * 16384:(k + 1) * 16384] for k in range(N)]
def nt(k, f, c): return V[k][0x1800 + f * 32 + c]
def pc(k, f, t):
    a = (f >> 3) * 0x800 + t * 8
    return V[k][a:a + 8] + V[k][0x2000 + a:0x2000 + a + 8]
giros = antes = despues = 0; det = []
for f in range(21):
    for k in range(1, N):
        a, b = nt(k - 1, f, 0), nt(k, f, 0)
        if a == b: continue
        giros += 1
        dcha = ((b - a) & 31) == 1          # la pantalla avanza a la derecha: sale la columna 0, entra por la 31
        sale = a if dcha else nt(k - 1, f, 31)          # patron de la columna que sale (el que se reutiliza)
        final = None
        for j in range(k, min(k + 12, N)):               # lo que acaba ensenando la columna que entra
            final = pc(j, f, sale)
        # antes de girar: el patron de la que sale ya cambiado
        viejo = None
        for j in range(max(k - 9, 0), k):
            if viejo is None: viejo = pc(j, f, sale)
            elif pc(j, f, sale) != viejo and nt(j, f, 0) == a: antes += 1; det.append((j, f, 'antes'))
        # despues de girar: la que entra aun con lo viejo
        for j in range(k, min(k + 9, N)):
            if pc(j, f, sale) == viejo and viejo != final: despues += 1; det.append((j, f, 'despues'))
print(sys.argv[1], 'giros de fila', giros, '| muestras con el borde cambiado ANTES de girar', antes, '| con lo viejo DESPUES de girar', despues)
from collections import Counter
c = Counter((x[2], x[1]) for x in det)
print('  por fila:', sorted(c.items()))
