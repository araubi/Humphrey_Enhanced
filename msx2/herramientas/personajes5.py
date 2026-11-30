# personajes5.py (28-11-2026): tanda 4, los que faltaban: tipos 0, 1, 7, 11, 15, 22, 24, 26, 28 y la mosca (17).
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
GIRADOS={22}                                               # (Ruben: la tortuga, girada en sentido horario)
RECETA={
 0:  dict(n='tambor con brazos', resto=AM, z=L({'G':NA,'J':NA,'I':NA,'K':NA,'L':B,'P':R,'W':R,'O':R,'V':R})),   # (Ruben: un tambor con brazos que se golpea) brazos color carne, parche blanco, caja roja, cuerdas amarillas
 1:  dict(n='acordeon', resto=AM, z=L({'A':R,'B':R,'C':B}), franja=(5.5,19,B)),   # (Ruben: el amarillo del fuelle, blanco)
 7:  dict(n='rana', resto=AM, z=L({'E':V,'B':B,'C':B,'D':VC}), luz=VC, base=V, ojos=(0,7,2,10), zona2=(((1,6),VC),((1,3),VC)), zona1=(((10,8),B),((7,8),VC),((7,5),VC))),   # (Ruben: la zona pequena de arriba a la derecha del ojo es el parpado)   # (Ruben: el ojo del 2.o cuadro, blanco)
 11: dict(n='conejo en la chistera', resto=GC, z=L({'A':B,'B':B,'C':B,'E':B,'Y':GO,'M':GO,'R':GO,'U':GO,'V':GO,'Z':GO}), zona1=(((15,9),B),), zona2=(((20,15),GO),)),   # (Ruben: la zona pequena bajo la cara es del conejo: blanco)
 15: dict(n='calavera', resto=GC, z=L({'A':B})),
 22: dict(n='tortuga', resto=AM, z=L({'D':AM,'I':AM,'J':AM,'F':V,'G':V,'H':VO,'E':VC,'A':B,'B':B})),
 24: dict(n='corazon', resto=NA, z=L({'D':R,'K':R,'B':AZ,'C':NA}), luz=NA, base=R, poco=True),
 26: dict(n='cocodrilo', resto=AM, z=L({'D':V,'A':B,'B':B}), luz=VC, base=V,   # (Ruben: 2.o cuadro, hilera de dientes blanca y lengua roja)
     zona2=(((14,9),B),((14,11),B),((15,7),B),((15,10),B),((18,8),B),((17,11),B),((16,13),B),((16,8),R),((17,6),R),((16,5),B),((17,4),B),((18,5),B),((19,4),B))),
 28: dict(n='gorila', resto=NA, z={}, gorila=True),
 17: dict(n='mosca', resto=B, z={}, mosca=True),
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
    if 'grandes' in r:                                     # las zonas de ese tamano o mas, de un color (la mosca: cuerpo oscuro, alas blancas)
        for z in range(1,n+1):
            if int((lab==z).sum())>=r['grandes'][0]: g[lab==z]=r['grandes'][1]
    grande=r.get('base') or (max(r['z'].values(),key=lambda c:int((g==c).sum())) if r['z'] else r['resto'])
    if 'luz' in r: luz(g,grande,r['luz'],r.get('poco',False))
    for (y,x),c in r.get('zona1',()):                      # 1.er cuadro: la zona que contiene ese pixel, de ese color
        assert lab[y,x]; g[lab==lab[y,x]]=c
    if 'franja' in r:                                      # 1.er cuadro: las zonas del color "resto" entre esas columnas, de otro color
        x0,x1,c=r['franja']
        for z in range(1,n+1):
            pts=np.argwhere(lab==z)
            if x0<=pts[:,1].mean()<=x1 and g[pts[0][0],pts[0][1]]==r['resto']: g[lab==z]=c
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
    for (y,x),c in r.get('zona2',()):                      # 2.o cuadro: la zona que contiene ese pixel, de ese color
        assert lab2[y,x]; g2[lab2==lab2[y,x]]=c
    if r.get('mosca'):                                     # (Ruben: otro colorido) alas cian, ojo rojo, cuerpo verde oscuro con luz, patas gris oscuro
        for gg,dd in ((g,d),(g2,d2)):
            lb,nn=zonas(dd); y9=min(y for y in range(24) if dd[y,:4].sum()>=2 and y>5)
            for z in range(1,nn+1):
                pts=np.argwhere(lb==z); my,mx=pts[:,0].mean(),pts[:,1].mean()
                gg[lb==z]=CI if len(pts)<=2 and (my<y9 or (my<y9+2 and mx>=4)) else R if mx<10.5 and y9<=my<y9+6 else GO if my>=y9+6 else VO
            for y,x in ((9,3),(10,2)): assert lb[y,x]; gg[lb==lb[y,x]]=R      # (Ruben: esa parte pequena tambien es ojo)
            luz(gg,VO,V)
            pata=np.zeros((24,24),bool); pata[15:,18:]=True; gg[pata&np.isin(gg,(V,VO))]=GO      # (Ruben: lo de abajo a la derecha es otra pata, morada)
    if r.get('gorila'):                                    # (Ruben: quedaba muy oscuro) cara, oreja y labios color carne; pelo marron (el negro de dentro que no es cara); brillos del pelo naranja; dientes blancos
        for gg,dd in ((g,d),(g2,d2)):
            lb,nn=zonas(dd); cara=np.zeros((24,24),bool); gr=np.zeros((24,24),bool)
            for z in range(1,nn+1):
                pts=np.argwhere(lb==z); my,mx=pts[:,0].mean(),pts[:,1].mean()
                if len(pts)>=30: gg[lb==z]=NA; cara|=(lb==z); gr|=(lb==z)
                elif len(pts)>=10: gg[lb==z]=NA; gr|=(lb==z)
                else: gg[lb==z]=B if (my>=17 and 4<=mx<=13 and len(pts)==1) else NA
            for y in range(23):                            # (Ruben: un poco de degradado) luz amarilla arriba en tramos altos, sombra marron en el borde de abajo y de la derecha
                for x in range(23):
                    if not gr[y,x]: continue
                    if (y==0 or not gr[y-1,x]) and y+4<24 and gr[y+1:y+5,x].all(): gg[y,x]=AM
                    elif (not gr[y+1,x] and y>0 and gr[y-1,x]) or (not gr[y,x+1] and gr[y,x-1] and gr[y-1,x]): gg[y,x]=M
            for y in range(1,23):
                for x in range(1,23):
                    if gg[y,x]!=N or not (gg[y-1,x] and gg[y+1,x] and gg[y,x-1] and gg[y,x+1]): continue
                    if (cara[y,:x].any() and cara[y,x:].any()) or (cara[:y,x].any() and cara[y:,x].any()): continue
                    if cara[y-1:y+2,x-1:x+2].any() or (gg[y-1:y+2,x-1:x+2]==AM).any() or (dd[y-1:y+2,x-1:x+2]).any(): continue
                    gg[y,x]=N                              # (Ruben: el pelo, negro; antes marron M)
    if t in GIRADOS: g,g2=np.rot90(g,k=-1),np.rot90(g2,k=-1)
    out+= [g,g2]; nombres.append(r['n'])
np.save('trabajo/enemigos_t4.npy',np.array(out))
Z=6; im=Image.new('RGB',(10*30*Z,2*30*Z),rgb(PAL[12]))
for i,g in enumerate(out):
    cx,cy=(i//2)*30+3,(i%2)*30+3
    for y in range(24):
        for x in range(24):
            if g[y,x]: im.paste(rgb(PAL[int(g[y,x])]),((cx+x)*Z,(cy+y)*Z,(cx+x+1)*Z,(cy+y+1)*Z))
im.save('../capturas/girado_p57_tanda4.png'); print(nombres)
