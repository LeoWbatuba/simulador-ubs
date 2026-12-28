class_name Bebedouro
extends Node3D
# O bebedouro da sala de espera. beber() enche um copo na torneira e o leva até a boca de quem olha.
signal acabou

const BICA := Vector3(-0.27, 0.72, 0) # onde o copo fica para encher
# Até que segundo vai cada parte.
const ENCHE := 1.3
const SOBE := 2.0
const BEBE := 3.6
const DESCE := 4.1

var sala: Sala
var bebendo := false
var _tempo := 0.0
var _copo: Node3D
var _agua: MeshInstance3D
var _fio: MeshInstance3D
var _bolhas := []
var _de := Vector2.ZERO # para onde se olhava
var _para := Vector2.ZERO

func _ready() -> void: # a parede fica em +x
	var corpo := sala.caixa(Vector3(0.34, 1.0, 0.34), Vector3(0, 0.5, 0), "dfe6ea", self)
	sala.caixa(Vector3(0.02, 0.28, 0.26), Vector3(-0.172, 0.76, 0), "98a3b3", self) # o vão da torneira
	var galao := sala.cilindro(0.13, 0.36, Vector3(0, 1.19, 0), "86b7e6", self)
	sala.caixa(Vector3(0.14, 0.05, 0.05), Vector3(-0.22, 0.87, 0), "4f86c6", self)
	sala.caixa(Vector3(0.16, 0.02, 0.2), Vector3(-0.25, 0.65, 0), "6a7590", self) # onde pinga
	sala.cilindro(0.045, 0.26, Vector3(-0.05, 1.13, 0.215), "f7f7f2", self) # copos
	for i in 3:
		var b := sala.caixa(Vector3(0.03, 0.03, 0.03), Vector3(-0.125, 1.05, -0.05 + i * 0.05), "f7f7f2", self)
		b.hide()
		_bolhas.append(b)
	_fio = sala.cilindro(0.008, 0.12, Vector3(BICA.x, 0.79, 0), "bfe3ff", self)
	_fio.hide()
	_copo = Node3D.new()
	add_child(_copo)
	var plastico := sala.cilindro(0.036, 0.1, Vector3(0, 0.05, 0), "f7f7f2", _copo)
	var c := plastico.mesh as CylinderMesh
	c.bottom_radius = 0.027
	c.cap_top = false
	var m := plastico.material_override as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_agua = sala.cilindro(0.023, 0.08, Vector3.ZERO, "6fb3e8", _copo)
	_copo.hide()
	sala.util("Bebedouro", Vector3(0.44, 1.4, 0.44), Vector3(-0.05, 0.7, 0), [corpo, galao], Vector3.ZERO, self, 2.2)

func beber() -> void:
	bebendo = true
	_tempo = 0.0
	_de = sala.giro
	var d := (to_global(BICA + Vector3(0, 0.08, 0)) - sala.cam.global_position).normalized()
	_para = Vector2(_de.x + wrapf(rad_to_deg(atan2(-d.x, -d.z)) - _de.x, -180, 180), clampf(rad_to_deg(asin(d.y)), -60, 30))
	_copo.show()

func passar(delta: float) -> void:
	if not bebendo:
		return
	_tempo += delta
	var t := _tempo
	var olhando := smoothstep(0.0, 0.4, t) * (1.0 - smoothstep(ENCHE, SOBE, t))
	sala.giro = _de.lerp(_para, olhando) # olha para a torneira e volta
	var cabeca := smoothstep(ENCHE, SOBE, t) * (1.0 - smoothstep(BEBE, DESCE, t)) # erguida enquanto bebe
	sala.giro.y = lerpf(sala.giro.y, 6.0, cabeca)
	var saindo := t > 0.35 and t < ENCHE
	_fio.visible = saindo
	for i in _bolhas.size():
		_bolhas[i].visible = saindo
		_bolhas[i].position.y = 1.03 + fmod(t * 0.5 + i * 0.11, 0.3)
	var gole := clampf((t - SOBE) / (BEBE - SOBE), 0.0, 1.0)
	var cheio := clampf((t - 0.4) / (ENCHE - 0.4), 0.0, 1.0) * (1.0 - gole)
	_agua.visible = cheio > 0.02
	_agua.scale.y = maxf(cheio, 0.02)
	_agua.position.y = 0.006 + 0.04 * cheio
	# da torneira à boca, e depois para fora da vista
	var na_bica := Transform3D(Basis(), to_global(BICA - Vector3(0, 0.05, 0)))
	var inclina := smoothstep(SOBE - 0.2, SOBE + 0.2, t) * (35.0 + 45.0 * gole) + sin(gole * TAU * 3.0) * 3.0
	var na_boca := sala.cam.global_transform * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(inclina)), Vector3(0, -0.125, -0.22))
	var embaixo := sala.cam.global_transform * Transform3D(Basis(), Vector3(0.2, -0.45, -0.3))
	_copo.global_transform = na_bica.interpolate_with(na_boca, smoothstep(ENCHE, SOBE, t)).interpolate_with(embaixo, smoothstep(BEBE, DESCE, t))
	if t >= DESCE:
		bebendo = false
		sala.giro = Vector2(wrapf(_de.x, -180, 180), _de.y)
		_copo.hide()
		acabou.emit()
