# Silueta de Humphrey frente a sus sprites (color 12): de los pixeles que rodean el dibujo del sprite
# (vecinos fuera del sprite), cuantos son 0 en las casillas (el contorno negro de la silueta). Si la
# silueta va desplazada, baja. Codigo propio, 22-11-2026. Uso: python borde_h.py prefijo
import sys, glob
tot = negro = 0; peor = []
for r in sorted(glob.glob(sys.argv[1] + '_v*.vram')):
    v = open(r, 'rb').read()
    def tile(x, y):
        f, c = y >> 3, x >> 3
        a = (f >> 3) * 0x800 + v[0x1800 + f * 32 + c] * 8 + (y & 7)
        return (v[a] >> (7 - (x & 7))) & 1
    S = set()
    for s in range(32):
        y, x, p, c = v[0x1B00 + s * 4:0x1B04 + s * 4]
        if y == 0xD0: break
        if y == 0xD1 or (c & 15) != 12: continue
        y = y + 1 if y < 0xE0 else y - 255
        if c & 0x80: x -= 32
        for dy in range(16):
            for dx in range(16):
                if (v[0x3800 + (p & 0xFC) * 8 + (dx >> 3) * 16 + dy] >> (7 - (dx & 7))) & 1: S.add((x + dx, y + dy))
    B = set((x + i, y + j) for x, y in S for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))) - S
    B = [(x, y) for x, y in B if 0 <= x < 256 and 0 <= y < 176]
    if not B: continue
    n = sum(1 - tile(x, y) for x, y in B)
    tot += len(B); negro += n; peor.append((n / len(B), r[-8:]))
print(sys.argv[1], 'contorno negro %.1f %%' % (100 * negro / max(tot, 1)), 'peores', sorted(peor)[:4])
