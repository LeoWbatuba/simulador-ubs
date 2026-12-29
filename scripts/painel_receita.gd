class_name PainelReceita
extends VBoxContainer
# Uma linha da receita, preenchida com botões. A fita mostra em que horas a pessoa vai tomar, e a frase é a que vai para a folha.
signal mudou
signal voltou
signal tirou

const PRAZOS := [3, 5, 7, 10, 14, 30, 60]
const CANETA := Color("3a639f")

var painel: Computador # a aba Plano
var ficha: Ficha
var remedio := ""
var l: Dictionary # a mesma do rascunho: o que muda aqui muda lá
var fita: Fita
var bula := false # o bulário está aberto
var _botoes := [] # [botão, se está ligado]
var _quanto: Label
var _maximo: Label

func montar(p: Computador, r: String, linha: Dictionary) -> void:
	painel = p
	ficha = p.ficha
	remedio = r
	l = linha
	add_theme_constant_override("separation", 3)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var d := Receita.de(r)
	var h := _fila()
	_botao("Lista", 44, voltou.emit, h)
	var nome := Label.new()
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nome.clip_text = true
	nome.text = r
	nome.add_theme_color_override("font_color", Computador.TITULO)
	h.add_child(nome)
	_botao("Tirar", 42, tirou.emit, h)
	h = _fila()
	for i in d.ap.size():
		_escolha(d.ap[i][0], func() -> void: l.ap = i, func() -> bool: return int(l.ap) == i, h)
	var folga := Control.new()
	folga.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(folga)
	_escolha("Bulário", func() -> void: bula = not bula, func() -> bool: return bula, h)
	fita = Fita.new()
	add_child(fita)
	h = _fila()
	_botao("-", 22, _quantos.bind(-1), h)
	_quanto = _numero(100, h)
	_botao("+", 22, _quantos.bind(1), h)
	if Receita.na_ubs(r):
		l.quando = ["única"]
		_quanto.custom_minimum_size.x = 80
		_solto("aplicar hoje, aqui na UBS", h)
	else:
		_escolha("Dose única", func() -> void:
			l.quando = [] if l.quando == ["única"] else ["única"]
			l.se = false
			l.max = 0
			l.dias = 0, func() -> bool: return l.quando == ["única"], h)
		h = _fila()
		for t: Array in [["Manhã", "manhã"], ["Almoço", "almoço"], ["Noite", "noite"]]:
			_escolha(t[0], _turno.bind(t[1]), func() -> bool: return t[1] in l.quando, h)
		_escolha("1 vez por dia", _de_uma.bind("1 vez"), func() -> bool: return l.quando == ["1 vez"], h)
		h = _fila()
		_solto("De", h)
		for i: String in Receita.HORAS:
			_escolha("%s em %s h" % [i.trim_suffix("h"), i.trim_suffix("h")], _de_uma.bind(i), func() -> bool: return l.quando == [i], h)
		h = _fila()
		_escolha("Se precisar", func() -> void:
			l.se = not l.se
			l.max = 0, func() -> bool: return l.se, h)
		_solto("máximo", h)
		_botao("-", 22, _no_maximo.bind(-1), h)
		_maximo = _numero(52, h)
		_botao("+", 22, _no_maximo.bind(1), h)
		h = _fila()
		_solto("Dias", h)
		for n: int in PRAZOS:
			_escolha(str(n), _prazo.bind(n), func() -> bool: return int(l.dias) == n, h)
		h = _fila()
		_escolha("Até voltar", _prazo.bind(Receita.ATE_VOLTAR), func() -> bool: return int(l.dias) == Receita.ATE_VOLTAR, h)
		_escolha("Uso contínuo", _prazo.bind(Receita.CONTINUO), func() -> bool: return int(l.dias) == Receita.CONTINUO, h)
		if d.via == "pela boca":
			for c: Array in [["Jejum", "jejum"], ["Com comida", "com"]]:
				_escolha(c[0], func() -> void: l.comida = "" if l.comida == c[1] else c[1], func() -> bool: return l.comida == c[1], h)
	_atualizar()

func _fila() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 3)
	add_child(h)
	return h

func _botao(texto: String, largura: float, acao: Callable, pai: Node) -> Button:
	var b := painel.botao(texto, Rect2(0, 0, largura, 22), acao, pai)
	Painel.justo(b)
	return b

func _escolha(texto: String, acao: Callable, ligada: Callable, pai: Node) -> void:
	var largura := get_theme_font("font", "Button").get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 10
	_botoes.append([_botao(texto, largura, func() -> void:
		acao.call()
		_atualizar(), pai), ligada])

func _solto(texto: String, pai: Node) -> Label:
	var s := Label.new()
	s.text = texto
	pai.add_child(s)
	return s

func _numero(largura: float, pai: Node) -> Label:
	var n := _solto("", pai)
	n.custom_minimum_size.x = largura
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.add_theme_color_override("font_color", CANETA)
	return n

func escrever(resumo: VBoxContainer) -> void: # à direita, a frase que vai para a folha
	painel.linha("Vai para a folha", resumo, Computador.TITULO)
	painel.linha(Receita.titulo(remedio, l), resumo)
	painel.linha(Receita.frase(remedio, l, ficha.caso, "____"), resumo, CANETA)
	var q := Receita.quantidade(remedio, l, maxi(painel.rascunho.retorno, 0))
	for t: String in ["Entregar %s." % q if q != "" and not Receita.na_ubs(remedio) else "", Receita.papel(remedio)]:
		if t != "":
			painel.linha(t, resumo, Computador.APAGADO)
	if bula:
		painel.linha("Bulário", resumo, Computador.TITULO)
		painel.linha(Receita.de(remedio).bula, resumo, Color("6b4f96"))

func _quantos(mais: int) -> void:
	var passo: int = Receita.de(remedio).passo
	l.n = clampi(int(l.n) + mais * passo, passo if passo > 1 else 1, 60 if passo > 1 or Receita.de(remedio).forma[0] == "gota" else 6)
	_atualizar()

func _no_maximo(mais: int) -> void: # mexer no máximo já quer dizer que é só se precisar
	var passo := int(l.n) if int(l.max) + mais * int(l.n) >= 0 else int(l.max)
	l.max = clampi(int(l.max) + mais * passo, 0, 60)
	l.se = true
	if l.quando == ["única"]:
		l.quando = []
	_atualizar()

func _turno(t: String) -> void: # manhã, almoço e noite se somam
	var q: Array = l.quando.filter(func(x: String) -> bool: return Receita.TURNOS.has(x))
	if t in q:
		q.erase(t)
	else:
		q.append(t)
	l.quando = q
	_atualizar()

func _de_uma(q: String) -> void:
	l.quando = [] if l.quando == [q] else [q]

func _prazo(n: int) -> void:
	l.dias = 0 if int(l.dias) == n else n
	if l.quando == ["única"]:
		l.quando = []

func _atualizar() -> void:
	for b: Array in _botoes:
		Painel.pintar(b[0], painel.cor if b[1].call() else Computador.VAZIO)
	_quanto.text = Receita.unidade(remedio, l.n)
	if _quanto.text.length() > 16:
		_quanto.text = Receita.numero(l.n)
	if _maximo:
		_maximo.text = "%s por dia" % Receita.numero(l.max) if l.max > 0 else "____" if l.se else "-"
	fita.mostrar({remedio: l}, ficha.caso)
	mudou.emit()
