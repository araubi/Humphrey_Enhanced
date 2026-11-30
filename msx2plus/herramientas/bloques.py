# bloques.py: claves de bloque (9 casillas + color) que puede ensenar cada fase y su version de color (SCREEN 5)
import numpy as np, sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fases import *
LISO={0:1,1:1,2:2,3:3,12:4,4:14,5:14,6:10,7:13,8:8,9:9,10:11,11:11,13:9,14:5,15:15}
OSC={5:6,6:7,7:1,15:5,3:2,2:4,4:1,9:8,8:10,10:1,13:12,12:1,11:9,14:7,1:1}
ANIM=(0x20,0x21,0x22)               # losetas moviles (cruz, vertical, horizontal): al moverse ensenan los marcos de E03Dh
def claves(d):
    m=mapa(d); ts=sorted(set(int(v) for v in m.flatten()))
    ks=set()
    def pon(cs,c): ks.add((tuple(cs),c))
    marcos=[tuple(rd(d,0xE03D+9*i,9)) for i in range(3)]
    for t in ts:
        cs=celdas(d,t); c=color(d,t); pon(cs,c)
        if t<0x0B: pon(cs,color(d,t+0x40))
        if (t&0x3F) in ANIM:
            for f in marcos: pon(f,c)
        if t==0x27:
            for v in [0xA1,0xF1]+[x for x in rd(d,0x55EC,6) if x>=0x20]: pon(cs,v)
        if t==0x15:
            v=c
            while True:
                pon(cs,v); v+=0x10
                if v>=0xF0: break
            v=0x21
            while v<0xF0: pon(cs,v); v+=0x10
    return ks
def msx1(d,cs,c):
    fg,bg=c>>4,c&15; b=np.zeros((24,24),np.uint8)
    for k,i in enumerate(cs):
        p=patron(d,i); cy,cx=divmod(k,3)
        for y in range(8):
            for x in range(8): b[cy*8+y,cx*8+x]= fg if p[y]&(0x80>>x) else bg
    return b
def colorea(L, sombra=True):
    """tramas a tonos lisos (como girado/herramientas/color2.py, dentro del bloque) y sombras en tono oscuro"""
    L=L.astype(int).copy(); L[L==0]=1
    P=np.pad(L,2,mode='edge'); h,w=L.shape; I=np.zeros((h,w),np.uint8)
    def orto(y,x): return [P[y-1,x],P[y+1,x],P[y,x-1],P[y,x+1]]
    for y in range(h):
        for x in range(w):
            yy,xx=y+2,x+2; a=P[yy,xx]; o=orto(yy,xx)
            diag=[P[yy-1,xx-1],P[yy-1,xx+1],P[yy+1,xx-1],P[yy+1,xx+1]]
            otros=[v for v in o if v!=a]; v=LISO[a]
            if len(otros)>=3 and len(set(otros))==1 and sum(1 for q in diag if q==a)>=2:
                b=otros[0]; n=0
                for dy,dx in ((-1,0),(1,0),(0,-1),(0,1)):
                    if P[yy+dy,xx+dx]==b and sum(1 for q in orto(yy+dy,xx+dx) if q==a)>=2: n+=1
                if n>=2:
                    claro=LISO[a] if a!=1 else LISO[b]
                    v=OSC[claro] if 1 in (a,b) else claro
            I[y,x]=v
    if not sombra or (L!=1).sum()<60: return I       # (el espacio con estrellas: sin sombras)
    # sombras del original: el dibujo del bloque en puntos sueltos sobre negro (el dibujo AND un damero). Zona de
    # sombra = donde hay al menos 3 puntos sin vecinos de color en cruz (5x5) y ningun par de color pegado (las
    # estrellas, sueltas, no llegan). Alli se rehace el dibujo (un negro con 2 o mas vecinos de color en cruz toma
    # ese color), se colorea como el resto y se pinta un tono mas oscuro (OSC): la baldosa se ve, en sombra.
    Pk=np.pad(L,3,mode='constant',constant_values=1); col=(Pk!=1)
    orto_c=np.zeros_like(col)
    for dy,dx in ((1,0),(-1,0),(0,1),(0,-1)): orto_c|=np.roll(np.roll(col,dy,0),dx,1)
    diag_n=np.zeros(col.shape,int)
    for dy,dx in ((1,1),(1,-1),(-1,1),(-1,-1)): diag_n+=np.roll(np.roll(col,dy,0),dx,1)
    trama=col&~orto_c&(diag_n>=3)                     # damero de relleno (tramas del dibujo, no sombra)
    iso=col&~orto_c&(diag_n<=2); pegado=col&orto_c
    S=np.zeros((h,w),bool)
    for y in range(h):
        for x in range(w):
            yy,xx=y+3,x+3
            if iso[yy-2:yy+3,xx-2:xx+3].sum()>=3 and not pegado[yy-2:yy+3,xx-2:xx+3].any() and not trama[yy,xx]: S[y,x]=True
    if not S.any(): return I
    S2=S.copy()
    for dy in (-1,0,1):
        for dx in (-1,0,1): S2|=np.roll(np.roll(S,dy,0),dx,1)
    S=S2&~trama[3:-3,3:-3]
    S[8:,8:]=False                                    # la sombra que echa un bloque vecino cae en la primera fila o
                                                      # columna de casillas (8 px); dentro, los puntos son del dibujo
    R=L.copy()
    for y,x in zip(*np.nonzero(S)):
        yy,xx=y+3,x+3
        if Pk[yy,xx]!=1: continue
        vec=[Pk[yy+dy,xx+dx] for dy,dx in ((1,0),(-1,0),(0,1),(0,-1)) if Pk[yy+dy,xx+dx]!=1]
        if len(vec)>=2: R[y,x]=max(set(vec),key=vec.count)
    IR=colorea(R,False)
    for y,x in zip(*np.nonzero(S)): I[y,x]=OSC[int(IR[y,x])]
    return I
if __name__=='__main__':
    tot=[]
    for n in range(40):
        ks=claves(ram(n)); tot.append(len(ks))
    print(tot, max(tot))
