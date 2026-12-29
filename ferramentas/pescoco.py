# O pescoço da tela de exame, em camadas de 236x236: de lado, em cinco inclinações da cabeceira, e de frente. A pele e o cabelo são cinza-claros, e o jogo os tinge.
# De lado vê-se a direita da pessoa, como quem examina: a cabeça à esquerda quando deitada, o rosto para cima. As veias são desenhadas pelo jogo, porque sobem e descem com a cabeceira.
# Os lugares são ditos em (alto, frente): quanto se sobe na direção da cabeça e quanto se vai para a frente, a partir do ângulo de Louis. Quem lê é scripts/pescoco.gd.
import math, os
import numpy as np
from PIL import Image, ImageDraw
import torax as TX
from torax import N, CX, X, Y, g, risco, mascara, curva, espelha, E, pintar, contorno, h, CINZAS, INK
A = os.path.join(TX.A, '..', 'pescoco')
LOUIS = {0: (206, 142), 30: (186, 176), 45: (172, 190), 60: (150, 204), 90: (92, 222)} # onde ele cai na tela em cada inclinação
class Lado:
    def __init__(s, graus):
        a = math.radians(graus); s.graus = graus; s.x0, s.y0 = LOUIS[graus]; s.c, s.s = math.cos(a), math.sin(a); dx, dy = X - s.x0, Y - s.y0; s.U = -dx * s.c - dy * s.s; s.V = dx * s.s - dy * s.c
    def p(s, u, v): return (s.x0 - u * s.c + v * s.s, s.y0 - u * s.s - v * s.c)
    def l(s, pts): return [s.p(*q) for q in pts]
    def g(s, u, v, a, b): return np.exp(-((s.U - u) / a) ** 2 - ((s.V - v) / b) ** 2)
    def r(s, pts, w): return risco(s.l(pts), w)
FRENTE = [(-120, 10), (-60, 9), (-20, 4), (0, 0), (18, -7), (30, -15), (36, -15), (46, -7), (58, 1), (66, 6), (72, 5), (80, 8), (86, 18), (90, 34), (94, 47), (100, 53), (107, 52), (112, 47), (116, 53), (120, 51), (124, 55), (129, 51), (133, 56), (136, 66), (141, 68), (146, 62), (158, 50), (166, 47), (174, 52), (190, 50), (206, 38), (218, 16), (222, -10)]
ATRAS = [(216, -36), (200, -58), (178, -70), (154, -72), (134, -62), (118, -50), (100, -44), (80, -44), (62, -48), (48, -58), (36, -76), (22, -96), (0, -108), (-120, -112)]
def cabelo_(L): return L.l(curva([(174, 46), (186, 40), (176, 24), (160, 12), (150, 4), (136, -2), (126, -10), (118, -22), (112, -38), (118, -53), (134, -66), (154, -76), (178, -74), (202, -62), (220, -38), (227, -10), (222, 18), (208, 42), (192, 54)]))
def pele(graus):
    L = Lado(graus); m = mascara(L.l(curva(FRENTE) + curva(ATRAS))); V, U = L.V, L.U
    luz = 0.66 - 0.0016 * np.clip(-V, 0, 200) + 0.07 * np.clip((V - 10) / 40, 0, 1)
    luz -= 0.20 * L.r([(98, -14), (84, 4), (86, 22), (92, 40)], 6) + 0.10 * L.g(74, 2, 12, 16) # a sombra embaixo da mandíbula
    luz += 0.12 * L.r([(112, -14), (98, -6), (94, 12), (98, 36)], 5) # a mandíbula
    luz += 0.15 * L.r([(106, -26), (80, -22), (54, -15), (28, -12)], 6) - 0.13 * L.r([(98, -14), (76, -9), (52, -5), (34, -8)], 4) - 0.11 * L.r([(98, -36), (74, -34), (50, -30), (26, -30)], 5) # o músculo que vai da orelha ao esterno
    luz += 0.16 * L.r([(22, -18), (20, -44), (28, -74)], 4) - 0.15 * L.r([(30, -20), (29, -44), (37, -70)], 5) # a clavícula
    luz -= 0.16 * L.g(28, -10, 7, 5) # a fossa acima do esterno
    luz += 0.12 * L.g(62, 2, 6, 5) # a cartilagem
    luz += 0.14 * L.g(3, -4, 5, 9) - 0.08 * L.g(-6, -6, 5, 9) # o ângulo de Louis
    luz += 0.08 * L.g(130, 30, 16, 14) - 0.09 * L.r([(140, 60), (124, 42), (112, 40)], 5) # a bochecha
    luz -= 0.34 * L.r([(116, 52), (117, 38)], 2) + 0.10 * L.g(106, 40, 5, 6) # a boca
    luz -= 0.30 * L.r([(136, 64), (138, 54)], 2.4) # a narina
    luz -= 0.45 * L.r([(161, 40), (158, 32), (160, 24)], 2.0) + 0.12 * L.g(166, 34, 6, 12) # o olho fechado
    luz -= 0.30 * L.r([(174, 44), (178, 32), (175, 20)], 2.6) # a sobrancelha
    oe, oc = L.p(142, -20), None; q = ((U - 143) / 15) ** 2 + ((V + 21) / 9) ** 2; orelha = q < 1 # a orelha
    luz = np.where(orelha, 0.74 - 0.22 * np.exp(-((np.sqrt(q) - .55) / .16) ** 2), luz); luz -= 0.36 * np.exp(-((np.sqrt(q) - 1.04) / .11) ** 2)
    o = contorno(pintar(0.62 + (luz - 0.62) * 1.4, CINZAS, m), m); return o, m
def cabelo(graus):
    L = Lado(graus); m = mascara(cabelo_(L)); q = ((L.U - 143) / 15) ** 2 + ((L.V + 21) / 9) ** 2; m &= q > 1.05
    luz = 0.60 + 0.12 * L.g(190, 0, 26, 40) + 0.09 * np.sin(L.V * .55 + L.U * .16) - 0.12 * np.clip((-L.V - 40) / 40, 0, 1); return contorno(pintar(luz, CINZAS[:5], m), m)
LENCOL = [h(c) for c in ('7f8db0', 'a4b0cc', 'c4cde0', 'dde3ef', 'eef1f8', 'ffffff')]
def cama(graus): # o colchão inclinado, o travesseiro e o avental
    L = Lado(graus); o = np.zeros((N, N, 4), 'uint8')
    m = mascara(L.l([(-260, -96), (300, -96), (300, -150), (-260, -150)])); o = np.where((m[..., None]), contorno(pintar(0.52 + 0.05 * np.sin(L.U * .2), [h(c) for c in ('1f3a6a', '2b4f8f', '3a66b0', '4f80cc', '6f9bd6', '9dbfe8')], m), m), o); linha = m & (np.abs(L.V + 99) < 2.5); o[linha] = (*h('6f9bd6'), 255)
    t = mascara(L.l(curva([(92, -52), (120, -62), (160, -78), (200, -74), (238, -60), (246, -84), (226, -98), (120, -98), (86, -92), (80, -66), (92, -52)]))); luz = 0.72 - 0.10 * np.clip((-L.V - 70) / 26, 0, 1) - 0.14 * L.r([(110, -70), (140, -88), (190, -90)], 4)
    o2 = contorno(pintar(luz, LENCOL, t), t); v = o2[..., 3] > 0; o[v] = o2[v]; return o
def avental(graus):
    L = Lado(graus); m = mascara(L.l(curva([(-34, 8), (-26, -20), (-16, -44), (-4, -66), (8, -88), (10, -112)]) + [(-160, -118), (-160, 18)])); luz = 0.60 + 0.09 * np.sin(L.V * .24 + 1.5 * np.sin(L.U / 13)) - 0.15 * np.clip((-L.V - 60) / 60, 0, 1)
    o = contorno(pintar(luz, TX.PANO, m), m); b = L.r([(-36, 8), (-28, -20), (-18, -44), (-6, -66), (6, -88)], 1.6) > .5; o[b & m] = (*h('4d8a86'), 255); return o
# ---------- de frente, do queixo aos ombros
def frente():
    lado = curva([(CX - 74, 0), (CX - 70, 18), (CX - 58, 40), (CX - 50, 56), (CX - 49, 80), (CX - 50, 108), (CX - 56, 130), (CX - 78, 146), (CX - 118, 158), (CX - 130, 172), (CX - 134, 236)]); m = mascara(espelha(lado))
    luz = 0.66 + 0.06 * g(CX - 30, 90, 40, 70) - 0.0010 * np.abs(X - CX) - 0.10 * np.clip((X - CX - 10) / 60, 0, 1)
    queixo = mascara(espelha(curva([(CX - 78, -6), (CX - 66, 18), (CX - 46, 38), (CX - 22, 52), (CX - 2, 55)]))); luz = np.where(queixo, luz + .10, luz - 0.30 * np.exp(-np.clip(Y - 44 - 14 * np.cos((X - CX) / 40), 0, 99) / 14)); luz -= 0.30 * E(lambda s: risco([(CX + s * 70, 10), (CX + s * 47, 40), (CX + s * 22, 54), (CX, 57)], 2.4))
    luz -= 0.40 * risco([(CX - 26, 14), (CX - 8, 12), (CX, 14), (CX + 8, 12), (CX + 26, 14)], 2.4) + .10 * g(CX, 24, 18, 4)
    luz += E(lambda s: 0.14 * risco([(CX + s * 46, 64), (CX + s * 34, 100), (CX + s * 13, 146)], 7) - 0.13 * risco([(CX + s * 32, 70), (CX + s * 22, 106), (CX + s * 6, 142)], 5)) # os dois músculos
    luz += E(lambda s: 0.17 * risco([(CX + s * 14, 156), (CX + s * 52, 150), (CX + s * 100, 158)], 5) - 0.17 * risco([(CX + s * 20, 167), (CX + s * 56, 161), (CX + s * 100, 169)], 6) - 0.13 * g(CX + s * 52, 136, 20, 8)) # as clavículas e a fossa acima delas
    luz -= 0.26 * g(CX, 148, 9, 7); luz -= 0.09 * risco([(CX, 172), (CX, 236)], 5) # a fúrcula e o meio do esterno
    return contorno(pintar(0.62 + (luz - 0.62) * 1.4, CINZAS, m), m), m
def traqueia(): # volume da traqueia e da cartilagem, para o jogo empurrar para o lado
    o = np.zeros((N, N, 4), 'uint8'); luz = np.clip(1 - ((X - CX) / 11) ** 2, 0, 1) * (Y > 66) * np.clip((146 - Y) / 8, 0, 1); a = luz * (.55 + .25 * np.sin(Y * .75) * (Y > 100)); claro = X < CX + 2; b = TX.BAYER[Y.astype(int) % 4, X.astype(int) % 4]
    o[..., :3] = np.where(claro[..., None], 255, 60); o[..., 3] = np.clip(np.round(a * 4 + b), 0, 4) / 4 * np.where(claro, 58 * np.clip((CX + 3 - X) / 6, 0, 1), 46 * np.clip((X - CX - 1) / 6, 0, 1)); q = ((X - CX) / 13) ** 2 + ((Y - 86) / 11) ** 2; o[..., 3] = np.maximum(o[..., 3], (np.clip(1 - q, 0, 1) ** .7 * 60 * np.clip(np.abs(X - CX - 2) / 5, 0, 1))).astype('uint8'); return o
def gola():
    m = mascara([(0, 196), (40, 190), (CX - 34, 196), (CX - 14, 226), (CX, 236), (CX + 14, 226), (CX + 34, 196), (196, 190), (236, 196), (236, 236), (0, 236)]); return contorno(pintar(0.60 + 0.10 * np.sin(X * .2 + np.sin(Y / 9)), TX.PANO, m), m)
if __name__ == '__main__':
    os.makedirs(A, exist_ok=True); G = list(LOUIS)
    f = {k: Image.new('RGBA', (N * len(G), N)) for k in ('lado', 'lado_cabelo', 'lado_cama', 'lado_pano')}
    for i, a in enumerate(G):
        for k, im in (('lado', pele(a)[0]), ('lado_cabelo', cabelo(a)), ('lado_cama', cama(a)), ('lado_pano', avental(a))): f[k].paste(Image.fromarray(im), (i * N, 0))
    for k in f: f[k].save(f'{A}/{k}.png')
    for k, im in (('frente', frente()[0]), ('frente_traqueia', traqueia()), ('frente_pano', gola())): Image.fromarray(im).save(f'{A}/{k}.png')
