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
