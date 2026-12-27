# Escultor: formas orgânicas por campo de distância (numpy) + acabamento no Blender (redução, normais, oclusão).
import bpy, numpy as np, math, zlib
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from skimage.measure import marching_cubes
PELE, PANO, COURO, METAL, PELO, PEDRA, MADEIRA, OSSO, MALHA, LIMO, CRISTAL, OURO, LUZ = 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 15
def cor(h, k=1.0):
    h = h.lstrip('#'); c = np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32); return np.clip((c ** 2.2) * k, 0, 1)
def V(*a): return np.array(a, np.float32)
def mistura(a, b, t): return a + (b - a) * t
# ruído de valor 3D vetorizado
def _h(i, j, k, s):
    n = (i * 374761393 + j * 668265263 + k * 2147483647 + s * 1274126177) & 0xffffffff; n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff; return ((n ^ (n >> 16)) & 0xffff).astype(np.float32) / 65535
def ruido(p, s=0):
    i = np.floor(p).astype(np.int64); f = (p - i).astype(np.float32); u = f * f * (3 - 2 * f); r = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1): r = r + _h(i[..., 0] + a, i[..., 1] + b, i[..., 2] + c, s) * (u[..., 0] if a else 1 - u[..., 0]) * (u[..., 1] if b else 1 - u[..., 1]) * (u[..., 2] if c else 1 - u[..., 2])
    return r
def fbm(p, s=0, o=4): r = 0; a = .5; t = 0
def fbm(p, s=0, o=4):
    r = 0; a = .5; t = 0
    for k in range(o): r = r + ruido(p * (2 ** k) + k * 7.3, s + k) * a; t += a; a *= .5
    return r / t
def crista(p, s=0, o=3): 
    r = 0; a = .5; t = 0
    for k in range(o): r = r + (1 - np.abs(ruido(p * (2 ** k) + k * 3.1, s + k) * 2 - 1)) * a; t += a; a *= .5
    return r / t
def voronoi(p, s=0):
    i = np.floor(p).astype(np.int64); f = p - i; d1 = np.full(p.shape[:-1], 9., np.float32); d2 = d1.copy(); idc = np.zeros(p.shape[:-1], np.float32)
    for a in (-1, 0, 1):
        for b in (-1, 0, 1):
            for c in (-1, 0, 1):
                q = i + np.array([a, b, c]); o = np.stack([_h(q[..., 0], q[..., 1], q[..., 2], s + t) for t in (1, 2, 3)], -1); d = np.linalg.norm(np.array([a, b, c]) + o - f, axis=-1); m = d < d1; d2 = np.where(m, d1, np.minimum(d2, d)); idc = np.where(m, _h(q[..., 0], q[..., 1], q[..., 2], s + 9), idc); d1 = np.where(m, d, d1)
    return d1, d2, idc
def eixo(a, b):
    z = (b - a); L = np.linalg.norm(z); z = z / (L + 1e-6); x = np.cross(V(0, 1, 0) if abs(z[1]) < .9 else V(1, 0, 0), z); x /= np.linalg.norm(x) + 1e-6; return np.stack([x, np.cross(z, x), z]), L
class Bicho:
    """Junta volumes (viram uma pele só) e detalhes (dentes, garras, olhos, placas: ficam nítidos)."""
    def __init__(s, d, id):
        s.d = d; s.id = id; s.o = d['o']; s.os = {n: V(*p) for n, _, p in d['ossos']}; s.pai = {n: p for n, p, _ in d['ossos']}; s.nomes = [n for n, _, _ in d['ossos']]; s.R = np.random.RandomState(zlib.crc32(id.encode()) & 0x7fffffff); s.vol = []; s.det = []; s.g = 0; s.gr = []; s.marg = 0; s.mg = []; s.corta = []; s.desl = None; s.pinta = None; s.k = .1; s.tris = 2200; s.semente = zlib.crc32(id.encode()) % 997; s.res = 84
        pal = d['o'].get('pal') or ['#8b7d6a', '#776a59', '#a4957e', '#ffb43c']; s.pal = [cor(c) for c in pal]; s.a, s.b, s.c = (s.pal + s.pal)[:3]
    # --- volumes ---
    def elip(s, c, r, osso, cr, m=PELE, k=None, rot=None): s.vol.append(('e', V(*c), V(*r), osso, cr, m, k, rot)); return s
    def cone(s, a, b, ra, rb, osso, cr, m=PELE, k=None): s.vol.append(('c', V(*a), V(*b), ra, rb, osso, cr, m, k)); return s
    def fio(s, pts, rs, ossos, cr, m=PELE, k=None):
        for i in range(len(pts) - 1): s.cone(pts[i], pts[i + 1], rs[i], rs[i + 1], ossos[i] if isinstance(ossos, (list, tuple)) else ossos, cr, m, k)
        return s
    def caixa(s, M, h, r, osso, cr, m=PELE, k=None, tp=1., tz=1.): s.vol.append(('b', np.array(M, np.float32), V(*h), r, osso, cr, m, k, tp, tz)); return s
    def cava(s, c, r, k=.04): s.corta.append((V(*c), V(*r), k)); return s
    # --- detalhes nítidos ---
    def malha(s, v, f, osso, cr, m, liso=True, nor=None): s.gr.append(s.g); s.mg.append(s.marg); s.det.append((np.array(v, np.float32), f, osso, cr if isinstance(cr, np.ndarray) and cr.ndim == 2 else np.tile(cr, (len(v), 1)), m, liso, nor)); return s
    def garra(s, a, b, r, osso, cr, m=OSSO, curva=None, n=5, seg=3):
        a, b = V(*a), V(*b); c = V(0, 0, 0) if curva is None else V(*curva); vs = []; fs = []
        for i in range(seg + 1):
            t = i / seg; p = mistura(a, b, t) + c * (4 * t * (1 - t)) ; E, _ = eixo(a, b + c * .2); q = r * (1 - t) ** .8 + .002
            for j in range(n): an = j / n * 6.283; vs.append(p + E[0] * math.cos(an) * q + E[1] * math.sin(an) * q)
        for i in range(seg):
            for j in range(n): x, y = i * n + j, i * n + (j + 1) % n; fs.append((x, y, y + n, x + n))
        return s.malha(vs, fs, osso, cr, m)
    def bola(s, c, r, osso, cr, m=PELE, n=8, h=5, esc=(1, 1, 1)):
        vs = []; fs = []; c = V(*c)
        for i in range(h + 1):
            f = i / h * math.pi
            for j in range(n): a = j / n * 6.283; vs.append(c + V(math.sin(f) * math.cos(a) * esc[0], math.cos(f) * esc[1], math.sin(f) * math.sin(a) * esc[2]) * r)
        for i in range(h):
            for j in range(n): x, y = i * n + j, i * n + (j + 1) % n; fs.append((x, x + n, y + n, y)[::-1])
        return s.malha(vs, fs, osso, cr, m)
    def bloco(s, M, h, osso, cr, m=METAL, ch=.12, tp=1., tz=1.):
        """caixa com quinas chanfradas"""
        M = np.array(M, np.float32); h = V(*h); e = min(h) * ch * 2; vs = []; fs = []
        def P(x, y, z): t = 1 + (tp - 1) * (y / h[1] + 1) / 2; u = 1 + (tz - 1) * (y / h[1] + 1) / 2; q = M @ np.array([x * t, y, z * u, 1], np.float32); return q[:3]
        idx = {}
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    for ax in range(3): c = [sx * h[0], sy * h[1], sz * h[2]]; c = [c[i] if i == ax else c[i] - np.sign(c[i]) * min(e, h[i] * .5) for i in range(3)]; idx[(sx, sy, sz, ax)] = len(vs); vs.append(P(*c))
        for ax in range(3):
            o = [i for i in range(3) if i != ax]
            for sg in (-1, 1):
                q = []
                for u, w in ((-1, -1), (1, -1), (1, 1), (-1, 1)): k = [0, 0, 0]; k[ax] = sg; k[o[0]] = u; k[o[1]] = w; q.append(idx[(*k, ax)])
                fs.append(tuple(q))
        for ax in range(3):
            o = [i for i in range(3) if i != ax]
            for u in (-1, 1):
                for w in (-1, 1):
                    k0 = [0, 0, 0]; k0[o[0]] = u; k0[o[1]] = w; k1 = list(k0); k0[ax] = -1; k1[ax] = 1; fs.append((idx[(*k0, o[0])], idx[(*k1, o[0])], idx[(*k1, o[1])], idx[(*k0, o[1])]))
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1): fs.append(tuple(idx[(sx, sy, sz, a)] for a in range(3)))
        c0 = np.mean(vs, 0); ok = []
        for f in fs: A, B, C = vs[f[0]], vs[f[1]], vs[f[2]]; ok.append(f if np.cross(B - A, C - A) @ (np.mean([vs[i] for i in f], 0) - c0) >= 0 else f[::-1])
        return s.malha(vs, ok, osso, cr, m, False)
    def pena(s, a, d, w, osso, cr, m=PELO, n=1, nn=None):
        """tufo achatado de pelo, folha ou trapo: duas faces cruzadas"""
        a = V(*a); d = V(*d); E, L = eixo(a, a + d); vs = []; fs = []
        for r in range(n): x = E[0] * math.cos(r * 1.57) + E[1] * math.sin(r * 1.57); b = len(vs); vs += [a - x * w, a + x * w, a + d * .55 + x * w * .7 + E[1] * L * .06, a + d, a + d * .55 - x * w * .7 + E[1] * L * .06]; fs += [(b, b + 1, b + 2, b + 3, b + 4)]
        base = np.array(cr) if nn is None else np.array(cr); cc = np.tile(base, (len(vs), 1)); cc[0::5] *= .5; cc[1::5] *= .5; return s.malha(vs, fs, osso, cc.astype(np.float32), m, True, V(*nn) if nn is not None else V(0, .6, 0) + d / (L + 1e-6) * -.2 + V(0, .5, 0))
    # --- distância de tudo num conjunto de pontos ---
    def _d(s, v, p):
        if v[0] == 'e':
            q = p - v[1]
            if v[7] is not None: q = q @ np.array(v[7], np.float32).T
            r = v[2]; n = np.linalg.norm(q / r, axis=-1); g = np.linalg.norm(q / (r * r), axis=-1) + 1e-6; return n * (n - 1) / g
        if v[0] == 'c':
            a, b, ra, rb = v[1:5]; ab = b - a; t = np.clip(((p - a) @ ab) / (ab @ ab + 1e-9), 0, 1); return np.linalg.norm(p - a - t[..., None] * ab, axis=-1) - (ra + (rb - ra) * t)
        M, h, r, tp, tz = v[1], v[2], v[3], v[8], v[9]; A = M[:3, :3]; e = np.linalg.norm(A, axis=0); q = (p - M[:3, 3]) @ (A / e); H = h * e; y = np.clip(q[..., 1] / H[1], -1, 1); sx = 1 + (tp - 1) * (y + 1) / 2; sz = 1 + (tz - 1) * (y + 1) / 2; q = np.stack([q[..., 0] / np.maximum(sx, .12), q[..., 1], q[..., 2] / np.maximum(sz, .12)], -1); r = min(r, min(H) * .98); g = np.abs(q) - (H - r); return (np.linalg.norm(np.maximum(g, 0), axis=-1) + np.minimum(g.max(-1), 0) - r) * np.clip(np.minimum(sx, sz), .3, 1)
    def _meta(s, v): return (v[5 - 2 + 0], v[4], v[5], v[6]) if v[0] == 'e' else (v[5], v[6], v[7], v[8]) if v[0] == 'c' else (v[4], v[5], v[6], v[7])
    def campo(s, p):
        D = None
        for v in s.vol:
            d = s._d(v, p); k = s._meta(v)[3]; k = s.k if k is None else k
            if D is None: D = d; continue
            if k <= 0: D = np.minimum(D, d)
            else: h = np.maximum(k - np.abs(D - d), 0) / k; D = np.minimum(D, d) - h * h * k * .25
        for c, r, k in s.corta: q = p - c; n = np.linalg.norm(q / r, axis=-1); g = np.linalg.norm(q / (r * r), axis=-1) + 1e-6; d = -(n * (n - 1) / g); h = np.maximum(k - np.abs(D - d), 0) / k; D = np.maximum(D, d) + h * h * k * .25
        return D
    def _finos(s):
        # roupa e armadura nunca entram no corpo: empurra para fora o que estiver dentro
        for d, g in zip(s.det, s.mg):
            if g and s.vol:
                v = d[0]
                for _ in range(3):
                    D = s._dd(v); m = D < g
                    if not m.any(): break
                    q = v[m]; e = .006; G = np.stack([s._dd(q + V(*(e * (i == a) for a in range(3)))) - s._dd(q - V(*(e * (i == a) for a in range(3)))) for i in range(3)], -1); G /= np.linalg.norm(G, axis=1, keepdims=True) + 1e-9; v[m] = q + G * (g - D[m])[:, None]
        # tubos finos demais para a grade viram malha
        if not s.vol: return
        lo, hi = V(9, 9, 9), V(-9, -9, -9)
        for v in s.vol:
            for q in ([v[1] - v[2], v[1] + v[2]] if v[0] == 'e' else [v[1], v[2]] if v[0] == 'c' else [v[1][:3, 3]]): lo = np.minimum(lo, q); hi = np.maximum(hi, q)
        h = max(hi - lo + .2) / s.res; fica = []
        for v in s.vol:
            if v[0] == 'c' and max(v[3], v[4]) < h * 1.05 and np.linalg.norm(v[1] - v[2]) > 1e-4: s._tubo(v[1], v[2], v[3], v[4], v[5], v[6], v[7])
            else: fica.append(v)
        s.vol = fica
    def _tubo(s, a, b, ra, rb, osso, cr, m, n=5):
        E, _ = eixo(a, b); vs = [a - E[2] * ra * .6]
        for p, r in ((a, ra), (b, rb)): vs += [p + E[0] * math.cos(j / n * 6.283) * r + E[1] * math.sin(j / n * 6.283) * r for j in range(n)]
        vs.append(b + E[2] * rb * .6); e = len(vs) - 1; fs = [(0, 1 + (j + 1) % n, 1 + j) for j in range(n)] + [(1 + j, 1 + (j + 1) % n, 1 + n + (j + 1) % n, 1 + n + j) for j in range(n)] + [(e, 1 + n + j, 1 + n + (j + 1) % n) for j in range(n)]; s.malha(vs, fs, osso, cr, m)
    # --- fecha o modelo ---
    def pronto(s, ao=True):
        s._finos()
        P = N = K = B = W = M = None; F = np.zeros((0, 3), np.int32); partes = []
        if s.vol:
            lo, hi = V(9, 9, 9), V(-9, -9, -9)
            for v in s.vol:
                if v[0] == 'e': r = max(v[2]) if v[7] is not None else v[2]; lo = np.minimum(lo, v[1] - r); hi = np.maximum(hi, v[1] + r)
                elif v[0] == 'c':
                    for q, r in ((v[1], v[3]), (v[2], v[4])): lo = np.minimum(lo, q - r); hi = np.maximum(hi, q + r)
                else: A = np.abs(v[1][:3, :3]) @ v[2]; lo = np.minimum(lo, v[1][:3, 3] - A); hi = np.maximum(hi, v[1][:3, 3] + A)
            lo -= .1; hi += .1; h = max(hi - lo) / s.res; n = np.ceil((hi - lo) / h).astype(int) + 1; g = np.stack(np.meshgrid(*[lo[i] + np.arange(n[i]) * h for i in range(3)], indexing='ij'), -1).astype(np.float32); D = s.campo(g)
            if s.desl: 
                m = np.abs(D) < h * 5; q = g[m]; D[m] = D[m] - s.desl(q) 
            v, f, nn, _ = marching_cubes(D.astype(np.float32), 0, spacing=(h, h, h)); v = v + lo; f = f[:, ::-1]
            me = bpy.data.meshes.new('t'); me.from_pydata(v.tolist(), [], f.tolist()); ob = bpy.data.objects.new('t', me); bpy.context.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob; alvo = s.tris
            nt = sum(max(1, sum(len(x) - 2 for x in d[1])) for d in s.det); alvo = max(s.tris * .45, s.tris - nt)
            mo = ob.modifiers.new('s', 'SMOOTH'); mo.factor = .5; mo.iterations = 2; mo = ob.modifiers.new('d', 'DECIMATE'); mo.ratio = min(1, alvo / max(1, len(f))); dg = bpy.context.evaluated_depsgraph_get(); ev = ob.evaluated_get(dg); m2 = ev.to_mesh(); m2.calc_loop_triangles(); vv = np.empty(len(m2.vertices) * 3, np.float32); m2.vertices.foreach_get('co', vv); vv = vv.reshape(-1, 3); ff = np.array([t.vertices[:] for t in m2.loop_triangles], np.int32); ev.to_mesh_clear(); bpy.data.objects.remove(ob); bpy.data.meshes.remove(me)
            # normal pelo gradiente do campo: fica lisa mesmo com poucos triângulos
            e = h * .9; G = np.stack([(s._dd(vv + V(*(e * (i == a) for a in range(3)))) - s._dd(vv - V(*(e * (i == a) for a in range(3))))) for i in range(3)], -1); G /= np.linalg.norm(G, axis=1, keepdims=True) + 1e-9
            ds = np.stack([s._d(x, vv) for x in s.vol], 1); mt = [s._meta(x) for x in s.vol]; w = np.exp(-np.maximum(ds - ds.min(1, keepdims=True), 0) / .028); C = np.stack([m[1] for m in mt]); col = (w @ C) / w.sum(1, keepdims=True); mat = np.array([m[2] for m in mt])[ds.argmin(1)]
            nb = len(s.nomes); wb = np.zeros((len(vv), nb), np.float32); w2 = np.exp(-np.maximum(ds - ds.min(1, keepdims=True), 0) / .055)
            for i, m in enumerate(mt): j = s.nomes.index(m[0]); wb[:, j] = np.maximum(wb[:, j], w2[:, i])
            partes.append([vv, G, col.astype(np.float32), mat, wb, ff])
        for v, fs, o, c, m, liso, nor in s.det:
            t = [];
            for q in fs: t += [(q[0], q[i], q[i + 1]) for i in range(1, len(q) - 1)]
            t = np.array(t, np.int32); a, b, c2 = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]; fn = np.cross(b - a, c2 - a); cen = v.mean(0)
            if m != 14 and ((a + b + c2) / 3 - cen).ravel() @ fn.ravel() < 0: t = t[:, ::-1]; fn = -fn
            if nor is not None: n = np.tile(nor / (np.linalg.norm(nor) + 1e-9), (len(v), 1)).astype(np.float32)
            elif liso: n = np.zeros_like(v); [np.add.at(n, t[:, i], fn) for i in range(3)]; n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
            else: n = np.repeat(fn / (np.linalg.norm(fn, axis=1, keepdims=True) + 1e-9), 3, 0); v = v[t.ravel()]; c = c[t.ravel()]; t = np.arange(len(v)).reshape(-1, 3).astype(np.int32); v, n, c, t = solda(v, n, c, t)
            wb = np.zeros((len(v), len(s.nomes)), np.float32)
            if callable(o): o(v, wb, s)
            else: wb[:, s.nomes.index(o)] = 1
            partes.append([v, n, c, np.full(len(v), m), wb, t])
        base = 0; L = [[], [], [], [], [], []]
        for p in partes: p[5] = p[5] + base; base += len(p[0]); [L[i].append(p[i]) for i in range(6)]
        P, N, C, M, W, F = [np.concatenate(x) for x in L]
        ao = oclusao(P, N, F, s.semente) if ao else np.ones(len(P), np.float32); fino = np.concatenate([np.full(len(p[0]), 1 if q else 0) for p, q in zip(partes, ([False] if s.vol else []) + [d[6] is not None for d in s.det])]); ao = np.where(fino > 0, np.maximum(ao, .82), ao); C = C * (ao[:, None] ** 1.1); 
        if s.pinta: C = s.pinta(P, N, C, M)
        G = np.concatenate(([np.zeros(len(partes[0][5]), int)] if s.vol else []) + [np.full(len(p[5]), g) for p, g in zip(partes[1 if s.vol else 0:], s.gr)]) if len(s.gr) + bool(s.vol) else np.zeros(0, int); return dict(p=P, n=N, c=np.clip(C, 0, 1), m=M.astype(np.uint8), w=W, f=F, g=G)
    def _dd(s, p): D = s.campo(p); return D - s.desl(p) if s.desl else D
def solda(v, n, c, t):
    k = np.round(np.concatenate([v, n * .5], 1) * 2000).astype(np.int64); _, i, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); return v[i], n[i], c[i], inv.reshape(-1)[t.ravel()].reshape(-1, 3).astype(np.int32)
_dirs = None
def oclusao(P, N, F, s=0, n=14, R=.55):
    global _dirs
    if _dirs is None: r = np.random.RandomState(3); d = r.normal(size=(64, 3)); _dirs = d / np.linalg.norm(d, axis=1, keepdims=True)
    T = BVHTree.FromPolygons([Vector(p) for p in P.tolist()], F.tolist(), epsilon=0.0); out = np.ones(len(P), np.float32)
    for i in range(len(P)):
        nn = N[i]; h = 0.; c = 0
        for d in _dirs[(i * 7) % 40:(i * 7) % 40 + n]:
            q = d if d @ nn > 0 else -d; o = P[i] + nn * .012; r = T.ray_cast(Vector(o), Vector(q), R); c += 1
            if r[0] is not None: h += 1 - r[3] / R
        out[i] = 1 - .8 * h / c
    out *= .82 + .18 * np.clip(N[:, 1] * .5 + .5, 0, 1); return out

def junta(ms, ao=True, R=.4):
    """une modelos feitos à parte (corpo, cabeça, chapéu) e recalcula a sombra entre eles"""
    b = 0; F = []
    for m in ms: F.append(m['f'] + b); b += len(m['p'])
    o = {k: np.concatenate([m[k] for m in ms]) for k in 'pncmwg'}; o['f'] = np.concatenate(F)
    if ao: a = oclusao(o['p'], o['n'], o['f'], 1, R=R); o['c'] = np.clip(o['c'] * np.where(o['m'] == LUZ, 1, np.maximum(a, .25) ** 1.15)[:, None], 0, 1)
    return o
