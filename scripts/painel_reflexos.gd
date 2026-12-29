extends PainelExame
# O martelo: a pessoa sentada na beira da maca, com as pernas soltas. Segurar o botão ergue o martelo, e soltar bate.
# Dá também para empurrar o pé e segurar, riscar a sola e pedir que a pessoa puxe uma mão contra a outra, que é o que faz aparecer o reflexo escondido.
# O jogo não diz o nome do que há. Quem sabe é Reflexos.

const GESTOS := {"martelo": ["Martelo", 66, "Segure o botão para erguer o martelo e solte para bater. No joelho, logo abaixo do osso redondo; no tornozelo, no tendão de trás."],
	"empurrar": ["Empurrar o pé", 108, "Clique no pé e segure: a ponta sobe de uma vez e fica lá. Veja se ele para quieto."],
	"riscar": ["Riscar a sola", 108, "Comece no calcanhar, suba pelo lado de fora e vire para o dedão, devagar, com o botão apertado."]}
const CHUTE := [0.0, 4.0, 9.0, 15.0, 22.0, 30.0, 38.0] # as colunas da folha da perna, as mesmas de ferramentas/reflexos.py
const PES := [-15.0, -8.0, 8.0, 17.0]
const SOBE := {"joelho": [0.0, 0.0, 15.0, 28.0, 38.0], "tornozelo": [0.0, 0.0, 8.0, 14.0, 17.0]} # graus em cada grau de resposta
const DURA_O_PUXAO := 4.0
const BATIDAS := 5.5 # vezes por segundo que o pé bate no clônus
const FORTE := 0.55 # daqui para cima, o golpe conta

var reflexos := {}
var lado := "direita"
var gesto := "martelo"
var erguido := 0.0 # quanto o martelo subiu
var puxando := 0.0 # segundos que restam do reforço
var bateu := {} # "direita joelho": golpes bem dados
var bateu_puxando := {} # os mesmos, com o reforço
var empurrou := {} # lado: segundos com o pé seguro
var riscou := {} # lado: true
var angulo := 0.0 # da perna, ou do pé
var no_pe := false # o que se mexe é o pé
var _erguendo := false
var _golpe := 9.0 # segundos desde o último
var _onde := "" # o tendão que respondeu
var _alto := 0.0 # graus da resposta que está correndo
var _contrai := false
var _seguro := 0.0
var _no_risco := 0 # qual o próximo lugar da sola
var _riscando := false
var _sozinho := false # pela tecla, o risco anda sozinho
var _tempo_do_risco := 0.0
var _dedo := 0.0 # -1 dobrado, 1 levantado
var _alvo_do_dedo := 0.0
var _toque: AudioStreamPlayer
var _folhas := {}
var _desenho: Control
var _maos: Control

func _ready() -> void:
	reflexos = treino.reflexos if treino else ficha.caso.get("reflexos", {})
	descricao = Reflexos.vazia()
	comecar("Reflexos", false)
	for f: String in ["maca", "outra", "perna", "coxa", "pano", "bracos", "sola", "martelo", "apoio"]:
		_folhas[f] = load("res://arte/reflexos/%s.png" % f)
	_toque = AudioStreamPlayer.new()
	_toque.stream = load("res://arte/sons/batida.wav")
	add_child(_toque)
	_desenho = _tela_por_cima(_desenhar)
	_maos = _tela_por_cima(_desenhar_maos)
	_abrir_pagina("examinar")
	posicionar.emit("sentado")

func paginas() -> Dictionary:
	return {"examinar": _pagina_de_examinar, "descrever": _pagina_de_descrever}

func _pagina_de_examinar() -> void:
	_janela_ao_vivo("Treino: nada daqui gasta o dia nem entra em prontuário. Compare sempre um lado com o outro.")
	_janela_do_rosto()
	var x := 260.0
	for g: String in GESTOS:
		_b["gesto_" + g] = botao(GESTOS[g][0], Rect2(x, 156, GESTOS[g][1], 24), pegar.bind(g))
		x += GESTOS[g][1] + 6
	_b.lado_direita = botao("Direita", Rect2(260, 184, 66, 24), virar.bind("direita"))
	_b.lado_esquerda = botao("Esquerda", Rect2(332, 184, 72, 24), virar.bind("esquerda"))
	_b.puxar = botao("\"Puxe as mãos\"", Rect2(410, 184, 116, 24), pedir_que_puxe)
	_r_aviso = rotulo("", Vector2(260, 214), 352)
	if treino:
		_botoes_do_treino()
		_b.outro.text = "Outros reflexos"
		avisar(treino.procure if treino.get("mostra", true) else "Que reflexos são estes?")
	else:
		_b.descrever = botao("Descrever o que achei", Rect2(458, 282, 154, 24), _abrir_pagina.bind("descrever"))
		_b.normal = botao("Reflexos normais", Rect2(458, 310, 154, 24), dizer_que_estao_normais)
		avisar(GESTOS[gesto][2])

func _pagina_de_descrever() -> void:
	soltar()
	var y := 36.0
	for f: Array in [["joelho", "Joelho", Reflexos.GRAU], ["tornozelo", "Tornoz.", Reflexos.GRAU], ["bate", "Pé", Reflexos.BATE], ["sola", "Sola", Reflexos.SOLA]]:
		for l: String in Reflexos.LADOS:
			_fila("%s %s" % [f[1], "D" if l == "direita" else "E"], y, f[2].keys().map(func(o: String) -> Array: return [f[2][o][0], "%s_%s=%s" % [l, f[0], o], _escolher.bind(l + " " + f[0], o)]))
			y += 25.0
	_b.lento = botao("A perna volta devagar", Rect2(322, y, 156, 24), _marcar_lento)
	_r_aviso = rotulo("", Vector2(14, 278), 436)
	_b.voltar = botao("Voltar", Rect2(458, 282, 154, 24), _abrir_pagina.bind("examinar"))
	_b.anotar = botao("Anotar", Rect2(458, 310, 154, 24), func() -> void: registrar(descricao))

# ---------- descrever
func _falta_fazer(l: String, campo: String, valor := "") -> String: # não se descreve o que não se procurou
	var lugar: String = campo + (" direito" if l == "direita" else " esquerdo")
	match campo:
		"joelho", "tornozelo":
			if not bateu.has(l + " " + campo):
				return "Você ainda não bateu no %s com força bastante." % lugar
			if valor == "nao" and not bateu_puxando.has(l + " " + campo):
				return "Antes de dizer que o %s não responde, peça \"puxe as mãos\" e bata de novo." % lugar
		"bate":
			return "" if empurrou.get(l, 0.0) > 0.7 else "Você ainda não empurrou e segurou o pé %s." % ("direito" if l == "direita" else "esquerdo")
		"sola":
			return "" if riscou.has(l) else "Você ainda não riscou a sola do pé %s." % ("direito" if l == "direita" else "esquerdo")
	return ""

func _escolher(campo: String, valor: String) -> void: # campo: "direita joelho"
	var c := campo.split(" ")
	var falta := _falta_fazer(c[0], c[1], valor)
	if falta:
		avisar(falta)
		return
	if descricao[c[0]].get(c[1], "") == valor:
		descricao[c[0]].erase(c[1])
	else:
		descricao[c[0]][c[1]] = valor
	_acender()

func _marcar_lento() -> void:
	if bateu.is_empty():
		avisar("Você ainda não bateu em nenhum tendão.")
		return
	descricao.lento = not descricao.get("lento", false)
	_acender()

func _faltam_golpes() -> String:
	for l: String in Reflexos.LADOS:
		for onde: String in ["joelho", "tornozelo"]:
			var falta := _falta_fazer(l, onde)
			if falta:
				return falta
	return ""

func dizer_que_estao_normais() -> void:
	var falta := _faltam_golpes()
	if falta:
		avisar(falta)
		return
	var d := Reflexos.normal()
	for l: String in Reflexos.LADOS: # o que mais você fez entra junto
		if empurrou.get("direita", 0.0) > 0.7 and empurrou.get("esquerda", 0.0) > 0.7:
			d[l].bate = "nao"
		if riscou.size() == 2:
			d[l].sola = "desce"
	registrar(d)

func registrar(d: Dictionary) -> void:
	if not Reflexos.pronta(d):
		return
	ficha.descrever(Reflexos.REFLEXOS, d)
	fechar()

# ---------- o que você faz
func pegar(g: String) -> void:
	soltar()
	gesto = g
	_parar_a_resposta()
	if ficha.dificuldade != "dificil" or treino:
		avisar(GESTOS[g][2])
	_acender()

func virar(l: String) -> void:
	soltar()
	lado = l
	_parar_a_resposta()
	avisar("Perna %s. Bata no mesmo lugar e com a mesma força, para comparar." % l)
	_acender()

func pedir_que_puxe() -> void:
	puxando = DURA_O_PUXAO
	avisar("\"Enganche os dedos e puxe uma mão contra a outra. Agora!\" Bata enquanto a pessoa puxa.")
	_acender()

func _parar_a_resposta() -> void:
	_onde = ""
	_golpe = 9.0
	_contrai = false
	_dedo = 0.0
	_alvo_do_dedo = 0.0
	_no_risco = 0

func na_perna(p: Vector2) -> Vector2: # o ponto, como se fosse sempre a direita
	return p if lado == "direita" else Vector2(LADO - p.x, p.y)

func na_tela(p: Vector2) -> Vector2:
	return na_perna(p)

static func tendao_em(q: Vector2) -> String:
	for onde: String in Reflexos.TENDAO:
		var d: Vector2 = (q - Reflexos.TENDAO[onde]) / Reflexos.PERTO[onde]
		if d.length() <= 1.0:
			return onde
	return ""

func por(onde: Vector2) -> void:
	if _pagina != "examinar":
		return
	ponto = onde
	match gesto:
		"martelo":
			_erguendo = true
			erguido = 0.0
		"empurrar":
			if Reflexos.PE.has_point(na_perna(onde)):
				_parar_a_resposta()
				_seguro = 0.001
			else:
				avisar("Clique no pé.")
		"riscar":
			_no_risco = 0
			_tempo_do_risco = 0.0
			_alvo_do_dedo = 0.0
			_riscando = true
			_riscar(onde)

func arrastar(onde: Vector2) -> void:
	if _pagina != "examinar" or _sozinho:
		return
	if gesto == "riscar":
		if _riscando:
			_riscar(onde)
	elif gesto == "martelo":
		ponto = onde

func soltar() -> void:
	if _erguendo:
		_erguendo = false
		_bater_com(erguido)
	if _seguro > 0.0:
		empurrou[lado] = maxf(empurrou.get(lado, 0.0), _seguro)
		_seguro = 0.0
	if _riscando:
		_riscando = false
		_sozinho = false
		_alvo_do_dedo = 0.0
		if not riscou.has(lado) and _no_risco > 0 and _no_risco < Reflexos.RISCO.size():
			avisar("O risco parou no meio. Vá do calcanhar até a base do dedão, sem soltar.")

func _bater_com(forca: float) -> void:
	_golpe = 0.0
	_contrai = false
	_onde = ""
	if not mudo:
		_toque.volume_db = lerpf(-16.0, -5.0, forca)
		_toque.play()
	var q := na_perna(ponto)
	var onde := tendao_em(q)
	if onde == "":
		avisar("Aqui é osso. O tendão fica um dedo abaixo." if Reflexos.PATELA.has_point(q) else "Aqui não há tendão para esticar. Procure a corda dura com o dedo antes de bater.")
		return
	var grau: int = Reflexos.de(reflexos, lado)[onde]
	var chave := "%s %s" % [lado, onde]
	if forca >= FORTE:
		bateu[chave] = bateu.get(chave, 0) + 1
		if puxando > 0.0:
			bateu_puxando[chave] = true
	elif grau < 3: # só o reflexo vivo responde a um toque leve
		avisar("Fraco demais. Erga mais o martelo antes de soltar.")
		return
	_onde = onde
	_alto = SOBE[onde][grau]
	if grau == 1 and puxando > 0.0:
		_alto = 9.0 if onde == "joelho" else 8.0
	elif grau == 2 and puxando > 0.0:
		_alto *= 1.4
	_contrai = grau > 0
	if forca < FORTE:
		_alto *= 0.7
	if ficha.dificuldade == "simples" or treino.get("mostra", false):
		avisar("Bateu no tendão. Olhe o quanto sobe, e como volta. Depois faça igual do outro lado.")

func _riscar(onde: Vector2) -> void:
	ponto = onde
	var q := na_perna(onde)
	if Rect2(124, 128, 40, 58).has_point(q): # o meio do pé
		_riscando = false
		_no_risco = 0
		cara = "incomodo"
		_cara_dura = 1.2
		avisar("Fez cócegas, e o pé fugiu. Pelo meio não vale: vá pelo lado de fora.")
		return
	if _no_risco < Reflexos.RISCO.size() and q.distance_to(Reflexos.RISCO[_no_risco]) < 18.0:
		_no_risco += 1
		if _no_risco == 3:
			_alvo_do_dedo = {"desce": -1.0, "sobe": 1.0}.get(Reflexos.de(reflexos, lado).sola, 0.0)
		if _no_risco == Reflexos.RISCO.size():
			if _tempo_do_risco < 0.35:
				avisar("Rápido demais para o dedão responder. Leve um segundo ou dois.")
			else:
				riscou[lado] = true
				if ficha.dificuldade != "dificil" or treino:
					avisar("Vale o primeiro movimento do dedão. Faça igual no outro pé.")

func teclas() -> Array:
	match gesto:
		"martelo": return [na_tela(Reflexos.TENDAO.joelho), na_tela(Reflexos.TENDAO.tornozelo)]
		"empurrar": return [na_tela(Vector2(140, 198))]
	return [na_tela(Reflexos.RISCO[0])]

func _unhandled_key_input(ev: InputEvent) -> void:
	super(ev)
	if gesto == "riscar" and ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_1 and _riscando:
		_sozinho = true

# ---------- o tempo passa
func _process(delta: float) -> void:
	_golpe += delta
	if puxando > 0.0:
		puxando = maxf(puxando - delta, 0.0)
		if puxando == 0.0:
			_acender()
	if _erguendo:
		erguido = move_toward(erguido, 1.0, delta * 1.7)
	if _seguro > 0.0:
		_seguro += delta
		empurrou[lado] = maxf(empurrou.get(lado, 0.0), _seguro)
	if _riscando:
		_tempo_do_risco += delta
		if _sozinho: # de um lugar ao outro, em pouco mais de um segundo
			var k := minf(_tempo_do_risco / 1.4, 1.0) * (Reflexos.RISCO.size() - 1)
			var i := mini(int(k), Reflexos.RISCO.size() - 2)
			_riscar(na_tela(Reflexos.RISCO[i].lerp(Reflexos.RISCO[i + 1], k - i)))
	_dedo = move_toward(_dedo, _alvo_do_dedo, delta * 5.0)
	_mexer()
	_mexer_o_rosto(delta)
	_desenho.queue_redraw()
	_maos.queue_redraw()

func sobe_em(t: float, grau: int) -> float: # de 0 a 1, depois do golpe
	if t < 0.03:
		return 0.0
	if t < 0.12:
		return sin((t - 0.03) / 0.09 * PI / 2)
	var volta := t - 0.12
	var f := exp(-volta / (0.62 if reflexos.get("lento", false) else 0.13))
	if grau == 4: # o exaltado ainda balança
		f = maxf(f, 0.45 * exp(-volta / 0.5) * absf(sin(volta * 9.0)))
	return f

func _mexer() -> void: # o ângulo deste instante
	no_pe = gesto == "empurrar" or _onde == "tornozelo" or _erguendo and tendao_em(na_perna(ponto)) == "tornozelo"
	angulo = 0.0
	var p := Reflexos.de(reflexos, lado)
	if gesto == "empurrar":
		if _seguro > 0.0:
			angulo = -15.0
			var quantas := {0: 0.0, 1: 4.0, 2: INF}[int(p.bate)] as float
			var t := _seguro - 0.12
			if t > 0.0 and t * BATIDAS < quantas:
				angulo = -15.0 + 15.0 * maxf(0.0, sin(t * BATIDAS * TAU))
		return
	if no_pe:
		angulo = -8.0 if _erguendo or _golpe < 0.9 else 0.0
	if _onde:
		var f := sobe_em(_golpe, int(p[_onde]))
		angulo += (_alto + (8.0 if no_pe else 0.0)) * f

func coluna_da_perna() -> int: # da folha da perna
	if absf(angulo) < 2.0:
		return 0
	var lista := PES if no_pe else CHUTE
	var perto := 0
	for i in lista.size():
		if absf(lista[i] - angulo) < absf(lista[perto] - angulo):
			perto = i
	return CHUTE.size() + perto if no_pe else perto

func quadro_da_sola() -> int:
	return 0 if absf(_dedo) < 0.25 else (1 if _dedo > -0.75 else 2) if _dedo < 0 else (3 if _dedo < 0.75 else 4)

# ---------- desenho
func _ligados() -> Array:
	var l := ["gesto_" + gesto, "lado_" + lado]
	if puxando > 0.0:
		l.append("puxar")
	if descricao.get("lento", false):
		l.append("lento")
	for x: String in Reflexos.LADOS:
		for c: String in descricao[x]:
			l.append("%s_%s=%s" % [x, c, descricao[x][c]])
	return l

func _acender() -> void:
	super()
	if _b.has("anotar"):
		_b.anotar.disabled = not Reflexos.pronta(descricao)
		avisar(Reflexos.em_texto(descricao) if Reflexos.pronta(descricao) else "Diga como responderam os dois joelhos e os dois tornozelos.")

func _do_lado(c: Control) -> void: # a esquerda é o espelho da direita
	if lado == "esquerda":
		c.draw_set_transform(Vector2(LADO, 0), 0.0, Vector2(-1, 1))

func _folha(c: Control, nome: String, qual := 0, cor := Color.WHITE) -> void:
	c.draw_texture_rect_region(_folhas[nome], Rect2(0, 0, LADO, LADO), Rect2(LADO * qual, 0, LADO, LADO), cor)

func _desenhar() -> void:
	var pele := cor_da_pele()
	_do_lado(_desenho)
	if gesto == "riscar" and _pagina == "examinar":
		_folha(_desenho, "sola", quadro_da_sola(), pele)
		return
	_folha(_desenho, "maca")
	_folha(_desenho, "outra", 0, pele)
	_folha(_desenho, "perna", coluna_da_perna(), pele)
	_folha(_desenho, "coxa", 1 if _contrai and _onde == "joelho" and _golpe < 0.5 else 0, pele)
	_folha(_desenho, "pano")
	_folha(_desenho, "bracos", 1 if puxando > 0.0 else 0, pele)

func _desenhar_maos() -> void:
	if _pagina != "examinar":
		return
	_do_lado(_maos)
	var q := na_perna(ponto)
	match gesto:
		"martelo":
			if no_pe:
				_maos.draw_texture(_folhas.apoio, Vector2(120, 200 + angulo * 0.35).round())
			if _erguendo or _golpe < 0.4:
				var quadro := clampi(ceili(erguido * 3.0), 0, 3) if _erguendo else 0 if _golpe < 0.09 else 1
				var regiao := Rect2(112 * quadro, 0, 112, 128)
				if q.x < 108.0 and q.y > 130.0: # por trás do tornozelo, o martelo vem do outro lado
					_maos.draw_texture_rect_region(_folhas.martelo, Rect2(q.x + 4 - 112, q.y - 93, -112, 128), regiao)
				else:
					_maos.draw_texture_rect_region(_folhas.martelo, Rect2(q.x - 4, q.y - 93, 112, 128), regiao)
				if not _erguendo and _golpe < 0.09:
					_maos.draw_arc(q, 7.0 + _golpe * 60.0, 0, TAU, 16, Color(PAPEL, 0.8), 1.0)
		"empurrar":
			if _seguro > 0.0:
				_maos.draw_texture(_folhas.apoio, Vector2(120, 199 + angulo * 0.4).round())
		"riscar":
			if _riscando: # uma espátula de madeira
				_maos.draw_line(q, q + Vector2(34, 44), TINTA, 7.0)
				_maos.draw_line(q, q + Vector2(33, 43), Color("d9a866"), 5.0)
				_maos.draw_line(q + Vector2(-1, 1), q + Vector2(31, 43), Color("f0cd97"), 1.0)
				_maos.draw_texture(MAO_ENCOSTADA, (q + Vector2(20, 26)).round())
