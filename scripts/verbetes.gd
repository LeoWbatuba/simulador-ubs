class_name Verbetes
extends RefCounted
# Lê os verbetes (Markdown no padrão do Obsidian) e acha seus nomes e sinônimos num texto.

const PASTA := "res://verbetes"
const COM_ACENTO := "áàâãäéêèíìîóòôõöúùûüç"
const SEM_ACENTO := "aaaaaeeeiiiooooouuuuc"

static var _todos := {} # id: {nome, sinonimos, conferido, corpo}
static var _termos: Array = [] # [texto normalizado, id], do mais longo ao mais curto

static func todos() -> Dictionary:
	if _todos.is_empty():
		_ler()
	return _todos

static func normal(t: String) -> String: # mesmo comprimento do original
	t = t.to_lower()
	for i in COM_ACENTO.length():
		t = t.replace(COM_ACENTO[i], SEM_ACENTO[i])
	return t

static func id_de(nome: String) -> String:
	todos()
	for par: Array in _termos:
		if par[0] == normal(nome):
			return par[1]
	return ""

static func achar(texto: String) -> Array: # [{id, inicio, fim}], sem sobreposição
	todos()
	var t := normal(texto)
	var usado := {}
	var saida := []
	for par: Array in _termos:
		var i := t.find(par[0])
		while i >= 0:
			var fim: int = i + par[0].length()
			var livre := not (_letra(t, i - 1) or _letra(t, fim))
			for k in range(i, fim):
				livre = livre and not usado.has(k)
			if livre:
				for k in range(i, fim):
					usado[k] = true
				saida.append({"id": par[1], "inicio": i, "fim": fim})
			i = t.find(par[0], fim)
	return saida

static func em_bbcode(id: String) -> String:
	var t: String = todos()[id].corpo
	t = _trocar(t, "\\[\\[([^\\]|]+)\\|([^\\]]+)\\]\\]", func(m: RegExMatch) -> String: return _link(m.get_string(1), m.get_string(2)))
	t = _trocar(t, "\\[\\[([^\\]|]+)\\]\\]", func(m: RegExMatch) -> String: return _link(m.get_string(1), m.get_string(1)))
	t = _trocar(t, "\\[([^\\]]+)\\]\\((https?://[^)]+)\\)", func(m: RegExMatch) -> String: return "[url=%s][color=#3a639f]%s[/color][/url]" % [m.get_string(2), m.get_string(1)])
	t = _trocar(t, "\\*\\*([^*]+)\\*\\*", func(m: RegExMatch) -> String: return "[color=#9c4f3f]%s[/color]" % m.get_string(1))
	return t

static func _link(alvo: String, texto: String) -> String:
	return "[url=verbete:%s][color=#1f7a68]%s[/color][/url]" % [id_de(alvo), texto]

static func _trocar(t: String, padrao: String, f: Callable) -> String:
	var achados := RegEx.create_from_string(padrao).search_all(t)
	achados.reverse()
	for m in achados:
		t = t.substr(0, m.get_start()) + f.call(m) + t.substr(m.get_end())
	return t

static func _letra(t: String, i: int) -> bool:
	return i >= 0 and i < t.length() and ((t[i] >= "a" and t[i] <= "z") or (t[i] >= "0" and t[i] <= "9"))

static func _ler() -> void:
	for arquivo in DirAccess.get_files_at(PASTA):
		if not arquivo.ends_with(".md"):
			continue
		var partes := FileAccess.get_file_as_string(PASTA + "/" + arquivo).split("---\n", true, 2)
		var v := {"corpo": partes[2].strip_edges()}
		for linha in partes[1].split("\n", false):
			v[linha.get_slice(": ", 0)] = linha.substr(linha.find(": ") + 2)
		var id := arquivo.get_basename()
		_todos[id] = v
		for termo: String in Array(v.sinonimos.split("; ")) + [v.nome]:
			var par := [normal(termo), id]
			if par not in _termos:
				_termos.append(par)
	_termos.sort_custom(func(a: Array, b: Array) -> bool: return a[0].length() > b[0].length())
