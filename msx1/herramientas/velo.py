# Estudio de velocidad: resume los etiqueta_velo.txt de trabajo/g_velo.tcl. Codigo propio, 30-11-2026.
import sys, glob, os, statistics as st, json
def lee(f):
    r = []
    for l in open(f):
        t, ms, n, sc, mo, fa = l.split(); r.append((float(ms), int(n), int(sc), int(mo), int(fa)))
    return r
def res(v):
    v = sorted(v)
    if not v: return None
    q = lambda p: v[min(len(v) - 1, int(p * len(v)))]
    return dict(n=len(v), media=sum(v) / len(v), med=q(0.5), p5=q(0.05), p95=q(0.95), mn=v[0], mx=v[-1])
out = {}
for f in sorted(glob.glob('trabajo/capturas/ve_*_velo.txt')):
    k = os.path.basename(f)[3:-9]; d = lee(f)
    d = [x for x in d if x[0] < 1000]                    # fuera pausas (rotulos de fase, muerte)
    out[k] = dict(todo=res([x[0] for x in d]), sin=res([x[0] for x in d if not x[2]]), con=res([x[0] for x in d if x[2]]),
                  enem=st.median([x[1] for x in d]) if d else 0, moscas=sum(x[3] for x in d) / max(1, len(d)), fase=d[0][4] if d else -1,
                  pscroll=sum(x[2] for x in d) / max(1, len(d)))
json.dump(out, open('trabajo/velo.json', 'w'), indent=1)
for k, o in out.items():
    t = o['todo']; s = o['sin']; c = o['con']
    print('%-8s fase %2d enem %2d moscas %3.0f%% scroll %3.0f%% | n %3d media %6.1f med %6.1f p5 %6.1f p95 %6.1f min %6.1f max %6.1f | sin scroll %6.1f | con %s'
          % (k, o['fase'] + 1, o['enem'], 100 * o['moscas'], 100 * o['pscroll'], t['n'], t['media'], t['med'], t['p5'], t['p95'], t['mn'], t['mx'], s['media'] if s else 0, '%6.1f' % c['media'] if c else '-'))
