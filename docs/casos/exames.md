# Os exames que demoram

**Esta página revela respostas.** Ela explica o que o jogo faz com um exame pedido, de onde vieram as faixas e o que foi inventado.

## O que você faz

1. **Pede, no Plano.** Ao lado de cada exame está o prazo. Marcar “Pedir com prioridade e acompanhar”, nos Cuidados, encurta a fila. O prazo aparece também no resumo, ao lado do retorno: marcar a volta para antes do resultado é voltar para nada.
2. **O resultado chega na bandeja da sua mesa**, no dia certo. O calendário para ali mesmo que ninguém tenha consulta, porque sem isso não haveria como ligar a tempo. Pelo computador, a Agenda também leva até ela.
3. **Lê a folha.** Ela vem inteira, com todas as linhas do exame, a referência ao lado e nada em destaque. Clicar numa linha passa a caneta em volta do valor. O que você circulou é o que fica no prontuário.
4. **Decide.** Ver no retorno, chamar antes, colher de novo ou mandar para o hospital hoje. O jogo não comenta a escolha.
5. **No retorno**, o que ninguém abriu espera fechado na aba Exames.

## O que acontece depois

- **Quem foi chamado vem no dia útil seguinte**, no primeiro horário livre ou num encaixe, mesmo com o dia cheio. Dezesseis pessoas têm uma volta própria para isso (`ligaram`, em `gerador/chamados.py`): chegam antes de piorar, e o que decide é o que você faz então. As outras voltam como voltariam, só que mais cedo.
- **Chamar por um exame normal assusta.** A pessoa conta que gelou com o telefonema, e o vínculo perde um ponto.
- **Quem devia ter sido chamado e não foi** diz que o exame ficou pronto faz tempo e ninguém ligou. O vínculo perde um ponto.
- **Colher de novo** gera outra folha, no prazo do exame. No TSH, em oito semanas, porque antes disso ele não responde nada.
- **Hospital** passa a valer como o cuidado “Enviar ao hospital hoje”, e a volta vira a de quem foi internado.
- **Se a pessoa mudou desde a coleta**, chega uma segunda folha no retorno, com o nome do exame e “nova coleta”. A primeira mostra como ela estava no dia do pedido.

## Como é corrigido

A aba **Resultados** da devolutiva traz cada folha de volta: em azul o seu risco, em vermelho o que passou. Clicar numa linha diz o que ela quer dizer. **Circular não vale nota.** O que vale, em Segurança:

- ter ligado ou mandado ao hospital quando esperar mudava o que ia acontecer;
- ter pedido outra coleta quando a amostra era ruim;
- não acabar a consulta com folha fechada.

A regra de justiça: se a volta já estava marcada para dentro de cinco dias, ninguém cobra o telefonema, a menos que o caso fosse de hospital.

O que acompanha a hemoglobina (hematócrito, hemácias) e o VCM (HCM) não conta como achado à parte.

## O que devia ser feito com cada resultado

Vale para o que chega depois da primeira consulta. A decisão muda com o que você receitou e combinou: uma cultura resistente só pede ligação se o antibiótico foi aquele. As condições estão em `PRESSA`, em `gerador/laudos.py`. O que não está na tabela pode esperar a volta.

| Quem | Exame | O que serve | Por quê |
| --- | --- | --- | --- |
| Aldo | Ultrassom de abdome | chamar ou hospital | Fígado pequeno, baço grande e líquido: quem tem isto pode infectar o líquido sem febre. |
| Seu Arlindo | Ecocardiograma | chamar | A valva quase não abre, e há sintoma. A troca se pede agora, e não no retorno. |
| Camila | Teste de gravidez | chamar | Camila está grávida, e saiu daqui com um anti-inflamatório. |
| Célio | Radiografia | chamar ou hospital | A mancha confirma o que o pulmão já dizia, e Célio está sem antibiótico. |
| Conceição | Urocultura | esperar | Bactéria na urina sem sintoma, aos 78 anos, não se trata. Chamar às pressas é o primeiro passo para um antibiótico que só faz mal. |
| Dalva | Endoscopia | chamar | Uma biópsia com câncer se conta em pessoa, nesta semana. O encaminhamento começa no dia em que o papel chega. |
| Davi | Radiografia | hospital | O ar está fora do pulmão. Pode aumentar a qualquer hora, e quem drena é o hospital. |
| Débora | Teste de gravidez | chamar | Débora ainda não sabe, e a escolha do antibiótico muda. |
| Débora | Urocultura | chamar | Na gestação, bactéria na urina sempre se trata. |
| Diego | Carga viral do HIV | chamar | Infecção recente, com o teste rápido ainda negativo. É a fase em que mais se transmite, e o remédio começa logo. |
| Elza | Hemograma | chamar | Uma hemoglobina de 8,2 explica a falta de ar. O ferro pode começar já, e a procura pelo sangramento também. |
| Fábio | Hemograma | esperar ou chamar | Plaquetas quase normais no começo não tranquilizam. O que se acompanha é a queda, dia a dia. |
| Firmino | Ultrassom de abdome | hospital ou chamar | Quase um litro na bexiga já empurra os rins. Precisa esvaziar hoje. |
| Firmino | Creatinina | chamar ou hospital | O rim sofre com o que não sai. |
| Igor | Proteína e creatinina na urina | chamar | É muita proteína. Quem perde assim incha, faz trombo e pega infecção, e precisa do nefrologista logo. |
| Igor | Albumina | chamar | Com a albumina abaixo de 2,5, o risco de trombose sobe. |
| Ivanilda | ECG | chamar | Um átrio que só treme faz coágulo. Cada semana sem anticoagulante é risco de AVC. |
| Ivanilda | Ecocardiograma | chamar | Com esta valva e o ritmo irregular, falta o anticoagulante. |
| Janete | Radiografia | chamar ou hospital | Meio pulmão coberto de líquido precisa ser puncionado, e não espera o retorno. |
| Joel | Polissonografia | chamar ou esperar | São 42 pausas por hora. Quanto antes o aparelho, antes a pressão ajuda. |
| Joel | Potássio | repetir ou chamar | A amostra hemolisou, e o valor deve ser falso. Só que Joel toma losartana, que pode subir o potássio de verdade. Repete-se logo, sem deixar para o retorno. |
| Jorge | Hemograma | repetir | As plaquetas grudaram umas nas outras dentro do tubo, por causa do EDTA, e a máquina contou menos. Pede-se nova contagem em tubo com citrato. |
| Kauã | Hemograma | hospital ou chamar | Leucócitos altos, com a dor que Kauã tem, é barriga de hospital hoje. |
| Larissa | Urocultura | chamar | A bactéria resiste justamente ao que foi receitado. |
| Luana | Doppler das pernas | hospital ou chamar | Um trombo atrás do joelho pode ir para o pulmão. O anticoagulante começa no dia do resultado. |
| Luana | Dímero-D | hospital ou chamar | Com a perna inchada de um lado só, este exame não fecha nada, mas manda procurar o trombo hoje. |
| Marta | Potássio | chamar ou hospital | Abaixo de 3, o coração começa a errar o passo. A reposição é nesta semana. |
| Marta | ECG | chamar ou hospital | A onda T achatada com onda U é o potássio baixo falando pelo coração. |
| Nair | TSH | repetir ou esperar | Um TSH pouco alto, uma vez só, muitas vezes volta ao lugar por conta própria. Confirma-se com outra coleta, com T4 livre, antes de pensar em tratar para sempre. |
| Neide | Hemograma | hospital ou chamar | Uma hemoglobina dessas, em quem toma anti-inflamatório e perde sangue pelas fezes, não espera o retorno. |
| Nilton | ECG | hospital ou chamar | Onda Q larga em quem tem diabetes e um aperto no estômago pode ser um infarto que ninguém viu. |
| Odete | Sódio | hospital | Um sódio de 121 com confusão se corrige no hospital, devagar e com vigilância. |
| Seu Osvaldo | Creatinina | chamar | O rim já sente o anti-inflamatório, e até o retorno Seu Osvaldo continua tomando o que ninguém mandou parar. |
| Rafael | Teste molecular de gonococo e clamídia | chamar | São duas infecções, e cada semana sem tratar são mais pessoas para avisar. |
| Raquel | Teste de gravidez | hospital | Dor de um lado, atraso e teste positivo: até prova em contrário, está fora do útero. |
| Raquel | Ultrassom de abdome | hospital | Teste positivo com o útero vazio. É hoje. |
| Simone | Urocultura | chamar | A bactéria resiste ao que foi receitado, e a infecção é no rim. |
| Sônia | Potássio | repetir ou chamar | A amostra hemolisou, e o valor deve ser falso. Só que Sônia começou um remédio que pode subir o potássio de verdade. Repete-se logo, sem deixar para o retorno. |
| Sônia | Potássio | repetir | A amostra hemolisou: as hemácias se romperam no tubo e soltaram o potássio delas. Sônia não tem doença do rim nem toma remédio que o suba. Colhe-se de novo antes de tratar. |
| Tânia | Glicemia de jejum | repetir ou esperar | Colhida duas horas depois do café, esta glicose é normal. Para falar de jejum, são oito horas sem comer. |
| Thiago | ECG | chamar | Enquanto ninguém fala com Thiago, ele joga bola no domingo. |
| Thiago | Ecocardiograma | chamar | Um septo desses se explica em pessoa, com os parentes na conversa. |
| Seu Valdir | Polissonografia | chamar | São 38 pausas por hora, e Valdir dirige um ônibus. Cada dia até o retorno é um dia ao volante. |

## As amostras ruins

| Quem | O que chega | A observação no pé da folha | A segunda coleta |
| --- | --- | --- | --- |
| Sônia | Potássio 6,1 | Amostra com hemólise | Normal |
| Joel | Potássio 5,8 | Amostra com hemólise | Normal |
| Jorge | Plaquetas 88 mil | Agregados de plaquetas na lâmina | 226 mil, em tubo com citrato |
| Tânia | Glicose 121 | Jejum informado: 2 horas | Normal |
| Nair | TSH 5,9 | Nenhuma. É uma medida só | Normal, oito semanas depois |

A armadilha é o potássio. A hemólise explica o número, e mesmo assim quem toma losartana ou enalapril pode ter potássio alto de verdade. Repetir continua certo. Deixar para o mês que vem, não.

## Os prazos

O prazo de cada exame está em `DEMORA`, em `gerador/laudos.py`. A prioridade corta para um terço. Cinco pessoas têm fila própria, porque o caso depende dela: Dalva (endoscopia, 84 dias ou 9), Zilda (ecocardiograma, 70 ou 10), Judite (Doppler, 56 ou 18), Arlindo, Thiago e Ivanilda (ecocardiograma, 60 ou 12).

**Todos os prazos são inventados.** As filas do SUS variam muito de uma cidade para outra, e o que o jogo quer ensinar é a consequência da espera, e não o número. O que se faz na hora em muitas UBS, como teste rápido, teste de gravidez e ECG, sai aqui no dia seguinte.

## De onde vieram as faixas

Segundo o PubMed, lidos pelo resumo, salvo indicação:

- **Hemograma no Brasil.** [Rosenfeld e colaboradores, 2019](https://doi.org/10.1590/1980-549720190003.supl.2), com sangue da Pesquisa Nacional de Saúde. As faixas do jogo são arredondadas, e parecidas com as de laboratório comum. O artigo dá faixas diferentes por raça/cor, que o jogo não usa.
- **O que ninguém acompanha.** [Callen e colaboradores, 2012](https://doi.org/10.1007/s11606-011-1949-5): em 19 estudos de ambulatório, de 6,8% a 62% dos exames de laboratório e de 1,0% a 35,7% dos de imagem ficaram sem sinal de acompanhamento.
- **Potássio de amostra hemolisada.** [Wilson e colaboradores, 2020](https://doi.org/10.5811/westjem.2020.8.46812).
- **TSH pouco alto que volta sozinho.** [van der Spoel e colaboradores, 2024](https://doi.org/10.1210/clinem/dgad623): 60,8% de 2.335 pessoas com 65 anos ou mais, em cerca de um ano. Mesmo depois de confirmado, 39,9% normalizaram. Os autores sugerem uma terceira medida antes de tratar.
- **Laqueadura e gravidez fora do útero.** [Peterson e colaboradores, 1997](https://doi.org/10.1056/NEJM199703133361104): 47 casos em 10.685 mulheres, e o risco não cai com os anos.
- **Lipídios.** [Consenso do perfil lipídico, 2016](https://www.sbac.org.br/wp-content/uploads/2017/09/ConsensoOficial_PerfilLipidico_2016_v13.pdf): o LDL sai sem faixa, porque a meta depende do risco.
- **Glicose.** [Diretriz da Sociedade Brasileira de Diabetes](https://diretriz.diabetes.org.br/), para os cortes de 100 e 126. Em 2019, [Szwarcwald e colaboradores](https://doi.org/10.1590/1980-549720190002.supl.2) descrevem os exames da Pesquisa Nacional de Saúde.
- **O que o laudo precisa ter.** RDC 978 de 2025, da Anvisa: referência, limitações do exame e observação sobre amostra fora do ideal.
- **Rim.** A filtração é calculada pela fórmula CKD-EPI de 2021, com creatinina, idade e sexo, sem raça. Só aparece em adultos.

| Exame | Linha | Referência na folha | Unidade |
| --- | --- | --- | --- |
| Hemograma | Hemácias | 3,90 a 5,10 (mulher), 4,30 a 5,80 (homem) | mi/mm³ |
| Hemograma | Hemoglobina | 12,0 a 16,0 (mulher), 13,0 a 17,0 (homem) | g/dL |
| Hemograma | Hematócrito | 35,0 a 47,0 (mulher), 39,0 a 52,0 (homem) | % |
| Hemograma | VCM | 80 a 100 | fL |
| Hemograma | HCM | 26,0 a 33,0 | pg |
| Hemograma | RDW | 11,5 a 15,0 | % |
| Hemograma | Leucócitos | 4.000 a 11.000 | /mm³ |
| Hemograma | Neutrófilos | 40 a 70 | % |
| Hemograma | Linfócitos | 20 a 45 | % |
| Hemograma | Plaquetas | 150 a 400 | mil/mm³ |
| Glicemia de jejum | Glicose | 70 a 99 | mg/dL |
| Creatinina | Creatinina | 0,5 a 1,1 (mulher), 0,7 a 1,3 (homem) | mg/dL |
| Sódio | Sódio | 135 a 145 | mEq/L |
| Potássio | Potássio | 3,5 a 5,1 | mEq/L |
| Aldosterona e renina | Aldosterona | 3 a 23 | ng/dL |
| Aldosterona e renina | Renina | 4,4 a 46,0 | mUI/L |
| TSH | TSH | 0,4 a 4,5 | mUI/L |
| Vitamina B12 | Vitamina B12 | 200 a 900 | pg/mL |
| Ferritina | Ferritina | 15 a 150 (mulher), 30 a 400 (homem) | ng/mL |
| Perfil lipídico | Colesterol total | até 190 | mg/dL |
| Perfil lipídico | HDL | 40 ou mais | mg/dL |
| Perfil lipídico | LDL | conforme o risco | mg/dL |
| Perfil lipídico | Triglicerídeos | até 150 | mg/dL |
| Albumina | Albumina | 3,5 a 5,2 | g/dL |
| Dímero-D | Dímero-D | até 500 | ng/mL |
| INR | INR | 0,8 a 1,2 |  |
| Enzimas do fígado | TGO | até 40 | U/L |
| Enzimas do fígado | TGP | até 40 | U/L |
| Enzimas do fígado | Gama-GT | até 60 | U/L |
| Enzimas do fígado | Fosfatase alcalina | 40 a 130 | U/L |
| Enzimas do fígado | Bilirrubina total | até 1,2 | mg/dL |
| Exame de urina | Densidade | 1.005 a 1.030 |  |
| Exame de urina | pH | 5,0 a 8,0 |  |
| Exame de urina | Leucócitos | até 5 | por campo |
| Exame de urina | Hemácias | até 3 | por campo |
| Proteína e creatinina na urina | Proteína por creatinina | até 0,2 | g/g |
| ECG | Frequência | 50 a 100 | bpm |
| ECG | Intervalo PR | 120 a 200 | ms |
| ECG | QRS | até 110 | ms |
| ECG | QT corrigido | até 460 (mulher), até 450 (homem) | ms |
| Ecocardiograma | Fração de ejeção | 54 ou mais (mulher), 52 ou mais (homem) | % |
| Ecocardiograma | Septo | até 9 (mulher), até 10 (homem) | mm |
| Ecocardiograma | Átrio esquerdo | até 38 (mulher), até 40 (homem) | mm |
| Índice tornozelo-braço | Perna direita | 0,91 a 1,40 |  |
| Índice tornozelo-braço | Perna esquerda | 0,91 a 1,40 |  |
| Polissonografia | Pausas por hora | menos de 5 |  |
| Polissonografia | Menor saturação | 90 ou mais | % |
| Polissonografia | Eficiência do sono | 80 ou mais | % |
| Espirometria | VEF1/CVF depois da bombinha | 0,70 ou mais |  |
| Espirometria | VEF1, do previsto | 80 ou mais | % |
| Espirometria | CVF, do previsto | 80 ou mais | % |

## Como a folha é feita

Um caso continua dizendo só o que importa, numa frase: `"hemoglobina 8,2 g/dL, hemácias pequenas (referência 12 a 16)."`. `LIDOS`, em `gerador/laudos.py`, diz que linhas da folha essa frase preenche. `scripts/laudo.gd` completa o resto dentro da faixa, com um sorteio preso ao nome da pessoa: a mesma folha sai sempre igual. No hemograma as linhas conversam: o hematócrito, o número de hemácias e o HCM saem da hemoglobina e do VCM.

**Um resultado novo num caso precisa de uma linha em `LIDOS`.** O gerador para e diz qual falta.

| No caso | O que é |
| --- | --- |
| `pressa` | `{exame: [{serve, porque, se}]}`, o que se devia fazer quando chegou. Vale a primeira que servir; sem nada, esperar |
| `segunda` | O resultado da segunda coleta, quando a primeira enganou |
| `fila` | `{exame: [dias, dias com prioridade]}` |
| `amostra` | Numa volta, os exames em que foi a própria coleta que saiu diferente, e não a pessoa que mudou depois |

## O que falta conferir

- **Nenhum médico leu** a tabela do que fazer com cada resultado, nem os textos de `gerador/sentidos.py`, que explicam cada linha. São farmacologia e clínica correntes, quase todos sem trecho de fonte.
- **As faixas do ecocardiograma, da espirometria, da polissonografia e do índice tornozelo-braço** são as usuais, sem fonte lida aqui.
- **Os cinco dias da regra de justiça, o ponto de vínculo e a prioridade de um terço** são escolhas do jogo.
- **O RDW não separa falta de ferro de talassemia com certeza.** A ideia é antiga e discutida, e o texto do jogo diz isso.
- **Raio X e ECG ainda são texto.** Falta o traçado e a imagem.
