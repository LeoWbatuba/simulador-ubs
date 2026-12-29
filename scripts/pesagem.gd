class_name Pesagem
extends Node3D
# A pessoa se levanta, vai até a balança, sobe, e o peso e a altura aparecem no visor. Quem lê é você.
# Fica dentro da Sala enquanto dura. Quem chama decide o que fazer com cada sinal.

signal leu # o visor parou num número
signal sentou

const FRENTE := Vector3(1.08, 0, -2.02) # de onde se sobe
const BEIRA := Vector3(1.08, 0, -2.22)
const EM_CIMA := Vector3(1.08, 0.08, -2.42)
const LEITURA := Vector3(1.38, 1.32, -2.55) # o que a câmera mostra na hora de ler: o rosto e o visor
const REGUA_ALTA := 1.98
const EM_QUADRO := 0.62 # metade da altura que a câmera mostra na leitura, em metros
enum {VAI, VIRA, MEDE, LE, VOLTA}

var pessoa: Pessoa
var etapa := VAI
var peso := 0.0
var altura := 0.0
var _regua: Node3D
var _visor: Visor
var _topo := 0.0 # da cabeça, já em cima da balança
var _volta := PackedVector3Array()
var _tempo := 0.0
var _em_pe := false # quem veio com alguém fica de pé, e a cadeira é de quem veio junto

func _init(caso: Dictionary, ida: PackedVector3Array, regua: Node3D, visor: Visor) -> void:
	peso = _numero("peso ([\\d,]+) kg", caso.balanca)
	altura = _numero("altura ([\\d,]+) m", caso.balanca)
	_regua = regua
	_visor = visor
	_topo = EM_CIMA.y + Corpo.altura(Ficha.desenho_de(caso)) * caso.get("altura", 1.0)
	_em_pe = Pessoa.de_pe(caso)
	pessoa = Pessoa.new(caso)
	add_child(pessoa)
	if _em_pe:
		pessoa.position = Sala.JUNTO
	else:
		pessoa.sentar_ja(Transform3D(Basis(), Sala.ASSENTO))
	_volta = ida.duplicate()
	_volta.reverse()
	_volta.insert(0, BEIRA)
	ida.append_array([BEIRA, EM_CIMA])
	pessoa.ir(ida)
	pessoa.chegou.connect(_chegou)

static func _numero(padrao: String, texto: String) -> float:
	return RegEx.create_from_string(padrao).search(texto).get_string(1).replace(",", ".").to_float()

func mostrando() -> bool: # até a leitura, a câmera acompanha a pessoa
	return etapa < VOLTA

func olhar() -> Vector3:
	return LEITURA if etapa in [MEDE, LE] else pessoa.position + Vector3(0, 1.05, 0)

func zoom(de: Vector3) -> float: # abertura que mostra o visor do mesmo tamanho, de onde quer que se olhe; 0: a de sempre
	return rad_to_deg(2.0 * atan(EM_QUADRO / de.distance_to(LEITURA))) if etapa in [MEDE, LE] else 0.0

func descer() -> void:
	if etapa != LE:
		return
	_ir_para(VOLTA)
	_visor.apagar()
	pessoa.ir(_volta, null if _em_pe else Transform3D(Basis(), Sala.ASSENTO))

func desfazer() -> void: # a sala volta ao que era, esteja onde estiver
	_regua.position.y = REGUA_ALTA
	_visor.apagar()

func _chegou() -> void:
	if etapa == VAI:
		_ir_para(VIRA)
	else:
		sentou.emit()

func _ir_para(qual: int) -> void:
	etapa = qual
	_tempo = 0.0

func _process(delta: float) -> void:
	_tempo += delta
	pessoa.passar(delta)
	pessoa.mostrar(get_viewport().get_camera_3d())
	match etapa:
		VIRA: # fica de costas para a haste, como se mede a altura
			pessoa.rotation.y = lerp_angle(pessoa.rotation.y, 0.0, minf(delta * 6.0, 1.0))
			if _tempo > 0.8:
				_ir_para(MEDE)
		MEDE:
			_regua.position.y = lerpf(REGUA_ALTA, _topo, smoothstep(0.0, 0.7, _tempo))
			var balanco := sin(_tempo * 16.0) * 5.0 * exp(-_tempo * 2.6)
			_visor.mostrar(maxf(peso * (1.0 - exp(-_tempo * 6.0)) + balanco, 0.0), altura if _tempo > 0.8 else 0.0)
			if _tempo > 1.9:
				_visor.mostrar(peso, altura)
				_ir_para(LE)
				leu.emit()
		VOLTA:
			_regua.position.y = move_toward(_regua.position.y, REGUA_ALTA, delta * 1.5)
