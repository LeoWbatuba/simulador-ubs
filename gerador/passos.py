# Como cada pessoa vai da cadeira ao consultório. O jogo mostra e não comenta. Cada valor repete o que o exame ou a conversa do caso já diz.
# vel: 1 é o passo comum, 1,3 m por segundo. levanta: segundos para sair da cadeira. tonteia: segundos parada de pé antes de andar. manca: 0 a 1. folego: metros entre uma parada e outra. treme e bambeia: sim ou não.
PASSOS = {
 "marlene": {}, "rosa": dict(vel=1.08), "ivone": {}, "edson": dict(vel=.95), "claudia": dict(vel=.92), "camila": dict(vel=.95), "leandro": {},
 "valdir": dict(vel=.88),
 "lourdes": dict(vel=.72, levanta=1.0, tonteia=1.4),
 "marcio": dict(vel=.8, levanta=1.7),
 "tais": dict(vel=1.4, levanta=.3),
 "renato": dict(vel=.72, manca=1),
 "osvaldo": dict(vel=.76, manca=.5, levanta=1.2),
 "neide": dict(vel=.62, tonteia=1.6, folego=2.6),
 "fabio": dict(vel=.78, levanta=1.0),
}
POR_VERSAO = {
 "marlene": dict(triciclico=dict(tonteia=.9), sem_tratamento=dict(vel=.92), isrs_boa=dict(vel=1.05)),
 "rosa": dict(recaiu=dict(vel=.85)),
 "valdir": dict(sedado=dict(vel=.72, levanta=1.2), cpap=dict(vel=1)),
 "lourdes": dict(depois_do_hospital=dict(vel=.65), triciclico=dict(vel=.65, tonteia=1.8), confusa=dict(vel=.55, bambeia=True), isrs_cedo=dict(tonteia=0),
                 isrs_boa=dict(vel=.85, levanta=.6, tonteia=0), isrs_parcial=dict(vel=.66), remedios_revistos=dict(tonteia=0)),
 "marcio": dict(serotoninergica=dict(vel=1.1, levanta=.6, treme=True), corrigiu=dict(vel=1, levanta=.5), sem_fluoxetina=dict(vel=.95, levanta=.7), depois_da_emergencia=dict(vel=.85, levanta=1.2)),
 "tais": dict(agiu=dict(vel=.85, levanta=.6), piorou=dict(vel=1.45)),
 "renato": dict(cedo=dict(vel=.85, manca=.5), bem=dict(vel=1.1, manca=0)),
 "osvaldo": dict(rim=dict(vel=.6, tonteia=1.6), depois_do_hospital=dict(vel=.72)),
 "neide": dict(internou=dict(vel=.88, tonteia=0, folego=0), desmaiou=dict(vel=.72, tonteia=.8, folego=4.5), cuidada=dict(vel=1, tonteia=0, folego=0)),
 "fabio": dict(sangrou=dict(vel=.6, tonteia=1.6), desidratado=dict(vel=.7, tonteia=2.2), recuperando=dict(vel=.95, levanta=.6), alta=dict(vel=.85)),
 "leandro": dict(crise=dict(vel=.74, folego=2.6)),
}
def por(c):
    c["andar"] = PASSOS[c["id"]]
    nomes = {v["nome"] for v in c["retorno"]["versoes"]}
    assert set(POR_VERSAO.get(c["id"], {})) <= nomes, (c["id"], nomes)
    for v in c["retorno"]["versoes"]:
        if v["nome"] in POR_VERSAO.get(c["id"], {}): v["andar"] = POR_VERSAO[c["id"]][v["nome"]]
