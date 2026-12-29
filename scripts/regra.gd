class_name Regra
extends RefCounted
# Condições escritas nos dados dos casos. Servem para escolher como a pessoa volta e para comentar a conduta.
# Todas as chaves da condição precisam valer; "qualquer" é uma lista de alternativas.

static func vale(q: Dictionary, conduta: Dictionary, perguntas: Array) -> bool:
	var remedios: Array = conduta.get("remedios", {}).keys()
	for chave: String in q:
		var ok := true
		match chave:
			"qualquer": ok = q[chave].any(func(x: Dictionary) -> bool: return vale(x, conduta, perguntas))
			"remedio": ok = _algum(q[chave], remedios)
			"sem_remedio": ok = not _algum(q[chave], remedios)
			"ja_receitou": ok = _algum(q[chave], conduta.get("ja_receitou", [])) # em qualquer consulta desta pessoa
			"nunca_receitou": ok = not _algum(q[chave], conduta.get("ja_receitou", []))
			"cuidado": ok = _algum(q[chave], conduta.get("cuidados", []))
			"sem_cuidado": ok = not _algum(q[chave], conduta.get("cuidados", []))
			"exame": ok = _algum(q[chave], conduta.get("exames", []))
			"exames": ok = q[chave].all(func(x: String) -> bool: return x in conduta.get("exames", []))
			"sem_exame": ok = not _algum(q[chave], conduta.get("exames", []))
			"perguntou": ok = _algum(q[chave], perguntas)
			"atendeu": ok = _algum(q[chave], conduta.get("atendeu", [])) # um parente já foi atendido por você
			"nao_atendeu": ok = not _algum(q[chave], conduta.get("atendeu", []))
			"contou": ok = _algum(q[chave], conduta.get("contado", [])) # nesta consulta, você contou o que o parente disse na dele
			"contaram": ok = _algum(q[chave], conduta.get("contaram", [])) # na consulta de um parente, contaram o que esta pessoa disse aqui
			"nao_contaram": ok = not _algum(q[chave], conduta.get("contaram", []))
			"usa": ok = _algum(q[chave], conduta.usando) # receitado agora ou mantido do que já tomava
			"nao_usa": ok = not _algum(q[chave], conduta.usando)
			"acao": ok = q[chave].keys().all(func(x: String) -> bool: return conduta.get("em_uso", {}).get(x, "Manter") in q[chave][x])
			"ritmo": ok = conduta.get("escada", {}).values().any(func(e: Dictionary) -> bool: return Escada.ritmo(e) in q[chave])
			"leitura": ok = q[chave].keys().any(func(r: String) -> bool: return _algum(q[chave][r], conduta.get("leitura", {}).get(r, []))) # como a pessoa leu a receita
			"mal_escrito": ok = _algum(q[chave], conduta.get("mal_escrito", [])) # receitado com um erro que muda o tratamento
			"escreveu": ok = q[chave].any(func(r: String) -> bool: return conduta.get("leitura", {}).has(r) and r not in conduta.mal_escrito) # receitado, e dá para seguir ao pé da letra
			"chamou", "guardou", "repetiu", "chegou": ok = _algum(q[chave], conduta.get(chave, [])) # o que se fez com o resultado que chegou antes de a pessoa voltar
			"nao_chegou": ok = not _algum(q[chave], conduta.get("chegou", []))
			"pressao_certa": ok = conduta.get("pressao_certa", false) == q[chave]
			"examinou": ok = _algum(q[chave], conduta.examinou)
			"retorno_max": ok = conduta.get("retorno", 0) > 0 and conduta.retorno <= q[chave]
			"mexeu": ok = _lista(q[chave]).all(func(x: String) -> bool: return _mexeu(x, conduta))
			"nao_mexeu": ok = not _lista(q[chave]).any(func(x: String) -> bool: return _mexeu(x, conduta))
		if not ok:
			return false
	return true

static func _algum(procurados: Array, lista: Array) -> bool:
	return procurados.any(func(x: String) -> bool: return x in lista)

static func _mexeu(remedio: String, conduta: Dictionary) -> bool: # reduziu ou suspendeu o que a pessoa já usava
	return conduta.get("em_uso", {}).get(remedio, "Manter") in ["Reduzir", "Suspender"]

static func _lista(x: Variant) -> Array:
	return x if x is Array else [x]
