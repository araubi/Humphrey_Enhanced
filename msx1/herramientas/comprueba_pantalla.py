# Comprueba volcados (RAM + VRAM al acabar la vuelta, tras la tabla de nombres): lo que se ve en las
# filas 0-20 (tabla de nombres -> patron y color) debe ser lo que dice la lista de E330h, casilla a
# casilla en orden de pantalla. Vale para el scroll por tabla de nombres. Codigo propio, 8-11-2026.
# Uso: python comprueba_pantalla.py prefijo  (lee prefijo_vN.ram / .vram)
import sys, glob, os
total = 0
for r in sorted(glob.glob(sys.argv[1] + '_v*.ram')):
    ram = open(r, 'rb').read(); vram = open(r[:-4] + '.vram', 'rb').read()
    # v1.19: dos tablas de nombres (1800h y 1C00h): vale la que cuadre con ROFF8 (4FA1h) y NT_ROFF8
    def mal_base(base):
        n = 0
        for f in range(21):
            for c in range(32):
                if vram[base + f * 32 + c] != ((f & 7) * 32 + (c + ram[0x4FA1] // 8) % 32): n += 1
        return n
    base = min((0x1800, 0x1C00), key=mal_base)
    malp = malc = 0; nt0 = vram[base]
    for f in range(21):
        for c in range(32):
            sp = 0xE330 + f * 148 + c * 4
            e = ram[sp]; ptr = ram[sp + 2] | ram[sp + 3] << 8
            pat = bytes(ram[(ptr & 0xFF00) | ((ptr + i) & 0xFF)] for i in range(8))
            n = vram[base + f * 32 + c]; a = (f // 8) * 0x800 + n * 8
            if vram[a:a + 8] != pat: malp += 1
            if any(vram[0x2000 + a + i] != (e & 0xFB) for i in range(8)): malc += 1
    print(os.path.basename(r), 'tabla %04Xh' % base, 'nombre(0,0)=%02X' % nt0, 'patrones mal', malp, 'colores mal', malc)
    total += malp + malc
print('TOTAL MAL', total)
