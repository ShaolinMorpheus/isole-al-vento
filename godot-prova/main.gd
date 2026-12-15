extends Node2D
## Prova in Godot del livello 1-1 «Primi passi» di Isole al Vento.
## Stessa mappa, stesse unità, stesse regole di base; grafica di Muse copiata dal gioco web.

const T := 58.0                     # lato di una casella
const OX := 2.0
const OY := 104.0
const ROUNDS := 14
const HOLD_NEEDED := 2

const MAP := ["M..2..F", ".....FF", "......F", ".S.....", "..LL...", "..L..S.", "F......", "FF.....", "F..1..M"]
const UT := {
	"G": {"n": "Guerriero", "hp": 10, "atk": 4, "mv": 2, "rg": 1, "img": "guerriero"},
	"A": {"n": "Arciere", "hp": 6, "atk": 4, "mv": 2, "rg": 2, "img": "arciere"},
	"E": {"n": "Esploratore", "hp": 6, "atk": 3, "mv": 4, "rg": 1, "img": "esploratore"},
}
const START_P := [["G", 3, 7], ["A", 4, 8], ["E", 2, 8]]
const START_E := [["G", 3, 1], ["E", 4, 0]]
const ART := ["arciere_blu_normale.webp", "arciere_blu_stanca.webp", "arciere_oro_normale.webp", "arciere_oro_stanca.webp", "boschetto_a.webp", "boschetto_b.webp", "esploratore_blu_normale.webp", "esploratore_blu_stanca.webp", "esploratore_oro_normale.webp", "esploratore_oro_stanca.webp", "guerriero_blu_normale.webp", "guerriero_blu_stanca.webp", "guerriero_oro_normale.webp", "guerriero_oro_stanca.webp", "icona_meteo_sereno.webp", "icona_moneta.webp", "montagna_a.webp", "montagna_b.webp", "pino_a.webp", "pino_b.webp", "stazione_0.webp", "stazione_40.webp", "stazione_80.webp", "terreno_base_blu.png", "terreno_base_oro.png", "terreno_bosco_a.png", "terreno_bosco_b.png", "terreno_lago_a.png", "terreno_lago_b.png", "terreno_monte_a.png", "terreno_monte_b.png", "terreno_prato_a.png", "terreno_prato_b.png", "terreno_stazione_a.png", "terreno_stazione_b.png", "ui_bottone_oro_disattivo.webp", "ui_bottone_oro_normale.webp", "ui_bottone_oro_premuto.webp", "ui_hp_barra.webp", "ui_hud_obiettivo.webp", "ui_pannello_info.webp", "ui_pannello_meteo.webp"]
const HELP := "Tocca una tua unità, poi una casella chiara per muoverla. Porta due unità sulle stazioni."

var W := 7
var H := 9
var tex := {}
var font: FontFile
var units: Array = []
var stations: Array = []
var round_n := 1
var hold_p := 0
var hold_e := 0
var lost := 0
var selected = null
var reach := {}
var busy := false
var over := false

var board: Node2D
var hl_layer: Node2D
var fx_layer: Node2D
var ui: CanvasLayer
var lbl_round: Label
var lbl_goal: Label
var lbl_info: Label
var btn_end: Control
var overlay: Control


func _ready() -> void:
	font = load("res://font/fredoka.ttf")
	for f in ART:
		tex[f.get_basename()] = load("res://art/" + f)
	build_board()
	build_ui()
	new_game()


func tx(n: String) -> Texture2D:
	return tex[n]


func cell_pos(x: float, y: float) -> Vector2:
	return Vector2(OX + x * T, OY + y * T)


# ---------------------------------------------------------------- tabellone
func build_board() -> void:
	board = Node2D.new()
	add_child(board)
	hl_layer = Node2D.new()
	hl_layer.z_index = 5
	add_child(hl_layer)
	fx_layer = Node2D.new()
	fx_layer.z_index = 200
	add_child(fx_layer)
	for y in H:
		for x in W:
			var ch: String = MAP[y][x]
			var v := "a" if ((x * 7 + y * 13) % 2 == 0) else "b"
			var base := "prato"
			match ch:
				"F": base = "bosco"
				"L": base = "lago"
				"M": base = "monte"
				"S": base = "stazione"
			if ch == "1":
				add_tile("terreno_base_oro", x, y)
			elif ch == "2":
				add_tile("terreno_base_blu", x, y)
			else:
				add_tile("terreno_%s_%s" % [base, v], x, y)
			if ch == "S":
				stations.append(Vector2i(x, y))
				add_obj("stazione_0", x, y, 1.1, 0.98)
			elif ch == "F":
				add_obj("boschetto_" + v, x, y, 1.5, 1.0)
			elif ch == "M":
				add_obj("montagna_" + v, x, y, 1.5, 1.0)


func add_tile(n: String, x: int, y: int) -> void:
	var s := Sprite2D.new()
	s.texture = tx(n)
	s.centered = false
	s.position = cell_pos(x, y)
	s.position += Vector2(1, 0)
	s.scale = Vector2((T - 2.0) / 194.0, (T - 2.0) / 194.0)
	board.add_child(s)


func add_obj(n: String, x: int, y: int, wmul: float, bottom: float) -> void:
	var s := Sprite2D.new()
	s.texture = tx(n)
	var w := T * wmul
	var k := w / s.texture.get_width()
	s.scale = Vector2(k, k)
	s.centered = false
	s.position = cell_pos(x, y) + Vector2((T - w) / 2.0, T * bottom - s.texture.get_height() * k)
	s.z_index = 10 + y * 4
	board.add_child(s)


# ---------------------------------------------------------------- interfaccia
func panel(parent: Node, n: String, r: Rect2, margin: int) -> NinePatchRect:
	var p := NinePatchRect.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.texture = tx(n)
	p.position = r.position
	p.size = r.size
	for side in ["left", "top", "right", "bottom"]:
		p.set("patch_margin_" + side, margin)
	parent.add_child(p)
	return p


func label(parent: Node, txt: String, r: Rect2, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(r.size.x, 0)
	parent.add_child(l)
	l.position = r.position
	l.size = r.size
	return l


func build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var white := Color(1, 1, 1)
	var soft := Color(0.85, 0.95, 1)
	panel(ui, "ui_pannello_meteo", Rect2(10, 12, 190, 78), 40)
	var ic := TextureRect.new()
	ic.texture = tx("icona_meteo_sereno")
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.size = Vector2(34, 34)
	ic.position = Vector2(30, 28)
	ui.add_child(ic)
	label(ui, "Sereno", Rect2(66, 22, 120, 28), 22, white)
	label(ui, "Poi: Sereno", Rect2(46, 48, 140, 22), 15, soft)
	panel(ui, "ui_pannello_meteo", Rect2(211, 12, 190, 78), 40)
	lbl_round = label(ui, "Round 1 di 14", Rect2(215, 22, 182, 30), 22, white)
	label(ui, "Primi passi", Rect2(215, 48, 182, 22), 15, soft)

	panel(ui, "ui_hud_obiettivo", Rect2(10, 636, 391, 64), 36)
	label(ui, "Una pedina su ogni stazione per 2 round", Rect2(34, 640, 290, 56), 14, white, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_goal = label(ui, "0/2", Rect2(322, 640, 68, 56), 22, white)

	panel(ui, "ui_pannello_info", Rect2(10, 710, 391, 96), 40)
	lbl_info = label(ui, HELP, Rect2(38, 722, 335, 70), 14, white, HORIZONTAL_ALIGNMENT_LEFT)

	btn_end = Control.new()
	btn_end.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_end.position = Vector2(10, 818)
	btn_end.size = Vector2(391, 64)
	ui.add_child(btn_end)
	var b := panel(btn_end, "ui_bottone_oro_normale", Rect2(0, 0, 391, 64), 36)
	b.name = "bg"
	label(btn_end, "Fine turno", Rect2(0, 0, 391, 64), 28, Color(0.16, 0.11, 0.02))

	overlay = Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.visible = false
	ui.add_child(overlay)


# ---------------------------------------------------------------- partita
func new_game() -> void:
	for u in units:
		u.node.queue_free()
	units.clear()
	for c in fx_layer.get_children():
		c.queue_free()
	round_n = 1
	hold_p = 0
	hold_e = 0
	lost = 0
	selected = null
	busy = false
	over = false
	overlay.visible = false
	for d in START_P:
		spawn(d[0], 0, d[1], d[2])
	for d in START_E:
		spawn(d[0], 1, d[1], d[2])
	refresh()
	deselect()


func spawn(t: String, o: int, x: int, y: int) -> void:
	var u := {"t": t, "o": o, "x": x, "y": y, "hp": UT[t].hp, "done": false, "moved": false}
	var n := Node2D.new()
	n.z_index = 10 + y * 4 + 2
	board.add_child(n)
	var s := Sprite2D.new()
	s.name = "spr"
	s.centered = false
	n.add_child(s)
	var bar := Node2D.new()
	bar.name = "bar"
	n.add_child(bar)
	u["node"] = n
	units.append(u)
	update_unit_visual(u)
	n.position = cell_pos(u.x, u.y)


func update_unit_visual(u: Dictionary) -> void:
	var n: Node2D = u.node
	var s: Sprite2D = n.get_node("spr")
	var team := "oro" if u.o == 0 else "blu"
	var pose := "stanca" if (u.done and u.o == 0) else "normale"
	s.texture = tx("%s_%s_%s" % [UT[u.t].img, team, pose])
	var w := T * 1.18
	var k := w / s.texture.get_width()
	s.scale = Vector2(k, k)
	s.position = Vector2((T - w) / 2.0, T * 0.97 - s.texture.get_height() * k)
	var bar: Node2D = n.get_node("bar")
	for c in bar.get_children():
		c.queue_free()
	var bw := 34.0
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.12, 0.14, 0.9)
	bg.position = Vector2((T - bw) / 2.0, -2)
	bg.size = Vector2(bw, 11)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bg)
	var fr: float = float(u.hp) / float(UT[u.t].hp)
	var fill := ColorRect.new()
	fill.color = Color(0.35, 0.8, 0.4) if fr > 0.5 else (Color(0.95, 0.75, 0.2) if fr > 0.25 else Color(0.9, 0.3, 0.25))
	fill.position = bg.position + Vector2(1.5, 1.5)
	fill.size = Vector2((bw - 3) * fr, 8)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(fill)
	var l := Label.new()
	l.text = str(u.hp)
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color(1, 1, 1))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 4)
	l.position = bg.position + Vector2(0, -3)
	l.size = Vector2(bw, 14)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(l)
	bar.position = Vector2(0, -6)


func unit_at(x: int, y: int):
	for u in units:
		if u.x == x and u.y == y:
			return u
	return null


func walkable(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= W or y >= H:
		return false
	var ch: String = MAP[y][x]
	return ch != "M" and ch != "L"


func compute_reach(u: Dictionary, ignore_moved := false) -> Dictionary:
	var res := {}
	if u.moved and not ignore_moved:
		return res
	var dist := {Vector2i(u.x, u.y): 0}
	var q := [Vector2i(u.x, u.y)]
	while q.size() > 0:
		var c: Vector2i = q.pop_front()
		if dist[c] >= UT[u.t].mv:
			continue
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if dist.has(n) or not walkable(n.x, n.y):
				continue
			var o = unit_at(n.x, n.y)
			if o != null and o.o != u.o:
				continue
			dist[n] = dist[c] + 1
			q.append(n)
	for k in dist.keys():
		if unit_at(k.x, k.y) == null:
			res[k] = dist[k]
	return res


func targets_of(u: Dictionary) -> Array:
	var r := []
	for e in units:
		if e.o != u.o and abs(e.x - u.x) + abs(e.y - u.y) <= UT[u.t].rg:
			r.append(e)
	return r


func dmg(a: Dictionary, d: Dictionary) -> int:
	var v: int = UT[a.t].atk
	if MAP[d.y][d.x] == "F":
		v -= 1
	return max(1, v)


func counter(d: Dictionary, a: Dictionary) -> int:
	var v: int = UT[d.t].atk - 1
	if MAP[a.y][a.x] == "F":
		v -= 1
	return max(1, v)


# ---------------------------------------------------------------- input
func _unhandled_input(ev: InputEvent) -> void:
	var pos := Vector2.ZERO
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		pos = ev.position
	elif ev is InputEventScreenTouch and ev.pressed:
		pos = ev.position
	else:
		return
	pos = get_canvas_transform().affine_inverse() * pos
	if overlay.visible:
		if Rect2(70, 450, 271, 70).has_point(pos):
			new_game()
		return
	if busy or over:
		return
	if Rect2(btn_end.position, btn_end.size).has_point(pos):
		end_turn()
		return
	var cx := int(floor((pos.x - OX) / T))
	var cy := int(floor((pos.y - OY) / T))
	if cx < 0 or cy < 0 or cx >= W or cy >= H:
		deselect()
		return
	tap_cell(cx, cy)


func tap_cell(x: int, y: int) -> void:
	var u = unit_at(x, y)
	if selected != null:
		if u != null and u.o == 1 and targets_of(selected).has(u):
			var a: Dictionary = selected
			await do_attack(a, u)
			a.done = true
			a.moved = true
			if units.has(a):
				update_unit_visual(a)
			deselect()
			check_end()
			return
		if u == null and reach.has(Vector2i(x, y)) and not (x == selected.x and y == selected.y):
			var a2: Dictionary = selected
			await move_unit(a2, x, y)
			a2.moved = true
			if targets_of(a2).is_empty():
				a2.done = true
				update_unit_visual(a2)
				deselect()
			else:
				select(a2)
			return
	if u != null and u.o == 0 and not u.done:
		select(u)
	else:
		deselect()


func select(u: Dictionary) -> void:
	selected = u
	reach = compute_reach(u)
	draw_highlights()
	if u.moved:
		lbl_info.text = "%s: tocca il nemico in rosso per attaccarlo." % UT[u.t].n
	else:
		lbl_info.text = "%s · vita %d/%d · attacco %d · passi %d · gittata %d. Tocca una casella chiara per muoverti." % [UT[u.t].n, u.hp, UT[u.t].hp, UT[u.t].atk, UT[u.t].mv, UT[u.t].rg]


func deselect() -> void:
	selected = null
	reach = {}
	draw_highlights()
	if not busy:
		lbl_info.text = HELP


func draw_highlights() -> void:
	for c in hl_layer.get_children():
		c.queue_free()
	if selected == null:
		return
	for k in reach.keys():
		var r := ColorRect.new()
		r.color = Color(1, 1, 1, 0.38)
		r.position = cell_pos(k.x, k.y) + Vector2(3, 3)
		r.size = Vector2(T - 6, T - 6)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hl_layer.add_child(r)
	var ring := ColorRect.new()
	ring.color = Color(1.0, 0.85, 0.3, 0.55)
	ring.position = cell_pos(selected.x, selected.y) + Vector2(2, 2)
	ring.size = Vector2(T - 4, T - 4)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hl_layer.add_child(ring)
	for e in targets_of(selected):
		var t := ColorRect.new()
		t.color = Color(1.0, 0.25, 0.15, 0.5)
		t.position = cell_pos(e.x, e.y) + Vector2(2, 2)
		t.size = Vector2(T - 4, T - 4)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hl_layer.add_child(t)
		var tw := t.create_tween().set_loops()
		tw.tween_property(t, "modulate:a", 0.4, 0.45)
		tw.tween_property(t, "modulate:a", 1.0, 0.45)


# ---------------------------------------------------------------- azioni
func move_unit(u: Dictionary, x: int, y: int) -> void:
	busy = true
	hl_layer.visible = false
	var steps: int = reach.get(Vector2i(x, y), 2) if u.o == 0 else abs(x - u.x) + abs(y - u.y)
	u.x = x
	u.y = y
	var n: Node2D = u.node
	n.z_index = 10 + y * 4 + 2
	var tw := create_tween()
	tw.tween_property(n, "position", cell_pos(x, y), 0.1 + 0.08 * steps).set_trans(Tween.TRANS_SINE)
	await tw.finished
	hl_layer.visible = true
	busy = false


func float_text(txt: String, x: int, y: int, col: Color) -> void:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	l.position = cell_pos(x, y) + Vector2(-10, -22)
	l.size = Vector2(T + 20, 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 34, 0.9)
	tw.tween_property(l, "modulate:a", 0.0, 0.45).set_delay(0.45)
	tw.chain().tween_callback(l.queue_free)


func hit_anim(u: Dictionary) -> void:
	var n: Node2D = u.node
	var tw := n.create_tween()
	tw.tween_property(n, "modulate", Color(1, 0.45, 0.4), 0.08)
	tw.tween_property(n, "modulate", Color(1, 1, 1), 0.18)


func do_attack(a: Dictionary, d: Dictionary) -> void:
	busy = true
	hl_layer.visible = false
	var an: Node2D = a.node
	var from: Vector2 = an.position
	var dirv := (cell_pos(d.x, d.y) - from).normalized() * (12.0 if abs(a.x - d.x) + abs(a.y - d.y) <= 1 else 5.0)
	var tw := create_tween()
	tw.tween_property(an, "position", from + dirv, 0.09)
	tw.tween_property(an, "position", from, 0.12)
	await tw.finished
	var dm := dmg(a, d)
	d.hp -= dm
	float_text("−%d" % dm, d.x, d.y, Color(1, 0.55, 0.48))
	hit_anim(d)
	await get_tree().create_timer(0.35).timeout
	if d.hp <= 0:
		kill(d)
	else:
		update_unit_visual(d)
		if abs(a.x - d.x) + abs(a.y - d.y) <= UT[d.t].rg:
			var c := counter(d, a)
			a.hp -= c
			float_text("−%d" % c, a.x, a.y, Color(1, 0.75, 0.45))
			hit_anim(a)
			await get_tree().create_timer(0.35).timeout
			if a.hp <= 0:
				kill(a)
			else:
				update_unit_visual(a)
	hl_layer.visible = true
	busy = false


func kill(u: Dictionary) -> void:
	if u.o == 0:
		lost += 1
	units.erase(u)
	var n: Node2D = u.node
	var tw := n.create_tween()
	tw.tween_property(n, "modulate:a", 0.0, 0.35)
	tw.tween_callback(n.queue_free)


func check_end() -> void:
	if over:
		return
	if not units.any(func(u): return u.o == 0):
		finish(false, "Tutte le tue unità sono cadute.")


# ---------------------------------------------------------------- turno del computer
func end_turn() -> void:
	busy = true
	deselect()
	lbl_info.text = "Turno del computer. Guarda cosa fa, poi tocca a te."
	set_end_enabled(false)
	for e in units.duplicate():
		if over:
			return
		if e.o != 1 or not units.has(e):
			continue
		await ai_unit(e)
	if over:
		return
	var held_p: bool = stations.all(func(s): var u = unit_at(s.x, s.y); return u != null and u.o == 0)
	var held_e: bool = stations.all(func(s): var u = unit_at(s.x, s.y); return u != null and u.o == 1)
	hold_p = hold_p + 1 if held_p else 0
	hold_e = hold_e + 1 if held_e else 0
	if hold_p >= HOLD_NEEDED:
		finish(true, "Hai tenuto le stazioni per %d round." % HOLD_NEEDED)
		return
	if hold_e >= HOLD_NEEDED:
		finish(false, "Il computer ha tenuto le stazioni.")
		return
	if round_n >= ROUNDS:
		finish(false, "Il tempo è scaduto.")
		return
	round_n += 1
	for u in units:
		u.done = false
		u.moved = false
		update_unit_visual(u)
	busy = false
	refresh()
	deselect()


func ai_unit(e: Dictionary) -> void:
	var rc := compute_reach(e, true)
	var best_score := -1000.0
	var best_cell := Vector2i(e.x, e.y)
	var best_target = null
	for c in rc.keys():
		for p in units:
			if p.o == 0 and abs(p.x - c.x) + abs(p.y - c.y) <= UT[e.t].rg:
				var s := float(dmg(e, p)) * 3.0 + (10.0 if dmg(e, p) >= p.hp else 0.0) - float(counter(p, e)) * 0.6 + (1.5 if stations.has(c) else 0.0)
				if s > best_score:
					best_score = s
					best_cell = c
					best_target = p
	if best_target != null:
		if best_cell != Vector2i(e.x, e.y):
			await move_unit(e, best_cell.x, best_cell.y)
		await do_attack(e, best_target)
		await get_tree().create_timer(0.15).timeout
		check_end()
		return
	var goal = nearest_station(e)
	if goal != null:
		var bc := Vector2i(e.x, e.y)
		var bd: int = abs(e.x - goal.x) + abs(e.y - goal.y)
		for c in rc.keys():
			var dd: int = abs(c.x - goal.x) + abs(c.y - goal.y)
			if dd < bd:
				bd = dd
				bc = c
		if bc != Vector2i(e.x, e.y):
			await move_unit(e, bc.x, bc.y)
			await get_tree().create_timer(0.1).timeout


func nearest_station(e: Dictionary):
	var best = null
	var bd := 999
	for s in stations:
		var o = unit_at(s.x, s.y)
		if o != null and o.o == 1 and o != e:
			continue
		var d: int = abs(s.x - e.x) + abs(s.y - e.y)
		if d < bd:
			bd = d
			best = s
	return best


# ---------------------------------------------------------------- fine e HUD
func set_end_enabled(on: bool) -> void:
	btn_end.get_node("bg").texture = tx("ui_bottone_oro_normale" if on else "ui_bottone_oro_disattivo")


func refresh() -> void:
	lbl_round.text = "Round %d di %d" % [round_n, ROUNDS]
	lbl_goal.text = "%d/%d" % [hold_p, HOLD_NEEDED]
	set_end_enabled(true)


func finish(win: bool, why: String) -> void:
	over = true
	busy = false
	for c in overlay.get_children():
		c.queue_free()
	overlay.visible = true
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.size = Vector2(411, 891)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(dim)
	panel(overlay, "ui_pannello_info", Rect2(30, 250, 351, 290), 40)
	var stars := 0
	if win:
		stars = 1 + (1 if round_n <= 8 else 0) + (1 if lost == 0 else 0)
	label(overlay, "Vittoria!" if win else "Sconfitta", Rect2(30, 268, 351, 60), 40, Color(1, 0.9, 0.5))
	var extra := ""
	if win:
		extra = "\n\nStelle: %s\n(entro 8 round · nessuna unità persa)" % "★".repeat(stars)
	label(overlay, why + extra, Rect2(50, 330, 311, 110), 19, Color(1, 1, 1))
	panel(overlay, "ui_bottone_oro_normale", Rect2(70, 450, 271, 70), 36)
	label(overlay, "Rigioca", Rect2(70, 450, 271, 70), 28, Color(0.16, 0.11, 0.02))
