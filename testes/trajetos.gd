extends SceneTree
# Ninguém atravessa parede, balcão ou móvel, e toda porta está aberta quando alguém passa por ela.
# Acompanha cada pessoa, quadro a quadro, enquanto a UBS atende: quem chega, quem é chamado, quem vai à farmácia, quem vai embora e quem só passa na rua.
# Rodar com: godot --headless --path . --fixed-fps 60 -s testes/trajetos.gd
const RAIZ := "user://teste_trajetos"
const CORPO := 0.1 # meia largura do que não pode encostar
const ABERTA := 0.6 # quanto a porta precisa ter aberto
const DIAS := 3
var jogo: Node2D
var falhas := 0
var erros := {} # {quem e onde: vezes}
var passou := {} # {porta: quantos}
var _antes := {} # id do nó: onde estava

func _initialize() -> void:
	_rodar()

func confere(nome: String, ok: bool) -> void:
	print(("ok     " if ok else "FALHOU ") + nome)
	if not ok:
		falhas += 1

func quadros(n := 1) -> void: # cada quadro que passa é conferido
	for i in n:
		await process_frame
		_olhar()

func _dentro(r: Rect2, p: Vector3) -> bool:
	return r.grow(CORPO).has_point(Vector2(p.x, p.z))

func solido(p: Vector3) -> String: # em que a pessoa está enfiada; vazio, está no chão livre
	var s: Sala = jogo.sala
	var u: Unidade = jogo.unidade
	var r: Rua = u.rua
	if p.z > -2.6: # o consultório
		if absf(p.x) > 2.0 - CORPO or p.z > 1.2 - CORPO:
			return "parede do consultório"
		for o: Rect2 in Sala.OBSTACULOS:
			if _dentro(o, p):
				return "móvel do consultório"
		return ""
	if p.z > Unidade.Z1 - CORPO:
		if p.x < Sala.VAO.position.x + CORPO or p.x > Sala.VAO.end.x - CORPO:
			return "parede do consultório"
		return "" if s.folha.rotation.y > deg_to_rad(100.0) * ABERTA else "porta fechada do consultório"
	if p.z > Unidade.Z0 + CORPO:
		if p.x < Unidade.X0 + CORPO or p.x > Unidade.X1 - CORPO:
			return "parede da recepção"
		for o: Rect2 in u._obstaculos:
			if _dentro(o, p):
				return "móvel da recepção"
		return ""
	if p.z > Rua.FACHADA - CORPO:
		if absf(p.x - Unidade.ENTRADA.x) > 1.0 - CORPO:
			return "parede da frente"
		return "" if u._abertura > ABERTA else "porta fechada da frente"
	if p.z < Rua.FACHADA_DE_LA + CORPO and p.z > FarmaciaCentral.FRENTE - CORPO:
		if absf(p.x - FarmaciaCentral.PORTA) > FarmaciaCentral.MEIA_PORTA - CORPO:
			return "" if p.z > Rua.FACHADA_DE_LA else "fachada do outro lado"
		return "" if r.central._abertura > ABERTA else "porta fechada da Farmácia Central"
	if p.z < FarmaciaCentral.FRENTE and not FarmaciaCentral.livre(p, CORPO):
		return "parede da Farmácia Central"
	for o: Rect2 in r._obstaculos:
		if _dentro(o, p):
			return "móvel da Farmácia Central" if FarmaciaCentral.dentro(p) else "banco, árvore ou poste"
	return ""

func _olhar() -> void:
	for p: Pessoa in jogo.unidade.find_children("*", "Pessoa", true, false) + ([jogo.sala.pesagem.pessoa] if jogo.sala.pesagem else []):
		var k := p.get_instance_id()
		var antes: Variant = _antes.get(k)
		_antes[k] = p.position
		if not p.is_visible_in_tree() or p.fazendo != Pessoa.ANDA or p.atraso > 0.0:
			continue
		var onde := solido(p.position)
		if onde:
			var e := "%s: %s" % [p.id, onde]
			if not erros.has(e):
				print("       %s em (%.2f, %.2f)" % [e, p.position.x, p.position.z])
			erros[e] = erros.get(e, 0) + 1
		if antes == null:
			continue
		if antes.distance_to(p.position) > 0.3 and antes != Vector3.ZERO:
			erros[p.id + ": saltou"] = erros.get(p.id + ": saltou", 0) + 1
		for porta: Array in [["consultório", -2.8], ["rua", Rua.FACHADA], ["Central", FarmaciaCentral.FRENTE]]:
			if signf(antes.z - porta[1]) != signf(p.position.z - porta[1]):
				passou[porta[0]] = passou.get(porta[0], 0) + 1

func limpar(pasta := RAIZ) -> void:
	for d in DirAccess.get_directories_at(pasta) if DirAccess.dir_exists_absolute(pasta) else PackedStringArray():
		limpar(pasta + "/" + d)
	for a in DirAccess.get_files_at(pasta) if DirAccess.dir_exists_absolute(pasta) else PackedStringArray():
		DirAccess.remove_absolute(pasta + "/" + a)

func _andando(gente: Array) -> bool:
	return gente.any(func(p: Variant) -> bool: return is_instance_valid(p) and p.fazendo != Pessoa.PARADA)

func _um_dia(semente: int) -> void:
	seed(semente)
	limpar()
	jogo = load("res://cenas/jogo.tscn").instantiate()
	jogo.raiz_dos_dados = RAIZ
	root.add_child(jogo)
	await quadros(5)
	var a: Agenda = jogo.agenda
	var u: Unidade = jogo.unidade
	var s: Sala = jogo.sala
	s.ir_para([Vector3(-6.4, 0, -4.4), Vector3(-9.5, 0, -8.8), Vector3(-3.2, 0, -12.6)][semente % 3]) # de dentro e de fora, quem chega vem andando
	jogo.usar_lugar("Saída")
	jogo._calar()
	for id: String in ["caio", "thiago", "geraldo", "camila"] if semente % 2 else ["livia", "davi", "arlindo"]: # criança, quem manca, quem para, quem anda devagar
		if not a.esperando().any(func(v: Dictionary) -> bool: return v.id == id):
			a.receber_ja(id, 1)
	await quadros(3)
	for i in 5000:
		if not _andando(u.esperando.values() + u._acompanhantes.values()):
			break
		await quadros()
	confere("dia %d: quem chegou está sentado (%d)" % [semente, u.esperando.size()], u.esperando.values().all(func(p: Pessoa) -> bool: return p.sentada >= 1.0))
	var n := 0
	for id: String in u.esperando.keys(): # todos saem das cadeiras para o consultório, e de lá para o balcão, a Central ou a rua
		var caso: Dictionary = Ficha.ler(Agenda.caminho(id))
		s.porta_aberta = true
		u.chamar(id)
		for i in 4000:
			if u.chegaram():
				break
			await quadros()
		if not u.chegaram():
			confere("%s chega ao consultório" % id, false)
		u.recolher()
		for v: Dictionary in a.visitas.filter(func(x: Dictionary) -> bool: return x.id == id):
			v.feita = true
		if n % 3:
			a.farmacia.receitar(id, ["Dipirona"])
		u.despedir(caso)
		if n % 3:
			var p: Pessoa = u.na_farmacia[id]
			for i in 3000:
				if not _andando([p, u._junto_no_balcao.get(id)].filter(func(q: Variant) -> bool: return q != null)):
					break
				await quadros()
			a.farmacia.receitas.clear()
			u.liberar(id, n % 3 == 2)
		await quadros(240)
		n += 1
	for i in 6000:
		if u.saindo.is_empty():
			break
		await quadros()
	await quadros(3600) # mais um minuto de rua
	jogo.queue_free()
	_antes.clear()
	await process_frame

func _rodar() -> void:
	for dia in DIAS:
		await _um_dia(dia + 1)
	confere("ninguém atravessa nada %s" % [erros], erros.is_empty())
	confere("houve gente passando por todas as portas %s" % [passou], passou.size() == 3 and passou.values().min() > 5)
	limpar()
	print("falhas: %d" % falhas)
	quit(1 if falhas else 0)
