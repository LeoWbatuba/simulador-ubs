extends Painel
# O painel do modo desenvolvedor (F2): escolher quem atender e em que ponto da história, mexer no dia e nos números, e ir direto a um recurso.
signal pediu(acao: String, valor: Variant)

const PARTES := {"Paciente": "pessoais", "Consulta": "prontuario", "Pressão": "medidas", "Exame": "fisico", "Dia e números": "relogio"}
const IR := [["Conversa", "queixa"], ["Exame físico", "fisico"], ["Maca", "fisico"], ["Pressão", "medidas"], ["Balança", "medidas"], ["Papel", "nota"], ["Armário", "plano"],
	["Prontuário", "prontuario"], ["Exames", "exames"], ["Diagnóstico", "diagnostico"], ["Plano", "plano"]]
const COR := Color("f0b665")
const APAGADO := Color("5a6478")

static var parte := "Paciente"
static var escolhido := ""
static var procurado := ""
static var area := ""
static var abertos := {} # frase: aberto ou não
static var revelar := false

var agenda: Agenda
var parado := false
var folha: Control
var lista_de_gente: VBoxContainer

func _ready() -> void:
	montar("Modo desenvolvedor", Rect2(8, 8, 624, 344))
	r_hora.hide()
	var x := 12.0
	for p: String in PARTES:
		var b := botao(p, Rect2(x, 34, 116, 28), abrir.bind(p))
		b.icon = load("res://arte/icones/%s.png" % PARTES[p])
		b.set_meta("parte", p)
		x += 121
	abrir(parte)

func abrir(p: String) -> void:
	parte = p
	corpo = null
	if folha:
		folha.free()
	for b: Button in find_children("*", "Button", false, false):
		if b.has_meta("parte"):
			pintar(b, COR if b.get_meta("parte") == p else Color("dfe6ea"))
	folha = Control.new()
	folha.size = size
	folha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(folha)
	corpo = folha
	match p:
		"Paciente": _pacientes()
		"Consulta": _consulta()
		"Pressão": _treino()
		"Exame": _coracoes()
		"Dia e números": _dia()
	corpo = null

func _titulo(t: String, onde: Vector2) -> void:
	rotulo(t, onde).add_theme_color_override("font_color", Color("9c4f3f"))

func _acao(texto: String, area: Rect2, acao: String, valor: Variant = null, pai: Node = null) -> Button:
	var b := botao(texto, area, func() -> void: pediu.emit(acao, valor), pai)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	return b

# ---------- quem atender
func _pacientes() -> void:
	if escolhido == "" or not agenda.pacientes.has(escolhido):
		escolhido = agenda.atual if agenda.atual != "" else agenda.pacientes.keys()[0]
	var busca := LineEdit.new()
	busca.position = Vector2(12, 70)
	busca.size = Vector2(150, 26)
	busca.placeholder_text = "Buscar por nome"
	busca.text = procurado
	busca.text_changed.connect(func(t: String) -> void:
		procurado = t
		_listar())
	corpo.add_child(busca)
	justo(botao("Área: " + (area if area else "todas"), Rect2(168, 70, 142, 26), _outra_area))
	lista_de_gente = coluna(Rect2(12, 102, 298, 232))
	_listar()
	_comecos()

func _outra_area() -> void:
	var todas := [""]
	for id: String in agenda.pacientes:
		if agenda.pacientes[id].tema not in todas:
			todas.append(agenda.pacientes[id].tema)
	area = todas[(todas.find(area) + 1) % todas.size()]
	abrir.call_deferred(parte)

func _grupos() -> Dictionary: # a frase de entrada: [ids]
	var g := {}
	for id: String in agenda.pacientes:
		var p: Dictionary = agenda.pacientes[id]
		if (area and p.tema != area) or (procurado.strip_edges() and not Verbetes.normal(p.nome).contains(Verbetes.normal(procurado.strip_edges()))):
			continue
		var frase: String = p.queixa if p.curta else "Casos longos"
		if not g.has(frase):
			g[frase] = []
		g[frase].append(id)
	return g

func _listar() -> void:
	for c in lista_de_gente.get_children():
		c.queue_free()
		lista_de_gente.remove_child(c)
	var g := _grupos()
	for frase: String in g:
		var aberto: bool = abertos.get(frase, escolhido in g[frase]) or procurado.strip_edges() != ""
		var b := botao("%s %s (%d)" % ["-" if aberto else "+", frase, g[frase].size()], Rect2(0, 0, 282, 26), _abrir_grupo.bind(frase, aberto), lista_de_gente)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text = frase
		pintar(b, Color("cfe6df"))
		if aberto:
			for id: String in g[frase]:
				_pessoa(id)
	if g.is_empty():
		linha("Ninguém com esse nome nesta área.", lista_de_gente, APAGADO)

func _abrir_grupo(frase: String, estava_aberto: bool) -> void:
	abertos[frase] = not estava_aberto
	_listar.call_deferred()

func _pessoa(id: String) -> void:
	var p: Dictionary = agenda.pacientes[id]
	var b := botao("", Rect2(0, 0, 282, 34), _escolher.bind(id), lista_de_gente)
	b.set_meta("id", id)
	pintar(b, COR if id == escolhido else Color("ffffff"))
	rosto(p.retrato, 26, Vector2(4, 2), b)
	for x: Array in [[p.nome.get_slice(",", 0) + ", " + p.identificacao.get_slice(", ", 1).get_slice(" ", 0), 42, TINTA], [_situacao(id), 176, APAGADO]]:
		var l := Label.new()
		l.text = x[0]
		l.position = Vector2(x[1], 9)
		l.add_theme_color_override("font_color", x[2])
		b.add_child(l)

func _situacao(id: String) -> String:
	var dela := agenda.visitas.filter(func(v: Dictionary) -> bool: return v.id == id)
	if not dela.any(func(v: Dictionary) -> bool: return v.get("feita", false)):
		return "não atendido"
	return "acompanhando" if dela.any(func(v: Dictionary) -> bool: return not v.get("feita", false)) else "encerrado"

func _comecos() -> void: # o nome de cada retorno conta o desfecho; por isso só aparece se você pedir
	_titulo("%s: por onde começar" % agenda.pacientes[escolhido].nome, Vector2(322, 74))
	var lista := coluna(Rect2(320, 102, 294, 200))
	_acao("Primeira consulta", Rect2(0, 0, 278, 26), "atender", [escolhido, []], lista)
	var vistas := {}
	for v: Dictionary in TesteRapido.caminhos(escolhido).voltas:
		var qual: int = v.passos.size() + 1
		vistas[qual] = vistas.get(qual, 0) + 1
		_acao("%dª consulta: %s" % [qual, v.mostra] if revelar else "%dª consulta, caminho %d" % [qual, vistas[qual]], Rect2(0, 0, 278, 26), "atender", [escolhido, v.passos, v.get("atendeu", [])], lista)
	if revelar:
		linha("Diagnóstico: " + Ficha.ler(Agenda.caminho(escolhido)).avaliacao.principal.keys()[0], lista, Color("5d4180"))
	justo(botao("Esconder os desfechos" if revelar else "Revelar diagnóstico e desfechos", Rect2(320, 306, 278, 26), _revelar))

func _revelar() -> void:
	revelar = not revelar
	abrir.call_deferred(parte)

func _escolher(id: String) -> void:
	escolhido = id
	revelar = false
	abrir.call_deferred(parte)

# ---------- treinar a medida da pressão
func _treino() -> void:
	_titulo("Um braço para treinar, fora da consulta", Vector2(14, 72))
	var y := 94
	for i in TesteRapido.BRACOS.size():
		_acao(TesteRapido.BRACOS[i][0], Rect2(12, y, 330, 28), "treinar", i)
		y += 32
	_acao("Sortear sem me dizer qual", Rect2(362, 94, 250, 28), "treinar", -1)
	rotulo("Depois de anotar, o jogo compara a sua leitura com a verdadeira e diz o que a técnica estragou. Nada disso gasta o dia nem entra em prontuário.", Vector2(362, 132), 250).add_theme_color_override("font_color", APAGADO)

# ---------- treinar a ausculta
func _coracoes() -> void:
	TesteRapido.lista_de_sons(self, 68, func(nome: String) -> void: pediu.emit("ausculta", nome))

# ---------- a consulta em curso
func _consulta() -> void:
	if ficha == null or ficha.conduta:
		rotulo("Ninguém no consultório. Escolha alguém em Paciente.", Vector2(14, 74))
		return
	rotulo("%s, consulta %d%s" % [ficha.caso.nome, ficha.numero, " (%s)" % ficha.versao if ficha.versao != "" else ""], Vector2(14, 70)).add_theme_color_override("font_color", Color("5d4180"))
	_titulo("Fazer de uma vez", Vector2(14, 92))
	var y := 112
	for a: Array in [["Perguntar tudo", "perguntar"], ["Examinar tudo", "examinar"], ["Preencher o prontuário", "escrever"], ["Encerrar com conduta boa", "encerrar_boa"], ["Encerrar sem tratar", "encerrar_vazia"]]:
		_acao(a[0], Rect2(12, y, 210, 28), a[1])
		y += 32
	_titulo("Ir direto para", Vector2(246, 92))
	var i := 0
	for l: Array in IR:
		_acao(l[0], Rect2(244 + (i % 2) * 150, 112 + (i / 2) * 32, 146, 28), "ir", l[0]).icon = load("res://arte/icones/%s.png" % l[1])
		i += 1
	rotulo("Para ver a devolutiva, encerre de um dos dois jeitos.", Vector2(244, 278), 300).add_theme_color_override("font_color", APAGADO)

# ---------- o dia e os números
func _dia() -> void:
	_titulo("%s, %s" % [Agenda.por_extenso(agenda.hoje), Agenda.hora(agenda.minuto)], Vector2(14, 70))
	var y := 92
	for a: Array in [["Relógio: " + ("parado" if parado else "andando"), "relogio", null], ["Ir para o próximo dia com gente", "pular", 0], ["Pular 1 dia", "pular", 1], ["Pular 1 semana", "pular", 7], ["Pular 4 semanas", "pular", 28]]:
		_acao(a[0], Rect2(12, y, 250, 28), a[1], a[2])
		y += 32
	rotulo("Quem faltar num dia pulado vem no dia de chegada.", Vector2(14, y + 4), 250).add_theme_color_override("font_color", APAGADO)
	_titulo("Alguém passa mal na sala de espera", Vector2(14, y + 30))
	y += 52
	for id: String in Urgencia.dados.pessoas:
		var p: Dictionary = Urgencia.dados.pessoas[id]
		_acao("%s, %s" % [p.nome, p.quem], Rect2(12, y, 250, 26), "urgencia", id)
		y += 30
	_titulo("Números", Vector2(292, 70))
	y = 92
	_passo("Prestígio", str(agenda.prestigio), "prestigio", [-10, 10], y)
	if ficha and ficha.conduta.is_empty():
		y += 32
		_passo("Vínculo de " + ficha.caso.nome, str(ficha.vinculo), "vinculo", [-1, 1], y)
	for tema: String in ["Saúde mental", "Sono", "Dor"]:
		y += 32
		_passo("Domínio: " + tema.to_lower(), "%d%%" % roundi(agenda.dominio(tema) * 100), "dominio", [[tema, -1], [tema, 1]], y)

func _passo(nome: String, valor: String, acao: String, passos: Array, y: float) -> void:
	rotulo(nome, Vector2(294, y + 6))
	var l := rotulo(valor, Vector2(500, y + 6))
	l.size.x = 44
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_acao("-", Rect2(470, y, 28, 28), acao, passos[0]).alignment = HORIZONTAL_ALIGNMENT_CENTER
	_acao("+", Rect2(546, y, 28, 28), acao, passos[1]).alignment = HORIZONTAL_ALIGNMENT_CENTER
