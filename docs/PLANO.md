# Plano do jogo

Este é o registro do que o jogo quer ser e das decisões já tomadas. Foi atualizado em 28 de dezembro de 2026. O que falta fazer, em ordem, está em [FILA.md](FILA.md).

## A ideia

O jogo treina raciocínio clínico na atenção primária. Quem joga é o médico de uma UBS: abre a porta de manhã, chama quem espera, conversa, examina, escreve o prontuário e decide a conduta. A pessoa volta semanas depois, melhor ou pior, conforme o que foi decidido.

A forma mais comum de estragar um simulador médico é transformá-lo em quiz, com os dados na tela e uma pergunta sobre o diagnóstico. Na consulta real ninguém entrega os dados. O raciocínio está em decidir o que perguntar, o que examinar e o que ainda não se sabe. Por isso cada caso tem uma parte escondida, e só as ações de quem joga a revelam.

A avaliação separa processo de resultado. Quem acerta o diagnóstico sem perguntar por sinais de alarme teve sorte, e a devolutiva diz isso.

## O que já existe

| Parte | Situação |
| --- | --- |
| UBS e consultório | Em 3D de baixa resolução, com sala de espera, recepção, farmácia e quatro portas. Só o consultório 1 funciona. |
| Pessoas | Desenho 2D de corpo inteiro, de frente, de lado e de costas. Levantam, andam, mancam, sentam. O jeito de andar é informação clínica. |
| Consulta | Perguntas prontas, em grupos, com variações de texto. Algumas têm mais de um jeito de perguntar, e um deles fecha a resposta. |
| Exame | Lista de exames, escalas, balança com animação e pressão medida à mão, com os sons de Korotkoff. |
| Prontuário | Ficha de anamnese na primeira consulta, SOAP nos retornos. Corretor de etapas e de fatos. |
| Conduta | Diagnóstico com grau de certeza, diferenciais, remédios, exames, cuidados e prazo de retorno. |
| Devolutiva | Mapa visual do que pesou, por partes, com pontos. |
| Dias | Agenda, horários, prestígio, experiência por tema e vínculo com cada pessoa. |
| Verbetes | Onze, ligados entre si, abertos pelo "?". Só cobrem o primeiro caso e o que ele cita. |
| Pacientes | Trinta e três: três longos (Marlene, Valdir, Lourdes) e trinta curtos. |
| Modo desenvolvedor | Escolhe paciente e versão do retorno, preenche a consulta, para o relógio, muda prestígio e vínculo. |

## Decisões e o motivo de cada uma

**Primeira pessoa, com a pessoa em 2D.** De perto, o olhar que desvia ou a lágrima contida viram dado clínico. A sala é 3D porque é fácil de fazer bem com caixas e texturas. As pessoas são desenho porque o corpo em 3D ficou estranho, em especial as pernas.

**Muitos pacientes parecidos, com poucas diferenças.** Seis pessoas chegam com a mesma frase e respondem às mesmas perguntas. O que muda entre elas é pouco, e essa pouca coisa muda a conduta. Quem recebe um caso por capítulo já sabe a resposta pelo capítulo.

**Perguntas prontas, com defesa contra o próprio defeito.** Uma lista lembra o que perguntar. Para compensar, ela mistura perguntas úteis, neutras e irrelevantes, e o tempo da consulta pesa.

**O tempo pressiona e não encerra.** Passados os 15 minutos, batem à porta e a sala de espera reclama. Quem encerra é o médico. Ler e escrever não gastam relógio, porque o objetivo é aprender.

**Papel e prontuário são coisas diferentes.** O papel guarda o que se pensa e nunca vale nota. O prontuário guarda o que se assume. Hipótese não é proibida no prontuário: a [Resolução CFM nº 1.638/2002](https://www.legisweb.com.br/legislacao/?id=98099) a inclui entre os itens obrigatórios. Ela só precisa estar marcada como hipótese.

**O corretor não finge entender texto.** Procurar palavras-chave erraria nos dois sentidos, porque "nega ideação" e "ideação presente" contêm a mesma palavra. O jogo confere etapas em branco e fatos inseridos a partir da consulta. A qualidade do raciocínio escrito fica para uma leitura fora do jogo, do arquivo `prontuario_consulta_N.txt` que ele salva.

**O "?" não resolve o caso.** Ele só alcança palavras que já apareceram na tela. O verbete explica o assunto e não diz o que fazer com aquela pessoa.

**A pessoa volta.** O mesmo caso tem vários retornos, conforme a conduta, o prazo e o vínculo. Isso reaproveita o conteúdo semanas depois, que é revisão espaçada disfarçada de consulta.

**Godot 4.8.** Cenas, código e dados são arquivos de texto. Não troque de versão no meio de uma etapa.

## Fontes e validade

| Fonte | Versão usada | Observação |
| --- | --- | --- |
| PCDT de hipertensão | [Portaria SECTICS/MS nº 49, de 23/07/2025](https://www.gov.br/conitec/pt-br/midias/protocolos/pcdt-hipertensao-arterial-sistemica.pdf/@@download/file) | As doses estão na versão resumida, de 2026 |
| PCDT de diabetes tipo 2 | Portaria SCTIE/MS nº 13, de 21/02/2026 | Revogou a de 2024, que ainda circula |
| Rename | [Portaria GM/MS nº 12.741](https://atlaspublico.com.br/noticias/ministerio-da-saude-estabelece-a-rename-2026-e-atualiza-a-111369), em vigor desde 16/12/2026 | A lista detalhada de 2026 ainda não foi conferida. As apresentações vêm da de 2024. |
| Medida da pressão | [Tabela de técnica](https://pmc.ncbi.nlm.nih.gov/articles/PMC9949730/table/c33) | Usada no manguito e nos sons |

Um jogo fixa o erro por repetição, e uma dose errada tem a mesma aparência de uma certa. Por isso nenhum caso está pronto sem fonte citada. A melhor revisão continua sendo a leitura por alguém docente de Medicina de Família.

## Ideias guardadas para depois

Foram combinadas e não devem ser começadas sem pedido:

- **Gestão da UBS.** Um segundo modo, em que se administra a unidade e só se atendem os casos difíceis que a equipe encaminha.
- **Visita domiciliar.**
- **Criação do próprio personagem**, com representatividade de corpos, tons de pele, cabelos e deficiências.
