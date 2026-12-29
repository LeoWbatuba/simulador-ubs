# A receita escrita: a fita do dia, com o céu de meia-noite a meia-noite, os remédios que caem nela, o timbre da folha e os sons da caneta e do carimbo.
# Grava em arte/receita/ e arte/sons/. O lugar de cada hora é lido por scripts/fita.gd: a fita inteira são 24 horas.
import os
import numpy as np
from PIL import Image, ImageDraw
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte'); D = os.path.join(A, 'receita'); os.makedirs(D, exist_ok=True)
INK = (42, 36, 56, 255)
def h(c, a=255): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
L, H = 276, 44
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
CEU = [(0, '1d1b3a'), (4.5, '2b2852'), (5.6, '6a4a7d'), (6.4, 'd98a7f'), (7.4, 'f6d29a'), (9, 'a9dcea'), (12.5, '86cbec'), (15.5, 'a9dcea'), (17.2, 'f6d29a'), (18, 'e08a66'), (18.9, '7d4a78'), (20, '2f2b57'), (24, '1d1b3a')]
def ceu(): # poucas cores por faixa, com pontilhado na passagem
    horas = [a for a, _ in CEU]; cores = np.array([h(c)[:3] for _, c in CEU], float); im = np.zeros((H, L, 4), np.uint8); im[..., 3] = 255
    for y in range(H):
        for x in range(L):
            q = (x + .5) / L * 24 + (BAYER[y % 4, x % 4] - .5) * .9 + (y - H / 2) * .006; q = np.clip(q, 0, 23.99); q = np.floor(q * 2.2) / 2.2
            im[y, x, :3] = [np.interp(q, horas, cores[:, k]) for k in range(3)]
    return Image.fromarray(im)
def dia():
    im = ceu(); d = ImageDraw.Draw(im); rng = np.random.default_rng(5); px = lambda hora: int(hora / 24 * L)
    for _ in range(34): # estrelas, só no escuro
        q = rng.choice([rng.uniform(0, 4.6), rng.uniform(19.8, 24)]); x, y = px(q), int(rng.integers(2, 24)); d.point((x, y), fill=h('fffdf4' if rng.random() < .4 else '9a94c8'))
    x = px(12.5); d.ellipse((x - 6, 4, x + 6, 16), fill=h('f7dc8b'), outline=h('f5a94e')); d.rectangle((x - 3, 7, x, 9), fill=h('fffdf4')) # o sol, no alto
    for a, b in ((-10, 10), (10, 10), (0, 0), (-8, 2), (8, 2), (-8, 18), (8, 18), (0, 20)): d.point((x + a, b), fill=h('f7dc8b'))
    for q in (1.9, 22.4): # a lua, nas duas pontas
        x = px(q); [im.putpixel((x + a, 9 + b), h('f2ecd6')) for a in range(-5, 6) for b in range(-5, 6) if a * a + b * b < 28 and (a - 3) ** 2 + (b + 2) ** 2 > 24]
    for q, y, w in ((8.6, 9, 14), (10.2, 14, 10), (15, 8, 16), (16.4, 13, 9)): # nuvens
        x = px(q); d.rectangle((x, y, x + w, y + 2), fill=h('fffdf4')); d.rectangle((x + 3, y - 2, x + w - 4, y), fill=h('fffdf4')); d.line((x + 1, y + 3, x + w - 1, y + 3), fill=h('dbeef4'))
    x = 0; k = 0
    while x < L: # o bairro: casas baixas, com luz acesa quando é noite
        w = int(rng.integers(11, 19)); alt = int(rng.integers(7, 12)); q = (x + w / 2) / L * 24; noite = q < 5.8 or q > 18.6; base = H
        parede, telha = (h('3a3560'), h('2a2648')) if noite else (h(['e8c9a0', 'cfe0d8', 'f0d9c0', 'd8c9e0'][k % 4]), h(['b5614a', '9c4f3f', 'a8583f'][k % 3]))
        d.rectangle((x, base - alt, x + w - 1, base), fill=parede); d.polygon([(x - 1, base - alt), (x + w // 2, base - alt - 5), (x + w, base - alt)], fill=telha)
        for jx in range(x + 3, x + w - 3, 5):
            acesa = noite and rng.random() < (.75 if 18.6 < q < 22.5 else .18); d.rectangle((jx, base - alt + 3, jx + 1, base - alt + 5), fill=h('f7dc8b') if acesa else h('241f3f') if noite else h('6d8fa3'))
        x += w
        if rng.random() < .6 and x < L - 6: # uma árvore
            c = h('24304a') if noite else h('4f9d6a'); d.ellipse((x - 1, base - 10, x + 6, base - 3), fill=c); d.rectangle((x + 2, base - 4, x + 3, base), fill=h('2a2438') if noite else h('8a5a3a')); x += 7
        k += 1
    im.save(D + '/dia.png')
def peca(nome, w, h_, *partes): # um desenho pequeno, com contorno
    im = Image.new('RGBA', (w + 2, h_ + 2)); d = ImageDraw.Draw(im)
    for tipo, cor, *n in partes:
        n = [v + 1 for v in n]
        dict(r=d.rectangle, e=d.ellipse, l=d.line, p=d.polygon)[tipo](n, fill=h(cor)) if tipo != 'x' else [im.putpixel((n[i], n[i + 1]), h(cor)) for i in range(0, len(n), 2)]
    o = im.copy(); a = im.load(); q = o.load(); W, Q = im.size
    for y in range(Q):
        for x in range(W):
            if a[x, y][3] == 0 and any(0 <= x + i < W and 0 <= y + j < Q and a[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): q[x, y] = INK
    o.save(f'{D}/{nome}.png')
def pecas():
    peca('comprimido', 9, 9, ('e', 'fffdf4', 0, 0, 8, 8), ('l', 'c3ccd6', 4, 1, 4, 7), ('l', 'c3ccd6', 2, 8, 6, 8), ('x', 'c3ccd6', 8, 5, 8, 4, 7, 6))
    peca('capsula', 7, 12, ('e', 'd9584f', 0, 0, 6, 6), ('r', 'd9584f', 0, 3, 6, 6), ('r', 'fffdf4', 0, 6, 6, 8), ('e', 'fffdf4', 0, 5, 6, 11), ('r', 'd9584f', 0, 3, 6, 5), ('l', 'f0a5a0', 1, 2, 1, 5), ('l', 'c3ccd6', 5, 7, 5, 9))
    peca('gota', 8, 11, ('p', '5b8fd0', 4, 0, 7, 6, 4, 10, 0, 6), ('e', '5b8fd0', 0, 3, 7, 10), ('l', 'c3dcf6', 2, 5, 2, 7))
    peca('jato', 13, 13, ('r', 'dfe6ea', 1, 0, 4, 3), ('l', '98a3b3', 4, 0, 4, 3), ('r', '8fcbbd', 0, 4, 5, 12), ('r', '8fcbbd', 5, 9, 9, 12), ('r', '4f9d92', 0, 11, 9, 12), ('l', 'dff3ee', 1, 5, 1, 10), ('x', '5b8fd0', 12, 9, 12, 12, 13, 11))
    peca('copo', 9, 11, ('p', 'e9f3f7', 0, 0, 8, 0, 7, 10, 1, 10), ('p', 'c98a2b', 1, 4, 7, 4, 7, 10, 1, 10), ('l', 'fffdf4', 2, 1, 2, 8))
    peca('envelope', 10, 11, ('r', 'dfe6ea', 0, 0, 9, 10), ('r', '5b8fd0', 0, 3, 9, 6), ('l', 'fffdf4', 0, 1, 9, 1), ('l', '98a3b3', 0, 9, 9, 9))
    peca('injecao', 5, 13, ('r', 'dfe6ea', 1, 0, 3, 1), ('r', 'fffdf4', 0, 2, 4, 9), ('r', 'f0a5a0', 0, 5, 4, 9), ('l', '98a3b3', 2, 10, 2, 12))
    peca('aplicador', 5, 13, ('r', 'fffdf4', 0, 0, 4, 8), ('r', 'dfe6ea', 1, 9, 3, 12), ('l', '98a3b3', 4, 1, 4, 8))
    # o timbre da folha: a UBS, com o coração na fachada
    peca('timbre', 26, 22, ('p', 'b5614a', 0, 9, 13, 0, 25, 9), ('r', 'fffdf4', 2, 9, 23, 21), ('r', '4f9d92', 10, 14, 15, 21), ('r', '9fd3e8', 4, 13, 7, 16), ('r', '9fd3e8', 18, 13, 21, 16), ('x', 'd9584f', 11, 4, 14, 4, 11, 5, 12, 5, 13, 5, 14, 5, 12, 6, 13, 6))
def carimbo(): # o carimbo da farmácia: gasto, e torto de propósito
    im = Image.new('RGBA', (74, 74)); d = ImageDraw.Draw(im); c = h('3a639f', 210); d.ellipse((3, 3, 70, 70), outline=c, width=3); d.ellipse((10, 10, 63, 63), outline=c, width=1)
    d.line((26, 38, 34, 47), fill=c, width=5); d.line((34, 47, 50, 26), fill=c, width=5); a = np.array(im); rng = np.random.default_rng(3); falha = rng.random((74, 74)) < .16; a[falha, 3] = 0
    Image.fromarray(a).rotate(-9, Image.NEAREST).save(D + '/carimbo.png')
def sons():
    import sons as S
    n = int(S.T * .95); t = np.arange(n) / S.T; rng = np.random.default_rng(11); x = S.filtrar(rng.normal(size=n), 1800, 6000); risco = np.zeros(n) # a caneta: traços curtos, com pausa entre eles
    for a, b, f in ((.02, .17, .8), (.20, .30, 1), (.33, .52, .7), (.55, .62, 1), (.65, .90, .85)): risco += f * np.clip((t - a) / .015, 0, 1) * np.clip((b - t) / .03, 0, 1) * (1 + .5 * np.sin(2 * np.pi * 23 * t + a * 40))
    S.gravar('caneta', x * risco, .16)
    t = np.arange(int(S.T * .3)) / S.T; S.gravar('carimbo', S.tom(t, (92, 1, 26), (184, .5, 40)) * np.minimum(1, t / .003) + .25 * S.filtrar(rng.normal(size=len(t)), 300, 2200) * np.exp(-t * 60) / 2, .45)
if __name__ == '__main__': dia(); pecas(); carimbo(); sons()
