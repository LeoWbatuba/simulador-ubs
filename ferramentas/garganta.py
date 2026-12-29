# A boca aberta da tela de exame, em camadas de 236x236, e as vistas de perto: por dentro da bochecha e o nariz. A pele é cinza-clara, e o jogo a tinge; o que é de dentro da boca já vem colorido.
# O rosto vem em cinco aberturas da boca (ABRE), e os dentes acompanham o lábio; a língua desce com o abaixador; o palato sobe com o "aaah". Quem lê os lugares é scripts/painel_garganta.gd.
import os
import numpy as np
from PIL import Image
import torax as TX
from torax import N, CX, X, Y, g, risco, mascara, curva, espelha, E, pintar, contorno, h, CINZAS, INK
A = os.path.join(TX.A, '..', 'garganta')
T = lambda s: [h(c) for c in s.split()]
ROSA = T('6b2338 8f3148 b2475a cc6470 df8488 eda6a2'); FUNDO = T('6b2338 8a3248 a54459 bd596c d07584'); LINGUA = T('8a3a4c a84e5c c26672 d68289 e59e9f f0bab6'); DENTE = T('9c93a0 c4bcc0 e2dbd8 f4efe8 fffdf6'); PUS = T('b8a878 d8cc9c efe7c4 fffbe6')
ABRE = (1, .75, .5, .28, .05); FECHA = 132 # quanto a boca está aberta, e onde os lábios se encontram
BORDA_S = [(34, 128), (46, 92), (68, 62), (94, 47), (118, 50), (142, 47), (168, 62), (190, 92), (202, 128)]; BORDA_I = [(34, 128), (48, 162), (74, 192), (100, 206), (118, 208), (136, 206), (162, 192), (188, 162), (202, 128)]
def labios(f): k = lambda x: CX + (x - CX) * (.80 + .20 * f); return curva([(k(x), FECHA - (FECHA - y) * f ** .7) for x, y in BORDA_S]), curva([(k(x), FECHA + (y - FECHA) * f) for x, y in BORDA_I]) # a borda de dentro de cada lábio
def buraco(f=1): c, b = labios(f); return mascara(c + b[::-1])
def lonjura(m, passos): # quantos pontos até a borda da máscara, para fora
    d = np.where(m, 0, 99).astype(float); a = m.copy()
    for i in range(1, passos + 1):
        b = a.copy(); b[1:] |= a[:-1]; b[:-1] |= a[1:]; b[:, 1:] |= a[:, :-1]; b[:, :-1] |= a[:, 1:]; d[b & ~a] = i; a = b
    return d
def rosto(f):
    b = buraco(f); d = lonjura(b, 16); luz = 0.70 - 0.0011 * np.abs(X - CX) - 0.08 * np.clip((Y - 150) / 90, 0, 1) - 0.10 * np.clip((X - CX) / 118, 0, 1)
    luz -= E(lambda s: 0.16 * risco([(CX + s * 34, 6), (CX + s * 74, 44), (CX + s * 100, 92)], 6)) # o sulco do nariz à boca, esticado
    luz -= 0.12 * risco([(CX - 5, 12), (CX - 6, 34)], 3) + 0.12 * risco([(CX + 5, 12), (CX + 6, 34)], 3) + 0.20 * g(CX, 222 - 14 * (1 - f), 40, 5) + 0.55 * E(lambda s: g(CX + s * 13, 1, 8, 4)) # o filtro, o queixo e as narinas, no alto
    luz -= 0.18 * np.exp(-((d - 15) / 2.2) ** 2); fora = ~b; pele = contorno(pintar(0.62 + (luz - 0.62) * 1.3, CINZAS, fora), fora); lim = 13 - 3 * np.abs(X - CX) / 90; labio = fora & (d <= lim)
    l = 0.62 + 0.20 * np.cos((d - 5) / 13 * 3.1) - 0.10 * np.clip((X - CX) / 90, -1, 1) - 0.10 * (Y < 110) - 0.12 * (np.sin(np.arctan2(Y - 126, X - CX) * 46) > .86); lab = pintar(l, T('8f6470 a8747e c08a90 d6a4a6 e8c0bf'), labio)
    pele[labio] = lab[labio]; pele[fora & (d == 1)] = (*INK, 255); pele[fora & (np.abs(d - lim) < .6)] = (*h('8a7c88'), 255); return pele
def dentes(de_cima):
    o = np.zeros((N, N, 4), 'uint8'); n = 12; xs = np.linspace(-1, 1, n + 1); larga = 82 if de_cima else 70
    for i in range(n):
        x0, x1 = CX + larga * np.sin(xs[i] * 1.2), CX + larga * np.sin(xs[i + 1] * 1.2); m = abs(xs[i] + xs[i + 1]) / 2; canino = .3 < m < .5
        base, alto = (44 + 40 * m ** 2.1, 23 - 11 * m + 2 * canino) if de_cima else (212 - 36 * m ** 2.1, -(18 - 8 * m + canino))
        q = mascara(curva([(x0 + .5, base), (x0 + .8, base + alto * .75), (x0 + 3, base + alto), (x1 - 3, base + alto), (x1 - .8, base + alto * .75), (x1 - .5, base)])); t = np.clip((Y - base) / alto, 0, 1)
        o2 = contorno(pintar(0.62 + .30 * t - .30 * m ** 2 - 0.10 * (X > (x0 + x1) / 2 + 2), DENTE, q), q, h('6b5a6a')); v = o2[..., 3] > 0; o[v] = o2[v]
    return o
def gengiva(de_cima):
    m = mascara(curva([(48, 104), (60, 76), (80, 56), (104, 47), (118, 46), (132, 47), (156, 56), (176, 76), (188, 104)]) + [(188, 30), (48, 30)]) if de_cima else mascara(curva([(54, 160), (74, 190), (100, 206), (118, 209), (136, 206), (162, 190), (182, 160)]) + [(182, 236), (54, 236)])
    return pintar(0.62 - 0.002 * np.abs(X - CX), ROSA, m)
def fundo(): # a parede de trás, com a sombra do que desce
    luz = 0.62 - ((X - CX) / 86) ** 2 * .5 - ((Y - 118) / 84) ** 2 * .35 + .06 * np.sin(X * .5 + 2 * np.sin(Y * .13)); luz -= .22 * g(CX, 160, 46, 26); return pintar(luz, FUNDO, buraco() | (lonjura(buraco(), 6) < 6))
ARCO = [(CX - 47, 170), (CX - 45, 140), (CX - 38, 112), (CX - 24, 94), (CX - 8, 90)] # a borda do arco da frente, do lado esquerdo da tela
def palato(): # o céu da boca e os arcos, sem a úvula
    borda = curva(ARCO); m = mascara([(20, 20), (20, 190), (CX - 52, 190)] + borda + [(CX, 92)] + [(2 * CX - x, y) for x, y in reversed(borda)] + [(CX + 52, 190), (216, 190), (216, 20)])
    luz = 0.70 - ((X - CX) / 105) ** 2 * .42 - .12 * np.clip((60 - Y) / 30, 0, 1); luz -= .10 * risco([(CX, 40), (CX, 90)], 2.4) - .05 * g(CX - 22, 72, 16, 12) - .03 * g(CX + 24, 72, 16, 12)
    luz -= .06 * np.exp(-((np.abs((Y - 56) % 7 - 3.5)) / 1.2) ** 2) * (Y < 72) * (np.abs(X - CX) < 40) # as rugas da frente
    luz += .15 * E(lambda s: risco([(CX + s * (CX - x + 4), y) for x, y in ARCO], 3.4)); luz -= .16 * E(lambda s: risco([(CX + s * 60, 176), (CX + s * 58, 140), (CX + s * 50, 108)], 5))
    return contorno(pintar(luz, ROSA, m), m, h('4a1a30'))
def uvula():
    m = mascara(espelha(curva([(CX, 84), (CX - 12, 88), (CX - 7, 98), (CX - 6, 110), (CX - 5, 118), (CX, 122)]))); luz = .70 - .04 * np.clip(X - CX, 0, 9) + .10 * g(CX - 2, 108, 3, 10) - .006 * np.clip(Y - 104, 0, 30); return contorno(pintar(luz, ROSA, m), m, h('4a1a30')) * (Y > 92)[..., None].astype('uint8')
def amigdala(tam): # a do lado esquerdo da tela; o jogo espelha
    r = (0, 7, 11, 16, 21)[tam]; cx, cy = CX - 47 + r * .55, 132; q = ((X - cx) / (r + 1)) ** 2 + ((Y - cy) / (r * 1.25 + 4)) ** 2; m = q < 1
    luz = .66 - .30 * q + .14 * np.exp(-(((X - cx + r * .3) / 5) ** 2 + ((Y - cy + r * .5) / 5) ** 2))
    for dx, dy in ((-.3, .1), (.25, -.3), (.2, .45), (-.1, -.55)): luz -= .22 * np.exp(-(((X - cx - dx * r) / 1.8) ** 2 + ((Y - cy - dy * r * 1.2) / 2.4) ** 2)) # as criptas
    return contorno(pintar(luz, ROSA, m), m, h('4a1a30')), m, cx, cy, r
def placa(tam):
    o, m, cx, cy, r = amigdala(tam); s = np.zeros((N, N))
    for dx, dy, a, b in ((-.25, -.45, .34, .22), (.28, -.1, .26, .34), (-.1, .38, .40, .24), (.35, .55, .18, .16)): s = np.maximum(s, 1 - ((X - cx - dx * r) / (a * r + 1)) ** 2 - ((Y - cy - dy * r * 1.2) / (b * r * 1.2 + 1)) ** 2 + .25 * np.sin(X * 1.7 + Y * 1.1))
    q = (s > .1) & m; return contorno(pintar(.45 + .5 * np.clip(s, 0, 1), PUS, q), q, h('8f6a50'))
def abaulado(): # o inchaço ao lado da amígdala, do lado esquerdo da tela, por cima do arco
    m = mascara(curva([(CX - 66, 84), (CX - 44, 76), (CX - 20, 86), (CX - 10, 106), (CX - 13, 130), (CX - 28, 146), (CX - 48, 150), (CX - 66, 134), (CX - 70, 108), (CX - 66, 84)])); luz = .74 - ((X - CX + 44) / 44) ** 2 * .35 - ((Y - 108) / 48) ** 2 * .40 + .12 * g(CX - 50, 96, 8, 7)
    return contorno(pintar(luz, T('6b1a2a 94283a bb3c48 d85a5e ea8078 f6aa9a'), m), m, h('4a1a30'))
def corte(): m = mascara(curva([(CX - 46, 100), (CX - 38, 104), (CX - 30, 112), (CX - 32, 114), (CX - 41, 108), (CX - 47, 103), (CX - 46, 100)])); return contorno(pintar(.4 + 0 * X, T('6b1a2a 94283a bb3c48'), m), m, h('d9a59a'))
def pontos(): # petéquias no palato mole
    o = np.zeros((N, N, 4), 'uint8')
    for x, y in ((-26, 74), (-19, 81), (-12, 76), (-31, 82), (-22, 68), (-8, 84), (10, 78), (17, 72), (24, 80), (30, 75), (14, 85), (22, 87), (-15, 88), (6, 70)): o[y:y + 2, CX + x:CX + x + 2] = (*h('8c1428'), 255); o[y, CX + x + 2] = (*h('b03a48'), 200)
    return o
def lingua(apertada): # em repouso, ou com o abaixador no meio
    m = mascara(espelha(curva([(CX, 120), (CX - 24, 121), (CX - 46, 130), (CX - 58, 150), (CX - 60, 176), (CX - 50, 206), (CX - 28, 226), (CX, 232)])) + [(CX, 232)]); luz = .74 - ((X - CX) / 66) ** 2 * .34 - .14 * np.clip((136 - Y) / 18, 0, 1) - .12 * np.clip((Y - 206) / 26, 0, 1)
    luz -= .16 * risco([(CX, 134), (CX - 1, 170), (CX, 212)], 2.6); luz += .05 * np.sin(X * .9 + Y * .37) * np.sin(Y * .8 - X * .21)
    if apertada: luz -= .24 * np.exp(-((X - CX) / 15) ** 4 - ((Y - 168) / 52) ** 4); luz += .10 * E(lambda s: risco([(CX + s * 22, 134), (CX + s * 22, 206)], 4))
    return contorno(pintar(luz, LINGUA, m), m, h('5a2036'))
def seca(): m = lingua(False)[..., 3] > 0; r = np.zeros((N, N)); [np.maximum(r, risco(p, 1.1), out=r) for p in ([(CX - 30, 150), (CX - 12, 158), (CX - 26, 172)], [(CX + 14, 146), (CX + 28, 160), (CX + 16, 178)], [(CX - 20, 186), (CX - 4, 192)], [(CX + 6, 200), (CX + 26, 194)])]; o = np.zeros((N, N, 4), 'uint8'); o[(r > .5) & m] = (*h('7a3a48'), 220); k = m & (np.abs(X - CX) < 36) & ((X.astype(int) + Y.astype(int) * 3) % 5 == 0) & (Y > 138); o[k] = (*h('f3e2d6'), 150); return o
def abaixador(): # a madeira, da ponta para a mão
    m = mascara(curva([(CX, 140), (CX - 11, 144), (CX - 13, 156), (CX - 13, 200)]) + [(CX - 13, 236), (CX + 13, 236)] + curva([(CX + 13, 200), (CX + 13, 156), (CX + 11, 144), (CX, 140)])); luz = .66 + .10 * np.sin((X - CX) * .9 + .6 * np.sin(Y * .07)) - .10 * np.clip((X - CX) / 13, 0, 1); return contorno(pintar(luz, T('a87848 c4965c d9b074 eac892 f6dfb4'), m), m)
def escuro(): # 472x472: a volta da luz
    y, x = np.mgrid[0:472, 0:472].astype(float); d = np.hypot(x - 236, y - 236); b = np.tile(TX.BAYER, (118, 118)); a = np.clip((d - 44) / 46, 0, 1); o = np.zeros((472, 472, 4), 'uint8'); o[..., :3] = h('1c0c1c'); o[..., 3] = np.clip(np.round((a + b * .16) * 6), 0, 6) / 6 * 205; return o
def bochecha(): # por dentro, afastada com o abaixador: os dentes em cima e embaixo, a mucosa e a saída da saliva
    luz = .68 - ((X - 124) / 150) ** 2 * .4 - ((Y - 118) / 110) ** 2 * .22 + .03 * np.sin(X * .16 + 1.6 * np.sin(Y * .06)); m = np.ones((N, N), bool); luz += .12 * g(150, 86, 7, 6) - .20 * g(153, 89, 3, 3); o = pintar(luz, ROSA, m)
    for de_cima in (True, False):
        gy = mascara(curva([(0, 34), (60, 30), (130, 34), (236, 50)]) + [(236, 0), (0, 0)]) if de_cima else mascara(curva([(0, 204), (60, 208), (130, 204), (236, 188)]) + [(236, 236), (0, 236)]); g2 = pintar(.56 + .03 * np.sin(X * .13), ROSA[:5], gy); o[gy] = g2[gy]
        for i in range(6):
            x0 = -6 + i * 41; base = (22 + i * 2.4) if de_cima else (216 - i * 2.4); alto = 34 if de_cima else -34; q = mascara(curva([(x0 + 1, base), (x0, base + alto * .7), (x0 + 6, base + alto), (x0 + 19, base + alto * .92), (x0 + 33, base + alto), (x0 + 39, base + alto * .7), (x0 + 38, base)])); t = np.clip((Y - base) / alto, 0, 1); d = contorno(pintar(.50 + .34 * t - .02 * i, DENTE, q), q, h('6b5a6a')); v = d[..., 3] > 0; o[v] = d[v]
    ab = mascara([(-4, 132), (74, 112), (84, 116), (86, 128), (78, 134), (-4, 160)]); d = contorno(pintar(.66 + .1 * np.sin((Y + X * .28) * .9), T('a87848 c4965c d9b074 eac892 f6dfb4'), ab), ab); v = d[..., 3] > 0; o[v] = d[v]; return o
def ulceras():
    o = np.zeros((N, N, 4), 'uint8')
    for cx, cy, a, b in ((120, 134, 11, 8), (176, 122, 8, 7)):
        q = ((X - cx) / a) ** 2 + ((Y - cy) / b) ** 2 + .12 * np.sin(np.arctan2(Y - cy, X - cx) * 5); halo = (q < 2.1) & (q >= 1); o[halo] = (*h('b02a3c'), 190); m = q < 1; p = pintar(.78 - .25 * q, T('c9a87a e0cca0 f2e6c8 fdf8e6'), m); o[m] = p[m]
    return o
def nariz(qual): # visto de baixo, com a luz dentro: o corneto é o que se vê do lado de fora de cada narina
    n = mascara(espelha(curva([(CX, 14), (CX - 26, 18), (CX - 44, 38), (CX - 56, 70), (CX - 80, 100), (CX - 92, 132), (CX - 84, 160), (CX - 58, 172), (CX - 30, 168), (CX - 12, 178), (CX, 180)])))
    luz = np.where(n, .76 - ((X - CX) / 120) ** 2 * .45 - .10 * np.clip((X - CX) / 100, 0, 1) + .12 * g(CX - 8, 44, 24, 18) - .16 * np.clip((Y - 150) / 30, 0, 1), .50 - .10 * np.clip((X - CX) / 118, 0, 1) + .12 * np.clip((Y - 170) / 40, 0, 1)); luz += .10 * risco([(CX, 84), (CX, 170)], 8) * n - .16 * E(lambda s: risco([(CX + s * 58, 74), (CX + s * 74, 104), (CX + s * 78, 140)], 5)) * n
    luz -= E(lambda s: .20 * risco([(CX + s * 7, 182), (CX + s * 11, 212)], 4)); luz -= .22 * np.exp(-(lonjura(n, 12) / 7) ** 2) * ~n; tudo = np.ones((N, N), bool); pele = pintar(luz, CINZAS, tudo); borda = (lonjura(n, 1) == 1) & ((Y < 176)); pele[borda] = (*h('6b5f72'), 255)
    lb = mascara(curva([(0, 226), (60, 214), (CX - 12, 208), (CX, 213), (CX + 12, 208), (176, 214), (236, 226)]) + [(236, 236), (0, 236)]); v = pintar(.55 + 0 * X, T('8f6470 a8747e c08a90 d6a4a6'), lb); pele[lb] = v[lb]; dentro = np.zeros((N, N, 4), 'uint8')
    for s in (-1, 1):
        f = mascara([(CX + s * x, y) for x, y in curva([(15, 104), (24, 84), (38, 82), (54, 98), (64, 124), (62, 146), (46, 156), (28, 150), (17, 130), (15, 104)])]); d = contorno(pintar(.42 - .5 * g(CX + s * 30, 112, 20, 30) + .1 * (Y - 120) / 40, T('3a1428 551d35 742a42 933c50 ad5260'), f), f)
        a, b, tons = {'normal': (12, 22, ROSA), 'palido': (22, 32, T('7d6a86 9c8aa4 b9abc0 d3c9d8 e8e2ec')), 'vermelho': (17, 27, T('6b1a2a 94283a bb3c48 d85a5e ea8078'))}[qual]; q = ((X - CX - s * 56) / a) ** 2 + ((Y - 122) / b) ** 2; partes = [(d, None)]
        partes.append((contorno(pintar(.74 - q * .34 + .10 * g(CX + s * 50, 108, 5, 8), tons, (q < 1) & f), (q < 1) & f, h('4a1a30')), f))
        if qual == 'vermelho': c = f & ((((X - CX - s * 34) / 10) ** 2 + ((Y - 146) / 9) ** 2) < 1); partes.append((contorno(pintar(.8 - ((Y - 142) / 20), PUS, c), c, h('8f6a50')), f))
        for im, so in partes: v = (im[..., 3] > 0) & (so if so is not None else True); pele[v] = im[v]; dentro[v] = im[v]
    return pele, dentro
if __name__ == '__main__':
    os.makedirs(A, exist_ok=True); s = lambda im, n: Image.fromarray(im).save(f'{A}/{n}.png')
    s(fundo(), 'fundo'); s(palato(), 'palato'); s(uvula(), 'uvula'); s(abaulado(), 'abaulado'); s(corte(), 'corte'); s(pontos(), 'pontos'); s(lingua(False), 'lingua'); s(lingua(True), 'lingua_apertada'); s(seca(), 'lingua_seca'); s(abaixador(), 'abaixador'); s(escuro(), 'escuro'); s(bochecha(), 'bochecha'); s(ulceras(), 'ulceras')
    for de_cima, n in ((True, 'cima'), (False, 'baixo')):
        o = gengiva(de_cima); d = dentes(de_cima); v = d[..., 3] > 0; o[v] = d[v]; s(o, 'dentes_' + n)
    f = Image.new('RGBA', (N * 4, N * 2))
    for i in range(4): f.paste(Image.fromarray(amigdala(i + 1)[0]), (i * N, 0)); f.paste(Image.fromarray(placa(i + 1)), (i * N, N))
    f.save(f'{A}/amigdalas.png')
    for q in ('normal', 'palido', 'vermelho'): p, d = nariz(q); s(p, 'nariz_' + q); s(d, 'nariz_' + q + '_dentro')
    f = Image.new('RGBA', (N * len(ABRE), N))
    for i, a in enumerate(ABRE): f.paste(Image.fromarray(rosto(a)), (i * N, 0))
    f.save(f'{A}/rosto.png')
