# personajes.py (28-11-2026): colorea a Humphrey (chaqueta amarilla, de la hoja de Ruben de la v1.18) y a los
# cuatro enemigos de la fase 1 (por zonas del dibujo, con la portada como referencia).
# -> trabajo/personajes_idx.npy (5 x 24 x 24, indices de la paleta; 0 = transparente) y capturas/girado_p6_personajes.png
import numpy as np, json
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
    return lab
N,V,VC,B,R,NA,M,AM,CI,AZ=1,2,3,15,8,9,10,11,13,14
# color de cada zona (en el orden en que salen, A = 1): lo que no se nombra, el color «resto»
RECETA={
 2:  dict(resto=NA, zonas={1:B,2:B,3:B,4:B,5:R}, dientes=(12,14)),          # boca roja con ojos encima y dientes
 21: dict(resto=NA, zonas={1:AM,8:B,9:B}),   # el calvo con barba de la portada: piel naranja, brillo en la calva, barba marron
 25: dict(resto=V, zonas={2:AM,3:B,4:NA,5:R,6:NA,7:R,8:AZ}),                # loro
 27: dict(resto=M, zonas={1:AM,2:AM,3:AM,5:AM,6:NA,7:AM,8:AM}, luz=NA),   # ardilla: marron, con el lomo iluminado
}
figs=[]; monos=[]
for t,r in RECETA.items():
    d,m=fig(0x927C+t*0x120); lab=zonas(d)
    g=np.zeros((24,24),np.uint8); g[m==1]=N
    for y in range(24):
        for x in range(24):
            if d[y,x]:
                c=r['zonas'].get(int(lab[y,x]),r['resto'])
                if 'abajo' in r and y>=r['abajo'][0] and c==r['resto']: c=r['abajo'][1]
                g[y,x]=c
    if 'dientes' in r:                                       # el hueco de la boca, en blanco
        y0,y1=r['dientes']
        for y in range(y0,y1+1):
            for x in range(1,23):
                if m[y,x] and not d[y,x] and all(m[y+dy,x+dx] for dy,dx in ((1,0),(-1,0),(0,1),(0,-1))) and 4<=x<=14: g[y,x]=B
    if r.get('cara'):
        # lo negro de dentro de la cara, de las cejas para abajo, es la barba: marron, menos las cejas
        # (filas 9-12), la boca y el contorno (lo negro que toca el borde de la figura)
        for y in range(13,22):
            for x in range(2,14):
                if m[y,x] and not d[y,x]:
                    dentro=all(m[y+dy,x+dx] for dy,dx in ((1,0),(-1,0),(0,1),(0,-1)) if 0<=y+dy<24 and 0<=x+dx<24)
                    boca=(y>=18 and 4<=x<=11) and not r.get('sin_boca')   # (Ruben: no se le ve la boca, solo el bigote)
                    if dentro and not boca: g[y,x]=M
    if 'luz' in r:
        # volumen: el pixel de arriba del todo de cada tramo vertical del color «resto» y el siguiente, mas claros
        g0=g.copy()
        for x in range(24):
            for y in range(24):
                if g0[y,x]==r['resto'] and (y==0 or g0[y-1,x]!=r['resto']):
                    g[y,x]=r['luz']
                    if y+2<24 and g0[y+1,x]==r['resto'] and g0[y+2,x]==r['resto']: g[y+1,x]=r['luz']
    figs.append(g); monos.append((d,m))
# Humphrey: de la hoja de tres colores (fila H, primera casilla), encajada sobre la figura 01
hoja=np.array(Image.open('../trabajo/humphrey_3colores_v118.png').convert('RGB')).astype(int)
d,m=fig(0xB76C)
def clase(p):
    r,g_,b=p
    if abs(r-58)<25 and abs(g_-162)<25: return V
    if abs(r-204)<30 and abs(g_-195)<30 and b<140: return AM
    if r>230 and g_>230 and b>230: return B
    if r<30 and g_<30 and b<30: return N
    return 0
mejor=None
for oy in range(26,38):
    for ox in range(10,22):
        c=np.array([[clase(hoja[oy+y,ox+x]) for x in range(24)] for y in range(24)])
        acierto=int(((c>1)==(d==1)).sum())
        if mejor is None or acierto>mejor[0]: mejor=(acierto,oy,ox,c)
print('Humphrey en la hoja:',mejor[:3],'de 576')
h=mejor[3].astype(np.uint8); h[(m==1)&(h==0)]=N; h[m==0]=0
figs.insert(0,h); monos.insert(0,(d,m))
np.save('trabajo/personajes_idx.npy',np.array(figs))
# hoja: arriba el original (blanco y negro), abajo coloreado; fondo del suelo
Z=6; W=len(figs)*30*Z; im=Image.new('RGB',(W,2*30*Z),rgb(PAL[6]))
for i,(g,(d,m)) in enumerate(zip(figs,monos)):
    for y in range(24):
        for x in range(24):
            if m[y,x]:
                im.paste((255,255,255) if d[y,x] else (0,0,0),((i*30+3+x)*Z,(3+y)*Z,(i*30+4+x)*Z,(4+y)*Z))
            if g[y,x]:
                im.paste(rgb(PAL[int(g[y,x])]),((i*30+3+x)*Z,(33+y)*Z,(i*30+4+x)*Z,(34+y)*Z))
im.save('../capturas/girado_p9_personajes.png')
# lineas de Humphrey con blanco y amarillo a la vez (un sprite solo puede mezclar un color por linea)
print('lineas de Humphrey con blanco y amarillo:',[y for y in range(24) if (h[y]==B).any() and (h[y]==AM).any()])
