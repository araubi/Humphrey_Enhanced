# junta.py (28-11-2026): reune los 30 tipos coloreados (2 cuadros de 24x24 cada uno) en trabajo/enemigos_todos.npy,
# indice [tipo, cuadro], y saca la hoja numerada capturas/girado_personajes_todos.png (los girados, con marco amarillo).
import numpy as np, json, re
from PIL import Image, ImageDraw
PAL={int(k):tuple(v) for k,v in json.load(open('trabajo/paleta.json')).items()}
rgb=lambda c: tuple(int(round(v*255/7)) for v in c)
def tipos(f,pat): return [int(x) for x in re.findall(pat,open(f).read(),re.M)]
T1=eval(re.search(r'^TIPOS\s*=\s*(.*?)(#.*)?$',open('herramientas/personajes2.py').read(),re.M).group(1))
grupos=[('trabajo/enemigos_f1.npy',list(T1))]+[('trabajo/enemigos_t%d.npy'%k,tipos('herramientas/personajes%d.py'%(k+1),r'^ (\d+): *dict\(n=')) for k in (2,3,4)]
todo=np.zeros((30,2,24,24),np.uint8); visto=set()
for f,ts in grupos:
    a=np.load(f); assert len(a)==2*len(ts),(f,ts)
    for i,t in enumerate(ts): assert t not in visto; visto.add(t); todo[t,0]=a[2*i]; todo[t,1]=a[2*i+1]
assert visto==set(range(30)),sorted(set(range(30))-visto)
np.save('trabajo/enemigos_todos.npy',todo)
GIR={27,13,29,22}; Z=4; C=30
im=Image.new('RGB',(10*C*Z,3*(2*C+10)*Z),rgb(PAL[12])); dr=ImageDraw.Draw(im)
for t in range(30):
    ox,oy=(t%10)*C,(t//10)*(2*C+10)
    dr.text((ox*Z+4,oy*Z+4),str(t)+(' girado' if t in GIR else ''),fill=(255,255,0) if t in GIR else (255,255,255))
    for c in (0,1):
        for y in range(24):
            for x in range(24):
                v=int(todo[t,c,y,x])
                if v: im.paste(rgb(PAL[v]),((ox+3+x)*Z,(oy+8+c*C+y)*Z,(ox+4+x)*Z,(oy+9+c*C+y)*Z))
im.save('../capturas/girado_personajes_todos.png'); print('ok',T1)
