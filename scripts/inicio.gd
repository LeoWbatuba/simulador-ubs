class_name Inicio
extends Node2D
# A tela inicial. Cada modo tem o próprio jogo salvo, e as consultas são as mesmas em todos.

const MODOS := {"Simulador": ["user://pacientes", false], "Modo desenvolvedor": ["user://desenvolvedor", true]}

var sala: Sala
var tela: TextureRect
var tempo := 0.0

static func abrir_jogo(arvore: SceneTree, raiz: String, desenvolvedor: bool) -> void:
	var j: Node = load("res://cenas/jogo.tscn").instantiate()
	j.raiz_dos_dados = raiz
	j.desenvolvedor = desenvolvedor
	var antes := arvore.current_scene
	arvore.root.add_child(j)
	arvore.current_scene = j
	if antes:
		antes.queue_free()

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	sala = Sala.new()
	add_child(sala)
	var ids: Array = Ficha.ler("res://dados/pacientes.json").longos
	sala.sentar(Ficha.ler(Agenda.caminho(ids.pick_random())))
	tela = TextureRect.new()
	tela.texture = sala.get_texture()
	tela.stretch_mode = TextureRect.STRETCH_SCALE
	tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/pixel.gdshader")
	tela.material = m
	add_child(tela)
	var p := Painel.new()
	p.theme = Painel.criar_tema()
	p.position = Vector2(24, 24)
	p.size = Vector2(250, 312)
	add_child(p)
	var t := p.rotulo("UBS", Vector2(18, 4))
	t.add_theme_font_size_override("font_size", 64)
	t.add_theme_color_override("font_color", Color("2f7d57"))
	p.rotulo("Consultas de atenção primária", Vector2(20, 72)).add_theme_color_override("font_color", Color("5a6478"))
	var y := 104
	for modo: String in MODOS:
		var b := p.botao("", Rect2(16, y, 218, 62), entrar.bind(modo))
		p.icone("continuar" if modo == "Simulador" else "controles", Vector2(10, 22), b)
		p.corpo = b
		p.rotulo(modo, Vector2(36, 6)).add_theme_color_override("font_color", Color("5d4180"))
		var l := p.rotulo(_resumo(modo), Vector2(36, 22), 176)
		l.add_theme_constant_override("line_spacing", -3)
		p.corpo = null
		y += 70
	p.botao("Sair", Rect2(16, 264, 218, 32), func() -> void: get_tree().quit()).icon = load("res://arte/icones/sair.png")
	var j := Janela.new()
	j.mudou.connect(func(sobra: Vector2) -> void:
		position = sobra
		Janela.cenario(tela, sala))
	add_child(j)

func _resumo(modo: String) -> String:
	if MODOS[modo][1]:
		return "Escolher paciente e testar recursos."
	var d := Ficha.ler(MODOS[modo][0] + "/agenda.json")
	if d.is_empty():
		return "Começa no primeiro dia."
	var feitas: int = d.visitas.filter(func(v: Dictionary) -> bool: return v.feita).size()
	return "Continua em %s, com %d consulta%s." % [Agenda.curta(d.hoje).left(5), feitas, "" if feitas == 1 else "s"]

func entrar(modo: String) -> void:
	abrir_jogo(get_tree(), MODOS[modo][0], MODOS[modo][1])

func _process(delta: float) -> void: # a câmera passeia devagar, com a pessoa à direita do quadro
	tempo += delta
	sala.giro = Vector2(9.0 + sin(tempo * 0.25) * 3.0, -7.0 + sin(tempo * 0.17) * 1.5)
