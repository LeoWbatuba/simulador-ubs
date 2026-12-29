class_name Computador
extends Painel
# A tela do computador. Todas as abas têm a mesma moldura, com a pessoa à esquerda e o trabalho à direita.
signal pediu_aba(nome: String)

const ABAS := {"Agenda": ["agenda", Color("e88a7a")], "Prontuário": ["prontuario", Color("8fcbbd")], "Exames": ["exames", Color("bda3e0")],
	"Diagnóstico": ["diagnostico", Color("f0b665")], "Plano": ["plano", Color("8db4ea")], "Devolutiva": ["devolutiva", Color("93d3a8")]}
const MOLDURA := Color("3b3550")
const TITULO := Color("9c4f3f")
const APAGADO := Color("5a6478")
const VAZIO := Color("dfe6ea")
const DIREITA := 162.0 # onde começa o trabalho, nas abas de uma pessoa
const LARGURA := 468.0

var aba := ""
var agenda: Agenda
var cor: Color

func ligar() -> void:
	size = Vector2(640, 360)
	_cobrir()
	get_viewport().size_changed.connect(_cobrir, CONNECT_DEFERRED)
	cor = ABAS[aba][1]
	var folha := Panel.new()
	folha.position = Vector2(3, 31)
	folha.size = Vector2(634, 326)
	var s := caixa(PAPEL, 3)
	s.border_color = cor
	folha.add_theme_stylebox_override("panel", s)
	add_child(folha)
	var x := 6.0
	for nome: String in abas_da_vez():
		x += _orelha(nome, x) + 3
	icone("relogio", Vector2(474, 8))
	r_hora = rotulo("", Vector2(494, 8))
	r_hora.add_theme_color_override("font_color", PAPEL)
	botao("?", Rect2(588, 5, 22, 22), pediu_ajuda.emit)
	botao("X", Rect2(613, 5, 22, 22), fechar)

func _cobrir() -> void: # numa tela mais larga ou mais alta, a moldura vai até a borda
	var fundo := caixa(MOLDURA, 0)
	fundo.expand_margin_left = Janela.sobra.x
	fundo.expand_margin_right = Janela.sobra.x
	fundo.expand_margin_top = Janela.sobra.y
	fundo.expand_margin_bottom = Janela.sobra.y
	add_theme_stylebox_override("panel", fundo)

func abas_da_vez() -> Array:
	if ficha == null:
		return ["Agenda"]
	return ["Agenda", "Prontuário", "Exames"] + (["Devolutiva"] if ficha.conduta else ["Diagnóstico", "Plano"])

func _orelha(nome: String, x: float) -> float: # a aba aberta encosta na folha; devolve a largura
	var aberta := nome == aba
	var escrito := nome
	if nome == "Exames" and ficha.fechados() > 0:
		escrito += " (%d)" % ficha.fechados() # folhas que ainda não foram abertas
	var largura := get_theme_font("font", "Button").get_string_size(escrito, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 32
	var b := botao(escrito, Rect2(x, 4 if aberta else 7, largura, 30 if aberta else 24), pediu_aba.emit.bind(nome) if not aberta else func() -> void: pass)
	b.icon = load("res://arte/icones/%s.png" % ABAS[nome][0])
	for estado in ["normal", "hover", "pressed"]:
		var s := caixa(ABAS[nome][1] if aberta else ABAS[nome][1].lightened(0.35) if estado == "hover" else ABAS[nome][1].darkened(0.3), 0)
		s.corner_radius_top_left = 5
		s.corner_radius_top_right = 5
		s.set_content_margin_all(4)
		b.add_theme_stylebox_override(estado, s)
	if not aberta:
		b.add_theme_color_override("font_color", PAPEL)
	return largura

func pessoa() -> void: # quem é, sempre no mesmo canto
	var c := Panel.new()
	c.position = Vector2(10, 38)
	c.size = Vector2(146, 92)
	c.add_theme_stylebox_override("panel", caixa(cor.lightened(0.6), 2))
	add_child(c)
	rosto(ficha.caso.retrato, 52, Vector2(2, 2), c)
	var quem: PackedStringArray = ficha.caso.identificacao.split(", ", true, 2)
	var antes := corpo
	corpo = c
	var nome := rotulo(quem[0], Vector2(62, 4), 80)
	nome.add_theme_color_override("font_color", Color("5d4180"))
	nome.add_theme_constant_override("line_spacing", -3)
	rotulo(quem[1], Vector2(62, 22 if nome.get_line_count() < 2 else 38))
	rotulo(quem[2], Vector2(6, 58)).add_theme_color_override("font_color", APAGADO)
	rotulo("Primeira consulta" if not ficha.retorno() else "Retorno %d, %s" % [ficha.numero - 1, Agenda.curta(ficha.data).left(5)], Vector2(6, 73)).add_theme_color_override("font_color", APAGADO)
	corpo = antes

func item(texto: String, desenho: String, y: float, acao: Callable) -> Button: # linha do menu à esquerda
	var b := botao(texto, Rect2(10, y, 146, 27), acao)
	b.icon = load("res://arte/icones/%s.png" % desenho)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	return b

func titulo(texto: String, onde: Vector2) -> Label:
	var l := rotulo(texto, onde)
	l.add_theme_color_override("font_color", TITULO)
	return l
