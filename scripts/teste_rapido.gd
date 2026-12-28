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

static func perguntar_tudo(f: Ficha) -> void:
	for q: Dictionary in f.todas_as_perguntas():
		var jeitos: Array = q.get("jeitos", []).filter(func(j: Dictionary) -> bool: return j.get("serve", true))
		f.perguntar(q, jeitos[0] if jeitos else {})

static func examinar_tudo(f: Ficha) -> void:
	for e: String in f.caso.exame:
		f.examinar(e)
	f.achar(f.caso.balanca)
	if f.medidas.is_empty():
		f.medir_pressao({"s": f.caso.pressao.sistolica, "d": f.caso.pressao.diastolica, "zero": f.caso.get("braco", {}).get("ate_zero", false), "tecnica": []})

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
		return caminhos(f.caso.id).boa.duplicate(true)
	return {"principal": f.caso.avaliacao.principal.keys()[0].trim_suffix(" (confirmado)"), "certeza": "Hipótese", "diferenciais": [], "remedios": f.conduta_anterior().get("remedios", {}).duplicate(),
		"em_uso": {}, "exames": [], "cuidados": ["Explicar a hipótese e o plano"], "retorno": 14}

static func montar_volta(agenda: Agenda, id: String, passos: Array) -> void: # as consultas anteriores, encerradas, e a de hoje na fila
	var dias: int = passos.reduce(func(s: int, p: Dictionary) -> int: return s + int(p.dias), 0)
	var data := Agenda.somar(agenda.hoje, -dias)
	var n := 1
	for p: Dictionary in passos:
		var f := Ficha.new(Agenda.caminho(id), agenda.raiz, n, data)
		perguntar_tudo(f)
		examinar_tudo(f)
		escrever_tudo(f)
		var c: Dictionary = {"principal": f.caso.avaliacao.principal.keys()[0].trim_suffix(" (confirmado)"), "certeza": "Hipótese", "diferenciais": [], "retorno": int(p.dias)}.merged(p.conduta.duplicate(true))
		c.devolutiva = Avaliador.avaliar(f, c)
		f.encerrar(c)
		data = Agenda.somar(data, int(p.dias))
		n += 1
	agenda.receber_ja(id, n)
