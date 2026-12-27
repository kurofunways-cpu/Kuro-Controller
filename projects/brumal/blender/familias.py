# Um corpo para cada criatura. As famílias dão a anatomia; a tabela UNICO põe o que só aquela criatura tem.
import numpy as np, math
from escultor import *
def esc(c, k): return np.clip(c * k, 0, 1)
SOMBRA = V(.02, .018, .02)
def seg(a, b, t): return mistura(V(*a), V(*b), t)
def pelo(s, onde, n, tam, larg, osso, cr, dirz=-.6, cai=.25, m=PELO, var=.35):
    """espalha tufos: onde(u, v) devolve ponto e normal"""
    R = s.R
    for i in range(n): p, nn = onde(R.rand(), R.rand()); d = V(*nn) * .75 + V(R.normal() * .22, -cai + R.normal() * .15, dirz); d = d / np.linalg.norm(d) * tam * (1 + R.normal() * var); s.pena(p - V(*nn) * tam * .12, d, larg * (.7 + R.rand() * .6), osso, esc(cr, .6 + R.rand() * .8), m, 1, V(*nn) + V(0, .25, 0))
def tubo(a, b, ra, rb):
    a, b = V(*a), V(*b); E, _ = eixo(a, b)
    def f(u, v): an = u * 6.283; n = E[0] * math.cos(an) + E[1] * math.sin(an); return mistura(a, b, v) + n * (ra + (rb - ra) * v), n
    return f
def dorso(a, b, ra, rb, ab=1.3):
    a, b = V(*a), V(*b); E, _ = eixo(a, b); up = V(0, 1, 0) - E[2] * E[2][1]; up /= np.linalg.norm(up); sd = np.cross(up, E[2])
    def f(u, v): an = (u - .5) * 2 * ab; n = up * math.cos(an) + sd * math.sin(an); return mistura(a, b, v) + n * (ra + (rb - ra) * v), n
    return f
def olhos(s, c, dx, r, osso, cr='#ffb43c', m=LUZ, h=.6, fundo=1):
    for sg in (-1, 1):
        p = V(c[0] + sg * dx, c[1], c[2])
        if fundo: s.cava((p[0], p[1], p[2] + r * .7), (r * 1.7, r * 1.3, r * 1.5), .03)
        s.bola(p, r, osso, cor(cr, 1.4), m, 7, 4, (1, h, .8))
def dentes(s, a, b, n, tam, osso, up=1, cr='#d8cba8', r=None, z=.0):
    for i in range(n): t = (i + .5) / n; p = seg(a, b, t); q = tam * (.7 + s.R.rand() * .6); s.garra(p, p + V(s.R.normal() * .01, -q * up, z), r or tam * .28, osso, cor(cr), OSSO, n=4, seg=2)
# ---------------------------------------------------------------- feras
def fera(s):
    o = s.o; H = o.get('perna', .62); W = o.get('larg', .5); C = o.get('comp', 1.2); T = o.get('tronco', .52); y = H + T * .4; hz = C * .5; hy = y + o.get('pesc', .24); q = o.get('cab', 1); ty = o.get('tipo', 'lobo'); a, b, c = s.a, s.b, s.c; M = COURO if ty in ('javali', 'porco') else PELO; s.k = .16 * max(1, W * 1.3); s.tris = int(2300 + W * 900); s.res = 92
    urso = ty == 'urso'; magro = {'lobo': .82, 'alce': .8, 'leao': .92}.get(ty, 1); gib = {'urso': .2, 'javali': .26, 'porco': .1, 'alce': .22}.get(ty, .06) * T
    if ty == 'tartaruga': return tartaruga(s, H, W, C, T, y, hz, hy, q)
    s.elip((0, y + T * .06 + gib * .4, hz * .42), (W * .5, T * .62 + gib * .5, C * .3), 'bo', a, M); s.elip((0, y + T * .34 + gib, hz * .3), (W * .3, T * .3 + gib, C * .24), 'bo', a, M); s.elip((0, y - T * .02, -.02), (W * .4 * magro, T * .44 * magro, C * .3), 'bo', a, M); s.elip((0, y + T * .02, -hz * .5), (W * .42, T * .5, C * .24), 'tr', b, M); s.elip((0, y - T * .3, hz * .1), (W * .26, T * .2, C * .34), 'bo', c, M)
    nk = V(0, y + T * .28 + gib * .6, hz * .72); hb = V(0, hy + .06 * q, hz + .02); s.cone(nk, hb + V(0, .02, -.02), W * .32 + gib * .3, .17 * q, 'bo', a, M); s.cone(nk - V(0, T * .25, 0), hb - V(0, .06 * q, 0), W * .24, .13 * q, 'bo', c, M)
    # cabeça
    fz = {'urso': .3, 'lobo': .42, 'javali': .46, 'porco': .34, 'leao': .28, 'alce': .5}.get(ty, .4) * q; cz = hz + .1 * q; s.elip((0, hy + .1 * q, cz), (.17 * q, .15 * q, .19 * q), 'he', a, M, .07); s.cone((0, hy + .06 * q, cz + .1 * q), (0, hy + .0 * q, cz + fz), .115 * q, {'javali': .1, 'porco': .1, 'alce': .085}.get(ty, .062) * q, 'he', c if ty not in ('javali', 'alce') else b, M, .05); s.cone((0, hy + .2 * q, cz + .02), (0, hy + .1 * q, cz + fz * .7), .07 * q, .04 * q, 'he', a, M, .05)
    s.cone((0, hy - .05 * q, cz + .02 * q), (0, hy - .06 * q, cz + fz * .86), .085 * q, .045 * q, 'ja', c, M, .03); s.cava((0, hy - .015 * q, cz + fz * .72), (.1 * q, .016 * q, fz * .5), .015); s.bola((0, hy + .045 * q, cz + fz + .03 * q), .04 * q, 'he', SOMBRA, LIMO, 6, 4, (1.2, .8, .7))
    dentes(s, (-.05 * q, hy + .005 * q, cz + fz * .92), (.05 * q, hy + .005 * q, cz + fz * .92), 4, .06 * q, 'he', 1); [dentes(s, (sg * .068 * q, hy, cz + fz * .3), (sg * .055 * q, hy, cz + fz * .86), 4, .05 * q, 'he', 1) for sg in (-1, 1)]; [s.garra((sg * .045 * q, hy - .035 * q, cz + fz * .84), (sg * .05 * q, hy + .06 * q, cz + fz * .88), .014 * q, 'ja', cor('#e0d4b4')) for sg in (-1, 1)]
    ol = o.get('olho', '#ffb43c'); olhos(s, (0, hy + .155 * q, cz + .15 * q), .085 * q, .026 * q, 'ey', ol if ol != '#1a1e20' else '#ff7a2a')
    for sg in (-1, 1):
        e0 = V(sg * .11 * q, hy + .2 * q, cz - .05 * q)
        if urso: s.elip(e0 + V(sg * .03, .03 * q, 0), (.06 * q, .065 * q, .03 * q), 'he', b, M, .03)
        else: L = {'lobo': .24, 'alce': .22, 'javali': .18, 'porco': .16}.get(ty, .14) * q; s.cone(e0, e0 + V(sg * (.03 if ty == 'lobo' else .13) * q, L, -.05 * q), .055 * q, .008, 'he', b, M, .03)
    # pernas: ombro, cotovelo, pulso, pata
    pt = o.get('pata', .18); g = pt * .5
    for n, sg, fr in (('1', -1, 1), ('2', 1, 1), ('3', -1, 0), ('4', 1, 0)):
        L, K = s.os['l' + n], s.os['k' + n]; x = L[0] * 1.02; tr = 'bo' if fr else 'tr'
        if fr: s.elip((x * .92, L[1] + T * .1, L[2]), (W * .16, T * .42, W * .24), 'l' + n, a, M); s.cone((x, L[1] - .02, L[2] + .03), (x, K[1] + .02, K[2] - .05), W * .155 + .02, g * .74, 'l' + n, a, M, .08); s.cone((x, K[1], K[2] - .05), (x, .1, K[2] + .01), g * .72, g * .6, 'k' + n, b, M, .05)
        else: s.elip((x * .9, L[1] + T * .02, L[2] + .02), (W * .18, T * .44, W * .3), 'l' + n, b, M); s.cone((x, L[1] - .04, L[2] + .06), (x, K[1] + .06, K[2] + .1), W * .17 + .02, g * .78, 'l' + n, b, M, .08); s.cone((x, K[1] + .05, K[2] + .1), (x, H * .24, K[2] - .12), g * .74, g * .55, 'k' + n, b, M, .05); s.cone((x, H * .24, K[2] - .12), (x, .07, K[2] - .02), g * .55, g * .5, 'k' + n, b, M, .04)
        z = K[2] + (.06 if fr else .03); s.elip((x, .06, z), (g * 1.02, .062, g * 1.3), 'k' + n, b, M, .04); cg = .5 + (o.get('garra', 0)) * .7
        if ty in ('alce', 'javali', 'porco'): [s.garra((x + d * g * .4, .09, z + g * .8), (x + d * g * .5, .0, z + g * 1.5), g * .5, 'k' + n, SOMBRA + .02, OSSO, n=5, seg=2) for d in (-1, 1)]
        else: [s.garra((x + d * g * .62, .055, z + g * 1.0), (x + d * g * .7, .005, z + g * (1.3 + cg * .6)), g * .2, 'k' + n, cor('#4a4036') if not o.get('garra') else cor('#d8ccb0'), OSSO, V(0, .02, 0), 4, 2) for d in (-1, 0, 1)]
    # rabo
    t0, t1 = s.os['ta'], s.os['tb']; rb = cor(o['rabo']) if isinstance(o.get('rabo'), str) else b
    if ty in ('lobo', 'leao'): te = t1 + V(0, -.16, -.34) * (1 if ty == 'lobo' else 1.3); s.fio([t0 + V(0, 0, .08), t1 + V(0, -.05, 0), te], [.075, .085 if ty == 'lobo' else .04, .02], ['ta', 'tb'], rb, M, .06); pelo(s, tubo(t1 + V(0, -.05, .1), te, .06, .03), 26, .2 if ty == 'lobo' else .1, .035, 'tb', rb, -.9, .5)
    elif urso: s.elip(t0 + V(0, 0, -.02), (.07, .07, .09), 'ta', b, M)
    else: s.cone(t0 + V(0, .02, 0), t0 + V(0, -.2, -.14), .035, .02, 'ta', b, M); s.pena(t0 + V(0, -.2, -.14), V(0, -.18, -.05), .05, 'ta', SOMBRA)
    # pelagem na silhueta
    if M == PELO or ty == 'javali':
        cr = cor(o['crista']) if o.get('crista') else mistura(a, b, .5); n = int(50 + 50 * W); L = .16 + T * .12; pelo(s, dorso((0, y + T * .1 + gib * .8, -hz * .4), (0, y + T * .1 + gib, hz * .6), T * .42, T * .42 + gib * .6), n, L, .05, 'bo', cr, -.8, .1); pelo(s, dorso(nk + V(0, 0, -.1), hb, W * .33 + gib * .3, .16 * q, 1.9), int(n * .7), L * 1.05, .05, 'bo', cr, -.7, .3)
        if ty != 'javali': pelo(s, dorso((0, y - T * .1, hz * .7), (0, y - T * .1, -hz * .6), -T * .42, -T * .36, 1.), int(n * .4), L * .7, .04, 'bo', c, -.4, .6)
        for n2 in '1234': k = s.os['l' + n2]; pelo(s, tubo((k[0], k[1], k[2]), (k[0], H * .55, k[2]), W * .16, W * .12), 8, L * .7, .04, 'l' + n2, a, -.5, .7)
    if o.get('juba'): jc = cor(o['juba']); jm = METAL if s.id == 'quimera' else PELO; pelo(s, tubo(hb + V(0, 0, -.22 * q), hb + V(0, .03, .1 * q), W * .42, .17 * q), 90, .34 * q, .06, 'he', jc, -.45, .15, jm)
    if ty == 'javali':
        for sg in (-1, 1): s.garra((sg * .09 * q, hy - .06 * q, cz + fz * .7), (sg * .17 * q, hy + .2 * q, cz + fz * .86), .035 * q, 'ja', cor('#e6dabc'), OSSO, V(sg * .06 * q, -.02, .05), 6, 5)
    if ty == 'alce':
        gc = cor(o['galho'], 1.2)
        for sg in (-1, 1):
            p0 = V(sg * .09 * q, hy + .24 * q, cz - .03); p1 = p0 + V(sg * .34, .26, -.12) * q; p2 = p1 + V(sg * .2, .4, .08) * q; s.garra(p0, p1, .045 * q, 'he', gc, CRISTAL, V(0, -.06, 0)); s.garra(p1 - V(0, .02, 0), p2, .036 * q, 'he', gc, CRISTAL, V(sg * .08, 0, 0))
            for t, L in ((.2, .26), (.5, .3), (.8, .24)): e = seg(p1, p2, t); s.garra(e, e + V(sg * -.06, L, .16) * q, .024 * q, 'he', gc, CRISTAL)
            e = seg(p0, p1, .6); s.garra(e, e + V(sg * .05, .26, .18) * q, .024 * q, 'he', gc, CRISTAL)
    if o.get('engr'):
        ec = cor(o['engr'])
        for sg in (-1, 1): roda(s, (sg * W * .5, y + .05, -hz * .4), .2 * T / .5, sg, 'tr', ec); roda(s, (sg * W * .52, y + .1, hz * .35), .16 * T / .5, sg, 'bo', esc(ec, .7))
    if o.get('asa'):
        ac = cor(o['asa'])
        for sg in (-1, 1):
            r0 = V(sg * W * .35, y + T * .5, hz * .2)
            for i in range(6): an = .25 + i * .24; d = V(sg * math.cos(an) * 1.15, math.sin(an) * .9, -.35 - i * .08); s.pena(r0 + V(0, i * .02, -i * .05), d * (1.1 - i * .06), .1, 'bo', esc(ac, .7 + i * .06), METAL)
            s.cone(r0, r0 + V(sg * .5, .34, -.1), .06, .03, 'bo', esc(ac, .7), METAL, 0)
    pel = M == PELO; n0 = s.semente
    s.desl = (lambda p: (fbm(p * V(9, 5, 14), n0) - .5) * (.045 if pel else .02) + (crista(p * 5, n0 + 3, 2) - .6) * .018 * max(1, W)) 
    s.pinta = lambda P, N, C, Mt: C * (.62 + .55 * fbm(P * 6, n0 + 5)[:, None]) * (.8 + .35 * np.clip((P[:, 1:2] - .2) / (y + .2), 0, 1))
def roda(s, c, r, sg, osso, cr, n=9):
    vs = []; c = V(*c); 
    for k in (0, .05):
        for i in range(n * 4): a = i / (n * 4) * 6.283; q = r * (1.16 if i % 4 < 2 else .92); vs.append(c + V(sg * k, math.cos(a) * q, math.sin(a) * q))
    N = n * 4; fs = [tuple(range(N, 2 * N))] + [(i, (i + 1) % N, (i + 1) % N + N, i + N) for i in range(N)]; s.malha(vs, fs, osso, cr, METAL, False); s.bola(c + V(sg * .06, 0, 0), r * .3, osso, esc(cr, .5), METAL, 6, 4, (.6, 1, 1))
def tartaruga(s, H, W, C, T, y, hz, hy, q):
    o = s.o; a, b, c = s.a, s.b, s.c; k1, k2 = cor(o['casco']), cor(o['casco2'], 1.2 if s.id == 'tartaruga_magma' else 1); mg = s.id == 'tartaruga_magma'
    s.elip((0, y + T * .2, -.02), (W * .72, T * .72, C * .58), 'bo', k1, PEDRA if mg else OSSO); s.elip((0, y - T * .1, 0), (W * .74, T * .16, C * .62), 'bo', k1, PEDRA if mg else OSSO, .03); s.elip((0, y - T * .3, 0), (W * .5, T * .2, C * .5), 'tr', c, COURO)
    R = s.R
    for i in range(16): u = i * 2.4; f = .25 + (i % 5) * .22; d = V(math.sin(f) * math.cos(u), math.cos(f), math.sin(f) * math.sin(u)); p = V(0, y + T * .2, 0) + d * V(W * .7, T * .7, C * .56); s.garra(p - d * .03, p + d * T * (.24 + .12 * R.rand()), .1 * W / .9 + .03, 'bo', k2 if i % 2 else esc(k1, 1.5), LUZ if mg and i % 3 == 0 else (PEDRA if mg else OSSO), n=5, seg=2)
    s.cone((0, y, hz * .7), (0, hy, hz + .04), .12 * q, .1 * q, 'bo', a, COURO); s.elip((0, hy + .06 * q, hz + .14 * q), (.12 * q, .11 * q, .17 * q), 'he', a, COURO, .06); s.garra((0, hy + .06 * q, hz + .24 * q), (0, hy - .08 * q, hz + .38 * q), .08 * q, 'he', esc(b, .6), OSSO, V(0, .06 * q, .02)); s.cone((0, hy - .04 * q, hz + .08 * q), (0, hy - .05 * q, hz + .26 * q), .06 * q, .03 * q, 'ja', b, COURO, .03); olhos(s, (0, hy + .11 * q, hz + .2 * q), .085 * q, .026 * q, 'ey', o.get('olho', '#ffb43c'))
    for n in '1234':
        L, K = s.os['l' + n], s.os['k' + n]; x = L[0] * 1.35; z = L[2] * 1.05; g = o.get('pata', .2) * .6; s.cone((L[0] * .9, L[1] - .02, z * .9), (x, K[1] + .03, z), g * 1.1, g * .9, 'l' + n, a, COURO, .08); s.cone((x, K[1] + .02, z), (x * 1.02, .06, z + .03), g * .9, g, 'k' + n, a, COURO, .05); [s.garra((x + d * g * .55, .05, z + g * .9), (x + d * g * .65, 0, z + g * 1.6), g * .24, 'k' + n, cor('#d8ccb0'), OSSO, n=4, seg=2) for d in (-1, 0, 1)]
    s.cone(s.os['ta'], s.os['ta'] + V(0, -T * .3, -.22), .06, .012, 'ta', a, COURO); n0 = s.semente
    def dd(p): d1, d2, _ = voronoi(p * (3.4 / W), n0); return np.where(p[..., 1] > y - T * .05, np.clip((d2 - d1) * .12, 0, .035) - .02, (fbm(p * 12, n0) - .5) * .03)
    s.desl = dd
    if mg:
        def pt(P, N, C, M): d1, d2, _ = voronoi(P * (3.4 / W), n0); m = ((d2 - d1) < .14) & (P[:, 1] > y - T * .1) & (M == PEDRA); C = C.copy(); C[m] = cor('#ff7a1a', 1.6); s._luz = m; return C
        s.pinta = pt
# ---------------------------------------------------------------- pedra, gelo, yeti, ímã
def golem(s):
    id = s.id; gelo = id in ('colosso', 'golem_gelo', 'trol_vitreo'); yeti = id == 'yeti'; ima = id == 'grande_ima'; a, b, c = s.a, s.b, s.c; e = (s.pal + [cor('#ffb43c')])[3]; cg = {'colosso': ('#8fb4c4', '#6f94a8', '#b8d8e4'), 'golem_gelo': ('#a8ccd8', '#86b0c4', '#d0eaf2'), 'trol_vitreo': ('#8a7ab8', '#6a5a98', '#b8a0d8'), 'grande_ima': ('#8a2a24', '#5a5e64', '#9aa0a6'), 'yeti': ('#c8ccd0', '#98a0a8', '#788088')}.get(id); (a, b, c) = [cor(x) for x in cg] if cg else (a, b, c); m = CRISTAL if gelo else PELO if yeti else METAL if ima else PEDRA; O = s.os; s.k = .14 if yeti else .05; s.tris = 3600 if id == 'colosso' else 2600; s.res = 96; R = s.R
    s.elip((0, 1.42, -.02), (.66, .52, .46), 'to', a, m); s.elip((0, 1.7, -.12), (.62, .34, .42), 'to', c if not yeti else a, m); s.elip((0, .98, .02), (.4, .32, .34), 'hi', b, m); s.elip((0, 1.2, .16), (.42, .3, .32), 'to', c, m); s.cone((0, 1.66, .06), (0, 1.8, .3), .26, .2, 'to', b, m); s.elip((0, 1.84, .34), (.22, .2, .24), 'he', b, m, .05); s.cone((0, 1.72, .36), (0, 1.68, .5), .16, .11, 'he', c, m, .04); s.elip((0, 1.93, .5), (.2, .05, .07), 'he', a, m, .03)
    olhos(s, (0, 1.87, .55), .095, .036, 'he', '#ffb43c' if not (gelo or yeti or ima) else {'colosso': '#9ff2ff', 'golem_gelo': '#7fe3ff', 'trol_vitreo': '#ff9ae8', 'yeti': '#5fd0ff', 'grande_ima': '#7fffe0'}[id])
    for sg, A, F, w in ((-1, 'aR', 'fR', 'we'), (1, 'aL', 'fL', None)):
        big = 1 + (.12 if sg < 0 else 0); s.elip((sg * .8, 1.6, 0), (.3 * big, .3 * big, .32 * big), A, a, m); s.cone((sg * .84, 1.5, 0), (sg * .9, 1.04, .02), .21, .2, A, c, m); s.cone((sg * .9, 1.02, .02), (sg * .94, .56, .06), .21, .3 * big, F, a, m); s.elip((sg * .95, .42, .08), (.27 * big, .25 * big, .29 * big), F, b, m)
        for d in range(4): s.cone((sg * (.82 + d * .085), .34, .2), (sg * (.84 + d * .08), .16, .24), .07, .055, F, b, m, .03) if not yeti else s.garra((sg * (.8 + d * .09), .28, .24), (sg * (.8 + d * .095), .02, .36), .04, F, cor('#3a4048'), OSSO, V(0, 0, .05))
    for sg, L, K in ((-1, 'lR', 'sR'), (1, 'lL', 'sL')): s.cone((sg * .27, .84, 0), (sg * .32, .44, .02), .26, .22, L, c, m); s.cone((sg * .32, .42, .02), (sg * .33, .12, .02), .22, .25, K, a, m); s.elip((sg * .34, .08, .1), (.25, .1, .32), K, b, m)
    n0 = s.semente
    if yeti:
        pelo(s, tubo((0, .9, 0), (0, 1.75, -.05), .42, .62), 150, .3, .07, 'to', a, -.1, .9); pelo(s, tubo((0, .7, 0), (0, 1.02, 0), .38, .42), 40, .26, .07, 'hi', b, 0, 1)
        for sg, A, F, L, K in ((-1, 'aR', 'fR', 'lR', 'sR'), (1, 'aL', 'fL', 'lL', 'sL')): pelo(s, tubo((sg * .8, 1.7, 0), (sg * .9, 1.05, 0), .28, .2), 36, .28, .07, A, a, 0, 1); pelo(s, tubo((sg * .9, 1.02, 0), (sg * .94, .5, .05), .2, .28), 34, .26, .07, F, b, 0, 1); pelo(s, tubo((sg * .28, .8, 0), (sg * .33, .2, 0), .24, .24), 30, .24, .07, L, b, 0, 1); s.garra((sg * .17, 1.98, .28), (sg * .5, 2.3, .16), .07, 'he', cor('#4a5058'), OSSO, V(sg * .14, -.05, -.06), 6, 5)
        dentes(s, (-.1, 1.75, .56), (.1, 1.75, .56), 5, .08, 'he'); s.cava((0, 1.7, .56), (.12, .05, .1)); s.desl = lambda p: (fbm(p * V(9, 4, 9), n0) - .5) * .06; s.pinta = lambda P, N, C, M: C * (.65 + .5 * fbm(P * 5, n0)[:, None]); return
    def dd(p): d1, d2, i = voronoi(p * (3.2 if not gelo else 2.6), n0); return (i - .5) * (.1 if not ima else .03) - np.clip(.07 - (d2 - d1) * .5, 0, .07) * (.8 if not ima else .3) + (fbm(p * 14, n0) - .5) * .025
    s.desl = dd
    fis = {'pedregulho': '#ff9a2a', 'filhote_pedra': None, 'colosso': '#7fe8ff', 'golem_gelo': '#4fc0ff', 'trol_vitreo': '#ff7ae0', 'grande_ima': '#5fffd0'}.get(id)
    s.elip((0, 1.36, .42), (.14, .17, .08), 'to', esc(e, 1), m, .02); s.garra((0, 1.56, .46), (0, 1.12, .47), .13, 'to', cor(fis or '#ffb43c', 1.8), LUZ, V(0, 0, .06), 4, 2)
    def pt(P, N, C, M): d1, d2, i = voronoi(P * (3.2 if not gelo else 2.6), n0); C = C * (.55 + .75 * i[:, None]) * (.75 + .4 * fbm(P * 8, n0)[:, None]); q = (d2 - d1) < .045; s._luz = q & (ruido(P * 1.6, n0) > .62) & (M != LUZ) if fis else None; C[q & (M != LUZ)] *= .4; C[s._luz if s._luz is not None else q & False] = cor(fis or '#ffffff', 1.1); return C
    s.pinta = pt
    if id in ('colosso', 'golem_gelo', 'trol_vitreo'):
        for i in range(22 if id != 'golem_gelo' else 14): u = R.rand() * 2 - 1; p = V(u * .55, 1.75 + R.rand() * .2 - abs(u) * .1, -.2 - R.rand() * .22); d = V(u * .7 + R.normal() * .2, 1.1, -.55 + R.normal() * .3); s.garra(p, p + d / np.linalg.norm(d) * (.4 + R.rand() * .6), .07 + R.rand() * .05, 'to', esc(c, 1.2 + R.rand() * .5), CRISTAL, n=5, seg=2)
        for sg, F in ((-1, 'fR'), (1, 'fL')): [s.garra((sg * 1.1, .9 - i * .17, 0), (sg * (1.5 - i * .06), 1.06 - i * .14, -.1), .06, F, esc(c, 1.4), CRISTAL, n=5, seg=2) for i in range(4)]
    else:
        mu = cor(s.o.get('musgo', '#5f7a3a'), .8)
        if id != 'grande_ima': pelo(s, dorso((0, 1.72, -.3), (0, 1.8, .16), .36, .3, 1.5), 60, .14, .05, 'to', mu, 0, .1, PELO); [s.fio([V(sg * .5, 1.9, .1), V(sg * .58, 1.5, .4), V(sg * .5, 1.1, .42)], [.03, .024, .01], 'to', cor('#4a3a24'), MADEIRA, .01) for sg in (-1, 1)]
        else: [roda(s, (sg * .5, 1.9, -.1), .22, sg, 'to', cor('#59666a')) for sg in (-1, 1)]; [s.bola((x, 1.1 + (i % 3) * .3, .42 - abs(x) * .3), .035, 'to', cor('#2a3034'), METAL, 6, 4) for i, x in enumerate((-.4, -.3, .3, .4, .36, -.36))]
    if id == 'grande_ima':
        for sg, F in ((-1, 'fR'), (1, 'fL')): s.garra((sg * .8, .4, .3), (sg * .72, .1, .62), .12, F, cor('#c8322a'), METAL, V(-sg * .1, 0, .1), 6, 4); s.garra((sg * 1.1, .4, .3), (sg * 1.2, .1, .62), .12, F, cor('#c8322a'), METAL, V(sg * .1, 0, .1), 6, 4)
# ---------------------------------------------------------------- aproveita as peças do modelo em blocos
def pecas(s, filtro=None, r=.5, m=PELE, k=None, duro=False, ch=.1, esc_=1.0, cork=.8, nit=None):
    """transforma as caixas do modelo antigo em volumes arredondados, ou em peças nítidas quando duro"""
    for q in s.d['pecas']:
        M = np.array(q['m'], np.float32).reshape(4, 4).T; h = np.array(q['s']) / 2 * esc_; o = s.nomes[q['b']]
        if filtro and not filtro(o, M[:3, 3], h, q): continue
        c = cor(q['c'], cork); mt = m(q) if callable(m) else m; tp, tz = q['t'], q['tz']; mx, mn = max(h), min(h)
        if q['g'] and mx < .3: s.bloco(M, h, o, cor(q['c'], 1.6), LUZ, .2, tp, tz); continue
        if tp < .42 and h[1] > .1: a = (M @ np.array([0, -h[1], 0, 1]))[:3]; b = (M @ np.array([0, h[1], 0, 1]))[:3]; s.garra(a, b, (h[0] + h[2]) * .55, o, c, mt if mt in (CRISTAL, METAL, PEDRA) else OSSO, n=6, seg=3); continue
        if duro or mx < .11 or (nit and nit(o, h, q)): s.bloco(M, np.maximum(h, .006), o, c, mt, ch, tp, tz)
        else: s.caixa(M, h, mn * r, o, c, mt, k, tp, tz)
def membro(s, pts, rs, ossos, cr, m, no=.0):
    s.fio(pts, rs, ossos, cr, m, .07)
    for i, p in enumerate(pts[1:-1]): s.elip(p, (rs[i + 1] * (1.15 + no),) * 3, ossos[min(i + 1, len(ossos) - 1)], cr, m, .04)
def mao(s, p, d, osso, cr, r=.05, tam=.16, m=PELE, garra=1, sg=1, n=4):
    p = V(*p); d = V(*d); d = d / np.linalg.norm(d); E, _ = eixo(p, p + d); s.elip(p + d * r * .6, (r * 1.2, r * 1.2, r * 1.0), osso, cr, m, .04)
    for i in range(n): a = (i / (n - 1) - .5) * 1.9; q = E[0] * math.sin(a) + d * math.cos(a) * .9 + E[1] * .1; k1 = p + q * r * 1.2; k2 = k1 + (d + E[0] * math.sin(a) * .5) * tam * .5; s.cone(k1, k2, r * .34, r * .26, osso, cr, m, .02); (s.garra(k2, k2 + (d * .8 + E[1] * -.5) * tam * .5, r * .24, osso, cor('#2a2420'), OSSO, n=4, seg=2) if garra else s.cone(k2, k2 + d * tam * .3, r * .26, r * .16, osso, cr, m, .02))
def boca(s, c, w, h, osso, prof=.1, nd=7, tam=.07, sob=1, cr='#d8cba8', luz=None):
    c = V(*c); s.cava(c, (w, h, prof), .03); dentes(s, c + V(-w * .85, h * .7, 0), c + V(w * .85, h * .7, 0), nd, tam, osso, 1, cr, z=-.02)
    if sob: dentes(s, c + V(-w * .8, -h * .7, -.01), c + V(w * .8, -h * .7, -.01), nd - 1, tam * .8, osso, -1, cr, z=-.02)
    if luz: s.bola(c - V(0, 0, prof * .5), min(w, h) * .8, osso, cor(luz, 1.5), LUZ, 7, 4, (w / min(w, h) * .8, .7, .3))
def raizes(s, c, n, L, r, osso, cr, y0=0, m=MADEIRA):
    for i in range(n): a = i / n * 6.283 + s.R.rand() * .4; d = V(math.cos(a), 0, math.sin(a)); p = V(*c); s.fio([p, p + d * L * .5 + V(0, -abs(p[1] - y0) * .55, 0), p + d * L + V(0, y0 - p[1] + .02, 0)], [r, r * .7, r * .25], osso, cr, m, .05)
def tex(s, amp=.03, f=8, amp2=.02, esticar=(1, 1, 1)): n0 = s.semente; e = V(*esticar); s.desl = lambda p: (fbm(p * f * e, n0) - .5) * amp * 2 + (crista(p * f * .5 * e, n0 + 3, 2) - .6) * amp2
def suja(s, a=.55, b=.7, f=5): n0 = s.semente; s.pinta = lambda P, N, C, M: np.where((M == LUZ)[:, None], C, C * (a + b * fbm(P * f, n0)[:, None]))
# ---------------------------------------------------------------- coisas
def coisa(s):
    o = s.o; f = o['forma']; O = s.os; H = o.get('h', 1); W = o.get('w', .8); L = o.get('perna', .3); y0 = L; yc = L + H * .5; hw = W / 2; a, b, c = s.a, s.b, s.c; s.k = .1; s.tris = int(1700 + 900 * min(W, 1.6)); ol = o.get('olho', '#ffb43c'); R = s.R; tem = o.get('braco', 1) != 0; eye = O['ey']; m = {'pedra': PEDRA, 'toco': MADEIRA, 'coral': OSSO, 'cacto': PELE, 'vaso': PEDRA, 'boca': PELE, 'cristal': CRISTAL, 'cubo': METAL, 'cera': LIMO, 'nabo': PELE, 'noz': MADEIRA, 'pincel': OSSO, 'casa': MADEIRA, 'boneco': LIMO}[f]
    e0 = V(0, eye[1], hw * .8); mold = lambda z=0: None
    if f == 'pedra':
        s.elip((0, yc, 0), (hw * 1.05, H * .56, hw * .95), 'to', a, m); s.elip((hw * .3, yc + H * .18, -hw * .2), (hw * .7, H * .4, hw * .7), 'to', c, m); s.elip((0, yc + H * .12, hw * .62), (hw * .7, H * .1, hw * .34), 'to', b, m, .04); olhos(s, (0, yc + H * .0, hw * .86), W * .19, W * .055, 'ey', ol if o.get('olho') else '#ff9a2a'); s.cava((0, yc - H * .22, hw * .95), (W * .24, H * .035, W * .2)); n0 = s.semente; fr = 2.6 / W
        s.desl = lambda p: (voronoi(p * fr, n0)[2] - .5) * W * .13 - np.clip(.06 - (lambda t: t[1] - t[0])(voronoi(p * fr, n0)) * .4, 0, .06) + (fbm(p * 13, n0) - .5) * .03
        if o.get('minerio'):
            mc = cor(o['minerio'], 1.15); mt = CRISTAL if s.id == 'seixo_cristal' else METAL
            for i in range(9 if mt == METAL else 12): u = R.rand() * 6.283; v = .1 + R.rand() * 1.2; d = V(math.cos(u) * math.sin(v), math.cos(v), math.sin(u) * math.sin(v) - .1); p = V(0, yc, 0) + d * V(hw, H * .52, hw) * .9; s.garra(p, p + d * W * (.16 + .2 * R.rand()), W * .1, 'to', mc, mt, n=5 if mt == CRISTAL else 6, seg=2)
        if o.get('musgo'): pelo(s, dorso((0, yc + H * .2, -hw * .6), (0, yc + H * .2, hw * .5), H * .36, H * .3, 1.2), 90, .16, .06, 'to', cor(o['musgo'], .7), 0, .1); raizes(s, (0, yc + H * .5, 0), 3, hw, .05, 'to', cor('#4a3a24'), yc)
        suja(s, .5, .85, 6)
    if f == 'toco':
        s.cone((0, y0 + .02, 0), (0, yc, .02), hw * .92, hw * .72, 'to', a, m); s.cone((0, yc, .02), (0, y0 + H, -.02), hw * .72, hw * .8, 'to', a, m); s.cava((0, y0 + H * 1.02, 0), (hw * .5, H * .12, hw * .5)); n0 = s.semente; s.desl = lambda p: (crista(np.stack([np.arctan2(p[..., 0], p[..., 2]) * 3.2, p[..., 1] * 1.6, p[..., 0] * .4], -1), n0, 3) - .5) * W * .16 + (fbm(p * 11, n0) - .5) * .03
        olhos(s, (0, eye[1] + .02, hw * .74), W * .17, W * .07, 'ey', ol if o.get('olho') else '#ffc94a', h=.8); boca(s, (0, eye[1] - H * .26, hw * .82), W * .27, H * .06, 'to', .16, 6, .08, 1, '#6a4a2c'); s.cone((0, eye[1] + .01, hw * .72), (0, eye[1] - .1, hw * 1.02), .05, .02, 'to', b, m, .03)
        for i in range(5): an = i * 1.3 + .3; d = V(math.cos(an), 0, math.sin(an)); q = V(0, y0 + H * .95, 0) + d * hw * .6; e = q + d * .22 + V(0, .3 + R.rand() * .3, 0); s.fio([q, e, e + V(R.normal() * .12, .22, R.normal() * .12)], [.05, .03, .008], 'to', b, m, .04); [s.pena(e + V(R.normal() * .05, R.rand() * .15, R.normal() * .05), V(R.normal(), R.rand() * .6, R.normal()) * .16, .06, 'to', esc(cor(o.get('folha', '#6a7a3a')), .5 + R.rand() * .5), PELO, 2) for _ in range(6)] if not o.get('lapide') else None
        if o.get('cogu'): [cogu(s, V(math.cos(u) * hw * .8, y0 + H * v, math.sin(u) * hw * .8), V(math.cos(u), .6, math.sin(u)), .12, 'to', cor(o['cogu'])) for u, v in ((.6, .5), (2.4, .7), (3.6, .35), (5.4, .6), (.1, .8))]
        if o.get('lapide'): M = np.eye(4); M[:3, 3] = (0, y0 + H * .72, hw * .3); s.bloco(M, (W * .34, H * .46, .09), 'to', cor('#8a8c88', .8), PEDRA, .2); s.bola((0, y0 + H * 1.16, hw * .3), W * .33, 'to', cor('#8a8c88', .8), PEDRA, 12, 6, (1, .8, .28)); [s.pena((W * .2 * i, y0 + H * 1.2, hw * .42), V(.1 * i, -.3, .05), .05, 'to', cor('#5a6a3a')) for i in (-1, 0, 1)]
        suja(s, .45, .85, 5)
    if f == 'boneco':
        s.elip((0, y0 + H * .26, 0), (hw, H * .32, hw), 'to', a, m); s.elip((0, y0 + H * .66, 0), (hw * .76, H * .26, hw * .74), 'to', a, m); s.elip((0, y0 + H * 1.02, .03), (hw * .58, H * .22, hw * .56), 'he', c, m); olhos(s, (0, y0 + H * 1.07, hw * .5), W * .13, W * .05, 'ey', '#7fe8ff'); s.garra((0, y0 + H * .99, hw * .5), (.05, y0 + H * .94, hw * 1.25), .07, 'ey', cor('#c85a1a'), OSSO, V(0, .05, 0), 7, 5); boca(s, (0, y0 + H * .87, hw * .52), W * .24, H * .045, 'to', .12, 9, .07, 1, '#cfe4ee'); cartola(s, V(0, y0 + H * 1.2, 0), W * .36, 'he'); [s.bola((0, y0 + H * (.3 + i * .17), hw * (1. - i * .14)), .05, 'to', cor('#1a1a1c'), PEDRA) for i in range(3)]
        n0 = s.semente; s.desl = lambda p: (fbm(p * 5, n0) - .5) * .1; [s.garra((x, y0 + H * .5, hw * .55), (x * 1.1, y0 + H * .5 - .2 - R.rand() * .15, hw * .62), .025, 'to', cor('#cfeefa'), CRISTAL) for x in np.linspace(-hw * .7, hw * .7, 7)]; suja(s, .7, .5)
    if f == 'coral':
        s.elip((0, yc - H * .1, 0), (hw * .82, H * .44, hw * .7), 'to', a, m); s.elip((0, yc + H * .3, 0), (hw * .7, H * .26, hw * .62), 'to', b, m); olhos(s, (0, eye[1], hw * .66), W * .16, W * .06, 'ey', '#fff0b0'); n0 = s.semente
        if o.get('cerebro'): s.desl = lambda p: (crista(p * 4.2 + fbm(p * 2, n0)[..., None] * 2, n0, 1) - .5) * .15; boca(s, (0, eye[1] - H * .28, hw * .72), W * .22, H * .06, 'to', .12, 8, .07)
        else: s.desl = lambda p: (crista(p * 6, n0, 2) - .55) * .07; boca(s, (0, eye[1] - H * .2, hw * .66), W * .2, H * .05, 'to', .12, 7, .07)
        for i in range(9 if not o.get('cerebro') else 5): an = i * 2.4; r = hw * .55; q = V(math.cos(an) * r, y0 + H * .85, math.sin(an) * r); e = q + V(math.cos(an) * .2, .26 + R.rand() * .2, math.sin(an) * .2); s.fio([q, e], [.075, .05], 'to', c, m, .06); [s.fio([e, e + V(R.normal() * .16, .2 + R.rand() * .12, R.normal() * .16)], [.045, .02], 'to', c, m, .03) for _ in range(3)]
        suja(s, .6, .6)
    if f == 'cacto':
        s.cone((0, y0, 0), (0, y0 + H * .9, 0), hw * .8, hw * .72, 'to', a, m); s.elip((0, y0 + H * .95, 0), (hw * .72, H * .14, hw * .72), 'to', a, m); s.desl = lambda p: np.cos(np.arctan2(p[..., 0], p[..., 2]) * 11) * .035 - .01; olhos(s, (0, eye[1], hw * .7), W * .18, W * .07, 'ey', '#ffd45e', h=.5); boca(s, (0, eye[1] - H * .24, hw * .74), W * .24, H * .06, 'to', .14, 8, .08, 1, '#e8f0c0')
        for i in range(110): an = (i % 11) / 11 * 6.283; y = y0 + H * (.05 + R.rand() * .95); d = V(math.sin(an), .1, math.cos(an)); p = V(0, y, 0) + d * hw * .8; s.garra(p, p + d * .11, .011, 'to', cor('#e8e4b8'), OSSO, n=3, seg=1)
        if o.get('sombreiro'): chapeu(s, V(0, y0 + H * 1.02, 0), W * .95, .1, W * .36, .26, 'to', cor('#a8854a'), cor('#8a2a22'), PANO)
        suja(s, .6, .6)
    if f == 'vaso':
        pr = [(0, .5), (.12, .74), (.4, 1.0), (.66, .92), (.84, .62), (.92, .6), (1., .78)]; [s.cone((0, y0 + H * p[0], 0), (0, y0 + H * q[0], 0), hw * p[1], hw * q[1], 'to', a if i % 2 else b, m, .05) for i, (p, q) in enumerate(zip(pr, pr[1:]))]; s.cava((0, y0 + H * 1.02, 0), (hw * .6, H * .16, hw * .6)); olhos(s, (0, eye[1], hw * .9), W * .18, W * .07, 'ey', ol if o.get('olho') else '#ff7a2a', h=.55); boca(s, (0, eye[1] - H * .22, hw * .98), W * .22, H * .05, 'to', .16, 7, .07, 1, '#e8d8b0'); n0 = s.semente; s.desl = lambda p: -np.clip(.05 - np.abs(ruido(p * 3, n0) - .5) * 1.2, 0, .05) + (fbm(p * 12, n0) - .5) * .02
        if o.get('planta'): [s.fio([V(R.normal() * .1, y0 + H * .95, R.normal() * .1), V(math.cos(u) * .3, y0 + H * 1.35, math.sin(u) * .3), V(math.cos(u) * .62, y0 + H * (1.1 + R.rand() * .5), math.sin(u) * .62)], [.05, .035, .01], 'to', cor('#3a5a2a'), MADEIRA, .02) for u in np.arange(6) * 1.05]; [s.pena(V(math.cos(u) * r, y0 + H * (1.2 + .1 * R.rand()), math.sin(u) * r), V(math.cos(u) * .3, .1 + R.normal() * .2, math.sin(u) * .3), .1, 'to', esc(cor(o['planta']), .4 + .5 * R.rand()), PELO, 2) for u in np.arange(18) * .7 for r in (.25, .45)]
        else: [s.pena(V(math.cos(u) * hw * .95, y0 + H * .4, math.sin(u) * hw * .95), V(math.cos(u) * .05, -.35 * H, math.sin(u) * .05), .06, 'to', cor('#cbb588', .7), PANO) for u in np.arange(20) * .32]
        suja(s, .5, .8)
    if f == 'boca':
        s.elip((0, yc, -.06), (hw * 1.02, H * .56, hw * .9), 'to', a, m); s.elip((0, yc + H * .3, hw * .3), (hw * .8, H * .22, hw * .6), 'to', b, m); s.cava((0, yc - H * .06, hw * .9), (hw * .82, H * .3, hw * .9), .06); s.elip((0, yc - H * .3, hw * .5), (hw * .4, H * .07, hw * .7), 'to', cor('#8a2a34'), LIMO, .03); [dentes(s, (-hw * .74, yc + H * .2, hw * z), (hw * .74, yc + H * .2, hw * z), 9, .2, 'to', 1, r=.045) for z in (.78, .5)]; [dentes(s, (-hw * .7, yc - H * .34, hw * z), (hw * .7, yc - H * .34, hw * z), 8, .18, 'to', -1, r=.042) for z in (.82, .55)]; [s.bola((x, yc + H * (.44 + .06 * (i % 2)), hw * .56), .055 + .02 * (i % 3), 'ey', cor('#ffd45e', 1.4), LUZ, 7, 4) for i, x in enumerate(np.linspace(-hw * .6, hw * .6, 5))]; [s.garra((x, yc + H * .5, -.1), (x * 1.3, yc + H * .5 + .3, -.3), .07, 'to', cor('#3a2430'), OSSO, V(0, .05, .1), 6, 4) for x in (-hw * .6, -hw * .2, hw * .2, hw * .6)]; tex(s, .05, 6, .04); suja(s, .5, .8)
    if f == 'cristal':
        s.elip((0, y0 + H * .2, 0), (hw, H * .26, hw * .9), 'to', esc(a, .6), PEDRA); n0 = s.semente; s.desl = lambda p: (voronoi(p * 3, n0)[2] - .5) * .12
        for i in range(17): an = i * 2.4; r = hw * (.1 + .75 * (i / 17)); q = V(math.cos(an) * r, y0 + H * .16, math.sin(an) * r); t = H * (1.05 - .6 * i / 17) * (.8 + R.rand() * .4); s.garra(q, q + V(math.cos(an) * t * .4 * i / 17, t, math.sin(an) * t * .4 * i / 17), .1 + .07 * (1 - i / 17), 'to', esc([a, b, c][i % 3], 1.4), CRISTAL, n=6, seg=2)
        olhos(s, (0, y0 + H * .2, hw * .84), W * .18, W * .06, 'ey', '#eaffff')
    if f == 'cera':
        s.cone((0, y0, 0), (0, y0 + H, 0), hw * .95, hw * .5, 'to', a, m); [s.fio([V(math.cos(u) * hw * .5, y0 + H * .9, math.sin(u) * hw * .5), V(math.cos(u) * hw * .8, y0 + H * (.1 + .5 * R.rand()), math.sin(u) * hw * .8)], [.05, .09], 'to', c, m, .06) for u in np.arange(11) * .57]; olhos(s, (0, eye[1], hw * .56), W * .15, W * .09, 'ey', '#ff9a3c', h=1.3); s.cava((0, eye[1] - H * .24, hw * .7), (W * .13, H * .12, W * .2)); s.cone((0, y0 + H, 0), (0, y0 + H + .12, 0), .02, .014, 'he', SOMBRA, PANO, 0); s.garra((0, y0 + H + .1, 0), (.02, y0 + H + .42, 0), .06, 'he', cor('#ffb43c', 1.8), LUZ, V(.03, 0, 0), 6, 4); suja(s, .7, .45)
    if f == 'nabo':
        esp = o.get('espelho'); mt = METAL if esp else m; s.elip((0, yc, 0), (hw * .92, H * .5, hw * .86), 'to', a, mt); s.cone((0, y0 + H * .2, 0), (0, y0 - .02, .02), hw * .5, .03, 'to', c, mt); olhos(s, (0, eye[1], hw * .8), W * .19, W * .075, 'ey', '#ff5a4a' if not esp else '#dffaff'); boca(s, (0, eye[1] - H * .24, hw * .8), W * .27, H * .08, 'to', .16, 10, .07)
        for i in range(8): u = i * .8; s.pena(V(math.cos(u) * .07, y0 + H * .92, math.sin(u) * .07), V(math.cos(u) * .35, .6 + .2 * R.rand(), math.sin(u) * .35), .11, 'he', esc(cor('#5a7a34'), .5 + R.rand() * .6), PELO, 2)
        if o.get('gravata'): s.garra((0, y0 + H * .24, hw * .8), (-.2, y0 + H * .3, hw * .86), .08, 'to', cor(o['gravata'], .7), PANO); s.garra((0, y0 + H * .24, hw * .8), (.2, y0 + H * .3, hw * .86), .08, 'to', cor(o['gravata'], .7), PANO)
        [s.fio([V(math.cos(u) * hw * .5, y0 + H * .3, math.sin(u) * hw * .5), V(math.cos(u) * hw * .9, y0 + H * .05, math.sin(u) * hw * .9)], [.02, .005], 'to', c, mt, .02) for u in np.arange(9) * .7]; facetas(s, W) if esp else tex(s, .03, 7, .04, (1, 3, 1)); suja(s, .65, .5)
    if f == 'noz':
        esp = o.get('espelho'); mt = METAL if esp else m; s.elip((0, yc, 0), (hw * .98, H * .52, hw * .92), 'to', a, mt); n0 = s.semente; s.desl = lambda p: (crista(p * 3.6 / W + fbm(p * 3, n0)[..., None] * 1.4, n0, 2) - .5) * W * .13 - np.clip(.05 - np.abs(p[..., 0]) * .8, 0, .05); olhos(s, (0, eye[1], hw * .84), W * .2, W * .075, 'ey', ol if o.get('olho') else ('#dffaff' if esp else '#ff6a2a')); boca(s, (0, eye[1] - H * .26, hw * .84), W * .3, H * .07, 'to', .16, 9, .08)
        if esp: facetas(s, W)
        if o.get('elmo'): ec = cor(o['elmo'], .8); s.bola((0, yc + H * .16, 0), hw * 1.08, 'to', ec, METAL, 14, 5, (1, .92, 1)); s.garra((0, yc + H * .62, 0), (0, yc + H * .98, 0), .07, 'to', ec, METAL); [s.garra((sg * hw * .9, yc + H * .3, 0), (sg * hw * 1.5, yc + H * .56, .08), .08, 'to', cor('#d8ccb0'), OSSO, V(0, -.08, 0), 6, 4) for sg in (-1, 1)]
        suja(s, .5, .7)
    if f in ('cubo', 'casa', 'pincel'): pecas(s, lambda oo, p, h, q: oo not in ('aR', 'fR', 'aL', 'fL', 'lR', 'sR', 'lL', 'sL', 'ey'), duro=True, m=lambda q: METAL if f == 'cubo' else (PEDRA if q['c'].lower() in ('#8b989c', '#59666a', '#7b8582') else MADEIRA) if f == 'casa' else OSSO, ch=.12, cork=.7); s.tris = 900; olhos(s, (0, eye[1], hw * (1.0 if f != 'pincel' else .8) + .02), W * .2 * (1 if f != 'pincel' else .9), W * (.07 if f != 'casa' else .05), 'ey', {'forjado': '#ff8a2a', 'larva_radio': '#a8f0d0', 'lata_endiabrada': '#ff3a2a', 'casa_andante': '#ffd45e', 'pilha_andante': '#ffe35e'}.get(s.id, '#ff5a4a'), fundo=0); suja(s, .45, .8, 6)
    if s.id == 'forjado': [s.garra((x, y0 + H * .3, hw + .02), (x * 1.1, y0 + H * .62, hw + .1), .07, 'to', cor('#ff8a2a', 1.8), LUZ, V(.02, 0, .04), 5, 3) for x in (-.24, -.08, .08, .24)]; [s.cone((sg * .3, y0 + H * .95, -.2), (sg * .34, y0 + H * 1.4, -.24), .09, .08, 'to', cor('#2a2624'), METAL, 0) for sg in (-1, 1)]
    if s.id == 'casa_andante': [s.pena((R.normal() * hw * .7, y0 + H * (1 + .3 * R.rand()), R.normal() * hw * .6), V(R.normal() * .1, -.2, R.normal() * .1), .09, 'to', cor('#4a5a34'), PELO, 2) for _ in range(40)]; boca(s, (0, y0 + H * .34, hw * 1.04), .2, .24, 'to', .1, 6, .1)
    if s.id == 'rascunho': [s.pena((R.normal() * .12, y0 + H * (.2 + .6 * R.rand()), R.normal() * .12), V(R.normal() * .2, -.24, R.normal() * .2), .05, 'to', esc(cor('#ded6c4'), .4 + .6 * R.rand()), PANO) for _ in range(36)]
    # pernas e braços de verdade
    pc = esc(b, .75); pm = {CRISTAL: PEDRA, LIMO: LIMO}.get(m, m if m != OSSO else OSSO)
    if L > .1:
        for sg, l, k in ((-1, 'lR', 'sR'), (1, 'lL', 'sL')):
            A, K = O[l], O[k]; rr = .075 + W * .05; joe = 1.35 if s.id == 'casa_andante' else 1
            if s.id == 'casa_andante': s.fio([A + V(0, .1, 0), V(A[0] * 1.5, A[1] * .62, .22), V(A[0] * 1.35, .28, -.12), V(A[0] * 1.4, .06, .1)], [.13, .09, .07, .06], [l, k, k], cor('#b8862a'), COURO, .05); [s.garra((A[0] * 1.4, .08, .1), (A[0] * 1.4 + d * .2, .01, .4 - abs(d) * .1), .05, k, cor('#3a2a1a'), OSSO, V(0, .05, 0), 5, 3) for d in (-1, 0, 1)]
            else: s.cone(A + V(0, .08, 0), K + V(0, 0, .02), rr * 1.2, rr, l, pc, pm, .08); s.cone(K + V(0, .0, .02), (K[0], .06, .02), rr, rr * .95, k, pc, pm, .05); s.elip((K[0], .055, .09), (rr * 1.25, .06, rr * 1.8), k, pc, pm, .05); [s.garra((K[0] + d * rr * .7, .05, .09 + rr * 1.4), (K[0] + d * rr * .8, 0, .12 + rr * 2.3), rr * .3, k, cor('#2a2420'), OSSO, n=4, seg=2) for d in (-1, 0, 1)]
    if tem:
        for sg, A, F in ((-1, 'aR', 'fR'), (1, 'aL', 'fL')):
            p, q = O[A], O[F]; w = O['we'] * V(-sg, 1, 1); rr = .05 + W * .035; p2 = V(sg * (abs(p[0]) * .86), p[1] + .06, 0); el = V(sg * (abs(q[0]) + .1), q[1] + .02, -.05); wr = V(sg * (abs(w[0]) + .06), max(.16, w[1] - .12), .1); s.fio([p2, el], [rr * 1.25, rr * .8], A, pc, pm, .06); s.fio([el, wr], [rr * .85, rr * .8], F, pc, pm, .04); s.elip(el, (rr * 1.05,) * 3, F, pc, pm, .03); mao(s, wr, (0, -1, .35), F, pc, rr * 1.1, .2, pm)
def facetas(s, W): n0 = s.semente; ant = s.desl; s.desl = lambda p: (voronoi(p * 5 / W, n0)[2] - .5) * .08 - np.clip(.03 - (lambda t: t[1] - t[0])(voronoi(p * 5 / W, n0)) * .25, 0, .03)
def cogu(s, p, d, r, osso, cr): d = d / np.linalg.norm(d); s.garra(p - d * r * .3, p + d * r * .9, r * .3, osso, cor('#d8d0b8', .8), OSSO, n=6, seg=1); s.bola(p + d * r * .8, r, osso, cr, LIMO, 9, 5, (1, .55, 1))
def lathe(s, c, prof, osso, cr, m, n=14, inc=0):
    vs = []; fs = []; c = V(*c)
    for (r, y) in prof:
        for j in range(n): a = j / n * 6.283; vs.append(c + V(math.cos(a) * r, y + math.cos(a) * r * inc, math.sin(a) * r))
    for i in range(len(prof) - 1):
        for j in range(n): x, y = i * n + j, i * n + (j + 1) % n; fs.append((x, y, y + n, x + n))
    v = np.array(vs, np.float32); f = np.array([(q[0], q[1], q[2]) for q in fs] + [(q[0], q[2], q[3]) for q in fs]); s.malha(v, fs, osso, cr, m); return s
def cartola(s, c, r, osso, cr=None, fx=None): cr = cor('#1a1a1e') if cr is None else cr; fx = cor('#8a2a22') if fx is None else fx; lathe(s, c, [(0.01, .02), (r * 1.6, .0), (r * 1.62, .03), (r, .05), (r * .94, .2), (r * 1.08, r * 1.7), (.01, r * 1.72)], osso, cr, PANO, 14, .06); lathe(s, c, [(r * 1.03, .06), (r * 1.02, .14)], osso, fx, PANO, 14, .06)
def chapeu(s, c, aba, ha, copa, hc, osso, cr, fx, m=PANO): lathe(s, c, [(.01, .0), (aba * .6, -.02), (aba, .04 + ha * .2), (aba * 1.02, .07 + ha * .2), (copa * 1.05, .05), (copa, hc * .6), (copa * .7, hc), (.01, hc * .96)], osso, cr, m, 18, .04); lathe(s, c, [(copa * 1.07, .05), (copa * 1.03, .13)], osso, fx, PANO, 18, .04)
# ---------------------------------------------------------------- insetos, aranhas e caranguejos
def inseto(s):
    o = s.o; ty = o['tipo']; W = o.get('larg', .9); C = o.get('comp', .7); y = o.get('alt', .5); O = s.os; a, b, c = s.a, s.b, s.c; m = METAL if s.id in ('caranguejo_sucata', 'besouro_azinhavre', 'rainha_azinhavre') else OSSO; s.k = .05; s.tris = int(1900 + 700 * W); s.res = 90; R = s.R; ol = o.get('olho', '#ffb43c'); n = o.get('pernas', 6)
    if ty == 'ouri':
        s.elip((0, y + .08, 0), (W * .36, W * .33, W * .36), 'bo', a, m); s.bola((0, y + .1, W * .3), W * .12, 'ey', cor('#ffffff', .9), LIMO, 10, 7); s.bola((0, y + .1, W * .4), W * .06, 'ey', cor('#ff3a2a' if s.id == 'espeto' else '#b060ff', 1.6), LUZ, 8, 5); s.cava((0, y + .1, W * .36), (W * .15, W * .1, .1)); N = 120 if s.id == 'ourico' else 74
        for i in range(N): k = i * 2.39996; v = 1 - 2 * (i + .5) / N; e = math.sqrt(1 - v * v); d = V(math.cos(k) * e, v, math.sin(k) * e); 
        for i in range(N):
            k = i * 2.39996; v = 1 - 2 * (i + .5) / N; e = math.sqrt(1 - v * v); d = V(math.cos(k) * e, v, math.sin(k) * e)
            if d[2] > .86: continue
            L = W * ((.5 + .35 * R.rand()) if s.id == 'ourico' else (.3 + .9 * (i % 4 == 0))); s.garra(V(0, y + .08, 0) + d * W * .3, V(0, y + .08, 0) + d * (W * .3 + L), .02 if s.id == 'ourico' else .035, 'bo', esc(b if i % 3 else c, .6 + .6 * R.rand()), OSSO, V(0, -.03, 0) * (s.id == 'ourico'), 4 if s.id == 'ourico' else 5, 2)
        suja(s, .5, .8); return
    hzz = C * .5 + .1 if ty == 'besouro' else C * .25 + .24 if ty == 'aranha' else C * .25 + .14
    if ty in ('aranha', 'formiga'):
        s.elip((0, y + .05, .1), (W * .3, .17, C * .3), 'bo', a, m); s.elip((0, y + .16 + .06 * (ty == 'aranha'), -C * .62), (W * .46, .32 if ty == 'aranha' else .24, C * .54), 'bo', b, m); s.cone((0, y + .06, -.08), (0, y + .1, -C * .3), .08, .08, 'bo', c, m); s.elip((0, y + .08, hzz + .02), (W * .22, .15, .2), 'he', a, m)
        for i in range(8 if ty == 'aranha' else 2): sg = -1 if i % 2 else 1; r = i // 2; s.bola((sg * (.05 + r * .045), y + .15 + .045 * (r % 2) - r * .012, hzz + .19 - r * .035), .034 - .004 * r, 'ey', cor(ol if s.id != 'rastejante' else '#ff3a1a', 1.5), LUZ, 6, 4)
        for sg in (-1, 1): s.fio([V(sg * .08, y + .02, hzz + .16), V(sg * .1, y - .06, hzz + .27)], [.045, .035], 'he', c, m, .03); s.garra((sg * .1, y - .05, hzz + .26), (sg * .05, y - .26, hzz + .26), .028, 'he', SOMBRA, OSSO, V(0, 0, .06), 5, 4)
        if ty == 'formiga': [s.fio([V(sg * .07, y + .18, hzz + .12), V(sg * .2, y + .42, hzz + .2), V(sg * .3, y + .36, hzz + .46)], [.018, .014, .008], 'he', c, m, .01) for sg in (-1, 1)]; s.garra((0, y + .1, -C * 1.12), (0, y + .02, -C * 1.34), .04, 'bo', SOMBRA, OSSO)
        else: pelo(s, dorso((0, y + .2, -C * 1.0), (0, y + .2, -C * .2), .3, .26, 1.7), 70, .15, .014, 'bo', esc(c, .8), -.5, -.3)
        n0 = s.semente; s.desl = lambda p: np.where(p[..., 2] < -C * .25, np.abs(np.sin(p[..., 2] * 21)) * .02, 0) + (fbm(p * 12, n0) - .5) * .03
    elif ty == 'besouro':
        s.elip((0, y + .06, -.04), (W * .5, .24 + W * .06, C * .54), 'bo', a, m); s.elip((0, y + .12, C * .34), (W * .4, .2 + W * .04, C * .2), 'bo', b, m, .03); s.elip((0, y + .05, hzz + .06), (W * .22, .13, .17), 'he', c, m); n0 = s.semente; s.desl = lambda p: -np.clip(.05 - np.abs(p[..., 0]) * 1.5, 0, .05) * (p[..., 2] < C * .24) - np.clip(.04 - np.abs(p[..., 2] - C * .24) * 1.2, 0, .04) + np.abs(np.sin(p[..., 0] * 26)) * .012 * (p[..., 1] > y + .1); olhos(s, (0, y + .1, hzz + .18), W * .15, .045, 'ey', ol)
        for sg in (-1, 1): s.garra((sg * .1, y, hzz + .16), (sg * .06, y - .02, hzz + .5), .04, 'he', SOMBRA + .03, OSSO, V(sg * .16, 0, 0), 5, 5); s.fio([V(sg * .1, y + .14, hzz + .14), V(sg * .34, y + .4, hzz + .3)], [.015, .006], 'he', c, m, .01)
        if o.get('chifre'): hc = cor(o['chifre'], 1.1); s.garra((0, y + .14, hzz + .1), (0, y + .72 * max(1, W), hzz + .62), .09 * max(1, W), 'he', hc, m, V(0, -.16, .1), 7, 6); [s.garra((sg * .02, y + .5 * max(1, W), hzz + .5), (sg * .2, y + .76 * max(1, W), hzz + .56), .035, 'he', hc, m) for sg in (-1, 1)]
        if o.get('manchas'): [s.bola(((-1) ** i * W * (.16 + .1 * (i % 3)), y + .3 + W * .04 - .05 * (i % 3), C * .2 - i * .14 * C), .055, 'bo', cor(o['manchas'], 1.4), LUZ, 7, 4, (1, .4, 1)) for i in range(8)]
        if s.id == 'barata_corrente': [elos(s, V(sg * W * .5, y + .1, C * .2), V(sg * W * .5, .05, -C * .9), 7, 'bo') for sg in (-1, 1)]
    else: # caranguejos e escorpião
        s.elip((0, y, 0), (W * .54, .2 + W * .05, C * .52), 'bo', a, m); s.elip((0, y + .12, -.03), (W * .46, .18, C * .42), 'bo', b, m); n0 = s.semente; s.desl = lambda p: (voronoi(p * 6, n0)[2] - .5) * .03 + (crista(p * 7, n0, 2) - .5) * .03
        for i in range(11): an = -.2 + i / 10 * 3.54; d = V(math.cos(an), 0, -math.sin(an)); s.garra(V(0, y + .04, 0) + d * V(W * .5, 0, C * .48), V(0, y + .1, 0) + d * V(W * .66, 0, C * .66), .045, 'bo', c, OSSO, n=5, seg=2)
        for sg in (-1, 1): s.fio([V(sg * .14, y + .14, C * .4), V(sg * .17, y + .4, C * .5)], [.04, .03], 'ey', a, m, .03); s.bola((sg * .17, y + .46, C * .52), .07, 'ey', cor(ol if s.id != 'caranguejo' else '#ffd45e', 1.4), LUZ if s.id != 'capitao_caramujo' else LIMO, 8, 5)
        boca(s, (0, y - .02, C * .5), W * .17, .05, 'he', .1, 6, .06)
        if ty == 'escorpiao': s.elip((0, y + .04, -C * .4), (W * .36, .17, C * .3), 'bo', b, m); t0, t1 = O['ta'], O['tb']; P = [t0, t0 + V(0, .14, -.24), t1 + V(0, .1, -.1), t1 + V(0, .5, .02), t1 + V(0, .62, .34)]; s.fio(P[:3], [.15, .13, .12], 'ta', a, m, .03); s.fio(P[2:], [.12, .1, .12], 'tb', a, m, .03); [s.elip(q, (.15, .1, .13), 'ta' if i < 2 else 'tb', b, m, .02) for i, q in enumerate(P[1:])]; s.garra(P[4], P[4] + V(0, -.2, .3), .07, 'tb', SOMBRA, OSSO, V(0, .12, .06), 6, 5)
        if o.get('concha2'): sc = cor(o['concha2'], .75); [s.cone((math.sin(i * .9) * (.36 - i * .045), y + .3 + i * .13, -.1 + math.cos(i * .9) * (.3 - i * .035)), (math.sin((i + 1) * .9) * (.36 - (i + 1) * .045), y + .3 + (i + 1) * .13, -.1 + math.cos((i + 1) * .9) * (.3 - (i + 1) * .035)), .34 - i * .038, .34 - (i + 1) * .038, 'bo', esc(sc, .7 + .4 * (i % 2)), OSSO, .04) for i in range(8)]; [s.garra((math.sin(u) * .5, y + .5, -.1 + math.cos(u) * .42), (math.sin(u) * .82, y + .7, -.1 + math.cos(u) * .7), .06, 'bo', sc, OSSO) for u in np.arange(7) * .9]; M = np.eye(4); M[:3, 3] = (0, y + 1.75, -.1); s.bloco(M, (.03, .5, .03), 'bo', cor('#4a3424'), MADEIRA); s.pena((0, y + 2.1, -.1), V(-.6, -.1, 0), .2, 'bo', cor('#2a2a30'), PANO)
        if o.get('ilha'): s.elip((0, y + .46, -.04), (W * .46, .3, C * .46), 'bo', cor('#a8946a'), PEDRA, .06); pelo(s, dorso((0, y + .5, -C * .4), (0, y + .5, C * .34), .26, .24, 1.5), 90, .16, .05, 'bo', cor('#5a7a3a'), 0, -.3); arvinha(s, V(.12, y + .66, -.05), 1.1, 'bo'); [s.garra((x, y + .6, z), (x * 1.1, y + 1. + .2 * R.rand(), z), .1, 'bo', cor('#8a8c84', .7), PEDRA, n=5, seg=2) for x, z in ((-.36, -.2), (-.46, .1), (.42, .26))]
        if o.get('crist'): [s.garra((math.cos(u) * W * .26, y + .2, math.sin(u) * C * .24), (math.cos(u) * W * .5, y + .6 + .3 * R.rand(), math.sin(u) * C * .4), .08, 'bo', cor(o['crist'], 1.2), CRISTAL, n=6, seg=2) for u in np.arange(9) * .8]
        if o.get('sucata'): [s.bloco(np.array([[math.cos(u), -math.sin(u), 0, R.normal() * W * .2], [math.sin(u), math.cos(u), 0, y + .3 + R.rand() * .2], [0, 0, 1, R.normal() * C * .2], [0, 0, 0, 1]]), (.05 + R.rand() * .14, .03 + R.rand() * .1, .05 + R.rand() * .12), 'bo', cor(['#6a5a4a', '#7a3a24', '#59666a', '#8a7a3a'][i % 4]), METAL, .1) for i, u in enumerate(R.rand(14) * 6)]; roda(s, (W * .3, y + .4, .1), .2, 1, 'bo', cor('#6a5a4a'))
        g = o.get('garras', 1)
        if g:
            for sg, A, F in ((-1, 'aR', 'fR'), (1, 'aL', 'fL')):
                k = g * (1.18 if sg < 0 else .9); p, q = O[A], O[F]; e = V(q[0] + sg * .06, y + .12, q[2] - .06); s.fio([p, e], [.09 * k, .085 * k], A, b, m, .05); s.elip(e + V(sg * .03, .02, .2 * k), (.15 * k, .15 * k, .22 * k), F, a, m, .06); f0 = e + V(sg * .03, .02, .36 * k); s.garra(f0 + V(sg * .08 * k, .0, -.04), f0 + V(sg * .02, .02, .44 * k), .1 * k, F, c, m, V(sg * .12 * k, 0, 0), 7, 5); s.garra(f0 + V(-sg * .09 * k, .0, -.06), f0 + V(-sg * .0, -.02, .34 * k), .07 * k, F, c, m, V(-sg * .12 * k, 0, 0), 7, 5); [s.garra(f0 + V(sg * .05 * k, .02, .08 * k * (i + 1)), f0 + V(-sg * .02 * k, .02, .08 * k * (i + 1)), .022 * k, F, cor('#e8dcc0'), OSSO, n=4, seg=1) for i in range(3)]
    # patas com joelho, uma por osso
    for i in range(n):
        sg = 1 if i % 2 else -1; p = O['p' + str(i)]; L = .46 + W * .16 + (.14 if ty == 'aranha' else 0); kn = p + V(sg * L * .55, .2 + y * .3, 0); an = p + V(sg * L * .95, -(y * .42), 0); ft = V(p[0] + sg * L * 1.18, .0, p[2]); rr = .045 + W * .018; s.fio([p - V(sg * .06, 0, 0), kn, an], [rr * 1.3, rr, rr * .75], 'p' + str(i), b, m, .025); s.elip(kn, (rr * 1.25,) * 3, 'p' + str(i), c, m, .02); s.garra(an + V(0, .02, 0), ft, rr * .8, 'p' + str(i), esc(c, .6), OSSO, V(sg * .04, 0, 0), 5, 3)
        if ty in ('aranha',): [s.garra(seg(kn, an, t), seg(kn, an, t) + V(sg * .06, .08, .05 * (-1) ** j), .01, 'p' + str(i), c, OSSO, n=3, seg=1) for j, t in enumerate((.2, .4, .6, .8))]
    if o.get('asas'):
        ac = cor(o['asas'], .8)
        for sg, w in ((-1, 'wR'), (1, 'wL')): [asa_i(s, O[w] + V(0, .08, -.05 - k * .1), V(sg * (1.0 - .24 * k) * max(W, .9), .12, -.35 - .3 * k), .24, w, ac) for k in (0, 1)]
    suja(s, .5, .8, 7)
def asa_i(s, p, d, w, osso, cr):
    d = V(*d); E, L = eixo(p, p + d); up = V(0, 1, 0); sd = np.cross(up, E[2]); sd /= np.linalg.norm(sd); vs = []; N = 7
    for i in range(N + 1): t = i / N; q = w * math.sin(min(1, t * 1.15) * math.pi) ** .6 * (1 - t * .2); vs += [p + d * t - sd * q * .35, p + d * t + sd * q]
    fs = [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(N)]; cc = np.array([esc(cr, .5 if i % 2 == 0 else 1.1) for i in range(len(vs))], np.float32); s.malha(vs, fs, osso, cc, CRISTAL, True, V(0, 1, 0)); s.garra(p, p + d, .02, osso, esc(cr, .3), OSSO, n=4, seg=2)
def elos(s, a, b, n, osso, cr='#4a4a50', r=.05):
    for i in range(n):
        p = seg(a, b, i / (n - 1)) + V(0, -.12 * math.sin(i / (n - 1) * 3.14), 0); vs = []; N = 8
        for j in range(N):
            t = j / N * 6.283
            for k in range(4): u = k / 4 * 6.283; q = r + r * .3 * math.cos(u); vv = V(math.cos(t) * q * .7, math.sin(t) * q, math.sin(u) * r * .3); vs.append(p + (vv if i % 2 else V(vv[2], vv[1], vv[0])))
        s.malha(vs, [((j * 4 + k), ((j + 1) % N) * 4 + k, ((j + 1) % N) * 4 + (k + 1) % 4, j * 4 + (k + 1) % 4) for j in range(N) for k in range(4)], osso, cor(cr), METAL)
def arvinha(s, p, h, osso):
    s.fio([p, p + V(.06, h * .4, .02), p + V(-.04, h * .75, 0)], [.07, .05, .03], osso, cor('#4a3424'), MADEIRA, .02); R = s.R
    for i in range(46): d = V(R.normal(), abs(R.normal()) * .6, R.normal()); d /= np.linalg.norm(d); s.pena(p + V(-.02, h * .8, 0) + d * .24, d * .22, .1, osso, esc(cor('#7a8a34'), .4 + R.rand() * .8), PELO, 1, d)
# ---------------------------------------------------------------- gosmas
def gosma(s):
    o = s.o; pal = o.get('pal') or ['#8fc7c4', '#c8ebe6']; a, b = cor(pal[0], .75), cor(pal[1], .9); tp = o.get('topo', 'broto'); R = s.R; s.k = .12; s.tris = 2000; s.res = 84; n0 = s.semente; larva = tp == 'larva'
    if larva:
        for i, (z, r) in enumerate(((.34, .36), (.02, .4), (-.32, .38))): s.elip((0, .34 + .03 * (i == 1), z), (r, r * .92, .27), 'bo', a if i % 2 else b, LIMO, .05)
        for i, (z, r) in enumerate(((-.62, .34), (-.88, .27), (-1.1, .18))): s.elip((0, .3 - i * .04, z), (r, r * .92, .21), 'tr', b if i % 2 else a, LIMO, .05)
        s.cava((0, .22, .66), (.15, .1, .12)); [s.garra((math.cos(u) * .15, .22 + math.sin(u) * .11, .6), (math.cos(u) * .05, .22 + math.sin(u) * .04, .68), .03, 'bo', cor('#3a2a20'), OSSO, n=4, seg=2) for u in np.arange(8) * .785]
        for i in range(6): sg = -1 if i % 2 else 1; z = .3 - (i // 2) * .26; s.garra((sg * .28, .16, z), (sg * .46, .0, z + .06), .045, 'bo', cor('#4a3424'), OSSO, V(sg * .06, .06, 0), 5, 3)
        olhos(s, (0, .44, .6), .17, .05, 'ey', '#ffb43c' if s.id == 'larva_areia' else '#cfd8ff', fundo=1); pelo(s, dorso((0, .4, .3), (0, .3, -1.), .34, .22, 1.4), 60 if s.id == 'larva_areia' else 24, .12, .014, 'bo', cor('#5a4028'), -.4, -.5)
        if s.id == 'larva_lua': [s.garra((0, .66 - abs(z) * .1, z), (0, .98 - abs(z) * .2, z - .14), .07, 'bo' if z > -.4 else 'tr', cor('#8f9cff', 1.6), LUZ, V(0, .02, .06), 5, 4) for z in (.3, .02, -.26)]; [s.bola((sg * .37, .4, z), .035, 'bo', cor('#cfd8ff', 1.5), LUZ, 6, 4) for sg in (-1, 1) for z in (.3, .02, -.3)]
        else: [s.garra((sg * .12, .56, .5), (sg * .26, .78, .78), .03, 'bo', cor('#4a3424'), OSSO, V(0, .06, 0)) for sg in (-1, 1)]
        s.desl = lambda p: (fbm(p * 9, n0) - .5) * .05 + np.abs(np.sin(p[..., 2] * 20)) * .012; suja(s, .55, .7); return
    # massa viscosa com coisas presas dentro
    s.elip((0, .3, 0), (.6, .36, .58), 'bo', a, LIMO); s.elip((0, .5, .02), (.44, .3, .44), 'bo', mistura(a, b, .4), LIMO); [s.elip((math.cos(u) * .5, .07, math.sin(u) * .5), (.2 + .08 * R.rand(), .08, .2), 'bo', a, LIMO, .1) for u in np.arange(7) * .9]
    if s.id == 'cera_derretida': s.cone((.02, .4, 0), (.05, .92, -.04), .34, .2, 'bo', b, LIMO, .12); [s.fio([V(math.cos(u) * .2, .85, math.sin(u) * .2), V(math.cos(u) * .42, .3 + .2 * R.rand(), math.sin(u) * .42)], [.04, .08], 'bo', b, LIMO, .06) for u in np.arange(8) * .8]
    fund = {'gosma_negra': '#ff5a3c', 'gosma_brasa': '#fff0a0', 'gosma_brasa_g': '#fff3c4'}.get(s.id, '#fff0c0'); olhos(s, (0, .44, .5), .19, .06, 'ey', fund, h=1.); boca(s, (0, .22, .58), .26, .07 if tp != 'cara' else .13, 'bo', .16, 9, .07 if 'negra' not in s.id else .12, 1, '#e8e0c0')
    s.desl = lambda p: (crista(p * 3 + V(0, -.4, 0), n0, 2) - .5) * .09 + (fbm(p * 10, n0) - .5) * .02
    ch = [s.garra(V(math.cos(u) * r, h, math.sin(u) * r), V(math.cos(u) * (r + .13), h + .14, math.sin(u) * (r + .13)), .035, 'bo', cor('#e0d6bc'), OSSO) for u, r, h in ((2.4, .46, .3), (4.2, .5, .24), (5.4, .48, .4), (3.3, .4, .5))] # ossos engolidos
    if tp == 'broto' or tp == 'folha': s.fio([V(0, .72, 0), V(.03, .96, 0)], [.035, .02], 'tp', cor('#4a5a2a'), MADEIRA, .02); [s.pena((.03, .93, 0), V(math.cos(u) * .36, .1 + .2 * R.rand(), math.sin(u) * .36), .12, 'tp', cor(['#6a8a3a', '#8aa84a'][i % 2]), PELO, 2) for i, u in enumerate(np.arange(3 if tp == 'broto' else 7) * (2.1 if tp == 'broto' else .9))]; [pelo(s, dorso((0, .5, -.4), (0, .56, .1), .34, .26, 1.5), 60, .1, .04, 'bo', cor('#5a7a34'), 0, 0)] if tp == 'folha' else None
    if tp == 'gota': s.garra((0, .7, 0), (0, 1.16, -.1), .16, 'tp', b, LIMO, V(0, .04, .1), 8, 6); [s.garra((math.cos(u) * .42, .34, math.sin(u) * .42), (math.cos(u) * .78, .5, math.sin(u) * .78), .06, 'bo', cor('#cfeaff'), CRISTAL) for u in (2.2, 3.3, 4.4, 5.3)]
    if tp == 'espinho': [s.garra((math.cos(u) * .34, .56, math.sin(u) * .34), (math.cos(u) * .62, .9 + .3 * R.rand(), math.sin(u) * .62), .06, 'tp', cor('#14161a'), OSSO, V(0, .06, 0), 5, 4) for u in np.arange(11) * .571]; s.garra((0, .7, 0), (0, 1.3, -.12), .09, 'tp', cor('#14161a'), OSSO, V(0, .04, .1), 6, 5)
    if tp == 'laco': [s.elip((sg * .15, .84, 0), (.15, .1, .06), 'tp', cor('#a8243a'), PANO, .02) for sg in (-1, 1)]; s.bola((0, .84, .03), .05, 'tp', cor('#7a1628'), PANO); [s.pena((sg * .04, .8, .04), V(sg * .16, -.26, .14), .06, 'tp', cor('#8a1c30'), PANO) for sg in (-1, 1)]
    if tp == 'concha': sc = cor('#8aa0b4', .8); [s.cone((math.sin(i * .85) * (.2 - i * .022), .78 + i * .085, -.1 + math.cos(i * .85) * (.2 - i * .02)), (math.sin(i * .85 + .85) * (.18 - i * .022), .86 + i * .085, -.1 + math.cos(i * .85 + .85) * (.18 - i * .02)), .26 - i * .028, .235 - i * .028, 'tp', esc(sc, .7 + .5 * (i % 2)), OSSO, .03) for i in range(8)]; [s.garra((x, .76, .26), (x * 1.4, 1.02, .42), .04, 'tp', a, LIMO, V(0, .04, 0)) for x in (-.14, .14)]; [s.garra((math.cos(u) * .3, .8, -.1 + math.sin(u) * .3), (math.cos(u) * .5, .94, -.1 + math.sin(u) * .5), .05, 'tp', cor('#dff2fa'), CRISTAL) for u in np.arange(7) * .9]
    if tp == 'fogo': [s.garra((math.cos(u) * .2, .64, math.sin(u) * .2), (math.cos(u) * .16, 1.0 + .3 * R.rand(), math.sin(u) * .16 - .06), .11, 'tp', cor(['#ff8a1a', '#ffd45e'][i % 2], 1.7), LUZ, V(math.cos(u) * .1, 0, math.sin(u) * .1), 5, 4) for i, u in enumerate(np.arange(7) * .9)]
    br = 'brasa' in s.id
    def pt(P, N, C, M):
        C = C * (.5 + .8 * fbm(P * 4, n0)[:, None]) * (.7 + .6 * np.clip(P[:, 1:2], 0, 1))
        if br: d1, d2, _ = voronoi(P * 4.4, n0); q = (d2 - d1 < .13) & (M == LIMO); C[(M == LIMO)] *= .28 if s.id == 'gosma_brasa_g' else .5; C[q] = cor('#ff8a2a', 1.7); s._luz = q
        return C
    s.pinta = pt
    if br: s.desl = lambda p: (voronoi(p * 4.4, n0)[2] - .5) * .05
# ---------------------------------------------------------------- voadores
def trapo(s, c, r0, r1, h, n, osso, cr, m=PANO, osso2=None, ang=6.283, ini=0, seg=4, rasg=.5):
    """pano rasgado pendurado: tiras que alargam para baixo"""
    R = s.R; c = V(*c)
    for i in range(n):
        a0 = ini + i / n * ang; a1 = a0 + ang / n * 1.35; L = h * (1 - rasg * R.rand()); vs = []; cc = []; k = esc(cr, .55 + .6 * R.rand())
        for j in range(seg + 1):
            t = j / seg; r = mistura(r0, r1, t ** .8); w = (a1 - a0) * (1 - .75 * max(0, t - .5) * 2 * R.rand())
            for q in (0, 1): u = a0 + (w if q else 0) + R.normal() * .02; rr = r * (1 + .06 * math.sin(u * 5) * t); vs.append(c + V(math.cos(u) * rr, -L * t, math.sin(u) * rr)); cc.append(k * (1 - .35 * t))
        s.malha(vs, [(j * 2, j * 2 + 1, j * 2 + 3, j * 2 + 2) for j in range(seg)], osso2[i % len(osso2)] if osso2 else osso, np.array(cc, np.float32), m)
def cranio(s, c, r, osso, cr, m=OSSO, luz='#ff4a34', boc=1):
    c = V(*c); s.elip(c + V(0, r * .16, -.0), (r * .82, r * .86, r * .92), osso, cr, m, r * .2); s.elip(c + V(0, -r * .42, r * .34), (r * .52, r * .42, r * .5), osso, cr, m, r * .2); s.elip(c + V(0, r * .22, r * .72), (r * .66, r * .14, r * .26), osso, cr, m, r * .12); [s.elip(c + V(sg * r * .52, -r * .12, r * .56), (r * .2, r * .2, r * .24), osso, cr, m, r * .12) for sg in (-1, 1)]; [s.cava(c + V(sg * r * .34, r * .02, r * .88), (r * .23, r * .2, r * .26), r * .06) for sg in (-1, 1)]; s.cava(c + V(0, -r * .24, r * .95), (r * .1, r * .15, r * .2), r * .04)
    if boc: dentes(s, c + V(-r * .3, -r * .46, r * .82), c + V(r * .3, -r * .46, r * .82), 7, r * .2, osso, 1, r=r * .06); s.cava(c + V(0, -r * .58, r * .84), (r * .36, r * .07, r * .3), r * .04)
    if luz: [s.bola(c + V(sg * r * .34, r * .02, r * .72), r * .12, 'ey', cor(luz, 1.6), LUZ, 7, 4) for sg in (-1, 1)]
def voador(s):
    o = s.o; ty = o['tipo']; O = s.os; q = o.get('q', 1); a, b, c = s.a, s.b, s.c; y = O['bo'][1]; R = s.R; ol = o.get('olho', '#ffb43c'); s.k = .08 * q; s.tris = 2200; s.res = 88; n0 = s.semente
    if ty == 'enxame':
        s.tris = 10
        for i in range(11):
            osso = ['bo', 'wR', 'wL', 'wX', 'aR', 'aL'][i % 6]; p = V(R.normal() * .27, y + R.normal() * .2, R.normal() * .25); d = V(R.normal() * .5, R.normal() * .2, 1); d /= np.linalg.norm(d); t = .11 + .05 * R.rand(); sd = np.cross(V(0, 1, 0), d)
            if s.id == 'sanguessugas': s.garra(p - d * t * 1.6, p + d * t * 1.5, .05, osso, a, LIMO, V(0, .1 * (-1) ** i, 0), 7, 6); s.garra(p - d * t * 1.55, p - d * t * 2.4, .045, osso, b, LIMO, V(0, -.05, 0), 7, 3); s.bola(p - d * t * 1.6, .05, osso, a, LIMO, 7, 4); [s.garra(p - d * t * 1.7 + sd * x, p - d * t * 2.0 + sd * x * .4, .012, osso, cor('#f0e0c0'), OSSO, n=3, seg=1) for x in (-.03, 0, .03)]
            else:
                lz = s.id == 'vagalumes'; s.garra(p, p - d * t * 1.5, .042, osso, cor('#ffe35e', 1.7) if lz else a, LUZ if lz else OSSO, V(0, -.03, 0), 6, 4); s.bola(p + d * .02, .042, osso, cor('#2a2418') if lz else b, OSSO, 7, 5); s.bola(p + d * .07, .032, osso, cor('#3a2a20') if lz else b, OSSO, 6, 4); [s.bola(p + d * .09 + sd * x, .015, osso, cor('#ff4a2a', 1.4), LUZ, 5, 3) for x in (-.02, .02)]; [asa_i(s, p + V(0, .03, 0), sd * sg * t * 1.5 - d * t * .5 + V(0, .06, 0), .05, osso, esc(c, 1.2)) for sg in (-1, 1)]; [s.garra(p + sd * sg * .02 + d * z, p + sd * sg * .07 + d * z + V(0, -.12, 0), .007, osso, b, OSSO, V(sd[0] * sg * .03, .03, sd[2] * sg * .03), 3, 3) for sg in (-1, 1) for z in (.03, -.02, -.05)]
                if not lz: s.garra(p + d * .09, p + d * .2 + V(0, -.05, 0), .008, osso, cor('#2a1a18'), OSSO, n=4, seg=2)
    if ty == 'olho':
        s.bola((0, y, 0), .36, 'bo', cor('#d8c8b0'), LIMO, 20, 12); s.bola((0, y, .3), .16, 'he', a, LIMO, 14, 5, (1, 1, .45)); s.bola((0, y, .345), .1, 'he', cor('#7a4fa8', 1.4), LUZ, 12, 5, (1, 1, .4)); s.bola((0, y, .385), .045, 'he', cor('#050406'), LIMO, 8, 4, (.45, 1.5, .4)); s.elip((0, y + .16, -.04), (.42, .3, .42), 'bo', b, PELE, .05); s.cava((0, y - .02, .3), (.38, .28, .44), .04); s.elip((0, y - .22, -.06), (.36, .2, .36), 'bo', b, PELE, .05)
        for i in range(9): u = -1.1 + i / 8 * 2.2; s.garra((math.sin(u) * .33, y + .26 - abs(u) * .06, .24 * math.cos(u) + .1), (math.sin(u) * .46, y + .5 - abs(u) * .1, .3 * math.cos(u) + .16), .022, 'ey', cor('#1a1420'), OSSO, V(0, 0, .05), 4, 3)
        for i in range(6): t = O['t' + str(i)]; u_ = O['u' + str(i)]; s.fio([V(t[0] * .7, y - .22, t[2] * .7), u_ + V(0, .1, 0)], [.05, .035], 't' + str(i), esc(c, .6), LIMO, .04); s.garra(u_ + V(0, .14, 0), u_ + V(t[0] * .3, -.32, t[2] * .3), .036, 'u' + str(i), cor('#8a2a34'), LIMO, V(t[0] * .4, 0, t[2] * .4), 5, 5)
        for sg, w in ((-1, 'wR'), (1, 'wL')): asa_m(s, V(sg * .3, y + .14, -.1), sg, .85, w, b, esc(b, .45))
        for i in range(12): u = R.rand() * 6.28; v = .9 + R.rand() * .5; d = V(math.cos(u) * math.sin(v), math.sin(u) * math.sin(v), math.cos(v)); s.garra(V(0, y, 0) + d * .355, V(0, y, 0) + V(d[0] * .7, d[1] * .7, .86) / np.linalg.norm(V(d[0] * .7, d[1] * .7, .86)) * .366, .008, 'bo', cor('#b0202a'), LIMO, n=3, seg=3)
        tex(s, .02, 9, .03); suja(s, .55, .7)
    if ty == 'agua':
        cer = s.id == 'miolo'; s.elip((0, y + .12, 0), (.46, .34, .46), 'bo', a, LIMO); s.cava((0, y - .2, 0), (.36, .3, .36), .05); 
        if cer: s.desl = lambda p: (crista(p * 4 + fbm(p * 2.4, n0)[..., None] * 1.6, n0, 1) - .5) * .13 - np.clip(.05 - np.abs(p[..., 0]) * .8, 0, .05); s.fio([V(0, y - .1, -.1), V(0, y - .5, -.16), V(0, y - .95, -.06)], [.1, .06, .02], 'bo', c, LIMO, .05); [s.bola((0, y - .2 - i * .14, -.18), .05, 'bo', cor('#e8dcc4'), OSSO, 6, 4, (1.3, .7, 1)) for i in range(5)]
        else: s.desl = lambda p: np.abs(np.sin(np.arctan2(p[..., 0], p[..., 2]) * 8)) * .03 * np.clip((y + .3 - p[..., 1]) * 2, 0, 1); [s.bola((math.cos(u) * .16, y + .1, math.sin(u) * .16), .1, 'bo', cor('#d8f4ff', 1.6), LUZ, 7, 5) for u in np.arange(4) * 1.57]; trapo(s, (0, y - .06, 0), .43, .5, .16, 22, 'bo', c, LIMO, rasg=.4, seg=2)
        olhos(s, (0, y + .03, .4), .15, .05, 'ey', '#ffe0a0' if cer else '#ffffff', h=.8)
        for i in range(6):
            t, u_ = O['t' + str(i)], O['u' + str(i)]; w = V(t[0], 0, t[2]) * .4; cr = cor('#c04a5a') if cer else b; s.garra(t + V(0, .3, 0), u_ + V(0, .02, 0) + w * .4, .045, 't' + str(i), cr, LIMO, w * .5, 6, 5); s.garra(u_ + V(0, .1, 0) + w * .3, u_ + V(0, -.5, 0) + w * 1.6, .034, 'u' + str(i), cr, LIMO, -w * .8, 5, 6); s.garra(t * V(.5, 1, .5) + V(0, .2, 0), u_ * V(.5, 1, .5) + V(0, -.2, 0), .02, 't' + str(i), esc(c, 1.2), LIMO, w * -.5, 4, 5)
        suja(s, .6, .7)
    if ty == 'fantasma': fantasma(s, o, O, q, a, b, c, y, ol, n0)
    if ty == 'drone': drone(s, o, O, q, a, b, c, y, ol)
    if ty == 'baleia':
        s.tris = 4200; s.res = 100; s.elip((0, y - .05, .1), (.98, .86, 1.5), 'bo', a, LIMO, .2); s.elip((0, y + .2, .6), (.86, .7, 1.1), 'bo', b, LIMO, .2); s.elip((0, y - .5, .2), (.74, .4, 1.3), 'bo', esc(c, .7), LIMO, .1); s.elip((0, y + .02, 1.8), (.8, .56, .74), 'he', a, LIMO, .2); s.elip((0, y - .34, 1.7), (.7, .26, .72), 'he', esc(c, .6), LIMO, .06); s.cava((0, y - .16, 2.2), (.7, .04, .5), .03); s.cone((0, y, -1.0), (0, y + .06, -2.5), .66, .16, 'wX', a, LIMO, .2); s.desl = lambda p: np.where(p[..., 1] < y - .35, np.abs(np.sin(p[..., 0] * 16)) * -.04, 0) + (fbm(p * 5, n0) - .5) * .05
        for sg, w in ((-1, 'wR'), (1, 'wL')): s.elip((sg * 1.25, y - .3, .1), (.56, .08, .32), w, b, LIMO, .1); s.elip((sg * 1.85, y - .22, -.14), (.42, .05, .2), w, b, LIMO, .08); s.elip((sg * .62, y + .1, -2.75), (.6, .06, .3), 'wX', b, LIMO, .1)
        olhos(s, (0, y + .06, 1.96), .74, .07, 'ey', '#fff3c4', fundo=0); [s.garra((0, y + .82 - i * .03, .9 - i * .34), (0, y + 1.16 - i * .05, .7 - i * .34), .09, 'bo', cor('#8f9cff', 1.4), CRISTAL, n=5, seg=2) for i in range(6)]
        for i in range(70): u = R.rand() * 6.28; z = R.normal() * .8; k = max(.1, 1 - (z / 1.6) ** 2) ** .5; d = V(math.cos(u) * .97 * k, math.sin(u) * .84 * k, z + .1); s.bola(V(0, y - .02, 0) + d, .014 + .024 * R.rand(), 'bo', cor(['#ffffff', '#8f9cff', '#ffe3a0'][i % 3], 1.8), LUZ, 5, 3)
        [s.fio([V(x, y - .6, 2.0), V(x * 1.3, y - 1.0, 1.9), V(x * 1.5, y - 1.3, 1.6)], [.04, .03, .01], 'he', c, LIMO, .02) for x in (-.3, 0, .3)]; suja(s, .5, .8, 2.4)
    if ty == 'porta':
        s.tris = 800; m = MADEIRA
        for i in range(5): x = -.4 + i * .2; M = np.eye(4); M[:3, 3] = (x, 1.02 + .02 * (i % 2), .02); s.bloco(M, (.095, .86 - .03 * (i % 2), .05), 'bo', esc(a, .55 + .16 * R.rand() * 2), m, .15)
        for yy in (.45, 1.62): M = np.eye(4); M[:3, 3] = (0, yy, .085); s.bloco(M, (.52, .06, .02), 'bo', cor('#3a3c40'), METAL, .2); [s.bola((x, yy, .11), .025, 'bo', cor('#4a4c50'), METAL, 6, 3) for x in (-.42, -.21, 0, .21, .42)]
        for x in (-.55, .55): M = np.eye(4); M[:3, 3] = (x, 1.05, 0); s.bloco(M, (.06, .98, .1), 'bo', cor('#5a5852'), PEDRA, .3)
        M = np.eye(4); M[:3, 3] = (0, 2.05, 0); s.bloco(M, (.64, .09, .12), 'bo', cor('#5a5852'), PEDRA, .3); s.elip((0, .9, .1), (.2, .17, .1), 'bo', a, m, .05); s.cava((0, .9, .2), (.26, .13, .16), .03); dentes(s, (-.2, 1.0, .15), (.2, 1.0, .15), 7, .13, 'bo'); dentes(s, (-.18, .8, .15), (.18, .8, .15), 6, .12, 'bo', -1); [s.elip((sg * .2, 1.36, .08), (.1, .1, .05), 'bo', esc(a, .8), m, .03) for sg in (-1, 1)]; olhos(s, (0, 1.36, .13), .2, .06, 'ey', '#ffd45e'); s.bola((.36, 1.05, .12), .05, 'bo', cor('#b8862a'), OURO, 8, 5)
        for sg, A in ((-1, 'aR'), (1, 'aL')): s.fio([V(sg * .56, 1.2, .02), V(sg * .86, .9, -.06), V(sg * .82, .46, .14)], [.07, .05, .045], A, cor('#4a3424'), m, .05); mao(s, (sg * .82, .44, .15), (0, -1, .3), A, cor('#4a3424'), .06, .22, m)
        for x in (-.3, .3): s.garra((x, .2, .02), (x * 1.1, .0, .1), .08, 'bo', cor('#3a2a1c'), MADEIRA)
        suja(s, .4, 1.)
    if ty == 'livro':
        s.tris = 10; pe = esc(a, .8)
        for sg, w in ((-1, 'wR'), (1, 'wL')):
            for i in range(9): u = .14 + i * .05; d = V(sg * math.cos(u), 0, math.sin(u)); s.malha([V(0, 1.24, 0), V(0, 1.96, 0), V(0, 1.96, 0) + d * (.5 - R.rand() * .04), V(0, 1.24, 0) + d * (.5 - R.rand() * .04)], [(0, 1, 2, 3)], w, cor('#d8c8a0', .6 + .4 * R.rand()), PANO, True, V(-sg * .4, .3, 1))
            M = np.eye(4); an = sg * -.1; M[:3, :3] = [[math.cos(an), 0, math.sin(an)], [0, 1, 0], [-math.sin(an), 0, math.cos(an)]]; M[:3, 3] = (sg * .29, 1.6, -.02); s.bloco(M, (.28, .4, .025), w, pe, COURO, .15); [s.bola((sg * .52, yy, -.0), .06, w, cor('#a8802a'), OURO, 5, 3, (1, 1, .7)) for yy in (1.24, 1.96)]; [s.garra((sg * (.2 + .09 * i), 1.95, .1), (sg * (.2 + .09 * i), 1.8, .16), .022, w, cor('#e8dcc0'), OSSO) for i in range(4)]; [s.garra((sg * (.2 + .09 * i), 1.25, .1), (sg * (.2 + .09 * i), 1.4, .16), .022, w, cor('#e8dcc0'), OSSO) for i in range(4)]
        M = np.eye(4); M[:3, 3] = (0, 1.6, -.05); s.bloco(M, (.05, .41, .045), 'bo', esc(pe, .6), COURO, .3); s.bola((0, 1.66, .12), .09, 'ey', cor('#e8dcc0'), LIMO, 10, 6); s.bola((0, 1.66, .19), .045, 'ey', cor('#ff5a2a', 1.6), LUZ, 7, 4); s.garra((0, 1.4, .04), (.05, .95, .3), .04, 'bo', cor('#a8243a'), LIMO, V(0, -.1, .1), 6, 6); [s.pena((x, 1.22, 0), V(x * .4, -.4, 0), .06, 'bo', cor('#8a2230'), PANO) for x in (-.04, .06)]; suja(s, .6, .6)
def asa_m(s, p, sg, L, osso, cr, cm, dedos=4):
    """asa de morcego com dedos e membrana rasgada"""
    cot = p + V(sg * L * .42, L * .4, -.1); s.garra(p, cot, .05 * L, osso, cr, PELE, n=5, seg=2); pts = []
    for i in range(dedos): u = -.15 + i / (dedos - 1) * 1.5; pt = cot + V(sg * math.cos(u) * L * .8, -math.sin(u) * L * .85 + .12 * L, -.12 - .04 * i); pts.append(pt); s.garra(cot, pt, .026 * L, osso, cr, OSSO, V(0, .06, 0), 4, 3)
    pts.append(p + V(sg * .02, -L * .35, -.1)); 
    for A, B in zip(pts, pts[1:]): m = (A + B) / 2 * .72 + cot * .28; vs = [cot, A, m, B]; s.malha(vs, [(0, 1, 2), (0, 2, 3)], osso, np.array([cm * 1.2, cm * .7, cm, cm * .7], np.float32), PELE, True, V(0, .3, 1))
    s.garra(cot, cot + V(0, .16 * L, .05), .03 * L, osso, cor('#d8ccb0'), OSSO)
def fantasma(s, o, O, q, a, b, c, y, ol, n0):
    id = s.id; R = s.R; hc = O['he'] + V(0, .52 * q, -.12 * q); r = .26 * q; ay = y + .16 * q
    imp = id in ('diabrete', 'diabrete_mor'); pd = id == 'demonio_apatia'
    if imp: # corpo musculoso, sem pernas de verdade: rabo e asas
        s.elip((0, y + .1 * q, 0), (.26 * q, .26 * q, .19 * q), 'bo', a, PELE); s.elip((0, y - .18 * q, .01), (.17 * q, .22 * q, .14 * q), 'bo', a, PELE); s.elip((0, y - .42 * q, 0), (.17 * q, .13 * q, .15 * q), 'bo', b, PELE); s.cone((0, y + .3 * q, 0), hc, .1 * q, .12 * q, 'bo', a, PELE)
        for sg in (-1, 1): s.fio([V(sg * .1, y - .45 * q, 0), V(sg * .2 * q, y - .72 * q, .16 * q), V(sg * .16 * q, y - .98 * q, -.06 * q), V(sg * .17 * q, y - 1.06 * q, .08 * q)], [.1 * q, .075 * q, .045 * q, .04 * q], 'bo', b, PELE, .05); [s.garra((sg * (.17 + .04 * d) * q, y - 1.05 * q, .08 * q), (sg * (.17 + .05 * d) * q, y - 1.1 * q, .22 * q), .02 * q, 'bo', cor('#1a1418'), OSSO, n=4, seg=2) for d in (-1, 0, 1)]
        s.elip(hc + V(0, .0, .06 * q), (.2 * q, .19 * q, .21 * q), 'he', a, PELE); s.cone(hc + V(0, -.06 * q, .16 * q), hc + V(0, -.12 * q, .3 * q), .12 * q, .06 * q, 'he', a, PELE); s.elip(hc + V(0, .07 * q, .22 * q), (.17 * q, .035 * q, .07 * q), 'he', b, PELE, .04); olhos(s, hc + V(0, .02 * q, .24 * q), .085 * q, .034 * q, 'ey', ol, h=.7); boca(s, hc + V(0, -.12 * q, .27 * q), .12 * q, .045 * q, 'he', .12 * q, 8, .06 * q, 1)
        for sg in (-1, 1): s.garra(hc + V(sg * .16 * q, .04 * q, 0), hc + V(sg * .5 * q, .2 * q, -.1 * q), .07 * q, 'he', a, PELE, V(0, .05, 0), 5, 4); hn = cor(o['chifre'], .8); s.garra(hc + V(sg * .1 * q, .14 * q, .06 * q), hc + V(sg * .2 * q, .5 * q, .16 * q) if id == 'diabrete' else hc + V(sg * .38 * q, .62 * q, -.1 * q), .05 * q, 'he', hn, OSSO, V(sg * .1 * q, 0, -.12 * q), 7, 7); asa_m(s, V(sg * .16 * q, y + .2 * q, -.16 * q), sg, .95 * q, 'wR' if sg < 0 else 'wL', b, esc(b, .5))
        s.garra((0, y - .4 * q, -.1 * q), (.3 * q, y - .9 * q, -.62 * q), .05 * q, 'bo', b, PELE, V(-.1, -.2, .0), 6, 8); s.garra((.28 * q, y - .88 * q, -.6 * q), (.36 * q, y - .74 * q, -.84 * q), .07 * q, 'bo', cor('#1a1418'), OSSO, n=4, seg=2)
        if id == 'diabrete_mor': [s.bola(V(sg * .34 * q, y + .26 * q, 0), .15 * q, 'bo', cor('#2a2024'), METAL, 10, 5, (1, .8, 1)) or s.garra((sg * .36 * q, y + .34 * q, 0), (sg * .54 * q, y + .62 * q, -.04), .05 * q, 'bo', cor('#ffb43c', .5), OURO) for sg in (-1, 1)]; trapo(s, (0, y + .3 * q, -.06), .3 * q, .56 * q, 1.3 * q, 9, 'bo', cor(o['manto'], 1.4), ang=3.3, ini=3.05); [s.garra((0, y + .16 * q - i * .12 * q, .18 * q), (0, y + .1 * q - i * .12 * q, .24 * q), .07 * q, 'bo', cor('#a8802a'), OURO, n=4, seg=1) for i in range(3)]
        armpts = lambda sg: [V(sg * .28 * q, ay + .06, 0), V(sg * .52 * q, y - .18 * q, -.02), V(sg * .5 * q, y - .5 * q, .2 * q)]
        for sg, A in ((-1, 'aR'), (1, 'aL')): P = armpts(sg); s.elip(P[0], (.11 * q,) * 3, A, a, PELE); s.fio(P, [.085 * q, .055 * q, .05 * q], A, a, PELE, .05); mao(s, P[2], (0, -1, .5), A, b, .055 * q, .22 * q)
        tex(s, .03, 9, .03); suja(s, .5, .8); return
    # corpo de ossos sob pano
    pele = {'espectro': '#9ab8b4', 'eco_parado': '#e0dccf', 'demonio_capuz': '#2a2630', 'demonio_apatia': '#77777c', 'sem_voz': '#34347a', 'receio': '#d8d0b8'}[id]; pc = cor(pele); pm = {'eco_parado': OSSO, 'demonio_apatia': PEDRA, 'espectro': OSSO, 'receio': OSSO}.get(id, PELE); rob = cor(o.get('manto') or {'espectro': '#7fa0a0', 'eco_parado': '#c9c4b8', 'demonio_capuz': '#2e1a26', 'demonio_apatia': '#55555c'}[id] if id != 'receio' else '#3a1424', 1.2)
    s.elip((0, y + .12 * q, 0), (.24 * q, .24 * q, .16 * q), 'bo', pc, pm); s.cone((0, y, 0), (0, y - .5 * q, 0), .13 * q, .06 * q, 'bo', pc, pm); s.cone((0, y + .3 * q, 0), hc - V(0, .08 * q, 0), .07 * q, .08 * q, 'bo', pc, pm); [s.garra((sg * .02, y + (.2 - i * .1) * q, .15 * q), (sg * .22 * q, y + (.16 - i * .1) * q, .04 * q), .022 * q, 'bo', esc(pc, 1.3), OSSO, V(sg * .06, 0, .1 * q), 4, 4) for i in range(4) for sg in (-1, 1)]
    if id == 'eco_parado': s.elip(hc, (.21 * q, .26 * q, .22 * q), 'he', pc, OSSO, .03); s.cava(hc + V(.05, .02, .2 * q), (.07, .1, .08), .02); [s.bola(hc + V(sg * .08, .03, .19 * q), .03, 'ey', cor('#ffd9a0', 1.6), LUZ) for sg in (-1, 1)]; s.fio([hc + V(0, .22, 0), hc + V(.02, .5, 0), hc + V(-.05, .76, 0)], [.012, .01, .008], 'he', cor('#5a5852'), METAL, .0); s.bola(hc + V(-.05, .78, 0), .045, 'he', cor('#ff5a3c', 1.6), LUZ); s.desl = lambda p: -np.clip(.03 - np.abs(ruido(p * 5, n0) - .5) * .7, 0, .03)
    elif id == 'demonio_capuz': cranio(s, hc + V(0, .02, .04), r * .82, 'he', cor('#1e1a22'), PELE, ol)
    elif id == 'receio': s.elip(hc + V(0, 0, .06 * q), (.2 * q, .28 * q, .16 * q), 'he', cor('#e8e0cc'), OSSO, .02); [s.cava(hc + V(sg * .08 * q, .05 * q, .2 * q), (.055 * q, .03 * q, .08 * q), .02) for sg in (-1, 1)]; olhos(s, hc + V(0, .05 * q, .17 * q), .08 * q, .022 * q, 'ey', '#ff3a3a', fundo=0); [s.garra(hc + V(sg * .08 * q, .0, .2 * q), hc + V(sg * .09 * q, -.22 * q, .17 * q), .012 * q, 'he', cor('#7a1420'), LIMO, n=4, seg=2) for sg in (-1, 1)]; s.cava(hc + V(0, -.13 * q, .22 * q), (.03 * q, .012 * q, .06 * q), .01)
    elif id == 'demonio_apatia': s.elip(hc, (.22 * q, .27 * q, .22 * q), 'he', pc, PEDRA, .05); s.elip(hc + V(0, .06 * q, .18 * q), (.18 * q, .04 * q, .07 * q), 'he', pc, PEDRA, .04); olhos(s, hc + V(0, -.01, .19 * q), .085 * q, .03 * q, 'ey', '#c8d8ff', h=.4); s.elip(hc + V(0, -.16 * q, .16 * q), (.1 * q, .03 * q, .06 * q), 'he', esc(pc, .7), PEDRA, .03); s.desl = lambda p: (voronoi(p * 3.4, n0)[2] - .5) * .07 + (fbm(p * 12, n0) - .5) * .03
    elif id == 'sem_voz': s.elip(hc, (.22 * q, .27 * q, .23 * q), 'he', pc, PELE); olhos(s, hc + V(0, .05 * q, .2 * q), .09 * q, .04 * q, 'ey', ol, h=.6); s.cava(hc + V(0, -.13 * q, .2 * q), (.15 * q, .025, .08), .02); [s.garra(hc + V(x * q, -.2 * q, .2 * q), hc + V((x + .02) * q, -.06 * q, .21 * q), .012, 'he', cor('#ffd45e'), OURO, n=4, seg=1) for x in np.linspace(-.12, .12, 7)]; [s.garra(hc + V(math.cos(u) * .2, .16, math.sin(u) * .2), hc + V(math.cos(u) * .3, .46 + .1 * (i % 2), math.sin(u) * .3), .035, 'he', cor('#d9a441'), OURO, n=4, seg=2) for i, u in enumerate(np.arange(9) * .698)]
    else: cranio(s, hc + V(0, .02, .02), r * .95, 'he', cor('#c8d8d0'), OSSO, '#7ff0e0'); pelo(s, dorso(hc + V(0, .02, -.1), hc + V(0, .1, .06), r * .8, r * .8, 1.6), 34, .4, .04, 'he', cor('#a8c0bc'), -.6, 1.1)
    # capuz
    if o.get('capuz') or id == 'espectro':
        cc = cor(o.get('capuz') or '#6a8a8a', 1.1); N = 13
        if id != 'espectro':
            vs = []; 
            for i in range(N): u = -2.35 + i / (N - 1) * 4.7; d = V(math.sin(u), math.cos(u), 0); vs += [hc + V(d[0] * .25 * q, d[1] * .33 * q + .03 * q, .2 * q), hc + V(d[0] * .31 * q, d[1] * .38 * q + .03 * q, .06 * q), hc + V(d[0] * .3 * q, d[1] * .32 * q + .03 * q, -.18 * q), hc + V(d[0] * .12 * q, d[1] * .1 * q + .12 * q, -.38 * q)]
            s.malha(vs, [(i * 4 + j, i * 4 + j + 1, i * 4 + j + 5, i * 4 + j + 4) for i in range(N - 1) for j in range(3)], 'he', cc, PANO); trapo(s, hc + V(0, -.16 * q, -.04), .26 * q, .4 * q, .34 * q, 12, 'he', cc, seg=2, rasg=.4)
    if o.get('chifre'):
        hn = cor(o['chifre'], .9)
        for sg in (-1, 1): s.garra(hc + V(sg * .14 * q, .24 * q, .02), hc + V(sg * (.5 if id != 'demonio_apatia' else .32) * q, (.66 if id != 'demonio_apatia' else .1) * q, -.02), .06 * q, 'he', hn, OURO if id == 'receio' else OSSO, V(sg * .14 * q, -.08 * q, -.1 * q) if id != 'demonio_apatia' else V(sg * .2 * q, .22 * q, -.1), 7, 8)
        if id == 'receio': [s.garra(hc + V(math.sin(u) * .24 * q, .32 * q, .02), hc + V(math.sin(u) * .34 * q, .32 * q + .34 * q * math.cos(u * .6), 0), .03 * q, 'he', hn, OURO, n=4, seg=2) for u in (-.7, -.35, 0, .35, .7)]
    # manto em farrapos
    trapo(s, (0, y + .3 * q, 0), .27 * q, .4 * q, .5 * q, 14, 'bo', rob, seg=3, rasg=.3); trapo(s, (0, y - .02 * q, 0), .27 * q, .42 * q, 1.02 * q, 18, 'bo', esc(rob, .8), seg=5); trapo(s, (0, y - .06 * q, 0), .2 * q, .3 * q, 1.0 * q, 9, 'bo', esc(rob, .5), seg=5)
    if id in ('receio', 'sem_voz'): s.garra((0, y + .26 * q, .19 * q), (0, y + .06 * q, .24 * q), .06 * q, 'bo', cor('#d9a441'), OURO, n=4, seg=1); s.bola((0, y + .22 * q, .22 * q), .045 * q, 'bo', cor('#ff3a3a' if id == 'receio' else '#ffd45e', 1.6), LUZ)
    for sg, A in ((-1, 'aR'), (1, 'aL')):
        P = [V(sg * .26 * q, ay + .04 * q, 0), V(sg * .5 * q, y - .2 * q, -.04), V(sg * .48 * q, y - .54 * q, .16 * q)]; s.fio(P, [.055 * q, .034 * q, .032 * q], A, pc, pm, .03); s.elip(P[1], (.042 * q,) * 3, A, pc, pm, .02); mao(s, P[2], (0, -1, .4), A, pc, .045 * q, .26 * q, pm); trapo(s, P[0] + V(sg * .05, .05, 0), .08 * q, .15 * q, .5 * q, 7, A, rob, seg=3)
    if o.get('corrente'): [elos(s, V(sg * .48 * q, y - .5 * q, .16 * q), V(sg * .3 * q, y - 1.1 * q, .3 * q), 8, 'aR' if sg < 0 else 'aL') for sg in (-1, 1)]; elos(s, V(-.28 * q, y + .3 * q, .12 * q), V(.24 * q, y - .2 * q, .22 * q), 9, 'bo'); s.bola((.3 * q, y - 1.2 * q, .3 * q), .13 * q, 'aL', cor('#3a3a40'), METAL, 10, 6)
    pecas(s, lambda oo, p, h, qq: oo in ('aR', 'aL') and o.get('arma') and (abs(p[0]) > .5 * q and (p[2] > .3 or p[1] > y + .4 * q or h[1] > .4)), duro=True, m=lambda qq: METAL if qq['tz'] < .5 or qq['t'] < .5 else MADEIRA, cork=.8)
    suja(s, .5, .8)
def drone(s, o, O, q, a, b, c, y, ol):
    R = s.R; k = 1; id = s.id; s.tris = 1500; s.k = .03; fe = o.get('ferrugem'); ca = esc(a, .6 if fe else .75); n0 = s.semente; oc = {'drone_laser': '#ff4a34', 'drone_gemeo': '#8f9cff', 'drone_arquiteto': '#6fb0ff', 'drone_defeito': '#ffb43c', 'drone_perdido': '#7fe3e2', 'drone_colheita': '#d8ff7a', 'drone_aspirador': '#ffe0a0', 'drone_asa': '#ffd45e', 'drone_fabrica': '#ffb43c'}[id]; cy = y + .22
    ce = [(0, cy)] if id != 'drone_gemeo' else [(-.5, cy), (.5, cy)]
    for x, yy in ce:
        s.elip((x, yy, 0), (.34, .27, .32), 'bo', ca, METAL); s.elip((x, yy + .12, -.05), (.26, .2, .28), 'bo', esc(ca, .8), METAL); lathe(s, (x, yy - .16, 0), [(.2, .02), (.24, -.05), (.14, -.12), (.02, -.13)], 'bo', cor('#23262a'), METAL, 12); M = np.array([[1, 0, 0, x], [0, 0, -1, yy], [0, 1, 0, .27], [0, 0, 0, 1]], np.float32)
        for r0, z0, cr, mm, os_ in ((.19, .02, cor('#2a2e33'), METAL, 'he'), (.14, .06, cor('#14161a'), METAL, 'he'), (.1, .075, cor(oc, 1.5), LUZ, 'ey'), (.04, .1, cor('#ffffff', 1.6), LUZ, 'ey')): s.bola((x, yy, .24 + z0), r0, os_, cr, mm, 14, 5, (1, 1, .35))
        [s.bola((x + math.cos(u) * .19, yy + math.sin(u) * .19, .27), .018, 'he', cor('#8a8c90'), METAL, 5, 3) for u in np.arange(6) * 1.047]
    if id == 'drone_gemeo': [s.fio([V(-.3, cy + d, 0), V(.3, cy + d, 0)], [.035, .035], 'bo', cor('#3a3e44'), METAL, .01) for d in (-.08, .06)]
    n1 = ruido
    s.desl = lambda p: -np.clip(.016 - np.abs(p[..., 1] - cy - .03) * .5, 0, .016) - np.clip(.014 - np.abs(np.abs(p[..., 0]) - .17) * .5, 0, .014) + ((fbm(p * 8, n0) - .5) * .05 if fe else 0)
    # hélices em aro, ou asas
    if id == 'drone_asa' or o.get('asa2'):
        for sg, w in ((-1, 'wR'), (1, 'wL')):
            for i in range(7): t = i / 6; s.pena(V(sg * (.28 + .1 * t), cy + .1 - .02 * i, -.05 - .03 * i), V(sg * (1.0 - .06 * i), .26 - .09 * i, -.12 - .1 * i), .09, w, esc(cor(o['asa2']), .55 + .3 * (i % 2)), METAL)
            s.garra((sg * .26, cy + .1, 0), (sg * 1.1, cy + .32, -.1), .035, w, cor('#5a4a2a'), METAL, V(0, .06, 0), 5, 3)
    if id != 'drone_asa':
        nh = 3 if id in ('drone_perdido', 'drone_defeito') else 4
        for i in range(4):
            u = .785 + i * 1.571; x, z = math.cos(u) * .55, math.sin(u) * .55; s.garra((math.cos(u) * .24, cy + .1, math.sin(u) * .24), (x, cy + .24, z), .04, 'bo', cor('#33373c'), METAL, n=5, seg=1); s.bola((x, cy + .24, z), .055, 'bo', cor('#4a4e54'), METAL, 7, 4, (1, 1.3, 1))
            if id not in ('drone_laser', 'drone_gemeo'): lathe(s, (x, cy + .24, z), [(.215, -.03), (.235, -.03), (.235, .03), (.215, .03), (.215, -.03)], 'bo', ca, METAL, 14)
            if i < nh: [s.pena((x, cy + .32, z), V(math.cos(g) * .2, 0, math.sin(g) * .2), .035, 'bo', cor('#c8ccd0'), METAL) for g in (u, u + 2.09, u + 4.19)]
        lathe(s, (0, cy + .24, 0), [(.06, 0), (.06, .12), (.02, .14)], 'wX', cor('#5a5e64'), METAL, 8); [s.pena((0, cy + .36, 0), V(math.cos(g) * .6, .02, math.sin(g) * .6), .07, 'wX', cor('#9aa0a6'), METAL) for g in (0, 3.14, 1.57, 4.71)]
    if o.get('tubo'): P = [V(0, cy - .28, .05), V(0, cy - .62, .1), V(.04, cy - .9, .3), V(0, cy - 1.08, .5)]; s.fio(P, [.09, .08, .09, .16], 'bo', cor('#23262a'), PANO, .02); [s.elip(seg(P[0], P[1], t), (.105, .02, .105), 'bo', cor('#3a3e44'), PANO, .01) for t in (.1, .3, .5, .7, .9)]; s.cava(P[3] + V(0, -.08, .12), (.13, .1, .13), .02); dentes(s, P[3] + V(-.1, .05, .15), P[3] + V(.1, .05, .15), 5, .09, 'bo')
    ar = o.get('arma')
    if ar:
        for sg, A in ((-1, 'aR'), (1, 'aL')):
            p0 = V(sg * .26, cy - .12, .04); p1 = V(sg * .46, cy - .34, .02); p2 = V(sg * .42, cy - .44, .3); s.fio([p0, p1, p2], [.045, .035, .04], A, cor('#3a3e44'), METAL, .01); s.elip(p1, (.055,) * 3, A, ca, METAL, .01)
            if ar == 'garra': [s.garra(p2, p2 + V(math.cos(u) * .1, math.sin(u) * .1, .26), .03, A, cor('#c8ccd0'), METAL, V(math.cos(u) * .1, math.sin(u) * .1, 0), 4, 4) for u in (.5, 2.6, 4.7)]
            if ar == 'foice': s.garra(p2, p2 + V(-sg * .5, .1, .5), .06, A, cor('#d8dce0'), METAL, V(sg * .3, .0, .2), 4, 8)
            if ar == 'laser': lathe(s, p2, [(.06, -.05), (.06, .05), (.0, .06)], A, cor('#2a2e33'), METAL, 8); s.garra(p2 + V(0, 0, 0), p2 + V(0, 0, .34), .05, A, cor('#2a2e33'), METAL, n=7, seg=1); s.bola(p2 + V(0, 0, .26), .035, A, cor(oc, 1.8), LUZ)
    s.fio([V(.12, cy + .24, -.16), V(.16, cy + .56, -.24)], [.012, .006], 'bo', cor('#1a1c20'), METAL, 0); s.bola((.16, cy + .57, -.24), .025, 'bo', cor(oc, 1.6), LUZ)
    if fe: [s.fio([V(sg * .2, cy - .2, .05), V(sg * .26, cy - .45, .1), V(sg * .2, cy - .66 - .1 * sg, .16)], [.014, .012, .01], 'bo', cor(['#8a2a22', '#c8a02a'][sg > 0]), PANO, 0) for sg in (-1, 1)]; s.bola((.2, cy - .78, .16), .03, 'bo', cor('#ffe35e', 1.8), LUZ, 5, 3)
    def pt(P, N, C, M):
        f = fbm(P * 7, n0); C = C * (.6 + .6 * f[:, None])
        if fe: r = np.clip((fbm(P * 5, n0 + 9) - .47) * 7, 0, 1)[:, None] * (M == METAL)[:, None]; C = C * (1 - r) + cor('#8a4420') * r
        elif id != 'drone_arquiteto': e = np.clip((fbm(P * 9, n0 + 9) - .6) * 9, 0, 1)[:, None] * (M == METAL)[:, None]; C = C * (1 - e) + cor('#33363a') * e
        return C
    s.pinta = pt
# ---------------------------------------------------------------- lulas gigantes
def lula(s):
    O = s.os; q = s.o['q'] / 1.7; a, b, c = s.a, s.b, s.c; R = s.R; lama = s.id == 'moragor'; s.k = .2 * q; s.tris = 4600; s.res = 110; n0 = s.semente; y = O['bo'][1]; hy = O['he'][1]
    s.elip((0, y, 0), (.86 * q, .78 * q, .82 * q), 'bo', a, LIMO); s.elip((0, y + .3 * q, .5 * q), (.7 * q, .3 * q, .4 * q), 'bo', b, LIMO, .1)
    if lama: s.elip((0, hy + .3 * q, -.16 * q), (.8 * q, .78 * q, .86 * q), 'he', a, LIMO, .3); s.elip((0, hy + .8 * q, -.5 * q), (.62 * q, .6 * q, .66 * q), 'he', b, LIMO, .3)
    else: s.cone((0, hy, -.05), (0, hy + 1.5 * q, -.5 * q), .74 * q, .16 * q, 'he', a, LIMO, .3); [s.elip((sg * .55 * q, hy + 1.0 * q, -.42 * q), (.55 * q, .4 * q, .09 * q), 'he', b, LIMO, .1) for sg in (-1, 1)]
    olhos(s, (0, O['ey'][1], .74 * q), .5 * q, .15 * q, 'ey', '#c8ff5a' if lama else '#ffd45e', h=.7); [s.bola((sg * .5 * q, O['ey'][1], .88 * q), .05 * q, 'ey', cor('#050505'), LIMO, 6, 4, (.45, 1.6, .5)) for sg in (-1, 1)]; s.cava((0, y - .3 * q, .84 * q), (.34 * q, .22 * q, .4 * q), .08)
    for i in range(16): u = i / 16 * 6.283; s.garra((math.cos(u) * .33 * q, y - .3 * q + math.sin(u) * .21 * q, .74 * q), (math.cos(u) * .12 * q, y - .3 * q + math.sin(u) * .08 * q, .86 * q), .045 * q, 'bo', cor('#d8cca8'), OSSO, V(math.cos(u) * .03, math.sin(u) * .03, .08), 5, 3)
    for i in range(8):
        t, u, v = O['t' + str(i)], O['u' + str(i)], O['v' + str(i)]; d = V(v[0], 0, v[2]); d /= np.linalg.norm(d); sd = np.cross(V(0, 1, 0), d); e = v + d * .9 * q + V(0, -.16, 0); f = e + d * .5 * q + V(0, .34 * q, 0); s.fio([t - d * .1, u], [.27 * q, .2 * q], 't' + str(i), a, LIMO, .1); s.fio([u, v], [.2 * q, .15 * q], 'u' + str(i), a, LIMO, .08); s.fio([v, e, f], [.15 * q, .09 * q, .025 * q], 'v' + str(i), b, LIMO, .05)
        for (A, B, o_, ra) in ((t, u, 't', .23), (u, v, 'u', .17), (v, e, 'v', .11)):
            for j in range(3): p = seg(A, B, (j + .5) / 3); k = 1 if j % 2 else -1; s.bola(p + V(0, -ra * q * .72, 0) + sd * k * ra * q * .5, ra * q * .38, o_ + str(i), c, LIMO, 7, 3, (1, .55, 1))
    if lama:
        pelo(s, dorso((0, hy + .5, -.9), (0, hy + .4, .4), .7, .66, 1.6), 150, .3, .07, 'he', cor('#5a6a2a'), -.2, .5); [s.fio([V(x, hy + .7, z), V(x * 1.5, hy + 1.1, z - .1), V(x * 1.7 + .1, hy + 1.6, z)], [.06, .045, .012], 'he', cor('#4a3424'), MADEIRA, .03) for x, z in ((-.5, -.2), (.4, -.5), (.1, -.9))]; cogu(s, V(.3, hy + 1.0, .0), V(.3, 1, .2), .16, 'he', cor('#a8e05a', .8)); cogu(s, V(-.4, hy + .9, -.4), V(-.4, 1, 0), .22, 'he', cor('#c86a3a')); [s.pena((math.cos(u) * .72, y + .3, math.sin(u) * .72), V(math.cos(u) * .1, -.9 - .4 * R.rand(), math.sin(u) * .1), .09, 'bo', cor('#4a5a2a'), PELO) for u in np.arange(18) * .35]
    else: [s.garra((math.cos(u) * .6, hy + .5 * h, -.2 + math.sin(u) * .6), (math.cos(u) * .86, hy + .5 * h + .2, -.2 + math.sin(u) * .86), .08, 'he', cor('#ffc0b0'), OSSO) for u in np.arange(7) * .9 for h in (0, 1)]; [s.bola((math.cos(u) * (.7 - .1 * h), hy + .3 * h, -.05 - .1 * h + math.sin(u) * (.7 - .1 * h)), .05, 'he', cor('#ff8a9a', 1.5), LUZ, 6, 4) for u in np.arange(6) * 1.047 + .3 for h in (0, 1, 2)]
    s.desl = lambda p: (fbm(p * 5, n0) - .5) * .09 + (crista(p * 3, n0, 2) - .5) * .05; suja(s, .5, .8, 3)
# ---------------------------------------------------------------- tubarões
def peixe(s):
    o = s.o; O = s.os; q = o['q']; a, b, c = s.a, s.b, s.c; y = O['bo'][1]; R = s.R; id = s.id; s.k = .1 * q; s.tris = 2700; s.res = 100; n0 = s.semente; sap = id == 'peixao'; m = PELE; ol = {'tubarao': '#1a1e22', 'peixao': '#e8ffd0', 'tubarao_agiota': '#ffd45e', 'tubarao_roxo': '#9ff2ee'}[id]
    s.elip((0, y, .06 * q), ((.42 if sap else .32) * q, (.42 if sap else .33) * q, .56 * q), 'bo', a, m); s.elip((0, y - .12 * q, .1 * q), ((.36 if sap else .27) * q, .24 * q, .52 * q), 'bo', c, m, .05); s.cone((0, y, -.3 * q), (0, y + .02, -.95 * q), .25 * q, .1 * q, 'ta', a, m, .12); s.elip((0, y + .02, .62 * q), ((.34 if sap else .25) * q, (.27 if sap else .2) * q, .36 * q), 'he', a, m); s.cone((0, y + .05 * q, .8 * q), (0, y + .08 * q, (1.06 if sap else 1.24) * q), .19 * q, .08 * q, 'he', a, m, .08)
    s.cava((0, y - .13 * q, .86 * q), ((.3 if sap else .2) * q, .1 * q, .34 * q), .04); s.elip((0, y - .23 * q, .72 * q), ((.28 if sap else .19) * q, .07 * q, .34 * q), 'ja', c, m, .03); s.elip((0, y - .15 * q, .62 * q), (.14 * q, .05 * q, .2 * q), 'ja', cor('#7a2a30'), LIMO, .02)
    w = .27 if sap else .18; nt = 9 if sap else 8
    for k in (0, 1):
        for i in range(nt): u = -1.25 + i / (nt - 1) * 2.5; z = (.62 + .36 * math.cos(u)) * q - k * .05 * q; x = math.sin(u) * w * q; L = (.13 if sap else .09) * q * (.7 + .6 * R.rand()); s.garra((x, y - .04 * q, z), (x * .96, y - .04 * q - L, z + .01), .024 * q, 'he', cor('#e8e0cc'), OSSO, n=4, seg=2); s.garra((x, y - .2 * q, z - .03 * q), (x * .96, y - .2 * q + L * .9, z - .03 * q), .022 * q, 'ja', cor('#e8e0cc'), OSSO, n=4, seg=2)
    olhos(s, (0, y + .12 * q, .8 * q), (.27 if sap else .2) * q, .042 * q, 'ey', ol, LUZ if id != 'tubarao' else LIMO, h=1)
    def nad(p, d, w_, osso, cr): s.elip(V(*p) + V(*d) * .4, (max(.022 * q, abs(d[0]) * .62), max(.022 * q, abs(d[1]) * .62), w_), osso, cr, m, .05); s.garra(V(*p) + V(*d) * .2, V(*p) + V(*d) * 1.25 + V(0, 0, -w_ * 1.1), w_ * .6, osso, esc(cr, .7), m, V(0, 0, -.04), 5, 4)
    s.cone((0, y + .22 * q, .06 * q), (0, y + .72 * q, -.2 * q), .13 * q, .02 * q, 'bo', b, m, .06); [s.garra((0, y + .24 * q, (.14 - i * .09) * q), (0, y + (.78 - i * .11) * q, (-.2 - i * .06) * q), .035 * q, 'bo', esc(b, .8), OSSO if sap else m, V(0, 0, .05), 5, 4) for i in range(4)]
    for sg, W in ((-1, 'wR'), (1, 'wL')): s.cone((sg * .24 * q, y - .14 * q, .16 * q), (sg * .82 * q, y - .28 * q, -.1 * q), .1 * q, .015 * q, W, b, m, .05); [s.garra((sg * (.3 + i * .09) * q, y - (.16 + i * .02) * q, (.1 - i * .03) * q), (sg * (.6 + i * .1) * q, y - (.27 + i * .01) * q, (-.24 - i * .03) * q), .035 * q, W, esc(b, .8), m, n=4, seg=2) for i in range(4)]; [s.cava((sg * (.3 if not sap else .4) * q, y + .02, (.36 + i * .07) * q), (.04 * q, .11 * q, .012 * q), .015) for i in range(4)]
    [s.garra((0, y + .02, -.88 * q), (0, y + sg * (.52 if sg > 0 else .36) * q, (-1.36 if sg > 0 else -1.18) * q), .1 * q, 'tb', b, m, V(0, 0, .1), 6, 6) for sg in (-1, 1)]; s.elip((0, y + .02, -.98 * q), (.05 * q, .12 * q, .16 * q), 'tb', b, m, .05)
    if o.get('lanterna'): s.fio([V(0, y + .26 * q, .74 * q), V(0, y + .78 * q, .92 * q), V(0, y + .74 * q, 1.24 * q), V(0, y + .5 * q, 1.4 * q)], [.035 * q, .025 * q, .018 * q, .015 * q], 'he', b, m, .02); s.bola((0, y + .44 * q, 1.42 * q), .09 * q, 'he', cor('#ffe35e', 1.8), LUZ, 9, 6); pelo(s, dorso((0, y + .1, -.5 * q), (0, y + .1, .5 * q), .34 * q, .4 * q, 1.7), 50, .16 * q, .02, 'bo', b, -.7, -.2)
    if o.get('cristal'): [s.garra((R.normal() * .1, y + .2 * q, z * q), (R.normal() * .3, y + (.5 + .2 * R.rand()) * q, (z - .16) * q), .055 * q, 'bo', cor(o['cristal'], 1.3), CRISTAL, n=6, seg=2) for z in np.linspace(-.3, .5, 9)]; [s.garra((sg * .16 * q, y + .16 * q, .8 * q), (sg * .36 * q, y + .46 * q, .66 * q), .04 * q, 'he', cor(o['cristal'], 1.3), CRISTAL, n=6, seg=2) for sg in (-1, 1)]
    if o.get('chapeu'): cartola(s, V(0, y + .2 * q, .58 * q), .16 * q, 'he'); [s.garra((0, y - .3 * q, .4 * q), (sg * .2 * q, y - .3 * q, .44 * q), .08 * q, 'bo', cor('#8a1c22'), PANO, n=4, seg=1) for sg in (-1, 1)]; s.fio([V(-.24 * q, y - .06 * q, .3 * q), V(0, y - .36 * q, .4 * q), V(.24 * q, y - .06 * q, .3 * q)], [.02, .02, .02], 'bo', cor('#d9a441'), OURO, 0); s.bola((0, y - .4 * q, .42 * q), .07 * q, 'bo', cor('#d9a441'), OURO, 9, 5, (1, 1, .4)); s.bola((.2 * q, y + .12 * q, .83 * q), .06 * q, 'he', cor('#d9a441'), OURO, 10, 3, (.5, 1, 1))
    if id == 'tubarao': [s.garra((sg * .3 * q, y + .1 * q, (.1 - i * .1) * q), (sg * .2 * q, y + .27 * q, (.0 - i * .1) * q), .014, 'bo', esc(c, .8), m, n=3, seg=2) for sg in (-1, 1) for i in range(3)]
    s.desl = lambda p: (fbm(p * 12, n0) - .5) * .02 + (crista(p * 4, n0, 2) - .6) * .025; s.pinta = lambda P, N, C, M: C * (.55 + .7 * fbm(P * 5, n0)[:, None])
# ---------------------------------------------------------------- vermes e raízes
def verme(s):
    o = s.o; O = s.os; q = o['q']; a, b, c = s.a, s.b, s.c; R = s.R; cab = o.get('cab', 'boca'); tor = o.get('torcido', 0); m = MADEIRA if cab != 'boca' else PELE; s.k = .07 * q; s.tris = int(2500 + 500 * q); s.res = 104; n0 = s.semente; raio = {'raiz_torta': .24, 'trepadeira': .16, 'mae_raiz': .26}.get(s.id, .29) * q; P = [O['s' + str(i)] for i in range(6)] + [O['he']]; w = lambda i: V(math.sin(i * 1.7) * .13 * q * tor, 0, math.cos(i * 1.7) * .1 * q * tor)
    for i in range(6): r0 = raio * (1 - i * .05); s.cone(P[i] + w(i) * (i > 0), P[i + 1] + w(i + 1) * (i < 5), r0 * 1.02, r0 * .95, 's' + str(i), a, m); (s.elip(seg(P[i], P[i + 1], .5) + w(i + .5), (r0 * 1.2, r0 * .62, r0 * 1.2), 's' + str(i), b if i % 2 else a, m, .05) if cab == 'boca' else s.fio([P[i] + w(i) + V(math.cos(i * 2.) * r0, 0, math.sin(i * 2.) * r0), P[i + 1] + w(i + 1) + V(math.cos(i * 2. + 2) * r0, 0, math.sin(i * 2. + 2) * r0)], [.07 * q, .07 * q], 's' + str(i), b, m, .05))
    tc = cor(o['terra'], .6); [s.elip((math.cos(u) * raio * 1.9, .0, math.sin(u) * raio * 1.9), (raio * (.8 + .4 * R.rand()), .16 * q * (.7 + .8 * R.rand()), raio * .8), 's0', tc, PEDRA, .12) for u in np.arange(7) * .9]; h = O['he']
    if cab == 'boca':
        jub = o.get('juba'); s.elip(h + V(0, .28 * q, .06 * q), (.36 * q, .34 * q, .36 * q), 'he', a, m); s.elip(h + V(0, .5 * q, .02), (.28 * q, .16 * q, .32 * q), 'he', b, OSSO, .05); s.cava(h + V(0, .2 * q, .42 * q), (.25 * q, .2 * q, .36 * q), .05); s.elip(h + V(0, .02 * q, .24 * q), (.27 * q, .09 * q, .3 * q), 'ja', c, m, .04); s.elip(h + V(0, .1 * q, .22 * q), (.13 * q, .04 * q, .24 * q), 'ja', cor('#8a2a34'), LIMO, .02)
        for i in range(11): u = -1.4 + i / 10 * 2.8; x = math.sin(u) * .25 * q; z = (.06 + .36 * math.cos(u)) * q; s.garra(h + V(x, .38 * q, z), h + V(x * .8, .2 * q, z + .02), .03 * q, 'he', cor('#e0d4b4'), OSSO, n=4, seg=2); s.garra(h + V(x, .05 * q, z), h + V(x * .85, .2 * q, z + .03), .026 * q, 'ja', cor('#e0d4b4'), OSSO, n=4, seg=2)
        olhos(s, h + V(0, .46 * q, .28 * q), .2 * q, .045 * q, 'ey', o.get('olho', '#ffb43c')); 
        for i in range(5): p = seg(P[i], P[i + 1], .5); [s.garra(p + V(sg * raio * .7, .05, -raio * .8), p + V(sg * raio * 1.1, .24 * q, -raio * 1.8), .055 * q, 's' + str(i), esc(c, .7), OSSO, V(0, .03, 0), 5, 3) for sg in (-1, 0, 1)]
        if s.id == 'verme_misterio': [s.garra(h + V(sg * .3 * q, .2 * q, .1 * q), h + V(sg * .5 * q, .0, .6 * q), .07 * q, 'he', cor('#5a4028'), OSSO, V(sg * .16, 0, 0), 6, 6) for sg in (-1, 1)]
        if jub: jc = cor(jub, .9); pelo(s, tubo(h + V(0, .2 * q, -.16 * q), h + V(0, .26 * q, .1 * q), .3 * q, .36 * q), 110, .4 * q, .06 * q, 'he', jc, -.5, .1, METAL if s.id == 'verme_ferrugem' else PELO)
        if o.get('chifre'): hn = cor(o['chifre']); [s.garra(h + V(sg * .2 * q, .52 * q, 0), h + V(sg * .34 * q, 1.0 * q, -.2 * q), .06 * q, 'he', hn, OSSO, V(sg * .12, 0, .1), 7, 7) for sg in (-1, 1)]; [s.garra(h + V(math.sin(u) * .24 * q, .56 * q, .1 * q), h + V(math.sin(u) * .36 * q, (.56 + .42 * math.cos(u)) * q, .06 * q), .035 * q, 'he', cor('#d9a441'), OURO, n=4, seg=2) for u in (-.8, -.4, 0, .4, .8)]
        if o.get('anel'): [lathe(s, P[i], [(raio * 1.24, -.05 * q), (raio * 1.32, 0), (raio * 1.24, .05 * q)], 's' + str(i), cor('#d9a441'), OURO, 16) for i in (1, 2, 3, 4, 5)]; [trapo(s, P[i] + V(0, .02, 0), raio * 1.2, raio * 1.6, .34 * q, 12, 's' + str(i), cor(o['anel']), seg=2) for i in (2, 4)]
        if s.id == 'verme_ferrugem': [roda(s, V(sg * raio * 1.05, P[i][1] + .25 * q, 0), .13 * q, sg, 's' + str(i), cor('#8a4a2a')) for i in (1, 3) for sg in (-1, 1)]
    if cab == 'mao':
        s.elip(h + V(0, .2 * q, 0), (.26 * q, .24 * q, .16 * q), 'he', a, m); [s.fio([h + V(x * q, .34 * q, 0), h + V(x * 1.5 * q, (.62 + .06 * (abs(x) < .1)) * q, .06 * q), h + V(x * 1.7 * q, (.86 + .06 * (abs(x) < .1)) * q, .26 * q)], [.06 * q, .05 * q, .03 * q], 'he', a, m, .04) for x in (-.18, -.06, .06, .18)]; [s.garra(h + V(x * 1.7 * q, .86 * q, .26 * q), h + V(x * 1.7 * q, .84 * q, .46 * q), .032 * q, 'he', cor('#2a1c14'), OSSO, V(0, .05, 0)) for x in (-.18, -.06, .06, .18)]; s.fio([h + V(.2 * q, .16 * q, .04), h + V(.42 * q, .3 * q, .12 * q), h + V(.44 * q, .44 * q, .3 * q)], [.06 * q, .05 * q, .02 * q], 'he', a, m, .04); s.bola(h + V(0, .22 * q, .14 * q), .11 * q, 'ey', cor('#e8dcc0'), LIMO, 10, 6); s.bola(h + V(0, .22 * q, .23 * q), .05 * q, 'ey', cor('#ff8a2a', 1.6), LUZ)
    if cab == 'flor':
        mr = s.id == 'mae_raiz'; s.elip(h + V(0, .16 * q, 0), (.27 * q, .2 * q, .27 * q), 'he', a, m); s.cava(h + V(0, .3 * q, .14 * q), (.17 * q, .16 * q, .2 * q), .04); dentes(s, h + V(-.15 * q, .34 * q, .2 * q), h + V(.15 * q, .34 * q, .2 * q), 7, .1 * q, 'he'); dentes(s, h + V(-.14 * q, .14 * q, .24 * q), h + V(.14 * q, .14 * q, .24 * q), 6, .1 * q, 'he', -1); olhos(s, h + V(0, .4 * q, .16 * q), .13 * q, .035 * q, 'ey', o.get('olho', '#ffe35e'))
        for k in range(2):
            for i in range(9): u = i * .698 + k * .35; d = V(math.cos(u) * (.62 - .16 * k), .16 + .28 * k, math.sin(u) * (.62 - .16 * k)) * q; s.pena(h + V(math.cos(u) * .14 * q, .16 * q, math.sin(u) * .14 * q), d, .13 * q, 'he', esc(c, .5 + .4 * k), PELO, 2)
        if mr: [s.fio([h + V(math.cos(u) * .2 * q, .2 * q, math.sin(u) * .2 * q - .05), h + V(math.cos(u) * .5 * q, .6 * q, math.sin(u) * .3 * q - .1), h + V(math.cos(u) * .6 * q, .98 * q, math.sin(u) * .4 * q)], [.06 * q, .04 * q, .01 * q], 'he', b, m, .03) for u in np.arange(6) * 1.047]
        if o.get('espinho'): [s.garra(seg(P[i], P[i + 1], t) + w(i + t) + V(math.cos(u), .1, math.sin(u)) * raio * .8, seg(P[i], P[i + 1], t) + w(i + t) + V(math.cos(u), .3, math.sin(u)) * raio * 1.9, .025 * q, 's' + str(i), cor(o['espinho'], .8), OSSO, n=4, seg=2) for i in range(6) for t, u in ((.2, i * 1.3), (.5, i * 1.3 + 2), (.8, i * 1.3 + 4))]
    if o.get('folha'): [s.pena(seg(P[i], P[i + 1], R.rand()) + V(math.cos(u) * raio, 0, math.sin(u) * raio), V(math.cos(u) * .3, .12 * R.normal(), math.sin(u) * .3) * q, .1 * q, 's' + str(i), esc(cor(o['folha']), .35 + .5 * R.rand()), PELO, 2) for i in range(6) for u in R.rand(5) * 6.28]; raizes(s, (0, .3 * q, 0), 6, raio * 3.4, raio * .4, 's0', b, 0, m)
    if cab == 'boca': s.desl = lambda p: np.abs(np.sin(p[..., 1] * 17 / q)) * .025 * q + (fbm(p * 7, n0) - .5) * .05
    else: s.desl = lambda p: (crista(np.stack([np.arctan2(p[..., 0], p[..., 2]) * 1.6, p[..., 1] * 2.2, p[..., 0]], -1), n0, 3) - .5) * .1 * q + (fbm(p * 11, n0) - .5) * .03
    suja(s, .45, .85, 4)
# ---------------------------------------------------------------- a galinha
def ave(s):
    O = s.os; a, b, c = cor('#d8d0c0'), cor('#8a7a68'), s.c; q = 1; s.k = .1; s.tris = 2000; R = s.R; s.elip((0, .8, 0), (.27, .3, .38), 'bo', a, PELO); s.elip((0, .86, .24), (.2, .24, .2), 'bo', a, PELO); s.cone((0, .98, .26), (0, 1.42, .34), .15, .11, 'he', a, PELO); s.elip((0, 1.52, .4), (.14, .14, .17), 'he', a, PELO); s.garra((0, 1.52, .54), (0, 1.42, .8), .07, 'he', cor('#c8862a'), OSSO, V(0, .05, .02), 6, 4); s.garra((0, 1.44, .52), (0, 1.38, .68), .05, 'ja', cor('#a86a1c'), OSSO); olhos(s, (0, 1.57, .5), .1, .035, 'ey', '#ff3a2a', h=1)
    [s.garra((0, 1.62 + .02 * (i == 1), .5 - i * .1), (0, 1.84 + .04 * (i == 1), .46 - i * .13), .05, 'he', cor('#a8201c'), LIMO, n=5, seg=3) for i in range(4)]; [s.garra((sg * .04, 1.38, .54), (sg * .05, 1.18, .56), .045, 'ja', cor('#a8201c'), LIMO, V(0, 0, .03)) for sg in (-1, 1)]
    pelo(s, tubo((0, 1.0, .24), (0, 1.44, .34), .17, .12), 70, .16, .06, 'he', a, -.3, 1.2); pelo(s, tubo((0, .74, -.3), (0, .8, .3), .27, .25), 110, .18, .08, 'bo', mistura(a, b, .4), -1.1, .2); [s.pena((R.normal() * .08, 1.0, -.34), V(R.normal() * .3, .5 + .2 * R.rand(), -.4 - .3 * R.rand()), .09, 'ta', esc(cor('#2a2a34'), .6 + R.rand()), PELO, 2) for _ in range(12)]
    for sg, W in ((-1, 'wR'), (1, 'wL')): s.elip((sg * .3, .88, 0), (.07, .17, .28), W, b, PELO, .04); [s.pena((sg * .33, .86 - i * .02, .1 - i * .04), V(sg * .06, -.1 - .02 * i, -.44 - .02 * i), .08, W, esc(b, .5 + .1 * i), PELO) for i in range(7)]
    for sg, l, k in ((-1, 'l1', 'k1'), (1, 'l2', 'k2')): s.cone((sg * .14, .62, 0), (sg * .15, .36, -.02), .12, .05, l, a, PELO, .05); s.cone((sg * .15, .36, -.02), (sg * .15, .06, .02), .032, .028, k, cor('#b8862a'), OSSO, .01); [s.garra((sg * .15, .05, .02), (sg * .15 + math.sin(u) * .2, .0, .02 + math.cos(u) * .22), .028, k, cor('#b8862a'), OSSO, V(0, .03, 0), 5, 3) for u in (-.6, 0, .6, 3.14)]
    s.garra((.14, 1.44, .66), (-.36, 1.5, .98), .05, 'he', cor('#c8ccd0'), METAL, V(-.05, .06, .05), 4, 5); s.garra((.12, 1.44, .66), (.34, 1.4, .56), .035, 'he', cor('#4a2a1a'), MADEIRA, n=6, seg=1); s.garra((-.1, .84, .36), (.1, .7, .42), .02, 'bo', cor('#7a1420'), LIMO); s.pinta = lambda P, N, C, M: C * (.6 + .6 * fbm(P * 8, s.semente)[:, None])
