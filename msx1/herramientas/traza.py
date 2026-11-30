# Desensamblado por recorrido del flujo (recursive descent) de la imagen de Humphrey 4000h-E28Fh.
# Genera un .asm para sjasmplus que reconstruye la imagen byte a byte. Codigo propio, 5-11-2026.
# Uso: python traza.py [notas.txt] > salida.asm
#   notas.txt: lineas  "code XXXX", "label XXXX nombre", "com XXXX texto", "tabla XXXX n" (n punteros
#   de codigo), "words XXXX n" (n palabras de datos), "bloque XXXX texto" (comentario de cabecera)
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
import z80dis
from z80dis import decode
from piezas import REF

INI, FIN = 0x4000, 0xE290
mem = bytearray(65536)
mem[INI:FIN] = REF['RAM4000']

BIOS = {0x000C: 'RDSLT', 0x0014: 'WRSLT', 0x001C: 'CALSLT', 0x0020: 'DCOMPR',
        0x0024: 'ENASLT', 0x0038: 'KEYINT', 0x0041: 'DISSCR', 0x0044: 'ENASCR', 0x0047: 'WRTVDP',
        0x004A: 'RDVRM', 0x004D: 'WRTVRM', 0x0050: 'SETRD', 0x0053: 'SETWRT', 0x0056: 'FILVRM',
        0x0059: 'LDIRMV', 0x005C: 'LDIRVM', 0x005F: 'CHGMOD', 0x0062: 'CHGCLR', 0x0066: 'NMI',
        0x0069: 'CLRSPR', 0x006C: 'INITXT', 0x006F: 'INIT32', 0x0072: 'INIGRP', 0x0075: 'INIMLT',
        0x007E: 'SETGRP', 0x0090: 'GICINI', 0x0093: 'WRTPSG', 0x0096: 'RDPSG', 0x009C: 'CHSNS',
        0x009F: 'CHGET', 0x00A2: 'CHPUT', 0x00C0: 'BEEP', 0x00C3: 'CLS', 0x00C6: 'POSIT',
        0x00D5: 'GTSTCK', 0x00D8: 'GTTRIG', 0x00E1: 'TAPION', 0x00E4: 'TAPIN', 0x00E7: 'TAPIOF',
        0x00EA: 'TAPOON', 0x00ED: 'TAPOUT', 0x00F0: 'TAPOOF', 0x0135: 'CHGSND', 0x0138: 'RSLREG',
        0x013B: 'WSLREG', 0x013E: 'RDVDP', 0x0141: 'SNSMAT', 0x0156: 'KILBUF', 0x0008: 'SYNCHR',
        0x0010: 'CHRGTR', 0x0018: 'OUTDO', 0x0028: 'GETYPR', 0x0030: 'CALLF'}
SYSV = {0xF3DB: 'CLIKSW', 0xF3E9: 'FORCLR', 0xF3EA: 'BAKCLR', 0xF3EB: 'BDRCLR', 0xFCA9: 'CSRSW',
        0xFD9A: 'H_KEYI', 0xFD9F: 'H_TIMI', 0xFC9E: 'JIFFY', 0xFBE5: 'NEWKEY', 0xF3DF: 'RG0SAV',
        0xF3E0: 'RG1SAV', 0xF3E7: 'RG8SAV', 0xFFE7: 'RG8SAV2', 0xF931: 'SLOT_RAM_P0', 0xF932: 'SLOT_RAM_P1',
        0xFCC1: 'EXPTBL', 0xFCC5: 'SLTTBL', 0xF3AE: 'LINL40', 0xF3AF: 'LINL32', 0xFC9F: 'JIFFY_H',
        0xFBEB: 'NEWKEY8', 0xFCAB: 'CAPST', 0xF3F8: 'PUTPNT', 0xF3FA: 'GETPNT', 0xFC48: 'BOTTOM'}
PORTS = {0x98: 'VDP_DATA', 0x99: 'VDP_CTRL', 0xA0: 'PSG_REG', 0xA1: 'PSG_WR', 0xA2: 'PSG_RD',
         0xA8: 'PPI_A', 0xA9: 'PPI_B', 0xAA: 'PPI_C', 0xAB: 'PPI_CTRL'}

entradas = [0x4000]
labels = {}; coms = {}; bloques = {}; tablas = []; words = []; forzar_datos = set()
notas = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), '..', 'notas.txt')
if os.path.exists(notas):
    for ln in open(notas, encoding='utf-8-sig'):
        ln = ln.rstrip('\n')
        if not ln.strip() or ln.startswith('#'): continue
        k, a, *r = ln.split(' ', 2)
        a = int(a, 16); r = r[0] if r else ''
        if k == 'code': entradas.append(a)
        elif k == 'label': labels[a] = r.strip()
        elif k == 'com': coms[a] = r
        elif k == 'bloque': bloques.setdefault(a, []).append(r)
        elif k == 'tabla': tablas.append((a, int(r)))
        elif k == 'words': words.append((a, int(r)))
        elif k == 'jptabla': entradas.extend(a + 3 * i for i in range(int(r)))

COB = os.path.join(os.path.dirname(__file__), '..', 'trabajo', 'capturas', 'cobertura.txt')
if os.path.exists(COB): entradas += [int(x) for x in open(COB).read().split()]
for a, n in tablas:
    for i in range(n): entradas.append(mem[a + 2 * i] | mem[a + 2 * i + 1] << 8)

codigo = {}            # direccion -> (len, texto, destinos)
refs = {}              # destino -> set(origen)
INLINE = {0x54AA: None, 0x50FF: None, 0x4AFB: 10}   # datos detras del CALL: B bytes (None) o fijos
cadenas = {}                # direccion -> longitud de la cadena en linea
teclas = set()              # cadenas que son pares (mascara, fila) de teclas
pend = list(entradas)
while pend:
    pc = pend.pop(); ultb = None
    while INI <= pc < FIN and pc not in codigo:
        ln, t, tg, sq = decode(mem, pc)
        if any((pc + i) in codigo for i in range(1, ln)): break
        codigo[pc] = (ln, t, tg)
        for x in tg:
            refs.setdefault(x, set()).add(pc)
            if INI <= x < FIN: pend.append(x)
        if not sq: break
        if mem[pc] == 0x06: ultb = mem[pc + 1]
        if mem[pc] == 0xCD and tg and tg[0] in INLINE and (ultb or INLINE[tg[0]]):
            n = INLINE[tg[0]] or ultb; cadenas[pc + 3] = n; teclas.add(pc + 3) if tg[0] == 0x4AFB else None; pc += 3 + n; ultb = None; continue
        pc += ln
ocupado = set()
for a, (ln, _, _) in codigo.items(): ocupado.update(range(a, a + ln))

# referencias a datos (ld rr,nn / ld a,(nn) ...) para poner etiquetas
import re
for a, (ln, t, tg) in codigo.items():
    for m in re.finditer(r'([0-9A-F]{4,5})h', t):
        v = int(m.group(1), 16)
        par = t[max(0, m.start() - 2):m.start()].endswith('(') or t[max(0, m.start() - 1):m.start()] == '('
        if INI <= v < FIN or (FIN <= v < 0xF380) or (v >= 0xF380 and par): refs.setdefault(v, set()).add(a)
for a, n in tablas:
    for i in range(n):
        v = mem[a + 2 * i] | mem[a + 2 * i + 1] << 8; refs.setdefault(v, set()).add(a)


def nombre(v):
    if v in labels: return labels[v]
    if v in SYSV: return SYSV[v]
    if INI <= v < FIN and v in refs:
        return ('L_%04X' if v in codigo else 'D_%04X') % v
    return None


# etiquetas para el desensamblador
for v in set(refs) | set(labels):
    n = nombre(v)
    if n: z80dis.NAMES[v] = n
for v, n in BIOS.items(): z80dis.CALLN[v] = n
for v, n in SYSV.items(): z80dis.NAMES[v] = n

print('; Humphrey (c) 1988 Zigurat Software / Made in Spain. Programa y graficos: J. Granados.')
print('; Desensamblado de la imagen 4000h-E28Fh cargada por la cinta original (bloque 7 de la .cas).')
print('; Generado por herramientas/traza.py con notas.txt (codigo propio, 5-11-2026).')
print('; Ensamblar: sjasmplus humphrey.asm  -> humphrey.bin identico al bloque de la cinta.')
print('\tIFNDEF TURBO\n\toutput "humphrey.bin"\n\tENDIF\n\torg 4000h')
# equ de variables fuera de la imagen
ext = sorted(v for v in refs if not (INI <= v < FIN) and v not in BIOS and v not in SYSV and v >= 0xE290)
for v in ext:
    n = labels.get(v, 'V_%04X' % v); z80dis.NAMES[v] = n
    print('%s\tequ 0%04Xh' % (n, v))
# volver a generar textos con los nombres nuevos
for a in list(codigo):
    ln, t, tg, _ = decode(mem, a); codigo[a] = (ln, t, tg)
for v in sorted(set(list(BIOS) + list(SYSV))):
    nm = BIOS.get(v) if v < 0x200 else SYSV.get(v)
    used = any(re.search(r'\b%s\b' % re.escape(nm), c[1]) for c in codigo.values())
    if used: print('%s\tequ 0%04Xh' % (BIOS.get(v) or SYSV.get(v), v))
wordset = {}
for a, n in words + tablas:
    for i in range(n): wordset[a + 2 * i] = True


def com(a, t):
    c = coms.get(a, '')
    m = re.search(r'\((0?[0-9A-F]{2,3})h\)', t)
    if ('out' in t or 'in a' in t) and m and int(m.group(1), 16) in PORTS:
        c = (c + ' ' if c else '') + '[' + PORTS[int(m.group(1), 16)] + ']'
    return ('\t; ' + c) if c else ''


pc = INI
out = []
while pc < FIN:
    for b in bloques.get(pc, []): out.append(';' + ('-' * 90) + '\n; ' + b)
    lab = nombre(pc)
    if pc in codigo:
        ln, t, _ = codigo[pc]
        out.append(('%s:\n' % lab if lab else '') + '\t%-26s; %04X  %s%s' % (
            t, pc, ' '.join('%02X' % x for x in mem[pc:pc + ln]), com(pc, t)))
        pc += ln
        continue
    if pc in cadenas:
        n = cadenas[pc]; s = mem[pc:pc + n]; i = 0; txt = ''
        if pc in teclas:
            out.append(('%s:\n' % lab if lab else '') + '\tdb %s\t; %04X teclas (mascara,fila): derecha, izquierda, abajo, arriba, salto' % (','.join(z80dis.h8(x) for x in s), pc)); pc += n; continue
        while i < n:
            c = s[i]
            if c == 0x16 and i + 2 < n: txt += '{pos %d,%d}' % (s[i + 1], s[i + 2]); i += 3; continue
            if c in (0x10, 0x11, 0x13) and i + 1 < n: txt += '{%s %d}' % ({0x10: 'color', 0x11: 'c11', 0x13: 'c13'}[c], s[i + 1]); i += 2; continue
            txt += chr(c) if 0x41 <= c <= 0x5A else ' ' if c == 0x5C else '/' if c == 0x5D else chr(c - 0x60) if 0x90 <= c <= 0x99 else '<%02X>' % c
            i += 1
        out.append(('%s:\n' % lab if lab else '') + '\tdb %s\t; %04X cadena: %s' % (','.join(z80dis.h8(x) for x in s), pc, txt))
        pc += n; continue
    if pc in wordset:
        v = mem[pc] | mem[pc + 1] << 8
        out.append(('%s:\n' % lab if lab else '') + '\tdw %-23s; %04X%s' % (z80dis.h16(v), pc, ('\t; ' + coms[pc]) if pc in coms else ''))
        pc += 2; continue
    # datos: hasta 16 bytes o hasta la siguiente etiqueta / codigo
    st = pc; buf = []
    while pc < FIN and pc not in codigo and pc not in wordset and len(buf) < 16 and (pc == st or (nombre(pc) is None and pc not in bloques and pc not in coms)):
        buf.append(mem[pc]); pc += 1
    txt = ''.join(chr(c) if 32 <= c < 127 else '.' for c in buf)
    out.append(('%s:\n' % lab if lab else '') + '\tdb %s\t; %04X %s%s' % (','.join(z80dis.h8(x) for x in buf), st, txt, ('  ' + coms[st]) if st in coms else ''))
print('\n'.join(out))
# etiquetas usadas que caen dentro de una instruccion o linea de datos (codigo automodificado)
texto = '\n'.join(out)
emitidas = set(re.findall(r'^(\w+):', texto, re.M))
usadas = set(re.findall(r'\b([A-Za-z_][A-Za-z0-9_]*)\b', '\n'.join(l.split(';')[0] for l in out)))
print('; etiquetas dentro de instrucciones (operandos que el programa modifica)')
for v, n in sorted(z80dis.NAMES.items()):
    if INI <= v < FIN and n in usadas and n not in emitidas:
        print('%s\tequ 0%04Xh' % (n, v))

[sys.stderr.write('jp-indirecto %04X\n' % a) for a,(l,tx,_) in sorted(codigo.items()) if tx.startswith('jp (')]
import json; json.dump({'codigo': sorted(ocupado | set(x for a, n in cadenas.items() for x in range(a, a + n)))}, open(os.path.join(os.path.dirname(__file__), '..', 'trabajo', 'cobertura.json'), 'w'))
sys.stderr.write('codigo: %d bytes en %d instrucciones; entradas %d\n' % (len(ocupado), len(codigo), len(entradas)))









