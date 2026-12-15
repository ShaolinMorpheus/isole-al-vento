extends Node3D
## Prova in Godot del livello 1-1 «Primi passi» di Isole al Vento.
## Stessa mappa, stesse unità, stesse regole di base; grafica di Muse copiata dal gioco web.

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
const ART := ["arciere_blu_normale.webp", "arciere_blu_stanca.webp", "arciere_oro_normale.webp", "arciere_oro_stanca.webp", "esploratore_blu_normale.webp", "esploratore_blu_stanca.webp", "esploratore_oro_normale.webp", "esploratore_oro_stanca.webp", "guerriero_blu_normale.webp", "guerriero_blu_stanca.webp", "guerriero_oro_normale.webp", "guerriero_oro_stanca.webp", "icona_meteo_sereno.webp", "icona_moneta.webp", "stazione_0.webp", "stazione_40.webp", "stazione_80.webp", "ui_bottone_oro_disattivo.webp", "ui_bottone_oro_normale.webp", "ui_bottone_oro_premuto.webp", "ui_hp_barra.webp", "ui_hud_obiettivo.webp", "ui_pannello_info.webp", "ui_pannello_meteo.webp"]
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

var board: Node3D
var hl_layer: Node3D
var fx_layer: Node3D
var cam: Camera3D
var sprite_mat_cache := {}
var bar_tex_cache := {}
var dot_tex: Texture2D
var t_acc := 0.0
var spinners: Array = []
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
	build_world()
	build_board()
	build_ui()
	new_game()


func tx(n: String) -> Texture2D:
	return tex[n]


func cell_pos(x: float, y: float) -> Vector3:
	return Vector3(x - (W - 1) / 2.0, 0.0, y - (H - 1) / 2.0)


# ---------------------------------------------------------------- tabellone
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


# ---------------------------------------------------------------- azioni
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


# ---------------------------------------------------------------- mondo 3D
const GRASS_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley;
uniform vec3 c1 : source_color = vec3(0.20, 0.40, 0.11);
uniform vec3 c2 : source_color = vec3(0.32, 0.55, 0.16);
uniform vec3 dirt1 : source_color = vec3(0.42, 0.28, 0.16);
uniform vec3 dirt2 : source_color = vec3(0.30, 0.19, 0.11);
varying vec3 wp;
varying vec3 lp;
varying float up;
float h21(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p){ vec2 i = floor(p); vec2 f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(h21(i), h21(i+vec2(1,0)), f.x), mix(h21(i+vec2(0,1)), h21(i+vec2(1,1)), f.x), f.y); }
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lp = VERTEX;
	up = (MODEL_MATRIX * vec4(NORMAL, 0.0)).y;
}
void fragment(){
	if (up > 0.5) {
		float n = vn(wp.xz * 5.0) * 0.6 + vn(wp.xz * 17.0) * 0.4;
		vec3 g = mix(c1, c2, n);
		// ciuffi d'erba: puntini chiari e scuri
		float b = h21(floor(wp.xz * 38.0));
		g *= 0.95 + 0.10 * b;
		float tuft = step(0.93, h21(floor(wp.xz * 22.0) + 7.0));
		g = mix(g, vec3(0.55, 0.75, 0.28), tuft * 0.3);
		// fiorellini
		vec2 fc = floor(wp.xz * 11.0);
		vec2 ff = fract(wp.xz * 11.0) - 0.5;
		float fl = step(0.965, h21(fc + 3.0)) * step(length(ff), 0.13);
		vec3 fcol = mix(vec3(1.0, 0.95, 0.5), vec3(1.0), step(0.5, h21(fc)));
		g = mix(g, fcol, fl);
		// bordo morbido: la casella sembra smussata
		float e = max(abs(lp.x), abs(lp.z));
		float rim = smoothstep(0.40, 0.485, e);
		g = mix(g, g * 0.62 + vec3(0.04, 0.07, 0.0), rim);
		ALBEDO = g;
	} else {
		float strat = vn(vec2(wp.x * 6.0 + wp.z * 6.0, wp.y * 14.0));
		ALBEDO = mix(dirt1, dirt2, smoothstep(0.0, 1.0, -wp.y * 1.6 + strat * 0.3));
	}
	ROUGHNESS = 1.0;
}
"""

const WATER_SHADER := """
shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
uniform vec3 deep : source_color = vec3(0.04, 0.24, 0.40);
uniform vec3 shallow : source_color = vec3(0.12, 0.50, 0.68);
varying vec3 wp;
varying vec3 lp;
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lp = VERTEX;
}
float h21(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void fragment(){
	float e = max(abs(lp.x), abs(lp.z));
	float w1 = sin(wp.x * 7.0 + TIME * 1.4) * sin(wp.z * 6.0 - TIME * 1.1);
	float w2 = sin((wp.x + wp.z) * 11.0 + TIME * 2.1);
	float k = 0.5 + 0.25 * w1 + 0.12 * w2;
	vec3 col = mix(deep, shallow, k);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	col = mix(col, vec3(0.8, 0.95, 1.0), fres * 0.5);
	float spark = step(0.985, h21(floor(wp.xz * 14.0 + floor(TIME * 2.0)))) * 0.6;
	col += vec3(spark);
	float foam = smoothstep(0.40, 0.49, e);
	col = mix(col, vec3(0.9, 0.97, 1.0), foam * 0.7);
	ALBEDO = col;
	ALPHA = 0.93;
	ROUGHNESS = 0.08;
	SPECULAR = 0.8;
}
"""


func shader_mat(code: String) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = code
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


func vc_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	return m


func build_world() -> void:
	cam = Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.fov = 35.0
	cam.near = 0.5
	cam.far = 80.0
	add_child(cam)
	var target := Vector3(0, 0, 0.6)
	var pitch := deg_to_rad(58.0)
	var dist := 12.0
	cam.position = target + Vector3(0, sin(pitch), cos(pitch)) * dist
	cam.look_at(target, Vector3.UP)
	cam.v_offset = -1.5
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_energy = 0.95
	sun.light_color = Color(1.0, 0.96, 0.88)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 30.0
	add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.37, 0.42)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.86, 0.95)
	env.ambient_light_energy = 0.5
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.55))
	g.set_color(1, Color(0, 0, 0, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	dot_tex = gt


func _process(delta: float) -> void:
	t_acc += delta
	for sp in spinners:
		sp.rotation.y += delta * 3.0


func hash2(x: int, y: int, k: int) -> float:
	var h: int = (x * 73856093) ^ (y * 19349663) ^ (k * 83492791)
	h = h & 0x7fffffff
	return float(h % 10000) / 10000.0


func build_board() -> void:
	board = Node3D.new()
	add_child(board)
	hl_layer = Node3D.new()
	add_child(hl_layer)
	fx_layer = Node3D.new()
	add_child(fx_layer)
	var gm := shader_mat(GRASS_SHADER)
	var gm_dark := shader_mat(GRASS_SHADER)
	gm_dark.set_shader_parameter("c1", Color(0.14, 0.31, 0.10))
	gm_dark.set_shader_parameter("c2", Color(0.22, 0.43, 0.13))
	var sand := StandardMaterial3D.new()
	sand.albedo_color = Color(0.82, 0.72, 0.5)
	sand.roughness = 1.0
	var wm := shader_mat(WATER_SHADER)
	var tree_mat := vc_mat()
	var rock_mat := vc_mat()
	for y in H:
		for x in W:
			var ch: String = MAP[y][x]
			var p := cell_pos(x, y)
			var box := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.985, 0.7, 0.985)
			box.mesh = bm
			box.material_override = gm_dark if ch == "F" else (sand if ch == "L" else gm)
			box.position = p + Vector3(0, -0.35 - (0.2 if ch == "L" else 0.0), 0)
			box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			board.add_child(box)
			if ch == "L":
				var pl := MeshInstance3D.new()
				var q := BoxMesh.new()
				q.size = Vector3(0.985, 0.02, 0.985)
				pl.mesh = q
				pl.material_override = wm
				pl.position = p + Vector3(0, -0.12, 0)
				pl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				board.add_child(pl)
			elif ch == "F":
				var n := 4 + int(hash2(x, y, 1) * 3.0)
				for i in n:
					var tp := Vector3((hash2(x, y, 10 + i) - 0.5) * 0.72, 0, (hash2(x, y, 30 + i) - 0.5) * 0.72)
					var tm := MeshInstance3D.new()
					tm.mesh = make_pine(int(hash2(x, y, 50 + i) * 1000.0))
					tm.material_override = tree_mat
					tm.position = p + tp
					var sc := 0.72 + hash2(x, y, 70 + i) * 0.4
					tm.scale = Vector3(sc, sc * (0.95 + hash2(x, y, 90 + i) * 0.4), sc)
					tm.rotation.y = hash2(x, y, 110 + i) * TAU
					board.add_child(tm)
			elif ch == "M":
				var mm := MeshInstance3D.new()
				mm.mesh = make_mountain(x * 31 + y * 17 + 5, 0.62, 1.2)
				mm.material_override = rock_mat
				mm.position = p + Vector3(0.06, 0, -0.05)
				board.add_child(mm)
				var m2 := MeshInstance3D.new()
				m2.mesh = make_mountain(x * 11 + y * 7 + 91, 0.36, 0.7)
				m2.material_override = rock_mat
				m2.position = p + Vector3(-0.30, 0, 0.30)
				board.add_child(m2)
			elif ch == "S":
				stations.append(Vector2i(x, y))
				make_station(p)
			elif ch == "1" or ch == "2":
				make_base(p, ch == "1")


func make_base(p: Vector3, gold: bool) -> void:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.30
	tm.outer_radius = 0.42
	ring.mesh = tm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.98, 0.78, 0.22) if gold else Color(0.35, 0.55, 0.95)
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = 0.6
	ring.material_override = m
	ring.position = p + Vector3(0, 0.03, 0)
	ring.scale = Vector3(1, 0.25, 1)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	board.add_child(ring)
	var disc := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.30
	cm.bottom_radius = 0.30
	cm.height = 0.03
	disc.mesh = cm
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.72, 0.68, 0.6)
	dm.roughness = 0.9
	disc.material_override = dm
	disc.position = p + Vector3(0, 0.015, 0)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	board.add_child(disc)


func make_station(p: Vector3) -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.82, 0.86, 0.9)
	metal.metallic = 0.5
	metal.roughness = 0.45
	var base := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = Vector3(0.34, 0.18, 0.28)
	base.mesh = bb
	base.material_override = metal
	base.position = p + Vector3(0.12, 0.09, 0.1)
	board.add_child(base)
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.025
	pm.bottom_radius = 0.035
	pm.height = 1.0
	pole.mesh = pm
	pole.material_override = metal
	pole.position = p + Vector3(-0.05, 0.5, -0.05)
	board.add_child(pole)
	var hub := Node3D.new()
	hub.position = p + Vector3(-0.05, 1.0, -0.05)
	board.add_child(hub)
	var cup_m := StandardMaterial3D.new()
	cup_m.albedo_color = Color(0.2, 0.85, 0.95)
	cup_m.emission_enabled = true
	cup_m.emission = Color(0.1, 0.6, 0.7)
	for i in 3:
		var arm := MeshInstance3D.new()
		var am := CylinderMesh.new()
		am.top_radius = 0.012
		am.bottom_radius = 0.012
		am.height = 0.34
		arm.mesh = am
		arm.material_override = metal
		arm.rotation.z = PI / 2.0
		arm.position = Vector3(0.17, 0, 0)
		var holder := Node3D.new()
		holder.rotation.y = i * TAU / 3.0
		holder.add_child(arm)
		var cup := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.07
		sm.height = 0.14
		cup.mesh = sm
		cup.material_override = cup_m
		cup.position = Vector3(0.34, 0, 0)
		holder.add_child(cup)
		hub.add_child(holder)
	spinners.append(hub)


func make_pine(seed_v: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	# tronco
	add_cyl(st, 0.0, 0.3, 0.055, 0.07, 6, Color(0.36, 0.23, 0.12), rng)
	var tiers := [[0.2, 0.62, 0.34], [0.52, 0.55, 0.27], [0.8, 0.48, 0.20]]
	for i in tiers.size():
		var t: Array = tiers[i]
		var shade := 0.7 + 0.15 * i
		var col := Color(0.10 * shade + 0.02, 0.36 * shade + 0.06, 0.14 * shade + 0.02)
		col = col.lerp(Color(0.35, 0.6, 0.25), 0.06 * i + rng.randf() * 0.08)
		add_cone(st, t[0], t[1], t[2], 7, col, rng)
	st.generate_normals()
	return st.commit()


func add_cone(st: SurfaceTool, y0: float, h: float, r: float, segs: int, col: Color, rng: RandomNumberGenerator) -> void:
	var a0 := rng.randf() * TAU
	var pts: Array = []
	for i in segs:
		var a := a0 + TAU * i / segs
		var rr := r * (0.88 + rng.randf() * 0.24)
		pts.append(Vector3(cos(a) * rr, y0, sin(a) * rr))
	var apex := Vector3(0, y0 + h, 0)
	var ctr := Vector3(0, y0 - 0.02, 0)
	for i in segs:
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[(i + 1) % segs]
		var c := col.lightened(0.10 * sin(i * 1.7 + 1.0))
		st.set_color(c)
		st.add_vertex(p1)
		st.set_color(c.lightened(0.08))
		st.add_vertex(apex)
		st.set_color(c)
		st.add_vertex(p2)
		# fondo
		var d := col.darkened(0.35)
		st.set_color(d)
		st.add_vertex(p2)
		st.set_color(d)
		st.add_vertex(ctr)
		st.set_color(d)
		st.add_vertex(p1)


func add_cyl(st: SurfaceTool, y0: float, h: float, r0: float, r1: float, segs: int, col: Color, rng: RandomNumberGenerator) -> void:
	for i in segs:
		var a := TAU * i / segs
		var b := TAU * (i + 1) / segs
		var p1 := Vector3(cos(a) * r0, y0, sin(a) * r0)
		var p2 := Vector3(cos(b) * r0, y0, sin(b) * r0)
		var p3 := Vector3(cos(a) * r1, y0 + h, sin(a) * r1)
		var p4 := Vector3(cos(b) * r1, y0 + h, sin(b) * r1)
		st.set_color(col)
		st.add_vertex(p1)
		st.set_color(col)
		st.add_vertex(p3)
		st.set_color(col)
		st.add_vertex(p2)
		st.set_color(col)
		st.add_vertex(p2)
		st.set_color(col)
		st.add_vertex(p3)
		st.set_color(col)
		st.add_vertex(p4)


func make_mountain(seed_v: int, radius: float, height: float) -> ArrayMesh:
	var noise := FastNoiseLite.new()
	noise.seed = seed_v
	noise.frequency = 1.6
	var rings := 7
	var segs := 14
	var grid: Array = []
	for r in rings + 1:
		var t := float(r) / rings
		var row: Array = []
		for s in segs:
			var a := TAU * s / segs
			var rad := radius * pow(1.0 - t, 0.9)
			var hh := height * pow(t, 0.8)
			var n := noise.get_noise_3d(cos(a) * 1.2, t * 2.0, sin(a) * 1.2)
			rad *= 1.0 + n * 0.28
			hh += n * 0.22 * sin(t * PI) + (0.0 if r > 0 else -0.05)
			if r == rings:
				rad = 0.0
				hh = height + n * 0.08
			row.append(Vector3(cos(a) * rad, max(hh, -0.05), sin(a) * rad))
		grid.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for r in rings:
		for s in segs:
			var s2 := (s + 1) % segs
			var a: Vector3 = grid[r][s]
			var b: Vector3 = grid[r][s2]
			var c: Vector3 = grid[r + 1][s]
			var d: Vector3 = grid[r + 1][s2]
			tri(st, a, b, c, height)
			tri(st, b, d, c, height)
	st.generate_normals()
	return st.commit()


func tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, height: float) -> void:
	var cy := (a.y + b.y + c.y) / 3.0 / height
	var col: Color
	if cy > 0.74:
		col = Color(0.92, 0.95, 1.0)
	elif cy > 0.64:
		col = Color(0.62, 0.62, 0.66)
	else:
		var j := 0.06 * sin(a.x * 23.0 + a.z * 17.0)
		col = Color(0.36 + j, 0.30 + j, 0.27 + j)
		if cy < 0.14:
			col = Color(0.36 + j, 0.40 + j, 0.28)
	st.set_color(col)
	st.add_vertex(a)
	st.set_color(col)
	st.add_vertex(b)
	st.set_color(col)
	st.add_vertex(c)


# ---------------------------------------------------------------- unita' 3D (sprite sempre rivolti alla camera)
func spawn(t: String, o: int, x: int, y: int) -> void:
	var u := {"t": t, "o": o, "x": x, "y": y, "hp": UT[t].hp, "done": false, "moved": false}
	var n := Node3D.new()
	board.add_child(n)
	n.position = cell_pos(x, y)
	var sh := Sprite3D.new()
	sh.texture = dot_tex
	sh.pixel_size = 0.9 / 64.0
	sh.axis = Vector3.AXIS_Y
	sh.double_sided = false
	sh.shaded = false
	sh.transparent = true
	sh.position = Vector3(0, 0.02, 0)
	sh.rotation_degrees = Vector3(0, 0, 0)
	n.add_child(sh)
	var s := Sprite3D.new()
	s.name = "spr"
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	n.add_child(s)
	var bar := Sprite3D.new()
	bar.name = "bar"
	bar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bar.shaded = false
	bar.no_depth_test = true
	bar.render_priority = 5
	bar.pixel_size = 0.016
	n.add_child(bar)
	var lb := Label3D.new()
	lb.name = "num"
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.no_depth_test = true
	lb.render_priority = 6
	lb.font = font
	lb.font_size = 44
	lb.pixel_size = 0.0026
	lb.outline_size = 10
	lb.outline_modulate = Color(0, 0, 0, 0.95)
	n.add_child(lb)
	u["node"] = n
	units.append(u)
	update_unit_visual(u)


func bar_texture(fr: float) -> Texture2D:
	var k := int(round(fr * 20.0))
	if bar_tex_cache.has(k):
		return bar_tex_cache[k]
	var img := Image.create(40, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.07, 0.09, 0.11, 0.92))
	var col := Color(0.35, 0.8, 0.4) if fr > 0.5 else (Color(0.95, 0.75, 0.2) if fr > 0.25 else Color(0.9, 0.3, 0.25))
	img.fill_rect(Rect2i(2, 2, int(36.0 * fr), 8), col)
	var t := ImageTexture.create_from_image(img)
	bar_tex_cache[k] = t
	return t


func update_unit_visual(u: Dictionary) -> void:
	var n: Node3D = u.node
	var s: Sprite3D = n.get_node("spr")
	var team := "oro" if u.o == 0 else "blu"
	var pose := "stanca" if (u.done and u.o == 0) else "normale"
	s.texture = tx("%s_%s_%s" % [UT[u.t].img, team, pose])
	var w := 1.18
	s.pixel_size = w / float(s.texture.get_width())
	s.offset = Vector2(0, s.texture.get_height() * 0.5)
	var hgt: float = s.texture.get_height() * s.pixel_size
	var bar: Sprite3D = n.get_node("bar")
	var fr: float = float(u.hp) / float(UT[u.t].hp)
	bar.texture = bar_texture(fr)
	bar.position = Vector3(0, hgt * 0.98, 0.02)
	var lb: Label3D = n.get_node("num")
	lb.text = str(u.hp)
	lb.position = Vector3(0, hgt * 0.98, 0.03)


# ---------------------------------------------------------------- input (tocco -> casella)
func pick_cell(pos: Vector2) -> Vector2i:
	# prima le pedine: si toccano sul corpo, non solo sulla casella
	var best = null
	var bd := 40.0
	for u in units:
		var sp := cam.unproject_position(cell_pos(u.x, u.y) + Vector3(0, 0.5, 0))
		var d := pos.distance_to(sp)
		if d < bd:
			bd = d
			best = u
	if best != null:
		return Vector2i(best.x, best.y)
	var o := cam.project_ray_origin(pos)
	var dr := cam.project_ray_normal(pos)
	if abs(dr.y) < 0.0001:
		return Vector2i(-1, -1)
	var t := -o.y / dr.y
	var p := o + dr * t
	return Vector2i(int(floor(p.x + W / 2.0)), int(floor(p.z + H / 2.0)))


func _unhandled_input(ev: InputEvent) -> void:
	var pos := Vector2.ZERO
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		pos = ev.position
	elif ev is InputEventScreenTouch and ev.pressed:
		pos = ev.position
	else:
		return
	if overlay.visible:
		if Rect2(70, 450, 271, 70).has_point(pos):
			new_game()
		return
	if busy or over:
		return
	if Rect2(btn_end.position, btn_end.size).has_point(pos):
		end_turn()
		return
	var c := pick_cell(pos)
	if c.x < 0 or c.y < 0 or c.x >= W or c.y >= H:
		deselect()
		return
	tap_cell(c.x, c.y)


func quad_at(p: Vector3, size: float, col: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.orientation = PlaneMesh.FACE_Y
	m.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = col
	mat.render_priority = 1
	m.material_override = mat
	m.position = p
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


func draw_highlights() -> void:
	for c in hl_layer.get_children():
		c.queue_free()
	if selected == null:
		return
	for k in reach.keys():
		hl_layer.add_child(quad_at(cell_pos(k.x, k.y) + Vector3(0, 0.03, 0), 0.9, Color(1, 1, 1, 0.42)))
	hl_layer.add_child(quad_at(cell_pos(selected.x, selected.y) + Vector3(0, 0.035, 0), 0.94, Color(1.0, 0.85, 0.3, 0.6)))
	for e in targets_of(selected):
		var t := quad_at(cell_pos(e.x, e.y) + Vector3(0, 0.04, 0), 0.94, Color(1.0, 0.25, 0.15, 0.6))
		hl_layer.add_child(t)
		var tw := t.create_tween().set_loops()
		tw.tween_property(t.material_override, "albedo_color:a", 0.25, 0.45)
		tw.tween_property(t.material_override, "albedo_color:a", 0.7, 0.45)


# ---------------------------------------------------------------- azioni (animazioni 3D)
func move_unit(u: Dictionary, x: int, y: int) -> void:
	busy = true
	hl_layer.visible = false
	var steps: int = reach.get(Vector2i(x, y), 2) if u.o == 0 else abs(x - u.x) + abs(y - u.y)
	u.x = x
	u.y = y
	var n: Node3D = u.node
	var tw := create_tween()
	tw.tween_property(n, "position", cell_pos(x, y), 0.1 + 0.08 * steps).set_trans(Tween.TRANS_SINE)
	await tw.finished
	hl_layer.visible = true
	busy = false


func float_text(txt: String, x: int, y: int, col: Color) -> void:
	var l := Label3D.new()
	l.text = txt
	l.font = font
	l.font_size = 64
	l.pixel_size = 0.0052
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 10
	l.modulate = col
	l.outline_size = 14
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.position = cell_pos(x, y) + Vector3(0, 1.3, 0)
	fx_layer.add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y + 0.8, 0.9)
	tw.tween_property(l, "modulate:a", 0.0, 0.45).set_delay(0.45)
	tw.chain().tween_callback(l.queue_free)


func hit_anim(u: Dictionary) -> void:
	var n: Node3D = u.node
	var s: Sprite3D = n.get_node("spr")
	var tw := s.create_tween()
	tw.tween_property(s, "modulate", Color(1, 0.45, 0.4), 0.08)
	tw.tween_property(s, "modulate", Color(1, 1, 1), 0.18)


func do_attack(a: Dictionary, d: Dictionary) -> void:
	busy = true
	hl_layer.visible = false
	var an: Node3D = a.node
	var from: Vector3 = an.position
	var dirv := (cell_pos(d.x, d.y) - from).normalized() * (0.22 if abs(a.x - d.x) + abs(a.y - d.y) <= 1 else 0.08)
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
	var n: Node3D = u.node
	var s: Sprite3D = n.get_node("spr")
	var tw := s.create_tween()
	tw.tween_property(s, "modulate:a", 0.0, 0.35)
	tw.tween_callback(n.queue_free)
