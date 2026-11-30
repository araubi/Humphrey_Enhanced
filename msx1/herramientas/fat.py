# Lista y extrae los ficheros de una imagen de disco MSX-DOS (FAT12). Codigo propio, 5-11-2026.
# Uso: python fat.py imagen.dsk [carpeta_salida]
import sys, os, struct, hashlib


def leer(img):
    d = open(img, 'rb').read()
    bps, spc, res, nfat, nroot, tot, med, spf = struct.unpack_from('<HBHBHHBH', d, 11)
    if bps != 512: bps, spc, res, nfat, nroot, spf = 512, 2, 1, 2, 112, 3
    fat0 = res * bps
    fat = d[fat0:fat0 + spf * bps]
    root = fat0 + nfat * spf * bps
    data = root + nroot * 32
    def nxt(c):
        o = c * 3 // 2; v = fat[o] | fat[o + 1] << 8
        return v >> 4 if c & 1 else v & 0xFFF
    out = []
    for i in range(nroot):
        e = d[root + i * 32:root + i * 32 + 32]
        if e[0] in (0, 0xE5) or e[11] & 0x08: continue
        name = e[0:8].decode('latin1').rstrip() + '.' + e[8:11].decode('latin1').rstrip()
        cl, size = struct.unpack_from('<HI', e, 26)
        buf = bytearray(); c = cl; n = 0
        while 2 <= c < 0xFF8 and n < 4000:
            o = data + (c - 2) * spc * bps; buf += d[o:o + spc * bps]; c = nxt(c); n += 1
        out.append((name.rstrip('.'), e[11], size, bytes(buf[:size])))
    return d, out


if __name__ == '__main__':
    d, fs = leer(sys.argv[1])
    print(os.path.basename(sys.argv[1]), 'boot', d[3:11])
    for n, at, sz, b in fs:
        print('  %-12s %02X %7d %s  %s' % (n, at, sz, hashlib.sha1(b).hexdigest()[:8], b[:7].hex()))
        if len(sys.argv) > 2:
            os.makedirs(sys.argv[2], exist_ok=True); open(os.path.join(sys.argv[2], n), 'wb').write(b)
