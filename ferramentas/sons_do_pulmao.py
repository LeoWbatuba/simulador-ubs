# As peças do exame do tórax e da barriga: o ar que entra e sai, os ruídos a mais, a batida do dedo, a voz e a tosse.
# Quem põe cada uma no tempo e no lugar é scripts/pulmao.gd. Tudo é sintetizado aqui; nada é gravação de alguém.
import os
import numpy as np
from sons_do_coracao import T, SAIDA as CORACAO, gravar, filtrar, laco, ondula
SAIDA = os.path.join(CORACAO, '..', 'pulmao')
rng = np.random.default_rng(33)
ruido = lambda n: rng.normal(size=n)
def guardar(nome, x, pico=0.95): gravar(nome, x, pico, SAIDA)
def textura(nome, x, rms=0.2): x = laco(x); x = x / np.sqrt(np.mean(x ** 2)) * rms; guardar(nome, x, min(0.98, np.abs(x).max()))
def apito(n, notas): # notas quase constantes, cada uma tremendo um pouco: brônquios apertados não cantam afinados
    t = np.arange(n) / T; x = np.zeros(n)
    for f, a in notas:
        fase = 2 * np.pi * np.cumsum(f * (1 + 0.012 * np.sin(2 * np.pi * rng.uniform(1.5, 3) * t + rng.uniform(0, 6)))) / T
        x += a * (np.sin(fase) + 0.35 * np.sin(2 * fase) + 0.12 * np.sin(3 * fase)) * ondula(n, 9, 0.6)
    return x

def estalo(nome, dura, f, queda): # um estalo é uma onda que nasce de repente e se apaga: fino é curto e agudo; grosso, longo e grave
    t = np.arange(int(T * dura)) / T
    guardar(nome, np.sin(2 * np.pi * f * t * (1 - 0.25 * t / dura)) * np.exp(-t * queda) * np.minimum(1, t / 0.0004))

def batida(nome, dura, clique, *partes): # o dedo na mão encostada: um clique igual em todas, e o que há embaixo responde
    n = int(T * dura); t = np.arange(n) / T
    x = sum(a * np.sin(2 * np.pi * f * t + 0.4 * i) * np.exp(-t * q) for i, (f, a, q) in enumerate(partes))
    x = x / np.abs(x).max() + clique * filtrar(ruido(n), 350, 1500) * np.exp(-t * 330)
    guardar(nome, x * np.minimum(1, t / 0.001) * np.minimum(1, (dura - t) / 0.02))

FORMANTES = {'i': (300, 2250, 2950), 'in': (330, 1950, 2700), 'a': (690, 1250, 2550), 'e': (430, 2000, 2700)}
FALA = [('t', 0.03), ('in', 0.17), ('t', 0.035), ('a', 0.10), ('i', 0.12), ('t', 0.04), ('e', 0.26), ('s', 0.16)] # trin-ta-e-três
def voz(f0, tamanho): # tamanho: o da garganta. A boca menor sobe os formantes
    total = sum(d for _, d in FALA); n = int(T * total); t = np.arange(n) / T
    tom = f0 * (1.06 - 0.16 * t / total); fase = np.cumsum(tom) / T; fonte = sum(np.sin(2 * np.pi * k * fase) / k ** 1.1 for k in range(1, int(3400 / f0)))
    f = np.fft.rfftfreq(n, 1 / T); x = np.zeros(n); de = 0.0
    for som, dura in FALA:
        env = np.interp(t, [de - 0.012, de + 0.012, de + dura - 0.012, de + dura + 0.012], [0, 1, 1, 0])
        if som == 't': x += 0.5 * filtrar(ruido(n), 1500, 4500) * np.interp(t, [de + dura - 0.012, de + dura - 0.008, de + dura], [0, 1, 0])
        elif som == 's': x += 0.10 * filtrar(ruido(n), 3800, 7800) * env
        else:
            ganho = sum(a / (1 + ((f - F * tamanho) / (55 + 0.05 * F)) ** 2) for F, a in zip(FORMANTES[som], (1, 0.5, 0.25))) + 0.02
            x += np.fft.irfft(np.fft.rfft(fonte) * ganho, n) * env
        de += dura
    return x

if __name__ == '__main__':
    os.makedirs(SAIDA, exist_ok=True); n = int(T * 3.1)
    textura('vesicular', filtrar(ruido(n), 90, 380) + 0.22 * filtrar(ruido(n), 300, 700))                 # macio, como vento em folhas
    textura('bronquico', filtrar(ruido(n), 260, 1500) + 0.5 * filtrar(ruido(n), 500, 1100))              # oco e áspero, como soprar num cano
    textura('sibilos', apito(n, [(412, 1), (538, 0.6), (690, 0.35)]))
    textura('roncos', apito(n, [(118, 1), (152, 0.6)]) + 0.3 * filtrar(ruido(n), 80, 300))
    textura('estridor', apito(n, [(560, 1), (1130, 0.45)]) + 0.35 * filtrar(ruido(n), 500, 1800))
    estalo('fino', 0.012, 720, 420)
    estalo('grosso', 0.034, 330, 130)
    batida('claro', 0.17, 0.35, (118, 1, 24), (176, 0.5, 32), (92, 0.5, 20))
    batida('hipersonoro', 0.34, 0.30, (84, 1, 11), (128, 0.6, 14), (190, 0.25, 22))
    batida('submacico', 0.10, 0.45, (150, 1, 58), (225, 0.5, 72))
    batida('macico', 0.055, 0.60, (205, 1, 120), (310, 0.6, 150))
    batida('timpanico', 0.32, 0.25, (228, 1, 14), (342, 0.35, 20), (460, 0.18, 28))
    batida('timpanico_alto', 0.42, 0.22, (262, 1, 10), (396, 0.4, 15), (530, 0.2, 22))
    for nome, f0, tamanho in (('homem', 112, 1.0), ('mulher', 200, 1.15), ('crianca', 262, 1.3)):
        x = voz(f0, tamanho); t = np.arange(len(x)) / T
        guardar(nome + '_livre', x, 0.8)
        guardar(nome + '_abafada', filtrar(x, 60, 260) , 0.8)                                             # o pulmão cheio de ar engole os agudos
        guardar(nome + '_clara', filtrar(x, 120, 2600), 0.8)                                              # o pulmão endurecido deixa passar tudo
        guardar(nome + '_cabra', filtrar(x, 420, 1500) * (0.6 + 0.4 * np.sin(2 * np.pi * 11 * t)), 0.8)   # anasalada e trêmula
    m = int(T * 0.95); t = np.arange(m) / T; x = np.zeros(m)                                             # duas tossidas
    for de, forca in ((0.02, 1), (0.48, 0.8)): u = np.maximum(t - de, 0); x += forca * (t > de) * (filtrar(ruido(m), 260, 2600) * np.exp(-u * 13) + 0.7 * filtrar(ruido(m), 180, 700) * np.exp(-((u - 0.17) / 0.07) ** 2))
    guardar('tosse', x, 0.8)
    n = int(T * 6); x = np.zeros(n)                                                                       # a barriga: borbulhas de vez em quando
    for de in np.sort(rng.uniform(0.2, 5.2, 9)):
        d = rng.uniform(0.10, 0.45); k = int(d * T); u = np.arange(k) / T; f = rng.uniform(130, 330) * (1 + rng.uniform(-0.3, 0.5) * u / d); i = int(de * T)
        x[i:i + k] += rng.uniform(0.4, 1) * np.sin(2 * np.pi * np.cumsum(f) / T) * np.sin(np.pi * u / d) * (0.5 + 0.5 * np.sin(2 * np.pi * rng.uniform(14, 30) * u))
    guardar('intestino', x + 0.03 * filtrar(ruido(n), 100, 400), 0.8)
