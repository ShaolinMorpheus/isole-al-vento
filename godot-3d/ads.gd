class_name Ads
extends CanvasLayer
## Pubblicità DI PROVA: nessun annuncio vero e nessuna rete. Serve a decidere dove metterla.
## Quando si passerà ad AdMob basta sostituire video() e banner(): i punti del gioco che le chiamano restano uguali.

const DAY_PEARLS := 3          # video al giorno per le perle
const PEARLS := 15
const SKIN_VIDEOS := 3         # video per sbloccare uno stendardo
const BANNER_H := 56.0
const INTER_EVERY := 4         # annuncio intero: ogni 4 partite finite ...
const INTER_GAP := 180.0       # ... e mai prima di 3 minuti dall'ultimo

static var last_inter := 0.0
static var ended := 0
var font: Font = load("res://font/fredoka.ttf")
var box: Control
var hits: Array = []
var secs := 0.0
var left := 0.0
var playing := false
var reward := false
var done_cb: Callable
var bar: ColorRect
var tl: Label
var art: Control


static func on() -> bool:
	var c := ConfigFile.new()
	c.load("user://settings.cfg")
	return bool(c.get_value("ads", "test", true))


static func set_on(v: bool) -> void:
	var c := ConfigFile.new()
	c.load("user://settings.cfg")
	c.set_value("ads", "test", v)
	c.save("user://settings.cfg")


static func used_today(c: ConfigFile, k: String) -> int:
	return int(c.get_value("ads", k + "_n", 0)) if str(c.get_value("ads", k + "_d", "")) == Shared.today() else 0


static func use_today(c: ConfigFile, k: String) -> void:
	c.set_value("ads", k + "_n", used_today(c, k) + 1)
	c.set_value("ads", k + "_d", Shared.today())


# video a premio: il premio arriva solo se lo si guarda fino in fondo
static func video(parent: Node, what: String, cb: Callable) -> void:
	var a := Ads.new()
	parent.add_child(a)
	a.done_cb = cb
	a._play(what, 5.0, true)


# annuncio intero tra un livello e l'altro; cb parte comunque
static func inter(parent: Node, cb: Callable) -> void:
	ended += 1
	var now := Time.get_ticks_msec() / 1000.0
	if not on() or ended < INTER_EVERY or now - last_inter < INTER_GAP:
		cb.call()
		return
	ended = 0
	last_inter = now
	var a := Ads.new()
	parent.add_child(a)
	a.done_cb = cb
	a._play("Annuncio tra un livello e l'altro", 3.0, false)


# riquadro con due pulsanti: guarda il video / no grazie
static func ask(parent: Node, title: String, text: String, yes: String, cb: Callable) -> void:
	var a := Ads.new()
	parent.add_child(a)
	a.done_cb = cb
	a._ask(title, text, yes)


static func banner(parent: Control) -> void:
	var f: Font = load("res://font/fredoka.ttf")
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.09, 0.13, 0.96)
	bg.position = Vector2.ZERO        # in alto: si nota ma non sta vicino ai pulsanti
	bg.size = Vector2(411, BANNER_H)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bg)
	var b := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.93, 0.95, 0.97)
	sb.set_corner_radius_all(6)
	b.add_theme_stylebox_override("panel", sb)
	b.position = Vector2(45.5, 3)
	b.size = Vector2(320, 50)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(b)
	for d in [["Annuncio", Rect2(6, 4, 62, 15), 10, Color(1, 1, 1), Color(0.95, 0.65, 0.1)], ["Spazio pubblicitario di prova", Rect2(10, 20, 300, 24), 16, Color(0.15, 0.22, 0.3), Color(0, 0, 0, 0)]]:
		var l := Label.new()
		l.text = d[0]
		l.position = d[1].position
		l.add_theme_font_override("font", f)
		l.add_theme_font_size_override("font_size", d[2])
		l.add_theme_color_override("font_color", d[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var lb := StyleBoxFlat.new()
		lb.bg_color = d[4]
		lb.set_corner_radius_all(4)
		l.add_theme_stylebox_override("normal", lb)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
		l.size = d[1].size


func _init() -> void:
	layer = 60


func _panel(r: Rect2, col: Color, rad: int, border := Color(0, 0, 0, 0), bw := 0) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(rad)
	sb.border_color = border
	sb.set_border_width_all(bw)
	p.add_theme_stylebox_override("panel", sb)
	p.position = r.position
	p.size = r.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(p)
	return p


func _lab(t: String, r: Rect2, fs: int, col := Color(1, 1, 1)) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = r.position
	l.custom_minimum_size = Vector2(r.size.x, 0)
	l.size = r.size
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)
	l.size = r.size
	return l


func _btn(t: String, r: Rect2, col: Color, tcol: Color, cb: Callable) -> void:
	_panel(r, col, 16, Color(0.45, 0.28, 0.05), 3)
	_lab(t, r, 19, tcol)
	hits.append({"r": r, "cb": cb})


func _clear(col: Color) -> void:
	hits = []
	if box != null:
		box.queue_free()
	box = Control.new()
	box.size = Vector2(411, 891)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(box)
	var d := ColorRect.new()
	d.color = col
	d.position = Vector2(-600, -600)
	d.size = Vector2(1700, 2200)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(d)


func _ask(title: String, text: String, yes: String) -> void:
	_clear(Color(0, 0.04, 0.08, 0.72))
	_panel(Rect2(30, 290, 351, 300), Color(0.09, 0.3, 0.56), 26, Color(0.95, 0.75, 0.25), 4)
	_lab(title, Rect2(44, 304, 323, 40), 26, Color(1, 0.9, 0.5))
	_lab(text, Rect2(50, 350, 311, 100), 17)
	_btn(yes, Rect2(56, 462, 299, 54), Color(1.0, 0.8, 0.25), Color(0.22, 0.12, 0.02), func():
		box.visible = false
		var cb := done_cb
		done_cb = Callable()
		queue_free()
		cb.call())
	var no := Rect2(120, 528, 171, 44)
	_lab("No, grazie", no, 17, Color(0.85, 0.93, 1))
	hits.append({"r": no, "cb": queue_free})


func _play(what: String, dur: float, rew: bool) -> void:
	secs = dur
	left = dur
	reward = rew
	playing = true
	_clear(Color(0.03, 0.05, 0.08, 1))
	_lab("PUBBLICITÀ DI PROVA", Rect2(20, 60, 371, 26), 15, Color(1, 0.8, 0.3))
	_panel(Rect2(40, 200, 331, 331), Color(0.1, 0.2, 0.32), 26, Color(0.3, 0.5, 0.7), 3)
	art = Control.new()
	art.position = Vector2(205, 365)
	box.add_child(art)
	for i in 3:
		var p := Polygon2D.new()
		var pts := PackedVector2Array()
		for k in 4:
			var a := TAU * k / 4.0
			pts.append(Vector2(cos(a), sin(a)) * (110.0 - i * 30.0))
			pts.append(Vector2(cos(a + TAU / 8.0), sin(a + TAU / 8.0)) * (34.0 - i * 9.0))
		p.polygon = pts
		p.color = [Color(0.95, 0.72, 0.2), Color(1, 0.88, 0.5), Color(0.2, 0.45, 0.75)][i]
		p.rotation = i * TAU / 8.0
		art.add_child(p)
	_lab("Qui andrà il video dello sponsor", Rect2(40, 540, 331, 30), 17)
	_lab(what, Rect2(40, 574, 331, 50), 18, Color(1, 0.9, 0.5))
	_panel(Rect2(56, 650, 299, 14), Color(1, 1, 1, 0.15), 7)
	bar = ColorRect.new()
	bar.color = Color(1, 0.8, 0.25)
	bar.position = Vector2(58, 652)
	bar.size = Vector2(0, 10)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bar)
	tl = _lab("", Rect2(40, 672, 331, 28), 16)
	if rew:
		var r := Rect2(330, 92, 50, 44)
		_lab("X", r, 24, Color(1, 1, 1, 0.6))
		hits.append({"r": r, "cb": queue_free})


func _process(delta: float) -> void:
	if not playing:
		return
	left -= delta / maxf(0.01, Engine.time_scale)
	art.rotation += delta * 0.7
	bar.size.x = 295.0 * clampf(1.0 - left / secs, 0.0, 1.0)
	tl.text = "Ancora %d s" % int(ceil(maxf(left, 0.0)))
	if left <= 0.0:
		playing = false
		tl.text = ""
		hits = []
		_btn("Ritira il premio" if reward else "Continua", Rect2(80, 700, 251, 56), Color(1.0, 0.8, 0.25), Color(0.22, 0.12, 0.02), func():
			var cb := done_cb
			done_cb = Callable()
			queue_free()
			cb.call())


var _t0 := 0


func _input(ev: InputEvent) -> void:
	if ev is InputEventMouse or ev is InputEventScreenTouch or ev is InputEventScreenDrag:
		get_viewport().set_input_as_handled()
	var up: bool = (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed) or (ev is InputEventScreenTouch and not ev.pressed)
	if not up or Time.get_ticks_msec() - _t0 < 300 or is_queued_for_deletion():
		return
	for h in hits:
		if (h.r as Rect2).has_point(ev.position):
			_t0 = Time.get_ticks_msec()
			(h.cb as Callable).call()
			return


func _ready() -> void:
	_t0 = Time.get_ticks_msec()
