extends PainelExame
# O exame da marcha: a pessoa se levanta, vai até o fim do corredor, vira e volta, vista de lado e de frente ao mesmo tempo. Também dá para pedir duas quadras.
# De frente, a direita da pessoa fica à esquerda da tela. O jogo não diz o nome do que se vê. Quem sabe é Marcha.

const DE_LADO := Rect2(12, 36, 366, 186)
const DE_FRENTE := Rect2(384, 36, 228, 186)
const PEQUENA := Rect2(12, 36, 238, 236) # enquanto você descreve
const PERTO := 2 # pontos da vista para cada ponto do painel

var sala: Sala
var corredor: Passarela
var viu := {} # "ida", "volta", "quadras"
var de_frente := false # qual vista fica na página de descrever
var _telas := {}
var _lados := [] # as letras da vista de frente
var _escuro: ColorRect
var _legenda: Label
var _espera := 0.0 # segundos até a pessoa aparecer, depois das duas quadras

func _ready() -> void:
	gasta_tempo = treino.is_empty()
	montar("Exame da marcha", Rect2(8, 8, 624, 344))
	var caso: Dictionary = {"id": "marcha_" + treino.id, "andar": treino.andar} if treino else ficha.caso
	corredor = Passarela.new(sala, caso)
	add_child(corredor)
	corredor.chegou.connect(_sentou)
	for v: Array in [["lado", corredor.ao_lado], ["frente", corredor.na_frente]]:
		var m := Panel.new()
		m.add_theme_stylebox_override("panel", caixa(Color("cfe6df"), 2))
		m.clip_contents = true
		m.gui_input.connect(_na_vista)
		add_child(m)
		var t := TextureRect.new()
		t.texture = v[1].get_texture()
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.position = Vector2(2, 2)
		m.add_child(t)
		_telas[v[0]] = m
	_escuro = ColorRect.new()
	_escuro.color = TINTA
	_escuro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_escuro.z_index = 1
	add_child(_escuro)
	_legenda = rotulo("Duas quadras depois", Vector2.ZERO)
	_legenda.add_theme_color_override("font_color", PAPEL)
	_legenda.reparent(_escuro, false)
	_escuro.hide()
	_direita = Control.new()
	add_child(_direita)
	_abrir_pagina("examinar")

func paginas() -> Dictionary:
	return {"examinar": _pagina_de_examinar, "descrever": _pagina_de_descrever}

func _por_tela(qual: String, onde: Rect2) -> void:
	var m: Panel = _telas[qual]
	m.position = onde.position
	m.size = onde.size
	m.get_child(0).size = onde.size - Vector2(4, 4)
	m.visible = onde.size.x > 0

func _arrumar() -> void:
	if _pagina == "examinar":
		_por_tela("lado", DE_LADO)
		_por_tela("frente", DE_FRENTE)
		corredor.tamanho((DE_LADO.size - Vector2(4, 4)) * PERTO, (DE_FRENTE.size - Vector2(4, 4)) * PERTO)
	else:
		_por_tela("frente" if de_frente else "lado", PEQUENA)
		_por_tela("lado" if de_frente else "frente", Rect2())
		corredor.tamanho((PEQUENA.size - Vector2(4, 4)) * PERTO, (PEQUENA.size - Vector2(4, 4)) * PERTO)
	_escuro.position = DE_LADO.position if _pagina == "examinar" else PEQUENA.position
	_escuro.size = Vector2(DE_FRENTE.end.x - DE_LADO.position.x, DE_LADO.size.y) if _pagina == "examinar" else PEQUENA.size
	_legenda.position = _escuro.size / 2.0 - Vector2(66, 10)

func _pagina_de_examinar() -> void:
	_arrumar()
	_lados.clear()
	for x: float in [6.0, 214.0]:
		var r := rotulo("", DE_FRENTE.position + Vector2(x, 4))
		_lados.append(r)
		r.add_theme_color_override("font_outline_color", PAPEL)
		r.add_theme_constant_override("outline_size", 4)
	_b.andar = botao("Pedir que vá até o fim e volte", Rect2(12, 230, 206, 24), pedir_que_ande)
	_b.quadras = botao("Andar duas quadras", Rect2(222, 230, 146, 24), pedir_duas_quadras)
	if treino or ficha.dificuldade == "simples":
		_b.devagar = botao("Ver mais devagar", Rect2(372, 230, 130, 24), _mudar_o_ritmo)
	_r_aviso = rotulo("", Vector2(14, 262), 436)
	if treino:
		_botoes_do_treino()
		_b.outro.text = "Outra marcha"
		avisar(treino.procure if treino.get("mostra", true) else "Que marcha é esta?")
	else:
		_b.descrever = botao("Descrever o que vi", Rect2(458, 282, 154, 24), _abrir_pagina.bind("descrever"))
		_b.normal = botao("Marcha normal", Rect2(458, 310, 154, 24), dizer_que_esta_normal)
		avisar("Olhe desde a hora em que se levanta: os pés, os braços, o tronco e a virada.")

func _pagina_de_descrever() -> void:
	_arrumar()
	var y := 34.0
	for f: Array in [["Levantar", "levantar", Marcha.LEVANTAR], ["Passo", "passo", Marcha.PASSO], ["Apoio", "apoio", Marcha.APOIO], ["Base", "base", Marcha.BASE], ["Tronco", "tronco", Marcha.TRONCO],
			["Braço D", "braco_direita", Marcha.BRACO], ["Braço E", "braco_esquerda", Marcha.BRACO], ["Pé D", "pe_direita", Marcha.PE], ["Pé E", "pe_esquerda", Marcha.PE], ["Virada", "virada", Marcha.VIRADA], ["Parada", "pausa", Marcha.PAUSA]]:
		_linha(f[0], y, f[2].keys().map(func(o: String) -> Array: return [f[2][o][0], "%s=%s" % [f[1], o], _escolher.bind(f[1], o)]))
		y += 20.0
	_linha("Caminho", y, Marcha.CAMINHO.keys().map(func(o: String) -> Array: return [Marcha.CAMINHO[o][0], "caminho_" + o, _marcar.bind(o)]))
	_r_aviso = rotulo("", Vector2(14, 276), 436)
	_b.voltar = botao("Voltar", Rect2(458, 282, 154, 24), _abrir_pagina.bind("examinar"))
	_b.anotar = botao("Anotar", Rect2(458, 310, 154, 24), func() -> void: registrar(descricao))

func _linha(titulo: String, y: float, opcoes: Array) -> void: # como _fila, mais baixa, porque são doze
	rotulo(titulo, Vector2(260, y - 1))
	var x := 322.0
	for o: Array in opcoes:
		var largo: float = 14.0 + 6.4 * o[0].length()
		_b[o[1]] = botao(o[0], Rect2(x, y, largo, 19), o[2])
		x += largo + 3.0

# ---------- o que você pede
func pedir_que_ande() -> void:
	_espera = 0.0
	_escuro.hide()
	corredor.andar()
	if not treino:
		avisar("\"Vá até o fim do corredor, vire e volte, por favor.\"")

func pedir_duas_quadras() -> void:
	corredor.sentar()
	_escuro.show()
	_espera = 1.3
	if not treino:
		avisar("\"Agora ande como na rua, umas duas quadras. Eu acompanho.\"")

func _mudar_o_ritmo() -> void:
	corredor.devagar = not corredor.devagar
	_acender()

func _sentou() -> void:
	viu["quadras" if corredor.distante else "volta"] = true

func _na_vista(ev: InputEvent) -> void: # na página de descrever, um clique troca de lado
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and _pagina == "descrever":
		de_frente = not de_frente
		_arrumar()

func _process(delta: float) -> void:
	if _espera > 0.0:
		_espera -= delta
		if _espera <= 0.0:
			_escuro.hide()
			corredor.duas_quadras()
	if _pagina == "examinar": # de frente, a direita dela é a sua esquerda; de costas, é a sua direita
		var rumo := corredor.pessoa.transform.basis.z.x
		for i in 2:
			_lados[i].text = "" if absf(rumo) < 0.6 else "DE"[i if rumo > 0.0 else 1 - i]
	if corredor.andando() and corredor.pessoa.position.x > Passarela.FIM - 0.4:
		viu.ida = true
	if corredor.pessoa.paradas > 0 and corredor.pessoa.fazendo != Pessoa.DESCANSA:
		viu.quadras = true

# ---------- descrever
func _falta_fazer(campo: String) -> String: # não se descreve o que não se viu
	match campo:
		"virada", "caminho": return "" if viu.has("volta") or (campo == "virada" and viu.has("quadras")) else "Você ainda não viu a pessoa ir, virar e voltar até a cadeira."
		"pausa": return "" if viu.has("quadras") else "Para saber se a pessoa para, peça duas quadras."
	return "" if viu.has("ida") else "Peça primeiro que a pessoa ande até o fim do corredor."

func _escolher(campo: String, valor: String) -> void:
	var falta := _falta_fazer(campo)
	if falta:
		avisar(falta)
		return
	if descricao.get(campo, "") == valor:
		descricao.erase(campo)
	else:
		descricao[campo] = valor
	_acender()

func _marcar(o: String) -> void:
	var falta := _falta_fazer("caminho")
	if falta:
		avisar(falta)
		return
	var g: Array = descricao.get_or_add("caminho", [])
	if o in g:
		g.erase(o)
	else:
		g.append(o)
	_acender()

func dizer_que_esta_normal() -> void: # só vale para o que foi visto
	if not viu.has("volta"):
		avisar(_falta_fazer("virada"))
		return
	var d := Marcha.normal()
	if not viu.has("quadras"):
		d.erase("pausa")
	registrar(d)

func registrar(d: Dictionary) -> void:
	if not Marcha.pronta(d):
		return
	ficha.descrever(Marcha.MARCHA, d)
	fechar()

func _ligados() -> Array:
	var l: Array = descricao.get("caminho", []).map(func(o: String) -> String: return "caminho_" + o)
	if corredor.devagar:
		l.append("devagar")
	return l

func _acender() -> void:
	super()
	if _b.has("anotar"):
		_b.anotar.disabled = not Marcha.pronta(descricao)
		avisar(Marcha.em_texto(descricao) if Marcha.pronta(descricao) else "Marque o que você viu. Clique na imagem para trocar de lado. O que ficar em branco não entra no prontuário.")
