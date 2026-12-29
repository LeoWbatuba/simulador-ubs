class_name Receita
extends RefCounted
# A receita escrita. Cada linha diz quanto, quando, por quantos dias, e a pessoa segue ao pé da letra.
# linha = {ap: apresentação, n: quantas por vez, quando: ["manhã", "noite"] ou ["8h"], ["1 vez"], ["única"], se: só se precisar, max: por dia, dias, comida: "", "jejum" ou "com"}
# dias: 0 é em branco, ATE_VOLTAR e CONTINUO são escolhas. As doses vêm de gerador/receitas.py; o raciocínio está em docs/casos/receita-escrita.md.

static var remedios: Dictionary = Ficha.ler("res://dados/receitas.json")

const ATE_VOLTAR := -1
const CONTINUO := -2
const TURNOS := {"manhã": ["de manhã", 7], "almoço": ["depois do almoço", 13], "noite": ["à noite, ao deitar", 22]}
const HORAS := {"4h": [2, 6, 10, 14, 18, 22], "6h": [0, 6, 12, 18], "8h": [6, 14, 22], "12h": [8, 20]}
const VERBOS := {"pela boca": "Tomar", "debaixo da língua": "Pôr debaixo da língua", "para inalar": "Inalar", "no nariz": "Aplicar", "dentro da vagina": "Aplicar", "no músculo": "Aplicar, na UBS,"}
const MOTIVO := {"dor": "se tiver dor ou febre", "crise": "se der dor no peito", "falta de ar": "se faltar ar", "asma": "se faltar ar", "cólica": "se tiver cólica", "diarreia": "se tiver diarreia", "enjoo": "se tiver enjoo", "tosse": "se tiver tosse", "sono": "se não conseguir dormir"}
const POTE := {"jato": "1 frasco", "jato em cada narina": "1 frasco", "inalação": "1 frasco", "gota": "1 frasco", "mL": "1 frasco", "aplicador cheio": "1 bisnaga"} # o que não se conta de um em um
const PAPEIS := {"azul": "Notificação azul, vale 30 dias.", "controle": "Controle especial, em 2 vias.", "antibiótico": "Em 2 vias. Vale 10 dias.", "": ""}
# o que a leitura encontra: [o que falta, em poucas palavras; por que importa]
const FALHAS := {
	"sem_quando": ["De quanto em quanto tempo?", "Sem o intervalo, a pessoa inventa um. Uns tomam quando lembram, outros quando dói."],
	"sem_dias": ["Por quantos dias?", "Sem prazo, há dois finais: ela para quando melhora, ou não para nunca. Nenhum dos dois é o que você quis."],
	"sem_prazo": ["Até quando?", "Em remédio de todo dia, o prazo é a data de reavaliar. Sem ela, a caixa acaba e ninguém sabe se era para seguir."],
	"continuo": ["“Uso contínuo” não é prazo", "O protocolo nacional de segurança na prescrição pede uma duração. Muita gente lê “para sempre” e se assusta."],
	"pouco": ["Dose baixa", "Do jeito que está escrito, o remédio não chega à dose que funciona. Vai parecer que ele falhou."],
	"muito": ["Dose alta demais", "Do jeito que está escrito, passa do que se usa. A pessoa segue o papel."],
	"curto": ["Poucos dias", "O tratamento termina antes da doença. A melhora dos primeiros dias engana os dois."],
	"longo": ["Dias demais", "Passado o prazo, o risco continua e o benefício acaba."],
	"se_precisar": ["Este é de todo dia", "“Se precisar” num remédio de todo dia quer dizer: só nos dias ruins. Sobra caixa, e parece que não funciona."],
	"todo_dia": ["Este é só na crise", "Escrito para todo dia, vira remédio diário. Os efeitos ruins vêm sem necessidade."],
	"sem_teto": ["No máximo quantos por dia?", "“Se doer”, sem um máximo, manda tomar de novo sempre que dói. Um “se necessário” pede dose, intervalo, máximo e motivo."],
	"era_unica": ["Este é dose única", "Dividido em dias, não chega à quantidade que resolve de uma vez."],
	"hora": ["A hora importa", "Este remédio tem hora melhor, pelo que faz nas horas seguintes."],
	"hora_vaga": ["Em que hora?", "“Uma vez por dia” deixa a hora com a pessoa. Quase sempre dá no mesmo. Neste remédio, não."],
	"comida": ["Com ou sem comida?", "O que está no estômago muda quanto deste remédio é absorvido, ou quanto ele irrita."],
}
const GRAVES := ["sem_quando", "sem_dias", "pouco", "muito", "curto", "longo", "se_precisar", "todo_dia", "sem_teto", "era_unica"]

static func nova() -> Dictionary: # a folha em branco
	return {"ap": 0, "n": 1, "quando": [], "se": false, "max": 0, "dias": 0, "comida": ""}

static func de(r: String) -> Dictionary:
	return remedios[r]

static func modelo(r: String, caso := {}, l := {}) -> Dictionary: # uma forma certa de escrever, para esta pessoa; com o que você escreveu, a mais parecida
	return (_usos(r, caso)[0] if l.is_empty() else _parecido(r, l, caso, 0)).modelo.duplicate(true)

static func na_ubs(r: String) -> bool: # aplicado por você ou pela enfermagem
	return remedios[r].via == "no músculo"

# ---------- o que está escrito
static func unidade(r: String, n: float) -> String:
	return "%s %s" % [numero(n), remedios[r].forma[0 if n <= 1 else 1]]

static func numero(n: float) -> String:
	return str(int(n)) if is_equal_approx(n, roundf(n)) else str(n).replace(".", ",")

static func quando_em_texto(l: Dictionary) -> String:
	if l.quando.is_empty():
		return ""
	if l.quando[0] == "única":
		return "em dose única, hoje"
	if l.quando[0] == "1 vez":
		return "1 vez por dia"
	if HORAS.has(l.quando[0]):
		var h := int(l.quando[0])
		return "de %d em %d horas" % [h, h]
	var t: Array = TURNOS.keys().filter(func(x: String) -> bool: return x in l.quando).map(func(x: String) -> String: return TURNOS[x][0])
	return t[0] if t.size() == 1 else ", ".join(t.slice(0, -1)).replace("à noite, ao deitar", "à noite") + " e " + t[-1]

static func dias_em_texto(dias: int) -> String:
	return "" if dias == 0 else "até a próxima consulta" if dias == ATE_VOLTAR else "uso contínuo" if dias == CONTINUO else "por %d dias" % dias if dias > 1 else "por 1 dia"

static func motivo(r: String, caso := {}) -> String:
	return MOTIVO.get(_usos(r, caso)[0].nome, "se precisar") if _usos(r, caso)[0].modo != "todo_dia" else "se precisar"

static func como(r: String, l: Dictionary, caso := {}, lacuna := "") -> String: # a frase da folha. A lacuna mostra o que ficou em branco
	var partes := [unidade(r, l.n)]
	var q := quando_em_texto(l)
	if q != "" or not l.se:
		partes.append(q if q != "" else lacuna)
	if l.comida != "":
		partes.append("em jejum" if l.comida == "jejum" else "com comida")
	if l.se:
		partes.append(motivo(r, caso))
		partes.append("no máximo %s por dia" % unidade(r, l.max) if l.max > 0 else "no máximo %s por dia" % lacuna if lacuna != "" else "")
	if not _unica(l):
		if not l.se and q != "" and l.quando[0] not in HORAS and l.quando[0] != "1 vez":
			partes.append("todos os dias")
		var d := dias_em_texto(l.dias)
		partes.append(d if d != "" else "por %s dias" % lacuna if lacuna != "" else "")
	return ", ".join(partes.filter(func(x: String) -> bool: return x != ""))

static func frase(r: String, l: Dictionary, caso := {}, lacuna := "") -> String:
	return "%s %s." % [VERBOS[remedios[r].via], como(r, l, caso, lacuna)]

static func titulo(r: String, l: Dictionary) -> String:
	return "%s %s" % [r, remedios[r].ap[l.ap][0]]

static func resumo(r: String, l: Dictionary, caso := {}) -> String: # o que fica na conduta, depois do nome do remédio
	return "%s: %s" % [remedios[r].ap[l.ap][0], como(r, l, caso)]

static func quantidade(r: String, l: Dictionary, retorno := 0) -> String: # quanto a farmácia entrega
	if _unica(l):
		return unidade(r, l.n)
	var dias := _dias(l, retorno)
	var por_dia: float = l.max if l.se and l.max > 0 else l.n * vezes(l)
	return "" if dias <= 0 or por_dia <= 0 else POTE.get(remedios[r].forma[0], unidade(r, ceilf(por_dia * dias)))

static func papel(r: String) -> String: # em que tipo de receita ele sai
	return PAPEIS[remedios[r].tarja]

# ---------- contas
static func _unica(l: Dictionary) -> bool:
	return l.quando == ["única"]

static func _dias(l: Dictionary, retorno: int) -> int:
	return retorno if l.dias == ATE_VOLTAR else 30 if l.dias == CONTINUO else int(l.dias)

static func vezes(l: Dictionary) -> int:
	return 0 if l.quando.is_empty() else HORAS[l.quando[0]].size() if HORAS.has(l.quando[0]) else l.quando.size()

static func horas(l: Dictionary) -> Array: # em que horas a pessoa toma, lendo ao pé da letra; vazio quando o papel não diz
	if l.quando.is_empty() or l.quando[0] in ["1 vez", "única"]:
		return []
	return HORAS[l.quando[0]] if HORAS.has(l.quando[0]) else TURNOS.keys().filter(func(t: String) -> bool: return t in l.quando).map(func(t: String) -> int: return TURNOS[t][1])

static func _usos(r: String, caso: Dictionary) -> Array: # os usos que servem a esta pessoa
	var qual: Variant = caso.get("receita", {}).get(r, "")
	var troca := {}
	if qual is Dictionary:
		troca = qual
		qual = troca.uso
	var saida: Array = remedios[r].usos.filter(func(u: Dictionary) -> bool: return qual == "" or u.nome == qual)
	return saida.map(func(u: Dictionary) -> Dictionary: return u.merged(troca, true))

# ---------- como a pessoa lê
static func falhas(r: String, l: Dictionary, caso := {}, retorno := 0) -> Array: # o que há de errado no papel, pelo uso que mais se parece com ele
	return _falhas(r, l, _parecido(r, l, caso, retorno), retorno)

static func _parecido(r: String, l: Dictionary, caso: Dictionary, retorno: int) -> Dictionary:
	var usos := _usos(r, caso)
	var pesos := usos.map(func(u: Dictionary) -> int: return _peso(_falhas(r, l, u, retorno)))
	return usos[pesos.find(pesos.min())]

static func _peso(f: Array) -> int:
	return f.reduce(func(s: int, x: String) -> int: return s + (10 if x in GRAVES else 1), 0)

static func _falhas(r: String, l: Dictionary, u: Dictionary, retorno: int) -> Array:
	var f := []
	var por_vez: float = l.n * remedios[r].ap[l.ap][1]
	if u.modo == "unica":
		if not _unica(l):
			return ["era_unica"]
		return ["pouco"] if por_vez < u.dia[0] * 0.99 else ["muito"] if por_vez > u.dia[1] * 1.01 else []
	if _unica(l):
		return ["curto"] if u.modo == "todo_dia" else []
	if l.se and u.modo == "todo_dia":
		return ["se_precisar"]
	if not l.se and u.modo == "sintoma":
		return ["todo_dia"]
	if l.quando.is_empty() and not l.se:
		f.append("sem_quando")
	var por_dia := por_vez * vezes(l)
	if l.se:
		if l.max > 0:
			por_dia = l.max * remedios[r].ap[l.ap][1]
		elif l.quando.is_empty() or HORAS.has(l.quando[0]) and por_dia > u.dia[1]:
			f.append("sem_teto")
	if por_vez > u.get("dose", INF) * 1.01 or por_dia > u.dia[1] * 1.01:
		f.append("muito")
	elif por_dia > 0 and por_dia < u.dia[0] * 0.99 or por_vez < u.get("dose_min", 0.0) * 0.99:
		f.append("pouco")
	var dias := _dias(l, retorno)
	var tem_fim: bool = u.has("dias") and (u.modo == "todo_dia" or u.get("prazo", false))
	if l.dias == 0:
		f.append("sem_dias" if tem_fim else "sem_prazo")
	elif l.dias == CONTINUO:
		f.append("longo" if tem_fim else "continuo")
	elif dias > 0 and u.has("dias"):
		if dias < u.dias[0]:
			f.append("curto")
		elif dias > u.dias[1]:
			f.append("longo")
	if u.has("hora") and l.quando:
		var noturna := horas(l).any(func(h: int) -> bool: return h >= 18 or h < 6)
		if l.quando[0] == "1 vez":
			f.append("hora_vaga")
		elif noturna == (u.hora == "manhã"): # o que é de dia serve até depois do almoço
			f.append("hora")
	if u.get("jejum", false) and l.comida != "jejum" or l.comida == "jejum" and u.modelo.comida == "com":
		f.append("comida")
	return f

static func lida(conduta: Dictionary, caso: Dictionary) -> Dictionary: # {leitura: {remédio: o que há de errado}, mal_escrito: [os que têm erro grave]}, só do que foi escrito
	var leitura := {}
	for r: String in conduta.get("receitas", {}):
		if conduta.remedios.has(r) and remedios.has(r):
			leitura[r] = falhas(r, conduta.receitas[r], caso, int(conduta.get("retorno", 0)))
	return {"leitura": leitura, "mal_escrito": leitura.keys().filter(func(r: String) -> bool: return not graves(r, leitura[r], caso).is_empty())}

static func completar(conduta: Dictionary, caso: Dictionary) -> void: # escreve certo o que só tem nome. Serve ao modo de teste, onde ninguém preenche a folha; o que já veio escrito fica
	var escritas: Dictionary = conduta.get("receitas", {})
	conduta.receitas = {}
	for r: String in conduta.remedios:
		conduta.receitas[r] = modelo(r, caso).merged(escritas.get(r, {}), true)
		conduta.remedios[r] = resumo(r, conduta.receitas[r], caso)

static func graves(r: String, f: Array, caso := {}) -> Array: # em algumas pessoas, a hora ou a comida deixam de ser detalhe
	var nela: Array = caso.get("receita_grave", {}).get(r, [])
	return f.filter(func(x: String) -> bool: return x in GRAVES or x in nela or x == "hora_vaga" and "hora" in nela)

# ---------- no retorno, "deu para entender a receita?"
const CLARA := ["Deu. Colei na geladeira.", "Deu. Estava bem explicado.", "Deu. Guardei a folha com o cartão do posto.", "Deu. Li duas vezes e não tive dúvida."]

static func contar(r: String, l: Dictionary, f: Array, caso := {}) -> String: # o erro que a farmácia pegou, contado por quem levou a folha
	var g := graves(r, f, caso)
	if na_ubs(r):
		return "%s? A enfermagem estranhou a dose e foi conferir com você antes de aplicar." % r
	var certo := modelo(r, caso, l)
	match g[0]:
		"sem_quando": return "%s? No papel não tinha a hora. A moça da farmácia ligou pra cá, e aí me disseram: %s." % [r, _curto(r, certo)]
		"sem_dias": return "%s? Não dizia por quantos dias. A farmácia ligou pra perguntar: %s." % [r, dias_em_texto(certo.dias)]
		"curto", "longo": return "%s? A farmácia estranhou os dias e ligou pra cá. Ficou %s." % [r, dias_em_texto(certo.dias)]
		"sem_teto": return "%s? A moça da farmácia escreveu na caixa: no máximo %s por dia." % [r, numero(maxf(certo.max, certo.n * vezes(certo)))]
		"era_unica": return "%s? A farmácia viu que era de tomar tudo de uma vez, e corrigiram." % r
		"se_precisar": return "%s? Dizia “se precisar”. A farmácia ligou pra cá, e era todo dia." % r
		"todo_dia": return "%s? Dizia todo dia. A farmácia perguntou pra vocês, e era só na crise." % r
		"hora", "hora_vaga": return "%s? A moça da farmácia mandou trocar a hora: %s." % [r, quando_em_texto(certo)]
		"comida": return "%s? A farmácia explicou: %s." % [r, "longe da comida" if certo.comida == "jejum" else "com comida"]
	return "%s? A farmácia achou a dose estranha e ligou pra cá. Ficou %s." % [r, _curto(r, certo)]

static func _curto(r: String, l: Dictionary) -> String:
	return (unidade(r, l.n) + " " + quando_em_texto(l)).strip_edges()

static func _maiuscula(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)
