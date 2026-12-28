class_name Avviso
extends CanvasLayer

const Sty := preload("res://sty.gd")

## Avviso che scende dall'alto (impresa sbloccata, forziere pronto...): non blocca il gioco e sparisce da solo.
## La coda resta viva anche se nel frattempo si cambia schermata.

static var coda: Array = []
static var ora: WeakRef = null


# voce: [icona, titolo, testo]
static func manda(parent: Node, voci: Array) -> void:
	coda.append_array(voci)
	avanti(parent)


static func avanti(parent: Node) -> void:
	if coda.is_empty() or (ora != null and ora.get_ref() != null):
		return
	var a := Avviso.new()
	a.layer = 45
	ora = weakref(a)
	parent.add_child(a)
	a._mostra(coda.pop_front(), parent)


func _lab(par: Node, t: String, r: Rect2, fs: int, col: Color) -> void:
	var l := Label.new()
	l.text = t
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", load("res://font/fredoka.ttf"))
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	par.add_child(l)
	l.position = r.position
	l.size = r.size


func _mostra(v: Array, parent: Node) -> void:
	var h := Control.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.size = Vector2(351, 68)
	h.pivot_offset = h.size / 2.0
	add_child(h)
	Sty.panel(h, Rect2(0, 0, 351, 68), Color(0.07, 0.27, 0.52, 0.98), Color(1, 0.84, 0.35), 20, 3)
	var im := TextureRect.new()
	im.texture = load(str(v[0]))
	im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	im.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(im)
	im.position = Vector2(12, 7)
	im.size = Vector2(54, 54)
	im.pivot_offset = Vector2(27, 27)
	if v.size() > 3:
		var gl := TextureRect.new()
		gl.texture = load("res://art/ach/%s.png" % str(v[3]))
		gl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		im.add_child(gl)
		gl.position = Vector2(10, 10)
		gl.size = Vector2(34, 34)
	_lab(h, str(v[1]), Rect2(76, 8, 264, 24), 16, Color(1, 0.88, 0.45))
	_lab(h, str(v[2]), Rect2(76, 31, 264, 28), 17, Color(1, 1, 1))
	Shared.suono(self, "avviso", -8.0)
	Shared.vibra(30)
	h.position = Vector2(30, -90)
	var tw := h.create_tween()
	tw.set_speed_scale(1.0 / maxf(0.1, Engine.time_scale))       # col turno veloce si legge comunque
	tw.tween_property(h, "position:y", 122.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(im, "scale", Vector2(1.25, 1.25), 0.12)
	tw.tween_property(im, "scale", Vector2.ONE, 0.2)
	tw.tween_interval(2.3)
	tw.tween_property(h, "position:y", -90.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		ora = null
		avanti(parent)
		queue_free())
