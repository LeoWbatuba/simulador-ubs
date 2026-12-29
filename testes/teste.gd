extends SceneTree
# Joga um dia na UBS por cliques simulados. Rodar com: godot --path . -s testes/teste.gd
const RAIZ := "user://teste_pacientes"
var jogo: Node2D
var falhas := 0
var fotos := ""

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fotos="):
			fotos = a.trim_prefix("--fotos=")
	_rodar()

func confere(nome: String, ok: bool) -> void:
	print(("ok     " if ok else "FALHOU ") + nome)
	if not ok:
		falhas += 1

func quadros(n := 4) -> void:
	for i in n:
		await physics_frame
		await process_frame

func clique(onde: Vector2, apertar := true, soltar := true) -> void:
	var escala := Vector2(root.size) / root.get_visible_rect().size
	for ap: bool in [true, false]:
		if (ap and not apertar) or (not ap and not soltar):
			continue
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = ap
		e.position = onde * escala
		e.global_position = e.position
		root.push_input(e)
		await process_frame

func esc() -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_ESCAPE
	e.physical_keycode = KEY_ESCAPE
	e.pressed = true
	root.push_input(e)
	await quadros(2)

func botao(texto: String) -> Button:
	for b: Button in jogo.painel.find_children("*", "Button", true, false):
		if b.text.strip_edges().trim_prefix("* ") == texto:
			return b
	return null

func apertar(texto: String) -> void:
	await clique(botao(texto).get_global_rect().get_center())

func foto(nome: String) -> void:
	if fotos != "": # só desenha na hora da foto; por isso o teste precisa de --fixed-fps 60
		RenderingServer.render_loop_enabled = true
		await quadros(5)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [fotos, nome])
		RenderingServer.render_loop_enabled = false

func usar(nome: String) -> void:
	jogo.sala.olhar_para(nome)
	await quadros()
	confere("mira encontra " + nome, jogo.em_vista == nome)
	jogo.usar(jogo.em_vista)
	await quadros(2)

func limpar(pasta := RAIZ) -> void:
	if not DirAccess.dir_exists_absolute(pasta):
		return
	for d in DirAccess.get_directories_at(pasta):
		limpar(pasta + "/" + d)
		DirAccess.remove_absolute(pasta + "/" + d)
	for f in DirAccess.get_files_at(pasta):
		DirAccess.remove_absolute(pasta + "/" + f)

func ir(nome: String) -> void: # na UBS: chega perto de um lugar, olha e usa
	var u: Unidade = jogo.unidade
	var s: Sala = jogo.sala
	await quadros(2)
	for p: Pessoa in u.esperando.values(): # sem esperar que cheguem da rua
		p.atraso = 0.0
		p.sentar_ja(u.cadeira(u._cadeiras[p.id]))
	await quadros(2)
	var alvo: Vector3 = s.objetos[nome].area.global_position
	var melhor := Vector3(-3, 0, -6)
	var menor := INF
	for x in range(-112, 18):
		for z in range(-106, -31):
			var p := Vector3(x * 0.1, 0, z * 0.1)
			var d := p.distance_to(Vector3(alvo.x, 0, alvo.z))
			if u.livre(p) and d < menor and d > (1.2 if nome.begins_with("@") else 0.4) and (nome != "Recepção" or p.x < -0.4) and (not nome.begins_with("@") or p.x > alvo.x + 0.6):
				menor = d
				melhor = p
	s.ir_para(melhor)
	await quadros(2)
	s.olhar_para(nome)
	await quadros(3)
	confere("de perto, a mira encontra " + nome, jogo.em_vista == nome)
	jogo.usar(jogo.em_vista)
	await quadros(2)

func esperar_cortina() -> void:
	while jogo.em_transicao:
		await process_frame
	await quadros(2)

func sentar_juntos() -> void: # quando o caminho não interessa
	if jogo.aguardando:
		await tecla(KEY_F)
	await esperar_cortina()

func _caminhar_ate_o_consultorio() -> void: # a primeira pessoa vai a pé, sem pular, e o médico também
	var u: Unidade = jogo.unidade
	var s: Sala = jogo.sala
	confere("quem foi chamado levanta e deixa a cadeira", jogo.aguardando and u.chamada != null and not u.esperando.has("marlene") and s.porta_aberta)
	jogo.usar("porta")
	confere("a porta não fecha na cara de quem vem", s.porta_aberta)
	var hora: float = jogo.agenda.minuto
	var p := u.chamada
	var caminho := u.rota(s.lugar * Vector3(1, 0, 1), Vector3(-1.45, 0, 0.75)).slice(1)
	var n := 0
	var fora := 0
	var vi := {}
	while jogo.aguardando and n < 2400:
		await physics_frame
		n += 1
		if is_instance_valid(p) and p.fazendo == Pessoa.ANDA and p.falta() > 0.6 and not s.livre(p.position, true):
			fora += 1
		if not caminho.is_empty(): # anda como o jogador: olha para o ponto e aperta W
			var d := caminho[0] - s.lugar * Vector3(1, 0, 1)
			if d.length() < 0.12:
				caminho.remove_at(0)
			else:
				var antes := s.lugar
				s.giro.x = rad_to_deg(atan2(-d.x, -d.z))
				s.andar(Vector2(0, -1), 1 / 60.0)
				if s.lugar == antes:
					vi.preso = true
		elif n > 60:
			s.sentar_se()
		if n in [40, 200, 330]:
			await foto("a5_andando_%d" % n)
	print("caminhada: %.1f s" % (n / 60.0))
	confere("o médico também chega andando, sem ficar preso", caminho.is_empty() and not vi.has("preso"))
	confere("a pessoa chega ao consultório andando", s.paciente != null and n > 240 and n < 1500)
	confere("ninguém atravessa móvel nem parede", fora == 0)
	confere("com os dois sentados, a porta se fecha", s.sentado and not s.porta_aberta)
	confere("o relógio não anda no caminho", jogo.agenda.minuto == hora and jogo.agenda.duracao() == 0)

func _passadas() -> void: # cada caso e cada volta: todos chegam de qualquer cadeira, no seu passo
	var u: Unidade = jogo.unidade
	var tempos := {}
	for id: String in jogo.agenda.pacientes:
		var c: Dictionary = Ficha.ler(Agenda.caminho(id))
		var jeitos := {"1": c.andar}
		for v: Dictionary in c.retorno.versoes:
			jeitos[v.nome] = c.andar.merged(v.get("andar", {}), true)
		for nome: String in jeitos:
			c.andar = jeitos[nome]
			var passo := Corpo.caminhada(id, c.andar)
			var folha: Texture2D = load("res://arte/corpos/%s.png" % id)
			var ultima := int(passo.linha) + (3 if passo.manca > 0.0 else 2)
			if absf(passo.manca - c.andar.get("manca", 0.0)) > 0.26 or absf(passo.passo - Corpo.passo_de(c.andar)) > 3.0 or folha.get_height() < Corpo.QUADRO.y * (ultima + 1):
				print("sem caminhada desenhada: ", id, " ", nome) # falta rodar ferramentas/corpos.py depois de mudar o caso
				falhas += 1
			var n := posmod(hash(id + nome), 15)
			var p := Pessoa.new(c)
			u.add_child(p)
			p.sentar_ja(u.cadeira(n))
			p.ir(u.rota(u.frente_da(n), Sala.AO_LADO), Transform3D(Basis(), Sala.ASSENTO))
			var t := 0.0
			var comprido := p.falta()
			while (p.fazendo != Pessoa.PARADA or t == 0.0) and t < 60.0:
				p.passar(1 / 30.0)
				t += 1 / 30.0
			tempos[id + " " + nome] = t / comprido
			if t >= 60.0 or p.position.distance_to(Sala.ASSENTO) > 0.01:
				print("não chegou: ", id, " ", nome)
				falhas += 1
			p.free()
	confere("quem está mal demora mais", tempos["neide 1"] > tempos["rosa 1"] * 1.7 and tempos["renato bem"] < tempos["renato 1"] and tempos.values().max() < 4.0)

func _quem_vem_junto() -> void: # a mãe ocupa a cadeira ao lado, senta e responde; a criança fica de pé, e é ela que se pesa
	var u: Unidade = jogo.unidade
	var s: Sala = jogo.sala
	var caio: Dictionary = Ficha.ler(Agenda.caminho("caio"))
	var ninguem := s.paciente == null
	for ocupadas in [[], [0, 1, 2, 3, 5, 6, 7, 8, 10, 11, 12]]:
		var guardadas := u._cadeiras
		u._cadeiras = {}
		for n: int in ocupadas:
			u._cadeiras[str(n)] = n
		var n := u._cadeira_livre("caio", true)
		confere("há duas cadeiras juntas, na mesma fileira", n % Unidade.LUGARES_POR_FILEIRA < Unidade.LUGARES_POR_FILEIRA - 1 and n not in ocupadas and n + 1 not in ocupadas)
		u._cadeiras = guardadas
	u.esperando.caio = Pessoa.new(caio)
	u._acompanhantes.caio = Pessoa.new(caio.acompanhante)
	for p: Pessoa in [u.esperando.caio, u._acompanhantes.caio]:
		u.add_child(p)
		p.sentar_ja(u.cadeira(6 if p.id == "caio" else 7))
	s.porta_aberta = true
	u.chamar("caio")
	var passos := 0
	while not u.chegaram() and passos < 2400:
		await physics_frame
		passos += 1
	confere("mãe e filho vêm andando, ela até a cadeira e ele até o lado", u.chegaram() and u.chamada.id == "mae_do_caio" and u.com_ela.position.distance_to(Sala.JUNTO) < 0.05)
	u.recolher()
	s.porta_aberta = false
	s.sentar(caio)
	s.sentar_se()
	s.cam.position = s.lugar
	await quadros(30)
	await foto("a6_acompanhante")
	confere("quem senta é a mãe, e a criança fica de pé, menor", s.paciente.texture == load("res://arte/corpos/mae_do_caio.png") and s.ao_lado.id == "caio" and s.ao_lado.sentada == 0.0 and s.ao_lado.desenho.pixel_size < s.paciente.pixel_size)
	s.pesar(caio)
	await quadros(40)
	await foto("a6_acompanhante_vai")
	confere("quem se pesa é a criança, e a mãe continua sentada", s.pesagem.pessoa.id == "caio" and s.ao_lado.id == "mae_do_caio" and s.ao_lado.sentada == 1.0)
	var voltou := [false]
	s.pesagem.sentou.connect(func() -> void: voltou[0] = true)
	var t := 0
	while not voltou[0] and t < 1800:
		await physics_frame
		t += 1
		if s.pesagem.etapa == Pesagem.LE:
			await foto("a6_acompanhante_peso")
			s.pesagem.descer()
	confere("a criança volta a ficar ao lado da mãe", voltou[0] and s.pesagem.pessoa.position.distance_to(Sala.JUNTO) < 0.05)
	s.esvaziar()
	confere("ninguém fica para trás", ninguem and s.ao_lado == null and s.paciente == null)
	var livia: Dictionary = Ficha.ler(Agenda.caminho("livia"))
	s.sentar(livia)
	confere("adolescente responde por si: fica com a cadeira, e a mãe em pé ao lado", s.paciente.texture == load("res://arte/corpos/livia.png") and s.ao_lado.id == "mae_da_livia" and s.ao_lado.sentada == 0.0)
	await quadros(30)
	await foto("a6_adolescente")
	s.pesar(livia)
	confere("e é ela que se levanta para a balança", s.pesagem.pessoa.id == "livia" and s.ao_lado.id == "mae_da_livia" and s.ao_lado.position.distance_to(Sala.JUNTO) < 0.05)
	s.esvaziar()
	u.despedir(caio)
	confere("os dois vão embora", u.saindo.size() >= 2)
	for p: Pessoa in u.saindo:
		p.queue_free()
	u.saindo.clear()
	jogo.ir_para_a_ubs(true)
	var lista: Painel = load("res://scripts/painel_lista.gd").new()
	lista.ficha = Ficha.new(Agenda.caminho("nilton"), RAIZ + "/avulso")
	lista.registra = true
	lista.itens = lista.ficha.caso.exame
	lista.depois = lista.ficha.caso.exame_depois
	root.add_child(lista)
	confere("o exame repetido espera o primeiro", lista._botoes["Eletro repetido"].disabled and not lista._botoes["Eletro na hora"].disabled)
	lista.escolher("Eletro na hora")
	confere("depois do primeiro, dá para repetir", not lista._botoes["Eletro repetido"].disabled)
	lista.free()

func _rodar() -> void:
	limpar()
	jogo = load("res://cenas/jogo.tscn").instantiate()
	jogo.raiz_dos_dados = RAIZ
	root.add_child(jogo)
	await quadros(2)
	_passadas()
	_sorteio()
	jogo.agenda.visitas = [["marlene", "07:30"], ["lourdes", "07:50"], ["valdir", "13:30"]].map(func(x: Array) -> Dictionary: # o resto do teste precisa de uma ordem conhecida
		return {"id": x[0], "data": jogo.agenda.hoje, "hora": Agenda.minutos(x[1]), "consulta": 1, "feita": false})
	jogo.agenda.urgencias.ultima = jogo.agenda.hoje # ninguém passa mal no meio das outras conferências: as urgências têm a sua, em _urgencias()
	await quadros(30)
	confere("o jogo começa na UBS fechada", jogo.sala.fora() and not jogo.agenda.aberta and jogo.agenda.esperando().is_empty())
	jogo.aviso = 60.0 # a foto pode demorar, e o aviso não pode sumir antes do Esc
	await foto("a1_fechada")
	await esc()
	confere("Esc fecha o aviso antes de abrir o menu", jogo.painel == null and not jogo.caixa_fala.visible)
	await esc()
	confere("Esc sem nada aberto mostra o menu", jogo.painel is PainelMenu)
	await foto("a2_menu")
	for t in ["Controles", "Dificuldade: simples", "Novo jogo"]:
		await apertar(t)
		await quadros(1)
		await foto("a2_" + t.left(5).to_lower())
		await esc()
		confere("Esc volta de %s ao menu" % t, jogo.painel is PainelMenu and botao("Continuar") != null)
	await apertar("Treinar o exame")
	await quadros(2)
	await foto("a2_treinar")
	await apertar("Estenose aórtica")
	await quadros(3)
	confere("dá para treinar um som sem consulta", jogo.painel != null and jogo.painel.treino.nome == "Estenose aórtica")
	await foto("a2_treino_som")
	await apertar("Outro som")
	await quadros(3)
	confere("e passar ao próximo", jogo.painel.treino.nome != "Estenose aórtica")
	await esc()
	await esc()
	await apertar("Continuar")
	confere("Continuar fecha o menu", jogo.painel == null)
	await esc()
	await esc()
	confere("Esc sai do menu", jogo.painel == null)
	await _quem_vem_junto()
	await ir("Saída")
	confere("a porta da frente abre o dia", jogo.agenda.aberta and jogo.agenda.esperando().size() == 1)
	await quadros(50)
	await foto("a3_aberta")
	await _tamanhos_de_janela()
	await ir("Recepção")
	confere("a recepção mostra a agenda", jogo.painel != null)
	await foto("a4_agenda")
	await esc()
	await ir("@marlene")
	await _caminhar_ate_o_consultorio()
	confere("Marlene está no consultório", not jogo.sala.fora() and jogo.ficha.caso.id == "marlene" and jogo.sala.paciente != null and jogo.agenda.atual == "marlene")
	await quadros(30)
	await foto("1_inicio")
	jogo.sala.giro = Vector2(-6, -38)
	await foto("2_mesa")
	jogo.sala.giro = Vector2(-42, -10)
	await foto("3_direita")
	await tecla_interrogacao()
	confere("? sem nada na tela não faz nada", jogo.ajuda_aberta == null and not jogo.em_transicao)

	await usar("paciente")
	confere("Marlene fala", jogo.caixa_fala.visible)
	await foto("4_fala")
	await _anamnese()

	await usar("papel")
	confere("papel abre sem caneta", jogo.painel != null)
	jogo.painel.campo.insert_text_at_caret("tireoide? mania? risco?")
	await foto("5_papel")
	await tecla_interrogacao()
	confere("? no papel é só um caractere", jogo.ajuda_aberta == null)
	await apertar("?")
	confere("papel acende o que foi escrito", ids_acesos().has("hipotireoidismo") and ids_acesos().has("transtorno_bipolar"))
	await foto("5a_ajuda")
	await esc()
	await esc()
	confere("Esc fecha o papel", jogo.painel == null)

	await usar("estetoscopio")
	await apertar("Tireoide")
	confere("exame vira achado", jogo.ficha.achados.any(func(a: String) -> bool: return a.begins_with("Tireoide")))
	await foto("6_exame")
	await esc()

	await _pesar()
	_o_coracao()
	_o_pulmao()
	_a_barriga()
	_pernas()
	_pescocos()
	_gargantas()
	_marchas()
	_reflexos()
	_maos()
	_escada()
	_trajes()
	await _na_maca()
	await usar("armario")
	await apertar("Fluoxetina")
	await foto("7_armario")
	await apertar("?")
	confere("armário acende medicamentos", ids_acesos().has("fluoxetina") and ids_acesos().has("triciclicos") and ids_acesos().has("isrs"))
	await foto("7a_ajuda")
	await esc()
	await esc()
	await _pressao()

	await usar("computador")
	var antes: float = jogo.agenda.minuto
	await quadros(120)
	confere("o relógio para no prontuário", jogo.agenda.minuto == antes and jogo.painel.r_hora.text.begins_with("|| "))
	await _prontuario()
	await foto("9_prontuario")
	await esc()

	await tecla_interrogacao()
	confere("na sala, ? abre o caderno", jogo.ajuda_aberta != null and jogo.ajuda_aberta.caderno)
	await foto("9c_caderno")
	await esc()
	confere("Esc fecha o caderno", jogo.ajuda_aberta == null)
	_conferir_verbetes()
	_migracao()
	await _andar_e_sair()

	jogo._salvar()
	var relida := Ficha.new("res://dados/marlene.json", RAIZ, 1, jogo.ficha.data)
	confere("prontuário volta do disco", relida.prontuario["Queixa Principal"] == "Cansaço e insônia há dois meses.")
	confere("papel volta do disco", relida.anotacoes == "tireoide? mania? risco??")
	confere("arquivo de texto legível", FileAccess.get_file_as_string(RAIZ + "/marlene/prontuario_consulta_1.txt").contains("Cansaço e insônia"))
	confere("perguntas voltam do disco", relida.perguntas.size() == jogo.ficha.perguntas.size())
	confere("verbetes abertos ficam na agenda", Agenda.new(RAIZ).verbetes.size() == 2)
	DirAccess.make_dir_recursive_absolute(RAIZ + "/copia/marlene")
	DirAccess.copy_absolute(RAIZ + "/marlene/consulta_1.json", RAIZ + "/copia/marlene/consulta_1.json")
	relida = Ficha.new("res://dados/marlene.json", RAIZ + "/copia", 1, jogo.ficha.data)
	confere("recomeçar limpa", relida.recomecar() and relida.perguntas.is_empty() and relida.prontuario["Queixa Principal"] == "")
	confere("recomeçar guarda a tentativa", FileAccess.get_file_as_string(RAIZ + "/copia/marlene/tentativa_1.txt").contains("Cansaço e insônia"))
	await _encerrar()
	await _pressao_do_tempo()
	await _voltar_outro_dia()
	await _consulta_curta()
	await _dificuldades()
	_dados_dos_casos()
	_receitas()
	_folhas()
	_da_bandeja()
	await _na_bandeja()
	_do_hospital()
	await _devolutivas()
	_guardar_jogo()
	_versoes()
	_por_conta_propria()
	await _voltas_tardias()
	await _urgencias()
	_familia()
	await _modo_desenvolvedor()
	await _duas_vozes()
	limpar()
	print("falhas: ", falhas)
	quit(1 if falhas else 0)

func medir(insuflar_ate: float, acao: String, ate := 40.0) -> void:
	var p: Painel = jogo.painel
	p._recomecar()
	await apertar("Estetoscópio no braço")
	var centro := botao("Insuflar (segure)").get_global_rect().get_center()
	await clique(centro, true, false)
	while p.pressao < insuflar_ate:
		p._process(0.05)
	await clique(centro, false, true)
	await apertar(acao)
	# Marca quando ouve, como quem joga: só reage às batidas.
	var ouviu := false
	var ultima := 0
	while p.pressao > ate:
		p._process(0.02)
		if p.tum > 0.21:
			if not ouviu:
				ouviu = true
				p.marcar("Primeiro som")
			elif p.batida.fase == 4 and p.abafou < 0:
				p.marcar("Abafou")
			p.marcar("Último som")

func palpar() -> int: # insufla com os dedos no pulso até ele sumir
	var p: Painel = jogo.painel
	p._recomecar()
	await apertar("Dedos no pulso")
	p.pressao = 60.0
	var sentiu := true
	while sentiu: # sobe de 4 em 4 e espera uma batida
		p.pressao += 4.0
		p.maxima = p.pressao
		sentiu = false
		for i in 45:
			p._process(0.02)
			sentiu = sentiu or p.tum > 0.21
	await apertar("O pulso sumiu aqui")
	return p.estimada

func _pressao() -> void:
	await usar("esfigmo")
	var p: Painel = jogo.painel
	await foto("8a_pulso")
	var pulso := await palpar()
	confere("o pulso some perto da máxima (%d)" % pulso, absi(pulso - 122) <= 6)
	await medir(150, "Devagar", 100.0)
	await foto("8_pressao")
	p.vazao = 2.0
	while p.pressao > 60:
		p._process(0.02)
		if p.tum > 0.21:
			p.marcar("Último som")
	var lida := [p.primeiro, p.ultimo]
	await apertar("Anotar medida")
	confere("devagar acerta em até 4 mmHg (%d/%d; a primeira medida vem mais alta)" % lida, absi(lida[0] - 122) <= 4 and absi(lida[1] - 78) <= 4)
	confere("sem aviso de técnica", jogo.ficha.medidas[-1].tecnica.is_empty())
	await foto("8b_anotada")
	await medir(150, "Rápido")
	confere("rápido entra como falha de técnica", p._falhas().any(func(t: String) -> bool: return t.contains("soltou rápido")))
	confere("repetir sem esperar também", p._falhas().any(func(t: String) -> bool: return t.contains("esperar um minuto")))
	p._recomecar()
	var hora: float = jogo.agenda.minuto
	await apertar("1 min")
	confere("esperar custa um minuto", jogo.agenda.minuto - hora > 0.95 and p.descanso >= 1.0)
	await medir(100, "Devagar")
	confere("insuflar pouco subestima e avisa", p.primeiro < 110 and p._falhas().any(func(t: String) -> bool: return t.contains("Insufle mais")))
	await esc()
	confere("a pressão é um achado só", jogo.ficha.achados.filter(func(a: String) -> bool: return a.begins_with("PA ")).size() == 1)
	await _bracos()

func medir_em(id: String, topo: float, mudar := {}, manguito := "") -> Painel: # sem cliques: só o braço e a escuta
	var f := Ficha.new(Agenda.caminho(id), RAIZ + "/bracos", 1, "2027-01-04")
	f.medidas.clear()
	f.caso.braco.merge(mudar, true)
	var p: Painel = load("res://scripts/painel_pressao.gd").new()
	p.ficha = f
	jogo.add_child(p)
	p.set_process(false)
	p.vestir(manguito if manguito else p.manguito_certo(p.circunferencia()))
	p.ouvir(true)
	p.pressao = topo
	p.maxima = topo
	p.soltar(2.0)
	var calada := 0.0
	while p.pressao > 0 and calada < (100.0 if mudar.has("ate_o_fim") else 6.0): # quem ouve com pressa desiste depois de 6 segundos de silêncio
		p._process(0.02)
		calada = 0.0 if p.tum > 0.21 or p.primeiro < 0 else calada + 0.02
		if p.tum > 0.21:
			if p.primeiro < 0:
				p.marcar("Primeiro som")
			elif p.batida.fase == 4 and p.abafou < 0:
				p.marcar("Abafou")
			p.marcar("Último som")
	if p.pressao <= 0 and f.caso.braco.get("ate_zero", false):
		p.marcar("Último som")
	return p

func _bracos() -> void:
	var p := medir_em("osvaldo", 200, {"ate_o_fim": true})
	print("       Osvaldo inteiro: ", p.primeiro, "/", p.ultimo)
	confere("com paciência, o hiato não engana", absi(p.primeiro - 162) <= 4 and absi(p.ultimo - 98) <= 4)
	p.free()
	p = medir_em("osvaldo", 200)
	print("       Osvaldo com pressa: ", p.primeiro, "/", p.ultimo)
	confere("parar no hiato sobe a mínima e avisa", p.ultimo > 130 and p._falhas().any(func(t: String) -> bool: return t.contains("sumiram e voltaram")))
	p.free()
	p = medir_em("osvaldo", 140, {"ate_o_fim": true})
	print("       Osvaldo insuflado até 140: ", p.primeiro, "/", p.ultimo)
	confere("insuflar só até o hiato esconde a hipertensão e avisa", p.primeiro < 132 and p._falhas().any(func(t: String) -> bool: return t.contains("hiato auscultatório")))
	p.free()
	p = medir_em("camila", 150)
	p.registrar()
	print("       Camila: ", p.ficha.pressao_medida())
	confere("na Camila o som vai até zero e a mínima é o abafamento", p.ficha.medidas[0].zero and absi(p.ficha.medidas[0].d - 72) <= 8 and Ficha.valor(p.ficha.pressao_medida(), "PA").ends_with("/0"))
	p.free()
	p = medir_em("neide", 140)
	var fraco: float = p.batida.forca
	p.abrir_e_fechar_a_mao()
	confere("na Neide os sons são fracos, e abrir e fechar a mão ajuda", fraco < 0.36 and p._fraqueza() > 0.6)
	p.free()
	p = medir_em("valdir", 200, {}, "adulto")
	print("       Valdir com manguito adulto: ", p.primeiro, "/", p.ultimo)
	confere("manguito pequeno demais dá pressão mais alta e avisa", p.primeiro >= 154 and p._falhas()[0].contains("falsamente alta"))
	p.free()
	p = medir_em("tais", 170, {"ritmo": "irregular", "ate_o_fim": true}, "pequeno")
	print("       Ritmo irregular: ", p.primeiro, "/", p.ultimo)
	confere("no ritmo irregular dá para medir", p.primeiro > 120 and p.ultimo < 100)
	p.free()
	p = medir_em("roberto", 220)
	print("       Roberto recém-chegado: ", p.primeiro, "/", p.ultimo)
	p.registrar()
	var correndo: Ficha = p.ficha
	confere("quem veio correndo mede alto, e o aviso diz por quê", correndo.medidas[0].s >= 148 and not correndo.pressao_certa() and " ".join(correndo.medidas[0].tecnica).contains("repouso"))
	p.esperar(5)
	confere("cinco minutos quietos acalmam", p.verdade()[0] <= 134 and p._agito(0) == 0.0)
	p.vestir("adulto")
	confere("no braço dele, o manguito comum ainda soma", p.verdade()[0] >= 134)
	p.free()
	p = medir_em("roberto", 200, {"agitado": [0, 0, 0]})
	p.registrar()
	confere("em repouso e com o manguito dele, a pressão é a certa", p.ficha.pressao_certa())
	p.free()
	var f := Ficha.new(Agenda.caminho("iracema"), RAIZ + "/bracos", 1, "2027-01-04")
	f.medir_em_pe({"s": f.caso.em_pe.s, "d": f.caso.em_pe.d, "zero": false, "tecnica": []})
	confere("a pressão em pé vira achado, e a queda aparece na devolutiva", f.examinou(Ficha.EM_PE) and Avaliador._queda_ao_levantar(f).contains("hipotensão postural"))
	f = Ficha.new(Agenda.caminho("joel"), RAIZ + "/bracos", 1, "2027-01-04")
	f.medir_em_pe({"s": f.caso.em_pe.s, "d": f.caso.em_pe.d, "zero": false, "tecnica": []})
	confere("e quem não cai ao levantar também ouve isso", Avaliador._queda_ao_levantar(f).contains("quase não mudou"))

func _anamnese() -> void:
	var ids := {}
	for tema: String in jogo.ficha.caso.perguntas:
		for q: Dictionary in jogo.ficha.caso.perguntas[tema]:
			confere("pergunta completa: " + q.id, not ids.has(q.id) and q.pergunta != "" and q.resposta != "" and Corpo.EXPRESSAO.has(q.expressao))
			ids[q.id] = true
	for i in 3:
		jogo.usar("paciente")
		await quadros(2)
	confere("depois das falas, abre as perguntas", jogo.painel != null)
	await foto("4a_perguntas")
	var na_conversa: float = jogo.agenda.minuto
	await quadros(64)
	confere("na conversa, um minuto leva 64 segundos", absf(jogo.agenda.minuto - na_conversa - 64.0 / 60.0 / 64.0) < 0.003)
	confere("no máximo 4 perguntas e a página", jogo.painel.escolhas.size() <= 5)
	await perguntar("Queixa", "Tempo de evolução")
	var gasto: float = jogo.agenda.minuto
	await perguntar("Queixa", "Tempo de evolução")
	confere("repetir não gasta tempo", jogo.ficha.perguntas.size() == 1 and jogo.agenda.minuto - gasto < 0.15)
	for r in ["Por que vitaminas?", "Sono", "Apetite e peso", "Frio, intestino e pele"]:
		await perguntar("Queixa", r)
	await apertar("Mente")
	confere("plano só aparece depois de morte", not rotulos_do_tema().has("Plano e tentativas"))
	await achar_e_apertar("Pensamentos de morte")
	confere("uma pergunta delicada tem três jeitos", jogo.painel.escolhas.size() == 4)
	await foto("4b_jeitos")
	await clique(jogo.painel.escolhas[2].get_global_rect().get_center())
	confere("o jeito que fecha a porta não conta", "morte" not in jogo.ficha.perguntas and "morte" in jogo.ficha.mal_perguntadas)
	await achar_e_apertar("Pensamentos de morte")
	await clique(jogo.painel.escolhas[0].get_global_rect().get_center())
	confere("o jeito que acolhe traz a resposta", "morte" in jogo.ficha.perguntas and jogo.ficha.vinculo == 1)
	await quadros(2)
	confere("Marlene chora", jogo.sala.expressao == "choro")
	await foto("4c_reacoes")
	await clique(jogo.painel.escolhas[0].get_global_rect().get_center())
	confere("o silêncio dá tempo a ela", jogo.ficha.vinculo == 2 and jogo.painel.r_resposta.text.contains("madrugada"))
	confere("a resposta puxa o aprofundamento", rotulos_do_tema()[0] == "Plano e tentativas")
	await foto("4d_puxada")
	await _ajuda_na_conversa()
	for r in ["Plano e tentativas", "Humor", "Fases de muita energia", "O que gosta de fazer"]:
		await perguntar("Mente", r)
	await perguntar("Cadastro", "Naturalidade")
	await perguntar("Sistemas", "Olhos")
	await foto("4g_sistemas")
	await perguntar("Saúde", "Remédios em uso")
	await foto("4h_saude")
	await esc()
	confere("expressão volta ao fechar", jogo.sala.expressao == "neutro")

func rotulos_do_tema() -> Array: # percorre as páginas do assunto aberto
	var nomes := []
	var nome_de := {}
	for q: Dictionary in jogo.ficha.todas_as_perguntas():
		nome_de[q.botao] = q.rotulo
	for i in 8:
		for b: Button in jogo.painel.escolhas:
			var t: String = b.text.trim_prefix("* ")
			nomes.append(nome_de.get(t, t))
		if not jogo.painel.escolhas[-1].text.begins_with("Outras"):
			break
		jogo.painel._virar()
	return nomes

func achar_e_apertar(rotulo: String) -> void: # vira as páginas até achar; o botão pode trazer outra redação
	for q: Dictionary in jogo.ficha.todas_as_perguntas():
		if q.rotulo == rotulo:
			rotulo = q.botao
	for i in 8:
		if botao(rotulo):
			await apertar(rotulo)
			return
		await clique(jogo.painel.escolhas[-1].get_global_rect().get_center())
	confere("existe a pergunta " + rotulo, false)

func perguntar(tema: String, rotulo: String) -> void:
	await apertar(tema)
	await achar_e_apertar(rotulo)
	for q: Dictionary in jogo.ficha.todas_as_perguntas():
		if q.rotulo == rotulo and q.has("jeitos") and jogo.painel.escolhas[-1].text == "Voltar":
			await clique(jogo.painel.escolhas[0].get_global_rect().get_center())
	if jogo.painel.escolhas[-1].text == "Entendi. Vamos continuar.":
		await clique(jogo.painel.escolhas[-1].get_global_rect().get_center())

func tecla_interrogacao() -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_QUESTION
	e.unicode = 63
	e.pressed = true
	root.push_input(e)
	await quadros(2)

func ids_acesos() -> Array:
	return jogo.ajuda_aberta.acesos.map(func(b: Button) -> String: return b.get_meta("id"))

func _ajuda_na_conversa() -> void:
	await tecla_interrogacao()
	confere("? acende termos da conversa", ids_acesos().has("risco_de_suicidio"))
	await foto("4e_acesos")
	for b: Button in jogo.ajuda_aberta.acesos:
		if b.get_meta("id") == "risco_de_suicidio":
			await clique(b.get_global_rect().get_center())
			break
	confere("clique abre o verbete", jogo.ajuda_aberta.folha.visible and jogo.ajuda_aberta.titulo.text == Verbetes.todos().risco_de_suicidio.nome)
	await foto("4f_verbete")
	jogo.ajuda_aberta._clicou("verbete:isrs")
	confere("link leva a outro verbete", jogo.ajuda_aberta.titulo.text == "ISRS")
	await esc()
	confere("Esc volta ao verbete anterior", jogo.ajuda_aberta.titulo.text == Verbetes.todos().risco_de_suicidio.nome)
	await esc()
	await esc()
	confere("fecha e devolve ao mesmo ponto", jogo.ajuda_aberta == null and jogo.painel.r_resposta.text.contains("madrugada"))

func _conferir_verbetes() -> void:
	for id: String in Verbetes.todos():
		var t := Verbetes.em_bbcode(id)
		confere("verbete íntegro: " + id, not t.contains("[[") and not t.contains("verbete:]") and not t.contains("**") and t.contains("https://"))

func _prontuario() -> void:
	var p: Painel = jogo.painel
	p.linhas["Nome"].grab_focus()
	p.linhas["Nome"].insert_text_at_caret("Marlene")
	p._escrever("Nome", p.linhas["Nome"].text)
	await foto("9_identificacao")
	await _escrever_em_sequencia(p)
	p.abrir(p._pagina("Queixa Principal"))
	p.campo.insert_text_at_caret("Cansaço e insônia há dois meses.")
	p.abrir(p._pagina("Ouvidos"))
	p.campo.insert_text_at_caret("Nega zumbido.")
	p.abrir(p._pagina("Inspeção"))
	var tireoide: String = jogo.ficha.achados.filter(func(a: String) -> bool: return a.begins_with("Tireoide"))[0]
	p.inserir(tireoide)
	confere("achado entra no texto", jogo.ficha.prontuario["Inspeção"] == tireoide)
	await foto("9a_prontuario")
	p.abrir(p._pagina("Medidas e Sinais Vitais"))
	p.linhas["PA"].text = "140/90"
	p._escrever("PA", "140/90")
	p.linhas["Peso"].text = "66 kg"
	p._escrever("Peso", "66 kg")
	await foto("9d_sinais")
	var c := Corretor.corrigir(jogo.ficha)
	var brancas: Array = c.em_branco.map(func(x: Array) -> String: return x[0])
	confere("corretor aponta etapa em branco", "HDA" in brancas and "Queixa Principal" not in brancas and "Ouvidos" not in brancas and "Outros" not in brancas)
	confere("Psíquico em branco aparece como acréscimo", "Psíquico" in brancas and Corretor.em_bbcode(jogo.ficha).contains("Psíquico (acréscimo do jogo)"))
	confere("arquivo marca o acréscimo", jogo.ficha.em_texto().contains("PSÍQUICO (ACRÉSCIMO DO JOGO)"))
	p.abrir(p._pagina("Psíquico"))
	await foto("9f_psiquico")
	p._escrever("Psíquico", "Humor triste quase todo dia. Pensa que era melhor não acordar.")
	var depois := Corretor.corrigir(jogo.ficha)
	confere("Psíquico preenchido sai das faltas", depois.em_branco.all(func(x: Array) -> bool: return x[0] != "Psíquico"))
	confere("humor e risco têm origem nas perguntas", "Psíquico" not in depois.sem_origem)
	confere("Psíquico recebe o que foi perguntado", depois.nao_registrado.all(func(x: Array) -> bool: return "Psíquico" not in x[1]))
	p.campo.text = ""
	p._escrever("Psíquico", "")
	confere("corretor aponta o que não foi escrito", c.nao_registrado.any(func(x: Array) -> bool: return x[0] == "Olhos"))
	confere("corretor aponta o que não foi perguntado", c.sem_origem == ["Ouvidos"])
	confere("corretor compara a pressão", c.numeros == ["PA"])
	confere("críticas só no fim", not c.terminou and not Corretor.em_bbcode(jogo.ficha).contains("mania"))
	await apertar("Corrigir")
	await foto("9e_corretor")
	p.correcao.meta_clicked.emit("HDA")
	confere("clicar na falta abre a página", p.pagina.nome == "HDA" and p.campo.visible)
	for q: Dictionary in jogo.ficha.todas_as_perguntas():
		for s: String in q.secoes:
			if not jogo.ficha.prontuario.has(s):
				confere("seção existe: " + s, false)
	for e: String in jogo.ficha.caso.exame:
		confere("exame tem seção: " + e, jogo.ficha.caso.exame_secoes.has(e) and jogo.ficha.caso.exame_secoes[e].all(func(s: String) -> bool: return jogo.ficha.prontuario.has(s)))

func _migracao() -> void:
	DirAccess.make_dir_recursive_absolute(RAIZ + "/antigo/marlene")
	var f := FileAccess.open(RAIZ + "/antigo/marlene/consulta_1.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"prontuario": {"História da doença": "texto antigo"}, "anotacoes": "x"}))
	f.close()
	var velha := Ficha.new("res://dados/marlene.json", RAIZ + "/antigo")
	confere("prontuário antigo não se perde", velha.prontuario["HDA"] == "texto antigo")

func segurar(tecla: Key, apertada: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = tecla
	e.keycode = tecla
	e.pressed = apertada
	Input.parse_input_event(e)
	await process_frame

func _andar_e_sair() -> void:
	var sala: Sala = jogo.sala
	sala.giro = Vector2(0, -10)
	await segurar(KEY_S, true)
	await quadros(10)
	await segurar(KEY_S, false)
	confere("andar levanta da cadeira", not sala.sentado)
	confere("mesa bloqueia", not sala.livre(Vector3(0, 1.5, -0.5)))
	# Caminho a pé da cadeira até a porta, com folga para o corpo.
	var ponto := sala.lugar
	var andou := true
	for alvo: Vector3 in [Vector3(-1.4, 0, 0.68), Vector3(-1.4, 0, -2.3), Vector3(1.35, 0, -2.0)]:
		for i in 60:
			ponto = ponto.move_toward(Vector3(alvo.x, ponto.y, alvo.z), 0.06)
			andou = andou and (sala.livre(ponto) or alvo.x > 0)
	confere("há caminho até a porta", andou)
	sala.lugar = Vector3(-1.3, Sala.EM_PE, -0.9)
	await quadros(60)
	var frente := sala.assento.global_transform.basis.z
	var para_mim := (sala.cam.position - sala.assento.position) * Vector3(1, 0, 1)
	confere("Marlene vira para o médico", frente.dot(para_mim.normalized()) > 0.99)
	await usar("paciente")
	await esc()
	await foto("b1_de_lado")
	await usar("porta")
	confere("a porta abre", sala.porta_aberta)
	await quadros(40)
	confere("com a porta aberta há passagem", sala.livre(Vector3(-1.2, 0, -2.88)))
	sala.ir_para(Vector3(-1.2, 0, -2.2), Vector2(0, -5))
	await segurar(KEY_W, true)
	await quadros(60)
	await segurar(KEY_W, false)
	confere("sai para a UBS andando", sala.fora())
	await foto("b2_na_ubs")
	var u: Unidade = jogo.unidade
	sala.ir_para(Vector3(-4, 0, -4), Vector2.ZERO)
	await segurar(KEY_D, true)
	await quadros(20)
	await segurar(KEY_D, false)
	var andando := sala.lugar.x + 4
	confere("anda na UBS", andando > 0.3)
	sala.ir_para(Vector3(-4, 0, -4), Vector2.ZERO)
	await segurar(KEY_SHIFT, true)
	await segurar(KEY_D, true)
	await quadros(20)
	await segurar(KEY_D, false)
	await segurar(KEY_SHIFT, false)
	confere("com Shift, corre", sala.lugar.x + 4 > andando * 1.6)
	confere("parede e móveis seguram", not u.livre(Vector3(-5.6, 0, -7)) and not u.livre(Vector3(0.5, 0, -7.6)) and not sala.livre(Vector3(-3, 0, -2.88)))
	for nome: String in Unidade.AVISOS.keys():
		await ir(nome)
		confere(nome + " responde", jogo.caixa_fala.visible)
	await ir("Saída")
	confere("não fecha com gente no consultório", jogo.agenda.aberta and jogo.caixa_fala.visible)
	sala.ir_para(Vector3(-1.2, 0, -3.6), Vector2(180, -5))
	await segurar(KEY_W, true)
	await quadros(70)
	await segurar(KEY_W, false)
	confere("volta ao consultório andando", not sala.fora() and sala.paciente != null)
	jogo.usar("porta")
	confere("a porta fecha", not sala.porta_aberta)
	sala.lugar = Vector3(-0.6, Sala.EM_PE, 0.6)
	await quadros(60)
	await usar("cadeira")
	confere("sentar de novo", sala.sentado)
	await quadros(40)
	await foto("b5_sentado")

func _encerrar() -> void:
	await usar("computador")
	await foto("c1_grupos")
	jogo.painel.abrir(jogo.painel._pagina("Digestório"))
	for nome in ["Agenda", "Exames", "Prontuário"]:
		await apertar(nome)
		await quadros(2)
		confere("um clique leva à aba " + nome, jogo.painel.aba == nome)
		await foto("c1_" + nome.left(4).to_lower())
	confere("a aba volta à página em que você estava", jogo.painel.pagina.nome == "Digestório")
	await apertar("Diagnóstico")
	await quadros(2)
	confere("abre o diagnóstico", botao("Seguir para o plano") != null)
	await foto("c2_diagnostico")
	await apertar("Seguir para o plano")
	confere("sem principal não segue", botao("Encerrar consulta") == null)
	await apertar("Plano")
	await quadros(1)
	await apertar("Encerrar consulta")
	confere("sem principal não encerra", jogo.ficha.conduta.is_empty() and jogo.painel.aviso.text.contains("principal"))
	await apertar("Diagnóstico")
	await quadros(1)
	var c: Painel = jogo.painel
	c.escolher("Episódio depressivo", true)
	c.abrir_area("Endócrino e nutrição")
	c.escolher("Hipotireoidismo", false)
	await quadros(2)
	await foto("c3_escolhidos")
	await apertar("Seguir para o plano")
	await quadros(2)
	c = jogo.painel
	c.abrir_parte("Remédios")
	await quadros(2)
	await apertar("+ Humor e sono")
	await quadros(2)
	await apertar("Fluoxetina")
	await quadros(3)
	confere("receitar abre a linha em branco, e a frase mostra o que falta", c.rascunho.receitas.Fluoxetina == Receita.nova() and Receita.frase("Fluoxetina", c.rascunho.receitas.Fluoxetina, jogo.ficha.caso, "____").count("____") == 2)
	await foto("c3a_linha_em_branco")
	for b in ["Manhã", "30"]:
		await apertar(b)
		await quadros(2)
	confere("a frase se escreve com os botões", c.rascunho.remedios.Fluoxetina == "20 mg: 1 cápsula, de manhã, todos os dias, por 30 dias")
	await foto("c3b_linha_escrita")
	await apertar("Lista")
	await quadros(2)
	confere("a lista volta com o remédio marcado", botao("- Humor e sono  (1)") != null)
	await apertar("- Humor e sono  (1)")
	await quadros(2)
	c.rascunho.em_uso["Ibuprofeno"] = "Suspender"
	c.rascunho.exames.assign(["Hemograma", "TSH"])
	c.rascunho.cuidados.assign(["Explicar a hipótese e o plano", "Plano de segurança", "Avisar dos efeitos e da demora"])
	for parte in ["Remédios", "Exames", "Cuidados", "Retorno"]:
		c.abrir_parte(parte)
		await quadros(2)
		await foto("c4_" + parte.left(4).to_lower())
	c.abrir_parte("Exames")
	await quadros(1)
	confere("os exames ficam guardados por grupo, com a conta dos pedidos", botao("Hemograma") == null and botao("+ Sangue  (2)") != null)
	await apertar("+ Sangue  (2)")
	await quadros(2)
	await foto("c4_grupo_aberto")
	await apertar("Creatinina")
	confere("dá para pedir dentro do grupo aberto", "Creatinina" in c.rascunho.exames)
	await apertar("Creatinina")
	await apertar("- Sangue  (2)")
	await quadros(2)
	confere("o grupo fecha", botao("Hemograma") == null and c.rascunho.exames == ["Hemograma", "TSH"])
	c.abrir_parte("Remédios")
	await quadros(1)
	await apertar("Encerrar consulta")
	confere("exige o retorno", jogo.ficha.conduta.is_empty())
	confere("sem retorno, mostra as datas", botao("2 sem.") != null)
	await apertar("2 sem.")
	await quadros(1)
	await apertar("Encerrar consulta")
	await quadros(3)
	confere("antes de sair, a folha inteira", botao("Assinar e entregar") != null and jogo.ficha.conduta.is_empty())
	await foto("c4x_folha")
	await apertar("Assinar e entregar")
	await quadros(140)
	confere("a folha leva a leitura e fica guardada", jogo.ficha.conduta.get("leitura", {}) == {"Fluoxetina": []} and jogo.ficha.conduta.mal_escrito == [])
	var d: Dictionary = jogo.ficha.conduta.get("devolutiva", {})
	confere("a devolutiva aparece", d.has("texto") and jogo.agenda.atual == "")
	print(d.texto)
	await foto("c5_devolutiva")
	var m: Dictionary = d.mapa
	confere("o mapa liga achados e hipóteses", m.ligas.size() >= 8 and m.achados.any(func(x: Dictionary) -> bool: return x.estado == "faltou") and m.hipoteses[0].estado == "certa")
	await clique(jogo.painel.cartoes["achado:energia"].get_global_rect().get_center())
	confere("clicar num achado explica o que ele pesa", jogo.painel.r_texto.get_parsed_text().contains("Afasta: transtorno bipolar"))
	await foto("c5a_achado")
	await clique(jogo.painel.cartoes["hipotese:Anemia"].get_global_rect().get_center())
	await foto("c5b_hipotese")
	await clique(jogo.painel.abas["Conduta"].get_global_rect().get_center())
	await quadros(2)
	await foto("c5c_conduta")
	confere("a conduta vira cartões", jogo.painel.cartoes.size() == m.itens.size())
	await clique(jogo.painel.abas["Receita"].get_global_rect().get_center())
	await quadros(2)
	await foto("c5d_receita")
	confere("a receita certa volta sem caneta vermelha", m.receita.size() == 1 and m.receita[0].falhas.is_empty())
	confere("o prestígio sobe", jogo.agenda.prestigio > 10)
	await esc()
	await esperar_cortina()
	confere("Marlene se despede", jogo.sala.paciente == null and jogo.ficha == null)
	await usar("papel")
	confere("sem ninguém, o papel não abre", jogo.painel == null and jogo.caixa_fala.visible)
	jogo.sala.giro = Vector2(-20, -20)
	await usar("computador")
	confere("sem ninguém, o computador mostra a agenda", botao("Abrir") != null and botao("Prontuário") == null)
	await foto("c6_agenda")
	await apertar("Abrir")
	await quadros(2)
	confere("dá para completar o prontuário depois", jogo.painel.campo != null and botao("Plano") == null)
	await foto("c7_depois")
	await apertar("Devolutiva")
	await quadros(2)
	confere("a devolutiva pode ser relida", jogo.painel.cartoes.size() > 5)
	await esc()

func _do_hospital() -> void: # o que outro serviço tirou não volta para a lista, e o que ele começou entra
	limpar(RAIZ + "/h")
	var f := Ficha.new(Agenda.caminho("odete"), RAIZ + "/h", 1, "2027-01-04")
	for q in f.todas_as_perguntas():
		f.perguntar(q)
	confere("o diurético só aparece depois da pergunta", "Hidroclorotiazida" in f.ja_usa() and "Hidroclorotiazida" not in f.caso.em_uso)
	f.encerrar({"principal": "Hiponatremia", "certeza": "Hipótese", "diferenciais": [], "remedios": {}, "em_uso": {}, "exames": [], "cuidados": ["Enviar ao hospital hoje"], "retorno": 7})
	f = Ficha.new(Agenda.caminho("odete"), RAIZ + "/h", 2, "2027-01-11")
	confere("o hospital tirou os dois, mesmo sem a ordem daqui", f.versao == "comida_do_hospital" and f.ja_usa().is_empty())
	limpar(RAIZ + "/h")
	f = Ficha.new(Agenda.caminho("murilo"), RAIZ + "/h", 1, "2027-01-04")
	f.encerrar({"principal": "Hipomania", "certeza": "Hipótese", "diferenciais": [], "remedios": {}, "em_uso": {"Fluoxetina": "Suspender"}, "exames": [], "cuidados": ["Falar com o CAPS nesta semana"], "retorno": 7})
	f = Ficha.new(Agenda.caminho("murilo"), RAIZ + "/h", 2, "2027-01-11")
	confere("o remédio da psiquiatria entra na lista", f.versao == "acompanhado" and f.ja_usa() == ["Carbonato de lítio"])

func _duas_vozes() -> void: # quem veio junto responde só o que é seu, e o olhar vai de uma para a outra
	jogo._testar("atender", ["conceicao", []])
	jogo._calar()
	jogo._conversar()
	confere("quem abre a consulta é a filha", jogo.nome_fala.text == "Filha" and jogo.texto_fala.text.contains("dela"))
	await quadros(90)
	var virada: float = jogo.sala.giro.x
	jogo._conversar()
	var consulta: Array = jogo.ficha.caso.perguntas.Consulta
	var faz := func(id: String) -> void: jogo.painel.perguntar(consulta.filter(func(q: Dictionary) -> bool: return q.id == id)[0])
	faz.call("p_ela")
	confere("Conceição responde por si", jogo.painel.r_nome.text == "Conceição:")
	await quadros(90)
	var de_frente: float = jogo.sala.giro.x
	faz.call("desde")
	confere("a filha responde o que é dela", jogo.painel.r_nome.text == "Filha:")
	await quadros(90)
	await foto("k9_duas_vozes")
	confere("o olhar vai para quem fala", absf(virada - de_frente) > 8.0 and absf(jogo.sala.giro.x - virada) < 1.5)
	var f: Ficha = jogo.ficha
	confere("o achado diz quem contou", f.achados.any(func(a: String) -> bool: return a.begins_with("Começo e frequência") and a.ends_with("\" (filha)")) and f.achados.any(func(a: String) -> bool: return a.begins_with("O que ela sente") and a.ends_with("ela.\"")))
	confere("e continua cabendo no prontuário", f.achados.all(func(a: String) -> bool: return f.cabe(a) == ["Subjetivo"]))
	jogo._testar("atender", ["conceicao", TesteRapido.caminhos("conceicao").voltas[1].passos])
	f = jogo.ficha
	confere("na volta, também", f.versao == "passaram_la" and f.caso.falas[0][2] == "Filha" and f.caso.perguntas.Retorno.filter(func(q: Dictionary) -> bool: return q.id == "r_novo")[0].quem == "Filha" and not f.caso.perguntas.Retorno[0].has("quem"))
	jogo._testar("atender", ["larissa", []])
	jogo._calar()
	var antes: Vector2 = jogo.sala.giro
	jogo.avisar("Você", "Larissa?")
	jogo.aviso = 0.1
	jogo._conversar()
	await quadros(20)
	confere("sem ninguém junto, o olhar fica onde você deixou", jogo.sala.giro == antes)
	confere("um recado antigo não apaga a fala", jogo.caixa_fala.visible)
	jogo._calar()

func _devolutivas() -> void: # cada caso, na primeira e na segunda consulta, monta o mapa sem erro
	var base := {"principal": "Lombalgia", "certeza": "Hipótese", "diferenciais": ["Anemia", "Asma"], "remedios": {}, "em_uso": {}, "exames": [], "cuidados": ["Explicar a hipótese e o plano"], "retorno": 14}
	jogo._fechar_painel() if jogo.painel else null
	for id: String in jogo.agenda.pacientes:
		limpar(RAIZ + "/d")
		var f := Ficha.new(Agenda.caminho(id), RAIZ + "/d", 1, "2027-01-04")
		for n in 2:
			var metade := f.todas_as_perguntas()
			for i in range(0, metade.size(), 2 if metade.size() < 20 else 3):
				f.perguntar(metade[i])
			for e: String in f.caso.exame.keys().slice(0, 4):
				f.examinar(e)
			var c := base.duplicate(true)
			if n == 1:
				c.principal = f.caso.avaliacao.principal.keys()[0]
			var d := Avaliador.avaliar(f, c)
			var p: Painel = load("res://scripts/painel_devolutiva.gd").new()
			p.devolutiva = d
			p.aba = "Devolutiva"
			jogo._abrir(p, f)
			await quadros(1)
			for x: Cartao in p.cartoes.values():
				if x._linhas(x.size.x).size() > 1:
					confere("%s: cabe em uma linha: %s" % [id, x.texto], false)
			confere("%s: mapa da consulta %d" % [id, n + 1], p.cartoes.size() == d.mapa.achados.size() + d.mapa.hipoteses.size() and d.mapa.achados.size() >= 1)
			await foto("g_%s_%d" % [id, n + 1])
			await clique(p.abas["Conduta"].get_global_rect().get_center())
			await quadros(1)
			if id in ["marlene", "lourdes", "fabio"]:
				await foto("g_%s_%dc" % [id, n + 1])
			jogo._fechar_painel()
			if n == 0:
				f.encerrar(c)
				f = Ficha.new(Agenda.caminho(id), RAIZ + "/d", 2, "2027-01-18")

func _guardar_jogo() -> void:
	var a := Agenda.new(RAIZ + "/velho", 3)
	a.salvar()
	confere("novo jogo guarda o anterior", Agenda.arquivar(RAIZ + "/velho") and FileAccess.file_exists(RAIZ + "/velho_guardado_1/agenda.json") and not DirAccess.dir_exists_absolute(RAIZ + "/velho"))

func _consulta_curta() -> void:
	var a: Agenda = jogo.agenda
	a.atual = ""
	a.visitas.append({"id": "neide", "data": a.hoje, "hora": a.minuto, "consulta": 1, "feita": false})
	await quadros(2)
	jogo.chamar("neide")
	await sentar_juntos()
	await quadros(20)
	confere("a consulta curta já nasce em SOAP", jogo.ficha.soap() and not jogo.ficha.retorno() and jogo.ficha.prontuario.has("Subjetivo") and jogo.ficha.ja_usa().is_empty())
	jogo.usar("paciente")
	await quadros(2)
	await foto("h1_neide")
	jogo.usar("paciente")
	await quadros(2)
	confere("ela abre pela única aba", botao("Consulta") != null)
	for r in ["O que já tomou", "Outros remédios", "Estômago e fezes"]:
		await perguntar("Consulta", r)
	await foto("h2_perguntas")
	confere("os remédios aparecem conforme ela conta", jogo.ficha.ja_usa() == ["Diclofenaco", "Fluoxetina"])
	await esc()
	jogo.usar("estetoscopio")
	await quadros(2)
	await apertar("Estado geral")
	await foto("h3_exame")
	await esc()
	jogo.usar("computador")
	await quadros(2)
	confere("o histórico de outra médica aparece", jogo.painel.campo.text.contains("Agosto de 2026"))
	await foto("h4_historico")
	await apertar("Exames")
	await quadros(2)
	await foto("h4_exames")
	await apertar("Diagnóstico")
	await quadros(2)
	jogo.painel.escolher("Hemorragia digestiva alta", true)
	await apertar("Seguir para o plano")
	await quadros(2)
	await foto("h5_plano")
	await esc()

func textos_dos_achados() -> Array:
	return jogo.painel.achados.get_children().filter(func(b: Node) -> bool: return b is Button and not b.is_queued_for_deletion()).map(func(b: Button) -> String: return b.text)

func _dificuldades() -> void:
	var a := Agenda.new(RAIZ + "/dif", 5)
	a.visitas = [{"id": "marlene", "data": a.hoje, "hora": 450.0, "consulta": 1, "feita": false}]
	a.dificuldade = "media"
	a.abrir_ubs()
	confere("a dificuldade fica na agenda", Agenda.new(RAIZ + "/dif", 5).dificuldade == "media")
	var f := a.chamar("marlene")
	f.ouvir()
	for q: Dictionary in f.todas_as_perguntas():
		f.perguntar(q)
	for e: String in f.caso.exame:
		f.examinar(e)
	a.dificuldade = "dificil"
	confere("a consulta em curso não muda de dificuldade", a.abrir(a.visita_atual()).dificuldade == "media")
	jogo.agenda.dificuldade = "simples"
	for d in ["simples", "media", "dificil"]:
		f.dificuldade = d
		jogo.computador("Prontuário", f)
		jogo.painel.abrir(jogo.painel._pagina("Identificação"))
		await quadros(2)
		var vistos := textos_dos_achados()
		if d == "simples":
			confere("no simples, a identificação só mostra o cadastro", vistos.size() >= 6 and vistos.size() < 9 and vistos.any(func(t: String) -> bool: return t.begins_with("Naturalidade")))
			jogo.painel.linhas["Naturalidade"].grab_focus()
			await quadros(1)
			confere("o achado do campo vem primeiro", textos_dos_achados()[0].begins_with("Naturalidade"))
			jogo.painel.inserir(textos_dos_achados().filter(func(t: String) -> bool: return t.begins_with("Religião"))[0])
			confere("achado de um campo só vai para ele", f.prontuario["Religião"] == "Católica. Mas ando sumida da missa." and f.prontuario["Naturalidade"] == "")
			jogo.painel.linhas["Nome"].grab_focus()
			jogo.painel.inserir(f.caso.recepcao)
			jogo.painel.linhas["Idade"].grab_focus()
			jogo.painel.inserir(f.caso.recepcao)
			confere("o campo recebe só o valor dele", f.prontuario["Nome"] == "Marlene" and f.prontuario["Idade"] == "44 anos")
			await foto("i1_simples")
			f.achar(f.caso.balanca)
			jogo.painel.abrir(jogo.painel._pagina("Medidas e Sinais Vitais"))
			for i in 3:
				jogo.painel.inserir(f.caso.balanca)
			confere("a balança preenche os três campos", [f.prontuario["Altura"], f.prontuario["Peso"], f.prontuario["IMC"]] == ["1,62 m", "66 kg", "25,1"])
			await foto("i1_medidas")
			jogo.painel.abrir(jogo.painel._pagina("Antecedentes Familiares"))
			confere("os antecedentes puxam os antecedentes", textos_dos_achados().size() == 1)
			await foto("i1_antecedentes")
			jogo.painel.abrir(jogo.painel._pagina("Hipóteses"))
			confere("na conclusão aparece tudo", textos_dos_achados().size() == f.achados.size())
		elif d == "media":
			confere("no médio, tudo fora de ordem", vistos.size() == f.achados.size() and vistos != Array(f.achados))
			jogo.painel.abrir(jogo.painel._pagina("HDA"))
			confere("a desordem não muda de página para página", textos_dos_achados() == vistos)
		else:
			confere("no difícil, nenhum achado", vistos.is_empty() and botao("Corrigir no fim").disabled and not jogo.painel.r_achados.visible)
			f.salvar()
			confere("nem no arquivo de texto", not FileAccess.get_file_as_string(f._arquivo_texto()).contains("ACHADOS"))
			jogo.painel.abrir(jogo.painel._pagina("Psíquico"))
			await quadros(1)
		await foto("i2_" + d)
		jogo.computador("Exames", f)
		await quadros(1)
		await foto("i3_" + d)
	jogo._fechar_painel()

func _sorteio() -> void:
	var primeiros := {}
	var d := Ficha.ler("res://dados/pacientes.json")
	var ok := true
	for s in range(1, 41):
		var a := Agenda.new(RAIZ + "/sorteio", s)
		var dias := {}
		for v: Dictionary in a.visitas:
			dias[v.data] = dias.get(v.data, []) + [v.id]
		primeiros[a.de_hoje()[0].id] = true
		ok = ok and a.visitas.size() == a.pacientes.size() and a.de_hoje().size() == 4
		for ids: Array in dias.values():
			ok = ok and ids.size() <= 4 and ids.filter(func(x: String) -> bool: return x in d.longos).size() <= 1 \
				and ids.all(func(x: String) -> bool: return not Agenda._tem_par(x, ids, d.pares))
	confere("o sorteio dá até 4 novos por dia, um caso longo e nenhum par junto", ok)
	confere("quem abre o dia varia (%d pessoas em 40 sorteios)" % primeiros.size(), primeiros.size() >= 8)

func _pressao_do_tempo() -> void:
	var a: Agenda = jogo.agenda
	a.minuto = maxf(a.minuto, 7 * 60 + 50)
	await quadros(2)
	await ir("@lourdes")
	await sentar_juntos()
	confere("Dona Lourdes entra", jogo.ficha.caso.id == "lourdes" and jogo.sala.paciente != null)
	await quadros(30)
	await foto("d1_lourdes")
	for passo: Array in [[12.2, 1], [15.1, 2], [20.1, 3]]:
		a.minuto = a.chamado_as + passo[0]
		await quadros(3)
		confere("pressão %d aos %d minutos" % [passo[1], passo[0]], a.pressao() == passo[1] and jogo.ficha != null)
		if passo[1] == 2:
			confere("batem à porta", jogo.recado.visible and jogo.recado.text.begins_with("Batem"))
			await foto("d2_batida")
	jogo.usar("computador")
	await quadros(3)
	confere("o tempo esgotado não encerra a consulta", a.atual == "lourdes" and botao("Plano") != null)
	await esc()

func _dados_dos_casos() -> void:
	var condutas := Ficha.ler("res://dados/condutas.json")
	for lista in ["remedios", "cuidados"]: # os grupos só importam na tela
		condutas[lista] = condutas[lista].values().reduce(func(a: Array, b: Array) -> Array: return a + b, [])
	var nomes := []
	for area: Array in Ficha.ler("res://dados/diagnosticos.json").values():
		nomes.append_array(area)
	for id: String in jogo.agenda.pacientes:
		var f := Ficha.new(Agenda.caminho(id), RAIZ + "/dados")
		var ids := f.todas_as_perguntas().map(func(q: Dictionary) -> String: return q.id)
		for q: Dictionary in f.todas_as_perguntas():
			var ok: bool = q.pergunta != "" and q.resposta != "" and Corpo.EXPRESSAO.has(q.expressao) and q.secoes.all(func(s: String) -> bool: return f.prontuario.has(s))
			if not ok or (q.has("depende_de") and q.depende_de not in ids):
				confere("%s: pergunta %s" % [id, q.id], false)
		for e: String in f.caso.exame:
			if not f.caso.exame_secoes.has(e) or not f.caso.exame_secoes[e].all(func(s: String) -> bool: return f.prontuario.has(s)):
				confere("%s: exame %s" % [id, e], false)
		for e: String in f.caso.exames:
			confere("%s: %s existe na lista de exames" % [id, e], condutas.exames.has(e)) if not condutas.exames.has(e) else null
		condutas.do_corpo = f.caso.exame
		for c: String in f.caso.criticas:
			if c not in ids and not f.caso.exame.has(c):
				confere("%s: crítica %s" % [id, c], false)
		if f.caso.get("curta", false) != f.caso.has("historico"):
			confere("%s: toda consulta curta tem histórico" % id, false)
		_avaliacao_integra(id, f.caso.avaliacao, ids + f.caso.exame.keys(), nomes, condutas)
		var r: Dictionary = f.caso.retorno
		var ids_r: Array = r.perguntas.map(func(q: Dictionary) -> String: return q.id)
		var visto := {}
		for v: Dictionary in r.versoes:
			visto[v.nome] = true
			var ids_v: Array = v.get("perguntas", r.perguntas).map(func(q: Dictionary) -> String: return q.id) # quem volta meses depois traz as próprias perguntas
			for q: Dictionary in v.get("perguntas", []):
				for dito: Array in q.outras + [[q.curto, q.pergunta]]:
					if dito[0] == "" or dito[1] == "" or Painel.criar_tema().get_font("font", "Label").get_string_size("Você: " + dito[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > 1190:
						confere("%s/%s: redação de %s" % [id, v.nome, q.id], false)
			for q: String in ids_v:
				if not v.respostas.has(q) or not Corpo.EXPRESSAO.has(v.respostas[q][1]):
					confere("%s/%s responde %s" % [id, v.nome, q], false)
			for dito: Array in v.falas + v.respostas.values() + f.caso.falas:
				if dito.size() > 2 and dito[2] != f.caso.get("acompanhante", {}).get("nome", ""):
					confere("%s/%s: quem fala veio junto" % [id, v.nome], false)
			for fala: Array in v.falas:
				if not Corpo.EXPRESSAO.has(fala[0]):
					confere("%s/%s fala" % [id, v.nome], false)
			_avaliacao_integra(id + "/" + v.nome, v.avaliacao, ids + ids_v + f.caso.exame.keys(), nomes, condutas)
			if v.quando.has("segue") and not v.quando.segue.all(func(n: String) -> bool: return r.versoes.any(func(x: Dictionary) -> bool: return x.nome == n)):
				confere("%s/%s: segue uma versão que existe" % [id, v.nome], false)
			if v.has("origem"):
				var o: Dictionary = v.origem
				var menu: Dictionary = condutas.origens
				if not v.quando.has("sem_volta") or o.certas.is_empty() or o.texto == "" or not (o.certas + o.aceita + o.porque.keys()).all(func(x: String) -> bool: return menu.has(x)) or o.certas.any(func(x: String) -> bool: return x in o.aceita):
					confere("%s/%s: de onde veio" % [id, v.nome], false)
				if ("curso" in o.certas) != (o.fez + o.faltou).is_empty(): # ou foi algo que se fez, ou não foi
					confere("%s/%s: o que se fez ou faltou combina com a origem" % [id, v.nome], false)
			_condicao_integra(id + "/" + v.nome, v.quando, ids, condutas)
		confere("%s: a última versão vale sempre" % id, r.versoes[-1].quando.is_empty())
		for q: Dictionary in f.todas_as_perguntas(): # a resposta curta e as redações cabem na tela
			for dito: Array in q.get("outras", []) + [[q.botao, q.pergunta]]:
				if dito[0] == "" or dito[1] == "" or dito[1].contains("{") or Painel.criar_tema().get_font("font", "Label").get_string_size("Você: " + dito[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > 1190:
					confere("%s: redação de %s" % [id, q.id], false)
		var proprias := f.todas_as_perguntas().filter(func(q: Dictionary) -> bool: return q.id.begins_with("p_"))
		if not ids.has("andar"): # se só alguns tivessem a pergunta, ela entregaria a resposta
			confere("%s: tem a pergunta sobre andar" % id, false)
		if proprias.size() < 4:
			confere("%s: tem perguntas próprias" % id, false)
	_redacoes()
	confere("casos íntegros", true)

func _receitas() -> void: # a tabela de doses, a leitura ao pé da letra e o que a pessoa conta depois
	var nomes: Array = Ficha.ler("res://dados/condutas.json").remedios.values().reduce(func(a: Array, b: Array) -> Array: return a + b, [])
	confere("todo remédio tem apresentação e dose", nomes.size() == Receita.remedios.size() and nomes.all(func(r: String) -> bool: return Receita.remedios.has(r)))
	var tontos := []
	for r: String in nomes:
		for u: Dictionary in Receita.remedios[r].usos:
			if Receita._falhas(r, u.modelo, u, 28) or Receita.frase(r, u.modelo, {}, "____").contains("____"):
				tontos.append("%s, %s" % [r, u.nome])
		for f: String in Receita.FALHAS:
			if f in Receita.GRAVES and Receita.contar(r, Receita.modelo(r), [f]).length() < 20:
				tontos.append("%s não conta %s" % [r, f])
	for id: String in jogo.agenda.pacientes: # o exemplo certo é certo em cada pessoa e em cada volta
		var c := Ficha.ler(Agenda.caminho(id))
		for v: Dictionary in [{}] + c.retorno.versoes:
			var nela := {"receita": c.receita.merged(v.get("receita", {}), true), "receita_grave": c.receita_grave}
			for r: String in nomes:
				if Receita.falhas(r, Receita.modelo(r, nela), nela, 28):
					tontos.append("%s/%s: %s" % [id, v.get("nome", ""), r])
	confere("o exemplo certo de cada remédio passa na leitura", tontos.is_empty())
	if tontos:
		print("       ", tontos)
	var amox := {"ap": 0, "n": 1, "quando": ["8h"], "se": false, "max": 0, "dias": 7, "comida": ""}
	confere("21 cápsulas para 7 dias de 8 em 8 horas", Receita.quantidade("Amoxicilina", amox) == "21 cápsulas" and Receita.frase("Amoxicilina", amox) == "Tomar 1 cápsula, de 8 em 8 horas, por 7 dias.")
	var garganta := {"receita": {"Amoxicilina": "garganta"}}
	var pulmao := {"receita": {"Amoxicilina": "pulmão"}}
	var leandro := Ficha.ler(Agenda.caminho("leandro"))
	var geraldo := Ficha.ler(Agenda.caminho("geraldo"))
	for x: Array in [ # [o que se testa, remédio, o que muda na folha certa, pessoa, o que a leitura acha, o que é grave]
		["sete dias servem ao pulmão", "Amoxicilina", {"dias": 7}, pulmao, [], []],
		["sete dias são poucos para a garganta", "Amoxicilina", {"dias": 7}, garganta, ["curto"], ["curto"]],
		["antibiótico sem dias", "Amoxicilina", {"dias": 0}, garganta, ["sem_dias"], ["sem_dias"]],
		["antibiótico sem horário", "Amoxicilina", {"quando": []}, garganta, ["sem_quando"], ["sem_quando"]],
		["antibiótico uma vez por dia", "Amoxicilina", {"quando": ["1 vez"]}, garganta, ["pouco"], ["pouco"]],
		["antibiótico de uso contínuo", "Amoxicilina", {"dias": Receita.CONTINUO}, garganta, ["longo"], ["longo"]],
		["antidepressivo se precisar", "Fluoxetina", {"se": true, "quando": []}, {}, ["se_precisar"], ["se_precisar"]],
		["uso contínuo é detalhe", "Losartana", {"dias": Receita.CONTINUO}, {}, ["continuo"], []],
		["até voltar vale como prazo", "Losartana", {"dias": Receita.ATE_VOLTAR}, {}, [], []],
		["se doer, sem intervalo nem máximo", "Paracetamol", {"quando": [], "max": 0}, {}, ["sem_teto"], ["sem_teto"]],
		["oito comprimidos por dia são 4 g", "Paracetamol", {"max": 8}, {}, [], []],
		["nove passam", "Paracetamol", {"max": 9}, {}, ["muito"], ["muito"]],
		["um grama serve para quase todo mundo", "Paracetamol", {"n": 2}, {}, [], []],
		["um grama não serve para quem reage à aspirina", "Paracetamol", {"n": 2}, leandro, ["muito"], ["muito"]],
		["escopolamina todo dia", "Escopolamina", {"se": false, "max": 0}, {}, ["todo_dia"], ["todo_dia"]],
		["dose única em dias", "Fosfomicina", {"quando": ["manhã"], "dias": 3}, {}, ["era_unica"], ["era_unica"]],
		["diurético à noite é detalhe em muita gente", "Furosemida", {"quando": ["noite"]}, {}, ["hora"], []],
		["e deixa de ser em quem levanta e cai", "Furosemida", {"quando": ["noite"]}, geraldo, ["hora"], ["hora"]],
		["depois do almoço ainda é dia", "Furosemida", {"quando": ["almoço"]}, geraldo, [], []],
		["ferro sem falar de comida", "Sulfato ferroso", {"comida": ""}, {}, ["comida"], []]]:
		var l := Receita.modelo(x[1], x[3]).merged(x[2], true)
		var f := Receita.falhas(x[1], l, x[3], 28)
		confere("receita: " + x[0], f == x[4] and Receita.graves(x[1], f, x[3]) == x[5])
		if f != x[4]:
			print("       leu ", f)
	var c := {"remedios": {"Omeprazol": "", "Amoxicilina": ""}, "receitas": {"Omeprazol": {"dias": 0}}, "retorno": 28}
	Receita.completar(c, garganta)
	c.merge(Receita.lida(c, garganta))
	confere("completar escreve o que falta e respeita o que veio escrito", c.leitura == {"Omeprazol": ["sem_dias"], "Amoxicilina": []} and c.mal_escrito == ["Omeprazol"] and c.remedios.Amoxicilina.begins_with("500 mg: 1 cápsula, de 8 em 8 horas"))
	confere("a condição sabe o que saiu bem e mal escrito", Regra.vale({"mal_escrito": ["Omeprazol"], "escreveu": ["Amoxicilina"], "leitura": {"Omeprazol": ["sem_dias"]}}, c, []) and not Regra.vale({"escreveu": ["Omeprazol"]}, c, []) and not Regra.vale({"mal_escrito": ["Amoxicilina"]}, c, []))
	for certa in [true, false]: # no retorno, a pessoa fala da folha
		var f := Ficha.new(Agenda.caminho("debora"), RAIZ + "/papel%s" % certa, 1, "2027-01-04")
		var nova := {"principal": "x", "remedios": {"Cefalexina": ""}, "receitas": {} if certa else {"Cefalexina": {"dias": 0}}, "em_uso": {}, "exames": [], "cuidados": [], "retorno": 7}
		Receita.completar(nova, f.caso)
		f.encerrar(nova)
		f = Ficha.new(Agenda.caminho("debora"), RAIZ + "/papel%s" % certa, 2, "2027-01-11")
		var dita: String = f.caso.perguntas.Combinados[0].resposta
		confere("a receita %s volta na fala" % ("certa" if certa else "sem prazo"), dita in Receita.CLARA if certa else dita.contains("Não dizia por quantos dias"))

func _folhas() -> void: # a folha de cada resultado escrito num caso é inteira, igual sempre e faz sentido por dentro
	var tortos := []
	var vistas := 0
	for id: String in jogo.agenda.pacientes:
		var c := Ficha.ler(Agenda.caminho(id))
		var quem := {"id": id, "genero": c.get("genero", "feminino"), "idade": 40, "nome": c.nome}
		for onde: Dictionary in [c] + c.retorno.versoes:
			for grupo: String in ["exames", "segunda"]:
				for e: String in onde.get(grupo, {}):
					var texto: String = onde[grupo][e]
					var f := Laudo.folha(e, texto, quem)
					vistas += 1
					var normal: bool = texto == Ficha.ler("res://dados/condutas.json").exames[e].normal
					if f.linhas.is_empty() or f != Laudo.folha(e, texto, quem) or (normal and f.linhas.any(func(l: Dictionary) -> bool: return l.fora)):
						tortos.append([id, e, texto])
					for l: Dictionary in f.linhas:
						if l.valor == "" or (l.fora and l.nome != "" and Laudo.sentido(e, l) == ""):
							tortos.append([id, e, l])
					if e == "Hemograma":
						var v := {}
						for l: Dictionary in f.linhas:
							v[l.nome] = Laudo.numero(l.valor)
						if absf(v["Hematócrito"] / v["Hemácias"] * 10.0 - v["VCM"]) > 1.5 or absf(v["Hemoglobina"] / v["Hemácias"] * 10.0 - v["HCM"]) > 0.5 or v["Neutrófilos"] + v["Linfócitos"] > 100:
							tortos.append([id, "Hemograma", v])
			for e: String in onde.get("pressa", {}):
				for p: Dictionary in onde.pressa[e]:
					if p.porque.length() < 20 or p.serve.is_empty() or not p.serve.all(func(s: String) -> bool: return s in ["esperar", "chamar", "repetir", "hospital"]):
						tortos.append([id, e, p])
	confere("as %d folhas de exame são inteiras e coerentes" % vistas, tortos.is_empty() and vistas >= 300)
	if tortos:
		print("       ", tortos.slice(0, 8))
	confere("o rim é estimado pela creatinina, pela idade e pelo sexo", Laudo.filtracao(1.0, 60, "f") == 64 and Laudo.filtracao(1.0, 60, "m") == 86 and Laudo.filtracao(2.0, 60, "m") == 38)
	confere("os números são lidos como se escrevem aqui", Laudo.numero("14.200 /mm³") == 14200.0 and Laudo.numero("8,2 g/dL") == 8.2)

func _pedir(a: Agenda, id: String, c: Dictionary) -> Ficha: # atende a primeira consulta, no dia de hoje da agenda
	a.visitas = [{"id": id, "data": a.hoje, "hora": 450.0, "consulta": 1, "feita": false}]
	var f := a.chamar(id)
	TesteRapido.perguntar_tudo(f)
	a.encerrar_consulta(f, {"principal": "x", "certeza": "Hipótese", "diferenciais": [], "remedios": {}, "em_uso": {}, "exames": [], "cuidados": [], "retorno": 28}.merged(c, true))
	return f

func _outra_agenda(nome: String) -> Agenda:
	limpar(RAIZ + "/" + nome)
	var a := Agenda.new(RAIZ + "/" + nome)
	a.hoje = "2027-01-04"
	a.aberta = true
	return a

func _da_bandeja() -> void: # o que se faz com um resultado entre uma consulta e outra, e como a pessoa volta
	for x: Array in [["chamar", "ligaram", 0, true], ["esperar", "", -1, false]]:
		var a := _outra_agenda("bandeja_" + x[0])
		_pedir(a, "elza", {"exames": ["Hemograma"]})
		a.hoje = "2027-01-05"
		confere("antes do prazo, a bandeja está vazia", a.bandeja().is_empty())
		a.hoje = "2027-01-06"
		var r: Dictionary = a.bandeja()[0]
		confere("no dia certo o resultado aparece, com o dia da volta", a.bandeja().size() == 1 and r.exame == "Hemograma" and r.volta == "2027-02-01" and r.devia.serve == ["chamar"])
		var dia := a.resolver(r, x[0], [1, 3])
		confere("%s: a volta fica para %s" % [x[0], dia], dia == ("2027-01-07" if x[0] == "chamar" else "2027-02-01") and a.bandeja().is_empty() and a.visitas.filter(func(v: Dictionary) -> bool: return not v.feita).size() == 1)
		a.hoje = dia
		var f := a.chamar("elza")
		confere("%s: o que você circulou está no prontuário dela" % x[0], f.achados.any(func(t: String) -> bool: return t.begins_with("Hemograma: hemoglobina 8,2") and t.contains("VCM 68")) and f.laudos.Hemograma.fez == x[0])
		confere("%s: a pessoa volta como quem viveu isso" % x[0], (f.versao == "ligaram") == (x[1] == "ligaram"))
		confere("%s: quem ninguém avisou confia menos" % x[0], f.vinculo == f._vinculo_anterior() + x[2])
		confere("%s: e diz" % x[0], f.caso.falas.any(func(t: Array) -> bool: return t[1] in Ficha.NINGUEM_LIGOU) != x[3])
		var d := Avaliador.avaliar(f, TesteRapido.conduta_boa(f))
		var item: Array = d.mapa.itens.filter(func(i: Dictionary) -> bool: return i.texto.begins_with("Ligar quando"))
		confere("%s: a devolutiva cobra a ligação" % x[0], item.size() == 1 and item[0].tipo == ("feito" if x[3] else "faltou"))
	var a := _outra_agenda("bandeja_susto") # chamar por um exame normal assusta
	_pedir(a, "marlene", {"exames": ["TSH"]})
	a.hoje = "2027-01-11"
	a.resolver(a.bandeja()[0], "chamar", [])
	a.hoje = a.visitas[-1].data
	var f := a.chamar("marlene")
	confere("chamar à toa custa confiança, e a pessoa conta o susto", f.vinculo == f._vinculo_anterior() - 1 and f.caso.falas[0][1] in Ficha.LIGARAM)
	confere("e a devolutiva diz que dava para esperar", Avaliador.resultados(f)[0].estado == "parcial" and Avaliador.resultados(f)[0].porque.begins_with("Dava para esperar"))
	a = _outra_agenda("bandeja_tubo") # a amostra que veio ruim se colhe de novo
	_pedir(a, "jorge", {"exames": ["Hemograma"]})
	a.hoje = "2027-01-06"
	var r: Dictionary = a.bandeja()[0]
	confere("a amostra ruim pede outra coleta", r.devia.serve == ["repetir"] and r.texto.contains("agregados"))
	a.resolver(r, "repetir", [])
	confere("enquanto a segunda não chega, não há o que fazer", a.bandeja().is_empty())
	a.hoje = "2027-01-08"
	r = a.bandeja()[0]
	confere("a segunda coleta chega à parte, e desmente a primeira", r.chave == "Hemograma#2" and r.texto.contains("226 mil") and r.devia.serve == ["esperar"])
	a.resolver(r, "esperar", [])
	a.hoje = "2027-02-01"
	f = a.chamar("jorge")
	confere("no retorno, as duas folhas estão no computador", f.laudos.keys() == ["Hemograma", "Hemograma#2"] and f.fechados() == 0)
	confere("pedir a nova coleta conta a favor", Avaliador.resultados(f)[0].item.begins_with("Pedir outra coleta") and Avaliador.resultados(f)[0].ok)
	a = _outra_agenda("bandeja_fechada") # ninguém abriu a bandeja nem a folha
	_pedir(a, "marlene", {"exames": ["TSH", "Hemograma"]})
	a.hoje = "2027-02-01"
	f = a.chamar("marlene")
	confere("o resultado que ninguém viu espera fechado", f.fechados() == 2 and f.achados.has("Hemograma: folha ainda fechada."))
	var antes: int = Avaliador.avaliar(f, TesteRapido.conduta_boa(f)).mapa.notas.get("seguranca", 100)
	for c: String in f.laudos:
		f.ler_laudo(c, [])
	var depois := Avaliador.avaliar(f, TesteRapido.conduta_boa(f))
	confere("acabar a consulta sem abrir a folha tira segurança", antes < depois.mapa.notas.get("seguranca", 100) and f.achados.has("TSH: nada circulado."))
	f.recomecar()
	confere("recomeçar fecha as folhas de novo", f.fechados() == 2 and f.achados.has("TSH: folha ainda fechada."))
	a = _outra_agenda("bandeja_cedo") # voltar antes do resultado é voltar para nada
	_pedir(a, "marlene", {"exames": ["TSH", "Hemograma"], "retorno": 3})
	a.hoje = "2027-01-07"
	f = a.chamar("marlene")
	confere("quem volta antes do prazo ainda não tem o exame", f.laudos.keys() == ["Hemograma"] and f.achados.has("TSH: ainda na fila."))
	f = Ficha.new(Agenda.caminho("dalva"), RAIZ + "/bandeja_x", 1, "2027-01-04")
	confere("a fila é da pessoa, e a prioridade encurta", f.espera("Endoscopia") == 84 and f.espera("Endoscopia", true) == 9 and f.espera("Hemograma") == 2 and f.espera("Hemograma", true) == 1)

func _na_bandeja() -> void: # na tela: a mesa, a folha, a caneta e as decisões
	var antes: Agenda = jogo.agenda
	var ficha_de_antes: Ficha = jogo.ficha
	if jogo.painel:
		jogo._fechar_painel()
	var a := _outra_agenda("bandeja_tela")
	_pedir(a, "elza", {"exames": ["Hemograma", "Ferritina"]})
	a.hoje = "2027-01-11"
	jogo.agenda = a
	jogo.arrumar_bandeja()
	confere("cada resultado é uma folha em cima da mesa", jogo.sala.na_bandeja == 2)
	jogo.computador("Agenda")
	await quadros(2)
	await apertar("2 resultados na bandeja")
	await quadros(30)
	var p: Painel = jogo.painel
	confere("pelo computador também se chega à bandeja", p.get("folha") != null and p.aberto.exame == "Hemograma")
	confere("nenhuma linha da folha vem destacada", p.folha._linhas.all(func(l: Control) -> bool: return not l.marcada) and p.folha._linhas.size() == 10)
	for i in [1, 3, 6]:
		await clique(p.folha._linhas[i].get_global_rect().get_center())
	await quadros(30)
	confere("a caneta circula o que você clica, sempre em azul", p.folha.marcas == [1, 3, 6] and p.folha._linhas[3].marcada and p.folha._linhas[3].cor == FolhaDoLaudo.CANETA)
	await clique(p.folha._linhas[6].get_global_rect().get_center())
	confere("clicar de novo apaga", p.folha.marcas == [1, 3])
	await foto("x1_bandeja")
	await clique(p.lista.get_child(1).get_global_rect().get_center())
	await quadros(30)
	confere("dá para olhar a outra folha antes de decidir", p.aberto.exame == "Ferritina")
	await clique(p.lista.get_child(0).get_global_rect().get_center())
	await quadros(30)
	confere("e o que foi circulado continua lá", p.aberto.exame == "Hemograma" and p.folha.marcas == [1, 3])
	await apertar("Chamar antes")
	await quadros(2)
	confere("a recepção liga e encaixa a pessoa", a.visitas.any(func(v: Dictionary) -> bool: return v.id == "elza" and v.data == "2027-01-12" and not v.feita) and botao("Próximo") != null)
	await foto("x2_chamou")
	await apertar("Próximo")
	await quadros(30)
	await apertar("Ver no retorno")
	await quadros(2)
	confere("com tudo visto, a bandeja esvazia", a.bandeja().is_empty() and botao("Voltar à sala") != null)
	await apertar("Voltar à sala")
	confere("e a mesa também", jogo.painel == null and jogo.sala.na_bandeja == 0)
	a.hoje = "2027-02-01"
	limpar(RAIZ + "/bandeja_tela")
	_pedir(a, "elza", {"exames": ["Hemograma"]})
	a.hoje = "2027-03-01"
	jogo.ficha = a.chamar("elza")
	jogo.computador("Exames")
	await quadros(2)
	confere("a folha fechada espera na aba dos exames", botao("Abrir a folha") != null)
	await apertar("Abrir a folha")
	await quadros(3)
	confere("abrir conta como lida", jogo.ficha.laudos.Hemograma.visto == "2027-03-01")
	p = jogo.painel
	await clique(p.aberta.get_child(0)._linhas[1].get_global_rect().get_center())
	await quadros(30)
	await foto("x3_folha")
	await apertar("Guardar")
	confere("na lista fica só o que você circulou", botao("Ver a folha") != null and jogo.ficha.achados.has("Hemograma: hemoglobina 8,2 g/dL."))
	jogo.ficha.conduta.devolutiva = Avaliador.avaliar(jogo.ficha, TesteRapido.conduta_boa(jogo.ficha))
	jogo.computador("Devolutiva")
	await quadros(2)
	await apertar("Resultados")
	await quadros(3)
	p = jogo.painel
	var folha: FolhaDoLaudo = p.conteudo.find_children("*", "FolhaDoLaudo", true, false)[0]
	confere("a correção mostra o seu risco e o que passou", folha._linhas[1].cor == FolhaDoLaudo.CANETA and folha._linhas[3].marcada and folha._linhas[3].cor == FolhaDoLaudo.CORRECAO and not folha._linhas[6].marcada)
	await clique(folha._linhas[3].get_global_rect().get_center())
	confere("clicar numa linha diz o que ela quer dizer", p.r_texto.text.contains("Hemácia pequena"))
	await foto("x4_correcao")
	jogo._fechar_painel()
	jogo.agenda = antes
	jogo.ficha = ficha_de_antes
	jogo.arrumar_bandeja()

func _redacoes() -> void:
	var caminho := Agenda.caminho("rosa")
	var textos := {}
	var respostas := {}
	for dia in 12:
		var f := Ficha.new(caminho, RAIZ + "/redacoes%d" % dia, 1, Agenda.somar("2027-01-04", dia))
		for q: Dictionary in f.todas_as_perguntas():
			if q.id == "humor":
				textos[q.pergunta] = true
				respostas[q.rotulo + q.resposta] = true
	confere("a mesma pergunta sai com outras palavras, e a resposta e o nome não mudam", textos.size() == 3 and respostas.size() == 1)
	var um := Ficha.new(caminho, RAIZ + "/redacoes0", 1, "2027-01-04").todas_as_perguntas().map(func(q: Dictionary) -> String: return q.pergunta)
	confere("reabrir a consulta não troca as palavras", um == Ficha.new(caminho, RAIZ + "/redacoes0", 1, "2027-01-04").todas_as_perguntas().map(func(q: Dictionary) -> String: return q.pergunta))
	var falas := Ficha.ler("res://dados/combinados.json")
	var antes := Ficha.new(caminho, RAIZ + "/combinados", 1, "2027-01-04")
	antes.encerrar({"principal": "Episódio depressivo remitido", "remedios": {}, "em_uso": {"Fluoxetina": "Manter"}, "exames": ["TSH"], "cuidados": ["Combinar o prazo do tratamento", "Decidir o tratamento junto"], "retorno": 28})
	var volta := Ficha.new(caminho, RAIZ + "/combinados", 2, "2027-02-01")
	confere("no retorno, dá para cobrar o combinado e os exames", volta.caso.perguntas.has("Combinados") and volta.caso.perguntas.Combinados.size() == 2)
	confere("quem manteve o tratamento cumpriu o prazo", volta.caso.perguntas.Combinados[0].resposta == falas.cuidados["Combinar o prazo do tratamento"].sim)
	for par: Array in [["marlene", "parou", false], ["marlene", "sem_tratamento", true], ["marlene", "isrs_boa", true]]: # largou; piorou sem culpa; melhorou
		var f := Ficha.new(Agenda.caminho(par[0]), RAIZ + "/combinados", 1, "2027-01-04")
		f.encerrar({"remedios": {}, "em_uso": {}, "exames": [], "cuidados": ["Envolver alguém da família"], "retorno": 28})
		f = Ficha.new(Agenda.caminho(par[0]), RAIZ + "/combinados", 2, "2027-02-01")
		var ditos := f._combinados(f.caso.retorno.versoes.filter(func(v: Dictionary) -> bool: return v.nome == par[1])[0])
		confere("cumprir não depende de ter melhorado: " + par[1], (ditos[0].resposta == falas.cuidados["Envolver alguém da família"].sim) == par[2])
	for visto in [true, false]: # a volta pode depender do que foi examinado antes
		var f := Ficha.new(Agenda.caminho("raquel"), RAIZ + "/examinou%s" % visto, 1, "2027-01-04")
		if visto:
			f.achar("Urina, testada na hora: " + f.caso.exame["Urina, testada na hora"])
		f.encerrar({"remedios": {}, "em_uso": {}, "exames": [], "cuidados": [], "retorno": 14})
		f = Ficha.new(Agenda.caminho("raquel"), RAIZ + "/examinou%s" % visto, 2, "2027-01-18")
		confere("a volta sabe o que você examinou: %s" % visto, f.versao == ("sabia" if visto else "desmaiou"))
	confere("a resposta do combinado cabe na evolução", volta.cabe("%s: \"x\"" % volta.caso.perguntas.Combinados[0].rotulo) == ["Subjetivo"])

func _avaliacao_integra(onde: String, a: Dictionary, ids: Array, nomes: Array, condutas: Dictionary) -> void:
	for id: String in a.get("dados", []):
		if id not in ids:
			confere("%s: dado %s" % [onde, id], false)
	for d: String in a.get("principal", {}).keys() + a.get("diferenciais", {}).keys():
		if d.trim_suffix(" (confirmado)") not in nomes:
			confere("%s: diagnóstico %s" % [onde, d], false)
	for d: Dictionary in a.get("diferenciais", {}).values():
		for p: String in d.pista:
			if p not in ids and p != "PA":
				confere("%s: pista %s" % [onde, p], false)
	for bloco in ["seguranca", "plano", "evitar"]:
		for i: Dictionary in a.get(bloco, []):
			_condicao_integra(onde + ": " + i.texto, i.quando, ids, condutas)

func _condicao_integra(onde: String, q: Dictionary, ids: Array, condutas: Dictionary) -> void:
	var exames: Dictionary = condutas.do_corpo
	for chave: String in q:
		var x: Variant = q[chave]
		var ok := true
		match chave:
			"qualquer":
				for alternativa: Dictionary in x:
					_condicao_integra(onde, alternativa, ids, condutas)
			"remedio", "sem_remedio", "usa", "nao_usa", "ja_receitou", "nunca_receitou": ok = x.all(func(n: String) -> bool: return n in condutas.remedios)
			"cuidado", "sem_cuidado": ok = x.all(func(n: String) -> bool: return n in condutas.cuidados)
			"acao": ok = x.keys().all(func(n: String) -> bool: return n in condutas.remedios and x[n].all(func(y: String) -> bool: return y in ["Manter", "Aumentar", "Reduzir", "Suspender"]))
			"examinou": ok = x.all(func(n: String) -> bool: return exames.has(n))
			"exame", "sem_exame", "exames", "chegou", "nao_chegou", "chamou", "guardou", "repetiu": ok = x.all(func(n: String) -> bool: return condutas.exames.has(n))
			"perguntou": ok = x.all(func(n: String) -> bool: return n in ids)
			"atendeu", "nao_atendeu", "contou", "contaram", "nao_contaram": ok = x.all(func(n: String) -> bool: return FileAccess.file_exists(Agenda.caminho(n)))
			"mal_escrito", "escreveu": ok = x.all(func(n: String) -> bool: return Receita.remedios.has(n))
			"leitura": ok = x.keys().all(func(n: String) -> bool: return Receita.remedios.has(n) and x[n].all(func(t: String) -> bool: return Receita.FALHAS.has(t)))
			"ritmo": ok = x.all(func(n: String) -> bool: return n in ["reta", "devagar", "rapido"])
			"tratamento": ok = x.all(func(n: String) -> bool: return n in condutas.remedios or n in condutas.cuidados)
			"retorno_max", "pressao_certa", "mexeu", "nao_mexeu", "depois_de", "dias_min", "dias_max", "vinculo_max", "primeira", "passou_min", "passou_max", "gotas_max", "sem_volta", "segue": pass
			_: ok = false
		if not ok:
			confere("%s: condição %s %s" % [onde, chave, x], false)

func _voltar_outro_dia() -> void:
	var a: Agenda = jogo.agenda
	jogo.usar("computador")
	await quadros(2)
	jogo._encerrar({"principal": "Episódio depressivo", "certeza": "Hipótese", "diferenciais": [], "remedios": {}, "em_uso": {"Amitriptilina": "Reduzir"}, "exames": ["Sódio"], "cuidados": [], "retorno": 14})
	await quadros(2)
	await esc()
	await esperar_cortina()
	await quadros(2)
	await ir("Saída")
	confere("não fecha com gente marcada", a.aberta)
	while a.proximo_evento() > 0 and a.esperando().is_empty():
		a.adiantar()
	await ir("@valdir")
	await sentar_juntos()
	confere("Seu Valdir entra depois do intervalo", jogo.ficha.caso.id == "valdir" and a.minuto >= 13.5 * 60)
	await quadros(30)
	await foto("e1_valdir")
	jogo.ficha.perguntar(jogo.ficha.caso.perguntas["Saúde"][0])
	confere("Valdir conta das gotas", jogo.ficha.ja_usa() == ["Clonazepam"])
	jogo.usar("computador")
	await quadros(2)
	jogo._encerrar({"principal": "Apneia obstrutiva do sono", "certeza": "Hipótese", "diferenciais": [], "remedios": {}, "em_uso": {"Clonazepam": "Suspender"}, "exames": ["Polissonografia"], "cuidados": ["Orientar a não dirigir com sono"], "retorno": 14})
	await quadros(2)
	await esc()
	await esperar_cortina()
	await quadros(2)
	confere("quem tem receita espera na farmácia", a.farmacia.receitas.map(func(x: Dictionary) -> String: return x.id) == ["marlene"])
	for r: String in a.farmacia.receita_de("marlene").itens:
		a.farmacia.entregar("marlene", r)
		a.farmacia.enviar("marlene", r)
	jogo.unidade.liberar("marlene", a.farmacia.concluir("marlene") == Farmacia.CENTRAL)
	await ir("Saída")
	await foto("e2_calendario")
	await esperar_cortina()
	confere("o calendário para no dia em que chega um resultado, mesmo sem ninguém marcado", a.hoje == "2027-01-06" and a.de_hoje().is_empty() and jogo.sala.na_bandeja == 0 and a.bandeja().size() > 0)
	await ir("Saída")
	confere("e, ao abrir a porta, as folhas estão na mesa", a.aberta and jogo.sala.na_bandeja == a.bandeja().size())
	await foto("e2_bandeja")
	while a.de_hoje().is_empty():
		if not a.aberta:
			await ir("Saída")
		await ir("Saída")
		await esperar_cortina()
	confere("o calendário anda até o próximo dia com gente", a.hoje == "2027-01-18" and not a.aberta and a.de_hoje().size() == 3)
	await ir("Saída")
	await ir("@marlene")
	await sentar_juntos()
	confere("Marlene volta conforme a conduta", jogo.ficha.versao == "isrs_cedo" and jogo.ficha.retorno())
	confere("os exames chegaram, e a folha está fechada", jogo.ficha.achados.has("TSH: folha ainda fechada.") and jogo.ficha.laudos["TSH"].texto.begins_with("2,3") and jogo.ficha.fechados() == jogo.ficha.laudos.size())
	await quadros(20)
	while jogo.painel == null:
		jogo.usar("paciente")
		await quadros(2)
	await perguntar("Retorno", "Efeitos ruins")
	await foto("e3_retorno")
	await esc()
	jogo.usar("computador")
	await quadros(2)
	confere("o histórico segue a ordem da ficha", jogo.painel.campo.text.find("Nome:") < jogo.painel.campo.text.find("Queixa Principal:"))
	await foto("e4_soap")
	jogo.painel.abrir(jogo.painel._pagina("Subjetivo"))
	await quadros(2)
	await foto("e5_subjetivo")
	await esc()

func _versoes() -> void: # cada conduta leva à volta esperada, inclusive na terceira consulta
	var base := {"principal": "x", "certeza": "Hipótese", "diferenciais": [], "remedios": {}, "em_uso": {}, "exames": [], "cuidados": [], "retorno": 14}
	for id: String in jogo.agenda.pacientes:
		var vistas := []
		for v: Dictionary in TesteRapido.caminhos(id).voltas:
			limpar(RAIZ + "/v")
			var data := "2027-01-04"
			var n := 1
			for quem: String in v.get("atendeu", []): # a volta que só existe para quem já atendeu um parente
				TesteRapido.atender_parente(RAIZ + "/v", quem, data)
			for p: Dictionary in v.passos:
				var antes := Ficha.new(Agenda.caminho(id), RAIZ + "/v", n, data)
				TesteRapido.medir(antes, p.conduta.get("mal_medida", false))
				var c := base.merged({"retorno": int(p.dias)}, true).merged(p.conduta, true) # sem dias, a pessoa saiu sem volta marcada
				Receita.completar(c, antes.caso)
				antes.encerrar(c)
				data = Agenda.somar(data, TesteRapido.dias_ate_voltar(antes, p)) # o dia em que ela vem, e não o marcado
				n += 1
			var volta := Ficha.new(Agenda.caminho(id), RAIZ + "/v", n, data)
			vistas.append(volta.versao)
			confere("%s, %dª consulta, %s: %s" % [id, n, v.mostra, v.versao], volta.versao == v.versao)
			if volta.versao != v.versao:
				print("       veio ", volta.versao)
		for v: Dictionary in Ficha.ler(Agenda.caminho(id)).retorno.versoes:
			if v.nome not in vistas:
				confere("%s: %s tem um caminho de exemplo" % [id, v.nome], false)
		limpar(RAIZ + "/v")
		var f := Ficha.new(Agenda.caminho(id), RAIZ + "/v", 1, "2027-01-04")
		TesteRapido.perguntar_tudo(f)
		TesteRapido.examinar_tudo(f)
		var d := Avaliador.avaliar(f, TesteRapido.conduta_boa(f))
		confere("%s: a conduta boa tira %d" % [id, d.total], d.total >= 90)
	for c: Array in [["lourdes", {"remedios": {"Fluoxetina": ""}}, 14, 12], ["marcio", {}, 14, 4], ["tais", {}, 28, 5], ["tais", {"em_uso": {"Fluoxetina": "Suspender"}}, 28, 28], ["osvaldo", {}, 28, 12], ["osvaldo", {"em_uso": {"Diclofenaco": "Suspender"}}, 28, 28], ["leandro", {"remedios": {"Diclofenaco": ""}}, 0, 1],
		["fabio", {"remedios": {"Diclofenaco": ""}}, 7, 2], ["neide", {"cuidados": ["Chamar o SAMU agora"]}, 1, 10], ["rosa", {}, 28, 28], ["rosa", {}, 0, 28], ["vanessa", {"exames": ["Ultrassom de abdome"]}, 0, 50], ["neide", {"cuidados": ["Chamar o SAMU agora"]}, 0, 10],
		["simone", {}, 14, 2], ["odete", {"cuidados": ["Enviar ao hospital hoje"]}, 7, 7], ["odete", {}, 14, 2], ["larissa", {"remedios": {"Fosfomicina": ""}}, 14, 14], ["simone", {"remedios": {"Fosfomicina": ""}}, 7, 3], ["rafael", {"remedios": {"Ceftriaxona": "", "Azitromicina": ""}}, 7, 21], ["rafael", {"remedios": {"Ceftriaxona": "", "Azitromicina": ""}, "cuidados": ["Avisar e tratar as parcerias"]}, 7, 7]]:
		limpar(RAIZ + "/v")
		var f := Ficha.new(Agenda.caminho(c[0]), RAIZ + "/v", 1, "2027-01-04")
		f.encerrar(base.merged({"retorno": c[2]}, true).merged(c[1], true))
		confere("%s pede %d dias e volta em %d" % [c[0], c[2], c[3]], f.prazo(c[2]) == c[3])

func _por_conta_propria() -> void: # quem saiu sem volta marcada aparece sozinho, e a agenda não conta antes
	var a := _outra_agenda("sozinha")
	_pedir(a, "rosa", {"retorno": 0}) # segue igual ou pior: aparece em quatro semanas
	var v: Dictionary = a.visitas.filter(func(x: Dictionary) -> bool: return not x.feita)[0]
	confere("saiu sem volta e piorou: vem em quatro semanas, sem hora", v.data == "2027-02-01" and v.veio == "sozinha")
	confere("a agenda não entrega quem vai aparecer", a.surpresa(v) and a.marcadas(a.visitas).size() == 1 and "rosa" in a.sem_retorno())
	a.hoje = "2027-01-11"
	a.chamar_de_volta("rosa")
	v = a.visitas.filter(func(x: Dictionary) -> bool: return not x.feita)[0]
	confere("mandar procurar antes troca o dia", v.data == "2027-01-12" and v.veio == "procurada" and not a.surpresa(v))
	a.hoje = v.data
	a.minuto = 600.0
	confere("quem foi procurada diz que foi", a.chamar("rosa").caso.falas[0][1] in Ficha.PROCURADA)
	a = _outra_agenda("ficou")
	_pedir(a, "rosa", {"retorno": 0})
	a.fechar_ubs()
	confere("o calendário vai até o dia dela", a.hoje == "2027-02-01" and a.marcadas(a.visitas).size() == 1)
	a.aberta = true
	a.minuto = 600.0
	confere("no dia, ela está na sala de espera", a.marcadas(a.visitas).size() == 2 and a.esperando().size() == 1)
	var f := a.chamar("rosa")
	confere("e conta por que veio", f.caso.falas[0][1] in Ficha.SOZINHA and f.achados.any(func(t: String) -> bool: return t.contains("Sem hora marcada, 28 dias")))
	confere("a consulta guarda como ela veio", Ficha.new(Agenda.caminho("rosa"), a.raiz, 2, a.hoje).veio == "sozinha")
	a = _outra_agenda("sarou")
	_pedir(a, "rita", {"retorno": 0})
	confere("quem sarou não volta à toa", a.visitas.all(func(x: Dictionary) -> bool: return x.feita))
	for x: Array in [["esperar", 28], ["", 14]]: # um resultado grave de quem não tem volta: arquivado, ou nem aberto
		a = _outra_agenda("grave_" + x[0])
		_pedir(a, "elza", {"exames": ["Hemograma"], "retorno": 0})
		a.visitas = a.visitas.filter(func(y: Dictionary) -> bool: return y.feita)
		a.hoje = "2027-01-06"
		var r: Dictionary = a.bandeja()[0]
		if x[0] == "esperar":
			a.resolver(r, "esperar", [])
		else:
			a.fechar_ubs()
		var ate: Array = a.visitas.filter(func(y: Dictionary) -> bool: return not y.feita)
		confere("resultado grave %s: aparece em até %d dias" % ["arquivado" if x[0] else "sem ler", x[1]], ate.size() == 1 and ate[0].veio == "sozinha" and Agenda.entre("2027-01-06", ate[0].data) <= x[1] + 3)

func _voltas_tardias() -> void: # quem volta meses depois: a pergunta sem nota, e a linha do tempo
	var origens: Dictionary = Ficha.ler("res://dados/condutas.json").origens
	var quantas := {true: 0, false: 0}
	jogo._fechar_painel() if jogo.painel else null
	for id: String in jogo.agenda.pacientes:
		for t: Dictionary in Ficha.ler(Agenda.caminho(id)).retorno.versoes.filter(func(v: Dictionary) -> bool: return v.has("origem")):
			var a := _outra_agenda("meses")
			TesteRapido.montar_volta(a, id, TesteRapido.caminhos(id).voltas.filter(func(v: Dictionary) -> bool: return v.versao == t.nome)[0].passos)
			a.minuto = 600.0
			var f := a.chamar(id)
			var onde := "%s/%s" % [id, t.nome]
			var erro: bool = "curso" not in t.origem.certas
			quantas[erro] += 1
			TesteRapido.perguntar_tudo(f)
			TesteRapido.examinar_tudo(f)
			var c := TesteRapido.conduta_boa(f)
			var d := Avaliador.avaliar(f, c)
			var muda := Avaliador.avaliar(f, c.merged({"origem": []}, true))
			var troca := Avaliador.avaliar(f, c.merged({"origem": origens.keys().filter(func(o: String) -> bool: return o not in t.origem.certas).slice(0, 2)}, true))
			confere("%s: a resposta não muda a nota" % onde, f.versao == t.nome and d.total == muda.total and d.total == troca.total and d.prestigio == troca.prestigio)
			confere("%s: acertar, calar e errar têm comentário" % onde, d.mapa.origens.all(func(o: Dictionary) -> bool: return o.estado == "certa") and muda.mapa.origens.all(func(o: Dictionary) -> bool: return o.estado == "esquecida") and troca.mapa.origens.size() == 2 + t.origem.certas.size() and troca.mapa.origens.all(func(o: Dictionary) -> bool: return o.texto != ""))
			var marcas: Array = d.mapa.caminho.reduce(func(l: Array, p: Dictionary) -> Array: return l + p.itens, []).filter(func(i: Dictionary) -> bool: return i.estado in ["evitar", "faltou"])
			confere("%s: a linha do tempo aponta o que houve, e só quando houve" % onde, marcas.is_empty() != erro and d.mapa.caminho.size() == f.numero and int(d.mapa.caminho[-2].dias) >= int(t.quando.sem_volta))
			confere("%s: o prontuário guarda o comentário" % onde, d.texto.contains("DE ONDE VEIO ESTA VOLTA"))
			var p: Painel = load("res://scripts/painel_devolutiva.gd").new()
			p.devolutiva = d
			p.aba = "Devolutiva"
			jogo._abrir(p, f)
			await quadros(2)
			confere("%s: um cartão por coisa feita, e as abas cabem" % onde, p.cartoes.size() == d.mapa.origens.size() + d.mapa.caminho.reduce(func(s: int, y: Dictionary) -> int: return s + y.itens.size(), 0) and p.corpo.get_children().filter(func(b: Node) -> bool: return b is Button and absf(b.position.y - 80) < 1.0 and b.text != "Continuar").all(func(b: Button) -> bool: return b.position.x + b.size.x <= 520))
			var ultimo: Cartao = p.cartoes.values()[-1]
			await clique(ultimo.get_global_rect().get_center())
			confere("%s: clicar explica" % onde, p.r_texto.get_parsed_text().contains(d.mapa.origens[-1].texto.left(30)))
			await foto("h_%s" % t.nome)
			jogo._fechar_painel()
	confere("nem toda volta tardia é erro: %d por erro, %d não" % [quantas[true], quantas[false]], quantas[true] == 10 and quantas[false] == 5)
	var ag := _outra_agenda("meses")
	TesteRapido.montar_volta(ag, "cida", TesteRapido.caminhos("cida").voltas.filter(func(v: Dictionary) -> bool: return v.versao == "receita_vencida")[0].passos)
	ag.minuto = 600.0
	var g := ag.chamar("cida")
	var q: Painel = load("res://scripts/painel_conduta.gd").new()
	q.aba = "Diagnóstico"
	jogo._abrir(q, g)
	await quadros(2)
	confere("quem volta meses depois abre com a pergunta", q.area == q.ORIGEM and q.lista.find_children("*", "Button", true, false).size() == origens.size())
	await apertar(origens.volta)
	await apertar(origens.exame)
	await apertar(origens.pergunta)
	confere("duas respostas, e a terceira avisa", q.rascunho.origem == ["volta", "exame"] and q.aviso.text != "")
	await apertar(origens.exame)
	confere("apertar de novo tira", q.rascunho.origem == ["volta"])
	await foto("h_pergunta")
	await clique(q.menu["Coração e vasos"].get_global_rect().get_center())
	confere("os diagnósticos continuam no lugar", q.lista.find_children("*", "Button", true, false).all(func(b: Button) -> bool: return b.has_meta("de")))
	jogo._fechar_painel()

func _modo_desenvolvedor() -> void:
	var a: Agenda = jogo.agenda
	confere("sem o modo, F2 não faz nada", not jogo.desenvolvedor)
	jogo.queue_free()
	await quadros(2)
	var inicio: Node = load("res://cenas/inicio.tscn").instantiate()
	root.add_child(inicio)
	await quadros(3)
	await foto("j1_inicio")
	inicio.queue_free()
	jogo = load("res://cenas/jogo.tscn").instantiate()
	jogo.raiz_dos_dados = RAIZ + "/dev"
	jogo.desenvolvedor = true
	root.add_child(jogo)
	await quadros(3)
	confere("o modo de teste abre o painel", jogo.painel != null and botao("Primeira consulta") != null)
	a = jogo.agenda
	var gente := func() -> Array: return jogo.painel.lista_de_gente.get_children().filter(func(b: Control) -> bool: return b.has_meta("id")).map(func(b: Control) -> String: return b.get_meta("id"))
	await clique(jogo.painel.lista_de_gente.get_children().filter(func(b: Control) -> bool: return b is Button and b.text.contains("fluoxetina"))[0].get_global_rect().get_center())
	await quadros(2)
	confere("abrir um grupo mostra as seis pessoas da mesma queixa", gente.call().has("rosa") and gente.call().has("tais"))
	await foto("j2a_grupos")
	jogo.painel.procurado = "lea"
	jogo.painel._listar()
	confere("a busca acha pelo nome", gente.call() == ["leandro"])
	jogo.painel.procurado = ""
	jogo.painel._outra_area()
	await quadros(2)
	confere("a área filtra", gente.call().all(func(id: String) -> bool: return a.pacientes[id].tema == jogo.painel.area))
	jogo.painel.area = ""
	jogo.painel._escolher("valdir")
	await quadros(2)
	await foto("j2_pacientes")
	await apertar("Pressão")
	await quadros(2)
	await foto("j2c_treino")
	await apertar("Hiato auscultatório")
	await quadros(2)
	confere("treina a pressão fora de consulta", jogo.painel.treino and jogo.painel.braco.has("hiato") and jogo.ficha == null)
	await medir(200, "Devagar")
	await apertar("Anotar medida")
	confere("o treino conta a verdade", jogo.painel.r_aviso.text.contains("172/98"))
	await foto("j2d_medida")
	await esc()
	await tecla(KEY_F2)
	await apertar("Paciente")
	await quadros(2)
	confere("os desfechos ficam escondidos até você pedir", botao("3ª consulta: Depois do especialista") == null)
	await apertar("Revelar diagnóstico e desfechos")
	await quadros(2)
	await foto("j2b_revelado")
	var volta := botao("3ª consulta: Depois do especialista")
	volta.get_parent().get_parent().ensure_control_visible(volta)
	await quadros(2)
	await apertar("3ª consulta: Depois do especialista")
	await quadros(3)
	confere("monta a terceira consulta de Valdir", jogo.ficha.versao == "cpap" and jogo.ficha.numero == 3 and not jogo.sala.fora() and a.atual == "valdir" and jogo.painel == null)
	confere("as anteriores estão encerradas e escritas", jogo.ficha.anteriores().contains("Polissonografia") and Ficha.ler(jogo.ficha._caminho(1)).conduta.devolutiva.has("mapa"))
	await quadros(20)
	await foto("j3_valdir")
	await tecla(KEY_F2)
	await apertar("Consulta")
	await quadros(2)
	await foto("j4_consulta")
	for t in ["Perguntar tudo", "Examinar tudo", "Preencher o prontuário"]:
		await apertar(t)
		await quadros(2)
	confere("preenche a consulta de uma vez", jogo.ficha.prontuario["Subjetivo"].length() > 40 and jogo.ficha.prontuario["PA"].contains("/"))
	for t: String in ["Conversa", "Exame físico", "Pressão", "Balança", "Papel", "Armário", "Prontuário", "Exames", "Diagnóstico", "Plano"]:
		await tecla(KEY_F2)
		await clique(jogo.painel.folha.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == t)[0].get_global_rect().get_center())
		await quadros(2)
		confere("vai direto para " + t, jogo.painel != null and jogo.painel.get_script() != load("res://scripts/painel_teste.gd"))
	await tecla(KEY_F2)
	await apertar("Encerrar com conduta boa")
	await quadros(2)
	confere("encerra e mostra a devolutiva", jogo.painel.cartoes.size() > 3 and a.atual == "")
	await foto("j5_devolutiva")
	await esc()
	await esperar_cortina()
	await tecla(KEY_F2)
	await apertar("Dia e números")
	await quadros(2)
	var antes := a.hoje
	await apertar("Pular 1 semana")
	await quadros(2)
	confere("pula uma semana sem perder ninguém", Agenda.entre(antes, a.hoje) >= 7 and a.visitas.filter(func(v: Dictionary) -> bool: return not v.feita and v.data < a.hoje).is_empty())
	await apertar("Relógio: andando")
	await quadros(2)
	confere("para o relógio", jogo.relogio_parado)
	await foto("j6_dia")
	jogo.painel.pediu.emit("dominio", ["Sono", 1])
	jogo.painel.pediu.emit("prestigio", 10)
	await quadros(2)
	confere("mexe nos números", a.dominio("Sono") > 0 and a.prestigio >= 20)
	await esc()

func _escrever_em_sequencia(p: Painel) -> void:
	var f: Ficha = jogo.ficha
	await tecla(KEY_ENTER)
	confere("Enter desce para o campo seguinte", p.ultimo == p.linhas["Idade"] and p.ultimo.has_focus())
	await tecla(KEY_TAB, true)
	confere("Shift+Tab volta ao campo de cima", p.ultimo == p.linhas["Nome"] and p.ultimo.has_focus())
	p.linhas["Extra"].grab_focus()
	await tecla(KEY_ENTER)
	confere("no fim da página, Enter abre a seguinte", p.pagina.nome == "Queixa Principal" and p.campo.has_focus())
	p.campo.insert_text_at_caret("a")
	await tecla(KEY_ENTER, true)
	p.campo.insert_text_at_caret("b")
	await quadros(2)
	confere("Shift+Enter quebra a linha", p.campo.text == "a\nb" and p.pagina.nome == "Queixa Principal")
	p.campo.text = ""
	await tecla(KEY_ENTER)
	await tecla(KEY_ENTER)
	confere("Enter não deixa linha no texto e passa ao grupo seguinte", p.pagina.nome == "Sintomas Gerais" and p.campo.text == "" and f.prontuario["Queixa Principal"] == "" and f.prontuario["HDA"] == "")
	await tecla(KEY_TAB, true)
	confere("Shift+Tab volta à página anterior", p.pagina.nome == "HDA")
	var vezes := 0
	while root.gui_get_focus_owner() != p.b_diagnostico and vezes < 80:
		await tecla(KEY_ENTER)
		vezes += 1
	confere("Enter percorre o prontuário inteiro (%d) e para no diagnóstico" % vezes, vezes < 80 and p.pagina.nome not in ["HDA", "Consultas anteriores"])
	p.abrir(p._pagina("Identificação"))
	await quadros(2)

func _tamanhos_de_janela() -> void: # com a UBS à vista e nada aberto
	var antes := root.size
	jogo._calar()
	for pedido: Vector2i in [Vector2i(1366, 768), Vector2i(1920, 1009), Vector2i(1920, 1200), Vector2i(3440, 1440)]:
		root.size = pedido
		await quadros(3)
		var t := root.size # num monitor menor, a janela pode não chegar ao que se pediu
		var visivel := root.get_visible_rect()
		var tela: Rect2 = jogo.tela.get_global_rect()
		var ok := tela.is_equal_approx(visivel) and absf(jogo.sala.size.x / float(jogo.sala.size.y) - t.x / float(t.y)) < 0.02
		ok = ok and visivel.encloses(jogo.relogio.get_global_rect()) and visivel.end.y - jogo.relogio.get_global_rect().end.y < 70
		var sacola: Rect2 = jogo.guia.sacola.get_global_rect()
		ok = ok and jogo.guia.sacola.is_visible_in_tree() and visivel.encloses(sacola) and sacola.position.x - visivel.position.x < 12 and not sacola.intersects(jogo.relogio.get_global_rect())
		await esc()
		ok = ok and jogo.painel is PainelMenu and visivel.encloses(jogo.painel.get_global_rect())
		await clique(botao("Continuar").get_global_rect().get_center())
		await quadros(2)
		confere("o jogo preenche %dx%d" % [t.x, t.y], ok and jogo.painel == null)
	root.size = antes
	await quadros(3)

func _pesar() -> void: # uma vez até o fim, com o clique, e as outras saltando
	var s: Sala = jogo.sala
	var hora: float = jogo.agenda.minuto
	var f: Ficha = jogo.ficha
	jogo.sala.expressao = "neutro"
	await usar("balanca")
	confere("quem vai se pesar deixa a cadeira", s.pesagem != null and s.paciente == null and f.caso.balanca not in f.achados)
	var fora := 0
	var n := 0
	while s.pesagem.etapa != Pesagem.LE and n < 1200:
		await physics_frame
		n += 1
		if s.pesagem.etapa == Pesagem.VAI and s.pesagem.pessoa.fazendo == Pessoa.ANDA and s.pesagem.pessoa.position.z > Pesagem.FRENTE.z and not s.livre(s.pesagem.pessoa.position, true):
			fora += 1
	confere("chega à balança sem atravessar os móveis (%d quadros)" % n, n < 1200 and fora < 3) # um quadro no canto da folga não conta
	confere("o visor mostra o peso e a altura do caso", s.visor.texto == "66,0 kg\n1,62 m")
	confere("balança vira achado", f.caso.balanca in f.achados)
	await quadros(30)
	await foto("6b_balanca")
	jogo.usar("esfigmo")
	confere("ninguém mede a pressão de quem está na balança", jogo.painel == null)
	await tecla(KEY_I)
	confere("a sacola espera a leitura, e o guia da farmácia sai da frente", jogo.painel == null and not jogo.guia.visible)
	await clique(root.get_visible_rect().size / 2.0 - Janela.sobra)
	confere("o clique manda descer", s.pesagem.etapa == Pesagem.VOLTA and not jogo._na_balanca())
	n = 0
	while s.pesagem and n < 1200:
		await physics_frame
		n += 1
	await quadros(3)
	confere("volta e se senta", s.pesagem == null and s.paciente != null and s.objetos.has("paciente"))
	await tecla(KEY_I)
	confere("depois da balança, I abre a sacola", jogo.painel != null and jogo.painel.onde == "sacola")
	await esc()
	s.levantar()
	await quadros(30)
	await tecla(KEY_SPACE)
	confere("Espaço pula quando ninguém está se pesando", s.pulo > 0.0)
	await quadros(90)
	confere("e volta ao chão", s.pulo == 0.0)
	s.sentar_se()
	await quadros(30)
	confere("pesar não gasta a consulta", absf(jogo.agenda.minuto - hora) < 0.1)
	await usar("balanca")
	confere("de novo, só mostra o resultado", jogo.painel != null and s.pesagem == null)
	await esc()
	f.achados.erase(f.caso.balanca)
	await usar("balanca")
	await quadros(20)
	await tecla(KEY_SPACE)
	await esperar_cortina()
	confere("quem pula vê o resultado e a pessoa já está sentada", jogo.painel != null and s.pesagem == null and s.paciente != null and f.caso.balanca in f.achados)
	await esc()

func _ouvir(c: Coracao, segundos: int) -> PackedFloat32Array: # aos pedaços, como na tela
	var x := PackedFloat32Array()
	for i in segundos * 60:
		x.append_array(c.amostras(Coracao.T / 60))
	return x

func _energia(c: Coracao, foco: String, peca: String, posicao: String, manobra := "") -> Dictionary: # quanto som há em cada fase, longe das bulhas
	c.pesos = {foco: 1.0}
	c.peca = peca
	c.posicao = posicao
	_ouvir(c, 1)
	if manobra != "":
		c.fazer(manobra)
		_ouvir(c, 3)
	var de := c.agora
	var x := _ouvir(c, 5)
	var soma := {"sistole": 0.0, "diastole": 0.0}
	var n := {"sistole": 1, "diastole": 1}
	for b: Array in c.batidas:
		for fase: Array in [["sistole", b[0], b[1]], ["diastole", b[1], b[2]]]:
			for i in range(int(lerpf(fase[1], fase[2], 0.3)) - de, int(lerpf(fase[1], fase[2], 0.75 if fase[0] == "sistole" else 0.95)) - de):
				if i >= 0 and i < x.size():
					soma[fase[0]] += x[i] * x[i]
					n[fase[0]] += 1
	return {"sistole": sqrt(soma.sistole / n.sistole), "diastole": sqrt(soma.diastole / n.diastole)}

func _coracao_com(som: String, resto := {}) -> Coracao:
	var c := {"ritmo": "regular", "achados": []}
	if som != "":
		c.achados.append({"som": som}.merged(Ficha.ler("res://dados/coracao.json").sons[som]))
	return Coracao.new(c.merged(resto, true), 72, 5)

func _o_coracao() -> void: # o que se ouve bate com o que está escrito, e o que você descreve é comparado com isso
	var sons: Dictionary = Ficha.ler("res://dados/coracao.json").sons
	var silencio := _energia(_coracao_com(""), "aortico", "diafragma", "deitado")
	confere("coração normal é quieto entre as bulhas", silencio.sistole < 0.03 and silencio.diastole < 0.03)
	for nome: String in sons:
		var a: Dictionary = sons[nome]
		if a.tipo != "sopro":
			continue
		var foco: String = a.focos.keys()[0]
		for f: String in a.focos:
			if a.focos[f] > a.focos[foco]:
				foco = f
		var melhor: Array = ["deitado", 0.0]
		for p: String in a.posicao:
			if a.posicao[p] > melhor[1]:
				melhor = [p, a.posicao[p]]
		var e := _energia(_coracao_com(nome), foco, "campanula" if a.get("altura") == "grave" else "diafragma", melhor[0])
		var certo: bool = e.sistole > e.diastole * 2.0 if a.fase == "sistole" else e.diastole > e.sistole * 2.0 if a.fase == "diastole" else minf(e.sistole, e.diastole) > 0.03
		if not certo or maxf(e.sistole, e.diastole) < silencio.sistole * 1.5:
			confere("%s soa na fase certa (%.3f na sístole, %.3f na diástole)" % [nome, e.sistole, e.diastole], false)
	confere("todo sopro soa na sua fase", true)
	var deitado: float = _energia(_coracao_com("musculo"), "tricuspide", "diafragma", "deitado").sistole
	confere("em pé, o sopro do músculo cresce e o inocente some", _energia(_coracao_com("musculo"), "tricuspide", "diafragma", "em_pe").sistole > deitado * 1.15 \
		and _energia(_coracao_com("vibrante"), "tricuspide", "diafragma", "em_pe").sistole < _energia(_coracao_com("vibrante"), "tricuspide", "diafragma", "deitado").sistole * 0.8)
	confere("agachar faz o contrário", _energia(_coracao_com("musculo"), "tricuspide", "diafragma", "em_pe", "agachar").sistole < deitado)
	confere("o ruflar só aparece na campânula encostada", _energia(_coracao_com("mitral_estreita"), "mitral", "campanula", "lado_esquerdo").diastole > 3.0 * _energia(_coracao_com("mitral_estreita"), "mitral", "apertada", "lado_esquerdo").diastole)
	var irregular := _coracao_com("", {"ritmo": "irregular"})
	irregular.fc = 110.0
	irregular.dados.pulso_no_punho = 86
	_ouvir(irregular, 20)
	confere("no ritmo irregular, nem toda batida chega ao punho", irregular.batidas.any(func(b: Array) -> bool: return not b[3]) and irregular.batidas.any(func(b: Array) -> bool: return b[3]))

	var gente := Ficha.ler("res://dados/pacientes.json")
	for id: String in gente.longos + gente.curtos: # descrever o que há vale tudo; dizer que é normal, só quando é
		var c := Ficha.new(Agenda.caminho(id), RAIZ + "/coracoes").coracao()
		var v := Descricao.verdade(c)
		var d := {"ritmo": v.ritmo, "extras": v.extras.duplicate(), "sopro": v.sopro}
		if v.sopro != "nao":
			d.onde = v.onde[0]
			for campo: String in Descricao.CAMPOS:
				if v[campo]:
					d[campo] = v[campo][0]
		var r1 := Descricao.corrigir(d, c)
		var r2 := Descricao.corrigir(Descricao.normal(), c)
		if r1.vale < 0.999 or (r2.vale > 0.9) != (v.sopro == "nao" and v.ritmo == "regular" and v.extras.is_empty()) or Descricao.em_texto(d).contains("<null>"):
			confere("%s: descrição do coração (%s, %s)" % [id, r1, r2], false)
	confere("em todos os pacientes, descrever o que há vale tudo", true)
	var trocou := Descricao.corrigir({"ritmo": "regular", "extras": [], "sopro": "diastole", "onde": "tricuspide"}, _coracao_com("vibrante").dados)
	confere("trocar sístole por diástole volta explicado pelo pulso", trocou.vale < 0.5 and trocou.texto.contains("pulso do pescoço"))
	confere("inventar sopro custa mais que perder o inocente", Descricao.corrigir({"ritmo": "regular", "extras": [], "sopro": "sistole", "onde": "mitral"}, _coracao_com("").dados).vale < Descricao.corrigir(Descricao.normal(), _coracao_com("vibrante").dados).vale)

func _pulmao_em(torax: Array, ponto: String, segundos := 4.0) -> Array: # quanto se ouve com o ar entrando e com o ar saindo, respirando fundo
	var p := Pulmao.new(torax, "homem", 3)
	p.pesos = {ponto: 1.0}
	p.fundo = true
	p.ciclos.clear()
	p._eventos.clear()
	p._novo_ciclo(0)
	var soma := [0.0, 0.0]
	var n := [1, 1]
	while p.agora < segundos * Pulmao.T:
		var c := p.ciclo()
		var qual := 0 if p.agora < c[1] else 1
		var parado: bool = p.agora >= c[2]
		var x := p.amostras(300)
		if parado:
			continue
		for v in x:
			soma[qual] += v * v
		n[qual] += x.size()
	return [sqrt(soma[0] / n[0]), sqrt(soma[1] / n[1]), p]

func _o_pulmao() -> void: # o ar, a batida e a voz seguem o que está escrito, e descrever o que há vale tudo
	var b := "base_costas_direito"
	var normal := _pulmao_em([], b)
	confere("no pulmão normal, o ar se ouve mais entrando que saindo", normal[0] > normal[1] * 1.5 and normal[0] > 0.02)
	confere("onde não há ar, não se ouve nada", _pulmao_em([{"ponto": b, "murmurio": 0.0}], b)[0] < 0.001)
	var soprado := _pulmao_em([{"ponto": b, "respiracao": "bronquica"}], b)
	confere("o som soprado é igual nos dois tempos", absf(soprado[0] - soprado[1]) < soprado[0] * 0.4)
	confere("o assobio aparece quando o ar sai", _pulmao_em([{"ponto": b, "sons": [{"tipo": "sibilos", "fase": "expiracao"}]}], b)[1] > normal[1] * 2.0)
	confere("o ruído da garganta aparece quando o ar entra", _pulmao_em([{"ponto": "pescoco", "sons": [{"tipo": "estridor", "fase": "inspiracao"}]}], "pescoco")[0] > _pulmao_em([], "pescoco")[0] * 1.2)
	var estala := Pulmao.new([{"ponto": b, "sons": [{"tipo": "estalos_grossos", "fase": "inspiracao", "inicio": 0.1, "fim": 0.9}]}], "homem", 3)
	var contar := func() -> int:
		estala._eventos.clear()
		estala.ciclos.clear()
		estala._novo_ciclo(estala.agora)
		return estala._eventos.size()
	var antes: int = contar.call()
	estala.tossir()
	estala.amostras(300)
	confere("a tosse tira os estalos grossos do lugar", contar.call() < antes)
	var mole := Pulmao.new([{"ponto": b, "fremito": 0.0}, {"ponto": "base_costas_esquerdo", "fremito": 1.5}], "homem", 3)
	mole.falar()
	mole.amostras(2000)
	confere("a voz some no líquido e cresce no pulmão endurecido", mole.tremor({b: 1.0}) == 0.0 and mole.tremor({"base_costas_esquerdo": 1.0}) > 1.2)
	var cansa := Pulmao.new([], "homem", 3)
	cansa.fundo = true
	for i in 60 * 60:
		cansa.amostras(367)
		if cansa.tonta > 0.0:
			break
	confere("respirar fundo sem parar dá tontura", cansa.tonta > 0.0)
	var bate := Pulmao.new([], "homem", 3)
	var pico := 0.0
	for i in 120: # clicar sem parar: cada golpe cala o anterior
		bate.bater("timpanico_alto")
		for v in bate.amostras(368):
			pico = maxf(pico, absf(v))
	confere("bater depressa não soma os sons (%.2f)" % pico, pico > 0.3 and pico < 0.8 and bate.batida._golpes.size() < 4)
	confere("nada estoura no fone", Coracao.macio(0.5) == 0.5 and Coracao.macio(9.0) <= 0.9 and Coracao.macio(-9.0) >= -0.9)
	for anda: Array in [["pulmão", Pulmao.new([], "homem", 3), 0.06], ["coração", _coracao_com("").dados, 0.05]]:
		var m: RefCounted = anda[1] if anda[1] is Pulmao else Coracao.new(anda[1], 72.0, 3)
		var ultimo := 0.0
		var degrau := 0.0
		for i in 600: # o estetoscópio vai e volta sem parar
			var perto := 0.5 + 0.5 * sin(i * 1.7)
			m.pesos = {"base_costas_direito" if m is Pulmao else "mitral": perto} if perto > 0.1 else {}
			var x: PackedFloat32Array = m.amostras(368)
			degrau = maxf(degrau, absf(x[0] - ultimo))
			ultimo = x[-1]
		confere("arrastar o estetoscópio no %s não dá estalo (%.3f)" % [anda[0], degrau], degrau < anda[2])

	var gente := Ficha.ler("res://dados/pacientes.json")
	var casos := []
	for id: String in gente.longos + gente.curtos:
		var c := Ficha.ler(Agenda.caminho(id))
		casos.append([id, c.torax])
		for v: Dictionary in c.retorno.versoes:
			if v.has("torax"):
				casos.append([id + "/" + v.nome, v.torax])
	for g: Dictionary in Ficha.ler("res://dados/coracao.json").treino:
		for t: Dictionary in g.itens:
			if t.has("torax"):
				casos.append([t.nome, t.torax])
	for c: Array in casos:
		var v := Torax.verdade(c[1])
		var d := {"ar": v.ar[0], "ruidos": v.ruidos, "batida": v.batida[0], "voz": v.voz[0]}
		if v.onde:
			d.onde = v.onde[0]
		var r1 := Torax.corrigir(d, c[1])
		var r2 := Torax.corrigir(Torax.normal(), c[1])
		if r1.vale < 0.999 or (r2.vale > 0.9) != v.normal or Torax.em_texto(d).contains("<null>"):
			confere("%s: descrição do pulmão (%s, %s)" % [c[0], r1, r2], false)
	confere("em todas as pessoas, descrever o pulmão que há vale tudo (%d)" % casos.size(), casos.size() > 40)

func _no_torax(f: Ficha) -> void: # o exame do pulmão, de costas e de frente
	var s: Sala = jogo.sala
	jogo._examinar_em("Ausculta pulmonar")
	await quadros(60)
	var p: Painel = jogo.painel
	p._saida = null
	confere("o exame do pulmão começa pelas costas", p.lado == "costas" and s.maca.posicao == "de_costas")
	p.registrar(Torax.normal())
	confere("sem ouvir o pulmão, não dá para dizer que está normal", jogo.painel == p)
	p.pedir("fundo")
	for ponto: String in ["base_costas_direito", "base_costas_esquerdo"]:
		p.por(p.PONTOS.costas[ponto])
		await quadros(130)
	await foto("6h_torax_costas")
	p.pegar("bater")
	p.por(p.PONTOS.costas.base_costas_direito)
	await quadros(3)
	await foto("6h_torax_bater")
	var golpes := []
	var de: Vector2 = p.PONTOS.costas.apice_costas_direito
	for i in 480: # oito segundos com o botão apertado, descendo devagar, menos de meio ponto de cada vez
		if golpes.is_empty() or golpes[-1] != p.pulmao.batida.ultimo:
			golpes.append(p.pulmao.batida.ultimo)
		var ev := InputEventMouseMotion.new()
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT
		ev.position = de.lerp(Vector2(162, 200), i / 479.0) + Vector2(2, 2)
		p._no_corpo(ev)
		await quadros(1)
	confere("arrastar a mão bate no ritmo, um golpe de cada vez (%d)" % golpes.size(), golpes.size() >= 20 and golpes.size() <= 27)
	await quadros(60)
	var parou: int = p.pulmao.batida.ultimo
	await quadros(60)
	confere("a mão parada não bate sozinha", p.pulmao.batida.ultimo == parou)
	confere("a base do pulmão bate clara, a do fígado surda", p.batida_em(p.PONTOS.costas.base_costas_direito) == "claro" and p.batida_em(Vector2(162, 200)) == "macico")
	p.pegar("sentir")
	p.pedir("falar")
	await quadros(20)
	await foto("6h_torax_sentir")
	p.virar_para("frente")
	p.pegar("ouvir")
	p.por(p.PONTOS.frente.alto_frente_direito)
	await quadros(130)
	await foto("6h_torax_frente")
	confere("virar para a frente senta a pessoa na beira", s.maca.posicao == "sentado")
	p._abrir_pagina("descrever")
	p._marcar_ruido("assobio")
	p._escolher("ar", "normal")
	confere("ruído sem lugar não se anota", p._b.anotar.disabled)
	p._escolher("onde", "todo")
	await foto("6h_torax_descrever")
	confere("com o lugar, anota", not p._b.anotar.disabled)
	p._marcar_ruido("assobio")
	p.registrar(p.descricao)
	await quadros(3)
	var d: Dictionary = f.descritos.get("Ausculta pulmonar", {})
	confere("guarda o que ouviu, bateu e sentiu no pulmão", jogo.painel == null and d.ouviu.size() == 3 and "base_costas_direito" in d.bateu and d.sentiu.size() == 2 and not d.has("onde"))

func _a_barriga() -> void: # a batida segue o que está embaixo da mão, o líquido escorre, e descrever o que há vale tudo
	var r := Barriga.REGIOES
	var normal := Barriga.new([], "homem", 3)
	confere("barriga normal: oca no meio, surda no fígado, oca no Traube", normal.batida_em(r.mesogastrio) == "timpanico" and normal.batida_em(Vector2(74, 88)) == "macico" and normal.batida_em(Barriga.TRAUBE) == "timpanico" and normal.batida_em(Vector2(74, 30)) == "claro")
	for g: Array in [[[], 9.0], [[{"ponto": "hipocondrio_direito", "figado_abaixo_cm": 5}], 14.0]]: # quem desce batendo e risca acha o tamanho certo
		var b := Barriga.new(g[0], "homem", 3)
		var surdo := []
		for y in range(10, 200):
			if b.batida_em(Vector2(76, y)) == "macico":
				surdo.append(y)
		var cm: float = (surdo[-1] - surdo[0]) / b.por_cm
		confere("o fígado de %d cm se mede com a batida (%.1f)" % [g[1], cm], absf(cm - g[1]) < 1.6)
	var agua := Barriga.new([{"ponto": "geral", "forma": "ascite", "liquido": 0.6}], "homem", 3)
	confere("líquido solto: surdo dos dois lados, oco no meio", agua.batida_em(r.flanco_direito) == "macico" and agua.batida_em(r.flanco_esquerdo) == "macico" and agua.batida_em(r.mesogastrio) == "timpanico")
	agua.de_lado = 1.0
	confere("de lado, o flanco de cima fica oco e o de baixo continua surdo", agua.batida_em(r.flanco_direito) == "timpanico" and agua.batida_em(r.flanco_esquerdo) == "macico")
	var gas := Barriga.new([{"ponto": "mesogastrio", "percussao": "timpanico_alto"}], "homem", 3)
	gas.de_lado = 1.0
	confere("gás não muda de lugar", gas.batida_em(r.mesogastrio) == "timpanico_alto")
	var roncos := func(ruidos: String) -> int: # em um minuto de escuta
		var b := Barriga.new([{"ponto": "geral", "ruidos": ruidos}], "homem", 3)
		b.ouvindo = true
		var n := 0
		var fim := 0
		while b.agora < 60 * Barriga.T:
			b.amostras(735)
			if b._proximo != fim and not b._eventos.is_empty():
				n += 1
				fim = b._proximo
		return n
	confere("o intestino ronca de vez em quando, demais ou nada (%d, %d, %d)" % [roncos.call("presentes"), roncos.call("aumentados"), roncos.call("ausentes")], roncos.call("presentes") > 5 and roncos.call("aumentados") > roncos.call("presentes") * 2 and roncos.call("ausentes") == 0)
	var pico := 0.0
	for i in 120:
		normal.bater(r.mesogastrio)
		for v in normal.amostras(368):
			pico = maxf(pico, absf(v))
	confere("a batida da barriga se ouve e não soma (%.2f)" % pico, pico > 0.3 and pico < 0.9)

	var gente := Ficha.ler("res://dados/pacientes.json")
	var casos := []
	for id: String in gente.longos + gente.curtos:
		var c := Ficha.ler(Agenda.caminho(id))
		casos.append([id, c.abdome, c.get("gestante", false)])
		if not ResourceLoader.exists("res://arte/maca/%s_rosto.png" % id):
			confere("%s tem o rosto de perto" % id, false)
		for v: Dictionary in c.retorno.versoes:
			if v.has("abdome"):
				casos.append([id + "/" + v.nome, v.abdome, c.get("gestante", false)])
	for g: Dictionary in Ficha.ler("res://dados/coracao.json").treino:
		for t: Dictionary in g.itens:
			if t.has("abdome"):
				casos.append([t.nome, t.abdome, false])
	var alteradas := 0
	for c: Array in casos:
		var v := Abdome.verdade(c[1])
		alteradas += int(not v.normal)
		var d := {"ruidos": v.ruidos, "pontos": v.pede, "forma": v.forma, "figado": v.figado}
		if v.punho != "nada":
			d.punho = v.punho
		if v.vira == "muda":
			d.vira = "muda"
		var r1 := Abdome.corrigir(d, c[1], c[2])
		var r2 := Abdome.corrigir(Abdome.normal(), c[1], c[2])
		if r1.vale < 0.999 or (r2.vale > 0.9) != v.normal or Abdome.em_texto(d).contains("<null>"):
			confere("%s: descrição da barriga (%s, %s)" % [c[0], r1, r2], false)
	confere("em todas as pessoas, descrever a barriga que há vale tudo (%d, %d alteradas)" % [casos.size(), alteradas], casos.size() > 40 and alteradas > 12)
	var murphy := [{"ponto": "hipocondrio_direito", "dor": 3, "interrompe_a_inspiracao": true}]
	confere("dizer que está normal quando não está perde quase tudo", Abdome.corrigir(Abdome.normal(), murphy).vale < 0.4)
	var inventa := Abdome.corrigir({"ruidos": "presentes", "pontos": {"epigastrio": ["dor"], "traube": ["surdo"]}}, [])
	confere("inventar achado na barriga custa, e a devolutiva diz por quê", inventa.vale < 0.6 and inventa.texto.contains("inventado"))
	confere("acertar o achado no lugar errado vale parte", absf(Abdome.corrigir({"ruidos": "presentes", "pontos": {"fossa_iliaca_direita": ["dor_forte", "ar_para"]}}, murphy).vale - 0.5) < 0.1)

func _no_abdome(f: Ficha) -> void: # olhar, ouvir, bater, apertar, medir, virar de lado e o punho nas costas
	var s: Sala = jogo.sala
	var r := Barriga.REGIOES
	var guarda: Array = f.caso.get("abdome", [])
	f.caso.abdome = [{"ponto": "geral", "forma": "plana", "liquido": 0.5}, {"ponto": "fossa_iliaca_direita", "dor": 3, "defesa": true, "sente": "Dói muito."}, {"ponto": "hipocondrio_direito", "dor": 1, "interrompe_a_inspiracao": true, "sente": "Dói."}, {"ponto": "lombar_direito", "dor": 2, "sente": "Dá um pulo."}]
	jogo._examinar_em("Abdome")
	await quadros(60)
	var p: Painel = jogo.painel
	p._saida = null
	confere("para a barriga, deita com os joelhos dobrados", s.maca.posicao == "joelhos")
	p.registrar(Abdome.normal())
	confere("sem ouvir a barriga, não dá para dizer que está normal", jogo.painel == p)
	p.encostar(r.mesogastrio)
	await quadros(330)
	await foto("6i_barriga_ouvir")
	confere("ouve quem fica parado", p.escuta >= 5.0 and p.barriga.ouvindo)
	p.registrar(Abdome.normal())
	confere("só ouvir não basta: falta a mão", jogo.painel == p)
	p.pegar("bater")
	p.encostar(r.flanco_direito)
	await quadros(3)
	await foto("6i_barriga_bater")
	confere("bater marca a parte da barriga", p.bateu.has("flanco_direito") and not p.bateu_virada)
	p.virar()
	await quadros(510)
	confere("de lado, o líquido leva um tempo para assentar", s.maca.posicao == "lado_esquerdo" and p.barriga.de_lado >= 1.0)
	p.encostar(r.flanco_direito)
	await foto("6i_barriga_de_lado")
	confere("e a batida ali muda", p.bateu_virada and p.barriga.batida_em(r.flanco_direito) == "timpanico")
	p.virar()
	p.pegar("apertar")
	p.encostar(r.fossa_iliaca_direita)
	await quadros(40)
	confere("onde a barriga endurece, a mão não entra e o rosto muda", p.forca <= p.DUREZA and p.cara == "dor" and p.comecou_pela_dor)
	await foto("6i_barriga_apertar")
	p.soltar()
	p.arisca = 0.0
	p.fundo = true
	p.encostar(r.hipocondrio_direito)
	for i in 120:
		await quadros()
		if p.barriga.preso:
			break
	confere("com a mão embaixo da costela, a respiração para no meio", p.barriga.preso)
	await quadros(3)
	await foto("6i_barriga_ar_para")
	p.soltar()
	confere("tirou a mão, volta a respirar", not p.barriga.preso)
	p.pegar("riscar")
	p.encostar(Vector2(76, 66))
	p.encostar(Vector2(76, 104))
	confere("dois riscos medem o fígado (%.1f cm)" % p.medida(), p.medida() > 5.0 and p.medida() < 9.0)
	await foto("6i_barriga_riscar")
	p.pegar("punho")
	await quadros(20)
	confere("para o punho, a pessoa se senta de costas", s.maca.posicao == "de_costas")
	p.encostar(Barriga.LOMBARES.lombar_direito)
	await quadros(12)
	confere("o punho no rim que dói dá um pulo", p.socou.has("lombar_direito") and p.cara == "dor")
	await foto("6i_barriga_punho")
	p._abrir_pagina("descrever")
	p._escolher("punho", "lombar_direito")
	confere("só diz que o outro lado não dói quem testou", not p.descricao.has("punho"))
	p._escolher("ruidos", "presentes")
	p._marcar("dor")
	confere("achado sem lugar não se marca", p.descricao.pontos.is_empty())
	p.encostar(r.fossa_iliaca_direita)
	p._marcar("dor_forte")
	p._marcar("duro")
	await foto("6i_barriga_descrever")
	p.registrar(p.descricao)
	await quadros(3)
	var d: Dictionary = f.descritos.get("Abdome", {})
	confere("guarda o que marcou, mediu e a ordem do exame", jogo.painel == null and d.pontos == {"fossa_iliaca_direita": ["dor_forte", "duro"]} and d.has("figado") and d.comecou_pela_dor and not d.mexeu_antes)
	confere("e vira achado no prontuário", f.achados.any(func(a: String) -> bool: return a.begins_with("Abdome: Ruídos presentes. Fossa ilíaca direita")))
	f.caso.abdome = guarda
	f.descritos.erase("Abdome")
	f.achados.assign(f.achados.filter(func(a: String) -> bool: return not a.begins_with("Abdome: ")))

func _pernas() -> void: # descrever o que há vale tudo, em todo mundo; errar de lado, inventar e calar custam
	var casos := []
	var gente := Ficha.ler("res://dados/pacientes.json")
	for id: String in gente.longos + gente.curtos:
		var c := Ficha.ler(Agenda.caminho(id))
		casos.append([id, c.pernas, PainelExame.tipo_de_corpo(c)])
		for v: Dictionary in c.retorno.versoes:
			if v.has("pernas"):
				casos.append([id + "/" + v.nome, v.pernas, PainelExame.tipo_de_corpo(c)])
	for g: Dictionary in Ficha.ler("res://dados/coracao.json").treino:
		for t: Dictionary in g.itens:
			if t.has("pernas"):
				casos.append([t.nome, t.pernas, "mulher"])
	var alteradas := 0
	for c: Array in casos:
		var d := {}
		var sao := true
		for l: String in Pernas.LADOS:
			var v := Pernas.verdade(Pernas.de(c[1], l, c[2]))
			sao = sao and v.normal
			d[l] = {"inchaco": str(v.inchaco) if v.inchaco else "nao", "marca": v.marca, "cor": v.cor, "outros": v.outros, "pulso": v.pulso}
		alteradas += int(not sao)
		var r1 := Pernas.corrigir(d, c[1], c[2])
		var r2 := Pernas.corrigir(Pernas.normal(), c[1], c[2])
		if r1.vale < 0.999 or (r2.vale > 0.9) != sao or Pernas.em_texto(d).contains("<null>"):
			confere("%s: descrição das pernas (%s, %s)" % [c[0], r1, r2], false)
	confere("em todas as pessoas, descrever as pernas que há vale tudo (%d, %d alteradas)" % [casos.size(), alteradas], casos.size() > 60 and alteradas > 15)
	var uma := {"esquerda": {"inchaco": 3, "marca": 2, "medida": 40, "dor": 2}, "direita": {"medida": 36}}
	var trocada := Pernas.corrigir({"esquerda": {"inchaco": "nao"}, "direita": {"inchaco": "3", "marca": "funda", "outros": ["dor"]}}, uma)
	confere("dizer a perna errada custa metade, e a devolutiva explica os lados", trocada.vale <= 0.5 and trocada.texto.contains("outra perna"))
	confere("dizer que está normal quando não está perde quase tudo", Pernas.corrigir(Pernas.normal(), uma).vale < 0.4)
	var fria := {"esquerda": {"pe": 0, "tornozelo": 0, "fria": true}}
	var disse := {"direita": {"inchaco": "nao", "pulso": "cheio"}, "esquerda": {"inchaco": "nao", "pulso": "nao", "outros": ["fria"]}}
	confere("perna fria e sem pulso, dita assim, vale tudo; calar o frio custa", Pernas.corrigir(disse, fria).vale > 0.99 and Pernas.corrigir({"direita": disse.direita, "esquerda": {"inchaco": "nao", "pulso": "nao"}}, fria).vale < 0.99)
	disse = {"direita": {"inchaco": "nao", "pulso": "cheio", "outros": ["quente"]}, "esquerda": disse.esquerda}
	confere("dizer que a outra está mais quente é dizer o mesmo", Pernas.corrigir(disse, fria).vale > 0.99)
	confere("inventar inchaço custa", Pernas.corrigir({"esquerda": {"inchaco": "1"}, "direita": {"inchaco": "1"}}, {}).vale < 0.5)
	confere("fita em alturas diferentes não vale", Pernas.corrigir_fita({"direita": {"cm": 34, "abaixo": 16.0}, "esquerda": {"cm": 40, "abaixo": 10.0}}, uma).vale < 0.7)

func _nas_pernas(f: Ficha) -> void: # apertar e ver a marca, comparar o calor, a fita, o pulso, os dedos do pé e ver por trás
	var s: Sala = jogo.sala
	var guarda: Dictionary = f.caso.pernas
	f.caso.pernas = {"esquerda": {"inchaco": 3, "marca": 2, "medida": 40, "dor": 2, "quente": 2, "cor": "vermelha", "borda": true, "rachadura": true, "pe": 0, "tornozelo": 0.0}, "direita": {"medida": 36}}
	jogo._examinar_em("Pernas")
	await quadros(30)
	var p: Painel = jogo.painel
	p._saida = null
	confere("para as pernas, a pessoa se deita", s.maca.posicao == "deitado")
	p.registrar(Pernas.normal())
	confere("sem apertar, não dá para dizer que está normal", jogo.painel == p)
	p.por(Vector2(180, 150))
	await quadros(20)
	p.soltar()
	confere("apertar rápido demais não diz nada", p.apertou.is_empty() and p.marcas.is_empty())
	p.por(Vector2(180, 80))
	await quadros(100)
	p.soltar()
	p.por(Vector2(56, 150))
	await quadros(100)
	p.soltar()
	confere("o dedo deixa marca só onde há inchaço", p.apertou.size() == 2 and p.marcas.size() == 1 and p.marcas[0].p.x > 118.0)
	await foto("6j_pernas_marca")
	p.pegar("fita")
	p.por(Vector2(62, 105))
	p.por(Vector2(174, 105))
	confere("a fita na altura certa dá o que está escrito no caso (%.1f e %.1f)" % [p.fitas.direita.cm, p.fitas.esquerda.cm], roundi(p.fitas.direita.cm) == 36 and roundi(p.fitas.esquerda.cm) == 40)
	p.arrastar(Vector2(62, 150))
	confere("mais embaixo a perna é mais fina", p.fitas.direita.cm < 33.0)
	p.arrastar(Vector2(62, 105))
	await foto("6j_pernas_fita")
	p.pegar("calor")
	p.por(Vector2(62, 150))
	p.por(Vector2(174, 150))
	await quadros(3)
	await foto("6j_pernas_calor")
	p.pegar("pulso")
	p.por(p.lugar_do_pulso("direita").pe)
	await quadros(100)
	confere("dois dedos no lugar certo sentem o pulso", p.achou.has("direita pe") and p.motor.forca > 0.9 and p.palpou.direita > 1.5)
	await foto("6j_pernas_pulso")
	p.por(p.lugar_do_pulso("esquerda").pe)
	await quadros(100)
	confere("e no pé sem pulso não sentem nada", p.motor.forca == 0.0)
	p.pegar("dedos")
	p.por(Vector2(174, 214))
	await quadros(3)
	confere("abre os dedos do pé que você clicou", p.abriu.has("esquerda") and not p.abriu.has("direita"))
	await foto("6j_pernas_dedos")
	p.pegar("apertar")
	p.virar()
	await quadros(40)
	confere("para ver atrás, a pessoa fica em pé de costas, e os lados trocam na tela", s.maca.posicao == "em_pe_de_costas" and p.lado_em(Vector2(60, 100)) == "esquerda")
	await foto("6j_pernas_tras")
	p._abrir_pagina("descrever")
	p._falar_de("esquerda")
	p._marcar("rachadura")
	p._escolher("inchaco", "3")
	p._escolher("marca", "funda")
	p._escolher("cor", "vermelha")
	p._escolher("pulso", "nao")
	for o: String in ["dor", "quente", "borda"]:
		p._marcar(o)
	confere("só se anota depois de falar das duas pernas", p._b.anotar.disabled)
	p._falar_de("direita")
	p._escolher("inchaco", "nao")
	p._marcar("rachadura")
	confere("não se descreve o pé que ninguém abriu", "rachadura" not in p.descricao.direita.get("outros", []))
	p._escolher("pulso", "cheio")
	await foto("6j_pernas_descrever")
	p.registrar(p.descricao)
	await quadros(3)
	confere("a descrição das pernas vira achado, com a fita e os pulsos", jogo.painel == null and f.achados.any(func(a: String) -> bool: return a.begins_with("Pernas: Direita: sem inchaço. Esquerda: inchaço até o joelho") and a.contains("40 cm à esquerda, 36 cm à direita")))
	confere("e acertar tudo vale tudo", f.comparar_descrito("Pernas").vale > 0.99)
	f.caso.pernas = guarda
	f.descritos.erase("Pernas")
	f.achados.assign(f.achados.filter(func(a: String) -> bool: return not a.begins_with("Pernas: ")))

func _pescocos() -> void: # o mesmo com o pescoço, exame por exame
	var casos := []
	var gente := Ficha.ler("res://dados/pacientes.json")
	for id: String in gente.longos + gente.curtos:
		var c := Ficha.ler(Agenda.caminho(id))
		casos.append([id, c.pescoco, c.get("coracao", {}), c.exame.keys()])
		for v: Dictionary in c.retorno.versoes:
			casos.append([id + "/" + v.nome, v.get("pescoco", c.pescoco), v.get("coracao", c.get("coracao", {})), c.exame.keys()])
	for g: Dictionary in Ficha.ler("res://dados/coracao.json").treino:
		for t: Dictionary in g.itens:
			if t.has("pescoco"):
				casos.append([t.nome, t.pescoco, t.coracao, [Pescoco.PESCOCO]])
	var alteradas := 0
	for c: Array in casos:
		var v := Pescoco.verdade(c[1], c[2])
		var d := {"altura": v.altura, "refluxo": v.refluxo, "medida": {"cm": Pescoco.de(c[1]).veias, "graus": 45}, "pulso": v.pulso, "traqueia": v.traqueia, "axilas": v.axilas}
		if v.onde:
			d.onde = v.onde
			d.dor = v.doi > 1
		else:
			d.carocos = "nao"
		alteradas += int(not v.alteradas.is_empty())
		var no_pior := 1.0 # dizer que está normal, exame por exame
		for e: String in Pescoco.por_exame(d, c[3]):
			var certa := Pescoco.corrigir(e, Pescoco.por_exame(d, c[3])[e], c[1], c[2])
			no_pior = minf(no_pior, Pescoco.corrigir(e, Pescoco.por_exame(Pescoco.normal(), c[3])[e], c[1], c[2]).vale)
			if certa.vale < 0.999 or Pescoco.em_texto(e, Pescoco.por_exame(d, c[3])[e]).contains("<null>"):
				confere("%s: descrição do pescoço, %s (%s)" % [c[0], e, certa], false)
		if (no_pior < 0.85) != not v.alteradas.is_empty():
			confere("%s: dizer que o pescoço está normal (%.2f)" % [c[0], no_pior], false)
	confere("em todas as pessoas, descrever o pescoço que há vale tudo (%d, %d alterados)" % [casos.size(), alteradas], casos.size() > 100 and alteradas > 10)
	for cm: float in [5.0, 9.0]: # a altura na vertical não depende da cabeceira
		for g: int in [45, 60]:
			var pontos := Pescoco.caminho(Pescoco.EXTERNA, g)
			var n := Pescoco.cheia_ate(pontos, cm, g)
			if n < pontos.size() and absf(Pescoco.altura(pontos[n], g) - cm) > 0.3:
				confere("a %d graus, a coluna de %d cm para no lugar" % [g, cm], false)
	confere("a veia normal enche deitada e some a 45 graus", Pescoco.cheia_ate(Pescoco.caminho(Pescoco.EXTERNA, 0), 0.5, 0) > 50 and Pescoco.cheia_ate(Pescoco.caminho(Pescoco.EXTERNA, 45), 0.5, 45) < 6)
	confere("a veia muito cheia passa do alto do pescoço a 45 e aparece inteira a 60", Pescoco.cheia_ate(Pescoco.caminho(Pescoco.EXTERNA, 45), 9.0, 45) > 60 and Pescoco.cheia_ate(Pescoco.caminho(Pescoco.EXTERNA, 60), 9.0, 60) < 60)
	var so := Pescoco.por_exame({"altura": "nao", "pulso": "normal", "carocos": "nao"}, ["Veias do pescoço", "Pulso do pescoço"])
	confere("cada parte vai para o exame da lista que a cobre", so.keys() == ["Veias do pescoço", "Pulso do pescoço"] and so["Veias do pescoço"].has("carocos") and not so["Veias do pescoço"].has("pulso"))
	confere("inventar caroço custa", Pescoco.corrigir(Pescoco.PESCOCO, {"onde": ["tras_direita", "tras_esquerda"]}, {}, {}).vale < 0.5)
	confere("medir muito longe do fim da coluna custa", Pescoco.corrigir(Pescoco.VEIAS, {"altura": "alta", "medida": {"cm": 4.0, "graus": 45}}, {"veias": 9}, {}).vale < 0.9)

func _gargantas() -> void: # o mesmo com a garganta
	var casos := []
	var gente := Ficha.ler("res://dados/pacientes.json")
	for id: String in gente.longos + gente.curtos:
		var c := Ficha.ler(Agenda.caminho(id))
		var deles := Garganta.TODOS.filter(func(e: String) -> bool: return e in c.exame)
		if deles.size() != 1 or c.exame[deles[0]] == "" or not c.exame_secoes.has(deles[0]):
			confere("%s tem um exame da garganta na lista" % id, false)
			continue
		casos.append([id, c.boca, deles[0]])
		for v: Dictionary in c.retorno.versoes:
			casos.append([id + "/" + v.nome, v.get("boca", c.boca), deles[0]])
	for g: Dictionary in Ficha.ler("res://dados/coracao.json").treino:
		for t: Dictionary in g.itens:
			if t.has("boca"):
				casos.append([t.nome, t.boca, Garganta.NARIZ])
	var alteradas := 0
	for c: Array in casos:
		var v := Garganta.verdade(c[1])
		var tem := Garganta.alteradas(c[1])
		alteradas += int(not tem.is_empty())
		var certa := Garganta.corrigir(c[2], v, c[1])
		if certa.vale < 0.999 or Garganta.em_texto(v).contains("null"):
			confere("%s: descrição da garganta (%s)" % [c[0], certa], false)
		var no_pior: float = Garganta.corrigir(c[2], Garganta.normal(), c[1]).vale
		var so_a_boca_seca: bool = tem == ["geral"] and v.geral == ["seca"] and c[2] != Garganta.BOCA
		if (no_pior < 0.85) != (not tem.is_empty() and not so_a_boca_seca):
			confere("%s: dizer que a garganta está normal (%.2f)" % [c[0], no_pior], false)
	confere("em todas as pessoas, descrever a garganta que há vale tudo (%d, %d alteradas)" % [casos.size(), alteradas], casos.size() > 150 and alteradas > 15)
	var com_placa := {"cor": 2, "amigdalas": [3, 3], "placas": [1, 1]}
	confere("inventar placa custa mais do que errar a cor", Garganta.corrigir(Garganta.GARGANTA, Garganta.normal().merged({"placas": "as_duas"}, true), {}).vale < Garganta.corrigir(Garganta.GARGANTA, Garganta.normal().merged({"cor": "vermelha"}, true), {}).vale)
	confere("trocar o lado custa menos do que não ver", Garganta.corrigir(Garganta.GARGANTA, Garganta.verdade(com_placa).merged({"placas": "direita"}, true), com_placa).vale > Garganta.corrigir(Garganta.GARGANTA, Garganta.verdade(com_placa).merged({"placas": "nao"}, true), com_placa).vale)
	confere("o que ficou sem descrever é cobrado", Garganta.corrigir(Garganta.GARGANTA, {"cor": "vermelha"}, com_placa).texto.contains("Faltou descrever"))
	confere("o nariz só é cobrado de quem tem o nariz na lista", Garganta.corrigir(Garganta.GARGANTA, {"cor": "rosada"}, {"nariz": "palido"}).vale > 0.99 and Garganta.corrigir(Garganta.NARIZ, {"cor": "rosada"}, {"nariz": "palido"}).vale < 0.8)

func _na_garganta(f: Ficha) -> void: # a luz, o abaixador, a ânsia, o "aaah", as bochechas e o nariz
	var s: Sala = jogo.sala
	var guarda: Dictionary = f.caso.boca
	var exames: Dictionary = f.caso.exame
	f.caso.exame = exames.duplicate()
	for e: String in Garganta.TODOS:
		f.caso.exame.erase(e)
	f.caso.exame["Garganta e nariz"] = ""
	f.caso.boca = {"cor": 2, "amigdalas": [2, 3], "placas": [0, 1], "ulceras": 2, "pontos": true, "nariz": "vermelho", "lingua": 3}
	jogo._examinar_em("Garganta e nariz")
	await quadros(60)
	var p: Painel = jogo.painel
	p._saida = null
	confere("para a garganta, a pessoa fica sentada e abre a boca", s.maca.posicao == "sentado" and p.aberta == 0.0)
	p.dizer_que_esta_normal()
	confere("sem olhar, não dá para dizer que a garganta está normal", jogo.painel == p)
	p.por(p.FUNDO)
	await quadros(60)
	confere("só com a luz, a língua esconde o fundo", not p.viu.has("fundo") and p.viu.boca > 0.4)
	p.dizer_aaah()
	await quadros(30)
	await foto("6l_garganta_aaah")
	await quadros(160)
	confere("o \"aaah\" não basta quando a língua é alta", p.viu.get("fundo", 0.0) < 0.6)
	p.pegar("abaixador")
	p.por(Vector2(118, 215))
	confere("na ponta, a língua não desce", not p._apertando)
	p.por(Vector2(118, 166))
	await quadros(70)
	confere("com o abaixador no meio da língua, o fundo aparece", p._apertando and p.viu.fundo > 0.6)
	await foto("6l_garganta_abaixador")
	p.arrastar(Vector2(118, 110))
	await quadros(20)
	confere("atrás demais, dá ânsia e a boca se fecha", p.ansias == 1 and not p._apertando and p.aberta > 3.0 and p.cara == "incomodo")
	p.por(Vector2(118, 166))
	confere("e é preciso esperar", not p._apertando)
	await quadros(110)
	confere("depois ela abre de novo", p.aberta == 0.0)
	p.pegar("bochecha")
	p.por(Vector2(60, 150))
	await quadros(4)
	await foto("6l_garganta_bochecha")
	p.por(Vector2(60, 150))
	p._abrir_pagina("descrever")
	p._escolher("palato", "pontos")
	p._escolher("bochechas", "feridas")
	p._escolher("nariz", "normal")
	confere("não se descreve o que não se viu", not p.descricao.has("palato") and not p.descricao.has("bochechas") and not p.descricao.has("nariz"))
	p._abrir_pagina("examinar")
	p.pegar("bochecha")
	p.por(Vector2(170, 150))
	p.pegar("luz")
	p.por(Vector2(118, 76))
	await quadros(40)
	p.virar()
	for l: String in ["direita", "esquerda"]:
		p.por(p.NARINA[l])
		await quadros(30)
	await foto("6l_nariz")
	p.virar()
	p._abrir_pagina("descrever")
	for par: Array in [["cor", "vermelha"], ["palato", "pontos"], ["amigdalas", "inchadas"], ["placas", "esquerda"], ["abaulado", "nao"], ["uvula", "meio"], ["bochechas", "feridas"], ["nariz", "vermelho"]]:
		p._escolher(par[0], par[1])
	await foto("6l_garganta_descrever")
	p.registrar(p.descricao)
	await quadros(3)
	confere("a descrição da garganta vira achado", jogo.painel == null and f.achados.has("Garganta e nariz: Vermelha, com placas à esquerda. Pontos vermelhos no céu da boca. Amígdalas inchadas. Úvula no meio. Úlceras rasas por dentro da bochecha. Mucosa do nariz vermelha, com secreção amarela."))
	confere("e acertar tudo vale tudo na garganta", f.comparar_descrito("Garganta e nariz").vale > 0.99)
	f.caso.boca = {"cor": 2, "abre": 3, "abaulado": "direita", "uvula": 14}
	jogo._examinar_em("Garganta e nariz")
	await quadros(60)
	p = jogo.painel
	p._saida = null
	p.pegar("abaixador")
	p.por(Vector2(118, 150))
	confere("em quem mal abre a boca, o abaixador não passa", not p._apertando and p.ansias == 0)
	p.fechar()
	f.caso.boca = guarda
	f.caso.exame = exames
	f.descritos.erase("Garganta e nariz")
	f.achados.assign(f.achados.filter(func(a: String) -> bool: return not a.begins_with("Garganta e nariz: ")))
	await quadros(3)

func _marchas() -> void: # o mesmo com a marcha, e o texto de Python tem de ser o de quem descreve certo
	var casos := []
	var gente := Ficha.ler("res://dados/pacientes.json")
	for id: String in gente.longos + gente.curtos:
		var c := Ficha.ler(Agenda.caminho(id))
		casos.append([id, c.andar, "" if c.has("na_cadeira") else c.exame.get("Marcha", "")])
		for v: Dictionary in c.retorno.versoes:
			casos.append([id + "/" + v.nome, c.andar.merged(v.get("andar", {}), true), "" if c.has("na_cadeira") or v.has("na_cadeira") else v.get("exame", {}).get("Marcha", c.exame.get("Marcha", ""))])
	for t: Dictionary in Ficha.ler("res://dados/marcha.json").treino:
		casos.append([t.nome, t.andar, ""])
		var folhas := Corpo.caminhada("marcha_" + t.id, t.andar)
		if folhas.get("jeito", {}) != Corpo.desenho_de(t.andar) or (t.andar.has("para") and not folhas.has("pausa")):
			confere("%s: tem a folha do seu jeito" % t.nome, false)
	var alteradas := 0
	for c: Array in casos:
		var v := Marcha.verdade(c[1])
		var tem := Marcha.alteradas(c[1])
		alteradas += int(not tem.is_empty())
		var certa := Marcha.corrigir(v, c[1])
		if certa.vale < 0.999 or Marcha.em_texto(v).contains("null"):
			confere("%s: descrição da marcha (%s)" % [c[0], certa], false)
		if c[2] and c[2] != Marcha.em_texto(v):
			confere("%s: o texto do caso é o da descrição certa (%s | %s)" % [c[0], c[2], Marcha.em_texto(v)], false)
		var no_pior: float = Marcha.corrigir(Marcha.normal(), c[1]).vale
		if (no_pior < 0.85) != not tem.is_empty():
			confere("%s: dizer que a marcha está normal (%.2f, %s)" % [c[0], no_pior, tem], false)
	confere("em todas as pessoas, descrever a marcha que há vale tudo (%d, %d alteradas)" % [casos.size(), alteradas], casos.size() > 200 and alteradas > 25)
	for t: Dictionary in Ficha.ler("res://dados/marcha.json").treino + [Ficha.ler(Agenda.caminho("benedito"))]:
		var treme: bool = t.andar.get("treme_mao", []) != []
		var folha := Corpo.caminhada("marcha_" + t.id if not t.has("falas") else t.id, t.andar)
		if (Corpo.tremor(folha, t.andar, 0.05) > 0) != treme or Corpo.tremor(folha, t.andar, 0.15) != 0:
			confere("%s: a mão que treme em pé treme também no colo" % t.id, false)
	confere("trocar o braço que não balança custa", Marcha.corrigir({"braco_esquerda": "parado", "braco_direita": "balanca"}, {"bracos": [0, 1]}).vale < 0.5)
	confere("quem tem a perna esquerda doente foge da esquerda", Marcha.verdade({"manca": 1, "doente": "esquerda"}).apoio == "esquerda" and Marcha.verdade({"manca": 1}).apoio == "direita")

func _reflexos() -> void: # descrever o que há vale tudo, em todo mundo, e o texto de Python é o de quem descreve certo
	var casos := []
	var gente := Ficha.ler("res://dados/pacientes.json")
	for id: String in gente.longos + gente.curtos:
		var c := Ficha.ler(Agenda.caminho(id))
		casos.append([id, c.reflexos, c.exame.get("Reflexos", "")])
		for v: Dictionary in c.retorno.versoes:
			casos.append([id + "/" + v.nome, v.get("reflexos", c.reflexos), v.get("exame", {}).get("Reflexos", c.exame.Reflexos)])
	var treino: Array = Ficha.ler("res://dados/coracao.json").treino.filter(func(g: Dictionary) -> bool: return g.grupo == "Reflexos")[0].itens
	for t: Dictionary in treino:
		casos.append([t.nome, t.reflexos, ""])
	var alteradas := 0
	for c: Array in casos:
		var certa := Reflexos.corrigir(Reflexos.essencial(c[1]), c[1])
		var tudo := Reflexos.corrigir(Reflexos.verdade(c[1]), c[1])
		var texto := Reflexos.em_texto(Reflexos.essencial(c[1]))
		var tem := Reflexos.alterada(Reflexos.verdade(c[1]))
		alteradas += int(tem)
		if certa.vale < 0.999 or tudo.vale < 0.999 or (c[2] and c[2] != texto) or texto.contains("null"):
			confere("%s: descrição dos reflexos (%s | %s | %s)" % [c[0], certa, c[2], texto], false)
		if (Reflexos.corrigir(Reflexos.normal(), c[1]).vale < 0.5) != tem:
			confere("%s: dizer que os reflexos estão normais" % c[0], false)
	confere("em todas as pessoas, descrever os reflexos que há vale tudo (%d, %d alterados)" % [casos.size(), alteradas], casos.size() > 200 and alteradas > 10)
	var um_lado: Dictionary = treino[3].reflexos
	var trocado := Reflexos.verdade({"esquerda": um_lado.direita})
	confere("trocar o lado do reflexo custa quase tudo", Reflexos.corrigir(trocado, um_lado).vale < 0.2)
	confere("inventar o dedão que sobe custa", Reflexos.corrigir(Reflexos.verdade({"direita": {"sola": "sobe"}}), {}).vale < 0.8)

func _maos() -> void: # como nos reflexos: descrever o que há vale tudo, e o texto de Python é o mesmo
	var casos := []
	var gente := Ficha.ler("res://dados/pacientes.json")
	for id: String in gente.longos + gente.curtos:
		var c := Ficha.ler(Agenda.caminho(id))
		casos.append([id, c.maos, c.exame.get("Mãos", "")])
		for v: Dictionary in c.retorno.versoes:
			casos.append([id + "/" + v.nome, v.get("maos", c.maos), v.get("exame", {}).get("Mãos", c.exame["Mãos"])])
	var treino: Array = Ficha.ler("res://dados/coracao.json").treino.filter(func(g: Dictionary) -> bool: return g.grupo == "Mãos")[0].itens
	for t: Dictionary in treino:
		casos.append([t.nome, t.maos, ""])
	var alteradas := 0
	for c: Array in casos:
		var certa := Maos.corrigir(Maos.essencial(c[1]), c[1])
		var tudo := Maos.corrigir(Maos.verdade(c[1]), c[1])
		var texto := Maos.em_texto(Maos.essencial(c[1]))
		var tem := Maos.alterada(Maos.verdade(c[1]))
		alteradas += int(tem)
		if certa.vale < 0.999 or tudo.vale < 0.999 or (c[2] and c[2] != texto) or texto.contains("null"):
			confere("%s: descrição das mãos (%s | %s | %s)" % [c[0], certa, c[2], texto], false)
		if (Maos.corrigir(Maos.normal(), c[1]).vale < 0.95) != tem:
			confere("%s: dizer que as mãos estão firmes" % c[0], false)
	confere("em todas as pessoas, descrever as mãos vale tudo (%d, %d alteradas)" % [casos.size(), alteradas], casos.size() > 200 and alteradas > 15)
	var um_lado := {"direita": {"colo": 2}, "esquerda": {}}
	confere("trocar o lado do tremor custa metade", Maos.corrigir(Maos.verdade({"esquerda": {"colo": 2}}), um_lado).vale < 0.55)
	confere("inventar tremor custa", Maos.corrigir(Maos.verdade({"direita": {"estendidas": 2}, "esquerda": {"estendidas": 2}}), {}).vale < 0.55)

func _escada() -> void: # os degraus, o ritmo, o texto e quantas gotas a pessoa toma quando volta
	var e := Escada.reta(10)
	confere("a escada começa reta", Escada.ritmo(e) == "reta" and Escada.em_texto(e) == "de 10 para 10 gotas")
	Escada.puxar(e, 0, 5)
	confere("puxar um degrau baixa os seguintes", e.degraus.all(func(g: float) -> bool: return int(g) == 5) and Escada.ritmo(e) == "devagar")
	Escada.puxar(e, 3, 0)
	confere("e não mexe nos de trás", int(e.degraus[2]) == 5 and int(e.degraus[3]) == 0 and Escada.em_texto(e) == "de 10 para 5, 5, 5 e 0 gotas, 2 semanas em cada")
	Escada.puxar(e, 0, 4)
	confere("tirar mais de cinco de uma vez é rápido", Escada.ritmo(e) == "rapido")
	var pouco := Escada.reta(4)
	Escada.puxar(pouco, 0, 0)
	confere("zerar na primeira quinzena é cortar", Escada.ritmo(pouco) == "rapido")
	confere("as gotas por extenso", Ficha.gotas_em_texto(0) == "nenhuma gota" and Ficha.gotas_em_texto(1) == "uma gota" and Ficha.gotas_em_texto(8) == "oito gotas")

func _trajes() -> void: # quem volta com outra cara tem todos os desenhos dela
	var n := 0
	var gente := Ficha.ler("res://dados/pacientes.json")
	for id: String in gente.longos + gente.curtos:
		var c := Ficha.ler(Agenda.caminho(id))
		for v: Dictionary in c.retorno.versoes:
			if v.has("traje"):
				n += 1
				var folha := Corpo.caminhada(v.traje, c.andar.merged(v.get("andar", {}), true))
				if folha.is_empty() or ["corpos/%s", "maca/%s", "maca/%s_deita", "maca/%s_rosto", "%s"].any(func(x: String) -> bool: return not ResourceLoader.exists("res://arte/" + x % v.traje + ".png")):
					confere("%s/%s: faltam desenhos de %s" % [id, v.nome, v.traje], false)
	confere("quem sarou volta com outra cara (%d retornos)" % n, n > 40)

func _nas_maos(f: Ficha) -> void: # estendidas, com a folha, no colo contando e tocando o dedo; só se descreve o que se olhou
	var guarda: Dictionary = f.caso.maos
	f.caso.maos = {"direita": {"estendidas": 2, "colo": 1, "alvo": "piora"}, "esquerda": {}, "umidas": true}
	jogo._examinar_em("Mãos")
	await quadros(3)
	var p: Painel = jogo.painel
	confere("o exame das mãos abre", p != null and p.jeito == "estendidas")
	p.dizer_que_estao_firmes()
	p._escolher("direita estendidas", "fino")
	confere("não se descreve sem olhar", jogo.painel == p and p.descricao.direita.is_empty())
	await quadros(100)
	p._escolher("direita estendidas", "fino")
	p._escolher("esquerda estendidas", "nao")
	confere("dizer que não treme pede a folha", p.descricao.direita.get("estendidas") == "fino" and not p.descricao.esquerda.has("estendidas"))
	p.por_a_folha()
	await quadros(100)
	p._escolher("esquerda estendidas", "nao")
	p.por(Vector2(60, 110))
	p._marcar_umidas()
	confere("pegar na mão conta se está molhada", p.pegou and p.descricao.umidas)
	p.pedir("colo")
	var parada := 0.0
	for i in 100:
		await process_frame
		parada = maxf(parada, absf(p.tremor("direita")))
	p._escolher("esquerda colo", "nao")
	confere("sem contar, o tremor de repouso se esconde", parada < 0.1 and not p.descricao.esquerda.has("colo"))
	p.pedir_que_conte()
	var contando := 0.0
	for i in 100:
		await process_frame
		contando = maxf(contando, absf(p.tremor("direita")))
	p._escolher("direita colo", "treme")
	p._escolher("esquerda colo", "nao")
	confere("contando, ele aparece", contando > 2.0 and p.descricao.esquerda.get("colo") == "nao")
	p.pedir("alvo")
	var longe := 0.0
	var perto := 0.0
	for l: String in Maos.LADOS:
		p.virar(l)
		for onde: Vector2 in [Vector2(70, 140), Vector2(160, 170)]:
			p.por(onde)
			for i in 180:
				await process_frame
				if l == "direita" and p.indo and p.fase < 0.35:
					longe = maxf(longe, absf(p.tremor(l)))
				elif l == "direita" and p.indo and p.fase > 0.8 and p.fase < 1.0:
					perto = maxf(perto, absf(p.tremor(l)))
	confere("a mão vai até o seu dedo e treme mais na chegada (%.1f, %.1f)" % [longe, perto], p.tocou.get("direita", 0) >= 2 and p.tocou.get("esquerda", 0) >= 2 and perto > longe * 2.0)
	p._escolher("direita alvo", "piora")
	p._escolher("esquerda alvo", "nao")
	p.registrar(p.descricao)
	await quadros(3)
	confere("a descrição das mãos vira achado", jogo.painel == null and f.achados.has("Mãos: Estendidas, tremor fino à direita. Paradas no colo, tremem à direita. Ao tocar o meu dedo, treme mais perto dele à direita. Palmas molhadas."))
	confere("e acertar tudo vale tudo nas mãos", f.comparar_descrito("Mãos").vale > 0.99)
	f.caso.maos = guarda
	f.descritos.erase("Mãos")
	f.achados.assign(f.achados.filter(func(a: String) -> bool: return not a.begins_with("Mãos: ")))
	await quadros(3)

func _nos_reflexos(f: Ficha) -> void: # erguer e soltar, bater no lugar errado, fraco demais, com o reforço; empurrar o pé e riscar a sola
	var guarda: Dictionary = f.caso.reflexos
	f.caso.reflexos = {"direita": {"joelho": 4, "tornozelo": 4, "bate": 2, "sola": "sobe"}, "esquerda": {"joelho": 1, "tornozelo": 0}}
	jogo._examinar_em("Reflexos")
	await quadros(3)
	var p: Painel = jogo.painel
	var bate := func(onde: Vector2, quanto: int) -> float: # segura, solta e devolve até onde a perna foi
		p.por(onde)
		await quadros(quanto)
		p.soltar()
		var longe := 0.0
		for i in 40:
			await process_frame
			longe = maxf(longe, p.angulo)
		return longe
	confere("para os reflexos, a pessoa se senta na maca", jogo.sala.maca == null or jogo.sala.maca.posicao == "sentado")
	p.dizer_que_estao_normais()
	confere("sem bater nos quatro tendões, não se diz que está normal", jogo.painel == p)
	confere("no osso, nada acontece", await bate.call(Vector2(118, 72), 40) < 1.0 and p.bateu.is_empty())
	confere("reflexo exaltado responde até a um toque leve", await bate.call(Reflexos.TENDAO.joelho, 10) > 15.0 and p.bateu.is_empty())
	p.por(Reflexos.TENDAO.joelho)
	await quadros(40)
	await foto("6n_reflexo_martelo")
	p.soltar()
	for i in 30: # a foto sai no alto do chute, que dura menos de um décimo de segundo
		await process_frame
		if p.angulo > 25.0:
			break
	confere("o joelho exaltado sobe muito", p.angulo > 25.0 and p.bateu.has("direita joelho"))
	await foto("6n_reflexo_joelho")
	await quadros(40)
	confere("o tornozelo também responde", await bate.call(Reflexos.TENDAO.tornozelo, 40) > 10.0 and p.bateu.has("direita tornozelo"))
	p.virar("esquerda")
	var no_espelho: Vector2 = p.na_tela(Reflexos.TENDAO.joelho)
	confere("o reflexo fraco não sobe sozinho", await bate.call(no_espelho, 40) < 1.0)
	p.pedir_que_puxe()
	confere("e aparece quando a pessoa puxa as mãos", await bate.call(no_espelho, 40) > 5.0)
	p.puxando = 0.0
	await bate.call(p.na_tela(Reflexos.TENDAO.tornozelo), 40)
	p._abrir_pagina("descrever")
	p._escolher("esquerda tornozelo", "nao")
	confere("sem o reforço, não se diz que não responde", not p.descricao.esquerda.has("tornozelo"))
	p._abrir_pagina("examinar")
	p.pedir_que_puxe()
	await bate.call(p.na_tela(Reflexos.TENDAO.tornozelo), 40)
	await foto("6n_reflexo_puxando")
	p.pegar("empurrar")
	p.por(p.na_tela(Vector2(140, 198)))
	await quadros(60)
	confere("empurrado, o pé esquerdo fica parado", is_equal_approx(p.angulo, -15.0))
	p.soltar()
	p.virar("direita")
	p.por(Vector2(140, 198))
	var vai := {}
	for i in 120:
		await process_frame
		vai[p.coluna_da_perna()] = true
	confere("e o direito não para de bater", vai.size() >= 3 and absf(p._seguro - 2.0) < 0.1)
	p.soltar()
	p.pegar("riscar")
	for l: String in Reflexos.LADOS:
		p.virar(l)
		p.por(p.na_tela(Reflexos.RISCO[0]))
		p._sozinho = true
		await quadros(80)
		if l == "direita":
			await foto("6n_reflexo_sola")
		confere("riscar a sola, %s: o dedão %s" % [l, "sobe" if l == "direita" else "desce"], p.riscou.has(l) and (p._dedo > 0.9 if l == "direita" else p._dedo < -0.9))
		p.soltar()
	p._abrir_pagina("descrever")
	for par: Array in [["direita joelho", "exaltado"], ["direita tornozelo", "exaltado"], ["esquerda joelho", "fraco"], ["esquerda tornozelo", "nao"], ["direita bate", "sim"], ["esquerda bate", "nao"], ["direita sola", "sobe"], ["esquerda sola", "desce"]]:
		p._escolher(par[0], par[1])
	await foto("6n_reflexo_descrever")
	p.registrar(p.descricao)
	await quadros(3)
	confere("a descrição dos reflexos vira achado", jogo.painel == null and f.achados.has("Reflexos: Joelho direito exaltado, esquerdo fraco. Tornozelo direito exaltado, esquerdo sem resposta. Empurrados, o pé direito não para de bater e o esquerdo fica parado. Ao riscar a sola, o dedão direito sobe e o esquerdo desce."))
	confere("e acertar tudo vale tudo nos reflexos", f.comparar_descrito("Reflexos").vale > 0.99)
	f.caso.reflexos = guarda
	f.descritos.erase("Reflexos")
	f.achados.assign(f.achados.filter(func(a: String) -> bool: return not a.begins_with("Reflexos: ")))
	await quadros(3)

func _na_marcha() -> void: # as nove do treino vão, viram e voltam; as que param, param; e a descrição só aceita o que se viu
	var g: Array = Ficha.ler("res://dados/marcha.json").treino
	for t: Dictionary in g:
		if jogo.painel:
			jogo._fechar_painel()
		jogo.treinar_ausculta(t.nome)
		await quadros(3)
		var p: Painel = jogo.painel
		var gente: Pessoa = p.corredor.pessoa
		p._escolher("passo", "normal")
		var antes: bool = p.descricao.is_empty()
		p.pedir_que_ande()
		var fez := {}
		var q := 0
		while not p.viu.has("volta") and q < 60 * 60:
			fez[gente.fazendo] = fez.get(gente.fazendo, 0) + 1
			q += 1
			await process_frame
		var a: Dictionary = t.andar
		var fotos := {"parkinson_dois": "6m_marcha_curta", "ceifante": "6m_marcha_arco"}
		if not (antes and p.viu.has("ida") and p.viu.has("volta") and fez.has(Pessoa.HESITA) == (a.has("hesita") or a.has("trava")) and fez.has(Pessoa.VIRA) == a.has("vira") and not fez.has(Pessoa.DESCANSA)):
			confere("%s: vai, vira e volta (%s, %s)" % [t.nome, fez, p.viu], false)
		p.pedir_duas_quadras()
		q = 0
		while not p.viu.has("quadras") and q < 60 * 60:
			q += 1
			if q == 200 and t.id in fotos:
				await foto(fotos[t.id])
			await process_frame
		if (gente.paradas > 0) != a.has("folego"):
			confere("%s: nas duas quadras, para só quem para (%d)" % [t.nome, gente.paradas], false)
	confere("as nove marchas do treino vão, viram, voltam e param quando devem", g.size() == 9)
	jogo.painel.fechar()
	await quadros(2)

func _na_marcha_do_paciente(f: Ficha) -> void:
	var guarda: Dictionary = f.caso.andar
	f.caso.andar = {"vel": 0.7, "manca": 1, "doente": "esquerda"}
	f.caso.exame["Marcha"] = ""
	jogo._examinar_em("Marcha")
	await quadros(3)
	var p: Painel = jogo.painel
	confere("a marcha se examina sem ir à maca", p.corredor.pessoa.id == f.caso.id)
	p.dizer_que_esta_normal()
	confere("sem ver a pessoa andar, não dá para dizer que a marcha é normal", jogo.painel == p)
	p.pedir_que_ande()
	for i in 60 * 40:
		if not p.viu.has("volta"):
			await process_frame
	p._abrir_pagina("descrever")
	p._escolher("pausa", "nao")
	confere("sem as duas quadras, não se diz se a pessoa para", not p.descricao.has("pausa"))
	for par: Array in [["passo", "lento"], ["apoio", "esquerda"], ["braco_direita", "balanca"], ["braco_esquerda", "balanca"], ["virada", "facil"]]:
		p._escolher(par[0], par[1])
	await foto("6m_marcha_descrever")
	p.registrar(p.descricao)
	await quadros(3)
	confere("a descrição da marcha vira achado", jogo.painel == null and f.achados.has("Marcha: Passo lento. Apoia pouco a perna esquerda. Os braços balançam dos dois lados. Vira sem dificuldade."))
	confere("e acertar tudo vale tudo na marcha", f.comparar_descrito("Marcha").vale > 0.99)
	f.caso.andar = guarda
	f.descritos.erase("Marcha")
	f.achados.assign(f.achados.filter(func(a: String) -> bool: return not a.begins_with("Marcha: ")))
	await quadros(3)

func _no_pescoco(f: Ficha) -> void: # a luz, a cabeceira, a régua, a barriga, o pulso, a traqueia e os caroços
	var s: Sala = jogo.sala
	var guarda: Dictionary = f.caso.pescoco
	var exames: Dictionary = f.caso.exame
	f.caso.exame = exames.duplicate()
	f.caso.exame.erase("Pescoço")
	f.caso.exame.merge({"Veias do pescoço": "", "Pescoço e axilas": ""})
	f.caso.pescoco = {"veias": 9, "refluxo": true, "traqueia": 9, "nodulos": [{"onde": "tras_esquerda", "cm": 2, "dor": 2}], "axilas": true}
	jogo._examinar_em("Veias do pescoço")
	await quadros(40)
	var p: Painel = jogo.painel
	p._saida = null
	confere("para as veias, a cabeceira fica a 45 graus", s.maca.posicao == "cabeceira_45" and absf(s.cabeceira.rotation.x - deg_to_rad(45.0)) < 0.3)
	p.dizer_que_esta_normal()
	confere("sem examinar, não dá para dizer que está normal", jogo.painel == p)
	p.por(Pescoco.na_tela(Vector2(62, -20), 45))
	await quadros(80)
	confere("a luz de lado conta como olhar as veias", p.viu > 1.0)
	await foto("6k_pescoco_luz")
	p.soltar()
	p.inclinar(60)
	p.pegar("regua")
	var pontos: PackedVector2Array = p._pontos[60][0]
	p.por(pontos[Pescoco.cheia_ate(pontos, 9.0, 60)])
	confere("a régua mede a coluna na vertical (%.1f)" % p.medida.cm, absf(p.medida.cm - 9.0) < 0.5)
	await foto("6k_pescoco_regua")
	p.pegar("barriga")
	p.por(Vector2(100, 150))
	await quadros(60)
	p.soltar()
	confere("apertar a barriga por pouco tempo não conta", not p.testou_a_barriga)
	p.por(Vector2(100, 150))
	await quadros(260)
	confere("com a mão na barriga, a coluna sobe e fica", p.testou_a_barriga and p.altura_da_coluna() > 11.5)
	p.soltar()
	await quadros(60)
	confere("e cai ao soltar", p.altura_da_coluna() < 10.5)
	p.pegar("dedos")
	p.por(Pescoco.na_tela(Pescoco.CAROTIDA, 60))
	await quadros(150)
	confere("entre a cartilagem e o músculo, os dedos sentem o pulso", p.palpou > 2.0 and p.motor.forca > 0.9)
	p.por(p._pontos[60][0][4])
	await quadros(40)
	confere("na veia não há pulso, e ela enche acima do dedo", p.motor.forca == 0.0 and p.tapou > 0.9)
	p.virar()
	await quadros(30)
	confere("de frente, a pessoa se senta", s.maca.posicao == "sentado" and p.gesto == "traqueia")
	p.por(Pescoco.FURCULA)
	await quadros(4)
	await foto("6k_pescoco_traqueia")
	p.pegar("carocos")
	for lugar: String in Pescoco.REGIOES:
		if lugar != "clavicula_direita":
			p.por(Pescoco.REGIOES[lugar])
			await quadros(30)
			if lugar == "tras_esquerda":
				confere("o caroço que dói aparece no rosto", p.cara == "dor")
				await foto("6k_pescoco_carocos")
	p.pegar("axilas")
	p.por(Vector2(118, 190))
	p._abrir_pagina("descrever")
	p._escolher("carocos", "nao")
	confere("sem tatear tudo, não se diz que não há caroços", not p.descricao.has("carocos"))
	p._marcar("clavicula_direita")
	confere("nem se descreve o lugar que ninguém tateou", not p.descricao.has("onde"))
	p._marcar("tras_esquerda")
	p._marcar("dor")
	for par: Array in [["altura", "alta"], ["refluxo", "sim"], ["traqueia", "esquerda"], ["axilas", "sim"]]:
		p._escolher(par[0], par[1])
	await foto("6k_pescoco_descrever")
	p.registrar(p.descricao)
	await quadros(3)
	confere("cada parte vira achado no exame que a cobre", jogo.painel == null and f.achados.has("Veias do pescoço: Cheias, mais de 3 cm acima do ângulo de Louis. O topo, a 9 cm, com a cabeceira a 60 graus. Sobem e ficam altas enquanto se aperta a barriga.") and f.achados.any(func(a: String) -> bool: return a.begins_with("Pescoço e axilas: ") and a.contains("atrás do músculo do pescoço, à esquerda, dolorosos, e nas axilas")))
	confere("e acertar tudo vale tudo", f.comparar_descrito("Veias do pescoço").vale > 0.99 and f.comparar_descrito("Pescoço e axilas").vale > 0.99)
	f.caso.pescoco = guarda
	f.caso.exame = exames
	for e: String in ["Veias do pescoço", "Pescoço e axilas"]:
		f.descritos.erase(e)
		f.achados.assign(f.achados.filter(func(a: String) -> bool: return not a.begins_with(e + ": ")))

func _na_maca() -> void: # a cena inteira uma vez, a ausculta com o estetoscópio na mão, e a volta à cadeira
	var s: Sala = jogo.sala
	var f: Ficha = jogo.ficha
	var hora: float = jogo.agenda.minuto
	await usar("estetoscopio")
	await apertar("Ausculta cardíaca")
	confere("a ausculta leva à maca", s.maca != null and s.paciente == null and jogo.painel == null)
	var n := 0
	var fora := 0
	var fotos := {Maca.VAI: "6c_maca_vai", Maca.TROCA: "6d_maca_cortina", Maca.DEITA: "6e_maca_deita"}
	while jogo.painel == null and n < 1800:
		await physics_frame
		n += 1
		if s.maca.etapa == Maca.VAI and s.maca.pessoa.fazendo == Pessoa.ANDA and s.maca.pessoa.position.x < Maca.AO_PE.x and not s.livre(s.maca.pessoa.position, true): # junto do colchão é onde se encosta
			fora += 1
		if fotos.has(s.maca.etapa) and n % 40 == 20:
			await foto(fotos[s.maca.etapa])
			fotos.erase(s.maca.etapa)
	confere("troca de roupa atrás da cortina e se deita (%d quadros, %d fora do chão livre)" % [n, fora], n < 1800 and fora < 3 and s.maca.examinando())
	confere("ir até a maca gasta meio minuto, não a caminhada", absf(jogo.agenda.minuto - hora - jogo.MINUTOS_DA_MACA) < 0.1)
	var p: Painel = jogo.painel
	p._saida = null # o teste corre mais que o alto-falante
	p.registrar(Descricao.normal())
	confere("sem ouvir, não dá para dizer que está normal", jogo.painel == p and not f.achados.any(func(a: String) -> bool: return a.begins_with("Ausculta cardíaca")))
	p.por(p.PONTOS.mitral)
	p.palpar("pescoco")
	await quadros(300)
	await foto("6f_ausculta")
	confere("o estetoscópio na ponta ouve o coração", p.ouviu.get("mitral", 0.0) > 1.5 and p.coracao.batidas.size() > 3 and p._traco.size() > 50)
	for qual: String in Coracao.POSICOES:
		p.ficar(qual)
		await quadros(50)
		confere("na maca: " + qual, s.maca.posicao == qual)
		await foto("6g_maca_" + qual)
	p.pedir("agachar")
	await quadros(60)
	confere("agacha quando você pede", s.maca.esforco == "agachar" and p.coracao.manobra == "agachar")
	await foto("6g_maca_agachar")
	p.registrar(Descricao.normal())
	await quadros(3)
	confere("a descrição vira achado, com a frequência", jogo.painel == null and f.achados.any(func(a: String) -> bool: return a.begins_with("Ausculta cardíaca: Ritmo regular em 2 tempos, sem sopros. FC")))
	confere("e guarda como você ouviu", f.descritos["Ausculta cardíaca"].ouviu == ["mitral"] and "em_pe" in f.descritos["Ausculta cardíaca"].posicoes and f.descritos["Ausculta cardíaca"].pulso)
	await _no_torax(f)
	await _no_abdome(f)
	await _nas_pernas(f)
	await _no_pescoco(f)
	await _na_garganta(f)
	await _nos_reflexos(f)
	await _nas_maos(f)
	await _na_marcha_do_paciente(f)
	await _na_marcha()
	jogo.usar("balanca")
	confere("quem está na maca não se pesa", s.pesagem == null)
	if jogo.caixa_fala.visible:
		jogo._calar()
	await tecla(KEY_V)
	confere("V deixa a pessoa se vestir", s.maca.etapa != Maca.EXAMINA)
	n = 0
	while s.maca and n < 1800:
		await physics_frame
		n += 1
	await quadros(3)
	confere("volta vestida e se senta", s.maca == null and s.paciente != null and s.objetos.has("paciente"))
	await usar("maca")
	await quadros(20)
	await tecla(KEY_SPACE)
	await esperar_cortina()
	await quadros(3)
	confere("Espaço pula até a maca", s.maca != null and s.maca.examinando())
	await tecla(KEY_V)
	await quadros(20)
	await tecla(KEY_SPACE)
	await esperar_cortina()
	await quadros(3)
	confere("e pula a volta", s.maca == null and s.paciente != null)
	jogo._calar()

func tecla(qual: Key, com_shift := false) -> void:
	var e := InputEventKey.new()
	e.shift_pressed = com_shift
	e.keycode = qual
	e.physical_keycode = qual
	e.pressed = true
	root.push_input(e)
	await quadros(2)

func correr(u: Urgencia, segundos: float) -> void: # o jogo chama avancar a cada quadro; de um em um segundo basta para o teste
	for i in int(segundos):
		u.avancar(1.0)

func _pergunta(f: Ficha, id: String) -> Dictionary:
	for q: Dictionary in f.todas_as_perguntas():
		if q.id == id:
			return q
	confere("a pergunta %s existe em %s" % [id, f.caso.id], false)
	return {}

func _familia() -> void: # a família de Dona Lourdes: o parentesco, os três momentos e o sigilo
	var hoje := "2027-01-04"
	var casos := ["lourdes", "claudia", "tais", "vinicius"].map(func(id: String) -> Dictionary: return Ficha.ler(Agenda.caminho(id)))
	confere("os quatro são da mesma família, com o mesmo sobrenome e a mesma rua", casos.all(func(c: Dictionary) -> bool:
		return c.get("familia", []).size() == 3 and c.identificacao.contains("Bonfim") and c.recepcao.contains("Rua das Acácias")))
	confere("cada um deles pode ser perguntado sobre outro", casos.all(func(c: Dictionary) -> bool:
		return c.perguntas.values().any(func(t: Array) -> bool: return t.any(func(q: Dictionary) -> bool: return q.get("reacoes", []).any(func(r: Dictionary) -> bool: return r.has("conta"))))))
	# ---------- Vinícius: o sono que falta, e não a doença que ele teme
	limpar(RAIZ + "/f")
	var vi := Ficha.new(Agenda.caminho("vinicius"), RAIZ + "/f", 1, hoje)
	confere("o diagnóstico de Vinícius é o sono insuficiente", vi.caso.avaliacao.principal.keys()[0] == "Sono insuficiente")
	TesteRapido.perguntar_tudo(vi)
	TesteRapido.examinar_tudo(vi)
	var certa: Dictionary = TesteRapido.conduta_boa(vi)
	var boa: Dictionary = Avaliador.avaliar(vi, certa)
	confere("a consulta certa de Vinícius passa de 80: %d" % boa.total, boa.total > 80)
	var com_remedio: Dictionary = certa.duplicate(true)
	com_remedio.remedios = {"Amitriptilina": "25 mg à noite"}
	Receita.completar(com_remedio, vi.caso)
	var d_rem: Dictionary = Avaliador.avaliar(vi, com_remedio)
	confere("receitar o remédio da avó é cobrado na devolutiva", d_rem.texto.contains("A evitar: amitriptilina") and d_rem.total < boa.total)
	# ---------- o sigilo: só se conta o que se ouviu, e contar custa
	limpar(RAIZ + "/f")
	var sem := Ficha.new(Agenda.caminho("vinicius"), RAIZ + "/f", 1, hoje)
	var r1 := sem.perguntar(_pergunta(sem, "p_irma"))
	confere("sem ter atendido a irmã, não há o que contar", r1.reacoes.size() == 2)
	TesteRapido.atender_parente(RAIZ + "/f", "tais", hoje)
	var com := Ficha.new(Agenda.caminho("vinicius"), RAIZ + "/f", 1, hoje)
	var r2 := com.perguntar(_pergunta(com, "p_irma"))
	confere("depois de atender a irmã, a opção de contar aparece", r2.reacoes.size() == 3)
	com.reagir("p_irma", r2.reacoes[2])
	confere("o que saiu desta sala fica guardado na consulta", com.contados == ["tais"] and com.vinculo < 0)
	TesteRapido.perguntar_tudo(com)
	TesteRapido.examinar_tudo(com)
	var d_sig: Dictionary = Avaliador.avaliar(com, TesteRapido.conduta_boa(com))
	confere("a devolutiva cobra a quebra de sigilo", d_sig.texto.contains("artigo 73"))
	com.encerrar(TesteRapido.conduta_boa(com))
	var tais2 := Ficha.new(Agenda.caminho("tais"), RAIZ + "/f", 2, Agenda.somar(hoje, 28))
	confere("quem soube que o médico contou volta com menos confiança: %d" % tais2.vinculo, tais2.vinculo <= -2)
	confere("e desconversa na pergunta que mais depende de confiança", tais2.perguntar(_pergunta(tais2, "r_morte")).resposta == "Nada disso! Estou ótima.")
	# ---------- momento 1: quem guarda os comprimidos de Dona Lourdes
	limpar(RAIZ + "/f")
	var lou := Ficha.new(Agenda.caminho("lourdes"), RAIZ + "/f", 1, hoje)
	TesteRapido.perguntar_tudo(lou)
	TesteRapido.examinar_tudo(lou)
	var guardar: Dictionary = TesteRapido.conduta_boa(lou)
	guardar.cuidados = ["Familiar guarda os remédios"]
	var so_filha: Dictionary = Avaliador.avaliar(lou, guardar)
	confere("sem ter atendido a filha, deixar os comprimidos com ela conta como segurança", not so_filha.texto.contains("A evitar: deixar as caixas com a filha"))
	TesteRapido.atender_parente(RAIZ + "/f", "claudia", hoje)
	var depois: Dictionary = Avaliador.avaliar(lou, guardar)
	confere("atendida a filha, entregar o meio letal a ela passa a ser cobrado", depois.texto.contains("A evitar: deixar as caixas com a filha") and depois.total < so_filha.total)
	guardar.cuidados = ["Tirar de casa o remédio que sobra"]
	var fora: Dictionary = Avaliador.avaliar(lou, guardar)
	confere("tirar de casa o que sobra serve nos dois casos", not fora.texto.contains("A evitar: deixar as caixas") and fora.total > depois.total)
	# ---------- momento 2: Cláudia volta depois da internação de Taís
	limpar(RAIZ + "/f")
	TesteRapido.atender_parente(RAIZ + "/f", "tais", hoje)
	var cl := Ficha.new(Agenda.caminho("claudia"), RAIZ + "/f", 1, hoje)
	TesteRapido.perguntar_tudo(cl)
	TesteRapido.examinar_tudo(cl)
	cl.encerrar(TesteRapido.conduta_boa(cl))
	var volta := Ficha.new(Agenda.caminho("claudia"), RAIZ + "/f", 2, Agenda.somar(hoje, 28))
	confere("atendida a filha, Cláudia volta contando a internação", volta.versao == "a_filha_internada" and volta.caso.falas[0][1].contains("internada"))
	var qh := _pergunta(volta, "r_hipomania")
	var mal := volta.perguntar(qh, qh.jeitos[0])
	confere("perguntar por energia de sobra fecha a resposta", mal.resposta.contains("Nunca fui disso") and "r_hipomania" in volta.mal_perguntadas)
	var bem := volta.perguntar(qh, qh.jeitos[1])
	confere("perguntar pelos dias, com exemplos, traz a história", bem.resposta.contains("madrugada") and "r_hipomania" in volta.perguntas)
	TesteRapido.examinar_tudo(volta)
	var subir := {"principal": "Episódio depressivo", "certeza": "Hipótese", "diferenciais": [], "remedios": {}, "em_uso": {"Fluoxetina": "Aumentar"}, "exames": [], "cuidados": [], "retorno": 28}
	var d_sub: Dictionary = Avaliador.avaliar(volta, subir)
	confere("subir a dose depois dessa história é cobrado", d_sub.texto.contains("A evitar: subir a dose hoje"))
	var rever: Dictionary = subir.duplicate(true)
	rever.em_uso = {}
	rever.cuidados = ["Falar com o CAPS nesta semana", "Envolver alguém da família"]
	var d_rev: Dictionary = Avaliador.avaliar(volta, rever)
	confere("rever o diagnóstico antes de mexer na dose vale mais: %d contra %d" % [d_rev.total, d_sub.total], d_rev.total > d_sub.total)
	limpar(RAIZ + "/f")

func _urgencias() -> void: # quem passa mal na sala de espera: a batida, o corpo que responde e a devolutiva
	var d: Dictionary = Urgencia.dados
	jogo._fechar_painel() if jogo.painel else null
	# os dados fecham: cada ação numa aba que existe, e cada condição falando de ação ou olhar de verdade
	var chaves: Array = d.acoes.map(func(a: Array) -> String: return a[0])
	var olhares: Array = d.olhares.map(func(o: Array) -> String: return o[0])
	confere("cada ação cabe numa aba, e nenhuma tem rótulo comprido demais", d.acoes.all(func(a: Array) -> bool: return d.abas.has(a[4]) and String(a[1]).length() <= 24 and String(a[5]) != "") and d.olhares.all(func(o: Array) -> bool: return String(o[1]).length() <= 24))
	var soltas: Array = []
	for tipo: String in d.avaliacao:
		for item: Dictionary in d.avaliacao[tipo]:
			for campo: String in ["fez", "nao_fez", "viu", "viu_duas"]:
				if item.se.has(campo) and not (chaves.has(item.se[campo]) or olhares.has(item.se[campo])):
					soltas.append("%s/%s" % [tipo, item.se[campo]])
			for campo2: String in ["fez_um", "nao_fez_nenhum"]:
				for k: String in item.se.get(campo2, []):
					if not chaves.has(k) and not olhares.has(k):
						soltas.append("%s/%s" % [tipo, k])
			if item.sim == "" and item.nao == "":
				soltas.append("%s/%s sem texto" % [tipo, item.k])
	confere("a devolutiva só cobra o que dá para fazer: %s" % str(soltas), soltas.is_empty())
	confere("cada dupla tem duas pessoas com a mesma frase na porta", d.pessoas.values().filter(func(p: Dictionary) -> bool: return p.par == "injecao").size() == 2 and d.pessoas.values().filter(func(p: Dictionary) -> bool: return p.par == "fila").size() == 2)
	# a anafilaxia: sem adrenalina piora, com adrenalina no músculo melhora, na veia faz mal
	var ruim := Urgencia.new("paulo", 0.0)
	var antes := ruim.gravidade()
	correr(ruim, 300.0)
	confere("sem tratamento, a anafilaxia piora", ruim.gravidade() > antes and ruim.sinais().pas < 95.0)
	var boa := Urgencia.new("paulo", 0.0)
	var ini := boa.pressao()
	boa.fazer("adrenalina", {"via": "im", "dose": 0.5})
	correr(boa, 300.0)
	confere("adrenalina no músculo levanta a pressão em minutos: %s para %s" % [ini, boa.pressao()], boa.gravidade() < antes - 0.2 and boa.sinais().pas > 100.0 and boa.sinais().spo2 > 94.0)
	var fraca := Urgencia.new("paulo", 0.0)
	fraca.fazer("adrenalina", {"via": "sc", "dose": 0.5})
	correr(fraca, 300.0)
	confere("debaixo da pele a mesma dose faz menos e demora", fraca.gravidade() > boa.gravidade())
	var veia := Urgencia.new("paulo", 0.0)
	veia.fazer("adrenalina", {"via": "ev", "dose": 0.5})
	correr(veia, 60.0)
	confere("na veia, a adrenalina piora o quadro", veia.gravidade() > antes)
	var so_anti := Urgencia.new("paulo", 0.0)
	so_anti.fazer("prometazina")
	so_anti.fazer("hidrocortisona")
	correr(so_anti, 400.0)
	so_anti.encerrar("liberar")
	var r_anti := so_anti.avaliar()
	confere("anti-histamínico e corticoide sozinhos não seguram nada", so_anti.gravidade() > antes and r_anti.nota < 0.3 and r_anti.itens.any(func(i: Dictionary) -> bool: return i.texto.contains("impressão de melhora")))
	# a vasovagal: deitar resolve, e a adrenalina sobra
	var bruna := Urgencia.new("bruna", 0.0)
	correr(bruna, 20.0)
	var pa_em_pe: float = bruna.sinais().pas
	bruna.fazer("deitar")
	correr(bruna, 40.0)
	bruna.fazer("pernas")
	correr(bruna, 120.0)
	confere("deitada com as pernas altas, a vasovagal passa sozinha", bruna.gravidade() < 0.2 and bruna.sinais().pas > pa_em_pe + 15.0 and bruna.sinais().fc > 60.0)
	bruna.encerrar("liberar")
	confere("e o fim certo dela é observar e liberar", bruna.avaliar().nota > 0.7)
	# a hipoglicemia: a fita, o açúcar, e quem não engole
	var antenor := Urgencia.new("antenor", 0.0)
	confere("a fita de quem tomou glibenclamida em jejum marca pouco", antenor.ver("glicemia").contains("4") and antenor.monitor.has("Glic.") and antenor.engole())
	antenor.fazer("acucar30")
	correr(antenor, 60.0)
	correr(antenor, 900.0)
	confere("trinta gramas de açúcar sobem a glicemia em quinze minutos: %d" % roundi(antenor.glicemia), antenor.glicemia > 55.0 and antenor.glicemia < 110.0)
	antenor.ver("glicemia")
	antenor.encerrar("hospital")
	var r_ant := antenor.avaliar()
	confere("medir, tratar, medir de novo e mandar ao hospital dá nota cheia", r_ant.nota > 0.8 and r_ant.fim.contains("ambulância"))
	var solto := Urgencia.new("antenor", 0.0)
	solto.glicemia = 24.0
	confere("abaixo de trinta ninguém engole", not solto.engole() and not solto.acordado())
	solto.fazer("acucar15")
	correr(solto, 60.0)
	solto.encerrar("observar")
	confere("dar água com açúcar a quem não engole vira engasgo, e a devolutiva fala disso", solto.engasgou and solto.avaliar().itens.any(func(i: Dictionary) -> bool: return i.texto.contains("pulmão")))
	# o derrame: nada pela boca, SAMU com a hora
	var celeste := Urgencia.new("celeste", 0.0)
	confere("no derrame a fita é normal e o exame é que aponta", celeste.ver("glicemia").contains("112") and celeste.olhar("neuro").contains("direito"))
	celeste.ver("neuro")
	celeste.fazer("samu", {"suspeita": "avc"})
	correr(celeste, 70.0)
	confere("sem a hora em que foi vista bem, a central cobra antes de mandar a equipe", celeste.samu_pediu == "hora" and celeste.samu_em > 14.0 * 60.0)
	var outra := Urgencia.new("celeste", 0.0)
	outra.ver("historia")
	outra.ver("neuro")
	outra.ver("glicemia")
	outra.fazer("samu", {"suspeita": "avc"})
	correr(outra, 70.0)
	correr(outra, 900.0)
	outra.encerrar("hospital")
	var r_avc := outra.avaliar()
	confere("com a hora, o SAMU sai na hora e a nota fecha", outra.samu_pediu == "" and r_avc.nota > 0.8)
	var errada := Urgencia.new("celeste", 0.0)
	errada.ver("neuro")
	errada.fazer("captopril")
	errada.fazer("aas")
	correr(errada, 80.0)
	errada.encerrar("liberar")
	var r_err := errada.avaliar()
	confere("baixar a pressão e dar AAS pela boca no derrame aparecem como erro", errada.engasgou and r_err.nota < 0.4 and r_err.itens.filter(func(i: Dictionary) -> bool: return not i.bom).size() >= 4)
	# a tela: a batida na porta, a sala e a devolutiva
	var a := _outra_agenda("urgencia")
	a.visitas = [{"id": "marlene", "data": a.hoje, "hora": 450.0, "consulta": 1, "feita": false}]
	a.minuto = 500.0
	var f := a.chamar("marlene")
	jogo.ficha = f
	jogo.agenda.urgencias.quem = "paulo"
	var vinculo := f.vinculo
	jogo._bater_na_porta("paulo")
	await quadros(2)
	var batida: Painel = jogo.painel
	confere("a técnica bate à porta e dá para perguntar uma coisa", batida != null and batida.quem == "paulo" and botao("Vou agora") != null and botao("Está acordado?") != null)
	await apertar("Está acordado?")
	await quadros(2)
	confere("perguntar custa segundos e tira a pergunta da tela", batida.atraso > 0.0 and botao("Está acordado?") == null and botao("Vou agora") != null)
	await apertar("Vou agora")
	await quadros(2)
	await apertar("Sair sem dizer nada")
	await quadros(60)
	confere("sair calado custa vínculo de quem ficou na sala", f.vinculo < vinculo)
	confere("e a sala de enfermagem abre com quem passou mal", jogo.painel != null and jogo.painel.urgencia != null and jogo.painel.urgencia.id == "paulo" and jogo.painel.urgencia.atraso > 0.0)
	var p: Painel = jogo.painel
	await foto("u1_sala")
	confere("os botões cabem no painel", p.find_children("*", "Button", true, false).all(func(b: Button) -> bool: return b.position.x + b.size.x <= p.size.x and b.position.y + b.size.y <= p.size.y))
	p._olhar("pressao")
	await quadros(2)
	confere("o monitor guarda a medida com a hora", p.urgencia.monitor.has("PA") and p.urgencia.viu("pressao"))
	p._abrir("Destino")
	await quadros(2)
	p._encerrar("hospital")
	await quadros(2)
	confere("sem ambulância não dá para mandar ao hospital", not p.urgencia.acabou)
	p.urgencia.fazer("samu", {"suspeita": "anafilaxia"})
	correr(p.urgencia, 1200.0)
	await quadros(2)
	p._encerrar("hospital")
	await quadros(4)
	confere("com a ambulância na porta, a urgência termina e a devolutiva aparece", p.urgencia.acabou and jogo.agenda.urgencias.quem == "" and jogo.agenda.urgencias.feitas.has("paulo"))
	await foto("u2_devolutiva")
	p._linha_do_tempo()
	await quadros(2)
	confere("a linha do tempo mostra o que foi feito e quando", p.urgencia.linha.size() > 2)
	p.fechar()
	await quadros(60)
	confere("o relógio da consulta não encurta com o tempo gasto fora", a.duracao() <= 2)
	# o sorteio: cada um aparece uma vez antes de repetir, e não toda semana
	var ag := _outra_agenda("sorteio")
	var vistos := {}
	for i in 400:
		ag.urgencias.quem = ""
		ag.sortear_urgencia(ag.pacientes.keys()[i % ag.pacientes.size()])
		if ag.urgencias.quem != "":
			vistos[ag.urgencias.quem] = true
			if vistos.size() == d.pessoas.size():
				break
			ag.urgencia_feita()
		ag.hoje = Agenda.somar(ag.hoje, 1)
	confere("com o tempo, os quatro aparecem", vistos.size() == d.pessoas.size())
	ag.urgencias.ultima = ag.hoje
	ag.urgencias.quem = ""
	ag.sortear_urgencia("marlene")
	confere("mas não dois na mesma semana", ag.urgencias.quem == "")
