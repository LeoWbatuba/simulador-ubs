class_name PainelExame
extends Painel
# O que as telas de exame têm em comum: o corpo em camadas à esquerda, a pessoa ao vivo e os botões à direita, o som montado na hora e o traço dele embaixo.
# Quem herda diz qual é o motor (Coracao, Pulmao ou Barriga), as páginas e o que cada clique no corpo faz.

signal posicionar(qual: String) # quem está na maca muda de posição
signal esforcar(qual: String)

const LADO := 236.0
const LUGAR_DO_CORPO := Vector2(14, 36)
const ADIANTE := 0.13 # segundos de som sempre prontos
const MAO_ENCOSTADA := preload("res://arte/torax/mao_encostada.png")
const DEDO_QUE_BATE := preload("res://arte/torax/dedo_que_bate.png")
const PASSO := 110 # amostras em cada ponto do traço

var treino: Dictionary = {} # fora de consulta: {nome, procure, porque, e o que há para achar}
var na_cadeira := "" # por que hoje não dá para ir à maca
var vista: Texture2D # o consultório, visto de onde você está
var motor: RefCounted # monta o som: amostras(n), agora
var ponto := Vector2(-99, -99)
var descricao := {}
var mudo := DisplayServer.get_name() == "headless"
var _som: AudioStreamPlayer
var _saida: AudioStreamGeneratorPlayback
var _total := 0
var _traco := PackedFloat32Array() # um ponto a cada PASSO amostras
var _pico := 0.0
var _no_pico := 0
var _moldura: Panel
var _corpo: Control
var _b := {}
var _fixos: Array = [] # botões que ficam em todas as páginas
var _direita: Control
var _r_aviso: Label
var _tela_do_traco: Control
var _bateu := 9.0 # segundos desde o último golpe
var _bateu_em := Vector2(-99, -99)
var _faltam := 0 # golpes que ainda vão sair, no ritmo
var _pagina := ""
var cara := "neutro" # do rosto de perto: neutro, incomodo, dor ou ar_preso
var _cara_dura := 0.0
var _tempo := 0.0
var _face := AtlasTexture.new()

func comecar(titulo: String, com_som := true) -> void: # antes de desenhar o corpo
	gasta_tempo = treino.is_empty()
	montar(titulo, Rect2(8, 8, 624, 344))
	_moldura = Panel.new()
	_moldura.position = LUGAR_DO_CORPO - Vector2(2, 2)
	_moldura.size = Vector2(LADO + 4, LADO + 4)
	_moldura.clip_contents = true
	_moldura.add_theme_stylebox_override("panel", caixa(Color("8fcbbd"), 2))
	_moldura.gui_input.connect(_no_corpo)
	add_child(_moldura)
	_corpo = Control.new()
	_corpo.position = Vector2(2, 2)
	_corpo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_moldura.add_child(_corpo)
	if com_som:
		_tela_do_traco = Control.new()
		_tela_do_traco.position = Vector2(12, 282)
		_tela_do_traco.size = Vector2(436, 52)
		_tela_do_traco.draw.connect(_desenhar_traco)
		add_child(_tela_do_traco)
	_direita = Control.new()
	add_child(_direita)

func ligar_som() -> void:
	_som = AudioStreamPlayer.new()
	var g := AudioStreamGenerator.new()
	g.mix_rate = Coracao.T
	g.buffer_length = 0.3
	_som.stream = g
	add_child(_som)
	if not mudo:
		_som.play()
		_saida = _som.get_stream_playback()
		_total = _saida.get_frames_available()

func _camada(nome: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://arte/torax/%s.png" % nome)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_corpo.add_child(t)
	return t

func _tela_por_cima(desenhar: Callable) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(desenhar)
	_corpo.add_child(c)
	return c

static func tipo_de_corpo(caso: Dictionary) -> String:
	if caso.get("altura", 1.0) < 0.95:
		return "crianca"
	return "homem" if caso.get("genero", "") == "masculino" else "gestante" if caso.get("gestante", false) else "mulher"

func cor_da_pele() -> Color:
	return Color(ficha.caso.get("aparencia", {}).get("pele", "c08a62"))

# ---------- a metade direita
func paginas() -> Dictionary: # nome: quem monta
	return {}

func _abrir_pagina(qual: String) -> void:
	_pagina = qual
	for n in _direita.get_children():
		n.queue_free()
	for k: String in _b.keys():
		if k not in _fixos:
			_b.erase(k)
	corpo = _direita
	paginas()[qual].call()
	corpo = null
	for k: String in _b:
		justo(_b[k])
	_acender()

func _janela_ao_vivo(texto_do_treino: String) -> void: # a pessoa examinada, na maca ou na cadeira
	var janela := Panel.new()
	janela.position = Vector2(260, 34)
	janela.size = Vector2(204, 116)
	janela.clip_contents = true
	janela.add_theme_stylebox_override("panel", caixa(Color("3d3a55"), 2))
	_direita.add_child(janela)
	if vista:
		var t := TextureRect.new()
		t.texture = vista
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		t.position = Vector2(2, 2)
		t.size = Vector2(200, 112)
		janela.add_child(t)
	elif treino:
		var l := rotulo(texto_do_treino, Vector2(10, 8), 184)
		l.reparent(janela, false)
		l.add_theme_color_override("font_color", PAPEL)

func _janela_do_rosto() -> void: # é nele que a dor aparece
	if _face.atlas == null:
		_face.atlas = load("res://arte/maca/%s_rosto.png" % Ficha.desenho_de(ficha.caso))
	var j := Panel.new()
	j.position = Vector2(470, 34)
	j.size = Vector2(142, 116)
	j.clip_contents = true
	j.add_theme_stylebox_override("panel", caixa(Color("6a7590"), 2))
	_direita.add_child(j)
	var t := TextureRect.new()
	t.texture = _face
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = Vector2(-1, 2)
	t.size = Vector2(144, 116)
	j.add_child(t)

func _mexer_o_rosto(delta: float, preso := false) -> void: # a cada quadro; preso, a cara não passa sozinha
	_tempo += delta
	_cara_dura = maxf(_cara_dura - delta, 0.0)
	if _cara_dura <= 0.0 and not preso:
		cara = "neutro"
	var coluna: int = {"neutro": 1 if fmod(_tempo, 3.8) > 3.65 else 0, "incomodo": 2, "dor": 3, "ar_preso": 4}[cara]
	_face.region = Rect2(72 * coluna, 0, 72, 58)

func _escolha(campo: String, valor: String, texto: String, area: Rect2) -> void:
	_b["%s=%s" % [campo, valor]] = botao(texto, area, _escolher.bind(campo, valor))

func _fila(titulo: String, y: float, opcoes: Array) -> void: # opções: [texto, nome do botão, o que faz]
	rotulo(titulo, Vector2(260, y + 3))
	var x := 322.0
	for o: Array in opcoes:
		var largo: float = 18.0 + 6.6 * o[0].length()
		_b[o[1]] = botao(o[0], Rect2(x, y, largo, 24), o[2])
		x += largo + 3.0

func _escolher(_campo: String, _valor: String) -> void:
	pass

func _botoes_do_treino() -> void:
	_b.outro = botao("Outro som", Rect2(458, 282, 154, 24), func() -> void: treino.pediu_outro.call())
	_b.resposta = botao("Mostrar a resposta" if not treino.get("mostra", true) else "O que é", Rect2(458, 310, 154, 24), func() -> void: avisar("%s. %s" % [treino.nome, treino.porque]))

func avisar(texto: String) -> void:
	if is_instance_valid(_r_aviso):
		_r_aviso.text = texto

func _ligados() -> Array: # quais botões estão acesos
	return []

func _acender() -> void:
	var ligados := _ligados()
	for c: String in descricao:
		if descricao[c] is String:
			ligados.append("%s=%s" % [c, descricao[c]])
	for k: String in _b:
		pintar(_b[k], Color("f5c97a") if k in ligados else Color("dfe6ea"))

# ---------- o que você faz
func por(_onde: Vector2) -> void: # a mão ou o estetoscópio, em pontos do desenho do corpo
	pass

func arrastar(onde: Vector2) -> void: # com o botão apertado
	por(onde)

func soltar() -> void: # soltou o botão ou a tecla
	pass

func _no_corpo(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			por(ev.position - Vector2(2, 2))
		else:
			soltar()
		_moldura.accept_event()
	elif ev is InputEventMouseMotion and ev.button_mask & MOUSE_BUTTON_MASK_LEFT:
		arrastar(ev.position - Vector2(2, 2))
		_moldura.accept_event()

func teclas() -> Array: # os lugares das teclas de 1 em diante
	return []

func _unhandled_key_input(ev: InputEvent) -> void:
	var lugares := teclas()
	if ev is InputEventKey and not ev.echo and ev.physical_keycode >= KEY_1 and ev.physical_keycode < KEY_1 + lugares.size():
		if ev.pressed:
			por(lugares[ev.physical_keycode - KEY_1])
		else:
			soltar()
		get_viewport().set_input_as_handled()

# ---------- a percussão: dois golpes onde clicou; arrastando, um golpe de cada vez, no ritmo, onde a mão estiver
func bater_aqui() -> void:
	_golpear(false)
	_faltam = 1

func descer_batendo(onde: Vector2) -> void:
	if onde.distance_to(_bateu_em) >= 2.0: # a mão parada não bate de novo
		_faltam = maxi(_faltam, 1)
	ponto = onde

func seguir_batendo(delta: float) -> void: # a cada quadro
	_bateu += delta
	if _faltam > 0 and motor.batida.na_vez(motor.agora):
		_golpear(true)

func _golpear(no_ritmo: bool) -> void:
	_faltam -= 1
	if _bater(no_ritmo):
		_bateu = 0.0
		_bateu_em = ponto

func _bater(_no_ritmo: bool) -> bool: # um golpe em `ponto`; falso se ali não dá
	return false

func desenhar_batida(c: Control, onde: Vector2) -> void: # a mão de baixo encosta o dedo do meio, e o da outra cai nele
	c.draw_texture(MAO_ENCOSTADA, (onde - Vector2(12, 18)).round())
	var golpe := _bateu if _bateu < Batida.RITMO else 9.0
	var longe := 13.0 if golpe > 0.16 else 0.0 if golpe < 0.06 else 7.0
	c.draw_texture(DEDO_QUE_BATE, (onde + Vector2(-13 + longe * 0.6, 1 + longe)).round())
	if golpe < 0.08:
		c.draw_arc(onde, 9.0 + golpe * 60.0, PI, TAU, 14, Color(PAPEL, 0.8), 1.0)

# ---------- o som
func _tocar(delta: float) -> void:
	var n := int(delta * Coracao.T)
	if _saida:
		var livres := _saida.get_frames_available()
		n = clampi(int(ADIANTE * Coracao.T) - (_total - livres), 0, livres)
	n = mini(n, Coracao.T / 4)
	if n <= 0:
		return
	var x: PackedFloat32Array = motor.amostras(n)
	for i in n:
		x[i] = Coracao.macio(x[i])
	if _saida:
		var par := PackedVector2Array()
		par.resize(n)
		for i in n:
			par[i] = Vector2.ONE * x[i]
		_saida.push_buffer(par)
	for i in n:
		_pico = maxf(_pico, absf(x[i]))
		_no_pico += 1
		if _no_pico == PASSO:
			_traco.append(_pico)
			_pico = 0.0
			_no_pico = 0
	if _traco.size() > 700:
		_traco = _traco.slice(_traco.size() - 640)

func _ouvindo_agora() -> int: # a amostra que está saindo do alto-falante
	return motor.agora - (0 if _saida == null else _total - _saida.get_frames_available())

# ---------- desenho
static func desenhar_tubo(c: Control, de: Vector2) -> void:
	var ate := Vector2(LADO + 10, 214)
	var saida := de + Vector2(0, 10)
	var tubo := PackedVector2Array()
	var brilho := PackedVector2Array()
	for i in 25: # uma curva até a mão de quem examina
		tubo.append(saida.bezier_interpolate(saida + Vector2(4, 46), ate + Vector2(-60, 26), ate, i / 24.0))
		brilho.append(tubo[-1] + Vector2(-1, -1))
	c.draw_polyline(tubo, TINTA, 7.0)
	c.draw_polyline(tubo, Color("3a639f"), 5.0)
	c.draw_polyline(brilho, Color("6f9bd6"), 1.0)

func so_de_ouvido() -> bool:
	return ficha.dificuldade == "dificil" and treino.is_empty()

func _desenhar_traco() -> void: # o som que saiu; no difícil, só de ouvido
	var c := _tela_do_traco
	var area := Rect2(Vector2.ZERO, c.size)
	c.draw_rect(area, TINTA)
	c.draw_rect(area.grow(-2), Color("1f3a4d"))
	var meio := 25.0
	if so_de_ouvido():
		c.draw_string(get_theme_default_font(), Vector2(area.size.x / 2 - 44, meio + 6), "Só de ouvido", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8fcbbd"))
	else:
		c.draw_line(Vector2(4, meio), Vector2(area.size.x - 4, meio), Color("3a6a80"), 1)
		var guardado := 0 if _saida == null else (_total - _saida.get_frames_available()) / PASSO
		var linhas := PackedVector2Array()
		var x := area.size.x - 8
		var k := _traco.size() - guardado - 1
		while x > 6 and k >= 0:
			var alto := minf(pow(_traco[k], 0.7) * 26.0, 21.0) # as partes fracas também aparecem
			linhas.append(Vector2(x, meio - alto))
			linhas.append(Vector2(x, meio + alto + 1.0))
			x -= 1.0
			k -= 1
		if linhas:
			c.draw_multiline(linhas, Color("f2c14e"), 1.0)
	_por_cima_do_traco(c)

func _por_cima_do_traco(_c: Control) -> void:
	pass
