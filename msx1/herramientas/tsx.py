# Lee los bloques de datos de un .tsx (TZX con bloque 4Bh de MSX). Codigo propio, 5-11-2026.
import sys, struct, hashlib


def bloques(d):
    assert d[:8] == b'ZXTape!\x1a'
    i = 10; out = []; info = []
    while i < len(d):
        t = d[i]; i += 1
        if t == 0x4B:
            n = struct.unpack_from('<I', d, i)[0]
            out.append(d[i + 4 + 12:i + 4 + n]); i += 4 + n
        elif t == 0x10:
            n = struct.unpack_from('<H', d, i + 2)[0]; out.append(d[i + 4:i + 4 + n]); i += 4 + n
        elif t == 0x11:
            n = int.from_bytes(d[i + 15:i + 18], 'little'); out.append(d[i + 18:i + 18 + n]); i += 18 + n
        elif t == 0x14:
            n = int.from_bytes(d[i + 7:i + 10], 'little'); out.append(d[i + 10:i + 10 + n]); i += 10 + n
        elif t == 0x12: i += 4
        elif t == 0x13: i += 1 + 2 * d[i]
        elif t == 0x15: n = int.from_bytes(d[i + 5:i + 8], 'little'); i += 8 + n
        elif t == 0x20 or t == 0x23 or t == 0x24: i += 2
        elif t == 0x21 or t == 0x30: i += 1 + d[i] if t == 0x30 else 1 + d[i]
        elif t == 0x22 or t == 0x25: pass
        elif t == 0x32:
            n = struct.unpack_from('<H', d, i)[0]; info.append(d[i + 2:i + 2 + n]); i += 2 + n
        elif t == 0x35: n = struct.unpack_from('<I', d, i + 16)[0]; info.append(d[i:i + 16] + b' ' + d[i + 20:i + 20 + n]); i += 20 + n
        elif t == 0x5A: i += 9
        else: raise ValueError('bloque %02X en %d' % (t, i - 1))
    return out, info


if __name__ == '__main__':
    for p in sys.argv[1:]:
        b, info = bloques(open(p, 'rb').read())
        print(p.split('\\')[-1]); [print('   info', x) for x in info]
        for k, x in enumerate(b): print('  %2d %6d %s %s' % (k, len(x), hashlib.sha1(x).hexdigest()[:8], x[:16].hex()))
