class_name Corretor
extends RefCounted
# Confere etapas e fatos. Não julga o raciocínio nem a redação: isso exige leitura.
# "Nega alergias" conta como preenchido; só o silêncio conta como falta.

static func corrigir(f: Ficha) -> Dictionary:
	return {"em_branco": _em_branco(f), "nao_registrado": _nao_registrado(f), "sem_origem": _sem_origem(f), "numeros": _numeros(f),
		"terminou": f.conclusao().all(func(s: String) -> bool: return not f.vazia(s)), "criticas": _criticas(f)}

static func _em_branco(f: Ficha) -> Array: # [[página, [campos], título]]
	var saida := []
	for p: Dictionary in f.paginas:
		var faltam: Array = Ficha.secoes(p).filter(func(s: String) -> bool: return f.vazia(s) and not f.opcional(s))
		if faltam:
			saida.append([p.nome, faltam if p.has("campos") else [], Ficha.titulo(p)])
	return saida

static func _fontes(f: Ficha) -> Array: # o que já foi perguntado ou examinado: [nome, seções onde cabe]
	var saida := []
	for q: Dictionary in f.todas_as_perguntas():
		if q.id in f.perguntas:
			saida.append([q.rotulo, q.secoes])
	for e: String in f.caso.exame_secoes:
		if f.examinou(e):
			saida.append([e, f.caso.exame_secoes[e]])
	return saida

static func _nao_registrado(f: Ficha) -> Array: # perguntou, mas nenhuma seção onde caberia foi escrita
	return _fontes(f).filter(func(x: Array) -> bool: return x[1].all(func(s: String) -> bool: return f.vazia(s)))

static func _sem_origem(f: Ficha) -> Array: # escreveu, mas nada do que foi perguntado leva àquela seção
	var alcancadas := ["Nome", "Idade", "Gênero", "Extra", "Queixa Principal", "HDA", "Outros", "Hipóteses", "Plano",
		"Subjetivo", "Objetivo", "Avaliação"] # vêm da recepção, da fala inicial, do que se vê ou de você
	for x: Array in _fontes(f):
		alcancadas.append_array(x[1])
	return f.prontuario.keys().filter(func(s: String) -> bool: return not f.vazia(s) and s not in alcancadas)

static func _numeros(f: Ficha) -> Array: # valores escritos que não batem com nenhum medido
	var saida := []
	for par: Array in [["PA", "PA "], ["Peso", "Balança:"], ["Altura", "Balança:"], ["IMC", "Balança:"], ["Temp.", "Temperatura"], ["FR", "Temperatura"], ["Sat", "Temperatura"], ["FC", "Ausculta cardíaca:"]]:
		if f.vazia(par[0]):
			continue
		var medidos := ""
		for a in f.achados:
			if a.begins_with(par[1]):
				medidos += " " + a
		if medidos == "": # sem medida: já aparece em _sem_origem
			continue
		var achados_num := _lista_numeros(medidos)
		for n: String in _lista_numeros(f.prontuario[par[0]]):
			if n not in achados_num:
				saida.append(par[0])
				break
	return saida

static func _lista_numeros(t: String) -> Array:
	return RegEx.create_from_string("\\d+(,\\d+)?").search_all(t.replace(".", ",")).map(func(m: RegExMatch) -> String: return m.get_string())

static func _criticas(f: Ficha) -> Array: # perguntas e exames
	return f.caso.criticas.keys().filter(func(id: String) -> bool: return id not in f.perguntas and not f.examinou(id)).map(func(id: String) -> String:
		return ("Você não examinou: %s." if f.caso.exame.has(id) else "Você não perguntou sobre %s.") % f.caso.criticas[id])

static func em_bbcode(f: Ficha) -> String:
	var c := corrigir(f)
	var t := []
	_bloco(t, "Etapas em branco", c.em_branco.map(func(x: Array) -> String: return "[url=%s]%s[/url]%s" % [x[0], x[2], ": " + ", ".join(x[1]) if x[1] else ""]), "Nenhuma. A ficha está completa.")
	_bloco(t, "Você perguntou ou examinou, mas não escreveu", c.nao_registrado.map(func(x: Array) -> String: return "%s (cabe em %s)" % [x[0], " ou ".join(x[1])]), "Nada ficou de fora.")
	_bloco(t, "Você escreveu sem ter perguntado ou examinado", c.sem_origem, "Nada.")
	if c.numeros:
		_bloco(t, "Números que não batem com o que foi medido", c.numeros, "")
	if not c.terminou:
		_bloco(t, "O que não podia faltar", [], "Aparece quando você preencher %s." % " e ".join(f.conclusao()))
	else:
		_bloco(t, "O que não podia faltar", c.criticas, "Está tudo aqui.")
	t.append("Este corretor não avalia se a hipótese se sustenta. Para isso, mande o arquivo do prontuário para o Claude.")
	return "\n".join(t)

static func _bloco(t: Array, titulo: String, itens: Array, vazio: String) -> void:
	t.append("[color=#9c4f3f]%s[/color]" % titulo)
	for i: String in itens:
		t.append("- " + i)
	if itens.is_empty():
		t.append(vazio)
	t.append("")
