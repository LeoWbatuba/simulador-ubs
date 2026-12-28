class_name Relogio
extends Panel
# Reloginho no canto da tela: ponteiros, hora e, durante a consulta, os minutos gastos.

const CORES := [Painel.TINTA, Color("b5651d"), Color("a3344e"), Color("a3344e")] # pela pressão do tempo

var agenda: Agenda
var texto: Label
var base := 352.0 # sobe quando há uma fala embaixo

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = Painel.criar_tema()
	add_theme_stylebox_override("panel", Painel.caixa(Painel.PAPEL, 2))
	texto = Label.new()
	texto.position = Vector2(32, 5)
	add_child(texto)

func _process(_delta: float) -> void:
	texto.text = agenda.relogio() if agenda.aberta else "Fechada"
	texto.add_theme_color_override("font_color", CORES[agenda.pressao()])
	size = Vector2(150 if agenda.atual != "" else 92 if not agenda.aberta else 80, 28)
	position = Vector2(632, base) + Janela.sobra - size
	queue_redraw()

func _draw() -> void:
	var c := Vector2(17, 14)
	draw_circle(c, 9, Painel.TINTA)
	draw_circle(c, 7, Color.WHITE)
	var m := agenda.minuto
	draw_line(c, c + Vector2.UP.rotated(fmod(m, 720.0) / 720.0 * TAU) * 4.0, Painel.TINTA, 2)
	draw_line(c, c + Vector2.UP.rotated(fmod(m, 60.0) / 60.0 * TAU) * 6.0, Color("d1495b"), 1)
