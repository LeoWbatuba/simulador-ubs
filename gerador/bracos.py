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
def por(c):
    c["braco"] = BRACOS[c["id"]]
    for v in c["retorno"]["versoes"]:
        if (c["id"], v["nome"]) in POR_VERSAO: v["braco"] = POR_VERSAO[(c["id"], v["nome"])]
