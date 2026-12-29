import re
# O braço de cada pessoa na medida da pressão. As circunferências e quem tem cada achado são inventados; o que cada achado significa tem fonte no verbete "Medida da pressão".
# hiato: trecho mudo, em fração da descida entre a sistólica e a diastólica. som: 1 é o volume normal.
BRACOS = {
 "marlene": dict(circunferencia=29), "rosa": dict(circunferencia=29), "ivone": dict(circunferencia=32), "edson": dict(circunferencia=31), "claudia": dict(circunferencia=31),
 "marcio": dict(circunferencia=31), "renato": dict(circunferencia=29), "fabio": dict(circunferencia=28), "leandro": dict(circunferencia=29),
 "valdir": dict(circunferencia=37, som=.75),                    # obeso: manguito grande, som mais longe
 "tais": dict(circunferencia=25),                              # magra: manguito pequeno
 "lourdes": dict(circunferencia=26),                           # emagreceu: manguito pequeno
 "osvaldo": dict(circunferencia=33, hiato=[.24, .56]),         # 63 anos, hipertenso há anos: o hiato esconde a pressão alta
 "neide": dict(circunferencia=32, som=.35),                    # sangrando, pulso fino: sons fracos
 "camila": dict(circunferencia=29, ate_zero=True),             # gestante: o som abafado segue até zero
}
POR_VERSAO = {("neide", "internou"): dict(som=1), ("neide", "desmaiou"): dict(som=.8), ("neide", "cuidada"): dict(som=1), ("neide", "sangrou_de_novo"): dict(som=.45),
 ("fabio", "sangrou"): dict(som=.55), ("fabio", "desidratado"): dict(som=.7)}
EM_PE = "PA em pé"
def em_pe(texto): # "98/64 mmHg, com tontura." vira os números que o aparelho mostra
    achou = re.fullmatch(r"(\d+)/(\d+) mmHg, (.+)\.", texto)
    if not achou: return dict(s=0, d=0, sente="") # "Não tolera ficar em pé.": sem aparelho, fica o texto
    s, d, sente = achou.groups()
    return dict(s=int(s), d=int(d), sente=sente)
def de_pe(c):
    if EM_PE not in c["exame"]: return
    c["em_pe"] = em_pe(c["exame"][EM_PE]); c["exame_secoes"].setdefault(EM_PE, [])
    for v in c["retorno"]["versoes"]:
        if v.get("pressao") and EM_PE not in v.get("exame", {}): # a pressão mudou: a de pé muda junto, e quem tinha tontura precisa de texto próprio
            assert c["em_pe"]["sente"] == "sem tontura", (c["id"], v["nome"], "falta a PA em pé")
            v.setdefault("exame", {})[EM_PE] = "%d/%d mmHg, sem tontura." % (v["pressao"]["sistolica"] - 4, v["pressao"]["diastolica"] + 2)
        if EM_PE in v.get("exame", {}): v["em_pe"] = em_pe(v["exame"][EM_PE])
def por(c):
    c["braco"] = BRACOS[c["id"]]
    for v in c["retorno"]["versoes"]:
        if (c["id"], v["nome"]) in POR_VERSAO: v["braco"] = POR_VERSAO[(c["id"], v["nome"])]
