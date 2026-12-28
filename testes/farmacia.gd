extends SceneTree
# Confere as duas farmácias: estoque, pedido, balcão e o caminho de quem vai à Central.
# Rodar com: godot --headless --path . --fixed-fps 60 -s testes/farmacia.gd [-- --fotos=pasta, numa tela de verdade]
const RAIZ := "user://teste_farmacia"
var jogo: Node2D
var falhas := 0
var fotos := ""

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fotos="):
			fotos = a.trim_prefix("--fotos=")
	_rodar()

func confere(nome: String, ok: bool) -> void:
	print(("ok     " if ok else "FALHOU ") + nome)
	if not ok:
		falhas += 1

func quadros(n := 3) -> void:
	for i in n:
		await process_frame

func foto(nome: String) -> void:
	if fotos != "":
		await quadros(20)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [fotos, nome])

func botoes(texto: String) -> Array:
	return jogo.painel.folha.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == texto and b.is_visible_in_tree())

func limpar(pasta: String) -> void:
	for d in DirAccess.get_directories_at(pasta) if DirAccess.dir_exists_absolute(pasta) else PackedStringArray():
		limpar(pasta + "/" + d)
	for a in DirAccess.get_files_at(pasta) if DirAccess.dir_exists_absolute(pasta) else PackedStringArray():
		DirAccess.remove_absolute(pasta + "/" + a)

func atender(id: String, remedios: Dictionary) -> void: # do consultório até a despedida
	var a: Agenda = jogo.agenda
	jogo._receber(a.chamar(id))
	jogo.sentar_os_dois()
	await quadros()
	jogo._encerrar({"principal": "A esclarecer", "certeza": "Hipótese", "diferenciais": [], "remedios": remedios, "em_uso": {}, "exames": [], "cuidados": [], "retorno": 14})
	await quadros()
	jogo.painel.fechar()
	await quadros()

func _regras() -> void:
	var f := Farmacia.new()
	confere("todo remédio que se receita está numa das farmácias", Ficha.ler("res://dados/condutas.json").remedios.values().all(func(g: Array) -> bool: return g.all(func(r: String) -> bool: return Farmacia.descricao(r) != "")))
	confere("sertralina não é do SUS", not Farmacia.do_sus("Sertralina") and f.situacao("Sertralina") == "não vem à UBS")
	f.receitar("x", ["Losartana", "Azitromicina", "Tramadol"])
	confere("entrega o que tem", f.entregar("x", "Losartana") and f.tem("Losartana") == 2)
	confere("não entrega duas vezes, nem o que falta, nem o que não é do SUS", not f.entregar("x", "Losartana") and not f.entregar("x", "Azitromicina") and not f.entregar("x", "Tramadol"))
	confere("espera a decisão de todos", f.concluir("x") == "")
	f.enviar("x", "Azitromicina")
	f.enviar("x", "Tramadol")
	confere("vai à Central", f.concluir("x") == Farmacia.CENTRAL and f.receitas.is_empty())
	confere("o pedido chega no dia útil seguinte", f.pedir("Azitromicina", 5, "2027-01-08") == 5 and f.tem("Azitromicina") == 0 and f.pedidos[0].chega == "2027-01-11")
	f.receber("2027-01-10")
	confere("antes disso, nada", f.tem("Azitromicina") == 0)
	f.receber("2027-01-11")
	confere("chegou", f.tem("Azitromicina") == 5 and f.pedidos.is_empty())
	confere("não pede mais do que cabe na prateleira", f.pedir("Azitromicina", 15, "2027-01-11") == 10)
	f.pedir("Losartana", 28, "2027-01-11")
	confere("a entrega tem limite, e a do dia seguinte é outra", f.na_entrega("2027-01-11") == Farmacia.ENTREGA and f.pedir("Enalapril", 5, "2027-01-11") == 0 and f.pode_pedir("Enalapril", 5, "2027-01-12") == 5)
	confere("pegar põe na sacola, não na prateleira", f.pegar("Dipirona", 5) == 5 and f.levo("Dipirona") == 5 and f.tem("Dipirona") == 2)
	f.pegar("Clonazepam", 10)
	confere("a sacola tem limite", f.pegar("Atenolol", 10) == 5 and f.na_sacola() == Farmacia.SACOLA)
	f.devolver("Atenolol")
	confere("dá para tirar da sacola", f.levo("Atenolol") == 0 and f.na_sacola() == 15)
	confere("guardar enche a prateleira e deixa o que não cabe", f.guardar_tudo() == 10 and f.tem("Dipirona") == 7 and f.tem("Clonazepam") == 10 and f.levo("Clonazepam") == 5)
	f.estoque["Clonazepam"] = 0
	f.receitar("y", ["Clonazepam"])
	confere("dá para entregar direto da sacola", f.proximo()[0] == "entregar" and f.entregar("y", "Clonazepam") and f.levo("Clonazepam") == 4)
	f.concluir("y")
	var h := Farmacia.new()
	h.receitar("z", ["Azitromicina"])
	confere("o guia diz o que faltou", h.proximo() == ["faltou", "Azitromicina", "z"])
	h.pegar_o_que_falta()
	confere("pega primeiro o que alguém espera", h.levo("Azitromicina") == 5 and h.na_sacola() <= Farmacia.SACOLA)
	var g := Farmacia.new()
	g.carregar(JSON.parse_string(JSON.stringify(f.guardar())))
	confere("salva e lê", g.tem("Dipirona") == 7 and g.pedidos.size() == f.pedidos.size() and g.sacola == f.sacola and g.na_sacola() == 4)
	var antes: int = f.estoque.values().reduce(func(x: int, y: int) -> int: return x + y, 0)
	f.fechar_dia("2027-01-11")
	var agora: int = f.estoque.values().reduce(func(x: int, y: int) -> int: return x + y, 0)
	confere("o bairro também gasta (%d)" % (antes - agora), agora < antes and f.estoque.values().min() >= 0)

func _tudo_que_se_receita() -> void: # caso novo com remédio novo: ele precisa de um lugar na farmácia
	var grupos: Dictionary = Ficha.ler("res://dados/condutas.json").remedios
	var orfaos := []
	for g: String in grupos:
		for r: String in grupos[g]:
			if Farmacia.descricao(r) == "" or Farmacia.do_sus(r) != Farmacia.dados.estoque.has(r):
				orfaos.append(r)
	confere("todo remédio que se receita existe na farmácia %s" % [orfaos], orfaos.is_empty())
	confere("cada remédio do SUS tem um vão na estante da UBS", Farmacia.dados.estoque.size() <= Unidade.ESTANTE.x * Unidade.ESTANTE.y)
	var f := Farmacia.new()
	var havia := f.tem("Adrenalina")
	f.receitar("x", ["Adrenalina"])
	confere("a adrenalina é aplicada na hora: sai da prateleira, e ninguém vai ao balcão por ela", f.receitas.is_empty() and f.tem("Adrenalina") == havia - 1)

func _com_acompanhante() -> void: # a receita é da criança, e quem espera e recebe é a mãe, com ela ao lado
	var a: Agenda = jogo.agenda
	var u: Unidade = jogo.unidade
	var caso: Dictionary = Ficha.ler(Agenda.caminho("caio"))
	a.farmacia.guardar_remedio("Amoxicilina")
	a.farmacia.estoque["Amoxicilina"] = 3
	a.farmacia.receitar("caio", ["Amoxicilina"])
	u.despedir(caso)
	var mae: Pessoa = u.na_farmacia.get("caio")
	var filho: Pessoa = u._junto_no_balcao.get("caio")
	confere("a mãe vai ao balcão com o filho", mae != null and mae.id == "mae_do_caio" and filho != null and filho.id == "caio")
	var avisos := []
	var anota := func(id: String) -> void: avisos.append(id)
	u.chegou_ao_balcao.connect(anota)
	for i in 2400:
		if mae.fazendo == Pessoa.PARADA and filho.fazendo == Pessoa.PARADA:
			break
		await process_frame
	u.chegou_ao_balcao.disconnect(anota)
	confere("chegam os dois, lado a lado, e o aviso é um só", avisos == ["caio"] and mae.position.distance_to(filho.position) < 0.8 and u.livre(filho.position))
	jogo.sala.ir_para(Vector3(-8.6, 0, -6.4), Vector2(75, -6))
	jogo._calar()
	jogo.recado.hide()
	await foto("d_mae_e_filho")
	u.atualizar(true)
	confere("ninguém aparece dobrado", u.na_farmacia.size() == 1 and u.na_farmacia.caio == mae)
	jogo.usar("Farmácia")
	await quadros()
	botoes("Entregar remédio")[0].pressed.emit()
	await quadros()
	jogo.painel.fechar()
	confere("com o remédio na mão, vão embora juntos", mae.get_meta("rumo") == "casa" and filho.get_meta("rumo") == "casa" and u.na_farmacia.is_empty() and u._junto_no_balcao.is_empty())
	await quadros()

func _rodar() -> void:
	seed(3)
	_regras()
	_tudo_que_se_receita()
	limpar(RAIZ)
	jogo = load("res://cenas/jogo.tscn").instantiate()
	jogo.raiz_dos_dados = RAIZ
	root.add_child(jogo)
	await quadros(5)
	var a: Agenda = jogo.agenda
	var u: Unidade = jogo.unidade
	var s: Sala = jogo.sala
	jogo.usar_lugar("Saída")
	a.receber_ja("fabio", 1)
	a.receber_ja("renato", 1)
	u.atualizar(true)
	await atender("fabio", {"Dipirona": "", "Paracetamol": ""})
	await atender("renato", {"Diclofenaco": ""})
	confere("os dois vão ao balcão", u.na_farmacia.size() == 2 and a.farmacia.receitas.size() == 2)
	s.ir_para(Vector3(-8.4, 0, -6.2), Vector2(75, -4))
	for i in 1800:
		if u.na_farmacia.values().all(func(p: Pessoa) -> bool: return p.fazendo == Pessoa.PARADA):
			break
		await process_frame
	var fabio: Pessoa = u.na_farmacia.fabio
	var renato: Pessoa = u.na_farmacia.renato
	confere("cada um no seu lugar", fabio.fazendo == Pessoa.PARADA and renato.fazendo == Pessoa.PARADA and fabio.position.distance_to(renato.position) > 0.6)
	jogo._calar()
	jogo.recado.hide()
	await foto("1_ubs")
	s.ir_para(Vector3(-10.2, 0, -8.6), Vector2(75, 0))
	await foto("2_guiche")
	s.olhar_para("Farmácia")
	await quadros()
	await physics_frame
	await physics_frame
	confere("a mira encontra o guichê", s.alvo() == "Farmácia")
	jogo.usar("Farmácia")
	await quadros()
	await foto("3_balcao")
	var tinha := a.farmacia.tem("Dipirona")
	botoes("Entregar remédio")[0].pressed.emit()
	await quadros()
	botoes("Entregar remédio")[0].pressed.emit()
	await quadros()
	confere("entregar tira da prateleira", a.farmacia.tem("Dipirona") == tinha - 1 and a.farmacia.receitas.size() == 1)
	confere("quem recebeu tudo vai para casa", fabio.get_meta("rumo") == "casa")
	var fama := a.prestigio
	botoes("Mandar à Central")[0].pressed.emit()
	await quadros()
	confere("quem precisa do que não é do SUS vai à Central", renato.get_meta("rumo") == "central" and a.farmacia.receitas.is_empty() and a.prestigio == fama)
	jogo.painel.abrir("Pedir por telefone")
	await quadros()
	await foto("4_estoque")
	botoes("Pedir 5")[0].pressed.emit()
	await quadros()
	confere("o botão pede", a.farmacia.pedidos.size() == 1)
	jogo.painel.fechar()
	await quadros()
	s.ir_para(Vector3(-1.5, 0, -25.0), Vector2(-10, -4))
	var entrou := false
	for i in 4000:
		if not is_instance_valid(renato):
			break
		if not entrou and renato.position.z < -26.9:
			entrou = true
			await quadros(30)
			await foto("5_central")
		if entrou and renato.position.z > -23.0:
			break
		await process_frame
	confere("ele entra na Farmácia Central", entrou)
	confere("e sai de lá", is_instance_valid(renato) and renato.position.z > -23.1)
	s.ir_para(Vector3(-0.5, 0, -21.4), Vector2(0, 3))
	await foto("6_central_fora")
	jogo.usar("Farmácia Central")
	await quadros()
	await foto("7_buscar")
	a.farmacia.pedidos.clear()
	botoes("Pegar o que falta")[0].pressed.emit()
	await quadros()
	await foto("8_sacola_cheia")
	var falta: String = a.farmacia.sacola.keys()[0]
	var havia := a.farmacia.tem(falta)
	confere("o que se pega vai para a sacola", a.farmacia.na_sacola() > 0)
	jogo.painel.fechar()
	await quadros(20)
	confere("a tela mostra a sacola e o próximo passo", jogo.guia.visible and jogo.guia.texto.text.contains(falta) and jogo.guia.passo.text.contains("guarde na prateleira"))
	await foto("9_carregando")
	var i_tecla := InputEventKey.new()
	i_tecla.physical_keycode = KEY_I
	i_tecla.keycode = KEY_I
	i_tecla.pressed = true
	jogo._input(i_tecla)
	await quadros()
	confere("I abre a sacola", jogo.painel != null and jogo.painel.onde == "sacola")
	await foto("a_inventario")
	jogo.painel.abrir("Como funciona")
	await foto("b_como_funciona")
	jogo.painel.fechar()
	await quadros()
	jogo.usar("Farmácia")
	await quadros()
	confere("com a sacola cheia, o balcão abre em guardar", jogo.painel.parte == "Guardar na prateleira")
	await foto("c_guardar")
	botoes("Guardar tudo")[0].pressed.emit()
	await quadros()
	confere("guardar passa da sacola para a prateleira", a.farmacia.sacola.is_empty() and a.farmacia.tem(falta) > havia)
	jogo.painel.fechar()
	await quadros()
	# o pulo
	s.ir_para(Vector3(-4, 0, -6))
	var espaco := i_tecla.duplicate()
	espaco.physical_keycode = KEY_SPACE
	espaco.keycode = KEY_SPACE
	jogo._input(espaco)
	var alto := 0.0
	for i in 90:
		alto = maxf(alto, s.cam.position.y - Sala.EM_PE)
		await process_frame
	confere("o espaço pula e volta ao chão (%.2f m)" % alto, alto > 0.3 and alto < 0.7 and is_equal_approx(s.cam.position.y, Sala.EM_PE))
	# quem fica sem atendimento
	a.receber_ja("marcio", 1)
	await atender("marcio", {})
	confere("quem já toma remédio também busca", a.farmacia.receita_de("marcio").has("itens"))
	jogo.agenda.minuto = Agenda.turnos()[-1][1]
	jogo.usar_lugar("Saída")
	confere("avisa antes de fechar com gente na farmácia", a.aberta)
	jogo.usar_lugar("Saída")
	confere("fecha mesmo assim, e a pessoa vai embora", not a.aberta and a.farmacia.receitas.is_empty())
	await quadros()
	confere("não sobra ninguém no balcão", u.na_farmacia.is_empty())
	jogo.ir_para_a_ubs(true)
	await _com_acompanhante()
	limpar(RAIZ)
	print("falhas: %d" % falhas)
	quit(1 if falhas else 0)
