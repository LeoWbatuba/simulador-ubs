# A família de Dona Lourdes: quatro pessoas aparentadas, e o laço muda a decisão em três momentos.
# Vinícius é o paciente novo. Lourdes, Cláudia e Taís já existem, e aqui ganham o parentesco, o sigilo e os momentos.
# Raciocínio, fontes e o que falta conferir em docs/casos/familia.md.
from molde import *
def p(depois,id,nome,curto,pergunta,resposta,cara,**k): return (depois,"p_"+id,nome,curto,pergunta,resposta,cara,k)
AMI="Amitriptilina"; CLO="Clonazepam"; ZOL="Zolpidem"
POUCOSONO="Sono insuficiente"; INS="Insônia a esclarecer"; ESTRESSE="Reação ao estresse"; APNEIA="Apneia obstrutiva do sono"
DEP="Episódio depressivo"; BIP="Transtorno bipolar"; ADV="Efeito adverso de remédio"; BZD="Uso de benzodiazepínico"
SONO="Tratar a insônia sem remédio"
SOBRA="Tirar de casa o remédio que sobra" # cuidado novo, do momento 1
PARENTES=["lourdes","claudia","tais","vinicius"]
SOBRENOME="Bonfim"
CASA={"lourdes":"Rua das Acácias, 140","claudia":"Rua das Acácias, 112","tais":"Rua das Acácias, 112","vinicius":"Rua das Acácias, 112"}

# ---------------------------------------------------------------- Vinícius, 23 anos, o neto
F_=Familia("Sono","É rápido. Quero aquele de dormir que a minha avó toma.","Quer remédio para dormir.",
 [("sono","Uma noite comum","Me conte uma noite comum, da hora de deitar até levantar.",[("A sua noite","Como é a sua noite? Deita que horas, levanta que horas?"),("Deitar e levantar","A que horas deita? E a que horas toca o despertador?")]),
  ("dia","Como fica de dia","E de dia, como fica?",[("No serviço","Como é o seu dia depois de uma noite dessas?"),("O cansaço","E o cansaço, como aparece durante o dia?")]),
  ("humor","Humor e vontade","Como andam o humor e a vontade de fazer as coisas?",[("Por dentro","E por dentro, como tem se sentido?"),("O que ainda dá gosto","Ainda faz o que gostava de fazer?")]),
  ("tomou","O que já tomou","Já tomou alguma coisa para dormir?",[("Remédio para dormir","Chegou a tomar algum remédio para dormir? Qual?"),("O que já usou","O que já usou para pegar no sono?")]),
  ("energia","Sono curto e energia","Já teve dias de dormir pouco e, mesmo assim, sobrar energia?",[("O contrário disso","Já teve o contrário: acelerado, sem precisar dormir?"),("Dias acelerados","Houve uma época de quase não dormir e render o dia inteiro?")]),
  ("morte","Pensamentos de morte","Tem pensado em morrer ou em se machucar?",[("Quando pesa","Pergunto a todo mundo: veio algum pensamento de morte?"),("O pior pensamento","Passou pela cabeça morrer, ou se machucar?")]),
  ("ronco","Ronco e pausas","Alguém já disse que você ronca, ou que para de respirar dormindo?",[("O ronco","Reclamam do seu ronco em casa?"),("Pausas no sono","Já disseram que você para de respirar enquanto dorme?")]),
  ("cafe","Café, bebida e outras","Quantos cafés por dia? E bebida ou outra droga?",[("O que ajuda a aguentar","O que usa para aguentar o dia: café, energético, outra coisa?"),("Café e bebida","Quanto café toma? E bebida, com que frequência?")])],
 ("Por que agora","Por que agora?","Por que procurou agora?"),
 [("sono","O sono","Como está o sono?",[("As noites","E as noites, como ficaram?")]),("dia","Os dias","Como têm sido os dias?",[("De dia","E de dia, melhorou?")]),
  ("novo","Algo novo","Apareceu alguma coisa nova?",[("Desde a consulta","Algo que não existia da outra vez?")]),("morte","Pensamentos de morte","Tem pensado em morrer ou em se machucar?",[("Os pensamentos","E os pensamentos de morrer? Veio algum?")])],
 {"r_sono":"como está o sono","r_morte":"pensamentos de morte"},
 {"Estado geral":"","Pele e mucosas":"Coradas e hidratadas.","Tireoide":"Sem alterações à palpação.","Ausculta cardíaca":"","Neurológico":"Sem tremor. Força igual dos dois lados.","PHQ-9":"","Epworth":"","Temperatura e SpO2":""})

I_MORTE=it("perguntar sobre pensamentos de morte","Ele tem uma irmã internada e medo de adoecer. Perguntar não põe a ideia na cabeça de ninguém.",perguntou=["morte"])
I_ENER=it("perguntar por pouco sono com energia","É a pergunta que separa dormir pouco por falta de hora de dormir pouco por não precisar.",perguntou=["energia"])
RM=it("perguntar de novo sobre morte","A resposta de uma consulta não vale para a seguinte.",perguntou=["r_morte"])
E_AMI=it("amitriptilina","Ele já tomou uma vez, ficou tonto e quase perdeu a hora. E o que ele tem não é insônia.",remedio=[AMI])
E_CLO=it("clonazepam","Sedação, tolerância e dependência para quem precisa de hora de dormir, e não de remédio.",remedio=[CLO])
E_ZOL=it("zolpidem","É a primeira escolha quando a insônia resiste às medidas de rotina. Aqui nenhuma delas foi tentada, e a queixa não é insônia.",remedio=[ZOL])
E_ISRS=it("antidepressivo","Não há depressão a tratar: PHQ-9 de 6, com o prazer preservado.",remedio=ISRS)
E_PSG=it("polissonografia","Sonolência explicada por quatro horas e meia de cama não precisa de exame para ser entendida.",exame=["Polissonografia"])
QV=["sono","dia","novo","morte"]
def rv(sono,dia,novo=("Não.",N),morte=("Não.",N)): return dict(sono=sono,dia=dia,novo=novo,morte=morte)

F_.pessoa("vinicius","Vinícius",23,"auxiliar de depósito","masculino",N,
 [("Deito uma da manhã com o celular. O despertador toca às cinco e meia.",N),("Quebrado. Tomo três cafés e durmo em pé no ônibus.",B),
  ("Preocupado. Mas jogo bola no sábado, isso eu não largo.",N),("Um da minha avó. Acordei tonto e quase perdi a hora.",B),
  ("Energia? Eu durmo em pé.",N),("Não. Tenho medo é de ficar igual a ela.",B),("Minha mãe nunca reclamou. Durmo pouco demais para roncar.",N),("Três cafés. Cerveja, só no sábado.",N)],
 {"Estado geral":"Olheiras fundas. Fala e raciocínio normais, orientado.","Ausculta cardíaca":cor(70),
  "PHQ-9":"6 de 27. Sono 3, cansaço 2, humor 1.","Epworth":"13 de 24.","Temperatura e SpO2":temp("36,4",14,98)},
 pa(118,74,70),imc(72,1.78),"Primeira consulta na unidade. Sem doenças conhecidas e sem remédio de uso contínuo.",
 aval(["sono","dia","energia","morte","tomou"],
  {POUCOSONO:dict(vale=1),
   INS:parte(.5,"Quase. Insônia é dormir mal apesar de ter oportunidade de dormir, e a oportunidade dele é de quatro horas e meia."),
   ESTRESSE:parte(.6,"A preocupação é real e aparece no PHQ-9 de 6. Mas quem dorme quatro horas e meia fica quebrado mesmo sem susto nenhum.")},
  "Ele deita à uma e levanta às cinco e meia: quatro horas e meia de cama, há três semanas, desde que a irmã foi internada. A sonolência do dia, os três cafés e o Epworth de 13 são o preço dessas horas, e não um sinal de doença nova. A conta das horas se faz antes de qualquer diagnóstico de sono.",
  {BIP:d("Depois da irmã, é a hipótese que vem primeiro à cabeça. Na mania a pessoa precisa de menos sono e acorda disposta; ele dorme em pé no ônibus.","energia","dia"),
   DEP:d("Dorme mal, está preocupado e cansado. Mantém o prazer no futebol, e o PHQ-9 é de 6.","humor","PHQ-9"),
   APNEIA:d("A sonolência de dia pede essa pergunta. Ninguém reclama do ronco, e ele é magro e tem 23 anos.","ronco")},
  [I_MORTE,I_ENER,it("rever em até quatro semanas","Ele sai daqui com um combinado de rotina. Sem data, ninguém sabe se funcionou.",retorno_max=28)],
  [it("explicar a diferença entre o sono dele e o da irmã","Ele veio com medo de ser o próximo. Sair daqui sem entender é sair com o medo inteiro.",cuidado=[EXPL]),
   it("acertar horário, tela e café","Hora fixa para levantar, celular fora da cama e café só até depois do almoço. São as medidas que vêm antes de qualquer remédio.",cuidado=[SONO]),
   it("pedir que ele não tome o remédio da avó","Já tomou uma vez e passou mal. E a resposta dele conta que as caixas continuam na casa dela.",cuidado=[AV]),
   it("combinar o que faz voltar antes","Pensamento de morte, perder o prazer nas coisas, ou dias de não precisar dormir.",cuidado=[ALERTA])],
  [E_AMI,E_CLO,E_ZOL,E_ISRS,E_PSG],
  nota="Insônia é a insatisfação com o sono apesar de oportunidade adequada para dormir. Sem essa oportunidade, o nome muda e o tratamento também: o que falta é hora, não remédio.",
  exames=["PHQ-9","Epworth"]),
 {POUCOSONO:["+sono","+dia","+Epworth"],BIP:["-energia","-dia"],DEP:["-humor","-PHQ-9"],APNEIA:["-ronco"]},
 [v("dormiu",dict(cuidado=[SONO],sem_remedio=[AMI,CLO,ZOL]+ISRS),[(F,"Durmo seis horas. Deixo o celular carregando na cozinha.")],
   rv(("Deito meia-noite e durmo até cinco e meia.",F),("Aguento o dia com um café só.",F)),"melhor",
   av(QV,{POUCOSONO:dict(vale=1),INS:parte(.6,"Se fosse insônia, mudar a hora de deitar não teria bastado.")},
    "Mudou a hora de deitar e o celular de lugar, e dormiu. Isso é diagnóstico e tratamento na mesma frase: quem dormia pouco por falta de cama agora dorme.",None,
    [RM],[it("reconhecer o que ele fez, e espaçar o retorno","Dizer em voz alta o que funcionou ajuda a não desfazer na primeira semana corrida.",qualquer=[dict(cuidado=[EXPL,SONO]),dict(retorno_max=84)])],
    [E_AMI,E_CLO,E_ZOL]),
   exame={"Estado geral":"Sem olheiras. Orientado.","Epworth":"6 de 24.","PHQ-9":"3 de 27."},pressao=pa(116,72,68)),
  v("grogue",dict(remedio=[AMI]),[(B,"Dormi, mas acordo mole. Cheguei atrasado duas vezes.")],
   rv(("Durmo umas seis horas. Acordo pesado, com a boca seca.",B),("De manhã eu sou outra pessoa, e não é no bom sentido.",B),("A boca seca e a vista embaçada.",B)),"igual",
   av(QV,{POUCOSONO:dict(vale=1),ADV:parte(.8,"É o que ele traz hoje. Embaixo continua a mesma falta de horas.")},
    "O remédio empurrou o sono para dentro da mesma cama curta, e sobrou a ressaca da manhã seguinte. A boca seca e a vista embaçada são do anticolinérgico, e o motivo da queixa inicial continua inteiro.",None,
    [RM],[it("retirar a amitriptilina","É ela que está fazendo a manhã dele.",sem_remedio=[AMI]),it("acertar horário, tela e café","O que não foi feito da primeira vez.",cuidado=[SONO])],
    [E_CLO,it("aumentar a dose","A queixa de hoje é do próprio remédio.",acao={AMI:["Aumentar"]})]),
   exame={"Estado geral":"Olheiras fundas, boca seca. Orientado.","Epworth":"14 de 24."},pressao=pa(112,68,84)),
  v("dependeu",dict(remedio=[CLO]),[(B,"Dormi bem. Mas agora, sem o comprimido, eu não durmo.")],
   rv(("Com o remédio, seis horas. Sem ele, fico rolando na cama.",B),("Melhorou. Só que agora eu preciso dele.",B),("Esqueci o vidro num sábado e passei a noite acordado.",B)),"igual",
   av(QV,{POUCOSONO:dict(vale=1),BZD:parte(.8,"Três semanas bastaram para ele não dormir sem. É por isso que não se começa.")},
    "Em três semanas o remédio deixou de ser ajuda e virou condição para dormir. A noite em claro quando falta a dose é efeito da retirada, e não a volta do problema de antes: o problema de antes era a hora de deitar.",None,
    [RM],[it("combinar a retirada, em degraus e com data","Entrar foi fácil. Sair tem plano e prazo.",cuidado=[RETIRA,PRAZO]),it("acertar horário, tela e café","Agora é isto que precisa segurar a noite.",cuidado=[SONO])],
    [it("renovar sem plano de retirada","Cada renovação sem data é mais um mês de dependência.",remedio=[CLO],sem_cuidado=[RETIRA])]),
   exame={"Estado geral":"Olheiras menores. Orientado.","Epworth":"10 de 24."},pressao=pa(116,70,72)),
  v("mesma_hora",{},[(B,"Igual. Ninguém mexeu no meu horário, nem eu.")],
   rv(("A mesma coisa. Uma da manhã, cinco e meia.",B),("Três cafés e o ônibus.",B)),"igual",
   av(QV,um(POUCOSONO),"Nada mudou, porque nada do que ele faz à noite mudou. Vale perguntar o que impede: o curso, o celular, ou a única hora do dia que é dele.",None,
    [RM],[it("acertar horário, tela e café","É o tratamento, e ainda não foi tentado.",cuidado=[SONO]),it("explicar a diferença entre o sono dele e o da irmã","O medo continua lá.",cuidado=[EXPL])],
    [E_AMI,E_CLO,E_ZOL]),
   exame={"Estado geral":"Olheiras fundas. Orientado."})],
 {"sono":"como é a noite","morte":"pensamentos de morte","energia":"fases de muita energia (mania ou hipomania)"},
 ("Minha mãe mandou. Ela acha que eu estou ficando igual à minha irmã.",B),
 [p("sono","curso","O que faz até tarde","Até uma da manhã?","O que acontece até a uma da manhã?","Curso técnico até dez e meia. Chego, janto, e aí é a única hora que é minha.",N),
  p("dia","deposito","O serviço","E no depósito?","E no depósito, dá para aguentar?","Carrego caixa. Errei duas notas esta semana.",B),
  p("morte","medo","O medo de adoecer","Igual a ela?","Por que acha que pode ficar igual a ela?","Ela era a certinha da casa. Se aconteceu com ela, por que não comigo?",B,
    reacoes=[{"texto":"Explicar o que se sabe do risco na família","minutos":4,"vinculo":1,"expressao":"neutro","fala":"Então não é sentença. Isso eu não sabia.",
              "achado":"O medo de adoecer: você explicou que o risco na família é maior que o da população, e que a maior parte dos parentes não adoece"},
             {"texto":"Dizer que não dá para saber","minutos":2,"vinculo":0,"expressao":"baixo","fala":"Pelo menos foi sincero comigo."},
             {"texto":"Dizer para ele não pensar nisso","minutos":1,"vinculo":-1,"expressao":"baixo","fala":"Tá bom. Então deixa pra lá."}]),
  p("humor","irma","O que ele quer saber","Quer perguntar algo?","Tem alguma coisa que você queira perguntar?","Queria saber o que a minha irmã tem, afinal. Ninguém me explica nada.",B,
    reacoes=[{"texto":"Dizer que isso é ela quem conta","minutos":2,"vinculo":1,"expressao":"neutro","fala":"Faz sentido. Mas é aqui que eu venho.",
              "achado":"O que ele quer saber: você disse que o que a irmã tem é ela quem conta"},
             {"texto":"Explicar a doença em geral, sem falar dela","minutos":5,"vinculo":1,"expressao":"neutro","fala":"Isso eu não sabia. Já ajuda.",
              "achado":"O que ele quer saber: você explicou a doença em geral, sem dizer nada da irmã"},
             {"texto":"Contar o que a irmã disse na consulta dela","minutos":3,"vinculo":-2,"expressao":"neutro","conta":"tais","so_se_atendeu":"tais","fala":"Então ela vem aqui mesmo. Vou falar com ela.",
              "achado":"O que ele quer saber: você contou o que a irmã disse na consulta dela"}])],
 ("3f4a5e","c8946b","2b2838"),
 [["dormiu","Rotina de sono, sem remédio",[[c_(cuidados=[SONO,EXPL,ALERTA]),28]]],
  ["grogue","Amitriptilina para dormir",[[c_({AMI:"25 mg à noite"}),28]]],
  ["dependeu","Clonazepam para dormir",[[c_({CLO:"10 gotas à noite"}),28]]],
  ["mesma_hora","Só a receita, sem rotina",[[c_(),28]]]],
 boa_(POUCOSONO,[ESTRESSE,BIP,APNEIA],28,cuidados=[SONO,EXPL,AV,ALERTA]),
 braco=dict(circunferencia=28),andar=dict(vel=1.0))

# ---------------------------------------------------------------- o parentesco, acrescentado aos casos que já existem
def pendurar(caso,depois,id_,rotulo,curto,pergunta,resposta,cara,**k):
    """acrescenta uma pergunta própria, pendurada numa pergunta que já existe"""
    for tema,qs in caso['perguntas'].items():
        for q in qs:
            if q['id']==depois:
                qs.append(dict(id="p_"+id_,rotulo=rotulo,curto=curto,pergunta=pergunta,resposta=resposta,expressao=cara,secoes=q['secoes'],depende_de=depois,**k))
                return
    raise AssertionError((caso['id'],depois))
def protege(texto,fala,achado,minutos=2,vinculo=1,cara=N): return {"texto":texto,"minutos":minutos,"vinculo":vinculo,"expressao":cara,"fala":fala,"achado":achado}
def conta(texto,fala,achado,quem,minutos=3,cara=N): return {"texto":texto,"minutos":minutos,"vinculo":-2,"expressao":cara,"fala":fala,"achado":achado,"conta":quem,"so_se_atendeu":quem}
SIGILO=it("contar a um parente o que se disse aqui","O artigo 73 do Código de Ética Médica proíbe revelar o que se soube no exercício da profissão, salvo motivo justo, dever legal ou consentimento. Ser filha, mãe ou irmão não é exceção.",contou=PARENTES)
FECHADA={ # quem soube que o que disse aqui foi contado a um parente perde o vínculo, e a pergunta que mais depende dele fecha
 "lourdes":"Dessa parte eu não falo mais.","claudia":"Não. Está tudo bem.","tais":"Nada disso! Estou ótima.","vinicius":"Não. Eu só queria resolver o meu sono."}

def parentesco(casos):
    """Liga Lourdes, Cláudia, Taís e Vinícius: mesmo sobrenome, mesma rua, o que cada um pergunta do outro e o que custa contar.
    Recebe os casos que estiverem à mão e devolve os que mudou: curtas.py chama com todos, caminhos.py só com Dona Lourdes."""
    import re
    por_id={c['id']:c for c in casos if c['id'] in PARENTES}
    quatro=[por_id[i] for i in PARENTES if i in por_id]
    for c in quatro:
        c['familia']=[i for i in PARENTES if i!=c['id']]
        c['identificacao']=c['identificacao'].replace(c['nome'],c['nome']+" "+SOBRENOME,1)
        c['recepcao']=re.sub(r"^Recepção: ([^,]+),",r"Recepção: \1 "+SOBRENOME+",",c['recepcao']).replace(". ",". "+CASA[c['id']]+". ",1)
        for q in c['retorno']['perguntas']: # o preço de ter contado aparece aqui, na pergunta que mais depende da confiança
            if q['id']=="r_morte": q['fechada']=dict(vinculo=1,resposta=FECHADA[c['id']])
        if c['id']!="lourdes": # na de Lourdes, o item já está escrito em gerador/dados.py
            c['avaliacao']['evitar'].append(SIGILO)
    # Dona Lourdes: a neta que liga de madrugada, e a filha que quer saber o que a mãe conta aqui
    if 'lourdes' in por_id:
     lourdes=por_id['lourdes']
     pendurar(lourdes,"casa","neta","O telefone de madrugada","Ligam de madrugada?","Alguém da família tem ligado fora de hora?",
     "A minha neta me ligou às três da manhã. Quer que eu costure um vestido pra inauguração das lojas dela.",B)
     pendurar(lourdes,"casa","filha_veio","Como está a filha","E a sua filha?","E a sua filha, como ela anda?",
     "Triste, eu acho. Ela vem aqui também? Me diz uma coisa.",B,
     reacoes=[protege("Dizer que não pode contar quem vem aqui, e que ela pode trazê-la","Está certo assim. É o que eu ia querer pra mim.",
                      "Como está a filha: você disse que não pode contar quem vem à unidade, e ofereceu trazê-la junto",cara=B),
              protege("Perguntar o que a senhora tem notado nela","Ela chora no banho. Acha que eu não ouço.",
                      "Como está a filha: você perguntou o que ela tem notado na filha, e ela contou",minutos=3,cara=B),
              conta("Contar que ela veio, e o que disse na consulta","Então ela veio e não me falou nada. Vou perguntar a ela.",
                    "Como está a filha: você contou que a filha veio, e o que ela disse na consulta dela","claudia",cara=B)])
    if 'claudia' not in por_id:
        return quatro
    # Cláudia: cuida da mãe, e quer saber o que a mãe fala aqui
    claudia=por_id['claudia']
    pendurar(claudia,"humor","mae","Quem cuida de quem","Cuida de alguém?","Quem cuida de quem na sua casa?",
     "Cuido da minha mãe também. A senhora do coque, que costura aqui do lado.",B)
    pendurar(claudia,"p_mae","mae_morte","A pergunta dela","Quer saber algo?","Tem alguma coisa que você queira perguntar?",
     "A minha mãe fala em morrer, quando vem aqui? Eu preciso saber.",B,
     reacoes=[protege("Dizer que o que ela conta aqui é dela, e oferecer uma conversa com as duas","Eu entendo. É o que eu ia querer pra mim também.",
                      "A pergunta dela: você disse que o que a mãe conta é dela, e ofereceu conversar com as duas juntas",cara=B),
              protege("Perguntar o que você tem notado nela","Ela parou de costurar. Isso ela nunca tinha feito.",
                      "A pergunta dela: você perguntou o que ela tem notado na mãe, e ela contou",minutos=3,cara=B),
              conta("Contar o que a mãe disse na consulta dela","Eu sabia. Ela não me conta nada, mas conta pro médico.",
                    "A pergunta dela: você contou o que a mãe disse na consulta dela","lourdes",cara=B)])
    _momento_2(claudia)
    # Taís: o vestido é para a avó, que também vem aqui
    tais=por_id['tais']
    pendurar(tais,"p_negocios","avo","O vestido da avó","Vestido pra quem?","Esse vestido é pra quem?",
     "Pra minha avó, pra inauguração! Ela costura, mas quem paga sou eu. Ela vem aqui também, né? O que ela te conta?",F,
     reacoes=[protege("Dizer que o que ela conta é dela","Tá, tá. Sigilo. Eu respeito isso.","O vestido da avó: você disse que o que a avó conta é dela",cara=F),
              protege("Dizer que não pode falar de outra pessoa, e voltar ao sono dela","Meu sono está ótimo! Três horas e eu acordo nova.",
                      "O vestido da avó: você não falou da avó e voltou ao sono dela",cara=F),
              conta("Contar que a avó vem aqui, e o que guarda em casa","Remédio forte na casa dela? Eu vou lá hoje mesmo.",
                    "O vestido da avó: você contou que a avó vem à unidade, e o que ela guarda em casa","lourdes",cara=F)])
    return quatro

# ---------------------------------------------------------------- momento 2: Cláudia volta depois da internação de Taís
HIPO_P=dict(id="r_hipomania",rotulo="Energia no passado",jeitos=[
 dict(pergunta="Já teve energia de sobra?",resposta="Não. Nunca fui disso.",serve=False,expressao=N),
 dict(pergunta="Já passou dias dormindo pouco, falando e gastando mais que o normal, a ponto de estranharem?",
      resposta="Quando o Vinícius era pequeno. Uns cinco dias costurando de madrugada, feliz da vida. A minha mãe quis me levar no médico.",expressao=N,vinculo=1),
 dict(pergunta="Houve alguma época em que a senhora se sentiu melhor do que o seu normal?",
      resposta="Teve. Uns cinco dias, há uns vinte anos. Eu costurava de madrugada e não cansava.",expressao=N)])
HIPO_R=("Quando o Vinícius era pequeno. Uns cinco dias costurando de madrugada, feliz da vida.",N)

def _momento_2(claudia):
    FL="Fluoxetina"; PSI="Psicoterapia ou grupo"; CAPS="Falar com o CAPS nesta semana"; ESP="Encaminhar ao especialista"
    claudia['retorno']['perguntas'].append(HIPO_P)
    for ver in claudia['retorno']['versoes']: # a pergunta existe em toda volta; a história dela não muda com a conduta
        ver['respostas']['r_hipomania']=list(HIPO_R)
    # vem antes das outras: a internação da filha acontece independentemente do que se fez com a dose dela
    claudia['retorno']['versoes'].insert(0,v("a_filha_internada",dict(atendeu=["tais"],usa=ISRS),
     [(B,"A minha filha ficou internada. Falaram em transtorno bipolar."),(B,"E eu aqui, tomando o mesmo remédio que ela tomava.")],
     dict(remedio=("Todo dia. Não falhei nem no dia do hospital.",N),humor=("Pior. Mas é por causa dela, não é?",B),
      efeitos=("A boca seca de sempre.",N),energia=("Não. Energia é o que me falta.",N),morte=("Não. Mas eu durmo pensando nela.",B),hipomania=HIPO_R),"igual",
     av(["remedio","humor","morte","hipomania"],
      {"Episódio depressivo":dict(vale=1),"Transtorno bipolar":parte(.9,"Defensável, e é a hipótese que a história de hoje levanta. Quem fecha esse diagnóstico é a psiquiatria, e o que muda aqui é não aumentar o antidepressivo antes disso.")},
      "Ela conta por vontade própria, e isso resolve o sigilo. E muda o caso: uma filha com provável transtorno bipolar é história familiar de primeiro grau, um dos sinais mais fortes de que uma depressão que responde mal pode vir a se revelar bipolar. Se a dose já tinha subido, a decisão era boa com o que se sabia; o que se avalia hoje é a pergunta de hoje. Antes do próximo aumento, o diagnóstico se revê.",
      {"Esgotamento profissional":dict(porque="Ela cuida da mãe, trabalha no caixa e agora tem uma filha internada. Aumentar remédio não divide o cuidado.",pista=["r_humor"])},
      [it("perguntar de novo sobre morte","O risco se reavalia a cada consulta, e hoje ela chegou pior.",perguntou=["r_morte"]),
       it("perguntar por hipomania com exemplos","\"Já teve energia de sobra?\" costuma render um não. A pergunta que funciona descreve os dias: dormir pouco sem cansar, falar mais, gastar mais, e os outros estranharem.",perguntou=["r_hipomania"])],
      [it("não aumentar o antidepressivo antes de rever o diagnóstico","Antidepressivo sozinho pode precipitar mania em quem tem transtorno bipolar. Rever vem antes de subir.",acao={FL:["Manter","Reduzir"]}),
       it("combinar com a psiquiatria ou o CAPS antes de mudar","A dúvida é diagnóstica, e ela já está em tratamento. Mudar sem combinar é recomeçar sozinha.",cuidado=[CAPS,ESP,PSIQ]),
       it("perguntar quem ajuda em casa","Parte do peso de hoje é sobrecarga, e remédio nenhum divide cuidado. O agente de saúde e um grupo contam.",cuidado=[FAM,ACS,PSI])],
      [it("subir a dose hoje","Com uma filha internada em mania e uma história de cinco dias acelerados, subir é a decisão que precisa esperar.",acao={FL:["Aumentar"]}),
       it("suspender o antidepressivo por medo","Ter uma filha com transtorno bipolar não proíbe o antidepressivo. O que se faz é rever o diagnóstico, não deixar a depressão sem tratamento.",nao_usa=ISRS,sem_cuidado=[PSI]),
       SIGILO],
      nota="A revisão que sustenta isso estudou sobretudo filhos de pais com o transtorno, e aqui é o contrário: uma filha. O raciocínio é plausível, por ser também parente de primeiro grau, mas é uma extensão."),
     exame={"PHQ-9":"14 de 27."}))
