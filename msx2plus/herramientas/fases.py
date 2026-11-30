# fases.py: lee los volcados de RAM de cada fase (trabajo/fases/fNN.ram = 4000h-FFFFh tras preparar la fase)
import numpy as np, os
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def ram(n): return open(os.path.join(R,'trabajo','fases','f%02d.ram'%n),'rb').read()
def rd(d,a,n=1): return d[a-0x4000:a-0x4000+n]
def mapa(d): return np.frombuffer(rd(d,0xD300,7*64),np.uint8).reshape(7,64)
def color(d,t): return rd(d,0xD550+t)[0]
def celdas(d,t): g=t&0x3F; return tuple(rd(d,0xDF02+9*g,9))
def patron(d,i): return rd(d,0xD700+8*i,8)
def bloque(d,t,col=None):
    """24x24 indices de color MSX1 del bloque de tipo t (color = D550[t] o el dado)"""
    c=color(d,t) if col is None else col; fg,bg=c>>4,c&15
    b=np.zeros((24,24),np.uint8); cs=celdas(d,t)
    for k,i in enumerate(cs):
        p=patron(d,i); cy,cx=divmod(k,3)
        for y in range(8):
            for x in range(8): b[cy*8+y,cx*8+x]= fg if p[y]&(0x80>>x) else bg
    return b
def mundo(d,cols=None):
    m=mapa(d)
    if cols is None:
        nz=[c for c in range(64) if any(m[:,c]!=0x0B)]; cols=max(nz)+2
    W=np.zeros((168,cols*24),np.uint8)
    for r in range(7):
        for c in range(cols): W[r*24:r*24+24,c*24:c*24+24]=bloque(d,int(m[r,c]))
    return W
PAL1=[(0,0,0),(0,0,0),(62,184,73),(116,208,125),(89,85,224),(128,118,241),(185,94,81),(101,219,239),(219,101,89),(255,137,125),(204,195,94),(222,208,135),(58,162,65),(183,102,181),(204,204,204),(255,255,255)]
J=open(os.path.join(R,'..','fuentes','humphrey.bin'),'rb').read()     # imagen original 4000h-E28Fh
def graf(buf,a,cols,filas,base=0x4000):
    m=np.zeros((filas,cols*8),np.uint8); g=np.zeros((filas,cols*8),np.uint8)
    for c in range(cols):
        for y in range(filas):
            mk=buf[a-base+(c*filas+y)*2]; db=buf[a-base+(c*filas+y)*2+1]
            for x in range(8): m[y,c*8+x]=1-((mk>>(7-x))&1); g[y,c*8+x]=(db>>(7-x))&1
    return m,g
def tabla_fig(d):
    t=[]
    for n in range(0x2A):
        e=rd(d,0x78C8+4*n,4); t.append((e[0]|e[1]<<8,e[2],e[3]))
    return t
