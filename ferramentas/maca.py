# A maca e a cortina que a separa do consultório, com os sons delas, e as peças do estetoscópio na tela de ausculta.
import os
import wave
import numpy as np
from PIL import Image, ImageDraw
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte'); rng = np.random.default_rng(4)
h = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4)) + (255,)
def cortina(): # pregas verticais, ilhoses em cima e barra embaixo; ao abrir, a mesma figura se espreme
    W, H = 96, 128; tons = [h(c) for c in ('3f7f86', '5b9fa2', '7fbdb9', 'a3d6cd', 'c9ece2')]; im = Image.new('RGBA', (W, H)); p = im.load()
    for x in range(W):
        f = 0.5 + 0.5 * np.sin(x / W * 2 * np.pi * 8 + 0.5 * np.sin(x * 0.9))
        for y in range(H):
            v = f + 0.10 * np.sin(y / 23 + x / 7) + ((x + y) % 2) * 0.10 - 0.10 * (y > 96); p[x, y] = tons[int(np.clip(v * 5, 0, 4))]
    d = ImageDraw.Draw(im); d.rectangle((0, 0, W, 4), fill=h('e8f4ee')); d.line((0, 5, W, 5), fill=h('3f7f86')); d.rectangle((0, H - 5, W, H), fill=h('3f7f86'))
    for x in range(6, W, 12): d.rectangle((x, 1, x + 2, 3), fill=h('98a3b3'))
    im.save(A + '/cortina.png')
def lencol(): # papel descartável, com vincos
    W, H = 48, 96; im = Image.new('RGBA', (W, H), h('f7f6f0')); d = ImageDraw.Draw(im)
    for _ in range(26): x, y = rng.integers(0, W), rng.integers(0, H); a = rng.integers(5, 16); d.line((x, y, x + a, y + rng.integers(-4, 5)), fill=h(rng.choice(['e2e0da', 'ffffff', 'd6d6d6'])))
    for y in range(11, H, 24): d.line((0, y, W, y), fill=h('dcdad4'))
    d.line((0, 0, 0, H), fill=h('c9c7c4')); d.line((W - 1, 0, W - 1, H), fill=h('c9c7c4')); im.save(A + '/lencol.png')
def peca(nome, raio, aro, membrana, brilho, miolo=None): # vista de cima, encostada na pele
    N = 30; im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im); c = 15; e = lambda r, cor: d.ellipse((c - r, c - r, c + r - 1, c + r - 1), fill=h(cor))
    e(raio + 1, '2a2438'); e(raio, aro); e(raio - 2, membrana)
    if miolo: e(raio - 5, miolo); e(raio - 7, membrana)
    d.arc((c - raio + 1, c - raio + 1, c + raio - 2, c + raio - 2), 190, 280, fill=h(brilho)); d.rectangle((c - 2, c - 2, c + 1, c + 1), fill=h('6a7590')); d.point((c - 1, c - 2), fill=h('ffffff')); im.save(f'{A}/torax/{nome}.png')
def dedos(): # dois dedos de luva no pulso do pescoço
    im = Image.new('RGBA', (74, 40)); d = ImageDraw.Draw(im); L, S, I = h('8fb8e6'), h('6a94c8'), h('2a2438')
    for y, x in ((9, 4), (18, 1)):
        d.rounded_rectangle((x, y, 46, y + 9), 4, fill=L, outline=I); d.line((x + 4, y + 7, 44, y + 7), fill=S); d.line((x + 3, y + 2, x + 9, y + 2), fill=h('c3dcf6'))
    d.polygon([(38, 6), (74, 0), (74, 40), (44, 34), (36, 26)], fill=L, outline=I); d.polygon([(40, 28), (74, 32), (74, 39), (45, 33)], fill=S); d.rectangle((37, 10, 44, 25), fill=L); d.line((44, 18, 56, 20), fill=S); im.save(A + '/torax/dedos.png')
def som(nome, dura, faixa, pulsos, pico): # pano e trilho: ruído filtrado que passa aos trancos; pulsos: (instante, largura, força)
    T = 22050; n = int(T * dura); t = np.arange(n) / T; f = np.fft.rfftfreq(n, 1 / T)
    x = np.fft.irfft(np.fft.rfft(rng.normal(size=n)) / (1 + (faixa[0] / np.maximum(f, 1)) ** 4) / (1 + (f / faixa[1]) ** 4), n)
    x = x * sum(a * np.exp(-((t - q) / l) ** 2) for q, l, a in pulsos); x = x / np.abs(x).max() * pico
    with wave.open(f'{A}/sons/{nome}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(T); w.writeframes((x * 32767).astype('<i2').tobytes())
def sons():
    som('cortina', 0.9, (900, 5200), [(0.40, 0.26, 0.7)] + [(0.10 + 0.075 * k, 0.012, 1.0) for k in range(9)], 0.3) # os ilhoses correm no trilho
    som('roupa', 1.4, (500, 2600), [(q, 0.09, a) for q, a in ((0.15, 0.7), (0.42, 1.0), (0.75, 0.6), (1.05, 0.9))], 0.22)
    som('lencol', 0.6, (1400, 6000), [(0.12, 0.05, 1.0), (0.26, 0.07, 0.7), (0.42, 0.05, 0.4)], 0.22) # o papel amassa
if __name__ == '__main__':
    os.makedirs(A + '/torax', exist_ok=True); cortina(); lencol(); dedos(); sons()
    peca('diafragma', 13, 'c9d0d6', 'eef1f3', 'ffffff'); peca('campanula', 9, '98a3b3', '5a6478', 'e8edf2', '3d3a55'); peca('apertada', 10, '98a3b3', '5a6478', 'e8edf2', '2a2438')
