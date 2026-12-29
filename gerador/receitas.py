# A receita escrita: em que apresentação cada remédio vem, e que dose, intervalo e prazo o jogo aceita para adulto. Sai em dados/receitas.json.
# O raciocínio e as fontes estão em docs/casos/receita-escrita.md. A comparação está em scripts/receita.gd.
# Um uso aceita uma faixa, e não um número. Só se escreve o limite que protege alguém ou que uma fonte dá.
import json
MANHA="manhã"; ALM="almoço"; NOITE="noite"; UNICA="única"; H4,H6,H8,H12="4h","6h","8h","12h"
def uso(nome,modo,modelo,**k): return dict(nome=nome,modo=modo,modelo=modelo,**k) # modo: todo_dia, sintoma (só quando precisa), tanto (os dois valem) ou unica
def m(n,*quando,dias=0,se=False,max=0,comida="",ap=0): return dict(ap=ap,n=n,quando=list(quando),se=se,max=max,dias=dias,comida=comida)
def r(forma,ap,bula,*usos,via="pela boca",tarja="",un="mg",passo=1,**k): return dict(forma=forma,ap=[list(x) for x in ap],bula=bula,usos=list(usos),via=via,tarja=tarja,un=un,passo=passo,**k)
COMP=["comprimido","comprimidos"]; CAPS=["cápsula","cápsulas"]; JATO=["jato","jatos"]; ML=["mL","mL"]; GOTA=["gota","gotas"]
def diario(modelo,dia,**k): return uso("contínuo","todo_dia",modelo,dia=list(dia),**k)
def dor(modelo,dose,dia,**k): return uso("dor","tanto",modelo,dose=dose,dia=[0,dia],**k)
def curso(nome,modelo,dia,dias,**k): return uso(nome,"todo_dia",modelo,dia=list(dia),dias=list(dias),**k)
def unica(nome,modelo,dia,**k): return uso(nome,"unica",modelo,dia=list(dia),**k)
R={
 # ---------- humor e sono
 "Fluoxetina":r(CAPS,[("20 mg",20)],"20 mg uma vez por dia. Máximo de 80 mg por dia. Pode tirar o sono.",diario(m(1,MANHA,dias=30),(20,80),hora=MANHA),tarja="controle"),
 "Sertralina":r(COMP,[("50 mg",50)],"50 mg uma vez por dia. Máximo de 200 mg por dia.",diario(m(1,MANHA,dias=30),(50,200)),tarja="controle"),
 "Amitriptilina":r(COMP,[("25 mg",25),("75 mg",75)],"25 a 150 mg por dia, de preferência ao deitar. No idoso, 10 a 50 mg.",diario(m(1,NOITE,dias=30),(25,150),hora=NOITE),tarja="controle"),
 "Nortriptilina":r(CAPS,[("25 mg",25),("50 mg",50)],"25 a 150 mg por dia, à noite. No idoso, doses menores.",diario(m(1,NOITE,dias=30),(25,150),hora=NOITE),tarja="controle"),
 "Clomipramina":r(COMP,[("25 mg",25),("10 mg",10)],"Começar com 25 mg por dia, depois de comer. Máximo de 200 mg por dia.",diario(m(1,NOITE,dias=30,comida="com"),(10,200)),tarja="controle"),
 "Carbonato de lítio":r(COMP,[("300 mg",300)],"300 mg de duas a três vezes por dia, depois de comer. Máximo de 1.800 mg. Precisa de litemia.",diario(m(1,MANHA,NOITE,dias=30,comida="com"),(300,1800)),tarja="controle"),
 "Clonazepam":r(GOTA,[("2,5 mg/mL",.1)],"Cada gota tem 0,1 mg. À noite, na menor dose e pelo menor tempo.",uso("sono","tanto",m(5,NOITE,se=True,max=5,dias=30),dose=2,dia=[0,2],dias=[1,60]),tarja="azul"),
 "Diazepam":r(COMP,[("5 mg",5),("10 mg",10)],"5 a 10 mg por dose. Máximo de 30 mg por dia, pelo menor tempo.",uso("sono","tanto",m(1,NOITE,dias=7),dose=10,dia=[0,30],dias=[1,60]),tarja="azul"),
 "Zolpidem":r(COMP,[("10 mg",10)],"Um comprimido, já na cama. No idoso, metade. Por até 4 semanas.",uso("sono","tanto",m(1,NOITE,dias=7),dose=10,dia=[0,10],dias=[1,28],hora=NOITE),tarja="azul"),
 # ---------- dor e febre
 "Paracetamol":r(COMP,[("500 mg",500)],"500 a 1.000 mg por vez, até de 6 em 6 horas. Máximo de 4 g por dia, somando tudo o que tiver paracetamol.",dor(m(1,H6,se=True,max=4,dias=5),1000,4000)),
 "Dipirona":r(COMP,[("500 mg",500)],"500 a 1.000 mg por vez, até de 6 em 6 horas. Máximo de 4 g por dia.",dor(m(1,H6,se=True,max=4,dias=5),1000,4000)),
 "Ibuprofeno":r(COMP,[("600 mg",600),("300 mg",300),("200 mg",200)],"200 a 600 mg por vez, até de 8 em 8 horas, com comida. Poucos dias.",dor(m(1,H8,dias=3,comida="com",ap=1),600,2400,dias=[1,7],prazo=True)),
 "Diclofenaco":r(COMP,[("50 mg",50)],"50 mg por vez, até de 8 em 8 horas, com comida. Poucos dias.",dor(m(1,H8,dias=3,comida="com"),50,150,dias=[1,7],prazo=True)),
 "Naproxeno":r(COMP,[("500 mg",500),("250 mg",250)],"250 a 500 mg de 12 em 12 horas, com comida. Poucos dias.",dor(m(1,H12,dias=3,comida="com"),500,1000,dias=[1,7],prazo=True)),
 "Ácido acetilsalicílico":r(COMP,[("100 mg",100),("500 mg",500)],"Para proteger o coração, 100 mg por dia, depois do almoço. No infarto, 160 a 325 mg mastigados, na hora.",
  uso("proteção","todo_dia",m(1,ALM,dias=30,comida="com"),dia=[75,200]),unica("infarto",m(2,UNICA),(160,325)),dor(m(1,H6,se=True,max=4,dias=3,comida="com",ap=1),1000,4000,nome_="dor")),
 "Tramadol":r(CAPS,[("50 mg",50)],"50 a 100 mg por vez, até de 6 em 6 horas. Máximo de 400 mg por dia. Dá sono e prende o intestino.",dor(m(1,H8,se=True,max=3,dias=5),100,400),tarja="controle"),
 "Prednisona":r(COMP,[("20 mg",20),("5 mg",5)],"Até 60 mg por dia, de manhã, com comida. Poucos dias: uso longo se retira aos poucos.",curso("curto",m(2,MANHA,dias=5,comida="com"),(5,60),(1,14),hora=MANHA)),
 # ---------- antibióticos e antifúngicos
 "Amoxicilina":r(CAPS,[("500 mg",500)],"500 mg de 8 em 8 horas. Garganta: 10 dias. Pneumonia: 5 a 7. H. pylori: 1 g de 12 em 12 horas, por 14 dias.",
  curso("garganta",m(1,H8,dias=10),(1000,3000),(10,10)),curso("pulmão",m(1,H8,dias=7),(1500,3000),(5,10)),curso("pylori",m(2,H12,dias=14),(2000,3000),(14,14)),curso("urina",m(1,H8,dias=7),(1500,3000),(5,7)),unica("dentista",m(4,UNICA),(2000,2000)),tarja="antibiótico"),
 "Amoxicilina-clavulanato":r(COMP,[("500 + 125 mg",500)],"Um comprimido de 8 em 8 horas, por 5 a 10 dias.",curso("infecção",m(1,H8,dias=7,comida="com"),(1500,3000),(5,10)),tarja="antibiótico"),
 "Penicilina benzatina":r(["frasco","frascos"],[("1.200.000 UI",1.2)],"Uma injeção de 1.200.000 UI no músculo, em dose única. Sífilis recente: 2.400.000 UI, metade em cada nádega.",unica("injeção",m(1,UNICA),(1.2,2.4)),unica("sífilis",m(2,UNICA),(2.4,2.4)),via="no músculo",tarja="antibiótico",un="mi"),
 "Cefalexina":r(CAPS,[("500 mg",500)],"500 mg de 6 em 6 horas, por 7 dias. Na pele infectada, 500 mg a 1 g por vez.",curso("urina",m(1,H6,dias=7),(2000,4000),(7,10)),curso("pele",m(2,H6,dias=7),(2000,4000),(5,10)),tarja="antibiótico"),
 "Ceftriaxona":r(["frasco","frascos"],[("500 mg",500),("1 g",1000)],"500 mg a 1 g no músculo, aplicada na UBS.",unica("injeção",m(1,UNICA),(500,1000)),unica("rim",m(1,UNICA,ap=1),(1000,1000)),via="no músculo",tarja="antibiótico"),
 "Azitromicina":r(COMP,[("500 mg",500)],"500 mg uma vez por dia, por 3 a 5 dias. Na uretrite, 1 g em dose única.",curso("garganta",m(1,MANHA,dias=5),(500,500),(5,5)),curso("pulmão",m(1,MANHA,dias=5),(500,500),(3,5)),unica("uretrite",m(2,UNICA),(1000,1000)),tarja="antibiótico"),
 "Claritromicina":r(COMP,[("500 mg",500),("250 mg",250)],"500 mg de 12 em 12 horas. H. pylori: 14 dias.",curso("infecção",m(1,H12,dias=10),(500,1000),(5,10)),curso("pylori",m(1,H12,dias=14),(1000,1000),(14,14)),tarja="antibiótico"),
 "Clindamicina":r(CAPS,[("300 mg",300),("150 mg",150)],"300 mg de 8 em 8 horas, por 10 dias, com bastante água.",curso("garganta",m(1,H8,dias=10),(900,1800),(10,10)),tarja="antibiótico"),
 "Doxiciclina":r(COMP,[("100 mg",100)],"100 mg de 12 em 12 horas, com água, sem deitar logo. Uretrite: 7 dias. Epididimite: 10.",curso("uretrite",m(1,H12,dias=7),(200,200),(7,7)),curso("epididimite",m(1,H12,dias=10),(200,200),(10,14)),tarja="antibiótico"),
 "Ciprofloxacino":r(COMP,[("500 mg",500),("250 mg",250)],"Rim: 500 mg de 12 em 12 horas, por 7 dias. Longe do leite.",curso("rim",m(1,H12,dias=7),(1000,1500),(5,10)),tarja="antibiótico"),
 "Nitrofurantoína":r(CAPS,[("100 mg",100)],"100 mg de 6 em 6 horas, por 5 dias, com comida.",curso("bexiga",m(1,H6,dias=5,comida="com"),(400,400),(5,7)),tarja="antibiótico"),
 "Fosfomicina":r(["envelope","envelopes"],[("3 g",3000)],"Um envelope de 3 g em dose única, dissolvido em água, ao deitar.",unica("bexiga",m(1,UNICA),(3000,3000)),tarja="antibiótico"),
 "Sulfametoxazol com trimetoprima":r(COMP,[("400 + 80 mg",400)],"Dois comprimidos de 12 em 12 horas. Bexiga: 3 dias.",curso("bexiga",m(2,H12,dias=3),(1600,1600),(3,5)),tarja="antibiótico"),
 "Miconazol vaginal":r(["aplicador cheio","aplicadores cheios"],[("creme a 2%",1)],"Um aplicador cheio, dentro da vagina, ao deitar, por 7 noites.",curso("candidíase",m(1,NOITE,dias=7),(1,1),(7,14),hora=NOITE),via="dentro da vagina",un="ap"),
 "Fluconazol":r(CAPS,[("150 mg",150)],"150 mg em dose única.",unica("candidíase",m(1,UNICA),(150,150))),
 "Aciclovir":r(COMP,[("200 mg",200),("400 mg",400)],"Herpes-zóster: 800 mg cinco vezes por dia, de 4 em 4 horas, pulando a da madrugada, por 7 dias. Beber água. Rende mais nos primeiros dias.",curso("herpes-zóster",m(4,H4,dias=7),(4000,4800),(7,7))),
 # ---------- pressão e coração
 "Hidroclorotiazida":r(COMP,[("25 mg",25),("12,5 mg",12.5)],"12,5 a 50 mg uma vez por dia, de manhã.",diario(m(1,MANHA,dias=30),(12.5,50),hora=MANHA)),
 "Furosemida":r(COMP,[("40 mg",40)],"Começar com 40 mg por dia, de manhã: a urina vem nas horas seguintes.",diario(m(1,MANHA,dias=30),(40,160),hora=MANHA)),
 "Anlodipino":r(COMP,[("5 mg",5),("10 mg",10)],"5 mg uma vez por dia. Máximo de 10 mg.",diario(m(1,MANHA,dias=30),(5,10))),
 "Losartana":r(COMP,[("50 mg",50)],"50 mg uma vez por dia. Máximo de 100 mg.",diario(m(1,MANHA,dias=30),(50,100))),
 "Enalapril":r(COMP,[("10 mg",10),("5 mg",5),("20 mg",20)],"5 a 40 mg por dia, de uma ou duas vezes.",diario(m(1,H12,dias=30),(5,40))),
 "Atenolol":r(COMP,[("50 mg",50),("100 mg",100)],"50 a 100 mg uma vez por dia. Não parar de repente.",diario(m(1,MANHA,dias=30),(50,200))),
 "Metoprolol":r(COMP,[("25 mg",25),("50 mg",50),("100 mg",100)],"25 a 200 mg uma vez por dia. Não parar de repente. Na insuficiência cardíaca, começar baixo.",diario(m(1,MANHA,dias=30),(25,200))),
 "Varfarina":r(COMP,[("5 mg",5),("1 mg",1)],"Começar com 5 mg por dia, sempre na mesma hora. O INR diz o resto.",diario(m(1,NOITE,dias=30),(2,10))),
 "Isossorbida sublingual":r(COMP,[("5 mg",5)],"Um debaixo da língua na dor, sentado. Pode repetir. Se não passar, SAMU.",uso("crise","sintoma",m(1,se=True,max=3,dias=30),dose=10,dia=[0,30]),via="debaixo da língua"),
 "Espironolactona":r(COMP,[("25 mg",25),("100 mg",100)],"25 a 100 mg uma vez por dia. Potássio e creatinina depois de começar.",diario(m(1,MANHA,dias=30),(25,100))),
 "Cloreto de potássio":r(COMP,[("600 mg",600)],"Um a dois comprimidos, de duas a três vezes por dia, com comida. Dosar de novo em poucos dias.",diario(m(1,H8,dias=7,comida="com"),(600,3600))),
 # ---------- diabetes e colesterol
 "Metformina":r(COMP,[("500 mg",500),("850 mg",850)],"Começar com 500 mg, junto da refeição. Máximo de 2 g por dia.",diario(m(1,ALM,NOITE,dias=30,comida="com"),(500,2000))),
 "Sinvastatina":r(COMP,[("20 mg",20),("40 mg",40),("10 mg",10)],"20 a 40 mg uma vez por dia, à noite.",diario(m(1,NOITE,dias=30),(20,40),hora=NOITE)),
 # ---------- alergia, pulmão e vermes
 "Loratadina":r(COMP,[("10 mg",10)],"10 mg uma vez por dia.",uso("alergia","tanto",m(1,MANHA,dias=7),dose=10,dia=[0,10])),
 "Antigripal":r(COMP,[("da farmácia",1)],"Mistura de vários remédios. Leia o que vem na caixa: pode ter paracetamol e descongestionante.",uso("resfriado","tanto",m(1,H8,se=True,max=3,dias=3),dose=1,dia=[0,4],dias=[1,5],prazo=True),un="un"),
 "Salbutamol":r(JATO,[("100 mcg",100)],"2 a 4 jatos se faltar ar, até de 4 em 4 horas. Precisar todo dia é sinal de piora.",uso("falta de ar","sintoma",m(2,H6,se=True,max=8,dias=30),dose=400,dia=[0,2400],dose_min=200),via="para inalar",un="mcg"),
 "Beclometasona":r(JATO,[("200 mcg",200),("50 mcg",50)],"200 a 1.000 mcg por dia, de 12 em 12 horas, com ou sem sintoma. Enxaguar a boca.",diario(m(1,H12,dias=30),(200,1000)),via="para inalar",un="mcg"),
 "Budesonida com formoterol":r(["inalação","inalações"],[("200 + 6 mcg",200)],"Uma inalação se tiver sintoma, ou de 12 em 12 horas. Máximo de 12 por dia. Enxaguar a boca.",uso("asma","tanto",m(1,se=True,max=12,dias=30),dose=400,dia=[0,2400]),via="para inalar",un="mcg"),
 "Budesonida nasal":r(["jato em cada narina","jatos em cada narina"],[("50 mcg",50),("32 mcg",32)],"1 a 2 jatos em cada narina, uma ou duas vezes por dia, todo dia. Demora dias para agir.",diario(m(1,H12,dias=30),(32,200)),via="no nariz",un="mcg"),
 "Dexclorfeniramina com betametasona":r(COMP,[("2 + 0,25 mg",1)],"Tem corticoide dentro. Poucos dias. Dá sono.",uso("alergia","tanto",m(1,H8,dias=3),dose=2,dia=[0,6],dias=[1,7],prazo=True),un="un"),
 "Xarope de guaco":r(ML,[("117,5 mg/mL",1)],"5 mL até três vezes por dia. Pouca evidência de que encurte a tosse.",uso("tosse","tanto",m(5,H8,dias=7),dose=15,dia=[0,30],dias=[1,14]),un="mL",passo=5),
 "Albendazol":r(COMP,[("400 mg",400)],"400 mg em dose única, mastigado.",unica("vermes",m(1,UNICA),(400,400))),
 # ---------- barriga e bexiga
 "Omeprazol":r(CAPS,[("20 mg",20),("10 mg",10)],"20 mg em jejum, 30 minutos antes do café, por 4 a 8 semanas. No H. pylori, de 12 em 12 horas, por 14 dias.",curso("estômago",m(1,MANHA,dias=60,comida="jejum"),(20,40),(28,60),hora=MANHA,jejum=True),curso("pylori",m(1,H12,dias=14,comida="jejum"),(40,40),(14,14))),
 "Escopolamina":r(COMP,[("10 mg",10)],"10 a 20 mg na cólica, até três vezes no dia. Só nos dias de crise.",uso("cólica","sintoma",m(1,H8,se=True,max=3,dias=30),dose=20,dia=[0,100])),
 "Lactulose":r(ML,[("667 mg/mL",1)],"15 a 30 mL por dia, todo dia. Leva um a dois dias para agir.",diario(m(15,MANHA,dias=30),(10,60)),un="mL",passo=5),
 "Loperamida":r(CAPS,[("2 mg",2)],"Uma depois de cada evacuação líquida. Não usar com febre ou sangue.",uso("diarreia","sintoma",m(1,H6,se=True,max=4,dias=3),dose=4,dia=[0,16],dias=[1,3],prazo=True)),
 "Doxazosina":r(COMP,[("2 mg",2),("4 mg",4)],"Começar com 1 a 2 mg por dia. A primeira dose é a que mais derruba a pressão: melhor ao deitar. Pode chegar a 8 mg.",diario(m(1,NOITE,dias=30),(1,8))),
 "Sais para reidratação oral":r(["envelope em 1 litro de água","envelopes, cada um em 1 litro de água"],[("pó",1)],"Um envelope em 1 litro de água filtrada, em goles, ao longo do dia. Preparar de novo a cada dia.",uso("diarreia","tanto",m(1,H12,dias=3),dose=2,dia=[0,6]),un="un"),
 # ---------- movimento e tontura
 "Levodopa com benserazida":r(COMP,[("100 + 25 mg",100),("200 + 50 mg",200)],"Começar com meio a um comprimido de 100 + 25 mg, de duas a três vezes por dia, longe das refeições.",diario(m(1,H8,dias=30,comida="jejum"),(100,800))),
 "Biperideno":r(COMP,[("2 mg",2)],"2 mg de uma a três vezes por dia, com comida. No idoso, dá confusão.",diario(m(1,MANHA,dias=30,comida="com"),(1,16))),
 "Haloperidol":r(COMP,[("1 mg",1),("5 mg",5)],"1 a 15 mg por dia. A menor dose que controla.",diario(m(1,NOITE,dias=30),(1,15)),tarja="controle"),
 "Metoclopramida":r(COMP,[("10 mg",10)],"10 mg até de 8 em 8 horas. No máximo 5 dias.",uso("enjoo","tanto",m(1,H8,se=True,max=3,dias=3),dose=10,dia=[0,30],dias=[1,5],prazo=True)),
 "Flunarizina":r(CAPS,[("10 mg",10)],"5 a 10 mg à noite, por no máximo dois meses.",curso("tontura",m(1,NOITE,dias=30),(5,10),(7,60),hora=NOITE)),
 # ---------- outros
 "Levotiroxina":r(COMP,[("50 mcg",50),("25 mcg",25),("100 mcg",100)],"Uma vez por dia, em jejum, 30 minutos antes do café. A dose sai do TSH.",diario(m(1,MANHA,dias=30,comida="jejum"),(25,200),jejum=True),un="mcg"),
 "Sulfato ferroso":r(COMP,[("40 mg de ferro",40)],"Um a cinco comprimidos por dia, uma hora antes ou duas depois de comer. Longe do café e do leite.",diario(m(3,MANHA,dias=30,comida="jejum"),(40,200),jejum=True)),
 "Ácido fólico":r(COMP,[("5 mg",5)],"0,4 a 5 mg uma vez por dia.",diario(m(1,MANHA,dias=30),(.4,5))),
 "Tiamina":r(COMP,[("300 mg",300)],"300 mg uma vez por dia.",diario(m(1,MANHA,dias=30),(100,600))),
 "Polivitamínico":r(COMP,[("da farmácia",1)],"Um por dia. Não trata cansaço sem falta de vitamina.",diario(m(1,ALM,dias=30),(1,1)),un="un"),
 "Pílula combinada":r(COMP,[("0,03 + 0,15 mg",1)],"Um por dia, na mesma hora, por 21 dias. Pausa de 7.",diario(m(1,NOITE,dias=30),(1,1)),un="un"),
 "Adrenalina":r(["ampola","ampolas"],[("1 mg/mL",1)],"0,5 mL no músculo da coxa, já.",unica("anafilaxia",m(1,UNICA),(0,1)),via="no músculo"),
}
for x in R.values():
    for u in x["usos"]:
        if "nome_" in u: u.pop("nome_"); u["nome"]="dor"
# Que uso vale em cada pessoa, quando o remédio serve para mais de uma coisa ou quando nela o limite é outro. "volta:versão" vale só naquele retorno.
# grave: o que, nesta pessoa, deixa de ser detalhe.
POR={
 "caio":{"Amoxicilina":"garganta"},"rita":{"Azitromicina":"garganta","Clindamicina":"garganta"},"celio":{"Amoxicilina":"pulmão","Azitromicina":"pulmão","Claritromicina":"infecção"},
 "debora":{"Amoxicilina":"urina","Cefalexina":"urina"},"fatima":{"Cefalexina":"pele"},"simone":{"Ceftriaxona":"rim"},"rafael":{"Azitromicina":"uretrite","Doxiciclina":"uretrite","Ceftriaxona":"injeção"},"rafael:agora_incha":{"Doxiciclina":"epididimite"},
 "lucia":{"Omeprazol":"estômago"},"lucia:positivo":{"Amoxicilina":"pylori","Claritromicina":"pylori","Omeprazol":"pylori"},"helio":{"Omeprazol":"estômago"},"jorge":{"Omeprazol":"estômago"},"neide":{"Omeprazol":"estômago"},
 "nilton":{"Ácido acetilsalicílico":"infarto"},"gilberto":{"Ácido acetilsalicílico":"proteção"},"gilberto:vendo_televisao":{"Ácido acetilsalicílico":"infarto"},"armando":{"Ácido acetilsalicílico":"proteção"},"regina":{"Amoxicilina":"dentista"},"firmino:aliviado":{"Doxazosina":"contínuo"},
}
LIMITE={"leandro":{"Paracetamol":dict(dose=500)},"firmino":{"Doxazosina":dict(dose=2)}} # asma que piora com aspirina: um comprimido por vez. Doxazosina: quem nunca tomou começa por baixo
GRAVE={"geraldo":{"Furosemida":["hora"]},"zilda":{"Furosemida":["hora"]},"sergio":{"Fluoxetina":["hora"]},"elza":{"Sulfato ferroso":["comida"]},"helio":{"Omeprazol":["hora","comida"]}}
def por(caso):
    i=caso["id"]
    def monta(p): return {**p,**{k:dict(uso=p.get(k,""),**v) for k,v in LIMITE.get(i,{}).items()}}
    caso["receita"]=monta(POR.get(i,{})); caso["receita_grave"]=GRAVE.get(i,{})
    for v in caso["retorno"]["versoes"]:
        if i+":"+v["nome"] in POR: v["receita"]=POR[i+":"+v["nome"]]
    for d in [caso["receita"]]+[v.get("receita",{}) for v in caso["retorno"]["versoes"]]:
        for k,u in d.items():
            nome=u if isinstance(u,str) else u["uso"]; assert nome=="" or nome in [x["nome"] for x in R[k]["usos"]],(i,k,nome)
def escrever(D,remedios):
    nomes=[x for g in remedios.values() for x in g]; assert set(nomes)==set(R),(set(nomes)^set(R))
    json.dump(R,open(D+"receitas.json","w",encoding="utf-8",newline="\n"),ensure_ascii=False,indent=1)
