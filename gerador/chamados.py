# Quem voltou antes porque um resultado chegou e você mandou chamar. Ainda dá tempo: é a primeira consulta outra vez, agora com a folha na mão.
# A avaliação é a da chegada, sem o que era para perguntar naquele dia e sem o exame que já veio.
import json
N='neutro';B='baixo';C_='choro';F='sorriso'
HO=["Chamar o SAMU agora","Enviar ao hospital hoje"]
# pessoa: (versão que esta evita, exames que chamam, até quantos dias, falas, respostas, por quê, extra)
CHAMADOS={
"osvaldo":("rim",["Creatinina"],11,[(N,"Vim no fim do plantão. Que história é essa de rim?"),(N,"Nunca tive nada no rim.")],
 dict(dor=("Com o diclofenaco, não dói.",N),tomou=("Os da pressão e o diclofenaco. Três por dia.",N),novo=("Só a perna inchada.",N),urina=("Um pouco menos, acho.",N)),
 "A creatinina de 1,5 mostra que o rim já sentiu. Tirado o diclofenaco agora, a tendência é voltar em dias.",dict(quando=dict(nao_mexeu="Diclofenaco"))),
"neide":("desmaiou",["Hemograma"],5,[(B,"Uma moça do posto foi me buscar. Vim segurando no muro."),(B,"Continua preto.")],
 dict(dor=("A costa? Nem lembro mais dela.",B),tomou=("O que você passou. E o diclofenaco que sobrou.",N),novo=("Tontura até sentada.",B),fezes=("Pretas. Quatro vezes hoje.",B)),
 "A hemoglobina de 8,2 ainda esconde parte da perda, porque o sangue demora a se diluir. Ela sangra agora, com a pressão no limite.",dict(pressao=(92,56,120))),
"nilton":("fraco",["ECG"],4,[(N,"Voltou ontem, no ônibus. Vim parando nos bancos da praça."),(N,"É da gastrite?")],
 dict(queima=("Vem e vai. Agora está vindo mais do que indo.",B),tomou=("Sal de fruta.",N),novo=("Suor frio, de novo.",B)),
 "Onda Q larga em D3 e aVF, em quem tem diabetes e um aperto que sobe ao queixo. O papel mostra um pedaço da parede de baixo que já sofreu, e a dor diz que outro ainda corre risco.",{}),
"luana":("pulmao",["Dímero-D"],5,[(B,"Vim mancando. É grave?"),(N,"Hoje ela não coube na calça.")],
 dict(inchaco=("Mais. Agora é até o joelho.",B),tomou=("A pílula. E deixei a perna para cima.",N),novo=("Falta de ar, não. Por enquanto.",N)),
 "Com três pontos no Wells, o dímero-D não era necessário: alto, ele só repete o que a perna já dizia. O pulmão continua limpo, e é agora que se trata.",{}),
"thiago":("disseram_que_era_treino",["ECG","Ecocardiograma"],20,[(N,"A moça ligou e disse para eu não jogar. Por quê?"),(N,"O time está lá fora, me esperando.")],
 dict(passou=("Nada. Faltei no jogo de ontem por causa da ligação.",N),esforco=("Só subi a escada. O coração deu uns socos.",N),novo=("Não.",N)),
 "Voltagem alta, onda Q funda e fina, T para baixo: o eletrocardiograma de quem tem o músculo grosso. Com um tio morto aos 34 jogando bola, o esporte para hoje.",{}),
"arlindo":("nitrato",["Ecocardiograma"],20,[(N,"Vim devagar. Em cinco prestações."),(N,"Achei que era para mais tarde, esse exame.")],
 dict(passou=("Quase caí ontem. Segurei no portão.",B),esforco=("Pior. Paro antes da ladeira.",B),novo=("O aperto vem mais cedo.",B)),
 "Uma abertura de 0,7 cm², com aperto e queda. A valva tem conserto, e o prazo se mede em semanas.",{}),
"ivanilda":("fala_enrolada",["ECG","Ecocardiograma"],20,[(B,"Deixei os meninos com a vizinha. O que deu no coração?"),(B,"Dormi sentada.")],
 dict(passou=("Tossi a noite toda.",B),esforco=("Não terminei o corredor. Sentei no balde.",B),novo=("O passarinho não para mais.",B)),
 "Sem onda P e com o ritmo solto, o átrio só treme. Atrás de uma mitral estreita, sangue parado vira coágulo, e o anticoagulante não espera.",{}),
"celio":("internou",["Radiografia"],5,[(B,"Vim de carona no caminhão da obra. Não deu para subir no ônibus."),(B,"Quarenta de febre essa noite.")],
 dict(tosse=("Igual. Dói mais do lado.",B),tomou=("O xarope. E dipirona.",N),novo=("Falta ar para falar comprido.",B)),
 "A mancha na base direita confirma o que o pulmão já dizia. Sem antibiótico, cada dia pesa.",{}),
"janete":("achada",["Radiografia"],14,[(N,"Larguei um vestido no meio. O que apareceu?"),(N,"Tem uma sombra aí, não tem?")],
 dict(tosse=("Seca. A mesma.",N),tomou=("O xarope da vizinha. Terceiro vidro.",N),novo=("Quente toda tarde. Apertei mais uma saia.",B)),
 "Metade do pulmão esquerdo está atrás de líquido. O líquido precisa sair e ser examinado, e o primo dos fundos diz por onde começar.",{}),
"davi":("duas_noites",["Radiografia"],3,[(N,"Vim de bicicleta. Parei três vezes."),(B,"Deitado não dá mais.")],
 dict(tosse=("Tosse, não. É pontada.",N),tomou=("Nada.",N),novo=("O ar está mais curto.",B)),
 "Fora daquela linha fina não há pulmão, há ar. Ele ainda conversa, e é por isso que o hospital é agora.",{}),
"kaua":("furou",["Hemograma"],3,[(B,"Me ligaram na padaria. Eu nem estava em pé."),(B,"Vim de lado no carro do patrão.")],
 dict(dor=("Aqui, no mesmo ponto. Agora até rir dói.",B),tomou=("Água. Nada para.",B),novo=("Febre, hoje cedo.",B)),
 "Leucócitos em 14.200 combinam com o que a barriga já dizia. Sozinho, o hemograma nem confirma nem afasta. Quem decide é o ponto que ele mostra com um dedo.",{}),
"raquel":("sabia",["Teste de gravidez"],4,[(B,"Deu positivo? Mas eu sou ligada."),(B,"Ligaram minhas trompas na cesárea.")],
 dict(dor=("Do mesmo lado. Mais forte.",B),tomou=("Fui trabalhar. Fiz o arroz sentada.",N),novo=("Tontura, hoje, quando levantei.",B)),
 "Quem tem laqueadura raramente engravida. Quando engravida, pode ser fora do útero, mesmo muitos anos depois. Dor de um lado, mancha marrom e teste positivo: hospital, sem ultrassom pela fila.",{}),
"marta":("um_mes_de_folga",["Potássio","ECG"],10,[(N,"É a primeira vez que alguém me liga por causa de um exame."),(N,"Subi a escada com as duas mãos no corrimão.")],
 dict(casa=("Dezesseis.",N),tomou=("Os três de sempre.",N),novo=("Cãibra até na mão.",B)),
 "Potássio de 2,9 com pressão alta que três remédios não baixam: alguém está mandando o rim jogá-lo fora. Repõe-se agora, e procura-se a aldosterona.",{}),
"elza":("cafe_com_leite",["Hemograma"],14,[(N,"Cheguei. Parei duas vezes na ladeira."),(N,"Ligaram falando do sangue. É falta de feijão?")],
 dict(ar=("Igual. Deitada, bem.",N),tomou=("Gelo. Uma forma por dia.",N),novo=("Não.",N)),
 "Hemoglobina de 8,2 com hemácias pequenas é falta de ferro. Aos 57 anos e sem menstruar, ferro não some sozinho: ele sai por algum lugar.",{}),
"odete":("so_um_parado",["Sódio"],4,[(B,"A moça ligou... Eu ia fazer o quê mesmo?"),(B,"Vim de táxi. O moço teve que ler o endereço.")],
 dict(remedio=("O de manhã. E o do xixi, acho.",B),como=("Tonta. Com sono.",B),novo=("Enjoo. Não quero comer.",B),morte=("Não, meu bem.",N)),
 "Sódio de 121 com confusão. A fluoxetina e a hidroclorotiazida baixam o sódio, e os dois litros de água ajudaram. Corrige-se no hospital, devagar.",{}),
"debora":("fez_mal",["Teste de gravidez","Urocultura"],4,[(B,"Não quiseram me dizer por telefone. É o que eu estou pensando?"),(N,"Então eu estou. Posso sentar?")],
 dict(ardencia=("Arde igual.",N),tomou=("O chá da vizinha.",N),novo=("Febre, não. Só o enjoo.",N)),
 "Cistite em grávida sempre se trata, com antibiótico que a gravidez permite. E o teste positivo abre o pré-natal hoje.",dict(quando=dict(sem_remedio="ATB"))),
}
ATB=["Amoxicilina","Amoxicilina-clavulanato","Penicilina benzatina","Cefalexina","Azitromicina","Claritromicina","Clindamicina","Fosfomicina","Nitrofurantoína","Sulfametoxazol com trimetoprima","Ciprofloxacino","Ceftriaxona","Doxiciclina"]
def tudo(D):
    for i,(antes,exames,ate,falas,resp,porque,k) in CHAMADOS.items():
        c=json.load(open(f"{D}{i}.json",encoding='utf-8')); vs=c['retorno']['versoes']
        vs[:]=[v for v in vs if v['nome']!='ligaram']
        ids=[q['id'] for q in c['retorno']['perguntas']]; a=json.loads(json.dumps(c['avaliacao']))
        serve=lambda x: not {'perguntou'}&set(x['quando']) and not (set(x['quando'])<={'exame','exames'} and set(x['quando'].get('exame',x['quando'].get('exames',[])))&set(c['exames']))
        novo=dict(dados=ids[:3],seguranca=[x for x in a['seguranca'] if serve(x)],plano=[x for x in a['plano'] if serve(x)],evitar=a['evitar'],principal=a['principal'],porque=porque)
        novo['diferenciais']={d:dict(porque=x['porque'],pista=[p for p in x['pista'] if p in c['exame']] or [ids[0]]) for d,x in a['diferenciais'].items()}
        quando=dict(chamou=exames,primeira=True,passou_max=ate,**k.get('quando',{}))
        if quando.get('sem_remedio')=="ATB": quando['sem_remedio']=ATB
        v=dict(nome="ligaram",quando=quando,falas=[list(x) for x in falas],respostas={'r_'+a:list(b) for a,b in resp.items()},desfecho="igual",avaliacao=novo)
        assert set(v['respostas'])==set(ids),(i,ids)
        if 'pressao' in k: v['pressao']=dict(zip(("sistolica","diastolica","frequencia"),k['pressao']))
        vs.insert([x['nome'] for x in vs].index(antes),v)
        json.dump(c,open(f"{D}{i}.json",'w',encoding='utf-8',newline='\n'),ensure_ascii=False,indent=2)
def caminhos(): # a volta de exemplo: pediu o exame, e mandou chamar quando chegou
    return {i:["ligaram","Você ligou, por causa do exame",[[dict(remedios={},em_uso={},exames=[x[1][0]],cuidados=["Pedir com prioridade e acompanhar"] if x[1][0]=="Ecocardiograma" else []),28,dict(exame=x[1][0],fez="chamar")]]] for i,x in CHAMADOS.items()}
