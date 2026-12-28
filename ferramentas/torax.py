# O tórax das telas de exame, em camadas de 236x236: a pele (cinza-clara, que o jogo tinge com a cor de cada pessoa), o avental e as costelas, de frente e de costas.
# Os focos ficam nos mesmos pontos em todos os corpos; o que muda é o contorno e o caimento do pano. Quem lê os pontos são scripts/painel_ausculta.gd e painel_torax.gd.
import os
import numpy as np
from PIL import Image, ImageDraw
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte', 'torax'); N = 236; CX = 118
Y, X = np.mgrid[0:N, 0:N].astype(float)
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 - 0.47
h = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
INK = h('2a2438')
g = lambda x, y, a, b: np.exp(-((X - x) / a) ** 2 - ((Y - y) / b) ** 2) # um monte suave
E = lambda f: f(-1) + f(1) # os dois lados
def risco(pts, largo): # distância a uma linha quebrada, para sulcos e dobras
    d = np.full((N, N), 1e9)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        t = np.clip(((X - x0) * (x1 - x0) + (Y - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1); d = np.minimum(d, np.hypot(X - x0 - t * (x1 - x0), Y - y0 - t * (y1 - y0)))
    return np.exp(-(d / largo) ** 2)
def mascara(pts): m = Image.new('L', (N, N)); ImageDraw.Draw(m).polygon([tuple(p) for p in pts], fill=255); return np.array(m) > 0
def curva(pts, n=14): # passa pelos pontos, arredondando
    p = np.array([pts[0]] + list(pts) + [pts[-1]], float); s = []
    for i in range(1, len(p) - 2):
        for t in np.linspace(0, 1, n, endpoint=False): s.append(0.5 * (2 * p[i] + (p[i+1] - p[i-1]) * t + (2 * p[i-1] - 5 * p[i] + 4 * p[i+1] - p[i+2]) * t * t + (3 * p[i] - p[i-1] - 3 * p[i+1] + p[i+2]) * t ** 3))
    return [tuple(q) for q in s] + [tuple(p[-1])]
def espelha(pts): return pts + [(2 * CX - x, y) for x, y in reversed(pts)]
def pintar(luz, tons, m): # poucos tons, com a passagem pontilhada
    k = np.clip(np.round((luz + BAYER[Y.astype(int) % 4, X.astype(int) % 4] * 0.11) * (len(tons) - 1)), 0, len(tons) - 1).astype(int); o = np.zeros((N, N, 4), 'uint8'); o[..., :3] = np.array(tons)[k]; o[..., 3] = m * 255; return o
def contorno(o, m, cor=INK):
    f = np.zeros_like(m); f[1:] |= m[:-1]; f[:-1] |= m[1:]; f[:, 1:] |= m[:, :-1]; f[:, :-1] |= m[:, 1:]; o[f & ~m] = (*cor, 255); return o
CINZAS = [h(c) for c in ('8f8894', 'b1aab4', 'cfc9d0', 'e6e2e6', 'f6f4f5', 'ffffff')]
PANO = [h(c) for c in ('4d8a86', '6aa8a2', '88c0b9', 'a9d6cf', 'c6e8e2', 'e2f6f2')]
CORPOS = {'homem': dict(ombro=104, cintura=74, pescoco=25, musculo=1), 'mulher': dict(ombro=93, cintura=62, pescoco=20, seio=1), 'gestante': dict(ombro=94, cintura=78, pescoco=20, seio=1.15, barriga=1), 'crianca': dict(ombro=82, cintura=62, pescoco=18)}
def corpo(c):
    o, q, p = c['ombro'], c['cintura'], c['pescoco']
    lado = curva([(CX - p, 0), (CX - p + 1, 22), (CX - p - 4, 40), (CX - p - 26, 52), (CX - o + 10, 62), (CX - o, 78), (CX - o - 3, 110), (CX - o + 1, 236)]); m = mascara(espelha(lado))
    luz = 0.66 + 0.16 * g(CX - 40, 95, 60, 60) - 0.0011 * np.abs(X - CX) - 0.07 * (X > CX) * np.clip((X - CX) / 60, 0, 1) - 0.0006 * np.maximum(Y - 120, 0)
    luz -= 0.22 * np.clip((30 - Y) / 30, 0, 1) # sombra do queixo
    luz += E(lambda s: 0.20 * risco([(CX + s * 8, 58), (CX + s * 34, 52), (CX + s * 70, 57)], 2.6) - 0.17 * risco([(CX + s * 10, 64), (CX + s * 36, 59), (CX + s * 68, 64)], 3.4)) # clavículas
    luz -= 0.26 * g(CX, 56, 6, 5) # a fossa acima do esterno
    luz += E(lambda s: 0.10 * risco([(CX + s * (p - 2), 8), (CX + s * 6, 54)], 2.5) - 0.10 * risco([(CX + s * (p - 7), 8), (CX + s * 1, 52)], 2.5)) # músculos do pescoço
    luz -= 0.10 * risco([(CX, 68), (CX, 156)], 3.2) # o meio do esterno
    luz += E(lambda s: 0.05 * risco([(CX + s * 9, 70), (CX + s * 9, 150)], 4))
    for k in range(5): luz -= E(lambda s: 0.045 * risco([(CX + s * 14, 84 + k * 19), (CX + s * 44, 82 + k * 20), (CX + s * 80, 92 + k * 21)], 3)) # os espaços entre as costelas
    if c.get('musculo'): luz += E(lambda s: 0.08 * g(CX + s * 44, 104, 34, 26) - 0.12 * risco([(CX + s * 10, 136), (CX + s * 46, 140), (CX + s * 80, 122)], 4)); luz -= E(lambda s: 0.45 * g(CX + s * 52, 130, 5, 4))
    luz -= E(lambda s: 0.10 * risco([(CX + s * 6, 160), (CX + s * 30, 178), (CX + s * 56, 206)], 4)) # borda das costelas
    if c.get('barriga'): luz += 0.12 * g(CX - 14, 226, 60, 40)
    return contorno(pintar(0.62 + (luz - 0.62) * 1.45, CINZAS, m), m), m
def avental(c, m):
    o, s_ = c['ombro'], c.get('seio', 0); abre = curva([(CX - c['pescoco'] - 6, 40), (CX - 27, 60), (CX - 31, 90), (CX - 32, 126), (CX - 27, 160), (CX - 13, 190), (CX - 2, 206)])
    fora = curva([(CX - c['pescoco'] - 6, 40), (CX - c['pescoco'] - 28, 49), (CX - o + 8, 59), (CX - o - 6, 78), (CX - o - 9, 110), (CX - o - 6, 236)]); esq = mascara(abre + [(CX, 236)] + fora[::-1]); pano = esq | esq[:, ::-1]; pano[206:, CX - 3:CX + 4] = True
    luz = 0.60 + 0.12 * g(CX - 50, 90, 50, 60) - 0.10 * np.clip((X - CX) / 90, 0, 1)
    luz += 0.05 * np.sin(X * 0.33 + 2.2 * np.sin(Y / 47)) * np.clip((Y - 60) / 90, 0.2, 1) # pregas
    luz -= E(lambda s: 0.20 * risco([(CX + s * (o - 14), 66), (CX + s * (o - 20), 104), (CX + s * (o - 18), 236)], 3)) # a manga
    if s_: luz += E(lambda s: s_ * (0.17 * g(CX + s * 47 - 5, 128, 24, 24) - 0.22 * risco([(CX + s * 26, 150), (CX + s * 40, 160), (CX + s * 60, 160), (CX + s * 74, 148)], 5)))
    if c.get('barriga'): luz += 0.22 * g(CX - 16, 214, 50, 34) - 0.2 * E(lambda s: risco([(CX + s * 66, 180), (CX + s * 76, 236)], 8))
    else: luz -= 0.10 * risco([(CX, 206), (CX, 236)], 4)
    im = pintar(luz, PANO, pano)
    for y in range(8, N, 13): # estampa miúda
        for x in range(6 + (y // 13 % 2) * 7, N, 14):
            if pano[y, x] and pano[y, min(x + 1, N - 1)]: im[y, x, :3] = h('5f9f98')
    e = np.array(Image.fromarray((esq * 255).astype('uint8'))); im = contorno(im, pano); i2 = Image.fromarray(im); d = ImageDraw.Draw(i2)
    for s in (-1, 1): # viés e laços
        v = [(CX + s * (CX - x) * 1.0 + s * 2, y) for x, y in abre]; d.line(v, fill=h('4d8a86'), width=2); d.line([(x + s * 2, y) for x, y in v], fill=h('e2f6f2'))
    for y, ab in ((176, 21),): d.line([(CX - ab, y), (CX - 8, y + 5), (CX, y + 3), (CX + 8, y + 5), (CX + ab, y)], fill=h('4d8a86'), width=1); d.line([(CX - 1, y + 4), (CX - 9, y + 17)], fill=h('4d8a86'), width=2); d.line([(CX + 1, y + 4), (CX + 8, y + 19)], fill=h('4d8a86'), width=2); d.rectangle([CX - 2, y + 2, CX + 2, y + 6], fill=h('6aa8a2'), outline=h('2a2438'))
    return np.array(i2)
def costelas(): # referência: o esterno, as costelas e o número de cada espaço
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im); cor = (255, 253, 244, 150); beira = (42, 36, 56, 110)
    d.polygon([(CX - 9, 60), (CX + 9, 60), (CX + 7, 76), (CX + 8, 100), (CX + 7, 146), (CX, 162), (CX - 7, 146), (CX - 8, 100), (CX - 7, 76)], fill=cor, outline=beira); d.line([(CX - 8, 77), (CX + 8, 77)], fill=beira, width=2) # o ângulo de Louis, na segunda costela
    for k in range(6):
        for s in (-1, 1):
            y = 77 + k * 18.5; p = curva([(CX + s * 8, y), (CX + s * 40, y - 5 + k * 1.2), (CX + s * 74, y + 5 + k * 3), (CX + s * 88, y + 22 + k * 3)]); d.line(p, fill=beira, width=7); d.line(p, fill=cor, width=5)
    return im
def contorno_do_corpo(c):
    o, p = c['ombro'], c['pescoco']; return mascara(espelha(curva([(CX - p, 0), (CX - p + 1, 22), (CX - p - 4, 40), (CX - p - 26, 52), (CX - o + 10, 62), (CX - o, 78), (CX - o - 3, 110), (CX - o + 1, 236)])))
def costas(c): # quem se senta de costas e cruza os braços: as escápulas se afastam
    o, p = c['ombro'], c['pescoco']; m = contorno_do_corpo(c); q = c['cintura']
    luz = 0.66 + 0.15 * g(CX - 38, 84, 60, 60) - 0.0012 * np.abs(X - CX) - 0.07 * (X > CX) * np.clip((X - CX) / 60, 0, 1) - 0.0005 * np.maximum(Y - 130, 0)
    luz -= 0.20 * np.clip((22 - Y) / 22, 0, 1) # sombra do cabelo
    luz += E(lambda s: 0.12 * risco([(CX + s * 10, 20), (CX + s * 30, 50), (CX + s * 74, 58)], 9)) # trapézio
    luz -= 0.20 * risco([(CX, 40), (CX, 236)], 4) # o sulco da coluna
    for k in range(9): luz += 0.10 * g(CX, 50 + k * 20, 3, 4) # as vértebras
    luz += E(lambda s: 0.07 * risco([(CX + s * 11, 120), (CX + s * 14, 180), (CX + s * 12, 236)], 7)) # os músculos ao lado dela
    escapula = lambda s: [(CX + s * 40, 72), (CX + s * 38, 100), (CX + s * 50, 132)]
    luz += E(lambda s: 0.10 * g(CX + s * 58, 98, 22, 30) - 0.20 * risco(escapula(s), 3.2) + 0.12 * risco([(CX + s * 42, 74), (CX + s * 76, 66)], 3)) # a escápula e a espinha dela
    for k in range(4): luz -= E(lambda s: 0.05 * risco([(CX + s * 24, 128 + k * 17), (CX + s * 52, 136 + k * 17), (CX + s * 80, 132 + k * 16)], 3))
    luz -= E(lambda s: 0.12 * risco([(CX + s * (o - 20), 96), (CX + s * (o - 17), 150), (CX + s * (q + 6), 236)], 4)) # onde o braço encosta
    if c.get('musculo'): luz += E(lambda s: 0.07 * risco([(CX + s * 62, 130), (CX + s * 40, 190)], 10))
    return contorno(pintar(0.62 + (luz - 0.62) * 1.45, CINZAS, m), m), m
def baixado(c, topo): # o avental descido, cobrindo de topo (no meio e dos lados) para baixo
    m = contorno_do_corpo(c); o, s_ = c['ombro'], c.get('seio', 0); f = np.zeros((N, N), bool); f[:] = m; f[:, 1:] |= m[:, :-1]; f[:, :-1] |= m[:, 1:]
    borda = topo[0] + (topo[1] - topo[0]) * (np.abs(X - CX) / (o - 6)) ** 2; pano = f & (Y > borda)
    luz = 0.60 + 0.12 * g(CX - 50, topo[0] + 30, 50, 60) - 0.10 * np.clip((X - CX) / 90, 0, 1) + 0.06 * np.sin(X * 0.30 + 2.2 * np.sin(Y / 40))
    luz -= 0.16 * np.exp(-((Y - borda - 8) / 3) ** 2) # a sombra da barra dobrada
    if s_ and topo[0] < 150: luz += E(lambda s: s_ * (0.17 * g(CX + s * 47 - 5, 140, 24, 22) - 0.20 * risco([(CX + s * 26, 160), (CX + s * 40, 169), (CX + s * 60, 169), (CX + s * 74, 158)], 5)))
    if c.get('barriga') and topo[0] < 150: luz += 0.22 * g(CX - 16, 220, 50, 32)
    return contorno(pintar(luz, PANO, pano), pano)
def costelas_de_costas(): # a coluna, as costelas e o contorno das escápulas
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im); cor = (255, 253, 244, 150); beira = (42, 36, 56, 110)
    for k in range(9):
        for s in (-1, 1):
            y = 58 + k * 15.5; p = curva([(CX + s * 6, y), (CX + s * 34, y + 2), (CX + s * 64, y + 16), (CX + s * 84, y + 32)]); d.line(p, fill=beira, width=6); d.line(p, fill=cor, width=4)
    for k in range(13): d.rounded_rectangle((CX - 6, 44 + k * 15, CX + 6, 55 + k * 15), 3, fill=cor, outline=beira)
    for s in (-1, 1): d.line([(CX + s * x, y) for x, y in ((40, 70), (80, 60), (74, 92), (52, 134), (40, 104), (40, 70))], fill=(42, 36, 56, 190), width=2)
    return im
# ---------- as mãos de quem examina, de luva
L, S_, B = h('8fb8e6'), h('6a94c8'), h('c3dcf6')
def dedo(d, a, b, r): # um dedo é uma cápsula
    for k, cor in ((r + 1.4, INK), (r, L)): d.line([a, b], fill=cor, width=round(2 * k)); [d.ellipse((q[0] - k, q[1] - k, q[0] + k, q[1] + k), fill=cor) for q in (a, b)]
def mao(nome, tam, palma, dedos, giro=0): # palma: polígono; dedos: (de, até, raio)
    im = Image.new('RGBA', tam); d = ImageDraw.Draw(im)
    for a, b, r in dedos: dedo(d, a, b, r)
    d.polygon(palma, fill=L); d.line(palma + [palma[0]], fill=INK, width=1)
    for a, b, r in dedos: # emenda sem risco entre o dedo e a palma
        u = np.subtract(b, a) / (np.hypot(*np.subtract(b, a)) + 1e-6); d.line([tuple(np.subtract(a, u * 5)), tuple(np.add(a, u * 4))], fill=L, width=round(2 * r)); d.line([tuple(np.add(a, u * 5) + (-r + 1, 0)), tuple(np.subtract(b, u * 2) + (-r + 1, 0))], fill=B)
        d.line([tuple(np.add(b, -u * 9) + (-r + 1.5, 0)), tuple(np.add(b, -u * 9) + (r - 1.5, 0))], fill=S_)
    q = np.array(im); op = q[..., 3] > 0; sombra = op & (np.arange(tam[0])[None, :] > tam[0] * 0.6) & (np.all(q[..., :3] == L, -1)) & ((np.add.outer(np.arange(tam[1]), np.arange(tam[0])) % 2) == 0); q[sombra, :3] = S_
    Image.fromarray(q).save(f'{A}/{nome}.png')
def maos():
    mao('mao_aberta', (46, 62), [(8, 60), (7, 36), (12, 30), (34, 30), (38, 38), (36, 60)], [((13, 34), (9, 14), 3.6), ((20, 32), (18, 7), 3.8), ((27, 32), (27, 6), 3.8), ((33, 34), (36, 13), 3.4), ((10, 48), (1 + 4, 36), 3.8)])
    mao('mao_encostada', (74, 44), [(40, 6), (72, 2), (72, 42), (42, 34), (38, 20)], [((46, 11), (16, 7), 3.6), ((44, 19), (8, 18), 4.0), ((46, 28), (15, 30), 3.6), ((50, 35), (28, 40), 3.0)])
    mao('dedo_que_bate', (46, 60), [(16, 58), (12, 40), (16, 28), (38, 28), (42, 42), (38, 58)], [((20, 32), (15, 4), 4.0), ((28, 30), (28, 17), 3.7), ((35, 32), (37, 20), 3.4)])
if __name__ == '__main__':
    os.makedirs(A, exist_ok=True); maos()
    for n, c in CORPOS.items():
        pele, m = corpo(c); Image.fromarray(pele).save(f'{A}/{n}_pele.png'); Image.fromarray(avental(c, m)).save(f'{A}/{n}_avental.png')
        Image.fromarray(baixado(c, (110, 124) if n != 'homem' else (176, 186))).save(f'{A}/{n}_descido.png')
        r = costelas(); r.putalpha(Image.fromarray((np.array(r.getchannel('A')) * m).astype('uint8'))); r.save(f'{A}/{n}_costelas.png')
        if n == 'gestante': continue # as costas são iguais às das outras mulheres
        pele, m = costas(c); Image.fromarray(pele).save(f'{A}/{n}_costas.png'); Image.fromarray(baixado(c, (198, 204))).save(f'{A}/{n}_costas_pano.png')
        r = costelas_de_costas(); r.putalpha(Image.fromarray((np.array(r.getchannel('A')) * m).astype('uint8'))); r.save(f'{A}/{n}_costas_costelas.png')
