# Genera fuentes/cargador.asm: el bloque "todo" de la cinta (85FCh-8822h), con comentarios.
# Codigo propio, 5-11-2026.
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
import z80dis
from z80dis import decode
from cas import bloques
B = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
blq = bloques(open(os.path.join(B, 'originales', 'fer.cas'), 'rb').read())[6]
ini, fin, exe = (int.from_bytes(blq[i:i + 2], 'little') for i in (0, 2, 4))
datos = blq[6:6 + fin - ini + 1]
m = bytearray(65536); m[ini:ini + len(datos)] = datos
BIOS = {0x000C: 'RDSLT', 0x0014: 'WRSLT', 0x0059: 'LDIRMV', 0x005C: 'LDIRVM', 0x00E1: 'TAPION',
        0x00E4: 'TAPIN', 0x00E7: 'TAPIOF', 0x00EA: 'TAPOON', 0x00ED: 'TAPOUT', 0x00F0: 'TAPOOF'}
z80dis.CALLN.update(BIOS)
L = {0x85FC: 'ENTRADA', 0x85FF: 'P1_RAM', 0x8606: 'P1_BIOS', 0x860D: 'P0_RAM', 0x8614: 'P0_BIOS',
     0x861D: 'BUSCA_RAM', 0x8634: 'PRUEBA_RAM', 0x8659: 'PON_SLOT', 0x86D2: 'INTERCAMBIA',
     0x86EA: 'HERRAMIENTA_1', 0x8701: 'HERRAMIENTA_2', 0x8715: 'HERRAMIENTA_3', 0x873E: 'HERRAMIENTA_4',
     0x8745: 'GRABA_CINTA', 0x878F: 'CARGA', 0x87FA: 'NADA'}
C = {0x85FC: 'BLOAD sin ,R: este JP no se usa (el BASIC hace DEFUSR=34703 = 878Fh)',
     0x861D: 'busca RAM en las paginas 1 y 0 y guarda su slot en F932h / F931h',
     0x86D2: 'intercambia 0000h-3FFFh con 4000h-7FFFh (las dos paginas en RAM)',
     0x86EA: 'herramientas de Zigurat para preparar el master: no se usan al cargar',
     0x8745: 'graba en cinta, sin cabecera, 4000h-E28Fh y luego la VRAM: la cinta se hizo con esto',
     0x878F: 'cargador de verdad (USR del BASIC)',
     0x8796: 'la pantalla de carga (8CA0h) pasa a la VRAM mientras se carga lo demas',
     0x87A5: 'bloque 7 sin cabecera: A290h bytes a 4000h-E28Fh (se pisa a si mismo con los mismos bytes)',
     0x87BF: 'los primeros 16 KB pasan a la RAM de la pagina 0 (intercambio)',
     0x87C8: 'bloque 8: 16 KB a 4000h, que es la VRAM del juego',
     0x87E2: '4000h -> VRAM 0000h, y otro intercambio: 4000h-7FFFh vuelve a tener el codigo',
     0x87F7: 'al juego, con la BIOS en la pagina 0',
     0x87FB: 'relleno con EI y despues memoria vieja del equipo de desarrollo'}
out = ['; Cargador "todo" de Humphrey (Zigurat, 1988): bloque 6 de la cinta, BLOAD en %04Xh-%04Xh.' % (ini, fin),
       '; Desensamblado propio (5-11-2026). Ensamblar: sjasmplus cargador.asm -> cargador.bin',
       '\toutput "cargador.bin"', '\torg 0%04Xh' % ini]
for v, n in BIOS.items(): out.append('%s\tequ 0%04Xh' % (n, v))
p = ini
while p < 0x87FB:
    if p == 0x8658: p += 1; continue
    ln, t, tg, _ = decode(m, p)
    for x in tg:
        if ini <= x < 0x87FB and x not in L: L[x] = 'L_%04X' % x
    p += ln
for v, n in L.items(): z80dis.NAMES[v] = n
z80dis.NAMES.update({0xF931: 'SLOT_P0', 0xF932: 'SLOT_P1', 0xFCC1: 'EXPTBL', 0xFCC5: 'SLTTBL'})
for v, n in (0xF931, 'SLOT_P0'), (0xF932, 'SLOT_P1'), (0xFCC1, 'EXPTBL'), (0xFCC5, 'SLTTBL'):
    out.append('%s\tequ 0%04Xh' % (n, v))
pc = ini; end = ini + len(datos)
while pc < end:
    if pc in L: out.append(L[pc] + ':')
    if pc >= 0x87FB:
        n = min(16, end - pc)
        out.append('\tdb %s\t; %04X%s' % (','.join(z80dis.h8(x) for x in m[pc:pc + n]), pc, ('  ' + C[pc]) if pc in C else ''))
        pc += n; continue
    if pc == 0x8658:
        out.append('VARIABLE:\n\tdb 00h\t\t\t\t; 8658  slot de prueba'); pc += 1; continue
    ln, t, _, _ = decode(m, pc)
    out.append('\t%-26s; %04X  %s%s' % (t, pc, ' '.join('%02X' % x for x in m[pc:pc + ln]), ('  ' + C[pc]) if pc in C else ''))
    pc += ln
txt = '\n'.join(out).replace('(8658h)', '(VARIABLE)')
os.makedirs(os.path.join(B, 'fuentes'), exist_ok=True)
open(os.path.join(B, 'fuentes', 'cargador.asm'), 'w', encoding='utf8').write(txt + '\n')
print('cargador.asm', len(out), 'lineas; exe', hex(exe))
