# Humphrey Enhanced

[Español](README.md) | [English](README.en.md)

**Humphrey**（Zigurat Software / Made in Spain、1988年。プログラムとグラフィック：J. Granados）の MSX1・MSX2・MSX2+ 用の改良版3本です。3本ともテープから逆アセンブルした原作のエンジンを使います。ルール、40面、得点は原作と同じです。新しくしたのはグラフィック、操作、難易度です。MSX2 版と MSX2+ 版には新しい音楽もあります。

![Humphrey Enhanced の表紙](capturas/portada.png)

## バージョン

| 版 | ファイル | 容量 | メガロム | 機種 | SHA-1 |
|---|---|---|---|---|---|
| MSX1 | `Humphrey Enhanced MSX1 v1.1.rom` | 64 KB | ASCII16 | MSX1 以上 | `3257d722d096396f6a04be8884a990a761f9b52f` |
| MSX2 | `Humphrey Enhanced MSX2 v1.1.rom` | 512 KB | ASCII16 | MSX2 以上 | `563c133875daf0a295a4b2810743f9784608f2d7` |
| MSX2+ | `Humphrey Enhanced MSX2+ v1.1.rom` | 512 KB | ASCII16 | MSX2+ または turbo R | `9cde45ef18868c5e5a09357ec94ef3144f1e9020` |

ROM は [v1.1 リリース](https://github.com/araubi/Humphrey_Enhanced/releases/tag/v1.1) にあります。openMSX はメガロムの種類を自動で判別します。

- **MSX1 版。** キャラクターの白い部分はスプライト、黒い輪郭は背景で表示します。原作の1.4〜1.6倍の速さで動き、曲がるのが簡単です。リミッターにより、50 Hz でも 60 Hz でも同じ速さです（調査：`docs/INFORME_velocidad_MSX1.md`、スペイン語）。openMSX の Philips VG-8020、Sony HB-F900、Panasonic FS-A1WSX で確認しました。
- **MSX2 版。** 盤面を90度回転し、SCREEN 5 のハードウェア縦スクロールで表示します。タイル、敵、各画面はカラーで描き直しました。PSG 用の新しいラグタイム10曲が入っています。openMSX の Sony HB-F900、Philips NMS 8250、Panasonic FS-A1、FS-A1F、FS-A1WSX で確認しました。
- **MSX2+ 版。** 盤面は原作の向きのまま、SCREEN 5 で V9958 の1ドット単位の横スクロール（R#26、R#27）を使います。グラフィックと音楽は MSX2 版と同じです。openMSX の Panasonic FS-A1WSX と Sony HB-F1XDJ で確認しました。

## v1.1 の変更点

- 矢印付きのメニュー。カーソルキーまたはジョイスティックで操作します。
- ジョイスティックのボタンで、ロード画面、クレジット画面、面の表示、ハイスコア表を進めます。
- ゲームを開始した機器（キーボードかジョイスティック）で操作します。

## スクリーンショット

| | |
|---|---|
| ![MSX1、メニュー](capturas/msx1_menu.png) | ![MSX1、1面](capturas/msx1_juego.png) |
| MSX1：メニュー | MSX1：1面 |
| ![MSX2、メニュー](capturas/msx2_menu.png) | ![MSX2、1面](capturas/msx2_juego.png) |
| MSX2：メニュー | MSX2：1面（回転） |
| ![MSX2+、メニュー](capturas/msx2plus_menu.png) | ![MSX2+、1面](capturas/msx2plus_juego.png) |
| MSX2+：メニュー | MSX2+：1面 |

## 遊び方

    openmsx -machine Sony_HB-F900 -cart "Humphrey Enhanced MSX2 v1.1.rom"

メニューはスペイン語で、TECLADO（キーボード）、JOYSTICK（ジョイスティック）、DIFICULTAD（難易度：NORMAL または TEN PIEDAD＝「お手やわらかに」）、EMPEZAR（スタート）、REEMPEZAR（続きから）の5項目です。矢印はカーソルキーかジョイスティック1で動かし、スペースかボタン1で選びます。EMPEZAR または REEMPEZAR を選んだ機器（キーボードかジョイスティック）でゲームを操作します。T、J、D、E、A のキーでも選べます。

ジョイスティックのボタンで、ロード画面、クレジット画面、面の表示、ハイスコア表も先へ進めます。

| キー | 動作 |
|---|---|
| カーソルキー | 移動 |
| スペース | ジャンプ |
| ESC | ポーズ |
| ESC + SHIFT | ゲームをやめる |

MSX2 版では、カーソルキーは回転した画面の向きに合わせてあります（上キーで画面の上へ進みます）。

TEN PIEDAD では残機が8になり、25面まではハエが出ず、1〜30面の敵が少なくなります。

## ビルド

ソースは `msx1/`、`msx2/`、`msx2plus/` にあります。必要なもの：

- sjasmplus 1.24.0
- Python 3（numpy と Pillow）

このリポジトリには原作のバイナリは含まれません。`msx1/fuentes/humphrey.asm` は逆アセンブル結果で、sjasmplus でアセンブルするとテープのブロックと1バイトも違わないゲームイメージ（`humphrey.bin`）になります。3本ともこのイメージから作ります。`msx1/build.py` には、ご自身で用意した原作テープ（`.cas`）も必要です。

次の2つは含まれていません：

- ChipForge（VC-Anvil）の音楽ドライバのソース。作者の許可を得てこれらのゲームで使っていますが、ソースはここでは公開しません。リリースの ROM にはコンパイル済みで入っています。
- GfxForge と各フォルダのツールで作った中間画像とグラフィックデータ。

そのため、ソースは主に参考用です。各フォルダにビルド用スクリプト（`build.py`、`build_juego.py`、`build2.py`）があります。スクリプトは元の作業フォルダのパスを使います。各版の変更履歴は `docs/` にあります（スペイン語）。

## 構成

| フォルダ | 内容 |
|---|---|
| `msx1/` | 原作の逆アセンブル、MSX1 版のパッチ、`build.py`、ツール |
| `msx2/` | 回転版のエンジン（`juego.asm`、`rom.asm`、`menu.inc`）、`build_juego.py`、ツール |
| `msx2plus/` | MSX2+ 版のエンジン（`motor.asm`、`msx2plus.asm`）、`build2.py`、ツール |
| `docs/` | 3本の変更履歴 |
| `capturas/` | README 用のスクリーンショット |

## クレジット

- 原作：Zigurat Software / Made in Spain、1988年。プログラムとグラフィック：J. Granados
- 改良版、逆アセンブル、カラーグラフィック、ドキュメント：araubi（Claude〔Anthropic〕と共同）
- MSX2 版と MSX2+ 版の音楽：このプロジェクトのために ChipForge で作ったラグタイム10曲
- 音楽ドライバ：ChipForge（VC-Anvil）。作者の許可を得て使用

## ライセンスと注意

- Python のツールとビルド用スクリプト：MIT ライセンス（`LICENSE`）
- ドキュメント、アセンブラのソース、画像、音楽データ：CC BY-NC-SA 4.0（`LICENSE-DOCS`）
- 原作、その商標、プログラム、グラフィック、マップ、音楽の権利は各権利者にあります。逆アセンブル結果と ROM にはこれらが含まれます。このプロジェクトは Zigurat および権利者とは関係がなく、非営利です。権利者の方で削除を希望される場合は Issue を開いてください。
