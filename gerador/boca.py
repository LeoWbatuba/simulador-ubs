# O que há na boca, na garganta e no nariz de cada pessoa. Raciocínio e fontes em docs/casos/garganta-e-nariz.md; quem lê é scripts/garganta.gd.
# Os pares são (direita, esquerda) da pessoa. "lingua" é quanto ela tampa o fundo com a boca aberta, sem abaixador, de 1 a 4. A volta sem bloco repete a chegada.
GAR="Garganta"; NAR="Garganta e nariz"; BOC="Boca e pescoço"; TODOS=(GAR,NAR,BOC)
NORMAL="Rosada, sem placas. Úvula no meio."
PLACAS=dict(cor=2,amigdalas=[3,3],placas=[1,1]); QUASE=dict(cor=1,amigdalas=[2,2])
DADOS={
 "caio":dict(boca=PLACAS,voltas=dict(parou_cedo=dict(cor=2,amigdalas=[2,3],placas=[0,1]),dose_unica={},outro_antibiotico={},dez_dias=QUASE,sem_tratamento=QUASE)),
 "rita":dict(boca=PLACAS,voltas=dict(copia={},depois_da_reacao={},sem_tratamento=QUASE)),
 "julia":dict(boca=dict(cor=1,amigdalas=[4,4],placas=[1,1]),voltas=dict(handebol=dict(cor=2),arrastando=dict(cor=2))),
 "priscila":dict(boca=dict(cor=2),voltas=dict(foi_o_antibiotico={},ainda_rouca=dict(cor=1),passou={})),
 "diego":dict(boca=dict(cor=2,ulceras=2),voltas=dict(detectavel={},negativo={},sarou={},esperando=dict(cor=1,ulceras=1))),
 "wesley":dict(boca=dict(cor=2,amigdalas=[3,2],placas=[1,0],abaulado="direita",uvula=12,abre=2,lingua=1),voltas=dict(sufocando=dict(cor=2,amigdalas=[3,2],abaulado="direita",uvula=14,abre=3,lingua=1),drenado=dict(corte="direita"),bem={})),
 "sueli":dict(boca=dict(nariz="palido")),
 "marlene":dict(boca=dict(lingua=1,fita=34)),
 "lourdes":dict(boca=dict(lingua=1,seca=True,fita=33)),
 "valdir":dict(boca=dict(lingua=4,fita=44)),
 "joel":dict(boca=dict(lingua=4,fita=45)),
 "roberto":dict(boca=dict(lingua=3,fita=43)),
 "sandra":dict(boca=dict(nariz="palido"),voltas=dict(rosto_de_volta={},aos_poucos=dict(nariz="palido"))),
}
def por(caso):
    d=DADOS.get(caso["id"],{}); caso["boca"]=d.get("boca",{}); ex=caso["exame"]
    if not any(e in ex for e in TODOS): ex[GAR]=NORMAL
    for e in TODOS: caso["exame_secoes"].setdefault(e,["Inspeção"] if "Ex. Cardio" in caso["exame_secoes"]["Ausculta cardíaca"] else ["Objetivo"])
    voltas=d.get("voltas",{}); nomes=[v["nome"] for v in caso["retorno"]["versoes"]]; assert set(voltas)<=set(nomes),(caso["id"],set(voltas)-set(nomes))
    for v in caso["retorno"]["versoes"]:
        if v["nome"] in voltas: v["boca"]=voltas[v["nome"]]
def t(nome,boca,procure,porque): return dict(nome=nome,boca=boca,procure=procure,porque=porque)
TREINO=[("Garganta e nariz",[
  t("Garganta normal",{},"Primeiro só a luz. Depois peça \"aaah\". Por último, o abaixador.","Rosada e úmida, com as amígdalas atrás dos arcos e a úvula no meio. Muita gente abre a garganta inteira só com o \"aaah\", e o abaixador nem é preciso."),
  t("Vermelha, sem placas",dict(cor=2),"Olhe a parede de trás e as amígdalas. Há placa?","Garganta vermelha sem placas é, quase sempre, de vírus. Tosse, coriza e rouquidão reforçam. Antibiótico não encurta."),
  t("Placas dos dois lados",dict(cor=2,amigdalas=[3,3],placas=[1,1]),"Conte os lados com placa e veja onde está a úvula.","Placa aumenta a chance de estreptococo, mas não separa bactéria de vírus: a mononucleose faz a mesma imagem. Some a febre, os caroços na frente e a falta de tosse."),
  t("Pontos no céu da boca",dict(cor=2,amigdalas=[3,3],placas=[1,1],pontos=True),"Antes do fundo, passe a luz no céu da boca.","Pontinhos de sangue no palato aparecem na mononucleose e também no estreptococo. No estudo que os contou, aumentaram em cinco vezes a chance de mononucleose."),
  t("Um lado empurra o outro",dict(cor=2,amigdalas=[2,3],placas=[0,1],abaulado="esquerda",uvula=-12,abre=2,lingua=1),"Quanto ela abre a boca? Para que lado foi a úvula?","O inchaço ao lado da amígdala empurra a úvula para o lado sadio. Com dor de um lado, voz abafada e boca que mal abre, sugere abscesso. Vai ao hospital para drenar: antibiótico sozinho pode não bastar."),
  t("Feridas na bochecha",dict(cor=2,ulceras=2),"O fundo não explica tudo. Afaste as bochechas.","Úlceras rasas com febre e garganta vermelha abrem uma lista: herpes, aftas, reação a remédio, sífilis e a infecção recente por HIV. O teste cabe na mesma consulta."),
  t("A língua tampa o fundo",dict(lingua=4),"Só a luz, sem \"aaah\" e sem abaixador. O que dá para ver?","Quando só aparece o céu da boca, a passagem do ar é estreita. É o grau 4 de Mallampati, e cada grau a mais aumenta a chance de apneia do sono."),
  t("Nariz pálido e inchado",dict(nariz="palido"),"Olhe o nariz dos dois lados, com a luz.","A mucosa pálida e inchada, com secreção clara, sugere rinite alérgica. Quem respira mal pelo nariz abre a boca, pigarreia e tosse.")])]
