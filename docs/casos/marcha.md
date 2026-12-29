# O exame da marcha

O raciocínio do que há em `gerador/marcha.py`, do desenho em `ferramentas/corpos.py` e da comparação em `scripts/marcha.gd`. Nada aqui passou por docente nem por alguém da área.

## O que você faz

A pessoa não vai à maca. Ela se levanta de uma cadeira, anda por um corredor, passa por uma porta, vira no fim, volta e senta. Duas janelas a mostram ao mesmo tempo: de lado e de frente. Um botão deixa tudo mais lento, e outro pede duas quadras, para quem só muda depois de andar.

De frente para a pessoa, a direita dela fica à esquerda da tela. Quando ela se afasta, é o contrário, e as letras D e E trocam de lugar.

Só se descreve o que foi visto. Sem a volta não há virada, e sem as duas quadras não se diz se a pessoa para.

É o mesmo corpo que anda pela UBS. Quem chega mancando à sala de espera manca igual no exame.

## O que o jogo guarda

Tudo fica no campo `andar` do caso. Os pares são direita e esquerda da pessoa.

| Campo | O que muda |
| --- | --- |
| `passo` | Tamanho do passo, sem depender da velocidade. 1 é o comum |
| `bracos` | Quanto cada braço balança, de 0 a 1 |
| `cotovelo` | Quantos graus cada cotovelo fica dobrado. Acima de 60, o braço vai junto ao corpo |
| `tronco`, `joelhos` | Graus de inclinação para a frente, e quanto os joelhos ficam dobrados |
| `pende` | Quanto o tronco cai para o lado doente na hora do apoio |
| `base`, `oscila` | Distância entre os pés e balanço do tronco |
| `ceifa`, `caido`, `raspa` | A perna que faz o arco, a ponta que cai e o pé que mal sai do chão |
| `doente` | Qual perna é a doente. Sem o campo, é a direita. Com `"esquerda"`, o desenho é espelhado e os pares passam a ser doente e boa |
| `folego`, `longe`, `para`, `descansa` | De quanto em quanto a pessoa para, se isso só aparece nas duas quadras, como para e por quanto tempo |
| `treme_mao` | Qual mão treme em repouso, de pé e também sentada, com as mãos no colo |
| `hesita`, `trava`, `vira` | Segundos para o primeiro passo, segundos parada na porta e número de passos para virar |
| `varia`, `muda`, `muda_em` | Passos desiguais, e o que muda no fim do caminho ou antes da pausa |

## Como se corrige

A comparação lê os mesmos números que movem o corpo. O que fica no limite aceita duas respostas: quem anda a 0,8 da velocidade comum pode ser descrito como firme ou lento. Trocar o lado custa, e dizer que tudo está normal quando há alteração custa mais. O nome da marcha não é pedido: descrever basta.

## De onde veio

| Marcha | O que a fonte descreve |
| --- | --- |
| Antálgica | Apoio o mais curto possível sobre a perna que dói. Na dor do quadril, o tronco vai para o lado doente |
| Claudicação arterial | Dor na panturrilha, no pé ou na coxa, depois de uma distância própria da pessoa, que passa ao parar em pé |
| Claudicação neurogênica | Sintomas depois de certo tempo em pé ou andando, que melhoram ao sentar |
| Parkinsoniana | Passo curto, postura inclinada, braço que balança menos, no começo de um lado só. Vira em bloco, com muitos passos. Trava ao virar e na porta |
| Ceifante | Perna estendida e ponta do pé para baixo, em arco lateral |
| Escarvante | Fraqueza de quem levanta o pé: a perna sobe mais do que o normal |
| Atáxica | Base larga, oscilante, com passos irregulares |

Todas vêm de [Pirker e Katzenschlager, 2017](https://doi.org/10.1007/s00508-016-1096-4), lido na íntegra. As fontes de cada caso do lote 11 estão em [lote-11-marcha.md](lote-11-marcha.md).

## O que falta conferir

- Os números que movem o desenho foram escolhidos a olho, comparando com a descrição. Alguém que veja marchas todo dia precisa olhar as nove do treino.
- A claudicação neurogênica do treino anda com o tronco já inclinado. Muita gente com o canal estreito anda reta no começo.
- No parkinsonismo de um lado, o tremor aparece na mão enquanto a pessoa anda. Sentada, no retrato da consulta, ainda não.
- A marcha com perda da sensibilidade dos pés ainda não tem desenho próprio.
