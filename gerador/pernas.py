# O que há nas pernas de cada pessoa, do joelho ao pé. Raciocínio e fontes em docs/casos/pernas-e-pescoco.md; quem lê é scripts/pernas.gd.
# Só está escrito o que foge do normal. "inchaco" diz até onde sobe: 1 tornozelo, 2 meio da perna, 3 joelho, 4 coxa. "marca" é a que o dedo deixa, de 0 a 3. A volta sem bloco repete a chegada.
PER="Pernas"; PANT="Medida das panturrilhas"; PUL="Pulsos dos pés"
def cm(n,marca=0,medida=0,**k): return dict(inchaco=n,marca=marca,**(dict(medida=medida) if medida else {}),**k)
def duas(*a,**k): return dict(direita=cm(*a,**k),esquerda=cm(*a,**k))
def so(direita=None,esquerda=None): return dict(direita=direita or {},esquerda=esquerda or {})
NADA=so()
ERI=dict(cor="vermelha",quente=2,borda=True,rachadura=True)
VASO=dict(varizes=True,cor="escura")
DADOS={
 "sonia":dict(pernas=duas(1,2,36),voltas=dict(ajustou=so(dict(medida=36),dict(medida=36)),so_suspendeu=so(dict(medida=36),dict(medida=36)),reduziu=duas(1,1,36))),
 "geraldo":dict(pernas=duas(3,3,41),voltas=dict(compensado=duas(1,1,37),do_hospital=duas(1,1,38),melhor=duas(1,1,38),rim=duas(2,2,39),pior=duas(4,3,43))),
 "vera":dict(pernas=so(cm(1,1,37,**VASO),cm(1,1,38,**VASO)),voltas=dict(leve=so(dict(medida=37,**VASO),dict(medida=37,**VASO)))),
 "luana":dict(pernas=so(dict(medida=36),cm(3,2,40,dor=2,quente=1)),voltas=dict(anticoagulada=so(dict(medida=36),cm(1,1,37)),pulmao=so(dict(medida=36),cm(3,2,41,dor=2,quente=1)),recuperou=so(dict(medida=36),cm(1,1,37)))),
 "igor":dict(pernas=duas(4,3,39),voltas=dict(na_nefro=duas(1,1,37),trombose=so(cm(4,3,42,dor=2),cm(1,1,38)))),
 "fatima":dict(pernas=so(dict(medida=38),cm(2,1,40,dor=1,**ERI)),voltas=dict(sarou=so(dict(medida=38),dict(medida=38,descama=True)),do_hospital=so(dict(medida=38),dict(medida=39,cor="rosada",descama=True,rachadura=True)),
   recuou=so(dict(medida=38),dict(medida=39,cor="rosada",quente=1,rachadura=True)),avancou=so(dict(medida=38),cm(3,1,42,dor=2,bolhas=True,**ERI)))),
 "patricia":dict(pernas=so(cm(2,1,39,dor=1,quente=1),dict(medida=36)),voltas=dict(a_ladeira_inteira=so(dict(medida=36),dict(medida=36)),alarme_no_celular=so(dict(medida=37),dict(medida=36)),mal_acordava=so(dict(medida=37),dict(medida=36)),ambulancia=so(dict(medida=37),dict(medida=36)))),
 "ivanilda":dict(pernas=duas(1,1),voltas=dict(anticoagulada=NADA)),
 "aldo":dict(pernas=duas(1,1),voltas=dict(puncionado=NADA)),
 "armando":dict(pernas=so(dict(pe=0,tornozelo=0,fria=True)),voltas=dict()),
 "olavo":dict(voltas=dict(pressao_subiu=duas(1,1))),
 "osvaldo":dict(pernas=duas(1,1),texto="Marca leve do dedo nos dois tornozelos.",voltas=dict(rim=(duas(3,2),"Inchaço dos dois lados, até o joelho. O dedo deixa marca."),recuperou=(NADA,"Sem inchaço."),depois_do_hospital=(NADA,"Sem inchaço."),suspendeu=(NADA,"Sem inchaço."))),
 "renato":dict(pernas=so(cm(1,torcao=True)),texto="Tornozelo direito inchado e roxo por fora. O resto, igual dos dois lados.",voltas=dict(rigido=(NADA,"Sem inchaço, iguais dos dois lados."),bem=(NADA,"Sem inchaço, iguais dos dois lados."),cedo=(so(cm(1,torcao=True)),"Tornozelo direito um pouco inchado por fora."))),
 "nair":dict(pernas=so(dict(joelho="Estala ao dobrar, sem dor."))),
}
def por(caso):
    d=DADOS.get(caso["id"],{}); caso["pernas"]=d.get("pernas",{}); caso["exame"].setdefault(PER,d.get("texto","Sem inchaço, iguais dos dois lados."))
    for e in (PER,PANT,PUL): caso["exame_secoes"][e]=["Inspeção","Ex. Cardio"] if "Ex. Cardio" in caso["exame_secoes"]["Ausculta cardíaca"] else ["Objetivo"]
    voltas=d.get("voltas",{}); nomes=[v["nome"] for v in caso["retorno"]["versoes"]]; assert set(voltas)<=set(nomes),(caso["id"],set(voltas)-set(nomes))
    for v in caso["retorno"]["versoes"]:
        x=voltas.get(v["nome"])
        if x is None: continue
        if isinstance(x,tuple): v.setdefault("exame",{})[PER]=x[1]; x=x[0]
        v["pernas"]=x
    for texto,pernas in [(caso["exame"].get(PANT),caso["pernas"])]+[(v.get("exame",{}).get(PANT),v.get("pernas",caso["pernas"])) for v in caso["retorno"]["versoes"]]: # o número do texto é o da perna desenhada
        for lado in ("direita","esquerda") if texto else ():
            n=pernas.get(lado,{}).get("medida"); assert n is None or "%d cm"%n in texto,(caso["id"],texto,pernas)
def t(nome,pernas,procure,porque,fc=74): return dict(nome=nome,pernas=pernas,fc=fc,procure=procure,porque=porque)
TREINO=[("Pernas e pulsos",[
  t("Pernas normais",NADA,"Compare sempre uma com a outra: olho, dedo, fita, calor e pulso.","Diferença de até 1 cm entre as panturrilhas é comum. O dedo apertado por uns segundos não deixa marca."),
  t("Inchaço dos dois lados",duas(3,3,41),"Aperte a canela por uns segundos e solte. Suba até onde a marca some.","Dos dois lados, a causa costuma estar longe da perna: coração, rim, fígado ou remédio. A altura em que a marca some serve para comparar na volta."),
  t("Uma perna só",so(dict(medida=36),cm(3,2,40,dor=2,quente=1)),"Passe a fita nas duas, na mesma altura. Depois aperte atrás.","Quatro centímetros de diferença, inchaço e dor de um lado só pedem pensar em trombose. Perna nenhuma confirma nem afasta: é o escore de Wells, e depois o dímero-D ou o Doppler."),
  t("Vermelha com borda",so(dict(medida=38),cm(2,1,40,dor=1,**ERI)),"Encoste o dorso da mão nas duas. Abra os dedos do pé.","Vermelha, quente e com borda nítida sugere erisipela. A rachadura entre os dedos é a porta por onde a bactéria entrou, e tratá-la evita a próxima."),
  t("Veias e pele escura",so(cm(1,1,37,**VASO),cm(1,1,38,**VASO)),"Olhe por trás, com a pessoa em pé. Sinta os pulsos dos dois pés.","Em pé, a veia doente enche e aparece. O sangue parado mancha a pele acima do tornozelo. Antes de apertar com meia, confirme que chega sangue: sinta os pulsos."),
  t("Pulso que não se acha",so(dict(pe=0,tornozelo=.35,fria=True),dict(pe=1,tornozelo=1)),"Dois dedos na parte de cima do pé e atrás do osso de dentro. Espere algumas batidas em cada lugar.","Quase todo mundo tem os quatro. Faltar o de cima do pé acontece em cerca de 2 em cada 100 pessoas sadias; faltar o de trás do tornozelo é raríssimo. Aqui os dois estão ruins do mesmo lado: é artéria.")])]
