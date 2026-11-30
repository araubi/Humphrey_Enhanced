# Pinta (SCREEN 2, filas 0-20) lo que se ve segun la VRAM y la tabla de R#2, y al lado lo que dice la lista
# E330h; marca en rojo las casillas distintas. Codigo propio, 24-11-2026. Uso: pinta_visible.py volcado.ram salida.png
import sys
from PIL import Image
PAL = [(0,0,0),(0,0,0),(33,200,66),(94,220,120),(84,85,237),(125,118,252),(212,82,77),(66,235,245),(252,85,84),(255,121,120),(212,193,84),(230,206,128),(33,176,59),(201,91,186),(204,204,204),(255,255,255)]
r = sys.argv[1]; ram = open(r, 'rb').read(); vram = open(r[:-4] + '.vram', 'rb').read()
t = open(r[:-4] + '.txt').read().split(); r2 = int(t[t.index('r2') + 1]); base = 0x1800 if (r2 & 1) == 0 else 0x1C00
im = Image.new('RGB', (528, 168))
def celda(x0, y0, pat, col):
    for y in range(8):
        for x in range(8):
            c = col[y] >> 4 if pat[y] & (0x80 >> x) else col[y] & 15
            im.putpixel((x0 + x, y0 + y), PAL[c])
for f in range(21):
    for c in range(32):
        n = vram[base + f * 32 + c]; a = (f // 8) * 0x800 + n * 8
        vp, vc = vram[a:a + 8], vram[0x2000 + a:0x2000 + a + 8]
        sp = 0xE330 + f * 148 + c * 4; e = ram[sp]; ptr = ram[sp + 2] | ram[sp + 3] << 8
        ep = bytes(ram[(ptr & 0xFF00) | ((ptr + i) & 0xFF)] for i in range(8)); ec = bytes([e & 0xFB] * 8)
        celda(c * 8, f * 8, vp, vc); celda(272 + c * 8, f * 8, ep, ec)
        if vp != ep or vc != ec:
            for k in range(8): im.putpixel((272 + c * 8 + k, f * 8), (255, 0, 0)); im.putpixel((272 + c * 8, f * 8 + k), (255, 0, 0))
im.resize((im.width * 2, im.height * 2), Image.NEAREST).save(sys.argv[2])
