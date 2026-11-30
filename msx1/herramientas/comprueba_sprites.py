# Comprueba, en volcados (RAM + VRAM) tomados al acabar la vuelta, que cada sprite cae dentro de su
# silueta: todo pixel encendido de un sprite debe estar sobre un pixel a 0 del patron de la casilla
# (la figura en tiles es fondo AND mascara: donde va el dibujo hay ceros). Codigo propio, 12-11-2026.
# Uso: python comprueba_sprites.py prefijo [-v]   (lee prefijo_vN.ram / .vram)
import sys, glob, os
verb = '-v' in sys.argv
tot_pix = tot_mal = con_fallo = n = 0
for r in sorted(glob.glob(sys.argv[1] + '_v*.ram')):
    vram = open(r[:-4] + '.vram', 'rb').read(); n += 1
    def tile(x, y):
        f, c = y >> 3, x >> 3
        a = (f >> 3) * 0x800 + vram[0x1800 + f * 32 + c] * 8 + (y & 7)
        return (vram[a] >> (7 - (x & 7))) & 1
    pix = mal = 0; det = []
    for s in range(32):
        y, x, p, col = vram[0x1B00 + s * 4:0x1B00 + s * 4 + 4]
        if y == 0xD0: break
        if y >= 0xC0 and y < 0xE0: continue          # fuera de la pantalla
        y = (y + 1) if y < 0xE0 else y - 255
        if col & 0x80: x -= 32
        pa = 0x3800 + (p & 0xFC) * 8; m = 0; t = 0
        for j in range(16):
            for i in range(16):
                if (vram[pa + (i >> 3) * 16 + j] >> (7 - (i & 7))) & 1:
                    px, py = x + i, y + j
                    if 0 <= px < 256 and 0 <= py < 168:
                        t += 1; m += tile(px, py)
        pix += t; mal += m
        if m: det.append('plano %d x=%d y=%d patron %d: %d de %d' % (s, x, y, p, m, t))
    tot_pix += pix; tot_mal += mal; con_fallo += bool(mal)
    if mal and verb: print(os.path.basename(r), '; '.join(det))
print(sys.argv[1], 'volcados', n, 'pixeles de sprite', tot_pix, 'fuera de la silueta', tot_mal, 'volcados con fallo', con_fallo)
