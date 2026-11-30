# Humphrey Enhanced MSX1: estudio de velocidad y limitador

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
- Guion `msx1/herramientas/g_velo.tcl`; resumen `msx1/herramientas/velo.py` y `velo_despues.py`; este informe, `msx1/herramientas/informe_velo.py`.

## Duración de la vuelta por fase

Media en milisegundos. Entre paréntesis, el 5 % más rápido y el 5 % más lento. La última columna es cuántas veces más rápido que el original va la v1.25 (Normal / ten piedad).

### 50 Hz (HB-20P)

| Fase | Enemigos (N / TP) | Original | v1.25 Normal | v1.25 Ten piedad | Más rápido |
|---|---|---|---|---|---|
| 1 | 6 / 4 | 176 | 106 (60 a 178) | 89 (59 a 156) | ×1,7 / ×2,0 |
| 6 | 8 / 6 | 173 | 94 (58 a 160) | 84 (40 a 160) | ×1,8 / ×2,1 |
| 10 | 5 / 3 | 168 | 83 (39 a 159) | 75 (39 a 159) | ×2,0 / ×2,2 |
| 20 | 10 / 9 | 176 | 98 (59 a 161) | 98 (59 a 176) | ×1,8 / ×1,8 |
| 25 | 10 / 9 | 173 | 101 (59 a 178) | 103 (59 a 176) | ×1,7 / ×1,7 |
| 30 | 16 / 15 | 186 | 114 (60 a 176) | 111 (40 a 178) | ×1,6 / ×1,7 |

### 60 Hz (HB-F900)

| Fase | Enemigos (N / TP) | Original | v1.25 Normal | v1.25 Ten piedad | Más rápido |
|---|---|---|---|---|---|
| 1 | 6 / 4 | 172 | 100 (50 a 177) | 90 (50 a 161) | ×1,7 / ×1,9 |
| 6 | 8 / 6 | 170 | 92 (50 a 163) | 85 (50 a 163) | ×1,8 / ×2,0 |
| 10 | 5 / 3 | 176 | 85 (34 a 163) | 77 (33 a 164) | ×2,1 / ×2,3 |
| 20 | 10 / 9 | 179 | 115 (66 a 185) | 98 (50 a 169) | ×1,6 / ×1,8 |
| 25 | 10 / 9 | 172 | 89 (49 a 161) | 109 (67 a 178) | ×1,9 / ×1,6 |
| 30 | 16 / 15 | 183 | 112 (66 a 179) | 110 (51 a 178) | ×1,6 / ×1,7 |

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
|---|---|---|---|---|---|
| Original, fase 1, 50 Hz | 0 % | 0 % | 2 % | 89 % | 8 % |
| v1.25 Normal, fase 1, 50 Hz | 9 % | 54 % | 27 % | 7 % | 2 % |
| v1.25 ten piedad, fase 10, 50 Hz | 59 % | 28 % | 6 % | 7 % | 0 % |
| v1.25 Normal, fase 30, 50 Hz | 8 % | 37 % | 45 % | 8 % | 2 % |
| Original, fase 1, 60 Hz | 0 % | 0 % | 0 % | 91 % | 9 % |
| v1.25 Normal, fase 1, 60 Hz | 13 % | 34 % | 33 % | 14 % | 6 % |
| v1.25 ten piedad, fase 10, 60 Hz | 37 % | 46 % | 6 % | 7 % | 4 % |
| v1.25 Normal, fase 30, 60 Hz | 4 % | 21 % | 48 % | 21 % | 6 % |

A 50 Hz un cuadro son 20 ms; a 60 Hz, 16,7 ms. El original está casi siempre en 8-9 cuadros a 50 Hz y en 10 a 60 Hz.

## Qué pasaría con un limitador

Un limitador hace que ninguna vuelta dure menos de N cuadros. Las que ya duran más no cambian. Cálculo sobre las mismas partidas (media en ms, Normal / ten piedad):

### 50 Hz

| Fase | Ahora | Mínimo 4 cuadros (80 ms) | Mínimo 5 (100 ms) | Mínimo 6 (120 ms) | Original |
|---|---|---|---|---|---|
| 1 | 106 / 89 | 109 / 94 | 116 / 106 | 129 / 124 | 176 |
| 6 | 94 / 84 | 99 / 93 | 111 / 108 | 126 / 126 | 173 |
| 10 | 83 / 75 | 96 / 92 | 109 / 108 | 126 / 126 | 168 |
| 20 | 98 / 98 | 101 / 102 | 111 / 111 | 125 / 126 | 176 |
| 25 | 101 / 103 | 105 / 106 | 114 / 114 | 128 / 127 | 173 |
| 30 | 114 / 111 | 116 / 114 | 120 / 119 | 129 / 129 | 186 |

### 60 Hz

| Fase | Ahora | Mínimo 4 cuadros (67 ms) | Mínimo 5 (83 ms) | Mínimo 6 (100 ms) | Original |
|---|---|---|---|---|---|
| 1 | 100 / 90 | 102 / 92 | 106 / 97 | 114 / 107 | 172 |
| 6 | 92 / 85 | 93 / 88 | 98 / 95 | 108 / 107 | 170 |
| 10 | 85 / 77 | 90 / 85 | 98 / 95 | 108 / 109 | 176 |
| 20 | 115 / 98 | 115 / 99 | 118 / 103 | 122 / 111 | 179 |
| 25 | 89 / 109 | 91 / 109 | 97 / 111 | 109 / 117 | 172 |
| 30 | 112 / 110 | 113 / 111 | 115 / 114 | 119 / 118 | 183 |

### Comparación de las dos opciones

| | Ahora | Mínimo 5 cuadros a 50 Hz y 6 a 60 Hz | Mínimo 6 a 50 Hz y 7 a 60 Hz |
|---|---|---|---|
| Media por vuelta a 50 Hz, de la fase más rápida a la más lenta | 75-114 ms | 106-120 ms | 124-129 ms |
| Media por vuelta a 60 Hz | 77-115 ms | 107-122 ms | 121-130 ms |
| Frente al original (unos 175 ms) | ×1,6 a ×2,3 | ×1,5 a ×1,7 | ×1,3 a ×1,45 |

## Resultado con el limitador (v1.26, publicada como v1.0)

El limitador está en `ESPERA_R` y `PRE_ESPERA` (`msx1/fuentes/sprites.asm`). El juego ya contaba los cuadros (`TICS`). Ahora ninguna vuelta se enseña antes de 5 cuadros a 50 Hz, o de 6 a 60 Hz, desde la anterior. La espera se hace casi toda antes del volcado, para que el fondo no se pinte varios cuadros antes que los sprites.

Mismas partidas, con la ROM final. Media en ms, Normal / ten piedad:

| Fase | 50 Hz, sin limitador | 50 Hz, con limitador | 60 Hz, sin limitador | 60 Hz, con limitador | Original (50 / 60 Hz) |
|---|---|---|---|---|---|
| 1 | 106 / 89 | 113 / 107 | 100 / 90 | 117 / 113 | 176 / 172 |
| 6 | 94 / 84 | 111 / 107 | 92 / 85 | 109 / 112 | 173 / 170 |
| 10 | 83 / 75 | 109 / 107 | 85 / 77 | 117 / 111 | 168 / 176 |
| 20 | 98 / 98 | 126 / 112 | 115 / 98 | 123 / 117 | 176 / 179 |
| 25 | 101 / 103 | 112 / 107 | 89 / 109 | 116 / 118 | 173 / 172 |
| 30 | 114 / 111 | 116 / 121 | 112 / 110 | 127 / 123 | 186 / 183 |

- Media por vuelta: de 107 a 127 ms (sin limitador, de 75 a 115 ms).
- Entre el 29 y el 79 % de las vueltas duran justo el mínimo. Las demás duran más porque tienen más que pintar.
- Entre el 2 y el 10 % de las vueltas siguen por debajo del mínimo. Son las que siguen a una vuelta larga o a un paso de scroll: el limitador cuenta desde que se enseña la vuelta anterior, y la medida, desde el principio del bucle.
- La sincronía entre sprite y silueta no cambia: 0 cuadros mezclados en 13 de las 14 pruebas, y 2 de 671 en la otra.

## Recomendación

1. **Poner limitador**: mínimo 5 cuadros por vuelta a 50 Hz y 6 a 60 Hz. Son 100 ms en los dos sistemas, así que el juego corre igual en un MSX europeo que en uno japonés.
2. Con eso desaparecen las vueltas cortas, que son las que hacen que los enemigos den acelerones cuando hay poco en pantalla. Hoy son entre el 19 y el 81 % de las vueltas a 50 Hz, según la fase, y entre el 26 y el 83 % a 60 Hz. La ventaja de velocidad de «ten piedad» sobre Normal en las fases 1, 6 y 10 a 50 Hz baja del 11-20 % al 0-9 %.
3. El juego sigue siendo claramente más ágil que el original (alrededor de 1,6 veces). Las fases más cargadas (20 y 30) ya van hoy cerca de ese ritmo y casi no cambian.
4. Si al probarlo se nota todavía desigual, subir a 6 cuadros a 50 Hz y 7 a 60 Hz. Es lo más parejo, a costa de quedar 1,4 veces más rápido que el original.
5. Es un cambio pequeño. El juego ya cuenta los cuadros y ya espera al comienzo de cuadro antes de pintar; solo hay que esperar a que hayan pasado N desde la vuelta anterior. No cambia la sincronía entre sprite y silueta.

## Límites del estudio

- Partidas al azar de un minuto y una sola semilla por caso. Valen para comparar, pero la cifra exacta de cada fase puede moverse unos milisegundos con otra partida.
- La tabla «Qué pasaría con un limitador» es un cálculo sobre las partidas sin limitador. La tabla «Resultado con el limitador» es una medida con la ROM final.
- Todo en openMSX; no hay medidas en máquina real.
- No se ha medido la baldosa BOM por separado ni los cambios de fase.
