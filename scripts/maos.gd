class_name Maos
extends RefCounted
# O tremor que se vê nas mãos, o que você diz ter achado e a comparação entre os dois. Os desenhos vêm de ferramentas/maos.py.
# Vale descrever: quando treme, como e de que lado. O nome só aparece na devolutiva.

const MAOS := "Mãos"
const LADOS := ["direita", "esquerda"]
const ESTENDIDAS := {"nao": ["Firme", "sem tremor"], "fino": ["Treme fino", "tremor fino"], "grosso": ["Treme grosso", "tremor grosso"]} # no botão, na frase
const COLO := {"nao": ["Quieta", "quieta"], "treme": ["Treme", "treme"]}
const ALVO := {"nao": ["Firme", "firme"], "igual": ["No caminho todo", "treme do começo ao fim"], "piora": ["Só na chegada", "treme mais perto dele"]}

static func de(r: Dictionary, lado: String) -> Dictionary:
	return {"estendidas": 0, "colo": 0, "alvo": "nao"}.merged(r.get(lado, {}), true)

# ---------- o que você diz
static func vazia() -> Dictionary:
	return {"direita": {}, "esquerda": {}}

static func normal() -> Dictionary:
	return {"direita": {"estendidas": "nao"}, "esquerda": {"estendidas": "nao"}}

static func pronta(d: Dictionary) -> bool:
	return LADOS.all(func(l: String) -> bool: return d[l].has("estendidas"))

static func alterada(d: Dictionary) -> bool:
	return d.get("umidas", false) or LADOS.any(func(l: String) -> bool: return ["estendidas", "colo", "alvo"].any(func(c: String) -> bool: return d[l].get(c, "nao") != "nao"))

static func _onde(a: bool, b: bool) -> String:
	return "dos dois lados" if a and b else "à direita" if a else "à esquerda"

static func em_texto(d: Dictionary) -> String:
	var a: Dictionary = d.direita
	var b: Dictionary = d.esquerda
	var x: String = ESTENDIDAS[a.estendidas][1]
	var y: String = ESTENDIDAS[b.estendidas][1]
	var t := []
	if x == y:
		t.append("Estendidas, " + x + ("" if a.estendidas == "nao" else " dos dois lados"))
	elif "nao" in [a.estendidas, b.estendidas]:
		t.append("Estendidas, %s %s" % [y if a.estendidas == "nao" else x, _onde(a.estendidas != "nao", b.estendidas != "nao")])
	else:
		t.append("Estendidas, %s à direita e %s à esquerda" % [x, b.estendidas])
	if a.has("colo") and b.has("colo"):
		var treme_a: bool = a.colo == "treme"
		var treme_b: bool = b.colo == "treme"
		t.append("Paradas no colo, tremem " + _onde(treme_a, treme_b) if treme_a or treme_b else "Quietas no colo")
	if a.has("alvo") and b.has("alvo"):
		for q: Array in [["igual", "Ao tocar o meu dedo, treme do começo ao fim "], ["piora", "Ao tocar o meu dedo, treme mais perto dele "]]:
			if q[0] in [a.alvo, b.alvo]:
				t.append(q[1] + _onde(a.alvo == q[0], b.alvo == q[0]))
		if a.alvo == "nao" and b.alvo == "nao":
			t.append("Tocam o meu dedo sem tremer")
	if d.get("umidas", false):
		t.append("Palmas molhadas")
	return ". ".join(t) + "."

# ---------- o que havia de fato
static func verdade(r: Dictionary) -> Dictionary:
	var v := {"umidas": r.get("umidas", false)}
	for l: String in LADOS:
		var p := de(r, l)
		v[l] = {"estendidas": ["nao", "fino", "fino", "grosso"][int(p.estendidas)], "colo": "treme" if p.colo else "nao", "alvo": p.alvo}
	return v

static func essencial(r: Dictionary) -> Dictionary: # como quem descreve bem e só diz o que muda
	var v := verdade(r)
	for c: String in ["colo", "alvo"]:
		if v.direita[c] == "nao" and v.esquerda[c] == "nao":
			v.direita.erase(c)
			v.esquerda.erase(c)
	return v

static func nome(v: Dictionary) -> String: # o que o conjunto sugere
	var tem := func(campo: String, valor: String) -> int: return LADOS.filter(func(l: String) -> bool: return v[l][campo] == valor).size()
	var t := []
	if tem.call("colo", "treme") > 0:
		t.append("Tremer parado e melhorar no uso é o tremor de repouso. Lento e de um lado só, faz pensar em doença de Parkinson; igual dos dois lados, procure antes um remédio.")
	if tem.call("alvo", "piora") > 0:
		t.append("Tremer mais na chegada é o tremor de intenção, do cerebelo.")
	elif tem.call("alvo", "igual") > 0:
		t.append("Tremer no uso, do começo ao fim, dos dois lados e sem lentidão, é o desenho do tremor essencial.")
	elif tem.call("estendidas", "fino") + tem.call("estendidas", "grosso") > 0:
		t.append("Tremor fino e rápido nas mãos estendidas é o de todo mundo, aumentado: ansiedade, café, bombinha, tireoide acelerada, bebida ou remédio que faltou. A história escolhe.")
	if v.umidas:
		t.append("Palma molhada junto com tremor fala de adrenalina alta. Molhada e fria, sem tremor, pode ser medo, dor ou pressão que está caindo.")
	return " ".join(t)

static func corrigir(d: Dictionary, r: Dictionary) -> Dictionary: # {vale: 0 a 1, texto}
	var v := verdade(r)
	var ha := alterada(v)
	var t := []
	var vale := 1.0
	if not ha and not alterada(d):
		return {"vale": 1.0, "texto": "Mãos firmes, e você disse isso."}
	if ha and not alterada(d):
		return {"vale": 0.3 if ["direita", "esquerda"].any(func(l: String) -> bool: return v[l].values().any(func(x: String) -> bool: return x != "nao")) else 0.8, "texto": "Havia algo a encontrar: %s %s" % [em_texto(essencial(r)).to_lower(), nome(v)]}
	for l: String in LADOS:
		var lado: String = "direita" if l == "direita" else "esquerda"
		var disse: String = d[l].get("estendidas", "nao")
		var era: String = v[l].estendidas
		if disse != era:
			vale -= 0.1 if "nao" not in [disse, era] else 0.25
			t.append("Estendida, a mão %s estava com %s, e você disse %s." % [lado, ESTENDIDAS[era][1], ESTENDIDAS[disse][1]] if era != "nao" else "Estendida, a mão %s estava firme, e você disse %s." % [lado, ESTENDIDAS[disse][1]])
		for c: Array in [["colo", COLO, "Parada no colo, a mão %s %s%s."], ["alvo", ALVO, "Ao tocar o seu dedo, a mão %s %s%s."]]:
			var falou: String = d[l].get(c[0], "")
			var havia: String = v[l][c[0]]
			if falou == havia or falou == "" and havia == "nao":
				continue
			if c[0] == "alvo" and falou == "igual" and v[l].estendidas != "nao" and havia == "nao": # quem treme estendido treme um pouco no caminho
				continue
			vale -= 0.15 if "nao" not in [falou, havia] and falou != "" else 0.25
			t.append(c[2] % [lado, "estava " + c[1][havia][1] if havia == "nao" else c[1][havia][1], ", e faltou dizer" if falou == "" else ""])
	if d.get("umidas", false) != v.umidas:
		vale -= 0.15
		t.append("As palmas estavam molhadas, e isso faltou." if v.umidas else "As palmas estavam secas.")
	t.push_front("Você descreveu bem." if t.is_empty() else "O que não bateu:")
	if not ha:
		t.append("As mãos estavam firmes. Tremor inventado vira exame de tireoide e susto.")
	var o_nome := nome(v)
	if o_nome:
		t.append(o_nome)
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}
