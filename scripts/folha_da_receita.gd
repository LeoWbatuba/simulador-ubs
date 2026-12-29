class_name FolhaDaReceita
extends Control
# A folha que a pessoa leva para casa, inteira, antes de sair. À direita, o dia dela do jeito que ficou escrito. Assinar encerra a consulta.
signal assinou

const CANETA := Color("3a639f")
const PAPEL := Rect2(10, 8, 334, 344)
const LINHA := Vector2(24, 312) # onde a assinatura começa, dentro do papel
const RUBRICA := [Vector2(0, 0), Vector2(7, -13), Vector2(12, 2), Vector2(17, -5), Vector2(21, 1), Vector2(27, -4), Vector2(32, 1), Vector2(39, -15), Vector2(43, -1), Vector2(50, -6), Vector2(55, 0), Vector2(62, -4), Vector2(68, 0), Vector2(78, -9), Vector2(70, -11), Vector2(74, 3), Vector2(92, -3), Vector2(108, -7)]

var painel: Computador
var papel: Panel
var lista: VBoxContainer
var _tinta := 0.0 # quanto da assinatura já saiu, de 0 a 1
var _som := AudioStreamPlayer.new()

func montar(p: Computador, conduta: Dictionary) -> void:
	painel = p
	size = p.size
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_som)
	var f: Ficha = p.ficha
	papel = Panel.new()
	papel.position = PAPEL.position
	papel.size = PAPEL.size
	papel.add_theme_stylebox_override("panel", Painel.caixa(Color("fffefa"), 2))
	papel.draw.connect(_desenhar_papel)
	add_child(papel)
	p.icone("../receita/timbre", Vector2(12, 8), papel)
	_texto("Unidade Básica de Saúde", Vector2(48, 6), 200, Computador.TITULO)
	_texto("%s" % f.caso.nome, Vector2(48, 21), 190)
	_texto(Agenda.curta(f.data), Vector2(250, 6), 74, Computador.APAGADO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lista = p.coluna(Rect2(14, 47, 308, 238), papel)
	lista.add_theme_constant_override("separation", 0)
	_escrever(f, conduta)
	_texto("Assinatura", Vector2(24, 318), 140, Computador.APAGADO)
	var volta := int(conduta.retorno)
	_texto("Sem retorno marcado" if volta == 0 else "Voltar em %s" % Agenda.curta(Agenda.somar(f.data, volta)), Vector2(164, 318), 158).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# ---------- à direita, o dia
	var receitas := {}
	for r: String in conduta.remedios:
		if conduta.receitas.has(r):
			receitas[r] = conduta.receitas[r]
	var topo := 8.0
	if receitas:
		_solto("O dia, como está escrito", Vector2(352, topo), 276, Computador.TITULO)
		var fita := Fita.new()
		fita.position = Vector2(352, topo + 20)
		add_child(fita)
		fita.mostrar(receitas, f.caso)
		topo += 84
	var vazios := receitas.keys().filter(func(r: String) -> bool: return Receita.frase(r, receitas[r], f.caso, "____").contains("____"))
	if vazios and f.dificuldade == "simples":
		_solto("Há espaço em branco em: %s. A pessoa vai fazer o que o papel disser, e não o que você quis dizer." % ", ".join(vazios).to_lower(), Vector2(352, topo), 276, Color("b0402f"))
	else:
		_solto("A pessoa vai fazer o que o papel disser, e não o que você quis dizer." if receitas else "Uma folha sem remédio também é uma conduta.", Vector2(352, topo), 276)
	p.rosto(f.caso.retrato, 112, Vector2(432, 196), self)
	p.botao("Voltar e mudar", Rect2(352, 322, 122, 28), queue_free, self)
	var b := p.botao("Assinar e entregar", Rect2(480, 322, 150, 28), assinar, self)
	Painel.pintar(b, p.cor)

func _texto(t: String, onde: Vector2, largura: float, cor := Painel.TINTA) -> Label:
	return _rotulo(t, onde, largura, cor, papel)

func _solto(t: String, onde: Vector2, largura: float, cor := Painel.TINTA) -> Label:
	return _rotulo(t, onde, largura, cor, self)

func _rotulo(t: String, onde: Vector2, largura: float, cor: Color, pai: Node) -> Label:
	var l := Label.new()
	l.position = onde
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(largura, 0)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_constant_override("line_spacing", -1)
	pai.add_child(l)
	l.text = t
	return l

func _linha(t: String, cor := Painel.TINTA, onde: Node = null) -> Label:
	var l := painel.linha(t, onde if onde else lista, cor)
	l.add_theme_constant_override("line_spacing", -2)
	return l

func _escrever(f: Ficha, c: Dictionary) -> void:
	var n := 0
	for r: String in c.remedios:
		n += 1
		if n > 1:
			lista.add_child(HSeparator.new())
		if not c.receitas.has(r):
			_linha("%d. %s %s" % [n, r, c.remedios[r]], CANETA)
			continue
		var l: Dictionary = c.receitas[r]
		var h := HBoxContainer.new()
		lista.add_child(h)
		var nome := _linha("%d. %s" % [n, Receita.titulo(r, l)], Painel.TINTA, h)
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var q := Label.new()
		q.text = Receita.quantidade(r, l, int(c.retorno))
		q.add_theme_color_override("font_color", Computador.APAGADO)
		h.add_child(q)
		_linha(Receita.frase(r, l, f.caso, "____"), CANETA)
	if n == 0:
		_linha("Nenhum remédio novo.", CANETA)
	var igual := []
	for r: String in f.ja_usa():
		if c.remedios.has(r):
			continue
		var acao: String = c.em_uso.get(r, "Manter")
		var texto: String = f.caso.get("doses", {}).get(r, {}).get(acao, "")
		match acao:
			"Manter": igual.append(r.to_lower())
			"Suspender": _linha("Parar de tomar: %s." % r.to_lower(), Color("b0402f"))
			_: _linha("%s %s%s." % [acao, r.to_lower(), ": " + Escada.em_texto(c.escada[r]) if c.escada.has(r) else " " + texto if texto != "" else ""], CANETA)
	if igual:
		_linha("Continuar igual: %s." % ", ".join(igual), CANETA)
	if c.exames:
		_linha("Exames: %s." % ", ".join(c.exames))
	if c.cuidados:
		_linha("Combinado: %s." % "; ".join(c.cuidados.map(func(x: String) -> String: return x.left(1).to_lower() + x.substr(1) if x != x.to_upper() else x)))

func _draw() -> void: # escurece a tela de trás
	draw_rect(Rect2(-Janela.sobra, size + Janela.sobra * 2.0), Color(Computador.MOLDURA, 0.96))
	draw_rect(Rect2(346, 0, 294, 360), Painel.PAPEL)

func _desenhar_papel() -> void:
	papel.draw_rect(Rect2(12, 42, 310, 2), Computador.TITULO)
	for x in range(24, 150, 4):
		papel.draw_rect(Rect2(x, 316, 2, 1), Computador.APAGADO)
	var total := RUBRICA.size() - 1
	for i in total:
		var parte := clampf(_tinta * total - i, 0.0, 1.0)
		if parte > 0:
			papel.draw_line(LINHA + RUBRICA[i], LINHA + RUBRICA[i].lerp(RUBRICA[i + 1], parte), CANETA, 2.0)

func assinar() -> void:
	if _tinta > 0:
		return
	_tocar("caneta")
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		_tinta = v
		papel.queue_redraw(), 0.01, 1.0, 0.9)
	t.tween_callback(func() -> void:
		_tocar("carimbo")
		var c := TextureRect.new()
		c.texture = load("res://arte/receita/carimbo.png")
		c.position = Vector2(88, 262)
		papel.add_child(c))
	t.tween_interval(0.45)
	t.tween_property(papel, "position:y", 372.0, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(assinou.emit)

func _tocar(nome: String) -> void:
	_som.stream = load("res://arte/sons/%s.wav" % nome)
	_som.play()
