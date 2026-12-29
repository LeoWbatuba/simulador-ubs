class_name Marcha
extends RefCounted
# Como a pessoa anda, o que você diz ter visto e a comparação entre os dois. O jeito é o campo "andar" do caso, o mesmo que move o corpo pela UBS.
# Vale descrever. O nome só aparece na devolutiva. O texto de quem descreve certo é o mesmo que gerador/marcha.py escreve no caso.

const MARCHA := "Marcha"
const LADOS := ["direita", "esquerda"]
const MASCULINO := {"direita": "direito", "esquerda": "esquerdo"}
const LEVANTAR := {"facil": ["Fácil", ""], "devagar": ["Devagar", "levanta-se devagar"], "tonteia": ["Sente tontura", "sente tontura ao se levantar"]}
const PASSO := {"normal": ["Firme", "passo firme"], "lento": ["Lento", "passo lento"], "curto": ["Curto", "passos curtos"], "desigual": ["Desigual", "passos desiguais"]}
const APOIO := {"igual": ["Igual", ""], "direita": ["Foge da direita", "apoia pouco a perna direita"], "esquerda": ["Foge da esquerda", "apoia pouco a perna esquerda"]}
const BASE := {"normal": ["Pés próximos", ""], "larga": ["Pés afastados", "com os pés afastados"]}
const TRONCO := {"reto": ["Reto", ""], "frente": ["À frente", "com o tronco inclinado para a frente"], "lado": ["Cai de lado", "com o tronco que cai para o lado ao apoiar"], "balanca": ["Oscila", "com o tronco que oscila"]}
const BRACO := {"balanca": ["Balança", ""], "parado": ["Parado", "o braço %s não balança"], "dobrado": ["Dobrado", "o braço %s fica dobrado junto ao corpo"]}
const PE := {"normal": ["Normal", ""], "raspa": ["Raspa", ""], "arco": ["Faz arco", ""], "ponta": ["Cai a ponta", ""]}
const VIRADA := {"facil": ["Fácil", "vira sem dificuldade"], "bloco": ["Em bloco, com muitos passos", "vira em bloco, com muitos passos"]}
const CAMINHO := {"hesita": ["Hesita", "custa a dar o primeiro passo"], "trava": ["Trava na porta", "trava ao passar pela porta"], "corre": ["Acelera no fim", "no fim, os passos encurtam e aceleram"]}
const PAUSA := {"nao": ["Não para", ""], "em_pe": ["Em pé", "em duas quadras, para em pé, com a mão na perna, e segue"], "curvada": ["Curva-se", "em duas quadras, para, curva-se e segue"], "sem_ar": ["Falta o ar", "para no caminho, sem ar"]}
const CAMPOS := {"levantar": LEVANTAR, "passo": PASSO, "apoio": APOIO, "base": BASE, "tronco": TRONCO, "braco_direita": BRACO, "braco_esquerda": BRACO, "pe_direita": PE, "pe_esquerda": PE, "virada": VIRADA, "pausa": PAUSA}

# ---------- o que há, a partir do jeito de andar
static func verdade(a: Dictionary) -> Dictionary: # a mesma leitura de gerador/marcha.py
	var um := "esquerda" if a.get("doente", "") == "esquerda" else "direita" # a perna que o desenho trata como doente
	var outro := "direita" if um == "esquerda" else "esquerda"
	var b: Array = a.get("bracos", [1, 1])
	var c: Array = a.get("cotovelo", [0, 0])
	var r: Array = a.get("raspa", [0, 0])
	var v := {"levantar": "tonteia" if a.get("tonteia", 0) > 0 else "devagar" if a.get("levanta", 0.6) >= 1.2 else "facil",
		"passo": "desigual" if a.get("varia") else "curto" if a.get("passo", 1) < 0.65 else "lento" if a.get("vel", 1) < 0.78 else "normal",
		"apoio": um if a.get("manca", 0) >= 0.4 else "igual", "base": "larga" if a.get("base", 0) >= 5 else "normal",
		"tronco": "frente" if a.get("tronco", 0) >= 6 else "lado" if a.get("pende", 0) >= 2 else "balanca" if a.get("oscila") or a.get("bambeia") else "reto",
		"virada": "bloco" if a.get("vira", 0) >= 4 else "facil",
		"pausa": "nao" if not a.get("folego") else {"perna": "em_pe", "curvada": "curvada"}.get(a.get("para", ""), "sem_ar"), "caminho": []}
	for k in 2:
		var l: String = [um, outro][k]
		v["braco_" + l] = "dobrado" if c[k] > 60 else "parado" if b[k] < 0.35 else "balanca"
		v["pe_" + l] = "arco" if k == 0 and a.get("ceifa") else "ponta" if k == 0 and a.get("caido") else "raspa" if r[k] >= 0.6 else "normal"
	if a.get("hesita", 0) >= 0.5:
		v.caminho.append("hesita")
	if a.get("trava", 0) > 0:
		v.caminho.append("trava")
	if a.get("muda") and a.get("muda_em", "fim") == "fim":
		v.caminho.append("corre")
	return v

static func tambem(campo: String, a: Dictionary) -> Array: # o que fica no limite e vale igual
	var s := []
	match campo:
		"levantar":
			if a.get("levanta", 0.6) >= 0.9:
				s = ["facil", "devagar"]
		"passo":
			if a.get("vel", 1) < 0.9:
				s = ["lento"]
			if a.get("vel", 1) >= 0.68 and a.get("passo", 1) >= 0.65:
				s.append("normal")
			if a.get("passo", 1) < 0.85:
				s.append("curto")
		"apoio":
			if a.get("manca", 0) > 0.0 and a.get("manca", 0) < 0.6:
				s = ["igual", verdade(a.merged({"manca": 1}, true)).apoio]
		"tronco":
			if a.get("manca", 0) >= 0.5:
				s = ["reto", "lado"]
			elif a.get("tronco", 0) > 2 and a.get("tronco", 0) < 10:
				s = ["reto", "frente"]
			elif a.get("folego"):
				s = ["frente"]
		"virada":
			if a.get("vira", 0) in [2, 3, 4]:
				s = ["facil", "bloco"]
	if campo.begins_with("pe_") and a.has("raspa"):
		s = ["raspa"] if a.raspa.max() < 0.6 else []
	return s

# ---------- o que você diz
static func normal() -> Dictionary:
	return {"levantar": "facil", "passo": "normal", "apoio": "igual", "base": "normal", "tronco": "reto", "braco_direita": "balanca", "braco_esquerda": "balanca", "pe_direita": "normal", "pe_esquerda": "normal", "virada": "facil", "pausa": "nao"}

static func pronta(d: Dictionary) -> bool:
	return d.keys().any(func(c: String) -> bool: return c != "caminho") or not d.get("caminho", []).is_empty()

static func em_texto(d: Dictionary) -> String:
	var f := []
	if d.get("levantar", "facil") != "facil":
		f.append(LEVANTAR[d.levantar][1])
	var p := []
	for par: Array in [["passo", PASSO], ["base", BASE], ["tronco", TRONCO]]:
		if d.has(par[0]) and par[1][d[par[0]]][1]:
			p.append(par[1][d[par[0]]][1])
	if p:
		f.append(", ".join(p))
	if d.get("apoio", "igual") != "igual":
		f.append(APOIO[d.apoio][1])
	if d.get("braco_direita", "") == "balanca" and d.get("braco_esquerda", "") == "balanca":
		f.append("os braços balançam dos dois lados")
	elif d.get("braco_direita", "") == "parado" and d.get("braco_esquerda", "") == "parado":
		f.append("os dois braços quase não balançam")
	else:
		for l: String in LADOS:
			if d.get("braco_" + l, "balanca") != "balanca":
				f.append(BRACO[d["braco_" + l]][1] % MASCULINO[l])
	if d.get("pe_direita", "") == "raspa" and d.get("pe_esquerda", "") == "raspa":
		f.append("os pés raspam o chão")
	else:
		for l: String in LADOS:
			match d.get("pe_" + l, "normal"):
				"raspa": f.append("o pé %s raspa o chão" % MASCULINO[l])
				"arco": f.append("a perna %s faz um arco por fora" % l)
				"ponta": f.append("a ponta do pé %s cai, e o joelho sobe" % MASCULINO[l])
	for c: String in CAMINHO:
		if c in d.get("caminho", []):
			f.append(CAMINHO[c][1])
	if d.has("virada"):
		f.append(VIRADA[d.virada][1])
	if d.get("pausa", "nao") != "nao":
		f.append(PAUSA[d.pausa][1])
	return ". ".join(f.map(func(s: String) -> String: return Abdome._maiuscula(s))) + "."

# ---------- comparar
static func alteradas(a: Dictionary) -> Array:
	var v := verdade(a)
	var n := normal()
	var l := n.keys().filter(func(c: String) -> bool: return v[c] != n[c] and n[c] not in tambem(c, a))
	if v.caminho:
		l.append("caminho")
	return l

static func nome(a: Dictionary) -> String: # o que o conjunto sugere
	var v := verdade(a)
	var parados := LADOS.filter(func(l: String) -> bool: return v["braco_" + l] == "parado")
	var t := []
	if v.passo == "curto" and parados.size() == 2:
		t.append("Passo curto, tronco à frente e os dois braços parados formam o parkinsonismo. Igual dos dois lados, pergunte primeiro pelos remédios que bloqueiam a dopamina.")
	elif parados.size() == 1:
		t.append("Um braço que não balança, com passo curto, sugere doença de Parkinson. Começar de um lado só pesa a favor. O diagnóstico é clínico.")
	if v.values().has("arco"):
		t.append("A perna esticada que faz um arco, com o braço dobrado do mesmo lado, é a marcha ceifante: lesão no cérebro do lado oposto. Se é nova, é urgência.")
	if v.values().has("ponta"):
		t.append("A ponta que cai e o joelho que sobe formam a marcha escarvante: falta força para levantar o pé. Pense no nervo fibular e na raiz L5.")
	if v.base == "larga":
		t.append("Pés afastados e passos desiguais formam a marcha atáxica. Pense no cerebelo, no álcool, em remédios e na perda de sensibilidade dos pés.")
	if v.apoio != "igual":
		t.append("Apoiar pouco uma perna é a marcha de quem foge da dor. Examine a perna %s, do quadril ao pé." % v.apoio)
	match v.pausa:
		"em_pe": t.append("Parar sempre na mesma distância e melhorar em pé sugere claudicação arterial. Sinta os pulsos dos pés e meça o índice tornozelo-braço.")
		"curvada": t.append("Precisar curvar-se ou sentar para melhorar sugere claudicação neurogênica, por canal lombar estreito. Os pulsos estarão normais.")
		"sem_ar": t.append("Parou por falta de ar. Procure a causa no coração, no pulmão e no sangue.")
	if v.levantar == "tonteia":
		t.append("Tontura ao se levantar pede a pressão deitado e em pé, e uma olhada na lista de remédios.")
	return " ".join(t)

static func corrigir(d: Dictionary, a: Dictionary) -> Dictionary: # {vale: 0 a 1, texto}
	const ONDE := {"levantar": "como se levanta", "passo": "o passo", "apoio": "o apoio das pernas", "base": "a distância entre os pés", "tronco": "o tronco", "braco_direita": "o braço direito", "braco_esquerda": "o braço esquerdo", "pe_direita": "o pé direito", "pe_esquerda": "o pé esquerdo", "virada": "a virada", "pausa": "a parada", "caminho": "o que acontece no caminho"}
	var v := verdade(a)
	var n := normal()
	var certo := []
	var t := []
	var vale := 1.0
	for c: String in CAMPOS:
		if not d.has(c):
			continue
		if d[c] == v[c] or d[c] in tambem(c, a):
			if d[c] != n[c]:
				certo.append(ONDE[c])
		else:
			vale -= 0.25 if v[c] == n[c] else 0.3
			var havia: String = em_texto({c: v[c]}).trim_suffix(".").to_lower() if v[c] != n[c] else ""
			t.append("Reveja %s: %s." % [ONDE[c], havia] if havia else "Reveja %s: não havia alteração." % ONDE[c])
	for c: String in CAMINHO:
		var marcou: bool = c in d.get("caminho", [])
		if marcou and c in v.caminho:
			certo.append({"hesita": "a hesitação", "trava": "o travamento na porta", "corre": "a corrida no fim"}[c])
		elif marcou:
			vale -= 0.25
			t.append("Não aconteceu: %s." % CAMINHO[c][1])
		elif c in v.caminho:
			vale -= 0.12
			t.append("Faltou ver: %s." % CAMINHO[c][1])
	var falta := alteradas(a).filter(func(c: String) -> bool: return c != "caminho" and not d.has(c))
	if falta:
		vale -= minf(0.2 * falta.size(), 0.6)
		t.append("Faltou descrever: %s." % ", ".join(falta.map(func(c: String) -> String: return ONDE[c])))
	if certo:
		t.push_front("Você acertou: %s." % ", ".join(certo))
	elif t.is_empty():
		t.append("A descrição confere.")
	var o_nome := nome(a)
	if o_nome:
		t.append(o_nome)
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}
