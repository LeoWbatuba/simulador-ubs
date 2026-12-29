# O que as famílias de consulta curta têm em comum. Uma família são seis pessoas com a mesma frase de entrada e condutas diferentes.
# Cada arquivo de família (garganta.py, queimacao.py, inchaco.py, sopro.py) traz as perguntas, o exame, as seis pessoas e os caminhos de teste.
from dados import *
import falas
def imc(kg,m): return "Balança: peso %d kg, altura %s m, IMC %s kg/m²"%(kg,('%.2f'%m).replace('.',','),('%.1f'%(kg/m**2)).replace('.',','))
def pa(s,d,f): return dict(sistolica=s,diastolica=d,frequencia=f)
def acao(r,*a): return dict(acao={r:list(a)})
def aval(dados,principal,porque,dif=None,seg=(),plano=(),evitar=(),nota=None,exames=()):
    a=dict(dados=list(dados),principal=principal,porque=porque,seguranca=list(seg),plano=list(plano),evitar=list(evitar))
    if dif: a['diferenciais']=dif
    if nota: a['nota']=nota
    if exames: a['dados_do_exame']=list(exames)
    return a
def um(*x): return {a:dict(vale=1) for a in x}
def parte(vale,nota): return dict(vale=vale,nota=nota)
def d(porque,*pista): return dict(porque=porque,pista=list(pista))
SO=["Subjetivo"]; SIM=("Não.",N); SOS=[SAMU,HOSP]
ANALG=["Paracetamol","Dipirona"]
AMOX="Amoxicilina"; CLAV="Amoxicilina-clavulanato"; BENZ="Penicilina benzatina"; AZI="Azitromicina"; CEFA="Cefalexina"; CLINDA="Clindamicina"; CLARI="Claritromicina"
PENIC=[AMOX,CLAV,BENZ]; BETA=PENIC+[CEFA]; MACRO=[AZI,CLARI]; ATB=BETA+MACRO+[CLINDA]
OME="Omeprazol"; NAP="Naproxeno"; IBU="Ibuprofeno"; AAS="Ácido acetilsalicílico"; NITRATO="Isossorbida sublingual"; FURO="Furosemida"; HCTZ="Hidroclorotiazida"; ADRE="Adrenalina"; PILULA="Pílula combinada"
DIUR=[FURO,HCTZ]
COMO="Ensinar como tomar ou usar"; CARTA="Carta com o quadro e os horários"; COMPANHIA="Repouso e companhia até o socorro"; PRESSA_EX="Pedir com prioridade e acompanhar"
ESPORTE="Sem esporte de contato"; CAMISINHA="Camisinha até o resultado"; SAE="Vincular ao serviço de HIV"; PARC="Avisar e tratar as parcerias"
PARAR="Parar o esporte até a avaliação"; LIBERA="Liberar o esporte por escrito"; EVITA="Evitar esforço e direção"; PARENTES="Avaliar pais, irmãos e filhos"; CDENT="Carta para o dentista"; ADIA="Adiar o dentista até o exame"
MEL="Mel e líquidos mornos"; MASC="Máscara e janela aberta"; CONTATO="Examinar quem mora junto"; FUMO="Apoiar a parada do cigarro"
JANTAR="Cabeceira alta e jantar cedo"; MEIA="Meia de compressão"; ELEVAR="Elevar as pernas"; PESAR="Pesar-se todo dia"; CANETA="Marcar a borda com caneta"; FRIEIRA="Tratar a micose dos pés"; METODO="Trocar o método contraceptivo"
def temp(t,fr,sat): return "Temperatura %s °C. FR %d irpm. Saturação %d%% em ar ambiente."%(t,fr,sat)
def cor(fc,t="Ritmo regular em 2 tempos, sem sopros."): return "%s FC %d bpm."%(t,fc)
PULMAO="Murmúrio vesicular presente, sem ruídos adventícios."
SEC_FIXAS={"Ausculta cardíaca":["Objetivo","FC"],"Temperatura e SpO2":["Objetivo","Temp.","FR","Sat"]}
class Familia:
    """perguntas e retorno: [(id, nome no prontuário, pergunta, [(no botão, outra redação), ...])]; exame: {nome: texto de quem não tem nada}"""
    def __init__(s,tema,fala,pede,perguntas,porque,retorno,critica_retorno,exame,depois=None):
        s.tema,s.fala,s.pede,s.perguntas,s.porque,s.retorno,s.critica,s.exame,s.depois=tema,fala,pede,perguntas,porque,retorno,critica_retorno,exame,depois or {}
        s.gente=[]; s.caminhos={}; s.boas={}; s.pares=[]
    def pessoa(s,id,nome,idade,prof,gen,cara,respostas,exame,pressao,balanca,historico,avaliacao,mapa,versoes,criticas,porque,proprias,aparencia,caminhos,boa,
               troca={},r_extra=(),r_criticas=None,revela={},r_revela={},braco=None,andar=None,fala=None,recepcao="",quem={},**k):
        assert len(respostas)==len(s.perguntas),(id,len(respostas))
        P=[troca.get(p[0],p) for p in s.perguntas]
        ex={**s.exame,**exame}; assert set(ex)==set(s.exame),(id,set(ex)^set(s.exame))
        c=dict(id=id,nome=nome,identificacao=f"{nome}, {idade} anos, {prof}",retrato=f"res://arte/{id}.png",curta=True,genero=gen,tema=s.tema,
         falas=[[cara,fala or s.fala]],pressao=pressao,balanca=balanca,recepcao=f"Recepção: {nome}, {idade} anos, {gen}, {prof}. {recepcao}{s.pede}",historico=historico,
         exame=ex,exame_secoes={e:SEC_FIXAS.get(e,["Objetivo"]) for e in ex},criticas=criticas,
         perguntas={"Consulta":[q(p[0],p[1],p[2],r,cr,SO,**({'revela':revela[p[0]]} if p[0] in revela else {})) for p,(r,cr) in zip(P,respostas)]},avaliacao=avaliacao,exames=k.pop('exames',{}),**k)
        if s.depois: c['exame_depois']=s.depois
        R_=list(s.retorno)+[tuple(x)+([],) if len(x)==3 else x for x in r_extra]
        c['retorno']=dict(temas=[],criticas=r_criticas or s.critica,versoes=versoes,perguntas=[dict(id='r_'+a,rotulo=b,pergunta=t,**({'revela':r_revela[a]} if a in r_revela else {})) for a,b,t,_ in R_])
        c['aparencia']=dict(zip(("calca","pele","sapato"),aparencia)); c['braco']=braco or dict(circunferencia=30); c['andar']=andar or {}
        falas.por_familia(c,{p[0]:p[3] for p in P},{'r_'+a:o for a,_,_,o in R_},(("p_porque",)+tuple(s.porque)+(porque,)),proprias)
        ids={x['id'] for t in c['perguntas'].values() for x in t}|set(ex)|{'PA'}; esperados={list(avaliacao['principal'])[0]}|set(avaliacao.get('diferenciais',{}))
        for t in c['perguntas'].values(): # quem veio junto responde só o que está em "quem"; "fala" é a frase de entrada
            for x in t:
                if x['id'] in quem: x['quem']=quem[x['id']]
        if 'fala' in quem: c['falas'][0].append(quem['fala'])
        assert set(quem)<=ids|{'fala'},(id,set(quem)-ids)
        assert set(mapa)==esperados,(id,set(mapa)^esperados)
        assert all(x[1:] in ids and x[0] in '+-' for l in mapa.values() for x in l),(id,[x for l in mapa.values() for x in l if x[1:] not in ids])
        avaliacao['mapa']=mapa
        s.gente.append(c); s.caminhos[id]=caminhos; s.boas[id]=boa
        return c
# condutas de exemplo, para o teste e para o modo desenvolvedor
def c_(remedios=None,em_uso=None,exames=(),cuidados=(),escada=None): return dict(remedios=remedios or {},em_uso=em_uso or {},exames=list(exames),cuidados=list(cuidados),**(dict(escada=escada) if escada else {}))
def folha(conduta,**errado): return dict(conduta,receitas=errado) # o que está escrito diferente do certo. Sem isso, a receita do exemplo sai certa (Receita.completar)
def desce(r,de,*degraus): return dict(em_uso={r:"Reduzir"},escada={r:dict(de=de,degraus=list(degraus))}) # a redução em gotas, um degrau a cada duas semanas
def boa_(principal,difs,retorno,*a,**k): return dict(c_(*a,**k),principal=principal,certeza="Hipótese",diferenciais=difs,retorno=retorno)
def susp(*n): return {x:"Suspender" for x in n}
DIP={"Dipirona":"500 mg de 6 em 6 horas, se doer"}; PAR={"Paracetamol":"500 mg de 6 em 6 horas, se doer"}
