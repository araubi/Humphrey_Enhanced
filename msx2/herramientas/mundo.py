# mundo.py: compone el decorado entero de la fase a partir de los volcados de RAM (lista de casillas E330h tras
# DIBUJA_DECORADO, 6 desplazamientos) -> trabajo/mundo.npy (indices de color 0-15, 168 x ancho) y PNG
import numpy as np
from PIL import Image
PAL=[(0,0,0),(0,0,0),(62,184,73),(116,208,125),(89,85,224),(128,118,241),(185,94,81),(101,219,239),(219,101,89),(255,137,125),(204,195,94),(222,208,135),(58,162,65),(183,102,181),(204,204,204),(255,255,255)]
COLS=150+32
M=np.zeros((168,COLS*8),np.uint8)
for k in range(6):
    d=open('trabajo/capturas/mapa_%d.ram'%k,'rb').read()
    desp=d[0x6798]; x0=desp-desp//4
    for r in range(21):
        for c in range(32):
            a=0xE330+r*0x94+c*4
            col=d[a]; p=d[a+2]|(d[a+3]<<8)
            fg=col>>4; bg=col&15
            for y in range(8):
                b=d[p+y]
                for x in range(8): M[r*8+y,(x0+c)*8+x]= fg if b&(0x80>>x) else bg
    print(k,desp,x0)
np.save('trabajo/mundo.npy',M)
im=Image.new('RGB',(COLS*8,168)); im.putdata([PAL[v] for v in M.flatten()]); im.save('trabajo/mundo.png')
