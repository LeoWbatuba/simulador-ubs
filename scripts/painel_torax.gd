extends PainelExame
# O exame do pulmão, de costas e de frente: ouvir o ar, bater com o dedo e sentir a voz. Cada gesto responde a uma pergunta, e só comparar os dois lados dá sentido a eles.
# O jogo não diz o nome do que há. O som é montado na hora por Pulmao, e o traço mostra quando o ar entra e quando sai.

const PONTOS := {
	"costas": {"apice_costas_esquerdo": Vector2(88, 58), "apice_costas_direito": Vector2(148, 58), "meio_costas_esquerdo": Vector2(94, 106), "meio_costas_direito": Vector2(142, 106), "base_costas_esquerdo": Vector2(74, 164), "base_costas_direito": Vector2(162, 164)},
	"frente": {"alto_frente_direito": Vector2(80, 86), "alto_frente_esquerdo": Vector2(156, 86), "lado_direito": Vector2(42, 104), "lado_esquerdo": Vector2(194, 104), "pescoco": Vector2(118, 34)}}
const ONDE := {"apice": "Ápice, acima da escápula.", "meio": "Meio, entre a escápula e a coluna.", "base": "Base, abaixo da escápula.", "alto": "Na frente, abaixo da clavícula.", "lado": "De lado, na linha da axila.", "pescoco": "Na traqueia: aqui o normal é soprado."}
const GESTOS := {"ouvir": ["Estetoscópio", "Um ponto, o mesmo ponto do outro lado, e desce."], "bater": ["Bater com o dedo", "Encoste a mão e bata. Compare com o outro lado."], "sentir": ["Mãos: sentir a voz", "As duas mãos encostadas, à mesma altura. Peça para falar."]}
const PEDIDOS := {"fundo": ["Respirar fundo", 100], "soprar": ["Soprar forte", 90], "tossir": ["Tossir", 56], "falar": ["Trinta e três", 94]}
const CX := 118.0
const VIBRA := 34.0 # tremores por segundo

var pulmao: Pulmao
var maca: Maca
var lado := "costas" # ou "frente"
var gesto := "ouvir"
var ouviu := {} # ponto: segundos ouvindo com o ar andando
var caminho: Array = [] # a ordem em que passou por eles
var bateu := {}
var sentiu := {}
var usou := {}
var _bateu := 9.0 # segundos desde o último golpe
var _bateu_em := Vector2(-99, -99)
var _faltam := 0 # golpes que ainda vão sair, no ritmo
var _tempo := 0.0
var _tonta := false
var _camadas := {}
var _mapa: Control
var _maos: Control
var _desenhos := {}

func _ready() -> void:
	descricao = Torax.vazia()
	var tipo := tipo_de_corpo(ficha.caso)
	var voz: String = "crianca" if tipo == "crianca" else "homem" if tipo == "homem" else "mulher"
	pulmao = Pulmao.new(treino.torax if treino else ficha.caso.get("torax", []), voz, hash(ficha.caso.id))
	motor = pulmao
	comecar("Exame do pulmão")
	var das_costas := "mulher" if tipo == "gestante" else tipo
	_camadas = {"costas": [_camada(das_costas + "_costas"), _camada(das_costas + "_costas_costelas"), _camada(das_costas + "_costas_pano")],
		"frente": [_camada(tipo + "_pele"), _camada(tipo + "_costelas"), _camada(tipo + "_descido")]}
	for l: String in _camadas:
		_camadas[l][0].modulate = cor_da_pele()
		_camadas[l][1].hide()
	for d: String in ["diafragma", "mao_aberta", "mao_encostada", "dedo_que_bate"]:
		_desenhos[d] = load("res://arte/torax/%s.png" % d)
	_mapa = _tela_por_cima(_desenhar_mapa)
	_maos = _tela_por_cima(_desenhar_maos)
	_b.costelas = botao("Costelas", Rect2(LUGAR_DO_CORPO.x + LADO - 64, LUGAR_DO_CORPO.y + LADO - 22, 64, 22), func() -> void:
		usou.costelas = not usou.get("costelas", false)
		_virar())
	usou.costelas = ficha.dificuldade == "simples"
	_fixos = ["costelas"]
	_abrir_pagina("examinar")
	virar_para("costas")
	ligar_som()

func paginas() -> Dictionary:
	return {"examinar": _pagina_de_examinar, "descrever": _pagina_de_descrever}

func _pagina_de_examinar() -> void:
	_janela_ao_vivo("Treino: nada daqui gasta o dia nem entra em prontuário. Use fone, e compare sempre os dois lados.")
	var y := 50.0
	for g: String in GESTOS:
		_b["gesto_" + g] = botao(GESTOS[g][0], Rect2(470, y, 142, 24), pegar.bind(g))
		y += 26
	_b.lado_costas = botao("Costas", Rect2(470, 131, 70, 24), virar_para.bind("costas"))
	_b.lado_frente = botao("Frente", Rect2(542, 131, 70, 24), virar_para.bind("frente"))
	var x := 260.0
	for p: String in PEDIDOS:
		_b["pede_" + p] = botao(PEDIDOS[p][0], Rect2(x, 160, PEDIDOS[p][1], 24), pedir.bind(p))
		x += PEDIDOS[p][1] + 4
	_r_aviso = rotulo("", Vector2(260, 192), 352)
	if treino:
		_botoes_do_treino()
		avisar(treino.procure if treino.get("mostra", true) else "Que pulmão é este?")
	else:
		_b.descrever = botao("Descrever o que achei", Rect2(458, 282, 154, 24), _abrir_pagina.bind("descrever"))
		_b.normal = botao("Pulmão normal", Rect2(458, 310, 154, 24), registrar.bind(Torax.normal()))
		avisar(("%s: \"%s\" Hoje o exame é na cadeira. " % [ficha.caso.nome, na_cadeira] if na_cadeira != "" else "") + "Clique num ponto das costas, ou use as teclas. Peça para respirar fundo.")

func _pagina_de_descrever() -> void:
	rotulo("O ar", Vector2(260, 34))
	_fileira("ar", Torax.AR, 260, 51, 88)
	rotulo("Ruídos a mais (se houver)", Vector2(260, 79))
	var x := 260.0
	for r: String in Torax.RUIDOS:
		var largo := 74.0 if Torax.RUIDOS[r][0].length() < 9 else 102.0 # cabe no texto
		_b["ruido_" + r] = botao(Torax.RUIDOS[r][0], Rect2(x, 96, largo - 2, 24), _marcar_ruido.bind(r))
		x += largo
	rotulo("A batida", Vector2(260, 124))
	_fileira("batida", Torax.BATIDA, 260, 141, 58)
	rotulo("A voz na mão", Vector2(438, 124))
	_fileira("voz", Torax.VOZ, 438, 141, 58)
	rotulo("Onde (se algo estava alterado)", Vector2(260, 169))
	var i := 0
	for l: String in Torax.LUGARES:
		_escolha("onde", l, Torax.LUGARES[l][0], Rect2(260 + (i % 3) * 118, 186 + (i / 3) * 26, 116, 24))
		i += 1
	_r_aviso = rotulo("", Vector2(384, 242), 228)
	_b.voltar = botao("Voltar", Rect2(458, 282, 154, 24), _abrir_pagina.bind("examinar"))
	_b.anotar = botao("Anotar", Rect2(458, 310, 154, 24), func() -> void: registrar(descricao))

func _fileira(campo: String, opcoes: Dictionary, x: float, y: float, passo: float) -> void:
	for o: String in opcoes:
		_escolha(campo, o, opcoes[o][0], Rect2(x, y, passo - 2, 24))
		x += passo

func _escolher(campo: String, valor: String) -> void:
	if descricao.get(campo, "") == valor and campo != "ar": # clicar de novo desmarca o que não é obrigatório
		descricao.erase(campo)
	else:
		descricao[campo] = valor
	_acender()

func _marcar_ruido(r: String) -> void:
	if r in descricao.ruidos:
		descricao.ruidos.erase(r)
	else:
		descricao.ruidos.append(r)
	_acender()

func registrar(d: Dictionary) -> void:
	if not Torax.pronta(d):
		return
	var pontos := ouviu.keys().filter(func(p: String) -> bool: return ouviu[p] >= 1.5)
	if pontos.is_empty():
		avisar("Você ainda não ouviu este pulmão.")
		return
	var feito := d.duplicate(true)
	if not Torax.alterada(feito):
		feito.erase("onde")
	ficha.descrever("Ausculta pulmonar", feito.merged({"ouviu": pontos, "caminho": caminho, "bateu": bateu.keys(), "sentiu": sentiu.keys()}))
	fechar()

# ---------- o que você faz
func pegar(g: String) -> void:
	gesto = g
	_faltam = 0
	if ficha.dificuldade != "dificil" or treino:
		avisar(GESTOS[g][1])
	pulmao.pesos = pesos_em(ponto) if g == "ouvir" and _no_peito() else {} # trocar de gesto não bate ainda
	_acender()

func virar_para(qual: String) -> void:
	lado = qual
	ponto = Vector2(-99, -99)
	_faltam = 0
	pulmao.pesos = {}
	posicionar.emit("de_costas" if qual == "costas" else "sentado")
	_virar()

func _virar() -> void:
	for l: String in _camadas:
		for i in 3:
			_camadas[l][i].visible = l == lado and (i != 1 or usou.costelas)
	_acender()

func pedir(p: String) -> void:
	match p:
		"fundo":
			pulmao.fundo = not pulmao.fundo
			avisar("\"Respire fundo, pela boca.\"" if pulmao.fundo else "\"Pode respirar normal.\"")
		"soprar":
			pulmao.soprar()
			avisar("\"Encha o peito e solte com força.\"")
		"tossir":
			pulmao.tossir()
			avisar("Tossiu. Ouça de novo no mesmo ponto.")
		"falar":
			pulmao.falar()
			if gesto == "sentir" and _no_peito():
				for q: String in pesos_em(ponto).keys() + pesos_em(_do_outro_lado(ponto)).keys():
					sentiu[q] = true
			avisar("\"Trinta e três.\"")
	usou[p] = true
	_acender()

func por(onde: Vector2) -> void:
	ponto = onde
	pulmao.pesos = pesos_em(onde) if gesto == "ouvir" and _no_peito() else {}
	if not _no_peito():
		return
	var perto := ponto_perto(onde)
	if gesto == "bater": # dois golpes no mesmo lugar
		_golpe(false)
		_faltam = 1
	if perto != "" and not treino and _pagina == "examinar" and ficha.dificuldade == "simples":
		avisar(ONDE[perto.get_slice("_", 0)])
	elif _no_osso(onde) and ficha.dificuldade != "dificil" and _pagina == "examinar":
		avisar("Em cima do osso o som chega abafado.")

func arrastar(onde: Vector2) -> void: # a mão desce batendo, um golpe de cada vez, onde ela estiver
	if gesto != "bater":
		por(onde)
		return
	if onde.distance_to(_bateu_em) >= 2.0: # a mão parada não bate de novo
		_faltam = maxi(_faltam, 1)
	ponto = onde

func _golpe(no_ritmo: bool) -> void:
	_faltam -= 1
	if not _no_peito():
		return
	_bateu = 0.0
	_bateu_em = ponto
	pulmao.bater(batida_em(ponto), no_ritmo)
	var perto := ponto_perto(ponto)
	if perto != "":
		bateu[perto] = true

func _no_peito() -> bool:
	return Rect2(0, 0, LADO, LADO).has_point(ponto)

func _do_outro_lado(p: Vector2) -> Vector2:
	return Vector2(2.0 * CX - p.x, p.y)

func _no_osso(p: Vector2) -> bool: # a coluna e a escápula nas costas, o esterno na frente
	if absf(p.x - CX) < 8.0:
		return p.y > 60.0
	return lado == "costas" and absf(absf(p.x - CX) - 58.0) < 16.0 and p.y > 72.0 and p.y < 126.0

func pesos_em(onde: Vector2) -> Dictionary: # o pulmão está em toda parte: entre dois pontos, ouve-se um pouco de cada
	var p := {}
	var soma := 0.0
	for f: String in PONTOS[lado]:
		if (onde.x < CX) != (PONTOS[lado][f].x < CX) and f != "pescoco": # o que há de um lado não se ouve do outro
			continue
		var raio := 14.0 if f == "pescoco" else 30.0
		var w := exp(-pow(onde.distance_to(PONTOS[lado][f]) / raio, 2.0))
		if w > 0.02:
			p[f] = w
			soma += w
	var fica := 0.45 if _no_osso(onde) else minf(1.0, soma * 1.6)
	for f: String in p:
		p[f] *= fica / soma
	return p

func ponto_perto(onde: Vector2) -> String:
	for f: String in PONTOS[lado]:
		if onde.distance_to(PONTOS[lado][f]) < 18.0:
			return f
	return ""

func batida_em(onde: Vector2) -> String: # o fígado, o coração e o músculo também respondem
	if _no_osso(onde) or onde.y < 44.0:
		return "submacico"
	var direito := (onde.x > CX) == (lado == "costas")
	if lado == "costas" and onde.y > 188.0:
		return "macico" if direito else "submacico"
	if lado == "frente" and direito and onde.y > 138.0:
		return "macico"
	if lado == "frente" and not direito and onde.x < CX + 32.0 and onde.y > 90.0:
		return "submacico"
	var p := pesos_em(onde)
	if p.is_empty():
		return "submacico"
	var forte: String = p.keys()[0]
	for f: String in p:
		if p[f] > p[forte]:
			forte = f
	return pulmao.pontos[forte].percussao

func teclas() -> Array:
	return PONTOS[lado].values()

func fechar() -> void:
	esforcar.emit("")
	super()

# ---------- o tempo passa
func _process(delta: float) -> void:
	_tempo += delta
	_bateu += delta
	if _faltam > 0 and pulmao.batida.na_vez(pulmao.agora):
		_golpe(true)
	_tocar(delta)
	var perto := ponto_perto(ponto) if pulmao.pesos else ""
	if perto != "":
		ouviu[perto] = float(ouviu.get(perto, 0.0)) + delta
		if ouviu[perto] >= 1.5 and (caminho.is_empty() or caminho[-1] != perto):
			caminho.append(perto)
	if (pulmao.tonta > 0.0) != _tonta:
		_tonta = not _tonta
		if _tonta:
			pulmao.fundo = false
			avisar("%s: \"Deu uma tontura de tanto respirar fundo.\" Espere passar." % ficha.caso.nome.trim_suffix("."))
			_acender()
	_corpo.position.y = 2.0 - roundf(1.6 * pulmao.respiracao(_ouvindo_agora()))
	_tela_do_traco.queue_redraw()
	_mapa.queue_redraw()
	_maos.queue_redraw()

# ---------- desenho
func _ligados() -> Array:
	var l := ["gesto_" + gesto, "lado_" + lado]
	if pulmao.fundo:
		l.append("pede_fundo")
	for r: String in descricao.ruidos:
		l.append("ruido_" + r)
	if usou.costelas:
		l.append("costelas")
	return l

func _acender() -> void:
	super()
	if _b.has("anotar"):
		_b.anotar.disabled = not Torax.pronta(descricao)
		avisar("Falta dizer onde." if _b.anotar.disabled and descricao.ar != "" else "")

func _desenhar_mapa() -> void: # por onde você já passou, na ordem
	if so_de_ouvido():
		return
	for p: String in PONTOS[lado]:
		var onde: Vector2 = PONTOS[lado][p]
		if ficha.dificuldade == "simples" or treino:
			_mapa.draw_arc(onde, 5.0, 0.0, TAU, 16, Color(TINTA, 0.35), 1.0)
		if ouviu.get(p, 0.0) >= 1.5:
			_mapa.draw_circle(onde, 3.0, Color("3a639f"))
		if bateu.has(p):
			_mapa.draw_rect(Rect2(onde + Vector2(5, -2), Vector2(4, 4)), Color("b0402f"))
		if sentiu.has(p):
			_mapa.draw_rect(Rect2(onde + Vector2(-9, -2), Vector2(4, 4)), Color("2f7d58"))

func _desenhar_maos() -> void:
	if not _no_peito():
		return
	match gesto:
		"ouvir":
			desenhar_tubo(_maos, ponto)
			_maos.draw_texture(_desenhos.diafragma, (ponto - Vector2(15, 15)).round())
		"bater": # a mão de baixo encosta o dedo do meio; o da outra cai nele duas vezes
			_maos.draw_texture(_desenhos.mao_encostada, (ponto - Vector2(12, 18)).round())
			var golpe := _bateu if _bateu < Batida.RITMO else 9.0
			var longe := 13.0 if golpe > 0.16 else 0.0 if golpe < 0.06 else 7.0
			_maos.draw_texture(_desenhos.dedo_que_bate, (ponto + Vector2(-13 + longe * 0.6, 1 + longe)).round())
			if golpe < 0.08:
				_maos.draw_arc(ponto, 9.0 + golpe * 60.0, PI, TAU, 14, Color(PAPEL, 0.8), 1.0)
		"sentir":
			for p: Vector2 in [ponto, _do_outro_lado(ponto)]:
				var treme := pulmao.tremor(pesos_em(p))
				var onde := p + Vector2(roundf(2.0 * treme * sin(_tempo * TAU * VIBRA)), 0)
				var esquerda := p.x < CX
				_maos.draw_set_transform((onde + Vector2(-23.0 if not esquerda else 23.0, -20)).round(), 0.0, Vector2(1 if not esquerda else -1, 1))
				_maos.draw_texture(_desenhos.mao_aberta, Vector2.ZERO)
				_maos.draw_set_transform(Vector2.ZERO)
				for k in roundi(treme * 3.0): # quem não sente o tremor vê os anéis: mais anéis, mais voz
					_maos.draw_arc(p + Vector2(0, -2), 28.0 + 5.0 * k + fmod(_tempo * 20.0, 5.0), -PI * 0.85, -PI * 0.15, 18, Color(PAPEL, 0.75), 1.0)

func _por_cima_do_traco(c: Control) -> void: # a curva do ar: sobe quando entra, desce quando sai
	if so_de_ouvido():
		return
	var agora := _ouvindo_agora()
	var linha := PackedVector2Array()
	for x in range(6, int(c.size.x) - 7, 4):
		var em := agora - int((c.size.x - 8 - x) * PASSO)
		if em >= 0:
			linha.append(Vector2(x, 47.0 - 9.0 * pulmao.respiracao(em)))
	if linha.size() > 1:
		c.draw_polyline(linha, Color("8fcbbd"), 1.0)
	var entra: bool = agora < pulmao.ciclo(agora)[1]
	var parado: bool = agora >= pulmao.ciclo(agora)[2]
	c.draw_string(get_theme_default_font(), Vector2(8, 15), "" if parado else "Entra" if entra else "Sai", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8fcbbd"))
