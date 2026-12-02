# Humphrey MSX2+ con el juego entero: python build2.py [version]  ->  Humphrey_MSX2plus_<version>.rom
# Codigo propio (28-11-2026, araubi con Claude). Humphrey (c) 1988 Zigurat Software / Made in Spain;
# programa y graficos de J. Granados. Graficos de color de la version girada (girado/), sin girar.
# Necesita: trabajo/fases/fNN.ram (volcados de RAM de las 40 fases, trabajo/g_fases.tcl), girado/trabajo
# (paleta, marcador, enemigos coloreados, Humphrey de tres colores) y las pantallas de girado/gf.
# ROM ASCII16 de 512 KB:
#   banco 0      arranque (fuentes/arranque.asm)
#   bancos 1-3   el juego en RAM (fuentes/motor.asm: 4000h-7FFFh, 8000h-BFFFh, C000h-F37Fh)
#   bancos 4-    paleta, marcador, sprites de Humphrey, pantallas; indice y registros de las fases; dibujos 24x24
import os, sys, json, hashlib, subprocess, re, numpy as np
from PIL import Image
B = os.path.dirname(os.path.abspath(__file__)); F = os.path.join(B, 'fuentes'); GI = os.path.join(B, '..', 'girado')
sys.path.insert(0, os.path.join(B, 'herramientas'))
from fases import ram, rd, mapa, tabla_fig, graf, J, color
from fases import celdas as celdas_b
from bloques import claves, msx1, colorea
SJ = os.environ.get('SJASMPLUS', 'D:/Juegos/RomVault/Claude/herramientas/sjasmplus/sjasmplus-1.24.0.win/sjasmplus.exe')
VER = sys.argv[1] if len(sys.argv) > 1 else 'p2'
TAM = 0x80000
nib = lambda img: bytes((int(img[y, 2 * x]) << 4) | int(img[y, 2 * x + 1]) for y in range(img.shape[0]) for x in range(img.shape[1] // 2))

# ---------------------------------------------------------------- paleta y marcador (los de la version girada)
pal = {int(k): tuple(v) for k, v in json.load(open(os.path.join(GI, 'trabajo', 'paleta.json'))).items()}
pal[0] = (1, 1, 6)                                    # placa del marcador (color 0): la pone PLACA5
PAL_J = bytes(b for k in range(16) for b in ((pal.get(k, (0, 0, 0))[0] << 4) | pal.get(k, (0, 0, 0))[2], pal.get(k, (0, 0, 0))[1]))
MARC = nib(np.load(os.path.join(GI, 'trabajo', 'marcador20.npy')))

# ---------------------------------------------------------------- dibujos de 24x24 (bloques y figuras)
celdas = []; cid = {}
def celda(img):
    k = nib(img)
    if k not in cid: cid[k] = len(celdas); celdas.append(k)
    return cid[k]
TODO = np.load(os.path.join(GI, 'trabajo', 'enemigos_todos.npy')).copy()
for t in (27, 13, 29, 22):
    for c in (0, 1): TODO[t, c] = np.rot90(TODO[t, c], k=1)
SOMBRAS = (0xB64C, 0xB64D, 0xC2DC, 0xC2DD, 0xC36C, 0xC36D)
def fija(a):                                          # figura de un color: tinta blanca, mascara negra
    m, g = graf(J, a, 3, 24)
    img = np.zeros((24, 24), np.uint8)
    if a in SOMBRAS: img[(m == 1) & (g == 0)] = 1     # sombras: solo los puntos negros de la trama
    else: img[m == 1] = 1; img[g == 1] = 15
    return img
FIJAS = [(0x0F, 0xBE5C), (0x10, 0xBEEC), (0x11, 0xBF7C), (0x0A, 0xB64C), (0x0B, 0xB64D),
         (0x26, 0xC2DC), (0x27, 0xC2DD), (0x28, 0xC36C), (0x29, 0xC36D)]
idx = bytearray(); regs = []; misses = 0
for n in range(40):
    d = ram(n)
    ks = sorted(claves(d))
    assert len(ks) <= 56, (n, len(ks))   # (huecos 56-59: COMPON, la loseta movil a medio camino)
    r = bytearray([len(ks)])
    for cs, c in ks:
        i = celda(colorea(msx1(d, cs, c)))
        r += bytes([i & 255, i >> 8]) + bytes(cs) + bytes([c])
    # figuras: 4 tipos de enemigo (f0, f0 volteado, f1), la mosca (f0, f1 y volteadas), las fijas
    tf = tabla_fig(d)
    tipos = [(tf[0x14 + 4 * s][0] - 0x927C) // 0x120 for s in range(4)]
    lista = []
    figcel = [0xFF] * 42
    for s, t in enumerate(tipos):
        f0, f1 = TODO[t, 0], TODO[t, 1]
        # 12h = f0 y 13h = su espejo (el original los usa como "mirando a un lado / al otro", quietos: FIG5 les
        # suma ANIMT para alternar con f1 / el espejo de f1); 14h/15h = f0 y f1 (ya animados en el original)
        lista += [f0, f1, np.fliplr(f0).copy(), np.fliplr(f1).copy()]
        figcel[0x12 + 4 * s] = 4 * s; figcel[0x13 + 4 * s] = 4 * s + 2
        figcel[0x14 + 4 * s] = 4 * s; figcel[0x15 + 4 * s] = 4 * s + 1
    m0, m1 = TODO[17, 0], TODO[17, 1]
    lista += [m0, m1, np.fliplr(m0).copy(), np.fliplr(m1).copy()]
    for k, f in enumerate((0x22, 0x23, 0x24, 0x25)): figcel[f] = 16 + k
    for k, (f, a) in enumerate(FIJAS): lista.append(fija(a)); figcel[f] = 20 + k
    assert len(lista) <= 30
    r += bytes(figcel) + bytes([len(lista)])
    for img in lista:
        i = celda(img); r += bytes([i & 255, i >> 8])
    # p23: la loseta movil (tipo 20h) en 4 sprites de una capa (lo que no es negro; un color): 128 + 1 bytes
    _t = colorea(msx1(d, celdas_b(d, 0x20), color(d, 0x20))); _P = np.zeros((32, 32), np.uint8); _P[:24, :24] = (_t != 1)
    for sy, sx in ((0, 0), (0, 16), (16, 0), (16, 16)):
        for half in (0, 8):
            for y in range(16): r.append(int(''.join(str(int(v)) for v in _P[sy + y, sx + half:sx + half + 8]), 2))
    _v = [int(v) for v in _t.flatten() if v != 1]
    r.append(max(set(_v), key=_v.count) if _v else 15)
    regs.append(bytes(r))
print('dibujos distintos:', len(celdas), ' registro mayor:', max(len(r) for r in regs))

# ---------------------------------------------------------------- Humphrey en sprites (tres capas, 12 planos)
hum = list(np.load(os.path.join(GI, 'trabajo', 'humphrey_figs.npy'), allow_pickle=True))
assert len(hum) == 15
def a32(img, cy=0, cx=0):
    p = np.zeros((32, 32), np.uint8); h, w = img.shape
    sub = img[cy:cy + 32, cx:cx + 32]; p[:sub.shape[0], :sub.shape[1]] = sub
    return p
CUADROS = [a32(hum[0]), a32(hum[1]), a32(hum[2]),
           a32(np.fliplr(hum[0]).copy()), a32(np.fliplr(hum[1]).copy()), a32(np.fliplr(hum[2]).copy())]
CUADROS += [a32(h) for h in hum[3:9]]                 # 6-11: H0-H5
CUADROS += [a32(hum[9]), hum[10], hum[11]]           # 12-14: salto (13 y 14: los de 40x40 enteros, mas sprites)
CUADROS += [a32(h) for h in hum[12:15]]               # 15-17: encogiendose
JFR = (13, 14)
def cuartos(img):
    out = []
    for sx, sy in ((0, 0), (0, 16), (16, 0), (16, 16)):
        q = bytearray()
        for half in (0, 8):
            for y in range(16): q.append(int(''.join(str(int(v)) for v in img[sy + y, sx + half:sx + half + 8]), 2))
        out.append(bytes(q))
    return out
def patron(L, gy, gx):
    q = bytearray()
    for half in (0, 8):
        for y in range(16): q.append(int(''.join(str(int(v)) for v in L[gy * 16 + y, gx * 16 + half:gx * 16 + half + 8]), 2))
    return bytes(q)
def capas(img):
    return (np.isin(img, (2, 11, 15)).astype(np.uint8), np.isin(img, (11, 15)).astype(np.uint8), (img == 1).astype(np.uint8))
def lineas_cc(img, x0=0, w=32):
    # color del CC por linea de cada sprite (sus 16 columnas): amarillo (9) o blanco (13) segun lo que haya mas
    # en ESE sprite (antes era por la fila entera de Humphrey: los ojos ganaban a la solapa del otro lado)
    sub = img[:, x0:x0 + w]
    return [(9 if (sub[y] == 11).sum() >= (sub[y] == 15).sum() else 13) if y < img.shape[0] else 9 for y in range(48)]
# salto: rejilla de 3 x 3 sprites (48 x 48) desde 4 px arriba y a la izquierda del origen de los demas cuadros (los
# 40 x 40 se recortaban a 32 x 32); solo los sprites con algo en alguno de los dos cuadros, contornos de los lados al final
G = {}
for f in JFR:
    P = np.zeros((48, 48), np.uint8); P[:40, :40] = CUADROS[f]; G[f] = P
usa = lambda capa, gy, gx: any(capas(G[f])[capa][gy * 16:gy * 16 + 16, gx * 16:gx * 16 + 16].any() for f in JFR)
SPR_J = [(c, gy, gx) for gy in range(3) for gx in range(3) for c in (0, 1) if usa(c, gy, gx)]
SPR_J += [(2, gy, gx) for gx in (1, 0, 2) for gy in range(3) if usa(2, gy, gx)]
NJ = len(SPR_J); assert NJ <= 24, NJ
HPAT0 = bytearray(); HPAT1 = bytearray(); HCOL = bytearray()
for n, img in enumerate(CUADROS):
    if n in JFR:
        L = capas(G[n])
        pat = b''.join(patron(L[c], gy, gx) for c, gy, gx in SPR_J)
        col = b''.join(bytes([2] * 16) if c == 0 else bytes(0x40 | lineas_cc(G[n], gx * 16, 16)[gy * 16 + y] for y in range(16)) if c == 1 else bytes([1] * 16)
                       for c, gy, gx in SPR_J)
        pat += bytes(768 - len(pat))
    else:
        d1, cl, ct = capas(img)
        A, Bc, C = cuartos(d1), cuartos(cl), cuartos(ct)
        pat = b''.join(A[q] + Bc[q] for q in range(4)) + b''.join(C)
        col = b''.join(bytes([2] * 16) + bytes(0x40 | lineas_cc(img, sx, 16)[sy + y] for y in range(16)) for sx, sy in ((0, 0), (0, 16), (16, 0), (16, 16))) + bytes([1] * 64)
    (HPAT0 if n < 9 else HPAT1).extend(pat)
    HCOL += col + bytes(384 - len(col))                # 384 bytes (3 lineas de la VRAM) por cuadro
assert len(HPAT0) == 9 * 384 and len(HPAT1) == 7 * 384 + 2 * 768
SPR_TJ = b''.join(bytes([(16 * gy - 4) & 255, (16 * gx - 4) & 255]) for c, gy, gx in SPR_J)
# Humphrey de lado volteado en su sitio: un byte de B43Ch que cambia al voltear
orig = J[0xB43C - 0x4000:0xB43C - 0x4000 + 144]
def espejo(b): return int('{:08b}'.format(b)[::-1], 2)
volt = bytearray(144)
for c in range(3):
    for y in range(24):
        for k in range(2): volt[((2 - c) * 24 + y) * 2 + k] = espejo(orig[(c * 24 + y) * 2 + k])
HOFF = next(i for i in range(144) if orig[i] != volt[i])

# ---------------------------------------------------------------- pantallas iniciales
# p41 (Ruben: sin «redefinir»): el menu y su variante sin la fila R (imagenes/, hecho de las de GfxForge del girado:
# lineas 90-177 subidas 16, la fila R (75-86) fuera)
def PANT(nm): return os.path.join(B, 'imagenes', nm + '_s5.png') if nm in ('menu', 'menup') else os.path.join(GI, 'gf', 'imagenes', 'pant', nm + '_s5.png')
def pantalla(nm):
    im = Image.open(PANT(nm)).convert('RGB')
    w, h = im.size
    cols = sorted({c for _, c in im.getcolors(256)}, key=lambda c: sum(c)); assert len(cols) <= 16
    ix = {c: i for i, c in enumerate(cols)}
    a = np.array([ix[tuple(p)] for p in np.array(im).reshape(-1, 3).tolist()], np.uint8).reshape(h, w)
    pl = bytearray(32)
    for i, c in enumerate(cols):
        r, g, b = (int(round(v * 7 / 255)) for v in c); pl[2 * i] = (r << 4) | b; pl[2 * i + 1] = g
    return bytes(pl) + nib(a), h, (212 - h) // 2

# ---------------------------------------------------------------- ensamblar el juego (necesita los bancos)
IMGA_B, IMGB_B, IMGC_B = 1, 2, 3
blob = bytearray(); inc = ['; generado por build2.py']
def pon(nombre, b):
    o = 4 * 0x4000 + len(blob); blob.extend(b)
    inc.append('%s_B equ %d\n%s_A equ 0%04Xh\n%s_L equ %d' % (nombre, o >> 14, nombre, 0x8000 + (o & 0x3FFF), nombre, len(b)))
pon('MARC', MARC); pon('HPAT0', HPAT0); pon('HPAT1', HPAT1); pon('HCOL', HCOL)
# fila de la dificultad del menu (lineas 104-123), normal y «ten piedad», con los indices de la paleta del menu
def tira_menu(nm):
    ref = Image.open(PANT('menu')).convert('RGB')
    cols = sorted({c for _, c in ref.getcolors(256)}, key=lambda c: sum(c)); ix = {c: i for i, c in enumerate(cols)}
    q = np.array(Image.open(PANT(nm)).convert('RGB'))
    def i_(c):
        c = tuple(int(v) for v in c)
        return ix[c] if c in ix else min(range(len(cols)), key=lambda k: sum((a - b) ** 2 for a, b in zip(cols[k], c)))
    return bytes((i_(q[y, 2 * x]) << 4) | i_(q[y, 2 * x + 1]) for y in range(88, 108) for x in range(128))
pon('MENU_N', tira_menu('menu')); pon('MENU_P', tira_menu('menup'))
# menu del motor: opcion marcada (azul) o no (blanco) para T, J y R (16 lineas desde 8 * fila + 10), y fondo de los
# textos (records, fin de partida): el menu con solo la barra de abajo (lineas 178-197). Paleta del menu.
_ref = Image.open(PANT('menu')).convert('RGB')
_cols = sorted({c for _, c in _ref.getcolors(256)}, key=lambda c: sum(c)); _ix = {c: i for i, c in enumerate(_cols)}
_A = np.array([_ix[tuple(p)] for p in np.array(_ref).reshape(-1, 3).tolist()], np.uint8).reshape(212, 256)
_BL = ((146, 182, 255), (36, 109, 146)); _WH = ((255, 255, 255), (109, 146, 219))
def _recolor(rows, de, a):
    r = rows.copy()
    for c1, c2 in zip(de, a): r[rows == _ix[c1]] = _ix[c2]
    return r
for nm, fila in (('T', 4), ('J', 6), ('R', 8)):
    y = 8 * fila + 10; rows = _A[y:y + 16]
    pon('S%s_W' % nm, nib(_recolor(rows, _BL, _WH))); pon('S%s_B' % nm, nib(_recolor(rows, _WH, _BL)))
_F = _A.copy(); _F[:178] = _ix[(0, 0, 0)]; _F[198:] = _ix[(0, 0, 0)]
_pl = bytearray(32)
for i, c in enumerate(_cols):
    r, g, b = (int(round(v * 7 / 255)) for v in c); _pl[2 * i] = (r << 4) | b; _pl[2 * i + 1] = g
pon('FONDO', bytes(_pl) + nib(_F))
# colores de las letras del motor (MSX1) -> indice de la paleta del menu (el mas parecido)
_TMS = [(0,0,0),(0,0,0),(62,184,73),(116,208,125),(89,85,224),(128,118,241),(185,94,81),(101,219,239),(219,101,89),(255,137,125),(204,195,94),(222,208,135),(58,162,65),(183,102,181),(204,204,204),(255,255,255)]
TXTMAP = [min(range(len(_cols)), key=lambda k: sum((a - b) ** 2 for a, b in zip(_cols[k], c))) for c in _TMS]
_rgbj = lambda k: tuple(int(round(v * 255 / 7)) for v in pal[k])
DEG8M = [min(range(len(_cols)), key=lambda k: sum((a - b) ** 2 for a, b in zip(_cols[k], _rgbj(g)))) for g in (15, 11, 11, 11, 9, 9, 9, 8)]

for nm in ('carga', 'cred', 'menu', 'final'):
    b, h, y0 = pantalla(nm); pon('P_' + nm.upper(), b); inc.append('P_%s_H equ %d\nP_%s_Y equ %d' % (nm.upper(), h, nm.upper(), y0))
# indice y registros (por la pagina 1: direcciones 4000h-7FFFh)
while len(blob) % 0x4000: blob.append(0xFF)
IDXB = 4 + len(blob) // 0x4000
zona = bytearray(160)                                  # indice: 40 x (banco, direccion)
bancos = [bytearray()]
pos = []
off = 160
for r in regs:
    if off + len(r) > 0x4000:
        bancos.append(bytearray()); off = 0
    pos.append((IDXB + len(bancos) - 1, 0x4000 + off)); bancos[-1] += r; off += len(r)
for n, (bk, ad) in enumerate(pos): zona[4 * n:4 * n + 3] = bytes([bk, ad & 255, ad >> 8])
bancos[0] = zona + bancos[0]
for b in bancos: blob += b + b'\xFF' * (0x4000 - len(b))
CELB = 4 + len(blob) // 0x4000
for k in range(0, len(celdas), 56):
    b = b''.join(celdas[k:k + 56]); blob += b + b'\xFF' * (0x4000 - len(b))
print('bancos: indice', IDXB, 'dibujos desde', CELB, 'hasta', 4 + len(blob) // 0x4000 - 1)
# musica (musica.asm): el reproductor de ChipForge con su RAM (al segmento 3) y los 10 rags (rags.bin), un banco cada uno
MUSP_B = 4 + len(blob) // 0x4000; RAGS_B = MUSP_B + 1
_mus_off = len(blob); blob += b'\xFF' * 0x8000
inc.append('MUSP_B equ %d\nRAGS_B equ %d' % (MUSP_B, RAGS_B))
print('bancos: musica', MUSP_B, 'rags', RAGS_B)
def _p1(nm):
    m = {l.split()[0]: l.split()[2] for l in '\n'.join(inc).split('\n') if ' equ ' in l}
    b = int(m[nm + '_B']); ad = int(m[nm + '_A'].rstrip('h'), 16) - 0x4000
    return '%s_B1 equ %d\n%s_A1 equ 0%04Xh\n%s_L1 equ %d\n' % (nm, b, nm, ad, nm, int(m[nm + '_L']))
extra = ''.join(_p1(n) for n in ('MARC', 'P_MENU', 'P_FINAL', 'FONDO', 'MENU_N', 'MENU_P', 'ST_W', 'ST_B', 'SJ_W', 'SJ_B', 'SR_W', 'SR_B'))
extra += 'RAGS_B equ %d\n' % RAGS_B
extra += 'NJ equ %d\nSPR_TJ_DATOS macro\n db ' % NJ + ','.join(str(v) for v in SPR_TJ) + '\n endm\n'
extra += 'TXTMAP_DATOS macro\n db ' + ','.join(str(v) for v in TXTMAP) + '\n endm\n'
extra += 'DEG8M_DATOS macro\n db ' + ','.join(str(v) for v in DEG8M) + '\n endm\n'
extra += 'FL_BLANCO equ %d' % (len(_cols) - 1) + chr(10)   # (v1.1) la flecha del menu, en el blanco de su paleta
open(os.path.join(F, 'datos_motor.inc'), 'w').write(
    'IMGA_B equ %d\nIMGB_B equ %d\nIMGC_B equ %d\nIDXB equ %d\nCELB equ %d\nHOFF equ %d\nHVAL equ %d\n' %
    (IMGA_B, IMGB_B, IMGC_B, IDXB, CELB, HOFF, orig[HOFF]) + extra)
subprocess.run([SJ, '--nologo', '--sym=motor.sym', 'motor.asm'], cwd=F, check=True)
sym = {}
for l in open(os.path.join(F, 'motor.sym')):
    m = re.match(r'(\S+?):?\s+(?:EQU|equ)\s+0x([0-9A-Fa-f]+)', l.strip())
    if m: sym[m.group(1)] = int(m.group(2), 16)
img = bytearray(open(os.path.join(F, 'imagen.bin'), 'rb').read()); assert len(img) == 0xB380
pj = sym['PAL_J'] - 0x4000; img[pj:pj + 32] = PAL_J
print('codigo hasta %04X (variables en %04X), sin clave: MISS en %04X' % (sym['FIN_CODIGO'], sym['VARS'], sym['MISS']))
open(os.path.join(F, 'motor_sim.inc'), 'w').write(
    'ROMSLOT equ 0%04Xh\nRAMSLOT equ 0%04Xh\nFACIL equ 0%04Xh\nCARGADOR equ 0%04Xh\nIMG_C_L equ %d\nIMGC_B equ %d\n' %
    (sym['ROMSLOT'], sym['RAMSLOT'], sym['FACIL'], sym['CARGADOR'], 0xF380 - 0xC000, IMGC_B))
open(os.path.join(F, 'musica_sim.inc'), 'w').write('SFX_T equ 0%04Xh\nMUS_REQ equ 0%04Xh\nMUS_ON equ 0%04Xh\nLINEA5 equ 0%04Xh\n' % (sym['SFX_T'], sym['MUS_REQ'], sym['MUS_ON'], sym['LINEA5S']))
subprocess.run([SJ, '--nologo', 'musica.asm'], cwd=F, check=True)
_mb = open(os.path.join(F, 'musica.bin'), 'rb').read(); assert len(_mb) == 0x4000
_rg = open(os.path.join(F, 'musica', 'rags.bin'), 'rb').read(); assert len(_rg) <= 0x4000
blob[_mus_off:_mus_off + 0x4000] = _mb; blob[_mus_off + 0x4000:_mus_off + 0x4000 + len(_rg)] = _rg
open(os.path.join(F, 'datos.inc'), 'w').write('\n'.join(inc) + '\n')
subprocess.run([SJ, '--nologo', 'arranque.asm'], cwd=F, check=True)
b0 = open(os.path.join(F, 'banco0.bin'), 'rb').read(); assert len(b0) == 0x4000
rom = bytearray(b0) + img[0:0x4000] + img[0x4000:0x8000] + img[0x8000:] + b'\xFF' * (0x4000 - (len(img) - 0x8000)) + blob
assert len(rom) <= TAM, hex(len(rom))
rom += b'\xFF' * (TAM - len(rom))
nom = 'Humphrey_MSX2plus_%s.rom' % VER
open(os.path.join(B, nom), 'wb').write(rom)
print(nom, hashlib.sha1(rom).hexdigest(), '%d KB' % (len(rom) // 1024))
