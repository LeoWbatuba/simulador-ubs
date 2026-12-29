class_name Escada
extends Control
# A redução das gotas em degraus: cada coluna são duas semanas, cada quadrado é uma gota. Clicar ou arrastar baixa dali em diante.
# escada = {de: gotas de hoje, degraus: [gotas em cada coluna]}

signal mudou

const DIAS := 14
const COLUNAS := 8
const SALTO := 5 # gotas (0,5 mg) que se aceita tirar de uma vez: é o degrau do protocolo mineiro para as gotas, o maior entre as fontes. Ver docs/casos/lote-10-clonazepam.md
const PASSO := Vector2(27, 7) # de uma coluna a outra e de uma gota a outra
const ORIGEM := Vector2(34, 18)
const GOTA := Color("c98a3a")
const ALTURA_DO_ROTULO := 16.0

var nome := ""
var escada: Dictionary # a mesma do rascunho: o que muda aqui muda lá
var _sob := Vector2i(-1, -1)

func _init() -> void:
	mouse_exited.connect(func() -> void:
		_sob = Vector2i(-1, -1)
		queue_redraw())

func _ready() -> void:
	custom_minimum_size = Vector2(276, ORIGEM.y + int(escada.de) * PASSO.y + ALTURA_DO_ROTULO * 2 + 4)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func reta(gotas: int) -> Dictionary: # ainda sem descida
	var d := []
	d.resize(COLUNAS)
	d.fill(gotas)
	return {"de": gotas, "degraus": d}

static func ritmo(e: Dictionary) -> String: # "reta", "rapido" ou "devagar"
	var antes := int(e.de)
	if e.degraus.all(func(g: float) -> bool: return int(g) == antes):
		return "reta"
	if int(e.degraus[0]) == 0:
		return "rapido"
	for g: float in e.degraus:
		if antes - int(g) > SALTO:
			return "rapido"
		antes = int(g)
	return "devagar"

static func em_texto(e: Dictionary) -> String: # "de 10 para 8, 6, 4, 2 e 0 gotas, uma altura a cada 2 semanas"
	var g: Array = e.degraus.map(func(x: float) -> int: return int(x))
	while g.size() > 1 and g[-1] == g[-2]: # o fim que não muda não precisa ser repetido
		g.pop_back()
	var t: Array = g.map(func(x: int) -> String: return str(x))
	return "de %d para %s gotas%s" % [e.de, t[0] if t.size() == 1 else ", ".join(t.slice(0, -1)) + " e " + t[-1], "" if t.size() == 1 else ", 2 semanas em cada"]

static func puxar(e: Dictionary, coluna: int, gotas: int) -> void: # dali para a frente ninguém fica mais alto; para trás, ninguém mais baixo
	for i in e.degraus.size():
		e.degraus[i] = mini(int(e.degraus[i]), gotas) if i >= coluna else maxi(int(e.degraus[i]), gotas)
	e.degraus[coluna] = gotas

func _onde(p: Vector2) -> Vector2i: # coluna e quantas gotas; a linha de baixo é zero
	var c := floori((p.x - ORIGEM.x) / PASSO.x) - 1
	var chao := ORIGEM.y + int(escada.de) * PASSO.y
	return Vector2i(c if c < COLUNAS else -1, clampi(ceili((chao - p.y) / PASSO.y), 0, int(escada.de)))

func _gui_input(ev: InputEvent) -> void:
	if not ev is InputEventMouse:
		return
	var o := _onde(ev.position)
	var aperta: bool = ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT
	var arrasta: bool = ev is InputEventMouseMotion and ev.button_mask & MOUSE_BUTTON_MASK_LEFT
	if o != _sob:
		_sob = o
		queue_redraw()
	elif not aperta:
		return
	if (aperta or arrasta) and o.x >= 0:
		puxar(escada, o.x, o.y)
		queue_redraw()
		mudou.emit()
	if aperta:
		accept_event()

func _draw() -> void:
	var fonte := get_theme_font("font", "Label")
	var de := int(escada.de)
	var chao := ORIGEM.y + de * PASSO.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("f7f3e4"))
	draw_string(fonte, Vector2(2, chao + 13), "sem.", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("7a6a55"))
	for i in range(-1, COLUNAS):
		var x := ORIGEM.x + (i + 1) * PASSO.x
		var g := de if i < 0 else int(escada.degraus[i])
		var aceso := i >= 0 and i == _sob.x
		if aceso:
			draw_rect(Rect2(x, ORIGEM.y, PASSO.x - 3, chao - ORIGEM.y), Color("ffe2ad"))
		for n in de:
			var r := Rect2(x, chao - (n + 1) * PASSO.y, PASSO.x - 3, PASSO.y - 1)
			if n < g:
				draw_rect(r, Color("8d8794") if i < 0 else GOTA)
				draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), Color(1, 1, 1, 0.45))
			else:
				draw_rect(Rect2(r.position + Vector2(r.size.x / 2.0 - 1, 2), Vector2(2, 2)), Color("d8cfb8"))
		draw_rect(Rect2(x, chao, PASSO.x - 3, 2), Painel.TINTA)
		if aceso and _sob.y != g:
			draw_rect(Rect2(x, chao - _sob.y * PASSO.y - 1, PASSO.x - 3, 2), Color("b0402f"))
		draw_string(fonte, Vector2(x, ORIGEM.y - 4), str(g), HORIZONTAL_ALIGNMENT_CENTER, PASSO.x - 3, 16, Color("7a6a55") if i < 0 else Painel.TINTA)
		draw_string(fonte, Vector2(x - 3, chao + 13), "hoje" if i < 0 else str((i + 1) * 2), HORIZONTAL_ALIGNMENT_CENTER, PASSO.x + 3, 16, Color("7a6a55"))
	draw_string(fonte, Vector2(2, chao + 29), "Puxe cada quinzena até quantas gotas quer." if ritmo(escada) == "reta" else _resumo(), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("9c4f3f"))

func _resumo() -> String: # só a conta, sem dizer se é boa
	var zera: int = escada.degraus.find_custom(func(g: float) -> bool: return int(g) == 0)
	var primeiro := roundi((1.0 - float(escada.degraus[0]) / escada.de) * 100.0)
	return "Agora: menos %d%%. %s" % [primeiro, "Termina em %d dias." % (zera * DIAS) if zera >= 0 else "Fica em %d no fim." % int(escada.degraus[-1])]
