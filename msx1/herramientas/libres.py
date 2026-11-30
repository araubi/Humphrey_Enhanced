# Bytes libres en cada hueco de codigo: lee las lineas "ASSERT FIN_x <= limite" de los fuentes y los
# valores del .sym de sjasmplus. Idea del build de Westen House EX (Santi Ontanon). Codigo propio, 21-11-2026.
# Uso: python libres.py fichero.sym fuente.asm [...]
import re, sys
sym = {}
for l in open(sys.argv[1]):
    m = re.match(r'^([\w.]+):\s+EQU\s+0x([0-9A-Fa-f]+)', l)
    if m: sym[m.group(1)] = int(m.group(2), 16)
def val(e):
    e = re.sub(r'\b0?([0-9A-Fa-f]+)h\b', lambda m: str(int(m.group(1), 16)), e)
    e = re.sub(r'[A-Za-z_][\w.]*', lambda m: str(sym[m.group(0)]) if m.group(0) in sym else 'None', e)
    try: return eval(e)
    except Exception: return None
filas = []
for f in sys.argv[2:]:
    for l in open(f, encoding='utf8'):
        m = re.match(r'^\s*ASSERT\s+(FIN_\w+)\s*<=\s*([^;]+)', l)
        if not m or m.group(1) not in sym: continue
        lim = val(m.group(2).strip())
        if lim is None: continue
        fin = sym[m.group(1)]
        if (m.group(1), lim) in [(a, c) for a, b, c, d in filas]: continue
        if fin > lim + 0x2000: continue      # ASSERT de la otra version (otro hueco)
        filas.append((m.group(1), fin, lim, f.replace(chr(92), '/').split('/')[-1]))
# un hueco = un limite; lo ocupado es el FIN mas alto que cae dentro (el codigo puede seguir en un FIN
# anterior con ORG FIN_x). Los FIN por encima del limite son de la otra version.
huecos = {}
for n, fin, lim, f in filas:
    if fin <= lim and (lim not in huecos or fin > huecos[lim][1]): huecos[lim] = (n, fin, f)
print('%-12s %-6s %-6s %6s  %s' % ('ultimo FIN', 'fin', 'limite', 'libres', 'fuente'))
for lim, (n, fin, f) in sorted(huecos.items(), key=lambda x: x[0] - x[1][1]):
    print('%-12s %04Xh  %04Xh  %6d  %s' % (n, fin, lim, lim - fin, f))
print('total libre: %d bytes en %d huecos' % (sum(l - v[1] for l, v in huecos.items()), len(huecos)))
