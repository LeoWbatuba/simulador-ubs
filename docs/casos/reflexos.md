# O exame dos reflexos

O raciocínio do que há em `gerador/reflexos.py`, do desenho em `ferramentas/reflexos.py` e da comparação em `scripts/reflexos.gd`. Nada aqui passou por docente nem por alguém da área. **Esta página conta achados de pacientes.**

## O que você faz

A pessoa senta na beira da maca, com as pernas penduradas. Uma perna de cada vez, vista de lado. Segure o botão para levantar o martelo e solte para bater. Quanto mais alto, mais forte. Só conta o golpe que cai no tendão: na patela ou na canela, nada acontece, como na vida.

"Puxe as mãos" pede o reforço, que dura quatro segundos. "Empurrar o pé" leva a ponta do pé para cima e segura. "Riscar a sola" mostra a planta do pé, e você risca do calcanhar até a base dos dedos.

Só se descreve o que foi testado. Quem não empurrou o pé não diz que ele ficou parado. "Reflexo ausente" sem ter pedido o reforço recebe um aviso.

## O que o jogo guarda

| Campo | O que é |
| --- | --- |
| `joelho`, `tornozelo` | De 0 a 4: não responde, fraco (só com o reforço), normal, vivo, exaltado |
| `bate` | O pé empurrado: 0 fica parado, 1 bate algumas vezes e para, 2 não para |
| `sola` | `desce`, `sobe` ou `nada` |
| `lento` | A perna volta devagar |

São quatro medidas por perna, em `direita` e `esquerda`. Só se escreve o que foge do normal. A escala de 0 a 4 é a de uso corrente, mas o jogo mostra a palavra, e não o número, porque os números mudam de um serviço para outro.

Ao comparar, um grau de diferença ainda vale parte dos pontos. Trocar o lado ou inventar um achado pesa mais.

## De onde veio

| Achado | Fonte |
| --- | --- |
| Clônus, tremor, suor, agitação e reflexos exaltados bastam para reconhecer a síndrome serotoninérgica: sensibilidade de 84% e especificidade de 97% | [Dunkley, 2003](https://doi.org/10.1093/qjmed/hcg109) |
| Tornozelo sem resposta em 23% das pessoas sadias com mais de 60 anos | [Vrancken, 2006](https://doi.org/10.1007/s00415-005-0064-0) |
| Ausência de um lado só: de 3 a 10%, rara em qualquer idade | [Bowditch, 1996](https://pubmed.ncbi.nlm.nih.gov/8666641/) |
| Reforço: o joelho respondeu em 88% sem ele e em 93% com ele | [Khanal, 2007](https://pubmed.ncbi.nlm.nih.gov/18298021/) |
| Babinski: concordância fraca entre médicos (kappa de 0,30) e acerto de 56%. Bater o pé depressa: 85% | [Miller e Johnston, 2005](https://doi.org/10.1212/01.wnl.0000180608.76190.10) |
| Volta lenta no hipotireoidismo: nenhum sinal sozinho muda muito a chance | [Indra, 2004](https://pubmed.ncbi.nlm.nih.gov/15047991/) |

Todos foram lidos pelo resumo, no PubMed. O estudo do Babinski examinou só dez pessoas: serve para desconfiar do sinal, não para abandoná-lo.

## O que há em cada pessoa

| Quem | O quê |
| --- | --- |
| Márcio, no retorno em que piora | Exaltados nas duas pernas, com o pé que não para de bater |
| Judite, Seu Arlindo, Odete, Amélia | Tornozelos fracos dos dois lados, pela idade |
| Marta | Fracos nas pernas, pelo potássio baixo. Voltam com ele |
| Todos os outros | Normais |

Quem não tinha exame de reflexos ganhou "Reflexos", normal, para a lista não entregar quem tem o quê. O exame "Força e reflexos" dos lotes 6 e 11 virou "Força", porque os reflexos agora se testam com a mão.

## No treino

Oito situações, escolhidas no Modo desenvolvedor: normal, só com o reforço, vivos e iguais, um lado só com o dedão que sobe, o pé que não para, a volta devagar, um tornozelo que não responde e nada que responda.

## Inventado, ou sem trecho conferido

- A altura do martelo e a força do golpe, o tempo do reforço e o número de batidas do pé.
- Que Judite, Arlindo, Odete e Amélia tenham os tornozelos fracos. A idade permite, e ninguém é obrigado a ter.
- Fraqueza com reflexos fracos no potássio baixo é fisiologia corrente, sem fonte aberta aqui.
- Faltam o braço (bíceps, tríceps, braquiorradial) e o reflexo da mandíbula.
