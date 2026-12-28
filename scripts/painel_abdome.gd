extends PainelExame
# O exame da barriga: olhar, ouvir, bater e só então apertar, com o lugar que dói por último. As costas entram com o punho, para o rim.
# Apertar é segurar o botão: quanto mais tempo, mais fundo a mão vai. O rosto responde antes do texto, e a respiração que para se vê na curva do ar.
# O jogo não diz o nome do que há. Quem sabe o que existe embaixo de cada ponto é Barriga.

const GESTOS := {"ouvir": ["Estetoscópio", 92, "Encoste e fique parado. O intestino não ronca o tempo todo."], "bater": ["Bater", 54, "Encoste a mão e bata. Oco é ar; surdo é líquido, massa ou órgão."], "apertar": ["Apertar", 62, "Segure o botão: de leve no começo, fundo se continuar. Olhe o rosto."],
	"riscar": ["Caneta", 58, "Bata descendo pelo lado direito da pessoa. Risque onde a batida muda e onde volta a mudar."], "punho": ["Punho", 58, "A pessoa se senta de costas. Bata de leve embaixo da última costela, dos dois lados."]}
const LEVE := 0.3
const FUNDO := 0.85
const DUREZA := 0.45 # até onde a mão entra quando a barriga endurece
const ASSENTA := 7.5 # segundos de verdade para os 30 que o líquido leva
const ARISCA := 20.0 # segundos com a barriga encolhida, depois de começar pela dor
const OUVE := 5.0 # segundos de escuta para poder dizer algo

var barriga: Barriga
var gesto := "ouvir"
var virada := false # sobre o lado esquerdo
var sentada := false # hoje não deita
var fundo := false # respirando fundo
var usou_ossos := false
var escuta := 0.0 # segundos ouvindo, ao todo
var apertou := {} # parte: 1 de leve, 2 fundo
var bateu := {}
var bateu_virada := false
var socou := {}
var riscos: Array = []
var arisca := 0.0
var mexeu_antes := false
var comecou_pela_dor := false
var forca := 0.0 # quanto a mão afundou
var cara := "neutro"
var regiao := "" # a parte escolhida para descrever
var _apertando := false
var _sentiu := 0 # 1 já sentiu de leve, 2 já sentiu fundo
var _cara_dura := 0.0
var _depois := "" # o texto que vem depois do rosto
var _falta := 0.0
var _aponta := ""
var _apontando := 0.0
var _socou := 9.0
var _salto := 0.0
var _tempo := 0.0
var _frente: Array = []
var _costas: Array = []
var _mapa: Control
var _maos: Control
var _desenhos := {}
var _face: AtlasTexture
var _r_regiao: Label
var _onde_apertou := Vector2.ZERO
var _ares: Array = [] # a curva do ar, um ponto por quadro: a respiração que para fica reta
var _pele: Image
var _pano: Image

func _ready() -> void:
	descricao = Abdome.vazia()
	var tipo := tipo_de_corpo(ficha.caso)
	barriga = Barriga.new(treino.abdome if treino else ficha.caso.get("abdome", []), tipo, hash(ficha.caso.id))
	motor = barriga
	sentada = na_cadeira != "" or ficha.caso.has("nao_deita")
	comecar("Exame da barriga")
	_corpo.pivot_offset = Vector2(LADO, LADO) / 2.0
	var corpo_ := "mulher" if tipo == "gestante" else tipo
	var forma: String = barriga.geral.forma
	_frente = [_da_barriga("%s_%s_pele" % [corpo_, forma]), _tela_por_cima(_desenhar_cicatrizes), _da_barriga("%s_%s_ossos" % [corpo_, forma]), _da_barriga("%s_%s_pano" % [corpo_, forma])]
	_costas = [_da_barriga(corpo_ + "_costas"), _da_barriga(corpo_ + "_costas_ossos"), _da_barriga(corpo_ + "_costas_pano")]
	_frente[0].modulate = cor_da_pele()
	_costas[0].modulate = cor_da_pele()
	_pele = _frente[0].texture.get_image()
	_pano = _frente[3].texture.get_image()
	_mapa = _tela_por_cima(_desenhar_mapa)
	_maos = Control.new() # as mãos não giram com o corpo
	_maos.position = Vector2(2, 2)
	_maos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_maos.draw.connect(_desenhar_maos)
	_moldura.add_child(_maos)
	for d: String in ["torax/diafragma", "abdome/mao_que_aperta", "abdome/punho"]:
		_desenhos[d.get_file()] = load("res://arte/%s.png" % d)
	_b.costelas = botao("Ossos", Rect2(LUGAR_DO_CORPO.x + LADO - 54, LUGAR_DO_CORPO.y + LADO - 22, 54, 22), func() -> void:
		usou_ossos = not usou_ossos
		_mostrar_corpo())
	usou_ossos = ficha.dificuldade == "simples"
	_fixos = ["costelas"]
	_face = AtlasTexture.new()
	_face.atlas = load("res://arte/maca/%s_rosto.png" % ficha.caso.id)
	_abrir_pagina("examinar")
	posicionar.emit("sentado" if sentada else "joelhos")
	_mostrar_corpo()
	ligar_som()

func _da_barriga(nome: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://arte/abdome/%s.png" % nome)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_corpo.add_child(t)
	return t

func paginas() -> Dictionary:
	return {"examinar": _pagina_de_examinar, "descrever": _pagina_de_descrever}

func _pagina_de_examinar() -> void:
	_janela_ao_vivo("Treino: nada daqui gasta o dia nem entra em prontuário. Ouça antes de mexer.")
	var j := Panel.new()
	j.position = Vector2(470, 34)
	j.size = Vector2(142, 116)
	j.clip_contents = true
	j.add_theme_stylebox_override("panel", caixa(Color("6a7590"), 2))
	_direita.add_child(j)
	var t := TextureRect.new()
	t.texture = _face
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = Vector2(-1, 2)
	t.size = Vector2(144, 116)
	j.add_child(t)
	var x := 260.0
	for g: String in GESTOS:
		_b["gesto_" + g] = botao(GESTOS[g][0], Rect2(x, 156, GESTOS[g][1], 24), pegar.bind(g))
		x += GESTOS[g][1] + 7
	_b.onde = botao("Onde dói?", Rect2(260, 184, 84, 24), perguntar_onde)
	_b.fundo = botao("Respirar fundo", Rect2(348, 184, 112, 24), respirar)
	_b.lado = botao("Virar de lado", Rect2(464, 184, 104, 24), virar)
	_r_aviso = rotulo("", Vector2(260, 214), 352)
	if treino:
		_botoes_do_treino()
		avisar(treino.procure if treino.get("mostra", true) else "Que barriga é esta?")
	else:
		_b.descrever = botao("Descrever o que achei", Rect2(458, 282, 154, 24), _abrir_pagina.bind("descrever"))
		_b.normal = botao("Barriga normal", Rect2(458, 310, 154, 24), registrar.bind(Abdome.normal()))
		var hoje: String = "%s: \"%s\" Sem deitar, a barriga não solta, e apertar vale pouco. " % [ficha.caso.nome, na_cadeira if na_cadeira else ficha.caso.get("nao_deita", "Deitar piora.")] if sentada else ""
		avisar(hoje + "Pergunte onde dói e deixe esse lugar por último. Ouça antes de mexer.")

func _pagina_de_descrever() -> void:
	pegar("ouvir")
	if virada:
		virar()
	barriga.ouvindo = false
	ponto = Vector2(-99, -99)
	rotulo("Ruídos", Vector2(260, 34))
	_fileira("ruidos", Abdome.RUIDOS, 260, 51, 74)
	rotulo("Formato", Vector2(492, 34))
	_fileira("forma", Abdome.FORMA, 492, 51, 60)
	rotulo("Punho nas costas", Vector2(260, 79))
	_fileira("punho", Abdome.PUNHO, 260, 96, 72)
	rotulo("Ao virar de lado", Vector2(484, 79))
	_escolha("vira", "igual", "Igual", Rect2(484, 96, 50, 24))
	_escolha("vira", "muda", "Muda", Rect2(536, 96, 76, 24))
	_r_regiao = rotulo("", Vector2(260, 128), 352)
	var x := 260.0
	var y := 146.0
	for a: String in Abdome.ACHADOS:
		var largo: float = 18.0 + 6.6 * Abdome.ACHADOS[a][0].length()
		if x + largo > 614.0:
			x = 260.0
			y += 26.0
		_b["achado_" + a] = botao(Abdome.ACHADOS[a][0], Rect2(x, y, largo, 24), _marcar.bind(a))
		x += largo + 3.0
	_r_aviso = rotulo("", Vector2(260, 204), 352)
	_b.voltar = botao("Voltar", Rect2(458, 282, 154, 24), _abrir_pagina.bind("examinar"))
	_b.anotar = botao("Anotar", Rect2(458, 310, 154, 24), func() -> void: registrar(descricao))

func _fileira(campo: String, opcoes: Dictionary, x: float, y: float, passo: float) -> void:
	for o: String in opcoes:
		_escolha(campo, o, opcoes[o][0], Rect2(x, y, passo - 2, 24))
		x += passo

func _escolher(campo: String, valor: String) -> void:
	if campo == "ruidos" and escuta < OUVE:
		avisar("Você ainda não ouviu esta barriga.")
		return
	if campo == "punho" and socou.size() < 2:
		avisar("Você ainda não bateu nas costas dos dois lados.")
		return
	if campo == "vira" and not bateu_virada:
		avisar("Você ainda não bateu na barriga com a pessoa virada de lado.")
		return
	if descricao.get(campo, "") == valor: # clicar de novo desmarca
		descricao[campo] = ""
		if campo != "ruidos":
			descricao.erase(campo)
	else:
		descricao[campo] = valor
	_acender()

func _marcar(a: String) -> void:
	if regiao == "":
		avisar("Clique primeiro no lugar, na barriga ao lado.")
		return
	var l: Array = descricao.pontos.get_or_add(regiao, [])
	if a in l:
		l.erase(a)
	else:
		if a in ["dor", "dor_forte"]:
			l.erase("dor")
			l.erase("dor_forte")
		l.append(a)
	if l.is_empty():
		descricao.pontos.erase(regiao)
	_acender()

func registrar(d: Dictionary) -> void:
	if not Abdome.pronta(d):
		return
	if d.ruidos != "" and escuta < OUVE:
		avisar("Você ainda não ouviu esta barriga.")
		return
	if apertou.size() + bateu.size() < 3:
		avisar("Falta examinar com a mão.")
		return
	var feito := d.duplicate(true)
	feito.apertou = apertou.keys()
	feito.bateu = bateu.keys()
	feito.mexeu_antes = mexeu_antes
	feito.comecou_pela_dor = comecou_pela_dor
	if medida() > 0.0:
		feito.figado = medida()
	ficha.descrever("Abdome", feito)
	fechar()

# ---------- o que você faz
func pegar(g: String) -> void:
	var nas_costas := g == "punho"
	if nas_costas != (gesto == "punho"):
		if virada:
			virar()
		posicionar.emit("de_costas" if nas_costas else "sentado" if sentada else "joelhos")
	gesto = g
	_faltam = 0
	soltar()
	ponto = Vector2(-99, -99)
	barriga.ouvindo = false
	if ficha.dificuldade != "dificil" or treino:
		avisar(GESTOS[g][2])
	_mostrar_corpo()

func perguntar_onde() -> void:
	_aponta = barriga.onde_doi()
	_apontando = 5.0
	if _aponta == "":
		avisar("\"Na barriga? Agora não dói.\"")
	elif _aponta in Barriga.LOMBARES:
		avisar("\"Mais para trás, aqui nas costas.\" Aponta o lado %s." % ("direito" if _aponta.ends_with("direito") else "esquerdo"))
	else:
		avisar("\"Aqui, ó.\" Aponta com a mão.")

func respirar() -> void:
	fundo = not fundo
	avisar("\"Respire fundo, pela boca.\"" if fundo else "\"Pode respirar normal.\"")
	_acender()

func virar() -> void:
	if sentada:
		avisar("Hoje não dá para deitar, nem de lado.")
		return
	if gesto == "punho":
		pegar("bater")
	virada = not virada
	barriga.ouvindo = false
	ponto = Vector2(-99, -99)
	posicionar.emit("lado_esquerdo" if virada else "joelhos")
	avisar("\"Vire para o seu lado esquerdo.\" Se houver líquido solto, ele leva uns 30 segundos para descer. Espere e bata de novo nos mesmos lugares." if virada else "\"Pode voltar de barriga para cima.\"")
	_acender()

func arrastar(onde: Vector2) -> void: # quem risca ou soca faz um gesto por clique
	if _pagina != "examinar":
		return
	if gesto == "bater":
		descer_batendo(no_corpo(onde))
	elif gesto in ["ouvir", "apertar"]:
		por(onde)

func _bater(no_ritmo: bool) -> bool:
	if not na_pele(ponto):
		return false
	_mexer()
	barriga.bater(ponto, no_ritmo)
	var r := barriga.regiao(ponto)
	if r:
		bateu[r] = true
		bateu_virada = bateu_virada or virada and barriga.de_lado >= 1.0
		if barriga.pontos[r].dor_ao_percutir and ponto.distance_to(Barriga.REGIOES.get(r, Barriga.TRAUBE)) < 30.0 and cara != "dor":
			_reagir("dor", "" if ficha.dificuldade == "dificil" else "Só de bater, já dói.")
	return true

func na_tela(p: Vector2) -> Vector2: # do desenho do corpo para a moldura, que não gira
	return (p - _corpo.pivot_offset).rotated(_corpo.rotation) + _corpo.pivot_offset

func no_corpo(p: Vector2) -> Vector2:
	return (p - _corpo.pivot_offset).rotated(-_corpo.rotation) + _corpo.pivot_offset

func por(onde: Vector2) -> void:
	encostar(no_corpo(onde))

func encostar(p: Vector2) -> void: # em pontos do desenho do corpo
	if _pagina == "descrever":
		var r := barriga.regiao(p)
		if r:
			regiao = r
			_acender()
		return
	ponto = p
	if not na_pele(p):
		barriga.ouvindo = false
		soltar()
		return
	if gesto == "punho":
		if _socou > 0.5:
			_socar()
		return
	var r := barriga.regiao(p)
	match gesto:
		"ouvir":
			barriga.ouvindo = true
		"bater":
			bater_aqui()
		"apertar":
			if not _apertando or r != barriga.regiao(_onde_apertou):
				_onde_apertou = p
				_apertando = true
				_sentiu = 0
				forca = 0.0
		"riscar":
			if riscos.size() >= 2:
				riscos.clear()
			riscos.append(p)
			if medida() > 0.0:
				avisar("%d cm entre um risco e o outro." % roundi(medida()))
	if r and ficha.dificuldade == "simples" and gesto in ["ouvir", "bater"]:
		avisar("%s, %s." % [Abdome._maiuscula(Abdome.NOMES[r]), Abdome.COMUNS[r]])

func na_pele(p: Vector2) -> bool:
	var i := Vector2i(p)
	return Rect2i(0, 0, int(LADO), int(LADO)).has_point(i) and _pele.get_pixelv(i).a > 0.5 and _pano.get_pixelv(i).a < 0.5

func soltar() -> void: # tirou a mão
	if _apertando and _sentiu == 2:
		var r := barriga.regiao(_onde_apertou)
		if r in Barriga.REGIOES and barriga.pontos[r].has("solta") and barriga.dor_em(r, true) > 0 and ficha.dificuldade != "dificil":
			avisar(_depois_do_rosto(r) + " Ao soltar, %s." % barriga.pontos[r].solta)
			_depois = ""
	_apertando = false
	forca = 0.0
	barriga.soltar_o_ar()

func _mexer() -> void: # a mão agita o intestino
	if escuta < OUVE and not treino:
		mexeu_antes = true
	barriga.mexer()

func _reagir(qual: String, texto := "") -> void:
	cara = qual
	_cara_dura = 1.1
	_depois = texto
	_falta = 0.55

func _depois_do_rosto(r: String) -> String:
	var s: String = barriga.pontos[r].sente
	if ficha.dificuldade == "dificil" and treino.is_empty(): # a dor, só no rosto
		s = ". ".join(Array(s.split(". ")).filter(func(f: String) -> bool: return not (f.begins_with("Dói") or f.begins_with("Incomoda"))))
	return s

func _sentir(fundo_: bool) -> void:
	var r := barriga.regiao(_onde_apertou)
	if r == "traube" or _onde_apertou.y < Barriga.rebordo(_onde_apertou.x) - 6.0:
		avisar("Costela: aqui a mão não afunda.")
		return
	if r == "":
		return
	_mexer()
	var dor := barriga.dor_em(r, fundo_)
	if arisca > 0.0 and dor < 2:
		_reagir("incomodo", "Encolhe a barriga antes de você apertar. Assim não dá para saber. Espere soltar.")
		return
	if dor >= 2 and apertou.keys().filter(func(q: String) -> bool: return q != r).size() < 3 and not treino:
		comecou_pela_dor = true
		arisca = ARISCA
	apertou[r] = maxi(apertou.get(r, 0), 2 if fundo_ else 1)
	var a: Dictionary = barriga.pontos[r]
	if dor > 0:
		_reagir("dor" if dor >= 2 else "incomodo", _depois_do_rosto(r) if a.sente else "")
	elif fundo_ or a.defesa:
		_reagir(cara, a.sente if a.sente else "Macia. Não reclama." if ficha.dificuldade != "dificil" else "")
	if a.defesa and not fundo_:
		_reagir("dor" if dor >= 2 else "incomodo", (_depois_do_rosto(r) + " " if a.sente else "") + ("" if "endurec" in a.sente or "dura" in a.sente else "Endurece sob a mão, sem querer."))

func _socar() -> void:
	var l := barriga.lombar(ponto)
	if l == "":
		avisar("Aí não. O rim fica ao lado da coluna, embaixo da última costela.")
		return
	_socou = 0.0
	barriga.socar()
	socou[l] = true

func medida() -> float: # cm entre os dois riscos, se os dois estão do lado do fígado
	if riscos.size() < 2 or riscos.any(func(p: Vector2) -> bool: return p.x > Barriga.CX or p.x < 40.0):
		return 0.0
	return absf(riscos[0].y - riscos[1].y) / barriga.por_cm

func teclas() -> Array:
	return Barriga.LOMBARES.values() if gesto == "punho" else Barriga.REGIOES.values().map(na_tela)

func fechar() -> void:
	posicionar.emit("sentado" if sentada else "deitado")
	super()

# ---------- o tempo passa
func _process(delta: float) -> void:
	_tempo += delta
	seguir_batendo(delta)
	arisca = maxf(arisca - delta, 0.0)
	_apontando = maxf(_apontando - delta, 0.0)
	_salto = move_toward(_salto, 0.0, delta * 5.0)
	_corpo.rotation = move_toward(_corpo.rotation, PI / 2.0 if virada else 0.0, delta * 4.0)
	barriga.de_lado = clampf(barriga.de_lado + (delta if virada and _corpo.rotation > 1.5 else -delta if not virada else 0.0) / ASSENTA, 0.0, 1.0)
	if fundo and not barriga.funda():
		barriga.respirar_fundo()
	_tocar(delta)
	if barriga.ouvindo:
		escuta += delta
	if gesto == "punho" and _socou < 0.12 and _socou + delta >= 0.12 and int(barriga.pontos[barriga.lombar(ponto)].dor if barriga.lombar(ponto) else 0) > 0:
		_salto = 1.0
		_reagir("dor", "" if ficha.dificuldade == "dificil" else barriga.pontos[barriga.lombar(ponto)].sente)
	_socou += delta
	if _apertando:
		_apertar(delta)
	if _falta > 0.0:
		_falta -= delta
		if _falta <= 0.0 and _depois != "":
			avisar(_depois)
			_depois = ""
	_cara_dura = maxf(_cara_dura - delta, 0.0)
	if _cara_dura <= 0.0 and not _apertando and not barriga.preso:
		cara = "neutro"
	_corpo.position = Vector2(2, 2.0 - roundf(1.4 * barriga.respiracao(_ouvindo_agora())) - roundf(5.0 * _salto))
	var coluna: int = {"neutro": 1 if fmod(_tempo, 3.8) > 3.65 else 0, "incomodo": 2, "dor": 3, "ar_preso": 4}[cara]
	_face.region = Rect2(72 * coluna, 0, 72, 58)
	_tela_do_traco.queue_redraw()
	_mapa.queue_redraw()
	_maos.queue_redraw()

func _apertar(delta: float) -> void:
	var r := barriga.regiao(_onde_apertou)
	var duro: bool = r != "" and (barriga.pontos[r].defesa or arisca > 0.0 or sentada)
	forca = move_toward(forca, DUREZA if duro else 1.0, delta * 0.95)
	if _sentiu == 0 and forca >= LEVE:
		_sentiu = 1
		_sentir(false)
	elif _sentiu == 1 and forca >= FUNDO:
		_sentiu = 2
		_sentir(true)
	if r and barriga.pontos[r].interrompe_a_inspiracao and forca >= LEVE and barriga.funda() and not barriga.preso and barriga.respiracao() > 0.45:
		barriga.prender()
		cara = "ar_preso"
		_cara_dura = 1.5
		_depois = "O ar parou no meio." if ficha.dificuldade == "simples" else ""
		_falta = 0.8

# ---------- desenho
func _ligados() -> Array:
	var l := ["gesto_" + gesto]
	if fundo:
		l.append("fundo")
	if virada:
		l.append("lado")
	if usou_ossos:
		l.append("costelas")
	for a: String in descricao.pontos.get(regiao, []):
		l.append("achado_" + a)
	return l

func _acender() -> void:
	super()
	if _b.has("anotar"):
		_b.anotar.disabled = not Abdome.pronta(descricao)
		_r_regiao.text = "%s, %s:" % [Abdome._maiuscula(Abdome.NOMES[regiao]), Abdome.COMUNS[regiao]] if regiao else "Clique na barriga, no lugar em que achou algo:"
		avisar(Abdome.em_texto(descricao) if Abdome.pronta(descricao) else "")

func _mostrar_corpo() -> void:
	for t: Control in _frente:
		t.visible = gesto != "punho"
	for t: Control in _costas:
		t.visible = gesto == "punho"
	_frente[2].visible = usou_ossos and gesto != "punho"
	_costas[1].visible = usou_ossos and gesto == "punho"
	_acender()

const CICATRIZES := {"laparoscopia": [[Vector2(112, 134), Vector2(118, 132)], [Vector2(117, 78), Vector2(121, 80)], [Vector2(80, 118), Vector2(84, 116)], [Vector2(56, 128), Vector2(60, 126)]], "vesicula": [[Vector2(66, 112), Vector2(82, 100), Vector2(100, 88)]],
	"cesariana": [[Vector2(94, 197), Vector2(118, 201), Vector2(142, 197)]], "hernia": [[Vector2(72, 200), Vector2(90, 206)]], "apendice": [[Vector2(74, 178), Vector2(86, 188)]]}

func _desenhar_cicatrizes() -> void:
	var c: Control = _frente[1]
	var pele := cor_da_pele()
	for qual: String in barriga.geral.cicatrizes:
		for linha: Array in CICATRIZES[qual]:
			var l := PackedVector2Array(linha)
			c.draw_polyline(Transform2D(0, Vector2(0, 1)) * l, pele.darkened(0.42), 2.0)
			c.draw_polyline(l, pele.lightened(0.42), 1.0)
			for i in range(1, 5) if qual in ["vesicula", "cesariana", "hernia"] else []: # as marcas dos pontos
				var p := l[0].lerp(l[-1], i / 5.0) + (Vector2(0, 3) if qual == "cesariana" and i in [2, 3] else Vector2.ZERO)
				c.draw_line(p + Vector2(-1, -2), p + Vector2(1, 3), pele.lightened(0.25), 1.0)

func _desenhar_mapa() -> void:
	var fonte := get_theme_default_font()
	if gesto == "punho":
		for l: String in Barriga.LOMBARES:
			if ficha.dificuldade == "simples" or treino:
				_mapa.draw_arc(Barriga.LOMBARES[l], 8.0, 0.0, TAU, 20, Color(TINTA, 0.35), 1.0)
			if socou.has(l):
				_mapa.draw_circle(Barriga.LOMBARES[l], 3.0, Color("b0402f"))
		return
	if _pagina == "descrever":
		for r: String in Barriga.REGIOES.keys() + ["traube"]:
			var c: Vector2 = Barriga.REGIOES.get(r, Barriga.TRAUBE)
			var tem: Array = descricao.pontos.get(r, [])
			_mapa.draw_circle(c, 13.0, Color(PAPEL, 0.85 if r == regiao else 0.55 if tem else 0.18))
			_mapa.draw_arc(c, 13.0, 0.0, TAU, 28, Color("e0843c") if r == regiao else Color(TINTA, 0.55), 2.0 if r == regiao else 1.0)
			for i in tem.size():
				_mapa.draw_circle(c + Vector2((i - (tem.size() - 1) / 2.0) * 7.0, 0), 3.0, Color("3a639f") if tem[i] in ["surdo", "tambor"] else Color("b0402f"))
		return
	if not so_de_ouvido():
		for r: String in Barriga.REGIOES:
			var c: Vector2 = Barriga.REGIOES[r]
			if ficha.dificuldade == "simples" or treino:
				_mapa.draw_arc(c, 5.0, 0.0, TAU, 16, Color(TINTA, 0.35), 1.0)
			if apertou.has(r):
				_mapa.draw_circle(c, 3.0 if apertou[r] == 2 else 2.0, Color("2f7d58"))
	for p: Vector2 in riscos: # a caneta na pele
		_mapa.draw_line(p + Vector2(-9, 0), p + Vector2(9, 0), Color("4a3f9a"), 2.0)
	if medida() > 0.0:
		var x := minf(riscos[0].x, riscos[1].x) - 14.0
		var y0 := minf(riscos[0].y, riscos[1].y)
		var y1 := maxf(riscos[0].y, riscos[1].y)
		_mapa.draw_line(Vector2(x, y0), Vector2(x, y1), PAPEL, 3.0)
		for k in int((y1 - y0) / barriga.por_cm) + 1:
			_mapa.draw_line(Vector2(x - 1, y0 + k * barriga.por_cm), Vector2(x + (3 if k % 5 == 0 else 1), y0 + k * barriga.por_cm), TINTA, 1.0)
		_mapa.draw_string_outline(fonte, Vector2(x - 34, (y0 + y1) / 2.0 + 5), "%d cm" % roundi(medida()), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, TINTA)
		_mapa.draw_string(fonte, Vector2(x - 34, (y0 + y1) / 2.0 + 5), "%d cm" % roundi(medida()), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPEL)
	if _apontando > 0.0 and _aponta in Barriga.REGIOES:
		for k in 3:
			_mapa.draw_arc(Barriga.REGIOES[_aponta], 6.0 + 7.0 * k + fmod(_tempo * 12.0, 7.0), 0.0, TAU, 24, Color(Color("b0402f"), 0.9 - 0.3 * k), 2.0)

func _desenhar_maos() -> void:
	if virada and barriga.de_lado < 1.0: # o relógio dos 30 segundos
		var c := Vector2(24, 24)
		_maos.draw_circle(c, 15.0, TINTA)
		_maos.draw_circle(c, 13.0, PAPEL)
		_maos.draw_arc(c, 9.0, -PI / 2.0, -PI / 2.0 + TAU * barriga.de_lado, 24, Color("e0843c"), 6.0)
		_maos.draw_string(get_theme_default_font(), Vector2(44, 30), "%d s" % ceili(30.0 * barriga.de_lado), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPEL)
	if ponto.x < 0.0 or _pagina == "descrever":
		return
	var aqui := na_tela(ponto)
	match gesto:
		"ouvir":
			desenhar_tubo(_maos, aqui)
			_maos.draw_texture(_desenhos.diafragma, (aqui - Vector2(15, 15)).round())
		"bater":
			desenhar_batida(_maos, aqui)
		"apertar": # a sombra aperta e a pele afunda em volta da mão
			for k in 3:
				_maos.draw_arc(aqui + Vector2(0, 2), 22.0 + 5.0 * k - 6.0 * forca, 0.0, TAU, 32, Color(TINTA, (0.30 - 0.08 * k) * forca), 3.0)
			var treme := Vector2(roundf(sin(_tempo * 40.0)), 0) if _apertando and forca == DUREZA else Vector2.ZERO # a barriga empurra de volta
			_maos.draw_texture(_desenhos.mao_que_aperta, (aqui - Vector2(24, 20 + 10.0 * (1.0 - forca))).round() + treme, Color.WHITE.darkened(0.12 * forca))
			_maos.draw_rect(Rect2(6, LADO - 60, 7, 54), TINTA)
			_maos.draw_rect(Rect2(7, LADO - 7 - 52 * forca, 5, 52 * forca), Color("e0843c") if forca >= FUNDO else Color("f2c14e"))
			_maos.draw_line(Vector2(5, LADO - 7 - 52 * FUNDO), Vector2(15, LADO - 7 - 52 * FUNDO), PAPEL, 1.0)
		"riscar":
			_maos.draw_line(aqui, aqui + Vector2(14, 22), TINTA, 6.0)
			_maos.draw_line(aqui + Vector2(2, 3), aqui + Vector2(13, 21), Color("4a3f9a"), 4.0)
		"punho":
			var vai := clampf(_socou / 0.12, 0.0, 1.0) if _socou < 0.12 else clampf(1.0 - (_socou - 0.12) / 0.3, 0.0, 1.0)
			_maos.draw_texture(_desenhos.punho, (aqui + Vector2(-24, 6.0 + 26.0 * (1.0 - vai)) - Vector2(0, 26)).round())
			if _socou > 0.12 and _socou < 0.24:
				_maos.draw_arc(aqui, 20.0 + _socou * 40.0, PI, TAU, 18, Color(PAPEL, 0.8), 2.0)

func _por_cima_do_traco(c: Control) -> void: # a curva do ar
	if so_de_ouvido():
		return
	var agora := _ouvindo_agora()
	_ares.append(barriga.respiracao(agora))
	var linha := PackedVector2Array()
	var cabe := int((c.size.x - 14) / 2)
	if _ares.size() > cabe:
		_ares = _ares.slice(_ares.size() - cabe)
	for i in _ares.size():
		linha.append(Vector2(c.size.x - 8 - (_ares.size() - 1 - i) * 2, 47.0 - 14.0 * _ares[i]))
	if linha.size() > 1:
		c.draw_polyline(linha, Color("8fcbbd"), 1.0)
	c.draw_string(get_theme_default_font(), Vector2(8, 15), "Ar", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8fcbbd"))
