# Mosca reducida a 16x16 (22-11-2026, pedido de Ruben): PNG hechos con GfxForge (de VC-Anvil; gf escalar
# --metodo moda sobre categorias cuerpo/ala/negro, alas retramadas y contorno de 1 px), en gfx/imagenes/
# mosca1_16.png y mosca2_16.png. Escribe fuentes/mosca16.asm con los cuadros A59Ch, A62Ch y los volteados
# C1BCh, C24Ch (24x24, columnas de 8 px, parejas mascara/dibujo). Codigo propio.
import sys
from PIL import Image
X0, Y0 = 6, 3                        # sitio en el cuadro de 24x24: blanco en las columnas 8-22 (un sprite)
out = ['; Generado por herramientas/mosca16.py desde gfx/imagenes/mosca*_16.png (GfxForge, de VC-Anvil)']
for k, (a, av) in enumerate(((0xA59C, 0xC1BC), (0xA62C, 0xC24C))):
    im = Image.open('gfx/imagenes/mosca%d_16.png' % (k + 1)).convert('RGB')
    q = [[(1, 0)] * 24 for _ in range(24)]          # (mascara, dibujo): transparente
    for y in range(im.size[1]):
        for x in range(im.size[0]):
            p = im.getpixel((x, y))
            if not (0 <= X0 + x < 24 and 0 <= Y0 + y < 24): continue
            if p == (255, 255, 255): q[Y0 + y][X0 + x] = (0, 1)
            elif p == (0, 0, 0): q[Y0 + y][X0 + x] = (0, 0)
    for dir_, vol in ((a, False), (av, True)):
        datos = bytearray()
        for c in range(3):
            for y in range(24):
                m = g = 0
                for b in range(8):
                    x = c * 8 + b
                    mm, gg = q[y][23 - x] if vol else q[y][x]
                    m |= mm << (7 - b); g |= gg << (7 - b)
                datos += bytes([m, g])
        out.append('\torg 0%04Xh\t\t\t; mosca cuadro %d%s' % (dir_, k + 1, ', volteada' if vol else ''))
        for i in range(0, 144, 16): out.append('\tdb ' + ','.join('0%02Xh' % v for v in datos[i:i + 16]))
open('fuentes/mosca16.asm', 'w').write('\n'.join(out) + '\n')
print('fuentes/mosca16.asm')
