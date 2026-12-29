# O exame da garganta e do nariz

O raciocínio do que há em `gerador/boca.py`, do desenho em `ferramentas/garganta.py` e da comparação em `scripts/garganta.gd`. Nada aqui passou por docente nem por alguém da área.

## O que você faz

A pessoa fica sentada, de boca aberta. A luz segue a mão e fica onde você clicou por último. Fora dela, quase nada se vê. O abaixador baixa a língua enquanto o botão está apertado. No lugar certo, o fundo aparece. Atrás demais, dá ânsia: a boca se fecha, a pessoa faz careta, e é preciso esperar. O "aaah" levanta o céu da boca por dois segundos e meio. As bochechas se afastam uma de cada vez, e o nariz tem a sua própria vista.

De frente para a pessoa, a direita dela fica à esquerda da tela. As letras D e E estão no desenho por isso.

Só se descreve o que foi visto. Quem não baixou a língua não fala das amígdalas, e quem não abriu as bochechas não diz que não há feridas. "Garganta normal" registra só as partes examinadas.

## O que o jogo guarda

| Campo | O que é |
| --- | --- |
| `cor` | 0 rosada, 1 um pouco vermelha, 2 vermelha. Com 1, as duas respostas valem |
| `amigdalas` | Tamanho de 1 a 4, direita e esquerda. A partir de 3, passam dos arcos. Com 2, as duas respostas valem |
| `placas` | 0 ou 1, direita e esquerda |
| `abaulado`, `uvula` | O lado que empurra, e quantos pontos a úvula se afasta. Positivo é para a esquerda da pessoa |
| `abre` | De 0 a 4. A partir de 2, abre pouco. A partir de 3, o abaixador não passa |
| `lingua` | De 1 a 4, quanto a língua tampa em repouso: a escala de Mallampati |
| `ulceras`, `pontos`, `seca`, `nariz`, `corte`, `fita` | Úlceras na bochecha direita, pontos no palato, boca seca, mucosa do nariz, marca da drenagem e o pescoço em centímetros |

## De onde veio

| Achado | Fonte |
| --- | --- |
| Placa na amígdala: razão de verossimilhança de 3,4 para estreptococo. Nenhum sinal sozinho confirma ou afasta | [Ebell, 2000](https://doi.org/10.1001/jama.284.22.2912) |
| Pontos no palato: 5,3 para mononucleose | [Ebell, 2016](https://doi.org/10.1001/jama.2016.2111) |
| Abscesso ao lado da amígdala: boca que mal abre, voz abafada; drenagem e antibiótico | [Galioto, 2008](https://pubmed.ncbi.nlm.nih.gov/18246890/) |
| Na suspeita de infecção recente pelo HIV, o exame ajuda pouco e o teste decide | [Wood, 2014](https://doi.org/10.1001/jama.2014.5954) |
| Cada ponto a mais no Mallampati: razão de chances de 2,5 para apneia do sono | [Nuckton, 2006](https://doi.org/10.1093/sleep/29.7.903) |

Todos foram lidos pelo resumo.

## O que há em cada pessoa

| Quem | Na chegada |
| --- | --- |
| Caio, Rita | Placas dos dois lados |
| Júlia | Amígdalas muito grandes, com placas |
| Priscila | Vermelha, sem placas |
| Diego | Vermelha, e duas úlceras na bochecha |
| Wesley | Lado direito abaulado, úvula para a esquerda, abre pouco |
| Sueli | Garganta normal, nariz pálido e inchado |
| Lourdes | Boca seca, pescoço de 33 cm |
| Marlene | Normal, pescoço de 34 cm |
| Valdir | A língua tampa o fundo, pescoço de 44 cm |

Tudo veio dos textos que os casos já tinham. Quem não tinha exame da garganta ganhou "Garganta", normal, para a lista não entregar quem tem o quê. Os pontos no palato estão só no treino.

## Um erro antigo, corrigido

Em alguns retornos de Caio, Rita e Diego, a pessoa contava que tinha sarado e o exame repetia a febre, as placas e os caroços do primeiro dia. Quem não trouxe exame novo na volta herdava o da chegada. Cada um desses retornos ganhou sinais vitais, garganta e pescoço do dia.

## Inventado

O número de úlceras, a posição dos pontos, o tamanho das amígdalas quando o texto não dizia, o tempo do "aaah" e da ânsia, e as falas.

## O que falta conferir

- Um docente precisa olhar os desenhos, em especial o lado abaulado e a mucosa do nariz.
- O nariz é visto sem espéculo, como dá para fazer com uma lanterna. O tamanho da concha no desenho é exagerado, para se enxergar.
- As úlceras aparecem sempre na bochecha direita.
- Mallampati se mede com a língua para fora. No desenho, ela fica dentro da boca.
