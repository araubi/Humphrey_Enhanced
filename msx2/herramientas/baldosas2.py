# baldosas2.py (28-11-2026): las casillas del girado con el mismo coloreado que la version MSX2+ (sus claves por fase y
# su colorea(), aprobado por Ruben: msx2plus/herramientas/bloques.py y los volcados msx2plus/trabajo/fases/fNN.ram),
# mas las que hemos visto en el girado (trabajo/inv: volcados de D300h-E141h), giradas en sentido horario salvo
# letreros y simbolos. Deja trabajo/baldosas.npz (pat = 72 bytes de dibujo, col, img 24x24 girada) y una hoja.
import numpy as np, pickle, glob, sys, os
from PIL import Image
sys.path.insert(0, os.path.join('..', 'msx2plus', 'herramientas'))
from fases import ram, patron
from bloques import claves, colorea
K = {}                                              # (72 bytes, color) -> bloque MSX1 24x24
def msx1(pat, c):
    fg, bg = c >> 4, c & 15; b = np.zeros((24, 24), np.uint8)
    for k in range(9):
        cy, cx = divmod(k, 3)
        for y in range(8):
            v = pat[8*k + y]
            for x in range(8): b[cy*8+y, cx*8+x] = fg if v & (0x80 >> x) else bg
    return b
for n in range(40):
    d = ram(n)
    for cs, c in claves(d):
        pat = b''.join(bytes(patron(d, i)) for i in cs)
        K[(pat, c)] = 1
n2 = len(K)
for f in glob.glob('trabajo/inv/f*.bin'):
    d = open(f, 'rb').read()
    P = lambda a, n: d[a-0xD300:a-0xD300+n]
    mapa = P(0xD300, 448); col = P(0xD550, 256); cs = P(0xD700, 2048); df = P(0xDF02, 576)
    gr = {v & 63 for v in mapa}
    for v in range(256):
        if v & 63 not in gr: continue
        g = v & 63
        K[(b''.join(cs[8*q:8*q+8] for q in df[9*g:9*g+9]), col[v])] = 1
print('claves MSX2+', n2, 'con las del girado', len(K))
PATS = pickle.load(open('trabajo/pats.pkl', 'rb'))
SIMB = {PATS[i] for i in [15, 71, 74, 76, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 92, 97]}
claves_ = sorted(K)
imgs = []
memo = {}
for pat, c in claves_:
    b = msx1(pat, c); kb = b.tobytes()
    if kb not in memo:
        I = colorea(b)
        memo[kb] = I if pat in SIMB else np.rot90(I, k=-1).copy()
    imgs.append(memo[kb])
dist = len({i.tobytes() for i in imgs})
print('dibujos distintos', dist)
np.savez('trabajo/baldosas.npz', pat=np.array([np.frombuffer(k[0], np.uint8) for k in claves_]),
         col=np.array([k[1] for k in claves_], np.uint8), img=np.array(imgs, np.uint8))
PAL = {1:(0,0,0),2:(2,5,2),3:(4,7,3),4:(1,3,1),5:(5,6,7),6:(3,4,6),7:(2,2,4),8:(6,2,1),9:(7,4,2),10:(4,2,1),
       11:(7,6,2),12:(1,3,4),13:(3,6,7),14:(2,2,7),15:(7,7,7)}
rgb = lambda c: tuple(int(round(v*255/7)) for v in c)
u = list({i.tobytes(): i for i in imgs}.values()); cols = 32
hoja = Image.new('RGB', (cols*26, (len(u)+cols-1)//cols*26))
for i, g in enumerate(u):
    im = Image.new('RGB', (24, 24)); im.putdata([rgb(PAL.get(int(v), (0,0,0))) for v in g.flatten()])
    hoja.paste(im, ((i % cols)*26, (i//cols)*26))
hoja.save('trabajo/baldosas_hoja.png')
