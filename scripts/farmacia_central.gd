class_name FarmaciaCentral
extends Node3D
# Por dentro da farmácia do outro lado da rua, que tem de tudo. O balcão fica no fundo.

const CAMADA := 8 # luz própria, que não sai para a rua
const X0 := -4.9
const X1 := 3.9
const PORTA := -0.5 # x do meio da porta
const MEIA_PORTA := 0.75
const FRENTE := -23.5
const FUNDO := -29.6
const ALTO := 2.95
const BALCAO := Rect2(-3.4, -28.1, 5.8, 0.6)
const ATENDE := -27.0 # z de quem está sendo atendido

var sala: Sala
var _farmaceutico: Pessoa
var _folhas := []
var _abertura := 0.0

func _ready() -> void:
	var meio := Vector3((X0 + X1) / 2.0, 0, (FRENTE + FUNDO) / 2.0)
	var tam := Vector2(X1 - X0, FRENTE - FUNDO)
	sala.quadro("piso", tam, meio + Vector3(0, 0.004, 0), Vector3(-90, 0, 0), tam / 0.8, self)
	_cor(sala.quadro("", tam, meio + Vector3(0, ALTO, 0), Vector3(90, 0, 0), Vector2.ONE, self), "f7f7f2")
	for p: Array in [[Vector2(tam.x, ALTO), Vector3(meio.x, ALTO / 2.0, FUNDO), 0.0], [Vector2(tam.y, ALTO), Vector3(X0, ALTO / 2.0, meio.z), 90.0], [Vector2(tam.y, ALTO), Vector3(X1, ALTO / 2.0, meio.z), -90.0]]:
		_cor(sala.quadro("", p[0], p[1], Vector3(0, p[2], 0), Vector2.ONE, self), "e6efe6")
	# atrás do balcão, os remédios; dos lados e no meio, o resto da loja
	var estantes := [Prateleira.nova(sala, self, Vector3(6.6, 2.0, 0.35), Vector2i(12, 5), Vector3(PORTA, 0, FUNDO + 0.2), 0, "93c866")]
	for lado: Array in [[X0 + 0.2, 90.0], [X1 - 0.2, -90.0]]:
		estantes.append(Prateleira.nova(sala, self, Vector3(3.2, 1.9, 0.34), Vector2i(6, 5), Vector3(lado[0], 0, -25.6), lado[1]))
	for x: float in [-3.0, 2.0]:
		for d: float in [-1.0, 1.0]:
			estantes.append(Prateleira.nova(sala, self, Vector3(2.0, 1.25, 0.3), Vector2i(4, 3), Vector3(x + 0.16 * d, 0, -25.4), 90.0 * d))
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 7
	for e: Prateleira in estantes:
		e.encher(range(e.colunas * e.andares).map(func(_i: int) -> float: return sorte.randf_range(0.5, 1.0)))
	var placa := sala.quadro("rua/letreiro_remedios", Vector2(2.6, 0.42), Vector3(PORTA, 2.35, FUNDO + 0.03), Vector3.ZERO, Vector2.ONE, self)
	(placa.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# balcão, caixa e computador
	var b := BALCAO
	var frente := sala.caixa(Vector3(b.size.x, 1.0, b.size.y), Vector3(b.get_center().x, 0.5, b.get_center().y), "3f7a4c", self)
	sala.caixa(Vector3(b.size.x + 0.1, 0.05, b.size.y + 0.1), Vector3(b.get_center().x, 1.02, b.get_center().y), "f7f7f2", self)
	sala.quadro("rua/cruz", Vector2(0.6, 0.6), Vector3(PORTA, 0.52, b.end.y + 0.01), Vector3.ZERO, Vector2.ONE, self)
	sala.caixa(Vector3(0.42, 0.3, 0.04), Vector3(-2.1, 1.3, b.get_center().y - 0.1), "3d3a55", self)
	sala.caixa(Vector3(0.08, 0.12, 0.08), Vector3(-2.1, 1.1, b.get_center().y - 0.1), "6a7590", self)
	sala.caixa(Vector3(0.3, 0.16, 0.26), Vector3(1.3, 1.12, b.get_center().y), "6a7590", self)
	for k in 3:
		sala.caixa(Vector3(0.14, 0.1, 0.1), Vector3(0.45 + k * 0.17, 1.1, b.get_center().y + 0.12), ["d1495b", "4f86c6", "f2c14e"][k], self)
	for x: float in [-2.8, 1.8]:
		_cor(sala.quadro("", Vector2(1.6, 0.35), Vector3(x, ALTO - 0.01, -26.0), Vector3(90, 0, 0), Vector2.ONE, self), "ffffff", true)
		var l := OmniLight3D.new()
		l.position = Vector3(x, 2.4, -26.0)
		l.omni_range = 7.0
		l.omni_attenuation = 0.6
		l.light_energy = 0.42
		l.light_cull_mask = CAMADA
		add_child(l)
	_farmaceutico = Pessoa.new({"id": "farmaceutico", "aparencia": {"calca": "39405a", "pele": "8a5a42", "sapato": "2b2838"}})
	add_child(_farmaceutico)
	_farmaceutico.position = Vector3(PORTA, 0, b.position.y - 0.45)
	sala.util("Farmácia Central", Vector3(b.size.x, 1.95, b.size.y + 0.5), Vector3(b.get_center().x, 0.97, b.get_center().y - 0.2), [frente], Vector3.ZERO, self, 3.2)
	for i in 2:
		var f := sala.quadro("rua/vidro", Vector2(MEIA_PORTA, 2.65), Vector3(PORTA, 1.33, FRENTE - 0.05), Vector3.ZERO, Vector2.ONE, self)
		Unidade.vidro(f)
		_folhas.append(f)
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		m.layers = CAMADA
	for e: Prateleira in estantes:
		e.camada(CAMADA)

func _cor(q: MeshInstance3D, cor: String, acesa := false) -> void:
	var m := q.material_override as StandardMaterial3D
	m.albedo_color = Color(cor)
	if acesa:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func obstaculos() -> Array[Rect2]:
	return [BALCAO, Rect2(X0, -27.2, 0.4, 3.2), Rect2(X1 - 0.4, -27.2, 0.4, 3.2), Rect2(-3.32, -26.4, 0.64, 2.0), Rect2(1.68, -26.4, 0.64, 2.0)]

static func dentro(p: Vector3) -> bool:
	return p.z < FRENTE

static func livre(p: Vector3, folga: float) -> bool: # os móveis entram nos obstáculos da rua
	if p.z > FRENTE - folga - 0.1:
		return absf(p.x - PORTA) < MEIA_PORTA - folga
	return p.x > X0 + folga and p.x < X1 - folga and p.z > BALCAO.end.y

func passar(delta: float, gente: Array) -> void: # gente: posições de quem pode querer a porta aberta
	_farmaceutico.passar(delta)
	_farmaceutico.mostrar(sala.cam)
	var abre := gente.any(func(p: Vector3) -> bool: return absf(p.z - FRENTE) < 1.5 and absf(p.x - PORTA) < 1.4)
	_abertura = move_toward(_abertura, 1.0 if abre else 0.0, delta * 3.0)
	for i in 2:
		_folhas[i].position.x = PORTA + MEIA_PORTA * (0.5 + 0.9 * _abertura) * (1 if i else -1)
