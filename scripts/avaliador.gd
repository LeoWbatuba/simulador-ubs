class_name Avaliador
extends RefCounted
# Comenta a consulta encerrada em quatro blocos. Separa processo de desfecho: acertar sem investigar vale pouco,
# e a melhora no retorno entra à parte. Quantidade não vale ponto: excesso é apontado em "evitar".
# O texto vai para o arquivo do prontuário. A devolutiva na tela usa o "mapa", com os mesmos comentários em pedaços.

const PESOS := {"dados": 25, "diagnostico": 30, "seguranca": 20, "plano": 25}
const NOMES := {"dados": "Dados colhidos", "diagnostico": "Diagnóstico", "seguranca": "Segurança", "plano": "Plano"}
const PENA := 0.35 # cada conduta a evitar tira isto da parte de plano
const PENA_DA_RECEITA := 0.12 # cada remédio certo escrito de um jeito que não funciona
const DESFECHO := {"melhor": 3, "igual": 0, "pior": -3}
const BOA := 70
const OUTRA_ORIGEM := { # para a resposta que o caso não comenta
	"passei": "Nada do que você receitou explica esta volta.", "sem_fim": "Não havia remédio correndo sem data.", "faltou_remedio": "Não foi remédio que faltou.",
	"exame": "Nenhum exame, feito ou esquecido, mudaria isto.", "pergunta": "Mais uma pergunta, naquele dia, não mudaria isto.", "explicar": "Explicar melhor não mudaria isto.",
	"volta": "Marcar volta teria mostrado isto antes. Não teria evitado.", "curso": "A doença tem o curso dela, mas desta vez houve uma causa que dava para evitar."}
const ACERTOU := {"chamar": "Ligar quando o resultado chegou: %s", "repetir": "Pedir outra coleta: %s", "hospital": "Mandar para o hospital assim que chegou: %s"}

static func avaliar(f: Ficha, conduta: Dictionary) -> Dictionary:
	var a: Dictionary = f.caso.get("avaliacao", {})
	if a.is_empty():
		return {}
	conduta = f.completa(conduta)
	var notas := {}
	var t := {"dados": [], "diagnostico": [], "seguranca": [], "plano": []}
	_dados(a, f, notas, t.dados)
	_diagnostico(a, f, conduta, notas, t.diagnostico)
	var folhas := resultados(f)
	a = a.merged({"seguranca": a.get("seguranca", []) + _dos_resultados(folhas)}, true)
	_itens("seguranca", a.seguranca, f, conduta, notas, t.seguranca)
	_itens("plano", a.get("plano", []), f, conduta, notas, t.plano)
	for e: Dictionary in a.get("evitar", []):
		if Regra.vale(e.quando, conduta, f.perguntas):
			notas.plano = maxf(notas.get("plano", 1.0) - PENA, 0.0)
			t.plano.append("A evitar: %s. %s" % [e.texto, e.porque])
	for x: Dictionary in _receitas(f, conduta):
		var g: Array = x.falhas.filter(func(y: Dictionary) -> bool: return y.grave)
		if g:
			notas.plano = maxf(notas.get("plano", 1.0) - PENA_DA_RECEITA, 0.0)
			t.plano.append("Na receita de %s: %s Ficaria: %s" % [x.nome.to_lower(), " ".join(g.map(func(y: Dictionary) -> String: return y.titulo.trim_suffix("?").trim_suffix(".") + (": falta dizer." if y.titulo.ends_with("?") else ".") )), x.certo])
	var soma := 0.0
	var peso := 0.0
	for k: String in notas:
		soma += notas[k] * PESOS[k]
		peso += PESOS[k]
	var total := roundi(soma / peso * 100.0)
	var ganho := roundi((total - 50) / 10.0)
	var linhas := ["Consulta %s: %d de 100." % ["sólida" if total >= 85 else "boa, com lacunas" if total >= BOA else "com lacunas importantes" if total >= 45 else "frágil", total], ""]
	for k: String in PESOS:
		if notas.has(k):
			linhas.append("%s: %d%%" % [NOMES[k].to_upper(), roundi(notas[k] * 100)])
			linhas.append_array(t[k].map(func(x: String) -> String: return "- " + x))
			linhas.append("")
	if f.retorno():
		var d: int = DESFECHO[f.caso.desfecho]
		ganho += d
		linhas.append("DESFECHO")
		linhas.append({"melhor": "- A pessoa voltou melhor.", "igual": "- A pessoa voltou sem grande mudança.", "pior": "- A pessoa voltou pior."}[f.caso.desfecho] + " Isso não prova que a conduta anterior estava certa ou errada: uma pessoa só não é um ensaio clínico.")
		linhas.append("")
	if f.caso.has("origem"):
		linhas.append("DE ONDE VEIO ESTA VOLTA")
		linhas.append_array(_origens(f, conduta).map(func(o: Dictionary) -> String: return "- %s: %s. %s" % ["Faltou ver" if o.estado == "esquecida" else "Você respondeu", o.nome.to_lower(), o.texto]))
		linhas.append("")
	if a.has("nota"):
		linhas.append(a.nota)
		linhas.append("")
	for par: String in _comparar(f):
		linhas.append_array(["COMPARE", "- " + par, ""])
	linhas.append("Prestígio na comunidade: %+d." % ganho)
	return {"total": total, "prestigio": ganho, "boa": total >= BOA and notas.get("diagnostico", 1.0) >= 0.5, "texto": "\n".join(linhas), "mapa": _mapa(a, f, conduta, notas, t, folhas)}

# ---------- a devolutiva na tela
static func _mapa(a: Dictionary, f: Ficha, c: Dictionary, notas: Dictionary, t: Dictionary, folhas: Array) -> Dictionary:
	var m := {"notas": {}, "resumos": {}, "hipoteses": _hipoteses(a, c), "achados": [], "ligas": [], "itens": [], "comparar": _comparar(f), "nota": a.get("nota", ""), "receita": _receitas(f, c), "resultados": folhas}
	for k: String in notas:
		m.notas[k] = roundi(notas[k] * 100)
		m.resumos[k] = " ".join(t[k])
	if f.retorno():
		m.desfecho = f.caso.desfecho
	if f.caso.has("origem"):
		m.caminho = _caminho(f)
		m.origens = _origens(f, c)
		m.origem = f.caso.origem.texto
	for h: Dictionary in m.hipoteses: # sem mapa no caso, as linhas só dizem que o achado ajuda a decidir
		var pesos: Array = a.get("mapa", {}).get(h.nome, [])
		if not a.has("mapa"):
			pesos = (a.get("dados", []) + a.get("dados_do_exame", []) if h.nome == a.get("principal", {"": 0}).keys()[0].trim_suffix(" (confirmado)") else a.get("diferenciais", {}).get(h.nome, {}).get("pista", [])).map(func(x: String) -> String: return "=" + x)
		for p: String in pesos:
			m.ligas.append([p.substr(1), h.nome, p[0]])
	var vistos := []
	for l: Array in m.ligas:
		if l[0] not in vistos:
			vistos.append(l[0])
			m.achados.append(_achado(l[0], f))
	for e: String in f.descritos: # o que você descreveu volta comentado, mesmo quando não decidia o caso
		if e not in vistos and m.achados:
			m.achados.append(_achado(e, f))
	for bloco: String in ["seguranca", "plano"]:
		for i: Dictionary in a.get(bloco, []):
			m.itens.append({"tipo": "feito" if _cumpriu(i, c, f) else "faltou", "bloco": bloco, "texto": i.texto, "porque": i.porque})
	for i: Dictionary in a.get("evitar", []):
		if Regra.vale(i.quando, c, f.perguntas):
			m.itens.append({"tipo": "evitar", "bloco": "plano", "texto": i.texto, "porque": i.porque})
	return m

static func _origens(f: Ficha, c: Dictionary) -> Array: # o que você respondeu a "de onde veio esta volta", comentado: [{nome, estado, texto}]
	var o: Dictionary = f.caso.origem
	var nomes: Dictionary = Ficha.ler("res://dados/condutas.json").origens
	var suas: Array = c.get("origem", [])
	var saida := suas.map(func(x: String) -> Dictionary: return {"nome": nomes[x], "estado": "certa" if x in o.certas else "parcial" if x in o.aceita else "errada", "texto": o.texto if x in o.certas else o.porque.get(x, OUTRA_ORIGEM[x])})
	return saida + o.certas.filter(func(x: String) -> bool: return x not in suas).map(func(x: String) -> Dictionary: return {"nome": nomes[x], "estado": "esquecida", "texto": o.texto})

static func _caminho(f: Ficha) -> Array: # o que se fez em cada consulta até hoje, com o que trouxe a pessoa de volta em destaque
	var o: Dictionary = f.caso.origem
	var saida := []
	for n in range(1, f.numero):
		var c := f._conduta_de(n)
		var data := f._data_de(n)
		var ate: String = f._data_de(n + 1) if n + 1 < f.numero else f.data
		var solta := int(c.get("retorno", 0)) == 0
		var itens := []
		for par: Array in [[c.get("remedios", {}).keys(), "plano"], [c.get("em_uso", {}).keys().filter(func(r: String) -> bool: return c.em_uso[r] != "Manter"), "plano"], [c.get("exames", []), "exames"], [c.get("cuidados", []), "seguranca"]]:
			for x: String in par[0]:
				var nome: String = "%s: %s" % [c.em_uso[x], x.to_lower()] if x not in c.get("remedios", {}) and c.get("em_uso", {}).has(x) else x
				itens.append({"nome": nome, "icone": par[1], "estado": "evitar" if x in o.fez else "extra", "texto": ("Tem a ver com a volta de hoje. " + o.texto) if x in o.fez else "Foi em %s." % Agenda.curta(data)})
		if n == f.numero - 1: # o que ficou de fora na última vez
			for x: String in o.faltou:
				if x != "Retorno marcado" and range(1, f.numero).all(func(k: int) -> bool: return x not in f._conduta_de(k).get("cuidados", []) + f._conduta_de(k).get("exames", [])):
					itens.append({"nome": x, "icone": "interrogacao", "estado": "faltou", "texto": "Ficou de fora. " + o.texto})
		itens.append({"nome": "Sem volta marcada" if solta else "Volta em %d dias" % c.retorno, "icone": "agenda", "estado": "evitar" if solta and "Retorno marcado" in o.faltou else "extra",
			"texto": ("Tem a ver com a volta de hoje. " + o.texto) if solta and "Retorno marcado" in o.faltou else "Saiu sem data para voltar." if solta else "Saiu com data para voltar."})
		saida.append({"data": data, "dias": Agenda.entre(data, ate), "marcada": not solta, "itens": itens})
	return saida + [{"data": f.data, "dias": 0, "marcada": true, "itens": []}]

static func _receitas(f: Ficha, c: Dictionary) -> Array: # a folha corrigida: [{nome, titulo, frase, certo, falhas: [{titulo, porque, grave}]}]
	var saida := []
	for r: String in c.leitura:
		var l: Dictionary = c.receitas[r]
		var graves := Receita.graves(r, c.leitura[r], f.caso)
		var certo := Receita.modelo(r, f.caso, l)
		saida.append({"nome": r, "titulo": Receita.titulo(r, l), "frase": Receita.frase(r, l, f.caso, "____"), "certo": Receita.titulo(r, certo) + ". " + Receita.frase(r, certo, f.caso),
			"falhas": c.leitura[r].map(func(x: String) -> Dictionary: return {"titulo": Receita.FALHAS[x][0], "porque": Receita.FALHAS[x][1], "grave": x in graves})})
	return saida

static func resultados(f: Ficha) -> Array: # as folhas que chegaram até hoje, com o que você circulou e fez: [{chave, nome, estado, texto, linhas, marcas, obs, fechada, item, ok, porque}]
	var saida := []
	for c: String in f.laudos:
		var l: Dictionary = f.laudos[c]
		var folha := f.folha_do_laudo(c)
		var nome := Laudo.exame_de(c)
		var dias := Agenda.entre(l.chega, f.data)
		var x := {"chave": c, "nome": Laudo.nome(c), "linhas": folha.linhas, "obs": folha.obs, "marcas": l.marcas, "item": "", "ok": true, "fechada": false, "porque": l.devia.porque, "estado": "extra"}
		for y: Dictionary in folha.linhas:
			if y.fora:
				y.nota = (Laudo.sentido(nome, y) + " " + y.nota).strip_edges()
		var parada: bool = dias > 0 and l.fez in ["", "esperar"]
		if l.fez != "":
			x.texto = "Chegou em %s. Você leu em %s e %s." % [Agenda.curta(l.chega).left(5), Agenda.curta(l.visto).left(5), {"esperar": "guardou para o retorno", "chamar": "mandou chamar", "repetir": "pediu outra coleta", "hospital": "mandou para o hospital"}[l.fez]]
		elif dias > 0:
			x.texto = "Chegou em %s e ficou %s na bandeja, sem ninguém ler." % [Agenda.curta(l.chega).left(5), "1 dia" if dias == 1 else "%d dias" % dias]
		else:
			x.texto = "Chegou no dia da consulta."
		if l.fez != "" and l.fez in l.devia.serve:
			x.estado = "feito"
			if "esperar" not in l.devia.serve:
				x.item = ACERTOU[l.fez] % nome
		elif parada and f._urgente(l, dias):
			x.merge({"estado": "faltou", "ok": false, "item": ACERTOU["hospital" if "hospital" in l.devia.serve else "chamar"] % nome}, true)
		elif l.fez == "chamar" and "esperar" in l.devia.serve:
			x.merge({"estado": "parcial", "porque": "Dava para esperar a volta. Telefonema do posto assusta, e ocupa a vaga de quem precisa vir antes. " + l.devia.porque}, true)
		elif l.fez == "hospital":
			x.merge({"estado": "evitar", "porque": "Não era caso de hospital. " + l.devia.porque}, true)
		elif l.fez == "repetir":
			x.merge({"estado": "parcial", "porque": "Essa amostra não tinha defeito. Outra picada ia dizer a mesma coisa. " + l.devia.porque}, true)
		elif l.fez == "chamar" and "hospital" in l.devia.serve:
			x.merge({"estado": "faltou", "ok": false, "item": ACERTOU.hospital % nome}, true)
		elif l.fez == "esperar": # o certo era outra coisa, e a volta estava perto
			x.estado = "parcial"
		if l.visto == "":
			x.merge({"estado": "faltou", "fechada": true, "porque": "%s A consulta acabou com a folha fechada." % l.devia.porque}, true)
		x.porque = x.porque.strip_edges()
		saida.append(x)
	return saida

static func _dos_resultados(folhas: Array) -> Array: # o que conta em segurança: o que havia a fazer antes da volta, e não deixar folha fechada
	var saida := folhas.filter(func(x: Dictionary) -> bool: return x.item != "").map(func(x: Dictionary) -> Dictionary: return {"texto": x.item, "porque": x.porque, "quando": x.ok})
	var fechadas := folhas.filter(func(x: Dictionary) -> bool: return x.fechada).map(func(x: Dictionary) -> String: return x.nome)
	if fechadas:
		saida.append({"texto": "Abrir os resultados: %s" % ", ".join(fechadas), "porque": "Estavam no computador, e a consulta acabou sem ninguém ler. Quem pede o exame responde por ele.", "quando": false})
	return saida

static func _hipoteses(a: Dictionary, c: Dictionary) -> Array: # [{nome, estado, texto}]; estados: certa, parcial, errada, esquecida, considerada, faltou, extra
	if not a.has("principal"):
		return []
	var certo: String = a.principal.keys()[0]
	var escolha: String = c.principal + (" (confirmado)" if c.get("certeza", "") == "Confirmado" else "")
	var aceito: Dictionary = a.principal.get(escolha, a.principal.get(c.principal, {"vale": 0.0}))
	var esperados: Dictionary = a.get("diferenciais", {})
	var saida := []
	if aceito.vale >= 1.0:
		saida.append({"nome": certo.trim_suffix(" (confirmado)"), "estado": "certa", "texto": a.porque})
	else:
		saida.append({"nome": certo.trim_suffix(" (confirmado)"), "estado": "esquecida", "texto": "Era a hipótese mais sustentada. " + a.porque})
		if c.principal != saida[0].nome:
			saida.append({"nome": c.principal, "estado": "parcial" if aceito.vale > 0 else "errada", "texto": "Sua hipótese principal. " + (aceito.get("nota", "") if aceito.vale > 0 else esperados.get(c.principal, {}).get("porque", "Os dados deste caso apontam para outro lado."))})
		else:
			saida[0].merge({"estado": "parcial", "texto": aceito.get("nota", "") + " " + a.porque}, true)
	var ja := saida.map(func(h: Dictionary) -> String: return h.nome)
	for d: String in esperados:
		if d not in ja:
			var viu: bool = d in c.get("diferenciais", []) or d == c.principal
			saida.append({"nome": d, "estado": "considerada" if viu else "faltou", "texto": ("" if viu else "Faltou considerar. ") + esperados[d].porque})
			ja.append(d)
	for d: String in c.get("diferenciais", []):
		if d not in ja and saida.size() < 9:
			saida.append({"nome": d, "estado": "extra", "texto": "Você considerou. O jogo não tem comentário sobre ela neste caso."})
	return saida

static func _achado(id: String, f: Ficha) -> Dictionary: # {id, nome, estado, texto}
	for q: Dictionary in f.todas_as_perguntas():
		if q.id == id:
			if id in f.perguntas:
				var dito := q.merged(q.jeitos[int(f.jeitos_usados.get(id, 0))], true) if q.has("jeitos") else q
				return {"id": id, "nome": q.rotulo, "estado": "feito", "texto": "\"%s\"" % dito.resposta}
			var fechou: bool = id in f.mal_perguntadas
			return {"id": id, "nome": q.rotulo, "estado": "fechado" if fechou else "faltou",
				"texto": "Você perguntou de um jeito que fechou a resposta. Havia outro jeito de chegar lá." if fechou else "Você não perguntou: \"%s\"" % (q.pergunta if q.pergunta != "" else q.jeitos[0].pergunta)}
	if f.examinou(id):
		return {"id": id, "nome": id, "estado": "feito", "texto": " ".join(f.achados.filter(func(x: String) -> bool: return x.begins_with(id + ":") or x.begins_with(id + " ")).map(func(x: String) -> String: return x.trim_prefix(id + ": "))) + (_tecnica_da_pressao(f) if id == "PA" else _queda_ao_levantar(f) if id == Ficha.EM_PE else " " + f.comparar_descrito(id).texto if f.descritos.has(id) else "")}
	return {"id": id, "nome": id, "estado": "faltou", "texto": "Você não mediu." if id == "PA" else "Você não examinou."}

static func _queda_ao_levantar(f: Ficha) -> String:
	if f.em_pe.is_empty():
		return ""
	var real: Dictionary = f.caso.em_pe
	var t := " A verdadeira era %d/%d." % [real.s, real.d] if absf(f.em_pe.s - real.s) > 8 or absf(f.em_pe.d - real.d) > 8 else ""
	var s: int = f.caso.pressao.sistolica - real.s
	var d: int = f.caso.pressao.diastolica - real.d
	return t + (" Da cadeira para o pé, caiu %d na máxima e %d na mínima. A partir de 20 ou de 10, é hipotensão postural." % [s, d] if s >= 20 or d >= 10 else " Da cadeira para o pé, quase não mudou.")

static func _tecnica_da_pressao(f: Ficha) -> String:
	if f.medidas.is_empty():
		return ""
	var real: Dictionary = f.caso.pressao
	var m: Dictionary = f.medidas[-1]
	var longe: bool = absf(m.s - real.sistolica) > 8 or absf(m.d - real.diastolica) > 8
	return ("." if longe or m.tecnica else "") + (" A pressão verdadeira era %d/%d." % [real.sistolica, real.diastolica] if longe else "") + "".join(m.tecnica.map(func(t: String) -> String: return " " + t))

static func _comparar(f: Ficha) -> Array: # duas pessoas com a mesma queixa e condutas diferentes, se a outra já passou por você
	if f.retorno():
		return []
	return Ficha.ler("res://dados/pacientes.json").pares.filter(func(p: Dictionary) -> bool:
		return f.caso.id in p.ids and p.ids.all(func(id: String) -> bool:
			return id == f.caso.id or Ficha.ler("%s/%s/consulta_1.json" % [f.pasta.get_base_dir(), id]).has("conduta"))).map(func(p: Dictionary) -> String: return p.texto)

static func _dados(a: Dictionary, f: Ficha, notas: Dictionary, t: Array) -> void:
	var chave: Array = a.get("dados", [])
	var exames: Array = a.get("dados_do_exame", [])
	if chave.is_empty():
		return
	var faltam := chave.filter(func(id: String) -> bool: return id not in f.perguntas)
	var sem_exame := exames.filter(func(e: String) -> bool: return not f.examinou(e))
	var faltou := float(faltam.size() + sem_exame.size())
	for e: String in f.descritos: # descrever errado pesa quando o exame decide o caso, e um pouco quando não decide
		faltou += (1.0 - f.comparar_descrito(e).vale) * (1.0 if e in exames else 0.5)
	notas.dados = 1.0 - faltou / (chave.size() + exames.size())
	var fechadas := faltam.filter(func(id: String) -> bool: return id in f.mal_perguntadas)
	if fechadas:
		t.append("Perguntou de um jeito que não deixou a pessoa contar: %s." % ", ".join(fechadas.map(func(id: String) -> String: return rotulo(f, id).to_lower())))
	t.append("Faltou perguntar: %s." % ", ".join(faltam.map(func(id: String) -> String: return rotulo(f, id).to_lower())) if faltam else "Você fez as perguntas que sustentam o raciocínio.")
	if sem_exame:
		t.append("Faltou examinar: %s." % ", ".join(sem_exame.map(func(e: String) -> String: return e.to_lower())))

static func _diagnostico(a: Dictionary, f: Ficha, c: Dictionary, notas: Dictionary, t: Array) -> void:
	if not a.has("principal"):
		return
	var aceitos: Dictionary = a.principal
	var escolha: String = c.principal + (" (confirmado)" if c.get("certeza", "") == "Confirmado" else "")
	var aceito: Dictionary = aceitos.get(escolha, aceitos.get(c.principal, {"vale": 0.0}))
	var valor: float = aceito.vale
	var certo: String = aceitos.keys()[0]
	if valor >= 1.0:
		t.append("Principal: %s. É a hipótese que melhor explica o quadro." % c.principal)
	elif valor > 0:
		t.append("Principal: %s. Acerto parcial. %s" % [c.principal, aceito.get("nota", "")])
	else:
		t.append("Principal: %s. A hipótese mais sustentada pelos dados era %s." % [c.principal, certo.trim_suffix(" (confirmado)").to_lower()])
	t.append(a.porque)
	var esperados: Dictionary = a.get("diferenciais", {})
	if esperados.is_empty():
		notas.diagnostico = valor
		return
	var escolhidos: Array = c.get("diferenciais", [])
	var acertos := 0
	for d: String in esperados:
		var e: Dictionary = esperados[d]
		if d in escolhidos or d == c.principal:
			acertos += 1
			t.append("Considerado: %s. %s" % [d, e.porque])
		else:
			var viu: Array = e.get("pista", []).filter(func(id: String) -> bool: return id in f.perguntas or f.examinou(id))
			var pista := ""
			if viu:
				pista = " Você tinha a pista em \"%s\"." % rotulo(f, viu[0])
			elif e.get("pista", []):
				pista = " A pista estava em \"%s\", que você não %s." % [rotulo(f, e.pista[0]), "mediu" if e.pista[0] == "PA" else "examinou" if f.caso.exame.has(e.pista[0]) else "perguntou"]
			t.append("Faltou considerar: %s. %s%s" % [d, e.porque, pista])
	notas.diagnostico = 0.5 * valor + 0.5 * minf(acertos / minf(esperados.size(), 3.0), 1.0)

static func _itens(bloco: String, itens: Array, f: Ficha, c: Dictionary, notas: Dictionary, t: Array) -> void:
	if itens.is_empty():
		return
	var feitos := 0
	for i: Dictionary in itens:
		var ok := _cumpriu(i, c, f)
		feitos += int(ok)
		t.append("%s: %s. %s" % ["Feito" if ok else "Faltou", i.texto, i.porque])
	notas[bloco] = float(feitos) / itens.size()

static func _cumpriu(i: Dictionary, c: Dictionary, f: Ficha) -> bool:
	return i.quando if i.quando is bool else Regra.vale(i.quando, c, f.perguntas)

static func rotulo(f: Ficha, id: String) -> String:
	for q: Dictionary in f.todas_as_perguntas():
		if q.id == id:
			return q.rotulo
	return "Pressão" if id == "PA" else id
