class_name Shared

const SAVE := "user://save.cfg"
const GIFT := [5, 5, 6, 8, 8, 10, 15]
const DREW := [15, 20, 25, 30, 35, 40, 60]


static func load_save() -> ConfigFile:
	var c := ConfigFile.new()
	c.load(SAVE)
	return c


static func stat_add(k: String, n: int) -> void:
	var c := load_save()
	c.set_value("stats", k, int(c.get_value("stats", k, 0)) + n)
	if k in ["plays", "kills", "wins", "perfect"]:
		dm_add(c, k, n)
	c.save(SAVE)


# ---------------------------------------------------------------- missioni del giorno (tre, nuove ogni giorno)
const MPOOL := [
	{"id": "p3", "k": "plays", "t": 3, "r": 4, "x": "Gioca 3 partite", "g": 0},
	{"id": "k12", "k": "kills", "t": 12, "r": 4, "x": "Sconfiggi 12 nemici", "g": 0},
	{"id": "w2", "k": "wins", "t": 2, "r": 5, "x": "Vinci 2 livelli della campagna", "g": 1},
	{"id": "pf", "k": "perfect", "t": 1, "r": 6, "x": "Vinci un livello senza perdere unità", "g": 1},
	{"id": "dc", "k": "daily", "t": 1, "r": 6, "x": "Completa la sfida del giorno", "g": 2},
	{"id": "up", "k": "upg", "t": 1, "r": 6, "x": "Potenzia un'unità nell'Arsenale", "g": 2},
	{"id": "w3", "k": "wins", "t": 3, "r": 6, "x": "Vinci 3 livelli della campagna", "g": 2},
]
const MBONUS := 5


static func dm_ensure(c: ConfigFile) -> Dictionary:
	var ds := today()
	if str(c.get_value("dm", "day", "")) != ds:
		var h := 0
		for i in ds.length():
			h = (h * 31 + ds.unicode_at(i) * (i + 7)) & 0xFFFFFFFF
		var ids := []
		for g in 3:
			var pool := MPOOL.filter(func(m): return int(m.g) == g)
			ids.append(str(pool[(h >> g) % pool.size()].id))
		c.set_value("dm", "day", ds)
		c.set_value("dm", "ids", ids)
		c.set_value("dm", "p", {})
		c.set_value("dm", "c", [0, 0, 0])
		c.set_value("dm", "b", 0)
	return {"ids": c.get_value("dm", "ids", []), "p": c.get_value("dm", "p", {}), "c": c.get_value("dm", "c", [0, 0, 0]), "b": int(c.get_value("dm", "b", 0))}


static func dm_add(c: ConfigFile, k: String, n: int) -> void:
	dm_ensure(c)
	var p: Dictionary = c.get_value("dm", "p", {})
	p[k] = int(p.get(k, 0)) + n
	c.set_value("dm", "p", p)


static func dm_def(id: String) -> Dictionary:
	for m in MPOOL:
		if str(m.id) == id:
			return m
	return {}


static func dm_ready(c: ConfigFile, i: int) -> bool:
	var d := dm_ensure(c)
	var m := dm_def(str(d.ids[i]))
	return int(d.c[i]) == 0 and int(d.p.get(str(m.k), 0)) >= int(m.t)


static func dm_ready_n(c: ConfigFile) -> int:
	var n := 0
	for i in 3:
		if dm_ready(c, i):
			n += 1
	return n


# ritira la missione i; restituisce le perle ottenute (0 = niente)
static func dm_claim(c: ConfigFile, i: int) -> int:
	if not dm_ready(c, i):
		return 0
	var d := dm_ensure(c)
	var m := dm_def(str(d.ids[i]))
	var cl: Array = d.c.duplicate()
	cl[i] = 1
	c.set_value("dm", "c", cl)
	var r := int(m.r)
	var all := true
	for x in cl:
		if int(x) == 0:
			all = false
	if all and int(d.b) == 0:
		c.set_value("dm", "b", 1)
		r += MBONUS
	c.set_value("wallet", "pearls", int(c.get_value("wallet", "pearls", 0)) + r)
	c.save(SAVE)
	return r


static func today() -> String:
	return Time.get_date_string_from_system()


static func day_num(ds: String) -> int:
	var p := ds.split("-")
	return int(Time.get_unix_time_from_datetime_dict({"year": int(p[0]), "month": int(p[1]), "day": int(p[2]), "hour": 12, "minute": 0, "second": 0}) / 86400)


static func streak_now(c: ConfigFile) -> int:
	var last: String = str(c.get_value("daily", "last", ""))
	if last == "":
		return 0
	var gap: int = day_num(today()) - day_num(last)
	return int(c.get_value("daily", "streak", 0)) if gap <= 1 else 0


# conta oggi nella serie (una volta al giorno); restituisce la serie
static func touch_streak(c: ConfigFile) -> int:
	if str(c.get_value("daily", "last", "")) == today():
		return int(c.get_value("daily", "streak", 1))
	var n := streak_now(c) + 1
	c.set_value("daily", "last", today())
	c.set_value("daily", "streak", n)
	return n


static func gen_board(seed_: int) -> Array:
	var W := 11
	var H := 15
	var MID := 7
	var CX := 5
	var rng := RandomNumberGenerator.new()
	var m: Array = []
	for k in 80:
		rng.seed = seed_ * 31 + k + 1
		m = []
		for y in H:
			m.append([])
			for x in W:
				m[y].append(".")
		for y in range(MID + 1):
			for x in W:
				if y == MID and x > CX:
					m[y][x] = m[y][W - 1 - x]
					continue
				var safe: bool = y <= 1 and x >= CX - 1 and x <= CX + 1
				var v := rng.randf()
				var t := "."
				if not safe:
					if v < 0.17:
						t = "F"
					elif v < 0.24:
						t = "M"
					elif v < 0.32:
						t = "L"
				m[y][x] = t
		for y in MID:
			for x in W:
				m[H - 1 - y][W - 1 - x] = m[y][x]
		m[MID][CX] = "V"
		m[4][2] = "S"
		m[10][8] = "S"
		m[H - 1][CX] = "1"
		m[0][CX] = "2"
		var seen := {Vector2i(CX, H - 1): true}
		var q := [Vector2i(CX, H - 1)]
		while not q.is_empty():
			var c: Vector2i = q.pop_front()
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = c + d
				if n.x < 0 or n.y < 0 or n.x >= W or n.y >= H or seen.has(n):
					continue
				var ch: String = m[n.y][n.x]
				if ch == "M" or ch == "L" or ch == "V":
					continue
				seen[n] = true
				q.append(n)
		if seen.has(Vector2i(CX, 0)) and seen.has(Vector2i(2, 4)) and seen.has(Vector2i(8, 10)):
			break
	var rows: Array = []
	for y in H:
		rows.append("".join(m[y]))
	return rows


static func near_cells(rows: Array, bx: int, by: int, k: int) -> Array:
	var out: Array = []
	var h: int = rows.size()
	var w: int = rows[0].length()
	for r in range(1, 6):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if abs(dx) + abs(dy) != r or out.size() >= k:
					continue
				var x: int = bx + dx
				var y: int = by + dy
				if x < 0 or y < 0 or x >= w or y >= h:
					continue
				var ch: String = rows[y][x]
				if (ch == "." or ch == "F") and not out.has([x, y]):
					out.append([x, y])
	return out


const DAYK := [
	{"n": "Domenica di vento", "d": "Il vento soffia quasi sempre: sfrutta i boschi che riparano.", "wx": ["vento", "vento", "vento", "sereno"], "goal": {"t": "stations", "hold": 3}},
	{"n": "Lunedì di pioggia", "d": "Passi ridotti e archi più deboli. Tieni le stazioni.", "wx": ["pioggia", "pioggia", "pioggia", "sereno"], "goal": {"t": "stations", "hold": 3}},
	{"n": "Martedì di nebbia", "d": "Vedi poco e non sai cosa arriva. Attenzione alle stazioni.", "wx": ["nebbia", "nebbia", "nebbia", "sereno"], "goal": {"t": "stations", "hold": 3}},
	{"n": "Mercoledì di gelo", "d": "I laghi si aprono e si richiudono. Non farti sorprendere sul ghiaccio.", "wx": ["gelo", "gelo", "sereno", "vento"], "goal": {"t": "stations", "hold": 3}},
	{"n": "Giovedì di fuoco", "d": "Il vulcano erutta ogni 2 round! Tieni le stazioni lontano dal cratere.", "wx": ["sereno", "vento", "pioggia"], "goal": {"t": "stations", "hold": 3}, "erupt": 2},
	{"n": "Venerdì di duello", "d": "Cinque contro cinque, nessun rinforzo. Elimina tutti i nemici.", "wx": ["sereno", "vento", "pioggia", "nebbia"], "goal": {"t": "elim"}, "duel": true},
	{"n": "Sabato d'assedio", "d": "Il nemico arriva a ondate. Resisti fino al round 9.", "wx": ["sereno", "vento", "pioggia"], "goal": {"t": "survive"}, "siege": true},
]


static func daily_def(ds: String) -> Dictionary:
	var p := ds.split("-")
	var wd: int = (day_num(ds) + 4) % 7
	var K: Dictionary = DAYK[wd]
	var seed_: int = (int(p[0]) * 10000 + int(p[1]) * 100 + int(p[2])) * 7919 % 900000000 + 1000
	var rows := gen_board(seed_)
	var b0 := [5, 14]
	var b1 := [5, 0]
	var def := {"id": "daily", "world": 0, "n": 0, "name": K.n, "desc": K.d, "tip": "", "map": rows, "seed": seed_, "coins": [3, 0], "rounds": 9 if K.has("siege") else 24, "maxu": 8,
		"erupt": int(K.get("erupt", 4)), "goal": K.goal.duplicate(), "rules": {}, "ai": {"mode": "stations"}, "lvl": "difficile" if K.has("siege") else "normale",
		"weather": {"pool": K.wx}, "allow": ["G", "A", "E", "L", "W", "K", "H", "B", "R"], "stars": [], "rb": 0}
	var mk := func(types: Array, b: Array) -> Array:
		var c := near_cells(rows, b[0], b[1], types.size())
		var out: Array = []
		for i in mini(types.size(), c.size()):
			out.append([types[i], c[i][0], c[i][1]])
		return out
	def["p"] = mk.call(["G", "A", "E"], b0)
	def["e"] = mk.call(["G", "A", "E"], b1)
	if K.has("siege"):
		def["e"] = []
		def["coins"] = [7, 0]
		def["rules"] = {"eNoRec": true, "eNoRf": true, "baseFall": true}
		def["ai"] = {"mode": "hunt"}
		def["waves"] = [{"r": 2, "u": [["G", {}], ["E", {}]], "at": [[5, 3]]}, {"r": 4, "u": [["G", {}], ["A", {}], ["L", {}]], "at": [[2, 3], [8, 3]]}, {"r": 6, "u": [["K", {}], ["G", {}], ["A", {}], ["W", {}]], "at": [[5, 3]]}, {"r": 8, "u": [["L", {}], ["G", {}], ["K", {}]], "at": [[5, 3]]}]
	elif K.has("duel"):
		def["e"] = mk.call(["G", "G", "A", "A", "E"], b1)
		def["p"] = mk.call(["G", "G", "A", "A", "E"], b0)
		def["rules"] = {"eNoRec": true, "eNoRf": true, "norec": true, "norf": true}
		def["coins"] = [0, 0]
		def["ai"] = {"mode": "hunt"}
	return def


# ---------------------------------------------------------------- sfide libere (settimana, torre)
const MODK := ["fog", "tough", "norec", "cur", "storm"]
const FMODN := {"fog": "Nebbia di guerra", "tough": "Nemici coriacei", "norec": "Niente reclute", "cur": "Correnti", "storm": "Meteo impazzito"}
const MISSN := {"elim": "Elimina i nemici", "tesoro": "Caccia al tesoro", "silenzio": "Silenzio", "ostaggio": "Ostaggio", "stations": "Tieni le stazioni", "surv": "Sopravvivenza"}
const TW_MISS := ["elim", "stations", "tesoro", "silenzio", "ostaggio", "elim", "stations", "tesoro", "silenzio", "surv"]
const AIDS := ["sereno", "cura", "rinforzo"]
const AIDN := {"sereno": "Cielo sereno", "cura": "Cura", "rinforzo": "Rinforzo"}
const AIDD := {"sereno": "Azzera il meteo di questo round: niente vento, pioggia, nebbia o gelo.", "cura": "Le tue unità ferite recuperano fino a 3 punti vita ciascuna.", "rinforzo": "Un Guerriero in più compare subito sulla tua base."}


static func boost_get(c: ConfigFile, k: String) -> int:
	return int(c.get_value("boost", k, 0))


static func boost_add(k: String, n: int) -> void:
	var c := load_save()
	c.set_value("boost", k, boost_get(c, k) + n)
	c.save(SAVE)


static func hash_str(s: String) -> int:
	var h := 5381
	for i in s.length():
		h = (h * 33 + s.unicode_at(i)) & 0x3fffffff
	return h


static func shuf(a: Array, rng: RandomNumberGenerator) -> Array:
	var b := a.duplicate()
	for i in range(b.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var t = b[i]
		b[i] = b[j]
		b[j] = t
	return b


static func week_id() -> String:
	var d := day_num(today())
	var mon := (d + 3) % 7
	var thu := d - mon + 3
	var y: int = Time.get_date_dict_from_unix_time(thu * 86400).year
	var jan1 := day_num("%d-01-01" % y)
	return "%d-W%02d" % [y, (thu - jan1) / 7 + 1]


static func week_trials(id: String) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash_str(id)
	var ms := shuf(["elim", "tesoro", "silenzio", "ostaggio", "stations"], rng)
	var out := [
		{"miss": ms[0], "mods": shuf(MODK, rng).slice(0, 1), "rew": 25},
		{"miss": ms[1], "mods": shuf(MODK, rng).slice(0, 2), "rew": 35},
		{"kind": "surv", "miss": "surv", "mods": shuf(MODK, rng).slice(0, 1), "rew": 50}]
	for i in 3:
		out[i]["i"] = i
		out[i]["seed"] = hash_str(id + "#" + str(i))
	return out


static func week_def(i: int) -> Dictionary:
	var T: Dictionary = week_trials(week_id())[i]
	return free_def(str(T.get("kind", "sorpresa")), T.mods, {"seed": int(T.seed), "miss": T.miss, "wk": i, "id": "week", "name": "Prova %d" % (i + 1)})


const CAPN := {"vento": "Vento sempre forte", "pioggia": "Pioggia senza fine", "nebbia": "Nebbia perenne", "gelo": "Gelo eterno", "veloci": "Tutti più veloci"}
const CAPD := {"vento": "Il vento soffia ogni round, in direzioni diverse. Usa i boschi e occhio ai bordi.", "pioggia": "Piove sempre: passi ridotti e archi più deboli per tutti.", "nebbia": "Una nebbia fitta copre il campo: vedi i nemici solo da vicino.", "gelo": "I laghi restano ghiacciati: puoi attraversare l'acqua.", "veloci": "Tutte le unità, tue e nemiche, hanno +1 passo."}


static func cap_kind(id: String) -> String:
	var ks := ["vento", "pioggia", "nebbia", "gelo", "veloci"]
	return ks[hash_str(id + "#cap") % ks.size()]


static func cap_def() -> Dictionary:
	var id := week_id()
	var k := cap_kind(id)
	var d := free_def("sorpresa", [], {"seed": hash_str(id + "#capseed"), "miss": "elim", "id": "cap", "name": "Campo capriccioso"})
	d["cap"] = k
	d["desc"] = CAPD[k]
	d["lvl"] = "normale"
	return d


static func tower_def(run: Dictionary) -> Dictionary:
	var f: int = int(run.floor)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(run.seed) * 31 + f
	var nm := 3 if f >= 10 else (2 if f >= 7 else (1 if f >= 4 else 0))
	var mods := shuf(MODK, rng).slice(0, nm)
	var m: String = TW_MISS[f - 1]
	return free_def("surv" if m == "surv" else "sorpresa", mods, {"seed": int(run.seed) + f * 97, "miss": m, "army": run.army, "bh": f >> 1, "fl": f, "id": "tower", "name": "Piano %d di 10" % f})


static func walkable(rows: Array, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and y < rows.size() and x < rows[0].length() and ".FS12T".contains(rows[y][x])


static func bfs_cells(rows: Array, st: Vector2i, bad: Callable = Callable()) -> Array:
	var seen := {st: true}
	var q := [st]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if seen.has(n) or not walkable(rows, n.x, n.y):
				continue
			if bad.is_valid() and bad.call(n.x, n.y):
				continue
			seen[n] = true
			q.append(n)
	return seen.keys()


static func free_def(kind: String, mods: Array, o: Dictionary) -> Dictionary:
	var seed_: int = int(o.get("seed", 1234))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_ * 7 + 11
	var rows := gen_board(seed_)
	var h: int = rows.size()
	var b0 := Vector2i(5, 14)
	var b1 := Vector2i(5, 0)
	var mk := func(types: Array, b: Vector2i, ex := {}) -> Array:
		var c := near_cells(rows, b.x, b.y, types.size())
		var out: Array = []
		for i in mini(types.size(), c.size()):
			out.append([types[i], c[i][0], c[i][1], ex.duplicate()])
		return out
	var def := {"id": str(o.get("id", "free")), "world": 0, "n": 0, "name": "", "desc": "", "tip": "", "map": rows, "seed": seed_, "coins": [3, 0], "rounds": 24, "maxu": 8, "erupt": 4,
		"goal": {"t": "elim"}, "rules": {}, "ai": {"mode": "hunt"}, "lvl": "normale", "weather": {"pool": ["sereno", "vento", "pioggia"]},
		"allow": ["G", "A", "E", "L", "W", "K", "H", "B", "R"], "stars": [], "rb": 0, "p": [], "e": []}
	if o.has("army"):
		var army: Array = o.army
		var c := near_cells(rows, b0.x, b0.y, army.size())
		var p: Array = []
		for i in mini(army.size(), c.size()):
			var a: Array = army[i]
			var ex := {}
			if a.size() > 1 and int(a[1]) >= 0:
				ex = {"hp": int(a[1]), "bh": int(a[2]), "ba": int(a[3])}
			p.append([a[0], c[i][0], c[i][1], ex])
		def["p"] = p
	else:
		def["p"] = mk.call(["G", "A", "E"], b0)
	var miss: String = "surv" if kind == "surv" else ("inf" if kind == "inf" else str(o.get("miss", "elim")))
	var wave_at := func() -> Array:
		var out: Array = []
		for q in [[b1.x, mini(h - 1, b1.y + 3)], [maxi(0, b1.x - 3), mini(h - 1, b1.y + 3)], [mini(10, b1.x + 3), mini(h - 1, b1.y + 3)]]:
			if walkable(rows, q[0], q[1]):
				out.append(q)
		return out
	if kind == "inf":
		miss = "inf"
		def["name"] = "Sopravvivenza infinita"
		def["desc"] = "Ondate sempre più forti, senza fine. Ogni 4 round trovi una reliquia da scegliere tra tre. Resisti più a lungo che puoi."
		def["rounds"] = 60
		def["coins"] = [7, 0]
		def["goal"] = {"t": "survive"}
		def["rules"] = {"eNoRec": true, "eNoRf": true, "baseFall": true}
		def["lvl"] = "difficile"
		var atw: Array = wave_at.call()
		var iw: Array = []
		for i in 29:
			var cnt: int = mini(8, 2 + i / 2)
			var pool: Array = ["G", "E"] if i < 2 else (["G", "A", "E"] if i < 4 else (["G", "A", "L", "K"] if i < 7 else ["G", "A", "L", "K", "W", "B"]))
			var us: Array = []
			for j in cnt:
				us.append([pool[(i * 3 + j) % pool.size()], {"bh": i / 3}])
			iw.append({"r": 2 + i * 2, "u": us, "at": atw.slice(0, mini(atw.size(), 1 + i / 4))})
		def["waves"] = iw
	elif miss == "surv":
		def["name"] = "Sopravvivenza"
		def["desc"] = "Ondate sempre più forti, fino al round 20. Resisti il più a lungo possibile."
		def["rounds"] = 20
		def["coins"] = [7, 0]
		def["goal"] = {"t": "survive"}
		def["rules"] = {"eNoRec": true, "eNoRf": true, "baseFall": true}
		def["lvl"] = "difficile"
		var C := [["G", "E"], ["G", "A"], ["G", "A", "L"], ["K", "G", "A"], ["L", "G", "K", "W"], ["K", "K", "A", "A"], ["G", "L", "K", "W"], ["K", "G", "A", "L", "W"], ["K", "K", "G", "A", "W"]]
		var at: Array = wave_at.call()
		var ws: Array = []
		for i in C.size():
			var us: Array = []
			for t in C[i]:
				us.append([t, {}])
			ws.append({"r": 2 + i * 2, "u": us, "at": at.slice(0, 1 if i < 3 else (2 if i < 6 else 3))})
		def["waves"] = ws
		def["ai"] = {"mode": "hunt"}
	elif miss == "stations":
		def["name"] = "Missione a sorpresa"
		def["desc"] = "Tieni le stazioni meteo per 3 round di fila."
		def["goal"] = {"t": "stations", "hold": 3}
		def["ai"] = {"mode": "stations"}
		def["e"] = mk.call(["G", "A", "E"], b1)
	elif miss == "tesoro":
		var reach: Array = bfs_cells(rows, b0).filter(func(c): return c.y >= h * 0.15 and c.y <= h * 0.75 and absi(c.x - b0.x) + absi(c.y - b0.y) >= 4 and absi(c.x - b1.x) + absi(c.y - b1.y) >= 4 and rows[c.y][c.x] == ".")
		reach = shuf(reach, rng)
		var pick: Array = []
		for c in reach:
			var okc := true
			for q in pick:
				if absi(q[0] - c.x) + absi(q[1] - c.y) < 4:
					okc = false
			if okc:
				pick.append([c.x, c.y])
			if pick.size() == 3:
				break
		if pick.size() < 3:
			miss = "elim"
		else:
			def["name"] = "Caccia al tesoro"
			def["desc"] = "Tre forzieri nascosti: avvicinati a 2 caselle per vederli e raccoglili tutti."
			def["goal"] = {"t": "reach", "all": true, "hidden": true, "cells": pick}
			def["mk"] = "tesoro"
			def["rounds"] = 22
			def["e"] = mk.call(["E", "E", "G"], b1)
	elif miss == "ostaggio":
		var oreach: Array = bfs_cells(rows, b0).filter(func(c): return c.y <= h * 0.45 and absi(c.x - b1.x) + absi(c.y - b1.y) >= 3 and rows[c.y][c.x] == ".")
		oreach = shuf(oreach, rng)
		var ring = null
		for d in [[0, -1], [-1, 0], [1, 0], [0, -2], [-1, -1], [1, -1]]:
			var rc := Vector2i(b0.x + d[0], b0.y + d[1])
			if rc.x >= 0 and rc.y >= 0 and rc.y < h and walkable(rows, rc.x, rc.y) and rows[rc.y][rc.x] == ".":
				var taken := false
				for q in def["p"]:
					if q[1] == rc.x and q[2] == rc.y:
						taken = true
				if not taken:
					ring = rc
					break
		if oreach.is_empty() or ring == null:
			miss = "elim"
		else:
			def["name"] = "Ostaggio"
			def["desc"] = "Libera il prigioniero avvicinandoti con una tua unità, poi riportalo alla casella dorata vicino alla tua base. Se cade, perdi."
			def["p"].append(["E", oreach[0].x, oreach[0].y, {"vip": true, "capt": true, "name": "Il prigioniero", "bh": 2}])
			def["goal"] = {"t": "reach", "vip": true, "cells": [[ring.x, ring.y]]}
			def["mk"] = "ostaggio"
			def["rounds"] = 26
			def["e"] = mk.call(["G", "A", "E"], b1)
	if miss == "silenzio":
		var e: Array = mk.call(["G", "A"], b1)
		def["e"] = e
		var near2 := func(x: int, y: int) -> bool:
			for q in e:
				if absi(q[1] - x) + absi(q[2] - y) <= 2:
					return true
			return false
		var reach: Array = bfs_cells(rows, b0, near2).filter(func(c): return c.y <= h * 0.45 and not near2.call(c.x, c.y) and rows[c.y][c.x] == ".")
		reach.sort_custom(func(a, b): return a.y < b.y)
		if reach.is_empty():
			miss = "elim"
		else:
			def["name"] = "Silenzio"
			def["desc"] = "Le guardie dormono. Raggiungi la meta senza avvicinarti a 2 caselle da una guardia."
			def["goal"] = {"t": "reach", "cells": [[reach[0].x, reach[0].y]]}
			def["rules"] = {"stealth": 2}
			def["ai"] = {"mode": "guard", "wake": 1}
			def["mk"] = "silenzio"
			def["rounds"] = 22
	if miss == "elim":
		def["name"] = "Missione a sorpresa"
		def["desc"] = "Elimina tutti i nemici."
		def["goal"] = {"t": "elim"}
		def["e"] = mk.call(["G", "G", "A", "E"], b1)
		def["rules"] = {"eNoRec": true, "eNoRf": true}
	# modificatori
	if mods.has("fog"):
		def["rules"]["fog"] = 3
	if mods.has("norec"):
		def["rules"]["norec"] = true
		def["rules"]["norf"] = true
		def["coins"] = [0, 0]
	if mods.has("tough"):
		for u in def.e:
			u[3]["bh"] = int(u[3].get("bh", 0)) + 2
		for w in def.get("waves", []):
			for u in w.u:
				u[1] = {"bh": 2}
	if mods.has("cur"):
		var mid: Array = bfs_cells(rows, b0).filter(func(c): return c.y >= h * 0.3 and c.y <= h * 0.7 and rows[c.y][c.x] == ".")
		var cells := {}
		for c in mid:
			cells[c] = true
		var sp: Array = []
		var used := {}
		var m := 0
		for c in shuf(mid, rng):
			var seg := [c, Vector2i(c.x + 1, c.y), Vector2i(c.x + 2, c.y)]
			var okk := true
			for q in seg:
				if not cells.has(q) or used.has(q):
					okk = false
			if okk:
				for q in seg:
					sp.append([q.x, q.y, "cur", "O" if m == 1 else "E"])
					used[q] = true
				m += 1
				if m >= 2:
					break
		if not sp.is_empty():
			def["sp"] = sp
	if mods.has("storm"):
		def["events"] = [{"r": 6, "wx": "pioggia", "msg": "Tempesta improvvisa!"}, {"r": 12, "wx": "nebbia", "msg": "La nebbia cala di colpo!"}]
	if not mods.is_empty():
		var nn: Array = []
		for k in mods:
			nn.append(FMODN[k])
		def["desc"] = str(def.desc) + " Modificatori: " + ", ".join(nn) + "."
	if o.has("bh"):
		for u in def.e:
			u[3]["bh"] = int(u[3].get("bh", 0)) + int(o.bh)
		for w in def.get("waves", []):
			for u in w.u:
				u[1] = {"bh": int(u[1].get("bh", 0)) + int(o.bh)}
	if o.has("name"):
		def["name"] = o.name
	def["fk"] = kind
	def["wk"] = int(o.get("wk", -1))
	def["fl"] = int(o.get("fl", 0))
	return def


static func week_state(c: ConfigFile) -> Dictionary:
	var id := week_id()
	if str(c.get_value("week", "id", "")) != id:
		return {"id": id, "done": [false, false, false], "bonus": false}
	return {"id": id, "done": c.get_value("week", "done", [false, false, false]), "bonus": bool(c.get_value("week", "bonus", false))}


static func tower_start(fresh: bool) -> void:
	var c := load_save()
	var run: Dictionary = c.get_value("tower", "run", {})
	if fresh or run.is_empty():
		run = {"floor": 1, "seed": randi() % 1000000 + 10, "army": [["G", -1, 0, 0], ["G", -1, 0, 0], ["A", -1, 0, 0], ["E", -1, 0, 0], ["L", -1, 0, 0]]}
		c.set_value("tower", "run", run)
		c.save(SAVE)
	Engine.set_meta("level", "tower")
	Engine.set_meta("level_def", tower_def(run))


# ---------------------------------------------------------------- forzieri
const SKINS := [["oro", "Oro", 0], ["onda", "Onda", 40], ["bosco", "Bosco", 40], ["fuoco", "Fuoco", 60], ["gelo", "Gelo", 60], ["tempesta", "Tempesta", 90], ["rosa", "Rosa dei Venti", 120], ["corona", "Corona del Signore dei Venti", 200]]


static func skin_own(c: ConfigFile, id: String) -> bool:
	return id == "oro" or bool(c.get_value("skin", "own_" + id, false))


static func skin_cur(c: ConfigFile) -> String:
	var k := str(c.get_value("skin", "cur", "oro"))
	return k if skin_own(c, k) else "oro"


const CHT := {
	"legno": {"n": "Forziere di legno", "min": 5, "w": Color(0.61, 0.42, 0.21), "b": Color(0.85, 0.71, 0.42), "p": [15, 30], "aid": 0, "pa": 0.25},
	"argento": {"n": "Forziere d'argento", "min": 30, "w": Color(0.49, 0.53, 0.58), "b": Color(0.87, 0.9, 0.93), "p": [35, 60], "aid": 0, "pa": 0.5},
	"oro": {"n": "Forziere d'oro", "min": 120, "w": Color(0.71, 0.48, 0.11), "b": Color(1.0, 0.83, 0.35), "p": [80, 140], "aid": 1, "pa": 0.0},
	"magico": {"n": "Forziere magico", "min": 240, "w": Color(0.36, 0.21, 0.69), "b": Color(0.79, 0.65, 1.0), "p": [200, 320], "aid": 2, "pa": 0.0},
}
const CHN := 4


static func chest_get(c: ConfigFile, i: int) -> Dictionary:
	var d = c.get_value("chest", str(i), {})
	return d if d is Dictionary else {}


# restituisce true se c'era posto
static func chest_give(t: String) -> bool:
	var c := load_save()
	for i in CHN:
		if chest_get(c, i).is_empty():
			c.set_value("chest", str(i), {"t": t, "rt": int(Time.get_unix_time_from_system()) + int(CHT[t].min) * 60})
			c.save(SAVE)
			return true
	return false


static func chest_ready_n(c: ConfigFile) -> int:
	var n := 0
	for i in CHN:
		var d := chest_get(c, i)
		if not d.is_empty() and int(d.rt) <= int(Time.get_unix_time_from_system()):
			n += 1
	return n


# apre il forziere i, restituisce i premi [[icona, numero, nome], ...]
static func chest_open(i: int) -> Array:
	var c := load_save()
	var d := chest_get(c, i)
	if d.is_empty():
		return []
	var T: Dictionary = CHT[d.t]
	var perle: int = randi_range(int(T.p[0]), int(T.p[1]))
	var na: int = int(T.aid) + (1 if randf() < float(T.pa) else 0)
	var parts: Array = []
	var got_skin := ""
	var skin_id := ""
	var psk := 0.2 if d.t == "oro" else (0.5 if d.t == "magico" else 0.0)
	if psk > 0.0 and randf() < psk:
		var un: Array = SKINS.filter(func(q): return q[2] > 0 and not skin_own(c, q[0]) and (d.t == "magico" or q[2] <= 120))
		if not un.is_empty():
			var pk: Array = un[randi() % un.size()]
			got_skin = pk[1]
			skin_id = pk[0]
			c.set_value("skin", "own_" + pk[0], true)
	if d.t == "magico" and got_skin == "":
		perle += 100
	for k in na:
		var ak: String = AIDS[randi() % 3]
		c.set_value("boost", ak, boost_get(c, ak) + 1)
		parts.append(["aiuto_" + ak, 1, AIDN[ak]])
	c.set_value("wallet", "pearls", int(c.get_value("wallet", "pearls", 0)) + perle)
	c.set_value("chest", str(i), {})
	c.set_value("stats", "chests", int(c.get_value("stats", "chests", 0)) + 1)
	c.save(SAVE)
	if got_skin != "":
		parts.append(["res://art/stend_icona_%s.webp" % skin_id, 1, "Stendardo " + got_skin])
	return [["perla", perle, "Perle"]] + parts


# ---------------------------------------------------------------- gradi di esperienza
const RKT := [15, 50, 120, 250, 500]
const RKN := ["", "I", "II", "III", "IV", "V"]


static func rank_of_xp(x: int) -> int:
	var r := 0
	for q in RKT:
		if x >= q:
			r += 1
	return r


static func rank_bonus(r: int) -> Vector2i:
	var hp := 0
	var atk := 0
	if r >= 2:
		hp += 1
	if r >= 4:
		atk += 1
	if r >= 5:
		hp += 1
	return Vector2i(hp, atk)


# ---------------------------------------------------------------- livelli segreti
const SEC := [
	{"id": "sec1", "n": "Isola del Tesoro", "miss": "tesoro", "seed": 4711, "hint": "Raccogli 30 stelle", "perle": 80, "chest": "argento"},
	{"id": "sec2", "n": "Sentiero Silenzioso", "miss": "silenzio", "seed": 2203, "hint": "Vinci 5 livelli senza perdere unità", "perle": 80, "chest": "argento"},
	{"id": "sec3", "n": "Ostaggio del Cratere", "miss": "ostaggio", "seed": 3090, "hint": "Completa il mondo 3", "perle": 100, "chest": "oro"},
	{"id": "sec4", "n": "Assedio Segreto", "kind": "surv", "seed": 9001, "hint": "Sconfiggi 4 boss", "perle": 120, "chest": "magico"},
	{"id": "sec5", "n": "Arena dei Venti", "miss": "elim", "mods": ["tough"], "seed": 777, "hint": "Completa il mondo 10", "perle": 200, "chest": "magico"},
]


static func sec_ok(c: ConfigFile, i: int) -> bool:
	match i:
		0:
			var n := 0
			for k in c.get_section_keys("stars") if c.has_section("stars") else []:
				n += int(c.get_value("stars", k, 0))
			return n >= 30
		1:
			return int(c.get_value("stats", "perfect", 0)) >= 5
		2:
			return bool(c.get_value("wd", "3", false))
		3:
			return int(c.get_value("stats", "boss", 0)) >= 4
	return bool(c.get_value("wd", "10", false))


static func sec_def(i: int) -> Dictionary:
	var q: Dictionary = SEC[i]
	var d := free_def(str(q.get("kind", "sorpresa")), q.get("mods", []), {"seed": q.seed, "id": "sec", "name": q.n, "miss": q.get("miss", "")})
	d["sec"] = i
	return d


# ---------------------------------------------------------------- laboratorio
static func lab_all() -> Dictionary:
	var f := FileAccess.open("res://data/labs.json", FileAccess.READ)
	return JSON.parse_string(f.get_as_text()) if f != null else {}


static func lab_def(id: String) -> Dictionary:
	var f := FileAccess.open("res://data/levels.json", FileAccess.READ)
	var all: Dictionary = JSON.parse_string(f.get_as_text())
	var d: Dictionary = (all["1-1"] as Dictionary).duplicate(true)
	d.merge((lab_all()[id] as Dictionary).duplicate(true), true)
	d["world"] = 0
	d["n"] = 0
	d["pads"] = []
	d["erupt"] = 0
	d["stars"] = {}
	d["lab"] = id
	return d


const GAME_URL := "https://shaolinmorpheus.github.io/isole-al-vento/godot3d/"


# Condivide un testo col menu di condivisione del telefono (0 = niente da fare, 1 = condiviso, 2 = copiato negli appunti)
static func share_text(txt: String) -> int:
	if not OS.has_feature("web"):
		DisplayServer.clipboard_set(txt)
		return 2
	var js := "(function(t){if(navigator.share){navigator.share({text:t}).catch(function(){});return 1}if(navigator.clipboard&&navigator.clipboard.writeText){navigator.clipboard.writeText(t);return 2}return 0})(" + JSON.stringify(txt) + ")"
	var r = JavaScriptBridge.eval(js)
	return int(r) if r != null else 0


# ---------------------------------------------------------------- promemoria (notifiche locali, solo nell'app Android)
const NMSG := ["Il regalo di oggi ti aspetta: passa a ritirarlo e tieni viva la serie.", "La sfida del giorno è pronta: un campo nuovo, uguale per tutti.", "Le missioni di oggi ti aspettano: poche mosse e qualche perla in più.", "Il vento è cambiato: torna a guidare i Custodi della Rosa."]


static func notif_available() -> bool:
	if not OS.has_feature("web"):
		return false
	var r = JavaScriptBridge.eval("(function(){var C=window.Capacitor,P=C&&C.Plugins&&C.Plugins.LocalNotifications;return P?1:0})()")
	return r != null and int(r) == 1


# chiede il permesso (se serve) e poi programma; cb JS asincrono, non aspettiamo il risultato
static func notif_enable() -> void:
	if not notif_available():
		return
	JavaScriptBridge.eval("(async function(){var P=window.Capacitor.Plugins.LocalNotifications;try{var r=await P.checkPermissions();if(r.display!=='granted')r=await P.requestPermissions();window.__notifOk=(r.display==='granted')?1:0}catch(e){window.__notifOk=0}})()")


static func notif_schedule(c: ConfigFile) -> void:
	if not notif_available() or not bool(c.get_value("notif", "on", false)):
		return
	var claimed: bool = str(c.get_value("daily", "gift", "")) == today() or str(c.get_value("daily", "done", "")) == today()
	var st := streak_now(c)
	var list := []
	var dd := Time.get_date_dict_from_system()
	for d in 7:
		if d == 0 and claimed:
			continue
		list.append({"id": 2000 + d, "day": d, "h": 19, "m": 0, "body": NMSG[(int(dd.day) + d) % NMSG.size()], "title": "Isole al Vento"})
		if st >= 2 and (d == 0 or (d == 1 and claimed)):
			list.append({"id": 2100 + d, "day": d, "h": 21, "m": 30, "body": "Hai una serie di %d giorni: ritira il regalo di oggi per non perderla!" % st, "title": "La tua serie è a rischio"})
	var now := int(Time.get_unix_time_from_system())
	for i in CHN:
		var ch := chest_get(c, i)
		if not ch.is_empty() and int(ch.rt) > now:
			list.append({"id": 3000 + i, "at": int(ch.rt) * 1000, "body": "Il tuo %s è pronto da aprire!" % str(CHT[ch.t].n).to_lower(), "title": "Isole al Vento"})
	if list.is_empty():
		return
	var js := "(async function(list){var P=window.Capacitor.Plugins.LocalNotifications;try{var g=await P.checkPermissions();if(g.display!=='granted')g=await P.requestPermissions();if(g.display!=='granted')return;var q=await P.getPending();if(q&&q.notifications&&q.notifications.length)await P.cancel({notifications:q.notifications.map(function(n){return {id:n.id}})});var now=new Date(),out=[];list.forEach(function(x){var at;if(x.at){at=new Date(x.at)}else{at=new Date(now.getFullYear(),now.getMonth(),now.getDate()+x.day,x.h,x.m,0)}if(at>now)out.push({id:x.id,title:x.title,body:x.body,schedule:{at:at,allowWhileIdle:true}})});if(out.length)await P.schedule({notifications:out})}catch(e){}})(" + JSON.stringify(list) + ")"
	JavaScriptBridge.eval(js)


static func notif_clear() -> void:
	if not notif_available():
		return
	JavaScriptBridge.eval("(async function(){var P=window.Capacitor.Plugins.LocalNotifications;try{var q=await P.getPending();if(q&&q.notifications&&q.notifications.length)await P.cancel({notifications:q.notifications.map(function(n){return {id:n.id}})})}catch(e){}})()")


# campo di prova guidato (tutorial)
static func tut_def() -> Dictionary:
	var f := FileAccess.open("res://data/levels.json", FileAccess.READ)
	var all: Dictionary = JSON.parse_string(f.get_as_text())
	var d: Dictionary = (all["1-1"] as Dictionary).duplicate(true)
	d.merge({"id": "lab", "name": "Campo di prova", "desc": "Un campo tranquillo per imparare le basi, senza perdere niente.", "tip": "", "tut": true,
		"map": ["LL...2...LL", "L..F...F..L", "L.........L", "LL.S...S.LL", "L.........L", "L.........L", "L...F.F...L", "L.........L", "L.........L", "L..F...F..L", "L.........L", "L.........L", "LL.......LL", "L.........L", "LLL..1..LLL"],
		"seed": 7, "p": [["G", 4, 13], ["A", 6, 13], ["E", 5, 12]], "e": [["G", 5, 9, {"mode": "guard", "wake": 1, "anchor": [5, 9]}]],
		"rules": {"eNoRec": true, "eNoRf": true, "norf": true}, "goal": {"t": "elim"}, "ai": {"mode": "guard", "wake": 1}, "coins": [4, 0], "rounds": 30, "maxu": 8,
		"allow": ["G", "A", "E"], "weather": {"pool": ["sereno"]}, "stars": [], "rb": 0}, true)
	d["world"] = 0
	d["n"] = 0
	d["pads"] = []
	d["erupt"] = 0
	d["lab"] = "tut"
	d.erase("waves")
	return d


# ---------------------------------------------------------------- imprese: definizioni e conteggio (menu e partita)
const ACH := [
	["first", "Prima vittoria", "Vinci un livello della campagna", "wins", 1, 10],
	["lv5", "Cadetto", "Completa 5 livelli", "done", 5, 20],
	["lv12", "Veterano", "Completa 12 livelli", "done", 12, 40],
	["lv24", "Maresciallo", "Completa 24 livelli", "done", 24, 60],
	["lv40", "Condottiero", "Completa 40 livelli", "done", 40, 70],
	["lv60", "Stratega", "Completa 60 livelli", "done", 60, 100],
	["lvAll", "Leggenda", "Completa tutti i livelli", "done", 94, 250],
	["st10", "Cacciatore di stelle", "Raccogli 10 stelle", "stars", 10, 20],
	["st30", "Costellazione", "Raccogli 30 stelle", "stars", 30, 50],
	["st60", "Cielo stellato", "Raccogli 60 stelle", "stars", 60, 100],
	["st120", "Via Lattea", "Raccogli 120 stelle", "stars", 120, 150],
	["st180", "Notte di stelle", "Raccogli 180 stelle", "stars", 180, 200],
	["stAll", "Tre stelle ovunque", "Raccogli tutte le stelle", "stars", 282, 400],
	["k25", "Spada e scudo", "Sconfiggi 25 nemici", "kills", 25, 15],
	["k100", "Mietitore", "Sconfiggi 100 nemici", "kills", 100, 30],
	["k300", "Flagello dei mari", "Sconfiggi 300 nemici", "kills", 300, 80],
	["k600", "Tempesta di spade", "Sconfiggi 600 nemici", "kills", 600, 120],
	["k1000", "Leggenda del vento", "Sconfiggi 1000 nemici", "kills", 1000, 200],
	["perf1", "Senza un graffio", "Vinci un livello senza perdere unità", "perfect", 1, 15],
	["perf8", "Imbattibile", "Vinci 8 livelli senza perdere unità", "perfect", 8, 60],
	["perf25", "Intoccabile", "Vinci 25 livelli senza perdere unità", "perfect", 25, 150],
	["boss1", "Cacciatore di boss", "Sconfiggi un boss", "boss", 1, 30],
	["boss5", "Domatore di boss", "Sconfiggi 5 boss", "boss", 5, 60],
	["boss10", "Sovrano dei boss", "Sconfiggi tutti i boss", "boss", 10, 200],
	["rain", "Sotto la pioggia", "Vinci un livello mentre piove", "wx_pioggia", 1, 15],
	["fog", "Nella nebbia", "Vinci un livello con la nebbia", "wx_nebbia", 1, 15],
	["ice", "Sul ghiaccio", "Vinci un livello durante il gelo", "wx_gelo", 1, 15],
	["wind", "Contro vento", "Vinci un livello con il vento", "wx_vento", 1, 15],
	["er10", "Amico del vulcano", "Assisti a 10 eruzioni", "erupt", 10, 25],
	["er30", "Signore del fuoco", "Assisti a 30 eruzioni", "erupt", 30, 50],
	["fast", "Lampo", "Vinci un livello in 6 round o meno", "fast", 1, 20],
	["alta1", "Sfida accettata", "Vinci un livello in difficoltà Alta", "hard", 1, 20],
	["alta20", "Sfidante", "Vinci 20 livelli in difficoltà Alta", "hard", 20, 80],
	["alta83", "Maestro del vento", "Vinci tutti i livelli in difficoltà Alta", "hard", 94, 400],
	["up3", "Fabbro", "Compra 3 potenziamenti", "upg", 3, 15],
	["up10", "Armaiolo", "Compra 10 potenziamenti", "upg", 10, 40],
	["up30", "Maestro d'armi", "Compra 30 potenziamenti", "upg", 30, 80],
	["up54", "Arsenale completo", "Compra tutti i potenziamenti", "upg", 54, 200],
	["aid5", "Un aiutino", "Usa 5 aiuti", "aids", 5, 10],
	["wk1", "Settimana perfetta", "Completa le 3 prove di una settimana", "weeks", 1, 50],
	["wk5", "Costanza settimanale", "Completa 5 settimane di prove", "weeks", 5, 150],
	["tw5", "Scalatore", "Raggiungi il piano 5 della Torre", "tbest", 5, 40],
	["inf30", "Inarrestabile", "Arriva al round 30 nella Sopravvivenza infinita", "infr", 30, 100],
	["tw10", "Signore della Torre", "Conquista la Torre delle Prove", "tbest", 10, 150],
	["d3", "Costanza", "Completa 3 sfide del giorno", "daily", 3, 20],
	["d10", "Abitudinario", "Completa 10 sfide del giorno", "daily", 10, 60],
	["w1", "Alba conquistata", "Completa il Mondo 1", "w1", 1, 50],
	["w2", "Oltre la nebbia", "Completa il Mondo 2", "w2", 1, 50],
	["w3", "Fuoco domato", "Completa il Mondo 3", "w3", 1, 80],
	["w4", "Dopo la tempesta", "Completa il Mondo 4", "w4", 1, 90],
	["w5", "Voce del bosco", "Completa il Mondo 5", "w5", 1, 100],
	["w6", "Cuore di ghiaccio", "Completa il Mondo 6", "w6", 1, 110],
	["w7", "Domatore di fulmini", "Completa il Mondo 7", "w7", 1, 120],
	["w8", "Signore dell'arcipelago", "Completa il Mondo 8", "w8", 1, 130],
	["w9", "Cratere domato", "Completa il Mondo 9", "w9", 1, 150],
	["w10", "Occhio del ciclone", "Completa il Mondo 10", "w10", 1, 250],
]

static var _lev: Array = []


# bastano le stelle per il mondo w? (o tutto sbloccato con la password)
static func stars_enough(w: int) -> bool:
	var cf := ConfigFile.new()
	cf.load("user://settings.cfg")
	if bool(cf.get_value("dev", "unlock_pw", false)):
		return true
	var c := load_save()
	var tot := 0
	if c.has_section("stars"):
		for k in c.get_section_keys("stars"):
			tot += int(c.get_value("stars", k, 0))
	var f := FileAccess.open("res://data/campagna.json", FileAccess.READ)
	for wd in JSON.parse_string(f.get_as_text()).worlds:
		if int(wd.id) == w:
			return tot >= int(wd.need)
	return true


static func levels() -> Array:
	if _lev.is_empty():
		_lev = JSON.parse_string(FileAccess.open("res://data/campagna.json", FileAccess.READ).get_as_text()).levels
	return _lev


static func ach_val(c: ConfigFile, kind: String) -> int:
	match kind:
		"done":
			return levels().filter(func(l): return int(c.get_value("stars", str(l.id), 0)) >= 1).size()
		"stars":
			var s := 0
			for l in levels():
				s += int(c.get_value("stars", str(l.id), 0))
			return s
		"hard":
			return c.get_section_keys("hard").size() if c.has_section("hard") else 0
		"always":
			return 1
		"tbest":
			return int(c.get_value("tower", "best", 0))
		"infr":
			return int(c.get_value("inf", "bestR", 0))
		"wxall":
			for w in ["pioggia", "nebbia", "gelo", "vento"]:
				if int(c.get_value("stats", "wx_" + w, 0)) < 1:
					return 0
			return 1
		"worlds":
			var wn := 0
			for w in range(1, 11):
				wn += ach_val(c, "w%d" % w)
			return wn
		"upg":
			var u := 0
			if c.has_section("up"):
				for t in c.get_section_keys("up"):
					u += int(c.get_value("up", t, 0))
			return u
	if kind.begins_with("w") and kind.length() <= 3 and kind.substr(1).is_valid_int():
		var ls := levels().filter(func(l): return int(l.world) == int(kind.substr(1)))
		return 1 if not ls.is_empty() and ls.all(func(l): return int(c.get_value("stars", str(l.id), 0)) >= 1) else 0
	return int(c.get_value("stats", kind, 0))


static func medal(rew: int) -> String:
	return "bronzo" if rew < 40 else ("argento" if rew < 120 else "oro")


# ---------------------------------------------------------------- novita' da annunciare una volta sola
static var visti := {}
static var visti_ok := false


# [[icona, titolo, testo], ...] di cio' che e' diventato pronto dall'ultima volta; la prima chiamata prende solo nota
static func novita(c: ConfigFile) -> Array:
	var out: Array = []
	var add := func(k: String, v: Array):
		if not visti.has(k):
			visti[k] = true
			if visti_ok:
				out.append(v)
	for a in ACH:
		if not bool(c.get_value("ach", a[0], false)) and ach_val(c, a[3]) >= int(a[4]):
			add.call("a_" + str(a[0]), ["res://art/ach/medal_%s.png" % medal(int(a[5])), "Impresa sbloccata!", str(a[1]), glyph(str(a[0]), str(a[3]))])
	for i in 3:
		if dm_ready(c, i):
			add.call("d_%s_%d" % [today(), i], ["res://art/premi/regalo.webp", "Missione del giorno fatta!", str(dm_def(str(dm_ensure(c).ids[i])).x)])
	var ora := int(Time.get_unix_time_from_system())
	for i in CHN:
		var d := chest_get(c, i)
		if not d.is_empty() and int(d.rt) <= ora:
			add.call("c_%d_%d" % [i, int(d.rt)], ["res://art/premi/forziere_%s.webp" % d.t, "Forziere pronto!", "Aprilo in Sfida, voce Premi"])
	for w in range(1, 11):
		var g := 0
		var mx := 0
		for l in levels():
			if int(l.world) == w:
				g += int(c.get_value("stars", str(l.id), 0))
				mx += 3
		for i in 3:
			var need: int = mx if i == 2 else int(round(mx * (i + 1) / 3.0))
			if mx > 0 and g >= need and not bool(c.get_value("wst", "%d_%d" % [w, i], false)):
				add.call("s_%d_%d" % [w, i], ["res://art/premi/forziere_%s.webp" % ["legno", "argento", "oro"][i], "Forziere di stelle pronto!", "Mondo %d, nella mappa" % w])
	visti_ok = true
	return out


# ---------------------------------------------------------------- suoni sciolti e vibrazione (spenti insieme ai suoni)
static func muto() -> bool:
	var c := ConfigFile.new()
	c.load("user://settings.cfg")
	return bool(c.get_value("audio", "muted", false))


static func suono(parent: Node, n: String, db := -5.0, da := 0.0, tono := 1.0) -> AudioStreamPlayer:
	if muto():
		return null
	var p := AudioStreamPlayer.new()
	p.stream = load("res://audio/%s.wav" % n)
	p.volume_db = db
	p.pitch_scale = tono
	parent.add_child(p)
	p.play(da)
	p.finished.connect(p.queue_free)
	return p


static func vibra(ms: int) -> void:
	if not muto():
		Input.vibrate_handheld(ms)


# le uccisioni di questa partita completano una missione del giorno?
static func dm_def_kills(c: ConfigFile, n: int) -> bool:
	var d := dm_ensure(c)
	for i in 3:
		var q := dm_def(str(d.ids[i]))
		var g := int(d.p.get("kills", 0))
		if str(q.k) == "kills" and int(d.c[i]) == 0 and g < int(q.t) and g + n >= int(q.t):
			return true
	return false


static func glyph(id: String, kind: String) -> String:
	if kind.begins_with("wx_"):
		return {"wx_pioggia": "rain", "wx_nebbia": "fog", "wx_gelo": "snow", "wx_vento": "wind"}.get(kind, "wind")
	if id.begins_with("w") and id.substr(1).is_valid_int() and kind == id:
		return "island"
	match kind:
		"wins", "done":
			return "flag"
		"stars":
			return "star"
		"kills":
			return "swords"
		"perfect":
			return "shield"
		"boss":
			return "crown"
		"erupt":
			return "volcano"
		"fast":
			return "stopwatch"
		"hard":
			return "flame"
		"upg":
			return "anvil"
		"aids":
			return "heart"
		"weeks":
			return "calendar"
		"tbest":
			return "tower"
		"infr":
			return "infinity"
		"daily":
			return "sun"
	return "star"
