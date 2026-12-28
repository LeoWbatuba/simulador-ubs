# Continuar no Claude Code, no Windows

Passos conferidos na documentação em 28 de dezembro de 2026. O Claude Code precisa de uma assinatura paga do Claude (Pro, Max, Ultra, Team ou Enterprise) e de Windows 10 versão 1809 ou mais novo.

## O que instalar

| Programa | Para quê | Onde |
| --- | --- | --- |
| App do Claude | Traz o Claude Code na aba **Code**, sem usar terminal | [Baixar para Windows](https://claude.ai/claude-code/desktop-download?platform=win) |
| Git para Windows | Baixar o projeto e enviar as mudanças | [git-scm.com](https://git-scm.com/downloads/win) |
| Godot 4.8, versão comum (não a .NET) | Abrir e testar o jogo | [godotengine.org](https://godotengine.org/download/archive/4.8-stable/) |
| Python 3 | Os atalhos de `tarefas.py` e o gerador | `winget install Python.Python.3.14` |

O Godot não tem instalador: extraia o zip numa pasta que não vá mudar, como `C:\Godot`. Dentro há dois programas. O que termina em `_console.exe` é o que o Claude Code usa.

## Passos

1. No PowerShell, baixe o projeto para a sua pasta de usuário:

   ```powershell
   cd $HOME
   git clone https://github.com/LeoWbatuba/simulador-ubs.git
   ```

2. Diga onde está o Godot. Troque o caminho, se for outro, e depois feche e abra o app do Claude:

   ```powershell
   [Environment]::SetEnvironmentVariable("GODOT", "C:\Godot\Godot_v4.8-stable_win64_console.exe", "User")
   ```

3. No app do Claude, clique na aba **Code**. Embaixo da caixa de texto, escolha **Local**, depois **Open folder…** e a pasta `simulador-ubs`.

4. Mande esta primeira mensagem:

   > Leia o CLAUDE.md e o docs/FILA.md. Confira se Git, Python 3 e Godot 4.8 estão funcionando e me ajude com o que faltar. Configure o Git deste projeto para usar o e-mail anônimo do GitHub que já está nos commits. Depois rode `python tarefas.py importar` e `python tarefas.py testar` e me diga se terminou com zero falhas.

Quem prefere o terminal instala com `irm https://claude.ai/install.ps1 | iex`, entra na pasta e digita `claude`.

## Para jogar a partir do projeto

Abra o Godot, clique em **Importar**, escolha o `project.godot` da pasta e aperte F5. Os jogos salvos são os mesmos do executável, porque ficam em `%APPDATA%\Godot\app_userdata\UBS`.

Para criar o executável, o Godot pede uma vez os modelos de exportação, cerca de 1,3 GB, em Editor, Gerenciar Modelos de Exportação.

Fontes: [app do Claude](https://code.claude.com/docs/en/desktop-quickstart), [instalação do Claude Code](https://code.claude.com/docs/en/setup), [Python no Windows](https://learn.microsoft.com/windows/python).
