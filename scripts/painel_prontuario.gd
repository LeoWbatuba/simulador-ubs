extends Computador
# Prontuário: a ficha de anamnese do curso na primeira consulta, SOAP nos retornos, e o corretor de etapas.
# Os achados à direita seguem a dificuldade: só os da página aberta, todos fora de ordem, ou nenhum.
signal recomecou

const GRUPOS := {"Início": ["identificacao", "Início"], "Int. Sintomatológico": ["gerais", "Sintomas"], "Antecedentes": ["patologicos", "Anteced."],
	"Exame Físico": ["fisico", "Ex. físico"], "Conclusão": ["hipoteses", "Conclusão"], "Histórico": ["historico", "Histórico"], "Evolução (SOAP)": ["prontuario", "Evolução"]}
const CASAS := {"Identificação": ["identificacao"], "Queixa Principal": ["queixa"], "HDA": ["hda"],
	"Sintomas Gerais": ["gerais", "Gerais"], "Pele e Fâneros": ["pele", "Pele"], "Olhos": ["olhos"], "Ouvidos": ["ouvidos"], "Nariz": ["nariz"],
	"Boca e Garganta": ["boca", "Boca"], "Respiratório": ["respiratorio", "Respirat."], "Cardiovascular": ["cardio", "Cardio"], "Digestório": ["digestorio"],
	"Urinário": ["urinario"], "Genital Feminino": ["genital", "Genital"], "Genital Masculino": ["genital", "Genital"],
	"Osteoarticular e Muscular": ["osteo", "Osteo"], "Neurológico": ["neuro", "Neuro"], "Psíquico": ["psiquico"], "Outros": ["outros"],
	"Antecedentes Pessoais": ["pessoais", "Pessoais"], "Antecedentes Patológicos": ["patologicos", "Patológ."], "Antecedentes Familiares": ["familiares", "Familiares"],
	"Hábitos de Vida": ["habitos", "Hábitos"], "Inspeção": ["inspecao"], "Medidas e Sinais Vitais": ["medidas", "Medidas"], "Ex. Cardio": ["cardio", "Cardio"],
	"Ex. Pulmonar": ["respiratorio", "Pulmonar"], "Ex. Neurológico": ["martelo", "Neuro"], "Ex. Abdominal": ["abdominal", "Abdome"], "Disp. Invasivos": ["invasivos", "Invasivos"],
	"Hipóteses": ["hipoteses"], "Plano": ["plano"], "Consultas anteriores": ["historico"], "Subjetivo": ["dados"], "Objetivo": ["fisico"], "Avaliação": ["hipoteses"]}
const COMECADA := Color("fbeec2")
const COMPLETA := Color("c9ead9")
const FIM := 318.0 # onde acaba a área de escrita

static var onde := "" # a página em que você estava, para voltar a ela ao trocar de aba
static var _de := ""

var campo: TextEdit # texto livre
var formulario: Control # campos curtos
var linhas := {} # campo: LineEdit
var correcao: RichTextLabel
var pagina: Dictionary
var ultimo: LineEdit # campo curto que recebe o achado clicado
var grupos := {} # nome: botão do menu
var grupo_de := {} # página: grupo
var casas := {} # página: botão, só as do grupo aberto
var ver_todos := false # no simples, mostra também o que não é desta página
var r_titulo: Label
var r_achados: Label
var achados: VBoxContainer
var b_todos: Button
var b_recomecar: Button
var b_diagnostico: Button
var topo := 0.0

static func esquecer() -> void: # outro jogo
	_de = ""

func _ready() -> void:
	ligar()
	pessoa()
	var y := 132.0
	var grupo := ""
	for p: Dictionary in ficha.paginas:
		if p.has("grupo"):
			grupo = p.grupo
			grupos[grupo] = item("", GRUPOS[grupo][0], y, abrir.bind(p))
			y += 29
		grupo_de[p.nome] = grupo
	r_titulo = titulo("", Vector2(DIREITA + 2, 0))
	campo = editor(Rect2(DIREITA, 0, LARGURA, 0), "", "Escreva aqui. Se a pessoa negou, escreva que negou. Enter passa ao campo seguinte, Shift+Enter quebra a linha.")
	campo.gui_input.connect(_tecla.bind(campo))
	campo.text_changed.connect(func() -> void:
		if campo.editable:
			_escrever(pagina.nome, campo.text))
	campo.hide()
	formulario = Control.new()
	add_child(formulario)
	correcao = RichTextLabel.new()
	correcao.bbcode_enabled = true
	correcao.add_theme_color_override("default_color", TINTA)
	correcao.meta_clicked.connect(func(nome: Variant) -> void: abrir(_pagina(str(nome))))
	add_child(correcao)
	r_achados = titulo("", Vector2(450, 0))
	achados = coluna(Rect2(448, 0, 184, 0))
	b_todos = botao("", Rect2(448, 323, 184, 26), _virar_todos)
	var c := item("Corrigir", "certo", 294, corrigir)
	if ficha.esconde_achados():
		c.disabled = true
		c.text = "Corrigir no fim"
	var pasta := item("Abrir pasta", "prontuario", 323, _abrir_pasta)
	if ficha.conduta: # consulta encerrada: só falta completar o texto
		rotulo("Encerrada. O texto ainda muda.", Vector2(DIREITA + 2, 329))
	else:
		pasta.icon = null
		pasta.text = "Pasta"
		pasta.custom_minimum_size.x = 62
		pasta.size.x = 62
		b_recomecar = botao("Recomeçar", Rect2(74, 323, 82, 27), _recomecar)
		b_diagnostico = botao("Ir para o diagnóstico", Rect2(DIREITA, 323, 170, 26), pediu_aba.emit.bind("Diagnóstico"))
		b_diagnostico.icon = load("res://arte/icones/diagnostico.png")
		b_diagnostico.focus_mode = Control.FOCUS_ALL
		b_diagnostico.focus_entered.connect(func() -> void: pintar(b_diagnostico, cor))
		b_diagnostico.focus_exited.connect(func() -> void: pintar(b_diagnostico, VAZIO))
	var chave := "%s/%d" % [ficha.pasta, ficha.numero]
	abrir(_pagina(onde if _de == chave else ""))
	_de = chave

func fechar() -> void:
	guardar()
	super()

func _pagina(nome: String) -> Dictionary:
	for p: Dictionary in ficha.paginas:
		if p.nome == nome:
			return p
	return ficha.paginas[0]

func abrir(p: Dictionary) -> void:
	guardar()
	pagina = p
	onde = p.nome
	ver_todos = false
	ultimo = null
	_montar_casas()
	r_titulo.text = Ficha.titulo(p)
	var larga: bool = p.has("leitura") or ficha.esconde_achados()
	var area := Rect2(DIREITA, topo, LARGURA if larga else 280.0, FIM - topo)
	var curta := p.has("campos")
	for c: Control in [campo, formulario]:
		c.position = area.position
		c.size = area.size
	campo.visible = not curta
	formulario.visible = curta
	correcao.hide()
	r_achados.visible = not larga
	achados.get_parent().visible = not larga
	b_todos.visible = not larga and ficha.dificuldade == "simples" and p.nome not in ficha.conclusao()
	achados.get_parent().position.y = topo
	achados.get_parent().size = Vector2(184, FIM - topo)
	if curta:
		_montar_campos(area)
	else:
		campo.editable = not p.has("leitura")
		campo.text = ficha.prontuario[p.nome] if campo.editable else ficha.anteriores()
		campo.grab_focus()
	_listar_achados()
	_marcar()

func guardar() -> void: # o aviso de mudança do editor chega atrasado
	if campo.visible and campo.editable:
		ficha.prontuario[pagina.nome] = campo.text

func _montar_casas() -> void: # as páginas do grupo, em uma ou duas fileiras
	for b: Button in casas.values():
		b.queue_free()
	casas.clear()
	var minhas := ficha.paginas.filter(func(p: Dictionary) -> bool: return grupo_de[p.nome] == grupo_de[pagina.nome])
	var por_linha := 5 if minhas.size() > 8 else 4 if minhas.size() > 5 else minhas.size()
	var passo := minf(floorf((LARGURA + 2) / por_linha), 158)
	var i := 0
	for p: Dictionary in minhas:
		var b := botao(CASAS[p.nome][-1] if CASAS[p.nome].size() > 1 else p.nome, Rect2(DIREITA + (i % por_linha) * passo, 38 + (i / por_linha) * 26, passo - 2, 24), abrir.bind(p))
		b.icon = load("res://arte/icones/%s.png" % CASAS[p.nome][0])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override("h_separation", 2)
		justo(b)
		casas[p.nome] = b
		i += 1
	topo = 38 + ceilf(minhas.size() / float(por_linha)) * 26 + 18
	r_titulo.position.y = topo - 18
	r_achados.position.y = topo - 18

func _montar_campos(area: Rect2) -> void:
	for filho in formulario.get_children():
		filho.queue_free()
	linhas.clear()
	var passo := minf(27, area.size.y / pagina.campos.size())
	var y := 0.0
	for s: String in pagina.campos:
		var l := Label.new()
		l.text = s
		l.position = Vector2(2, y + 3)
		formulario.add_child(l)
		var e := LineEdit.new()
		e.text = ficha.prontuario[s]
		e.position = Vector2(118, y)
		e.size = Vector2(area.size.x - 118, passo - 1)
		e.text_changed.connect(func(t: String) -> void: _escrever(s, t))
		e.focus_entered.connect(func() -> void:
			ultimo = e
			_listar_achados())
		e.gui_input.connect(_tecla.bind(e))
		formulario.add_child(e)
		linhas[s] = e
		y += passo
	linhas[pagina.campos[0]].grab_focus()

# ---------- escrever em sequência
func _tecla(e: InputEvent, em: Control) -> void: # Enter e Tab seguem para o próximo campo, Shift+Tab volta
	if not e is InputEventKey or not e.pressed:
		return
	var enter: bool = e.keycode in [KEY_ENTER, KEY_KP_ENTER]
	if not enter and e.keycode != KEY_TAB:
		return
	em.accept_event()
	if enter and e.shift_pressed:
		if em == campo and campo.editable:
			campo.insert_text_at_caret("\n")
	elif not e.echo: # segurar a tecla não atravessa o prontuário
		seguir.call_deferred(-1 if e.shift_pressed else 1)

func seguir(passo: int) -> void: # na ordem do menu; no fim de uma página, abre a vizinha
	var todos := []
	for p: Dictionary in ficha.paginas:
		if not p.has("leitura"):
			for s: String in Ficha.secoes(p):
				todos.append([p, s])
	var aqui: Variant = linhas.find_key(ultimo) if pagina.has("campos") and ultimo else Ficha.secoes(pagina)[0]
	var n := passo
	for i in todos.size():
		if todos[i][0].nome == pagina.nome and todos[i][1] == aqui:
			n += i
	if n < 0:
		return
	if n >= todos.size(): # acabou: outro Enter abre o diagnóstico
		if b_diagnostico:
			b_diagnostico.grab_focus()
		return
	if todos[n][0].nome != pagina.nome:
		abrir(todos[n][0])
	if pagina.has("campos"):
		var e: LineEdit = linhas[todos[n][1]]
		e.grab_focus()
		e.caret_column = e.text.length()
	else:
		campo.set_caret_line(campo.get_line_count() - 1)
		campo.set_caret_column(campo.get_line(campo.get_line_count() - 1).length())

# ---------- achados
func _listar_achados() -> void:
	for b in achados.get_children():
		b.queue_free()
	if ficha.esconde_achados() or pagina.has("leitura"):
		return
	var lista: Array = ficha.achados.duplicate()
	r_achados.text = "Achados"
	var do_campo := []
	if ficha.dificuldade == "media": # sempre a mesma desordem, para dar para procurar
		r_achados.text = "Achados, fora de ordem"
		var ordem := {}
		for a: String in lista:
			ordem[a] = hash(a + ficha.pasta + str(ficha.numero))
		lista.sort_custom(func(a: String, b: String) -> bool: return ordem[a] < ordem[b])
	elif ficha.dificuldade == "simples" and pagina.nome not in ficha.conclusao():
		var daqui := lista.filter(func(a: String) -> bool: return ficha.cabe(a).any(func(s: String) -> bool: return s in Ficha.secoes(pagina)))
		r_achados.text = "Todos os achados" if ver_todos else "Achados desta página"
		b_todos.text = "Só os desta página" if ver_todos else "Ver todos (%d)" % lista.size()
		if not ver_todos:
			lista = daqui
		if ultimo: # o que serve ao campo em que você está vem primeiro
			do_campo = daqui.filter(func(a: String) -> bool: return linhas.find_key(ultimo) in ficha.cabe(a))
			lista = do_campo + lista.filter(func(a: String) -> bool: return a not in do_campo)
	for a: String in lista:
		var b := botao(a, Rect2(0, 0, 170, 40), inserir.bind(a), achados)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.clip_text = false
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if a in do_campo:
			pintar(b, Color("ffe2ad"))
	if lista.is_empty():
		linha("Nada sobre isto ainda. Pergunte ou examine antes de escrever." if ficha.conduta.is_empty() else "Você não perguntou nem examinou nada daqui.", achados, APAGADO)

func _virar_todos() -> void:
	ver_todos = not ver_todos
	_listar_achados()

func _escrever(secao: String, t: String) -> void:
	ficha.prontuario[secao] = t
	_marcar()

func inserir(a: String) -> void:
	if correcao.visible or pagina.has("leitura"):
		return
	if pagina.has("campos"):
		var s: String = linhas.find_key(ultimo)
		var t := a.get_slice(": \"", 1).trim_suffix("\"") if a.contains(": \"") else a # num campo curto, o nome da pergunta sobra
		if ficha.dificuldade == "simples":
			var certos: Array = pagina.campos.filter(func(x: String) -> bool: return x in ficha.cabe(a))
			var vazios := certos.filter(ficha.vazia)
			if vazios and s not in vazios: # vai para o campo certo que ainda está vazio
				s = vazios[0]
			elif certos and s not in certos:
				s = certos[0]
			if Ficha.valor(a, s) != "":
				t = Ficha.valor(a, s)
		var e: LineEdit = linhas[s]
		if not e.text.contains(t):
			e.text = (e.text + " " + t).strip_edges()
		_escrever(s, e.text)
		e.grab_focus()
		e.caret_column = e.text.length()
		return
	if campo.text != "" and not campo.text.ends_with("\n"):
		campo.text += "\n"
	campo.text += a
	campo.set_caret_line(campo.get_line_count() - 1)
	campo.set_caret_column(campo.get_line(campo.get_line_count() - 1).length())
	campo.grab_focus()
	_escrever(pagina.nome, campo.text)

func corrigir() -> void:
	guardar()
	for c: Control in [campo, formulario, r_achados, achados.get_parent(), b_todos]:
		c.hide()
	r_titulo.text = "Correção"
	correcao.position = Vector2(DIREITA + 2, topo)
	correcao.size = Vector2(LARGURA - 4, FIM - topo)
	correcao.text = Corretor.em_bbcode(ficha)
	correcao.scroll_to_line(0)
	correcao.show()
	_marcar()

func _marcar() -> void: # verde completa, amarela começada; o menu conta quantas páginas já têm algo
	var prontas := {}
	var total := {}
	for p: Dictionary in ficha.paginas:
		var g: String = grupo_de[p.nome]
		var s := Ficha.secoes(p)
		var vazias := s.filter(func(x: String) -> bool: return ficha.vazia(x) and not ficha.opcional(x)).size()
		var alguma := s.any(func(x: String) -> bool: return not ficha.vazia(x))
		total[g] = total.get(g, 0) + int(not p.has("leitura"))
		prontas[g] = prontas.get(g, 0) + int(alguma)
		if casas.has(p.nome):
			pintar(casas[p.nome], cor if p.nome == pagina.nome and not correcao.visible else COMPLETA if alguma and vazias == 0 else COMECADA if alguma else VAZIO)
	for g: String in grupos:
		grupos[g].text = "%s%s" % [GRUPOS[g][1], "  %d/%d" % [prontas[g], total[g]] if total[g] else ""]
		pintar(grupos[g], cor if g == grupo_de[pagina.nome] else COMPLETA if total[g] and prontas[g] == total[g] else VAZIO)

func _recomecar() -> void:
	if b_recomecar.text != "Confirma?":
		b_recomecar.text = "Confirma?"
		r_titulo.text = "Limpa esta consulta e guarda uma cópia."
		return
	if ficha.recomecar():
		campo.hide() # senão o texto antigo voltaria ao fechar
		recomecou.emit()
	else:
		r_titulo.text = "Não consegui guardar a cópia. Nada mudou."

func _abrir_pasta() -> void:
	ficha.salvar()
	OS.shell_open(ProjectSettings.globalize_path(ficha.pasta))
