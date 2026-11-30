# pantallas.py (28-11-2026): pasa a SCREEN 5 las pantallas del Humphrey original (carga, creditos, menu).
# Humphrey: Zigurat Software / Made in Spain, 1988; programa y graficos de J. Granados. Las pantallas de partida son
# capturas del juego (256x192, colores del TMS9918). Proceso: (1) cada color del MSX1 pasa a un color de la portada,
# con cambios por zonas (chaqueta amarilla, a peticion de Ruben); (2) las tramas (damero de dos colores, puntos
# sueltos en rejilla) pasan a tonos intermedios lisos; (3) GfxForge (VC-Anvil) cuantiza a 16 colores de MSX2.
# Uso: python herramientas/pantallas.py carga|cred|menu  ->  gf/imagenes/pant/<n>_pre.png (para gf cuantizar)
import sys, numpy as np
from PIL import Image
T={(0,7,0):'N',(247,255,248):'B',(209,199,100):'AO',(225,212,140):'AC',(90,228,128):'VC',(25,210,77):'V',(250,95,93):'RC',
   (211,92,84):'R',(200,212,201):'G',(124,134,232):'AZC',(83,102,215):'AZ',(201,104,178):'MG',(60,246,232):'CI',(36,218,85):'V',(33,200,66):'V'}
def carga(n):
    a=np.array(Image.open('trabajo/pant/%s_o.png'%n).convert('RGB'))
    return np.array([[T[tuple(p)] for p in fila] for fila in a],dtype=object)
def tramas(c):
    """Devuelve (kind, a, b) por pixel: kind 0 liso, 2 damero 50 %, 1 punto suelto en rejilla (25 % de a sobre b)."""
    H,W=c.shape; k=np.zeros((H,W),np.uint8); otro=c.copy()
    for y in range(H-1):
        for x in range(W-1):
            a,b=c[y,x],c[y,x+1]
            if a!=b and c[y+1,x]==b and c[y+1,x+1]==a:
                for (yy,xx) in ((y,x),(y,x+1),(y+1,x),(y+1,x+1)):
                    k[yy,xx]=2; otro[yy,xx]=b if c[yy,xx]==a else a
    for y in range(1,H-1):
        for x in range(1,W-1):
            if k[y,x]: continue
            a=c[y,x]; b=c[y,x+1]
            if a==b: continue
            if all(c[y+dy,x+dx]==b for dy in (-1,0,1) for dx in (-1,0,1) if (dy,dx)!=(0,0)):
                if any(0<=y+dy<H and 0<=x+dx<W and c[y+dy,x+dx]==a for dy,dx in ((0,2),(0,-2),(2,0),(-2,0),(2,2),(-2,-2),(2,-2),(-2,2))):
                    k[y,x]=1; otro[y,x]=b
    return k,otro
if __name__=='__main__':
    n=sys.argv[1]; c=carga(n); k,o=tramas(c)
    print(n,'damero',int((k==2).sum()),'puntos',int((k==1).sum()))
    np.save('trabajo/pant/%s_c.npy'%n,c,allow_pickle=True); np.save('trabajo/pant/%s_k.npy'%n,k); np.save('trabajo/pant/%s_o.npy'%n,o,allow_pickle=True)
