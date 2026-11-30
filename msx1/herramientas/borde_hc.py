# Como borde_h.py pero cuadro a cuadro (prefijo_a.bin de g_cuadros_h.tcl): % de cuadros en que el
# contorno de los sprites de Humphrey (color 12) no es negro en las casillas. Codigo propio, 22-11-2026.
import sys
d = open(sys.argv[1] + '_a.bin', 'rb').read()
malos = n = 0; hist = []
for k in range(len(d) // 16384):
    v = d[k * 16384:(k + 1) * 16384]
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
    B = [(x, y) for x, y in B if 0 <= x < 256 and 0 <= y < 168]
    if not B: continue
    n += 1; f = sum(1 - tile(x, y) for x, y in B) / len(B)
    if f < 0.97: malos += 1; hist.append((k, round(f, 2)))
print(sys.argv[1], 'cuadros', n, 'con contorno mal', malos, '(%.1f %%)' % (100 * malos / max(n, 1)), hist[:12])
