extends Control
## Menu di Isole al Vento in Godot: schermata iniziale, mondi, livelli, impostazioni.
## Grafica di Muse (sfondo, logo, bottoni, medaglie); luccichii, braci e fuoco generati dal codice.

const MART := ["m_sfondo_menu", "m_logo_titolo", "m_menu_bottone_oro_normale", "m_menu_bottone_oro_premuto", "m_menu_bottone_oro_disattivo", "m_menu_bottone_vetro_normale", "m_menu_t_gioca", "m_menu_t_impostazioni", "m_menu_sezione", "m_menu_sezione_aperta", "m_menu_pannello", "m_menu_pannello_piccolo", "m_menu_simbolo", "m_medaglia_oro", "m_medaglia_grigia", "m_medaglia_verde", "m_medaglia_boss", "eff_scintilla", "eff_foglia_a", "eff_foglia_b", "eff_fumo"]
const Sty := preload("res://sty.gd")
const PLAYABLE := ["1-1", "1-2", "1-3", "1-4", "1-5", "1-6", "1-7", "1-8", "1-9", "2-1", "2-2", "2-3", "2-4", "2-5", "2-6", "2-7", "2-8", "2-9", "3-1", "3-2", "3-3", "3-4", "3-5", "3-6", "3-7", "3-8", "3-9", "4-1", "4-2", "4-3", "4-4", "4-5", "4-6", "4-7", "4-8", "4-9", "5-1", "5-2", "5-3", "5-4", "5-5", "5-6", "5-7", "5-8", "5-9", "6-1", "6-2", "6-3", "6-4", "6-5", "6-6", "6-7", "6-8", "6-9", "6-10", "7-1", "7-2", "7-3", "7-4", "7-5", "7-6", "7-7", "7-8", "7-9", "7-10", "8-1", "8-2", "8-3", "8-4", "8-5", "8-6", "8-7", "8-8", "8-9", "8-10", "9-1", "9-2", "9-3", "9-4", "9-5", "9-6", "9-7", "9-8", "9-9", "10-1", "10-2", "10-3", "10-4", "10-5", "10-6", "10-7", "10-8", "10-9", "10-10"]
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
var list_vel := 0.0
var last_mv_ms := 0
var dragging := false
var touch_seen := false
var fire_t := 1.0
var bursts: CPUParticles2D
var glow: Sprite2D
var embers: CPUParticles2D
var leaves_p: CPUParticles2D
var bg_s: Sprite2D
var atm_s: Sprite2D
var smoke_s: Sprite2D
var bg_kind := -1
var bg_cache := {}
var atm_tw: Tween
const BGK := 891.0 / 2640.0
var sparks: Array = []
var t_all := 0.0
var busy := false
var lv_hits: Array = []
var hub_tab := "camp"
var style_name := "Classico"
var BLUE: Color
var GOLD: Color
var GOLDF: Color
var ST := {}
var tab_stub := {"sfida": "challenges", "arsenale": "shop", "imprese": "collection", "free": "free"}
var badges := {}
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
	TrEN.apply()
	if OS.has_feature("web"):
		var q = JavaScriptBridge.eval("new URLSearchParams(location.search).get('lvl') || ''")
		if q is String and q != "":
			Engine.set_meta("level", q)
			if q == "daily":
				var dd := Shared.daily_def(Shared.today())
				var qd = JavaScriptBridge.eval("new URLSearchParams(location.search).get('d') || ''")
				if qd is String and qd != "":
					dd = Shared.daily_def(qd)
				Engine.set_meta("level_def", dd)
			get_tree().change_scene_to_file.call_deferred("res://main.tscn")
			return
	font = load("res://font/fredoka.ttf")
	font.fallbacks = [load("res://font/simboli.ttf")]
	for n in MART:
		tex[n] = load("res://art/%s.webp" % n) if ResourceLoader.exists("res://art/%s.webp" % n) else null
	var f := FileAccess.open("res://data/campagna.json", FileAccess.READ)
	data = JSON.parse_string(f.get_as_text())
	save.load("user://save.cfg")
	var sf := FileAccess.open("res://data/storia.json", FileAccess.READ)
	story = JSON.parse_string(sf.get_as_text())
	cfg.load("user://settings.cfg")
	muted = cfg.get_value("audio", "muted", false)
	apply_style(str(cfg.get_value("ui", "style", "Classico")))
	size = Vector2(411, 891)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_make_dot()
	_make_audio()
	_build_background()
	for s in ["home", "worlds", "levels", "settings", "stub", "hub"]:
		var c := Control.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.size = Vector2(411, 891)
		c.visible = false
		add_child(c)
		screens[s] = c
	var fr := TextureRect.new()
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fr.texture = load("res://art/menu/cornice_leggera.webp")
	fr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fr.stretch_mode = TextureRect.STRETCH_SCALE
	fr.size = Vector2(411, 891)
	add_child(fr)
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
	ad_box = Control.new()
	ad_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ad_box)
	Ads.banner(ad_box)
	fader = ColorRect.new()
	fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fader.color = Color(0.03, 0.08, 0.1, 1)
	fader.size = Vector2(411, 891)
	add_child(fader)
	if Engine.has_meta("menu_to"):
		Engine.remove_meta("menu_to")
		hub_tab = "camp"
		go("hub", true)
		story_pending.call_deferred()
	else:
		go("home", true)
	Shared.notif_schedule(save)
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
	l.add_theme_font_size_override("font_size", int(round(size_ * (1.12 if bool(cfg.get_value("ui", "big", false)) else 1.0))))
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
	var b: Control
	if Sty.classic():
		b = spr(holder, "m_menu_bottone_oro_normale", Vector2.ZERO, r.size.x)
		b.size = r.size
	else:
		b = Sty.panel(holder, Rect2(Vector2.ZERO, r.size), GOLDF, GOLD, int(r.size.y * 0.32), 3)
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
		lab(holder, txt, Rect2(0, -2, r.size.x, r.size.y), clampi(int(r.size.x * 0.9 / (txt.length() * 0.55)), 12, 24), Color(0.2, 0.12, 0.02) if Sty.classic() else ST.seltxt)
	taps.append({"rect": r, "cb": cb, "node": holder})
	return holder


# ------------------------------------------------------------------ sfondo e fuoco
func _build_background() -> void:
	sun_world = Node2D.new()
	sun_world.position = Vector2(205.5, 445.5)
	add_child(sun_world)
	var bg := Sprite2D.new()
	bg_s = bg
	bg.scale = Vector2(BGK, BGK)
	sun_world.add_child(bg)
	atm_s = Sprite2D.new()
	atm_s.scale = Vector2(BGK, BGK)
	sun_world.add_child(atm_s)
	smoke_s = Sprite2D.new()
	smoke_s.scale = Vector2(BGK, BGK)
	sun_world.add_child(smoke_s)
	# braci dal vulcano (cratere): sopra il disegno
	var crater := Vector2.ZERO
	glow = Sprite2D.new()
	glow.texture = dot
	glow.position = crater
	glow.scale = Vector2(1.5, 0.9)
	glow.modulate = Color(1.0, 0.5, 0.12, 0.5)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add
	sun_world.add_child(glow)
	embers = CPUParticles2D.new()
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
	leaves_p = leaves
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
func loadbg(n: String) -> Texture2D:
	if not bg_cache.has(n):
		if bg_cache.size() > 6:
			bg_cache.clear()
		bg_cache[n] = load("res://art/menu/%s.webp" % n)
	return bg_cache[n]


func set_bg(kind: int) -> void:
	if kind == bg_kind:
		return
	bg_kind = kind
	if kind == 0:
		bg_s.texture = loadbg("sfondo_iniziale")
		atm_s.texture = loadbg("sfondo_iniziale_nuvole")
		smoke_s.texture = loadbg("sfondo_iniziale_fumo")
	else:
		bg_s.texture = loadbg("sfondo_mondo%d" % kind)
		atm_s.texture = loadbg("sfondo_mondo%d_atmosfera" % kind)
		smoke_s.texture = null
	var crater_ok := kind == 0 or kind == 3 or kind == 9
	var cp := Vector2((748.0 - 618.0) * BGK, (1355.0 - 1320.0) * BGK)
	if kind == 9:
		cp = Vector2((740.0 - 618.0) * BGK, (1340.0 - 1320.0) * BGK)
	glow.position = cp
	embers.position = cp
	bursts.position = cp
	glow.visible = crater_ok
	embers.emitting = crater_ok
	embers.visible = crater_ok
	bursts.visible = crater_ok
	leaves_p.emitting = kind == 0
	leaves_p.visible = kind == 0
	if atm_tw:
		atm_tw.kill()
	atm_s.position = Vector2.ZERO
	atm_s.modulate.a = 1.0
	atm_tw = atm_s.create_tween().set_loops()
	var amp := 26.0 if kind == 0 else 14.0
	atm_tw.tween_property(atm_s, "position:x", amp, 11.0).set_trans(Tween.TRANS_SINE)
	atm_tw.parallel().tween_property(atm_s, "modulate:a", 0.82, 11.0).set_trans(Tween.TRANS_SINE)
	atm_tw.tween_property(atm_s, "position:x", -amp, 11.0).set_trans(Tween.TRANS_SINE)
	atm_tw.parallel().tween_property(atm_s, "modulate:a", 1.0, 11.0).set_trans(Tween.TRANS_SINE)


func go(name_: String, instant := false) -> void:
	if busy:
		return
	cur = name_
	if name_ != "settings":
		set_mode = 0
	set_bg(world_sel if name_ == "hub" else 0)
	taps.clear()
	for k in screens.keys():
		screens[k].visible = false
		for c in screens[k].get_children():
			c.queue_free()
	var s: Control = screens[name_]
	s.visible = true
	# con la striscia pubblicitaria le schermate si restringono un po': niente finisce mai sotto l'annuncio
	var ads: bool = ads_on() and name_ in ["hub", "levels"]
	ad_box.visible = ads
	ui_k = (891.0 - Ads.BANNER_H) / 891.0 if ads else 1.0
	s.scale = Vector2(ui_k, ui_k)
	s.position.x = 411.0 * (1.0 - ui_k) / 2.0
	match name_:
		"home":
			build_home(s)
		"worlds":
			build_worlds(s)
		"levels":
			build_hub(s)
		"settings":
			build_settings(s)
		"stub":
			build_stub(s)
		"hub":
			build_hub(s)
			if hub_tab == "camp":
				world_story_check.call_deferred()
	if not instant:
		s.modulate.a = 0.0
		s.position.y = 18
		var tw := s.create_tween().set_parallel(true)
		tw.tween_property(s, "modulate:a", 1.0, 0.22)
		tw.tween_property(s, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


var ad_box: Control
var ui_k := 1.0


func ads_on() -> bool:
	return bool(cfg.get_value("ads", "test", true))


func _toggle_ads() -> void:
	play("tap")
	cfg.set_value("ads", "test", not ads_on())
	cfg.save("user://settings.cfg")
	go("settings", true)


# perle in più: tre video al giorno
func _free_pearls() -> void:
	play("tap")
	var n := Ads.DAY_PEARLS - Ads.used_today(save, "pearl")
	if n <= 0:
		say("Per oggi hai finito i video: torna domani.")
		return
	Ads.ask(self, "Perle gratis", "Guarda un breve video e ricevi %d perle. Oggi ne restano %d." % [Ads.PEARLS, n], "Guarda: +%d perle" % Ads.PEARLS, func():
		Ads.video(self, "Premio: %d perle" % Ads.PEARLS, func():
			save.load("user://save.cfg")
			Ads.use_today(save, "pearl")
			save.set_value("wallet", "pearls", int(save.get_value("wallet", "pearls", 0)) + Ads.PEARLS)
			save.save("user://save.cfg")
			play("tap")
			go("hub", true)
			say("+%d perle!" % Ads.PEARLS)))


# un forziere al giorno si apre subito con un video
func _chest_video(i: int) -> void:
	play("tap")
	Ads.video(self, "Premio: il forziere si apre subito", func():
		save.load("user://save.cfg")
		Ads.use_today(save, "chest")
		save.save("user://save.cfg")
		_open_chest(i, false))


# stendardi (solo aspetto): si comprano con le perle oppure con tre video
func _skin_video(id: String) -> void:
	play("tap")
	var n := int(save.get_value("ads", "skin_" + id, 0)) + 1
	Ads.video(self, "Stendardo: video %d di %d" % [n, Ads.SKIN_VIDEOS], func():
		save.load("user://save.cfg")
		save.set_value("ads", "skin_" + id, n)
		if n >= Ads.SKIN_VIDEOS:
			save.set_value("skin", "own_" + id, true)
			save.set_value("skin", "cur", id)
		save.save("user://save.cfg")
		keep_off = list_off
		go("hub", true)
		say("Stendardo sbloccato!" if n >= Ads.SKIN_VIDEOS else "Ancora %d video per lo stendardo." % (Ads.SKIN_VIDEOS - n)))


func _to(name_: String) -> void:
	play("tap")
	go(name_)


func _hub(tab: String) -> void:
	play("tap")
	hub_tab = tab
	stub_tab = 0
	go("hub")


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


func unlock_all() -> bool:
	return bool(cfg.get_value("dev", "unlock_pw", false))


func world_open(w: int) -> bool:
	if w <= 1 or unlock_all():
		return w <= 10
	var last = null
	for l in data.levels:
		if int(l.world) == w - 1 and (last == null or int(l.n) > int(last.n)):
			last = l
	# basta il boss: i livelli aggiunti dopo di lui sono in più, non richiudono i mondi già aperti
	var ok: bool = last != null and stars_of(str(last.id)) >= 1
	for l in data.levels:
		if not ok and int(l.world) == w - 1 and int(l.n) >= 7 and stars_of(str(l.id)) >= 1 and is_boss_level(str(l.id)):
			ok = true
	return w <= 10 and ok and total_stars() >= int(data.worlds[w - 1].need)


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
	var nl := next_level_info()
	var gb := gold_button(s, Rect2(45, 618, 321, 82), "", "", _hub.bind("camp"))
	lab(gb, "Gioca", Rect2(0, 4, 321, 46), 33, Color(0.2, 0.12, 0.02))
	lab(gb, nl, Rect2(8, 45, 305, 26), 15, Color(0.36, 0.22, 0.04))
	var gtw := gb.create_tween().set_loops()
	gtw.tween_property(gb, "scale", Vector2(1.03, 1.03), 0.9).set_trans(Tween.TRANS_SINE)
	gtw.tween_property(gb, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE)
	# regalo pronto: scorciatoia che dondola
	var gn := sfida_badge_n()
	if gn > 0:
		var gi := tex_at(s, ico("res://art/premi/regalo.webp"), Rect2(318, 520, 74, 74))
		gi.pivot_offset = Vector2(37, 60)
		var gt := gi.create_tween().set_loops()
		gt.tween_interval(1.4)
		for a in [0.14, -0.14, 0.1, -0.08, 0.0]:
			gt.tween_property(gi, "rotation", a, 0.09)
		badge(s, Vector2(384, 528), gn)
		lab(s, "Premi pronti", Rect2(300, 590, 110, 20), 13, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
		taps.append({"rect": Rect2(306, 512, 98, 98), "cb": _hub.bind("sfida"), "node": null})
	gold_button(s, Rect2(55, 712, 301, 50), "", "Partita libera", _hub.bind("free"))
	gold_button(s, Rect2(55, 772, 301, 48), "", "Impostazioni", _to.bind("settings"))
	s.add_child(star_poly(Vector2(150, 843), 12, true))
	lab(s, "%d" % st, Rect2(166, 827, 50, 32), 20, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_LEFT, true)
	tex_at(s, ico("res://art/premi/perla.webp"), Rect2(222, 832, 23, 23))
	lab(s, str(int(save.get_value("wallet", "pearls", 0))), Rect2(249, 827, 80, 32), 20, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, true)
	lab(s, VERSION, Rect2(20, 862, 371, 22), 12, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_CENTER, true)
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
	if Sty.classic():
		var panel := spr(s, "m_menu_pannello", Vector2(6, 60), 399)
		panel.size = Vector2(399, 790)
	else:
		ui_panel(s, Rect2(10, 64, 391, 784), BLUE, GOLD, 24, 3)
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
		var k0 := "w%d" % int(w.id)
		if not bool(save.get_value("story", k0, false)):
			save.set_value("story", k0, true)
			save.save("user://save.cfg")
			story_show([{"tag": "Mondo %d" % int(w.id), "title": str(w.name), "text": str(w.story), "boss": "", "art": "storia_mondo_%d" % int(w.id), "btn": "Avanti"}], func(): go("levels"))
			return
		go("levels")
	else:
		say("«%s»: serve finire il mondo prima e raccogliere %d stelle." % [str(w.name), int(w.need)])


func ui_panel(parent: Node, r: Rect2, fill: Color, border: Color, radius := 16, bw := 4) -> Panel:
	return Sty.panel(parent, r, fill, border, radius, bw)


func apply_style(n: String) -> void:
	style_name = n
	Sty.set_style(n)
	ST = Sty.ST
	BLUE = ST.blue
	GOLD = ST.gold
	GOLDF = ST.goldf


func circle_poly(center: Vector2, r: float, col: Color) -> Polygon2D:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	var p := Polygon2D.new()
	p.polygon = pts
	p.color = col
	return p


func tab_icon(parent: Node, kind: String, c: Vector2, col: Color) -> void:
	var line := func(pts: Array, w := 3.0, closed := false):
		var l := Line2D.new()
		for p in pts:
			l.add_point(c + p)
		if closed:
			l.closed = true
		l.width = w
		l.default_color = col
		l.joint_mode = Line2D.LINE_JOINT_ROUND
		l.begin_cap_mode = Line2D.LINE_CAP_ROUND
		l.end_cap_mode = Line2D.LINE_CAP_ROUND
		l.antialiased = true
		parent.add_child(l)
	match kind:
		"camp":
			line.call([Vector2(-8, 12), Vector2(-8, -12)])
			line.call([Vector2(-8, -12), Vector2(10, -7), Vector2(-8, -1)], 3.0, false)
		"sfida":
			line.call([Vector2(-11, -8), Vector2(11, -8), Vector2(11, 11), Vector2(-11, 11)], 3.0, true)
			line.call([Vector2(-11, -1), Vector2(11, -1)])
			line.call([Vector2(-5, -12), Vector2(-5, -6)])
			line.call([Vector2(5, -12), Vector2(5, -6)])
		"arsenale":
			line.call([Vector2(-10, -10), Vector2(10, -10), Vector2(10, 2), Vector2(0, 12), Vector2(-10, 2)], 3.0, true)
		"imprese":
			line.call([Vector2(-8, -11), Vector2(8, -11), Vector2(7, 0), Vector2(0, 5), Vector2(-7, 0)], 3.0, true)
			line.call([Vector2(0, 5), Vector2(0, 11)])
			line.call([Vector2(-6, 12), Vector2(6, 12)])
			line.call([Vector2(-8, -8), Vector2(-12, -8), Vector2(-9, -1)], 2.5)
			line.call([Vector2(8, -8), Vector2(12, -8), Vector2(9, -1)], 2.5)


func badge(parent: Node, c: Vector2, n: int) -> void:
	parent.add_child(circle_poly(c, 11.0, Color(1, 1, 1)))
	parent.add_child(circle_poly(c, 9.0, Color(0.9, 0.2, 0.22)))
	lab(parent, str(n), Rect2(c.x - 11, c.y - 11, 22, 22), 14, Color(1, 1, 1))


func pill(parent: Node, r: Rect2, txt: String, on: bool, size_: int, cb: Callable) -> void:
	var p := ui_panel(parent, r, GOLDF if on else ST.poff, GOLD, int(r.size.y / 2.0), 3)
	lab(parent, txt, Rect2(r.position.x, r.position.y - 1, r.size.x, r.size.y), size_, ST.seltxt if on else Color(1, 1, 1))
	taps.append({"rect": r, "cb": cb, "node": null})


func hub_title() -> String:
	match hub_tab:
		"camp":
			return "Campagna"
		"sfida":
			return "Sfida"
		"arsenale":
			return "Arsenale"
		"imprese":
			return "Imprese"
	return "Partita libera"


# prossimo livello da giocare, per il pulsante «Gioca»
func next_level_info() -> String:
	for l in data.levels:
		var id := str(l.id)
		if stars_of(id) < 1 and PLAYABLE.has(id) and level_unlocked(id):
			return "%s · %s" % [id, str(l.name)]
	return "Campagna completata!"


func sfida_badge_n() -> int:
	var sb := Shared.chest_ready_n(save)
	if str(save.get_value("daily", "gift", "")) != Shared.today() and (stars_of("1-4") >= 1 or unlock_all()):
		sb += 1
	return sb + Shared.dm_ready_n(save)


# ---- forzieri di stelle: tre traguardi per ogni mondo
const SCH := ["legno", "argento", "oro"]


func world_stars(wid: int) -> Vector2i:
	var g := 0
	var n := 0
	for l in data.levels:
		if int(l.world) == wid:
			g += stars_of(str(l.id))
			n += 3
	return Vector2i(g, n)


func star_goal(mx: int, i: int) -> int:
	return mx if i == 2 else int(round(mx * (i + 1) / 3.0))


# 0 = da raggiungere, 1 = pronto, 2 = già preso
func star_chest_state(wid: int, i: int) -> int:
	if bool(save.get_value("wst", "%d_%d" % [wid, i], false)):
		return 2
	var ws := world_stars(wid)
	return 1 if ws.x >= star_goal(ws.y, i) else 0


func star_chests_n() -> int:
	var n := 0
	for w in data.worlds:
		for i in 3:
			if star_chest_state(int(w.id), i) == 1:
				n += 1
	return n


func _claim_star_chest(wid: int, i: int) -> void:
	var st := star_chest_state(wid, i)
	var ws := world_stars(wid)
	if st == 0:
		say("Servono %d stelle in questo mondo: ne hai %d." % [star_goal(ws.y, i), ws.x])
		return
	if st == 2:
		say("Premio già ritirato.")
		return
	play("tap")
	save.set_value("wst", "%d_%d" % [wid, i], true)
	var p: int = [30, 60, 120][i] + wid * [2, 4, 8][i]
	save.set_value("wallet", "pearls", int(save.get_value("wallet", "pearls", 0)) + p)
	var items := [["perla", p, "Perle"]]
	for k in i:
		var ak: String = Shared.AIDS[(wid + i + k) % 3]
		save.set_value("boost", ak, Shared.boost_get(save, ak) + 1)
		items.append(["aiuto_" + ak, 1, Shared.AIDN[ak]])
	save.save("user://save.cfg")
	keep_off = list_off
	Premio.apri(self, "forziere_" + SCH[i], "Premio stelle!", items, func(): go("hub", true))


func build_hub(s: Control) -> void:
	# barra in alto
	var bk := ui_panel(s, Rect2(14, 42, 44, 44), ST.back, GOLD, 12, 3)
	var ar := Line2D.new()
	ar.points = PackedVector2Array([Vector2(39, 52), Vector2(29, 64), Vector2(39, 76)])
	ar.width = 4
	ar.default_color = Color(1, 1, 1)
	ar.joint_mode = Line2D.LINE_JOINT_ROUND
	ar.begin_cap_mode = Line2D.LINE_CAP_ROUND
	ar.end_cap_mode = Line2D.LINE_CAP_ROUND
	s.add_child(ar)
	taps.append({"rect": Rect2(14, 42, 44, 44), "cb": _to.bind("home"), "node": null})
	lab(s, hub_title(), Rect2(66, 42, 150, 44), 28, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, false).add_theme_color_override("font_shadow_color", Color(0, 0.1, 0.2, 0.7))
	ui_panel(s, Rect2(214, 46, 88, 36), BLUE, GOLD, 12, 3)
	s.add_child(star_poly(Vector2(236, 64), 11, true))
	lab(s, str(total_stars()), Rect2(250, 46, 48, 36), 20, GOLDF, HORIZONTAL_ALIGNMENT_LEFT)
	ui_panel(s, Rect2(310, 46, 88, 36), BLUE, GOLD, 12, 3)
	tex_at(s, ico("res://art/premi/perla.webp"), Rect2(320, 52, 24, 24))
	lab(s, str(int(save.get_value("wallet", "pearls", 0))), Rect2(346, 46, 48, 36), 20, GOLDF, HORIZONTAL_ALIGNMENT_LEFT)
	if ads_on() and Ads.used_today(save, "pearl") < Ads.DAY_PEARLS:
		s.add_child(circle_poly(Vector2(398, 46), 11, Color(0.15, 0.45, 0.12)))
		s.add_child(circle_poly(Vector2(398, 46), 9, Color(0.4, 0.8, 0.3)))
		lab(s, "+", Rect2(388, 33, 20, 24), 19, Color(1, 1, 1))
	if ads_on():
		taps.append({"rect": Rect2(306, 32, 105, 56), "cb": _free_pearls, "node": null})
	var line := ColorRect.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.color = ST.line
	line.position = Vector2(20, 94)
	line.size = Vector2(371, 3)
	s.add_child(line)
	if hub_tab == "camp":
		build_camp(s)
	elif hub_tab == "arsenale":
		build_arsenal(s)
	elif hub_tab == "sfida":
		build_daily(s)
	elif hub_tab == "imprese":
		build_ach(s)
	else:
		build_hub_stub(s)
	# barra in basso
	if hub_tab != "free":
		ui_panel(s, Rect2(8, 806, 395, 76), ST.bar, GOLD, 20, 3)
		var names := ["camp", "sfida", "arsenale", "imprese"]
		var labels := ["Campagna", "Sfida", "Arsenale", "Imprese"]
		for i in 4:
			var r := Rect2(14 + i * 97.0, 812, 92, 64)
			var on: bool = names[i] == hub_tab
			ui_panel(s, r, GOLDF if on else ST.toff, GOLD, 14, 3)
			var col: Color = ST.seltxt if on else Color(1, 1, 1)
			tab_icon(s, names[i], Vector2(r.position.x + 46, r.position.y + 22), col)
			lab(s, labels[i], Rect2(r.position.x, r.position.y + 38, 92, 22), 15, col)
			badges = {}
			if ach_ready_count() > 0:
				badges["imprese"] = ach_ready_count()
			var sb := sfida_badge_n()
			if sb > 0:
				badges["sfida"] = sb
			var scn := star_chests_n()
			if scn > 0:
				badges["camp"] = scn
			if badges.has(names[i]):
				badge(s, Vector2(r.position.x + 68, r.position.y + 12), int(badges[names[i]]))
			var nm: String = names[i]
			taps.append({"rect": r, "cb": _hub.bind(nm), "node": null})


const UNITS_UP := {
	"G": ["Guerriero", 10, 4, 2, 1, "guerriero", "hahhah"], "A": ["Arciere", 6, 4, 2, 2, "arciere", "hhahah"], "E": ["Esploratore", 6, 3, 4, 1, "esploratore", "hhahha"],
	"L": ["Lanciere", 9, 3, 2, 1, "lanciere", "hhahha"], "K": ["Cavaliere", 8, 5, 4, 1, "cavaliere", "hahahh"], "W": ["Sciamano", 6, 2, 2, 2, "sciamano", "hahhah"],
	"H": ["Guaritore", 6, 1, 3, 1, "guaritore", "hhhhha"], "R": ["Alfiere", 7, 2, 3, 1, "alfiere", "hhahhh"], "B": ["Balestriere", 5, 5, 1, 3, "balestriere", "hahahh"]}
const UPC := [30, 70, 115, 170, 250, 345]
const UPW := [1, 2, 3, 5, 7, 9]
var up_tex := {}
var arsenal_scroll := 0.0


func up_lv(t: String) -> int:
	return int(save.get_value("up", t, 0))


func up_bonus(t: String, k: int) -> Vector2i:
	var p: String = str(UNITS_UP[t][6]).substr(0, k)
	return Vector2i(p.count("h"), p.count("a"))


func unit_open(t: String) -> bool:
	if t == "G" or t == "A" or t == "E" or unlock_all():
		return true
	return data.has("uopen") and data.uopen.has(t) and stars_of(str(data.uopen[t])) >= 1


func _buy_up(t: String) -> void:
	var k := up_lv(t)
	var pearls := int(save.get_value("wallet", "pearls", 0))
	if k >= 6 or pearls < UPC[k] or not world_open(UPW[k]):
		return
	save.set_value("wallet", "pearls", pearls - UPC[k])
	save.set_value("up", t, k + 1)
	Shared.dm_add(save, "upg", 1)
	save.save("user://save.cfg")
	play("tap")
	keep_off = list_off
	go("hub", true)


var keep_off := 0.0
var ico_tex := {}


func ico(n: String) -> Texture2D:
	if not ico_tex.has(n):
		ico_tex[n] = load(n)
	return ico_tex[n]


func tex_at(parent: Node, tex: Texture2D, r: Rect2, col := Color(1, 1, 1)) -> TextureRect:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.texture = tex
	tr.position = r.position
	tr.size = r.size
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.modulate = col
	parent.add_child(tr)
	return tr


func build_arsenal(s: Control) -> void:
	scroll_box(s, 104.0)
	var wl := world_list
	var y := 4.0
	var pearls := int(save.get_value("wallet", "pearls", 0))
	lab(wl, "Spendi le perle per rendere le unità più forti. Valgono solo in campagna.", Rect2(8, y, 367, 44), 14, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_LEFT)
	y += 50.0
	for t in UNITS_UP.keys():
		var d: Array = UNITS_UP[t]
		var open := unit_open(t)
		var k := up_lv(t)
		var b := up_bonus(t, k)
		if not up_tex.has(t):
			up_tex[t] = load("res://art/%s_blu_normale.webp" % d[5])
		if not open:
			ui_panel(wl, Rect2(0, y, 383, 78), ST.empty, Color(GOLD.r, GOLD.g, GOLD.b, GOLD.a * 0.5), 18, 3)
			tex_at(wl, up_tex[t], Rect2(10, y + 6, 66, 66), Color(0, 0, 0, 0.6))
			lab(wl, "???", Rect2(88, y + 8, 200, 28), 20, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT)
			lab(wl, "Si sblocca finendo il livello %s" % str(data.uopen.get(t, "?")), Rect2(88, y + 38, 285, 32), 13, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_LEFT)
			y += 88.0
			continue
		var xr := int(save.get_value("xp", t, 0))
		var rr := Shared.rank_of_xp(xr)
		var rb := Shared.rank_bonus(rr)
		var vals := [d[1] + b.x + rb.x, d[2] + b.y + rb.y, d[3], d[4]]
		var boosted := [b.x + rb.x > 0, b.y + rb.y > 0, false, false]
		ui_panel(wl, Rect2(0, y, 383, 214), BLUE, GOLD, 20, 3)
		# ritratto con ombra
		var sh := Polygon2D.new()
		var pts := PackedVector2Array()
		for q in 24:
			pts.append(Vector2(66 + cos(q * TAU / 24.0) * 48.0, y + 176 + sin(q * TAU / 24.0) * 9.0))
		sh.polygon = pts
		sh.color = Color(0, 0.08, 0.2, 0.35)
		wl.add_child(sh)
		tex_at(wl, up_tex[t], Rect2(8, y + 40, 116, 142))
		lab(wl, str(d[0]), Rect2(132, y + 8, 170, 34), 25, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, true)
		var lv := Rect2(296, y + 12, 76, 28)
		ui_panel(wl, lv, GOLDF, GOLD, 14, 2)
		lab(wl, "MAX" if k >= 6 else "Liv. %d" % (k + 1), lv, 15, ST.seltxt)
		var icons := ["vita", "attacco", "passi", "gittata"]
		var names := ["Vita", "Attacco", "Passi", "Gittata"]
		for q in 4:
			var cx := 132.0 + (q % 2) * 112.0
			var cy := y + 50.0 + (q / 2) * 58.0
			tex_at(wl, ico("res://art/%s.webp" % icons[q]), Rect2(cx, cy, 36, 36))
			lab(wl, str(vals[q]), Rect2(cx + 40, cy - 2, 60, 34), 28, Color(0.7, 1, 0.65) if boosted[q] else Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, true)
			lab(wl, names[q], Rect2(cx, cy + 36, 100, 16), 12, Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_LEFT)
		# tacche potenziamento
		for q in 6:
			var pr := Rect2(132 + q * 25, y + 170, 21, 9)
			ui_panel(wl, pr, GOLDF if q < k else Color(0.05, 0.2, 0.32, 0.9), Color(0.03, 0.12, 0.2, 0.8) if q >= k else GOLD, 4, 1)
		var rk: String = "Nessun grado" if rr == 0 else "Grado " + str(Shared.RKN[rr])
		if rr < Shared.RKT.size():
			rk += " · %d/%d uccisioni" % [xr, Shared.RKT[rr]]
		else:
			rk += " · %d uccisioni" % xr
		lab(wl, rk, Rect2(132, y + 182, 240, 16), 12, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_LEFT)
		var nx := "Potenziato al massimo"
		if k < 6:
			nx = "Prossimo: +1 " + ("vita" if str(d[6])[k] == "h" else "attacco")
		lab(wl, nx, Rect2(132, y + 197, 150, 16), 12, Color(1, 0.9, 0.55), HORIZONTAL_ALIGNMENT_LEFT)
		if k < 6:
			var gate: bool = world_open(UPW[k])
			var can: bool = gate and pearls >= UPC[k]
			var br := Rect2(288, y + 156, 88, 44)
			ui_panel(wl, br, GOLDF if can else ST.poff, GOLD, 22, 3)
			if gate:
				wl.add_child(circle_poly(Vector2(br.position.x + 22, br.position.y + 22), 10, Color(0.92, 0.96, 1.0)))
				wl.add_child(circle_poly(Vector2(br.position.x + 19, br.position.y + 19), 4, Color(1, 1, 1)))
				lab(wl, str(UPC[k]), Rect2(br.position.x + 38, br.position.y, 48, 44), 18, ST.seltxt if can else Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT)
			else:
				lab(wl, "Mondo %d" % UPW[k], br, 14, Color(1, 1, 1))
			hit(br, _buy_up.bind(t))
		y += 224.0
	lab(wl, "Stendardi della base", Rect2(0, y + 4, 383, 28), 20, Color(1, 0.9, 0.55))
	y += 38.0
	var curk := Shared.skin_cur(save)
	for sk in Shared.SKINS:
		var own := Shared.skin_own(save, sk[0])
		ui_panel(wl, Rect2(0, y, 383, 62), ST.bar, GOLD, 16, 3)
		var ip := "res://art/stend_icona_%s.webp" % sk[0]
		if ResourceLoader.exists(ip):
			tex_at(wl, load(ip), Rect2(8, y + 6, 50, 50))
		lab(wl, str(sk[1]), Rect2(68, y + 4, 215 if own or not ads_on() else 134, 54), 15 if own or not ads_on() else 13, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT)
		var rr2 := Rect2(292, y + 10, 82, 42)
		if curk == sk[0]:
			lab(wl, "In uso", rr2, 14, Color(1, 0.9, 0.55))
		elif own:
			pill(wl, rr2, "Usa", true, 14, func(): pass)
			taps.pop_back()
			hit(rr2, _skin_use.bind(str(sk[0])))
		else:
			if ads_on():
				var rv := Rect2(204, y + 10, 82, 42)
				pill(wl, rv, "▶ %d/%d" % [int(save.get_value("ads", "skin_" + str(sk[0]), 0)), Ads.SKIN_VIDEOS], true, 14, func(): pass)
				taps.pop_back()
				hit(rv, _skin_video.bind(str(sk[0])))
			pill(wl, rr2, str(sk[2]), pearls >= int(sk[2]), 14, func(): pass)
			taps.pop_back()
			hit(rr2, _skin_buy.bind(str(sk[0]), int(sk[2])))
		y += 68.0
	scroll_end(y + 12.0)
	if keep_off != 0.0:
		list_off = clampf(keep_off, -list_max, 0.0)
		world_list.position.y = list_off
		keep_off = 0.0


func _skin_use(id: String) -> void:
	save.set_value("skin", "cur", id)
	save.save("user://save.cfg")
	play("tap")
	keep_off = list_off
	go("hub", true)


func _skin_buy(id: String, cost: int) -> void:
	var pearls := int(save.get_value("wallet", "pearls", 0))
	if pearls < cost:
		return
	save.set_value("wallet", "pearls", pearls - cost)
	save.set_value("skin", "own_" + id, true)
	save.set_value("skin", "cur", id)
	save.save("user://save.cfg")
	play("tap")
	keep_off = list_off
	go("hub", true)


var ach_hits: Array = []
const ACH := [
	["first", "Prima vittoria", "Vinci un livello della campagna", "wins", 1, 10],
	["lv5", "Cadetto", "Completa 5 livelli", "done", 5, 20],
	["lv12", "Veterano", "Completa 12 livelli", "done", 12, 40],
	["lv24", "Maresciallo", "Completa 24 livelli", "done", 24, 60],
	["lv40", "Condottiero", "Completa 40 livelli", "done", 40, 70],
	["lv60", "Stratega", "Completa 60 livelli", "done", 60, 100],
	["lvAll", "Leggenda", "Completa tutti i livelli", "done", 83, 250],
	["st10", "Cacciatore di stelle", "Raccogli 10 stelle", "stars", 10, 20],
	["st30", "Costellazione", "Raccogli 30 stelle", "stars", 30, 50],
	["st60", "Cielo stellato", "Raccogli 60 stelle", "stars", 60, 100],
	["st120", "Via Lattea", "Raccogli 120 stelle", "stars", 120, 150],
	["st180", "Notte di stelle", "Raccogli 180 stelle", "stars", 180, 200],
	["stAll", "Tre stelle ovunque", "Raccogli tutte le stelle", "stars", 249, 400],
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
	["alta83", "Maestro del vento", "Vinci tutti i livelli in difficoltà Alta", "hard", 83, 400],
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


func ach_val(kind: String) -> int:
	match kind:
		"done":
			var n := 0
			for l in data.levels:
				if stars_of(str(l.id)) >= 1:
					n += 1
			return n
		"stars":
			return total_stars()
		"hard":
			return save.get_section_keys("hard").size() if save.has_section("hard") else 0
		"always":
			return 1
		"tbest":
			return int(save.get_value("tower", "best", 0))
		"infr":
			return int(save.get_value("inf", "bestR", 0))
		"wxall":
			for w in ["pioggia", "nebbia", "gelo", "vento"]:
				if int(save.get_value("stats", "wx_" + w, 0)) < 1:
					return 0
			return 1
		"worlds":
			var wn := 0
			for wd in data.worlds:
				if ach_val("w%d" % int(wd.id)) >= 1:
					wn += 1
			return wn
		"upg":
			var u := 0
			for t in UNITS_UP.keys():
				u += up_lv(t)
			return u
	if kind.begins_with("w") and kind.length() <= 3 and kind.substr(1).is_valid_int():
		var w := int(kind.substr(1))
		var any := false
		for l in data.levels:
			if int(l.world) == w:
				any = true
				if stars_of(str(l.id)) < 1:
					return 0
		return 1 if any else 0
	return int(save.get_value("stats", kind, 0))


func ach_ready_count() -> int:
	var n := 0
	for a in ACH:
		if not bool(save.get_value("ach", a[0], false)) and ach_val(a[3]) >= int(a[4]):
			n += 1
	n += col_ready("t", titles_on().size(), TITLES.size())
	var bc := bs_count()
	n += col_ready("b", bc.x, bc.y)
	return n


func _claim_ach(id: String) -> void:
	for a in ACH:
		if a[0] == id and not bool(save.get_value("ach", id, false)) and ach_val(a[3]) >= int(a[4]):
			save.set_value("ach", id, true)
			save.set_value("wallet", "pearls", int(save.get_value("wallet", "pearls", 0)) + int(a[5]))
			save.save("user://save.cfg")
			play("tap")
			say("Impresa completata: +%d perle" % int(a[5]))
			go("hub", true)
			return



const TITLES := [
	["mozzo", "Mozzo", "Ci sei dentro dal primo giorno", "always", 1],
	["nav", "Navigatore", "Completa 10 livelli", "done", 10],
	["stella", "Cacciatore di stelle", "Raccogli 30 stelle", "stars", 30],
	["lampo", "Lampo", "Vinci un livello in 6 round o meno", "fast", 1],
	["mieti", "Mietitore", "Sconfiggi 100 nemici", "kills", 100],
	["tempo", "Domatore di tempeste", "Vinci almeno un livello con pioggia, nebbia, gelo e vento", "wxall", 1],
	["boss", "Cacciatore di boss", "Sconfiggi un boss", "boss", 1],
	["vulc", "Amico del vulcano", "Assisti a 10 eruzioni", "erupt", 10],
	["scudo", "Scudo di ferro", "Vinci 8 livelli senza perdere unità", "perfect", 8],
	["arma", "Armaiolo", "Compra 10 potenziamenti", "upg", 10],
	["cond", "Condottiero", "Completa 40 livelli", "done", 40],
	["costa", "Abitudinario", "Completa 10 sfide del giorno", "daily", 10],
	["torre", "Signore della Torre", "Conquista la Torre delle Prove", "tbest", 10],
	["sovr", "Sovrano dei boss", "Sconfiggi tutti i boss", "boss", 10],
	["rosa", "Custode della Rosa", "Completa tutti i 10 mondi", "worlds", 10],
	["alta", "Maestro del vento", "Vinci tutti i livelli in difficoltà Alta", "hard", 83],
	["stAll", "Stella polare", "Raccogli tutte le stelle", "stars", 249],
	["dom", "Domatore di creature", "Doma 5 creature selvatiche", "tamed", 5],
	["leg", "Leggenda dei Venti", "Completa tutti i livelli della Stagione 1", "done", 83],
]
const BSL := {
	"O": ["Orso", "orso", true, "Quando è ferito non scappa: si arrabbia."],
	"U": ["Lupo", "lupo", true, "Da solo è un'ombra. In branco è un problema."],
	"Z": ["Goblin", "goblin", true, "Piccoli, rumorosi, tanti. Non contarli: spazzali via."],
	"C": ["Orco", "orco", true, "Più grosso di un goblin, più furbo di un orso. Dopo ogni vittoria si rimette in piedi."],
	"T": ["Troll", "troll", true, "Le ferite si richiudono da sole. Chi lo colpisce deve fare in fretta."],
	"Q": ["Golem", "golem", true, "Roccia che cammina. Il fuoco non lo scalda, il vento non lo sposta."],
	"D": ["Drago", "drago", true, "Vola sopra ogni ostacolo e scalda l'aria prima del soffio. Non farti trovare sulla striscia."],
	"G": ["Guerriero", "guerriero", false, "Scudo alto e passo fermo: non ha mai fatto un passo indietro per scelta."],
	"E": ["Esploratore", "esploratore", false, "Corre dove gli altri esitano. Piccolo, svelto, sempre il primo a vedere il pericolo."],
	"A": ["Arciere", "arciere", false, "Sceglie il bersaglio con calma. Il vento lo conosce meglio di chiunque."],
	"L": ["Lanciere", "lanciere", false, "Aspetta che ti avvicini. Poi ti ricorda perché non dovevi."],
	"K": ["Cavaliere", "cavaliere", false, "Veloce come una burrasca, ma il bosco gli toglie il fiato."],
	"W": ["Sciamano", "sciamano", false, "Parla con le correnti. A volte le correnti rispondono con una spinta."],
	"H": ["Guaritore", "guaritore", false, "Cura chi gli sta vicino, e perdona più di quanto dovrebbe."],
	"B": ["Balestriere", "balestriere", false, "Un colpo, da lontano e preciso. Si muove poco perché non ne ha bisogno."],
	"R": ["Alfiere", "alfiere", false, "Non combatte per sé: porta la bandiera e il coraggio degli altri."],
}
const BSB := {
	"Capitano Burrasca": ["burrasca", "1-8", "Mondo 1"], "Signora della Nebbia": ["nebbia", "2-8", "Mondo 2"],
	"Il Gigante di cenere": ["gigante", "3-4", "«Io sono la cenere che resta quando tutto brucia. Non si torna indietro.»"],
	"Re del Vulcano": ["vulcano", "3-8", "Mondo 3"], "Ammiraglio Fulmine": ["fulmine", "4-7", "Mondo 4"], "Druido Antico": ["druido", "5-8", "Mondo 5"],
	"Regina del Gelo": ["gelo", "6-9", "Mondo 6"], "Signore dei Tuoni": ["tuoni", "7-8", "Mondo 7"], "Re delle Maree": ["maree", "8-9", "Mondo 8"],
	"Titano di Magma": ["titano", "9-8", "Mondo 9"],
	"Generale Bora": ["bora", "10-5", "«La Bora non chiede il permesso: passa e porta via tutto. Vediamo se resti in piedi.»"],
	"Signore dei Venti": ["venti", "10-10", "Mondo 10"],
}
const BSS := {
	"ladro": ["Ladro", "Sparisce dove la luce non arriva. Se lo senti, è già troppo tardi.", "Truppe nemiche"],
	"sentinella": ["Sentinella", "Non dorme mai. Se ti vede, suona l'allarme e tutta l'isola lo sa.", "Truppe nemiche"],
	"cinghiale": ["Cinghiale", "Corre dritto, senza chiedersi cosa c'è in mezzo.", "Creature"],
	"lupo_alfa": ["Il Lupo Alfa", "Il branco non lo sceglie: lo segue. Quando ulula, nessuno resta indietro.", "Creature"],
	"troll_ponte": ["Il Troll del ponte", "Il ponte è suo. Chi passa paga, e lui le ferite le ripaga con gli interessi.", "Creature"],
	"re_orso": ["Il Re Orso", "Non porta corona: gli basta il ruggito. Quando si arrabbia, trema anche il ponte.", "Creature"],
	"granchio": ["Granchio", "Cammina di lato ma colpisce di fronte. La marea è la sua alleata.", "Creature"],
	"serpente_mare": ["Serpente di mare", "Vive dove l'acqua è più scura. Lo vedi solo quando è troppo vicino.", "Creature"],
	"spirito_nebbia": ["Spirito della nebbia", "Non ha un volto: ha una nebbia. Chi lo insegue, si perde.", "Creature"],
}
var bs_tex := {}
var lv_units := {}


func hit(r: Rect2, cb: Callable) -> void:
	ach_hits.append({"rect": r, "cb": cb})


func scroll_box(s: Control, top: float) -> void:
	ach_hits.clear()
	list_clip = Rect2(14, top, 383, 800 - top)
	var clip := Control.new()
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.position = list_clip.position
	clip.size = list_clip.size
	clip.clip_contents = true
	s.add_child(clip)
	world_list = Control.new()
	world_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(world_list)


func scroll_end(y: float) -> void:
	list_max = maxf(0.0, y - list_clip.size.y)
	list_off = 0.0


func sub_pills(s: Control, tabs: Array) -> void:
	var tw_ := 383.0 / tabs.size()
	for i in tabs.size():
		pill(s, Rect2(14 + i * tw_ + 3, 108, tw_ - 6, 38), str(tabs[i]), i == stub_tab, 12 if tabs.size() > 4 else (14 if tabs.size() > 3 else 16), _tab_hub.bind(i))


func build_ach(s: Control) -> void:
	sub_pills(s, ["Imprese", "Titoli", "Bestiario", "Personaggi"])
	scroll_box(s, 154.0)
	var y := 4.0
	if stub_tab == 0:
		y = _ach_rows()
	elif stub_tab == 1:
		y = _title_rows()
	elif stub_tab == 2:
		y = _best_rows()
	else:
		y = _pers_rows()
	scroll_end(y)


func ach_glyph(id: String, kind: String) -> String:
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


func ach_medal(rew: int) -> String:
	return "bronzo" if rew < 40 else ("argento" if rew < 120 else "oro")


func _ach_rows() -> float:
	var order: Array = []
	for a in ACH:
		var got: bool = bool(save.get_value("ach", a[0], false))
		var rdy: bool = (not got) and ach_val(a[3]) >= int(a[4])
		order.append({"a": a, "k": 0 if rdy else (2 if got else 1)})
	order.sort_custom(func(x, y): return x.k < y.k)
	var y := 4.0
	for o in order:
		var a: Array = o.a
		var v: int = mini(ach_val(a[3]), int(a[4]))
		ui_panel(world_list, Rect2(0, y, 383, 80), BLUE if o.k != 2 else ST.empty, GOLD if o.k == 0 else Color(GOLD.r, GOLD.g, GOLD.b, 0.5), 14, 3)
		var dim := Color(1, 1, 1) if o.k != 1 else Color(0.62, 0.68, 0.8)
		if o.k == 0:
			world_list.add_child(circle_poly(Vector2(42, y + 40), 38, Color(1, 0.88, 0.3, 0.35)))
			world_list.add_child(circle_poly(Vector2(42, y + 40), 34, Color(1, 0.9, 0.4, 0.3)))
		tex_at(world_list, ico("res://art/ach/medal_%s.png" % ach_medal(int(a[5]))), Rect2(10, y + 8, 64, 64), dim)
		var gl := ach_glyph(str(a[0]), str(a[3]))
		tex_at(world_list, ico("res://art/ach/%s.png" % gl), Rect2(22, y + 20, 40, 40), dim)
		if gl == "island":
			lab(world_list, str(a[0]).substr(1), Rect2(44, y + 46, 32, 28), 20, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
		lab(world_list, str(a[1]), Rect2(84, y + 5, 200, 24), 17, GOLDF if o.k == 0 else Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT)
		lab(world_list, str(a[2]), Rect2(84, y + 29, 200, 28), 12, Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_LEFT)
		bar_at(Vector2(84, y + 62), 130.0, float(v) / float(a[4]))
		lab(world_list, "%d/%d" % [v, int(a[4])], Rect2(220, y + 56, 64, 20), 12, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
		if o.k == 2:
			tex_at(world_list, ico("res://art/ach/check.png"), Rect2(310, y + 20, 40, 40))
		else:
			var r := Rect2(292, y + 20, 82, 40)
			pill(world_list, r, "+%d" % int(a[5]), o.k == 0, 18, func(): pass)
			taps.pop_back()
			if o.k == 0:
				hit(r, _claim_ach.bind(str(a[0])))
		y += 88.0
	return y


func bar_at(p: Vector2, w: float, f: float) -> void:
	var bar := ColorRect.new()
	bar.color = Color(0, 0.1, 0.2, 0.6)
	bar.position = p
	bar.size = Vector2(w, 8)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_list.add_child(bar)
	var fill := ColorRect.new()
	fill.color = Color(1.0, 0.85, 0.25)
	fill.position = p
	fill.size = Vector2(w * clampf(f, 0.0, 1.0), 8)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_list.add_child(fill)


func col_tiers(m: int) -> Array:
	var t := [[5, 30], [10, 60], [15, 100], [m, 150]]
	var out: Array = []
	for i in t.size():
		if int(t[i][0]) > m:
			continue
		if i == 3 and int(t[2][0]) >= m:
			continue
		out.append(t[i])
	return out


func col_ready(kind: String, n: int, m: int) -> int:
	var c := 0
	for x in col_tiers(m):
		if not bool(save.get_value("col", "%s%d" % [kind, int(x[0])], false)) and n >= int(x[0]):
			c += 1
	return c


func _claim_col(kind: String, need: int, pl: int, last: bool) -> void:
	save.set_value("col", "%s%d" % [kind, need], true)
	save.set_value("wallet", "pearls", int(save.get_value("wallet", "pearls", 0)) + pl)
	save.save("user://save.cfg")
	var cm := ""
	if last:
		cm = " e un forziere magico" if Shared.chest_give("magico") else " (forzieri pieni: niente forziere)"
		save.load("user://save.cfg")
	play("tap")
	say("+%d perle%s" % [pl, cm])
	go("hub", true)


func _col_rows(kind: String, n: int, m: int, y: float) -> float:
	lab(world_list, "Premi della collezione", Rect2(0, y, 383, 26), 18, GOLDF)
	y += 30.0
	for x in col_tiers(m):
		var need: int = int(x[0])
		var got: bool = bool(save.get_value("col", "%s%d" % [kind, need], false))
		var ok: bool = n >= need
		ui_panel(world_list, Rect2(0, y, 383, 58), BLUE if not got else ST.empty, GOLD if ok and not got else Color(GOLD.r, GOLD.g, GOLD.b, 0.5), 14, 3)
		var last: bool = need == m
		lab(world_list, ("Collezione completa" if last else "%d %s" % [need, "schede" if kind == "b" else "titoli"]), Rect2(12, y + 4, 250, 24), 16, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT)
		lab(world_list, "%d perle%s · %d/%d" % [int(x[1]), " e un forziere magico" if last else "", mini(n, need), need], Rect2(12, y + 30, 270, 20), 12, Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_LEFT)
		if got:
			lab(world_list, "✓", Rect2(300, y + 10, 70, 34), 24, Color(0.55, 0.9, 0.6))
		else:
			var r := Rect2(280, y + 9, 94, 40)
			pill(world_list, r, "Ritira" if ok else "Bloccato", ok, 15, func(): pass)
			taps.pop_back()
			if ok:
				hit(r, _claim_col.bind(kind, need, int(x[1]), last))
		y += 66.0
	return y


func titles_on() -> Array:
	var out: Array = []
	for t in TITLES:
		if ach_val(t[3]) >= int(t[4]):
			out.append(t[0])
	return out


func cur_title() -> String:
	var on := titles_on()
	var pick := str(save.get_value("title", "cur", ""))
	if on.has(pick):
		return pick
	return str(on[on.size() - 1])


func title_name(id: String) -> String:
	for t in TITLES:
		if t[0] == id:
			return str(t[1])
	return ""


func _use_title(id: String) -> void:
	save.set_value("title", "cur", id)
	save.save("user://save.cfg")
	play("tap")
	go("hub", true)


func _title_rows() -> float:
	var on := titles_on()
	var cur := cur_title()
	var y := 4.0
	ui_panel(world_list, Rect2(0, y, 383, 84), BLUE, GOLD, 14, 3)
	lab(world_list, "Il tuo titolo", Rect2(0, y + 4, 383, 22), 14, Color(1, 1, 1, 0.9))
	lab(world_list, title_name(cur), Rect2(0, y + 26, 383, 34), 26, GOLDF)
	lab(world_list, "%d su %d sbloccati: tocca Usa per sceglierne uno" % [on.size(), TITLES.size()], Rect2(0, y + 60, 383, 20), 12, Color(1, 1, 1, 0.85))
	y += 96.0
	y = _col_rows("t", on.size(), TITLES.size(), y) + 4.0
	for t in TITLES:
		var got: bool = on.has(t[0])
		ui_panel(world_list, Rect2(0, y, 383, 66), BLUE if got else ST.lock, Color(GOLD.r, GOLD.g, GOLD.b, 1.0 if t[0] == cur else 0.5), 14, 3)
		lab(world_list, str(t[1]) if got else "???", Rect2(12, y + 4, 260, 26), 17, GOLDF if got else Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_LEFT)
		var d := lab(world_list, str(t[2]), Rect2(12, y + 30, 262, 34), 12, Color(1, 1, 1, 0.9 if got else 0.6), HORIZONTAL_ALIGNMENT_LEFT)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if t[0] == cur:
			lab(world_list, "In uso", Rect2(290, y + 16, 84, 30), 15, Color(0.55, 0.9, 0.6))
		elif got:
			var r := Rect2(290, y + 13, 84, 40)
			pill(world_list, r, "Usa", true, 17, func(): pass)
			taps.pop_back()
			hit(r, _use_title.bind(str(t[0])))
		y += 74.0
	return y


func lv_types() -> Dictionary:
	if lv_units.is_empty():
		var f := FileAccess.open("res://data/levels.json", FileAccess.READ)
		var all: Dictionary = JSON.parse_string(f.get_as_text())
		for id in all:
			var lv: Dictionary = all[id]
			var set_ := {}
			for d in lv.e:
				set_[str(d[0])] = true
			for w in lv.get("waves", []):
				for u in w.u:
					set_[str(u[0])] = true
			lv_units[id] = set_
	return lv_units


func seen_type(t: String) -> bool:
	if bool(save.get_value("bs", t, false)):
		return true
	var lt := lv_types()
	for id in lt:
		if lt[id].has(t) and stars_of(str(id)) >= 1:
			return true
	return false


func seen_boss(n: String) -> bool:
	var b: Array = BSB[n]
	return bool(save.get_value("bs", "x:" + str(b[0]), false)) or stars_of(str(b[1])) >= 1


func seen_spec(k: String) -> bool:
	return bool(save.get_value("bs", "x:" + k, false))


func bs_count() -> Vector2i:
	var n := 0
	for t in BSL:
		if seen_type(t):
			n += 1
	for b in BSB:
		if seen_boss(b):
			n += 1
	for k in BSS:
		if seen_spec(k):
			n += 1
	return Vector2i(n, BSL.size() + BSB.size() + BSS.size())


func bs_texture(path: String) -> Texture2D:
	if not bs_tex.has(path):
		bs_tex[path] = load(path) if ResourceLoader.exists(path) else null
	return bs_tex[path]


func _bs_open(name_: String, lore: String, seen: bool) -> void:
	play("tap")
	if seen:
		say("%s: %s" % [name_, lore])
	else:
		say("Non l'hai ancora incontrato: lo scopri giocando la campagna.")


func _bs_grid(title: String, items: Array, y: float) -> float:
	lab(world_list, title, Rect2(0, y, 383, 26), 18, GOLDF)
	y += 30.0
	var i := 0
	for it in items:
		var cx: float = (i % 3) * 133.0
		var r := Rect2(cx, y + (i / 3) * 136.0, 117, 126)
		ui_panel(world_list, r, BLUE if it.seen else ST.lock, GOLD if it.seen else Color(GOLD.r, GOLD.g, GOLD.b, 0.4), 14, 3)
		var tr := TextureRect.new()
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.texture = bs_texture(str(it.path))
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = r.position + Vector2(18, 8)
		tr.size = Vector2(81, 81)
		tr.modulate = Color(1, 1, 1) if it.seen else Color(0, 0, 0, 0.65)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		world_list.add_child(tr)
		lab(world_list, str(it.name) if it.seen else "???", Rect2(r.position.x, r.position.y + 92, 117, 26), 13, Color(1, 1, 1))
		hit(r, _bs_open.bind(str(it.name), str(it.lore), bool(it.seen)))
		i += 1
	return y + ceil(items.size() / 3.0) * 136.0 + 6.0


const BSA := {
	"pescatore": ["Il Pescatore", "Conosce ogni corrente e ogni secca. Se lo porti al faro, ti ricorderà il tuo nome per sempre."],
	"mercante": ["Il Mercante", "Ha visto più porti che tramonti. Non combatte: conta chi lo difende."],
	"guardiano_faro": ["Il Guardiano del faro", "Vive solo da anni e parla con la lampada. Lei, a volte, risponde."],
	"costruttore": ["Il Costruttore di ponti", "Porta con sé assi, corde e un martello vecchio quanto lui. Dove passa, un ponte rotto torna in piedi."],
	"vulcanologo": ["Il Vulcanologo", "Misura il cratere con quaderno e termometro. Il fumo lo chiama per nome."],
}


func _pers_rows() -> float:
	var n := 0
	for k in BSA:
		if seen_spec(k):
			n += 1
	var y := 4.0
	ui_panel(world_list, Rect2(0, y, 383, 84), BLUE, GOLD, 14, 3)
	lab(world_list, "Personaggi", Rect2(0, y + 4, 383, 26), 20, GOLDF)
	var d := lab(world_list, "Gli alleati che incontri e scorti lungo il cammino: %d di %d. Tocca una scheda per scoprire di più." % [n, BSA.size()], Rect2(14, y + 30, 355, 36), 12, Color(1, 1, 1, 0.9))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bar_at(Vector2(40, y + 70), 303.0, float(n) / float(BSA.size()))
	y += 96.0
	var items: Array = []
	for k in BSA:
		items.append({"name": BSA[k][0], "lore": BSA[k][1], "seen": seen_spec(k), "path": "res://art/boss_%s_normale.webp" % k})
	return _bs_grid("Alleati", items, y)


func _best_rows() -> float:
	var c := bs_count()
	var y := 4.0
	ui_panel(world_list, Rect2(0, y, 383, 64), BLUE, GOLD, 14, 3)
	lab(world_list, "Hai incontrato %d creature su %d" % [c.x, c.y], Rect2(0, y + 6, 383, 24), 16, GOLDF)
	bar_at(Vector2(40, y + 42), 303.0, float(c.x) / float(c.y))
	y += 76.0
	y = _col_rows("b", c.x, c.y, y) + 4.0
	var wild: Array = []
	var troops: Array = []
	for t in BSL:
		var d: Array = BSL[t]
		var it := {"name": d[0], "lore": d[3], "seen": seen_type(t), "path": "res://art/%s_%s_normale.webp" % [d[1], "selvatico" if d[2] else "blu"]}
		if d[2]:
			wild.append(it)
		else:
			troops.append(it)
	for k in BSS:
		var d: Array = BSS[k]
		var it := {"name": d[0], "lore": d[1], "seen": seen_spec(k), "path": "res://art/boss_%s_normale.webp" % k}
		if d[2] == "Creature":
			wild.append(it)
		else:
			troops.append(it)
	var bosses: Array = []
	for n in BSB:
		var b: Array = BSB[n]
		var lore: String = str(b[2]) if str(b[2]).begins_with("«") else "Boss del %s: lo affronti nel livello %s." % [str(b[2]), str(b[1])]
		bosses.append({"name": n, "lore": lore, "seen": seen_boss(n), "path": "res://art/boss_%s_normale.webp" % b[0]})
	y = _bs_grid("Creature selvatiche", wild, y)
	y = _bs_grid("Truppe nemiche", troops, y)
	y = _bs_grid("Boss", bosses, y)
	return y


func chal_open() -> bool:
	return stars_of("1-4") >= 1 or unlock_all()


func _locked_note(s: Control) -> void:
	ui_panel(s, Rect2(14, 160, 383, 150), BLUE, GOLD, 16, 3)
	lab(s, "Si apre con il livello 1-4", Rect2(26, 170, 359, 30), 20, GOLDF)
	lab(s, "Completa il livello 1-4 della campagna per sbloccare questa sfida.", Rect2(30, 206, 351, 90), 16, Color(1, 1, 1))


func build_daily(s: Control) -> void:
	sub_pills(s, ["Regalo", "Giorno", "Torre", "Settim.", "Infinita", "Segreti"])
	chest_tl.clear()
	match stub_tab:
		0:
			_tab_gift(s)
		1:
			_tab_daily(s)
		2:
			_tab_tower(s)
		3:
			_tab_week(s)
		4:
			_tab_inf(s)
		_:
			_tab_sec(s)


var chest_tl: Array = []
var chest_acc := 0.0


func _tab_gift(s: Control) -> void:
	var st := Shared.streak_now(save)
	var claimed: bool = str(save.get_value("daily", "last", "")) == Shared.today()
	var gift_ready: bool = str(save.get_value("daily", "gift", "")) != Shared.today()
	# calendario dei sette giorni
	ui_panel(s, Rect2(14, 158, 383, 158), BLUE, GOLD, 16, 3)
	lab(s, "Regalo del giorno", Rect2(26, 161, 220, 26), 19, GOLDF, HORIZONTAL_ALIGNMENT_LEFT)
	lab(s, "Serie: %d giorni" % st, Rect2(250, 163, 134, 22), 14, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_RIGHT)
	var nextn: int = maxi(1, st if claimed else st + 1)
	var cur := (nextn - 1) % 7
	for i in 7:
		var r := Rect2(21 + i * 53, 190, 50, 74)
		var got: bool = i < cur or (i == cur and not gift_ready)
		var now_: bool = i == cur and gift_ready
		ui_panel(s, r, GOLDF if now_ else (Color(0.1, 0.4, 0.3, 0.9) if got else ST.bar), Color(1, 0.95, 0.7) if now_ else Color(GOLD.r, GOLD.g, GOLD.b, 0.55), 10, 2)
		var tc: Color = ST.seltxt if now_ else Color(1, 1, 1, 0.9)
		lab(s, "G. %d" % (i + 1), Rect2(r.position.x, 191, 50, 17), 11, tc)
		var gi := tex_at(s, ico("res://art/premi/%s.webp" % ("regalo" if i == 6 else "perla")), Rect2(r.position.x + (8 if i == 6 else 13), 207 if i == 6 else 211, 34 if i == 6 else 24, 34 if i == 6 else 24))
		if got:
			gi.modulate = Color(1, 1, 1, 0.45)
			lab(s, "✓", Rect2(r.position.x, 240, 50, 22), 17, Color(0.65, 1, 0.7))
		else:
			lab(s, "+%d" % int(Shared.GIFT[i]), Rect2(r.position.x, 240, 50, 22), 15, tc)
	if gift_ready:
		gold_button(s, Rect2(90, 268, 231, 42), "", "Ritira +%d perle" % int(Shared.GIFT[cur]), _claim_gift)
	else:
		lab(s, "Ritirato! Il prossimo arriva domani.", Rect2(26, 274, 359, 30), 15, Color(0.7, 0.97, 0.75))
	# forzieri
	ui_panel(s, Rect2(14, 324, 383, 178), BLUE, GOLD, 16, 3)
	lab(s, "Forzieri", Rect2(26, 327, 200, 24), 19, GOLDF, HORIZONTAL_ALIGNMENT_LEFT)
	var now := int(Time.get_unix_time_from_system())
	for i in Shared.CHN:
		var x := 22.0 + i * 92.0
		var d := Shared.chest_get(save, i)
		var pr := Rect2(x, 354, 88, 142)
		var left: int = 0 if d.is_empty() else int(d.rt) - now
		ui_panel(s, pr, ST.empty if d.is_empty() else ST.bar, Color(GOLD.r, GOLD.g, GOLD.b, 0.3 if d.is_empty() else 0.9), 12, 2)
		if d.is_empty():
			tex_at(s, ico("res://art/premi/forziere_legno.webp"), Rect2(x + 16, 364, 56, 56), Color(0, 0.05, 0.12, 0.45))
			var e := lab(s, "Vinci un livello", Rect2(x + 6, 426, 76, 50), 12, Color(1, 1, 1, 0.6))
			e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			continue
		var T: Dictionary = Shared.CHT[d.t]
		var ci := tex_at(s, ico("res://art/premi/forziere_%s.webp" % d.t), Rect2(x + 10, 354, 68, 68))
		if left <= 0:
			ci.pivot_offset = Vector2(34, 60)
			var tj := ci.create_tween().set_loops()
			tj.tween_interval(0.7)
			for a in [0.1, -0.1, 0.08, 0.0]:
				tj.tween_property(ci, "rotation", a, 0.08)
		var tl := lab(s, _fmt_left(left), Rect2(x, 416, 88, 20), 13, Color(1, 0.92, 0.55))
		chest_tl.append({"lbl": tl, "rt": int(d.rt)})
		if left <= 0:
			pill(s, Rect2(x + 7, 440, 74, 48), "Apri", true, 18, _open_chest.bind(i, false))
		else:
			var cost: int = maxi(1, int(ceil(left / 60.0 / 4.0)))
			var vid: bool = ads_on() and Ads.used_today(save, "chest") < 1
			var br := Rect2(x + 7, 438, 74, 27) if vid else Rect2(x + 7, 440, 74, 48)
			pill(s, br, "%d perle" % cost, int(save.get_value("wallet", "pearls", 0)) >= cost, 12, _open_chest.bind(i, true))
			if vid:
				pill(s, Rect2(x + 7, 467, 74, 27), "▶ Subito", true, 12, _chest_video.bind(i))
	_gift_missions(s)
	# scorte aiuti
	ui_panel(s, Rect2(14, 672, 383, 126), BLUE, GOLD, 16, 3)
	lab(s, "Scorte di aiuti", Rect2(26, 675, 200, 24), 17, GOLDF, HORIZONTAL_ALIGNMENT_LEFT)
	for i in 3:
		var k: String = Shared.AIDS[i]
		var x := 24.0 + i * 123.0
		tex_at(s, ico("res://art/premi/aiuto_%s.webp" % k), Rect2(x, 702, 50, 50))
		lab(s, "×%d" % Shared.boost_get(save, k), Rect2(x + 52, 704, 60, 28), 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, true)
		lab(s, Shared.AIDN[k], Rect2(x + 52, 732, 70, 18), 10, Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_LEFT)
	lab(s, "Li ricevi con 3 stelle, dai forzieri e dalla serie di sfide. In livello: tasto con la boccetta.", Rect2(26, 757, 359, 34), 11, Color(1, 1, 1, 0.8))


func _fmt_left(left: int) -> String:
	if left <= 0:
		return "Pronto!"
	var h := left / 3600
	var mi := (left % 3600) / 60
	var se := left % 60
	if h > 0:
		return "%d h %02d min" % [h, mi]
	if mi > 0:
		return "%d min %02d s" % [mi, se]
	return "%d s" % se


func _draw_chest(s: Control, p: Vector2, T: Dictionary) -> void:
	var dark := Color(0.18, 0.1, 0.03)
	ui_panel(s, Rect2(p.x, p.y + 20, 60, 36), T.w, dark, 6, 2)
	ui_panel(s, Rect2(p.x, p.y + 2, 60, 26), T.w, dark, 12, 2)
	var band := ColorRect.new()
	band.color = T.b
	band.position = Vector2(p.x + 3, p.y + 32)
	band.size = Vector2(54, 6)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(band)
	var lock := ColorRect.new()
	lock.color = T.b
	lock.position = Vector2(p.x + 25, p.y + 25)
	lock.size = Vector2(10, 14)
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(lock)


func _open_chest(i: int, pay: bool) -> void:
	var d := Shared.chest_get(save, i)
	if d.is_empty():
		return
	if pay:
		var left: int = int(d.rt) - int(Time.get_unix_time_from_system())
		var cost: int = maxi(1, int(ceil(left / 60.0 / 4.0)))
		var pe := int(save.get_value("wallet", "pearls", 0))
		if pe < cost:
			say("Perle insufficienti.")
			return
		save.set_value("wallet", "pearls", pe - cost)
		save.save("user://save.cfg")
	var items := Shared.chest_open(i)
	save.load("user://save.cfg")
	play("tap")
	Premio.apri(self, "forziere_" + str(d.t), str(Shared.CHT[d.t].n), items, func(): go("hub", true))


func _tab_inf(s: Control) -> void:
	var best := int(save.get_value("inf", "best", 0))
	var bestr := int(save.get_value("inf", "bestR", 0))
	ui_panel(s, Rect2(14, 160, 383, 330), BLUE, GOLD, 16, 3)
	lab(s, "Sopravvivenza infinita", Rect2(26, 168, 359, 32), 22, GOLDF)
	var d := lab(s, "Un campo, la tua squadra e ondate di nemici sempre più forti, senza una fine. Ogni 4 round trovi una reliquia da scegliere tra tre. Tieni la base il più a lungo possibile: ogni round e ogni nemico sconfitto fa punti.", Rect2(30, 206, 351, 130), 14, Color(1, 1, 1))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lab(s, "Record: %d punti · round più lontano: %d" % [best, bestr], Rect2(30, 340, 351, 26), 15, Color(1, 0.92, 0.55))
	var nn := lab(s, "Perle per le prime 3 partite di ogni giorno.", Rect2(30, 368, 351, 22), 12, Color(1, 1, 1, 0.8))
	if chal_open():
		gold_button(s, Rect2(90, 410, 231, 56), "", "Inizia a resistere", _start_inf)
	else:
		lab(s, "Si apre con il livello 1-4", Rect2(30, 420, 351, 30), 17, Color(1, 1, 1, 0.8))


# scritta leggibile anche sopra lo sfondo dipinto
func ombra(l: Label) -> Label:
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.14, 0.3))
	l.add_theme_constant_override("outline_size", 6)
	return l


func _tab_sec(s: Control) -> void:
	if not chal_open():
		_locked_note(s)
		return
	ombra(lab(s, "Cinque campi nascosti: si aprono con un'impresa.", Rect2(20, 156, 371, 24), 14, Color(1, 1, 1)))
	for i in Shared.SEC.size():
		var q: Dictionary = Shared.SEC[i]
		var y := 184.0 + i * 78.0
		var open := Shared.sec_ok(save, i) or unlock_all()
		var done := bool(save.get_value("sec", q.id, false))
		ui_panel(s, Rect2(14, y, 383, 72), BLUE, GOLD, 14, 3)
		lab(s, str(q.n) if open else "Livello segreto", Rect2(24, y + 4, 260, 28), 17, GOLDF, HORIZONTAL_ALIGNMENT_LEFT)
		var sub: String = ("Completato · rigioca per allenarti" if done else "Premio: %d perle e un forziere" % q.perle) if open else "Si apre: " + str(q.hint)
		var dd := lab(s, sub, Rect2(24, y + 34, 270, 34), 12, Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_LEFT)
		dd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if open:
			pill(s, Rect2(300, y + 16, 88, 40), "Rigioca" if done else "Gioca", true, 14, _start_sec.bind(i))
	ombra(lab(s, "Laboratorio (nessun premio)", Rect2(14, 578, 383, 24), 16, GOLDF))
	var ly := 608.0
	var labs := Shared.lab_all()
	for id in labs.keys():
		var L: Dictionary = labs[id]
		ui_panel(s, Rect2(14, ly, 383, 72), BLUE, GOLD, 14, 3)
		lab(s, str(L.name), Rect2(24, ly + 1, 270, 24), 15, GOLDF, HORIZONTAL_ALIGNMENT_LEFT)
		var ld := lab(s, str(L.blurb), Rect2(24, ly + 22, 272, 48), 11, Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_LEFT)
		ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pill(s, Rect2(300, ly + 16, 88, 40), "Gioca", true, 14, _start_lab.bind(str(id)))
		ly += 78.0


func _start_lab(id: String) -> void:
	play("tap")
	Engine.set_meta("level_def", Shared.lab_def(id))
	start_level("lab")


func _start_sec(i: int) -> void:
	play("tap")
	Engine.set_meta("level_def", Shared.sec_def(i))
	start_level("sec")


func _start_inf() -> void:
	play("tap")
	Engine.set_meta("level_def", Shared.free_def("inf", [], {"seed": randi() % 900000 + 1000, "id": "inf", "name": "Sopravvivenza infinita"}))
	start_level("inf")


func _tab_daily(s: Control) -> void:
	if not chal_open():
		_locked_note(s)
		return
	var st := Shared.streak_now(save)
	var K: Dictionary = Shared.DAYK[(Shared.day_num(Shared.today()) + 4) % 7]
	var done: bool = str(save.get_value("daily", "done", "")) == Shared.today()
	var nextn: int = st + 1 if str(save.get_value("daily", "last", "")) != Shared.today() else st
	ui_panel(s, Rect2(14, 160, 383, 300), BLUE, GOLD, 16, 3)
	lab(s, str(K.n), Rect2(26, 168, 359, 32), 24, GOLDF)
	var d := lab(s, str(K.d), Rect2(30, 208, 351, 70), 15, Color(1, 1, 1))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var pr: int = int(Shared.DREW[(maxi(1, nextn) - 1) % 7])
	var d2 := lab(s, "Un campo nuovo ogni giorno, uguale per tutti. Vinci per ricevere %d perle%s." % [pr, " e un aiuto di ogni tipo" if (maxi(1, nextn) - 1) % 7 == 6 else ""], Rect2(30, 286, 351, 60), 14, Color(0.85, 0.95, 1))
	d2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if done:
		lab(s, "Completata · torna domani", Rect2(30, 362, 351, 30), 19, Color(0.6, 0.92, 0.65))
		gold_button(s, Rect2(90, 398, 231, 50), "", "Rigioca per allenarti", _start_daily)
	else:
		gold_button(s, Rect2(90, 386, 231, 56), "", "Gioca la sfida", _start_daily)


func _tab_tower(s: Control) -> void:
	if not chal_open():
		_locked_note(s)
		return
	var best := int(save.get_value("tower", "best", 0))
	var run: Dictionary = save.get_value("tower", "run", {})
	ui_panel(s, Rect2(14, 160, 383, 330), BLUE, GOLD, 16, 3)
	lab(s, "Torre delle Prove", Rect2(26, 168, 359, 32), 24, GOLDF)
	var d := lab(s, "Dieci piani di fila, uno più duro dell'altro. I soldati restano feriti da un piano all'altro (recuperano solo 3 vita) e quelli caduti non tornano. Se la squadra cade, la scalata finisce.", Rect2(30, 206, 351, 120), 14, Color(1, 1, 1))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lab(s, "Record: piano %d" % best, Rect2(30, 332, 351, 28), 20, Color(1, 0.92, 0.55))
	if not run.is_empty():
		gold_button(s, Rect2(50, 372, 311, 50), "", "Continua dal piano %d · %d soldati" % [int(run.floor), (run.army as Array).size()], _start_tower.bind(false))
		gold_button(s, Rect2(90, 430, 231, 44), "", "Abbandona e ricomincia", _start_tower.bind(true))
	else:
		gold_button(s, Rect2(90, 380, 231, 56), "", "Inizia la scalata", _start_tower.bind(true))


func _tab_week(s: Control) -> void:
	if not chal_open():
		_locked_note(s)
		return
	var st := Shared.week_state(save)
	var T := Shared.week_trials(st.id)
	var nd := 0
	for x in st.done:
		if bool(x):
			nd += 1
	ui_panel(s, Rect2(14, 160, 383, 84), BLUE, GOLD, 16, 3)
	lab(s, "Settimana di prove", Rect2(26, 164, 359, 28), 20, GOLDF)
	var d := lab(s, "Tre prove nuove ogni settimana, uguali per tutti. Tutte e tre: bonus di 40 perle. Completate: %d/3" % nd, Rect2(26, 192, 359, 48), 13, Color(1, 1, 1))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var y := 258.0
	for i in 3:
		var t: Dictionary = T[i]
		var done: bool = bool(st.done[i])
		ui_panel(s, Rect2(14, y, 383, 112), BLUE if not done else ST.empty, GOLD, 16, 3)
		lab(s, "Prova %d · %s" % [i + 1, Shared.MISSN[t.miss]], Rect2(26, y + 6, 359, 26), 18, GOLDF)
		var mn: Array = []
		for k in t.mods:
			mn.append(Shared.FMODN[k])
		lab(s, " · ".join(mn), Rect2(26, y + 34, 359, 20), 13, Color(1, 1, 1, 0.9))
		if done:
			lab(s, "✓ Completata", Rect2(26, y + 66, 359, 30), 18, Color(0.6, 0.92, 0.65))
		else:
			gold_button(s, Rect2(90, y + 58, 231, 44), "", "Gioca · +%d perle" % int(t.rew), _start_week.bind(i))
		y += 122.0
	var wid: String = st.id
	var cdone: bool = str(save.get_value("week", "cap", "")) == wid
	var ck: String = Shared.cap_kind(wid)
	ui_panel(s, Rect2(14, y, 383, 112), BLUE if not cdone else ST.empty, GOLD, 16, 3)
	lab(s, "Campo capriccioso · %s" % Shared.CAPN[ck], Rect2(26, y + 6, 359, 26), 17, GOLDF)
	var cd := lab(s, str(Shared.CAPD[ck]), Rect2(26, y + 32, 359, 34), 12, Color(1, 1, 1, 0.9))
	cd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if cdone:
		lab(s, "✓ Completata", Rect2(26, y + 72, 359, 30), 18, Color(0.6, 0.92, 0.65))
	else:
		gold_button(s, Rect2(90, y + 66, 231, 40), "", "Gioca · +30 perle", _start_cap)


func _start_cap() -> void:
	play("tap")
	Engine.set_meta("level_def", Shared.cap_def())
	start_level("cap")


func _start_week(i: int) -> void:
	play("tap")
	Engine.set_meta("level_def", Shared.week_def(i))
	start_level("week")


func _start_tower(fresh: bool) -> void:
	play("tap")
	Shared.tower_start(fresh)
	start_level("tower")


func _claim_gift() -> void:
	var c := save
	var n := Shared.touch_streak(c)
	var gv: int = int(Shared.GIFT[(n - 1) % 7])
	c.set_value("daily", "gift", Shared.today())
	c.set_value("wallet", "pearls", int(c.get_value("wallet", "pearls", 0)) + gv)
	c.save("user://save.cfg")
	play("tap")
	Premio.apri(self, "regalo", "Giorno %d" % n, [["perla", gv, "Perle"]], func(): pass)
	if not bool(c.get_value("notif", "asked", false)) and Shared.notif_available():
		c.set_value("notif", "asked", true)
		c.save("user://save.cfg")
		story_show([{"tag": "Promemoria", "title": "Vuoi un promemoria?", "text": "Ti avviso una volta al giorno, la sera, quando il regalo e la sfida ti aspettano, e se la tua serie sta per finire. Puoi spegnerlo dalle Impostazioni.", "boss": "", "btn": "Sì, avvisami"}], func():
			c.set_value("notif", "on", true)
			c.save("user://save.cfg")
			Shared.notif_schedule(c)
			go("hub", true))
		return
	Shared.notif_schedule(c)
	go("hub", true)


func _start_daily() -> void:
	play("tap")
	Engine.set_meta("level_def", Shared.daily_def(Shared.today()))
	start_level("daily")



func build_hub_stub(s: Control) -> void:
	var d = STUBS[tab_stub[hub_tab]]
	var tabs: Array = d.tabs
	var tw_ := 383.0 / tabs.size()
	for i in tabs.size():
		pill(s, Rect2(14 + i * tw_ + 3, 108, tw_ - 6, 38), str(tabs[i]), i == stub_tab, 14 if tabs.size() > 3 else 16, _tab_hub.bind(i))
	ui_panel(s, Rect2(14, 158, 383, 64), BLUE, GOLD, 16, 3)
	lab(s, str(d.n[stub_tab]), Rect2(26, 160, 359, 60), 15, Color(1, 1, 1))
	var y := 236.0
	for i in 5:
		ui_panel(s, Rect2(14, y, 383, 84), ST.empty, Color(GOLD.r, GOLD.g, GOLD.b, GOLD.a * 0.6), 16, 3)
		lab(s, "Vuoto", Rect2(14, y, 383, 84), 17, Color(1, 1, 1, 0.55))
		y += 94.0
	lab(s, "Da popolare con la grafica di Muse.", Rect2(14, 712, 383, 26), 13, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, true)


func _tab_hub(i: int) -> void:
	play("tap")
	stub_tab = i
	go("hub", true)


func _pick_world(w: int) -> void:
	play("tap")
	if world_open(w):
		world_sel = w
		go("hub", true)
	else:
		var wd = data.worlds[w - 1]
		say("«%s»: serve finire il mondo prima e raccogliere %d stelle." % [str(wd.name), int(wd.need)])


func build_camp(s: Control) -> void:
	# barra fissa in alto: stelle totali e difficoltà
	ui_panel(s, Rect2(14, 106, 383, 62), BLUE, GOLD, 16, 4)
	gold_button(s, Rect2(66, 117, 279, 40), "", "Difficoltà: " + DIFFN[diff_now()], _next_diff)
	# elenco unico che scorre: tutti i mondi, uno dopo l'altro
	list_clip = Rect2(14, 178, 383, 622)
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
	var focus_y := -1.0
	var step := 138.0
	var y := 6.0
	for wd in data.worlds:
		var wid := int(wd.id)
		var lv := []
		for l in data.levels:
			if int(l.world) == wid:
				lv.append(l)
		var got := 0
		for l in lv:
			got += stars_of(str(l.id))
		var acc := Color(str(wd.accent))
		var open := world_open(wid)
		ui_panel(world_list, Rect2(0, y, 383, 138 if open else 74), BLUE if open else ST.lock, acc if open else GOLD, 18, 4)
		lab(world_list, "Mondo %d · %s" % [wid, str(wd.name)], Rect2(14, y + 4, 290, 32), 19, GOLDF if open else Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_LEFT, true)
		lab(world_list, str(wd.sub), Rect2(14, y + 38, 290, 30), 13, Color(1, 1, 1, 0.9 if open else 0.5), HORIZONTAL_ALIGNMENT_LEFT, true)
		world_list.add_child(star_poly(Vector2(326, y + 22), 10, open))
		lab(world_list, "%d/%d" % [got, lv.size() * 3], Rect2(336, y + 10, 44, 24), 14, GOLDF, HORIZONTAL_ALIGNMENT_LEFT)
		if not open:
			lab(world_list, "Serve finire il mondo prima", Rect2(250, y + 40, 128, 30), 10, Color(1, 1, 1, 0.55), HORIZONTAL_ALIGNMENT_RIGHT)
		else:
			var mx: int = lv.size() * 3
			var x0 := 22.0
			var bw := 318.0
			ui_panel(world_list, Rect2(x0, y + 96, bw, 14), Color(0.03, 0.14, 0.28, 0.95), Color(1, 1, 1, 0.2), 7, 1)
			var fw: float = (bw - 4.0) * got / mx
			if fw > 6.0:
				ui_panel(world_list, Rect2(x0 + 2, y + 98, fw, 10), Color(1, 0.8, 0.25), Color(1, 0.95, 0.6), 5, 1)
			for i in 3:
				var g := star_goal(mx, i)
				var cx: float = x0 + bw * g / mx
				var cst := star_chest_state(wid, i)
				var ct := tex_at(world_list, ico("res://art/premi/forziere_%s%s.webp" % [SCH[i], "_aperto" if cst == 2 else ""]), Rect2(cx - 25, y + 70, 50, 50), Color(1, 1, 1) if cst > 0 else Color(0.62, 0.68, 0.8))
				if cst == 2:
					ct.modulate = Color(1, 1, 1, 0.55)
				elif cst == 1:
					ct.pivot_offset = Vector2(25, 40)
					var tj := ct.create_tween().set_loops()
					tj.tween_property(ct, "scale", Vector2(1.18, 1.18), 0.35).set_trans(Tween.TRANS_SINE)
					tj.tween_property(ct, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_SINE)
					make_sparkles(world_list, Rect2(cx - 22, y + 70, 44, 40), 2)
				lab(world_list, "Preso" if cst == 2 else str(g), Rect2(cx - 25, y + 116, 50, 18), 12, Color(1, 0.92, 0.55) if cst != 2 else Color(0.7, 0.95, 0.75))
				lv_hits.append({"rect": Rect2(cx - 32, y + 66, 64, 70), "cb": _claim_star_chest.bind(wid, i)})
			y += 64.0
		y += 86.0
		var pos := []
		for i in lv.size():
			pos.append(Vector2(191.0 + sin(i * 1.25 + 0.4) * 100.0, y + 40.0 + i * step))
		for i in range(1, lv.size()):
			var a2: Vector2 = pos[i - 1]
			var b2: Vector2 = pos[i]
			var c := (a2 + b2) / 2.0 + Vector2((-1.0 if i % 2 == 0 else 1.0) * 45.0, 0)
			for k in range(2, 17):
				var t := k / 18.0
				var q := a2.lerp(c, t).lerp(c.lerp(b2, t), t)
				world_list.add_child(circle_poly(q, 3.4, Color(1, 1, 1, 0.85 if open else 0.35)))
		for i in lv.size():
			var l = lv[i]
			var p: Vector2 = pos[i]
			var id := str(l.id)
			var playable := PLAYABLE.has(id) and level_unlocked(id)
			var st := stars_of(id)
			var boss := i == lv.size() - 1
			var m := "m_medaglia_boss" if boss else "m_medaglia_grigia"
			if st >= 1:
				m = "m_medaglia_oro"
			elif playable and not boss:
				m = "m_medaglia_verde"
			var med := spr(world_list, m, p - Vector2(40, 40), 80)
			med.pivot_offset = med.size / 2.0
			if not playable and st == 0:
				med.modulate = Color(0.7, 0.7, 0.75)
			lab(world_list, str(int(l.n)), Rect2(p.x - 40, p.y - 38, 80, 70), 30, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
			if st >= 1:
				world_list.add_child(circle_poly(p + Vector2(30, -32), 14, Color(1, 1, 1)))
				world_list.add_child(circle_poly(p + Vector2(30, -32), 12, Color(0.25, 0.72, 0.4)))
				var ck := Line2D.new()
				ck.points = PackedVector2Array([p + Vector2(24, -32), p + Vector2(29, -27), p + Vector2(37, -38)])
				ck.width = 3.2
				ck.default_color = Color(1, 1, 1)
				ck.joint_mode = Line2D.LINE_JOINT_ROUND
				ck.begin_cap_mode = Line2D.LINE_CAP_ROUND
				ck.end_cap_mode = Line2D.LINE_CAP_ROUND
				world_list.add_child(ck)
			stars_row(world_list, p.x, p.y + 52, st, 3, 8.0)
			lab(world_list, str(l.name), Rect2(p.x - 70, p.y + 62, 140, 40), 15, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
			if playable and st == 0 and focus_y < 0.0 and i + wid > 1:
				focus_y = p.y
			if playable and st == 0:
				var tw := med.create_tween().set_loops()
				tw.tween_property(med, "scale", Vector2(1.08, 1.08), 0.7).set_trans(Tween.TRANS_SINE)
				tw.tween_property(med, "scale", Vector2(1, 1), 0.7).set_trans(Tween.TRANS_SINE)
				make_sparkles(world_list, Rect2(p.x - 30, p.y - 32, 60, 56), 2)
			lv_hits.append({"rect": Rect2(p.x - 48, p.y - 46, 96, 140), "l": l})
		y += lv.size() * step + 36.0
	ui_panel(world_list, Rect2(0, y, 383, 96), BLUE, GOLD, 18, 4)
	lab(world_list, "Stagione 2", Rect2(14, y + 8, 355, 40), 28, GOLDF, HORIZONTAL_ALIGNMENT_CENTER, true)
	lab(world_list, "Arriverà prossimamente", Rect2(14, y + 52, 355, 30), 16, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, true)
	y += 120.0
	list_max = maxf(0.0, y - list_clip.size.y)
	# si apre sul prossimo livello da giocare
	if keep_off == 0.0 and focus_y > 360.0:
		keep_off = 300.0 - focus_y
	list_off = clampf(keep_off, -list_max, 0.0)
	keep_off = 0.0
	world_list.position.y = list_off


const DIFFN := ["Facile", "Medio", "Alta"]


func diff_now() -> int:
	return int(cfg.get_value("game", "diff", 1))


func _next_diff() -> void:
	play("tap")
	cfg.set_value("game", "diff", (diff_now() + 1) % 3)
	cfg.save("user://settings.cfg")
	go("hub", true)


func level_unlocked(id: String) -> bool:
	if unlock_all():
		return true
	var prev = null
	for l in data.levels:
		if str(l.id) == id:
			if int(l.n) <= 1:
				return true
			return prev != null and stars_of(str(prev.id)) >= 1
		if int(l.world) == int(id.split("-")[0]):
			prev = l
	return false


func level_tap(l) -> void:
	play("tap")
	var id := str(l.id)
	if PLAYABLE.has(id) and level_unlocked(id):
		if is_boss_level(id) and not bool(save.get_value("story", "bq" + id, false)):
			save.set_value("story", "bq" + id, true)
			save.save("user://save.cfg")
			var wn := int(id.split("-")[0])
			var q: Array = story.bossq[str(wn)]
			var bn := str(data.worlds[wn - 1].boss)
			story_show([{"tag": "Il boss del mondo %d" % wn, "title": bn, "text": str(q[0]), "boss": bn, "btn": "Combatti!"}], func(): start_level(id))
			return
		start_level(id)
	elif PLAYABLE.has(id):
		say("Prima completa il livello precedente.")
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


func _next_style() -> void:
	play("tap")
	var ks := Sty.STYLES.keys()
	apply_style(ks[(ks.find(style_name) + 1) % ks.size()])
	cfg.set_value("ui", "style", style_name)
	cfg.save("user://settings.cfg")
	go("settings", true)


func _soon(what: String) -> void:
	play("tap")
	say("%s arriva presto nella versione Godot." % what)


func _tab(i: int) -> void:
	play("tap")
	stub_tab = i
	go("stub", true)


var set_mode := 0


func _set_mode(i: int) -> void:
	play("tap")
	set_mode = i
	go("settings", true)


func build_help(s: Control) -> void:
	header(s, "Come si gioca", "", "home")
	var txt := "• Tocca una tua unità, poi una casella chiara per muoverti e una nemica per attaccare. Poi «Fine turno».\n• Il meteo cambia vento, pioggia e nebbia: guarda la previsione in alto a sinistra.\n• Tieni le stazioni, raggiungi il faro o sconfiggi i nemici: l'obiettivo è nella barra sopra.\n• Aiuti: Cielo sereno, Cura e Rinforzo si usano dal tasto «Aiuti».\n• Ostaggio: libera il prigioniero avvicinandoti e portalo alla casella dorata.\n• Doma: con una bestia quasi sconfitta accanto, 3 monete e diventa tua alleata.\n• Missioni silenziose: «?» guardia vicina, «!» ti scopre al prossimo passo.\n• Le unità salgono di grado con le uccisioni: lo vedi in Arsenale.\n• Sfida: forzieri, giornaliera, Torre, Settimana, Infinita e livelli segreti."
	var d := lab(s, txt, Rect2(30, 170, 351, 560), 15, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, true)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gold_button(s, Rect2(70, 740, 271, 52), "", "Campo di prova guidato", start_tut)


func build_backup(s: Control) -> void:
	header(s, "Salvataggio", "", "home")
	var d := lab(s, "Copia il codice e conservalo (un messaggio a te stesso, ad esempio). Per ripristinare su un altro telefono, copia il codice e premi «Incolla codice».", Rect2(30, 180, 351, 150), 15, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gold_button(s, Rect2(70, 350, 271, 56), "", "Copia codice", _backup_copy)
	gold_button(s, Rect2(70, 420, 271, 56), "", "Incolla codice", _backup_paste)


func _backup_copy() -> void:
	play("tap")
	var f := FileAccess.open("user://save.cfg", FileAccess.READ)
	if f == null:
		say("Nessun salvataggio da copiare.")
		return
	DisplayServer.clipboard_set("ISOLE1:" + Marshalls.utf8_to_base64(f.get_as_text()))
	say("Codice copiato negli appunti.")


func _backup_paste() -> void:
	play("tap")
	var cb := DisplayServer.clipboard_get().strip_edges()
	if not cb.begins_with("ISOLE1:"):
		say("Negli appunti non c'è un codice valido.")
		return
	var txt := Marshalls.base64_to_utf8(cb.substr(7))
	var test := ConfigFile.new()
	if txt == "" or test.parse(txt) != OK:
		say("Codice rovinato: ripristino annullato.")
		return
	var f := FileAccess.open("user://save.cfg", FileAccess.WRITE)
	f.store_string(txt)
	f.close()
	save.load("user://save.cfg")
	say("Salvataggio ripristinato.")


# ------------------------------------------------------------------ password per sbloccare i livelli
# tastiera disegnata dal gioco: quella del telefono non si apre bene dentro l'app
const PW_HASH := "998fdffd9826ea03600309a1c5780ef779cf32ac5adbc486ab86fd4b2e50f8ee"
var pw_txt := ""
var pw_lab: Label = null


func build_password(s: Control) -> void:
	header(s, "Password", "", "settings")
	taps[-1].cb = _set_mode.bind(0)
	lab(s, "Scrivi la password per aprire tutti i livelli.", Rect2(40, 150, 331, 44), 16, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
	Sty.panel(s, Rect2(60, 206, 291, 64), Color(0.03, 0.14, 0.30, 0.92), Color(1, 0.85, 0.4, 0.8), 18, 3)
	pw_lab = lab(s, "", Rect2(66, 210, 279, 56), 28, Color(1, 0.95, 0.65))
	pw_show()
	var y := 300.0
	for row in ["1234567890", "qwertyuiop", "asdfghjkl", "zxcvbnm"]:
		var n: int = row.length()
		var x0: float = 205.5 - n * 16.0
		for i in n:
			pw_key(s, Rect2(x0 + i * 32.0 + 1.0, y, 30, 50), row[i], pw_add.bind(row[i]))
		y += 58.0
	gold_button(s, Rect2(52, y + 10, 145, 54), "", "Cancella", pw_del)
	gold_button(s, Rect2(214, y + 10, 145, 54), "", "OK", pw_ok)


func pw_key(s: Control, r: Rect2, t: String, cb: Callable) -> void:
	var h := Control.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.position = r.position
	h.size = r.size
	h.pivot_offset = r.size / 2.0
	s.add_child(h)
	Sty.panel(h, Rect2(Vector2.ZERO, r.size), Color(0.10, 0.34, 0.62), Color(1, 0.85, 0.4, 0.75), 9, 2)
	lab(h, t, Rect2(0, 0, r.size.x, r.size.y), 21, Color(1, 1, 1))
	taps.append({"rect": r.grow_individual(1, 4, 1, 4), "cb": cb, "node": h})


func pw_show() -> void:
	pw_lab.text = pw_txt if pw_txt != "" else "· · · · ·"


func pw_add(c: String) -> void:
	if pw_txt.length() < 12:
		pw_txt += c
		play("tap")
		pw_show()


func pw_del() -> void:
	pw_txt = pw_txt.left(-1)
	play("tap")
	pw_show()


func pw_ok() -> void:
	if pw_txt.to_lower().sha256_text() != PW_HASH:
		pw_txt = ""
		pw_show()
		say("Password sbagliata.")
		return
	cfg.set_value("dev", "unlock_pw", true)
	cfg.save("user://settings.cfg")
	set_mode = 0
	go("settings", true)
	say("Tutti i livelli sono aperti!")


# tastiera vera, per chi gioca dal computer
func _unhandled_key_input(ev: InputEvent) -> void:
	if cur != "settings" or set_mode != 3 or not ev is InputEventKey or not ev.pressed:
		return
	if ev.keycode == KEY_BACKSPACE:
		pw_del()
	elif ev.keycode == KEY_ENTER or ev.keycode == KEY_KP_ENTER:
		pw_ok()
	else:
		var c := char(ev.unicode).to_lower() if ev.unicode > 32 and ev.unicode < 127 else ""
		if c != "":
			pw_add(c)


func build_settings(s: Control) -> void:
	if set_mode == 1:
		build_help(s)
		return
	if set_mode == 2:
		build_backup(s)
		return
	if set_mode == 3:
		build_password(s)
		return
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
	lab(s, "Effetti sonori e musica.", Rect2(40, 244, 331, 18), 12, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
	gold_button(s, Rect2(70, 262, 271, 52), "", "Stile grafico: " + style_name, _next_style)
	gold_button(s, Rect2(70, 328, 271, 52), "", "Come si gioca", _set_mode.bind(1))
	gold_button(s, Rect2(70, 392, 271, 52), "", "Salvataggio", _set_mode.bind(2))
	var ua := gold_button(s, Rect2(70, 520, 271, 52), "", "Sblocca tutti i livelli: " + ("sì" if unlock_all() else "no"), func(): pass)
	taps.pop_back()
	taps.append({"rect": Rect2(70, 520, 271, 52), "cb": func():
		if not unlock_all():
			pw_txt = ""
			_set_mode(3)
			return
		cfg.set_value("dev", "unlock_pw", false)
		cfg.save("user://settings.cfg")
		go("settings", true), "node": ua})
	gold_button(s, Rect2(70, 134, 271, 46), "", "Pubblicità di prova: " + ("sì" if ads_on() else "no"), _toggle_ads)
	var bg := gold_button(s, Rect2(70, 456, 271, 52), "", "Testi grandi: " + ("sì" if bool(cfg.get_value("ui", "big", false)) else "no"), func(): pass)
	taps.pop_back()
	taps.append({"rect": Rect2(70, 456, 271, 52), "cb": func():
		cfg.set_value("ui", "big", not bool(cfg.get_value("ui", "big", false)))
		cfg.save("user://settings.cfg")
		go("settings", true), "node": bg})
	var lg := gold_button(s, Rect2(70, 584, 271, 52), "", "Lingua: " + ("English" if TrEN.cur == "en" else "Italiano"), func(): pass)
	taps.pop_back()
	taps.append({"rect": Rect2(70, 584, 271, 52), "cb": func():
		cfg.set_value("ui", "lang", "it" if TrEN.cur == "en" else "en")
		cfg.save("user://settings.cfg")
		TrEN.apply(true)
		go("settings", true), "node": lg})
	gold_button(s, Rect2(70, 648, 271, 52), "", "Invita un amico", _invite)
	if Shared.notif_available():
		var nb := gold_button(s, Rect2(70, 710, 271, 52), "", "Promemoria: " + ("sì" if bool(save.get_value("notif", "on", false)) else "no"), func(): pass)
		taps.pop_back()
		taps.append({"rect": Rect2(70, 710, 271, 52), "cb": _toggle_notif, "node": nb})
	lab(s, "Questa è la versione in Godot (3D) del gioco: la sto costruendo un livello alla volta. I progressi di questa versione si salvano a parte dal gioco normale.", Rect2(40, 708 if not Shared.notif_available() else 768, 331, 50), 11, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
	lab(s, VERSION, Rect2(40, 780 if not Shared.notif_available() else 820, 331, 24), 13, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_CENTER, true)


# ------------------------------------------------------------------ input
func _process(delta: float) -> void:
	if cur == "hub" and hub_tab == "sfida" and not chest_tl.is_empty():
		chest_acc += delta
		if chest_acc >= 1.0:
			chest_acc = 0.0
			var now := int(Time.get_unix_time_from_system())
			for c in chest_tl:
				var left: int = int(c.rt) - now
				if left <= 0:
					go("hub", true)
					return
				(c.lbl as Label).text = _fmt_left(left)
	if absf(list_vel) > 12.0 and not dragging and world_list != null:
		scroll_list(list_vel * delta)
		list_vel *= exp(-2.6 * delta)
		if (list_off >= 0.0 and list_vel > 0.0) or (list_off <= -list_max and list_vel < 0.0):
			list_vel = 0.0
	elif not dragging:
		list_vel = 0.0
	t_all += delta
	fire_t -= delta
	if fire_t <= 0.0:
		fire_t = randf_range(0.35, 1.5)
		bursts.restart()
		bursts.emitting = true
	if smoke_s != null:
		smoke_s.position.x = sin(t_all * 0.6) * 3.0
		smoke_s.modulate.a = 0.9 + 0.1 * sin(t_all * 0.9)
	glow.modulate.a = 0.38 + 0.2 * sin(t_all * 7.0) + 0.1 * sin(t_all * 17.0) + (0.25 if fire_t > 1.2 else 0.0)
	glow.scale = Vector2(1.5 + 0.1 * sin(t_all * 5.0), 0.9 + 0.08 * sin(t_all * 8.0))
	Engine.max_fps = 60


var finger := -1
var finger_pos := Vector2.ZERO
var finger_ms := 0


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
	# nei menu conta un dito solo
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag:
		if ev is InputEventScreenTouch and ev.pressed and (finger < 0 or Time.get_ticks_msec() - finger_ms > 4000):
			finger = ev.index
			finger_pos = ev.position
		if ev.index != finger:
			return
		finger_ms = Time.get_ticks_msec()
	if ev is InputEventScreenTouch:
		pos = ev.position
		down = ev.pressed
		up = not ev.pressed
		if up:
			finger = -1
	elif ev is InputEventScreenDrag:
		pos = ev.position
		rel = ev.position - finger_pos
		finger_pos = ev.position
		mv = true
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		pos = ev.position
		down = ev.pressed
		up = not ev.pressed
	elif ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		pos = ev.position
		rel = ev.relative
		mv = true
	elif ev is InputEventMouseButton and (cur == "worlds" or (cur == "hub" and hub_tab == "camp")):
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			scroll_list(40.0)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			scroll_list(-40.0)
		return
	if ui_k != 1.0 and not story_on:
		pos = (pos - Vector2(411.0 * (1.0 - ui_k) / 2.0, 0)) / ui_k
		rel /= ui_k
	if down:
		if not music.playing and not muted:
			music.play()
		press_pos = pos
		dragging = false
		list_vel = 0.0
		press_list = (cur == "worlds" or (cur == "hub" and (hub_tab == "camp" or hub_tab == "imprese" or hub_tab == "arsenale"))) and list_clip.has_point(pos)
	elif mv:
		if pos.distance_to(press_pos) > 12.0:
			dragging = true
		if dragging and press_list:
			scroll_list(rel.y)
			var now := Time.get_ticks_msec()
			var dt := maxf(0.008, float(now - last_mv_ms) / 1000.0)
			last_mv_ms = now
			list_vel = lerpf(list_vel, clampf(rel.y / dt, -4000.0, 4000.0), 0.5)
	elif up:
		if dragging:
			dragging = false
			if not press_list or Time.get_ticks_msec() - last_mv_ms > 160:
				list_vel = 0.0
			return
		on_tap(pos)


func scroll_list(dy: float) -> void:
	list_off = clampf(list_off + dy, -list_max, 0.0)
	if world_list != null:
		world_list.position.y = list_off


func on_tap(pos: Vector2) -> void:
	if story_on:
		story_tap(pos)
		return
	if cur == "worlds" and list_clip.has_point(pos):
		world_tap(pos.y - list_clip.position.y - list_off)
		return
	if cur == "hub" and hub_tab == "camp" and list_clip.has_point(pos):
		var c := Vector2(pos.x - list_clip.position.x, pos.y - list_clip.position.y - list_off)
		for h in lv_hits:
			if (h.rect as Rect2).has_point(c):
				if h.has("cb"):
					(h.cb as Callable).call()
				else:
					level_tap(h.l)
				return
		return
	if cur == "hub" and (hub_tab == "imprese" or hub_tab == "arsenale") and list_clip.has_point(pos):
		var c2 := Vector2(pos.x - list_clip.position.x, pos.y - list_clip.position.y - list_off)
		for h in ach_hits:
			if (h.rect as Rect2).has_point(c2):
				(h.cb as Callable).call()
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


# ------------------------------------------------------------------ schede di storia
const BOSSK := {"Capitano Burrasca": "burrasca", "Signora della Nebbia": "nebbia", "Re del Vulcano": "vulcano", "Ammiraglio Fulmine": "fulmine", "Druido Antico": "druido", "Regina del Gelo": "gelo", "Signore dei Tuoni": "tuoni", "Re delle Maree": "maree", "Titano di Magma": "titano", "Signore dei Venti": "venti"}
var story := {}
var story_on := false
var story_layer: Control
var story_cards: Array = []
var story_i := 0
var story_done: Callable
var story_btn := Rect2(96, 700, 219, 54)
var lvj := {}


func is_boss_level(id: String) -> bool:
	if lvj.is_empty():
		var f := FileAccess.open("res://data/levels.json", FileAccess.READ)
		lvj = JSON.parse_string(f.get_as_text())
	return lvj.has(id) and str(lvj[id].get("goal", {}).get("t", "")) == "boss"


func story_show(cards: Array, done: Callable) -> void:
	story_cards = cards
	story_i = 0
	story_done = done
	story_on = true
	_story_draw()


func _story_draw() -> void:
	if story_layer != null:
		story_layer.queue_free()
	story_layer = Control.new()
	story_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_layer.size = Vector2(411, 891)
	add_child(story_layer)
	move_child(story_layer, get_child_count() - 2)
	var c: Dictionary = story_cards[story_i]
	var dim := ColorRect.new()
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0.02, 0.05, 0.09, 0.82)
	dim.size = Vector2(411, 891)
	story_layer.add_child(dim)
	var top := 120.0
	var pn := ui_panel(story_layer, Rect2(26, top, 359, 640), BLUE, GOLD, 26, 4)
	var y := top + 18.0
	lab(story_layer, str(c.tag), Rect2(40, y, 331, 24), 16, GOLDF, HORIZONTAL_ALIGNMENT_CENTER, true)
	y += 30.0
	if c.has("choices"):
		lab(story_layer, str(c.title), Rect2(40, y + 6, 331, 40), 28, Color(1, 0.93, 0.6), HORIZONTAL_ALIGNMENT_CENTER, true)
		var tt := lab(story_layer, str(c.text), Rect2(46, y + 50, 319, 50), 15, Color(0.85, 0.95, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
		tt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		for i in 3:
			var r := Rect2(44, y + 120 + i * 148, 323, 136)
			var on := i == diff_now()
			ui_panel(story_layer, r, Color(0.1, 0.32, 0.62) if on else Color(0.07, 0.22, 0.45), GOLD if on else Color(0.4, 0.55, 0.8), 18, 4)
			lab(story_layer, str(c.choices[i].t), Rect2(r.position.x, r.position.y + 8, r.size.x, 34), 26, GOLDF, HORIZONTAL_ALIGNMENT_CENTER, true)
			var dl := lab(story_layer, str(c.choices[i].d), Rect2(r.position.x + 12, r.position.y + 44, r.size.x - 24, 60), 15, Color(1, 1, 1, 0.92), HORIZONTAL_ALIGNMENT_CENTER, true)
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lab(story_layer, "Perle ×%s" % ["0,6", "1", "1,5"][i], Rect2(r.position.x, r.position.y + 106, r.size.x, 24), 13, Color(0.8, 0.93, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
		return
	var bk: String = str(BOSSK.get(str(c.get("boss", "")), ""))
	var art := "boss_%s_%s" % [bk, str(c.get("mood", "normale"))]
	if bk != "" and ResourceLoader.exists("res://art/%s.webp" % art):
		var tr := TextureRect.new()
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.texture = load("res://art/%s.webp" % art)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = Vector2(88, y)
		tr.size = Vector2(235, 235)
		story_layer.add_child(tr)
		y += 245.0
	elif str(c.get("art", "")) != "" and ResourceLoader.exists("res://art/%s.webp" % str(c.art)):
		var tr2 := TextureRect.new()
		tr2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr2.texture = load("res://art/%s.webp" % str(c.art))
		tr2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr2.position = Vector2(48, y)
		tr2.size = Vector2(315, 235)
		story_layer.add_child(tr2)
		y += 245.0
	elif str(c.get("icon", "")) == "rosa":
		var rs := star_poly(Vector2(205, y + 100), 90, true)
		story_layer.add_child(rs)
		y += 210.0
	else:
		y += 110.0
	lab(story_layer, str(c.title), Rect2(40, y, 331, 40), 28, Color(1, 0.93, 0.6), HORIZONTAL_ALIGNMENT_CENTER, true)
	y += 48.0
	var th: float = 130.0 if str(c.get("text2", "")) != "" else 700.0 - y - 10.0
	var tl := lab(story_layer, str(c.text), Rect2(46, y, 319, th), 17, Color(0.95, 0.98, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if str(c.get("text2", "")) != "":
		var t2 := lab(story_layer, str(c.text2), Rect2(46, y + th + 4, 319, 80), 16, Color(1, 0.9, 0.7), HORIZONTAL_ALIGNMENT_CENTER, true)
		t2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if c.has("choices"):
		return
	var b := gold_button(story_layer, story_btn, "", str(c.get("btn", "Avanti")), func(): pass)
	taps.pop_back()


func story_tap(pos: Vector2) -> void:
	var cc: Dictionary = story_cards[story_i]
	if cc.has("choices"):
		for i in 3:
			if Rect2(44, 288 + i * 148, 323, 136).has_point(pos):
				cfg.set_value("game", "diff", i)
				cfg.set_value("game", "diff_set", true)
				cfg.save("user://settings.cfg")
				play("tap")
				story_i = story_cards.size()
				story_on = false
				if story_layer != null:
					story_layer.queue_free()
					story_layer = null
				story_done.call()
				if not bool(save.get_value("tut", "prova", false)):
					start_tut()
					return
				go("hub", true)
				return
		return
	if not story_btn.has_point(pos):
		return
	play("tap")
	story_i += 1
	if story_i < story_cards.size():
		_story_draw()
		return
	story_on = false
	if story_layer != null:
		story_layer.queue_free()
		story_layer = null
	story_done.call()


# schede dopo una vittoria: boss sconfitto, fine del mondo, cartello Stagione 2
func story_pending() -> void:
	var pend: Array = save.get_value("story", "pend", [])
	if pend.is_empty():
		return
	save.set_value("story", "pend", [])
	save.save("user://save.cfg")
	var cards: Array = []
	for id in pend:
		var wn := int(str(id).split("-")[0])
		if is_boss_level(str(id)) and not bool(save.get_value("story", "bd%d" % wn, false)):
			save.set_value("story", "bd%d" % wn, true)
			var bn := str(data.worlds[wn - 1].boss)
			cards.append({"tag": "Boss sconfitto", "title": bn, "text": str(story.bossq[str(wn)][1]), "boss": bn, "mood": "stanca", "btn": "Continua"})
		var all := true
		for l in data.levels:
			if int(l.world) == wn and stars_of(str(l.id)) < 1:
				all = false
		if all and not bool(save.get_value("story", "ew%d" % wn, false)):
			save.set_value("story", "ew%d" % wn, true)
			var e: Array = story.epi[str(wn)]
			cards.append({"tag": "Mondo %d completato" % wn, "title": "%d/10 schegge della Rosa dei Venti" % wn, "text": str(e[0]), "text2": str(e[1]), "icon": "rosa", "art": "storia_rosa", "btn": "Avanti" if wn < 10 else "Continua"})
			if wn == 10:
				cards.append({"tag": "Stagione 1 completata", "title": "Stagione 2", "text": "Arriverà prossimamente. Il vento ha ancora strade da mostrarci.", "icon": "rosa", "btn": "Ok"})
	save.save("user://save.cfg")
	if not cards.is_empty():
		story_show(cards, func(): pass)


func world_story_check() -> void:
	if story_on or cur != "hub" or hub_tab != "camp" or Engine.has_meta("menu_to"):
		return
	var w = data.worlds[world_sel - 1]
	var k0 := "w%d" % world_sel
	if bool(save.get_value("story", k0, false)):
		return
	save.set_value("story", k0, true)
	save.save("user://save.cfg")
	var cl: Array = [{"tag": "Mondo %d" % world_sel, "title": str(w.name), "text": str(w.story), "boss": "", "art": "storia_mondo_%d" % int(w.id), "btn": "Avanti"}]
	if not bool(cfg.get_value("game", "diff_set", false)):
		cl.append({"tag": "Prima di partire", "title": "Scegli la difficoltà", "text": "Vale per tutta la campagna. Potrai cambiarla dal menu.", "choices": [{"t": "Facile", "d": "Il nemico sbaglia di più e ti mostra le mosse che farà. Per imparare con calma."}, {"t": "Medio", "d": "La sfida di base: il nemico è attento ma non perfetto."}, {"t": "Alta", "d": "Nemici più forti, rinforzi e nessun errore. Per chi vuole davvero sfidarsi."}]})
	story_show(cl, func(): pass)


func _invite() -> void:
	play("tap")
	var r := Shared.share_text("Ti invito a giocare a Isole al Vento: un gioco di strategia a turni dove il meteo decide la battaglia! " + Shared.GAME_URL)
	if r == 2:
		say("Testo copiato: incollalo in un messaggio.")


func _gift_missions(s: Control) -> void:
	var d := Shared.dm_ensure(save)
	ui_panel(s, Rect2(14, 510, 383, 154), BLUE, GOLD, 16, 3)
	lab(s, "Missioni di oggi", Rect2(26, 513, 230, 22), 16, GOLDF, HORIZONTAL_ALIGNMENT_LEFT)
	lab(s, "3 su 3: bonus +%d perle" % Shared.MBONUS, Rect2(196, 515, 190, 20), 11, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 3:
		var mdf := Shared.dm_def(str(d.ids[i]))
		var got := mini(int(d.p.get(str(mdf.k), 0)), int(mdf.t))
		var y := 540.0 + i * 40.0
		var done: bool = int(d.c[i]) == 1
		var ready := Shared.dm_ready(save, i)
		lab(s, str(mdf.x), Rect2(24, y, 250, 20), 13, Color(1, 1, 1, 0.5 if done else 1.0), HORIZONTAL_ALIGNMENT_LEFT)
		var bb := ColorRect.new()
		bb.color = Color(0, 0.1, 0.2, 0.6)
		bb.position = Vector2(24, y + 22)
		bb.size = Vector2(160, 8)
		bb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.add_child(bb)
		var bf := ColorRect.new()
		bf.color = Color(1.0, 0.85, 0.25)
		bf.position = bb.position
		bf.size = Vector2(160.0 * float(got) / float(mdf.t), 8)
		bf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.add_child(bf)
		lab(s, "%d/%d" % [got, int(mdf.t)], Rect2(190, y + 17, 60, 18), 11, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_LEFT)
		var br := Rect2(290, y + 1, 96, 32)
		if done:
			lab(s, "✓ Ritirata", br, 13, Color(0.6, 0.92, 0.65))
		elif ready:
			pill(s, br, "Ritira +%d" % int(mdf.r), true, 13, _claim_dm.bind(i))
		else:
			tex_at(s, ico("res://art/premi/perla.webp"), Rect2(br.position.x + 16, br.position.y + 5, 22, 22))
			lab(s, "+%d" % int(mdf.r), Rect2(br.position.x + 42, br.position.y, 44, 32), 16, Color(1, 0.92, 0.55), HORIZONTAL_ALIGNMENT_LEFT)


func _claim_dm(i: int) -> void:
	var r := Shared.dm_claim(save, i)
	if r > 0:
		play("tap")
		say("Missione completata: +%d perle" % r)
		go("hub", true)


func _toggle_notif() -> void:
	play("tap")
	var on := not bool(save.get_value("notif", "on", false))
	save.set_value("notif", "on", on)
	save.set_value("notif", "asked", true)
	save.save("user://save.cfg")
	if on:
		Shared.notif_schedule(save)
	else:
		Shared.notif_clear()
	go("settings", true)


func start_tut() -> void:
	save.set_value("tut", "prova", true)
	save.save("user://save.cfg")
	Engine.set_meta("level_def", Shared.tut_def())
	start_level("lab")
