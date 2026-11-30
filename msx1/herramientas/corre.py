# Lanza openMSX con un medio (rom/cas/dsk), anota los dispositivos de cartucho (mapper) y saca
# capturas segun un guion de tiempos. Basado en el corre.py de Antarctic (codigo propio, 5-11-2026).
# Uso: python corre.py fichero etiqueta [maquina] [segundos_fin] [guion_extra.tcl]
import os, sys, subprocess
BASE = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
OUT = os.path.join(BASE, 'trabajo', 'capturas')
EXE = r'D:\Juegos\openMSX\openmsx.exe'
os.makedirs(OUT, exist_ok=True)

TCL = r'''
set out "{out}"
set tag "{tag}"
proc info {{}} {{
  global out tag
  set f [open "$out/$tag.txt" w]
  foreach d [machine_info device] {{
    catch {{ set i [machine_info device $d]; if {{[string match "*mappertype*" $i] || [string match "*ROM*" $i]}} {{ puts $f "device {{$d}} $i" }} }}
  }}
  close $f
}}
after time 1 info
set throttle off
proc shot {{n}} {{
  set ::throttle on
  after time 0.15 [list apply {{{{n}} {{ global out tag; screenshot -raw "$out/${{tag}}_$n.png"; set ::throttle off }}}} $n]
}}
proc pulsa {{row bit t}} {{ keymatrixdown $row $bit; after time $t "keymatrixup $row $bit" }}
proc volcado {{n}} {{
  global out tag
  set f [open "$out/${{tag}}_$n.ram" wb]; puts -nonewline $f [debug read_block memory 0 65536]; close $f
  set f [open "$out/${{tag}}_$n.vram" wb]; puts -nonewline $f [debug read_block VRAM 0 16384]; close $f
  set f [open "$out/${{tag}}_$n.txt" w]; puts $f "pc [format %04X [reg pc]] sp [format %04X [reg sp]] slots [format %02X [debug read ioports 0xA8]] r2 [vdpreg 2]"; close $f
}}
{guion}
after time {fin} {{ exit }}
'''


def run(path, tag, machine='Philips_VG_8020', fin=60, guion='', extra=()):
    tcl = os.path.join(BASE, 'trabajo', f'run_{tag}.tcl')
    open(tcl, 'w').write(TCL.format(out=OUT.replace('\\', '/'), tag=tag, guion=guion, fin=fin))
    ext = path.lower()[-4:]
    if ext == '.rom': media = ['-cart', path]
    elif ext in ('.cas', '.tsx'): media = ['-cassetteplayer', path, '-command', 'set autoruncassettes on']
    else: media = ['-diska', path]
    pr = subprocess.Popen([EXE, '-machine', machine, *media, *extra, '-script', tcl])
    try: pr.wait(timeout=fin * 3 + 120)
    except subprocess.TimeoutExpired:
        pr.kill(); print('openMSX no termino:', tag)
    t = os.path.join(OUT, tag + '.txt')
    return open(t).read() if os.path.exists(t) else ''


if __name__ == '__main__':
    p, tag = sys.argv[1], sys.argv[2]
    mach = sys.argv[3] if len(sys.argv) > 3 else 'Philips_VG_8020'
    fin = float(sys.argv[4]) if len(sys.argv) > 4 else 60
    g = open(sys.argv[5]).read() if len(sys.argv) > 5 else ''
    print(run(p, tag, mach, fin, g))
