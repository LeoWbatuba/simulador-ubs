class_name Corpo
extends RefCounted
# Pernas em volume: o tronco é um desenho plano, mas as coxas precisam sair para a frente quando se olha de cima.

const CONTORNO := Color("2b1b26")

static func pernas(a: Dictionary) -> Node3D:
	var r := Node3D.new()
	var calca := Color(a.calca)
	for lado: float in [-1.0, 1.0]:
		var quadril := Vector3(0.105 * lado, 0.525, 0.02)
		var joelho := Vector3(0.125 * lado, 0.51, 0.37)
		var tornozelo := Vector3(0.115 * lado, 0.12, 0.33)
		_membro(quadril, joelho, 0.078, 0.064, calca, r)
		_bola(joelho, 0.066, calca, r)
		_membro(joelho, tornozelo, 0.062, 0.05, calca, r)
		_membro(tornozelo, tornozelo + Vector3(0, -0.06, 0), 0.034, 0.034, Color(a.pele), r)
		_bola(tornozelo + Vector3(0, -0.075, 0.055), 0.05, Color(a.sapato), r, Vector3(1.0, 0.8, 2.3))
	return r

# As mesmas pernas, com quadril e joelho que dobram, para quem anda.
class Pernas:
	extends Node3D
	const DE_PE := 0.82 # altura do quadril
	const SENTADO := 0.525
	const COXA := 0.35
	const CANELA := 0.385
	var quadris := []
	var joelhos := []

	func _init(a: Dictionary) -> void:
		var calca := Color(a.calca)
		for lado: float in [-1.0, 1.0]:
			var q := Node3D.new()
			q.position = Vector3(0.105 * lado, DE_PE, 0.0)
			add_child(q)
			Corpo._bola(Vector3.ZERO, 0.08, calca, q)
			Corpo._membro(Vector3(0, 0, 0), Vector3(0.01 * lado, -COXA, 0), 0.078, 0.064, calca, q)
			var j := Node3D.new()
			j.position = Vector3(0.01 * lado, -COXA, 0)
			q.add_child(j)
			Corpo._bola(Vector3.ZERO, 0.066, calca, j)
			Corpo._membro(Vector3.ZERO, Vector3(0, -CANELA, 0), 0.062, 0.05, calca, j)
			Corpo._bola(Vector3(0, -CANELA - 0.035, 0.05), 0.05, Color(a.sapato), j, Vector3(1.0, 0.9, 2.2))
			quadris.append(q)
			joelhos.append(j)

	func sentar(quanto: float) -> void: # 0 em pé, 1 sentado
		for i in 2:
			quadris[i].position.y = lerpf(DE_PE, SENTADO, quanto)
			quadris[i].rotation.x = -deg_to_rad(88.0) * quanto
			joelhos[i].rotation.x = deg_to_rad(82.0) * quanto

	func passada(fase: float, amplitude: float, dura := 0.0) -> void: # dura: o quanto o joelho da frente dói e não dobra
		for i in 2:
			var f := fase + PI * i
			quadris[i].rotation.x = -sin(f) * amplitude * (1.0 - 0.45 * dura * i)
			joelhos[i].rotation.x = maxf(cos(f), 0.0) * amplitude * 1.7 * (1.0 - 0.8 * dura * i) + 0.05

static func _membro(de: Vector3, ate: Vector3, r0: float, r1: float, cor: Color, pai: Node3D) -> void:
	var c := CylinderMesh.new()
	c.bottom_radius = r0
	c.top_radius = r1
	c.height = de.distance_to(ate)
	c.radial_segments = 12
	var n := _peca(c, cor, pai)
	n.position = (de + ate) / 2.0
	n.quaternion = Quaternion(Vector3.UP, (ate - de).normalized())

static func _bola(onde: Vector3, raio: float, cor: Color, pai: Node3D, escala := Vector3.ONE) -> void:
	var e := SphereMesh.new()
	e.radius = raio
	e.height = raio * 2.0
	e.radial_segments = 12
	e.rings = 8
	var n := _peca(e, cor, pai)
	n.position = onde
	n.scale = escala

static func _peca(malha: Mesh, cor: Color, pai: Node3D) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = 1.0
	m.metallic_specular = 0.0
	# Contorno escuro, para combinar com o desenho do tronco: a mesma malha um pouco maior, vista por dentro.
	var linha := StandardMaterial3D.new()
	linha.albedo_color = CONTORNO
	linha.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	linha.cull_mode = BaseMaterial3D.CULL_FRONT
	linha.grow = true
	linha.grow_amount = 0.007
	m.next_pass = linha
	var n := MeshInstance3D.new()
	n.mesh = malha
	n.material_override = m
	pai.add_child(n)
	return n
