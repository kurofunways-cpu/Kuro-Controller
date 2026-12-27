# Texturas que se repetem sem emenda. R = relevo, G = tom, B = brilho, A = recorte (só folhas)
import numpy as np; from scipy.spatial import cKDTree; from scipy.ndimage import gaussian_filter as gf; from PIL import Image, ImageDraw
N = 256; rs = np.random.RandomState(11); y, x = np.mgrid[0:N, 0:N] / N
def nz(b=1.8, lo=1, hi=999, ax=1., ay=1.):
    f = np.fft.fftfreq(N) * N; fx, fy = np.meshgrid(f, f); k = np.sqrt((fx * ax) ** 2 + (fy * ay) ** 2); k[0, 0] = 1; a = np.where((k >= lo) & (k <= hi), k ** -b, 0); r = np.real(np.fft.ifft2(np.fft.fft2(rs.normal(size=(N, N))) * a)); r -= r.mean(); r /= r.std(); return r
def u(a, s=.18, m=.5): return np.clip(m + a * s, 0, 1)
def vor(n, seed=0, jit=1, asp=1):
    r = np.random.RandomState(seed); p = r.rand(n, 2); p[:, 1] = p[:, 1]; t = cKDTree(p, boxsize=1); d, i = t.query(np.stack([x.ravel(), y.ravel()], 1), k=2); return (d[:, 0].reshape(N, N) * np.sqrt(n), d[:, 1].reshape(N, N) * np.sqrt(n), r.rand(n)[i[:, 0]].reshape(N, N))
def P(h, g, b, a=None): return np.stack([np.clip(h, 0, 1), np.clip(g, 0, 1), np.clip(b, 0, 1) if not np.isscalar(b) else np.full((N, N), float(b)), np.ones((N, N)) if a is None else a], -1)
def S(a, lo, hi): t = np.clip((a - lo) / (hi - lo), 0, 1); return t * t * (3 - 2 * t)
L = []
d1, d2, i = vor(900, 1); por = S(d2 - d1, 0, .35); L.append(P(u(nz(1.6, 3), .1) * .5 + por * .35, u(nz(1.7, 2), .09, .5) * (.9 + .1 * por), .32 + .1 * nz(1.5, 4)))  # 0 pele
t = .5 + .25 * np.sin(x * 2 * np.pi * 42) * np.sign(np.sin(y * 2 * np.pi * 21)) + .25 * np.sin(y * 2 * np.pi * 42) * np.sign(np.cos(x * 2 * np.pi * 21)); L.append(P(t * .6 + u(nz(2, 2), .1) * .4, u(nz(1.9, 2), .12, .48) + (t - .5) * .22, .06))  # 1 pano
d1, d2, i = vor(420, 2); c = S(d2 - d1, .02, .3); L.append(P(c * .6 + u(nz(1.7, 3), .1) * .3, u(nz(1.8, 2), .14, .46) * (.75 + .3 * c), .28 + .2 * c))  # 2 couro
r = nz(1.2, 6, 999, .08, 1.); ris = np.clip(np.abs(nz(1.1, 20, 999, .05, 1.)) - 2.1, 0, 1); am = S(nz(1.9, 2), .6, 1.8); L.append(P(u(r, .07) - ris * .3 - am * .18, u(r, .05, .54) - am * .22 + ris * .2, .85 - am * .55 + r * .05))  # 3 metal
r = nz(1.1, 5, 999, .1, 1.); r2 = nz(1.3, 3, 60, .22, 1.); L.append(P(u(r, .13) * .6 + u(r2, .16) * .4, u(r, .12, .48) + r2 * .06, .1))  # 4 pelo
d1, d2, i = vor(38, 5); q = S(d2 - d1, 0, .16); f = nz(1.5, 2); L.append(P(q * .3 + u(f, .15) * .6 + i * .15, u(f, .13, .5) * (.72 + .3 * q) + (i - .5) * .1, .1 + .1 * u(f)))  # 5 pedra
v = x * 5; tb = np.floor(v); fr = v - tb; ju = S(np.minimum(fr, 1 - fr), .0, .045); of = np.array([.1, .7, .35, .9, .5])[tb.astype(int) % 5]; ve = np.sin((fr * 5 + nz(1.9, 1, 40, .12, 1.) * .9 + of * 9) * 6.28); L.append(P(ju * .55 + ve * .06 + u(nz(1.2, 8, 999, .06, 1), .05) * .35, (.5 + ve * .07 + nz(1.2, 8, 999, .06, 1) * .05 + (of - .5) * .18) * (.45 + .55 * ju), .12))  # 6 madeira (tábuas ao longo de v)
d1, d2, i = vor(60, 7); tr = S(np.abs(d2 - d1), 0, .06); L.append(P(u(nz(1.6, 3), .1) * .7 + tr * .3, u(nz(1.7, 2), .11, .52) * (.7 + .3 * tr), .25))  # 7 osso
v = np.zeros((N, N)); k = 16
for ox, oy in ((0, 0), (.5, .5)): a = (x * k + ox) % 1 - .5; b = (y * k + oy) % 1 - .5; R = np.hypot(a, b); v = np.maximum(v, S(.14 - np.abs(R - .36), 0, .12))
L.append(P(v, .28 + v * .4, v * .9))  # 8 malha de ferro
L.append(P(u(nz(2.1, 2), .16), u(nz(2.0, 2), .13, .5), .8))  # 9 limo
d1, d2, i = vor(26, 9); L.append(P(i * .5 + .25 + S(d2 - d1, 0, .05) * .2, .42 + i * .25 + (1 - S(d2 - d1, 0, .05)) * .3, .95))  # 10 cristal
d1, d2, i = vor(140, 10); L.append(P(1 - d1 * .5, .5 + (i - .5) * .1 - d1 * .06 + nz(1.8, 2) * .03, .9))  # 11 ouro martelado
im = Image.new('L', (N * 3, N * 3), 40); dr = ImageDraw.Draw(im)
for _ in range(5200):
    px, py = rs.rand(2) * N; an = rs.normal() * .9 - 1.57; Lh = 8 + rs.rand() * 16; c = int(60 + rs.rand() * 180)
    for ax in (0, 1, 2):
        for ay in (0, 1, 2): dr.line((px + ax * N, py + ay * N, px + ax * N + np.cos(an) * Lh, py + ay * N + np.sin(an) * Lh), fill=c, width=1 + (rs.rand() < .4))
gr = np.asarray(im.crop((N, N, 2 * N, 2 * N)), float) / 255; L.append(P(gr, .22 + gr * .5 + nz(2, 2) * .05, .05))  # 12 capim
d1, d2, i = vor(260, 13); pe = S(.42 - d1, 0, .25) * (i > .72); f = nz(1.6, 2); L.append(P(u(f, .13) * .7 + pe * .4, u(f, .13, .46) + pe * (.1 + (i - .85)), .06 + pe * .1))  # 13 terra
def folhas(n, tam, seed, forma=0):
    r = np.random.RandomState(seed); K = 4; W = N * K; A = Image.new('L', (W, W), 0); T = Image.new('L', (W, W), 90); H = Image.new('L', (W, W), 60); da, dt, dh = ImageDraw.Draw(A), ImageDraw.Draw(T), ImageDraw.Draw(H)
    for j in range(n):
        cx, cy = .08 + .84 * r.rand(2); an = np.arctan2(cy - .5, cx - .5); g = an + r.normal() * .8; L_ = tam * (.7 + .6 * r.rand()); w = L_ * (.3 if forma == 0 else .1); c, s = np.cos(g), np.sin(g); pts = [(-.5, 0), (-.25, .7), (.1, 1), (.35, .55), (.55, 0), (.35, -.55), (.1, -1), (-.25, -.7)]; q = [((cx + (a * c * L_ - b * s * w)) * W, (cy + (a * s * L_ + b * c * w)) * W) for a, b in pts]; t = int(95 + 150 * r.rand() * (.4 + j / n * .6)); da.polygon(q, fill=255); dt.polygon(q, fill=t); dh.polygon(q, fill=int(80 + 170 * j / n)); dt.line((q[0], q[4]), fill=int(t * .7), width=K)
    f = lambda i: np.asarray(i.resize((N, N), Image.LANCZOS), float) / 255
    return P(f(H), f(T), .22, f(A))
L.append(folhas(120, .15, 14))  # 14 folhas
bl = np.zeros((N, N)); ton = np.zeros((N, N)); ro = 6
for r_ in range(ro):
    ed = np.cumsum(np.r_[0, .7 + .6 * rs.rand(4)]); ed = ed / ed[-1]; of = rs.rand(); xx = (x + of) % 1; ro_ = (y * ro).astype(int) == r_; fy = y * ro - r_; ix = np.searchsorted(ed, xx.ravel(), 'right').reshape(N, N) - 1; ix = np.clip(ix, 0, 3); a, b = ed[ix], ed[ix + 1]; dx = np.minimum(xx - a, b - xx) * ro; m = S(np.minimum(dx, np.minimum(fy, 1 - fy)) + nz(1.7, 6) * .008, .02, .13); bl = np.where(ro_, m, bl); ton = np.where(ro_, rs.rand(4)[ix], ton)
f = nz(1.5, 3); L.append(P(bl * .65 + u(f, .1) * .35 * bl, (.4 + ton * .22 + f * .05) * (.35 + .65 * bl), .1 * bl))  # 15 alvenaria
on = np.sin((y * 9 + nz(2.2, 1, 12) * .35) * 6.28); L.append(P(.5 + on * .2 + nz(1., 12) * .04, .5 + on * .05 + nz(1., 20) * .035, .08))  # 16 areia
L.append(P(u(nz(2.1, 2), .13) + nz(.8, 30) * .02, .55 + nz(2, 2) * .025 + nz(.6, 40) * .015, .35 + .5 * (np.abs(nz(.4, 40)) > 2.4)))  # 17 neve
f = nz(1.7, 2); ra = S(np.abs(nz(2., 2, 30)), 0, .07); L.append(P(u(f, .12) * .6 + ra * .3, (u(f, .1, .52) + nz(2.1, 1, 5) * .04) * (.7 + .3 * ra), .06))  # 18 reboco
h = np.zeros((N, N)); g = np.zeros((N, N)); lin, col = 8, 7
for r_ in range(lin + 1):
    for c_ in range(col + 1): fx = (x * col + (.5 if r_ % 2 else 0) - c_); fy = y * lin - r_; vv = np.where(fy < 0, fy + 0, fy); m = (fx >= 0) & (fx < 1) & (fy >= -.0) & (fy < 1); jj = np.random.RandomState((r_ % lin) * 31 + c_ % col).rand(3); bo = S(np.minimum(fx, 1 - fx), 0, .07) * S(1 - fy - .06 * jj[0], 0, .08); h = np.where(m, (.35 + .5 * fy) * bo, h); g = np.where(m, (.42 + .22 * jj[1]) * (.4 + .6 * bo), g)
L.append(P(h + nz(1.2, 6, 999, .2, 1) * .02, g + nz(1.4, 6, 999, .2, 1) * .04, .1))  # 19 telhas de madeira
K = 4; W = N * K; A = Image.new('L', (W, W), 0); T = Image.new('L', (W, W), 90); da, dt = ImageDraw.Draw(A), ImageDraw.Draw(T); r = np.random.RandomState(20)
for bx in np.linspace(.04, .96, 9):
    for j in range(46): t = j / 45; by = .98 - t * .95; w = .085 * (1 - t * .55); 
    for j in range(60):
        t = j / 59; by = 1 - t * .97; 
        for sg in (-1, 1): p0 = (bx * W, by * W); p1 = ((bx + sg * (.03 + .055 * r.rand())) * W, (by - .035 - .04 * r.rand()) * W); da.line((p0, p1), fill=255, width=9); dt.line((p0, p1), fill=int(80 + 150 * r.rand()), width=9)
    da.line(((bx * W, W), (bx * W, .02 * W)), fill=255, width=12); dt.line(((bx * W, W), (bx * W, .02 * W)), fill=60, width=12)
f = lambda i: np.asarray(i.resize((N, N), Image.LANCZOS), float) / 255; L.append(P(f(T), f(T), .12, f(A)))  # 20 pinheiro
A = Image.new('L', (W, W), 0); T = Image.new('L', (W, W), 90); da, dt = ImageDraw.Draw(A), ImageDraw.Draw(T)
for j in range(26):
    t = j / 25; yy = 1 - t
    for sg in (-1, 1): q = [(.5 * W, (yy + .02) * W), ((.5 + sg * .47) * W, (yy - .1 + .02) * W), ((.5 + sg * .49) * W, (yy - .12) * W), (.5 * W, (yy - .025) * W)]; da.polygon(q, fill=255); dt.polygon(q, fill=int(100 + 110 * r.rand()))
da.rectangle((.47 * W, 0, .53 * W, W), fill=255); dt.rectangle((.47 * W, 0, .53 * W, W), fill=150); L.append(P(f(T), f(T), .3, f(A)))  # 21 palma
v = x * 3; w = y * 3; e = np.minimum(np.minimum(v % 1, 1 - v % 1), np.minimum(w % 1, 1 - w % 1)); m = S(e, .01, .05); tn = np.random.RandomState(4).rand(3, 3)[(w.astype(int)) % 3, (v.astype(int)) % 3]; f1 = nz(1.7, 2); tri = S(np.abs(nz(2., 2, 24)), 0, .05); L.append(P(m * .6 + tri * .15 + u(f1, .06) * .2, (.42 + tn * .18 + f1 * .04) * (.4 + .6 * m) * (.75 + .25 * tri), .3 * m))  # 22 piso
r = nz(1.4, 4, 999, .16, 1.); c = S(np.abs(nz(1.7, 4, 60, .2, 1.)), 0, .6); L.append(P(c * .6 + u(r, .1) * .4, (.32 + c * .3) + r * .05, .05))  # 23 casca de árvore
assert len(L) == 24, len(L); M = np.zeros((4 * N, 6 * N, 4), np.uint8)
for i, t in enumerate(L): t = (np.clip(t, 0, 1) * 255).astype(np.uint8); t[t[..., 3] < 8, :3] = 90 if i in (14, 20, 21) else t[t[..., 3] < 8, :3]; M[(i // 6) * N:(i // 6 + 1) * N, (i % 6) * N:(i % 6 + 1) * N] = t
im = Image.fromarray(M); import os; SAI = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'texturas.webp'); im.save(SAI, quality=80, method=6, exact=True); im.convert('RGB').save('/tmp/tex.png'); import os; print(os.path.getsize(SAI))
