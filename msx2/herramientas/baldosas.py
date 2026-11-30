# baldosas.py (28-11-2026): las casillas del juego (todas las de las 40 fases, sacadas de la RAM: trabajo/bloques.pkl)
# rehechas como las baldosas de los prototipos (color2.py): sombras de trama quitadas y rehechas en tono oscuro,
# tramas a tonos lisos, giro horario (salvo letreros y simbolos). Deja trabajo/baldosas.npz (claves y bloques 24x24
# ya girados, en indices de la paleta del juego) y una hoja de muestra.
import numpy as np, pickle, collections, sys
from PIL import Image
B, usados = pickle.load(open('trabajo/bloques.pkl', 'rb'))
claves = list(B)
def pinta(k):
    pat, col = k
    a = np.zeros((24, 24), int)
    tin, fon = col >> 4, col & 15
    for i in range(9):
        r, c = i // 3, i % 3
        for y in range(8):
            b = pat[8*i + y]
            for x in range(8):
                a[8*r + y, 8*c + x] = tin if b & (0x80 >> x) else fon
    a[a == 0] = 1
    return a
arr = {k: pinta(k) for k in claves}
negros = {k: int((arr[k] == 1).sum()) for k in claves}
# raiz: el mismo bloque sin la sombra de trama (otro bloque igual con algunos pixeles a negro)
porimg = {}
for k in claves: porimg.setdefault(arr[k].tobytes(), k)
unicos = list(porimg.values())
raiz = {}
for c in unicos:
    mejor = None
    for o in unicos:
        if o == c or negros[o] >= negros[c]: continue
        dif = arr[c] != arr[o]
        n = int(dif.sum())
        if n and n <= 230 and np.all(arr[c][dif] == 1):
            if mejor is None or negros[o] < negros[mejor]: mejor = o
    raiz[c] = mejor
def limpia(c):
    v = set()
    while raiz[c] is not None and c not in v: v.add(c); c = raiz[c]
    return c
PAL = {1:(0,0,0),2:(2,5,2),3:(4,7,3),4:(1,3,1),5:(5,6,7),6:(3,4,6),7:(2,2,4),8:(6,2,1),9:(7,4,2),10:(4,2,1),
       11:(7,6,2),12:(1,3,4),13:(3,6,7),14:(2,2,7),15:(7,7,7)}
OSC = {5:6,6:7,7:1,15:5,3:2,2:4,4:1,9:8,8:10,10:1,13:12,12:1,11:9,14:7,1:1}
LISO = {1:1,2:2,3:3,12:4,4:14,5:14,6:10,7:13,8:8,9:9,10:11,11:11,13:9,14:5,15:15}
def liso(L):
    P = np.pad(L, 2, mode='edge'); h, w = L.shape
    def orto(y, x): return [P[y-1,x], P[y+1,x], P[y,x-1], P[y,x+1]]
    I = np.zeros((h, w), np.uint8)
    for y in range(h):
        for x in range(w):
            yy, xx = y+2, x+2; a = P[yy,xx]; o = orto(yy, xx)
            diag = [P[yy-1,xx-1], P[yy-1,xx+1], P[yy+1,xx-1], P[yy+1,xx+1]]
            otros = [v for v in o if v != a]
            v = LISO[a]
            if len(otros) >= 3 and len(set(otros)) == 1 and sum(1 for d in diag if d == a) >= 2:
                b = otros[0]; n = 0
                for dy, dx in ((-1,0),(1,0),(0,-1),(0,1)):
                    if P[yy+dy,xx+dx] == b and sum(1 for q in orto(yy+dy, xx+dx) if q == a) >= 2: n += 1
                if n >= 2:
                    claro = LISO[a] if a != 1 else LISO[b]
                    v = OSC[claro] if 1 in (a, b) else claro
            I[y, x] = v
    return I
def es_simbolo(a):
    cnt = collections.Counter(a.flatten().tolist()); cnt.pop(1, None)
    return bool(cnt) and (cnt.get(7, 0) >= 300 or cnt.most_common(1)[0][0] in (6, 8, 9, 13))
# letreros y simbolos (Ruben, 27-11: "no los gires"), por su dibujo (los 98 dibujos distintos de trabajo/pats.pkl,
# elegidos a ojo): gema, lupa, bomba, llave inglesa, rayo, BOOM, NO PISAR, TELE TRANS, EXTRA LIFE, STOP, $, flechas,
# OFF, pila, botella y cruz
PATS = pickle.load(open('trabajo/pats.pkl', 'rb'))
SIMB = [15, 71, 74, 76, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 92, 97]
simb_pat = {PATS[i] for i in SIMB}
cache = {}
def rehace(k):
    c = porimg[arr[k].tobytes()]
    if c in cache: return cache[c]
    r = limpia(c)
    I = liso(arr[r])
    m = (arr[c] != arr[r])                                  # pixeles de la sombra de trama
    if m.any():
        P = np.pad(m, 1)
        n = P[:-2,1:-1].astype(int) + P[2:,1:-1] + P[1:-1,:-2] + P[1:-1,2:]
        zona = m | (n >= 2)
        suelo = I != 1
        I = I.copy(); I[zona & suelo] = np.vectorize(OSC.get)(I[zona & suelo])
    G = I if k[0] in simb_pat else np.rot90(I, k=-1).copy()
    cache[c] = G
    return G
orden = sorted(claves, key=lambda k: -usados.get(k, 0))
out = np.array([rehace(k) for k in orden], np.uint8)
print('bloques', len(orden), 'distintos rehechos', len(cache), 'simbolos', sum(1 for k in orden if k[0] in simb_pat),
      'con sombra', sum(1 for c in cache if raiz[c] is not None))
np.savez('trabajo/baldosas.npz', pat=np.array([np.frombuffer(k[0], np.uint8) for k in orden]),
         col=np.array([k[1] for k in orden], np.uint8), img=out, usado=np.array([usados.get(k, 0) for k in orden]))
rgb = lambda c: tuple(int(round(v*255/7)) for v in c)
n = len(orden); cols = 32; filas = (n + cols - 1)//cols
hoja = Image.new('RGB', (cols*26, filas*26))
for i, g in enumerate(out):
    im = Image.new('RGB', (24, 24)); im.putdata([rgb(PAL[int(v)]) for v in g.flatten()])
    hoja.paste(im, ((i % cols)*26, (i//cols)*26))
hoja.save('trabajo/baldosas_hoja.png')
