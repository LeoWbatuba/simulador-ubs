extends SceneTree
# Confere a rua: a porta, o trânsito e as calçadas. Rodar com: godot --headless --path . --fixed-fps 60 -s testes/rua.gd
const RAIZ := "user://teste_rua"
var jogo: Node2D
var falhas := 0

func _initialize() -> void:
	_rodar()

func confere(nome: String, ok: bool) -> void:
	print(("ok     " if ok else "FALHOU ") + nome)
	if not ok:
		falhas += 1

func quadros(n := 1) -> void:
	for i in n:
		await process_frame

func andar_ate(z: float, giro: float, limite := 1500) -> void: # em linha reta, como quem segura W
	jogo.sala.giro.x = giro
	var rumo := signf(z - jogo.sala.lugar.z)
	while (z - jogo.sala.lugar.z) * rumo > 0.0 and limite > 0:
		jogo.sala.andar(Vector2(0, -1), 1 / 60.0)
		limite -= 1
		await process_frame

func _rodar() -> void:
	seed(5)
	if DirAccess.dir_exists_absolute(RAIZ): # sobra de um teste interrompido
		for a in DirAccess.get_files_at(RAIZ):
			DirAccess.remove_absolute(RAIZ + "/" + a)
	jogo = load("res://cenas/jogo.tscn").instantiate()
	jogo.raiz_dos_dados = RAIZ
	root.add_child(jogo)
	await quadros(5)
	var s: Sala = jogo.sala
	var r: Rua = jogo.unidade.rua
	await andar_ate(-12.3, 0.0)
	confere("dá para sair com a UBS fechada", s.lugar.z < -12.2)
	jogo.usar_lugar("Saída")
	await quadros(3)
	var chega: Pessoa = jogo.unidade.esperando.values()[0]
	confere("quem chega vem pela calçada", chega.position.z < Rua.FACHADA)
	await andar_ate(-22.8, 0.0)
	confere("dá para atravessar a rua", s.lugar.z < -22.7)
	for nome: String in ["Hospital Municipal", "Padaria"]:
		s.ir_para(Vector3(s.objetos[nome].area.position.x, 0, -21.2))
		s.olhar_para(nome)
		await quadros(3)
		await physics_frame
		await physics_frame
		confere("a mira encontra " + nome, s.alvo() == nome)
	s.ir_para(Vector3(FarmaciaCentral.PORTA, 0, -22.5))
	await andar_ate(-26.2, 0.0)
	confere("dá para entrar na Farmácia Central", s.lugar.z < -26.1)
	s.olhar_para("Farmácia Central")
	await quadros(3)
	await physics_frame
	await physics_frame
	confere("a mira encontra o balcão da Central", s.alvo() == "Farmácia Central")
	await andar_ate(-29.0, 0.0, 120)
	confere("o balcão da Central segura", s.lugar.z > FarmaciaCentral.BALCAO.end.y)
	s.ir_para(Vector3(20, 0, -12.5), Vector2(-90, 0))
	for i in 200:
		s.andar(Vector2(0, -1), 1 / 60.0)
	confere("o tapume segura", s.lugar.x < Rua.ANDA_ATE)
	# parado no meio da pista, fora da faixa: os carros param
	s.ir_para(Vector3(6, 0, -15.65))
	var perto := INF
	var atropelos := 0
	var batidas := 0
	var passou := {}
	var atravessou := 0
	for i in 9000:
		if i == 1200:
			confere("carro para na frente do médico", r.carros.any(func(c: Rua.Carro) -> bool: return c.mao == 0 and c.vel < 0.05 and absf(c.position.x - 6.0) < 6.0))
			s.ir_para(Vector3(-6, 0, -12.0))
		for c: Rua.Carro in r.carros:
			var meu := Rect2(c.position.x - c.meio, c.position.z - 0.85, c.meio * 2.0, 1.7)
			if i < 1200:
				perto = minf(perto, 0.0 if meu.has_point(Vector2(s.lugar.x, s.lugar.z)) else 1.0)
			if c.position.x * Rua.MAOS[c.mao][1] < -60.0:
				passou[[c.get_instance_id(), i / 3000]] = true
			for o: Rua.Carro in r.carros:
				if o != c and o.mao == c.mao and absf(o.position.x - c.position.x) < o.meio + c.meio:
					batidas += 1
			for p: Pessoa in r.pedestres:
				if p.visible and meu.has_point(Vector2(p.position.x, p.position.z)):
					atropelos += 1
		for p: Pessoa in r.pedestres:
			if p.visible and r.altura(p.position) < 0.0:
				atravessou += 1
		await process_frame
	confere("nenhum carro passa por cima do médico", perto > 0.0)
	confere("ninguém é atropelado (%d)" % atropelos, atropelos == 0)
	confere("os carros não batem (%d)" % batidas, batidas == 0)
	confere("o trânsito continua andando", passou.size() >= 9)
	confere("tem gente atravessando na faixa", atravessou > 0)
	confere("quem chegou está sentado", is_instance_valid(chega) and chega.sentada >= 1.0)
	await andar_ate(-12.3, 0.0)
	s.ir_para(Vector3(-3.2, 0, -12.3))
	await andar_ate(-9.0, 180.0)
	confere("dá para voltar para dentro", s.lugar.z > -9.1 and is_equal_approx(s.lugar.y, Sala.EM_PE))
	for a in DirAccess.get_files_at(RAIZ):
		DirAccess.remove_absolute(RAIZ + "/" + a)
	print("falhas: %d" % falhas)
	quit(1 if falhas else 0)
