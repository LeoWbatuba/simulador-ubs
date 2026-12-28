class_name Coracao
extends RefCounted
# O coração de uma pessoa, batida a batida, e o que dele chega ao estetoscópio.
# O que se ouve depende de onde ele está, da peça, da posição do corpo e do que a pessoa faz (respirar fundo, prender o ar, apertar as mãos).
# Nada aqui dá nome ao achado. Os sons são sintéticos (ferramentas/sons_do_coracao.py) e ainda não foram conferidos por quem ausculta.

const T := 22050
const FOCOS := ["aortico", "pulmonar", "aortico_acessorio", "tricuspide", "mitral", "pescoco", "axila"]
const POSICOES := ["deitado", "lado_esquerdo", "sentado", "inclinado_a_frente", "em_pe"]
const MANOBRAS := ["puxar_o_ar", "soltar_o_ar", "valsalva", "agachar", "apertar_as_maos"]
const FOLEGO := {"puxar_o_ar": 9.0, "soltar_o_ar": 9.0, "valsalva": 11.0, "agachar": 14.0, "apertar_as_maos": 20.0} # segundos até a pessoa parar
# Quanto de cada bulha chega a cada lugar.
const B1 := {"mitral": 1.0, "tricuspide": 0.85, "aortico_acessorio": 0.6, "pulmonar": 0.5, "aortico": 0.5, "axila": 0.45, "pescoco": 0.25}
const B2 := {"aortico": 1.0, "pulmonar": 0.95, "aortico_acessorio": 0.85, "tricuspide": 0.65, "mitral": 0.55, "pescoco": 0.5, "axila": 0.25}
const PECAS := { # quanto cada peça deixa passar de grave, médio e agudo
	"campanula": {"grave": 1.0, "media": 0.85, "aguda": 0.45},
	"apertada": {"grave": 0.1, "media": 0.9, "aguda": 0.85}, # a pele esticada vira um diafragma
	"diafragma": {"grave": 0.1, "media": 1.0, "aguda": 1.0}}
const GRAU := [0.0, 0.16, 0.34, 0.7, 1.1, 1.5, 1.9]
const RESPIRO := 4.2 # segundos de uma respiração
const TEXTURAS := {"suave": "suave", "rude": "rude", "musical": "musical", "soprado": "soprado", "suspiro": "suspiro", "ruflar": "ruflar", "maquina": "maquina"}

static var _banco := {}

var dados := {} # {ritmo, achados, b1, b2, volume, pulso, pulso_no_punho}
var fc := 72.0
var pesos := {} # foco: quanto do som de lá chega aqui, de 0 a 1. Vazio, o estetoscópio está no ar
var peca := "diafragma" # "campanula" encostada, "apertada" ou "diafragma"
var posicao := "deitado"
var manobra := ""
var na_manobra := 0.0 # segundos
var agora := 0 # em amostras
var batidas: Array = [] # [instante da primeira bulha, da segunda, da próxima primeira, se chega pulso ao punho]
var ouvido := 0.0 # força do que acabou de sair, para o desenho
var _eventos: Array = []
var _proxima := 0
var _ultimo_intervalo := 1.0
var _adiantada := false
var _contato := 0.0
var _ar := 0
var _sorte := RandomNumberGenerator.new()

func _init(coracao: Dictionary, frequencia: float, semente := 0) -> void:
	dados = coracao
	fc = frequencia
	_sorte.seed = semente
	_proxima = int(T * 0.25)

static func macio(v: float) -> float: # o que passa de 0.6 é apertado, e nada chega a 0.9: não estoura no fone
	return v if absf(v) < 0.6 else signf(v) * (0.6 + 0.3 * tanh((absf(v) - 0.6) / 0.3))

static func som(nome: String, pasta := "coracao") -> PackedFloat32Array: # a pasta também pode ser "pulmao"
	if not _banco.has(nome):
		var bruto: PackedByteArray = (load("res://arte/sons/%s/%s.wav" % [pasta, nome]) as AudioStreamWAV).data
		var x := PackedFloat32Array()
		x.resize(bruto.size() / 2)
		for i in x.size():
			x[i] = bruto.decode_s16(i * 2) / 32768.0
		_banco[nome] = x
	return _banco[nome]

# ---------- o corpo
func respiracao(em := -1) -> float: # 0 sem ar, 1 peito cheio
	match manobra:
		"puxar_o_ar", "valsalva": return smoothstep(0.0, 0.9, na_manobra)
		"soltar_o_ar": return 0.35 * (1.0 - smoothstep(0.0, 0.9, na_manobra))
	var f := fposmod((agora if em < 0 else em) / (T * RESPIRO), 1.0)
	return smoothstep(0.0, 0.4, f) if f < 0.4 else 1.0 - smoothstep(0.4, 0.85, f)

func prende_o_ar() -> bool:
	return manobra in ["puxar_o_ar", "soltar_o_ar", "valsalva"]

func fazer(qual: String) -> void:
	manobra = qual
	na_manobra = 0.0

func _quanto_da_manobra() -> float: # o efeito leva uns segundos para aparecer
	return smoothstep(0.0, 3.0 if manobra in ["valsalva", "agachar", "apertar_as_maos"] else 1.0, na_manobra)

func efeito(a: Dictionary) -> float: # o quanto a posição e a manobra mudam um achado
	var p: Dictionary = a.get("posicao", {})
	var m: Dictionary = a.get("manobras", {})
	var deitado := float(p.get("deitado", 1.0))
	var sentado := float(p.get("sentado", 1.0))
	var v := 1.0
	match posicao:
		"deitado": v = deitado
		"lado_esquerdo": v = float(p.get("lado_esquerdo", deitado))
		"sentado": v = sentado
		"inclinado_a_frente": v = float(p.get("inclinado_a_frente", sentado))
		"em_pe": v = float(p.get("em_pe", sentado))
	if manobra == "agachar":
		v = lerpf(v, deitado * float(m.get("agachar", 1.1)), _quanto_da_manobra())
	elif manobra != "" and manobra != "puxar_o_ar":
		v *= lerpf(1.0, float(m.get(manobra, 0.6 if manobra == "valsalva" else 1.0)), _quanto_da_manobra())
	return v * lerpf(1.0, float(m.get("puxar_o_ar", 0.85)), respiracao())

static func alcance(a: Dictionary, foco: String) -> float: # quanto do achado se ouve em cada lugar
	if foco in a.get("irradia", []):
		return float(a.get("focos", {}).get(foco, 0.6))
	return float(a.get("focos", {}).get(foco, 0.0))

func _chega(mapa: Callable) -> float:
	var v := 0.0
	for f: String in pesos:
		v += float(pesos[f]) * float(mapa.call(f))
	return v

# ---------- as batidas
func _nova_batida() -> void:
	var intervalo := 60.0 / fc
	var ritmo: String = dados.get("ritmo", "regular")
	var forca := 1.0
	if ritmo.begins_with("irregular"):
		intervalo *= _sorte.randf_range(0.6, 1.4)
		forca = clampf(0.75 + 0.3 * _ultimo_intervalo, 0.8, 1.15) # quem teve mais tempo para encher bate mais forte
	elif ritmo == "adiantados": # de vez em quando uma batida vem antes da hora, e a seguinte demora
		if _adiantada:
			_adiantada = false
			forca = 0.8
			intervalo *= 1.45
		elif batidas.size() > 2 and _sorte.randf() < 0.2:
			_adiantada = true
			intervalo *= 0.58
	else:
		intervalo *= _sorte.randf_range(0.985, 1.015)
	# A sístole encurta menos que a diástole quando o coração acelera (regressão clássica de Weissler, arredondada).
	var sistole := minf(clampf(0.5 - 0.0021 * fc, 0.2, 0.4), intervalo * 0.6)
	var b1 := _proxima
	var b2 := b1 + int(sistole * T)
	var fim := b1 + int(intervalo * T)
	var falta := 1.0 - float(dados.get("pulso_no_punho", fc)) / fc # batidas que não chegam ao punho: as que tiveram pouco tempo para encher
	var chega := _ultimo_intervalo >= 0.6 + 0.8 * falta if ritmo.begins_with("irregular") else true
	batidas.append([b1, b2, fim, chega])
	if batidas.size() > 40:
		batidas.pop_front()
	_ultimo_intervalo = intervalo * fc / 60.0
	_proxima = fim
	_por(b1, "b1", "b1", {"forca": forca})
	var r := respiracao(b2)
	var racha := 0.0 # segundos entre os dois componentes da segunda bulha
	var dupla := {}
	for a: Dictionary in dados.get("achados", []):
		match a.tipo:
			"desdobramento":
				racha = {"puxar_o_ar": 0.052 * r, "soltar_o_ar": 0.05 * (1.0 - r), "sempre": 0.055}[a.get("quando", "puxar_o_ar")]
				dupla = a
			"bulha":
				if a.qual == "terceira":
					_por(b2 + int(T * minf(0.145, (intervalo - sistole) * 0.42)), "b3", "achado", a)
				else:
					_por(fim - int(T * minf(0.115, (intervalo - sistole) * 0.3)), "b4", "achado", a)
			"estalido": _por(b2 + int(T * 0.085), "estalo", "achado", a)
			"clique": _por(b1 + int(sistole * _clique() * T), "estalo", "achado", a)
			"sopro":
				if a.fase == "continuo":
					_sopro(a, b1 + int(sistole * 0.2 * T), fim - int(0.05 * T), a.timbre, b2)
				else:
					var de := b1 if a.fase == "sistole" else b2
					var dura := float(b2 - b1 if a.fase == "sistole" else fim - b2)
					var folga := int(T * (0.03 if a.fase == "sistole" else 0.02)) # a bulha não é coberta
					var inicio := _clique() if a.get("depois_do_clique", false) else float(a.inicio)
					_sopro(a, de + maxi(int(dura * inicio), folga), de + int(dura * float(a.fim)), a.timbre, de + int(dura * float(a.get("pico", a.inicio))))
			"atrito": # até três tempos: sístole, enchimento e contração do átrio
				var diastole := float(fim - b2)
				_sopro(a, b1 + int((b2 - b1) * 0.2), b2 - int((b2 - b1) * 0.15), "couro", b1 + (b2 - b1) / 2)
				_sopro(a, b2 + int(diastole * 0.1), b2 + int(diastole * 0.34), "couro", b2 + int(diastole * 0.2))
				_sopro(a, fim - int(diastole * 0.24), fim - int(diastole * 0.04), "couro", fim - int(diastole * 0.14))
	if dados.get("b2", {}).get("unica", false):
		racha = 0.0
	if racha > 0.012:
		_por(b2, "b2", "b2", {"forca": forca * 0.85})
		_por(b2 + int(racha * T), "b2", "dupla", dupla.merged({"forca": forca * 0.8}))
	else:
		_por(b2, "b2", "b2", {"forca": forca})

func _clique() -> float: # com o ventrículo mais vazio, o folheto passa do ponto mais cedo
	if manobra == "agachar":
		return 0.78
	return 0.28 if posicao in ["em_pe", "sentado"] or manobra == "valsalva" else 0.55

func _por(quando: int, qual: String, tipo: String, a: Dictionary) -> void:
	var s := som(qual)
	_eventos.append({"de": quando, "ate": quando + s.size(), "som": s, "tipo": tipo, "a": a})

func _sopro(a: Dictionary, de: int, ate: int, textura: String, pico: int) -> void:
	if ate > de:
		_eventos.append({"de": de, "ate": ate, "som": som(textura), "tipo": "sopro", "a": a, "pico": clampi(pico, de + 1, ate - 1), "volta": _sorte.randi() % 20000})

func _forca(e: Dictionary) -> float: # o que chega ao ouvido, sem contar a forma do sopro
	var a: Dictionary = e.a
	var volume := float(dados.get("volume", 1.0)) * _contato
	var filtro: Dictionary = PECAS[peca]
	var cheio := lerpf(1.05, 0.88, respiracao()) # o pulmão cheio afasta o coração
	match e.tipo:
		"b1": return 0.54 * a.forca * volume * cheio * float(dados.get("b1", {}).get("volume", 1.0)) * lerpf(filtro.media, 1.0, 0.6) * _chega(func(f: String) -> float: return B1[f]) * (1.2 if posicao == "lado_esquerdo" else 1.0)
		"b2": return 0.5 * a.forca * volume * cheio * float(dados.get("b2", {}).get("volume", 1.0)) * lerpf(filtro.aguda, 1.0, 0.5) * _chega(func(f: String) -> float: return B2[f])
		"dupla": return 0.46 * a.forca * volume * lerpf(filtro.aguda, 1.0, 0.5) * _chega(func(f: String) -> float: return alcance(a, f))
	var base := 0.0
	match a.tipo:
		"bulha": base = 0.42
		"estalido", "clique": base = 0.34
		"sopro": base = GRAU[clampi(int(a.get("grau", 2)), 0, 6)] * (0.62 if a.forma == "reto" else 1.0) # o mesmo grau, espalhado pela fase inteira
		"atrito": base = 0.7
	return base * volume * float(filtro[a.get("altura", "media")]) * efeito(a) * _chega(func(f: String) -> float: return alcance(a, f))

static func _forma(e: Dictionary, em: int) -> float: # o desenho do sopro no tempo
	var beira: float = minf(1.0, minf(em - e.de, e.ate - em) / (T * 0.012))
	if beira <= 0.0:
		return 0.0
	match e.a.get("forma", "cresce_diminui"):
		"reto": return beira
		"diminui": return beira * pow(1.0 - float(em - e.de) / (e.ate - e.de), 0.8)
		"cresce": return beira * pow(float(em - e.de) / (e.ate - e.de), 1.2)
	var d: float = float(em - e.de) / (e.pico - e.de) if em < e.pico else float(e.ate - em) / (e.ate - e.pico)
	return beira * pow(clampf(d, 0.0, 1.0), 1.1) * 1.25

# ---------- a saída
func amostras(n: int) -> PackedFloat32Array:
	var x := PackedFloat32Array()
	x.resize(n)
	if manobra != "":
		na_manobra += float(n) / T
		if na_manobra > float(FOLEGO[manobra]):
			fazer("")
	while _proxima < agora + n + T / 2:
		_nova_batida()
	_contato = move_toward(_contato, 1.0 if pesos else 0.0, float(n) / T * 7.0)
	var ate := agora + n
	var ficam := []
	for e: Dictionary in _eventos:
		if e.ate <= agora:
			continue
		ficam.append(e)
		if e.de >= ate:
			continue
		var a := maxi(e.de, agora)
		var b := mini(e.ate, ate)
		var fim := _forca(e)
		var g: float = e.get("volume", fim) # de onde o pedaço anterior parou, para não dar degrau quando o estetoscópio anda
		e.volume = fim
		var s: PackedFloat32Array = e.som
		if e.has("pico"):
			var g0 := g * _forma(e, a)
			var passo := (fim * _forma(e, b) - g0) / maxi(b - a, 1)
			var tam := s.size()
			var k: int = (a - e.de + e.volta) % tam
			for i in range(a - agora, b - agora):
				x[i] += s[k] * g0
				g0 += passo
				k += 1
				if k == tam:
					k = 0
		elif maxf(g, fim) > 0.002:
			var k: int = a - e.de
			var passo := (fim - g) / maxi(b - a, 1)
			for i in range(a - agora, b - agora):
				x[i] += s[k] * g
				g += passo
				k += 1
	_eventos = ficam
	_respirar(x)
	agora = ate
	ouvido = 0.0
	for v in x:
		ouvido = maxf(ouvido, absf(v))
	return x

func _respirar(x: PackedFloat32Array) -> void: # o ar que entra e sai, ao longe; some quando a pessoa prende a respiração
	if _contato <= 0.0 or prende_o_ar():
		return
	var f := fposmod(agora / (T * RESPIRO), 1.0)
	var g := 0.05 * _contato * (sin(PI * f / 0.4) if f < 0.4 else 0.5 * sin(PI * (f - 0.4) / 0.35) if f < 0.75 else 0.0)
	var s := som("ar")
	var tam := s.size()
	for i in x.size():
		x[i] += s[_ar] * g
		_ar = (_ar + 1) % tam

func pulso(em: int, punho := false) -> float: # de 0 a 1, o que o dedo sente neste instante
	for b: Array in batidas:
		if punho and not b[3]:
			continue
		var t := float(em - b[0]) / T - (0.11 if punho else 0.03)
		var jeito: String = dados.get("pulso", "normal")
		var sobe := 0.16 if jeito.contains("lento") else 0.03 if jeito.contains("rápido") else 0.06
		var dura := sobe + (0.24 if jeito.contains("lento") else 0.14)
		if t > 0.0 and t < dura:
			return (0.45 if jeito.contains("fraco") else 1.0) * (t / sobe if t < sobe else 1.0 - (t - sobe) / (dura - sobe))
	return 0.0
