# As pernas da tela de exame, do joelho ao pé, em camadas de 236x236: a pele (cinza-clara, que o jogo tinge), em cinco graus de inchaço, e o que pode haver por cima dela.
# Desenha a perna que fica à esquerda da tela; a outra é o espelho, com a luz do mesmo lado. Os lugares são lidos por scripts/pernas.gd e painel_pernas.gd.
import os
import numpy as np
from PIL import Image, ImageDraw
import torax as TX
from torax import N, CX, X, Y, g, risco, mascara, curva, pintar, contorno, h, CINZAS, INK
A = os.path.join(TX.A, '..', 'pernas')
C = 62 # o meio da perna da esquerda
# altura: (meia largura por fora, por dentro)
FRENTE = {0: (45, 44), 18: (43, 42), 34: (37, 37), 50: (34, 34), 64: (31, 32), 80: (34, 34), 98: (37, 35), 118: (34, 31), 140: (27, 25), 160: (21, 20), 174: (18, 17), 186: (20, 20), 196: (18, 18)}
COSTAS = {0: (45, 44), 18: (42, 42), 34: (37, 38), 50: (34, 35), 64: (33, 34), 80: (37, 37), 96: (39, 38), 114: (36, 35), 136: (27, 26), 158: (20, 19), 174: (16, 16), 186: (19, 19), 200: (18, 18)}
ONDE_COMECA = [999, 158, 112, 58, -40] # inchaço: a altura de onde ele desce
def cresce(n, y): # quanto a perna engorda ali
    if n == 0: return 0
    sobe = np.clip((y - ONDE_COMECA[n]) / 16, 0, 1); return sobe * (4.5 + 4.5 * np.exp(-((y - 180) / 26) ** 2)) * (1 if n > 1 else .8)
def contornos(t, n): fora = [(C - a - cresce(n, y), y) for y, (a, b) in t.items()]; dentro = [(C + b + cresce(n, y), y) for y, (a, b) in t.items()]; return fora, dentro
DEDOS = [(17, 225, 8, 9.5), (5, 228, 5.2, 8), (-5, 227, 5, 7.6), (-14, 224, 4.8, 7), (-22, 219, 4.6, 6.4)]
def elipse(x, y, a, b): return ((X - x) / a) ** 2 + ((Y - y) / b) ** 2
def frente(n):
    f, d = contornos(FRENTE, n); k = cresce(n, 200) * .7; firme = 1 - min(n, 2) * .36 * (n > 0) # inchada, a perna perde os relevos
    m = mascara(curva(f + [(C - 23 - k, 206), (C - 27 - k, 216)]) + curva([(C - 22, 224), (C, 228), (C + 22, 226)]) + curva([(C + 25 + k, 214), (C + 21 + k, 204)] + d[::-1]))
    for x, y, a, b in DEDOS: m |= elipse(C + x, y, a, b) < 1
    luz = 0.66 + 0.10 * g(C - 12, 90, 20, 70) - 0.10 * np.clip((X - C - 6) / 34, 0, 1) - 0.12 * np.clip((C - 26 - X) / 12, 0, 1)
    j = 1 if n < 4 else .35; u = np.hypot((X - C) / 21, (Y - 36) / 19); luz += j * (0.12 * np.clip(1 - u, 0, 1) - 0.13 * np.exp(-((u - 1.05) / .14) ** 2)) # a patela
    luz += (0.13 * g(C + 1, 66, 7, 7) - 0.07 * g(C + 1, 75, 9, 4)) * (1 if n < 3 else .4) # a tuberosidade da tíbia
    luz += firme * (0.10 * risco([(C + 4, 78), (C + 8, 130), (C + 7, 172)], 5) - 0.10 * risco([(C - 3, 78), (C + 1, 130), (C + 1, 172)], 4)) # a crista da canela
    luz -= firme * 0.07 * risco([(C - 20, 84), (C - 18, 118), (C - 9, 158)], 6)
    o = firme if n else 1; luz += o * (0.18 * g(C + 17, 183, 5, 6) + 0.18 * g(C - 17, 188, 5, 6) - 0.12 * g(C + 13, 193, 7, 4) - 0.12 * g(C - 12, 198, 7, 4)) # os dois ossos do tornozelo
    if n: luz += 0.10 * g(C - 10, 180, 9, 20) - 0.12 * risco([(C - 22, 199), (C, 203), (C + 20, 199)], 3); luz += 0.06 * g(C - 8, 214, 14, 8)
    else:
        for x0, x1 in ((3, 15), (-1, 4), (-5, -6), (-9, -14)): luz += 0.07 * risco([(C + x0, 196), (C + x1, 216)], 1.6)
    for i, (x, y, a, b) in enumerate(DEDOS):
        r = elipse(C + x, y, a, b); luz = np.where(r < 1, luz * .4 + .6 * (0.70 - 0.16 * np.clip((X - C - x) / a, 0, 1)), luz); luz -= 0.30 * np.exp(-((np.sqrt(r) - 1) / .12) ** 2) * (Y > y - b * .3)
        luz += 0.26 * (elipse(C + x + (.5 if i else 1), y + b * .38, a * .5, b * .34) < 1) # a unha
    return contorno(pintar(0.62 + (luz - 0.62) * 1.4, CINZAS, m), m), m
def costas(n):
    f, d = contornos(COSTAS, n); firme = 1 - min(n, 2) * .36 * (n > 0); k = cresce(n, 205) * .6
    m = mascara(curva(f + [(C - 19 - k, 212), (C - 17 - k, 224)]) + curva([(C - 12, 231), (C, 233), (C + 12, 231)]) + curva([(C + 17 + k, 224), (C + 19 + k, 212)] + d[::-1]))
    pe = mascara(curva([(C - 16, 214), (C - 30, 219), (C - 33, 226), (C - 24, 231), (C - 10, 230)])); m |= pe
    luz = 0.66 + 0.10 * g(C - 14, 86, 20, 50) - 0.10 * np.clip((X - C - 6) / 34, 0, 1) - 0.12 * np.clip((C - 27 - X) / 12, 0, 1)
    luz -= 0.20 * risco([(C - 26, 47), (C - 8, 51), (C + 10, 51), (C + 27, 46)], 2.2) + 0.08 * g(C, 40, 12, 12) # a dobra atrás do joelho
    luz += 0.07 * risco([(C - 22, 8), (C - 19, 42)], 4) + 0.07 * risco([(C + 21, 8), (C + 19, 42)], 4)
    luz += firme * (0.10 * g(C - 16, 88, 13, 28) + 0.08 * g(C + 15, 92, 13, 30) - 0.13 * risco([(C, 62), (C, 118)], 3)) # as duas cabeças da panturrilha
    luz -= firme * 0.12 * risco([(C - 29, 112), (C - 15, 128), (C, 120), (C + 15, 131), (C + 28, 114)], 3.4)
    luz += firme * 0.13 * risco([(C, 136), (C, 196)], 4); luz -= firme * (0.12 * risco([(C - 9, 146), (C - 8, 194)], 3) + 0.12 * risco([(C + 9, 146), (C + 8, 194)], 3)) # o tendão de Aquiles
    luz += 0.10 * g(C - 4, 214, 11, 10) - 0.12 * risco([(C - 14, 226), (C, 229), (C + 14, 226)], 3); luz = np.where(pe & (X < C - 14), luz - .08, luz)
    return contorno(pintar(0.62 + (luz - 0.62) * 1.4, CINZAS, m), m), m
# ---------- o que há na pele. Cada camada é recortada pela perna daquele grau de inchaço
def cor(m, c, forca): # pontilhada, para não virar mancha lisa
    o = np.zeros((N, N, 4), 'uint8'); o[..., :3] = h(c); f = np.clip(forca, 0, 1) * 5; o[..., 3] = np.clip(np.floor(f + TX.BAYER[Y.astype(int) % 4, X.astype(int) % 4] + .5), 0, 5) / 5 * 190 * m; return o
def soma(a, b): return np.array(Image.alpha_composite(Image.fromarray(a), Image.fromarray(b)))
def onda(y0, k=1): return y0 + 5 * np.sin(X * .17 + k) + 3 * np.sin(X * .41 + 2 * k)
def mancha(m, topo, borda, c='c4382f', forca=.74): # de cima até o pé
    dentro = m & (Y > onda(topo)) & (Y < 212); o = cor(dentro, c, forca + .16 * g(C - 6, topo + 40, 30, 40) - .5 * np.clip((Y - 196) / 16, 0, 1))
    if borda: # nítida e saliente
        r = np.abs(Y - onda(topo)); q = m & (r < 1.6); o[q] = (*h('8d1f26'), 235); q = m & (Y - onda(topo) < -1.5) & (Y - onda(topo) > -3.4); o[q] = (*h('ffb9a4'), 170)
    return o
def difusa(m): d = np.clip((Y - 96) / 40, 0, 1) * np.clip((214 - Y) / 22, 0, 1); return cor(m, 'c4382f', .72 * d)
def escura(m): # a pele de quem tem a veia cansada há anos: de bota, acima do tornozelo
    d = np.clip((Y - onda(132)) / 16, 0, 1) * np.clip((onda(202) - Y) / 9, 0, 1); o = cor(m, '5a2f22', .72 * d + .12 * d * np.sin(X * .9) * np.sin(Y * .7)); s = np.random.default_rng(4)
    for x, y in zip(s.integers(C - 24, C + 24, 26), s.integers(146, 196, 26)): # seca, rachada
        if m[y, x]: o[y, x:x + 3] = (*h('e9d2bd'), 150)
    return o
def linhas(m, ls, c1='3f5a8a', c2='8fa9cf'): # veias saltadas: grossas, com luz em cima e sombra embaixo
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im)
    for l, w in ls:
        p = curva(l, 16)
        for dx, dy, r, c in ((1.2, 1.4, w * .62, (*INK, 90)), (0, 0, w * .56, (*h(c1), 215))): [d.ellipse((x + dx - r, y + dy - r, x + dx + r, y + dy + r), fill=c) for x, y in p]
        for x, y in p[::2]: d.point((round(x - .8), round(y - .8)), fill=(*h(c2), 230))
    o = np.array(im); o[..., 3] = o[..., 3] * m; return o
VEIAS = {'frente': [([(C + 30, 0), (C + 26, 18), (C + 30, 34), (C + 26, 52), (C + 27, 66), (C + 21, 78), (C + 25, 90), (C + 18, 102), (C + 22, 116), (C + 15, 130), (C + 17, 150), (C + 14, 176)], 4), ([(C + 24, 91), (C + 14, 95), (C + 8, 104), (C + 12, 112), (C + 4, 119), (C - 3, 116)], 3), ([(C + 15, 134), (C + 5, 140), (C + 6, 149), (C - 3, 155)], 3), ([(C + 16, 196), (C + 7, 204), (C - 4, 203), (C - 13, 210)], 2)],
    'costas': [([(C - 5, 54), (C + 2, 64), (C - 4, 75), (C + 4, 86), (C - 1, 98), (C + 6, 110), (C + 1, 124), (C + 7, 138), (C + 5, 152), (C + 8, 170)], 4), ([(C + 4, 87), (C + 13, 91), (C + 15, 100), (C + 23, 104), (C + 22, 114)], 4), ([(C - 4, 75), (C - 13, 80), (C - 13, 90), (C - 21, 96), (C - 20, 106)], 3), ([(C + 1, 124), (C - 8, 131), (C - 7, 142), (C - 13, 150)], 3)]}
def varizes(m, vista): return linhas(m, VEIAS[vista])
def bolhas(m):
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im)
    for x, y, r in ((-14, 122, 4), (-4, 131, 5), (9, 118, 3), (-18, 146, 5), (4, 150, 4), (14, 139, 3), (-6, 166, 4)): x += C; d.ellipse((x - r, y - r, x + r, y + r), fill=(*h('f0c58e'), 235), outline=(*h('8d1f26'), 255)); d.ellipse((x - r + 1, y - r + 1, x - 1, y - 1), fill=(*h('fff1d2'), 235))
    o = np.array(im); o[..., 3] = o[..., 3] * m; return o
def descama(m):
    o = np.zeros((N, N, 4), 'uint8'); s = np.random.default_rng(9)
    for x, y in zip(s.integers(C - 28, C + 28, 90), s.integers(118, 206, 90)):
        if m[y, x]: o[y, x:x + int(s.integers(2, 5))] = (*h('fff4e6'), 220); o[y + 1, x + 1:x + 3] = (*h('b98a78'), 140)
    o[..., 3] = o[..., 3] * m; return o
def pelos(m):
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im); s = np.random.default_rng(2)
    for x, y in zip(s.integers(C - 34, C + 32, 120), s.integers(70, 176, 120)): d.line([(x, y), (x + (1 if x > C else -1), y + 4)], fill=(*INK, 80))
    o = np.array(im); o[..., 3] = o[..., 3] * m; return o
def torcao(m): # o lado de fora do tornozelo, depois da entorse
    return soma(cor(m, '6a4a8a', .8 * g(C - 20, 200, 11, 9)), cor(m, 'fff4e6', .5 * g(C - 20, 187, 6, 6)))
CAMADAS = ['vermelha', 'vermelha_alta', 'difusa', 'rosada', 'escura', 'varizes', 'bolhas', 'descama', 'pelos', 'torcao'] # as colunas da folha; as linhas são os graus de inchaço
def camada(q, m, v):
    return {'vermelha': lambda: mancha(m, 112, True), 'vermelha_alta': lambda: mancha(m, 62, True), 'difusa': lambda: difusa(m), 'rosada': lambda: mancha(m, 116, False, 'e07a72', .42), 'escura': lambda: escura(m), 'varizes': lambda: varizes(m, v),
        'bolhas': lambda: bolhas(m), 'descama': lambda: descama(m), 'pelos': lambda: pelos(m), 'torcao': lambda: torcao(m)}[q]()
def pano(): # o avental levantado até acima do joelho
    y0 = 10 + 2 * np.sin(X * .11); m = (Y < y0) & (X > 6) & (X < N - 6); luz = 0.62 + 0.10 * np.sin(X * .22 + 1.2 * np.sin(Y / 5)) - 0.16 * np.exp(-((Y - y0 + 3) / 1.8) ** 2); return contorno(pintar(luz, TX.PANO, m), m)
def dedos(): # o quarto e o quinto dedo afastados, com o que se vê entre eles
    n = 96; im = Image.new('RGBA', (n, n)); d = ImageDraw.Draw(im); s, l, e, u = (*h('d6d0d7'), 255), (*h('f1eef1'), 255), (*h('a49cab'), 255), (*h('ffffff'), 255); i = (*INK, 255)
    def dedo(x0, y0, x1, y1, w):
        for k, c in ((w / 2 + 1.5, i), (w / 2, s)): d.line([(x0, y0), (x1, y1)], fill=c, width=round(2 * k)); d.ellipse((x1 - k, y1 - k, x1 + k, y1 + k), fill=c)
        d.line([(x0 + w * .3, y0), (x1 + w * .3, y1 + 2)], fill=e, width=4); d.line([(x0 - w * .3, y0), (x1 - w * .3, y1 + 2)], fill=l, width=4); d.ellipse((x1 - w * .28, y1 - w * .42, x1 + w * .28, y1 + w * .22), fill=u, outline=e)
        for q in (.38, .46): x, y = x1 + (x0 - x1) * q, y1 + (y0 - y1) * q; d.line([(x - w * .28, y), (x + w * .28, y + 1)], fill=e, width=1)
    dedo(-6, 96, -8, 16, 30); dedo(22, 96, 28, 20, 28); dedo(76, 104, 84, 38, 24)
    d.polygon([(16, 96), (26, 74), (40, 69), (50, 68), (60, 71), (72, 80), (90, 96)], fill=s); d.line(curva([(37, 58), (41, 68), (50, 72), (60, 70), (67, 62)]), fill=i, width=2); d.line(curva([(39, 74), (50, 78), (62, 75)]), fill=e, width=2); return im
def folha_dos_dedos():
    n = 96; dedos().save(f'{A}/dedos.png'); t = Image.new('RGBA', (n, n)); d = ImageDraw.Draw(t) # úmida, branca e rachada
    d.ellipse((39, 66, 64, 84), fill=(*h('fbf3e6'), 235)); d.ellipse((43, 69, 60, 81), fill=(*h('e88a80'), 240)); d.line([(44, 72), (49, 75), (48, 78), (55, 80)], fill=(*h('8d1f26'), 255), width=2); d.line([(50, 74), (58, 72)], fill=(*h('8d1f26'), 255), width=1); t.save(f'{A}/dedos_por_cima.png')
if __name__ == '__main__':
    os.makedirs(A, exist_ok=True); Image.fromarray(pano()).save(f'{A}/pano.png'); folha_dos_dedos(); mei = N // 2
    for v, desenha in (('frente', frente), ('costas', costas)):
        base = Image.new('RGBA', (mei * 2, N * 5)); cima = Image.new('RGBA', (mei * len(CAMADAS), N * 5))
        for n in range(5):
            o, m = desenha(n); im = Image.fromarray(o); base.paste(im.crop((0, 0, mei, N)), (0, n * N)); base.paste(im.crop((0, 0, mei, N)).transpose(Image.FLIP_LEFT_RIGHT), (mei, n * N))
            for k, q in enumerate(CAMADAS): cima.paste(Image.fromarray(camada(q, m, v)).crop((0, 0, mei, N)), (k * mei, n * N))
        base.save(f'{A}/{v}.png'); cima.save(f'{A}/{v}_pele.png')
