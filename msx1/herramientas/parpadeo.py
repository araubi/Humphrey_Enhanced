# Parpadeo de sprites cuadro a cuadro (g_parpa*.tcl: R#5 + VRAM 1B00h-1BFFh a mitad de imagen). Simula el
# TMS9918: en cada linea solo salen los 4 primeros sprites (en orden de plano; Y = D0h corta la lista).
# Un plano «se pierde» si le faltan la mitad o mas de sus lineas. Para cada sprite perdido (misma X, Y y
# patron) mira cuantos cuadros seguidos sigue perdido: con el orden girando solo una vez por vuelta son
# varios (se ve desaparecer); alternando dos tablas cada cuadro, uno. Humphrey (color 12) no debe
# perderse nunca. Codigo propio, 22-11-2026. Uso: python parpadeo.py prefijo [...]
import sys
from collections import Counter
for pre in sys.argv[1:]:
    d = open(pre + '_sat.bin', 'rb').read(); N = len(d) // 257
    fr = []
    for k in range(N):
        r5 = d[k * 257]; sat = d[k * 257 + 1 + (128 if r5 & 1 else 0):][:128]
        planos = []
        for p in range(32):
            y, x, pat, col = sat[p * 4:p * 4 + 4]
            if y == 0xD0: break
            yy = y + 1 if y < 0xE0 else y - 255
            planos.append((p, yy, x - (32 if col & 0x80 else 0), pat, col & 15))
        cuenta = [0] * 192; perd = Counter(); tot = Counter()
        for p, yy, x, pat, col in planos:
            for l in range(yy, yy + 16):
                if 0 <= l < 192:
                    tot[p] += 1
                    if cuenta[l] >= 4: perd[p] += 1
                    cuenta[l] += 1
        perdidos = set(); hum = 0
        for p, yy, x, pat, col in planos:
            if tot[p] and perd[p] * 2 >= tot[p]:
                perdidos.add((yy, x, pat))
                if col == 12: hum += 1
        fr.append((perdidos, hum, r5))
    rachas = Counter(); total = 0; hums = 0
    for k, (pp, hum, r5) in enumerate(fr):
        hums += hum
        for s in pp:
            total += 1
            if k > 0 and s in fr[k - 1][0]: continue        # ya contado en su racha
            n = 1
            while k + n < N and s in fr[k + n][0]: n += 1
            rachas[n] += 1
    cambios = sum(1 for k in range(1, N) if fr[k][2] != fr[k - 1][2])
    nr = sum(rachas.values())
    media = sum(n * c for n, c in rachas.items()) / nr if nr else 0
    print('%s: cuadros %d, cambios de tabla %d | sprites perdidos (sprite-cuadro) %d, rachas %d, media %.2f cuadros, '
          'de 1 cuadro %d%%, de 3 o mas %d%% | Humphrey perdido %d' % (pre.split('/')[-1], N, cambios, total, nr, media,
          100 * rachas[1] // max(nr, 1), 100 * sum(c for n, c in rachas.items() if n >= 3) // max(nr, 1), hums))
