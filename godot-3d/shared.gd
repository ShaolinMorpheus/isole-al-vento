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
	c.save(SAVE)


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
