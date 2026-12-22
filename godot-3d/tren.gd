class_name TrEN
extends Translation
## Traduzione italiano -> inglese. Il testo del gioco resta in italiano nel codice:
## qui lo si traduce al momento di mostrarlo (frase intera, modello con %d/%s, oppure pezzi).

const LETTER := "A-Za-zÀ-ÿ"

var D: Dictionary = {}
var rules: Array = []      # [lunghezza_chiave, tipo(0 testo,1 modello), chiave|RegEx, inglese]
var cache: Dictionary = {}
var tok := RegEx.new()


static func lang_wanted() -> String:
	var cf := ConfigFile.new()
	cf.load("user://settings.cfg")
	var l := str(cf.get_value("ui", "lang", ""))
	if l == "":
		l = "it" if OS.get_locale_language() == "it" else "en"
	return l


static var cur := ""
static var inst: TrEN = null


static func apply(force := false) -> void:
	var l := lang_wanted()
	if l == cur and not force:
		return
	cur = l
	if inst != null:
		TranslationServer.remove_translation(inst)
		inst = null
	if l == "en":
		var t := TrEN.new()
		t.locale = "en"
		t.setup()
		inst = t
		TranslationServer.add_translation(t)
		TranslationServer.set_locale("en")
	else:
		TranslationServer.set_locale("it")


func setup() -> void:
	tok.compile("%\\d*[ds]")
	var f := FileAccess.open("res://data/en.json", FileAccess.READ)
	if f == null:
		return
	D = JSON.parse_string(f.get_as_text())
	for k in D.keys():
		var ks: String = k
		var v: String = D[k]
		if tok.search(ks) != null:
			var rx := _make_rx(ks)
			if rx != null:
				rules.append([ks.length(), 1, rx, v])
		elif ks.length() >= 5 and ks.contains(" "):
			rules.append([ks.length(), 0, ks, v])
		elif ks.length() >= 9:
			rules.append([ks.length(), 0, ks, v])
	rules.sort_custom(func(a, b): return a[0] > b[0])


func _esc(s: String) -> String:
	var o := ""
	for c in s:
		if "\\.+*?()[]{}|^$".contains(c):
			o += "\\"
		o += c
	return o


func _make_rx(key: String) -> RegEx:
	var ms := tok.search_all(key)
	var pat := ""
	var pos := 0
	var n := ms.size()
	for i in n:
		var m := ms[i]
		var lit := key.substr(pos, m.get_start() - pos)
		if i == 0 and lit != "" and _is_letter(lit[0]):
			pat += "(?<![%s])" % LETTER
		pat += _esc(lit)
		var tk := m.get_string()
		if tk.ends_with("d"):
			pat += "(\\d+)"
		else:
			var last := i == n - 1 and m.get_end() == key.length()
			pat += "([^\\n]*)" if last else "([^\\n]*?)"
		pos = m.get_end()
	var tail := key.substr(pos)
	pat += _esc(tail)
	if tail != "" and _is_letter(tail[tail.length() - 1]):
		pat += "(?![%s])" % LETTER
	var rx := RegEx.new()
	if rx.compile(pat) != OK:
		return null
	return rx


func _is_letter(c: String) -> bool:
	return c.to_lower() != c.to_upper()


func _get_message(src: StringName, _ctx: StringName) -> StringName:
	var s := String(src)
	if D.is_empty():
		return &""
	if cache.has(s):
		return StringName(cache[s])
	var r := _tr(s)
	if r == "" and OS.has_feature("web") and OS.is_debug_build():
		if s.to_lower() != s.to_upper(): print("UNTR: ", s.replace("\n", "\\n"))
	if cache.size() > 4000:
		cache.clear()
	cache[s] = r
	return StringName(r)


func _fill(en: String, groups: Array) -> String:
	var ms := tok.search_all(en)
	var out := ""
	var pos := 0
	for i in ms.size():
		var m := ms[i]
		out += en.substr(pos, m.get_start() - pos)
		if i < groups.size():
			out += groups[i]
		pos = m.get_end()
	return out + en.substr(pos)


func _tr(s: String) -> String:
	if D.has(s):
		return D[s]
	if s.to_lower() == s.to_upper():
		return ""
	var claims: Array = []   # [inizio, fine, testo]
	for r in rules:
		if int(r[1]) == 0:
			var key: String = r[2]
			var from := 0
			while true:
				var p := s.find(key, from)
				if p < 0:
					break
				from = p + key.length()
				var e := p + key.length()
				if p > 0 and _is_letter(key[0]) and _is_letter(s[p - 1]):
					continue
				if e < s.length() and _is_letter(key[key.length() - 1]) and _is_letter(s[e]):
					continue
				if _free(claims, p, e):
					claims.append([p, e, r[3]])
		else:
			var rx: RegEx = r[2]
			for m in rx.search_all(s):
				if not _free(claims, m.get_start(), m.get_end()):
					continue
				var g: Array = []
				for i in range(1, m.get_group_count() + 1):
					var gs := m.get_string(i)
					g.append(_part(gs))
				claims.append([m.get_start(), m.get_end(), _fill(str(r[3]), g)])
	if claims.is_empty():
		var parts := s.split("\n")
		if parts.size() > 1:
			var o: Array = []
			var any := false
			for p in parts:
				var t := _part(p)
				if t != p:
					any = true
				o.append(t)
			return "\n".join(o) if any else ""
		return ""
	claims.sort_custom(func(a, b): return a[0] < b[0])
	var out := ""
	var pos := 0
	for c in claims:
		out += _gap(s.substr(pos, int(c[0]) - pos)) + str(c[2])
		pos = int(c[1])
	return out + _gap(s.substr(pos))


func _gap(g: String) -> String:
	var t := g.strip_edges()
	if t != "" and D.has(t):
		return g.replace(t, D[t])
	return g


func _part(g: String) -> String:
	if D.has(g):
		return D[g]
	if g.to_lower() == g.to_upper():
		return g
	var t := _tr(g)
	return t if t != "" else g


func _free(claims: Array, a: int, b: int) -> bool:
	for c in claims:
		if a < int(c[1]) and b > int(c[0]):
			return false
	return true
