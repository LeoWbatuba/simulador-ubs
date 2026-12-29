extends PainelExame
# O exame da garganta: a pessoa sentada, de boca aberta. A luz segue a mão, a língua desce com o abaixador, e o "aaah" levanta o céu da boca.
# Quem põe o abaixador fundo demais provoca ânsia: a boca se fecha, e é preciso esperar. Dá também para afastar as bochechas e olhar o nariz.
# De frente, a direita da pessoa fica à esquerda da tela. O jogo não diz o nome do que há. Quem sabe é Garganta.

const GESTOS := {"luz": ["Luz", 42, "Clique e arraste para levar a luz. Olhe o céu da boca, os dois lados e a parede de trás."],
	"abaixador": ["Abaixador", 78, "Segure o botão no meio da língua. Atrás demais dá ânsia; na ponta, ela não desce."],
	"bochecha": ["Bochechas", 78, "Clique de um lado para afastar a bochecha e olhar por dentro. Depois, do outro."]} # nome, largura do botão, e como se faz
const ABRE := [1.0, 0.75, 0.5, 0.28, 0.05] # as colunas da folha do rosto, as mesmas de ferramentas/garganta.py
const FECHA := 132.0
const FUNDO := Vector2(118, 124) # onde ficam as amígdalas e a parede de trás
const NARINA := {"direita": Vector2(78, 120), "esquerda": Vector2(158, 120)}
const DESCE := 42.0 # o que o abaixador baixa a língua
const DURA_O_AAAH := 2.6

var boca := {}
var gesto := "luz"
var no_nariz := false
var foco := Vector2(-99, -99) # onde está a luz
var viu := {} # o que já se olhou bem: "boca", "palato", "fundo", "direita", "esquerda" (bochechas), "narina_direita"...: segundos
var ansias := 0
var fita := 0
var aberta := 4.0 # coluna da boca, com as do meio do caminho
var pressao := 0.0
var lingua := 0.0 # quanto está abaixada agora
var _apertando := false
var _aaah := 0.0
var _ansia := 0.0 # segundos até ela aceitar de novo
var _avisou := ""
var _bochecha := "" # o lado que está afastado
var _folhas := {}
var _desenho: Control

func _ready() -> void:
	boca = Garganta.de(treino.boca if treino else ficha.caso.get("boca", {}))
	comecar("Exame da garganta", false)
	for f: String in ["fundo", "palato", "uvula", "abaulado", "corte", "pontos", "lingua", "lingua_apertada", "lingua_seca", "abaixador", "escuro", "bochecha", "ulceras", "dentes_cima", "dentes_baixo", "amigdalas", "rosto", "nariz_normal"]:
		_folhas[f] = load("res://arte/garganta/%s.png" % f)
	_folhas.nariz_dentro = load("res://arte/garganta/nariz_%s_dentro.png" % boca.nariz)
	_desenho = _tela_por_cima(_desenhar)
	_desenho.size = Vector2(LADO, LADO)
	_desenho.clip_contents = true
	lingua = Garganta.TAMPA[boca.lingua]
	_abrir_pagina("examinar")
	posicionar.emit("sentado")

func paginas() -> Dictionary:
	return {"examinar": _pagina_de_examinar, "descrever": _pagina_de_descrever}

func _pagina_de_examinar() -> void:
	_janela_ao_vivo("Treino: nada daqui gasta o dia nem entra em prontuário. Olhe primeiro só com a luz.")
	_janela_do_rosto()
	var x := 260.0
	if not no_nariz:
		for g: String in GESTOS:
			_b["gesto_" + g] = botao(GESTOS[g][0], Rect2(x, 156, GESTOS[g][1], 24), pegar.bind(g))
			x += GESTOS[g][1] + 4
		_b.aaah = botao("Pedir \"aaah\"", Rect2(x, 156, 98, 24), dizer_aaah)
	_b.nariz = botao("Ver a garganta" if no_nariz else "Ver o nariz", Rect2(260, 184, 110, 24), virar)
	if boca.fita and not treino:
		_b.fita = botao("Fita no pescoço", Rect2(376, 184, 118, 24), medir_o_pescoco)
	_r_aviso = rotulo("", Vector2(260, 214), 352)
	if treino:
		_botoes_do_treino()
		_b.outro.text = "Outra garganta"
		avisar(treino.procure if treino.get("mostra", true) else "Que garganta é esta?")
	else:
		_b.descrever = botao("Descrever o que achei", Rect2(458, 282, 154, 24), _abrir_pagina.bind("descrever"))
		_b.normal = botao("Garganta normal", Rect2(458, 310, 154, 24), dizer_que_esta_normal)
		avisar("Incline a cabeça da pessoa para a luz e olhe o nariz dos dois lados." if no_nariz else GESTOS[gesto][2])

func _pagina_de_descrever() -> void:
	soltar()
	_bochecha = ""
	var y := 38.0
	_fila("Boca", y, Garganta.GERAL.keys().map(func(o: String) -> Array: return [Garganta.GERAL[o][0], "geral_" + o, _marcar.bind(o)]))
	for f: Array in [["Cor", "cor", Garganta.COR], ["Palato", "palato", Garganta.PALATO], ["Amígdalas", "amigdalas", Garganta.AMIGDALAS], ["Placas", "placas", Garganta.PLACAS], ["Abaulado", "abaulado", Garganta.ABAULADO], ["Úvula", "uvula", Garganta.UVULA], ["Bochechas", "bochechas", Garganta.BOCHECHAS], ["Nariz", "nariz", Garganta.NARINAS]]:
		y += 26.0
		_fila(f[0], y, f[2].keys().map(func(o: String) -> Array: return [f[2][o][0], "%s=%s" % [f[1], o], _escolher.bind(f[1], o)]))
	_r_aviso = rotulo("", Vector2(14, 278), 436)
	_b.voltar = botao("Voltar", Rect2(458, 282, 154, 24), _abrir_pagina.bind("examinar"))
	_b.anotar = botao("Anotar", Rect2(458, 310, 154, 24), func() -> void: registrar(descricao))

# ---------- descrever
func _falta_fazer(campo: String) -> String: # não se descreve o que não se viu
	match campo:
		"geral": return "" if viu.get("boca", 0.0) > 0.4 else "Você ainda não olhou a boca com a luz."
		"palato": return "" if viu.get("palato", 0.0) > 0.4 else "Você ainda não passou a luz no céu da boca."
		"cor", "amigdalas", "placas", "abaulado", "uvula": return "" if viu.get("fundo", 0.0) > 0.6 else "Você ainda não viu o fundo. Baixe a língua ou peça \"aaah\", com a luz lá atrás."
		"bochechas": return "" if viu.has("direita") and viu.has("esquerda") else "Você ainda não olhou por dentro das duas bochechas."
		"nariz": return "" if viu.get("narina_direita", 0.0) > 0.3 and viu.get("narina_esquerda", 0.0) > 0.3 else "Você ainda não olhou as duas narinas com a luz."
	return ""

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
	var falta := _falta_fazer("geral")
	if falta:
		avisar(falta)
		return
	var g: Array = descricao.get_or_add("geral", [])
	if o in g:
		g.erase(o)
	else:
		g.append(o)
	_acender()

func _completa(d: Dictionary) -> Dictionary:
	return d if fita == 0 else d.merged({"fita": fita})

func dizer_que_esta_normal() -> void: # só vale para o que foi examinado
	var d := {}
	var n := Garganta.normal()
	for campo: String in n:
		if _falta_fazer(campo) == "":
			d[campo] = n[campo]
	if not d.has("cor") and not (d.has("nariz") and Garganta.exame_de(ficha.caso.exame.keys()) == Garganta.NARIZ):
		avisar(_falta_fazer("cor"))
		return
	registrar(d)

func registrar(d: Dictionary) -> void:
	if not Garganta.pronta(d):
		return
	ficha.descrever(Garganta.exame_de(ficha.caso.exame.keys()), _completa(d))
	fechar()

# ---------- o que você faz
func pegar(g: String) -> void:
	soltar()
	gesto = g
	_bochecha = ""
	if g == "abaixador": # a outra mão segura a luz
		foco = FUNDO
	if ficha.dificuldade != "dificil" or treino:
		avisar(GESTOS[g][2])
	_acender()

func virar() -> void:
	soltar()
	no_nariz = not no_nariz
	gesto = "luz"
	foco = Vector2(-99, -99)
	_bochecha = ""
	_abrir_pagina("examinar")

func dizer_aaah() -> void:
	if _ansia > 0.0:
		avisar("Espere ela respirar.")
		return
	_aaah = DURA_O_AAAH
	avisar("\"Aaaah.\"" if boca.abre < 2 else "\"Aah.\" A voz sai abafada, como quem fala com a boca cheia.")

func medir_o_pescoco() -> void:
	fita = boca.fita
	avisar("A fita, na altura da cartilagem, dá %d cm." % fita)

func topo_da_lingua() -> float: # em repouso ou empurrada
	return 120.0 + lingua + _desce_com_a_boca()

func _na_ponta() -> float: # daqui para a frente a língua não desce
	return 196.0 - 60.0 * (1.0 - ABRE[boca.abre])

func _atras() -> float: # e daqui para trás dá ânsia
	return minf(136.0 + Garganta.TAMPA[boca.lingua] + (1.0 - ABRE[boca.abre]) * 24.0, _na_ponta() - 24.0)

func _desce_com_a_boca() -> float: # com a boca pouco aberta, o que está dentro parece mais baixo
	return (1.0 - _abertura()) * 24.0

func _abertura() -> float:
	var i := clampi(int(aberta), 0, 3)
	return lerpf(ABRE[i], ABRE[i + 1], aberta - i)

func por(onde: Vector2) -> void:
	if _pagina != "examinar" or not Rect2(0, 0, LADO, LADO).has_point(onde):
		return
	ponto = onde
	if no_nariz or gesto == "luz":
		foco = onde
		return
	if _bochecha:
		_bochecha = ""
		return
	if _ansia > 0.0:
		return
	match gesto:
		"bochecha":
			if boca.abre >= 3:
				avisar("O abaixador não passa. Não force.")
				return
			_bochecha = "direita" if onde.x < LADO / 2.0 else "esquerda"
			viu[_bochecha] = true
			avisar("Bochecha %s. Clique de novo para soltar." % _bochecha)
		"abaixador":
			if boca.abre >= 3:
				avisar("O abaixador não passa entre os dentes. Não force.")
			elif onde.y < _atras():
				_dar_ansia()
			elif onde.y > _na_ponta():
				avisar("Na ponta, a língua não desce. Mais para o meio.")
			else:
				_apertando = true

func _dar_ansia() -> void:
	ansias += 1
	_ansia = 1.5
	_aaah = 0.0
	soltar()
	cara = "incomodo"
	_cara_dura = 1.5
	avisar("Ânsia. O abaixador encostou lá atrás. Espere, e fique no meio da língua.")

func arrastar(onde: Vector2) -> void:
	if no_nariz or gesto == "luz":
		por(onde)
	elif gesto == "abaixador" and _apertando:
		ponto = Vector2(onde.x, maxf(onde.y, ponto.y - 60.0))
		if onde.y < _atras() - 6.0:
			_dar_ansia()

func soltar() -> void:
	_apertando = false

func teclas() -> Array:
	if no_nariz:
		return NARINA.values()
	match gesto:
		"abaixador": return [Vector2(118, 166 + _desce_com_a_boca() * 0.4)]
		"bochecha": return [Vector2(70, 150), Vector2(166, 150)]
	return [FUNDO, Vector2(118, 76), Vector2(80, 128), Vector2(156, 128)]

# ---------- o tempo passa
func _process(delta: float) -> void:
	_ansia = maxf(_ansia - delta, 0.0)
	_aaah = maxf(_aaah - delta, 0.0)
	aberta = move_toward(aberta, 4.0 if _ansia > 0.5 else float(boca.abre), delta * (14.0 if _ansia > 0.0 else 5.0))
	pressao = move_toward(pressao, 1.0 if _apertando else 0.0, delta * 3.0)
	var repouso: float = Garganta.TAMPA[boca.lingua] + (14.0 if _aaah > 0.0 else 0.0)
	lingua = move_toward(lingua, lerpf(repouso, maxf(DESCE - 4.0 * (boca.lingua - 2), repouso), pressao), delta * 160.0)
	if _pagina == "examinar":
		_olhar(delta)
	_mexer_o_rosto(delta)
	_desenho.queue_redraw()

func _olhar(delta: float) -> void: # o que a luz alcança agora
	if foco.x < 0.0:
		return
	if no_nariz:
		for l: String in NARINA:
			if foco.distance_to(NARINA[l]) < 40.0:
				_somar("narina_" + l, delta)
		return
	if _ansia > 0.0 or _bochecha:
		return
	_somar("boca", delta)
	if foco.distance_to(Vector2(118, 76)) < 46.0:
		_somar("palato", delta)
	if foco.distance_to(FUNDO + Vector2(0, _desce_com_a_boca())) < 48.0 and (lingua > 22.0 or boca.abre >= 3):
		_somar("fundo", delta)

func _somar(o_que: String, delta: float) -> void:
	viu[o_que] = viu.get(o_que, 0.0) + delta
	if o_que == "fundo" and _avisou == "" and viu[o_que] > 0.6 and ficha.dificuldade == "simples":
		_avisou = o_que
		avisar("Agora dá para ver: a parede de trás, as amígdalas atrás dos arcos e a úvula.")

# ---------- desenho
func _ligados() -> Array:
	var l := ["gesto_" + gesto]
	for o: String in descricao.get("geral", []):
		l.append("geral_" + o)
	return l

func _acender() -> void:
	super()
	if _b.has("anotar"):
		_b.anotar.disabled = not Garganta.pronta(descricao)
		avisar(Garganta.em_texto(_completa(descricao)) if Garganta.pronta(descricao) else "Marque o que você viu. O que ficar em branco não entra no prontuário.")

func _desenhar() -> void:
	var pele := cor_da_pele()
	if no_nariz:
		_desenho.draw_texture(_folhas.nariz_normal, Vector2.ZERO, pele)
		_desenho.draw_texture(_folhas.nariz_dentro, Vector2.ZERO)
		_escurecer()
		_lados()
		return
	if _bochecha:
		var vira := -1.0 if _bochecha == "esquerda" else 1.0
		_desenho.draw_texture_rect(_folhas.bochecha, Rect2(0, 0, LADO * vira, LADO), false)
		if boca.ulceras > 0 and _bochecha == "direita": # as duas do mesmo lado
			if boca.ulceras > 1:
				_desenho.draw_texture(_folhas.ulceras, Vector2.ZERO)
			else:
				_desenho.draw_texture_rect_region(_folhas.ulceras, Rect2(0, 0, 150, LADO), Rect2(0, 0, 150, LADO), Color(1, 1, 1, 0.8))
		return
	_desenhar_o_fundo()
	_escurecer()
	var f := _abertura()
	_desenho.draw_texture(_folhas.dentes_cima, Vector2(0, roundf((FECHA - 50.0) * (1.0 - pow(f, 0.7)))))
	_desenho.draw_texture(_folhas.dentes_baixo, Vector2(0, -roundf(76.0 * (1.0 - f))))
	_desenho.draw_texture_rect_region(_folhas.rosto, Rect2(0, 0, LADO, LADO), Rect2(LADO * roundi(aberta), 0, LADO, LADO), pele)
	if _apertando or pressao > 0.05: # a madeira entra por cima do lábio, com a ponta no meio da língua
		_desenho.draw_texture(_folhas.abaixador, Vector2(clampf(ponto.x - 118.0, -26.0, 26.0), minf(maxf(ponto.y, topo_da_lingua() + 8.0), _na_ponta() - 14.0) - 140.0).round())
	_lados()

func _lados() -> void:
	var fonte := get_theme_default_font()
	for l: Array in [["D", 4.0], ["E", 224.0]]:
		_desenho.draw_string_outline(fonte, Vector2(l[1], 16), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, TINTA)
		_desenho.draw_string(fonte, Vector2(l[1], 16), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPEL)

func _desenhar_o_fundo() -> void:
	var tom: Color = [Color.WHITE, Color(1.0, 0.88, 0.88), Color(1.0, 0.72, 0.74)][boca.cor]
	var dy := Vector2(0, roundf(_desce_com_a_boca()))
	var sobe := Vector2(0, -9.0 * smoothstep(0.0, 0.3, minf(_aaah, DURA_O_AAAH - _aaah)))
	_desenho.draw_rect(Rect2(0, 0, LADO, LADO), Color("1c0c1c"))
	_desenho.draw_texture(_folhas.fundo, Vector2.ZERO, tom)
	for i in 2: # as amígdalas ficam atrás dos arcos
		if boca.abaulado == Garganta.LADOS[i]: # a deste lado vem para a frente, por cima do inchaço
			continue
		_desenhar_a_amigdala(i, dy, tom)
	_desenho.draw_texture(_folhas.palato, dy + (sobe * 0.7).round(), Color.WHITE.lerp(tom, 0.6))
	if boca.pontos:
		_desenho.draw_texture(_folhas.pontos, dy + (sobe * 0.7).round())
	if boca.abaulado:
		_desenho.draw_texture_rect(_folhas.abaulado, Rect2(dy, Vector2(LADO if boca.abaulado == "direita" else -LADO, LADO)), false)
		var lado := Garganta.LADOS.find(boca.abaulado)
		_desenhar_a_amigdala(lado, dy + Vector2(14 if lado == 0 else -14, 6), tom)
	if boca.corte:
		_desenho.draw_texture_rect(_folhas.corte, Rect2(dy, Vector2(LADO if boca.corte == "direita" else -LADO, LADO)), false)
	_desenho.draw_texture(_folhas.uvula, dy + sobe.round() + Vector2(boca.uvula, 0), tom)
	var l := Vector2(0, roundf(lingua)) + dy
	_desenho.draw_texture(_folhas.lingua_apertada if pressao > 0.3 else _folhas.lingua, l)
	if boca.seca:
		_desenho.draw_texture(_folhas.lingua_seca, l)

func _desenhar_a_amigdala(i: int, onde: Vector2, tom: Color) -> void:
	var de := Rect2(LADO * (boca.amigdalas[i] - 1), 0, LADO, LADO)
	var ate := Rect2(onde, Vector2(LADO if i == 0 else -LADO, LADO))
	_desenho.draw_texture_rect_region(_folhas.amigdalas, ate, de, tom)
	if boca.placas[i]:
		de.position.y = LADO
		_desenho.draw_texture_rect_region(_folhas.amigdalas, ate, de)

func _escurecer() -> void: # fora do alcance da luz, quase não se vê
	if foco.x < 0.0:
		_desenho.draw_rect(Rect2(0, 0, LADO, LADO), Color(Color("1c0c1c"), 0.72 if not no_nariz else 0.35))
		return
	_desenho.draw_texture(_folhas.escuro, (foco - Vector2(236, 236)).round())
	if no_nariz or gesto == "luz":
		_desenho.draw_arc(foco, 46.0, 0.0, TAU, 40, Color(1.0, 0.95, 0.7, 0.16), 2.0)
