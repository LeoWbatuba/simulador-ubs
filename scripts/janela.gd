class_name Janela
extends Node
# A janela do jogo: o desenho de 640x360 fica no meio e cresce até encostar na borda; o que sobra na outra direção mostra mais do cenário.
# F11 ou Alt+Enter alternam a tela cheia, e a escolha vale para a próxima vez.

signal mudou(sobra: Vector2)

const BASE := Vector2(640, 360)
const ARQUIVO := "user://janela.cfg"

static var sobra := Vector2.ZERO # quanto passa do desenho, de cada lado
static var _antes := Window.MODE_WINDOWED # para onde voltar ao sair da tela cheia
static var _lida := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var w := get_window()
	w.min_size = Vector2i(BASE)
	if not _lida:
		_lida = true
		var c := ConfigFile.new()
		if c.load(ARQUIVO) == OK and c.get_value("janela", "cheia", false):
			_por(w, true)
	w.size_changed.connect(_ajustar)
	_ajustar()

func _exit_tree() -> void:
	get_window().size_changed.disconnect(_ajustar)

func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and (ev.keycode == KEY_F11 or (ev.keycode in [KEY_ENTER, KEY_KP_ENTER] and ev.alt_pressed)):
		get_viewport().set_input_as_handled()
		alternar(get_window())

func _ajustar() -> void:
	var tudo := get_viewport().get_visible_rect().size
	sobra = ((tudo - BASE) / 2.0).max(Vector2.ZERO)
	mudou.emit(sobra)

static func cheia(w: Window) -> bool:
	return w.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]

static func alternar(w: Window) -> void:
	var c := ConfigFile.new()
	c.set_value("janela", "cheia", not cheia(w))
	c.save(ARQUIVO)
	_por(w, not cheia(w))

static func _por(w: Window, tela_cheia: bool) -> void:
	if tela_cheia:
		_antes = w.mode
		w.mode = Window.MODE_EXCLUSIVE_FULLSCREEN # a outra deixa um ponto de borda no Windows
	else:
		w.mode = _antes

static func preencher(c: Control) -> void: # de borda a borda, mesmo que o desenho fique no meio
	c.position = -sobra
	c.size = BASE + sobra * 2.0

static func cenario(tela: TextureRect, sala: Sala) -> void: # mais tela mostra mais sala, com o ponto do mesmo tamanho
	preencher(tela)
	sala.size = Vector2i((tela.size / 2.0).ceil())
