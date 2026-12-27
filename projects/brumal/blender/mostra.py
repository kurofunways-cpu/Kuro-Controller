# folha de conferência: desenha os modelos com luz simples, sem placa de vídeo
import sys, json, time, numpy as np
import os
from escultor import *; import familias, importlib
D = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'bichos.json')))
def raster(m, W=300, H=300, yaw=.6, pit=.12):
    P, N, C, F = m['p'], m['n'], m['c'], m['f']; cy, sy = np.cos(yaw), np.sin(yaw); R = np.array([[cy, 0, -sy], [0, 1, 0], [sy, 0, cy]]); cp, sp = np.cos(pit), np.sin(pit); R = np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]]) @ R; q = (P - (P.max(0) + P.min(0)) / 2) @ R.T; n = N @ R.T; e = np.abs(q[:, :2]).max() * 1.08; X = (q[:, 0] / e * .5 + .5) * W; Y = (.5 - q[:, 1] / e * .5) * H; Z = q[:, 2]
    L = np.array([-.5, .7, .55]); L = L / np.linalg.norm(L); L2 = np.array([.8, .3, -.6]); L2 /= np.linalg.norm(L2); l = np.clip(n @ L, 0, 1)[:, None] * np.array([1.9, 1.7, 1.45]) + np.clip(n @ L2, 0, 1)[:, None] * np.array([.8, .5, .3]) * 1.3 + (.5 + .5 * n[:, 1:2]) * np.array([.3, .36, .42]); lz = (m['m'] == LUZ)[:, None]; c = np.where(lz, C * 1.5, C * l); img = np.ones((H, W, 3)) * np.array([.16, .19, .2]); zb = np.full((H, W), -1e9)
    for a, b, d in F:
        x0, x1 = int(max(0, min(X[a], X[b], X[d]))), int(min(W - 1, max(X[a], X[b], X[d]) + 1)); y0, y1 = int(max(0, min(Y[a], Y[b], Y[d]))), int(min(H - 1, max(Y[a], Y[b], Y[d]) + 1))
        if x1 < x0 or y1 < y0: continue
        ar = (X[b] - X[a]) * (Y[d] - Y[a]) - (X[d] - X[a]) * (Y[b] - Y[a])
        if abs(ar) < 1e-6: continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5); w1 = ((xs - X[a]) * (Y[d] - Y[a]) - (X[d] - X[a]) * (ys - Y[a])) / ar; w2 = ((X[b] - X[a]) * (ys - Y[a]) - (xs - X[a]) * (Y[b] - Y[a])) / ar; w0 = 1 - w1 - w2; k = (w0 >= -.001) & (w1 >= -.001) & (w2 >= -.001); z = w0 * Z[a] + w1 * Z[b] + w2 * Z[d]; sub = zb[y0:y1 + 1, x0:x1 + 1]; k &= z > sub
        if not k.any(): continue
        sub[k] = z[k]; img[y0:y1 + 1, x0:x1 + 1][k] = (w0[..., None] * c[a] + w1[..., None] * c[b] + w2[..., None] * c[d])[k]
    img = img * 1.25; img = (img * (2.51 * img + .03)) / (img * (2.43 * img + .59) + .14); return (np.clip(img, 0, 1) ** (1 / 2.2) * 255).astype(np.uint8)
def folha(ids, out, cols=6, W=260):
    from PIL import Image, ImageDraw; S = Image.new('RGB', (cols * W, -(-len(ids) // cols) * W)); dr = ImageDraw.Draw(S)
    for i, id in enumerate(ids):
        t = time.time(); s = Bicho(D[id], id); getattr(familias, D[id]['f'])(s); 
        if id in getattr(familias, 'UNICO', {}): familias.UNICO[id](s)
        m = s.pronto(); S.paste(Image.fromarray(raster(m, W, W)), ((i % cols) * W, (i // cols) * W)); dr.text(((i % cols) * W + 4, (i // cols) * W + 3), f"{D[id]['n']} v{len(m['p'])} t{len(m['f'])} {time.time() - t:.1f}s", fill=(255, 255, 255))
    S.save(out)
if __name__ == '__main__': ids = sys.argv[1].split(','); ids = [k for k in D if D[k]['f'] == ids[0][1:]] if ids[0][0] == '@' else ids; folha(ids, sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 6)
