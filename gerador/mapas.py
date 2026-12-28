# O mapa do raciocínio na devolutiva: que achado sustenta (+) ou afasta (-) cada hipótese. Os nomes são ids de perguntas ou nomes de exames.
MAPAS={
"marlene":{"Episódio depressivo":["+tempo","+sono","+humor","+prazer","+cabeca"],"Transtorno bipolar":["-energia"],"Hipotireoidismo":["-tireoide"],"Luto":["+perda"],"Anemia":["-Mucosas"],"Uso nocivo de álcool":["-alcool"]},
"valdir":{"Apneia obstrutiva do sono":["+acomp","+cochilo","+sono","+Boca e pescoço"],"Episódio depressivo":["-prazer","-humor"],"Sono insuficiente":["-sono"],"Uso de benzodiazepínico":["+remedio"],"Diabetes tipo 2":["+noite"],"Hipotireoidismo":["-tireoide"],"Pressão a confirmar":["+PA"]},
"lourdes":{"Episódio depressivo":["+humor","+prazer","+acomp"],"Efeito adverso de remédio":["+toma","+boca"],"Demência":["-acomp","-Mini-Exame"],"Hipotireoidismo":["+boca"],"Falta de vitamina B12":["+cabeca"],"Hiponatremia":["+remedio"],"Hipotensão postural":["+PA em pé"],"Perda de peso a esclarecer":["+apetite"]},
"rosa":{"Episódio depressivo remitido":["+tempo","+humor","+PHQ-9"],"Transtorno bipolar":["-energia"]},
"ivone":{"Episódio depressivo remitido":["+tempo","+doses","+humor","+PHQ-9"]},
"edson":{"Episódio depressivo":["+humor","+PHQ-9"],"Uso irregular do remédio":["+doses"],"Efeito adverso de remédio":["+sexual"]},
"claudia":{"Episódio depressivo":["+tempo","+humor","+PHQ-9"],"Uso irregular do remédio":["-doses"],"Transtorno bipolar":["-energia"],"Hipotireoidismo":["-Tireoide"]},
"marcio":{"Interação entre remédios":["+novo"],"Síndrome serotoninérgica":["+novo","-Neurológico","-Temperatura e SpO2"],"Lombalgia":["+humor","+Coluna"],"Episódio depressivo remitido":["+tempo","+PHQ-9"]},
"tais":{"Episódio maníaco":["+energia","+humor","+morte","+Estado geral"],"Efeito adverso de remédio":["+tempo"],"Hipertireoidismo":["+Ausculta cardíaca","-Tireoide"],"Uso de outras drogas":["+novo"]},
"renato":{"Entorse":["+onde","+Local da dor"],"Fratura":["-Local da dor"]},
"osvaldo":{"Efeito adverso de remédio":["+tomou","+PA","+Estado geral"],"Artrose":["+onde","+Local da dor"],"Uso irregular do remédio":["+PA","-outros"],"Lesão renal aguda":["+tomou","+outros"]},
"neide":{"Hemorragia digestiva alta":["+estomago","+PA","+Mucosas","+Estado geral"],"Úlcera péptica":["+tomou","+Abdome"],"Efeito adverso de remédio":["+tomou","+outros"]},
"fabio":{"Dengue":["+onde","+febre","+estomago","+Prova do laço"],"Chikungunya":["+febre","-Local da dor"],"Gripe ou resfriado":["+febre","-Ausculta pulmonar"],"Leptospirose":["+febre","+onde"]},
"camila":{"Dor lombar da gestação":["+gravida","+onde","+Local da dor"],"Infecção urinária":["-febre"],"Pielonefrite":["-febre","-Local da dor"],"Trabalho de parto prematuro":["+onde","-Abdome"]},
"leandro":{"Dor de dente":["+onde","+Local da dor"],"Asma piorada por AINE":["+asma","+tomou","+outros"],"Sinusite":["-Local da dor"]},
}
def por(c):
    m=MAPAS[c['id']]; a=c['avaliacao']; ids={x['id'] for t in c['perguntas'].values() for x in t}|set(c['exame'])|{'PA'}
    esperados={list(a['principal'])[0]}|set(a.get('diferenciais',{}))
    assert set(m)==esperados,(c['id'],set(m)^esperados)
    assert all(x[1:] in ids and x[0] in '+-' for v in m.values() for x in v),(c['id'],[x for v in m.values() for x in v if x[1:] not in ids])
    a['mapa']=m
