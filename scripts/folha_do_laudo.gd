class_name FolhaDoLaudo
extends Panel
# A folha do laboratório, com tudo no mesmo tom: o que está alterado, quem acha é você. Clicar numa linha passa a caneta em volta do valor.
signal marcou(marcas: Array)
signal clicou(linha: int) # só na correção

const CANETA := Color("3a639f")
const CORRECAO := Color("c0463c")
const APAGADO := Color("5a6478")
const NOMES := {"Laboratório": "Laboratório Municipal", "Imagem": "Centro de Imagem", "Métodos gráficos": "Métodos Gráficos"}

var folha: Dictionary # a de Laudo.folha
var marcas: Array = []
var pode_marcar := true
var corrigida := false
var carimbada := ""
var lista: VBoxContainer
var _caneta := AudioStreamPlayer.new()
var _linhas: Array[Linha] = []

class Linha extends Control: # uma linha da folha, com o risco da caneta por cima
	var valor: Label
	var frase := false
	var marcada := false
	var tinta := 1.0 # quanto do risco já saiu
	var livre := true
	var semente := 0
	var cor := CANETA
	signal clicou

	func _ready() -> void:
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if livre else Control.CURSOR_ARROW

	func _gui_input(e: InputEvent) -> void:
		if livre and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			clicou.emit()

	func _draw() -> void:
		if livre and get_global_rect().has_point(get_global_mouse_position()):
			draw_rect(Rect2(Vector2.ZERO, size), Color("eef3f7"))
		if not marcada:
			return
		var g := RandomNumberGenerator.new()
		g.seed = semente
		if frase: # sublinha cada linha do texto
			var n := valor.get_line_count()
			for i in n:
				var y := valor.position.y + (i + 1) * (valor.size.y / n) - 1.0
				var ate := valor.size.x * (0.72 if i == n - 1 and n > 1 else 0.96)
				if n == 1:
					ate = minf(valor.get_theme_font("font").get_string_size(valor.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, valor.size.x)
				var parte := clampf(tinta * n - i, 0.0, 1.0)
				var antes := Vector2(valor.position.x, y)
				for k in 12:
					if (k + 1) / 12.0 > parte:
						break
					var depois := Vector2(valor.position.x + ate * (k + 1) / 12.0, y + g.randf_range(-0.9, 0.9))
					draw_line(antes, depois, cor, 2.0)
					antes = depois
			return
		var largo := minf(valor.get_theme_font("font").get_string_size(valor.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, valor.size.x)
		var meio := Vector2(valor.position.x + largo / 2.0, valor.position.y + valor.size.y / 2.0)
		var raio := Vector2(largo / 2.0 + 7.0, valor.size.y / 2.0 + (0.5 if valor.get_line_count() < 2 else 4.0))
		var pontos := PackedVector2Array()
		var voltas := 26
		for k in int(voltas * tinta) + 1: # começa em cima à esquerda e passa um pouco do ponto, como se faz à mão
			var a := -2.3 + TAU * 1.08 * k / voltas
			pontos.append(meio + Vector2(cos(a) * (raio.x + g.randf_range(-0.8, 0.8) + 1.6 * k / voltas), sin(a) * (raio.y + g.randf_range(-0.4, 0.4) + 1.2 * k / voltas)))
		if pontos.size() > 1:
			draw_polyline(pontos, cor, 2.0)

func montar(area: Rect2, f: Dictionary, sobre: Dictionary, m: Array, livre: bool) -> void: # sobre: {nome, idade, exame, pedido, chega}
	folha = f
	marcas = m.map(func(i: float) -> int: return int(i))
	pode_marcar = livre
	position = area.position
	size = area.size
	add_theme_stylebox_override("panel", Painel.caixa(Color("fffefa"), 2))
	add_child(_caneta)
	_caneta.stream = load("res://arte/sons/caneta.wav")
	var t := TextureRect.new()
	t.texture = load("res://arte/laudos/timbre.png")
	t.position = Vector2(10, 7)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	var largura := size.x
	_texto(NOMES[f.setor], Vector2(52, 4), largura - 150, Computador.TITULO)
	_texto("%s, %d anos" % [sobre.nome, sobre.idade], Vector2(52, 19), largura - 150)
	for i in 2:
		_texto(["Pedido %s", "Pronto %s"][i] % Agenda.curta(sobre.pedido if i == 0 else sobre.chega).left(5), Vector2(largura - 104, 4 + 15 * i), 94, APAGADO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_texto(sobre.exame, Vector2(12, 41), largura - 24, Painel.TINTA)
	if f.jejum > 0:
		_texto("Jejum informado: %d horas" % f.jejum, Vector2(largura - 184, 41), 172, APAGADO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_corpo(62)

func _corpo(y: float) -> void:
	var largura := size.x
	var f := folha
	var rolagem := ScrollContainer.new()
	rolagem.position = Vector2(8, y)
	rolagem.size = Vector2(largura - 16, size.y - y - 8)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rolagem)
	lista = VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 1)
	rolagem.add_child(lista)
	var util := largura - 28.0
	for i in f.linhas.size():
		_linha(i, util)
	if f.obs != "":
		var o := Painel.TINTA
		var r := _texto("Observação: " + f.obs, Vector2.ZERO, util, o, lista)
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func corrigir(area: Rect2, x: Dictionary) -> void: # só as linhas, com o que você circulou e, em vermelho, o que passou. x: {linhas, marcas, obs}
	corrigida = true
	folha = x
	marcas = x.marcas.map(func(i: float) -> int: return int(i))
	position = area.position
	size = area.size
	add_theme_stylebox_override("panel", Painel.caixa(Color("fffefa"), 2))
	_corpo(6)

func _linha(i: int, util: float) -> void:
	var d: Dictionary = folha.linhas[i]
	var l := Linha.new()
	l.livre = pode_marcar
	l.semente = hash(d.nome + d.valor)
	l.marcada = i in marcas or (corrigida and d.fora)
	l.cor = CORRECAO if corrigida and i not in marcas else CANETA
	l.frase = d.nome == ""
	lista.add_child(l)
	var alto := 15.0
	if l.frase:
		l.valor = _texto(d.valor, Vector2(4, 1), util - 8, Painel.TINTA, l)
		alto = _altura(l.valor)
	else:
		var a := _texto(d.nome, Vector2(4, 1), util * 0.375 - 4, Painel.TINTA, l)
		l.valor = _texto(d.valor, Vector2(util * 0.375 + 2, 1), util * 0.275 - 2, Painel.TINTA, l)
		var c := _texto(d.ref, Vector2(util * 0.65 + 1, 1), util * 0.35 - 1, APAGADO, l)
		alto = [_altura(a), _altura(l.valor), _altura(c)].max()
	l.valor.size.y = _altura(l.valor)
	l.custom_minimum_size = Vector2(util, alto + 3)
	l.clicou.connect(_marcar.bind(i, l) if not corrigida else clicou.emit.bind(i))
	_linhas.append(l)

func _altura(r: Label) -> float:
	return r.get_line_count() * 14.0 + 1.0

func _texto(t: String, onde: Vector2, largura: float, cor := Painel.TINTA, pai: Node = self) -> Label:
	var l := Label.new()
	l.position = onde
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(largura, 0)
	l.custom_minimum_size = Vector2(largura, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_color", cor)
	l.add_theme_constant_override("line_spacing", -2)
	pai.add_child(l)
	l.text = t
	return l

func _marcar(i: int, l: Linha) -> void: # clicar de novo tira
	if i in marcas:
		marcas.erase(i)
		l.marcada = false
	else:
		marcas.append(i)
		marcas.sort()
		l.marcada = true
		l.tinta = 0.0
		_caneta.play(0.33)
		var t := create_tween()
		t.tween_method(func(v: float) -> void:
			l.tinta = v
			l.queue_redraw(), 0.0, 1.0, 0.28)
		t.tween_callback(_caneta.stop)
	l.queue_redraw()
	marcou.emit(marcas)

func _draw() -> void:
	if corrigida:
		return
	draw_rect(Rect2(8, 38, size.x - 16, 1), Computador.TITULO)
	draw_rect(Rect2(8, 58, size.x - 16, 1), Color("b9c2cc"))

func carimbar(texto: String, som: AudioStreamPlayer) -> void: # visto, com a data
	carimbada = texto
	som.stream = load("res://arte/sons/carimbo.wav")
	som.play()
	var c := TextureRect.new()
	c.texture = load("res://arte/receita/carimbo.png")
	c.position = Vector2(size.x - 96, size.y - 92)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
