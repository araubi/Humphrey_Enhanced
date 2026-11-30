# perfil.py: reparto del tiempo del programa principal (PC muestreado en cada retrazado; trabajo/perfil_*.txt)
import re, bisect, collections, sys
syms = []
for l in open('fuentes/motor.sym'):
    m = re.match(r'(\S+?):?\s+EQU\s+0x([0-9A-Fa-f]+)', l.strip())
    if m and '.' not in m.group(1): syms.append((int(m.group(2), 16), m.group(1)))
syms.sort(); ad = [a for a, _ in syms]
pcs = [int(x) for x in open(sys.argv[1]).read().split()]
c = collections.Counter()
for p in pcs:
    i = bisect.bisect_right(ad, p) - 1
    c[syms[i][1] if p >= 0x4000 and i >= 0 else 'BIOS %04X' % (p & 0xFF00)] += 1
n = len(pcs); print(n, 'muestras')
for k, v in c.most_common(int(sys.argv[2]) if len(sys.argv) > 2 else 30): print('%5.1f%% %s' % (100 * v / n, k))
