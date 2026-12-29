class_name Agenda
extends RefCounted
# Quem vem em cada dia, que horas são e o que a comunidade pensa de você.
# O dia começa quando a UBS abre. Encerrar a consulta marca o retorno; fechar a UBS faz o calendário andar.

const SEMANA := ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"]
const MESES := ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"]
const FAMA := [[80, "Nome respeitado na cidade"], [60, "Referência da região"], [40, "Confiança do bairro"], [20, "Rosto conhecido"], [0, "Novidade no bairro"]]

const HOSPITAL := ["Chamar o SAMU agora", "Enviar ao hospital hoje", "Psiquiatria no mesmo dia"]

const ESQUECIDO := 14 # dias com um resultado grave parado até a pessoa aparecer sozinha
const DIAS_ENTRE_URGENCIAS := 18 # ninguém passa mal na sala de espera toda semana

static var tempo: Dictionary = Ficha.ler("res://dados/tempo.json") # todos os números do relógio; os horários enchem na ordem da lista

var raiz: String
var hoje: String # AAAA-MM-DD
var aberta := false # a UBS já abriu hoje
var minuto: float # desde a meia-noite
var atual := "" # quem está no consultório
var chamado_as := 0.0
var visitas: Array = [] # [{id, data, hora, consulta, feita}]; "veio" só em quem não marcou: "sozinha" ou "procurada"
var prestigio := 10 # de 0 a 100
var experiencia := {} # tema: consultas boas
var dificuldade := "simples" # como os achados aparecem no prontuário; vale para as próximas consultas
var verbetes: Array[String] = [] # já abertos, em qualquer consulta
var urgencias := {"feitas": [], "ultima": "", "quem": "", "quando": -1.0, "insistiu": false} # quem já passou mal na sala de espera, e quem está passando agora
var pacientes := {} # id: {nome, identificacao, retrato, queixa}
var farmacia := Farmacia.new()
var _bandeja: Array = []
var _dias_de := {} # id: [consulta, dias em que chega resultado]
var _bandeja_de := "" # o dia e as visitas de quando a lista foi montada
var sorte := RandomNumberGenerator.new() # decide quem vem e em que ordem; nunca mexe nos dados clínicos

func _init(raiz_dos_dados := "user://pacientes", semente := 0, lista := "res://dados/pacientes.json") -> void:
	raiz = raiz_dos_dados
	if semente: # para os testes repetirem o mesmo sorteio
		sorte.seed = semente
	minuto = turnos()[0][0]
	var d := Ficha.ler(lista)
	hoje = d.inicio
	for id: String in d.longos + d.curtos:
		var caso := Ficha.ler(caminho(id))
		pacientes[id] = {"nome": caso.nome, "identificacao": caso.identificacao, "retrato": caso.retrato, "queixa": _sem_cumprimento(caso.falas[0][1]), "tema": caso.tema, "curta": caso.get("curta", false)}
	_carregar()
	visitas = visitas.filter(func(v: Dictionary) -> bool: return pacientes.has(v.id))
	if not pacientes.has(atual):
		atual = ""
	_sortear(d)

func _sortear(d: Dictionary) -> void: # distribui quem ainda não tem visita, inclusive casos novos numa agenda antiga
	var sem_visita := func(id: String) -> bool: return visitas.all(func(v: Dictionary) -> bool: return v.id != id)
	var longos: Array = d.longos.filter(sem_visita)
	var curtos: Array = d.curtos.filter(sem_visita)
	_embaralhar(longos)
	_embaralhar(curtos)
	var dia := util(somar(hoje, 1)) if aberta else hoje
	while longos or curtos: # um caso longo por dia, e o último horário livre para os retornos
		var marcados: Array = visitas.filter(func(v: Dictionary) -> bool: return v.data == dia).map(func(v: Dictionary) -> String: return v.id)
		var vagas: int = tempo.horarios.size() - 1 - marcados.size()
		var do_dia := []
		for fila: Array in [longos, curtos]:
			for id: String in fila.duplicate():
				if do_dia.size() < vagas and not (fila == longos and do_dia) and not _tem_par(id, do_dia + marcados, d.pares):
					do_dia.append(id)
					fila.erase(id)
		_embaralhar(do_dia)
		for id: String in do_dia:
			var n := 1
			while Ficha.ler("%s/%s/consulta_%d.json" % [raiz, id, n]).has("conduta"): # nunca reabre uma consulta encerrada
				n += 1
			_marcar(id, dia, n)
		dia = util(somar(dia, 1))

static func _sem_cumprimento(fala: String) -> String:
	var t := RegEx.create_from_string("^(Bom dia|Boa tarde|Doutor)[.,] *").sub(fala, "")
	return t.left(1).to_upper() + t.substr(1)

func _embaralhar(lista: Array) -> void:
	for i in range(lista.size() - 1, 0, -1):
		var j := sorte.randi_range(0, i)
		var guardado: Variant = lista[i]
		lista[i] = lista[j]
		lista[j] = guardado

static func _tem_par(id: String, outros: Array, pares: Array) -> bool: # casos feitos para comparar não caem no mesmo dia
	return pares.any(func(p: Dictionary) -> bool: return id in p.ids and p.ids.any(func(x: String) -> bool: return x != id and x in outros))

static func caminho(id: String) -> String:
	return "res://dados/%s.json" % id

# ---------- visitas
func de_hoje() -> Array:
	var lista := visitas.filter(func(v: Dictionary) -> bool: return v.data == hoje)
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.hora < b.hora)
	return lista

func pendentes() -> Array: # de hoje, ainda sem atendimento
	return de_hoje().filter(func(v: Dictionary) -> bool: return not v.feita and v.id != atual)

func esperando() -> Array: # já chegou e está na sala de espera
	return pendentes().filter(func(v: Dictionary) -> bool: return aberta and v.hora <= minuto)

func proximas() -> Array:
	var lista := visitas.filter(func(v: Dictionary) -> bool: return v.data > hoje)
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.data + str(int(a.hora)).pad_zeros(4) < b.data + str(int(b.hora)).pad_zeros(4))
	return lista

func surpresa(v: Dictionary) -> bool: # vem sem ter marcado, e o posto ainda não sabe
	return v.get("veio", "") == "sozinha" and not v.feita and (v.data > hoje or (v.data == hoje and v.id != atual and not (aberta and v.hora <= minuto)))

func marcadas(lista: Array) -> Array: # o que a agenda mostra: sem quem vai aparecer por conta própria
	return lista.filter(func(v: Dictionary) -> bool: return not surpresa(v))

func sem_retorno() -> Array: # ids de quem já foi atendido e não tem volta marcada
	return pacientes.keys().filter(func(id: String) -> bool:
		return visitas.all(func(v: Dictionary) -> bool: return v.id != id or v.feita or surpresa(v)))

func chamar(id: String) -> Ficha:
	for v: Dictionary in esperando():
		if v.id == id:
			atual = id
			chamado_as = minuto
			salvar()
			var f := abrir(v)
			if f.perguntas.is_empty():
				f.dificuldade = dificuldade
			if minuto - v.hora > tempo.espera_que_irrita and f.perguntas.is_empty():
				f.vinculo -= 1
				f.achar("Recepção: esperou %d minutos para entrar." % int(minuto - v.hora))
			return f
	return null

func abrir(v: Dictionary) -> Ficha: # também serve para completar o prontuário depois
	return Ficha.new(caminho(v.id), raiz, int(v.consulta), v.data, v.get("veio", ""))

func visita_atual() -> Dictionary:
	for v: Dictionary in de_hoje():
		if v.id == atual and not v.feita:
			return v
	return {}

func encerrar_consulta(f: Ficha, conduta: Dictionary) -> bool: # a devolutiva já vem dentro da conduta
	var v := visita_atual()
	var toma: Array = f.completa(conduta).usando
	if v.is_empty() or not f.encerrar(conduta):
		return false
	if HOSPITAL.all(func(c: String) -> bool: return c not in conduta.get("cuidados", [])): # quem vai para o hospital não passa na farmácia
		farmacia.receitar(v.id, toma)
	v.feita = true
	atual = ""
	_dias_de.erase(v.id)
	if conduta.has("devolutiva"):
		prestigio = clampi(prestigio + int(conduta.devolutiva.prestigio), 0, 100)
		if conduta.devolutiva.boa:
			experiencia[f.caso.tema] = int(experiencia.get(f.caso.tema, 0)) + 1
	var dias := f.prazo(int(conduta.retorno))
	if dias > 0:
		_marcar(v.id, util(somar(hoje, dias)), int(v.consulta) + 1, "" if int(conduta.retorno) > 0 or HOSPITAL.any(func(c: String) -> bool: return c in conduta.get("cuidados", [])) else "sozinha")
	return salvar()

func receber_ja(id: String, consulta: int) -> void: # modo desenvolvedor: a pessoa está na sala de espera agora
	visitas = visitas.filter(func(v: Dictionary) -> bool: return v.id != id)
	_dias_de.erase(id)
	aberta = true
	visitas.append({"id": id, "data": hoje, "hora": floorf(minuto), "consulta": consulta, "feita": false})

func pular(dias: int) -> void: # modo desenvolvedor: 0 vai até o próximo dia com gente; quem ficou para trás vem junto
	farmacia.fechar_dia(hoje)
	var futuras := proximas()
	hoje = util(somar(hoje, dias)) if dias else futuras[0].data if futuras else util(somar(hoje, 1))
	for v: Dictionary in visitas.filter(func(x: Dictionary) -> bool: return not x.feita and x.data < hoje):
		visitas.erase(v)
		_marcar(v.id, hoje, int(v.consulta), v.get("veio", ""))
	farmacia.receber(hoje)
	aberta = false
	minuto = turnos()[0][0]
	salvar()

func chamar_de_volta(id: String) -> void: # o agente de saúde procura quem saiu sem retorno
	visitas = visitas.filter(func(v: Dictionary) -> bool: return v.id != id or v.feita) # ia aparecer sozinha mais tarde
	_marcar(id, util(somar(hoje, 1)), int(_ultima_feita(id).get("consulta", 0)) + 1, "procurada")
	salvar()

# ---------- a bandeja de resultados
# ---------- quem passa mal na sala de espera
func sortear_urgencia(paciente: String) -> void: # na hora em que a consulta começa, decide se alguém vai passar mal no meio dela
	if urgencias.quem != "" or paciente == "":
		return
	if urgencias.ultima != "" and entre(urgencias.ultima, hoje) < DIAS_ENTRE_URGENCIAS:
		return
	var h := absi(hash(hoje + paciente))
	if h % 100 >= 45:
		return
	var todos: Array = Urgencia.dados.pessoas.keys()
	var faltam: Array = todos.filter(func(k: String) -> bool: return not urgencias.feitas.has(k))
	if faltam.is_empty(): # todos já apareceram uma vez: a roda recomeça
		urgencias.feitas = []
		faltam = todos
	urgencias.quem = faltam[h % faltam.size()]
	urgencias.quando = minuto + 3.0 + float(h % 5)
	urgencias.insistiu = false

func urgencia_na_hora() -> String: # quem está passando mal agora, se já é a hora
	if urgencias.quem == "" or urgencias.quando < 0.0 or minuto < urgencias.quando:
		return ""
	return urgencias.quem

func urgencia_depois(minutos: float) -> void: # você disse que termina a consulta primeiro
	urgencias.quando = minuto + minutos
	urgencias.insistiu = true

func urgencia_feita() -> void:
	if urgencias.quem != "" and not urgencias.feitas.has(urgencias.quem):
		urgencias.feitas.append(urgencias.quem)
	urgencias.ultima = hoje
	urgencias.quem = ""
	urgencias.quando = -1.0
	urgencias.insistiu = false

func bandeja() -> Array: # o que chegou e ninguém resolveu: [{id, consulta, chave, exame, vez, pedido, chega, texto, devia, volta}]; volta é o dia marcado, ou vazio
	if _bandeja_de != hoje + atual + str(visitas.size()):
		_bandeja_de = hoje + atual + str(visitas.size())
		_bandeja = []
		for id: String in pacientes:
			if id == atual or _chegadas(id).all(func(dia: String) -> bool: return dia > hoje):
				continue
			var ultima := _ultima_feita(id)
			var volta: Array = visitas.filter(func(v: Dictionary) -> bool: return v.id == id and not v.feita and not surpresa(v))
			for p: Dictionary in abrir(ultima).chegaram(hoje, volta[0].data if volta else ""):
				_bandeja.append(p.merged({"id": id, "consulta": int(ultima.consulta), "volta": volta[0].data if volta else ""}))
		_bandeja.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.chega + a.id + a.chave < b.chega + b.id + b.chave)
	return _bandeja

func _proximo_resultado() -> String: # o dia em que chega o primeiro resultado ainda a caminho; vazio se não há nenhum
	var dias := []
	for id: String in pacientes:
		dias.append_array(_chegadas(id).filter(func(dia: String) -> bool: return dia > hoje))
	return dias.min() if dias else ""

func _chegadas(id: String) -> Array: # os dias dos resultados que ninguém resolveu desde a última consulta. Abrir a ficha é caro, então fica guardado
	var ultima := _ultima_feita(id)
	if ultima.is_empty():
		return []
	if not _dias_de.has(id) or _dias_de[id][0] != int(ultima.consulta):
		_dias_de[id] = [int(ultima.consulta), abrir(ultima).a_caminho() if _pediu(id, int(ultima.consulta)) else []]
	return _dias_de[id][1]

func _ultima_feita(id: String) -> Dictionary:
	var saida := {}
	for v: Dictionary in visitas:
		if v.id == id and v.feita and int(v.consulta) > int(saida.get("consulta", 0)):
			saida = v
	return saida

func _pediu(id: String, ate: int) -> bool: # sem abrir a ficha, que é mais caro
	return range(1, ate + 1).any(func(n: int) -> bool:
		var d := Ficha.ler("%s/%s/consulta_%d.json" % [raiz, id, n])
		return d.get("conduta", {}).get("exames", []) or d.get("refeitos", []))

func resolver(r: Dictionary, fez: String, marcas: Array) -> String: # guarda o que você fez com o resultado; devolve o dia em que a pessoa vem, ou vazio
	var ultima := _ultima_feita(r.id)
	var f := abrir(ultima)
	f.decidir(r, fez, marcas, hoje)
	_dias_de.erase(r.id)
	var dia: String = r.volta
	if fez == "chamar":
		dia = _encaixar(r.id, util(somar(hoje, 1)), int(ultima.consulta) + 1)
	elif fez == "hospital": # a volta passa a ser a de quem foi internado
		var dias := maxi(f.prazo(int(f.conduta.retorno), false), 7)
		dia = _encaixar(r.id, util([somar(f.data, dias), somar(hoje, 1)].max()), int(ultima.consulta) + 1)
	elif fez == "esperar" and r.volta == "" and _era_urgente(r): # ficou arquivado, e a pessoa piorou em casa
		_vem_sozinha(r.id, somar(hoje, 7 if "hospital" in r.devia.serve else 28))
	_bandeja_de = ""
	salvar()
	return dia

static func _era_urgente(r: Dictionary) -> bool: # não dava para esperar uma volta que ninguém marcou
	return "esperar" not in r.devia.serve and ("hospital" in r.devia.serve or ("chamar" in r.devia.serve and "repetir" not in r.devia.serve))

func _vem_sozinha(id: String, data: String) -> void: # se já ia aparecer antes disso, fica como estava
	if visitas.any(func(v: Dictionary) -> bool: return v.id == id and not v.feita and v.data <= data):
		return
	visitas = visitas.filter(func(v: Dictionary) -> bool: return v.id != id or v.feita)
	_marcar(id, util(data), int(_ultima_feita(id).consulta) + 1, "sozinha")

func _encaixar(id: String, data: String, consulta: int) -> String: # quem foi chamado às pressas entra no dia, mesmo cheio
	visitas = visitas.filter(func(v: Dictionary) -> bool: return v.id != id or v.feita)
	for h: String in tempo.horarios + tempo.encaixes:
		if visitas.all(func(v: Dictionary) -> bool: return v.data != data or v.hora != minutos(h)):
			visitas.append({"id": id, "data": data, "hora": minutos(h), "consulta": consulta, "feita": false})
			return data
	_marcar(id, data, consulta)
	return visitas[-1].data

func _marcar(id: String, data: String, consulta: int, veio := "") -> void: # no primeiro horário livre, sem passar do limite do dia
	while true:
		for h: String in tempo.horarios:
			if visitas.all(func(v: Dictionary) -> bool: return v.data != data or v.hora != minutos(h)):
				visitas.append({"id": id, "data": data, "hora": minutos(h), "consulta": consulta, "feita": false}.merged({"veio": veio} if veio else {}))
				return
		data = util(somar(data, 1))

# ---------- farmácia
func mandar_para_central(id: String, r: String) -> void: # pagar pelo que devia ser de graça pega mal; o que o SUS não tem, não
	if farmacia.enviar(id, r) and Farmacia.do_sus(r):
		prestigio = maxi(prestigio - 1, 0)

# ---------- o dia
func abrir_ubs() -> void:
	aberta = true
	minuto = turnos()[0][0]
	salvar()

func pode_fechar() -> bool:
	return aberta and atual == "" and (pendentes().is_empty() or minuto >= turnos()[-1][1])

func fechar_ubs() -> int: # devolve quantos dias passaram até o próximo com gente marcada ou com resultado para ler
	var antes := hoje
	var amanha := util(somar(hoje, 1))
	for v: Dictionary in pendentes():
		visitas.erase(v)
		_marcar(v.id, amanha, int(v.consulta), v.get("veio", ""))
		prestigio = maxi(prestigio - 1, 0) # veio e voltou para casa sem atendimento
	prestigio = maxi(prestigio - farmacia.fechar_dia(hoje), 0) # foi para casa sem o remédio
	for r: Dictionary in bandeja().duplicate(): # um resultado grave que ninguém resolveu, de quem não tem volta
		if r.volta == "" and _era_urgente(r):
			_vem_sozinha(r.id, [amanha, somar(r.chega, ESQUECIDO)].max())
	var futuras := proximas()
	var resultado := _proximo_resultado()
	hoje = futuras[0].data if futuras else amanha
	if resultado != "" and (resultado < hoje or futuras.is_empty()): # sem parar aqui, ninguém teria como ligar a tempo
		hoje = [util(resultado), amanha].max()
	farmacia.receber(hoje)
	aberta = false
	minuto = turnos()[0][0]
	salvar()
	return entre(antes, hoje)

func intervalo() -> bool:
	return aberta and turnos().all(func(t: Array) -> bool: return minuto < t[0] or minuto >= t[1])

func proximo_evento() -> float: # para onde o relógio pula quando não há ninguém esperando; -1 se não há o que adiantar
	if not aberta or atual != "":
		return -1.0
	if intervalo():
		for t: Array in turnos():
			if t[0] > minuto:
				return t[0]
		return -1.0
	var alvos := []
	for v: Dictionary in pendentes():
		if v.hora > minuto:
			alvos.append(v.hora)
	for t: Array in turnos():
		if t[1] > minuto and (pendentes() or t[0] <= minuto):
			alvos.append(t[1])
	return alvos.min() if esperando().is_empty() and alvos else -1.0

func adiantar() -> void:
	if proximo_evento() > 0:
		minuto = proximo_evento()
		salvar()

func correr(delta: float, tema := "") -> void: # sem tema, ninguém está na sala
	if aberta:
		minuto += delta / (tempo.segundos_por_minuto_fora_da_consulta if tema == "" else segundos_por_minuto(tema))

func gastar(minutos_gastos: float) -> void:
	minuto += minutos_gastos

func dominio(tema: String) -> float: # 0 a 1
	return minf(int(experiencia.get(tema, 0)) / float(tempo.consultas_boas_para_dominar), 1.0)

func segundos_por_minuto(tema: String) -> float:
	return lerpf(tempo.segundos_por_minuto_tema_novo, tempo.segundos_por_minuto_tema_dominado, dominio(tema))

func duracao() -> int: # da consulta em curso
	return int(minuto - chamado_as)

func pressao() -> int: # 0 em dia, 1 acabando, 2 acabou, 3 a sala de espera reclama; nenhuma encerra a consulta
	if atual == "":
		return 0
	var sobra: float = tempo.minutos_por_consulta - (minuto - chamado_as)
	return 3 if sobra <= -tempo.murmurio_depois_do_fim else 2 if sobra <= 0 else 1 if sobra <= tempo.aviso_antes_do_fim else 0

func relogio() -> String:
	return hora(minuto) + ("  %d/%d min" % [duracao(), tempo.minutos_por_consulta] if atual != "" else "")

func fama() -> String:
	for f: Array in FAMA:
		if prestigio >= f[0]:
			return f[1]
	return ""

# ---------- arquivo
static func arquivar(pasta: String) -> bool: # põe o jogo atual ao lado, com número, para começar outro
	var n := 1
	while DirAccess.dir_exists_absolute("%s_guardado_%d" % [pasta, n]):
		n += 1
	return DirAccess.rename_absolute(pasta, "%s_guardado_%d" % [pasta, n]) == OK

func salvar() -> bool:
	DirAccess.make_dir_recursive_absolute(raiz)
	var f := FileAccess.open(raiz + "/agenda.json", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"hoje": hoje, "aberta": aberta, "minuto": minuto, "atual": atual, "chamado_as": chamado_as, "urgencias": urgencias,
		"visitas": visitas, "prestigio": prestigio, "experiencia": experiencia, "verbetes": verbetes, "dificuldade": dificuldade, "farmacia": farmacia.guardar()}, "  "))
	return true

func _carregar() -> void:
	var arquivo := raiz + "/agenda.json"
	var d := Ficha.ler(arquivo)
	if not d.has_all(["hoje", "aberta", "minuto", "atual", "chamado_as", "visitas", "prestigio", "experiencia", "verbetes"]):
		if FileAccess.file_exists(arquivo): # guarda o que não deu para ler
			DirAccess.copy_absolute(arquivo, raiz + "/agenda_com_defeito.json")
		return
	hoje = d.hoje
	aberta = d.aberta
	minuto = d.minuto
	atual = d.atual
	chamado_as = d.chamado_as
	visitas = d.visitas
	prestigio = int(d.prestigio)
	experiencia = d.experiencia
	verbetes.assign(d.verbetes)
	dificuldade = d.get("dificuldade", dificuldade)
	urgencias.merge(d.get("urgencias", {}), true)
	farmacia.carregar(d.get("farmacia", {}))
	farmacia.receitas = farmacia.receitas.filter(func(x: Dictionary) -> bool: return pacientes.has(x.id))

# ---------- horas e datas
static func minutos(h: String) -> float:
	return int(h.get_slice(":", 0)) * 60.0 + int(h.get_slice(":", 1))

static func turnos() -> Array:
	return tempo.turnos.map(func(t: Array) -> Array: return [minutos(t[0]), minutos(t[1])])

static func hora(m: float) -> String:
	return "%02d:%02d" % [int(m) / 60, int(m) % 60]

static func somar(data: String, dias: int) -> String:
	return Time.get_date_string_from_unix_time(Time.get_unix_time_from_datetime_string(data) + dias * 86400)

static func entre(a: String, b: String) -> int:
	return int((Time.get_unix_time_from_datetime_string(b) - Time.get_unix_time_from_datetime_string(a)) / 86400.0)

static func _partes(data: String) -> Dictionary:
	return Time.get_datetime_dict_from_datetime_string(data, true)

static func util(data: String) -> String: # sábado e domingo passam para segunda
	return somar(data, {6: 2, 0: 1}.get(_partes(data).weekday, 0))

static func por_extenso(data: String) -> String:
	var p := _partes(data)
	return "%s, %d de %s de %d" % [SEMANA[p.weekday], p.day, MESES[p.month - 1], p.year]

static func curta(data: String) -> String:
	var p := _partes(data)
	return "%02d/%02d/%d" % [p.day, p.month, p.year]
