# Disposicion de los sprites de cada cuadro de enemigo (v1.15): con el dibujo recortado, cuantos sprites
# de 16x16 hacen falta y donde. Codigo propio, 22-11-2026.
# Byte de disposicion: bit 7 = vale; bit 6 = 8 px a la derecha; bits 3-5 = esconder sprite (0,16), (16,0),
# (16,16); bits 0-2 = filas hacia abajo. Sin el bit 7: los 4 sprites de siempre.
def blancos(img, a, w, desplaza=0, volteo=False):
    """pixeles de dibujo (x, y) del cuadro de 3 columnas en a (imagen desde 4000h)"""
    p = []
    for c in range(3):
        for y in range(24):
            g = img[a - 0x4000 + (c * 24 + y) * 2 + 1]
            for b in range(8):
                if g & (0x80 >> b):
                    x = c * 8 + b
                    p.append((((23 - x) if volteo else x) + desplaza, y))
    return p
def disposicion(p):
    xs = [x for x, y in p]; ys = [y for x, y in p]
    mejor = None
    for dx in (0, 8):
        for dy in range(8):
            if min(xs) < dx or min(ys) < dy or max(xs) >= dx + 32 or max(ys) >= dy + 32: continue
            usa = [any(dx + 16 * i <= x < dx + 16 * i + 16 and dy + 16 * j <= y < dy + 16 * j + 16 for x, y in p)
                   for i, j in ((0, 0), (0, 1), (1, 0), (1, 1))]
            n = sum(usa)
            if not usa[0]: continue          # (el primero siempre va)
            if mejor is None or n < mejor[0]:
                mejor = (n, 0x80 | (dx and 0x40) | (0 if usa[1] else 8) | (0 if usa[2] else 16) | (0 if usa[3] else 32) | dy)
    return mejor
def variantes(img, t):
    """(desplazamiento en la tabla de colores, disposicion) de los 4 cuadros preparados de un tipo"""
    f1 = 0x927C + t * 0x120; f2 = f1 + 0x90
    return [disposicion(blancos(img, f1, 3)), disposicion(blancos(img, f2, 3, 4)),
            disposicion(blancos(img, f1, 3, 0, True)), disposicion(blancos(img, f2, 3, 4, True))]
if __name__ == '__main__':
    import sys
    img = open(sys.argv[1], 'rb').read()
    for t in range(30):
        v = variantes(img, t); s = [disposicion(blancos(img, 0x927C + t * 0x120 + k * 0x90, 3)) for k in (0, 1)]
        print('T%-2d' % t, ' '.join('%d:%02X' % x for x in v), '| fuente', ' '.join('%d:%02X' % x for x in s))
