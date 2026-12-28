class_name Barriga
extends RefCounted
# O que há embaixo da mão em cada ponto da barriga: o que a batida responde, o que dói, o que endurece e os roncos do intestino.
# Quem diz onde está cada coisa é o corpo, em pontos do desenho: o fígado embaixo das costelas direitas, o estômago com ar à esquerda, o líquido solto sempre no lugar mais baixo.
# Nada aqui dá nome ao achado. Os sons são sintéticos (ferramentas/sons_da_barriga.py) e ainda não foram conferidos por quem examina.

const T := Coracao.T
const PASTA := "barriga"
const NORMAL := {"percussao": "timpanico", "dor": 0, "defesa": false, "dor_ao_percutir": false, "massa": false, "interrompe_a_inspiracao": false, "sente": ""}
const GERAL := {"forma": "plana", "liquido": 0.0, "ruidos": "presentes", "figado_cm": 9.0, "cicatrizes": []}
const CX := 118.0
const XIFOIDE := 62.0
const PUBIS := 206.0
const REGIOES := {"hipocondrio_direito": Vector2(74, 112), "epigastrio": Vector2(118, 96), "hipocondrio_esquerdo": Vector2(162, 112), "flanco_direito": Vector2(62, 144), "mesogastrio": Vector2(118, 146), "flanco_esquerdo": Vector2(174, 144),
	"fossa_iliaca_direita": Vector2(72, 180), "hipogastrio": Vector2(118, 188), "fossa_iliaca_esquerda": Vector2(164, 180)}
const TRAUBE := Vector2(168, 80) # embaixo das costelas esquerdas, onde o estômago guarda ar
const LOMBARES := {"lombar_esquerdo": Vector2(72, 122), "lombar_direito": Vector2(164, 122)} # de costas, o esquerdo dela fica à sua esquerda
const PERTO := 25.0
const ENTRE_RONCOS := {"presentes": 3.2, "aumentados": 0.9, "agudos": 1.6, "ausentes": INF} # segundos, em média
const CALMA := 2.0 # segundos parado até começar a ouvir
const MEXIDA := 25.0 # segundos em que o intestino fica agitado depois da mão

var pontos := {}
var geral := {}
var figado_abaixo := 0.0 # cm além da costela
var por_cm := 5.5 # pontos do desenho em cada centímetro
var meia := 78.0 # da linha do meio até o lado
var agora := 0 # em amostras
var ouvindo := false # o estetoscópio encostado
var de_lado := 0.0 # 0 deitada de costas; 1 sobre o lado esquerdo, com o líquido já assentado
var preso := false # a respiração parou no meio
var agitada := 0.0
var batida := Batida.new()
var _parado := 0.0
var _proximo := 0
var _eventos: Array = [] # {de, som, pasta, forca}
var _ciclos: Array = [] # [começo, dura, quanto enche], em amostras
var _funda := false
var _presa_em := 0.0
var _sorte := RandomNumberGenerator.new()

func _init(abdome: Array, tipo := "mulher", semente := 0) -> void:
	_sorte.seed = semente
	geral = GERAL.duplicate(true)
	for p: String in REGIOES.keys() + ["traube"] + LOMBARES.keys():
		pontos[p] = NORMAL
	for a: Dictionary in abdome:
		if a.ponto == "geral":
			geral.merge(a, true)
		else:
			pontos[a.ponto] = pontos[a.ponto].merged(a, true)
			figado_abaixo = maxf(figado_abaixo, float(a.get("figado_abaixo_cm", 0)))
	if tipo == "crianca":
		por_cm = 7.0
		meia = 66.0
		if geral.figado_cm == GERAL.figado_cm:
			geral.figado_cm = 7.0
	elif tipo == "homem":
		meia = 82.0
	_ciclos.append([0, 4 * T, 0.4])

# ---------- a respiração
func respirar_fundo() -> void: # a próxima
	_funda = true

func funda() -> bool:
	return _ciclo(agora)[2] > 0.5

func _ciclo(em: int) -> Array:
	for k in range(_ciclos.size() - 1, -1, -1):
		if _ciclos[k][0] <= em:
			return _ciclos[k]
	return _ciclos[0]

func respiracao(em := -1) -> float: # 0 vazio, 1 cheio
	var t := agora if em < 0 else em
	if preso:
		return _presa_em
	var c := _ciclo(t)
	var u: float = float(t - c[0]) / c[1]
	return c[2] * (smoothstep(0.0, 0.42, u) if u < 0.42 else 1.0 - smoothstep(0.42, 0.85, u))

func prender() -> void: # doeu, e o ar parou onde estava
	if not preso:
		_presa_em = respiracao()
		preso = true

func soltar_o_ar() -> void:
	if preso:
		preso = false
		_ciclos.append([agora, 4 * T, 0.4])

# ---------- o que a mão encontra
static func rebordo(x: float) -> float: # onde acaba a costela
	return XIFOIDE + 0.83 * absf(x - CX)

func figado(x: float) -> Vector2: # de onde até onde ele vai naquela linha; ao encher o peito, desce
	var desce := respiracao() * 1.6 * por_cm if funda() else 0.0
	var embaixo := rebordo(x) + figado_abaixo * por_cm + desce
	var alto: float = (float(geral.figado_cm) + figado_abaixo) * por_cm
	return Vector2(rebordo(x) + figado_abaixo * por_cm - alto * clampf(1.0 - maxf(x - CX + 16.0, 0.0) / 50.0, 0.0, 1.0), embaixo)

func regiao(p: Vector2) -> String: # a parte da barriga em que o ponto cai
	if p.x > CX + 26.0 and p.y < rebordo(p.x) - 3.0 and p.y > rebordo(p.x) - 52.0:
		return "traube"
	var melhor := ""
	var longe := 46.0
	for r: String in REGIOES:
		var d := p.distance_to(REGIOES[r])
		if d < longe:
			longe = d
			melhor = r
	return melhor

func lombar(p: Vector2) -> String:
	for l: String in LOMBARES:
		if p.distance_to(LOMBARES[l]) < 30.0:
			return l
	return ""

func molhado(p: Vector2) -> bool: # o líquido solto escorre para o lugar mais baixo
	var l := float(geral.liquido)
	if l <= 0.0 or p.y < 96.0:
		return false
	var borda := meia * (1.0 - 0.55 * l)
	var de_cima := lerpf(borda, meia * 1.4, de_lado) # o flanco que ficou para cima seca
	var de_baixo := lerpf(borda, maxf(meia - 1.9 * (meia - borda), 6.0), de_lado)
	return p.x < CX - de_cima or p.x > CX + de_baixo

func batida_em(p: Vector2) -> String:
	if p.y > PUBIS:
		return "submacico"
	var f := figado(p.x)
	if p.x < CX + 14.0 and p.y > f.x - 5.0 and p.y < f.y:
		return "submacico" if p.y < f.x + 4.0 else "macico"
	if p.y < rebordo(p.x):
		if p.x > CX + 26.0 and p.y > rebordo(p.x) - 52.0:
			return pontos.traube.percussao
		return "submacico" if absf(p.x - CX) < 12.0 or p.x > CX and p.x < CX + 44.0 and p.y < 52.0 else "claro"
	if molhado(p):
		return "macico"
	var r := regiao(p)
	if r == "" or pontos[r].percussao == "timpanico":
		return "timpanico"
	return pontos[r].percussao if p.distance_to(REGIOES[r]) < (36.0 if pontos[r].percussao == "timpanico_alto" else PERTO) else "timpanico"

func dor_em(r: String, fundo: bool) -> int: # apertando de leve, só dói o que dói bastante
	var d := int(pontos[r].dor) if r != "" else 0
	return d if fundo or d >= 2 else 0

func onde_doi() -> String: # o que a pessoa aponta
	var pior := ""
	for r: String in REGIOES.keys() + LOMBARES.keys():
		if int(pontos[r].dor) > (int(pontos[pior].dor) if pior else 0):
			pior = r
	return pior

# ---------- o que se ouve
func bater(p: Vector2, no_ritmo := false) -> String:
	var tipo := batida_em(p)
	batida.golpe(Coracao.som(tipo, "pulmao"), 0.85, agora, no_ritmo)
	mexer()
	return tipo

func socar() -> void:
	_eventos.append({"de": agora + int(0.12 * T), "som": "punho", "pasta": PASTA, "forca": 0.9})

func mexer() -> void:
	agitada = MEXIDA

func _roncar() -> void:
	var media: float = ENTRE_RONCOS[geral.ruidos] * (0.4 if agitada > 0.0 else 1.0)
	if media == INF:
		_proximo = agora + 10 * T
		return
	var som: String = "agudo_%d" % _sorte.randi_range(0, 2) if geral.ruidos == "agudos" else "ronco_%d" % _sorte.randi_range(0, 4)
	_eventos.append({"de": agora, "som": som, "pasta": PASTA, "forca": _sorte.randf_range(0.35, 0.9)})
	_proximo = agora + int(clampf(-log(1.0 - _sorte.randf() * 0.95), 0.25, 2.2) * media * T)

func amostras(n: int) -> PackedFloat32Array:
	var x := PackedFloat32Array()
	x.resize(n)
	var passou := float(n) / T
	agitada = maxf(agitada - passou, 0.0)
	_parado = _parado + passou if ouvindo else 0.0
	if ouvindo and _parado > CALMA and agora >= _proximo:
		_roncar()
	while _ciclos[-1][0] + _ciclos[-1][1] < agora + n + T / 4:
		var fim: int = _ciclos[-1][0] + _ciclos[-1][1]
		_ciclos.append([fim, int((5.0 if _funda else 4.0) * T), 1.0 if _funda else 0.4])
		_funda = false
		if _ciclos.size() > 10:
			_ciclos.pop_front()
	var ficam := []
	for e: Dictionary in _eventos:
		var s := Coracao.som(e.som, e.pasta)
		if e.de + s.size() <= agora or (e.pasta == PASTA and e.som != "punho" and not ouvindo): # tirou o estetoscópio
			continue
		ficam.append(e)
		if e.de >= agora + n:
			continue
		var de := maxi(e.de, agora)
		var k: int = de - e.de
		for i in range(de - agora, mini(n, e.de + s.size() - agora)):
			x[i] += s[k] * e.forca
			k += 1
	_eventos = ficam
	batida.somar(x, agora)
	agora += n
	return x
