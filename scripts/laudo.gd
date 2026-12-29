class_name Laudo
extends RefCounted
# A folha que o laboratório manda, com todas as linhas do exame e nenhuma em destaque. As linhas e as faixas vêm de dados/laudos.json.
# O que o caso não diz é preenchido dentro da faixa, sempre igual para a mesma pessoa. "fora" serve à correção, e nunca aparece na folha.

static var dados: Dictionary = Ficha.ler("res://dados/laudos.json")

static func folha(exame: String, texto: String, quem: Dictionary, vez := 1) -> Dictionary: # quem: {id, genero, idade}. Devolve {linhas: [{nome, valor, ref, fora, nota}], obs, jejum, setor}; uma frase não tem nome
	var lido: Dictionary = dados.lidos.get(exame, {}).get(texto, {})
	var v: Dictionary = lido.get("v", {}).duplicate()
	var sexo := "m" if quem.genero == "masculino" else "f"
	var semente := "%s %s %d" % [quem.id, exame, vez]
	var modelo: Array = dados.modelos[exame].duplicate(true)
	if exame == "Hemograma":
		_hemograma(v, modelo, sexo, semente)
	elif exame == "Perfil lipídico" and v.is_empty():
		for i in range(1, 4):
			v[modelo[i].n] = _sortear(modelo[i], sexo, semente)
		v[modelo[0].n] = str(roundi(numero(v[modelo[1].n]) + numero(v[modelo[2].n]) + numero(v[modelo[3].n]) / 5.0))
	for x: Array in lido.get("extra", []):
		modelo.append({"n": x[0], "p": "ausentes", "r": x[1]})
	for r: String in lido.get("s", []):
		if not v.has(r):
			v[r] = "=Sensível"
	for r: String in lido.get("re", []):
		v[r] = ("=" if v.get("Crescimento", "").begins_with("=") else "") + "Resistente"
	if lido.has("frases"):
		modelo = modelo.filter(func(m: Dictionary) -> bool: return not m.has("s"))
		for f: String in lido.frases:
			modelo.append({"s": f})
	var linhas := []
	for m: Dictionary in modelo:
		if m.has("s"):
			linhas.append({"nome": "", "valor": m.s.trim_prefix("*"), "ref": "", "fora": m.s.begins_with("*"), "nota": ""})
			continue
		var escrito: String = v.get(m.n, "")
		var quieto := escrito.begins_with("=") # fora da faixa, e não importa
		var forte := escrito.begins_with("*") # dentro dela, e importa
		escrito = escrito.trim_prefix("=").trim_prefix("*")
		var l := {"nome": m.n, "ref": m.get("r", ""), "fora": false, "lado": 0, "nota": lido.get("notas", {}).get(m.n, "")} # "lado": abaixo ou acima da faixa, importe ou não
		if m.has("p"):
			l.valor = escrito if escrito != "" else m.p
			l.lado = int(l.valor != m.p)
			l.fora = l.valor != m.p and not quieto
		elif m.get("k", "") == "tfg":
			if quem.idade < 18:
				continue
			var t := filtracao(numero(linhas[0].valor), int(quem.idade), sexo)
			l.valor = ("%d %s" % [t, m.u]) if t < 90 else "acima de 90 " + m.u
			l.lado = -int(t < 60)
			l.fora = t < 60
		else:
			var faixa: Array = lido.ref[m.n] if lido.get("ref", {}).has(m.n) else m.f[sexo]
			var texto_do_valor := escrito if escrito != "" else _sortear(m, sexo, semente)
			var x := numero(texto_do_valor)
			l.valor = (texto_do_valor + " " + m.u).strip_edges() if texto_do_valor.left(1).is_valid_int() else texto_do_valor
			l.ref = faixa[2] if faixa.size() > 2 else m.get("r", em_faixa(faixa, int(m.c)))
			l.lado = -1 if faixa[0] != null and x < faixa[0] else 1 if faixa[1] != null and x > faixa[1] else 0
			l.fora = forte or (not quieto and l.lado != 0)
		linhas.append(l)
	if exame == "Hemograma":
		_acompanham(linhas)
	return {"linhas": linhas, "obs": lido.get("obs", ""), "jejum": int(lido.get("jejum", 10)) if exame in ["Glicemia de jejum", "Perfil lipídico"] else 0, "setor": dados.setor.get(exame, "Laboratório")}

static func _hemograma(v: Dictionary, modelo: Array, sexo: String, semente: String) -> void: # as linhas conversam entre si: o hematócrito, o número e o tamanho das hemácias saem da hemoglobina
	var por_nome := {}
	for m: Dictionary in modelo:
		por_nome[m.n] = m
	var limpo := func(n: String) -> String: return v.get(n, "").trim_prefix("=").trim_prefix("*")
	if v.has("Hematócrito") and not v.has("Hemoglobina"):
		v["Hemoglobina"] = _escrever(numero(limpo.call("Hematócrito")) * 0.335, 1)
	elif not v.has("Hemoglobina"):
		v["Hemoglobina"] = _sortear(por_nome["Hemoglobina"], sexo, semente)
	var hb := numero(limpo.call("Hemoglobina"))
	if not v.has("VCM"):
		v["VCM"] = _sortear(por_nome["VCM"], sexo, semente)
	var vcm := numero(limpo.call("VCM"))
	if not v.has("Hematócrito"): # quanto menor a hemácia, menos hemoglobina cabe nela
		v["Hematócrito"] = _escrever(hb / (0.335 if vcm >= 80 else 0.315), 1)
	var hemacias := numero(limpo.call("Hematócrito")) / vcm * 10.0
	v["Hemácias"] = _escrever(hemacias, 2)
	v["HCM"] = _escrever(hb / hemacias * 10.0, 1)
	for n: String in ["Hemácias", "HCM", "Hematócrito"]: # acompanham a hemoglobina, sem contar como outro achado, quando saem da faixa por ela
		var m: Dictionary = por_nome[n]
		var x := numero(limpo.call(n))
		if v[n].left(1).is_valid_int() and (x < m.f[sexo][0] or x > m.f[sexo][1]) and v["Hemoglobina"].begins_with("="):
			v[n] = "=" + v[n]
	if v.has("Neutrófilos") and not v.has("Linfócitos"):
		v["Linfócitos"] = str(roundi(maxf(94.0 - numero(limpo.call("Neutrófilos")), 4)))

static func _acompanham(linhas: Array) -> void: # saem da faixa puxadas por outra, e não são mais um achado
	var h := {}
	for l: Dictionary in linhas:
		h[l.nome] = l
	for par: Array in [["Hematócrito", "Hemoglobina"], ["HCM", "VCM"], ["Hemácias", "Hemoglobina"]]:
		var l: Dictionary = h[par[0]]
		var talassemia: bool = par[0] == "Hemácias" and l.lado > 0 and h["VCM"].lado < 0
		if l.nota == "" and l.lado != 0 and not talassemia:
			l.fora = false
			l.nota = "Sai da faixa junto com %s." % ("a hemoglobina" if par[1] == "Hemoglobina" else "o VCM") if l.lado == h[par[1]].lado else "Raspou no limite, e isso sozinho não muda nada."

static func sentido(exame: String, l: Dictionary) -> String: # o que a linha quer dizer quando sai da faixa, para a correção
	if l.valor == "Resistente":
		return "Este antibiótico não vai funcionar."
	var s: Variant = dados.sentidos.get(exame, {}).get(l.nome, "")
	return s if s is String else s[0 if l.lado < 0 else 1]

static func _sortear(m: Dictionary, sexo: String, semente: String) -> String: # nada a ver com a sorte do dia: o mesmo nome dá sempre o mesmo valor
	var g := RandomNumberGenerator.new()
	g.seed = hash(semente + m.n)
	return _escrever(g.randf_range(m.t[sexo][0], m.t[sexo][1]), int(m.c))

static func _escrever(x: float, casas: int) -> String:
	if casas == 0 and x >= 1000.0:
		var n := roundi(x / 10.0) * 10
		return "%d.%03d" % [n / 1000, n % 1000]
	return String.num(x, casas).pad_decimals(casas).replace(".", ",") if casas > 0 else str(roundi(x))

static func numero(t: String) -> float: # "14.200" é catorze mil; "8,2" é oito e dois décimos
	return t.replace(".", "").replace(",", ".").to_float()

static func em_faixa(f: Array, casas: int) -> String:
	var a := "" if f[0] == null else _escrever(f[0], casas)
	var b := "" if f[1] == null else _escrever(f[1], casas)
	return "%s a %s" % [a, b] if a != "" and b != "" else "até " + b if b != "" else a + " ou mais"

static func filtracao(creatinina: float, idade: int, sexo: String) -> int: # CKD-EPI de 2021, em mL/min por 1,73 m²
	var k := 0.7 if sexo == "f" else 0.9
	var a := -0.241 if sexo == "f" else -0.302
	return roundi(142.0 * pow(minf(creatinina / k, 1.0), a) * pow(maxf(creatinina / k, 1.0), -1.2) * pow(0.9938, idade) * (1.012 if sexo == "f" else 1.0))

static func chave(exame: String, vez: int) -> String:
	return exame if vez < 2 else "%s#%d" % [exame, vez]

static func exame_de(c: String) -> String:
	return c.get_slice("@", 0).get_slice("#", 0)

static func nome(c: String) -> String: # como a chave aparece na tela
	return "%s, nova coleta" % exame_de(c) if c.contains("@") else "%s, %sª coleta" % [exame_de(c), c.get_slice("#", 1)] if c.contains("#") else exame_de(c)

static func marcadas(f: Dictionary, marcas: Array) -> String: # o que você circulou, por extenso
	var saida := []
	for i: float in marcas:
		var l: Dictionary = f.linhas[int(i)]
		saida.append(l.valor.trim_suffix(".") if l.nome == "" else "%s %s" % [_minusculo(l.nome), _minusculo(l.valor) if not l.valor.begins_with("Escherichia") else l.valor])
	return "; ".join(saida)

static func _minusculo(t: String) -> String: # só a primeira letra, e nunca numa sigla
	return t if t.length() < 2 or t[1] == t[1].to_upper() else t[0].to_lower() + t.substr(1)
