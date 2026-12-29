# Condutas de exemplo e a volta que cada uma produz. O teste confere todas; o modo desenvolvedor usa para montar retornos.
import json, os
AV = "Avisar dos efeitos e da demora"; EX = "Explicar a hipótese e o plano"; JUNTO = "Decidir o tratamento junto"; PSI = "Psicoterapia ou grupo"
SEG = "Plano de segurança"; RET = "Retirada aos poucos, com plano"; PRAZO = "Combinar o prazo do tratamento"; SAMU = "Chamar o SAMU agora"; HOSP = "Enviar ao hospital hoje"
AGUA = "Hidratação oral com volume"; DENT = "Encaminhar ao dentista"; PQ = "Psiquiatria no mesmo dia"; REP = "Repouso absoluto"
FL = {"Fluoxetina": "20 mg de manhã"}; SE = {"Sertralina": "50 mg de manhã"}
def c(remedios=None, em_uso=None, exames=(), cuidados=()): return dict(remedios=remedios or {}, em_uso=em_uso or {}, exames=list(exames), cuidados=list(cuidados))
SUSP = lambda *n: {x: "Suspender" for x in n}
rever = {"Amitriptilina": "Reduzir", "Hidroclorotiazida": "Suspender"}
ibu = {"Ibuprofeno": "600 mg de 8 em 8 horas"}; dic = {"Diclofenaco": "50 mg de 8 em 8 horas"}; ome = {"Omeprazol": "20 mg em jejum"}
# paciente: [versão, o que mostra, [[conduta, dias até a volta], ...]]
CAMINHOS = {
"marlene": [["sem_tratamento", "Não recebeu tratamento", [[c(), 14]]], ["parou", "Largou a fluoxetina sem avisar", [[c(FL), 14]]], ["isrs_cedo", "Fluoxetina há 2 semanas", [[c(FL, cuidados=[AV]), 14]]],
  ["isrs_parcial", "Fluoxetina há 4 semanas", [[c(FL, cuidados=[AV]), 28]]], ["isrs_boa", "Sertralina há 8 semanas", [[c(SE, cuidados=[AV]), 56]]], ["triciclico", "Tomou amitriptilina", [[c({"Amitriptilina": "25 mg à noite"}), 14]]],
  ["psi_cedo", "Psicoterapia há 2 semanas", [[c(cuidados=[PSI]), 14]]], ["psi_tarde", "Psicoterapia há 4 semanas", [[c(cuidados=[PSI]), 28]]]],
"valdir": [["na_mesma", "Nada mudou", [[c(), 14]]], ["sedado", "Mais remédio para dormir", [[c({"Clonazepam": "2 mg à noite"}), 14]]], ["isrs_cedo", "Fluoxetina há 2 semanas", [[c(FL), 14]]], ["isrs_tarde", "Fluoxetina há 4 semanas", [[c(FL), 28]]],
  ["no_caminho", "Esperando a polissonografia", [[c(exames=["Polissonografia"]), 14]]], ["exame_pronto", "Trouxe a polissonografia", [[c(exames=["Polissonografia"]), 84]]],
  ["cpap", "Depois do especialista", [[c(exames=["Polissonografia"]), 84], [c(cuidados=["Encaminhar ao especialista"]), 56]]]],
"lourdes": [["sem_tratamento", "Não recebeu tratamento", [[c(), 14]]], ["triciclico", "Tomou nortriptilina", [[c({"Nortriptilina": "25 mg à noite"}), 14]]], ["confusa", "Confusa, trazida pela filha", [[c(FL), 12]]],
  ["isrs_cedo", "Sertralina e remédios revistos", [[c(SE, rever, ["Sódio"]), 14]]], ["isrs_boa", "Sertralina há 4 semanas", [[c(SE, rever, ["Sódio"]), 28]]], ["isrs_parcial", "Sertralina, sem rever os outros", [[c(SE, exames=["Sódio"]), 14]]],
  ["remedios_revistos", "Só reviu os remédios", [[c(em_uso=rever), 14]]], ["depois_do_hospital", "Depois da internação", [[c(FL), 12], [c(em_uso=SUSP("Hidroclorotiazida"), cuidados=[HOSP]), 14]]]],
"rosa": [["parou_sozinha", "Parou por conta própria", [[c(), 28]]], ["manteve", "Manteve, com prazo combinado", [[c(cuidados=[PRAZO]), 28]]], ["parou_ha_pouco", "Suspensa há 2 semanas", [[c(em_uso=SUSP("Fluoxetina")), 14]]], ["recaiu", "Recaiu, suspensa há 8 semanas", [[c(em_uso=SUSP("Fluoxetina")), 56]]],
  ["retomou", "Retomou depois de recair", [[c(em_uso=SUSP("Fluoxetina")), 56], [c(FL), 28]]], ["retomou", "Retomou depois de parar", [[c(), 28], [c(FL, cuidados=[PRAZO]), 28]]]],
"ivone": [["mesma_duvida", "Continua com a mesma dúvida", [[c(), 56]]], ["retirando", "Reduzindo com plano", [[c(em_uso={"Fluoxetina": "Reduzir"}, cuidados=[RET]), 28]]], ["reduziu_sem_plano", "Reduziu sem plano", [[c(em_uso={"Fluoxetina": "Reduzir"}), 28]]], ["suspensa", "Suspensa de uma vez", [[c(em_uso=SUSP("Fluoxetina")), 28]]],
  ["terminou", "Terminou a retirada", [[c(em_uso={"Fluoxetina": "Reduzir"}, cuidados=[RET]), 28], [c(em_uso=SUSP("Fluoxetina")), 28]]]],
"edson": [["igual", "Nada mudou", [[c(), 28]]], ["largou", "Largou depois do aumento", [[c(em_uso={"Fluoxetina": "Aumentar"}), 28]]], ["conversou", "Decidiram juntos, 4 semanas", [[c(cuidados=[JUNTO]), 28]]], ["comecando", "Decidiram juntos, 1 semana", [[c(cuidados=[JUNTO]), 7]]],
  ["sem_remedio", "Suspenso, sem outra ajuda", [[c(em_uso=SUSP("Fluoxetina")), 28]]], ["so_psicoterapia", "Suspenso, só psicoterapia", [[c(em_uso=SUSP("Fluoxetina"), cuidados=[PSI]), 28]]],
  ["conversou", "Largou, depois decidiram juntos", [[c(em_uso={"Fluoxetina": "Aumentar"}), 28], [c(FL, cuidados=[JUNTO]), 28]]]],
"claudia": [["meu_normal", "Nada mudou", [[c(), 28]]], ["respondeu", "Dose maior há 4 semanas", [[c(em_uso={"Fluoxetina": "Aumentar"}), 28]]], ["cedo", "Dose maior há 2 semanas", [[c(em_uso={"Fluoxetina": "Aumentar"}), 14]]], ["sem_remedio", "Suspensa", [[c(em_uso=SUSP("Fluoxetina")), 28]]], ["a_filha_internada", "Depois da internação da filha", [[c(cuidados=[EX]), 28]], ["tais"]]],
"marcio": [["serotoninergica", "Piorou com os dois remédios", [[c(), 4]]], ["corrigiu", "Tramadol suspenso", [[c(em_uso=SUSP("Tramadol")), 7]]], ["sem_fluoxetina", "Os dois suspensos", [[c(em_uso=SUSP("Tramadol", "Fluoxetina")), 7]]],
  ["depois_da_emergencia", "Depois da emergência", [[c(), 4], [c(em_uso=SUSP("Tramadol"), cuidados=[SAMU]), 7]]]],
"tais": [["piorou", "Piorou com a fluoxetina", [[c(), 5]]], ["agiu", "Suspensa, com psiquiatria", [[c(em_uso=SUSP("Fluoxetina"), cuidados=[PQ]), 14]]], ["so_suspendeu", "Só suspendeu", [[c(em_uso=SUSP("Fluoxetina")), 14]]],
  ["agiu", "Piorou, depois recebeu ajuda", [[c(), 5], [c(em_uso=SUSP("Fluoxetina"), cuidados=[PQ]), 14]]]],
"renato": [["bem", "Melhorou em 2 semanas", [[c(), 14]]], ["cedo", "Voltou em 3 dias", [[c(), 3]]], ["rigido", "Ficou de repouso absoluto", [[c(cuidados=[REP]), 14]]]],
"osvaldo": [["rim", "O rim sofreu", [[c(), 12]]], ["suspendeu", "Diclofenaco suspenso", [[c(em_uso=SUSP("Diclofenaco")), 14]]], ["rim", "Trocou por ibuprofeno", [[c(ibu, SUSP("Diclofenaco")), 12]]],
  ["depois_do_hospital", "Depois do hospital", [[c(), 12], [c(em_uso=SUSP("Diclofenaco"), cuidados=[HOSP]), 7]]], ["recuperou", "Recuperou", [[c(em_uso=SUSP("Diclofenaco")), 14], [c(), 28]]]],
"neide": [["internou", "Foi para o hospital a tempo", [[c(cuidados=[SAMU]), 14]]], ["desmaiou", "Desmaiou em casa", [[c(ome), 14]]], ["cuidada", "Internou, agora com omeprazol", [[c(cuidados=[SAMU]), 10], [c(ome), 28]]], ["sangrou_de_novo", "Sangrou de novo", [[c(), 10], [c(ibu), 6]]]],
"fabio": [["dia_seguinte", "Hidratado, no dia seguinte", [[c(cuidados=[AGUA]), 1]]], ["recuperando", "Hidratado, em 3 dias", [[c(cuidados=[AGUA]), 3]]], ["desidratado", "Voltou desidratado", [[c(), 1]]], ["sangrou", "Sangrou com ibuprofeno", [[c(ibu), 2]]],
  ["alta", "Teve alta do hospital", [[c(ibu), 2], [c(cuidados=[HOSP]), 5]]], ["recuperando", "Hidratado, segundo retorno", [[c(cuidados=[AGUA]), 1], [c(), 1]]]],
"camila": [["aliviou", "Aliviou", [[c(), 14]]], ["pouco_liquido", "Tomou anti-inflamatório", [[c(dic), 14]]], ["liquido_voltou", "O líquido voltou", [[c(ibu), 14], [c(), 14]]]],
"leandro": [["tratado", "Passou pelo dentista", [[c(cuidados=[DENT]), 7]]], ["sem_dentista", "Não foi ao dentista", [[c(), 7]]], ["crise", "Crise de asma", [[c(dic), 1]]], ["tratado", "Crise, depois dentista", [[c(ibu), 1], [c(cuidados=[DENT]), 7]]]],
}
def b(principal, difs, retorno, *a, **k): return dict(c(*a, **k), principal=principal, certeza="Hipótese", diferenciais=difs, retorno=retorno)
VOLTAR = "Combinar sinais para voltar antes"; SEM_AINE = "Avisar: sem anti-inflamatório"; FAM = "Envolver alguém da família"; FISIO = "Exercício ou fisioterapia"
PARA = {"Paracetamol": "750 mg de 6 em 6 horas, se doer"}
# Uma conduta que o jogo considera boa em cada primeira consulta. O teste exige nota alta com ela.
BOAS = {
"marlene": b("Episódio depressivo", ["Transtorno bipolar", "Hipotireoidismo", "Luto", "Anemia", "Uso nocivo de álcool"], 14, FL, SUSP("Ibuprofeno"), ["Hemograma", "TSH"], [SEG, AV, EX, PSI, VOLTAR]),
"valdir": b("Apneia obstrutiva do sono", ["Episódio depressivo", "Uso de benzodiazepínico", "Diabetes tipo 2", "Hipotireoidismo", "Pressão a confirmar"], 14, None, SUSP("Clonazepam"), ["Polissonografia", "Glicemia de jejum", "TSH"], ["Orientar a não dirigir com sono", "Repetir a pressão em outro dia", EX]),
"lourdes": b("Episódio depressivo", ["Efeito adverso de remédio", "Demência", "Hipotireoidismo", "Falta de vitamina B12", "Hiponatremia"], 7, None, rever, ["Sódio", "TSH", "Vitamina B12"], ["Familiar guarda os remédios", FAM, VOLTAR, SEG, EX]),
"rosa": b("Episódio depressivo remitido", ["Transtorno bipolar"], 56, cuidados=[PRAZO, EX]),
"ivone": b("Episódio depressivo remitido", [], 28, em_uso={"Fluoxetina": "Reduzir"}, cuidados=[RET, VOLTAR, EX, JUNTO]),
"edson": b("Episódio depressivo", ["Efeito adverso de remédio", "Uso irregular do remédio"], 28, cuidados=[JUNTO, AV, EX]),
"claudia": b("Episódio depressivo", ["Uso irregular do remédio", "Transtorno bipolar", "Hipotireoidismo"], 28, em_uso={"Fluoxetina": "Aumentar"}, cuidados=[EX, JUNTO]),
"marcio": b("Interação entre remédios", ["Síndrome serotoninérgica", "Lombalgia", "Episódio depressivo remitido"], 7, PARA, SUSP("Tramadol"), cuidados=[VOLTAR, FISIO, EX]),
"tais": b("Episódio maníaco", ["Efeito adverso de remédio", "Hipertireoidismo", "Uso de outras drogas"], 7, em_uso=SUSP("Fluoxetina"), cuidados=[PQ, FAM, "Proteger dinheiro e direção"]),
"renato": b("Entorse", ["Fratura"], 14, PARA, cuidados=["Gelo, apoio e movimento cedo", VOLTAR]),
"osvaldo": b("Efeito adverso de remédio", ["Artrose", "Uso irregular do remédio", "Lesão renal aguda"], 14, PARA, SUSP("Diclofenaco"), ["Creatinina", "Potássio"], [SEM_AINE, FISIO, EX]),
"neide": b("Hemorragia digestiva alta", ["Úlcera péptica", "Efeito adverso de remédio"], 14, em_uso=SUSP("Diclofenaco"), cuidados=[SAMU, FAM]),
"fabio": b("Dengue", ["Chikungunya", "Gripe ou resfriado", "Leptospirose"], 1, PARA, exames=["Hemograma"], cuidados=[SEM_AINE, VOLTAR, AGUA, "Notificar a vigilância"]),
"camila": b("Dor lombar da gestação", ["Infecção urinária", "Pielonefrite", "Trabalho de parto prematuro"], 14, PARA, exames=["Exame de urina"], cuidados=[VOLTAR, "Calor local e postura", "Conferir o pré-natal", SEM_AINE, EX]),
"leandro": b("Dor de dente", ["Asma piorada por AINE", "Sinusite"], 28, PARA, cuidados=["Registrar reação a remédio", DENT, SEM_AINE, EX]),
}
SAIDA = os.environ.get("SAIDA", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "dados"))
def volta(x): # [versão, o que mostra, passos] e, quando a volta depende disso, [quem já foi atendido antes]
    return dict(versao=x[0], mostra=x[1], passos=[dict(conduta=p[0], dias=p[1], **(dict(resultado=p[2]) if len(p) > 2 else {})) for p in x[2]], **(dict(atendeu=x[3]) if len(x) > 3 else {}))
if __name__ == "__main__":
    import garganta, queimacao, inchaco, sopro, tosse, barriga, caminhada, pressao, ar, inicio, ardencia, clonazepam, familia
    for f in (garganta.F_, queimacao.F_, inchaco.F_, sopro.F_, tosse.F_, barriga.F_, caminhada.F_, pressao.F_, ar.F_, inicio.F_, ardencia.F_, clonazepam.F_, familia.F_):
        CAMINHOS.update(f.caminhos); BOAS.update(f.boas)
    import leituras
    import laudos, meses
    for cc in familia.parentesco([familia.lou]): # importar os casos reescreve os longos, e o parentesco volta com eles
        json.dump(cc, open(leituras.D + cc["id"] + ".json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=2)
    leituras.tudo(leituras.D, ["marlene", "valdir", "lourdes"]); meses.tudo(leituras.D, ["marlene", "valdir", "lourdes"]); laudos.tudo(leituras.D, ["marlene", "valdir", "lourdes"]) # importar os casos escreve os longos de novo
    for p, l in leituras.PASSOS.items(): CAMINHOS[p] = CAMINHOS[p] + l
    import chamados
    for p, l in chamados.caminhos().items(): CAMINHOS[p] = CAMINHOS[p] + [l]
    for p, l in meses.caminhos().items(): CAMINHOS[p] = CAMINHOS[p] + l
    json.dump({p: dict(boa=BOAS[p], voltas=[volta(x) for x in l]) for p, l in CAMINHOS.items()},
              open(SAIDA + "/caminhos.json",'w',encoding='utf-8',newline='\n'), ensure_ascii=False, indent=1)
    print(sum(len(l) for l in CAMINHOS.values()), "caminhos")
