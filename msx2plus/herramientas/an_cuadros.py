# an_cuadros.py: compara cada cuadro capturado (g_cuadros.tcl) con el decorado esperado de la fase 1.
# Excluye las columnas del mundo con enemigos (EN_X .. +24). Cuenta pixeles distintos en la parte visible (x 8-255).
import numpy as np, glob, os, sys
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
G=np.load(os.path.join(R,'trabajo','fase1_idx.npy')); W=G.shape[1]
ENX=[64,208,352,496,640]
malos=0; tot=0
for f in sorted(glob.glob(os.path.join(R,'trabajo','capturas','c*.bin'))):
    d=open(f,'rb').read(); v=np.frombuffer(d[:98304],np.uint8)
    r26,r27,r2=d[98304],d[98305],d[98306]; ram=d[98308:]
    S=ram[0]|ram[1]<<8
    pag={0x1f:0,0x3f:1}.get(r2)
    sv=(r26*8-r27)&255
    Sd=S-((S-sv)&255) if ((S-sv)&255)<8 else S+((sv-S)&255)
    pg=v[pag*32768:pag*32768+32768].reshape(256,128)
    px=np.zeros((256,256),np.uint8); px[:,0::2]=pg>>4; px[:,1::2]=pg&15
    bad=[]
    for x in range(8,256):
        w=Sd+x
        if w>=W or any(e<=w<e+24 for e in ENX): continue
        col=px[12:180,(sv+x)&255]; exp=G[:,w]
        n=int((col!=exp).sum())
        if n: bad.append((x,n))
    tot+=1
    if bad:
        malos+=1
        if malos<=12: print(os.path.basename(f),'S',S,'Sd',Sd,'pag',pag,'cols',bad[:6],'...' if len(bad)>6 else '')
print('cuadros',tot,'con fallos',malos)
