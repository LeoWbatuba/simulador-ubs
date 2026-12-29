extends Painel
# A sala de enfermagem, com quem passou mal na sala de espera. Em cima, a cena e o monitor; embaixo, o que dá para olhar e fazer.
# O relógio aqui corre em segundos: parado, cada segundo seu vale um; com mão ocupada, seis; esperando, trinta. Quem conta é Urgencia.ritmo().
# A cena é um Control que se redesenha: as folhas de arte/urgencia têm seis colunas (deitado, pernas altas, meio sentado, sentado, olhos fechados, de lado) e duas linhas de respiração.

signal terminou(resultado: Dictionary)

const CENA := Rect2(10, 30, 604, 164)
const CORES := {"bom": Color("3f8f6f"), "ruim": Color("9c4f3f"), "aviso": Color("c08a3c")}

var urgencia: Urgencia
var agenda: Agenda
var _cena: Control
var _aba := "Olhar"
var _grade: Control
var _aviso: Label
var _relogio: Label
var _rolagem := 0

class Cena extends Control:
	const COLUNA := {"deitado": 0, "pernas": 1, "sentado": 2, "lado": 5} # a cabeceira alta da maca tem o mesmo ângulo do tronco meio sentado
	const LARGURA := 288.0 # um quadro da folha
	const ALTURA := 200.0
	const CHAO := 146.0 # a linha do colchão, dentro da cena
	var u: Urgencia
	var sala: Texture2D
	var maca: Texture2D
	var maca_alta: Texture2D
	var apoio: Texture2D
	var suporte: Texture2D
	var soro: Texture2D
	var oxigenio: Texture2D
	var carrinho: Texture2D
	var tecnica: Texture2D
	var folha: Texture2D
	var pele: Texture2D
	var mascara: Texture2D
	var passo := 0.0

	func _ready() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sala = load("res://arte/urgencia/sala.png")
		maca = load("res://arte/urgencia/maca.png")
		maca_alta = load("res://arte/urgencia/maca_alta.png")
		apoio = load("res://arte/urgencia/apoio.png")
		suporte = load("res://arte/urgencia/suporte.png")
		soro = load("res://arte/urgencia/soro.png")
		oxigenio = load("res://arte/urgencia/oxigenio.png")
		carrinho = load("res://arte/urgencia/carrinho.png")
		tecnica = load("res://arte/urgencia/tecnica.png")
		folha = load("res://arte/urgencia/%s.png" % u.pessoa.arte)
		mascara = load("res://arte/urgencia/%s_mascara.png" % u.pessoa.arte)
		if ResourceLoader.exists("res://arte/urgencia/%s_pele.png" % u.pessoa.arte):
			pele = load("res://arte/urgencia/%s_pele.png" % u.pessoa.arte)

	func _process(delta: float) -> void:
		passo += delta
		queue_redraw()

	func _draw() -> void:
		draw_texture(sala, Vector2(-40, -26))
		draw_texture(carrinho, Vector2(60, CHAO - 86)) # o carrinho de urgência fica à cabeceira, meio escondido pela técnica
		var ocupada: bool = u.fazendo.any(func(a: Dictionary) -> bool: return a.quem == "tecnica")
		draw_texture_rect_region(tecnica, Rect2(Vector2(12, -26), Vector2(144, 276)), # à cabeceira, atrás da maca; dela se vê da cabeça até a coxa
			Rect2(144.0 * (1 if ocupada and fmod(passo, 1.0) > 0.5 else 0), 0, 144, 276))
		draw_texture(maca_alta if u.posicao == "sentado" else maca, Vector2(132, CHAO - 44))
		if u.posicao == "pernas":
			draw_texture(apoio, Vector2(352, CHAO - 30))
		if u.acesso: # o suporte e o cilindro ficam à cabeceira, atrás de quem está deitado
			draw_texture(suporte, Vector2(166, CHAO - 136))
			if u.soro:
				draw_texture(soro, Vector2(177, CHAO - 130))
		if u.oxigenio:
			draw_texture(oxigenio, Vector2(140, CHAO - 104))
		# a pessoa, no quadro da pose, respirando
		var coluna: int = COLUNA.get(u.posicao, 0)
		if not u.acordado() and u.posicao != "lado":
			coluna = 4
		var linha: int = 1 if fmod(passo, 2.6) > 1.3 else 0
		var canto := Vector2(132, CHAO - 172.0)
		var recorte := Rect2(LARGURA * coluna, ALTURA * linha, LARGURA, ALTURA)
		draw_texture_rect_region(folha, Rect2(canto, Vector2(LARGURA, ALTURA)), recorte)
		if pele and u.gravidade() > 0.2 and u.tipo == "anafilaxia":
			draw_texture_rect_region(pele, Rect2(canto, Vector2(LARGURA, ALTURA)), recorte)
		if u.oxigenio and coluna < 5:
			draw_texture_rect_region(mascara, Rect2(canto, Vector2(LARGURA, ALTURA)), recorte)


func _ready() -> void:
	montar("Sala de enfermagem", Rect2(8, 8, 624, 344))
	r_hora.hide()
	_relogio = rotulo("", Vector2(size.x - 148, 11))
	_cena = Cena.new()
	_cena.u = urgencia
	_cena.position = CENA.position
	_cena.size = CENA.size
	_cena.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cena)
	_aviso = rotulo("", Vector2(12, 304), 600)
	_aviso.max_lines_visible = 2
	_grade = Control.new()
	_grade.size = size
	_grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_grade)
	_dizer("%s, %s. A técnica já o trouxe para a maca." % [urgencia.pessoa.nome, urgencia.pessoa.quem])
	_abas()
	_abrir("Olhar")

func _processo_do_tempo(delta: float) -> void:
	if urgencia.acabou:
		return
	var antes: int = urgencia.fazendo.size()
	var vinha: bool = urgencia.samu_chegou()
	urgencia.avancar(delta * urgencia.ritmo())
	if urgencia.fazendo.size() != antes or (urgencia.samu_chegou() and not vinha):
		if urgencia.mensagem != "":
			_dizer(urgencia.mensagem)
			urgencia.mensagem = ""
		if urgencia.samu_chegou() and not vinha:
			_dizer("A equipe do SAMU chegou com a maca.")
		_abrir(_aba)

func _process(delta: float) -> void:
	_processo_do_tempo(delta)
	_relogio.text = Urgencia.hora(urgencia.t)
	_relogio.modulate = Color("ff6b6b") if urgencia.gravidade() > 0.6 else Color.WHITE

# ---------------------------------------------------------------- as abas
func _abas() -> void:
	var nomes := ["Olhar"]
	for chave: String in Urgencia.dados.abas:
		nomes.append(Urgencia.dados.abas[chave])
	nomes.append("Destino")
	var x := 10.0
	for n: String in nomes:
		var b := botao(n, Rect2(x, 200, 74, 22), _abrir.bind(n))
		b.set_meta("aba", n)
		justo(b)
		x += 76

func _abrir(nome: String) -> void:
	_aba = nome
	for b: Button in find_children("*", "Button", false, false):
		if b.has_meta("aba"):
			pintar(b, Color("f0b665") if b.get_meta("aba") == nome else Color("dfe6ea"))
	esvaziar(_grade)
	corpo = _grade
	for b: Button in find_children("*", "Button", false, false):
		if b.has_meta("aba"):
			b.visible = not urgencia.acabou
	if urgencia.acabou:
		_devolutiva()
	elif nome == "Olhar":
		_olhares()
	elif nome == "Destino":
		_destinos()
	else:
		_fazeres(nome)
	_maos()
	corpo = null

func _lugar(i: int) -> Rect2:
	return Rect2(12 + (i % 3) * 200, 222 + (i / 3) * 25, 194, 24)

func _olhares() -> void:
	var i := 0
	for o: Array in Urgencia.dados.olhares:
		var chave: String = o[0]
		var b := botao(o[1], _lugar(i), _olhar.bind(chave))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text = "%d segundos" % int(o[2])
		if urgencia.viu(chave):
			pintar(b, Color("e8eee6"))
		i += 1

func _olhar(chave: String) -> void:
	if not urgencia.livre("voce"):
		_dizer("Suas mãos estão ocupadas.")
		return
	_dizer(urgencia.ver(chave))
	urgencia.avancar(_segundos_do_olhar(chave)) # olhar também leva tempo, e o corpo anda nesse tempo
	call_deferred("_abrir", _aba)

func _segundos_do_olhar(chave: String) -> float:
	for o: Array in Urgencia.dados.olhares:
		if o[0] == chave:
			return float(o[2])
	return 10.0

func _fazeres(aba: String) -> void:
	var i := 0
	for a: Array in Urgencia.dados.acoes:
		if Urgencia.dados.abas.get(a[4], "") != aba:
			continue
		var chave: String = a[0]
		var b := botao(a[1], _lugar(i), _fazer.bind(chave))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var barrado := urgencia.impedimento(chave)
		if barrado != "":
			b.tooltip_text = barrado
			pintar(b, Color("efe9df"))
		i += 1

func _fazer(chave: String) -> void:
	var barrado := urgencia.impedimento(chave)
	if barrado != "":
		_dizer(barrado)
		return
	if chave == "adrenalina":
		call_deferred("_seringa")
		return
	if chave == "samu":
		call_deferred("_telefone")
		return
	_dizer(urgencia.fazer(chave))
	call_deferred("_abrir", _aba)

# ---------------------------------------------------------------- a seringa e o telefone
func _seringa() -> void:
	esvaziar(_grade)
	corpo = _grade
	rotulo("Adrenalina 1 mg/mL. Onde, e quanto?", Vector2(12, 206))
	var escolha := {"via": "im", "dose": 0.5}
	var botoes := {}
	var x := 12.0
	for v: Array in Urgencia.dados.vias:
		var b := botao(v[0], Rect2(x, 230, 190, 24), func() -> void:
			escolha.via = v[1]
			for k: String in botoes:
				pintar(botoes[k], Color("f0b665") if k == v[1] else Color("dfe6ea")))
		botoes[v[1]] = b
		pintar(b, Color("f0b665") if v[1] == "im" else Color("dfe6ea"))
		x += 196
	var mostra := rotulo("0,5 mL  (0,5 mg)", Vector2(12, 262))
	var barra := HSlider.new()
	barra.position = Vector2(140, 264)
	barra.size = Vector2(300, 18)
	barra.min_value = 0.1
	barra.max_value = 1.0
	barra.step = 0.1
	barra.value = 0.5
	barra.value_changed.connect(func(v: float) -> void:
		escolha.dose = v
		mostra.text = "%s mL  (%s mg)" % [String.num(v, 1).replace(".", ","), String.num(v, 1).replace(".", ",")])
	_grade.add_child(barra)
	botao("Aplicar", Rect2(12, 292, 190, 24), func() -> void:
		_dizer(urgencia.fazer("adrenalina", {"via": escolha.via, "dose": escolha.dose}))
		call_deferred("_abrir", _aba))
	botao("Deixar para depois", Rect2(208, 292, 190, 24), func() -> void: call_deferred("_abrir", _aba))
	corpo = null
	_maos()

func _telefone() -> void:
	esvaziar(_grade)
	corpo = _grade
	rotulo(Urgencia.dados.samu.abre, Vector2(12, 206), 600)
	var i := 0
	for s: Array in Urgencia.dados.suspeitas:
		botao(s[0], _lugar(i), func() -> void:
			_dizer(urgencia.fazer("samu", {"suspeita": s[1]}))
			call_deferred("_abrir", _aba))
		i += 1
	botao("Desligar", _lugar(i), func() -> void: call_deferred("_abrir", _aba))
	corpo = null
	_maos()

# ---------------------------------------------------------------- destino
func _destinos() -> void:
	var opcoes := [["Ir de ambulância", "hospital"], ["Ficar em observação aqui", "observar"], ["Liberar para casa", "liberar"]]
	var i := 0
	for o: Array in opcoes:
		var chave: String = o[1]
		var b := botao(o[0], _lugar(i), func() -> void: _encerrar(chave))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if chave == "hospital" and not urgencia.samu_chegou():
			b.tooltip_text = "Ninguém ligou para o SAMU." if urgencia.samu_em < 0.0 else "A ambulância ainda não chegou."
			pintar(b, Color("efe9df"))
		i += 1
	rotulo("O que você decide agora encerra o atendimento.", Vector2(12, 254), 600)

func _encerrar(para_onde: String) -> void:
	if para_onde == "hospital" and not urgencia.samu_chegou():
		if urgencia.samu_em < 0.0:
			_dizer("Para ir de ambulância, alguém precisa ligar para o SAMU.")
		else:
			_dizer("A ambulância ainda está a caminho. Dá para esperar ou mudar de ideia.")
		return
	urgencia.encerrar(para_onde)
	terminou.emit(urgencia.avaliar())
	call_deferred("_abrir", "Olhar")

# ---------------------------------------------------------------- a devolutiva
func _devolutiva() -> void:
	var r := urgencia.avaliar()
	_cena.hide()
	_aviso.hide()
	var alto := rotulo(r.fim, Vector2(12, 36), 600)
	alto.add_theme_color_override("font_color", Color("3a639f"))
	var y := 40.0 + alto.get_line_count() * 18.0
	var nota := rotulo(r.nota_final, Vector2(12, y), 600)
	nota.add_theme_color_override("font_color", Color("6a6478"))
	y += nota.get_line_count() * 18.0 + 12.0
	var itens: Array = r.itens
	var i := _rolagem
	while i < itens.size():
		var item: Dictionary = itens[i]
		var marca := rotulo("•", Vector2(12, y))
		marca.add_theme_color_override("font_color", CORES.bom if item.bom else CORES.ruim)
		var l := rotulo(item.texto, Vector2(28, y), 414)
		y += l.get_line_count() * 18.0 + 6.0
		i += 1
		if y > 282.0:
			break
	if i < itens.size():
		botao("Mais %d" % (itens.size() - i), Rect2(460, 206, 150, 24), func() -> void:
			_rolagem = i
			call_deferred("_abrir", _aba))
	elif _rolagem > 0:
		botao("Do começo", Rect2(460, 206, 150, 24), func() -> void:
			_rolagem = 0
			call_deferred("_abrir", _aba))
	botao("A linha do tempo", Rect2(460, 146, 150, 24), _linha_do_tempo)
	botao("Fechar", Rect2(460, 176, 150, 24), fechar)

func _linha_do_tempo() -> void:
	esvaziar(_grade)
	corpo = _grade
	rotulo("Minuto a minuto", Vector2(12, 36)).add_theme_color_override("font_color", Color("9c4f3f"))
	var y := 62.0
	var linha: Array = urgencia.linha
	for i in range(_rolagem, linha.size()):
		if y > 294.0:
			botao("Mais", Rect2(12, 300, 120, 24), func() -> void:
				_rolagem = i
				call_deferred("_linha_do_tempo"))
			break
		var p: Dictionary = linha[i]
		rotulo(Urgencia.hora(p.t), Vector2(12, y)).add_theme_color_override("font_color", Color("6a6478"))
		rotulo(p.texto, Vector2(76, y), 380)
		y += 22.0
	botao("Voltar", Rect2(460, 300, 150, 24), func() -> void:
		_rolagem = 0
		call_deferred("_abrir", _aba))
	corpo = null

# ---------------------------------------------------------------- o rodapé
func _maos() -> void:
	if urgencia.acabou:
		return
	corpo = _grade
	var y := 36.0 # no alto da cena, numa tarja clara para ler por cima da parede
	var x := 180.0
	var tarja := ColorRect.new()
	tarja.position = Vector2(x - 4, y - 2)
	tarja.size = Vector2(250, 40)
	tarja.color = Color(1, 1, 1, 0.74)
	_grade.add_child(tarja)
	for quem: String in ["voce", "tecnica"]:
		var o_que := ""
		var quanto := 0.0 # quantos segundos faltam para essa mão ficar livre
		for a: Dictionary in urgencia.fazendo:
			if a.quem == quem:
				o_que = a.fazendo
				quanto = maxf(a.fim - urgencia.t, 0.0)
		var nome := "Você" if quem == "voce" else "Técnica"
		var l := rotulo("%s: %s" % [nome, "%s (%ds)" % [o_que.left(30), int(quanto)] if o_que != "" else "livre"], Vector2(x, y), 280)
		l.add_theme_color_override("font_color", Color("9c4f3f") if o_que != "" else Color("6a6478"))
		y += 20.0
	# o monitor: só o que foi medido, com a hora da medida
	var mx := 440.0
	var my := 40.0
	var fundo := ColorRect.new()
	fundo.position = Vector2(mx - 6, my - 6)
	var linhas: int = 1 + maxi(urgencia.monitor.size(), 1) + (1 if urgencia.samu_em >= 0.0 and not urgencia.samu_chegou() else 0)
	fundo.size = Vector2(172, 10 + 18 * linhas)
	fundo.color = Color("1f2430")
	_grade.add_child(fundo)
	var titulo := rotulo("Monitor", Vector2(mx, my))
	titulo.add_theme_color_override("font_color", Color("8fcbbd"))
	my += 18
	if urgencia.monitor.is_empty():
		rotulo("nada medido", Vector2(mx, my)).add_theme_color_override("font_color", Color("6a7590"))
	for chave: String in urgencia.monitor:
		var m: Dictionary = urgencia.monitor[chave]
		var vivo: bool = chave == "SpO₂" or chave == "FC"
		var texto: String = m.texto if not vivo or not urgencia.viu("oximetro") else _vivo(chave)
		var l2 := rotulo("%s %s" % [chave, texto], Vector2(mx, my))
		l2.add_theme_color_override("font_color", Color("c6e4ee"))
		if not vivo or not urgencia.viu("oximetro"):
			rotulo(Urgencia.hora(m.t), Vector2(mx + 120, my)).add_theme_color_override("font_color", Color("6a7590"))
		my += 18
	if urgencia.samu_em >= 0.0 and not urgencia.samu_chegou():
		rotulo("SAMU em %s" % Urgencia.hora(maxf(urgencia.samu_em - urgencia.t, 0.0)), Vector2(mx, my)).add_theme_color_override("font_color", Color("f0b665"))
	corpo = null

func _vivo(chave: String) -> String: # o oxímetro fica no dedo: esses dois números andam sozinhos
	var s := urgencia.sinais()
	return "%d%%" % roundi(s.spo2) if chave == "SpO₂" else "%d bpm" % roundi(s.fc)

func _dizer(texto: String) -> void:
	_aviso.text = texto
