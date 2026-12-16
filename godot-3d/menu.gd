extends Control
## Menu di Isole al Vento in Godot: schermata iniziale, mondi, livelli, impostazioni.
## Grafica di Muse (sfondo, logo, bottoni, medaglie); luccichii, braci e fuoco generati dal codice.

const MART := ["m_sfondo_menu", "m_logo_titolo", "m_menu_bottone_oro_normale", "m_menu_bottone_oro_premuto", "m_menu_bottone_oro_disattivo", "m_menu_bottone_vetro_normale", "m_menu_t_gioca", "m_menu_t_impostazioni", "m_menu_sezione", "m_menu_sezione_aperta", "m_menu_pannello", "m_menu_pannello_piccolo", "m_menu_simbolo", "m_medaglia_oro", "m_medaglia_grigia", "m_medaglia_verde", "m_medaglia_boss", "eff_scintilla", "eff_foglia_a", "eff_foglia_b", "eff_fumo"]
const PLAYABLE := ["1-1"]
const VERSION := "Isole al Vento 3D · prova"

var tex := {}
var font: FontFile
var data := {}
var save := ConfigFile.new()
var cfg := ConfigFile.new()
var screens := {}
var cur := "home"
var taps: Array = []          # [{rect, cb}] della schermata attuale
var sfx := {}
var music: AudioStreamPlayer
var muted := false
var fader: ColorRect
var toast: Label
var world_sel := 1
var world_list: Control
var list_clip := Rect2()
var list_off := 0.0
var list_max := 0.0
var drag_id := -99
var press_pos := Vector2.ZERO
var press_list := false
var dragging := false
var touch_seen := false
var fire_t := 1.0
var bursts: CPUParticles2D
var glow: Sprite2D
var sparks: Array = []
var t_all := 0.0
var busy := false
var lv_hits: Array = []
var stub_name := "free"
var stub_tab := 0
const STUBS := {
	"free": {"t": "Partita libera", "tabs": ["Contro il computer", "Due giocatori"], "n": ["Una partita veloce su una mappa a caso, senza campagna.", "Due giocatori sullo stesso telefono, a turno."]},
	"challenges": {"t": "Sfide", "tabs": ["Regalo", "Giornaliera", "Torre", "Settimanale"], "n": ["Il regalo di ogni giorno: perle e premi.", "Una sfida nuova ogni giorno.", "La torre: sali piano dopo piano.", "Le prove della settimana."]},
	"shop": {"t": "Negozio", "tabs": ["Perle", "Aspetti", "Potenziamenti"], "n": ["Pacchetti di perle.", "Aspetti per le pedine e per la mappa.", "Aiuti e potenziamenti per i livelli."]},
	"collection": {"t": "Collezione", "tabs": ["Imprese", "Titoli", "Bestiario"], "n": ["Le imprese da completare.", "I titoli che hai sbloccato.", "Le creature e i boss che hai incontrato."]},
}
var dot: Texture2D
var sun_world: Node2D


func _ready() -> void:
	font = load("res://font/fredoka.ttf")
	for n in MART:
		tex[n] = load("res://art/%s.webp" % n) if ResourceLoader.exists("res://art/%s.webp" % n) else null
	var f := FileAccess.open("res://data/campagna.json", FileAccess.READ)
	data = JSON.parse_string(f.get_as_text())
	save.load("user://save.cfg")
	cfg.load("user://settings.cfg")
	muted = cfg.get_value("audio", "muted", false)
	size = Vector2(411, 891)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_make_dot()
	_make_audio()
	_build_background()
	for s in ["home", "worlds", "levels", "settings", "stub"]:
		var c := Control.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.size = Vector2(411, 891)
		c.visible = false
		add_child(c)
		screens[s] = c
	toast = Label.new()
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.add_theme_font_override("font", font)
	toast.add_theme_font_size_override("font_size", 17)
	toast.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.15, 0.95))
	toast.add_theme_constant_override("outline_size", 8)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast.position = Vector2(30, 780)
	toast.size = Vector2(351, 60)
	toast.modulate.a = 0.0
	add_child(toast)
	fader = ColorRect.new()
	fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fader.color = Color(0.03, 0.08, 0.1, 1)
	fader.size = Vector2(411, 891)
	add_child(fader)
	go("home", true)
	var tw := fader.create_tween()
	tw.tween_property(fader, "modulate:a", 0.0, 0.5)


# ------------------------------------------------------------------ utilità
func _make_dot() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	dot = gt


func _make_audio() -> void:
	for n in ["tap", "sel", "turn", "move"]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://audio/%s.mp3" % n)
		p.volume_db = -4.0
		add_child(p)
		sfx[n] = p
	music = AudioStreamPlayer.new()
	var ms: AudioStreamMP3 = load("res://audio/musica.mp3")
	ms.loop = true
	music.stream = ms
	music.volume_db = -14.0
	add_child(music)


func play(n: String) -> void:
	if muted or not sfx.has(n):
		return
	var p: AudioStreamPlayer = sfx[n]
	p.stop()
	p.play()


func spr(parent: Node, name_: String, pos: Vector2, w: float) -> TextureRect:
	var t := TextureRect.new()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.texture = tex[name_]
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	var sz: Vector2 = t.texture.get_size()
	t.size = Vector2(w, w * sz.y / sz.x)
	t.position = pos
	parent.add_child(t)
	return t


func lab(parent: Node, txt: String, r: Rect2, size_: int, col: Color, align := HORIZONTAL_ALIGNMENT_CENTER, outline := false) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.text = txt
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size_)
	l.add_theme_color_override("font_color", col)
	if outline:
		l.add_theme_color_override("font_outline_color", Color(0.25, 0.14, 0.03, 0.95))
		l.add_theme_constant_override("outline_size", 9)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.custom_minimum_size = r.size
	l.size = r.size
	l.clip_text = true
	if txt.length() * size_ * 0.55 > r.size.x:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.clip_text = false
	parent.add_child(l)
	l.position = r.position
	l.size = r.size
	return l


func gold_button(parent: Node, r: Rect2, txt_tex: String, txt: String, cb: Callable) -> Control:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = r.position
	holder.size = r.size
	holder.pivot_offset = r.size / 2.0
	parent.add_child(holder)
	var b := spr(holder, "m_menu_bottone_oro_normale", Vector2.ZERO, r.size.x)
	b.size = r.size
	b.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	# riflesso luminoso che scorre sul bottone
	var sh := ColorRect.new()
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sh.color = Color(1, 1, 1, 0.38)
	sh.size = Vector2(26, r.size.y * 1.8)
	sh.rotation = 0.5
	sh.position = Vector2(-60, -r.size.y * 0.4)
	b.add_child(sh)
	var tw := sh.create_tween().set_loops()
	tw.tween_interval(randf_range(0.5, 2.5))
	tw.tween_property(sh, "position:x", r.size.x + 40, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): sh.position.x = -60)
	tw.tween_interval(2.4)
	if txt_tex != "":
		var t := spr(holder, txt_tex, Vector2.ZERO, r.size.x * 0.78)
		t.position = Vector2((r.size.x - t.size.x) / 2.0, (r.size.y - t.size.y) / 2.0 - 2)
	else:
		lab(holder, txt, Rect2(0, -2, r.size.x, r.size.y), clampi(int(r.size.x * 0.9 / (txt.length() * 0.55)), 12, 24), Color(0.2, 0.12, 0.02))
	taps.append({"rect": r, "cb": cb, "node": holder})
	return holder


# ------------------------------------------------------------------ sfondo e fuoco
func _build_background() -> void:
	sun_world = Node2D.new()
	sun_world.position = Vector2(205.5, 445.5)
	add_child(sun_world)
	var bg := Sprite2D.new()
	bg.texture = tex["m_sfondo_menu"]
	bg.scale = Vector2(891.0 / 2640.0, 891.0 / 2640.0)
	sun_world.add_child(bg)
	# braci dal vulcano (cratere): sopra il disegno
	var crater := Vector2(-8, -57)
	glow = Sprite2D.new()
	glow.texture = dot
	glow.position = crater
	glow.scale = Vector2(1.5, 0.9)
	glow.modulate = Color(1.0, 0.5, 0.12, 0.5)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add
	sun_world.add_child(glow)
	var embers := CPUParticles2D.new()
	embers.position = crater
	embers.amount = 38
	embers.lifetime = 2.6
	embers.texture = dot
	embers.material = add
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(12, 3)
	embers.direction = Vector2(0.15, -1)
	embers.spread = 28.0
	embers.gravity = Vector2(6, -14)
	embers.initial_velocity_min = 18.0
	embers.initial_velocity_max = 52.0
	embers.scale_amount_min = 0.05
	embers.scale_amount_max = 0.11
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 0.95, 0.5, 1), Color(1, 0.5, 0.1, 0.9), Color(0.9, 0.15, 0.05, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	embers.color_ramp = g
	sun_world.add_child(embers)
	# scoppi di scintille (il fuoco che scoppietta)
	bursts = CPUParticles2D.new()
	bursts.position = crater
	bursts.amount = 16
	bursts.lifetime = 0.9
	bursts.one_shot = true
	bursts.emitting = false
	bursts.explosiveness = 1.0
	bursts.texture = dot
	bursts.material = add
	bursts.direction = Vector2(0, -1)
	bursts.spread = 60.0
	bursts.gravity = Vector2(0, 160)
	bursts.initial_velocity_min = 70.0
	bursts.initial_velocity_max = 150.0
	bursts.scale_amount_min = 0.03
	bursts.scale_amount_max = 0.07
	var g2 := Gradient.new()
	g2.colors = PackedColorArray([Color(1, 1, 0.8, 1), Color(1, 0.65, 0.15, 1), Color(1, 0.3, 0.05, 0.0)])
	g2.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	bursts.color_ramp = g2
	sun_world.add_child(bursts)
	# foglie portate dal vento
	var leaves := CPUParticles2D.new()
	leaves.position = Vector2(-230, 0)
	leaves.amount = 9
	leaves.lifetime = 7.0
	leaves.texture = tex["eff_foglia_a"]
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(4, 420)
	leaves.direction = Vector2(1, 0.12)
	leaves.spread = 14.0
	leaves.gravity = Vector2(0, 6)
	leaves.initial_velocity_min = 70.0
	leaves.initial_velocity_max = 120.0
	leaves.angular_velocity_min = -160.0
	leaves.angular_velocity_max = 160.0
	leaves.scale_amount_min = 0.12
	leaves.scale_amount_max = 0.22
	sun_world.add_child(leaves)
	# lento respiro dello sfondo
	var tw := sun_world.create_tween().set_loops()
	tw.tween_property(sun_world, "scale", Vector2(1.035, 1.035), 9.0).set_trans(Tween.TRANS_SINE)
	tw.tween_property(sun_world, "scale", Vector2(1.0, 1.0), 9.0).set_trans(Tween.TRANS_SINE)


func make_sparkles(parent: Node, area: Rect2, n: int) -> void:
	for i in n:
		var s := Sprite2D.new()
		s.texture = tex["eff_scintilla"]
		var base := 0.14 + randf() * 0.12
		s.scale = Vector2.ZERO
		s.position = area.position + Vector2(randf() * area.size.x, randf() * area.size.y)
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		s.material = add
		parent.add_child(s)
		var tw := s.create_tween().set_loops()
		tw.tween_interval(randf() * 3.0)
		tw.tween_property(s, "scale", Vector2(base, base), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(s, "rotation", 0.8, 0.9)
		tw.tween_property(s, "scale", Vector2.ZERO, 0.45)
		tw.tween_callback(func():
			s.position = area.position + Vector2(randf() * area.size.x, randf() * area.size.y)
			s.rotation = 0.0)
		tw.tween_interval(randf() * 2.0 + 0.5)


# ------------------------------------------------------------------ navigazione
func go(name_: String, instant := false) -> void:
	if busy:
		return
	cur = name_
	taps.clear()
	for k in screens.keys():
		screens[k].visible = false
		for c in screens[k].get_children():
			c.queue_free()
	var s: Control = screens[name_]
	s.visible = true
	match name_:
		"home":
			build_home(s)
		"worlds":
			build_worlds(s)
		"levels":
			build_levels(s)
		"settings":
			build_settings(s)
		"stub":
			build_stub(s)
	if not instant:
		s.modulate.a = 0.0
		s.position.y = 18
		var tw := s.create_tween().set_parallel(true)
		tw.tween_property(s, "modulate:a", 1.0, 0.22)
		tw.tween_property(s, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _to(name_: String) -> void:
	play("tap")
	go(name_)


func _stub(name_: String) -> void:
	play("tap")
	stub_name = name_
	stub_tab = 0
	go("stub")


func say(txt: String) -> void:
	toast.text = txt
	toast.modulate.a = 1.0
	var tw := toast.create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(toast, "modulate:a", 0.0, 0.4)


func start_level(id: String) -> void:
	busy = true
	Engine.set_meta("level", id)
	var tw := fader.create_tween()
	tw.tween_property(fader, "modulate:a", 1.0, 0.35)
	tw.tween_callback(func(): get_tree().change_scene_to_file("res://main.tscn"))


func stars_of(id: String) -> int:
	return int(save.get_value("stars", id, 0))


func total_stars() -> int:
	var n := 0
	for l in data.levels:
		n += stars_of(l.id)
	return n


func world_open(w: int) -> bool:
	return w == 1


# ------------------------------------------------------------------ schermate
func build_home(s: Control) -> void:
	var logo := spr(s, "m_logo_titolo", Vector2(15, 52), 381)
	logo.pivot_offset = logo.size / 2.0
	var tw := logo.create_tween().set_loops()
	tw.tween_property(logo, "scale", Vector2(1.025, 1.025), 2.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(logo, "scale", Vector2(1.0, 1.0), 2.2).set_trans(Tween.TRANS_SINE)
	make_sparkles(s, Rect2(35, 60, 340, 80), 9)
	lab(s, "Meteo e strategia a turni", Rect2(20, 140, 371, 26), 17, Color(1, 0.96, 0.8), HORIZONTAL_ALIGNMENT_CENTER, true)
	var st := total_stars()
	gold_button(s, Rect2(55, 556, 301, 66), "m_menu_t_gioca", "", _to.bind("worlds"))
	gold_button(s, Rect2(55, 636, 146, 50), "", "Partita libera", _stub.bind("free"))
	gold_button(s, Rect2(210, 636, 146, 50), "", "Sfide", _stub.bind("challenges"))
	gold_button(s, Rect2(55, 696, 146, 50), "", "Negozio", _stub.bind("shop"))
	gold_button(s, Rect2(210, 696, 146, 50), "", "Collezione", _stub.bind("collection"))
	gold_button(s, Rect2(55, 756, 301, 50), "", "Impostazioni", _to.bind("settings"))
	s.add_child(star_poly(Vector2(32, 830), 13, true))
	lab(s, "%d" % st, Rect2(50, 814, 100, 32), 22, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_LEFT, true)
	lab(s, VERSION, Rect2(20, 852, 371, 24), 13, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_CENTER, true)
	make_sparkles(s, Rect2(60, 560, 290, 250), 7)


func star_poly(center: Vector2, r: float, on: bool) -> Polygon2D:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + i * PI / 5.0
		var rr := r if i % 2 == 0 else r * 0.45
		pts.append(center + Vector2(cos(a), sin(a)) * rr)
	var p := Polygon2D.new()
	p.polygon = pts
	p.color = Color(1.0, 0.85, 0.25) if on else Color(0.25, 0.32, 0.38, 0.8)
	return p


func stars_row(parent: Node, center_x: float, y: float, n: int, total: int, r: float) -> void:
	var gap := r * 2.4
	var x0 := center_x - gap * (total - 1) / 2.0
	for i in total:
		parent.add_child(star_poly(Vector2(x0 + i * gap, y), r, i < n))


func header(s: Control, title: String, sub: String, back: String) -> void:
	var panel := spr(s, "m_menu_pannello", Vector2(6, 60), 399)
	panel.size = Vector2(399, 790)
	lab(s, title, Rect2(20, 78, 371, 40), 30, Color(1, 0.93, 0.55), HORIZONTAL_ALIGNMENT_CENTER, true)
	if sub != "":
		lab(s, sub, Rect2(30, 114, 351, 24), 15, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_CENTER, true)
	var bk := gold_button(s, Rect2(110, 808, 191, 46), "", "Indietro", _to.bind(back))
	bk.scale = Vector2(1, 1)


func build_worlds(s: Control) -> void:
	header(s, "Mondi", "%d stelle raccolte · scegli dove giocare" % total_stars(), "home")
	list_clip = Rect2(30, 150, 351, 640)
	var clip := Control.new()
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.position = list_clip.position
	clip.size = list_clip.size
	clip.clip_contents = true
	s.add_child(clip)
	world_list = Control.new()
	world_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(world_list)
	var y := 0.0
	for w in data.worlds:
		var open := world_open(int(w.id))
		var row := spr(world_list, "m_menu_sezione_aperta" if open else "m_menu_sezione", Vector2(0, y), 351)
		row.size = Vector2(351, 86)
		if not open:
			row.modulate = Color(0.8, 0.85, 0.9, 0.92)
		var acc := Color(w.accent)
		lab(world_list, "%d" % int(w.id), Rect2(12, y + 6, 40, 74), 34, acc, HORIZONTAL_ALIGNMENT_CENTER, true)
		lab(world_list, str(w.name), Rect2(58, y + 8, 235, 28), 19, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, true)
		lab(world_list, str(w.sub), Rect2(58, y + 36, 235, 40), 13, Color(1, 0.97, 0.85), HORIZONTAL_ALIGNMENT_LEFT, true)
		if open:
			lab(world_list, "Gioca", Rect2(290, y + 20, 55, 40), 16, Color(1, 0.95, 0.5), HORIZONTAL_ALIGNMENT_CENTER, true)
		else:
			lab(world_list, "%d stelle" % int(w.need), Rect2(286, y + 20, 62, 40), 13, Color(0.85, 0.9, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
		y += 96.0
	list_max = maxf(0.0, y - list_clip.size.y)
	list_off = 0.0
	world_list.position.y = 0.0


func world_tap(local_y: float) -> void:
	var idx := int(floor(local_y / 96.0))
	if idx < 0 or idx >= data.worlds.size():
		return
	var w = data.worlds[idx]
	play("tap")
	if world_open(int(w.id)):
		world_sel = int(w.id)
		go("levels")
	else:
		say("«%s»: serve finire il mondo prima e raccogliere %d stelle." % [str(w.name), int(w.need)])


func build_levels(s: Control) -> void:
	var w = data.worlds[world_sel - 1]
	header(s, str(w.name), str(w.sub), "worlds")
	list_clip = Rect2(30, 150, 351, 640)
	var clip := Control.new()
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.position = list_clip.position
	clip.size = list_clip.size
	clip.clip_contents = true
	s.add_child(clip)
	world_list = Control.new()
	world_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(world_list)
	lv_hits.clear()
	var lv := []
	for l in data.levels:
		if int(l.world) == world_sel:
			lv.append(l)
	var step := 112.0
	var top := 170.0
	var total := top + lv.size() * step + 40.0
	# posizioni: dal basso (livello 1) verso l'alto, a zig-zag
	var pos := []
	for i in lv.size():
		var px := 175.0 + sin(i * 1.15) * 105.0
		var py := total - 70.0 - i * step
		pos.append(Vector2(px, py))
	# sentiero
	var path := Line2D.new()
	path.width = 9.0
	path.default_color = Color(1, 1, 1, 0.35)
	path.joint_mode = Line2D.LINE_JOINT_ROUND
	path.begin_cap_mode = Line2D.LINE_CAP_ROUND
	path.end_cap_mode = Line2D.LINE_CAP_ROUND
	path.antialiased = true
	for i in lv.size():
		var p: Vector2 = pos[i]
		if i > 0:
			var q: Vector2 = pos[i - 1]
			var mid := (p + q) / 2.0 + Vector2(sin(i * 2.3) * 26.0, 0)
			for k in range(1, 8):
				var t := k / 8.0
				path.add_point(q.lerp(mid, t) if t < 0.5 else mid.lerp(p, t))
		path.add_point(p)
	world_list.add_child(path)
	lab(world_list, str(w.story), Rect2(10, 6, 331, 130), 14, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
	for i in lv.size():
		var l = lv[i]
		var p: Vector2 = pos[i]
		var id := str(l.id)
		var playable := PLAYABLE.has(id)
		var st := stars_of(id)
		var boss := i == lv.size() - 1
		var m := "m_medaglia_boss" if boss else "m_medaglia_grigia"
		if st >= 3:
			m = "m_medaglia_oro"
		elif playable and not boss:
			m = "m_medaglia_verde"
		var med := spr(world_list, m, p - Vector2(38, 38), 76)
		med.pivot_offset = med.size / 2.0
		lab(world_list, str(int(l.n)), Rect2(p.x - 38, p.y - 36, 76, 66), 28, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
		var side := 1.0 if p.x < 175.0 else -1.0
		var nx := p.x + 46.0 if side > 0 else p.x - 46.0 - 130.0
		lab(world_list, str(l.name), Rect2(nx, p.y - 22, 130, 44), 13, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT if side > 0 else HORIZONTAL_ALIGNMENT_RIGHT, true)
		if playable:
			stars_row(world_list, p.x, p.y + 50, st, 3, 7.0)
			var tw := med.create_tween().set_loops()
			tw.tween_property(med, "scale", Vector2(1.08, 1.08), 0.7).set_trans(Tween.TRANS_SINE)
			tw.tween_property(med, "scale", Vector2(1, 1), 0.7).set_trans(Tween.TRANS_SINE)
			make_sparkles(world_list, Rect2(p.x - 28, p.y - 30, 56, 56), 2)
		lv_hits.append({"rect": Rect2(p.x - 45, p.y - 45, 90, 95), "l": l})
	list_max = maxf(0.0, total - list_clip.size.y)
	list_off = -list_max
	world_list.position.y = list_off


func level_tap(l) -> void:
	play("tap")
	var id := str(l.id)
	if PLAYABLE.has(id):
		start_level(id)
	else:
		say("%s «%s»: arriva presto nella versione Godot." % [id, str(l.name)])


func build_stub(s: Control) -> void:
	var d = STUBS[stub_name]
	header(s, str(d.t), "", "home")
	var tabs: Array = d.tabs
	var tw_ := 351.0 / tabs.size()
	for i in tabs.size():
		var on := i == stub_tab
		var b := gold_button(s, Rect2(30 + i * tw_ + 2, 124, tw_ - 4, 40), "", str(tabs[i]), _tab.bind(i))
		b.get_child(0).modulate = Color(1, 1, 1) if on else Color(0.62, 0.68, 0.74)
	lab(s, str(d.n[stub_tab]), Rect2(40, 176, 331, 44), 15, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
	for i in 5:
		var r := spr(s, "m_menu_sezione", Vector2(30, 232 + i * 100), 351)
		r.size = Vector2(351, 86)
		r.modulate = Color(0.75, 0.82, 0.9, 0.55)
		lab(s, "Vuoto", Rect2(30, 232 + i * 100, 351, 86), 17, Color(1, 1, 1, 0.55), HORIZONTAL_ALIGNMENT_CENTER, true)
	lab(s, "Da popolare con la grafica di Muse.", Rect2(30, 735, 351, 26), 13, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_CENTER, true)


func _soon(what: String) -> void:
	play("tap")
	say("%s arriva presto nella versione Godot." % what)


func _tab(i: int) -> void:
	play("tap")
	stub_tab = i
	go("stub", true)


func build_settings(s: Control) -> void:
	header(s, "Impostazioni", "", "home")
	var snd := gold_button(s, Rect2(70, 190, 271, 60), "", "Suoni: sì" if not muted else "Suoni: no", func(): pass)
	taps.pop_back()
	taps.append({"rect": Rect2(70, 190, 271, 60), "cb": func():
		muted = not muted
		cfg.set_value("audio", "muted", muted)
		cfg.save("user://settings.cfg")
		if muted:
			music.stop()
		else:
			music.play()
			play("tap")
		go("settings", true), "node": snd})
	lab(s, "Effetti sonori e musica.", Rect2(40, 254, 331, 24), 14, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
	gold_button(s, Rect2(70, 296, 271, 52), "", "Come si gioca", _soon.bind("Come si gioca"))
	gold_button(s, Rect2(70, 360, 271, 52), "", "Salvataggio", _soon.bind("Il salvataggio con codice"))
	gold_button(s, Rect2(70, 424, 271, 52), "", "Segnala un problema", _soon.bind("La segnalazione"))
	lab(s, "Questa è la versione in Godot (3D) del gioco: la sto costruendo un livello alla volta. I progressi di questa versione si salvano a parte dal gioco normale.", Rect2(40, 520, 331, 140), 15, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
	lab(s, VERSION, Rect2(40, 740, 331, 24), 13, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_CENTER, true)


# ------------------------------------------------------------------ input
func _process(delta: float) -> void:
	t_all += delta
	fire_t -= delta
	if fire_t <= 0.0:
		fire_t = randf_range(0.35, 1.5)
		bursts.restart()
		bursts.emitting = true
	glow.modulate.a = 0.38 + 0.2 * sin(t_all * 7.0) + 0.1 * sin(t_all * 17.0) + (0.25 if fire_t > 1.2 else 0.0)
	glow.scale = Vector2(1.5 + 0.1 * sin(t_all * 5.0), 0.9 + 0.08 * sin(t_all * 8.0))
	Engine.max_fps = 60


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag:
		touch_seen = true
	if touch_seen and (ev is InputEventMouseButton or ev is InputEventMouseMotion):
		return
	if busy:
		return
	var down := false
	var up := false
	var mv := false
	var pos := Vector2.ZERO
	var rel := Vector2.ZERO
	if ev is InputEventScreenTouch:
		pos = ev.position
		down = ev.pressed
		up = not ev.pressed
	elif ev is InputEventScreenDrag:
		pos = ev.position
		rel = ev.relative
		mv = true
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		pos = ev.position
		down = ev.pressed
		up = not ev.pressed
	elif ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		pos = ev.position
		rel = ev.relative
		mv = true
	elif ev is InputEventMouseButton and (cur == "worlds" or cur == "levels"):
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			scroll_list(40.0)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			scroll_list(-40.0)
		return
	if down:
		if not music.playing and not muted:
			music.play()
		press_pos = pos
		dragging = false
		press_list = (cur == "worlds" or cur == "levels") and list_clip.has_point(pos)
	elif mv:
		if pos.distance_to(press_pos) > 12.0:
			dragging = true
		if dragging and press_list:
			scroll_list(rel.y)
	elif up:
		if dragging:
			dragging = false
			return
		on_tap(pos)


func scroll_list(dy: float) -> void:
	list_off = clampf(list_off + dy, -list_max, 0.0)
	if world_list != null:
		world_list.position.y = list_off


func on_tap(pos: Vector2) -> void:
	if cur == "worlds" and list_clip.has_point(pos):
		world_tap(pos.y - list_clip.position.y - list_off)
		return
	if cur == "levels" and list_clip.has_point(pos):
		var c := Vector2(pos.x - list_clip.position.x, pos.y - list_clip.position.y - list_off)
		for h in lv_hits:
			if (h.rect as Rect2).has_point(c):
				level_tap(h.l)
				return
		return
	for t in taps:
		if (t.rect as Rect2).has_point(pos):
			var n = t.node
			if n != null and is_instance_valid(n):
				var tw: Tween = n.create_tween()
				tw.tween_property(n, "scale", Vector2(0.94, 0.94), 0.06)
				tw.tween_property(n, "scale", Vector2(1, 1), 0.1)
			t.cb.call()
			return
