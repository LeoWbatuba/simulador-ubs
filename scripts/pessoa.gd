class_name Pessoa
extends Node3D
# Quem está na UBS. O tronco é desenho (frente, lado ou costas, conforme de onde se olha) e as pernas têm volume.
# O jeito de andar vem do caso (campo "andar") e é informação da consulta: o jogo mostra e não comenta.

signal chegou

const PASSO := 1.3 # metros por segundo de quem anda bem
const ESCALA := 2.0 * Sala.DIST * tan(deg_to_rad(Sala.FOV / 2.0)) / 180.0 # a mesma do consultório
const FRENTE := [0, 1, 2]
const COSTAS := [3, 4, 5]
const LADO := [6, 7, 8]
const LADO_SENTADO := 9
const COSTAS_SENTADO := 10
enum {PARADA, LEVANTA, TONTEIA, ANDA, DESCANSA, SENTA}

var id := ""
var jeito := {}
var expressao := "neutro"
var fazendo := PARADA
var sentada := 0.0
var atraso := 0.0
var paradas := 0 # vezes em que parou para respirar
var tronco: Sprite3D
var pernas: Corpo.Pernas
var _retrato: Texture2D
var _corpo: Texture2D
var _rota := PackedVector3Array()
var _assento := Transform3D() # onde vai sentar, se for sentar
var _senta_no_fim := false
var _de := Vector3.ZERO
var _tempo := 0.0
var _vida := 0.0
var _fase := 0.0
var _desde_a_parada := 0.0
var _desvio := Vector3.ZERO

func _init(caso: Dictionary) -> void:
	id = caso.id
	jeito = caso.get("andar", {})
	expressao = caso.falas[0][0] if caso.has("falas") else "neutro"
	_retrato = load(caso.retrato) if caso.has("retrato") else null
	_corpo = load("res://arte/corpos/%s.png" % id)
	pernas = Corpo.Pernas.new(caso.aparencia)
	add_child(pernas)
	tronco = Sprite3D.new()
	tronco.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	tronco.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	tronco.pixel_size = ESCALA
	add_child(tronco)
	_vida = randf() * 5.0

func sentar_ja(onde: Transform3D) -> void:
	transform = onde
	sentada = 1.0
	fazendo = PARADA
	pernas.sentar(1.0)

func ir(rota: PackedVector3Array, assento: Variant = null) -> void:
	_rota = rota
	_senta_no_fim = assento != null
	if _senta_no_fim:
		_assento = assento
	_de = position
	_tempo = 0.0
	fazendo = LEVANTA if sentada > 0.0 else ANDA

func falta() -> float:
	var soma := 0.0
	var antes := position
	for p in _rota:
		soma += antes.distance_to(p)
		antes = p
	return soma

func passar(delta: float) -> void:
	if atraso > 0.0:
		atraso -= delta
		return
	_vida += delta
	_tempo += delta
	match fazendo:
		LEVANTA:
			var t := clampf(_tempo / float(jeito.get("levanta", 0.6)), 0.0, 1.0)
			sentada = 1.0 - smoothstep(0.0, 1.0, t)
			position = _de.lerp(_rota[0], smoothstep(0.2, 1.0, t))
			pernas.sentar(sentada)
			if t >= 1.0:
				_rota.remove_at(0)
				_mudar(TONTEIA)
		TONTEIA: # de pé, esperando a tontura passar antes do primeiro passo
			if _tempo >= jeito.get("tonteia", 0.0):
				_mudar(ANDA)
		DESCANSA:
			if _tempo >= 1.8:
				_mudar(ANDA)
		ANDA: _andar(delta)
		SENTA:
			var t := clampf(_tempo / float(jeito.get("levanta", 0.6)), 0.0, 1.0)
			sentada = smoothstep(0.0, 1.0, t)
			position = _de.lerp(_assento.origin, smoothstep(0.0, 0.8, t))
			rotation.y = lerp_angle(rotation.y, _assento.basis.get_euler().y, minf(delta * 9.0, 1.0))
			pernas.sentar(sentada)
			if t >= 1.0:
				sentar_ja(_assento)
				chegou.emit()

func _mudar(para: int) -> void:
	fazendo = para
	_tempo = 0.0

func _andar(delta: float) -> void:
	if _rota.is_empty():
		pernas.passada(0.0, 0.0)
		_de = position
		_mudar(SENTA if _senta_no_fim else PARADA)
		if not _senta_no_fim:
			chegou.emit()
		return
	var vel: float = PASSO * jeito.get("vel", 1.0)
	var manca: float = jeito.get("manca", 0.0)
	# Quem manca fica pouco tempo sobre a perna que dói e se demora na outra.
	var na_dor := sin(_fase) < 0.0
	var ritmo := lerpf(1.0, 1.55 if na_dor else 0.7, manca)
	var anda := vel * delta * lerpf(1.0, 1.25 if na_dor else 0.8, manca)
	_fase += anda * ritmo / lerpf(1.0, 0.75, manca) * TAU / 1.25
	pernas.passada(_fase, deg_to_rad(lerpf(15.0, 27.0, clampf(vel / PASSO, 0.0, 1.0))), manca)
	var alvo := _rota[0]
	var d := alvo - position
	if d.length() > 0.02:
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(delta * 7.0, 1.0))
	position = position.move_toward(alvo, anda)
	if position.distance_to(alvo) < 0.02:
		_rota.remove_at(0)
	_desde_a_parada += anda
	var folego: float = jeito.get("folego", 0.0)
	if folego > 0.0 and _desde_a_parada > folego and falta() > 1.0:
		_desde_a_parada = 0.0
		paradas += 1
		pernas.passada(0.0, 0.0)
		_mudar(DESCANSA)

# ---------- o que se vê
func mostrar(cam: Camera3D) -> void:
	var olhar := cam.global_position - global_position
	olhar.y = 0.0
	var frente := global_transform.basis.z
	var angulo := rad_to_deg(frente.angle_to(olhar.normalized()))
	var direita := cam.global_transform.basis.x
	var de_costas := angulo > 125.0
	var de_lado := angulo > 50.0 and not de_costas
	var pose := 0 if fazendo != ANDA or absf(sin(_fase)) < 0.4 else 1 if sin(_fase) > 0.0 else 2
	var no_colo := sentada > 0.6
	var altura := lerpf(Corpo.Pernas.DE_PE, 0.486, sentada)
	var usa_retrato: bool = no_colo and not de_costas and not de_lado and _retrato != null
	tronco.texture = _retrato if usa_retrato else _corpo
	tronco.hframes = 5 if usa_retrato else 11
	if usa_retrato:
		var pisca := expressao == "neutro" and fmod(_vida, 3.6) > 3.45
		tronco.frame = Sala.PISCAR if pisca else Sala.QUADRO[expressao]
	elif de_lado:
		tronco.frame = LADO_SENTADO if no_colo else LADO[pose]
	elif de_costas:
		tronco.frame = COSTAS_SENTADO if no_colo else COSTAS[pose]
	else:
		tronco.frame = FRENTE[pose]
	tronco.flip_h = de_lado and frente.dot(direita) < 0.0
	# A barra da roupa fica na altura do quadril: é o ponto 131 do desenho em pé e o 132 do retrato.
	var meio := (66.0 if usa_retrato else 57.0) * ESCALA
	var respira := fmod(_vida, 1.1 if fazendo == DESCANSA else 3.2)
	var sobe := ESCALA if respira > (0.55 if fazendo == DESCANSA else 1.6) else 0.0
	var gira := atan2(olhar.x, olhar.z) - rotation.y
	var tomba := 0.0
	var desvio := Vector3.ZERO
	if fazendo == ANDA:
		desvio.y = absf(cos(_fase)) * 0.018
		var manca: float = jeito.get("manca", 0.0)
		if manca > 0.0:
			desvio.y -= maxf(-sin(_fase), 0.0) * 0.045 * manca
			tomba = sin(_fase) * 0.06 * manca
	if fazendo == TONTEIA or jeito.get("bambeia", false):
		tomba += sin(_vida * 2.6) * 0.045
	if jeito.get("treme", false):
		desvio.x += (int(_vida * 22.0) % 2) * ESCALA * 1.5
	tronco.rotation = Vector3(0, gira, tomba)
	# Um pouco à frente das pernas, para a roupa cobrir o quadril.
	tronco.position = Vector3(0, altura + meio + sobe, 0) + desvio + Vector3(sin(gira), 0, cos(gira)) * (0.1 * (1.0 - sentada))

func camada(qual: int) -> void: # quais luzes alcançam as pernas
	for m: MeshInstance3D in pernas.find_children("*", "MeshInstance3D", true, false):
		m.layers = qual
