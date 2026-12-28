class_name Prateleira
extends Node3D
# Estante com caixinhas de remédio em volume. Cada vão é de um remédio e mostra o quanto há dele. A frente dá para +z.

const CORES := ["f7f7f2", "d1495b", "4f86c6", "f2c14e", "3a9c96", "e58fa0", "86b7e6", "93c866", "a07fc0"]
const POR_VAO := 6

var tam: Vector3 # largura, altura e fundura
var colunas: int
var andares: int
var _caixas: MultiMeshInstance3D

static func nova(sala: Sala, pai: Node, tamanho: Vector3, em: Vector2i, onde: Vector3, giro := 0.0, cor := "c9d0d6") -> Prateleira:
	var p := Prateleira.new()
	p.tam = tamanho
	p.colunas = em.x
	p.andares = em.y
	p.position = onde
	p.rotation_degrees.y = giro
	pai.add_child(p)
	sala.caixa(Vector3(tamanho.x, tamanho.y, 0.04), Vector3(0, tamanho.y / 2.0, -tamanho.z / 2.0), "6a7590", p)
	for x: float in [-0.5, 0.5]:
		sala.caixa(Vector3(0.05, tamanho.y, tamanho.z), Vector3(tamanho.x * x, tamanho.y / 2.0, 0), cor, p)
	for a in em.y + 1:
		sala.caixa(Vector3(tamanho.x, 0.04, tamanho.z), Vector3(0, tamanho.y * a / em.y, 0), cor, p)
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.mesh = BoxMesh.new()
	m.instance_count = em.x * em.y * POR_VAO
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 1.0
	mat.metallic_specular = 0.0
	p._caixas = MultiMeshInstance3D.new()
	p._caixas.multimesh = m
	p._caixas.material_override = mat
	p.add_child(p._caixas)
	return p

func encher(cheios: Array) -> void: # de 0 a 1, um por vão, de cima para baixo
	var m := _caixas.multimesh
	var vao := tam.x / colunas
	var alto := tam.y / andares
	for i in colunas * andares:
		var quantas := ceili(clampf(cheios[i], 0.0, 1.0) * POR_VAO) if i < cheios.size() else 0
		var cor := Color(CORES[(i * 5 + i / colunas) % CORES.size()])
		var h := alto * (0.5 + 0.1 * (i * 3 % 4))
		for k in POR_VAO:
			var t := Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO) # escondida
			if k < quantas:
				var x := -tam.x / 2.0 + vao * (i % colunas + (k + 0.9) / (POR_VAO + 0.8))
				t = Transform3D(Basis.from_scale(Vector3(vao / (POR_VAO + 2.4), h, tam.z * 0.6)), Vector3(x, tam.y - alto * (i / colunas + 1) + 0.02 + h / 2.0, 0.03))
			m.set_instance_transform(i * POR_VAO + k, t)
			m.set_instance_color(i * POR_VAO + k, cor.darkened(0.12 * (k % 2)))

func camada(qual: int) -> void:
	_caixas.layers = qual
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		m.layers = qual
