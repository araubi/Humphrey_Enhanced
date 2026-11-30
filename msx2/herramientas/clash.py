# clash.py (28-11-2026): quita el "color clash" heredado del MSX1 (en SCREEN 2 cada tramo de 8x1 solo admite dos colores,
# y dentro de una figura quedan trozos de otro color cortados justo en las columnas multiplo de 8).
# Se buscan fronteras verticales rectas entre dos colores (sin contorno negro entre ellos) que caen exactamente en
# una columna multiplo de 8 durante 3 filas o mas: eso no lo dibuja nadie a mano, es el limite de la casilla.
# Solo cuentan las fronteras entre dos lisos o entre dos tramas con negro (un liso junto a su trama es sombreado).
# En cada fila de esa frontera, el tramo mas corto de los dos (hasta 16 px) toma el color del mas largo.
import numpy as np
def quita(c, k, o, filas=3, corto=16, verb=False, caja=None):      # caja = (x0, y0, x1, y1): solo ahi (los rotulos y logotipos tienen bordes rectos de verdad)
    H,W=c.shape
    tono=np.empty((H,W),dtype=object)                 # color que no es negro (None = contorno o negro liso)
    for y in range(H):
        for x in range(W):
            a=c[y,x]; b=o[y,x] if k[y,x] else a
            if a==b: tono[y,x]= None if a=='N' else a                    # liso
            elif 'N' in (a,b): tono[y,x]=(b if a=='N' else a)+'*'           # trama con negro: el color y la marca de trama
            else: tono[y,x]='+'.join(sorted((a,b)))                       # trama de dos colores: no se toca
    def pon(y,x,t,nuevo):
        t0,n0=t.rstrip('*'),nuevo.rstrip('*')
        if c[y,x]==t0: c[y,x]=n0
        if o[y,x]==t0: o[y,x]=n0
        tono[y,x]=nuevo
    hechos=0
    for vuelta in range(3):
        cambios=0
        for x in range(8,W,8):
            y=0
            while y<H:
                a,b=tono[y,x-1],tono[y,x]
                if caja and not (caja[0]<=x<=caja[2] and caja[1]<=y<=caja[3]): y+=1; continue
                if a is None or b is None or a==b or '+' in a or '+' in b or (a[-1]=='*')!=(b[-1]=='*'): y+=1; continue    # solo entre lisos o entre tramas
                y1=y
                while y1<H and tono[y1,x-1]==a and tono[y1,x]==b: y1+=1
                if y1-y>=filas:
                    # Entre dos tramas: la casilla que ademas tiene pixeles lisos de su mismo color es la que "mando"
                    # (el color liso obligo a pintar la trama de ese color): su trama es la que se corrige.
                    vl=vr=0
                    if False and a[-1]=='*':              # (probado en creditos: no distingue bien; desactivado, se usa cambia() a mano)
                        for yy in range(y,y1):
                            if any(c[yy,xx]==a[:-1] and not k[yy,xx] for xx in range(x-8,x)): vl+=1
                            if any(c[yy,xx]==b[:-1] and not k[yy,xx] for xx in range(x,min(x+8,W))): vr+=1
                    for yy in range(y,y1):
                        xl=x-1
                        while xl>=0 and tono[yy,xl]==a: xl-=1
                        xr=x
                        while xr<W and tono[yy,xr]==b: xr+=1
                        la,lb=x-1-xl,xr-x
                        if vl!=vr: izq = vl>vr                     # se corrige el lado que mando
                        else: izq = la<lb
                        if izq and la<=corto:
                            for xx in range(xl+1,x): pon(yy,xx,a,b)
                            cambios+=la
                        elif not izq and lb<=corto and (vl!=vr or lb<la):
                            for xx in range(x,xr): pon(yy,xx,b,a)
                            cambios+=lb
                    # una trama corregida: el resto de ese mismo trozo de trama (pegado, tambien en diagonal) va con ella
                    if a[-1]=='*' and vl!=vr:
                        viejo,nuevo,x0=(a,b,x-1) if vl>vr else (b,a,x)
                        pila=[(yy,x0+dx) for yy in range(y-2,y1+2) for dx in (-1,0,1) if 0<=yy<H and 0<=x0+dx<W and tono[yy,x0+dx]==viejo]
                        visto=set(pila); 
                        while pila and len(visto)<=300:
                            cy,cx=pila.pop()
                            for dy in (-2,-1,0,1,2):
                                for dx in (-2,-1,0,1,2):
                                    ny,nx=cy+dy,cx+dx
                                    if 0<=ny<H and 0<=nx<W and (ny,nx) not in visto and tono[ny,nx]==viejo: visto.add((ny,nx)); pila.append((ny,nx))
                        if len(visto)<=300:
                            for (py,px) in visto: pon(py,px,viejo,nuevo)
                            cambios+=len(visto)
                    if verb: print('  frontera',a,'|',b,'x =',x,'filas',y,'-',y1-1)
                y=y1
        hechos+=cambios
        if not cambios: break
    return hechos

def cambia(c, k, o, semillas, tope=400):
    """Correcciones a mano: semillas = [(y, x, color nuevo)]. El trozo de trama (o liso) que contiene ese pixel, siguiendo
    los pixeles del mismo tono a 2 de distancia como mucho, pasa al color nuevo."""
    H,W=c.shape; n=0
    def tono(y,x):
        a=c[y,x]; b=o[y,x] if k[y,x] else a
        if a==b: return None if a=='N' else a
        if 'N' in (a,b): return (b if a=='N' else a)+'*'
        return '+'.join(sorted((a,b)))
    for (y,x,nuevo) in semillas:
        t=tono(y,x); assert t and '+' not in t,(y,x,t)
        t0=t.rstrip('*'); pila=[(y,x)]; visto={(y,x)}
        while pila:
            cy,cx=pila.pop()
            for dy in (-2,-1,0,1,2):
                for dx in (-2,-1,0,1,2):
                    ny,nx=cy+dy,cx+dx
                    if 0<=ny<H and 0<=nx<W and (ny,nx) not in visto and tono(ny,nx)==t: visto.add((ny,nx)); pila.append((ny,nx))
        assert len(visto)<=tope,(y,x,len(visto))
        for (py,px) in visto:
            if c[py,px]==t0: c[py,px]=nuevo
            if o[py,px]==t0: o[py,px]=nuevo
        n+=len(visto)
    return n
