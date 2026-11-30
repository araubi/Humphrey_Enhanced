# Dibuja un volcado de VRAM (SCREEN 2 + sprites 16x16) con sus colores reales, x2. Codigo propio, 22-11-2026.
# Uso: python pinta_color.py volcado.vram salida.png
import sys
from PIL import Image
P = [(0,0,0),(0,0,0),(62,184,73),(116,208,125),(89,85,224),(128,118,241),(185,94,81),(101,219,239),
     (219,101,89),(255,137,125),(204,195,94),(222,208,135),(58,162,65),(183,102,181),(204,204,204),(255,255,255)]
v = open(sys.argv[1], 'rb').read()
im = Image.new('RGB', (256, 192)); px = im.load()
for y in range(192):
    for x in range(256):
        f, c = y >> 3, x >> 3
        a = (f >> 3) * 0x800 + v[0x1800 + f * 32 + c] * 8 + (y & 7)
        b = (v[a] >> (7 - (x & 7))) & 1; col = v[0x2000 + a]
        px[x, y] = P[col >> 4 if b else col & 15]
for s in range(31, -1, -1):
    y, x, p, col = v[0x1B00 + s * 4:0x1B04 + s * 4]
    if y == 0xD0: break
    if 0xC0 <= y < 0xE0 or not col & 15: continue
    y = y + 1 if y < 0xE0 else y - 255
    if col & 0x80: x -= 32
    for dy in range(16):
        for dx in range(16):
            r = v[0x3800 + (p & 0xFC) * 8 + (dx >> 3) * 16 + dy]
            if (r >> (7 - (dx & 7))) & 1 and 0 <= x + dx < 256 and 0 <= y + dy < 192: px[x + dx, y + dy] = P[col & 15]
im.resize((512, 384), Image.NEAREST).save(sys.argv[2])
