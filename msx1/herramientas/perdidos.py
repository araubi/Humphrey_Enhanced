# Sprites que se pierden por el limite de 4 por linea (etiqueta_bandas.bin de g_todo.tcl): cuenta los planos
# que pierden 8 lineas o mas en un cuadro, y cuantos de ellos estaban perdidos tambien en el cuadro anterior
# (misma posicion y color): esos no se turnan y se ve el hueco fijo. Codigo propio, 28-11-2026.
import sys, os
T = 16386
for pre in sys.argv[1:]:
    f = open(pre + '_bandas.bin', 'rb'); N = os.path.getsize(pre + '_bandas.bin') // (T * 7)
    ant = set(); tot = fijo = cuad = 0
    for k in range(N):
        f.seek(k * 7 * T); d = f.read(T); r5 = d[0]; v = d[2:]
        sat = v[0x1B80:0x1C00] if r5 & 1 else v[0x1B00:0x1B80]; sp = []
        for p in range(32):
            y, x, pat, col = sat[p * 4:p * 4 + 4]
            if y == 0xD0: break
            yy = (y + 1) & 255
            if yy >= 0xE0: yy -= 256
            if yy < 168: sp.append((yy, x, col & 15))
        per = {}
        for ln in range(168):
            for s in [s for s in sp if s[0] <= ln < s[0] + 16][4:]: per[s] = per.get(s, 0) + 1
        act = {s for s, n in per.items() if n >= 8}
        tot += len(act); fijo += len(act & ant); cuad += bool(act & ant); ant = act
    print('%s: cuadros %d | planos perdidos %d | perdidos dos cuadros seguidos (hueco fijo) %d, en %d cuadros' % (os.path.basename(pre), N, tot, fijo, cuad))
