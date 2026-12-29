# O que há no pescoço de cada pessoa: até onde sobe a coluna de sangue nas veias, a traqueia e os caroços. Raciocínio e fontes em docs/casos/pernas-e-pescoco.md; quem lê é scripts/pescoco.gd.
# "veias" é a altura em cm, na vertical, acima do ângulo de Louis; até 3 é normal. O pulso vem do coração (gerador/coracao.py). A volta sem bloco repete a chegada.
VEIA="Veias do pescoço"; PULSO="Pulso do pescoço"; TRAQ="Traqueia e pescoço"; NODOS="Pescoço e axilas"; PESC="Pescoço"; TODOS=(VEIA,PULSO,TRAQ,NODOS,PESC)
NORMAL="Veias que não aparecem com o tronco a 45 graus. Traqueia no meio, sem caroços."
def no(cm,dor,*onde): return [dict(onde=o,cm=cm,dor=dor) for o in onde]
FRENTE=("frente_direita","frente_esquerda"); TRAS=("tras_direita","tras_esquerda")
DADOS={
 "geraldo":dict(pescoco=dict(veias=9,refluxo=True),voltas=dict(compensado={},do_hospital=dict(veias=3),melhor=dict(veias=3))),
 "ivanilda":dict(pescoco=dict(veias=3),voltas=dict(anticoagulada={})),
 "zilda":dict(pescoco=dict(veias=6,refluxo=True),voltas=dict(feira={},um_travesseiro=dict(veias=3),esperando_marco=dict(veias=8,refluxo=True),na_janela=dict(veias=10,refluxo=True))),
 "caio":dict(pescoco=dict(nodulos=no(2,2,*FRENTE)),voltas=dict(dose_unica={},outro_antibiotico={},dez_dias=dict(nodulos=no(1,0,*FRENTE)),sem_tratamento=dict(nodulos=no(1,0,*FRENTE)))),
 "rita":dict(pescoco=dict(nodulos=no(2,2,*FRENTE)),voltas=dict(copia={},depois_da_reacao={},sem_tratamento=dict(nodulos=no(1,0,*FRENTE)))),
 "julia":dict(pescoco=dict(nodulos=no(1.5,1,*TRAS),axilas=True)),
 "diego":dict(pescoco=dict(nodulos=no(1.5,1,*FRENTE,*TRAS),axilas=True)),
 "wesley":dict(pescoco=dict(nodulos=no(2.5,2,"frente_direita")),voltas=dict(drenado=dict(nodulos=no(1,0,"frente_direita")),bem={})),
}
def por(caso):
    d=DADOS.get(caso["id"],{}); caso["pescoco"]=d.get("pescoco",{}); ex=caso["exame"]
    if not any(e in ex for e in TODOS): ex[PESC]=NORMAL
    for e in TODOS: caso["exame_secoes"][e]=["Inspeção","Ex. Cardio"] if "Ex. Cardio" in caso["exame_secoes"]["Ausculta cardíaca"] else ["Objetivo"]
    voltas=d.get("voltas",{}); nomes=[v["nome"] for v in caso["retorno"]["versoes"]]; assert set(voltas)<=set(nomes),(caso["id"],set(voltas)-set(nomes))
    for v in caso["retorno"]["versoes"]:
        if v["nome"] in voltas: v["pescoco"]=voltas[v["nome"]]
def t(nome,pescoco,procure,porque,fc=74,coracao=None): return dict(nome=nome,pescoco=pescoco,fc=fc,coracao=dict(achados=[],**(coracao or {})),procure=procure,porque=porque)
TREINO=[("Pescoço",[
  t("Pescoço normal",{},"Comece com a cabeceira reta e vá subindo. Onde a veia some?","Deitada, a veia de todo mundo enche. A 45 graus, a coluna de sangue fica escondida atrás da clavícula. Ela mostra a pressão no átrio direito, como um termômetro."),
  t("Veias cheias a 45 graus",dict(veias=9,refluxo=True),"Ponha a luz de lado, ache onde a coluna acaba e meça com a régua. Depois aperte a barriga.","Mais de 3 cm acima do ângulo de Louis é pressão alta no lado direito do coração, em qualquer inclinação. Se a coluna sobe com a mão na barriga e não volta, o coração não dá conta do sangue a mais."),
  t("Veia até a metade",dict(veias=5),"Meça a 45 graus. Depois a 30 e a 60. A altura mudou?","A altura em centímetros é a mesma em toda inclinação; o que muda é o pedaço de pescoço que ela alcança. Por isso se mede na vertical, a partir do ângulo de Louis. Cinco centímetros passam do limite, que é 3."),
  t("Pulso fraco e lento",{},"Dois dedos, de um lado só, junto da cartilagem.","O pulso sobe devagar e chega fraco quando a saída do coração está apertada. Junto com um sopro rude no foco aórtico, sugere estenose aórtica.",70,dict(pulso="fraco e lento para subir")),
  t("Traqueia desviada",dict(traqueia=9),"De frente, um dedo na fossa acima do esterno. Sobra o mesmo espaço dos dois lados?","Algo empurra ou puxa. Ar ou líquido em grande volume empurram para o lado sadio; pulmão murcho puxa para o lado doente. Com falta de ar, é urgência."),
  t("Caroços atrás do pescoço",dict(nodulos=no(1.5,1,*TRAS),axilas=True),"Dedos em círculo, na frente e atrás do músculo, embaixo da mandíbula e acima da clavícula. Depois as axilas.","Atrás do pescoço e em mais de uma região, com dor de garganta e cansaço, lembra mononucleose e a infecção recente por HIV. Na faringite por estreptococo, costumam ser os da frente."),
  t("Caroço acima da clavícula",dict(nodulos=[dict(onde="clavicula_esquerda",cm=2.5,dor=0,rola=False)]),"Não pule a fossa acima da clavícula.","Caroço ali, duro e sem dor, é sinal de alerta em qualquer idade: pode vir do abdome ou do tórax. Pede investigação rápida, não antibiótico.")])]
