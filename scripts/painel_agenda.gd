extends Computador
# O dia no computador: quem vem agora, quem já foi, o que falta escrever e o relógio adiantado.
signal escolheu(visita: Dictionary)
signal pediu_resultados

func _ready() -> void:
	ligar()
	var dia := Agenda.por_extenso(agenda.hoje)
	titulo(dia.left(1).to_upper() + dia.substr(1), Vector2(12, 38))
	_hoje()
	_ao_lado()
	var alvo := agenda.proximo_evento()
	rotulo(_recado(), Vector2(12, 339))
	var chegaram := agenda.bandeja().size()
	if chegaram > 0:
		var r := botao("%d resultado%s na bandeja" % [chegaram, "s" if chegaram > 1 else ""], Rect2(402, 292 if alvo > 0 else 323, 230, 28), pediu_resultados.emit)
		r.icon = load("res://arte/icones/bandeja.png")
	if alvo > 0:
		var b := botao("Adiantar o relógio até %s" % Agenda.hora(alvo), Rect2(402, 323, 230, 28), _adiantar)
		b.icon = load("res://arte/icones/relogio.png")

func _recado() -> String:
	if not agenda.aberta:
		return "A UBS está fechada. Abra a porta da frente."
	if agenda.atual != "":
		return "%s está no consultório." % agenda.pacientes[agenda.atual].nome
	if agenda.intervalo() and agenda.minuto < Agenda.turnos()[-1][0]:
		return "Intervalo até as %s. Dá para completar prontuários." % Agenda.hora(Agenda.turnos()[-1][0])
	if agenda.farmacia.receitas and agenda.esperando().is_empty():
		return "%s espera remédio na farmácia." % agenda.pacientes[agenda.farmacia.receitas[0].id].nome
	if agenda.pode_fechar():
		return "Acabou por hoje. Feche a UBS na porta da frente."
	if agenda.esperando():
		return "Chame %s na sala de espera." % agenda.pacientes[agenda.esperando()[0].id].nome
	return "Ninguém na sala de espera ainda."

func _hoje() -> void:
	var hoje := agenda.marcadas(agenda.de_hoje())
	var lista := coluna(Rect2(10, 55, 386 if hoje.size() <= 5 else 388, 284))
	lista.add_theme_constant_override("separation", 1)
	for v: Dictionary in hoje:
		_visita(v, lista)
	if hoje.is_empty():
		linha("Ninguém marcado para hoje.", lista)

func _visita(v: Dictionary, lista: Node) -> void:
	var p: Dictionary = agenda.pacientes[v.id]
	var na_sala: bool = v.id == agenda.atual and not v.feita
	var c := Panel.new()
	c.custom_minimum_size = Vector2(376, 56)
	c.add_theme_stylebox_override("panel", caixa(Color("e8ecef") if v.feita else Color("ffeccf") if na_sala else Color("ffffff"), 2))
	lista.add_child(c)
	corpo = c
	rotulo(Agenda.hora(v.hora), Vector2(8, 20)).add_theme_color_override("font_color", TITULO)
	rosto(p.retrato, 52, Vector2(48, 0))
	var quem: PackedStringArray = p.identificacao.split(", ", true, 2)
	rotulo("%s, %s" % [quem[0], quem[1]], Vector2(110, 6)).add_theme_color_override("font_color", Color("5d4180"))
	var texto := _confianca(v) if v.consulta > 1 else "\"%s\"" % p.queixa
	var l := rotulo(texto, Vector2(110, 20), 180)
	l.max_lines_visible = 2
	l.add_theme_constant_override("line_spacing", -3)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
	l.size = Vector2(180, 32)
	if v.feita or na_sala:
		var b := botao("Abrir", Rect2(302, 14, 74, 28), escolheu.emit.bind(v))
		b.icon = load("res://arte/icones/prontuario.png")
	else:
		var chegou: bool = v in agenda.esperando()
		icone("certo" if chegou else "casa", Vector2(292, 20))
		rotulo("Sem hora" if v.get("veio", "") == "sozinha" else "Chegou" if chegou else "Vai chegar", Vector2(310, 20)).add_theme_color_override("font_color", TINTA if chegou else APAGADO)
	corpo = null

func _confianca(v: Dictionary) -> String:
	var n := int(Ficha.ler("%s/%s/consulta_%d.json" % [agenda.raiz, v.id, int(v.consulta) - 1]).get("vinculo", 0))
	return "Retorno %d. %s" % [v.consulta - 1, "Desconfia de você." if n < 0 else "Ainda conhece pouco você." if n < 2 else "Começa a confiar." if n < 4 else "Confia em você."]

func _ao_lado() -> void:
	var ocupado := int(agenda.bandeja().size() > 0) + int(agenda.proximo_evento() > 0) # botões embaixo
	var lista := coluna(Rect2(402, 38, 230, 312 - 31 * ocupado))
	linha("Comunidade", lista, TITULO)
	_barra("Prestígio", "estrela", agenda.prestigio, lista)
	linha(agenda.fama() + ".", lista, APAGADO)
	for tema: String in agenda.experiencia:
		_barra(tema, "psiquico" if tema == "Saúde mental" else "relogio" if tema == "Sono" else "alerta", roundi(agenda.dominio(tema) * 100), lista)
	var soltos := agenda.sem_retorno()
	if soltos:
		linha("Saíram sem retorno", lista, TITULO)
	for id: String in soltos:
		var h := HBoxContainer.new()
		lista.add_child(h)
		rosto(agenda.pacientes[id].retrato, 32, Vector2.ZERO, h)
		linha(agenda.pacientes[id].nome, h).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var b := botao("Procurar", Rect2(0, 0, 92, 28), _procurar.bind(id), h)
		b.icon = load("res://arte/icones/casa.png")
	linha("Próximos dias", lista, TITULO)
	var dias := {}
	for v: Dictionary in agenda.marcadas(agenda.proximas()):
		dias[v.data] = dias.get(v.data, []) + [v.id]
	for data: String in dias:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 2)
		lista.add_child(h)
		var l := linha("%s\n%s" % [Agenda.por_extenso(data).left(3), Agenda.curta(data).left(5)], h)
		l.add_theme_constant_override("line_spacing", -3)
		for id: String in dias[data]:
			rosto(agenda.pacientes[id].retrato, 32, Vector2.ZERO, h)
	if dias.is_empty():
		linha("Ninguém ainda.", lista)

func _barra(nome: String, desenho: String, valor: int, lista: Node) -> void:
	var b := Barra.new()
	b.custom_minimum_size = Vector2(214, 21)
	b.nome = nome
	b.valor = valor
	b.icone = load("res://arte/icones/%s.png" % desenho)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lista.add_child(b)

func _procurar(id: String) -> void:
	agenda.chamar_de_volta(id)
	_refazer.call_deferred()

func _adiantar() -> void:
	agenda.adiantar()
	_refazer.call_deferred()

func _refazer() -> void:
	for filho in get_children():
		filho.free()
	_ready()
