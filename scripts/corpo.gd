class_name Corpo
extends RefCounted
# O corpo inteiro é desenho. Cada pessoa tem uma folha em arte/corpos, feita por ferramentas/corpos.py, com quadros de frente, de lado e de costas.

const QUADRO := Vector2i(144, 276)
const CHAO := 253 # linha do quadro em que a pessoa pisa
const SOBRA := 0.16 # o que se desenha abaixo dela: o pé que está à frente, visto de cima
const COLUNAS := 8
enum Linha {SENTADO, SENTADO_RESPIRA, EM_PE, EM_PE_RESPIRA, LEVANTA, LEVANTA_DE_COSTAS}
const SENTADO := {"frente": 0, "lado": 5, "costas": 6} # de frente há um quadro para cada expressão
const EM_PE := {"frente": 0, "lado": 1, "costas": 2}
const DESCANSA := {"frente": 3, "lado": 4, "costas": 5}
const OLHOS_FECHADOS := 6
const PISCA_EM_PE := 7 # fica na linha de quem está sentado
const EXPRESSAO := {"neutro": 0, "baixo": 2, "choro": 3, "sorriso": 4}
const PISCAR := 1
const JEITO := ["para", "passo", "bracos", "cotovelo", "tronco", "joelhos", "pende", "base", "oscila", "ceifa", "caido", "raspa"] # o que muda o desenho; os mesmos de corpos.py
const PARADA := {"frente": 0, "lado": 1, "costas": 2} # nas linhas próprias de um jeito; de lado, a 3 é a vista do outro lado, e as quatro seguintes são o mesmo com um movimento

static var _caminhadas := {}
static var _alturas := {}

static func folha(id: String, altura_relativa := 1.0) -> Sprite3D: # criança é o mesmo desenho, menor
	var s := Sprite3D.new()
	s.texture = load("res://arte/corpos/%s.png" % id)
	s.hframes = COLUNAS
	s.vframes = s.texture.get_height() / QUADRO.y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.pixel_size = Pessoa.ESCALA * altura_relativa
	s.offset.y = CHAO - QUADRO.y / 2.0 # a origem fica no chão
	return s

static func altura(id: String) -> float: # do chão ao alto da cabeça, em metros
	if not _alturas.has(id):
		var em_pe := (load("res://arte/corpos/%s.png" % id) as Texture2D).get_image().get_region(Rect2i(EM_PE.frente * QUADRO.x, Linha.EM_PE * QUADRO.y, QUADRO.x, QUADRO.y))
		_alturas[id] = (CHAO - em_pe.get_used_rect().position.y) * Pessoa.ESCALA
	return _alturas[id]

static func passo_de(jeito: Dictionary) -> float: # meio passo, em pontos do desenho; a mesma conta de corpos.py
	if jeito.has("passo"): # passo curto não é o mesmo que andar devagar
		return 38.0 * float(jeito.passo)
	return clampf(38.0 * (0.42 + 0.58 * float(jeito.get("vel", 1.0))), 16.0, 43.0)

static func desenho_de(jeito: Dictionary) -> Dictionary: # só o que muda o desenho
	var d := {}
	for c: String in JEITO:
		if jeito.get(c):
			d[c] = jeito[c]
	return d

static func caminhada(id: String, jeito: Dictionary) -> Dictionary: # a folha desenhada para este passo: {linha, volta, manca} e, em quem tem jeito próprio, {parada, pausa}
	if _caminhadas.is_empty():
		_caminhadas = JSON.parse_string(FileAccess.get_file_as_string("res://arte/corpos/corpos.json"))
	var passo := passo_de(jeito)
	var manca: float = jeito.get("manca", 0.0)
	var proprio := desenho_de(jeito)
	var melhor := {}
	var menor := INF
	for c: Dictionary in _caminhadas[id]:
		var d := absf(c.passo - passo) + absf(c.manca - manca) * 100.0 + (0.0 if c.get("jeito", {}) == proprio else 1000.0)
		if d < menor:
			menor = d
			melhor = c
	return melhor

# Quem tem tremor em repouso treme também sentado, com as mãos no colo: as linhas SENTADO repetidas com as mãos um ponto acima. Diz quantas linhas descer agora.
static func tremor(folha: Dictionary, jeito: Dictionary, vida: float) -> int:
	return int(folha.get("senta", 0)) if jeito.get("treme_mao", []) and fmod(vida, 0.22) < 0.11 else 0 # quase cinco vezes por segundo

# Põe o desenho virado para a câmera. Adiantar aproxima e encolhe na mesma medida: na tela fica igual, mas passa à frente da cadeira.
static func virar(s: Sprite3D, onde: Vector3, cam: Vector3, adianta := 0.0, tomba := 0.0) -> void:
	var olhar := (cam - onde) * Vector3(1, 0, 1)
	var perto := minf(1.0 - adianta / maxf(olhar.length(), 0.5), cam.y / (cam.y + SOBRA))
	s.global_transform = Transform3D(Basis(Vector3.UP, atan2(olhar.x, olhar.z)) * Basis(Vector3.BACK, tomba) * Basis.from_scale(Vector3.ONE * perto), cam + (onde - cam) * perto)

static func sombra(tamanho := Vector2(0.56, 0.36)) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = tamanho
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://arte/sombra.png")
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = m
	n.rotation_degrees.x = -90
	n.position.y = 0.012
	return n
