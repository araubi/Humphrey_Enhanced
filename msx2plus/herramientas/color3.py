# color3.py (28-11-2026, MSX2+): las baldosas de la fase 1 en SCREEN 5 en su ORIENTACION ORIGINAL.
# Es girado/herramientas/color2.py sin el giro: mismos bloques limpios, tramas a tonos lisos y paleta de 15.
# La sombra proyectada de los bloques verdes va 7 px hacia ABAJO A LA DERECHA (la luz arriba a la izquierda):
# es la misma luz que en la version girada (alli abajo a la izquierda) deshaciendo el giro horario.
# Sale trabajo/fase1_idx.npy (168 x 768, indices de la paleta) y trabajo/fase1.png
import numpy as np, json, collections, os
from PIL import Image
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GI=os.path.join(R,'..','girado')
COLS=96
M=np.load(os.path.join(GI,'trabajo','mundo.npy'))[:,:COLS*8].astype(int); M[M==0]=1
h,w=M.shape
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
        dif=arr[c]!=arr[o]; n=int(dif.sum())
        if n and n<=230 and np.all(arr[c][dif]==1):
            if mejor is None or negros[o]<negros[mejor]: mejor=o
    raiz[c]=mejor
def limpia(c):
    v=set()
    while raiz[c] is not None and c not in v: v.add(c); c=raiz[c]
    return c
L=np.zeros_like(M); alto=np.zeros((h,w),bool)
for c,ks in uni.items():
    a=arr[limpia(c)]
    cnt=collections.Counter(a.flatten().tolist()); cnt.pop(1,None)
    verde=bool(cnt) and cnt.most_common(1)[0][0] in (2,3,12)
    for by,bx in ks:
        L[by*24:by*24+24,bx*24:bx*24+24]=a; alto[by*24:by*24+24,bx*24:bx*24+24]=verde
PAL={int(k):tuple(v) for k,v in json.load(open(os.path.join(GI,'trabajo','paleta.json'))).items()}
OSC={5:6,6:7,7:1,15:5,3:2,2:4,4:1,9:8,8:10,10:1,13:12,12:1,11:9,14:7,1:1}
LISO={1:1,2:2,3:3,12:4,4:14,5:14,6:10,7:13,8:8,9:9,10:11,11:11,13:9,14:5,15:15}
P=np.pad(L,2,mode='edge')
def orto(y,x): return [P[y-1,x],P[y+1,x],P[y,x-1],P[y,x+1]]
I=np.zeros((h,w),np.uint8)
for y in range(h):
    for x in range(w):
        yy,xx=y+2,x+2; a=P[yy,xx]; o=orto(yy,xx)
        diag=[P[yy-1,xx-1],P[yy-1,xx+1],P[yy+1,xx-1],P[yy+1,xx+1]]
        otros=[v for v in o if v!=a]; v=LISO[a]
        if len(otros)>=3 and len(set(otros))==1 and sum(1 for d in diag if d==a)>=2:
            b=otros[0]; n=0
            for dy,dx in ((-1,0),(1,0),(0,-1),(0,1)):
                if P[yy+dy,xx+dx]==b and sum(1 for q in orto(yy+dy,xx+dx) if q==a)>=2: n+=1
            if n>=2:
                claro=LISO[a] if a!=1 else LISO[b]
                v=OSC[claro] if 1 in (a,b) else claro
        I[y,x]=v
S=np.zeros((h,w),bool)
for d in range(1,8): S[d:,d:] |= alto[:h-d,:w-d]          # 7 px abajo a la derecha
S &= ~alto
suelo=I!=1
G=I.copy(); G[S&suelo]=np.vectorize(OSC.get)(I[S&suelo])
np.save(os.path.join(R,'trabajo','fase1_idx.npy'),G)
rgb=lambda c: tuple(int(round(v*255/7)) for v in c)
im=Image.new('RGB',(w,h)); im.putdata([rgb(PAL[int(v)]) for v in G.flatten()]); im.save(os.path.join(R,'trabajo','fase1.png'))
print('fase 1:',G.shape,'colores',sorted(set(G.flatten().tolist())))
