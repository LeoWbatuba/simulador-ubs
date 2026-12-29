class_name Garganta
extends RefCounted
# O que há na boca, na garganta e no nariz, o que você diz ter achado e a comparação entre os dois. Os desenhos vêm de ferramentas/garganta.py.
# Vale descrever. O nome só aparece na devolutiva, e garganta normal não encerra a pergunta.

const GARGANTA := "Garganta"
const NARIZ := "Garganta e nariz"
const BOCA := "Boca e pescoço"
const TODOS := [GARGANTA, NARIZ, BOCA] # cada pessoa tem um deles na lista
const LADOS := ["direita", "esquerda"]
const TAMPA := {1: 26.0, 2: 6.0, 3: -12.0, 4: -32.0} # quanto a língua desce em repouso, em pontos do desenho

const COR := {"rosada": ["Rosada", "rosada"], "vermelha": ["Vermelha", "vermelha"]}
const PALATO := {"liso": ["Liso", ""], "pontos": ["Pontos vermelhos", "pontos vermelhos no céu da boca"]}
const AMIGDALAS := {"pequenas": ["Pequenas", "amígdalas pequenas"], "inchadas": ["Inchadas", "amígdalas inchadas"]}
const PLACAS := {"nao": ["Não há", "sem placas"], "direita": ["Direita", "com placas à direita"], "esquerda": ["Esquerda", "com placas à esquerda"], "as_duas": ["Nas duas", "com placas dos dois lados"]}
const ABAULADO := {"nao": ["Nada", ""], "direita": ["À direita", "o lado direito está abaulado"], "esquerda": ["À esquerda", "o lado esquerdo está abaulado"]}
const UVULA := {"meio": ["No meio", "úvula no meio"], "direita": ["À direita", "úvula desviada para a direita"], "esquerda": ["À esquerda", "úvula desviada para a esquerda"]}
const BOCHECHAS := {"lisas": ["Sem feridas", "bochechas sem feridas"], "feridas": ["Com feridas", "úlceras rasas por dentro da bochecha"]}
const NARINAS := {"normal": ["Normal", "nariz sem alterações"], "palido": ["Pálido, inchado", "mucosa do nariz pálida e inchada"], "vermelho": ["Vermelho, pus", "mucosa do nariz vermelha, com secreção amarela"]}
const GERAL := {"abre_pouco": ["Abre pouco", "abre pouco a boca"], "seca": ["Seca", "boca seca"], "tampado": ["Língua tampa", "a língua tampa o fundo da garganta"]}

static func de(boca: Dictionary) -> Dictionary: # tudo o que há, com o normal já preenchido
	var b := {"cor": 0, "amigdalas": [1, 1], "placas": [0, 0], "abaulado": "", "uvula": 0, "ulceras": 0, "pontos": false, "abre": 0, "lingua": 2, "seca": false, "nariz": "normal", "corte": "", "fita": 0}
	b.merge(boca, true)
	for c: String in ["cor", "abre", "lingua", "uvula", "ulceras", "fita"]: # o arquivo guarda tudo com vírgula
		b[c] = int(b[c])
	return b

static func exame_de(lista: Array) -> String: # o que está na lista da pessoa
	for e: String in [NARIZ, GARGANTA, BOCA]:
		if e in lista:
			return e
	return GARGANTA

# ---------- o que você diz
static func normal() -> Dictionary:
	return {"cor": "rosada", "palato": "liso", "amigdalas": "pequenas", "placas": "nao", "abaulado": "nao", "uvula": "meio", "bochechas": "lisas", "nariz": "normal"}

static func pronta(d: Dictionary) -> bool:
	return d.keys().any(func(c: String) -> bool: return c != "geral" and c != "fita") or not d.get("geral", []).is_empty()

static func em_texto(d: Dictionary) -> String:
	var t := []
	for o: String in GERAL:
		if o in d.get("geral", []):
			t.append(GERAL[o][1])
	var fundo := []
	if d.has("cor"):
		fundo.append(COR[d.cor][1])
	if d.has("placas"):
		fundo.append(PLACAS[d.placas][1])
	if fundo:
		t.append(", ".join(fundo))
	for par: Array in [["palato", PALATO], ["amigdalas", AMIGDALAS], ["abaulado", ABAULADO], ["uvula", UVULA], ["bochechas", BOCHECHAS], ["nariz", NARINAS]]:
		if d.has(par[0]) and par[1][d[par[0]]][1]:
			t.append(par[1][d[par[0]]][1])
	if d.has("fita"):
		t.append("Pescoço de %d cm" % d.fita)
	return ". ".join(t.map(func(s: String) -> String: return Abdome._maiuscula(s))) + "."

# ---------- o que havia de fato
static func verdade(boca: Dictionary) -> Dictionary:
	var b := de(boca)
	var g := []
	if b.abre >= 2:
		g.append("abre_pouco")
	if b.seca:
		g.append("seca")
	if b.lingua >= 4:
		g.append("tampado")
	return {"cor": "vermelha" if b.cor >= 2 else "rosada", "palato": "pontos" if b.pontos else "liso", "amigdalas": "inchadas" if b.amigdalas.max() >= 3 else "pequenas",
		"placas": "as_duas" if b.placas[0] and b.placas[1] else "direita" if b.placas[0] else "esquerda" if b.placas[1] else "nao", "abaulado": b.abaulado if b.abaulado else "nao",
		"uvula": "meio" if absi(b.uvula) < 5 else "esquerda" if b.uvula > 0 else "direita", "bochechas": "feridas" if b.ulceras else "lisas", "nariz": b.nariz, "geral": g}

static func alteradas(boca: Dictionary) -> Array: # os campos em que há algo a dizer
	var v := verdade(boca)
	var n := normal()
	var l := n.keys().filter(func(c: String) -> bool: return v[c] != n[c])
	if v.geral:
		l.append("geral")
	return l

static func nome(v: Dictionary) -> String: # o que o conjunto sugere
	var t := []
	if v.abaulado != "nao":
		t.append("Um lado abaulado que empurra a úvula para o outro, com boca que mal abre, sugere abscesso ao lado da amígdala. Vai ao hospital hoje, para drenar.")
	elif v.placas != "nao":
		t.append("Placa ou amígdala inchada vale um ponto no escore de Centor e não separa bactéria de vírus: a mononucleose faz a mesma imagem. Contam também a febre, os caroços doloridos na frente e a falta de tosse.")
	elif v.cor == "vermelha" and v.bochechas == "lisas":
		t.append("Vermelha e sem placas é, quase sempre, de vírus. A conta do escore continua valendo.")
	if v.palato == "pontos":
		t.append("Pontos vermelhos no céu da boca aumentam a chance de mononucleose, e o estreptococo também os faz.")
	if v.bochechas == "feridas":
		t.append("Úlceras na boca com febre, manchas ou caroços pedem teste de HIV e de sífilis na mesma consulta.")
	if v.nariz == "palido":
		t.append("Mucosa pálida e inchada sugere rinite alérgica. Quem tem uma via alérgica costuma ter a outra: pergunte de chiado e de tosse à noite.")
	if "tampado" in v.geral:
		t.append("Com a boca aberta, sem \"aaah\", só o céu da boca aparece: é o grau 4 de Mallampati. Cada grau a mais aumenta a chance de apneia do sono, e o pescoço grosso soma.")
	if "seca" in v.geral:
		t.append("Boca seca: procure o remédio que seca antes de procurar a doença.")
	return " ".join(t)

static func corrigir(exame: String, d: Dictionary, boca: Dictionary) -> Dictionary: # {vale: 0 a 1, texto}
	var v := verdade(boca)
	var b := de(boca)
	var certo := []
	var t := []
	var vale := 1.0
	var sao := alteradas(boca)
	if d.has("cor"):
		if d.cor == v.cor or b.cor == 1:
			certo.append("a cor")
		else:
			vale -= 0.25
			t.append("A garganta estava %s. Compare o fundo com a parte de dentro do lábio, na mesma luz." % v.cor)
	if d.has("placas"):
		if d.placas == v.placas:
			certo.append("as placas" if v.placas != "nao" else "que não havia placas")
		elif v.placas == "nao":
			vale -= 0.45
			t.append("Não havia placas. Placa inventada vira antibiótico.")
		elif d.placas == "nao":
			vale -= 0.45
			t.append("Havia placas, %s. Baixe a língua até ver as duas amígdalas inteiras." % PLACAS[v.placas][1].trim_prefix("com placas "))
		else:
			vale -= 0.2
			t.append("As placas estavam %s. A direita da pessoa fica à sua esquerda." % PLACAS[v.placas][1].trim_prefix("com placas "))
	if d.has("amigdalas"):
		if d.amigdalas == v.amigdalas or b.amigdalas.max() == 2:
			certo.append("o tamanho das amígdalas")
		else:
			vale -= 0.2
			t.append("As amígdalas estavam %s." % ("inchadas, passando dos arcos" if v.amigdalas == "inchadas" else "do tamanho de sempre, atrás dos arcos"))
	for par: Array in [["abaulado", 0.45, "o lado abaulado", ABAULADO, "Não havia lado abaulado."], ["uvula", 0.25, "a úvula", UVULA, "A úvula estava no meio."], ["palato", 0.2, "o céu da boca", PALATO, "O céu da boca estava liso."], ["bochechas", 0.4, "as bochechas", BOCHECHAS, "Não havia feridas nas bochechas."], ["nariz", 0.45, "o nariz", NARINAS, "O nariz estava normal."]]:
		if not d.has(par[0]):
			continue
		if d[par[0]] == v[par[0]]:
			certo.append(par[2])
		else:
			vale -= par[1]
			t.append(par[4] if v[par[0]] == normal()[par[0]] else "Havia algo a ver: %s." % par[3][v[par[0]]][1])
	for o: String in GERAL:
		var tem: bool = o in v.geral
		var marcou: bool = o in d.get("geral", [])
		if tem and marcou:
			certo.append(GERAL[o][1])
		elif tem and not (o == "seca" and exame != BOCA):
			vale -= 0.2
			t.append("Faltou dizer: %s." % GERAL[o][1])
		elif marcou and not (o == "tampado" and b.lingua == 3):
			vale -= 0.25
			t.append({"abre_pouco": "A pessoa abria bem a boca.", "seca": "A boca não estava seca.", "tampado": "A língua não tampava o fundo."}[o])
	var falta := sao.filter(func(c: String) -> bool: return c != "geral" and not d.has(c) and not (c == "nariz" and exame != NARIZ))
	if falta:
		vale -= minf(0.3 * falta.size(), 0.6)
		var onde := {"cor": "a cor da garganta", "placas": "as amígdalas, que tinham placas", "amigdalas": "o tamanho das amígdalas", "abaulado": "um lado abaulado", "uvula": "a úvula", "palato": "o céu da boca", "bochechas": "o lado de dentro das bochechas", "nariz": "o nariz"}
		t.append("Faltou descrever: %s." % ", ".join(falta.map(func(c: String) -> String: return onde[c])))
	if certo:
		t.push_front("Você acertou: %s." % ", ".join(certo))
	var o_nome := nome(v)
	if o_nome:
		t.append(o_nome)
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}
