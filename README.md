# Humphrey Enhanced

[English](README.en.md) | [日本語](README.ja.md)

Tres versiones mejoradas de **Humphrey** (Zigurat Software / Made in Spain, 1988; programa y gráficos de J. Granados) para MSX1, MSX2 y MSX2+. Las tres usan el motor del juego original, desensamblado de la cinta: las reglas, las 40 fases y la puntuación no cambian. Lo nuevo es el dibujo, el control, la dificultad y, en MSX2 y MSX2+, la música.

![Portada de Humphrey Enhanced](capturas/portada.png)

## Versiones

| Versión | Fichero | Tamaño | Mapper | Máquina | SHA-1 |
|---|---|---|---|---|---|
| MSX1 | `Humphrey Enhanced MSX1 v1.0.rom` | 64 KB | ASCII16 | MSX1 o superior | `5b895a40a9eb19fd796fb88946531fda375155f0` |
| MSX2 | `Humphrey Enhanced MSX2 v1.0.rom` | 512 KB | ASCII16 | MSX2 o superior | `0db307577a49b36c94e57394ad3e17845392b104` |
| MSX2+ | `Humphrey Enhanced MSX2+ v1.0.rom` | 512 KB | ASCII16 | MSX2+ o turbo R | `f3479fbcfb99770bedaaf9335e2fb76b66350505` |

Las ROM están en la [release v1.0](https://github.com/araubi/Humphrey_Enhanced/releases/tag/v1.0). openMSX reconoce el mapper solo.

- **MSX1.** Las figuras llevan el blanco en sprites y la silueta en el decorado. El juego va entre 1,4 y 1,6 veces más rápido que el original y los giros son más fáciles. Un limitador mantiene el mismo ritmo a 50 y a 60 Hz (estudio en `docs/INFORME_velocidad_MSX1.md`). Probada en openMSX con Philips VG-8020, Sony HB-F900 y Panasonic FS-A1WSX.
- **MSX2.** El tablero está girado 90 grados, en SCREEN 5, con scroll vertical por hardware. Las baldosas, los enemigos y las pantallas están redibujados en color. Tiene 10 rags nuevos para el PSG. Probada en openMSX con Sony HB-F900, Philips NMS 8250, Panasonic FS-A1, FS-A1F y FS-A1WSX.
- **MSX2+.** El tablero conserva la orientación original, en SCREEN 5, con scroll horizontal píxel a píxel del V9958 (R#26 y R#27). Usa los gráficos de color y la música de la versión MSX2. Probada en openMSX con Panasonic FS-A1WSX y Sony HB-F1XDJ.

## Capturas

| | |
|---|---|
| ![MSX1, créditos](capturas/msx1_titulo.png) | ![MSX1, fase 1](capturas/msx1_juego.png) |
| MSX1: créditos | MSX1: fase 1 |
| ![MSX2, menú](capturas/msx2_menu.png) | ![MSX2, fase 1](capturas/msx2_juego.png) |
| MSX2: menú | MSX2: fase 1, girada |
| ![MSX2+, pantalla de carga](capturas/msx2plus_titulo.png) | ![MSX2+, fase 1](capturas/msx2plus_juego.png) |
| MSX2+: pantalla de carga | MSX2+: fase 1 |

## Uso

    openmsx -machine Sony_HB-F900 -cart "Humphrey Enhanced MSX2 v1.0.rom"

En el menú: **T** teclado, **J** joystick, **D** dificultad (NORMAL o TEN PIEDAD) y **E** empezar.

| Tecla | Acción |
|---|---|
| Cursores | Andar |
| Espacio | Saltar |
| ESC | Pausa |
| ESC + SHIFT | Abandonar la partida |

En la versión MSX2, los cursores siguen la pantalla girada: arriba es arriba.

En la dificultad TEN PIEDAD hay 8 vidas, no hay moscas hasta la fase 25 y hay menos enemigos en las fases 1 a 30.

## Compilar

Las fuentes están en `msx1/`, `msx2/` y `msx2plus/`. Hace falta:

- sjasmplus 1.24.0.
- Python 3 con numpy y Pillow.

El repositorio no contiene ningún binario del juego original. `msx1/fuentes/humphrey.asm` es el desensamblado: sjasmplus lo convierte en la imagen del juego (`humphrey.bin`), igual byte a byte al bloque de la cinta. Las tres versiones parten de esa imagen. `msx1/build.py` necesita además una copia propia de la cinta original (`.cas`).

Faltan dos cosas:

- El código fuente del reproductor de música ChipForge (VC-Anvil). Su autor permitió usarlo en estos juegos, pero el código no se publica aquí. Las ROM de la release ya lo llevan compilado.
- Las imágenes y los datos intermedios de los gráficos, preparados con GfxForge y con las herramientas de cada carpeta.

Por eso las fuentes sirven sobre todo de referencia. Cada carpeta tiene su script de compilación (`build.py`, `build_juego.py` y `build2.py`). Los scripts usan las rutas de la carpeta de trabajo original. La historia de cada versión está en `docs/` (en castellano).

## Estructura

| Carpeta | Contenido |
|---|---|
| `msx1/` | Desensamblado del original, parches de la versión MSX1, `build.py` y herramientas |
| `msx2/` | Motor de la versión girada (`juego.asm`, `rom.asm`, `menu.inc`), `build_juego.py` y herramientas |
| `msx2plus/` | Motor de la versión MSX2+ (`motor.asm`, `msx2plus.asm`), `build2.py` y herramientas |
| `docs/` | Historia de cambios de las tres versiones |
| `capturas/` | Capturas de este README |

## Créditos

- Juego original: Zigurat Software / Made in Spain, 1988. Programa y gráficos: J. Granados.
- Versiones mejoradas, desensamblado, gráficos de color y documentación: araubi, con Claude (Anthropic).
- Música de las versiones MSX2 y MSX2+: 10 rags compuestos con ChipForge para este proyecto.
- Reproductor de música: ChipForge, de VC-Anvil, con permiso de su autor.

## Licencia y avisos

- Las herramientas en Python y los scripts de compilación: licencia MIT (`LICENSE`).
- La documentación, las fuentes en ensamblador, las imágenes y los datos de música: CC BY-NC-SA 4.0 (`LICENSE-DOCS`).
- El juego original, sus marcas, su código, sus gráficos, sus mapas y su música siguen siendo de sus titulares. Los desensamblados y las ROM contienen ese material. Este proyecto no tiene relación con Zigurat ni con sus titulares, y no tiene ánimo de lucro. Si eres titular de algún derecho y quieres que se retire algo, abre una incidencia.
