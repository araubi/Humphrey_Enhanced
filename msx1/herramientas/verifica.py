# Comprobacion del .asm sin ensamblador: resuelve las etiquetas, vuelve a desensamblar los bytes de
# la imagen original y compara instruccion a instruccion; los db se comparan byte a byte y se
# comprueba que las direcciones son seguidas. Codigo propio, 5-11-2026.
# Uso: python verifica.py fuente.asm imagen.bin direccion_inicial_hex
import sys, re, os
sys.path.insert(0, os.path.dirname(__file__))
import z80dis
from z80dis import decode

asm, binf, org = sys.argv[1], sys.argv[2], int(sys.argv[3], 16)
img = open(binf, 'rb').read()
mem = bytearray(65536); mem[org:org + len(img)] = img
lines = open(asm, encoding='utf8').read().split('\n')
sym = {}
for ln in lines:
    m = re.match(r'^(\w+)\s+equ\s+([0-9A-F]+)h', ln)
    if m: sym[m.group(1)] = int(m.group(2), 16)
pend = []
for ln in lines:
    m = re.match(r'^(\w+):$', ln)
    if m: pend.append(m.group(1)); continue
    m = re.search(r';\s*([0-9A-F]{4})\b', ln)
    if m and ln.startswith('\t') and not ln.strip().startswith(';') and not ln.strip().startswith(('output', 'org')):
        for p in pend: sym[p] = int(m.group(1), 16)
        pend = []


def num(v): return z80dis.h16(v)


z80dis.NAMES.clear(); z80dis.CALLN.clear()
err = 0; pc = None; n = 0
for ln in lines:
    if not ln.startswith('\t') or ln.strip().startswith(('output', 'org', ';')): continue
    code = ln.split(';')[0].strip(); m = re.search(r';\s*([0-9A-F]{4})\b', ln)
    if not m: continue
    a = int(m.group(1), 16)
    if pc is not None and a != pc: print('salto de direccion %04X -> %04X' % (pc, a)); err += 1
    if code.startswith(('db ', 'dw ')):
        vals = [x.strip() for x in code[3:].split(',')]
        if code.startswith('db '):
            bs = [int(x[:-1], 16) for x in vals]
        else:
            bs = []
            for x in vals:
                v = sym[x] if x in sym else int(x[:-1], 16); bs += [v & 255, v >> 8]
        if bytes(bs) != bytes(mem[a:a + len(bs)]): print('datos distintos en %04X' % a); err += 1
        pc = a + len(bs); n += 1; continue
    ln_, t, _, _ = decode(mem, a)
    sust = re.sub(r'\b([A-Za-z_]\w*)\b', lambda mm: num(sym[mm.group(1)]) if mm.group(1) in sym else mm.group(1), code)
    if sust != t: print('%04X: "%s" -> "%s" pero los bytes dicen "%s"' % (a, code, sust, t)); err += 1
    pc = a + ln_; n += 1
print('%d lineas comprobadas, %d errores, fin en %04X (imagen hasta %04X)' % (n, err, pc, org + len(img)))
