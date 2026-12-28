# O que falta, em ordem

Atualizado em 28 de dezembro de 2026. Entregue uma versão jogável depois de cada parte. **Esta página cita desfechos de casos que ainda não entraram.**

## Onde o trabalho parou

A última versão tem tela cheia em qualquer proporção (F11), Enter que segue pelo prontuário e a pesagem animada. O teste passa inteiro.

Os 18 pacientes dos lotes 3, 4 e 5 estavam no começo. Existe no código:

- `gerador/molde.py`: ajudantes comuns e a classe `Familia`, que monta seis pessoas a partir das mesmas perguntas.
- `gerador/garganta.py`: textos, respostas, retornos e avaliação dos seis do lote 3. Monta os seis sem erro, mas eles nunca entraram no jogo nem passaram pelo teste.
- Em `gerador/curtas.py`, a lista `FAMILIAS` está vazia de propósito. Com `garganta.F_` nela, os seis entram no jogo, e o teste vai apontar o que falta.

## 1. Os 18 pacientes

Para cada lote, os textos estão em `docs/casos/`. Falta:

1. **Escrever** `gerador/queimacao.py` (lote 4) e `gerador/inchaco.py` (lote 5), no molde de `garganta.py`.
2. **Listas**, em `gerador/dados.py`. Remédios: antibióticos, naproxeno, furosemida, isossorbida sublingual, adrenalina, pílula combinada. Exames: teste rápido de HIV e de sífilis, carga viral, hepatites, albumina, proteína e creatinina na urina, ecocardiograma, Doppler das pernas, dímero-D, ultrassom de abdome, endoscopia. Cuidados e diagnósticos novos: os que os três arquivos citam. Naproxeno precisa entrar também em `AINE` (`dados.py`) e em `PERIGO_D` (`curtas.py`).
3. **Apresentações do armário.** Vários itens ainda dizem "Falta conferir a apresentação na Rename". A lista conferida na Rename 2024 está em `docs/casos/receitas.md`, na parte "O que muda no armário".
4. **Grupos que abrem e fecham** nas listas de remédios, exames e cuidados, porque elas vão ficar longas.
5. **`gerador/caminhos.py`**: juntar `caminhos` e `boas` de cada família. Toda versão de retorno precisa de um exemplo de conduta que leve a ela.
6. **Concordância de gênero**: ler as frases que `genero.py` apontar e aceitar em `genero_aceitos.json` só as certas.
7. **Rosto e corpo** das 18 pessoas em `ferramentas/retratos.py`, mais a mãe de Caio.
8. **Acompanhante.** Caio é criança: a mãe senta, fala e aparece como "Mãe do Caio". Ele fica em pé ao lado, em escala 0,84. Na sala de espera, ela ocupa a cadeira vizinha. O computador mostra o retrato dele.
9. **ECG repetido** só depois do primeiro. `garganta.py` e `molde.py` já gravam essa dependência em `exame_depois`, que o jogo ainda não lê.

Cuidados de quem planejou: o problema na perna não pode aparecer na sala de espera (calça comum ou saia comprida), e os exames da garganta e da perna são iguais para os seis de cada lote.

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
- **Ausculta com som.** O texto descreve, e não dá o nome.
- **Pacientes que voltam por causa de um erro**, inclusive meses depois.
- **Urgência na sala de espera.**
- **Famílias**, em que uma pessoa muda a história da outra.

## 5. Verbetes

O "?" tem onze textos, todos do primeiro caso. Os pacientes seguintes quase não têm verbete.

## 6. O que nunca foi conferido

- Conteúdo clínico lido por médico ou docente.
- Som: quem programou não ouve os arquivos.
- Fluidez numa placa de vídeo de verdade e a passagem para tela cheia pelo F11 no Windows.
- Rename 2026, lista detalhada.
- "Doutor, é rapidinho", no lote 1, supõe o gênero de quem joga.

## Para depois, só com pedido

Gestão da UBS, visita domiciliar e criação do próprio personagem. Estão descritas em [PLANO.md](PLANO.md).
