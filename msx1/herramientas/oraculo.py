# Oraculo general sprite / silueta (25-11-2026, codigo propio). Lee etiqueta_bandas.bin (g_todo.tcl: 7
# muestras de VRAM por cuadro, una por banda de 24 lineas). En cada banda simula el TMS9918 (4 sprites por
# linea, D0h corta) y cuenta los pixeles de sprite VISIBLES que caen sobre un bit de patron a 1 (sin silueta
# debajo). Agrupa por cuadro y por rachas: 1-2 cuadros = desfase; 3 o mas = fallo que se queda.
# Uso: oraculo.py prefijo [-v]
import sys
T = 16386
for pre in [a for a in sys.argv[1:] if a != '-v']:
    d = open(pre + '_bandas.bin', 'rb').read(); N = len(d) // (T * 7); cuadros = []
    for k in range(N):
        mal = tot = 0; det = {}
        for b in range(7):
            o = (k * 7 + b) * T; r5 = d[o]; r2 = d[o + 1]; v = d[o + 2:o + T]; NTB = (r2 & 15) * 0x400
            sat = v[0x1B80:0x1C00] if r5 & 1 else v[0x1B00:0x1B80]
            sp = []
            for p in range(32):
                y, x, pat, col = sat[p * 4:p * 4 + 4]
                if y == 0xD0: break
                yy = (y + 1) & 255
                if yy >= 0xE0: yy -= 256
                sp.append((yy, x - (32 if col & 0x80 else 0), pat & 0xFC, col & 15, p))
            for ln in range(b * 24, b * 24 + 24):
                vis = [s for s in sp if s[0] <= ln < s[0] + 16][:4]
                for yy, xx, pat, col, p in vis:
                    if col == 0: continue
                    r = ln - yy
                    for c in range(2):
                        bt = v[0x3800 + pat * 8 + c * 16 + r]
                        if not bt: continue
                        for q in range(8):
                            if bt & (0x80 >> q):
                                sx = xx + c * 8 + q
                                if 0 <= sx < 256:
                                    tot += 1
                                    nt = v[NTB + (ln // 8) * 32 + sx // 8]
                                    a = (ln // 64) * 0x800 + nt * 8 + (ln & 7); cc = v[0x2000 + a]
                                    cc = cc >> 4 if v[a] & (0x80 >> (sx & 7)) else cc & 15
                                    if cc > 1:      # debajo no hay negro (silueta)
                                        mal += 1; det[(p, col)] = det.get((p, col), 0) + 1
        cuadros.append((mal, tot, det))
    ks = [k for k, (m, t, _) in enumerate(cuadros) if m > 3]
    cortas = largas = 0; i = 0; rachas = []
    while i < len(ks):
        j = i
        while j + 1 < len(ks) and ks[j + 1] == ks[j] + 1: j += 1
        L = j - i + 1; rachas.append((ks[i], L, max(cuadros[q][0] for q in range(ks[i], ks[j] + 1))))
        if L <= 2: cortas += L
        else: largas += L
        i = j + 1
    print('%s: cuadros %d | con sprite fuera de silueta: %d (%.1f %%) | rachas de 1-2: %d cuadros; de 3 o mas: %d cuadros | pixeles fuera %d de %d'
          % (__import__('os').path.basename(pre), N, len(ks), 100.0 * len(ks) / max(N, 1), cortas, largas, sum(c[0] for c in cuadros), sum(c[1] for c in cuadros)))
    if '-v' in sys.argv:
        for k0, L, mx in rachas: print('  cuadro %d, %d seguidos, max %d px' % (k0, L, mx), cuadros[k0][2])
