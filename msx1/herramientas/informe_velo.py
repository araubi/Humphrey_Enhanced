# Genera INFORME_velocidad.md y .html con las medidas de trabajo/g_velo.tcl (velo.json y velo_lim.json).
# Codigo propio, 30-11-2026. Uso (desde la carpeta humphrey): python herramientas/informe_velo.py
import json, io
from collections import Counter
import markdown

def lee(k):
    return [float(l.split()[1]) for l in open('trabajo/capturas/ve_%s_velo.txt' % k) if float(l.split()[1]) < 1000]

V = json.load(open('trabajo/velo.json')); L = json.load(open('trabajo/velo_lim.json'))
F = [0, 5, 9, 19, 24, 29]

def fila(f, m):
    o = V['o%d_%s' % (f, m)]; n = V['n%d_%s' % (f, m)]; p = V['p%d_%s' % (f, m)]
    return '| %d | %d / %d | %.0f | %.0f (%.0f a %.0f) | %.0f (%.0f a %.0f) | ×%s / ×%s |' % (
        f + 1, n['enem'], p['enem'], o['todo']['media'], n['todo']['media'], n['todo']['p5'], n['todo']['p95'],
        p['todo']['media'], p['todo']['p5'], p['todo']['p95'], ('%.1f' % (o['todo']['media'] / n['todo']['media'])).replace('.', ','), ('%.1f' % (o['todo']['media'] / p['todo']['media'])).replace('.', ','))

def hist(k, hz):
    d = lee(k); c = Counter(round(ms * hz / 1000) for ms in d); n = len(d)
    g = lambda a, b: 100 * sum(c[x] for x in c if a <= x <= b) / n
    return '%.0f %% | %.0f %% | %.0f %% | %.0f %% | %.0f %%' % (g(0, 3), g(4, 5), g(6, 7), g(8, 10), g(11, 99))

def limf(m):
    r = []
    for f in F:
        x = L['%s%d' % (m, f)]
        r.append('| %d | %.0f / %.0f | %.0f / %.0f | %.0f / %.0f | %.0f / %.0f | %.0f |' % (
            f + 1, x['n']['media'], x['p']['media'], x['n']['l4'], x['p']['l4'], x['n']['l5'], x['p']['l5'], x['n']['l6'], x['p']['l6'], x['orig'][0]))
    return '\n'.join(r)

def rango(m, campo):
    v = [L['%s%d' % (m, f)][t][campo] for f in F for t in 'np']; return min(v), max(v)

def cortas(m, cu, n):
    # parte de las vueltas que hoy duran menos de n cuadros (las que el limitador alargaria)
    v = []
    for f in F:
        for t in 'np':
            d = lee('%s%d_%s' % (t, f, m)); v.append(100 * sum(x < n * cu - 2 for x in d) / len(d))
    return min(v), max(v)

T = []
A = T.append
A("""# Humphrey Enhanced MSX1: estudio de velocidad y limitador

30-11-2026. Juego original: Humphrey, Zigurat / Made in Spain 1988 (J. Granados). Versión mejorada con parches propios.

## Resumen

- **El original va a ritmo fijo y lento: de 170 a 185 ms de media por vuelta** del bucle del juego (unas 5,7 vueltas por segundo), casi igual en todas las fases y lo mismo a 50 que a 60 Hz.
- **La v1.25 va entre 1,6 y 2,3 veces más rápida, pero a ritmo desigual**: de 75 a 115 ms de media según la fase, y dentro de una misma partida las vueltas van de 40 a 180 ms. Cuanto menos se mueve en pantalla, más corre.
- **«Ten piedad» corre más que Normal** en las fases con pocos enemigos (hasta un 20 % más en la fase 1 a 50 Hz): al quitar enemigos y moscas hay menos que pintar, y los que quedan se mueven más deprisa. Es lo contrario de lo que se busca.
- **Recomendación: sí, poner limitador.** Un mínimo de **5 cuadros por vuelta a 50 Hz y 6 cuadros a 60 Hz** (100 ms en los dos casos). Si se prefiere un ritmo todavía más parejo, 6 cuadros a 50 Hz y 7 a 60 Hz (120 y 117 ms).
- **El limitador está puesto desde la v1.26 (publicada como v1.0)**, con 5 y 6 cuadros. Medido con la ROM final: de 107 a 127 ms de media por vuelta en todas las fases, entre 1,4 y 1,6 veces más rápido que el original.

## Cómo se ha medido

- openMSX, Sony HB-20P (MSX1, 50 Hz) y Sony HB-F900 (MSX2, 60 Hz).
- Se apunta la hora cada vez que el juego pasa por el principio de su bucle principal (7AC9h). La diferencia es lo que dura una «vuelta»: mover a Humphrey, enemigos y moscas, y pintar. Es la unidad de velocidad del juego, porque en cada vuelta todo avanza un paso.
- Partida al azar de un minuto por caso (direcciones y saltos elegidos cada 5 vueltas, misma semilla en todos), con vidas infinitas y la fase forzada: 1, 6, 10, 20, 25 y 30.
- Tres versiones: el original (cargado de la cinta, con cursores), la v1.25 en Normal y la v1.25 en «ten piedad». 36 partidas en total, entre 320 y 800 vueltas cada una.
- Guion `trabajo/g_velo.tcl`; resumen `herramientas/velo.py`; este informe, `herramientas/informe_velo.py`.

## Duración de la vuelta por fase

Media en milisegundos. Entre paréntesis, el 5 % más rápido y el 5 % más lento. La última columna es cuántas veces más rápido que el original va la v1.25 (Normal / ten piedad).

### 50 Hz (HB-20P)

| Fase | Enemigos (N / TP) | Original | v1.25 Normal | v1.25 Ten piedad | Más rápido |
|---|---|---|---|---|---|""")
for f in F: A(fila(f, 'P'))
A("""
### 60 Hz (HB-F900)

| Fase | Enemigos (N / TP) | Original | v1.25 Normal | v1.25 Ten piedad | Más rápido |
|---|---|---|---|---|---|""")
for f in F: A(fila(f, 'F'))
A("""
En «ten piedad» las moscas no salen hasta la fase 25: en las fases 1, 6, 10 y 20 la columna de ten piedad es sin moscas, y en la 25 y la 30, con ellas.

## Por situaciones

| Situación | Original | v1.25 |
|---|---|---|
| Pantalla tranquila, pocos enemigos (fase 10 en ten piedad, 3 enemigos) | 168-176 ms | 60-67 ms de mediana; hay vueltas de 20-40 ms |
| Muchos enemigos (fase 30, 16 enemigos) | 183-186 ms | 110-114 ms de media |
| Con moscas o sin ellas (fase 1, Normal contra ten piedad) | no cambia | 100-106 ms con moscas y 6 enemigos; 89-90 ms sin moscas y con 4 |
| Paso de scroll | como cualquier otra vuelta (unos 180 ms) | 150-175 ms: el paso se enseña en dos cuadros y los pasos van espaciados 8 cuadros (10 a 60 Hz) |
| Vueltas largas sueltas | 250-340 ms, una de cada 12 | 160-260 ms, una de cada 13 |
| Cambio de fase (borrado y rótulo) | no medido | no medido: no es juego |

- Las vueltas largas sueltas aparecen en las dos versiones con la misma frecuencia: vienen del juego original, no de los cambios. Su causa no está aislada (no coinciden con pintar una baldosa ni con estar en el aire).
- **La baldosa BOM no está medida aparte.** No está localizada en el desensamblado, y en una partida al azar no se sabe cuándo se pisa.

## Por qué la v1.25 va desigual

El original repinta la pantalla entera en cada vuelta: tarda siempre lo mismo. La v1.25 solo manda las casillas que cambian y espera al comienzo de un cuadro para enseñarlas. Cada vuelta dura un número entero de cuadros que depende de lo que se haya movido.

Reparto de las vueltas por duración, en cuadros:

| Caso | hasta 3 cuadros | 4-5 | 6-7 | 8-10 | 11 o más |
|---|---|---|---|---|---|""")
for k, hz, nom in (('o0_P', 50, 'Original, fase 1, 50 Hz'), ('n0_P', 50, 'v1.25 Normal, fase 1, 50 Hz'), ('p9_P', 50, 'v1.25 ten piedad, fase 10, 50 Hz'),
                   ('n29_P', 50, 'v1.25 Normal, fase 30, 50 Hz'), ('o0_F', 60, 'Original, fase 1, 60 Hz'), ('n0_F', 60, 'v1.25 Normal, fase 1, 60 Hz'),
                   ('p9_F', 60, 'v1.25 ten piedad, fase 10, 60 Hz'), ('n29_F', 60, 'v1.25 Normal, fase 30, 60 Hz')):
    A('| %s | %s |' % (nom, hist(k, hz)))
A("""
A 50 Hz un cuadro son 20 ms; a 60 Hz, 16,7 ms. El original está casi siempre en 8-9 cuadros a 50 Hz y en 10 a 60 Hz.

## Qué pasaría con un limitador

Un limitador hace que ninguna vuelta dure menos de N cuadros. Las que ya duran más no cambian. Cálculo sobre las mismas partidas (media en ms, Normal / ten piedad):

### 50 Hz

| Fase | Ahora | Mínimo 4 cuadros (80 ms) | Mínimo 5 (100 ms) | Mínimo 6 (120 ms) | Original |
|---|---|---|---|---|---|""")
A(limf('P'))
A("""
### 60 Hz

| Fase | Ahora | Mínimo 4 cuadros (67 ms) | Mínimo 5 (83 ms) | Mínimo 6 (100 ms) | Original |
|---|---|---|---|---|---|""")
A(limf('F'))
now = rango('P', 'media'); nowF = rango('F', 'media'); a5 = rango('P', 'l5'); a6 = rango('P', 'l6'); b6 = rango('F', 'l6'); b7 = rango('F', 'l7')
c5 = cortas('P', 20.0, 5); c6 = cortas('F', 16.683, 6)
A("""
### Comparación de las dos opciones

| | Ahora | Mínimo 5 cuadros a 50 Hz y 6 a 60 Hz | Mínimo 6 a 50 Hz y 7 a 60 Hz |
|---|---|---|---|
| Media por vuelta a 50 Hz, de la fase más rápida a la más lenta | %.0f-%.0f ms | %.0f-%.0f ms | %.0f-%.0f ms |
| Media por vuelta a 60 Hz | %.0f-%.0f ms | %.0f-%.0f ms | %.0f-%.0f ms |
| Frente al original (unos 175 ms) | ×1,6 a ×2,3 | ×1,5 a ×1,7 | ×1,3 a ×1,45 |
""" % (now[0], now[1], a5[0], a5[1], a6[0], a6[1], nowF[0], nowF[1], b6[0], b6[1], b7[0], b7[1]))
D = json.load(open('trabajo/velo_despues.json'))
A("""## Resultado con el limitador (v1.26, publicada como v1.0)

El limitador está en `ESPERA_R` y `PRE_ESPERA` (`msx1/fuentes/sprites.asm`). El juego ya contaba los cuadros (`TICS`). Ahora ninguna vuelta se enseña antes de 5 cuadros a 50 Hz, o de 6 a 60 Hz, desde la anterior. La espera se hace casi toda antes del volcado, para que el fondo no se pinte varios cuadros antes que los sprites.

Mismas partidas, con la ROM final. Media en ms, Normal / ten piedad:

| Fase | 50 Hz, sin limitador | 50 Hz, con limitador | 60 Hz, sin limitador | 60 Hz, con limitador | Original (50 / 60 Hz) |
|---|---|---|---|---|---|""")
for f in F:
    A('| %d | %.0f / %.0f | %.0f / %.0f | %.0f / %.0f | %.0f / %.0f | %.0f / %.0f |' % (f + 1, D['P%dn' % f]['antes'], D['P%dp' % f]['antes'], D['P%dn' % f]['ahora'], D['P%dp' % f]['ahora'],
      D['F%dn' % f]['antes'], D['F%dp' % f]['antes'], D['F%dn' % f]['ahora'], D['F%dp' % f]['ahora'], D['P%dn' % f]['orig'], D['F%dn' % f]['orig']))
va = [D[k]['ahora'] for k in D]; me = [D[k]['menos'] for k in D]; em = [D[k]['enmin'] for k in D]
A("""
- Media por vuelta: de %.0f a %.0f ms (sin limitador, de 75 a 115 ms).
- Entre el %.0f y el %.0f %% de las vueltas duran justo el mínimo. Las demás duran más porque tienen más que pintar.
- Entre el %.0f y el %.0f %% de las vueltas siguen por debajo del mínimo. Son las que siguen a una vuelta larga o a un paso de scroll: el limitador cuenta desde que se enseña la vuelta anterior, y la medida, desde el principio del bucle.
- La sincronía entre sprite y silueta no cambia: 0 cuadros mezclados en 13 de las 14 pruebas, y 2 de 671 en la otra.
""" % (min(va), max(va), min(em), max(em), min(me), max(me)))
A("""## Recomendación

1. **Poner limitador**: mínimo 5 cuadros por vuelta a 50 Hz y 6 a 60 Hz. Son 100 ms en los dos sistemas, así que el juego corre igual en un MSX europeo que en uno japonés.
2. Con eso desaparecen las vueltas cortas, que son las que hacen que los enemigos den acelerones cuando hay poco en pantalla. Hoy son entre el %.0f y el %.0f %% de las vueltas a 50 Hz, según la fase, y entre el %.0f y el %.0f %% a 60 Hz. La ventaja de velocidad de «ten piedad» sobre Normal en las fases 1, 6 y 10 a 50 Hz baja del 11-20 %% al 0-9 %%.
3. El juego sigue siendo claramente más ágil que el original (alrededor de 1,6 veces). Las fases más cargadas (20 y 30) ya van hoy cerca de ese ritmo y casi no cambian.
4. Si al probarlo se nota todavía desigual, subir a 6 cuadros a 50 Hz y 7 a 60 Hz. Es lo más parejo, a costa de quedar 1,4 veces más rápido que el original.
5. Es un cambio pequeño. El juego ya cuenta los cuadros y ya espera al comienzo de cuadro antes de pintar; solo hay que esperar a que hayan pasado N desde la vuelta anterior. No cambia la sincronía entre sprite y silueta.

## Límites del estudio

- Partidas al azar de un minuto y una sola semilla por caso. Valen para comparar, pero la cifra exacta de cada fase puede moverse unos milisegundos con otra partida.
- La tabla «Qué pasaría con un limitador» es un cálculo sobre las partidas sin limitador. La tabla «Resultado con el limitador» es una medida con la ROM final.
- Todo en openMSX; no hay medidas en máquina real.
- No se ha medido la baldosa BOM por separado ni los cambios de fase.
""" % (c5[0], c5[1], c6[0], c6[1]))
md = '\n'.join(T)
io.open('INFORME_velocidad.md', 'w', encoding='utf8', newline='\n').write(md)
h = markdown.markdown(md, extensions=['tables'])
css = ('<style>body{font-family:Segoe UI,Arial,sans-serif;font-size:11pt;max-width:900px;margin:24px auto;line-height:1.4}'
       'table{border-collapse:collapse;margin:10px 0;font-size:10pt}td,th{border:1px solid #999;padding:3px 8px;text-align:left}'
       'th{background:#eee}h1{font-size:18pt}h2{font-size:14pt;margin-top:22px}h3{font-size:12pt}code{background:#f2f2f2;padding:0 3px}</style>')
io.open('INFORME_velocidad.html', 'w', encoding='utf8').write(
    '<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><title>Humphrey MSX1: estudio de velocidad</title>' + css + '</head><body>' + h + '</body></html>')
print('ok', len(md))
