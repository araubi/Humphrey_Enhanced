# Scroll: casillas con dibujo y color mezclados, cuadro a cuadro (prefijo_a.bin de g_scroll_c.tcl).
# Una pareja (patron, color) de una casilla es «buena» si se ve igual 3 cuadros seguidos en algun sitio;
# en cada cuadro se cuentan las casillas de la zona de juego (filas 0-20) cuya pareja no es buena.
# Codigo propio, 22-11-2026. Uso: python mezcla.py prefijo
import sys
from collections import Counter
d = open(sys.argv[1] + '_a.bin', 'rb').read(); N = len(d) // 16384
def celdas(k):
    v = d[k * 16384:(k + 1) * 16384]; r = []
    for f in range(21):
        for c in range(32):
            t = v[0x1800 + f * 32 + c]; a = (f >> 3) * 0x800 + t * 8
            r.append((v[a:a + 8], v[0x2000 + a:0x2000 + a + 8]))
    return r
C = [celdas(k) for k in range(N)]
buenas = set()
for k in range(N - 2):
    for i in range(672):
        if C[k][i] == C[k + 1][i] == C[k + 2][i]: buenas.add(C[k][i])
malos = 0; cols = Counter(); peor = []
for k in range(N):
    m = [i for i in range(672) if C[k][i] not in buenas]
    if m:
        malos += 1; peor.append((len(m), k))
        for i in m: cols[i % 32] += 1
print(sys.argv[1], 'cuadros', N, 'con casillas mezcladas', malos, '(%.1f %%)' % (100 * malos / max(N, 1)))
print('  peores (casillas, cuadro):', sorted(peor, reverse=True)[:8])
print('  por columna:', sorted(cols.items()))
