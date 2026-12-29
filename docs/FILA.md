# O que falta, em ordem

Atualizado em 28 de dezembro de 2026. Entregue uma versão jogável depois de cada parte. **Esta página pode citar desfechos de casos.**

## Onde o trabalho parou

Ordem pedida por Leonardo em 28/12, à noite: **exame físico primeiro**, depois as marchas.

Pronto em 28/12:

- **Ausculta cardíaca.** A pessoa vai à maca, troca de roupa atrás da cortina, deita, vira de lado, senta, inclina e fica em pé. Você põe o estetoscópio em sete lugares, troca de peça, pede manobras, sente o pulso e descreve o que ouviu. Todos os pacientes têm um coração próprio, e entraram os seis do lote 12.
- **Exame do pulmão.** De costas e de frente, em onze pontos: ouvir, bater com o dedo e sentir a voz com as duas mãos. A pessoa respira fundo, sopra, tosse e diz trinta e três. Todos os pacientes têm um pulmão próprio, e entraram os seis do lote 13.
- **Exame da barriga.** Deitada, com os joelhos dobrados: ouvir, bater, apertar de leve e fundo, medir o fígado com a caneta, virar de lado para ver se o líquido escorre e bater com o punho nas costas. O rosto responde antes do texto. Todos os pacientes têm uma barriga própria, o treino tem dez, e entraram os seis do lote 14.

- **Exame das pernas.** Uma ao lado da outra, de frente e por trás, em pé: apertar e ver se a marca fica, passar a fita na mesma altura, comparar o calor, sentir os pulsos no ritmo do coração da pessoa e abrir os dedos do pé. Todos os pacientes têm pernas próprias, e o treino tem seis.
- **Exame do pescoço.** De lado, com a cabeceira em cinco inclinações: a luz rasante mostra as veias, a régua mede a coluna na vertical, a mão aperta a barriga e dois dedos sentem o pulso. De frente: a traqueia, os caroços em seis lugares e as axilas. Todos os pacientes têm um pescoço próprio, e o treino tem sete.
- **Exame da garganta.** Sentada, de boca aberta: a luz segue a mão, o abaixador baixa a língua ou dá ânsia, o "aaah" levanta o céu da boca, as bochechas se afastam e o nariz tem a sua vista. Todos os pacientes têm uma boca própria, e o treino tem oito.

Falta do exame físico, com os textos prontos em `docs/casos/torax-e-abdome.md`:

1. **Gestos menores**, que ainda são texto: PA em pé, mucosas, apertar o osso e dar quatro passos, prova do laço, martelo.

## 1. O que sobrou dos 18 pacientes

- **Conferência clínica.** Os textos novos dos lotes 4, 5, 12, 13 e 14 seguem `docs/casos/`, mas falas, exames e retornos foram escritos sem leitura de médico ou docente. A parte "O que falta conferir" de cada lote continua valendo.
- **Receita ao pé da letra.** A tabela de cada lote está em `docs/casos/`, e o jogo ainda não lê a dose escrita. Entra com a "Receita escrita", no item 4.
- **Acompanhante fora de Caio.** O sistema existe (`acompanhante`, `quem_fala` e `altura` no caso) e hoje só Caio e Lívia usam. No retorno em que outra pessoa responde pelo paciente, ela ainda não aparece na cena.
- **Jogar os 18.** O teste atende todos sozinho; ninguém jogou os 18 com calma.

## 2. Alterações da marcha

Pedido de 28/12. Os casos são o lote 11, e a tabela de valores está em `docs/casos/lote-11-marcha.md`, em "O que falta na animação". Primeiro o sistema, com todas as marchas visíveis no modo desenvolvedor para serem avaliadas. Depois os casos.

O essencial, sem o qual o parkinsonismo só parece lentidão:

- **Balanço separado de cada braço.**
- **Comprimento do passo independente da velocidade.** Hoje `Corpo.passo_de` calcula um a partir do outro.

Em seguida: tipo de pausa (em pé, curvada ou sentada), virada em vários passos, tronco inclinado, hesitação na porta e tremor só da mão. Hoje `treme` move o corpo todo.

Marchas a preparar: antálgica, claudicação que aparece ao andar e melhora parado, parkinsoniana, ceifante, escarvante e atáxica. As três últimas ainda precisam de fonte de semiologia.

A pergunta "Como está para andar?" deve existir para todos os pacientes, para não entregar a resposta.

## 3. Lotes 6 a 10

Pressão que não baixa, falta de ar, primeiras semanas de fluoxetina, ardência para urinar e clonazepam. **Nádia, do lote 8, fica de fora** até a leitura de um docente ou profissional de saúde mental.

Dois detalhes que pedem código novo: no lote 6, escolher o manguito e medir de novo depois do repouso; no lote 9, Conceição chega com a filha, que fala primeiro.

## 4. Consulta mais completa

Os textos estão em `docs/casos/`, nos arquivos `receitas.md`, `ausculta.md`, `urgencias.md` e `familia.md`.

- **Receita escrita**, com dose, horário e duração. A pessoa segue ao pé da letra.
- **Exames que demoram dias**, com resultado sem destaque do que está alterado, e a opção de repetir.
- **Pacientes que voltam por causa de um erro**, inclusive meses depois.
- **Urgência na sala de espera.**
- **Famílias**, em que uma pessoa muda a história da outra.

## 5. Verbetes

O "?" tem treze textos: onze do primeiro caso, a ausculta do coração e o exame do pulmão. Os pacientes seguintes quase não têm verbete.

## 6. O que nunca foi conferido

- Conteúdo clínico lido por médico ou docente.
- Som: quem programou não ouve os arquivos. Os do coração e do pulmão são sintéticos, conferidos só pelo desenho da onda. Falta comparar com gravações reais, como as do [CirCor DigiScope](https://physionet.org/content/circor-heart-sound/1.0.3/) (coração, licença ODC-BY) e as de [Fraiwan e colaboradores](https://doi.org/10.17632/jwyy9np4gv.3) (pulmão, licença CC BY 4.0), e com o ouvido de um professor.
- Fluidez numa placa de vídeo de verdade e a passagem para tela cheia pelo F11 no Windows.
- Rename 2026, lista detalhada.
- "Doutor, é rapidinho", no lote 1, supõe o gênero de quem joga.

## Para depois, só com pedido

Gestão da UBS, visita domiciliar e criação do próprio personagem. Estão descritas em [PLANO.md](PLANO.md).
