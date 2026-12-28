class_name Ajuda
extends Control
# O "?": acende na tela os termos que têm verbete e abre o resumo ao lado.
# Só alcança palavras que já estão na tela, para não entregar o que falta investigar.

signal fechado
const REALCE := Color(1.0, 0.8, 0.2, 0.25)

var verbetes: Array[String] # já abertos; é a lista da agenda, não uma cópia
var acesos: Array[Button] = []
var historico: Array[String] = []
var aviso: Label
var folha: Panel
var titulo: Label
var texto: RichTextLabel
var b_voltar: Button
var caderno := false

func _ready() -> void:
	size = Vector2(640, 360)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var faixa := Panel.new()
	faixa.position = Vector2(150, 2)
	faixa.size = Vector2(340, 26)
	add_child(faixa)
	aviso = Label.new()
	aviso.size = Vector2(340, 26)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	faixa.add_child(aviso)
	_montar_folha()

func _montar_folha() -> void:
	folha = Panel.new()
	folha.position = Vector2(296, 4)
	folha.size = Vector2(340, 352)
	add_child(folha)
	titulo = Label.new()
	titulo.position = Vector2(12, 8)
	titulo.add_theme_color_override("font_color", Color("9c4f3f"))
	folha.add_child(titulo)
	b_voltar = _botao("Voltar", Rect2(240, 6, 62, 28), voltar, folha)
	_botao("X", Rect2(306, 6, 24, 28), fechar, folha)
	texto = RichTextLabel.new()
	texto.bbcode_enabled = true
	texto.position = Vector2(12, 40)
	texto.size = Vector2(318, 302)
	texto.add_theme_color_override("default_color", Painel.TINTA)
	texto.meta_clicked.connect(_clicou)
	folha.add_child(texto)
	folha.hide()

func acender(alvo: Control) -> bool: # falso quando não há nada para mostrar
	if alvo == null:
		if verbetes:
			_abrir_caderno()
		return not verbetes.is_empty()
	for c: Control in alvo.find_children("*", "Control", true, false):
		if c.is_visible_in_tree():
			_acender_em(c)
	aviso.text = "Clique num termo aceso. Esc volta."
	return not acesos.is_empty()

func _acender_em(c: Control) -> void:
	if c is not Label and c is not Button and c is not TextEdit:
		return
	var origem := c.get_global_rect().position
	if c is Button: # uma pergunta com outra redação acende pelo nome que tem no prontuário
		var termos := Verbetes.achar(c.text) + Verbetes.achar(c.get_meta("nome", ""))
		if termos:
			_realcar(c.get_global_rect(), termos[0].id, c)
		return
	for a: Dictionary in Verbetes.achar(c.text):
		for r in _faixas(c, a.inicio, a.fim):
			_realcar(Rect2(origem + r.position, r.size), a.id, c)

func _faixas(c: Control, inicio: int, fim: int) -> Array[Rect2]: # uma por linha de texto
	var saida: Array[Rect2] = []
	for i in range(inicio, fim):
		var r: Rect2
		if c is Label:
			r = c.get_character_bounds(i)
		else:
			var antes: String = c.text.substr(0, i)
			var linha := antes.count("\n")
			r = Rect2(c.get_rect_at_line_column(linha, i - (antes.rfind("\n") + 1) + 1))
		if r.size.x <= 0 or r.position.x < 0 or r.position.y < 0:
			continue
		if saida and absf(saida[-1].position.y - r.position.y) < 2:
			saida[-1] = saida[-1].merge(r)
		else:
			saida.append(r)
	return saida

func _realcar(area: Rect2, id: String, dono: Control) -> void:
	var pai := dono.get_parent()
	while pai is Control: # não acende o que a rolagem escondeu
		if pai is ScrollContainer and not pai.get_global_rect().has_point(area.get_center()):
			return
		pai = pai.get_parent()
	var b := _botao("", Rect2(area.position - global_position, area.size).grow(1), abrir.bind(id), self)
	var s := Painel.caixa(REALCE, 0)
	s.border_color = Color("c77f00")
	s.border_width_bottom = 3
	for estado in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(estado, s)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.set_meta("id", id)
	move_child(b, 0) # abaixo da folha
	acesos.append(b)

func _botao(t: String, area: Rect2, acao: Callable, pai: Node) -> Button:
	var b := Button.new()
	b.clip_text = true
	b.text = t
	b.position = area.position
	b.size = area.size
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(acao)
	pai.add_child(b)
	return b

func abrir(id: String) -> void:
	historico.append(id)
	if id not in verbetes:
		verbetes.append(id)
	_mostrar()

func _mostrar() -> void:
	var v: Dictionary = Verbetes.todos()[historico[-1]]
	titulo.text = v.nome
	texto.text = "%s\n\nConferido em %s." % [Verbetes.em_bbcode(historico[-1]), v.conferido]
	texto.scroll_to_line(0)
	folha.show()

func _abrir_caderno() -> void:
	caderno = true
	historico.clear()
	var linhas := []
	for id in verbetes:
		linhas.append("[url=verbete:%s][color=#1f7a68]%s[/color][/url]" % [id, Verbetes.todos()[id].nome])
	titulo.text = "Caderno: %d de %d verbetes" % [linhas.size(), Verbetes.todos().size()]
	texto.text = "\n".join(linhas)
	aviso.get_parent().hide()
	folha.show()

func _clicou(meta: Variant) -> void:
	if str(meta).begins_with("verbete:"):
		abrir(str(meta).trim_prefix("verbete:"))
	else:
		OS.shell_open(str(meta))

func voltar() -> void:
	if historico.is_empty():
		fechar()
		return
	historico.pop_back()
	if historico:
		_mostrar()
	elif caderno:
		_abrir_caderno()
	else:
		folha.hide()

func fechar() -> void:
	fechado.emit()
	queue_free()
