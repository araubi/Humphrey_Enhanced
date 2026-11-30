# Sincronia sprite / mascara de Humphrey (g_sync.tcl: R#5 + VRAM en cada cuadro, cuando el barrido llega a
# su altura). Cuenta los pixeles de sus sprites (colores 12 y 15, y 10) que caen sobre un bit de patron a 1
# (no hay silueta debajo) y los cuadros en que pasa. Codigo propio, 24-11-2026. Uso: sincronia.py prefijo
import sys
for pre in sys.argv[1:]:
    import os
    if os.path.exists(pre + '_sync2.bin'):           # v1.19: R#5 y R#2 (dos tablas de nombres)
        d = open(pre + '_sync2.bin', 'rb').read(); T = 16386; H = 2
    else:
        d = open(pre + '_sync.bin', 'rb').read(); T = 16385; H = 1
    N = len(d) // T; malos = []; scr = 0; ant = None
    for k in range(N):
        r5 = d[k * T]; r2 = d[k * T + 1] if H == 2 else 6; v = d[k * T + H:(k + 1) * T]; NTB = (r2 & 15) * 0x400
        sat = v[0x1B80:0x1C00] if r5 & 1 else v[0x1B00:0x1B80]; m = n = 0
        for p in range(32):
            y, x, pat, col = sat[p * 4:p * 4 + 4]
            if y == 0xD0: break
            if (col & 15) not in (10, 12, 15): continue
            yy = (y + 1) & 255
            if yy >= 0xE0: yy -= 256
            xx = x - (32 if col & 0x80 else 0)
            if yy >= 192: continue
            for c in range(2):
                for r in range(16):
                    b = v[0x3800 + (pat & 0xFC) * 8 + c * 16 + r]
                    for q in range(8):
                        if not b & (0x80 >> q): continue
                        sx, sy = xx + c * 8 + q, yy + r
                        if not (0 <= sx < 256 and 0 <= sy < 168): continue
                        n += 1
                        nt = v[NTB + (sy // 8) * 32 + sx // 8]
                        if v[(sy // 64) * 0x800 + nt * 8 + (sy & 7)] & (0x80 >> (sx & 7)): m += 1
        if ant is not None and v[NTB] != ant: scr += 1
        ant = v[NTB]
        if n and m * 50 > n: malos.append((k, m, n))
    # rachas: 1-2 cuadros seguidos = fallo de sincronia; 3 o mas = Humphrey tapado por un enemigo (su
    # dibujo va en las casillas, encima de la silueta) o muriendo
    ks = [k for k, m, n in malos]; cortas = largas = 0; i = 0; ej = []
    while i < len(ks):
        j = i
        while j + 1 < len(ks) and ks[j + 1] == ks[j] + 1: j += 1
        if j - i + 1 <= 2: cortas += j - i + 1; ej.append(malos[i])
        else: largas += j - i + 1
        i = j + 1
    print('%s: cuadros %d, pasos de scroll %d | sprite fuera de la mascara 1-2 cuadros (sincronia): %d | 3 o mas seguidos (tapado por un enemigo): %d | %s'
          % (pre.split('/')[-1], N, scr, cortas, largas, ej[:8]))
