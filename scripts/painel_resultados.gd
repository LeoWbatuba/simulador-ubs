extends Painel
# A bandeja na sua mesa: o que chegou do laboratório entre uma consulta e outra. Ler, circular o que chama atenção e dizer o que fazer, uma folha de cada vez.

const FEITO := {"esperar": ["certo", ""], "chamar": ["telefone", ""], "repetir": ["coletar", ""], "hospital": ["ambulancia", ""]}

var agenda: Agenda
var aberto: Dictionary # o resultado à mostra; vazio quando não há nenhum
var folha: FolhaDoLaudo
var vistos := [] # [resultado, o que se fez], desde que a bandeja foi aberta
var lista: VBoxContainer
var lado: Control
var _som := AudioStreamPlayer.new()
var _riscos := {} # o que já foi circulado em cada folha, ao ir e voltar entre elas

func _ready() -> void:
	size = Vector2(640, 360)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var mesa := TextureRect.new()
	mesa.texture = load("res://arte/madeira.png")
	mesa.stretch_mode = TextureRect.STRETCH_TILE
	mesa.scale = Vector2(2, 2)
	mesa.position = -Janela.sobra
	mesa.size = (size + Janela.sobra * 2.0) / 2.0
	add_child(mesa)
	add_child(_som)
	var bandeja := Panel.new()
	bandeja.position = Vector2(6, 6)
	bandeja.size = Vector2(150, 348)
	bandeja.add_theme_stylebox_override("panel", caixa(Color("c9d0d6"), 3))
	add_child(bandeja)
	icone("bandeja", Vector2(14, 12))
	rotulo("Resultados", Vector2(34, 12)).add_theme_color_override("font_color", Computador.TITULO)
	lista = coluna(Rect2(10, 32, 143, 316))
	lado = Control.new()
	lado.position = Vector2(492, 34)
	lado.size = Vector2(142, 320)
	lado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var placa := Panel.new()
	placa.position = Vector2(488, 30)
	placa.size = Vector2(148, 324)
	placa.add_theme_stylebox_override("panel", caixa(PAPEL, 3))
	add_child(placa)
	add_child(lado)
	r_hora = rotulo("", Vector2(492, 9))
	r_hora.add_theme_color_override("font_color", PAPEL)
	justo(botao("?", Rect2(588, 5, 22, 22), pediu_ajuda.emit))
	justo(botao("X", Rect2(613, 5, 22, 22), fechar))
	var tudo := agenda.bandeja()
	_listar()
	if tudo:
		abrir(tudo[0])
	else:
		_vazia()

func _listar() -> void:
	esvaziar(lista)
	for r: Dictionary in agenda.bandeja():
		_item(r, "")
	for v: Array in vistos:
		_item(v[0], v[1])

func _item(r: Dictionary, fez: String) -> void:
	var p: Dictionary = agenda.pacientes[r.id]
	var b := botao("", Rect2(0, 0, 138, 42), abrir.bind(r) if fez == "" else func() -> void: pass, lista)
	b.disabled = fez != ""
	if _e_o(r):
		pintar(b, Color("ffeccf"))
	elif fez == "":
		pintar(b, Color("fffefa"))
	rosto(p.retrato, 32, Vector2(2, 3), b)
	for t: Array in [[p.nome, 3, Color("5d4180")], [Laudo.nome(r.chave), 16, TINTA], ["Veio %s" % Agenda.curta(r.chega).left(5) if fez == "" else {"esperar": "Guardado", "chamar": "Vem antes", "repetir": "Colher de novo", "hospital": "No hospital"}[fez], 29, Computador.APAGADO]]:
		var l := Label.new()
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.position = Vector2(42, t[1] - 4)
		l.size = Vector2(95, 16)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_color_override("font_color", t[2])
		b.add_child(l)
		l.text = t[0]
	if fez != "":
		icone(FEITO[fez][0], Vector2(120, 24), b)

func _e_o(r: Dictionary) -> bool:
	return not aberto.is_empty() and aberto.id == r.id and aberto.chave == r.chave

func _vazia() -> void:
	aberto = {}
	if folha:
		folha.queue_free()
		folha = null
	esvaziar(lado)
	var l := rotulo("A bandeja está vazia." if vistos.is_empty() else "Tudo visto por hoje.", Vector2(170, 160), 300)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", PAPEL)
	var antes := corpo
	corpo = lado
	rotulo("Os resultados chegam alguns dias depois do pedido, e ficam aqui até você ler.", Vector2(4, 6), 134)
	corpo = antes
	_pe([["Voltar à sala", "sair", fechar]])

func abrir(r: Dictionary) -> void:
	aberto = r
	if folha:
		folha.queue_free()
	var f := agenda.abrir(agenda._ultima_feita(r.id))
	folha = FolhaDoLaudo.new()
	add_child(folha)
	var q := f.quem()
	folha.montar(Rect2(162, 8, 320, 344), f.folha_do_laudo(r.chave, r.texto), {"nome": q.nome, "idade": q.idade, "exame": Laudo.nome(r.chave), "pedido": r.pedido, "chega": r.chega}, _riscos.get(r.id + r.chave, []), true)
	folha.marcou.connect(func(m: Array) -> void: _riscos[r.id + r.chave] = m.duplicate())
	folha.position.y = 372
	create_tween().tween_property(folha, "position:y", 8.0, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_ao_lado(r, f)
	_listar()

func _ao_lado(r: Dictionary, f: Ficha) -> void:
	esvaziar(lado)
	rosto(f.caso.retrato, 44, Vector2(2, 2), lado)
	var c := coluna(Rect2(2, 54, 138, 152), lado)
	c.add_theme_constant_override("separation", 1)
	var quem: PackedStringArray = f.caso.identificacao.split(", ", true, 2)
	var antes := corpo
	corpo = lado
	rotulo(quem[0], Vector2(54, 2), 86).add_theme_color_override("font_color", Color("5d4180"))
	corpo = antes
	linha("Pedido na consulta de %s." % Agenda.curta(r.pedido).left(5), c, Computador.APAGADO)
	linha("Sua hipótese", c, Computador.TITULO)
	linha(f.conduta.principal, c)
	var toma: Array = f.conduta.get("remedios", {}).keys() + f.ja_usa().filter(func(x: String) -> bool: return x not in f.conduta.get("remedios", {}) and f.conduta.get("em_uso", {}).get(x, "Manter") != "Suspender")
	linha("Está tomando", c, Computador.TITULO)
	linha(", ".join(toma) if toma else "Nada que você saiba.", c)
	if r.volta == "":
		linha("Não tem retorno marcado.", c, Computador.TITULO)
	else:
		linha("Volta em %s" % Agenda.curta(r.volta).left(5) if r.volta != agenda.hoje else "Vem hoje", c, Computador.TITULO)
	_pe([["Arquivar" if r.volta == "" else "Ver no retorno", "espera", decidir.bind("esperar")], ["Chamar antes" if r.volta != "" else "Chamar", "telefone", decidir.bind("chamar")], ["Colher de novo", "coletar", decidir.bind("repetir")], ["Hospital hoje", "ambulancia", decidir.bind("hospital")]])

func _pe(botoes: Array) -> void:
	var y := 318.0 - 28.0 * botoes.size()
	for b: Array in botoes:
		var n := botao(b[0], Rect2(0, y, 140, 26), b[2], lado)
		n.icon = load("res://arte/icones/%s.png" % b[1])
		n.alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 28

func decidir(fez: String) -> void:
	if aberto.is_empty() or folha.carimbada != "":
		return
	var r := aberto
	var dia := agenda.resolver(r, fez, folha.marcas)
	vistos.append([r, fez])
	folha.pode_marcar = false
	folha.mouse_filter = Control.MOUSE_FILTER_STOP
	folha.carimbar(fez, _som)
	esvaziar(lado)
	var nome: String = agenda.pacientes[r.id].nome
	var quando := "" if dia == "" else "%s, %s" % [Agenda.por_extenso(dia).get_slice(",", 0), Agenda.curta(dia).left(5)]
	var antes := corpo
	corpo = lado
	icone(FEITO[fez][0], Vector2(2, 4))
	rotulo({"esperar": "Guardado no prontuário. %s" % ("%s volta em %s." % [nome, quando] if dia != "" else "Ninguém vai ser avisado."),
		"chamar": "A recepção ligou. %s vem %s." % [nome, quando],
		"repetir": "A recepção ligou para marcar outra coleta. O resultado chega depois.",
		"hospital": "A recepção ligou, e a ambulância foi buscar %s em casa. A volta ficou para %s." % [nome, quando]}[fez], Vector2(2, 24), 136)
	corpo = antes
	var resto := agenda.bandeja()
	_pe([["Próximo", "continuar", func() -> void: abrir(resto[0])]] if resto else [["Voltar à sala", "sair", fechar]])
	_listar()
