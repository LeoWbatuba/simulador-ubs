# A tela dos reflexos, em camadas de 236x236: a pessoa sentada na beira da maca, vista de lado, com a perna solta; a sola do pé; o martelo e a mão que segura o pé.
# Desenha a perna direita, com a pessoa virada para a direita da tela; a esquerda é o espelho. Os lugares são lidos por scripts/reflexos.gd e painel_reflexos.gd.
import os
import numpy as np
from PIL import Image, ImageDraw
import torax as TX
from torax import N, X, Y, mascara, curva, pintar, contorno, h, CINZAS, INK
A = os.path.join(TX.A, '..', 'reflexos')
K = (106, 80) # o eixo do joelho
T = (-2, 104) # o do tornozelo, a partir do joelho
CHUTE = [0, 4, 9, 15, 22, 30, 38] # graus que a perna sobe, uma coluna cada
PE = [-15, -8, 8, 17] # graus do pé: para cima e para baixo; são as colunas seguintes
def gira(p, graus, eixo=(0, 0)): a = np.radians(graus); c, s = np.cos(a), np.sin(a); x, y = p[0] - eixo[0], p[1] - eixo[1]; return eixo[0] + x * c + y * s, eixo[1] - x * s + y * c
class Plano: # a mesma conta de luz, no eixo de cada pedaço que gira
    def __init__(s, x, y): s.x, s.y = x, y
    def g(s, x, y, a, b): return np.exp(-((s.x - x) / a) ** 2 - ((s.y - y) / b) ** 2)
    def risco(s, pts, largo):
        d = np.full((N, N), 1e9)
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            t = np.clip(((s.x - x0) * (x1 - x0) + (s.y - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1); d = np.minimum(d, np.hypot(s.x - x0 - t * (x1 - x0), s.y - y0 - t * (y1 - y0)))
        return np.exp(-(d / largo) ** 2)
FRENTE = [(10, -14), (15, -2), (17, 10), (18.5, 23), (15, 40), (11, 62), (7, 82), (7, 98)]; TRAS = [(-14, 98), (-13, 84), (-20, 68), (-28, 50), (-29, 34), (-23, 16), (-20, -10)]
DORSO = [(-12, -10), (-13, 0), (-16, 9), (-13, 19), (-4, 22), (14, 21), (30, 23), (52, 23), (60, 18), (57, 11), (42, 5), (24, -3), (12, -12)]
def perna(teta, fi, escura=0.0, por=(0, 0)):
    o = (K[0] + por[0], K[1] + por[1]); em = lambda p: tuple(np.add(o, gira(p, teta))); no_pe = lambda p: em(np.add(T, gira(p, fi)))
    xl, yl = gira((X - o[0], Y - o[1]), -teta); P = Plano(xl, yl); xf, yf = gira((xl - T[0], yl - T[1]), -fi); F = Plano(xf, yf)
    canela = mascara([em(p) for p in curva(FRENTE) + curva(TRAS)]); pe = mascara([no_pe(p) for p in curva(DORSO)]); m = canela | pe
    luz = 0.66 + 0.10 * P.g(-15, 40, 13, 26) + 0.09 * P.risco([(13, 22), (9, 60), (4, 92)], 3.6) - 0.10 * P.risco([(5, 26), (1, 60), (-2, 90)], 5) - 0.13 * np.clip((-22 - xl) / 9, 0, 1) - 0.06 * np.clip((xl - 13) / 6, 0, 1)
    luz += 0.15 * P.g(15, 23, 5, 6) - 0.10 * P.g(16, 11, 5, 5) + 0.10 * P.risco([(-13, 72), (-10, 96)], 2.4) - 0.10 * P.risco([(-8, 70), (-5, 94)], 2.6) # a ponta de osso, o tendão de cima e o de trás
    f = 0.68 + 0.09 * F.g(20, 0, 26, 9) - 0.18 * np.clip((yf - 13) / 9, 0, 1) - 0.08 * np.clip((-6 - xf) / 8, 0, 1) - 0.05 * F.risco([(4, 14), (40, 15)], 4)
    for x in (34, 41, 47.5, 53): f -= 0.24 * F.risco([(x, 13 + (x - 34) * .10), (x - 1, 22)], 1.3); f += 0.10 * F.g(x + 3, 16, 2.2, 2.6)
    f += 0.20 * F.g(0, -4, 5.5, 6) - 0.14 * F.risco([(-6, 1), (0, 4), (7, 1)], 2) # o osso de fora do tornozelo
    k = np.clip((yl - T[1] + 10) / 12, 0, 1) if fi == 0 else pe.astype(float) * np.clip((yf + 13) / 9, 0, 1); luz = np.where(pe, luz * (1 - k) + f * k, luz)
    return contorno(pintar(0.62 + (luz - 0.62) * 1.4 - escura, CINZAS, m), m)
def coxa(contraida):
    c = contraida * 4; m = mascara(curva([(-6, 48 - c * .4), (24, 47 - c), (58, 49 - c), (88, 54 - c * .5), (106, 60), (120, 67), (126, 78), (124, 89), (116, 95)]) + curva([(104, 99), (90, 105), (60, 106), (-6, 106)])); P = Plano(X, Y)
    luz = 0.70 - 0.24 * np.clip((Y - 78) / 30, 0, 1) + 0.07 * P.risco([(0, 58), (60, 58), (100, 66)], 7) - 0.06 * P.risco([(20, 82), (70, 84), (98, 86)], 5)
    u = np.hypot((X - 117) / 10, (Y - 78) / 12); luz += 0.15 * np.clip(1 - u, 0, 1) - 0.15 * np.exp(-((u - 1.05) / .16) ** 2) * (X < 124) # a patela, de lado
    if contraida: luz += 0.13 * P.risco([(40, 56), (84, 60)], 4) - 0.14 * P.risco([(30, 67), (70, 68), (98, 72)], 3) - 0.10 * P.risco([(96, 60), (108, 66)], 3)
    return contorno(pintar(0.62 + (luz - 0.62) * 1.4, CINZAS, m), m)
def tubo(pts, largos): # um braço: a linha do meio e a meia largura em cada ponto
    c = curva(pts, 10); w = np.interp(np.linspace(0, 1, len(c)), np.linspace(0, 1, len(largos)), largos); im = Image.new('L', (N, N)); d = ImageDraw.Draw(im)
    for (x, y), r in zip(c, w): d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return np.array(im) > 0
def bracos(puxa): # as mãos descansam na coxa, ou se engancham e puxam uma contra a outra
    P = Plano(X, Y); o = np.zeros((N, N, 4), 'uint8')
    def pinta(m, luz): return contorno(pintar(luz, CINZAS, m), m)
    def junta(*q):
        b = Image.fromarray(o)
        for i in q: b = Image.alpha_composite(b, Image.fromarray(i))
        return b
    if not puxa:
        br = tubo([(-8, 6), (14, 24), (34, 38)], [11, 9.5, 8]); mao = tubo([(34, 38), (48, 43), (58, 46)], [8, 9, 7]); q = [pinta(br | mao, 0.68 - 0.012 * (Y - 28) + 0.10 * P.risco([(-6, 0), (32, 30)], 4))]
        for i in range(4): x = 58 + i * -1.5; y = 42 + i * 3.6; q.append(pinta(tubo([(x - 6, y - 1), (x + 5, y + 1), (x + 12 - i * 1.5, y + 5)], [3, 3, 2.4]), 0.74 - 0.05 * i + 0 * X))
        return junta(*q)
    longe = tubo([(-8, -2), (22, 4), (52, 16)], [10, 9, 8]) | tubo([(52, 16), (60, 24)], [8, 9]); perto = tubo([(-8, 34), (14, 36), (32, 31)], [11, 9.5, 8]) | tubo([(32, 31), (42, 27)], [9, 9])
    q = [pinta(longe, 0.60 - 0.010 * (Y - 14)), pinta(perto, 0.70 - 0.012 * (Y - 30))]
    for i in range(4): q.append(pinta(tubo([(40 + i, 19 + i * 4), (50 + i, 18 + i * 4), (55, 21 + i * 4)], [3, 3, 2.6]), 0.76 - 0.05 * i + 0 * X))
    for i in range(3): q.append(pinta(tubo([(62 - i, 20 + i * 5), (54, 20 + i * 5)], [2.8, 2.6]), 0.62 - 0.05 * i + 0 * X))
    return junta(*q)
def maca():
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im); d.rectangle((-2, 122, 70, 131), fill=h('7d8798'), outline=INK); d.rectangle((52, 131, 62, 238), fill=h('9aa5b5'), outline=INK); d.line((55, 133, 55, 236), fill=h('c9d2dd')); d.rectangle((-2, 196, 52, 202), fill=h('7d8798'), outline=INK)
    d.rounded_rectangle((-12, 100, 82, 123), 6, fill=h('3f6f9e'), outline=INK, width=1); d.line((0, 103, 76, 103), fill=h('6f9bd6'), width=2); d.line((0, 118, 78, 118), fill=h('2f5580'), width=2)
    for x in range(-2, 78, 4): d.point((x, 111), fill=h('2f5580')) # a costura
    d.polygon([(-2, 99), (76, 99), (84, 104), (82, 128), (76, 124), (70, 129), (62, 124), (54, 129), (46, 124), (-2, 124)], fill=h('f1ede4'), outline=INK); d.line((0, 101, 74, 101), fill=h('ffffff'), width=2) # o papel
    for x in (18, 40, 60): d.line((x, 104, x - 3, 122), fill=h('d6cfc2'))
    d.line((0, 122, 44, 122), fill=h('d6cfc2'), width=2); return im
def pano():
    m = mascara(curva([(-6, 40), (26, 39), (58, 42), (80, 47)]) + curva([(84, 62), (80, 80), (84, 98), (80, 109)]) + [(-6, 110)]); luz = 0.66 + 0.10 * np.sin(X * .13 + Y * .11) - 0.24 * np.clip((Y - 74) / 36, 0, 1) - 0.18 * np.exp(-((X - 78) / 2.6) ** 2); im = pintar(luz, TX.PANO, m)
    for y in range(44, 108, 13):
        for x in range(4 + (y // 13 % 2) * 7, 78, 14):
            if m[y, x] and m[y, x + 1]: im[y, x:x + 2, :3] = h('5f9f98')
    return contorno(im, m)
# ---------- a sola do pé direito, com os dedos para cima: o dedão fica do lado da outra perna
def sola(sobe, dobra): # de 0 a 1
    P = Plano(X, Y); m = mascara(curva([(118, 226), (99, 221), (90, 204), (90, 180), (86, 150), (78, 116), (78, 92), (88, 78), (108, 71), (134, 66), (156, 68), (166, 82), (164, 104), (150, 128), (143, 154), (146, 184), (146, 206), (136, 221), (118, 226)]))
    luz = 0.68 + 0.10 * P.g(118, 200, 20, 18) + 0.09 * P.g(148, 92, 13, 17) + 0.06 * P.g(98, 96, 16, 16) - 0.13 * P.g(136, 152, 14, 26) - 0.10 * np.clip((X - 150) / 18, 0, 1) - 0.10 * np.clip((92 - X) / 16, 0, 1)
    for l in ([(140, 122), (122, 150), (120, 178)], [(100, 118), (112, 144)], [(104, 186), (118, 182), (134, 187)]): luz -= 0.09 * P.risco(l, 2)
    dedos = [(150, 44, 14.5, 19), (124, 42, 9.5, 14), (105, 47, 8.5, 12.5), (89, 55, 8, 11), (77, 68, 7.5, 9.5)]
    for i, (x, y, a, b) in enumerate(dedos):
        if i == 0: y += 11 * dobra - 13 * sobe; x += 3 * sobe; b += 3 * sobe - 5 * dobra
        else: x -= 5.0 * i * sobe - 0; y += (9 - i) * dobra + i * 1.2 * sobe; b -= 3.4 * dobra
        x0 = dedos[i][0]; haste = mascara(curva([(x - a * .72, y + 4), (x0 - a * .8, 96), (x0 + a * .8, 96), (x + a * .72, y + 4)])); r = ((X - x) / a) ** 2 + ((Y - y) / b) ** 2; ponta = r < 1; m |= ponta | haste
        l = 0.72 + 0.12 * P.g(x - a * .2, y + 1, a * .7, b * .7) - 0.22 * np.clip((X - x) / a, 0, 1) - (0.16 * dobra) * np.clip((y - Y) / b + .3, 0, 1)
        luz = np.where(ponta, l, np.where(haste & (Y < (76 if i < 3 else 88)), 0.56, luz)); luz -= 0.34 * np.exp(-((np.sqrt(r) - 1.04) / .10) ** 2) * (Y > y - b * .1)
    return contorno(pintar(0.62 + (luz - 0.62) * 1.35, CINZAS, m), m)
SOLA = [(0, 0), (0, .5), (0, 1), (.5, 0), (1, 0)]
# ---------- o martelo, de triângulo de borracha, em quatro momentos do golpe, e a mão que segura o pé
LUVA, SOMBRA, BRILHO = h('a9c8ea'), h('7ea3cf'), h('d3e5f7')
def martelo(graus):
    im = Image.new('RGBA', (112, 128)); d = ImageDraw.Draw(im); eixo = (88, 70); q = lambda *ps: [gira((x, y + 32), graus, eixo) for x, y in ps]
    d.line(q((14, 58), (92, 36)), fill=INK, width=7); d.line(q((14, 58), (92, 36)), fill=h('b9c3cf'), width=5); d.line(q((16, 56), (90, 35)), fill=h('eef3f8'), width=1)
    d.polygon(q((4, 47), (20, 51), (25, 66), (9, 75), (4, 71)), fill=h('b8483a'), outline=INK); d.line(q((6, 50), (18, 53)), fill=h('e98a72'), width=2); d.line(q((8, 72), (22, 64)), fill=h('8a2f2c'), width=2)
    d.polygon(q((76, 28), (92, 22), (112, 26), (116, 54), (92, 56), (78, 50)), fill=LUVA, outline=INK)
    for i in range(4): a = q((75 + i * 7, 29 + i * -1.2), (79 + i * 7, 49 - i * .6)); d.line(a, fill=INK, width=8); d.line(a, fill=LUVA, width=6); d.line([(a[0][0] - 1, a[0][1]), (a[1][0] - 1, a[1][1] - 3)], fill=BRILHO, width=2)
    return im
def apoio(): # quatro dedos por baixo da ponta do pé
    im = Image.new('RGBA', (74, 54)); d = ImageDraw.Draw(im); d.polygon([(40, 12), (58, 8), (76, 14), (76, 48), (52, 44), (40, 30)], fill=LUVA, outline=INK); d.line([(46, 40), (74, 45)], fill=SOMBRA, width=4)
    for i in range(4): p = [(48 + i * 2, 13 + i * 7), (14 + i * 4, 9 + i * 7)]; [d.ellipse((x - 5, y - 5, x + 5, y + 5), fill=INK) for x, y in p]; d.line(p, fill=INK, width=10); d.line(p, fill=LUVA, width=8); d.ellipse((p[1][0] - 4, p[1][1] - 4, p[1][0] + 4, p[1][1] + 4), fill=LUVA); d.line([(p[0][0], p[0][1] - 2), (p[1][0], p[1][1] - 2)], fill=BRILHO, width=1)
    return im
if __name__ == '__main__':
    os.makedirs(A, exist_ok=True); maca().save(f'{A}/maca.png'); Image.fromarray(pano()).save(f'{A}/pano.png')
    f = Image.new('RGBA', (N * 2, N)); [f.paste(Image.fromarray(coxa(i)), (N * i, 0)) for i in range(2)]; f.save(f'{A}/coxa.png'); Image.fromarray(perna(0, 0, .16, (-13, -3))).save(f'{A}/outra.png')
    f = Image.new('RGBA', (N * 2, N)); [f.paste(bracos(i), (N * i, 0)) for i in range(2)]; f.save(f'{A}/bracos.png')
    q = [(t, 0) for t in CHUTE] + [(0, p) for p in PE]; f = Image.new('RGBA', (N * len(q), N)); [f.paste(Image.fromarray(perna(t, p)), (N * i, 0)) for i, (t, p) in enumerate(q)]; f.save(f'{A}/perna.png')
    f = Image.new('RGBA', (N * len(SOLA), N)); [f.paste(Image.fromarray(sola(*s)), (N * i, 0)) for i, s in enumerate(SOLA)]; f.save(f'{A}/sola.png')
    f = Image.new('RGBA', (112 * 4, 128)); [f.paste(martelo(g), (112 * i, 0)) for i, g in enumerate((0, -14, -30, -48))]; f.save(f'{A}/martelo.png'); apoio().save(f'{A}/apoio.png')
