extends PainelExame
# Ausculta do coração: você põe o estetoscópio onde quiser, escolhe a peça, pede posições e manobras, e descreve o que ouviu.
# O jogo não diz o nome do que se ouve. O som é montado na hora por Coracao, e o traço mostra o mesmo som para jogar também sem áudio.

const PONTOS := {"aortico": Vector2(102, 86), "pulmonar": Vector2(134, 86), "aortico_acessorio": Vector2(134, 105), "tricuspide": Vector2(133, 124), "mitral": Vector2(166, 142), "pescoco": Vector2(133, 27), "axila": Vector2(194, 128)}
const OUTRA_CAROTIDA := Vector2(103, 27)
const ONDE := {"aortico": "Foco aórtico: segundo espaço, à direita do esterno.", "pulmonar": "Foco pulmonar: segundo espaço, à esquerda do esterno.", "aortico_acessorio": "Foco aórtico acessório: terceiro espaço, à esquerda.",
	"tricuspide": "Foco tricúspide: quarto espaço, à esquerda do esterno.", "mitral": "Foco mitral: quinto espaço, na linha do meio da clavícula.", "pescoco": "Carótida, no pescoço.", "axila": "Axila esquerda."}
const RAIO := 16.0 # até onde se ouve bem em volta de um foco
const PECAS := {"diafragma": "Diafragma", "campanula": "Campânula", "apertada": "Campânula apertada"}
const POSICOES := {"deitado": ["Deitar", 58], "lado_esquerdo": ["Lado esquerdo", 100], "sentado": ["Sentar", 58], "inclinado_a_frente": ["À frente", 68], "em_pe": ["Em pé", 52]}
const MANOBRAS := {"puxar_o_ar": ["Puxar o ar e prender", 144], "soltar_o_ar": ["Soltar o ar e prender", 150], "valsalva": ["Força, prendendo o ar", 150], "agachar": ["Agachar", 70], "apertar_as_maos": ["Apertar as mãos", 110]}
const EM_CURSO := {"puxar_o_ar": "Peito cheio, sem soltar.", "soltar_o_ar": "Sem ar no peito.", "valsalva": "Fazendo força, com o ar preso.", "agachar": "Agachou.", "apertar_as_maos": "Apertando as mãos com força."}
const CONTA := 6.0 # segundos ouvindo até saber a frequência

var maca: Maca
var coracao: Coracao
var ouviu := {} # foco: segundos com o estetoscópio nele
var usou := {"pecas": {}, "posicoes": {}, "manobras": {}, "pulso": false}
var palpando := "" # pescoco ou punho
var contou := {"torax": 0.0, "punho": 0.0}
var _pano: Image
var _pele: TextureRect
var _avental: TextureRect
var _costelas: TextureRect
var _peca: Control
var _pecas := {} # peça: desenho
var _dedos: TextureRect

func _ready() -> void:
	descricao = Descricao.vazia()
	coracao = Coracao.new(treino.coracao if treino else ficha.coracao(), treino.fc if treino else float(ficha.caso.pressao.frequencia), hash(ficha.caso.id))
	motor = coracao
	if na_cadeira != "" or ficha.caso.has("nao_deita"):
		coracao.posicao = "sentado"
	comecar("Ausculta do coração")
	_montar_torax()
	_abrir_pagina("ouvir")
	ligar_som()

func _montar_torax() -> void:
	var qual := tipo_de_corpo(ficha.caso)
	_pele = _camada("%s_pele" % qual)
	_pele.modulate = cor_da_pele()
	_costelas = _camada("%s_costelas" % qual)
	_costelas.visible = ficha.dificuldade == "simples"
	_avental = _camada("%s_avental" % qual)
	_pano = _avental.texture.get_image()
	if _pano.is_compressed():
		_pano.decompress()
	for p: String in PECAS:
		_pecas[p] = load("res://arte/torax/%s.png" % p)
	_peca = _tela_por_cima(_desenhar_peca)
	_dedos = _camada("dedos")
	_dedos.position = PONTOS.pescoco + Vector2(-6, -18)
	_dedos.hide()
	_b.costelas = botao("Costelas", Rect2(LUGAR_DO_CORPO.x + LADO - 64, LUGAR_DO_CORPO.y + LADO - 22, 64, 22), func() -> void:
		_costelas.visible = not _costelas.visible
		_acender())
	_fixos = ["costelas"]

# ---------- a metade direita: ouvir ou descrever
func paginas() -> Dictionary:
	return {"ouvir": _pagina_de_ouvir, "descrever": _pagina_de_descrever, "sopro": _pagina_do_sopro}

func _pagina_de_ouvir() -> void:
	_janela_ao_vivo("Treino: nada daqui gasta o dia nem entra em prontuário. Use fone, e mude a posição e a peça.")
	var y := 34.0
	for p: String in PECAS:
		_b["peca_" + p] = botao(PECAS[p], Rect2(470, y, 142, 24), pegar.bind(p))
		y += 26
	rotulo("Dedo no pulso:", Vector2(470, 110))
	_b.palpar_pescoco = botao("Pescoço", Rect2(470, 127, 70, 24), palpar.bind("pescoco"))
	_b.palpar_punho = botao("Punho", Rect2(542, 127, 70, 24), palpar.bind("punho"))
	var x := 260.0
	for p: String in POSICOES:
		_b["posicao_" + p] = botao(POSICOES[p][0], Rect2(x, 158, POSICOES[p][1], 24), ficar.bind(p))
		x += POSICOES[p][1] + 4
	x = 260.0
	y = 188
	for m: String in MANOBRAS:
		if x + MANOBRAS[m][1] > 613:
			x = 260.0
			y += 26
		_b["manobra_" + m] = botao(MANOBRAS[m][0], Rect2(x, y, MANOBRAS[m][1], 24), pedir.bind(m))
		x += MANOBRAS[m][1] + 4
	_r_aviso = rotulo("", Vector2(260, 240), 352)
	if treino:
		_botoes_do_treino()
	else:
		_b.descrever = botao("Descrever o que ouvi", Rect2(458, 282, 154, 24), _abrir_pagina.bind("descrever"))
		_b.normal = botao("Coração normal", Rect2(458, 310, 154, 24), registrar.bind(Descricao.normal()))
	if na_cadeira != "":
		avisar("%s: \"%s\" Hoje o exame é na cadeira." % [ficha.caso.nome, na_cadeira])
	elif treino:
		avisar(treino.procure if treino.get("mostra", true) else "Que coração é este?")
	else:
		avisar("Clique no peito para pôr o estetoscópio, ou use as teclas de 1 a 7. Dá para arrastar.")

func _pagina_de_descrever() -> void:
	rotulo("Ritmo", Vector2(260, 34))
	var x := 260.0
	for r: String in Descricao.RITMOS:
		var largo: float = {"regular": 66.0, "irregular": 146.0, "adiantados": 132.0}[r]
		_escolha("ritmo", r, Descricao.RITMOS[r], Rect2(x, 51, largo, 24))
		x += largo + 4
	rotulo("Além das duas bulhas (pode marcar mais de um)", Vector2(260, 80))
	var i := 0
	for e: String in Descricao.EXTRAS:
		_b["extra_" + e] = botao(Descricao.EXTRAS[e][0], Rect2(260 + (i % 3) * 118, 97 + (i / 3) * 26, 116, 24), _marcar_extra.bind(e))
		i += 1
	rotulo("Sopro", Vector2(260, 204))
	x = 260
	for s: String in Descricao.SOPROS:
		_escolha("sopro", s, Descricao.SOPROS[s], Rect2(x, 221, 85, 24))
		x += 89
	_rodape_da_descricao(_abrir_pagina.bind("ouvir"))

func _pagina_do_sopro() -> void:
	rotulo("Onde o sopro é mais forte", Vector2(260, 34))
	var i := 0
	for l: String in Descricao.LUGARES:
		_escolha("onde", l, Descricao.LUGARES[l][0], Rect2(260 + (i % 3) * 118, 51 + (i / 3) * 26, 116, 24))
		i += 1
	var y := 110.0
	for c: String in Descricao.CAMPOS:
		rotulo(Descricao.CAMPOS[c][0], Vector2(260, y + 3))
		var opcoes: Dictionary = Descricao.CAMPOS[c][1]
		var largo := (292.0 - 3.0 * (opcoes.size() - 1)) / opcoes.size()
		var x := 320.0
		for o: String in opcoes:
			_escolha(c, o, opcoes[o][0], Rect2(x, y, largo, 24))
			x += largo + 3
		y += 27
	_rodape_da_descricao(_abrir_pagina.bind("descrever"))

func _rodape_da_descricao(volta: Callable) -> void:
	_r_aviso = rotulo("", Vector2(260, 248), 352)
	_b.voltar = botao("Voltar", Rect2(458, 282, 154, 24), volta)
	_b.anotar = botao("Anotar", Rect2(458, 310, 154, 24), _seguir)

func _escolher(campo: String, valor: String) -> void:
	if descricao.get(campo, "") == valor and campo in Descricao.CAMPOS: # clicar de novo desmarca o que não é obrigatório
		descricao.erase(campo)
	else:
		descricao[campo] = valor
	if campo == "sopro" and valor == "nao":
		for c: String in ["onde"] + Descricao.CAMPOS.keys():
			descricao.erase(c)
	_acender()

func _marcar_extra(e: String) -> void:
	if e in descricao.extras:
		descricao.extras.erase(e)
	else:
		descricao.extras.append(e)
	_acender()

func _seguir() -> void:
	if _pagina == "descrever" and descricao.sopro not in ["", "nao"]:
		_abrir_pagina("sopro")
	else:
		registrar(descricao)

func registrar(d: Dictionary) -> void:
	if not Descricao.pronta(d):
		return
	var focos := ouviu.keys().filter(func(f: String) -> bool: return ouviu[f] >= 1.5)
	if focos.is_empty():
		avisar("Você ainda não ouviu este coração.")
		return
	var como := {"ouviu": focos, "pecas": usou.pecas.keys(), "posicoes": usou.posicoes.keys(), "manobras": usou.manobras.keys(), "pulso": usou.pulso}
	ficha.descrever("Ausculta cardíaca", d.merged(como, true).duplicate(true))
	fechar()

# ---------- o que você faz
func por(onde: Vector2) -> void: # o estetoscópio, em pontos do desenho do tórax
	ponto = onde
	coracao.pesos = pesos_em(onde)
	if coracao.pesos and _pagina == "ouvir" and not treino:
		var f := foco_perto()
		if ficha.dificuldade == "simples" and f != "":
			avisar(ONDE[f])
		elif ficha.dificuldade == "media" and f != "":
			var onde_fica: String = ONDE[f].get_slice(": ", 1)
			avisar(onde_fica[0].to_upper() + onde_fica.substr(1))
	_peca.queue_redraw()

static func pesos_em(onde: Vector2) -> Dictionary:
	var p := {}
	var soma := 0.0
	for f: String in PONTOS:
		var d := onde.distance_to(PONTOS[f])
		if f == "pescoco":
			d = minf(d, onde.distance_to(OUTRA_CAROTIDA))
		var w := exp(-pow(d / RAIO, 2.0))
		if w > 0.02:
			p[f] = w
			soma += w
	for f: String in p:
		p[f] /= maxf(soma, 1.0)
	return p

func foco_perto() -> String: # o foco em que o estetoscópio está, se estiver em algum
	for f: String in coracao.pesos:
		if ponto.distance_to(PONTOS[f]) < 9.0 or (f == "pescoco" and ponto.distance_to(OUTRA_CAROTIDA) < 9.0):
			return f
	return ""

func pegar(p: String) -> void:
	coracao.peca = p
	if ficha.dificuldade != "dificil":
		avisar({"diafragma": "O diafragma, bem firme, pega os sons agudos.", "campanula": "A campânula, só encostada, pega os sons graves.", "apertada": "Apertada, a campânula estica a pele e o som grave some."}[p])
	_acender()
	_peca.queue_redraw()

func palpar(onde: String) -> void:
	palpando = "" if palpando == onde else onde
	contou.punho = 0.0
	usou.pulso = usou.pulso or palpando != ""
	_dedos.visible = palpando == "pescoco"
	if palpando != "" and ficha.dificuldade != "dificil":
		avisar("O dedo sente a batida do pescoço quase junto com a primeira bulha." if onde == "pescoco" else "No punho a batida chega um pouco depois. Compare quantas chegam.")
	_acender()

func ficar(qual: String) -> void:
	if qual in ["deitado", "lado_esquerdo"] and ficha.caso.has("nao_deita"):
		avisar("%s: \"%s\"" % [ficha.caso.nome, ficha.caso.nao_deita])
		return
	if na_cadeira != "" and qual not in ["sentado", "inclinado_a_frente"]:
		avisar("%s: \"%s\"" % [ficha.caso.nome, na_cadeira])
		return
	if coracao.manobra == "agachar":
		pedir("agachar")
	coracao.posicao = qual
	posicionar.emit(qual)
	_acender()

func pedir(qual: String) -> void: # de novo, para
	if coracao.manobra == qual:
		qual = ""
	var recusa: String = ficha.caso.get("coracao", {}).get("recusa", {}).get(qual, na_cadeira if qual == "agachar" else "")
	if recusa != "":
		avisar("%s: \"%s\"" % [ficha.caso.nome, recusa])
		return
	if qual == "agachar" and coracao.posicao != "em_pe":
		ficar("em_pe")
	coracao.fazer(qual)
	esforcar.emit(qual)
	if qual != "":
		usou.manobras[qual] = true
		avisar(EM_CURSO[qual])
	_acender()

func teclas() -> Array:
	return PONTOS.values()

func fechar() -> void:
	coracao.fazer("")
	esforcar.emit("")
	super()

# ---------- o tempo passa
func _process(delta: float) -> void:
	var antes := coracao.manobra
	_tocar(delta)
	if antes != "" and coracao.manobra == "":
		esforcar.emit("")
		avisar("Soltou. Respire um pouco antes de pedir de novo." if antes != "agachar" else "Levantou.")
		_acender()
	var perto := foco_perto()
	if perto != "":
		ouviu[perto] = float(ouviu.get(perto, 0.0)) + delta
		contou.torax += delta
		usou.pecas[coracao.peca] = true
		usou.posicoes[coracao.posicao] = true
	if palpando == "punho":
		contou.punho += delta
	_corpo.position.y = 2.0 - roundf(coracao.respiracao()) # o peito sobe quando o ar entra
	_tela_do_traco.queue_redraw()
	if palpando != "":
		_dedos.position.x = PONTOS.pescoco.x - 6.0 + 2.0 * _pulsa()

func _pulsa() -> float:
	return coracao.pulso(_ouvindo_agora(), palpando == "punho") if palpando != "" else 0.0

# ---------- desenho
func _ligados() -> Array:
	var ligados := ["peca_" + coracao.peca, "posicao_" + coracao.posicao, "manobra_" + coracao.manobra, "palpar_" + palpando]
	for e: String in descricao.extras:
		ligados.append("extra_" + e)
	if _costelas.visible:
		ligados.append("costelas")
	return ligados

func _acender() -> void:
	super()
	if _b.has("anotar"):
		_b.anotar.text = "Descrever o sopro" if _pagina == "descrever" and descricao.sopro not in ["", "nao"] else "Anotar"
		_b.anotar.disabled = descricao.ritmo == "" or descricao.sopro == "" or (_pagina == "sopro" and not descricao.has("onde"))

func _desenhar_peca() -> void:
	if not Rect2(0, 0, LADO, LADO).has_point(ponto):
		return
	var em_pano := _pano.get_pixelv(Vector2i(ponto)).a > 0.5
	desenhar_tubo(_peca, ponto)
	if em_pano: # por baixo do avental, só se vê o volume
		var r := 14.0 if coracao.peca == "diafragma" else 10.0
		_peca.draw_circle(ponto + Vector2(1, 2), r + 1.0, Color("4d8a86"))
		_peca.draw_circle(ponto, r, Color("a9d6cf"))
		_peca.draw_arc(ponto, r - 3.0, PI, PI * 1.6, 12, Color("e2f6f2"), 2.0)
	else:
		_peca.draw_texture(_pecas[coracao.peca], (ponto - Vector2(15, 15)).round())

func _por_cima_do_traco(c: Control) -> void: # o pulso e a contagem
	var f := get_theme_default_font()
	var largura := c.size.x
	if not so_de_ouvido():
		if palpando != "": # onde o dedo sentiu cada batida
			var agora := _ouvindo_agora()
			for b: Array in coracao.batidas:
				if palpando == "punho" and not b[3]:
					continue
				var px: float = largura - 8 - float(agora - b[0] - Coracao.T * (0.14 if palpando == "punho" else 0.05)) / PASSO
				if px > 6 and px < largura - 8:
					c.draw_colored_polygon(PackedVector2Array([Vector2(px - 4, 49), Vector2(px + 4, 49), Vector2(px, 42)]), Color("ff6b6b"))
	if palpando != "":
		c.draw_circle(Vector2(14, 14), 4.0 + 6.0 * _pulsa(), Color("ff6b6b"))
	var texto := ""
	if contou.torax >= CONTA:
		texto = "FC %d" % coracao.fc
	if palpando == "punho" and contou.punho >= CONTA:
		texto += "%sPulso %d" % ["   " if texto else "", coracao.dados.get("pulso_no_punho", coracao.fc)]
	if texto:
		var largo := f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		c.draw_rect(Rect2(largura - largo - 14, 3, largo + 10, 15), Color("1f3a4d"))
		c.draw_string(f, Vector2(largura - largo - 9, 15), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPEL)
