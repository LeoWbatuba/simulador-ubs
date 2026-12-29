# A tela das mãos, em camadas de 236x236: o colo visto de frente, a mão estendida, a mão que descansa na coxa, a mão que aponta e o seu dedo.
# Desenha a mão direita da pessoa, que fica à esquerda de quem olha; a outra é o espelho. Os lugares são lidos por scripts/painel_maos.gd.
import os
import numpy as np
from PIL import Image, ImageDraw
import torax as TX
from torax import N, X, Y, mascara, curva, pintar, contorno, h, CINZAS, INK
from reflexos import Plano, tubo, LUVA, SOMBRA, BRILHO
A = os.path.join(TX.A, '..', 'maos')
P = Plano(X, Y)
def junta(*q):
    b = Image.new('RGBA', (N, N))
    for i in q: b = Image.alpha_composite(b, Image.fromarray(i) if isinstance(i, np.ndarray) else i)
    return b
def pele(m, luz): return contorno(pintar(0.62 + (luz - 0.62) * 1.4, CINZAS, m), m)
def dedo(pts, largos, luz=0.70, unha=True): # da junta até a ponta: a luz vem da esquerda e de cima
    m = tubo(pts, largos); c = curva(pts, 10); r = largos[0]; esq = [(x - r * .4, y) for x, y in c]; dir_ = [(x + r * .75, y) for x, y in c]
    l = luz + 0.12 * P.risco(esq[::3], r * .45) - 0.20 * P.risco(dir_[::3], r * .5)
    for t in (.40, .70): # as dobras de cada junta
        i = int(t * (len(c) - 1)); (x, y), (a, b) = c[i], c[min(i + 2, len(c) - 1)]; n = np.array((-(b - y), a - x)); n = n / (np.hypot(*n) + 1e-6) * r * .7
        l = l - 0.16 * P.risco([(x - n[0], y - n[1]), (x + n[0], y + n[1])], 1.3) + 0.08 * P.g(x - 1, y - 4, r * .6, 2.4)
    o = pele(m, l)
    if unha:
        (a, b), (x, y) = c[-5], c[-1]; v = np.array((x - a, y - b)); v = v / (np.hypot(*v) + 1e-6); q = np.array((x, y)) - v * largos[-1] * .1; lado = (X - q[0]) * -v[1] + (Y - q[1]) * v[0]; longo = (X - q[0]) * v[0] + (Y - q[1]) * v[1]
        e = (lado / (largos[-1] * .62)) ** 2 + (longo / (largos[-1] * .95)) ** 2; u = e < 1; o[u, :3] = np.where((longo[u] > largos[-1] * .55)[:, None], CINZAS[5], CINZAS[4]); o[(e >= 1) & (e < 1.55) & m, :3] = CINZAS[1]
    return o
# ---------- a mão estendida, com os dedos abertos: vem do ombro, por cima, na direção de quem olha
def estendida():
    braco = tubo([(34, -14), (44, 24), (57, 66), (60, 84)], [20, 18, 13, 13]); palma = mascara(curva([(47, 78), (40, 100), (33, 118), (36, 130), (50, 137), (66, 139), (80, 134), (87, 120), (82, 100), (74, 80)]))
    m = braco | palma; l = 0.70 + 0.10 * P.risco([(30, -10), (40, 26), (54, 72)], 6) - 0.16 * P.risco([(54, -10), (64, 26), (71, 66)], 6) + 0.05 * P.g(58, 104, 18, 20) - 0.12 * P.g(82, 112, 7, 20)
    for a, b in (((62, 92), (77, 126)), ((60, 92), (64, 130)), ((57, 92), (51, 128)), ((55, 92), (41, 120))): l += 0.10 * P.risco([a, b], 1.8) - 0.05 * P.risco([(a[0] + 4, a[1]), (b[0] + 4, b[1])], 2)
    for x, y in ((78, 128), (65, 132), (51, 130), (40, 122)): l += 0.10 * P.g(x - 1, y - 1, 5, 4) - 0.09 * P.g(x + 3, y + 5, 5, 3) # os nós dos dedos
    l -= 0.10 * P.risco([(50, 82), (60, 85), (71, 82)], 1.8)
    dedos = [dedo([(39, 122), (31, 146), (25, 168)], [8, 7, 5.6], .68), dedo([(51, 128), (47, 156), (45, 186)], [8.6, 7.6, 6], .70), dedo([(65, 130), (67, 160), (69, 192)], [8.8, 7.8, 6.2], .71), dedo([(78, 126), (86, 152), (93, 178)], [8.6, 7.6, 6], .70)]
    polegar = dedo([(78, 100), (95, 116), (106, 134)], [10, 8.4, 6.6], .69)
    return junta(*dedos, polegar, pele(m, l))
# ---------- descansando na coxa, os dedos meio dobrados; o polegar e o indicador vêm à parte, que são os que rolam
def no_colo():
    braco = tubo([(-26, 6), (12, 64), (48, 112), (58, 122)], [21, 18, 13, 13]); palma = mascara(curva([(46, 112), (41, 134), (42, 152), (54, 162), (70, 164), (84, 158), (92, 142), (86, 124), (70, 108)]))
    m = braco | palma; l = 0.69 + 0.10 * P.risco([(-28, 0), (6, 60), (42, 106)], 6) - 0.15 * P.risco([(0, 12), (32, 62), (64, 104)], 6) + 0.06 * P.g(62, 134, 18, 16) - 0.10 * P.g(86, 142, 7, 16)
    for a, b in (((66, 124), (84, 152)), ((63, 124), (72, 157)), ((59, 124), (58, 156)), ((56, 124), (47, 148))): l += 0.09 * P.risco([a, b], 1.8)
    for x, y in ((84, 153), (71, 158), (58, 157), (47, 149)): l += 0.10 * P.g(x - 1, y - 1, 5, 4) - 0.09 * P.g(x + 3, y + 5, 5, 3)
    dedos = [dedo([(46, 150), (40, 168), (43, 182)], [8, 7.2, 6], .64), dedo([(58, 156), (54, 178), (58, 194)], [8.6, 7.6, 6.2], .67), dedo([(71, 157), (71, 180), (75, 196)], [8.8, 7.8, 6.4], .69)]
    return junta(*dedos, pele(m, l))
def rola(): # polegar e indicador
    return junta(dedo([(84, 152), (90, 172), (90, 188)], [8.4, 7.6, 6.2], .70), dedo([(85, 130), (102, 148), (100, 168)], [10, 8.2, 6.6], .71))
# ---------- apontando: a ponta do indicador é o lugar que o jogo segue
PONTA = (118, 170)
def aponta():
    braco = tubo([(88, -20), (94, 20), (101, 62), (104, 82)], [21, 18, 13, 13]); palma = mascara(curva([(91, 74), (88, 94), (90, 110), (100, 118), (114, 118), (126, 108), (128, 92), (118, 74)]))
    m = braco | palma; l = 0.70 + 0.10 * P.risco([(82, -16), (88, 22), (97, 72)], 6) - 0.16 * P.risco([(106, -16), (112, 22), (115, 62)], 6) + 0.05 * P.g(106, 94, 14, 16) - 0.10 * P.g(124, 98, 6, 14)
    for a, b in (((108, 84), (116, 112)), ((104, 84), (106, 114)), ((100, 84), (96, 110))): l += 0.09 * P.risco([a, b], 1.8)
    dobrados = [dedo([(94, 106), (92, 122), (98, 128)], [8, 7.4, 6.6], .62, False), dedo([(104, 112), (103, 128), (109, 133)], [8.4, 7.8, 7], .64, False)]
    return junta(dedo([(117, 108), (118, 140), PONTA], [8.6, 7.6, 6], .72), *dobrados, dedo([(122, 94), (126, 114), (116, 126)], [9.4, 8, 6.6], .68), pele(m, l))
# ---------- o colo: a roupa de cima, a cadeira e as coxas; a calça vem em cinza, e o jogo põe a cor da pessoa
def fundo():
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im); d.rectangle((0, 0, N, N), fill=h('6d8f8a')); d.rectangle((0, 150, N, N), fill=h('b9a98c'))
    for x in range(-40, N, 46): d.line((x + 20, 150, x - 12, N), fill=h('a59577'))
    d.line((0, 150, N, 150), fill=h('5a7672'), width=3); d.rounded_rectangle((18, 74, 217, 156), 8, fill=h('3a5f86'), outline=INK); d.line((24, 78, 212, 78), fill=h('5f8ab8'), width=2); return im
def calca():
    p = curva([(22, 70), (14, 110), (18, 160), (30, 206), (34, 246)]) + curva([(98, 246), (104, 200), (112, 150), (116, 100), (116, 62)]); a = mascara(p); b = mascara([(236 - x, y) for x, y in p]); m = a | b; l = 0.64 + 0 * X
    for s in (0, 1):
        q = Plano(236 - X if s else X, Y); l += 0.14 * q.risco([(48, 84), (50, 140), (58, 200)], 16) * (1 if s == 0 else .7) - 0.16 * q.risco([(108, 100), (102, 170), (92, 236)], 9) - 0.08 * q.risco([(24, 110), (32, 180)], 6) + 0.05 * q.risco([(70, 96), (86, 118)], 4) - 0.06 * q.risco([(66, 104), (84, 128)], 3)
    l -= 0.30 * P.risco([(118, 66), (118, 236)], 3); return contorno(pintar(l, CINZAS, m), m)
def tronco():
    m = mascara(curva([(34, -6), (28, 30), (22, 66), (30, 84), (70, 92), (118, 94), (166, 92), (206, 84), (214, 66), (208, 30), (202, -6)])); l = 0.66 + 0.08 * P.g(86, 20, 50, 60) - 0.12 * np.clip((Y - 70) / 24, 0, 1) - 0.10 * np.clip((X - 140) / 80, 0, 1)
    for a in ([(60, 86), (92, 70), (118, 72)], [(176, 86), (146, 68), (120, 72)], [(44, 60), (80, 52)], [(192, 58), (160, 50)]): l += 0.06 * P.risco([(x, y - 3) for x, y in a], 2.4) - 0.09 * P.risco(a, 2.4)
    return contorno(pintar(l, CINZAS, m), m)
# ---------- o seu dedo, de luva, vindo de baixo: a ponta fica no alto, no meio
def alvo():
    im = Image.new('RGBA', (60, 110)); d = ImageDraw.Draw(im); d.polygon([(8, 66), (20, 56), (44, 56), (54, 68), (54, 112), (8, 112)], fill=LUVA, outline=INK)
    d.rounded_rectangle((21, 2, 37, 66), 8, fill=LUVA, outline=INK); d.line((25, 10, 25, 60), fill=BRILHO, width=2); d.line((34, 12, 34, 62), fill=SOMBRA, width=2); d.line((24, 34, 34, 34), fill=SOMBRA)
    for i, x in enumerate((40, 48)): d.rounded_rectangle((x - 5, 58 + i * 5, x + 5, 86), 5, fill=LUVA, outline=INK)
    d.rounded_rectangle((7, 62, 22, 78), 7, fill=LUVA, outline=INK); d.line((12, 96, 50, 96), fill=SOMBRA, width=2); return im
if __name__ == '__main__':
    os.makedirs(A, exist_ok=True)
    for nome, im in dict(fundo=fundo(), calca=Image.fromarray(calca()), tronco=Image.fromarray(tronco()), estendida=estendida(), colo=no_colo(), rola=rola(), aponta=aponta(), alvo=alvo()).items(): im.save(f'{A}/{nome}.png')
