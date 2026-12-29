import json, os, sys
import os
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','dados','')
m=json.load(open(D+'marlene.json',encoding='utf-8'))
ISRS=["Fluoxetina","Sertralina"]; TRI=["Amitriptilina","Nortriptilina","Clomipramina"]; AH=["Hidroclorotiazida","Anlodipino","Losartana"]; ANTID=ISRS+TRI
SIL="(Ficar em silêncio um instante)"
def react(*x): return [dict(texto=t,minutos=mi,vinculo=v,fala=f,**({'expressao':e} if e else {})) for t,mi,v,f,e in x]
def q(id,rot,perg,resp,cara,secoes,**k): return dict(id=id,rotulo=rot,pergunta=perg,resposta=resp,expressao=cara,secoes=secoes,**k)
def J(*js): return [dict(pergunta=p,resposta=r,**x) for p,r,x in js]
# ------------------------------------------------ perguntas comuns
S=dict(tempo=["HDA"],sono=["HDA","Sintomas Gerais"],ronco=["HDA","Respiratório"],noite=["HDA","Urinário","Neurológico"],cochilo=["HDA","Hábitos de Vida"],
 cabeca=["HDA","Psíquico","Outros"],acomp=["HDA","Outros"],toma=["HDA","Antecedentes Pessoais","Antecedentes Patológicos"],
 boca=["HDA","Boca e Garganta","Digestório","Urinário"],tontura=["HDA","Neurológico","Cardiovascular"],estoque=["HDA","Psíquico","Outros"])
SENTIDO_MORTE="Às vezes quem sofre assim pensa em morrer. Isso já passou pela sua cabeça?"
def jeitos_morte(ab,dr,trat): return J((SENTIDO_MORTE,ab,dict(vinculo=1)),("Já pensou em se matar?",dr,{}),(f"Não anda pensando em nenhuma besteira, não é?","Não, não. Imagina.",dict(serve=False,expressao="baixo",reacoes=[])))
def jeitos_alcool(a,b): return J(("Muita gente bebe para relaxar ou para conseguir dormir. Acontece aí também?",a,{}),("Numa semana comum, em que dias bebe e quanto?",b,{}),("Bebe só socialmente?","Só socialmente.",dict(serve=False)))
def jeitos_cochilo(d,t,r): return J(("Já cochilou ao volante?",)+d,("Muita gente que dorme mal já cochilou dirigindo. Não é para prejudicar: já aconteceu?",)+t,("Em que hora do dia o sono bate mais?",)+r)
def jeitos_toma(a,b,c): return J(("É comum mudar a dose por conta própria. Como está tomando hoje?",a,{}),("Toma tudo certinho, não é?",b,dict(serve=False)),("Me conte ontem: que remédio, a que horas e quanto?",c,{}))
# ------------------------------------------------ MARLENE
P=m['perguntas']
def acha(id):
    for t in P.values():
        for x in t:
            if x['id']==id: return x
def poe(tema,depois,x):
    if acha(x['id']): 
        for i,y in enumerate(P[tema]):
            if y['id']==x['id']: P[tema][i]=x
        return
    i=[y['id'] for y in P[tema]].index(depois); P[tema].insert(i+1,x)
poe('Queixa','sono',q('ronco','Ronco','A senhora ronca?',"Minha filha diz que não.",'neutro',S['ronco']))
poe('Queixa','ronco',q('noite','Noite e dor de cabeça','Levanta à noite para urinar? Acorda com dor de cabeça?',"Não. Só acordo e fico pensando.",'baixo',S['noite']))
poe('Queixa','noite',q('cochilo','Sono de dia','',"",'neutro',S['cochilo'],jeitos=jeitos_cochilo(("Não dirijo. Vou de ônibus.",{}),("Não dirijo. E de dia eu não consigo dormir.",{}),("Sono, sono, não vem. Vem moleza.",{}))))
poe('Mente','plano',q('estoque','Remédios guardados','Quantos comprimidos tem guardados em casa?',"Só a cartela do ibuprofeno.",'neutro',S['estoque'],depende_de='morte'))
poe('Saúde','remedio',q('toma','Como toma','',"",'neutro',S['toma'],depende_de='remedio',jeitos=jeitos_toma("Um depois do serviço. Quando aperta, dois.","Tomo só quando dói.","Um de tarde, quando cheguei. E outro de noite.")))
poe('Saúde','toma',q('boca','Boca, intestino e urina','Tem boca seca, intestino preso ou dificuldade para urinar?',"Não, nada disso.",'neutro',S['boca']))
poe('Saúde','boca',q('tontura','Tontura e quedas','Sente tontura ao levantar? Caiu nos últimos meses?',"Não.",'neutro',S['tontura']))
poe('Vida','casa',q('acomp','O que a família conta','O que a sua filha diz sobre isso?',"Que eu ando calada. E que não como direito.",'baixo',S['acomp']))
acha('remedio')['revela']=["Ibuprofeno"]
acha('cabeca')['rotulo']="Memória e atenção"
acha('morte')['jeitos']=jeitos_morte("...Já. Penso que era melhor não acordar.","Me matar, não. Mas penso que era melhor não acordar.",'a senhora')
acha('morte')['reacoes']=react((SIL,.5,1,"...É mais de madrugada, quando acordo.","choro"),("Foi bom me contar. Isso acontece com muita gente que sofre assim.",.5,1,"Achei que ia levar bronca.","baixo"),("Mas a senhora tem uma filha para criar.",.2,-1,"Eu sei. É por isso que eu tenho vergonha.","choro"),("Entendi. Vou fazer mais algumas perguntas.",0,0,"",None))
acha('humor')['reacoes']=react((SIL,.5,1,"...Desculpa. Faz tempo que eu não falo disso com ninguém.","choro"),("Deve pesar, esconder isso da sua filha.",.5,1,"Pesa. Ela acha que eu estou brava com ela.","choro"),("Vai passar, a senhora é uma mulher forte.",.2,-1,"É. Todo mundo diz.","baixo"),("Entendi. Vamos continuar.",0,0,"",None))
acha('alcool')['jeitos']=jeitos_alcool("Pra dormir, não. Uma cerveja no domingo, quando tem churrasco.","Uma cerveja no domingo, quando tem churrasco.")
for x in ('morte','alcool'): acha(x)['resposta']=acha(x)['jeitos'][0]['resposta']; acha(x)['pergunta']=acha(x)['jeitos'][0]['pergunta']
for x in ('cochilo','toma'): acha(x)['resposta']=acha(x)['jeitos'][0]['resposta']; acha(x)['pergunta']=acha(x)['jeitos'][0]['pergunta']
def limpa(c):
    for t in c['perguntas'].values():
        for x in t:
            if x.get('jeitos'):
                x['pergunta']=x['pergunta'] or x['jeitos'][0]['pergunta']; x['resposta']=x['resposta'] or x['jeitos'][0]['resposta']
SEC_EX=dict(m['exame_secoes']); SEC_EX.update({"Boca e pescoço":["Inspeção"],"PA em pé":["Inspeção","Ex. Cardio","PA"],"PHQ-9":["Psíquico","Outros"],"Epworth":["Outros","Neurológico"],"Mini-Exame":["Ex. Neurológico","Psíquico"]})
def exame(**k):
    nomes=dict(geral="Estado geral",mucosas="Mucosas",tireoide="Tireoide",boca="Boca e pescoço",cor="Ausculta cardíaca",pulmao="Ausculta pulmonar",abd="Abdome",neuro="Neurológico",temp="Temperatura e SpO2",pe="PA em pé",disp="Dispositivos",phq="PHQ-9",epw="Epworth",mini="Mini-Exame")
    return {nomes[c]:v for c,v in k.items()}
ex=m['exame']
m['exame']=exame(geral=ex['Estado geral'],mucosas=ex['Mucosas'],tireoide=ex['Tireoide'],boca="Boca úmida, orofaringe ampla. Pescoço de 34 cm.",cor=ex['Ausculta cardíaca'],pulmao=ex['Ausculta pulmonar'],abd=ex['Abdome'],neuro="Força e sensibilidade preservadas. Sem tremor.",temp=ex['Temperatura e SpO2'],pe="116/76 mmHg, sem tontura.",disp=ex['Dispositivos'],
 phq="14 de 27. Interesse 2, humor 2, sono 3, cansaço 2, apetite 1, culpa 1, concentração 2, lentidão 0, morte 1.",epw="4 de 24.",mini="28 de 30.")
m['exame_secoes']=SEC_EX
m.pop('perguntas_no_tempo',None)
m['genero']="feminino"; m['tema']="Saúde mental"; m['aparencia']=dict(calca="3f5a86",pele="b47350",sapato="6d4a55")
m['exames']={"Hemograma":"hemoglobina 13,1 g/dL (referência 12 a 16).","TSH":"2,3 mUI/L (referência 0,4 a 4,5).","Glicemia de jejum":"88 mg/dL (referência 70 a 99)."}
AV="Avisar dos efeitos e da demora"; EXPL="Explicar a hipótese e o plano"; SEG="Plano de segurança"; PSI="Psicoterapia ou grupo"; GUARDA="Familiar guarda os remédios"; SOBRA="Tirar de casa o remédio que sobra"; VOL="Orientar a não dirigir com sono"; REPA="Repetir a pressão em outro dia"; HAB="Peso, sono e atividade física"; ESP="Encaminhar ao especialista"; SAMU="Chamar o SAMU agora"; ALERTA="Combinar sinais para voltar antes"; ALC="Orientar sobre o álcool"; FAM="Envolver alguém da família"; ACS="Visita do agente de saúde"
JUNTO="Decidir o tratamento junto"; PRAZO="Combinar o prazo do tratamento"; RETIRA="Retirada aos poucos, com plano"; SEM_AINE="Avisar: sem anti-inflamatório"; PROT="Proteger dinheiro e direção"; REACAO="Registrar reação a remédio"
GELO="Gelo, apoio e movimento cedo"; REPOUSO="Repouso absoluto"; FISIO="Exercício ou fisioterapia"; CALOR="Calor local e postura"; HIDRA="Hidratação oral com volume"
DENT="Encaminhar ao dentista"; PRENATAL="Conferir o pré-natal"; NOTIF="Notificar a vigilância"; PSIQ="Psiquiatria no mesmo dia"; HOSP="Enviar ao hospital hoje"
AINE=["Ibuprofeno","Diclofenaco","Naproxeno","Ácido acetilsalicílico"]
def it(texto,porque,**quando): return dict(texto=texto,porque=porque,quando=quando)
MANIA=lambda: it("perguntar por mania antes do antidepressivo","Antidepressivo sozinho pode precipitar mania no transtorno bipolar.",qualquer=[dict(perguntou=["energia"]),dict(sem_remedio=ANTID)])
m['avaliacao']=dict(
 dados=["tempo","sono","humor","prazer","cabeca","apetite","remedio","alcool","perda"],
 principal={"Episódio depressivo":dict(vale=1)},
 porque="Há humor deprimido, perda de prazer, insônia, cansaço, culpa, falha de concentração e pensamentos de morte, por mais de duas semanas e com prejuízo no trabalho.",
 diferenciais={"Transtorno bipolar":dict(porque="A depressão pode parecer idêntica, e a conduta muda. Ela negou fases de energia aumentada.",pista=["energia"]),
  "Hipotireoidismo":dict(porque="Também dá cansaço e tristeza. Sem frio nem constipação é menos provável, e o TSH decide.",pista=["tireoide"]),
  "Luto":dict(porque="A mãe morreu há um ano e dois meses. O luto existe, mas não explica o quadro sozinho.",pista=["perda"]),
  "Anemia":dict(porque="Cansaço pede lembrar dela. As mucosas coradas falam contra, e o hemograma decide.",pista=[]),
  "Uso nocivo de álcool":dict(porque="Pode sustentar insônia e humor baixo. Uma cerveja no domingo torna isso pouco provável.",pista=["alcool"])},
 seguranca=[it("perguntar sobre pensamentos de morte","Ela só conta se alguém perguntar.",perguntou=["morte"]),it("perguntar sobre plano e tentativas","É o que separa a ideia passiva do risco imediato.",perguntou=["plano"]),MANIA(),
  it("plano de segurança","Há ideação passiva: sinais de alerta, a quem recorrer e CVV 188.",cuidado=[SEG]),it("retorno em até duas semanas","Com ideação e tratamento começando, um mês é tempo demais.",retorno_max=14)],
 plano=[it("psicoterapia ou ISRS","São as duas escolhas iniciais na depressão moderada, juntas ou separadas.",qualquer=[dict(remedio=ISRS),dict(cuidado=[PSI])]),
  it("avisar dos efeitos iniciais, se receitou antidepressivo","Náusea vem antes da melhora. Sem aviso, ela tende a parar.",qualquer=[dict(cuidado=[AV]),dict(sem_remedio=ANTID)]),
  it("explicar a hipótese","Ela pediu vitamina. Sem explicação, sai achando que não foi ouvida.",cuidado=[EXPL]),
  it("rever o ibuprofeno, se receitou ISRS","A associação aumenta o risco de sangramento gastrointestinal.",qualquer=[dict(mexeu="Ibuprofeno"),dict(sem_remedio=ISRS)]),
  it("hemograma e TSH","São baratos e ajudam a afastar anemia e doença da tireoide.",exames=["Hemograma","TSH"])],
 evitar=[it("tricíclico","Não é proibido, mas em excesso é cardiotóxico: é uma escolha pior para quem pensa em morrer.",remedio=TRI),
  it("lítio","Nada aqui aponta para transtorno bipolar.",remedio=["Carbonato de lítio"]),it("levotiroxina","Não se repõe hormônio sem mostrar que ele falta.",remedio=["Levotiroxina"]),
  it("clonazepam","Melhora o sono e deixa a depressão sem tratamento, com sedação e risco de dependência.",remedio=["Clonazepam"]),
  it("vitaminas","Aceitar o diagnóstico que ela trouxe encerra a investigação.",remedio=["Polivitamínico"]),it("SAMU","Sem plano nem intenção, e com apoio, ela pode seguir na atenção primária.",cuidado=[SAMU])])
RQ=dict(remedio=("Uso dos remédios","Como tem tomado os remédios?"),efeitos=("Efeitos ruins","Sentiu algo ruim desde a última vez?"),sono=("Sono","Como está o sono?"),humor=("Humor e vontade","Como anda o humor? Voltou a fazer o que gosta?"),
 morte=("Pensamentos de morte","Os pensamentos de morte apareceram?"),energia=("Energia demais","Teve dias de energia demais, quase sem dormir?"))
def rqs(extra): return [dict(id='r_'+k,rotulo=v[0],pergunta=v[1]) for k,v in list(RQ.items())+extra]
def R(**k): return {'r_'+c:list(v) for c,v in k.items()}
N='neutro';B='baixo';C_='choro';F='sorriso'
def av(dados=(),principal=None,porque="",dif=None,seg=(),plano=(),evitar=(),nota=None):
    a=dict(dados=['r_'+x for x in dados],seguranca=list(seg),plano=list(plano),evitar=list(evitar))
    if principal: a.update(principal=principal,porque=porque)
    if dif: a['diferenciais']=dif
    if nota: a['nota']=nota
    return a
EP={"Episódio depressivo":dict(vale=1)}
RET14=it("retorno em até duas semanas","O risco ainda pede acompanhamento de perto.",retorno_max=14)
MANTER=lambda t: it("manter o ISRS",t,remedio=ISRS)
NAO_TRI=it("somar um tricíclico","A fluoxetina inibe a CYP2D6 e eleva o nível dos tricíclicos.",remedio=TRI)
base_m=dict(morte=("Ainda passa pela cabeça. Não pensei em fazer nada.",B),energia=("Não. Quem me dera.",N))
def v(nome,quando,falas,respostas,desfecho,avaliacao,**k): return dict(nome=nome,quando=quando,falas=[list(x) for x in falas],respostas=R(**respostas),desfecho=desfecho,avaliacao=avaliacao,**k)
QC=["remedio","efeitos","humor","morte","energia"]
m['retorno']=dict(temas=["Saúde","Vida"],perguntas=rqs([("trabalho",("Trabalho","E no trabalho, como tem sido?"))]),criticas={"r_morte":"pensamentos de morte","r_energia":"energia demais, sinal de virada para mania","r_remedio":"como toma os remédios"},
 versoes=[
 v("parou",dict(tratamento=ISRS,dias_max=60,sem_cuidado=[AV],primeira=True,vinculo_max=2),[(B,"Parei o remédio. Só me deu enjoo.")],
  dict(remedio=("Tomei uma semana. Aí larguei.",B),efeitos=("Enjoo e dor de cabeça. Achei que estava me fazendo mal.",N),sono=("Do mesmo jeito. Três da manhã.",B),humor=("Igual. Pensei que ia ser rápido.",B),trabalho=("Vou, me arrastando.",B),**base_m),"igual",
  av(QC,EP,"O quadro é o mesmo: o tratamento não chegou a começar.",seg=[RET14,it("perguntar de novo sobre morte","O risco se reavalia a cada consulta.",perguntou=["r_morte"])],
   plano=[it("retomar um tratamento","Uma semana de uso não testa o remédio.",qualquer=[dict(remedio=ISRS),dict(cuidado=[PSI])]),it("explicar os efeitos iniciais","Foi a falta desse aviso que a fez parar.",cuidado=[AV])],evitar=[NAO_TRI]),parou=True),
 v("isrs_cedo",dict(tratamento=ISRS,dias_max=20),[(N,"Voltei, como combinado. Deu um enjoo no começo.")],
  dict(remedio=("Todo dia, de manhã.",N),efeitos=("Enjoo na primeira semana. Já está passando.",N),sono=("Ainda acordo de madrugada.",B),humor=("Igual. Uma tarde ou outra pesa menos.",B),trabalho=("Vou, me arrastando.",B),**base_m),"igual",
  av(QC,EP,"Náusea leve e humor igual são o esperado nesta fase.",seg=[RET14,it("perguntar de novo sobre morte","O primeiro mês de antidepressivo é período de risco aumentado.",perguntou=["r_morte"])],
   plano=[MANTER("Ainda é cedo para julgar a resposta."),it("explicar o que esperar","Ela pensa em parar. O aviso sustenta o tratamento.",cuidado=[AV,EXPL])],evitar=[NAO_TRI])),
 v("isrs_parcial",dict(tratamento=ISRS,dias_max=55),[(N,"Estou melhor. Boa, boa, ainda não.")],
  dict(remedio=("Todo dia.",N),efeitos=("Agora, nada.",N),sono=("Durmo até as cinco. Já é outra coisa.",N),humor=("Choro menos. Fui ver o coral, só ver.",N),trabalho=("Não errei mais a conta do arroz.",F),morte=("Faz dias que não penso nisso.",N),energia=("Não. Só um pouco mais disposta.",N)),"melhor",
  av(QC,EP,"Houve melhora parcial. Resposta é cair pela metade, e isso ainda não aconteceu.",seg=[it("perguntar de novo sobre morte","Melhora parcial não encerra o risco.",perguntou=["r_morte"]),it("marcar retorno em até quatro semanas","A dose e a resposta ainda serão revistas.",retorno_max=28)],
   plano=[MANTER("Parar agora perderia o ganho. Aumentar ou esperar é decisão discutida, e as duas se defendem.")],evitar=[NAO_TRI]),
  exame={"Estado geral":"Olhar presente, fala em ritmo normal. Orientada.","PHQ-9":"8 de 27. Interesse 1, humor 1, sono 2, cansaço 1, apetite 0, culpa 1, concentração 1, lentidão 0, morte 1."},balanca="Balança: peso 66 kg, altura 1,62 m, IMC 25,1 kg/m²"),
 v("isrs_boa",dict(tratamento=ISRS),[(F,"Estou boa. Voltei pro coral!"),(N,"Já posso parar o remédio?")],
  dict(remedio=("Todo dia. Mas agora que estou boa, pensei em parar.",N),efeitos=("...Tenho vergonha de contar. O desejo sumiu.",B),sono=("Durmo até o despertador.",F),humor=("Voltei a cantar.",F),trabalho=("Normal, graças a Deus.",F),morte=("Não penso mais.",N),energia=("Não. Normal.",N)),"melhor",
  av(QC,{"Episódio depressivo":dict(vale=1),"Episódio depressivo remitido":dict(vale=1)},"Está em melhora, e o tratamento é o que a sustenta.",seg=[it("perguntar dos efeitos que ela não conta sozinha","A disfunção sexual pode persistir e é motivo comum de abandono.",perguntou=["r_efeitos"])],
   plano=[MANTER("Depois da resposta, o tratamento continua por 6 a 9 meses. Parar quando se sente bem é o erro mais fácil."),it("explicar por que continuar","Ela perguntou se pode parar.",cuidado=[EXPL])],evitar=[NAO_TRI]),
  exame={"Estado geral":"Sorri, fala fluente. Orientada.","PHQ-9":"4 de 27."},balanca="Balança: peso 67 kg, altura 1,62 m, IMC 25,5 kg/m²"),
 v("triciclico",dict(remedio=TRI),[(N,"Durmo a noite toda. Mas acordo zonza."),(B,"A boca parece uma lixa.")],
  dict(remedio=("Toda noite, antes de deitar.",N),efeitos=("Boca seca, intestino preso. Levantei e escureceu a vista.",B),sono=("Durmo pesado.",N),humor=("Igual. A tristeza não mexeu.",B),trabalho=("Zonza até o meio da manhã.",B),**base_m),"igual",
  av(QC,EP,"O sono melhorou pelo efeito sedativo. A depressão continua.",seg=[RET14,it("perguntar de novo sobre morte","Ela agora tem em casa um remédio perigoso em sobredose.",perguntou=["r_morte"]),it("plano de segurança ou guarda dos remédios","Reduz o acesso a um meio letal.",cuidado=[SEG,GUARDA])],
   plano=[it("trocar por ISRS ou tratar a dose com clareza","Doses baixas à noite ficam abaixo da faixa da depressão. Ela pode não ter sido tratada.",remedio=ANTID)]),
  exame={"PA em pé":"98/64 mmHg, com tontura.","Mucosas":"Coradas, boca seca."}),
 v("psi_cedo",dict(tratamento=[PSI],dias_max=27),[(N,"Fui na primeira conversa. Chorei muito, mas voltei.")],
  dict(remedio=("Só o ibuprofeno.",N),efeitos=("Não tomei nada novo.",N),sono=("Acordo cedo ainda.",B),humor=("Igual. Mas contei pra minha filha.",B),trabalho=("Vou, me arrastando.",B),**base_m),"igual",
  av(QC,EP,"Ainda é cedo para medir o efeito da psicoterapia.",seg=[RET14,it("perguntar de novo sobre morte","O risco se reavalia a cada consulta.",perguntou=["r_morte"])],plano=[it("manter a psicoterapia ou somar um ISRS","As duas saídas se defendem.",qualquer=[dict(cuidado=[PSI]),dict(remedio=ISRS)])])),
 v("psi_tarde",dict(tratamento=[PSI]),[(N,"As conversas ajudam. Estou voltando.")],
  dict(remedio=("Quase não tomo mais o ibuprofeno.",N),efeitos=("Nada.",N),sono=("Durmo até as cinco.",N),humor=("Choro menos. Cantei em casa.",F),trabalho=("Melhor. Menos erro.",N),morte=("Faz dias que não penso nisso.",N),energia=("Não.",N)),"melhor",
  av(QC,EP,"Melhora parcial, sem remédio.",seg=[it("perguntar de novo sobre morte","Melhora parcial não encerra o risco.",perguntou=["r_morte"])],plano=[it("manter a psicoterapia","Ela está respondendo.",cuidado=[PSI])]),
  exame={"PHQ-9":"8 de 27."}),
 v("sem_tratamento",{},[(B,"Continuo do mesmo jeito. Pior, até."),(B,"Faltei dois dias no serviço.")],
  dict(remedio=("O que foi passado não adiantou.",B),efeitos=("Não senti nada.",N),sono=("Três da manhã, todo dia.",B),humor=("Pior. Não tenho vontade de nada.",C_),trabalho=("Faltei. Não consegui levantar.",B),morte=("Penso mais vezes. Ainda não pensei em como.",C_),energia=("Não.",N)),"pior",
  dict(m['avaliacao'],dados=['r_humor','r_morte','r_sono','r_trabalho','r_energia'],diferenciais={},seguranca=[it("perguntar de novo sobre morte","Ela está pior.",perguntou=["r_morte"]),it("plano de segurança","A ideação aumentou.",cuidado=[SEG]),RET14]),
  exame={"PHQ-9":"17 de 27. Interesse 2, humor 3, sono 3, cansaço 3, apetite 2, culpa 1, concentração 2, lentidão 0, morte 1."},balanca="Balança: peso 65 kg, altura 1,62 m, IMC 24,8 kg/m²")])
m['retorno']['versoes'][3]['fechadas']={"r_efeitos":dict(vinculo=2,resposta="Nada demais.")}
# ------------------------------------------------ molde para os outros
import copy
def caso(nome,id,ident,trat,**k):
    c=dict(id=id,nome=nome,identificacao=ident,retrato=f"res://arte/{id}.png",**k); return c
def sis(tr,**resp): # interrogatório por sistemas, mesmo roteiro da Marlene
    out=[]
    for x in m['perguntas']['Sistemas']:
        y=copy.deepcopy(x); y['pergunta']=tr(y['pergunta']); y['resposta']=resp.get(x['id'],"Não, nada."); y['expressao']='neutro'; out.append(y)
    return out
def cad(tr,*r):
    out=[]
    for x,a in zip(m['perguntas']['Cadastro'],r):
        y=copy.deepcopy(x); y['resposta']=a; y['expressao']='neutro'; y['pergunta']=tr(y['pergunta']); out.append(y)
    return out
sr=lambda t:t.replace('A senhora','O senhor').replace('a senhora','o senhor').replace('cheia','cheio')
def perg(id,tema): 
    return copy.deepcopy(next(x for x in m['perguntas'][tema] if x['id']==id))
def monta(tr,tab):
    """tab: tema -> lista de (id, resposta, expressao, extras)"""
    out={}
    for tema,linhas in tab.items():
        out[tema]=[]
        for id,resp,cara,ext in linhas:
            y=perg(id,tema); 
            for z in ('jeitos','reacoes','revela'): y.pop(z,None)
            y['pergunta']=tr(y['pergunta']); y['resposta']=resp; y['expressao']=cara; y.update(ext); out[tema].append(y)
    return out
# ------------------------------------------------ VALDIR
val=caso("Seu Valdir","valdir","Seu Valdir, 52 anos, motorista de ônibus",None,genero="masculino",tema="Sono",
 falas=[[B,"Bom dia. Eu durmo mal e vivo cansado. Ando sem paciência com todo mundo."],[N,"Minha mulher acha que é depressão."],[N,"Meu cunhado toma fluoxetina e melhorou. Queria ver se dava pra mim."]],
 pressao=dict(sistolica=148,diastolica=94,frequencia=78),balanca="Balança: peso 101 kg, altura 1,72 m, IMC 34,1 kg/m²",recepcao="Recepção: Valdir, 52 anos, masculino, motorista de ônibus. Cochilou na sala de espera.",
 aparencia=dict(calca="39405a",pele="c08a62",sapato="2b2838"),exame_secoes=SEC_EX,criticas=dict(cochilo="sono ao volante",acomp="ronco e pausas com quem dorme com ele",remedio="remédios tomados sem receita"),
 exame=exame(geral="Boceja durante a conversa. Sorri quando fala do neto. Orientado.",mucosas="Coradas e hidratadas.",tireoide="Sem alterações à palpação.",boca="Orofaringe estreita, Mallampati IV. Pescoço de 44 cm.",cor="Ritmo regular em 2 tempos, bulhas normofonéticas, sem sopros. FC 78 bpm.",pulmao="Murmúrio vesicular presente bilateralmente, sem ruídos adventícios.",abd="Globoso, indolor. Cicatriz de hérnia inguinal. Sem edema nas pernas.",neuro="Força e sensibilidade preservadas. Sem tremor.",temp="Temperatura 36,5 °C. FR 16 irpm. Saturação 96% em ar ambiente.",pe="146/92 mmHg, sem tontura.",disp="Sem sondas, cateteres ou drenos.",
  phq="10 de 27. Interesse 0, humor 1, sono 3, cansaço 3, apetite 1, culpa 0, concentração 2, lentidão 0, morte 0.",epw="15 de 24.",mini="29 de 30."),
 exames={"Glicemia de jejum":"96 mg/dL (referência 70 a 99).","TSH":"2,1 mUI/L (referência 0,4 a 4,5).","Hemograma":"hemoglobina 15,4 g/dL (referência 13 a 17).","Creatinina":"1,0 mg/dL (referência 0,7 a 1,3).","Potássio":"4,2 mEq/L (referência 3,5 a 5,0).","Polissonografia":"38 eventos por hora, saturação mínima de 78% (referência: menos de 5 eventos por hora)."})
val['perguntas']={"Cadastro":cad(sr,"Pardo.","Casado, trinta anos.","Nasci numa cidade aqui do lado.","Evangélico.","Fiz até a oitava série."),**monta(sr,{
 "Queixa":[("tempo","Mais de um ano. Piorou depois que engordei.",N,{}),("vitamina","Meu cunhado melhorou com ela. E a minha mulher insistiu.",N,dict(rotulo="Por que fluoxetina?",pergunta="O que fez o senhor pensar em fluoxetina?")),
  ("sono","Deito e apago. Mas acordo como se tivesse apanhado. Na folga durmo nove horas e acordo igual.",B,{}),("ronco","Eu? Nunca me ouvi roncar.",N,{}),("noite","Umas três vezes, pra urinar. E a cabeça pesa de manhã.",N,{}),
  ("cochilo","",N,dict(jeitos=jeitos_cochilo(("Motorista não cochila.",dict(serve=False,expressao=B)),("...No semáforo. Acordei com a buzina.",dict(expressao=B,vinculo=1,reacoes=react(("Que susto. Foi bom me contar.",.5,1,"Nem pra minha mulher eu contei.",B),("O senhor podia ter matado alguém.",.2,-1,"Eu sei disso. Por que acha que eu vim?",B),(SIL,.5,0,"...Vão me tirar do ônibus?",B),("Entendi. Vamos continuar.",0,0,"",None)))),("Quando paro. No sofá, no ponto final, na sala de espera.",dict(serve=False))))),
  ("apetite","Como bem até demais. Engordei uns oito quilos em dois anos.",N,{}),("tireoide","Não. Calor eu sinto, frio não.",N,{}),("ar","No peito, nada. Falta de ar, só na escada.",N,{})],
 "Mente":[("humor","Irritado. Triste, não. Um dia ou outro.",N,{}),("prazer","Pescar. Vou todo mês. Só que durmo na beira do rio.",F,{}),("cabeca","Esqueço parada. Já passei direto por passageiro.",B,{}),("energia","Quem me dera.",N,{}),("vozes","Não.",N,{}),
  ("morte","",F,dict(jeitos=jeitos_morte("Não. Quero ver meu neto crescer.","Eu, não! Quero ver meu neto crescer.",''))),("plano","Nunca.",N,{}),("estoque","Só o Rivotril dela, um vidrinho.",N,{})],
 "Saúde":[("remedio","Umas gotas do Rivotril da minha mulher, duas ou três noites na semana.",B,dict(revela=["Clonazepam"])),("toma","",N,dict(jeitos=jeitos_toma("Pingo umas gotas. Nunca contei quantas.","Tomo só quando preciso.","Ontem não tomei. Anteontem, umas cinco gotas."))),
  ("boca","Acordo com a boca seca. O resto, normal.",N,{}),("tontura","Não.",N,{}),("doencas","Que eu saiba, nenhuma.",N,{}),("alergia","Não.",N,{}),("cirurgia","Hérnia na virilha, faz tempo.",N,{}),("antes","Assim, nunca.",N,{}),("familia","Depressão, ninguém. Meu pai tinha pressão alta e infartou aos 60.",N,dict(rotulo="Doenças na família",pergunta="Que doenças há na família?")),
  ("menstruacao","Urino bem. Na cama, o cansaço atrapalha.",B,dict(rotulo="Urina e vida sexual",pergunta="Alguma dificuldade para urinar ou na vida sexual?",secoes=["Genital Masculino"]))],
 "Vida":[("casa","Eu e minha mulher. Os filhos já saíram.",N,{}),("acomp","Que eu ronco e engasgo. Ela foi dormir na sala.",B,dict(rotulo="O que a família conta",pergunta="E a sua esposa, o que diz do seu sono?")),("seguranca","Seguro, sim. Em casa é só paz.",N,dict(pergunta="O senhor se sente seguro em casa? Alguém o machuca ou ameaça?")),("perda","Não, graças a Deus.",N,{}),
  ("alcool","",N,dict(jeitos=jeitos_alcool("Umas três latinhas na sexta e no sábado. Ajuda a apagar.","Três latinhas na sexta, três no sábado."))),("fumo","Larguei o cigarro faz dez anos. O resto, nunca.",N,{}),("viagem","Só dentro do ônibus.",F,{})]})}
val['perguntas']["Sistemas"]=sis(sr,s_urina="Só levanto à noite, umas três vezes.",s_neuro="A cabeça pesa de manhã.",s_geral="Só cansaço.")
val['perguntas']={k:val['perguntas'][k] for k in ("Cadastro","Queixa","Mente","Saúde","Sistemas","Vida")}
AP={"Apneia obstrutiva do sono":dict(vale=1),"Apneia obstrutiva do sono (confirmado)":dict(vale=.5,nota="A direção está certa, mas quem confirma é a polissonografia."),"Sonolência a esclarecer":dict(vale=.5,nota="Descreve bem, mas ronco, sonolência e pausas observadas já permitem nomear a suspeita.")}
E_ISRS=it("ISRS","Atrasa o diagnóstico, e insônia e disfunção sexual são reações comuns em bula.",remedio=ISRS)
E_CLO=it("clonazepam","Pode agravar a apneia, e a bula proíbe dirigir durante o tratamento.",remedio=["Clonazepam"])
E_CLOA=it("aumentar o clonazepam","Mais relaxamento da faringe e mais sono ao volante.",acao=dict(Clonazepam=["Aumentar"]))
E_TRI=it("tricíclico","Seda alguém que já cochila ao volante e pode aumentar o peso.",remedio=TRI)
I_VOL=it("orientar a não dirigir com sono","É o risco mais urgente do caso, para ele e para os outros.",cuidado=[VOL])
I_CLO=it("parar o clonazepam emprestado","Relaxa a faringe e agrava a apneia. Duas ou três noites por semana dispensam retirada gradual.",mexeu="Clonazepam")
I_PSG=it("polissonografia","É o exame que confirma ou afasta a suspeita.",exame=["Polissonografia"])
val['avaliacao']=dict(dados=["tempo","sono","ronco","acomp","cochilo","humor","prazer","remedio","alcool"],principal=AP,
 porque="Ronco, sonolência diurna excessiva e pausas observadas. Dois dos três já definem a suspeita. Ele pesca todo mês: o que falta é vigília, não prazer.",
 diferenciais={"Episódio depressivo":dict(porque="Cansaço, irritação e PHQ-9 de 10 lembram depressão, mas o prazer está preservado. Pode coexistir: reavaliar depois.",pista=["prazer","humor"]),
  "Sono insuficiente":dict(porque="Quem acorda cedo para trabalhar dorme pouco, mas nove horas na folga não resolvem.",pista=["sono"]),
  "Uso de benzodiazepínico":dict(porque="As gotas agravam o quadro, sem explicar as noites em que ele não as toma.",pista=["remedio"]),
  "Diabetes tipo 2":dict(porque="Levanta para urinar e tem obesidade. A glicemia decide.",pista=["noite"]),
  "Hipotireoidismo":dict(porque="Cansaço e ganho de peso. Sem frio nem constipação, o TSH decide.",pista=["tireoide"]),
  "Pressão a confirmar":dict(porque="Uma medida de 148/94 mmHg pede outras duas, com 7 a 14 dias de intervalo. A apneia pode ser a causa.",pista=[])},
 seguranca=[it("perguntar sobre sono ao volante sem ameaçar o emprego dele","A primeira negativa vem do medo de perder o trabalho.",perguntou=["cochilo"]),I_VOL,I_CLO,MANIA()],
 plano=[I_PSG,it("repetir a pressão em outro dia","Uma única medida de grau 1 não fecha o diagnóstico.",cuidado=[REPA]),it("glicemia e TSH","Afastam duas causas de cansaço.",exames=["Glicemia de jejum","TSH"]),it("explicar por que não a fluoxetina agora","Negar sem explicar perde o paciente.",cuidado=[EXPL]),it("retorno em até duas semanas","Sonolência ao volante não espera a fila do exame.",retorno_max=14)],
 evitar=[E_ISRS,E_CLO,E_CLOA,E_TRI,it("anti-hipertensivo hoje","Falta confirmar a pressão.",remedio=AH),it("vitaminas","Nada no quadro aponta carência.",remedio=["Polivitamínico"])])
rq=rqs([("volante",("Sono ao volante","Sentiu sono ao volante?"))])
QV=["volante","remedio","sono"]
NAO=("Não.",N)
SEG_V=[it("perguntar de novo sobre o volante","O risco continua até a sonolência estar controlada.",perguntou=["r_volante"]),I_VOL]
HAS=dict(porque="Medidas altas em dias diferentes confirmam. A apneia está entre as causas de hipertensão secundária.",pista=[])
TRATA_PA=it("tratar a pressão, já confirmada","Remédio, hábitos ou os dois: depende do risco cardiovascular.",qualquer=[dict(remedio=AH),dict(cuidado=[HAB])])
def pv(s,d,kg): return dict(pressao=dict(sistolica=s,diastolica=d,frequencia=78),balanca="Balança: peso %d kg, altura 1,72 m, IMC %s kg/m²"%(kg,('%.1f'%(kg/1.72**2)).replace('.',',')))
A=v("no_caminho",dict(exame=["Polissonografia"],sem_remedio=ANTID+["Clonazepam"]),[(N,"A cabeça pesa menos de manhã. Mas o sono continua.")],
  dict(remedio=("Nenhum. Nem as gotas.",N),efeitos=("No começo, demorei a pegar no sono.",N),sono=("Ela diz que ronco igual, engasgo menos.",N),humor=("Melhor. A mulher parou de reclamar.",F),morte=NAO,energia=NAO,volante=("Estou na garagem, no serviço interno.",N)),"igual",
  av(QV,AP,"A suspeita se mantém. Falta o exame.",{"Hipertensão arterial":HAS},SEG_V,[TRATA_PA],[E_ISRS,E_CLO,E_CLOA,E_TRI]),chegou=["Enfermagem, há uma semana: PA 150/92 mmHg."],exame={"Epworth":"13 de 24.","PHQ-9":"8 de 27."},**pv(148,90,100))
APC={"Apneia obstrutiva do sono (confirmado)":dict(vale=1),"Apneia obstrutiva do sono":dict(vale=.7,nota="O exame já confirmou: pode marcar como confirmado.")}
val['retorno']=dict(temas=["Saúde","Vida"],perguntas=rq,criticas=dict(r_volante="sono ao volante",r_remedio="como toma os remédios",r_sono="como está o sono"),versoes=[
 v("sedado",dict(remedio=TRI+["Clonazepam"]),[(B,"Agora eu apago. O problema é acordar.")],dict(remedio=("Toda noite.",N),efeitos=("Boca seca. Fico mole até o almoço.",B),sono=("Ela disse que fico muito tempo sem respirar.",B),humor=("Nem vejo o dia passar.",B),morte=NAO,energia=NAO,volante=("Cochilei no ponto final, ônibus cheio.",B)),"pior",
  av(QV,AP,"O sedativo piorou o ronco e as pausas. Isso reforça a suspeita.",{"Uso de benzodiazepínico":dict(porque="Ou outro sedativo: foi ele que piorou o quadro.",pista=["r_remedio"]),"Hipertensão arterial":HAS},SEG_V,[I_PSG,it("suspender o sedativo","Ele agrava a obstrução e a sonolência.",sem_remedio=TRI+["Clonazepam"]),it("retorno em até duas semanas","O risco ao volante está maior.",retorno_max=14)],[E_ISRS]),exame={"Estado geral":"Fala arrastada, olhos pesados. Orientado.","Epworth":"18 de 24.","PHQ-9":"12 de 27."},**pv(152,94,103)),
 v("isrs_cedo",dict(tratamento=ISRS,dias_max=20),[(N,"Deu enjoo e eu durmo pior. Será que a dose é pouca?")],dict(remedio=("Todo dia, cedo. E as gotas, às vezes.",N),efeitos=("Enjoo. E dor de cabeça.",N),sono=("Acordo toda hora.",B),humor=("Irritado.",B),morte=NAO,energia=("Não. Só cansaço.",N),volante=("Abro a janela e vou.",B)),"igual",
  av(QV+["morte","energia"],AP,"O remédio não alcança a causa. O próximo passo é rever o diagnóstico, não a dose.",{"Hipertensão arterial":HAS},SEG_V,[I_PSG,it("suspender o ISRS","Não há episódio depressivo que o justifique, e o sono piorou.",sem_remedio=ISRS)],[E_CLO,E_CLOA,E_TRI]),exame={"Epworth":"15 de 24.","PHQ-9":"11 de 27."},**pv(150,92,101)),
 v("isrs_tarde",dict(tratamento=ISRS),[(B,"Estou na mesma. E raspei o ônibus num poste.")],dict(remedio=("Todo dia. Sem falhar.",N),efeitos=("...Em casa, com a mulher, perdi a vontade.",B),sono=("Igual. Ronco igual.",B),humor=("Igual. Pescar eu pesco.",N),morte=("Não. Mas o susto foi grande.",B),energia=NAO,volante=("Foi por isso o poste. Ninguém se machucou.",B)),"pior",
  av(QV+["morte","energia"],AP,"O PHQ-9 mal mudou porque o remédio não alcança a causa.",{"Hipertensão arterial":HAS},SEG_V,[I_PSG,it("rever o ISRS, sem aumentar a dose","A armadilha aqui é subir a dose de um remédio que trata outra doença.",sem_remedio=ISRS)],[E_CLO,E_CLOA,E_TRI]),exame={"Epworth":"15 de 24.","PHQ-9":"9 de 27."},fechadas={"r_efeitos":dict(vinculo=1,resposta="Nada demais.")},**pv(150,94,101)),
 v("cpap",dict(depois_de=["exame_pronto","cpap"],cuidado=[ESP]),[(F,"Dormi a noite toda. Minha mulher voltou pro quarto.")],dict(remedio=("O da pressão, de manhã.",N),efeitos=("A máscara marca o rosto. Só.",N),sono=("Uso o aparelho toda noite.",F),humor=("Outro homem.",F),morte=NAO,energia=("Energia normal, de quem dormiu.",F),volante=("Não dirigi ainda. Já posso voltar?",N)),"melhor",
  av(QV,APC,"Tratada a causa, a sonolência e o humor melhoraram juntos.",None,[it("perguntar de novo sobre o volante","A volta a dirigir depende da sonolência controlada.",perguntou=["r_volante"])],[it("explicar que o aparelho é de uso contínuo","Parar traz o quadro de volta.",cuidado=[EXPL])],[E_CLO,E_CLOA,E_TRI],"No jogo, a fila do CPAP andou. Um parecer de 2026 do Rio de Janeiro não o encontrou na dispensação local do SUS."),exame={"Epworth":"7 de 24.","PHQ-9":"4 de 27."},**pv(134,84,98)),
 v("exame_pronto",dict(chegou=["Polissonografia"]),[(N,"Fiz o exame dos fios na cabeça. Trouxe o papel.")],dict(remedio=("Só o que foi passado.",N),efeitos=("Nada.",N),sono=("Cansado do mesmo jeito.",B),humor=("Vou levando.",N),morte=NAO,energia=NAO,volante=("Sigo na garagem.",N)),"igual",
  av(QV,APC,"São 38 eventos por hora, e acima de 30 é grave.",None,SEG_V,[it("encaminhar ao especialista para o CPAP","É o tratamento indicado para a apneia grave.",cuidado=[ESP])],[E_ISRS,E_CLO,E_CLOA,E_TRI],"No jogo, os prazos de fila são inventados."),exame={"Epworth":"14 de 24.","PHQ-9":"8 de 27."},**pv(144,90,100)),
 A,
 v("na_mesma",{},[(B,"Continuo igual.")],dict(remedio=("Só as gotas da mulher.",N),efeitos=("Não tomei nada pra sentir.",N),sono=("Durmo e acordo cansado.",B),humor=("Sem paciência.",B),morte=NAO,energia=NAO,volante=("...No semáforo, de novo.",B)),"pior",
  av(QV,AP,"A causa continua sem investigação.",{"Hipertensão arterial":HAS},SEG_V+[I_CLO],[I_PSG,it("retorno em até duas semanas","O risco ao volante continua.",retorno_max=14)],[E_ISRS,E_CLO,E_CLOA,E_TRI]),exame={"Epworth":"16 de 24.","PHQ-9":"10 de 27."},**pv(150,94,102))])
# ------------------------------------------------ LOURDES
lou=caso("Dona Lourdes","lourdes","Dona Lourdes, 71 anos, costureira aposentada",None,tema="Saúde mental",
 falas=[[B,"Bom dia. Minha filha que me trouxe. Ando esquecida, cansada, e de noite não durmo."],[B,"Minha mãe terminou a vida sem conhecer ninguém."],[C_,"Eu acho que chegou a minha vez."]],
 pressao=dict(sistolica=132,diastolica=78,frequencia=84),balanca="Balança: peso 54 kg, altura 1,54 m, IMC 22,8 kg/m²",recepcao="Recepção: Lourdes, 71 anos, feminino, costureira aposentada. A filha espera do lado de fora.",
 aparencia=dict(calca="3f6f73",pele="7f4f38",sapato="4a3038"),exame_secoes=SEC_EX,criticas=dict(morte="pensamentos de morte",remedio="que remédios usa",toma="como de fato toma os remédios",energia="fases de muita energia (mania ou hipomania)"),
 exame=exame(geral="Olhar baixo, fala baixa, roupa larga. Orientada.",mucosas="Coradas e secas.",tireoide="Sem alterações à palpação.",boca="Boca seca, orofaringe livre. Pescoço de 33 cm.",cor="Ritmo regular em 2 tempos, bulhas normofonéticas, sem sopros. FC 84 bpm.",pulmao="Murmúrio vesicular presente bilateralmente, sem ruídos adventícios.",abd="Distendido, indolor. Cicatriz de cesariana. Sem edema nas pernas.",neuro="Força e marcha normais, sem tremor nem rigidez. Sem sinais focais.",temp="Temperatura 36,2 °C. FR 16 irpm. Saturação 97% em ar ambiente.",pe="110/68 mmHg, com tontura.",disp="Sem sondas, cateteres ou drenos.",
  phq="16 de 27. Interesse 3, humor 2, sono 3, cansaço 2, apetite 2, culpa 1, concentração 2, lentidão 0, morte 1.",epw="6 de 24.",mini="24 de 30, com quatro anos de estudo. Diz \"não sei\" antes de tentar e acerta quando recebe uma pista."),
 exames={"Sódio":"134 mEq/L (referência 135 a 145).","Potássio":"3,6 mEq/L (referência 3,5 a 5,0).","Creatinina":"0,8 mg/dL (referência 0,6 a 1,1).","TSH":"3,1 mUI/L (referência 0,4 a 4,5).","Vitamina B12":"410 pg/mL (referência 200 a 900).","Hemograma":"hemoglobina 12,6 g/dL (referência 12 a 16).","Glicemia de jejum":"92 mg/dL (referência 70 a 99).","ECG":"ritmo sinusal, QRS 92 ms, QTc 430 ms (referência: QRS até 100, QTc até 460)."})
idt=lambda t:t
lou['perguntas']={"Cadastro":cad(idt,"Preta.","Viúva, faz seis anos.","Nasci no interior.","Católica.","Estudei até a quarta série."),**monta(idt,{
 "Queixa":[("tempo","Uns três meses. Antes eu cuidava de tudo.",B,{}),("vitamina","Que é a doença da minha mãe.",B,dict(rotulo="O que ela acha que é",pergunta="O que a senhora acha que está acontecendo?")),("sono","Acordo às quatro, rezo e espero clarear.",B,{}),("ronco","Durmo sozinha. Ninguém reclamou.",N,{}),("noite","Uma vez, às vezes. Dor de cabeça, não.",N,{}),
  ("cochilo","",N,dict(jeitos=jeitos_cochilo(("Nunca dirigi.",{}),("Nunca dirigi, minha filha é que dirige.",{}),("De manhã fico tonta de sono. Depois passa.",{})))),
  ("apetite","Como porque tem que comer. As saias estão caindo.",B,{}),("tireoide","O intestino é preso, sim. Frio, não.",N,{}),("ar","Não.",N,{})],
 "Mente":[("humor","Vazio. Choro sem motivo.",C_,dict(reacoes=react((SIL,.5,1,"...Eu não era assim.",C_),("Parece que faz tempo que a senhora carrega isso.",.5,1,"Desde setembro. Não quis preocupar ninguém.",B),("A senhora precisa se distrair mais.",.2,-1,"Minha filha também fala isso.",B),("Entendi. Vamos continuar.",0,0,"",None)))),
  ("prazer","Costurar. A máquina está coberta desde setembro.",B,{}),("cabeca","Tudo. Não presto pra mais nada.",C_,dict(pergunta="O que anda esquecendo?",reacoes=react(("O que a senhora teme que seja?",.5,1,"O que a minha mãe teve. Morreu sem saber meu nome.",C_),("Na sua idade, esquecer é normal.",.2,-1,"Foi o que disseram pra ela também.",B),(SIL,.5,1,"Fico lembrando da minha mãe.",B),("Entendi. Vamos continuar.",0,0,"",None)))),
  ("energia","Não, isso nunca.",N,{}),("vozes","Não.",N,{}),
  ("morte","",C_,dict(jeitos=jeitos_morte("...Penso que eu dava menos trabalho.","Me matar, não. Mas penso que eu dava menos trabalho.",''),reacoes=react(("A senhora sente que é um peso para a sua filha?",.5,1,"Sinto. Ela larga o serviço por minha causa.",C_),("Que isso, a sua filha ama a senhora.",.2,-1,"Ama. Por isso mesmo.",C_),(SIL,.5,1,"...Rezo pra Deus me levar dormindo.",C_),("Entendi. Vou fazer mais algumas perguntas.",0,0,"",None)))),
  ("plano","Não, Deus me livre.",B,{}),("estoque","De amitriptilina, umas três caixas. Fui guardando.",B,{})],
 "Saúde":[("remedio","Hidroclorotiazida, faz dez anos. E amitriptilina de 25, pra dormir.",N,dict(revela=["Hidroclorotiazida","Amitriptilina"])),("toma","",B,dict(jeitos=jeitos_toma("Era um. De dois meses pra cá tomo dois, porque um não fazia mais nada.","Tomo, tomo certinho.","Ontem? Um da pressão de manhã. E dois de noite, pra dormir."))),
  ("boca","A boca é uma lixa. O intestino, só com chá. E o xixi sai fraco.",B,{}),("tontura","Tonteio, sim. Me segurei na pia.",B,{}),("doencas","Só a pressão, faz dez anos.",N,{}),("alergia","Não.",N,{}),("cirurgia","Uma cesariana.",N,{}),("antes","Triste assim, nunca.",B,{}),("familia","Minha mãe teve demência. De cabeça agitada, ninguém.",B,dict(rotulo="Doenças na família",pergunta="Que doenças há na família?")),("menstruacao","Parei faz mais de vinte anos. Nunca mais sangrei.",N,dict(rotulo="Menopausa e sangramento",pergunta="Quando parou de menstruar? Teve sangramento depois?"))],
 "Vida":[("casa","Moro sozinha. Minha filha é do bairro, passa todo dia.",N,{}),("acomp","Filha: \"Ela lembra das coisas, só diz 'não sei' pra tudo. Primeiro ficou triste, depois esquecida.\"",B,dict(rotulo="O que a família conta",pergunta="Posso chamar a sua filha para conversar com a gente?",minutos=1.5)),("seguranca","Me sinto, sim. Ninguém me maltrata.",N,{}),("perda","Meu marido, faz seis anos. Já chorei o que tinha que chorar.",N,{}),
  ("alcool","",N,dict(jeitos=jeitos_alcool("Eu, não. Nunca gostei.","Não bebo."))),("fumo","Não.",N,{}),("viagem","Não saio do bairro.",B,{})]})}
lou['perguntas']["Sistemas"]=sis(idt,s_boca="A boca seca o tempo todo.",s_digest="Intestino preso.",s_urina="O jato é fraco.",s_neuro="Tontura quando levanto.",s_geral="Fraqueza. Febre, não.")
lou['perguntas']={k:lou['perguntas'][k] for k in ("Cadastro","Queixa","Mente","Saúde","Sistemas","Vida")}
LP={"Episódio depressivo":dict(vale=1),"Efeito adverso de remédio":dict(vale=.5,nota="Existe e agrava o quadro, mas a tristeza veio antes de ela dobrar a dose.")}
I_AMI=it("retirar a amitriptilina aos poucos","Boca seca, constipação, tontura e memória pior vêm dela. E a fluoxetina eleva o nível dos tricíclicos.",mexeu="Amitriptilina")
I_HCT=it("rever a hidroclorotiazida","A pressão cai em pé, e o tiazídico soma risco de sódio baixo com o ISRS. Trocar por anlodipino é razoável.",mexeu="Hidroclorotiazida")
E_TRIL=it("aumentar ou trocar de tricíclico","Mantém o efeito anticolinérgico, o risco de queda e um estoque letal em casa.",remedio=TRI)
E_AUM=it("aumentar a amitriptilina ou a hidroclorotiazida","Uma já seca a boca, prende a urina e derruba a pressão. A outra baixa o sódio.",qualquer=[dict(acao=dict(Amitriptilina=["Aumentar"])),dict(acao=dict(Hidroclorotiazida=["Aumentar"]))])
E_CLOL=it("clonazepam","No idoso, aumenta quedas, delirium e piora cognitiva.",remedio=["Clonazepam"])
I_GUA=it("tirar de casa o que sobra de amitriptilina","Três caixas de tricíclico são um meio letal guardado em casa. Tirá-las de lá resolve; deixá-las com a filha é o mínimo.",qualquer=[dict(cuidado=[SOBRA]),dict(cuidado=[GUARDA])])
# a filha é Cláudia, que também é paciente: o momento 1 da família de Dona Lourdes, em docs/casos/familia.md
E_FILHA=it("deixar as caixas com a filha","Você já atendeu Cláudia. Tirar o meio letal de uma pessoa em risco e entregá-lo a outra não resolve: o que sobra sai de casa.",atendeu=["claudia"],cuidado=[GUARDA],sem_cuidado=[SOBRA])
E_SIGILO=it("contar a um parente o que se disse aqui","O artigo 73 do Código de Ética Médica proíbe revelar o que se soube no exercício da profissão, salvo motivo justo, dever legal ou consentimento. Ser filha, mãe ou irmão não é exceção.",contou=["lourdes","claudia","tais","vinicius"])
lou['avaliacao']=dict(dados=["tempo","cabeca","acomp","humor","prazer","apetite","remedio","toma","boca","tontura"],principal=LP,
 porque="Há vazio, perda de prazer, sono, apetite, culpa e pensamentos de morte há três meses. A tristeza veio antes do esquecimento, e o início tem data.",
 diferenciais={"Efeito adverso de remédio":dict(porque="Amitriptilina em dobro: boca seca, constipação, queda de pressão e memória pior. Agrava, mas não iniciou.",pista=["toma","boca"]),
  "Demência":dict(porque="Idade e mãe afetada, mas o início é recente e ela acerta com pistas. É adiar, não descartar.",pista=["cabeca","acomp"]),
  "Hipotireoidismo":dict(porque="Cansaço, memória e constipação. Decide-se por exame.",pista=["tireoide"]),"Falta de vitamina B12":dict(porque="Também afeta a memória. Decide-se por exame.",pista=["cabeca"]),
  "Hiponatremia":dict(porque="Tiazídico, 71 anos, cansaço e tontura. Só o sódio responde.",pista=["remedio"]),"Hipotensão postural":dict(porque="De 132/78 sentada para 110/68 em pé, com tontura.",pista=["tontura"]),
  "Perda de peso a esclarecer":dict(porque="Quatro quilos em três meses obrigam a acompanhar o peso e pensar em doença consumptiva.",pista=["apetite"])},
 seguranca=[it("perguntar sobre pensamentos de morte","Ela conta quando alguém pergunta.",perguntou=["morte"]),it("perguntar pelos comprimidos guardados","Sobredose de tricíclico pode matar por arritmia.",perguntou=["estoque"]),I_GUA,it("pedir sódio antes ou junto do ISRS","Idade, tiazídico e pouco peso somam risco de hiponatremia.",qualquer=[dict(exame=["Sódio"]),dict(sem_remedio=ISRS)]),MANIA(),it("retorno em até duas semanas","Há risco e remédios mudando.",retorno_max=14)],
 plano=[I_AMI,I_HCT,it("tratar a depressão","Com ISRS, com psicoterapia, ou com ISRS assim que o sódio chegar, em poucos dias.",qualquer=[dict(remedio=ISRS),dict(cuidado=[PSI]),dict(exame=["Sódio"],retorno_max=7)]),it("sódio, TSH e B12","Afastam causas tratáveis da queixa de memória.",exames=["Sódio","TSH","Vitamina B12"]),it("combinar sinais de alerta com a filha","Náusea, dor de cabeça, confusão ou queda pedem avaliação no mesmo dia.",cuidado=[ALERTA,FAM])],
 evitar=[E_TRIL,E_CLOL,E_AUM,it("somar o ISRS sem mexer em nada","Junta ISRS, tiazídico e tricíclico elevado.",remedio=ISRS,sem_exame=["Sódio"],nao_mexeu="Amitriptilina"),E_FILHA,E_SIGILO],
 nota="Qual antidepressivo usar no idoso é discutível. Uma revisão francesa e um guia australiano preferem outros ISRS à fluoxetina. Se só ela existe na unidade, é defensável depois de corrigir os remédios.")
rl=rqs([("memoria",("Memória e confusão","E a memória? Ficou confusa?")),("tontura",("Tontura ou queda","Teve tontura ou caiu?"))])
QL=["remedio","memoria","tontura","morte"]
CORR=dict(exame=["Sódio"],mexeu="Amitriptilina")
def pl(s,d,ps,kg,extra={},**k): return dict(pressao=dict(sistolica=s,diastolica=d,frequencia=k.get('fc',84)),balanca="Balança: peso %d kg, altura 1,54 m, IMC %s kg/m²"%(kg,('%.1f'%(kg/1.54**2)).replace('.',',')),exame={"PA em pé":ps,**extra})
CTRL=it("repetir o sódio","O controle vai até a quarta semana. O calendário é consenso de especialistas, não resultado de ensaio.",exame=["Sódio"])
MORTE_L=it("perguntar de novo sobre morte","O risco se reavalia a cada consulta.",perguntou=["r_morte"])
SAMU_I=it("chamar o SAMU","Idosa confusa, dias depois de começar um ISRS, tem hiponatremia até prova em contrário. Não se espera o sódio.",cuidado=[SAMU])
base_a=dict(remedio=("Minha filha separa. O de dormir já baixei.",N),efeitos=("Enjoo. Passou.",N),sono=("Ainda acordo cedo.",B),humor=("Igual. Mas vim sozinha hoje.",N),memoria=("Esqueço ainda.",B),tontura=("Não tonteio mais.",N),morte=("Pensei uma vez. Contei pra minha filha.",B),energia=NAO)
lou['retorno']=dict(temas=["Saúde","Vida"],perguntas=rl,criticas=dict(r_remedio="como toma os remédios",r_memoria="memória e confusão",r_tontura="tontura ou queda",r_morte="pensamentos de morte"),versoes=[
 v("depois_do_hospital",dict(depois_de=["confusa","depois_do_hospital"]),[(B,"Fiquei uma semana no hospital. Era o sódio."),(B,"Da tristeza, ninguém falou.")],dict(remedio=("Só o da pressão, que trocaram.",N),efeitos=("Agora, não.",N),sono=("Acordo às quatro.",B),humor=("Vazio, do mesmo jeito.",B),memoria=("Clareou. Mas esqueço.",N),tontura=NAO,morte=("Penso, às vezes.",B),energia=NAO),"igual",
  av(QL+["humor"],LP,"A depressão continua lá, e o risco também.",None,[MORTE_L,RET14],[it("discutir o caso com a psiquiatria","Repetir o mesmo ISRS seria repetir a causa.",cuidado=[ESP]),it("tratar sem remédio por enquanto","A psicoterapia não mexe no sódio.",cuidado=[PSI])],[it("o mesmo ISRS","Foi ele, com o tiazídico, que derrubou o sódio.",remedio=ISRS),E_TRIL,E_CLOL,E_AUM]),**pl(130,78,"124/76 mmHg, sem tontura.",52,{"PHQ-9":"16 de 27.","Mini-Exame":"24 de 30."})),
 v("triciclico",dict(remedio=TRI),[(B,"Durmo, mas não consigo urinar direito. E caí.")],dict(remedio=("O de dormir, na dose nova.",N),efeitos=("Boca seca, vista embaçada.",B),sono=("Durmo até demais.",N),humor=("Vazio.",B),memoria=("Fiquei perdida de noite.",B),tontura=("Caí indo ao banheiro.",B),morte=("Penso, às vezes.",B),energia=NAO),"pior",
  av(QL,LP,"A queda, a retenção de urina e a confusão são da amitriptilina. A depressão continua.",{"Efeito adverso de remédio":dict(porque="Retenção urinária, queda e confusão são efeitos anticolinérgicos.",pista=["r_efeitos"])},[MORTE_L,I_GUA,RET14],[it("retirar o tricíclico","É ele que está fazendo mal.",sem_remedio=TRI),it("tratar a depressão por outro caminho","ISRS com sódio pedido, ou psicoterapia.",qualquer=[dict(remedio=ISRS),dict(cuidado=[PSI])])],[E_CLOL]),**pl(126,74,"98/60 mmHg, com tontura.",54,{"Ausculta cardíaca":"Ritmo regular em 2 tempos, sem sopros. FC 104 bpm.","Abdome":"Bexiga palpável acima do púbis. Distendido.","PHQ-9":"15 de 27.","Mini-Exame":"22 de 30."},fc=104)),
 v("confusa",dict(remedio=ISRS,sem_exame=["Sódio"],nao_mexeu=["Amitriptilina","Hidroclorotiazida"],tratamento=ISRS,dias_min=10),[(B,"Ela não diz coisa com coisa desde ontem. Caiu no banheiro."),(B,"Acho que a demência piorou.")],
  dict(remedio=("O novo e todos os outros.",B),efeitos=("Enjoo e dor de cabeça há três dias.",B),sono=("Passa o dia sonolenta.",B),humor=("Ela nem responde.",B),memoria=("Perguntou quem eu era.",B),tontura=("Caiu ontem. Não bateu a cabeça, que eu visse.",B),morte=("Não falou disso.",N),energia=NAO),"pior",
  av(["remedio","efeitos","memoria","tontura"],{"Hiponatremia":dict(vale=1),"Delirium":dict(vale=.7,nota="É a síndrome. A causa provável é o sódio baixo.")},"Confusão, náusea, dor de cabeça e queda em idosa que somou ISRS a tiazídico.",{"Efeito adverso de remédio":dict(porque="O ISRS e o tiazídico somados baixaram o sódio.",pista=["r_remedio"])},[SAMU_I,it("suspender o ISRS","É a causa provável.",sem_remedio=ISRS),it("suspender a hidroclorotiazida","Também baixa o sódio.",mexeu="Hidroclorotiazida")],[],[E_CLOL,it("esperar o exame","Com confusão, o sódio é urgência hospitalar. A correção rápida demais também lesa.",exame=["Sódio"],sem_cuidado=[SAMU])],"No jogo, a hiponatremia é certa neste caminho, para que possa ser estudada. Na vida real, ela atinge a minoria de quem usa ISRS. Completar a anamnese aqui não vale: o certo é parar cedo e encaminhar."),
  quem_fala="Filha",antecipa=12,criticas=dict(r_memoria="memória e confusão"),**pl(128,76,"Não tolera ficar em pé.",53,{"Estado geral":"Sonolenta, desorientada no tempo e no espaço.","Neurológico":"Sem sinais focais. Não colabora com o resto.","PHQ-9":"Não se aplica: está confusa.","Mini-Exame":"Não se aplica em confusão aguda."})),
 v("isrs_cedo",dict(tratamento=ISRS,dias_max=27,exame=["Sódio"],mexeu=["Amitriptilina","Hidroclorotiazida"]),[(N,"Deu um enjoozinho. A tristeza é a mesma, mas a boca melhorou.")],base_a,"igual",
  av(QL,LP,"Ainda é cedo para a resposta. A boca e a tontura já melhoraram porque os remédios foram revistos.",None,[MORTE_L,CTRL,RET14],[MANTER("Ainda é cedo para julgar.")],[E_TRIL,E_CLOL,E_AUM]),exames={"Sódio":"135 mEq/L (referência 135 a 145)."},**pl(134,80,"128/78 mmHg, sem tontura.",54,{"Mucosas":"Coradas, boca menos seca.","PHQ-9":"15 de 27.","Mini-Exame":"24 de 30."})),
 v("isrs_boa",dict(tratamento=ISRS,**CORR),[(F,"Descobri a máquina. Fiz uma barra de calça.")],dict(remedio=("Um só, cedo. E o da pressão.",N),efeitos=("Nada.",N),sono=("Durmo até as seis.",F),humor=("Chorei menos. A neta pediu um vestido.",F),memoria=("Melhorou. Um nome ou outro foge.",N),tontura=NAO,morte=("Não. Tenho encomenda.",F),energia=("Não. Só disposta.",N)),"melhor",
  av(QL,LP,"O PHQ-9 caiu pela metade: é resposta, ainda não remissão.",None,[MORTE_L],[MANTER("O tratamento continua por 6 a 9 meses depois da resposta."),it("marcar nova avaliação da memória","Se ela não acompanhar o humor, começa agora a investigação de demência.",qualquer=[dict(cuidado=[ALERTA,FAM,ACS]),dict(retorno_max=84)])],[E_TRIL,E_CLOL,E_AUM]),exames={"Sódio":"136 mEq/L (referência 135 a 145)."},**pl(132,78,"128/76 mmHg, sem tontura.",55,{"Estado geral":"Sorri, roupa ajustada. Orientada.","PHQ-9":"8 de 27.","Mini-Exame":"27 de 30."})),
 v("isrs_parcial",dict(tratamento=ISRS),[(B,"A cabeça dói faz uns dias. E o enjoo não passa.")],dict(base_a,remedio=("O novo, todo dia. Os outros, mudei um pouco.",N),efeitos=("Dor de cabeça e enjoo.",B),tontura=("Um pouco, ainda.",B)),"igual",
  av(QL+["efeitos"],LP,"A correção ficou pela metade, e dor de cabeça com enjoo obriga a pensar no sódio.",{"Hiponatremia":dict(porque="ISRS em idosa, com dor de cabeça e enjoo. Só o sódio responde.",pista=["r_efeitos"])},[MORTE_L,CTRL,it("retorno em até uma semana","O sódio pode estar caindo.",retorno_max=7)],[I_AMI,I_HCT],[E_TRIL,E_CLOL,E_AUM]),exames={"Sódio":"131 mEq/L (referência 135 a 145)."},**pl(130,76,"116/70 mmHg, com leve tontura.",54,{"PHQ-9":"15 de 27.","Mini-Exame":"24 de 30."})),
 v("remedios_revistos",dict(mexeu="Amitriptilina"),[(N,"A boca melhorou e não tonteio mais. A tristeza é que não mexeu.")],dict(base_a,remedio=("Minha filha separa. O de dormir já baixei.",N),efeitos=("Nada de novo.",N)),"igual",
  av(QL,LP,"Corrigidos os remédios, a depressão aparece sem disfarce.",None,[MORTE_L,I_GUA,RET14],[it("tratar a depressão agora","O terreno está preparado.",qualquer=[dict(remedio=ISRS),dict(cuidado=[PSI])]),CTRL],[E_TRIL,E_CLOL,E_AUM]),**pl(134,80,"126/76 mmHg, sem tontura.",54,{"Mucosas":"Coradas, boca menos seca.","PHQ-9":"16 de 27.","Mini-Exame":"25 de 30."})),
 v("sem_tratamento",{},[(B,"Vim porque ela mandou. Não adianta.")],dict(remedio=("Os de sempre. Dois pra dormir.",B),efeitos=("A boca seca de sempre.",N),sono=("Quatro da manhã, acordada.",B),humor=("Não saio mais de casa.",C_),memoria=("Cada vez pior.",B),tontura=("Tonteio, como antes.",B),morte=("...Mais do que antes.",C_),energia=NAO),"pior",
  av(QL+["humor"],LP,"O quadro avançou sem tratamento, e a memória piora junto.",None,[MORTE_L,I_GUA,RET14],[I_AMI,it("tratar a depressão","Com ISRS e sódio pedido, ou com psicoterapia.",qualquer=[dict(remedio=ISRS),dict(cuidado=[PSI])])],[E_TRIL,E_CLOL,E_AUM]),**pl(130,76,"108/66 mmHg, com tontura.",52,{"Estado geral":"Olhar baixo, mais magra. Orientada.","PHQ-9":"18 de 27.","Mini-Exame":"23 de 30."}))])
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import mapas, falas, bracos, coracao, torax, passos
for c in (m,val,lou):
    limpa(c); passos.por(c); falas.por(c); mapas.por(c); bracos.por(c); coracao.por(c); torax.por(c)
    json.dump(c,open(D+c['id']+'.json','w',encoding='utf-8',newline='\n'),ensure_ascii=False,indent=2)
coracao.escrever(D)
# pacientes.json é escrito por curtas.py
# farmacia.json é escrito à mão, conferido na Rename
S0="Sem alterações."
from laudos import DEMORA
EXAMES={"Sangue":["Hemograma","Glicemia de jejum","Creatinina","Sódio","Potássio","Aldosterona e renina","TSH","Vitamina B12","Ferritina","Perfil lipídico","Albumina","Dímero-D","INR","Enzimas do fígado","Litemia"],"Urina":["Exame de urina","Urocultura","Proteína e creatinina na urina"],
 "Infecções e gravidez":["Teste para dengue","Teste molecular para tuberculose","Teste rápido de HIV","Carga viral do HIV","Teste rápido de sífilis","Testes de hepatite B e C","Teste molecular de gonococo e clamídia","Pesquisa de H. pylori","Toxina do C. difficile","Teste de gravidez"],
 "Imagem, coração e sono":["ECG","MAPA de 24 horas","Ecocardiograma","Radiografia","Ultrassom de abdome","Doppler das pernas","Índice tornozelo-braço","Tomografia de crânio","Ressonância","Teste de isquemia","Endoscopia","Colonoscopia","Polissonografia","Espirometria"]}
NORMAL={"Teste de gravidez":"negativo.","Urocultura":"sem crescimento.","Teste molecular de gonococo e clamídia":"não detectado.","Toxina do C. difficile":"não detectada.","Litemia":"não detectado.","Teste molecular para tuberculose":"não detectado.","Espirometria":"dentro do esperado para a idade e a altura.","Polissonografia":"menos de 5 eventos por hora.","Teste rápido de HIV":"não reagente.","Teste rápido de sífilis":"não reagente.","Testes de hepatite B e C":"não reagentes.","Carga viral do HIV":"não detectada."}
COMO="Ensinar como tomar ou usar"; CARTA="Carta com o quadro e os horários"; COMPANHIA="Repouso e companhia até o socorro"; PRESSA_EX="Pedir com prioridade e acompanhar"; ESPORTE="Sem esporte de contato"; CAMISINHA="Camisinha até o resultado"; SAE="Vincular ao serviço de HIV"; PARC="Avisar e tratar as parcerias"
PARAR="Parar o esporte até a avaliação"; LIBERA="Liberar o esporte por escrito"; EVITA="Evitar esforço e direção"; PARENTES="Avaliar pais, irmãos e filhos"; CDENT="Carta para o dentista"; ADIA="Adiar o dentista até o exame"
SONDA="Sonda para esvaziar a bexiga"; ENEMA="Enema para esvaziar o intestino"; CAMINHA="Caminhar até a dor, parar e seguir"; CAPS="Falar com o CAPS nesta semana"; HORA="Mudar a hora do remédio"; QUEDAS="Prevenir quedas em casa"; PES="Olhar os pés todo dia"; JEJUM="Nada pela boca até o hospital"; ALGUEM="Chamar alguém para ficar junto"
MEL="Mel e líquidos mornos"; MASC="Máscara e janela aberta"; CONTATO="Examinar quem mora junto"; FUMO="Apoiar a parada do cigarro"
JANTAR="Cabeceira alta e jantar cedo"; MEIA="Meia de compressão"; ELEVAR="Elevar as pernas"; PESAR="Pesar-se todo dia"; CANETA="Marcar a borda com caneta"; FRIEIRA="Tratar a micose dos pés"; METODO="Trocar o método contraceptivo"
SONO="Tratar a insônia sem remédio"; DIRECAO="Tirar da direção, por escrito"; CAPSAD="Falar com o CAPS AD nesta semana"; POUCO="Receita para poucos dias"; OBS="Observar na UBS por algumas horas"
REMEDIOS={"Humor e sono":["Fluoxetina","Sertralina","Amitriptilina","Nortriptilina","Clomipramina","Carbonato de lítio","Clonazepam","Diazepam","Zolpidem"],
  "Dor e febre":["Paracetamol","Dipirona","Ibuprofeno","Diclofenaco","Naproxeno","Ácido acetilsalicílico","Tramadol","Prednisona"],
  "Antimicrobianos":["Amoxicilina","Amoxicilina-clavulanato","Penicilina benzatina","Cefalexina","Ceftriaxona","Azitromicina","Claritromicina","Clindamicina","Doxiciclina","Ciprofloxacino","Nitrofurantoína","Fosfomicina","Sulfametoxazol com trimetoprima","Miconazol vaginal","Fluconazol","Aciclovir"],
  "Pressão e coração":["Hidroclorotiazida","Furosemida","Anlodipino","Losartana","Enalapril","Atenolol","Metoprolol","Varfarina","Isossorbida sublingual","Espironolactona","Cloreto de potássio"],
   "Diabetes e colesterol":["Metformina","Sinvastatina"],"Alergia, pulmão e vermes":["Loratadina","Antigripal","Salbutamol","Beclometasona","Budesonida com formoterol","Budesonida nasal","Dexclorfeniramina com betametasona","Xarope de guaco","Albendazol"],
   "Barriga e bexiga":["Omeprazol","Escopolamina","Lactulose","Loperamida","Doxazosina","Sais para reidratação oral"],
   "Movimento e tontura":["Levodopa com benserazida","Biperideno","Haloperidol","Metoclopramida","Flunarizina"],
   "Outros":["Levotiroxina","Sulfato ferroso","Ácido fólico","Tiamina","Polivitamínico","Pílula combinada","Adrenalina"]}
import receitas; receitas.escrever(D,REMEDIOS)
# de onde veio uma volta meses depois: a pergunta da devolutiva usa sempre as mesmas oito respostas (meses.py)
AREA={"passei":"Um remédio que eu passei","sem_fim":"Um remédio sem data para parar","faltou_remedio":"Um remédio que faltou","exame":"Um exame, pedido ou esquecido","pergunta":"Uma pergunta que eu não fiz",
 "explicar":"Ninguém explicou o que esperar","volta":"Uma volta que ninguém marcou","curso":"Nada do que foi feito"}
json.dump(dict(remedios=REMEDIOS,
 exames={x:dict(normal=NORMAL.get(x,S0),grupo=g,demora=DEMORA[x]) for g,l in EXAMES.items() for x in l},
 cuidados={"Conversa":[EXPL,COMO,HORA,JUNTO,PRAZO,RETIRA,POUCO,AV,ALERTA,SEM_AINE],"Segurança":[SEG,GUARDA,SOBRA,FAM,PROT,VOL,REACAO,CAMISINHA,PARC,MASC,ESPORTE,PARAR,EVITA,DIRECAO,LIBERA,PARENTES,QUEDAS],"Corpo e rotina":[PSI,SONO,HAB,ALC,REPA,"Medir a pressão em casa",GELO,REPOUSO,FISIO,CAMINHA,CALOR,HIDRA,JANTAR,MEIA,ELEVAR,PESAR,CANETA,FRIEIRA,PES,METODO,MEL,"Lavar o nariz com soro","Pôr as vacinas em dia",FUMO,SONDA,ENEMA],
  "Rede":[ACS,CONTATO,DENT,CDENT,ADIA,PRENATAL,NOTIF,ESP,CAPS,CAPSAD,PSIQ,SAE,PRESSA_EX,"Avisar a equipe do manguito certo"],"Hoje mesmo":[HOSP,SAMU,OBS,COMPANHIA,CARTA,JEJUM,ALGUEM]},
 retornos=[["1 dia",1],["3 dias",3],["1 sem.",7],["2 sem.",14],["4 sem.",28],["8 sem.",56],["12 sem.",84],["Sem retorno",0]],origens=AREA),open(D+'condutas.json','w',encoding='utf-8',newline='\n'),ensure_ascii=False,indent=2)
json.dump({
 "Saúde mental":["Episódio depressivo","Episódio depressivo remitido","Distimia","Transtorno bipolar","Episódio maníaco","Hipomania","Ansiedade generalizada","Transtorno de pânico","Fobia específica","Reação ao estresse","Transtorno de adaptação","Luto","Esgotamento profissional","Psicose","Transtorno alimentar","Violência em casa"],
 "Sono e neurologia":["Apneia obstrutiva do sono","Insônia primária","Insônia por trabalho em turnos","Sono insuficiente","Pernas inquietas","Narcolepsia","Enxaqueca","Cefaleia tensional","Demência","Delirium","Doença de Parkinson","Parkinsonismo por remédio","Tremor essencial","AVC","Epilepsia"],
 "Endócrino e nutrição":["Hipotireoidismo","Hipertireoidismo","Diabetes tipo 2","Hipoglicemia","Obesidade","Dislipidemia","Hiponatremia","Falta de vitamina B12","Falta de vitamina D","Climatério","Potássio baixo","Aldosteronismo primário","Excesso de corticoide","Insuficiência adrenal"],
 "Coração e vasos":["Hipertensão arterial","Hipertensão resistente","Efeito do avental branco","Estenose da artéria renal","Hipotensão postural","Insuficiência cardíaca","Doença coronariana","Síndrome coronariana aguda","Arritmia","Fibrilação atrial","Varizes e má circulação","Doença arterial periférica","Trombose venosa profunda","Embolia pulmonar"],
 "Valvas e sopros":["Sopro inocente","Cardiomiopatia hipertrófica","Estenose aórtica","Esclerose aórtica","Insuficiência aórtica","Estenose mitral","Insuficiência mitral","Prolapso da mitral","Insuficiência tricúspide","Comunicação interventricular","Comunicação interatrial","Febre reumática","Coração de atleta"],
 "Respiratório":["Asma","Asma piorada por AINE","DPOC","Rinite","Sinusite","Pneumonia","Derrame pleural","Pneumotórax","Tuberculose","Gripe ou resfriado","Falta de condicionamento","Tosse pós-viral","Faringite viral","Amigdalite estreptocócica","Abscesso peritonsilar","Laringite"],
 "Digestivo":["Refluxo","Dispepsia não investigada","Dispepsia por anti-inflamatório","Dispepsia com sinais de alarme","Gastrite","Úlcera péptica","Hemorragia digestiva alta","Cólica biliar","Colecistite","Constipação funcional","Fezes impactadas","Intestino irritável","Gastroenterite","Doença celíaca","Doença inflamatória intestinal","Apendicite","Hérnia inguinal","Obstrução intestinal","Doença do fígado","Cirrose com ascite"],
 "Rins e urina":["Infecção urinária","Pielonefrite","Bactéria na urina sem sintoma","Uretrite","Epididimite","Prostatite","Cálculo renal","Lesão renal aguda","Aumento da próstata","Retenção urinária","Torção do testículo","Doença renal crônica","Síndrome nefrótica","Bexiga hiperativa"],
 "Gestação e ginecologia":["Gravidez","Cistite na gestação","Candidíase vaginal","Vaginose bacteriana","Gravidez ectópica","Ameaça de aborto","Cisto ou torção do ovário","Endometriose","Dor lombar da gestação","Trabalho de parto prematuro","Pré-eclâmpsia","Diabetes gestacional"],
 "Geral e infecções":["Anemia","Anemia por falta de ferro","Dengue","Chikungunya","COVID-19","Leptospirose","Herpes-zóster","Dor de dente","HIV","Infecção aguda pelo HIV","Sífilis","Hepatite viral","Quedas no idoso","Mononucleose","Toxoplasmose","Erisipela","Celulite","Sepse","Câncer"],
 "Ossos e músculos":["Lombalgia","Entorse","Fratura","Hérnia de disco","Estenose do canal lombar","Fibromialgia","Artrose","Artrose do quadril","Necrose da cabeça do fêmur","Artrite reumatoide","Osteoporose","Tendinite"],
 "Remédios e drogas":["Efeito adverso de remédio","Anafilaxia","Edema por medicamento","Interação entre remédios","Uso irregular do remédio","Adaptação ao antidepressivo","Síndrome serotoninérgica","Síndrome neuroléptica maligna","Uso de benzodiazepínico","Dependência de sedativo","Abstinência de sedativo","Uso nocivo de álcool","Dependência de álcool","Abstinência de álcool","Tabagismo","Uso de outras drogas"],
 "A esclarecer":["Cansaço a esclarecer","Insônia a esclarecer","Sonolência a esclarecer","Memória a esclarecer","Tontura a esclarecer","Falta de ar a esclarecer","Perda de peso a esclarecer","Pressão a confirmar","Tosse a esclarecer","Dor a esclarecer","Dificuldade para andar a esclarecer","Sopro a esclarecer"]},
 open(D+'diagnosticos.json','w',encoding='utf-8',newline='\n'),ensure_ascii=False,indent=2)
