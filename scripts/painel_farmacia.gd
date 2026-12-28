extends Painel
# O balcão da UBS (entregar, guardar, pedir), a Farmácia Central (pegar) e a sacola, que se abre em qualquer lugar.
signal liberou(id: String, para_central: bool)

const COR := Color("93d3a8")
const VAZIO := Color("dfe6ea")
const TITULO := Color("9c4f3f")
const APAGADO := Color("5a6478")
const ALERTA := Color("b0402f")
const PARTES := {
	"ubs": ["Entregar ao paciente", "Guardar na prateleira", "Pedir por telefone"],
	"central": ["Pegar para a UBS", "O que só tem aqui"],
	"sacola": ["Sacola", "Como funciona"],
}
const NOMES := {"ubs": "Farmácia da UBS", "central": "Farmácia Central", "sacola": "Sua sacola"}
const PASSOS := ["1. O paciente sai da consulta e espera no balcão da farmácia da UBS.",
	"2. Tem o remédio? Clique em Entregar. Ele sai da prateleira, e o paciente vai para casa.",
	"3. Acabou? Atravesse a rua, pegue as caixas na Farmácia Central e volte. Elas vêm na sua sacola.",
	"4. No balcão da UBS, guarde a sacola na prateleira. Dá para entregar direto dela também.",
	"5. Sem pressa? Peça por telefone, no balcão. Chega sozinho no próximo dia útil.",
	"6. Se o remédio não vem à UBS, mande o paciente à Farmácia Central, onde ele compra.",
	"Mandar comprar o que a UBS recebe custa 1 de prestígio. Deixar alguém sem atendimento também."]

var agenda: Agenda
var onde := "ubs"
var parte := ""
var folha: Control
var recado: Label
var f: Farmacia

func _ready() -> void:
	f = agenda.farmacia
	montar(NOMES[onde], Rect2(8, 8, 624, 344))
	r_hora.hide()
	var x := 12.0
	for p: String in PARTES[onde]:
		botao(p, Rect2(x, 34, 180, 28), abrir.bind(p)).set_meta("parte", p)
		x += 184
	if onde != "sacola":
		var b := botao("Como funciona", Rect2(440, 8, 118, 22), abrir.bind("Como funciona"))
		justo(b)
		b.set_meta("parte", "Como funciona")
	recado = rotulo("", Vector2(12, 318), 600)
	var comeco: String = PARTES[onde][0]
	if onde == "ubs":
		comeco = {"guardar": PARTES.ubs[1], "repor": PARTES.ubs[2], "": PARTES.ubs[2]}.get(f.proximo()[0], comeco)
	abrir(comeco)

func abrir(p: String, aviso := "") -> void:
	parte = p
	corpo = null
	recado.text = aviso
	if folha:
		folha.queue_free() # quem chamou pode ser um botão daqui de dentro
		folha.hide()
	for b: Button in find_children("*", "Button", false, false):
		if b.has_meta("parte"):
			pintar(b, COR if b.get_meta("parte") == p else VAZIO)
			match b.get_meta("parte"):
				"Entregar ao paciente": b.text = "Entregar ao paciente" + _conta(f.receitas.size())
				"Guardar na prateleira": b.text = "Guardar na prateleira" + _conta(f.na_sacola())
	folha = Control.new()
	folha.size = size
	folha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(folha)
	corpo = folha
	match p:
		"Entregar ao paciente": _entregas()
		"Guardar na prateleira": _guardar()
		"Pedir por telefone": _telefone()
		"Pegar para a UBS": _pegar()
		"O que só tem aqui": _fora_do_sus()
		"Sacola": _sacola()
		"Como funciona": _explicar()
	corpo = null

func _conta(n: int) -> String:
	return " (%d)" % n if n else ""

func _caixas(n: int) -> String:
	return "1 caixa" if n == 1 else "%d caixas" % n

func _frase(texto: String) -> void: # o que se faz nesta página
	rotulo(texto, Vector2(12, 68), 600).add_theme_color_override("font_color", TITULO)

func _fila(lista: Node) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	lista.add_child(h)
	return h

func _texto(t: String, h: Node, cor := TINTA) -> Label:
	var l := linha(t, h, cor)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l

func _nome(r: String, largura: float, h: Node) -> void: # clicar diz para que serve
	botao(r, Rect2(0, 0, largura, 26), func() -> void: recado.text = "%s: %s" % [r, Farmacia.descricao(r)], h).alignment = HORIZONTAL_ALIGNMENT_LEFT

# ---------- UBS: entregar
func _entregas() -> void:
	if f.receitas.is_empty():
		_frase("Ninguém espera remédio agora. Quem sai da consulta com receita vem para cá.")
		return
	_frase("Quem está no balcão e o que cada um veio buscar:")
	var lista := coluna(Rect2(12, 90, 600, 224))
	for x: Dictionary in f.receitas:
		var h := _fila(lista)
		rosto(agenda.pacientes[x.id].retrato, 32, Vector2.ZERO, h)
		_texto(" " + agenda.pacientes[x.id].nome, h, Color("5d4180"))
		for r: String in x.itens:
			_receita(x, r, _fila(lista))

func _receita(x: Dictionary, r: String, h: Node) -> void:
	if x.itens[r] != "":
		_texto("   %s: %s" % [r, "entregue" if x.itens[r] == Farmacia.ENTREGUE else "vai comprar na Farmácia Central"], h, APAGADO)
	elif f.tem(r) + f.levo(r) > 0:
		_texto("   %s: %s" % [r, "tem %s na prateleira" % _caixas(f.tem(r)) if f.tem(r) else "tem %s na sua sacola" % _caixas(f.levo(r))], h)
		pintar(botao("Entregar remédio", Rect2(0, 0, 160, 26), _entregar.bind(x.id, r), h), COR)
	else:
		_texto("   %s: %s" % [r, "acabou. Busque na Farmácia Central, ou:" if Farmacia.do_sus(r) else "não vem à UBS"], h, ALERTA)
		botao("Mandar comprar" if Farmacia.do_sus(r) else "Mandar à Central", Rect2(0, 0, 160, 26), _enviar.bind(x.id, r), h)

func _entregar(id: String, r: String) -> void:
	f.entregar(id, r)
	_depois(id, "Você entregou %s." % r)

func _enviar(id: String, r: String) -> void:
	agenda.mandar_para_central(id, r)
	_depois(id, "%s vem à UBS, e a pessoa vai ter que pagar. Prestígio: -1." % r if Farmacia.do_sus(r) else "")

func _depois(id: String, aviso: String) -> void:
	var destino := f.concluir(id)
	if destino != "":
		liberou.emit(id, destino == Farmacia.CENTRAL)
		aviso += " %s %s" % [agenda.pacientes[id].nome, "vai à Farmácia Central." if destino == Farmacia.CENTRAL else "vai para casa."]
	abrir(parte, aviso.strip_edges())

# ---------- UBS: guardar
func _guardar() -> void:
	if f.sacola.is_empty():
		_frase("Sua sacola está vazia. Pegue remédios na Farmácia Central, do outro lado da rua.")
		return
	_frase("Tire da sacola e ponha na prateleira da UBS:")
	pintar(botao("Guardar tudo", Rect2(452, 66, 160, 26), _guardei.bind(""), folha), COR)
	var lista := coluna(Rect2(12, 98, 600, 216))
	for r: String in f.sacola:
		var h := _fila(lista)
		_nome(r, 210, h)
		_texto("%d na sacola, %d de %d na prateleira" % [f.levo(r), f.tem(r), Farmacia.cabe(r)], h)
		botao("Guardar", Rect2(0, 0, 90, 26), _guardei.bind(r), h).disabled = f.tem(r) >= Farmacia.cabe(r)

func _guardei(r: String) -> void:
	var n := f.guardar_tudo() if r == "" else f.guardar_remedio(r)
	var aviso := "%s na prateleira." % _caixas(n)
	abrir(parte, aviso + (" O que não coube continua na sacola." if (r == "" and f.na_sacola()) or f.levo(r) else ""))

# ---------- UBS: pedir
func _telefone() -> void:
	_frase("Chega sozinho no próximo dia útil. Nesta entrega: %d de %d caixas." % [f.na_entrega(agenda.hoje), Farmacia.ENTREGA])
	var lista := coluna(Rect2(12, 90, 600, 224))
	for r: String in f.por_falta():
		var h := _fila(lista)
		_nome(r, 210, h)
		var chega := f.a_caminho(r)
		_texto("tem %d de %d%s" % [f.tem(r), Farmacia.cabe(r), ", vão chegar %d" % chega if chega else ""], h, ALERTA if chega == 0 and f.tem(r) * 4 <= Farmacia.cabe(r) else TINTA)
		for n: int in [5, 10]:
			botao("Pedir %d" % n, Rect2(0, 0, 80, 26), _pedi.bind(r, n), h).disabled = f.pode_pedir(r, n, agenda.hoje) == 0

func _pedi(r: String, n: int) -> void:
	var veio := f.pedir(r, n, agenda.hoje)
	_de_novo("Pedido: %s de %s.%s" % [_caixas(veio), r, "" if veio == n else " Mais que isso não cabe."])

func _de_novo(aviso: String) -> void: # a mesma página, sem perder a rolagem
	var onde_estava: int = folha.find_children("*", "ScrollContainer", true, false)[0].scroll_vertical
	abrir(parte, aviso)
	var rolo: ScrollContainer = folha.find_children("*", "ScrollContainer", true, false)[0]
	await get_tree().process_frame
	if is_instance_valid(rolo):
		rolo.scroll_vertical = onde_estava

# ---------- Central
func _pegar() -> void:
	_frase("Ponha na sacola e leve para a UBS:")
	pintar(botao("Pegar o que falta", Rect2(244, 66, 156, 26), _peguei.bind("", 0), folha), COR)
	var lista := coluna(Rect2(12, 98, 392, 216))
	for r: String in f.por_falta():
		var h := _fila(lista)
		_nome(r, 146, h)
		_texto("UBS: %d de %d" % [f.tem(r), Farmacia.cabe(r)], h, ALERTA if f.tem(r) * 4 <= Farmacia.cabe(r) else TINTA)
		for n: int in [1, 5]:
			var b := botao("Pegar %d" % n, Rect2(0, 0, 62, 26), _peguei.bind(r, n), h)
			justo(b)
			b.disabled = f.na_sacola() >= Farmacia.SACOLA
	var s := Panel.new()
	s.position = Vector2(412, 66)
	s.size = Vector2(200, 248)
	s.add_theme_stylebox_override("panel", caixa(Color("d8f0dc"), 2))
	folha.add_child(s)
	icone("sacola", Vector2(8, 7), s)
	var t := Label.new()
	t.position = Vector2(30, 6)
	t.text = "Sacola: %d de %d" % [f.na_sacola(), Farmacia.SACOLA]
	s.add_child(t)
	var dentro := coluna(Rect2(8, 30, 184, 210), s)
	if f.sacola.is_empty():
		linha("Vazia.", dentro, APAGADO)
	for r: String in f.sacola:
		var h := _fila(dentro)
		_texto("%d %s" % [f.levo(r), r], h)
		var b := botao("Tirar", Rect2(0, 0, 46, 24), _tirei.bind(r), h)
		justo(b)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER

func _peguei(r: String, n: int) -> void:
	var veio := f.pegar_o_que_falta() if r == "" else f.pegar(r, n)
	var aviso := "Na sacola: mais %s%s." % [_caixas(veio), " de " + r if r != "" else ""]
	if veio == 0:
		aviso = "A sacola está cheia." if f.na_sacola() >= Farmacia.SACOLA else "Nada está em falta na UBS."
	_de_novo(aviso + (" Agora leve ao balcão da farmácia da UBS." if veio else ""))

func _tirei(r: String) -> void:
	f.devolver(r)
	_de_novo("%s voltou para a loja." % r)

func _fora_do_sus() -> void:
	_frase("Estes não vêm à UBS. O paciente vem comprar aqui quando você manda, no balcão da UBS:")
	var lista := coluna(Rect2(12, 104, 600, 180))
	for r: String in Farmacia.dados.fora:
		linha("%s. %s" % [r, Farmacia.dados.fora[r]], lista)
	recado.text = Farmacia.dados.fonte

# ---------- sacola e ajuda
func _sacola() -> void:
	if f.sacola.is_empty():
		_frase("Você não carrega nada. Pegue remédios na Farmácia Central, do outro lado da rua.")
		return
	_frase("Você carrega %s. Cabem %d." % [_caixas(f.na_sacola()), Farmacia.SACOLA])
	var lista := coluna(Rect2(12, 92, 600, 222))
	for r: String in f.sacola:
		linha("%s de %s. Na UBS: %d de %d." % [_caixas(f.levo(r)), r, f.tem(r), Farmacia.cabe(r)], lista)
	recado.text = "Guarde no balcão da farmácia da UBS."

func _explicar() -> void:
	var lista := coluna(Rect2(12, 72, 600, 240))
	lista.add_theme_constant_override("separation", 5)
	for t: String in PASSOS:
		linha(t, lista)
