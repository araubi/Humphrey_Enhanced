# Compara la velocidad antes (ve_*) y despues (vl_*) del limitador. Uso (desde trabajo): python ../herramientas/velo_despues.py
import statistics as st, json
from collections import Counter
def lee(p,k): return [float(l.split()[1]) for l in open('capturas/%s_%s_velo.txt'%(p,k)) if float(l.split()[1])<1000]
R={}
for m,hz in (('P',50),('F',60)):
    for f in (0,5,9,19,24,29):
        o=lee('ve','o%d_%s'%(f,m)); r=[]
        for t in 'np':
            a=lee('ve','%s%d_%s'%(t,f,m)); b=lee('vl','%s%d_%s'%(t,f,m)); c=Counter(round(x*hz/1000) for x in b); nm=5 if hz==50 else 6
            R['%s%d%s'%(m,f,t)]=dict(antes=st.mean(a),ahora=st.mean(b),orig=st.mean(o),menos=100*sum(c[k] for k in c if k<nm)/len(b),enmin=100*c[nm]/len(b))
            r.append('%s antes %.0f ahora %.0f (p5 %.0f p95 %.0f, <min %.1f%%, en el minimo %.0f%%)'%(t,st.mean(a),st.mean(b),sorted(b)[len(b)//20],sorted(b)[len(b)*19//20],R['%s%d%s'%(m,f,t)]['menos'],R['%s%d%s'%(m,f,t)]['enmin']))
        print(m,f+1,'orig %.0f |'%st.mean(o),' | '.join(r))
json.dump(R,open('velo_despues.json','w'),indent=1)
