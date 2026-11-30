# v1.19: como comprueba_pantalla.py pero con la tabla de nombres que SE VE (R#2 del volcado: 06h = 1800h,
# 07h = 1C00h) y solo en los volcados sin cambio pendiente (FLIP = 0). Cuenta las casillas cuyo patron o
# color no es el de la lista E330h, por columna de pantalla. Codigo propio, 24-11-2026.
# Uso: python comprueba_visible.py prefijo dir_FLIP(hex)
import sys, glob, os
from collections import Counter
FLIP = int(sys.argv[2], 16); total = 0; cols = Counter(); n = 0
for r in sorted(glob.glob(sys.argv[1] + '_v*.ram')):
    ram = open(r, 'rb').read(); vram = open(r[:-4] + '.vram', 'rb').read()
    t = open(r[:-4] + '.txt').read().split(); r2 = int(t[t.index('r2') + 1])
    if ram[FLIP]: continue
    n += 1
    base = 0x1800 if (r2 & 1) == 0 else 0x1C00
    mal = []
    for f in range(21):
        for c in range(32):
            sp = 0xE330 + f * 148 + c * 4
            e = ram[sp]; ptr = ram[sp + 2] | ram[sp + 3] << 8
            pat = bytes(ram[(ptr & 0xFF00) | ((ptr + i) & 0xFF)] for i in range(8))
            nn = vram[base + f * 32 + c]; a = (f // 8) * 0x800 + nn * 8
            if vram[a:a + 8] != pat or any(vram[0x2000 + a + i] != (e & 0xFB) for i in range(8)):
                mal.append((f, c)); cols[c] += 1
    if mal: print(os.path.basename(r), 'r2', r2, 'ROFF8', ram[0x4FA1], 'mal', len(mal), mal[:12])
    total += len(mal)
print('volcados validos', n, 'TOTAL MAL', total, 'por columna', sorted(cols.items()))
