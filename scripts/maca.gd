class_name Maca
extends Node3D
# A pessoa vai até a maca, a cortina se fecha enquanto ela troca a roupa pelo avental, e ela se deita com a cabeceira alta.
# Depois fica à disposição de quem examina, muda de posição quando pedem e, no fim, se veste e volta para a cadeira.
# Os desenhos de avental vêm de ferramentas/avental.py.

signal pronta # deitada, pode examinar
signal sentou # de volta à cadeira
signal tocou(som: String)
signal mudou(etapa: int)

const X := 1.66 # o meio do colchão
const QUADRIL := -0.12 # onde a cabeceira dobra
const CABECEIRA := -1.02 # de onde a cortina sai
const TRILHO := 2.1
const CORTINA := 1.12
const RECOLHIDA := 0.2
const CHEGADA := Vector3(1.12, 0, -1.2)
const AO_PE := Vector3(1.1, 0, -0.32) # de pé, ao lado do colchão
const BEIRA := Vector3(1.22, 0.31, -0.24) # sentada na beira, com os pés no ar
const DE_ONDE_SE_EXAMINA := Vector3(0.93, 1.5, 0.3)
const DE_FRENTE := Vector3(0.96, 1.4, 0.98) # um passo atrás, para ver inteiro quem se senta ou fica de pé
const ALTURA_DO_COLCHAO := 0.77
const SOBE := 30.0 # graus da cabeceira
const CABECEIRA_EM := {"reta": 3.0, "cabeceira_45": 45.0, "cabeceira_60": 60.0} # para ver as veias do pescoço
const SEM_FOLEGO := [11, 14] # quadros sem o par de quem respira
const QUASE_RETA := 12.0 # para o exame da barriga
const QUADRO := Vector2i(288, 200) # de quem está deitado
const NO_QUADRO := Vector2(150, 170) # o quadril, onde encosta no colchão
enum {VAI, FECHA, TROCA, ABRE, DEITA, EXAMINA, LEVANTA, FECHA_DE_NOVO, DESTROCA, ABRE_DE_NOVO, VOLTA}
enum Sentado {NEUTRO, PISCA, BAIXO, INCLINADO, EM_PE, EM_PE_PISCA, AGACHADO, DE_LADO, PELAS_COSTAS}
const DURA := {FECHA: 0.8, TROCA: 1.5, ABRE: 0.7, DEITA: 1.5, LEVANTA: 1.3, FECHA_DE_NOVO: 0.7, DESTROCA: 1.3, ABRE_DE_NOVO: 0.7}
const NO_COLCHAO := {"deitado": 0, "lado_esquerdo": 3, "de_costas": 6, "joelhos": 9, "cabeceira_45": 11, "reta": 12, "cabeceira_60": 14} # posição: o quadro. As outras são na beira ou em pé
const DEITANDO := [[0.35, "senta"], [0.6, 5], [0.85, 2], [INF, 0]] # segundos e quadro: na beira, com as pernas para cima, reclinando, deitada

var pessoa: Pessoa
var etapa := VAI
var posicao := "deitado"
var esforco := "" # a manobra em curso, para o desenho
var em_exame := false # com a tela da ausculta aberta, o olhar fica na pessoa
var _caso: Dictionary
var _de_avental: Sprite3D
var _deitada: Sprite3D
var _cabeceira: Node3D
var _cortina: MeshInstance3D
var _ida: PackedVector3Array
var _tempo := 0.0
var _vida := 0.0
var _mudou := 9.0 # segundos desde a última troca de posição
var _antes := "deitado"
var _escala := 1.0
var _em_pe := false # veio com alguém, que ficou com a cadeira

func _init(caso: Dictionary, ida: PackedVector3Array, cabeceira: Node3D, cortina: MeshInstance3D) -> void:
	_caso = caso
	if caso.has("nao_deita"): # fica na beira, sentado
		posicao = "sentado"
	_cabeceira = cabeceira
	_cortina = cortina
	_em_pe = Pessoa.de_pe(caso)
	_escala = caso.get("altura", 1.0)
	pessoa = Pessoa.new(caso)
	add_child(pessoa)
	if _em_pe:
		pessoa.position = Sala.JUNTO
	else:
		pessoa.sentar_ja(Transform3D(Basis(), Sala.ASSENTO))
	_ida = ida.duplicate()
	_ida.append(AO_PE)
	pessoa.ir(_ida.duplicate())
	pessoa.chegou.connect(_chegou)
	_de_avental = _folha("res://arte/maca/%s.png" % Ficha.desenho_de(caso), Vector2i(9, 2), Vector2(Corpo.QUADRO.x / 2.0, Corpo.CHAO), Corpo.QUADRO)
	_deitada = _folha("res://arte/maca/%s_deita.png" % Ficha.desenho_de(caso), Vector2i(3, 5), NO_QUADRO, QUADRO)
	_deitada.no_depth_test = true # a cabeça afunda no travesseiro sem sumir dentro dele

func _folha(caminho: String, partes: Vector2i, origem: Vector2, quadro: Vector2i) -> Sprite3D: # origem: o ponto do quadro que fica no lugar do nó
	var s := Sprite3D.new()
	s.texture = load(caminho)
	s.hframes = partes.x
	s.vframes = partes.y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.pixel_size = Pessoa.ESCALA * _escala
	s.offset = Vector2(quadro.x / 2.0 - origem.x, origem.y - quadro.y / 2.0)
	s.hide()
	add_child(s)
	return s

static func puxar(cortina: MeshInstance3D, quanto: float) -> void: # 0 recolhida, 1 fechada
	var largo := lerpf(RECOLHIDA, TRILHO, quanto)
	cortina.scale = Vector3(largo, 1, 1)
	cortina.position = Vector3(CORTINA, 2.19 - 0.93, CABECEIRA + largo / 2.0)

# ---------- o que a sala e o jogo perguntam
func mostrando() -> bool: # a câmera acompanha
	return etapa < EXAMINA

func examinando() -> bool:
	return etapa == EXAMINA

func olhar() -> Vector3:
	if etapa == VAI:
		return pessoa.position + Vector3(0, 1.0, 0)
	if etapa < DEITA:
		return Vector3(1.6, 1.0, -0.2)
	if posicao == "de_costas":
		return Vector3(1.6, 1.12, -0.06)
	if NO_COLCHAO.has(posicao):
		return Vector3(1.7, 0.92, -0.12)
	return Vector3(1.24, 0.7 if esforco == "agachar" else 0.97, -0.32)

func de_onde() -> Vector3: # onde fica quem examina
	return DE_ONDE_SE_EXAMINA if NO_COLCHAO.has(posicao) else DE_FRENTE

# ---------- o que se pede
func ficar(qual: String) -> void:
	if qual == posicao or etapa != EXAMINA:
		return
	_antes = posicao
	posicao = qual
	_mudou = 0.0
	tocou.emit("lencol")

func vestir() -> void: # pode levantar e se vestir
	if etapa == EXAMINA:
		esforco = ""
		posicao = "sentado"
		_ir_para(LEVANTA)

func deitar_ja() -> void: # sem a cena
	pessoa.hide()
	_ir_para(EXAMINA)
	_mudou = 9.0
	puxar(_cortina, 0.0)
	pronta.emit()

func desfazer() -> void:
	puxar(_cortina, 0.0)
	_cabeceira.rotation.x = 0.0

func _chegou() -> void:
	if etapa == VAI:
		_ir_para(FECHA)
		tocou.emit("cortina")
	else:
		sentou.emit()

func _ir_para(qual: int) -> void:
	etapa = qual
	_tempo = 0.0
	mudou.emit(qual)

func _process(delta: float) -> void:
	_tempo += delta
	_vida += delta
	_mudou += delta
	var t: float = clampf(_tempo / DURA.get(etapa, 1.0), 0.0, 1.0)
	if etapa in [VAI, VOLTA]:
		pessoa.passar(delta)
	match etapa:
		FECHA, FECHA_DE_NOVO: puxar(_cortina, smoothstep(0.0, 1.0, t))
		ABRE, ABRE_DE_NOVO: puxar(_cortina, 1.0 - smoothstep(0.0, 1.0, t))
		TROCA, DESTROCA: # alguém se mexe do outro lado do pano
			puxar(_cortina, 1.0 - 0.012 * absf(sin(_tempo * 9.0)))
			if t >= 0.5:
				pessoa.visible = etapa == DESTROCA
	if t >= 1.0 and DURA.has(etapa):
		_seguir()
	var alta := etapa in [DEITA, EXAMINA] and NO_COLCHAO.has(posicao)
	_cabeceira.rotation.x = move_toward(_cabeceira.rotation.x, deg_to_rad(_caso.get("cabeceira", QUASE_RETA) if posicao == "joelhos" else CABECEIRA_EM.get(posicao, SOBE)) if alta or etapa == EXAMINA else 0.0, delta * 0.9)
	_mostrar()

func _seguir() -> void:
	match etapa:
		FECHA_DE_NOVO:
			_ir_para(DESTROCA)
			tocou.emit("roupa")
		FECHA:
			_ir_para(TROCA)
			tocou.emit("roupa")
		TROCA, DESTROCA:
			_ir_para(ABRE if etapa == TROCA else ABRE_DE_NOVO)
			tocou.emit("cortina")
		ABRE when not _caso.has("nao_deita"):
			_ir_para(DEITA)
		ABRE, DEITA:
			_ir_para(EXAMINA)
			pronta.emit()
		LEVANTA:
			_ir_para(FECHA_DE_NOVO)
			tocou.emit("cortina")
		ABRE_DE_NOVO:
			_ir_para(VOLTA)
			var volta := _ida.duplicate()
			volta.reverse()
			volta.remove_at(0)
			if _em_pe:
				pessoa.ir(volta)
			else:
				pessoa.ir(volta, Transform3D(Basis(), Sala.ASSENTO))

# ---------- o que se vê
func _mostrar() -> void:
	var cam := get_viewport().get_camera_3d()
	if pessoa.visible:
		pessoa.mostrar(cam)
	var vestida := pessoa.visible
	var quadro: Variant = null # número: deitada; texto: sentada ou em pé
	match etapa:
		EXAMINA: quadro = _quadro_da_posicao()
		DEITA:
			for d: Array in DEITANDO:
				if _tempo < d[0]:
					quadro = d[1]
					break
		LEVANTA: quadro = 2 if _tempo < 0.25 else 5 if _tempo < 0.5 else "senta"
		_: quadro = "senta"
	_deitada.visible = not vestida and quadro is int
	_de_avental.visible = not vestida and quadro is String
	var respira := fmod(_vida, 3.4) > 1.7 and esforco not in ["puxar_o_ar", "soltar_o_ar", "valsalva"] or esforco in ["puxar_o_ar", "valsalva"]
	if _deitada.visible:
		var f: int = quadro
		if f in NO_COLCHAO.values() and f not in SEM_FOLEGO and respira:
			f += 1
		_deitada.frame = f
		var onde := Vector3(X - 0.1, ALTURA_DO_COLCHAO + 0.02, QUADRIL + 0.08)
		var d := cam.global_position - onde
		var sobe := clampf(atan2(d.y, absf(d.x)) * 0.8, 0.0, 0.9) # deita um pouco para trás, virada para quem olha de cima
		var treme := sin(_vida * 60.0) * 0.002 if esforco == "valsalva" else 0.0
		_deitada.global_transform = Transform3D(Basis(Vector3.BACK, -sobe) * Basis(Vector3.UP, -PI / 2.0), onde + Vector3(0, treme, 0))
	elif _de_avental.visible:
		var pisca := fmod(_vida, 3.6) > 3.45
		var em_pe: bool = etapa == EXAMINA and posicao in ["em_pe", "em_pe_de_costas"] and _mudou > 0.3
		var coluna: int = Sentado.PISCA if pisca else Sentado.NEUTRO
		if em_pe and posicao == "em_pe_de_costas":
			coluna = Sentado.PELAS_COSTAS
		elif em_pe:
			coluna = Sentado.AGACHADO if esforco == "agachar" else Sentado.EM_PE_PISCA if pisca else Sentado.EM_PE
		elif etapa == EXAMINA and posicao == "inclinado_a_frente":
			coluna = Sentado.INCLINADO
		elif esforco in ["valsalva", "apertar_as_maos", "soltar_o_ar"]:
			coluna = Sentado.BAIXO
		_de_avental.frame = coluna + (9 if respira else 0)
		var onde := AO_PE if em_pe else BEIRA + Vector3(0, 0.45 * (1.0 - _escala), 0)
		if esforco == "valsalva":
			onde.z += sin(_vida * 60.0) * 0.003
		Corpo.virar(_de_avental, onde, cam.global_position, 0.12)

func _quadro_da_posicao() -> Variant:
	var alvo: Variant = NO_COLCHAO.get(posicao, "senta")
	if _mudou > 0.45:
		return alvo
	var antes: Variant = NO_COLCHAO.get(_antes, "senta")
	if antes is int and alvo is int: # vira de lado
		return antes if _mudou < 0.15 else 2 if _mudou < 0.3 else alvo
	if alvo is int: # deita
		return antes if _mudou < 0.12 else 5 if _mudou < 0.28 else 2
	if antes is int: # senta
		return 2 if _mudou < 0.16 else 5 if _mudou < 0.32 else alvo
	return alvo
