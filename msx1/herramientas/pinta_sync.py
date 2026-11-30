# Pinta cuadros de un _sync.bin (R#5 + VRAM): casillas y sprites. Uso: pinta_sync.py prefijo salida.png k1 k2 ...
import sys
from PIL import Image
import os
T, H = (16386, 2) if os.path.exists(sys.argv[1] + '_sync2.bin') else (16385, 1)
d = open(sys.argv[1] + ('_sync2.bin' if H == 2 else '_sync.bin'), 'rb').read()
PAL = [(0,0,0),(0,0,0),(62,184,73),(116,208,125),(89,85,224),(128,118,241),(185,94,81),(101,219,239),(219,101,89),(255,137,125),(204,195,94),(222,208,135),(58,162,65),(183,102,181),(204,204,204),(255,255,255)]
def pinta(k):
    v = d[k * T + H:(k + 1) * T]; NTB = ((d[k * T + 1] & 15) * 0x400) if H == 2 else 0x1800; im = Image.new('RGB', (256, 192)); px = im.load()
    for r in range(24):
        for c in range(32):
            nt = v[NTB + r * 32 + c]; a = (r // 8) * 0x800 + nt * 8
            for y in range(8):
                b = v[a + y]; col = v[0x2000 + a + y]
                for x in range(8): px[c * 8 + x, r * 8 + y] = PAL[(col >> 4) if b & (0x80 >> x) else (col & 15)]
    r5 = d[k * T]; sat = v[0x1B80:0x1C00] if r5 & 1 else v[0x1B00:0x1B80]
    for p in range(31, -1, -1):
        y, x, pat, col = sat[p * 4:p * 4 + 4]
        if y == 0xD0 or y >= 192: continue
        for c in range(2):
            for r in range(16):
                b = v[0x3800 + (pat & 0xFC) * 8 + c * 16 + r]
                for q in range(8):
                    if b & (0x80 >> q):
                        sx, sy = x + c * 8 + q - (32 if col & 0x80 else 0), y + 1 + r
                        if 0 <= sx < 256 and 0 <= sy < 192: px[sx, sy] = PAL[col & 15]
    return im
ks = [int(x) for x in sys.argv[3:]]
s = Image.new('RGB', (4 * 256, ((len(ks) + 3) // 4) * 192))
for i, k in enumerate(ks): s.paste(pinta(k), ((i % 4) * 256, (i // 4) * 192))
s.save(sys.argv[2])
