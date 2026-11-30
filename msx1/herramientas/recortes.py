# Lee la hoja de personajes recortada por Ruben (fuentes/hoja_recortada.png, 1:1, mismo formato que
# hoja_personajes_1x1.png) y escribe fuentes/recortes.asm con los graficos de enemigos y mosca que
# cambian. Blanco = dibujo (mascara 0, dibujo 1), negro = silueta (0, 0), gris = transparente (1, 0).
# Codigo propio, 22-11-2026. Uso: python recortes.py hoja.png imagen_del_juego.bin salida.asm
# (imagen_del_juego.bin: la de antes de los recortes, trabajo/humphrey_sprites_v114.bin)
import sys
from PIL import Image
hoja = Image.open(sys.argv[1]).convert('RGB')
juego = open(sys.argv[2], 'rb').read()
filas = [('HL', [24, 32, 32], 24, None), ('H', [24] * 6, 24, None), ('HS', [32, 40, 40], 40, None),
         ('HP', [24] * 3, 24, None), ('M', [24, 24], 24, 0xA59C), ('EX', [24] * 3, 24, None)]
filas += [('T%d' % t, [24, 24], 24, 0x927C + t * 0x120) for t in range(30) if t != 17]
out = ['; Generado por herramientas/recortes.py desde fuentes/hoja_recortada.png (recortes de Ruben,',
       '; 22-11-2026): graficos de enemigos y mosca con menos dibujo, para que quepan en menos sprites.']
y0 = 4; n = 0
for nombre, anchos, alto, base in filas:
    x0 = 16
    for k, w in enumerate(anchos):
        if base is not None:
            a = base + k * 0x90
            nuevo = bytearray(144)
            for c in range(3):
                for y in range(24):
                    m = g = 0
                    for b in range(8):
                        p = hoja.getpixel((x0 + c * 8 + b, y0 + y))
                        if p == (255, 255, 255): g |= 0x80 >> b
                        elif p != (0, 0, 0): m |= 0x80 >> b
                    nuevo[(c * 24 + y) * 2] = m; nuevo[(c * 24 + y) * 2 + 1] = g
            if bytes(nuevo) != juego[a - 0x4000:a - 0x4000 + 144]:
                out.append('\torg 0%04Xh\t\t\t; %s cuadro %d' % (a, nombre, k + 1))
                for i in range(0, 144, 16):
                    out.append('\tdb ' + ','.join('0%02Xh' % x for x in nuevo[i:i + 16]))
                n += 1
                if nombre == 'M':       # la mosca mirando al otro lado (figuras 24h y 25h): la misma, volteada
                    volt = bytearray(144)
                    for c in range(3):
                        for y in range(24):
                            for j in range(2):
                                v = nuevo[((2 - c) * 24 + y) * 2 + j]
                                volt[(c * 24 + y) * 2 + j] = int('{:08b}'.format(v)[::-1], 2)
                    out.append('\torg 0%04Xh\t\t\t; M cuadro %d, volteada' % (0xC1BC + k * 0x90, k + 1))
                    for i in range(0, 144, 16):
                        out.append('\tdb ' + ','.join('0%02Xh' % x for x in volt[i:i + 16]))
                    n += 1
        x0 += w + 4
    y0 += alto + 4
open(sys.argv[3], 'w').write('\n'.join(out) + '\n')
print(n, 'cuadros cambiados')
