class_name Fita
extends Control
# O dia de meia-noite a meia-noite, com cada remédio na hora em que a pessoa vai tomar, lendo o papel ao pé da letra.
# O que o papel não diz fica flutuando, com um ponto de interrogação. O céu vem de ferramentas/receita.py.

const LARGURA := 276.0
const ALTURA := 44.0
const SOBRA := 13.0 # embaixo, para as horas
const DESENHOS := {"cápsula": "capsula", "gota": "gota", "jato": "jato", "inalação": "jato", "jato em cada narina": "jato", "mL": "copo", "envelope": "envelope", "envelope em 1 litro de água": "envelope", "frasco": "injecao", "ampola": "injecao", "aplicador cheio": "aplicador"}

var remedios := {} # remédio: linha da receita
var caso := {}
var _tempo := 0.0
var _ceu: Texture2D = load("res://arte/receita/dia.png")
var _pecas := {}

func _init() -> void:
	custom_minimum_size = Vector2(LARGURA, ALTURA + SOBRA)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func mostrar(quais: Dictionary, de_quem: Dictionary) -> void:
	remedios = quais
	caso = de_quem
	for r: String in quais:
		if not _pecas.has(r):
			_pecas[r] = load("res://arte/receita/%s.png" % DESENHOS.get(Receita.de(r).forma[0], "comprimido"))
	queue_redraw()

func _process(d: float) -> void: # o que não tem hora certa flutua
	var antes := int(_tempo * 6)
	_tempo += d
	if int(_tempo * 6) != antes and is_visible_in_tree() and remedios:
		queue_redraw()

static func x_da_hora(h: float) -> float:
	return h / 24.0 * LARGURA

func _draw() -> void:
	draw_texture(_ceu, Vector2.ZERO)
	draw_rect(Rect2(0, 0, LARGURA, ALTURA), Painel.TINTA, false, 2)
	var fonte := get_theme_default_font()
	for h: int in [6, 12, 18]:
		draw_rect(Rect2(x_da_hora(h) - 1, ALTURA, 2, 3), Painel.TINTA)
		draw_string(fonte, Vector2(x_da_hora(h) - 12, ALTURA + 13), "%dh" % h, HORIZONTAL_ALIGNMENT_CENTER, 24, 16, Computador.APAGADO)
	var pilha := {} # hora: quantos já caíram ali
	var soltos := 0
	for r: String in remedios:
		var l: Dictionary = remedios[r]
		var t: Texture2D = _pecas[r]
		var horas := Receita.horas(l)
		var quantas := mini(ceili(l.n), 3) if Receita.de(r).passo == 1 else 1
		if horas.is_empty() or l.se: # sem hora no papel, ou só quando precisar
			var onde := Vector2(LARGURA / 2.0 - 12 + soltos * 34, 20 + roundf(sin(_tempo * 2.0 + soltos) * 2.0))
			soltos += 1 if soltos <= 0 else 0
			soltos = -soltos if soltos > 0 else 1 - soltos
			if not (l.quando == ["única"]):
				_ponto(onde + Vector2(t.get_width() + 3, 1), fonte)
			for i in quantas:
				draw_texture(t, onde - Vector2(i * 4, 0), Color(1, 1, 1, 0.75 if l.se else 1.0))
			continue
		for h: int in horas:
			var k: int = pilha.get(h, 0)
			pilha[h] = k + 1
			for i in quantas:
				draw_texture(t, Vector2(clampf(x_da_hora(h) - t.get_width() / 2.0 + i * 5 - (quantas - 1) * 2.5, 2, LARGURA - t.get_width() - 2), ALTURA - 5 - t.get_height() - k * 11).round())

func _ponto(onde: Vector2, fonte: Font) -> void:
	draw_rect(Rect2(onde, Vector2(10, 14)), Painel.PAPEL)
	draw_rect(Rect2(onde, Vector2(10, 14)), Painel.TINTA, false, 1)
	draw_string(fonte, onde + Vector2(2, 12), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("b0402f"))
