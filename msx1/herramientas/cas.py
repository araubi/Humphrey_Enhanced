# Lista los bloques de un .cas (cabecera 1F A6 DE BA CC 13 7D 74). Codigo propio, 5-11-2026.
import sys, hashlib
H = bytes.fromhex('1fa6debacc137d74')
def bloques(d):
    pos=[i for i in range(0,len(d),8) if d[i:i+8]==H]
    return [d[a+8:(pos[k+1] if k+1<len(pos) else len(d))] for k,a in enumerate(pos)]
if __name__=='__main__':
    for p in sys.argv[1:]:
        d=open(p,'rb').read(); print(p.split('\\')[-1], hashlib.sha1(d).hexdigest()[:8])
        for i,b in enumerate(bloques(d)):
            t=''
            if len(b)==16 and b[:10] in (b'\xd3'*10,b'\xd0'*10,b'\xea'*10): t={0xd3:'BASIC',0xd0:'BIN',0xea:'ASCII'}[b[0]]+' '+b[10:16].decode('latin1')
            elif len(b)>=6: t='ini %04X fin %04X exe %04X'%(int.from_bytes(b[0:2],'little'),int.from_bytes(b[2:4],'little'),int.from_bytes(b[4:6],'little'))
            print('  %2d %6d %s  %s'%(i,len(b),hashlib.sha1(b).hexdigest()[:8],t))
