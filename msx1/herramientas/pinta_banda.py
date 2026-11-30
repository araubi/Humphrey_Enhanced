# Dibuja un cuadro de etiqueta_bandas.bin (cada banda con su muestra): casillas + sprites (4 por linea).
# Uso: pinta_banda.py prefijo cuadro salida.png [escala]   Codigo propio, 25-11-2026.
import sys
from PIL import Image
PAL = [(0,0,0),(0,0,0),(33,200,66),(94,220,120),(84,85,237),(125,118,252),(212,82,77),(66,235,245),(252,85,84),(255,121,120),(212,193,84),(230,206,128),(33,176,59),(201,91,186),(204,204,204),(255,255,255)]
T = 16386
def pinta(d, k):
    im = Image.new('RGB', (256, 168))
    for b in range(7):
        o = (k * 7 + b) * T; r5 = d[o]; r2 = d[o + 1]; v = d[o + 2:o + T]; NTB = (r2 & 15) * 0x400
        sat = v[0x1B80:0x1C00] if r5 & 1 else v[0x1B00:0x1B80]; sp = []
        for p in range(32):
            y, x, pat, col = sat[p * 4:p * 4 + 4]
            if y == 0xD0: break
            yy = (y + 1) & 255
            if yy >= 0xE0: yy -= 256
            sp.append((yy, x - (32 if col & 0x80 else 0), pat & 0xFC, col & 15))
        for ln in range(b * 24, b * 24 + 24):
            for x in range(256):
                nt = v[NTB + (ln // 8) * 32 + x // 8]; a = (ln // 64) * 0x800 + nt * 8 + (ln & 7); cc = v[0x2000 + a]
                im.putpixel((x, ln), PAL[cc >> 4 if v[a] & (0x80 >> (x & 7)) else cc & 15])
            for yy, xx, pat, col in reversed([s for s in sp if s[0] <= ln < s[0] + 16][:4]):
                if col == 0: continue
                for c in range(2):
                    bt = v[0x3800 + pat * 8 + c * 16 + ln - yy]
                    for q in range(8):
                        if bt & (0x80 >> q) and 0 <= xx + c * 8 + q < 256: im.putpixel((xx + c * 8 + q, ln), PAL[col])
    return im
if __name__ == '__main__':
    d = open(sys.argv[1] + '_bandas.bin', 'rb').read(); e = int(sys.argv[4]) if len(sys.argv) > 4 else 2
    ks = [int(x) for x in sys.argv[2].split(',')]
    o = Image.new('RGB', (260 * len(ks), 168))
    for i, k in enumerate(ks): o.paste(pinta(d, k), (i * 260, 0))
    o.resize((o.width * e, o.height * e), Image.NEAREST).save(sys.argv[3])
