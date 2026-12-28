class_name GuiaDaFarmacia
extends Control
# Em cima, o que fazer agora na farmácia. Embaixo, o que você carrega na sacola.

const MOSTRA := 5 # remédios listados; o resto vira "e mais"

var agenda: Agenda
var topo := 6.0
var base := 352.0
var ocupado := false # há outro aviso no alto da tela
var passo: Label
var sacola: Panel
var texto: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = Painel.criar_tema()
	passo = Label.new()
	passo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	passo.size = Vector2(250, 0)
	passo.add_theme_constant_override("line_spacing", -3)
	passo.add_theme_stylebox_override("normal", Painel.caixa(Color("d8f0dc"), 2))
	add_child(passo)
	sacola = Panel.new()
	sacola.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sacola.add_theme_stylebox_override("panel", Painel.caixa(Painel.PAPEL, 2))
	add_child(sacola)
	var i := TextureRect.new()
	i.texture = load("res://arte/icones/sacola.png")
	i.position = Vector2(6, 6)
	sacola.add_child(i)
	texto = Label.new()
	texto.position = Vector2(28, 5)
	texto.add_theme_constant_override("line_spacing", -3)
	sacola.add_child(texto)

func o_que_fazer() -> String:
	var f := agenda.farmacia
	var p := f.proximo()
	var r: String = p[1]
	var quem: String = agenda.pacientes[p[2]].nome if p[2] != "" else ""
	match p[0]:
		"entregar": return "%s espera %s. Entregue no balcão da farmácia da UBS." % [quem, r]
		"guardar": return "Leve a sacola ao balcão da farmácia da UBS e guarde na prateleira."
		"faltou": return "%s espera %s, que acabou. Busque na Farmácia Central, do outro lado da rua." % [quem, r]
		"mandar": return "%s precisa de %s, que não vem à UBS. No balcão, mande à Farmácia Central." % [quem, r]
		"repor": return "Acabou %s. Peça por telefone no balcão da farmácia, ou busque na Farmácia Central." % r
	return ""

func _process(_delta: float) -> void:
	var f := agenda.farmacia
	passo.text = o_que_fazer() if agenda.aberta and agenda.atual == "" else "" # na consulta, só a consulta
	passo.visible = passo.text != "" and not ocupado
	passo.position = Vector2(8, topo) - Janela.sobra
	passo.size.y = 0
	var linhas := PackedStringArray(["[I] Sacola: %s" % ("vazia" if f.sacola.is_empty() else "%d de %d" % [f.na_sacola(), Farmacia.SACOLA])])
	for r: String in f.sacola.keys().slice(0, MOSTRA):
		linhas.append("%d %s" % [f.levo(r), r])
	if f.sacola.size() > MOSTRA:
		linhas.append("e mais %d" % (f.sacola.size() - MOSTRA))
	texto.text = "\n".join(linhas)
	sacola.size = Vector2(texto.get_minimum_size().x + 38, texto.get_minimum_size().y + 10)
	sacola.position = Vector2(8 - Janela.sobra.x, base + Janela.sobra.y - sacola.size.y)
	sacola.visible = agenda.atual == "" or not f.sacola.is_empty()
