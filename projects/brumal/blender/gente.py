# Gente: um corpo de proporção real, com roupa, armadura, cabelo e chapéu próprios para cada um.
import numpy as np, math, json, zlib
from escultor import *
import familias as fam
from familias import seg, esc, pelo, tubo, dorso, olhos, dentes, elos, roda, cogu, suja, asa_m, asa_i, trapo
HB = [('ro', None, (0, 0, 0)), ('sp', 'ro', (0, .86, 0)), ('hi', 'sp', (0, .86, 0)), ('to', 'hi', (0, .98, 0)), ('he', 'to', (0, 1.5, 0)), ('aR', 'to', (-.215, 1.415, 0)), ('fR', 'aR', (-.232, 1.115, 0)), ('we', 'fR', (-.25, .8, .02)), ('aL', 'to', (.215, 1.415, 0)), ('fL', 'aL', (.232, 1.115, 0)), ('hL', 'fL', (.25, .8, .02)), ('lR', 'hi', (-.098, .84, 0)), ('sR', 'lR', (-.1, .46, 0)), ('pR', 'sR', (-.1, .09, 0)), ('lL', 'hi', (.098, .84, 0)), ('sL', 'lL', (.1, .46, 0)), ('pL', 'sL', (.1, .09, 0)),
  ('ca', 'to', (0, 1.44, -.12)), ('cb', 'ca', (0, 1.1, -.15)), ('cc', 'cb', (0, .76, -.17)), ('ey', 'he', (0, 1.69, .085)), ('ha', 'he', (0, 1.76, -.08)), ('xa', 'to', (.09, 1.47, -.12)), ('xb', 'xa', (.09, 1.27, -.15)), ('wR', 'to', (-.08, 1.36, -.12)), ('wL', 'to', (.08, 1.36, -.12))]
CAPA, OMBRO, CHAPEU, CABELO = 1, 2, 3, 4
MULHER = {'candela', 'mila', 'alinhavo', 'bruxa_brejo', 'capitao_saque', 'mestra_cinabrio', 'vovo', 'bruxa_pilha', 'estatua_alada'}
def novo(L, id, res=96): s = Bicho({'o': {}, 'ossos': HB}, id); s.res = res; return s
S01 = lambda x: np.clip(x, 0, 1)
def pesos_perna(v, w, s):
    y = v[:, 1]; hi = S01((y - .66) / .24); r = S01(.5 - v[:, 0] / .15); sh = S01((.56 - y) / .22); ix = s.nomes.index
    for l, c, k in (('lR', 'sR', r), ('lL', 'sL', 1 - r)): w[:, ix(l)] = (1 - hi) * k * (1 - sh); w[:, ix(c)] = (1 - hi) * k * sh
    w[:, ix('hi')] = hi
def pesos_capa(v, w, s):
    y = v[:, 1]; a = S01((1.2 - y) / .2); b = S01((.86 - y) / .2); ix = s.nomes.index; t = S01((y - 1.38) / .08); w[:, ix('ca')] = (1 - a) * (1 - t); w[:, ix('cb')] = a * (1 - b); w[:, ix('cc')] = b; w[:, ix('to')] = t
def pesos_ombro(sg): 
    def f(v, w, s): k = S01((np.abs(v[:, 0]) - .1) / .1); ix = s.nomes.index; w[:, ix('aR' if sg < 0 else 'aL')] = k; w[:, ix('to')] = 1 - k
    return f
def pesos_tronco(v, w, s): k = S01((v[:, 1] - .92) / .14); ix = s.nomes.index; w[:, ix('to')] = k; w[:, ix('hi')] = 1 - k
def torno(s, c, prof, osso, cr, m, n=14, ex=1., ez=1., dob=0, nd=7, cr2=None, inc=0, ang=6.283, ini=0, dz=0):
    """peça de revolução com raio elíptico e dobras de pano"""
    vs, fs, cs = [], [], []; c = V(*c); fe = abs(ang - 6.283) < .01; nn = n if fe else n + 1; N = len(prof)
    for i, (r, y) in enumerate(prof):
        for j in range(nn): a = ini + j / n * ang; f = 1 + dob * math.sin(a * nd + i * .3) * (i / max(1, N - 1)) ; vs.append(c + V(math.sin(a) * r * ex * f, y + math.cos(a) * r * inc, math.cos(a) * r * ez * f + dz * i)); cs.append(cr if cr2 is None or i < N - 2 else cr2)
    for i in range(N - 1):
        for j in range(n): x, y = i * nn + j, i * nn + (j + 1) % nn; fs.append((x, y, y + nn, x + nn))
    cs = np.array(cs, np.float32)
    if dob: cs *= np.array([1 - .35 * (.5 - .5 * math.sin((ini + (k % nn) / n * ang) * nd + (k // nn) * .3)) * ((k // nn) / max(1, N - 1)) for k in range(len(vs))])[:, None]
    s.malha(vs, fs, osso, cs, m)
def placa(s, c, r, u, v, osso, cr, m=METAL, nu=8, nv=5, borda=None, quina=0, esp=.012, pot=1.):
    """chapa curva: pedaço de elipsoide com borda dobrada. u em graus em volta (0 = frente), v em graus de altura"""
    c = V(*c); r = V(*r); vs, fs, cs = [], [], []; u0, u1 = [math.radians(x) for x in u]; v0, v1 = [math.radians(x) for x in v]; bc = esc(cr, 1.35) if borda is None else borda
    def P(a, b, k=0): q = V(math.sin(a) * math.cos(b), math.sin(b), math.cos(a) * math.cos(b)); q[2] += quina * max(0, 1 - abs(a) * 1.7) * math.cos(b); return c + q * (r + k)
    for j in range(nv + 1):
        for i in range(nu + 1): b = i in (0, nu) or j in (0, nv); vs.append(P(u0 + (u1 - u0) * i / nu, v0 + (v1 - v0) * j / nv, esp * .7 if b else 0)); cs.append(bc if b else cr)
    W = nu + 1; fs = [(j * W + i, j * W + i + 1, (j + 1) * W + i + 1, (j + 1) * W + i) for j in range(nv) for i in range(nu)]
    an = [i for i in range(W)] + [j * W + nu for j in range(1, nv + 1)] + [nv * W + i for i in range(nu - 1, -1, -1)] + [j * W for j in range(nv - 1, 0, -1)]; b0 = len(vs)
    for k in an: vs.append(c + (vs[k] - c) * (1 - esp * 1.6 / (np.linalg.norm(vs[k] - c) + 1e-6))); cs.append(esc(bc, .5))
    n = len(an); fs += [(an[(i + 1) % n], an[i], b0 + i, b0 + (i + 1) % n) for i in range(n)]
    s.malha(vs, fs, osso, np.array(cs, np.float32), m)
def pano(s, pts, osso, cr, m=PANO, cr2=None, fundo=1):
    """malha de pano a partir de uma grade de pontos [linhas][colunas]"""
    A = np.array(pts, np.float32); h, w = A.shape[:2]; cs = np.tile(cr, (h * w, 1)).astype(np.float32); 
    if cr2 is not None: cs[-w:] = cr2
    fs = [(j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i) for j in range(h - 1) for i in range(w - 1)]; v = A.reshape(-1, 3); s.malha(v, fs, osso, cs, m, True, None)
def tiras(s, y0, y1, r, n, osso, crs, m=COURO, ez=.8, larg=.8, pont=1, ini=0, ang=6.283, rr=None):
    for i in range(n):
        a = ini + (i + .5) / n * ang; w = ang / n * .5 * larg; r1 = (rr or r * 1.12); vs = []
        for y, k, ww in ((y0, r, w), ((y0 + y1) / 2, (r + r1) / 2 + .008, w * 1.05), (y1 + .03 * pont, r1, w * .95)): vs += [V(math.sin(a - ww) * k, y, math.cos(a - ww) * k * ez), V(math.sin(a + ww) * k, y, math.cos(a + ww) * k * ez)]
        vs.append(V(math.sin(a) * r1, y1, math.cos(a) * r1 * ez)); s.malha(vs, [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 6)], osso, crs[i % len(crs)], m, True, V(math.sin(a), .25, math.cos(a)))
def faixa_(s, y, r, h, osso, cr, m=COURO, ez=.78, n=16, c=(0, 0)): torno(s, (c[0], y, c[1]), [(r * .97, -h), (r * 1.03, -h * .8), (r * 1.04, h * .8), (r * .98, h)], osso, cr, m, n, 1, ez)
# ================================================================ cabeça
def cabeca(L, id, cabelo=True):
    s = novo(L, id + 'c', 62); R = s.R; pc = cor(L.get('pele') or '#d9a47c'); m = 12 if L.get('_heroi') else PELE; s.k = .03; s.tris = 640; esq = L.get('hat') == 'caveira'; ol = L.get('olho'); f = id in MULHER; gd = bool(L.get('gordo')); mg = bool(L.get('magro')); w = 1.1 if gd else .92 if mg or f else 1 + R.normal() * .03; j = 1.12 if gd else .85 if f or mg else 1 + R.normal() * .06; hy = 1.7; est = {'homem_giz': OSSO, 'estatua_alada': PEDRA, 'boneco_mecanico': METAL, 'escriba': OURO, 'sem_rosto': OSSO, 'cavaleiro_rocha': PEDRA}.get(id, m)
    if L.get('semCabeca') and L.get('hat') in ('sapo', 'cobra', 'tv', 'cubo', 'chaleira'): return None
    if esq: s.vol = []; fam.cranio(s, (0, 1.69, .0), .118, 'he', pc, OSSO, '#7fffd0'); s.elip((0, 1.59, .045), (.045, .025, .05), 'he', pc, OSSO, .02); dentes(s, (-.035, 1.603, .09), (.035, 1.603, .09), 6, .022, 'he', -1); return s
    s.elip((0, hy + .012, -.012), (.082 * w, .096, .1), 'he', pc, est); s.elip((0, hy - .05, .025), (.066 * w, .075, .07), 'he', pc, est); s.elip((0, hy - .098, .048), (.04 * w * j, .026, .036), 'he', pc, est); [s.elip((sg * .043 * w, hy - .08, .012), (.03 * j, .03, .05), 'he', pc, est) for sg in (-1, 1)]; [s.elip((sg * .044 * w, hy - .035, .056), (.024, .018, .02), 'he', pc, est, .02) for sg in (-1, 1)]
    s.elip((0, hy + .017, .078), (.058 * w, .013, .02), 'he', pc, est, .02); s.cone((0, 1.44, -.02), (0, hy - .06, -.005), .058 * (1.25 if gd else .85 if f or mg else 1.02), .05 * (1.2 if gd else .85 if f else 1), 'he', pc, est, .03)
    if id != 'sem_rosto':
        nz = 1.7 if L.get('nariz') and L.get('nariz') != 1 else 1.55 if L.get('nariz') else 1 + R.normal() * .12; s.cone((0, hy + .008, .084), (0, hy - .035, .1 + .012 * nz), .011, .013 * nz ** .7, 'he', pc if not isinstance(L.get('nariz'), str) else cor(L['nariz']), est, .016); [s.elip((sg * .011 * nz, hy - .04, .094), (.009 * nz, .008, .011), 'he', pc, est, .01) for sg in (-1, 1)]
        [s.cava((sg * .034 * w, hy - .006, .1), (.02, .0125, .026), .012) for sg in (-1, 1)]; lab = esc(pc, .72) * V(1.05, .85, .85); s.elip((0, hy - .066, .083), (.024, .0065, .012), 'he', lab, est, .008); s.elip((0, hy - .079, .08), (.02, .0075, .012), 'he', lab, est, .008); s.cava((0, hy - .072, .098), (.024 if not L.get('boca') else .036, .0035 if not L.get('boca') else .014, .016), .006)
        if L.get('boca'): dentes(s, (-.03, hy - .06, .086), (.03, hy - .06, .086), 7, .016, 'he', 1); dentes(s, (-.026, hy - .084, .084), (.026, hy - .084, .084), 6, .014, 'he', -1)
    [s.elip((sg * .084 * w, hy - .012, -.012), (.01, .028, .019), 'he', esc(pc, .92), est, .012) for sg in (-1, 1)] if not L.get('orelhas') else [s.garra((sg * .075, hy - .01, -.005), (sg * .24, hy + .055, -.05), .034, 'he', pc, m, V(0, .02, 0), 5, 4) for sg in (-1, 1)]
    if L.get('presas'): up = id in ('ogro', 'duende_queijo'); [s.garra((sg * .024, hy - .08 if up else hy - .066, .09), (sg * .03, hy - (.038 if up else .1), .1), .008 if up else .005, 'he', cor('#e8dcc0'), OSSO, n=4) for sg in (-1, 1)]
    if not L.get('semOlho'):
        bril = ol and id not in ('homem_giz', 'perdidos', 'o_fragil', 'retalhos'); 
        for sg in (-1, 1):
            e = V(sg * .034 * w, hy - .006, .073)
            if bril: s.bola(e + V(0, 0, .004), .0135, 'ey', cor(ol, 1.7), LUZ, 7, 4, (1.15, .75, .8))
            else: s.bola(e, .0135, 'ey', cor('#d8d0c4'), LIMO, 8, 5, (1.1, .85, .9)); s.bola(e + V(0, -.0005, .0085), .0068, 'ey', cor(ol or ['#3a2a1c', '#4a5a3a', '#3a4a5a', '#2a1c14'][s.R.randint(4)]), LIMO, 6, 3, (1, 1, .6))
            if not L.get('semSobr'): b = -1 if L.get('bravo') else .3; s.garra(e + V(-sg * .02, .0165 + b * .003, .017), e + V(sg * .025, .02 - b * .005, .002), .0055, 'he', esc(cor(L.get('cabelo') or '#2b2522'), .8), PELO, V(0, .005, .003), 4, 3)
    # pele: rubor, olheira, cicatriz, sujeira
    n0 = s.semente; cz = id in ('bruto', 'rufiao', 'pilhador', 'ogro', 'estourao', 'copia') 
    def pt(P, N, C, M):
        if id == 'estatua_alada': return C * (.6 + .55 * fbm(P * 30, n0)[:, None])
        k = np.exp(-((np.abs(P[:, 0]) - .034 * w) ** 2 + (P[:, 1] - hy + .012) ** 2) / .0007) * (P[:, 2] > .03) * (M != LUZ) * (M != LIMO); C = C * (1 - .42 * k[:, None]) * (.78 + .35 * fbm(P * 22, n0)[:, None])
        if L.get('barba') is None and not f and id not in ('sem_rosto', 'homem_giz'): b = S01((hy - .055 - P[:, 1]) * 30) * (P[:, 2] > -.01) * (P[:, 1] > 1.57); C = C * (1 - .16 * b[:, None])
        if id == 'palhaco_eletrico' or id == 'bufao': q = (np.hypot(P[:, 0], (P[:, 1] - hy + .073) * 1.3) < .04) & (P[:, 2] > .05) & (np.hypot(P[:, 0], P[:, 1] - hy + .073) > .018); C[q] = cor('#b8241c'); e = (np.abs(np.abs(P[:, 0]) - .036) < .008) & (np.abs(P[:, 1] - hy) < .045) & (P[:, 2] > .05); C[e] = cor('#2a4a9a')
        if id == 'copia': d1, d2, _ = voronoi(P * 26, n0); C[(d2 - d1) < .1] = cor('#0a0506')
        return C
    s.pinta = pt; s.desl = (lambda p: (fbm(p * 34, n0) - .5) * (.004 if not L.get('orelhas') and id != 'zumbi' else .012)) if est in (PELE, 12) else (lambda p: (voronoi(p * 26, n0)[2] - .5) * .012) if est == PEDRA else None
    # barba
    bc = L.get('barbao') or L.get('barba')
    if bc:
        b = cor(bc, .85); g = L.get('barbao'); s.elip((0, hy - .1, .052), (.052 * w, .04, .042), 'he', b, PELO, .012); [s.elip((sg * .06 * w, hy - .06, .015), (.022, .05, .036), 'he', b, PELO, .012) for sg in (-1, 1)]; [s.garra((sg * .004, hy - .056, .1), (sg * .052, hy - .074 - (.03 if g else 0), .082), .011, 'he', b, PELO, V(0, .006, .012), 5, 4) for sg in (-1, 1)]
        N = 34 if g else 18
        for i in range(N): u = (R.rand() - .5) * 2; p = V(u * .056 * w, hy - .1 - .02 * R.rand(), .05 + .035 * math.sqrt(1 - u * u) * R.rand()); Lb = (.24 if g else .07) * (.6 + .5 * R.rand()) * (1 - .4 * abs(u)); s.pena(p, V(-u * .02, -Lb, .012 if not g else -.015), .018 if not g else .026, 'he', esc(b, .55 + .7 * R.rand()), PELO, 1, V(u * .8, .1, 1))
    if L.get('brinco'): [s.bola((sg * .09, hy - .055, -.008), .011, 'he', cor(L['brinco']), OURO, 6, 4) for sg in (-1, 1)]
    if L.get('mumia'): s.desl = lambda p: np.abs(np.sin(p[..., 1] * 95 + np.sin(np.arctan2(p[..., 0], p[..., 2]) * 1.5) * 1.6)) * .009; pn = cor('#a89468'); trapo(s, (0, 1.62, 0), .085, .1, .2, 5, 'he', pn, seg=3, rasg=.6)
    if L.get('mascara'):
        mc = cor(L['mascara'], .8); torno(s, (0, hy - .055, .004), [(.05, -.085), (.082, -.055), (.095, -.01), (.09, .03)], 'he', mc, PANO, 14, w * .98, 1.17, .05, 5); s.g = 0; s.pena((.05, hy - .05, -.1), V(.05, -.14, -.05), .03, 'he', mc, PANO); s.pena((.02, hy - .05, -.1), V(-.03, -.17, -.04), .03, 'he', mc, PANO)
    if cabelo: cab(s, L, id, hy, w)
    return s
def fios(s, c, r, n, comp, cr, lim=(-.2, 3.2), dirf=None, larg=.02, osso='he', vmin=-.1):
    """cabelo em mechas sobre o crânio"""
    R = s.R; c = V(*c); r = V(*r)
    for i in range(n):
        a = i * 2.39996; v = 1 - (i + .5) / n * (1 - vmin); e = math.sqrt(max(0, 1 - v * v)); d = V(math.sin(a) * e, v, math.cos(a) * e)
        if d[2] > .35 and v < .55: continue
        t = dirf(d) if dirf else V(d[0] * .35, -.9 + v * .4, d[2] * .25 - .35); t = t / (np.linalg.norm(t) + 1e-6) * comp * (.75 + .5 * R.rand()); s.pena(c + d * r, t, larg * (.8 + .5 * R.rand()), osso, esc(cr, .55 + .75 * R.rand()), PELO, 1, d + V(0, .3, 0))
def cab(s, L, id, hy, w):
    p = L.get('penteado'); R = s.R; h13 = 13 if L.get('_heroi') and L.get('cabelo') == '#2b2522' else PELO; ch = cor(L.get('cabelo') or '#2b2522', .9); g0 = s.g; s.g = CABELO; c = (0, hy + .018, -.018); r = (.088 * w, .1, .107)
    def casco(vmin, k=1., topo=0): # base do cabelo colada na cabeça
        vs, fs = [], []; n, h = 14, 5
        for i in range(h + 1):
            for j in range(n): a = j / n * 6.283; fr = max(0, math.cos(a)); b = 1.57 - (1.57 - math.asin(max(-.98, vmin + fr ** 1.5 * (.62 - vmin)))) * i / h; q = V(math.sin(a) * math.cos(b), math.sin(b), math.cos(a) * math.cos(b)); vs.append(V(*c) + q * V(*r) * (1.03 * k) + V(0, topo * math.sin(b) ** 4, 0))
        fs = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(h) for j in range(n)]; s.malha(vs, fs, 'he', esc(ch, .55), PELO)
    if p == 'curto': casco(-.45); fios(s, c, r, 62, .075, ch, larg=.02, vmin=-.45); [s.pena((x, hy + .088, .07), V(x * .5 + .02, -.028, .035), .018, 'he', esc(ch, .7 + .5 * R.rand()), PELO, 1, V(0, .7, 1)) for x in np.linspace(-.06, .05, 7)]
    elif p == 'careca': (s.g == CABELO and L.get('cabelo') and id not in ('ogro',)) and [s.pena(V(*c) + V(math.sin(a) * r[0], -.035 - .02 * R.rand(), math.cos(a) * r[2]), V(math.sin(a) * .015, -.04, math.cos(a) * .015 - .01), .02, 'he', esc(ch, .6 + .6 * R.rand()), PELO, 1, V(math.sin(a), .2, math.cos(a))) for a in np.linspace(1.75, 4.53, 22)]
    elif p == 'moicano': [s.pena(V(0, hy + .02, -.018) + V(R.normal() * .008, math.sin(a) * .1, math.cos(a) * .108), V(R.normal() * .02, math.sin(a) * .13, math.cos(a) * .1 - .06), .026, 'he', esc(ch, .6 + .6 * R.rand()), PELO, 2) for a in np.linspace(.5, 3.3, 20)]
    elif p in ('coque', 'rabo', 'tranca', 'longo'):
        casco(-.5 if p != 'longo' else -.7); atr = lambda d: V(-d[0] * .8, -.2, -1.) if p != 'longo' else V(d[0] * .25, -1, -.15); fios(s, c, r, 46, .11 if p != 'longo' else .26, ch, dirf=atr, larg=.024, vmin=-.35)
        if p == 'coque': s.bola((0, hy + .075, -.115), .048, 'ha', ch, PELO, 9, 6); [s.pena(V(0, hy + .075, -.115) + V(math.cos(a), math.sin(a), 0) * .035, V(-math.sin(a), math.cos(a), -.3) * .06, .02, 'ha', esc(ch, .6 + .6 * R.rand()), PELO) for a in np.arange(9) * .7]; s.garra((-.09, hy + .1, -.12), (.09, hy + .06, -.12), .006, 'ha', cor('#a8802a'), OURO)
        if p == 'rabo': s.bola((0, hy + .06, -.12), .026, 'ha', cor('#8a2a22'), PANO, 7, 4); [s.garra((R.normal() * .01, hy + .06, -.12), (R.normal() * .035, hy - .26 - .08 * R.rand(), -.17 - .03 * R.rand()), .024, 'ha', esc(ch, .6 + .6 * R.rand()), PELO, V(0, .07, -.07), 4, 5) for _ in range(7)]
        if p == 'tranca':
            for sg in (-1, 1): [s.bola((sg * (.085 + .012 * (i % 2)), hy - .05 - i * .033, .03 + .012 * (i > 2)), .022 - i * .0012, 'he', esc(ch, .7 + .3 * (i % 2)), PELO, 7, 4, (1, 1.1, .9)) for i in range(7)]; s.bola((sg * .088, hy - .288, .045), .013, 'he', cor('#a8322a'), PANO, 6, 3); s.pena((sg * .088, hy - .29, .045), V(0, -.05, 0), .014, 'he', ch, PELO, 2)
        if p == 'longo': [s.garra((x, hy - .02, -.07 + abs(x) * .4), (x * 1.5, hy - .34 - .08 * R.rand(), -.06 + abs(x) * .7), .03, 'he', esc(ch, .5 + .7 * R.rand()), PELO, V(x * .2, 0, -.03), 4, 5) for x in np.linspace(-.095, .095, 11)]
    elif p == 'espetado': casco(-.4); fios(s, c, r, 40, .15, ch, dirf=lambda d: V(d[0], d[1] * .9 + .35, d[2] * .8 - .2), larg=.032, vmin=-.25)
    elif not p and L.get('cabelo') and not L.get('esq') and not L.get('semSobr') and id not in ('boneco_mecanico',) and not L.get('robo'): casco(-.45); fios(s, c, r, 40, .08, ch, vmin=-.45)
    if h13 == 13:
        for i in range(len(s.det)):
            if s.gr[i] == CABELO and s.det[i][4] == PELO: d = list(s.det[i]); d[4] = 13; s.det[i] = tuple(d)
    s.g = g0
# ================================================================ chapéus, elmos e máscaras
def chapeu(L, id, chaves=('hat', 'hat2', 'hat3')):
    s = novo(L, id + 'h', 60); s.g = CHAPEU; T = (0, 1.755, -.012); R = s.R; fez = 0
    if L.get('capuz') and 'hat' in chaves: H_['capuz'](s, cor(L['capuz'], .8), None, L); fez = 1
    if L.get('elmo') and 'hat' in chaves: H_['elmo'](s, cor(L['elmo'], .7), cor(L.get('friso') or '#d9a441', .8), L); fez = 1
    if L.get('chapeu'): H_['palha'](s, cor(L['chapeu'], .8), cor('#7a2a22'), L); fez = 1
    if L.get('gorro'): H_['gorro'](s, cor(L['gorro'], .8), cor('#d8d0bc', .8), L); fez = 1
    for h in chaves:
        if L.get(h) and L[h] in H_ and L[h] != 'caveira': s.g = CHAPEU if h != 'hat3' else 0; H_[L[h]](s, cor(L.get(h + 'C') or '#8b9a9c', .8), cor(L.get(h + 'D') or '#d9a441', .85), L); fez = 1
    if L.get('bico'): corvo(s, L); fez = 1
    return s if fez else None
Y = 1.7
def _palha(s, c, d, L):
    torno(s, (0, Y + .05, -.01), [(.02, .13), (.07, .125), (.1, .07), (.108, .012), (.17, .0), (.235, -.022), (.245, -.03), (.236, -.034), (.16, -.014), (.09, -.01)], 'he', c, PELO, 20, 1, 1.02, .02, 6); faixa_(s, Y + .072, .109, .014, 'he', d, PANO, 1.02); [s.garra((math.sin(a) * .235, Y + .025, math.cos(a) * .235), (math.sin(a + .06) * .28, Y + .005, math.cos(a + .06) * .28), .005, 'he', esc(c, .6 + .7 * s.R.rand()), PELO, n=3, seg=1) for a in s.R.rand(22) * 6.28]
def _cone(s, c, d, L): torno(s, (0, Y + .03, -.01), [(.005, .17), (.06, .13), (.15, .062), (.235, .0), (.242, -.012), (.232, -.012), (.14, .045), (.05, .1)], 'he', c, PELO, 20, dob=.012, nd=20); [torno(s, (0, Y + .032, -.01), [(r, .17 - r * .7 + .004), (r + .006, .166 - r * .7 + .002)], 'he', esc(c, .5), PELO, 20) for r in (.08, .14, .2)]; [s.garra((sg * .09, Y + .06, .0), (sg * .02, Y - .125, .055), .004, 'he', d, PANO, V(sg * .03, 0, .02)) for sg in (-1, 1)]
def _mago(s, c, d, L):
    torno(s, (0, Y + .045, -.01), [(.235, -.028), (.24, -.018), (.16, .002), (.112, .012), (.106, .035)], 'he', c, PANO, 20, dob=.045, nd=5); torno(s, (0, Y + .04, -.01), [(.232, -.028), (.1, .0)], 'he', esc(c, .45), PANO, 20, dob=.045, nd=5); P = [V(0, Y + .07, -.012), V(.005, Y + .15, -.025), V(.03, Y + .235, -.05), V(.085, Y + .3, -.09), V(.15, Y + .3, -.14)]; r = [.108, .083, .056, .033, .008]; vs, fs, n = [], [], 12
    for i, (p, q) in enumerate(zip(P, r)): E, _ = eixo(P[max(0, i - 1)], P[min(4, i + 1)]); vs += [p + E[0] * math.cos(j / n * 6.283) * q * (1 + .08 * math.sin(j * 2.1 + i * 2)) + E[1] * math.sin(j / n * 6.283) * q for j in range(n)]
    fs = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(4) for j in range(n)]; s.malha(vs, fs, 'he', c, PANO); faixa_(s, Y + .072, .11, .017, 'he', d, COURO, 1.02); s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, Y + .072], [0, 0, 1, .108], [0, 0, 0, 1]]), (.02, .022, .005), 'he', cor('#c8962a'), OURO)
def _cartola(s, c, d, L): torno(s, (0, Y + .06, -.012), [(.155, -.004), (.16, .006), (.105, .0), (.1, .01), (.095, .1), (.107, .19), (.1, .2), (.01, .198)], 'he', c, PANO, 18, 1, 1.05); torno(s, (0, Y + .058, -.012), [(.155, -.004), (.09, .0)], 'he', esc(c, .4), PANO, 18, 1, 1.05); faixa_(s, Y + .09, .103, .016, 'he', d, PANO, 1.05)
def _pirata(s, c, d, L):
    torno(s, (0, Y + .05, -.012), [(.01, .11), (.08, .1), (.108, .03), (.112, -.01)], 'he', c, PANO, 16, 1, 1.04); n = 24; vs = []
    for i in range(3):
        for j in range(n): a = j / n * 6.283; k = .5 + .5 * math.cos(a * 3 + 3.14159); r = [.11, .165 - .03 * (1 - k), .175 - .055 * (1 - k)][i]; y = [.0, .02 + .03 * (1 - k), .03 + .085 * (1 - k)][i]; vs.append(V(math.sin(a) * r * 1.08, Y + .045 + y, math.cos(a) * r - .012))
    s.malha(vs, [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(2) for j in range(n)], 'he', c, PANO); s.malha([v * V(1.012, 1, 1.012) + V(0, -.004, 0) for v in vs[n:]], [(j, (j + 1) % n, (j + 1) % n + n, j + n) for j in range(n)], 'he', esc(c, .6), PANO); [s._tubo(vs[2 * n + j], vs[2 * n + (j + 1) % n], .006, .006, 'he', d, OURO, 4) for j in range(n)]; s.bola((0, Y + .1, .115), .022, 'he', cor('#d8d0b8'), OSSO, 8, 5); s.pena((.1, Y + .12, -.05), V(.1, .2, -.12), .035, 'he', cor('#a8322a'), PELO, 2)
def _chifre(s, p, q, r, cv, cr=None, osso='he'): s.garra(p, q, r, osso, cor('#c8b890') if cr is None else cr, OSSO, cv, 8, 8)
def _viking(s, c, d, L): torno(s, (0, Y + .03, -.012), [(.01, .125), (.06, .108), (.096, .06), (.106, .0), (.106, -.01)], 'he', c, METAL, 16, 1, 1.06); faixa_(s, Y + .03, .109, .014, 'he', d, METAL, 1.06); [placa(s, (0, Y + .03, -.012), (.112, .13, .12), (a - 6, a + 6), (8, 88), 'he', d, METAL, 1, 5) for a in (0, 90, 180, 270)]; s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, Y - .004], [0, 0, 1, .108], [0, 0, 0, 1]]), (.011, .035, .006), 'he', d, METAL); [_chifre(s, (sg * .095, Y + .06, -.01), (sg * .21, Y + .24, .03), .032, V(sg * .085, -.05, -.02)) for sg in (-1, 1)]; pelo(s, tubo((0, Y + .0, -.06), (0, Y - .1, -.05), .095, .1), 20, .06, .02, 'he', cor('#5a4a38'), -.3, 1) if s.id.startswith(('guarda', 'norte')) else 0
def _coroa(s, c, d, L):
    n = 8; torno(s, (0, Y + .06, -.012), [(.1, -.018), (.107, -.018), (.109, .018), (.102, .02), (.1, -.016)], 'he', c, OURO, 24, 1, 1.08)
    for i in range(n): a = i / n * 6.283; u = V(math.sin(a), 0, math.cos(a) * 1.08); p = V(0, Y + .076, -.012) + u * .105; k = 1.5 if i == 0 else 1; s.malha([p + V(math.cos(a), 0, -math.sin(a)) * .034, p - V(math.cos(a), 0, -math.sin(a)) * .034, p + u * .014 + V(0, .075 * k, 0)], [(0, 1, 2)], 'he', c, OURO, True, u + V(0, .2, 0)); s.malha([p * V(.985, 1, .985) + V(math.cos(a), 0, -math.sin(a)) * .034, p * V(.985, 1, .985) - V(math.cos(a), 0, -math.sin(a)) * .034, p + u * .013 + V(0, .075 * k, 0)], [(0, 2, 1)], 'he', esc(c, .5), OURO, True, -u); s.bola(p + V(0, -.016, 0) + u * .003, .011, 'he', d if i % 2 == 0 else cor('#8a1c22'), CRISTAL, 6, 4)
def _louro(s, c, d, L): [s.pena((math.sin(a) * .098, Y + .055, math.cos(a) * .104 - .012), V(math.sin(a + .7 * (1 if a > 0 else -1)) * .04 * -1, .045, -.05), .016, 'he', esc(c, .6 + .5 * s.R.rand()), OURO if c[0] > c[1] * 1.1 and c[1] > .3 else PELO, 1, V(math.sin(a), .4, math.cos(a))) for a in np.linspace(-2.6, 2.6, 24)]
def _elmo(s, c, d, L): torno(s, (0, Y + .03, -.012), [(.01, .125), (.062, .108), (.098, .058), (.107, .0), (.108, -.02)], 'he', c, METAL, 16, 1, 1.06); torno(s, (0, Y + .015, -.012), [(.108, .0), (.15, -.012), (.152, -.018), (.106, -.01)], 'he', esc(c, .85), METAL, 18, 1, 1.08); s.garra((0, Y + .15, .06), (0, Y + .14, -.1), .012, 'he', d, METAL, V(0, .02, 0), 5, 4); [s.bola((math.sin(a) * .108, Y + .028, math.cos(a) * .115 - .012), .007, 'he', d, METAL, 5, 3) for a in np.arange(10) * .628]
def _elmof(s, c, d, L):
    k = zlib.crc32(s.id.encode()) % 4; torno(s, (0, Y, -.006), [(.01, .155), (.055, .142), (.094, .1), (.108, .04), (.108, -.03), (.098, -.085), (.105, -.115)], 'he', c, METAL, 16, 1, 1.1); s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, Y + .004], [0, 0, 1, .107], [0, 0, 0, 1]]), (.075, .0095, .02), 'he', cor('#050506'), METAL, .1); placa(s, (0, Y - .02, .0), (.112, .16, .122), (-62, 62), (-38, 2), 'he', c, METAL, 8, 4, d, .22 if k % 2 else .1); placa(s, (0, Y + .0, .0), (.113, .15, .124), (-70, 70), (9, 40), 'he', c, METAL, 8, 3, d, .08); [s.bola((x, Y - .05 - .02 * r, .125 - abs(x) * .4), .0045, 'he', cor('#050506'), METAL, 5, 3) for x in (-.05, -.032, .032, .05) for r in (0, 1, 2)]; [s.bola((sg * .112, Y + .01, -.002), .015, 'he', d, METAL, 7, 4) for sg in (-1, 1)]
    ol = L.get('olho'); 
    if ol: [s.bola((sg * .034, Y + .004, .117), .009, 'ey', cor(ol, 1.8), LUZ, 6, 4, (1.6, .8, .5)) for sg in (-1, 1)]
    if k == 0: [s.pena((R_ * .01, Y + .15, .05 - i * .014), V(R_ * .03, .09 + .03 * math.sin(i), -.07), .02, 'he', esc(d, .6 + .6 * s.R.rand()), PELO, 2) for i in range(13) for R_ in (s.R.normal(),)]
    if k == 1: s.garra((0, Y + .13, .09), (0, Y + .06, -.12), .016, 'he', d, METAL, V(0, .08, 0), 5, 6); [_chifre(s, (sg * .09, Y + .1, 0), (sg * .16, Y + .27, -.08), .024, V(sg * .06, 0, .02), esc(c, .6)) for sg in (-1, 1)]
    if k == 2: [s.garra((sg * .1, Y + .05, -.0), (sg * .15, Y + .19, -.13), .03, 'he', d, METAL, V(sg * .04, .02, 0), 4, 5) for sg in (-1, 1)]
    if k == 3: s.garra((0, Y + .14, 0), (0, Y + .29, -.03), .02, 'he', d, METAL, n=6); [s.pena((0, Y + .25, -.03), V(s.R.normal() * .04, -.02 - .06 * s.R.rand(), -.17 - .04 * s.R.rand()), .022, 'he', esc(d, .6 + .6 * s.R.rand()), PELO, 2) for _ in range(10)]
def _balde(s, c, d, L):
    ba = s.id.startswith('cavaleiro_tosco'); mt = MADEIRA if ba else METAL; torno(s, (0, Y, -.004), [(.01, .15), (.1, .15), (.104, .14), (.126, -.1), (.13, -.12), (.122, -.12)], 'he', c, mt, 16, 1, 1.04); [faixa_(s, y, r, .009, 'he', d, METAL, 1.04) for y, r in ((Y + .1, .109), (Y - .075, .127))]; s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, Y + .01], [0, 0, 1, .108], [0, 0, 0, 1]]), (.07, .011, .022), 'he', cor('#050506'), METAL); s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, Y - .045], [0, 0, 1, .115], [0, 0, 0, 1]]), (.008, .045, .02), 'he', cor('#050506'), METAL); s.garra((.12, Y + .13, 0), (-.12, Y + .13, 0), .006, 'he', esc(d, .8), METAL, V(0, .1, 0), 5, 8)
def _abobora(s, c, d, L):
    n = 18; vs = []; h = 8
    for i in range(h + 1):
        for j in range(n): a = j / n * 6.283; b = i / h * 3.1416; k = 1 - .12 * abs(math.cos(a * 4.5)); vs.append(V(math.sin(a) * math.sin(b) * .155 * k, Y + .01 + math.cos(b) * .135 - .02 * math.exp(-b * 6), math.cos(a) * math.sin(b) * .15 * k))
    s.malha(vs, [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(h) for j in range(n)], 'he', c, LIMO); s.garra((0, Y + .12, 0), (.04, Y + .22, -.02), .022, 'he', cor('#4a5a2a'), MADEIRA, V(-.03, 0, 0)); [s.malha([V(sg * .025, Y + .015, .149), V(sg * .085, Y + .03, .13), V(sg * .045, Y + .065, .142)], [(0, 1, 2) if sg > 0 else (0, 2, 1)], 'he', cor('#ffb43c', 1.6), LUZ, True, V(0, 0, 1)) for sg in (-1, 1)]; [s.malha([V(x - .014, Y - .035 - .012 * (i % 2), .15 - abs(x) * .32), V(x + .014, Y - .035 - .012 * (i % 2), .15 - abs(x) * .32), V(x, Y - .06 + .03 * (i % 2), .15 - abs(x) * .32)], [(0, 2, 1) if i % 2 == 0 else (0, 1, 2)], 'he', cor('#ffb43c', 1.6), LUZ, True, V(0, 0, 1)) for i, x in enumerate(np.linspace(-.075, .075, 8))]
def _capuz(s, c, d, L, fundo=0):
    N = 13; vs = []; k = 1.08 if fundo else 1
    for i in range(N): u = -2.45 + i / (N - 1) * 4.9; e = V(math.sin(u), math.cos(u), 0); b = .02 * math.sin(i * 1.9); vs += [V(0, Y - .005, 0) + V(e[0] * .098 * k, e[1] * .128 * k + (.012 if abs(u) < .3 else 0), .1 + .025 * fundo - .02 * abs(e[0])), V(0, Y, 0) + V(e[0] * .118 * k, e[1] * .145 * k, .07), V(0, Y, 0) + V(e[0] * (.124 + b * .2) * k, e[1] * .148 * k + .005, -.02), V(0, Y, 0) + V(e[0] * .1 * k, e[1] * .11 * k + .01, -.115), V(0, Y + .01, -.16 - .03 * fundo) + V(e[0] * .03, e[1] * .035, 0)]
    f = [(i * 5 + j, i * 5 + j + 1, i * 5 + j + 6, i * 5 + j + 5) for i in range(N - 1) for j in range(4)]; cc = np.tile(c, (len(vs), 1)).astype(np.float32); cc[0::5] *= 1.25; s.malha(vs, f, 'he', cc, PANO)
    if fundo or s.id.startswith(('mestre_sombra', 'telhado')): s.elip((0, Y, .0), (.092, .115, .085), 'he', cor('#08070a'), PANO)
    torno(s, (0, 1.5, -.012), [(.085, .09), (.12, .045), (.19, -.01), (.225, -.075), (.215, -.085)], lambda v, w, q: _gola(v, w, q), c, PANO, 20, 1, .78, .05, 6)
    if fundo: [s.bola((sg * .034, Y - .002, .083), .0125, 'ey', d * 1.6, LUZ, 6, 4, (1.4, .7, .6)) for sg in (-1, 1)]
def _gola(v, w, s): k = S01((v[:, 1] - 1.53) / .06); ix = s.nomes.index; w[:, ix('he')] = k; w[:, ix('to')] = 1 - k
def _bandana(s, c, d, L): torno(s, (0, Y + .03, -.012), [(.01, .096), (.055, .088), (.09, .05), (.1, .008), (.1, -.014)], 'he', c, PANO, 16, 1, 1.1, .02, 7); [s.pena((.03 * i, Y + .02, -.12), V(.05 * i, -.13 - .03 * i, -.05), .026, 'he', esc(c, .8), PANO) for i in (-.6, 1)]; s.bola((0, Y + .022, -.122), .02, 'he', esc(c, .8), PANO, 6, 4)
def _gorro(s, c, d, L): torno(s, (0, Y + .03, -.012), [(.01, .135), (.06, .12), (.095, .065), (.104, .02)], 'he', c, PANO, 16, 1, 1.08, .02, 14); torno(s, (0, Y + .03, -.012), [(.103, -.02), (.114, -.012), (.116, .02), (.105, .03)], 'he', d, PANO, 20, 1, 1.08, .03, 16); s.bola((0, Y + .175, -.02), .032, 'he', d, PELO, 8, 5); [s.pena(V(0, Y + .175, -.02), V(s.R.normal(), s.R.normal(), s.R.normal()) * .032, .012, 'he', d, PELO) for _ in range(14)]
def _mergulho(s, c, d, L):
    s.bola((0, Y, .0), .162, 'he', c, METAL, 18, 11, (1, 1.02, 1)); torno(s, (0, 1.545, 0), [(.12, .02), (.2, .0), (.215, -.03), (.2, -.05), (.14, -.05)], 'to', d, METAL, 18, 1, .86); [s.bola((math.sin(a) * .2, 1.545, math.cos(a) * .172), .011, 'to', cor('#4a4a40'), METAL, 5, 3) for a in np.arange(12) * .5236]
    for a, r in ((0, .078), (1.75, .05), (-1.75, .05)): u = V(math.sin(a), 0, math.cos(a)); q = V(math.cos(a), 0, -math.sin(a)); C0 = V(0, Y + .005, 0) + u * (.152 if a == 0 else .155); vs = [C0 + u * .012] + [C0 + (q * math.cos(b) + V(0, 1, 0) * math.sin(b)) * r for b in np.arange(12) * .5236]; s.malha(vs, [(0, 1 + i, 1 + (i + 1) % 12) for i in range(12)], 'he', cor('#9fe0e8', .35) if not L.get('folhas') else cor('#4a6a4a', .5), CRISTAL, True, u); [s._tubo(vs[1 + i] + u * .006, vs[1 + (i + 1) % 12] + u * .006, .011, .011, 'he', d, METAL, 5) for i in range(12)]; [s._tubo(C0 + u * .02 + (q * math.cos(b)) * r, C0 + u * .02 - (q * math.cos(b)) * r, .004, .004, 'he', d, METAL, 4) for b in (0,)] if a else 0
    s._tubo(V(.06, Y + .15, -.05), V(.06, Y + .2, -.09), .02, .02, 'he', d, METAL, 7)
def _gas(s, c, d, L):
    torno(s, (0, Y - .035, .02), [(.03, -.075), (.075, -.045), (.088, .0), (.085, .05), (.075, .075)], 'he', esc(c, .7), COURO, 14, 1, 1.02); 
    for sg in (-1, 1): e = V(sg * .038, Y + .002, .093); s.bola(e, .028, 'he', cor('#1a1a1c'), METAL, 10, 4, (1, 1, .5)); s.bola(e + V(sg * .003, 0, .009), .021, 'ey', d * 1.3, LUZ, 8, 3, (1, 1, .4)); p = V(sg * .05, Y - .085, .085); s._tubo(p, p + V(sg * .035, -.02, .035), .026, .026, 'he', cor('#3a3e42'), METAL, 8); s.garra((sg * .08, Y + .03, .03), (sg * .02, Y + .04, -.12), .008, 'he', cor('#2a2420'), COURO, V(sg * .06, 0, 0))
    s._tubo(V(0, Y - .07, .1), V(0, Y - .08, .135), .022, .018, 'he', cor('#2a2c30'), METAL, 8)
def _oculos(s, c, d, L):
    for sg in (-1, 1):
        C0 = V(sg * .036, Y - .004, .098); q = [C0 + V(math.cos(b) * .023, math.sin(b) * .021, -abs(math.cos(b)) * .004 * (1 if sg * math.cos(b) > 0 else 0)) for b in np.arange(10) * .6283]; [s._tubo(q[i], q[(i + 1) % 10], .0035, .0035, 'he', c, METAL, 4) for i in range(10)]; s.malha([C0] + q, [(0, 1 + i, 1 + (i + 1) % 10) for i in range(10)], 'he', esc(d, .7), CRISTAL, True, V(0, .2, 1)); s._tubo(C0 + V(sg * .023, .004, -.002), V(sg * .088, Y + .004, -.01), .003, .003, 'he', c, METAL, 4)
    s._tubo(V(-.013, Y, .1), V(.013, Y, .1), .003, .003, 'he', c, METAL, 4)
def _chifres(s, c, d, L): [_chifre(s, (sg * .055, Y + .085, .03), (sg * .1, Y + .27, -.02), .025, V(sg * .075, .0, -.05), c) for sg in (-1, 1)]; [[torno(s, (sg * (.075 + .03 * i), Y + .12 + .03 * i, .012 - .012 * i), [(.022 - .003 * i, -.004), (.0245 - .003 * i, 0), (.022 - .003 * i, .004)], 'he', esc(c, .55), OSSO, 7) for i in range(3)] for sg in (-1, 1)]
def _galhada(s, c, d, L):
    for sg in (-1, 1):
        p0 = V(sg * .05, Y + .09, .0); p1 = V(sg * .16, Y + .24, -.06); p2 = V(sg * .2, Y + .43, .0); s.garra(p0, p1 + V(sg * .01, .03, 0), .02, 'he', c, OSSO, V(sg * .03, -.02, -.01), 6, 4); s.garra(p1 - V(sg * .01, .02, 0), p2, .016, 'he', c, OSSO, V(sg * .035, 0, -.02), 5, 4)
        for t, e in ((.1, V(-sg * .02, .1, .07)), (.4, V(sg * .08, .1, .03)), (.7, V(-sg * .05, .11, .02))): q = seg(p1, p2, t); s.garra(q, q + e, .011, 'he', c, OSSO, n=5)
def _mitra(s, c, d, L): torno(s, (0, Y + .05, -.012), [(.104, -.01), (.108, .02), (.115, .1), (.085, .19), (.01, .26)], 'he', c, PANO, 14, 1, .82); faixa_(s, Y + .058, .11, .018, 'he', d, OURO, .9); s.bloco(np.array([[1, 0, 0, 0], [0, .96, 0, Y + .15], [0, -.2, 1, .078], [0, 0, 0, 1]]), (.011, .075, .006), 'he', d, OURO); s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, Y + .16], [0, 0, 1, .08], [0, 0, 0, 1]]), (.04, .011, .006), 'he', d, OURO); [s.pena((sg * .04, Y + .04, -.1), V(sg * .03, -.24, -.03), .024, 'he', c, PANO) for sg in (-1, 1)]
def _cowboy(s, c, d, L):
    n = 24; vs = []
    for r, y in ((.01, .125), (.05, .135), (.085, .115), (.1, .04), (.104, .0), (.15, -.002), (.215, .012), (.222, .01), (.15, -.012)):
        for j in range(n): a = j / n * 6.283; sx = abs(math.sin(a)); up = (r - .1) * 1.1 * sx ** 2 * .55 if r > .11 else 0; ind = -.028 * (abs(math.cos(a)) > .3) * (r < .06) - .012 * (r < .09) * (sx > .7); vs.append(V(math.sin(a) * r * (1 - .1 * sx * (r > .15)), Y + .058 + y + up * 1.1 + ind, math.cos(a) * r * 1.06 - .012))
    s.malha(vs, [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(8) for j in range(n)], 'he', c, COURO); faixa_(s, Y + .074, .106, .011, 'he', d, COURO, 1.06)
def _quepe(s, c, d, L): torno(s, (0, Y + .045, -.012), [(.01, .1), (.11, .1), (.122, .085), (.106, .03), (.105, -.005)], 'he', c, PANO, 18, 1, 1.07, inc=.12); faixa_(s, Y + .055, .107, .016, 'he', d, PANO, 1.07); placa(s, (0, Y + .05, .02), (.105, .05, .13), (-58, 58), (-32, -8), 'he', cor('#0e0f12'), COURO, 8, 1); s.bola((0, Y + .105, .125), .018, 'he', cor('#d9a441'), OURO, 7, 4, (1, 1, .5))
def _boina(s, c, d, L): torno(s, (.02, Y + .06, -.02), [(.01, .05), (.08, .052), (.138, .025), (.14, .008), (.105, -.012)], 'he', c, PANO, 18, 1, 1.02, .02, 5, inc=0); s.garra((.01, Y + .11, -.02), (.015, Y + .13, -.02), .006, 'he', c, PANO)
def _teatro(s, c, d, L): placa(s, (0, Y - .012, -.005), (.1, .135, .122), (-68, 68), (-52, 52), 'he', c, OSSO, 12, 9, esc(c, .9), .05); [s.bola((sg * .037, Y + .004, .111), .017, 'he', d * .5, OSSO, 8, 4, (1.3, .55, .5)) for sg in (-1, 1)]; [s._tubo(V(x, Y - .065 - (.018 if s.id.startswith(('falso', 'laqueada', 'sem_letra')) else -.012) * (abs(x) / .035) ** 2 * -1, .119 - abs(x) * .25), V(x + .014, Y - .065 - (.018 if s.id.startswith(('falso', 'laqueada', 'sem_letra')) else -.012) * (abs(x + .014) / .035) ** 2 * -1, .119 - abs(x + .014) * .25), .0045, .0045, 'he', d * .5, OSSO, 4) for x in np.arange(-.035, .034, .014)]; s.garra((0, Y + .005, .115), (0, Y - .035, .13), .012, 'he', c, OSSO)
def _vela(s, c, d, L): torno(s, (0, Y, 0), [(.01, .17), (.085, .165), (.098, .12), (.1, -.05), (.12, -.13)], 'he', c, LIMO, 14, 1, 1, .04, 5); [s.garra((math.sin(a) * .09, Y + .15, math.cos(a) * .09), (math.sin(a) * .108, Y + .02 - .1 * s.R.rand(), math.cos(a) * .108), .022, 'he', esc(c, 1.1), LIMO, V(math.sin(a) * .02, 0, math.cos(a) * .02), 6, 3) for a in np.arange(9) * .7]; s._tubo(V(0, Y + .16, 0), V(.005, Y + .2, 0), .006, .005, 'he', cor('#14100c'), PANO); s.garra((0, Y + .185, 0), (.01, Y + .34, 0), .034, 'he', d * 1.8, LUZ, V(.02, 0, 0), 7, 5); [s.bola((sg * .036, Y + .0, .094), .016, 'he', cor('#0c0806'), LIMO, 7, 4, (1, 1.3, .5)) for sg in (-1, 1)]
def _cobra(s, c, d, L):
    s.k = .04; s.cone((0, 1.44, -.01), (0, 1.62, -.03), .07, .075, 'he', c, PELE); s.elip((0, Y + .0, .02), (.085, .07, .13), 'he', c, PELE); s.cone((0, Y - .01, .08), (0, Y - .02, .19), .07, .04, 'he', c, PELE); s.elip((0, Y - .06, .07), (.055, .022, .11), 'he', esc(d, .8), PELE, .015); s.cava((0, Y - .04, .15), (.09, .006, .12), .01); s.elip((0, Y - .02, -.05), (.21, .17, .028), 'he', c, PELE, .05); [s.garra((sg * .035, Y - .035, .17), (sg * .035, Y - .1, .18), .008, 'he', cor('#e8dcc0'), OSSO, V(0, 0, .015)) for sg in (-1, 1)]; olhos(s, (0, Y + .03, .1), .06, .014, 'he', '#ffd45e', h=.8); s.garra((0, Y - .04, .19), (.02, Y - .06, .32), .007, 'he', cor('#a8243a'), LIMO, V(0, .02, 0), 4, 4); n0 = s.semente; s.desl = lambda p: (voronoi(p * 38, n0)[0]) * -.012
    s.pinta = lambda P, N, C, M: np.where(((np.abs(P[:, 0]) < .1) & (P[:, 2] < .0) & (N[:, 2] > .3) & (P[:, 1] < Y - .04))[:, None], d * .7, C) * (.6 + .6 * fbm(P * 24, n0)[:, None])
def _sapo(s, c, d, L):
    s.k = .05; s.elip((0, Y - .02, .02), (.16, .1, .14), 'he', c, LIMO); s.elip((0, Y - .08, .03), (.15, .06, .14), 'he', esc(cor('#d8d0a0'), .7), LIMO, .02); s.cone((0, 1.42, -.01), (0, 1.62, 0), .1, .11, 'he', c, LIMO); s.cava((0, Y - .045, .13), (.15, .007, .12), .01); [s.elip((sg * .075, Y + .08, .06), (.045, .045, .045), 'he', c, LIMO) for sg in (-1, 1)]
    for sg in (-1, 1): s.bola((sg * .085, Y + .088, .085), .034, 'he', cor('#e8b83a', 1.1), LUZ, 9, 6); s.bola((sg * .09, Y + .09, .112), .02, 'he', cor('#050505'), LIMO, 7, 4, (1.3, .45, .5))
    n0 = s.semente; s.desl = lambda p: np.clip(.4 - voronoi(p * 22, n0)[0], 0, 1) * .022; [s.garra((x, Y - .05, .14 - abs(x) * .3), (x, Y - .075, .15 - abs(x) * .3), .006, 'he', cor('#e0d8b8'), OSSO, n=4, seg=1) for x in np.linspace(-.11, .11, 9)] if s.id.startswith('sapo_cruel') else 0; s.pinta = lambda P, N, C, M: np.where(((fbm(P * 13, n0) > .56) & (M == LIMO) & (N[:, 1] > -.1))[:, None], C * .45, C * (.7 + .5 * fbm(P * 24, n0)[:, None]))
def _cubo(s, c, d, L):
    mx = s.id.startswith('auditor'); s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, Y + .01], [0, 0, 1, 0], [0, 0, 0, 1]]), (.14, .14, .14), 'he', c, METAL if not mx else OSSO, .12); s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, Y + .01], [0, 0, 1, .139], [0, 0, 0, 1]]), (.105, .08, .008), 'he', cor('#0c1014'), CRISTAL, .1); s._tubo(V(0, 1.45, 0), V(0, 1.6, 0), .045, .045, 'he', cor('#3a3e42'), METAL, 8)
    if mx: [s.garra((sg * .05, Y + .05, .15), (sg * .05, Y - .03, .15), .014, 'he', cor('#ff3a3a', 1.7), LUZ, n=4) for sg in (-1, 1)]
    else: [s.bola((sg * .05, Y + .02, .148), .022, 'ey', d * 1.8 if d.max() > .3 else cor('#7fe3e2', 1.6), LUZ, 8, 4, (1, 1, .4)) for sg in (-1, 1)]; [s.bola((sx * .125, Y + .01 + sy * .125, .143), .009, 'he', cor('#5a5e62'), METAL, 5, 3) for sx in (-1, 1) for sy in (-1, 1)]; [s._tubo(V(sg * .14, Y + .01, 0), V(sg * .165, Y + .01, 0), .035, .03, 'he', cor('#4a4e52'), METAL, 8) for sg in (-1, 1)]
def _tv(s, c, d, L):
    s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, Y + .02], [0, 0, 1, -.02], [0, 0, 0, 1]]), (.18, .145, .13), 'he', c, MADEIRA, .15); s._tubo(V(0, 1.45, 0), V(0, 1.6, 0), .04, .04, 'he', cor('#3a3a40'), PANO, 8); s.bola((-.025, Y + .025, .09), .125, 'he', d * 1.2, LUZ, 14, 7, (1, .84, .28)); [s.bola((.13, Y + .07 - i * .05, .112), .015, 'he', cor('#2a2622'), METAL, 7, 3) for i in range(3)]; [s._tubo(V(sg * .02, Y + .16, -.02), V(sg * .13, Y + .36, -.05), .004, .003, 'he', cor('#8a8c90'), METAL, 4) for sg in (-1, 1)]; [s.malha([V(-.025 + sg * .045 - .018, Y + .04, .128), V(-.025 + sg * .045 + .018, Y + .04, .128), V(-.025 + sg * .045, Y + .07, .127)], [(0, 1, 2)], 'he', cor('#06080a'), LIMO, True, V(0, 0, 1)) for sg in (-1, 1)]; [s.malha([V(-.09 + i * .02, Y - .015, .124), V(-.07 + i * .02, Y - .015, .124), V(-.08 + i * .02, Y - .015 - .03 * (1 if i % 2 else -1), .124)], [(0, 1, 2) if i % 2 == 0 else (0, 2, 1)], 'he', cor('#06080a'), LIMO, True, V(0, 0, 1)) for i in range(7)]
def _flor(s, c, d, L): [s.pena((math.cos(a) * .08, Y + math.sin(a) * .09, .03), V(math.cos(a) * .15, math.sin(a) * .15, -.01), .05, 'he', esc(c, .7 + .4 * s.R.rand()), PELO, 1, V(0, 0, 1)) for a in np.arange(12) * .5236]; s.bola((0, Y, .06), .085, 'he', d, PELO, 10, 6, (1, 1, .5))
def _juba(s, c, d, L): pelo(s, tubo((0, Y, -.05), (0, Y, .05), .09, .1), 70, .14, .024, 'he', c, -.2, .1)
def _orelhas(s, c, d, L):
    if s.id.startswith('bufao'): [ (s.garra((sg * .05, Y + .07, -.01), (sg * .24, Y + .07, -.03), .055, 'he', c if sg < 0 else cor('#7fa35a', .8), PANO, V(0, .16, 0), 7, 7), s.bola((sg * .245, Y + .055, -.03), .02, 'he', d, OURO, 7, 5)) for sg in (-1, 1)]; torno(s, (0, Y + .03, -.012), [(.01, .11), (.07, .095), (.1, .04), (.104, .0)], 'he', c, PANO, 14, 1, 1.08); return
    [(s.garra((sg * .058, Y + .075, -.01), (sg * .085, Y + .18, -.02), .034, 'he', c, PELO, V(sg * .01, 0, 0), 4, 3), s.garra((sg * .06, Y + .08, .006), (sg * .083, Y + .16, .0), .02, 'he', d, PELE, n=4, seg=2)) for sg in (-1, 1)]
def _aureola(s, c, d, L): n = 20; [s._tubo(V(math.sin(i / n * 6.283) * .12, Y + .2 + .02 * math.cos(i / n * 6.283), math.cos(i / n * 6.283) * .12 - .03), V(math.sin((i + 1) / n * 6.283) * .12, Y + .2 + .02 * math.cos((i + 1) / n * 6.283), math.cos((i + 1) / n * 6.283) * .12 - .03), .007, .007, 'he', c * 1.6, LUZ if c.max() > .3 else METAL, 5) for i in range(n)]
def _florzinha(s, c, d, L): [s.pena((.085, Y + .045, .03), V(.02, math.sin(a) * .04, math.cos(a) * .04), .018, 'he', c, PELO, 1, V(1, .2, .2)) for a in np.arange(6) * 1.047]; s.bola((.093, Y + .045, .03), .011, 'he', cor('#d9a441'), OURO, 6, 4)
def _pena(s, c, d, L): s.pena((.1, Y + .08, .0), V(.07, .2, -.12), .026, 'he', c, PELO, 2); s.garra((.1, Y + .07, .0), (.165, Y + .27, -.115), .004, 'he', esc(c, .6), OSSO)
def _turbante(s, c, d, L):
    torno(s, (0, Y + .03, -.012), [(.01, .11), (.07, .1), (.1, .05), (.1, .0)], 'he', c, PANO, 14, 1, 1.06)
    for k in range(5): a = k * 1.25; P = [V(math.sin(a + t * 3.3) * (.108 + .006 * math.sin(t * 9)), Y + .025 + .02 * k * .6 + .05 * math.sin(t * 3.3 + a) * .5, math.cos(a + t * 3.3) * .115 - .012) for t in np.linspace(0, 1, 7)]; [s._tubo(P[i], P[i + 1], .024, .024, 'he', esc(c, .8 + .25 * (k % 2)), PANO, 6) for i in range(6)]
    s.bola((0, Y + .06, .125), .017, 'he', d, CRISTAL, 7, 4); s.pena((0, Y + .07, .12), V(0, .12, -.02), .02, 'he', c, PELO); s.pena((.04, Y - .02, -.1), V(.03, -.26, -.05), .045, 'he', c, PANO); s.pena((-.04, Y - .02, -.1), V(-.03, -.22, -.05), .045, 'he', c, PANO)
def _antena(s, c, d, L): [(s.garra((sg * .04, Y + .08, .05), (sg * .09, Y + .22, .06), .012, 'he', cor('#c0502e', .8), OSSO, V(sg * .02, 0, .02)), s.bola((sg * .09, Y + .22, .06), .026, 'he', cor('#f0e8d0'), LIMO, 8, 5), s.bola((sg * .092, Y + .222, .08), .013, 'he', cor('#0a0a0a'), LIMO, 6, 3)) for sg in (-1, 1)]; torno(s, (0, Y + .03, -.012), [(.01, .115), (.065, .1), (.1, .05), (.112, -.01), (.105, -.02)], 'he', cor('#a8452a', .8), OSSO, 14, 1, 1.1, .05, 9)
def _panela(s, c, d, L):
    torno(s, (0, Y + .03, .0), [(.01, .125), (.085, .122), (.108, .1), (.116, .03), (.119, -.045), (.128, -.05), (.128, -.06), (.116, -.06), (.113, -.04)], 'he', c, METAL, 20, 1, 1.03); torno(s, (0, Y + .154, 0), [(.012, .022), (.02, .02), (.014, .004), (.03, .0)], 'he', d, METAL, 10); 
    for sg in (-1, 1): P = [V(sg * .118, Y + .055, -.035), V(sg * .155, Y + .057, -.03), V(sg * .155, Y + .057, .03), V(sg * .118, Y + .055, .035)]; [s._tubo(P[i], P[i + 1], .008, .008, 'he', d, METAL, 5) for i in range(3)]; s.bola((sg * .122, Y + .055, 0), .012, 'he', d, METAL, 6, 4, (.5, 1, 3))
    n0 = s.semente; s.pinta = lambda P, N, C, M: C * (.5 + .7 * fbm(P * 26, n0)[:, None]) * (1 - .5 * S01((P[:, 1:2] - Y - .1) * 12)) + np.where(fbm(P * 18, n0 + 5)[:, None] > .6, cor('#6a3418') * .5, 0)
def _chaleira(s, c, d, L): torno(s, (0, Y + .0, 0), [(.01, .15), (.07, .14), (.1, .11), (.15, .03), (.165, -.06), (.14, -.11)], 'he', c, METAL, 18); torno(s, (0, Y + .15, 0), [(.03, .0), (.035, .01), (.012, .02), (.02, .04), (.01, .05)], 'he', d, METAL, 10); s.garra((.13, Y - .01, .0), (.3, Y + .13, 0), .045, 'he', c, METAL, V(.02, -.05, 0), 7, 4); P = [V(-.14, Y - .03, 0), V(-.24, Y + .0, 0), V(-.23, Y + .12, 0), V(-.09, Y + .13, 0)]; [s._tubo(P[i], P[i + 1], .014, .014, 'he', d, MADEIRA, 6) for i in range(3)]; [s.bola((sg * .055, Y + .02, .137), .018, 'he', cor('#ffb43c', 1.7), LUZ, 7, 4, (1.2, .7, .5)) for sg in (-1, 1)]; dentes(s, (-.05, Y - .04, .155), (.05, Y - .04, .155), 6, .03, 'he'); s._tubo(V(0, 1.45, 0), V(0, 1.62, 0), .05, .06, 'he', d, METAL, 8)
def corvo(s, L):
    c = cor('#2a3346'); s.k = .04; s.elip((0, Y + .0, -.01), (.092, .1, .115), 'he', c, PELO); s.cone((0, 1.44, -.02), (0, Y - .05, -.01), .06, .07, 'he', c, PELO); s.garra((0, Y - .005, .085), (0, Y - .06, .33), .045, 'he', cor('#a8741c'), OSSO, V(0, .035, .0), 7, 7); s.garra((0, Y - .04, .08), (0, Y - .075, .25), .03, 'he', cor('#7a5214'), OSSO, n=6); [s.bola((sg * .062, Y + .02, .075), .017, 'he', cor('#ffcf4a', 1.6), LUZ, 8, 5, (.7, 1, 1)) for sg in (-1, 1)]; pelo(s, tubo((0, 1.5, -.02), (0, Y + .06, -.04), .075, .09), 90, .1, .024, 'he', cor('#3a4660'), -.5, .5); [s.pena((x, Y + .09, -.02), V(x * .8, .15 - abs(x), -.16), .022, 'he', cor('#1c2434'), PELO, 2) for x in np.linspace(-.05, .05, 6)]; _coroa(s, cor('#d9a441', .8), cor('#ff5a3c'), L)
H_ = dict(palha=_palha, cone=_cone, mago=_mago, cartola=_cartola, pirata=_pirata, viking=_viking, coroa=_coroa, louro=_louro, elmo=_elmo, elmoFechado=_elmof, balde=_balde, abobora=_abobora, capuz=_capuz, capuzFundo=lambda s, c, d, L: _capuz(s, c, d, L, 1), bandana=_bandana, gorro=_gorro, mergulho=_mergulho, gas=_gas, oculos=_oculos, chifres=_chifres, galhada=_galhada, mitra=_mitra, cowboy=_cowboy, quepe=_quepe, boina=_boina, teatro=_teatro, vela=_vela, cobra=_cobra, sapo=_sapo, cubo=_cubo, tv=_tv, flor=_flor, juba=_juba, orelhas=_orelhas, florzinha=_florzinha, pena=_pena, turbante=_turbante, antena=_antena, panela=_panela, chaleira=_chaleira); H_['auréola'] = _aureola
# ================================================================ corpo, roupa e armadura
def medidas(L, id):
    R = np.random.RandomState(zlib.crc32(('m' + id).encode()) & 0x7fffffff); g, m, f = bool(L.get('gordo')), bool(L.get('magro')), id in MULHER; h = bool(L.get('_heroi')); j = lambda a: 1 if h else 1 + (R.rand() - .5) * 2 * a
    return dict(t=(1.3 if g else .84 if m else .9 if f else 1) * j(.06), o=(1.12 if g else .92 if m else .87 if f else 1) * j(.05), b=(1.35 if g else .74 if m else .8 if f else 1) * j(.09), p=(1.28 if g else .78 if m else .95 if f else 1) * j(.08), bar=(1.75 if g else .82 if m else .92 if f else 1) * (1 if h else j(.08)), q=(1.2 if g else .85 if m else 1.08 if f else 1) * j(.05), f=f, g=g, m=m)
FORTE = {'bruto': 1.25, 'ogro': 1.5, 'cavaleiro_rocha': 1.25, 'mestra_cinabrio': 1.05, 'monge_folha': 1.12, 'pilhador': 1.1, 'rufiao': 1.2, 'pilhador_dunas': 1.15, 'cabeca_ferro': 1.15, 'boneco_mecanico': 1.1, 'copia': 1.0, 'quem_e': .7, 'perdidos': .8, 'o_fragil': .75}
def corpo(L, id, base=True):
    s = novo(L, id, 128); M = medidas(L, id); fz = FORTE.get(id, 1); M['b'] *= fz; M['o'] *= fz ** .4; R = s.R; hr = L.get('_heroi'); PL = 12 if hr else {'homem_giz': OSSO, 'estatua_alada': PEDRA, 'escriba': OURO, 'boneco_mecanico': MADEIRA, 'cavaleiro_rocha': PEDRA, 'sapao': LIMO, 'sapo_cruel': LIMO, 'cabeca_vibora': LIMO, 'sem_rosto': OSSO}.get(id, PELE)
    C = lambda k, d='#888888', e=.8: cor(L.get(k) or d, e); pele = cor(L.get('pele') or '#d9a47c'); cam, cal, bot = C('camisa', '#5b7f86'), C('calca', '#4a4038'), C('bota', '#38291f'); man = C('manga', L.get('camisa') or '#5b7f86'); cin = C('cinto', '#7a5230', .7); fri = C('friso', '#d9a441'); robo = L.get('robo'); esq = L.get('esq')
    nu = L.get('camisa') and L.get('camisa') == L.get('pele') or id in ('roda', 'fosso'); trap = id == 'trapos'; bn = L.get('bracoNu'); bracon = bool(bn); calnu = L.get('calca') == L.get('pele') or (L.get('toga') and not L.get('fivelas')); botnu = trap or L.get('bota') in (L.get('pele'), ) or id in ('roda',)
    s.k = .045; s.tris = 1900; t, o, b, p, ba, q = [M[k] for k in ('t', 'o', 'b', 'p', 'bar', 'q')]
    if esq: return osso(s, L, id)
    mt = METAL if robo else PL if nu else PANO; ct = pele if nu else cam; e = 0 if nu else .011
    # tronco
    s.elip((0, 1.285, -.004), (.158 * t * o + e, .165 + e, .102 * t + e), 'to', ct, mt); s.elip((0, 1.385, -.014), (.185 * o + e, .066 + e, .078 * t + e), 'to', ct, mt); s.elip((0, 1.12, .004 + .03 * (ba - 1)), (.126 * ba + e, .15 + e, .09 * ba + e), 'to', ct, mt); s.elip((0, .945, 0), (.142 * q * (ba ** .3) + e, .1 + e, .1 * q * ba ** .4 + e), 'hi', cal if not calnu else (pele if not L.get('saia') else pele), PANO if not calnu else PL); [s.elip((sg * .066 * q, .885, -.042), (.078 * q, .084, .076 * q), 'hi', cal if not calnu else pele, PANO if not calnu else PL) for sg in (-1, 1)]
    if M['f']: [s.elip((sg * .062, 1.3, .066), (.058, .056, .05), 'to', ct, mt, .03) for sg in (-1, 1)]
    else: [s.elip((sg * .072 * o, 1.322, .058 * t), (.076, .052 * min(1.2, fz), .044 * min(1.4, fz * t)), 'to', ct, mt, .025) for sg in (-1, 1)]
    if (nu or trap) and not M['g']: [s.elip((sg * .031, 1.2 - i * .058, .082 * ba), (.029, .026, .018), 'to', ct, mt, .015) for sg in (-1, 1) for i in range(4)]
    [s.cone((sg * .02, 1.49, -.02), (sg * .175 * o, 1.418, -.012), .046 * b ** .4, .04 * b ** .5, 'to', ct if not trap else pele, mt if not trap else PL) for sg in (-1, 1)]
    if L.get('camisa') and not nu and not trap and not L.get('gola'): torno(s, (0, 1.455, -.01), [(.092, -.02), (.076, .012), (.066, .032), (.06, .026)], 'to', esc(cam, 1.15), PANO, 14, 1.02, .92, .05, 4)
    # braços
    for sg, A, F, W in ((-1, 'aR', 'fR', 'we'), (1, 'aL', 'fL', 'hL')):
        bc = cor(bn) if bracon else (pele if trap else man); bm = PL if bracon or trap or nu and not L.get('manga') else METAL if robo else PANO; 
        if nu and not L.get('manga'): bc = pele
        ee = 0 if bm == PL else .01; ab = L.get('antebraco'); s.elip((sg * .213 * o, 1.4, -.004), (.056 * b + ee, .068 + ee, .059 * b + ee), A, bc, bm); s.cone((sg * .22 * o, 1.4, 0), (sg * .232, 1.13, -.004), .047 * b + ee, .037 * b + ee, A, bc, bm); s.elip((sg * .227, 1.255, .014), (.036 * b + ee, .07, .034 * b + ee), A, bc, bm, .03); s.elip((sg * .229, 1.26, -.02), (.034 * b + ee, .085, .03 * b + ee), A, bc, bm, .03)
        lu = L.get('luva'); fc = bc; fm = bm; s.cone((sg * .232, 1.125, -.004), (sg * .247, .865, .012), .04 * b + ee, .0265 * b ** .6 + ee * .8, F, fc, fm); s.elip((sg * .236, 1.05, .002), (.043 * b + ee, .068, .041 * b + ee), F, fc, fm, .03)
        # mãos
        hc = cor(lu, .8) if lu else pele; hm = COURO if lu else PL; gm = L.get('garras'); grd = 1.35 if id in ('ogro', 'bruto') else 1; w = V(sg * .249, .835, .018); s.elip(w + V(0, -.012, 0), (.021 * grd, .044 * grd, .034 * grd), F, hc, hm, .02)
        for i in range(4):
            z = (-.026 + i * .0175) * grd; a = w + V(0, -.045 * grd, z); k = a + V(-sg * .006, -.034 * grd, .004); f = k + V(-sg * .02, -.022 * grd, .004); s._tubo(a, k, .0095 * grd, .0088 * grd, F, hc, hm, 5); s._tubo(k, f, .0088 * grd, .0072 * grd, F, hc, hm, 5)
            if gm or id in ('zumbi', 'desgarrado', 'o_fragil', 'mergulhador_podre'): s.garra(f, f + V(-sg * .02, -.07 if gm else -.025, .02), .007, F, cor(gm) if gm else cor('#2a241c'), OSSO, V(0, 0, .012), 4, 3)
        s._tubo(w + V(-sg * .004, .002, .03), w + V(-sg * .014, -.03, .058), .011 * grd, .0095 * grd, F, hc, hm, 5); s._tubo(w + V(-sg * .014, -.03, .058), w + V(-sg * .022, -.058, .056), .0095 * grd, .0075 * grd, F, hc, hm, 5)
        if lu: torno(s, (sg * .246, .885, .012), [(.036, -.02), (.042, .01), (.047, .035), (.04, .034)], F, esc(hc, .85), COURO, 10)
        elif bm == PANO and not L.get('bracal'): torno(s, (sg * .2475, .875, .012), [(.036, -.012), (.041, -.01), (.041, .012), (.036, .014)], F, esc(bc, .75), PANO, 10)
    # pernas
    for sg, A, F, W in ((-1, 'lR', 'sR', 'pR'), (1, 'lL', 'sL', 'pL')):
        lc = pele if calnu else cal; lm = PL if calnu else METAL if robo else PANO; e = 0 if calnu else .01; s.cone((sg * .09 * q, .86, 0), (sg * .1, .49, .004), .078 * p + e, .05 * p + e, A, lc, lm); s.elip((sg * .1 * q ** .5, .7, .022), (.06 * p + e, .13, .055 * p + e), A, lc, lm, .04); s.elip((sg * .1, .46, .012), (.045 * p + e, .05, .045 * p + e), F, lc, lm, .03); s.cone((sg * .1, .45, 0), (sg * .1, .11, -.008), .044 * p + e, .031 * p ** .6 + e, F, lc, lm); s.elip((sg * .1, .335, -.024), (.044 * p + e, .1, .044 * p + e), F, lc, lm, .03)
        if botnu:
            s.elip((sg * .1, .05, -.02), (.036, .045, .042), W, pele, PL, .03); s.elip((sg * .102, .032, .05), (.043, .03, .085), W, pele, PL, .03); [s.bola((sg * (.1 + .034 * (.9 - i * .42)) * 1, .018 + .004 * (i == 4), .128 - abs(i - 3.4) * .008), .0125 + .004 * (i == 4), W, pele, PL, 6, 4, (1, .85, 1.25)) for i in range(5)]
            if trap: [torno(s, (sg * .1, y, z), [(r, -.018), (r * 1.06, 0), (r, .018)], W if y < .1 else F, esc(cor('#8a7a5c'), .6 + .3 * R.rand()), PANO, 9) for y, z, r in ((.1, -.012, .045), (.135, -.01, .042), (.17, -.01, .044))]
        else:
            alt = .33 if not (L.get('saia') and L.get('toga')) else .16; s.elip((sg * .1, .055, -.018), (.046, .052, .052), W, bot, COURO, .03); s.elip((sg * .102, .044, .055), (.05, .042, .098), W, bot, COURO, .03); s.cone((sg * .1, .1, -.01), (sg * .1, alt, -.012), .045, .06 * p, F, bot, COURO, .02); s.elip((sg * .102, .012, .035), (.054, .014, .118), W, esc(bot, .45), COURO, .008); torno(s, (sg * .1, alt, -.012), [(.052 * p, -.012), (.069 * p, -.01), (.071 * p, .02), (.058 * p, .022)], F, esc(bot, 1.25), COURO, 10); [torno(s, (sg * .1, y, -.01), [(r, -.008), (r + .006, 0), (r, .008)], F, esc(bot, .55), COURO, 9) for y, r in ((.13, .049), (.2, .054))]
    n0 = s.semente; pant = not calnu
    def dd(P):
        x, y, z = P[..., 0], P[..., 1], P[..., 2]; r = (crista(P * V(5, 12, 5) + fbm(P * 4, n0)[..., None] * 2, n0, 2) - .5); f = np.zeros(P.shape[:-1], np.float32); ax = np.abs(x)
        if not nu and not robo: f = np.where((ax < .19) & (y > .98) & (y < 1.42), r * .016, f)
        if pant and not robo: f = np.where((y < .92) & (y > .3) & (ax < .2), r * .018, f)
        if not bracon and not trap and not robo and not nu: f = np.where((ax > .185) & (y > .86) & (y < 1.42), r * .013, f)
        if PL in (PEDRA,): f = f + (voronoi(P * 12, n0)[2] - .5) * .02
        if id == 'mumia' or L.get('mumia'): f = np.abs(np.sin(y * 82 + np.sin(np.arctan2(x, z) * 1.3) * 2.2)) * .011
        if robo: f = -np.clip(.006 - np.abs(((y * 9) % 1) - .5) * .03, 0, .006)
        return f
    s.desl = dd
    vestir(s, L, id, M, C, pele, cam, cal, bot, man, cin, fri, PL, R)
    def pt(P, N, Cx, Mt):
        f = fbm(P * 14, n0)[:, None]; k = .62 + .62 * f; k = k * (1 - .28 * S01((.32 - P[:, 1:2]) * 3.4)); Cx = Cx * np.where((Mt == LUZ)[:, None], 1, k)
        if False: sl = cor(L['listras'], .8); mk = (Mt == PANO) & (np.abs(P[:, 0]) < .2) & (P[:, 1] > .98) & (P[:, 1] < 1.42) & (np.sin(P[:, 1] * 95) > .1); Cx[mk] = sl * k[mk]
        if trap or id in ('zumbi', 'mergulhador_podre', 'o_fragil'): sj = S01((fbm(P * 9, n0 + 4)[:, None] - .5) * 5) * .4; Cx = Cx * (1 - sj)
        if L.get('tinta'):
            for i, cc in enumerate(('#e0463c', '#3f87d9', '#ffc93c', '#7fc48a', '#c07be0')): mk = (ruido(P * 9, n0 + i * 7) > .74) & (Mt == PANO); Cx[mk] = cor(cc)
        if id == 'copia' and True: d1, d2, _ = voronoi(P * 16, n0); Cx[((d2 - d1) < .06) & (Mt != LUZ)] = cor('#ff3a1a') * .8
        if id == 'quem_e': Cx = Cx * .3
        return Cx
    s.pinta = pt; return s
def vestir(s, L, id, M, C, pele, cam, cal, bot, man, cin, fri, PL, R):
    g = L.get; t, o, ba, q, b = M['t'], M['o'], M['bar'], M['q'], M['b']; W = max(.142 * q * ba ** .3, .126 * ba) + .016; ez = .76 if not M['g'] else .84; tx = (.158 * t * o + .016); tz = .102 * t + .016; trap = id == 'trapos'; robo = g('robo')
    # cinto
    s.marg = .006 if not trap else .002
    if not robo or g('cinto'): faixa_(s, 1.0, W, .022 if not trap else .013, 'hi', cin, COURO, ez); (s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, 1.0], [0, 0, 1, W * ez + .012], [0, 0, 0, 1]]), (.026, .022, .006), 'hi', cor(g('fivela') or '#b88a3a', .8), METAL, .3) if not trap else s.pena((.05, 1.0, W * ez), V(.03, -.17, .03), .014, 'hi', cin, PANO))
    if g('fivela') and g('_ac'): s.bola((0, 1.0, W * ez + .012), .05, 'hi', cor(g('fivela')), OURO, 12, 5, (1.2, 1, .25))
    if trap: # só panos rasgados na cintura e uma tira no peito
        tr = C('saia', '#94835f', .7); [trapo(s, (0, 1.0, 0), W * .98, W * 1.25, h, n, 'hi', esc(tr, k), PANO, seg=4, rasg=.35) for h, n, k in ((.3, 13, 1), (.24, 9, .7))]
        for i in range(len(s.det) - 22, len(s.det)): d = list(s.det[i]); d[2] = pesos_perna; d[0][:, 2] *= .82; s.det[i] = tuple(d)
        s.marg = .006; cinta(s, tx, tz, cor('#7a6a4c', .8), .024, 1); faixa_(s, .92, .031, .022, 'fL', cor('#8a7a5c', .6), PANO, 1, 9, (.2445, .01)); faixa_(s, .96, .033, .016, 'fL', cor('#8a7a5c', .5), PANO, 1, 9, (.243, .008)); return
    # saia, robe, tiras
    s.marg = .008
    if g('robe'):
        rc = C('robe'); bar = cor(g('robeBarra'), .8) if g('robeBarra') else esc(rc, .7); k = 1.12 if M['g'] else 1; torno(s, (0, 0, 0), [(W * .99, 1.0), (W * 1.08, .9), (W * 1.22 * k, .7), (W * 1.42 * k, .45), (W * 1.62 * k, .2), (W * 1.72 * k, .09), (W * 1.74 * k, .05)], pesos_perna, rc, PANO, 28, 1, .84, .09, 7, bar); torno(s, (0, 0, 0), [(W * 1.7, .05), (W * 1.3, .4), (W, .8)], pesos_perna, esc(rc, .35), PANO, 20, 1, .84, .06, 7); pano(s, [[(x * (1 + .5 * j / 5), 1.0 - j * .17, (W * (1.0 + .125 * j) + .012) * .84 + .006 - abs(x) * .25) for x in (-.055, -.02, .02, .055)] for j in range(6)], pesos_perna, bar, PANO)
        torno(s, (0, 0, 0), [(tx * 1.0, 1.36), (tx * 1.03, 1.25), (tx * .98, 1.12), (W * 1.0, 1.0)], 'to', rc, PANO, 20, 1, tz / tx * 1.03, .03, 7); [s._tubo(V(sg * .045, 1.44, .07), V(0, 1.2, tz * 1.1), .012, .012, 'to', bar, PANO, 5) for sg in (-1, 1)]
    if g('saia'):
        sc = C('saia'); lg = .52 if id in MULHER or g('toga') else .6; lg = .16 if id in ('candela', 'alinhavo', 'vovo') else lg; fr = cor(g('saiaFriso'), .8) if g('saiaFriso') else esc(sc, .75); torno(s, (0, 0, 0), [(W * .99, 1.0), (W * 1.12, .9), (W * 1.24, .5 * (1 + lg)), (W * 1.36, lg + .08), (W * 1.4, lg)], pesos_perna, sc, PANO, 26, 1, .84, .11, 9, fr); torno(s, (0, 0, 0), [(W * 1.36, lg), (W, .85)], pesos_perna, esc(sc, .35), PANO, 18, 1, .84, .09, 9)
    s.marg = .014
    if g('tiras'): tiras(s, .985, .66, W * 1.02, 13, pesos_perna, [C('tiras'), fri], COURO, .84, .86); torno(s, (0, .985, 0), [(W * 1.0, -.02), (W * 1.06, -.018), (W * 1.06, .012), (W, .014)], 'hi', esc(C('tiras'), .6), COURO, 18, 1, .84)
    if g('pele2'): pelo(s, tubo((0, .98, 0), (0, .84, 0), W * .95, W * 1.05), 70, .2, .035, pesos_perna, C('pele2'), 0, 1.1)
    if g('fraque'): fc = C('fraque'); [pano(s, [[(sg * (.012 + .055 * i * (1 + .1 * j)), 1.02 - j * .14, -(W * ez + .012 + .012 * j) + (.055 * i) ** 2 * 6 + .006 * math.sin(i * 2 + j)) for i in range(4)] for j in range(5)], pesos_perna, fc, PANO, esc(fc, .7)) for sg in (-1, 1)]; [pano(s, [[(sg * (.05 + .035 * i), y, tz * k + .014 - (.05 + .035 * i) ** 2 * 1.4) for i in range(4)] for y, k in ((1.42, .78), (1.3, 1.02), (1.15, .98), (1.02, .92))], 'to', fc, PANO) for sg in (-1, 1)]; torno(s, (0, 1.45, -.01), [(.1, -.02), (.09, .03), (.105, .045), (.118, .0)], 'to', esc(fc, .85), PANO, 12, 1, .85, ang=4.4, ini=.95)
    # colete, peitoral, placas
    s.marg = .009
    if g('listras') and not robo:
        for y in np.linspace(1.05, 1.4, 5): torno(s, (0, y, 0), [(.08, -.019), (.08, .019)], 'to', C('listras'), PANO, 26, 1, .7)
    if robo:
        rc = C('camisa'); s.marg = .016; torno(s, (0, 0, 0), [(.1, 1.435), (.17, 1.41), (.19, 1.34), (.19 * ba ** .4, 1.2), (.175 * ba ** .5, 1.06), (.15 * ba ** .5, 1.02)], pesos_tronco, rc, METAL, 18, 1, .78); s.marg = .02; [torno(s, (0, y, 0), [(.1, -.008), (.1, .008)], 'to', esc(rc, .5), METAL, 20, 1, .75) for y in (1.1, 1.36)]; s.marg = .014; [placa(s, (sg * .1, .69, .0), (.06, .15, .06), (-180, 180), (-50, 50), A, esc(cal, 1.1), METAL, 10, 3) for sg, A in ((-1, 'lR'), (1, 'lL'))]; [placa(s, (sg * .1, .28, -.005), (.045, .16, .05), (-180, 180), (-50, 50), A, esc(cal, 1.2), METAL, 10, 3) for sg, A in ((-1, 'sR'), (1, 'sL'))]; [placa(s, (sg * .226, 1.26, 0), (.04, .1, .045), (-180, 180), (-55, 55), A, esc(man, 1.1), METAL, 9, 3) for sg, A in ((-1, 'aR'), (1, 'aL'))]
    if g('colete'): cc = C('colete'); [placa(s, (0, 1.22, -.002), (tx * 1.06, .3 * 1.0, tz * 1.14), (18, 176) if sg > 0 else (-176, -18), (-46, 44), pesos_tronco, cc, COURO, 9, 6, esc(cc, .6), 0, .006) for sg in (-1, 1)]; [s.bola((.035, 1.12 + i * .065, tz * 1.13), .0065, 'to', cor('#a8802a'), METAL, 5, 3) for i in range(4)]
    s.marg = .015
    if g('peito'):
        pc = C('peito'); tec = id in ('mordomo', 'terno', 'conde', 'recital', 'mercenario', 'tatico', 'mercenario_ini', 'falso_crente'); mm = PANO if tec and id not in ('mercenario', 'tatico', 'mercenario_ini') else COURO if tec or id == 'bruto' else METAL
        if mm == PANO: placa(s, (0, 1.24, 0), (tx * .98, .25, tz * 1.1), (-34, 34), (-55, 48), 'to', pc, PANO, 6, 5, esc(pc, .8), 0, .004); [s.bola((0, 1.1 + i * .07, tz * 1.12), .007, 'to', fri, METAL, 5, 3) for i in range(5)]
        else:
            placa(s, (0, 1.29, -.002), (tx * 1.1, .155, tz * 1.2), (-98, 98), (-50, 50), 'to', pc, mm, 12, 6, fri if mm == METAL else esc(pc, .6), .018 if mm == METAL else 0); placa(s, (0, 1.29, -.002), (tx * 1.09, .155, tz * 1.2), (92, 268), (-50, 50), 'to', esc(pc, .9), mm, 10, 5, fri if mm == METAL else esc(pc, .6)); [placa(s, (0, 1.125 - i * .042, 0), (tx * (1.02 - .02 * i) * ba ** .4, .06, tz * 1.12 * ba ** .4), (-110, 110), (-28, 34), pesos_tronco, esc(pc, .85 - .08 * i), mm, 10, 2, None, .01) for i in range(3)]; [s.garra((sg * .1, 1.43, .055), (sg * .12, 1.43, -.075), .016, 'to', cor('#4a3424'), COURO, V(0, .035, 0), 5, 4) for sg in (-1, 1)]
            if mm == METAL and id not in ('cavaleiro_magma',): s.bola((0, 1.335, tz * 1.2 + .012), .024, 'to', fri, OURO if fri[0] > fri[2] else METAL, 8, 4, (1, 1.2, .4))
            if id in ('mercenario', 'tatico', 'mercenario_ini'): [s.bloco(np.array([[1, 0, 0, x], [0, 1, 0, y], [0, 0, 1, tz * 1.2 + .012], [0, 0, 0, 1]]), (.03, .036, .016), 'to', esc(pc, .7), COURO, .25, 1.05) for x in (-.08, 0, .08) for y in (1.16, 1.27)]
    s.marg = .016
    if g('placas'):
        pc = C('placas'); mm = MADEIRA if id == 'cavaleiro_tosco' else PEDRA if id == 'cavaleiro_rocha' else OSSO if id in ('cabeca_vibora', 'carapaca', 'casca') else METAL
        for i in range(6): y = 1.385 - i * .064; k = 1.12 - .02 * i if i < 4 else 1.06; [placa(s, (0, y, -.002), (tx * k * (ba ** .4 if i > 2 else 1), .05, tz * (k + .08) * (ba ** .4 if i > 2 else 1)), (a, a + 172), (-52, 40), pesos_tronco, esc(pc, 1 - .07 * (i % 2)), mm, 9, 2, fri, .008) for a in (-86, 94)]
        if mm == METAL: [s._tubo(V(x, 1.385 - i * .064 - .03, tz * 1.2 - abs(x) * .4), V(x, 1.385 - i * .064 - .055, tz * 1.2 - abs(x) * .4), .005, .005, 'to', fri, PANO, 4) for i in range(5) for x in (-.09, -.03, .03, .09)]
    s.marg = 0
    if robo: [s._tubo(V(sg * x, 1.415 if y > 1.2 else y, 0), V(sg * (x + .03), 1.415 if y > 1.2 else y, 0), r, r, n1 + ('R' if sg < 0 else 'L'), cor('#4a4e52'), METAL, 9) for sg in (-1, 1) for x, y, r, n1 in ((.2, 1.41, .06, 'a'), (.215, 1.118, .045, 'f'), (.09, .465, .055, 's'))]; tz += .03 * ba ** .5; s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, 1.28], [0, 0, 1, tz * 1.08], [0, 0, 0, 1]]), (.1, .075, .016), 'to', cor('#2a3034'), METAL, .2); [s.bola((x, 1.3, tz * 1.08 + .02), .02, 'to', c * 1.7, LUZ, 7, 3) for x, c in ((-.05, cor(g('luz') or '#7fe3e2')), (.05, cor('#ffb43c')))]; [s.bola((x, 1.235, tz * 1.08 + .018), .008, 'to', cor('#a8802a'), METAL, 5, 3) for x in np.linspace(-.07, .07, 6)]
    s.marg = .02 if g('colete') or g('peito') else .013
    if g('gravata'): gc = C('gravata'); s.malha([V(-.016, 1.44, .068), V(.016, 1.44, .068), V(.026, 1.18, tz * 1.12 + .004), V(0, 1.14, tz * 1.12 + .004), V(-.026, 1.18, tz * 1.12 + .004)], [(0, 4, 3, 2, 1)], 'to', gc, PANO, True, V(0, .1, 1)); s.bola((0, 1.45, .07), .015, 'to', esc(gc, .8), PANO, 6, 4)
    if g('borboleta'): [s.garra((0, 1.45, .072), (sg * .055, 1.45, .07), .022, 'to', C('borboleta'), PANO, n=4, seg=1) for sg in (-1, 1)]; [s.malha([V(0, 1.45, .078), V(sg * .05, 1.475, .07), V(sg * .05, 1.425, .07)], [(0, 1, 2) if sg < 0 else (0, 2, 1)], 'to', C('borboleta'), PANO, True, V(0, 0, 1)) for sg in (-1, 1)]
    s.marg = .012
    if g('botoes'): [s.bola((.006, 1.06 + i * .075, tz * 1.1 + .006 * (ba > 1.3) * 6), .0095, 'to', C('botoes'), METAL, 6, 3, (1, 1, .5)) for i in range(5)]
    if g('losango'): s.malha([V(0, 1.37, tz * 1.12), V(-.06, 1.29, tz * 1.12), V(0, 1.21, tz * 1.14), V(.06, 1.29, tz * 1.12)], [(0, 1, 2, 3)], 'to', C('losango'), PANO if not g('peito') else CRISTAL, True, V(0, .1, 1))
    s.marg = .02 if g('peito') or g('robe') else .012
    if g('sol'): s.bola((0, 1.3, tz * 1.12), .038, 'to', cor(g('sol'), 1.2), OURO, 12, 4, (1, 1, .3)); [s.garra((math.cos(a) * .042, 1.3 + math.sin(a) * .042, tz * 1.12), (math.cos(a) * .082, 1.3 + math.sin(a) * .082, tz * 1.08), .01, 'to', cor(g('sol')), OURO, n=4, seg=1) for a in np.arange(10) * .628]
    s.marg = 0
    if g('engrenagem'): v0 = len(s.det); roda(s, (0, 0, 0), .055, 1, 'to', C('engrenagem')); 
    if g('engrenagem'):
        for i in range(v0, len(s.det)): d = s.det[i][0].copy(); s.det[i][0][:] = np.stack([d[:, 2] - .06, d[:, 1] + 1.3, d[:, 0] * .4 + tz * 1.12], 1)
    s.marg = .02
    if g('avental'): ac = C('avental'); pano(s, [[(x * (.6 + .4 * min(1, j / 2)), y, tz * k + .014 - (x * .9) ** 2 * 1.5) for x in (-.13, -.07, 0, .07, .13)] for j, (y, k) in enumerate(((1.36, 1.1), (1.22, 1.12), (1.05, 1.02 * ba), (.98, 1.02 * ba)))], 'to', ac, COURO if id in ('tiao', 'minerador_louco') else PANO); pano(s, [[(x * (1 + .12 * j), .99 - j * .13, W * ez + .02 + .016 * j - (x * .9) ** 2 * 1.4 + .006 * math.sin(x * 40 + j)) for x in (-.13, -.07, 0, .07, .13)] for j in range(4)], pesos_perna, ac, COURO if id in ('tiao', 'minerador_louco') else PANO, esc(ac, .8)); [s._tubo(V(sg * .075, 1.36, tz * 1.08), V(sg * .05, 1.47, .02), .006, .006, 'to', esc(ac, .7), COURO, 4) for sg in (-1, 1)]
    s.marg = .012
    if g('toga'):
        tc = C('toga'); P = lambda u, r: V(math.sin(u) * tx * r, 1.24 + math.sin(u + .25) * .19, math.cos(u) * tz * r)
        for j in range(4): vs = []; n = 18; [vs.extend([P(i / n * 6.283, 1.12) + V(0, .1 - j * .05, 0), P(i / n * 6.283, 1.2) + V(0, .075 - j * .05, 0), P(i / n * 6.283, 1.12) + V(0, .045 - j * .05, 0)]) for i in range(n)]; s.malha(vs, [(i * 3 + k, ((i + 1) % n) * 3 + k, ((i + 1) % n) * 3 + k + 1, i * 3 + k + 1) for i in range(n) for k in (0, 1)], 'to', fri if j == 0 else esc(tc, .85 + .1 * (j % 2)), PANO)
        s.elip((.17, 1.44, -.01), (.07, .035, .085), 'to', tc, PANO, .02); s.bola((.13, 1.44, .07), .02, 'to', fri, OURO, 7, 4)
    # ombros
    s.marg = 0; s.g = OMBRO
    if g('ombro'): ombreiras(s, C('ombro'), g('ombroTipo'), fri, o * (1.1 if M['g'] else 1), b, R, id)
    s.g = 0
    if g('gola'): gc = C('gola'); torno(s, (0, 1.44, -.015), [(.075, .0), (.1, .04), (.15, .11), (.142, .11), (.09, .035)], 'to', gc, PANO, 16, 1, .95, .03, 5, None, 0, 4.4, .94) if id not in ('palhaco_eletrico', 'bufao', 'mentiroso', 'boi') else [s.pena((math.sin(a) * .07, 1.475, math.cos(a) * .065 - .01), V(math.sin(a) * .12, -.045 + .02 * (i % 2), math.cos(a) * .12), .036, 'to', gc if i % 2 else esc(gc, .7), PANO, 1, V(math.sin(a) * .4, 1, math.cos(a) * .4)) for i, a in enumerate(np.arange(16) * .3927)]
    if g('golaPele'): gc = C('golaPele'); s.elip((0, 1.455, -.02), (.16 * o, .036, .1), 'to', esc(gc, .7), PELO, .03); pelo(s, tubo((0, 1.43, -.015), (0, 1.48, -.015), .13 * o, .1), 80, .1, .026, 'to', gc, 0, .4)
    if g('cachecol'): lenco(s, C('cachecol'), cor(g('cachecol2') or g('cachecol'), .8), not g('semPonta'))
    s.marg = .026 if g('peito') or g('placas') or g('robe') else .014 if not g('colete') else .02
    if g('bandoleira'): cinta(s, tx, tz, C('bandoleira'), .026, 1); [s._tubo(V(-.09 + i * .034, 1.36 - i * .046, tz * 1.14 - abs(-.09 + i * .034) * .3 + .012), V(-.075 + i * .034, 1.385 - i * .046, tz * 1.14 - abs(-.09 + i * .034) * .3 + .012), .007, .007, 'to', cor('#b8862a'), OURO, 5) for i in range(6)]; s.bloco(np.array([[.8, -.6, 0, .1], [.6, .8, 0, 1.12], [0, 0, 1, tz * 1.08], [0, 0, 0, 1]]), (.035, .04, .02), 'to', esc(C('bandoleira'), .8), COURO, .25)
    s.marg = 0
    if g('bolsas'): [bolsa(s, V(sg * W * .92, .95, z), .038, 'hi', C('bolsas')) for sg, z in ((-1, .03), (1, .03), (1, -.055))]
    s.marg = .013
    if g('faixa'): fc = C('faixa'); torno(s, (0, 1.015, 0), [(W * 1.0, -.045), (W * 1.06, -.03), (W * 1.04, 0), (W * 1.07, .03), (W * 1.0, .045)], 'hi', fc, PANO, 18, 1, ez, .02, 5); [s.malha([V(x, 1.0, W * .8 * ez + .03), V(x + .045, 1.0, W * .8 * ez + .03), V(x + .06 + d, .8, W * ez + .02), V(x + d, .78, W * ez + .02)], [(0, 3, 2, 1)], pesos_perna, esc(fc, k), PANO, True, V(0, .1, 1)) for x, d, k in ((.07, .02, 1), (.1, .035, .75))]
    s.marg = .006
    if g('bracal'): [bracal(s, sg, C('bracal'), b, METAL if C('bracal').max() - C('bracal').min() < .2 or id in ('meiodia', 'cardeal', 'mecha', 'laqueada', 'malaquita', 'cavaleiro_dourado', 'elite') else COURO, fri) for sg in (-1, 1)]
    if g('manguito'): [torno(s, (sg * .243, .93, .01), [(.05, .09), (.062, .03), (.075, -.05), (.066, -.05), (.05, .02)], 'fR' if sg < 0 else 'fL', C('manguito'), PANO, 12, dob=.04, nd=4) for sg in (-1, 1)]
    if g('mangaLarga'): mc = C('mangaLarga'); [torno(s, (sg * .238, 1.0, .0), [(.05 * b + .012, .14), (.06, .08), (.085, -.03), (.12, -.15), (.128, -.2), (.118, -.2), (.06, -.02)], 'fR' if sg < 0 else 'fL', mc, PANO, 14, .82, 1.1, .08, 4) for sg in (-1, 1)]
    if g('placaBraco'): [[placa(s, (sg * .226, 1.27 - i * .06, 0), (.056 * b + .012, .055, .062 * b + .012), (sg * 90 - 95, sg * 90 + 95), (-40, 42), 'aR' if sg < 0 else 'aL', esc(C('placaBraco'), 1 - .08 * i), METAL, 6, 2, fri) for i in range(3)] for sg in (-1, 1)]
    for sg, A, F, Pe in ((-1, 'lR', 'sR', 'pR'), (1, 'lL', 'sL', 'pL')):
        pr = M['p']
        if g('coxa'): placa(s, (sg * .098, .69, .008), (.072 * pr + .014, .17, .078 * pr + .014), (-95 + sg * 20, 95 + sg * 20), (-50, 50), A, C('coxa'), METAL if id not in ('bufao', 'mentiroso', 'retalhos') else PANO, 7, 4, fri if id not in ('bufao', 'mentiroso', 'retalhos') else None)
        if g('joelho') or (g('greva') and not g('robe')): kc = C('joelho', g('greva') or '#888888'); placa(s, (sg * .1, .47, .012), (.054 * pr + .012, .062, .058 * pr + .014), (-85, 85), (-60, 60), F, kc, METAL if kc.mean() > .06 else COURO, 6, 4, fri if g('greva') else None, .014)
        if g('greva'): placa(s, (sg * .1, .27, -.005), (.056 * pr + .012, .2, .062 * pr + .012), (-100, 100), (-48, 46), F, C('greva'), METAL if id != 'cavaleiro_rocha' else PEDRA, 7, 5, fri, .012); placa(s, (sg * .1, .035, .04), (.058, .055, .115), (-90, 90), (4, 82), Pe, C('greva'), METAL, 6, 3, fri)
        if g('robo'): placa(s, (sg * .1, .04, .04), (.064, .07, .125), (-180, 180), (0, 82), Pe, C('bota'), METAL, 10, 3)
        if g('fivelas'): fivela_bota(s, sg, C('fivelas'))
    s.marg = 0
    # costas e bolsos
    if g('mochila'): mochila(s, C('mochila'))
    if g('tanque'): [(torno(s, (sg * .068, 1.24, -tz - .075), [(.01, .17), (.045, .155), (.06, .12), (.06, -.12), (.045, -.155), (.01, -.17)], 'to', C('tanque'), METAL, 10), s._tubo(V(sg * .068, 1.41, -tz - .075), V(sg * .068, 1.45, -tz - .06), .014, .012, 'to', cor('#b8862a'), METAL, 6)) for sg in (-1, 1)]; s.fio([V(.068, 1.45, -tz - .06), V(.16, 1.5, -.08), V(.09, 1.52, .06)], [.014] * 3, 'to', cor('#2a2622'), COURO)
    if g('aljava'): aljava(s, C('aljava'), tz)
    if g('caldeira'): caldeira(s, C('caldeira'), tz)
    if g('escudoCostas'): escudo(s, V(0, 1.24, -tz - .05), C('escudoCostas'), fri, 'to', -1, .9)
    if g('casco'): casco(s, C('casco'), tz)
    if g('corrente'): cc = g('corrente'); elos(s, V(-.13 * o, 1.42, .05), V(.13, 1.42, .05), 10, 'to', cc, .02); [elos(s, V(-.15, 1.34, tz), V(.12, 1.08, tz * 1.05), 13, 'to', cc, .021)] if id in ('carcereiro', 'fosso', 'sineiro', 'magoa', 'cabeca_ferro') else 0
    if g('chaves'): torno(s, (-W * .8, .93, W * .5), [(.028, 0), (.032, .003), (.028, .006)], 'hi', cor('#a8802a'), METAL, 10); [(s._tubo(V(-W * .8 + (i - 1.5) * .014, .92, W * .52), V(-W * .8 + (i - 1.5) * .024, .83, W * .55), .0055, .0055, 'hi', cor('#b8902a', .7 + .2 * i), METAL, 4), s.bloco(np.array([[1, 0, 0, -W * .8 + (i - 1.5) * .024 + .008], [0, 1, 0, .84], [0, 0, 1, W * .55], [0, 0, 0, 1]]), (.01, .008, .003), 'hi', cor('#b8902a', .7 + .2 * i))) for i in range(4)]
    s.marg = .005
    if g('remendos'): rc = C('remendos'); [s.malha([V(x, y, z), V(x + w, y + .008, z), V(x + w - .006, y - w, z), V(x + .004, y - w - .005, z)], [(0, 3, 2, 1)], osso_, esc(rc, .6 + .5 * R.rand()), PANO, True, V(0, 0, 1)) for x, y, w, z, osso_ in ((-.1, 1.34, .06, tz * 1.08, 'to'), (.03, 1.18, .07, tz * 1.1, 'to'), (.075, .66, .05, .082, 'lL'), (-.125, .42, .045, .072, 'sR'))]
    s.marg = .008
    if g('trapo'): tc = cor(g('trapo') if isinstance(g('trapo'), str) else g('camisa') or '#6a5a44', .6); trapo(s, (0, 1.38, 0), tx * .95, tx * 1.2, .42, 12, 'to', tc, seg=4, rasg=.6); trapo(s, (0, 1.0, 0), W * 1.0, W * 1.3, .5, 13, pesos_perna, esc(tc, .8), seg=4, rasg=.6)
    s.marg = 0
    if g('folhas'): fc = C('folhas'); pal = id in ('espantalho_vivo', 'espantalho'); [pelo(s, tubo(A, B, r, r2), n, .13 if pal else .1, .012 if pal else .026, os_, fc, 0, .8 if pal else .3) for A, B, r, r2, n, os_ in (((0, 1.4, 0), (0, 1.46, 0), .11, .08, 34, 'to'), ((-.24, .92, 0), (-.247, .88, 0), .035, .04, 18, 'fR'), ((.24, .92, 0), (.247, .88, 0), .035, .04, 18, 'fL'), ((0, 1.0, 0), (0, .95, 0), W * .95, W, 40, 'hi'))]; [s.pena(V((R.rand() - .5) * .28, 1.05 + R.rand() * .32, tz * 1.06), V(R.normal() * .04, -.05, .03), .022, 'to', esc(fc, .5 + .7 * R.rand()), PELO) for _ in range(0 if pal else 16)]
    if g('fogo'): fo = cor(g('fogo'), 1.6); [s.garra((math.sin(a) * W * 1.7, .1, math.cos(a) * W * 1.4), (math.sin(a) * W * 1.75, .26 + .1 * R.rand(), math.cos(a) * W * 1.4), .026, pesos_perna, fo, LUZ, V(.02, 0, 0), 4, 3) for a in np.arange(9) * .7] if g('robe') else [s._tubo(V(x, y, tz * 1.22), V(x + dx, y - .07, tz * 1.22), .008, .003, 'to', fo, LUZ, 4) for x, y, dx in ((-.07, 1.38, .03), (.04, 1.35, -.03), (-.02, 1.27, .04), (.09, 1.26, -.02), (-.1, 1.22, .02))]; s.bola((0, 1.32, tz * 1.2), .025, 'to', fo, LUZ, 7, 4)
    if g('gelo'): [s.garra((math.sin(a) * .13, 1.46, math.cos(a) * .09 - .02), (math.sin(a) * .24, 1.56 + .06 * R.rand(), math.cos(a) * .16 - .04), .018, 'to', C('gelo', e=1), CRISTAL, n=6, seg=2) for a in np.linspace(1.2, 5.1, 9)]; [s.garra((math.sin(a) * W * 1.7, .1, math.cos(a) * W * 1.4), (math.sin(a) * W * 1.7, -.0, math.cos(a) * W * 1.42), .012, pesos_perna, C('gelo'), CRISTAL, n=4, seg=1) for a in np.arange(14) * .45]
    if g('mumia'): [s.pena(p, V(R.normal() * .05, -.2 - .1 * R.rand(), -.03), .02, os_, cor('#a89468', .7), PANO) for p, os_ in ((V(.22, 1.1, -.03), 'fL'), (V(-.24, .92, 0), 'fR'), (V(.1, 1.0, -.1), 'hi'), (V(-.08, .98, .1), 'hi'), (V(.1, .4, -.05), 'sL'), (V(-.05, 1.3, -.11), 'to'))]
    if g('pelo'): pc = C('pelo'); [pelo(s, tubo((sg * .1, .32, -.01), (sg * .1, .35, -.01), .062, .066), 20, .09, .022, 'sR' if sg < 0 else 'sL', pc, 0, .7) for sg in (-1, 1)]; [pelo(s, tubo((sg * .245, .9, .01), (sg * .245, .93, .01), .035, .038), 12, .06, .018, 'fR' if sg < 0 else 'fL', pc, 0, .7) for sg in (-1, 1)]
    if g('presas') and id == 'conde': 0
    if g('lanterna'): lampiao(s, V(W * 1.12, .9, .03))
    if g('broche'): s.bola((-.09, 1.37, tz * 1.08), .02, 'to', cor(g('broche'), 1.1), OURO, 8, 4, (1, 1, .4))
    s.marg = .018 if not g('robe') else .024
    if g('amuleto'): amuleto(s, cor(g('amuleto'), 1.2), tz)
    s.marg = 0
    if g('dentes'): [s.garra((x, 1.43 - .02 * math.cos(x * 14), .078 - abs(x) * .3), (x * 1.05, 1.375 - .02 * math.cos(x * 14), .098 - abs(x) * .25), .0085, 'to', C('dentes'), OSSO, n=4, seg=2) for x in np.linspace(-.07, .07, 7)]
    if g('anel') and False: 0
    if g('garras') and id == 'cabeca_ferro': 0
    if g('escudo'): escudo(s, V(.315, .97, .03), C('escudo'), fri, 'fL', 0, 1)
    if g('rabo'): rabo(s, C('rabo'), g('rabo') if id == 'cabeca_vibora' else None)
    s.g = CAPA; s.marg = .02 if not (g('peito') or g('placas')) else .034
    if g('capa'): capa(s, L, id, C('capa'))
    s.g = 0; s.marg = 0
    if g('asas'): asas(s, cor(g('asas'), .8), cor(g('asas2') or g('asas'), .8), g('asaTipo'))
    if id == 'cavaleiro_vela': [s.garra((sg * .2, 1.46, 0), (sg * .23, 1.32, .06), .03, 'aR' if sg < 0 else 'aL', cor('#e8dcb0'), LIMO) for sg in (-1, 1)]
    if id == 'cavaleiro_vazio': [s.pena((math.sin(a) * .06, 1.47, math.cos(a) * .06), V(math.sin(a) * .05, .12, math.cos(a) * .05), .03, 'to', cor('#b050ff', 1.4), LUZ) for a in np.arange(6)]
    if id == 'quem_e': [s.garra((sg * .249, .8, .03 - i * .012), (sg * .26, .55 + .03 * i, .05), .008, 'fR' if sg < 0 else 'fL', cor('#050407'), OSSO, V(0, 0, .03), 4, 4) for sg in (-1, 1) for i in range(4)]
    if id == 'cara_graveto': [s.garra(p, q, .022, os_, cor('#4a3420'), MADEIRA, n=5) for p, q, os_ in (((.15, 1.42, -.05), (.34, 1.66, -.16), 'to'), ((-.13, 1.42, -.06), (-.3, 1.7, -.1), 'to'), ((.02, 1.36, -.1), (.08, 1.6, -.3), 'to'), ((.24, 1.1, -.03), (.36, 1.16, -.16), 'fL'), ((-.24, 1.1, -.03), (-.34, 1.2, -.18), 'fR'))]
def cinta(s, tx, tz, cr, w, lado):
    n = 20; vs = []
    for i in range(n): a = i / n * 6.283; y = 1.235 + math.sin(a) * .185 * lado * -1; u = V(math.sin(a) * tx * 1.09, y, math.cos(a) * tz * 1.16); vs += [u + V(0, w * .8, 0), u * V(1.03, 1, 1.03), u - V(0, w * .8, 0)]
    s.malha(vs, [(i * 3 + k, ((i + 1) % n) * 3 + k, ((i + 1) % n) * 3 + k + 1, i * 3 + k + 1) for i in range(n) for k in (0, 1)], 'to', cr, COURO)
def bolsa(s, p, r, osso, cr): s.bloco(np.array([[1, 0, 0, p[0]], [0, 1, 0, p[1]], [0, 0, 1, p[2]], [0, 0, 0, 1]]), (r * .75, r * 1.1, r), osso, cr, COURO, .35); s.bloco(np.array([[1, 0, 0, p[0]], [0, 1, 0, p[1] + r * .7], [0, 0, 1, p[2]], [0, 0, 0, 1]]), (r * .85, r * .45, r * 1.1), osso, esc(cr, .75), COURO, .3); s.bola(p + V(np.sign(p[0]) * r * .85, r * .35, 0), r * .16, osso, cor('#a8802a'), METAL, 5, 3)
def bracal(s, sg, cr, b, m, fri): F = 'fR' if sg < 0 else 'fL'; r = .04 * b + .012; torno(s, (sg * .241, .985, .006), [(r * 1.02, .09), (r * 1.14, .088), (r * 1.08, .03), (r * .92, -.07), (r * .98, -.085), (r * .82, -.086)], F, cr, m, 12); [torno(s, (sg * (.241 + .003 * k), .985 + y, .006), [(rr, -.006), (rr + .005, 0), (rr, .006)], F, fri if m == METAL else esc(cr, .5), m, 12) for k, y, rr in ((0, .06, r * 1.12), (1, -.05, r * .97))]
def ombreiras(s, c, tipo, fri, o, b, R, id):
    for sg in (-1, 1):
        x = sg * (.2 * o + .012 * b); w = pesos_ombro(sg); A = 'aR' if sg < 0 else 'aL'
        if tipo == 'pele': s.bola((x, 1.43, -.005), .075, w, esc(c, .5), PELO, 9, 5, (1.05, .6, 1.15)); [s.pena(V(x, 1.44, -.005) + V(math.sin(a) * e, .3, math.cos(a) * e) * .07, V(sg * .05 + math.sin(a) * .06, -.1 - .04 * R.rand(), math.cos(a) * .06), .028, w, esc(c, .6 + .7 * R.rand()), PELO, 1, V(math.sin(a), .8, math.cos(a))) for a in R.rand(34) * 6.28 for e in (.4 + .6 * R.rand(),)]
        elif tipo == 'folha': [s.pena(V(x, 1.45 - .01 * k, 0) + V(math.sin(a) * .04, 0, math.cos(a) * .05), V(sg * .07 + math.sin(a) * .05, -.05 - .025 * k, math.cos(a) * .08), .034, w, esc(c, .5 + .8 * R.rand()), PELO, 1, V(sg * .5, .8, math.cos(a) * .4)) for k in range(3) for a in np.arange(7) * .9]
        elif tipo == 'cristal': [s.garra((x + math.sin(a) * .03, 1.42, math.cos(a) * .04), (x + sg * .06 + math.sin(a) * .06, 1.53 + .09 * R.rand(), math.cos(a) * .1), .022, w, esc(c, .8 + .7 * R.rand()), CRISTAL, n=6, seg=2) for a in np.arange(7) * .9]; placa(s, (x, 1.41, 0), (.078, .06, .085), (sg * 90 - 120, sg * 90 + 120), (-10, 80), w, esc(c, .6), METAL, 9, 3)
        else:
            G = 1.32 if tipo == 'grande' else 1.05; m = COURO if id in ('bruto',) else PEDRA if id == 'cavaleiro_rocha' else OSSO if id == 'carapaca' else METAL
            placa(s, (x, 1.4, 0), (.084 * G, .078 * G, .092 * G), (sg * 90 - 125, sg * 90 + 125), (2, 84), w, c, m, 10, 4, fri if m == METAL else None, 0, .012); [placa(s, (x + sg * .004 * k, 1.4 - .035 * k, 0), ((.082 - .004 * k) * G, .062 * G, (.09 - .005 * k) * G), (sg * 90 - 100, sg * 90 + 100), (-22, 30), A, esc(c, 1 - .08 * k), m, 8, 2, fri if m == METAL else None) for k in (1, 2)]
            if tipo == 'grande': placa(s, (x - sg * .02, 1.44, -.0), (.1, .1, .11), (sg * -90 - 100, sg * -90 + 100), (5, 48), 'to', esc(c, .9), m, 8, 2, fri)
            if tipo == 'espinho': [s.garra((x + sg * d * .05, 1.45 - d * .012, z), (x + sg * (.05 + d * .11), 1.45 + .14 - d * .06, z * 1.5), .019, w, cor('#c8c0b0') if id != 'cavaleiro_magma' else cor('#ff7a2a', 1.3), METAL if id != 'cavaleiro_magma' else LUZ, V(0, .0, 0), 6, 2) for d, z in ((.3, .045), (.3, -.045), (.9, 0), (0, 0))]
def lenco(s, c, c2, ponta):
    torno(s, (0, 1.475, -.008), [(.072, -.03), (.108, -.028), (.118, .0), (.104, .034), (.075, .036)], 'to', c, PANO, 16, 1, 1., .05, 4); torno(s, (.004, 1.45, .0), [(.088, -.024), (.12, -.02), (.122, .006), (.09, .014)], 'to', esc(c, .8), PANO, 14, 1, 1.02, .06, 3, inc=-.08)
    if ponta: 
        def w(v, wb, q): k = S01((1.36 - v[:, 1]) / .14); ix = q.nomes.index; wb[:, ix('xa')] = 1 - k; wb[:, ix('xb')] = k
        for dx, L_, k in ((0, .4, 1), (.05, .33, .75)): pano(s, [[(.06 + dx + i * .035 + .01 * math.sin(j), 1.48 - j * L_ / 5, -.115 - .012 * j - .012 * math.sin(i * 2.2 + j * .9)) for i in range(4)] for j in range(6)], w, esc(c, k), PANO, c2)
def capa(s, L, id, c):
    cu = L.get('capaCurta'); y1 = .84 if cu else .16; h = 9; wd = 9; R = s.R; c2 = cor(L['capaBarra'], .8) if L.get('capaBarra') else cor(L['capaPonta'], .8) if L.get('capaPonta') else None; rasg = L.get('capaPonta') or id in ('ladrao_mestre',); fx = 1.22 if L.get('gordo') or L.get('mochila') or L.get('caldeira') or L.get('tanque') else 1; g = []
    for j in range(h):
        t = j / (h - 1); y = 1.47 - (1.47 - y1) * t; hw = (.15 + .2 * t ** .7) * fx; ln = []
        for i in range(wd): u = i / (wd - 1) * 2 - 1; fold = math.sin(u * 9.5 + .4) * .028 * t; z = -.115 * fx - .05 * t - (1 - u * u) * .035 * (1 - .4 * t) + fold + (.1 * abs(u) ** 3 * (1 - t)); yy = y - .02 * (1 - abs(u)) * (j == 0) - ((.09 * (i % 2) + .04 * R.rand()) if rasg and j == h - 1 else 0); ln.append((u * hw, yy, z))
        g.append(ln)
    pano(s, g, pesos_capa, c, PANO, c2 if L.get('capaBarra') or L.get('capaPonta') else esc(c, .8)); g2 = [[(x * .995, y, z + .008) for x, y, z in ln] for ln in g[::2]]; pano(s, [ln[::-1] for ln in g2], pesos_capa, esc(c, .42), PANO)
    s._tubo(V(-.15 * fx, 1.455, -.03), V(-.05, 1.44, .075), .013, .013, 'to', esc(c, .8), PANO, 5); s._tubo(V(.15 * fx, 1.455, -.03), V(.05, 1.44, .075), .013, .013, 'to', esc(c, .8), PANO, 5); [s.bola((sg * .055, 1.44, .078), .016, 'to', cor('#b8862a'), OURO, 7, 4, (1, 1, .5)) for sg in (-1, 1)]; s._tubo(V(-.055, 1.44, .08), V(.055, 1.44, .08), .005, .005, 'to', cor('#a8802a'), OURO, 4)
    if L.get('capaLuz'): cl = cor(L['capaLuz'], 1.5); [s.bola((R.normal() * .1, y, -.18 - .05 * (1.4 - y)), .009 + .007 * R.rand(), pesos_capa, cl, LUZ, 5, 3) for y in 1.3 - R.rand(22) * 1.0]; s.malha([V(0, 1.36, -.178), V(.05, 1.26, -.178), V(0, 1.16, -.186), V(-.05, 1.26, -.178)], [(0, 1, 2, 3)], 'cb', cl, LUZ, True, V(0, 0, -1))
def asas(s, c, c2, tipo):
    for sg, W in ((-1, 'wR'), (1, 'wL')):
        p = V(sg * .06, 1.36, -.11)
        if tipo == 'morcego': asa_m(s, p, sg, .8, W, c2, c, 5)
        elif tipo == 'inseto': [asa_i(s, p, V(sg * (.75 - .2 * k), .3 - .5 * k, -.2), .14 - .03 * k, W, esc(c, 1.1)) for k in (0, 1)]
        else:
            met = METAL if tipo == 'metal' else PELO; cot = p + V(sg * .28, .22, -.12); pul = cot + V(sg * .24, -.02, -.04); s.garra(p, cot + V(0, .02, 0), .04, W, c2, met, V(0, .03, 0), 6, 3); s.cone(p, cot, .035, .028, W, c2, met, .02); s.cone(cot, pul, .028, .016, W, c2, met, .02)
            for i in range(11): t = i / 10; q = seg(p, cot, t * 2) if t < .5 else seg(cot, pul, t * 2 - 1); d = V(sg * (.05 + .42 * t ** 2), -.42 - .16 * math.sin(t * 3.1), -.06 - .05 * t) * (1 + .1 * s.R.rand()); s.pena(q, d, .045, W, esc(c, .55 + .5 * s.R.rand()), met, 1, V(0, .3, -1)); s.pena(q + V(0, .01, -.015), d * .55, .036, W, esc(c2, .7 + .5 * s.R.rand()), met, 1, V(0, .5, -1))
def escudo(s, c, cr, fri, osso, frente, k):
    n, h = 9, 7; vs = []; cs = []
    for j in range(h):
        v = j / (h - 1); w = (.155 * (1 - max(0, v - .35) ** 1.8 * 1.75)) * k
        for i in range(n): u = i / (n - 1) * 2 - 1; x = u * max(w, .004); y = (.24 - .52 * v - (.02 * abs(u) if j == 0 else 0)) * k; b = .035 * (1 - u * u) * (1 - (v - .4) ** 2); vs.append(c + (V(b, y, x) if frente == 0 else V(x, y, -b))); cs.append(fri if i in (0, n - 1) or j in (0, h - 1) else esc(cr, .8 + .3 * ((i + j) % 2 == 0) * .3))
    f = [(j * n + i, j * n + i + 1, (j + 1) * n + i + 1, (j + 1) * n + i) for j in range(h - 1) for i in range(n - 1)]; s.malha(vs, f, osso, np.array(cs, np.float32), METAL); s.malha([v - (V(.018, 0, 0) if frente == 0 else V(0, 0, -.018)) for v in vs], [q[::-1] for q in f], osso, cor('#3a2a1c'), MADEIRA); o = V(.05, .0, 0) if frente == 0 else V(0, 0, -.05); s.bola(c + o * .8 + V(0, .03, 0), .038 * k, osso, fri, METAL, 9, 5)
def mochila(s, c):
    T = lambda x, y, z: np.array([[1, 0, 0, x], [0, 1, 0, y], [0, 0, 1, z], [0, 0, 0, 1]], np.float32); s.bloco(T(0, 1.24, -.21), (.14, .17, .085), 'to', c, COURO, .3); s.bloco(T(0, 1.38, -.215), (.148, .05, .095), 'to', esc(c, .75), COURO, .35); s._tubo(V(-.17, 1.47, -.2), V(.17, 1.47, -.2), .055, .055, 'to', cor('#a8966c', .7), PANO, 9); [s._tubo(V(x, 1.47 + .057 * math.cos(a), -.2 + .057 * math.sin(a)), V(x, 1.47 + .057 * math.cos(a + .8), -.2 + .057 * math.sin(a + .8)), .007, .007, 'to', cor('#4a3020'), COURO, 4) for x in (-.09, .09) for a in np.arange(8) * .785]; bolsa(s, V(.155, 1.2, -.2), .05, 'to', esc(c, .85)); bolsa(s, V(-.155, 1.2, -.2), .05, 'to', esc(c, .85)); [s.garra((sg * .1, 1.43, -.1), (sg * .12, 1.12, -.1), .016, 'to', esc(c, .5), COURO, V(0, -.02, .23), 5, 7) for sg in (-1, 1)]
def aljava(s, c, tz):
    d = V(-.35, .94, 0); d /= np.linalg.norm(d); p = V(.05, 1.1, -tz - .05); s.garra(p + d * .4, p + d * .399, .001, 'to', c); E, _ = eixo(p, p + d); n = 9; vs = [p + d * h + (E[0] * math.cos(j / n * 6.283) + E[1] * math.sin(j / n * 6.283)) * r for r, h in ((.035, 0), (.045, .05), (.05, .4), (.056, .41), (.042, .4)) for j in range(n)]; s.malha(vs, [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(4) for j in range(n)], 'to', c, COURO)
    for i in range(6): q = p + d * .36 + (E[0] * math.cos(i) + E[1] * math.sin(i)) * .025; s._tubo(q, q + d * .17, .004, .004, 'to', cor('#a88a5a'), MADEIRA, 4); [s.pena(q + d * .12, d * .06 + (E[0] * math.cos(a) + E[1] * math.sin(a)) * .018, .008, 'to', cor(['#c8c0b0', '#a8322a'][i % 2]), PELO) for a in (0, 2.1, 4.2)]
def caldeira(s, c, tz): torno(s, (0, 1.22, -tz - .1), [(.01, .19), (.09, .16), (.115, .1), (.12, -.1), (.1, -.16), (.01, -.17)], 'to', c, METAL, 14); [torno(s, (0, 1.22 + y, -tz - .1), [(.118, -.01), (.126, 0), (.118, .01)], 'to', esc(c, .6), METAL, 14) for y in (.08, -.08)]; s.bola((0, 1.2, -tz - .215), .045, 'to', cor('#ff7a2a', 1.8), LUZ, 8, 4, (1, 1, .3)); [s._tubo(V(math.cos(a) * .05, 1.2 + math.sin(a) * .05, -tz - .225), V(-math.cos(a) * .05, 1.2 - math.sin(a) * .05, -tz - .225), .005, .005, 'to', cor('#1a1a1c'), METAL, 4) for a in (0, 1.57)]; [torno(s, (sg * .06, 1.42, -tz - .12), [(.022, -.04), (.02, .16), (.032, .2), (.02, .195)], 'to', cor('#3a3634'), METAL, 8) for sg in (-1, 1)]
def casco(s, c, tz):
    vs = []; n, h = 16, 5; cs = []
    for j in range(h + 1):
        for i in range(n): a = i / n * 6.283; b = j / h * 1.5708; vs.append(V(math.sin(a) * math.cos(b) * .235, 1.22 + math.cos(a) * math.cos(b) * .3, -tz - .02 - math.sin(b) * .17)); cs.append(esc(c, .5 if j == 0 else .75 + .5 * ((i // 2 + j) % 2)))
    s.malha(vs, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(h) for i in range(n)], 'to', np.array(cs, np.float32), OSSO); [s.garra((math.sin(a) * .11 * k, 1.22 + math.cos(a) * .15 * k, -tz - .15 - .02 * (1 - k)), (math.sin(a) * .14 * k, 1.22 + math.cos(a) * .18 * k, -tz - .25), .03, 'to', esc(c, 1.3), OSSO, n=5, seg=2) for a, k in ((0, 0), (0, 1), (1.05, 1), (2.1, 1), (3.14, 1), (4.2, 1), (5.24, 1))]
def lampiao(s, p): torno(s, p, [(.01, .07), (.03, .062), (.038, .05), (.034, .045), (.034, -.045), (.04, -.05), (.04, -.062), (.01, -.064)], 'hi', cor('#4a3a28'), METAL, 8); s.bola(p, .04, 'hi', cor('#ffb040', 1.8), LUZ, 8, 5, (.95, 1.05, .95)); [s._tubo(p + V(math.cos(a) * .042, .048, math.sin(a) * .042), p + V(math.cos(a) * .042, -.05, math.sin(a) * .042), .004, .004, 'hi', cor('#3a2e20'), METAL, 4) for a in np.arange(4) * 1.57 + .78]; torno(s, p + V(0, .085, 0), [(.018, -.002), (.022, 0), (.018, .003)], 'hi', cor('#4a3a28'), METAL, 8)
def amuleto(s, c, tz): [s._tubo(V(sg * .07, 1.46, .05), V(sg * .012, 1.31, tz * 1.14), .0035, .0035, 'to', cor('#b8902a'), OURO, 4) for sg in (-1, 1)]; s.garra((0, 1.31, tz * 1.17), (0, 1.245, tz * 1.17), .019, 'to', c, CRISTAL, n=6, seg=2); s.bola((0, 1.31, tz * 1.165), .015, 'to', cor('#b8902a'), OURO, 6, 4)
def fivela_bota(s, sg, c): W = 'sR' if sg < 0 else 'sL'; [(torno(s, (sg * .1, y, -.01), [(r, -.012), (r + .009, 0), (r, .012)], W, esc(c, .5), COURO, 10), s.bloco(np.array([[1, 0, 0, sg * .1 + sg * r * .7], [0, 1, 0, y], [0, 0, 1, r * .72], [0, 0, 0, 1]]), (.014, .013, .009), W, c, METAL, .3)) for y, r in ((.15, .052), (.24, .06))]
def rabo(s, c, cobra):
    if cobra: P = [V(0, .92, -.1), V(0, .6, -.32), V(.04, .22, -.42), V(.12, .06, -.7), V(.05, .05, -1.0)]; s.fio(P, [.085, .075, .055, .035, .01], 'hi', c, LIMO, .04)
    else: P = [V(0, .95, -.1), V(0, .82, -.28), V(.02, .8, -.48), V(.03, 1.0, -.68)]; s.fio(P, [.03, .06, .085, .02], 'hi', c, PELO, .05); pelo(s, tubo(P[1], P[2], .05, .08), 46, .12, .035, 'hi', c, -.7, .1); pelo(s, tubo(P[2], P[3], .08, .02), 40, .13, .035, 'hi', cor('#f0e4d0'), -.5, -.4)
def osso(s, L, id):
    c = cor(L.get('pele') or '#e8e0c8', .75); R = s.R; m = OSSO; s.tris = 1500; s.k = .012; s.res = 150
    [s.elip((0, 1.02 + i * .044, -.035 + .012 * math.sin(i * .6)), (.022, .017, .024), 'to' if i > 0 else 'hi', c, m) for i in range(11)]; s.elip((0, .93, -.01), (.11, .06, .055), 'hi', c, m, .02); s.cava((0, .95, .03), (.07, .05, .05), .02); [s.elip((sg * .07, .95, -.02), (.05, .07, .035), 'hi', c, m, .02) for sg in (-1, 1)]; s.elip((0, 1.3, .075), (.016, .085, .012), 'to', c, m)
    for i in range(7):
        y = 1.41 - i * .046; w = .105 + .035 * math.sin((i + 1) * .45)
        for sg in (-1, 1): P = [V(math.sin(a) * w * sg, y - .035 * math.sin(a * .5) - (.03 * (a / 3) ** 2), -math.cos(a) * .085 - .005) for a in np.linspace(.15, 2.85 if i < 5 else 2.2, 6)]; [s._tubo(P[k], P[k + 1], .0095, .009, 'to', esc(c, .75 + .3 * R.rand()), m, 5) for k in range(5)]
    [s._tubo(V(sg * .02, 1.42, .06), V(sg * .2, 1.43, .0), .013, .012, 'to', c, m, 6) for sg in (-1, 1)]; [placa(s, (sg * .09, 1.34, -.09), (.055, .075, .02), (90, 270), (-60, 60), 'to', c, m, 5, 4) for sg in (-1, 1)]
    for sg, A, F, W in ((-1, 'aR', 'fR', 'we'), (1, 'aL', 'fL', 'hL')):
        s.elip((sg * .213, 1.41, 0), (.029, .028, .029), A, c, m); s.cone((sg * .215, 1.4, 0), (sg * .23, 1.13, 0), .017, .015, A, c, m); s.elip((sg * .232, 1.12, 0), (.026, .024, .024), A, c, m); [s.cone((sg * .234, 1.11, d), (sg * .247, .87, .012 + d), .0125, .011, F, c, m) for d in (-.013, .013)]; s.elip((sg * .248, .845, .015), (.017, .03, .028), F, c, m); [(s._tubo(V(sg * .249, .82, -.01 + i * .016), V(sg * .246, .775, -.012 + i * .017), .0068, .006, F, c, m, 5), s._tubo(V(sg * .246, .775, -.012 + i * .017), V(sg * .228, .74, -.008 + i * .016), .006, .004, F, c, m, 5)) for i in range(4)]
    for sg, A, F, W in ((-1, 'lR', 'sR', 'pR'), (1, 'lL', 'sL', 'pL')):
        s.elip((sg * .098, .86, 0), (.032, .032, .032), A, c, m); s.cone((sg * .1, .85, 0), (sg * .1, .5, .0), .022, .02, A, c, m); s.elip((sg * .1, .475, 0), (.036, .03, .034), A, c, m); s.elip((sg * .1, .46, .033), (.018, .022, .012), F, c, m); s.cone((sg * .098, .45, .004), (sg * .1, .1, 0), .021, .016, F, c, m); s.cone((sg * .122, .43, -.01), (sg * .118, .1, -.01), .01, .009, F, c, m); s.elip((sg * .1, .05, -.02), (.026, .035, .038), W, c, m); [s._tubo(V(sg * (.085 + i * .012), .04, .02), V(sg * (.08 + i * .015), .012, .12 - i * .008), .0095, .0075, W, c, m, 5) for i in range(4)]
    tc = cor(L.get('trapo') or '#a8443a', .6); trapo(s, (0, .99, 0), .12, .16, .42, 13, pesos_perna, tc, seg=4, rasg=.6); trapo(s, (-.02, 1.44, 0), .14, .17, .3, 9, 'to', esc(tc, .8), seg=3, rasg=.6); faixa_(s, .99, .125, .018, 'hi', cor('#4a3020'), COURO, .76)
    n0 = s.semente; ombreiras(s, cor('#6a5a4a', .7), None, cor('#8a5a34', .6), .95, .8, R, id); placa(s, (0, 1.3, 0), (.15, .13, .115), (-60, 100), (-40, 45), 'to', cor('#5a4a3c', .7), METAL, 9, 5, cor('#8a5a34', .6)); s.pinta = lambda P, N, C, M: C * (.45 + .85 * fbm(P * 16, n0)[:, None]); s.desl = lambda p: (fbm(p * 26, n0) - .5) * .008
    if L.get('escudo'): escudo(s, V(.315, .97, .03), cor(L['escudo'], .8), cor('#6a6a6a'), 'fL', 0, 1)
    return s
# ================================================================ monta
def gente(L, id):
    L = {k: v for k, v in L.items() if v is not None}; ms = [corpo(L, id).pronto(False)]; c = cabeca(L, id, bool(L.get('_heroi')) or not any(L.get(k) in H_ and L.get(k) not in ('oculos', 'auréola', 'florzinha', 'chifres', 'galhada', 'coroa', 'louro', 'pena', 'orelhas', 'teatro', 'chaleira') for k in ('hat', 'hat2')) and not any(L.get(k) for k in ('capuz', 'elmo', 'chapeu', 'gorro', 'bico')) or L.get('penteado') in ('longo', 'tranca'))
    if c is not None and not L.get('bico'): ms.append(c.pronto(False))
    h = chapeu(L, id)
    if h is not None: ms.append(h.pronto(False))
    COBRE = lambda k: L.get(k) in H_ and L.get(k) not in NAOCOBRE
    if not (COBRE('hat') or COBRE('hat2') or any(L.get(k) for k in ('capuz', 'elmo', 'chapeu', 'gorro', 'bico'))):
        for m in ms: m['g'][m['g'] == CABELO] = 0
    m = junta(ms)
    if not L.get('_heroi'): m['f'] = m['f'][m['g'] != CABELO] if (m['g'] == CHAPEU).any() else m['f']; m['g'] = np.zeros(len(m['f']), int)
    return m
NAOCOBRE = ('oculos', 'auréola', 'florzinha', 'chifres', 'galhada', 'coroa', 'louro', 'pena', 'orelhas', 'teatro', 'chaleira')
def acessorio(L, id):
    """só a peça, sem corpo: vai por cima de qualquer roupa"""
    L = {k: v for k, v in L.items() if v is not None}; s = novo(L, id, 90); s.k = .03; s.tris = 500; g = L.get; C = lambda k, d='#888888', e=.8: cor(g(k) or d, e); R = s.R; tz = .125; W = .165; fri = cor('#d9a441', .8)
    if g('anel'): c = C('anel'); torno(s, (.247, .775, .022), [(.0112, -.004), (.0145, -.003), (.0145, .003), (.0112, .004)], 'fL', c, OURO, 10); s.bola((.262, .776, .022), .009, 'fL', cor(g('anel2') or '#ffffff', 1.3), CRISTAL if id != 'anel_brasa' else LUZ, 7, 4)
    if g('bota'):
        for sg in (-1, 1): F, Pe = ('sR', 'pR') if sg < 0 else ('sL', 'pL'); c = C('bota'); s.cone((sg * .1, .07, -.012), (sg * .1, .3, -.012), .054, .069, F, c, COURO, .02); s.elip((sg * .1, .055, -.018), (.054, .058, .06), Pe, c, COURO); s.elip((sg * .102, .048, .056), (.057, .048, .106), Pe, c, COURO); torno(s, (sg * .1, .3, -.012), [(.066, -.012), (.08, -.01), (.082, .02), (.066, .022)], F, esc(c, 1.3), COURO, 10)
    if g('fivelas'): [fivela_bota(s, sg, C('fivelas')) for sg in (-1, 1)]
    if g('asaPe'): [[s.pena((sg * .15, .14 + .022 * i, -.02 - .01 * i), V(sg * .05, .05 + .015 * i, -.16 - .015 * i), .02, 'sR' if sg < 0 else 'sL', C('asaPe', e=.9), PELO) for i in range(4)] for sg in (-1, 1)]
    if g('patim'): [[torno(s, (sg * .1, -.045 + .014 * i, .0 + d), [(.03, 0), (.036, .004), (.03, .008)], 'pR' if sg < 0 else 'pL', C('patim'), METAL, 9) for i in range(3) for d in (.07, -.03)] for sg in (-1, 1)]
    if g('garras'): [[s.garra((sg * .25, .82, z), (sg * .255, .64, z * 1.5 + .06), .012, 'fR' if sg < 0 else 'fL', C('garras'), PEDRA, V(sg * .02, 0, .03), 5, 4) for z in (-.012, .012, .036)] for sg in (-1, 1)]; [faixa_(s, .845, .04, .016, 'fR' if sg < 0 else 'fL', cor('#4a3020'), COURO, 1.1, 10, (sg * .249, .016)) for sg in (-1, 1)]
    if g('amuleto'): amuleto(s, cor(g('amuleto'), 1.2), tz)
    if g('corrente'): elos(s, V(-.11, 1.44, .06), V(.11, 1.44, .06), 11, 'to', g('corrente'), .017)
    if g('dentes'): [s.garra((x, 1.42 - .02 * math.cos(x * 14), .098 - abs(x) * .3), (x * 1.05, 1.355 - .02 * math.cos(x * 14), .125 - abs(x) * .25), .01, 'to', C('dentes'), OSSO, n=5, seg=3) for x in np.linspace(-.085, .085, 8)]
    if g('brinco'): [(s.bola((sg * .092, 1.645, -.008), .013, 'he', C('brinco', e=1), LIMO, 7, 5, (1, 1.5, 1)), s.bola((sg * .092, 1.67, -.008), .006, 'he', fri, OURO, 5, 3)) for sg in (-1, 1)]
    if g('bolsas'): [torno(s, V(sg * W * 1.05, .95, z), [(.01, -.05), (.022, -.048), (.024, .0), (.009, .022), (.011, .04), (.0, .042)], 'hi', cor(c, 1.2), CRISTAL, 8) for sg, z, c in ((-1, .06, '#c8322a'), (-1, .0, '#4a9a4a'), (1, .06, '#3a6ab8'), (1, .0, '#c8322a'), (1, -.06, '#a05ac8'))]
    if g('cinto') or g('faixa'): faixa_(s, 1.0, W * 1.04, .03, 'hi', C('cinto'), COURO, .8)
    if g('fivela'): s.bola((0, 1.0, W * .84), .055, 'hi', C('fivela', e=.9), OURO, 14, 5, (1.3, 1, .25)); [s.bola((sg * .1, 1.0, W * .74), .026, 'hi', C('fivela', e=.9), OURO, 8, 4, (1, 1, .4)) for sg in (-1, 1)]
    if g('escudoCostas'): escudo(s, V(0, 1.24, -tz - .06), C('escudoCostas'), fri, 'to', -1, 1.05)
    if g('casco'): casco(s, C('casco'), tz)
    if g('mochila'): mochila(s, C('mochila'))
    if g('caldeira'): caldeira(s, C('caldeira'), tz)
    if g('pulseira'): torno(s, (.246, .9, .012), [(.034, -.022), (.043, -.02), (.046, 0), (.043, .02), (.034, .022)], 'fL', C('pulseira'), OURO, 12); [s.garra((.246 + math.cos(a) * .045, .9, .012 + math.sin(a) * .045), (.246 + math.cos(a) * .07, .92, .012 + math.sin(a) * .07), .008, 'fL', cor('#fff0a0', 1.6), LUZ, n=4, seg=1) for a in np.arange(6)] if id == 'pulseira_raio' else 0
    if g('rabo'): rabo(s, C('rabo'), None)
    if g('lanterna'): lampiao(s, V(W * 1.14, .9, .03))
    if g('asas'): asas(s, C('asas'), C('asas2'), g('asaTipo'))
    if g('bracal'): [bracal(s, sg, C('bracal'), 1.1, METAL, fri) for sg in (-1, 1)]
    if g('concha'): s.g = 0; [s.pena((-W * 1.1, .98, .05), V(math.sin(a) * .02 - .01, -math.cos(a) * .075, math.sin(a) * .07), .022, 'hi', esc(C('concha'), .7 + .4 * (i % 2)), OSSO, 1, V(-1, .1, .2)) for i, a in enumerate(np.linspace(-1, 1, 7))]
    s.g = OMBRO
    if g('ombro'): ombreiras(s, C('ombro'), g('ombroTipo'), fri, 1.04, 1.1, R, id)
    s.g = CAPA
    if g('capa'): capa(s, L, id, C('capa'))
    s.g = 0; ms = []
    if s.vol or s.det: ms.append(s.pronto(False))
    h = chapeu(L, id, ('hat3', 'hat'))
    if h is not None: ms.append(h.pronto(False))
    return junta(ms) if ms else None
