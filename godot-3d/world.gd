extends Node3D
## Il mondo 3D: terreno, acqua, alberi, montagne, stazioni, meteo, luci.

const GRASS_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley;
uniform vec3 c1 : source_color = vec3(0.20, 0.40, 0.11);
uniform vec3 c2 : source_color = vec3(0.32, 0.55, 0.16);
uniform vec3 dirt1 : source_color = vec3(0.42, 0.28, 0.16);
uniform vec3 dirt2 : source_color = vec3(0.30, 0.19, 0.11);
uniform float wet = 0.0;
uniform float wind = 0.15;
uniform float cloud = 0.7;
uniform vec2 wdir = vec2(1.0, 0.0);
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
		float b = h21(floor(wp.xz * 38.0));
		g *= 0.95 + 0.10 * b;
		float tuft = step(0.93, h21(floor(wp.xz * 22.0) + 7.0));
		g = mix(g, vec3(0.55, 0.75, 0.28), tuft * 0.3);
		vec2 fc = floor(wp.xz * 11.0);
		vec2 ff = fract(wp.xz * 11.0) - 0.5;
		float fl = step(0.965, h21(fc + 3.0)) * step(length(ff), 0.13);
		vec3 fcol = mix(vec3(1.0, 0.95, 0.5), vec3(1.0), step(0.5, h21(fc)));
		g = mix(g, fcol, fl * (1.0 - wet * 0.5));
		// onde di vento sull'erba
		float wv = sin(dot(wp.xz, wdir) * 2.6 - TIME * (1.5 + wind * 6.0) + vn(wp.xz * 3.0) * 3.0) * 0.5 + 0.5;
		g += vec3(0.05, 0.08, 0.0) * wv * wind;
		// ombre delle nuvole che passano
		float cl = vn(wp.xz * 0.30 + wdir * TIME * (0.05 + wind * 0.25));
		g *= 1.0 - 0.30 * smoothstep(0.50, 0.78, cl) * cloud;
		// bagnato: piu' scuro e saturo
		g = mix(g, g * vec3(0.72, 0.86, 0.9), wet);
		float e = max(abs(lp.x), abs(lp.z));
		float rim = smoothstep(0.40, 0.485, e);
		g = mix(g, g * 0.62 + vec3(0.04, 0.07, 0.0), rim);
		ALBEDO = g;
		ROUGHNESS = mix(1.0, 0.55, wet);
	} else {
		float strat = vn(vec2(wp.x * 6.0 + wp.z * 6.0, wp.y * 14.0));
		ALBEDO = mix(dirt1, dirt2, smoothstep(0.0, 1.0, -wp.y * 1.6 + strat * 0.3)) * (1.0 - 0.25 * wet);
		ROUGHNESS = 1.0;
	}
}
"""

const TREE_SHADER := """
shader_type spatial;
render_mode cull_back;
uniform float wind = 0.15;
uniform vec2 wdir = vec2(1.0, 0.0);
uniform float wet = 0.0;
varying vec3 col;
void vertex(){
	vec3 wpos = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float h = max(VERTEX.y, 0.0);
	float ph = wpos.x * 1.7 + wpos.z * 2.3;
	float s = sin(TIME * (1.6 + wind * 2.5) + ph) * (0.012 + wind * 0.07) * h * h;
	float s2 = sin(TIME * 2.9 + ph * 1.3) * (0.006 + wind * 0.035) * h;
	VERTEX.x += s * wdir.x + s2;
	VERTEX.z += s * wdir.y + s2 * 0.5;
	col = COLOR.rgb;
}
void fragment(){
	ALBEDO = col * (1.0 - 0.22 * wet);
	ROUGHNESS = mix(0.95, 0.6, wet);
}
"""

const TREE3D_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float wind = 0.15;
uniform vec2 wdir = vec2(1.0, 0.0);
uniform float wet = 0.0;
varying vec3 col;
void vertex(){
	vec3 wpos = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float h = max(VERTEX.y, 0.0);
	float ph = wpos.x * 1.7 + wpos.z * 2.3;
	float s = sin(TIME * (1.6 + wind * 2.5) + ph) * (0.01 + wind * 0.05) * h * h;
	float s2 = sin(TIME * 2.9 + ph * 1.3) * (0.004 + wind * 0.025) * h;
	VERTEX.x += s * wdir.x + s2;
	VERTEX.z += s * wdir.y + s2 * 0.5;
	col = COLOR.rgb;
}
void fragment(){
	vec4 t = texture(tex, UV);
	if (t.a < 0.45) discard;
	ALBEDO = t.rgb * min(col * 1.7, vec3(1.25)) * (1.0 - 0.22 * wet);
	ROUGHNESS = mix(0.95, 0.6, wet);
}
"""

const WATER_SHADER := """
shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
uniform vec3 deep : source_color = vec3(0.03, 0.22, 0.38);
uniform vec3 shallow : source_color = vec3(0.14, 0.58, 0.70);
uniform float rain = 0.0;
uniform float wind = 0.15;
uniform float ice = 0.0;
varying vec3 wp;
varying float shore;
float h21(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	shore = COLOR.r;
	VERTEX.y += (sin(wp.x * 5.0 + TIME * 1.6) * 0.006 + sin(wp.z * 4.0 + TIME * 1.3) * 0.005) * (1.0 + wind * 3.0);
}
void fragment(){
	float t = TIME * (0.7 + wind * 1.4);
	float dx = cos(wp.x * 7.0 + t * 1.8) * 0.35 + cos((wp.x + wp.z) * 13.0 + t * 2.7) * 0.2 + cos(wp.x * 21.0 - t * 3.3) * 0.1;
	float dz = cos(wp.z * 6.0 - t * 1.5) * 0.35 + cos((wp.z - wp.x) * 11.0 + t * 2.2) * 0.2 + cos(wp.z * 19.0 + t * 3.1) * 0.1;
	vec3 n = normalize(vec3(-dx * (0.12 + wind * 0.1), 1.0, -dz * (0.12 + wind * 0.1)));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec3 col = mix(deep, shallow, smoothstep(0.0, 0.85, shore));
	float c1 = sin(wp.x * 18.0 + t * 1.9 + sin(wp.z * 11.0 + t)) * sin(wp.z * 17.0 - t * 1.4 + sin(wp.x * 9.0 - t));
	float caus = pow(max(c1, 0.0), 6.0) * (0.2 + 0.5 * shore);
	col += vec3(0.5, 0.9, 0.95) * caus * 0.55;
	float fn = sin(wp.x * 23.0 + t * 2.0) * sin(wp.z * 21.0 - t * 1.7) * 0.5 + 0.5;
	float foam = smoothstep(0.62 + 0.18 * fn, 0.97, shore + 0.05 * sin(t * 2.0 + wp.x * 10.0));
	col = mix(col, vec3(0.94, 0.98, 1.0), foam * 0.85);
	col = mix(col, vec3(0.78, 0.9, 0.97), ice * 0.9);
	if (rain > 0.0) {
		vec2 g = wp.xz * 3.4;
		vec2 id = floor(g);
		float hh = h21(id);
		float ph = fract(TIME * 1.3 + hh);
		float d = length(fract(g) - 0.5);
		float ring = smoothstep(0.045, 0.0, abs(d - ph * 0.5)) * (1.0 - ph) * rain;
		col += vec3(ring * 0.8);
	}
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	col = mix(col, vec3(0.78, 0.93, 1.0), fres * 0.45);
	ALBEDO = col;
	ALPHA = clamp(0.84 + foam * 0.16, 0.0, 1.0);
	ROUGHNESS = 0.05;
	SPECULAR = 0.9;
}
"""

var W := 7
var H := 9
var MAP: Array = []
var tex := {}
var torches := []
var trees := {}
var tide_nodes := {}
var tide_warn := {}
var cur_nodes := []
var marks := {}
var spin_nodes := []
var pulse_mats := []
var ash_nodes := {}
var hot_nodes := {}
var warn_nodes := []
var vol_node: Node3D = null
var vol_glow: MeshInstance3D = null
var vol_mat: StandardMaterial3D = null
var vol_n := 9
var vol_smoke: CPUParticles3D = null
var pad_kind := {}
var fires := {}
var grass_mats: Array = []
var tree_mat: ShaderMaterial
var biome := 0
var tree_defs := {}
var tree_mats: Array = []
const TREE_FILES := ["pino_1", "pino_2", "pino_3", "palma_1", "palma_2", "latifoglia_1", "latifoglia_2", "spoglio_1", "bruciato_1"]


func tree_def(n: String) -> Dictionary:
	if tree_defs.has(n):
		return tree_defs[n]
	var d := {}
	var pth := "res://art/trees/albero_%s.glb" % n
	if ResourceLoader.exists(pth):
		var sc: Node = (load(pth) as PackedScene).instantiate()
		var stack: Array = [sc]
		while not stack.is_empty():
			var nd: Node = stack.pop_back()
			if nd is MeshInstance3D and d.is_empty():
				var mesh: Mesh = (nd as MeshInstance3D).mesh
				var om := mesh.surface_get_material(0) as BaseMaterial3D
				var sm := shader_mat(TREE3D_SHADER)
				if om != null and om.albedo_texture != null:
					sm.set_shader_parameter("tex", om.albedo_texture)
				tree_mats.append(sm)
				d = {"mesh": mesh, "mat": sm}
			stack.append_array(nd.get_children())
		sc.queue_free()
	tree_defs[n] = d
	return d


func tree_names() -> Array:
	match biome:
		6:
			return ["pino_1", "pino_2", "pino_3", "pino_2", "spoglio_1", "spoglio_1"]
		3:
			return ["pino_3", "pino_2", "bruciato_1", "pino_3", "bruciato_1"]
		9:
			return ["bruciato_1", "bruciato_1", "spoglio_1", "pino_3"]
		8:
			return ["pino_1", "pino_3", "latifoglia_2", "palma_1", "palma_2"]
	return ["pino_1", "pino_2", "pino_3", "pino_2", "latifoglia_1", "latifoglia_2"]
var water_mat: ShaderMaterial
var spinners: Array = []
var station_discs := {}
var sun: DirectionalLight3D
var env: Environment
var rain_fx: CPUParticles3D
var leaf_fx: CPUParticles3D
var cur := {}
var tw_weather: Tween
var weather := "sereno"
var wdir := Vector2(1, 0)

const WX := {
	"sereno": {"sun": 0.95, "sun_col": Color(1.0, 0.96, 0.88), "amb": 0.5, "amb_col": Color(0.78, 0.86, 0.95), "bg": Color(0.16, 0.37, 0.42), "fog": 0.0, "fog_col": Color(0.8, 0.86, 0.9), "wet": 0.0, "wind": 0.15, "cloud": 0.7, "rain": 0.0, "leaves": 0.0, "ice": 0.0},
	"pioggia": {"sun": 0.42, "sun_col": Color(0.74, 0.82, 0.95), "amb": 0.55, "amb_col": Color(0.6, 0.7, 0.82), "bg": Color(0.08, 0.19, 0.26), "fog": 0.02, "fog_col": Color(0.46, 0.56, 0.64), "wet": 1.0, "wind": 0.32, "cloud": 1.0, "rain": 1.0, "leaves": 0.0, "ice": 0.0},
	"vento": {"sun": 0.92, "sun_col": Color(1.0, 0.97, 0.9), "amb": 0.52, "amb_col": Color(0.8, 0.88, 0.96), "bg": Color(0.18, 0.42, 0.48), "fog": 0.0, "fog_col": Color(0.8, 0.86, 0.9), "wet": 0.0, "wind": 1.0, "cloud": 0.9, "rain": 0.0, "leaves": 1.0, "ice": 0.0},
	"nebbia": {"sun": 0.62, "sun_col": Color(0.95, 0.96, 0.98), "amb": 0.75, "amb_col": Color(0.82, 0.86, 0.9), "bg": Color(0.55, 0.64, 0.68), "fog": 0.085, "fog_col": Color(0.78, 0.84, 0.87), "wet": 0.25, "wind": 0.08, "cloud": 0.25, "rain": 0.0, "leaves": 0.0, "ice": 0.0},
	"gelo": {"sun": 0.8, "sun_col": Color(0.88, 0.94, 1.0), "amb": 0.7, "amb_col": Color(0.82, 0.9, 1.0), "bg": Color(0.42, 0.55, 0.66), "fog": 0.012, "fog_col": Color(0.85, 0.92, 0.98), "wet": 0.1, "wind": 0.1, "cloud": 0.5, "rain": 0.0, "leaves": 0.0, "ice": 1.0},
}


func cp(x: float, y: float) -> Vector3:
	return Vector3(x - (W - 1) / 2.0, 0.0, y - (H - 1) / 2.0)


func shader_mat(code: String) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = code
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


func hash2(x: int, y: int, k: int) -> float:
	var h: int = (x * 73856093) ^ (y * 19349663) ^ (k * 83492791)
	h = h & 0x7fffffff
	return float(h % 10000) / 10000.0


func setup(map: Array, textures: Dictionary) -> void:
	MAP = map
	H = map.size()
	W = map[0].length()
	tex = textures
	_lights()
	_terrain()
	_weather_fx()
	cur = WX["sereno"].duplicate()
	_apply(cur)


var bridges := {}
var pads := {}


func add_extras(bridge_cells: Array, pad_cells: Array, road_cells: Array) -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.52, 0.34, 0.17)
	wood.roughness = 0.9
	var wood2 := StandardMaterial3D.new()
	wood2.albedo_color = Color(0.40, 0.25, 0.12)
	wood2.roughness = 0.9
	var rope := StandardMaterial3D.new()
	rope.albedo_color = Color(0.74, 0.62, 0.4)
	rope.roughness = 1.0
	for c in bridge_cells:
		var n := Node3D.new()
		n.position = cp(c.x, c.y)
		var parts := {"beams": [], "planks": [], "posts": []}
		for sx in [-0.45, 0.45]:
			var r := MeshInstance3D.new()
			var rm := BoxMesh.new()
			rm.size = Vector3(0.09, 0.1, 1.02)
			r.mesh = rm
			r.material_override = wood2
			r.position = Vector3(sx, -0.03, 0)
			n.add_child(r)
			parts.beams.append(r)
		for i in 7:
			var b := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.84, 0.06, 0.12)
			b.mesh = bm
			b.material_override = wood if i % 2 == 0 else wood2
			b.position = Vector3(0, 0.03, -0.43 + i * 0.143)
			b.rotation.y = (0.02 if i % 2 == 0 else -0.02)
			n.add_child(b)
			parts.planks.append(b)
		for sx in [-0.45, 0.45]:
			for sz in [-0.46, 0.46]:
				var p := MeshInstance3D.new()
				var pm := CylinderMesh.new()
				pm.top_radius = 0.035
				pm.bottom_radius = 0.04
				pm.height = 0.26
				p.mesh = pm
				p.material_override = wood2
				p.position = Vector3(sx, 0.1, sz)
				n.add_child(p)
				parts.posts.append(p)
			var rl := MeshInstance3D.new()
			var rlm := BoxMesh.new()
			rlm.size = Vector3(0.025, 0.025, 0.92)
			rl.mesh = rlm
			rl.material_override = rope
			rl.position = Vector3(sx, 0.2, 0)
			n.add_child(rl)
			parts.posts.append(rl)
		n.visible = false
		for k in parts.keys():
			for m in parts[k]:
				m.set_meta("rest", m.position)
				m.scale = Vector3(0.001, 0.001, 0.001)
		n.set_meta("parts", parts)
		add_child(n)
		bridges[c] = n
	var dirt := StandardMaterial3D.new()
	dirt.albedo_color = Color(0.62, 0.50, 0.32, 0.55)
	dirt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dirt.roughness = 1.0
	for c in road_cells:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.9, 0.9)
		qm.orientation = PlaneMesh.FACE_Y
		q.mesh = qm
		q.material_override = dirt
		q.position = cp(c.x, c.y) + Vector3(0, 0.012, 0)
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(q)
	for c in pad_cells:
		var s := Sprite3D.new()
		s.texture = tex["pedana_ponte_su"]
		s.axis = Vector3.AXIS_Y
		s.pixel_size = 0.92 / float(s.texture.get_width())
		s.shaded = false
		s.transparent = true
		s.double_sided = false
		s.position = cp(c.x, c.y) + Vector3(0, 0.03, 0)
		add_child(s)
		pads[c] = s


func _glow_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = tex["eff_scintilla"]
	m.albedo_color = col
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	return m


func _spark_particles(amount: int, life: float, col: Color, size: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.local_coords = false
	var qm := QuadMesh.new()
	qm.size = Vector2(size, size)
	p.mesh = qm
	p.material_override = _glow_mat(col)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cv := Curve.new()
	cv.add_point(Vector2(0, 0))
	cv.add_point(Vector2(0.35, 1))
	cv.add_point(Vector2(1, 0))
	p.scale_amount_curve = cv
	return p


func add_ambience(b0: Vector2i, b1: Vector2i) -> void:
	var pts := PackedVector3Array()
	for y in H:
		for x in W:
			if MAP[y][x] == "L":
				pts.append(cp(x, y) + Vector3(0, 0.03, 0))
	if pts.size() > 0:
		var sp := _spark_particles(mini(46, 12 + pts.size() / 4), 1.5, Color(1, 1, 1, 1), 0.32)
		sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_POINTS
		sp.emission_points = pts
		sp.direction = Vector3(0, 1, 0)
		sp.spread = 10.0
		sp.initial_velocity_min = 0.0
		sp.initial_velocity_max = 0.04
		sp.gravity = Vector3.ZERO
		sp.emitting = true
		add_child(sp)
	for b in [b0, b1]:
		for sx in [-0.5, 0.5]:
			_add_torch(cp(b.x, b.y) + Vector3(sx, 0, 0.25))


func _add_torch(pos: Vector3) -> void:
	var n := Node3D.new()
	n.position = pos
	n.scale = Vector3(1.7, 1.7, 1.7)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.32, 0.2, 0.1)
	var st := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.025
	cm.bottom_radius = 0.035
	cm.height = 0.3
	st.mesh = cm
	st.material_override = wood
	st.position = Vector3(0, 0.15, 0)
	n.add_child(st)
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.albedo_color = Color(1.0, 0.5, 0.1)
	var f1 := MeshInstance3D.new()
	var c1 := CylinderMesh.new()
	c1.top_radius = 0.0
	c1.bottom_radius = 0.06
	c1.height = 0.2
	f1.mesh = c1
	f1.material_override = fm
	f1.position = Vector3(0, 0.38, 0)
	n.add_child(f1)
	var fm2 := StandardMaterial3D.new()
	fm2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm2.albedo_color = Color(1.0, 0.9, 0.4)
	var f2 := MeshInstance3D.new()
	var c2 := CylinderMesh.new()
	c2.top_radius = 0.0
	c2.bottom_radius = 0.035
	c2.height = 0.13
	f2.mesh = c2
	f2.material_override = fm2
	f2.position = Vector3(0, 0.35, 0)
	n.add_child(f2)
	var em := _spark_particles(5, 1.3, Color(1, 0.6, 0.2, 0.95), 0.1)
	em.position = Vector3(0, 0.45, 0)
	em.direction = Vector3(0, 1, 0)
	em.spread = 22.0
	em.initial_velocity_min = 0.25
	em.initial_velocity_max = 0.55
	em.gravity = Vector3(0, 0.1, 0)
	em.emitting = true
	n.add_child(em)
	var bu := _spark_particles(6, 0.7, Color(1, 0.85, 0.4, 1), 0.09)
	bu.position = Vector3(0, 0.45, 0)
	bu.one_shot = true
	bu.explosiveness = 1.0
	bu.direction = Vector3(0, 1, 0)
	bu.spread = 55.0
	bu.initial_velocity_min = 0.7
	bu.initial_velocity_max = 1.4
	bu.gravity = Vector3(0, -2.2, 0)
	bu.emitting = false
	n.add_child(bu)
	add_child(n)
	torches.append({"f1": f1, "f2": f2, "burst": bu, "next": randf_range(0.2, 1.5), "ph": randf() * 6.0})


func add_volcano(c: Vector2i) -> void:
	var n := Node3D.new()
	n.position = cp(c.x, c.y)
	var rock := StandardMaterial3D.new()
	rock.albedo_color = Color(0.3, 0.24, 0.22)
	rock.roughness = 1.0
	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.2
	cm.bottom_radius = 0.62
	cm.height = 0.95
	cm.radial_segments = 14
	cone.mesh = cm
	cone.material_override = rock
	cone.position = Vector3(0, 0.47, 0)
	n.add_child(cone)
	var cm2 := CylinderMesh.new()
	cm2.top_radius = 0.34
	cm2.bottom_radius = 0.7
	cm2.height = 0.3
	cm2.radial_segments = 14
	var base := MeshInstance3D.new()
	base.mesh = cm2
	base.material_override = rock
	base.position = Vector3(0, 0.15, 0)
	n.add_child(base)
	vol_mat = StandardMaterial3D.new()
	vol_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vol_mat.albedo_color = Color(1.0, 0.45, 0.1)
	vol_mat.emission_enabled = true
	vol_mat.emission = Color(1.0, 0.4, 0.05)
	vol_glow = MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 0.19
	dm.bottom_radius = 0.19
	dm.height = 0.04
	vol_glow.mesh = dm
	vol_glow.material_override = vol_mat
	vol_glow.position = Vector3(0, 0.95, 0)
	n.add_child(vol_glow)
	vol_smoke = _spark_particles(10, 2.6, Color(0.55, 0.5, 0.48, 0.55), 0.4)
	vol_smoke.position = Vector3(0, 1.0, 0)
	vol_smoke.direction = Vector3(0, 1, 0)
	vol_smoke.spread = 12.0
	vol_smoke.initial_velocity_min = 0.25
	vol_smoke.initial_velocity_max = 0.45
	vol_smoke.gravity = Vector3(0.05, 0.0, 0)
	vol_smoke.emitting = true
	n.add_child(vol_smoke)
	add_child(n)
	vol_node = n


func set_vol(n: int) -> void:
	vol_n = n


func erupt_fx() -> void:
	if vol_node == null:
		return
	var p := _spark_particles(36, 1.4, Color(1, 0.55, 0.15, 1), 0.2)
	p.position = Vector3(0, 1.0, 0)
	p.one_shot = true
	p.explosiveness = 0.95
	p.direction = Vector3(0, 1, 0)
	p.spread = 60.0
	p.initial_velocity_min = 2.2
	p.initial_velocity_max = 4.2
	p.gravity = Vector3(0, -6.0, 0)
	vol_node.add_child(p)
	p.emitting = true
	get_tree().create_timer(2.5).timeout.connect(p.queue_free)


func _flat_quad(c: Vector2i, col: Color, y: float, tx_name := "") -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.98, 0.98)
	m.mesh = q
	m.rotation.x = -PI / 2.0
	m.position = cp(c.x, c.y) + Vector3(0, y, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	if tx_name != "":
		mat.albedo_texture = tex[tx_name]
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 1.0
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func set_ash(c: Vector2i, on: bool) -> void:
	if on and not ash_nodes.has(c):
		ash_nodes[c] = _flat_quad(c, Color(0.8, 0.78, 0.78, 0.92), 0.012, "terreno_cenere_a")
	elif not on and ash_nodes.has(c):
		ash_nodes[c].queue_free()
		ash_nodes.erase(c)


func set_hot(c: Vector2i, on: bool) -> void:
	if on and not hot_nodes.has(c):
		hot_nodes[c] = _flat_quad(c, Color(1, 0.35, 0.1, 0.35), 0.018)
	elif not on and hot_nodes.has(c):
		hot_nodes[c].queue_free()
		hot_nodes.erase(c)


func set_warn(cells: Array) -> void:
	clear_warn()
	for c in cells:
		var m := _flat_quad(c, Color(1, 0.15, 0.08, 1.0), 0.025)
		warn_nodes.append(m)


func clear_warn() -> void:
	for m in warn_nodes:
		m.queue_free()
	warn_nodes = []


func fire_breath(cells: Array) -> void:
	for c in cells:
		var p := _spark_particles(10, 0.9, Color(1, 0.6, 0.15, 1), 0.28)
		p.position = cp(c.x, c.y) + Vector3(0, 0.15, 0)
		p.one_shot = true
		p.explosiveness = 0.7
		p.direction = Vector3(0, 1, 0)
		p.spread = 25.0
		p.initial_velocity_min = 0.8
		p.initial_velocity_max = 1.8
		p.gravity = Vector3(0, 1.0, 0)
		add_child(p)
		p.emitting = true
		get_tree().create_timer(1.6).timeout.connect(p.queue_free)


func burn_tree(c: Vector2i) -> void:
	if trees.has(c):
		var bd := tree_def("bruciato_1")
		var first := true
		for t in trees[c]:
			var tw: Tween = t.create_tween()
			tw.tween_property(t, "scale", Vector3(0.01, 0.01, 0.01), 0.6)
			tw.tween_callback(t.queue_free)
			if first and not bd.is_empty():
				first = false
				var bm2 := MeshInstance3D.new()
				bm2.mesh = bd.mesh
				bm2.material_override = bd.mat
				bm2.position = t.position
				bm2.rotation.y = t.rotation.y
				bm2.scale = Vector3(0.01, 0.01, 0.01)
				add_child(bm2)
				var tw2 := bm2.create_tween()
				tw2.tween_property(bm2, "scale", Vector3(0.85, 0.85, 0.85), 0.7)
		trees.erase(c)


func add_cover(x0: int, y0: int, x1: int, y1: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(x1 - x0 + 1, 2.6, y1 - y0 + 1)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if _mist_tex == null:
		var nz := FastNoiseLite.new()
		nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		nz.frequency = 0.02
		nz.fractal_octaves = 3
		_mist_tex = NoiseTexture2D.new()
		_mist_tex.noise = nz
		_mist_tex.width = 128
		_mist_tex.height = 128
		_mist_tex.seamless = true
		_mist_tex.color_ramp = Gradient.new()
		_mist_tex.color_ramp.colors = PackedColorArray([Color(0.62, 0.74, 0.86), Color(0.93, 0.97, 1.0)])
	m.albedo_texture = _mist_tex
	m.texture_repeat = true
	m.uv1_scale = Vector3(float(x1 - x0 + 1) / 3.0, float(y1 - y0 + 1) / 3.0, 1)
	mi.material_override = m
	mists.append(m)
	var a := cp(x0, y0)
	var b := cp(x1, y1)
	mi.position = Vector3((a.x + b.x) / 2.0, 1.1, (a.z + b.z) / 2.0)
	add_child(mi)
	return mi


func add_pickup(c: Vector2i, kind: String) -> Node3D:
	var n := Node3D.new()
	n.position = cp(c.x, c.y) + Vector3(0, 0.34, 0)
	var mi := MeshInstance3D.new()
	var m := StandardMaterial3D.new()
	m.emission_enabled = true
	if kind == "c":
		var cm := CylinderMesh.new()
		cm.top_radius = 0.17
		cm.bottom_radius = 0.17
		cm.height = 0.05
		cm.radial_segments = 14
		cm.rings = 1
		mi.mesh = cm
		mi.rotation_degrees = Vector3(90, 0, 0)
		m.albedo_color = Color(1.0, 0.82, 0.2)
		m.metallic = 0.5
		m.roughness = 0.4
		m.emission = Color(0.9, 0.6, 0.05)
		m.emission_energy_multiplier = 0.7
	else:
		var sm := SphereMesh.new()
		sm.radius = 0.15
		sm.height = 0.3
		sm.radial_segments = 10
		sm.rings = 6
		mi.mesh = sm
		m.albedo_color = Color(0.45, 1.0, 0.55)
		m.emission = Color(0.2, 0.8, 0.3)
		m.emission_energy_multiplier = 0.9
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var tw := n.create_tween().set_loops()
	tw.tween_property(n, "rotation:y", TAU, 2.6).from(0.0)
	var tb := mi.create_tween().set_loops()
	tb.tween_property(mi, "position:y", 0.08, 0.9).set_trans(Tween.TRANS_SINE)
	tb.tween_property(mi, "position:y", -0.04, 0.9).set_trans(Tween.TRANS_SINE)
	add_child(n)
	return n


var _fog_mm: MultiMeshInstance3D = null


func set_fog(cells: Dictionary, w: int, h: int) -> void:
	if _fog_mm == null:
		_fog_mm = MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		var pm := PlaneMesh.new()
		pm.size = Vector2(1.0, 1.0)
		mm.mesh = pm
		mm.instance_count = w * h
		_fog_mm.multimesh = mm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.albedo_color = Color(0.02, 0.05, 0.1)
		_fog_mm.material_override = m
		_fog_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_fog_mm)
	var mm2: MultiMesh = _fog_mm.multimesh
	if mm2.instance_count != w * h:
		mm2.instance_count = w * h
	for y in h:
		for x in w:
			var a: float = cells.get(Vector2i(x, y), 0.0)
			var i := y * w + x
			var t := Transform3D(Basis().scaled(Vector3.ONE * (1.0 if a > 0.0 else 0.0)), cp(x, y) + Vector3(0, 0.16, 0))
			mm2.set_instance_transform(i, t)
			mm2.set_instance_color(i, Color(1, 1, 1, a))


var crumb_nodes := {}


func add_crumb(c: Vector2i) -> void:
	var n := Node3D.new()
	n.position = cp(c.x, c.y) + Vector3(0, 0.04, 0)
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.96, 0.96)
	q.mesh = qm
	q.rotation.x = -PI / 2.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.34, 0.25, 0.5)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 1.0
	q.material_override = mat
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(q)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.1, 0.07, 0.04)
	dark.roughness = 1.0
	for i in 4:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.28 + 0.3 * hash2(c.x, c.y, 60 + i), 0.012, 0.04)
		b.mesh = bm
		b.material_override = dark
		b.position = Vector3((hash2(c.x, c.y, 70 + i) - 0.5) * 0.5, 0.01, (hash2(c.x, c.y, 80 + i) - 0.5) * 0.6)
		b.rotation.y = hash2(c.x, c.y, 90 + i) * PI
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(b)
	n.set_meta("mat", mat)
	add_child(n)
	crumb_nodes[c] = n


func crumb_state(c: Vector2i, s: int) -> void:
	if not crumb_nodes.has(c):
		return
	var mat: StandardMaterial3D = crumb_nodes[c].get_meta("mat")
	mat.albedo_color = Color(0.9, 0.42, 0.12, 0.62) if s == 1 else Color(0.42, 0.34, 0.25, 0.5)


func crumb_reset(c: Vector2i) -> void:
	if not crumb_nodes.has(c):
		return
	var n: Node3D = crumb_nodes[c]
	n.visible = true
	n.scale = Vector3.ONE
	n.position.y = 0.04
	crumb_state(c, 0)


func crumb_fall(c: Vector2i) -> void:
	if not crumb_nodes.has(c):
		return
	var n: Node3D = crumb_nodes[c]
	var tw := n.create_tween()
	tw.set_parallel(true)
	tw.tween_property(n, "scale", Vector3(0.2, 0.2, 0.2), 0.4)
	tw.tween_property(n, "position:y", -0.25, 0.4)
	tw.chain().tween_callback(func():
		n.visible = false
		flood(c))


func add_ebb_deco(c: Vector2i) -> void:
	_flat_quad(c, Color(0.9, 0.8, 0.52, 0.42), 0.03)


func unflood(c: Vector2i) -> void:
	if tide_nodes.has(c):
		tide_nodes[c].visible = false


func add_raft(c: Vector2i) -> Node3D:
	var n := Node3D.new()
	n.position = cp(c.x, c.y) + Vector3(0, 0.02, 0)
	var body := Node3D.new()
	n.add_child(body)
	var w1 := StandardMaterial3D.new()
	w1.albedo_color = Color(0.55, 0.37, 0.19)
	w1.roughness = 0.9
	var w2 := StandardMaterial3D.new()
	w2.albedo_color = Color(0.42, 0.27, 0.13)
	w2.roughness = 0.9
	var rope := StandardMaterial3D.new()
	rope.albedo_color = Color(0.78, 0.66, 0.42)
	rope.roughness = 1.0
	for i in 6:
		var l := MeshInstance3D.new()
		var lm := CylinderMesh.new()
		lm.top_radius = 0.075
		lm.bottom_radius = 0.075
		lm.height = 0.9
		l.mesh = lm
		l.rotation.x = PI / 2.0
		l.position = Vector3(-0.375 + i * 0.15, 0.0, 0)
		l.material_override = w1 if i % 2 == 0 else w2
		l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(l)
	for sz in [-0.28, 0.28]:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.92, 0.035, 0.07)
		b.mesh = bm
		b.position = Vector3(0, 0.08, sz)
		b.material_override = rope
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(b)
	add_child(n)
	var tw := body.create_tween().set_loops()
	tw.tween_property(body, "position:y", 0.025, 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(body, "position:y", -0.015, 1.1).set_trans(Tween.TRANS_SINE)
	return n


func move_raft(n: Node3D, c: Vector2i, dur: float) -> void:
	var tw := n.create_tween()
	tw.tween_property(n, "position", cp(c.x, c.y) + Vector3(0, 0.02, 0), dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func add_tide(cells: Array) -> void:
	for c in cells:
		var m := MeshInstance3D.new()
		m.mesh = make_water_mesh([c])
		m.material_override = water_mat
		m.position = cp(c.x, c.y) * 0.0 + Vector3(0, 0.13, 0)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		add_child(m)
		tide_nodes[c] = m


func reset_tide() -> void:
	for c in tide_nodes.keys():
		tide_nodes[c].visible = false
	for c in tide_warn.keys():
		tide_warn[c].queue_free()
	tide_warn = {}


func flood(c: Vector2i) -> void:
	if tide_nodes.has(c):
		tide_nodes[c].visible = true


func set_tide_warn(tide: Dictionary, done: Dictionary, round_n: int) -> void:
	for c in tide.keys():
		var d: int = int(tide[c]) - round_n
		var want: bool = (not done.has(c)) and d >= 1 and d <= 2
		if want and not tide_warn.has(c):
			tide_warn[c] = _flat_quad(c, Color(0.25, 0.6, 1.0, 0.45 if d == 1 else 0.25), 0.03)
		elif not want and tide_warn.has(c):
			tide_warn[c].queue_free()
			tide_warn.erase(c)
		elif want:
			(tide_warn[c].material_override as StandardMaterial3D).albedo_color = Color(0.25, 0.6, 1.0, 0.5 if d == 1 else 0.25)


func add_mud(cells: Array) -> void:
	for c in cells:
		var m := _flat_quad(c, Color(0.38, 0.26, 0.15, 0.92), 0.01)
		m.rotation.y = hash2(c.x, c.y, 5) * TAU
		var n := 3
		for i in n:
			var b := _flat_quad(c, Color(0.27, 0.18, 0.1, 0.9), 0.015)
			b.scale = Vector3(0.22, 0.22, 1)
			b.position += Vector3((hash2(c.x, c.y, 20 + i) - 0.5) * 0.6, 0, (hash2(c.x, c.y, 40 + i) - 0.5) * 0.6)


func add_current(c: Vector2i, d: String) -> void:
	var dirs := {"E": 0.0, "O": PI, "W": PI, "N": PI / 2.0, "S": -PI / 2.0}
	var m := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.26
	cm.bottom_radius = 0.26
	cm.height = 0.01
	cm.radial_segments = 3
	m.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.93, 1.0, 0.85)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override = mat
	m.position = cp(c.x, c.y) + Vector3(0, 0.05, 0)
	m.rotation.y = float(dirs.get(d, 0.0))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	cur_nodes.append(m)


func set_mark(key: String, cells: Array, col: Color) -> void:
	if marks.has(key):
		for m in marks[key]:
			m.queue_free()
	marks[key] = []
	for c in cells:
		marks[key].append(_flat_quad(c, col, 0.03))


func add_special(c: Vector2i, kind: String, id: int) -> void:
	if kind == "ice":
		var q := _flat_quad(c, Color(0.78, 0.93, 1.0, 0.6), 0.02)
		q.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	elif kind == "lava":
		var q2 := _flat_quad(c, Color(1.0, 0.35, 0.05, 0.8), 0.02)
		q2.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pulse_mats.append(q2.material_override)
	elif kind == "vor":
		var n := Node3D.new()
		n.position = cp(c.x, c.y) + Vector3(0, 0.04, 0)
		var col := Color(0.65, 0.4, 1.0, 0.85) if id == 1 else Color(0.2, 0.85, 0.85, 0.85)
		for i in 3:
			var m := MeshInstance3D.new()
			var tm := TorusMesh.new()
			tm.inner_radius = 0.1 + i * 0.1
			tm.outer_radius = 0.16 + i * 0.1
			m.mesh = tm
			var mat := StandardMaterial3D.new()
			mat.albedo_color = col
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.material_override = mat
			m.scale = Vector3(1, 0.15, 1)
			m.rotation.y = i * 1.1
			n.add_child(m)
		add_child(n)
		spin_nodes.append(n)


func add_goal(c: Vector2i) -> void:
	var n := Node3D.new()
	n.position = cp(c.x, c.y)
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.95, 0.93, 0.88)
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.8, 0.2, 0.15)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1, 0.9, 0.4)
	glow.emission_enabled = true
	glow.emission = Color(1, 0.85, 0.3)
	glow.emission_energy_multiplier = 2.0
	var base := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.2
	cm.bottom_radius = 0.28
	cm.height = 0.7
	base.mesh = cm
	base.material_override = white
	base.position = Vector3(0, 0.35, 0)
	n.add_child(base)
	var top := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.0
	tm.bottom_radius = 0.26
	tm.height = 0.22
	top.mesh = tm
	top.material_override = red
	top.position = Vector3(0, 0.84, 0)
	n.add_child(top)
	var lamp := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.1
	sm.height = 0.2
	lamp.mesh = sm
	lamp.material_override = glow
	lamp.position = Vector3(0, 0.66, 0)
	n.add_child(lamp)
	add_child(n)


func set_bridge(c: Vector2i, down: bool) -> void:
	if not bridges.has(c):
		return
	var n: Node3D = bridges[c]
	if n.has_meta("tw"):
		var old: Tween = n.get_meta("tw")
		if old != null and old.is_valid():
			old.kill()
	var parts: Dictionary = n.get_meta("parts")
	var tw := n.create_tween()
	n.set_meta("tw", tw)
	tw.set_parallel(true)
	if down:
		n.visible = true
		for m in parts.beams:
			m.scale = Vector3(1, 1, 0.001)
			tw.tween_property(m, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		for i in parts.planks.size():
			var m: MeshInstance3D = parts.planks[i]
			var rest: Vector3 = m.get_meta("rest")
			m.position = rest + Vector3(0, 0.45, 0)
			m.scale = Vector3(1, 0.001, 1)
			var d: float = 0.12 + i * 0.07
			tw.tween_property(m, "position", rest, 0.28).set_delay(d).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			tw.tween_property(m, "scale", Vector3.ONE, 0.12).set_delay(d)
		for m in parts.posts:
			m.scale = Vector3(0.001, 0.001, 0.001)
			tw.tween_property(m, "scale", Vector3.ONE, 0.25).set_delay(0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		for m in parts.posts:
			tw.tween_property(m, "scale", Vector3(0.001, 0.001, 0.001), 0.15)
		for i in parts.planks.size():
			var m: MeshInstance3D = parts.planks[i]
			var rest: Vector3 = m.get_meta("rest")
			var d: float = 0.1 + (parts.planks.size() - 1 - i) * 0.05
			tw.tween_property(m, "position", rest + Vector3(0, -0.25, 0), 0.2).set_delay(d)
			tw.tween_property(m, "scale", Vector3(1, 0.001, 1), 0.2).set_delay(d)
		for m in parts.beams:
			tw.tween_property(m, "scale", Vector3(1, 1, 0.001), 0.25).set_delay(0.45)
		tw.chain().tween_callback(func(): n.visible = false)


func set_pad(c: Vector2i, on: bool) -> void:
	if pads.has(c):
		var k: String = "pedana_fuoco" if pad_kind.get(c, "bridge") == "fire" else "pedana_ponte"
		pads[c].texture = tex[k + ("_giu" if on else "_su")]


func add_fire(c: Vector2i) -> void:
	var s := Sprite3D.new()
	s.texture = tex["braciere_spento"]
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	s.pixel_size = 0.9 / float(s.texture.get_width())
	s.position = cp(c.x, c.y) + Vector3(0, 0.4, 0)
	add_child(s)
	fires[c] = {"s": s, "on": false}


func set_fire(c: Vector2i, on: bool) -> void:
	if fires.has(c):
		fires[c].on = on
		if not on:
			fires[c].s.texture = tex["braciere_spento"]


func _lights() -> void:
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 30.0
	add_child(sun)
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = false
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func is_land(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= W or y >= H:
		return false
	return MAP[y][x] != "L"


func _terrain() -> void:
	var gm := shader_mat(GRASS_SHADER)
	var gm_dark := shader_mat(GRASS_SHADER)
	gm_dark.set_shader_parameter("c1", Color(0.14, 0.31, 0.10))
	gm_dark.set_shader_parameter("c2", Color(0.22, 0.43, 0.13))
	grass_mats = [gm, gm_dark]
	tree_mat = shader_mat(TREE_SHADER)
	water_mat = shader_mat(WATER_SHADER)
	var sand := StandardMaterial3D.new()
	sand.albedo_color = Color(0.55, 0.52, 0.42)
	sand.roughness = 1.0
	var rock_mat := StandardMaterial3D.new()
	rock_mat.vertex_color_use_as_albedo = true
	rock_mat.roughness = 1.0
	var lake_cells: Array = []
	for y in H:
		for x in W:
			var ch: String = MAP[y][x]
			var p := cp(x, y)
			var box := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.985, 0.7, 0.985)
			box.mesh = bm
			box.material_override = gm_dark if ch == "F" else (sand if ch == "L" else gm)
			box.position = p + Vector3(0, -0.35 - (0.22 if ch == "L" else 0.0), 0)
			box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(box)
			if ch == "L":
				lake_cells.append(Vector2i(x, y))
			elif ch == "F":
				var n := 3 + int(hash2(x, y, 1) * 2.0)
				var names := tree_names()
				for i in n:
					var tp := Vector3((hash2(x, y, 10 + i) - 0.5) * 0.62, 0, (hash2(x, y, 30 + i) - 0.5) * 0.62)
					var tm := MeshInstance3D.new()
					var td := tree_def(names[int(hash2(x, y, 50 + i) * names.size()) % names.size()])
					if td.is_empty():
						tm.mesh = make_pine(int(hash2(x, y, 50 + i) * 1000.0))
						tm.material_override = tree_mat
					else:
						tm.mesh = td.mesh
						tm.material_override = td.mat
					tm.position = p + tp
					var sc := 0.78 + hash2(x, y, 70 + i) * 0.3
					tm.scale = Vector3(sc, sc, sc)
					tm.rotation.y = (hash2(x, y, 110 + i) - 0.5) * 1.4
					add_child(tm)
					if not trees.has(Vector2i(x, y)):
						trees[Vector2i(x, y)] = []
					trees[Vector2i(x, y)].append(tm)
			elif ch == "M":
				var mm := MeshInstance3D.new()
				mm.mesh = make_mountain(x * 31 + y * 17 + 5, 0.62, 1.2)
				mm.material_override = rock_mat
				mm.position = p + Vector3(0.06, 0, -0.05)
				add_child(mm)
				var m2 := MeshInstance3D.new()
				m2.mesh = make_mountain(x * 11 + y * 7 + 91, 0.36, 0.7)
				m2.material_override = rock_mat
				m2.position = p + Vector3(-0.30, 0, 0.30)
				add_child(m2)
			elif ch == "S":
				make_station(p, Vector2i(x, y))
			elif ch == "1" or ch == "2":
				make_base(p, ch == "1")
	if lake_cells.size() > 0:
		var wmi := MeshInstance3D.new()
		wmi.mesh = make_water_mesh(lake_cells)
		wmi.material_override = water_mat
		wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(wmi)


func make_water_mesh(cells: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var N := 8
	var y0 := -0.10
	for c in cells:
		var lx := is_land(c.x - 1, c.y)
		var rx := is_land(c.x + 1, c.y)
		var uy := is_land(c.x, c.y - 1)
		var dy := is_land(c.x, c.y + 1)
		var o := cp(c.x, c.y)
		for j in N:
			for i in N:
				var q := [Vector2(i, j), Vector2(i + 1, j), Vector2(i, j + 1), Vector2(i + 1, j + 1)]
				var vs: Array = []
				for k in 4:
					var u: float = q[k].x / N
					var v: float = q[k].y / N
					var d := 1.0
					if lx:
						d = min(d, u)
					if rx:
						d = min(d, 1.0 - u)
					if uy:
						d = min(d, v)
					if dy:
						d = min(d, 1.0 - v)
					var sh := clampf(1.0 - d / 0.36, 0.0, 1.0)
					sh = pow(sh, 1.3)
					vs.append([Vector3(o.x + (u - 0.5) * 0.985, y0, o.z + (v - 0.5) * 0.985), 1.0 - sh])
				# in COLOR.r mettiamo "profondita'": 1 = riva (schiuma), vedi shader
				for idx in [0, 1, 2, 1, 3, 2]:
					st.set_normal(Vector3.UP)
					st.set_color(Color(1.0 - vs[idx][1], 0, 0, 1))
					st.add_vertex(vs[idx][0])
	return st.commit()


var flags: Array = []
var mists: Array = []
var _mist_tex: NoiseTexture2D = null
var skin := "oro"


func add_flag(p: Vector3, sk: String) -> void:
	var fr: Array = []
	for i in [1, 2]:
		var pth := "res://art/stend_%s_%d.webp" % [sk, i]
		if ResourceLoader.exists(pth):
			fr.append(load(pth))
	if fr.is_empty():
		return
	var sp := Sprite3D.new()
	sp.texture = fr[0]
	sp.pixel_size = 0.0030
	sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sp.shaded = false
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	sp.offset = Vector2(0, 160)
	sp.position = p + Vector3(0, 0.02, 0)
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sp)
	flags.append({"n": sp, "f": fr})


func make_base(p: Vector3, gold: bool) -> void:
	if gold:
		add_flag(p, skin)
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
	add_child(ring)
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
	add_child(disc)


func make_station(p: Vector3, cell: Vector2i) -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.82, 0.86, 0.9)
	metal.metallic = 0.5
	metal.roughness = 0.45
	# piattaforma colorata (cambia colore secondo chi la presidia)
	var pl := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.40
	cm.bottom_radius = 0.42
	cm.height = 0.05
	pl.mesh = cm
	var pm_ := StandardMaterial3D.new()
	pm_.albedo_color = Color(0.62, 0.64, 0.66)
	pm_.roughness = 0.8
	pm_.emission_enabled = true
	pm_.emission = Color(0, 0, 0)
	pl.material_override = pm_
	pl.position = p + Vector3(0, 0.025, 0)
	pl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pl)
	station_discs[cell] = pm_
	var base := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = Vector3(0.30, 0.16, 0.24)
	base.mesh = bb
	base.material_override = metal
	base.position = p + Vector3(0.16, 0.13, 0.12)
	add_child(base)
	var pole := MeshInstance3D.new()
	var pmesh := CylinderMesh.new()
	pmesh.top_radius = 0.025
	pmesh.bottom_radius = 0.035
	pmesh.height = 1.0
	pole.mesh = pmesh
	pole.material_override = metal
	pole.position = p + Vector3(-0.08, 0.55, -0.08)
	add_child(pole)
	var hub := Node3D.new()
	hub.position = p + Vector3(-0.08, 1.05, -0.08)
	add_child(hub)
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


func set_station_owner(cell: Vector2i, o: int) -> void:
	if not station_discs.has(cell):
		return
	var m: StandardMaterial3D = station_discs[cell]
	var col := Color(0.62, 0.64, 0.66)
	var em := Color(0, 0, 0)
	if o == 0:
		col = Color(0.98, 0.78, 0.22)
		em = Color(0.9, 0.6, 0.1)
	elif o == 1:
		col = Color(0.35, 0.55, 0.95)
		em = Color(0.15, 0.3, 0.8)
	m.albedo_color = col
	m.emission = em
	m.emission_energy_multiplier = 0.55


func make_pine(seed_v: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	add_cyl(st, 0.0, 0.3, 0.055, 0.07, 6, Color(0.36, 0.23, 0.12))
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
		var d := col.darkened(0.35)
		st.set_color(d)
		st.add_vertex(p2)
		st.set_color(d)
		st.add_vertex(ctr)
		st.set_color(d)
		st.add_vertex(p1)


func add_cyl(st: SurfaceTool, y0: float, h: float, r0: float, r1: float, segs: int, col: Color) -> void:
	for i in segs:
		var a := TAU * i / segs
		var b := TAU * (i + 1) / segs
		var p1 := Vector3(cos(a) * r0, y0, sin(a) * r0)
		var p2 := Vector3(cos(b) * r0, y0, sin(b) * r0)
		var p3 := Vector3(cos(a) * r1, y0 + h, sin(a) * r1)
		var p4 := Vector3(cos(b) * r1, y0 + h, sin(b) * r1)
		for v in [p1, p3, p2, p2, p3, p4]:
			st.set_color(col)
			st.add_vertex(v)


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
	for v in [a, b, c]:
		st.set_color(col)
		st.add_vertex(v)


# ---------------------------------------------------------------- meteo
func _weather_fx() -> void:
	rain_fx = CPUParticles3D.new()
	rain_fx.amount = 520
	rain_fx.lifetime = 0.55
	rain_fx.emitting = false
	rain_fx.local_coords = false
	rain_fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_fx.emission_box_extents = Vector3(6.0, 0.1, 7.0)
	rain_fx.position = Vector3(0, 7.0, 0.5)
	rain_fx.direction = Vector3(0.12, -1, 0.04)
	rain_fx.spread = 2.0
	rain_fx.initial_velocity_min = 17.0
	rain_fx.initial_velocity_max = 21.0
	rain_fx.gravity = Vector3.ZERO
	var qm := QuadMesh.new()
	qm.size = Vector2(0.018, 0.42)
	rain_fx.mesh = qm
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.albedo_color = Color(0.78, 0.9, 1.0, 0.5)
	rm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	rm.billboard_keep_scale = true
	rain_fx.material_override = rm
	rain_fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain_fx)
	leaf_fx = CPUParticles3D.new()
	leaf_fx.amount = 26
	leaf_fx.lifetime = 3.6
	leaf_fx.emitting = false
	leaf_fx.local_coords = false
	leaf_fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	leaf_fx.emission_box_extents = Vector3(0.3, 1.2, 5.5)
	leaf_fx.position = Vector3(-6.0, 1.0, 0.5)
	leaf_fx.direction = Vector3(1, 0.1, 0.1)
	leaf_fx.spread = 18.0
	leaf_fx.initial_velocity_min = 3.2
	leaf_fx.initial_velocity_max = 4.6
	leaf_fx.gravity = Vector3(0, -0.25, 0)
	leaf_fx.angle_min = 0.0
	leaf_fx.angle_max = 360.0
	leaf_fx.angular_velocity_min = -220.0
	leaf_fx.angular_velocity_max = 220.0
	leaf_fx.scale_amount_min = 0.7
	leaf_fx.scale_amount_max = 1.2
	var lq := QuadMesh.new()
	lq.size = Vector2(0.2, 0.2)
	leaf_fx.mesh = lq
	var lm := StandardMaterial3D.new()
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lm.albedo_texture = tex["eff_foglia_a"]
	lm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	lm.billboard_keep_scale = true
	leaf_fx.material_override = lm
	leaf_fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(leaf_fx)


func _apply(p: Dictionary) -> void:
	sun.light_energy = p.sun
	sun.light_color = p.sun_col
	env.ambient_light_energy = p.amb
	env.ambient_light_color = p.amb_col
	env.background_color = p.bg
	env.fog_enabled = p.fog > 0.002
	env.fog_density = p.fog
	env.fog_light_color = p.fog_col
	for m in grass_mats:
		m.set_shader_parameter("wet", p.wet)
		m.set_shader_parameter("wind", p.wind)
		m.set_shader_parameter("cloud", p.cloud)
		m.set_shader_parameter("wdir", wdir)
	tree_mat.set_shader_parameter("wind", p.wind)
	tree_mat.set_shader_parameter("wet", p.wet)
	tree_mat.set_shader_parameter("wdir", wdir)
	for tmm in tree_mats:
		tmm.set_shader_parameter("wind", p.wind)
		tmm.set_shader_parameter("wet", p.wet)
		tmm.set_shader_parameter("wdir", wdir)
	water_mat.set_shader_parameter("rain", p.rain)
	water_mat.set_shader_parameter("wind", p.wind)
	water_mat.set_shader_parameter("ice", p.get("ice", 0.0))


func wind_strength() -> float:
	return cur.get("wind", 0.15)


func set_weather(kind: String, dir: Vector2) -> void:
	weather = kind
	wdir = dir
	var target: Dictionary = WX[kind]
	rain_fx.emitting = target.rain > 0.0
	leaf_fx.emitting = target.leaves > 0.0
	if target.leaves > 0.0:
		leaf_fx.direction = Vector3(dir.x, 0.1, dir.y)
		leaf_fx.position = Vector3(-dir.x * 6.0, 1.0, -dir.y * 6.5 + 0.5)
		leaf_fx.emission_box_extents = Vector3(0.3, 1.2, 5.5) if abs(dir.x) > 0.5 else Vector3(5.0, 1.2, 0.3)
	if tw_weather:
		tw_weather.kill()
	var from := cur.duplicate()
	tw_weather = create_tween()
	tw_weather.tween_method(func(t: float):
		var p := {}
		for k in target.keys():
			p[k] = lerp(from[k], target[k], t)
		cur = p
		_apply(p), 0.0, 1.0, 1.4)


func _process(delta: float) -> void:
	for mm in mists:
		if mm != null:
			mm.uv1_offset.x += delta * 0.02
	var fi := int(Time.get_ticks_msec() / 450) % 2
	for fl in flags:
		var ff: Array = fl.f
		fl.n.texture = ff[mini(fi, ff.size() - 1)]
	for sn in spin_nodes:
		sn.rotation.y += delta * 1.6
	var pt := Time.get_ticks_msec() / 1000.0
	for pm in pulse_mats:
		pm.albedo_color.a = 0.65 + 0.25 * sin(pt * 3.0)
	if vol_mat != null:
		var tt2 := Time.get_ticks_msec() / 1000.0
		var sp: float = 9.0 if vol_n == 0 else (4.5 if vol_n == 1 else 1.6)
		var base: float = 1.6 if vol_n <= 1 else 0.7
		vol_mat.emission_energy_multiplier = base + 0.6 * sin(tt2 * sp) + (0.8 if vol_n == 0 else 0.0)
	for wn in warn_nodes:
		wn.transparency = 0.45 + 0.2 * sin(Time.get_ticks_msec() / 160.0)
	var tt := Time.get_ticks_msec() / 1000.0
	for tc in torches:
		var f1: MeshInstance3D = tc.f1
		var k: float = 1.0 + 0.22 * sin(tt * 13.0 + tc.ph) + 0.12 * sin(tt * 29.0 + tc.ph * 2.0)
		f1.scale = Vector3(1.0 / sqrt(k), k, 1.0 / sqrt(k))
		tc.f2.scale = Vector3(1, 1.0 + 0.3 * sin(tt * 19.0 + tc.ph), 1)
		tc.next -= delta
		if tc.next <= 0.0:
			tc.next = randf_range(0.4, 1.8)
			tc.burst.restart()
			tc.burst.emitting = true
	for fc in fires.values():
		if fc.on:
			fc.s.texture = tex["braciere_acceso_%d" % (1 + int(Time.get_ticks_msec() / 110) % 4)]
	var sp := 2.0 + wind_strength() * 9.0
	for h in spinners:
		h.rotation.y += delta * sp


var wf_nodes := {}
var wf_burnt := {}
var wf_warns := {}


func fire_cell(c: Vector2i, on: bool) -> void:
	if on:
		if not fires.has(c):
			add_fire(c)
		set_fire(c, true)
	elif fires.has(c) and wf_nodes.has(c):
		pass
	if on:
		wf_nodes[c] = true
	elif wf_nodes.has(c):
		wf_nodes.erase(c)
		if fires.has(c):
			fires[c].s.queue_free()
			fires.erase(c)


func mark_burnt(c: Vector2i) -> void:
	if not wf_burnt.has(c):
		wf_burnt[c] = _flat_quad(c, Color(0.1, 0.08, 0.07, 0.55), 0.02)


func set_wf_warn(kind: String, cells: Array) -> void:
	for k in wf_warns.keys():
		if str(k).begins_with(kind):
			wf_warns[k].queue_free()
			wf_warns.erase(k)
	for c in cells:
		wf_warns[kind + str(c)] = _flat_quad(c, Color(1.0, 0.55, 0.15, 0.4), 0.035)


func clear_wf() -> void:
	for c in wf_nodes.keys():
		if fires.has(c):
			fires[c].s.queue_free()
			fires.erase(c)
	wf_nodes = {}
	for q in wf_burnt.values():
		q.queue_free()
	wf_burnt = {}
	for q in wf_warns.values():
		q.queue_free()
	wf_warns = {}
