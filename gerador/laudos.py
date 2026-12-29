# A folha que o laboratório manda. MODELOS diz as linhas de cada exame, com a referência. LIDOS diz o que cada resultado escrito nos casos muda nessas linhas.
# O que não está escrito é preenchido por scripts/laudo.gd dentro da faixa, sempre igual para a mesma pessoa. Nada sai marcado como alterado: quem olha é quem joga.
# As fontes e o que foi inventado estão em docs/casos/exames.md.
import json, os
# ---------- linhas
def n_(nome,un,casas,faixa,tipico,mulher=None,t_mulher=None,ref=None): # número. faixa: (min, max), com None no lado que não tem limite; tipico: de onde sai o valor de quem não tem nada
    x=dict(n=nome,u=un,c=casas,f=dict(m=list(faixa),f=list(mulher or faixa)),t=dict(m=list(tipico),f=list(t_mulher or tipico)))
    if ref: x['r']=ref
    return x
def p_(nome,normal,ref=""): return dict(n=nome,p=normal,r=ref) # palavra: qualquer outra coisa no lugar é um achado
def frases(*l): return [dict(s=x) for x in l]
SEM="Não detectado"; NR="Não reagente"
from sentidos import SENTIDO
MODELOS={
 "Hemograma":[n_("Hemácias","mi/mm³",2,(4.3,5.8),(4.6,5.4),(3.9,5.1),(4.2,4.9)),n_("Hemoglobina","g/dL",1,(13,17),(13.8,15.8),(12,16),(12.6,14.6)),n_("Hematócrito","%",1,(39,52),(42,47),(35,47),(38,43)),
   n_("VCM","fL",0,(80,100),(85,95)),n_("HCM","pg",1,(26,33),(28,31.5)),n_("RDW","%",1,(11.5,15),(12.4,14.2)),n_("Leucócitos","/mm³",0,(4000,11000),(5200,8600)),n_("Neutrófilos","%",0,(40,70),(50,64)),n_("Linfócitos","%",0,(20,45),(26,38)),
   n_("Plaquetas","mil/mm³",0,(150,400),(190,310))],
 "Glicemia de jejum":[n_("Glicose","mg/dL",0,(70,99),(78,94))],
 "Creatinina":[n_("Creatinina","mg/dL",1,(.7,1.3),(.8,1.1),(.5,1.1),(.6,.9)),dict(n="Filtração estimada",u="mL/min",c=0,k="tfg",r="acima de 60")],
 "Sódio":[n_("Sódio","mEq/L",0,(135,145),(138,142))],
 "Potássio":[n_("Potássio","mEq/L",1,(3.5,5.1),(3.9,4.6))],
 "Aldosterona e renina":[n_("Aldosterona","ng/dL",0,(3,23),(6,14)),n_("Renina","mUI/L",1,(4.4,46),(9,28))],
 "TSH":[n_("TSH","mUI/L",1,(.4,4.5),(1.2,2.9))],
 "Vitamina B12":[n_("Vitamina B12","pg/mL",0,(200,900),(310,560))],
 "Ferritina":[n_("Ferritina","ng/mL",0,(30,400),(80,190),(15,150),(35,90))],
 "Perfil lipídico":[n_("Colesterol total","mg/dL",0,(None,190),(150,185)),n_("HDL","mg/dL",0,(40,None),(44,58)),n_("LDL","mg/dL",0,(None,130),(84,112),ref="conforme o risco"),n_("Triglicerídeos","mg/dL",0,(None,150),(70,130))],
 "Albumina":[n_("Albumina","g/dL",1,(3.5,5.2),(4,4.7))],
 "Dímero-D":[n_("Dímero-D","ng/mL",0,(None,500),(140,360))],
 "INR":[n_("INR","",1,(.8,1.2),(.9,1.1))],
 "Enzimas do fígado":[n_("TGO","U/L",0,(None,40),(17,29)),n_("TGP","U/L",0,(None,40),(15,31)),n_("Gama-GT","U/L",0,(None,60),(16,38)),n_("Fosfatase alcalina","U/L",0,(40,130),(58,96)),n_("Bilirrubina total","mg/dL",1,(None,1.2),(.4,.9))],
 "Litemia":[p_("Lítio","Não detectado","0,6 a 1,2 em quem toma")],
 "Exame de urina":[n_("Densidade","",0,(1005,1030),(1010,1022)),n_("pH","",1,(5,8),(5.5,6.5)),p_("Proteína","Ausente","ausente"),p_("Glicose","Ausente","ausente"),p_("Nitrito","Negativo","negativo"),n_("Leucócitos","por campo",0,(None,5),(1,3)),n_("Hemácias","por campo",0,(None,3),(0,2)),p_("Bactérias","Raras","raras")],
 "Urocultura":[p_("Crescimento","Nenhum em 48 horas","nenhum")],
 "Proteína e creatinina na urina":[n_("Proteína por creatinina","g/g",1,(None,.2),(.1,.1))],
 "Teste para dengue":[p_("Antígeno NS1",NR,"não reagente")],
 "Teste molecular para tuberculose":[p_("Material","Escarro, boa amostra","boa amostra"),p_("DNA do bacilo",SEM,"não detectado")],
 "Teste rápido de HIV":[p_("Anticorpos contra o HIV",NR,"não reagente")],
 "Carga viral do HIV":[p_("Cópias por mL","Não detectadas","não detectadas")],
 "Teste rápido de sífilis":[p_("Teste treponêmico",NR,"não reagente")],
 "Testes de hepatite B e C":[p_("Hepatite B (HBsAg)",NR,"não reagente"),p_("Hepatite C (anti-HCV)",NR,"não reagente")],
 "Teste molecular de gonococo e clamídia":[p_("Gonococo",SEM,"não detectado"),p_("Clamídia",SEM,"não detectado")],
 "Pesquisa de H. pylori":[p_("Antígeno nas fezes","Negativo","negativo")],
 "Toxina do C. difficile":[p_("Toxinas A e B","Não detectadas","não detectadas")],
 "Teste de gravidez":[p_("Beta-hCG","Negativo","negativo")],
 "ECG":[p_("Ritmo","Sinusal","sinusal"),n_("Frequência","bpm",0,(50,100),(62,82)),n_("Intervalo PR","ms",0,(120,200),(140,172)),n_("QRS","ms",0,(None,110),(82,98)),n_("QT corrigido","ms",0,(None,450),(392,428),(None,460),(400,438)),
   p_("Ondas Q","Só as de sempre","sem Q larga"),p_("Voltagem","Habitual","habitual"),p_("Segmento ST","Na linha de base","na linha de base"),p_("Onda T","Para cima onde se espera","para cima")],
 "MAPA de 24 horas":[p_("Média de 24 horas","118/72 mmHg","abaixo de 130/80"),p_("Média acordado","122/76 mmHg","abaixo de 135/85"),p_("Média dormindo","106/62 mmHg","abaixo de 120/70"),p_("Queda no sono","13%","10% ou mais")],
 "Ecocardiograma":[n_("Fração de ejeção","%",0,(52,None),(60,68),(54,None),(61,69)),n_("Septo","mm",0,(None,10),(8,9),(None,9),(7,8)),n_("Átrio esquerdo","mm",0,(None,40),(32,37),(None,38),(30,35)),*frases("Ventrículo esquerdo de tamanho normal, contraindo por igual.","Valva aórtica com três folhetos, abre e fecha bem.","Valva mitral de aspecto normal.")],
 "Radiografia":frases("Radiografia do tórax, de frente e de perfil.","Pulmões com transparência normal.","Coração de tamanho normal.","Diafragma e cantos inferiores livres.","Ossos visíveis sem alterações."),
 "Ultrassom de abdome":frases("Fígado de tamanho e textura normais.","Vesícula de parede fina, sem cálculos.","Baço e pâncreas de aspecto normal.","Rins sem cálculos nem dilatação.","Bexiga de parede lisa. Sem líquido livre."),
 "Doppler das pernas":frases("Veias profundas das duas pernas fecham com a compressão, sem trombo.","Veias safenas sem refluxo.","Artérias com fluxo de três fases até os pés."),
 "Índice tornozelo-braço":[n_("Perna direita","",2,(.91,1.4),(1.02,1.14)),n_("Perna esquerda","",2,(.91,1.4),(1.02,1.14))],
 "Tomografia de crânio":frases("Sem sangramento.","Sem áreas de infarto nem lesões que ocupem espaço.","Ventrículos e sulcos de tamanho esperado para a idade."),
 "Ressonância":frases("Encéfalo sem lesões que ocupem espaço.","Sem áreas de infarto recente.","Ventrículos e sulcos de tamanho esperado para a idade."),
 "Teste de isquemia":frases("Esteira por nove minutos.","Sem sintomas durante o esforço.","Pressão subiu como se espera.","Segmento ST sem mudança.","Interrompido por cansaço nas pernas."),
 "Endoscopia":frases("Esôfago de mucosa rosada, sem erosões.","Estômago de mucosa lisa, sem lesões.","Duodeno de aspecto normal."),
 "Colonoscopia":frases("Aparelho até o ceco, com bom preparo.","Mucosa normal em todo o trajeto.","Sem pólipos nem lesões."),
 "Polissonografia":[n_("Pausas por hora","",0,(None,4),(1,3),ref="menos de 5"),n_("Menor saturação","%",0,(90,None),(91,94)),n_("Eficiência do sono","%",0,(80,None),(84,91))],
 "Espirometria":[n_("VEF1/CVF depois da bombinha","",2,(.7,None),(.78,.86)),n_("VEF1, do previsto","%",0,(80,None),(88,104)),n_("CVF, do previsto","%",0,(80,None),(88,104)),p_("Resposta à bombinha","3%, 90 mL","menos de 12% ou de 200 mL")],
}
SETOR={"Radiografia":"Imagem","Ultrassom de abdome":"Imagem","Doppler das pernas":"Imagem","Tomografia de crânio":"Imagem","Ressonância":"Imagem","ECG":"Métodos gráficos","MAPA de 24 horas":"Métodos gráficos","Ecocardiograma":"Métodos gráficos","Teste de isquemia":"Métodos gráficos",
 "Polissonografia":"Métodos gráficos","Espirometria":"Métodos gráficos","Índice tornozelo-braço":"Métodos gráficos","Endoscopia":"Endoscopia","Colonoscopia":"Endoscopia"} # os outros são do laboratório
# ---------- dias, no jogo. A fila de verdade costuma ser maior, e muda de cidade para cidade
DEMORA={"Hemograma":2,"Glicemia de jejum":2,"Creatinina":2,"Sódio":2,"Potássio":2,"Exame de urina":2,"Dímero-D":1,"INR":2,"ECG":1,"Radiografia":2,"Teste de gravidez":1,"Teste para dengue":1,"Teste rápido de HIV":1,"Teste rápido de sífilis":1,"Testes de hepatite B e C":1,"Toxina do C. difficile":2,
 "Albumina":3,"Enzimas do fígado":3,"Perfil lipídico":3,"Proteína e creatinina na urina":3,"Urocultura":3,"Litemia":3,"Teste molecular para tuberculose":3,"TSH":5,"Vitamina B12":5,"Ferritina":5,"Teste molecular de gonococo e clamídia":5,"Aldosterona e renina":7,"Pesquisa de H. pylori":7,"Carga viral do HIV":10,
 "Índice tornozelo-braço":7,"Doppler das pernas":7,"Ultrassom de abdome":10,"Ecocardiograma":14,"MAPA de 24 horas":14,"Espirometria":14,"Endoscopia":14,"Teste de isquemia":14,"Tomografia de crânio":21,"Ressonância":45,"Colonoscopia":42,"Polissonografia":70}
assert set(DEMORA)==set(MODELOS),set(DEMORA)^set(MODELOS)
# ---------- o que cada resultado escrito quer dizer na folha
# "=" na frente: fica fora da faixa e não muda nada, e a nota diz por quê. "*" na frente de uma frase: é ela que importa. "obs" é o rodapé do laboratório; "jejum", as horas informadas.
def L(obs=None,notas=None,jejum=None,ref=None,frases=None,**x):
    d={}
    if x: d['v']={k.replace('_',' '):str(v) for k,v in x.items()}
    for a,b in (('obs',obs),('notas',notas),('jejum',jejum),('ref',ref),('frases',list(frases) if frases else None)):
        if b: d[a]=b
    return d
def R(pares,**k): d=L(**k); d['v']={a:str(b) for a,b in pares.items()}; return d
def F(*l,**k): return L(frases=l,**k)
H="Hemoglobina"; VC="VCM"; RD="RDW"; LE="Leucócitos"; NE="Neutrófilos"; LI="Linfócitos"; PL="Plaquetas"; HT="Hematócrito"
UM_EM_VINTE="Um pouco fora, com todo o resto no lugar. A faixa é feita para deixar de fora um em cada vinte saudáveis."
def hemo(hb=None,**x):
    d={} if hb is None else {H:hb}
    d.update(x); return R(d)
def cultura(sens,res): return dict(v={"Crescimento":"Escherichia coli","Contagem":"mais de 100 mil UFC/mL"},extra=[["Contagem","até 10 mil"]]+[[a,""] for a in sens+res],s=sens,re=res)
NIT="Nitrofurantoína"; FOS="Fosfomicina"; CIP="Ciprofloxacino"; SMX="Sulfametoxazol com trimetoprima"; CEFX="Cefalexina"; CFT="Ceftriaxona"; AMP="Ampicilina"
CRIAN="Creatinina"
def cr(v,**k): return R({CRIAN:v},**k)
def k(v,**x): return R({"Potássio":v},**x)
def na(v): return R({"Sódio":v})
def ts(v,**x): return R({"TSH":v},**x)
def gl(v,jejum=10,**x): return R({"Glicose":v},jejum=jejum,**x)
def mapa(m,a,d,q,**x): return R({"Média de 24 horas":m+" mmHg","Média acordado":a+" mmHg","Média dormindo":d+" mmHg","Queda no sono":q},**x)
def ecg(**x): return R({a.replace('_',' '):b for a,b in x.items()})
NORMAIS={"Sem alterações.","sem alterações.","normal.","dentro do esperado.","dentro do esperado, em repouso.","sem crescimento.","não detectado.","não detectada.","não reagente.","não reagentes.","negativo.","negativa.","menos de 5 eventos por hora.","dentro do esperado para a idade e a altura.","normal para a idade."}
LIDOS={
 "Hemograma":{
  "hemoglobina 13,1 g/dL (referência 12 a 16).":hemo("13,1"),"hemoglobina 15,4 g/dL (referência 13 a 17).":hemo("15,4"),"hemoglobina 12,6 g/dL (referência 12 a 16).":hemo("12,6"),
  "hemoglobina 8,2 g/dL (referência 12 a 16).":hemo("8,2",VCM="78",RDW="16,8",Plaquetas="412"),"hemoglobina 11,4 g/dL (referência 12 a 16).":hemo("11,4",VCM="84"),
  "hematócrito 45%, plaquetas 141 mil (referência 150 a 450 mil).":hemo(Hematócrito="45",Plaquetas="141",Leucócitos="3.400"),"hematócrito 42%, plaquetas 148 mil (referência 150 a 450 mil).":hemo(Hematócrito="42",Plaquetas="148"),
  "hematócrito 51%, plaquetas 48 mil (referência 150 a 450 mil).":R({HT:"*51",PL:"48",LE:"2.900"},notas={HT:"Subiu de 45% para 51%. Ainda cabe na faixa, e é a subida que mostra o plasma saindo dos vasos."}),
  "hematócrito 48%, plaquetas 104 mil (referência 150 a 450 mil).":R({HT:"*48",PL:"104"},notas={HT:"Cabe na faixa. O que importa é ter subido."}),
  "hematócrito 44%, plaquetas 128 mil (referência 150 a 450 mil).":hemo(Hematócrito="44",Plaquetas="128",Leucócitos="3.100"),"hematócrito 43%, plaquetas 112 mil (referência 150 a 450 mil).":hemo(Hematócrito="43",Plaquetas="112"),
  "hemoglobina 11,6 g/dL (na gestação, a partir de 11).":R({H:"=11,6",HT:"=34,6"},notas={H:"A faixa impressa é a de quem não está grávida. Na gestação, o limite é 11.",HT:"Cai na gestação, porque o plasma aumenta mais que as hemácias."}),
  "linfócitos atípicos de 18%, hemoglobina 13,2 g/dL (referência 12 a 16).":dict(R({H:"13,2",LI:"52",NE:"38","Linfócitos atípicos":"18%"}),extra=[["Linfócitos atípicos","ausentes"]]),
  "leucócitos 3.200 por mm³ (referência 4.000 a 11.000), plaquetas 138 mil (referência 150 a 450 mil).":R({LE:"3.200",LI:"18",PL:"138"}),
  "hemoglobina 13,4 g/dL (referência 12 a 16).":R({H:"13,4",RD:"=15,3"},notas={RD:UM_EM_VINTE}),
  "hemoglobina 10,1 g/dL (referência 12 a 16).":hemo("10,1",VCM="76",RDW="17,1"),"hemoglobina 8,4 g/dL (referência 12 a 16).":hemo("8,4",VCM="71",RDW="18,6",Plaquetas="438"),
  "hemoglobina 14,6 g/dL (referência 13 a 17).":hemo("14,6"),"hemoglobina 15,1 g/dL (referência 13 a 17).":R({H:"15,1",LE:"=11.200"},notas={LE:"Pouco acima, sem febre nem queixa que aponte infecção. Fumo e café da manhã corrido também fazem isso."}),
  "hemoglobina 13,0 g/dL (referência 12 a 16).":hemo("13,0"),"14.200 leucócitos por mm³ (referência 4.000 a 11.000).":R({LE:"14.200",NE:"82",LI:"=12"},notas={LI:"A porcentagem cai porque os neutrófilos subiram."}),
  "leucócitos 17 mil (referência 4 a 11 mil).":R({LE:"17.000",NE:"86",LI:"=9"},notas={LI:"A porcentagem cai porque os neutrófilos subiram."}),"hemoglobina 11,2 g/dL (referência 12 a 16).":hemo("11,2",VCM="82"),
  "normal.":R({}),"leucócitos 14.200 (referência 4 a 11 mil).":R({LE:"14.200",NE:"84",LI:"=11"},notas={LI:"A porcentagem cai porque os neutrófilos subiram."}),
  "plaquetas 92 mil (referência 150 a 400 mil).":R({PL:"92",VC:"101",H:"=12,7"},notas={H:"Um pouco abaixo. As plaquetas e o tamanho das hemácias dizem mais."}),
  "hemoglobina 9,2 g/dL (referência 12 a 16).":hemo("9,2",VCM="87",Leucócitos="10.200"),"hemoglobina 8,2 g/dL, hemácias pequenas (referência 12 a 16).":hemo("8,2",VCM="68",RDW="18,9",Plaquetas="431"),
  "hemoglobina 10,6 g/dL (referência 12 a 16).":hemo("10,6",VCM="77",RDW="20,4"),"hemoglobina 7,9 g/dL, hemácias pequenas (referência 12 a 16).":hemo("7,9",VCM="67",RDW="19,2",Plaquetas="446"),
  "hemoglobina 8,5 g/dL, hemácias pequenas (referência 12 a 16).":hemo("8,5",VCM="69",RDW="18,8",Plaquetas="424"),"hemoglobina 10,9 g/dL (referência 12 a 16).":hemo("10,9",VCM="78",RDW="21,0"),
  "hemoglobina 7,4 g/dL, hemácias pequenas (referência 12 a 16).":hemo("7,4",VCM="65",RDW="19,9",Plaquetas="458"),
  "hemoglobina 14,4 g/dL (referência 13 a 17), plaquetas 231 mil (referência 150 a 450).":hemo("14,4",Plaquetas="231"),"hemoglobina 14,6 g/dL (referência 13 a 17), plaquetas 236 mil (referência 150 a 450).":hemo("14,6",Plaquetas="236"),
  "hemoglobina 9,8 g/dL (referência 13 a 17), plaquetas 228 mil.":hemo("9,8",Plaquetas="228",VCM="89"),"leucócitos 16.400 (referência 4.000 a 11.000), hemoglobina 13,0 g/dL.":R({LE:"16.400",NE:"85",LI:"=10",H:"13,0"},notas={LI:"A porcentagem cai porque os neutrófilos subiram."}),
  "hemoglobina 12,8 g/dL, glóbulos vermelhos grandes (VCM 104 fL, referência 80 a 100). Plaquetas 138 mil.":R({H:"=12,8",VC:"104",PL:"138"},notas={H:"Quase no limite. O tamanho das hemácias é que chama atenção."}),
  "plaquetas 88 mil. Observação: agregados de plaquetas na lâmina.":R({H:"13,8",PL:"88"},obs="Agregados de plaquetas vistos na lâmina. A contagem da máquina pode estar abaixo da real."),
  "hemoglobina 13,8 g/dL, plaquetas 226 mil. Colhido em tubo com citrato.":R({H:"13,8",PL:"226"},obs="Plaquetas contadas em tubo com citrato. Sem agregados.")},
 "Glicemia de jejum":{**{f"{x} mg/dL (referência {r}).":gl(x) for x,r in (("88","70 a 99"),("96","70 a 99"),("92","70 a 99"),("97","70 a 99"),("198","70 a 99"),("151","70 a 99"),("94","até 99"),("86","até 99"))},
  "110 mg/dL (referência 70 a 99).":gl("110",11),"121 mg/dL (referência 70 a 99). Jejum informado: 2 horas.":gl("121",2)},
 "Creatinina":{**{x:cr(x.split()[0]) for x in ("1,0 mg/dL (referência 0,7 a 1,3).","0,8 mg/dL (referência 0,6 a 1,1).","1,5 mg/dL (referência 0,7 a 1,3).","1,1 mg/dL (referência 0,7 a 1,3).","1,3 mg/dL (referência 0,7 a 1,3).","2,3 mg/dL (referência 0,7 a 1,3).","0,8 mg/dL (referência 0,5 a 1,1).",
   "1,1 mg/dL (referência 0,7 a 1,2).","1,2 mg/dL (referência 0,7 a 1,2).","0,9 mg/dL (referência 0,7 a 1,2).","1,6 mg/dL (referência 0,7 a 1,2).","1,7 mg/dL (referência 0,7 a 1,2).","1,5 mg/dL (referência 0,7 a 1,2).","1,3 mg/dL (referência 0,7 a 1,2).","0,9 mg/dL (referência 0,7 a 1,3).","0,9 mg/dL (referência 0,5 a 1,1).","1,3 mg/dL (referência 0,6 a 1,1).")},
  "1,9 mg/dL. Antes, 1,1 (referência 0,7 a 1,2).":cr("1,9")},
 "Sódio":{f"{x} mEq/L (referência 135 a 145).":na(x) for x in ("134","135","136","131","121","138","127","137","124","116","139")},
 "Potássio":{**{f"{x} {u} (referência 3,5 a {m}).":k(x) for x,u,m in (("4,2","mEq/L","5,0"),("3,6","mEq/L","5,0"),("5,1","mEq/L","5,0"),("4,4","mEq/L","5,0"),("4,8","mEq/L","5,0"),("5,8","mEq/L","5,0"),("4,3","mEq/L","5,1"),("3,2","mEq/L","5,1"),("4,6","mEq/L","5,1"),("5,4","mEq/L","5,1"),("5,9","mEq/L","5,1"),
   ("4,3","mmol/L","5,0"),("2,9","mmol/L","5,0"),("3,6","mmol/L","5,0"),("3,5","mmol/L","5,0"),("2,8","mmol/L","5,0"),("2,4","mmol/L","5,0"),("4,2","mmol/L","5,0"),("3,2","mEq/L","5,0"))},
  "6,1 mEq/L (referência 3,5 a 5,1). Observação: amostra com hemólise.":k("6,1",obs="Amostra com hemólise moderada. O potássio pode estar acima do real."),
  "5,8 mEq/L (referência 3,5 a 5,1). Observação: amostra com hemólise.":k("5,8",obs="Amostra com hemólise moderada. O potássio pode estar acima do real.")},
 "TSH":{**{f"{x} mUI/L (referência 0,4 a {m}).":ts(x) for x,m in (("2,3","4,5"),("2,1","4,5"),("3,1","4,5"),("1,8","4,5"),("2,1","4"),("2,0","4,5"),("2,2","4,5"),("2,4","4,5"),("1,9","4,5"))},"5,9 mUI/L (referência 0,4 a 4,5).":ts("5,9")},
 "Vitamina B12":{"410 pg/mL (referência 200 a 900).":R({"Vitamina B12":"410"})},
 "Ferritina":{"6 ng/mL (referência 15 a 150).":R({"Ferritina":"6"})},
 "Litemia":{"0,8 mEq/L (referência 0,6 a 1,2).":R({"Lítio":"=0,8 mEq/L"},obs="Colhido 12 horas depois da última dose.",notas={"Lítio":"Dentro da faixa de quem toma."})},
 "Albumina":{"1,9 g/dL (referência 3,5 a 5,0).":R({"Albumina":"1,9"}),"2,6 g/dL (referência 3,5 a 5,2).":R({"Albumina":"2,6"})},
 "Dímero-D":{"aumentado.":R({"Dímero-D":"1.840"})},
 "Proteína e creatinina na urina":{"7,8 g de proteína por g de creatinina (até 0,2).":R({"Proteína por creatinina":"7,8"})},
 "Perfil lipídico":{"colesterol total de 340 mg/dL.":R({"Colesterol total":"340","HDL":"52","LDL":"240","Triglicerídeos":"240"}),"LDL 162 mg/dL.":R({"Colesterol total":"240","HDL":"42","LDL":"162","Triglicerídeos":"180"})},
 "INR":{"2,4 (alvo de 2 a 3).":R({"INR":"2,4"},ref={"INR":[2,3,"alvo de 2 a 3"]}),"1,6 (alvo de 2 a 3).":R({"INR":"1,6"},ref={"INR":[2,3,"alvo de 2 a 3"]}),"1,6 (referência 0,8 a 1,2).":R({"INR":"1,6"})},
 "Enzimas do fígado":{"TGO 24 U/L, TGP 27 U/L (referência até 40).":R({"TGO":"24","TGP":"27"}),"gama-GT 212 U/L (referência até 60). TGO 88 e TGP 41 U/L (referência até 40).":R({"TGO":"88","TGP":"41","Gama-GT":"212"})},
 "Exame de urina":{"sem leucócitos nem nitrito.":R({}),"sem proteína nem sangue.":R({}),"sem sinais de infecção.":R({}),"sem alterações.":R({}),
  "proteína 4+, sem sangue nem leucócitos.":R({"Proteína":"4+"}),"leucócitos numerosos, nitrito negativo.":R({"Leucócitos":"60","Bactérias":"Numerosas","Hemácias":"8"}),"leucócitos numerosos, nitrito positivo.":R({"Leucócitos":"80","Bactérias":"Numerosas","Nitrito":"Positivo","Hemácias":"6"}),
  "leucócitos e nitrito presentes.":R({"Leucócitos":"=22","Bactérias":"=Numerosas","Nitrito":"=Positivo"},notas={x:"Quer dizer bactéria na urina. Sem sintoma de urina, na idade dela, isso não é doença." for x in ("Leucócitos","Bactérias","Nitrito")})},
 "Urocultura":{"Escherichia coli, mais de 100 mil colônias. Sensível a nitrofurantoína e fosfomicina. Resistente a ciprofloxacino e sulfametoxazol com trimetoprima.":cultura([NIT,FOS],[CIP,SMX]),
  "Escherichia coli, mais de 100 mil colônias. Sensível a nitrofurantoína, fosfomicina e ciprofloxacino. Resistente a sulfametoxazol com trimetoprima.":cultura([NIT,FOS,CIP],[SMX]),
  "Escherichia coli, mais de 100 mil colônias. Sensível a nitrofurantoína, fosfomicina e ciprofloxacino. Resistente a ampicilina.":cultura([NIT,FOS,CIP],[AMP]),
  "Escherichia coli, mais de 100 mil colônias. Sensível a ciprofloxacino e ceftriaxona. Resistente a sulfametoxazol com trimetoprima.":cultura([CIP,CFT],[SMX]),
  "Escherichia coli, mais de 100 mil colônias. Sensível a cefalexina, nitrofurantoína e fosfomicina.":cultura([CEFX,NIT,FOS],[]),
  "Escherichia coli, mais de 100 mil colônias. Resistente a ciprofloxacino.":dict(cultura([NIT,FOS],[CIP]),v={"Crescimento":"=Escherichia coli","Contagem":"=mais de 100 mil UFC/mL"},notas={"Crescimento":"Cresceu, e não há sintoma de urina. Tratar não ajuda, e escolhe a próxima bactéria.","Contagem":"Muita bactéria não é o mesmo que doença."}),
  "flora mista, abaixo de 10 mil colônias.":dict(R({"Crescimento":"=Três tipos de bactéria","Contagem":"abaixo de 10 mil UFC/mL"},obs="Sugere contaminação da coleta. Sem antibiograma.",notas={"Crescimento":"Muitos tipos em pouca quantidade é pele que caiu no pote, e não infecção."}),extra=[["Contagem","até 10 mil"]],s=["Contagem"])},
 "Teste para dengue":{"positivo.":R({"Antígeno NS1":"Reagente"})},
 "Teste molecular para tuberculose":{"não detectado. Pouco escarro.":R({"Material":"Saliva, pouco escarro"},obs="Material insuficiente. Um resultado negativo aqui não afasta a doença.")},
 "Carga viral do HIV":{"detectável, 1.200.000 cópias por mL.":R({"Cópias por mL":"1.200.000"}),"detectável, 48.000 cópias por mL.":R({"Cópias por mL":"48.000"})},
 "Teste rápido de HIV":{"reagente.":R({"Anticorpos contra o HIV":"Reagente"},obs="Resultado de triagem. Um segundo teste, de outro fabricante, confirma.")},
 "Teste rápido de sífilis":{"reagente.":R({"Teste treponêmico":"Reagente"},obs="Fica reagente pela vida toda, mesmo depois de tratar. Não serve para controle.")},
 "Teste molecular de gonococo e clamídia":{"gonococo detectado. Clamídia detectada.":R({"Gonococo":"Detectado","Clamídia":"Detectada"}),"gonococo não detectado. Clamídia detectada.":R({"Clamídia":"Detectada"}),"gonococo detectado. Clamídia não detectada.":R({"Gonococo":"Detectado"})},
 "Pesquisa de H. pylori":{"positiva.":R({"Antígeno nas fezes":"Positivo"})},
 "Toxina do C. difficile":{"presente.":R({"Toxinas A e B":"Detectadas"})},
 "Teste de gravidez":{"positivo.":R({"Beta-hCG":"Positivo"})},
 "ECG":{"ritmo sinusal, QRS 92 ms, QTc 430 ms (referência: QRS até 100, QTc até 460).":ecg(QRS="92",QT_corrigido="430"),
  "onda Q em D3 e aVF, segmento ST na linha de base.":ecg(Ondas_Q="Largas em D3 e aVF"),"onda Q na parede anterior, de infarto antigo.":ecg(Ondas_Q="Largas de V1 a V4",Frequência="88"),
  "normal, ritmo sinusal, FC 74 bpm.":ecg(Frequência="74"),"normal, ritmo sinusal, FC 70 bpm.":ecg(Frequência="70"),"normal, ritmo sinusal, FC 76 bpm.":ecg(Frequência="76"),
  "ondas Q profundas e ondas T invertidas de V4 a V6, D1 e aVL, FC 68 bpm.":ecg(Frequência="68",Ondas_Q="Fundas e finas, V4 a V6, D1, aVL",Voltagem="Alta",Onda_T="Para baixo, V4 a V6, D1, aVL"),
  "ritmo sinusal, voltagens altas, ST rebaixado em V5 e V6, FC 72 bpm.":ecg(Frequência="72",Voltagem="Alta",Segmento_ST="Rebaixado em V5 e V6"),
  "sem ondas P, ritmo irregular, FC 104 bpm.":ecg(Ritmo="Sem onda P, irregular",Frequência="104",Intervalo_PR="=Não se mede"),
  "ritmo sinusal, FC 104 bpm.":ecg(Frequência="=104"),"ritmo sinusal, FC 96 bpm.":ecg(Frequência="96"),"ritmo sinusal, FC 98 bpm.":ecg(Frequência="98"),"ritmo sinusal, sem alterações.":R({}),
  "ritmo sinusal, onda T achatada e onda U.":ecg(Onda_T="Achatada, com onda U",QT_corrigido="478"),"extrassístoles, onda T achatada e onda U.":ecg(Ritmo="Sinusal, com batidas adiantadas",Onda_T="Achatada, com onda U",QT_corrigido="496"),
  "sobrecarga do ventrículo esquerdo.":ecg(Voltagem="Alta",Segmento_ST="Rebaixado em V5 e V6"),"onda T invertida na parede anterior.":ecg(Onda_T="Para baixo, funda, V2 a V4")},
 "MAPA de 24 horas":{"média de 156/94 mmHg (referência: abaixo de 130/80).":mapa("156/94","162/98","144/86","=12%"),"média de 124/76 mmHg (referência: abaixo de 130/80).":mapa("=124/76","=129/80","=112/67","=13%"),
  "média de 121/72 mmHg (referência: abaixo de 130/80). Mínima de 94/56 às 7h10.":dict(mapa("=121/72","=125/75","=110/64","=12%"),extra=[["Menor valor",""]],v={"Média de 24 horas":"=121/72 mmHg","Média acordado":"=125/75 mmHg","Média dormindo":"=110/64 mmHg","Queda no sono":"=12%","Menor valor":"94/56 mmHg, às 7h10"}),
  "média de 150/92 mmHg (referência: abaixo de 130/80).":mapa("150/92","156/97","136/80","=13%"),"média de 156/94 mmHg (referência: abaixo de 130/80). Não caiu durante o sono.":mapa("156/94","156/95","155/93","1%"),"média de 158/96 mmHg (referência: abaixo de 130/80).":mapa("158/96","164/101","145/86","=12%")},
 "Aldosterona e renina":{"aldosterona 32 ng/dL, renina suprimida.":R({"Aldosterona":"32","Renina":"1,1"}),"aldosterona 28 ng/dL, renina dentro do esperado. Observação: em uso de espironolactona.":R({"Aldosterona":"28","Renina":"12,0"},obs="Pessoa em uso de espironolactona no dia da coleta.")},
 "Ecocardiograma":{"fração de ejeção de 34% (reduzida).":dict(v={"Fração de ejeção":"34","Átrio esquerdo":"46"},frases=["*Ventrículo esquerdo dilatado, com a parede da frente parada.","Valva aórtica de aspecto normal.","Valva mitral com escape discreto."]),
  "septo de 21 mm, com obstrução na saída do ventrículo esquerdo.":dict(v={"Fração de ejeção":"72","Septo":"21","Átrio esquerdo":"43"},frases=["*A saída do ventrículo esquerdo se estreita a cada batida.","Valva aórtica de aspecto normal.","*A mitral encosta no septo quando o coração se contrai."]),
  "valva aórtica com área de 0,7 cm², ventrículo esquerdo espesso.":dict(v={"Fração de ejeção":"58","Septo":"14","Átrio esquerdo":"44"},frases=["Ventrículo esquerdo contraindo por igual.","*Valva aórtica calcificada, abre pouco: área de 0,7 cm².","Valva mitral de aspecto normal."]),
  "valva aórtica espessada, com abertura normal.":dict(frases=["Ventrículo esquerdo de tamanho normal, contraindo por igual.","*Valva aórtica espessada, com abertura normal.","Valva mitral de aspecto normal."]),
  "valva mitral com área de 1,1 cm², átrio esquerdo grande.":dict(v={"Átrio esquerdo":"54","Fração de ejeção":"60"},frases=["Ventrículo esquerdo de tamanho normal.","Valva aórtica de aspecto normal.","*Valva mitral espessada, abre pouco: área de 1,1 cm²."]),
  "insuficiência mitral moderada, ventrículo esquerdo normal.":dict(v={"Átrio esquerdo":"42"},frases=["Ventrículo esquerdo de tamanho normal, contraindo por igual.","Valva aórtica de aspecto normal.","*Um folheto da mitral passa do ponto e deixa voltar sangue, em grau moderado."]),
  "insuficiência mitral moderada, com folhetos espessados.":dict(v={"Átrio esquerdo":"36"},frases=["Ventrículo esquerdo de tamanho normal, contraindo por igual.","Valva aórtica de aspecto normal.","*Valva mitral com folhetos espessados e movimento curto. Volta sangue para o átrio, em grau moderado."]),
  "fração de ejeção de 34% (referência acima de 50%). Ventrículo esquerdo dilatado.":dict(v={"Fração de ejeção":"34","Átrio esquerdo":"47"},frases=["*Ventrículo esquerdo dilatado, contraindo pouco por igual.","Valva aórtica de aspecto normal.","Valva mitral com escape discreto."])},
 "Radiografia":{"sem fratura.":F("Radiografia do tornozelo e do pé direitos.","Ossos alinhados, sem linha de fratura.","Espaço da articulação preservado.","Inchaço das partes moles do lado de fora."),
  "normal.":None,
  "coração aumentado, líquido nas bases dos pulmões.":F("Radiografia do tórax, de frente e de perfil.","*Coração aumentado.","*Vasos cheios nos ápices.","*Líquido nos dois cantos de baixo.","Ossos visíveis sem alterações."),
  "mancha densa na base direita.":F("Radiografia do tórax, de frente e de perfil.","*Mancha densa na base direita, com brônquios visíveis dentro dela.","Pulmão esquerdo limpo.","Coração de tamanho normal.","Ossos visíveis sem alterações."),
  "líquido até o meio do pulmão esquerdo. Pulmão direito limpo.":F("Radiografia do tórax, de frente e de perfil.","*Velamento da metade de baixo à esquerda, com a borda subindo para o lado.","Pulmão direito limpo.","Coração sem desvio.","Ossos visíveis sem alterações."),
  "pulmão direito afastado da parede.":F("Radiografia do tórax, de frente.","*À direita, uma linha fina a 3 cm da parede. Fora dela não há desenho do pulmão.","Pulmão esquerdo expandido.","Coração e traqueia no lugar.","Ossos visíveis sem alterações."),
  "gases distribuídos. Nada de especial.":F("Radiografia do abdome, deitado e em pé.","Gases distribuídos até o reto.","Sem ar livre embaixo do diafragma.","Sem alças dilatadas."),
  "fezes até o alto, à esquerda. Muito gás acima.":F("Radiografia do abdome, deitado e em pé.","*Fezes do reto até o alto do lado esquerdo.","*Muito gás acima delas, sem degraus de líquido.","Sem ar livre embaixo do diafragma."),
  "desgaste da coluna, comum na idade.":F("Radiografia da coluna lombar.","Vértebras alinhadas.","Discos mais baixos e bicos de osso nas bordas, comuns na idade.","Sem fratura."),
  "espaço do quadril direito quase fechado, com osso novo nas bordas.":F("Radiografia da bacia.","*Quadril direito com o espaço quase fechado e osso novo nas bordas.","Quadril esquerdo preservado.","Sem fratura."),
  "coração aumentado, vasos cheios nos ápices, traços finos nas bases.":F("Radiografia do tórax, de frente e de perfil.","*Coração aumentado.","*Vasos cheios nos ápices e traços finos nas bases.","Cantos de baixo livres.","Ossos visíveis sem alterações."),
  "pulmões inflados, diafragma baixo. Sem nódulos.":F("Radiografia do tórax, de frente e de perfil.","*Pulmões inflados, com o diafragma baixo e reto.","Sem nódulos nem manchas.","Coração fino, de tamanho normal.","Ossos visíveis sem alterações.")},
 "Ultrassom de abdome":{"gordura no fígado, sem cálculos.":F("*Fígado mais claro que o rim, de tamanho normal.","Vesícula de parede fina, sem cálculos.","Baço e pâncreas de aspecto normal.","Rins sem cálculos nem dilatação.","Bexiga de parede lisa. Sem líquido livre."),
  "vários cálculos móveis na vesícula, parede fina.":F("Fígado de tamanho e textura normais.","*Vesícula com vários cálculos, que se mexem quando a pessoa se vira. Parede fina.","Canal da bile de calibre normal.","Baço e pâncreas de aspecto normal.","Rins sem cálculos. Sem líquido livre."),
  "apêndice não visto. Gases atrapalham.":F("Fígado, vesícula e baço de aspecto normal.","Rins sem cálculos nem dilatação.","*Apêndice não visto. Gases atrapalham.","Sem líquido livre visível."),
  "fígado pequeno e irregular, baço de 15 cm, líquido na barriga.":F("*Fígado pequeno, de borda irregular.","*Baço de 15 cm.","*Líquido livre em grande quantidade.","Vesícula de parede um pouco grossa, sem cálculos.","Rins de aspecto normal."),
  "bexiga com 900 mL. Próstata grande.":F("Fígado, vesícula e baço de aspecto normal.","*Bexiga com 900 mL depois de tentar urinar.","*Próstata de 70 g.","*Rins com o canal um pouco dilatado, dos dois lados."),
  "útero vazio. Não mostra a trompa por este caminho.":F("Fígado, vesícula e rins de aspecto normal.","*Útero vazio.","*Trompas e ovários não vistos pela barriga.","Pouco líquido no fundo da bacia."),
  "gases impedem ver.":F("*Gases impedem ver quase toda a barriga.","Fígado e vesícula de aspecto normal, no que se vê.","Rins sem dilatação.")},
 "Doppler das pernas":{"refluxo nas veias safenas dos dois lados. Sem trombo.":F("Veias profundas das duas pernas fecham com a compressão, sem trombo.","*Refluxo nas veias safenas, dos dois lados.","Artérias com fluxo de três fases até os pés."),
  "trombo na veia poplítea esquerda.":F("Perna direita: veias fecham com a compressão.","*Perna esquerda: a veia poplítea não fecha com a compressão e está cheia de trombo.","Artérias com fluxo de três fases até os pés."),"sem trombo.":R({}),
  "sem trombose. Fluxo diminuído na artéria da coxa direita.":F("Veias profundas das duas pernas fecham com a compressão, sem trombo.","*Perna direita: artéria da coxa estreitada, com o fluxo achatado daí para baixo.","Perna esquerda: fluxo de três fases até o pé."),"sem trombose. Fluxo normal.":R({})},
 "Índice tornozelo-braço":{"0,68 à direita e 1,02 à esquerda (até 0,90 sugere doença da artéria).":R({"Perna direita":"0,68","Perna esquerda":"1,02"}),"1,08 à direita e 1,10 à esquerda (até 0,90 sugere doença da artéria).":R({"Perna direita":"1,08","Perna esquerda":"1,10"})},
 "Ressonância":{"canal estreito entre a quarta e a quinta vértebras lombares.":F("Ressonância da coluna lombar.","*Canal estreito entre a quarta e a quinta vértebras.","Discos mais baixos, comuns na idade.","Sem fratura nem lesão no osso."),"artrose do quadril direito.":F("Ressonância da bacia.","*Quadril direito sem cartilagem na parte de cima, com osso novo nas bordas.","Cabeça do fêmur com a forma preservada.","Quadril esquerdo de aspecto normal.")},
 "Teste de isquemia":{"falta de ar e alteração no eletrocardiograma no terceiro minuto. Positivo.":F("Esteira por três minutos.","*Falta de ar no terceiro minuto, igual à do dia a dia.","*Segmento ST desceu 2 mm de V4 a V6.","*Interrompido pela alteração. Tudo voltou em cinco minutos de repouso.")},
 "Endoscopia":{"mucosa do antro avermelhada, sem úlcera. Teste da urease positivo.":F("Esôfago de mucosa rosada, sem erosões.","Antro avermelhado, sem úlcera.","Duodeno de aspecto normal.","*Teste da urease: positivo."),
  "úlcera rasa de 6 mm no antro, sem sangramento.":F("Esôfago de mucosa rosada, sem erosões.","*Úlcera rasa de 6 mm no antro, de fundo limpo.","Duodeno de aspecto normal.","Teste da urease: negativo."),
  "lesão ulcerada de 1,5 cm no antro. Biópsia: adenocarcinoma.":F("Esôfago de mucosa rosada, sem erosões.","*Lesão ulcerada de 1,5 cm no antro, de bordas elevadas.","Duodeno de aspecto normal.","*Biópsia: adenocarcinoma."),

  "esôfago com erosões pequenas na parte final.":F("*Esôfago com erosões pequenas na parte final.","Estômago de mucosa lisa, sem lesões.","Duodeno de aspecto normal.","Teste da urease: negativo."),"sem lesões.":R({})},
 "Colonoscopia":{"lesão de 2 cm no lado direito do intestino. Biópsia: adenocarcinoma.":F("Aparelho até o ceco, com bom preparo.","*Lesão de 2 cm no cólon direito, que sangra ao toque.","Restante da mucosa normal.","*Biópsia: adenocarcinoma.")},
 "Polissonografia":{"38 eventos por hora, saturação mínima de 78% (referência: menos de 5 eventos por hora).":R({"Pausas por hora":"38","Menor saturação":"78","Eficiência do sono":"71"}),"42 eventos por hora, saturação mínima de 76% (referência: menos de 5 eventos por hora).":R({"Pausas por hora":"42","Menor saturação":"76","Eficiência do sono":"68"})},
 "Espirometria":{"o ar do primeiro segundo sobe 16% e 380 mL depois do broncodilatador.":R({"Resposta à bombinha":"16%, 380 mL","VEF1, do previsto":"76"}),"relação VEF1/CVF de 0,58 depois da bombinha (referência acima de 0,70). VEF1 de 48% do previsto.":R({"VEF1/CVF depois da bombinha":"0,58","VEF1, do previsto":"48","CVF, do previsto":"81"})},
}
# ---------- o que fazer quando o resultado chega antes da pessoa
# serve: o que resolve. "chamar", "hospital", "repetir" ou "esperar". Sem entrada, esperar o retorno está certo. "se": só vale se a conduta foi assim (chaves de scripts/regra.gd).
def pr(serve,porque,**se): return dict(serve=serve.split(),porque=porque,**({'se':se} if se else {}))
AINE_=["Ibuprofeno","Diclofenaco","Naproxeno","Ácido acetilsalicílico"]; ATB_PULMAO=["Amoxicilina","Amoxicilina-clavulanato","Azitromicina","Claritromicina","Ceftriaxona"]; HO=["Enviar ao hospital hoje","Chamar o SAMU agora"]
PRESSA={ # (pessoa, versão ou "", exame)
 ("osvaldo","","Creatinina"):pr("chamar","O rim já sente o anti-inflamatório, e até o retorno Seu Osvaldo continua tomando o que ninguém mandou parar.",usa=["Diclofenaco"]),
 ("osvaldo","rim","Creatinina"):pr("chamar hospital","A creatinina dobrou. O rim está parando agora, e não daqui a duas semanas."),("osvaldo","rim","Potássio"):pr("chamar hospital","Com o rim assim, este potássio só sobe."),
 ("neide","","Hemograma"):pr("hospital chamar","Uma hemoglobina dessas, em quem toma anti-inflamatório e perde sangue pelas fezes, não espera o retorno.",sem_cuidado=HO),
 ("diego","","Carga viral do HIV"):pr("chamar","Infecção recente, com o teste rápido ainda negativo. É a fase em que mais se transmite, e o remédio começa logo."),
 ("dalva","","Endoscopia"):pr("chamar","Uma biópsia com câncer se conta em pessoa, nesta semana. O encaminhamento começa no dia em que o papel chega."),("dalva","lesao","Endoscopia"):pr("chamar","Uma biópsia com câncer se conta em pessoa, nesta semana."),
 ("dalva","esperou","Hemograma"):pr("chamar","A anemia piorou, e já havia sinal de alarme."),
 ("nilton","","ECG"):pr("hospital chamar","Onda Q larga em quem tem diabetes e um aperto no estômago pode ser um infarto que ninguém viu.",sem_cuidado=HO),
 ("geraldo","rim","Creatinina"):pr("chamar","O rim apertou com a dose de diurético. Quem ajusta é a consulta, e não o retorno marcado."),
 ("luana","","Doppler das pernas"):pr("hospital chamar","Um trombo atrás do joelho pode ir para o pulmão. O anticoagulante começa no dia do resultado.",sem_cuidado=HO),("luana","","Dímero-D"):pr("hospital chamar","Com a perna inchada de um lado só, este exame não fecha nada, mas manda procurar o trombo hoje.",sem_cuidado=HO),
 ("igor","","Proteína e creatinina na urina"):pr("chamar","É muita proteína. Quem perde assim incha, faz trombo e pega infecção, e precisa do nefrologista logo."),("igor","","Albumina"):pr("chamar","Com a albumina abaixo de 2,5, o risco de trombose sobe."),
 ("thiago","","ECG"):pr("chamar","Enquanto ninguém fala com Thiago, ele joga bola no domingo.",sem_cuidado=["Parar o esporte até a avaliação"]),("thiago","","Ecocardiograma"):pr("chamar","Um septo desses se explica em pessoa, com os parentes na conversa."),
 ("arlindo","","Ecocardiograma"):pr("chamar","A valva quase não abre, e há sintoma. A troca se pede agora, e não no retorno."),
 ("ivanilda","","ECG"):pr("chamar","Um átrio que só treme faz coágulo. Cada semana sem anticoagulante é risco de AVC.",sem_remedio=["Varfarina"]),("ivanilda","","Ecocardiograma"):pr("chamar","Com esta valva e o ritmo irregular, falta o anticoagulante.",sem_remedio=["Varfarina"]),
 ("celio","","Radiografia"):pr("chamar hospital","A mancha confirma o que o pulmão já dizia, e Célio está sem antibiótico.",sem_remedio=ATB_PULMAO,sem_cuidado=HO),
 ("janete","","Radiografia"):pr("chamar hospital","Meio pulmão coberto de líquido precisa ser puncionado, e não espera o retorno.",sem_cuidado=HO),
 ("davi","","Radiografia"):pr("hospital","O ar está fora do pulmão. Pode aumentar a qualquer hora, e quem drena é o hospital.",sem_cuidado=HO),
 ("ismael","os_dois","Potássio"):pr("chamar hospital","Dois remédios que seguram potássio, e o rim apertado. Perto de 6, pede ECG e parar um deles hoje."),("ismael","os_dois","Creatinina"):pr("chamar hospital","Subiu com os dois remédios juntos."),
 ("kaua","","Hemograma"):pr("hospital chamar","Leucócitos altos, com a dor que Kauã tem, é barriga de hospital hoje.",sem_cuidado=HO),
 ("aldo","","Ultrassom de abdome"):pr("chamar hospital","Fígado pequeno, baço grande e líquido: quem tem isto pode infectar o líquido sem febre."),
 ("firmino","","Ultrassom de abdome"):pr("hospital chamar","Quase um litro na bexiga já empurra os rins. Precisa esvaziar hoje.",sem_cuidado=HO+["Sonda para esvaziar a bexiga"]),("firmino","","Creatinina"):pr("chamar hospital","O rim sofre com o que não sai.",sem_cuidado=HO+["Sonda para esvaziar a bexiga"]),
 ("raquel","","Teste de gravidez"):pr("hospital","Dor de um lado, atraso e teste positivo: até prova em contrário, está fora do útero.",sem_cuidado=HO),("raquel","","Ultrassom de abdome"):pr("hospital","Teste positivo com o útero vazio. É hoje.",sem_cuidado=HO),
 ("camila","","Teste de gravidez"):pr("chamar","Camila está grávida, e saiu daqui com um anti-inflamatório.",remedio=["Ibuprofeno","Diclofenaco","Naproxeno","Ácido acetilsalicílico"]),
 ("debora","","Teste de gravidez"):pr("chamar","Débora ainda não sabe, e a escolha do antibiótico muda."),("debora","","Urocultura"):pr("chamar","Na gestação, bactéria na urina sempre se trata.",sem_remedio=["Cefalexina","Nitrofurantoína","Fosfomicina","Amoxicilina","Ceftriaxona"]),
 ("larissa","","Urocultura"):pr("chamar","A bactéria resiste justamente ao que foi receitado.",remedio=["Sulfametoxazol com trimetoprima"],sem_remedio=["Nitrofurantoína","Fosfomicina","Ciprofloxacino"]),
 ("larissa","uma_por_dia","Urocultura"):pr("chamar","A bactéria resiste justamente ao que foi receitado.",remedio=["Sulfametoxazol com trimetoprima"],sem_remedio=["Nitrofurantoína","Fosfomicina","Ciprofloxacino"]),
 ("simone","","Urocultura"):pr("chamar","A bactéria resiste ao que foi receitado, e a infecção é no rim.",remedio=["Sulfametoxazol com trimetoprima"],sem_remedio=["Ciprofloxacino","Ceftriaxona"]),
 ("rafael","","Teste molecular de gonococo e clamídia"):pr("chamar","São duas infecções, e cada semana sem tratar são mais pessoas para avisar.",sem_remedio=["Ceftriaxona"]),
 ("conceicao","","Urocultura"):pr("esperar","Bactéria na urina sem sintoma, aos 78 anos, não se trata. Chamar às pressas é o primeiro passo para um antibiótico que só faz mal."),
 ("marta","","Potássio"):pr("chamar hospital","Abaixo de 3, o coração começa a errar o passo. A reposição é nesta semana."),("marta","","ECG"):pr("chamar hospital","A onda T achatada com onda U é o potássio baixo falando pelo coração."),
 ("marta","um_mes_de_folga","Potássio"):pr("chamar hospital","Continua abaixo de 3."),("marta","coracao_falhando","Potássio"):pr("hospital","Com 2,4 e batidas adiantadas, repõe-se na veia, no monitor."),
 ("odete","","Sódio"):pr("hospital","Um sódio de 121 com confusão se corrige no hospital, devagar e com vigilância.",sem_cuidado=HO),("odete","so_um_parado","Sódio"):pr("hospital","Segue em 124, com sintoma. Tirar um remédio só não bastou, e um sódio assim se corrige com vigilância."),("odete","de_novo","Sódio"):pr("chamar hospital","Caiu de novo, com o remédio de volta."),
 ("elza","","Hemograma"):pr("chamar","Uma hemoglobina de 8,2 explica a falta de ar. O ferro pode começar já, e a procura pelo sangramento também.",sem_remedio=["Sulfato ferroso"]),
 ("elza","pequena","Colonoscopia"):pr("chamar","Biópsia com câncer se conta em pessoa, nesta semana. É pequena, e o tempo é o que ela tem a favor."),
 ("valdir","","Polissonografia"):pr("chamar","São 38 pausas por hora, e Valdir dirige um ônibus. Cada dia até o retorno é um dia ao volante."),
 ("joel","","Polissonografia"):pr("chamar esperar","São 42 pausas por hora. Quanto antes o aparelho, antes a pressão ajuda."),
 ("fabio","","Hemograma"):pr("esperar chamar","Plaquetas quase normais no começo não tranquilizam. O que se acompanha é a queda, dia a dia."),
 # meses depois (meses.py)
 ("diego","cobreiro","Teste rápido de HIV"):pr("chamar","Um teste reagente se conta em pessoa, nesta semana, com tempo. O tratamento começa logo."),("diego","cobreiro","Carga viral do HIV"):pr("chamar","Confirma o HIV. Conta-se em pessoa, nesta semana."),
 ("rafael","descasca_a_mao","Teste rápido de sífilis"):pr("chamar","Reagente, e sem penicilina ainda. Cada semana são mais pessoas para avisar.",sem_remedio=["Penicilina benzatina"]),
 ("jorge","vizinho_de_novo","Hemograma"):pr("hospital chamar","A hemoglobina caiu de 13,8 para 9,8 em quem tem fezes pretas. Está sangrando.",sem_cuidado=HO),
 ("caio","mudou_de_joelho","Ecocardiograma"):pr("hospital chamar","A mitral está inflamada. Precisa de hospital, e não de fila.",sem_cuidado=HO),
 # amostras ruins
 ("sonia","","Potássio"):[pr("repetir chamar","A amostra hemolisou, e o valor deve ser falso. Só que Sônia começou um remédio que pode subir o potássio de verdade. Repete-se logo, sem deixar para o retorno.",remedio=["Losartana","Enalapril"]),pr("repetir","A amostra hemolisou: as hemácias se romperam no tubo e soltaram o potássio delas. Sônia não tem doença do rim nem toma remédio que o suba. Colhe-se de novo antes de tratar.")],
 ("joel","","Potássio"):pr("repetir chamar","A amostra hemolisou, e o valor deve ser falso. Só que Joel toma losartana, que pode subir o potássio de verdade. Repete-se logo, sem deixar para o retorno."),
 ("jorge","","Hemograma"):pr("repetir","As plaquetas grudaram umas nas outras dentro do tubo, por causa do EDTA, e a máquina contou menos. Pede-se nova contagem em tubo com citrato."),
 ("tania","","Glicemia de jejum"):pr("repetir esperar","Colhida duas horas depois do café, esta glicose é normal. Para falar de jejum, são oito horas sem comer."),
 ("nair","","TSH"):pr("repetir esperar","Um TSH pouco alto, uma vez só, muitas vezes volta ao lugar por conta própria. Confirma-se com outra coleta, com T4 livre, antes de pensar em tratar para sempre."),
}
CHEGOU={ # a primeira amostra enganou; a segunda é a que estava no caso
 ("sonia","Potássio"):"6,1 mEq/L (referência 3,5 a 5,1). Observação: amostra com hemólise.",("joel","Potássio"):"5,8 mEq/L (referência 3,5 a 5,1). Observação: amostra com hemólise.",
 ("jorge","Hemograma"):"plaquetas 88 mil. Observação: agregados de plaquetas na lâmina.",("tania","Glicemia de jejum"):"121 mg/dL (referência 70 a 99). Jejum informado: 2 horas.",("nair","TSH"):"5,9 mUI/L (referência 0,4 a 4,5).",
}
SEGUNDA={("jorge","Hemograma"):"hemoglobina 13,8 g/dL, plaquetas 226 mil. Colhido em tubo com citrato."} # quando a segunda não é igual à do caso
FILA={ # quando a fila desta pessoa é outra: [sem prioridade, com prioridade], em dias
 "dalva":{"Endoscopia":[84,9]},"zilda":{"Ecocardiograma":[70,10]},"judite":{"Doppler das pernas":[56,18]},"arlindo":{"Ecocardiograma":[60,12]},"thiago":{"Ecocardiograma":[60,12]},"ivanilda":{"Ecocardiograma":[60,12]}}
AMOSTRA={("lucia","falso_negativo"):["Pesquisa de H. pylori"],("marta","dificil_de_ler"):["Aldosterona e renina"]} # aqui foi a própria coleta que saiu diferente, e não a pessoa que mudou depois
def tudo(D,ids): # roda depois de leituras.py, com as voltas todas prontas
    usados={e:set() for e in LIDOS}; faltam=[]
    for i in ids:
        c=json.load(open(f"{D}{i}.json",encoding='utf-8')); c.pop('fila',None)
        if i in FILA: c['fila']=FILA[i]
        for (quem,e),t in CHEGOU.items():
            if quem!=i: continue
            c.setdefault('segunda',{})[e]=SEGUNDA.get((i,e),c.get('segunda',{}).get(e,c['exames'][e])); c['exames'][e]=t
        for nome,onde in [("",c)]+[(v['nome'],v) for v in c['retorno']['versoes']]:
            onde.pop('pressa',None); ps={e:p if isinstance(p,list) else [p] for (q,w,e),p in PRESSA.items() if q==i and w==nome}
            for e in ps: assert e in {**onde.get('exames',{}),**onde.get('colhe',{})},(i,nome,e,"pressa sem resultado")
            if ps: onde['pressa']=ps
            if (i,nome) in AMOSTRA: onde['amostra']=AMOSTRA[i,nome]
            for e,t in list(onde.get('exames',{}).items())+list(onde.get('segunda',{}).items())+list(onde.get('colhe',{}).items()):
                if t in LIDOS.get(e,{}): usados[e].add(t)
                elif t not in NORMAIS: faltam.append((i,nome,e,t))
        json.dump(c,open(f"{D}{i}.json",'w',encoding='utf-8',newline='\n'),ensure_ascii=False,indent=2)
    assert not faltam,("resultados sem folha",faltam)
    return {e:sorted(set(LIDOS[e])-usados[e]) for e in LIDOS if set(LIDOS[e])-usados[e]}
def escrever(D):
    lidos={e:{t:x for t,x in l.items() if x is not None} for e,l in LIDOS.items()}
    for e,l in SENTIDO.items(): # só fala de linha que existe
        nomes=[m.get('n') for m in MODELOS[e]]+[x[0] for y in lidos.get(e,{}).values() for x in y.get('extra',[])]+["Contagem","Linfócitos atípicos","Menor valor"]
        assert not set(l)-set(nomes),(e,set(l)-set(nomes))
    json.dump(dict(modelos=MODELOS,setor=SETOR,sentidos=SENTIDO,lidos=lidos),open(D+'laudos.json','w',encoding='utf-8',newline='\n'),ensure_ascii=False,indent=1)
