class_name Cartao
extends Button
# Um ponto da devolutiva: ícone, texto curto e contorno, tracejado quando ficou de fora.

var texto := ""
var cor := Painel.PAPEL
var tracejado := false
var aceso := false
var icone: Texture2D

func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	flat = true

func altura(largura: float) -> float:
	return 8 + 14 * _linhas(largura).size()

func _linhas(largura: float) -> Array:
	var fonte := get_theme_font("font", "Label")
	var linhas := [""]
	for palavra in texto.split(" "):
		var junto: String = (linhas[-1] + " " + palavra).strip_edges()
		if fonte.get_string_size(junto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > largura - 28 and linhas[-1] != "":
			linhas.append(palavra)
		else:
			linhas[-1] = junto
	return linhas

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var fundo := cor if not is_hovered() else Color("ffe2ad")
	draw_rect(r, Color(fundo, 0.55) if tracejado else fundo)
	var borda := Color("5d4180") if aceso else Color("7d7f8f") if tracejado else Painel.TINTA
	if tracejado and not aceso:
		for x in range(0, int(size.x), 8):
			draw_rect(Rect2(x, 0, minf(4, size.x - x), 2), borda)
			draw_rect(Rect2(x, size.y - 2, minf(4, size.x - x), 2), borda)
		for y in range(0, int(size.y), 8):
			draw_rect(Rect2(0, y, 2, minf(4, size.y - y)), borda)
			draw_rect(Rect2(size.x - 2, y, 2, minf(4, size.y - y)), borda)
	else:
		draw_rect(r.grow(-1), borda, false, 2)
	if icone:
		draw_texture(icone, Vector2(4, roundf((size.y - 16) / 2.0)))
	var fonte := get_theme_font("font", "Label")
	var linhas := _linhas(size.x)
	var y := roundf((size.y - 14 * linhas.size()) / 2.0) + 11
	for l: String in linhas:
		draw_string(fonte, Vector2(24, y), l, HORIZONTAL_ALIGNMENT_LEFT, size.x - 26, 16, Painel.TINTA)
		y += 14
