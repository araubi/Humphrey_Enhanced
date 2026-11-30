# Rehace la cinta de Humphrey (Zigurat, 1988) a partir del desensamblado. Codigo propio, 5-11-2026.
# Uso: python build.py "Humphrey (1988)(Zigurat Software)(ES)[RUN'CAS-'].cas"   (la de FERPECT)
#   1. Ensambla fuentes/humphrey.asm y fuentes/cargador.asm con sjasmplus (PATH o variable SJASMPLUS).
#   2. Mete los dos binarios en una copia de la cinta original (el BASIC, la pantalla de carga y el
#      bloque de VRAM se toman de la cinta que se le pasa) y comprueba el SHA-1.
# Sin sjasmplus: herramientas/verifica.py comprueba los fuentes contra la imagen original.
import sys, os, shutil, subprocess, hashlib
B = os.path.dirname(os.path.abspath(__file__))
SHA_CAS = '9bdb2c54d815139a62fb5388d945cd902bb1701e'
SHA_TURBO = 'ab76fb66c40f58361e31d3339f2be35b85531b6d'   # cinta turbo (12-11-2026): v1.4, paso de scroll afinado
CAB = bytes.fromhex('1fa6debacc137d74')


def sjasm(src, *extra):
    exe = os.environ.get('SJASMPLUS') or shutil.which('sjasmplus')
    if not exe: sys.exit('No encuentro sjasmplus: ponlo en el PATH o en la variable SJASMPLUS.')
    subprocess.run([exe, '--nologo', *extra, os.path.basename(src)], cwd=os.path.dirname(src), check=True)


def enc(datos):
    # formato de DESC (rom.asm): ningun byte 32h; ESC 00 = ESC, ESC 01 = 32h, ESC n = n copias mas del
    # ultimo byte (n de 2 a 255, nunca 32h)
    ESC = 0xE5; out = bytearray(); i = 0
    while i < len(datos):
        x = datos[i]
        if x == ESC: out += bytes([ESC, 0])
        elif x == 0x32: out += bytes([ESC, 1])
        else: out.append(x)
        i += 1
        n = 0
        while i + n < len(datos) and datos[i + n] == x and n < 255: n += 1
        if n == 0x32: n -= 1
        if n >= 3:
            out += bytes([ESC, n]); i += n
    assert 0x32 not in out
    return bytes(out)


def desc(datos, total):
    ESC = 0xE5; out = bytearray(); i = 0
    while len(out) < total:
        x = datos[i]; i += 1
        if x != ESC: out.append(x); continue
        n = datos[i]; i += 1
        if n == 0: out.append(ESC)
        elif n == 1: out.append(0x32)
        else: out += bytes([out[-1]]) * n
    return bytes(out)


def codifica(f, juego, vram, suf):
    # ROM v1.1: la imagen va codificada para que los cargadores del OCM no tomen las LD (nn),A del
    # juego por cambios de banco; marcas para la deteccion del mapper (rom.asm, DETECTA)
    partes = {'c000': juego[0x8000:0xA290], 'b1': juego[0:0x4000], 'b2': juego[0x4000:0x8000], 'vram': vram}
    if suf == 'spr':   # codigo de la ROM con sprites que va fuera de la imagen (F87Fh)
        partes['zona'] = open(os.path.join(f, 'humphrey_sprites_zona.bin'), 'rb').read()
        partes['zona2'] = open(os.path.join(f, 'humphrey_sprites_zona2.bin'), 'rb').read()
        partes['zona3'] = open(os.path.join(f, 'humphrey_sprites_zona3.bin'), 'rb').read()
        partes['zona4'] = open(os.path.join(f, 'humphrey_sprites_zona4.bin'), 'rb').read()
        partes['zona5'] = open(os.path.join(f, 'humphrey_sprites_zona5.bin'), 'rb').read()
        partes['zona6'] = open(os.path.join(f, 'humphrey_sprites_zona6.bin'), 'rb').read()
        # codigo del menu y de la dificultad: en la VRAM libre (1C00h), lo trae CARGA_V a 8300h
        zv = open(os.path.join(f, 'humphrey_sprites_zonav.bin'), 'rb').read()
        # v1.19: ya no va en la VRAM (1C00h-1EFFh es la segunda tabla de nombres): a la RAM de la pagina 0
        # v1.14: color de los sprites de cada personaje (elegidos por Ruben, 22-11-2026), tabla en 1D00h:
        # una entrada por cada 32 bytes de grafico desde 927Ch. Tipos de enemigo 0-29 (120h = 9 entradas;
        # el 17 es la mosca), Humphrey en 12, las moscas grandes en 13, el resto (estallidos) blanco; las copias de la fase
        # (C3FCh, entrada 396, 4 x 21) las rellena COLORES al empezar cada fase.
        COLOR_TIPO = [13, 8, 4, 8, 7, 7, 9, 2, 9, 7, 5, 6, 9, 3, 4, 14, 5, 13, 2, 5, 13, 9, 2, 8, 8, 2, 2, 6, 14, 12]
        tabla = bytearray([15] * 481)
        for t, c in enumerate(COLOR_TIPO): tabla[9 * t:9 * t + 9] = bytes([c] * 9)
        tabla[270:351] = bytes([12] * 81)          # Humphrey (figuras 00-0Bh)
        tabla[364:378] = bytes([12] * 14)          # Humphrey encogiendose (0Eh, 0Dh, 0Ch)
        tabla[378:387] = bytes([13] * 9)           # moscas grandes (24h, 25h), como la mosca
        # v1.15: disposicion de los sprites de cada cuadro (herramientas/disposicion.py), en la entrada
        # siguiente a la de su puntero; las de las copias de la fase, en el tipo (+2, +3, +6, +7) para COLORES
        sys.path.insert(0, os.path.join(B, 'herramientas'))
        import disposicion
        for t in range(30):
            v = disposicion.variantes(juego, t)
            for k, e in enumerate((1, 5)):
                tabla[9 * t + e] = disposicion.disposicion(disposicion.blancos(juego, 0x927C + t * 0x120 + k * 0x90, 3))[1]
            for (n, l), e in zip(v, (2, 3, 6, 7)): tabla[9 * t + e] = l
        for k, a in enumerate((0xC1BC, 0xC24C)):  # la mosca volteada
            tabla[(a - 0x927C) // 32 + 1] = disposicion.disposicion(disposicion.blancos(juego, a, 3))[1]
        assert len(zv) <= 0x100
        # (v1.18: la tabla ya no se usa: solo Humphrey lleva sprites. v1.19: 1D00h es la segunda tabla de nombres)
        zw = open(os.path.join(f, 'humphrey_sprites_zonaw.bin'), 'rb').read()   # v1.15: COLORES, a 8200h
        assert len(zw) <= 0x100 and not any(vram[0x1F00:0x1F00 + len(zw)]), 'VRAM 1F00h no esta libre'
        vram = vram[:0x1F00] + zw + vram[0x1F00 + len(zw):]
        partes['vram'] = vram
        # v1.18: sprites de color de Humphrey (herramientas/h3_gen.py): al banco 3, tras la VRAM
        # v1.19: todo lo que va a la RAM de la pagina 0 en una imagen de 0100h a 3DFFh: sprites de Humphrey
        # (0100h), ZONA_V (3000h) y el codigo de las dos tablas de nombres (3400h, p0.asm)
        h3 = open(os.path.join(f, 'h3_datos.bin'), 'rb').read()
        p0c = open(os.path.join(f, 'p0_codigo.bin'), 'rb').read()
        p0f = open(os.path.join(f, 'p0_fig.bin'), 'rb').read()         # v1.20: p0b.asm, a 3800h
        assert len(h3) <= 0x2F00 and len(p0c) <= 0x0400 and len(p0f) <= 0x500
        p0 = bytearray(0x3D00)
        p0[0:len(h3)] = h3
        p0[0x2F00:0x2F00 + len(zv)] = zv
        p0[0x3300:0x3300 + len(p0c)] = p0c
        p0[0x3700:0x3700 + len(p0f)] = p0f
        h3 = bytes(p0)
        partes['h3'] = h3
        assert len(enc(vram)) + len(enc(h3)) <= 0x4000, 'el banco 3 se pasa de 16 KB'
        open(os.path.join(f, 'h3_largo.inc'), 'w').write('H3_LARGO equ %d' % len(h3) + chr(10))
    for k, v in partes.items():
        e = enc(v); assert desc(e, len(v)) == v and len(e) <= 0x3F00, k
        open(os.path.join(f, 'enc_%s_%s.bin' % (suf, k)), 'wb').write(e)
    a16 = enc(vram)[0]              # byte C000h de la ROM (banco 3 de 16K)
    b1 = enc(juego[0:0x4000])
    a8 = b1[0x2000] if len(b1) > 0x2000 else 0xFF   # byte 6000h de la ROM (pagina 3 de 8K)
    assert len({a16, a8, 0x41}) == 3, 'marcas de mapper repetidas: A16 %02X, 8K3 %02X' % (a16, a8)
    open(os.path.join(f, 'marcas_%s.inc' % suf), 'w').write('MARCA_A16 equ %03Xh' % a16 + chr(10) + 'MARCA_8K3 equ %03Xh' % a8 + chr(10))


def main():
    if len(sys.argv) < 2:
        sys.exit('Uso: python build.py cinta_original.cas')
    cas = bytearray(open(sys.argv[1], 'rb').read())
    pos = [i for i in range(0, len(cas), 8) if cas[i:i + 8] == CAB]
    if len(pos) != 9: sys.exit('No parece la cinta de Humphrey (esperaba 9 bloques).')
    f = os.path.join(B, 'fuentes')
    sjasm(os.path.join(f, 'cargador.asm')); sjasm(os.path.join(f, 'humphrey.asm'))
    carg = open(os.path.join(f, 'cargador.bin'), 'rb').read()
    juego = open(os.path.join(f, 'humphrey.bin'), 'rb').read()
    assert len(carg) == 0x227 and len(juego) == 0xA290, 'tamanos inesperados'
    cas[pos[6] + 8 + 6:pos[6] + 8 + 6 + len(carg)] = carg
    cas[pos[7] + 8:pos[7] + 8 + len(juego)] = juego
    out = os.path.join(B, 'Humphrey_rehecha.cas'); open(out, 'wb').write(cas)
    h = hashlib.sha1(cas).hexdigest()
    print(out, h, 'IDENTICA a la de FERPECT' if h == SHA_CAS else 'DISTINTA (sha1 esperado %s)' % SHA_CAS)
    # Version turbo: fuentes/turbo.asm incluye humphrey.asm y le pone los parches
    sjasm(os.path.join(f, 'turbo.asm'))
    turbo = open(os.path.join(f, 'humphrey_turbo.bin'), 'rb').read()
    assert len(turbo) == 0xA290, 'tamano inesperado del turbo'
    cas[pos[7] + 8:pos[7] + 8 + len(turbo)] = turbo
    out = os.path.join(B, 'Humphrey_turbo.cas'); open(out, 'wb').write(cas)
    h = hashlib.sha1(cas).hexdigest()
    print(out, h, 'igual a la probada' if h == SHA_TURBO else 'DISTINTA de la probada (%s)' % SHA_TURBO)
    # ROM ASCII16: necesita la VRAM del juego (bloque 8 de la cinta)
    vram = cas[pos[8] + 8:pos[8] + 8 + 0x4000]
    open(os.path.join(f, 'vram.bin'), 'wb').write(vram)
    codifica(f, turbo, vram, 'tur')
    sjasm(os.path.join(f, 'rom.asm'))
    rom = open(os.path.join(f, 'Humphrey_turbo.rom'), 'rb').read()
    assert len(rom) == 0x10000, 'la ROM no mide 64 KB'
    shutil.copy(os.path.join(f, 'Humphrey_turbo.rom'), os.path.join(B, 'Humphrey_turbo.rom'))
    print(os.path.join(B, 'Humphrey_turbo.rom'), hashlib.sha1(rom).hexdigest())
    # Prueba con sprites (solo ROM): turbo + fuentes/sprites.asm
    # v1.18: sprites de color de Humphrey (tarda unos minutos: solo si cambia la hoja o la herramienta)
    h3 = [os.path.join(f, 'humphrey_3colores.png'), os.path.join(B, 'herramientas', 'h3_gen.py')]
    if not os.path.exists(os.path.join(f, 'h3_datos.bin')) or os.path.getmtime(os.path.join(f, 'h3_datos.bin')) < max(map(os.path.getmtime, h3)):
        subprocess.run([sys.executable, os.path.join(B, 'herramientas', 'h3_gen.py')], cwd=B, check=True)
    sjasm(os.path.join(f, 'turbo.asm'), '-DSPRITES')
    codifica(f, open(os.path.join(f, 'humphrey_sprites.bin'), 'rb').read(), vram, 'spr')
    sjasm(os.path.join(f, 'rom.asm'), '-DSPRITES')
    # (la prueba de camara pegada, fuentes/camara.asm con -DCAMARA, se descarto el 17-11-2026)
    shutil.copy(os.path.join(f, 'Humphrey_sprites.rom'), os.path.join(B, 'Humphrey_sprites.rom'))
    # Bytes libres en cada hueco de la version con sprites
    sjasm(os.path.join(f, 'turbo.asm'), '-DSPRITES', '--sym=sprites.sym')
    subprocess.run([sys.executable, os.path.join(B, 'herramientas', 'libres.py'), os.path.join(f, 'sprites.sym')] +
                   [os.path.join(f, x) for x in ('turbo.asm', 'scroll.asm', 'optim.asm', 'sprites.asm')], check=True)
    print(os.path.join(B, 'Humphrey_sprites.rom'), hashlib.sha1(open(os.path.join(B, 'Humphrey_sprites.rom'), 'rb').read()).hexdigest())


if __name__ == '__main__':
    main()
