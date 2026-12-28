# Os roncos do intestino e a pancada do punho nas costas. A batida do dedo é a mesma do tórax, em sons_do_pulmao.py.
# Um ronco é uma fila de bolhas: cada uma soa como um sino mole, que sobe um pouco de tom enquanto se apaga. Tudo é sintetizado aqui.
import os
import numpy as np
from sons_do_coracao import T, SAIDA as CORACAO, gravar, filtrar
SAIDA = os.path.join(CORACAO, '..', 'barriga')
rng = np.random.default_rng(51)
def bolhas(nome, dura, quantas, grave, agudo, queda, cresce): # de grave a agudo, em Hz
    n = int(T * (dura + 0.15)); x = np.zeros(n)
    for de in np.sort(rng.uniform(0, dura, quantas)):
        k = min(int(0.14 * T), n - int(de * T)); t = np.arange(k) / T; f = np.exp(rng.uniform(np.log(grave), np.log(agudo))); q = queda * rng.uniform(0.6, 1.5)
        x[int(de * T):int(de * T) + k] += rng.uniform(0.25, 1) * np.sin(2 * np.pi * f * (t + cresce * t * t)) * np.exp(-q * t) * np.minimum(1, t / 0.002)
    t = np.arange(n) / T; x += 0.05 * np.abs(x).max() * filtrar(rng.normal(size=n), 120, 600) * np.sin(np.pi * np.minimum(t / dura, 1)); gravar(nome, x * np.minimum(1, (n / T - t) / 0.03), 0.8, SAIDA)
if __name__ == '__main__':
    os.makedirs(SAIDA, exist_ok=True)
    for i, (dura, quantas) in enumerate(((0.18, 5), (0.35, 12), (0.6, 22), (0.9, 40), (0.28, 7))): bolhas('ronco_%d' % i, dura, quantas, 170, 480, 45, 1.6)
    for i, (dura, quantas) in enumerate(((0.25, 5), (0.5, 9), (0.8, 16))): bolhas('agudo_%d' % i, dura, quantas, 720, 1500, 26, 0.5) # pinga e tine, como água em lata
    n = int(T * 0.22); t = np.arange(n) / T; gravar('punho', np.sin(2 * np.pi * 72 * t * (1 - 0.6 * t)) * np.exp(-26 * t) * np.minimum(1, t / 0.003) + 0.25 * filtrar(rng.normal(size=n), 200, 900) * np.exp(-150 * t), 0.9, SAIDA)
