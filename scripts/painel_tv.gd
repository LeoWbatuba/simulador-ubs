extends Painel
# A TV de perto, para ler as notícias.

var jornal: Jornal

func _ready() -> void:
	montar("Jornal do Bairro, sem som", Rect2(68, 18, 504, 324))
	r_hora.hide()
	var t := TextureRect.new()
	t.texture = jornal.get_texture()
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = Vector2(12, 42)
	t.size = Vector2(480, 270)
	add_child(t)
