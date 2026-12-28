extends Painel
# Lista de opções à esquerda e resultado à direita. Serve ao exame e ao armário.
var titulo := ""
var itens := {}
var rodape := ""
var registra := false
var resposta: Label

func _ready() -> void:
	gasta_tempo = registra
	var colunas := 2 if itens.size() > 8 else 1
	var linhas := ceili(itens.size() / float(colunas))
	var alto := maxf(250, 90 + linhas * 30)
	var largo := 260 + colunas * 158
	montar(titulo, Rect2((640 - largo) / 2, (360 - alto) / 2, largo, alto))
	var i := 0
	for nome: String in itens:
		botao(nome, Rect2(12 + (i / linhas) * 158, 38 + (i % linhas) * 30, 152, 26), escolher.bind(nome))
		i += 1
	resposta = rotulo("Escolha à esquerda.", Vector2(20 + colunas * 158, 42), 226)
	rotulo(rodape, Vector2(12, alto - 44), largo - 24)

func escolher(nome: String) -> void:
	resposta.text = itens[nome]
	if registra:
		ficha.examinar(nome)
