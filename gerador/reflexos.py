# O que o martelo encontra nas pernas de cada pessoa. Raciocínio e fontes em docs/casos/reflexos.md; quem lê é scripts/reflexos.gd.
# Só está escrito o que foge do normal. De 0 a 4: não responde, fraco (só com o reforço), normal, vivo, exaltado. "bate" é o pé empurrado: 0 parado, 1 bate e para, 2 não para. A volta sem bloco repete a chegada.
REFLEXOS="Reflexos"
def duas(joelho=2,tornozelo=2,lento=False,**k): return dict(direita=dict(joelho=joelho,tornozelo=tornozelo,**k),esquerda=dict(joelho=joelho,tornozelo=tornozelo,**k),**(dict(lento=True) if lento else {}))
def lados(direita=None,esquerda=None): return dict(direita=direita or {},esquerda=esquerda or {})
IDADE=duas(2,1)
DADOS={
 "marcio":dict(voltas=dict(serotoninergica=duas(4,4,bate=2))),
 "judite":dict(reflexos=duas(2,1)),
 "marta":dict(reflexos=duas(1,1),voltas=dict(tem_um_lado={},colheu_primeiro={},coracao_falhando=duas(1,0))),
 "nelson":dict(reflexos=duas(3,3),voltas=dict(terminou={},a_linha_na_agulha={},mordeu_a_lingua={},cadeira={},mao_parada={})),"dirce":dict(reflexos=IDADE,voltas=dict(quatro_noites=duas(3,2))),
 "arlindo":dict(reflexos=IDADE),"odete":dict(reflexos=IDADE),"amelia":dict(reflexos=IDADE),
}
GRAU=["sem resposta","fracos","normais","vivos","exaltados"]; UM=["sem resposta","fraco","normal","vivo","exaltado"]
OS=["ficam parados","batem algumas vezes e param","não param de bater"]; ELES=dict(desce="descem",sobe="sobem",nada="não se mexem"); BATE=["fica parado","bate algumas vezes e para","não para de bater"]; SOLA=dict(desce="desce",sobe="sobe",nada="não se mexe")
def de(r,l): return {**dict(joelho=2,tornozelo=2,bate=0,sola="desce"),**r.get(l,{})}
def texto(r): # o mesmo que Reflexos.em_texto escreve para quem descreve certo; o teste confere
    a,b=de(r,"direita"),de(r,"esquerda"); t=[]
    if len({a["joelho"],a["tornozelo"],b["joelho"],b["tornozelo"]})==1: t.append(f"Joelhos e tornozelos {GRAU[a['joelho']]}, iguais dos dois lados")
    else:
        for o in ("joelho","tornozelo"): t.append(f"{o.capitalize()}s {GRAU[a[o]]}" if a[o]==b[o] else f"{o.capitalize()} direito {UM[a[o]]}, esquerdo {UM[b[o]]}")
    if r.get("lento"): t.append("A perna volta devagar")
    if a["bate"] or b["bate"]: t.append(f"Empurrados, os pés {OS[a['bate']]}" if a["bate"]==b["bate"] else f"Empurrados, o pé direito {BATE[a['bate']]} e o esquerdo {BATE[b['bate']]}")
    if "desce"!=a["sola"] or "desce"!=b["sola"]: t.append("Ao riscar a sola, "+(f"os dedões {ELES[a['sola']]}" if a["sola"]==b["sola"] else f"o dedão direito {SOLA[a['sola']]} e o esquerdo {SOLA[b['sola']]}"))
    return ". ".join(t)+"."
def por(caso):
    d=DADOS.get(caso["id"],{}); caso["reflexos"]=d.get("reflexos",{}); caso["exame"][REFLEXOS]=texto(caso["reflexos"])
    caso["exame_secoes"][REFLEXOS]=["Ex. Neurológico"] if "Ex. Cardio" in caso["exame_secoes"]["Ausculta cardíaca"] else ["Objetivo"]
    voltas=d.get("voltas",{}); nomes=[v["nome"] for v in caso["retorno"]["versoes"]]; assert set(voltas)<=set(nomes),(caso["id"],set(voltas)-set(nomes))
    for v in caso["retorno"]["versoes"]:
        if v["nome"] in voltas: v["reflexos"]=voltas[v["nome"]]; v.setdefault("exame",{})[REFLEXOS]=texto(v["reflexos"])
def t(nome,reflexos,procure,porque): return dict(nome=nome,reflexos=reflexos,procure=procure,porque=porque)
TREINO=[("Reflexos",[
  t("Reflexos normais",{},"Joelho e tornozelo, dos dois lados, no mesmo lugar e com a mesma força.","O golpe estica o tendão, e o músculo responde sozinho. Mais importante que o tamanho da resposta é ela ser igual dos dois lados."),
  t("Só com o reforço",duas(1,1),"Bata uma vez. Depois peça \"puxe as mãos\" e bata de novo.","Puxar uma mão contra a outra distrai e solta o reflexo. Sem esse pedido, muito reflexo fraco vira ausente no papel."),
  t("Vivos e iguais",duas(3,3),"Um toque leve já basta? Empurre os pés e risque as solas.","Vivos e iguais, com o pé que fica parado e o dedão que desce, costumam ser normais em gente jovem, magra ou ansiosa."),
  t("Um lado só, com o dedão que sobe",lados(dict(joelho=4,tornozelo=4,bate=1,sola="sobe")),"Compare os lados. Depois risque as duas solas.","De um lado só, com o dedão que sobe (sinal de Babinski), a lesão está no caminho que desce do cérebro: do outro lado da cabeça, ou do mesmo lado da medula."),
  t("O pé que não para de bater",duas(4,4,bate=2),"Empurre a ponta do pé de uma vez e segure.","É o clônus. Nas duas pernas, com tremor e suor, em quem toma remédio que aumenta a serotonina, é o achado que mais pesa a favor da síndrome serotoninérgica."),
  t("Volta devagar",duas(2,2,lento=True),"Não olhe só a subida. Veja a perna voltar.","A subida é normal, e a volta é lenta: sugere tireoide lenta. É mais fácil de ver no tornozelo."),
  t("Um tornozelo que não responde",lados(None,dict(tornozelo=0)),"Bata nos dois tornozelos, com e sem o reforço.","Um tornozelo que não responde, com o outro normal, sugere a raiz S1 do mesmo lado. Hérnia de disco é a causa mais comum."),
  t("Nada responde",duas(0,0,sola="nada"),"Peça o reforço antes de dizer que não há.","Sem resposta em lugar nenhum, mesmo com o reforço, sugere nervo doente. Com fraqueza que sobe em poucos dias, é urgência: pense em Guillain-Barré e olhe a respiração.")])]
