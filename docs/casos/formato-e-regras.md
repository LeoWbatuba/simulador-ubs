# Formato e regras dos casos

Este é o guia para escrever pacientes novos sem perder o que faz os atuais funcionarem. Primeiro vem a ideia, depois as regras, o formato e o que falta escrever.

## A ideia: seis pessoas, uma frase

Um **molde** é uma situação clínica conferida uma vez. Seis pacientes chegam com a mesma frase e respondem às mesmas oito perguntas. Entre um e outro muda pouca coisa, e essa pouca coisa muda a conduta.

Isso treina o que a prova costuma esconder. Quem recebe um caso por capítulo já sabe a resposta pelo capítulo. Quem ouve “minha garganta está péssima” pela quarta vez precisa perguntar para saber se é vírus, estreptococo ou abscesso.

Três regras sustentam o molde:

1. **A mudança tem de alterar a decisão.** Trocar nome e profissão cria outro rosto, não outro caso.
2. **Nada de sorteio livre.** Dados combinados ao acaso produzem pacientes impossíveis. Cada variação é escrita e conferida antes.
3. **Os parecidos não vêm em seguida.** No mesmo dia, joga-se o molde, e não o paciente. Os pares aparecem em dias diferentes, e o comentário do segundo lembra o primeiro.

Um dia comum tem uma consulta longa e duas ou três curtas, de 5 a 8 perguntas.

## Regras clínicas

- **Todo dado clínico tem fonte aberta, com ligação e data de consulta.** Preferir fonte brasileira: protocolos do Ministério da Saúde, Rename, TelessaúdeRS, bula. Fonte estrangeira entra quando não houver outra, com o aviso.
- **Marcar o que foi inventado e o que não foi conferido.** Se a fonte foi lida só em parte, ou só o resumo, dizer.
- **Nunca usar dados de pacientes reais**, nem disfarçados.
- **Separar consenso, divergência e plausibilidade.** Quando duas condutas são defensáveis, o jogo aceita as duas e explica a diferença.
- **Conferir a apresentação do remédio na Rename** antes de escrevê-la na receita.
- **Suicídio ou acidente com vítimas nunca são castigo por erro do jogador.** O retorno de uma conduta perigosa mostra uma piora reconhecida a tempo.
- **O retorno mostra o que pode acontecer, não o que sempre acontece.** Quando o desfecho é raro, o comentário diz.
- **A lista de diagnósticos é a mesma para vários pacientes.** Se uma opção só aparece depois da pergunta certa, ela entrega a resposta.

## Regras de escrita

- **Respostas curtas**, como na vida. O paciente não narra a própria história em ordem.
- **O paciente não sabe o que é importante.** Ele diz que o tramadol é “da coluna”, e só conta se alguém perguntar.
- **Humor na fala, nunca às custas do paciente.** “Peguei no mercado, do lado do chiclete.”
- **Não supor o gênero de quem joga.** Evitar “doutor”, “doutora”, “senhor”, “minha filha”. Ainda há “doutor” em falas dos casos 2 e 3, do lote 1, dos moldes e das urgências, e algumas já estão programadas.
- **Não comentar a pista.** Se o paciente manca, o jogo mostra e fica calado.
- **Escrever como quem ensina:** por que a pergunta separa, por que o erro é tentador. O texto explica o mecanismo só até onde ele muda a conduta.

## O que cada arquivo de lote contém

1. Título e uma abertura que diz o que o lote treina, com o aviso de que os pacientes são fictícios.
2. O mecanismo ou a ideia que une os seis.
3. A frase comum e as oito perguntas, com o motivo de cada uma.
4. A tabela de respostas.
5. Os pares que se confundem e a pergunta que os separa.
6. Os seis casos: diagnóstico, diferenciais, plano aceitável, inadequado, perigoso e um retorno para cada caminho.
7. Perguntas de aprofundamento, que só valem para um paciente ou só aparecem depois de outra.
8. Receita ao pé da letra: a folha esperada e o que acontece quando ela é mal escrita.
9. Dados para o jogo: aparência, sinais vitais, exame, perguntas que não podem faltar, prazo de retorno, diagnósticos e exames a acrescentar.
10. Onde as fontes divergem e o que falta conferir.

Os lotes 1 e 2 são anteriores a esse modelo e não têm todos os itens.

## Como isso vira dado no jogo

Descrição lida em `dados/` em 28/12/2026. **Se o código mudou, vale o código.**

Cada paciente é um JSON com estes campos: `id`, `nome`, `identificacao`, `retrato`, `curta`, `genero`, `tema`, `falas`, `pressao`, `balanca`, `recepcao`, `historico`, `exame`, `exame_secoes`, `criticas`, `perguntas`, `avaliacao`, `exames`, `retorno`, `aparencia`, `braco` e `andar`. Quem já toma remédio tem também `em_uso` e `doses`. A ordem de chegada e o texto dos pares ficam em `dados/pacientes.json`.

As perguntas ficam em grupos, como “Consulta”:

```json
{
  "id": "novo",
  "rotulo": "Remédio novo",
  "curto": "Remédio novo?",
  "pergunta": "Entrou algum remédio novo, mesmo de pronto-socorro?",
  "resposta": "Tramadol, do pronto-socorro. Cinco dias.",
  "expressao": "neutro",
  "secoes": ["Subjetivo"],
  "depende_de": "id de outra pergunta",
  "revela": ["Tramadol"],
  "outras": [["Rótulo alternativo", "Outra forma de perguntar"]]
}
```

- `expressao` aceita `neutro`, `sorriso`, `baixo` e `choro`.
- `curto`, `depende_de`, `revela` e `outras` são opcionais. Há mais quatro, também opcionais:
  - `jeitos`: lista de formas de fazer a mesma pergunta, cada uma com `pergunta` e `resposta`. Quem joga escolhe. A que leva `"serve": false` fecha a resposta e é comentada na devolutiva.
  - `reacoes`: o que dizer depois de uma resposta difícil. Cada uma tem `texto`, `minutos`, `vinculo` (de -1 a 1), `fala` e `expressao`.
  - `minutos`: quanto a pergunta gasta, se for diferente do comum (`minutos_por_pergunta`, em `dados/tempo.json`).
  - `sem_tempo`: verdadeiro nas perguntas de cadastro, que não gastam consulta.
- Pergunta que só vale para um paciente leva `p_` no começo do `id`.
- `criticas` liga o `id` da pergunta, ou o nome do exame, ao que não podia faltar. Exemplo: `"morte": "pensamentos de morte"`.
- `retorno.versoes` traz um desfecho para cada caminho. O jogo usa **a primeira versão cuja condição vale**, e a última não tem condição.

### Campos opcionais do paciente

- `acompanhante` (`id`, `nome`, `retrato`, `aparencia` e `andar`): quem veio junto. Senta na cadeira, enquanto o paciente fica de pé ao lado e é quem se pesa. Na sala de espera, ocupa a cadeira vizinha.
- `senta`: verdadeiro quando a própria pessoa responde e fica com a cadeira. Quem veio junto fica em pé. Lívia usa.
- `quem_fala`: o nome que aparece nas falas, quando não é o paciente que responde. Vale também nas voltas, salvo se a versão trouxer outro.
- `quem`, numa pergunta: o nome de quem veio junto, quando é essa pessoa que responde aquela pergunta. Numa fala ou numa resposta do retorno, é o terceiro item da lista: `["neutro", "Levei ao pronto-socorro.", "Filha"]`. O nome tem de ser o do `acompanhante`. A expressão continua sendo a do paciente, que ouve. O olhar vai para quem fala, e o achado guarda quem contou. Conceição usa, com `quem=` em `gerador/ardencia.py`.
- `altura`: tamanho do corpo em relação ao de um adulto. Caio usa 0,84.
- `exame_depois`: `{"Eletro repetido": "Eletro na hora"}` deixa o primeiro apagado até o segundo ser feito.

- `na_cadeira`: a frase de quem hoje não pode ir à maca, dita quando você a chama. O exame é feito sentado.
- `nao_deita`: a frase de quem vai à maca e não consegue deitar. Vale só para a consulta em que está escrita. Davi usa.
- `torax`: o que há no pulmão. Lista vazia é pulmão normal, e só se escreve o ponto alterado: `ponto` (os nomes estão em `scripts/pulmao.gd`), `murmurio` (0 a 1), `respiracao` (`vesicular` ou `bronquica`), `expiracao` (quantas vezes mais demorada), `percussao` (`claro`, `submacico`, `macico` ou `hipersonoro`), `fremito` (1 é o normal), `voz` (`abafada` ou `egofonia`), `sons` (`estalos_finos`, `estalos_grossos`, `sibilos`, `roncos` ou `estridor`, com `fase`, `inicio`, `fim` e `volume` ou `quantidade`) e `manobras`. Fica em `gerador/torax.py`, que lê `torax_e_abdome.json`. O texto de `exame["Ausculta pulmonar"]` precisa dizer a mesma coisa.
- `abdome`: o que há na barriga, no formato de [torax-e-abdome.md](torax-e-abdome.md). Lista vazia é barriga normal, e só se escreve o ponto alterado: `ponto` (os nomes estão em `scripts/barriga.gd`), `percussao` (`macico`, `submacico`, `timpanico` ou `timpanico_alto`), `dor` (0 a 3), `defesa`, `dor_ao_percutir`, `massa`, `interrompe_a_inspiracao`, `figado_abaixo_cm` e `sente`, o que a mão percebe. O ponto `geral` vale para a barriga inteira: `forma` (uma das `FORMAS` de `ferramentas/abdome.py`), `liquido` (0 a 1), `ruidos` (`presentes`, `aumentados`, `agudos` ou `ausentes`), `figado_cm` e `cicatrizes`. `gerador/torax.py` tira de `sente` o que é do ouvido.
- `braco`: `circunferencia` em cm, que decide o manguito, e, se houver, `som`, `hiato`, `ate_zero`, `ritmo` e `agitado`. Este último é o que a correria e o café somam na máxima, na mínima e na frequência, e some em cinco minutos de repouso.
- `em_pe`: `s`, `d` e `sente`, a pressão de pé. Sai sozinho do texto do exame "PA em pé", como "98/64 mmHg, com tontura.".
- `pernas`: o que há em cada perna, `direita` e `esquerda`. Vazio é normal, e só se escreve o que foge disso: `inchaco` (até onde sobe: 1 tornozelo, 2 meio da perna, 3 joelho, 4 coxa), `marca` (a que o dedo deixa, de 0 a 3), `medida` (cm da panturrilha, a mesma de `exame["Medida das panturrilhas"]`), `cor` (`vermelha`, `rosada`, `difusa` ou `escura`), `borda`, `quente` (1 um pouco, 2 bem mais que a outra), `fria` (do meio da perna para baixo, mais fria que a outra), `dor` (0 a 2), `varizes`, `bolhas`, `descama`, `rachadura`, `torcao`, `joelho` (o que se sente ali), e os pulsos `pe` e `tornozelo` (1 é cheio, 0 é ausente). Fica em `gerador/pernas.py`.
- `pescoco`: o que há no pescoço. Vazio é normal: `veias` (altura da coluna em cm, na vertical, acima do ângulo de Louis; até 3 é normal), `refluxo` (a coluna sobe e fica com a mão na barriga), `traqueia` (0 é no meio; positivo, para a esquerda da pessoa), `nodulos` (cada um com `onde`, `cm`, `dor` de 0 a 2 e `rola`) e `axilas`. O pulso é o de `coracao`. Fica em `gerador/pescoco.py`. Os exames que abrem a tela são "Veias do pescoço", "Pulso do pescoço", "Traqueia e pescoço", "Pescoço e axilas" e "Pescoço"; quem não tem nenhum ganha o último.
- `boca`: o que há na boca, na garganta e no nariz. Vazio é normal: `cor`, `amigdalas`, `placas`, `abaulado`, `uvula`, `abre`, `lingua`, `ulceras`, `pontos`, `seca`, `nariz`, `corte` e `fita`, explicados em [garganta-e-nariz.md](garganta-e-nariz.md). Fica em `gerador/boca.py`. Os exames que abrem a tela são "Garganta", "Garganta e nariz" e "Boca e pescoço"; quem não tem nenhum ganha o primeiro. Se a pessoa sarou, o retorno precisa dizer isso no exame e nos sinais: o que falta nele repete o primeiro dia.
- `reflexos`: o que o martelo encontra, em `direita` e `esquerda`. Vazio é normal: `joelho` e `tornozelo` (0 a 4), `bate` (0 a 2), `sola` e `lento`, explicados em [reflexos.md](reflexos.md). Fica em `gerador/reflexos.py`, que também escreve o texto do exame.
- `maos`: o que as mãos fazem estendidas, no colo e indo até um alvo. Vazio é normal: `direita` e `esquerda`, cada uma com `estendidas` (0 a 3), `colo` (0 a 2) e `alvo`, e `umidas`, explicados em [maos.md](maos.md). Fica em `gerador/maos.py`, que também escreve o texto do exame "Mãos".
- `escada`: quantas gotas por noite a pessoa toma de cada remédio, como `{"Clonazepam": 10}`. Quem reduz esse remédio abre a escada, com um degrau a cada duas semanas. `{gotas}` e `{Gotas}`, numa fala do retorno, viram o número do dia por extenso. As contas estão em `scripts/escada.gd`.
- `coracao`: o que o estetoscópio ouve. `ritmo` (`regular`, `irregular` ou `adiantados`), `achados` (cada um com `som`, um dos nomes de `SONS` em `gerador/coracao.py`, e o `grau` do sopro), `b1` e `b2` (volume das bulhas), `volume`, `pulso`, `pulso_no_punho` (quantas batidas chegam ao punho) e `recusa` (`{"agachar": "o motivo"}`). Sem o campo, o coração é normal. A frequência vem de `pressao`. Os corações ficam em `PACIENTES` e `VOLTAS`, no mesmo arquivo, e o texto de `exame["Ausculta cardíaca"]` precisa dizer a mesma coisa, sem dar o nome.

Em `dados/condutas.json`, cada exame tem um `grupo`, que é o título que abre e fecha na aba Plano.

### Uma versão do retorno

| Campo | O que é |
| --- | --- |
| `nome` | Identifica a versão. Aparece no modo desenvolvedor. |
| `quando` | A condição, com as chaves da tabela abaixo. Todas precisam valer. |
| `falas`, `respostas` | O que a pessoa diz e responde. |
| `desfecho` | Como ela está: melhor, igual ou pior. |
| `avaliacao`, `criticas` | O que a devolutiva cobra nessa consulta. |
| `exame`, `exames`, `pressao`, `balanca`, `braco`, `andar` | Só o que mudou desde a consulta anterior. |
| `antecipa`, `demora` | O dia em que ela aparece, se for antes ou depois do combinado. Vale o da primeira versão que serviria: quem foi bem tratado volta na data marcada. |
| `parou` | Largou o tratamento. |
| `quem_fala` | Outra pessoa responde por ela. |
| `coracao` | Só os campos do coração que mudaram. |
| `torax`, `abdome` | A lista inteira daquele dia. Vazia quer dizer que normalizou; ausente, que está como na primeira vez. |
| `em_uso`, `doses` | Remédios que outro serviço começou desde a última vez. Continuam nas consultas seguintes. |
| `suspensos` | Remédios que outro serviço tirou desde a última vez, mesmo que quem joga não os tenha suspendido. |
| `retoma` | Remédios que a pessoa voltou a tomar por conta própria ou no hospital, mesmo suspensos por quem joga. |
| `pressa`, `amostra` | O que se deve fazer quando um resultado chega. Está em [Os exames que demoram](exames.md) |
| `traje` | O desenho com que ela aparece nesse dia, no lugar do da chegada. Fica em `gerador/trajes.py`. |
| `nao_vem` | Sem volta marcada, ela não aparece por conta própria: sarou, ou não tem por que vir. |
| `calada` | A própria fala já diz por que veio, e a frase de quem veio sem hora não entra. |
| `perguntas` | As perguntas desta volta, no lugar das do paciente. Quem volta meses depois usa isto, em [Quem volta meses depois](voltas-tardias.md). |
| `origem` | De onde veio a volta: `certas` e `aceita` (nomes de `origens`, em `dados/condutas.json`), `texto`, `porque` de cada resposta, e o que aparece em vermelho (`fez`) ou tracejado (`faltou`) na linha do tempo. |
| `colhe` | `{exame: resultado}`: o que vem se o exame for pedido **nesta** consulta. Em `exames` fica o que ela já trouxe. |
| `maos`, `reflexos` | O exame inteiro daquele dia. **Ausente, está como na chegada**; quem sarou precisa de `{}`. |
| `receita` | Que uso de um remédio vale daqui para a frente, no lugar do da primeira consulta. Sai de `POR`, em `gerador/receitas.py`. |
| `papel` | O que ela responde a “Deu para entender a receita?”. Sem isso, a resposta sai da leitura do que você escreveu. |
| `fechadas` | Respostas de quem não tem confiança para contar. |

| Condição | Vale quando |
| --- | --- |
| `remedio`, `sem_remedio` | Algum da lista foi receitado, ou nenhum foi |
| `usa`, `nao_usa` | O mesmo, contando o que a pessoa já tomava e foi mantido |
| `acao` | O que foi feito com um remédio em uso: Manter, Reduzir, Suspender |
| `ritmo` | Como a escada das gotas desceu: `devagar`, `rapido` (mais de 5 gotas num degrau, ou zero na primeira quinzena) ou `reta` |
| `gotas_max` | Pela escada, ela já está hoje em no máximo tantas gotas. Só numa versão do retorno |
| `leitura` | `{remédio: [o que há de errado]}`: a receita foi escrita com aquele erro. Os nomes estão em [A receita escrita](receita-escrita.md) |
| `mal_escrito`, `escreveu` | Algum da lista foi receitado com erro grave, ou foi receitado e dá para seguir ao pé da letra |
| `mexeu`, `nao_mexeu` | Reduziu ou suspendeu, ou deixou como estava |
| `cuidado`, `sem_cuidado` | Algum cuidado foi marcado, ou nenhum |
| `exame`, `sem_exame`, `exames` | Algum pedido, nenhum pedido, todos pedidos |
| `chegou`, `nao_chegou` | O resultado de algum da lista já chegou até o dia da volta, ou nenhum chegou. **Pedir não basta**: quem melhora por causa do resultado depende de `chegou`, e não de `exame` |
| `chamou`, `repetiu` | Um resultado da lista fez você ligar para a pessoa, ou pedir outra coleta |
| `guardou` | O resultado ficou parado na bandeja por três dias ou mais |
| `examinou`, `perguntou` | Fez aquele exame físico ou aquela pergunta |
| `pressao_certa` | A média das duas últimas medidas ficou a até 8 mmHg da verdadeira |
| `tratamento`, com `dias_min` e `dias_max` | Há quantos dias usa um dos remédios |
| `retorno_max` | O retorno foi marcado para no máximo tantos dias |
| `passou_min`, `passou_max` | Dias que de fato se passaram |
| `depois_de` | A versão em que ela veio da última vez |
| `sem_volta` | Saiu sem retorno marcado há tantos dias ou mais. Acontece uma vez só |
| `segue` | Quem já estava numa dessas versões continua nesta |
| `ja_receitou`, `nunca_receitou` | Algum da lista já foi receitado em qualquer consulta, ou nenhum foi |
| `primeira` | Só no primeiro retorno |
| `vinculo_max` | O vínculo não passa disso |
| `atendeu`, `nao_atendeu` | Algum parente da lista já teve uma consulta encerrada até esta data, ou nenhum teve |
| `contou` | O que se contou a esta pessoa, nesta consulta, sobre outro paciente |
| `contaram`, `nao_contaram` | O que se contou a algum parente da lista, em qualquer sala, desde a consulta anterior desta pessoa |
| `qualquer` | Lista de condições: basta uma |

As condições são avaliadas em `scripts/regra.gd` e em `_versao`, em `scripts/ficha.gd`. Uma chave nova precisa entrar também em `_condicao_integra`, em `testes/teste.gd`.

### Parentes

O campo `familia` de um caso traz os ids dos parentes, e é o que liga um prontuário ao outro. A partir dele:

- **`atendidos()`** lê as consultas encerradas de cada parente na mesma pasta de jogo. É o que as condições `atendeu` e `nao_atendeu` consultam, e o que libera uma reação com `so_se_atendeu`.
- **`conta`**, numa reação, registra que o jogador falou de outro paciente. O id contado fica guardado na consulta.
- O desconto do sigilo não cai na consulta em que se falou demais. Ele cai no **vínculo inicial da consulta seguinte da pessoa exposta**, que é quando ela descobre. São dois pontos por pessoa exposta.
- Nos exemplos de `gerador/caminhos.py`, um caminho pode trazer um quarto elemento com os parentes a atender antes, como `["tais"]`. O teste atende cada um por inteiro antes de rodar o exemplo.

### A receita nos exemplos

Em `caminhos`, uma conduta com `remedios` ganha sozinha a folha certa para aquela pessoa. Para testar um erro, use `folha(c_(...), Remédio=dict(...))`, só com o que muda: `folha(c_({AMOX:"500 mg"}),**{AMOX:dict(dias=0)})`. Remédio novo precisa entrar na tabela `R`, de `gerador/receitas.py`, e, se servir para mais de uma coisa, em `POR`.

### O jeito de andar

O campo `andar` é informação clínica. Ele vale na chegada e pode mudar em cada retorno: Amélia pode voltar mexendo mais os braços antes de contar que melhorou.

| Campo | O que faz |
| --- | --- |
| `vel` | Velocidade; 1 é o comum |
| `manca` | De 0 a 1, quanto a pessoa poupa a perna que dói |
| `levanta` | Segundos para levantar da cadeira |
| `tonteia` | Segundos parada, tonta, ao ficar em pé |
| `folego` | Distância andada entre uma parada para respirar e a seguinte |
| `treme` | Tremor do corpo |
| `bambeia` | Balança ao andar |
| `doente` | `"esquerda"` quando a perna doente é a esquerda. Sem o campo, é a direita |

Passo curto, braços separados, tronco, pés, virada, hesitação e tipo de pausa estão em [marcha.md](marcha.md). O exame "Marcha" de cada pessoa é escrito por `gerador/marcha.py` a partir destes campos, então não se escreve à mão. Todos os pacientes têm esse exame.

## Os 11 moldes que faltam

São propostas de tema. **Nenhum tem fonte conferida ainda.** A numeração é a da lista original de 21.

| Molde | O que muda entre os pacientes |
| --- | --- |
| 2. Cansaço e sono ruim | Depressão, apneia, remédios no idoso, anemia, hipotireoidismo, álcool. Marlene, Valdir e Lourdes já são três variações |
| 4. Resultado de exame | TSH pouco alterado, sódio baixo, anemia, tudo normal com sofrimento real |
| 5. Palpitação e medo de morrer | Pânico, hipertireoidismo, arritmia, estimulantes, abstinência de álcool |
| 6. Dor crônica e amitriptilina | Dose para dor, depressão junto, idoso com efeitos, soma com fluoxetina |
| 8. Perda recente | Luto esperado, depressão no luto, risco de suicídio, álcool como alívio |
| 9. Depressão que não melhora | Não tomou, dose baixa, bipolaridade, apneia, álcool |
| 12. O antibiótico não funcionou | Não tomou, resistência, diagnóstico errado, abscesso, diarreia pelo remédio |
| 14. Junta quente e inchada | Gota, artrite séptica, trauma, artrose, gota em quem usa tiazídico |
| 15. Corticoide que ninguém tirou | Alívio real, glicemia alta, retirada brusca, infecção mascarada |
| 17. Omeprazol há anos | Uso sem motivo, refluxo real, proteção necessária, falta de B12 |
| 18. Diarreia | Viral, com sangue, pós-antibiótico, desidratação no idoso, crônica |

Já escritos: 1 (lote 1), 3 (lote 8), 7 (lote 10), 10 (lote 3), 11 (lote 9), 13 (lote 2), 16 (lote 4), 19 (lote 5), 20 (lote 6) e 21 (lote 7). O lote 11, da marcha, foi acrescentado depois e não está na lista de 21.

O molde 8 pede o mesmo cuidado que o caso de Nádia: leitura de um docente ou profissional de saúde mental antes de entrar no jogo.

**Antes de escrever o próximo lote**, vale jogar os que já existem. Um defeito de formato se repete em todas as variações, e é mais barato achá-lo agora.

## Nomes já usados

Marlene, Valdir, Lourdes; Rosa, Ivone, Edson, Cláudia, Márcio, Taís; Renato, Osvaldo, Neide, Fábio, Camila, Leandro; Priscila, Caio, Júlia, Wesley, Rita, Diego; Lúcia, Jorge, Dalva, Nilton, Hélio, Tereza; Sônia, Geraldo, Vera, Luana, Igor, Fátima; Cida, Roberto, Iracema, Sandra, Joel, Marta; Zilda, Otávio, Elza, Gilberto, Patrícia, Bete; Helena, Sérgio, Odete, Wagner, Nádia, Murilo; Larissa, Simone, Débora, Rafael, Conceição, Tânia; Marilene, Dirce, Ademir, Rogério, Kelly, Nelson; Amélia, Benedito, Everaldo, Armando, Judite, Olavo; Lívia, Thiago, Arlindo, Norma, Ivanilda, Regina.

Também citados em exemplos ou em casos de apoio: Paulo, Bruna, Antenor, Celeste, Vinícius.
