# Quem volta meses depois

**Este arquivo revela desfechos.** É o raciocínio do que há em `gerador/meses.py`. Nenhum médico ou docente leu.

A maior parte dos erros de um posto não aparece no dia. A pessoa sai, some, e volta em março com alguma coisa que nasceu em outubro. Ou volta em março com outra doença, e quem atende passa a noite achando que errou. As duas coisas estão aqui, e por isso a pergunta do jogo não é "onde você errou?", e sim **"de onde veio esta volta?"**.

## Como funciona

1. **Quem sai com volta marcada** volta no dia, como antes.
2. **Quem sai sem volta marcada** pode aparecer sozinho. Se piorou, em 28 dias. Se continua igual, em 56, e depois da terceira consulta desiste. Se sarou, não vem. A agenda não avisa: a pessoa aparece na sala de espera, "sem hora".
3. **Meses depois**, em treze pacientes, algo acontece com quem saiu sem volta e deixou a condição para trás. São quinze voltas: dez vêm de algo que se fez ou se deixou de fazer, e cinco não.
4. **Resultado grave esquecido.** Quem tem um resultado urgente na bandeja, arquivado ou nunca aberto, e não tem volta marcada, aparece por conta própria antes disso: em 14 dias se ninguém leu; se foi arquivado, em 7 quando o caso era de hospital e em 28 quando era de telefonema.
5. **Mandar o agente de saúde procurar** alguém troca a surpresa por uma visita no dia seguinte, e a pessoa diz que foram chamá-la.

Na consulta, a aba Diagnóstico abre com a pergunta e oito respostas, sempre as mesmas, das quais se escolhem até duas. **Não vale nota.** A devolutiva abre em "O caminho", a linha do tempo com o que se fez em cada consulta. Em vermelho está o que trouxe a pessoa de volta; tracejado, o que ficou de fora; a linha pontilhada é o tempo sem volta marcada. Nas cinco que não são erro, nada fica vermelho.

As perguntas dessas consultas são as mesmas nos treze pacientes. Se cada um tivesse as suas, a lista entregaria a resposta.

Os 28, 56, 14 e 7 dias, e o dia de cada volta, são escolhas do jogo. O que acontece com cada pessoa é **o que pode acontecer, e não o que sempre acontece**; quando é raro, a devolutiva diz.

## As dez que vêm de alguma coisa

| Quem | Dias | O que a trouxe de volta | O que sustenta |
| --- | --- | --- | --- |
| Lúcia | 150 | Omeprazol sem data para acabar. Quando ela para, queima | Reimer 2009: entre voluntários sem azia, 44% tiveram sintomas ao parar oito semanas de esomeprazol, contra 15% com placebo. **Eram pessoas saudáveis**; em quem já tinha dispepsia, o tamanho do efeito é discutido |
| Priscila | 150 | Tomou antibiótico para um vírus, e agora pede o mesmo | Little 1997: quem recebeu antibiótico na garganta voltou mais por ela, 38% contra 27% |
| Caio | 21 | Garganta de estreptococo sem antibiótico, e febre reumática | Spinks 2021 (Cochrane): o antibiótico reduz o risco, razão de chances de 0,36. Gewitz 2015: critérios de Jones. **É raro**, e os ensaios que mostram a redução são antigos |
| Marlene | 130 | Parou o antidepressivo porque melhorou | ANTLER, 2021, mostra que parar aumenta a recaída. O prazo de seis meses ou mais depois da melhora é das diretrizes, citado de memória |
| Jorge | 110 | Tirou o naproxeno e tomou o diclofenaco do vizinho | Sangramento por anti-inflamatório: farmacologia corrente, sem trecho aberto aqui |
| Conceição | 95 | Antibiótico para bactéria sem sintoma | Cai 2015: em mulheres com infecção de repetição, tratar a bactéria sem sintoma levou a mais recorrência, 69,6% contra 37,7%, e a mais resistência. **Eram mais novas do que ela** |
| Vanessa | 50 | Exame no lugar da explicação | Rolfe 2013: em 14 ensaios, exame em quem tem pouca chance de doença não tranquilizou. O'Sullivan 2018: achados por acaso em imagem são comuns. Gore 2017: lesão do fígado menor que 1 cm, em quem tem risco baixo, dispensa acompanhamento |
| Cida | 170 | A receita venceu, e ninguém marcou a volta | Pressão muito alta sem sintoma não é emergência: conduta das diretrizes, sem trecho aberto aqui |
| Diego | 200 | Um quadro que pedia teste de HIV, sem o teste. Volta com herpes-zóster | HIDES I, 2013: oito doenças em que mais de 1 em cada 1.000 pessoas testadas tem HIV; o herpes-zóster é uma delas |
| Rafael | 70 | Uretrite tratada sem o teste de sífilis e sem volta | Protocolo Brasileiro de IST, 2020. O texto do jogo admite que o teste do primeiro dia provavelmente viria negativo: o que faltou foi repetir |

## As cinco que não vêm

| Quem | Dias | O que houve | Por que está aqui |
| --- | --- | --- | --- |
| Hélio | 140 | O refluxo voltou depois de um tratamento certo e parado na hora certa | Doença que vai e volta. A americana, de 2022, propõe endoscopia para quem recai ao parar; a britânica aceita voltar ao remédio. A taxa de recaída não foi conferida |
| Priscila | 150 | Da outra vez era vírus, e agora são placas, febre e linfonodos | Acertar da última vez não decide a próxima |
| Caio | 75 | Torceu o pé, e a mãe lembrou da conversa sobre garganta e junta | A garganta tinha sido tratada. O sinal que faz pensar em febre reumática não está lá |
| Ivone | 160 | Recaiu depois de uma retirada bem feita, e veio em três semanas | ANTLER: 56% de recaída em um ano para quem parou, 39% para quem continuou. **Lá só entrou quem tinha dois episódios ou mais, ou usava havia mais de dois anos** |
| Larissa | 120 | Outra cistite | Foxman 1990: 26,6% tiveram outra em seis meses. Hábitos quase não separavam quem repetia |

## Fontes

Lidas por trecho ou resumo em 29/12/2026.

- Little P e outros. BMJ, 1997. [10.1136/bmj.315.7104.350](https://doi.org/10.1136/bmj.315.7104.350)
- Spinks A e outros. Cochrane, 2021. [10.1002/14651858.CD000023.pub5](https://doi.org/10.1002/14651858.CD000023.pub5)
- Gewitz MH e outros. Critérios de Jones. Circulation, 2015. [10.1161/CIR.0000000000000205](https://doi.org/10.1161/CIR.0000000000000205)
- Sociedade Brasileira de Pediatria. [Novos critérios para febre reumática](https://www.sbp.com.br/fileadmin/user_upload/2012/12/Novos-critrios-para-Febre-Reumtica-Site-003.pdf): duas a três semanas depois da garganta, benzatina a cada 21 dias
- Duffy L e outros. ANTLER. Health Technology Assessment, 2021. [10.3310/hta25690](https://doi.org/10.3310/hta25690)
- Reimer C e outros. Gastroenterology, 2009. [10.1053/j.gastro.2009.03.058](https://doi.org/10.1053/j.gastro.2009.03.058)
- Katz PO e outros. Refluxo, ACG. 2022. [10.14309/ajg.0000000000001538](https://doi.org/10.14309/ajg.0000000000001538)
- Cai T e outros. Clinical Infectious Diseases, 2015. [10.1093/cid/civ696](https://doi.org/10.1093/cid/civ696)
- Foxman B. American Journal of Public Health, 1990. [10.2105/ajph.80.3.331](https://doi.org/10.2105/ajph.80.3.331)
- Rolfe A, Burton C. JAMA Internal Medicine, 2013. [10.1001/jamainternmed.2013.2762](https://doi.org/10.1001/jamainternmed.2013.2762)
- O'Sullivan JW e outros. BMJ, 2018. [10.1136/bmj.k2387](https://doi.org/10.1136/bmj.k2387)
- Gore RM e outros. Lesões do fígado achadas por acaso, ACR. 2017. [10.1016/j.jacr.2017.07.018](https://doi.org/10.1016/j.jacr.2017.07.018), lido por [este resumo](https://www.ctisus.com/learning/pearls/liver/incidentalomas)
- Sullivan AK e outros. HIDES I. PLoS ONE, 2013. [10.1371/journal.pone.0052845](https://doi.org/10.1371/journal.pone.0052845)
- Wood MJ e outros. Aciclovir no herpes-zóster. Clinical Infectious Diseases, 1996. [10.1093/clinids/22.2.341](https://doi.org/10.1093/clinids/22.2.341)
- Ministério da Saúde. [Tratamento do herpes](https://www.gov.br/saude/pt-br/assuntos/saude-de-a-a-z/h/herpes/tratamento): aciclovir 800 mg, cinco vezes por dia, por sete dias
- [Bula profissional do aciclovir, Geolab](https://www.geolab.com.br/wp-content/uploads/2021/06/ACICLOVIR-COMPRIMIDO-Bula-Profissional.pdf)
- Protocolo Brasileiro para IST 2020: [sífilis adquirida](https://scielosp.org/pdf/ress/2021.v30nspe1/e2020616/pt)
- [Rename 2024](https://saude.sp.gov.br/resources/ses/perfil/gestor/assistencia-farmaceutica/medicamentos-dos-componentes-da-assistencia-farmaceutica/medicamentos-do-componente-basico-da-assistencia-farnaceutica/relacao_nacional_medicamentos_2024.pdf): aciclovir 200 mg está no componente básico

## O que falta conferir

- **Leitura de um médico ou docente** em tudo, a começar por Caio, Diego, Rafael e Cida.
- **Marlene e Ivone**, por quem trabalha com saúde mental: falam de recaída e de vontade de morrer.
- **De memória, sem trecho aberto:** o tempo entre a ferida e as manchas da sífilis, os seis meses de antidepressivo depois da melhora, a conduta na pressão muito alta sem sintoma, a transfusão do Jorge e quanto tempo leva para o HIV ficar indetectável.
- **Os exames de laboratório** (carga viral, leucócitos, hemoglobina, ecocardiograma) são inventados, dentro do que cabe em cada quadro.
