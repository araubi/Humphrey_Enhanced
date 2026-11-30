; Cargador "todo" de Humphrey (Zigurat, 1988): bloque 6 de la cinta, BLOAD en 85FCh-8822h.
; Desensamblado propio (5-11-2026). Ensamblar: sjasmplus cargador.asm -> cargador.bin
	output "cargador.bin"
	org 085FCh
RDSLT	equ 0000Ch
WRSLT	equ 00014h
LDIRMV	equ 00059h
LDIRVM	equ 0005Ch
TAPION	equ 000E1h
TAPIN	equ 000E4h
TAPIOF	equ 000E7h
TAPOON	equ 000EAh
TAPOUT	equ 000EDh
TAPOOF	equ 000F0h
SLOT_P0	equ 0F931h
SLOT_P1	equ 0F932h
EXPTBL	equ 0FCC1h
SLTTBL	equ 0FCC5h
ENTRADA:
	jp NADA                   ; 85FC  C3 FA 87  BLOAD sin ,R: este JP no se usa (el BASIC hace DEFUSR=34703 = 878Fh)
P1_RAM:
	ld h,40h                  ; 85FF  26 40
	ld a,(SLOT_P1)            ; 8601  3A 32 F9
	jr PON_SLOT               ; 8604  18 53
P1_BIOS:
	ld h,40h                  ; 8606  26 40
	ld a,(0FCC2h)             ; 8608  3A C2 FC
	jr PON_SLOT               ; 860B  18 4C
P0_RAM:
	ld h,00h                  ; 860D  26 00
	ld a,(SLOT_P0)            ; 860F  3A 31 F9
	jr PON_SLOT               ; 8612  18 45
P0_BIOS:
	ld h,00h                  ; 8614  26 00
	ld a,(EXPTBL)             ; 8616  3A C1 FC
	jr PON_SLOT               ; 8619  18 3E
	nop                       ; 861B  00
	nop                       ; 861C  00
BUSCA_RAM:
	ld h,40h                  ; 861D  26 40  busca RAM en las paginas 1 y 0 y guarda su slot en F932h / F931h
	call PRUEBA_RAM           ; 861F  CD 34 86
	jp c,0000h                ; 8622  DA 00 00
	ld (SLOT_P1),a            ; 8625  32 32 F9
	ld h,00h                  ; 8628  26 00
	call PRUEBA_RAM           ; 862A  CD 34 86
	jp c,0000h                ; 862D  DA 00 00
	ld (SLOT_P0),a            ; 8630  32 31 F9
	ret                       ; 8633  C9
PRUEBA_RAM:
	ld b,10h                  ; 8634  06 10
L_8636:
	push bc                   ; 8636  C5
	ld a,b                    ; 8637  78
	dec a                     ; 8638  3D
	cp 04h                    ; 8639  FE 04
	jr c,L_863F               ; 863B  38 02
	set 7,a                   ; 863D  CB FF
L_863F:
	ld (VARIABLE),a              ; 863F  32 58 86
	ld e,0AAh                 ; 8642  1E AA
	call WRSLT                ; 8644  CD 14 00
	ld a,(VARIABLE)              ; 8647  3A 58 86
	call RDSLT                ; 864A  CD 0C 00
	cp 0AAh                   ; 864D  FE AA
	pop bc                    ; 864F  C1
	ld a,(VARIABLE)              ; 8650  3A 58 86
	ret z                     ; 8653  C8
	djnz L_8636               ; 8654  10 E0
	scf                       ; 8656  37
	ret                       ; 8657  C9
VARIABLE:
	db 00h				; 8658  slot de prueba
PON_SLOT:
	call L_86AD               ; 8659  CD AD 86
	jp m,L_8666               ; 865C  FA 66 86
	in a,(0A8h)               ; 865F  DB A8
	and c                     ; 8661  A1
	or b                      ; 8662  B0
	out (0A8h),a              ; 8663  D3 A8
	ret                       ; 8665  C9
L_8666:
	push hl                   ; 8666  E5
	call L_8679               ; 8667  CD 79 86
	ld c,a                    ; 866A  4F
	ld b,00h                  ; 866B  06 00
	ld a,l                    ; 866D  7D
	and h                     ; 866E  A4
	or d                      ; 866F  B2
	ld hl,SLTTBL              ; 8670  21 C5 FC
	add hl,bc                 ; 8673  09
	ld (hl),a                 ; 8674  77
	pop hl                    ; 8675  E1
	ld a,c                    ; 8676  79
	jr PON_SLOT               ; 8677  18 E0
L_8679:
	push af                   ; 8679  F5
	ld a,d                    ; 867A  7A
	and 0C0h                  ; 867B  E6 C0
	ld c,a                    ; 867D  4F
	pop af                    ; 867E  F1
	push af                   ; 867F  F5
	ld d,a                    ; 8680  57
	in a,(0A8h)               ; 8681  DB A8
	ld b,a                    ; 8683  47
	and 3Fh                   ; 8684  E6 3F
	or c                      ; 8686  B1
	out (0A8h),a              ; 8687  D3 A8
	ld a,d                    ; 8689  7A
	rrca                      ; 868A  0F
	rrca                      ; 868B  0F
	and 03h                   ; 868C  E6 03
	ld d,a                    ; 868E  57
	ld a,0ABh                 ; 868F  3E AB
L_8691:
	add a,55h                 ; 8691  C6 55
	dec d                     ; 8693  15
	jp p,L_8691               ; 8694  F2 91 86
	and e                     ; 8697  A3
	ld d,a                    ; 8698  57
	ld a,e                    ; 8699  7B
	cpl                       ; 869A  2F
	ld h,a                    ; 869B  67
	ld a,(0FFFFh)             ; 869C  3A FF FF
	cpl                       ; 869F  2F
	ld l,a                    ; 86A0  6F
	and b                     ; 86A1  A0
	or d                      ; 86A2  B2
	ld (0FFFFh),a             ; 86A3  32 FF FF
	ld a,b                    ; 86A6  78
	out (0A8h),a              ; 86A7  D3 A8
	pop af                    ; 86A9  F1
	and 03h                   ; 86AA  E6 03
	ret                       ; 86AC  C9
L_86AD:
	di                        ; 86AD  F3
	push af                   ; 86AE  F5
	ld a,h                    ; 86AF  7C
	rlca                      ; 86B0  07
	rlca                      ; 86B1  07
	and 03h                   ; 86B2  E6 03
	ld e,a                    ; 86B4  5F
	ld a,0C0h                 ; 86B5  3E C0
L_86B7:
	rlca                      ; 86B7  07
	rlca                      ; 86B8  07
	dec e                     ; 86B9  1D
	jp p,L_86B7               ; 86BA  F2 B7 86
	ld e,a                    ; 86BD  5F
	cpl                       ; 86BE  2F
	ld c,a                    ; 86BF  4F
	pop af                    ; 86C0  F1
	push af                   ; 86C1  F5
	and 03h                   ; 86C2  E6 03
	inc a                     ; 86C4  3C
	ld b,a                    ; 86C5  47
	ld a,0ABh                 ; 86C6  3E AB
L_86C8:
	add a,55h                 ; 86C8  C6 55
	djnz L_86C8               ; 86CA  10 FC
	ld d,a                    ; 86CC  57
	and e                     ; 86CD  A3
	ld b,a                    ; 86CE  47
	pop af                    ; 86CF  F1
	and a                     ; 86D0  A7
	ret                       ; 86D1  C9
INTERCAMBIA:
	ld hl,0000h               ; 86D2  21 00 00  intercambia 0000h-3FFFh con 4000h-7FFFh (las dos paginas en RAM)
	ld de,4000h               ; 86D5  11 00 40
	ld bc,4000h               ; 86D8  01 00 40
L_86DB:
	push bc                   ; 86DB  C5
	ld a,(de)                 ; 86DC  1A
	ld c,(hl)                 ; 86DD  4E
	ld (hl),a                 ; 86DE  77
	ld a,c                    ; 86DF  79
	ld (de),a                 ; 86E0  12
	inc hl                    ; 86E1  23
	inc de                    ; 86E2  13
	pop bc                    ; 86E3  C1
	dec bc                    ; 86E4  0B
	ld a,b                    ; 86E5  78
	or c                      ; 86E6  B1
	jr nz,L_86DB              ; 86E7  20 F2
	ret                       ; 86E9  C9
HERRAMIENTA_1:
	di                        ; 86EA  F3  herramientas de Zigurat para preparar el master: no se usan al cargar
	call BUSCA_RAM            ; 86EB  CD 1D 86
	call P0_RAM               ; 86EE  CD 0D 86
	ld hl,8CA0h               ; 86F1  21 A0 8C
	ld de,0000h               ; 86F4  11 00 00
	ld bc,4000h               ; 86F7  01 00 40
	ldir                      ; 86FA  ED B0
	call P0_BIOS              ; 86FC  CD 14 86
	ei                        ; 86FF  FB
	ret                       ; 8700  C9
HERRAMIENTA_2:
	di                        ; 8701  F3
	call P1_RAM               ; 8702  CD FF 85
	ld hl,927Ch               ; 8705  21 7C 92
	ld de,4000h               ; 8708  11 00 40
	ld bc,27A3h               ; 870B  01 A3 27
	ldir                      ; 870E  ED B0
	call P1_BIOS              ; 8710  CD 06 86
	ei                        ; 8713  FB
	ret                       ; 8714  C9
HERRAMIENTA_3:
	di                        ; 8715  F3
	call P1_RAM               ; 8716  CD FF 85
	ld de,0B98Ch              ; 8719  11 8C B9
	ld hl,4000h               ; 871C  21 00 40
	ld bc,27A3h               ; 871F  01 A3 27
	ldir                      ; 8722  ED B0
	ld de,4000h               ; 8724  11 00 40
	ld hl,0000h               ; 8727  21 00 00
	ld bc,4000h               ; 872A  01 00 40
	call LDIRMV               ; 872D  CD 59 00
	call P0_RAM               ; 8730  CD 0D 86
	call INTERCAMBIA          ; 8733  CD D2 86
	call P0_BIOS              ; 8736  CD 14 86
	call P1_BIOS              ; 8739  CD 06 86
	ei                        ; 873C  FB
	ret                       ; 873D  C9
HERRAMIENTA_4:
	di                        ; 873E  F3
	call P1_RAM               ; 873F  CD FF 85
	jp 4000h                  ; 8742  C3 00 40
GRABA_CINTA:
	di                        ; 8745  F3  graba en cinta, sin cabecera, 4000h-E28Fh y luego la VRAM: la cinta se hizo con esto
	call P1_RAM               ; 8746  CD FF 85
	ld a,01h                  ; 8749  3E 01
	call TAPOON               ; 874B  CD EA 00
	ld hl,4000h               ; 874E  21 00 40
	ld bc,0A290h              ; 8751  01 90 A2
L_8754:
	push bc                   ; 8754  C5
	push hl                   ; 8755  E5
	ld a,(hl)                 ; 8756  7E
	call TAPOUT               ; 8757  CD ED 00
	pop hl                    ; 875A  E1
	inc hl                    ; 875B  23
	pop bc                    ; 875C  C1
	dec bc                    ; 875D  0B
	ld a,b                    ; 875E  78
	or c                      ; 875F  B1
	jr nz,L_8754              ; 8760  20 F2
	call TAPOOF               ; 8762  CD F0 00
	call P0_RAM               ; 8765  CD 0D 86
	call INTERCAMBIA          ; 8768  CD D2 86
	call P0_BIOS              ; 876B  CD 14 86
	ld a,01h                  ; 876E  3E 01
	call TAPOON               ; 8770  CD EA 00
	ld hl,4000h               ; 8773  21 00 40
	ld bc,4000h               ; 8776  01 00 40
L_8779:
	push bc                   ; 8779  C5
	push hl                   ; 877A  E5
	ld a,(hl)                 ; 877B  7E
	call TAPOUT               ; 877C  CD ED 00
	pop hl                    ; 877F  E1
	inc hl                    ; 8780  23
	pop bc                    ; 8781  C1
	dec bc                    ; 8782  0B
	ld a,b                    ; 8783  78
	or c                      ; 8784  B1
	jr nz,L_8779              ; 8785  20 F2
	call TAPOOF               ; 8787  CD F0 00
	call P1_BIOS              ; 878A  CD 06 86
	ei                        ; 878D  FB
	ret                       ; 878E  C9
CARGA:
	di                        ; 878F  F3  cargador de verdad (USR del BASIC)
	ld sp,0F230h              ; 8790  31 30 F2
	call BUSCA_RAM            ; 8793  CD 1D 86
	ld hl,8CA0h               ; 8796  21 A0 8C  la pantalla de carga (8CA0h) pasa a la VRAM mientras se carga lo demas
	ld de,0000h               ; 8799  11 00 00
	ld bc,4000h               ; 879C  01 00 40
	call LDIRVM               ; 879F  CD 5C 00
	call P1_RAM               ; 87A2  CD FF 85
	call TAPION               ; 87A5  CD E1 00  bloque 7 sin cabecera: A290h bytes a 4000h-E28Fh (se pisa a si mismo con los mismos bytes)
	ld hl,4000h               ; 87A8  21 00 40
	ld bc,0A290h              ; 87AB  01 90 A2
L_87AE:
	push bc                   ; 87AE  C5
	push hl                   ; 87AF  E5
	call TAPIN                ; 87B0  CD E4 00
	pop hl                    ; 87B3  E1
	ld (hl),a                 ; 87B4  77
	inc hl                    ; 87B5  23
	pop bc                    ; 87B6  C1
	dec bc                    ; 87B7  0B
	ld a,b                    ; 87B8  78
	or c                      ; 87B9  B1
	jr nz,L_87AE              ; 87BA  20 F2
	call TAPIOF               ; 87BC  CD E7 00
	call P0_RAM               ; 87BF  CD 0D 86  los primeros 16 KB pasan a la RAM de la pagina 0 (intercambio)
	call INTERCAMBIA          ; 87C2  CD D2 86
	call P0_BIOS              ; 87C5  CD 14 86
	call TAPION               ; 87C8  CD E1 00  bloque 8: 16 KB a 4000h, que es la VRAM del juego
	ld hl,4000h               ; 87CB  21 00 40
	ld bc,4000h               ; 87CE  01 00 40
L_87D1:
	push bc                   ; 87D1  C5
	push hl                   ; 87D2  E5
	call TAPIN                ; 87D3  CD E4 00
	pop hl                    ; 87D6  E1
	ld (hl),a                 ; 87D7  77
	inc hl                    ; 87D8  23
	pop bc                    ; 87D9  C1
	dec bc                    ; 87DA  0B
	ld a,b                    ; 87DB  78
	or c                      ; 87DC  B1
	jr nz,L_87D1              ; 87DD  20 F2
	call TAPIOF               ; 87DF  CD E7 00
	ld hl,4000h               ; 87E2  21 00 40  4000h -> VRAM 0000h, y otro intercambio: 4000h-7FFFh vuelve a tener el codigo
	ld de,0000h               ; 87E5  11 00 00
	ld bc,4000h               ; 87E8  01 00 40
	call LDIRVM               ; 87EB  CD 5C 00
	call P0_RAM               ; 87EE  CD 0D 86
	call INTERCAMBIA          ; 87F1  CD D2 86
	call P0_BIOS              ; 87F4  CD 14 86
	jp 4000h                  ; 87F7  C3 00 40  al juego, con la BIOS en la pagina 0
NADA:
	ret                       ; 87FA  C9
	db 0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh	; 87FB  relleno con EI y despues memoria vieja del equipo de desarrollo
	db 77h,01h,11h,11h,00h,0DDh,19h,10h,0E3h,0DDh,21h,27h,44h,3Eh,38h,32h	; 880B
	db 0AEh,43h,5Fh,3Eh,07h,0CDh,93h,00h	; 881B
