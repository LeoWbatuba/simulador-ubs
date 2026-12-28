extends SceneTree
# Confere a TV, o controle e o bebedouro. Rodar com: godot --headless --path . --fixed-fps 60 -s testes/recepcao.gd [-- --fotos=pasta, numa tela de verdade]
const RAIZ := "user://teste_recepcao"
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
		await physics_frame
		await process_frame

func foto(nome: String) -> void:
	if fotos != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [fotos, nome])

func limpar() -> void:
	for a in DirAccess.get_files_at(RAIZ) if DirAccess.dir_exists_absolute(RAIZ) else PackedStringArray():
		DirAccess.remove_absolute(RAIZ + "/" + a)

func mirar(nome: String, de: Vector3) -> void:
	confere("dá para ficar perto: " + nome, jogo.unidade.livre(de))
	jogo.sala.ir_para(de)
	await quadros(2)
	jogo.sala.olhar_para(nome)
	await quadros(4)
	confere("a mira encontra " + nome, jogo.em_vista == nome)

func _rodar() -> void:
	limpar()
	jogo = load("res://cenas/jogo.tscn").instantiate()
	jogo.raiz_dos_dados = RAIZ
	root.add_child(jogo)
	await quadros()
	jogo.usar_lugar("Saída")
	jogo._calar()
	var j: Jornal = jogo.unidade.jornal
	var s: Sala = jogo.sala
	s.ir_para(Vector3(-4.6, 0, -6.2), Vector2(-88, 0))
	await quadros(20)
	await foto("1_das_cadeiras")
	s.ir_para(Vector3(-1.6, 0, -8.2), Vector2(-20, -4))
	await quadros(20)
	await foto("2_mural")
	await mirar("TV", Vector3(-0.2, 0, -5.1))
	await foto("3_tv")
	jogo.usar("TV")
	await quadros(8)
	confere("de perto, dá para ler o jornal", jogo.painel != null)
	await foto("4_jornal")
	jogo.painel.fechar()
	var antes: Array = j.noticia
	for i in 10:
		j.passar(1.0, true)
	confere("as notícias mudam", j.noticia != antes)
	for n: Array in j._pauta():
		confere("cabe na tela: " + n[0], n[0].length() <= 24 and n[1].length() <= 24 and ResourceLoader.exists("res://arte/icones/%s.png" % n[2]))
	await mirar("Controle", Vector3(-0.8, 0, -7.3))
	await foto("5_controle")
	jogo.usar("Controle")
	await quadros(30)
	confere("o controle desliga a TV", not j.ligada and j._imagem == 0.0)
	s.ir_para(Vector3(-2.4, 0, -5.6), Vector2(-88, 2))
	await quadros(20)
	await foto("6_desligada")
	jogo.usar("TV")
	confere("desligada, ela não abre", jogo.painel == null)
	jogo.usar("Controle")
	await quadros(30)
	confere("o controle liga de novo", j.ligada and j._imagem == 1.0)
	jogo._calar()
	await mirar("Bebedouro", Vector3(0.9, 0, -4.3))
	var b: Bebedouro = jogo.unidade.bebedouro
	var olhava := s.giro
	jogo.usar("Bebedouro")
	confere("bebendo, não se anda", b.bebendo and jogo._ocupado())
	var partes := {55: "7_enchendo", 105: "8_subindo", 150: "9_bebendo", 200: "a_fim"}
	for i in 280:
		await process_frame
		if partes.has(i):
			await foto(partes[i])
	confere("acaba, e volta a olhar para onde olhava", not b.bebendo and not b._copo.visible and s.giro.distance_to(olhava) < 0.1 and not jogo._ocupado())
	limpar()
	print("falhas: %d" % falhas)
	quit(1 if falhas else 0)
