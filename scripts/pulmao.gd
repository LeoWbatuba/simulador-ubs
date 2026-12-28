class_name Pulmao
extends RefCounted
# O ar que entra e sai de uma pessoa, a batida do dedo e a voz que atravessa o peito, em cada ponto do tórax.
# O que se ouve depende de onde está o estetoscópio e do que a pessoa faz: respirar fundo, soprar com força, tossir ou falar.
# Nada aqui dá nome ao achado. Os sons são sintéticos (ferramentas/sons_do_pulmao.py) e ainda não foram conferidos por quem ausculta.

const T := Coracao.T
const PASTA := "pulmao"
const NORMAL := {"murmurio": 1.0, "respiracao": "vesicular", "expiracao": 1.0, "percussao": "claro", "fremito": 1.0, "sons": [], "voz": "abafada", "manobras": {}}
const COSTAS := ["apice_costas_esquerdo", "apice_costas_direito", "meio_costas_esquerdo", "meio_costas_direito", "base_costas_esquerdo", "base_costas_direito"]
const FRENTE := ["alto_frente_direito", "alto_frente_esquerdo", "lado_direito", "lado_esquerdo", "pescoco"]
const PUXA := 1.5 # segundos com o ar entrando, na respiração funda
const SOLTA := 1.7
const TOSSIU := 25.0 # segundos em que a secreção fica fora do lugar
const CANSA := 13 # respirações fundas seguidas até dar tontura
const TONTURA := 14.0

var pontos := {} # ponto: o que há ali
var pesos := {} # ponto: quanto dele chega aqui. Vazio, o estetoscópio está no ar
var fundo := false # respirando fundo, pela boca
var agora := 0 # em amostras
var ouvido := 0.0
var ciclos: Array = [] # [começo, fim da entrada, fim da saída, fim da pausa, funda, soprada], em amostras
var tonta := 0.0 # segundos até poder respirar fundo de novo
var falando := 0.0 # segundos que faltam do trinta e três
var _voz := "mulher"
var _solta := 1.0 # quantas vezes a saída do ar demora mais
var _contato := 0.0
var _soprar := false
var _tossir := false
var _tossiu := 0.0
var _fundas := 0
var _eventos: Array = [] # {de, som, ponto, forca}: sem ponto, ouve-se de qualquer lugar
var batida := Batida.new()
var _volumes := {} # textura: o volume no fim do último pedaço, para o som não dar degrau quando o estetoscópio anda
var _sorte := RandomNumberGenerator.new()

func _init(torax: Array, voz: String, semente := 0) -> void:
	_voz = voz
	_sorte.seed = semente
	for p: String in COSTAS + FRENTE:
		pontos[p] = NORMAL
	pontos.pescoco = NORMAL.merged({"respiracao": "bronquica"}, true) # no pescoço, o normal é soprado
	for a: Dictionary in torax:
		pontos[a.ponto] = pontos[a.ponto].merged(a, true)
		_solta = maxf(_solta, float(a.get("expiracao", 1.0)))
	_novo_ciclo(0)

# ---------- o corpo
func _novo_ciclo(de: int) -> void:
	var funda := fundo and tonta <= 0.0 or _soprar
	var puxa := PUXA if funda else 1.2
	var solta := (SOLTA if funda else 1.4) * _solta * (0.75 if _soprar else 1.0)
	var i := de + int(puxa * T)
	var o := i + int(solta * T)
	ciclos.append([de, i, o, o + int((0.35 if funda else 0.8) * T), funda, _soprar])
	if ciclos.size() > 12:
		ciclos.pop_front()
	_fundas = _fundas + 1 if funda else 0
	if _fundas > CANSA:
		_fundas = 0
		tonta = TONTURA
	_soprar = false
	for p: String in pontos: # os estalos desta respiração
		for s: Dictionary in pontos[p].sons:
			if not s.tipo.begins_with("estalos"):
				continue
			var fino: bool = s.tipo == "estalos_finos"
			var quantos := (11.0 if fino else 7.0) * float(s.get("quantidade", 1.0)) * (1.0 if funda else 0.5)
			if not fino and _tossiu > 0.0:
				quantos *= 0.2
			for k in roundi(quantos):
				var onde := lerpf(s.inicio, s.fim, sqrt(_sorte.randf()) if fino else _sorte.randf())
				_eventos.append({"de": de + int(onde * puxa * T), "som": "fino" if fino else "grosso", "ponto": p, "forca": _sorte.randf_range(0.5, 1.0) * (0.95 if funda else 0.5)})

func ciclo(em := -1) -> Array:
	var t := agora if em < 0 else em
	for k in range(ciclos.size() - 1, -1, -1):
		if ciclos[k][0] <= t:
			return ciclos[k]
	return ciclos[0]

func respiracao(em := -1) -> float: # 0 sem ar, 1 peito cheio
	var t := agora if em < 0 else em
	var c := ciclo(t)
	var cheio := 1.0 if c[4] else 0.55
	if t < c[1]:
		return cheio * smoothstep(0.0, 1.0, float(t - c[0]) / (c[1] - c[0]))
	return cheio * (1.0 - smoothstep(0.0, 1.0, float(t - c[1]) / (c[2] - c[1])))

func soprar() -> void: # a próxima respiração sai com força
	_soprar = true

func tossir() -> void:
	if not _tossir and _tossiu < TOSSIU - 1.5:
		_tossir = true

func falar() -> void: # trinta e três
	if falando <= 0.0:
		falando = 0.95
		_eventos.append({"de": agora + int(0.05 * T), "som": "", "ponto": "", "forca": 1.0})

func bater(tipo: String, no_ritmo := false) -> void: # um golpe
	batida.golpe(Coracao.som(tipo, PASTA), 0.8, agora, no_ritmo)

func tremor(onde: Dictionary) -> float: # o que a mão sente enquanto a pessoa fala; 1 é o normal
	var v := 0.0
	for p: String in onde:
		v += float(onde[p]) * float(pontos[p].fremito)
	return v if falando > 0.0 and falando < 0.9 else 0.0

# ---------- o que chega
func _passa(em: int, textura: String) -> float: # quanto de cada textura se ouve neste instante
	if pesos.is_empty() or falando > 0.0 or _tossiu > TOSSIU - 0.95: # quem fala ou tosse não respira
		return 0.0
	var c := ciclo(em)
	var entra: bool = em < c[1]
	if em >= c[2]:
		return 0.0
	var u: float = float(em - c[0]) / (c[1] - c[0]) if entra else float(em - c[1]) / (c[2] - c[1])
	var onda := pow(sin(PI * u), 0.7)
	var v := 0.0
	for p: String in pesos:
		var a: Dictionary = pontos[p]
		var g := 0.0
		match textura:
			"vesicular":
				if a.respiracao == "vesicular": # entra macio; a saída é curta e fraca, a não ser que demore
					g = float(a.murmurio) * (onda if entra else (0.45 * sin(PI * minf(u / 0.45, 1.0)) if a.expiracao < 1.3 else 0.5 * onda))
			"bronquico":
				if a.respiracao == "bronquica": # os dois tempos iguais, com um silêncio entre eles
					g = float(a.murmurio) * 0.8 * pow(sin(PI * clampf(u * 1.12 - 0.06, 0.0, 1.0)), 0.5) * (0.85 if entra else 1.0)
			_:
				for s: Dictionary in a.sons:
					if s.tipo == textura and (s.fase == "inspiracao") == entra:
						var de := float(s.get("inicio", 0.0))
						var ate := float(s.get("fim", 1.0))
						if u >= de and u <= ate:
							g = 0.75 * float(s.get("volume", 1.0)) * minf(1.0, minf(u - de, ate - u) * 9.0) * (float(a.manobras.get("soprar_com_forca", 1.25)) if c[5] else 1.0)
		v += float(pesos[p]) * g
	return v * (1.25 if c[5] else 1.0 if c[4] else 0.34)

func amostras(n: int) -> PackedFloat32Array:
	var x := PackedFloat32Array()
	x.resize(n)
	var passou := float(n) / T
	tonta = maxf(tonta - passou, 0.0)
	_tossiu = maxf(_tossiu - passou, 0.0)
	falando = maxf(falando - passou, 0.0)
	if _tossir:
		_tossir = false
		_tossiu = TOSSIU
		_eventos.append({"de": agora, "som": "tosse", "ponto": "", "forca": 0.7})
	while ciclos[-1][3] < agora + n + T / 4:
		_novo_ciclo(ciclos[-1][3])
	_contato = move_toward(_contato, 1.0 if pesos else 0.0, passou * 7.0)
	for textura: String in ["vesicular", "bronquico", "sibilos", "estridor", "roncos"]:
		var g: float = _volumes.get(textura, 0.0)
		var fim := _passa(agora + n, textura) * _contato * 0.95
		var passo := (fim - g) / n
		_volumes[textura] = fim
		if g < 0.0005 and fim < 0.0005:
			continue
		var s := Coracao.som(textura, PASTA)
		var tam := s.size()
		var k: int = agora % tam
		for i in n:
			x[i] += s[k] * g
			g += passo
			k += 1
			if k == tam:
				k = 0
	var ficam := []
	for e: Dictionary in _eventos:
		if e.som == "" and pesos: # a voz, do jeito que cada lugar a deixa passar
			var forte: String = pesos.keys()[0]
			for p: String in pesos:
				if pesos[p] > pesos[forte]:
					forte = p
			var a: Dictionary = pontos[forte]
			e.som = "%s_%s" % [_voz, "cabra" if a.voz == "egofonia" else "clara" if a.respiracao == "bronquica" else "abafada"]
			e.forca = clampf(float(a.fremito), 0.0, 1.5) * 0.7
		elif e.som == "":
			e.som = _voz + "_livre"
			e.forca = 0.5
		var s := Coracao.som(e.som, PASTA)
		if e.de + s.size() <= agora:
			continue
		ficam.append(e)
		var g: float = e.forca * (1.0 if e.ponto == "" else float(pesos.get(e.ponto, 0.0)) * _contato)
		if e.de >= agora + n or g < 0.002:
			continue
		var de := maxi(e.de, agora)
		var k: int = de - e.de
		for i in range(de - agora, mini(n, e.de + s.size() - agora)):
			x[i] += s[k] * g
			k += 1
	_eventos = ficam
	batida.somar(x, agora)
	agora += n
	ouvido = 0.0
	for v in x:
		ouvido = maxf(ouvido, absf(v))
	return x
