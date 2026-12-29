extends Computador
# As abas Diagnóstico e Plano: o que você acha que é, e o que vai fazer.
# Todas as áreas e todos os diagnósticos aparecem sempre, para a lista não entregar a resposta.
signal confirmou(conduta: Dictionary)

const MAX_DIFERENCIAIS := 5
const ORIGEM := "De onde veio?" # a pergunta de quem volta meses depois: comentada, sem nota
const MAX_ORIGENS := 2
const MEXER := ["Manter", "Aumentar", "Reduzir", "Suspender"]
const PARTES := {"Remédios": "plano", "Exames": "exames", "Cuidados": "seguranca", "Retorno": "agenda"}

static var rascunho := {} # sobrevive a fechar, abrir e trocar de aba, enquanto a consulta for a mesma
static var area := ""
static var parte := "Remédios"
static var abertos := {} # "parte/grupo": true, para as listas longas
static var escrevendo := "" # o remédio cuja linha está aberta
static var _de := ""

var dados: Dictionary
var areas: Dictionary
var menu := {} # área ou parte: botão
var lista: VBoxContainer
var cabeca: Label
var resumo: VBoxContainer
var aviso: Label

static func esquecer() -> void: # outro jogo
	_de = ""

func _ready() -> void:
	dados = Ficha.ler("res://dados/condutas.json")
	areas = Ficha.ler("res://dados/diagnosticos.json")
	var chave := "%s/%d/%s" % [ficha.pasta, ficha.numero, ficha.data]
	if _de != chave:
		_de = chave
		area = ORIGEM if ficha.caso.has("origem") else areas.keys()[0]
		parte = "Remédios"
		abertos = {}
		escrevendo = ""
		var antes := ficha.conduta_anterior()
		rascunho = {"principal": antes.get("principal", ""), "certeza": antes.get("certeza", "Hipótese"), "diferenciais": [],
			"remedios": antes.get("remedios", {}).duplicate(), "receitas": antes.get("receitas", {}).duplicate(true), "em_uso": {}, "escada": {}, "exames": [], "cuidados": [], "origem": [], "retorno": -1}
	ligar()
	pessoa()
	aviso = rotulo("", Vector2(DIREITA + 2, 329))
	aviso.add_theme_color_override("font_color", Color("b0402f"))
	resumo = coluna(Rect2(460, 38, 172, 280))
	if aba == "Diagnóstico":
		_diagnostico()
	else:
		_plano()

func _opcao(texto: String, largura: float, ligada: bool, acao: Callable, pai: Node) -> Button:
	var b := botao(texto, Rect2(0, 0, largura, 26), acao, pai)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	pintar(b, cor if ligada else VAZIO)
	return b

func _limpar(l: Node) -> void:
	for filho in l.get_children():
		filho.free()

# ---------- diagnóstico
func _diagnostico() -> void:
	var esquerda := coluna(Rect2(10, 130, 148, 221))
	for a: String in ([ORIGEM] if ficha.caso.has("origem") else []) + areas.keys():
		menu[a] = _opcao(a, 134, a == area, abrir_area.bind(a), esquerda)
	cabeca = titulo("", Vector2(DIREITA + 2, 38))
	lista = coluna(Rect2(DIREITA, 58, 290, 262))
	botao("Seguir para o plano", Rect2(460, 322, 172, 26), _seguir).icon = load("res://arte/icones/plano.png")
	abrir_area(area)
	_mostrar_escolhidos()

func abrir_area(a: String) -> void:
	area = a
	for m: String in menu:
		pintar(menu[m], cor if m == a else VAZIO)
	_limpar(lista)
	cabeca.text = "Esta volta tem a ver com a última vez?" if a == ORIGEM else "P é o principal, D é um diferencial"
	if a == ORIGEM:
		for o: String in dados.origens:
			_opcao(dados.origens[o], 276, false, escolher_origem.bind(o), lista).set_meta("origem", o)
		linha("Até %d. Não vale nota, só comentário." % MAX_ORIGENS, lista)
		_pintar_escolhas()
		return
	for d: String in areas[a]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 3)
		lista.add_child(h)
		linha(d, h).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for principal: bool in [true, false]:
			var b := _opcao("P" if principal else "D", 28, false, escolher.bind(d, principal), h)
			b.alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.set_meta("de", [d, principal])
	_pintar_escolhas()

func _pintar_escolhas() -> void:
	for b: Button in lista.find_children("*", "Button", true, false):
		if b.has_meta("origem"):
			pintar(b, cor if b.get_meta("origem") in rascunho.origem else VAZIO)
			continue
		var de: Array = b.get_meta("de")
		pintar(b, cor if (rascunho.principal == de[0] if de[1] else de[0] in rascunho.diferenciais) else VAZIO)

func escolher(d: String, principal: bool) -> void:
	if principal:
		rascunho.principal = "" if rascunho.principal == d else d
		rascunho.diferenciais.erase(d)
	elif d in rascunho.diferenciais:
		rascunho.diferenciais.erase(d)
	elif rascunho.diferenciais.size() >= MAX_DIFERENCIAIS:
		aviso.text = "No máximo %d. Tire um para pôr outro." % MAX_DIFERENCIAIS
		return
	else:
		rascunho.diferenciais.append(d)
		if rascunho.principal == d:
			rascunho.principal = ""
	aviso.text = ""
	_pintar_escolhas()
	_mostrar_escolhidos()

func escolher_origem(o: String) -> void:
	aviso.text = ""
	if o in rascunho.origem:
		rascunho.origem.erase(o)
	elif rascunho.origem.size() >= MAX_ORIGENS:
		aviso.text = "No máximo %d. Tire uma para pôr outra." % MAX_ORIGENS
		return
	else:
		rascunho.origem.append(o)
	_pintar_escolhas()
	_mostrar_escolhidos()

func _mostrar_escolhidos() -> void:
	_limpar(resumo)
	linha("Principal", resumo, TITULO)
	linha(rascunho.principal if rascunho.principal != "" else "Escolha com P.", resumo)
	if rascunho.principal != "":
		_opcao("Certeza: " + rascunho.certeza.to_lower(), 158, false, _virar_certeza, resumo).alignment = HORIZONTAL_ALIGNMENT_CENTER
	linha("Diferenciais e outros", resumo, TITULO)
	for d: String in rascunho.diferenciais:
		linha(d, resumo)
	if rascunho.diferenciais.is_empty():
		linha("Escolha com D, até %d." % MAX_DIFERENCIAIS, resumo)
	if ficha.caso.has("origem"):
		linha("De onde veio esta volta", resumo, TITULO)
		for o: String in rascunho.origem:
			linha(dados.origens[o], resumo)
		if rascunho.origem.is_empty():
			linha("Ainda sem resposta.", resumo)

func _virar_certeza() -> void:
	rascunho.certeza = "Confirmado" if rascunho.certeza == "Hipótese" else "Hipótese"
	_mostrar_escolhidos.call_deferred()

func _seguir() -> void:
	if rascunho.principal == "":
		aviso.text = "Falta a principal. \"A esclarecer\" também vale."
	else:
		pediu_aba.emit("Plano")

# ---------- plano
func _plano() -> void:
	var y := 132.0
	for p: String in PARTES:
		menu[p] = item(p, PARTES[p], y, _ir_para.bind(p))
		y += 29
	lista = coluna(Rect2(DIREITA, 38, 290, 282))
	var b := botao("Encerrar consulta", Rect2(460, 322, 172, 26), _confirmar)
	b.icon = load("res://arte/icones/certo.png")
	pintar(b, cor)
	abrir_parte(parte)

func abrir_parte(p: String) -> void:
	if p != parte:
		escrevendo = ""
	parte = p
	_limpar(lista)
	match p:
		"Remédios": _remedios()
		"Exames":
			var por_grupo := {}
			for e: String in dados.exames:
				por_grupo.get_or_add(dados.exames[e].grupo, []).append(e)
			for g: String in por_grupo:
				if _grupo(g, por_grupo[g].filter(func(e: String) -> bool: return e in rascunho.exames).size()):
					for e: String in por_grupo[g]:
						var b := _marcavel("exames", e)
						_ao_canto(b, _espera(e), APAGADO)
						if e.length() > 34: # em duas linhas, para não encostar no prazo
							b.text = e.insert(e.rfind(" ", 30), "\n").replace("\n ", "\n")
							b.custom_minimum_size.y = 42
		"Cuidados":
			for grupo: String in dados.cuidados:
				if _grupo(grupo, dados.cuidados[grupo].filter(func(c: String) -> bool: return c in rascunho.cuidados).size()):
					for c: String in dados.cuidados[grupo]:
						_marcavel("cuidados", c)
		"Retorno":
			linha("A pessoa volta em", lista, TITULO)
			for par: Array in dados.retornos:
				_opcao(par[0], 276, int(par[1]) == rascunho.retorno, _retornar.bind(int(par[1])), lista)
	_resumir()

func _ir_para(p: String) -> void: # clicar em Remédios com uma linha aberta volta à lista
	escrevendo = ""
	abrir_parte(p)

func _grupo(nome: String, marcados: int) -> bool: # o título abre e fecha a lista dele; diz se está aberta
	var chave := "%s/%s" % [parte, nome]
	var aberto: bool = abertos.get(chave, false)
	var b := _opcao("%s %s%s" % ["-" if aberto else "+", nome, "  (%d)" % marcados if marcados else ""], 276, false, func() -> void: pass, lista)
	b.add_theme_color_override("font_color", TITULO)
	b.pressed.connect(func() -> void:
		abertos[chave] = not aberto
		abrir_parte.call_deferred(parte))
	return aberto

func _remedios() -> void:
	if escrevendo != "":
		_escrever_linha()
		return
	if ficha.ja_usa():
		linha("Já usa. Clique para mudar.", lista, TITULO)
	for r: String in ficha.ja_usa():
		var b := _opcao("", 276, false, func() -> void: pass, lista)
		b.pressed.connect(_mexer.bind(r, b))
		_escrever_uso(r, b)
		if rascunho.escada.has(r):
			var e := Escada.new()
			e.nome = r
			e.escada = rascunho.escada[r]
			e.mudou.connect(_resumir)
			lista.add_child(e)
	for grupo: String in dados.remedios:
		if not _grupo(grupo, dados.remedios[grupo].filter(func(r: String) -> bool: return rascunho.remedios.has(r)).size()):
			continue
		for r: String in dados.remedios[grupo]:
			var b := _opcao(r, 276, rascunho.remedios.has(r), func() -> void: pass, lista)
			b.pressed.connect(_receitar.bind(r))
			_ao_canto(b, agenda.farmacia.situacao(r), Color("b0402f") if agenda.farmacia.tem(r) == 0 else APAGADO) # o que há na farmácia da UBS

func _ao_canto(b: Button, texto: String, tom: Color) -> void: # um recado curto, à direita do nome
	var l := Label.new()
	l.name = "Tem"
	l.text = texto
	l.add_theme_color_override("font_color", tom)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.position = Vector2(166, 4)
	l.size = Vector2(102, 18)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)

func _espera(e: String) -> String: # quanto o resultado demora, com a prioridade que você já marcou
	var n := ficha.espera(e, "Pedir com prioridade e acompanhar" in rascunho.cuidados)
	return "1 dia" if n == 1 else "%d dias" % n

func _receitar(r: String) -> void: # abre a linha da receita, em branco na primeira vez
	if not rascunho.receitas.has(r):
		rascunho.receitas[r] = Receita.nova()
	escrevendo = r
	_anotar_receita()
	abrir_parte.call_deferred("Remédios")

func _escrever_linha() -> void:
	var e := PainelReceita.new()
	lista.add_child(e)
	e.montar(self, escrevendo, rascunho.receitas[escrevendo])
	e.mudou.connect(func() -> void:
		_anotar_receita()
		_resumir())
	e.voltou.connect(_fechar_linha)
	e.tirou.connect(func() -> void:
		rascunho.remedios.erase(escrevendo)
		rascunho.receitas.erase(escrevendo)
		_fechar_linha())
	_anotar_receita()

func _anotar_receita() -> void: # a frase curta é o que o prontuário guarda
	rascunho.remedios[escrevendo] = Receita.resumo(escrevendo, rascunho.receitas[escrevendo], ficha.caso)

func _fechar_linha() -> void:
	escrevendo = ""
	abrir_parte.call_deferred("Remédios")

func _mexer(r: String, b: Button) -> void:
	rascunho.em_uso[r] = MEXER[(MEXER.find(rascunho.em_uso.get(r, "Manter")) + 1) % MEXER.size()]
	if int(ficha.caso.get("escada", {}).get(r, 0)) > 0: # quem reduz as gotas diz quanto e quando
		rascunho.escada.erase(r)
		if rascunho.em_uso[r] == "Reduzir":
			rascunho.escada[r] = Escada.reta(int(ficha.caso.escada[r]))
		abrir_parte.call_deferred(parte)
		return
	_escrever_uso(r, b)
	_resumir()

func _escrever_uso(r: String, b: Button) -> void:
	var acao: String = rascunho.em_uso.get(r, "Manter")
	b.text = "%s: %s" % [r, " ".join([acao.to_lower(), ficha.caso.get("doses", {}).get(r, {}).get(acao, "")]).strip_edges()]
	var longo := b.text.length() > 38
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if longo else TextServer.AUTOWRAP_OFF
	b.custom_minimum_size.y = 42 if longo else 26
	pintar(b, cor if acao != "Manter" else VAZIO)

func _marcavel(grupo: String, nome: String) -> Button:
	var b := _opcao(nome, 276, nome in rascunho[grupo], func() -> void: pass, lista)
	b.pressed.connect(func() -> void:
		if nome in rascunho[grupo]:
			rascunho[grupo].erase(nome)
		else:
			rascunho[grupo].append(nome)
		pintar(b, cor if nome in rascunho[grupo] else VAZIO)
		_resumir())
	return b

func _retornar(dias: int) -> void:
	rascunho.retorno = dias
	abrir_parte.call_deferred("Retorno")

func _resumir() -> void: # tudo o que já foi decidido, de uma vez
	aviso.text = ""
	_limpar(resumo)
	var remedios: Array = rascunho.remedios.keys().map(func(r: String) -> String: return (r + " " + rascunho.remedios[r]).strip_edges())
	var mexidos: Array = rascunho.em_uso.keys().filter(func(r: String) -> bool: return rascunho.em_uso[r] != "Manter").map(func(r: String) -> String: return "%s %s%s" % [rascunho.em_uso[r], r.to_lower(), ": " + Escada.em_texto(rascunho.escada[r]) if rascunho.escada.has(r) else ""])
	var quantos := {"Remédios": mexidos.size() + remedios.size(), "Exames": rascunho.exames.size(), "Cuidados": rascunho.cuidados.size(), "Retorno": 0}
	for p: String in menu:
		menu[p].text = p + ("  %d" % quantos[p] if quantos[p] else "")
		pintar(menu[p], cor if p == parte else VAZIO)
	if escrevendo != "" and lista.get_child_count() and lista.get_child(0) is PainelReceita: # com uma linha aberta, a frase dela
		lista.get_child(0).escrever(resumo)
		return
	linha("Hipótese principal", resumo, TITULO)
	linha(rascunho.principal if rascunho.principal != "" else "Falta escolher.", resumo)
	for x: Array in [["Remédios", mexidos + remedios], ["Exames", rascunho.exames.map(func(e: String) -> String: return "%s, em %s" % [e, _espera(e)])], ["Cuidados", rascunho.cuidados]]:
		if x[1]:
			linha(x[0], resumo, TITULO)
			for t: String in x[1]:
				linha(t, resumo)
	linha("Retorno", resumo, TITULO)
	var volta: Array = dados.retornos.filter(func(par: Array) -> bool: return int(par[1]) == rascunho.retorno)
	linha(volta[0][0] if volta else "Falta escolher.", resumo)

func _confirmar() -> void:
	if rascunho.principal == "":
		aviso.text = "Falta a principal, na aba Diagnóstico."
	elif rascunho.escada.values().any(func(e: Dictionary) -> bool: return Escada.ritmo(e) == "reta"):
		abrir_parte("Remédios")
		aviso.text = "Falta puxar a escada das gotas para baixo."
	elif rascunho.retorno < 0:
		abrir_parte("Retorno")
		aviso.text = "Escolha quando a pessoa volta."
	else:
		_entregar()

func _entregar() -> void: # a folha, antes de a pessoa sair com ela
	var f := FolhaDaReceita.new()
	add_child(f)
	f.montar(self, rascunho)
	f.assinou.connect(func() -> void: confirmou.emit(rascunho.duplicate(true)))
