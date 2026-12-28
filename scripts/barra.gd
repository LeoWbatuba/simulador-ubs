class_name Barra
extends Button
# Uma nota em dez quadradinhos, com ícone e nome.

var nome := ""
var valor := 0 # de 0 a 100
var icone: Texture2D

func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	flat = true

func _draw() -> void:
	if is_hovered():
		draw_rect(Rect2(Vector2.ZERO, size), Color("ffe2ad"))
	draw_texture(icone, Vector2(1, 2))
	draw_string(get_theme_font("font", "Label"), Vector2(20, 14), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Painel.TINTA)
	var cheia := Color("4fae7a") if valor >= 70 else Color("f5c44e") if valor >= 45 else Color("d9584f")
	for i in 10:
		var r := Rect2(size.x - 72 + i * 7, 5, 6, 11)
		draw_rect(r, Painel.TINTA)
		draw_rect(r.grow(-1), cheia if valor >= (i + 1) * 10 - 5 else Color("dfe6ea"))
