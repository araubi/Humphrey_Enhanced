# Detalle de un cuadro del oraculo: casillas distintas de la referencia (P = patron, C = color) y sprites.
import sys, struct, bisect
sys.argv = [sys.argv[0]] + sys.argv[1:]
import importlib.util, os
T = 16386; TR = 16394
pre = sys.argv[1]; k = int(sys.argv[2])
d = open(pre + '_bandas.bin', 'rb').read(); R = open(pre + '_refs.bin', 'rb').read()
pubs = []; cuad = []
for l in open(pre + '_horas.txt'):
    a, t = l.split(); (pubs if a == 'P' else cuad).append(float(t))
refs = [(struct.unpack('<d', R[i:i + 8])[0], i) for i in range(0, len(R) - TR + 1, TR)]; rt = [r[0] for r in refs]
t = cuad[k] + 0.002; i = bisect.bisect_right(pubs, t) - 1; j = bisect.bisect_left(rt, pubs[i]); o = refs[j][1]
rv = R[o + 10:o + TR]; r2r = R[o + 9]
print('cuadro', k, 't', cuad[k], 'pub', pubs[i], 'hace %.1f ms' % ((cuad[k] - pubs[i]) * 1000), 'sig pub en %.1f ms' % ((pubs[i + 1] - cuad[k]) * 1000 if i + 1 < len(pubs) else -1), 'ref %.1f ms tras pub' % ((rt[j] - pubs[i]) * 1000))
for b in range(7):
    q = (k * 7 + b) * T; r5 = d[q]; r2 = d[q + 1]; v = d[q + 2:q + T]
    for f in range(b * 3, b * 3 + 3):
        for c in range(32):
            A = (f // 8) * 0x800 + v[(r2 & 15) * 0x400 + f * 32 + c] * 8; B = (f // 8) * 0x800 + rv[(r2r & 15) * 0x400 + f * 32 + c] * 8
            p = v[A:A + 8] != rv[B:B + 8]; cc = v[0x2000 + A:0x2008 + A] != rv[0x2000 + B:0x2008 + B]
            if p or cc: print('  fila %d col %d %s%s' % (f, c, 'P' if p else '', 'C' if cc else ''), end='')
    if b == 0:
        sat = v[0x1B80:0x1C00] if r5 & 1 else v[0x1B00:0x1B80]
        print(' sprites(y,x):', [(sat[p*4]+1, sat[p*4+1] - (32 if sat[p*4+3] & 0x80 else 0)) for p in range(32) if sat[p*4] < 0xC0][:16])
print()
