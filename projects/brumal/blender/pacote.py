# Assa todos os modelos e empacota num arquivo só. Uso: pacote.py assa i/n [filtro]   |   pacote.py junta
import sys, os, json, pickle, zlib, struct, time, traceback, hashlib
import numpy as np
A = os.path.dirname(os.path.abspath(__file__)) + '/'; CX = A + 'assado/'; os.makedirs(CX, exist_ok=True)
def lista():
    B, G, W = [json.load(open(A + f)) for f in ('bichos.json', 'gente.json', 'armas.json')]; L = [('b:' + k, 'bicho') for k in B] + [('b:' + k, 'gente') for k in G['inimigos']] + [('n:' + k, 'npc') for k in G['npcs']] + [('r:trapos', 'roupa')] + [('r:' + k, 'roupa') for k in G['armaduras']] + [('a:' + k, 'acess') for k in G['acess']] + [('w:' + k, 'arma') for k in W]
    import mundo; L += [('m:' + k + s, 'mundo') for k, (f, a) in mundo.TODOS.items() for s in (('', '_l') if k[:3] in ('arv', 'ped') and a != 'toco' else ('',))] + [('c:cavalo', 'cavalo')]; return L, B, G, W
def faz(k, t, B, G, W):
    id = k[2:]
    if t == 'bicho':
        import familias; from escultor import Bicho; s = Bicho(B[id], id); getattr(familias, B[id]['f'])(s); return s.pronto()
    if t in ('gente', 'npc'): import gente; return gente.gente(G['inimigos' if t == 'gente' else 'npcs'][id]['L'], id)
    if t == 'roupa': from mostrag import LOOK, TRAPOS; import gente; return gente.gente(TRAPOS, id) if id == 'trapos' else gente.gente({**LOOK, **G['armaduras'][id]['L']}, id)
    if t == 'acess': import gente; return gente.acessorio(G['acess'][id]['L'], id)
    if t == 'arma': import armas; return armas.arma(id, W[id])
    if t == 'mundo': import mundo; lo = id.endswith('_l'); f, a = mundo.TODOS[id[:-2] if lo else id]; return f(a, 1 if lo else 0)
    import mundo; return mundo.cavalo(id)
def arq(k): return CX + hashlib.md5(k.encode()).hexdigest() + '.pkl'
def zz(a): a = a.astype(np.int32); d = np.diff(a, prepend=0); return ((d << 1) ^ (d >> 31)).astype(np.uint32)
def planos(a): z = zz(a); return (z & 255).astype(np.uint8).tobytes() + ((z >> 8) & 255).astype(np.uint8).tobytes()
def d8(a): return np.diff(a.astype(np.int32), prepend=0).astype(np.uint8).tobytes()
def codifica(m, k):
    P, N, C, M, W, F, G = m['p'].astype(np.float64), m['n'].astype(np.float64), m['c'].astype(np.float64), m['m'].copy(), m['w'], m['f'], m['g']; ar = (np.linalg.norm(np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]), axis=1) > 1e-9); F, G = F[ar], G[ar]; o = np.argsort(G, kind='stable'); F, G = F[o], G[o]
    u, fi = np.unique(F.ravel(), return_index=True); ordv = u[np.argsort(fi)]; mp = np.zeros(len(P), int); mp[ordv] = np.arange(len(ordv)); F = mp[F]; P, N, C, M, W = P[ordv], N[ordv], C[ordv], M[ordv], W[ordv]
    # menos saturado e um tom mais escuro: cor de tinta velha
    luz = M == 15; l = (C @ [.2126, .7152, .0722])[:, None]; s = np.full(len(C), .8 if k[0] in 'mc' else .72); f = np.full(len(C), .92)
    if k[0] not in 'mc':
        for mt, a_, b_ in ((0, .96, 1.02), (12, .96, 1.02), (9, 1.0, .5), (10, .95, .62), (3, .7, .78), (11, .9, .85), (7, .8, .74), (5, .8, .85), (4, .8, .85)): q_ = m['m'] == mt; q_ = q_[ordv]; s[q_] = a_; f[q_] = b_
    C = np.where(luz[:, None], C, (l + (C - l) * s[:, None]) * f[:, None])
    M[M == 12] = 0; M[M == 13] = 4; 
    if k[0] == 'm': f = M == 14; M[f] = 20 if 'pinho' in k else 21 if 'palmeira' in k else 14; M[(M == 6) & ('arv_' in k)] = 23
    M[luz] = 31; lo, hi = P.min(0), P.max(0); sz = np.maximum(hi - lo, 1e-5); q = np.round((P - lo) / sz * 16383).astype(int)
    N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-9; n = N / np.abs(N).sum(1, keepdims=True); ox, oy = n[:, 0].copy(), n[:, 1].copy(); b = n[:, 2] < 0; ox[b], oy[b] = (1 - np.abs(n[b, 1])) * np.where(n[b, 0] >= 0, 1, -1), (1 - np.abs(n[b, 0])) * np.where(n[b, 1] >= 0, 1, -1); ox, oy = [np.round((a * .5 + .5) * 63).astype(int) for a in (ox, oy)]
    c = np.round(np.clip(C, 0, 1) ** (1 / 2.2) * 63).astype(int); i0 = W.argmax(1); w0 = W[np.arange(len(W)), i0].copy(); W2 = W.copy(); W2[np.arange(len(W)), i0] = 0; i1 = W2.argmax(1); w1 = W2[np.arange(len(W)), i1]; f = w1 / (w0 + w1 + 1e-9); f = np.round(np.clip(f, 0, .5) * 30).astype(int); i1 = np.where(f == 0, i0, i1)
    gc = [int((G == g).sum()) for g in range(5)]; nv, nt = len(P), len(F); assert nv < 65536
    raw = struct.pack('<HH6f5H', nv, nt, *lo, *sz, *gc) + b''.join(planos(q[:, i]) for i in range(3)) + d8(ox) + d8(oy) + d8(c[:, 1]) + d8(c[:, 0] - c[:, 1]) + d8(c[:, 2] - c[:, 1]) + d8(M) + d8(i0) + d8(i1) + d8(f) + planos(F.ravel()); z = zlib.compressobj(9, zlib.DEFLATED, -15); return z.compress(raw) + z.flush(), nv, nt
if __name__ == '__main__':
    L, B, G, W = lista()
    if sys.argv[1] == 'assa':
        i, n = map(int, sys.argv[2].split('/')); fil = sys.argv[3] if len(sys.argv) > 3 else ''; t0 = time.time()
        for j, (k, t) in enumerate(L):
            if j % n != i or not any(k.startswith(x) for x in fil.split(',')): continue
            try:
                m = faz(k, t, B, G, W)
                if m is None: print('vazio', k); continue
                pickle.dump({a: m[a] for a in 'pncmwfg'}, open(arq(k), 'wb'))
            except Exception as e: print('ERRO', k, e); traceback.print_exc(limit=-2)
        print('fim', i, round(time.time() - t0), 's')
    else:
        idx, blob = {}, b''; tv = tt = 0; tam = {}
        for k, t in L:
            if not os.path.exists(arq(k)): print('faltou', k); continue
            z, nv, nt = codifica(pickle.load(open(arq(k), 'rb')), k); idx[k] = [len(blob), len(z)]; blob += z; tv += nv; tt += nt; tam[t] = tam.get(t, 0) + len(z)
        import gente, mundo; json.dump({'i': idx, 'gente': [[n, p, [round(x, 4) for x in q]] for n, p, q in gente.HB], 'cavalo': [[n, p, [round(x, 4) for x in q]] for n, p, q in mundo.CV]}, open(A + 'modelos.json', 'w'), separators=(',', ':')); open(A + 'modelos.bin', 'wb').write(blob); print(len(idx), 'modelos', len(blob) / 1e6, 'MB', tv, 'vértices', tt, 'triângulos', {k: round(v / 1e6, 2) for k, v in tam.items()})
