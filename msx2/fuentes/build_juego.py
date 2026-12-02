# Humphrey girado jugable (MSX2): datos y ROM (codigo propio, 28-11-2026).
# Humphrey (c) 1988 Zigurat Software / Made in Spain; programa y graficos de J. Granados.
# python build_juego.py [nombre.rom]  ->  ROM ASCII16 de 512 KB
import os, sys, json, subprocess, hashlib, numpy as np
from PIL import Image
B = os.path.dirname(os.path.abspath(__file__))
G = os.path.join(B, '..')
J0 = open(os.path.join(G, '..', 'fuentes', 'humphrey.bin'), 'rb').read()   # imagen del juego original
SJ = os.environ.get('SJASMPLUS', 'D:/Juegos/RomVault/Claude/herramientas/sjasmplus/sjasmplus-1.24.0.win/sjasmplus.exe')

def pal_bytes(cols):                      # lista de 16 (r, g, b) 0-7 -> 32 bytes del V9938
    out = bytearray()
    for r, g, b in cols: out += bytes([(r << 4) | b, g])
    return bytes(out)

# Paleta del juego (la de los prototipos): 0 = placa del marcador, 1 negro ... 15 blanco
pj = {int(k): tuple(v) for k, v in json.load(open(os.path.join(G, 'trabajo', 'paleta.json'))).items()}
pj[0] = (2, 2, 7)
PJ = [pj.get(i, (0, 0, 0)) for i in range(16)]

# Colores del MSX1 (paleta por defecto del V9938) -> indice de la paleta del juego, y el damero de cada par
TMS = [(0,0,0),(0,0,0),(1,6,1),(3,7,3),(1,1,7),(2,3,7),(5,1,1),(2,6,7),(7,1,1),(7,3,3),(6,6,1),(6,6,4),(1,4,1),(6,2,5),(5,5,5),(7,7,7)]
def cerca(c):
    return min(range(1, 16), key=lambda i: 2*(PJ[i][0]-c[0])**2 + 4*(PJ[i][1]-c[1])**2 + 3*(PJ[i][2]-c[2])**2)
MAPCOL = bytes(cerca(TMS[c]) for c in range(16))
MIXT = bytes(cerca(tuple((TMS[b >> 4][k] + TMS[b & 15][k]) / 2 for k in range(3))) for b in range(256))

# Pantallas (GfxForge): indices y paleta propia de cada una
def abre_pant(n):                                # (29-11, Ruben: fuera "redefinir": en el menu, las filas de debajo suben 16 lineas)
    im = Image.open(os.path.join(G, 'gf', 'imagenes', 'pant', n + '_s5.png')).convert('RGB')
    if n in ('menu', 'menup'):
        a = np.array(im); a[72:162] = a[88:178].copy(); a[162:178] = 0
        for y0, y1 in ((42, 55), (59, 74), (75, 87), (110, 119), (126, 135)): a[y0:y1, 36:70] = 0   # (v1.1: sin las letras T-, J-...: ahi va la flecha)
        dx = 16 if n == 'menu' else 32           # (v1.1, Ruben) NORMAL / TEN PIEDAD alineados con las opciones (X 72)
        f = a[88:108, 30:256 - dx].copy(); a[88:108, 30:256] = 0; a[88:108, 30 + dx:256] = f
        im = Image.fromarray(a)
    return im
def pantalla(n):
    im = np.array(abre_pant(n).convert('RGB')).astype(int)
    q = (im * 7 + 127) // 255
    cols = []
    for c in map(tuple, q.reshape(-1, 3)):
        if c not in cols: cols.append(c)
    assert len(cols) <= 16, (n, len(cols))
    cols.sort(key=lambda c: sum(c))      # el mas oscuro primero
    cols += [(0, 0, 0)] * (16 - len(cols))
    idx = {c: i for i, c in enumerate(cols)}
    H, W = q.shape[:2]
    data = bytes((idx[tuple(q[y, 2*x])] << 4) | idx[tuple(q[y, 2*x+1])] for y in range(H) for x in range(W // 2))
    return data, pal_bytes(cols), H
inc = []
d, p, H = pantalla('final'); assert H == 212
open(os.path.join(B, 'final.bin'), 'wb').write(d + p)
for n, et in (('carga', 'PAL_CARGA'), ('cred', 'PAL_CRED'), ('menu', 'PAL_MENU')):
    d, p, H = pantalla(n)
    open(os.path.join(B, n + '.bin'), 'wb').write(d)
    inc.append('%s:\tdb %s' % (et, ','.join('%d' % v for v in p)))
    print(n, H, 'lineas')
open(os.path.join(B, 'rom_pal.inc'), 'w').write('\n'.join(inc) + '\n')

# Banco 10: marcador, sprites de Humphrey, paleta del juego y tablas de color
F = os.path.join(G, 'fuentes')
marc = open(os.path.join(F, 'marcador.bin'), 'rb').read(); assert len(marc) == 2560
spr = open(os.path.join(F, 'sprites.bin'), 'rb').read(); assert len(spr) == 384
spc = open(os.path.join(F, 'colores.bin'), 'rb').read(); assert len(spc) == 192
b10 = bytearray(); dirs = {}
def tira_menu(n):                                 # lineas 104-123 del menu (la fila de la dificultad)
    im = np.array(abre_pant(n).convert('RGB')).astype(int)
    q = (im * 7 + 127) // 255
    cols = []
    for c in map(tuple, np.array(abre_pant('menu').convert('RGB')).astype(int).reshape(-1, 3) * 7 // 255 if False else ((np.array(abre_pant('menu').convert('RGB')).astype(int) * 7 + 127) // 255).reshape(-1, 3)):
        if c not in cols: cols.append(c)
    cols.sort(key=lambda c: sum(c))
    idx = {c: i for i, c in enumerate(cols)}
    return bytes((idx[tuple(q[y, 2*x])] << 4) | idx[tuple(q[y, 2*x+1])] for y in range(88, 108) for x in range(128))
DEG8 = [15, 11, 11, 11, 9, 9, 9, 8]               # cifras del marcador: blanco, amarillo, naranja, rojo (marcador2.py)
cif = np.ones((8, 80), np.uint8)
for d_ in range(10):
    for r in range(8):
        b_ = J0[0x5110 - 0x4000 + d_ * 8 + r]
        for x in range(8):
            if b_ & (0x80 >> x): cif[r, d_ * 8 + x] = DEG8[r]
CIF = bytes((int(cif[y, 2*x]) << 4) | int(cif[y, 2*x+1]) for y in range(8) for x in range(40))
for nom, d in (('CIF_DIR', CIF), ('MENU_N', tira_menu('menu')), ('MENU_P', tira_menu('menup')), ('MARC_DIR', marc), ('SPR_DIR', spr), ('SPC_DIR', spc), ('PJ_DIR', pal_bytes(PJ)), ('MIXT_DIR', MIXT + MAPCOL)):
    dirs[nom] = 0x8000 + len(b10); b10 += d
open(os.path.join(B, 'banco10.bin'), 'wb').write(b10)
open(os.path.join(B, 'tablas.bin'), 'wb').write(MIXT + MAPCOL)

# Enemigos: 30 tipos x (cuadro 0, cuadro 1, y los dos volteados): en el girado, voltear en horizontal el
# original es voltear en vertical
T = np.load(os.path.join(G, 'trabajo', 'enemigos_girados.npy'))   # (28-11: orientacion del original, salvo los 4 girados; bote en los que no se animaban)
T[27][1] = np.load(os.path.join(G, 'trabajo', 'ardilla_f1b.npy'))   # (29-11, Ruben: la ardilla sin animacion: cola que sube y patas, en vez del bote)
assert T.shape[:2] == (30, 2), T.shape
ene = bytearray()
def pack(img): return bytes((int(img[y, 2*x]) << 4) | int(img[y, 2*x+1]) for y in range(24) for x in range(12))
for t in range(30):
    if t % 14 == 0 and t: ene += bytes(0x4000 - len(ene) % 0x4000) if len(ene) % 0x4000 else b''
    vol = np.flipud if t in (27, 13, 29, 22) else np.fliplr   # el volteado del original: en los girados, de arriba abajo
    for img in (T[t, 0], T[t, 1], vol(T[t, 0]), vol(T[t, 1])): ene += pack(img)
open(os.path.join(B, 'enemigos_rom.bin'), 'wb').write(ene)
with open(os.path.join(B, 'rom_datos.inc'), 'w') as f:
    for k, v in dirs.items(): f.write('%s\tequ %05Xh\n' % (k, v))
    f.write('BANCO10_LARGO\tequ %d\nENE_LARGO\tequ %d\n' % (len(b10), len(ene)))


# Figuras fijas (Humphrey, explosion, sombras): graficos del juego girados; Humphrey coloreado con la hoja de
# tres colores (chaqueta amarilla). Se buscan por su puntero (el que el motor iba a dibujar).
J = open(os.path.join(G, '..', 'fuentes', 'humphrey.bin'), 'rb').read()
def mono(p, cols, rows):
    m = np.zeros((rows, cols * 8), np.uint8); d = np.zeros((rows, cols * 8), np.uint8)
    for c in range(cols):
        for r in range(rows):
            mk = J[p - 0x4000 + (c * rows + r) * 2]; db = J[p - 0x4000 + (c * rows + r) * 2 + 1]
            for x in range(8):
                m[r, c * 8 + x] = 1 - ((mk >> (7 - x)) & 1); d[r, c * 8 + x] = (db >> (7 - x)) & 1
    return m, d                                 # m = 1 opaco
def gira(img): return img                       # (28-11, Ruben: Humphrey y lo suyo como en el tablero original, sin girar)
def desv(img): return (img.shape[0] - img.shape[1]) // 2   # centrado en la caja girada que usa el juego: X + d, Y - d
HOJA = list(np.load(os.path.join(G, 'trabajo', 'humphrey_figs.npy'), allow_pickle=True))
CAND = [(0xB43C, 3, 24), (0xB4CC, 4, 24), (0xB58C, 4, 24), (0xB6DC, 3, 24), (0xB76C, 3, 24), (0xB7FC, 3, 24),
        (0xB88C, 3, 24), (0xB91C, 3, 24), (0xB9AC, 3, 24), (0xBA3C, 4, 32), (0xBB3C, 5, 40), (0xBCCC, 5, 40),
        (0xC00C, 3, 24), (0xC09C, 3, 24), (0xC12C, 3, 24)]
hum = {}
usadas = set()
for p, c, r in CAND:
    m, _ = mono(p, c, r)
    mejor = None
    for i, h in enumerate(HOJA):
        if h.shape != m.shape or i in usadas: continue
        v = ((h > 0) == (m > 0)).mean()
        if mejor is None or v > mejor[0]: mejor = (v, i)
    assert mejor and mejor[0] > 0.9, (hex(p), mejor)
    usadas.add(mejor[1]); hum[p] = HOJA[mejor[1]].astype(np.uint8)
print('Humphrey: 15 cuadros de la hoja encajados')
def monocolor(p, sombra):
    m, d = mono(p, 3, 24)
    out = np.zeros(m.shape, np.uint8)
    if sombra: out[(m == 1) & (d == 0)] = 1
    else: out[(m == 1) & (d == 0)] = 1; out[d == 1] = 15
    return out
fijas = {}                                       # clave -> imagen en el sentido del original
for p in hum: fijas[p] = hum[p]
fijas[0xB43D] = hum[0xB43C][:, ::-1]             # Humphrey de lado volteado (el motor lo voltea en su sitio)
# Girado: lo que en el original va de lado (eje X del mundo) aqui va arriba y abajo, y al reves (Ruben, 28-11):
# de lado mirando a la izquierda (B43C tal cual, X decreciente) -> de espaldas; volteado (B43D) -> de frente;
# de frente (Y del mundo creciente = izquierda de la pantalla) -> de lado a la izquierda; de espaldas -> a la derecha
# (29-11, Ruben: "Humphrey no tiene animacion"): de lado, los 3 pasos de la hoja (B43C, B4CC y B58C, recortados a 24
# con el cuerpo en el mismo sitio); de frente y de espaldas, 2 cuadros que alternan con la x (B43E/B43F, ANOTA H_ANIM)
_L = [hum[0xB43C], hum[0xB4CC][:, 4:28], hum[0xB58C][:, 5:29]]
fijas[0xB43C] = hum[0xB88C]; fijas[0xB43D] = hum[0xB6DC]
fijas[0xB43E] = hum[0xB9AC]; fijas[0xB43F] = hum[0xB76C]
fijas[0xB6DC], fijas[0xB76C], fijas[0xB7FC] = _L[0], _L[1], _L[2]
fijas[0xB88C], fijas[0xB9AC], fijas[0xB91C] = _L[0][:, ::-1], _L[1][:, ::-1], _L[2][:, ::-1]
for p in (0xBE5C, 0xBEEC, 0xBF7C): fijas[p] = monocolor(p, False)
for p in (0xB64C, 0xB64D, 0xC2DC, 0xC2DD, 0xC36C, 0xC36D): fijas[p] = monocolor(p, True)
SITIOS = {0xB43C: 20, 0xB43D: 21, 0xB6DC: 22, 0xB76C: 23, 0xB7FC: 24, 0xB88C: 25, 0xB91C: 26, 0xB9AC: 27,
          0xC00C: 28, 0xC09C: 29, 0xC12C: 70, 0xBE5C: 71, 0xBEEC: 72, 0xBF7C: 73, 0xB64C: 74, 0xB64D: 75,
          0xC2DC: 76, 0xC2DD: 77, 0xC36C: 78, 0xC36D: 79}
P3 = np.zeros((48, 256), np.uint8)               # filas de sitios 2 (lineas 48-71) y 7 (168-191) de la pagina 3
TIRA = np.zeros((256, 44), np.uint8)             # tira izquierda de la pagina 2 (X 0-43): los grandes
ent = []
for p, img in fijas.items():
    g = gira(img); h, w = g.shape
    if p in SITIOS:
        s_ = SITIOS[p]; fila, col = s_ // 10, s_ % 10
        assert (h, w) == (24, 24), hex(p)
        P3[(0 if fila == 2 else 24):(0 if fila == 2 else 24) + 24, col * 24:col * 24 + 24] = g
        ent.append((p, col * 24, fila * 24, 3, w, h, 0))
for p, y0 in ((0xB4CC, 0), (0xB58C, 24), (0xBA3C, 48), (0xBB3C, 80), (0xBCCC, 120), (0xB43E, 176), (0xB43F, 200)):
    g = gira(fijas[p]); h, w = g.shape
    TIRA[y0:y0 + h, :w] = g
    if p not in (0xB4CC, 0xB58C):                # (29-11: ya solo son dibujos de los pasos de lado, sin clave propia)
        ent.append((p, 0, y0, 2, w, h, desv(g)))
for p, sx, sy, fl in ((0xA59C, 6 * 24, 24, 0), (0xA62C, 7 * 24, 24, 0), (0xC1BC, 6 * 24, 24, -128), (0xC24C, 8 * 24, 24, -128)):
    ent.append((p, sx, sy, 3, 24, 24, fl))        # mosca: tipo 17, cargado como el quinto tipo (sitios 16-19)
with open(os.path.join(B, 'figuras.inc'), 'w') as f:
    for p, sx, sy, pg, w, h, d in ent: f.write(chr(9) + 'dw %05Xh' % p + chr(10) + chr(9) + 'db %d,%d,%d,%d,%d,%d' % (sx, sy, pg, w, h, d) + chr(10))
    f.write('NEST\tequ %d\n' % len(ent))
b14 = bytes((int(TIRA[y, 2*x]) << 4) | int(TIRA[y, 2*x+1]) for y in range(224) for x in range(22))
b14 += bytes((int(P3[y, 2*x]) << 4) | int(P3[y, 2*x+1]) for y in range(48) for x in range(128))
# Rotulo FASE nn: letras del menu original (f, a, s, e: 8x16) y cifras del marcador (8x8, dobladas en alto), con
# el degradado del marcador; a la tira derecha de la pagina 2 (X 212-255, lineas 0-47)
MO = np.array(Image.open(os.path.join(G, 'trabajo', 'pant', 'menu_o.png')).convert('RGB')).astype(int)
def letra(r, c): return MO[r*8:r*8+16, c*8:c*8+8].sum(axis=2) > 60
DEG16 = [15, 15, 11, 11, 11, 11, 11, 9, 9, 9, 9, 9, 8, 8, 8, 8]
ROT = np.ones((48, 44), np.uint8)
for k, (r, c) in enumerate(((10, 13), (4, 17), (6, 15), (4, 11))):     # f a s e
    m = letra(r, c)
    for y in range(16):
        for x in range(8):
            if m[y, x]: ROT[y, k*8 + x] = DEG16[y]
for d_ in range(10):
    for y in range(16):
        b_ = J0[0x5110 - 0x4000 + d_ * 8 + y // 2]
        for x in range(8):
            if b_ & (0x80 >> x): ROT[16 + (d_ // 5) * 16 + y, (d_ % 5) * 8 + x] = DEG16[y]
b14 += bytes((int(ROT[y, 2*x]) << 4) | int(ROT[y, 2*x+1]) for y in range(48) for x in range(22))
open(os.path.join(B, 'banco14.bin'), 'wb').write(b14)
Image.fromarray(np.kron(np.vstack([np.hstack([TIRA, np.zeros((256, 4), np.uint8), np.vstack([P3, np.zeros((208, 256), np.uint8)])])]), np.ones((3, 3), np.uint8)) * 16).save(os.path.join(B, 'figuras_muestra.png'))

# Banco 15: menu del motor (como msx2plus/build2.py): filas T, J y R (16 lineas desde 8 * fila + 10) con la opcion
# marcada en azul o en blanco, la barra de abajo del menu (lineas 178-197; fondo de records y fin) y su paleta
_ref = abre_pant('menu').convert('RGB')
_cols = sorted({c for _, c in _ref.getcolors(256)}, key=lambda c: sum(c)); _ix = {c: i for i, c in enumerate(_cols)}
_A = np.array([_ix[tuple(p)] for p in np.array(_ref).reshape(-1, 3).tolist()], np.uint8).reshape(212, 256)
_BL = ((146, 182, 255), (36, 109, 146)); _WH = ((255, 255, 255), (109, 146, 219))
def _nib(a): return bytes((int(a[y, 2*x]) << 4) | int(a[y, 2*x+1]) for y in range(a.shape[0]) for x in range(a.shape[1] // 2))
def _recolor(rows, de, a):
    r = rows.copy()
    for c1, c2 in zip(de, a): r[rows == _ix[c1]] = _ix[c2]
    return r
b15 = bytearray(); d15 = {}
for nm, fila in (('T', 4), ('J', 6), ('R', 8)):
    y = 8 * fila + 10; rows = _A[y:y + 16]
    for suf, de, a in (('W', _BL, _WH), ('B', _WH, _BL)):
        d15['S%s_%s' % (nm, suf)] = len(b15); b15 += _nib(_recolor(rows, de, a))
d15['FONDO'] = len(b15); b15 += _nib(_A[178:198])
_pl = bytearray(32)
for i, c in enumerate(_cols):
    r, g, b_ = (int(round(v * 7 / 255)) for v in c); _pl[2 * i] = (r << 4) | b_; _pl[2 * i + 1] = g
d15['PALM'] = len(b15); b15 += _pl
open(os.path.join(B, 'banco15.bin'), 'wb').write(b15)
_TMS = [(0,0,0),(0,0,0),(62,184,73),(116,208,125),(89,85,224),(128,118,241),(185,94,81),(101,219,239),(219,101,89),(255,137,125),(204,195,94),(222,208,135),(58,162,65),(183,102,181),(204,204,204),(255,255,255)]
TXTMAP = [min(range(len(_cols)), key=lambda k: sum((a - b) ** 2 for a, b in zip(_cols[k], c))) for c in _TMS]
_rgbj = lambda k: tuple(int(round(v * 255 / 7)) for v in PJ[k])
DEG8M = [min(range(len(_cols)), key=lambda k: sum((a - b) ** 2 for a, b in zip(_cols[k], _rgbj(g)))) for g in (15, 11, 11, 11, 9, 9, 9, 8)]
with open(os.path.join(B, 'menu_datos.inc'), 'w') as f:
    for k, v in d15.items(): f.write('%s_BANCO equ 15\n%s_DIR equ 0%04Xh\n' % (k, k, 0x8000 + v))
    for k in ('MENU_N', 'MENU_P', 'PJ_DIR'): f.write('%s equ 0%04Xh\n' % (k, dirs[k]))
    f.write('TXTMAP_DATOS macro\n db ' + ','.join(str(v) for v in TXTMAP) + '\n endm\n')
    f.write('DEG8M_DATOS macro\n db ' + ','.join(str(v) for v in DEG8M) + '\n endm\n')
    _w = len(_cols) - 1                           # (v1.1) la flecha del menu, en el blanco de su paleta: 16 x 9 px
    _fl = [[_w if x < 2 + 2 * min(r, 8 - r) else 0 for x in range(16)] for r in range(9)]
    f.write('FLECHA_DATOS macro' + chr(10) + ' db ' + ','.join(str((_fl[r][2*x] << 4) | _fl[r][2*x+1]) for r in range(9) for x in range(8)) + chr(10) + ' endm' + chr(10))
with open(os.path.join(B, 'rom_datos.inc'), 'a') as f: f.write('REP_LARGO equ %d' % os.path.getsize(os.path.join(B, 'musica', 'reproductor.bin')) + chr(10))
with open(os.path.join(B, 'rom_datos.inc'), 'a') as f: f.write('BANCO15_LARGO\tequ %d\n' % len(b15))
with open(os.path.join(B, 'rom_datos.inc'), 'a') as f: f.write('RAGS_LARGO	equ %d' % os.path.getsize(os.path.join(B, 'musica', 'rags.bin')) + chr(10))
# Bancos 20-31: las casillas rehechas (herramientas/baldosas.py -> trabajo/baldosas.npz), 56 por banco desde el 20,
# y en el 31 su tabla: 257 direcciones de cubo (byte alto de la huella h = 33 h + byte de los 72 de dibujo) y
# entradas de 5 bytes (byte bajo, color, segunda huella s = rlc s xor byte, banco, numero) para BALD_ROM
z_ = np.load(os.path.join(G, 'trabajo', 'baldosas.npz'))
def huella(p):
    h = 0
    for b in p: h = (h * 33 + int(b)) & 0xFFFF
    return h
NB_ = len(z_['col'])
imgs_ = []; nimg_ = {}; cual_ = []                 # casillas con el mismo dibujo final: una sola copia
for i in range(NB_):
    k_ = z_['img'][i].tobytes()
    if k_ not in nimg_: nimg_[k_] = len(imgs_); imgs_.append(z_['img'][i])
    cual_.append(nimg_[k_])
assert len(imgs_) <= 11 * 56 + 41, len(imgs_)
def sitio_(j): return (20 + j // 56, j % 56) if j < 11 * 56 else (31, 15 + j - 11 * 56)   # banco 31: tras la tabla
bald = bytearray(12 * 0x4000)
for j, g_ in enumerate(imgs_):
    bk, n_ = sitio_(j); o_ = (bk - 20) * 0x4000 + n_ * 288
    bald[o_:o_+288] = bytes((int(g_[y, 2*x]) << 4) | int(g_[y, 2*x+1]) for y in range(24) for x in range(12))
ent = {}
for i in range(NB_):
    h = huella(z_['pat'][i]); s2_ = 0
    for b_ in z_['pat'][i]: s2_ = (((s2_ << 1) | (s2_ >> 7)) & 255) ^ int(b_)
    ent.setdefault(h >> 8, []).append(bytes([h & 255, int(z_['col'][i]), s2_]) + bytes(sitio_(cual_[i])))
tabla = bytearray(); dir_ = 0x8000 + 257 * 2; cubos = bytearray()
for hb in range(256):
    cubos += dir_.to_bytes(2, 'little')
    for e in ent.get(hb, []): tabla += e; dir_ += 5
cubos += dir_.to_bytes(2, 'little')
t31 = cubos + tabla; assert len(t31) <= 15 * 288, len(t31)
bald[11 * 0x4000:11 * 0x4000 + len(t31)] = t31
open(os.path.join(B, 'baldosas.bin'), 'wb').write(bald)
print('casillas rehechas', NB_, 'dibujos', len(imgs_))
# Reproductor de los rags (ChipForge) para el segmento 4 y sus direcciones para juego.asm
subprocess.run([SJ, '--nologo', '--sym=reproductor.sym', 'reproductor.asm'], cwd=os.path.join(B, 'musica'), check=True)
import re
with open(os.path.join(B, 'musica', 'rep_sym.inc'), 'w') as f:
    for l in open(os.path.join(B, 'musica', 'reproductor.sym')):
        m_ = re.match(r'(cf_init|cf_frame|cf_stop|cf_sfx_mask|cf_sfx_mix|cf_detected|cf_hzcomp): EQU 0x0000(\w+)', l)
        if m_: f.write('%s equ 0%sh' % m_.groups() + chr(10))
subprocess.run([SJ, '--nologo', '--sym=juego.sym', 'juego.asm'], cwd=B, check=True)
subprocess.run([SJ, '--nologo', 'rom.asm'], cwd=B, check=True)
rom = open(os.path.join(B, 'Humphrey_girado_juego.rom'), 'rb').read()
assert len(rom) == 0x80000, hex(len(rom))
dest = sys.argv[1] if len(sys.argv) > 1 else os.path.join(B, 'Humphrey_girado_juego.rom')
open(dest, 'wb').write(rom)
print(os.path.basename(dest), hashlib.sha1(rom).hexdigest())
