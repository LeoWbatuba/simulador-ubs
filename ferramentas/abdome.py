# A barriga da tela de exame, em camadas de 236x236: a pele (cinza-clara, que o jogo tinge), o pano e os ossos. Vista de cima, com a cabeça para o alto da tela.
# Também desenha as costas embaixo, onde ficam os rins, e as mãos que apertam. Os lugares são os mesmos em todos os corpos; quem os lê é scripts/painel_abdome.gd.
import os
import numpy as np
from PIL import Image, ImageDraw
import torax as TX
from torax import N, CX, X, Y, g, E, risco, mascara, curva, espelha, pintar, contorno, h, CINZAS, PANO, INK
A = os.path.join(TX.A, '..', 'abdome')
XIFOIDE, UMBIGO, PUBIS = 62, 142, 214
# meia largura em cada altura: tórax baixo, cintura, quadril
CORPOS = {'homem': dict(peito=92, cintura=80, quadril=82, musculo=1), 'mulher': dict(peito=80, cintura=68, quadril=88), 'crianca': dict(peito=74, cintura=66, quadril=68)}
FORMAS = {'plana': {}, 'grande': dict(cresce=20, domo=.16), 'distendida': dict(cresce=16, domo=.20, esticada=1), 'utero': dict(cresce=8, domo=.10, utero=UMBIGO), 'utero_menor': dict(cresce=3, domo=.05, utero=UMBIGO + 26),
    'bexiga': dict(bola=182), 'ascite': dict(cresce=22, domo=.17, esticada=1, saltado=1)}
rebordo = lambda dx: XIFOIDE + 0.83 * np.abs(dx) # onde acaba a costela
def lados(c, f):
    p, q, r, k = c['peito'], c['cintura'], c['quadril'], f.get('cresce', 0); return curva([(CX - p, 0), (CX - p + 2, 40), (CX - p - (k > 9) * 2, 74), (CX - q - k, 122), (CX - q - k * .95, 150), (CX - r - k * .3, 186), (CX - r - 3, 236)])
def barriga(c, f):
    m = mascara(espelha(lados(c, f))); domo = f.get('domo', 0); meia = c['cintura'] + f.get('cresce', 0)
    luz = 0.66 + 0.10 * g(CX - 34, 110, 70, 70) - 0.0012 * np.abs(X - CX) - 0.07 * (X > CX) * np.clip((X - CX) / 60, 0, 1)
    borda = np.abs(X - CX) / meia; luz -= 0.26 * np.clip(borda - 0.72, 0, 1) # vira para os lados
    luz += E(lambda s: 0.12 * risco([(CX + s * 5, XIFOIDE + 1), (CX + s * 30, rebordo(30) - 3), (CX + s * 62, rebordo(62) - 3), (CX + s * 80, rebordo(80))], 4) - 0.15 * risco([(CX + s * 4, XIFOIDE + 8), (CX + s * 30, rebordo(30) + 5), (CX + s * 62, rebordo(62) + 5), (CX + s * 80, rebordo(80) + 8)], 5)) * (1 if domo < .1 else .45)
    for k in range(3): luz -= E(lambda s: 0.045 * risco([(CX + s * 20, 38 + k * 17), (CX + s * 52, 46 + k * 19), (CX + s * 78, 62 + k * 20)], 3)) # espaços entre as costelas
    luz -= 0.09 * risco([(CX, XIFOIDE + 6), (CX, UMBIGO - 8)], 3) * (1 if domo < .1 else .3)
    if domo: # a barriga que sobe, com a luz em cima e a sombra em volta
        r = np.hypot((X - CX) / (meia * .92), (Y - (UMBIGO + 2)) / 74); luz += domo * np.clip(1 - r, 0, 1) - 0.13 * np.exp(-((r - 1.02) / .10) ** 2) + 0.10 * g(CX - 28, UMBIGO - 34, 24, 16)
        if f.get('esticada'): luz += 0.22 * g(CX - 26, UMBIGO - 32, 11, 7) # pele esticada brilha
        if f.get('utero'): u = np.hypot((X - CX) / 52, (Y - (f['utero'] + 46)) / 50); luz += 0.13 * np.clip(1 - u, 0, 1) - 0.10 * np.exp(-((u - 1) / .09) ** 2) * (Y < f['utero'] + 60)
    else: luz += E(lambda s: (0.05 if c.get('musculo') else 0.025) * risco([(CX + s * 22, 104), (CX + s * 24, 190)], 9) - 0.05 * risco([(CX + s * 42, 112), (CX + s * 40, 192)], 4)) # os retos
    luz -= E(lambda s: 0.16 * risco([(CX + s * 78, 176), (CX + s * 52, 198), (CX + s * 24, 216)], 4) - 0.10 * g(CX + s * 74, 172, 12, 8)) # a virilha e o osso do quadril
    if f.get('bola'): u = np.hypot((X - CX) / 40, (Y - f['bola']) / 30); luz += 0.17 * np.clip(1 - u, 0, 1) - 0.11 * np.exp(-((u - 1) / .10) ** 2) * (Y < f['bola'] + 12) + 0.06 * g(CX - 12, f['bola'] - 10, 10, 6) # a bexiga cheia empurra a pele embaixo do umbigo
    if f.get('saltado'): luz += 0.30 * g(CX - 2, UMBIGO - 2, 6, 6) - 0.30 * risco([(CX - 7, UMBIGO + 3), (CX - 3, UMBIGO + 8), (CX + 4, UMBIGO + 8), (CX + 8, UMBIGO + 2)], 2.4) # o líquido empurra o umbigo para fora
    elif domo < .15: luz -= 0.36 * g(CX, UMBIGO, 4.2, 5.5); luz += 0.16 * g(CX, UMBIGO + 7, 6, 2.5) - 0.12 * risco([(CX - 5, UMBIGO - 5), (CX + 5, UMBIGO - 5)], 2)
    elif f.get('esticada'): luz += 0.14 * g(CX - 1, UMBIGO - 1, 5, 5) - 0.24 * risco([(CX - 5, UMBIGO + 5), (CX, UMBIGO + 7), (CX + 6, UMBIGO + 4)], 1.8) # o umbigo aplainado
    else: luz -= 0.34 * risco([(CX - 6, UMBIGO), (CX, UMBIGO + 3), (CX + 6, UMBIGO)], 2.6) # fundo e de lado a lado
    if f.get('utero'): luz -= 0.07 * risco([(CX, UMBIGO + 10), (CX, 210)], 1.6) # a linha escura da gestação
    return contorno(pintar(0.62 + (luz - 0.62) * 1.4, CINZAS, m), m), m
def pano(m, alto, baixo): # o avental dobrado em cima e o lençol embaixo
    f = m.copy(); f[:, 1:] |= m[:, :-1]; f[:, :-1] |= m[:, 1:]; b1 = alto + 5 * np.abs((X - CX) / 90) ** 2; b2 = baixo - 7 * np.abs((X - CX) / 90) ** 2; largo = np.zeros((N, N), bool); largo[:, 8:N - 8] = True
    cima, lencol = f & (Y < b1), largo & (Y > b2)
    luz = 0.62 + 0.06 * np.sin(X * .30 + 2.2 * np.sin(Y / 12)) - 0.10 * np.clip((X - CX) / 90, 0, 1) - 0.18 * np.exp(-((Y - b1 + 7) / 2.5) ** 2) + 0.10 * np.exp(-((Y - b1 + 3) / 2) ** 2)
    o = pintar(luz, PANO, cima); luz = 0.70 + 0.05 * np.sin(X * .16 + 1.5 * np.sin(Y / 9)) - 0.20 * np.exp(-((Y - b2 - 7) / 2.5) ** 2) - 0.08 * np.clip((X - CX) / 90, 0, 1)
    l = pintar(luz, [h(c) for c in ('8d9bb5', 'aab6cc', 'c5cfdf', 'dde4ee', 'f1f4f9')], lencol); o[lencol] = l[lencol]; return contorno(contorno(o, cima), lencol)
def ossos(): # o que a mão usa de referência: esterno, últimas costelas, a crista do quadril e o púbis
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im); cor = (255, 253, 244, 150); beira = (42, 36, 56, 110)
    d.polygon([(CX - 7, 20), (CX + 7, 20), (CX + 7, 46), (CX + 3, 52), (CX, XIFOIDE), (CX - 3, 52), (CX - 7, 46)], fill=cor, outline=beira)
    for s in (-1, 1):
        for k in range(4): p = curva([(CX + s * (8 + k * 8), 34 + k * 10 - (k > 1) * 1), (CX + s * (38 + k * 6), 36 + k * 17), (CX + s * 74, 58 + k * 17), (CX + s * 86, 78 + k * 16)]); d.line(p, fill=beira, width=7); d.line(p, fill=cor, width=5)
        q = curva([(CX + s * 88, 186), (CX + s * 82, 166), (CX + s * 70, 168), (CX + s * 62, 186)]); d.line(q, fill=beira, width=8); d.line(q, fill=cor, width=6)
    d.rounded_rectangle((CX - 20, PUBIS - 4, CX + 20, PUBIS + 6), 4, fill=cor, outline=beira); return im
def costas(c): # das pontas das escápulas ao quadril
    m = mascara(espelha(lados(c, {}))); luz = 0.66 + 0.12 * g(CX - 38, 90, 60, 80) - 0.0012 * np.abs(X - CX) - 0.07 * (X > CX) * np.clip((X - CX) / 60, 0, 1) - 0.20 * np.clip(np.abs(X - CX) / c['cintura'] - 0.74, 0, 1)
    luz -= 0.22 * risco([(CX, 0), (CX, 186)], 4)
    for k in range(10): luz += 0.10 * g(CX, 8 + k * 19, 3, 4)
    luz += E(lambda s: 0.10 * risco([(CX + s * 15, 10), (CX + s * 17, 120), (CX + s * 13, 180)], 8) - 0.09 * risco([(CX + s * 31, 40), (CX + s * 32, 150)], 4)) # os músculos ao lado da coluna
    luz += E(lambda s: 0.09 * risco([(CX + s * 30, 96), (CX + s * 56, 104), (CX + s * 78, 92)], 3) - 0.12 * risco([(CX + s * 28, 103), (CX + s * 56, 112), (CX + s * 80, 99)], 4)) # a última costela
    for k in range(3): luz -= E(lambda s: 0.045 * risco([(CX + s * 28, 30 + k * 20), (CX + s * 56, 40 + k * 20), (CX + s * 82, 32 + k * 20)], 3))
    luz -= E(lambda s: 0.24 * g(CX + s * 17, 178, 4.5, 4) + 0.10 * risco([(CX + s * 34, 160), (CX + s * 74, 164)], 5)); luz += E(lambda s: 0.10 * g(CX + s * 44, 212, 34, 26)) # as covinhas e o alto das nádegas
    return contorno(pintar(0.62 + (luz - 0.62) * 1.4, CINZAS, m), m), m
def ossos_das_costas():
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im); cor = (255, 253, 244, 150); beira = (42, 36, 56, 110)
    for k in range(5):
        for s in (-1, 1): p = curva([(CX + s * 6, 12 + k * 18), (CX + s * 34, 20 + k * 18), (CX + s * (74 if k < 4 else 58), 34 + k * 18 - (k == 4) * 4)]); d.line(p, fill=beira, width=6); d.line(p, fill=cor, width=4)
    for k in range(10): d.rounded_rectangle((CX - 6, 4 + k * 18, CX + 6, 17 + k * 18), 3, fill=cor, outline=beira)
    for s in (-1, 1): q = curva([(CX + s * 14, 186), (CX + s * 38, 164), (CX + s * 70, 168), (CX + s * 82, 186)]); d.line(q, fill=beira, width=8); d.line(q, fill=cor, width=6)
    return im
def corta(im, m): im = im if isinstance(im, Image.Image) else Image.fromarray(im); im.putalpha(Image.fromarray((np.array(im.getchannel('A')) * m).astype('uint8'))); return im
def maos(): # de luva, como as do exame do pulmão
    guarda, TX.A = TX.A, A
    TX.mao('mao_que_aperta', (54, 60), [(12, 58), (8, 40), (10, 28), (40, 28), (45, 40), (42, 58)], [((15, 32), (11, 9), 4.2), ((23, 30), (21, 4), 4.4), ((31, 30), (31, 5), 4.4), ((38, 32), (40, 13), 3.8), ((12, 46), (6, 30), 4.2)])
    TX.mao('punho', (48, 52), [(12, 50), (10, 36), (8, 22), (14, 12), (36, 11), (42, 22), (40, 36), (36, 50)], [((14, 16), (14, 22), 4.6), ((22, 14), (22, 21), 4.8), ((30, 14), (30, 21), 4.8), ((37, 16), (37, 21), 4.2), ((14, 32), (28, 29), 4.2)]); TX.A = guarda
if __name__ == '__main__':
    os.makedirs(A, exist_ok=True); maos()
    for n, c in CORPOS.items():
        for k, f in FORMAS.items():
            if 'utero' in k and n != 'mulher' or n == 'crianca' and k != 'plana': continue
            pele, m = barriga(c, f); Image.fromarray(pele).save(f'{A}/{n}_{k}_pele.png'); Image.fromarray(pano(m, 22, 208)).save(f'{A}/{n}_{k}_pano.png'); corta(ossos(), m).save(f'{A}/{n}_{k}_ossos.png')
        pele, m = costas(c); Image.fromarray(pele).save(f'{A}/{n}_costas.png'); Image.fromarray(pano(m, 10, 190)).save(f'{A}/{n}_costas_pano.png'); corta(ossos_das_costas(), m).save(f'{A}/{n}_costas_ossos.png')
