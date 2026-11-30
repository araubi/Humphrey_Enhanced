# an_cuadros2.py: cada cuadro de g_cuadros2.tcl contra el decorado que dice la RAM del juego (mapa, colores, casillas):
# columnas visibles (x 8-255, lineas 12-179) de la pagina que se ve; fuera los huecos de las figuras pintadas.
import numpy as np, glob, os, sys
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,os.path.join(R,'herramientas'))
from bloques import msx1, colorea
cache={}
def bloque(ram,t):
    rd=lambda a,n=1: ram[a-0x4000:a-0x4000+n]
    c=rd(0xD550+t)[0]; cs=tuple(rd(0xDF02+9*(t&0x3F),9))
    k=(cs,c)
    if k not in cache:
        class D: pass
        cache[k]=colorea(msx1(ram,cs,c))
    return cache[k]
malos=0; tot=0
for f in sorted(glob.glob(os.path.join(R,'trabajo','cuadros','q*.bin'))):
    d=open(f,'rb').read(); v=np.frombuffer(d[:98304],np.uint8); r26,r27,r2=d[98304],d[98305],d[98306]; ram=d[98308:]
    peek=lambda a: ram[a-0x4000]; peek16=lambda a: ram[a-0x4000]|ram[a-0x4000+1]<<8
    pag={0x1f:0,0x3f:1}.get(r2); sv=(r26*8-r27)&255
    S=peek16(0xF285)
    # S del cuadro que se ve: el de la RAM puede ir 1-2 px por delante
    cands=[S+k for k in range(-3,4) if ((S+k)&255)==sv]
    if not cands or pag is None: continue
    Sd=cands[0]
    pg=v[pag*32768:pag*32768+32768].reshape(256,128); px=np.zeros((256,256),np.uint8); px[:,0::2]=pg>>4; px[:,1::2]=pg&15
    # huecos de figuras pintadas en esta pagina (OLD0/OLD1: X+1, linea)
    old=0x8740 if pag==0 else 0x8760
    tapa=[]
    for i in range(16):
        x1=peek(old+2*i); y=peek(old+2*i+1)
        if x1: tapa.append(((x1-1)&255,y))
    mapa=np.frombuffer(bytes(ram[0xD300-0x4000:0xD300-0x4000+448]),np.uint8).reshape(7,64)
    bad=[]
    for x in range(8,256):
        w=Sd+x; b=w//24; i=w%24
        if b>=64: continue
        vx=(sv+x)&255
        if any(((vx-tx)&255)<24 for tx,ty in tapa): continue
        exp=np.concatenate([bloque(ram,int(mapa[r,b]))[:,i] for r in range(7)])
        got=px[12:180,vx]
        n=int((exp!=got).sum())
        if n: bad.append((x,n))
    tot+=1
    if bad:
        malos+=1
        if malos<=10: print(os.path.basename(f),'S',Sd,'pag',pag,'malas',len(bad),bad[:5])
print('cuadros',tot,'con fallos',malos)
