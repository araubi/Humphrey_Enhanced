# Desensamblador Z80 propio (5-11-2026), segun el metodo x/y/z/p/q de "Decoding Z80 opcodes"
# (C. Young). decode(mem, pc) -> (longitud, texto, destinos, sigue). Sintaxis sjasmplus.
R = ['b', 'c', 'd', 'e', 'h', 'l', '(hl)', 'a']
RP = ['bc', 'de', 'hl', 'sp']
RP2 = ['bc', 'de', 'hl', 'af']
CC = ['nz', 'z', 'nc', 'c', 'po', 'pe', 'p', 'm']
ALU = ['add a,', 'adc a,', 'sub ', 'sbc a,', 'and ', 'xor ', 'or ', 'cp ']
ROT = ['rlc', 'rrc', 'rl', 'rr', 'sla', 'sra', 'sll', 'srl']
NAMES = {}          # direccion -> etiqueta (la rellena quien llama)
CALLN = {}          # nombres solo para destinos de call/jp/rst (BIOS)
def h16c(v): return CALLN[v] if v in CALLN else h16(v)


def h8(v): return '%03Xh' % v if v > 0x9F else '%02Xh' % v
def h16(v):
    if v in NAMES: return NAMES[v]
    s = '%04Xh' % v
    return '0' + s if s[0] in 'ABCDEF' else s


def decode(m, pc):
    """m: bytes de 64 KB. Devuelve (len, texto, [destinos], sigue_secuencial)."""
    b = lambda i: m[(pc + i) & 0xFFFF]
    w = lambda i: b(i) | (b(i + 1) << 8)
    op = b(0)
    if op in (0xDD, 0xFD):
        ix = 'ix' if op == 0xDD else 'iy'
        o2 = b(1)
        if o2 in (0xDD, 0xFD, 0xED):
            return 1, 'db %s' % h8(op), [], True
        if o2 == 0xCB:
            d = b(2); d = d - 256 if d > 127 else d
            o3 = b(3); x, y, z = o3 >> 6, (o3 >> 3) & 7, o3 & 7
            mem = '(%s%+d)' % (ix, d)
            if x == 0: t = '%s %s' % (ROT[y], mem)
            elif x == 1: t = 'bit %d,%s' % (y, mem)
            else: t = '%s %d,%s' % (['res', 'set'][x - 2], y, mem)
            if z != 6 and x != 1: t += '  ; +%s' % R[z]
            return 4, t, [], True
        ln, t, tg, sq = decode_main(m, pc + 1, ix)
        return ln + 1, t, tg, sq
    if op == 0xCB:
        o = b(1); x, y, z = o >> 6, (o >> 3) & 7, o & 7
        if x == 0: return 2, '%s %s' % (ROT[y], R[z]), [], True
        return 2, '%s %d,%s' % (['bit', 'res', 'set'][x - 1], y, R[z]), [], True
    if op == 0xED:
        return decode_ed(m, pc)
    return decode_main(m, pc, None)


def decode_ed(m, pc):
    b = lambda i: m[(pc + i) & 0xFFFF]
    w = lambda i: b(i) | (b(i + 1) << 8)
    o = b(1); x, y, z, p, q = o >> 6, (o >> 3) & 7, o & 7, (o >> 4) & 3, (o >> 3) & 1
    if x == 1:
        if z == 0: return 2, ('in %s,(c)' % R[y]) if y != 6 else 'in f,(c)', [], True
        if z == 1: return 2, ('out (c),%s' % R[y]) if y != 6 else 'out (c),0', [], True
        if z == 2: return 2, '%s hl,%s' % (['sbc', 'adc'][q], RP[p]), [], True
        if z == 3:
            if q == 0: return 4, 'ld (%s),%s' % (h16(w(2)), RP[p]), [], True
            return 4, 'ld %s,(%s)' % (RP[p], h16(w(2))), [], True
        if z == 4: return 2, 'neg', [], True
        if z == 5: return 2, 'retn' if y != 1 else 'reti', [], False
        if z == 6: return 2, 'im %s' % ['0', '0', '1', '2', '0', '0', '1', '2'][y], [], True
        return 2, ['ld i,a', 'ld r,a', 'ld a,i', 'ld a,r', 'rrd', 'rld', 'nop', 'nop'][y], [], True
    if x == 2 and z <= 3 and y >= 4:
        t = [['ldi', 'cpi', 'ini', 'outi'], ['ldd', 'cpd', 'ind', 'outd'],
             ['ldir', 'cpir', 'inir', 'otir'], ['lddr', 'cpdr', 'indr', 'otdr']][y - 4][z]
        return 2, t, [], True
    return 2, 'db 0EDh,%s' % h8(o), [], True


def decode_main(m, pc, ix):
    b = lambda i: m[(pc + i) & 0xFFFF]
    w = lambda i: b(i) | (b(i + 1) << 8)
    op = b(0); x, y, z, p, q = op >> 6, (op >> 3) & 7, op & 7, (op >> 4) & 3, (op >> 3) & 1
    ext = 0       # bytes de desplazamiento extra (ix+d)

    def r(i, allow_ix=True):
        nonlocal ext
        if ix is None: return R[i]
        if i == 6:
            d = b(1); d = d - 256 if d > 127 else d
            ext = 1
            return '(%s%+d)' % (ix, d)
        if allow_ix and i in (4, 5): return ix + ['h', 'l'][i - 4]
        return R[i]
    hl = ix or 'hl'
    rp = lambda i: hl if i == 2 else RP[i]
    rp2 = lambda i: hl if i == 2 else RP2[i]

    def fin(ln, t, tg=(), sq=True):
        return ln + ext, t, list(tg), sq
    if x == 0:
        if z == 0:
            if y == 0: return fin(1, 'nop')
            if y == 1: return fin(1, "ex af,af'")
            d = b(1); d = d - 256 if d > 127 else d; tgt = (pc + 2 + d) & 0xFFFF
            if y == 2: return fin(2, 'djnz %s' % h16(tgt), [tgt])
            if y == 3: return fin(2, 'jr %s' % h16(tgt), [tgt], False)
            return fin(2, 'jr %s,%s' % (CC[y - 4], h16(tgt)), [tgt])
        if z == 1:
            if q == 0: return fin(3, 'ld %s,%s' % (rp(p), h16(w(1))))
            return fin(1, 'add %s,%s' % (hl, rp(p)))
        if z == 2:
            t = [['ld (bc),a', 'ld (de),a', None, None], ['ld a,(bc)', 'ld a,(de)', None, None]][q][p]
            if t: return fin(1, t)
            if p == 2: return fin(3, ('ld (%s),%s' % (h16(w(1)), hl)) if q == 0 else ('ld %s,(%s)' % (hl, h16(w(1)))))
            return fin(3, ('ld (%s),a' % h16(w(1))) if q == 0 else ('ld a,(%s)' % h16(w(1))))
        if z == 3: return fin(1, '%s %s' % (['inc', 'dec'][q], rp(p)))
        if z == 4: return fin(1, 'inc %s' % r(y))
        if z == 5: return fin(1, 'dec %s' % r(y))
        if z == 6:
            t = r(y)
            return fin(2, 'ld %s,%s' % (t, h8(b(1 + ext))))
        return fin(1, ['rlca', 'rrca', 'rla', 'rra', 'daa', 'cpl', 'scf', 'ccf'][y])
    if x == 1:
        if op == 0x76: return fin(1, 'halt')
        if ix is not None and (y == 6 or z == 6):   # ld (ix+d),r / ld r,(ix+d): r normal
            return fin(1, 'ld %s,%s' % (r(y, y == 6), r(z, z == 6)) if True else '')
        return fin(1, 'ld %s,%s' % (r(y), r(z)))
    if x == 2: return fin(1, '%s%s' % (ALU[y], r(z)))
    # x == 3
    if z == 0: return fin(1, 'ret %s' % CC[y])
    if z == 1:
        if q == 0: return fin(1, 'pop %s' % rp2(p))
        if p == 0: return fin(1, 'ret', (), False)
        if p == 1: return fin(1, 'exx')
        if p == 2: return fin(1, 'jp (%s)' % hl, (), False)
        return fin(1, 'ld sp,%s' % hl)
    if z == 2: return fin(3, 'jp %s,%s' % (CC[y], h16c(w(1))), [w(1)])
    if z == 3:
        if y == 0: return fin(3, 'jp %s' % h16c(w(1)), [w(1)], False)
        if y == 2: return fin(2, 'out (%s),a' % h8(b(1)))
        if y == 3: return fin(2, 'in a,(%s)' % h8(b(1)))
        return fin(1, ['', '', '', '', 'ex (sp),%s' % hl, 'ex de,hl', 'di', 'ei'][y])
    if z == 4: return fin(3, 'call %s,%s' % (CC[y], h16c(w(1))), [w(1)])
    if z == 5:
        if q == 0: return fin(1, 'push %s' % rp2(p))
        if p == 0: return fin(3, 'call %s' % h16c(w(1)), [w(1)])
        return fin(1, 'db %s' % h8(op))
    if z == 6: return fin(2, '%s%s' % (ALU[y], h8(b(1))))
    return fin(1, 'rst %s' % h8(y * 8), [y * 8])

