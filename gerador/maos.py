# O tremor das mãos de cada pessoa. Raciocínio e fontes em docs/casos/maos.md; quem lê é scripts/maos.gd.
# Só está escrito o que foge do normal. "estendidas": 0 nada, 1 fino que só a folha mostra, 2 fino que se vê, 3 grosso. "colo": 1 só treme quando a pessoa conta de trás para a frente, 2 treme sempre.
# "alvo", ao tocar o dedo de quem examina: nao, igual (do começo ao fim) ou piora (perto do alvo). "umidas": as palmas molhadas. A volta sem bloco repete a chegada.
MAOS="Mãos"
def duas(estendidas=0,umidas=False,**k): return dict(direita=dict(estendidas=estendidas,**k),esquerda=dict(estendidas=estendidas,**k),**(dict(umidas=True) if umidas else {}))
def lados(direita=None,esquerda=None,**k): return dict(direita=direita or {},esquerda=esquerda or {},**k)
SUOR=dict(umidas=True)
DADOS={
 # o clonazepam: quem cortou de uma vez, quem ficou sem e quem bebe de manhã
 "marilene":dict(voltas=dict(tres_noites=duas(2))),"dirce":dict(voltas=dict(quatro_noites=duas(2))),"ademir":dict(voltas=dict(caixa_no_pe=duas(2),a_serra=duas(2))),
 "rogerio":dict(maos=duas(2),voltas=dict(a_formiga={},na_terceira=duas(1))),
 "nelson":dict(maos=duas(3,True),voltas=dict(terminou={},a_linha_na_agulha={},mordeu_a_lingua={},cadeira={},ainda_treme=duas(2,True),mao_parada={})),
 # quem já existia
 "aldo":dict(maos=duas(1),voltas=dict(puncionado={},rim={},confuso={})),
 "neide":dict(maos=SUOR,voltas=dict(internou={},desmaiou={},cuidada={})),"nilton":dict(maos=SUOR,voltas=dict(stent={},fraco={},ladeira={})),
 "celio":dict(maos=SUOR,voltas=dict(hospital={},sem_febre={},internou={})),"sandra":dict(voltas=dict(parou_de_uma_vez=SUOR)),
 "benedito":dict(maos=lados(dict(colo=2)),voltas=dict(abotoou=lados(dict(colo=1)),neurologia=lados(dict(colo=1)))),
 "everaldo":dict(maos=duas(2),voltas=dict(sem_dormir=duas(1),reduziu_por_aqui=duas(1),voltou_a_tocar={},boca_de_farinha={},parou_por_vergonha={})),
 "marcio":dict(voltas=dict(serotoninergica=duas(3,True),corrigiu={},sem_fluoxetina={})),"murilo":dict(voltas=dict(sete_horas=duas(2))),
 "simone":dict(maos=duas(2),voltas=dict(com_fome={},oito_dias={},dois_dias_no_soro={},a_irma_levou={},sem_febre={},a_aposta={},a_bexiga_sarou={},com_frio=duas(3))),
 "bete":dict(voltas=dict(tremendo=duas(2))),
}
COMO=["sem tremor","tremor fino","tremor fino","tremor grosso"]
def de(r,l): return {**dict(estendidas=0,colo=0,alvo="nao"),**r.get(l,{})}
def onde(a,b): return "dos dois lados" if a and b else "à direita" if a else "à esquerda"
def texto(r): # o mesmo que Maos.em_texto escreve para quem descreve certo; o teste confere
    a,b=de(r,"direita"),de(r,"esquerda"); x,y=COMO[a["estendidas"]],COMO[b["estendidas"]]
    t=["Estendidas, "+(x+("" if x=="sem tremor" else " dos dois lados") if x==y else f"{x if x!='sem tremor' else y} {onde(x!='sem tremor',y!='sem tremor')}" if "sem tremor" in (x,y) else f"{x} à direita e {y.split()[1]} à esquerda")]
    if a["colo"] or b["colo"]: t.append("Paradas no colo, tremem "+onde(a["colo"],b["colo"]))
    for q,f in (("igual","Ao tocar o meu dedo, treme do começo ao fim "),("piora","Ao tocar o meu dedo, treme mais perto dele ")):
        if q in (a["alvo"],b["alvo"]): t.append(f+onde(a["alvo"]==q,b["alvo"]==q))
    if r.get("umidas"): t.append("Palmas molhadas")
    return ". ".join(t)+"."
def por(caso):
    d=DADOS.get(caso["id"],{}); caso["maos"]=d.get("maos",{}); caso["exame"][MAOS]=texto(caso["maos"])
    caso["exame_secoes"][MAOS]=["Ex. Neurológico"] if "Ex. Cardio" in caso["exame_secoes"]["Ausculta cardíaca"] else ["Objetivo"]
    voltas=d.get("voltas",{}); nomes=[v["nome"] for v in caso["retorno"]["versoes"]]; assert set(voltas)<=set(nomes),(caso["id"],set(voltas)-set(nomes))
    for v in caso["retorno"]["versoes"]:
        if v["nome"] in voltas: v["maos"]=voltas[v["nome"]]; v.setdefault("exame",{})[MAOS]=texto(v["maos"])
def t(nome,maos,procure,porque): return dict(nome=nome,maos=maos,procure=procure,porque=porque)
TREINO=[("Mãos",[
  t("Mãos firmes",{},"Olhe de perto. Depois ponha a folha.","Todo mundo treme um pouco, e a folha quase não mostra. Guarde este tanto: é com ele que você compara."),
  t("Só a folha mostra",duas(1),"A olho nu, nada. E com a folha em cima?","A folha aumenta o que o dedo faz. O tremor fino é o de todo mundo, em volume mais alto: ansiedade, café, bombinha, tireoide acelerada, a manhã sem bebida, dias sem o remédio de dormir."),
  t("Fino, com as palmas molhadas",duas(2,True),"Olhe, ponha a folha e pegue nas mãos.","Rápido, miúdo, dos dois lados e com suor: a adrenalina está alta. Quem diz por quê é a história, e as perguntas são tireoide, bombinha, bebida e remédio que acabou."),
  t("Parada, uma mão treme",lados(dict(colo=2)),"Mãos no colo. Depois peça para estender.","Treme parada e melhora quando a mão trabalha: é o tremor de repouso. Lento e de um lado só, faz pensar em doença de Parkinson."),
  t("Só quando a cabeça se ocupa",lados(None,dict(colo=1)),"Mãos no colo. Peça para contar de 100 para trás.","Contar distrai, e o tremor de repouso aparece. Quem só olha dez segundos escreve que não havia."),
  t("Treme ao usar",duas(3,alvo="igual"),"Compare: no colo, estendidas e tocando o seu dedo.","Parado no colo e presente no uso, dos dois lados, do começo ao fim do caminho: é o desenho do tremor essencial."),
  t("Piora perto do alvo",lados(dict(alvo="piora")),"Mude o seu dedo de lugar e olhe o fim do caminho.","A mão vai bem e se perde na chegada: é o tremor de intenção, do cerebelo. De um lado só, a lesão costuma estar no mesmo lado do cerebelo.")])]
