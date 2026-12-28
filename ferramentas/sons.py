# Sons sintetizados: a batida na porta, o murmúrio da sala de espera, o bip da balança, a água do bebedouro e o que se ouve ao medir a pressão. Nenhum é gravação de alguém.
import os
import wave
import numpy as np
T = 22050
SAIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte', 'sons')
rng = np.random.default_rng(7)

def gravar(nome, x, pico=0.6):
    x = np.clip(x / np.abs(x).max() * pico, -1, 1)
    with wave.open(os.path.join(SAIDA, nome + '.wav'), 'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(T); f.writeframes((x * 32767).astype('<i2').tobytes())

def filtrar(x, baixo, alto): # passa-faixa no espectro, com bordas suaves
    f = np.fft.rfftfreq(len(x), 1 / T)
    return np.fft.irfft(np.fft.rfft(x) / (1 + (baixo / np.maximum(f, 1)) ** 4) / (1 + (f / alto) ** 4), len(x))

def batida():
    x = np.zeros(int(T * 1.1)); n = int(T * 0.16); t = np.arange(n) / T
    for inicio, forca in ((0.05, 1.0), (0.27, 0.85), (0.49, 1.0)): # nós dos dedos na madeira
        toque = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * q) for f, a, q in ((165, 1.0, 38), (310, 0.55, 55), (720, 0.25, 90)))
        k = int(T * inicio); x[k:k + n] += forca * (toque + 0.5 * filtrar(rng.normal(size=n), 400, 2500) * np.exp(-t * 160))
    gravar('batida', x)

def murmurio():
    n = int(T * 4.0); t = np.arange(n) / T; x = np.zeros(n)
    for tom in (105, 118, 132, 178, 196, 214, 228): # vozes sem palavras: serra com vogais que mudam a cada sílaba
        altura = tom * (1 + 0.06 * np.interp(t, np.arange(0, 4.6, 0.3), rng.uniform(-1, 1, 16)))
        serra = 2 * (np.cumsum(altura) / T % 1) - 1
        silabas = np.interp(t, np.arange(0, 4.4, 0.11), rng.choice([0.0, 0.3, 1.0], 40))
        vogal = np.interp(t, np.arange(0, 4.4, 0.22), rng.uniform(0, 1, 20))
        x += silabas * ((1 - vogal) * filtrar(serra, 300, 650) + vogal * filtrar(serra, 700, 1300))
    gravar('murmurio', x * np.minimum(1, np.minimum(t / 0.4, (4.0 - t) / 1.2)))

def tom(t, *partes): # soma de (frequência, força, queda por segundo)
    return sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * q) for f, a, q in partes)

def bip(): # a balança parou num número
    t = np.arange(int(T * 0.34)) / T; toca = lambda de, ate: np.clip(np.minimum(t - de, ate - t) / 0.006, 0, 1)
    gravar('bip', (toca(0.0, 0.09) + toca(0.15, 0.32)) * (np.sin(2 * np.pi * 1760 * t) + 0.25 * np.sin(2 * np.pi * 3520 * t)), 0.22)

def korotkoff():
    # O som real é grave, de 25 a 200 Hz. As partes mais agudas estão aqui para ele sair também em alto-falante pequeno.
    t = np.arange(int(T * 0.24)) / T; ataque = np.minimum(1, t / 0.004)
    sopro = lambda baixo, alto, subida, queda: filtrar(rng.normal(size=len(t)), baixo, alto) * np.minimum(1, t / subida) * np.exp(-t * queda)
    limpo = ataque * tom(t, (88, 1.0, 34), (176, 0.7, 46), (330, 0.35, 70))
    gravar('korotkoff_1', limpo, 0.7)                                                            # I: batida seca
    s = sopro(140, 520, 0.03, 14); gravar('korotkoff_2', 0.5 * limpo + 0.75 * s / np.abs(s).max(), 0.6)   # II: batida com sopro
    gravar('korotkoff_3', ataque * tom(t, (104, 1.0, 42), (208, 0.9, 52), (415, 0.6, 80), (640, 0.25, 120)), 0.85)  # III: estalada e forte
    s = sopro(60, 190, 0.045, 17); gravar('korotkoff_4', np.minimum(1, t / 0.02) * tom(t, (74, 1.0, 24), (120, 0.4, 30)) + 0.8 * s / np.abs(s).max(), 0.5)  # IV: abafada
    gravar('pulso', np.minimum(1, t / 0.02) * tom(t, (70, 1.0, 26), (140, 0.5, 34)), 0.4)
    n = int(T * 3.0); x = filtrar(rng.normal(size=n), 60, 700); k = int(T * 0.3); rampa = np.linspace(0, 1, k)     # chiado de fundo, sem emenda
    x = np.concatenate([x[:k] * rampa + x[-k:] * (1 - rampa), x[k:-k]]); gravar('fundo_estetoscopio', x, 0.3)

def beber(): # o copo enche na torneira, e depois vêm três goles (os tempos são os de scripts/bebedouro.gd)
    n = int(T * 3.8); t = np.arange(n) / T; x = np.zeros(n)
    enche = np.clip((t - 0.35) / 0.08, 0, 1) * np.clip((1.3 - t) / 0.06, 0, 1)
    agua = filtrar(rng.normal(size=n), 500, 2600); x += 0.35 * enche * agua / np.abs(agua).max()
    for k in range(9): # borbulhas, cada vez mais agudas
        i = int(T * (0.42 + 0.095 * k)); m = int(T * 0.06); u = np.arange(m) / T
        x[i:i + m] += 0.35 * np.sin(2 * np.pi * (380 + 45 * k + 2600 * u) * u) * np.exp(-u * 55)
    for inicio in (2.2, 2.75, 3.3):
        i = int(T * inicio); m = int(T * 0.16); u = np.arange(m) / T
        x[i:i + m] += np.sin(2 * np.pi * (210 - 500 * u) * u) * np.minimum(1, u / 0.012) * np.exp(-u * 26)
    gravar('beber', x, 0.4)

os.makedirs(SAIDA, exist_ok=True)
batida(); murmurio(); korotkoff(); bip(); beber()
