# Desenha o ícone: a Candeia acesa na névoa. Uso: python3 android/icone.py
from PIL import Image, ImageDraw, ImageFilter
import os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'res'); S = 1024
def fundo():
    im = Image.new('RGB', (S, S)); d = ImageDraw.Draw(im)
    for y in range(S):
        k = y / S; d.line([(0, y), (S, y)], fill=tuple(int(a + (b - a) * k) for a, b in zip((38, 74, 84), (132, 178, 176))))
    for pts, c in [([(0, 640), (170, 560), (170, 470), (330, 470), (330, 610), (470, 610), (470, 1024), (0, 1024)], (92, 138, 140)), ([(1024, 580), (880, 580), (880, 440), (720, 440), (720, 640), (600, 640), (600, 1024), (1024, 1024)], (82, 128, 132)), ([(0, 800), (1024, 740), (1024, 1024), (0, 1024)], (88, 120, 78))]: d.polygon(pts, fill=c)
    g = Image.new('RGB', (S, S)); ImageDraw.Draw(g).ellipse([212, 180, 812, 780], fill=(255, 170, 60)); g = g.filter(ImageFilter.GaussianBlur(120))
    return Image.blend(im, Image.eval(Image.merge('RGB', [Image.eval(c, lambda v: v) for c in g.split()]), lambda v: v), .0) if False else Image.composite(Image.new('RGB', (S, S), (255, 190, 96)), im, g.convert('L').point(lambda v: int(v * .62)))
def frente():
    im = Image.new('RGBA', (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(im); P = lambda pts, c: d.polygon([(512 + x, 512 + y) for x, y in pts], fill=c)
    P([(-40, -300), (40, -300), (40, -240), (-40, -240)], '#1b2e33'); P([(-110, -250), (110, -250), (210, -160), (-210, -160)], '#2f4a50'); P([(0, -250), (110, -250), (210, -160), (0, -160)], '#22373c'); P([(-236, -166), (236, -166), (236, -112), (-236, -112)], '#1b2e33')
    P([(0, -100), (70, -10), (120, 70), (90, 150), (-90, 150), (-120, 70), (-70, 0), (-40, 40)], '#ff8a2c'); P([(0, -100), (70, -10), (120, 70), (90, 150), (0, 150)], '#f06a1c'); P([(0, -10), (54, 70), (40, 150), (-40, 150), (-60, 80)], '#ffd45e'); P([(0, 50), (26, 100), (18, 150), (-18, 150), (-28, 104)], '#fff6d8')
    for s in (-1, 1): P([(s * 176, -112), (s * 212, -112), (s * 212, 160), (s * 176, 160)], '#22373c')
    P([(-236, 150), (236, 150), (236, 206), (-236, 206)], '#1b2e33'); P([(-180, 206), (180, 206), (130, 262), (-130, 262)], '#2f4a50'); P([(0, 206), (180, 206), (130, 262), (0, 262)], '#22373c'); return im
B, F = fundo(), frente()
for n, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
    p = os.path.join(R, 'mipmap-' + n); os.makedirs(p, exist_ok=True); a = px * 108 // 48
    B.resize((a, a), Image.LANCZOS).save(os.path.join(p, 'ic_fundo.png')); F.resize((a, a), Image.LANCZOS).save(os.path.join(p, 'ic_frente.png'))
    c = B.convert('RGBA'); c.alpha_composite(F); c = c.crop((150, 150, 874, 874)).resize((px * 4, px * 4), Image.LANCZOS); m = Image.new('L', c.size, 0); q = px * 4; k = q // 9
    ImageDraw.Draw(m).polygon([(k, 0), (q - k, 0), (q, k), (q, q - k), (q - k, q), (k, q), (0, q - k), (0, k)], fill=255); c.putalpha(m); c.resize((px, px), Image.LANCZOS).save(os.path.join(p, 'ic_launcher.png'))
