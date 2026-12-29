class_name Urgencia
extends RefCounted
# O corpo de quem passou mal na sala de espera, e o que ele faz com o que você faz.
# Tudo acontece em segundos, contados de quando você entra na sala de enfermagem. Dois pares de mãos trabalham ao mesmo tempo: as suas e as da técnica.
# Quem guarda as palavras é dados/urgencias.json; aqui ficam os números. O que foi inventado está em docs/casos/urgencias.md.

const ATRASO_MAXIMO := 300.0 # segundos de demora para chegar que ainda pioram o quadro

static var dados: Dictionary = Ficha.ler("res://dados/urgencias.json")

var id: String
var pessoa: Dictionary
var tipo: String
var t := 0.0 # segundos desde que você chegou
var contado := 0.0 # quanto desse tempo o relógio da UBS já andou
var atraso := 0.0 # segundos que a pessoa esperou por você
var acabou := false
var destino := ""
var mensagem := "" # a última coisa que aconteceu, para a linha de baixo da tela

# o corpo
var base := 0.0 # o quanto a reação ainda empurra, antes do que você fez
var alivio := 0.0 # o quanto já desceu com o tratamento
var glicemia := 0.0
var posicao := "sentado" # sentado, deitado, pernas, lado
var oxigenio := false
var acesso := false
var soro := false
var _doses: Array[Dictionary] = [] # adrenalina e açúcar a caminho: {alvo, inicio, tau, aplicado}

# o que foi feito e o que foi visto
var feitos: Array[Dictionary] = [] # {k, t, via, dose, suspeita}
var vistos: Array[Dictionary] = [] # {k, t, valor}
var monitor := {} # chave: {texto, t}
var linha: Array[Dictionary] = [] # a linha do tempo da devolutiva: {t, texto, k}
var maos := {"voce": 0.0, "tecnica": 0.0} # até que segundo cada par de mãos está ocupado
var fazendo: Array[Dictionary] = [] # {k, quem, fim, via, dose, suspeita, rotulo}
var samu_em := -1.0 # segundo em que a ambulância chega; -1 se ninguém ligou
var samu_suspeita := ""
var samu_pediu := "" # o que a central ainda quer saber
var esperando := 0.0 # segundos que faltam da espera pedida
var engasgou := false # deram algo pela boca a quem não engolia

func _init(quem: String, segundos_de_atraso := 0.0) -> void:
	id = quem
	pessoa = dados.pessoas[quem]
	tipo = pessoa.tipo
	atraso = minf(segundos_de_atraso, ATRASO_MAXIMO)
	match tipo:
		"anafilaxia":
			base = minf(0.55 + 0.06 * atraso / 60.0, 0.85)
		"vasovagal":
			base = 1.0
		"hipoglicemia":
			glicemia = maxf(41.0 - 0.35 * atraso / 60.0, 26.0)
		"avc":
			base = 0.5

# ---------------------------------------------------------------- o estado do corpo
func gravidade() -> float: # 0 é bem, 1 é muito mal
	if tipo == "hipoglicemia":
		return clampf((70.0 - glicemia) / 45.0, 0.0, 1.0)
	if tipo == "avc":
		return 0.5
	return clampf(base - alivio, 0.0, 1.0)

func engole() -> bool:
	if tipo == "hipoglicemia":
		return glicemia >= 30.0
	if tipo == "avc":
		return false # a fala arrastada vem junto com a deglutição que falha
	return gravidade() < 0.75

func acordado() -> bool:
	return not (tipo == "hipoglicemia" and glicemia < 30.0)

func sinais() -> Dictionary: # os números de agora; quem não mediu não vê
	var g := gravidade()
	var s := {}
	match tipo:
		"anafilaxia": # a 0,55 de gravidade isto dá 88/51 mmHg, 123 bpm, 91% e 28 irpm, que é o quadro de docs/casos/urgencias.md
			var extra := (12.0 if soro else 0.0) + (6.0 if posicao == "pernas" else 0.0) - (8.0 if posicao == "sentado" else 0.0)
			s = {"pas": 124.0 - 50.0 * g + extra, "fc": 80.0 + 78.0 * g, "spo2": 98.0 - 12.5 * g, "fr": 15.0 + 23.0 * g}
		"vasovagal":
			var alta := 8.0 if posicao == "pernas" else 0.0
			s = {"pas": 112.0 - 28.0 * g + alta, "fc": 74.0 - 26.0 * g, "spo2": 98.0, "fr": 14.0}
		"hipoglicemia":
			s = {"pas": 146.0, "fc": 88.0 + 20.0 * g, "spo2": 97.0, "fr": 18.0 + 4.0 * g}
		_:
			s = {"pas": 178.0, "fc": 92.0, "spo2": 96.0, "fr": 16.0}
	if oxigenio:
		s.spo2 = minf(s.spo2 + 5.0, 99.0)
	s.pad = s.pas * 0.58 + (6.0 if tipo == "avc" else 0.0)
	return s

func pressao() -> String:
	var s := sinais()
	return "%d/%d mmHg" % [roundi(s.pas / 2.0) * 2, roundi(s.pad / 2.0) * 2]

func olhar(qual: String) -> String: # o texto de um olhar, no estado de agora
	var g := gravidade()
	var lista: Array = pessoa.olhares.get(qual, [])
	var texto := ""
	for par: Array in lista:
		if g + 0.0001 >= float(par[0]):
			texto = par[1]
	if texto == "" and not lista.is_empty():
		texto = lista[0][1]
	return texto

# ---------------------------------------------------------------- o tempo passando
func ritmo() -> float: # quantos segundos do caso correm por segundo de relógio
	if esperando > 0.0:
		return 30.0
	return 6.0 if fazendo else 1.0

func avancar(dt: float) -> void:
	if acabou:
		return
	t += dt
	if esperando > 0.0:
		esperando = maxf(esperando - dt, 0.0)
	_corpo(dt)
	for a in fazendo.duplicate():
		if t >= a.fim:
			fazendo.erase(a)
			_terminar(a)

func _corpo(dt: float) -> void:
	match tipo:
		"anafilaxia": # sem adrenalina que preste, a reação continua subindo
			var forte := _doses.any(func(d: Dictionary) -> bool: return d.alvo >= 0.2 and not d.get("lenta", false))
			var fraca := _doses.any(func(d: Dictionary) -> bool: return d.alvo >= 0.1)
			if not fraca:
				base = minf(base + 0.04 * dt / 60.0, 0.95)
			elif not forte:
				base = minf(base + 0.02 * dt / 60.0, 0.95)
		"vasovagal":
			var tau := 240.0
			if posicao == "deitado" or posicao == "lado":
				tau = 60.0
			elif posicao == "pernas":
				tau = 35.0
			base = maxf(base - base * (1.0 - exp(-dt / tau)), 0.0)
		"hipoglicemia":
			if _doses.is_empty():
				glicemia = maxf(glicemia - 0.35 * dt / 60.0, 18.0)
	alivio = 0.0
	var subiu := 0.0
	for d in _doses:
		if t < d.inicio:
			continue
		d.aplicado += (d.alvo - d.aplicado) * (1.0 - exp(-dt / d.tau))
		if tipo == "hipoglicemia":
			subiu += d.aplicado
		else:
			alivio += d.aplicado
	if tipo == "hipoglicemia" and subiu > 0.0:
		glicemia = _base_glicemia() + subiu

func _base_glicemia() -> float: # o que a glicemia seria sem o que você deu
	var minutos := t / 60.0
	return maxf(41.0 - 0.35 * (atraso / 60.0 + minutos), 18.0)

# ---------------------------------------------------------------- olhar
func ver(qual: String) -> String:
	var texto := olhar(qual)
	var s := sinais()
	match qual:
		"pressao":
			texto = pressao()
			monitor["PA"] = {"texto": texto, "t": t}
		"pulso":
			monitor["FC"] = {"texto": "%d bpm" % roundi(s.fc), "t": t}
			texto = "%s %d por minuto." % [texto, roundi(s.fc)]
		"oximetro":
			monitor["SpO₂"] = {"texto": "%d%%" % roundi(s.spo2), "t": t}
			monitor["FC"] = {"texto": "%d bpm" % roundi(s.fc), "t": t}
			texto = "O aparelho marca %d%% de saturação e %d batimentos." % [roundi(s.spo2), roundi(s.fc)]
		"glicemia":
			var v := roundi(glicemia) if tipo == "hipoglicemia" else (112 if tipo == "avc" else 96)
			monitor["Glic."] = {"texto": "%d mg/dL" % v, "t": t}
			texto = "A fita marca %d mg/dL." % v
		"respiracao":
			texto = "%s Respira %d vezes por minuto." % [texto, roundi(s.fr)]
	vistos.append({"k": qual, "t": t})
	_anotar(qual, _rotulo_do_olhar(qual), {})
	return texto

func _rotulo_do_olhar(qual: String) -> String:
	for o: Array in dados.olhares:
		if o[0] == qual:
			return o[1]
	return qual

func viu(qual: String) -> bool:
	return vistos.any(func(v: Dictionary) -> bool: return v.k == qual)

func quantas_vezes(qual: String) -> int:
	return vistos.filter(func(v: Dictionary) -> bool: return v.k == qual).size()

func quando_viu(qual: String) -> float:
	for v in vistos:
		if v.k == qual:
			return v.t
	return -1.0

# ---------------------------------------------------------------- fazer
func acao(k: String) -> Dictionary:
	for a: Array in dados.acoes:
		if a[0] == k:
			return {"k": a[0], "rotulo": a[1], "segundos": a[2], "quem": a[3], "aba": a[4], "fazendo": a[5]}
	return {}

func livre(quem: String) -> bool:
	return not fazendo.any(func(a: Dictionary) -> bool: return a.quem == quem)

func quem_faz(k: String) -> String: # quem pega essa tarefa agora; vazio se ninguém pode
	var a := acao(k)
	if a.is_empty():
		return ""
	if a.quem == "ninguem":
		return "ninguem" if fazendo.is_empty() else ""
	if a.quem == "voce":
		return "voce" if livre("voce") else ""
	if livre("tecnica"):
		return "tecnica"
	return "voce" if livre("voce") else ""

func impedimento(k: String) -> String: # por que não dá para fazer agora; vazio quando dá
	if acabou:
		return "A urgência já terminou."
	if fazendo.any(func(a: Dictionary) -> bool: return a.k == k):
		return "Já estão fazendo isso."
	match k:
		"soro", "hidrocortisona", "glicose":
			if not acesso:
				return "Ninguém pegou uma veia ainda."
		"acesso":
			if acesso:
				return "A veia já está pega."
		"oxigenio":
			if oxigenio:
				return "A máscara já está no rosto."
		"samu":
			if samu_em >= 0.0:
				return "O SAMU já está vindo."
	if quem_faz(k) == "":
		return "As duas mãos estão ocupadas."
	return ""

func fazer(k: String, extra := {}) -> String: # devolve o que se vê no momento em que começa
	var barrado := impedimento(k)
	if barrado != "":
		return barrado
	var a := acao(k)
	var quem := quem_faz(k)
	var tarefa := {"k": k, "quem": quem, "fim": t + float(a.segundos), "rotulo": a.rotulo, "fazendo": a.fazendo}
	tarefa.merge(extra)
	if k == "esperar1" or k == "esperar5":
		esperando = float(a.segundos)
	fazendo.append(tarefa)
	return _comeco(tarefa)

func _comeco(a: Dictionary) -> String:
	match a.k:
		"esperar1", "esperar5":
			return "Vocês esperam, olhando."
		"adrenalina":
			return "Você aspira %s mL da ampola." % String.num(a.get("dose", 0.5), 1).replace(".", ",")
		"samu":
			return "Você disca 192."
	return "%s %s." % ["Você" if a.quem == "voce" else "A técnica", a.fazendo]

func _terminar(a: Dictionary) -> void:
	var texto := ""
	match a.k:
		"deitar":
			posicao = "deitado"
			texto = "A pessoa está deitada na maca."
		"pernas":
			posicao = "pernas"
			texto = "As pernas estão erguidas no apoio."
		"sentar":
			posicao = "sentado"
			texto = "A pessoa está sentada, apoiada na cabeceira."
		"lado":
			posicao = "lado"
			texto = "A pessoa está virada de lado."
		"oxigenio":
			oxigenio = true
			texto = "A máscara de oxigênio está no rosto, com o fluxo aberto."
		"acesso":
			acesso = true
			texto = "A veia está pega, no dorso da mão."
		"soro":
			soro = true
			texto = "O soro corre aberto."
		"adrenalina":
			texto = _adrenalina(a)
		"salbutamol":
			if tipo == "anafilaxia":
				_doses.append({"alvo": 0.08, "inicio": t + 60.0, "tau": 200.0, "aplicado": 0.0, "lenta": true})
			texto = "Oito jatos com o espaçador, um a um."
		"prometazina":
			texto = "A prometazina entrou. A coceira começa a ceder."
		"hidrocortisona":
			texto = "A hidrocortisona entrou."
		"glicose":
			if tipo == "hipoglicemia":
				_doses.append({"alvo": 90.0, "inicio": t, "tau": 90.0, "aplicado": 0.0})
			texto = "Quatro ampolas de glicose a 50% na veia, devagar."
		"acucar15", "acucar30":
			if not engole():
				texto = _engasgo("o copo")
			else:
				var gramas := 15.0 if a.k == "acucar15" else 30.0
				if tipo == "hipoglicemia":
					_doses.append({"alvo": gramas * 1.35, "inicio": t + 60.0, "tau": 540.0, "aplicado": 0.0})
				texto = "A pessoa bebe o copo todo."
		"pao":
			if not engole():
				texto = _engasgo("o pão")
			else:
				if tipo == "hipoglicemia":
					_doses.append({"alvo": 40.0, "inicio": t + 240.0, "tau": 1500.0, "aplicado": 0.0})
				texto = "Come devagar, com a mão trêmula."
		"aas":
			texto = _engasgo("o comprimido") if not engole() else "O comprimido foi mastigado."
		"captopril":
			texto = _engasgo("o comprimido") if not engole() else "O comprimido ficou debaixo da língua."
		"samu":
			texto = _samu(a)
		"esperar1", "esperar5":
			texto = "O tempo passou."
	if texto != "":
		mensagem = texto
	_anotar(a.k, a.rotulo, a)

func _engasgo(o_que: String) -> String:
	engasgou = true
	return "A pessoa não engole. %s escorre pelo canto da boca e vem uma tosse funda: parte desceu para o pulmão." % o_que.capitalize()

func _adrenalina(a: Dictionary) -> String:
	var via: String = a.get("via", "im")
	var dose: float = a.get("dose", 0.5)
	if tipo != "anafilaxia":
		match via:
			"ev":
				return "Entrou na veia. O coração dispara e a pessoa fica branca de susto."
			_:
				return "A adrenalina entrou. O coração acelera e as mãos tremem."
	match via:
		"im":
			_doses.append({"alvo": clampf(dose * 0.84, 0.0, 0.45), "inicio": t + 60.0, "tau": 150.0, "aplicado": 0.0})
			return "A agulha entra na lateral da coxa, perpendicular. Em um minuto a cor começa a mudar."
		"sc":
			_doses.append({"alvo": clampf(dose * 0.42, 0.0, 0.22), "inicio": t + 180.0, "tau": 420.0, "aplicado": 0.0, "lenta": true})
			return "A agulha entra na prega da pele do braço. O líquido faz um caroço embaixo da pele."
		_:
			base = minf(base + 0.08, 0.95)
			return "Entrou direto na veia. O monitor dispara e a pessoa se encolhe com dor no peito."

func _samu(a: Dictionary) -> String:
	samu_suspeita = a.get("suspeita", "")
	var falta := ""
	if tipo == "hipoglicemia" and not viu("glicemia"):
		falta = "glicemia"
	elif tipo == "avc" and not viu("historia"):
		falta = "hora"
	if falta != "":
		samu_pediu = falta
		samu_em = t + 60.0 * 14.0 + 180.0 # a conversa atrasa o despacho
		return dados.samu[falta]
	samu_em = t + 60.0 * 14.0
	return dados.samu.segue

func samu_chegou() -> bool:
	return samu_em >= 0.0 and t >= samu_em

func _anotar(k: String, texto: String, a: Dictionary) -> void:
	linha.append({"t": t, "k": k, "texto": texto})
	if k != "esperar1" and k != "esperar5" and not _e_olhar(k):
		feitos.append({"k": k, "t": t, "via": a.get("via", ""), "dose": a.get("dose", 0.0), "suspeita": samu_suspeita})

func _e_olhar(k: String) -> bool:
	return dados.olhares.any(func(o: Array) -> bool: return o[0] == k)

func fez(k: String) -> bool:
	return feitos.any(func(f: Dictionary) -> bool: return f.k == k)

func quando(k: String) -> float:
	for f in feitos:
		if f.k == k:
			return f.t
	return -1.0

func dado_de(k: String, chave: String) -> Variant:
	for f in feitos:
		if f.k == k:
			return f.get(chave, null)
	return null

# ---------------------------------------------------------------- o fim
func encerrar(para_onde: String) -> void:
	destino = para_onde
	acabou = true
	linha.append({"t": t, "k": "destino", "texto": {"hospital": "Foi para o hospital", "observar": "Ficou em observação aqui", "liberar": "Foi liberada para casa"}.get(para_onde, para_onde)})

func avaliar() -> Dictionary: # o que a devolutiva mostra: itens, nota de 0 a 1 e o que aconteceu depois
	var itens: Array[Dictionary] = []
	var ganho := 0.0
	var total := 0.0
	for item: Dictionary in dados.avaliacao[tipo]:
		var vale := _condicao(item.se)
		var texto: String = item.sim if vale else item.nao
		var peso: float = item.p
		if peso > 0.0:
			total += peso
			if vale:
				ganho += peso
		elif vale: # os itens de peso negativo só aparecem quando o erro aconteceu
			ganho += peso
		if texto != "":
			itens.append({"texto": texto, "bom": vale if peso > 0.0 else false})
	var nota := clampf(ganho / maxf(total, 1.0), 0.0, 1.0)
	var fim := ""
	for par: Array in dados.fim[tipo]:
		if nota + 0.0001 >= float(par[0]):
			fim = par[1]
			break
	return {"itens": itens, "nota": nota, "fim": fim, "nota_final": dados.notas[tipo], "linha": linha}

func _condicao(se: Dictionary) -> bool:
	for chave: String in se:
		var v: Variant = se[chave]
		match chave:
			"fez":
				if not fez(v):
					return false
			"nao_fez":
				if fez(v):
					return false
			"fez_um":
				if not (v as Array).any(func(k: String) -> bool: return fez(k)):
					return false
			"nao_fez_nenhum":
				if (v as Array).any(func(k: String) -> bool: return fez(k)):
					return false
			"viu":
				if not viu(v):
					return false
			"viu_duas":
				if quantas_vezes(v) < 2:
					return false
			"ate":
				var quando_: float = -1.0
				if se.has("fez"):
					quando_ = quando(se.fez)
				elif se.has("viu"):
					quando_ = quando_viu(se.viu)
				elif se.has("fez_um"):
					for k: String in se.fez_um:
						if fez(k) and (quando_ < 0.0 or quando(k) < quando_):
							quando_ = quando(k)
				if quando_ < 0.0 or quando_ > float(v):
					return false
			"via":
				if dado_de(se.get("fez", ""), "via") != v:
					return false
			"dose":
				var d: Variant = dado_de(se.get("fez", ""), "dose")
				if d == null or float(d) + 0.0001 < float(v):
					return false
			"dose_max":
				var dm: Variant = dado_de(se.get("fez", ""), "dose")
				if dm == null or float(dm) - 0.0001 > float(v):
					return false
			"suspeita":
				if samu_suspeita != v:
					return false
			"engole":
				if (not engasgou) != bool(v):
					return false
			"destino":
				if destino != v:
					return false
			"destino_um":
				if not (v as Array).has(destino):
					return false
	return true

static func hora(segundos: float) -> String:
	return "%d:%02d" % [int(segundos) / 60, int(segundos) % 60]
