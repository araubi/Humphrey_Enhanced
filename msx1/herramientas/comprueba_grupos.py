# Dos figuras no pueden usar el mismo grupo de patrones en la misma tabla de sprites (si no, una sale con
# el dibujo de la otra). Codigo propio, 22-11-2026. Uso: python comprueba_grupos.py prefijo
import sys, glob
from collections import Counter
mal = n = 0
for r in sorted(glob.glob(sys.argv[1] + '_v*.vram')):
    v = open(r, 'rb').read(); n += 1
    c = Counter()
    for s in range(32):
        y, x, p, col = v[0x1B00 + s * 4:0x1B04 + s * 4]
        if y == 0xD0: break
        if y == 0xD1: continue
        c[(p >> 4, col & 15)] += 1
    grupos = Counter(g for g, col in c)
    rep = [g for g, k in grupos.items() if k > 1]
    if rep:
        mal += 1
        if mal <= 5: print(r[-12:], 'grupo con dos colores', rep, dict(c))
print(sys.argv[1], 'volcados', n, 'con grupo compartido', mal)
