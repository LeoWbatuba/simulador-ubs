class_name Instrumentos
extends RefCounted
# Modelos 3D do esfigmomanômetro e do estetoscópio, feitos de tubos e peças torneadas.

const METAL := Color("c9d0d6")
const METAL_ESCURO := Color("7d879b")
const BORRACHA := Color("35304a")
const TECIDO := Color("4a74bd")

static func esfigmo() -> Dictionary: # {raiz, malhas}
	var r := Node3D.new()
	var m := []
	# braçadeira enrolada, com a aba solta e o velcro
	var rolo := PackedVector2Array([Vector2(0, -0.085), Vector2(0.044, -0.085), Vector2(0.049, -0.078), Vector2(0.049, 0.078), Vector2(0.044, 0.085), Vector2(0, 0.085)])
	var corpo := _torno(rolo, TECIDO, r, Vector3(0.02, 0.046, -0.09), Vector3(0, 0, 90))
	corpo.scale = Vector3(0.92, 1, 1)
	m.append(corpo)
	var espiral: Array[Vector3] = []
	for i in 26:
		var a := i * 0.62
		var raio := 0.041 - i * 0.0013
		espiral.append(Vector3(0.107, 0.046 + sin(a) * raio * 0.92, -0.09 + cos(a) * raio))
	m.append(_tubo(espiral, 0.0028, Color("7fa3d8"), r))
	m.append(_caixa(Vector3(0.166, 0.007, 0.09), Vector3(0.02, 0.006, -0.025), TECIDO, r))
	m.append(_caixa(Vector3(0.05, 0.004, 0.07), Vector3(0.07, 0.011, -0.02), Color("9db4d6"), r))
	m.append(_caixa(Vector3(0.06, 0.003, 0.036), Vector3(-0.025, 0.0945, -0.09), Color("f7f7f2"), r))
	m.append(_caixa(Vector3(0.042, 0.004, 0.006), Vector3(-0.025, 0.0955, -0.09), Color("d1495b"), r))
	# manômetro: caixa torneada, aro polido e mostrador desenhado
	var mano := Node3D.new()
	mano.position = Vector3(-0.115, 0.02, 0.075)
	mano.rotation_degrees = Vector3(20, 12, 0)
	r.add_child(mano)
	m.append(_torno(PackedVector2Array([Vector2(0, -0.022), Vector2(0.036, -0.02), Vector2(0.053, -0.008), Vector2(0.056, 0.008), Vector2(0.0, 0.008)]), METAL_ESCURO, mano))
	m.append(_torno(PackedVector2Array([Vector2(0.05, 0.007), Vector2(0.057, 0.007), Vector2(0.059, 0.013), Vector2(0.055, 0.018), Vector2(0.05, 0.015), Vector2(0.05, 0.007)]), METAL, mano))
	var face := MeshInstance3D.new()
	var disco := _disco(0.051)
	face.mesh = disco
	face.material_override = _material(Color.WHITE)
	face.material_override.albedo_texture = load("res://arte/mostrador.png")
	face.position.y = 0.011
	mano.add_child(face)
	m.append(face)
	m.append(_torno(PackedVector2Array([Vector2(0, -0.012), Vector2(0.008, -0.012), Vector2(0.008, 0.012), Vector2(0, 0.012)]), METAL, mano, Vector3(0, 0, -0.064), Vector3(90, 0, 0)))
	# pera de borracha com a válvula
	var pera := PackedVector2Array([Vector2(0, -0.058), Vector2(0.012, -0.056), Vector2(0.026, -0.044), Vector2(0.034, -0.022), Vector2(0.034, 0.002), Vector2(0.026, 0.026), Vector2(0.014, 0.044), Vector2(0.011, 0.054), Vector2(0, 0.054)])
	m.append(_torno(pera, BORRACHA, r, Vector3(0.09, 0.034, 0.12), Vector3(90, 0, -28)))
	m.append(_torno(PackedVector2Array([Vector2(0, -0.016), Vector2(0.01, -0.016), Vector2(0.013, -0.004), Vector2(0.013, 0.004), Vector2(0.009, 0.016), Vector2(0, 0.016)]), METAL, r, Vector3(0.057, 0.034, 0.059), Vector3(90, 0, -28)))
	m.append(_torno(PackedVector2Array([Vector2(0, -0.006), Vector2(0.012, -0.006), Vector2(0.012, 0.006), Vector2(0, 0.006)]), METAL, r, Vector3(0.057, 0.054, 0.059)))
	# mangueiras
	m.append(_tubo(_curva([Vector3(-0.02, 0.03, -0.045), Vector3(-0.03, 0.012, 0.0), Vector3(-0.09, 0.012, -0.02), Vector3(-0.126, 0.024, 0.0)]), 0.0065, BORRACHA, r))
	m.append(_tubo(_curva([Vector3(0.05, 0.03, -0.045), Vector3(0.05, 0.012, 0.0), Vector3(0.0, 0.01, 0.045), Vector3(0.015, 0.012, 0.07), Vector3(0.05, 0.03, 0.046)]), 0.0065, BORRACHA, r))
	return {"raiz": r, "malhas": m}

static func estetoscopio() -> Dictionary:
	var r := Node3D.new()
	var m := []
	var tubo := Color("9c2f45")
	# tubo principal, da cabeça até a bifurcação
	m.append(_tubo(_curva([Vector3(0.112, 0.02, 0.085), Vector3(0.06, 0.012, 0.115), Vector3(-0.02, 0.011, 0.1), Vector3(-0.085, 0.011, 0.05), Vector3(-0.06, 0.011, -0.01), Vector3(0.0, 0.011, -0.02)]), 0.009, tubo, r))
	# olivas: dois ramos de borracha e as hastes metálicas
	for lado: float in [-1.0, 1.0]:
		m.append(_tubo(_curva([Vector3(-0.005, 0.012, -0.02), Vector3(0.03, 0.012, -0.02 + lado * 0.012), Vector3(0.06, 0.013, -0.02 + lado * 0.04)]), 0.0075, tubo, r))
		m.append(_tubo(_curva([Vector3(0.055, 0.013, -0.02 + lado * 0.036), Vector3(0.1, 0.015, -0.02 + lado * 0.068), Vector3(0.155, 0.017, -0.02 + lado * 0.06), Vector3(0.178, 0.02, -0.02 + lado * 0.03)]), 0.0048, METAL, r))
		m.append(_torno(PackedVector2Array([Vector2(0, -0.01), Vector2(0.007, -0.008), Vector2(0.01, 0.0), Vector2(0.006, 0.01), Vector2(0, 0.012)]), BORRACHA, r, Vector3(0.183, 0.021, -0.02 + lado * 0.024), Vector3(90, 0, 0)))
	# cabeça: campânula, haste e diafragma voltado para cima
	var cab := Node3D.new()
	cab.position = Vector3(0.14, 0.0, 0.07)
	r.add_child(cab)
	m.append(_torno(PackedVector2Array([Vector2(0, 0), Vector2(0.024, 0), Vector2(0.026, 0.006), Vector2(0.016, 0.012), Vector2(0.016, 0.018), Vector2(0.036, 0.024), Vector2(0.038, 0.032), Vector2(0.0, 0.032)]), METAL, cab))
	m.append(_torno(PackedVector2Array([Vector2(0.03, 0.031), Vector2(0.039, 0.031), Vector2(0.039, 0.036), Vector2(0.03, 0.036)]), BORRACHA, cab))
	m.append(_torno(PackedVector2Array([Vector2(0.031, 0.034), Vector2(0, 0.034)]), Color("eef1f4"), cab))
	return {"raiz": r, "malhas": m}

static func _material(cor: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 0.45 if cor in [METAL, METAL_ESCURO] else 0.85
	mat.metallic_specular = 0.7 if cor in [METAL, METAL_ESCURO] else 0.25
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat

static func _por(malha: Mesh, cor: Color, pai: Node3D, pos := Vector3.ZERO, rot := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malha
	n.material_override = _material(cor)
	n.position = pos
	n.rotation_degrees = rot
	pai.add_child(n)
	return n

static func _caixa(tam: Vector3, pos: Vector3, cor: Color, pai: Node3D) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = tam
	return _por(b, cor, pai, pos)

static func _disco(raio: float) -> Mesh: # voltado para cima, com a textura inteira
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_normal(Vector3.UP)
	for i in 20:
		for a: float in [-1.0, i * TAU / 20, (i + 1) * TAU / 20]:
			var p := Vector2.ZERO if a < 0 else Vector2(cos(a), sin(a))
			s.set_uv(p * 0.5 + Vector2(0.5, 0.5))
			s.add_vertex(Vector3(p.x, 0, p.y) * raio)
	return s.commit()

static func _torno(perfil: PackedVector2Array, cor: Color, pai: Node3D, pos := Vector3.ZERO, rot := Vector3.ZERO) -> MeshInstance3D:
	const LADOS := 18 # gira o perfil (raio, altura) em torno do eixo Y
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in perfil.size() - 1:
		var a := perfil[k]
		var b := perfil[k + 1]
		var n := Vector2(b.y - a.y, a.x - b.x).normalized()
		for i in LADOS:
			for q: Array in [[a, i], [b, i], [b, i + 1], [a, i], [b, i + 1], [a, i + 1]]:
				var ang: float = q[1] * TAU / LADOS
				s.set_normal(Vector3(cos(ang) * n.x, n.y, sin(ang) * n.x))
				s.add_vertex(Vector3(cos(ang) * q[0].x, q[0].y, sin(ang) * q[0].x))
	return _por(s.commit(), cor, pai, pos, rot)

static func _curva(pontos: Array) -> Array[Vector3]: # suaviza com Catmull-Rom
	var saida: Array[Vector3] = []
	for k in pontos.size() - 1:
		for i in 6:
			saida.append(pontos[k].cubic_interpolate(pontos[k + 1], pontos[maxi(k - 1, 0)], pontos[mini(k + 2, pontos.size() - 1)], i / 6.0))
	saida.append(pontos[-1])
	return saida

static func _tubo(pontos: Array[Vector3], raio: float, cor: Color, pai: Node3D) -> MeshInstance3D:
	const LADOS := 8
	var aneis := []
	for i in pontos.size():
		var dir := (pontos[mini(i + 1, pontos.size() - 1)] - pontos[maxi(i - 1, 0)]).normalized()
		var lado := dir.cross(Vector3.RIGHT if absf(dir.y) > 0.9 else Vector3.UP).normalized()
		var cima := lado.cross(dir)
		var anel := []
		for j in LADOS + 1:
			var a := j * TAU / LADOS
			anel.append(lado * cos(a) + cima * sin(a))
		aneis.append(anel)
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in pontos.size() - 1:
		for j in LADOS:
			for q: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
				var n: Vector3 = aneis[q[0]][q[1]]
				s.set_normal(n)
				s.add_vertex(pontos[q[0]] + n * raio)
	return _por(s.commit(), cor, pai)
