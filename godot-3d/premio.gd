class_name Premio
extends CanvasLayer
## Apertura di un premio: il forziere trema, si apre, escono raggi e ricompense. Un tocco per saltare, uno per chiudere.

var font: Font = load("res://font/fredoka.ttf")
var root: Control
var rays: Node2D
var img: TextureRect
var items: Array = []
var kind := ""
var cig: AudioStreamPlayer = null
var title := ""
var done_cb: Callable
var opened := false
var ready_close := false
var t0 := 0


# kind: "forziere_oro", "regalo"...   items: [[icona, numero, nome], ...]
static func apri(parent: Node, kind_: String, title_: String, items_: Array, cb: Callable) -> void:
	var p := Premio.new()
	p.kind = kind_
	p.title = title_
	p.items = items_
	p.done_cb = cb
	p.layer = 50
	parent.add_child(p)


func _lab(t: String, r: Rect2, fs: int, col: Color, par: Node) -> Label:
	var l := Label.new()
	l.text = t
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.1, 0.22, 0.95))
	l.add_theme_constant_override("outline_size", 7)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	par.add_child(l)
	l.position = r.position
	l.size = r.size
	return l


func _tex(n: String, r: Rect2, par: Node) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(n if n.begins_with("res://") else "res://art/premi/%s.webp" % n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	par.add_child(t)
	t.position = r.position
	t.size = r.size
	t.pivot_offset = r.size / 2.0
	return t


func _ready() -> void:
	t0 = Time.get_ticks_msec()
	root = Control.new()
	root.size = Vector2(411, 891)
	add_child(root)
	var d := ColorRect.new()
	d.color = Color(0.01, 0.06, 0.14, 0.0)
	d.position = Vector2(-400, -400)
	d.size = Vector2(1300, 1700)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(d)
	d.create_tween().tween_property(d, "color:a", 0.86, 0.25)
	rays = Node2D.new()
	rays.position = Vector2(205, 400)
	rays.scale = Vector2(0.01, 0.01)
	root.add_child(rays)
	for i in 12:
		var a := TAU * i / 12.0
		var pg := Polygon2D.new()
		pg.polygon = PackedVector2Array([Vector2.ZERO, Vector2(cos(a - 0.11), sin(a - 0.11)) * 420.0, Vector2(cos(a + 0.11), sin(a + 0.11)) * 420.0])
		pg.vertex_colors = PackedColorArray([Color(1, 0.88, 0.45, 0.55), Color(1, 0.8, 0.3, 0.0), Color(1, 0.8, 0.3, 0.0)])
		rays.add_child(pg)
	_lab(title, Rect2(10, 190, 391, 50), 30, Color(1, 0.9, 0.5), root)
	Shared.suono(self, "forz_tocco")
	Shared.vibra(25)
	img = _tex(kind, Rect2(95, 290, 220, 220), root)
	img.scale = Vector2(0.2, 0.2)
	var tw := img.create_tween()
	tw.tween_property(img, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): cig = Shared.suono(self, "forz_apri", -3.0, 0.0 if kind.begins_with("forz") else 0.4))
	for i in 7:
		tw.tween_property(img, "rotation", 0.09 * (1 if i % 2 else -1) * (0.5 + i * 0.12), 0.07)
	tw.tween_property(img, "rotation", 0.0, 0.05)
	tw.tween_callback(_open)


func _process(dt: float) -> void:
	rays.rotation += dt * 0.35


func _open() -> void:
	if opened:
		return
	opened = true
	var op := "res://art/premi/%s_aperto.webp" % kind
	if ResourceLoader.exists(op):
		img.texture = load(op)
	img.rotation = 0.0
	var tw := img.create_tween()
	tw.tween_property(img, "scale", Vector2(1.18, 1.18), 0.1)
	tw.tween_property(img, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	rays.create_tween().tween_property(rays, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# se si salta l'attesa, il suono riparte dal colpo del coperchio
	if cig == null or not is_instance_valid(cig):
		Shared.suono(self, "forz_apri", -3.0, 0.46)
	Shared.vibra(70)
	var sp := CPUParticles2D.new()
	sp.position = Vector2(205, 380)
	sp.amount = 46
	sp.lifetime = 1.1
	sp.one_shot = true
	sp.explosiveness = 0.95
	sp.spread = 180.0
	sp.initial_velocity_min = 120.0
	sp.initial_velocity_max = 360.0
	sp.gravity = Vector2(0, 420)
	sp.scale_amount_min = 3.0
	sp.scale_amount_max = 7.0
	sp.color = Color(1, 0.85, 0.35)
	root.add_child(sp)
	sp.emitting = true
	var n := items.size()
	var w := minf(110.0, 390.0 / maxi(1, n))
	for i in n:
		var it: Array = items[i]
		var h := Control.new()
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.size = Vector2(w, 130)
		h.pivot_offset = Vector2(w / 2.0, 50)
		root.add_child(h)
		h.position = Vector2(205.5 - w / 2.0, 360)
		h.scale = Vector2(0.01, 0.01)
		_tex(str(it[0]), Rect2(w / 2.0 - 36, 0, 72, 72), h)
		_lab("+%d" % int(it[1]), Rect2(0, 66, w, 30), 25, Color(1, 0.95, 0.65), h)
		_lab(str(it[2]), Rect2(0, 94, w, 22), 13, Color(1, 1, 1), h)
		var t2 := h.create_tween()
		t2.tween_interval(0.2 + i * 0.16)
		t2.tween_callback(func():
			Shared.suono(self, "premio", -9.0, 0.0, 1.0 + i * 0.12)
			Shared.vibra(12))
		t2.tween_property(h, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t2.parallel().tween_property(h, "position", Vector2(205.5 - n * w / 2.0 + i * w, 540), 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var l := _lab("Tocca per continuare", Rect2(10, 700, 391, 30), 17, Color(0.85, 0.95, 1), root)
	l.modulate.a = 0.0
	var t3 := l.create_tween()
	t3.tween_interval(0.5 + n * 0.16)
	t3.tween_callback(func(): ready_close = true)
	t3.tween_property(l, "modulate:a", 1.0, 0.3)


func _input(ev: InputEvent) -> void:
	if ev is InputEventMouse or ev is InputEventScreenTouch or ev is InputEventScreenDrag:
		get_viewport().set_input_as_handled()
	var up: bool = (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed) or (ev is InputEventScreenTouch and not ev.pressed)
	if not up or is_queued_for_deletion() or Time.get_ticks_msec() - t0 < 350:
		return
	if ready_close:
		var cb := done_cb
		queue_free()
		if cb.is_valid():
			cb.call()
	elif not opened:
		t0 = Time.get_ticks_msec()
		_open()
