# As peças com que o jogo monta o que se ouve no coração: bulhas, estalos e a textura de cada sopro.
# Quem põe cada peça no tempo, no lugar e com a força certa é scripts/coracao.gd. Tudo é sintetizado aqui; nada é gravação de alguém.
# As bulhas reais são graves, quase todas abaixo de 150 Hz. As partes mais agudas estão aqui para saírem também em alto-falante pequeno.
import os
import wave
import numpy as np
T = 22050
SAIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte', 'sons', 'coracao')
rng = np.random.default_rng(12)

def gravar(nome, x, pico, pasta=SAIDA):
    x = x / np.abs(x).max() * pico
    with wave.open(os.path.join(pasta, nome + '.wav'), 'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(T); f.writeframes((x * 32767).astype('<i2').tobytes())

def filtrar(x, baixo, alto): # passa-faixa no espectro, com bordas suaves
    f = np.fft.rfftfreq(len(x), 1 / T)
    return np.fft.irfft(np.fft.rfft(x) / (1 + (baixo / np.maximum(f, 1)) ** 6) / (1 + (f / alto) ** 6), len(x))

def bulha(nome, dura, ataque, *partes): # partes: (frequência, força, queda por segundo)
    t = np.arange(int(T * dura)) / T
    x = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * q) for f, a, q in partes)
    gravar(nome, x * np.minimum(1, t / ataque) * np.minimum(1, (dura - t) / 0.02), 0.95)

def laco(x): # emenda o fim no começo, para tocar em volta
    k = int(T * 0.12); r = np.linspace(0, 1, k); return np.concatenate([x[:k] * np.sqrt(r) + x[-k:] * np.sqrt(1 - r), x[k:-k]])

def sopro(nome, x, rms=0.2): # todos com a mesma força média, para o grau do sopro valer o mesmo em qualquer textura
    x = laco(x); x = x / np.sqrt(np.mean(x ** 2)) * rms; gravar(nome, x, min(0.98, np.abs(x).max()))

ruido = lambda n: rng.normal(size=n)
def ondula(n, vezes, fundo): # sobe e desce ao acaso, tantas vezes por segundo
    k = max(3, int(n / T * vezes)); return fundo + (1 - fundo) * np.interp(np.arange(n), np.linspace(0, n, k), rng.uniform(0, 1, k))

if __name__ == '__main__':
    os.makedirs(SAIDA, exist_ok=True)
    bulha('b1', 0.17, 0.008, (48, 0.8, 24), (78, 1.0, 30), (132, 0.6, 40), (215, 0.28, 60))         # mais longa e mais grave
    bulha('b2', 0.11, 0.003, (72, 0.6, 40), (118, 1.0, 46), (190, 0.75, 60), (310, 0.35, 85))       # mais curta e mais seca
    bulha('b3', 0.13, 0.02, (42, 1.0, 26), (66, 0.7, 30), (104, 0.25, 40))                          # um baque surdo
    bulha('b4', 0.11, 0.022, (46, 1.0, 30), (72, 0.7, 36), (112, 0.25, 48))
    bulha('estalo', 0.045, 0.001, (230, 0.6, 90), (420, 1.0, 120), (760, 0.6, 170))                 # clique e estalido: secos e agudos
    n = int(T * 2.4); t = np.arange(n) / T
    sopro('suave', filtrar(ruido(n), 90, 240) * ondula(n, 18, 0.75))
    sopro('rude', (filtrar(ruido(n), 80, 420) + 0.5 * filtrar(ruido(n), 160, 300)) * ondula(n, 60, 0.35))
    fase = 2 * np.pi * np.cumsum(124 + 5 * np.sin(2 * np.pi * 6 * t)) / T                            # corda que vibra
    sopro('musical', sum(a * np.sin(k * fase) for k, a in ((1, 1.0), (2, 0.55), (3, 0.22))) * ondula(n, 25, 0.7) + 0.25 * filtrar(ruido(n), 100, 260))
    sopro('soprado', filtrar(ruido(n), 210, 620) * ondula(n, 14, 0.85))
    sopro('suspiro', filtrar(ruido(n), 330, 950) * ondula(n, 10, 0.85))
    sopro('ruflar', filtrar(ruido(n), 38, 95) * (0.45 + 0.55 * np.abs(np.sin(2 * np.pi * 13 * t))) * ondula(n, 30, 0.6))
    sopro('maquina', filtrar(ruido(n), 90, 520) * (0.6 + 0.4 * np.sin(2 * np.pi * 21 * t)) * ondula(n, 40, 0.5))
    grao = np.zeros(n)
    for i in rng.integers(0, n - 200, 520): grao[i:i + 200] += rng.uniform(0.3, 1) * rng.normal(size=200) * np.exp(-np.arange(200) / 45)
    sopro('couro', filtrar(grao, 170, 800))                                                          # o atrito range aos trancos
    x = filtrar(ruido(n), 110, 520); sopro('ar', x)                                                  # a respiração, ao longe
