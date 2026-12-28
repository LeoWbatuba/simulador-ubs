extends Painel
# Lista de opções à esquerda e resultado à direita. Serve ao exame e ao armário.
const MAIOR := 250 # altura da lista; o que passa disso rola

var titulo := ""
var itens := {}
var rodape := ""
var registra := false
var depois := {} # item: o que precisa ser feito antes dele
var resposta: Label
var _botoes := {}

func _ready() -> void:
	gasta_tempo = registra
	if itens.size() > 20:
		_longa()
		return
	var colunas := 2 if itens.size() > 8 else 1
	var linhas := ceili(itens.size() / float(colunas))
	var alto := clampf(96 + linhas * 31, 250, 90 + MAIOR)
	var passo := 178 if colunas > 1 else 158
	var largo := 270 + colunas * passo
	montar(titulo, Rect2((640 - largo) / 2, (360 - alto) / 2, largo, alto))
	var lista := coluna(Rect2(12, 38, colunas * passo + 6, alto - 88))
	var grade := GridContainer.new()
	grade.columns = colunas
	grade.add_theme_constant_override("h_separation", 6)
	grade.add_theme_constant_override("v_separation", 4)
	lista.add_child(grade)
	var nomes := itens.keys()
	for i in linhas * colunas: # a ordem desce pela primeira coluna e continua na segunda
		var n := (i % colunas) * linhas + i / colunas
		if n < nomes.size():
			_botoes[nomes[n]] = botao(nomes[n], Rect2(0, 0, passo - 6, 26), escolher.bind(nomes[n]), grade)
		else:
			grade.add_child(Control.new())
	resposta = rotulo("Escolha à esquerda.", Vector2(28 + colunas * passo, 42), 226)
	rotulo(rodape, Vector2(12, alto - 44), largo - 24)
	_liberar()

func _liberar() -> void: # repetir um exame só faz sentido depois do primeiro
	for nome: String in depois:
		_botoes[nome].disabled = not ficha.examinou(depois[nome])

func _longa() -> void: # não cabe de uma vez: rola
	montar(titulo, Rect2(30, 20, 580, 320))
	var lista := coluna(Rect2(12, 38, 270, 234))
	for nome: String in itens:
		botao(nome, Rect2(0, 0, 254, 26), escolher.bind(nome), lista).alignment = HORIZONTAL_ALIGNMENT_LEFT
	resposta = rotulo("Escolha à esquerda.", Vector2(296, 42), 270)
	rotulo(rodape, Vector2(12, 276), 556)

func escolher(nome: String) -> void:
	resposta.text = itens[nome]
	if registra:
		ficha.examinar(nome)
		_liberar()
