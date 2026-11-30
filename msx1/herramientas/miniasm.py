# Ensamblador Z80 minimo para parches, hecho invirtiendo z80dis.decode (cada opcode se desensambla con
# operandos marcados y se guarda como patron). Sirve para probar sin sjasmplus; la version final se
# ensambla con sjasmplus. Codigo propio, 5-11-2026.
# Admite: etiquetas (incluidas .locales), equ, org, db, dw, ds, expresiones con + - * / ( ) $ y hex NNh.
import os, sys, re
sys.path.insert(0, os.path.dirname(__file__))
import z80dis
from z80dis import decode

z80dis.NAMES.clear(); z80dis.CALLN.clear()
PAT = {}   # texto normalizado con huecos -> (bytes con huecos, tipos)


def _patrones():
    M8, M16 = 0x5A, 0x5AA5
    pref = [[]] + [[p] for p in (0xCB, 0xED, 0xDD, 0xFD)]
    for p in pref:
        for op in range(256):
            for extra in ([], ):
                pass
            if p in ([0xDD], [0xFD]) and op == 0xCB:
                for o3 in range(6, 256, 8):
                    b = bytes(p + [0xCB, 0x5A, o3])
                    _alta(b, p + [0xCB, 'd', o3])
                continue
            m = bytearray(8); seq = p + [op]
            m[:len(seq)] = bytes(seq)
            # rellenar operandos: d/n = 5Ah, nn = A55Ah ... se detectan por el texto
            for i in range(len(seq), 8): m[i] = 0x5A if i == len(seq) else 0xA5
            mem = bytearray(65536); mem[0x100:0x108] = m
            ln, t, _, _ = decode(mem, 0x100)
            if t.startswith('db '): continue
            _alta_txt(t, bytes(m[:ln]), len(seq))


def _alta(b, plantilla):
    mem = bytearray(65536); mem[0x100:0x100 + len(b)] = b
    ln, t, _, _ = decode(mem, 0x100)
    if t.startswith('db ') or ';' in t: return
    t = t.replace('(ix+90)', '(ix+{d})').replace('(iy+90)', '(iy+{d})')
    PAT.setdefault(t, (plantilla, ))


def _alta_txt(t, b, n):
    # n = bytes de opcode; el resto son operandos
    ops = b[n:]
    tpl = list(b[:n])
    if len(ops) == 0:
        PAT.setdefault(t, (tpl,)); return
    # desplazamiento de ix/iy
    if '(ix+90)' in t or '(iy+90)' in t:
        t = t.replace('(ix+90)', '(ix+{d})').replace('(iy+90)', '(iy+{d})')
        tpl = tpl + ['d']; ops = ops[1:]
        if len(ops) == 1:   # ld (ix+d),n
            t = t.replace(',0A5h', ',{n}'); tpl = tpl + ['n']
        PAT.setdefault(t, (tpl,)); return
    if len(ops) == 2:
        if '0A55Ah' in t: PAT.setdefault(t.replace('0A55Ah', '{nn}'), (tpl + ['nn'],)); return
    if len(ops) == 1:
        if t.startswith(('jr', 'djnz')):
            t2 = re.sub(r'[0-9A-F]+h$', '{rel}', t); PAT.setdefault(t2, (tpl + ['rel'],)); return
        t2 = t.replace('5Ah', '{n}')
        PAT.setdefault(t2, (tpl + ['n'],)); return


_patrones()


def norm(s):
    s = s.strip()
    s = re.sub(r'\s+', ' ', s)
    s = re.sub(r'\s*,\s*', ',', s)
    s = re.sub(r'\((i[xyXY])-', r'(\1+-', s); s = re.sub(r'\((i[xyXY])\)', r'(\1+0)', s)
    m = re.match(r'(\S+)\s?(.*)', s)
    return m.group(1).lower() + ((' ' + m.group(2)) if m.group(2) else '')


def evalexp(e, sym, pc):
    e = e.strip()
    e2 = re.sub(r'\b([0-9][0-9A-Fa-f]*)[hH]\b', lambda m: str(int(m.group(1), 16)), e)
    e2 = e2.replace('$', str(pc))
    e2 = re.sub(r'(?<![\w.])([A-Za-z_.][\w.]*)', lambda m: str(sym[m.group(1)]) if m.group(1) in sym else ('_NO_' + m.group(1)), e2)
    if '_NO_' in e2: raise KeyError(e)
    return int(eval(e2, {}, {}))


def encaja(ins):
    """devuelve (plantilla, {hueco: expresion})"""
    for t, (tpl,) in PAT.items():
        pass
    return None


# indice de patrones por mnemonico para buscar rapido
IDX = {}
for t, v in PAT.items(): IDX.setdefault(t.split(' ')[0], []).append((t, v[0]))


def busca(ins):
    mn = ins.split(' ')[0]
    for t, tpl in IDX.get(mn, []):
        rx = '^' + re.escape(t).replace(r'\{nn\}', '(?P<nn>.+)').replace(r'\{n\}', '(?P<n>.+)').replace(r'\{d\}', '(?P<d>[^)]+)').replace(r'\{rel\}', '(?P<rel>.+)') + '$'
        m = re.match(rx, ins, re.I)
        if m:
            g = m.groupdict()
            # evitar que "ld a,(hl)" encaje como "ld a,{n}" etc.: si el patron sin huecos existe, se prefiere
            if g and ins in PAT: continue
            if any(re.search(r'(?i)\b(ix|iy|hl|bc|de|sp|af)\b', v) or ',' in v for v in g.values()): continue
            if 'n' in g and g['n'].startswith('(') and g['n'].endswith(')') and not t.endswith('({n})'): continue
            if 'nn' in g and g['nn'].startswith('(') and g['nn'].endswith(')') and '({nn})' not in t: continue
            if 'n' in g and g['n'].lower() in ('a', 'b', 'c', 'd', 'e', 'h', 'l', '(hl)', 'i', 'r', 'ixh', 'ixl'): continue
            if 'nn' in g and g['nn'].lower() in ('bc', 'de', 'hl', 'sp', 'ix', 'iy', 'af', '(hl)', '(c)'): continue
            return tpl, g
    raise ValueError('no se: ' + ins)


def ensambla(texto, sym):
    """dos pasadas; devuelve lista de (direccion, bytes)"""
    lineas = texto.split('\n')
    for pasada in (1, 2):
        pc = 0; out = []; glob = ''
        for ln in lineas:
            ln = ln.split(';')[0].rstrip()
            if not ln.strip(): continue
            m = re.match(r'^([A-Za-z_.][\w.]*):?(\s|$)', ln) if not ln[0].isspace() else None
            if m:
                lab = m.group(1)
                if lab.startswith('.'): lab = glob + lab
                else: glob = lab
                rest = ln[m.end():].strip()
                me = re.match(r'(?i)equ\s+(.*)', rest)
                if me:
                    try: sym[lab] = evalexp(me.group(1), sym, pc)
                    except KeyError:
                        if pasada == 2: raise
                    continue
                sym[lab] = pc
                ln = ' ' + rest
                if not rest: continue
            s = norm(ln)
            s = re.sub(r'(?<![\w])(\.[A-Za-z_]\w*)', lambda mm: glob + mm.group(1), s)
            mn = s.split(' ')[0]; arg = s[len(mn):].strip()
            if mn in ('output', 'device', 'define', 'savebin'): continue
            if mn == 'org': pc = evalexp(arg, sym, pc); continue
            if mn in ('db', 'defb'):
                b = []
                for x in re.findall(r'"[^"]*"|[^,]+', arg):
                    if x.startswith('"'): b += list(x[1:-1].encode('latin1'))
                    else:
                        try: b.append(evalexp(x, sym, pc) & 255)
                        except KeyError:
                            if pasada == 2: raise
                            b.append(0)
                out.append((pc, bytes(b))); pc += len(b); continue
            if mn in ('dw', 'defw'):
                b = []
                for x in arg.split(','):
                    try: v = evalexp(x, sym, pc)
                    except KeyError:
                        if pasada == 2: raise
                        v = 0
                    b += [v & 255, (v >> 8) & 255]
                out.append((pc, bytes(b))); pc += len(b); continue
            if mn in ('ds', 'defs'):
                n = evalexp(arg.split(',')[0], sym, pc); pc += n; continue
            try: tpl, g = busca(s)
            except ValueError: raise ValueError('no se: %r (linea %r)' % (s, ln))
            b = []
            for x in tpl:
                if isinstance(x, int): b.append(x); continue
                try:
                    v = evalexp(g[x], sym, pc)
                except KeyError:
                    if pasada == 2: raise
                    v = pc + 2 if x == 'rel' else 0
                if x == 'n': b.append(v & 255)
                elif x == 'nn': b += [v & 255, (v >> 8) & 255]
                elif x == 'd': b.append(v & 255)
                elif x == 'rel':
                    r = v - (pc + len(b) + 1)
                    if pasada == 2 and not -128 <= r <= 127: raise ValueError('salto lejos: ' + s)
                    b.append(r & 255)
            out.append((pc, bytes(b))); pc += len(b)
    return out


if __name__ == '__main__':
    print(len(PAT), 'patrones')
    print(ensambla('''
 org 8000h
ini: ld hl,1234h
 ld a,(ix+5)
 ld (ix-3),0FFh
 jr ini
 out (c),a
 ld a,(hl)
 ld (8000h),a
 ex af,af'
 rrca
 bit 2,e
 ld bc,(0006h)
 ld sp,(PILA)
 cp (hl)
PILA equ 731Dh
 jp z,ini
 db 1,2,"AB"
''', {}))
