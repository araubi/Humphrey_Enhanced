# personajes2.py (28-11-2026): segundo cuadro de los enemigos ya coloreados (cada zona del dibujo toma el color
# que mas se repite en el primer cuadro, tras encajar los dos) y todas las figuras de Humphrey de la hoja de Ruben.
import numpy as np, json, collections
from PIL import Image
import importlib.util, sys, io, contextlib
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
    h,w=d.shape; lab=np.zeros(d.shape,int); n=0
    for y in range(h):
        for x in range(w):
            if d[y,x] and not lab[y,x]:
                n+=1; st=[(y,x)]; lab[y,x]=n
                while st:
                    cy,cx=st.pop()
                    for dy,dx in ((1,0),(-1,0),(0,1),(0,-1)):
                        ny,nx=cy+dy,cx+dx
                        if 0<=ny<h and 0<=nx<w and d[ny,nx] and not lab[ny,nx]: lab[ny,nx]=n; st.append((ny,nx))
    return lab,n
P1=np.load('trabajo/personajes_idx.npy')            # Humphrey, 2, 21, 25, 27 (primer cuadro)
TIPOS=(2,21,25,27)
GIRADOS={27}            # personajes que se giran 90 grados en sentido horario (Ruben, 28-11): la ardilla, que solo iba de
                        # izquierda a derecha y ahora va de arriba abajo. Los demas, de pie.
salida={}
for k,t in enumerate(TIPOS):
    g1=P1[k+1]; d2,m2=fig(0x927C+t*0x120+0x90)
    d1=(g1>1)
    mejor=None
    for dy in range(-8,9):
        for dx in range(-8,9):
            s=np.roll(np.roll(d1,dy,0),dx,1)
            a=int((s&(d2==1)).sum())
            if mejor is None or a>mejor[0]: mejor=(a,dy,dx)
    _,dy,dx=mejor
    c1=np.roll(np.roll(g1,dy,0),dx,1)
    lab,n=zonas(d2)
    resto=collections.Counter(g1[g1>1].tolist()).most_common(1)[0][0]
    g2=np.zeros((24,24),np.uint8); g2[m2==1]=1
    for z in range(1,n+1):
        px=c1[(lab==z)&(c1>1)]
        g2[lab==z]=collections.Counter(px.tolist()).most_common(1)[0][0] if len(px) else resto
    # lo que en el primer cuadro era negro por dentro pintado (dientes): igual aqui
    dentro=(m2==1)&(d2==0)&(c1>1)
    if t==2: g2[dentro]=c1[dentro]
    if t==27:                                             # la ardilla: el lomo iluminado, como en el primer cuadro
        g0=g2.copy()
        for x in range(24):
            for y in range(24):
                if g0[y,x]==10 and (y==0 or g0[y-1,x]!=10):
                    g2[y,x]=9
                    if y+2<24 and g0[y+1,x]==10 and g0[y+2,x]==10: g2[y+1,x]=9
    if t in GIRADOS: g1,g2=np.rot90(g1,k=-1),np.rot90(g2,k=-1)
    salida[(t,1)]=g1; salida[(t,2)]=g2
    print('tipo',t,'encaje',mejor,'zonas',n)
# Humphrey: todas las casillas de la hoja (fondo de casilla (70,70,70); pagina (110,110,110))
hoja=np.array(Image.open('../trabajo/humphrey_3colores_v118.png').convert('RGB')).astype(int)
def clase(p):
    r,g_,b=p
    if abs(r-58)<25 and abs(g_-162)<25: return 2
    if abs(r-204)<30 and abs(g_-195)<30 and b<140: return 11
    if r>230 and g_>230 and b>230: return 15
    if r<30 and g_<30 and b<30: return 1
    return 0
H,W=hoja.shape[:2]
casilla=np.array([[tuple(hoja[y,x])==(70,70,70) or clase(hoja[y,x])>0 for x in range(W)] for y in range(H)])
casilla[:,:14]=False                                  # (los rotulos HL, H, HS, HP)
vis=np.zeros((H,W),bool); cajas=[]
for y in range(H):
    for x in range(W):
        if casilla[y,x] and not vis[y,x]:
            st=[(y,x)]; vis[y,x]=True; ys=[y]; xs=[x]
            while st:
                cy,cx=st.pop()
                for ddy,ddx in ((1,0),(-1,0),(0,1),(0,-1)):
                    ny,nx=cy+ddy,cx+ddx
                    if 0<=ny<H and 0<=nx<W and casilla[ny,nx] and not vis[ny,nx]: vis[ny,nx]=True; st.append((ny,nx)); ys.append(ny); xs.append(nx)
            if max(ys)-min(ys)>=6: cajas.append((min(ys),min(xs),max(ys)+1,max(xs)+1))
cajas.sort(key=lambda c:(c[0]//20,c[1]))
hum=[]
for y0,x0,y1,x1 in cajas:
    hum.append(np.array([[clase(hoja[y,x]) for x in range(x0,x1)] for y in range(y0,y1)],np.uint8))
print('figuras de Humphrey en la hoja:',len(hum),[h.shape for h in hum])
np.save('trabajo/humphrey_figs.npy',np.array(hum,dtype=object),allow_pickle=True)
np.save('trabajo/enemigos_f1.npy',np.array([salida[(t,f)] for t in TIPOS for f in (1,2)]))
# hoja de muestra
Z=5
filas=[[salida[(t,f)] for t in TIPOS for f in (1,2)], hum[:9], hum[9:]]
alto=sum(max(g.shape[0] for g in f)+6 for f in filas if f); ancho=max(sum(g.shape[1]+6 for g in f) for f in filas if f)
im=Image.new('RGB',(ancho*Z,alto*Z),rgb(PAL[6]))
yy=3
for f in filas:
    if not f: continue
    xx=3
    for g in f:
        for y in range(g.shape[0]):
            for x in range(g.shape[1]):
                if g[y,x]: im.paste(rgb(PAL[int(g[y,x])]),((xx+x)*Z,(yy+y)*Z,(xx+x+1)*Z,(yy+y+1)*Z))
        xx+=g.shape[1]+6
    yy+=max(g.shape[0] for g in f)+6
im.save('../capturas/girado_p12_personajes.png')
