class_name TesteRapido
extends RefCounted
# O que o modo desenvolvedor faz de uma vez: responder, examinar, escrever e montar retornos já com a conduta feita.

static func caminhos(id: String) -> Dictionary: # {boa, voltas: [{versao, mostra, passos: [{conduta, dias}]}]}
	return Ficha.ler("res://dados/caminhos.json")[id]

const BRACOS := [
	["Sem nada de especial", {"sistolica": 126, "diastolica": 82, "frequencia": 74}, {}],
	["Hiato auscultatório", {"sistolica": 172, "diastolica": 98, "frequencia": 76}, {"circunferencia": 32, "hiato": [0.24, 0.6]}],
	["Som que não some", {"sistolica": 112, "diastolica": 68, "frequencia": 86}, {"ate_zero": true}],
	["Sons fracos", {"sistolica": 94, "diastolica": 62, "frequencia": 108}, {"som": 0.35}],
	["Ritmo irregular, como na fibrilação atrial", {"sistolica": 146, "diastolica": 84, "frequencia": 96}, {"ritmo": "irregular"}],
	["Braço grosso", {"sistolica": 136, "diastolica": 86, "frequencia": 80}, {"circunferencia": 39, "som": 0.75}],
	["Braço fino", {"sistolica": 118, "diastolica": 74, "frequencia": 72}, {"circunferencia": 24}],
]

static func braco_de_treino(qual: int, raiz: String) -> Ficha: # -1 sorteia sem dizer qual
	for a in DirAccess.get_files_at(raiz + "/rosa") if DirAccess.dir_exists_absolute(raiz + "/rosa") else []:
		DirAccess.remove_absolute(raiz + "/rosa/" + a)
	var f := Ficha.new(Agenda.caminho("rosa"), raiz, 1, "2027-01-04")
	var b: Array = BRACOS[qual] if qual >= 0 else BRACOS.pick_random()
	f.caso.pressao = b[1].duplicate()
	if qual < 0:
		f.caso.pressao.sistolica += randi_range(-6, 6) * 2
		f.caso.pressao.diastolica += randi_range(-3, 3) * 2
	f.caso.braco = {"circunferencia": 30}.merged(b[2], true)
	return f

static func coracao_de_treino(raiz: String) -> Ficha: # o corpo de alguém sem história, só para ouvir
	return braco_de_treino(0, raiz)

static func sons_de_treino() -> Array: # [{grupo, itens: [{nome, coracao, fc, procure, porque}]}]
	return Ficha.ler("res://dados/coracao.json").treino

static func som_de_treino(nome: String) -> Dictionary:
	var c := Ficha.ler("res://dados/coracao.json")
	var todos: Array = c.treino.reduce(func(l: Array, g: Dictionary) -> Array: return l + g.itens, [])
	var achou: Array = todos.filter(func(i: Dictionary) -> bool: return i.nome == nome)
	var t: Dictionary = achou[0] if achou else todos.pick_random()
	t.mostra = not achou.is_empty()
	if t.has("coracao"):
		t.coracao.achados = t.coracao.achados.map(func(a: Dictionary) -> Dictionary: return a.merged(c.sons[a.som]))
	return t

static func som_seguinte(nome: String) -> String:
	var nomes: Array = sons_de_treino().reduce(func(l: Array, g: Dictionary) -> Array: return l + g.itens.map(func(i: Dictionary) -> String: return i.nome), [])
	return nomes[(nomes.find(nome) + 1) % nomes.size()]

static func lista_de_sons(p: Painel, topo: float, ouvir: Callable) -> void: # ouvir recebe o nome do som, ou vazio para sortear
	p.rotulo("Corações, pulmões, barrigas, pernas, pescoços, gargantas, marchas, reflexos e mãos para examinar, fora da consulta. Os sons são sintéticos e ainda não foram conferidos por quem ausculta.", Vector2(14, topo), 590).add_theme_color_override("font_color", Color("5a6478"))
	var lista := p.coluna(Rect2(12, topo + 36, 400, 336 - topo - 36))
	for g: Dictionary in sons_de_treino():
		p.linha(g.grupo, lista, Color("9c4f3f"))
		var grade := GridContainer.new()
		grade.columns = 2
		lista.add_child(grade)
		for i: Dictionary in g.itens:
			var b := p.botao(i.nome, Rect2(0, 0, 188, 24), ouvir.bind(i.nome), grade)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			Painel.justo(b)
	p.botao("Sortear sem me dizer qual", Rect2(424, topo + 36, 188, 28), ouvir.bind("")).alignment = HORIZONTAL_ALIGNMENT_LEFT

static func perguntar_tudo(f: Ficha) -> void:
	for q: Dictionary in f.todas_as_perguntas():
		var jeitos: Array = q.get("jeitos", []).filter(func(j: Dictionary) -> bool: return j.get("serve", true))
		f.perguntar(q, jeitos[0] if jeitos else {})

static func examinar_tudo(f: Ficha, mal := false) -> void:
	for e: String in f.caso.exame:
		f.examinar(e)
	f.achar(f.caso.balanca)
	if f.medidas.is_empty():
		medir(f, mal)

static func medir(f: Ficha, mal := false) -> void: # mal: logo depois da correria, e uma vez só
	var a: Array = f.caso.get("braco", {}).get("agitado", [0, 0]) if mal else [0, 0]
	f.medir_pressao({"s": f.caso.pressao.sistolica + a[0], "d": f.caso.pressao.diastolica + a[1], "zero": f.caso.get("braco", {}).get("ate_zero", false), "tecnica": []})

static func escrever_tudo(f: Ficha) -> void: # cada achado na primeira página onde cabe
	for p: Dictionary in f.paginas:
		for s: String in Ficha.secoes(p):
			if f.vazia(s):
				var valores := f.achados.map(func(a: String) -> String: return Ficha.valor(a, s)).filter(func(v: String) -> bool: return v != "")
				var meus := f.achados.filter(func(a: String) -> bool: return s in f.cabe(a))
				f.prontuario[s] = valores[-1] if valores else "\n".join(meus) if meus else "Escrito pelo modo de teste."
	f.salvar()

static func conduta_boa(f: Ficha) -> Dictionary: # na volta, repete o que já está em curso e acerta só a hipótese
	if not f.retorno():
		return _com_receitas(caminhos(f.caso.id).boa.duplicate(true), f)
	return _com_receitas({"principal": f.caso.avaliacao.principal.keys()[0].trim_suffix(" (confirmado)"), "certeza": "Hipótese", "diferenciais": [], "remedios": f.conduta_anterior().get("remedios", {}).duplicate(),
		"em_uso": {}, "exames": [], "cuidados": ["Explicar a hipótese e o plano"], "origem": f.caso.get("origem", {}).get("certas", []), "retorno": 14}, f)

static func _com_receitas(c: Dictionary, f: Ficha) -> Dictionary: # a folha preenchida, como se você tivesse escrito
	Receita.completar(c, f.caso)
	return c

static func dias_ate_voltar(f: Ficha, p: Dictionary) -> int: # já encerrada. No caminho em que um resultado muda a volta, resolve a bandeja no dia em que ele chega
	if not p.has("resultado"):
		return f.prazo(int(p.dias))
	var dia := Agenda.util(Agenda.somar(f.data, f.espera(p.resultado.exame, "Pedir com prioridade e acompanhar" in f.conduta.cuidados)))
	for r: Dictionary in f.chegaram(dia, Agenda.somar(f.data, int(p.dias))):
		if r.exame == p.resultado.exame:
			var linhas: Array = f.folha_do_laudo(r.chave, r.texto).linhas
			f.decidir(r, p.resultado.fez, range(linhas.size()).filter(func(i: int) -> bool: return linhas[i].fora), dia)
	return Agenda.entre(f.data, Agenda.util(Agenda.somar(dia, 1)))

static func montar_volta(agenda: Agenda, id: String, passos: Array, atendeu: Array = []) -> void: # as consultas anteriores, encerradas, e a de hoje na fila
	var dias := _percorrer(agenda, id, passos, agenda.hoje) # quanto tudo demora, porque a pessoa pode voltar antes ou depois do marcado
	for a in DirAccess.get_files_at("%s/%s" % [agenda.raiz, id]) if passos else PackedStringArray():
		DirAccess.remove_absolute("%s/%s/%s" % [agenda.raiz, id, a])
	for quem: String in atendeu:
		atender_parente(agenda.raiz, quem, Agenda.somar(agenda.hoje, -dias))
	_percorrer(agenda, id, passos, Agenda.somar(agenda.hoje, -dias))
	agenda.receber_ja(id, passos.size() + 1)

static func atender_parente(raiz: String, id: String, data: String) -> void: # uma consulta encerrada de outra pessoa, para a volta que depende de você já tê-la atendido
	for a in DirAccess.get_files_at("%s/%s" % [raiz, id]) if DirAccess.dir_exists_absolute("%s/%s" % [raiz, id]) else PackedStringArray():
		DirAccess.remove_absolute("%s/%s/%s" % [raiz, id, a])
	var f := Ficha.new(Agenda.caminho(id), raiz, 1, data)
	perguntar_tudo(f)
	examinar_tudo(f)
	escrever_tudo(f)
	f.encerrar(conduta_boa(f))

static func _percorrer(agenda: Agenda, id: String, passos: Array, desde: String) -> int:
	var data := desde
	for n in range(1, passos.size() + 1):
		var p: Dictionary = passos[n - 1]
		var f := Ficha.new(Agenda.caminho(id), agenda.raiz, n, data)
		perguntar_tudo(f)
		examinar_tudo(f, p.conduta.get("mal_medida", false))
		escrever_tudo(f)
		var c: Dictionary = {"principal": f.caso.avaliacao.principal.keys()[0].trim_suffix(" (confirmado)"), "certeza": "Hipótese", "diferenciais": [], "retorno": int(p.dias)}.merged(p.conduta.duplicate(true))
		Receita.completar(c, f.caso)
		c.devolutiva = Avaliador.avaliar(f, c)
		f.encerrar(c)
		data = Agenda.somar(data, dias_ate_voltar(f, p))
	return Agenda.entre(desde, data)
