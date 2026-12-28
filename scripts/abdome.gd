class_name Abdome
extends RefCounted
# O que você diz ter achado na barriga: o que marcou em cada parte dela, a frase que vai para os achados e a comparação com o que havia.
# Vale descrever e apontar o lugar. O nome só aparece na devolutiva, e barriga normal não encerra a pergunta.

const ACHADOS := {"dor": ["Dói", "dói ao apertar"], "dor_forte": ["Dói muito", "dói muito ao apertar"], "duro": ["Endurece", "endurece sob a mão"], "surdo": ["Batida surda", "batida surda"], "tambor": ["Oca demais", "batida oca demais"], "massa": ["Bola ou borda", "sente-se algo firme embaixo da mão"], "ar_para": ["O ar para", "a respiração para no meio"]}
const RUIDOS := {"presentes": ["Presentes", "Ruídos presentes"], "ausentes": ["Ausentes", "Ruídos ausentes"], "aumentados": ["Demais", "Ruídos aumentados"]}
const FORMA := {"plana": ["Plana", "barriga plana"], "grande": ["Crescida", "barriga crescida"]}
const PUNHO := {"nada": ["Não dói", "punho nas costas sem dor"], "lombar_direito": ["Dói à dir.", "o punho nas costas dói à direita"], "lombar_esquerdo": ["Dói à esq.", "o punho nas costas dói à esquerda"]}
const VIRA := {"igual": ["Não muda", "a batida não muda de lugar ao virar de lado"], "muda": ["Muda de lugar", "a batida surda muda de lugar ao virar de lado"]}
const NOMES := {"hipocondrio_direito": "hipocôndrio direito", "epigastrio": "epigástrio", "hipocondrio_esquerdo": "hipocôndrio esquerdo", "flanco_direito": "flanco direito", "mesogastrio": "mesogástrio", "flanco_esquerdo": "flanco esquerdo", "fossa_iliaca_direita": "fossa ilíaca direita", "hipogastrio": "hipogástrio", "fossa_iliaca_esquerda": "fossa ilíaca esquerda", "traube": "espaço de Traube"}
const COMUNS := {"hipocondrio_direito": "embaixo da costela direita", "epigastrio": "boca do estômago", "hipocondrio_esquerdo": "embaixo da costela esquerda", "flanco_direito": "entre a costela e o quadril", "mesogastrio": "em volta do umbigo", "flanco_esquerdo": "entre a costela e o quadril", "fossa_iliaca_direita": "embaixo, à direita", "hipogastrio": "embaixo do umbigo", "fossa_iliaca_esquerda": "embaixo, à esquerda", "traube": "sobre as últimas costelas esquerdas"}

static func vazia() -> Dictionary:
	return {"ruidos": "", "pontos": {}}

static func normal() -> Dictionary:
	return {"ruidos": "presentes", "pontos": {}}

static func alterada(d: Dictionary) -> bool:
	return d.pontos.values().any(func(l: Array) -> bool: return not l.is_empty()) or d.ruidos in ["ausentes", "aumentados"] or d.get("punho", "nada") != "nada" or d.get("vira", "igual") != "igual"

static func pronta(d: Dictionary) -> bool:
	return d.ruidos != "" or alterada(d)

static func em_texto(d: Dictionary) -> String:
	var t := []
	if d.has("forma"):
		t.append(_maiuscula(FORMA[d.forma][1]))
	if d.ruidos != "":
		t.append(RUIDOS[d.ruidos][1])
	var por_achado := {} # {o que: [onde]}, para não repetir a frase em cada parte
	for p: String in NOMES:
		if d.pontos.get(p, []):
			var o_que := ", ".join(d.pontos[p].map(func(a: String) -> String: return ACHADOS[a][1]))
			por_achado[o_que] = por_achado.get(o_que, []) + [NOMES[p]]
	for o_que: String in por_achado:
		t.append(_maiuscula("%s: %s" % [_lista(por_achado[o_que]), o_que]))
	if por_achado.is_empty():
		t.append("Macia e indolor")
	if d.has("figado"):
		t.append("Fígado com %d cm na batida" % roundi(d.figado))
	for c: Array in [["vira", VIRA], ["punho", PUNHO]]:
		if d.has(c[0]):
			t.append(_maiuscula(c[1][d[c[0]]][1]))
	return ". ".join(t) + "."

static func _maiuscula(s: String) -> String:
	return s[0].to_upper() + s.substr(1)

static func _lista(l: Array) -> String:
	return ", ".join(l.slice(0, -1)) + (" e " if l.size() > 1 else "") + l[-1] if l else ""

# ---------- o que havia de fato
static func verdade(abdome: Array) -> Dictionary: # em cada parte, o que precisa ser dito e o que também se aceita
	var b := Barriga.new(abdome)
	var v := {"pede": {}, "aceita": {}, "punho": "nada", "vira": "igual", "forma": "plana" if b.geral.forma == "plana" else "grande", "figado": b.geral.figado_cm + b.figado_abaixo, "geral": b.geral, "normal": true}
	v.ruidos = "aumentados" if b.geral.ruidos == "agudos" else b.geral.ruidos
	for p: String in b.pontos:
		var a: Dictionary = b.pontos[p]
		if p in Barriga.LOMBARES:
			if int(a.dor) > 0:
				v.punho = p
			continue
		var pede := []
		var aceita := []
		if int(a.dor) > 0:
			pede.append("dor_forte" if int(a.dor) >= 3 else "dor")
			aceita.append_array(["dor", "dor_forte"])
		if a.defesa:
			pede.append("duro")
		if a.interrompe_a_inspiracao:
			pede.append("ar_para")
		if a.percussao in ["macico", "submacico"]:
			pede.append("surdo")
			aceita.append("massa") # quem achou a bola surda pode descrever a bola
		elif a.percussao == "timpanico_alto":
			pede.append("tambor")
		if a.massa:
			pede.append("massa")
		if a.has("figado_abaixo_cm"):
			aceita.append_array(["massa", "surdo"])
		if a.dor_ao_percutir:
			aceita.append("dor")
		if pede:
			v.pede[p] = pede
		if pede + aceita:
			v.aceita[p] = pede + aceita
	if float(b.geral.liquido) > 0.0:
		v.vira = "muda"
		for p: String in ["flanco_direito", "flanco_esquerdo"]:
			v.pede[p] = v.pede.get(p, []) + ["surdo"]
			v.aceita[p] = v.aceita.get(p, []) + ["surdo"]
		for p: String in ["fossa_iliaca_direita", "fossa_iliaca_esquerda", "hipogastrio"]:
			v.aceita[p] = v.aceita.get(p, []) + ["surdo"]
	v.normal = v.pede.is_empty() and v.punho == "nada" and v.ruidos == "presentes"
	return v

static func nome(v: Dictionary, gestante := false) -> String: # o que o conjunto sugere
	var tem := func(p: String, a: String) -> bool: return a in v.pede.get(p, [])
	var t := []
	if v.vira == "muda":
		t.append("Batida surda nos lados, que muda de lugar quando a pessoa vira, sugere líquido solto na barriga, a ascite.")
	if v.pede.values().any(func(l: Array) -> bool: return "duro" in l):
		t.append("Barriga que endurece sozinha sob a mão chama-se defesa. Sugere peritônio irritado, e isso é hospital hoje.")
	if tem.call("hipocondrio_direito", "ar_para"):
		t.append("A respiração que para com a mão ali é o sinal de Murphy. Com febre e história, sugere vesícula inflamada; sozinho, pede ultrassom.")
	if tem.call("traube", "surdo"):
		t.append("Traube surdo sugere baço grande, ou refeição recente. A mão não alcançar o baço não garante que ele esteja normal.")
	if tem.call("hipogastrio", "surdo") and v.vira == "igual":
		t.append("Aqui a massa surda é o útero, e a altura dele acompanha a gestação." if gestante else "Uma bola surda acima do púbis sugere bexiga cheia demais.")
	if v.figado > 12.5:
		t.append("O fígado passa de 12 cm: está aumentado.")
	if v.pede.values().any(func(l: Array) -> bool: return "tambor" in l):
		t.append("Barriga estufada que soa como tambor sugere gás preso no intestino.")
	if v.punho != "nada":
		t.append("Dor à batida do punho nas costas, o sinal de Giordano, aponta para o rim. Um músculo dolorido também pode doer.")
	return " ".join(t)

static func corrigir(d: Dictionary, abdome: Array, gestante := false) -> Dictionary: # {vale: 0 a 1, texto}
	var v := verdade(abdome)
	var t := []
	var vale := 1.0
	if v.normal and not alterada(d):
		t.append("Barriga sem alteração, e você disse isso.")
	elif not v.normal and not alterada(d):
		vale -= 0.7
		t.append("Havia algo a encontrar: %s." % _havia(v))
	else:
		var certo := []
		var junta := func(a: String) -> String: return "dor" if a == "dor_forte" else a
		var disse := {} # {o que: [onde]}
		var havia := {}
		for p: String in d.pontos:
			for a: String in d.pontos[p]:
				disse[junta.call(a)] = disse.get(junta.call(a), []) + [p]
		for p: String in v.pede:
			for a: String in v.pede[p]:
				havia[junta.call(a)] = havia.get(junta.call(a), []) + [p]
		var falta := []
		for a: String in havia:
			var onde: Array = disse.get(a, [])
			if onde.any(func(p: String) -> bool: return p in havia[a]):
				certo.append({"dor": "onde dói", "duro": "a barriga que endurece", "surdo": "a batida surda", "tambor": "a batida oca demais", "massa": "o que a mão encontrou", "ar_para": "a respiração que para"}[a])
			elif onde:
				vale -= 0.25
				t.append("%s, mas o lugar era outro: %s." % [_maiuscula(ACHADOS[a][1]), _lista(havia[a].map(func(p: String) -> String: return NOMES[p]))])
			elif not (a == "surdo" and havia[a].any(func(p: String) -> bool: return "massa" in d.pontos.get(p, []))):
				falta.append("%s (%s)" % [ACHADOS[a][1], _lista(havia[a].map(func(p: String) -> String: return NOMES[p]))])
		if falta:
			vale -= minf(0.3 * falta.size(), 0.6)
			t.append("Faltou descrever: %s." % "; ".join(falta))
		var sobra := []
		for p: String in d.pontos:
			for a: String in d.pontos[p]:
				if a not in v.aceita.get(p, []) and not havia.has(junta.call(a)):
					sobra.append("%s (%s)" % [ACHADOS[a][1], NOMES[p]])
		if sobra:
			vale -= minf(0.3 * sobra.size(), 0.6)
			t.append("Não havia: %s. Um achado inventado vira exame, remédio e susto." % "; ".join(sobra))
		if d.ruidos == "":
			vale -= 0.1
			t.append("Você não ouviu esta barriga.")
		elif d.ruidos != v.ruidos:
			vale -= 0.3
			t.append("%s, na verdade." % RUIDOS[v.ruidos][1])
		if d.get("punho", v.punho) != v.punho:
			vale -= 0.3
			t.append("Nas costas: %s." % PUNHO[v.punho][1])
		elif v.punho != "nada":
			if d.has("punho"):
				certo.append("a dor nas costas")
			else:
				vale -= 0.3
				t.append("Você não testou as costas, e era ali que doía.")
		if d.get("vira", v.vira) != v.vira:
			vale -= 0.3
			t.append("Ao virar de lado, %s." % VIRA[v.vira][1].trim_suffix(" ao virar de lado"))
		elif v.vira == "muda" and not d.has("vira"):
			vale -= 0.15
			t.append("Faltou virar a pessoa de lado: a batida surda muda de lugar, e é isso que mostra que o líquido está solto.")
		if certo:
			t.push_front("Você acertou %s." % _lista(certo))
	if d.has("forma") and d.forma != v.forma:
		vale -= 0.1
		t.append("A barriga era %s." % ("crescida" if v.forma == "grande" else "plana"))
	if d.has("figado"):
		if absf(d.figado - v.figado) > 2.5:
			t.append("Você mediu %d cm de fígado, e eram uns %d. Desça a batida devagar, pela linha do meio da clavícula direita." % [roundi(d.figado), roundi(v.figado)])
		else:
			t.append("Fígado medido com %d cm. O comum vai de 6 a 12." % roundi(d.figado))
	t.append_array(_do_jeito(d))
	var o_nome := nome(v, gestante)
	if o_nome:
		t.append(o_nome)
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}

static func _do_jeito(d: Dictionary) -> Array: # a ordem e o que ficou sem examinar; comenta, sem tirar ponto
	var t := []
	if d.get("mexeu_antes", false):
		t.append("Você mexeu na barriga antes de ouvir, e isso muda os ruídos. Primeiro olhe e ouça, depois bata e aperte.")
	if d.get("comecou_pela_dor", false):
		t.append("Você apertou primeiro onde dói, e a barriga inteira encolheu. O lugar que dói fica por último.")
	if d.has("apertou") and d.apertou.size() < 9:
		var faltam: Array = Barriga.REGIOES.keys().filter(func(p: String) -> bool: return p not in d.apertou)
		t.append("Você não apertou %s." % ("nenhuma parte da barriga" if faltam.size() == 9 else _lista(faltam.map(func(p: String) -> String: return NOMES[p])) if faltam.size() < 4 else "%d das 9 partes" % faltam.size()))
	return t

static func _havia(v: Dictionary) -> String:
	var t := []
	for p: String in v.pede:
		t.append("%s no %s" % [", ".join(v.pede[p].map(func(a: String) -> String: return ACHADOS[a][1])), NOMES[p]])
	if v.ruidos != "presentes":
		t.append(RUIDOS[v.ruidos][1].to_lower())
	if v.punho != "nada":
		t.append(PUNHO[v.punho][1])
	return "; ".join(t).replace(" no fossa", " na fossa")
