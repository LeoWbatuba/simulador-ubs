class_name Pernas
extends RefCounted
# O que há em cada perna, do joelho ao pé, o que você diz ter achado e a comparação entre os dois. Os desenhos vêm de ferramentas/pernas.py.
# Vale descrever e dizer de que lado. O nome só aparece na devolutiva, e perna normal não encerra a pergunta.

const LADOS := ["direita", "esquerda"]
const PERNAS := "Pernas"
const FITA := "Medida das panturrilhas"
const PULSOS := "Pulsos dos pés"
# Os lugares, na perna que fica à esquerda da tela; a outra é o espelho.
const MEIO := 62.0
const OSSO := 66.0 # a ponta de osso abaixo do joelho, de onde se mede
const POR_CM := 3.9
const PANTURRILHA := Rect2(20, 66, 84, 66) # por trás
const COMECA := [999.0, 158.0, 112.0, 58.0, -40.0] # até onde o inchaço sobe
const PULSO_EM := {"pe": Vector2(69, 206), "tornozelo": Vector2(83, 193)} # a parte de cima do pé, e atrás do osso de dentro

const INCHACO := {"nao": ["Nada", "sem inchaço"], "1": ["Tornozelo", "inchaço no tornozelo"], "2": ["Meio", "inchaço até o meio da perna"], "3": ["Joelho", "inchaço até o joelho"], "4": ["Coxa", "inchaço até a coxa"]}
const MARCA := {"nao": ["Não fica", "o dedo não deixa marca"], "leve": ["Leve", "o dedo deixa marca leve"], "funda": ["Funda", "o dedo deixa marca funda"]}
const COR := {"nao": ["Normal", "cor normal"], "vermelha": ["Vermelha", "pele vermelha"], "escura": ["Escura", "pele escura perto do tornozelo"]}
const PULSO := {"cheio": ["Cheio", "cheios"], "fraco": ["Fraco", "fracos"], "nao": ["Não acho", "não encontrados"]}
const OUTROS := {"dor": ["Dói", "dói ao apertar"], "quente": ["Mais quente", "mais quente que a outra"], "fria": ["Mais fria", "mais fria que a outra"], "varizes": ["Veias saltadas", "veias saltadas"], "borda": ["Borda nítida", "borda nítida"], "bolhas": ["Bolhas", "bolhas"],
	"descama": ["Descama", "pele descamando"], "rachadura": ["Rachadura", "rachadura entre os dedos do pé"], "roxo": ["Roxo", "roxo no tornozelo"]}

static func de(pernas: Dictionary, lado: String, tipo := "homem") -> Dictionary: # tudo o que há naquela perna, com o normal já preenchido
	var p := {"inchaco": 0, "marca": 0, "medida": {"homem": 37, "crianca": 28}.get(tipo, 36), "cor": "normal", "dor": 0, "pe": 1.0, "tornozelo": 1.0, "quente": 0, "fria": false, "borda": false, "varizes": false, "bolhas": false, "descama": false, "rachadura": false, "torcao": false, "joelho": ""}
	p.merge(pernas.get(lado, {}), true)
	return p

# ---------- o que você diz
static func vazia() -> Dictionary:
	return {"direita": {}, "esquerda": {}}

static func normal() -> Dictionary:
	return {"direita": {"inchaco": "nao"}, "esquerda": {"inchaco": "nao"}}

static func pronta(d: Dictionary) -> bool:
	return LADOS.all(func(l: String) -> bool: return d[l].get("inchaco", "") != "")

static func alterada(d: Dictionary) -> bool:
	return LADOS.any(func(l: String) -> bool: return d[l].get("inchaco", "nao") != "nao" or d[l].get("marca", "nao") != "nao" or d[l].get("cor", "nao") != "nao" or d[l].get("outros", []) or d[l].get("pulso", "cheio") != "cheio")

static func _de_um_lado(p: Dictionary) -> String:
	var t := [INCHACO[p.get("inchaco", "nao")][1]]
	if p.get("marca", "nao") != "nao":
		t.append(MARCA[p.marca][1])
	if p.get("cor", "nao") != "nao":
		t.append(COR[p.cor][1])
	for o: String in OUTROS:
		if o in p.get("outros", []):
			t.append(OUTROS[o][1])
	return ", ".join(t)

static func em_texto(d: Dictionary) -> String: # o achado "Pernas"
	var a := _de_um_lado(d.direita)
	var b := _de_um_lado(d.esquerda)
	var t := []
	if a == b:
		t.append("Sem inchaço, iguais dos dois lados" if a == INCHACO.nao[1] else "Dos dois lados: " + a)
	else:
		t.append("Direita: %s. Esquerda: %s" % [a, b])
	return ". ".join(t) + "."

static func fita_em_texto(f: Dictionary) -> String: # {direita: {cm, abaixo}, esquerda: {...}}
	var a := roundi(f.direita.cm)
	var b := roundi(f.esquerda.cm)
	return "%d cm nas duas." % a if a == b else "%d cm à esquerda, %d cm à direita." % [b, a]

static func pulsos_em_texto(d: Dictionary) -> String:
	var a: String = PULSO[d.direita.pulso][1]
	var b: String = PULSO[d.esquerda.pulso][1]
	return "%s nos dois pés." % Abdome._maiuscula(a) if a == b else "Direita: %s. Esquerda: %s." % [a, b]

# ---------- o que havia de fato
static func verdade(p: Dictionary) -> Dictionary: # de uma perna: {inchaco, marca, cor, outros, pulso}
	var v := {"inchaco": int(p.inchaco), "marca": "nao" if p.marca == 0 else "leve" if p.marca == 1 else "funda", "cor": {"normal": "nao", "rosada": "vermelha"}.get(p.cor, p.cor), "outros": []}
	for o: String in OUTROS:
		if o not in ["dor", "roxo", "quente"] and p[o] or o == "quente" and int(p.quente) > 1 or o == "dor" and int(p.dor) > 0 or o == "roxo" and p.torcao:
			v.outros.append(o)
	v.pulso = "cheio" if minf(p.pe, p.tornozelo) >= 0.8 else "nao" if maxf(p.pe, p.tornozelo) < 0.2 else "fraco"
	v.normal = v.inchaco == 0 and v.cor == "nao" and v.outros.is_empty() and v.pulso == "cheio"
	return v

static func nome(d: Dictionary, e: Dictionary, a: Dictionary, b: Dictionary) -> String: # o que o conjunto sugere: as duas verdades e as duas pernas
	var t := []
	if d.inchaco > 0 and e.inchaco > 0 and absf(a.medida - b.medida) < 3 and "varizes" not in d.outros:
		t.append("Inchaço que o dedo marca, dos dois lados, costuma ter a causa longe da perna: coração, rim, fígado ou remédio.")
	if absf(a.medida - b.medida) >= 3 and "borda" not in d.outros + e.outros:
		t.append("Três centímetros ou mais de diferença, medidos 10 cm abaixo da ponta de osso do joelho, contam ponto no escore de Wells para trombose. O exame sozinho não confirma nem afasta: a chance sai do escore, e a resposta, do dímero-D ou do Doppler.")
	if "borda" in d.outros + e.outros:
		t.append("Vermelha, quente e com borda nítida sugere erisipela. Na pele escura, o vermelho aparece arroxeado, e o calor e a borda valem mais que a cor. Se a borda se perde e o vermelho é mais fundo, pensa-se em celulite.")
	if "rachadura" in d.outros + e.outros:
		t.append("A rachadura entre os dedos é porta de entrada, e tratar a micose evita a próxima.")
	if "varizes" in d.outros + e.outros:
		t.append("Veias saltadas com pele escura no tornozelo sugerem doença da veia, de anos. Meia de compressão só depois de sentir os pulsos.")
	if "roxo" in d.outros + e.outros:
		t.append("Tornozelo torcido incha e fica roxo por fora. Se os ossos não doem e a pessoa dá quatro passos, as regras de Ottawa dispensam a radiografia.")
	if d.pulso != "cheio" or e.pulso != "cheio":
		t.append("Pulso fraco ou ausente no pé sugere artéria doente. Pele fria do mesmo lado reforça. Compare com a virilha e com o outro lado, e meça o índice tornozelo-braço.")
	return " ".join(t)

static func corrigir(d: Dictionary, pernas: Dictionary, tipo := "homem") -> Dictionary: # {vale: 0 a 1, texto}
	var a := de(pernas, "direita", tipo)
	var b := de(pernas, "esquerda", tipo)
	var v := {"direita": verdade(a), "esquerda": verdade(b)}
	var t := []
	var vale := 1.0
	var sao: bool = v.direita.normal and v.esquerda.normal
	if sao and not alterada(d):
		t.append("Pernas sem alteração, e você disse isso.")
	elif not sao and not alterada(d):
		vale -= 0.7
		t.append("Havia algo a encontrar: %s." % _havia(v))
	else:
		var certo := []
		var falta := []
		var sobra := []
		for l: String in LADOS:
			var disse: Dictionary = d[l]
			var ha: Dictionary = v[l]
			var na := " na perna %s" % l
			var n := int(disse.get("inchaco", "0")) if disse.get("inchaco", "nao") != "nao" else 0
			if (n > 0) != (ha.inchaco > 0):
				(falta if ha.inchaco > 0 else sobra).append("inchaço" + na)
			elif n > 0:
				certo.append("inchaço")
				if absi(n - ha.inchaco) > 1:
					vale -= 0.1
					t.append("Na perna %s, o inchaço ia mais longe do que você disse: %s." % [l, INCHACO[str(ha.inchaco)][1]] if ha.inchaco > n else "Na perna %s, o inchaço parava antes: %s." % [l, INCHACO[str(ha.inchaco)][1]])
				if (disse.get("marca", "nao") != "nao") != (ha.marca != "nao"):
					vale -= 0.1
					t.append("O dedo %s marca%s." % ["deixava" if ha.marca != "nao" else "não deixava", na])
			if disse.get("cor", "nao") != ha.cor and not (ha.cor == "vermelha" and a.cor != "vermelha" and b.cor != "vermelha" and disse.get("cor", "nao") == "nao"): # a pele rosada, já sarando, pode passar
				(falta if ha.cor != "nao" else sobra).append(COR[ha.cor if ha.cor != "nao" else disse.cor][1] + na)
			elif ha.cor != "nao":
				certo.append("a cor da pele")
			for o: String in OUTROS:
				var tem: bool = o in ha.outros
				var marcou: bool = o in disse.get("outros", [])
				if tem and marcou:
					certo.append(OUTROS[o][1])
				elif tem and not (o == "dor" and "roxo" in ha.outros):
					falta.append(OUTROS[o][1] + na)
				elif marcou and not (o == "dor" and ha.inchaco > 0) and not (o == "quente" and (int((a if l == "direita" else b).quente) > 0 or (b if l == "direita" else a).fria)):
					sobra.append(OUTROS[o][1] + na)
			if disse.has("pulso") and disse.pulso != ha.pulso:
				vale -= 0.2
				t.append("Os pulsos do pé %s: %s." % [l.trim_suffix("a") + "o" if l == "esquerda" else "direito", PULSO[ha.pulso][1]])
			elif not disse.has("pulso") and ha.pulso != "cheio" and not d.get("pulsos_a_parte", false):
				falta.append("pulso diferente" + na)
		var trocou: bool = v.direita.normal != v.esquerda.normal and not falta.is_empty() and not sobra.is_empty() and certo.is_empty()
		if trocou:
			vale -= 0.5
			t.append("Era na outra perna. De frente, a direita da pessoa fica à sua esquerda; por trás, do mesmo lado que a sua.")
		else:
			if falta:
				vale -= minf(0.2 * falta.size(), 0.6)
				t.append("Faltou descrever: %s." % "; ".join(falta))
			if sobra:
				vale -= minf(0.3 * sobra.size(), 0.6)
				t.append("Não havia: %s. Um achado inventado vira exame, remédio e susto." % "; ".join(sobra))
		var unicos := []
		for c: String in certo:
			if c not in unicos:
				unicos.append(c)
		if unicos:
			t.push_front("Você acertou: %s." % ", ".join(unicos))
	if d.has("fita"):
		var f := corrigir_fita(d.fita, pernas, tipo)
		vale -= (1.0 - f.vale) * 0.4
		t.append(f.texto)
	var o_nome := nome(v.direita, v.esquerda, a, b)
	if o_nome:
		t.append(o_nome)
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}

static func corrigir_fita(f: Dictionary, pernas: Dictionary, tipo := "homem") -> Dictionary:
	var a := de(pernas, "direita", tipo)
	var b := de(pernas, "esquerda", tipo)
	var t := []
	var vale := 1.0
	if absf(f.direita.abaixo - f.esquerda.abaixo) > 1.0:
		vale -= 0.4
		t.append("Você mediu uma a %d cm do osso e a outra a %d cm. A perna afina para baixo, e assim a diferença não quer dizer nada." % [roundi(f.direita.abaixo), roundi(f.esquerda.abaixo)])
	elif maxf(absf(f.direita.abaixo - 10.0), absf(f.esquerda.abaixo - 10.0)) > 2.5:
		vale -= 0.1
		t.append("As duas foram medidas na mesma altura, e isso é o principal. O combinado é 10 cm abaixo da ponta de osso, para poder repetir na volta.")
	else:
		t.append("Medidas na mesma altura, 10 cm abaixo da ponta de osso.")
	var de_fato := absf(a.medida - b.medida)
	t.append("A diferença era de %s." % ("%d cm" % roundi(de_fato) if de_fato >= 1.0 else "menos de 1 cm"))
	return {"vale": vale, "texto": " ".join(t)}

static func corrigir_pulsos(d: Dictionary, pernas: Dictionary, tipo := "homem") -> Dictionary:
	var t := []
	var vale := 1.0
	for l: String in LADOS:
		var ha: String = verdade(de(pernas, l, tipo)).pulso
		if d[l].pulso != ha:
			vale -= 0.35
			t.append("No pé %s, os pulsos: %s.%s" % ["direito" if l == "direita" else "esquerdo", PULSO[ha][1], " Procure com pouca força: o dedo que aperta demais fecha a artéria." if ha == "cheio" else ""])
	if t.is_empty():
		t.append("Você descreveu bem os dois pés.")
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}

static func _havia(v: Dictionary) -> String:
	var t := []
	for l: String in LADOS:
		if not v[l].normal:
			var p := {"inchaco": str(v[l].inchaco) if v[l].inchaco else "nao", "marca": v[l].marca, "cor": v[l].cor, "outros": v[l].outros}
			var s := _de_um_lado(p).trim_prefix("sem inchaço, ")
			t.append("na perna %s, %s" % [l, s if s != "sem inchaço" else "pulsos " + PULSO[v[l].pulso][1]])
	return "; ".join(t)
