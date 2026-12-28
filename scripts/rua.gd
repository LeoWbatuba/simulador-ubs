class_name Rua
extends Node3D
# A rua em frente à UBS: calçadas, faixa, hospital, farmácia, padaria, carros e gente passando.
# x corre ao longo da rua; z diminui da UBS para o outro lado.
# Para pôr um lugar novo: um _predio ou _loja em _montar, uma linha em AVISOS e, se alguém entra lá, um ponto em DESTINOS.

const CAMADA := 4 # só o sol daqui alcança a rua
const FACHADA := -11.0 # a frente da UBS
const GUIA := -14.0 # onde a calçada da UBS acaba
const GUIA_DE_LA := -20.5
const FACHADA_DE_LA := -23.5
const DESNIVEL := 0.12
const ANDA_DE := -27.0 # até onde o médico vai
const ANDA_ATE := 21.0
const LONGE := 72.0 # onde os carros somem, já na neblina
const FAIXA := -3.2 # x da faixa de pedestres, em frente à porta
const MEIA_FAIXA := 1.5
const CALCADAS := [-12.5, -22.2] # por onde se anda, de cada lado
const MAOS := [[-15.65, 1.0], [-18.85, -1.0]] # z e sentido de cada mão
const FREIO := 5.0
const AVISOS := {
	"Hospital Municipal": "A recepção do hospital ainda está em montagem.",
	"Padaria": "O pão ainda está no forno.",
	"Obras": "Calçada em obras. Por enquanto, a cidade vai só até aqui.",
}
# x, z e lado da rua (0: o da UBS) de onde as pessoas saem e aonde vão
const DESTINOS := [[-50.0, -12.5, 0], [44.0, -12.5, 0], [-50.0, -22.2, 1], [44.0, -22.2, 1], [-15.5, -23.3, 1], [FarmaciaCentral.PORTA, FarmaciaCentral.ATENDE, 1], [10.7, -23.3, 1]]
const PEDESTRES := [ # desenho e velocidade; a caminhada de cada uma é desenhada em ferramentas/corpos.py
	["rua_1", 1.0], ["rua_2", 0.9], ["rua_3", 1.15], ["rua_4", 0.95], ["rua_5", 0.8], ["rua_1", 0.85], ["rua_4", 1.1], ["rua_3", 0.9],
]

class Carro:
	extends Node3D
	var mao := 0
	var vel := 0.0
	var quer := 7.0 # metros por segundo com a rua livre
	var meio := 1.95 # metade do comprimento

var sala: Sala
var agenda: Agenda
var carros: Array[Carro] = []
var pedestres: Array[Pessoa] = []
var central: FarmaciaCentral
var _obstaculos: Array[Rect2] = []
var _nuvens := []
var _sol: DirectionalLight3D

func _ready() -> void:
	_chao()
	_montar()
	_mobiliar()
	_por_carros()
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		m.layers = CAMADA
	central = FarmaciaCentral.new() # depois das camadas: ela tem a dela
	central.sala = sala
	add_child(central)
	_obstaculos.append_array(central.obstaculos())
	_por_pedestres()
	_ceu()

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	delta = minf(delta, 0.1)
	for c in carros:
		_dirigir(c, delta)
	for p: Pessoa in pedestres.duplicate(): # quem é da UBS sai da lista ao ir embora
		p.esperando = p.fazendo == Pessoa.ANDA and (_espera_carro(p) or get_parent().barrada(p))
		p.passar(delta)
		var na_loja := FarmaciaCentral.dentro(p.position)
		p.visible = na_loja or (p.fazendo == Pessoa.ANDA and p.atraso <= 0.0)
		p.position.y = altura(p.position)
		p.mostrar(sala.cam)
	central.passar(delta, [sala.lugar] + pedestres.map(func(p: Pessoa) -> Vector3: return p.position if p.atraso <= 0.0 else Vector3.ZERO))
	if sala.lugar.z < FACHADA:
		sala.lugar.y = Sala.EM_PE + altura(sala.lugar)
	for n: Node3D in _nuvens:
		n.position.x = wrapf(n.position.x + delta * 0.4, -90.0, 90.0)
	_hora()

# ---------- por onde se anda
func altura(p: Vector3) -> float:
	return -DESNIVEL if p.z < GUIA and p.z > GUIA_DE_LA else 0.0

func livre(p: Vector3, folga := Sala.LARGURA) -> bool:
	if p.x < ANDA_DE + folga or p.x > ANDA_ATE - folga or p.z > FACHADA - folga or (p.z < FACHADA_DE_LA + folga and not FarmaciaCentral.livre(p, folga)):
		return false
	var q := Vector2(p.x, p.z)
	for r in _obstaculos:
		if r.grow(folga).has_point(q):
			return false
	for c in carros:
		var r := Rect2(c.position.x - c.meio, c.position.z - 0.85, c.meio * 2.0, 1.7).grow(folga)
		if r.has_point(q) and not r.has_point(Vector2(sala.lugar.x, sala.lugar.z)): # quem já está encostado consegue sair
			return false
	return true

# ---------- trânsito
func _dirigir(c: Carro, delta: float) -> void:
	var sentido: float = MAOS[c.mao][1]
	var frente := c.position.x * sentido + c.meio
	var vao := INF # espaço livre até ter que parar
	for o in carros:
		var d := o.position.x * sentido - o.meio - frente
		if o != c and o.mao == c.mao and d > -c.meio:
			vao = minf(vao, d - 1.4)
	var medico := sala.lugar.x * sentido - frente
	if sala.lugar.z < FACHADA and absf(sala.lugar.z - c.position.z) < 1.7 and medico > -0.4:
		vao = minf(vao, medico - 1.6)
	var linha := FAIXA * sentido - MEIA_FAIXA - 0.7 - frente
	var sair := linha + 0.7 + MEIA_FAIXA * 2.0 + c.meio * 2.0 + 0.3 # até a traseira deixar a faixa livre
	if linha > -0.6 and (vao < sair or _alguem_na_faixa()): # ninguém para em cima da faixa
		vao = minf(vao, linha)
	c.vel = minf(move_toward(c.vel, c.quer, delta * 2.5), sqrt(2.0 * FREIO * maxf(vao, 0.0)))
	c.position.x += c.vel * sentido * delta
	if c.position.x * sentido > LONGE:
		var entrada := -LONGE * sentido
		if not carros.any(func(o: Carro) -> bool: return o.mao == c.mao and o != c and absf(o.position.x - entrada) < 9.0):
			c.position.x = entrada

func _na_faixa(p: Vector3) -> bool: # atravessando, ou na beira da calçada
	return absf(p.x - FAIXA) < MEIA_FAIXA + 0.3 and p.z < GUIA + 0.45 and p.z > GUIA_DE_LA - 0.45

func _alguem_na_faixa() -> bool:
	return _na_faixa(sala.lugar) or pedestres.any(func(p: Pessoa) -> bool: return p.visible and _na_faixa(p.position))

func _espera_carro(p: Pessoa) -> bool: # na beira, espera passar quem já não consegue parar
	var na_beira := _na_faixa(p.position) and (p.position.z > GUIA or p.position.z < GUIA_DE_LA)
	return na_beira and carros.any(func(c: Carro) -> bool:
		var d: float = (FAIXA - c.position.x) * MAOS[c.mao][1]
		return d > -MEIA_FAIXA - c.meio - 0.3 and d < MEIA_FAIXA + c.meio + c.vel * c.vel / FREIO)

# ---------- gente
func _por_pedestres() -> void:
	for d: Array in PEDESTRES:
		var p := Pessoa.new({"id": d[0], "andar": {"vel": d[1]}})
		add_child(p)
		pedestres.append(p)
		p.set_meta("em", randi() % DESTINOS.size())
		p.chegou.connect(_passear.bind(p))
		_passear(p)
		p.atraso = 0.0
		_adiantar(p, randf_range(0.0, 45.0)) # a rua já começa com gente no caminho

func _adiantar(p: Pessoa, metros: float) -> void: # anda pela rota de uma vez, sem sair dela nem pisar na pista
	while p._rota.size() > 1:
		var alvo := p._rota[0]
		var falta := p.position.distance_to(alvo)
		if _na_faixa(alvo) or absf(alvo.x - FAIXA) < MEIA_FAIXA:
			metros = minf(metros, falta - 1.5) # daqui se atravessa: chega andando, para olhar os carros
		if metros < falta:
			p.position = p.position.move_toward(alvo, maxf(metros, 0.0))
			return
		metros -= falta
		p.position = alvo
		p._rota.remove_at(0)

func _passear(p: Pessoa) -> void: # escolhe outro lugar e vai, atravessando só na faixa
	var de: int = p.get_meta("em")
	var para := (de + 1 + randi() % (DESTINOS.size() - 1)) % DESTINOS.size()
	p.set_meta("em", para)
	var a: Array = DESTINOS[de]
	var b: Array = DESTINOS[para]
	var lado := randf_range(-0.45, 0.25) # cada um anda numa linha, sem encostar nos pilares do hospital
	var pontos := PackedVector3Array([Vector3(a[0], 0, CALCADAS[a[2]] + lado)])
	if a[2] != b[2]:
		var x := FAIXA + randf_range(-1.0, 1.0)
		pontos.append(Vector3(x, 0, CALCADAS[a[2]] + lado))
		pontos.append(Vector3(x, 0, CALCADAS[b[2]] + lado))
	pontos.append(Vector3(b[0], 0, CALCADAS[b[2]] + lado))
	pontos.append(Vector3(b[0], 0, b[1]))
	if a[1] == FarmaciaCentral.ATENDE: # sai de onde estava, no balcão
		pontos.insert(0, _porta_da_central(a[0] + lado * 0.6))
		pontos[1].x = a[0] + lado * 0.6
		if not FarmaciaCentral.dentro(p.position): # a rua acabou de ser montada, e a pessoa ainda não tem lugar
			p.position = Vector3(a[0] + randf_range(-1.5, 1.5), 0, a[1])
	else:
		p.position = Vector3(a[0], 0, a[1])
	if b[1] == FarmaciaCentral.ATENDE:
		var onde := pontos.size()
		pontos[onde - 2].x = b[0] + lado * 0.6
		pontos[onde - 1].x = b[0] + randf_range(-1.5, 1.5)
		pontos.insert(onde - 1, _porta_da_central(b[0] + lado * 0.6, -1.0))
		pontos.insert(onde - 1, _porta_da_central(b[0] + lado * 0.6, 0.4))
	_sair(p, pontos, randf_range(1.0, 7.0))

func _sair(p: Pessoa, pontos: PackedVector3Array, espera: float) -> void:
	p.atraso = espera
	p._fase = 0.0
	p.ir(pontos)

static func _porta_da_central(x: float, z := -0.6) -> Vector3:
	return Vector3(x, 0, FarmaciaCentral.FRENTE + z)

func receber(p: Pessoa) -> void: # um paciente da UBS que vai comprar remédio do outro lado
	p.reparent(self)
	pedestres.append(p)
	var x := FAIXA + randf_range(-0.8, 0.8)
	var b := FarmaciaCentral.PORTA
	p.set_meta("rumo", "comprar")
	p.chegou.connect(_comprou.bind(p))
	_sair(p, PackedVector3Array([Vector3(x, 0, CALCADAS[0]), Vector3(x, 0, CALCADAS[1]), Vector3(b, 0, CALCADAS[1]), _porta_da_central(b, 0.4), _porta_da_central(b, -1.0), Vector3(b + randf_range(-1.2, 1.2), 0, FarmaciaCentral.ATENDE)]), 0.0)

func _comprou(p: Pessoa) -> void:
	if p.get_meta("rumo") == "comprar":
		p.set_meta("rumo", "embora")
		var b := FarmaciaCentral.PORTA
		_sair(p, PackedVector3Array([_porta_da_central(b, -1.0), _porta_da_central(b, 0.4), Vector3(b, 0, CALCADAS[1]), Vector3(-50.0, 0, CALCADAS[1])]), 5.0)
	else:
		pedestres.erase(p)
		p.queue_free()

# ---------- o céu e a hora
func _ceu() -> void:
	_sol = DirectionalLight3D.new()
	_sol.light_cull_mask = CAMADA
	_sol.rotation_degrees = Vector3(-48, -28, 0)
	_sol.shadow_enabled = true
	_sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sol.directional_shadow_max_distance = 40.0
	add_child(_sol)
	var volta := DirectionalLight3D.new() # claridade nas fachadas que o sol não pega
	volta.light_cull_mask = CAMADA
	volta.rotation_degrees = Vector3(-25, 160, 0)
	volta.light_energy = 0.3
	add_child(volta)
	for i in 9:
		var n := sala.quadro("rua/nuvem", Vector2(16, 6), Vector3(-80 + i * 20, 24 + (i * 7) % 11, -60 if i % 3 else 45), Vector3.ZERO, Vector2.ONE, self)
		n.layers = CAMADA
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := n.material_override as StandardMaterial3D
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		m.disable_fog = true
		_nuvens.append(n)
	var e := sala.ambiente
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_depth_begin = 26.0
	e.fog_depth_end = 58.0
	e.fog_density = 1.0
	_hora()

func _hora() -> void: # de manhã claro, no fim da tarde alaranjado
	var tarde := smoothstep(930.0, 1080.0, agenda.minuto)
	var ceu := Color("a9dcee").lerp(Color("f0b890"), tarde)
	sala.ambiente.background_color = ceu
	sala.ambiente.fog_light_color = ceu
	_sol.light_color = Color("fff3da").lerp(Color("ffb878"), tarde)
	_sol.light_energy = lerpf(0.55, 0.45, tarde)

# ---------- o que não se mexe
func _chao() -> void:
	var largo := LONGE * 2.0 + 10.0
	var pista := GUIA - GUIA_DE_LA
	sala.quadro("rua/asfalto", Vector2(largo, pista), Vector3(0, -DESNIVEL, (GUIA + GUIA_DE_LA) / 2.0), Vector3(-90, 0, 0), Vector2(largo, pista) / 2.0, self)
	for c: Array in [[FACHADA + 0.02, GUIA], [GUIA_DE_LA, FACHADA_DE_LA]]:
		sala.quadro("rua/calcada", Vector2(largo, c[0] - c[1]), Vector3(0, 0, (c[0] + c[1]) / 2.0), Vector3(-90, 0, 0), Vector2(largo, c[0] - c[1]) / 1.6, self)
	for z: float in [GUIA - 0.07, GUIA_DE_LA + 0.07]:
		sala.caixa(Vector3(largo, DESNIVEL, 0.14), Vector3(0, -DESNIVEL / 2.0 + 0.004, z), "c9d0d6", self)
	var meio := (GUIA + GUIA_DE_LA) / 2.0
	for i in range(-17, 18):
		if absf(i * 4.0 - FAIXA) > 3.0:
			_tinta(Vector2(2.0, 0.14), Vector2(i * 4.0, meio), "f2c14e")
	for i in 7: # a faixa de pedestres
		_tinta(Vector2(MEIA_FAIXA * 2.0, 0.48), Vector2(FAIXA, GUIA - 0.62 - i * 0.88), "f7f7f2")
	for m: Array in MAOS:
		_tinta(Vector2(0.3, 2.8), Vector2(FAIXA - (MEIA_FAIXA + 0.6) * m[1], m[0]), "f7f7f2")

func _tinta(tam: Vector2, onde: Vector2, cor: String) -> void:
	var q := sala.quadro("", tam, Vector3(onde.x, -DESNIVEL + 0.012, onde.y), Vector3(-90, 0, 0), Vector2.ONE, self)
	(q.material_override as StandardMaterial3D).albedo_color = Color(cor)

func _montar() -> void:
	_frente_da_ubs()
	# do outro lado
	_predio(-24.0, -7.0, 3, "f7f7f2", 1)
	_porta_de_rua("Hospital Municipal", "porta_hospital", -15.5, 6.0, "letreiro_hospital", Vector2(8.0, 0.8), 3.5, 2.14) # na beira da marquise
	sala.caixa(Vector3(8.0, 0.2, 2.2), Vector3(-15.5, 3.02, FACHADA_DE_LA + 1.0), "d1495b", self) # marquise
	for x: float in [-19.2, -11.8]:
		sala.cilindro(0.09, 3.0, Vector3(x, 1.5, FACHADA_DE_LA + 1.9), "dfe6ea", self)
		_obstaculos.append(Rect2(x - 0.1, FACHADA_DE_LA + 1.8, 0.2, 0.2))
	_frente_da_central()
	for giro: float in [90.0, -90.0]: # a cruz que se vê de longe, andando na calçada
		sala.quadro("rua/cruz", Vector2(0.8, 0.8), Vector3(3.8 + signf(giro) * 0.02, 2.75, FACHADA_DE_LA + 0.6), Vector3(0, giro, 0), Vector2.ONE, self)
	_loja(4.5, 11.5, "d99a62", 1)
	_porta_de_rua("Padaria", "vitrine_padaria", 8.0, 7.0, "letreiro_padaria", Vector2(3.6, 0.8), 3.6)
	for v: Vector2 in [Vector2(-7.0, -5.0), Vector2(4.0, 4.5)]: # muros entre os prédios
		sala.caixa(Vector3(v.y - v.x, 2.2, 0.2), Vector3((v.x + v.y) / 2.0, 1.1, FACHADA_DE_LA - 0.15), "c96f4a", self)
	_casa(12.0, "8fcbbd", 1)
	_casa(18.5, "e58fa0", 1)
	# vizinhos da UBS
	_casa(2.6, "f2c14e", 0)
	_casa(9.0, "dfe6ea", 0)
	_casa(-21.3, "e0a77d", 0)
	_predio(-25.2, -21.6, 2, "93c866", 0)
	# o resto da cidade, por enquanto só cenário
	var cores := ["ddd5c2", "c9d0d6", "e0a77d", "8fcbbd", "f0ead8"]
	for lado in 2:
		for i in 4:
			var alto := 2 + (i * 2 + lado) % 4
			_predio(25.0 + i * 12.5, 36.5 + i * 12.5, alto, cores[(i + lado) % 5], lado)
			_predio(-37.0 - i * 12.5, -25.2 - i * 12.5, 2 + (i + lado * 2 + 1) % 4, cores[(i + lado + 2) % 5], lado)
	_predio(15.4, 24.6, 2, "ddd5c2", 0)

func _z(lado: int) -> float:
	return FACHADA_DE_LA if lado else FACHADA

func _bloco(x0: float, x1: float, alto: float, cor: String, lado: int) -> void: # o volume, com o fundo para longe da rua
	sala.caixa(Vector3(x1 - x0, alto, 7.0), Vector3((x0 + x1) / 2.0, alto / 2.0, _z(lado) + (-3.52 if lado else 3.52)), cor, self)
	sala.caixa(Vector3(x1 - x0 + 0.2, 0.2, 7.2), Vector3((x0 + x1) / 2.0, alto + 0.1, _z(lado) + (-3.52 if lado else 3.52)), "98a3b3", self)

func _frente(tex: String, tam: Vector2, x: float, y: float, lado: int, rep := Vector2.ONE, folga := 0.0) -> MeshInstance3D:
	return sala.quadro("rua/" + tex, tam, Vector3(x, y, _z(lado) + (folga if lado else -folga)), Vector3(0, 0 if lado else 180, 0), rep, self)

func _predio(x0: float, x1: float, andares: int, cor: String, lado: int) -> void:
	_bloco(x0, x1, andares * 3.0, cor, lado)
	var q := _frente("andar", Vector2(x1 - x0, andares * 3.0), (x0 + x1) / 2.0, andares * 1.5, lado, Vector2(roundf((x1 - x0) / 3.0), andares))
	(q.material_override as StandardMaterial3D).albedo_color = Color(cor)

func _loja(x0: float, x1: float, cor: String, lado: int) -> void:
	_bloco(x0, x1, 4.3, cor, lado)

func _casa(x0: float, cor: String, lado: int) -> void:
	_bloco(x0, x0 + 6.0, 3.0, cor, lado)
	var q := _frente("casa", Vector2(6.0, 3.0), x0 + 3.0, 1.5, lado)
	(q.material_override as StandardMaterial3D).albedo_color = Color(cor)
	var telhado := PrismMesh.new()
	telhado.size = Vector3(7.4, 1.5, 6.6)
	sala._malha(telhado, sala._mat("", Color("c96f4a"), Vector2.ONE), Vector3(x0 + 3.0, 3.85, _z(lado) + (-3.52 if lado else 3.52)), Vector3(0, 90, 0), self)

func _porta_de_rua(nome: String, tex: String, x: float, largo: float, letreiro: String, tam: Vector2, y: float, frente := 0.06) -> void: # do lado de lá
	var f := _frente(tex, Vector2(largo, 3.0), x, 1.5, 1, Vector2.ONE, 0.03)
	var l := _frente(letreiro, tam, x, y, 1, Vector2.ONE, frente)
	(l.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sala.util(nome, Vector3(largo, 3.0, 0.2), Vector3(x, 1.5, FACHADA_DE_LA), [f], Vector3.ZERO, self, 4.0)

func _frente_da_central() -> void: # a casca; por dentro quem monta é a FarmaciaCentral
	var meio := (FarmaciaCentral.X0 + FarmaciaCentral.X1) / 2.0
	for x: float in [FarmaciaCentral.X0 - 0.06, FarmaciaCentral.X1 + 0.06]:
		sala.caixa(Vector3(0.1, 3.0, 7.0), Vector3(x, 1.5, FarmaciaCentral.FRENTE - 3.52), "dfe6ea", self)
	sala.caixa(Vector3(9.0, 3.0, 0.1), Vector3(meio, 1.5, FarmaciaCentral.FRENTE - 7.0), "dfe6ea", self)
	sala.caixa(Vector3(9.0, 1.3, 7.0), Vector3(meio, 3.66, FarmaciaCentral.FRENTE - 3.52), "dfe6ea", self)
	sala.caixa(Vector3(9.2, 0.2, 7.2), Vector3(meio, 4.4, FarmaciaCentral.FRENTE - 3.52), "98a3b3", self)
	Unidade.vidro(_frente("frente_farmacia", Vector2(9.0, 3.0), meio, 1.5, 1))
	var l := _frente("letreiro_farmacia", Vector2(7.0, 0.84), meio, 3.6, 1, Vector2.ONE, 0.06)
	(l.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func _frente_da_ubs() -> void:
	const ALTO := 3.6
	var x0 := Unidade.FARMACIA.position.x - 0.2
	var x1 := Unidade.X1 + 0.2
	var e := Unidade.ENTRADA.x
	var z := FACHADA + 0.06
	var j := Unidade.JANELA
	var vaos := [[e - 1.0, e + 1.0, 0.0, 2.1]] # começo, fim, peitoril e altura
	for x: float in Unidade.JANELAS:
		vaos.append([x + j.position.x, x + j.end.x, j.position.y, j.end.y])
	vaos.sort()
	var pecas := [] # começo, fim, de que altura até qual
	var ate := x0
	for v: Array in vaos:
		pecas.append_array([[ate, v[0], 0.0, ALTO], [v[0], v[1], 0.0, v[2]], [v[0], v[1], v[3], ALTO]])
		ate = v[1]
	pecas.append([ate, x1, 0.0, ALTO])
	for p: Array in pecas:
		if p[3] > p[2]:
			sala.caixa(Vector3(p[1] - p[0], p[3] - p[2], 0.12), Vector3((p[0] + p[1]) / 2.0, (p[2] + p[3]) / 2.0, z), "f0ead8", self)
	for p: Array in [[x0, e - 1.0], [e + 1.0, x1]]:
		sala.caixa(Vector3(p[1] - p[0], 0.8, 0.03), Vector3((p[0] + p[1]) / 2.0, 0.4, FACHADA - 0.01), "6fb3a8", self)
		sala.util("parede da frente %d" % p[0], Vector3(p[1] - p[0], ALTO, 0.06), Vector3((p[0] + p[1]) / 2.0, ALTO / 2.0, z), [], Vector3.ZERO, self)
	for x: float in [x0, x1]:
		sala.caixa(Vector3(0.12, ALTO, 8.0), Vector3(x, ALTO / 2.0, FACHADA + 4.0), "f0ead8", self)
	sala.caixa(Vector3(x1 - x0, 0.15, 8.0), Vector3((x0 + x1) / 2.0, ALTO - 0.4, FACHADA + 4.05), "98a3b3", self)
	sala.caixa(Vector3(3.0, 0.14, 1.3), Vector3(e, 2.3, FACHADA - 0.6), "3a9c96", self) # marquise
	var l := _frente("letreiro_ubs", Vector2(7.2, 0.68), e, 3.0, 0, Vector2.ONE, 0.04)
	(l.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func _mobiliar() -> void:
	for x: float in [-23.0, -9.5, 3.5, 13.0]:
		_arvore(x, GUIA + 0.55)
	for x: float in [-26.0, -8.5, 6.5, 17.5]:
		_arvore(x, GUIA_DE_LA - 0.55)
	for x: float in [-29.0, -13.0, 7.5, 24.0]:
		_poste(x)
	for x: float in [-6.8, 0.4]: # bancos
		sala.caixa(Vector3(1.6, 0.08, 0.42), Vector3(x, 0.45, GUIA + 0.6), "b9784a", self)
		for d: float in [-0.6, 0.6]:
			sala.caixa(Vector3(0.08, 0.42, 0.36), Vector3(x + d, 0.21, GUIA + 0.6), "6a7590", self)
		_obstaculos.append(Rect2(x - 0.8, GUIA + 0.38, 1.6, 0.44))
	for x: float in [ANDA_DE - 0.1, ANDA_ATE + 0.1]: # onde a cidade acaba, por enquanto
		for z: float in [(FACHADA + GUIA) / 2.0, (GUIA_DE_LA + FACHADA_DE_LA) / 2.0]:
			for giro: float in [90.0, -90.0]:
				sala.quadro("rua/zebrado", Vector2(2.8, 0.45), Vector3(x + signf(giro) * 0.03, 0.85, z), Vector3(0, giro, 0), Vector2(2, 1), self)
			for d: float in [-1.2, 1.2]:
				sala.caixa(Vector3(0.05, 1.05, 0.08), Vector3(x, 0.52, z + d), "d1933f", self)
			sala.util("Obras", Vector3(0.1, 1.4, 2.9), Vector3(x, 0.7, z), [], Vector3.ZERO, self, 3.0)

func _arvore(x: float, z: float) -> void:
	sala.cilindro(0.13, 2.2, Vector3(x, 1.1, z), "6d4032", self)
	sala.caixa(Vector3(0.8, 0.03, 0.8), Vector3(x, 0.01, z), "6d4032", self)
	for b: Array in [[Vector3(0, 2.9, 0), 1.0, "3f7a4c"], [Vector3(0.45, 3.4, 0.2), 0.75, "5fa455"], [Vector3(-0.45, 3.3, -0.1), 0.7, "5fa455"]]:
		var e := SphereMesh.new()
		e.radius = b[1]
		e.height = b[1] * 1.7
		e.radial_segments = 8
		e.rings = 5
		sala._malha(e, sala._mat("", Color(b[2]), Vector2.ONE), Vector3(x, 0, z) + b[0], Vector3.ZERO, self)
	_obstaculos.append(Rect2(x - 0.14, z - 0.14, 0.28, 0.28))

func _poste(x: float) -> void:
	var z := GUIA + 0.3
	sala.cilindro(0.07, 5.0, Vector3(x, 2.5, z), "6a7590", self)
	sala.caixa(Vector3(0.08, 0.08, 1.6), Vector3(x, 5.0, z - 0.75), "6a7590", self)
	sala.caixa(Vector3(0.24, 0.1, 0.6), Vector3(x, 4.94, z - 1.4), "f7f7f2", self)
	_obstaculos.append(Rect2(x - 0.08, z - 0.08, 0.16, 0.16))

func _por_carros() -> void:
	var cores := ["d1495b", "f7f7f2", "4f86c6", "f2c14e", "3d3a55", "5fa455"]
	for i in 6:
		var c := _carro(cores[i], i == 1)
		c.mao = i % 2
		c.quer = 6.0 + (i * 5) % 4 * 0.6
		c.vel = c.quer
		c.position = Vector3(-60.0 + i * 22.0 + randf() * 6.0, -DESNIVEL, MAOS[c.mao][0])
		if MAOS[c.mao][1] < 0:
			c.rotation.y = PI
		carros.append(c)

func _carro(cor: String, ambulancia := false) -> Carro: # de frente para +x
	var c := Carro.new()
	add_child(c)
	if ambulancia:
		c.meio = 2.4
		sala.caixa(Vector3(4.8, 0.7, 1.75), Vector3(0, 0.7, 0), cor, c)
		sala.caixa(Vector3(3.3, 1.1, 1.75), Vector3(-0.75, 1.55, 0), cor, c)
		_cabine(Vector3(1.55, 1.42, 0), Vector3(1.5, 0.75, 1.65), c)
		sala.caixa(Vector3(4.82, 0.2, 1.78), Vector3(0, 0.95, 0), "d1495b", c)
		sala.caixa(Vector3(0.3, 0.16, 1.0), Vector3(0.6, 2.18, 0), "d1495b", c)
		for z: float in [-0.885, 0.885]: # cruz dos dois lados
			sala.caixa(Vector3(0.6, 0.2, 0.02), Vector3(-0.8, 1.6, z), "d1495b", c)
			sala.caixa(Vector3(0.2, 0.6, 0.02), Vector3(-0.8, 1.6, z), "d1495b", c)
	else:
		sala.caixa(Vector3(3.9, 0.55, 1.6), Vector3(0, 0.55, 0), cor, c)
		_cabine(Vector3(-0.25, 1.1, 0), Vector3(2.3, 0.55, 1.45), c)
		sala.caixa(Vector3(1.6, 0.06, 1.05), Vector3(-0.25, 1.4, 0), cor, c)
	for x: float in [-c.meio + 0.75, c.meio - 0.75]:
		for z: float in [-0.72, 0.72]:
			for r: Array in [[0.32, 0.24, "2a2438"], [0.16, 0.26, "c9d0d6"]]:
				sala.cilindro(r[0], r[1], Vector3(x, 0.32, z), r[2], c).rotation_degrees.x = 90
	for z: float in [-0.58, 0.58]:
		sala.caixa(Vector3(0.06, 0.16, 0.3), Vector3(c.meio, 0.65, z), "fbf7ea", c)
		sala.caixa(Vector3(0.06, 0.16, 0.3), Vector3(-c.meio, 0.65, z), "a3344e", c)
	return c

func _cabine(onde: Vector3, tam: Vector3, pai: Node3D) -> void: # vidros, mais estreitos em cima
	var eixo := Node3D.new()
	eixo.position = onde
	eixo.scale = tam
	pai.add_child(eixo)
	var m := CylinderMesh.new()
	m.bottom_radius = sqrt(0.5)
	m.top_radius = sqrt(0.5) * 0.72
	m.height = 1.0
	m.radial_segments = 4
	m.rings = 1
	sala._malha(m, sala._mat("", Color("1f3a4d"), Vector2.ONE), Vector3.ZERO, Vector3(0, 45, 0), eixo)
