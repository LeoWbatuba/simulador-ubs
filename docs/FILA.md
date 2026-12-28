# O que falta, em ordem

Atualizado em 28 de dezembro de 2026. Entregue uma versão jogável depois de cada parte. **Esta página pode citar desfechos de casos.**

## Onde o trabalho parou

Ordem pedida por Leonardo em 28/12, à noite: **exame físico primeiro**, depois as marchas.

Pronto em 28/12: a **ausculta cardíaca**. A pessoa vai à maca, troca de roupa atrás da cortina, deita, vira de lado, senta, inclina e fica em pé. Você põe o estetoscópio em sete lugares, troca de peça, pede manobras, sente o pulso e descreve o que ouviu. Todos os pacientes têm um coração próprio, e entraram os seis do lote 12.

Falta do exame físico, nesta ordem, com os textos prontos em `docs/casos/torax-e-abdome.md` e `lote-13-tosse.md`:

1. **Ausculta pulmonar**, com lugares na frente e nas costas, comparando os lados.
2. **Percussão** do tórax e **frêmito**.
3. **Abdome**: olhar, ouvir, percutir e palpar.
4. **Pernas**: inchaço, panturrilhas e pulsos.
5. **Lote 13**, que pede itens novos no catálogo. O armário está cheio, com 40 remédios: `ESTANTE`, em `unidade.gd`, precisa crescer.

## 1. O que sobrou dos 18 pacientes

- **Conferência clínica.** Os textos novos dos lotes 4 e 5 seguem `docs/casos/`, mas falas, exames e retornos foram escritos sem leitura de médico ou docente. A parte "O que falta conferir" de cada lote continua valendo.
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

O "?" tem doze textos: onze do primeiro caso e a ausculta do coração. Os pacientes seguintes quase não têm verbete.

## 6. O que nunca foi conferido

- Conteúdo clínico lido por médico ou docente.
- Som: quem programou não ouve os arquivos. Os do coração são sintéticos, conferidos só pelo desenho da onda. Falta comparar com gravações reais, como as do [CirCor DigiScope](https://physionet.org/content/circor-heart-sound/1.0.3/) (licença ODC-BY), e com o ouvido de um professor.
- Fluidez numa placa de vídeo de verdade e a passagem para tela cheia pelo F11 no Windows.
- Rename 2026, lista detalhada.
- "Doutor, é rapidinho", no lote 1, supõe o gênero de quem joga.

## Para depois, só com pedido

Gestão da UBS, visita domiciliar e criação do próprio personagem. Estão descritas em [PLANO.md](PLANO.md).
