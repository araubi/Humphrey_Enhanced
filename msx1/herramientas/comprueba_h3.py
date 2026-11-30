# v1.18: Humphrey a tres colores. En cada volcado (RAM + VRAM al acabar la vuelta) los pixeles de sus
# sprites (colores 10, 12 y 15 de la tabla 1B00h) tienen que caer sobre la silueta negra de las casillas
# (bit de patron a 0 en la zona de juego). Cuenta pixeles de sprite sobre un bit a 1, los sprites por
# linea y los volcados con Humphrey a la vista. Codigo propio, 24-11-2026. Uso: comprueba_h3.py prefijo
import sys, glob
for pre in sys.argv[1:]:
    fs = sorted(glob.glob(pre + '_v*.vram')); con = mal = px_mal = px = 0; mx = 0; pas = 0
    for f in fs:
        v = open(f, 'rb').read(); sat = v[0x1B00:0x1B80]; lin = [0] * 192; m = 0; n = 0
        for p in range(32):
            y, x, pat, col = sat[p * 4:p * 4 + 4]
            if y == 0xD0: break
            if (col & 15) not in (10, 12, 15): continue
            yy = (y + 1) & 255
            if yy >= 0xE0: yy -= 256
            xx = x - (32 if col & 0x80 else 0)
            if yy >= 192: continue
            for r in range(16):
                if 0 <= yy + r < 192: lin[yy + r] += 1
            for c in range(2):
                for r in range(16):
                    b = v[0x3800 + (pat & 0xFC) * 8 + c * 16 + r]
                    for k in range(8):
                        if not b & (0x80 >> k): continue
                        sx, sy = xx + c * 8 + k, yy + r
                        if not (0 <= sx < 256 and 0 <= sy < 168): continue
                        n += 1
                        nt = v[0x1800 + (sy // 8) * 32 + sx // 8]
                        if v[(sy // 64) * 0x800 + nt * 8 + (sy & 7)] & (0x80 >> (sx & 7)): m += 1
        if n: con += 1
        px += n; px_mal += m; mal += 1 if m else 0; mx = max(mx, max(lin)); pas += 1 if max(lin) > 4 else 0
    print('%s: volcados %d, con Humphrey %d | con pixeles de sprite fuera de la silueta %d (%d de %d px) | max sprites por linea %d, volcados con mas de 4: %d'
          % (pre.split('/')[-1], len(fs), con, mal, px_mal, px, mx, pas))
