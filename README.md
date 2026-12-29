# Simulador de UBS

Jogo de estudo em pixel art sobre a consulta na atenção primária brasileira. Você trabalha numa UBS em 3D, com pacientes desenhados em 2D: chama quem está esperando, conversa, examina, escreve o prontuário e decide a conduta. O paciente volta semanas ou meses depois, melhor ou pior, conforme o que foi decidido. De vez em quando alguém passa mal na sala de espera e a técnica bate à porta no meio da consulta. Alguns pacientes são parentes entre si, e o que você soube de um muda o que se espera de você com o outro, inclusive o que não se pode contar. Ao fim de cada consulta, uma devolutiva mostra o que pesou no raciocínio.

![A sala de espera](docs/sala_de_espera.png)
![A consulta](docs/perguntas.png)
![A medida da pressão](docs/pressao_nova.png)
![A ausculta do coração](docs/ausculta.png)
![O exame do pulmão](docs/pulmao.png)
![O exame da barriga](docs/barriga.png)
![O exame das pernas](docs/pernas.png)
![O exame do pescoço](docs/pescoco.png)
![O exame da garganta](docs/garganta.png)
![O exame dos reflexos](docs/reflexos.png)
![O exame das mãos](docs/maos.png)
![O exame da marcha](docs/marcha.png)
![A receita](docs/receita.png)
![O resultado de um exame](docs/resultados.png)
![A sala de enfermagem, numa urgência](docs/urgencia.png)
![Uma família: as três maneiras de fazer a mesma pergunta](docs/familia.png)
![O "?" abre o verbete do termo que você clicou](docs/verbete.png)

## Antes de usar

- **É material de estudo.** Não serve para decidir a conduta de ninguém.
- **Os pacientes são fictícios.** Nomes, histórias, exames e desfechos foram inventados. Qualquer semelhança é coincidência.
- **O conteúdo clínico ainda não foi revisado por médico ou docente.** Pode haver erro. As fontes usadas estão no fim dos verbetes, e nem tudo foi conferido em fonte primária.
- **Os sons do coração, do pulmão e da barriga são sintéticos.** Ninguém da área os conferiu ainda. Use-os para treinar a fase, o lugar e as manobras, e procure gravações reais para o ouvido.
- Alguns casos falam de depressão e de pensamentos de morte. Se isso toca você, o CVV atende de graça, 24 horas, pelo telefone 188.

## Como abrir

1. Instale o [Godot 4.8](https://godotengine.org/download).
2. Baixe este repositório e importe o arquivo `project.godot`.
3. Aperte F5.

Na tela inicial há o Simulador e o Modo desenvolvedor, que deixa escolher o paciente e abre com F2.

Depois de baixar uma versão nova, o Godot importa as imagens sozinho ao abrir o projeto.

## O que há em cada pasta

| Pasta | Conteúdo |
| --- | --- |
| `scripts/`, `cenas/` | O jogo, em GDScript |
| `dados/` | Pacientes, exames, remédios e avaliações, em JSON |
| `verbetes/` | Os textos que o "?" abre, com as fontes |
| `gerador/` | Programas em Python que escrevem os pacientes em `dados/` |
| `ferramentas/` | Programas em Python que desenham as imagens e sintetizam os sons |
| `arte/` | O resultado de `ferramentas/` |
| `testes/` | Os testes que jogam sozinhos: o jogo todo, a rua, as farmácias, a recepção e o caminho de cada pessoa pelas portas |
| `docs/` | O [plano](docs/PLANO.md), a [fila do que falta](docs/FILA.md) e os [casos escritos](docs/casos/README.md), com as fontes |

**Os arquivos de `docs/casos/` e `gerador/` revelam as respostas.** Quem quer jogar às cegas não deve abri-los.

## Para mexer no projeto

`CLAUDE.md` explica a estrutura, as regras e as armadilhas, para pessoas e para o Claude Code. Os passos para Windows estão em [docs/COMECAR-NO-WINDOWS.md](docs/COMECAR-NO-WINDOWS.md). Com Python 3 e o Godot 4.8:

```
python tarefas.py testar      # os testes jogam sozinhos, sem abrir janela
python tarefas.py dados       # reescreve dados/ a partir de gerador/
python tarefas.py exportar    # cria o executável de Windows
```

Se o Godot não estiver no PATH, ponha o caminho dele na variável `GODOT`. Para refazer imagens e sons: `pip install -r requirements.txt`.

## Créditos

Imagens e sons foram gerados pelos programas de `ferramentas/`. A fonte é a [VT323](https://fonts.google.com/specimen/VT323), de Peter Hull, sob a SIL Open Font License 1.1 (`arte/LICENCA_FONTE.txt`). O código foi escrito com ajuda do Claude.
