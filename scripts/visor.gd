class_name Visor
extends MeshInstance3D
# O visor da balança: peso em cima, altura embaixo, com os algarismos de arte/visor.png.

const TELA := Vector2i(60, 40)
const LETRA := Vector2i(8, 13)
const FOLHA := "0123456789,"
const FUNDO := Color("b5cf9a")
const APAGADO := Color("7f8f74")

var texto := "" # o que está escrito nele agora
var _folha: Image
var _imagem := Image.create(TELA.x, TELA.y, false, Image.FORMAT_RGBA8)
var _textura: ImageTexture

func _init() -> void:
	_folha = (load("res://arte/visor.png") as Texture2D).get_image()
	_folha.convert(Image.FORMAT_RGBA8)
	_imagem.fill(APAGADO)
	_textura = ImageTexture.create_from_image(_imagem)
	var q := QuadMesh.new()
	q.size = Vector2(TELA) * 0.0062
	mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_texture = _textura
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_override = m

func apagar() -> void:
	_escrever("", APAGADO)

func mostrar(peso: float, altura: float) -> void: # altura 0: ainda não mediu
	_escrever("%.1f kg" % peso + ("" if altura == 0.0 else "\n%.2f m" % altura), FUNDO)

func _escrever(novo: String, fundo: Color) -> void:
	novo = novo.replace(".", ",")
	if novo == texto and _imagem.get_pixel(0, 0) == fundo:
		return
	texto = novo
	_imagem.fill(fundo)
	var linhas := novo.split("\n", false)
	for i in linhas.size():
		var partes := linhas[i].split(" ")
		var y := 4 + i * 19
		var x := 44
		var unidade := Rect2i(FOLHA.length() * LETRA.x + (0 if partes[1] == "kg" else 14), 0, 14, LETRA.y)
		_imagem.blend_rect(_folha, unidade, Vector2i(x, y))
		for k in range(partes[0].length() - 1, -1, -1): # da direita para a esquerda
			var largura := 4 if partes[0][k] == "," else LETRA.x
			x -= largura
			_imagem.blend_rect(_folha, Rect2i(FOLHA.find(partes[0][k]) * LETRA.x, 0, largura, LETRA.y), Vector2i(x, y))
	_textura.update(_imagem)
