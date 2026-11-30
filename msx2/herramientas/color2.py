# color2.py (28-11-2026): baldosas de la fase 1 para SCREEN 5 con paleta propia y sombras proyectadas.
#  1. Reconoce los bloques de 24x24 del original y quita sus sombras de trama (un bloque «sombreado» es otro
#     bloque con algunos pixeles pasados a negro).
#  2. Pasa las tramas de damero a tonos lisos y lleva cada color a una paleta de 15 colores con rampas.
#  3. Gira en sentido horario y proyecta la sombra de los bloques altos (los verdes) sobre el suelo.
# Deja gf/imagenes/fase1_sombra.png (para gf cuantizar / tileset), trabajo/fase1_idx.npy y trabajo/paleta.json
import numpy as np, json, collections
from PIL import Image
COLS=96
M=np.load('trabajo/mundo.npy')[:,:COLS*8].astype(int); M[M==0]=1
h,w=M.shape
# --- 1. bloques limpios
B={}
for by in range(h//24):
    for bx in range(w//24):
        B[(by,bx)]=M[by*24:by*24+24,bx*24:bx*24+24]
uni={}
for k,b in B.items(): uni.setdefault(b.tobytes(),[]).append(k)
claves=list(uni); arr={c:np.frombuffer(c,dtype=M.dtype).reshape(24,24) for c in claves}
negros={c:int((arr[c]==1).sum()) for c in claves}
raiz={}
for c in claves:
    mejor=None
    for o in claves:
        if o==c or negros[o]>=negros[c]: continue
        dif=arr[c]!=arr[o]
        n=int(dif.sum())
        if n and n<=230 and np.all(arr[c][dif]==1):       # c = o con pixeles a negro
            if mejor is None or negros[o]<negros[mejor]: mejor=o
    raiz[c]=mejor
def limpia(c):
    v=set()
    while raiz[c] is not None and c not in v: v.add(c); c=raiz[c]
    return c
L=np.zeros_like(M)
alto=np.zeros((h,w),bool)                                  # bloques altos: los verdes
simb=[]                                                    # bloques con letras o simbolos: no se giran (Ruben, 27-11)
for c,ks in uni.items():
    r=limpia(c); a=arr[r]
    cnt=collections.Counter(a.flatten().tolist()); cnt.pop(1,None)
    verde=bool(cnt) and cnt.most_common(1)[0][0] in (2,3,12)
    es_simb=bool(cnt) and (cnt.get(7,0)>=300 or cnt.most_common(1)[0][0] in (6,8,9,13))   # letreros y rayos
    for by,bx in ks:
        if es_simb: simb.append((by,bx))
        L[by*24:by*24+24,bx*24:bx*24+24]=a
        alto[by*24:by*24+24,bx*24:bx*24+24]=verde
print('bloques distintos',len(claves),'-> limpios',len({limpia(c) for c in claves}))
# --- 2. tramas a tonos lisos, como parejas (a, b) -> indice de la paleta nueva
PAL={1:(0,0,0),2:(2,5,2),3:(4,7,3),4:(1,3,1),5:(5,6,7),6:(3,4,6),7:(2,2,4),8:(6,2,1),9:(7,4,2),10:(4,2,1),
     11:(7,6,2),12:(1,3,4),13:(3,6,7),14:(2,2,7),15:(7,7,7)}   # 11 amarillo (2|9), 13 cian (2|13 = 15)
OSC={5:6,6:7,7:1,15:5,3:2,2:4,4:1,9:8,8:10,10:1,13:12,12:1,11:9,14:7,1:1}      # un tono mas oscuro
LISO={1:1,2:2,3:3,12:4,4:14,5:14,6:10,7:13,8:8,9:9,10:11,11:11,13:9,14:5,15:15}  # color del MSX1 -> paleta nueva
P=np.pad(L,2,mode='edge')
def orto(y,x): return [P[y-1,x],P[y+1,x],P[y,x-1],P[y,x+1]]
I=np.zeros((h,w),np.uint8)
for y in range(h):
    for x in range(w):
        yy,xx=y+2,x+2; a=P[yy,xx]; o=orto(yy,xx)
        diag=[P[yy-1,xx-1],P[yy-1,xx+1],P[yy+1,xx-1],P[yy+1,xx+1]]
        otros=[v for v in o if v!=a]
        v=LISO[a]
        if len(otros)>=3 and len(set(otros))==1 and sum(1 for d in diag if d==a)>=2:
            b=otros[0]; n=0
            for dy,dx in ((-1,0),(1,0),(0,-1),(0,1)):
                if P[yy+dy,xx+dx]==b and sum(1 for q in orto(yy+dy,xx+dx) if q==a)>=2: n+=1
            if n>=2:                                       # trama: el tono intermedio de la pareja
                claro=LISO[a] if a!=1 else LISO[b]
                v=OSC[claro] if 1 in (a,b) else claro
        I[y,x]=v
# --- 3. giro horario y sombra: la luz viene de arriba a la derecha (como queda el relieve girado)
G=np.rot90(I,k=-1).copy(); A=np.rot90(alto,k=-1)
for by,bx in simb:                                         # (y, x) -> (x, h-1-y): el bloque, derecho, en su sitio girado
    G[bx*24:bx*24+24, h-24-by*24:h-by*24]=I[by*24:by*24+24,bx*24:bx*24+24]
print('bloques con letras o simbolos, sin girar:',len(simb))
H,W=G.shape
S=np.zeros((H,W),bool)
for d in range(1,8):                                       # sombra de 7 px hacia abajo a la izquierda
    S[d:,:W-d] |= A[:H-d,d:]
S &= ~A
suelo=G!=1
G2=G.copy()
G2[S&suelo]=np.vectorize(OSC.get)(G[S&suelo])
np.save('trabajo/fase1_idx.npy',G2)
json.dump({str(k):v for k,v in PAL.items()},open('trabajo/paleta.json','w'))
rgb=lambda c: tuple(int(round(v*255/7)) for v in c)
for nombre,g in (('fase1_sombra',G2),('fase1_sin_sombra',G)):
    im=Image.new('RGB',(W,H)); im.putdata([rgb(PAL[int(v)]) for v in g.flatten()]); im.save('gf/imagenes/%s.png'%nombre)
print('colores usados',sorted(set(G2.flatten().tolist())))
