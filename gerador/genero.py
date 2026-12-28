# Confere se cada texto concorda com o gênero da pessoa atendida. Roda no fim de curtas.py e para tudo se achar erro.
# O que se refere a outra pessoa ou a uma coisa entra em ACEITOS, um por um, depois de lido.
import json, re, os, sys
PARES = """senhor senhora|orientado orientada|seguro segura|cansado cansada|sozinho sozinha|tonto tonta|zonzo zonza|preocupado preocupada|obrigado obrigada|deitado deitada|sentado sentada|acordado acordada
assustado assustada|animado animada|desanimado desanimada|irritado irritada|agitado agitada|parado parada|internado internada|inchado inchada|corado corada|pálido pálida|suado suada|abatido abatida|arrumado arrumada
esquecido esquecida|confuso confusa|perdido perdida|nervoso nervosa|ansioso ansiosa|quieto quieta|calado calada|moído moída|disposto disposta|magro magra|gordo gorda|calmo calma|tranquilo tranquila|sumido sumida
largado largada|separado separada|casado casada|viúvo viúva|solteiro solteira|pardo parda|preto preta|branco branca|católico católica|evangélico evangélica|aposentado aposentada|enjoado enjoada|dolorido dolorida
machucado machucada|desidratado desidratada|hidratado hidratada|curado curada|medicado medicada|tratado tratada|liberado liberada|atendido atendida|avisado avisada|acostumado acostumada|envergonhado envergonhada
desconfiado desconfiada|sonolento sonolenta|lento lenta|vermelho vermelha|procurado procurada|deprimido deprimida|idoso idosa|pronto pronta|bravo brava|sedado sedada|bom boa|ele ela|dele dela|nele nela|o_machuca a_machuca|o_ameaça a_ameaça""".replace("\n", "|")
PARES = [p.split() for p in PARES.split("|")]
FORA = (".quando", ".id", ".retrato", ".aparencia", ".secoes", "exame_secoes", ".nome", ".genero", ".mapa")
def textos(x, cam=""):
    if isinstance(x, str): yield cam, x
    elif isinstance(x, dict):
        for k, v in x.items(): yield from textos(v, cam + "." + k)
    elif isinstance(x, list):
        for i, v in enumerate(x): yield from textos(v, "%s[%d]" % (cam, i))
def suspeitos(caso):
    fem = caso.get("genero", "feminino") == "feminino"
    for cam, t in textos(caso):
        if t.startswith("res://") or any(f in cam for f in FORA): continue
        for m, f in PARES:
            errada = (m if fem else f).replace("_", " ")
            for a in re.finditer(r"\b%s(s?)\b" % re.escape(errada), t, re.I):
                if a.group(1) == "": yield cam, errada, t
def confere(pasta, aceitos):
    P = json.load(open(pasta + "pacientes.json",encoding='utf-8')); erros = []; usados = set()
    for i in P["longos"] + P["curtos"]:
        for cam, palavra, t in suspeitos(json.load(open(pasta + i + ".json",encoding='utf-8'))):
            chave = next((k for k in sorted(aceitos, key=lambda k: -len(k[2])) if k[0] in (i, "*") and k[1] == palavra and k[2] in t), None)
            if chave: usados.add(chave)
            else: erros.append((i, palavra, cam, t))
    return erros, [k for k in aceitos if k not in usados]
if __name__ == "__main__":
    for e in confere(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "dados", ""), ())[0]: print("%s | %s | %s | %s" % e)
