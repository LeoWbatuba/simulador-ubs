extends PainelExame
# As mãos, de frente: estendidas, quietas no colo e indo até o seu dedo. A folha de papel aumenta o tremor fino, e contar de trás para a frente solta o de repouso.
# Clicar numa mão é pegar nela. O jogo não diz o nome do que há. Quem sabe é Maos.

const JEITOS := {"estendidas": ["Braços à frente", 110, "\"Estique os braços e abra os dedos.\" Olhe por alguns segundos. Depois ponha a folha."],
	"colo": ["Mãos no colo", 90, "\"Descanse as mãos no colo.\" Olhe sem pressa. Depois peça para contar de 100 para trás."],
	"alvo": ["Tocar meu dedo", 106, "Clique onde você quer pôr o seu dedo. A pessoa toca o próprio nariz e vem até ele."]}
const TAMANHO := [0.35, 0.5, 1.5, 3.8] # pontos que a mão anda em cada grau; todo mundo treme um pouco
const NA_FOLHA := [0.5, 2.6, 4.6, 7.0] # e a ponta da folha
const PONTA := Vector2(118, 170) # a ponta do indicador no desenho da mão que aponta
const PRIMEIRO_ALVO := Vector2(92, 150)
const IDA := 1.25 # segundos do nariz até o seu dedo
const OLHAR := 1.5 # segundos que valem como ter olhado
const CONTAR := 9.0

var na_maca := false
var maos := {}
var jeito := "estendidas"
var lado := "direita" # a que vai até o dedo
var folha := false
var contando := 0.0 # segundos que restam da conta
var olhou := {} # estendidas, folha, colo, contando: segundos
var tocou := {} # lado: quantas vezes chegou ao dedo
var pegou := false
var dedo := PRIMEIRO_ALVO
var fase := 0.0 # do caminho: 0 no nariz, 1 no dedo, 2 de volta
var indo := false
var outra := false # mudou o dedo de lugar enquanto a mão voltava: ela vem de novo
var _folhas := {}
var _desenho: Control
var _roupa := Color("a9d6cf") # na maca, o avental; na cadeira, a cor do que a pessoa veste no retrato

func _ready() -> void:
	maos = treino.maos if treino else ficha.caso.get("maos", {})
	descricao = Maos.vazia()
	comecar("Mãos", false)
	for f: String in ["fundo", "calca", "tronco", "estendida", "colo", "rola", "aponta", "alvo"]:
		_folhas[f] = load("res://arte/maos/%s.png" % f)
	if not na_maca and treino.is_empty():
		_roupa = cor_da_roupa(Ficha.desenho_de(ficha.caso))
	_desenho = _tela_por_cima(_desenhar)
	_abrir_pagina("examinar")
	posicionar.emit("sentado")

static func cor_da_roupa(id: String) -> Color: # a cor que mais aparece no peito, no primeiro quadro do retrato
	var caminho := "res://arte/%s.png" % id
	if not ResourceLoader.exists(caminho):
		return Color("a9d6cf")
	var im: Image = (load(caminho) as Texture2D).get_image()
	var quantos := {}
	for x in range(24, 73):
		for y in range(112, 132):
			var c := im.get_pixel(x, y)
			if c.a > 0.9 and c.v > 0.22: # o contorno não conta
				quantos[c] = quantos.get(c, 0) + 1
	var mais := Color("a9d6cf")
	for c: Color in quantos:
		if quantos[c] > quantos.get(mais, 0):
			mais = c
	return mais.lightened(0.12)

func paginas() -> Dictionary:
	return {"examinar": _pagina_de_examinar, "descrever": _pagina_de_descrever}

func _pagina_de_examinar() -> void:
	_janela_ao_vivo("Treino: nada daqui gasta o dia nem entra em prontuário. O que conta é quando treme: parada, estendida ou no uso.")
	_janela_do_rosto()
	var x := 260.0
	for j: String in JEITOS:
		_b["jeito_" + j] = botao(JEITOS[j][0], Rect2(x, 156, JEITOS[j][1], 24), pedir.bind(j))
		x += JEITOS[j][1] + 6
	match jeito:
		"estendidas": _b.folha = botao("Pôr a folha", Rect2(260, 184, 90, 24), por_a_folha)
		"colo": _b.contar = botao("\"Conte de 100 para trás\"", Rect2(260, 184, 168, 24), pedir_que_conte)
		"alvo":
			_b.lado_direita = botao("Direita", Rect2(260, 184, 66, 24), virar.bind("direita"))
			_b.lado_esquerda = botao("Esquerda", Rect2(332, 184, 72, 24), virar.bind("esquerda"))
	_r_aviso = rotulo("", Vector2(260, 214), 352)
	if treino:
		_botoes_do_treino()
		_b.outro.text = "Outras mãos"
		avisar(treino.procure if treino.get("mostra", true) else "Que mãos são estas?")
	else:
		_b.descrever = botao("Descrever o que achei", Rect2(458, 282, 154, 24), _abrir_pagina.bind("descrever"))
		_b.normal = botao("Mãos firmes", Rect2(458, 310, 154, 24), dizer_que_estao_firmes)
		avisar(JEITOS[jeito][2])

func _pagina_de_descrever() -> void:
	soltar()
	var y := 36.0
	for f: Array in [["estendidas", "Frente", Maos.ESTENDIDAS], ["colo", "No colo", Maos.COLO], ["alvo", "No dedo", Maos.ALVO]]:
		for l: String in Maos.LADOS:
			_fila("%s %s" % [f[1], "D" if l == "direita" else "E"], y, f[2].keys().map(func(o: String) -> Array: return [f[2][o][0], "%s_%s=%s" % [l, f[0], o], _escolher.bind(l + " " + f[0], o)]))
			y += 25.0
	rotulo("Palmas", Vector2(260, y + 3))
	_b.umidas = botao("Molhadas", Rect2(322, y, 80, 24), _marcar_umidas)
	_r_aviso = rotulo("", Vector2(14, 278), 436)
	_b.voltar = botao("Voltar", Rect2(458, 282, 154, 24), _abrir_pagina.bind("examinar"))
	_b.anotar = botao("Anotar", Rect2(458, 310, 154, 24), func() -> void: registrar(descricao))

# ---------- descrever
func _falta_fazer(l: String, campo: String, valor := "") -> String: # não se descreve o que não se procurou
	match campo:
		"estendidas":
			if olhou.get("estendidas", 0.0) < OLHAR:
				return "Você ainda não olhou as mãos estendidas por tempo bastante."
			if valor == "nao" and olhou.get("folha", 0.0) < OLHAR:
				return "Antes de dizer que não tremem, ponha a folha em cima e olhe a ponta dela."
		"colo":
			if olhou.get("colo", 0.0) < OLHAR:
				return "Você ainda não olhou as mãos paradas no colo."
			if valor == "nao" and olhou.get("contando", 0.0) < OLHAR:
				return "Antes de dizer que estão quietas, peça para contar de 100 para trás."
		"alvo":
			if tocou.get(l, 0) < 2:
				return "Peça à mão %s que toque o seu dedo em dois lugares, pelo menos." % l
	return ""

func _escolher(campo: String, valor: String) -> void: # campo: "direita colo"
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

func _marcar_umidas() -> void:
	if not pegou:
		avisar("Você ainda não pegou nas mãos. Volte e clique numa delas.")
		return
	descricao.umidas = not descricao.get("umidas", false)
	_acender()

func dizer_que_estao_firmes() -> void:
	var falta := _falta_fazer("direita", "estendidas", "nao")
	if falta:
		avisar(falta)
		return
	var d := Maos.normal()
	for l: String in Maos.LADOS: # o que mais você fez entra junto
		if olhou.get("contando", 0.0) >= OLHAR:
			d[l].colo = "nao"
		if tocou.get("direita", 0) > 1 and tocou.get("esquerda", 0) > 1:
			d[l].alvo = "nao"
	registrar(d)

func registrar(d: Dictionary) -> void:
	if not Maos.pronta(d):
		return
	ficha.descrever(Maos.MAOS, d)
	fechar()

# ---------- o que você faz
func pedir(j: String) -> void:
	jeito = j
	folha = false
	contando = 0.0
	indo = false
	fase = 0.0
	_abrir_pagina("examinar")
	if treino:
		avisar(JEITOS[j][2])

func por_a_folha() -> void:
	folha = not folha
	if folha:
		avisar("Uma folha em cima de cada mão. Olhe a ponta do papel, e não os dedos.")
	_acender()

func pedir_que_conte() -> void:
	contando = CONTAR
	avisar("\"Cem, noventa e nove, noventa e oito...\" Enquanto a cabeça conta, olhe as mãos.")
	_acender()

func virar(l: String) -> void:
	lado = l
	indo = false
	outra = false
	fase = 0.0
	avisar("Mão %s. Clique onde quer pôr o seu dedo." % l)
	_acender()

func por(onde: Vector2) -> void:
	if _pagina != "examinar":
		return
	ponto = onde
	if jeito == "alvo":
		dedo = Vector2(clampf(onde.x, 24, LADO - 24), clampf(onde.y, 96, 190))
		outra = indo and fase >= 1.0
		if not indo:
			fase = 0.0
		indo = true
	elif _na_mao(onde):
		pegou = true
		avisar("Molhadas. Ficou suor na sua luva." if maos.get("umidas", false) else "Secas, e na temperatura das suas.")
	else:
		avisar("Clique numa das mãos para pegar nela.")

func arrastar(onde: Vector2) -> void: # o dedo anda, e a mão vai atrás
	if jeito == "alvo" and _pagina == "examinar":
		dedo = Vector2(clampf(onde.x, 24, LADO - 24), clampf(onde.y, 96, 190))

func _na_mao(onde: Vector2) -> bool:
	var x := onde.x if onde.x < LADO / 2 else LADO - onde.x
	return Rect2(20, 80, 92, 118).has_point(Vector2(x, onde.y)) if jeito == "estendidas" else Rect2(34, 106, 74, 96).has_point(Vector2(x, onde.y))

func teclas() -> Array:
	return [Vector2(60, 110), Vector2(LADO - 60, 110)] if jeito == "estendidas" else [Vector2(64, 140), Vector2(LADO - 64, 140)] if jeito == "colo" else [Vector2(70, 140), Vector2(118, 180), Vector2(166, 130)]

# ---------- o tempo passa
func _process(delta: float) -> void:
	if _pagina == "examinar":
		if jeito != "alvo":
			olhou[jeito] = olhou.get(jeito, 0.0) + delta
		if folha:
			olhou.folha = olhou.get("folha", 0.0) + delta
		if contando > 0.0:
			olhou.contando = olhou.get("contando", 0.0) + delta
			contando = maxf(contando - delta, 0.0)
			if contando == 0.0:
				_acender()
		if indo:
			var antes := fase
			fase += delta / IDA if fase < 1.0 or fase > 1.4 else delta / 1.6
			if antes < 1.0 and fase >= 1.0:
				tocou[lado] = tocou.get(lado, 0) + 1
				avisar("Tocou. Mude o seu dedo de lugar e olhe o fim do caminho." if tocou[lado] < 2 else "Tocou. Faça igual com a outra mão." if tocou.size() < 2 else "Tocou.")
			if fase >= 2.2:
				indo = outra
				outra = false
				fase = 0.0
	_mexer_o_rosto(delta)
	_desenho.queue_redraw()

func ondula(l: String, por_segundo: float) -> float: # de -1 a 1; o tamanho sobe e desce, e as mãos não andam juntas
	var t := _tempo + (0.0 if l == "direita" else 0.37)
	return sin(t * TAU * por_segundo + sin(t * 1.9) * 0.6) * (0.72 + 0.28 * sin(t * 2.3))

func tremor(l: String) -> float: # quanto a mão está fora do lugar, em pontos, neste instante
	var p := Maos.de(maos, l)
	match jeito:
		"estendidas":
			var grau := int(p.estendidas)
			return TAMANHO[grau] * ondula(l, 6.0 if grau == 3 and not maos.get("umidas", false) else 9.5)
		"colo":
			var solto := int(p.colo) == 2 or int(p.colo) == 1 and contando > 0.0
			return 3.6 * ondula(l, 4.6) if solto else 0.0
	var falta := absf(1.0 - minf(fase, 1.4)) if indo else 1.0 # do caminho, até o seu dedo
	if fase >= 1.0:
		falta = 0.0
	var tamanho: float = TAMANHO[mini(int(p.estendidas), 2)]
	if p.alvo == "igual":
		tamanho = 3.8
	elif p.alvo == "piora":
		tamanho = 11.0 * pow(1.0 - falta, 2.0) * (0.35 if fase >= 1.0 else 1.0)
	return tamanho * ondula(l, 3.6 if p.alvo == "piora" else 6.0 if p.alvo == "igual" else 9.5)

func ponta_do_dedo() -> Vector2: # onde está o indicador da pessoa, que vem do nariz
	var nariz := Vector2(118, -46)
	var k := clampf(fase, 0.0, 1.0) if fase < 1.4 else 1.0 - clampf((fase - 1.4) / 0.8, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	return nariz.lerp(dedo + Vector2(0, -4), k) + Vector2(tremor(lado), tremor(lado) * 0.35)

# ---------- desenho
func _ligados() -> Array:
	var l := ["jeito_" + jeito, "lado_" + lado]
	if folha:
		l.append("folha")
	if contando > 0.0:
		l.append("contar")
	if descricao.get("umidas", false):
		l.append("umidas")
	for x: String in Maos.LADOS:
		for c: String in descricao[x]:
			l.append("%s_%s=%s" % [x, c, descricao[x][c]])
	return l

func _acender() -> void:
	super()
	if _b.has("anotar"):
		_b.anotar.disabled = not Maos.pronta(descricao)
		avisar(Maos.em_texto(descricao) if Maos.pronta(descricao) else "Diga como estavam as duas mãos com os braços à frente. O resto é o que mais você olhou.")

func _desenhar() -> void:
	var c := _desenho
	var pele := cor_da_pele()
	var veste: Dictionary = ficha.caso.get("aparencia", {})
	c.draw_texture(_folhas.fundo, Vector2.ZERO)
	c.draw_texture(_folhas.calca, Vector2.ZERO, Color(veste.get("calca", "3f5a86")).lightened(0.18))
	c.draw_texture(_folhas.tronco, Vector2.ZERO, _roupa)
	var respira := sin(_tempo * 1.4) * 0.8
	if jeito == "alvo":
		var p := ponta_do_dedo()
		if indo and fase < 1.0 or not indo: # o seu dedo por baixo, até a pessoa chegar
			c.draw_texture(_folhas.alvo, (dedo - Vector2(29, 2)).round())
		c.draw_set_transform(Vector2(p.x + (PONTA.x if lado == "esquerda" else -PONTA.x), p.y - PONTA.y), 0.0, Vector2(-1.0 if lado == "esquerda" else 1.0, 1.0))
		if indo:
			c.draw_texture(_folhas.aponta, Vector2.ZERO, pele)
			_suor(c, Vector2(108, 96))
		c.draw_set_transform(Vector2.ZERO)
		if indo and fase >= 1.0:
			c.draw_texture(_folhas.alvo, (dedo - Vector2(29, 2)).round())
		return
	for l: String in Maos.LADOS:
		var s := -1.0 if l == "esquerda" else 1.0
		var x := LADO if l == "esquerda" else 0.0
		var fora := tremor(l)
		if jeito == "estendidas":
			c.draw_set_transform(Vector2(x + fora * 0.35, respira * 1.4 + fora - 4.0), 0.0, Vector2(s, 1.0))
			c.draw_texture(_folhas.estendida, Vector2.ZERO, pele)
			_suor(c, Vector2(60, 106))
			if folha:
				_desenhar_folha(c, l)
		else:
			c.draw_set_transform(Vector2(x + fora * 0.3, fora * 0.35), 0.0, Vector2(s, 1.0))
			c.draw_texture(_folhas.colo, Vector2.ZERO, pele)
			c.draw_set_transform(Vector2(x + s * fora * 0.9, fora * 0.8), 0.0, Vector2(s, 1.0)) # o polegar e o indicador andam mais
			c.draw_texture(_folhas.rola, Vector2.ZERO, pele)
			_suor(c, Vector2(62, 134))
		c.draw_set_transform(Vector2.ZERO)

func _suor(c: Control, meio: Vector2) -> void: # gotas miúdas no dorso
	if maos.get("umidas", false):
		for g: Vector2 in [Vector2(-9, -12), Vector2(4, -6), Vector2(12, 6), Vector2(-3, 8), Vector2(-13, 3), Vector2(6, 16)]:
			c.draw_rect(Rect2((meio + g).round(), Vector2(2, 2)), Color("dff3ff", 0.85))

func _desenhar_folha(c: Control, l: String) -> void: # apoiada nos dedos; a ponta solta conta o que os dedos fazem
	var forca: float = NA_FOLHA[int(Maos.de(maos, l).estendidas)]
	var topo := PackedVector2Array()
	var fim := PackedVector2Array()
	var linhas := [PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]
	for i in 25:
		var x := 12.0 + i * 4.0
		var onda := sin(_tempo * TAU * 9.5 + i * 0.42 + (0.0 if l == "direita" else 1.7)) * (0.72 + 0.28 * sin(_tempo * 2.3))
		var cai := absf(i - 12.0) * 0.35
		topo.append(Vector2(x, 134.0 + cai * 0.4 + onda * forca * 0.15))
		fim.append(Vector2(x + onda * forca * 0.2, 208.0 + cai + onda * forca))
		for k in 3:
			linhas[k].append(topo[i].lerp(fim[i], 0.28 + k * 0.22) + Vector2(0, onda * forca * 0.2 * k))
	for i in 24: # tiras: a luz muda com a dobra
		var dobra := clampf((fim[i + 1].y - fim[i].y) / 3.0, -1.0, 1.0)
		c.draw_colored_polygon(PackedVector2Array([topo[i], topo[i + 1], fim[i + 1], fim[i]]), Color("f4efe2").darkened(0.05 + 0.10 * dobra))
	for r: PackedVector2Array in linhas:
		c.draw_polyline(r.slice(3, 22), Color("b9c6d2"), 1.0)
	c.draw_polyline(topo, TINTA, 1.0)
	c.draw_polyline(fim, TINTA, 1.0)
	c.draw_line(topo[0], fim[0], TINTA, 1.0)
	c.draw_line(topo[-1], fim[-1], TINTA, 1.0)
