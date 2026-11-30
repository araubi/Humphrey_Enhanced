# Junta capturas PNG en una hoja (decodificador/codificador PNG mínimo, sin PIL). Código propio.
# Uso: python mosaico.py salida.png columnas escala img1.png img2.png ...
import sys, zlib, struct

def rpng(p):
    d = open(p, 'rb').read(); pos = 8; idat = b''; w = h = 0
    while pos < len(d):
        n, t = struct.unpack('>I4s', d[pos:pos+8]); c = d[pos+8:pos+8+n]; pos += 12 + n
        if t == b'IHDR': w, h, bd, ct = struct.unpack('>IIBB', c[:10]); bpp = {2: 3, 6: 4}[ct]
        elif t == b'IDAT': idat += c
    raw = zlib.decompress(idat); st = w * bpp; out = []; prev = bytearray(st); i = 0
    for y in range(h):
        f = raw[i]; line = bytearray(raw[i+1:i+1+st]); i += 1 + st
        for x in range(st):
            a = line[x-bpp] if x >= bpp else 0; b = prev[x]; cc = prev[x-bpp] if x >= bpp else 0
            if f == 1: line[x] = (line[x] + a) & 255
            elif f == 2: line[x] = (line[x] + b) & 255
            elif f == 3: line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                pa, pb, pc = abs(b - cc), abs(a - cc), abs(a + b - 2 * cc)
                pr = a if pa <= pb and pa <= pc else (b if pb <= pc else cc)
                line[x] = (line[x] + pr) & 255
        prev = line
        out.append(bytes(line[j*bpp:j*bpp+3]) for j in range(w))
        out[-1] = b''.join(out[-1])
    return w, h, out

def wpng(p, w, h, rows):
    raw = b''.join(b'\0' + r for r in rows)
    def ch(t, c): return struct.pack('>I', len(c)) + t + c + struct.pack('>I', zlib.crc32(t + c) & 0xffffffff)
    open(p, 'wb').write(b'\x89PNG\r\n\x1a\n' + ch(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + ch(b'IDAT', zlib.compress(raw, 9)) + ch(b'IEND', b''))

if __name__ == '__main__':
    out, cols, esc = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); files = sys.argv[4:]
    imgs = [rpng(f) for f in files]
    tw, th = imgs[0][0] // esc, imgs[0][1] // esc; g = 4
    nrows = (len(imgs) + cols - 1) // cols
    W, H = cols * (tw + g), nrows * (th + g)
    canvas = [bytearray(b'\x40\x40\x40' * W) for _ in range(H)]
    for k, (w, h, px) in enumerate(imgs):
        ox, oy = (k % cols) * (tw + g), (k // cols) * (th + g)
        for y in range(th):
            src = px[y * esc]
            row = canvas[oy + y]
            for x in range(tw):
                row[(ox + x) * 3:(ox + x) * 3 + 3] = src[x * esc * 3:x * esc * 3 + 3]
    wpng(out, W, H, [bytes(r) for r in canvas])
