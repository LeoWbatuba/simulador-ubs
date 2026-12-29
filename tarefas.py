"""Atalhos do projeto. Uso: python tarefas.py <tarefa>

  importar            prepara as imagens novas (na primeira vez e depois de mudar arte/)
  verificar           procura erros de sintaxe em scripts/ e testes/
  testar [pasta]      os testes jogam sozinhos; com uma pasta, abre a janela e guarda fotos das telas
  dados               roda o gerador e escreve dados/*.json
  desenhar [ids]      refaz o corpo inteiro dos pacientes, vestidos e de avental (precisa de numpy e Pillow)
  exportar            cria saida/UBS.exe e saida/UBS_windows.zip

O Godot é procurado na variável GODOT e depois no PATH (godot, godot4).
"""
import glob
import os
import re
import shutil
import subprocess
import sys
import zipfile
from concurrent.futures import ThreadPoolExecutor

RAIZ = os.path.dirname(os.path.abspath(__file__))
SAIDA = os.path.join(RAIZ, "saida")


def godot(*argumentos, limite=600):
    """Roda o Godot nesta pasta e devolve (código de saída, tudo o que ele escreveu)."""
    programa = os.environ.get("GODOT") or shutil.which("godot") or shutil.which("godot4")
    if not programa or not (os.path.isfile(programa) or shutil.which(programa)):
        sys.exit("Não achei o Godot 4.8. Ponha o caminho dele na variável GODOT. No PowerShell:\n"
                 '  $env:GODOT = "C:\\caminho\\Godot_v4.8-stable_win64_console.exe"')
    r = subprocess.run([programa, "--path", RAIZ, *argumentos], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=limite)
    return r.returncode, r.stdout.decode("utf-8", "replace")


def python(*argumentos):
    codigo = subprocess.run([sys.executable, "-X", "utf8", *argumentos], cwd=RAIZ).returncode
    if codigo:
        sys.exit(codigo)


def importar():
    godot("--headless", "--import")
    print("Imagens prontas.")


def verificar():
    ruins = 0
    for script in sorted(glob.glob(os.path.join(RAIZ, "scripts", "*.gd")) + glob.glob(os.path.join(RAIZ, "testes", "*.gd"))):
        nome = os.path.relpath(script, RAIZ).replace(os.sep, "/")
        erros = re.findall(r"^.*(?:Parse Error|Compile Error).*$", godot("--headless", "--check-only", "-s", nome)[1], re.M)
        for e in erros:
            print(nome, e.strip())
        ruins += len(erros)
    print("%d erros de sintaxe" % ruins)
    return ruins


def testar(pasta=None):
    extra = ["--", "--fotos=" + os.path.abspath(pasta)] if pasta else []
    if pasta:
        os.makedirs(pasta, exist_ok=True)
    modo = [] if pasta else ["--headless"] # sem fotos não precisa de janela
    testes = sorted(glob.glob(os.path.join(RAIZ, "testes", "*.gd")))

    def rodar(script):
        return godot(*modo, "--fixed-fps", "60", "-s", "testes/" + os.path.basename(script), *extra)

    ruins = 0
    # Cada teste guarda seus dados numa pasta própria, então rodam juntos. Com janela, um de cada vez, para não disputarem o mouse.
    with ThreadPoolExecutor(1 if pasta else len(testes)) as juntos:
        for script, (codigo, texto) in zip(testes, juntos.map(rodar, testes)):
            linhas = texto.splitlines()
            for i, l in enumerate(linhas):
                if re.search(r"FALHOU|SCRIPT ERROR|sem caminhada|não chegou", l):
                    print("\n".join(linhas[i:i + 4] if "SCRIPT ERROR" in l else [l]))
            fim = [l for l in linhas if l.startswith("falhas:")]
            certos = sum(l.startswith("ok") for l in linhas)
            print("%s: %d conferências certas, %s" % (os.path.basename(script), certos, fim[0] if fim else "e o teste NÃO chegou ao fim (código %d)" % codigo))
            ruins += fim != ["falhas: 0"] or "SCRIPT ERROR" in texto
    return 1 if ruins else 0


def dados():
    python("gerador/curtas.py")
    python("gerador/urgencias.py")
    python("gerador/caminhos.py")


def desenhar(*ids):
    python("ferramentas/corpos.py", *ids)
    python("ferramentas/avental.py", *ids)
    importar()


def exportar():
    os.makedirs(SAIDA, exist_ok=True)
    exe = os.path.join(SAIDA, "UBS.exe")
    if os.path.exists(exe):
        os.remove(exe)
    texto = godot("--headless", "--export-release", "Windows", exe)[1]
    if not os.path.exists(exe):
        print(texto)
        sys.exit("Não exportou. Os modelos de exportação do Godot 4.8 estão instalados? (Editor > Gerenciar modelos de exportação)")
    with zipfile.ZipFile(os.path.join(SAIDA, "UBS_windows.zip"), "w", zipfile.ZIP_DEFLATED) as z:
        z.write(exe, "UBS.exe")
    print("Pronto: saida/UBS.exe e saida/UBS_windows.zip")


if __name__ == "__main__":
    for fluxo in (sys.stdout, sys.stderr): # acentos no terminal do Windows
        fluxo.reconfigure(encoding="utf-8", errors="replace")
    TAREFAS = {f.__name__: f for f in (importar, verificar, testar, dados, desenhar, exportar)}
    if len(sys.argv) < 2 or sys.argv[1] not in TAREFAS:
        sys.exit(__doc__)
    sys.exit(TAREFAS[sys.argv[1]](*sys.argv[2:]))
