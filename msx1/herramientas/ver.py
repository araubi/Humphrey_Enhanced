# Muestra el .asm entre dos direcciones (compacto). Codigo propio, 5-11-2026.
import re, sys
a, b = int(sys.argv[2], 16), int(sys.argv[3], 16); lab = None
for ln in open(sys.argv[1], encoding='utf8'):
    ln = ln.rstrip('\n')
    m = re.match(r'^(\w+):$', ln)
    if m: lab = m.group(1); continue
    m = re.search(r'; ([0-9A-F]{4})[ ]', ln)
    if not m: continue
    x = int(m.group(1), 16)
    if a <= x <= b:
        if lab: print(lab + ':')
        t = ln.split(';')[0].strip(); rest = ln.split(';', 2)
        extra = rest[2].strip() if len(rest) > 2 else ''
        if t.startswith('db') and 'cadena' not in ln: t = t[:70]
        print('  %s %s%s' % (m.group(1), t, ('  ;' + extra) if extra else ''))
    lab = None
