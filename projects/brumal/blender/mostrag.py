import sys, json, time, traceback; import os
from gente import *; from mostra import raster; from PIL import Image, ImageDraw
D = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'gente.json')))
LOOK = dict(pele='#c98f68', camisa='#5b7f86', manga='#cbbd9d', calca='#3d4a4e', bota='#4a3526', cinto='#7a5230', cabelo='#2b2522', penteado='curto', cachecol='#ffb43c', capa='#a83a30', bracal='#7a5230', lanterna=1, _heroi=1)
TRAPOS = dict(pele='#c98f68', camisa='#c98f68', calca='#c98f68', saia='#94835f', bota='#c98f68', cinto='#5e4c36', cabelo='#2b2522', penteado='curto', _heroi=1)
def mont(id):
    if id == 'trapos': return gente(TRAPOS, id), 'Trapos'
    if id == 'base': return gente(LOOK, id), 'Base'
    for g in ('inimigos', 'npcs'):
        if id in D[g]: return gente(D[g][id]['L'], id), D[g][id]['n']
    if id in D['armaduras']: return gente({**LOOK, **D['armaduras'][id]['L']}, id), D['armaduras'][id]['n']
    return acessorio(D['acess'][id]['L'], id), D['acess'][id]['n']
def esconde(m, grupos): 
    m = dict(m); m['f'] = m['f'][~np.isin(m['g'], grupos)]; return m
if __name__ == '__main__':
    a = sys.argv[1]; ids = list(D[a[1:]].keys()) if a[0] == '@' else a.split(','); 
    if len(sys.argv) > 4: i, n = map(int, sys.argv[4].split('/')); ids = ids[i * n:(i + 1) * n]
    cols = int(sys.argv[3]) if len(sys.argv) > 3 else 6; W = 230; S = Image.new('RGB', (cols * W, -(-len(ids) // cols) * W)); dr = ImageDraw.Draw(S)
    for i, id in enumerate(ids):
        t = time.time()
        try: m, n = mont(id)
        except Exception: print(id); traceback.print_exc(limit=-3); continue
        if m is None: print(id, 'vazio'); continue
        mm = esconde(m, [CABELO]) if (m['g'] == CHAPEU).any() and (m['g'] == CABELO).any() else m
        S.paste(Image.fromarray(raster(mm, W, W, .5)), ((i % cols) * W, (i // cols) * W)); dr.text(((i % cols) * W + 4, (i // cols) * W + 3), f"{n} v{len(m['p'])} t{len(m['f'])} {time.time() - t:.1f}s", fill=(255, 255, 255))
    S.save(sys.argv[2])
