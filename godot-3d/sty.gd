extends RefCounted
## Stili grafici condivisi tra menu e livello.

const STYLES := {
	"Classico": {"blue": Color(0.13, 0.43, 0.72, 0.96), "gold": Color(0.93, 0.72, 0.27, 1), "goldf": Color(0.99, 0.82, 0.3, 1), "poff": Color(0.1, 0.36, 0.64, 0.96), "lock": Color(0.1, 0.28, 0.5, 1), "bar": Color(0.08, 0.27, 0.5, 0.97), "toff": Color(0.16, 0.47, 0.78, 1), "back": Color(0.18, 0.5, 0.82, 1), "line": Color(0.25, 0.7, 0.95, 0.9), "empty": Color(0.1, 0.33, 0.6, 0.6), "seltxt": Color(0.22, 0.13, 0.03), "bw": 1.0, "rad": 1.0, "shadow": 0.35},
	"Vetro": {"blue": Color(0.05, 0.14, 0.26, 0.58), "gold": Color(0.8, 0.94, 1.0, 0.5), "goldf": Color(0.4, 0.82, 0.98, 0.96), "poff": Color(0.04, 0.12, 0.22, 0.5), "lock": Color(0.04, 0.1, 0.18, 0.5), "bar": Color(0.03, 0.09, 0.18, 0.78), "toff": Color(0.1, 0.22, 0.36, 0.6), "back": Color(0.06, 0.16, 0.28, 0.7), "line": Color(0.7, 0.92, 1.0, 0.45), "empty": Color(0.05, 0.14, 0.26, 0.4), "seltxt": Color(0.02, 0.12, 0.2), "bw": 0.4, "rad": 1.35, "shadow": 0.5},
	"Notte e oro": {"blue": Color(0.05, 0.08, 0.15, 0.92), "gold": Color(0.88, 0.7, 0.32, 1), "goldf": Color(0.96, 0.8, 0.38, 1), "poff": Color(0.07, 0.11, 0.2, 0.94), "lock": Color(0.05, 0.07, 0.12, 0.9), "bar": Color(0.04, 0.06, 0.12, 0.96), "toff": Color(0.09, 0.14, 0.24, 1), "back": Color(0.08, 0.12, 0.22, 1), "line": Color(0.88, 0.7, 0.32, 0.8), "empty": Color(0.05, 0.08, 0.15, 0.6), "seltxt": Color(0.16, 0.1, 0.02), "bw": 0.5, "rad": 0.75, "shadow": 0.45},
	"Bosco": {"blue": Color(0.1, 0.24, 0.17, 0.93), "gold": Color(0.78, 0.58, 0.3, 1), "goldf": Color(0.93, 0.76, 0.4, 1), "poff": Color(0.12, 0.3, 0.2, 0.95), "lock": Color(0.09, 0.2, 0.14, 0.95), "bar": Color(0.07, 0.18, 0.12, 0.97), "toff": Color(0.16, 0.36, 0.25, 1), "back": Color(0.16, 0.38, 0.26, 1), "line": Color(0.55, 0.85, 0.5, 0.85), "empty": Color(0.1, 0.24, 0.17, 0.6), "seltxt": Color(0.2, 0.12, 0.03), "bw": 0.85, "rad": 1.1, "shadow": 0.4},
}

static var cur := "Classico"
static var ST: Dictionary = STYLES["Classico"]


static func init_from_cfg() -> void:
	var cf := ConfigFile.new()
	cf.load("user://settings.cfg")
	set_style(str(cf.get_value("ui", "style", "Classico")))


static func set_style(n: String) -> void:
	cur = n
	ST = STYLES[n]


static func classic() -> bool:
	return cur == "Classico"


static func box(fill: Color, border: Color, radius: int, bw: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(maxi(1, int(round(bw * float(ST.bw)))))
	sb.set_corner_radius_all(int(radius * float(ST.rad)))
	sb.shadow_color = Color(0, 0.05, 0.1, float(ST.shadow))
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	return sb


static func panel(parent: Node, r: Rect2, fill: Color, border: Color, radius := 16, bw := 4) -> Panel:
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", box(fill, border, radius, bw))
	p.position = r.position
	p.size = r.size
	parent.add_child(p)
	return p


# riflesso chiaro nella metà alta di un riquadro
static func gloss(p: Control, sz: Vector2, radius: int, a: float) -> void:
	var g := Panel.new()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, a)
	sb.corner_radius_top_left = int(radius * float(ST.rad))
	sb.corner_radius_top_right = sb.corner_radius_top_left
	sb.corner_radius_bottom_left = mini(6, radius)
	sb.corner_radius_bottom_right = mini(6, radius)
	g.add_theme_stylebox_override("panel", sb)
	g.position = Vector2(5, 5)
	g.size = Vector2(sz.x - 10, clampf(sz.y * 0.42 - 4, 4, 46))
	p.add_child(g)
