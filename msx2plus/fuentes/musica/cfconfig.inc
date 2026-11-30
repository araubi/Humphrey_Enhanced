; cfconfig.inc de ChipForge con dos cambios para Humphrey MSX2+ (CF_RAM y CF_ROUTES -> MI_ROUTE)
; p29: rags con el tenor de los relevos en el canal A (musica/rag.py con RAG_TENOR_A=1, salida_juego/)
; cfconfig.inc - generado por tools/omsx/rom.ts (no editar a mano)
; chips: PSG · canales 3 · subcanciones 10
CF_STREAM      equ 0
CF_RAM         equ 0A700h      ; Humphrey MSX2+: segmento 3 de la RAM en la pagina 2 (8000h-BFFFh)
CF_NCHAN       equ 3
CF_NSEQ        equ 48
CF_NINS        equ 45
CF_INSREC      equ 1565
CF_PSG         equ 1
CF_SCC         equ 0
CF_SCCP        equ 0
CF_OPLL        equ 0
CF_Y8950       equ 0
CF_ADPCM       equ 0
CF_OPL4        equ 0
CF_SLOT6       equ 0
CF_FADE        equ 1
CF_HZ          equ 0
CF_LOOK        equ 0
CF_SMALL       equ 0
CF_INLP        equ 1
CF_FX_ARP      equ 1
CF_FX_SLIDE    equ 1
CF_FX_PORTA    equ 1
CF_FX_VIB      equ 1
CF_FX_TREM     equ 0
CF_FX_VSL      equ 1
CF_FX_RTG      equ 0
CF_FX_CUT      equ 1
CF_FX_DLY      equ 1
CF_FX_LEG      equ 0
CF_FX_FINE     equ 0
CF_FX_NREL     equ 0
CF_FX_MREL     equ 0
CF_FX_JUMP     equ 1
CF_FX_ENVSL    equ 0
CF_FX_AENV     equ 0
CF_FX_FMOP     equ 0
CF_FX_FMREG    equ 0
CF_FX_GROOVE   equ 1
CF_FX_TEMPO    equ 0
CF_FX_CVOL     equ 0
CF_PARAM       equ 0
CF_FIXARP      equ 0
CF_RELP        equ 0
CF_INSENV      equ 0
CF_ROWFX       equ 1
CF_SCCP_PRIM   equ 0
CF_PSG_CH      equ 0

        MACRO CF_ROUTES                 ; Humphrey MSX2+: MI_ROUTE (musica.asm): A y B siempre; C, solo sin efecto
        call MI_ROUTE
        ENDM

        MACRO CF_TICKS
        CHFAST cf_chans+0*CHSZ+128, 0, 0, 67759685, 0, 15
        CHFAST cf_chans+1*CHSZ+128, 0, 1, 68157189, 0, 15
        CHFAST cf_chans+2*CHSZ+128, 0, 2, 67895041, 0, 15
        ENDM

        MACRO CF_ROWS
        CHROW cf_chans+0*CHSZ+128, 69
        CHROW cf_chans+1*CHSZ+128, 5
        CHROW cf_chans+2*CHSZ+128, 1
        ENDM

        MACRO CF_LOADS
        CHLOAD cf_chans+0*CHSZ+128, 0
        CHLOAD cf_chans+1*CHSZ+128, 1
        CHLOAD cf_chans+2*CHSZ+128, 2
        ENDM

CF_QMAX        equ 38
CF_QSZ         equ 768
CF_QD          equ 16
CF_BUDGET      equ 112
CF_YW          equ 8
CF_YR          equ 4
CF_YT          equ 9
CF_YG          equ 18
CF_YB          equ 7
CF_YP          equ 5
CF_YV          equ 2
CF_YX          equ 2
CF_YC          equ 6
CF_YS          equ 3
CF_YL          equ 7
CF_YA          equ 3
CF_YQ          equ 4
CF_YVS         equ 7
CF_YWL         equ 6
CF_YWP         equ 8
CF_YWV         equ 4
CF_YWX         equ 0

        MACRO CF_OUTS
        call o_psg
        ENDM

        MACRO CF_INITW
        call cfi_w_psg
        ENDM
        DEFINE CF_CHIPTXT "PSG"
