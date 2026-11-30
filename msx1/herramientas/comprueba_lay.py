# v1.15: en volcados (RAM + VRAM), cada grupo de sprites de enemigo o mosca tiene que llevar todo el
# dibujo de su cuadro (mismos pixeles encendidos que el grafico) aunque use 1, 2 o 3 sprites, y los
# sprites escondidos no pueden tener dibujo. Codigo propio, 22-11-2026. Uso: python comprueba_lay.py prefijo
import sys, glob
from collections import Counter
mal = tot = 0; usados = Counter()
for r in sorted(glob.glob(sys.argv[1] + '_v*.ram')):
    ram = open(r, 'rb').read(); v = open(r[:-4] + '.vram', 'rb').read()
    grupos = {}
    sat = [tuple(v[0x1B00 + s * 4:0x1B04 + s * 4]) for s in range(32)]
    s = 0
    while s <= 28:                       # grupos de 4 planos seguidos con patrones p, p+4, p+8, p+12
        q = [sat[s + i] for i in range(4)]
        if all(q[i][2] == q[0][2] + 4 * i for i in range(4)) and q[0][2] % 16 == 0 and any(y != 0xD1 for y, x, p, c in q):
            grupos[q[0][2] >> 4] = [(y, x, p, s + i) for i, (y, x, p, c) in enumerate(q)]; s += 4
        else: s += 1
    for g, spr in grupos.items():
        ptr = ram[0xF424 + g * 2] | ram[0xF425 + g * 2] << 8
        if 0xC3FC <= ptr < 0xCE7C: w = 4 if (ptr - 0xC3FC) % 0x2A0 in (0x90, 0x1E0) else 3
        elif 0x927C <= ptr < 0xB43C or ptr in (0xC1BC, 0xC24C): w = 3
        else: continue
        arte = sum(bin(ram[ptr + i * 2 + 1]).count('1') for i in range(w * 24))
        vis = sum(sum(bin(v[0x3800 + (p & 0xFC) * 8 + i]).count('1') for i in range(32)) for y, x, p, s in spr if y != 0xD1)
        esc = sum(sum(bin(v[0x3800 + (p & 0xFC) * 8 + i]).count('1') for i in range(32)) for y, x, p, s in spr if y == 0xD1)
        visibles = sum(1 for y, x, p, s in spr if y != 0xD1)
        if any(0xC0 <= y < 0xD0 for y, x, p, s in spr): continue     # tocando el borde de abajo
        if any(y != 0xD1 and (x < 8 or x > 216 or v[0x1B03 + s * 4] & 0x80) for y, x, p, s in spr): continue  # bordes
        tot += 1; usados[visibles] += 1
        if vis != arte or esc:
            mal += 1
            if mal <= 5: print(r[-12:], 'grupo', g, '%04X' % ptr, 'arte', arte, 'en sprites', vis, 'escondidos', esc)
print(sys.argv[1], 'grupos', tot, 'mal', mal, 'sprites por figura', dict(sorted(usados.items())))
# Segunda prueba: el dibujo de los sprites visibles de cada grupo, puesto en pantalla, es el grafico
# entero desplazado (misma forma, no solo los mismos pixeles), y el desplazamiento cae en X multiplo de 8.
malf = n = 0
for r in sorted(glob.glob(sys.argv[1] + '_v*.ram')):
    ram = open(r, 'rb').read(); v = open(r[:-4] + '.vram', 'rb').read()
    sat = [tuple(v[0x1B00 + s * 4:0x1B04 + s * 4]) for s in range(32)]
    s = 0
    while s <= 28:
        q = [sat[s + i] for i in range(4)]
        if not (all(q[i][2] == q[0][2] + 4 * i for i in range(4)) and q[0][2] % 16 == 0 and any(y != 0xD1 for y, x, p, c in q)):
            s += 1; continue
        g = q[0][2] >> 4; s += 4
        ptr = ram[0xF424 + g * 2] | ram[0xF425 + g * 2] << 8
        if 0xC3FC <= ptr < 0xCE7C: w = 4 if (ptr - 0xC3FC) % 0x2A0 in (0x90, 0x1E0) else 3
        elif 0x927C <= ptr < 0xB43C or ptr in (0xC1BC, 0xC24C): w = 3
        else: continue
        if any(y != 0xD1 and (x < 8 or x > 216 or c & 0x80 or 0xC0 <= y < 0xD0) for y, x, p, c in q): continue
        pant = set()
        for y, x, p, c in q:
            if y == 0xD1: continue
            for dy in range(16):
                for dx in range(16):
                    if (v[0x3800 + (p & 0xFC) * 8 + (dx >> 3) * 16 + dy] >> (7 - (dx & 7))) & 1: pant.add((x + dx, (y + 1 if y < 0xE0 else y - 255) + dy))
        arte = set((c * 8 + b, yy) for c in range(w) for yy in range(24) for b in range(8) if (ram[ptr + (c * 24 + yy) * 2 + 1] >> (7 - b)) & 1)
        if not arte: continue
        n += 1
        ax, ay = min(arte); px_ = min(pant) if pant else (0, 0)
        ox, oy = px_[0] - ax, px_[1] - ay
        def tile(x, y):
            f, c = y >> 3, x >> 3
            a = (f >> 3) * 0x800 + v[0x1800 + f * 32 + c] * 8 + (y & 7)
            return (v[a] >> (7 - (x & 7))) & 1
        negro = [(c * 8 + b + ox, yy + oy) for c in range(w) for yy in range(24) for b in range(8)
                 if not (ram[ptr + (c * 24 + yy) * 2] | ram[ptr + (c * 24 + yy) * 2 + 1]) >> (7 - b) & 1]
        fuera_sil = sum(tile(x, y) for x, y in negro if 0 <= x < 256 and 0 <= y < 192)
        if fuera_sil:
            malf += 1
            if malf <= 5: print(r[-12:], 'grupo', g, '%04X' % ptr, 'sprite corrido respecto a su silueta', fuera_sil)
        elif set((x + ox, y + oy) for x, y in arte) != pant or ox % 8:
            malf += 1
            if malf <= 5: print(r[-12:], 'grupo', g, '%04X' % ptr, 'forma distinta' if set((x + ox, y + oy) for x, y in arte) != pant else 'X no alineada %d' % ox)
print(sys.argv[1], 'forma: grupos', n, 'mal', malf)
