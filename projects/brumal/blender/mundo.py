# Mundo: árvores de copa iluminada, pedras, ervas, ruínas e o cavalo.
import numpy as np, math, zlib
from escultor import *
from familias import esc, seg, pelo, tubo, dorso, olhos, cogu
FOLHA = 14
def novo(id, ossos=None, res=70): s = Bicho({'o': {}, 'ossos': ossos or [('w', None, (0, 0, 0))]}, id); s.res = res; return s
def copa(s, c, r, n, tam, crs, esp=0.85, baixo=.35, achat=1., luz=1.):
    """folhagem: cartões com folhas recortadas; a normal aponta para fora da copa e deixa a luz macia"""
    R = s.R; c = V(*c); r = V(*r)
    for i in range(n):
        d = R.normal(size=3); d /= np.linalg.norm(d); d[1] = abs(d[1]) * (1 if R.rand() > baixo else -.5); k = R.rand() ** .4; p = c + d * r * k; a = R.normal(size=3); a = a - d * (a @ d) * esp; a /= np.linalg.norm(a) + 1e-6; b = np.cross(d, a); b = b / (np.linalg.norm(b) + 1e-6); b = b + d * R.normal() * .35; t = tam * (.75 + .5 * R.rand()); h = (p[1] - c[1]) / r[1]; cr = crs[R.randint(len(crs))] * (.42 + .5 * np.clip(h * .6 + .5, 0, 1) + .25 * k * R.rand()) * luz
        q = [p - a * t - b * t * achat, p + a * t - b * t * achat, p + a * t + b * t * achat, p - a * t + b * t * achat]; s.folhas.append((q, d * .75 + V(0, .35, 0), np.clip([cr * .8, cr * .8, cr * 1.15, cr * 1.15], 0, 1)))
def galho(s, a, b, ra, rb, cr, n=6, m=MADEIRA): s._tubo(V(*a), V(*b), ra, rb, 'w', cr, m, n)
def tronco(s, pts, rs, cr, n=8, m=MADEIRA, rug=.12):
    R = s.R; vs, cs = [], []; F = 0
    for i, (p, r) in enumerate(zip(pts, rs)):
        p = V(*p); a, b = V(*pts[max(0, i - 1)]), V(*pts[min(len(pts) - 1, i + 1)]); E = eixo(a, b)[0]
        for j in range(n): u = j / n * 6.283; k = r * (1 + rug * math.sin(u * 3 + i * .7) + rug * .6 * R.normal()); vs.append(p + (E[0] * math.cos(u) + E[1] * math.sin(u)) * k); cs.append(cr * (.55 + .35 * min(1, i / 2) + .3 * (math.sin(u * 3 + i * .7) > 0)))
    s.malha(vs, [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(len(pts) - 1) for j in range(n)], 'w', np.array(cs, np.float32), m)
def raiz(s, n, L, r, cr, y=.55):
    for i in range(n): u = i / n * 6.283 + s.R.rand() * .5; d = V(math.cos(u), 0, math.sin(u)); s.garra(d * r * .3 + V(0, y, 0), d * L + V(0, -.12, 0), r * .55, 'w', cr * .7, MADEIRA, V(0, -y * .3, 0), 5, 3)
C_ = lambda *h: [cor(x) for x in h]
def arvore(tipo, lo=0):
    s = novo('arv' + tipo); s.folhas = []; R = s.R; n = 5 if lo else 8; q = .3 if lo else 1
    if tipo in ('verde', 'ambar'):
        am = tipo == 'ambar'; tc = cor('#4a3828', .8); H = 3.6 if not am else 4.2; cr = C_('#c8a02c', '#d8b23c', '#b88a24', '#e0bc50') if am else C_('#7a8a2c', '#8a9834', '#9a9a38', '#6a7a28', '#b0a03a'); P = [(0, -.2, 0), (.04, .5, .02), (-.08, 1.5, .06), (.1, 2.5, -.05), (.02, H, .05)]; tronco(s, P, [.46, .3, .24, .19, .11], tc, n); (raiz(s, 5, .95, .34, tc) if not lo else 0); br = []
        for i in range(6 if not lo else 3): u = i * 2.4 + .4; a = V(*P[2]) + (V(*P[4]) - V(*P[2])) * (.12 + .15 * (i % 6)); b = a + V(math.cos(u) * (1.35 - .1 * i), .75 + .12 * i, math.sin(u) * (1.35 - .1 * i)); galho(s, a, b, .11, .05, tc, 5 if not lo else 4); br.append(b); (galho(s, b, b + V(math.cos(u + .6) * .7, .5, math.sin(u + .6) * .7), .05, .02, tc, 4) if not lo else 0)
        k = 1 if not lo else 1.75; luz = 1.25 if am else 1.05; copa(s, (0, H + .85, 0), (1.75, 1.3, 1.75), int(34 * q), .62 * k, cr, luz=luz); [copa(s, b + V(0, .45, 0), (1.0, .68, 1.0), int(9 * q) + lo, .5 * k, cr, luz=luz) for b in br]
    if tipo == 'pinho':
        tc = cor('#3a2c22', .8); tronco(s, [(0, -.2, 0), (.02, 1.2, 0), (0, 3.4, .03), (0, 6.6, 0)], [.34, .24, .16, .03], tc, n); cr = C_('#2f4438', '#34503f', '#2a3a34', '#3f5a48'); R = s.R
        for i in range(8 if not lo else 5):
            t = i / (8 if not lo else 5); y = 1.5 + t * 4.7; r = 1.75 * (1 - t) ** .8 + .22; m = max(5, int((11 - i) * (1 if not lo else .55)))
            for j in range(m): u = j / m * 6.283 + i; d = V(math.cos(u), 0, math.sin(u)); a = V(0, y, 0); b = a + d * r + V(0, -.38 * r * .5 - .1, 0); w = r * .42 * (1 if not lo else 1.7); sd = V(-d[2], 0, d[0]) * w; ne = R.rand() < .55; c0 = cr[R.randint(4)]; c1 = cor('#c8d4d8') if ne else c0 * 1.3; s.folhas.append(([b - sd * 1.0, b + sd * 1.0, a + sd * .5 + V(0, .16, 0), a - sd * .5 + V(0, .16, 0)][::-1], d * .5 + V(0, .8, 0), np.array([c0 * .6, c0 * .6, c1, c1], np.float32)))
    if tipo == 'mangue':
        tc = cor('#33302a', .8); P = [(0, .3, 0), (.15, 1.2, .1), (-.2, 2.2, -.05), (.25, 3.3, .1), (.5, 4.1, .0)]; tronco(s, P, [.34, .27, .21, .15, .07], tc, n, rug=.2); [s.garra((0, .75, 0), (math.cos(u) * 1.15, -.2, math.sin(u) * 1.15), .13, 'w', tc, MADEIRA, V(0, .25, 0), 5, 4) for u in np.arange(7 if not lo else 4) * (.9 if not lo else 1.57)]; cr = C_('#4a5a34', '#55643a', '#3e4c30'); B = []
        for i in range(5 if not lo else 3): u = i * 1.4; a = seg(P[2], P[4], i / 5); b = a + V(math.cos(u) * 1.5, .5, math.sin(u) * 1.5); galho(s, a, b, .1, .04, tc, 5); B.append(b)
        [copa(s, b + V(0, .15, 0), (1.1, .4, 1.1), int(11 * q) + lo, .58 * (1 if not lo else 1.6), cr, luz=.95) for b in B + [V(.5, 4.2, 0)]]
        if not lo: [s.folhas.append(([b + V(x, -.95 - .4 * R.rand(), z), b + V(x + .34, -.95, z + .1), b + V(x + .3, .1, z + .1), b + V(x, .1, z)], V(.3, .4, .4), np.array([cor('#5a6640') * k for k in (.5, .5, 1, 1)], np.float32))) for b in B for x, z in ((-.5, .2), (.2, -.4), (.4, .4))]
    if tipo == 'palmeira':
        tc = cor('#6a5238', .85); P = [(0, -.1, 0), (.08, 1.1, 0), (.24, 2.4, 0), (.46, 3.7, 0), (.7, 4.8, 0)]; tronco(s, P, [.3, .2, .17, .16, .15], tc, n, rug=.05); [s._tubo(seg(P[i], P[i + 1], t), seg(P[i], P[i + 1], t) + V(.01, .07, 0), .215 - .01 * i, .18, 'w', esc(tc, .75), MADEIRA, 7) for i in range(4) for t in ((.2, .7) if not lo else ())]; cr = C_('#6a7a30', '#7a8a38', '#8a8a3a')
        for i in range(12 if not lo else 6): u = i * 2.4; d = V(math.cos(u), 0, math.sin(u)); c = V(.7, 4.85, 0); up = .55 - .5 * (i % 3) / 2; a = c; [s.folhas.append(([p0 - sd, p0 + sd, p1 + sd * .8, p1 - sd * .8], V(d[0] * .3, 1, d[2] * .3), np.array([cr[i % 3] * k for k in (.7, .7, 1.1, 1.1)], np.float32))) for sd in (V(-d[2], 0, d[0]) * (.42 if not lo else .6),) for j in range(3 if not lo else 2) for p0, p1 in ((c + d * (j * .85) + V(0, up * j * .8 - .24 * j * j, 0), c + d * ((j + 1) * .85) + V(0, up * (j + 1) * .8 - .24 * (j + 1) ** 2, 0)),)]
        [s.bola((.7 + math.cos(u) * .2, 4.68, math.sin(u) * .2), .14, 'w', cor('#4a3420'), MADEIRA, 7, 5) for u in (0, 2.1, 4.2)] if not lo else 0
    if tipo == 'cactao':
        c = cor('#5a7a40', .85); s.res = 80 if not lo else 40; s.tris = 900 if not lo else 220; s.k = .06; s.cone((0, 0, 0), (0, 3.5, 0), .38, .32, 'w', c, PELE); s.elip((0, 3.55, 0), (.32, .25, .32), 'w', c, PELE); [(s.fio([V(sg * .3, y, 0), V(sg * .85, y + .1, 0), V(sg * .95, y + L, 0)], [.2, .22, .19], 'w', c, PELE)) for sg, y, L in ((1, 1.7, 1.4), (-1, 1.2, 1.15))]; s.desl = lambda p: np.cos(np.arctan2(p[..., 0] - np.round(p[..., 0] / .95) * .95, p[..., 2]) * 10) * .03 - .01; [s.pena((math.cos(u) * .12, 3.75, math.sin(u) * .12), V(math.cos(u) * .2, .16, math.sin(u) * .2), .08, 'w', cor('#c86a90'), PELO) for u in np.arange(7) * .9]
        if not lo: [s.garra(p, p + d * .13, .012, 'w', cor('#d8d0a8'), OSSO, n=3, seg=1) for u in np.arange(10) * .628 for y in np.arange(.4, 3.5, .5) for d in (V(math.sin(u), .1, math.cos(u)),) for p in (V(0, y, 0) + d * .37,)]
    if tipo == 'cogumelao':
        tc = cor('#b8ac90', .8); tronco(s, [(0, -.1, 0), (.05, 1.4, .05), (-.05, 3.2, 0), (0, 4.9, 0)], [.6, .4, .34, .42], tc, n + 2, LIMO, .06); from gente import torno
        torno(s, (0, 4.6, 0), [(.01, 1.25), (.7, 1.12), (1.4, .72), (1.95, .1), (2.0, -.08), (1.85, -.12)], 'w', cor('#3f7a68'), LIMO, 18 if not lo else 9, dob=.04, nd=5); torno(s, (0, 4.6, 0), [(1.88, -.1), (1.1, .12), (.42, .15)], 'w', cor('#8fd8b0', 1.0), LUZ if not lo else LIMO, 24 if not lo else 9, dob=.03, nd=12); [s.bola((math.cos(u) * r, 4.65 + .95 * (1 - (r / 1.95) ** 2) + .15, math.sin(u) * r), .16, 'w', cor('#d8ffe8', 1.2), LUZ, 7, 3, (1, .35, 1)) for u, r in zip(np.arange(9) * 1.1, [.5, 1.0, 1.4, .8, 1.2, 1.5, .6, 1.1, 1.45])] if not lo else 0; cogu(s, V(.45, 1.0, .25), V(.8, .5, .3), .42, 'w', cor('#4f8a70')) if not lo else 0
    if tipo == 'cristalao': [s.garra((math.cos(u) * r * .4, -.2, math.sin(u) * r * .4), (math.cos(u) * r * 1.6, L, math.sin(u) * r * 1.6), w, 'w', cor(['#5f98d8', '#8fc8f0', '#4a78b8'][i % 3], .9), CRISTAL, n=6, seg=2) for i, (u, r, L, w) in enumerate([(0, 0, 4.6, .55), (.5, .8, 3.1, .36), (1.7, .7, 3.6, .38), (2.9, .9, 2.4, .32), (4., .75, 3.2, .36), (5.2, .85, 2.7, .33), (.0, 1.3, 1.4, .24), (2.3, 1.3, 1.6, .24)][:8 if not lo else 5])]
    if tipo == 'seco':
        tc = cor('#3a3230', .85); P = [(0, -.2, 0), (.1, .8, .03), (-.1, 1.9, 0), (.16, 3.0, .1), (.05, 4.0, .15)]; tronco(s, P, [.38, .25, .2, .13, .04], tc, n, rug=.18); raiz(s, 5 if not lo else 0, .8, .28, tc)
        def g(a, d, L, r, k): b = a + d * L; galho(s, a, b, r, r * .5, tc, 5 if not lo else 3); [g(b, (d * .7 + V(s.R.normal() * .7, .35 + .3 * s.R.rand(), s.R.normal() * .7)), L * .62, r * .5, k - 1) for _ in range(2)] if k > 0 else 0
        for i in range(6): u = i * 2.4; g(seg(P[1 + i // 2], P[2 + i // 2], .5), V(math.cos(u) * .85, .55, math.sin(u) * .85), 1.0, .09, 2 if not lo else 0)
    if tipo == 'toco': tronco(s, [(0, -.1, 0), (0, .3, 0), (.02, .62, 0)], [.42, .32, .3], cor('#4a3828', .8), 10); raiz(s, 5, .8, .3, cor('#4a3828', .8), .35); vs = [V(0, .6, 0)] + [V(math.cos(u) * .3, .62, math.sin(u) * .3) for u in np.arange(10) * .6283]; s.malha(vs, [(0, 1 + (i + 1) % 10, 1 + i) for i in range(10)], 'w', cor('#a88458', .8), MADEIRA, True, V(0, 1, 0)); [s.garra((math.cos(u) * .27, .58, math.sin(u) * .27), (math.cos(u) * .3, .75 + .12 * R.rand(), math.sin(u) * .3), .06, 'w', cor('#8a6844', .8), MADEIRA, n=4, seg=1) for u in (.4, 1.2, 1.9)]
    return fecha(s)
def fecha(s, R=1.2):
    for q, n, c in getattr(s, 'folhas', []): s.malha(q, [(0, 1, 2, 3)], 'w', np.array(c, np.float32), FOLHA, True, V(*n))
    m = s.pronto(False); a = oclusao(m['p'], m['n'], m['f'], 1, n=10, R=R); f = m['m'] == FOLHA; m['c'] = np.clip(m['c'] * np.where(m['m'] == LUZ, 1, np.where(f, .55 + .45 * a, np.maximum(a, .3)))[:, None], 0, 1); return m
def pedra(tipo, lo=0):
    s = novo('ped' + tipo, res=52 if not lo else 30); R = s.R; s.tris = 420 if not lo else 120; s.k = .12; a = {'pedra': '#6f7476', 'cobre': '#6a5e52', 'ferro': '#54585a', 'cristal': '#4a545a'}[tipo]; a = cor(a, .8); s.elip((0, .3, 0), (.85, .62, .72), 'w', a, PEDRA); s.elip((.45, .22, .35), (.55, .5, .5), 'w', a, PEDRA); s.elip((-.5, .2, -.25), (.52, .48, .55), 'w', a, PEDRA); s.elip((.1, .75, -.1), (.45, .4, .4), 'w', a, PEDRA); n0 = s.semente; s.desl = lambda p: (voronoi(p * 1.9, n0)[2] - .5) * .3 - np.clip(.05 - (lambda t: t[1] - t[0])(voronoi(p * 1.9, n0)) * .3, 0, .05) + (fbm(p * 7, n0) - .5) * .06; s.pinta = lambda P, N, C, M: np.where((M == PEDRA)[:, None], C * (.5 + .9 * fbm(P * 3, n0)[:, None]) * np.where((N[:, 1:2] > .55) & (fbm(P * 2.3, n0 + 2)[:, None] > .5), V(.75, .95, .5), 1), C)
    if tipo in ('cobre', 'ferro'):
        c = cor('#d4804a', 1.1) if tipo == 'cobre' else cor('#c8d0d4', .9)
        for i in range(12 if not lo else 6): u = i * 2.4; v = .2 + R.rand() * 1.0; d = V(math.cos(u) * math.sin(v), math.cos(v), math.sin(u) * math.sin(v)); p = V(0, .3, 0) + d * V(.95, .8, .85); s.garra(p - d * .12, p + d * (.1 + .12 * R.rand()), .11 + .05 * R.rand(), 'w', c * (.7 + .6 * R.rand()), METAL, n=5, seg=2)
    if tipo == 'cristal': [s.garra((x * .6, .2, z * .6), (x * 1.5, L, z * 1.5), w, 'w', cor('#68d3d8', b), CRISTAL if i % 3 else LUZ, n=6, seg=2) for i, (x, z, L, w, b) in enumerate([(0, 0, 2.1, .2, .9), (.4, .2, 1.6, .16, 1.1), (-.42, .1, 1.7, .17, .8), (.1, -.42, 1.5, .15, 1.), (-.12, .45, 1.2, .14, 1.1), (.5, -.3, 1., .12, .9), (-.45, -.35, 1.1, .13, .8)])]
    return fecha(s, .6)
def erva(tipo, lo=0):
    s = novo('erv' + tipo); R = s.R
    if tipo == 'cogumelo': [(s.garra((x, -.04, z), (x * 1.1, .42 * k, z * 1.1), .075 * k, 'w', cor('#c8bca0'), LIMO, n=6, seg=2), s.bola((x * 1.08, .4 * k, z * 1.08), .26 * k, 'w', cor('#8a3422'), LIMO, 10, 5, (1, .62, 1)), [s.bola((x * 1.08 + math.cos(u) * .17 * k, .5 * k, z * 1.08 + math.sin(u) * .17 * k), .035 * k, 'w', cor('#e8dcc0'), LIMO, 5, 3) for u in np.arange(5) * 1.25]) for x, z, k in ((0, 0, 1), (.3, .17, .68), (-.24, .24, .55), (.05, -.3, .45))]
    else:
        for x, z, k in ((0, 0, 1), (.26, -.12, .8), (-.22, .2, .78), (-.12, -.24, .6)):
            s.garra((x, -.03, z), (x * 1.3, .66 * k, z * 1.3), .022, 'w', cor('#4a5a2a'), PELO, V(.04, 0, .03), 4, 3); [s.pena((x * 1.12, .22 * k + .1 * i * k, z * 1.12), V(math.cos(u) * .2, .1, math.sin(u) * .2) * k, .05 * k, 'w', cor('#55682e'), PELO) for i, u in enumerate((0, 2.2, 4.3))]; [s.pena((x * 1.3, .64 * k, z * 1.3), V(math.cos(u) * .15, .1, math.sin(u) * .15) * k, .065 * k, 'w', cor('#c02a26', .8 + .4 * R.rand()), PELO) for u in np.arange(6) * 1.047]; s.bola((x * 1.3, .68 * k, z * 1.3), .045 * k, 'w', cor('#ffc050', 1.3), LUZ, 6, 4)
    return fecha(s, .4)
def ruina(tipo, lo=0):
    s = novo('rui' + tipo); R = s.R; c = cor('#6e6a60', .75); mg = cor('#5a6a34', .8)
    def bl(x, y, z, sx, sy, sz, ry=0, rz=0, k=1): cy, sy_ = math.cos(ry), math.sin(ry); cz, sz_ = math.cos(rz), math.sin(rz); A = np.array([[cy, 0, sy_], [0, 1, 0], [-sy_, 0, cy]]) @ np.array([[cz, -sz_, 0], [sz_, cz, 0], [0, 0, 1]]); M = np.eye(4, dtype=np.float32); M[:3, :3] = A; M[:3, 3] = (x, y, z); s.bloco(M, (sx / 2, sy / 2, sz / 2), 'w', c * (.6 + .65 * R.rand()) * k, PEDRA, .1)
    def musgo(x, y, z, n, r): [s.pena((x + R.normal() * r, y, z + R.normal() * r), V(R.normal() * .12, .08 - .25 * (R.rand() < .5), R.normal() * .12), .07, 'w', mg * (.5 + R.rand()), PELO) for _ in range(n if not lo else n // 4)]
    if tipo == 'arco': # arco gótico quebrado
        for sg, H in ((-1, 5), (1, 5)):
            for i in range(H): bl(sg * 1.9 + R.normal() * .02, .45 + i * .9, 0, 1.0 + .25 * (i == 0), .88, 1.0 + .25 * (i == 0), R.normal() * .05)
            bl(sg * 1.9, 4.75, 0, 1.25, .28, 1.25)
        for i in range(7):
            t = i / 6
            for sg in (-1, 1):
                if sg > 0 and i > 3: continue
                a = t * 1.05; x = sg * (1.9 - (1 - math.cos(a)) * 3.6); y = 4.9 + math.sin(a) * 3.2; bl(x, y, 0, .75, .72, .8, 0, sg * a * .9)
        bl(2.7, .35, 1.6, .9, .7, .8, .6, .3); bl(1.2, .3, -1.7, .8, .6, .9, 1.2, .2); bl(.4, .25, 1.3, .7, .5, .6, 2.1); musgo(-1.9, 4.95, 0, 22, .35); musgo(1.9, 4.95, 0, 22, .35); musgo(-1.1, 7.4, 0, 14, .4)
    if tipo == 'coluna':
        n = 10
        for i in range(5): r = .52 - .02 * i; y0 = .5 + i * .85; vs = [V(math.cos(j / n * 6.283) * r * k + .02 * math.sin(i * 4), y, math.sin(j / n * 6.283) * r * k) for y, k in ((y0, .95), (y0 + .05, 1), (y0 + .8, 1), (y0 + .84, .95)) for j in range(n)]; vs = [v + V(0, .25 * R.rand() if i == 4 and q >= 20 else 0, 0) for q, v in enumerate(vs)]; s.malha(vs, [(k * n + j, k * n + (j + 1) % n, (k + 1) * n + (j + 1) % n, (k + 1) * n + j) for k in range(3) for j in range(n)] + [tuple(range(3 * n, 4 * n))], 'w', c * (.65 + .5 * R.rand()), PEDRA)
        bl(0, .2, 0, 1.5, .55, 1.5); musgo(0, .5, 0, 16, .5); musgo(0, 4.8, 0, 14, .25)
    if tipo == 'muro':
        for j in range(5):
            for i in range(6 - (j > 1) * (j - 1)): bl(-2.6 + i * 1.02 + .5 * (j % 2) * (j < 4), .36 + j * .68, 0, 1.0, .66, .85, R.normal() * .03)
        bl(2.4, .3, 1.1, .9, .6, .7, .8); bl(3.2, .28, .3, .8, .55, .8, .3, .4); [musgo(-2.6 + i * 1., 3.6 - .68 * max(0, i - 1), 0, 9, .3) for i in range(5)]
    if tipo == 'torre':
        n = 14
        for j in range(9):
            for i in range(n):
                if j > 4 and (i * 7 + j * 3) % 11 < (j - 4) * 2.2: continue
                if j < 3 and i in (0, 13): continue
                u = i / n * 6.283 + .22 * (j % 2); bl(math.sin(u) * 3, .5 + j * .98, math.cos(u) * 3, 1.36, .95, .8, u)
        [musgo(math.sin(u) * 3, 5.2 + R.rand() * 3, math.cos(u) * 3, 10, .3) for u in np.arange(8) * .78]; [bl(math.sin(u) * 4.6, .3, math.cos(u) * 4.6, .9, .7, .8, u, .3) for u in (1.2, 2.6, 4.4)]
    return fecha(s, 1.0)
# ---------------------------------------------------------------- cavalo
CV = [('ro', None, (0, 0, 0)), ('bo', 'ro', (0, 1.28, 0)), ('ga', 'bo', (0, 1.3, -.45)), ('ne', 'bo', (0, 1.42, .55)), ('nb', 'ne', (0, 1.78, .84)), ('he', 'nb', (0, 2.06, 1.02)), ('ja', 'he', (0, 1.98, 1.12)), ('ta', 'ga', (0, 1.45, -.82)), ('tb', 'ta', (0, 1.12, -1.02))] + [x for sg, a in ((-1, 'R'), (1, 'L')) for x in (('f' + a, 'bo', (sg * .19, 1.12, .5)), ('g' + a, 'f' + a, (sg * .19, .7, .5)), ('h' + a, 'g' + a, (sg * .19, .3, .48)), ('t' + a, 'ga', (sg * .2, 1.18, -.55)), ('u' + a, 't' + a, (sg * .2, .76, -.5)), ('v' + a, 'u' + a, (sg * .2, .4, -.68)))]
def cavalo(id, a='#7a563a', b='#4a3424', c='#8f6c4c', cr='#14100e'):
    s = novo(id, CV, 120); a, b, c, cr = cor(a, .85), cor(b, .85), cor(c, .85), cor(cr); s.k = .13; s.tris = 3000; M = PELO; R = s.R
    s.elip((0, 1.3, .28), (.29, .36, .42), 'bo', a, M); s.elip((0, 1.26, -.1), (.29, .33, .45), 'bo', a, M); s.elip((0, 1.34, -.55), (.28, .33, .36), 'ga', a, M); s.elip((0, 1.12, .05), (.24, .24, .5), 'bo', c, M); s.elip((0, 1.3, .62), (.2, .28, .16), 'bo', a, M); s.elip((0, 1.55, .32), (.12, .14, .26), 'bo', a, M)
    s.cone((0, 1.42, .56), (0, 1.86, .86), .22, .135, 'ne', a, M); s.cone((0, 1.6, .55), (0, 2.0, .86), .12, .09, 'ne', a, M); s.cone((0, 1.84, .86), (0, 2.08, 1.0), .135, .12, 'nb', a, M, .08); s.elip((0, 2.08, 1.06), (.105, .13, .14), 'he', a, M, .06); s.cone((0, 2.06, 1.1), (0, 1.8, 1.4), .1, .066, 'he', a, M, .06); s.elip((0, 1.77, 1.43), (.07, .07, .08), 'he', b, M, .05); s.cone((0, 1.98, 1.1), (0, 1.74, 1.33), .075, .045, 'ja', a, M, .04); s.cava((0, 1.755, 1.42), (.09, .008, .1), .012); [s.cava((sg * .045, 1.8, 1.48), (.018, .024, .025), .015) for sg in (-1, 1)]
    olhos(s, (0, 2.08, 1.13), .092, .024, 'he', '#180e08', LIMO, h=.9); [s.garra((sg * .06, 2.17, .99), (sg * .085, 2.36, 1.0), .04, 'he', a, M, V(0, 0, .02), 5, 4) for sg in (-1, 1)]
    for sg, k in ((-1, 'R'), (1, 'L')):
        x = sg * .19; s.elip((x * .9, 1.18, .48), (.11, .26, .19), 'f' + k, a, M); s.cone((x, 1.05, .5), (x, .72, .5), .1, .065, 'f' + k, a, M, .06); s.elip((x, .69, .5), (.062, .07, .065), 'g' + k, a, M, .04); s.cone((x, .68, .5), (x, .34, .48), .055, .04, 'g' + k, b, M, .04); s.elip((x, .3, .48), (.05, .05, .052), 'h' + k, b, M, .03); s.cone((x, .29, .48), (x, .12, .53), .04, .045, 'h' + k, b, M, .03)
        x = sg * .2; s.elip((x * .85, 1.16, -.54), (.13, .3, .26), 't' + k, a, M); s.cone((x, 1.02, -.52), (x, .78, -.5), .13, .08, 't' + k, a, M, .08); s.cone((x, .78, -.5), (x, .44, -.68), .075, .052, 'u' + k, a, M, .05); s.elip((x, .42, -.69), (.05, .065, .06), 'v' + k, b, M, .03); s.cone((x, .4, -.68), (x, .24, -.64), .045, .04, 'v' + k, b, M, .03); s.cone((x, .24, -.64), (x, .1, -.58), .045, .045, 'v' + k, b, M, .03)
        for x2, z, o in ((sg * .19, .55, 'h' + k), (sg * .2, -.56, 'v' + k)): vs = [V(x2 + math.cos(j / 8 * 6.283) * r, y, z + dz + math.sin(j / 8 * 6.283) * r * 1.15) for r, y, dz in ((.052, .13, 0), (.072, .0, .02)) for j in range(8)]; s.malha(vs, [(j, (j + 1) % 8, 8 + (j + 1) % 8, 8 + j) for j in range(8)] + [tuple(range(8, 16))], o, cor('#14100c'), OSSO); [s.pena((x2 + math.cos(u) * .045, .2, z - .04 + math.sin(u) * .045), V(math.cos(u) * .03, -.12, math.sin(u) * .03 - .02), .03, o, cr * 1.5, PELO) for u in np.arange(6) * 1.047]
    for i in range(44): t = i / 43; p = seg((0, 1.62, .42), (0, 2.19, .96), t); s.garra(p + V(0, .02, -.02), p + V((.16 + .06 * R.rand()) * (1 if i % 5 else -1), -.26 - .1 * R.rand(), -.1), .035, 'ne' if t < .55 else 'nb' if t < .85 else 'he', cr * (1 + 2.2 * R.rand()), PELO, V(.05, .08, 0), 4, 3)
    [s.garra((0, 2.2, 1.0), (R.normal() * .04, 2.02 - .06 * R.rand(), 1.2), .025, 'he', cr * 1.8, PELO, V(0, .05, .03), 4, 3) for _ in range(5)]; [s.garra((R.normal() * .02, 1.46, -.84), (R.normal() * .07, 1.0 + R.normal() * .05, -1.06), .055, 'ta', cr * (1 + 1.6 * R.rand()), PELO, V(0, .1, -.1), 5, 4) for _ in range(7)]; [s.garra((R.normal() * .03, 1.14, -1.02), (R.normal() * .09, .52 + .1 * R.rand(), -1.04 + R.normal() * .05), .055, 'tb', cr * (1 + 1.6 * R.rand()), PELO, V(0, 0, -.05), 5, 4) for _ in range(10)]
    # arreio
    from gente import torno; cc = cor('#3a2214', .9); s.elip((0, 1.64, .0), (.2, .03, .3), 'bo', cc, COURO, .02); s.garra((0, 1.62, .22), (0, 1.76, .24), .06, 'bo', cc, COURO, n=6, seg=2); vs = []; N = 10
    for j in range(5):
        for i in range(N): u = -1.5 + i / (N - 1) * 3.0; r = .345 if j in (0, 4) else .355; vs.append(V(math.sin(u) * r * .97, 1.29 + math.cos(u) * r * 1.02, -.34 + j * .17))
    s.malha(vs, [(j * N + i, j * N + i + 1, (j + 1) * N + i + 1, (j + 1) * N + i) for j in range(4) for i in range(N - 1)], 'bo', cor('#6a1f1c', .9), PANO); [s._tubo(V(math.sin(u) * .315, 1.28 + math.cos(u) * .345, .1), V(math.sin(u + .52) * .315, 1.28 + math.cos(u + .52) * .345, .1), .022, .022, 'bo', cc, COURO, 4) for u in np.arange(12) * .5236]
    for sg in (-1, 1): s._tubo(V(sg * .33, 1.4, .06), V(sg * .36, .98, .08), .012, .012, 'bo', cc, COURO, 4); torno(s, (sg * .365, .93, .08), [(.045, -.01), (.055, 0), (.045, .01)], 'bo', cor('#8a8c90'), METAL, 8); s._tubo(V(sg * .1, 2.12, 1.08), V(sg * .085, 1.84, 1.38), .011, .011, 'he', cc, COURO, 4); s._tubo(V(sg * .085, 1.84, 1.38), V(0, 1.9, 1.41), .011, .011, 'he', cc, COURO, 4); s.fio([V(sg * .085, 1.82, 1.36), V(sg * .2, 1.62, .9), V(sg * .1, 1.72, .32)], [.009] * 3, 'ne', cc, COURO)
    n0 = s.semente; s.desl = lambda p: (fbm(p * V(5, 5, 8), n0) - .5) * .02; s.pinta = lambda P, N, C, Mt: C * (.62 + .6 * fbm(P * 4, n0)[:, None]) * (.55 + .5 * np.clip(P[:, 1:2] / 1.1, 0, 1)); m = s.pronto(False); a = oclusao(m['p'], m['n'], m['f'], 1, R=.45); m['c'] = np.clip(m['c'] * np.maximum(a, .3)[:, None] ** 1.1, 0, 1); return m
TODOS = {**{f'arv_{t}': (arvore, t) for t in ('verde', 'ambar', 'pinho', 'mangue', 'palmeira', 'cactao', 'cogumelao', 'cristalao', 'seco', 'toco')}, **{f'ped_{t}': (pedra, t) for t in ('pedra', 'cobre', 'ferro', 'cristal')}, **{f'erv_{t}': (erva, t) for t in ('cogumelo', 'rubra')}, **{f'rui_{t}': (ruina, t) for t in ('arco', 'coluna', 'muro', 'torre')}}
if __name__ == '__main__':
    from mostra import raster; from PIL import Image, ImageDraw; L = [(k, f, a, lo) for k, (f, a) in TODOS.items() for lo in ((0, 1) if k[:3] in ('arv', 'ped') and a != 'toco' else (0,))] + [('cavalo', cavalo, 'cavalo', 0)]; W = 250; c = 7; S = Image.new('RGB', (c * W, -(-len(L) // c) * W)); dr = ImageDraw.Draw(S)
    for i, (k, f, a, lo) in enumerate(L): m = f(a, lo) if k != 'cavalo' else f(a); S.paste(Image.fromarray(raster(m, W, W, .7 if k != 'cavalo' else 1.0)), ((i % c) * W, (i // c) * W)); dr.text(((i % c) * W + 3, (i // c) * W + 2), f"{k} {lo} t{len(m['f'])} v{len(m['p'])}", fill=(255, 255, 255))
    S.save('/tmp/mundo.png')
