# Pernas e pescoço: o exame com as mãos

Raciocínio, fontes e valores do que o jogo mostra nas pernas. Atualizado em 28 de dezembro de 2026. **Nada aqui foi lido por médico ou docente.** Esta página conta o que cada pessoa tem.

## Pernas

### Uma ou as duas

É a pergunta que divide o caminho. Inchaço dos dois lados quase sempre tem causa longe da perna: pressão alta nas veias (coração, rim que retém sal), pouca albumina no sangue (rim que perde, fígado que não fabrica) ou remédio que abre a arteríola e enche o capilar. Inchaço de um lado só fala da própria perna: veia entupida, pele infectada, músculo ou articulação.

### A marca do dedo

O líquido solto entre as células sai de baixo do dedo e demora a voltar. Precisa de alguns segundos apertando, e o jogo cobra isso. Quem mede a profundidade da marca concorda pouco com o colega ao lado: num estudo com 20 pessoas e três enfermeiras, [a circunferência do tornozelo teve concordância muito boa, e a marca do dedo, baixa](https://doi.org/10.3121/cmr.2009.819). Por isso o jogo aceita um nível a mais ou a menos na altura do inchaço, não separa marca de dois ou três graus, e dá valor à fita.

### A fita

Mede-se nas duas, na mesma altura. A perna afina para baixo, e medir uma mais em cima que a outra fabrica diferença onde não há. O combinado é 10 cm abaixo da tuberosidade da tíbia, a ponta de osso logo abaixo do joelho.

Três centímetros ou mais de diferença valem um ponto no [escore de Wells](https://doi.org/10.1056/NEJMoa023153). Sozinha, a diferença move pouco a chance de trombose: na [metanálise de Goodacre](https://doi.org/10.7326/0003-4819-143-2-200507190-00012), a razão de verossimilhança foi 1,8 com diferença e 0,57 sem ela. O escore inteiro separa melhor: 5,2 no grupo de chance alta e 0,25 no de chance baixa. O jogo não ensina o sinal de Homans, puxar o pé para provocar dor, porque ele não está no escore; não busquei os números dele.

### O calor e a cor

Vermelho, quente e com borda nítida sugere erisipela; borda que se perde, celulite. Na pele escura o vermelho aparece arroxeado ou só mais escuro, e o calor, o inchaço e a borda passam a valer mais. O jogo desenha assim quem tem pele escura. É semiologia corrente, sem trecho conferido.

### Os pulsos

Dois lugares por pé: em cima, entre o primeiro e o segundo metatarso (artéria dorsal do pé), e atrás do maléolo de dentro (tibial posterior). Em [547 jovens sadios](https://pubmed.ncbi.nlm.nih.gov/2185683/), o pulso de cima faltava dos dois lados em 1,8%, e o de trás do tornozelo, em uma pessoa só. Muito material repete números maiores; o estudo discorda deles, e eu fiquei com o estudo.

Pulso alterado aumenta a chance de doença arterial, com [razão de verossimilhança de 4,7 em quem tem queixa na perna](https://doi.org/10.1001/jama.295.5.536), e pulso normal a diminui sem afastar (0,38). Quem decide é o índice tornozelo-braço. Antes da meia de compressão em quem tem varizes, os pulsos são obrigatórios.

### O que há em cada pessoa

A tabela está em `gerador/pernas.py`, e os números de centímetros são os que já estavam escritos nos casos do lote 5. Os outros pacientes ganharam pernas normais. Osvaldo e Renato ganharam o texto "Pernas", porque o inchaço deles estava em outra parte do exame.

| Quem | Na chegada |
| --- | --- |
| Sônia, Aldo, Ivanilda, Osvaldo | Marca leve ou média nos dois tornozelos |
| Geraldo, Igor | Dois lados, até o joelho e até a coxa |
| Vera | Varizes e pele escura, com pouco inchaço |
| Luana | Um lado, dolorido, 4 cm a mais |
| Fátima | Um lado, vermelho, quente, com borda, e a rachadura entre os dedos |
| Renato | Tornozelo torcido, roxo por fora |
| Nair | Normais. O joelho direito estala |

### Inventado

A altura em pontos do desenho, o tempo que a marca leva para sumir (4, 9 e 18 segundos), o som do pulso e as falas.

### O que falta conferir

- Um docente precisa olhar os desenhos e a tabela.
- O critério de 3 cm, medido 10 cm abaixo da tuberosidade, é o texto corrente do escore de Wells. Do artigo de 2003 li só o resumo, que não o traz.
- O tempo da marca é menor que o real, para não travar o jogo.
- Ninguém no jogo tem pulso ausente ainda. Está pronto no treino e entra com o lote 11.

## Pescoço

### A coluna

O número que o jogo guarda é um só: a altura da coluna de sangue, em centímetros, na vertical, acima do ângulo de Louis. Ela não muda com a cabeceira. A tela calcula, para cada inclinação, até que ponto do pescoço essa altura chega. Por isso a mesma pessoa mostra a veia cheia deitada, só o começo dela a 30 graus e nada a 45, sem nenhuma regra à parte.

Passa a ser alta acima de 3 cm. É o corte da revisão de [McGee](https://doi.org/10.1016/s0002-8703(98)70175-9), que aceita o topo da jugular externa ou da interna e diz que quem examina costuma estimar para menos. [Vinayak](https://doi.org/10.1001/archinte.166.19.2132) comparou o exame da jugular externa com o cateter e achou que ela separa bem a pressão alta e a baixa. [Constant](https://doi.org/10.1159/000006998) discorda e só confia na pulsação da interna. O jogo ficou com os dois primeiros e desenha as duas veias: a externa como um cordão, a interna como pulsação difusa.

A coluna desce meio centímetro quando a pessoa puxa o ar e ondula duas vezes por batida. Na fibrilação atrial falta a primeira ondulação. É fisiologia corrente; as amplitudes são inventadas.

### A mão na barriga

[Ewy](https://doi.org/10.7326/0003-4819-109-6-456) padronizou: dez segundos de pressão firme no meio do abdome. Positivo é a pressão que sobe, se mantém e cai de uma vez, pelo menos 4 cm, ao soltar. Em quem não tem infarto do ventrículo direito, isso sugere pressão de 15 mmHg ou mais no lado esquerdo. O jogo conta quatro segundos, para não travar, e diz isso na tela.

### Os caroços

| Achado | Fonte |
| --- | --- |
| Atrás do pescoço: razão de verossimilhança de 3,1 para mononucleose. Axila ou virilha: 3,0 a 3,1 | [Ebell, 2016](https://doi.org/10.1001/jama.2016.2111) |
| Acima da clavícula, sem explicação e encaminhado: 50% com câncer. Mais de 40 anos: 4%. Qualquer caroço sem explicação na atenção primária: 1 a 2% | [Fijten, 1988](https://doi.org/10.1080/09503158808416945) |
| Idade, dureza, estar preso, mais de duas semanas e a clavícula pesam a favor de câncer | [Bazemore, 2002](https://pubmed.ncbi.nlm.nih.gov/12484692/) |

Os 50% vieram de 82 biópsias, na Holanda, de 1982 a 1984. A ordem de grandeza ensina; o número não se leva para outra população.

### O que há em cada pessoa

A tabela está em `gerador/pescoco.py`. Tudo veio dos textos que os casos já tinham.

| Quem | Na chegada |
| --- | --- |
| Geraldo | 9 cm, com a mão na barriga positiva. A 45 graus a veia vai até a mandíbula, como o texto dizia |
| Ivanilda | 3 cm, no limite, e pulso irregular |
| Arlindo | Pulso fraco e lento |
| Thiago | Pulso que sobe rápido |
| Caio, Rita | Caroços doloridos na frente, dos dois lados |
| Júlia | Atrás do pescoço e axilas |
| Diego | Na frente, atrás e axilas |
| Wesley | Um, na frente, à direita |

O pulso sai do coração de cada um, em `gerador/coracao.py`. Ninguém tem traqueia desviada nem caroço na clavícula; os dois estão no treino.

Nos seis do lote 14, "Mãos e pescoço" virou "Mãos estendidas" e "Veias do pescoço", para cada gesto ter o seu lugar.

### Inventado

O tamanho dos caroços em centímetros, os quatro segundos da mão na barriga, as amplitudes da onda, o som do pulso e as falas.

### O que falta conferir

- Um docente precisa olhar os desenhos, em especial o trajeto das veias e onde ficam os seis lugares dos caroços.
- Os artigos foram lidos pelo resumo.
- Davi, e quem volta sem conseguir se deitar, é examinado sentado. Sentada, só aparece a veia muito cheia, e o texto anotado diz que a pessoa estava sentada.
