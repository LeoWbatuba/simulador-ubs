class_name Sala
extends SubViewport
# Consultório em 3D de baixa resolução. Cada objeto útil é uma área que o olhar encontra.

const OLHO := Vector3(0, 1.2, 0) # sentado
const EM_PE := 1.58
const VEL := 1.6 # metros por segundo
const LARGURA := 0.2 # folga do corpo até os móveis
const ASSENTO := Vector3(0, 0, -1.3)
# Onde não se pisa: mesa, cadeiras, maca, armário e balança (x, z, largura, profundidade).
const OBSTACULOS := [Rect2(-0.95, -0.91, 1.9, 0.72), Rect2(-0.3, -1.6, 0.6, 0.6), Rect2(1.25, -1.15, 0.7, 1.5),
	Rect2(1.6, -2.25, 0.4, 1.0), Rect2(0.98, -2.75, 0.4, 0.5), Rect2(-0.24, -0.02, 0.48, 0.44)]
const DIST := 1.3
const FOV := 50.0
const QUADRO := {"neutro": 0, "baixo": 2, "choro": 3, "sorriso": 4}
const PISCAR := 1

var cam: Camera3D
var paciente: Sprite3D
var assento: Node3D # gira com quem está sentado
var pernas: Node3D
var sentado := true
var lugar := OLHO
var expressao := "neutro"
var giro := Vector2(0, -10)
var objetos := {}
var _aceso := ""
var _tempo := 0.0

func _ready() -> void:
	size = Vector2i(320, 180)
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_estrutura()
	_moveis()
	_uteis()
	_luzes()

func esvaziar() -> void:
	if paciente == null:
		return
	acender("")
	objetos.paciente.area.free()
	objetos.erase("paciente")
	paciente.free()
	paciente = null
	pernas.free()

func sentar(caso: Dictionary) -> void:
	esvaziar()
	expressao = "neutro"
	paciente = Sprite3D.new()
	paciente.texture = load(caso.retrato)
	paciente.hframes = 5
	paciente.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	paciente.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	# Um pixel do desenho equivale a um pixel da tela, na distância da cadeira.
	paciente.pixel_size = 2.0 * DIST * tan(deg_to_rad(FOV / 2.0)) / 180.0
	paciente.position = Vector3(0, 1.375 - 66 * paciente.pixel_size, 0)
	assento.add_child(paciente)
	pernas = Corpo.pernas(caso.aparencia)
	assento.add_child(pernas)
	_util("paciente", Vector3(0.42, 0.7, 0.05), Vector3(0, 1.03, 0), [], Vector3.ZERO, assento)

func levantar() -> void:
	sentado = false
	lugar = Vector3(0.0, EM_PE, 0.68)

func sentar_se() -> void:
	sentado = true
	lugar = OLHO
	giro = Vector2(0, -10)

func na_porta() -> void: # quem volta da UBS entra por aqui
	sentado = false
	lugar = Vector3(-1.2, EM_PE, -2.3)
	giro = Vector2(-135, -12)

func andar(direcao: Vector2, delta: float) -> void: # x: lado, y: frente
	if sentado:
		if direcao == Vector2.ZERO:
			return
		levantar()
	var d := Vector3(direcao.x, 0, direcao.y).rotated(Vector3.UP, deg_to_rad(giro.x)) * VEL * delta
	for passo: Vector3 in [Vector3(d.x, 0, 0), Vector3(0, 0, d.z)]:
		if livre(lugar + passo):
			lugar += passo

func livre(p: Vector3) -> bool:
	if absf(p.x) > 2.0 - LARGURA or p.z < -2.8 + LARGURA or p.z > 1.2 - LARGURA:
		return false
	for r: Rect2 in OBSTACULOS:
		if r.grow(LARGURA).has_point(Vector2(p.x, p.z)):
			return false
	return true

func girar(d: Vector2) -> void:
	giro.x = clampf(giro.x - d.x, -110, 110) if sentado else wrapf(giro.x - d.x, -180, 180)
	giro.y = clampf(giro.y - d.y, -60, 30)

func olhar_para(nome: String) -> void:
	var d: Vector3 = (objetos[nome].area.global_position - cam.global_position).normalized()
	giro = Vector2(rad_to_deg(atan2(-d.x, -d.z)), rad_to_deg(asin(d.y)))

func alvo() -> String:
	var de := cam.global_position
	var q := PhysicsRayQueryParameters3D.create(de, de - cam.global_transform.basis.z * 6.0)
	q.collide_with_areas = true
	q.collide_with_bodies = false
	var r := cam.get_world_3d().direct_space_state.intersect_ray(q)
	return r.collider.get_meta("nome") if r else ""

func acender(nome: String) -> void:
	if nome == _aceso:
		return
	for par: Array in [[_aceso, false], [nome, true]]:
		if par[0] != "":
			for m: StandardMaterial3D in objetos[par[0]].materiais:
				m.emission_enabled = par[1]
				m.emission = Color("ffe2ad")
				m.emission_energy_multiplier = 0.22
	_aceso = nome

func _process(delta: float) -> void:
	_tempo += delta
	cam.rotation_degrees = Vector3(giro.y, giro.x, 0)
	# Levantar e sentar deslizam; andar segue direto.
	cam.position = cam.position.move_toward(lugar, delta * 4.0)
	assento.rotation.y = atan2(cam.position.x - assento.position.x, cam.position.z - assento.position.z)
	if paciente:
		var pisca := expressao == "neutro" and fmod(_tempo, 3.6) > 3.45
		paciente.frame = PISCAR if pisca else QUADRO[expressao]
		paciente.offset.y = -1 if fmod(_tempo, 3.2) > 1.6 else 0 # respiração

func _mat(tex: String, cor: Color, rep: Vector2) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = 1.0
	m.metallic_specular = 0.0
	m.albedo_color = cor
	if tex != "":
		m.albedo_texture = load("res://arte/%s.png" % tex)
		m.uv1_scale = Vector3(rep.x, rep.y, 1)
	return m

func _malha(malha: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO, pai: Node = self) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malha
	n.material_override = mat
	n.position = pos
	n.rotation_degrees = rot
	pai.add_child(n)
	return n

func _quadro(tex: String, tam: Vector2, pos: Vector3, rot := Vector3.ZERO, rep := Vector2.ONE, pai: Node = self) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = tam
	return _malha(q, _mat(tex, Color.WHITE, rep), pos, rot, pai)

func _caixa(tam: Vector3, pos: Vector3, cor: String, pai: Node = self) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = tam
	return _malha(b, _mat("", Color(cor), Vector2.ONE), pos, Vector3.ZERO, pai)

func _cilindro(raio: float, alt: float, pos: Vector3, cor: String, pai: Node = self) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = raio
	c.bottom_radius = raio
	c.height = alt
	c.radial_segments = 10
	return _malha(c, _mat("", Color(cor), Vector2.ONE), pos, Vector3.ZERO, pai)

func _util(nome: String, tam: Vector3, pos: Vector3, malhas: Array = [], rot := Vector3.ZERO, pai: Node = self) -> void:
	var a := Area3D.new()
	var f := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = tam
	f.shape = b
	a.add_child(f)
	a.position = pos
	a.rotation_degrees = rot
	a.set_meta("nome", nome)
	pai.add_child(a)
	objetos[nome] = {"area": a, "materiais": malhas.map(func(m: MeshInstance3D) -> Material: return m.material_override)}

func _estrutura() -> void:
	_quadro("piso", Vector2(4, 4), Vector3(0, 0, -0.8), Vector3(-90, 0, 0), Vector2(5, 5))
	for p: Array in [[Vector3(0, 1.3, -2.8), 0], [Vector3(-2, 1.3, -0.8), 90], [Vector3(2, 1.3, -0.8), -90], [Vector3(0, 1.3, 1.2), 180]]:
		_quadro("parede", Vector2(4, 2.6), p[0], Vector3(0, p[1], 0), Vector2(5, 1))
	var teto := _quadro("", Vector2(4, 4), Vector3(0, 2.6, -0.8), Vector3(90, 0, 0))
	(teto.material_override as StandardMaterial3D).albedo_color = Color("ddd5c2")
	var porta := _quadro("porta", Vector2(0.9, 2.1), Vector3(-1.2, 1.05, -2.78))
	_util("porta", Vector3(0.9, 2.1, 0.05), Vector3(-1.2, 1.05, -2.78), [porta])
	_quadro("cartaz", Vector2(0.5, 0.68), Vector3(0.66, 1.6, -2.78))
	_quadro("janela", Vector2(1.4, 1.0), Vector3(-1.98, 1.5, -1.3), Vector3(0, 90, 0))

func _moveis() -> void:
	# cadeira da paciente
	assento = _cadeira(ASSENTO, 0.62)
	# cadeira do médico
	var minha := _cadeira(Vector3(0, 0, 0.2), 0.46)
	minha.rotation_degrees.y = 180
	_util("cadeira", Vector3(0.46, 0.95, 0.46), Vector3(0, 0.5, 0.2), minha.get_children())
	# maca
	_caixa(Vector3(0.7, 0.14, 1.5), Vector3(1.6, 0.72, -0.4), "4f86c6")
	_caixa(Vector3(0.6, 0.02, 1.0), Vector3(1.6, 0.8, -0.3), "fffdf4")
	_caixa(Vector3(0.5, 0.1, 0.3), Vector3(1.6, 0.84, -0.95), "f7f7f2")
	for z: float in [-1.05, 0.25]:
		for x: float in [1.3, 1.9]:
			_caixa(Vector3(0.05, 0.65, 0.05), Vector3(x, 0.33, z), "98a3b3")
	# mesa, com laterais e painel de fundo
	for x: float in [-0.92, 0.92]:
		_caixa(Vector3(0.05, 0.7, 0.66), Vector3(x, 0.35, -0.55), "955a3b")
	_caixa(Vector3(1.8, 0.4, 0.03), Vector3(0, 0.5, -0.8), "b9784a")
	_caixa(Vector3(1.9, 0.05, 0.72), Vector3(0, 0.72, -0.55), "955a3b")
	_quadro("madeira", Vector2(1.9, 0.72), Vector3(0, 0.746, -0.55), Vector3(-90, 0, 0), Vector2(1.5, 1))

func _cadeira(onde: Vector3, largura: float) -> Node3D: # giratória, de frente para +Z
	var c := Node3D.new()
	c.position = onde
	add_child(c)
	_quadro("estofado", Vector2(largura, 0.5), Vector3(0, 0.8, -0.2), Vector3.ZERO, Vector2.ONE, c)
	_caixa(Vector3(largura, 0.5, 0.05), Vector3(0, 0.8, -0.23), "3a639f", c)
	_caixa(Vector3(largura - 0.06, 0.08, 0.26), Vector3(0, 0.44, -0.1), "4f86c6", c)
	_caixa(Vector3(0.05, 0.2, 0.04), Vector3(0, 0.48, -0.25), "6a7590", c)
	_cilindro(0.03, 0.34, Vector3(0, 0.24, -0.05), "6a7590", c)
	_cilindro(0.2, 0.04, Vector3(0, 0.04, -0.05), "3d3a55", c)
	return c

func _uteis() -> void:
	# computador
	var mon := Node3D.new()
	mon.position = Vector3(-0.62, 0.75, -0.62)
	mon.rotation_degrees = Vector3(0, 38, 0)
	add_child(mon)
	var corpo := _caixa(Vector3(0.46, 0.31, 0.03), Vector3(0, 0.27, 0), "c9d0d6", mon)
	_caixa(Vector3(0.05, 0.12, 0.03), Vector3(0, 0.06, -0.01), "98a3b3", mon)
	_caixa(Vector3(0.2, 0.015, 0.14), Vector3(0, 0.008, 0), "98a3b3", mon)
	var tela := _quadro("monitor", Vector2(0.42, 0.27), Vector3(0, 0.27, 0.017), Vector3.ZERO, Vector2.ONE, mon)
	(tela.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_util("computador", Vector3(0.46, 0.4, 0.06), Vector3(-0.62, 0.98, -0.62), [corpo], Vector3(0, 38, 0))
	# papel
	var papel := _quadro("bloco", Vector2(0.24, 0.31), Vector3(0.12, 0.752, -0.42), Vector3(-90, 6, 0))
	_util("papel", Vector3(0.24, 0.03, 0.31), Vector3(0.12, 0.76, -0.42), [papel], Vector3(0, 6, 0))
	# instrumentos, lado a lado
	var esf := Instrumentos.esfigmo()
	_por_na_mesa("esfigmo", esf, Vector3(0.5, 0.747, -0.64), -8, Vector3(0.32, 0.12, 0.34))
	var est := Instrumentos.estetoscopio()
	_por_na_mesa("estetoscopio", est, Vector3(0.5, 0.747, -0.35), 6, Vector3(0.34, 0.07, 0.26))
	# balança com antropômetro
	var base := _caixa(Vector3(0.34, 0.08, 0.4), Vector3(1.18, 0.04, -2.45), "6a7590")
	var haste := _caixa(Vector3(0.06, 1.3, 0.05), Vector3(1.18, 0.7, -2.62), "f7f7f2")
	var regua := _caixa(Vector3(0.36, 0.09, 0.07), Vector3(1.18, 1.3, -2.6), "dfe6ea")
	var peso := _caixa(Vector3(0.05, 0.1, 0.08), Vector3(1.26, 1.3, -2.59), "2a2438")
	_util("balanca", Vector3(0.38, 1.4, 0.42), Vector3(1.18, 0.7, -2.5), [base, haste, regua, peso])
	# armário
	_caixa(Vector3(0.36, 1.9, 1.0), Vector3(1.8, 0.95, -1.75), "98a3b3")
	var frente := _quadro("armario", Vector2(1.0, 1.9), Vector3(1.61, 0.95, -1.75), Vector3(0, -90, 0))
	_util("armario", Vector3(0.4, 1.9, 1.0), Vector3(1.8, 0.95, -1.75), [frente])

func _por_na_mesa(nome: String, peca: Dictionary, onde: Vector3, angulo: float, tam: Vector3) -> void:
	peca.raiz.position = onde
	peca.raiz.rotation_degrees.y = angulo
	add_child(peca.raiz)
	_util(nome, tam, onde + Vector3(0.02, tam.y / 2.0, 0.02), peca.malhas, Vector3(0, angulo, 0))

func _luzes() -> void:
	cam = Camera3D.new()
	cam.position = OLHO
	cam.fov = FOV
	cam.near = 0.05
	add_child(cam)
	var amb := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("2a2438")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("cfd2e6")
	e.ambient_light_energy = 0.55
	amb.environment = e
	add_child(amb)
	var sol := SpotLight3D.new() # luz quente que entra pela janela
	sol.light_color = Color("ffe2ad")
	sol.light_energy = 1.5
	sol.spot_range = 6
	sol.spot_angle = 62
	sol.shadow_enabled = true
	add_child(sol)
	sol.look_at_from_position(Vector3(-1.9, 2.3, -0.7), Vector3(0.7, 0.4, -1.3))
	var teto := OmniLight3D.new()
	teto.position = Vector3(0, 2.3, -1.0)
	teto.omni_range = 5
	teto.light_energy = 0.28
	add_child(teto)
