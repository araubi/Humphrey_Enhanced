# Comprueba volcados (RAM + VRAM tomados al terminar VUELCA): la VRAM debe ser lo que el volcado
# completo original habria escrito a partir de la lista de E330h. Codigo propio, 5-11-2026.
# Uso: python comprueba_vram.py prefijo  (lee prefijo_vN.ram / .vram)
import sys, glob, os
mal_total = 0
for r in sorted(glob.glob(sys.argv[1] + '_v*.ram')):
    ram = open(r, 'rb').read(); vram = open(r[:-4] + '.vram', 'rb').read()
    sp = 0xE330; addr = 0x0000; malp = malc = celdas = 0
    while True:
        e, d = ram[sp], ram[sp + 1]; ptr = ram[sp + 2] | ram[sp + 3] << 8; sp += 4
        pat = ram[ptr:ptr + 8] if ptr + 8 <= 0x10000 else b''
        a = addr & 0x3FFF
        if vram[a:a + 8] != bytes(ptr and ram[(ptr & 0xFF00) | ((ptr + i) & 0xFF)] for i in range(8)): malp += 1
        col = e & 0xFB
        if any(vram[0x2000 + a + i] != col for i in range(8)) and any(vram[0x2000 + a + i] != e for i in range(8)): malc += 1
        celdas += 1
        addr = (addr & 0xFF00) | ((addr + 8) & 0xFF)
        if d in (0x88, 0x89): continue
        if d == 0x00: break
        sp += 12
        lo = ram[sp + 1]; hi = ram[sp + 5]; sp += 8
        addr = ((hi << 8) | lo) & 0x3FFF
    print(os.path.basename(r), 'celdas', celdas, 'patrones mal', malp, 'colores mal', malc)
    mal_total += malp + malc
print('TOTAL MAL', mal_total)
