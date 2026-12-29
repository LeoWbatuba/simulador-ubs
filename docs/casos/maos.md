# O exame das mãos

O raciocínio do que há em `gerador/maos.py`, do desenho em `ferramentas/maos.py` e da comparação em `scripts/maos.gd`. Nada aqui passou por docente nem por alguém da área. **Esta página conta achados de pacientes.**

## O que você faz

A pessoa fica onde está: na cadeira ou, se já estiver lá, na beira da maca. A tela mostra as duas mãos de frente, do jeito que você as vê, com a direita dela à esquerda.

- **Braços à frente.** Olhe por alguns segundos. "Pôr a folha" põe uma folha de papel sobre cada mão, e a ponta do papel mostra o que os dedos fazem.
- **Mãos no colo.** Olhe, e peça para contar de 100 para trás. A conta dura nove segundos.
- **Tocar meu dedo.** Clique onde quer pôr o seu dedo. A mão da pessoa vem do nariz até ele. Arraste para mudar o dedo de lugar no meio do caminho.
- **Clicar numa mão** é pegar nela: seca ou molhada.

Só se descreve o que se olhou. "Firme" pede a folha, "quieta" pede a conta, e o caminho até o dedo pede dois toques com cada mão.

## O que o jogo guarda

| Campo | O que é |
| --- | --- |
| `estendidas` | 0 nada, 1 fino que só a folha mostra, 2 fino que se vê, 3 grosso |
| `colo` | 0 nada, 1 treme só quando a pessoa conta, 2 treme sempre |
| `alvo` | `nao`, `igual` (do começo ao fim) ou `piora` (perto do alvo) |
| `umidas` | As duas palmas molhadas |

Os três primeiros são de cada mão, em `direita` e `esquerda`. Só se escreve o que foge do normal. Mesmo a mão normal anda meio ponto na folha: todo mundo treme um pouco, e é com isso que se compara.

O fino vai a 9,5 idas e vindas por segundo, o grosso, a 6, o de repouso, a 4,6, e o de intenção, a 3,6. As fontes separam lento (menos de 4), médio (de 4 a 7) e rápido (mais de 7). Os números exatos são nossos.

## De onde veio

| Ponto | Fonte |
| --- | --- |
| Mãos no colo, depois estendidas, depois dedo no nariz; contar de trás para a frente aumenta o de repouso; ansiedade, café, bombinha e hormônio da tireoide aumentam o fisiológico; de 30% a 50% dos primeiros diagnósticos de tremor essencial mudam | [American Family Physician, 2018](https://www.aafp.org/pubs/afp/issues/2018/0201/p180.html) |
| Tremor de repouso é quase sinônimo de parkinsonismo; o de intenção piora perto do alvo e sugere o cerebelo | [American Family Physician, 2011](https://www.aafp.org/pubs/afp/issues/2011/0315/p697.html) |
| A folha de papel sobre os dedos, para o tremor fino da tireoide | [Consultant360](https://www.consultant360.com/content/paper-over-fine-tremors-find-them). É uma dica de consultório, sem estudo |

## O que há em cada pessoa

| Quem | O quê |
| --- | --- |
| Nelson | Grosso, dos dois lados, com as palmas molhadas. Fino, no retorno em que ainda treme |
| Rogério | Fino, dos dois lados. Some depois do hospital, e fica só na folha enquanto o CAPS AD cuida dele |
| Marilene, Dirce, Ademir | Fino, só nos retornos em que as gotas foram cortadas de uma vez |
| Benedito | No colo, só à direita. Tratado, só quando conta |
| Everaldo | Fino, dos dois lados |
| Márcio, no retorno em que piora | Grosso, com as palmas molhadas |
| Murilo, com lítio | Fino |
| Bete, quando ganhou uma bombinha | Fino |
| Aldo | Só a folha mostra |
| Simone | Fino, de frio e febre |
| Neide, Nilton, Célio e Sandra, no pior dia de cada um | Sem tremor, com as palmas molhadas |
| Todos os outros | Firmes e secas |

## No treino

Sete situações, no Modo desenvolvedor: mãos firmes, só a folha mostra, fino com as palmas molhadas, uma mão que treme parada, a que só treme quando a cabeça se ocupa, a que treme ao usar e a que piora perto do alvo.

## Inventado, ou sem trecho conferido

- Quanto a mão e a folha andam, e quantos segundos valem como ter olhado.
- As palmas molhadas junto com o tremor da abstinência, e o tremor fino do lítio e do salbutamol, são farmacologia corrente, sem trecho conferido.
- **Falta o asterixe**, a mão que cai e volta com o punho para trás. É o sinal do fígado e do rim que falham, e faria sentido no retorno em que Aldo confunde os dias.
- Falta comparar com vídeos de tremor de verdade.
