class_name Passarela
extends Node
# Um corredor para ver alguém andar: a pessoa se levanta da cadeira, vai até o fim, vira e volta. Duas câmeras a acompanham, uma ao lado e outra na frente.
# As paredes, o piso e os móveis são feitos pelos ajudantes de sala.gd. Cada câmera tem a sua cópia do desenho, virada para ela.

signal chegou # sentou de novo

const FIM := 2.9
const CADEIRA := -3.0
const PORTA := 1.5 # o vão que estreita o corredor
const FUNDO := -1.0 # a parede atrás de quem anda
const SO_DO_LADO := 1 << 10
const SO_DA_FRENTE := 1 << 11
const LONGE := 20.0

var ao_lado := SubViewport.new()
var na_frente := SubViewport.new()
var pessoa: Pessoa
var devagar := false
var distante := false # as duas quadras: a pessoa já vem andando
var _copia: Sprite3D
var _cam_lado := Camera3D.new()
var _cam_frente := Camera3D.new()

func _init(sala: Sala, caso: Dictionary) -> void:
	ao_lado.own_world_3d = true
	for par: Array in [[ao_lado, _cam_lado, SO_DO_LADO], [na_frente, _cam_frente, SO_DA_FRENTE]]:
		add_child(par[0])
		par[0].render_target_update_mode = SubViewport.UPDATE_ALWAYS
		par[0].add_child(par[1])
		par[1].cull_mask = 1 | par[2]
	_estrutura(sala)
	pessoa = Pessoa.new(caso)
	pessoa.expressao = "neutro"
	pessoa.vaos = [Vector3(PORTA, 0, 0)]
	pessoa.chegou.connect(func() -> void: chegou.emit())
	pessoa.desenho.layers = SO_DO_LADO
	ao_lado.add_child(pessoa)
	_copia = pessoa.desenho.duplicate()
	_copia.layers = SO_DA_FRENTE
	ao_lado.add_child(_copia)
	sentar()

func _ready() -> void:
	na_frente.world_3d = ao_lado.find_world_3d()

func tamanho(lado: Vector2i, frente: Vector2i) -> void: # em pontos da tela; um ponto do desenho é um ponto da tela
	for par: Array in [[ao_lado, _cam_lado, lado], [na_frente, _cam_frente, frente]]:
		par[0].size = par[2]
	_cam_lado.fov = rad_to_deg(2.0 * atan(lado.y * Pessoa.ESCALA / 2.0 / LONGE))
	_cam_frente.fov = 44.0

func assento() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(CADEIRA, 0, 0))

func sentar() -> void:
	pessoa.sentar_ja(assento())

func andar() -> void: # levanta, vai, vira, volta e senta
	distante = false
	sentar()
	pessoa.paradas = 0
	pessoa.recomecar(-1000.0 if pessoa.jeito.get("longe") else 0.0) # quem só para longe não para aqui
	pessoa.ir(PackedVector3Array([Vector3(CADEIRA + 0.55, 0, 0), Vector3(FIM, 0, 0), Vector3(CADEIRA + 0.55, 0, 0)]), assento())

func duas_quadras() -> void: # o fim de uma caminhada longa
	distante = true
	pessoa.sentar_ja(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(CADEIRA - 0.4, 0, 0)))
	pessoa.sentada = 0.0
	pessoa.paradas = 0
	pessoa.recomecar(0.45 * float(pessoa.jeito.get("folego", 0.0)))
	pessoa.ir(PackedVector3Array([Vector3(FIM, 0, 0), Vector3(CADEIRA + 0.55, 0, 0)]), assento())

func andando() -> bool:
	return pessoa.fazendo != Pessoa.PARADA

func _process(delta: float) -> void:
	pessoa.passar(delta * (0.35 if devagar else 1.0))
	_enquadrar()

func _enquadrar() -> void:
	var x := pessoa.position.x
	var meia_tela := ao_lado.size.x * Pessoa.ESCALA / 2.0
	var limite := maxf(4.6 - meia_tela, 0.0)
	_cam_lado.position = Vector3(clampf(x, -limite, limite), 3.4, LONGE)
	_cam_lado.look_at(Vector3(_cam_lado.position.x, 1.02 * ao_lado.size.y / 380.0, 0))
	var d := na_frente.size.y * Pessoa.ESCALA / 2.0 / tan(deg_to_rad(_cam_frente.fov / 2.0))
	_cam_frente.position = Vector3(x + d, 1.25, 0.0)
	_cam_frente.look_at(Vector3(x, 1.0 * na_frente.size.y / 380.0, 0))
	pessoa.mostrar(_cam_frente)
	var s := pessoa.desenho
	_copia.frame = s.frame
	_copia.flip_h = s.flip_h
	_copia.global_transform = s.global_transform
	pessoa.mostrar(_cam_lado)

func _estrutura(sala: Sala) -> void:
	sala.quadro("piso", Vector2(16, 5.6), Vector3(1, 0, 1.8), Vector3(-90, 0, 0), Vector2(20, 7), ao_lado)
	sala.quadro("hall/faixa", Vector2(16, 0.8), Vector3(1, 0.004, 0), Vector3(-90, 0, 0), Vector2(20, 1), ao_lado)
	sala.parede(Vector3(-5.2, 0, FUNDO), Vector3(9, 0, FUNDO), [], ao_lado)
	sala.parede(Vector3(9, 0, 1.4), Vector3(-5.2, 0, 1.4), [], ao_lado) # a do lado de quem olha: só a câmera da frente a vê
	sala.parede(Vector3(-5.2, 0, 1.4), Vector3(-5.2, 0, FUNDO), [], ao_lado)
	sala.caixa(Vector3(16, 1.6, 0.02), Vector3(1, 3.39, FUNDO), "f0ead8", ao_lado).layers = SO_DO_LADO # a janela pequena mostra acima da parede
	for c: Array in [["cartaz_vacina", -1.6], ["cartaz_dengue", 0.2], ["cartaz_pressao", 2.8]]:
		sala.quadro("hall/" + c[0], Vector2(0.65, 0.9), Vector3(c[1], 1.55, FUNDO + 0.012), Vector3.ZERO, Vector2.ONE, ao_lado)
	# o vão: dois batentes e a travessa; o de cá não tapa a pessoa, porque a câmera do lado não o vê
	for b: Array in [[Vector3(0.14, 2.2, 0.36), Vector3(PORTA, 1.1, FUNDO + 0.18), 1], [Vector3(0.14, 2.2, 0.4), Vector3(PORTA, 1.1, 1.2), SO_DA_FRENTE], [Vector3(0.14, 0.16, 2.4), Vector3(PORTA, 2.28, 0.2), 1]]:
		sala.caixa(b[0], b[1], "955a3b", ao_lado).layers = b[2]
	# a cadeira de onde ela se levanta
	for b: Array in [[Vector3(0.5, 0.06, 0.5), Vector3(CADEIRA - 0.02, 0.44, 0), "3a639f"], [Vector3(0.06, 0.5, 0.5), Vector3(CADEIRA - 0.28, 0.72, 0), "3a639f"], [Vector3(0.05, 0.42, 0.4), Vector3(CADEIRA - 0.2, 0.21, 0), "6a7590"], [Vector3(0.05, 0.42, 0.4), Vector3(CADEIRA + 0.16, 0.21, 0), "6a7590"]]:
		sala.caixa(b[0], b[1], b[2], ao_lado).layers = 1
	for m in ao_lado.find_children("*", "MeshInstance3D", true, false):
		if m.layers == Unidade.CAMADA:
			m.layers = 1
	var ar := WorldEnvironment.new()
	ar.environment = Environment.new()
	ar.environment.background_mode = Environment.BG_COLOR
	ar.environment.background_color = Color("cfe6df")
	ar.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ar.environment.ambient_light_color = Color("fff4e0")
	ar.environment.ambient_light_energy = 0.75
	ao_lado.add_child(ar)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-55, 25, 0)
	sol.light_energy = 0.5
	ao_lado.add_child(sol)
