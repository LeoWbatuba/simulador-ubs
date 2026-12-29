extends PainelExame
# O exame do pescoço. De lado: a luz rasante mostra as veias, a cabeceira sobe e desce, a régua mede a coluna na vertical, a mão aperta a barriga e dois dedos sentem o pulso.
# De frente: um dedo na fossa acima do esterno para a traqueia, e as pontas dos dedos em círculo atrás dos caroços.
# A coluna de sangue é a mesma em toda inclinação; o que muda é o pedaço de pescoço que ela alcança. O jogo não diz o nome do que há. Quem sabe é Pescoco.

const GESTOS := {"luz": ["Luz de lado", 88, false, "Segure o botão e passe a luz rente ao pescoço. A veia aparece pela sombra. Mude a cabeceira até achar onde ela acaba."],
	"regua": ["Régua", 50, false, "Clique onde a coluna acaba. A régua conta na vertical, a partir do ângulo de Louis, a saliência do esterno."],
	"barriga": ["Apertar a barriga", 126, false, "Segure o botão no pescoço: a outra mão aperta a barriga. No jogo são quatro segundos; com a pessoa, dez. Olhe a coluna."],
	"dedos": ["Dois dedos", 78, false, "Entre a cartilagem e o músculo, de um lado só. Depois encoste na veia, perto da clavícula, e compare."],
	"traqueia": ["Traqueia", 72, true, "Um dedo na fossa acima do esterno. Sobra o mesmo espaço dos dois lados?"],
	"carocos": ["Caroços", 66, true, "Pontas dos dedos em círculo: na frente, atrás do músculo e acima da clavícula, dos dois lados."],
	"axilas": ["Axilas", 58, true, "Uma de cada vez, com o braço da pessoa apoiado no seu."]} # nome, largura do botão, se é de frente, e como se faz
const CABECEIRA := {0: ["Reta", 46, "reta"], 30: ["30°", 38, "deitado"], 45: ["45°", 38, "cabeceira_45"], 60: ["60°", 38, "cabeceira_60"], 90: ["Sentar", 58, "sentado"]}
const APERTA_POR := 4.0
const CONTA := 10.0

var pescoco := {}
var gesto := "luz"
var de_frente := false
var graus := 45
var medida := {} # {cm, graus, onde}
var viu := 0.0 # segundos de luz no pescoço, numa inclinação que serve
var apertou := 0.0
var testou_a_barriga := false
var palpou := 0.0
var tapou := 0.0 # o dedo em cima da veia, perto da clavícula
var sentiu_a_traqueia := false
var tateou := {} # região: segundos
var apalpou_as_axilas := false
var _apertando := false
var _contou := 0.0
var _subida := 0.0 # cm a mais, da mão na barriga
var _luz := 0.0
var _pontos := {} # a veia em cada inclinação, da base para cima
var _folhas := {}
var _cabelo := Color.WHITE
var _desenho: Control
var _maos: Control

func _ready() -> void:
	pescoco = Pescoco.de(treino.pescoco if treino else ficha.caso.get("pescoco", {}))
	motor = Pulsacao.new(treino.coracao if treino else ficha.coracao(), float(treino.fc if treino else ficha.caso.pressao.frequencia), hash(ficha.caso.id))
	motor.no_pescoco = true
	comecar("Exame do pescoço")
	for f: String in ["lado", "lado_cabelo", "lado_cama", "lado_pano", "frente", "frente_traqueia", "frente_pano"]:
		_folhas[f] = load("res://arte/pescoco/%s.png" % f)
	for d: String in ["abdome/mao_que_aperta", "torax/dedos"]:
		_folhas[d.get_file() + "_mao"] = load("res://arte/%s.png" % d)
	_cabelo = cor_do_cabelo(load("res://arte/maca/%s_rosto.png" % ficha.caso.id), cor_da_pele())
	for g: int in Pescoco.LOUIS:
		_pontos[g] = [Pescoco.caminho(Pescoco.EXTERNA, g), Pescoco.caminho(Pescoco.INTERNA, g)]
	if _sentada():
		graus = 90
	_desenho = _tela_por_cima(_desenhar_pescoco)
	_maos = _tela_por_cima(_desenhar_maos)
	_abrir_pagina("examinar")
	posicionar.emit(CABECEIRA[graus][2])
	ligar_som()

static func cor_do_cabelo(rosto: Texture2D, pele: Color) -> Color: # a cor mais comum no alto da cabeça, de cabelo ou de lenço; o desenho é cinza-claro e a escurece de volta. Careca devolve transparente
	var im := rosto.get_image()
	var conta := {}
	var alto := 0
	while alto < 40 and im.get_pixel(36, alto).a < 0.5:
		alto += 1
	for y in range(alto + 1, alto + 5):
		for x in range(20, 52):
			var c := im.get_pixel(x, y)
			if c.a > 0.5 and c.get_luminance() > 0.12:
				conta[c] = conta.get(c, 0) + 1
	var mais := Color("4a3a3a")
	for c: Color in conta:
		if conta[c] > conta.get(mais, 0):
			mais = c
	var longe := Vector3(mais.r - pele.r, mais.g - pele.g, mais.b - pele.b).length()
	return Color.TRANSPARENT if longe < 0.22 and mais.s > 0.2 and mais.get_luminance() > 0.3 else mais.lightened(0.25)

func _sentada() -> bool:
	return na_cadeira != "" or ficha.caso.has("nao_deita")

func paginas() -> Dictionary:
	return {"examinar": _pagina_de_examinar, "descrever": _pagina_de_descrever}

func _pagina_de_examinar() -> void:
	_janela_ao_vivo("Treino: nada daqui gasta o dia nem entra em prontuário. Suba e desça a cabeceira.")
	_janela_do_rosto()
	_tela_do_traco.show()
	var x := 260.0
	for g: String in GESTOS:
		if GESTOS[g][2] == de_frente:
			_b["gesto_" + g] = botao(GESTOS[g][0], Rect2(x, 156, GESTOS[g][1], 24), pegar.bind(g))
			x += GESTOS[g][1] + 3
	x = 260.0
	if not de_frente:
		for g: int in CABECEIRA:
			_b["graus_%d" % g] = botao(CABECEIRA[g][0], Rect2(x, 184, CABECEIRA[g][1], 24), inclinar.bind(g))
			_b["graus_%d" % g].disabled = _sentada() and g < 90
			x += CABECEIRA[g][1] + 4
	_b.frente = botao("Ver de lado" if de_frente else "Ver de frente", Rect2(508, 184, 104, 24), virar)
	_r_aviso = rotulo("", Vector2(260, 214), 352)
	if treino:
		_botoes_do_treino()
		_b.outro.text = "Outro pescoço"
		avisar(treino.procure if treino.get("mostra", true) else "Que pescoço é este?")
	else:
		_b.descrever = botao("Descrever o que achei", Rect2(458, 282, 154, 24), _abrir_pagina.bind("descrever"))
		_b.normal = botao("Pescoço normal", Rect2(458, 310, 154, 24), dizer_que_esta_normal)
		avisar(GESTOS[gesto][3])

func _pagina_de_descrever() -> void:
	soltar()
	ponto = Vector2(-99, -99)
	_tela_do_traco.hide()
	var y := 40.0
	for f: Array in [["Veias", "altura", Pescoco.ALTURA], ["Barriga", "refluxo", Pescoco.REFLUXO], ["Pulso", "pulso", Pescoco.PULSOS], ["Traqueia", "traqueia", Pescoco.DESVIO], ["Axilas", "axilas", Pescoco.AXILAS]]:
		_fila(f[0], y, f[2].keys().map(func(o: String) -> Array: return [f[2][o][0], "%s=%s" % [f[1], o], _escolher.bind(f[1], o)]))
		y += 27.0
	_fila("Caroços", y, [["Não há", "carocos=nao", _escolher.bind("carocos", "nao")], ["Doem ao toque", "dor", _marcar.bind("dor")]])
	for l: String in ["direita", "esquerda"]:
		y += 27.0
		_fila(Abdome._maiuscula(l), y, Pescoco.LUGAR.keys().map(func(o: String) -> Array: return [Pescoco.LUGAR[o][0], "onde_%s_%s" % [o, l], _marcar.bind("%s_%s" % [o, l])]))
	_r_aviso = rotulo("", Vector2(14, 278), 436)
	_b.voltar = botao("Voltar", Rect2(458, 282, 154, 24), _abrir_pagina.bind("examinar"))
	_b.anotar = botao("Anotar", Rect2(458, 310, 154, 24), func() -> void: registrar(descricao))

func _fila(titulo: String, y: float, opcoes: Array) -> void: # opções: [texto, nome do botão, o que faz]
	rotulo(titulo, Vector2(260, y + 3))
	var x := 322.0
	for o: Array in opcoes:
		var largo: float = 18.0 + 6.6 * o[0].length()
		_b[o[1]] = botao(o[0], Rect2(x, y, largo, 24), o[2])
		x += largo + 3.0

# ---------- descrever
func _falta_fazer(campo: String, valor := "") -> String: # não se descreve o que não se procurou
	match campo:
		"altura": return "" if viu > 1.0 or medida else "Você ainda não olhou as veias com a luz de lado, com a cabeceira entre 30 e 60 graus."
		"refluxo": return "" if testou_a_barriga else "Você ainda não apertou a barriga olhando o pescoço."
		"pulso": return "" if palpou > 2.0 else "Você ainda não sentiu o pulso do pescoço por alguns segundos."
		"traqueia": return "" if sentiu_a_traqueia else "Você ainda não pôs o dedo na fossa acima do esterno."
		"axilas": return "" if apalpou_as_axilas else "Você ainda não examinou as axilas."
		"dor": return "" if tateou else "Você ainda não tateou o pescoço."
		"carocos":
			var faltam := Pescoco.REGIOES.keys().filter(func(r: String) -> bool: return not tateou.has(r))
			return "" if faltam.is_empty() else "Para dizer que não há, falta tatear %s." % _por_extenso(faltam[0])
		"onde": return "" if tateou.has(valor) else "Você ainda não tateou %s." % _por_extenso(valor)
	return ""

static func _por_extenso(regiao: String) -> String:
	return "%s, à %s" % [Pescoco.LUGAR[regiao.get_slice("_", 0)][1], regiao.get_slice("_", 1)]

func _escolher(campo: String, valor: String) -> void:
	var falta := _falta_fazer(campo, valor)
	if falta:
		avisar(falta)
		return
	if descricao.get(campo, "") == valor:
		descricao.erase(campo)
	else:
		descricao[campo] = valor
	if campo == "carocos":
		descricao.erase("onde")
		descricao.erase("dor")
	_acender()

func _marcar(o: String) -> void: # uma região, ou a dor
	var falta := _falta_fazer("dor" if o == "dor" else "onde", o)
	if falta:
		avisar(falta)
		return
	if o == "dor":
		descricao.dor = not descricao.get("dor", false)
	else:
		descricao.erase("carocos")
		var onde: Array = descricao.get_or_add("onde", [])
		if o in onde:
			onde.erase(o)
		else:
			onde.append(o)
	_acender()

func _completa(d: Dictionary) -> Dictionary: # junto do que você disse, o que a régua mediu e como a pessoa estava
	var c := d.duplicate(true)
	if c.has("altura"):
		if medida and c.altura != "nao":
			c.medida = {"cm": medida.cm, "graus": medida.graus}
		if _sentada():
			c.sentado = true
	return c

func dizer_que_esta_normal() -> void: # só vale para o que foi examinado
	var d := {}
	var n := Pescoco.normal()
	for campo: String in n:
		if _falta_fazer(campo) == "":
			d[campo] = n[campo]
	if d and apalpou_as_axilas and d.has("carocos"):
		d.axilas = "nao"
	if d.is_empty():
		avisar("Você ainda não examinou nada aqui. Comece pelas veias, com a luz de lado." if not tateou else _falta_fazer("carocos"))
		return
	registrar(d)

func registrar(d: Dictionary) -> void:
	if Pescoco.partes(d).is_empty():
		return
	ficha.descrever(Pescoco.PESCOCO, _completa(d))
	fechar()

# ---------- o que você faz
func pegar(g: String) -> void:
	soltar()
	gesto = g
	ponto = Vector2(-99, -99)
	if ficha.dificuldade != "dificil" or treino:
		avisar(GESTOS[g][3])
	_acender()

func virar() -> void:
	soltar()
	de_frente = not de_frente
	gesto = "traqueia" if de_frente else "luz"
	ponto = Vector2(-99, -99)
	_abrir_pagina("examinar")
	posicionar.emit("sentado" if de_frente else CABECEIRA[graus][2])
	avisar(GESTOS[gesto][3])

func inclinar(g: int) -> void:
	soltar()
	graus = g
	ponto = Vector2(-99, -99)
	posicionar.emit(CABECEIRA[g][2])
	_acender()

func altura_da_coluna() -> float: # agora, em cm acima do ângulo de Louis: baixa ao puxar o ar e pulsa com o coração
	var em := _ouvindo_agora()
	return float(pescoco.veias) + _subida - 0.5 * motor.coracao.respiracao(em) + 0.35 * onda(em) - 0.2

func onda(em: int) -> float: # a pulsação da veia: sobe um pouco antes da primeira bulha e de novo perto da segunda. Sem ritmo, falta a primeira
	var x := 0.0
	for b: Array in motor.coracao.batidas:
		if em >= b[0] and em < b[2]:
			x += exp(-pow((float(em - b[1]) / Coracao.T - 0.02) / 0.07, 2.0))
			if not str(motor.coracao.dados.get("ritmo", "regular")).begins_with("irregular"):
				x += 1.2 * exp(-pow((float(b[2] - em) / Coracao.T - 0.09) / 0.05, 2.0))
	return x

func por(onde: Vector2) -> void:
	if _pagina != "examinar" or not Rect2(0, 0, LADO, LADO).has_point(onde):
		return
	ponto = onde
	match gesto:
		"barriga": _apertando = true
		"regua":
			medida = {"cm": Pescoco.altura(onde, graus), "graus": graus, "onde": onde}
			avisar("%d cm %s do ângulo de Louis, na vertical, com a cabeceira a %d graus." % [absi(roundi(medida.cm)), "acima" if medida.cm >= -0.5 else "abaixo", graus])
		"axilas":
			apalpou_as_axilas = true
			avisar("Caroços pequenos, dos dois lados." if pescoco.axilas else "Nada além de gordura e músculo, dos dois lados.")

func soltar() -> void:
	if _apertando and not testou_a_barriga and apertou < APERTA_POR:
		avisar("Tempo de menos. A coluna de quase todo mundo sobe no começo; o que conta é se ela fica.")
	elif _apertando and testou_a_barriga and (ficha.dificuldade != "dificil" or treino):
		avisar("Ao soltar, a coluna cai de uma vez." if pescoco.refluxo else "Ela já tinha voltado com a mão ainda ali.")
	_apertando = false
	apertou = 0.0
	if gesto in ["luz", "dedos", "traqueia", "carocos"]:
		ponto = Vector2(-99, -99)

func teclas() -> Array:
	match gesto:
		"dedos": return [Pescoco.na_tela(Pescoco.CAROTIDA, graus), _pontos[graus][0][4]]
		"traqueia": return [Pescoco.FURCULA]
		"carocos": return Pescoco.REGIOES.values()
		"axilas": return [Vector2(118, 190)]
	return [Pescoco.na_tela(Vector2(62, -20), graus)]

func fechar() -> void:
	posicionar.emit("sentado" if _sentada() else "deitado")
	super()

func regiao_em(p: Vector2) -> String:
	for r: String in Pescoco.REGIOES:
		if ((p - Pescoco.REGIOES[r]) / Pescoco.TAMANHO[r.get_slice("_", 0)]).length() < 1.15:
			return r
	return ""

func nodulo_em(r: String) -> Dictionary:
	for n: Dictionary in pescoco.nodulos:
		if n.onde == r:
			return n
	return {}

func _tatear(delta: float) -> void:
	var r := regiao_em(ponto)
	if r == "":
		return
	var antes: float = tateou.get(r, 0.0)
	tateou[r] = antes + delta
	if antes == 0.0 or antes < 0.35 and tateou[r] >= 0.35:
		var n := nodulo_em(r)
		if n and tateou[r] >= 0.35:
			if n.dor > 0:
				cara = "dor" if n.dor > 1 else "incomodo"
				_cara_dura = 1.4
			avisar("Um caroço de uns %s cm que rola sob os dedos.%s" % [str(n.cm).trim_suffix(".0").replace(".", ","), [" Não dói.", " Incomoda um pouco.", " Dói."][n.dor]] if n.get("rola", true) else "Um caroço de uns %s cm, duro, que não sai do lugar.%s" % [str(n.cm).trim_suffix(".0").replace(".", ","), [" Não dói.", " Incomoda um pouco.", " Dói."][n.dor]])
		elif n.is_empty():
			avisar("Nada %s." % _por_extenso(r))

# ---------- o tempo passa
func _process(delta: float) -> void:
	motor.forca = 0.0
	var dentro := _pagina == "examinar" and ponto.x > 0.0
	var no_dedo := false
	_luz = move_toward(_luz, 1.0 if dentro and gesto == "luz" else 0.0, delta * 5.0)
	if dentro and gesto == "luz" and not de_frente and (graus in [30, 45, 60] or _sentada()) and ponto.distance_to(Pescoco.na_tela(Vector2(60, -18), graus)) < 56.0:
		viu += delta
	elif dentro and gesto == "dedos":
		var perto := clampf(1.6 - ponto.distance_to(Pescoco.na_tela(Pescoco.CAROTIDA, graus)) / 7.0, 0.0, 1.0)
		motor.forca = perto
		palpou += delta if perto > 0.5 else 0.0
		for i in 26:
			no_dedo = no_dedo or perto < 0.3 and ponto.distance_to(_pontos[graus][0][i]) < 8.0
	elif dentro and gesto == "traqueia" and ponto.distance_to(Pescoco.FURCULA) < 14.0 and not sentiu_a_traqueia:
		sentiu_a_traqueia = true
		avisar("O dedo cabe igual dos dois lados." if pescoco.traqueia == 0 else "O dedo entra fácil à %s da pessoa. Do outro lado, esbarra na traqueia." % ("direita" if pescoco.traqueia > 0 else "esquerda"))
	elif dentro and gesto == "carocos":
		_tatear(delta)
	if no_dedo and tapou == 0.0 and (ficha.dificuldade != "dificil" or treino):
		avisar("Acima do dedo a veia enche, e a pulsação some. Artéria não faz isso.")
	tapou = move_toward(tapou, 1.0 if no_dedo else 0.0, delta * 1.6)
	_contou = _contou + delta if motor.forca > 0.3 else 0.0
	if _apertando:
		apertou += delta
		if apertou >= APERTA_POR and not testou_a_barriga:
			testou_a_barriga = true
			if ficha.dificuldade != "dificil" or treino:
				avisar("Subiu e continua alta. Solte e veja o que acontece." if pescoco.refluxo else "Subiu um pouco no começo e já voltou.")
	var sobe := 0.0
	if _apertando:
		sobe = 4.0 if pescoco.refluxo else 1.8 * clampf(2.2 - apertou, 0.0, 1.0)
	_subida = move_toward(_subida, sobe, delta * (5.0 if _apertando else 9.0))
	_tocar(delta)
	_mexer_o_rosto(delta)
	_desenho.queue_redraw()
	_maos.queue_redraw()
	_tela_do_traco.queue_redraw()

# ---------- desenho
func _ligados() -> Array:
	var l := ["gesto_" + gesto, "graus_%d" % graus]
	if descricao.get("dor", false):
		l.append("dor")
	for r: String in descricao.get("onde", []):
		l.append("onde_" + r)
	return l

func _acender() -> void:
	super()
	if _b.has("anotar"):
		var pode := not Pescoco.partes(descricao).is_empty()
		_b.anotar.disabled = not pode
		avisar(Pescoco.em_texto(Pescoco.PESCOCO, _completa(descricao)) if pode else "Marque o que você examinou. O que ficar em branco não entra no prontuário.")

func _coluna(folha: String, cor := Color.WHITE) -> void:
	_desenho.draw_texture_rect_region(_folhas[folha], Rect2(0, 0, LADO, LADO), Rect2(LADO * Pescoco.LOUIS.keys().find(graus), 0, LADO, LADO), cor)

func _desenhar_pescoco() -> void:
	var pele := cor_da_pele()
	_desenho.draw_rect(Rect2(0, 0, LADO, LADO), Color("c8d6de"))
	if de_frente:
		_desenho.draw_texture(_folhas.frente, Vector2.ZERO, pele)
		for i in 10: # a traqueia entorta de cima para baixo
			var y := 66.0 + 8.0 * i
			_desenho.draw_texture_rect_region(_folhas.frente_traqueia, Rect2(roundf(float(pescoco.traqueia) * (i + 1) / 10.0), y, LADO, 8), Rect2(0, y, LADO, 8))
		for n: Dictionary in pescoco.nodulos: # os maiores se veem
			if n.cm >= 2.0:
				var q: Vector2 = Pescoco.REGIOES[n.onde]
				_desenho.draw_circle(q + Vector2(1, 2), 1.7 * n.cm + 1.5, Color(pele.darkened(0.3), 0.35))
				_desenho.draw_circle(q, 1.7 * n.cm, Color(pele.lightened(0.1), 0.55))
		_desenho.draw_texture(_folhas.frente_pano, Vector2.ZERO)
		return
	_coluna("lado_cama")
	_coluna("lado", pele)
	_desenhar_veias(pele)
	_coluna("lado_cabelo", _cabelo)
	_coluna("lado_pano")

func _desenhar_veias(pele: Color) -> void: # sem luz de lado, quase não se veem
	var ate := altura_da_coluna()
	var foco := ponto if gesto == "luz" else Vector2(-99, -99)
	for i in 2:
		var pontos: PackedVector2Array = _pontos[graus][1 - i] # a de dentro primeiro
		var externa := i == 1
		var cheia := Pescoco.cheia_ate(pontos, ate, graus)
		if externa and tapou > 0.0:
			cheia = maxi(cheia, int(lerpf(cheia, pontos.size(), tapou)))
		if cheia < 2:
			continue
		var pulsa := onda(_ouvindo_agora()) * (1.0 - tapou)
		for k in cheia - 1:
			var de := pontos[k]
			var claro := 0.24 + 0.76 * _luz * clampf(1.5 - de.distance_to(foco) / 46.0, 0.0, 1.0)
			var lado := (pontos[k + 1] - de).orthogonal()
			var some := clampf((cheia - k) / 5.0, 0.35, 1.0)
			if externa:
				_desenho.draw_line(de + lado * -2.0, pontos[k + 1] + lado * -2.0, Color(pele.darkened(0.55), 0.75 * claro * some), 2.0)
				_desenho.draw_line(de, pontos[k + 1], Color(pele.darkened(0.2).lerp(Color("3f63b0"), 0.6), 0.95 * claro * some), 3.0)
				_desenho.draw_line(de + lado * 1.5, pontos[k + 1] + lado * 1.5, Color(pele.lightened(0.35), 0.75 * claro * some), 1.0)
			else:
				_desenho.draw_line(de, pontos[k + 1], Color(pele.lightened(0.16), (0.10 + 0.35 * minf(pulsa, 1.0)) * claro * some), 9.0)
				_desenho.draw_line(de + lado * -5.0, pontos[k + 1] + lado * -5.0, Color(pele.darkened(0.4), (0.15 + 0.35 * minf(pulsa, 1.0)) * claro * some), 2.0)

func _escrever(texto: String, onde: Vector2, cor := PAPEL) -> void:
	var fonte := get_theme_default_font()
	_maos.draw_string_outline(fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, TINTA)
	_maos.draw_string(fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, cor)

func _desenhar_maos() -> void:
	if de_frente:
		_escrever("D", Vector2(4, 16))
		_escrever("E", Vector2(224, 16))
	else:
		var l: Vector2 = Pescoco.LOUIS[graus]
		if gesto == "regua" or ficha.dificuldade == "simples" or treino:
			_maos.draw_circle(l, 3.0, TINTA)
			_maos.draw_circle(l, 2.0, Color("f5c97a"))
		if medida and medida.graus == graus and (gesto == "regua" or _pagina == "descrever"):
			_desenhar_regua(l)
		if _apertando: # a outra mão, na barriga, fora do desenho
			_maos.draw_arc(Vector2(24, 24), 11.0, -PI / 2.0, -PI / 2.0 + TAU * minf(apertou / APERTA_POR, 1.0), 24, Color("e0843c") if apertou >= APERTA_POR else Color("f2c14e"), 5.0)
			_escrever("mão na barriga", Vector2(42, 29))
	if _pagina != "examinar":
		return
	if de_frente and gesto == "carocos" and (ficha.dificuldade == "simples" or treino):
		for r: String in Pescoco.REGIOES:
			if not tateou.has(r):
				_maos.draw_set_transform(Pescoco.REGIOES[r], 0.0, Pescoco.TAMANHO[r.get_slice("_", 0)] / 10.0)
				_maos.draw_arc(Vector2.ZERO, 10.0, 0.0, TAU, 24, Color(PAPEL, 0.55), 1.0)
				_maos.draw_set_transform(Vector2.ZERO)
	elif not de_frente and gesto == "dedos" and (ficha.dificuldade == "simples" or treino):
		_maos.draw_arc(Pescoco.na_tela(Pescoco.CAROTIDA, graus), 6.0, 0.0, TAU, 18, Color(PAPEL, 0.6), 1.0)
	if ponto.x < 0.0:
		return
	match gesto:
		"luz": _desenhar_lanterna()
		"dedos":
			var b: float = motor.bate(_ouvindo_agora())
			_maos.draw_texture(_folhas.dedos_mao, (ponto - Vector2(4, 17) + Vector2(1.0, -2.5) * b).round())
			if b > 0.15 and not so_de_ouvido():
				_maos.draw_arc(ponto, 7.0 + 6.0 * b, PI * 0.5, PI * 1.5, 14, Color(Color("ff6b6b"), minf(1.2 * b, 1.0)), 2.0)
		"traqueia":
			if sentiu_a_traqueia: # quanto sobra de cada lado
				var meio := Pescoco.FURCULA + Vector2(float(pescoco.traqueia), -10)
				for s: float in [-1.0, 1.0]:
					var ate := Vector2(Pescoco.FURCULA.x + s * 22.0, meio.y)
					_maos.draw_line(meio + Vector2(s * 9.0, 0), ate, Color("f5c97a"), 2.0)
					_maos.draw_line(ate + Vector2(0, -4), ate + Vector2(0, 4), Color("f5c97a"), 2.0)
			_maos.draw_texture(_folhas.dedos_mao, (ponto - Vector2(4, 14)).round())
		"carocos":
			var volta := Vector2.from_angle(_tempo * 7.0) * Vector2(2.5, 2.0) # em círculo
			var n := nodulo_em(regiao_em(ponto))
			if n:
				var q: Vector2 = Pescoco.REGIOES[n.onde] - (volta * 0.6 if n.get("rola", true) else Vector2.ZERO)
				_maos.draw_circle(q + Vector2(1, 1), 2.2 * n.cm + 2.5, Color(TINTA, 0.35))
				_maos.draw_circle(q, 2.2 * n.cm + 1.5, cor_da_pele().lightened(0.22))
			var vira: bool = ponto.x < LADO / 2.0
			var mao: Texture2D = _folhas.dedos_mao
			var canto := (ponto + volta - Vector2(4, 17)).round()
			if vira: # a mão vem de fora, dos dois lados
				_maos.draw_set_transform(Vector2(2.0 * (ponto.x + volta.x), 0), 0.0, Vector2(-1, 1))
			_maos.draw_texture(mao, canto)
			_maos.draw_set_transform(Vector2.ZERO)

func _desenhar_lanterna() -> void: # rente à pele: a sombra é que mostra a veia
	var dir := (Pescoco.na_tela(Vector2(60, -40), graus) - Pescoco.na_tela(Vector2(60, 40), graus)).normalized() # da frente para trás
	var de := ponto - dir * 52.0
	var lado := dir.orthogonal()
	for k in 3:
		var abre := 30.0 - 7.0 * k
		_maos.draw_colored_polygon(PackedVector2Array([de + lado * 5.0, ponto + dir * 26.0 + lado * abre, ponto + dir * 34.0, ponto + dir * 26.0 - lado * abre, de - lado * 5.0]), Color(1.0, 0.93, 0.62, 0.075 * _luz))
	var cabo := de - dir * 34.0
	_maos.draw_line(cabo, de, TINTA, 13.0)
	_maos.draw_line(cabo + dir * 1.0, de - dir * 1.0, Color("5a6478"), 10.0)
	_maos.draw_line(cabo + dir * 1.0 + lado * 2.5, de - dir * 1.0 + lado * 2.5, Color("8f9bb0"), 2.0)
	_maos.draw_line(de - dir * 7.0, de + dir * 1.0, TINTA, 17.0)
	_maos.draw_line(de - dir * 6.0, de, Color("f2c14e"), 13.0)

func _desenhar_regua(l: Vector2) -> void: # uma em pé no ângulo de Louis, outra na horizontal até o fim da coluna
	var x := minf(l.x + 26.0, 226.0)
	var y: float = medida.onde.y
	_maos.draw_line(l, Vector2(x + 4.0, l.y), PAPEL, 1.0)
	var alto := maxf(maxf(medida.cm + 2.0, 6.0) * Pescoco.POR_CM, 0.0)
	_maos.draw_rect(Rect2(x - 5.0, l.y - alto - 1.0, 11, alto + 2.0), TINTA)
	_maos.draw_rect(Rect2(x - 4.0, l.y - alto, 9, alto), Color("f2d36b"))
	for k in int(alto / Pescoco.POR_CM) + 1:
		_maos.draw_line(Vector2(x - 4.0, l.y - k * Pescoco.POR_CM), Vector2(x + (3.0 if k % 5 == 0 else 0.0), l.y - k * Pescoco.POR_CM), TINTA, 1.0)
	_maos.draw_line(Vector2(medida.onde.x, y), Vector2(x + 5.0, y), TINTA, 5.0)
	_maos.draw_line(Vector2(medida.onde.x, y), Vector2(x + 5.0, y), PAPEL, 3.0)
	_escrever("%d cm" % roundi(medida.cm), Vector2(clampf(medida.onde.x - 8.0, 4.0, 190.0), y - 6.0))

func _por_cima_do_traco(c: Control) -> void:
	if so_de_ouvido():
		return
	var fonte := get_theme_default_font()
	c.draw_string(fonte, Vector2(8, 15), "Pulso", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8fcbbd"))
	if _contou >= CONTA:
		c.draw_string(fonte, Vector2(8, 47), "%d por minuto" % roundi(motor.coracao.fc), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPEL)
