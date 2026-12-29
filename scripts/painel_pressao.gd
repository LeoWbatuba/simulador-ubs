extends Painel
# Medida auscultatória, como na UBS: escolher o manguito, estimar pelo pulso, insuflar, esvaziar devagar e marcar o que se ouve.
# O valor anotado é o que você leu, não o verdadeiro. Cada pessoa tem o seu braço (caso.braco): hiato, som fraco, som que não some, ritmo irregular.
const VAZOES := {"Devagar": 2.0, "Rápido": 10.0, "Abrir tudo": 60.0} # mmHg por segundo
const CENTRO := Vector2(118, 128)
const RAIO := 84.0
const MANGUITOS := {"pequeno": [22, 26], "adulto": [27, 34], "grande": [35, 44]} # circunferência do braço, em cm
# Quanto o manguito errado desvia a leitura, em mmHg (sistólica, diastólica). O estudo mediu um tamanho de diferença, em aparelho automático.
const DESVIO := {-1: [5.0, 2.0], 0: [0.0, 0.0], 1: [-4.0, -1.0]}
const REPOUSO := [[4.0, 2.0], [1.0, 1.0], [0.0, 0.0]] # a primeira medida costuma vir um pouco mais alta
const FASES := [[1, 0.0], [2, 0.28], [3, 0.55], [4, 0.86]] # onde cada fase começa, na descida da sistólica à diastólica
const FORCA := {1: 0.8, 2: 0.55, 3: 1.0, 4: 0.4}
const NOMES_DO_SOM := {1: "tum", 2: "tuff", 3: "TOC", 4: "fuu"}

var sentado := 0.0 # minutos desde que a pessoa entrou: conversar também acalma, só que devagar
var em_pe := false # a mesma medida, com a pessoa de pé: o que cai diz se há remédio ou perda demais
var treino := false # fora de consulta: conta a verdade depois de cada medida
var braco: Dictionary
var manguito := "adulto"
var medido := false
var auscultando := false # senão, dois dedos no pulso
var pressao := 0.0
var vazao := 0.0
var esvaziando := false
var maxima := 0.0
var estimada := -1
var primeiro := -1
var abafou := -1
var ultimo := -1
var usou_rapido := false
var ja_havia_som := false
var descanso := 1.0 # minutos desde a última vez que o braço ficou livre
var mao := 0.0 # quanto resta do efeito de abrir e fechar a mão
var ate_a_batida := 0.0
var batida := {} # a última: {fase, forca, s, d}
var tum := 0.0
var tremor := 0.0
var trilha: Array = [] # [segundos atrás, força, fase] das batidas ouvidas, para o desenho
var sorte := RandomNumberGenerator.new()
var sons := {}
var fundo: AudioStreamPlayer
var camadas := {}
var b_insuflar: Button
var b_registrar: Button
var b_modo := {}
var b_manguito := {}
var b_marcas := {}
var r_braco: Label
var r_leitura: Label
var r_aviso: Label

func _ready() -> void:
	gasta_tempo = true
	braco = ficha.caso.get("braco", {})
	sorte.seed = hash("%s %d %d" % [ficha.caso.id, ficha.numero, ficha.medidas.size()])
	montar("Pressão em pé" if em_pe else "Pressão arterial", Rect2(8, 8, 624, 344))
	_desenho_do_braco()
	var fita := botao("Medir o braço", Rect2(230, 140, 104, 26), medir_braco)
	justo(fita)
	r_braco = rotulo("", Vector2(340, 144))
	var x := 402.0
	for m: String in MANGUITOS:
		b_manguito[m] = botao(m.capitalize(), Rect2(x, 140, 68, 26), vestir.bind(m))
		justo(b_manguito[m])
		x += 71
	rotulo("Soltar:", Vector2(364, 208))
	b_modo[false] = botao("Dedos no pulso", Rect2(230, 172, 188, 26), ouvir.bind(false))
	b_modo[true] = botao("Estetoscópio no braço", Rect2(424, 172, 188, 26), ouvir.bind(true))
	b_insuflar = botao("Insuflar (segure)", Rect2(230, 204, 126, 26), func() -> void: pass)
	x = 416
	for v: String in VAZOES:
		var largo := 72.0 if v == "Abrir tudo" else 59.0
		justo(botao(v, Rect2(x, 204, largo, 26), soltar.bind(VAZOES[v])))
		x += largo + 3
	for m: Array in [["O pulso sumiu aqui", 230, 188], ["Primeiro som", 230, 104], ["Abafou", 338, 74], ["Último som", 416, 92]]:
		b_marcas[m[0]] = botao(m[0], Rect2(m[1], 236, m[2], 26), marcar.bind(m[0]))
		justo(b_marcas[m[0]])
	r_leitura = rotulo("", Vector2(230, 266), 384)
	b_registrar = botao("Anotar medida", Rect2(516, 236, 96, 26), registrar)
	for b: Button in [b_registrar, b_insuflar, b_modo[false], b_modo[true]]:
		justo(b)
	justo(botao("Mexer a mão", Rect2(12, 268, 100, 24), abrir_e_fechar_a_mao))
	justo(botao("1 min", Rect2(116, 268, 50, 24), esperar))
	justo(botao("5 min", Rect2(170, 268, 50, 24), esperar.bind(5)))
	r_aviso = rotulo("", Vector2(14, 298), 600)
	for i in [1, 2, 3, 4]:
		sons[i] = _tocador("korotkoff_%d" % i)
	sons.pulso = _tocador("pulso")
	fundo = _tocador("fundo_estetoscopio")
	fundo.stream = fundo.stream.duplicate()
	fundo.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	fundo.stream.loop_end = fundo.stream.data.size() / 2
	fundo.volume_db = -26
	vestir("adulto")
	ouvir(false)
	_recomecar()
	r_aviso.text = "Ficou de pé, o braço apoiado na altura do coração. Meça com um minuto e de novo com três." if em_pe else _lista() if ficha.medidas else "Cinco minutos de repouso, sem falar, com o braço na altura do coração. O resto é com você."

func _tocador(nome: String) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	a.stream = load("res://arte/sons/%s.wav" % nome)
	add_child(a)
	return a

func _desenho_do_braco() -> void:
	var moldura := Panel.new()
	moldura.position = Vector2(230, 38)
	moldura.size = Vector2(382, 99)
	moldura.clip_contents = true
	moldura.add_theme_stylebox_override("panel", caixa(Color("8fcbbd"), 2))
	add_child(moldura)
	for c in ["pele", "manguito_pequeno", "manguito_adulto", "manguito_grande", "fita", "estetoscopio", "dedos"]:
		var t := TextureRect.new()
		t.texture = load("res://arte/braco/%s.png" % c)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.size = Vector2(316, 104)
		t.position.x = 30
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		moldura.add_child(t)
		camadas[c] = t
	var manga := ColorRect.new() # a manga cobre o ombro até a borda
	manga.position = Vector2(2, 20)
	manga.size = Vector2(30, 72)
	manga.color = Color("5a6478")
	moldura.add_child(manga)
	camadas.pele.modulate = Color(ficha.caso.get("aparencia", {}).get("pele", "c08a62"))
	camadas.fita.hide()

# ---------- preparo
func circunferencia() -> int:
	return int(braco.get("circunferencia", 30))

func medir_braco() -> void:
	medido = true
	r_braco.text = "%d cm" % circunferencia()
	camadas.fita.show()
	for m: String in MANGUITOS:
		camadas["manguito_" + m].hide()
	r_aviso.text = "Pequeno, 22 a 26 cm. Adulto, 27 a 34. Grande, 35 a 44."

func vestir(m: String) -> void: # trocar de manguito esvazia o braço
	manguito = m
	camadas.fita.hide()
	for nome: String in MANGUITOS:
		camadas["manguito_" + nome].visible = nome == m
		pintar(b_manguito[nome], Color("f5c97a") if nome == m else Color("dfe6ea"))
	estimada = -1
	_recomecar()

func ouvir(sim: bool) -> void:
	auscultando = sim
	camadas.estetoscopio.visible = sim
	camadas.dedos.visible = not sim
	for modo: bool in b_modo:
		pintar(b_modo[modo], Color("f5c97a") if modo == sim else Color("dfe6ea"))
	for m: String in b_marcas:
		b_marcas[m].visible = (m == "O pulso sumiu aqui") != sim
	if sim and is_inside_tree():
		fundo.play()
	else:
		fundo.stop()
	_atualizar()

func esperar(minutos := 1) -> void: # com o manguito vazio
	if pressao > 0:
		r_aviso.text = "Esvazie o manguito antes de esperar."
		return
	descanso = maxf(descanso, 1.0)
	ficha.gastou.emit(float(minutos))
	ficha.repouso += minutos
	r_aviso.text = ("Mais um minuto de pé." if minutos == 1 else "Mais %d minutos de pé." % minutos) if em_pe else "Um minuto com o braço solto. O sangue parado voltou a circular." if minutos == 1 else "Cinco minutos sem falar, os pés no chão e as costas apoiadas."

func abrir_e_fechar_a_mao() -> void:
	mao = 75.0
	r_aviso.text = "A pessoa abriu e fechou a mão algumas vezes. Os sons ficam mais fortes por um tempo."

func _recomecar() -> void:
	if maxima > 0 and auscultando: # palpar não prende o sangue por tempo que importe
		descanso = 0.0
	pressao = 0.0
	vazao = 0.0
	maxima = 0.0
	esvaziando = false
	primeiro = -1
	abafou = -1
	ultimo = -1
	usou_rapido = false
	ja_havia_som = false
	_atualizar()

# ---------- o braço de verdade
func verdade() -> Array: # [sistólica, diastólica] desta medida, já com o desvio do manguito
	var desvio: Array = DESVIO[tamanho()]
	if em_pe:
		return [ficha.caso.em_pe.s + desvio[0], ficha.caso.em_pe.d + desvio[1]]
	var repouso: Array = REPOUSO[mini(ficha.medidas.size(), REPOUSO.size() - 1)]
	return [ficha.caso.pressao.sistolica + repouso[0] + desvio[0] + _agito(0), ficha.caso.pressao.diastolica + repouso[1] + desvio[1] + _agito(1)]

func _agito(qual: int) -> float: # o que a correria e o café somam na máxima, na mínima e no coração; some em cinco minutos de repouso, ou em quinze de conversa
	return float(braco.agitado[qual]) * clampf(1.0 - ficha.repouso / 5.0 - maxf(0.0, sentado - ficha.repouso) / 15.0, 0.0, 1.0) if braco.has("agitado") else 0.0

func tamanho() -> int: # -1 manguito pequeno demais, 1 grande demais
	var nomes := MANGUITOS.keys()
	var certo := nomes.find(manguito_certo(circunferencia()))
	return clampi(nomes.find(manguito) - certo, -1, 1)

static func manguito_certo(cm: int) -> String:
	for m: String in MANGUITOS:
		if cm <= MANGUITOS[m][1]:
			return m
	return "grande"

func _fase(p: float, s: float, d: float) -> int: # 0 é silêncio
	if p > s:
		return 0
	if p < d: # em algumas pessoas o som abafado segue até zero
		return 4 if braco.get("ate_zero", false) else 0
	var f := (s - p) / maxf(s - d, 1.0)
	if braco.has("hiato") and f >= braco.hiato[0] and f <= braco.hiato[1]:
		return 0
	var fase := 1
	for x: Array in FASES:
		if f >= x[1] and not (x[0] == 4 and braco.get("ate_zero", false)): # nela, o abafamento é a própria mínima
			fase = x[0]
	return fase

func _bater() -> void: # uma batida do coração: cada uma tem a sua pressão
	var v := verdade()
	var irregular: bool = braco.get("ritmo", "") == "irregular"
	var s: float = v[0] + (sorte.randf_range(-12, 8) if irregular else sorte.randf_range(-1, 0))
	var d: float = v[1] + (sorte.randf_range(-3, 6) if irregular else 0.0)
	var intervalo := 60.0 / (float(ficha.caso.pressao.frequencia) + _agito(2))
	ate_a_batida = intervalo * (sorte.randf_range(0.55, 1.5) if irregular else sorte.randf_range(0.97, 1.03))
	if pressao > 15:
		tremor = 1.0 if pressao < s + 6 else 0.35
	if not auscultando:
		if pressao < s: # o pulso passa por baixo do manguito, mais fraco perto da máxima
			var f := clampf((s - pressao) / 40.0, 0.25, 1.0) * lerpf(1.0, _fraqueza(), 0.6)
			_soar("pulso", f)
			batida = {"fase": 0, "forca": f}
			tum = 0.24
		return
	var fase := _fase(pressao, s, d) if esvaziando else 0
	if fase == 0:
		return
	var forca: float = FORCA[fase] * _fraqueza()
	if fase == 1: # o primeiro som nasce fraco e cresce
		forca *= clampf(0.45 + (s - pressao) / 14.0, 0.45, 1.0)
	elif fase == 4 and pressao < d:
		forca *= 0.7
	_soar(fase, forca)
	batida = {"fase": fase, "forca": forca}
	tum = 0.24
	trilha.append([0.0, forca, fase])

func _fraqueza() -> float: # o que tira volume: pouca pressão de pulso, braço que não descansou
	var f := float(braco.get("som", 1.0))
	if descanso < 1.0:
		f *= 0.55
	return minf(f * 1.8, 1.0) if mao > 0 else f

func _soar(qual: Variant, forca: float) -> void:
	var a: AudioStreamPlayer = sons[qual]
	a.volume_db = linear_to_db(maxf(forca, 0.02))
	a.pitch_scale = sorte.randf_range(0.97, 1.03)
	a.play()

# ---------- o que você faz
func soltar(v: float) -> void:
	if pressao <= 0:
		return
	if not esvaziando:
		esvaziando = true
		ja_havia_som = auscultando and pressao <= verdade()[0]
	vazao = v
	if auscultando and v > 4 and pressao > verdade()[1] and ultimo < 0:
		usou_rapido = true

func ler() -> int:
	return int(round(pressao / 2.0)) * 2

func marcar(qual: String) -> void:
	if qual == "O pulso sumiu aqui":
		if pressao > 0:
			estimada = ler()
			r_aviso.text = "Agora esvazie. Com o estetoscópio, insufle até %d a %d mmHg." % [estimada + 20, estimada + 30]
	elif esvaziando:
		match qual:
			"Primeiro som": primeiro = ler()
			"Abafou": abafou = ler()
			"Último som": ultimo = ler()
	_atualizar()

func registrar() -> void:
	var m := {"s": primeiro, "d": abafou if ultimo <= 10 and abafou > 0 else ultimo, "zero": ultimo <= 10 and abafou > 0, "tecnica": _falhas()}
	if em_pe:
		ficha.medir_em_pe(m)
		r_aviso.text = "Em pé: %s, %s.%s" % [Ficha.pressao_em_texto(m), ficha.caso.em_pe.sente, " Na cadeira, você achou %s." % Ficha.pressao_em_texto(ficha.medidas[-1]) if ficha.medidas else " Falta medir também com a pessoa sentada, para comparar."]
		_recomecar()
		return
	ficha.medir_pressao(m)
	r_aviso.text = _lista() + ((" " + " ".join(m.tecnica)) if ficha.dificuldade == "simples" else "")
	if treino:
		r_aviso.text = "Você leu %s. A verdadeira é %d/%d. %s" % [Ficha.pressao_em_texto(m), ficha.caso.pressao.sistolica, ficha.caso.pressao.diastolica, " ".join(m.tecnica)]
	_recomecar()

func _lista() -> String:
	var n := ficha.medidas.size()
	return "Anotado: %s.%s" % [", ".join(ficha.medidas.map(func(m: Dictionary) -> String: return Ficha.pressao_em_texto(m))),
		" Espere um minuto e meça de novo: valem as duas últimas de três." if n < 3 else " A média das duas últimas está nos achados."]

func _falhas() -> Array: # o que a técnica pode ter estragado; no simples aparece na hora, sempre na devolutiva
	var v := verdade()
	var saida := []
	if not em_pe and _agito(0) > 2.0:
		saida.append("Quem acabou de correr ou tomar café mede mais alto. Cinco minutos em repouso, sem falar, mudam o número.")
	if tamanho() != 0:
		saida.append("O braço tem %d cm e pede manguito %s. O %s dá pressão falsamente %s." % [circunferencia(), manguito_certo(circunferencia()), manguito, "alta" if tamanho() < 0 else "baixa"])
	if primeiro < v[0] - 9:
		if braco.has("hiato") and primeiro <= v[0] - braco.hiato[1] * (v[0] - v[1]) + 6:
			saida.append("Os sons somem por um trecho e voltam: é o hiato auscultatório. A máxima ficou acima dele, e o pulso teria mostrado onde." + ("" if estimada > 0 else " Você não estimou pelo pulso."))
		elif ja_havia_som:
			saida.append("O som já existia quando você começou a esvaziar. Insufle mais.")
	elif estimada < 0:
		saida.append("Você não estimou a máxima pelo pulso. Desta vez não fez diferença.")
	if braco.get("ate_zero", false) and abafou < 0:
		saida.append("Os sons não somem até zero. Nesse caso, a mínima é o ponto em que eles abafam.")
	elif braco.has("hiato") and ultimo > v[1] + 12:
		saida.append("Os sons sumiram e voltaram. A mínima é só quando somem de vez: continue ouvindo.")
	if usou_rapido:
		saida.append("Você soltou rápido. A agulha cai muito entre duas batidas.")
	if descanso < 1.0:
		saida.append("Faltou esperar um minuto entre as medidas, e os sons ficam mais fracos.")
	return saida

# ---------- o tempo passa
func _process(delta: float) -> void:
	if b_insuflar.button_pressed and not esvaziando:
		pressao = minf(pressao + (45.0 if auscultando else 18.0) * delta, 260.0) # com os dedos no pulso, mais devagar
		maxima = pressao
	elif vazao > 0:
		pressao = maxf(pressao - vazao * delta, 0.0)
		if pressao == 0.0 and (ultimo >= 0 or primeiro < 0) and not braco.get("ate_zero", false):
			vazao = 0.0
	if pressao == 0.0 and not auscultando and maxima > 0:
		_recomecar()
	if pressao <= 0.0:
		descanso += delta / 64.0
	mao = maxf(mao - delta, 0.0)
	tum = maxf(tum - delta, 0.0)
	tremor = move_toward(tremor, 0.0, delta * 5.0)
	for t: Array in trilha:
		t[0] += delta
	trilha = trilha.filter(func(t: Array) -> bool: return t[0] < 6.0)
	ate_a_batida -= delta
	if ate_a_batida <= 0:
		_bater()
	queue_redraw()

func _atualizar() -> void:
	if r_leitura == null or b_registrar == null:
		return
	var tres := func(v: int) -> String: return str(v) if v >= 0 else "--"
	r_leitura.text = "Pelo pulso: %s.  Primeiro: %s   Abafou: %s   Último: %s" % [tres.call(estimada), tres.call(primeiro), tres.call(abafou), tres.call(ultimo)]
	b_registrar.visible = auscultando
	b_registrar.disabled = primeiro < 0 or ultimo < 0 or ultimo >= primeiro or (abafou >= 0 and abafou > primeiro)

# ---------- mostrador
func _ponto(v: float, r: float) -> Vector2:
	var a := deg_to_rad(135.0 + v / 300.0 * 270.0)
	return CENTRO + Vector2(cos(a), sin(a)) * r

func _draw() -> void:
	draw_circle(CENTRO, RAIO + 6, TINTA)
	draw_circle(CENTRO, RAIO + 2, Color("c9d0d6"))
	draw_circle(CENTRO, RAIO - 3, Color("ffffff"))
	var f := get_theme_default_font()
	for v in range(0, 301, 10):
		var longo := v % 20 == 0
		draw_line(_ponto(v, RAIO - 5), _ponto(v, RAIO - (15 if longo else 10)), TINTA, 2 if longo else 1)
		if v % 40 == 0:
			var t := str(v)
			var tam := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
			draw_string(f, _ponto(v, RAIO - 27) + Vector2(-tam.x / 2, 5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, TINTA)
	if estimada > 0: # onde o pulso sumiu
		draw_line(_ponto(estimada, RAIO - 4), _ponto(estimada, RAIO + 5), Color("3a639f"), 4)
	draw_line(CENTRO, _ponto(pressao + tremor * 1.6, RAIO - 12), Color("d1495b"), 3)
	draw_circle(CENTRO, 6, TINTA)
	draw_string(f, CENTRO + Vector2(-14, 46), "mmHg", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("6a7590"))
	_trilha(f)

func _trilha(f: Font) -> void: # o que se ouve ou se sente, para jogar também sem áudio; no difícil, só de ouvido
	var area := Rect2(14, 222, 208, 40)
	draw_rect(area, TINTA)
	draw_rect(area.grow(-2), Color("1f3a4d"))
	var meio := area.get_center().y
	draw_line(Vector2(area.position.x + 4, meio), Vector2(area.end.x - 4, meio), Color("3a6a80"), 1)
	if ficha.dificuldade == "dificil":
		draw_string(f, Vector2(area.position.x + 62, meio + 5), "Só de ouvido", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8fcbbd"))
		return
	if not auscultando:
		var pulsando: bool = tum > 0 and batida.get("fase", 1) == 0
		draw_circle(Vector2(area.position.x + 20, meio), 5.0 + (9.0 * batida.forca if pulsando else 0.0), Color("ff6b6b") if pulsando else Color("5a3a4a"))
		draw_string(f, Vector2(area.position.x + 44, meio + 5), "pulso" if pulsando else "", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPEL)
		return
	for t: Array in trilha:
		var x: float = area.end.x - 10 - t[0] * 30.0
		if x < area.position.x + 42:
			continue
		var alto: float = 15.0 * t[1]
		var cor: Color = {1: Color("f2c14e"), 2: Color("8fcbbd"), 3: Color("fffdf4"), 4: Color("98a3b3")}[t[2]]
		var largo := 2.0 if t[2] in [1, 3] else 5.0 # seco ou soprado
		draw_rect(Rect2(x, meio - alto, largo, alto * 2), cor)
	if tum > 0 and batida.get("fase", 0) > 0:
		draw_string(f, Vector2(area.position.x + 8, meio + 5), NOMES_DO_SOM[batida.fase], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffb84d"))
