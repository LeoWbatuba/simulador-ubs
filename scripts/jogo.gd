extends Node2D
# Liga o dia na UBS, vista de cima, à consulta em primeira pessoa.

const DICAS := {
	"paciente": "Conversar", "papel": "Escrever no papel", "computador": "Abrir prontuário",
	"esfigmo": "Medir a pressão", "estetoscopio": "Examinar", "balanca": "Pesar e medir",
	"resultados": "Ver resultados", "armario": "Ver medicamentos", "cadeira": "Sentar", "maca": "Examinar na maca",
}
const EXAMES_NA_MACA := {"Ausculta cardíaca": "ausculta", "Ausculta pulmonar": "torax", "Abdome": "abdome",
	"Pernas": "pernas", "Medida das panturrilhas": "pernas", "Pulsos dos pés": "pernas",
	"Veias do pescoço": "pescoco", "Pulso do pescoço": "pescoco", "Traqueia e pescoço": "pescoco", "Pescoço e axilas": "pescoco", "Pescoço": "pescoco",
	"Garganta": "garganta", "Garganta e nariz": "garganta", "Boca e pescoço": "garganta", "Marcha": "marcha", "Reflexos": "reflexos", Maos.MAOS: "maos", Ficha.EM_PE: "pressao"} # exame: a tela em que se faz
const PRECISA_DE_GENTE := ["papel", "esfigmo", "estetoscopio", "balanca", "maca"]
const TELAS := {"Agenda": "agenda", "Prontuário": "prontuario", "Exames": "exames", "Diagnóstico": "conduta", "Plano": "conduta", "Devolutiva": "devolutiva"}
const TECLAS := {KEY_W: Vector2(0, -1), KEY_UP: Vector2(0, -1), KEY_S: Vector2(0, 1), KEY_DOWN: Vector2(0, 1),
	KEY_A: Vector2(-1, 0), KEY_LEFT: Vector2(-1, 0), KEY_D: Vector2(1, 0), KEY_RIGHT: Vector2(1, 0)}
const SENSIBILIDADE := 0.045 # graus por ponto que o mouse andou na mesa, igual em qualquer tamanho de janela
const MINUTOS_DA_MACA := 0.5 # ir, trocar de roupa e deitar; o relógio não anda durante a cena
const CORRENDO := 2.8 # vezes mais rápido que andando

@export var raiz_dos_dados := "user://pacientes"
@export var semente := 0
@export var desenvolvedor := false
var agenda: Agenda
var ficha: Ficha # nula quando não há ninguém no consultório
var sala: Sala
var unidade: Unidade # a sala de espera, a recepção e a entrada
var aguardando := false # alguém foi chamado, e a consulta só começa com os dois sentados
var tela: TextureRect
var aviso := 0.0
var painel: Painel
var ajuda_aberta: Ajuda
var fala := -1
var caixa_fala: Panel
var texto_fala: Label
var nome_fala: Label
var dica: Label
var mira: ColorRect
var atalho: Label
var recado: Label # alguém bate à porta; aparece por cima de tudo
var r_teste: Label
var som: AudioStreamPlayer
var pressao := 0 # a última que já foi avisada
var relogio: Relogio
var guia: GuiaDaFarmacia # o próximo passo e o que há na sacola
var cortina: Panel
var r_cortina: Label
var em_transicao := false
var _fala_da_saida := "" # o que você disse a quem ficou na sala antes de correr para a urgência
var _urgencia_atual: Urgencia # quem está passando mal agora; continua de onde parou se você sair da sala
var em_vista := ""
var _avisou_da_farmacia := false
var relogio_parado := false # só no modo desenvolvedor

func _ready() -> void:
	for t in ["conduta", "prontuario"]:
		load("res://scripts/painel_%s.gd" % t).esquecer()
	agenda = Agenda.new(raiz_dos_dados, semente)
	sala = Sala.new()
	add_child(sala)
	unidade = Unidade.new()
	unidade.agenda = agenda
	unidade.sala = sala
	unidade.chegou_ao_balcao.connect(func(id: String) -> void: _chamar_atencao("%s espera remédio no balcão da farmácia." % agenda.pacientes[id].nome))
	sala.unidade = unidade
	sala.add_child(unidade)
	_montar_tela()
	var j := Janela.new()
	j.mudou.connect(_ajustar)
	add_child(j)
	if agenda.atual != "":
		_receber(agenda.abrir(agenda.visita_atual()))
		sentar_os_dois()
	else:
		ir_para_a_ubs(not agenda.aberta)
		if not agenda.aberta:
			avisar("UBS", "Ainda fechada. Abra a porta da frente para começar o dia. Esc abre o menu.")
	arrumar_bandeja()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if desenvolvedor:
		r_teste = _rotulo_solto(Painel.criar_tema(), Vector2(8, 4) - Janela.sobra, HORIZONTAL_ALIGNMENT_LEFT)
		r_teste.text = "Modo de teste [F2]"
		abrir_teste.call_deferred()

func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_WM_CLOSE_REQUEST and agenda:
		_salvar()

func _salvar() -> bool:
	if (ficha and not ficha.salvar()) or not agenda.salvar():
		avisar("Atenção", "Não consegui salvar.")
		push_error("Falha ao salvar em " + raiz_dos_dados)
		return false
	return true

func _novo_jogo() -> void:
	_salvar()
	if not Agenda.arquivar(raiz_dos_dados):
		painel.aviso.text = "Não consegui guardar o jogo de agora. Nada mudou."
		return
	var nova := Agenda.new(raiz_dos_dados, semente)
	nova.dificuldade = agenda.dificuldade
	nova.salvar()
	set_physics_process(false)
	agenda = null # o que estava aberto já foi guardado
	Inicio.abrir_jogo(get_tree(), raiz_dos_dados, desenvolvedor)

func _sair_do_jogo(para_o_inicio: bool) -> void:
	if not _salvar():
		painel.aviso.text = "Não consegui salvar, então não saí."
	elif para_o_inicio:
		agenda = null
		set_physics_process(false)
		get_tree().change_scene_to_file("res://cenas/inicio.tscn")
	else:
		get_tree().quit()

func _montar_tela() -> void:
	tela = TextureRect.new()
	tela.texture = sala.get_texture()
	tela.stretch_mode = TextureRect.STRETCH_SCALE
	tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/pixel.gdshader")
	tela.material = m
	add_child(tela)
	var tema := Painel.criar_tema()
	mira = ColorRect.new()
	mira.size = Vector2(4, 4)
	mira.position = Vector2(318, 178)
	mira.color = Painel.PAPEL
	mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mira)
	dica = _rotulo_solto(tema, Vector2(0, 196), HORIZONTAL_ALIGNMENT_CENTER)
	caixa_fala = Panel.new()
	caixa_fala.theme = tema
	caixa_fala.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caixa_fala)
	var nome := Label.new()
	nome_fala = nome
	nome.add_theme_color_override("font_color", Color("5d4180"))
	caixa_fala.add_child(nome)
	texto_fala = Label.new()
	caixa_fala.add_child(texto_fala)
	caixa_fala.hide()
	relogio = Relogio.new()
	relogio.agenda = agenda
	add_child(relogio)
	guia = GuiaDaFarmacia.new()
	guia.agenda = agenda
	guia.topo = 24.0 if desenvolvedor else 6.0
	add_child(guia)
	atalho = _rotulo_solto(tema, Vector2.ZERO, HORIZONTAL_ALIGNMENT_LEFT)
	atalho.text = "[Shift] Andar mais rápido    [F] Já sentar os dois"
	atalho.hide()
	recado = Label.new()
	recado.theme = tema
	recado.size = Vector2(420, 28)
	recado.z_index = 5
	recado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	recado.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	recado.add_theme_stylebox_override("normal", Painel.caixa(Color("ffe2ad"), 2))
	recado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(recado)
	recado.hide()
	som = AudioStreamPlayer.new()
	add_child(som)
	cortina = Panel.new()
	cortina.theme = tema
	cortina.add_theme_stylebox_override("panel", Painel.caixa(Painel.TINTA, 0))
	cortina.z_index = 10
	cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cortina)
	r_cortina = Label.new()
	r_cortina.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r_cortina.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r_cortina.add_theme_color_override("font_color", Painel.PAPEL)
	cortina.add_child(r_cortina)
	cortina.hide()

func _ajustar(sobra: Vector2) -> void: # o desenho fica no meio; cenário, fala, relógio e avisos vão até a borda
	position = sobra
	Janela.cenario(tela, sala)
	Janela.preencher(cortina)
	r_cortina.size = cortina.size
	caixa_fala.position = Vector2(-sobra.x, 300 + sobra.y)
	caixa_fala.size = Vector2(640 + sobra.x * 2.0, 60)
	nome_fala.position = Vector2(14 + sobra.x, 8)
	texto_fala.position = Vector2(14 + sobra.x, 29)
	recado.position = Vector2(110, 4 - sobra.y)
	if r_teste:
		r_teste.position = Vector2(8, 4) - sobra

func _rotulo_solto(tema: Theme, onde: Vector2, alinhar: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.theme = tema
	l.position = onde
	l.size = Vector2(640, 20)
	l.horizontal_alignment = alinhar
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_color", Painel.PAPEL)
	l.add_theme_color_override("font_outline_color", Painel.TINTA)
	l.add_theme_constant_override("outline_size", 6)
	add_child(l)
	return l

func direcao() -> Vector2: # teclas físicas, para valer em qualquer teclado
	var d := Vector2.ZERO
	for t: Key in TECLAS:
		if Input.is_physical_key_pressed(t):
			d += TECLAS[t]
	return d.sign().normalized()

func ritmo() -> float:
	return CORRENDO if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0

# ---------- lugares
func usar_lugar(nome: String) -> void:
	match nome:
		"Recepção": computador("Agenda")
		"Farmácia": farmacia(false)
		"Farmácia Central": farmacia(true)
		"TV":
			if unidade.jornal.ligada:
				var p: Painel = load("res://scripts/painel_tv.gd").new()
				p.jornal = unidade.jornal
				_abrir(p)
			else:
				avisar("TV", "Desligada. O controle está no balcão da recepção.")
		"Controle": unidade.jornal.ligada = not unidade.jornal.ligada
		"Bebedouro":
			unidade.bebedouro.beber()
			_tocar("beber")
		"Saída": _porta_da_frente()
		_:
			if nome.begins_with("@"):
				chamar(nome.trim_prefix("@"))
			else:
				avisar(nome, Rua.AVISOS[nome] if Rua.AVISOS.has(nome) else Unidade.AVISOS[nome])

func dica_de(nome: String) -> String:
	if nome.begins_with("@"):
		return "Chamar " + agenda.pacientes[nome.trim_prefix("@")].nome if agenda.atual == "" else agenda.pacientes[nome.trim_prefix("@")].nome
	match nome:
		"porta": return "Fechar a porta" if sala.porta_aberta else "Abrir a porta"
		"cadeira": return "" if sala.sentado else DICAS.cadeira
		"maca": return "Continuar o exame" if sala.maca else DICAS.maca
		"computador": return "Ver a agenda" if ficha == null else DICAS.computador
		"resultados": return ["Bandeja de resultados, vazia", "Ver 1 resultado", "Ver %d resultados" % sala.na_bandeja][mini(sala.na_bandeja, 2)]
		"Recepção": return "Ver a agenda"
		"Farmácia": return {"entregar": "Entregar remédio", "guardar": "Guardar a sacola na prateleira", "faltou": "Atender no balcão", "mandar": "Atender no balcão"}.get(agenda.farmacia.proximo()[0], "Pedir remédio por telefone")
		"TV": return "Ver o jornal" if unidade.jornal.ligada else "TV desligada"
		"Controle": return "Desligar a TV" if unidade.jornal.ligada else "Ligar a TV"
		"Bebedouro": return "Tomar água"
		"Farmácia Central": return "Pegar remédio para a UBS"
		"Saída": return "Fechar a UBS" if agenda.aberta else "Abrir a UBS"
	return DICAS.get(nome, nome)

func farmacia(central: bool) -> void:
	_abrir(_painel_da_farmacia("central" if central else "ubs"))

func _painel_da_farmacia(onde: String) -> Painel:
	var p: Painel = load("res://scripts/painel_farmacia.gd").new()
	p.agenda = agenda
	p.onde = onde
	p.liberou.connect(unidade.liberar)
	return p

func ir_para_a_ubs(pela_rua := false) -> void: # de uma vez, sem andar
	sala.porta_aberta = true
	if pela_rua:
		sala.ir_para(Unidade.ENTRADA, Vector2(180, -6))
	else:
		sala.ir_para(Vector3(-1.2, 0, -3.5), Vector2(38, -6))

func sentar_os_dois() -> void: # de uma vez, sem andar
	unidade.recolher()
	if ficha and sala.paciente == null: # também quem está na balança
		sala.sentar(ficha.caso)
	sala.sentar_se()
	sala.cam.position = sala.lugar
	sala.cam.fov = Sala.FOV
	sala.porta_aberta = false
	aguardando = false

# ---------- quem passa mal na sala de espera
func _bater_na_porta(quem: String) -> void:
	agenda.urgencias.quando = -1.0 # ninguém bate duas vezes enquanto você decide
	var p: Painel = load("res://scripts/painel_batida.gd").new()
	p.quem = quem
	p.insistiu = agenda.urgencias.insistiu
	p.decidiu.connect(_depois_da_batida.bind(quem))
	_abrir(p)
	_tocar("batida")

func _depois_da_batida(agora: bool, atraso: float, fala: String, vinculo: int, quem: String) -> void:
	if ficha:
		ficha.vinculo += vinculo
	_fala_da_saida = fala
	if agora:
		call_deferred("_ir_para_a_urgencia", quem, atraso)
	else:
		agenda.urgencia_depois(5.0)

func _ir_para_a_urgencia(quem: String, atraso: float) -> void:
	if painel:
		_fechar_painel()
	if _urgencia_atual == null or _urgencia_atual.id != quem or _urgencia_atual.acabou:
		_urgencia_atual = Urgencia.new(quem, atraso)
	var u := _urgencia_atual
	var p: Painel = load("res://scripts/painel_urgencia.gd").new()
	p.urgencia = u
	p.agenda = agenda
	p.terminou.connect(_fim_da_urgencia.bind(u))
	p.fechado.connect(_voltar_da_urgencia.bind(u))
	_transicao("Sala de enfermagem", func() -> void: _abrir(p))

func _fim_da_urgencia(resultado: Dictionary, u: Urgencia) -> void:
	agenda.prestigio = clampi(agenda.prestigio + int(roundf(lerpf(-4.0, 5.0, float(resultado.nota)))), 0, 100)
	agenda.experiencia["Urgência"] = int(agenda.experiencia.get("Urgência", 0)) + (1 if float(resultado.nota) >= 0.6 else 0)
	agenda.urgencia_feita()
	_gastar_o_tempo_da_urgencia(u)

func _gastar_o_tempo_da_urgencia(u: Urgencia) -> void: # o relógio da UBS anda, mas a consulta parada não encurta por isso
	var minutos: float = (u.t - u.contado) / 60.0
	u.contado = u.t
	agenda.minuto += minutos
	if agenda.atual != "":
		agenda.chamado_as += minutos

func _voltar_da_urgencia(u: Urgencia) -> void:
	_gastar_o_tempo_da_urgencia(u)
	if not u.acabou: # você saiu da sala no meio: a técnica continua e logo chama de novo
		agenda.urgencia_depois(2.0)
	if agenda.atual == "" or ficha == null:
		return
	_transicao("De volta ao consultório", func() -> void:
		avisar(ficha.caso.nome, _fala_de_volta()), 0.8)

func _fala_de_volta() -> String:
	if _fala_da_saida.begins_with("Você explicou"):
		return "Tudo bem lá? A moça da recepção ficou aqui comigo."
	if _fala_da_saida.begins_with("Você disse"):
		return "Demorou um pouco. Achei que a gente ia ter que remarcar."
	return "Fiquei aqui sem saber o que estava acontecendo. Achei que a consulta tinha acabado."

func avisar(quem: String, texto: String) -> void:
	nome_fala.text = quem
	texto_fala.text = texto
	caixa_fala.show()
	aviso = 5.0

func _transicao(texto: String, acao: Callable, demora := 1.3) -> void: # a tela escurece, a cena muda, a tela volta
	em_transicao = true
	recado.hide()
	r_cortina.text = texto
	cortina.modulate.a = 1.0
	cortina.show()
	acao.call()
	var t := create_tween()
	t.tween_interval(demora)
	t.tween_property(cortina, "modulate:a", 0.0, 0.4)
	t.tween_callback(func() -> void:
		cortina.hide()
		em_transicao = false)

# ---------- o dia
func _porta_da_frente() -> void:
	if not agenda.aberta:
		agenda.abrir_ubs()
		unidade.atualizar()
		var faltas := agenda.farmacia.faltas()
		avisar("UBS", "Bom dia! Já está aberta. O computador do consultório 1 mostra quem chamar." if faltas.is_empty()
			else "Bom dia! Já está aberta. Na farmácia acabou %s%s." % [faltas[0].to_lower(), "" if faltas.size() == 1 else " e mais %d" % (faltas.size() - 1)])
		arrumar_bandeja()
		if sala.na_bandeja > 0:
			texto_fala.text = "Bom dia! Já está aberta. %s na bandeja da sua mesa.%s" % ["Chegou um resultado, e está" if sala.na_bandeja == 1 else "Chegaram %d resultados, e estão" % sala.na_bandeja, "" if faltas.is_empty() else " E a farmácia tem falta de remédio."]
	elif agenda.atual != "":
		avisar("UBS", "%s está no consultório. Encerre a consulta antes de fechar." % ficha.caso.nome)
	elif not agenda.pode_fechar():
		avisar("UBS", "Ainda há gente marcada para hoje. O computador e a recepção adiantam o relógio.")
	elif agenda.farmacia.receitas and not _avisou_da_farmacia:
		_avisou_da_farmacia = true
		avisar("UBS", "%s ainda espera remédio na farmácia. Clique de novo para fechar assim mesmo." % agenda.pacientes[agenda.farmacia.receitas[0].id].nome)
	else:
		_avisou_da_farmacia = false
		var dias := agenda.fechar_ubs()
		_transicao("%s\n\n%s" % [Agenda.por_extenso(agenda.hoje), ("No dia seguinte" if dias == 1 else "Passaram %d dias" % dias) + ("" if agenda.marcadas(agenda.de_hoje()) else ". Ninguém marcado")], func() -> void:
			unidade.atualizar()
			ir_para_a_ubs(true))

func chamar(id: String) -> void:
	if agenda.atual != "":
		avisar("UBS", "%s ainda está no consultório." % ficha.caso.nome)
		return
	if unidade.esperando.has(id) and unidade.esperando[id].position.z < Unidade.ENTRADA.z:
		avisar("UBS", "%s ainda está entrando." % agenda.pacientes[id].nome)
		return
	var f := agenda.chamar(id)
	if f == null:
		return
	_receber(f)
	agenda.sortear_urgencia(id) # alguém pode passar mal na sala de espera no meio desta consulta
	recado.hide()
	aguardando = true
	sala.porta_aberta = true
	unidade.chamar(id)
	avisar("Você", "%s?" % f.caso.nome)

func _esperar_sentar() -> void: # a consulta começa, e a porta se fecha, quando os dois estão sentados
	if unidade.chegaram():
		unidade.recolher()
		sala.sentar(ficha.caso)
	if sala.paciente and (sala.sentado or painel or fala >= 0): # conversar em pé também conta
		aguardando = false
		sala.porta_aberta = false

func _receber(f: Ficha) -> void:
	ficha = f
	for v in f.verbetes: # de antes de o caderno ser um só
		if v not in agenda.verbetes:
			agenda.verbetes.append(v)
	f.gastou.connect(agenda.gastar)
	fala = -1

func _encerrar(conduta: Dictionary) -> void:
	_voltar_da_balanca()
	var c := Avaliador.avaliar(ficha, conduta)
	if c:
		conduta.devolutiva = c
	if not agenda.encerrar_consulta(ficha, conduta):
		avisar("Atenção", "Não consegui salvar, então a consulta continua aberta.")
		return
	computador("Devolutiva")

func computador(aba: String, f := ficha) -> void: # abre o computador numa aba, ou troca a que está aberta
	if painel:
		if painel.has_method("guardar"):
			painel.guardar()
		if painel.ficha:
			painel.ficha.salvar()
		_fechar_painel()
	var p: Computador = load("res://scripts/painel_%s.gd" % TELAS[aba]).new()
	p.aba = aba
	p.agenda = agenda
	p.pediu_aba.connect(func(nome: String) -> void: computador(nome, ficha if nome == "Agenda" else f))
	match aba:
		"Agenda":
			p.escolheu.connect(func(v: Dictionary) -> void:
				computador("Prontuário", ficha if ficha and v.id == ficha.caso.id and int(v.consulta) == ficha.numero else agenda.abrir(v)))
			p.pediu_resultados.connect(abrir_resultados)
		"Prontuário":
			p.recomecou.connect(func() -> void:
				_fechar_painel()
				_calar()
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED)
		"Diagnóstico", "Plano": p.confirmou.connect(_encerrar)
		"Devolutiva": p.devolutiva = f.conduta.get("devolutiva", {})
	_abrir(p, f)
	if f and f != ficha:
		p.fechado.connect(f.salvar)

func abrir_resultados() -> void: # a bandeja, na mesa ou pelo computador
	if painel:
		_fechar_painel()
	var p: Painel = load("res://scripts/painel_resultados.gd").new()
	p.agenda = agenda
	_abrir(p)

func arrumar_bandeja() -> void: # quantas folhas há em cima da mesa
	sala.encher_bandeja(agenda.bandeja().size())

# ---------- modo desenvolvedor
func abrir_teste() -> void:
	if painel:
		painel.fechar()
	if em_transicao: # fechar a devolutiva faz a pessoa ir embora
		return
	var p: Painel = load("res://scripts/painel_teste.gd").new()
	p.agenda = agenda
	p.parado = relogio_parado
	p.pediu.connect(func(acao: String, valor: Variant) -> void: _testar.call_deferred(acao, valor))
	_abrir(p)

func _testar(acao: String, valor: Variant) -> void:
	match acao:
		"atender":
			agenda.atual = ""
			var pasta := "%s/%s" % [agenda.raiz, valor[0]]
			for a in DirAccess.get_files_at(pasta) if DirAccess.dir_exists_absolute(pasta) else []:
				DirAccess.remove_absolute(pasta + "/" + a)
			TesteRapido.montar_volta(agenda, valor[0], valor[1], valor[2] if valor.size() > 2 else [])
			var f := agenda.chamar(valor[0])
			_fechar_painel()
			sala.esvaziar()
			_receber(f)
			sentar_os_dois()
			sala.expressao = "neutro"
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
		"ir":
			_fechar_painel()
			sentar_os_dois()
			if TELAS.has(valor):
				computador(valor)
			elif valor == "Conversa":
				fala = 99
				_conversar()
			else:
				usar({"Exame físico": "estetoscopio", "Pressão": "esfigmo", "Balança": "balanca", "Papel": "papel", "Armário": "armario", "Maca": "maca"}[valor])
			return
		"treinar": # um braço inventado, fora de qualquer consulta
			_fechar_painel()
			var f := TesteRapido.braco_de_treino(valor, agenda.raiz + "/treino")
			var p: Painel = load("res://scripts/painel_pressao.gd").new()
			p.treino = true
			_abrir(p, f)
			return
		"ausculta":
			_fechar_painel()
			treinar_ausculta(valor)
			return
		"encerrar_boa", "encerrar_vazia":
			var c := TesteRapido.conduta_boa(ficha)
			if acao == "encerrar_vazia":
				c = {"principal": "A esclarecer", "certeza": "Hipótese", "diferenciais": [], "remedios": {}, "em_uso": {}, "exames": [], "cuidados": [], "retorno": 14}
			_encerrar(c)
			return
		"perguntar": TesteRapido.perguntar_tudo(ficha)
		"examinar": TesteRapido.examinar_tudo(ficha)
		"escrever": TesteRapido.escrever_tudo(ficha)
		"relogio": relogio_parado = not relogio_parado
		"urgencia":
			_fechar_painel()
			_urgencia_atual = null
			agenda.urgencias.quem = valor
			agenda.urgencias.quando = -1.0
			_ir_para_a_urgencia(valor, 0.0)
			return
		"prestigio": agenda.prestigio = clampi(agenda.prestigio + int(valor), 0, 100)
		"vinculo": ficha.vinculo += int(valor)
		"dominio": agenda.experiencia[valor[0]] = clampi(int(agenda.experiencia.get(valor[0], 0)) + int(valor[1]), 0, int(Agenda.tempo.consultas_boas_para_dominar))
		"pular":
			agenda.atual = ""
			if ficha:
				sala.esvaziar()
				ficha = null
			agenda.pular(int(valor))
			unidade.atualizar(true)
	painel.ficha = ficha
	painel.parado = relogio_parado
	painel.abrir(painel.parte)

# ---------- quadro a quadro
func _ocupado() -> bool:
	return painel != null or ajuda_aberta != null or em_transicao or unidade.bebedouro.bebendo or _na_balanca() or _indo_para_a_maca()

func _indo_para_a_maca() -> bool: # a câmera acompanha a pessoa até ela se deitar
	return sala.maca != null and sala.maca.mostrando()

func _fora_da_cadeira() -> bool: # na balança, na maca ou entre uma e outra
	return sala.pesagem != null or sala.maca != null

func _na_balanca() -> bool: # a câmera acompanha a pessoa até você ler o visor
	return sala.pesagem != null and sala.pesagem.mostrando()

func _physics_process(delta: float) -> void:
	var parado: bool = ajuda_aberta != null or em_transicao or aguardando or sala.pesagem != null or (sala.maca != null and not sala.maca.examinando()) or relogio_parado or (painel != null and not painel.gasta_tempo) # ler, escrever e decidir não gastam consulta
	if not parado:
		agenda.correr(delta, ficha.caso.tema if ficha and agenda.atual != "" else "")
		_pressionar()
		if agenda.atual != "" and painel == null and not _fora_da_cadeira() and sala.sentado and agenda.urgencia_na_hora() != "":
			_bater_na_porta(agenda.urgencias.quem)
	relogio.visible = painel == null
	guia.visible = not _ocupado() and not aguardando and not _fora_da_cadeira() # ali embaixo já há um atalho
	guia.ocupado = recado.visible
	guia.base = 296.0 if caixa_fala.visible else 352.0
	relogio.base = 296.0 if caixa_fala.visible else 352.0
	if painel and painel.r_hora:
		painel.r_hora.text = Agenda.hora(agenda.minuto) if agenda.atual == "" else "%s%d/%d min" % ["|| " if parado else "", agenda.duracao(), Agenda.tempo.minutos_por_consulta]
		painel.r_hora.modulate = [Color.WHITE, Color("ffb84d"), Color("ff6b6b"), Color("ff6b6b")][agenda.pressao()]
	if aviso > 0:
		aviso -= delta
		if aviso <= 0:
			caixa_fala.hide()
	if aguardando:
		_esperar_sentar()
	if not _ocupado():
		var d := direcao()
		if d != Vector2.ZERO:
			_calar()
		sala.andar(d, delta * ritmo())
	em_vista = "" if _ocupado() else sala.alvo()
	sala.acender(em_vista)
	dica.text = "" if em_vista == "" else dica_de(em_vista)
	atalho.visible = (aguardando or _fora_da_cadeira()) and painel == null and ajuda_aberta == null and not em_transicao
	if atalho.visible:
		atalho.text = "[Shift] Andar mais rápido    [F] Já sentar os dois" if aguardando else _atalho_do_exame()
	atalho.position = Vector2(10 - Janela.sobra.x, relogio.base - 22 + Janela.sobra.y)
	mira.visible = not _ocupado() and not caixa_fala.visible

func _atalho_do_exame() -> String:
	if sala.pesagem:
		return "[Clique] Pronto, pode descer    [Espaço] Já sentar" if sala.pesagem.etapa == Pesagem.LE else "[Espaço] Pular"
	return "[E] Examinar    [V] Pode se vestir" if sala.maca.examinando() else "[Espaço] Pular"

func _pressionar() -> void: # o tempo acabou: a recepção avisa e a sala de espera reclama, mas quem encerra é você
	if agenda.pressao() == pressao:
		return
	pressao = agenda.pressao()
	if pressao < 2:
		return
	var fila := agenda.esperando().size()
	var quantos := "Tudo bem aí? Já passou da hora" if fila == 0 else "Já tem 1 pessoa esperando" if fila == 1 else "Já são %d pessoas esperando" % fila
	if pressao == 2:
		_chamar_atencao("Batem à porta: \"%s.\"" % quantos, "batida")
	elif fila > 0:
		_chamar_atencao("Vozes na sala de espera: \"Ainda vai demorar?\"", "murmurio")

func _chamar_atencao(texto: String, qual := "") -> void:
	recado.text = texto
	recado.modulate.a = 1.0
	recado.show()
	if qual != "":
		_tocar(qual)
	var t := create_tween()
	t.tween_interval(5.0)
	t.tween_property(recado, "modulate:a", 0.0, 0.5)
	t.tween_callback(recado.hide)

func _tocar(qual: String) -> void:
	som.stream = load("res://arte/sons/%s.wav" % qual)
	som.play()

func _input(ev: InputEvent) -> void:
	if em_transicao or unidade.bebedouro.bebendo:
		get_viewport().set_input_as_handled()
		return
	if ajuda_aberta:
		if ev.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			ajuda_aberta.voltar()
		return
	# Num campo de texto, "?" é só um caractere: ali valem o botão e a tecla F1.
	var foco := get_viewport().gui_get_focus_owner()
	var digitando := foco is TextEdit or foco is LineEdit
	if ev is InputEventKey and ev.pressed and (ev.keycode == KEY_F1 or (ev.unicode == 63 and not digitando)):
		get_viewport().set_input_as_handled()
		abrir_ajuda()
		return
	if desenvolvedor and ev is InputEventKey and ev.pressed and ev.keycode == KEY_F2:
		get_viewport().set_input_as_handled()
		abrir_teste()
		return
	if ev.is_action_pressed("ui_cancel"): # fecha o que estiver aberto; sem nada aberto, mostra o menu
		get_viewport().set_input_as_handled()
		if painel:
			painel.fechar()
		elif caixa_fala.visible:
			_calar()
		else:
			var p := PainelMenu.new()
			p.agenda = agenda
			p.novo_jogo.connect(_novo_jogo)
			p.sair_do_jogo.connect(_sair_do_jogo.bind(false))
			p.treinar_ausculta.connect(func(som: String) -> void:
				_fechar_painel()
				treinar_ausculta(som))
			p.tela_inicial.connect(_sair_do_jogo.bind(true))
			_abrir(p)
		return
	if painel:
		return
	var tecla_e: bool = ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_E
	if aguardando and ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_F:
		_transicao("", sentar_os_dois, 0.3)
		return
	if sala.pesagem and ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_SPACE:
		_pular_pesagem()
		return
	if sala.maca and ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.physical_keycode == KEY_SPACE and not sala.maca.examinando():
			_pular_a_maca()
			return
		if ev.physical_keycode == KEY_V and sala.maca.examinando():
			sala.maca.vestir()
			return
	if _indo_para_a_maca():
		return
	if _na_balanca():
		if tecla_e or (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
			get_viewport().set_input_as_handled()
			sala.pesagem.descer()
		return
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_SPACE:
		sala.pular()
		return
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_I:
		_abrir(_painel_da_farmacia("sacola"))
		return
	if tecla_e:
		usar(em_vista)
	elif ev is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		sala.girar(ev.screen_relative * SENSIBILIDADE)
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			usar(em_vista)

func usar(nome: String) -> void:
	if nome != "paciente" and nome != "":
		_calar()
	if sala.pesagem and nome in PRECISA_DE_GENTE and nome != "papel":
		return # ainda está voltando para a cadeira
	if sala.maca and nome in PRECISA_DE_GENTE and nome != "papel":
		if not sala.maca.examinando():
			return
		if nome == "balanca":
			avisar("Você", "Primeiro a pessoa precisa se vestir.")
			return
	if sala.paciente == null and not _fora_da_cadeira() and nome in PRECISA_DE_GENTE:
		avisar("Consultório", "Ninguém na sala. O computador mostra quem chamar.")
		return
	match nome:
		"paciente": _conversar()
		"porta": sala.porta_aberta = not sala.porta_aberta or unidade.alguem_passa()
		"cadeira":
			if not sala.sentado:
				sala.sentar_se()
		"papel": _abrir(load("res://scripts/painel_papel.gd").new())
		"resultados": abrir_resultados()
		"computador":
			computador("Prontuário" if ficha else "Agenda")
		"esfigmo":
			var p: Painel = load("res://scripts/painel_pressao.gd").new()
			p.sentado = agenda.duracao()
			_abrir(p)
		"estetoscopio": _examinar()
		"maca":
			if sala.maca:
				_examinar()
			elif ficha.caso.has("na_cadeira"):
				avisar(ficha.caso.nome, ficha.caso.na_cadeira)
			else:
				_deitar()
		"armario":
			var f: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dados/farmacia.json"))
			_abrir_lista("Armário de medicamentos", f.itens, f.fonte, false)
		"balanca":
			if ficha.caso.balanca in ficha.achados:
				_mostrar_peso()
			else:
				_pesar()
		"": pass
		_: usar_lugar(nome)

# ---------- a maca
func _examinar() -> void:
	_abrir_lista("Exame físico e escalas", ficha.caso.exame, "Vai para os achados do prontuário. As escalas demoram mais.", true, ficha.caso.get("exame_depois", {}))
	for e: String in EXAMES_NA_MACA: # estes se fazem com as mãos e o ouvido
		if e == Marcha.MARCHA and ficha.caso.has("na_cadeira"): # quem mal se aguenta sentado não anda para ser visto
			continue
		if e == Ficha.EM_PE and not ficha.caso.get("em_pe", {}).get("s"): # não tolera ficar de pé: fica o texto
			continue
		painel.telas[e] = func() -> void:
			_fechar_painel()
			_examinar_em(e)

func _deitar(depois := Callable()) -> void:
	_calar()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	sala.deitar(ficha.caso)
	sala.maca.tocou.connect(_tocar)
	sala.maca.mudou.connect(func(etapa: int) -> void:
		if etapa == Maca.DEITA:
			sala.ir_para_a_maca())
	sala.maca.pronta.connect(func() -> void:
		ficha.gastou.emit(MINUTOS_DA_MACA)
		sala.ir_para_a_maca()
		if depois.is_valid():
			depois.call())
	sala.maca.sentou.connect(_voltar_da_maca, CONNECT_DEFERRED)
	avisar("Você", "Vou examinar você na maca. Tem um avental ali; pode trocar atrás da cortina.")

func _voltar_da_maca() -> void: # senta de uma vez, tenha ou não acabado de andar
	if sala.maca:
		var cara := sala.expressao
		sala.sentar(ficha.caso)
		sala.expressao = cara

func _pular_a_maca() -> void:
	_transicao("", _voltar_da_maca if sala.maca.etapa > Maca.EXAMINA else sala.maca.deitar_ja, 0.3)

func _examinar_em(e: String) -> void:
	if e == Marcha.MARCHA: # em pé, no corredor
		_abrir_marcha()
	elif e == Ficha.EM_PE:
		var p: Painel = load("res://scripts/painel_pressao.gd").new()
		p.em_pe = true
		_abrir(p)
	elif sala.maca == null and e != Maos.MAOS and not ficha.caso.has("na_cadeira"): # as mãos se olham ali mesmo, na cadeira
		_deitar(_abrir_exame.bind(e))
	else:
		_abrir_exame(e)

func _abrir_marcha(treino := {}, f := ficha) -> void:
	var p: Painel = load("res://scripts/painel_marcha.gd").new()
	p.sala = sala
	p.treino = treino
	_abrir(p, f)

func _abrir_exame(e: String) -> void:
	var p: Painel = load("res://scripts/painel_%s.gd" % EXAMES_NA_MACA[e]).new()
	p.vista = sala.get_texture()
	if sala.maca:
		var m := sala.maca
		if e == Maos.MAOS:
			p.na_maca = true
		m.ficar("sentado" if ficha.caso.has("nao_deita") else "deitado")
		sala.ir_para_a_maca()
		m.em_exame = true
		p.posicionar.connect(func(qual: String) -> void:
			m.ficar(qual)
			sala.ir_para_a_maca())
		p.esforcar.connect(func(qual: String) -> void: m.esforco = qual)
		p.fechado.connect(func() -> void: m.em_exame = false)
	else:
		p.na_cadeira = ficha.caso.get("na_cadeira", "")
	_abrir(p)

func treinar_ausculta(qual: String) -> void: # fora de consulta; vazio sorteia sem dizer o nome
	var som := TesteRapido.som_de_treino(qual)
	if som.has("andar"):
		som.pediu_outro = func() -> void:
			_fechar_painel()
			treinar_ausculta(qual if qual == "" else TesteRapido.som_seguinte(qual))
		_abrir_marcha(som, TesteRapido.coracao_de_treino(agenda.raiz + "/treino"))
		return
	var p: Painel = load("res://scripts/painel_%s.gd" % ("torax" if som.has("torax") else "abdome" if som.has("abdome") else "pernas" if som.has("pernas") else "pescoco" if som.has("pescoco") else "garganta" if som.has("boca") else "reflexos" if som.has("reflexos") else "maos" if som.has("maos") else "ausculta")).new()
	var f := TesteRapido.coracao_de_treino(agenda.raiz + "/treino")
	p.treino = som
	p.treino.pediu_outro = func() -> void:
		_fechar_painel()
		treinar_ausculta(qual if qual == "" else TesteRapido.som_seguinte(qual))
	_abrir(p, f)

# ---------- a balança
func _pesar() -> void:
	sala.pesar(ficha.caso)
	sala.pesagem.leu.connect(func() -> void:
		ficha.achar(ficha.caso.balanca)
		_tocar("bip"))
	sala.pesagem.sentou.connect(_voltar_da_balanca, CONNECT_DEFERRED)
	avisar("Você", "Pode subir na balança, por favor?")

func _voltar_da_balanca() -> void: # senta de uma vez, tenha ou não acabado de andar
	if sala.pesagem:
		var cara := sala.expressao
		sala.sentar(ficha.caso)
		sala.expressao = cara

func _mostrar_peso() -> void:
	ficha.achar(ficha.caso.balanca)
	_abrir_lista("Balança", {"Resultado": ficha.caso.balanca}, "Já está nos achados do prontuário.", false)
	painel.escolher("Resultado")

func _pular_pesagem() -> void: # quem pula antes de ler vê o resultado numa ficha
	var ja_leu: bool = ficha.caso.balanca in ficha.achados
	_transicao("", _voltar_da_balanca, 0.3)
	if not ja_leu:
		_mostrar_peso()

func abrir_ajuda() -> void: # sem termo com verbete na tela, não acontece nada
	var a := Ajuda.new()
	a.verbetes = agenda.verbetes
	a.theme = Painel.criar_tema()
	add_child(a)
	if not a.acender(painel if painel else (caixa_fala if caixa_fala.visible else null)):
		a.free()
		return
	ajuda_aberta = a
	a.fechado.connect(_ao_fechar_ajuda)
	if painel: # a consulta para enquanto você lê
		painel.process_mode = Node.PROCESS_MODE_DISABLED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _ao_fechar_ajuda() -> void:
	ajuda_aberta = null
	_salvar()
	if painel:
		painel.process_mode = Node.PROCESS_MODE_INHERIT
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _abrir_lista(titulo: String, itens: Dictionary, rodape: String, registra: bool, depois := {}) -> void:
	var p: Painel = load("res://scripts/painel_lista.gd").new()
	p.titulo = titulo
	p.itens = itens
	p.rodape = rodape
	p.registra = registra
	p.depois = depois
	_abrir(p)

func _abrir(p: Painel, f := ficha) -> void:
	painel = p
	p.ficha = f
	p.theme = Painel.criar_tema()
	p.fechado.connect(_ao_fechar)
	p.pediu_ajuda.connect(abrir_ajuda)
	caixa_fala.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	add_child(p)

func _fechar_painel() -> void: # troca de painel, sem voltar à sala
	painel.queue_free()
	remove_child(painel)
	painel = null

func _ao_fechar() -> void:
	painel = null
	sala.expressao = "neutro"
	_salvar()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if ficha and agenda.atual == "": # a consulta já foi encerrada: ao sair do computador, a pessoa vai embora
		_despedir()
	arrumar_bandeja()

func _despedir() -> void:
	var caso := ficha.caso
	if "Chamar o SAMU agora" in ficha.conduta.get("cuidados", []):
		_transicao("A ambulância leva %s." % caso.nome, sala.esvaziar)
	elif sala.paciente or sala.maca:
		sala.esvaziar()
		sala.porta_aberta = true
		unidade.despedir(caso)
	ficha = null

func _conversar() -> void:
	fala += 1
	ficha.ouvir()
	if fala >= ficha.caso.falas.size() or not ficha.perguntas.is_empty():
		_calar()
		sala.olhar_para("paciente")
		sala.giro.y += 1.0 # o rosto fica acima da caixa de fala
		var p: Painel = load("res://scripts/painel_conversa.gd").new()
		p.expressao.connect(func(cara: String) -> void: sala.expressao = cara)
		p.falou.connect(_olhar_para_quem_fala)
		_abrir(p)
		return
	aviso = 0.0 # o recado que ainda estava na tela não leva a fala embora
	var f: Array = ficha.caso.falas[fala]
	sala.expressao = f[0]
	texto_fala.text = f[1]
	nome_fala.text = f[2] if f.size() > 2 else ficha.caso.get("quem_fala", ficha.caso.nome)
	_olhar_para_quem_fala(nome_fala.text)
	caixa_fala.show()

func _olhar_para_quem_fala(quem: String) -> void: # só quando duas pessoas conversam com você
	if sala.ao_lado and not Pessoa.de_pe(ficha.caso):
		sala.virar_para("ao_lado" if quem == ficha.caso.acompanhante.nome else "paciente")

func _calar() -> void:
	fala = -1
	sala.expressao = "neutro"
	caixa_fala.hide()
