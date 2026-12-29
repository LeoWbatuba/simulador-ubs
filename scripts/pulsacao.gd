class_name Pulsacao
extends RefCounted
# O pulso sob o dedo: bate no ritmo do coração da pessoa, um pouco depois dele. No pescoço chega antes que no pé, e chegam todas as batidas. O som é um baque baixo, inventado: o dedo sente, não ouve.

const ATRASO := 0.2 # segundos do coração até o pé
const DURA := 0.13

var coracao: Coracao
var forca := 0.0 # o que chega ao dedo agora, de 0 a 1
var agora: int:
	get: return coracao.agora
var no_pescoco := false
var _f := 0.0

func _init(dados: Dictionary, fc: float, semente := 0) -> void:
	coracao = Coracao.new(dados, fc, semente)

func amostras(n: int) -> PackedFloat32Array:
	var de := coracao.agora
	var x := coracao.amostras(n) # sem estetoscópio, em silêncio: só conta as batidas
	x.fill(0.0)
	var jeito: String = coracao.dados.get("pulso", "normal") if no_pescoco else "normal"
	var dura := 0.3 if jeito.contains("lento") else 0.1 if jeito.contains("rápido") else DURA
	var cheio := 0.24 if jeito.contains("fraco") else 0.42
	var atraso := 0.05 if no_pescoco else ATRASO
	for b: Array in coracao.batidas:
		var comeco: int = b[0] + int(atraso * Coracao.T)
		if not (b[3] or no_pescoco) or comeco >= de + n or comeco + int(dura * Coracao.T) <= de:
			continue
		for i in range(maxi(comeco - de, 0), mini(comeco + int(dura * Coracao.T) - de, n)):
			var t := float(i + de - comeco) / Coracao.T
			_f = move_toward(_f, forca, 0.002)
			x[i] = _f * cheio * pow(sin(PI * t / dura), 2.0) * (sin(TAU * 62.0 * t) + 0.5 * sin(TAU * 124.0 * t))
	return x

func bate(em: int) -> float: # de 0 a 1, o que o dedo sente neste instante
	return (coracao.pulso(em) if no_pescoco else coracao.pulso(em - int((ATRASO - 0.11) * Coracao.T), true)) * forca
