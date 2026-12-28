# O que há no pulmão e na barriga de cada pessoa. O raciocínio e as fontes estão em docs/casos/torax-e-abdome.md; os números, só para a síntese, em torax_e_abdome.json.
# Só está escrito o que foge do normal: ponto ausente é normal, volta sem o bloco repete a chegada, e lista vazia quer dizer que normalizou.
import json,os
TUDO=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"torax_e_abdome.json"),encoding="utf-8"))
PONTOS=TUDO["pontos_torax"]; DADOS={**TUDO["no_jogo"],**TUDO["lote_13"]}
COSTAS=[p for p in PONTOS if "costas" in p]; BASES=COSTAS[4:]; PEITO=[p for p in PONTOS if p!="pescoco"]; DIREITO=[p for p in PEITO if p.endswith("direito")]
def em(pontos,**k): return [dict(ponto=p,**k) for p in pontos]
def estalos(quantos,tipo="estalos_finos",inicio=.6): return [dict(tipo=tipo,fase="inspiracao",inicio=inicio,fim=1,quantidade=quantos)]
def assobio(volume=1,inicio=0): return [dict(tipo="sibilos",fase="expiracao",inicio=inicio,fim=1,altura="aguda",volume=volume)]
DADOS["ivanilda"]=dict(torax=em(BASES,sons=estalos(.8)),abdome=[],voltas=dict(anticoagulada=dict(torax=[]),freada=dict(torax=em(BASES,sons=estalos(.3)))))
AP="Ausculta pulmonar"
TEXTOS={("fabio","sangrou"):"Na base direita quase não se ouve o ar, a batida é surda e a voz mal chega à mão. No resto, limpo.",
 ("igor",""):"O ar entra pouco nas duas bases, sem ruídos. Ali a batida é meio surda e a voz chega fraca, igual dos dois lados."}
def limpo(l): return [{k:v for k,v in p.items() if k!="sente"} for p in l] # no tórax, quem diz o que há é o ouvido e a mão
def por(caso):
    d=DADOS.get(caso["id"],{}); caso["torax"]=limpo(d.get("torax",[])); caso["abdome"]=d.get("abdome",[])
    if (caso["id"],"") in TEXTOS: caso["exame"][AP]=TEXTOS[caso["id"],""]
    voltas=d.get("voltas",{}); nomes=[v["nome"] for v in caso["retorno"]["versoes"]]; assert set(voltas)<=set(nomes),(caso["id"],set(voltas)-set(nomes))
    for v in caso["retorno"]["versoes"]:
        x=voltas.get(v["nome"],{})
        if "torax" in x: v["torax"]=limpo(x["torax"])
        if "abdome" in x: v["abdome"]=x["abdome"]
        if (caso["id"],v["nome"]) in TEXTOS: v.setdefault("exame",{})[AP]=TEXTOS[caso["id"],v["nome"]]
def t(nome,torax,procure,porque): return dict(nome=nome,torax=torax,procure=procure,porque=porque)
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
  t("Pulmão inflado demais",em(PEITO,murmurio=.4,percussao="hipersonoro",fremito=.7,expiracao=2,sons=assobio(.4)),"Bata dos dois lados e ouça a saída do ar.","Dos dois lados e há anos: enfisema. A batida oca aparece em poucos, mas, quando existe, pesa bastante.")])]
