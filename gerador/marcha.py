# Como cada pessoa anda. O jeito fica no campo "andar" do caso; aqui estão o exame "Marcha" de todos e o treino. Raciocínio e fontes em docs/casos/marcha.md; quem lê é scripts/marcha.gd.
# Os pares são (direita, esquerda) da pessoa. passo, bracos, cotovelo, tronco, joelhos, pende, base, oscila, ceifa, caido e raspa mudam o desenho (ferramentas/corpos.py). O resto é o que a pessoa faz no caminho (scripts/pessoa.gd).
import json
MARCHA="Marcha"
def j(**k): return k
def t(id,nome,andar,procure,porque): return dict(id=id,nome=nome,andar=andar,procure=procure,porque=porque)
TREINO=[
 t("normal","Marcha normal",j(),"Comece pelo que é normal: o calcanhar toca primeiro, e cada braço vai com a perna do outro lado.",
   "O calcanhar toca o chão, o corpo passa por cima do pé e a ponta empurra. Os braços balançam soltos, um de cada lado, e a virada sai em um ou dois passos. É contra isto que você compara todas as outras."),
 t("antalgica","Foge da dor",j(vel=.65,passo=.75,manca=1,pende=2,levanta=1.6),"De frente: em que perna ele se demora menos, e para que lado o tronco cai?",
   "O apoio na perna que dói é o mais curto possível, e a outra passa depressa. Quando a dor vem do quadril, o tronco cai para o lado doente na hora de apoiar: assim o músculo que segura a bacia faz menos força, e a articulação é menos apertada. Dói desde o primeiro passo."),
 t("arterial","Para em pé e segue",j(vel=.95,folego=5.5,longe=1,para="perna",descansa=2.6,muda=j(passo=.7,vel=.7,manca=.5),muda_em="antes_da_pausa"),"Peça duas quadras. Ele começa bem? O que faz para melhorar?",
   "Começa normal. Depois de uma distância que é sempre a mesma, a panturrilha dói, ele encurta o passo, para em pé, e em minutos segue. O músculo pede mais sangue do que a artéria estreita entrega; parado, a conta fecha. A marcha não tem desenho próprio: o que se vê é a parada. Confirme com os pulsos do pé e o índice tornozelo-braço."),
 t("neurogenica","Curva-se para seguir",j(vel=.7,passo=.8,tronco=15,levanta=1.2,folego=5.5,longe=1,para="curvada",descansa=3.2),"Peça duas quadras. Parar em pé resolve? Compare os braços com os de quem anda curto e curvado.",
   "Anda com o tronco à frente e os braços soltos. Depois de um tempo as pernas pesam e formigam, e parar em pé não basta: precisa curvar-se ou sentar. O canal da coluna estreito aperta mais os nervos com a coluna esticada e folga com ela curvada. Por isso o carrinho do mercado ajuda e a ladeira abaixo piora."),
 t("parkinson_dois","Passos curtos, braços parados",j(vel=.5,passo=.45,bracos=[.1,.1],cotovelo=[30,30],tronco=12,joelhos=.8,raspa=[.8,.8],hesita=1.2,vira=6,levanta=1.8),"De frente, compare um braço com o outro. Depois conte os passos da virada.",
   "Passo curto, pés que quase raspam, tronco à frente, joelhos e cotovelos um pouco dobrados, e os dois braços quase parados. Demora a dar o primeiro passo e vira em bloco, com muitos passinhos. Igual dos dois lados, pergunte antes de tudo pelos remédios que bloqueiam a dopamina: metoclopramida, flunarizina, cinarizina, haloperidol."),
 t("parkinson_um","Um braço parado",j(vel=.6,passo=.55,bracos=[0,.9],cotovelo=[35,5],tronco=8,joelhos=.5,raspa=[.9,.3],treme_mao=[1,0],hesita=.8,trava=1.1,vira=5,levanta=1.5,muda=j(passo=.34,vel=.72),muda_em="fim"),"De frente: os dois braços balançam igual? Olhe também a mão parada, a passagem pela porta e o fim do caminho.",
   "A mesma postura, mais discreta e de um lado só: um braço balança e o outro não, com a mão tremendo em repouso. Na porta, os pés podem travar por um instante. No fim, os passos encurtam e aceleram, como quem corre atrás do próprio peso. Começar de um lado aponta para a doença de Parkinson, e o diagnóstico é clínico."),
 t("ceifante","A perna faz um arco",j(vel=.5,passo=.6,bracos=[0,.8],cotovelo=[65,5],ceifa=1,base=1,levanta=1.6),"De frente: por onde passa o pé na hora de avançar? E o braço do mesmo lado?",
   "A perna vai esticada, com a ponta do pé para baixo, e para não arrastar ela dá a volta por fora, como uma foice. O braço do mesmo lado fica dobrado, colado ao corpo. É a sequela mais comum do AVC: a lesão solta os músculos que esticam a perna e os que dobram o braço. Se apareceu hoje, é urgência."),
 t("escarvante","O joelho sobe demais",j(vel=.8,passo=.8,caido=1),"De lado: o que toca o chão primeiro, o calcanhar ou a ponta?",
   "Falta força para levantar a ponta do pé. A pessoa ergue o joelho mais do que o normal para a ponta não arrastar, e o pé bate no chão pela frente. De um lado só, pense no nervo fibular, apertado na altura do joelho, e na raiz L5. Dos dois lados, em neuropatia. Peça que ande só nos calcanhares: ela não consegue."),
 t("ataxica","Pés afastados, passos desiguais",j(vel=.7,passo=.75,base=9,oscila=5,varia=.35,bracos=[.7,.7],vira=4,levanta=1),"De frente: quanto espaço há entre os pés? Os passos são iguais?",
   "Base larga, tronco que oscila, passos cada um de um tamanho, pior ao virar. O cerebelo perdeu a medida do movimento. Álcool, remédio para convulsão em dose alta e AVC do cerebelo fazem isso. Quem perdeu a sensibilidade dos pés anda parecido, e piora muito de olhos fechados ou no escuro."),
]
ESQUERDA=("luana","fatima") # quem manca da esquerda; os outros, da direita
SEM="Hoje não é hora de pedir que ande."
def verdade(a): # a mesma leitura de scripts/marcha.gd
    g=a.get; um,outro=("esquerda","direita") if g("doente")=="esquerda" else ("direita","esquerda"); b,c,r=g("bracos",[1,1]),g("cotovelo",[0,0]),g("raspa",[0,0])
    braco=lambda k: "dobrado" if c[k]>60 else "parado" if b[k]<.35 else "balanca"
    v=dict(levantar="tonteia" if g("tonteia",0)>0 else "devagar" if g("levanta",.6)>=1.2 else "facil",passo="desigual" if g("varia") else "curto" if g("passo",1)<.65 else "lento" if g("vel",1)<.78 else "normal",apoio=um if g("manca",0)>=.4 else "igual",
      base="larga" if g("base",0)>=5 else "normal",tronco="frente" if g("tronco",0)>=6 else "lado" if g("pende",0)>=2 else "balanca" if g("oscila") or g("bambeia") else "reto",virada="bloco" if g("vira",0)>=4 else "facil",
      pausa="nao" if not g("folego") else {"perna":"em_pe","curvada":"curvada"}.get(g("para"),"sem_ar"),caminho=[k for k,x in (("hesita",g("hesita",0)>=.5),("trava",g("trava",0)>0),("corre",g("muda") and g("muda_em","fim")=="fim")) if x])
    v["braco_"+um],v["braco_"+outro]=braco(0),braco(1); v["pe_"+um]="arco" if g("ceifa") else "ponta" if g("caido") else "raspa" if r[0]>=.6 else "normal"; v["pe_"+outro]="raspa" if r[1]>=.6 else "normal"; return v
def texto(a): # o que se escreve de quem anda assim; igual a Marcha.em_texto(Marcha.verdade(a))
    v=verdade(a); f=[]; dois=lambda c,x: v[c+"_direita"]==x and v[c+"_esquerda"]==x; L=("direita","esquerda"); mf=dict(direita="direito",esquerda="esquerdo")
    if v["levantar"]!="facil": f.append(dict(devagar="levanta-se devagar",tonteia="sente tontura ao se levantar")[v["levantar"]])
    p=[dict(normal="passo firme",lento="passo lento",curto="passos curtos",desigual="passos desiguais")[v["passo"]]]
    if v["base"]=="larga": p.append("com os pés afastados")
    if v["tronco"]!="reto": p.append(dict(frente="com o tronco inclinado para a frente",lado="com o tronco que cai para o lado ao apoiar",balanca="com o tronco que oscila")[v["tronco"]])
    f.append(", ".join(p))
    if v["apoio"]!="igual": f.append("apoia pouco a perna "+v["apoio"])
    if dois("braco","balanca"): f.append("os braços balançam dos dois lados")
    elif dois("braco","parado"): f.append("os dois braços quase não balançam")
    else: f+=[("o braço %s não balança" if v["braco_"+l]=="parado" else "o braço %s fica dobrado junto ao corpo")%mf[l] for l in L if v["braco_"+l]!="balanca"]
    if dois("pe","raspa"): f.append("os pés raspam o chão")
    else: f+=[dict(raspa="o pé %s raspa o chão"%mf[l],arco="a perna %s faz um arco por fora"%l,ponta="a ponta do pé %s cai, e o joelho sobe"%mf[l])[v["pe_"+l]] for l in L if v["pe_"+l]!="normal"]
    f+=[dict(hesita="custa a dar o primeiro passo",trava="trava ao passar pela porta",corre="no fim, os passos encurtam e aceleram")[c] for c in v["caminho"]]
    f.append("vira em bloco, com muitos passos" if v["virada"]=="bloco" else "vira sem dificuldade")
    if v["pausa"]!="nao": f.append(dict(em_pe="em duas quadras, para em pé, com a mão na perna, e segue",curvada="em duas quadras, para, curva-se e segue",sem_ar="para no caminho, sem ar")[v["pausa"]])
    return ". ".join(x[0].upper()+x[1:] for x in f)+"."
N,F,B="neutro","sorriso","baixo"
# "Como está para andar?" existe para todo mundo. Se só aparecesse em quem anda diferente, entregaria a resposta. Os seis do lote 11 trazem a deles em caminhada.py.
ANDA={"marlene":("Normal. Subo o morro todo dia.",N),"valdir":("Normal. Ando pouco, passo o dia no volante.",N),"lourdes":("Devagar. Levantar é que é um custo.",N),
 "rosa":("Ando, danço, tudo.",F),"ivone":("Normal. Dou aula em pé.",N),"edson":("Normal. Bato perna o dia inteiro.",N),"claudia":("Normal. Cansa, mas vai.",N),"marcio":("Travado. É a coluna.",N),"tais":("Rápido! O povo é que fica para trás.",F),
 "renato":("Mancando. É o tornozelo.",N),"osvaldo":("O joelho manda. Eu obedeço.",N),"neide":("Canso rápido. Paro no meio da ladeira.",N),"fabio":("Ando. O corpo todo dói.",B),"camila":("Com essa barriga, devagar.",N),"leandro":("Normal. Ando pouco, trabalho em casa.",N),
 "priscila":("Normal. É só a garganta.",N),"caio":("Normal. Correndo, quando não está doente.",N),"julia":("Normal. Só canso mais.",N),"wesley":("Ando bem. Falar é que custa.",B),"rita":("Normal. Vim a pé.",N),"diego":("Normal. Carrego bandeja o dia todo.",N),
 "lucia":("Normal. Ando pouco, é escritório.",N),"jorge":("Normal. Ando pouco, é carro o dia todo.",N),"dalva":("Normal, para a idade.",N),"nilton":("Hoje a ladeira me cansou.",N),"helio":("Normal. Fico em pé na cozinha.",N),"tereza":("Normal. Fico em pé no salão.",N),
 "sonia":("Normal. O sapato é que não serve mais.",N),"geraldo":("Devagar. Paro para respirar.",N),"vera":("Ando. De tarde a perna pesa.",N),"luana":("Dói para pisar com a esquerda.",N),"igor":("Normal. O tênis é que apertou.",N),"fatima":("Ando. A esquerda arde quando piso.",N),
 "livia":("Normal. Corro na educação física.",F),"thiago":("Normal. Carrego caixa no mercado.",N),"arlindo":("Devagar. Na subida, paro.",N),"norma":("Ando todo dia, às seis. O cachorro exige.",F),"ivanilda":("Canso. Paro para respirar.",N),"regina":("Normal. De salto, inclusive.",F),
 "breno":("Normal. Passo o dia no carro.",N),"celio":("Fraco. Vim devagar.",N),"janete":("Canso na subida.",N),"ismael":("Normal. Só não subo mais ao sino correndo.",N),"sueli":("Normal. Vou a pé para o trabalho.",N),"davi":("Normal. Entrego de bicicleta.",N),
 "vanessa":("Normal. Ando pouco, estudo muito.",N),"kaua":("Cada passo repuxa aqui.",B),"aldo":("Devagar. A barriga pesa.",N),"firmino":("Ando. De pernas fechadas.",B),"raquel":("Devagar hoje, por causa da dor.",N),"nair":("O joelho reclama. Eu vou.",N),
 "cida":("Ando. São dois ônibus e o resto a pé.",N),"roberto":("Normal. Subi correndo agora mesmo.",N),"iracema":("Devagar quando levanto. Depois vou.",N),"sandra":("Normal. Só fiquei mais pesada.",N),"joel":("Normal. Faço a ronda a pé.",N),"marta":("As pernas bambas. Escada, só com corrimão.",N),
 "zilda":("Devagar. Paro para respirar.",N),"otavio":("No plano, vou. Carrego caixa menor.",N),"elza":("Devagar. O coração dispara.",N),"gilberto":("No plano, normal.",N),"patricia":("Com medo. A cada passo falta o ar.",B),"bete":("Normal. Só não ando.",N),
 "larissa":("Normal. Ultimamente, correndo.",N),"simone":("Normal. Hoje, dobrada para a direita.",B),"debora":("Normal. Só o cheiro do ônibus é que enjoa.",N),"rafael":("Normal. Sentar é que incomoda.",N),"conceicao":("Devagar e sempre. Ela é que corre.",F),"tania":("Normal. Sentar é que é difícil.",N),
 "marilene":("Normal. Subo e desço a escada da papelaria.",N),"dirce":("Com a bengala nova. Ela ainda não me obedece.",N),"ademir":("Normal. Só desço da boleia meio duro.",N),"rogerio":("Normal. Na escada do letreiro, seguro firme.",N),"kelly":("Normal. No aeroporto é que eu travo.",N),"nelson":("As pernas moles.",B),
 "helena":("Normal. No ônibus é que não dá.",N),"sergio":("Arrastando. Escada, só segurando.",N),"odete":("Devagar. A cabeça fica leve.",N),"wagner":("Normal. Subo e desço prédio o dia todo.",N),"murilo":("Rápido. Vim correndo, aliás.",F),"vinicius":("Normal. Dormir é que eu durmo em pé.",N)}
def perguntar(caso):
    if caso["id"] not in ANDA: return
    for l in caso["perguntas"].values(): l[:]=[q for q in l if q["id"]!="andar"] # a Marlene é lida do próprio arquivo
    curta="Consulta" in caso["perguntas"]; r,cara=ANDA[caso["id"]]
    caso["perguntas"]["Consulta" if curta else "Saúde"].append(dict(id="andar",rotulo="Andar",pergunta="Como está para andar?",resposta=r,expressao=cara,secoes=["Subjetivo"] if curta else ["HDA","Neurológico"],outras=[["As pernas no dia a dia","E as pernas, no dia a dia, como vão?"],["Andando na rua","E andando na rua, como tem sido?"]]))
def por(caso):
    perguntar(caso)
    a=caso.setdefault("andar",{})
    if caso["id"] in ESQUERDA: a["doente"]="esquerda"
    caso["exame"][MARCHA]=SEM if "na_cadeira" in caso else texto(a); caso["exame_secoes"][MARCHA]=["Inspeção"] if "Ex. Cardio" in caso["exame_secoes"]["Ausculta cardíaca"] else ["Objetivo"]
    for v in caso["retorno"]["versoes"]:
        t=SEM if "na_cadeira" in v or ("na_cadeira" in caso) else texto({**a,**v.get("andar",{})})
        if t!=caso["exame"][MARCHA]: v.setdefault("exame",{})[MARCHA]=t
def escrever(pasta): json.dump(dict(treino=TREINO),open(pasta+"marcha.json","w",encoding="utf-8",newline="\n"),ensure_ascii=False,indent=1)
if __name__=="__main__": escrever(__import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)),"..","dados",""))
