class_name Unidade
extends Node2D
# A UBS vista de cima. O mapa vem de dados/unidade.json, gerado por ferramentas/unidade.py.
# Quem está marcado espera nas cadeiras. As portas ainda sem uso respondem com um aviso.

const VEL := 70.0
const TELA := Vector2(320, 180)
const PORTA := Vector2(42, 76)
const ENTRADA := Vector2(320, 318)
const CADEIRAS := [Vector2(422, 156), Vector2(510, 156), Vector2(466, 204), Vector2(554, 204), Vector2(422, 252), Vector2(510, 252)]
const NOITE := Color(0.5, 0.53, 0.72)
const AVISOS := {
	"Consultório 2": "Trancado. Ainda não há ninguém atendendo aqui.",
	"Enfermagem": "A sala de enfermagem ainda está em montagem.",
	"Vacinas": "A sala de vacinas ainda está em montagem.",
	"Farmácia": "O guichê da farmácia ainda não abriu.",
	"Banheiro": "Ocupado.",
}
var agenda: Agenda
var mapa: Dictionary
var _esperando := {} # id: figura sentada
var pos := PORTA # ponto dos pés
var perto := ""
var _solidos: Array
var _medico: Sprite2D
var _moveis: Node2D
var _rotulos: Node2D
var _tempo := 0.0
var _linha := 0
var _espelho := false

func _ready() -> void:
	mapa = JSON.parse_string(FileAccess.get_file_as_string("res://dados/unidade.json"))
	_solidos = mapa.solidos.duplicate()
	for m: Dictionary in mapa.moveis:
		if m.solido:
			_solidos.append(m.solido)
	scale = Vector2(2, 2)
	_figura("fundo", Vector2.ZERO)
	var movel := Node2D.new()
	movel.y_sort_enabled = true
	add_child(movel)
	_moveis = movel
	for m: Dictionary in mapa.moveis:
		var s := _figura(m.nome, Vector2(m.x, m.base), movel)
		s.offset.y = m.y - m.base
	_medico = Sprite2D.new()
	_medico.texture = load("res://arte/ubs/medico.png")
	_medico.hframes = 4
	_medico.vframes = 3
	_medico.offset = Vector2(0, -19)
	movel.add_child(_medico)
	_rotulos = Node2D.new()
	add_child(_rotulos)
	for p: Dictionary in mapa.placas:
		var l := Label.new()
		l.theme = Painel.criar_tema()
		l.text = p.texto
		l.scale = Vector2(0.5, 0.5)
		l.size = Vector2(120, 20)
		l.position = Vector2(p.x - 30, p.y - 5)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", Painel.PAPEL)
		_rotulos.add_child(l)
	modulate = Color.WHITE if agenda.aberta else NOITE
	atualizar()
	_enquadrar()

func _figura(nome: String, onde: Vector2, pai: Node = self) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://arte/ubs/%s.png" % nome)
	s.centered = false
	s.position = onde
	pai.add_child(s)
	return s

func chegar(pela_rua := false) -> void:
	pos = ENTRADA if pela_rua else PORTA
	_linha = 1 if pela_rua else 0
	_enquadrar()

func atualizar() -> void: # põe nas cadeiras quem já chegou e acende as luzes
	var ids := agenda.esperando().map(func(v: Dictionary) -> String: return v.id)
	for id: String in _esperando.keys():
		if id not in ids:
			_esperando[id].free()
			_esperando.erase(id)
	for id: String in ids:
		if not _esperando.has(id):
			var livres := CADEIRAS.filter(func(c: Vector2) -> bool: return _esperando.values().all(func(s: Sprite2D) -> bool: return s.position != c + Vector2(0, 34)))
			var s := _figura("espera_" + id, livres[0] + Vector2(0, 34), _moveis)
			s.offset.y = -38
			_esperando[id] = s
	if is_inside_tree():
		create_tween().tween_property(self, "modulate", Color.WHITE if agenda.aberta else NOITE, 0.6)

func _lugares() -> Array:
	var saida: Array = mapa.lugares.duplicate()
	for id: String in _esperando:
		saida.append({"nome": "@" + id, "x": _esperando[id].position.x + 12, "y": _esperando[id].position.y + 12})
	return saida

func mover(direcao: Vector2, delta: float) -> void:
	_tempo += delta
	if agenda.esperando().size() != _esperando.size():
		atualizar()
	var antes := pos
	for passo: Vector2 in [Vector2(direcao.x, 0), Vector2(0, direcao.y)]:
		var novo := pos + passo * VEL * delta
		if livre(novo):
			pos = novo
	if direcao != Vector2.ZERO:
		if absf(direcao.x) > absf(direcao.y):
			_linha = 2
			_espelho = direcao.x < 0
		else:
			_linha = 0 if direcao.y > 0 else 1
	var quadro := int(_tempo * 7.0) % 4 if pos.distance_to(antes) > 0.01 else 0
	_medico.frame = _linha * 4 + quadro
	_medico.flip_h = _linha == 2 and _espelho
	perto = ""
	var menor := 30.0
	for l: Dictionary in _lugares():
		var d := pos.distance_to(Vector2(l.x, l.y))
		if d < menor:
			menor = d
			perto = l.nome
	_enquadrar()

func livre(p: Vector2) -> bool:
	for r: Array in _solidos:
		if Rect2(r[0], r[1], r[2], r[3]).grow_individual(7, 0, 7, 2).has_point(p):
			return false
	return true

func lugar_em(tela: Vector2) -> String: # o que está sob o clique, em pontos da janela de 640x360
	var p := (tela - position) / 2.0
	for l: Dictionary in _lugares():
		if Rect2(l.x - 24, l.y - 56, 48, 64).has_point(p):
			return l.nome
	return ""

func _enquadrar() -> void:
	_medico.position = pos.round()
	var limite := Vector2(mapa.largura, mapa.altura) - TELA
	position = -(pos - TELA / 2.0 - Vector2(0, 16)).clamp(Vector2.ZERO, limite).round() * 2.0
