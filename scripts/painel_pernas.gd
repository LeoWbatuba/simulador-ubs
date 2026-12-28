extends PainelExame
# O exame das pernas: olhar as duas, apertar a canela e ver se a marca fica, medir as panturrilhas na mesma altura, comparar o calor, sentir os pulsos e abrir os dedos do pé.
# De frente, a perna direita da pessoa fica à esquerda da tela. Por trás, ela fica em pé, e aí as veias enchem.
# O jogo não diz o nome do que há. Quem sabe é Pernas.

const GESTOS := {"apertar": ["Apertar", 62, "Segure o botão por uns segundos e solte. Veja se a marca fica, e até onde ela sobe."], "calor": ["Calor", 50, "O dorso da mão sente melhor. Encoste numa perna, depois na outra, na mesma altura."],
	"fita": ["Fita", 46, "Clique numa perna e arraste até a altura que quer. Depois faça igual na outra."], "pulso": ["Pulso", 52, "Dois dedos, sem apertar: na parte de cima do pé e atrás do osso de dentro do tornozelo. Espere algumas batidas."], "dedos": ["Dedos do pé", 90, "Clique num pé para abrir os dedos e olhar entre eles."]}
const CAMADAS := ["vermelha", "vermelha_alta", "difusa", "rosada", "escura", "varizes", "bolhas", "descama", "pelos", "torcao"] # as colunas da folha de pele
const DURA := [0.0, 4.0, 9.0, 18.0] # segundos que a marca do dedo leva para sumir
const CONTA := 10.0

var pernas := {} # lado: o que há
var tipo := "mulher"
var gesto := "apertar"
var por_tras := false
var fitas := {} # lado: {y, cm, abaixo}
var apertou := {} # lado: vezes que o dedo ficou o bastante
var sentiu_calor := {}
var palpou := {} # lado: segundos com o dedo no pé
var achou := {} # "direita pe": true
var abriu := {}
var marcas: Array = [] # as covas que o dedo deixou: {p, funda, idade}
var forca := 0.0
var cara := "neutro"
var escolhidos := ["direita", "esquerda"] # de que perna você está falando ao descrever
var _apertando := false
var _doeu := false
var _cara_dura := 0.0
var _tempo := 0.0
var _aberto := "" # o pé que está com os dedos abertos
var _contou := 0.0
var _desenho: Control
var _maos: Control
var _face: AtlasTexture
var _folhas := {}
var _figuras := {}

func _ready() -> void:
	tipo = tipo_de_corpo(ficha.caso)
	var dados: Dictionary = treino.pernas if treino else ficha.caso.get("pernas", {})
	for l: String in Pernas.LADOS:
		pernas[l] = Pernas.de(dados, l, tipo)
	descricao = Pernas.vazia()
	motor = Pulsacao.new({} if treino else ficha.coracao(), float(treino.fc if treino else ficha.caso.pressao.frequencia), hash(ficha.caso.id))
	comecar("Exame das pernas")
	for f: String in ["frente", "costas", "frente_pele", "costas_pele", "pano", "dedos", "dedos_por_cima"]:
		_folhas[f] = load("res://arte/pernas/%s.png" % f)
	for v: String in ["frente", "costas"]:
		_figuras[v] = _folhas[v].get_image()
	_figuras.pano = _folhas.pano.get_image()
	for d: String in ["abdome/mao_que_aperta", "torax/dedos"]:
		_folhas[d.get_file() + "_mao"] = load("res://arte/%s.png" % d)
	_desenho = _tela_por_cima(_desenhar_pernas)
	_maos = _tela_por_cima(_desenhar_maos)
	_face = AtlasTexture.new()
	_face.atlas = load("res://arte/maca/%s_rosto.png" % ficha.caso.id)
	_abrir_pagina("examinar")
	posicionar.emit("sentado" if _sentada() else "deitado")
	ligar_som()

func _sentada() -> bool:
	return na_cadeira != "" or ficha.caso.has("nao_deita")

func paginas() -> Dictionary:
	return {"examinar": _pagina_de_examinar, "descrever": _pagina_de_descrever}

func _pagina_de_examinar() -> void:
	_janela_ao_vivo("Treino: nada daqui gasta o dia nem entra em prontuário. Compare sempre uma perna com a outra.")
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
	_tela_do_traco.show()
	var x := 260.0
	for g: String in GESTOS:
		_b["gesto_" + g] = botao(GESTOS[g][0], Rect2(x, 156, GESTOS[g][1], 24), pegar.bind(g))
		x += GESTOS[g][1] + 6
	_b.tras = botao("Ver por trás", Rect2(260, 184, 100, 24), virar)
	_r_aviso = rotulo("", Vector2(260, 214), 352)
	if treino:
		_botoes_do_treino()
		_b.outro.text = "Outras pernas"
		avisar(treino.procure if treino.get("mostra", true) else "Que pernas são estas?")
	else:
		_b.descrever = botao("Descrever o que achei", Rect2(458, 282, 154, 24), _abrir_pagina.bind("descrever"))
		_b.normal = botao("Pernas normais", Rect2(458, 310, 154, 24), func() -> void: registrar(Pernas.normal()))
		avisar(GESTOS.apertar[2])

func _pagina_de_descrever() -> void:
	soltar()
	ponto = Vector2(-99, -99)
	_aberto = ""
	_tela_do_traco.hide()
	var x := 260.0
	for l: Array in [["as_duas", "As duas", 110], ["direita", "Direita", 112], ["esquerda", "Esquerda", 112]]:
		_b["lado_" + l[0]] = botao(l[1], Rect2(x, 32, l[2], 24), _falar_de.bind(l[0]))
		x += l[2] + 9
	_fila("Inchaço: até onde sobe", "inchaco", Pernas.INCHACO, 260, 60, 71)
	_fila("Marca do dedo", "marca", Pernas.MARCA, 260, 104, 58)
	_fila("Cor da pele", "cor", Pernas.COR, 440, 104, 58)
	rotulo("E mais", Vector2(260, 148))
	x = 260.0
	var y := 165.0
	for o: String in Pernas.OUTROS:
		var largo: float = 18.0 + 6.6 * Pernas.OUTROS[o][0].length()
		if x + largo > 614.0:
			x = 260.0
			y += 26.0
		_b["outro_" + o] = botao(Pernas.OUTROS[o][0], Rect2(x, y, largo, 24), _marcar.bind(o))
		x += largo + 3.0
	_fila("Pulsos do pé", "pulso", Pernas.PULSO, 260, 219, 71)
	_r_aviso = rotulo("", Vector2(14, 278), 436)
	_b.voltar = botao("Voltar", Rect2(458, 282, 154, 24), _abrir_pagina.bind("examinar"))
	_b.anotar = botao("Anotar", Rect2(458, 310, 154, 24), func() -> void: registrar(descricao))

func _fila(titulo: String, campo: String, opcoes: Dictionary, x: float, y: float, passo: float) -> void:
	rotulo(titulo, Vector2(x, y))
	for o: String in opcoes:
		_escolha(campo, o, opcoes[o][0], Rect2(x, y + 17, passo - 2, 24))
		x += passo

func _falar_de(l: String) -> void:
	escolhidos = Pernas.LADOS.duplicate() if l == "as_duas" else [l]
	_acender()

func _falta_fazer(campo: String) -> String: # não se descreve o que não se procurou
	match campo:
		"marca": return "" if escolhidos.all(func(l: String) -> bool: return apertou.has(l)) else "Você ainda não apertou %s por uns segundos." % _essas()
		"quente": return "" if sentiu_calor.size() == 2 else "Encoste a mão nas duas pernas, para comparar."
		"dor": return "" if escolhidos.all(func(l: String) -> bool: return apertou.has(l)) else "Você ainda não apertou %s." % _essas()
		"rachadura": return "" if escolhidos.all(func(l: String) -> bool: return abriu.has(l)) else "Você ainda não abriu os dedos %s." % ("dos dois pés" if escolhidos.size() == 2 else "desse pé")
		"pulso": return "" if escolhidos.all(func(l: String) -> bool: return palpou.get(l, 0.0) > 1.5) else "Você ainda não pôs o dedo %s." % ("nos dois pés" if escolhidos.size() == 2 else "nesse pé")
	return ""

func _essas() -> String:
	return "as duas pernas" if escolhidos.size() == 2 else "essa perna"

func _escolher(campo: String, valor: String) -> void:
	var falta := _falta_fazer(campo)
	if falta:
		avisar(falta)
		return
	var ja: bool = escolhidos.all(func(l: String) -> bool: return descricao[l].get(campo, "") == valor)
	for l: String in escolhidos:
		if ja:
			descricao[l].erase(campo)
		else:
			descricao[l][campo] = valor
	_acender()

func _marcar(o: String) -> void:
	var falta := _falta_fazer(o)
	if falta:
		avisar(falta)
		return
	var ja: bool = escolhidos.all(func(l: String) -> bool: return o in descricao[l].get("outros", []))
	for l: String in escolhidos:
		var tem: Array = descricao[l].get_or_add("outros", [])
		tem.erase(o)
		if not ja:
			tem.append(o)
	_acender()

func registrar(d: Dictionary) -> void:
	if not Pernas.pronta(d):
		return
	if apertou.size() < 2:
		avisar("Você ainda não apertou as duas pernas por uns segundos.")
		return
	var feito := d.duplicate(true)
	if d == Pernas.normal() and Pernas.LADOS.all(func(l: String) -> bool: return palpou.get(l, 0.0) > 1.5):
		for l: String in Pernas.LADOS:
			feito[l].pulso = "cheio"
	if fitas.size() == 2:
		feito.fita = {"direita": fitas.direita.duplicate(), "esquerda": fitas.esquerda.duplicate()}
	ficha.descrever(Pernas.PERNAS, feito)
	fechar()

# ---------- os lugares
func lado_em(p: Vector2) -> String: # de que perna é o ponto da tela
	return Pernas.LADOS[(0 if p.x < LADO / 2.0 else 1) if not por_tras else (1 if p.x < LADO / 2.0 else 0)]

func na_perna(p: Vector2) -> Vector2: # o ponto, como se fosse sempre a perna desenhada à esquerda
	return p if p.x < LADO / 2.0 else Vector2(LADO - p.x, p.y)

func na_tela(l: String, p: Vector2) -> Vector2:
	return p if (l == "direita") != por_tras else Vector2(LADO - p.x, p.y)

func _vista() -> String:
	return "costas" if por_tras else "frente"

func largura(l: String, y: float) -> float: # quanto a perna mede ali, em pontos do desenho
	var im: Image = _figuras["costas" if por_tras else "frente"]
	var linha := int(y) + int(LADO) * int(pernas[l].inchaco)
	var n := 0
	for x in 118:
		if im.get_pixel(x, linha).a > 0.5:
			n += 1
	return n

func em_cm(l: String, y: float) -> float:
	return float(pernas[l].medida) * largura(l, y) / largura(l, Pernas.OSSO + 10.0 * Pernas.POR_CM)

func na_pele(p: Vector2) -> bool:
	if not Rect2(0, 0, LADO, LADO).has_point(p) or _figuras.pano.get_pixelv(Vector2i(p)).a > 0.5:
		return false
	return _figuras[_vista()].get_pixelv(Vector2i(p) + Vector2i(0, int(LADO) * int(pernas[lado_em(p)].inchaco))).a > 0.5

func inchada(p: Vector2) -> bool:
	return p.y > Pernas.COMECA[int(pernas[lado_em(p)].inchaco)]

func _vermelha(p: Vector2) -> bool:
	var d: Dictionary = pernas[lado_em(p)]
	return d.cor in ["vermelha", "rosada", "difusa"] and p.y > (62.0 if d.inchaco >= 3 else 112.0) and p.y < 212.0

func calor_em(p: Vector2) -> int:
	return int(pernas[lado_em(p)].quente) if _vermelha(p) or inchada(p) and p.y < 200.0 else 0

func dor_em(p: Vector2) -> int:
	var d: Dictionary = pernas[lado_em(p)]
	var q := na_perna(p)
	if d.torcao:
		return 1 if q.x < Pernas.MEIO - 8.0 and q.y > 172.0 and q.y < 212.0 else 0
	if d.cor == "vermelha":
		return int(d.dor) if _vermelha(p) else 0
	return int(d.dor) if por_tras and Pernas.PANTURRILHA.has_point(q) else 0

# ---------- o que você faz
func pegar(g: String) -> void:
	soltar()
	gesto = g
	_aberto = ""
	ponto = Vector2(-99, -99)
	if g in ["dedos"] and por_tras:
		virar()
	if ficha.dificuldade != "dificil" or treino:
		avisar(GESTOS[g][2])
	_acender()

func virar() -> void:
	soltar()
	por_tras = not por_tras
	ponto = Vector2(-99, -99)
	marcas.clear()
	_aberto = ""
	if gesto == "dedos":
		gesto = "apertar"
	posicionar.emit(("em_pe_de_costas" if por_tras else "deitado") if not _sentada() else "sentado")
	avisar(("\"Fique em pé, de costas para mim.\" Agora a esquerda está à esquerda." if na_cadeira == "" else "Você levanta uma perna de cada vez para ver atrás.") if por_tras else "\"Pode deitar de novo.\"" if not _sentada() else "De frente de novo.")
	_acender()

func por(onde: Vector2) -> void:
	if _pagina != "examinar":
		return
	if _aberto:
		_aberto = ""
		return
	if not na_pele(onde):
		if gesto == "pulso" or gesto == "calor":
			ponto = Vector2(-99, -99)
		return
	ponto = onde
	var l := lado_em(onde)
	match gesto:
		"apertar":
			_apertando = true
			_doeu = false
			forca = 0.0
		"calor":
			sentiu_calor[l] = true
			var quente := calor_em(onde)
			if ficha.dificuldade != "dificil" or treino:
				avisar(["Morna, como o resto do corpo.", "Um pouco mais quente.", "Bem mais quente que a pele em volta."][quente])
		"fita":
			_passar_a_fita(l, onde.y)
		"dedos":
			if onde.y < 196.0:
				avisar("Clique no pé.")
			else:
				_aberto = l
				abriu[l] = true
				avisar("Pé %s. Clique de novo para soltar." % ("direito" if l == "direita" else "esquerdo"))

func _passar_a_fita(l: String, y: float) -> void:
	y = clampf(y, Pernas.OSSO + 4.0, 172.0)
	var outra: String = "esquerda" if l == "direita" else "direita"
	if ficha.dificuldade == "simples" and fitas.has(outra) and absf(fitas[outra].y - y) < 8.0:
		y = fitas[outra].y
	fitas[l] = {"y": y, "cm": em_cm(l, y), "abaixo": (y - Pernas.OSSO) / Pernas.POR_CM}
	var t := "%s: %d cm, medidos %d cm abaixo da ponta de osso." % [Abdome._maiuscula(l), roundi(fitas[l].cm), roundi(fitas[l].abaixo)]
	if fitas.has(outra):
		t += " A outra: %d cm, a %d." % [roundi(fitas[outra].cm), roundi(fitas[outra].abaixo)]
	avisar(t)

func arrastar(onde: Vector2) -> void:
	if _pagina != "examinar" or gesto == "dedos" or _aberto:
		return
	if gesto == "apertar":
		if _apertando and onde.distance_to(ponto) > 14.0: # saiu do lugar
			soltar()
		return
	por(onde)

func soltar() -> void:
	if _apertando:
		var l := lado_em(ponto)
		if forca >= 0.95:
			apertou[l] = true
			var funda: int = pernas[l].marca if inchada(ponto) else 0
			if funda > 0:
				marcas.append({"p": ponto, "funda": funda, "idade": 0.0})
			if (ficha.dificuldade != "dificil" or treino) and not _doeu:
				avisar(pernas[l].joelho if pernas[l].joelho and ponto.y < 56.0 else ["A pele volta na hora.", "Fica uma marca rasa. Conte quanto demora.", "Fica uma marca. Conte quanto demora.", "Fica uma marca funda. Conte quanto demora."][funda])
		elif not _doeu:
			avisar("Rápido demais. Aperte por uns segundos: é o tempo que o líquido leva para sair de baixo do dedo.")
	_apertando = false
	forca = 0.0

func teclas() -> Array:
	match gesto:
		"pulso": return ([Vector2(69, 206), Vector2(LADO - 69, 206), Vector2(83, 193), Vector2(LADO - 83, 193)] if not por_tras else [Vector2(79, 192), Vector2(LADO - 79, 192)])
		"dedos": return [Vector2(62, 214), Vector2(LADO - 62, 214)]
		"fita": return [Vector2(62, 105), Vector2(LADO - 62, 105)]
	return [Vector2(62, 172), Vector2(LADO - 62, 172), Vector2(62, 140), Vector2(LADO - 62, 140), Vector2(62, 96), Vector2(LADO - 62, 96)]

func lugar_do_pulso(l: String) -> Dictionary: # nome: ponto na tela, do que se alcança desta vista
	return {"tornozelo": na_tela(l, Vector2(79, 192))} if por_tras else {"pe": na_tela(l, Pernas.PULSO_EM.pe), "tornozelo": na_tela(l, Pernas.PULSO_EM.tornozelo)}

func fechar() -> void:
	posicionar.emit("sentado" if _sentada() else "deitado")
	super()

# ---------- o tempo passa
func _process(delta: float) -> void:
	_tempo += delta
	motor.forca = 0.0
	if gesto == "pulso" and ponto.x > 0.0 and _pagina == "examinar":
		var l := lado_em(ponto)
		if ponto.y > 178.0:
			palpou[l] = palpou.get(l, 0.0) + delta
		for onde: String in lugar_do_pulso(l):
			var perto := clampf(1.6 - ponto.distance_to(lugar_do_pulso(l)[onde]) / 6.0, 0.0, 1.0)
			if perto > 0.0:
				motor.forca = maxf(motor.forca, perto * float(pernas[l][onde]))
				if perto > 0.6:
					achou["%s %s" % [l, onde]] = true
		_contou = _contou + delta if motor.forca > 0.3 else 0.0
	else:
		_contou = 0.0
	_tocar(delta)
	if _apertando:
		forca = move_toward(forca, 1.0, delta * 0.7)
		if forca > 0.45 and not _doeu and dor_em(ponto) > 0:
			_doeu = true
			apertou[lado_em(ponto)] = true
			cara = "dor" if dor_em(ponto) >= 2 else "incomodo"
			_cara_dura = 1.6
			if ficha.dificuldade != "dificil" or treino:
				avisar(("Dói por fora. Nos ossos, não." if pernas[lado_em(ponto)].torcao else "Dói." if dor_em(ponto) >= 2 else "Incomoda.") + (" Compare com a outra." if ficha.dificuldade == "simples" else ""))
	for m: Dictionary in marcas:
		m.idade += delta
	marcas = marcas.filter(func(m: Dictionary) -> bool: return m.idade < DURA[m.funda])
	_cara_dura = maxf(_cara_dura - delta, 0.0)
	if _cara_dura <= 0.0:
		cara = "neutro"
	var coluna: int = {"neutro": 1 if fmod(_tempo, 3.8) > 3.65 else 0, "incomodo": 2, "dor": 3}[cara]
	_face.region = Rect2(72 * coluna, 0, 72, 58)
	_desenho.queue_redraw()
	_maos.queue_redraw()
	_tela_do_traco.queue_redraw()

# ---------- desenho
func _ligados() -> Array:
	var l := ["gesto_" + gesto, "lado_as_duas" if escolhidos.size() == 2 else "lado_" + escolhidos[0]]
	if por_tras:
		l.append("tras")
	for c: String in ["inchaco", "marca", "cor", "pulso"]:
		var v: String = descricao[escolhidos[0]].get(c, "")
		if v and escolhidos.all(func(x: String) -> bool: return descricao[x].get(c, "") == v):
			l.append("%s=%s" % [c, v])
	for o: String in Pernas.OUTROS:
		if escolhidos.all(func(x: String) -> bool: return o in descricao[x].get("outros", [])):
			l.append("outro_" + o)
	return l

func _acender() -> void:
	super()
	if _b.has("anotar"):
		_b.anotar.disabled = not Pernas.pronta(descricao)
		avisar(Pernas.em_texto(descricao) if Pernas.pronta(descricao) else "Diga até onde vai o inchaço em cada perna, mesmo que não haja nenhum.")

func camadas(l: String) -> Array: # [nome, quanto aparece], de baixo para cima
	var p: Dictionary = pernas[l]
	var c := []
	if tipo == "homem":
		c.append(["pelos", 1.0])
	match p.cor:
		"vermelha": c.append(["vermelha_alta" if p.inchaco >= 3 else "vermelha", 1.0])
		"rosada", "escura", "difusa": c.append([p.cor, 1.0])
	if p.varizes:
		c.append(["varizes", 1.0 if por_tras else 0.55]) # deitada, a veia esvazia
	for o: String in ["descama", "bolhas", "torcao"]:
		if p[o]:
			c.append([o, 1.0])
	return c

func _desenhar_pernas() -> void:
	var pele := cor_da_pele()
	var escura := pele.get_luminance() < 0.36
	for i in 2:
		var l := lado_em(Vector2(118 * i + 50, 0))
		var linha := LADO * int(pernas[l].inchaco)
		_desenho.draw_texture_rect_region(_folhas[_vista()], Rect2(118 * i, 0, 118, LADO), Rect2(118 * i, linha, 118, LADO), pele)
		for c: Array in camadas(l):
			var cor := Color(1, 1, 1, c[1])
			if escura and c[0] in ["vermelha", "vermelha_alta", "rosada", "difusa"]: # na pele escura, o vermelho aparece arroxeado
				cor = Color(0.62, 0.42, 0.62, c[1])
			_desenho.draw_texture_rect_region(_folhas[_vista() + "_pele"], Rect2(118 * i, 0, -118 if i == 1 else 118, LADO), Rect2(118 * CAMADAS.find(c[0]), linha, 118, LADO), cor)
	for m: Dictionary in marcas:
		var f: float = (1.0 - m.idade / DURA[m.funda]) * [0.0, 0.45, 0.75, 1.0][m.funda]
		_desenho.draw_set_transform(m.p, 0.0, Vector2(1.0, 0.85))
		_desenho.draw_circle(Vector2.ZERO, 8.0, Color(pele.darkened(0.45), 0.35 * f))
		_desenho.draw_circle(Vector2(0, -1), 6.0, Color(pele.darkened(0.5), 0.6 * f))
		_desenho.draw_arc(Vector2.ZERO, 8.0, 0.2, PI - 0.2, 14, Color(pele.lightened(0.45), 0.9 * f), 1.5)
		_desenho.draw_set_transform(Vector2.ZERO)
	_desenho.draw_texture(_folhas.pano, Vector2.ZERO)

func _escrever(texto: String, onde: Vector2, cor := PAPEL) -> void:
	var fonte := get_theme_default_font()
	_maos.draw_string_outline(fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, TINTA)
	_maos.draw_string(fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, cor)

func _desenhar_maos() -> void:
	for i in 2: # de que lado é cada uma
		var l := lado_em(Vector2(118 * i + 50, 0))
		_escrever("D" if l == "direita" else "E", Vector2(4 if i == 0 else 224, 32), Color("f5c97a") if _pagina == "descrever" and l in escolhidos else PAPEL)
	for l: String in fitas if gesto == "fita" or _pagina == "descrever" else {}:
		_desenhar_fita(l)
	if _aberto:
		_desenhar_dedos()
		return
	if _pagina != "examinar":
		return
	if gesto == "pulso" and (ficha.dificuldade == "simples" or treino):
		for l: String in Pernas.LADOS:
			for q: Vector2 in lugar_do_pulso(l).values():
				_maos.draw_arc(q, 5.0, 0.0, TAU, 16, Color(PAPEL, 0.55), 1.0)
	if ponto.x < 0.0:
		return
	match gesto:
		"apertar":
			if _apertando:
				for k in 3:
					_maos.draw_arc(ponto + Vector2(0, 2), 20.0 + 5.0 * k - 6.0 * forca, 0.0, TAU, 32, Color(TINTA, (0.28 - 0.08 * k) * forca), 3.0)
				_maos.draw_texture(_folhas.mao_que_aperta_mao, (ponto - Vector2(24, 12 + 10.0 * (1.0 - forca))).round(), Color.WHITE.darkened(0.12 * forca))
				_maos.draw_arc(Vector2(118, 22), 9.0, -PI / 2.0, -PI / 2.0 + TAU * forca, 24, Color("e0843c") if forca >= 0.95 else Color("f2c14e"), 5.0) # quanto falta
		"calor":
			_maos.draw_texture(MAO_ENCOSTADA, (ponto - Vector2(12, 18)).round())
			var quente := calor_em(ponto)
			for k in quente + 1: # o calor que sobe
				var x := ponto.x - 4.0 + 12.0 * k
				var onda := PackedVector2Array()
				for j in 9:
					onda.append(Vector2(x + 2.0 * sin(j * 0.9 + _tempo * (6.0 if quente else 2.5)), ponto.y - 20.0 - j * 2.0))
				_maos.draw_polyline(onda, Color(Color("ff8a5c") if quente else PAPEL, 0.9 if quente else 0.45), 2.0 if quente else 1.0)
		"pulso":
			var b: float = motor.bate(_ouvindo_agora())
			_maos.draw_texture(_folhas.dedos_mao, (ponto - Vector2(4, 17) + Vector2(1.0, -2.5) * b).round())
			if b > 0.25 and not so_de_ouvido():
				_maos.draw_arc(ponto, 7.0 + 5.0 * b, PI * 0.5, PI * 1.5, 14, Color(Color("ff6b6b"), 0.9 * b), 2.0)

func _desenhar_fita(l: String) -> void:
	var f: Dictionary = fitas[l]
	var i := 0 if na_tela(l, Vector2(10, 0)).x < 118.0 else 1
	var meio := na_tela(l, Vector2(Pernas.MEIO, 0)).x
	var meia := largura(l, f.y) / 2.0 + 1.0
	var faixa := PackedVector2Array()
	for k in 13:
		var t := k / 12.0 * 2.0 - 1.0
		faixa.append(Vector2(meio + meia * t, f.y + 5.0 * sqrt(maxf(1.0 - t * t, 0.0)))) # abraça a perna
	_maos.draw_polyline(faixa, TINTA, 8.0)
	_maos.draw_polyline(faixa, Color("f2d36b"), 6.0)
	for k in range(1, 12):
		_maos.draw_line(faixa[k] + Vector2(0, -3), faixa[k] + Vector2(0, 0 if k % 2 else 1), TINTA, 1.0)
	var x := 5.0 if i == 0 else 231.0 # a régua que desce da ponta de osso
	_maos.draw_line(Vector2(x, Pernas.OSSO), Vector2(x, f.y), PAPEL, 3.0)
	for k in int((f.y - Pernas.OSSO) / Pernas.POR_CM) + 1:
		_maos.draw_line(Vector2(x - 1, Pernas.OSSO + k * Pernas.POR_CM), Vector2(x + (3 if k % 5 == 0 else 1), Pernas.OSSO + k * Pernas.POR_CM), TINTA, 1.0)
	_escrever("%d cm" % roundi(f.cm), Vector2(meio - 16, f.y + 22))

func _desenhar_dedos() -> void: # de perto, entre o quarto e o quinto dedo
	_maos.draw_rect(Rect2(0, 0, LADO, LADO), Color(TINTA, 0.55))
	var area := Rect2(20, 20, 192, 192)
	_maos.draw_rect(area.grow(3), TINTA)
	_maos.draw_rect(area, Color("8fcbbd"))
	var vira := -1.0 if _aberto == "esquerda" else 1.0
	var onde := Rect2(area.position, Vector2(192 * vira, 192))
	_maos.draw_texture_rect(_folhas.dedos, onde, false, cor_da_pele())
	if pernas[_aberto].rachadura:
		_maos.draw_texture_rect(_folhas.dedos_por_cima, onde, false)

func _por_cima_do_traco(c: Control) -> void:
	if so_de_ouvido():
		return
	var fonte := get_theme_default_font()
	c.draw_string(fonte, Vector2(8, 15), "Pulso", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8fcbbd"))
	if _contou >= CONTA:
		c.draw_string(fonte, Vector2(8, 47), "%d por minuto" % roundi(motor.coracao.dados.get("pulso_no_punho", motor.coracao.fc)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPEL)
