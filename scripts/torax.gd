class_name Torax
extends RefCounted
# O que você diz ter achado no pulmão: as opções da tela, a frase que vai para os achados e a comparação com o que havia.
# Vale descrever e comparar os lados. O nome só aparece na devolutiva, e o exame muda a chance de uma doença, quase nunca a confirma.

const AR := {"normal": ["Entra bem", "Murmúrio presente"], "pouco": ["Entra pouco", "O ar entra pouco"], "nada": ["Não se ouve", "Não se ouve o ar"], "soprado": ["Soprado", "O ar entra áspero e soprado"]}
const RUIDOS := {"estalos": ["Estalos", "estalos ao puxar o ar"], "assobio": ["Assobio", "assobio ao soltar o ar"], "ao_puxar": ["Ruído ao puxar", "ruído agudo ao puxar o ar"], "demora": ["Demora a sair", "saída do ar demorada"]}
const BATIDA := {"claro": ["Clara", "Batida clara"], "surdo": ["Surda", "Batida surda"], "oco": ["Oca", "Batida oca"]}
const VOZ := {"igual": ["Igual", "Voz igual na mão"], "forte": ["+ forte", "Voz mais forte na mão"], "fraca": ["+ fraca", "Voz mais fraca na mão"]}
const LUGARES := {"todo": ["Tudo, dos 2 lados", "nos dois lados"], "bases": ["As duas bases", "nas duas bases"], "pescoco": ["Pescoço", "no pescoço"], "base_direita": ["Base direita", "na base direita"], "base_esquerda": ["Base esquerda", "na base esquerda"],
	"direito": ["Lado dir. inteiro", "em todo o lado direito"], "esquerdo": ["Lado esq. inteiro", "em todo o lado esquerdo"]}

static func vazia() -> Dictionary:
	return {"ar": "", "ruidos": []}

static func normal() -> Dictionary:
	return {"ar": "normal", "ruidos": []}

static func alterada(d: Dictionary) -> bool:
	return d.ar not in ["", "normal"] or not d.ruidos.is_empty() or d.get("batida", "claro") != "claro" or d.get("voz", "igual") != "igual"

static func pronta(d: Dictionary) -> bool:
	return d.ar != "" and (d.has("onde") or not alterada(d))

static func em_texto(d: Dictionary) -> String:
	var t := []
	var onde: String = " " + LUGARES[d.onde][1] if d.has("onde") else ""
	var ruidos: Array = d.ruidos.map(func(r: String) -> String: return RUIDOS[r][1])
	var ditos: String = ", ".join(ruidos.slice(0, -1)) + (" e " if ruidos.size() > 1 else "") + ruidos[-1] if ruidos else ""
	if d.ar == "normal":
		t.append(AR.normal[1] + ", sem ruídos a mais" if ruidos.is_empty() else ditos[0].to_upper() + ditos.substr(1) + onde)
	else:
		t.append(AR[d.ar][1] + onde + (", com " + ditos if ruidos else ""))
	for c: Array in [["batida", BATIDA], ["voz", VOZ]]:
		if d.has(c[0]):
			var mudou: bool = d[c[0]] not in ["claro", "igual"]
			t.append(c[1][d[c[0]]][1] + (onde if mudou and d.ar == "normal" and ruidos.is_empty() else ""))
	return ". ".join(t) + "."

# ---------- o que havia de fato
static func verdade(torax: Array) -> Dictionary: # em cada campo, tudo o que se aceita
	var v := {"ar": ["normal"], "ruidos": [], "batida": ["claro"], "voz": ["igual"], "onde": [], "normal": true, "tipos": []}
	var mudou := []
	var menor := 1.0
	var tremor := []
	for a: Dictionary in torax:
		var p: Dictionary = Pulmao.NORMAL.merged(a, true)
		if p.murmurio < 0.85 or p.respiracao != "vesicular" or p.percussao != "claro" or p.sons or absf(p.fremito - 1.0) > 0.25:
			mudou.append(a.ponto)
		if p.respiracao == "bronquica":
			v.ar = ["soprado"]
		menor = minf(menor, p.murmurio)
		if p.percussao in ["macico", "submacico"]:
			v.batida = ["surdo"]
		elif p.percussao == "hipersonoro":
			v.batida = ["oco"]
		tremor.append(float(p.fremito))
		if p.expiracao >= 1.5 and "demora" not in v.ruidos:
			v.ruidos.append("demora")
		for s: Dictionary in p.sons:
			var r: String = {"sibilos": "assobio", "roncos": "assobio", "estridor": "ao_puxar"}.get(s.tipo, "estalos")
			if r not in v.ruidos:
				v.ruidos.append(r)
			if s.tipo not in v.tipos:
				v.tipos.append(s.tipo)
	if v.ar == ["normal"]:
		v.ar = ["nada", "pouco"] if menor <= 0.3 else ["pouco"] if menor <= 0.6 and "ao_puxar" not in v.ruidos else ["normal", "pouco"] if menor <= 0.75 else ["normal"]
	if tremor and tremor.max() >= 1.25:
		v.voz = ["forte"]
	elif tremor and tremor.min() <= 0.6:
		v.voz = ["fraca"]
	elif tremor and tremor.min() < 0.85:
		v.voz = ["igual", "fraca"]
	if mudou.is_empty():
		return v
	v.normal = false
	var lado := func(qual: String) -> Array: return mudou.filter(func(p: String) -> bool: return p.ends_with(qual))
	var d: Array = lado.call("direito")
	var e: Array = lado.call("esquerdo")
	if "pescoco" in mudou:
		v.onde = ["pescoco", "todo"]
	elif d and e:
		var so_embaixo: bool = mudou.all(func(p: String) -> bool: return p.begins_with("base") or p.begins_with("lado"))
		v.onde = ["bases"] if so_embaixo else ["todo"] if mudou.size() > 5 else ["bases", "todo"]
	else:
		var qual := "direit" if d else "esquerd"
		v.onde = ["%so" % qual] if mudou.any(func(p: String) -> bool: return p.begins_with("apice")) else ["base_%sa" % qual]
	return v

static func nome(v: Dictionary) -> String: # o que o conjunto sugere
	if v.normal:
		return ""
	var um_lado: bool = v.onde[0] not in ["todo", "bases", "pescoco"]
	if "soprado" in v.ar:
		return "Junto, isso sugere pulmão endurecido, a consolidação da pneumonia."
	if "oco" in v.batida:
		return "Junto, isso sugere ar entre o pulmão e a parede, o pneumotórax." if um_lado else "Junto, isso sugere pulmão inflado demais, como no enfisema."
	if "surdo" in v.batida and "fraca" in v.voz:
		return "Junto, isso sugere líquido em volta do pulmão, o derrame pleural."
	if "ao_puxar" in v.ruidos:
		return "O ruído ao puxar o ar chama-se estridor, e aponta para a garganta ou a traqueia."
	if "assobio" in v.ruidos:
		return "O assobio ao soltar o ar chama-se sibilo: brônquio apertado."
	if "estalos" in v.ruidos:
		return "Os estalos também se chamam crepitações. Finos, no fim da entrada do ar e com batida clara, combinam com líquido dentro do pulmão." if "estalos_finos" in v.tipos else "Os estalos também se chamam crepitações."
	return ""

static func corrigir(d: Dictionary, torax: Array) -> Dictionary: # {vale: 0 a 1, texto}
	var v := verdade(torax)
	var t := []
	var vale := 1.0
	var disse := alterada(d)
	if v.normal and not disse:
		t.append("Pulmão normal, e você disse isso.")
	elif v.normal:
		vale -= 0.6
		t.append("Você descreveu uma alteração que este pulmão não tem. Um achado inventado vira exame, remédio e susto.")
	elif not disse:
		vale -= 0.7
		t.append("Havia algo a encontrar: %s." % _havia(v))
	else:
		var certo := []
		if d.ar not in v.ar and not (d.ar == "normal" and v.ruidos and "normal" in v.ar):
			vale -= 0.2
			t.append("O ar: %s." % AR[v.ar[0]][1].to_lower())
		else:
			certo.append("o ar")
		var faltou: Array = v.ruidos.filter(func(r: String) -> bool: return r not in d.ruidos and r != "demora")
		var sobrou: Array = d.ruidos.filter(func(r: String) -> bool: return r not in v.ruidos)
		if faltou:
			vale -= 0.3
			t.append("Faltou descrever: %s." % ", ".join(faltou.map(func(r: String) -> String: return RUIDOS[r][1])))
		elif v.ruidos:
			certo.append("os ruídos")
		if sobrou:
			vale -= 0.3
			t.append("Não havia %s." % ", ".join(sobrou.map(func(r: String) -> String: return RUIDOS[r][1])))
		if d.get("onde", "") not in v.onde:
			vale -= 0.2
			t.append("O lugar era outro: %s." % LUGARES[v.onde[0]][1])
		else:
			certo.append("o lugar")
		for c: Array in [["batida", BATIDA, "claro"], ["voz", VOZ, "igual"]]:
			if d.has(c[0]):
				if d[c[0]] in v[c[0]]:
					certo.append("a " + c[0])
				else:
					vale -= 0.2
					t.append(c[1][v[c[0]][0]][1] + ", na verdade.")
			elif c[2] not in v[c[0]]:
				vale -= 0.12
				t.append("Você não bateu ali: a batida era %s, e é ela que separa líquido de ar." % ("surda" if "surdo" in v.batida else "oca") if c[0] == "batida" else "Você não sentiu a voz: ela chegava mais %s, e é ela que separa líquido de pulmão endurecido." % v.voz[0])
		if certo:
			t.push_front("Você acertou %s." % (", ".join(certo.slice(0, -1)) + (" e " if certo.size() > 1 else "") + certo[-1]))
	var lados: Array = [d.get("ouviu", []).any(func(p: String) -> bool: return p.ends_with("direito")), d.get("ouviu", []).any(func(p: String) -> bool: return p.ends_with("esquerdo"))]
	if d.has("ouviu") and lados[0] != lados[1]:
		t.append("Você só ouviu o lado %s. Sem o outro, não há com o que comparar." % ("direito" if lados[0] else "esquerdo"))
	elif d.has("ouviu") and not d.ouviu.any(func(p: String) -> bool: return p.begins_with("base")):
		t.append("Você não ouviu as bases, onde o líquido se junta.")
	var o_nome := nome(v)
	if o_nome:
		t.append(o_nome)
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}

static func _havia(v: Dictionary) -> String:
	var t := []
	if "normal" not in v.ar:
		t.append(AR[v.ar[0]][1].to_lower())
	t.append_array(v.ruidos.map(func(r: String) -> String: return RUIDOS[r][1]))
	if "claro" not in v.batida:
		t.append(BATIDA[v.batida[0]][1].to_lower())
	return ", ".join(t) + ", " + LUGARES[v.onde[0]][1]
