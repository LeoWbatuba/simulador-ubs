# A receita escrita

**Esta página revela respostas.** Ela explica o que o jogo faz com a folha que você preenche, de onde vieram as doses e o que foi inventado.

## O que você faz

No Plano, escolher um remédio abre uma linha em branco. Com botões, você diz a apresentação, quanto por vez, quando (turno, vezes por dia ou intervalo em horas), se é só se precisar e com que máximo, por quantos dias, e se é em jejum ou com comida. A fita mostra em que horas do dia a pessoa vai tomar, e a frase ao lado é a que vai para o papel. O bulário fica fechado: é consulta, e não resposta.

Ao encerrar, a folha aparece inteira, com o que continua, o que para, os exames e o combinado. Assinar é o que encerra a consulta. Uma folha sem remédio também se assina.

O jogo **não impede nem avisa** quando algo ficou em branco. Só na dificuldade simples a folha diz em que remédio há espaço em branco.

## O que o jogo guarda e como lê

Cada linha é um pequeno registro, em `conduta.receitas`: `ap` (qual apresentação), `n` (quantas por vez), `quando`, `se` (só se precisar), `max` (por dia), `dias` e `comida`. `scripts/receita.gd` compara a linha com a tabela de `gerador/receitas.py` e devolve o que há de errado:

| O que a leitura acha | O papel | Grave? |
| --- | --- | --- |
| `sem_quando` | Não diz de quanto em quanto tempo | Sim |
| `sem_dias` | Não diz até quando, num tratamento que tem fim | Sim |
| `sem_prazo` | O mesmo, num remédio de todo dia | Não |
| `continuo` | “Uso contínuo” num remédio de todo dia | Não |
| `pouco`, `muito` | Dose por vez ou por dia fora da faixa | Sim |
| `curto`, `longo` | Dias a menos ou a mais. “Uso contínuo” em curso com fim conta como `longo` | Sim |
| `se_precisar` | “Se precisar” num remédio de todo dia | Sim |
| `todo_dia` | Todo dia num remédio de crise | Sim |
| `sem_teto` | “Se doer” sem intervalo nem máximo | Sim |
| `era_unica` | Dose única escrita em dias | Sim |
| `hora`, `hora_vaga` | De noite o que é de dia, ou o contrário; “uma vez por dia” onde a hora muda o efeito | Só em quem está em `GRAVE` |
| `comida` | Falta “em jejum”, ou está o contrário | Só em quem está em `GRAVE` |

**A regra de justiça** vem de [receitas.md](receitas.md): nem todo campo vazio vira consequência. A hora é detalhe em quase todo mundo. Deixa de ser no diurético de quem já é idoso, na fluoxetina de quem já não dorme, no ferro de quem está com anemia e no omeprazol de quem não melhora. Um uso aceita uma **faixa**, e não um número: 500 mg ou 1 g de dipirona, uma ou duas inalações.

Quando o mesmo remédio serve para coisas diferentes, `POR` diz qual uso vale em cada pessoa: amoxicilina por 10 dias na garganta de Caio, por 5 a 10 no pulmão de Célio, por 14 no estômago de Lúcia. `LIMITE` aperta a dose em quem precisa.

## O que acontece depois

1. **Na devolutiva**, a aba Receita traz a folha de volta, com a caneta vermelha no que ficou errado, o porquê e uma forma certa de escrever. Cada remédio com erro grave tira 12% da nota do plano. Detalhe não tira ponto.
2. **Alguns erros têm volta própria.** A pessoa fez exatamente o que estava escrito, e o corpo dela mostra. São as dezessete da lista abaixo.
3. **Os outros são pegos pela farmácia.** Quem entrega o remédio estranha, liga para a UBS e corrige. No retorno, a pessoa conta. Isso existe na vida, e é a última barreira, e não a primeira.
4. **No retorno, “Deu para entender a receita?”** é a pergunta que desfaz a armadilha. Sem ela, parece que o remédio falhou, e o próximo erro é aumentar a dose.

Escrever os dias no papel também cumpre o “combinar o prazo” do plano, sem precisar marcar o cuidado.

### Voltas que dependem do papel

| Quem | O papel | O que acontece |
| --- | --- | --- |
| Marlene | Fluoxetina ou sertralina “se precisar” | Tomou quatro, nos dias ruins. O tratamento não começou. |
| Caio | Antibiótico por boca, sem dias | Parou no terceiro, quando a febre passou. |
| Célio | Antibiótico sem dias | O mesmo, e a pneumonia volta. |
| Lúcia | Omeprazol sem prazo, ou longo demais | Quer receita para o ano todo. |
| Lúcia, com o teste positivo | Antibióticos por menos de 14 dias | A queimação volta em dez dias. |
| Hélio | Omeprazol sem dizer a hora e o jejum | Toma quando queima, depois da janta. |
| Vanessa | Escopolamina todo dia | Boca seca e intestino preso. |
| Larissa | Antibiótico sem intervalo | Um por dia. Continua ardendo. |
| Rafael | Azitromicina, metade da dose única | A clamídia fica. |
| Renato | Anti-inflamatório sem dias | O pé sarou, e o estômago arde. |
| Seu Osvaldo | Paracetamol “se doer”, sem máximo | Dez comprimidos num domingo. |
| Geraldo | Furosemida à noite | Cinco idas ao banheiro por noite, e um tropeço. |
| Fátima | Antibiótico em dose baixa ou sem intervalo | A infecção sobe em dois dias. |
| Firmino | Doxazosina, 4 mg de saída | Levanta da mesa e o chão some. |
| Elza | Ferro sem falar de comida | Tomou com café com leite. A hemoglobina quase não sai do lugar. |
| Nair | Lactulose “se precisar” | Toma quando aperta, e ela demora dois dias. |
| Leandro | Paracetamol, 1 g por vez | Um chiado leve, uma hora depois. |

As doze novas estão em `gerador/leituras.py`. Cada uma empresta o exame físico de uma volta que já existia e muda só o necessário.

## De onde vieram as doses

- **[Guia Farmacêutico da cidade de São Paulo](https://prefeitura.sp.gov.br/documents/d/saude/guia_farmaceutico_2025_set25-pdf)**, de setembro de 2025: a maior parte das doses máximas e das orientações de hora e comida.
- **[Protocolo de antimicrobianos de Curvelo, MG](https://curvelo.mg.gov.br/wp-content/uploads/2026/06/Protocolo_Antimicrobianos.pdf)**: intervalo e dias da amoxicilina, cefalexina, nitrofurantoína, sulfametoxazol com trimetoprima e ciprofloxacino.
- **[Bula da amitriptilina](https://eurofarma.com.br/produtos/bulas/healthcare/pt/bula-cloridrato-amitriptilina.pdf)** e **[bula da doxazosina](https://drconsulta.com/conteudo/mesilato-de-doxazosina-eurofarma-bula/)**. A da doxazosina manda começar com 1 mg e deixa tomar de manhã ou à noite. O jogo aceita 1 ou 2 mg no começo, e não cobra a hora.
- **[RDC 471 de 2021](https://www.normasbrasil.com.br/norma/resolucao-471-2021_409766.html)**: antibiótico em duas vias, válido por 10 dias.
- As doses de cada caso estão na página do lote, com a fonte.

E, para as consequências, segundo o PubMed:

- **O papel não é entendido como se pensa.** [Davis e colaboradores, 2006](https://doi.org/10.7326/0003-4819-145-12-200612190-00144), com 395 adultos: 70,7% das pessoas com pouca leitura repetiram certo “dois comprimidos, duas vezes por dia”, e 34,7% souberam mostrar quantos são.
- **H. pylori.** Revisão [Cochrane, 2013](https://doi.org/10.1002/14651858.CD008337.pub2), 45 estudos: 72,9% de cura com 7 dias e 81,9% com 14. É de lá o “27 em 100” e o “18 em 100”.
- **Ferro com café da manhã.** [von Siebenthal e colaboradores, 2023](https://doi.org/10.1002/ajh.26987): absorção 66% menor. São 34 mulheres com ferritina baixa, e não anemia como a de Elza. O tamanho do efeito na hemoglobina é suposição.
- **Paracetamol em excesso.** Os cortes de 10 g ou 200 mg por quilo em 24 horas, e de 6 g ou 150 mg por quilo por dia em dois dias, são do [consenso americano de triagem](https://www.clintox.org/wp-content/uploads/2016/05/Acetaminophen-Poisoning.pdf). Há um [consenso mais novo, de 2023](https://doi.org/10.1001/jamanetworkopen.2023.27739), de que só li o resumo. **Com álcool, jejum longo ou isoniazida, o corte desce para 4 g ou 100 mg por quilo por dia.**
- **Paracetamol na asma que piora com aspirina.** O estudo de 1995 citado em [receitas.md](receitas.md): 17 de 50 reagiram a 1.000 ou 1.500 mg.

## O que falta conferir

- **Sem trecho lido, só farmacologia corrente:** cloreto de potássio, nortriptilina, naproxeno, prednisona, o máximo de 12 inalações da budesonida com formoterol, as 4 semanas do zolpidem, os 5 dias da metoclopramida, os 2 meses da flunarizina, e a duração do efeito da furosemida.
- **Sete dias fechados na garganta não valem.** O jogo exige 10 dias de amoxicilina, como o protocolo brasileiro. Há estudos com cursos mais curtos na faringite, e a discussão continua aberta.
- **A cefalexina na erisipela** vale de 500 mg a 1 g de 6 em 6 horas. O guia de Curvelo usa 1 g.
- **Receita de controle especial em 2026.** A RDC 1.000 mudou normas e não consegui ler o texto.

**Inventado:** todas as falas, a farmácia que liga, os 12% da nota, e o tempo exato em que cada pessoa piora.
