class_name PainelMenu
extends Painel
# O menu do Esc. O jogo fica parado enquanto ele está aberto; Esc volta um passo.
signal novo_jogo
signal sair_do_jogo
signal tela_inicial
signal treinar_ausculta(som: String) # vazio sorteia

const CONTROLES := [
	["Andar", "W A S D ou setas"],
	["Correr", "Segure Shift"],
	["Pular", "Espaço"],
	["Ver a sacola de remédios", "I"],
	["Sentar os dois de uma vez", "F, depois de chamar alguém"],
	["Olhar em volta", "Mouse, no consultório"],
	["Com alguém na maca", "E examina, V pede para se vestir"],
	["Usar, conversar, abrir portas", "Clique ou E"],
	["Sentar", "Clique ou E na sua cadeira"],
	["Verbetes do que está na tela", "Botão ? ou F1"],
	["Fechar o que estiver aberto", "Esc"],
	["Este menu", "Esc, com nada aberto"],
	["Próximo campo do prontuário", "Enter ou Tab"],
	["Campo anterior", "Shift+Tab"],
	["Quebrar a linha", "Shift+Enter"],
	["Tela cheia", "F11"],
]
const NIVEIS := {
	"simples": ["estrela_vazia", "Simples", "O prontuário mostra só os achados da página que você está preenchendo."],
	"media": ["meia_estrela", "Média", "Os achados aparecem todos juntos, fora de ordem. Você procura o que cabe em cada página."],
	"dificil": ["estrela", "Difícil", "Os achados não aparecem. Você escreve o que lembrar, e o corretor só abre depois da consulta."],
}
const APAGADO := Color("5a6478")

var agenda: Agenda
var aviso: Label
var no_inicio := true

func _ready() -> void:
	inicio()

func _limpar(titulo: String, area: Rect2) -> void:
	for filho in get_children():
		filho.free()
	montar(titulo, area)
	r_hora.hide()

func inicio() -> void:
	no_inicio = true
	_limpar("Jogo parado", Rect2(210, 11, 220, 338))
	var y := 42.0
	for o: Array in [["Continuar", "continuar", fechar], ["Treinar a ausculta", "cardio", treino], ["Controles", "controles", controles], ["Dificuldade: %s" % NIVEIS[agenda.dificuldade][1].to_lower(), NIVEIS[agenda.dificuldade][0], dificuldade],
			["Sair da tela cheia" if Janela.cheia(get_window()) else "Tela cheia", "tela", _tela_cheia],
			["Novo jogo", "novo", novo], ["Tela inicial", "casa", _tela], ["Sair do jogo", "sair", _sair]]:
		var b := botao(o[0], Rect2(16, y, 188, 30), func() -> void: o[2].call_deferred())
		b.icon = load("res://arte/icones/%s.png" % o[1])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 35
	aviso = rotulo("", Vector2(16, y - 4), 190)

func _tela_cheia() -> void:
	Janela.alternar(get_window())
	inicio.call_deferred()

func fechar() -> void:
	if no_inicio:
		super()
	else:
		inicio.call_deferred()

func treino() -> void:
	no_inicio = false
	_limpar("Treinar a ausculta", Rect2(8, 8, 624, 344))
	TesteRapido.lista_de_sons(self, 36, func(som: String) -> void: treinar_ausculta.emit.call_deferred(som))

func controles() -> void:
	no_inicio = false
	_limpar("Controles", Rect2(100, 4, 440, 352))
	var y := 38
	for c: Array in CONTROLES:
		rotulo(c[0], Vector2(16, y))
		rotulo(c[1], Vector2(250, y)).add_theme_color_override("font_color", Color("3a639f"))
		y += 17
	rotulo("O relógio para enquanto você lê e escreve.", Vector2(16, 316)).add_theme_color_override("font_color", APAGADO)
	botao("Voltar", Rect2(340, 312, 88, 28), fechar)

func dificuldade() -> void:
	no_inicio = false
	_limpar("Dificuldade", Rect2(100, 48, 440, 264))
	var y := 38.0
	for n: String in NIVEIS:
		var b := botao("", Rect2(16, y, 408, 54), escolher.bind(n))
		b.set_meta("nivel", n)
		icone(NIVEIS[n][0], Vector2(10, 18), b)
		var antes := corpo
		corpo = b
		for l: Label in [rotulo(NIVEIS[n][1], Vector2(38, 4)), rotulo(NIVEIS[n][2], Vector2(38, 19), 364)]:
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			l.add_theme_constant_override("line_spacing", -3)
		corpo = antes
		pintar(b, Color("8fcbbd") if n == agenda.dificuldade else Color("dfe6ea"))
		y += 60
	rotulo("Vale a partir da próxima pessoa que você chamar.", Vector2(16, 230)).add_theme_color_override("font_color", APAGADO)
	botao("Voltar", Rect2(340, 224, 88, 28), fechar)

func escolher(n: String) -> void:
	agenda.dificuldade = n
	agenda.salvar()
	dificuldade.call_deferred()

func novo() -> void: # o jogo atual não se perde: vai para uma pasta ao lado
	no_inicio = false
	_limpar("Novo jogo", Rect2(150, 100, 340, 150))
	aviso = rotulo("Começa do primeiro dia, com outra ordem de pacientes. O jogo de agora fica guardado numa pasta.", Vector2(16, 40), 308)
	botao("Voltar", Rect2(16, 106, 88, 28), fechar)
	botao("Começar outro", Rect2(196, 106, 128, 28), novo_jogo.emit)

func _tela() -> void:
	tela_inicial.emit()

func _sair() -> void:
	sair_do_jogo.emit()
