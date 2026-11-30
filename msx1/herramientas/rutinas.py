# Resumen de rutinas: destino de CALL, quien la llama, BIOS/puertos que usa y a que llama.
# Lee el .asm generado por traza.py. Codigo propio, 5-11-2026.
import re, sys
lines = open(sys.argv[1], encoding='utf8').read().split('\n')
cur = None; info = {}; callers = {}
for ln in lines:
    m = re.match(r'^(L_[0-9A-F]{4}|[A-Za-z_][A-Za-z0-9_]*):$', ln)
    if m: lab = m.group(1); continue
    m = re.match(r'^\t(\S[^;]*?)\s*; ([0-9A-F]{4})  ', ln)
    if not m: continue
    t, a = m.group(1).strip(), m.group(2)
    c = re.match(r'call (?:\w+,)?(\w+)', t)
    if c: callers.setdefault(c.group(1), []).append(a)
targets = set(callers)
# recorrer otra vez agrupando por rutina (desde etiqueta que es destino de call hasta la siguiente)
cur = None
for ln in lines:
    m = re.match(r'^(\w+):$', ln)
    if m and m.group(1) in targets: cur = m.group(1); info[cur] = {'n': 0, 'usa': set(), 'llama': [], 'vars': set()}; continue
    m = re.match(r'^\t(\S[^;]*?)\s*; ([0-9A-F]{4})  ', ln)
    if not m or not cur: continue
    t = m.group(1); d = info[cur]; d['n'] += 1
    c = re.match(r'call (?:\w+,)?(\w+)', t)
    if c and c.group(1) not in d['llama']: d['llama'].append(c.group(1))
    for x in re.findall(r'\b([A-Z][A-Z0-9_]{3,})\b', t):
        if not x.startswith(('L_', 'D_', 'V_')): d['usa'].add(x)
    if re.search(r'(out|in) ', t): d['usa'].add(t.split(';')[0].strip())
    for x in re.findall(r'\((D_[0-9A-F]{4}|V_[0-9A-F]{4})\)', t): d['vars'].add(x)
for k in sorted(info):
    d = info[k]
    print('%s n=%d de:%s llama:%s usa:%s vars:%s' % (k, d['n'], ','.join(callers.get(k, [])[:6]), ','.join(d['llama'][:10]),
          ','.join(sorted(d['usa'])), ','.join(sorted(d['vars'])[:10])))
