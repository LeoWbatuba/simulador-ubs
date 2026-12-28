extends Painel
# Ausculta do coração: você põe o estetoscópio onde quiser, escolhe a peça, pede posições e manobras, e descreve o que ouviu.
# O jogo não diz o nome do que se ouve. O som é montado na hora por Coracao, e o traço mostra o mesmo som para jogar também sem áudio.

signal posicionar(qual: String) # quem está na maca muda de posição
signal esforcar(qual: String)

const LADO := 236.0
const TORAX := Vector2(14, 36)
const PONTOS := {"aortico": Vector2(102, 86), "pulmonar": Vector2(134, 86), "aortico_acessorio": Vector2(134, 105), "tricuspide": Vector2(133, 124), "mitral": Vector2(166, 142), "pescoco": Vector2(133, 27), "axila": Vector2(194, 128)}
const OUTRA_CAROTIDA := Vector2(103, 27)
const ONDE := {"aortico": "Foco aórtico: segundo espaço, à direita do esterno.", "pulmonar": "Foco pulmonar: segundo espaço, à esquerda do esterno.", "aortico_acessorio": "Foco aórtico acessório: terceiro espaço, à esquerda.",
	"tricuspide": "Foco tricúspide: quarto espaço, à esquerda do esterno.", "mitral": "Foco mitral: quinto espaço, na linha do meio da clavícula.", "pescoco": "Carótida, no pescoço.", "axila": "Axila esquerda."}
const RAIO := 16.0 # até onde se ouve bem em volta de um foco
const PECAS := {"diafragma": "Diafragma", "campanula": "Campânula", "apertada": "Campânula apertada"}
const POSICOES := {"deitado": ["Deitar", 58], "lado_esquerdo": ["Lado esquerdo", 100], "sentado": ["Sentar", 58], "inclinado_a_frente": ["À frente", 68], "em_pe": ["Em pé", 52]}
const MANOBRAS := {"puxar_o_ar": ["Puxar o ar e prender", 144], "soltar_o_ar": ["Soltar o ar e prender", 150], "valsalva": ["Força, prendendo o ar", 150], "agachar": ["Agachar", 70], "apertar_as_maos": ["Apertar as mãos", 110]}
const EM_CURSO := {"puxar_o_ar": "Peito cheio, sem soltar.", "soltar_o_ar": "Sem ar no peito.", "valsalva": "Fazendo força, com o ar preso.", "agachar": "Agachou.", "apertar_as_maos": "Apertando as mãos com força."}
const ADIANTE := 0.13 # segundos de som sempre prontos
const CONTA := 6.0 # segundos ouvindo até saber a frequência
const PASSO := 110 # amostras em cada ponto do traço

var treino: Dictionary = {} # fora de consulta: {nome, coracao, fc, procure, porque}
var na_cadeira := "" # por que hoje não dá para ir à maca
var vista: Texture2D # o consultório, visto de onde você está
var maca: Maca
var coracao: Coracao
var ponto := Vector2(-99, -99)
var descricao := Descricao.vazia()
var ouviu := {} # foco: segundos com o estetoscópio nele
var usou := {"pecas": {}, "posicoes": {}, "manobras": {}, "pulso": false}
var palpando := "" # pescoco ou punho
var contou := {"torax": 0.0, "punho": 0.0}
var mudo := DisplayServer.get_name() == "headless"
var _som: AudioStreamPlayer
var _saida: AudioStreamGeneratorPlayback
var _total := 0
var _traco := PackedFloat32Array() # um ponto a cada PASSO amostras
var _pico := 0.0
var _no_pico := 0
var _pano: Image
var _moldura: Panel
var _corpo: Control
var _pele: TextureRect
var _avental: TextureRect
var _costelas: TextureRect
var _peca: Control
var _pecas := {} # peça: desenho
var _dedos: TextureRect
var _b := {}
var _direita: Control
var _r_aviso: Label
var _tela_do_traco: Control
var _pagina := ""

func _ready() -> void:
	gasta_tempo = treino.is_empty()
	var cor := Color(ficha.caso.get("aparencia", {}).get("pele", "c08a62"))
	coracao = Coracao.new(treino.coracao if treino else ficha.coracao(), treino.fc if treino else float(ficha.caso.pressao.frequencia), hash(ficha.caso.id))
	if na_cadeira != "":
		coracao.posicao = "sentado"
	montar("Ausculta do coração", Rect2(8, 8, 624, 344))
	_montar_torax(cor)
	_tela_do_traco = Control.new()
	_tela_do_traco.position = Vector2(12, 282)
	_tela_do_traco.size = Vector2(436, 52)
	_tela_do_traco.draw.connect(_desenhar_traco)
	add_child(_tela_do_traco)
	_direita = Control.new()
	add_child(_direita)
	_abrir_pagina("ouvir")
	_som = AudioStreamPlayer.new()
	var g := AudioStreamGenerator.new()
	g.mix_rate = Coracao.T
	g.buffer_length = 0.3
	_som.stream = g
	add_child(_som)
	if not mudo:
		_som.play()
		_saida = _som.get_stream_playback()
		_total = _saida.get_frames_available()

func _montar_torax(cor: Color) -> void:
	_moldura = Panel.new()
	_moldura.position = TORAX - Vector2(2, 2)
	_moldura.size = Vector2(LADO + 4, LADO + 4)
	_moldura.clip_contents = true
	_moldura.add_theme_stylebox_override("panel", caixa(Color("8fcbbd"), 2))
	_moldura.gui_input.connect(_no_torax)
	add_child(_moldura)
	_corpo = Control.new()
	_corpo.position = Vector2(2, 2)
	_corpo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_moldura.add_child(_corpo)
	var qual := tipo_de_corpo(ficha.caso)
	_pele = _camada("%s_pele" % qual)
	_pele.modulate = cor
	_costelas = _camada("%s_costelas" % qual)
	_costelas.visible = ficha.dificuldade == "simples"
	_avental = _camada("%s_avental" % qual)
	_pano = _avental.texture.get_image()
	if _pano.is_compressed():
		_pano.decompress()
	for p: String in PECAS:
		_pecas[p] = load("res://arte/torax/%s.png" % p)
	_peca = Control.new()
	_peca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_peca.draw.connect(_desenhar_peca)
	_corpo.add_child(_peca)
	_dedos = _camada("dedos")
	_dedos.position = PONTOS.pescoco + Vector2(-6, -18)
	_dedos.hide()
	_b.costelas = botao("Costelas", Rect2(TORAX.x + LADO - 64, TORAX.y + LADO - 22, 64, 22), func() -> void:
		_costelas.visible = not _costelas.visible
		_acender())
	justo(_b.costelas)

func _camada(nome: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://arte/torax/%s.png" % nome)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_corpo.add_child(t)
	return t

static func tipo_de_corpo(caso: Dictionary) -> String:
	if caso.get("altura", 1.0) < 0.95:
		return "crianca"
	return "homem" if caso.get("genero", "") == "masculino" else "gestante" if caso.get("gestante", false) else "mulher"

# ---------- a metade direita: ouvir ou descrever
func _abrir_pagina(qual: String) -> void:
	_pagina = qual
	for n in _direita.get_children():
		n.queue_free()
	for k: String in _b.keys():
		if k != "costelas":
			_b.erase(k)
	corpo = _direita
	match qual:
		"ouvir": _pagina_de_ouvir()
		"descrever": _pagina_de_descrever()
		"sopro": _pagina_do_sopro()
	corpo = null
	_acender()

func _pagina_de_ouvir() -> void:
	var janela := Panel.new() # a pessoa na maca, ao vivo
	janela.position = Vector2(260, 34)
	janela.size = Vector2(204, 116)
	janela.clip_contents = true
	janela.add_theme_stylebox_override("panel", caixa(Color("3d3a55"), 2))
	_direita.add_child(janela)
	if vista:
		var t := TextureRect.new()
		t.texture = vista
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		t.position = Vector2(2, 2)
		t.size = Vector2(200, 112)
		janela.add_child(t)
	elif treino:
		var l := rotulo("Treino: nada daqui gasta o dia nem entra em prontuário. Use fone, e mude a posição e a peça.", Vector2(10, 8), 184)
		l.reparent(janela, false)
		l.add_theme_color_override("font_color", PAPEL)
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
	for k: String in _b:
		justo(_b[k])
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
	for k: String in _b:
		justo(_b[k])

func _escolha(campo: String, valor: String, texto: String, area: Rect2) -> void:
	_b["%s=%s" % [campo, valor]] = botao(texto, area, _escolher.bind(campo, valor))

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
	ficha.auscultar(d.merged(como, true).duplicate(true))
	fechar()

# ---------- treino
func _botoes_do_treino() -> void:
	_b.outro = botao("Outro som", Rect2(458, 282, 154, 24), func() -> void: treino.pediu_outro.call())
	_b.resposta = botao("Mostrar a resposta" if not treino.get("mostra", true) else "O que é", Rect2(458, 310, 154, 24), func() -> void: avisar("%s. %s" % [treino.nome, treino.porque]))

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

func avisar(texto: String) -> void:
	if is_instance_valid(_r_aviso):
		_r_aviso.text = texto

func _no_torax(ev: InputEvent) -> void:
	var clicou: bool = ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed
	if clicou or (ev is InputEventMouseMotion and ev.button_mask & MOUSE_BUTTON_MASK_LEFT):
		por(ev.position - Vector2(2, 2))
		_moldura.accept_event()

func _unhandled_key_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode >= KEY_1 and ev.physical_keycode <= KEY_7:
		por(PONTOS[PONTOS.keys()[ev.physical_keycode - KEY_1]])
		get_viewport().set_input_as_handled()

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

func _tocar(delta: float) -> void:
	var n := int(delta * Coracao.T)
	if _saida:
		var livres := _saida.get_frames_available()
		n = clampi(int(ADIANTE * Coracao.T) - (_total - livres), 0, livres)
	n = mini(n, Coracao.T / 4)
	if n <= 0:
		return
	var x := coracao.amostras(n)
	if _saida:
		var par := PackedVector2Array()
		par.resize(n)
		for i in n:
			par[i] = Vector2.ONE * clampf(x[i], -1.0, 1.0)
		_saida.push_buffer(par)
	for i in n:
		_pico = maxf(_pico, absf(x[i]))
		_no_pico += 1
		if _no_pico == PASSO:
			_traco.append(_pico)
			_pico = 0.0
			_no_pico = 0
	if _traco.size() > 700:
		_traco = _traco.slice(_traco.size() - 640)

func _ouvindo_agora() -> int: # a amostra que está saindo do alto-falante
	return coracao.agora - (0 if _saida == null else _total - _saida.get_frames_available())

func _pulsa() -> float:
	return coracao.pulso(_ouvindo_agora(), palpando == "punho") if palpando != "" else 0.0

# ---------- desenho
func _acender() -> void:
	var ligados := ["peca_" + coracao.peca, "posicao_" + coracao.posicao, "manobra_" + coracao.manobra, "palpar_" + palpando]
	for c: String in descricao:
		if descricao[c] is String:
			ligados.append("%s=%s" % [c, descricao[c]])
	for e: String in descricao.extras:
		ligados.append("extra_" + e)
	if _costelas.visible:
		ligados.append("costelas")
	for k: String in _b:
		pintar(_b[k], Color("f5c97a") if k in ligados else Color("dfe6ea"))
	if _b.has("anotar"):
		_b.anotar.text = "Descrever o sopro" if _pagina == "descrever" and descricao.sopro not in ["", "nao"] else "Anotar"
		_b.anotar.disabled = descricao.ritmo == "" or descricao.sopro == "" or (_pagina == "sopro" and not descricao.has("onde"))

func _desenhar_peca() -> void:
	if not Rect2(0, 0, LADO, LADO).has_point(ponto):
		return
	var em_pano := _pano.get_pixelv(Vector2i(ponto)).a > 0.5
	var ate := Vector2(LADO + 10, 214)
	var saida := ponto + Vector2(0, 10)
	var tubo := PackedVector2Array()
	for i in 25: # o tubo faz uma curva até a mão de quem examina
		tubo.append(saida.bezier_interpolate(saida + Vector2(4, 46), ate + Vector2(-60, 26), ate, i / 24.0))
	_peca.draw_polyline(tubo, TINTA, 7.0)
	_peca.draw_polyline(tubo, Color("3a639f"), 5.0)
	var brilho := PackedVector2Array()
	for p in tubo:
		brilho.append(p + Vector2(-1, -1))
	_peca.draw_polyline(brilho, Color("6f9bd6"), 1.0)
	if em_pano: # por baixo do avental, só se vê o volume
		var r := 14.0 if coracao.peca == "diafragma" else 10.0
		_peca.draw_circle(ponto + Vector2(1, 2), r + 1.0, Color("4d8a86"))
		_peca.draw_circle(ponto, r, Color("a9d6cf"))
		_peca.draw_arc(ponto, r - 3.0, PI, PI * 1.6, 12, Color("e2f6f2"), 2.0)
	else:
		_peca.draw_texture(_pecas[coracao.peca], (ponto - Vector2(15, 15)).round())

func _desenhar_traco() -> void: # o som que saiu e o pulso; no difícil, só de ouvido
	var c := _tela_do_traco
	var area := Rect2(Vector2.ZERO, c.size)
	c.draw_rect(area, TINTA)
	c.draw_rect(area.grow(-2), Color("1f3a4d"))
	var meio := 25.0
	var f := get_theme_default_font()
	var dificil := ficha.dificuldade == "dificil" and treino.is_empty()
	if dificil:
		c.draw_string(f, Vector2(area.size.x / 2 - 44, meio + 6), "Só de ouvido", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8fcbbd"))
	else:
		c.draw_line(Vector2(4, meio), Vector2(area.size.x - 4, meio), Color("3a6a80"), 1)
		var guardado := 0 if _saida == null else (_total - _saida.get_frames_available()) / PASSO
		var fim := _traco.size() - guardado
		var linhas := PackedVector2Array()
		var x := area.size.x - 8
		var k := fim - 1
		while x > 6 and k >= 0:
			var alto := minf(pow(_traco[k], 0.7) * 26.0, 21.0) # as partes fracas também aparecem
			linhas.append(Vector2(x, meio - alto))
			linhas.append(Vector2(x, meio + alto + 1.0))
			x -= 1.0
			k -= 1
		if linhas:
			c.draw_multiline(linhas, Color("f2c14e"), 1.0)
		if palpando != "": # onde o dedo sentiu cada batida
			var agora := _ouvindo_agora()
			for b: Array in coracao.batidas:
				if palpando == "punho" and not b[3]:
					continue
				var px: float = area.size.x - 8 - float(agora - b[0] - Coracao.T * (0.14 if palpando == "punho" else 0.05)) / PASSO
				if px > 6 and px < area.size.x - 8:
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
		c.draw_rect(Rect2(area.size.x - largo - 14, 3, largo + 10, 15), Color("1f3a4d"))
		c.draw_string(f, Vector2(area.size.x - largo - 9, 15), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPEL)
