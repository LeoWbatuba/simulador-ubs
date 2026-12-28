extends Painel
# Papel de rascunho: livre, nunca corrigido.
var campo: TextEdit

func _ready() -> void:
	montar("Meu papel", Rect2(376, 16, 252, 328))
	campo = editor(Rect2(12, 38, 228, 256), ficha.anotacoes, "Suspeitas, dúvidas, o que falta perguntar...")
	campo.text_changed.connect(func() -> void: ficha.anotacoes = campo.text)
	rotulo("[Esc] guardar e fechar", Vector2(12, 300))
	campo.grab_focus()
	campo.set_caret_line(campo.get_line_count() - 1)
	campo.set_caret_column(campo.get_line(campo.get_line_count() - 1).length())
