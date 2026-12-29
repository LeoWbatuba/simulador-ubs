extends Painel
# A conversa, com a pessoa no centro da tela: assuntos à esquerda, poucas falas suas à direita, a resposta embaixo.
# Os assuntos são sempre os mesmos. O que ela responde abre perguntas de aprofundamento, que vêm primeiro.
signal expressao(cara: String)
signal falou(quem: String) # o nome de quem respondeu: a pessoa atendida ou quem veio junto

const POR_VEZ := 4
const DIREITA := 420.0
const LARGURA := 212.0
const TOPO := 46.0

var tema := ""
var inicio := 0 # primeira pergunta mostrada, quando não cabem todas
var ultima := "" # id da última pergunta feita
var abas := {}
var escolhas: Array[Button] = []
var r_voce: Label
var r_nome: Label
var r_resposta: Label

func _ready() -> void:
	gasta_tempo = true
	size = Vector2(640, 360)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var y := TOPO
	for t: String in ficha.caso.perguntas:
		var b := _balao(t, Rect2(8, y, 92, 28), abrir.bind(t))
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		abas[t] = b
		y += 33
	var fala := Panel.new()
	fala.position = Vector2(8, 272)
	fala.size = Vector2(624, 82)
	fala.add_theme_stylebox_override("panel", _papel(Color("fffdf4", 0.95)))
	add_child(fala)
	r_voce = rotulo("", Vector2(20, 276), 600)
	r_voce.add_theme_color_override("font_color", Color("5a6478"))
	r_nome = rotulo("", Vector2(20, 312))
	r_nome.add_theme_color_override("font_color", Color("5d4180"))
	r_resposta = rotulo("O que você quer perguntar?", Vector2(20, 312), 600)
	r_hora = rotulo("", Vector2(496, 12))
	r_hora.add_theme_color_override("font_color", PAPEL)
	r_hora.add_theme_color_override("font_outline_color", TINTA)
	r_hora.add_theme_constant_override("outline_size", 6)
	_balao("?", Rect2(578, 8, 24, 28), pediu_ajuda.emit).alignment = HORIZONTAL_ALIGNMENT_CENTER
	_balao("X", Rect2(608, 8, 24, 28), fechar).alignment = HORIZONTAL_ALIGNMENT_CENTER
	abrir("Queixa" if ficha.caso.perguntas.has("Queixa") else ficha.caso.perguntas.keys()[0])

func _papel(cor: Color) -> StyleBoxFlat:
	var s := caixa(cor, 2)
	s.set_corner_radius_all(6)
	s.content_margin_left = 10
	return s

func _balao(texto: String, area: Rect2, acao: Callable, cor := Color("fffdf4", 0.9)) -> Button:
	var b := botao(texto, area, acao)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_stylebox_override("normal", _papel(cor))
	b.add_theme_stylebox_override("hover", _papel(Color("ffe2ad")))
	b.add_theme_stylebox_override("pressed", _papel(Color("f5c97a")))
	return b

func abrir(t: String) -> void:
	tema = t
	inicio = 0
	for nome: String in abas:
		abas[nome].add_theme_stylebox_override("normal", _papel(Color("8fcbbd", 0.95) if nome == t else Color("fffdf4", 0.75)))
	_listar()

func perguntar(q: Dictionary) -> void:
	if q.has("jeitos") and q.id not in ficha.perguntas:
		_limpar()
		for j: Dictionary in q.jeitos:
			_escolha(j.pergunta, _dizer.bind(q, j))
		_escolha("Voltar", _listar, Color("dfe6ea", 0.9))
		return
	_dizer(q, {})

func _dizer(q: Dictionary, jeito: Dictionary) -> void:
	var r := ficha.perguntar(q, jeito)
	ultima = q.id
	inicio = 0
	expressao.emit(r.expressao)
	_falar("Você: " + r.pergunta, r.resposta, r.get("quem", ""))
	if r.get("reacoes", []) and q.id not in ficha.reagidas:
		_limpar()
		for reacao: Dictionary in r.reacoes:
			_escolha(reacao.texto, _reagir.bind(q, reacao))
		return
	_listar()

func _reagir(q: Dictionary, reacao: Dictionary) -> void:
	ficha.reagir(q.id, reacao)
	if reacao.get("fala", "") != "":
		_falar(reacao.texto, reacao.fala)
	expressao.emit(reacao.get("expressao", "baixo"))
	_listar()

func _falar(voce: String, resposta: String, quem := "") -> void:
	if quem == "":
		quem = ficha.caso.get("quem_fala", ficha.caso.nome)
	falou.emit(quem)
	r_voce.text = voce
	r_nome.text = quem + ":"
	r_nome.reset_size()
	r_resposta.text = resposta
	r_resposta.position.x = 28 + r_nome.get_minimum_size().x
	r_resposta.size.x = 612 - r_resposta.position.x

func _listar() -> void:
	_limpar()
	var disponiveis: Array = ficha.caso.perguntas[tema].filter(func(q: Dictionary) -> bool:
		return not q.has("depende_de") or q.depende_de in ficha.perguntas)
	var novas := disponiveis.filter(func(q: Dictionary) -> bool: return q.id not in ficha.perguntas)
	var puxadas := novas.filter(func(q: Dictionary) -> bool: return ultima != "" and q.get("depende_de", "") == ultima)
	var ordem := puxadas + novas.filter(func(q: Dictionary) -> bool: return q not in puxadas) \
		+ disponiveis.filter(func(q: Dictionary) -> bool: return q.id in ficha.perguntas)
	if inicio >= ordem.size():
		inicio = 0
	for q: Dictionary in ordem.slice(inicio, inicio + POR_VEZ):
		var feita: bool = q.id in ficha.perguntas
		_escolha(("* " if feita else "") + q.botao, perguntar.bind(q),
			Color("ffe2ad", 0.95) if q in puxadas else Color("dfe6ea", 0.7) if feita else Color("fffdf4", 0.92)).set_meta("nome", q.rotulo)
	if ordem.size() > POR_VEZ:
		var paginas := ceili(ordem.size() / float(POR_VEZ))
		var b := _escolha("Outras perguntas  %d/%d" % [inicio / POR_VEZ + 1, paginas], _virar, Color("fffdf4", 0.5))
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER

func _virar() -> void:
	inicio += POR_VEZ
	_listar()

func _limpar() -> void:
	for b in escolhas:
		b.queue_free()
		remove_child(b)
	escolhas.clear()

func _escolha(texto: String, acao: Callable, cor := Color("fffdf4", 0.92)) -> Button: # a altura acompanha o texto
	var alto := get_theme_font("font", "Button").get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, LARGURA - 22, 16).y
	var linhas := roundi(alto / get_theme_font("font", "Button").get_height(16))
	var y := TOPO
	if escolhas:
		y = escolhas[-1].position.y + escolhas[-1].size.y + 6
	var b := _balao(texto, Rect2(DIREITA, y, LARGURA, 14 + 16 * linhas), acao, cor)
	if linhas > 1:
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	escolhas.append(b)
	return b
