class_name Sala
extends SubViewport
# Consultório em 3D de baixa resolução. Cada objeto útil é uma área que o olhar encontra.

const OLHO := Vector3(0, 1.2, 0) # sentado
const EM_PE := 1.58
const VEL := 1.9 # metros por segundo
const IMPULSO := 3.1 # do pulo, em metros por segundo
const GRAVIDADE := 10.0
const LARGURA := 0.2 # folga do corpo até os móveis
const ASSENTO := Vector3(0, 0, -1.3)
const AO_LADO := Vector3(-0.62, 0, -1.35) # de onde se senta na cadeira do paciente
const JUNTO := Vector3(-0.62, 0, -1.5) # onde fica de pé quem veio com alguém
const BUSTO := 0.02 # para onde se olha na conversa: abaixo do rosto, que fica acima da caixa de fala
const BUSTO_EM_PE := 1.3
const VAO := Rect2(-1.65, -3.2, 0.9, 0.7) # a passagem da porta
const DE_LONGE := 6.0 # até onde o olhar alcança um objeto do consultório
# Onde não se pisa: mesa, cadeiras, maca, armário e balança (x, z, largura, profundidade).
const OBSTACULOS := [Rect2(-0.95, -0.91, 1.9, 0.72), Rect2(-0.3, -1.6, 0.6, 0.6), Rect2(1.3, -0.95, 0.7, 1.95),
	Rect2(1.6, -2.25, 0.4, 1.0), Rect2(0.88, -2.75, 0.4, 0.5), Rect2(-0.24, -0.02, 0.48, 0.44)]
const ATRAS_DA_MESA := Vector3(0.0, EM_PE, 0.68)
const DIST := 1.3
const FOV := 50.0
const FOV_EM_PE := 62.0

var cam: Camera3D
var paciente: Sprite3D
var _jeito := {} # o de andar de quem está sentado: a mão que treme em pé treme no colo
var _passo := {}
var assento: Node3D # gira com quem está sentado
var _sombra: MeshInstance3D
var ao_lado: Pessoa # a criança de pé, ou quem a trouxe, sentado enquanto ela se pesa
var folha: Node3D # a porta, presa pela dobradiça
var porta_aberta := false
var unidade: Unidade # nula na tela inicial
var sentado := true
var lugar := OLHO
var expressao := "neutro"
var giro := Vector2(0, -10)
var abertura := FOV # para 180 linhas; com mais linhas a câmera abre junto
var objetos := {}
var ambiente: Environment
var _atencao := "" # para quem o olhar está virando
var pulo := 0.0 # altura acima do chão
var _subindo := 0.0
var regua: Node3D # da balança, desce até a cabeça
var na_bandeja := 0 # quantos resultados esperam em cima da mesa
var _folhas: Node3D
var visor: Visor
var cabeceira: Node3D # da maca
var cortina: MeshInstance3D
var maca: Maca # enquanto a pessoa está na maca, ou a caminho dela
var pesagem: Pesagem # enquanto a pessoa vai à balança, se pesa e volta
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
	if ao_lado:
		ao_lado.free()
		ao_lado = null
	if pesagem:
		pesagem.desfazer()
		pesagem.free()
		pesagem = null
	if maca:
		maca.desfazer()
		maca.free()
		maca = null
	if paciente == null:
		return
	acender("")
	objetos.paciente.area.free()
	objetos.erase("paciente")
	paciente.free()
	paciente = null
	_sombra.free()

func sentar(caso: Dictionary) -> void:
	esvaziar()
	expressao = "neutro"
	var senta: Dictionary = caso.acompanhante if Pessoa.de_pe(caso) else caso
	if caso.has("acompanhante"):
		ao_lado = Pessoa.new(caso if Pessoa.de_pe(caso) else caso.acompanhante)
		add_child(ao_lado)
		ao_lado.position = JUNTO
	paciente = Corpo.folha(Ficha.desenho_de(senta))
	_jeito = senta.get("andar", {})
	_passo = Corpo.caminhada(Ficha.desenho_de(senta), _jeito)
	assento.add_child(paciente)
	_sombra = Corpo.sombra(Vector2(0.56, 0.5))
	_sombra.position.z = 0.2
	assento.add_child(_sombra)
	util("paciente", Vector3(0.42, 0.7, 0.05), Vector3(0, 1.03, 0), [], Vector3.ZERO, assento)

func pesar(caso: Dictionary) -> void: # a pessoa deixa a cadeira; quem a mostra até ela voltar é a pesagem
	esvaziar()
	if lugar.z < -0.95: # sai da frente dela
		if fora():
			ir_para(ATRAS_DA_MESA)
		lugar = ATRAS_DA_MESA
	_fica_na_cadeira(caso)
	pesagem = Pesagem.new(caso, unidade.rota(JUNTO if Pessoa.de_pe(caso) else AO_LADO, Pesagem.FRENTE), regua, visor)
	add_child(pesagem)

func deitar(caso: Dictionary) -> void: # quem a mostra até ela voltar para a cadeira é a maca
	esvaziar()
	if lugar.z < -0.95 or lugar.x > 0.7: # sai da frente dela
		if fora():
			ir_para(ATRAS_DA_MESA)
		lugar = ATRAS_DA_MESA
	_fica_na_cadeira(caso)
	maca = Maca.new(caso, unidade.rota(JUNTO if Pessoa.de_pe(caso) else AO_LADO, Maca.CHEGADA), cabeceira, cortina)
	add_child(maca)

func _fica_na_cadeira(caso: Dictionary) -> void: # quem veio junto, enquanto a pessoa se pesa ou se deita
	if not caso.has("acompanhante"):
		return
	ao_lado = Pessoa.new(caso.acompanhante)
	add_child(ao_lado)
	if Pessoa.de_pe(caso):
		ao_lado.sentar_ja(Transform3D(Basis(), ASSENTO))
	else:
		ao_lado.position = JUNTO

func ir_para_a_maca() -> void: # você, ao lado direito de quem está deitado
	sentado = false
	lugar = maca.de_onde()

func levantar() -> void:
	sentado = false
	lugar = ATRAS_DA_MESA

func sentar_se() -> void:
	sentado = true
	lugar = OLHO
	giro = Vector2(0, -10)

func ir_para(onde: Vector3, para := Vector2.ZERO) -> void: # muda de lugar de uma vez
	sentado = false
	lugar = Vector3(onde.x, EM_PE, onde.z)
	giro = para
	cam.position = lugar

func fora() -> bool: # do lado da UBS
	return lugar.z < -2.85

func andar(direcao: Vector2, delta: float) -> void: # x: lado, y: frente
	if sentado:
		if direcao == Vector2.ZERO:
			return
		levantar()
	var d := Vector3(direcao.x, 0, direcao.y).rotated(Vector3.UP, deg_to_rad(giro.x)) * VEL * delta
	for passo: Vector3 in [Vector3(d.x, 0, 0), Vector3(0, 0, d.z)]:
		if livre(lugar + passo):
			lugar += passo

func livre(p: Vector3, porta := false) -> bool: # porta: conta como aberta
	if p.z < -2.6 and VAO.grow_individual(-0.14, 0, -0.14, 0).has_point(Vector2(p.x, p.z)):
		return porta or porta_aberta
	if p.z < -2.8:
		return unidade != null and unidade.livre(p)
	if absf(p.x) > 2.0 - LARGURA or p.z < -2.8 + LARGURA or p.z > 1.2 - LARGURA:
		return false
	for r: Rect2 in OBSTACULOS:
		if r.grow(LARGURA).has_point(Vector2(p.x, p.z)):
			return false
	return true

func pular() -> void:
	if not sentado and pulo == 0.0:
		_subindo = IMPULSO
		pulo = 0.001

func girar(d: Vector2) -> void:
	giro.x = clampf(giro.x - d.x, -110, 110) if sentado else wrapf(giro.x - d.x, -180, 180)
	giro.y = clampf(giro.y - d.y, -60, 30)

func olhar_para(nome: String) -> void:
	var d: Vector3 = (objetos[nome].area.global_position - cam.global_position).normalized()
	giro = Vector2(rad_to_deg(atan2(-d.x, -d.z)), rad_to_deg(asin(d.y)))

func virar_para(quem: String) -> void: # "paciente" ou "ao_lado": o olhar vai sem tranco, e solta quando chega
	_atencao = quem if quem == "paciente" or ao_lado else ""

func _prestar_atencao(delta: float) -> void:
	if paciente == null or (_atencao == "ao_lado" and ao_lado == null):
		_atencao = ""
		return
	var ponto: Vector3 = objetos.paciente.area.global_position + Vector3(0, BUSTO, 0)
	if _atencao == "ao_lado": # sem perder de vista quem está sentado: a cara que faz também responde
		ponto = ponto.lerp(ao_lado.global_position + Vector3(0, BUSTO_EM_PE, 0), 0.6)
	var antes := giro
	_acompanhar(ponto, delta)
	if giro.distance_to(antes) < delta * 1.5:
		_atencao = ""

func _acompanhar(ponto: Vector3, delta: float) -> void: # o olhar vai atrás, sem tranco
	var d := (ponto - cam.global_position).normalized()
	var quanto := minf(delta * 5.0, 1.0)
	giro.x = rad_to_deg(lerp_angle(deg_to_rad(giro.x), atan2(-d.x, -d.z), quanto))
	giro.y = lerpf(giro.y, rad_to_deg(asin(d.y)), quanto)

func alvo() -> String:
	var de := cam.global_position
	var q := PhysicsRayQueryParameters3D.create(de, de - cam.global_transform.basis.z * 12.0)
	q.collide_with_areas = true
	q.collide_with_bodies = false
	var r := cam.get_world_3d().direct_space_state.intersect_ray(q)
	if r.is_empty() or de.distance_to(r.position) > r.collider.get_meta("alcance"):
		return ""
	return r.collider.get_meta("nome")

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
	if pulo > 0.0:
		_subindo -= GRAVIDADE * delta
		pulo = maxf(pulo + _subindo * delta, 0.0)
	if sentado:
		pulo = 0.0
	cam.position = cam.position.move_toward(lugar + Vector3(0, pulo, 0), delta * (1.6 if maca and maca.mostrando() else 6.0 if sentado else 9.0))
	var quer := FOV if sentado else FOV_EM_PE
	if pesagem and pesagem.mostrando():
		_acompanhar(pesagem.olhar(), delta)
		var perto := pesagem.zoom(cam.position)
		quer = perto if perto > 0.0 else quer
	if maca and (maca.mostrando() or maca.em_exame):
		_acompanhar(maca.olhar(), delta)
	if _atencao != "":
		_prestar_atencao(delta)
	abertura = move_toward(abertura, quer, delta * 40.0)
	cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(abertura / 2.0)) * size.y / 180.0))
	folha.rotation.y = move_toward(folha.rotation.y, deg_to_rad(100.0) if porta_aberta else 0.0, delta * 4.0)
	assento.rotation.y = atan2(cam.position.x - assento.position.x, cam.position.z - assento.position.z)
	if ao_lado:
		ao_lado.passar(delta)
		ao_lado.mostrar(cam)
	if paciente:
		var pisca := expressao == "neutro" and fmod(_tempo, 3.6) > 3.45
		var linha := Corpo.Linha.SENTADO_RESPIRA if fmod(_tempo, 3.2) > 1.6 else Corpo.Linha.SENTADO
		linha += Corpo.tremor(_passo, _jeito, _tempo)
		paciente.frame = linha * Corpo.COLUNAS + (Corpo.PISCAR if pisca else Corpo.EXPRESSAO[expressao])
		Corpo.virar(paciente, ASSENTO, cam.global_position, 0.3)

func _mat(tex: String, cor: Color, rep: Vector2) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS if tex.begins_with("hall/") else BaseMaterial3D.TEXTURE_FILTER_NEAREST # de longe, letreiro vira borrão em vez de chuvisco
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

func quadro(tex: String, tam: Vector2, pos: Vector3, rot := Vector3.ZERO, rep := Vector2.ONE, pai: Node = self) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = tam
	return _malha(q, _mat(tex, Color.WHITE, rep), pos, rot, pai)

func caixa(tam: Vector3, pos: Vector3, cor: String, pai: Node = self) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = tam
	return _malha(b, _mat("", Color(cor), Vector2.ONE), pos, Vector3.ZERO, pai)

func cilindro(raio: float, alt: float, pos: Vector3, cor: String, pai: Node = self) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = raio
	c.bottom_radius = raio
	c.height = alt
	c.radial_segments = 10
	return _malha(c, _mat("", Color(cor), Vector2.ONE), pos, Vector3.ZERO, pai)

func util(nome: String, tam: Vector3, pos: Vector3, malhas: Array = [], rot := Vector3.ZERO, pai: Node = self, alcance := DE_LONGE) -> void:
	var a := Area3D.new()
	var f := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = tam
	f.shape = b
	a.add_child(f)
	a.position = pos
	a.rotation_degrees = rot
	a.set_meta("nome", "" if nome.begins_with("parede") else nome)
	a.set_meta("alcance", alcance)
	pai.add_child(a)
	objetos[nome] = {"area": a, "materiais": malhas.map(func(m: MeshInstance3D) -> Material: return m.material_override)}

func tirar_util(nome: String) -> void:
	if objetos.has(nome):
		if _aceso == nome:
			_aceso = ""
		if is_instance_valid(objetos[nome].area):
			objetos[nome].area.queue_free()
		objetos.erase(nome)

func parede(de: Vector3, ate: Vector3, vaos: Array, pai: Node = self) -> void: # vista por quem tem "de" à esquerda; cada vão é [começo, fim, altura], e janela tem também o peitoril
	const ALTO := 2.6
	var rumo := (ate - de).normalized()
	var giro_da_parede := Vector3(0, rad_to_deg(atan2(-rumo.z, rumo.x)), 0)
	var pecas := []
	var x := 0.0
	for v: Array in vaos:
		pecas.append([x, v[0], 0.0])
		pecas.append([v[0], v[1], v[2]])
		if v.size() > 3:
			var baixo := quadro("parede", Vector2(v[1] - v[0], v[3]), de + rumo * (v[0] + v[1]) / 2.0 + Vector3(0, v[3] / 2.0, 0), giro_da_parede, Vector2((v[1] - v[0]) / 0.8, v[3] / ALTO), pai)
			(baixo.material_override as StandardMaterial3D).uv1_offset = Vector3(v[0] / 0.8, 1.0 - v[3] / ALTO, 0)
		x = v[1]
	pecas.append([x, de.distance_to(ate), 0.0])
	for p: Array in pecas:
		if p[1] - p[0] < 0.01:
			continue
		var q := quadro("parede", Vector2(p[1] - p[0], ALTO - p[2]), de + rumo * (p[0] + p[1]) / 2.0 + Vector3(0, (ALTO + p[2]) / 2.0, 0), giro_da_parede, Vector2((p[1] - p[0]) / 0.8, (ALTO - p[2]) / ALTO), pai)
		(q.material_override as StandardMaterial3D).uv1_offset = Vector3(p[0] / 0.8, 0, 0)

func _estrutura() -> void:
	quadro("piso", Vector2(4, 4), Vector3(0, 0, -0.8), Vector3(-90, 0, 0), Vector2(5, 5))
	parede(Vector3(-2, 0, -2.8), Vector3(2, 0, -2.8), [[0.35, 1.25, 2.1]])
	for p: Array in [[Vector3(-2, 1.3, -0.8), 90], [Vector3(2, 1.3, -0.8), -90], [Vector3(0, 1.3, 1.2), 180]]:
		quadro("parede", Vector2(4, 2.6), p[0], Vector3(0, p[1], 0), Vector2(5, 1))
	var teto := quadro("", Vector2(4, 4), Vector3(0, 2.6, -0.8), Vector3(90, 0, 0))
	(teto.material_override as StandardMaterial3D).albedo_color = Color("ddd5c2")
	# batente e porta, que abre para dentro
	for b: Array in [[Vector3(0.04, 2.12, 0.17), Vector3(-1.66, 1.06, -2.875)], [Vector3(0.04, 2.12, 0.17), Vector3(-0.74, 1.06, -2.875)], [Vector3(0.96, 0.04, 0.17), Vector3(-1.2, 2.11, -2.875)]]:
		caixa(b[0], b[1], "955a3b").layers = 3
	quadro("piso", Vector2(0.9, 0.15), Vector3(-1.2, 0.0, -2.875), Vector3(-90, 0, 0), Vector2(1.1, 0.2)).layers = 3
	folha = Node3D.new()
	folha.position = Vector3(-1.64, 0, -2.79)
	add_child(folha)
	var lados := [quadro("porta", Vector2(0.88, 2.09), Vector3(0.44, 1.045, 0.0), Vector3.ZERO, Vector2.ONE, folha), quadro("porta", Vector2(0.88, 2.09), Vector3(0.44, 1.045, -0.04), Vector3(0, 180, 0), Vector2.ONE, folha)]
	lados[1].layers = 3
	util("porta", Vector3(0.88, 2.09, 0.05), Vector3(0.44, 1.045, -0.02), lados, Vector3.ZERO, folha, 2.6)
	quadro("cartaz", Vector2(0.5, 0.68), Vector3(0.66, 1.6, -2.78))
	quadro("rua/vidro_fosco", Vector2(1.4, 1.0), Vector3(-1.98, 1.5, -1.3), Vector3(0, 90, 0))

func _moveis() -> void:
	# cadeira da paciente
	assento = _cadeira(ASSENTO, 0.62)
	# cadeira do médico
	var minha := _cadeira(Vector3(0, 0, 0.2), 0.46)
	minha.rotation_degrees.y = 180
	util("cadeira", Vector3(0.46, 0.95, 0.46), Vector3(0, 0.5, 0.2), minha.get_children())
	# maca
	var partes := [caixa(Vector3(0.62, 0.12, 1.08), Vector3(Maca.X, 0.7, 0.42), "4f86c6"), quadro("lencol", Vector2(0.54, 1.08), Vector3(Maca.X, 0.765, 0.42), Vector3(-90, 0, 0))]
	cabeceira = Node3D.new() # sobe com quem se deita
	cabeceira.position = Vector3(Maca.X, 0.7, Maca.QUADRIL)
	add_child(cabeceira)
	partes.append_array([caixa(Vector3(0.62, 0.12, 0.84), Vector3(0, 0, -0.42), "4f86c6", cabeceira), quadro("lencol", Vector2(0.54, 0.84), Vector3(0, 0.065, -0.42), Vector3(-90, 0, 0), Vector2.ONE, cabeceira),
		caixa(Vector3(0.34, 0.07, 0.26), Vector3(0.1, 0.095, -0.68), "f7f7f2", cabeceira)])
	caixa(Vector3(0.6, 0.05, 1.84), Vector3(Maca.X, 0.615, 0.02), "98a3b3")
	for z: float in [-0.82, 0.86]:
		for x: float in [1.38, 1.9]:
			caixa(Vector3(0.05, 0.6, 0.05), Vector3(x, 0.3, z), "98a3b3")
	caixa(Vector3(0.36, 0.2, 0.3), Vector3(1.5, 0.1, 0.5), "b9784a") # escadinha
	util("maca", Vector3(0.66, 0.5, 1.92), Vector3(Maca.X, 0.7, 0.02), partes)
	# cortina: aberta, fica recolhida na cabeceira
	caixa(Vector3(0.03, 0.03, Maca.TRILHO + 0.1), Vector3(Maca.CORTINA, 2.2, Maca.CABECEIRA + Maca.TRILHO / 2.0), "c9d0d6")
	cortina = quadro("cortina", Vector2(1, 1.86), Vector3.ZERO, Vector3(0, -90, 0))
	(cortina.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	Maca.puxar(cortina, 0.0)
	# mesa, com laterais e painel de fundo
	for x: float in [-0.92, 0.92]:
		caixa(Vector3(0.05, 0.7, 0.66), Vector3(x, 0.35, -0.55), "955a3b")
	caixa(Vector3(1.8, 0.4, 0.03), Vector3(0, 0.5, -0.8), "b9784a")
	caixa(Vector3(1.9, 0.05, 0.72), Vector3(0, 0.72, -0.55), "955a3b")
	quadro("madeira", Vector2(1.9, 0.72), Vector3(0, 0.746, -0.55), Vector3(-90, 0, 0), Vector2(1.5, 1))

func _cadeira(onde: Vector3, largura: float) -> Node3D: # giratória, de frente para +Z
	var c := Node3D.new()
	c.position = onde
	add_child(c)
	quadro("estofado", Vector2(largura, 0.5), Vector3(0, 0.8, -0.2), Vector3.ZERO, Vector2.ONE, c)
	caixa(Vector3(largura, 0.5, 0.05), Vector3(0, 0.8, -0.23), "3a639f", c)
	caixa(Vector3(largura - 0.06, 0.08, 0.26), Vector3(0, 0.44, -0.1), "4f86c6", c)
	caixa(Vector3(0.05, 0.2, 0.04), Vector3(0, 0.48, -0.25), "6a7590", c)
	cilindro(0.03, 0.34, Vector3(0, 0.24, -0.05), "6a7590", c)
	cilindro(0.2, 0.04, Vector3(0, 0.04, -0.05), "3d3a55", c)
	return c

func _uteis() -> void:
	# computador
	var mon := Node3D.new()
	mon.position = Vector3(-0.62, 0.75, -0.62)
	mon.rotation_degrees = Vector3(0, 38, 0)
	add_child(mon)
	var corpo := caixa(Vector3(0.46, 0.31, 0.03), Vector3(0, 0.27, 0), "c9d0d6", mon)
	caixa(Vector3(0.05, 0.12, 0.03), Vector3(0, 0.06, -0.01), "98a3b3", mon)
	caixa(Vector3(0.2, 0.015, 0.14), Vector3(0, 0.008, 0), "98a3b3", mon)
	var tela := quadro("monitor", Vector2(0.42, 0.27), Vector3(0, 0.27, 0.017), Vector3.ZERO, Vector2.ONE, mon)
	(tela.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	util("computador", Vector3(0.46, 0.4, 0.06), Vector3(-0.62, 0.98, -0.62), [corpo], Vector3(0, 38, 0))
	# papel
	var papel := quadro("bloco", Vector2(0.24, 0.31), Vector3(0.12, 0.752, -0.42), Vector3(-90, 6, 0))
	util("papel", Vector3(0.24, 0.03, 0.31), Vector3(0.12, 0.76, -0.42), [papel], Vector3(0, 6, 0))
	_bandeja()
	# instrumentos, lado a lado
	var esf := Instrumentos.esfigmo()
	_por_na_mesa("esfigmo", esf, Vector3(0.5, 0.747, -0.64), -8, Vector3(0.32, 0.12, 0.34))
	var est := Instrumentos.estetoscopio()
	_por_na_mesa("estetoscopio", est, Vector3(0.5, 0.747, -0.35), 6, Vector3(0.34, 0.07, 0.26))
	# balança com antropômetro
	var base := caixa(Vector3(0.34, 0.08, 0.4), Vector3(1.08, 0.04, -2.45), "6a7590")
	var tapete := caixa(Vector3(0.3, 0.01, 0.34), Vector3(1.08, 0.083, -2.43), "3d3a55")
	var haste := caixa(Vector3(0.06, 2.0, 0.05), Vector3(1.08, 1.0, -2.64), "f7f7f2")
	regua = Node3D.new()
	regua.position = Vector3(1.08, Pesagem.REGUA_ALTA, -2.5)
	add_child(regua)
	var batente := caixa(Vector3(0.26, 0.03, 0.26), Vector3(0, 0.015, 0), "dfe6ea", regua)
	var cursor := caixa(Vector3(0.1, 0.1, 0.08), Vector3(0, 0.03, -0.13), "98a3b3", regua)
	var braco := caixa(Vector3(0.4, 0.04, 0.03), Vector3(1.27, 1.34, -2.765), "98a3b3")
	var caixa_do_visor := caixa(Vector3(0.44, 0.32, 0.06), Vector3(1.62, 1.36, -2.68), "3d3a55")
	caixa_do_visor.rotation_degrees.y = -22
	visor = Visor.new()
	visor.position.z = 0.032
	caixa_do_visor.add_child(visor)
	util("balanca", Vector3(0.38, 2.0, 0.42), Vector3(1.08, 1.0, -2.5), [base, tapete, haste, batente, cursor, braco, caixa_do_visor])
	# armário
	caixa(Vector3(0.36, 1.9, 1.0), Vector3(1.8, 0.95, -1.75), "98a3b3")
	var frente := quadro("armario", Vector2(1.0, 1.9), Vector3(1.61, 0.95, -1.75), Vector3(0, -90, 0))
	util("armario", Vector3(0.4, 1.9, 1.0), Vector3(1.8, 0.95, -1.75), [frente])

func _bandeja() -> void: # de arame não, que some no pixel: de plástico, com borda
	var b := Node3D.new()
	b.position = Vector3(-0.2, 0.747, -0.56)
	b.rotation_degrees.y = 9
	add_child(b)
	var pecas := [caixa(Vector3(0.27, 0.012, 0.35), Vector3(0, 0.006, 0), "4f9d92", b)]
	for x: float in [-0.135, 0.135]:
		pecas.append(caixa(Vector3(0.012, 0.045, 0.35), Vector3(x, 0.022, 0), "8fcbbd", b))
	pecas.append(caixa(Vector3(0.27, 0.045, 0.012), Vector3(0, 0.022, -0.17), "8fcbbd", b))
	_folhas = Node3D.new()
	b.add_child(_folhas)
	util("resultados", Vector3(0.28, 0.07, 0.36), Vector3(-0.2, 0.78, -0.56), pecas, Vector3(0, 9, 0))

func encher_bandeja(n: int) -> void: # uma folha por resultado, cada uma um pouco torta
	if n == na_bandeja:
		return
	na_bandeja = n
	for f in _folhas.get_children():
		f.queue_free()
	for i in mini(n, 7):
		var f := caixa(Vector3(0.21, 0.004, 0.28), Vector3(sin(i * 2.4) * 0.012, 0.016 + i * 0.006, cos(i * 1.7) * 0.012), "dfe6ea" if i % 2 else "c3ccd6", _folhas)
		f.rotation_degrees.y = sin(i * 3.1) * 5.0
	if n > 0:
		var alto := mini(n, 7) - 1
		quadro("laudos/folha", Vector2(0.21, 0.28), Vector3(sin(alto * 2.4) * 0.012, 0.0195 + alto * 0.006, cos(alto * 1.7) * 0.012), Vector3(-90, sin(alto * 3.1) * 5.0, 0), Vector2.ONE, _folhas)

func _por_na_mesa(nome: String, peca: Dictionary, onde: Vector3, angulo: float, tam: Vector3) -> void:
	peca.raiz.position = onde
	peca.raiz.rotation_degrees.y = angulo
	add_child(peca.raiz)
	util(nome, tam, onde + Vector3(0.02, tam.y / 2.0, 0.02), peca.malhas, Vector3(0, angulo, 0))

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
	ambiente = e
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
