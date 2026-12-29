# O que falta, em ordem

Atualizado em 29 de dezembro de 2026. Entregue uma versão jogável depois de cada parte. **Esta página pode citar desfechos de casos.**

## Onde o trabalho parou

Ordem pedida por Leonardo em 28/12, à noite: **exame físico primeiro**, depois as marchas.

Pronto em 28/12:

- **Ausculta cardíaca.** A pessoa vai à maca, troca de roupa atrás da cortina, deita, vira de lado, senta, inclina e fica em pé. Você põe o estetoscópio em sete lugares, troca de peça, pede manobras, sente o pulso e descreve o que ouviu. Todos os pacientes têm um coração próprio, e entraram os seis do lote 12.
- **Exame do pulmão.** De costas e de frente, em onze pontos: ouvir, bater com o dedo e sentir a voz com as duas mãos. A pessoa respira fundo, sopra, tosse e diz trinta e três. Todos os pacientes têm um pulmão próprio, e entraram os seis do lote 13.
- **Exame da barriga.** Deitada, com os joelhos dobrados: ouvir, bater, apertar de leve e fundo, medir o fígado com a caneta, virar de lado para ver se o líquido escorre e bater com o punho nas costas. O rosto responde antes do texto. Todos os pacientes têm uma barriga própria, o treino tem dez, e entraram os seis do lote 14.

- **Exame das pernas.** Uma ao lado da outra, de frente e por trás, em pé: apertar e ver se a marca fica, passar a fita na mesma altura, comparar o calor, sentir os pulsos no ritmo do coração da pessoa e abrir os dedos do pé. Todos os pacientes têm pernas próprias, e o treino tem seis.
- **Exame do pescoço.** De lado, com a cabeceira em cinco inclinações: a luz rasante mostra as veias, a régua mede a coluna na vertical, a mão aperta a barriga e dois dedos sentem o pulso. De frente: a traqueia, os caroços em seis lugares e as axilas. Todos os pacientes têm um pescoço próprio, e o treino tem sete.
- **Exame da marcha.** Num corredor, de lado e de frente ao mesmo tempo: levantar, andar, passar pela porta, virar e, se for o caso, duas quadras. O jeito de andar é o mesmo que se vê na sala de espera. Todos os pacientes têm o exame, e o treino tem nove marchas. Os números estão em `docs/casos/marcha.md`.
- **Exame da garganta.** Sentada, de boca aberta: a luz segue a mão, o abaixador baixa a língua ou dá ânsia, o "aaah" levanta o céu da boca, as bochechas se afastam e o nariz tem a sua vista. Todos os pacientes têm uma boca própria, e o treino tem oito.
- **Exame dos reflexos.** Na beira da maca, de lado: o martelo sobe enquanto você segura e cai quando você solta, no joelho e no tornozelo, com e sem o reforço das mãos. O pé se empurra para procurar o clônus, e a sola se risca. Todos os pacientes têm reflexos próprios, e o treino tem oito.
- **Exame das mãos.** Estendidas, com uma folha de papel em cima, quietas no colo e indo até o seu dedo. Todos os pacientes têm mãos próprias, e o treino tem sete. Está em `docs/casos/maos.md`.

Falta do exame físico, com os textos prontos em `docs/casos/torax-e-abdome.md`:

1. **Gestos menores**, que ainda são texto: mucosas, apertar o osso e dar quatro passos, prova do laço. Do martelo, faltam os braços. Das mãos, falta a que cai e volta com o punho para trás, do fígado e do rim que falham.

## 1. O que sobrou dos 18 pacientes

- **Conferência clínica.** Os textos novos dos lotes 4, 5, 12, 13 e 14 seguem `docs/casos/`, mas falas, exames e retornos foram escritos sem leitura de médico ou docente. A parte "O que falta conferir" de cada lote continua valendo.
- **Acompanhante fora de Caio.** O sistema existe (`acompanhante`, `quem_fala` e `altura` no caso) e Caio e Lívia usam. Conceição também, desde 29/12, com a filha respondendo só o que é dela. No retorno em que outra pessoa responde pelo paciente, ela ainda não aparece na cena.
- **Quem sarou muda de cara** desde 29/12, em 23 pacientes: `gerador/trajes.py` diz qual retorno usa qual desenho. O ícone do prontuário continua o da chegada. Três que voltam pior também têm desenho: Jorge pálido, Diego mais magro e Priscila com febre. Um gesso, por exemplo, ainda não tem.
- **Jogar os 18.** O teste atende todos sozinho; ninguém jogou os 18 com calma.

## 2. Alterações da marcha

Pedido de 28/12, pronto em 29/12: o exame, com nove marchas no Modo desenvolvedor, e os seis pacientes do lote 11, em `docs/casos/lote-11-marcha.md`.

Ficou faltando:

- **Leitura de um profissional de saúde mental** no caso do Everaldo, e de um neurologista nas marchas.
- **Gestos que ainda são texto:** rigidez dos braços, empurrão nos ombros, esticar a coluna, rodar o quadril.
- **Marcha de base larga na Judite**, que a literatura descreve e o desenho não tem.

## 3. Lotes 6 a 10

**Pressão que não baixa** está no jogo desde 29/12, com repouso antes de medir e pressão em pé: `docs/casos/lote-06-pressao-alta.md`. Falta a leitura de um médico, sobretudo na retirada do corticoide da Sandra e no potássio da Marta.

**Falta de ar** está no jogo desde 29/12, com o exame de andar com o oxímetro: `docs/casos/lote-07-falta-de-ar.md`. Falta a leitura de um médico, sobretudo na furosemida da Zilda e nos remédios do Gilberto antes do teste.

**Primeiras semanas de fluoxetina** estão no jogo desde 29/12, com cinco dos seis: `docs/casos/lote-08-inicio-da-fluoxetina.md`. Falta a leitura de um médico, sobretudo na conduta da Odete e no lítio do Murilo. **Nádia fica de fora** até a leitura de um docente ou profissional de saúde mental.

**Ardência para urinar** está no jogo desde 29/12, com os seis: `docs/casos/lote-09-ardencia.md`. Falta a leitura de um médico, sobretudo na conduta da Simone em casa, no antibiótico da Débora e no que dizer à filha da Conceição.

**Clonazepam** está no jogo desde 29/12, com os seis, a escada das gotas e o exame das mãos: `docs/casos/lote-10-clonazepam.md`. Falta a leitura de um médico, sobretudo em devolver a dose ao Nelson na UBS, na tiamina do Rogério e no afastamento do Ademir.

Com isso, os lotes 6 a 10 estão prontos. Falta só Nádia, do lote 8.

## 4. Consulta mais completa

Os textos estão em `docs/casos/`, nos arquivos `receitas.md`, `ausculta.md`, `urgencias.md` e `familia.md`.

- **Receita escrita:** pronta em 29/12. Você preenche a linha, assina a folha, e a pessoa segue ao pé da letra. Dezessete erros têm volta própria, e os outros a farmácia pega. Está em `docs/casos/receita-escrita.md`. Falta a leitura de um médico ou farmacêutico, sobretudo na tabela de doses, e escrever também o que se faz com o remédio que a pessoa já usa.
- **Exames que demoram dias:** prontos em 29/12. O resultado chega à bandeja da mesa no seu dia, a folha vem sem destaque, você circula e decide: esperar, chamar, colher de novo ou hospital. Está em `docs/casos/exames.md`. Falta a leitura de um médico, sobretudo na tabela do que fazer com cada resultado. Ideias que ficaram: o traçado do ECG e a imagem do raio X para ler, e os testes rápidos feitos na hora.
- **Pacientes que voltam por causa de um erro:** prontos em 29/12. Quem sai sem volta marcada e piora aparece sozinho, e em treze pacientes algo acontece até 200 dias depois: dez voltas por erro e cinco que não são. O jogo pergunta de onde veio a volta, sem nota, e a devolutiva abre numa linha do tempo. Está em `docs/casos/voltas-tardias.md`. Falta a leitura de um médico, sobretudo em Caio, Diego, Rafael e Cida.
- **Urgência na sala de espera:** pronta em 29/12. Alguém passa mal enquanto você atende, a técnica bate à porta, e a sala de enfermagem abre com a maca, o monitor e dois pares de mãos. São quatro pessoas em duas duplas que chegam quase iguais: anafilaxia e desmaio depois da injeção, hipoglicemia e derrame na fila da coleta. Está em `docs/casos/urgencias.md`. Falta a leitura de um médico, sobretudo nas doses, no que a enfermagem pode fazer sozinha e na frequência com que isso deve aparecer.
- **Famílias:** prontas em 29/12. Dona Lourdes, Cláudia, Taís e Vinícius são a mesma família, e o jogo agora sabe quem você já atendeu e o que você contou. Quem atendeu a filha deveria rever o plano da mãe; quem atendeu a neta ouve a irmã de outro jeito; e contar de um paciente a outro cobra o preço na consulta seguinte de quem foi exposto. Está em `docs/casos/familia.md`. Falta a leitura de um médico e de alguém da saúde mental, e o risco em irmãos, que só achei medido em filhos. Ficou de fora a consulta de uma pessoa mudar a data de outra na agenda.

## 5. Verbetes

Prontos em 29/12. O "?" tinha vinte e quatro textos, quase todos do primeiro caso e do exame físico, e os outros oitenta pacientes andavam sem explicação nenhuma. Agora são trinta e seis. Os doze novos cobrem os temas do corpo — tosse, dor de garganta, dor no estômago, dor de barriga, inchaço, falta de ar, pressão que não baixa e os sopros —, o pedido de analgésico, a dengue, o antibiótico e o corticoide. Cada um explica o mecanismo antes da conduta, traz os números das fontes que foram lidas e diz, no fim, o que não foi conferido em fonte primária. Falta a leitura de um médico, como em tudo o mais.

Como o "?" acha os termos sozinho pelos sinônimos de cada verbete, escrever um texto novo melhora todos os pacientes de uma vez: o paciente de tosse, que tinha sete termos clicáveis, passou a ter onze, e nenhum paciente ficou abaixo de dez.

## 6. O que nunca foi conferido

- Conteúdo clínico lido por médico ou docente.
- Som: quem programou não ouve os arquivos. Os do coração e do pulmão são sintéticos, conferidos só pelo desenho da onda. Falta comparar com gravações reais, como as do [CirCor DigiScope](https://physionet.org/content/circor-heart-sound/1.0.3/) (coração, licença ODC-BY) e as de [Fraiwan e colaboradores](https://doi.org/10.17632/jwyy9np4gv.3) (pulmão, licença CC BY 4.0), e com o ouvido de um professor.
- Fluidez numa placa de vídeo de verdade e a passagem para tela cheia pelo F11 no Windows.
- Rename 2026, lista detalhada.

## Para depois, só com pedido

Gestão da UBS, visita domiciliar e criação do próprio personagem. Estão descritas em [PLANO.md](PLANO.md).
