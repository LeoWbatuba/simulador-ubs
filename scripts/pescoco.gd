class_name Pescoco
extends RefCounted
# O que há no pescoço, o que você diz ter achado e a comparação entre os dois. Os desenhos vêm de ferramentas/pescoco.py, e os lugares daqui são os mesmos de lá.
# Um exame de cada lista cobre uma parte: "Veias do pescoço", "Pulso do pescoço"... Quem não tem nenhum deles tem "Pescoço", que cobre tudo.
# Vale descrever. O nome só aparece na devolutiva, e pescoço normal não encerra a pergunta.

const VEIAS := "Veias do pescoço"
const PULSO := "Pulso do pescoço"
const TRAQUEIA := "Traqueia e pescoço"
const LINFONODOS := "Pescoço e axilas"
const PESCOCO := "Pescoço"
const TODOS := [VEIAS, PULSO, TRAQUEIA, LINFONODOS, PESCOCO]
const VAI_PARA := {"veias": [VEIAS, PESCOCO, TRAQUEIA, LINFONODOS, PULSO], "pulso": [PULSO, PESCOCO, VEIAS, TRAQUEIA, LINFONODOS], "traqueia": [TRAQUEIA, PESCOCO, LINFONODOS, VEIAS, PULSO], "carocos": [LINFONODOS, PESCOCO, TRAQUEIA, VEIAS, PULSO]} # parte: o exame que a recebe, na ordem de preferência
const COBRE := {VEIAS: ["veias"], PULSO: ["pulso"], TRAQUEIA: ["traqueia", "carocos"], LINFONODOS: ["carocos"], PESCOCO: ["veias", "pulso", "traqueia", "carocos"]}
const CAMPOS := {"veias": ["altura", "medida", "refluxo", "sentado"], "pulso": ["pulso"], "traqueia": ["traqueia"], "carocos": ["carocos", "onde", "dor", "axilas"]}

# De lado, em (alto, frente) a partir do ângulo de Louis: alto na direção da cabeça, frente na direção do rosto.
const LOUIS := {0: Vector2(206, 142), 30: Vector2(186, 176), 45: Vector2(172, 190), 60: Vector2(150, 204), 90: Vector2(92, 222)}
const POR_CM := 7.0
const EXTERNA := [Vector2(36, -31), Vector2(54, -26), Vector2(74, -18), Vector2(96, -8)] # da clavícula ao ângulo da mandíbula, por cima do músculo
const INTERNA := [Vector2(32, -22), Vector2(52, -17), Vector2(76, -16), Vector2(98, -17)] # por baixo dele: só se vê a pulsação
const CAROTIDA := Vector2(69, -8) # entre a cartilagem e o músculo
const ALTA := 3.0 # cm na vertical acima do ângulo de Louis
# De frente, a direita da pessoa fica à esquerda da tela.
const REGIOES := {"frente_direita": Vector2(84, 74), "frente_esquerda": Vector2(152, 74), "tras_direita": Vector2(76, 108), "tras_esquerda": Vector2(160, 108), "clavicula_direita": Vector2(66, 138), "clavicula_esquerda": Vector2(170, 138)}
const TAMANHO := {"frente": Vector2(13, 14), "tras": Vector2(10, 15), "clavicula": Vector2(20, 9)}
const FURCULA := Vector2(118, 148)

const ALTURA := {"nao": ["Não aparecem", "não aparecem com o tronco a 45 graus"], "pouco": ["Até 3 cm", "visíveis até 3 cm acima do ângulo de Louis"], "alta": ["Mais de 3 cm", "cheias, mais de 3 cm acima do ângulo de Louis"]}
const REFLUXO := {"nao": ["Sobe e volta", "sobem e voltam ao apertar a barriga"], "sim": ["Sobe e fica", "sobem e ficam altas enquanto se aperta a barriga"]}
const PULSOS := {"normal": ["Cheio", "cheio"], "lento": ["Fraco, lento", "fraco, sobe devagar"], "rapido": ["Rápido", "cheio, sobe rápido"], "irregular": ["Irregular", "irregular"]}
const DESVIO := {"meio": ["No meio", "no meio"], "direita": ["À direita", "desviada para a direita"], "esquerda": ["À esquerda", "desviada para a esquerda"]}
const LUGAR := {"frente": ["Na frente", "na frente do pescoço"], "tras": ["Atrás", "atrás do músculo do pescoço"], "clavicula": ["Clavícula", "acima da clavícula"]}
const AXILAS := {"nao": ["Livres", "axilas livres"], "sim": ["Com caroços", "e nas axilas"]}

static func de(pescoco: Dictionary) -> Dictionary: # tudo o que há, com o normal já preenchido
	var p := {"veias": 0.5, "refluxo": false, "traqueia": 0, "nodulos": [], "axilas": false}
	p.merge(pescoco, true)
	return p

# ---------- as veias
static func na_tela(q: Vector2, graus: int) -> Vector2:
	var a := deg_to_rad(graus)
	return LOUIS[graus] + Vector2(-q.x * cos(a) + q.y * sin(a), -q.x * sin(a) - q.y * cos(a))

static func altura(onde: Vector2, graus: int) -> float: # cm na vertical acima do ângulo de Louis
	return (LOUIS[graus].y - onde.y) / POR_CM

static func caminho(veia: Array, graus: int) -> PackedVector2Array: # da base para cima
	var c := Curve2D.new()
	for i in veia.size():
		var antes: Vector2 = veia[maxi(i - 1, 0)]
		var depois: Vector2 = veia[mini(i + 1, veia.size() - 1)]
		var puxa: Vector2 = (depois - antes) / 6.0
		c.add_point(veia[i], -puxa, puxa)
	var t := PackedVector2Array()
	var n := int(c.get_baked_length())
	for i in n + 1:
		t.append(na_tela(c.sample_baked(float(i)), graus))
	return t

static func cheia_ate(pontos: PackedVector2Array, cm: float, graus: int) -> int: # quantos pontos estão cheios de sangue
	for i in pontos.size():
		if altura(pontos[i], graus) > cm:
			return i
	return pontos.size()

# ---------- o que você diz
static func normal() -> Dictionary:
	return {"altura": "nao", "pulso": "normal", "traqueia": "meio", "carocos": "nao"}

static func partes(d: Dictionary) -> Dictionary: # {parte: só os campos dela}
	var r := {}
	for p: String in CAMPOS:
		var so := {}
		for c: String in CAMPOS[p]:
			if d.has(c) and d[c] is not Array or d.get(c, []) is Array and d.get(c, []):
				so[c] = d[c]
		if so.has("altura") or so.has("pulso") or so.has("traqueia") or so.has("carocos") or so.has("onde") or so.get("axilas", "nao") == "sim":
			r[p] = so
	return r

static func por_exame(d: Dictionary, lista: Array) -> Dictionary: # {exame da lista da pessoa: a parte que lhe cabe}
	var r := {}
	var separadas := partes(d)
	for p: String in separadas:
		for e: String in VAI_PARA[p]:
			if e in lista:
				r.get_or_add(e, {}).merge(separadas[p])
				break
	return r

static func _dos_carocos(d: Dictionary) -> String:
	if not d.get("onde", []):
		return "linfonodos aumentados nas axilas" if d.get("axilas", "") == "sim" else "sem linfonodos aumentados" + (", axilas livres" if d.has("axilas") else "")
	var onde := []
	for l: String in LUGAR:
		var dir: bool = l + "_direita" in d.onde
		var esq: bool = l + "_esquerda" in d.onde
		if dir or esq:
			onde.append(LUGAR[l][1] + (", dos dois lados" if dir and esq else ", à direita" if dir else ", à esquerda"))
	return "linfonodos aumentados %s%s%s" % ["; ".join(onde), ", dolorosos" if d.get("dor", false) else "", "" if not d.has("axilas") else ", " + AXILAS[d.axilas][1]]

static func em_texto(exame: String, d: Dictionary) -> String:
	var t := []
	if d.has("altura"):
		var veias: String = ("não aparecem com a pessoa sentada" if d.altura == "nao" and d.get("sentado", false) else ALTURA[d.altura][1]) + (". O topo, a %d cm, com a cabeceira a %d graus" % [roundi(d.medida.cm), d.medida.graus] if d.has("medida") and d.altura != "nao" else "") + (". " + Abdome._maiuscula(REFLUXO[d.refluxo][1]) if d.has("refluxo") else "")
		t.append(veias if exame == VEIAS else "veias que " + veias if d.altura == "nao" else "veias " + veias)
	if d.has("pulso"):
		t.append(PULSOS[d.pulso][1] if exame == PULSO else "pulso " + PULSOS[d.pulso][1])
	if d.has("traqueia"):
		t.append("traqueia " + DESVIO[d.traqueia][1])
	if d.has("carocos") or d.has("onde") or d.has("axilas"):
		t.append(_dos_carocos(d))
	return ". ".join(t.map(func(s: String) -> String: return Abdome._maiuscula(s))) + "."

# ---------- o que havia de fato
static func verdade(pescoco: Dictionary, coracao: Dictionary) -> Dictionary:
	var p := de(pescoco)
	var jeito: String = coracao.get("pulso", "normal")
	var v := {"altura": "alta" if p.veias > ALTA else "pouco" if p.veias > 1.5 else "nao", "refluxo": "sim" if p.refluxo else "nao", "traqueia": "meio" if p.traqueia == 0 else "esquerda" if p.traqueia > 0 else "direita",
		"pulso": "irregular" if coracao.get("ritmo", "regular") != "regular" else "lento" if jeito.contains("lento") else "rapido" if jeito.contains("rápido") else "normal",
		"onde": p.nodulos.map(func(n: Dictionary) -> String: return n.onde), "doi": p.nodulos.reduce(func(m: int, n: Dictionary) -> int: return maxi(m, n.dor), 0), "axilas": "sim" if p.axilas else "nao"}
	v.alteradas = [] # as partes em que há algo a dizer
	for par: Array in [["veias", v.altura == "alta" or v.refluxo == "sim"], ["pulso", v.pulso != "normal"], ["traqueia", v.traqueia != "meio"], ["carocos", v.onde or p.axilas]]:
		if par[1]:
			v.alteradas.append(par[0])
	return v

static func nome(v: Dictionary, d: Dictionary) -> String: # o que o achado sugere, só do que você descreveu ou deixou passar
	var t := []
	if v.altura == "alta" and d.has("altura"):
		t.append("Mais de 3 cm na vertical acima do ângulo de Louis é pressão alta no átrio direito, em qualquer inclinação da cabeceira. Coração, pulmão e pericárdio são as causas a procurar. Cirrose e síndrome nefrótica costumam inchar as pernas sem encher o pescoço.")
	if v.refluxo == "sim" and d.has("altura"):
		t.append("A coluna que sobe e fica, com a mão firme na barriga por dez segundos, reforça a insuficiência cardíaca.")
	if d.has("pulso"):
		t.append({"lento": "Pulso fraco que sobe devagar, com sopro na saída do coração, sugere estenose aórtica.", "rapido": "Pulso que sobe rápido e forte combina com obstrução que só aparece no meio da batida, com regurgitação aórtica ou com coração acelerado. O sopro diz qual.", "irregular": "Pulso sem padrão, com batidas de força diferente, sugere fibrilação atrial. O eletrocardiograma confirma."}.get(v.pulso, ""))
	if v.traqueia != "meio" and d.has("traqueia"):
		t.append("Traqueia desviada com falta de ar é urgência: ar ou líquido em volume empurram para o lado sadio, e pulmão murcho puxa para o doente.")
	if d.has("carocos") or d.has("onde") or d.has("axilas"):
		if v.onde.any(func(o: String) -> bool: return o.begins_with("clavicula")):
			t.append("Caroço acima da clavícula é sinal de alerta: investigue logo, sem esperar para ver se some.")
		elif v.onde.any(func(o: String) -> bool: return o.begins_with("tras")):
			t.append("Caroços atrás do pescoço e nas axilas, com dor de garganta, aumentam a chance de mononucleose, e a infecção recente por HIV faz o mesmo desenho.")
		elif v.onde and v.doi > 1:
			t.append("Caroços dolorosos na frente valem um ponto no escore de Centor. Um ponto não é um diagnóstico.")
	return " ".join(t.filter(func(s: String) -> bool: return s != ""))

static func corrigir(exame: String, d: Dictionary, pescoco: Dictionary, coracao: Dictionary) -> Dictionary: # {vale: 0 a 1, texto}
	var v := verdade(pescoco, coracao)
	var p := de(pescoco)
	var disse := partes(d)
	var certo := []
	var t := []
	var vale := 1.0
	for parte: String in COBRE[exame]:
		if parte in v.alteradas and not disse.has(parte):
			vale -= 0.5
			t.append("Faltou examinar %s, e ali havia algo a achar." % {"veias": "as veias", "pulso": "o pulso", "traqueia": "a traqueia", "carocos": "se há caroços"}[parte])
	if disse.has("veias"):
		var alta: bool = d.altura == "alta"
		if alta == (v.altura == "alta"):
			certo.append("a altura das veias" if alta else "veias sem aumento")
			if v.altura == "pouco" and d.altura == "nao" and not d.get("sentado", false):
				vale -= 0.1
				t.append("Dava para ver um pouco, até uns %d cm acima do ângulo de Louis. É normal, mas vale contar: serve de comparação na volta." % roundi(p.veias))
		else:
			vale -= 0.6
			t.append("As veias estavam cheias até %d cm acima do ângulo de Louis. Ponha a luz de lado e, se não achar o fim da coluna, suba a cabeceira." % roundi(p.veias) if v.altura == "alta" else "As veias não passavam de 3 cm. Com a cabeceira baixa, a veia de todo mundo enche; o que vale é a altura na vertical.")
		if d.has("medida") and d.altura != "nao" and absf(d.medida.cm - p.veias) > 2.0:
			vale -= 0.15
			t.append("Você mediu %d cm, e a coluna parava em %d. Leve a régua reta, na horizontal, do fim da coluna até a que está de pé no ângulo de Louis." % [roundi(d.medida.cm), roundi(p.veias)])
		if d.has("refluxo") and d.refluxo != v.refluxo:
			vale -= 0.25
			t.append("Ao apertar a barriga, a coluna %s." % ("subia e ficava" if v.refluxo == "sim" else "subia e voltava em segundos, mesmo com a mão ainda ali"))
		elif d.has("refluxo"):
			certo.append("o que ela faz com a mão na barriga")
		elif v.altura == "alta":
			t.append("Apertar a barriga por dez segundos teria dado mais um dado.")
	if disse.has("pulso"):
		if d.pulso == v.pulso:
			certo.append("o pulso")
		else:
			vale -= 0.6
			t.append("O pulso era %s." % PULSOS[v.pulso][1])
	if disse.has("traqueia"):
		if d.traqueia == v.traqueia:
			certo.append("a traqueia")
		else:
			vale -= 0.6
			t.append("A traqueia estava %s.%s" % [DESVIO[v.traqueia][1], " De frente, a direita da pessoa fica à sua esquerda." if v.traqueia != "meio" and d.traqueia != "meio" else ""])
	if disse.has("carocos"):
		var onde: Array = d.get("onde", [])
		var falta: Array = v.onde.filter(func(o: String) -> bool: return o not in onde)
		var sobra: Array = onde.filter(func(o: String) -> bool: return o not in v.onde)
		if v.onde and not onde:
			vale -= 0.6
			t.append("Havia caroços: %s." % _dos_carocos({"onde": v.onde}).trim_prefix("linfonodos aumentados "))
		else:
			if falta:
				vale -= minf(0.2 * falta.size(), 0.5)
				t.append("Faltou %s." % _dos_carocos({"onde": falta}).trim_prefix("linfonodos aumentados "))
			if sobra:
				vale -= minf(0.3 * sobra.size(), 0.6)
				t.append("Não havia caroço %s. Pescoço de gente sadia tem bolinhas pequenas e moles, e isso não é aumento." % _dos_carocos({"onde": sobra}).trim_prefix("linfonodos aumentados "))
			if not falta and not sobra:
				certo.append("onde estavam os caroços" if v.onde else "nenhum caroço")
			if v.onde and v.doi != 1 and d.get("dor", false) != (v.doi > 1):
				vale -= 0.1
				t.append("Eles doíam ao toque." if v.doi > 1 else "Eles não doíam.")
		if d.has("axilas") and d.axilas != v.axilas:
			vale -= 0.25
			t.append("Nas axilas também havia caroços." if v.axilas == "sim" else "As axilas estavam livres.")
		elif not d.has("axilas") and v.axilas == "sim":
			vale -= 0.2
			t.append("Faltou palpar as axilas. Caroço em mais de uma região muda as hipóteses.")
	if certo:
		t.push_front("Você acertou: %s." % ", ".join(certo))
	var o_nome := nome(v, d)
	if o_nome:
		t.append(o_nome)
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}
