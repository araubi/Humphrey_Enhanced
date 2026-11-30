# Busca cada trozo de cada version dentro de la imagen de referencia (cinta FERPECT) y cuenta
# diferencias. Codigo propio, 5-11-2026.
import sys, os, difflib
sys.path.insert(0, os.path.dirname(__file__))
from cas import bloques
from tsx import bloques as tsxb
import fat
B = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
O = os.path.join(B, 'originales')
f = bloques(open(os.path.join(O, 'fer.cas'), 'rb').read())
REF = {'RAM4000': f[7][:0xA290], 'VRAM': f[8][:0x4000], 'PANT': f[4][7:7 + 0x4000], 'CARGA': f[6][6:6 + 0x227]}


def localiza(x, nombre):
    res = []
    for k, r in REF.items():
        best = None
        for probe in range(0, min(len(x), 4096), 256):
            s = x[probe:probe + 24]
            if len(s) < 24 or len(set(s)) < 4: continue
            i = r.find(s)
            if i >= 0: best = i - probe; break
        if best is None: continue
        a0 = max(0, best); n = min(len(r), best + len(x)) - a0
        seg_r = r[a0:a0 + n]; seg_x = x[a0 - best:a0 - best + n]
        dif = [j for j in range(n) if seg_r[j] != seg_x[j]]
        base = 0x4000 if k == 'RAM4000' else 0
        res.append('%s %04X-%04X (%d bytes) difs=%d %s' % (k, base + a0, base + a0 + n - 1, n, len(dif),
                   ' '.join('%04X' % (base + a0 + j) for j in dif[:12])))
    print('  %-14s %6d  %s' % (nombre, len(x), ' | '.join(res) if res else 'sin coincidencias'))


if __name__ == '__main__':
    for fn in sorted(os.listdir(O)):
        p = os.path.join(O, fn); d = open(p, 'rb').read(); print(fn)
        if fn.endswith('.cas'):
            for i, b in enumerate(bloques(d)): localiza(b, 'blq%d' % i)
        elif fn.endswith('.tsx'):
            for i, b in enumerate(tsxb(d)[0]): localiza(b, 'blq%d' % i)
        elif fn.endswith('.dsk'):
            for n, at, sz, b in fat.leer(p)[1]: localiza(b, n)
        elif fn.endswith('.rom'):
            for i in range(0, len(d), 0x4000): localiza(d[i:i + 0x4000], 'banco%d' % (i // 0x4000))
