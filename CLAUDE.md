# Simulador de UBS

Jogo de estudo em pixel art, em Godot 4.8, sobre a consulta na atenção primária brasileira. É um projeto pessoal de quem estuda medicina, e o repositório é público. O plano está em `docs/PLANO.md`, a fila em `docs/FILA.md` e os casos escritos em `docs/casos/`.

## Como responder a quem pede

- Em português, com frases completas. O resultado vem primeiro.
- Seja rigoroso em medicina. Se uma ideia ou um raciocínio estiver errado, conteste e explique por quê, em vez de concordar.
- Separe o que é consenso, o que é controverso e o que é só plausível. Diga o que não foi conferido.
- **Não conte respostas.** Quem pede também joga. Não diga que paciente tem qual doença, achado ou jeito de andar, a menos que perguntem. `docs/casos/` revela tudo: avise antes de citar.

## Tarefas

`tarefas.py` serve em Windows, Mac e Linux. Ele procura o Godot na variável `GODOT` e depois no PATH. No Windows, use o executável que termina em `_console.exe`, porque o outro não mostra o texto.

| Comando | O que faz |
| --- | --- |
| `python tarefas.py importar` | Prepara as imagens. Rode na primeira vez e sempre que mudar `arte/`. |
| `python tarefas.py verificar` | Erros de sintaxe |
| `python tarefas.py testar` | Os cinco testes jogam sozinhos e ao mesmo tempo, sem abrir janela. Cada um termina com `falhas: 0`. |
| `python tarefas.py testar fotos` | O mesmo, com janela, e guarda uma foto de cada tela em `fotos/` |
| `python tarefas.py dados` | Roda o gerador e reescreve `dados/` |
| `python tarefas.py desenhar marlene` | Refaz o corpo inteiro de alguém. Precisa de `pip install -r requirements.txt`. |
| `python tarefas.py exportar` | Cria `saida/UBS.exe`. Precisa dos modelos de exportação do Godot 4.8. |

Depois de cada mudança: `verificar`, `testar` e, se mexeu no que se vê, olhe a foto. Só diga que funciona depois de rodar.

## Estrutura

| Pasta | O que é | Quem escreve |
| --- | --- | --- |
| `scripts/`, `cenas/` | O jogo | À mão |
| `dados/` | Pacientes, remédios, exames, diagnósticos, horários | O gerador, com as exceções abaixo |
| `gerador/` | Python que escreve `dados/` | À mão |
| `ferramentas/` | Python que desenha as imagens e sintetiza os sons | À mão |
| `arte/` | Imagens e sons | `ferramentas/`. Nunca edite à mão. |
| `verbetes/` | Textos que o "?" abre, em Markdown com links `[[assim]]` | À mão |
| `testes/` | Os testes que jogam: `teste.gd` (o jogo todo), `rua.gd`, `farmacia.gd`, `recepcao.gd` e `trajetos.gd` (ninguém atravessa parede, balcão ou móvel, e toda porta abre) | À mão |
| `docs/` | Plano, fila, casos e imagens do README. O Godot ignora a pasta. | À mão |

`dados/marlene.json` é lido **e** reescrito pelo gerador. `dados/farmacia.json` (armário, estoque e o que não é do SUS) e `dados/tempo.json` são só à mão. Em todos os outros JSON, a edição manual se perde na próxima geração.

### O jogo por dentro

- `jogo.gd` junta tudo: entrada, painéis, relógio, abrir e encerrar a consulta. Começa por `inicio.gd`, a tela inicial.
- `sala.gd` é o consultório em 3D, desenhado em 320x180 e ampliado. `unidade.gd` é o resto da UBS, no mesmo espaço 3D: consultório em z maior que -2,8, sala de espera depois. As luzes do consultório ficam na camada 1, e as da UBS, na 2.
- `corpo.gd` mostra a folha de desenhos de cada pessoa (`arte/corpos/<id>.png`), virada para a câmera. `pessoa.gd` faz andar, sentar, mancar, hesitar, virar em bloco e parar no caminho. `passarela.gd` é o corredor com duas câmeras em que `painel_marcha.gd` examina quem anda, e `marcha.gd` lê o campo `andar` e compara. `pesagem.gd` e `visor.gd` cuidam da balança.
- `maca.gd` leva a pessoa à maca: cortina, avental, deitar, virar, sentar, ficar de costas, ficar em pé e voltar. Os desenhos saem de `ferramentas/maca.py` e `avental.py`, uma folha por paciente, em `arte/maca/`.
- `coracao.gd` é o som: monta cada batida com peças curtas de `arte/sons/coracao/`, conforme o foco, a peça, a posição e a manobra. `painel_ausculta.gd` é a tela, e `descricao.gd` compara o que você descreveu com o que havia.
- `pulmao.gd` faz o mesmo com o ar, a batida do dedo e a voz, em onze pontos do tórax. `painel_torax.gd` é a tela, e `torax.gd` compara. `barriga.gd`, `painel_abdome.gd` e `abdome.gd` são o mesmo para a barriga: onde está cada órgão, o líquido que escorre, os roncos e o que dói. `batida.gd` é a percussão das duas telas, um golpe de cada vez. `pernas.gd` e `painel_pernas.gd` são as pernas: a marca do dedo, a fita, o calor, os dedos do pé e o pulso, que `pulsacao.gd` faz bater no ritmo do coração da pessoa. `pescoco.gd` e `painel_pescoco.gd` são o pescoço: a coluna de sangue nas veias, que a cabeceira, o ar e a mão na barriga movem, o pulso, a traqueia e os caroços. Cinco nomes de exame abrem essa tela, e cada parte descrita vai para o exame da lista que a cobre (`VAI_PARA`). `garganta.gd` e `painel_garganta.gd` são a boca e o nariz: a luz que segue a mão, a língua que desce com o abaixador, a ânsia, o "aaah", as bochechas e as narinas. Três nomes de exame abrem essa tela, e cada pessoa tem só um deles. `reflexos.gd` e `painel_reflexos.gd` são o martelo: o golpe no tendão, o reforço, o pé empurrado e a sola riscada. `maos.gd` e `painel_maos.gd` são as mãos: estendidas, com a folha de papel, no colo e indo até o seu dedo, tudo feito na cadeira. `escada.gd` faz as contas de quem reduz um remédio em gotas, por degraus de duas semanas. Todas herdam de `painel_exame.gd`, que cuida do som, do traço, das páginas e da janela ao vivo.
- Os `.import` de `arte/sons/coracao/`, `arte/sons/pulmao/` e `arte/sons/barriga/` precisam de `compress/mode=0`, porque o jogo lê as amostras.
- Um exame com tela própria entra em `EXAMES_NA_MACA`, em `jogo.gd`, e o que você descreveu nele fica em `Ficha.descritos`.
- `rua.gd` é a rua atrás da porta da frente, com carros e pedestres, e `farmacia_central.gd`, a farmácia do outro lado. Cada lugar tem a sua camada de luz (4 e 8).
- `farmacia.gd` guarda o estoque da UBS, as receitas por entregar, os pedidos e a sacola. `painel_farmacia.gd` são os balcões e a sacola, e `guia_da_farmacia.gd`, o próximo passo no canto da tela. Remédio novo nas condutas precisa entrar em `dados/farmacia.json`, em `itens` e `estoque`, ou em `fora`. O que o médico aplica no consultório entra também em `na_hora`.
- `jornal.gd` e `painel_tv.gd` são a TV da recepção, com notícias inventadas. `bebedouro.gd` é a animação de beber água.
- `agenda.gd` é o calendário, a fila e o prestígio. `ficha.gd` é uma consulta: achados, texto, conduta e a versão em que a pessoa volta. `regra.gd` avalia as condições escritas nos dados. Quem sai sem retorno pode aparecer sozinho: `Ficha.prazo` diz em quantos dias, a visita leva `veio`, e `Agenda.marcadas` a esconde até o dia. As voltas de meses depois ficam em `gerador/meses.py`, com a pergunta "De onde veio?" em `painel_conduta.gd` e a linha do tempo em `linha_do_tempo.gd`.
- `receita.gd` é a receita escrita: a tabela de doses, a frase da folha, a leitura ao pé da letra e o que a pessoa conta no retorno. `painel_receita.gd` é a linha que se preenche dentro do Plano, `fita.gd`, o dia desenhado, e `folha_da_receita.gd`, a folha que se assina para encerrar. As doses ficam em `gerador/receitas.py`, e as voltas de quem seguiu um papel errado, em `gerador/leituras.py`, que roda por último sobre os casos prontos. Os desenhos saem de `ferramentas/receita.py`.
- `laudo.gd` monta a folha do laboratório a partir da frase do caso, e `folha_do_laudo.gd` a mostra, com a caneta que circula. `painel_resultados.gd` é a bandeja da mesa, e `painel_exames.gd`, a aba do computador. O que chegou e o que se fez com cada resultado ficam em `Ficha.laudos` e `Ficha.bandeja`. As linhas e faixas saem de `gerador/laudos.py`, o que cada linha quer dizer, de `gerador/sentidos.py`, e as voltas de quem foi chamado antes, de `gerador/chamados.py`. Exame novo num caso precisa de uma linha em `LIDOS`: o gerador para se faltar.
- `urgencia.gd` é quem passou mal na sala de espera: o tempo em segundos, a gravidade que sobe sozinha, o que cada remédio faz e quando, as duas mãos que trabalham ao mesmo tempo e a devolutiva com a linha do tempo. `painel_urgencia.gd` é a sala de enfermagem, com a cena desenhada quadro a quadro e o monitor que só mostra o que foi medido. `painel_batida.gd` é a técnica à porta no meio da consulta. As palavras ficam em `gerador/urgencias.py`, os desenhos em `ferramentas/urgencias.py`, e quem aparece e quando, em `Agenda.sortear_urgencia`. Pessoa nova precisa de uma entrada em `P`, de uma dupla em `PORTA` e `PERGUNTAS`, de uma lista em `AVALIACAO` e `FIM`, e do desenho em `GENTE`, em `ferramentas/urgencias.py`.
- Parentes: o campo `familia` de um caso traz os ids dos parentes. `Ficha.atendidos()` lê as consultas encerradas deles na mesma pasta e sustenta as condições `atendeu` e `nao_atendeu` e o campo `so_se_atendeu` de uma reação; `conta`, numa reação, guarda em `Ficha.contados` o paciente de quem se falou, e as condições `contou`, `contaram` e `nao_contaram` o consultam. Quebrar o sigilo desconta do vínculo inicial da consulta seguinte **da pessoa exposta**, dois pontos por pessoa. O parentesco é costurado em `gerador/familia.py`, que roda sobre os casos prontos e por isso precisa ser reaplicado onde eles forem gerados de novo. Em `gerador/caminhos.py`, um caminho pode trazer um quarto elemento com os parentes a atender antes.
- Verbetes: `verbetes.gd` lê os arquivos de `verbetes/`, acha os termos de cada um dentro de qualquer texto do jogo e devolve o corpo em BBCode; `ajuda.gd` é a folha que abre no "?". Um verbete novo precisa de três coisas: cabeçalho com `nome`, `sinonimos` (separados por ponto e vírgula) e `conferido`; pelo menos um endereço `https://` no fim, com as fontes; e nenhum `[[link]]` para nome ou sinônimo que não exista, porque `teste.gd` confere isso em "verbete íntegro". **Sinônimo não pode se repetir entre dois verbetes**, senão o clique vai para o primeiro que casar. Como os termos são achados sozinhos em todos os textos, um verbete novo vale para todos os pacientes de uma vez.
- `corretor.gd` confere o prontuário e `avaliador.gd` monta a devolutiva.
- `painel_*.gd` são as telas. As abas do computador herdam de `computador.gd`, e as demais, de `painel.gd`.
- `teste_rapido.gd` e `painel_teste.gd` são o modo desenvolvedor (F2 dentro do jogo aberto por ele).
- `janela.gd` faz a tela preencher qualquer proporção. A interface tem base 640x360.

### Um paciente novo

1. Escreva o caso em `docs/casos/`, pelo guia `docs/casos/formato-e-regras.md`.
2. Ponha-o no gerador. O lote 9 (`gerador/ardencia.py`, com os ajudantes de `gerador/molde.py`) é o modelo mais novo.
3. Acrescente a aparência em `PESSOAS`, em `ferramentas/retratos.py`. Depois rode `python tarefas.py desenhar <id>`, que refaz o retrato, o corpo e o avental.
4. `corpos.py` lê o campo `andar` de `dados/`. **Se mudar o jeito de andar de alguém, redesenhe essa pessoa.** O teste avisa com "sem caminhada desenhada".
5. Rode o teste. Ele joga todos os caminhos de cada caso e confere nomes, concordância de gênero, largura dos textos e se a conduta boa passa de 90 pontos.

## Regras que não mudam sem combinar

**Conteúdo clínico**

- Todo dado clínico tem fonte aberta, com ligação e data. Preferir a brasileira: PCDT, Rename, bula, TelessaúdeRS.
- O que foi inventado ou não foi conferido fica marcado. Nada aqui foi revisado por médico ou docente: não escreva o contrário.
- Nunca use dados de paciente real, nem disfarçados. Se aparecer algum num arquivo, não copie e avise.
- Suicídio e acidente com vítima nunca são castigo por erro. **Nádia, do lote 8, ficou de fora e só entra depois da leitura de um docente ou profissional de saúde mental.** Quando entrar: sem piada, sem cronômetro, sem perder pontos por tempo e sem outro caso pesado no mesmo dia.
- Os sons do coração são sintéticos e ninguém da área os conferiu. O jogo diz isso no treino e no verbete. Não tire o aviso antes da conferência.
- Condutas defensáveis valem as duas, com a diferença explicada.

**Não entregar a resposta**

- O jogo mostra e não comenta. Se alguém manca, ninguém diz. No coração, no pulmão e na barriga, quem joga ouve, bate, aperta e descreve; o nome só aparece na devolutiva. Exame alterado não vem destacado.
- Listas de perguntas, exames e diagnósticos são iguais para pacientes parecidos.
- O "?" explica um assunto que já está na tela. Ele não diz o que fazer com aquele paciente.
- Na sala de espera não se vê o que só o exame mostraria.

- A folha do laboratório chega fechada e sem nada em destaque. O que está fora da faixa só se diz na devolutiva.
- A receita em branco ou errada não ganha aviso antes da assinatura. Só na dificuldade simples a folha diz em que remédio falta algo.

**Tempo e avaliação**

- Consulta de 15 minutos que pressiona e nunca encerra sozinha. São 4 a 5 por dia, das 7h30 às 11h e das 13h30 às 17h.
- O relógio para enquanto se lê, se escreve, se espera alguém andar ou se usa a balança. Ir à maca gasta meio minuto, e o exame corre no tempo real.
- Papel é pensamento e não vale nota. Prontuário é registro e passa pelo corretor.
- O prestígio valoriza a consulta humanizada: vínculo, jeito de perguntar e escutar.
- Três dificuldades: simples, média e difícil.

**Interface**

- Tela limpa, com pouco texto. A devolutiva é visual. Os comandos ficam em Esc, Controles: toda tecla nova entra ali.
- Animação pode ser pulada com Espaço, sem mudar o tempo gasto. Fora de uma animação, Espaço é o pulo, e F senta os dois de uma vez.
- Não supor o gênero de quem joga.

**Arte e licenças**

- Imagens e sons saem dos programas de `ferramentas/`. A única peça de fora é a fonte VT323 (SIL OFL 1.1).
- Material de terceiros só com licença que permita redistribuir, e com a origem anotada no README.

**Repositório público**

- Nada pessoal: nome, e-mail, jogos salvos, prontuários, fichas preenchidas, senhas.
- Os commits usam o e-mail anônimo do GitHub (`...@users.noreply.github.com`, já no histórico), nunca o pessoal. Confira `git config user.email` antes do primeiro.
- Nunca reescreva o histórico nem use `push --force`.

## Estilo do código

- GDScript com tabulação, tipos onde ajudam, nomes e comentários em português. O comentário diz o porquê.
- Poucos arquivos e pouca abstração. Reaproveite antes de criar.
- Condição nova em `regra.gd` ou `ficha.gd` precisa entrar em `_condicao_integra`, em `testes/teste.gd`, e na tabela de `docs/casos/formato-e-regras.md`.
- Comportamento novo ganha uma conferência no teste.
- Python com `encoding="utf-8"` em todo `open`. No Windows o padrão é outro e estraga os acentos.

## Armadilhas conhecidas

- O teste guarda tudo em `user://teste_pacientes` e apaga essa pasta. Os jogos salvos de verdade ficam em `user://pacientes` (no Windows, `%APPDATA%\Godot\app_userdata\UBS\pacientes`). **Não apague essa pasta.**
- O teste precisa de `--fixed-fps 60`. Sem isso, as esperas por quadro ficam lentas.
- Falas mais longas que a caixa e botões largos demais não dão erro no Godot. Quem pega é o teste ou a foto.
- Não mude a escala da janela para números inteiros: foi isso que deixou uma borda preta em volta do jogo.
- `corpos.py` lê `dados/`, então rode o gerador antes dele.
- Quem volta com outra cara tem um **traje**: o desenho em `VARIANTES`, de `ferramentas/retratos.py`, e o retorno que o usa em `gerador/trajes.py`. Traje novo pede `retratos.py`, `corpos.py` e `avental.py`.
