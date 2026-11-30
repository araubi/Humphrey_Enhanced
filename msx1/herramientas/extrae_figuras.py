# Saca cada figura de la imagen del juego (fuentes/humphrey_sprites.bin, 4000h-) a PNG de 3 colores:
# blanco = dibujo (mascara 0, dibujo 1), negro = silueta (0, 0), magenta = transparente (mascara 1).
# Tamanos y direcciones de figuras/figuras.txt. Codigo propio, 22-11-2026.
# Uso: python extrae_figuras.py imagen.bin carpeta
import sys, os, re
from PIL import Image
b = open(sys.argv[1], 'rb').read(); out = sys.argv[2]; os.makedirs(out, exist_ok=True)
for l in open('figuras/figuras.txt'):
    m = re.match(r'(\w+)\s+([0-9A-F]{4})h\s+(\d+)x(\d+)', l)
    if not m: continue
    n, a, w, h = m.group(1), int(m.group(2), 16), int(m.group(3)), int(m.group(4))
    im = Image.new('RGB', (w, h), (255, 0, 255))
    for c in range(w // 8):
        for y in range(h):
            k = a - 0x4000 + (c * h + y) * 2
            mk, dg = b[k], b[k + 1]
            for x in range(8):
                bit = 0x80 >> x
                if dg & bit: im.putpixel((c * 8 + x, y), (255, 255, 255))
                elif not mk & bit: im.putpixel((c * 8 + x, y), (0, 0, 0))
    im.save(os.path.join(out, '%s_%04X.png' % (n, a)))
print('ok')
