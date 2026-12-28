# Pulmão, percussão e abdome: sistema e achados dos 33 pacientes

Continuação de [ausculta-cardiaca.md](ausculta-cardiaca.md). **Revela respostas.** Os seis pacientes novos estão no [lote 13](lote-13-tosse.md). Os achados em formato de dados estão em `torax-e-abdome.json`.

Todas as pessoas são inventadas, e quem tem cada achado também. Fontes lidas por trechos em 28/12/2026. Nada foi revisado por médico ou docente.

## O que o jogo deve treinar

O estetoscópio ouve o ar. A percussão mostra o que está debaixo dela. A mão, enquanto a pessoa fala, mostra se o som atravessa. Cada gesto responde a uma pergunta diferente, e nenhum dos três resolve sozinho.

Dois exemplos provam isso. Se o ar **não se ouve** numa base, pode haver líquido ou ar solto entre o pulmão e a parede. A batida separa: surda no líquido, oca no ar. Se a batida é **surda**, pode haver líquido ou pulmão cheio de secreção. A mão separa: o líquido afasta o pulmão da parede e abafa a voz; o pulmão endurecido conduz a voz melhor que o normal.

| O que há ali | Ar que se ouve | Batida | Voz na mão | A mais |
| --- | --- | --- | --- | --- |
| Pulmão normal | Suave, mais longo ao entrar | Clara | Igual dos dois lados | Nada |
| Consolidação (pneumonia) | Soprado e áspero, como no pescoço | Surda | **Mais forte** | Estalos; o sussurro se entende |
| Líquido na pleura | Diminuído ou ausente | Surda | **Mais fraca** | Voz anasalada na borda de cima |
| Ar na pleura | Diminuído ou ausente | **Oca** | Mais fraca | Se for grande, traqueia desviada |
| Brônquio apertado (asma) | Normal ou baixo, saída longa | Clara ou oca | Igual | Assobio ao soltar o ar |
| Enfisema | Baixo dos dois lados | Oca dos dois lados | Mais fraca | Saída longa |
| Líquido no pulmão (coração) | Normal | Clara | Igual | Estalos finos nas bases |
| Embolia | **Normal** | Clara | Igual | Quase nada, e é isso que alarma |

Fontes: Manual MSD, [avaliação do paciente com problemas pulmonares](https://www.msdmanuals.com/pt/profissional/pneumologia/abordagem-do-paciente-pulmonar/avalia%C3%A7%C3%A3o-do-paciente-com-problemas-pulmonares) (2025), [derrame pleural](https://www.msdmanuals.com/pt/profissional/pneumologia/doenças-mediastinais-e-pleurais/derrame-pleural) (julho de 2025), [pneumotórax](https://www.msdmanuals.com/pt/profissional/pneumologia/doenças-mediastinais-e-pleurais/pneumotórax) (julho de 2025) e [DPOC](https://www.msdmanuals.com/pt/profissional/pneumologia/doença-pulmonar-obstrutiva-crônica-e-doenças-relacionadas/doença-pulmonar-obstrutiva-crônica-dpoc) (janeiro de 2026). A percussão na asma, a voz na mão do enfisema e a linha da embolia são semiologia corrente, sem trecho aberto conferido.

### O limite do método

O exame muda a probabilidade. Quase nunca encerra a questão, e o jogo deve corrigir de acordo.

- **Líquido na pleura.** Segundo dados do PubMed, a batida surda aumenta a chance de derrame, com razão de verossimilhança de 8,7. A vibração normal da voz a diminui, com 0,21. A radiografia confirma ([Wong e colaboradores, 2009](https://doi.org/10.1001/jama.2008.937)). O MSD é mais pessimista e diz que a sensibilidade e a especificidade do exame provavelmente são baixas.
- **Pneumonia.** Ainda segundo o PubMed, nenhum achado, nem combinação deles, confirma a pneumonia. O que ajuda é o contrário: sinais vitais normais **e** ausculta normal reduzem bastante a chance (Metlay, Kapoor e Fine, [JAMA 1997;278:1440](https://pubmed.ncbi.nlm.nih.gov/9356004/)).
- **DPOC.** Em 375 pacientes da atenção primária norueguesa, a batida oca teve sensibilidade de 20,8% e especificidade de 97,8%. Quando existe, pesa muito. Quando falta, não diz nada ([Oshaug e colaboradores, 2013](https://doi.org/10.2147/COPD.S47992)).
- **O nome do ruído.** Médicos discordam bastante ao separar estalos finos de grossos, e concordam mais quando basta dizer “há estalos” ([ERS, texto aberto](https://pmc.ncbi.nlm.nih.gov/articles/PMC4854017/)). O jogo aceita “estalos” e não cobra o subtipo.

**Portanto, o jogo premia quem compara os lados, descreve o que percebeu e decide bem.** O nome vem depois, na devolutiva.

## A cena do tórax

A pessoa senta na beira da maca, de costas para quem joga, e cruza os braços para afastar as escápulas. O jogador diz “respira fundo, pela boca”. O som só existe enquanto o tórax se mexe, e por isso a animação da respiração precisa estar no tempo certo do áudio.

### Os pontos

São cinco alturas, sempre em par: ápice, meio e base nas costas; alto na frente; lado, na linha da axila. O pescoço é um ponto extra.

O gesto certo é a **escada**: um ponto, o mesmo ponto do outro lado, desce. Quem ouve um lado inteiro e depois o outro esquece o primeiro. O jogo pode mostrar, na devolutiva, o caminho que o dedo fez.

Duas assimetrias são normais e pegam iniciante. Na frente, à esquerda, o coração deixa a batida mais surda perto do esterno. À direita, embaixo, começa o fígado. São de anatomia; não busquei fonte.

### Ouvir

- Uma respiração inteira por ponto. Trocar antes da saída do ar perde o assobio.
- Estalos: peça para tossir e ouça de novo. Secreção muda de lugar; o líquido do coração cansado, não.
- “Solta com força”: um assobio discreto aparece.
- Muitas respirações fundas seguidas dão tontura. O paciente avisa, e basta esperar. Isto é semiologia corrente, sem fonte conferida.

### Percutir

Uma mão fica encostada, e o dedo da outra bate nela. São dois cliques secos no mesmo ponto. A força não decide; o som, sim.

| Som | Como soa | Onde é normal |
| --- | --- | --- |
| Claro | Grave, com um pouco de duração | Pulmão |
| Surdo (maciço) | Curto, seco, sem eco, como bater na coxa | Fígado, coração, coxa |
| Meio surdo (submaciço) | Entre os dois | Bordas de órgãos |
| Oco (hipersonoro) | Mais grave e mais longo que o claro | Nenhum lugar |
| Tambor (timpânico) | Quase uma nota musical | Barriga, espaço de Traube |

**Ideia para ensinar sem texto:** antes do primeiro paciente, o jogador bate na mesa, na parede oca e na própria coxa da personagem. Aprende os três sons sem uma palavra.

### Sentir a voz

As duas mãos encostam nas costas, e o jogador pede “diga trinta e três”. A tela treme debaixo de cada mão. **Só tem sentido comparar.** Se houver controle com vibração, é o melhor uso possível. Para quem não percebe o tremor, dois anéis que crescem conforme a força.

No MSD, a voz que vira “ei” quando se diz “i” é descrita para o inglês. Em português, o jogo usa a descrição do timbre, anasalado como o de uma cabra, e não promete a troca de vogal.

## A cena do abdome

Deitado, travesseiro na cabeça, joelhos dobrados, braços ao longo do corpo. A ordem muda em relação ao tórax: **olhar, ouvir, percutir e só então apertar.** Mexer na barriga altera os ruídos do intestino ([Lecturio, dezembro de 2025](https://www.lecturio.com/pt/concepts/exame-abdominal/); [roteiro da Universidade Federal de Juiz de Fora](https://www2.ufjf.br/fundamentosenf/files/2019/08/Roteiro-exame-f%C3%ADsico-digest%C3%B3rio1.pdf), sem data).

Antes de tocar, pergunta-se onde dói. **O lugar que dói fica por último.** Quem começa por ele endurece a barriga inteira e perde o resto do exame. O jogo mostra isso no rosto: apertou primeiro onde dói, todos os outros quadrantes passam a responder com careta. Essa mecânica é invenção minha; a regra é de uso corrente.

| Gesto | O que procura | O que o jogo mostra |
| --- | --- | --- |
| Ouvir a barriga | Ruídos presentes | Só depois de alguns segundos parado |
| Percutir do tórax para baixo, à direita | Onde a batida fica surda e onde volta a ser oca | Uma régua mede o fígado: [6 a 12 cm](https://www.lecturio.com/pt/concepts/exame-abdominal/) é o normal |
| Percutir o espaço de Traube, sob as costelas à esquerda | Deve soar oco. Surdo sugere baço grande, ou refeição recente | Batida e nada mais |
| Percutir virado de lado | Se o som surdo muda de lugar, há líquido solto | A pessoa vira, espera 30 segundos |
| Percutir acima do púbis | Surdo quer dizer bexiga cheia demais | O paciente pede para ir ao banheiro |
| Apertar de leve, depois fundo | Dor, massa, endurecimento | O rosto, antes do texto |
| Apertar sob a costela direita e pedir ar | A respiração que para no meio | A animação do tórax trava |
| Bater com a mão fechada nas costas, embaixo das costelas | Dor do rim | Um pulo |

Sobre a bexiga: nem cheia ela costuma ser percebida acima do púbis. Se a batida é surda ali, há [distensão](https://www.msdmanuals.com/pt/profissional/urologia/abordagem-do-paciente-com-problemas-urológicos/avaliação-de-pacientes-com-problemas-urológicos) (MSD, fevereiro de 2026). Sobre o líquido: menos de [1,5 litro](https://www.msdmanuals.com/pt/profissional/hepatologia/abordagem-do-paciente-com-doença-hepática/ascite) pode não aparecer no exame (MSD, agosto de 2025). Sobre soltar a mão de repente para ver se dói: percutir de leve dá a mesma informação com menos sofrimento, e o jogo deve preferir isso. É opinião corrente entre cirurgiões, sem fonte conferida aqui.

**O baço engana a mão.** Segundo dados do PubMed, em 100 internados na Índia, a palpação encontrou 44% dos baços aumentados, com 97% de especificidade; a percussão do espaço de Traube encontrou 67%, com 75% (Dubey e colaboradores, [2000](https://pubmed.ncbi.nlm.nih.gov/11229121/)). Baço que não se palpa não é baço normal.

**A respiração que para também engana.** Ainda segundo o PubMed, esse sinal, o de Murphy, tem razão de verossimilhança de 2,8, e o intervalo de confiança inclui a possibilidade de não ajudar em nada ([Trowbridge e colaboradores, 2003](https://doi.org/10.1001/jama.289.1.80)). Somado a febre e história, muda a conduta. Sozinho, pede ultrassom.

## Quem não deita, e quem não espera

Deitar todo mundo seria bonito e errado. A recusa também é um achado.

| Quem | O que o jogo faz | Por quê |
| --- | --- | --- |
| Geraldo, chegada e “rim” | Cabeceira alta | Deitado reto, falta o ar |
| Geraldo “pior”, Leandro em crise, Luana com falta de ar | Só sentado | “Se eu deitar, eu não respiro.” |
| Wesley “sufocando” | Sentado, sem exame de garganta demorado | Deitar pode fechar a passagem |
| Rita em reação | Exame bloqueado até a adrenalina | Cada segundo aqui é erro |
| Neide, chegada e “sangrou de novo” | Já fica deitada, sem sentar | Pressão baixa |
| Nilton, chegada | O eletrocardiograma vem antes de tudo | O pulmão normal não muda nada |
| Camila, sempre | Tronco alto ou inclinada para a esquerda | O útero pode apertar a veia cava |

As posições são prudência e semiologia corrente, sem fonte aberta conferida. **Rita é o ponto a revisar primeiro:** ela tem pressão baixa, que pede deitar com as pernas elevadas, e falta de ar, que pede sentar. O jogo não escolhe por ela. Aplica a adrenalina, deixa a pessoa na posição em que respira melhor e não permite que ela levante nem ande.

## Os 33 pacientes do jogo

Na chegada, onze têm algo a encontrar no tórax ou na barriga. Outros seis só passam a ter numa das voltas. Dezesseis não têm nada em momento algum. Quase tudo já estava escrito no jogo em uma frase; aqui a frase vira gesto.

### O que é novo de verdade

Só quatro achados não existiam. Cada um foi conferido contra a conduta e os retornos já escritos.

**Fábio, volta “sangrou”.** Base direita com batida surda, voz fraca na mão e quase nenhum ar. O fígado, que já estava a 3 cm do rebordo, agora pode ser medido. É o plasma que saiu dos vasos. [ausculta.md](ausculta.md) já previa isso. *Conduta: nada muda.* O hospital hoje já era a resposta certa. O achado mostra ao jogador **por quê**, e deixa a comparação com a primeira consulta, quando o pulmão estava limpo.

**Igor, chegada, “confirmou”, “sem exame” e “trombose”.** O jogo já dizia que o ar chega pouco às bases. Faltava a explicação: batida meio surda e voz fraca, **iguais dos dois lados**. Com pouca albumina, a água sai do sangue e também se junta na pleura. *Conduta: nada muda.* Ele satura 98% e não tem falta de ar. A tentação a corrigir é radiografar e tratar o pulmão quando o problema está na urina. Em “na nefro”, some.

**Júlia, em todas as versões.** O texto do jogo diz “baço não palpável”, e continua verdadeiro. Mas o espaço de Traube soa mais surdo do que deveria. *Conduta: nada muda, e ganha sentido.* “Sem esporte de contato” já era cobrado. Quem só palpou pode achar que está liberada, sobretudo na volta em que ela pergunta do handebol. A devolutiva precisa dizer que **a batida normal também não liberaria**.

**Dalva, chegada e “esperou”.** A boca do estômago, que já era “cheia ao toque”, soa um pouco surda. *Conduta: nada muda.* A endoscopia com pressa vem da idade, do peso e da anemia. O exame normal não a dispensaria.

### O que já estava escrito e vira gesto

| Paciente | Quando | O que se percebe | O que ensina |
| --- | --- | --- | --- |
| Geraldo | Chegada, “rim” | Estalos finos nas duas bases, batida clara | Estalo com batida clara: a água está dentro do pulmão, não em volta |
| Geraldo | “Melhor”; “pior”; “compensado”, “do hospital” | Raros estalos; estalos até a metade; limpo | A altura dos estalos acompanha a gravidade |
| Nilton | “Fraco” | Estalos nas bases | O mesmo som de Geraldo, por outro caminho |
| Leandro | “Crise” | Assobio dos dois lados, saída do ar longa, batida clara | O pulmão limpo da chegada não protegia |
| Rita | “Reação” | O mesmo assobio | O som é igual ao de Leandro; a pele e a pressão separam |
| Wesley | “Sufocando” | Ruído ao **puxar** o ar, mais forte no pescoço | Ao puxar, a passagem estreita está em cima; ao soltar, embaixo |
| Luana | “Pulmão” | Tudo normal | Falta de ar com exame limpo é alarme, não alívio |
| Tereza | “Febre” | A respiração para sob a costela direita | Na chegada, entre as crises, o mesmo gesto não dói |
| Lourdes | Todas | Barriga distendida que soa como tambor, sem dor, com ruídos | Gás de intestino preso |
| Lourdes | “Tricíclico” | Além disso, uma bola surda acima do púbis | Batida oca e batida surda na mesma barriga: gás e urina |
| Camila | Todas | Útero até o umbigo, batida surda, sem endurecer. Em “pouco líquido”, mais baixo | A barriga também conta a idade da gestação |
| Neide | Todas | Dor leve na boca do estômago, sem defesa | Barriga macia não exclui sangramento |
| Lúcia; Jorge | Chegada e onde o jogo já diz | Dor leve na boca do estômago | O exame é igual nos dois. A história é que os separa |
| Valdir, Hélio | Todas | Barriga grande que soa oca; o som não muda ao virar | Gordura não é líquido. Em Valdir, tudo chega mais baixo, por igual |

**Leandro e Rita, Geraldo e Nilton, Lúcia e Jorge** são pares com o mesmo exame e destinos diferentes. É de propósito.

### Os que são normais em tudo

Marlene, Rosa, Ivone, Edson, Cláudia, Márcio, Taís, Renato, Osvaldo, Priscila, Caio, Diego, Sônia, Vera e Fátima. Some-se a eles Luana, cujo exame não muda nem com a embolia. O tórax e o abdome também são normais em Fábio, Leandro, Rita, Wesley, Tereza e Nilton na chegada.

- **Priscila** tosse a consulta inteira e tem o pulmão limpo.
- **Osvaldo** e **Sônia** têm pés inchados e pulmão limpo. Isso enfraquece a ideia de coração, sem excluí-la.
- **Diego** tem febre e linfonodos como Júlia, mas o Traube soa oco. O exame não separa os dois com segurança: o teste separa.

### O que deixei de fora de propósito

- **Líquido na pleura de Geraldo.** Acontece na insuficiência cardíaca, mas borraria a diferença entre estalo e batida surda, que ele ensina.
- **Fígado grande em Geraldo e gânglio acima da clavícula em Dalva.** O primeiro não está no caso. O segundo mudaria o prognóstico dela, que hoje pode ter uma lesão pequena.
- **Atrito em Luana.** Premiaria quem demora a chamar o SAMU.
- **Fígado e barriga de Rogério, do lote 10.** Ele bebe, e a tentação é grande. Um fígado doente mudaria a retirada do remédio.

## Os lotes que ainda não entraram

| Paciente | Lote | Achado |
| --- | --- | --- |
| Zilda | 7 | Estalos finos nas bases, batida clara. Igual a Geraldo |
| Otávio | 7 | Ar baixo, saída longa, assobio fraco, batida oca, **dos dois lados** |
| Simone | 9 | Pula com a batida da mão fechada nas costas, à direita |
| Patrícia | 7 | Tudo normal, como Luana |
| Os demais dos lotes 6 a 12 | | Normal, salvo Ivanilda, do lote 12, com estalos finos nas bases |

Otávio e Davi, do lote 13, têm a mesma batida oca. Dos dois lados e há anos, é enfisema. De um lado só e desde ontem, é ar solto.

## O resto do exame, com o que o jogo já tem

O jogo já guarda textos de exame que hoje aparecem num clique. Quase todos têm um gesto próprio. **Nenhum precisa de texto clínico novo.**

| Texto que já existe | Gesto | Onde | Quem ganha mais |
| --- | --- | --- | --- |
| Pernas | Segurar o dedo na canela e soltar. A marca demora a sumir | Maca, deitado | Geraldo, Sônia, Vera, Igor, Luana |
| Medida das panturrilhas | Passar a fita, à mesma altura nas duas | Maca | Luana, Igor |
| Pulsos dos pés | Dois dedos no dorso do pé e atrás do tornozelo | Maca | Armando, do lote 11 |
| Veias do pescoço | Subir a cabeceira a 45 graus e olhar de lado | Maca | Geraldo |
| PA em pé | Medir deitado, levantar, medir de novo | Maca e em pé | Lourdes, Marlene |
| Garganta | Lanterna e abaixador. O paciente pode ter ânsia | Sentado | Lote 3 inteiro |
| Pescoço e axilas | Dedos em círculo, na frente e atrás | Sentado | Júlia, Caio, Diego |
| Local da dor | Apertar o osso, dar quatro passos | Maca e corredor | Renato |
| Prova do laço | Manguito inflado, esperar, contar pontos num quadrado | Sentado | Fábio |
| Neurológico | Martelo no joelho e no tornozelo | Beira da maca | Márcio na volta com tremor |
| Mucosas | Puxar a pálpebra de baixo | Sentado | Neide, Dalva |

**Minha sugestão de ordem:** pernas e panturrilhas primeiro. O gesto é simples, a animação é bonita e cinco pacientes já têm a resposta escrita. Depois, pescoço a 45 graus. A garganta em terceiro.

**O tempo é parte do exame.** Se cada gesto custar minutos do dia, o jogador aprende a escolher. Examinar tudo em todo mundo não é rigor: é falta de hipótese. A exceção é o que muda a segurança.

**Respeito.** O jogo avisa antes de tocar, cobre o que não está sendo examinado, aquece o estetoscópio e oferece alguém junto no exame do tórax e do abdome. Exame íntimo continua só em texto, como já estava no lote 9.

## Como corrigir o jogador

- **Comparou os dois lados e descreveu:** acerto completo, mesmo sem nome.
- **Achou a base surda e não testou a voz:** acerto parcial. A devolutiva mostra o que faltou para separar líquido de pneumonia.
- **Ouviu um lado só:** a devolutiva mostra o caminho do dedo.
- **Marcou achado que não existe:** pesa mais do que perder um achado que não muda a conduta.
- **Pulmão limpo usado como prova de que está tudo bem:** é o erro de Luana, e o mais grave da tela.
- **Exame demorado em emergência:** cada gesto além do necessário atrasa o socorro.

## Os sons

O arquivo traz, por ponto, quanto ar se ouve, o tipo de batida, a força da voz e os ruídos a mais. **Todos os números são invenção minha para a síntese.** A direção é que vem das fontes.

Para comparar com pulmões de verdade, há uma [coleção aberta da Universidade de Ciência e Tecnologia da Jordânia](https://data.mendeley.com/datasets/jwyy9np4gv/3), com cerca de 112 pessoas, som normal, assobios e estalos, separados por zona do tórax. A licença é CC BY 4.0, que permite usar com citação: Fraiwan e colaboradores, Mendeley Data, versão 3, 2021, DOI 10.17632/jwyy9np4gv.3. Percussão gravada em coleção aberta eu não procurei.

Os estalos finos parecem cabelo esfregado perto da orelha. O assobio é uma nota contínua, e a [separação entre agudo e grave](https://pmc.ncbi.nlm.nih.gov/articles/PMC4854017/) costuma ser feita em 200 Hz. A batida clara e a oca são graves e podem sumir em caixa de som pequena, como as bulhas do coração. Vale o mesmo aviso de usar fone.

## Onde as fontes divergem

| Ponto | Situação | No jogo |
| --- | --- | --- |
| Exame para líquido na pleura | A revisão de 2009 dá bom peso à batida surda; o MSD diz que o exame provavelmente é pouco preciso | O achado leva à radiografia, nunca ao tratamento direto |
| Percutir ou palpar o baço | Um estudo indiano favorece Traube como triagem; [outro](https://pubmed.ncbi.nlm.nih.gov/9567500/), com 80 pessoas magras, favorece a palpação | Vale fazer os dois |
| Batida oca na DPOC | A página do MSD sobre DPOC não a cita; o estudo norueguês a considera o sinal mais forte | Presente em Otávio |

## O que falta conferir

- Um docente precisa ouvir os sons e ler a primeira tabela.
- A posição de Rita e a de Camila.
- O baço de Júlia, a pleura de Igor e a de Fábio são plausíveis e frequentes nas doenças deles, mas a frequência não foi buscada.
- O roteiro de Juiz de Fora não tem autor nem data na página.
- As páginas do MSD, da Lecturio e da ERS foram lidas por resumo de ferramenta. Os estudos do PubMed, pelo resumo.
- Todas as falas e mecânicas são inventadas.
