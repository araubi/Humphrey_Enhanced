# personajes3.py (28-11-2026): tanda 2 de enemigos (fases 2 y 3): tipos 13, 10, 8, 18, 9, 16, 23 y 12.
# Primer cuadro por receta de zonas; el segundo toma los colores del primero (como personajes2.py).
import numpy as np, json, collections
from PIL import Image
J=open('../msx2/fuentes/humphrey.bin','rb').read()
PAL={int(k):tuple(v) for k,v in json.load(open('trabajo/paleta.json')).items()}
rgb=lambda c: tuple(int(round(v*255/7)) for v in c)
def fig(a,cols=3,filas=24):
    d=np.zeros((filas,cols*8),np.uint8); m=np.zeros((filas,cols*8),np.uint8)
    for c in range(cols):
        for f in range(filas):
            mk=J[a-0x4000+(c*filas+f)*2]; db=J[a-0x4000+(c*filas+f)*2+1]
            for x in range(8):
                d[f,c*8+x]=(db>>(7-x))&1; m[f,c*8+x]=1-((mk>>(7-x))&1)
    return d,m
def zonas(d):
    lab=np.zeros(d.shape,int); n=0
    for y in range(24):
        for x in range(24):
            if d[y,x] and not lab[y,x]:
                n+=1; st=[(y,x)]; lab[y,x]=n
                while st:
                    cy,cx=st.pop()
                    for dy,dx in ((1,0),(-1,0),(0,1),(0,-1)):
                        ny,nx=cy+dy,cx+dx
                        if 0<=ny<24 and 0<=nx<24 and d[ny,nx] and not lab[ny,nx]: lab[ny,nx]=n; st.append((ny,nx))
    return lab,n
N,V,VC,VO,GC,GM,GO,R,NA,M,AM,CI,AZ,B=1,2,3,4,5,6,7,8,9,10,11,13,14,15
L=lambda s: {ord(c)-64 if c<='Z' else ord(c)-96+26: v for c,v in s.items()}       # zonas por letra (A = 1 ... a = 27)
GIRADOS={13}            # el gusano, girado 90 grados en sentido horario (Ruben, 28-11)
RECETA={
 13: dict(n='gusano', resto=NA, z=L({'A':B,'B':B}), luz=AM, base=NA),
 10: dict(n='telefono', resto=AM, z=L({'A':R,'B':R,'E':B})),
 8:  dict(n='calvo con barba', resto=GC, z=L({'A':NA,'B':NA,'R':N})),      # (Ruben: el blanco, negro)
 18: dict(n='duende', resto=B, z=L({'B':V,'A':VO}), luz=VC, base=V),   # (Ruben: la oreja de detras, en verde mas oscuro)
 9:  dict(n='despertador', resto=AM, z=L({'G':B,'B':R,'D':R,'I':M,'J':M})),
 16: dict(n='telefono antiguo', resto=AM, z=L({'B':R,'C':R,'D':R,'A':R,'E':R,'F':R,'G':R,'H':R,'J':R,'M':R,'K':B,'L':B}), luz=NA, base=R, poco=True),   # (Ruben: todo rojo, brazos y manos tambien, con algo de volumen; ojos blancos)
 23: dict(n='arana', resto=M, z=L({'G':B,'H':B}), luz=NA, base=M, ojos=(9,13,2,9)),      # (Ruben: arana; los ojos, abajo a la izquierda: zona G; en el 2.o cuadro, las zonas pequenas de ese rincon)
 12: dict(n='mano', resto=AM, z=L({'A':NA,'B':NA}), luz=AM, base=NA),         # (Ruben: mano, sin dedo blanco)
}
def luz(g,resto,claro,poco=False):
    g0=g.copy()
    for x in range(24):
        for y in range(24):
            if g0[y,x]==resto and (y==0 or g0[y-1,x]!=resto):
                if poco:                                   # solo un pixel, y solo en tramos de 5 o mas
                    if y+4<24 and all(g0[y+k,x]==resto for k in range(1,5)): g[y,x]=claro
                    continue
                g[y,x]=claro
                if y+2<24 and g0[y+1,x]==resto and g0[y+2,x]==resto: g[y+1,x]=claro
out=[]; nombres=[]
for t,r in RECETA.items():
    d,m=fig(0x927C+t*0x120); lab,n=zonas(d)
    g=np.zeros((24,24),np.uint8); g[m==1]=N
    for z in range(1,n+1): g[lab==z]=r['z'].get(z,r['resto'])
    grande=r.get('base') or max(r['z'].values(),key=lambda c:int((g==c).sum()))
    if 'luz' in r: luz(g,grande,r['luz'],r.get('poco',False))
    # segundo cuadro
    d2,m2=fig(0x927C+t*0x120+0x90); d1=(g>1); mejor=None
    for dy in range(-8,9):
        for dx in range(-8,9):
            a=int((np.roll(np.roll(d1,dy,0),dx,1)&(d2==1)).sum())
            if mejor is None or a>mejor[0]: mejor=(a,dy,dx)
    c1=np.roll(np.roll(g,mejor[1],0),mejor[2],1); lab2,n2=zonas(d2)
    g2=np.zeros((24,24),np.uint8); g2[m2==1]=N
    for z in range(1,n2+1):
        px=c1[(lab2==z)&(c1>1)]
        g2[lab2==z]=collections.Counter(px.tolist()).most_common(1)[0][0] if len(px) else r['resto']
    if 'luz' in r: luz(g2,grande,r['luz'],r.get('poco',False))
    if 'ojos' in r:                                        # ojos del segundo cuadro: zonas pequenas dentro de la caja
        y0,y1,x0,x1=r['ojos']
        for z in range(1,n2+1):
            pts=np.argwhere(lab2==z)
            if len(pts)<=10 and y0<=pts[:,0].mean()<=y1 and x0<=pts[:,1].mean()<=x1: g2[lab2==z]=B
    if t in GIRADOS: g,g2=np.rot90(g,k=-1),np.rot90(g2,k=-1)
    out+= [g,g2]; nombres.append(r['n'])
np.save('trabajo/enemigos_t2.npy',np.array(out))
Z=6; im=Image.new('RGB',(8*30*Z,2*30*Z),rgb(PAL[6]))
for i,g in enumerate(out):
    cx,cy=(i//2)*30+3,(i%2)*30+3
    for y in range(24):
        for x in range(24):
            if g[y,x]: im.paste(rgb(PAL[int(g[y,x])]),((cx+x)*Z,(cy+y)*Z,(cx+x+1)*Z,(cy+y+1)*Z))
im.save('../capturas/girado_p21_tanda2.png'); print(nombres)
