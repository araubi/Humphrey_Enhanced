# marcador2.py (28-11-2026): marcador nuevo de 256 x 20 para la pantalla de 212 lineas (SCREEN 5, paleta del juego).
# Parte de las formas del marcador original (logotipo, cifras, rotulo e iconos de trabajo/marcador.npy) y las
# vuelve a pintar al estilo MSX2: barra metalica con bisel, ventanas hundidas, cifras y logotipo en degradado con sombra.
# Deja trabajo/marcador20.npy (indices de paleta) y gf/imagenes/marcador20.png (para gf cuantizar --maquina msx2).
import numpy as np, json
from PIL import Image
S=np.load('trabajo/marcador.npy')
PAL={int(k):tuple(v) for k,v in json.load(open('trabajo/paleta.json')).items()}; PAL[0]=(2,2,7)
N,V,VC,VO,GC,GM,GO,R,NA,M,AM,VA,CI,AZ,B=1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
H=20; g=np.zeros((H,256),np.uint8)
# barra: bisel claro arriba, cuerpo gris-azul oscuro, sombra abajo
g[:]=GO; g[0]=GC; g[1]=GM; g[18]=VA; g[19]=N
g[:,0]=GM; g[:,255]=N; g[0,0]=GC
def ventana(x0,x1,y0=4,y1=15):                       # hueco hundido: borde oscuro arriba/izquierda, claro abajo/derecha
    g[y0:y1+1,x0:x1+1]=N
    g[y0-1,x0-1:x1+1]=N; g[y0-1:y1+1,x0-1]=N
    g[y1+1,x0-1:x1+2]=GC; g[y0-1:y1+2,x1+1]=GC
    g[y1+1,x0-1]=GM; g[y0-1,x1+1]=GM
def remache(x,y): g[y,x]=GC; g[y+1,x+1]=N; g[y,x+1]=GM; g[y+1,x]=GM
def forma(x0,x1,y0,y1,val): return (S[y0:y1+1,x0:x1+1]==val)
def pon(mask,x,y,color):                             # color: uno o una lista por fila
    for j in range(mask.shape[0]):
        c=color[j] if isinstance(color,(list,tuple)) else color
        for i in range(mask.shape[1]):
            if mask[j,i]: g[y+j,x+i]=c
DEG8=[B,AM,AM,AM,NA,NA,NA,R]                         # cifras de 8 filas: blanco, amarillo, naranja, rojo
# --- izquierda: puntos
ventana(6,65)
pon(forma(9,22,8,15,11),9,6,CI)                      # "Pts:"
pon(forma(24,63,8,15,15),24,6,DEG8)                  # 5 cifras
# --- centro: logotipo sobre placa azul
PL=0                                                 # p14: la placa, en el color 0 (entrada de paleta propia: cambia de color cuando Humphrey es invulnerable)
g[2:18,72:184]=PL; g[2,72:184]=CI; g[17,72:184]=N; g[2:18,72]=CI; g[2:18,183]=N; g[2,183]=GM; g[17,72]=GM
logo=forma(128-56+2,128+55-2,6,18,15)                # 13 filas
DEG13=[B,B,AM,AM,AM,AM,NA,NA,NA,NA,R,R,R]
sombra=np.zeros_like(logo); sombra[1:,1:]=logo[:-1,:-1]
pon(sombra,74,3,N); pon(logo,74,3,DEG13)
# --- derecha: bandera + contador, y vidas
ventana(190,223)
pon(forma(128+64,128+71,8,15,15),191,6,B)            # bandera a cuadros
pon(forma(128+72,128+95,8,15,15),200,6,DEG8)         # 3 cifras
ventana(230,248)
pon(forma(128+104,128+111,8,15,15),231,6,VC)         # figura de las vidas, en verde Humphrey
pon(forma(128+112,128+119,8,15,15),240,6,DEG8)       # 1 cifra
for x in (2,67,186,226,251):
    for y in (3,15):
        if g[y,x]==GO and g[y+1,x+1]==GO: remache(x,y)
np.save('trabajo/marcador20.npy',g)
rgb=lambda c: tuple(int(round(v*255/7)) for v in c)
im=Image.new('RGB',(256,H))
for y in range(H):
    for x in range(256): im.putpixel((x,y),rgb(PAL[int(g[y,x])]))
im.save('gf/imagenes/marcador20.png'); im.resize((1024,H*4),0).save('../capturas/girado_marcador20.png')
print('colores:',sorted(set(g.flatten().tolist())))
