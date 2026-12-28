class_name Jornal
extends SubViewport
# O que passa na TV da recepção: um telejornal inventado, sem som. Tudo é desenhado aqui, em 160x90.

const TROCA := 7.0 # segundos por notícia
const LIGA := 0.25 # segundos para a imagem abrir ou fechar
# Duas linhas de até 24 letras e um ícone. As que dependem da UBS entram em _pauta.
const NOTICIAS := [
	["Capivara fura a fila", "do posto e é atendida", "agenda"],
	["Buraco da rua faz", "5 anos e ganha bolo", "estrela"],
	["Previsão: sol, chuva", "e vento no mesmo dia", "alerta"],
	["Pão sai às 17h", "e acaba às 17h05", "casa"],
	["Gato é eleito síndico", "por unanimidade", "certo"],
	["Semáforo tira férias", "e ninguém percebe", "relogio"],
	["Time do bairro empata", "até no treino", "igual"],
]
const RODAPE := "JORNAL DO BAIRRO  -  Achado um guarda-chuva na praça  -  Vizinho devolve a furadeira depois de 3 anos  -  Lave as mãos  -  Bingo no sábado, com ou sem chuva  -  "

var agenda: Agenda
var ligada := true
var noticia: Array = NOTICIAS[0]
var _imagem := 1.0 # 0 apagada, 1 inteira
var _tempo := 0.0
var _numero := 0
var _tela: Control
var _icone: Texture2D # guardado: solto, some antes de ser desenhado
var _fonte: Font = load("res://arte/fonte.woff2")

func _ready() -> void:
	size = Vector2i(160, 90)
	disable_3d = true
	_tela = Control.new()
	_tela.size = size
	_tela.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tela.draw.connect(_desenhar)
	add_child(_tela)

func passar(delta: float, a_vista: bool) -> void:
	_imagem = move_toward(_imagem, 1.0 if ligada else 0.0, delta / LIGA)
	if ligada:
		_tempo += delta
		if int(_tempo / TROCA) != _numero:
			_numero = int(_tempo / TROCA)
			var pauta := _pauta()
			noticia = pauta[_numero % pauta.size()]
	render_target_update_mode = UPDATE_ALWAYS if a_vista else UPDATE_DISABLED
	if a_vista:
		_tela.queue_redraw()

func _pauta() -> Array: # o jornal também fala da UBS
	var p := NOTICIAS.duplicate()
	var faltas := agenda.farmacia.faltas()
	if faltas:
		p.insert(1, ["Na UBS do bairro acabou", faltas[0].left(24), "sacola"])
	if agenda.esperando().size() > 1:
		p.insert(3, ["Sala de espera da UBS", "tem %d pessoas" % agenda.esperando().size(), "pessoais"])
	if agenda.prestigio >= 40:
		p.insert(5, ["UBS do bairro vira", "motivo de orgulho", "cardio"])
	return p

func _r(x: float, y: float, l: float, a: float, cor: String) -> void:
	_tela.draw_rect(Rect2(x, y, l, a), Color(cor))

func _t(texto: String, x: float, y: float, cor: String) -> void:
	_tela.draw_string(_fonte, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(cor))

func _desenhar() -> void:
	_r(0, 0, 160, 90, "14121c")
	if _imagem <= 0.0:
		return
	if _imagem < 1.0: # a imagem fecha numa linha, como nas TVs antigas
		var a := maxf(90.0 * _imagem, 2.0)
		_r(0, 45 - a / 2.0, 160, a, "dff3ff")
		return
	# estúdio
	_r(0, 0, 160, 54, "27477d")
	for i in 6:
		_r(fmod(i * 32.0 + _tempo * 4.0, 192.0) - 24.0, 0, 12, 54, "315893")
	_apresentadora(42)
	_r(96, 4, 56, 40, "fffdf4")
	_r(98, 6, 52, 36, "8fcbbd")
	_icone = load("res://arte/icones/%s.png" % noticia[2])
	_tela.draw_texture_rect(_icone, Rect2(108, 8, 32, 32), false)
	_r(0, 44, 160, 10, "8a5a3c")
	_r(0, 44, 160, 2, "b98055")
	# manchete e rodapé que corre
	_r(0, 50, 160, 27, "b0303c")
	_r(0, 50, 3, 27, "f5c44e")
	_t(noticia[0], 6, 61, "fffdf4")
	_t(noticia[1], 6, 73, "fffdf4")
	_r(0, 77, 160, 13, "f5c44e")
	var largura := _fonte.get_string_size(RODAPE, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var x := -fmod(_tempo * 22.0, largura)
	_t(RODAPE, floorf(x), 88, "2a2438")
	_t(RODAPE, floorf(x + largura), 88, "2a2438")
	_r(118, 77, 42, 13, "2a2438")
	_t(Agenda.hora(agenda.minuto), 122, 88, "fffdf4")
	# sem som
	_r(4, 4, 14, 11, "2a2438")
	_r(6, 8, 2, 3, "fffdf4")
	_r(8, 6, 2, 7, "fffdf4")
	_tela.draw_line(Vector2(12, 7), Vector2(16, 12), Color("ff6b6b"))
	_tela.draw_line(Vector2(16, 7), Vector2(12, 12), Color("ff6b6b"))

func _apresentadora(x: float) -> void:
	var y := 1.0 if fmod(_tempo, 1.8) > 0.9 else 0.0
	_r(x, 5 + y, 28, 28, "3a2430") # cabelo
	_r(x + 2, 3 + y, 24, 4, "3a2430")
	_r(x - 8, 35 + y, 44, 12, "7d3f8c") # ombros
	_r(x - 5, 33 + y, 38, 4, "7d3f8c")
	_r(x + 10, 30 + y, 8, 8, "a86a4a")
	_r(x + 9, 36 + y, 10, 8, "fffdf4")
	_r(x + 5, 9 + y, 18, 22, "c4835f") # rosto
	_r(x + 5, 7 + y, 18, 4, "3a2430")
	var pisca := fmod(_tempo, 3.1) > 2.95
	for lado: float in [8.0, 16.0]:
		_r(x + lado, 16 + y, 4, 1 if pisca else 3, "2a2438")
		_r(x + lado, 13 + y, 4, 1, "3a2430")
	_r(x + 13, 19 + y, 2, 4, "a86a4a")
	var boca: int = [1, 3, 2, 4, 1, 2][int(_tempo * 7.0) % 6] # fala o tempo todo
	_r(x + 11, 25 + y, 6, boca, "8c2f3d")
