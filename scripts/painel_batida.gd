extends Painel
# A técnica bate à porta no meio da consulta. Ela diz um dado, não um diagnóstico, e as duas frases de cada par são quase iguais: quem decide é quem vai ver.
# Perguntar custa segundos, e a equipe começa sem você. Terminar a consulta primeiro custa minutos.
# Antes de sair, fica a pessoa que está na sua frente. Quando a conversa estava nos pensamentos de morte, sair calado pesa mais.

signal decidiu(agora: bool, atraso: float, fala: String, vinculo: int)

const PESADAS := ["Ideias de morte", "Quando pesa demais", "Quando pesa", "Vontade de viver", "O pior pensamento", "Os pensamentos", "Pensar em morrer"]
const SEGUNDOS_POR_PERGUNTA := 25.0
const SEGUNDOS_TERMINANDO := 300.0

var quem := "" # o id de quem está passando mal
var insistiu := false # a técnica já voltou uma vez: agora não há mais o que perguntar
var atraso := 0.0
var _pessoa := {}
var _perguntou := false
var _resposta := ""

func _ready() -> void:
	gasta_tempo = false # o relógio da consulta não anda enquanto você decide
	_pessoa = Urgencia.dados.pessoas[quem]
	montar("Batida na porta", Rect2(56, 40, 528, 272))
	rosto("res://arte/urgencia/tecnica_rosto.png", 64, Vector2(16, 44))
	rotulo("A técnica de enfermagem abre a porta sem bater duas vezes." if not insistiu else "A técnica volta à porta, agora sem pedir licença.", Vector2(92, 42), 410).add_theme_color_override("font_color", Color("6a6478"))
	var fala: String = Urgencia.dados.porta[_pessoa.par] % _pessoa.porta if not insistiu else "Olha, não dá para esperar. Precisa vir agora."
	rotulo("“%s”" % fala, Vector2(92, 68), 410)
	corpo = Control.new()
	corpo.size = size
	corpo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(corpo)
	_decidir()

func _decidir() -> void:
	esvaziar(corpo)
	var y := 132.0
	if insistiu:
		botao("Vou agora", Rect2(330, 132, 180, 26), _sair)
		return
	if not _perguntou:
		rotulo("Dá para perguntar uma coisa, antes de levantar.", Vector2(16, 112), 490).add_theme_color_override("font_color", Color("6a6478"))
		y = 132.0
		for q: Array in Urgencia.dados.perguntas[_pessoa.par]:
			var pergunta: Array = q
			var b := botao(pergunta[0], Rect2(16, y, 300, 24), func() -> void: _responder(pergunta))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			y += 28.0
	else:
		rotulo(_resposta, Vector2(16, 108), 300)
	botao("Vou agora", Rect2(330, 132, 180, 26), _sair)
	botao("Termino aqui e já vou", Rect2(330, 164, 180, 26), func() -> void:
		decidiu.emit(false, atraso + SEGUNDOS_TERMINANDO, "", 0)
		fechar())
	if _perguntou:
		rotulo("A equipe já começou sem você.", Vector2(16, 216), 300).add_theme_color_override("font_color", Color("9c4f3f"))

func _responder(pergunta: Array) -> void:
	_perguntou = true
	_resposta = "“%s”" % pergunta[1 + int(_pessoa.escolha)]
	atraso += SEGUNDOS_POR_PERGUNTA
	call_deferred("_decidir") # o botão clicado ainda está avisando: ninguém o apaga agora

func _sair() -> void:
	esvaziar(corpo)
	var pesado := _pesado()
	rotulo("Antes de sair, o que você diz a quem está na sua frente?" if not pesado else "A conversa estava no que há de mais pesado. O que você diz antes de sair?", Vector2(16, 108), 490)
	var y := 150.0
	for s: Array in Urgencia.dados.saida:
		var escolha: Array = s
		var b := botao(escolha[0], Rect2(16, y, 494, 26), func() -> void:
			var peso: int = int(escolha[1])
			if pesado and peso < 0:
				peso -= 1
			decidiu.emit(true, atraso, escolha[2], peso)
			fechar())
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 30.0

func _pesado() -> bool:
	return ficha != null and ficha.perguntas.any(func(q: String) -> bool: return PESADAS.has(q))
