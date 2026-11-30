# Las dos tablas de sprites (A 1B00h, B 1B80h) deben llevar los mismos planos al acabar cada vuelta
# (etiqueta_refs.bin de g_todo.tcl). Si no, los sprites saltan de sitio en cuadros alternos (v1.21b: vueltas
# sin sitio para los atributos). Codigo propio, 28-11-2026. Uso: tablas_ab.py prefijo...
import sys, os
TR = 16394
for pre in sys.argv[1:]:
    R = open(pre + '_refs.bin', 'rb').read(); n = mal = 0
    for o in range(0, len(R) - TR + 1, TR):
        v = R[o + 10:o + TR]; n += 1
        def pl(b): return sorted(tuple(v[b + p * 4:b + p * 4 + 4]) for p in range(32) if v[b + p * 4] < 0xC0 or v[b + p * 4] >= 0xE0)
        if pl(0x1B00) != pl(0x1B80): mal += 1
    print('%s: vueltas %d, con las tablas A y B distintas %d' % (os.path.basename(pre), n, mal))
