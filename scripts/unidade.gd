class_name Unidade
extends Node3D
# A UBS em volta do consultório 1: sala de espera, recepção, farmácia e entrada, no mesmo espaço 3D da Sala.
# O consultório fica do lado z > -2,8. Daqui se entra nele andando.

const X0 := -11.5
const X1 := 2.0
const Z0 := -10.8 # parede da rua
const Z1 := -2.95 # parede das portas
const ALTO := 2.6
const CAMADA := 2 # as luzes daqui não entram no consultório, nem as de lá saem
const ENTRADA := Vector3(-3.2, 0, -10.3)
const RUA := Vector3(-3.2, 0, -11.6)
const CAIXA_DO_BALCAO := Rect2(-0.25, -9.3, 2.25, 3.2)
const FILEIRAS := [-5.6, -7.0, -8.4]
const LUGARES_POR_FILEIRA := 5
const MALHA := 0.15
const AVISOS := {
	"Consultório 2": "Trancado. Ainda não há ninguém atendendo aqui.",
	"Enfermagem": "A sala de enfermagem ainda está em montagem.",
	"Vacinas": "A sala de vacinas ainda está em montagem.",
	"Farmácia": "O guichê da farmácia ainda não abriu.",
	"Banheiro": "Ocupado.",
}
const PORTAS := {"Consultório 1": [-1.2, "consultorio_1"], "Consultório 2": [-4.3, "consultorio_2"], "Enfermagem": [-7.0, "enfermagem"], "Vacinas": [-9.7, "vacinas"]}

var agenda: Agenda
var sala: Sala
var esperando := {} # id: Pessoa
var saindo := [] # quem já foi atendido e está indo embora
var chamada: Pessoa # a caminho da cadeira do consultório
var com_ela: Pessoa # quem vai junto e fica de pé: a criança que veio com alguém
var _acompanhantes := {} # id de quem se consulta: quem veio junto, na cadeira ao lado
var _cadeiras := {} # id: número da cadeira
var _obstaculos: Array[Rect2] = [CAIXA_DO_BALCAO]
var _malha: AStarGrid2D
var _luzes := []
var _folhas := []
var _vidros := []
var _ponteiros := []
var _recepcao: Pessoa
var _abertura := 0.0 # da porta da rua

func _ready() -> void:
	_estrutura()
	_recepcionar()
	_sala_de_espera()
	_farmacia()
	_iluminar()
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		m.layers = CAMADA
	atualizar(true)

# ---------- quem está aqui
func atualizar(ja := false) -> void: # ja: sem mostrar a chegada
	var ids := agenda.esperando().map(func(v: Dictionary) -> String: return v.id) if agenda.aberta else []
	for id: String in esperando.keys():
		if id not in ids:
			esperando[id].queue_free()
			esperando.erase(id)
			_cadeiras.erase(id)
			if _acompanhantes.has(id):
				_acompanhantes[id].queue_free()
				_acompanhantes.erase(id)
				_cadeiras.erase(id + "+")
			sala.tirar_util("@" + id)
	var fila := 0
	for v: Dictionary in agenda.esperando() if agenda.aberta else []:
		if esperando.has(v.id):
			continue
		var caso: Dictionary = agenda.abrir(v).caso
		var p := Pessoa.new(caso)
		esperando[v.id] = p
		var n := _cadeira_livre(v.id, caso.has("acompanhante"))
		_cadeiras[v.id] = n
		var chegam := [[p, n]]
		if caso.has("acompanhante"):
			_acompanhantes[v.id] = Pessoa.new(caso.acompanhante)
			var m := n + 1 if n % LUGARES_POR_FILEIRA < LUGARES_POR_FILEIRA - 1 and n + 1 not in _cadeiras.values() else _cadeira_livre(v.id)
			_cadeiras[v.id + "+"] = m
			chegam.append([_acompanhantes[v.id], m])
		for c: Array in chegam:
			add_child(c[0])
			if ja or sala.lugar.z > Z1:
				c[0].sentar_ja(cadeira(c[1]))
			else:
				c[0].position = RUA
				c[0].atraso = fila * 1.6 # quem chega junto entra um de cada vez
				fila += 1
				c[0].ir(rota(ENTRADA, frente_da(c[1])), cadeira(c[1]))
		sala.util("@" + v.id, Vector3(0.5, 1.3, 0.5), Vector3(0, 0.75, 0), [], Vector3.ZERO, p)

func _cadeira_livre(id: String, duas := false) -> int: # duas: de preferência com a seguinte livre, na mesma fileira
	var total := FILEIRAS.size() * LUGARES_POR_FILEIRA
	var n := posmod(hash(id), total)
	for i in total if duas else 0:
		var m := (n + i) % total
		if m not in _cadeiras.values() and m % LUGARES_POR_FILEIRA < LUGARES_POR_FILEIRA - 1 and m + 1 not in _cadeiras.values():
			return m
	while n in _cadeiras.values():
		n = (n + 4) % total
	return n

func cadeira(n: int) -> Transform3D: # de frente para a recepção
	return Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(FILEIRAS[n / LUGARES_POR_FILEIRA], 0, -5.9 - 0.56 * (n % LUGARES_POR_FILEIRA)))

func frente_da(n: int) -> Vector3:
	return cadeira(n).origin + Vector3(0.5, 0, 0)

func chamar(id: String) -> void: # levanta e vai para a cadeira do consultório
	var quem: Pessoa = esperando[id]
	esperando.erase(id)
	_cadeiras.erase(id)
	sala.tirar_util("@" + id)
	if _acompanhantes.has(id):
		com_ela = quem
		com_ela.ir(rota(_de_pe(com_ela), Sala.JUNTO))
		com_ela.atraso = 0.8
		quem = _acompanhantes[id]
		_acompanhantes.erase(id)
		_cadeiras.erase(id + "+")
	chamada = quem
	chamada.ir(rota(_de_pe(chamada), Sala.AO_LADO), Transform3D(Basis(), Sala.ASSENTO))

func _de_pe(p: Pessoa) -> Vector3: # onde fica ao se levantar
	return p.position + (p.transform.basis.z * 0.5 if p.sentada > 0.5 else Vector3.ZERO)

func chegaram() -> bool: # cada um no seu lugar, no consultório
	return chamada != null and chamada.sentada >= 1.0 and chamada.fazendo == Pessoa.PARADA and chamada.position.z > Z1 \
		and (com_ela == null or com_ela.fazendo == Pessoa.PARADA)

func recolher() -> void: # já está sentada: daqui em diante quem a mostra é a Sala
	if chamada:
		chamada.queue_free()
		chamada = null
	if com_ela:
		com_ela.queue_free()
		com_ela = null

func despedir(caso: Dictionary) -> void: # levanta da cadeira do consultório e vai para a rua
	if caso.has("acompanhante"):
		var junto := Pessoa.new(caso)
		add_child(junto)
		junto.position = Sala.JUNTO
		_ir_embora(junto, Sala.JUNTO)
	var p := Pessoa.new(caso.get("acompanhante", caso))
	add_child(p)
	p.sentar_ja(Transform3D(Basis(), Sala.ASSENTO))
	_ir_embora(p, Sala.AO_LADO)

func _ir_embora(p: Pessoa, de: Vector3) -> void:
	var r := rota(de, ENTRADA)
	r.append(RUA)
	p.ir(r)
	p.chegou.connect(func() -> void:
		saindo.erase(p)
		p.queue_free())
	saindo.append(p)

func alguem_passa() -> bool: # a porta do consultório fica aberta até a pessoa entrar ou sair
	return chamada != null or saindo.any(func(p: Pessoa) -> bool: return p.position.z > Z1 - 0.6)

func _process(delta: float) -> void:
	visible = sala.fora() or sala.folha.rotation.y > 0.01 # com a porta fechada, não há o que desenhar daqui
	if agenda.aberta and agenda.esperando().size() != esperando.size():
		atualizar()
	var todos: Array = esperando.values() + _acompanhantes.values() + saindo + [chamada, com_ela].filter(func(p: Pessoa) -> bool: return p != null)
	for p: Pessoa in todos:
		if not _barrada(p):
			p.passar(delta)
		p.mostrar(sala.cam)
	_recepcao.passar(delta)
	_recepcao.mostrar(sala.cam)
	var na_entrada := agenda.aberta and (todos.any(func(p: Pessoa) -> bool: return p.position.z < -9.6) or (sala.lugar.z < -9.2 and absf(sala.lugar.x - ENTRADA.x) < 1.6))
	_abertura = move_toward(_abertura, 1.0 if na_entrada else 0.0, delta * 2.0)
	for i in 2:
		_folhas[i].position.x = ENTRADA.x + (0.5 + 0.85 * _abertura) * (1 if i else -1)
	for l: Array in _luzes:
		l[0].light_energy = move_toward(l[0].light_energy, l[1] if agenda.aberta else l[1] * 0.25, delta)
	_ponteiros[0].rotation.z = -fmod(agenda.minuto, 720.0) / 720.0 * TAU
	_ponteiros[1].rotation.z = -fmod(agenda.minuto, 60.0) / 60.0 * TAU

func _barrada(p: Pessoa) -> bool: # o médico está bem na frente: espera ele sair, mas não para sempre
	if p.fazendo != Pessoa.ANDA:
		return false
	var d := (sala.lugar - p.position) * Vector3(1, 0, 1)
	if d.length() < 0.62 and d.normalized().dot(p.transform.basis.z) > 0.55 and p.get_meta("esperou", 0.0) < 2.0:
		p.set_meta("esperou", p.get_meta("esperou", 0.0) + get_process_delta_time())
		return true
	if d.length() > 1.2:
		p.set_meta("esperou", 0.0)
	return false

# ---------- por onde se anda
func livre(p: Vector3, folga := Sala.LARGURA) -> bool:
	if p.x < X0 + folga or p.x > X1 - folga or p.z < Z0 + folga or p.z > Z1 - folga:
		return false
	for r: Rect2 in _obstaculos:
		if r.grow(folga).has_point(Vector2(p.x, p.z)):
			return false
	return true

func rota(de: Vector3, ate: Vector3) -> PackedVector3Array: # contorna os móveis e corta as quinas que não precisa fazer
	if _malha == null:
		_malha = AStarGrid2D.new()
		_malha.region = Rect2i(0, 0, ceili((X1 - X0) / MALHA), ceili((1.2 - Z0) / MALHA))
		_malha.cell_size = Vector2(MALHA, MALHA)
		_malha.offset = Vector2(X0, Z0) + Vector2(MALHA, MALHA) / 2.0
		_malha.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_malha.update()
		for x in _malha.region.size.x:
			for z in _malha.region.size.y:
				_malha.set_point_solid(Vector2i(x, z), not _cabe(_malha.get_point_position(Vector2i(x, z))))
	var a := Vector2(de.x, de.z)
	var b := Vector2(ate.x, ate.z)
	var pontos := PackedVector2Array([a])
	pontos.append_array(_malha.get_point_path(_celula(a), _celula(b), true))
	pontos.append(b)
	var saida := PackedVector3Array([de])
	var i := 0
	while i < pontos.size() - 1:
		var j := pontos.size() - 1
		while j > i + 1 and not _reto(pontos[i], pontos[j]):
			j -= 1
		saida.append(Vector3(pontos[j].x, 0, pontos[j].y))
		i = j
	return saida

func _cabe(p: Vector2) -> bool:
	return sala.livre(Vector3(p.x, 0, p.y), true)

func _celula(p: Vector2) -> Vector2i: # a mais próxima em que cabe alguém
	var c := Vector2i((p - Vector2(X0, Z0)) / MALHA)
	var melhor := c
	var menor := INF
	for x in range(c.x - 4, c.x + 5):
		for z in range(c.y - 4, c.y + 5):
			var q := Vector2i(x, z)
			if _malha.is_in_boundsv(q) and not _malha.is_point_solid(q) and p.distance_to(_malha.get_point_position(q)) < menor:
				menor = p.distance_to(_malha.get_point_position(q))
				melhor = q
	return melhor

func _reto(a: Vector2, b: Vector2) -> bool:
	for i in range(1, int(a.distance_to(b) / 0.06)):
		if not _cabe(a.move_toward(b, i * 0.06)):
			return false
	return true

# ---------- o prédio
func _estrutura() -> void:
	var meio := Vector3((X0 + X1) / 2.0, 0, (Z0 + Z1) / 2.0)
	var tam := Vector2(X1 - X0, Z1 - Z0)
	sala.quadro("piso", tam, meio, Vector3(-90, 0, 0), tam / 0.8, self)
	sala.quadro("hall/faixa", Vector2(X1 - X0, 0.8), Vector3(meio.x, 0.004, -4.35), Vector3(-90, 0, 0), Vector2((X1 - X0) / 0.8, 1), self)
	var teto := sala.quadro("", tam, meio + Vector3(0, ALTO, 0), Vector3(90, 0, 0), Vector2.ONE, self)
	(teto.material_override as StandardMaterial3D).albedo_color = Color("ddd5c2")
	sala.parede(Vector3(X1, 0, Z1), Vector3(X0, 0, Z1), [[X1 + 1.65 - 0.9, X1 + 1.65, 2.1]], self) # a porta do consultório é um vão de verdade
	sala.parede(Vector3(X0, 0, Z0), Vector3(X1, 0, Z0), [[ENTRADA.x - 1.0 - X0, ENTRADA.x + 1.0 - X0, 2.1]], self)
	sala.parede(Vector3(X0, 0, Z1), Vector3(X0, 0, Z0), [], self)
	sala.parede(Vector3(X1, 0, Z0), Vector3(X1, 0, Z1), [], self)
	for nome: String in PORTAS:
		var x: float = PORTAS[nome][0]
		_placa(PORTAS[nome][1], Vector3(x, 2.27, Z1 - 0.015), 180)
		if nome != "Consultório 1":
			_porta(nome, Vector3(x, 1.05, Z1 - 0.02), 180)
	_porta("Banheiro", Vector3(X0 + 0.02, 1.05, -4.1), 90)
	_placa("banheiro", Vector3(X0 + 0.015, 2.27, -4.1), 90)
	# paredes que o olhar não atravessa
	for t: Array in [[X0, -1.65], [-0.75, X1]]:
		sala.util("parede %d" % t[0], Vector3(t[1] - t[0], ALTO, 0.08), Vector3((t[0] + t[1]) / 2.0, ALTO / 2.0, -2.87), [], Vector3.ZERO, self)
	# entrada: duas folhas de vidro que correm para os lados
	for i in 2:
		var f := sala.quadro("hall/vidro", Vector2(1.0, 2.1), Vector3(ENTRADA.x - 0.5 + i, 1.05, Z0 - 0.04), Vector3.ZERO, Vector2.ONE, self)
		(f.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_folhas.append(f)
	var la_fora := sala.quadro("janela", Vector2(3.4, 2.4), Vector3(ENTRADA.x, 1.1, Z0 - 0.9), Vector3.ZERO, Vector2.ONE, self)
	(la_fora.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sala.quadro("piso", Vector2(2.0, 1.0), Vector3(ENTRADA.x, 0, Z0 - 0.5), Vector3(-90, 0, 0), Vector2(2.5, 1.25), self)
	sala.util("Saída", Vector3(2.0, 2.1, 0.1), Vector3(ENTRADA.x, 1.05, Z0), _folhas, Vector3.ZERO, self, 3.0)
	sala.caixa(Vector3(1.8, 0.02, 0.9), Vector3(ENTRADA.x, 0.01, Z0 + 0.6), "2b7377", self)
	for x: float in [-6.4, -9.3]:
		var j := sala.quadro("janela", Vector2(1.7, 1.15), Vector3(x, 1.55, Z0 + 0.015), Vector3.ZERO, Vector2.ONE, self)
		(j.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_vidros.append(j)
	for c: Array in [["cartaz_pressao", -2.75, 1.55], ["cartaz_vacina", -8.35, 1.55], ["cartaz_dengue", -5.65, 1.55]]:
		sala.quadro("hall/" + c[0], Vector2(0.65, 0.9), Vector3(c[1], c[2], Z1 - 0.012), Vector3(0, 180, 0), Vector2.ONE, self)
	sala.quadro("hall/mural", Vector2(1.3, 0.8), Vector3(X1 - 0.012, 1.5, -4.9), Vector3(0, -90, 0), Vector2.ONE, self)
	# relógio que anda com o dia
	var r := sala.quadro("hall/relogio", Vector2(0.42, 0.42), Vector3(-2.75, 2.28, Z1 - 0.012), Vector3(0, 180, 0), Vector2.ONE, self)
	for p: Array in [[0.1, 0.022, "2a2438"], [0.15, 0.014, "d1495b"]]:
		var eixo := Node3D.new()
		eixo.position.z = 0.012 + _ponteiros.size() * 0.004
		r.add_child(eixo)
		sala.caixa(Vector3(p[1], p[0], 0.004), Vector3(0, p[0] / 2.0, 0), p[2], eixo)
		_ponteiros.append(eixo)

func _placa(nome: String, onde: Vector3, giro: float) -> void:
	sala.quadro("hall/placa_" + nome, Vector2(1.4, 0.285), onde, Vector3(0, giro, 0), Vector2.ONE, self)

func _porta(nome: String, onde: Vector3, giro: float) -> void:
	var f := sala.quadro("porta", Vector2(0.9, 2.1), onde, Vector3(0, giro, 0), Vector2.ONE, self)
	sala.util(nome, Vector3(0.9, 2.1, 0.08), onde, [f], Vector3(0, giro, 0), self, 2.6)

func _recepcionar() -> void:
	var b := CAIXA_DO_BALCAO
	var z := b.position.y + b.size.y / 2.0
	var frente := sala.quadro("hall/balcao", Vector2(b.size.y, 1.05), Vector3(b.position.x - 0.005, 0.525, z), Vector3(0, -90, 0), Vector2.ONE, self)
	sala.caixa(Vector3(0.5, 1.03, b.size.y), Vector3(b.position.x + 0.25, 0.52, z), "3a9c96", self)
	var tampo := sala.caixa(Vector3(0.68, 0.05, b.size.y + 0.1), Vector3(b.position.x + 0.26, 1.07, z), "d99a62", self)
	for lado: float in [b.position.y + 0.05, b.end.y - 0.05]: # fecha o balcão até a parede
		sala.caixa(Vector3(b.size.x - 0.5, 1.03, 0.1), Vector3(b.position.x + b.size.x / 2.0 + 0.25, 0.52, lado), "3a9c96", self)
		sala.caixa(Vector3(b.size.x - 0.5, 0.05, 0.3), Vector3(b.position.x + b.size.x / 2.0 + 0.25, 1.07, lado), "d99a62", self)
	# computador, papéis e álcool em gel
	sala.caixa(Vector3(0.04, 0.32, 0.5), Vector3(0.05, 1.33, z + 0.75), "c9d0d6", self)
	sala.caixa(Vector3(0.06, 0.12, 0.08), Vector3(0.07, 1.14, z + 0.75), "98a3b3", self)
	sala.caixa(Vector3(0.22, 0.03, 0.3), Vector3(-0.02, 1.11, z - 0.9), "fffdf4", self)
	sala.cilindro(0.04, 0.17, Vector3(-0.1, 1.18, z - 1.25), "8fcbbd", self)
	sala.quadro("hall/prontuarios", Vector2(2.0, 1.2), Vector3(X1 - 0.3, 1.0, z), Vector3(0, -90, 0), Vector2.ONE, self)
	sala.caixa(Vector3(0.28, 1.6, 2.0), Vector3(X1 - 0.15, 0.8, z), "6a7590", self)
	_placa("recepcao", Vector3(X1 - 0.31, 1.78, z), -90)
	var tv := sala.quadro("hall/tv", Vector2(1.25, 0.74), Vector3(X1 - 0.05, 2.17, -5.6), Vector3(0, -90, 0), Vector2.ONE, self)
	(tv.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_recepcao = Pessoa.new({"id": "recepcao"})
	add_child(_recepcao)
	_recepcao.position = Vector3(0.62, 0, z - 0.05)
	_recepcao.rotation.y = -PI / 2.0
	sala.util("Recepção", Vector3(b.size.x, 1.9, b.size.y), Vector3(b.position.x + b.size.x / 2.0, 0.95, z), [frente, tampo], Vector3.ZERO, self, 3.0)
	# totem de senhas
	sala.cilindro(0.2, 0.05, Vector3(-1.5, 0.03, -9.7), "6a7590", self)
	sala.caixa(Vector3(0.1, 1.0, 0.1), Vector3(-1.5, 0.5, -9.7), "98a3b3", self)
	sala.caixa(Vector3(0.12, 0.44, 0.52), Vector3(-1.5, 1.2, -9.7), "3a639f", self)
	var visor := sala.quadro("hall/senha", Vector2(0.45, 0.35), Vector3(-1.565, 1.22, -9.7), Vector3(0, -90, 0), Vector2.ONE, self)
	(visor.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_obstaculos.append(Rect2(-1.7, -9.9, 0.4, 0.4))

func _sala_de_espera() -> void:
	for x: float in FILEIRAS:
		var z := -5.9 - 0.56 * (LUGARES_POR_FILEIRA - 1) / 2.0
		sala.caixa(Vector3(0.06, 0.06, 2.7), Vector3(x - 0.05, 0.36, z), "6a7590", self)
		for lado: float in [-1.0, 1.0]:
			sala.caixa(Vector3(0.4, 0.04, 0.05), Vector3(x - 0.05, 0.02, z + lado), "6a7590", self)
			sala.caixa(Vector3(0.05, 0.34, 0.05), Vector3(x - 0.05, 0.18, z + lado), "6a7590", self)
		for k in LUGARES_POR_FILEIRA:
			var c := Vector3(x, 0, -5.9 - 0.56 * k)
			sala.caixa(Vector3(0.44, 0.05, 0.5), c + Vector3(0, 0.42, 0), "4f86c6", self)
			var encosto := sala.caixa(Vector3(0.05, 0.46, 0.5), c + Vector3(-0.27, 0.7, 0), "4f86c6", self)
			encosto.rotation_degrees.z = 8
			sala.quadro("hall/plastico", Vector2(0.48, 0.42), Vector3(0.027, 0, 0), Vector3(0, 90, 0), Vector2.ONE, encosto)
			sala.quadro("hall/plastico", Vector2(0.48, 0.42), Vector3(-0.027, 0, 0), Vector3(0, -90, 0), Vector2.ONE, encosto)
		_obstaculos.append(Rect2(x - 0.32, -8.42, 0.56, 2.8))
	# cantinho das crianças
	sala.caixa(Vector3(1.5, 0.01, 1.3), Vector3(-10.4, 0.008, -9.7), "7d5a9c", self)
	sala.caixa(Vector3(0.7, 0.04, 0.7), Vector3(-10.4, 0.46, -9.8), "f2c14e", self)
	for d: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		sala.caixa(Vector3(0.05, 0.44, 0.05), Vector3(-10.4 + 0.3 * d.x, 0.22, -9.8 + 0.3 * d.y), "d1933f", self)
	for k: Array in [[Vector3(-10.5, 0.53, -9.7), "d1495b"], [Vector3(-10.3, 0.53, -9.9), "4f86c6"], [Vector3(-9.8, 0.05, -9.3), "5fa455"], [Vector3(-10.42, 0.63, -9.75), "5fa455"]]:
		sala.caixa(Vector3(0.1, 0.1, 0.1), k[0], k[1], self)
	_obstaculos.append(Rect2(-10.78, -10.18, 0.76, 0.76))
	# bebedouro
	sala.caixa(Vector3(0.34, 1.0, 0.34), Vector3(X1 - 0.18, 0.5, -3.9), "dfe6ea", self)
	sala.cilindro(0.13, 0.36, Vector3(X1 - 0.18, 1.19, -3.9), "86b7e6", self)
	sala.caixa(Vector3(0.04, 0.05, 0.12), Vector3(X1 - 0.37, 0.8, -3.9), "4f86c6", self)
	_obstaculos.append(Rect2(X1 - 0.36, -4.08, 0.36, 0.36))
	for v: Vector2 in [Vector2(1.6, -10.2), Vector2(-11.1, -5.4), Vector2(0.2, -3.35)]:
		for giro: float in [0.0, 90.0]:
			var f := sala.quadro("hall/planta", Vector2(0.75, 1.17), Vector3(v.x, 0.585, v.y), Vector3(0, 45 + giro, 0), Vector2.ONE, self)
			var m := f.material_override as StandardMaterial3D
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_obstaculos.append(Rect2(v.x - 0.2, v.y - 0.2, 0.4, 0.4))

func _farmacia() -> void:
	var z := -7.6
	var g := sala.quadro("hall/farmacia", Vector2(3.0, 1.3), Vector3(X0 + 0.02, 1.6, z), Vector3(0, 90, 0), Vector2.ONE, self)
	sala.caixa(Vector3(0.4, 0.06, 3.1), Vector3(X0 + 0.2, 0.96, z), "d99a62", self)
	sala.caixa(Vector3(0.3, 0.92, 3.0), Vector3(X0 + 0.15, 0.46, z), "b9784a", self)
	_placa("farmacia", Vector3(X0 + 0.015, 2.4, z), 90)
	sala.util("Farmácia", Vector3(0.4, 2.2, 3.0), Vector3(X0 + 0.2, 1.1, z), [g], Vector3.ZERO, self, 3.0)
	_obstaculos.append(Rect2(X0, z - 1.55, 0.4, 3.1))

func _iluminar() -> void:
	for x: float in [-1.6, -5.2, -8.9]:
		for z: float in [-4.6, -8.2]:
			var l := sala.quadro("hall/luminaria", Vector2(1.2, 0.3), Vector3(x, ALTO - 0.01, z), Vector3(90, 0, 0), Vector2.ONE, self)
			(l.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var o := OmniLight3D.new()
		o.position = Vector3(x, 2.2, -6.4)
		o.omni_range = 8.0
		o.omni_attenuation = 0.6
		o.light_color = Color("fff6e4")
		o.light_cull_mask = CAMADA
		add_child(o)
		_luzes.append([o, 0.3])
	for lado: float in [-1.0, 1.0]: # claridade geral, que alcança também as paredes
		var geral := DirectionalLight3D.new()
		geral.rotation_degrees = Vector3(-38, 90 * lado + 35, 0)
		geral.light_color = Color("fff8ea")
		geral.light_cull_mask = CAMADA
		add_child(geral)
		_luzes.append([geral, 0.24])
	var sol := SpotLight3D.new() # o dia entrando pela porta da rua
	sol.light_color = Color("ffe2ad")
	sol.spot_range = 9
	sol.spot_angle = 42
	sol.shadow_enabled = true
	sol.light_cull_mask = CAMADA
	add_child(sol)
	sol.look_at_from_position(Vector3(ENTRADA.x + 0.6, 2.5, Z0 + 0.1), Vector3(ENTRADA.x - 1.6, 0, -7.2))
	_luzes.append([sol, 1.7])
	for l: Array in _luzes:
		l[0].light_energy = l[1] if agenda.aberta else l[1] * 0.25
