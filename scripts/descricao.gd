class_name Descricao
extends RefCounted
# O que você diz ter ouvido no coração: as opções da tela, a frase que vai para os achados e a comparação com o que havia.
# Descrever bem vale tudo, mesmo sem dar nome. O nome só aparece na devolutiva.

const RITMOS := {"regular": "Regular", "irregular": "Irregular, sem padrão", "adiantados": "Batidas adiantadas"}
const EXTRAS := { # chave: [botão, frase]
	"antes_da_1": ["Som antes da 1ª", "um som grave logo antes da primeira bulha"],
	"depois_da_2": ["Som depois da 2ª", "um som grave logo depois da segunda bulha"],
	"1_forte": ["1ª bulha forte", "primeira bulha forte"],
	"estalo_sistole": ["Estalo na sístole", "um estalo no meio da sístole"],
	"estalo_depois": ["Estalo após a 2ª", "um estalo logo depois da segunda bulha"],
	"2_fraca": ["2ª bulha apagada", "segunda bulha apagada"],
	"dupla_no_ar": ["2ª dupla com ar", "segunda bulha que se divide ao puxar o ar"],
	"dupla_sem_ar": ["2ª dupla sem ar", "segunda bulha dupla só ao soltar o ar"],
	"dupla_sempre": ["2ª sempre dupla", "segunda bulha dupla, com ou sem ar"],
	"range": ["Range como couro", "um ranger de couro, em mais de um tempo"],
}
const SOPROS := {"nao": "Não ouvi", "sistole": "Na sístole", "diastole": "Na diástole", "continuo": "Sem parar"}
const LUGARES := {"aortico": ["2º esp. dir.", "no segundo espaço à direita"], "pulmonar": ["2º esp. esq.", "no segundo espaço à esquerda"], "aortico_acessorio": ["3º esq.", "no terceiro espaço à esquerda"],
	"tricuspide": ["4º esq.", "no quarto espaço à esquerda"], "mitral": ["Ponta", "na ponta"], "pescoco": ["Pescoço", "no pescoço"]}
const CAMPOS := { # o resto do sopro: campo: [rótulo, {chave: [botão, frase]}]
	"vai": ["Vai para", {"lugar_nenhum": ["Lugar nenhum", "sem irradiar"], "pescoco": ["Pescoço", "que vai para o pescoço"], "axila": ["Axila", "que vai para a axila"]}],
	"som": ["Som", {"suave": ["Suave", "suave"], "rude": ["Rude", "rude"], "musical": ["Musical", "musical"], "agudo": ["Agudo", "agudo, soprado"], "grave": ["Grave", "grave, como um tambor ao longe"]}],
	"forma": ["Forma", {"cresce_diminui": ["Sobe e desce", "que cresce e diminui"], "reto": ["Sempre igual", "com a mesma força do começo ao fim"], "diminui": ["Vai sumindo", "que vai sumindo"]}],
	"forca": ["Força", {"fraco": ["Fraco", "fraco"], "medio": ["Médio", "de força média"], "forte": ["A mão sente", "forte, com vibração que a mão sente"]}],
	"muda": ["Em pé", {"diminui": ["Diminui", "que diminui em pé"], "aumenta": ["Aumenta", "que aumenta em pé"]}],
}
const SOM_DO_TIMBRE := {"suave": ["suave"], "rude": ["rude"], "musical": ["musical", "suave"], "soprado": ["agudo"], "suspiro": ["agudo", "suave"], "ruflar": ["grave"], "maquina": ["rude"]}

static func vazia() -> Dictionary:
	return {"ritmo": "", "extras": [], "sopro": ""}

static func normal() -> Dictionary:
	return {"ritmo": "regular", "extras": [], "sopro": "nao"}

static func pronta(d: Dictionary) -> bool:
	return d.ritmo != "" and d.sopro != "" and (d.sopro == "nao" or d.has("onde"))

static func em_texto(d: Dictionary, fc := 0) -> String:
	var frases := []
	var extras: Array = d.extras.map(func(e: String) -> String: return EXTRAS[e][1])
	var ritmo: String = {"regular": "Ritmo regular", "irregular": "Ritmo irregular, sem padrão", "adiantados": "Ritmo regular, com batidas adiantadas"}[d.ritmo]
	if d.sopro == "nao":
		frases.append(ritmo + (" em 2 tempos, sem sopros" if extras.is_empty() and d.ritmo == "regular" else ""))
	else:
		frases.append(ritmo)
	if extras:
		var lista: String = ", ".join(extras.slice(0, -1)) + (" e " if extras.size() > 1 else "") + extras[-1]
		frases.append(lista[0].to_upper() + lista.substr(1))
	if d.sopro != "nao":
		var s: String = "Sopro " + {"sistole": "na sístole", "diastole": "na diástole", "continuo": "contínuo"}[d.sopro] + ", mais forte " + LUGARES[d.onde][1]
		for c: String in CAMPOS:
			if d.has(c):
				s += ", " + CAMPOS[c][1][d[c]][1]
		frases.append(s)
	elif extras or d.ritmo != "regular":
		frases.append("Sem sopros")
	if fc > 0:
		frases.append("FC %d bpm" % fc)
	return ". ".join(frases) + "."

# ---------- o que havia de fato
static func verdade(coracao: Dictionary) -> Dictionary: # nas mesmas palavras da tela; nos campos do sopro, tudo o que se aceita
	var v := {"ritmo": "irregular" if coracao.get("ritmo", "regular").begins_with("irregular") else coracao.get("ritmo", "regular"), "extras": [], "normais": [], "sopro": "nao", "sons": []}
	if float(coracao.get("b1", {}).get("volume", 1.0)) > 1.2:
		v.extras.append("1_forte")
	if float(coracao.get("b2", {}).get("volume", 1.0)) < 0.6:
		v.extras.append("2_fraca")
	var maior := {}
	for a: Dictionary in coracao.get("achados", []):
		v.sons.append(a.get("som", ""))
		match a.tipo:
			"bulha": v.extras.append("depois_da_2" if a.qual == "terceira" else "antes_da_1")
			"clique": v.extras.append("estalo_sistole")
			"estalido": v.extras.append("estalo_depois")
			"atrito": v.extras.append("range")
			"desdobramento":
				var qual: String = {"puxar_o_ar": "dupla_no_ar", "soltar_o_ar": "dupla_sem_ar", "sempre": "dupla_sempre"}[a.quando]
				(v.normais if a.get("normal", false) else v.extras).append(qual)
			"sopro":
				if maior.is_empty() or a.get("depois_do_clique", false):
					maior = a
	if maior:
		var alto: float = maior.focos.values().max()
		v.sopro = maior.fase
		v.onde = maior.focos.keys().filter(func(f: String) -> bool: return maior.focos[f] >= alto * 0.95)
		v.vai = maior.irradia if maior.irradia else ["lugar_nenhum"]
		v.som = SOM_DO_TIMBRE[maior.timbre]
		v.forma = [maior.forma if maior.forma != "cresce" else "reto"]
		v.forca = ["fraco"] if maior.grau <= 2 else ["medio", "fraco"] if maior.grau == 3 else ["forte"]
		var em_pe := float(maior.posicao.get("em_pe", maior.posicao.get("sentado", 1.0))) / float(maior.posicao.get("deitado", 1.0))
		v.muda = ["aumenta"] if em_pe > 1.15 else ["diminui"] if em_pe < 0.85 else []
		v.importa = maior.fase != "sistole" or int(maior.grau) >= 3
	return v

static func corrigir(d: Dictionary, coracao: Dictionary) -> Dictionary: # {vale: 0 a 1, texto}
	var v := verdade(coracao)
	var t := []
	var vale := 1.0
	var nomes: Dictionary = Ficha.ler("res://dados/coracao.json").nomes
	if d.ritmo != v.ritmo:
		vale -= 0.4
		t.append("O ritmo era %s." % {"regular": "regular", "irregular": "irregular, sem padrão", "adiantados": "regular, com batidas adiantadas"}[v.ritmo])
	if v.sopro == "nao" and d.sopro != "nao":
		vale -= 0.6
		t.append("Você descreveu um sopro que este coração não tem. Inventar um achado custa mais do que perder um sopro inocente: vira exame, medo e rótulo.")
	elif v.sopro != "nao" and d.sopro == "nao":
		vale -= 0.6 if v.importa else 0.2
		var foi: bool = v.onde.any(func(f: String) -> bool: return f in d.get("ouviu", []))
		t.append("Havia um sopro %s, %s.%s" % [{"sistole": "na sístole", "diastole": "na diástole", "continuo": "contínuo"}[v.sopro], LUGARES[v.onde[0]][1], "" if foi else " Você não pôs o estetoscópio ali."])
	elif v.sopro != "nao" and d.sopro != v.sopro:
		vale -= 0.6
		t.append("O sopro era %s, não %s. A bulha que bate junto com o pulso do pescoço é a primeira; o que vem logo depois dela é a sístole. Trocar as duas troca uma valva que não abre por uma que não fecha." % [SOPROS[v.sopro].to_lower(), SOPROS[d.sopro].to_lower()])
	elif v.sopro != "nao":
		var erros := []
		if d.onde not in v.onde:
			vale -= 0.15
			erros.append("era mais forte %s" % LUGARES[v.onde[0]][1])
		for c: String in CAMPOS:
			if d.has(c) and v[c] and d[c] not in v[c]:
				vale -= 0.1
				erros.append("era um sopro %s" % CAMPOS[c][1][v[c][0]][1] if c in ["som", "forca"] else "é um sopro %s" % CAMPOS[c][1][v[c][0]][1])
		t.append("Você acertou a fase do sopro%s." % (", mas " + "; ".join(erros) if erros else " e o descreveu bem"))
	var faltou: Array = v.extras.filter(func(e: String) -> bool: return e not in d.extras)
	var sobrou: Array = d.extras.filter(func(e: String) -> bool: return e not in v.extras and e not in v.normais)
	if faltou:
		vale -= 0.2
		t.append("Faltou descrever: %s." % ", ".join(faltou.map(func(e: String) -> String: return EXTRAS[e][1])))
	if sobrou:
		vale -= 0.3
		t.append("Você descreveu o que não havia: %s." % ", ".join(sobrou.map(func(e: String) -> String: return EXTRAS[e][1])))
	if v.sopro == "sistole" and v.muda and not d.has("muda") and d.get("ouviu", []) and "em_pe" not in d.get("posicoes", []) and "valsalva" not in d.get("manobras", []): # só se conta depois
		t.append("Você não ouviu em pé. Este sopro %s, e é isso que separa o inocente do que vem do músculo do coração." % ("aumenta" if "aumenta" in v.muda else "diminui"))
	var chamam: Array = v.sons.filter(func(s: String) -> bool: return nomes.has(s)).map(func(s: String) -> String: return nomes[s])
	if chamam:
		t.append("O que havia tem nome: %s." % " e ".join(chamam))
	elif t.is_empty():
		t.append("Coração normal, e você disse isso.")
	return {"vale": clampf(vale, 0.0, 1.0), "texto": " ".join(t)}
