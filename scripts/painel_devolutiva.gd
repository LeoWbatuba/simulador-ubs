extends Computador
# A devolutiva em imagem: o que você achou, à esquerda, ligado às hipóteses, à direita. O comentário só aparece ao clicar.
# Verde sustenta, vermelho afasta, tracejado é o que ficou de fora. A outra aba mostra a conduta em cartões.

const PEGA := {"feito": Color("c9ead9"), "certa": Color("f7dc8b"), "parcial": Color("fbeec2"), "errada": Color("f6c9c0"), "considerada": Color("c9ead9"), "extra": Color("e8ecef"), "evitar": Color("f6c9c0")}
const ICONE := {"feito": "certo", "fechado": "alerta", "faltou": "interrogacao", "certa": "estrela", "parcial": "meia_estrela", "errada": "errado", "esquecida": "estrela_vazia", "considerada": "certo", "extra": "outros", "evitar": "alerta"}
const LINHA := {"+": Color("3f9d6d"), "-": Color("d1584a"), "=": Color("7d8aa0")}
const BLOCOS := {"dados": ["Dados colhidos", "dados"], "diagnostico": ["Diagnóstico", "diagnostico"], "seguranca": ["Segurança", "seguranca"], "plano": ["Plano", "plano"]}
const DESFECHOS := {"melhor": ["sobe", "Voltou melhor."], "igual": ["igual", "Voltou sem grande mudança."], "pior": ["desce", "Voltou pior."]}
const CORPO := Rect2(8, 110, 608, 172)

var devolutiva: Dictionary
var conteudo: Control
var r_texto: RichTextLabel
var abas := {}
var cartoes := {} # "achado:id", "hipotese:nome" ou "item:n": Cartao
var aceso := ""

func _ready() -> void:
	ligar()
	corpo = Control.new()
	corpo.position = Vector2(8, 5)
	corpo.size = Vector2(624, 352)
	corpo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(corpo)
	var caixa_texto := Panel.new()
	caixa_texto.position = Vector2(8, 284)
	caixa_texto.size = Vector2(608, 60)
	caixa_texto.add_theme_stylebox_override("panel", caixa(Color("e9f1ee"), 2))
	corpo.add_child(caixa_texto)
	r_texto = RichTextLabel.new()
	r_texto.position = Vector2(8, 3)
	r_texto.size = Vector2(594, 54)
	r_texto.bbcode_enabled = true
	r_texto.add_theme_color_override("default_color", TINTA)
	r_texto.add_theme_constant_override("line_separation", -1)
	caixa_texto.add_child(r_texto)
	if not devolutiva.has("mapa"): # consulta sem avaliação, ou encerrada numa versão antiga do jogo
		caixa_texto.position = Vector2(8, 38)
		caixa_texto.size = Vector2(608, 270)
		r_texto.size = Vector2(594, 262)
		r_texto.text = devolutiva.get("texto", "Consulta encerrada.")
		botao("Continuar", Rect2(486, 314, 130, 28), fechar)
		return
	_cabecalho()
	conteudo = Control.new()
	conteudo.size = corpo.size
	conteudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	conteudo.draw.connect(_ligar)
	corpo.add_child(conteudo)
	var x := 76.0
	var m: Dictionary = devolutiva.mapa
	var veio: bool = m.has("caminho") # voltou meses depois: a linha do tempo abre primeiro, e as abas de papel ficam só no desenho
	for a: Array in ([["O caminho", "historico", 98, _caminho]] if veio else []) + [["Raciocínio", "diagnostico", 104, _raciocinio], ["Conduta", "plano", 82, _conduta]] + ([["Receita", "prontuario", 82, _receita]] if m.get("receita", []) else []) + ([["Resultados", "bandeja", 103, _resultados]] if m.get("resultados", []) else []):
		var estreita: bool = veio and a[0] in ["Receita", "Resultados"]
		var b := _aba("" if estreita else a[0], a[1], x, 29 if estreita else a[2], a[3])
		abas[a[0]] = b
		x += (29 if estreita else a[2]) + 3
	var curto: bool = veio or (m.get("resultados", []) and m.get("receita", [])) # com quatro abas, estas ficam só no desenho
	if m.nota != "":
		_aba("" if curto else "Nota", "nota", x, 29 if curto else 66, _dizer.bind("Nota", m.nota))
		x += 32 if curto else 69
	if m.comparar:
		_aba("" if curto else "Comparar", "comparar", x, 29 if curto else 90, _dizer.bind("Comparar", " ".join(m.comparar)))
	botao("Continuar", Rect2(522, 80, 94, 26), fechar)
	if veio:
		_caminho()
	elif m.hipoteses:
		_raciocinio()
	else:
		_conduta()

# ---------- cabeçalho: o rosto, a nota e as quatro barras
func _cabecalho() -> void:
	var m: Dictionary = devolutiva.mapa
	rosto(ficha.caso.retrato, 56, Vector2(8, 36), null, "sorriso" if devolutiva.total >= 70 else "neutro" if devolutiva.total >= 45 else "baixo")
	var palavra := "Sólida" if devolutiva.total >= 85 else "Boa, com lacunas" if devolutiva.total >= 70 else "Faltou algo importante" if devolutiva.total >= 45 else "Frágil"
	var l := rotulo(palavra, Vector2(76, 34))
	l.add_theme_color_override("font_color", Color("5d4180"))
	rotulo("%d de 100" % devolutiva.total, Vector2(76, 52))
	icone("estrela", Vector2(148, 53))
	rotulo("%+d" % devolutiva.prestigio, Vector2(167, 52))
	if m.has("desfecho"):
		var d: Array = DESFECHOS[m.desfecho]
		var b := botao("", Rect2(196, 50, 22, 22), _dizer.bind(d[1], "Isso não prova que a conduta anterior estava certa ou errada: uma pessoa só não é um ensaio clínico."))
		icone(d[0], Vector2(3, 3), b)
	var i := 0
	for k: String in BLOCOS:
		if m.notas.has(k):
			var b := Barra.new()
			b.position = Vector2(226 + (i % 2) * 192, 38 + (i / 2) * 20)
			b.size = Vector2(188, 21)
			b.nome = BLOCOS[k][0]
			b.valor = m.notas[k]
			b.icone = load("res://arte/icones/%s.png" % BLOCOS[k][1])
			b.pressed.connect(_dizer.bind(BLOCOS[k][0] + ": %d%%" % m.notas[k], m.resumos[k]))
			corpo.add_child(b)
		i += 1

func _aba(nome: String, desenho: String, x: float, largura: float, acao: Callable) -> Button:
	var b := botao("    " + nome, Rect2(x, 80, largura, 26), acao)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	icone(desenho, Vector2(7, 5), b)
	return b

func _dizer(titulo: String, texto: String) -> void:
	aceso = ""
	_apagar()
	_escrever(titulo, texto)

func _escrever(titulo: String, texto: String) -> void:
	r_texto.text = "[color=#9c4f3f]%s[/color]  %s" % [titulo, texto]
	r_texto.scroll_to_line(0)

func _limpar(aba: String) -> void:
	esvaziar(conteudo)
	cartoes.clear()
	aceso = ""
	for a: String in abas:
		abas[a].add_theme_stylebox_override("normal", caixa(Color("8fcbbd") if a == aba else Color("dfe6ea"), 2))
	conteudo.queue_redraw()

# ---------- aba do caminho: de onde veio a volta de hoje
func _caminho() -> void:
	_limpar("O caminho")
	var m: Dictionary = devolutiva.mapa
	var rolagem := ScrollContainer.new()
	rolagem.position = Vector2(8, 110)
	rolagem.size = Vector2(608, 171)
	rolagem.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	conteudo.add_child(rolagem)
	var tempo := LinhaDoTempo.new()
	rolagem.add_child(tempo)
	tempo.montar(m.caminho, rolagem.size)
	var n := 0
	for i in m.caminho.size():
		var v := coluna(tempo.area_da_coluna(i), tempo)
		var hoje: bool = i == m.caminho.size() - 1
		for x: Dictionary in m.origens if hoje else m.caminho[i].itens:
			var id := "item:%d" % n
			n += 1
			var c := _cartao(id, x.nome, x.estado, Rect2(0, 0, 134, 22), v)
			if x.has("icone"):
				c.icone = load("res://arte/icones/%s.png" % x.icone)
			c.custom_minimum_size.y = c.altura(134)
			c.pressed.connect(_acender.bind(id, {"nome": x.nome, "texto": x.texto}))
	_escrever("De onde veio esta volta", m.origem)
	if m.caminho.size() * LinhaDoTempo.LARGURA > rolagem.size.x: # muitas consultas: começa pelo fim
		await get_tree().process_frame
		if is_instance_valid(rolagem):
			rolagem.scroll_horizontal = 10000

# ---------- aba do raciocínio
func _raciocinio() -> void:
	_limpar("Raciocínio")
	var m: Dictionary = devolutiva.mapa
	_coluna(m.achados, "achado:", 8, 176, "id")
	_coluna(m.hipoteses, "hipotese:", 394, 222, "nome")
	_escrever("Mapa do raciocínio", "[color=#2f7d57]Verde[/color] sustenta, [color=#b0402f]vermelho[/color] afasta%s, tracejado é o que ficou de fora. Clique em qualquer ponto para saber por quê." % ("" if m.ligas.all(func(l: Array) -> bool: return l[2] != "=") else ", cinza ajuda a decidir"))

func _coluna(lista: Array, prefixo: String, x: float, largura: float, chave: String) -> void:
	var passo := minf(26.0, (CORPO.size.y - 2) / maxf(lista.size(), 1))
	var y := CORPO.position.y + (CORPO.size.y - passo * lista.size()) / 2.0
	for p: Dictionary in lista:
		var id: String = prefixo + p[chave]
		_cartao(id, p.nome, p.estado, Rect2(x, roundf(y), largura, minf(passo - 2, 22)), conteudo).pressed.connect(_acender.bind(id, p))
		y += passo

func _cartao(id: String, nome: String, estado: String, area: Rect2, pai: Node) -> Cartao:
	var c := Cartao.new()
	c.position = area.position
	c.size = area.size
	c.custom_minimum_size = area.size
	c.texto = nome
	c.cor = PEGA.get(estado, PAPEL)
	c.tracejado = estado in ["faltou", "esquecida", "fechado"]
	c.icone = load("res://arte/icones/%s.png" % ICONE[estado])
	pai.add_child(c)
	cartoes[id] = c
	return c

func _acender(id: String, p: Dictionary) -> void: # mostra só o que se liga ao ponto clicado
	aceso = id
	_apagar()
	var extra := ""
	if id.begins_with("achado:"):
		for par: Array in [["+", "Sustenta"], ["-", "Afasta"], ["=", "Ajuda a decidir"]]:
			var quais: Array = devolutiva.mapa.ligas.filter(func(l: Array) -> bool: return l[0] == p.id and l[2] == par[0]).map(func(l: Array) -> String: return l[1].to_lower())
			if quais:
				extra += " [color=#%s]%s:[/color] %s." % [LINHA[par[0]].darkened(0.2).to_html(false), par[1], ", ".join(quais)]
	_escrever(p.nome, p.texto + extra)

func _apagar() -> void:
	var vivos := [aceso]
	if aceso != "" and conteudo:
		for l: Array in devolutiva.mapa.ligas:
			if aceso == "achado:" + l[0]:
				vivos.append("hipotese:" + l[1])
			elif aceso == "hipotese:" + l[1]:
				vivos.append("achado:" + l[0])
	for id: String in cartoes:
		cartoes[id].modulate.a = 1.0 if aceso == "" or id in vivos or id.begins_with("item:") else 0.35
		cartoes[id].aceso = id == aceso
		cartoes[id].queue_redraw()
	conteudo.queue_redraw()

func _ligar() -> void: # as linhas, em degraus de dois pontos para não destoar dos desenhos
	if not cartoes.keys().any(func(id: String) -> bool: return id.begins_with("hipotese:")):
		return
	for l: Array in devolutiva.mapa.ligas:
		var a: Cartao = cartoes["achado:" + l[0]]
		var b: Cartao = cartoes["hipotese:" + l[1]]
		var de := a.position + Vector2(a.size.x, a.size.y / 2.0)
		var ate := b.position + Vector2(0, b.size.y / 2.0)
		var cor: Color = LINHA[l[2]]
		if aceso != "" and aceso != "achado:" + l[0] and aceso != "hipotese:" + l[1]:
			cor.a = 0.12
		var n := int((ate.x - de.x) / 2.0)
		for i in n:
			if a.tracejado and i % 6 > 2:
				continue
			var t := i / float(n)
			conteudo.draw_rect(Rect2(Vector2(de.x + i * 2, roundf(lerpf(de.y, ate.y, smoothstep(0.0, 1.0, t)) / 2.0) * 2.0), Vector2(2, 2)), cor)

# ---------- aba da conduta
func _conduta() -> void:
	_limpar("Conduta")
	var x := 8.0
	var n := 0
	for grupo: Array in [["feito", "Você fez", "2f7d57"], ["faltou", "Faltou", "8a6a2c"], ["evitar", "Pesou contra", "b0402f"]]:
		var itens: Array = devolutiva.mapa.itens.filter(func(i: Dictionary) -> bool: return i.tipo == grupo[0])
		var l := Label.new()
		l.text = "%s (%d)" % [grupo[1], itens.size()]
		l.position = Vector2(x + 2, 107)
		l.add_theme_color_override("font_color", Color(grupo[2]))
		conteudo.add_child(l)
		var rolagem := ScrollContainer.new()
		rolagem.position = Vector2(x, 126)
		rolagem.size = Vector2(200, 155)
		rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		conteudo.add_child(rolagem)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 3)
		rolagem.add_child(v)
		for i: Dictionary in itens:
			var id := "item:%d" % n
			n += 1
			var c := _cartao(id, i.texto.left(1).to_upper() + i.texto.substr(1), grupo[0], Rect2(0, 0, 190, 22), v)
			c.icone = load("res://arte/icones/%s.png" % ("alerta" if grupo[0] == "evitar" else i.bloco))
			c.custom_minimum_size.y = c.altura(190)
			c.pressed.connect(_acender.bind(id, {"nome": c.texto, "texto": i.porque}))
		x += 204
	_escrever("Conduta", "O escudo marca o que protege a pessoa, a cápsula marca o plano. Clique num cartão para saber por quê.")

# ---------- aba da receita: a folha de volta, corrigida a caneta vermelha
func _receita() -> void:
	_limpar("Receita")
	var folha := Panel.new()
	folha.position = Vector2(8, 109)
	folha.size = Vector2(608, 172)
	folha.add_theme_stylebox_override("panel", caixa(Color("fffefa"), 2))
	conteudo.add_child(folha)
	var v := coluna(Rect2(8, 5, 594, 162), folha)
	var n := 0
	for x: Dictionary in devolutiva.mapa.receita:
		if n > 0:
			v.add_child(HSeparator.new())
		n += 1
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		v.add_child(h)
		var sua := _meia_folha(h, 330)
		linha("%d. %s" % [n, x.titulo], sua)
		linha(x.frase, sua, Color("3a639f"))
		if x.falhas:
			var notas := HFlowContainer.new()
			notas.add_theme_constant_override("h_separation", 3)
			notas.add_theme_constant_override("v_separation", 3)
			sua.add_child(notas)
			for f: Dictionary in x.falhas:
				var b := botao(f.titulo, Rect2(0, 0, get_theme_font("font", "Button").get_string_size(f.titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 10, 22), _escrever.bind(f.titulo, f.porque), notas)
				justo(b)
				pintar(b, PEGA.errada if f.grave else PEGA.parcial)
				b.add_theme_color_override("font_color", Color("a83a3f") if f.grave else TINTA)
		var certa := _meia_folha(h, 236)
		if x.falhas:
			linha("Uma forma que funciona", certa, Color("2f7d57"))
			linha(x.certo, certa)
		else:
			linha("Nada a mudar.", certa, Color("2f7d57"))
	_escrever("Receita", "Em azul, o que você escreveu. Clique numa anotação para saber por que importa. [color=#b0402f]Vermelho[/color] muda o que acontece em casa, e amarelo é detalhe.")

# ---------- aba dos resultados: em azul o que você circulou, em vermelho o que passou
func _resultados(qual := 0) -> void:
	_limpar("Resultados")
	var v := coluna(Rect2(8, 109, 178, 172), conteudo)
	v.add_theme_constant_override("separation", 3)
	var tudo: Array = devolutiva.mapa.resultados
	for i in tudo.size():
		var c := _cartao("folha:%d" % i, tudo[i].nome, tudo[i].estado, Rect2(0, 0, 164, 22), v)
		c.custom_minimum_size.y = c.altura(164)
		c.aceso = i == qual
		c.pressed.connect(_resultados.bind(i))
	var x: Dictionary = tudo[qual]
	var folha := FolhaDoLaudo.new()
	conteudo.add_child(folha)
	folha.corrigir(Rect2(192, 109, 424, 172), x)
	folha.clicou.connect(func(i: int) -> void:
		var l: Dictionary = x.linhas[i]
		var circulou: bool = x.marcas.any(func(n: float) -> bool: return int(n) == i)
		var fala := ("Você circulou." if circulou else "Passou sem o seu risco.") if l.fora else "Está dentro do esperado." if l.get("lado", 0) == 0 and l.nota == "" else ""
		_escrever(l.nome + " " + l.valor if l.nome != "" else "Laudo", (("Referência: %s. " % l.ref if l.ref != "" else "") + fala + " " + l.nota).strip_edges()))
	_escrever(x.nome, x.texto + " " + x.porque)

func _meia_folha(h: Node, largura: float) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.custom_minimum_size.x = largura
	c.add_theme_constant_override("separation", 1)
	h.add_child(c)
	return c
