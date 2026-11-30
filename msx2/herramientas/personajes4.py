# personajes4.py (28-11-2026): tanda 3 de enemigos (fases 4 y 5): tipos 29, 19, 6, 4, 14, 5, 3 y 20.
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
GIRADOS={29}            # el caracol, girado 90 grados en sentido horario (Ruben, 28-11)
RECETA={
 29: dict(n='caracol', resto=AM, z=L({'A':B,'B':B,'G':AM,'F':AM,'H':NA,'O':R,'C':NA,'E':R,'K':R,'I':NA,'P':NA}), ojos=(2,7,0,10)),   # (Ruben: el otro ojo, blanco tambien en el 2.o cuadro)
 19: dict(n='pez', resto=NA, z=L({'C':AZ,'A':B,'B':B,'E':NA}), luz=CI, base=AZ),   # (Ruben: ojos blancos)
 6:  dict(n='el de las gafas de sol', resto=B, z=L({'F':NA,'E':NA,'A':AM,'D':AM})),      # (Ruben: la frente, color carne como el resto)
 4:  dict(n='tijeras', resto=GM, z=L({'A':GC,'B':GM,'C':GC})),      # (Ruben: el mango, azul como el resto; la hoja de arriba, mas oscura)      # (Ruben: la hoja de arriba, azul mas oscuro en vez de blanco)
 14: dict(n='bicho azul', resto=CI, z=L({'E':AZ,'A':CI,'B':CI,'C':B,'D':B})),   # (Ruben: arriba, los parpados en azul claro; debajo, los ojos en blanco)
 5:  dict(n='casco', resto=CI, z=L({'A':R,'C':B})),
 3:  dict(n='conejo en la chistera', resto=GC, z=L({'D':B,'E':NA,'F':NA,'P':AZ})),
 20: dict(n='serpiente', resto=AM, z=L({'C':V,'A':B,'B':B}), luz=VC, base=V, ojos=(0,5,2,11)),   # (Ruben: ojos blancos tambien en el 2.o cuadro)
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
    if 'mangos' in r:                                      # tijeras abiertas: lo de la derecha son los mangos
        x0,c=r['mangos']
        for z in range(1,n2+1):
            pts=np.argwhere(lab2==z)
            if pts[:,1].mean()>=x0: g2[lab2==z]=c
    if 'parpados' in r:                                    # 2.o cuadro con los ojos cerrados: lo blanco de arriba, del color dado
        ymax,c=r['parpados']
        for z in range(1,n2+1):
            pts=np.argwhere(lab2==z)
            if pts[:,0].mean()<=ymax and g2[pts[0][0],pts[0][1]]==B: g2[lab2==z]=c
    if 'ojos' in r:                                        # ojos del segundo cuadro: zonas pequenas dentro de la caja
        y0,y1,x0,x1=r['ojos']
        for z in range(1,n2+1):
            pts=np.argwhere(lab2==z)
            if len(pts)<=10 and y0<=pts[:,0].mean()<=y1 and x0<=pts[:,1].mean()<=x1: g2[lab2==z]=B
    if t in GIRADOS: g,g2=np.rot90(g,k=-1),np.rot90(g2,k=-1)
    out+= [g,g2]; nombres.append(r['n'])
np.save('trabajo/enemigos_t3.npy',np.array(out))
Z=6; im=Image.new('RGB',(8*30*Z,2*30*Z),rgb(PAL[12]))
for i,g in enumerate(out):
    cx,cy=(i//2)*30+3,(i%2)*30+3
    for y in range(24):
        for x in range(24):
            if g[y,x]: im.paste(rgb(PAL[int(g[y,x])]),((cx+x)*Z,(cy+y)*Z,(cx+x+1)*Z,(cy+y+1)*Z))
im.save('../capturas/girado_p31_tanda3.png'); print(nombres)
