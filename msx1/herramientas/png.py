# escribe PNG RGB sin dependencias
import zlib, struct
def png(path, w, h, px):  # px: lista de filas de tuplas rgb
    raw=b''.join(b'\x00'+bytes(c for p in row for c in p) for row in px)
    def ch(t,d): return struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)&0xffffffff)
    open(path,'wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+ch(b'IDAT',zlib.compress(raw,9))+ch(b'IEND',b''))
