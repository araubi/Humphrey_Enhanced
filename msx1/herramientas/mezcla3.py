# Scroll: estados de casilla que duran menos de un cuadro (3 muestras por cuadro: al empezar la imagen, a
# media pantalla y al final; g_scroll_c3.tcl). Lo que se ve en una casilla (patron + color de lo que apunta
# la tabla de nombres) y dura 1 o 2 muestras entre dos estados distintos es basura a la vista.
# Solo cuenta si el barrido ya paso o va a pasar por esa fila con ese estado. Codigo propio, 22-11-2026.
import sys
from collections import Counter
d = open(sys.argv[1] + '_a.bin', 'rb').read(); N = len(d) // 16384
def celdas(k):
    v = d[k * 16384:(k + 1) * 16384]; r = []
    for f in range(21):
        for c in range(32):
            t = v[0x1800 + f * 32 + c]; a = (f >> 3) * 0x800 + t * 8
            r.append(hash((v[a:a + 8], v[0x2000 + a:0x2000 + a + 8])))
    return r
C = [celdas(k) for k in range(N)]
cols = Counter(); filas = Counter(); ev = Counter(); cuadros = set()
for i in range(672):
    k = 1
    while k < N - 1:
        if C[k][i] != C[k - 1][i]:
            j = k
            while j < N - 1 and C[j + 1][i] == C[k][i]: j += 1
            if j - k + 1 <= 2 and j < N - 1 and C[j + 1][i] != C[k - 1][i]:
                # muestra k%3: 0 = antes de la imagen, 1 = hacia la linea 70, 2 = hacia la 150
                fila = i // 32; visible = False
                for q in range(k, j + 1):
                    m = q % 3
                    y = fila * 8
                    if (m == 0 and True) or (m == 1 and y > 75) or (m == 2 and y > 155): visible = True
                if visible:
                    cols[i % 32] += 1; filas[fila] += 1; ev[j - k + 1] += 1; cuadros.add(k // 3)
            k = j + 1
        else: k += 1
print(sys.argv[1], 'cuadros', N // 3, 'con basura a la vista', len(cuadros), '(%.1f %%)' % (100 * len(cuadros) / max(N // 3, 1)), 'casillas', sum(cols.values()))
print('  por columna:', sorted(cols.items()))
print('  por fila:', sorted(filas.items()))
