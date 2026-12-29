# Quem melhora muda de cara: que desenho cada retorno usa no lugar do da chegada. Os desenhos saem de VARIANTES, em ferramentas/retratos.py, com o nome "<id>_<traje>".
# O ícone do prontuário continua o da chegada, que é a foto do cadastro.
TRAJES={
 "nelson":dict(firme="terminou a_linha_na_agulha mordeu_a_lingua cadeira mao_parada"),"dirce":dict(sarou="terminou tapete_fora tapete_dentro quatro_noites boca_seca luz_acesa terceira_queda"),
 "ademir":dict(dormiu="terminou deposito as_gotas_no_deposito"),"rogerio":dict(sobrio="a_formiga na_terceira"),
 "leandro":dict(sarou="tratado"),"sergio":dict(dormiu="voltou_a_assobiar seis_horas"),"odete":dict(sarou="voltou_lucida comida_do_hospital so_um_parado"),"wagner":dict(sarou="vendeu camisa_limpa"),
 "sandra":dict(sarou="rosto_de_volta"),"joel":dict(dormiu="aparelho_a_caminho"),"patricia":dict(sarou="a_ladeira_inteira alarme_no_celular mal_acordava ambulancia"),
 "kaua":dict(sarou="operado enganado furou"),"firmino":dict(sarou="aliviado madrugada"),"celio":dict(sarou="hospital sem_febre internou"),"ivanilda":dict(sarou="anticoagulada"),
 "nilton":dict(sarou="stent fraco ladeira"),"neide":dict(sarou="internou desmaiou cuidada"),"simone":dict(sarou="com_fome oito_dias dois_dias_no_soro a_irma_levou sem_febre"),
 "vinicius":dict(dormiu="dormiu"),
 "fabio":dict(sarou="alta sangrou recuperando"),"caio":dict(sarou="dose_unica dez_dias outro_antibiotico sem_tratamento"),"wesley":dict(sarou="drenado bem"),"rita":dict(sarou="depois_da_reacao copia sem_tratamento"),"fatima":dict(sarou="sarou do_hospital recuou"),
}
def por(caso):
    t={v:q for q,vs in TRAJES.get(caso["id"],{}).items() for v in vs.split()}; nomes=[v["nome"] for v in caso["retorno"]["versoes"]]; assert set(t)<=set(nomes),(caso["id"],set(t)-set(nomes))
    for v in caso["retorno"]["versoes"]:
        if v["nome"] in t: v["traje"]=caso["id"]+"_"+t[v["nome"]]
