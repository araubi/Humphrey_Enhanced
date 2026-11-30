# Ensambla fuentes/turbo.asm con miniasm (sin sjasmplus) y hace trabajo/Humphrey_turbo.cas.
# Codigo propio, 5-11-2026. Uso: python turbo_mini.py
import os, sys, re
sys.path.insert(0, os.path.dirname(__file__))
import miniasm
from cas import bloques
B = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
F = os.path.join(B, 'fuentes')


def lee(p):
    out = []
    for ln in open(p, encoding='utf-8-sig').read().split('\n'):
        s = ln.split(';')[0].strip().lower()
        m = re.match(r'include\s+"([^"]+)"', s)
        if m: out += lee(os.path.join(os.path.dirname(p), m.group(1))); continue
        if s.startswith(('ifndef', 'endif', 'assert', 'output', 'device', 'define', 'savebin')): continue
        out.append(ln)
    return out


sym = {}
res = miniasm.ensambla('\n'.join(lee(os.path.join(F, 'turbo.asm'))), sym)
img = bytearray(0x10000)
for a, b in res: img[a:a + len(b)] = b
for ln in open(os.path.join(F, 'turbo.asm'), encoding='utf-8-sig'):
    m = re.match(r'\s+ASSERT\s+(\w+)\s*<=\s*(\w+)', ln)
    if m: v = sym[m.group(1)]; lim = miniasm.evalexp(m.group(2), sym, 0); print('%s %04X <= %04X %s' % (m.group(1), v, lim, 'ok' if v <= lim else 'NO CABE')); assert v <= lim
bin_ = bytes(img[0x4000:0xE290])
open(os.path.join(B, 'trabajo', 'humphrey_turbo.bin'), 'wb').write(bin_)
cas = bytearray(open(os.path.join(B, 'originales', 'fer.cas'), 'rb').read())
CAB = bytes.fromhex('1fa6debacc137d74')
pos = [i for i in range(0, len(cas), 8) if cas[i:i + 8] == CAB]
cas[pos[7] + 8:pos[7] + 8 + len(bin_)] = bin_
open(os.path.join(B, 'trabajo', 'Humphrey_turbo.cas'), 'wb').write(cas)
open(os.path.join(B, 'trabajo', 'turbo.sym'), 'w').write('\n'.join('%s %04X' % (k, v) for k, v in sorted(sym.items()) if isinstance(v, int)))
print('fin VUELCA_T (ret) en', '%04X' % sym['VUELCA_T.fin_fila'])
