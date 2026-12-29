class_name Ficha
extends RefCounted
# O que se sabe e o que foi escrito em uma consulta. Tudo fica salvo em user://pacientes/<id>/consulta_N.json.
# A primeira consulta usa a ficha de anamnese; os retornos e as consultas curtas, uma evolução em SOAP.

const EM_PE := "PA em pé" # o exame que se faz com o aparelho de pressão, e não com o texto pronto

# Páginas do prontuário, no modelo de ficha usado no curso. Uma página tem campos curtos ou um texto livre.
# As marcadas com "acrescimo" não estão na ficha do curso: foram postas pelo jogo.
const PAGINAS := [
	{"grupo": "Início", "nome": "Identificação", "campos": ["Nome", "Idade", "Gênero", "Raça", "Estado Civil", "Naturalidade", "Religião", "Nível de Instrução", "Extra"]},
	{"nome": "Queixa Principal"}, {"nome": "HDA"},
	{"grupo": "Int. Sintomatológico", "nome": "Sintomas Gerais"}, {"nome": "Pele e Fâneros"}, {"nome": "Olhos"}, {"nome": "Ouvidos"},
	{"nome": "Nariz"}, {"nome": "Boca e Garganta"}, {"nome": "Respiratório"}, {"nome": "Cardiovascular"}, {"nome": "Digestório"},
	{"nome": "Urinário"}, {"nome": "Genital Feminino"}, {"nome": "Osteoarticular e Muscular"}, {"nome": "Neurológico"}, {"nome": "Psíquico", "acrescimo": true}, {"nome": "Outros"},
	{"grupo": "Antecedentes", "nome": "Antecedentes Pessoais"}, {"nome": "Antecedentes Patológicos"}, {"nome": "Antecedentes Familiares"}, {"nome": "Hábitos de Vida"},
	{"grupo": "Exame Físico", "nome": "Inspeção"},
	{"nome": "Medidas e Sinais Vitais", "campos": MEDIDAS},
	{"nome": "Ex. Cardio"}, {"nome": "Ex. Pulmonar"}, {"nome": "Ex. Neurológico"}, {"nome": "Ex. Abdominal"}, {"nome": "Disp. Invasivos"},
	{"grupo": "Conclusão", "nome": "Hipóteses", "acrescimo": true}, {"nome": "Plano", "acrescimo": true},
]
const MEDIDAS := ["Altura", "Peso", "IMC", "Temp.", "FC", "FR", "Sat", "PA"]
# Como tirar de um achado só o valor que o campo pede.
const VALORES := {"PA": "^PA (\\d+/\\d+(?:/0)?)", "FC": "FC (\\d+)", "FR": "FR (\\d+)", "Temp.": "Temperatura (\\d+,\\d)", "Sat": "Saturação (\\d+%)",
	"Peso": "peso ([\\d,]+ kg)", "Altura": "altura ([\\d,]+ m)", "IMC": "IMC ([\\d,]+)",
	"Nome": "^Recepção: ([^,]+),", "Idade": "^Recepção: .*?(\\d+ anos)", "Gênero": "^Recepção: .*?(feminino|masculino)"}
const PAGINAS_RETORNO := [
	{"grupo": "Histórico", "nome": "Consultas anteriores", "leitura": true},
	{"grupo": "Evolução (SOAP)", "nome": "Subjetivo"}, {"nome": "Objetivo"}, {"nome": "Medidas e Sinais Vitais", "campos": MEDIDAS, "opcional": true},
	{"nome": "Avaliação"}, {"nome": "Plano"},
]
const REFAZ := {"TSH": 56} # dias entre uma coleta e outra, quando repetir logo não responde nada
const LIGARAM := ["Me ligaram para vir antes. É grave?", "Quando o posto ligou, eu gelei. O que foi que deu?", "Disseram que era para eu vir logo. Nem dormi direito."]
const LOGO := 5 # se a volta já está marcada para dentro destes dias, não é preciso ligar
const GUARDOU := 3 # dias com o resultado parado, para contar como esquecido
const NINGUEM_LIGOU := ["Me disseram ali na frente que o exame chegou faz dias. Ninguém me ligou.", "O exame ficou pronto faz tempo, não foi? Eu esperei alguém chamar.", "Fiquei esperando notícia do exame. Não veio."]
const SOZINHA := ["Ninguém marcou volta. Eu vim por conta.", "Não tenho hora marcada, não. Disseram ali na frente que dava para encaixar.", "Da última vez não ficou volta marcada. Mas achei melhor vir."]
const PROCURADA := ["O posto mandou me procurar em casa. Então eu vim.", "A agente de saúde bateu lá no portão e disse para eu vir.", "Eu não ia vir, não. Foram me chamar em casa."]
const DEMORA_A_VIR := {"pior": 28, "igual": 56} # dias até a pessoa voltar por conta própria, quando ninguém marcou volta
const DESISTE := 3 # quem continua igual não insiste depois desta consulta
const ESCALAS := {"PHQ-9": 0.75, "Epworth": 0.5, "Mini-Exame": 1.5, "AUDIT": 0.75} # minutos
const OPCIONAIS := ["Extra", "Outros"] # em branco, não contam como falta
const PENA_DO_SIGILO := 2 # vínculo perdido por quem soube que o que disse aqui foi contado a um parente
# Nomes usados antes de a ficha do curso chegar, para não perder o que já foi escrito.
const NOMES_ANTIGOS := {"Queixa principal": "Queixa Principal", "História da doença": "HDA", "Antecedentes": "Antecedentes Pessoais",
	"Hábitos e vida": "Hábitos de Vida", "Exame físico": "Inspeção"}

signal gastou(minutos: float) # perguntar e examinar levam tempo

var caso: Dictionary # no retorno, já com as respostas e o exame daquele dia
var caminho_do_caso: String
var pasta: String
var raiz: String # onde ficam as pastas de todas as pessoas; a família é lida de lá
var numero: int # 1 é a primeira consulta
var data: String # AAAA-MM-DD, no calendário do jogo
var conduta := {} # vazia até a consulta ser encerrada
var paginas: Array = []
var versao := "" # como a pessoa voltou
var parou := false # largou o tratamento antes desta consulta
var achados: Array[String] = []
var prontuario := {}
var anotacoes := ""
var verbetes: Array[String] = [] # já abertos; recomeçar não apaga
var perguntas: Array[String] = [] # ids, na ordem em que foram feitas
var mal_perguntadas: Array[String] = [] # perguntou de um jeito que fechou a resposta
var jeitos_usados := {} # id: qual das formas deu certo
var reagidas: Array[String] = []
var contados: Array[String] = [] # de quem você contou nesta consulta o que foi dito em outra; quebra de sigilo
var dificuldade := "simples" # a de quando a consulta começou: simples, media ou dificil
var medidas: Array = [] # cada medida da pressão: {s, d, zero, tecnica}
var em_pe := {} # a última medida em pé, igual
var repouso := 0.0 # minutos em silêncio diante do aparelho, para quem chegou correndo
var descritos := {} # exame: o que você descreveu dele (Descricao, Torax) e como o fez
var laudos := {} # o que chegou desde a última consulta: {chave: {texto, chega, visto, fez, marcas}}. A chave está em Laudo.chave
var bandeja := {} # depois de encerrada: o que você fez com cada resultado que chegou antes de a pessoa voltar, igual
var _sem_guardados := false
var refeitos: Array = [] # depois de encerrada: [{exame, data}], as segundas coletas pedidas da bandeja
var vinculo := 0 # confiança da pessoa em você; passa de uma consulta para a outra
var veio := "" # como chegou a esta consulta: "sozinha", sem volta marcada; "procurada", porque o agente de saúde foi atrás; ou vazio, na hora marcada

func _init(caminho_caso: String, raiz_das_fichas := "user://pacientes", qual := 1, quando := "", como := "") -> void:
	caminho_do_caso = caminho_caso
	caso = ler(caminho_caso)
	raiz = raiz_das_fichas
	pasta = "%s/%s" % [raiz, caso.id]
	numero = qual
	data = quando
	veio = ler(_arquivo()).get("veio", como)
	paginas = PAGINAS_RETORNO if soap() else PAGINAS.map(_pagina_do_genero)
	if retorno():
		_virar_retorno()
	_variar()
	_limpar()
	vinculo = _vinculo_anterior() - int(retorno() and (_assustou() or _historico().esqueceu)) - PENA_DO_SIGILO * _contaram(_data_de(numero - 1)).size()
	_carregar()
	_receber()

func retorno() -> bool:
	return numero > 1

func soap() -> bool: # a consulta curta é um problema só, de alguém que a UBS já conhece
	return retorno() or caso.get("curta", false)

func _pagina_do_genero(p: Dictionary) -> Dictionary: # a ficha do curso só traz a página feminina
	return {"nome": "Genital Masculino", "acrescimo": true} if p.nome == "Genital Feminino" and caso.get("genero") == "masculino" else p

func _receber() -> void: # o que já se sabe antes de abrir a boca
	achar(caso.recepcao)
	if not retorno():
		return
	if conduta.is_empty():
		_receber_laudos()
	for c: String in laudos:
		achar(_achado_do_laudo(c))

# ---------- resultados de exame
func pedidos() -> Array: # tudo o que se colheu antes desta consulta: [{chave, exame, vez, n, pedido, chega}]; n é a consulta que pediu
	var vezes := {}
	var saida := []
	var por := func(n: int, e: String, dia: String, chega: String) -> void:
		vezes[e] = int(vezes.get(e, 0)) + 1
		saida.append({"chave": Laudo.chave(e, vezes[e]), "exame": e, "vez": vezes[e], "n": n, "pedido": dia, "chega": chega})
	for n in range(1, numero):
		var d := ler(_caminho(n))
		var c: Dictionary = d.get("conduta", {})
		for e: String in c.get("exames", []):
			var chega := Agenda.somar(d.data, espera(e, "Pedir com prioridade e acompanhar" in c.get("cuidados", [])))
			if vezes.has(e) and not _meses_depois(n): # é de controle: colhe-se na semana da volta
				chega = [chega, _data_de(n + 1) if n + 1 < numero else data].max()
			por.call(n, e, d.data, chega)
		for r: Dictionary in d.get("refeitos", []):
			por.call(n, r.exame, r.data, Agenda.somar(r.data, maxi(demora(r.exame), REFAZ.get(r.exame, 0))))
	return saida

func _meses_depois(n: int) -> bool: # naquela consulta a pessoa trazia uma história nova, e o exame pedido ali é dela
	var qual: String = ler(_caminho(n)).get("versao", "")
	return qual != "" and ler(caminho_do_caso).retorno.versoes.any(func(v: Dictionary) -> bool: return v.nome == qual and v.has("origem"))

func _chegados() -> Array:
	return pedidos().filter(func(p: Dictionary) -> bool: return p.chega <= data).map(func(p: Dictionary) -> String: return p.exame)

static func demora(e: String) -> int: # em dias
	return int(ler("res://dados/condutas.json").exames[e].demora)

func espera(e: String, com_prioridade := false) -> int: # a fila desta pessoa pode ser outra: "fila" é [sem prioridade, com prioridade]
	if caso.get("fila", {}).has(e):
		return int(caso.fila[e][1 if com_prioridade else 0])
	return maxi(ceili(demora(e) / 3.0), 1) if com_prioridade else demora(e)

func _entregues() -> Array: # as chaves que já chegaram a alguma consulta
	var saida := []
	for n in range(1, numero):
		saida.append_array(ler(_caminho(n)).get("laudos", {}).keys())
	return saida

func _receber_laudos() -> void:
	var antes := _data_de(numero - 1)
	var lidos: Dictionary = ler(_caminho(numero - 1)).get("bandeja", {})
	var entregues := _entregues()
	var novos: Array = caso.get("trazidos", [])
	var feitos := pedidos()
	for p: Dictionary in feitos:
		if laudos.has(p.chave) or p.chave in entregues or p.chega <= antes:
			continue
		if lidos.has(p.chave):
			laudos[p.chave] = lidos[p.chave].duplicate(true)
		elif p.chega <= data:
			laudos[p.chave] = _novo_laudo(_ler_amostra(p, caso), p.chega)
		elif p.exame not in novos: # quando está, outro serviço fez antes, e a folha entra logo abaixo
			achar("%s: ainda na fila." % Laudo.nome(p.chave))
	for e: String in novos: # a primeira amostra é do dia do pedido; se de lá para cá mudou, há uma folha mais nova
		var l := {"texto": caso.exames[e], "devia": _devia(e, caso.get("pressa", {}))}
		if feitos.any(func(p: Dictionary) -> bool: return p.exame == e and p.chega > antes) and laudos.values().all(func(x: Dictionary) -> bool: return x.texto != l.texto):
			laudos["%s@%d" % [e, numero]] = _novo_laudo(l, data)

func _novo_laudo(l: Dictionary, chega: String) -> Dictionary:
	return l.merged({"chega": chega, "visto": "", "fez": "", "marcas": []})

func _ler_amostra(p: Dictionary, volta: Dictionary) -> Dictionary: # {texto, devia}. A amostra mostra a pessoa como estava ao colher; a de controle, como está na volta
	var e: String = p.exame
	var original := ler(caminho_do_caso)
	var qual: String = ler(_caminho(p.n)).get("versao", "")
	var onde := _exames_da_versao(original, original.retorno.versoes.reduce(func(a: Dictionary, v: Dictionary) -> Dictionary: return v if v.nome == qual else a, {}))
	var nova := _meses_depois(p.n)
	if (p.vez > 1 and not nova) or e in volta.get("amostra", []) or not onde.exames.has(e):
		onde = volta
	var texto: String = onde.get("exames", {}).get(e, ler("res://dados/condutas.json").exames[e].normal)
	if p.vez > 1 and not nova and onde.get("segunda", {}).has(e): # a segunda coleta desmente a primeira
		return {"texto": onde.segunda[e], "devia": _devia(e, {})}
	return {"texto": texto, "devia": _devia(e, onde.get("pressa", {}))}

func quem() -> Dictionary: # o que o laboratório sabe da pessoa
	return {"id": caso.id, "genero": caso.get("genero", "feminino"), "idade": caso.identificacao.to_int() if caso.identificacao.get_slice(", ", 1) == "" else caso.identificacao.get_slice(", ", 1).to_int(), "nome": caso.identificacao.get_slice(",", 0)}

func folha_do_laudo(c: String, texto := "") -> Dictionary:
	return Laudo.folha(Laudo.exame_de(c), texto if texto != "" else laudos[c].texto, quem(), maxi(c.get_slice("#", 1).to_int(), 1) if c.contains("#") else 1)

func fechados() -> int: # folhas que vieram e ninguém leu
	return laudos.values().filter(func(l: Dictionary) -> bool: return l.visto == "").size() if conduta.is_empty() else 0

func ler_laudo(c: String, marcas: Array) -> void: # o achado é o que você circulou
	var velho := _achado_do_laudo(c)
	if laudos[c].visto == "":
		laudos[c].visto = data
	laudos[c].marcas = marcas.duplicate()
	achados.erase(velho)
	achar(_achado_do_laudo(c))
	salvar()

func _achado_do_laudo(c: String) -> String:
	var l: Dictionary = laudos[c]
	return "%s: %s" % [Laudo.nome(c), "folha ainda fechada." if l.visto == "" else "nada circulado." if l.marcas.is_empty() else Laudo.marcadas(folha_do_laudo(c), l.marcas) + "."]

func decidir(r: Dictionary, fez: String, marcas: Array, hoje: String) -> void: # já encerrada: o que você fez com um resultado que chegou
	bandeja[r.chave] = {"texto": r.texto, "chega": r.chega, "visto": hoje, "fez": fez, "marcas": marcas.duplicate(), "devia": r.devia}
	if fez == "repetir":
		refeitos.append({"exame": r.exame, "data": hoje})
	salvar()

func a_caminho() -> Array: # já encerrada: os dias dos resultados que chegam depois desta consulta, fora os já resolvidos
	numero += 1
	var saida := pedidos().filter(func(p: Dictionary) -> bool: return p.chega > data and not bandeja.has(p.chave)).map(func(p: Dictionary) -> String: return p.chega)
	numero -= 1
	return saida

func chegaram(ate: String, volta := "") -> Array: # já encerrada: o que chegou até este dia e ninguém resolveu, com o texto e o que se devia fazer
	var de := data
	numero += 1
	data = volta if volta > ate else ate
	_sem_guardados = true # a amostra é de agora, e não de quando já se perdeu tempo
	var entregues := _entregues()
	var saida := pedidos().filter(func(p: Dictionary) -> bool: return p.chega > de and p.chega <= ate and p.chave not in entregues and not bandeja.has(p.chave))
	if saida:
		var original := ler(caminho_do_caso)
		var v := _versao(original.retorno.versoes)
		var onde := _exames_da_versao(original, v)
		for p: Dictionary in saida:
			p.merge(_ler_amostra(p, onde))
			if "hospital" not in p.devia.serve and "esperar" not in p.devia.serve and volta != "" and Agenda.entre(p.chega, volta) <= LOGO: # já vem nestes dias
				p.devia = {"serve": p.devia.serve + ["esperar"], "porque": p.devia.porque}
	numero -= 1
	data = de
	_sem_guardados = false
	return saida

static func _exames_da_versao(original: Dictionary, v: Dictionary) -> Dictionary: # {exames, amostra, segunda, pressa}: o que a volta traz de seu passa por cima do da chegada
	var novos: Dictionary = v.get("exames", {}).merged(v.get("colhe", {})) # "colhe" só aparece para quem pede; a pessoa não traz
	var saida := {"exames": original.get("exames", {}).merged(novos, true), "amostra": v.get("amostra", [])}
	for k: String in ["segunda", "pressa"]:
		var d: Dictionary = original.get(k, {}).duplicate()
		for e: String in novos:
			d.erase(e)
		saida[k] = d.merged(v.get(k, {}), true)
	return saida

func _devia(e: String, pressa: Dictionary) -> Dictionary: # {serve, porque}. "se" olha o que a pessoa está tomando e o que se combinou
	if pressa.has(e):
		var tudo := _historico()
		tudo.usando = tudo.remedios.keys() + ja_usa()
		for p: Dictionary in pressa[e]:
			if Regra.vale(p.get("se", {}), tudo, perguntas_anteriores()):
				return {"serve": p.serve, "porque": p.porque}
	return {"serve": ["esperar"], "porque": ""}

func _urgente(l: Dictionary, dias: int) -> bool: # se era para ter ligado
	return "hospital" in l.devia.serve or ("chamar" in l.devia.serve and "esperar" not in l.devia.serve and "repetir" not in l.devia.serve and dias > LOGO)

func _assustou() -> bool: # ligaram para ela vir antes, e não havia nada na folha
	var b: Dictionary = ler(_caminho(numero - 1)).get("bandeja", {})
	return b.keys().any(func(c: String) -> bool: return b[c].fez == "chamar" and "chamar" not in b[c].devia.serve and folha_do_laudo(c, b[c].texto).linhas.all(func(l: Dictionary) -> bool: return not l.fora))

func _variar() -> void: # a mesma pergunta sai com outras palavras em cada consulta; o nome dela no prontuário não muda
	for q: Dictionary in todas_as_perguntas():
		q.botao = q.get("curto", q.rotulo)
		var outras: Array = q.get("outras", [])
		var qual := hash("%s %s %s" % [caso.id, data, q.id]) % (outras.size() + 1)
		if qual > 0:
			q.botao = outras[qual - 1][0]
			q.pergunta = outras[qual - 1][1]

# ---------- retorno
func _virar_retorno() -> void: # troca falas, respostas e exame pela versão que a conduta produziu
	var r: Dictionary = caso.retorno
	var v := _versao(r.versoes)
	for remedio: String in caso.get("escada", {}): # quem reduz por degraus conta em que degrau está hoje
		var n := gotas_hoje(remedio)
		if _historico().escada.has(remedio):
			caso.doses[remedio].Manter = "a escada, hoje em " + gotas_em_texto(n)
		caso.escada[remedio] = n
		v = JSON.parse_string(JSON.stringify(v).replace("{gotas}", gotas_em_texto(n)).replace("{Gotas}", gotas_em_texto(n).capitalize()))
	var perguntas_do_caso: Dictionary = caso.perguntas
	caso.perguntas = {"Retorno": v.get("perguntas", r.perguntas).map(func(q: Dictionary) -> Dictionary:
		var nova := q.merged({"resposta": v.respostas[q.id][0], "expressao": v.respostas[q.id][1], "secoes": ["Subjetivo"]})
		if v.get("fechadas", {}).has(q.id):
			nova.fechada = v.fechadas[q.id]
		if v.respostas[q.id].size() > 2: # quem veio junto responde esta
			nova.quem = v.respostas[q.id][2]
		return nova)}
	for tema: String in r.temas if not v.has("perguntas") else []: # o que não muda de uma consulta para outra
		caso.perguntas[tema] = perguntas_do_caso[tema].filter(func(q: Dictionary) -> bool: return not q.id.begins_with("p_")).map(func(q: Dictionary) -> Dictionary: return q.merged({"secoes": ["Subjetivo"]}, true))
	var acertos := _combinados(v)
	if acertos:
		caso.perguntas["Combinados"] = acertos
	caso.falas = v.falas
	if v.has("origem"): # meses depois: além da hipótese, há de onde a volta veio
		caso.origem = v.origem
	var passado := _historico()
	if veio in ["sozinha", "procurada"] and not v.get("calada", false):
		caso.falas = [_uma_de(SOZINHA if veio == "sozinha" else PROCURADA) + v.falas[0].slice(2)] + v.falas
	elif passado.chamou and not v.quando.has("chamou"): # quem a volta não esperava diz por que veio hoje
		caso.falas = [_uma_de(LIGARAM) + v.falas[0].slice(2)] + v.falas
	if passado.chamou.is_empty() and passado.esqueceu and v.get("desfecho", "igual") != "melhor":
		caso.falas += [_uma_de(NINGUEM_LIGOU) + v.falas[-1].slice(2)]
	caso.criticas = v.get("criticas", r.criticas)
	caso.avaliacao = v.get("avaliacao", {})
	caso.receita = caso.get("receita", {}).merged(v.get("receita", {}), true)
	caso.desfecho = v.get("desfecho", "igual")
	parou = v.get("parou", false)
	caso.traje = v.get("traje", caso.id) # quem sarou muda de cara
	versao = v.nome
	caso.quem_fala = v.get("quem_fala", caso.get("quem_fala", caso.nome)) # na criança, quem responde é quem veio com ela
	caso.exame.merge(v.get("exame", {}), true)
	caso.merge(_exames_da_versao(caso, v), true)
	caso.trazidos = v.get("exames", {}).keys()
	caso.pressao = v.get("pressao", caso.pressao)
	for c: String in ["braco", "andar", "coracao", "em_pe"]:
		caso[c] = caso.get(c, {}).merged(v.get(c, {}), true)
	for c: String in ["torax", "abdome", "pernas", "pescoco", "boca", "reflexos", "maos"]: # aqui a volta traz tudo, e o vazio quer dizer que normalizou
		caso[c] = v.get(c, caso.get(c, [] if c in ["torax", "abdome"] else {}))
	caso.balanca = v.get("balanca", caso.balanca)
	caso.doses = caso.get("doses", {}).merged(v.get("doses", {}), true)
	caso.erase("nao_deita") # era daquele dia
	if v.has("na_cadeira"): # hoje não consegue ir à maca; é também o que ela responde
		caso.na_cadeira = v.na_cadeira
	caso.recepcao = "Recepção: %s. %s, %d dias depois da última consulta." % [caso.identificacao, "Sem hora marcada" if veio == "sozinha" else "Retorno", Agenda.entre(_data_de(numero - 1), data)]
	for e: String in caso.exame_secoes:
		caso.exame_secoes[e] = ["Objetivo"] + caso.exame_secoes[e].filter(func(s: String) -> bool: return s in MEDIDAS)

func _uma_de(ditas: Array) -> Array:
	return ["baixo", ditas[absi(hash(caso.id + str(numero))) % ditas.size()]]

func _combinados(v: Dictionary) -> Array: # o que você acertou da última vez, para cobrar agora. Cumprir não garante melhora, nem o contrário
	if v.has("quem_fala") or v.has("origem"): # outra pessoa responde por ela, ou já faz meses
		return []
	var falas := ler("res://dados/combinados.json")
	var antes := _conduta_de(numero - 1)
	var falhou: Variant = v.get("falhou", [])
	var saida := []
	if antes.get("receitas", {}):
		saida.append(_acerto("c_receita", "A receita", {"curto": "E a receita?", "pergunta": "Deu para entender a receita?", "sim": v.get("papel", _do_papel(antes))}, true))
	for c: String in antes.get("cuidados", []):
		if falas.cuidados.has(c):
			saida.append(_acerto("c_" + c, "O combinado (%s)" % c, falas.cuidados[c], falhou is Array and c not in falhou))
	if antes.get("exames", []):
		saida.append(_acerto("c_exames", "Exames pedidos", falas.exames, pedidos().all(func(p: Dictionary) -> bool: return p.chega <= data or p.exame in v.get("exames", {}))))
	return saida

func _do_papel(antes: Dictionary) -> String: # o que a pessoa diz da folha que levou. O erro sem volta própria foi pego pela farmácia
	if antes.mal_escrito.is_empty():
		return Receita.CLARA[absi(hash(caso.id + str(numero))) % Receita.CLARA.size()]
	var original := ler(caminho_do_caso)
	original.receita = original.get("receita", {}).merged(_receita_da_versao(ler(_caminho(numero - 1)).get("versao", "")), true)
	return " ".join(antes.mal_escrito.slice(0, 2).map(func(r: String) -> String: return Receita.contar(r, antes.receitas[r], antes.leitura[r], original)))

func _receita_da_versao(v: String) -> Dictionary:
	for x: Dictionary in ler(caminho_do_caso).retorno.versoes:
		if x.nome == v:
			return x.get("receita", {})
	return {}

func _acerto(id: String, nome: String, f: Dictionary, sim: bool) -> Dictionary:
	return {"id": id, "rotulo": nome, "curto": f.curto, "pergunta": f.pergunta, "resposta": f.sim if sim else f.nao, "expressao": "neutro" if sim else "baixo", "secoes": ["Subjetivo"]}

func _versao(versoes: Array) -> Dictionary: # vale a primeira que servir; a última não tem condição
	var tudo := _historico()
	var passou := Agenda.entre(_data_de(numero - 1), data)
	for v: Dictionary in versoes:
		if tudo.chamou and passou < int(v.get("antecipa", 0)) and not v.quando.has("chamou"): # você chamou antes de piorar
			continue
		if _serve(v.quando, tudo, v.nome):
			return v
	return versoes[-1]

func _serve(q: Dictionary, tudo: Dictionary, nome := "") -> bool: # se, na data desta consulta, a pessoa volta assim
	var antes: String = ler(_caminho(numero - 1)).get("versao", "")
	var passou := Agenda.entre(_data_de(numero - 1), data)
	if antes in q.get("segue", []): # quem chegou aqui fica
		return true
	if q.has("sem_volta"): # acontece uma vez só, e a quem saiu sem retorno
		if int(_conduta_de(numero - 1).get("retorno", 0)) > 0 or passou < int(q.sem_volta) or range(1, numero).any(func(n: int) -> bool: return ler(_caminho(n)).get("versao", "") == nome):
			return false
	if q.has("depois_de") and antes not in q.depois_de:
		return false
	if q.get("primeira", false) and numero > 2:
		return false
	if passou < int(q.get("passou_min", 0)) or passou > int(q.get("passou_max", 100000)):
		return false
	if q.has("tratamento"):
		var dias: int = q.tratamento.map(dias_de_uso).max()
		if dias < int(q.get("dias_min", 1)) or dias > int(q.get("dias_max", 100000)):
			return false
	if q.has("gotas_max") and caso.escada.keys().any(func(r: String) -> bool: return gotas_hoje(r) > int(q.gotas_max)):
		return false
	if q.has("vinculo_max") and _vinculo_anterior() > int(q.vinculo_max):
		return false
	return Regra.vale(q, tudo, perguntas_anteriores())

func _historico() -> Dictionary: # o remédio é o da última consulta; exames, cuidados e retiradas se acumulam
	var tudo := {"remedios": _conduta_de(numero - 1).get("remedios", {}), "leitura": _conduta_de(numero - 1).get("leitura", {}), "mal_escrito": _conduta_de(numero - 1).get("mal_escrito", []), "exames": [], "cuidados": [], "em_uso": {}, "escada": {}, "ja_receitou": [], "examinou": [], "chamou": [], "repetiu": [], "guardou": [], "esqueceu": false, "pressao_certa": ler(_caminho(numero - 1)).get("pressao_certa", false)}
	for n in range(1, numero):
		if ler(_caminho(n)).get("parou", false): # já não tomava quando chegou àquela consulta
			for r: String in caso.get("em_uso", []):
				tudo.em_uso[r] = "Suspender"
		var c := _conduta_de(n)
		for r: String in c.get("remedios", {}).keys() + _retomou(ler(_caminho(n)).get("versao", "")): # o que tinha sido tirado voltou
			tudo.em_uso.erase(r)
			tudo.escada.erase(r)
		tudo.ja_receitou.append_array(c.get("remedios", {}).keys())
		tudo.exames.append_array(c.get("exames", []))
		tudo.cuidados.append_array(c.get("cuidados", []))
		var b: Dictionary = ler(_caminho(n)).get("bandeja", {})
		for x: String in b: # o que se fez com um resultado, entre uma consulta e outra
			if b[x].fez == "hospital":
				tudo.cuidados.append("Enviar ao hospital hoje")
			elif n == numero - 1 and b[x].fez in ["chamar", "repetir"]:
				tudo["chamou" if b[x].fez == "chamar" else "repetiu"].append(Laudo.exame_de(x))
		var vistos: Array = ler(_caminho(n)).get("achados", [])
		tudo.examinou.append_array(caso.exame.keys().filter(func(e: String) -> bool: return vistos.any(func(a: String) -> bool: return do_exame(a, e))))
		for r: String in c.get("em_uso", {}):
			if c.em_uso[r] != "Manter":
				tudo.em_uso[r] = c.em_uso[r]
				tudo.escada.erase(r)
		for r: String in c.get("escada", {}):
			tudo.escada[r] = c.escada[r].merged({"desde": _data_de(n)})
	for r: String in _retomou(versao):
		tudo.em_uso.erase(r)
		tudo.escada.erase(r)
	tudo.atendeu = atendidos(data)
	tudo.contaram = _contaram()
	tudo.usando = tudo.remedios.keys() + _em_uso(tudo.em_uso)
	var antes := ler(_caminho(numero - 1))
	var feitos := pedidos()
	tudo.chegou = _chegados()
	for p: Dictionary in feitos if not _sem_guardados else []: # chegou, ficou dias parado, e a pessoa não soube
		if p.chega > antes.get("data", data) and Agenda.entre(p.chega, data) >= GUARDOU and antes.get("bandeja", {}).get(p.chave, {"fez": "esperar"}).fez == "esperar":
			tudo.guardou.append(p.exame)
	if tudo.guardou and tudo.chamou.is_empty():
		var original := ler(caminho_do_caso)
		_sem_guardados = true
		tudo.esqueceu = feitos.any(func(p: Dictionary) -> bool: return p.exame in tudo.guardou and _urgente(_ler_amostra(p, _exames_da_versao(original, {})), Agenda.entre(p.chega, data)))
		_sem_guardados = false
	return tudo

func _retomou(v: String) -> Array: # o que a pessoa, ou outro serviço, pôs de volta por conta própria naquela versão
	return ler(caminho_do_caso).retorno.versoes.reduce(func(a: Array, x: Dictionary) -> Array: return a + (x.get("retoma", []) if x.nome == v else []), [])

func gotas_hoje(remedio: String) -> int: # quantas gotas a pessoa toma hoje, pelo que foi combinado
	var tudo := _historico()
	if tudo.em_uso.get(remedio, "") == "Suspender":
		return 0
	if not tudo.escada.has(remedio):
		return int(ler(caminho_do_caso).escada[remedio])
	var e: Dictionary = tudo.escada[remedio]
	return int(e.degraus[clampi((Agenda.entre(e.desde, data) - 1) / Escada.DIAS, 0, e.degraus.size() - 1)])

static func desenho_de(c: Dictionary) -> String: # o nome do desenho da pessoa hoje
	return c.get("traje", c.id)

static func gotas_em_texto(n: int) -> String:
	return "%s gota%s" % [["nenhuma", "uma", "duas", "três", "quatro", "cinco", "seis", "sete", "oito", "nove", "dez"][n], "" if n < 2 else "s"]

func perguntas_anteriores() -> Array:
	var saida := []
	for n in range(1, numero):
		saida.append_array(ler(_caminho(n)).get("perguntas", []))
	return saida

func prazo(dias: int, por_conta := true) -> int: # já encerrada: o retorno pedido, a menos que a pessoa piore antes ou esteja internada até depois; 0 é que não volta
	var hoje := data
	var saida := dias
	numero += 1 # como se já fosse a próxima, cada jeito de voltar no seu dia; vale o primeiro que servir
	var tudo := _historico()
	var versoes: Array = ler(caminho_do_caso).retorno.versoes
	for v: Dictionary in versoes:
		if v.quando.has("sem_volta"):
			continue
		var limite := int(v.get("antecipa", v.get("demora", 0)))
		var quando := dias if limite == 0 else limite if dias == 0 else mini(dias, limite) if v.has("antecipa") else maxi(dias, limite)
		data = Agenda.somar(hoje, quando if quando > 0 else 28)
		tudo.chegou = _chegados()
		if _serve(v.quando, tudo, v.nome):
			saida = quando
			break
	if dias == 0 and por_conta:
		saida = _por_conta(hoje, saida, versoes)
	numero -= 1
	data = hoje
	return saida

func _por_conta(hoje: String, saida: int, versoes: Array) -> int: # sem volta marcada: quando a pessoa aparece sozinha, porque piorou, porque não melhorou ou porque algo aconteceu meses depois
	for passados: int in DEMORA_A_VIR.values() if saida == 0 else []:
		data = Agenda.somar(hoje, passados)
		var v := _versao(versoes)
		var como: String = v.get("desfecho", "igual")
		if v.get("nao_vem", false) or passados < DEMORA_A_VIR.get(como, 1000) or (como == "igual" and numero > DESISTE):
			continue
		saida = passados
		break
	for v: Dictionary in versoes:
		if v.quando.has("sem_volta") and (saida == 0 or int(v.quando.sem_volta) < saida):
			data = Agenda.somar(hoje, int(v.quando.sem_volta))
			if _versao(versoes).nome == v.nome:
				saida = int(v.quando.sem_volta)
	return saida

func completa(c: Dictionary) -> Dictionary: # a conduta, com o que a pessoa segue tomando e o que você examinou
	return c.merged(Receita.lida(c, caso)).merged({"usando": c.remedios.keys() + ja_usa().filter(func(r: String) -> bool: return c.em_uso.get(r, "") != "Suspender"),
		"examinou": caso.exame.keys().filter(examinou), "pressao_certa": pressao_certa(), "atendeu": atendidos(data), "contaram": _contaram(), "contado": contados})

func examinou(e: String) -> bool:
	return achados.any(func(a: String) -> bool: return do_exame(a, e))

# ---------- a família: o que se sabe por ter atendido um parente, e o que se contou a ele
func familia() -> Array: # os ids escritos no caso; só essas pastas são lidas
	return caso.get("familia", [])

func atendidos(ate := "") -> Array: # parentes com pelo menos uma consulta encerrada até esta data
	return familia().filter(func(id: String) -> bool: return _consultas_de(id).any(func(c: Dictionary) -> bool:
		return c.has("conduta") and (ate == "" or c.get("data", "") <= ate)))

func _contaram(desde := "") -> Array: # parentes em cuja consulta você contou o que esta pessoa disse aqui
	return familia().filter(func(id: String) -> bool: return _consultas_de(id).any(func(c: Dictionary) -> bool:
		return caso.id in c.get("contados", []) and c.get("data", "") <= data and c.get("data", "") >= desde))

func _consultas_de(id: String) -> Array: # as consultas guardadas de outra pessoa, da primeira à última
	var saida := []
	var n := 1
	while true:
		var c := ler("%s/%s/consulta_%d.json" % [raiz, id, n])
		if c.is_empty():
			return saida
		saida.append(c)
		n += 1
	return saida

static func do_exame(achado: String, e: String) -> bool: # há perguntas com o mesmo nome de um exame; a resposta vem entre aspas
	return achado.begins_with(e + ": ") and not achado.begins_with(e + ": \"") or (e == "PA" and valor(achado, "PA") != "")

static func valor(achado: String, campo: String) -> String:
	var m := RegEx.create_from_string(VALORES[campo]).search(achado) if VALORES.has(campo) and not achado.contains(": \"") else null
	return m.get_string(1) if m else ""

func ja_usa() -> Array: # remédios do histórico ou que a pessoa contou que toma, e que ainda não foram suspensos
	return _em_uso(_historico().em_uso) if retorno() else _em_uso({})

func _em_uso(mexidos: Dictionary) -> Array:
	var original := ler(caminho_do_caso)
	var ditas := perguntas + perguntas_anteriores()
	var saida: Array = [] if parou else original.get("em_uso", []).duplicate()
	var versoes := range(1, numero).map(func(n: int) -> String: return ler(_caminho(n)).get("versao", "")) + [versao]
	for v: Dictionary in original.retorno.versoes: # o que outro serviço começou, e ela segue tomando
		if v.nome in versoes:
			saida.append_array(v.get("em_uso", []).filter(func(r: String) -> bool: return r not in saida))
	var todas: Array = original.perguntas.values().reduce(func(a: Array, b: Array) -> Array: return a + b, [])
	for q: Dictionary in todas + original.retorno.perguntas:
		if q.id in ditas:
			for r: String in q.get("revela", []):
				if r not in saida:
					saida.append(r)
	for v: Dictionary in original.retorno.versoes: # o que outro serviço tirou, mesmo que ninguém daqui tenha mandado parar
		if v.nome in versoes:
			saida = saida.filter(func(r: String) -> bool: return r not in v.get("suspensos", []))
	return saida.filter(func(r: String) -> bool: return mexidos.get(r, "") != "Suspender")

func dias_de_uso(tratamento: String) -> int: # remédio ou cuidado, contínuo até hoje; 0 se não está em curso
	var desde := ""
	for n in range(numero - 1, 0, -1):
		var c := _conduta_de(n)
		if not c.get("remedios", {}).has(tratamento) and tratamento not in c.get("cuidados", []):
			break
		desde = _data_de(n)
		if ler(_caminho(n)).get("parou", false): # recomeçou do zero nesta consulta
			break
	return Agenda.entre(desde, data) if desde != "" else 0

func conduta_anterior() -> Dictionary:
	return _conduta_de(numero - 1)

func _conduta_de(n: int) -> Dictionary:
	return ler(_caminho(n)).get("conduta", {})

func _data_de(n: int) -> String:
	return ler(_caminho(n)).get("data", data)

func _vinculo_anterior() -> int:
	return int(ler(_caminho(numero - 1)).get("vinculo", 0))

func anteriores() -> String: # só o que você escreveu: o que ficou de fora não volta
	var linhas := []
	for n in range(numero - 1, 0, -1):
		var d := ler(_caminho(n))
		linhas.append("CONSULTA DE " + Agenda.curta(d.get("data", data)))
		var escrito: Dictionary = d.get("prontuario", {})
		var antes := linhas.size()
		for p: Dictionary in PAGINAS.map(_pagina_do_genero) if n == 1 and not caso.get("curta", false) else PAGINAS_RETORNO:
			for s: String in secoes(p):
				if escrito.get(s, "").strip_edges() != "":
					linhas.append("%s: %s" % [s, escrito[s].strip_edges()])
		if linhas.size() == antes:
			linhas.append("Nada foi escrito.")
		linhas.append("Conduta: " + conduta_em_texto(d.get("conduta", {})))
		linhas.append("")
	if caso.has("historico"):
		linhas.append_array(["ANTES DE VOCÊ", caso.historico])
	return "\n".join(linhas).strip_edges()

static func conduta_em_texto(c: Dictionary) -> String:
	var partes := []
	if c.get("principal", ""):
		partes.append("%s: %s" % ["diagnóstico" if c.get("certeza", "") == "Confirmado" else "hipótese", c.principal])
	if c.get("diferenciais", []):
		partes.append("diferenciais: " + ", ".join(c.diferenciais))
	for r: String in c.get("remedios", {}):
		partes.append((r + " " + c.remedios[r]).strip_edges())
	for r: String in c.get("em_uso", {}):
		partes.append("%s %s%s" % [c.em_uso[r].to_lower(), r, " (%s)" % Escada.em_texto(c.escada[r]) if c.get("escada", {}).has(r) else ""])
	if c.get("exames", []):
		partes.append("exames: " + ", ".join(c.exames))
	partes.append_array(c.get("cuidados", []))
	var dias := int(c.get("retorno", 0))
	partes.append("sem retorno marcado" if dias == 0 else "retorno em %d dia%s" % [dias, "" if dias == 1 else "s"] if dias < 7 else "retorno em %d semana%s" % [dias / 7, "" if dias == 7 else "s"])
	return "; ".join(partes) + "."

func encerrar(nova: Dictionary) -> bool:
	conduta = nova
	conduta.merge(Receita.lida(nova, caso), true)
	if salvar():
		return true
	conduta = {}
	return false

func conclusao() -> Array: # as páginas que fecham o raciocínio
	return ["Avaliação" if soap() else "Hipóteses", "Plano"]

func opcional(secao: String) -> bool:
	return secao in OPCIONAIS or (soap() and secao in MEDIDAS)

static func secoes(pagina: Dictionary) -> Array: # chaves do prontuário que a página guarda
	return [] if pagina.has("leitura") else pagina.get("campos", [pagina.nome])

static func ler(caminho: String) -> Dictionary:
	if not FileAccess.file_exists(caminho):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	return d if d is Dictionary else {}

static func titulo(pagina: Dictionary) -> String:
	return pagina.nome + (" (acréscimo do jogo)" if pagina.get("acrescimo", false) else "")

func vazia(secao: String) -> bool:
	return prontuario[secao].strip_edges() == ""

func _limpar() -> void:
	for p: Dictionary in paginas:
		for s: String in secoes(p):
			prontuario[s] = ""

func achar(texto: String) -> void:
	if texto not in achados:
		achados.append(texto)
		salvar()

func ouvir() -> void: # a fala com que a pessoa chega
	var de_outra: bool = caso.falas.all(func(f: Array) -> bool: return f.size() > 2)
	achar("Ao chegar: \"%s\"%s" % [" ".join(caso.falas.map(func(f: Array) -> String: return f[1])), _fonte(caso.falas[0][2]) if de_outra else ""])

static func _fonte(quem: String) -> String: # quem contou, quando não foi a pessoa atendida
	return " (%s)" % quem.to_lower() if quem != "" else ""

func cabe(achado: String) -> Array: # seções do prontuário onde um achado costuma entrar
	if achado == caso.recepcao or achado.begins_with("Recepção:"):
		return ["Subjetivo"] if soap() else ["Nome", "Idade", "Gênero", "Extra"]
	if achado.begins_with("Ao chegar:"):
		return ["Subjetivo"] if soap() else ["Queixa Principal", "HDA"]
	for q: Dictionary in todas_as_perguntas():
		if achado.begins_with(q.rotulo + ": \"") or q.get("reacoes", []).any(func(r: Dictionary) -> bool: return r.get("achado", "") == achado):
			return q.secoes
	for e: String in caso.exame_secoes:
		if do_exame(achado, e):
			return caso.exame_secoes[e]
	return ["Objetivo"] if soap() else [] # laboratório

func esconde_achados() -> bool: # no difícil, só o que você lembrar, até a consulta acabar
	return dificuldade == "dificil" and conduta.is_empty()

func perguntar(q: Dictionary, jeito := {}) -> Dictionary: # devolve o que foi dito, conforme o jeito de perguntar
	var r := q.merged(jeito, true)
	if q.has("jeitos") and q.id in perguntas: # repetir devolve o que a pessoa já contou
		r = q.merged(q.jeitos[int(jeitos_usados.get(q.id, 0))], true)
	if q.has("fechada") and vinculo < int(q.fechada.vinculo): # sem confiança, a pessoa desconversa
		r.resposta = q.fechada.resposta
	if r.get("reacoes", []): # não se conta o que não se ouviu: a opção nem aparece
		var vistos := atendidos(data)
		r.reacoes = r.reacoes.filter(func(x: Dictionary) -> bool: return x.get("so_se_atendeu", "") == "" or x.so_se_atendeu in vistos)
	if q.id in perguntas:
		return r
	if r.get("serve", true):
		perguntas.append(q.id)
		mal_perguntadas.erase(q.id)
		if jeito:
			jeitos_usados[q.id] = q.jeitos.find(jeito)
	elif q.id not in mal_perguntadas:
		mal_perguntadas.append(q.id)
	vinculo += int(jeito.get("vinculo", 0))
	if not q.get("sem_tempo", false): # o cadastro não gasta consulta
		gastou.emit(float(q.get("minutos", Agenda.tempo.minutos_por_pergunta)))
	# Guarda a fala, não a interpretação: traduzir para linguagem técnica é tarefa de quem escreve.
	achar("%s: \"%s\"%s" % [q.rotulo, r.resposta, _fonte(q.get("quem", ""))])
	return r

func medir_pressao(m: Dictionary) -> void: # valem as duas últimas de três; o achado é um só e se atualiza
	medidas.append(m)
	achados.assign(achados.filter(func(a: String) -> bool: return valor(a, "PA") == ""))
	achar(pressao_medida())

func medir_em_pe(m: Dictionary) -> void:
	em_pe = m
	achados.assign(achados.filter(func(a: String) -> bool: return not do_exame(a, EM_PE)))
	achar("%s: %s mmHg, %s." % [EM_PE, pressao_em_texto(m), caso.em_pe.sente])

func pressao_certa() -> bool: # o número a que você chegou é o da pessoa em repouso, com o manguito dela
	if medidas.is_empty():
		return false
	var m: Dictionary = _media()
	return absf(m.s - caso.pressao.sistolica) <= 8 and absf(m.d - caso.pressao.diastolica) <= 8

func coracao() -> Dictionary: # o da pessoa, com cada som já por extenso
	var c: Dictionary = caso.get("coracao", {}).duplicate(true)
	var sons: Dictionary = ler("res://dados/coracao.json").sons
	c.achados = c.get("achados", []).map(func(a: Dictionary) -> Dictionary: return a.merged(sons[a.som]))
	return c

func descrever(e: String, d: Dictionary) -> void: # o achado é o que você descreveu, e o último vale
	if e == Pernas.PERNAS:
		d = _partes_das_pernas(d)
	elif e == Pescoco.PESCOCO and not d.get("so_dele", false): # cada parte vai para o exame da lista que a cobre
		var por_exame := Pescoco.por_exame(d, caso.exame.keys())
		for x: String in por_exame:
			descrever(x, por_exame[x].merged({"so_dele": true}))
		return
	descritos[e] = d
	achados.assign(achados.filter(func(a: String) -> bool: return not do_exame(a, e)))
	var texto := ""
	match e:
		"Ausculta cardíaca": texto = Descricao.em_texto(d, int(caso.pressao.frequencia))
		"Ausculta pulmonar": texto = Torax.em_texto(d)
		"Abdome": texto = Abdome.em_texto(d)
		Pernas.PERNAS: texto = Pernas.em_texto(d) + (" Panturrilhas: " + Pernas.fita_em_texto(d.fita) if d.has("fita") else "") + (" Pulsos: " + Pernas.pulsos_em_texto(d).to_lower() if d.direita.has("pulso") and d.esquerda.has("pulso") else "")
		Pernas.FITA: texto = Pernas.fita_em_texto(d)
		Pernas.PULSOS: texto = Pernas.pulsos_em_texto(d)
		_ when e in Pescoco.TODOS: texto = Pescoco.em_texto(e, d)
		_ when e in Garganta.TODOS: texto = Garganta.em_texto(d)
		Marcha.MARCHA: texto = Marcha.em_texto(d)
		Reflexos.REFLEXOS: texto = Reflexos.em_texto(d)
		Maos.MAOS: texto = Maos.em_texto(d)
	achar("%s: %s" % [e, texto])

func _partes_das_pernas(d: Dictionary) -> Dictionary: # a fita e os pulsos viram achados à parte em quem tem esses exames na lista
	d = d.duplicate(true)
	if d.has("fita") and caso.exame.has(Pernas.FITA):
		descrever(Pernas.FITA, d.fita)
		d.erase("fita")
	if caso.exame.has(Pernas.PULSOS):
		d.pulsos_a_parte = true
		if d.direita.has("pulso") and d.esquerda.has("pulso"):
			descrever(Pernas.PULSOS, {"direita": {"pulso": d.direita.pulso}, "esquerda": {"pulso": d.esquerda.pulso}})
		d.direita.erase("pulso")
		d.esquerda.erase("pulso")
	return d

func comparar_descrito(e: String) -> Dictionary: # {vale: 0 a 1, texto}
	match e:
		"Ausculta cardíaca": return Descricao.corrigir(descritos[e], coracao())
		"Ausculta pulmonar": return Torax.corrigir(descritos[e], caso.get("torax", []))
		Pernas.PERNAS: return Pernas.corrigir(descritos[e], caso.get("pernas", {}), PainelExame.tipo_de_corpo(caso))
		Pernas.FITA: return Pernas.corrigir_fita(descritos[e], caso.get("pernas", {}), PainelExame.tipo_de_corpo(caso))
		Pernas.PULSOS: return Pernas.corrigir_pulsos(descritos[e], caso.get("pernas", {}), PainelExame.tipo_de_corpo(caso))
		_ when e in Pescoco.TODOS: return Pescoco.corrigir(e, descritos[e], caso.get("pescoco", {}), caso.get("coracao", {}))
		_ when e in Garganta.TODOS: return Garganta.corrigir(e, descritos[e], caso.get("boca", {}))
		Marcha.MARCHA: return Marcha.corrigir(descritos[e], caso.get("andar", {}))
		Reflexos.REFLEXOS: return Reflexos.corrigir(descritos[e], caso.get("reflexos", {}))
		Maos.MAOS: return Maos.corrigir(descritos[e], caso.get("maos", {}))
	return Abdome.corrigir(descritos[e], caso.get("abdome", []), caso.get("gestante", false))

func pressao_medida() -> String:
	var n := medidas.size()
	if n == 1:
		return "PA %s mmHg (uma medida)" % pressao_em_texto(medidas[0])
	return "PA %s mmHg (média das duas últimas de %d: %s)" % [pressao_em_texto(_media()), n, ", ".join(medidas.map(pressao_em_texto))]

func _media() -> Dictionary: # das duas últimas, ou a única
	var a: Dictionary = medidas[-1]
	var b: Dictionary = medidas[maxi(medidas.size() - 2, 0)]
	return {"s": roundi((a.s + b.s) / 2.0), "d": roundi((a.d + b.d) / 2.0), "zero": a.zero and b.zero}

static func pressao_em_texto(m: Dictionary) -> String:
	return "%d/%d%s" % [m.s, m.d, "/0" if m.zero else ""]

func reagir(id: String, reacao: Dictionary) -> void: # como você responde à emoção
	reagidas.append(id)
	if reacao.get("conta", "") != "" and reacao.conta not in contados: # o que outra pessoa disse aqui saiu desta sala
		contados.append(reacao.conta)
	vinculo += int(reacao.get("vinculo", 0))
	gastou.emit(float(reacao.get("minutos", 0)))
	if reacao.get("achado", "") != "":
		achar(reacao.achado)
	salvar()

func examinar(nome: String) -> void:
	var texto := "%s: %s" % [nome, caso.exame[nome]]
	if texto not in achados:
		achar(texto)
		gastou.emit(float(ESCALAS.get(nome, Agenda.tempo.minutos_por_exame)))

func todas_as_perguntas() -> Array:
	var saida := []
	for tema: String in caso.perguntas:
		saida.append_array(caso.perguntas[tema])
	return saida

func recomecar() -> bool:
	# Guarda a tentativa atual com outro nome antes de limpar. Se não conseguir, não limpa.
	if not salvar():
		return false
	var n := 1
	var nome := pasta + ("/consulta_%d_tentativa_" % numero if retorno() else "/tentativa_")
	while FileAccess.file_exists("%s%d.json" % [nome, n]):
		n += 1
	if DirAccess.copy_absolute(_arquivo(), "%s%d.json" % [nome, n]) != OK \
			or DirAccess.copy_absolute(_arquivo_texto(), "%s%d.txt" % [nome, n]) != OK:
		return false
	achados.clear()
	perguntas.clear()
	mal_perguntadas.clear()
	jeitos_usados.clear()
	reagidas.clear()
	contados.clear()
	medidas.clear()
	em_pe = {}
	repouso = 0.0
	descritos = {}
	vinculo = _vinculo_anterior() - int(retorno() and (_assustou() or _historico().esqueceu))
	anotacoes = ""
	for c: String in laudos: # o que já estava lido na bandeja continua lido
		if laudos[c].fez == "":
			laudos[c].merge({"visto": "", "marcas": []}, true)
	_limpar()
	_receber()
	return salvar()

func _caminho(n: int) -> String:
	return "%s/consulta_%d.json" % [pasta, n]

func _arquivo() -> String:
	return _caminho(numero)

func _arquivo_texto() -> String:
	return "%s/prontuario_consulta_%d.txt" % [pasta, numero]

func salvar() -> bool:
	DirAccess.make_dir_recursive_absolute(pasta)
	var f := FileAccess.open(_arquivo(), FileAccess.WRITE)
	if f == null:
		return false
	var d := {"data": data, "achados": achados, "prontuario": prontuario, "anotacoes": anotacoes, "perguntas": perguntas, "verbetes": verbetes,
		"mal_perguntadas": mal_perguntadas, "jeitos_usados": jeitos_usados, "reagidas": reagidas, "contados": contados, "vinculo": vinculo, "dificuldade": dificuldade, "medidas": medidas, "em_pe": em_pe, "pressao_certa": pressao_certa(), "descritos": descritos, "laudos": laudos, "veio": veio}
	if conduta: # só existe depois de encerrar
		d.conduta = conduta
		d.parou = parou
		d.versao = versao
		if bandeja:
			d.bandeja = bandeja
		if refeitos:
			d.refeitos = refeitos
	f.store_string(JSON.stringify(d, "  "))
	f.close()
	var t := FileAccess.open(_arquivo_texto(), FileAccess.WRITE)
	if t == null:
		return false
	t.store_string(em_texto())
	t.close()
	return true

func em_texto() -> String:
	var linhas := ["EVOLUÇÃO" if soap() else "PRONTUÁRIO", caso.identificacao]
	if data != "":
		linhas.append("Consulta %d, em %s" % [numero, Agenda.curta(data)])
	linhas.append("")
	for p: Dictionary in paginas:
		if p.has("leitura"):
			continue
		if p.has("grupo"):
			linhas.append("== %s ==" % p.grupo)
		linhas.append(titulo(p).to_upper())
		for s: String in secoes(p):
			var t: String = "(em branco)" if vazia(s) else prontuario[s]
			linhas.append("%s: %s" % [s, t] if p.has("campos") else t)
		linhas.append("")
	if conduta:
		linhas.append_array(["CONDUTA REGISTRADA", conduta_em_texto(conduta), ""])
		if conduta.has("devolutiva"):
			linhas.append_array(["DEVOLUTIVA DO JOGO", conduta.devolutiva.texto, ""])
	if not esconde_achados():
		linhas.append("ACHADOS DA CONSULTA")
		for a in achados:
			linhas.append("- " + a)
	return "\n".join(linhas) + "\n"

func _carregar() -> void:
	var d := ler(_arquivo())
	conduta = d.get("conduta", {})
	laudos = d.get("laudos", {})
	bandeja = d.get("bandeja", {})
	refeitos = d.get("refeitos", [])
	achados.assign(d.get("achados", []))
	anotacoes = d.get("anotacoes", "")
	perguntas.assign(d.get("perguntas", []))
	verbetes.assign(d.get("verbetes", []))
	mal_perguntadas.assign(d.get("mal_perguntadas", []))
	jeitos_usados = d.get("jeitos_usados", {})
	reagidas.assign(d.get("reagidas", []))
	contados.assign(d.get("contados", []))
	medidas = d.get("medidas", [])
	em_pe = d.get("em_pe", {})
	descritos = d.get("descritos", {"Ausculta cardíaca": d.ausculta} if d.get("ausculta") else {})
	vinculo = int(d.get("vinculo", vinculo))
	dificuldade = d.get("dificuldade", dificuldade)
	var guardado: Dictionary = d.get("prontuario", {})
	for s: String in guardado:
		var nome: String = NOMES_ANTIGOS.get(s, s)
		if prontuario.has(nome) and prontuario[nome] == "":
			prontuario[nome] = guardado[s]
