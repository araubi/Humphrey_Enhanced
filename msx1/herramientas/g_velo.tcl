# Estudio de velocidad (30-11-2026): duracion de cada vuelta del bucle principal (BUCLE, 7AC9h) en una partida
# al azar con vidas infinitas y la fase forzada. Variables: ::fase (0-39), ::facil (0/1, solo la v1.25),
# ::orig (1 = cinta original: teclas de arranque y hora distintas), ::semilla.
# Sale etiqueta_velo.txt: una linea por vuelta: hora, ms, enemigos, scroll (0/1), moscas (0/1), fase
if {$::orig} {
  set ::t0 300
  after time 280 { pulsa 8 0x01 0.3 }
  after time 285 { pulsa 3 0x01 0.3 }
  after time 290 { pulsa 3 0x01 0.3 }
  after time 295 { pulsa 3 0x04 0.3 }
} else {
  set ::t0 31
  for {set i 4} {$i <= 12} {incr i} { after time [expr {2*$i}] { pulsa 3 0x04 0.3 } }
  after time 28 { keymatrixdown 3 0x04; keymatrixdown 2 0x40; keymatrixdown 5 0x41 }
  after time 29 { keymatrixup 3 0x04; keymatrixup 2 0x40; keymatrixup 5 0x41 }
}
debug set_bp 0x7A2A {} { debug write memory 0x7D9F $::fase; debug write memory 0x6746 $::fase; debug write memory 0x7BDF 1; if {!$::orig} { debug write memory 0xF660 $::facil } }
expr {srand($::semilla)}
set ::vueltas 0; set ::tant 0; set ::dant -1; set ::mos 0; set ::grab 0
proc vuelta {} {
  incr ::vueltas
  debug write memory 0x7BDF 1
  if {$::vueltas % 5 == 0} {
    keymatrixup 8 0xF1
    keymatrixdown 8 [lindex {0x80 0x80 0x81 0x10 0x10 0x11 0x40 0x20 0x41 0x21 0x01 0x80 0x10} [expr {int(rand()*13)}]]
  }
  set t [machine_info time]
  set d [expr {[peek 0x6798] + 256*[peek 0x6799]}]
  if {$::grab && $::tant > 0} {
    set n 0; while {$n < 17 && [peek [expr {0x5829+7*$n}]] != 255} { incr n }
    puts $::fv "[format %.4f $t] [format %.2f [expr {($t-$::tant)*1000}]] $n [expr {$d != $::dant}] [expr {$::mos > 0}] [peek 0x7D9F]"
  }
  set ::tant $t; set ::dant $d; set ::mos 0
}
after time [expr {$::t0 - 1}] { debug set_bp 0x7AC9 {} vuelta; debug set_bp 0x5DF8 {} { incr ::mos } }
after time [expr {$::t0 + 6}] { set ::fv [open "$out/${tag}_velo.txt" w]; set ::grab 1; shot ini }
after time [expr {$::t0 + 66}] { set ::grab 0; close $::fv; shot fin }
