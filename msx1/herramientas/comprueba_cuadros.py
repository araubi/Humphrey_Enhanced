# Comprueba cuadro a cuadro (no solo al acabar la vuelta) que los sprites caen en su silueta.
# Lee prefijo_a.bin (VRAM de cada cuadro justo antes de empezar la imagen: se miran los sprites de la mitad
# de arriba, y < 88) y prefijo_b.bin (con el barrido hacia la linea 90: los de la mitad de abajo).
# Los graba trabajo/g_cuadros.tcl. Codigo propio, 12-11-2026.
import sys
def mira(v, y0, y1):
    pix = mal = 0
    for s in range(32):
        y, x, p, col = v[0x1B00 + s * 4:0x1B00 + s * 4 + 4]
        if y == 0xD0: break
        if 0xC0 <= y < 0xE0: continue
        y = (y + 1) if y < 0xE0 else y - 255
        if not (y0 <= y < y1): continue
        if col & 0x80: x -= 32
        pa = 0x3800 + (p & 0xFC) * 8
        for j in range(16):
            for i in range(16):
                if (v[pa + (i >> 3) * 16 + j] >> (7 - (i & 7))) & 1:
                    px, py = x + i, y + j
                    if 0 <= px < 256 and 0 <= py < 168:
                        f, c = py >> 3, px >> 3
                        a = (f >> 3) * 0x800 + v[0x1800 + f * 32 + c] * 8 + (py & 7)
                        pix += 1; mal += (v[a] >> (7 - (px & 7))) & 1
    return pix, mal
a = open(sys.argv[1] + '_a.bin', 'rb').read(); b = open(sys.argv[1] + '_b.bin', 'rb').read()
n = min(len(a), len(b)) // 16384; malos = 0; pixmal = pixtot = 0
for k in range(n):
    p1, m1 = mira(a[k * 16384:(k + 1) * 16384], -16, 88); p2, m2 = mira(b[k * 16384:(k + 1) * 16384], 88, 192)
    pixtot += p1 + p2; pixmal += m1 + m2; malos += (m1 + m2) > 0
print(sys.argv[1], 'cuadros', n, 'con algun sprite fuera de su silueta', malos, '(%.1f %%)' % (100 * malos / max(n, 1)), 'pixeles fuera', pixmal, 'de', pixtot)
