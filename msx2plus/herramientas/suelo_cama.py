# suelo_cama.py (28-11-2026): mascara del suelo de la ilustracion de referencia (cama_ref.png, 1024x765)
import numpy as np, os
from PIL import Image, ImageDraw
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); GI = os.path.join(R, '..', 'girado')
ref = Image.open(os.path.join(GI, 'gf', 'imagenes', 'pant', 'cama_ref.png')).convert('RGB')
W, H = ref.size
R1 = [(0, 75), (105, 70), (105, 0), (565, 0), (555, 45), (500, 95), (470, 130), (400, 165), (320, 180), (110, 340),
      (60, 390), (35, 430), (40, 530), (90, 610), (300, 765), (0, 765)]
R2 = [(560, 765), (1024, 765), (1024, 670), (990, 640), (990, 580), (880, 560), (860, 540), (850, 440), (800, 450),
      (760, 520), (640, 640)]
m = Image.new('L', (W, H)); d = ImageDraw.Draw(m)
for p in (R1, R2): d.polygon(p, fill=255)
m = np.array(m) > 0
a = np.array(ref).astype(int); r, g, b = a[..., 0], a[..., 1], a[..., 2]
mx = a.max(2); mn = a.min(2)
cosa_cama = (mn > 170) | ((b > r + 50) & (b > g + 30) & (mx > 120)) | ((r > g + 70) & (r > b + 50) & (r > 120)) | ((g > r + 30) & (g > b + 30))
suelo = m & ~cosa_cama
np.save(os.path.join(R, 'trabajo', 'cama', 'suelo_mask.npy'), suelo)
v = a.copy(); v[suelo] = (v[suelo] * 0.4 + np.array([255, 255, 0]) * 0.6).astype(int)
Image.fromarray(v.astype(np.uint8)).resize((768, 574)).save(os.path.join(R, 'trabajo', 'cama', 'mask_ver.png'))

# --- el suelo nuevo a 256x212: baldosa pintada del juego, en la perspectiva del dibujo y con sus luces y sombras
import sys, json
sys.path.insert(0, os.path.join(R, 'herramientas'))
from fases import ram, celdas, color
from bloques import msx1, colorea
PJ = {int(k): tuple(v) for k, v in json.load(open(os.path.join(GI, 'trabajo', 'paleta.json'))).items()}
rgb = lambda c: np.array([v * 255 / 7 for v in c])
d0 = ram(0)
pint = colorea(msx1(d0, celdas(d0, 0x01), color(d0, 0x41)))
# cada color de la baldosa con su rampa de luz (de la sombra a la luz de la luna), en colores del MSX2
RAMPA = {9: [(73, 36, 36), (146, 73, 36), (219, 73, 36), (255, 146, 73)],
         8: [(0, 0, 0), (73, 36, 36), (146, 73, 36), (219, 73, 36)],
         1: [(0, 0, 0), (0, 0, 0), (0, 0, 0), (73, 36, 36)]}
BAYER = np.array([[0, 2], [3, 1]]) / 4 + 0.125
w, h = 256, 212
peq = np.array(ref.resize((w, h), Image.LANCZOS)).astype(float)
ms = np.array(Image.fromarray((suelo * 255).astype(np.uint8)).resize((w, h), Image.BILINEAR)) > 127
from PIL import ImageFilter                                          # tapar agujeros (cierre), sin salir de los poligonos
mp = np.array(Image.fromarray((m * 255).astype(np.uint8)).resize((w, h), Image.BILINEAR)) > 127
ci = Image.fromarray((ms * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MinFilter(9))
ms = ms | ((np.array(ci) > 127) & mp)
A = np.array([520 * w / W, -290 * h / H]); A /= np.linalg.norm(A)      # tablas del suelo junto a la cama
B = np.array([430 * w / W, 320 * h / H]); B /= np.linalg.norm(B)       # borde de los pies de la cama
PASO = 1.15                                                         # pixeles de pantalla por texel
M = np.linalg.inv(np.array([A, B]).T * PASO)
lum = peq @ np.array([0.30, 0.59, 0.11])
ref_l = np.percentile(lum[ms], 95)
out = peq.copy()
for y in range(h):
    for x in range(w):
        if ms[y, x]:
            u, v = M @ np.array([x - 40.0, y - 100.0])
            k = int(pint[int(np.floor(v)) % 24, int(np.floor(u)) % 24])
            f = np.clip(lum[y, x] / ref_l, 0, 1) * 3
            n = min(3, int(f + BAYER[y % 2, x % 2] - 0.5 + 0.5)) if f < 3 else 3
            out[y, x] = RAMPA[k][max(0, n)]
Image.fromarray(out.astype(np.uint8)).save(os.path.join(GI, 'gf', 'imagenes', 'pant', 'cama_256s.png'))
Image.fromarray(out.astype(np.uint8)).resize((w * 3, h * 3), Image.NEAREST).save(os.path.join(R, 'trabajo', 'cama', 'suelo3.png'))
