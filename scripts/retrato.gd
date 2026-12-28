class_name Retrato
extends TextureRect
# O rosto da pessoa, inteiro, recortado do mesmo desenho usado no consultório.

const QUEIXO := 61 # linha do desenho em que o rosto de todos termina

static func novo(caminho: String, lado: float, cara := "neutro", onde := Vector2.ZERO) -> Retrato:
	var r := Retrato.new()
	var folha: Texture2D = load(caminho)
	var a := AtlasTexture.new()
	a.atlas = folha
	var corte := lado if lado >= 48 else lado * 2 # nos pequenos, dois pontos do desenho viram um da interface
	a.region = Rect2(Corpo.EXPRESSAO[cara] * folha.get_width() / 5.0 + 48 - corte / 2.0, maxf(QUEIXO + (0 if corte == lado else 3) - corte, 0), corte, corte)
	r.texture = a
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.size = Vector2(lado, lado)
	r.position = onde
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
