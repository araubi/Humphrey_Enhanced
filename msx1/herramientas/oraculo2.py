# Oraculo de coherencia (25-11-2026, codigo propio). Con g_todo.tcl: cada cuadro, 7 muestras de la VRAM (una
# por banda de 24 lineas); cada vuelta, la VRAM final (referencia) y la hora de la publicacion (sprites +
# cambio de tabla). Un cuadro es coherente si TODO lo que ensena (casillas y sprites) es de la misma vuelta:
# la ultima publicada antes de empezar el cuadro. Cuenta, por cuadro, las casillas que ensenan otra cosa que
# la referencia de esa vuelta (solo el patron, y solo las casillas que pisa algun sprite: silueta vieja con
# sprite nuevo o al reves; el color y el fondo pueden ir antes, no tienen que coincidir con nada) y los planos de
# sprite distintos. Rachas de 1-2 cuadros = desfase; de 3 o mas = algo que se queda mal.
# Uso: oraculo2.py prefijo [-v]
import sys, struct, os, bisect
T = 16386; TR = 16394
def celdas(v, r2, f0):
    NTB = (r2 & 15) * 0x400; o = []
    for f in range(f0, f0 + 3):
        for c in range(32):
            a = (f // 8) * 0x800 + v[NTB + f * 32 + c] * 8
            o.append(v[a:a + 8])
    return o
def planos(v, r5, l0, dx=0):
    sat = v[0x1B80:0x1C00] if r5 & 1 else v[0x1B00:0x1B80]; o = []
    for p in range(32):
        y, x, pat, col = sat[p * 4:p * 4 + 4]
        if y == 0xD0: break
        yy = (y + 1) & 255
        if yy >= 0xE0: yy -= 256
        if yy + 16 <= l0 or yy >= l0 + 24 or yy >= 168: continue
        X = x - (32 if col & 0x80 else 0) + dx
        if X <= -16 or X > 255: continue                # fuera (o casi): no se ve
        o.append((yy, X, col & 15, v[0x3800 + (pat & 0xFC) * 8:0x3820 + (pat & 0xFC) * 8]))
    return sorted(o)
def cerca(v, r5, dx=0):
    # casillas (fila, columna) que toca algun sprite, con 8 px de margen
    sat = v[0x1B80:0x1C00] if r5 & 1 else v[0x1B00:0x1B80]; o = set()
    for p in range(32):
        y, x, pat, col = sat[p * 4:p * 4 + 4]
        if y == 0xD0: break
        yy = (y + 1) & 255
        if yy >= 0xE0: yy -= 256
        if yy >= 168: continue
        X = x - (32 if col & 0x80 else 0) + dx
        for f in range(yy // 8, (yy + 15) // 8 + 1):
            for c in range(X // 8, (X + 15) // 8 + 1): o.add((f, c))
    return o
for pre in [a for a in sys.argv[1:] if a != '-v']:
    d = open(pre + '_bandas.bin', 'rb').read(); R = open(pre + '_refs.bin', 'rb').read()
    pubs = []; cuad = []
    for l in open(pre + '_horas.txt'):
        k, t = l.split(); (pubs if k == 'P' else cuad).append(float(t))
    refs = [(struct.unpack('<d', R[i:i + 8])[0], i) for i in range(0, len(R) - TR + 1, TR)]
    rt = [r[0] for r in refs]
    N = min(len(d) // (T * 7), len(cuad)); res = []; sinref = 0; pasos = 0
    for k in range(N):
        t = cuad[k] + 0.002                     # la publicacion va en el retrazado de este cuadro
        i = bisect.bisect_right(pubs, t) - 1
        if i < 0: res.append(None); continue
        j = bisect.bisect_left(rt, pubs[i])     # primera referencia tras esa publicacion
        if j >= len(refs) or (i + 1 < len(pubs) and rt[j] > pubs[i + 1]): res.append(None); sinref += 1; continue
        o = refs[j][1]; rv = R[o + 10:o + TR]; r2r = R[o + 9]
        mc = ms = mf = 0; filas = set()
        q0 = k * 7 * T
        if d[q0 + 1] != r2r and i + 1 < len(pubs) and False: pass
        # primer cuadro de un paso de scroll (v1.20): la tabla de nombres ya ha cambiado y la publicacion
        # aun no; debe verse la vuelta ANTERIOR corrida una columna (casillas y sprites), salvo los bordes
        paso = 0
        if d[q0 + 1] != r2r:
            best = None
            for sh in (1, -1):
                n = 0
                for b in range(7):
                    q = (k * 7 + b) * T; a = celdas(d[q + 2:q + T], d[q + 1], b * 3); e = celdas(rv, r2r, b * 3)
                    for f in range(3):
                        for c in range(1, 31):
                            if 0 <= c + sh < 32 and a[f * 32 + c] != e[f * 32 + c + sh]: n += 1
                if best is None or n < best[0]: best = (n, sh)
            paso = best[1]
        for b in range(7):
            q = (k * 7 + b) * T; r5 = d[q]; r2 = d[q + 1]; v = d[q + 2:q + T]
            a = celdas(v, r2, b * 3); e = celdas(rv, r2r, b * 3)
            if paso:
                for f in range(3):
                    for c in range(1, 31):
                        if 0 <= c + paso < 32 and a[f * 32 + c] != e[f * 32 + c + paso]:
                            if (b * 3 + f, c) in cerca(v, r5): mc += 1; filas.add(b * 3 + f)
                            else: mf += 1
                if planos(v, r5, b * 24) != planos(rv, r5, b * 24, -8 * paso): ms += 1
                continue
            z = cerca(v, r5) | cerca(rv, r5)
            for n in range(96):
                if a[n] != e[n]:
                    if (b * 3 + n // 32, n % 32) in z: mc += 1; filas.add(b * 3 + n // 32)
                    else: mf += 1
            if planos(v, r5, b * 24) != planos(rv, r5, b * 24): ms += 1
        if paso: pasos += 1
        res.append((mc, ms, sorted(filas), mf))
    val = [(k, r) for k, r in enumerate(res) if r is not None]
    malc = [k for k, r in val if r[0]]; mals = [k for k, r in val if r[1]]
    def rachas(ks):
        o = []; i = 0
        while i < len(ks):
            j = i
            while j + 1 < len(ks) and ks[j + 1] == ks[j] + 1: j += 1
            o.append((ks[i], j - i + 1)); i = j + 1
        return o
    rc = rachas(malc)
    print('%s: cuadros %d (sin referencia %d), vueltas %d, pasos de scroll en dos cuadros %d | cuadros con casillas DE FIGURA de otra vuelta: %d (%.1f %%), casillas %d (de fondo, sin importancia: %d); rachas 1-2: %d, de 3+: %d (la mas larga %d) | cuadros con sprites de otra vuelta: %d'
          % (os.path.basename(pre), len(val), sinref, len(pubs), pasos, len(malc), 100.0 * len(malc) / max(1, len(val)), sum(res[k][0] for k in malc), sum(r[3] for k, r in val),
             sum(1 for a, L in rc if L <= 2), sum(1 for a, L in rc if L > 2), max([L for a, L in rc] + [0]), len(mals)))
    if '-v' in sys.argv:
        for a, L in rc: print('  cuadro %d x%d: casillas %s filas %s' % (a, L, [res[q][0] for q in range(a, a + L)][:8], res[a][2]))
        print('  sprites:', rachas(mals)[:40])
