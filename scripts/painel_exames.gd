extends Computador
# O que foi medido, examinado e o que voltou do laboratório, uma consulta de cada vez.
# Os números aparecem sem cor de alerta: dizer se está alterado é trabalho de quem lê. A folha do laboratório vem fechada, e na lista fica só o que você circulou.

const SINAIS := ["PA", "FC", "FR", "Temp.", "Sat", "Peso", "Altura", "IMC"]

var qual: int # consulta à mostra
var folha: Control
var aberta: Control # a folha do laboratório, por cima de tudo
var menu := {}

func _ready() -> void:
	ligar()
	pessoa()
	var y := 132.0
	for n in range(ficha.numero, maxi(ficha.numero - 7, 0), -1):
		var data := ficha.data if n == ficha.numero else ficha._data_de(n)
		menu[n] = item("Hoje" if n == ficha.numero and ficha.conduta.is_empty() else "Em %s" % Agenda.curta(data).left(5), "agenda", y, mostrar.bind(n))
		y += 29
	mostrar(ficha.numero)

func mostrar(n: int) -> void:
	qual = n
	aberta = null
	if folha: # quem pediu a troca pode ser um botão daqui de dentro
		remove_child(folha)
		folha.queue_free()
	folha = Control.new()
	folha.size = size
	folha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(folha)
	for k: int in menu:
		pintar(menu[k], cor if k == n else VAZIO)
	var hoje := n == ficha.numero
	var d := {} if hoje else Ficha.ler(ficha._caminho(n))
	var achados: Array = ficha.achados if hoje else d.get("achados", [])
	var conduta: Dictionary = ficha.conduta if hoje else d.get("conduta", {})
	var escondido := hoje and ficha.esconde_achados()
	corpo = folha
	var valores := ficha.prontuario if escondido else medidos(achados)
	var x := DIREITA
	for s: String in SINAIS:
		_sinal(s, valores.get(s, "").strip_edges(), x)
		x += 59
	titulo("Exame físico e escalas", Vector2(DIREITA + 2, 88))
	titulo("Laboratório e imagem", Vector2(402, 88))
	var fisico := coluna(Rect2(DIREITA, 106, 232, 244))
	var laboratorio := coluna(Rect2(400, 106, 232, 244))
	corpo = null
	for a: String in achados:
		for e: String in ficha.caso.exame_secoes:
			if Ficha.do_exame(a, e):
				_resultado(e, "Feito. Escreva de memória." if escondido else a.trim_prefix(e).trim_prefix(":").strip_edges(), "medidas" if e in ["PA", "Balança"] else "fisico", fisico)
				break
	if fisico.get_child_count() == 0:
		linha("Nada examinado%s. O estetoscópio, a balança e o aparelho de pressão ficam na sala." % (" ainda" if hoje and conduta.is_empty() else ""), fisico, APAGADO)
	var laudos: Dictionary = ficha.laudos if hoje else d.get("laudos", {})
	var data: String = ficha.data if hoje else d.get("data", ficha.data)
	for c: String in laudos:
		_folha_na_lista(c, laudos[c], hoje and conduta.is_empty(), laboratorio)
	for a: String in achados: # de antes de haver folha
		for e: String in Ficha.ler("res://dados/condutas.json").exames:
			if a.begins_with(e + ": ") and laudos.keys().all(func(c: String) -> bool: return Laudo.exame_de(c) != e) and not a.ends_with("ainda na fila."):
				_resultado(e, a.trim_prefix(e + ": "), "exames", laboratorio)
	for p: Dictionary in ficha.pedidos() if hoje else []:
		if p.chega > data:
			_resultado(Laudo.nome(p.chave), "Na fila desde %s. Previsto para %s." % [Agenda.curta(p.pedido).left(5), Agenda.curta(p.chega).left(5)], "relogio", laboratorio)
	for e: String in conduta.get("exames", []):
		_resultado(e, "Pedido nesta consulta. Pronto por volta de %s." % Agenda.curta(Agenda.somar(data, ficha.espera(e, "Pedir com prioridade e acompanhar" in conduta.get("cuidados", [])))).left(5), "relogio", laboratorio)
	if laboratorio.get_child_count() == 0:
		linha("Nenhum resultado. Os exames são pedidos na aba Plano e chegam nas consultas seguintes.", laboratorio, APAGADO)

static func medidos(achados: Array) -> Dictionary: # vale a última medida
	var saida := {}
	for a: String in achados:
		for s: String in SINAIS:
			var v := Ficha.valor(a, s)
			if v != "":
				saida[s] = v
	return saida

func _sinal(nome: String, valor: String, x: float) -> void:
	var c := Panel.new()
	c.position = Vector2(x, 38)
	c.size = Vector2(56, 44)
	c.add_theme_stylebox_override("panel", caixa(Color("ffffff") if valor != "" else VAZIO, 2))
	folha.add_child(c)
	for t: Array in [[nome, 4, APAGADO], [valor if valor != "" else "--", 21, TINTA]]:
		var l := Label.new()
		l.clip_text = true
		l.text = t[0]
		l.position = Vector2(2, t[1])
		l.size = Vector2(52, 18)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", t[2])
		c.add_child(l)

func _folha_na_lista(c: String, l: Dictionary, viva: bool, lista: Node) -> void:
	var fechada: bool = l.visto == ""
	var marcas := Laudo.marcadas(ficha.folha_do_laudo(c, l.texto), l.marcas)
	var v := _resultado(Laudo.nome(c), "Folha fechada." if fechada else marcas.left(1).to_upper() + marcas.substr(1) + "." if marcas != "" else "Nada circulado.", "prontuario" if fechada else "exames", lista)
	var b := botao("Abrir a folha" if fechada else "Ver a folha", Rect2(0, 0, 120, 24), abrir.bind(c, l, viva), v)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	justo(b)
	if fechada:
		pintar(b, cor)

func abrir(c: String, l: Dictionary, viva: bool) -> void:
	if viva:
		ficha.ler_laudo(c, l.marcas)
	aberta = Panel.new()
	aberta.position = Vector2(DIREITA - 4, 35)
	aberta.size = Vector2(476, 318)
	aberta.add_theme_stylebox_override("panel", caixa(cor.lightened(0.45), 0))
	folha.add_child(aberta)
	var p := FolhaDoLaudo.new()
	aberta.add_child(p)
	var q := ficha.quem()
	var pedido: String = ficha.data
	for x: Dictionary in ficha.pedidos():
		if x.chave == c or (c.contains("@") and x.exame == Laudo.exame_de(c)):
			pedido = x.pedido
	p.montar(Rect2(2, 2, 326, 314), ficha.folha_do_laudo(c, l.texto), {"nome": q.nome, "idade": q.idade, "exame": Laudo.nome(c), "pedido": pedido if not c.contains("@") else l.chega, "chega": l.chega}, l.marcas, viva)
	p.marcou.connect(func(m: Array) -> void: ficha.ler_laudo(c, m))
	var lado := coluna(Rect2(336, 4, 134, 270), aberta)
	linha("A folha", lado, TITULO)
	linha("Clique numa linha para circular o que chama atenção. É o que fica no prontuário." if viva else "Esta já foi lida. O círculo é seu.", lado)
	if l.fez != "":
		linha("Você viu na bandeja em %s." % Agenda.curta(l.visto).left(5), lado, APAGADO)
	if c.contains("@"):
		linha("Colhido de novo, perto desta consulta.", lado, APAGADO)
	var b := botao("Guardar", Rect2(336, 286, 134, 28), mostrar.bind(qual), aberta)
	b.icon = load("res://arte/icones/continuar.png")

func _resultado(nome: String, texto: String, desenho: String, lista: Node) -> VBoxContainer:
	var c := PanelContainer.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_theme_stylebox_override("panel", caixa(Color("ffffff"), 2))
	lista.add_child(c)
	var h := HBoxContainer.new()
	c.add_child(h)
	var i := icone(desenho, Vector2.ZERO, h)
	i.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", -2)
	h.add_child(v)
	linha(nome, v, Color("5d4180"))
	linha(texto, v)
	return v
