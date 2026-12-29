# O que há no pulmão e na barriga de cada pessoa. O raciocínio e as fontes estão em docs/casos/torax-e-abdome.md; os números, só para a síntese, em torax_e_abdome.json.
# Só está escrito o que foge do normal: ponto ausente é normal, volta sem o bloco repete a chegada, e lista vazia quer dizer que normalizou.
import json,os,re
import bracos, pernas, pescoco, boca, marcha, reflexos, maos, trajes, receitas
TUDO=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"torax_e_abdome.json"),encoding="utf-8"))
PONTOS=TUDO["pontos_torax"]; DADOS={**TUDO["no_jogo"],**TUDO["lote_13"],**TUDO["lote_14"],**{q:TUDO["outros_lotes"][q] for q in ("zilda","otavio")}}
COSTAS=[p for p in PONTOS if "costas" in p]; BASES=COSTAS[4:]; PEITO=[p for p in PONTOS if p!="pescoco"]; DIREITO=[p for p in PEITO if p.endswith("direito")]
def em(pontos,**k): return [dict(ponto=p,**k) for p in pontos]
def estalos(quantos,tipo="estalos_finos",inicio=.6): return [dict(tipo=tipo,fase="inspiracao",inicio=inicio,fim=1,quantidade=quantos)]
def assobio(volume=1,inicio=0): return [dict(tipo="sibilos",fase="expiracao",inicio=inicio,fim=1,altura="aguda",volume=volume)]
DADOS["ivanilda"]=dict(torax=em(BASES,sons=estalos(.8)),abdome=[],voltas=dict(anticoagulada=dict(torax=[]),freada=dict(torax=em(BASES,sons=estalos(.3)))))
ALTO=BASES+COSTAS[2:4]
DADOS["zilda"].update(voltas=dict(feira=dict(torax=[]),um_travesseiro=dict(torax=em(BASES,sons=estalos(.3))),esperando_marco=dict(torax=em(ALTO,sons=estalos(1))),na_janela=dict(torax=em(ALTO,sons=estalos(1.3)))))
DADOS["otavio"].update(voltas=dict(catarro_verde=dict(torax=em(PEITO,murmurio=.25,percussao="hipersonoro",fremito=.7,expiracao=2.2,sons=assobio(1.1)))))
AP="Ausculta pulmonar"
TEXTOS={("fabio","sangrou"):"Na base direita quase não se ouve o ar, a batida é surda e a voz mal chega à mão. No resto, limpo.",
 ("igor",""):"O ar entra pouco nas duas bases, sem ruídos. Ali a batida é meio surda e a voz chega fraca, igual dos dois lados."}
def limpo(l): return [{k:v for k,v in p.items() if k!="sente"} for p in l] # no tórax, quem diz o que há é o ouvido e a mão
# ---------- a barriga. O ponto "geral" vale para ela inteira: forma, cicatrizes, ruídos, líquido solto e tamanho do fígado.
GERAL={("valdir",""):dict(forma="grande",cicatrizes=["hernia"]),("helio",""):dict(forma="grande"),("lourdes",""):dict(forma="distendida",cicatrizes=["cesariana"]),("marlene",""):dict(cicatrizes=["laparoscopia"]),
 ("camila",""):dict(forma="utero"),("camila","pouco_liquido"):dict(forma="utero_menor"),("tereza","operou"):dict(cicatrizes=["laparoscopia"])}
SENTE={("lourdes","mesogastrio"):"Estufada e tensa, sem doer.",("lourdes","flanco_direito"):"Estufada e tensa, sem doer.",("lourdes","flanco_esquerdo"):"Estufada e tensa, sem doer.",("lourdes","hipogastrio"):"Uma bola lisa acima do púbis. Apertar dá vontade de urinar.",
 ("camila","hipogastrio"):"Continua firme até o púbis. Não endurece durante o exame."}
CABECEIRA={"camila":30,"geraldo":30,"nilton":30,"zilda":45} # quem não fica bem deitado reto
def so_da_mao(quem,p): # o texto diz o que a mão sente; a batida é do ouvido, e a respiração que para se vê
    if "sente" not in p: return dict(p)
    frases=[f for f in p["sente"].rstrip(".").split(". ") if not re.search("batida|surd|soa |som |respiração",f)]
    texto=". ".join(frases)+"." if frases else ""
    return {**p,"sente":SENTE.get((quem,p["ponto"]),texto) if texto!=p["sente"] else texto}
def barriga(quem,versao,pontos):
    g=GERAL.get((quem,versao),GERAL.get((quem,""),{})); return ([dict(ponto="geral",**g)] if g else [])+[so_da_mao(quem,p) for p in pontos]
def por(caso):
    bracos.de_pe(caso); pernas.por(caso); pescoco.por(caso); boca.por(caso); marcha.por(caso); reflexos.por(caso); maos.por(caso); trajes.por(caso); receitas.por(caso); quem=caso["id"]; d=DADOS.get(quem,{}); caso["torax"]=limpo(d.get("torax",[])); caso["abdome"]=barriga(quem,"",d.get("abdome",[]))
    if quem in CABECEIRA: caso["cabeceira"]=CABECEIRA[quem]
    for e,normal,secao in ((AP,"Murmúrio presente dos dois lados, sem ruídos a mais.","Ex. Pulmonar"),("Abdome","Plano, indolor, sem massas.","Ex. Abdominal")): # o que se faz com as mãos vale para todo mundo
        caso["exame"].setdefault(e,normal); caso["exame_secoes"].setdefault(e,[secao] if "Ex. Cardio" in caso["exame_secoes"]["Ausculta cardíaca"] else ["Objetivo"])
    if (quem,"") in TEXTOS: caso["exame"][AP]=TEXTOS[quem,""]
    voltas=d.get("voltas",{}); nomes=[v["nome"] for v in caso["retorno"]["versoes"]]; assert set(voltas)<=set(nomes),(quem,set(voltas)-set(nomes))
    for v in caso["retorno"]["versoes"]:
        n=v["nome"]; x=voltas.get(n,{})
        if "torax" in x: v["torax"]=limpo(x["torax"])
        if "abdome" in x or (quem,n) in GERAL: v["abdome"]=barriga(quem,n,x.get("abdome",d.get("abdome",[])))
        if (quem,n) in TEXTOS: v.setdefault("exame",{})[AP]=TEXTOS[quem,n]
def t(nome,torax,procure,porque): return dict(nome=nome,torax=torax,procure=procure,porque=porque)
def b(nome,abdome,procure,porque): return dict(nome=nome,abdome=abdome,procure=procure,porque=porque)
def geral(**k): return [dict(ponto="geral",**k)]
MEIO=["mesogastrio","flanco_direito","flanco_esquerdo"]
TREINO=[("Pulmão",[
  t("Pulmão normal",[],"Um ponto e o mesmo ponto do outro lado, de cima para baixo.","O ar entra macio e quase não se ouve sair. A batida é clara, e a voz treme igual nas duas mãos."),
  t("Estalos finos nas bases",em(BASES,sons=estalos(1)),"Bases, respirando fundo. Depois peça para tossir.","Curtos e agudos, no fim da entrada do ar: vias pequenas que se abrem de uma vez. Não mudam com a tosse. Com batida clara, a água está dentro do pulmão, não em volta."),
  t("Estalos grossos",em(BASES[:1]+COSTAS[2:3],sons=estalos(1,"estalos_grossos",.15)),"Compare antes e depois da tosse.","Mais longos, mais graves e mais cedo na entrada do ar. É secreção em via maior: a tosse a tira do lugar."),
  t("Assobio dos dois lados",em(PEITO,murmurio=.7,expiracao=2,sons=assobio()),"A saída do ar, até o fim.","Brônquios apertados vibram quando o ar sai, e a saída fica longa. Asma, DPOC e reação alérgica soam igual: a história separa."),
  t("Assobio só no sopro forte",em(PEITO,expiracao=1.6,sons=assobio(.3,.6),manobras=dict(soprar_com_forca=2.2)),"Peça para soprar com força.","Obstrução leve aparece quando se força a saída. Quem troca de ponto antes do fim não ouve."),
  t("Ruído ao puxar o ar",[dict(ponto="pescoco",sons=[dict(tipo="estridor",fase="inspiracao",altura="aguda",volume=1.5)])]+em(PEITO,murmurio=.6,sons=[dict(tipo="estridor",fase="inspiracao",altura="aguda",volume=.35)]),"Pescoço e peito: onde é mais alto?","Se o ruído é ao puxar e mais alto no pescoço, o aperto está em cima, na laringe ou na traqueia. É urgência.")]),
 ("Pulmão e batida",[
  t("Pulmão endurecido",em(BASES[:1],murmurio=.9,respiracao="bronquica",percussao="macico",fremito=1.5,sussurro="claro",sons=estalos(.6,"estalos_grossos",.3)),"Base direita: ouça, bata e sinta a voz.","Alvéolo cheio conduz melhor que ar. O som chega soprado, como no pescoço, a batida é surda e a voz fica mais forte."),
  t("Líquido em volta do pulmão",em(BASES[1:],murmurio=0,percussao="macico",fremito=0)+em(["lado_esquerdo"],murmurio=.4,percussao="submacico",fremito=.5)+em(["meio_costas_esquerdo"],murmurio=.9,voz="egofonia"),"Base esquerda: ouça, bata e sinta a voz.","O líquido afasta o pulmão da parede. Não se ouve o ar, a batida é surda e a voz some na mão. É a voz que separa do pulmão endurecido."),
  t("Ar em volta do pulmão",em(DIREITO,murmurio=.15,percussao="hipersonoro",fremito=.1),"Compare os dois lados.","O ar solto também abafa o som e a voz, mas a batida fica oca. De um lado só e de repente, é urgência."),
  t("Pulmão inflado demais",em(PEITO,murmurio=.4,percussao="hipersonoro",fremito=.7,expiracao=2,sons=assobio(.4)),"Bata dos dois lados e ouça a saída do ar.","Dos dois lados e há anos: enfisema. A batida oca aparece em poucos, mas, quando existe, pesa bastante.")]),
 ("Barriga",[
  b("Barriga normal",[],"Olhe, ouça, bata e só então aperte.","Oca quase toda, surda no fígado, macia. O intestino ronca quando quer: silêncio de poucos segundos não diz nada."),
  b("Barriga cheia de gás",geral(forma="distendida")+em(MEIO,percussao="timpanico_alto",sente="Estufada e tensa, sem doer."),"Bata no meio e nos lados. Vire de lado e bata de novo.","Oca demais em toda parte, e não muda quando a pessoa vira. É ar preso no intestino. Se parou de sair gás e há vômito, pode ser obstrução."),
  b("Líquido solto",geral(forma="ascite",liquido=.6)+em(["mesogastrio"],sente="Tensa e lisa."),"Bata do umbigo para os lados, marque onde muda, vire de lado e espere.","O líquido vai para baixo e o intestino com ar boia. Por isso os lados são surdos, o meio é oco, e tudo muda de lugar quando a pessoa vira."),
  b("Fígado grande",em(["hipocondrio_direito"],figado_abaixo_cm=5,sente="Uma borda lisa vem ao encontro dos dedos quando ela puxa o ar."),"Bata descendo pela direita e risque onde fica surdo e onde volta a ser oco. Aperte pedindo para respirar fundo.","A batida mede de cima a baixo. Borda que se sente não é, sozinha, fígado grande: ele pode só estar empurrado para baixo."),
  b("Baço grande",em(["traube"],percussao="macico"),"Últimas costelas da esquerda: ali deveria soar oco.","O espaço de Traube guarda o ar do estômago. Surdo, sugere baço grande, ou almoço recente. A mão só alcança o baço quando ele cresceu bastante."),
  b("Bexiga cheia demais",geral(forma="bexiga")+em(["hipogastrio"],percussao="macico",dor=2,defesa=False,massa=True,sente="Uma bola lisa e tensa. Apertar dá vontade de urinar."),"Desça batendo do umbigo até o púbis.","Uma bola surda que nasce atrás do púbis. Quem está assim costuma dizer que vai toda hora ao banheiro, porque só pinga."),
  b("A respiração que para",em(["hipocondrio_direito"],dor=3,defesa=False,interrompe_a_inspiracao=True,sente="Dói forte."),"Mão embaixo da costela direita, e peça para respirar fundo.","Ao puxar o ar, a vesícula inflamada desce até a mão, e a pessoa para no meio. É o sinal de Murphy."),
  b("Barriga que endurece",em(["fossa_iliaca_direita"],dor=3,defesa=True,dor_ao_percutir=True,sente="A barriga endurece sozinha debaixo da mão.")+em(["fossa_iliaca_esquerda"],dor=1,defesa=False,sente="Apertar aqui dói do outro lado."),"Comece longe da dor. Bata de leve antes de apertar.","O forro da barriga inflamou, e o músculo se fecha sem a pessoa querer. Isso é defesa, e pede hospital hoje."),
  b("Dor no rim",em(["lombar_direito"],dor=2,sente="Dá um pulo e leva a mão às costas."),"Punho nas costas, dos dois lados, de leve.","A batida sacode o rim inflamado. Com febre, sugere infecção do rim; com dor em onda, pedra. Um músculo dolorido também pode doer."),
  b("Roncos agudos",geral(forma="distendida",ruidos="agudos")+em(MEIO,percussao="timpanico_alto",dor=1,defesa=False,sente="Tensa. Dói um pouco."),"Ouça sem pressa, antes de mexer.","Fino, metálico e em salvas: o intestino empurra contra algo fechado. O ouvido erra muito aqui, e quem levanta a suspeita é a história.")])]
