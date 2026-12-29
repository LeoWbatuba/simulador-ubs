class_name LinhaDoTempo
extends Control
# As consultas de uma pessoa, da primeira a hoje, na aba "O caminho" da devolutiva: o que se fez em cada uma e quanto tempo passou até a seguinte.
# Os passos vêm de Avaliador, no "mapa": [{data, vez, dias, marcada, itens}], e o último é o de hoje.

const LARGURA := 152.0
const Y := 26.0 # a altura da linha

var passos: Array
var altura: float

func montar(lista: Array, area: Vector2) -> void:
	passos = lista
	altura = area.y - (0.0 if LARGURA * passos.size() <= area.x else 14.0) # a barra de rolar, quando há muitas consultas
	custom_minimum_size = Vector2(maxf(LARGURA * passos.size(), area.x - 4), altura)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func area_da_coluna(i: int) -> Rect2: # onde cabem os cartões daquela consulta
	return Rect2(i * LARGURA, Y + 10, LARGURA - 6, altura - Y - 10)

func _draw() -> void:
	var fonte := get_theme_font("font", "Label")
	for i in passos.size():
		var p: Dictionary = passos[i]
		var x := i * LARGURA + 6
		var hoje := i == passos.size() - 1
		if not hoje:
			var solta: bool = not p.marcada # quem saiu sem data: o caminho até a volta é tracejado
			for q in range(0, int(LARGURA), 6 if solta else 2):
				draw_rect(Rect2(x + q, Y - 1, 3 if solta else 2, 2), Color("b0402f") if solta else Color("7d8aa0"))
			var dias := "1 dia" if int(p.dias) == 1 else "%d dias" % p.dias
			var largo := fonte.get_string_size(dias, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 8
			var meio := x + LARGURA / 2.0
			draw_rect(Rect2(roundf(meio - largo / 2.0), Y - 8, largo, 16), Color("eef3f4"))
			draw_string(fonte, Vector2(roundf(meio - largo / 2.0) + 4, Y + 5), dias, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("b0402f") if solta else Painel.TINTA)
		draw_rect(Rect2(x - 5, Y - 5, 10, 10), Painel.TINTA)
		draw_rect(Rect2(x - 3, Y - 3, 6, 6), Color("f7dc8b") if hoje else Color("8fcbbd"))
		draw_string(fonte, Vector2(x - 4, 12), ("Hoje, %s" if hoje else "%s") % Agenda.curta(p.data), HORIZONTAL_ALIGNMENT_LEFT, LARGURA - 6, 16, Painel.TINTA)
