class_name Pessoa
extends Node3D
# Quem está na UBS, em desenho de corpo inteiro: de frente, de lado ou de costas, conforme de onde se olha.
# O jeito de andar vem do caso (campo "andar") e é informação da consulta: o jogo mostra e não comenta.

signal chegou

const PASSO := 1.3 # metros por segundo de quem anda bem
const ESCALA := 2.0 * Sala.DIST * tan(deg_to_rad(Sala.FOV / 2.0)) / 180.0 # a mesma do consultório
enum {PARADA, LEVANTA, TONTEIA, ANDA, DESCANSA, SENTA}

var id := ""
var jeito := {}
var expressao := "neutro"
var fazendo := PARADA
var sentada := 0.0
var atraso := 0.0
var esperando := false # parada no meio do caminho, até o carro ou o médico sair da frente
var paradas := 0 # vezes em que parou para respirar
var desenho: Sprite3D
var _passo := {} # a caminhada desenhada para o jeito desta pessoa
var _rota := PackedVector3Array()
var _assento := Transform3D() # onde vai sentar, se for sentar
var _senta_no_fim := false
var _de := Vector3.ZERO
var _tempo := 0.0
var _vida := 0.0
var _fase := 0.0 # voltas da caminhada: em cada uma, os dois pés dão um passo
var _desde_a_parada := 0.0
var _desvio := Vector3.ZERO

static func de_pe(caso: Dictionary) -> bool: # quem veio com alguém costuma deixar a cadeira para quem responde; há quem responda por si e fique com ela
	return caso.has("acompanhante") and not caso.get("senta", false)

func _init(caso: Dictionary) -> void:
	id = caso.id
	jeito = caso.get("andar", {})
	expressao = caso.falas[0][0] if caso.has("falas") else "neutro"
	_passo = Corpo.caminhada(id, jeito)
	desenho = Corpo.folha(id, caso.get("altura", 1.0))
	add_child(desenho)
	add_child(Corpo.sombra())
	_vida = randf() * 5.0

func sentar_ja(onde: Transform3D) -> void:
	transform = onde
	sentada = 1.0
	fazendo = PARADA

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
	if esperando:
		return
	_tempo += delta
	match fazendo:
		LEVANTA:
			var t := clampf(_tempo / float(jeito.get("levanta", 0.6)), 0.0, 1.0)
			sentada = 1.0 - smoothstep(0.0, 1.0, t)
			position = _de.lerp(_rota[0], smoothstep(0.2, 1.0, t))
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
			if t >= 1.0:
				sentar_ja(_assento)
				chegou.emit()

func _mudar(para: int) -> void:
	fazendo = para
	_tempo = 0.0

func _andar(delta: float) -> void:
	if _rota.is_empty():
		_de = position
		_mudar(SENTA if _senta_no_fim else PARADA)
		if not _senta_no_fim:
			chegou.emit()
		return
	var vel: float = PASSO * jeito.get("vel", 1.0)
	var manca: float = jeito.get("manca", 0.0)
	# A segunda metade da volta é a da perna que dói: quem manca passa depressa por ela e se demora na outra.
	var na_dor := fposmod(_fase, 1.0) >= 0.5
	var anda := vel * delta * lerpf(1.0, 1.35 if na_dor else 0.8, manca)
	_fase += anda / float(_passo.volta) # o pé que está no chão não escorrega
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
		_mudar(DESCANSA)

# ---------- o que se vê
func mostrar(cam: Camera3D) -> void:
	var olhar := (cam.global_position - global_position) * Vector3(1, 0, 1)
	var frente := global_transform.basis.z
	var angulo := rad_to_deg(frente.angle_to(olhar.normalized()))
	var vista := "costas" if angulo > 125.0 else "lado" if angulo > 50.0 else "frente"
	desenho.flip_h = vista == "lado" and frente.dot(cam.global_transform.basis.x) < 0.0
	var respira := fmod(_vida, 1.1 if fazendo == DESCANSA else 3.2) > (0.55 if fazendo == DESCANSA else 1.6)
	var pisca := fmod(_vida, 3.6) > 3.45
	var linha := 0
	var coluna := 0
	if fazendo == ANDA and not esperando:
		linha = int(_passo.linha) + (0 if vista == "frente" else 1 if vista == "costas" else 2)
		coluna = int(fposmod(_fase, 1.0) * 8.0 + 0.5) % 8
		if desenho.flip_h: # do outro lado, a perna de cá é a esquerda
			if _passo.manca > 0.0:
				linha += 1
			else:
				coluna = (coluna + 4) % 8
	elif sentada > 0.8:
		linha = Corpo.Linha.SENTADO_RESPIRA if respira else Corpo.Linha.SENTADO
		coluna = Corpo.SENTADO[vista]
		if vista == "frente":
			coluna = Corpo.PISCAR if pisca and expressao == "neutro" else Corpo.EXPRESSAO[expressao]
	elif sentada > 0.05:
		var quanto := 0 if sentada > 0.55 else 1 if sentada > 0.25 else 2
		linha = Corpo.Linha.LEVANTA_DE_COSTAS if vista == "costas" else Corpo.Linha.LEVANTA
		coluna = quanto + (3 if vista == "lado" else 0)
	else:
		linha = Corpo.Linha.EM_PE_RESPIRA if respira else Corpo.Linha.EM_PE
		coluna = (Corpo.DESCANSA if fazendo == DESCANSA else Corpo.EM_PE)[vista]
		if vista == "frente" and fazendo == TONTEIA:
			coluna = Corpo.OLHOS_FECHADOS
		elif vista == "frente" and (fazendo == PARADA or esperando) and pisca:
			linha = Corpo.Linha.SENTADO
			coluna = Corpo.PISCA_EM_PE
	desenho.frame = linha * Corpo.COLUNAS + coluna
	var tomba := sin(_vida * 2.6) * 0.045 if fazendo == TONTEIA or jeito.get("bambeia", false) else 0.0
	var onde := global_position
	if jeito.get("treme", false):
		onde += cam.global_transform.basis.x * (int(_vida * 22.0) % 2) * ESCALA * 1.5
	# Sentada de frente, passa à frente do assento. De costas, o encosto é que fica na frente.
	Corpo.virar(desenho, onde, cam.global_position, 0.3 * sentada if vista == "frente" else 0.02, tomba)
