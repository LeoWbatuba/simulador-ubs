# O que se ouve no coração de cada pessoa, e o catálogo de sons do modo de treino.
# O achado e o seu sentido vêm de docs/casos/ausculta-cardiaca.md e lote-12-sopro.md, com as fontes. As pessoas são inventadas, e quem tem cada achado também.
# Os números (quanto chega a cada foco, quanto muda com a posição) são inventados para a síntese. O que vem das fontes é a direção: aumenta, diminui ou não muda.
# inicio, pico e fim são frações da fase em que o sopro está. Posição sem valor segue o deitado (lado esquerdo) ou o sentado (inclinado, em pé); sem nada, vale 1.
import json
import torax
def sopro(fase,inicio,fim,forma,timbre,altura,grau,focos,posicao=None,manobras=None,irradia=(),pico=None,**k):
    return dict(tipo="sopro",fase=fase,inicio=inicio,fim=fim,forma=forma,**(dict(pico=pico) if pico is not None else {}),timbre=timbre,altura=altura,grau=grau,focos=focos,irradia=list(irradia),posicao=posicao or {},manobras=manobras or {},**k)
SONS={
 "duas_no_ar": dict(tipo="desdobramento",quando="puxar_o_ar",focos=dict(pulmonar=1,aortico_acessorio=.3),normal=True),
 "duas_sempre": dict(tipo="desdobramento",quando="sempre",focos=dict(pulmonar=1,aortico_acessorio=.4)),
 "duas_sem_ar": dict(tipo="desdobramento",quando="soltar_o_ar",focos=dict(pulmonar=1,aortico_acessorio=.4)),
 "terceira": dict(tipo="bulha",qual="terceira",altura="grave",focos=dict(mitral=1,tricuspide=.35),posicao=dict(lado_esquerdo=1,deitado=.6,sentado=.35),manobras=dict(soltar_o_ar=1.2)),
 "quarta": dict(tipo="bulha",qual="quarta",altura="grave",focos=dict(mitral=1,tricuspide=.25),posicao=dict(lado_esquerdo=1,deitado=.4,sentado=.1,em_pe=0)),
 "clique": dict(tipo="clique",altura="aguda",focos=dict(mitral=1,tricuspide=.5)),
 "estalido": dict(tipo="estalido",altura="aguda",focos=dict(tricuspide=1,mitral=.8)),
 "atrito": dict(tipo="atrito",altura="aguda",focos=dict(tricuspide=1,aortico_acessorio=.8,mitral=.6,pulmonar=.4),posicao=dict(deitado=.45,lado_esquerdo=.4,sentado=.6,inclinado_a_frente=1),manobras=dict(soltar_o_ar=1.3)),
 "fluxo": sopro("sistole",.15,.6,"cresce_diminui","suave","media",2,dict(pulmonar=1,aortico_acessorio=.5,aortico=.3,tricuspide=.3,mitral=.15),dict(deitado=1,sentado=.6,em_pe=.25),dict(valsalva=.4),pico=.35),
 "vibrante": sopro("sistole",.05,.5,"cresce_diminui","musical","media",2,dict(tricuspide=1,aortico_acessorio=.5,mitral=.4,pulmonar=.3),dict(deitado=1,sentado=.5,em_pe=.2),dict(valsalva=.4),pico=.25),
 "aortica_estreita": sopro("sistole",.1,.95,"cresce_diminui","rude","media",3,dict(aortico=1,aortico_acessorio=.7,pulmonar=.7,mitral=.5,tricuspide=.4,pescoco=.7),dict(inclinado_a_frente=1.2,sentado=1,deitado=.9),dict(valsalva=.6,apertar_as_maos=.7),["pescoco"],.7),
 "aortica_espessa": sopro("sistole",.1,.55,"cresce_diminui","suave","media",2,dict(aortico=1,pulmonar=.5,aortico_acessorio=.5,mitral=.2),dict(inclinado_a_frente=1.1,sentado=1,deitado=.9),dict(valsalva=.6),pico=.25),
 "musculo": sopro("sistole",.15,.85,"cresce_diminui","rude","media",3,dict(aortico_acessorio=1,tricuspide=1,mitral=.6,pulmonar=.4,aortico=.3),dict(deitado=1,sentado=1.1,em_pe=1.5),dict(valsalva=1.5,agachar=.5,apertar_as_maos=.6),pico=.5),
 "pulmonar_estreita": sopro("sistole",.1,.9,"cresce_diminui","rude","media",3,dict(pulmonar=1,aortico_acessorio=.5,aortico=.35,tricuspide=.35,mitral=.15),dict(sentado=.9,em_pe=.7),dict(puxar_o_ar=1.5,valsalva=.6),pico=.6),
 "mitral_vaza": sopro("sistole",0,1,"reto","soprado","aguda",3,dict(mitral=1,tricuspide=.5,aortico_acessorio=.3,axila=.7),dict(lado_esquerdo=1.2,deitado=1,sentado=.8,em_pe=.7),dict(apertar_as_maos=1.4,valsalva=.6,puxar_o_ar=1),["axila"]),
 "depois_do_clique": sopro("sistole",.55,1,"cresce","soprado","aguda",2,dict(mitral=1,tricuspide=.4,axila=.5),dict(em_pe=1.2,sentado=1.1,lado_esquerdo=1.1),dict(valsalva=1.2,agachar=.7),["axila"],depois_do_clique=True),
 "tricuspide_vaza": sopro("sistole",0,1,"reto","soprado","aguda",3,dict(tricuspide=1,aortico_acessorio=.4,mitral=.3),dict(sentado=.8,em_pe=.7),dict(puxar_o_ar=1.7,valsalva=.6)),
 "furo_no_septo": sopro("sistole",0,1,"reto","rude","media",4,dict(tricuspide=1,aortico_acessorio=.8,mitral=.5,pulmonar=.4,aortico=.3),None,dict(apertar_as_maos=1.4,valsalva=.6)),
 "aortica_vaza": sopro("diastole",.02,.75,"diminui","suspiro","aguda",2,dict(aortico_acessorio=1,aortico=.6,tricuspide=.6,pulmonar=.4,mitral=.3),dict(deitado=.45,sentado=.7,inclinado_a_frente=1.2,em_pe=.6),dict(soltar_o_ar=1.3,apertar_as_maos=1.4,agachar=1.8,valsalva=.6)),
 "mitral_estreita": sopro("diastole",.2,.75,"diminui","ruflar","grave",2,dict(mitral=1),dict(lado_esquerdo=1,deitado=.35,sentado=.1),dict(soltar_o_ar=1.2,valsalva=.6)),
 "reforco_no_fim": sopro("diastole",.74,.98,"cresce","ruflar","grave",3,dict(mitral=1),dict(lado_esquerdo=1,deitado=.35,sentado=.1),dict(soltar_o_ar=1.2,valsalva=.6)),
 "canal_aberto": sopro("continuo",0,1,"cresce_diminui","maquina","media",3,dict(pulmonar=1,aortico_acessorio=.5,aortico=.35,tricuspide=.25,mitral=.15)),
 "zumbido_das_veias": sopro("continuo",0,1,"cresce_diminui","suave","media",2,dict(pescoco=1,aortico=.3,pulmonar=.25),dict(deitado=.1,sentado=1),dict(puxar_o_ar=1.2)),
}
# Como se chama cada achado. Só a devolutiva e o treino mostram.
NOMES={"duas_no_ar":"desdobramento fisiológico da segunda bulha, que é normal","duas_sempre":"desdobramento fixo da segunda bulha","duas_sem_ar":"desdobramento paradoxal da segunda bulha","terceira":"terceira bulha","quarta":"quarta bulha",
 "clique":"clique da sístole","estalido":"estalido de abertura","atrito":"atrito pericárdico","fluxo":"sopro inocente, de fluxo","vibrante":"sopro inocente de Still","aortica_estreita":"sopro de estenose aórtica","aortica_espessa":"sopro de esclerose aórtica",
 "musculo":"sopro de cardiomiopatia hipertrófica","pulmonar_estreita":"sopro de estenose pulmonar","mitral_vaza":"sopro de insuficiência mitral","depois_do_clique":"sopro do prolapso da mitral","tricuspide_vaza":"sopro de insuficiência tricúspide",
 "furo_no_septo":"sopro de comunicação interventricular","aortica_vaza":"sopro de insuficiência aórtica","mitral_estreita":"ruflar da estenose mitral","canal_aberto":"sopro contínuo do canal arterial","zumbido_das_veias":"zumbido venoso, que é inocente"}
# Quem não aguenta deitar, ou não deve se levantar: é examinado na cadeira mesmo. As situações vêm de docs/casos/torax-e-abdome.md; as falas são inventadas.
NA_CADEIRA={("simone","com_frio"):"Não... não sei. Que frio.",("odete","a_filha_trouxe"):"Ela não se aguenta em pé.",("zilda","na_janela"):"Deitar? Não... Não consigo.",("luana","pulmao"):"Se eu levantar, me falta o ar.",("wesley","sufocando"):"Dei... tado... não...",("leandro","crise"):"Deitado eu não respiro.",("geraldo","pior"):"Deitar? Eu afogo.",("rita","reacao"):"Não consigo... levantar."}
# Treino: (nome, ritmo, FC, sons, o que muda nas bulhas, onde e como procurar, o que o som quer dizer)
def t(nome,sons,procure,porque,fc=72,**k): return dict(nome=nome,coracao=dict(ritmo=k.pop("ritmo","regular"),achados=[dict(som=s) for s in sons],**k),fc=fc,procure=procure,porque=porque)
TREINO=[
 ("Bulhas",[
  t("Coração normal",[],"Todos os focos. A primeira bulha é mais forte na ponta; a segunda, em cima.","A primeira é o fechamento da mitral e da tricúspide. A segunda, o da aórtica e da pulmonar. A sístole fica entre elas e é o silêncio mais curto."),
  t("Segunda bulha que se divide",["duas_no_ar"],"Foco pulmonar, pedindo para puxar o ar devagar.","Puxar o ar traz mais sangue para o lado direito, e a pulmonar fecha um pouco depois da aórtica. É normal."),
  t("Segunda bulha sempre dupla",["duas_sempre","fluxo"],"Foco pulmonar, com o ar cheio e com o ar solto.","O intervalo que não muda com a respiração lembra comunicação interatrial. O sopro suave é do excesso de sangue passando pela pulmonar."),
  t("Dupla só ao soltar o ar",["duas_sem_ar"],"Foco pulmonar, com o ar solto e preso.","É o contrário do normal: a aórtica fecha depois da pulmonar. Aparece no bloqueio do ramo esquerdo e na estenose aórtica grave."),
  t("Terceira bulha",["terceira"],"Ponta, deitado sobre o lado esquerdo, campânula encostada.","Logo depois da segunda. O sangue cai num ventrículo dilatado. Pode ser normal até uns 40 anos e na gestação; no adulto mais velho, fala a favor de insuficiência cardíaca.",96),
  t("Quarta bulha",["quarta"],"Ponta, deitado sobre o lado esquerdo, campânula encostada.","Logo antes da primeira. O átrio empurra sangue contra um ventrículo rígido. É sempre anormal e não existe na fibrilação atrial, porque o átrio não contrai."),
  t("Terceira e quarta juntas",["terceira","quarta"],"Ponta, lado esquerdo, campânula. Conte quatro tempos.","Com o coração acelerado, as duas se fundem num som só, no meio da diástole: o galope de soma.",92)]),
 ("Sopros na sístole",[
  t("Sopro de fluxo",["fluxo"],"Foco pulmonar, deitado; depois em pé.","Sangue rápido ou ralo por uma valva normal: gestação, anemia, febre. Diminui em pé. Não irradia.",88),
  t("Sopro vibrante da criança",["vibrante","duas_no_ar"],"Borda esquerda baixa, deitado; depois em pé.","Musical, curto, some em pé: é o sopro inocente de Still. Coração normal.",84),
  t("Estenose aórtica",["aortica_estreita","quarta"],"Foco aórtico e depois o pescoço, sentado.","Rude, cresce e diminui, sobe para as carótidas. Pico tardio, segunda bulha apagada e pulso lento sugerem doença importante, mas quem mede é o ecocardiograma.",b2=dict(volume=.35,unica=True),pulso="fraco e lento para subir"),
  t("Esclerose aórtica",["aortica_espessa","duas_no_ar"],"Foco aórtico, comparando a segunda bulha.","Curto, com pico cedo, e segunda bulha normal. A valva espessou, mas abre."),
  t("Cardiomiopatia hipertrófica",["musculo","quarta"],"Terceiro e quarto espaços, em pé ou fazendo força.","O obstáculo é o próprio músculo. Com menos sangue dentro, as paredes se encostam e o sopro aumenta. Quase todos os outros diminuem.",68,pulso="sobe rápido"),
  t("Estenose pulmonar",["pulmonar_estreita"],"Foco pulmonar, puxando o ar.","Vem do lado direito: aumenta quando a pessoa puxa o ar."),
  t("Insuficiência mitral",["mitral_vaza"],"Ponta e axila, deitado sobre o lado esquerdo.","Ocupa toda a sístole com a mesma força, porque a pressão no ventrículo é sempre maior que a do átrio. Vai para a axila.",76,b1=dict(volume=.6)),
  t("Prolapso da mitral",["clique","depois_do_clique"],"Ponta. Compare deitado e em pé.","Um estalo no meio da sístole e um sopro no fim dela. Em pé, os dois começam mais cedo."),
  t("Insuficiência tricúspide",["tricuspide_vaza"],"Borda esquerda baixa, puxando o ar.","Parece a mitral, mas aumenta quando a pessoa puxa o ar e não vai para a axila.",80),
  t("Comunicação interventricular",["furo_no_septo"],"Borda esquerda, quarto espaço.","Rude, em toda a sístole, forte o bastante para a mão sentir. Um furo pequeno faz mais barulho que um grande.",78)]),
 ("Sopros na diástole e contínuos",[
  t("Insuficiência aórtica",["aortica_vaza"],"Terceiro espaço à esquerda, inclinado à frente, ar solto e preso, diafragma.","Um suspiro que começa na segunda bulha e vai sumindo. É fácil de perder: num estudo, cardiologistas acharam 21% dos casos."),
  t("Estenose mitral",["estalido","mitral_estreita","reforco_no_fim"],"Ponta, deitado sobre o lado esquerdo, campânula só encostada.","Primeira bulha forte, estalido depois da segunda e um ruflar grave. O átrio reforça o som no fim da diástole.",70,b1=dict(volume=1.5)),
  t("Canal arterial aberto",["canal_aberto"],"Logo abaixo da clavícula esquerda.","Atravessa a segunda bulha sem parar, porque a aorta tem mais pressão que a pulmonar o tempo todo.",84),
  t("Zumbido das veias do pescoço",["zumbido_das_veias"],"Pescoço, sentado; depois deitado.","Contínuo, mas some ao deitar. É inocente, comum em criança.",86)]),
 ("Ritmo e atrito",[
  t("Fibrilação atrial",[],"Qualquer foco, com o dedo no punho.","Irregular sem padrão nenhum. Parte das batidas não enche o ventrículo e não chega ao punho.",104,ritmo="irregular sem padrão",pulso_no_punho=86),
  t("Batidas adiantadas",[],"Qualquer foco, com o dedo no pulso.","Uma batida vem antes da hora, e a seguinte demora. São extrassístoles; o eletrocardiograma diz de onde vêm.",ritmo="adiantados"),
  t("Atrito do pericárdio",["atrito"],"Borda esquerda baixa, inclinado à frente, ar solto.","Range como couro, em até três tempos. Vai e volta de uma hora para outra.",92)]),
]
def c(*sons,**k): return dict(ritmo=k.pop("ritmo","regular"),achados=[dict(som=s) if isinstance(s,str) else dict(som=s[0],grau=s[1]) for s in sons],**k)
NORMAL=c(); DIVIDE=c("duas_no_ar"); B3=c("terceira"); B4=c("quarta")
PACIENTES={"valdir":c(volume=.7),"renato":DIVIDE,"priscila":DIVIDE,"julia":DIVIDE,"igor":DIVIDE,"camila":c("fluxo"),"neide":c("fluxo"),"osvaldo":B4,"cida":B4,"zilda":B3,"otavio":c(volume=.5),"elza":c("fluxo"),"joel":B4,"marta":B4,"geraldo":B3,
 "livia":c("vibrante","duas_no_ar"),"thiago":c("musculo","quarta",pulso="sobe rápido"),"arlindo":c("aortica_estreita","quarta",pulso="fraco e lento para subir",b2=dict(volume=.35,unica=True),recusa=dict(agachar="Agachar? Do jeito que eu estou, não levanto mais.")),
 "norma":c("aortica_espessa","duas_no_ar"),"ivanilda":c("estalido","mitral_estreita",ritmo="irregular sem padrão",pulso_no_punho=86,b1=dict(volume=1.5)),"regina":c("mitral_vaza",b1=dict(volume=.6))}
VOLTAS={("neide","sangrou_de_novo"):c(("fluxo",1)),("neide","desmaiou"):c(("fluxo",1)),("neide","internou"):NORMAL,("neide","cuidada"):NORMAL,
 ("geraldo","compensado"):NORMAL,("geraldo","do_hospital"):NORMAL,("geraldo","melhor"):NORMAL,("zilda","feira"):NORMAL,("zilda","um_travesseiro"):NORMAL,("elza","pequena"):c(("fluxo",1)),("elza","bolo_de_fuba"):NORMAL,("nilton","fraco"):B3}
T3="Ritmo regular em 3 tempos. Um som grave logo depois da segunda bulha, na ponta. Sem sopros."
TF="Ritmo regular em 2 tempos. Sopro suave e curto no meio da sístole, no segundo espaço à esquerda."
T4="Ritmo regular. Um som grave e fraco logo antes da primeira bulha, na ponta. Sem sopros."
TEXTOS={ # os seis do lote 12: a descrição completa, sem o nome
 "livia":"Ritmo regular em 2 tempos. Sopro curto e musical no começo da sístole, no quarto espaço à esquerda, que não vai a lugar nenhum e quase some em pé.",
 "thiago":"Ritmo regular. Sopro rude no meio da sístole, no terceiro e no quarto espaços à esquerda, que não vai para o pescoço e aumenta em pé.",
 "arlindo":"Ritmo regular. Sopro rude na sístole, mais forte no segundo espaço à direita, que demora a chegar ao pico e vai para o pescoço. Segunda bulha apagada.",
 "norma":"Ritmo regular em 2 tempos. Sopro suave e curto na sístole, no segundo espaço à direita, sem ir para o pescoço. A segunda bulha se divide ao puxar o ar.",
 "ivanilda":"Ritmo irregular, sem padrão. Primeira bulha forte. Um estalo logo depois da segunda e um sopro grave na diástole, na ponta, só com a campânula.",
 "regina":"Ritmo regular. Primeira bulha fraca. Sopro agudo que ocupa toda a sístole com a mesma força, mais forte na ponta, e vai para a axila."}
def _texto(cor): # o que está escrito no caso; o nome do achado não aparece
    s=[a["som"] for a in cor["achados"]]; return T3 if "terceira" in s else T4 if "quarta" in s else TF if "fluxo" in s else None
def por(caso):
    n="Ausculta cardíaca"
    if caso["id"]=="camila": caso["gestante"]=True
    base=caso["coracao"]=PACIENTES.get(caso["id"],NORMAL)
    if caso["id"] in TEXTOS: # o achado é o mesmo em todas as voltas; só a frequência muda
        caso["exame"][n]=f"{TEXTOS[caso['id']]} FC {caso['pressao']['frequencia']} bpm."
        for v in caso["retorno"]["versoes"]:
            if "pressao" in v: v.setdefault("exame",{})[n]=f"{TEXTOS[caso['id']]} FC {v['pressao']['frequencia']} bpm."
            if caso["id"]=="ivanilda" and "pressao" in v: v["coracao"]=dict(pulso_no_punho=v["pressao"]["frequencia"]-(4 if v["nome"]=="anticoagulada" else 14))
        return
    if n in caso["exame"] and _texto(base): caso["exame"][n]=f"{_texto(base)} FC {caso['pressao']['frequencia']} bpm."
    for v in caso["retorno"]["versoes"]:
        cor=VOLTAS.get((caso["id"],v["nome"]),base)
        if cor is not base: v["coracao"]=cor
        if (caso["id"],v["nome"]) in NA_CADEIRA: v["na_cadeira"]=NA_CADEIRA[(caso["id"],v["nome"])]
        fc=v.get("pressao",caso["pressao"])["frequencia"]
        if _texto(cor): v.setdefault("exame",{})[n]=f"{_texto(cor)} FC {fc} bpm."
        elif _texto(base) and n not in v.get("exame",{}): v.setdefault("exame",{})[n]=f"Ritmo regular em 2 tempos, sem sopros. FC {fc} bpm."
def escrever(pasta):
    torax.marcha.escrever(pasta)
    assert set(NOMES)|{"reforco_no_fim"}==set(SONS); json.dump(dict(sons=SONS,nomes=NOMES,treino=[dict(grupo=g,itens=l) for g,l in TREINO+torax.TREINO+torax.pernas.TREINO+torax.pescoco.TREINO+torax.boca.TREINO+[("Marcha",torax.marcha.TREINO)]+torax.reflexos.TREINO+torax.maos.TREINO]),open(pasta+"coracao.json","w",encoding="utf-8",newline="\n"),ensure_ascii=False,indent=1)
