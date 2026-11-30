# color.py: decorado girado (sentido horario) con las tramas de damero pasadas a tonos lisos -> gf/imagenes/
import numpy as np
from PIL import Image
PAL=[(0,0,0),(0,0,0),(62,184,73),(116,208,125),(89,85,224),(128,118,241),(185,94,81),(101,219,239),(219,101,89),(255,137,125),(204,195,94),(222,208,135),(58,162,65),(183,102,181),(204,204,204),(255,255,255)]
COLS=96
M=np.load('trabajo/mundo.npy')[:,:COLS*8].astype(int)
M[M==0]=1
h,w=M.shape
rgb=np.array(PAL)[M].astype(int)
out=rgb.copy()
P=np.pad(M,2,mode='edge')
def orto(y,x): return [P[y-1,x],P[y+1,x],P[y,x-1],P[y,x+1]]
for y in range(h):
    for x in range(w):
        yy,xx=y+2,x+2
        a=P[yy,xx]
        o=orto(yy,xx)
        diag=[P[yy-1,xx-1],P[yy-1,xx+1],P[yy+1,xx-1],P[yy+1,xx+1]]
        otros=[v for v in o if v!=a]
        if len(otros)>=3 and len(set(otros))==1 and sum(1 for v in diag if v==a)>=2:
            b=otros[0]
            # trama de verdad: los vecinos del otro color tambien estan rodeados de este (una estrella suelta no)
            n=0
            for dy,dx in ((-1,0),(1,0),(0,-1),(0,1)):
                if P[yy+dy,xx+dx]==b and sum(1 for v in orto(yy+dy,xx+dx) if v==a)>=2: n+=1
            if n>=2: out[y,x]=(np.array(PAL[a])+np.array(PAL[b]))//2
orig=Image.fromarray(rgb.astype(np.uint8)); col=Image.fromarray(out.astype(np.uint8))
# giro en sentido horario: la derecha del original queda abajo
orig.rotate(-90,expand=True).save('gf/imagenes/fase1_original.png')
col.rotate(-90,expand=True).save('gf/imagenes/fase1_liso.png')
print(col.size, len(set(map(tuple,out.reshape(-1,3)))),'colores')
