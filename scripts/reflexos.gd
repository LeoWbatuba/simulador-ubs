class_name Reflexos
extends RefCounted
# O que o martelo encontra em cada perna, o que você diz ter achado e a comparação entre os dois. Os desenhos vêm de ferramentas/reflexos.py.
# Vale descrever e dizer de que lado. O nome só aparece na devolutiva.

const REFLEXOS := "Reflexos"
const LADOS := ["direita", "esquerda"]
const GRAUS := ["nao", "fraco", "normal", "vivo", "exaltado"] # na ordem, de 0 a 4
const GRAU := {"nao": ["Nada", "sem resposta", "sem resposta"], "fraco": ["Fraco", "fraco", "fracos"], "normal": ["Normal", "normal", "normais"], "vivo": ["Vivo", "vivo", "vivos"], "exaltado": ["Exaltado", "exaltado", "exaltados"]} # no botão, no singular e no plural
const BATE := {"nao": ["Fica parado", "fica parado", "ficam parados"], "pouco": ["Bate e para", "bate algumas vezes e para", "batem algumas vezes e param"], "sim": ["Não para", "não para de bater", "não param de bater"]}
const SOLA := {"desce": ["Dedão desce", "desce", "descem"], "sobe": ["Dedão sobe", "sobe", "sobem"], "nada": ["Nada mexe", "não se mexe", "não se mexem"]}
# Os lugares, na perna direita; a esquerda é o espelho.
const TENDAO := {"joelho": Vector2(123, 93), "tornozelo": Vector2(93, 170)}
const PERTO := {"joelho": Vector2(11, 9), "tornozelo": Vector2(10, 16)} # até onde ainda é tendão
const PATELA := Rect2(108, 62, 22, 22)
const PE := Rect2(88, 176, 82, 36)
const RISCO := [Vector2(98, 208), Vector2(90, 168), Vector2(84, 124), Vector2(100, 90), Vector2(136, 86)] # por onde se risca a sola

static func de(r: Dictionary, lado: String) -> Dictionary:
	return {"joelho": 2, "tornozelo": 2, "bate": 0, "sola": "desce"}.merged(r.get(lado, {}), true)

# ---------- o que você diz
static func vazia() -> Dictionary:
	return {"direita": {}, "esquerda": {}}

static func normal() -> Dictionary:
	return {"direita": {"joelho": "normal", "tornozelo": "normal"}, "esquerda": {"joelho": "normal", "tornozelo": "normal"}}

static func pronta(d: Dictionary) -> bool:
	return LADOS.all(func(l: String) -> bool: return d[l].has("joelho") and d[l].has("tornozelo"))

static func alterada(d: Dictionary) -> bool:
	return d.get("lento", false) or LADOS.any(func(l: String) -> bool: return d[l].get("joelho", "normal") != "normal" or d[l].get("tornozelo", "normal") != "normal" or d[l].get("bate", "nao") != "nao" or d[l].get("sola", "desce") != "desce")

static func em_texto(d: Dictionary) -> String:
	var a: Dictionary = d.direita
	var b: Dictionary = d.esquerda
	var t := []
	if a.joelho == a.tornozelo and a.joelho == b.joelho and a.joelho == b.tornozelo:
		t.append("Joelhos e tornozelos %s, iguais dos dois lados" % GRAU[a.joelho][2])
	else:
		for onde: String in ["joelho", "tornozelo"]:
			t.append("%ss %s" % [onde.capitalize(), GRAU[a[onde]][2]] if a[onde] == b[onde] else "%s direito %s, esquerdo %s" % [onde.capitalize(), GRAU[a[onde]][1], GRAU[b[onde]][1]])
	if d.get("lento", false):
		t.append("A perna volta devagar")
	if a.has("bate") and b.has("bate"):
		t.append("Empurrados, os pés %s" % BATE[a.bate][2] if a.bate == b.bate else "Empurrados, o pé direito %s e o esquerdo %s" % [BATE[a.bate][1], BATE[b.bate][1]])
	if a.has("sola") and b.has("sola"):
		t.append("Ao riscar a sola, %s" % ("os dedões %s" % SOLA[a.sola][2] if a.sola == b.sola else "o dedão direito %s e o esquerdo %s" % [SOLA[a.sola][1], SOLA[b.sola][1]]))
	return ". ".join(t) + "."

# ---------- o que havia de fato
static func verdade(r: Dictionary) -> Dictionary:
	var v := {"lento": r.get("lento", false)}
	for l: String in LADOS:
		var p := de(r, l)
		v[l] = {"joelho": GRAUS[int(p.joelho)], "tornozelo": GRAUS[int(p.tornozelo)], "bate": ["nao", "pouco", "sim"][int(p.bate)], "sola": p.sola}
	return v

static func essencial(r: Dictionary) -> Dictionary: # como quem descreve bem e só diz o que muda
	var v := verdade(r)
	for c: Array in [["bate", "nao"], ["sola", "desce"]]:
		if v.direita[c[0]] == c[1] and v.esquerda[c[0]] == c[1]:
			v.direita.erase(c[0])
			v.esquerda.erase(c[0])
	return v

static func nome(v: Dictionary) -> String: # o que o conjunto sugere
	var a: Dictionary = v.direita
	var b: Dictionary = v.esquerda
	var g := func(l: Dictionary, onde: String) -> int: return GRAUS.find(l[onde])
	var t := []
	var alto := maxi(maxi(g.call(a, "joelho"), g.call(a, "tornozelo")), maxi(g.call(b, "joelho"), g.call(b, "tornozelo")))
	var de_um_lado: bool = absi(g.call(a, "joelho") - g.call(b, "joelho")) > 1 or absi(g.call(a, "tornozelo") - g.call(b, "tornozelo")) > 1 or a.sola != b.sola
	if a.bate != "nao" or b.bate != "nao":
		t.append("O pé que bate quando é empurrado tem nome: clônus.")
	if de_um_lado and alto >= 3:
		t.append("Reflexo exaltado de um lado só, ainda mais com o dedão que sobe (sinal de Babinski), sugere lesão no caminho que desce do cérebro: do outro lado da cabeça, ou do mesmo lado da medula.")
	elif alto >= 4 and a.sola == "desce" and b.sola == "desce":
		t.append("Exaltado nas duas pernas, com o dedão que desce: em quem toma remédio que aumenta a serotonina, o clônus é o achado que mais pesa a favor da síndrome serotoninérgica. Sem o remédio, pense na medula.")
	elif alto >= 4:
		t.append("Exaltado nas duas pernas, com o dedão que sobe, sugere lesão da medula.")
	elif alto == 3 and not de_um_lado:
		t.append("Vivos e iguais, sem clônus e com o dedão que desce, costumam ser normais: gente jovem, magra, ansiosa ou com frio.")
	elif de_um_lado:
		if absi(g.call(a, "tornozelo") - g.call(b, "tornozelo")) > 1:
			t.append("Tornozelo que não responde de um lado só sugere a raiz S1, que sai no fim da coluna: a hérnia de disco é a causa mais comum.")
		if absi(g.call(a, "joelho") - g.call(b, "joelho")) > 1:
			t.append("Joelho que não responde de um lado só sugere as raízes L3 e L4.")
	elif maxi(g.call(a, "joelho"), g.call(b, "joelho")) == 0:
		t.append("Sem resposta em lugar nenhum, mesmo com o reforço, sugere nervo doente. Com fraqueza que sobe em dias, é urgência: pense em Guillain-Barré.")
	elif g.call(a, "joelho") == 1 and g.call(b, "joelho") == 1:
		t.append("Fracos em toda parte: falta de relaxar, primeiro. Depois, potássio baixo, tireoide lenta e nervo doente.")
	elif mini(g.call(a, "tornozelo"), g.call(b, "tornozelo")) < 2:
		t.append("Só o tornozelo fraco, dos dois lados, é comum depois dos 70 anos, no diabetes de muito tempo e no canal da coluna estreito. O nervo mais comprido sofre primeiro.")
	if v.lento:
		t.append("A perna que sobe no tempo certo e volta devagar sugere tireoide lenta.")
	return " ".join(t)

static func corrigir(d: Dictionary, r: Dictionary) -> Dictionary: # {vale: 0 a 1, texto}
	var v := verdade(r)
	var ha := alterada(v)
	var t := []
	var vale := 1.0
	if not ha and not alterada(d):
		return {"vale": 1.0, "texto": "Reflexos normais, e você disse isso."}
	if ha and not alterada(d):
		return {"vale": 0.3, "texto": "Havia algo a encontrar: %s %s" % [em_texto(essencial(r)).to_lower(), nome(v)]}
	for l: String in LADOS:
		var lado: String = "direito" if l == "direita" else "esquerdo"
		for onde: String in ["joelho", "tornozelo"]:
			var disse: int = GRAUS.find(d[l].get(onde, "normal"))
			var era: int = GRAUS.find(v[l][onde])
			if disse != era:
				vale -= 0.05 if absi(disse - era) == 1 and disse != 2 and era != 2 else 0.2 if absi(disse - era) == 1 else 0.25
				t.append("O %s %s estava %s, e você disse %s." % [onde, lado, GRAU[v[l][onde]][1], GRAU[d[l].get(onde, "normal")][1]])
		var bate: String = d[l].get("bate", "")
		if bate != v[l].bate and (bate != "" or v[l].bate != "nao"):
			vale -= 0.05 if bate != "" and bate != "nao" and v[l].bate != "nao" else 0.25
			t.append("Empurrado, o pé %s %s%s." % [lado, BATE[v[l].bate][1], ", e faltou dizer" if bate == "" else ""])
		var sola: String = d[l].get("sola", "")
		if sola != v[l].sola and (sola != "" or v[l].sola == "sobe"):
			vale -= 0.25 if "sobe" in [sola, v[l].sola] else 0.05
			t.append("Ao riscar a sola, o dedão %s %s%s." % [lado, SOLA[v[l].sola][1], ", e faltou dizer" if sola == "" else ""])
	if d.get("lento", false) != v.lento:
		vale -= 0.2
		t.append("A perna voltava devagar, e isso faltou." if v.lento else "A volta da perna era normal.")
	t.push_front("Você descreveu bem." if t.is_empty() else "O que não bateu:")
	if not ha:
		t.append("Os reflexos eram normais. Um achado inventado vira exame, remédio e susto.")
	var o_nome := nome(v)
	if o_nome:
		t.append(o_nome)
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}
