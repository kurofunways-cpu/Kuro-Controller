# Armas: as caixas do modelo antigo dão a forma; aqui viram lâmina com fio, cabo torneado e guarda trabalhada.
import numpy as np, math, json, zlib
from escultor import *
from familias import esc, seg, pelo, tubo
def mater(c, g):
    r, gg, b = [float(x) for x in cor(c)]; mx, mn = max(r, gg, b), min(r, gg, b); s = (mx - mn) / (mx + 1e-6)
    if g and mx > .18: return LUZ
    if r > gg > b and s > .75 and mx > .4 and gg > .3: return OURO
    if s < .42: return METAL if mx < .62 else OSSO if r > b * 1.08 else METAL
    if r > gg > b and mx < .5: return MADEIRA
    return METAL if b > r else COURO if mx < .4 else PANO
def loft(s, P, up, W, S, cr, m, brilho=None, ponta=1):
    """lâmina: seção em losango achatado seguindo os pontos P, com largura W e grossura S"""
    vs, cs = [], []; n = len(P)
    for i, (p, u, w, t) in enumerate(zip(P, up, W, S)):
        d = P[min(n - 1, i + 1)] - P[max(0, i - 1)]; d /= np.linalg.norm(d) + 1e-9; u = u - d * (u @ d); u /= np.linalg.norm(u) + 1e-9; q = np.cross(d, u); vs += [p + u * w, p + u * w * .62 + q * t * .7, p + q * t, p - u * w * .62 + q * t * .7, p - u * w, p - u * w * .62 - q * t * .7, p - q * t, p + u * w * .62 - q * t * .7]; f = 1 if brilho is None else 1; cs += [cr * 1.5, cr * 1.1, cr * .62, cr * 1.1, cr * 1.5, cr * 1.1, cr * .62, cr * 1.1]
    k = 8; fs = [(i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j) for i in range(n - 1) for j in range(k)]; fs += [tuple(range(k))[::-1], tuple(range((n - 1) * k, n * k))]; v = np.array(vs, np.float32); t = []
    for q in fs: t += [(q[0], q[i], q[i + 1]) for i in range(1, len(q) - 1)]
    s.malha(v, fs, 'w', np.clip(np.array(cs, np.float32), 0, 1), m, False)
def anel(s, c, d, r, h, cr, m, n=9): E = eixo(V(*c), V(*c) + V(*d))[0]; vs = [V(*c) + V(*d) * y + (E[0] * math.cos(j / n * 6.283) + E[1] * math.sin(j / n * 6.283)) * k for y, k in ((-h, r * .85), (-h * .6, r), (h * .6, r), (h, r * .85)) for j in range(n)]; s.malha(vs, [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(3) for j in range(n)] + [tuple(range(n)), tuple(range(3 * n, 4 * n))], 'w', cr, m)
def fio(s, pts, rs, cr, m, n=7): [s._tubo(V(*pts[i]), V(*pts[i + 1]), rs[i], rs[i + 1], 'w', cr, m, n) for i in range(len(pts) - 1)]
def pc(u, k, d): return cor(u['p'].get(k) or d, .85)
def _arco(s, u, B):
    c, g = pc(u, 'c', '#5a4030'), pc(u, 'g', '#d9a441'); fio(s, [(0, -.13, .03), (0, .13, .03)], [.034, .034], cor('#4a2c1a'), COURO)
    for sg in (-1, 1): P = [V(0, sg * y, z) for y, z in ((.12, .035), (.26, .06), (.42, .02), (.58, -.08), (.7, -.19), (.78, -.21), (.84, -.17))]; loft(s, np.array(P), [V(1, 0, 0)] * 7, [.03, .034, .032, .028, .022, .018, .012], [.022, .022, .019, .016, .013, .011, .008], c, MADEIRA); [anel(s, P[i] , (0, sg, -.2), .034, .016, g, OURO) for i in (1, 4)]; s.garra(P[5], P[5] + V(0, sg * .07, .07), .014, 'w', g, OURO)
    fio(s, [(0, -.78, -.2), (0, .78, -.2)], [.005, .005], cor('#d8ceb8'), PANO, 4)
def _foice(s, u, B):
    c, l, g = pc(u, 'c', '#5a4030'), pc(u, 'l', '#b9c6c9'), pc(u, 'g', '#d9a441'); fio(s, [(0, .02, -.65), (0, -.02, -.1), (0, .02, .5), (0, 0, 1.24)], [.028, .03, .03, .034], c, MADEIRA); fio(s, [(0, 0, .1), (0, -.14, .16)], [.018, .02], c, MADEIRA); anel(s, (0, 0, 1.2), (0, 0, 1), .05, .07, g, OURO); t = np.linspace(0, 1, 8); loft(s, np.array([V(0, .02 + 1.0 * x, 1.24 + .1 * math.sin(x * 2.6) - .42 * x ** 2.4) for x in t]), [V(0, .0, -1)] * 8, [.1 * (1 - x) ** .6 + .004 for x in t], [.022 * (1 - x) + .003 for x in t], l, METAL); s.garra((0, -.03, 1.22), (0, -.2, 1.3), .035, 'w', l, METAL)
def _picareta(s, u, B):
    l, d = pc(u, 'l', '#b9c6c9'), pc(u, 'd', '#8b989c'); fio(s, [(0, 0, -.24), (0, .01, .2), (0, 0, .76)], [.032, .027, .034], cor('#5a3c26'), MADEIRA); s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, .69], [0, 0, 0, 1]]), (.05, .06, .055), 'w', d, METAL, .3); [s.garra((0, sg * .03, .69), (0, sg * .52, .55), .055, 'w', l, METAL, V(0, 0, .06), 6, 7) for sg in (-1, 1)]; [anel(s, (0, 0, z), (0, 0, 1), .036, .012, cor('#3a2a1c'), COURO) for z in (-.18, -.1, .56)]
def _ancora(s, u, B):
    m = cor('#4a5054'); fio(s, [(0, 0, -.32), (0, 0, 1.2)], [.05, .06], m, METAL, 8); fio(s, [(0, -.28, .02), (0, .28, .02)], [.045, .045], m, METAL); [s.bola((0, sg * .29, .02), .06, 'w', m, METAL) for sg in (-1, 1)]; P = [V(0, -.62, .74), V(0, -.5, 1.0), V(0, -.27, 1.18), V(0, 0, 1.25), V(0, .27, 1.18), V(0, .5, 1.0), V(0, .62, .74)]; fio(s, P, [.03, .055, .065, .07, .065, .055, .03], m, METAL, 8); [s.malha([V(0, sg * .66, .66), V(.0, sg * .72, .98), V(.05, sg * .54, .9), V(0, sg * .4, .84), V(-.05, sg * .54, .9)], [(0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 1)], 'w', esc(m, 1.3), METAL, False) for sg in (-1, 1)]; N = 12; Q = [V(math.sin(i / N * 6.283) * .0 , math.cos(i / N * 6.283) * .1, -.42 + math.sin(i / N * 6.283) * .1) for i in range(N + 1)]; fio(s, Q, [.018] * (N + 1), esc(m, 1.2), METAL, 5)
def _punho(s, u, B):
    l, d = pc(u, 'l', '#b9c6c9'), pc(u, 'd', '#8b989c'); s.bloco(np.array([[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, .04], [0, 0, 0, 1]]), (.062, .07, .075), 'w', l, METAL, .35)
    for i in range(4): y = -.054 + i * .036; s.garra((.0, y, .1), (0, y * 1.15, .21), .024, 'w', d, METAL, n=5, seg=2); s.bola((0, y, .105), .024, 'w', l, METAL, 7, 4)
    anel(s, (0, 0, -.05), (0, 0, 1), .078, .03, esc(d, .8), METAL, 10)
def _berrante(s, u, B): P = [V(0, .02 * i * i * .55, .02 + i * .15) for i in range(7)]; n = 9; [s._tubo(P[i], P[i + 1], .03 + .021 * i, .03 + .021 * (i + 1), 'w', cor(['#c8b07a', '#a88c58'][i % 2]), OSSO, n) for i in range(6)]; [anel(s, P[i], P[min(6, i + 1)] - P[i - 1] if i else (0, 0, 1), .036 + .0215 * i, .06, cor('#8a6a2a'), OURO, 10) for i in (0, 3, 6)]
def _machadao(s, u, B):
    c, l, d, g = pc(u, 'c', '#5a4030'), pc(u, 'l', '#b9c6c9'), pc(u, 'd', '#8b989c'), pc(u, 'g', '#d9a441'); p = u['k'] == 'machado'; k = .62 if p else 1; z = .62 if p else .84; fio(s, [(0, 0, -.35 if not p else -.22), (0, .01, .3 * k), (0, 0, z + .16 * k)], [.036, .031, .036], c, MADEIRA); vs = []; cs = []
    for (y, a, b, t) in ((.03, .07, .07, .036), (.16, .09, .08, .026), (.32, .17, .15, .016), (.47, .3, .26, .004)):
        for q in range(5): f = q / 4 * 2 - 1; vs += [V(t, y * k + (1 - f * f) * .06 * k * (y > .3), z + (a if f > 0 else b) * f * k), V(-t, y * k + (1 - f * f) * .06 * k * (y > .3), z + (a if f > 0 else b) * f * k)]; cs += [l * (1.5 if y > .4 else .8 if y < .2 else 1)] * 2
    W = 10; f = [];
    for i in range(3):
        for q in range(4): a = i * W + q * 2; f += [(a, a + 2, a + W + 2, a + W), (a + 1, a + W + 1, a + W + 3, a + 3)]
        f += [(i * W, i * W + W, i * W + W + 1, i * W + 1), (i * W + 8, i * W + 9, i * W + W + 9, i * W + W + 8)]
    s.malha(vs, f, 'w', np.clip(np.array(cs, np.float32), 0, 1), METAL, False); s.garra((0, -.02, z), (0, -.24 * k, z - .02), .06 * k, 'w', d, METAL, V(0, 0, .02), 5, 3); [anel(s, (0, 0, q), (0, 0, 1), .047, .025, g if not p else d, OURO if not p else METAL) for q in (z - .1 * k, z + .1 * k)]; [anel(s, (0, 0, q), (0, 0, 1), .039, .014, cor('#3a2415'), COURO) for q in (-.25 * k, -.15 * k, -.05 * k, .05)]
def _livro(s, u, B): T = lambda y: np.array([[1, 0, 0, 0], [0, 1, 0, y], [0, 0, 1, .16], [0, 0, 0, 1]], np.float32); s.bloco(T(-.015), (.19, .012, .15), 'w', cor('#6a1c26'), COURO, .3); s.bloco(T(.02), (.175, .028, .137), 'w', cor('#d0c4a4'), PANO, .1); s.bloco(T(.055), (.19, .012, .15), 'w', cor('#6a1c26'), COURO, .3); [s.bola((x, .066, z), .022, 'w', cor('#b88a2a'), OURO, 6, 3, (1, .5, 1)) for x in (-.17, .17) for z in (.03, .29)]; s.bola((0, .066, .16), .045, 'w', cor('#b88a2a'), OURO, 8, 3, (1, .4, 1))
def _bomba(s, u, B): s.bola((0, 0, .15), .16, 'w', cor('#24282c'), METAL, 14, 9); anel(s, (0, .15, .15), (0, 1, 0), .055, .035, cor('#5a5e62'), METAL); fio(s, [(0, .18, .15), (.01, .25, .16), (-.01, .3, .19)], [.012, .011, .01], cor('#b8a070'), PANO, 5); s.garra((-.01, .29, .19), (0, .4, .22), .03, 'w', cor('#ff9a3c', 1.8), LUZ, n=5)
FEITAS = dict(arco=_arco, foice=_foice, picareta=_picareta, ancora=_ancora, martelo2=_ancora, punho=_punho, berrante=_berrante, machadao=_machadao, machado=_machadao, livro=_livro, bomba=_bomba)
def arma(key, u):
    s = Bicho({'o': {}, 'ossos': [('w', None, (0, 0, 0))]}, key); s.res = 60; B = []; R = s.R; kind = u['k']; nova = 'sh' in u['p']
    for q in u['pecas']:
        M = np.array(q['m'], np.float32).reshape(4, 4).T; h = np.array(q['s'], np.float32) / 2; o = np.argsort(h); S, Mm, L = h[o]; ax = [M[:3, i] for i in o]; c = M[:3, 3]; lz = ax[2] if ax[2][2] >= 0 else -ax[2]; m = mater(q['c'], q['g']); lam = h[0] < min(.05, h[1] * .8) and h[1] > .022 and h[2] > .045 and M[2, 2] > .35 and m in (METAL, LUZ, OURO, OSSO, PANO, COURO) and kind not in ('livro', 'colher', 'vassoura', 'berrante', 'punho', 'martelo', 'clava2', 'chave', 'pistola', 'guarda_chuva') and c[2] > .1 and not (kind == 'espada' and h[2] < .05)
        if lam: S, Mm, L = h; ax = [M[:3, 0], M[:3, 1], M[:3, 2]]; lz = ax[2]
        tipo = 'lamina' if lam else 'vara' if S > Mm * .72 and L > Mm * 1.5 else 'bloco'; B.append(dict(M=M, h=h, S=S, W=Mm, L=L, n=ax[0], e=ax[1], d=lz, c=c, m=m, cr=cor(q['c'], .85), t=tipo, q=q))
    if kind in FEITAS: FEITAS[kind](s, u, B); B = []
    Ls = [b for b in B if b['t'] == 'lamina']; fora = set()
    for b in Ls:
        for a in Ls:
            if a is not b and b['W'] < a['W'] * .68 and abs(b['c'][2] - a['c'][2]) < a['L'] and abs((b['c'] - a['c']) @ a['e']) < a['W'] and np.linalg.norm(b['c'][:1] - a['c'][:1]) < .03: fora.add(id(b))
    Ls = sorted([b for b in Ls if id(b) not in fora], key=lambda b: b['c'][2]); cad = []
    for b in Ls:
        for c in cad:
            a = c[-1]; fim = a['c'] + a['d'] * a['L']; ini = b['c'] - b['d'] * b['L']
            if np.linalg.norm(fim - ini) < max(.07, a['W'] * .8) and abs(a['n'] @ b['n']) > .7: c.append(b); break
        else: cad.append([b])
    for c in cad:
        P, U, W, S = [], [], [], []; a = c[0]; P.append(a['c'] - a['d'] * a['L']); U.append(a['e']); W.append(a['W'] * .96); S.append(a['S'] * .9)
        for i, b in enumerate(c):
            if i and np.linalg.norm(b['e'] + U[-1]) < np.linalg.norm(b['e'] - U[-1]): b['e'] = -b['e']
            P.append(b['c']); U.append(b['e']); W.append(b['W']); S.append(b['S'] * .9)
        z = c[-1]; sh = u['p'].get('sh') or {}; reta = sh.get('ponta') == 'reta' or kind in ('machadao', 'machado', 'martelo', 'clava'); P.append(z['c'] + z['d'] * z['L']); U.append(z['e']); W.append(z['W'] * (.92 if reta or len(c) == 1 and z['L'] < z['W'] * 2.2 else .55)); S.append(z['S'] * .8)
        if not reta and not (len(c) == 1 and z['L'] < z['W'] * 2.2): P.append(z['c'] + z['d'] * (z['L'] + z['W'] * 1.1) + z['e'] * z['W'] * (.35 if sh.get('curva') or kind == 'sabre' else 0)); U.append(z['e']); W.append(.004); S.append(.003)
        cs = np.mean([b['cr'] for b in c], 0); loft(s, np.array(P), np.array(U), W, S, cs, c[0]['m'])
    for b in B:
        if id(b) in fora or any(b is a for a in Ls): continue
        if b['t'] == 'vara': n = 8; E = eixo(b['c'] - b['d'] * b['L'], b['c'] + b['d'] * b['L'])[0]; r0 = (b['S'] + b['W']) * .56; pr = [(.86, -1), (1., -.93), (1., -.3), (.94, .1), (1.02, .9), (.86, 1)] if b['L'] > .2 else [(.8, -1), (1, -.8), (1, .8), (.8, 1)]; vs = [b['c'] + b['d'] * b['L'] * y + (E[0] * math.cos(j / n * 6.283) + E[1] * math.sin(j / n * 6.283)) * r0 * r * (1 + (.05 * R.normal() if b['m'] == MADEIRA else 0)) for r, y in pr for j in range(n)]; f = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(len(pr) - 1) for j in range(n)] + [tuple(range(n)), tuple(range((len(pr) - 1) * n, len(pr) * n))]; m = COURO if b['m'] == MADEIRA and b['L'] < .28 else b['m']; s.malha(vs, f, 'w', b['cr'] * (.8 if m != LUZ else 1.5), m)
        elif b['t'] == 'lamina': loft(s, np.array([b['c'] - b['d'] * b['L'], b['c'], b['c'] + b['d'] * b['L']]), [b['e']] * 3, [b['W'] * .8, b['W'], b['W'] * .6], [b['S']] * 3, b['cr'], b['m'])
        elif max(b['h']) < .075 and min(b['h']) > max(b['h']) * .6: s.bola(b['c'], max(b['h']) * 1.12, 'w', b['cr'] * (1.5 if b['m'] == LUZ else 1), b['m'], 8, 5)
        else: s.bloco(b['M'], b['h'], 'w', b['cr'] * (1.5 if b['m'] == LUZ else 1), b['m'], .22, b['q']['t'], b['q']['t'])
    n0 = s.semente; s.pinta = lambda P, N, C, M: np.where((M == LUZ)[:, None], C, C * (.62 + .6 * fbm(P * 22, n0)[:, None])); m = s.pronto(False); a = oclusao(m['p'], m['n'], m['f'], 1, R=.12); m['c'] = m['c'] * np.where(m['m'] == LUZ, 1, np.maximum(a, .35))[:, None]; return m
if __name__ == '__main__':
    from mostra import raster; from PIL import Image, ImageDraw; D = json.load(open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)), 'armas.json'))); K = list(D); W = 170; c = 11; S = Image.new('RGB', (c * W, -(-len(K) // c) * W)); dr = ImageDraw.Draw(S)
    for i, k in enumerate(K): m = arma(k, D[k]); q = m['p'].copy(); m = dict(m); m['p'] = np.stack([q[:, 1], q[:, 2], q[:, 0]], 1); nn = m['n']; m['n'] = np.stack([nn[:, 1], nn[:, 2], nn[:, 0]], 1); S.paste(Image.fromarray(raster(m, W, W, .35)), ((i % c) * W, (i // c) * W)); dr.text(((i % c) * W + 3, (i // c) * W + 2), f"{D[k]['n'][:20]} t{len(m['f'])}", fill=(255, 255, 255))
    S.save('/tmp/armas.png')
