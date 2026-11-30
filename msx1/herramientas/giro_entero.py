# Scroll: con una captura por cuadro (g_scroll_s.tcl), cuenta los cuadros en que solo PARTE de las filas ha
# girado respecto al cuadro anterior (la tabla de nombres escrita a medias con el barrido por medio): la
# pantalla se ve partida ese cuadro. Codigo propio, 24-11-2026. Uso: giro_entero.py prefijo
import sys, glob
from PIL import Image
for pre in sys.argv[1:]:
    fs = sorted(glob.glob(pre + '_s*.png'))
    def celdas(f):
        im = Image.open(f).convert('RGB')
        return [[im.crop((32 + c * 8, 24 + r * 8, 40 + c * 8, 32 + r * 8)).tobytes() for c in range(32)] for r in range(21)]
    C = [celdas(f) for f in fs]; enteros = partidos = 0; ej = []
    for i in range(1, len(C)):
        g = q = 0
        for r in range(21):
            a, b = C[i - 1][r], C[i][r]
            if len(set(a[4:28])) < 3: continue                      # fila lisa: no se puede saber
            if b[4:27] == a[5:28] or b[5:28] == a[4:27]: g += 1
            elif b[4:28] == a[4:28] or sum(1 for c in range(4, 28) if a[c] != b[c]) <= 6: q += 1
        if g and q: partidos += 1; ej.append((i, g, q))
        elif g: enteros += 1
    print('%s: cuadros %d, pasos de scroll enteros %d, partidos (unas filas giradas y otras no) %d %s' % (pre.split('/')[-1], len(C), enteros, partidos, ej[:6]))
