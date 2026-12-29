# As voltas de quem seguiu o papel ao pé da letra, e o papel estava errado. Cada uma se parece com uma volta que já existe ("como") e muda só o que está aqui.
# O gatilho é a leitura da receita (scripts/receita.gd). Os erros sem volta própria são pegos pela farmácia, e a pessoa conta isso no retorno.
# As fontes e o que foi inventado estão em docs/casos/receita-escrita.md. Roda no fim de curtas.py, sobre os casos já prontos.
import copy, json, os
from molde import *
import receitas
NITRO="Nitrofurantoína"; CEFTRI="Ceftriaxona"; DOXI="Doxiciclina"; DOXA="Doxazosina"; FERRO="Sulfato ferroso"; LACT="Lactulose"; PARA="Paracetamol"; DICLO="Diclofenaco"; TRAMA="Tramadol"
CR="Creatinina"; K_="Potássio"; HEMO="Hemograma"; COLO="Colonoscopia"; HP="Pesquisa de H. pylori"; FIGADO="Enzimas do fígado"; SULFA="Sulfametoxazol com trimetoprima"
NAO=("Não.",N)
LEITURAS={}; PASSOS={}
def le(remedios,*tags): return {r:list(tags) for r in remedios}
def volta(id,como,nome,quando,falas,respostas,papel,avaliacao,desfecho,mostra,passos,antes=None,**k): # antes: a versão que ela passa na frente; como: a versão que empresta o corpo, ou "" para o da chegada; x={} tira o que a outra tinha
    LEITURAS.setdefault(id,[]).append((antes or como,como,dict(v(nome,quando,falas,respostas,desfecho,avaliacao),papel=papel,**k))); PASSOS.setdefault(id,[]).append([nome,mostra,passos])

volta("marlene","isrs_cedo","nos_dias_ruins",dict(leitura=le(ISRS,"se_precisar"),primeira=True),[(B,"Tomei quatro. Nos outros dias, até que dava.")],
 dict(remedio=("Só quando o dia era ruim demais. O resto está na gaveta.",N),efeitos=("Um enjoo, cada vez que tomava.",N),sono=("Três da manhã, igual.",B),humor=("Do mesmo jeito. Pensei que ia ser rápido.",B),trabalho=("Vou, me arrastando.",B),morte=("Ainda passa pela cabeça. Não pensei em fazer nada.",B),energia=("Não. Quem me dera.",N)),
 "Dizia “se precisar”. Eu achei que precisar era no dia ruim.",
 av(["remedio","efeitos","humor","morte","energia"],um("Episódio depressivo"),"O quadro é o mesmo: o tratamento não chegou a começar. Antidepressivo não age no dia ruim. Age porque foi tomado também nos bons, por semanas.",None,
  [it("retorno em até duas semanas","O risco ainda pede acompanhamento de perto.",retorno_max=14),it("perguntar de novo sobre morte","O risco se reavalia a cada consulta.",perguntou=["r_morte"])],
  [it("escrever de novo, para todo dia","Uma vez por dia, com a hora e até quando.",escreveu=ISRS),it("explicar por que é todo dia","Quem entende o motivo não precisa adivinhar o papel.",cuidado=[AV,EXPL])],
  [it("dar o remédio como fracassado","Quatro comprimidos em duas semanas não testam nada.",remedio=TRI)]),
 "igual","Fluoxetina “se precisar”",[[folha(c_({"Fluoxetina":"20 mg"}),Fluoxetina=dict(se=True,quando=[])),14]],antes="parou")

volta("larissa","todo_banheiro","uma_por_dia",dict(leitura=le([NITRO,CEFA,SULFA],"sem_quando")),[(B,"Tomei tudo o que dizia. Continua ardendo.")],
 dict(ardencia=("Alivia umas horas. De noite, volta.",B),tomou=("Um de manhã, com o café. Até o último dia.",N),novo=NAO),
 "Dizia quanto tomar. Não dizia de quantas em quantas horas. Tomei um por dia.",
 av(["ardencia","tomou","novo"],um("Infecção urinária"),"O remédio era o certo. Ele sai na urina em poucas horas, e a bactéria passou o resto do dia sem ele. Não é resistência: é um papel sem intervalo.",None,
  [it("perguntar por febre e dor nas costas","Já são muitos dias. Pode ter subido.",perguntou=["r_novo"])],
  [it("tratar de novo, com o intervalo escrito","De 6 em 6 horas quer dizer quatro por dia, com uma de madrugada. Ou a dose única, que não depende de relógio.",escreveu=[NITRO,CEFA,SULFA,"Fosfomicina"]),it("urocultura, desta vez","Depois de um tratamento que não resolveu, o resultado ajuda a escolher.",exame=["Urocultura"]),it("contar que o erro estava no papel","Ela fez o que estava escrito. Se ninguém disser, vai achar que é culpa dela.",cuidado=[EXPL,COMO])],
  [it("ciprofloxacino, porque o outro falhou","O outro não falhou. Quase não foi tomado.",remedio=["Ciprofloxacino"])]),
 "pior","Nitrofurantoína, sem o intervalo",[[folha(c_({NITRO:"100 mg"},cuidados=[ALERTA]),**{NITRO:dict(quando=[])}),7]],antes="nem_lembrava")

volta("rafael","uma_aguinha","guardou_o_outro",dict(remedio=[CEFTRI],leitura=le([AZI],"pouco"),cuidado=[PARC]),[(N,"Secou quase tudo. Ficou uma aguinha.")],
 dict(ardencia=("Um pouco, ainda.",N),tomou=("A injeção e o comprimido. Sobrou na caixa. Guardei.",N),novo=("Essa aguinha. Clara, de manhã.",N)),
 "Um comprimido, dizia. A caixa veio com mais.",
 av(["ardencia","tomou","novo"],{"Uretrite":dict(vale=1)},"A ceftriaxona tirou o gonococo. A clamídia pede 1 g de azitromicina de uma vez, e ele tomou metade. A dose única só vale inteira.",None,
  [it("tratar a clamídia, com a dose inteira","1 g de azitromicina de uma vez, ou doxiciclina por 7 dias.",escreveu=[AZI,DOXI])],
  [it("avisar as parcerias de novo","O relógio recomeça para todo mundo.",cuidado=[PARC]),it("camisinha, e uma semana sem relação desprotegida","Até a dose inteira fazer efeito.",cuidado=[CAMISINHA]),it("perguntar o que fazer com a sobra","Antibiótico guardado vira o tratamento de outra pessoa.",cuidado=[EXPL,COMO])],
  [it("repetir só a injeção","Já fez a parte dela.",remedio=[CEFTRI],sem_remedio=[AZI,DOXI])]),
 "igual","Azitromicina pela metade",[[folha(c_({CEFTRI:"500 mg",AZI:"500 mg"},cuidados=[PARC,CAMISINHA]),**{AZI:dict(n=1)}),7]],antes="vieram_juntos")

volta("renato","bem","ate_hoje",dict(leitura=le([IBU,DICLO,NAP],"sem_dias"),sem_cuidado=[REPOUSO],passou_min=10),[(B,"O pé sarou. O estômago é que arde agora.")],
 dict(dor=("No pé? Nada. Já esqueci qual era.",F),tomou=("O comprimido. Até hoje.",N),novo=("Um ardor na boca do estômago, depois que tomo.",B),andar=("Pedalando normal.",N)),
 "Não dizia até quando. Fui tomando.",
 av(["dor","tomou","novo"],{"Efeito adverso de remédio":dict(vale=1),"Entorse":dict(vale=.5,nota="Era. Já sarou.")},"A dor acabou em poucos dias, e o remédio continuou, porque o papel não tinha fim. O anti-inflamatório tira a proteção do estômago enquanto é tomado. Aos 29 anos arde. Aos 70, sangra.",None,
  [it("parar o anti-inflamatório","É a causa, e não há mais o que tratar.",sem_remedio=AINE),it("perguntar por fezes pretas e vômito com sangue","É o que separa um ardor de uma urgência.",perguntou=["r_novo"])],
  [it("dizer o que faria voltar antes","Fezes pretas, vômito com sangue, tontura.",cuidado=[ALERTA]),it("explicar o que aconteceu","Na próxima torção ele vai lembrar do comprimido, e não do prazo.",cuidado=[EXPL,SEM_AINE])],
  [it("omeprazol para continuar tomando","Um remédio para o efeito do outro, e o outro já não serve para nada.",remedio=[OME],qualquer=[dict(remedio=AINE)])]),
 "igual","Ibuprofeno sem prazo",[[folha(c_({IBU:"300 mg de 8 em 8 horas"}),**{IBU:dict(dias=0)}),14]])

volta("osvaldo","suspendeu","dez_num_dia",dict(mexeu=DICLO,sem_remedio=AINE,leitura=le([PARA],"sem_teto")),[(N,"Domingo o joelho gritou. Tomei dez do que você passou.")],
 dict(dor=("Foi só no domingo. Hoje está calmo.",N),tomou=("Os da pressão, e o da dor. Dez num dia. Nos outros, dois ou três.",N),novo=("Nada. Nem enjoo.",N),urina=("Normal.",N)),
 "Dizia “se doer”. Doeu, eu tomei. Doeu de novo, tomei de novo.",
 av(["dor","tomou","novo","urina"],{"Artrose":dict(vale=1),"Hipertensão arterial":dict(vale=1),"Efeito adverso de remédio":dict(vale=.7,nota="O do diclofenaco passou. O paracetamol, desta vez, não deixou marca.")},
  "Dez comprimidos de 500 mg são 5 g: passou do máximo de 4 g num dia. Ficou abaixo do que manda ao pronto-socorro, que é 10 g ou 200 mg por quilo em 24 horas, ou 6 g por dia em dois dias seguidos. Foi sorte, e não segurança.",None,
  [it("perguntar quantos, e em quanto tempo","É a conta que decide se é para o hospital. Enjoo, vômito e dor do lado direito também contam.",perguntou=["r_tomou"]),it("escrever o máximo por dia","Intervalo, máximo e motivo. É o que um “se doer” precisa ter.",qualquer=[dict(escreveu=[PARA,"Dipirona"]),dict(sem_remedio=[PARA,"Dipirona"])])],
  [it("contar o que o paracetamol faz em excesso","Ele acha que remédio de farmácia não faz mal. Já é a segunda vez.",cuidado=[EXPL,COMO,ALERTA]),it("cuidar do joelho","Exercício e fisioterapia. O comprimido só abafa.",cuidado=[FISIO,HAB])],
  [it("voltar ao anti-inflamatório","Foi ele que subiu a pressão e apertou o rim.",remedio=AINE),it("mandar ao hospital hoje","Foi num dia só, 5 g, e ele está bem.",cuidado=[SAMU,HOSP])]),
 "igual","Paracetamol sem máximo por dia",[[folha(c_({PARA:"500 mg, se doer"},susp(DICLO)),**{PARA:dict(quando=[],max=0)}),14]],exames={FIGADO:"TGO 24 U/L, TGP 27 U/L (referência até 40)."})

volta("geraldo","melhor","cinco_vezes",dict(remedio=[FURO],leitura=le([FURO],"hora"),mexeu=IBU,sem_remedio=AINE),[(N,"Desinchou. Mas levanto cinco vezes por noite.")],
 dict(inchaco=("A bota entrou.",F),tomou=("O da água, à noite. Como está no papel.",N),novo=("Tropecei no tapete, às três da manhã. Segurei na parede.",B)),
 "Dizia “à noite”. Deitei, e a bexiga acordou.",
 av(["inchaco","tomou","novo"],um("Insuficiência cardíaca"),"O remédio funcionou, na hora errada. A furosemida faz urinar nas seis horas seguintes. Tomada ao deitar, são 68 anos num corredor escuro, cinco vezes por noite.",None,
  [it("passar para a manhã","Escrito na receita, com a hora.",escreveu=[FURO]),it("continuar sem anti-inflamatório","O joelho dói, e é aí que ele volta ao mercado.",cuidado=[SEM_AINE]),it("creatinina e potássio","Com diurético e enalapril, conferem-se logo.",exame=[CR,K_])],
  [it("perguntar pelo tapete","Uma queda aos 68 pode custar mais que o coração.",cuidado=[QUEDAS]),it("continuar a se pesar","É o que mostra a hora de ajustar o diurético.",cuidado=[PESAR])],
  [it("suspender a furosemida","Ela está certa. A hora é que não estava.",sem_remedio=[FURO])]),
 "igual","Furosemida à noite",[[folha(c_({FURO:"40 mg à noite"},susp(IBU),[CR,K_],[PESAR]),**{FURO:dict(quando=["noite"])}),7]])

volta("fatima","avancou","igualzinho",dict(leitura=le([CEFA,CLAV],"pouco","sem_quando")),[(B,"Subiu para o joelho. E eu tomei direitinho, viu?")],
 dict(inchaco=("Pior. Nem o lençol encosta.",B),tomou=("O antibiótico, igualzinho ao papel. Nem esqueci.",N),novo=("Febre de trinta e nove, a noite toda.",B)),
 "Fiz como estava escrito. Quer ver? Está na bolsa.",
 av(["inchaco","tomou","novo"],{"Erisipela":dict(vale=1),"Celulite":dict(vale=1)},"O antibiótico era o certo, e a quantidade, não. A cefalexina some do sangue em poucas horas. Entre uma dose e a outra, longe demais, a infecção andou.",None,
  [it("mandar hoje ao hospital","Avanço rápido com febre alta pede antibiótico na veia.",cuidado=SOS)],
  [it("carta com o quadro, e com a dose tomada","Quem receber precisa saber que não foi o remédio que falhou.",cuidado=[CARTA,CANETA]),it("reconhecer o erro do papel","Ela trouxe a receita na bolsa.",cuidado=[EXPL]),it("tratar a micose dos pés, depois","É a porta de entrada.",cuidado=[FRIEIRA])],
  [it("anti-inflamatório","Pode esconder o avanço.",remedio=AINE)]),
 "pior","Cefalexina uma vez por dia",[[folha(c_({CEFA:"1 g por dia"},cuidados=[CANETA]),**{CEFA:dict(quando=["1 vez"])}),2]],antes="recuou")

volta("lucia","positivo","sobrou_bacteria",dict(depois_de=["positivo"],remedio=[AMOX],leitura=le([AMOX,CLARI],"curto")),[(B,"Fiquei ótima. Durou uns dez dias. Voltou a queimar.")],
 dict(queima=("Do jeito que era antes.",B),tomou=("Os três, até o dia que dizia. A boca ficou com gosto de metal.",N),novo=NAO,alergia=("Nunca.",N)),
 "Dizia os dias. Parei no dia certo.",
 av(["queima","tomou","novo"],{"Dispepsia não investigada":dict(vale=1)},"O tratamento é de 14 dias. Com 7, a bactéria sobrevive em 27 de cada 100 pessoas, e com 14, em 18. Em Lúcia, sobreviveu, e a que fica é, muitas vezes, a que resiste à claritromicina.",None,
  [it("conferir se ela ainda está lá","Quatro semanas depois do antibiótico e duas sem omeprazol, para o teste não mentir.",exame=[HP]),it("perguntar de novo pelos sinais de alarme","Fezes pretas ou peso caindo mudam o caminho.",perguntou=["r_novo"])],
  [it("esquema diferente, com quem trata disso","Há outras combinações, com bismuto ou levofloxacino, que não estão nesta prateleira.",cuidado=[ESP]),it("explicar por que são 14 dias","Desta vez vai doer mais tomar até o fim.",cuidado=[EXPL,PRAZO])],
  [it("repetir a claritromicina","Já foi usada e não resolveu. A chance agora é menor.",remedio=[CLARI])]),
 "pior","H. pylori tratado por 7 dias",[[c_(exames=[HP]),14],[folha(c_({AMOX:"1 g",CLARI:"500 mg",OME:"20 mg"},cuidados=[EXPL]),**{AMOX:dict(dias=7),CLARI:dict(dias=7)}),42]],antes="curou",exames={HP:"positiva."})

volta("firmino","aliviado","no_canteiro",dict(cuidado=[SONDA]+SOS,acao={"Antigripal":["Suspender"]},leitura=le([DOXA],"muito")),[(N,"Urinar, urino. O chão é que sumiu.")],
 dict(dor=("Nenhuma. Tirei a sonda, e fui sozinho.",F),tomou=("Joguei o antigripal fora. E tomei o da próstata.",N),novo=("No primeiro dia levantei da mesa e apaguei um segundo. Sentei no canteiro.",B)),
 "Dizia a dose cheia. Tomei cheia.",
 av(["dor","tomou","novo"],{"Retenção urinária":dict(vale=1),"Aumento da próstata":dict(vale=1),"Efeito adverso de remédio":dict(vale=.7,nota="É. Foi a primeira dose, alta demais.")},"A doxazosina relaxa a próstata, e relaxa também as artérias. É a primeira dose que mais derruba a pressão. Por isso se começa com 1 ou 2 mg, e se sobe em semanas.",None,
  [it("baixar para a dose de começo","1 a 2 mg por dia, e subir depois.",qualquer=[dict(escreveu=[DOXA]),dict(sem_remedio=[DOXA])]),it("lembrar que antigripal não pode","O neto vive resfriado.",cuidado=[REACAO,EXPL])],
  [it("ensinar a levantar devagar","Sentar na beira da cama antes, e segurar em alguma coisa.",cuidado=[QUEDAS,COMO,EVITA]),it("urologista","A próstata continua grande.",cuidado=[ESP]),it("combinar o que faz voltar antes","Voltou a pingar: é no mesmo dia.",cuidado=[ALERTA])],
  [it("antibiótico por causa da sonda","Sem sintoma, não precisa.",remedio=ATB)]),
 "igual","Doxazosina, dose alta no começo",[[folha(c_({DOXA:"4 mg"},susp("Antigripal"),cuidados=[SONDA]),**{DOXA:dict(ap=1)}),7]],receita={}) # continua começando por baixo

volta("elza","","cafe_com_leite",dict(leitura=le([FERRO],"comida")),[(N,"Tomei o mês inteiro. Continuo parando na ladeira.")],
 dict(ar=("Igual. Paro no mesmo portão.",B),tomou=("O ferro, com o café com leite. Para não esquecer.",N),novo=("As fezes escureceram. É do ferro?",N)),
 "De comida, não dizia para ficar longe. Pus junto do café.",
 av(["ar","tomou","novo"],{"Anemia por falta de ferro":dict(vale=1),"Anemia":dict(vale=.7,nota="É. Falta o tipo e, sobretudo, a causa.")},"O ferro certo, na hora errada. Num estudo com mulheres com pouco ferro, tomá-lo junto do café da manhã cortou dois terços do que entrava. Um mês depois, a hemoglobina quase não se mexeu.",None,
  [it("procurar de onde o sangue sai","Tomar o ferro direito não responde a essa pergunta.",qualquer=[dict(exame=[COLO]),dict(cuidado=[ESP])])],
  [it("escrever o ferro longe da comida","Uma hora antes ou duas depois. Longe do café e do leite, e bem com suco de laranja.",escreveu=[FERRO]),it("repetir o hemograma em um mês","É ele que diz se agora entrou.",exame=[HEMO])],
  [it("escrever do mesmo jeito","Com café, nem o dobro da dose entra.",mal_escrito=[FERRO]),it("polivitamínico","Quase não tem ferro.",remedio=["Polivitamínico"])]),
 "igual","Ferro junto do café",[[folha(c_({FERRO:"3 comprimidos por dia"},exames=[HEMO],cuidados=[EXPL]),**{FERRO:dict(comida="")}),28]],antes="bolo_de_fuba",
 exames={HEMO:"hemoglobina 8,5 g/dL, hemácias pequenas (referência 12 a 16)."})

volta("nair","aliviou","quando_apertava",dict(cuidado=[ENEMA]+SOS,acao={TRAMA:["Suspender"]},leitura=le([LACT],"se_precisar")),[(N,"Foi um alívio. Aí começou a prender de novo.")],
 dict(dor=("Um peso embaixo, no fim do dia.",N),tomou=("Larguei o forte. O xarope, quando apertava. Ele demora.",N),novo=("Vou dia sim, dois não. Duro.",B)),
 "Dizia “se precisar”. Quando eu precisava, já era tarde.",
 av(["dor","tomou","novo"],{"Constipação funcional":dict(vale=1),"Fezes impactadas":dict(vale=.6,nota="Foi. Ainda não entalou de novo.")},"A lactulose segura água dentro do intestino e leva um a dois dias para agir. Todo dia, ela evita. Na hora do aperto, chega atrasada.",None,
  [it("não voltar ao tramadol","Prende de novo, com ou sem xarope.",nao_usa=[TRAMA])],
  [it("escrever o xarope para todo dia","A dose se ajusta para uma evacuação macia por dia.",escreveu=[LACT]),it("cuidar do joelho","É a dor que a levou ao pronto-socorro.",cuidado=[FISIO,HAB,CALOR]),it("combinar o que faz voltar antes","Dois dias sem ir, ou a aguinha outra vez.",cuidado=[ALERTA])],
  [it("anti-inflamatório para o joelho","Aos 64, o rim e o estômago pagam.",remedio=AINE)]),
 "igual","Lactulose “se precisar”",[[folha(c_({LACT:"15 mL"},susp(TRAMA),cuidados=[ENEMA,EXPL]),**{LACT:dict(se=True,quando=[])}),7]])

volta("leandro","tratado","dois_de_uma_vez",dict(cuidado=[DENT],leitura=le([PARA],"muito")),[(N,"O dente, resolvido. O remédio é que me chiou o peito.")],
 dict(dor=("Zero.",F),tomou=("O que você passou, como dizia. Dois de uma vez.",N),novo=("Um chiado, uma hora depois. Fraco. Passou com a bombinha.",B),bombinha=("Cinco vezes.",N)),
 "Dizia dois por vez. Um sozinho nunca me fez nada.",
 av(["dor","bombinha","tomou"],{"Asma":dict(vale=1),"Asma piorada por AINE":dict(vale=1)},"Em quem a aspirina fecha o peito, o paracetamol costuma ser seguro até 500 mg por vez. Com 1.000 mg ou mais, num estudo de 1995, 17 de 50 pessoas chiaram, quase todas de leve.",None,
  [it("completar o registro da reação","Até 500 mg por vez. Quem receitar depois precisa saber.",cuidado=[REACAO,SEM_AINE]),it("não repetir a dose alta","Um comprimido por vez, se precisar.",qualquer=[dict(escreveu=[PARA]),dict(sem_remedio=[PARA])])],
  [it("rever o tratamento da asma","Bombinha cinco vezes por semana é falta de controle.",cuidado=[ESP,ALERTA]),it("marcar retorno","A asma se acompanha.",retorno_max=56)],
  [it("anti-inflamatório ou AAS","Risco de crise, e essa não seria leve.",remedio=AINE)]),
 "igual","Paracetamol, dois por vez",[[folha(c_({PARA:"1 g"},cuidados=[DENT]),**{PARA:dict(n=2)}),7]])

# ---------- escrever os dias no papel também é combinar o prazo
CURSOS=[r for r,x in receitas.R.items() if any(u["modo"]=="todo_dia" and "dias" in u for u in x["usos"])]
def prazo_escrito(q):
    if q.get("qualquer"): 
        if any(PRAZO in x.get("cuidado",[]) and set(x)=={"cuidado"} for x in q["qualquer"]): q["qualquer"].append(dict(escreveu=CURSOS))
    elif set(q)=={"cuidado"} and PRAZO in q["cuidado"]: q["qualquer"]=[dict(cuidado=q.pop("cuidado")),dict(escreveu=CURSOS)]
def por(c):
    vs=c["retorno"]["versoes"]; achar=lambda n: next(i for i,x in enumerate(vs) if x["nome"]==n)
    for antes,como,nova in LEITURAS.get(c["id"],[]):
        base=copy.deepcopy(vs[achar(como)]) if como else {}
        for k in ("nome","quando","falas","respostas","desfecho","avaliacao","fechadas","antecipa","papel"): base.pop(k,None)
        for k in ("exame","exames"): nova[k]={**base.get(k,{}),**nova.get(k,{})}
        nova={**base,**nova}; vs.insert(achar(antes),{k:x for k,x in nova.items() if x!={}})
    for a in [c["avaliacao"]]+[x["avaliacao"] for x in vs]:
        for i in a.get("seguranca",[])+a.get("plano",[]): prazo_escrito(i["quando"])
def tudo(D,ids):
    for i in ids:
        with open(D+i+".json",encoding="utf-8") as f: c=json.load(f)
        por(c)
        with open(D+i+".json","w",encoding="utf-8",newline="\n") as f: json.dump(c,f,ensure_ascii=False,indent=2)
