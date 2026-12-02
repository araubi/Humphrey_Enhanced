# Humphrey Enhanced

[Español](README.md) | [日本語](README.ja.md)

Three enhanced versions of **Humphrey** (Zigurat Software / Made in Spain, 1988; code and graphics by J. Granados) for MSX1, MSX2 and MSX2+. All three use the engine of the original game, disassembled from the tape. The rules, the 40 stages and the scoring do not change. The graphics, the controls and the difficulty are new. The MSX2 and MSX2+ versions also have new music.

![Humphrey Enhanced cover](capturas/portada.png)

## Versions

| Version | File | Size | Mapper | Machine | SHA-1 |
|---|---|---|---|---|---|
| MSX1 | `Humphrey Enhanced MSX1 v1.1.rom` | 64 KB | ASCII16 | MSX1 or higher | `3257d722d096396f6a04be8884a990a761f9b52f` |
| MSX2 | `Humphrey Enhanced MSX2 v1.1.rom` | 512 KB | ASCII16 | MSX2 or higher | `563c133875daf0a295a4b2810743f9784608f2d7` |
| MSX2+ | `Humphrey Enhanced MSX2+ v1.1.rom` | 512 KB | ASCII16 | MSX2+ or turbo R | `9cde45ef18868c5e5a09357ec94ef3144f1e9020` |

The ROM files are in the [v1.1 release](https://github.com/araubi/Humphrey_Enhanced/releases/tag/v1.1). openMSX detects the mapper automatically.

- **MSX1.** The white parts of the characters are sprites. The black outline stays in the background. The game runs 1.4 to 1.6 times faster than the original, and turns are easier. A limiter keeps the same pace at 50 Hz and at 60 Hz (study in `docs/INFORME_velocidad_MSX1.md`, in Spanish). Tested in openMSX with Philips VG-8020, Sony HB-F900 and Panasonic FS-A1WSX.
- **MSX2.** The board turns 90 degrees, in SCREEN 5, with hardware vertical scroll. The tiles, the enemies and the screens have new colour graphics. The game has 10 new ragtime tunes for the PSG. Tested in openMSX with Sony HB-F900, Philips NMS 8250, Panasonic FS-A1, FS-A1F and FS-A1WSX.
- **MSX2+.** The board keeps the original orientation, in SCREEN 5, with pixel-by-pixel horizontal scroll from the V9958 (R#26 and R#27). It uses the colour graphics and the music of the MSX2 version. Tested in openMSX with Panasonic FS-A1WSX and Sony HB-F1XDJ.

## Changes in v1.1

- Menu with an arrow, controlled with the cursor keys or with the joystick.
- The joystick button skips the loading and credits screens, the stage titles and the high-score table.
- The game uses the device that starts it: keyboard or joystick.

## Screenshots

| | |
|---|---|
| ![MSX1, menu](capturas/msx1_menu.png) | ![MSX1, stage 1](capturas/msx1_juego.png) |
| MSX1: menu | MSX1: stage 1 |
| ![MSX2, menu](capturas/msx2_menu.png) | ![MSX2, stage 1](capturas/msx2_juego.png) |
| MSX2: menu | MSX2: stage 1, turned |
| ![MSX2+, menu](capturas/msx2plus_menu.png) | ![MSX2+, stage 1](capturas/msx2plus_juego.png) |
| MSX2+: menu | MSX2+: stage 1 |

## Usage

    openmsx -machine Sony_HB-F900 -cart "Humphrey Enhanced MSX2 v1.1.rom"

The menu is in Spanish and has five options: TECLADO (keyboard), JOYSTICK, DIFICULTAD (difficulty: NORMAL or TEN PIEDAD, "have mercy"), EMPEZAR (start) and REEMPEZAR (restart). Move the arrow with the cursor keys or with joystick 1. Select with Space or with button 1. The game uses the device that selects EMPEZAR or REEMPEZAR. The keys T, J, D, E and A also select the options.

The joystick button also skips the loading and credits screens, the stage titles and the high-score table.

| Key | Action |
|---|---|
| Cursor keys | Walk |
| Space | Jump |
| ESC | Pause |
| ESC + SHIFT | Quit the game |

In the MSX2 version, the cursor keys follow the turned screen: up is up.

The TEN PIEDAD difficulty gives 8 lives, no flies before stage 25 and fewer enemies in stages 1 to 30.

## Build

The sources are in `msx1/`, `msx2/` and `msx2plus/`. You need:

- sjasmplus 1.24.0.
- Python 3 with numpy and Pillow.

The repository does not contain binaries of the original game. `msx1/fuentes/humphrey.asm` is the disassembly: sjasmplus assembles it into the game image (`humphrey.bin`), identical byte for byte to the tape block. The three versions start from this image. `msx1/build.py` also needs your own copy of the original tape (`.cas`).

Two items are missing:

- The source code of the ChipForge music player (VC-Anvil). Its author gave permission to use it in these games, but its source is not published here. The ROM files of the release contain it in compiled form.
- The intermediate images and graphics data, made with GfxForge and with the tools in each folder.

Thus the sources are mainly for reference. Each folder has its build script (`build.py`, `build_juego.py` and `build2.py`). The scripts use the paths of the original work folder. The change history of each version is in `docs/` (in Spanish).

## Structure

| Folder | Contents |
|---|---|
| `msx1/` | Disassembly of the original, patches of the MSX1 version, `build.py` and tools |
| `msx2/` | Engine of the turned version (`juego.asm`, `rom.asm`, `menu.inc`), `build_juego.py` and tools |
| `msx2plus/` | Engine of the MSX2+ version (`motor.asm`, `msx2plus.asm`), `build2.py` and tools |
| `docs/` | Change history of the three versions |
| `capturas/` | Screenshots for the README files |

## Credits

- Original game: Zigurat Software / Made in Spain, 1988. Code and graphics: J. Granados.
- Enhanced versions, disassembly, colour graphics and documentation: araubi, with Claude (Anthropic).
- Music of the MSX2 and MSX2+ versions: 10 ragtime tunes made with ChipForge for this project.
- Music player: ChipForge, by VC-Anvil, used with permission of its author.

## License and notices

- Python tools and build scripts: MIT license (`LICENSE`).
- Documentation, assembler sources, images and music data: CC BY-NC-SA 4.0 (`LICENSE-DOCS`).
- The original game, its trademarks, code, graphics, maps and music belong to their owners. The disassemblies and the ROM files contain this material. This project has no relation to Zigurat or to the rights holders, and it is not for profit. If you hold rights and want something removed, open an issue.
