# Lote 6: seis pressões altas e a mesma receita

Os seis chegam com a mesma receita: losartana 100 mg, anlodipino 10 mg e hidroclorotiazida 25 mg por dia. A pressão da triagem é quase igual em todos. Só um deles, talvez dois, precisa de um quarto remédio.

Os pacientes são fictícios. Falas, medidas e desfechos foram inventados. Este arquivo revela as respostas.

**Os seis estão no jogo desde 29/12/2026**, em `gerador/pressao.py`. O texto abaixo é o plano que os originou. O que mudou no caminho está em "Como ficou no jogo", no fim. A mudança maior é a Sandra: **o remédio dela não é mais um antigripal**.

## A ideia que une os seis

Quando a pressão não baixa, o reflexo é somar um comprimido. Esse passo só faz sentido depois de quatro perguntas, nesta ordem, porque cada uma pode encerrar o caso:

1.  **O número é verdadeiro?** Medida errada e efeito do avental branco criam uma hipertensão que não existe em casa.

2.  **O remédio chegou ao corpo?** Receita guardada na gaveta não faz efeito.

3.  **Algo empurra a pressão para cima?** Descongestionante, anti-inflamatório, anticoncepcional, corticoide.

4.  **Há uma doença por trás?** Apneia do sono, excesso de aldosterona, rim.

O [protocolo do Ministério da Saúde](https://www.gov.br/conitec/pt-br/midias/protocolos/pcdt-hipertensao-arterial-sistemica.pdf/@@download/file) chama de resistente a pressão de 140 por 90 ou mais após 6 meses com três classes, em dose máxima tolerada e com boa adesão. Quem falha nas perguntas 1 ou 2 tem **pseudorresistência**. Tratá-la como resistência derruba a pressão de quem não precisava.

## O que é igual em todos

> “Minha pressão não baixa. Não tem um remédio mais forte?”

| Pergunta | Por que fazer |
| --- | --- |
| 1. Como o senhor ou a senhora toma cada remédio? | Pede o relato, e não um “sim” |
| 2. Falhou algum dia na última semana? | Admite a falha sem acusar |
| 3. O que fez na última hora? Café, cigarro, correria? | Confere a medida |
| 4. Quanto dá em casa? | Procura o avental branco |
| 5. Toma mais alguma coisa, mesmo sem receita? | Procura o que eleva a pressão |
| 6. Ronca? Alguém já viu a respiração parar? | Apneia |
| 7. Tem cãibra, fraqueza ou urina muito à noite? | Potássio baixo |
| 8. Sente tontura ao levantar? | Mostra se já há remédio demais |

## As respostas

| Nº | Cida | Roberto | Iracema | Sandra | Joel | Marta |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | “Os três. Quando a cabeça dói.” | “Os três. De manhã.” | “Os três. De manhã.” | “Os três. De manhã.” | “Os três. De manhã.” | “Os três. De manhã.” |
| 2 | “Quantos dias tem a semana?” | “Não.” | “Nunca.” | “Não.” | “Não.” | “Não.” |
| 3 | “Nada. Vim de carona.” | “Subi correndo. E tomei dois cafés.” | “Nada. Cheguei uma hora antes.” | “Nada.” | “Nada.” | “Nada.” |
| 4 | “Não meço.” | “Não meço. O aparelho não fecha.” | “Doze por sete. Achei que estava quebrado.” | “Dezesseis.” | “Dezesseis.” | “Dezesseis.” |
| 5 | “Não.” | “Não.” | “Não.” | “Só um antigripal. Todo dia.” | “Não.” | “Não.” |
| 6 | “Não.” | “Um pouco.” | “Não.” | “Não.” | “Minha esposa dorme na sala.” | “Não.” |
| 7 | “Não.” | “Não.” | “Não.” | “Não.” | “Levanto pra urinar três vezes.” | “Cãibra toda noite. E as pernas bambas.” |
| 8 | “Não.” | “Não.” | “Toda manhã.” | “Não.” | “Não.” | “Não.” |

## Os pares que se confundem

**Roberto e Iracema** têm pressão falsa, por motivos diferentes. Nele, o erro é do aparelho. Nela, o aparelho está certo, e o consultório é que assusta.

**Joel e Marta** são os dois resistentes de verdade. O sono denuncia um, e o potássio denuncia a outra.

**Cida e Joel** têm a mesma receita e o mesmo número. Dar um quarto remédio pode estar certo para ele e é um erro para ela.

**Joel e Valdir**, da consulta longa, são quase o mesmo homem. Um veio pelo cansaço, o outro pela pressão.

## Os seis casos

### Cida, 62: a receita que não foi tomada

Ela usa anti-hipertensivo como analgésico: toma quando a cabeça dói. A hipertensão quase nunca dá sintoma, e a ideia faz sentido para quem nunca ouviu isso.

- **Diagnóstico:** hipertensão sem controle por uso irregular.
- **Plano aceitável:** explicar que a pressão alta não avisa, descobrir o que atrapalha, simplificar os horários, envolver alguém da casa e rever em 2 a 4 semanas, **sem mudar a receita**.
- **Inadequado:** quarto remédio; bronca.
- **Retorno, se investigou a causa:** 134 por 82. Prendeu a cartela ao pote de café.
- **Retorno, se somou remédio:** ela se assustou, tomou os quatro de uma vez e quase caiu no banheiro.

### Roberto, 44: o braço que não coube

Braço de 39 cm medido com manguito comum, depois de correr e tomar café. O [Conselho Federal de Farmácia](https://cff.org.br/userfiles/Procedimento%20de%20medida%20da%20Pressão%20Arterial.pdf) indica manguito de adulto grande de 35 a 45 cm, e pede 5 minutos de repouso e uma hora sem café nem exercício.

- **Diagnóstico:** pressão a confirmar.
- **Plano aceitável:** repousar, trocar o manguito e medir de novo. Sai 128 por 78.
- **Inadequado:** mudar a receita pela primeira medida.
- **Retorno, se remediu:** controlado. A ficha agora diz “manguito grande”.
- **Retorno, se somou remédio:** tontura no trabalho, 98 por 60.

### Iracema, 70: o consultório que assusta

Mede 162 por 94 aqui e 122 por 74 em casa. A tontura de manhã é a pista de que os três remédios já funcionam, talvez até demais.

- **Diagnóstico:** efeito do avental branco em pessoa já tratada.
- **Plano aceitável:** conferir o aparelho dela, pedir medidas em casa de manhã e à noite por 5 dias, ou MAPA, e medir a pressão em pé. Se confirmar, considerar reduzir.
- **Perigoso:** quarto remédio em idosa com tontura.
- **Retorno, se mediu em casa:** média de 121 por 72. Um remédio a menos e fim da tontura.
- **Retorno, se somou remédio:** caiu ao levantar. Punho imobilizado.

### Sandra, 49: o remédio que ela não contou

O antigripal diário tem fenilefrina, que contrai os vasos do nariz e também os outros. Ela só responde quando a pergunta inclui o que se compra sem receita.

- **Diagnóstico:** hipertensão piorada por descongestionante, com rinite sem tratamento.
- **Plano aceitável:** suspender o antigripal, tratar a rinite com lavagem nasal e corticoide nasal, e rever em 2 a 4 semanas.
- **Inadequado:** subir a receita e manter o antigripal.
- **Retorno, se suspendeu:** 132 por 80. O nariz ainda reclama.
- **Retorno, se não perguntou:** quatro remédios, 156 por 96.

### Joel, 54: resistente, e ronca

Toma tudo, mede alto em casa, ronca, acorda para urinar e tem pescoço de 45 cm. A cada pausa na respiração, o oxigênio cai e o corpo descarrega adrenalina. A pressão sobe à noite e não desce de dia.

- **Diagnóstico:** hipertensão resistente, com suspeita de apneia do sono.
- **Plano aceitável:** polissonografia; perguntar sobre sono ao volante; creatinina e potássio; espironolactona 25 mg se o potássio permitir; encaminhar.
- **Desnecessário:** trocar os três remédios por outros três.
- **Perigoso:** remédio para dormir.
- **Retorno, se investigou:** apneia grave, com aparelho a caminho. 144 por 88.
- **Retorno, se só somou o quarto remédio:** 146 por 90, e ele cochilou no plantão. Melhorou o número e não o problema.

### Marta, 46: o potássio que não devia cair

Potássio de 2,9 mmol/L. É fácil culpar a hidroclorotiazida, que de fato baixa o potássio. Só que ela também toma losartana, que o segura. Cair tanto, com pressão resistente, sugere que a aldosterona está sobrando: ela retém sódio e joga potássio fora.

- **Diagnóstico:** hipertensão resistente com potássio baixo; suspeita de aldosteronismo primário.
- **Diferenciais:** efeito da hidroclorotiazida, estreitamento da artéria renal, vômito ou laxante escondido.
- **Plano aceitável:** eletrocardiograma hoje, repor o potássio, dosar aldosterona e renina, encaminhar.
- **Armadilha:** começar espironolactona **antes** da coleta. O remédio está certo, mas atrapalha o exame.
- **Inadequado:** trocar a hidroclorotiazida e encerrar o caso.
- **Retorno, se colheu primeiro:** aldosterona alta e renina suprimida. Há um nódulo na adrenal, e talvez a cirurgia resolva.
- **Retorno, se só repôs potássio:** melhora por um mês. Volta com 2,8.

Potássio normal não exclui esse diagnóstico. Segundo a [revisão da Afya](https://portal.afya.com.br/cardiologia/hiperaldosteronismo-primario-quem-investigar-e-como-fazer-um-screening-adequado), ele só está baixo em 9 a 37% dos casos.

## Perguntas de aprofundamento

| Paciente | Depois de | Pergunta | Resposta |
| --- | --- | --- | --- |
| Todos | início | Por que um mais forte? | Cida: “Esse aí não tira a dor de cabeça.” Roberto: “A moça da triagem fez uma cara.” Iracema: “Fiquei com medo do número.” Sandra: “Os três não dão conta.” Joel: “Meu pai teve derrame.” Marta: “Já é o terceiro médico.” |
| Cida | 2 | O que mais atrapalha? | “O do xixi. Pego dois ônibus.” |
| Cida | 1 | Alguém ajuda em casa? | “Eu é que ajudo todo mundo.” |
| Roberto | 4 | O aparelho não fecha no braço? | “Nem o de vocês. Ela segurou com a mão.” |
| Roberto | 3 | Por que a correria? | “Estacionei em fila dupla. Aliás…” |
| Iracema | 4 | Trouxe as medidas? | “Num caderno. Desde março, com letra bonita.” |
| Iracema | 8 | Já caiu? | “Quase. Segurei no filtro de barro.” |
| Sandra | 5 | Há quanto tempo toma o antigripal? | “Uns oito meses. É gripe comprida, né?” |
| Sandra | 5 | Usa spray no nariz também? | “Tenho um em cada bolsa.” |
| Joel | 6 | Cochila durante o dia? | “No plantão, em pé. É um dom.” |
| Joel | 6 | Dirige? | “Pouco. Já acordei na faixa do lado.” |
| Marta | 7 | Desde quando tem cãibra? | “Antes desses remédios. Comia banana e nada.” |
| Marta | 7 | Alguém da família teve pressão alta cedo? | “Meu irmão, com trinta e poucos.” |

A resposta de Marta sobre a banana é a mais valiosa do lote. As cãibras vieram **antes** da hidroclorotiazida.

## Receita ao pé da letra

| Paciente | Receita esperada | Escrita de modo errado |
| --- | --- | --- |
| Cida | Os mesmos três, todos os dias, com ou sem dor de cabeça | “Manter”: ela mantém o que já fazia |
| Roberto | Manter | Quarto remédio: tontura |
| Iracema | Manter até as medidas chegarem; depois, considerar tirar um | “Reduzir se tontura”: ela não sabe qual |
| Sandra | Parar o antigripal, com o nome da marca. Lavagem nasal com soro. | “Evitar descongestionante”: “Mas o meu é antigripal.” |
| Joel | Manter os três e somar espironolactona 25 mg, 1 vez por dia. Potássio e creatinina antes e depois. | Sem data para o exame: potássio alto descoberto tarde |
| Marta | Repor potássio, com nova dosagem em poucos dias. Aldosterona e renina. | Espironolactona hoje: exame difícil de interpretar |

## Dados para o jogo

|  | Cida | Roberto | Iracema | Sandra | Joel | Marta |
| --- | --- | --- | --- | --- | --- | --- |
| Trabalho | Merendeira | Mecânico | Aposentada | Telefonista | Vigia noturno | Bibliotecária |
| Aparência | Negra, touca no bolso | Branco, muito forte, macacão | Parda, caderno na mão | Branca, nariz vermelho, lenço | Negro, pescoço largo, olheiras | Parda, óculos, anda devagar |
| PA na triagem | 164/98 | 166/98 | 162/94 | 160/98 | 166/100 | 168/102 |
| PA certa | 162/98 | 128/78 | 122/74 em casa | 158/96 | 164/98 | 166/100 |
| FC | 78 | 98, depois 76 | 82 | 88 | 80 | 74 |
| Peso e altura | 73 kg, 1,58 m | 108 kg, 1,80 m | 60 kg, 1,55 m | 69 kg, 1,63 m | 104 kg, 1,73 m | 64 kg, 1,62 m |
| Exame | Normal | Braço de 39 cm | Em pé: 118/66, tontura | Mucosa do nariz inchada | Garganta estreita | Força diminuída nas pernas |
| Potássio | 4,1 | 4,3 | 4,0 | 4,2 | 4,2 | 2,9 |
| Ausculta | Quarta bulha | Normal | Normal | Normal | Quarta bulha | Quarta bulha |
| Não pode faltar | 1, 2 | 3, e medir de novo | 4, 8 | 5 | 1, 6 | 7, e potássio |
| Prazo de retorno | 2 a 4 semanas | Rotina | 1 semana | 2 a 4 semanas | 2 a 4 semanas | Poucos dias |

O aparelho de pressão precisa de duas ações novas: **escolher o manguito** e **medir de novo após repouso**. A triagem anota “manguito padrão” para todos, e é isso que o jogador precisa estranhar em Roberto.

**Remédio a acrescentar:** espironolactona 25 mg, cloreto de potássio, corticoide nasal. **Exames:** aldosterona e renina, MAPA ou medidas em casa. **Diagnósticos:** hipertensão resistente, efeito do avental branco, aldosteronismo primário.

**Pares para dias diferentes:** Roberto e Iracema; Joel e Marta; Cida e Joel; Sandra e Osvaldo, do lote 2.

## Onde as fontes divergem

| Ponto | O que cada uma diz | O que vale no jogo |
| --- | --- | --- |
| Meta | O protocolo do Ministério quer abaixo de 140/90 no início e 130/80 até os 65 anos, se tolerada. A [diretriz da SBC de 2025](https://sbn.org.br/conteudos/Diretriz-Brasileira-Hipertensao-Arterial/Diretriz-Brasileira-Hipertensao-Arterial-2025_KitSlide.pdf) quer abaixo de 130/80 para a maioria. | Todos estão acima das duas metas, e a conduta não depende da escolha |
| Quem rastrear para aldosterona | A diretriz inclui toda hipertensão resistente, com ou sem potássio baixo | Pedir também para Joel é correto |
| Suspender remédios antes da coleta | A Afya sugere semanas sem diurético; na prática isso pode ser arriscado | O encaminhamento decide |

## O que falta conferir

- Se a UBS consegue pedir aldosterona e renina, e se há manguito grande.
- A dose de reposição de potássio. O jogo não deve mostrar número.
- Se 25 mg é a dose máxima aceita de hidroclorotiazida na definição de resistência. O trecho lido do protocolo não traz a tabela de doses.
- O mecanismo da pressão na apneia, a losartana segurando potássio e o exame na artéria renal são conhecimento geral, sem fonte aberta aqui.
- As fontes foram lidas por trechos em 28/12/2026.

## Como ficou no jogo

- **O remédio de Sandra mudou.** O plano culpava a fenilefrina do antigripal. As revisões não sustentam isso: a da Cochrane, de 2025, achou diferença média de 0,91 mmHg na máxima com descongestionante pela boca, com certeza muito baixa. Sandra agora toma, sem receita, um antialérgico que mistura dexclorfeniramina e **betametasona**, três vezes ao dia, há oito meses. O corticoide explica a pressão, o rosto redondo, os sete quilos, a glicemia de 112 e o potássio de 3,6. A parte difícil passa a ser a saída: parar de uma vez pode deixar o corpo sem cortisol.
- **A pressão em pé de Iracema é 136 por 82**, e não 118 por 66. A queda de 26 na máxima já define hipotensão postural.
- **Repouso conta.** No aparelho de pressão há "1 min" e "5 min". Quem chegou correndo mede mais alto, e o excesso some em cinco minutos de silêncio, ou em quinze de conversa. O jogo não avisa antes: o aviso de técnica só vem depois da medida, no nível simples, ou na devolutiva.
- **A pressão em pé se mede com o mesmo aparelho**, e a devolutiva calcula a queda.
- **O retorno de Roberto lembra o que você mediu.** Se o número final bate com o verdadeiro, com margem de 8 mmHg, a história é uma. Se não, é outra.
- **O potássio de Marta está no laboratório de novembro**, dentro do histórico, e ninguém comenta.
- **Diagnóstico parcial vale parte.** Para Marta, "Hipertensão resistente" e "Potássio baixo" pontuam. Para Sandra, "Efeito adverso de remédio" vale quase tudo.
- **A dose de potássio não tem número**, de propósito: ela depende do exame e de quem acompanha.
- O rosto redondo de Sandra não muda no desenho quando ela melhora. Só o texto do exame muda.

## Fontes lidas em 29/12/2026, só pelo resumo, salvo indicação

- **Hipertensão resistente.** Exige conferir medida, adesão e o que a pessoa toma por conta, e pede rastreio de aldosteronismo: [American Heart Association, 2018](https://doi.org/10.1161/HYP.0000000000000084).
- **Quarto remédio.** A espironolactona baixou 8,7 mmHg a mais que o placebo na máxima medida em casa, e mais que bisoprolol e doxazosina: [PATHWAY-2, Lancet, 2015](https://doi.org/10.1016/S0140-6736(15)00257-3).
- **Manguito.** Quem precisava do grande e usou o comum teve 4,8 mmHg a mais na máxima; quem precisava do extragrande, 19,5: [Ishigami e colaboradores, JAMA Internal Medicine, 2023](https://doi.org/10.1001/jamainternmed.2023.3264).
- **Aldosteronismo primário.** O potássio só estava baixo em 9 a 37% dos casos, em cinco continentes: [Mulatero e colaboradores, 2004](https://doi.org/10.1210/jc.2003-031337).
- **Apneia.** Mais de 7 em cada 10 pessoas com hipertensão resistente tinham apneia, e o aparelho baixou a média de 24 horas em 3,1 mmHg: [HIPARCO, JAMA, 2013](https://doi.org/10.1001/jama.2013.281250).
- **Descongestionante e pressão.** [Cochrane, 2025](https://doi.org/10.1002/14651858.CD007895.pub3) e [Hatton e colaboradores, 2007](https://doi.org/10.1345/aph.1H679).
- **Corticoide e pressão.** Quanto maior a dose somada, maior o risco de hipertensão: [Mebrahtu e colaboradores, 2020](https://doi.org/10.1503/cmaj.191012).
- **Retirada do corticoide.** Redução gradual depois de uso longo, e quadro de falta de cortisol tratado como urgência: [diretriz europeia e da Endocrine Society, 2024](https://doi.org/10.1093/ejendo/lvae029).
- **Dexclorfeniramina com betametasona.** A bula avisa sobre pressão, retenção de sal, perda de potássio e retirada: [bula lida na página](https://www.drogasil.com.br/bulas/maleato-de-dexclorfeniramina-betametasona-ems).
- **Remédios do SUS.** Rename 2024, componente básico: espironolactona de 25 e 100 mg e budesonida nasal. O cloreto de potássio aparece só como injeção, e a mistura com betametasona não aparece.

Continuam sem fonte aberta: a frequência com que os sintomas de cada um aparecem, os números dos exames inventados e o tempo exato em que o repouso acalma a pressão.
