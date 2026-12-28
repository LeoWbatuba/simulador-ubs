class_name Farmacia
extends RefCounted
# A farmácia da UBS: o que há na prateleira, o que foi pedido à Farmácia Central e quem espera remédio no balcão.
# Uma caixa é um mês de tratamento. Tudo é salvo dentro da agenda.

static var dados: Dictionary = Ficha.ler("res://dados/farmacia.json")

const SACOLA := 20 # caixas que dá para carregar
const ENTREGA := 30 # caixas que vêm em cada entrega pedida por telefone
const ENTREGUE := "entregue"
const CENTRAL := "central" # a pessoa vai comprar na Farmácia Central

var estoque := {} # remédio: caixas
var pedidos: Array = [] # [{remedio, caixas, chega}]
var receitas: Array = [] # quem espera no balcão: [{id, itens: {remedio: "", ENTREGUE ou CENTRAL}}]
var sacola := {} # remédio: caixas que o jogador carrega

func _init() -> void:
	for r: String in dados.estoque:
		estoque[r] = int(dados.estoque[r].tem)

static func do_sus(r: String) -> bool: # o que o SUS entrega na UBS; o componente especializado fica de fora
	return dados.itens.has(r)

static func descricao(r: String) -> String:
	return dados.itens.get(r, dados.fora.get(r, ""))

static func cabe(r: String) -> int:
	return int(dados.estoque[r].cabe)

func tem(r: String) -> int:
	return int(estoque.get(r, 0))

func situacao(r: String) -> String:
	return "não vem à UBS" if not do_sus(r) else "em falta" if tem(r) == 0 else "1 caixa" if tem(r) == 1 else "%d caixas" % tem(r)

func faltas() -> Array:
	return estoque.keys().filter(func(r: String) -> bool: return tem(r) == 0)

func na_entrega(hoje: String) -> int: # caixas já pedidas para a próxima entrega
	var dia := _entrega(hoje)
	return pedidos.reduce(func(s: int, p: Dictionary) -> int: return s + (int(p.caixas) if p.chega == dia else 0), 0)

func a_caminho(r: String) -> int:
	return pedidos.reduce(func(s: int, p: Dictionary) -> int: return s + (int(p.caixas) if p.remedio == r else 0), 0)

# ---------- pedir por telefone: chega sozinho no próximo dia útil
func pode_pedir(r: String, caixas: int, hoje: String) -> int:
	return maxi(mini(caixas, mini(ENTREGA - na_entrega(hoje), cabe(r) - tem(r) - a_caminho(r) - levo(r))), 0)

func pedir(r: String, caixas: int, hoje: String) -> int:
	caixas = pode_pedir(r, caixas, hoje)
	if caixas == 0:
		return 0
	var dia := _entrega(hoje)
	for p: Dictionary in pedidos:
		if p.remedio == r and p.chega == dia:
			p.caixas = int(p.caixas) + caixas
			return caixas
	pedidos.append({"remedio": r, "caixas": caixas, "chega": dia})
	return caixas

static func _entrega(hoje: String) -> String:
	return Agenda.util(Agenda.somar(hoje, 1))

# ---------- a sacola: pega na Farmácia Central, guarda na prateleira da UBS
func levo(r: String) -> int:
	return int(sacola.get(r, 0))

func na_sacola() -> int:
	return sacola.values().reduce(func(s: int, n: int) -> int: return s + n, 0)

func pegar(r: String, caixas: int) -> int:
	caixas = clampi(caixas, 0, SACOLA - na_sacola())
	if caixas > 0:
		sacola[r] = levo(r) + caixas
	return caixas

func devolver(r: String) -> void:
	sacola.erase(r)

func pegar_o_que_falta() -> int: # primeiro o que alguém espera, depois o que está mais vazio
	var antes := na_sacola()
	for x: Dictionary in receitas:
		for r: String in x.itens:
			if x.itens[r] == "" and do_sus(r) and tem(r) + levo(r) == 0:
				pegar(r, 5)
	for r: String in por_falta():
		if tem(r) * 4 <= cabe(r) and levo(r) == 0 and a_caminho(r) == 0:
			pegar(r, 5)
	return na_sacola() - antes

func por_falta() -> Array: # o que está acabando vem primeiro
	var nomes := estoque.keys()
	nomes.sort_custom(func(a: String, b: String) -> bool:
		var x := tem(a) / float(cabe(a))
		var y := tem(b) / float(cabe(b))
		return x < y or (x == y and a < b))
	return nomes

func guardar_remedio(r: String) -> int: # o que não cabe continua na sacola
	var n := mini(levo(r), cabe(r) - tem(r))
	estoque[r] = tem(r) + n
	sacola[r] = levo(r) - n
	if sacola[r] == 0:
		sacola.erase(r)
	return n

func guardar_tudo() -> int:
	return sacola.keys().reduce(func(s: int, r: String) -> int: return s + guardar_remedio(r), 0)

# ---------- o que fazer agora
func proximo() -> Array: # [ação, remédio, quem espera]
	for x: Dictionary in receitas:
		for r: String in x.itens:
			if x.itens[r] == "" and tem(r) + levo(r) > 0:
				return ["entregar", r, x.id]
	for r: String in sacola:
		if tem(r) < cabe(r):
			return ["guardar", r, ""]
	for x: Dictionary in receitas:
		for r: String in x.itens:
			if x.itens[r] == "":
				return ["faltou" if do_sus(r) else "mandar", r, x.id]
	for r: String in faltas():
		if a_caminho(r) == 0:
			return ["repor", r, ""]
	return ["", "", ""]

# ---------- balcão
func receitar(id: String, remedios: Array) -> void:
	receitas = receitas.filter(func(x: Dictionary) -> bool: return x.id != id)
	var itens := {}
	for r: String in remedios:
		if r in dados.na_hora: # você mesmo aplica no consultório: sai da prateleira, e a pessoa não vai buscar
			estoque[r] = maxi(tem(r) - 1, 0)
		elif descricao(r) != "":
			itens[r] = ""
	if itens:
		receitas.append({"id": id, "itens": itens})

func receita_de(id: String) -> Dictionary:
	for x: Dictionary in receitas:
		if x.id == id:
			return x
	return {}

func entregar(id: String, r: String) -> bool:
	var x := receita_de(id)
	if x.is_empty() or x.itens.get(r, "?") != "" or tem(r) + levo(r) == 0:
		return false
	if tem(r) > 0:
		estoque[r] = tem(r) - 1
	else: # direto da sacola
		sacola[r] = levo(r) - 1
		if sacola[r] == 0:
			sacola.erase(r)
	x.itens[r] = ENTREGUE
	return true

func enviar(id: String, r: String) -> bool:
	var x := receita_de(id)
	if x.is_empty() or x.itens.get(r, "?") != "":
		return false
	x.itens[r] = CENTRAL
	return true

func concluir(id: String) -> String: # "" se ainda falta decidir algo; senão, para onde a pessoa vai
	var x := receita_de(id)
	if x.is_empty() or "" in x.itens.values():
		return ""
	receitas.erase(x)
	return CENTRAL if CENTRAL in x.itens.values() else ENTREGUE

# ---------- os dias
func fechar_dia(hoje: String) -> int: # o resto do bairro também leva remédio; devolve quantos foram embora sem ser atendidos
	for r: String in estoque:
		var media: float = dados.estoque[r].saida
		var acaso := posmod(hash(r + hoje), 1000) / 1000.0 # não mexe no sorteio da agenda
		estoque[r] = maxi(tem(r) - int(media * 2.0 * acaso + 0.5), 0)
	var sem_nada := receitas.size()
	receitas = []
	return sem_nada

func receber(hoje: String) -> void: # o que foi pedido e já chegou
	for p: Dictionary in pedidos.filter(func(x: Dictionary) -> bool: return x.chega <= hoje):
		var n := mini(int(p.caixas), cabe(p.remedio) - tem(p.remedio))
		estoque[p.remedio] = tem(p.remedio) + n
		p.caixas = int(p.caixas) - n
		if p.caixas == 0: # o que não coube espera o dia seguinte
			pedidos.erase(p)

func guardar() -> Dictionary:
	return {"estoque": estoque, "pedidos": pedidos, "receitas": receitas, "sacola": sacola}

func carregar(d: Dictionary) -> void: # um jogo de antes da farmácia começa com o estoque inicial
	for r: String in d.get("estoque", {}):
		if estoque.has(r):
			estoque[r] = int(d.estoque[r])
	pedidos = d.get("pedidos", []).filter(func(p: Dictionary) -> bool: return estoque.has(p.remedio))
	receitas = d.get("receitas", [])
	for r: String in d.get("sacola", {}):
		if estoque.has(r):
			sacola[r] = int(d.sacola[r])
