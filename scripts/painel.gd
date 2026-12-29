class_name Painel
extends Panel
# Base de toda janela aberta por cima da sala.

signal fechado
signal pediu_ajuda

const TINTA := Color("2a2438")
const PAPEL := Color("fffdf4")
var ficha: Ficha
var gasta_tempo := false # o relógio só anda na sala, na conversa e nos exames; escrever e decidir é de graça
var r_hora: Label # quem monta o jogo escreve aqui
var corpo: Control # onde entram rótulos e botões; sem ele, direto no painel

static func criar_tema() -> Theme:
	var t := Theme.new()
	t.default_font = load("res://arte/fonte.woff2")
	t.default_font_size = 16
	t.set_color("font_color", "Label", TINTA)
	t.set_stylebox("panel", "Panel", caixa(PAPEL, 4))
	for par: Array in [["normal", "dfe6ea"], ["hover", "8fcbbd"], ["pressed", "6fb3a8"], ["disabled", "f0ead8"], ["focus", ""]]:
		var s: StyleBox = StyleBoxEmpty.new() if par[1] == "" else caixa(Color(par[1]), 2)
		t.set_stylebox(par[0], "Button", s)
	for n in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(n, "Button", TINTA)
	t.set_color("font_disabled_color", "Button", Color("a79fa3"))
	t.set_stylebox("normal", "TextEdit", caixa(Color("ffffff"), 2))
	t.set_stylebox("focus", "TextEdit", caixa(Color("ffffff"), 2))
	t.set_color("font_color", "TextEdit", Color("3a639f"))
	t.set_color("font_readonly_color", "TextEdit", TINTA)
	t.set_color("caret_color", "TextEdit", TINTA)
	t.set_color("font_placeholder_color", "TextEdit", Color("98a3b3"))
	for estado in ["normal", "focus"]:
		var l := caixa(Color("ffffff"), 2)
		l.set_content_margin_all(3)
		l.content_margin_left = 6
		t.set_stylebox(estado, "LineEdit", l)
	t.set_color("font_color", "LineEdit", Color("3a639f"))
	t.set_color("caret_color", "LineEdit", TINTA)
	t.set_color("font_placeholder_color", "LineEdit", Color("98a3b3"))
	return t

static func caixa(cor: Color, borda: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.border_color = TINTA
	s.set_border_width_all(borda)
	s.set_content_margin_all(5)
	s.anti_aliasing = false
	return s

func montar(titulo: String, lugar: Rect2) -> void:
	position = lugar.position
	size = lugar.size
	rotulo(titulo, Vector2(12, 8)).add_theme_color_override("font_color", Color("9c4f3f"))
	r_hora = rotulo("", Vector2(size.x - 134, 11))
	justo(botao("X", Rect2(size.x - 32, 8, 22, 22), fechar)) # sem isto, a margem os estica e eles cobrem o que vem embaixo
	justo(botao("?", Rect2(size.x - 58, 8, 22, 22), pediu_ajuda.emit))

func fechar() -> void:
	fechado.emit()
	queue_free()

func rotulo(texto: String, onde: Vector2, largura := 0.0) -> Label:
	var l := Label.new()
	l.position = onde
	if largura > 0: # antes do texto, senão o rótulo já nasce largo demais
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size = Vector2(largura, 0)
	_pai().add_child(l)
	l.text = texto
	return l

func botao(texto: String, area: Rect2, acao: Callable, pai: Node = null) -> Button:
	var b := Button.new()
	b.clip_text = true # antes do texto, para o botão não crescer
	b.text = texto
	b.position = area.position
	b.custom_minimum_size = area.size
	b.size = area.size
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(acao)
	(pai if pai else _pai()).add_child(b)
	return b

func editor(area: Rect2, texto: String, vazio := "") -> TextEdit:
	var e := TextEdit.new()
	e.position = area.position
	e.size = area.size
	e.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	e.text = texto
	e.placeholder_text = vazio
	_pai().add_child(e)
	return e

func esvaziar(n: Node) -> void: # quem pediu pode ser um botão daqui de dentro, que ainda está avisando do clique
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

func _pai() -> Node:
	return corpo if corpo else self

static func pintar(b: Button, cor: Color) -> void:
	var s := caixa(cor, 2)
	if b.has_meta("justo"):
		s.set_content_margin_all(2)
	b.add_theme_stylebox_override("normal", s)

static func justo(b: Button) -> void: # menos margem, para caber em pouco espaço
	b.set_meta("justo", true)
	for par: Array in [["hover", "8fcbbd"], ["pressed", "6fb3a8"]]:
		var s := caixa(Color(par[1]), 2)
		s.set_content_margin_all(2)
		b.add_theme_stylebox_override(par[0], s)
	pintar(b, Color("dfe6ea"))
	b.size = b.custom_minimum_size

func icone(nome: String, onde: Vector2, pai: Node = null) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://arte/icones/%s.png" % nome)
	t.position = onde
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(pai if pai else _pai()).add_child(t)
	return t

func rosto(caminho: String, lado: float, onde: Vector2, pai: Node = null, cara := "neutro") -> Panel: # emoldurado
	var m := Panel.new()
	m.position = onde
	m.size = Vector2(lado + 4, lado + 4)
	m.custom_minimum_size = m.size
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_stylebox_override("panel", caixa(Color("8fcbbd"), 2))
	m.add_child(Retrato.novo(caminho, lado, cara, Vector2(2, 2)))
	(pai if pai else _pai()).add_child(m)
	return m

func coluna(area: Rect2, pai: Node = null) -> VBoxContainer: # lista que rola quando não cabe
	var r := ScrollContainer.new()
	r.position = area.position
	r.size = area.size
	r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	(pai if pai else _pai()).add_child(r)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 3)
	r.add_child(v)
	return v

func linha(texto: String, lista: Node, cor := TINTA) -> Label: # um texto dentro de uma lista, quebrando se preciso
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_color_override("font_color", cor)
	lista.add_child(l)
	l.text = texto
	return l
