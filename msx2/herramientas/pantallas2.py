# pantallas2.py (28-11-2026): segunda parte de pantallas.py: colores de la portada por zonas y tramas a tonos lisos.
# python herramientas/pantallas2.py carga|cred|menu -> gf/imagenes/pant/<n>_pre.png (despues: gf cuantizar --maquina msx2 --colores 16)
import sys, os, numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
n=sys.argv[1]
c=np.load('trabajo/pant/%s_c.npy'%n,allow_pickle=True); k=np.load('trabajo/pant/%s_k.npy'%n); o=np.load('trabajo/pant/%s_o.npy'%n,allow_pickle=True)
H,W=c.shape
CAJAS={'cred':[(64,64,136,137,'AO','VC'),(63,63,136,137,'AO','N'),(104,105,100,101,'VC','AO'),(65,69,136,137,'AO','VC')],   # (Ruben) puntito amarillo bajo el ojo derecho: el borde del cuerpo sigue verde
       'carga':[(105,119,122,127,'VC','AZC'),(152,166,8,12,'VC','AZC'),(138,143,8,15,'VC','AZC'),(126,130,8,9,'VC','AZC'),(21,24,8,10,'B','AO'),
                 (48,53,127,141,'G','AO'),(49,49,142,150,'CI','AO'),(85,85,60,84,'VC','AO'),(85,85,60,84,'AZC','AO'),
                 (96,99,78,95,'AO','AZC'),(100,101,90,95,'AO','AZC'),
                 (0,6,242,255,'AZC','AO'),(0,6,242,255,'V','AO'),(0,6,242,255,'VC','AO'),(2,6,106,112,'B','AO'),(6,7,96,98,'B','AO'),(139,145,15,21,'VC','AZC'),(181,183,22,31,'VC','AZC'),(181,183,22,31,'V','AZC'),(105,110,96,99,'VC','N'),(110,113,72,74,'AO','VC'),(144,145,35,37,'VC','AO'),(152,153,77,79,'VC','AO'),(149,151,72,72,'AO','VC'),(24,26,192,199,'RC','AO'),(27,27,192,195,'RC','AO'),(26,27,208,209,'AZC','RC'),(32,40,253,255,'AZC','V'),(0,0,208,220,'AZC','AO'),(1,1,214,220,'AZC','AO'),(2,2,210,215,'AZC','AO'),(3,3,208,211,'AZC','AO'),(4,5,208,210,'AZC','AO'),(71,71,80,82,'G','AO'),(68,68,80,80,'G','AO'),(56,63,78,81,'B','AO'),(56,63,78,81,'G','AO'),(105,107,117,120,'VC','N'),(117,119,120,121,'VC','AZC'),(152,155,146,149,'B','AZ'),(0,5,96,100,'B','AO'),(11,11,139,143,'B','AO'),(29,31,248,249,'V','AZC')]}   # + (v25) muesca verde que es del bicho azul   # + (v25) pie de la junta vertical sobre la oreja del conejo   # + (v25) junta blanca arriba, entre el ala de la mosca y la oreja del conejo   # + (v25) suelo junto al gusano (gris)   # + (v25) borde del suelo junto a la mano   # + (v25) mota verde bajo la chistera, a negro   # + (v25) final de la linea del muro junto al ala de la chistera   # + (v25) diagonal del muro sobre la cabeza del bicho azul   # + (v8) gusano de atras, en el borde derecho   # + (v8) punta del telefono, azul por el clash   # + (v8) junta y puntos del muro sobre el telefono, rojos por el clash   # + (v8) dos puntitos amarillos en el cuerpo, a verde   # + (v8) chaqueta, borde de abajo del faldon derecho   # + (v8) chaqueta, bajo de la solapa izquierda   # + (v8) cuerpo de Humphrey junto a la solapa izquierda   # + (v8: "sombra") motas verdes entre el cuello de la chaqueta y la mano   # + (v8) suelo bajo el pie izquierdo   # + (v8) suelo bajo la mano izquierda de Humphrey   # + (v8) trozo gris en la pared sobre la oreja del conejo   # (Ruben, v8: "pared") juntas del muro arriba a la derecha, azules y verdes por el clash   # (Ruben, v8: "suelo") bajo el bicho azul, a la izquierda de la chistera   # (Ruben, v7) linea del muro de la pata del conejo al calvo (gris) y arranque de la linea de puntos a la izquierda de la chistera   # + suelo a la izquierda del pie                 # (Ruben) cajas (y0, y1, x0, x1, color, nuevo): suelo junto a la mano de Humphrey, verde por el clash
for (y0,y1,x0,x1,t0,t1) in CAJAS.get(n,()):
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            if c[y,x]==t0: c[y,x]=t1
            if o[y,x]==t0: o[y,x]=t1
NITIDO={'carga':[(18,22,205,226)]}                    # (Ruben, v7) trama blanca del contorno del ojo del bicho azul: puntos blancos de verdad, no gris medio
for (y0,y1,x0,x1) in NITIDO.get(n,()):
    k[y0:y1+1,x0:x1+1]=0
import clash
MANO={'cred':[(58,105,'AO'),(110,152,'AO'),(88,144,'AO'),(102,144,'AO')],'carga':[(105,41,'AO')]}                                # trozos de color clash corregidos a mano (y, x, color): la solapa izquierda; cred (110,152): bocamanga derecha, verde por clash (Ruben: es chaqueta); (88,144) y (102,144): rinconcitos entre la solapa derecha y el puno
if n in MANO: print(n,'a mano:',clash.cambia(c,k,o,MANO[n]),'px')
if n not in ('menu','menup'):                                         # (el menu no: sus franjas de colores de 8 px son asi a proposito)
    print(n,'color clash corregido:',clash.quita(c,k,o,verb='-v' in sys.argv,caja={'cred':(72,16,184,140)}.get(n)),'px')
BASE={'N':(0,0,0),'B':(7,7,7),'G':(5,5,6),'AO':(7,6,1),'AC':(7,7,4),'VC':(4,7,2),'V':(2,5,1),'RC':(7,2,1),'R':(5,1,1),
      'AZC':(4,5,7),'AZ':(2,3,6),'MG':(6,3,5),'CI':(2,6,6)}
def color(n,t,y,x):
    if n=='carga':
        if t=='MG' and 95<=x<=97 and y<=23: t='AO'                                                          # y los puntos rosas de esa junta (color de la oreja del conejo)
        if t=='B' and ((14<=y<=18 and 44<=x<=79) or (19<=y<=20 and 44<=x<=52) or (y,x) in ((8,36),(10,38))): t='AO'   # (Ruben) puntos y junta del muro entre las dos alas, que salian blancos
        if (t=='B' and ((8<=y<=10 and 124<=x<=143) or (y,x) in ((24,135),(25,135),(26,134),(28,132),(30,130),(30,134)))) or (t=='MG' and 22<=y<=23 and 137<=x<=143): t='AO'   # (Ruben) muro a la derecha de la oreja del conejo
        if (y,x) in ((0,208),(4,208),(4,210),(5,209),(8,208),(12,208),(16,208),(20,208)) and t in ('AZC','B'): t='AO'                # (Ruben) muro junto al sombrero del bicho azul, arriba a la derecha
        if t=='B' and ((95<=x<=98 and 18<=y<=35) or (84<=x<=99 and 35<=y<=39)): t='AO'                   # (Ruben: restos de clash) juntas del muro que salian blancas junto al ala y al conejo
        calvo = 148<=x<=195 and 28<=y<=78
        pelo = x>=212 and y>=44
        if t in ('AO','AC') and y<100 and not calvo and not pelo: return (7,4,1) if t=='AO' else (7,5,2)      # el muro, naranja como en la portada
        if calvo and t=='AO': return (6,4,3)                                                                 # el calvo, piel
        if calvo and t=='AC': return (7,5,4)
        if t=='G' and x>=212 and y>=60: return (7,4,2)                                                       # el de las gafas de sol, piel naranja
        if t=='MG' and y>=112: return (7,4,1)                                                                # el gusano, naranja
        if t in ('RC','R') and x>=112 and y>=150:                                                            # logotipo: degradado amarillo-naranja-rojo
            return (7,6,1) if y<166 else (7,4,1) if y<176 else (7,2,1)
    if n=='cred' and t in ('AO','AC') and 78<=x<=87 and 70<=y<=79: return BASE['CI']                       # el borde del vaso salia amarillo por el color clash
    return BASE[t]
if n=='carga':                                        # puntos sueltos del muro que salian blancos, grises o rosas por el clash: al color del muro
    for y in range(1,60):
        for x in range(1,W-1):
            if c[y,x] in ('B','G','MG','CI','V','VC') and ((x<100) or (145<x<190 and y<28) or (100<=x<=145 and y<=18)) and all(c[y+dy,x+dx]=='N' for dy in (-1,0,1) for dx in (-1,0,1) if (dy,dx)!=(0,0)):
                c[y,x]='AO'
out=np.zeros((H,W,3),float)
for y in range(H):
    for x in range(W):
        a=np.array(color(n,c[y,x],y,x),float)
        if k[y,x]==2: a=(a+np.array(color(n,o[y,x],y,x),float))/2
        elif k[y,x]==1: a=0.4*a+0.6*np.array(color(n,o[y,x],y,x),float)
        out[y,x]=a
q=np.clip(np.floor(out+0.5),0,7).astype(int)
PUNTO={'carga':[(104,88,(7,6,1))],'cred':[(79,104,(7,6,1)),(81,104,(7,6,1)),(83,104,(7,6,1))]}                    # puntos sueltos que deja la pasada de clash (y, x, color final): mota verde en la chaqueta
for (y,x,v) in PUNTO.get(n,()): q[y,x]=v
if n=='carga':                                        # paleta fija (la que eligio GfxForge en la v2): cada retoque cambiaba la eleccion y movia colores
    P16=[(0,0,0),(7,7,7),(6,3,5),(7,2,1),(4,1,1),(3,3,3),(4,2,1),(2,3,4),(4,4,4),(2,4,1),(2,5,1),(7,4,1),(7,6,1),(7,4,2),(4,7,2),(4,5,7)]
    cerca={}
    for t in set(map(tuple,q.reshape(-1,3))):
        cerca[t]=min(P16,key=lambda p:(2*(p[0]-t[0])**2+4*(p[1]-t[1])**2+3*(p[2]-t[2])**2))
    for y in range(H):
        for x in range(W): q[y,x]=cerca[tuple(q[y,x])]
if n=='cred':                                         # (Ruben: "que sea un whiskey on the rocks") el liquido rojo del vaso pasa a ambar, con dos cubitos
    liq=np.zeros((H,W),bool)
    for y in range(86,105):
        for x in range(72,88): liq[y,x]=(c[y,x]=='RC')
    ys=np.where(liq.any(1))[0]
    for y in ys:
        for x in np.where(liq[y])[0]:
            q[y,x]=(7,6,2) if y==ys[0] else (4,3,1) if y>=ys[-1]-2 else (7,4,2)        # superficie clara, fondo oscuro
    for x in (73,): 
        for y in ys[1:-3]:
            if liq[y,x]: q[y,x]=(7,6,2)                                               # brillo a la izquierda
    CUBO=["LLLLL","LWWWL","LWWCL","LWCCL","LLLLL"]; CC={'L':(5,6,7),'W':(7,7,7),'C':(3,6,7)}
    for (cy,cx) in ((90,78),(94,81)):
        for j,f in enumerate(CUBO):
            for i,ch in enumerate(f):
                if liq[cy+j,cx+i]: q[cy+j,cx+i]=CC[ch]
if n=='cred':                                         # (Ruben: "busca el logo en la portada") logotipos con los colores de la portada
    AMA,NAR,ROJ,AZP=(7,6,2),(7,4,2),(6,2,1),(3,4,6)
    for y in range(4,44):                             # Zigurat: placa azul con borde amarillo, letras rojas perfiladas de amarillo
        for x in range(3,69):
            t=c[y,x]
            if t=='RC': q[y,x]=ROJ
            elif t=='AZ': q[y,x]=(2,2,4)              # los raíles de la placa, azul oscuro (relieve)
            elif t=='AC':
                v=[c[y+dy,x+dx] for dy in (-1,0,1) for dx in (-1,0,1)]
                q[y,x]=AMA if ('RC' in v or 'N' in v) else AZP
    for y in range(26,47):                            # SPAIN: metal en degradado amarillo, naranja y rojo
        for x in range(180,252):
            if c[y,x] in ('AO','RC') or o[y,x] in ('AO','RC'):
                if q[y,x].sum()>0 and c[y,x]!='N': q[y,x]=AMA if y<=32 else NAR if y<=39 else ROJ
if n=='cred':                                         # (Ruben: "mejor aspecto y volumen a estos creditos") texto con degradado, brillo arriba y sombra abajo a la derecha
    def g1(y): return (5,6,7) if y<=141 else (3,6,7) if y<=143 else (4,7,3) if y<=145 else (2,5,1) if y<=147 else (2,4,1)
    def g2(y): return (7,7,4) if y<=157 else (7,6,2) if y<=161 else (7,4,2) if y<=163 else (6,2,1)
    for (cols,grad,somb) in ((('CI','V'),g1,(1,3,4)),(('B','AO'),g2,(4,3,1))):
        m=np.zeros((H,W),bool); m[133:166]=np.isin(c[133:166],cols)
        if cols[0]=='CI': m[133:136]&=(c[133:136]=='CI')
        for y in range(133,166):
            for x in range(W):
                if m[y,x]: q[y,x]=(7,7,7) if not m[y-1,x] else grad(y)
                elif m[y-1,x-1] and c[y,x]=='N' and not (k[y,x] and o[y,x]!='N'): q[y,x]=somb
if n=='cred':                                         # (Ruben) pantalla de 212 lineas con el marcador nuevo del juego abajo (lineas 192-211),
    import json                                       # y el dibujo (las 168 lineas de encima del marcador viejo) centrado en las 192 de arriba
    PJ={int(i):tuple(v) for i,v in json.load(open('trabajo/paleta.json')).items()}; PJ[0]=(2,2,7)
    M=np.load('trabajo/marcador20.npy')
    # paleta: los 12 colores del marcador mas 4 para el dibujo (verde oscuro, verde, marron, amarillo palido); el dibujo va al mas cercano
    usados=sorted(set(M.flatten().tolist())); P16=[PJ[i] for i in usados]+[(2,4,1),(2,5,1),(4,3,1),(7,7,4)]
    assert len(P16)==16
    cerca={}
    for t in set(map(tuple,q[:168].reshape(-1,3))):
        cerca[t]=min(P16,key=lambda p:(2*(p[0]-t[0])**2+4*(p[1]-t[1])**2+3*(p[2]-t[2])**2))
    for y in range(168):
        for x in range(W): q[y,x]=cerca[tuple(q[y,x])]
    q2=np.zeros((212,W,3),int); q2[12:180]=q[:168]
    for y in range(20):
        for x in range(W): q2[192+y,x]=PJ[int(M[y,x])]
    q=q2
    print('fijos del marcador:',json.dumps(['#%02x%02x%02x'%tuple(v*255//7 for v in PJ[i]) for i in sorted(set(M.flatten().tolist()))]))
if n in ('menu','menup'):                              # (Ruben: mas volumen en las barras, al estilo del marcador) pantalla de 212 lineas
    import json
    PJ={int(i):tuple(v) for i,v in json.load(open('trabajo/paleta.json')).items()}; PJ[0]=(2,2,7); PJ[8]=(7,2,1)
    M=np.load('trabajo/marcador20.npy')
    GC,GM,GO,VA,NG=PJ[5],PJ[6],PJ[7],PJ[12],(0,0,0)
    FR=[(2,2,7),(7,2,1),(6,3,5),(2,5,1),(3,6,7),(7,6,2),(7,7,7)]          # franjas: azul, rojo, rosa, verde, cian, amarillo, blanco
    barra=np.zeros((20,W,3),int)
    for y in range(20):
        for x in range(16,240): barra[y,x]=PJ[int(M[y,70])]               # barra metalica lisa (una columna del marcador)
        for x in range(72,184): barra[y,x]=PJ[int(M[y,x])]                # placa con el logotipo
    barra[:,16]=GM; barra[:,239]=NG; barra[0,16]=GC
    for lado in (0,1):
        for i in range(7):
            col=FR[i] if lado==0 else FR[6-i]
            x0=(16 if lado==0 else 184)+8*i
            barra[3:17,x0+1:x0+8]=NG                                      # hueco hundido
            barra[4:16,x0+1:x0+7]=col                                     # la pieza de color
            barra[4,x0+1:x0+7]=(7,7,7) if col!=(7,7,7) else GC            # brillo arriba
            barra[5,x0+1]=(7,7,7) if col!=(7,7,7) else GC
            barra[14:16,x0+1:x0+7]=[max(v-2,0) for v in col] if False else col
            barra[15,x0+1:x0+7]=GO                                        # sombra abajo
            barra[5:15,x0+6]=GO                                           # y a la derecha
            barra[17,x0:x0+8]=GC                                          # bisel claro bajo el hueco
    P15=[NG,(7,7,7),GC,GM,GO,VA,(2,2,7),(3,6,7),(7,6,2),(7,4,2),(7,2,1),(6,3,5),(2,5,1),(4,5,7),(4,7,2),(4,3,1)]
    cerca=lambda t: min(P15,key=lambda p:(2*(p[0]-t[0])**2+4*(p[1]-t[1])**2+3*(p[2]-t[2])**2))
    q2=np.zeros((212,W,3),int)
    for y in range(26,166):
        for x in range(W): q2[y+10,x]=cerca(tuple(q[y,x]))                # los textos, 10 lineas mas abajo (centrado en 212)
    q2[14:34]=barra; q2[178:198]=barra
    q=q2
Image.fromarray((q*255//7).astype(np.uint8),'RGB').save('gf/imagenes/pant/%s_pre.png'%n)
print(n,'colores antes de cuantizar:',len(set(map(tuple,q.reshape(-1,3)))))
