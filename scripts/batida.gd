class_name Batida
extends RefCounted
# A percussão: um golpe de cada vez, no ritmo de quem bate, e nunca dois sons somados. O golpe novo cala o anterior, como o dedo que volta a encostar na pele.

const T := 22050
const RITMO := 0.32 # segundos entre dois golpes seguidos
const CALA := 0.012 # segundos até o golpe anterior sumir

var ultimo := -T # quando começa o último golpe, em amostras
var _golpes: Array = [] # {de, ate, som, forca}

func golpe(som: PackedFloat32Array, forca: float, agora: int, no_ritmo := false) -> void: # no ritmo, espera a vez; sem isso, bate já
	var de := agora + int(0.02 * T)
	if no_ritmo:
		de = maxi(de, ultimo + int(RITMO * T))
	_golpes = _golpes.filter(func(g: Dictionary) -> bool: return g.de < de)
	for g: Dictionary in _golpes:
		g.ate = mini(g.ate, de)
	_golpes.append({"de": de, "ate": de + som.size(), "som": som, "forca": forca})
	ultimo = de

func na_vez(agora: int) -> bool: # um pouco antes da hora, para o golpe sair no ritmo exato
	return agora >= ultimo + int((RITMO - 0.05) * T)

func somar(x: PackedFloat32Array, agora: int) -> void:
	_golpes = _golpes.filter(func(g: Dictionary) -> bool: return g.ate > agora)
	for g: Dictionary in _golpes:
		var s: PackedFloat32Array = g.som
		for i in range(maxi(g.de - agora, 0), mini(x.size(), g.ate - agora)):
			x[i] += s[agora + i - g.de] * g.forca * minf(1.0, (g.ate - agora - i) / (CALA * T))
