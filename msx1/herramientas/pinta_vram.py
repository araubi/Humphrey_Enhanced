# Dibuja un volcado de VRAM (SCREEN 2 + sprites 16x16) a PNG x3. Sprites en rojo donde pisan un pixel a 1
# de la casilla (fuera de la silueta) y en blanco donde caen bien. Codigo propio, 12-11-2026.
# Uso: python pinta_vram.py volcado.vram salida.png
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from png import png
PAL = [(0,0,0),(0,0,0),(62,184,73),(116,208,125),(89,85,224),(128,118,241),(185,94,81),(101,219,239),(219,101,89),(255,137,125),(204,195,94),(222,208,135),(58,162,65),(183,102,181),(204,204,204),(255,255,255)]
v = open(sys.argv[1], 'rb').read()
img = [[(0,0,0)] * 256 for _ in range(192)]; bit = [[0] * 256 for _ in range(192)]
for f in range(24):
    for c in range(32):
        a = (f >> 3) * 0x800 + v[0x1800 + f * 32 + c] * 8
        for j in range(8):
            p, k = v[a + j], v[0x2000 + a + j]
            for i in range(8):
                b = (p >> (7 - i)) & 1; bit[f*8+j][c*8+i] = b; img[f*8+j][c*8+i] = PAL[(k >> 4) if b else (k & 15)]
for s in range(31, -1, -1):
    y, x, p, col = v[0x1B00 + s * 4:0x1B00 + s * 4 + 4]
    if any(v[0x1B00 + t * 4] == 0xD0 for t in range(s + 1)): continue
    if 0xC0 <= y < 0xE0: continue
    y = (y + 1) if y < 0xE0 else y - 255
    if col & 0x80: x -= 32
    pa = 0x3800 + (p & 0xFC) * 8
    for j in range(16):
        for i in range(16):
            if (v[pa + (i >> 3) * 16 + j] >> (7 - (i & 7))) & 1 and 0 <= x + i < 256 and 0 <= y + j < 192:
                img[y+j][x+i] = (255, 0, 0) if bit[y+j][x+i] and y + j < 168 else (255, 255, 255)
big = [[px for px in row for _ in range(3)] for row in img for _ in range(3)]
png(sys.argv[2], 768, 576, big)
