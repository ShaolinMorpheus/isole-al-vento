extends Node3D
## Il mondo 3D: terreno, acqua, alberi, montagne, stazioni, meteo, luci.

# terreno: una trama sola (art/fx_trama.png: R macchie, G rete, B fili) al posto dei calcoli per pixel
const GRASS_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
uniform vec3 c1 : source_color = vec3(0.20, 0.40, 0.11);
uniform vec3 c2 : source_color = vec3(0.32, 0.55, 0.16);
uniform vec3 dirt1 : source_color = vec3(0.42, 0.28, 0.16);
uniform vec3 dirt2 : source_color = vec3(0.30, 0.19, 0.11);
uniform vec3 ctuft : source_color = vec3(0.55, 0.75, 0.28);
uniform vec3 sand : source_color = vec3(0.80, 0.70, 0.46);
uniform float flor = 1.0;
uniform float veins = 0.0;
uniform float lum = 1.10;
uniform float wet = 0.0;
uniform float wind = 0.15;
uniform float cloud = 0.7;
uniform vec2 wdir = vec2(1.0, 0.0);
varying vec3 wp;
varying vec2 lc;
varying vec4 sh;
varying float up;
float h21(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lc = wp.xz - MODEL_MATRIX[3].xz;
	up = NORMAL.y;
	sh = INSTANCE_CUSTOM;
}
void fragment(){
	vec4 a = texture(nz, wp.xz * 0.13);
	if (up > 0.35) {
		vec4 b = texture(nz, wp.xz * 0.47 + 0.31);
		float n = smoothstep(0.22, 0.78, a.r * 0.55 + b.r * 0.45);
		vec3 g = mix(c1, c2, n);
		// fili d'erba (o graffi della roccia) in due misure
		float bl = texture(nz, wp.xz * 1.15 + wdir * sin(TIME * 1.4 + wp.x) * 0.006 * wind).b;
		g = mix(g, ctuft, bl * 0.42 * (0.45 + 0.55 * n));
		g *= lum * (1.0 + 0.15 * b.r);
		vec2 fc = floor(wp.xz * 11.0);
		float hh = h21(fc);
		float fl = step(0.968, hh) * smoothstep(0.17, 0.10, length(fract(wp.xz * 11.0) - 0.5));
		g = mix(g, mix(vec3(1.0, 0.93, 0.5), vec3(1.0), step(0.984, hh)), fl * flor * (1.0 - wet * 0.5));
		// onde di vento sull'erba
		float wv = sin(dot(wp.xz, wdir) * 2.6 - TIME * (1.5 + wind * 6.0) + a.r * 5.0) * 0.5 + 0.5;
		g += vec3(0.05, 0.08, 0.0) * wv * wind * flor;
		// riva: sabbia irregolare e orlo bagnato dove la casella tocca l'acqua
		float d = 1.0;
		d = min(d, mix(1.0, lc.x + 0.5, sh.x));
		d = min(d, mix(1.0, 0.5 - lc.x, sh.y));
		d = min(d, mix(1.0, lc.y + 0.5, sh.z));
		d = min(d, mix(1.0, 0.5 - lc.y, sh.w));
		float dn = d + (b.r - 0.5) * 0.16;
		g = mix(g, sand * (0.86 + 0.28 * b.r), smoothstep(0.23, 0.13, dn));
		g *= 1.0 - 0.34 * smoothstep(0.10, 0.04, dn);
		// ombre delle nuvole che passano
		float cl = texture(nz, wp.xz * 0.035 + wdir * TIME * (0.006 + wind * 0.03)).r;
		g *= 1.0 - 0.28 * smoothstep(0.5, 0.8, cl) * cloud;
		g = mix(g, g * vec3(0.72, 0.86, 0.9), wet);
		// orlo della casella: si legge la griglia senza righe nere
		float e = max(abs(lc.x), abs(lc.y));
		g *= 1.0 - 0.24 * smoothstep(0.455, 0.49, e);
		// vene di lava nelle terre vulcaniche
		if (veins > 0.0) {
			float v = smoothstep(0.80, 1.0, texture(nz, wp.xz * 0.21 + (b.r - 0.5) * 0.02).g) * smoothstep(0.42, 0.62, a.r);
			g *= 1.0 - 0.35 * v;
			EMISSION = vec3(1.0, 0.27, 0.04) * v * veins * (0.75 + 0.25 * sin(TIME * 1.6 + a.r * 9.0));
		}
		ALBEDO = g;
		ROUGHNESS = mix(1.0, 0.55, wet);
	} else {
		float strat = texture(nz, vec2((wp.x + wp.z) * 0.3, wp.y * 1.1)).r;
		ALBEDO = mix(dirt1, dirt2, smoothstep(0.0, 1.0, -wp.y * 1.6 + strat * 0.5)) * (1.0 - 0.25 * wet);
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
uniform float snow = 0.0;
varying vec3 col;
varying float ny;
void vertex(){
	vec3 wpos = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float h = max(VERTEX.y, 0.0);
	float ph = wpos.x * 1.7 + wpos.z * 2.3;
	float s = sin(TIME * (1.6 + wind * 2.5) + ph) * (0.012 + wind * 0.07) * h * h;
	float s2 = sin(TIME * 2.9 + ph * 1.3) * (0.006 + wind * 0.035) * h;
	VERTEX.x += s * wdir.x + s2;
	VERTEX.z += s * wdir.y + s2 * 0.5;
	ny = NORMAL.y;
	col = pow(COLOR.rgb, vec3(2.2));
}
void fragment(){
	vec3 c = mix(col, vec3(0.86, 0.93, 1.0), snow * smoothstep(0.35, 0.75, ny) * 0.85);
	ALBEDO = c * (1.0 - 0.22 * wet);
	ROUGHNESS = mix(0.95, 0.6, wet);
}
"""

const WATER_SHADER := """
shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
uniform vec3 deep : source_color = vec3(0.03, 0.22, 0.38);
uniform vec3 shallow : source_color = vec3(0.14, 0.58, 0.70);
uniform float rain = 0.0;
uniform float wind = 0.15;
uniform float ice = 0.0;
uniform vec2 goff = vec2(0.0);
varying vec3 wp;
varying float shore;
varying float depth;
float h21(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	shore = COLOR.r;
	depth = COLOR.g;
	VERTEX.y += (sin(wp.x * 5.0 + TIME * 1.6) * 0.007 + sin(wp.z * 4.0 + TIME * 1.3) * 0.006) * (1.0 + wind * 3.0) * (1.0 - ice);
}
void fragment(){
	float t = TIME * (0.6 + wind * 1.2) * (1.0 - ice);
	vec2 p = wp.xz;
	vec4 w1 = texture(nz, p * 0.19 + vec2(t * 0.022, t * 0.014));
	vec4 w2 = texture(nz, p * 0.27 + vec2(-t * 0.019, t * 0.024) + 0.37);
	float sw = w1.r + w2.r - 1.0;
	vec2 dv = vec2(cos(p.x * 6.0 + t * 1.8 + w1.r * 5.0), cos(p.y * 5.0 - t * 1.5 + w2.r * 5.0)) * (0.05 + wind * 0.06) + vec2(w1.r - 0.5, w2.r - 0.5) * 0.22;
	vec3 n = normalize(vec3(dv.x * (1.0 - ice), 1.0, dv.y * (1.0 - ice)));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	// dal basso fondale al blu profondo, con macchie morbide
	float dp = clamp(depth + sw * 0.22, 0.0, 1.0);
	vec3 col = mix(shallow * 0.92, deep, smoothstep(0.0, 0.85, dp + 0.10));
	// rete di luce che balla sul fondo: forte vicino a riva
	float net = w1.g * w2.g;
	col += (shallow * 0.8 + 0.10) * smoothstep(0.16, 0.85, net) * (0.52 - 0.32 * dp);
	// creste chiare al largo, piu' fitte col vento
	float crest = smoothstep(0.60 - wind * 0.12, 0.90, w1.b * (0.55 + w2.r * 0.8)) * (0.25 + wind * 0.6);
	col = mix(col, vec3(0.90, 0.97, 1.0), crest * 0.55);
	// schiuma: bordo frastagliato e due onde che arrivano a riva e svaniscono
	float s = 1.0 - shore;
	float rag = (w2.r - 0.5) * 0.45;
	float foam = smoothstep(0.27, 0.10, s + rag);
	for (int i = 0; i < 2; i++) {
		float f = fract(t * 0.16 + float(i) * 0.5);
		float pos = mix(1.0, 0.15, f);
		foam = max(foam, smoothstep(0.075, 0.0, abs(s + rag * 0.6 - pos)) * smoothstep(0.0, 0.35, f) * (1.0 - f * 0.4) * 0.42 * step(0.02, shore));
	}
	col = mix(col, vec3(0.95, 0.99, 1.0), foam * 0.88);
	if (ice > 0.0) {
		vec4 k = texture(nz, p * 0.24);
		vec3 ic = mix(vec3(0.30, 0.50, 0.66), vec3(0.50, 0.68, 0.80), k.r);
		ic = mix(ic, vec3(0.88, 0.95, 1.0), smoothstep(0.72, 0.98, k.g) * 0.75);
		ic *= 1.0 - 0.12 * smoothstep(0.35, 0.65, k.g) * (1.0 - smoothstep(0.65, 0.8, k.g));
		col = mix(col, ic, ice * 0.94);
	}
	if (rain > 0.0) {
		vec2 g = p * 3.4;
		vec2 id = floor(g);
		float ph = fract(TIME * 1.3 + h21(id));
		float d = length(fract(g) - 0.5);
		col += vec3(smoothstep(0.045, 0.0, abs(d - ph * 0.5)) * (1.0 - ph) * rain * 0.8);
	}
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	col = mix(col, vec3(0.78, 0.93, 1.0), fres * 0.28);
	// griglia appena accennata: serve per contare le caselle
	vec2 q = abs(fract(p + goff + 0.5) - 0.5);
	col = mix(col, mix(vec3(0.80, 0.95, 1.0), vec3(0.16, 0.34, 0.50), ice), smoothstep(0.484, 0.499, max(q.x, q.y)) * (0.20 + 0.35 * ice));
	ALBEDO = col;
	ROUGHNESS = mix(0.08, 0.35, ice);
	SPECULAR = 0.8;
}
"""

# cascata dal bordo dell'isola
const FALL_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
uniform vec3 shallow : source_color = vec3(0.14, 0.58, 0.70);
uniform float light = 1.0;
uniform float ice = 0.0;
varying float ox;
void vertex(){
	ox = VERTEX.x + MODEL_MATRIX[3].x * 0.37 + MODEL_MATRIX[3].z * 0.61;
	VERTEX.z += sin(TIME * 3.0 + VERTEX.y * 5.0 + ox * 9.0) * 0.012 * COLOR.g * (1.0 - ice);
}
void fragment(){
	float v = COLOR.g;
	float t = TIME * (1.0 - ice);
	float s1 = texture(nz, vec2(ox * 0.85, v * 0.55 - t * 0.34)).b;
	float s2 = texture(nz, vec2(ox * 0.45 + 0.4, v * 0.35 - t * 0.24)).r;
	float white = clamp(s1 * 0.75 + smoothstep(0.45, 0.85, s2) * 0.7 + smoothstep(0.045, 0.0, v) * 0.8 + v * 0.45, 0.0, 1.0);
	ALBEDO = mix(shallow * 1.05, vec3(0.95, 0.99, 1.0), white) * light;
	float side = smoothstep(1.0, 0.72, COLOR.r + (s2 - 0.5) * 0.25);
	ALPHA = side * (1.0 - smoothstep(0.35, 1.0, v + (s2 - 0.5) * 0.3)) * (0.80 + 0.2 * white);
}
"""

# colate del vulcano: rosso = calore, verde = distanza percorsa, blu = lontananza dal centro della colata
const FLOW_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
uniform float pw = 0.7;
varying vec3 lp;
void vertex(){ lp = VERTEX; }
void fragment(){
	float heat = COLOR.r;
	float e = COLOR.b;
	vec2 uv = heat > 0.97 ? lp.xz * 0.9 + vec2(TIME * 0.02, TIME * 0.013) : vec2((lp.x - lp.z) * 0.55, COLOR.g * 0.42 - TIME * 0.055 * (0.6 + pw));
	vec4 a = texture(nz, uv);
	float crust = smoothstep(0.42, 0.80, a.r * 0.75 + e * 0.55 - pw * 0.22 - a.g * 0.35);
	float k = clamp(heat * 0.85 - e * 0.55 + a.g * 0.45 + pw * 0.25, 0.0, 1.0);
	vec3 hot = mix(vec3(0.93, 0.20, 0.02), vec3(1.0, 0.86, 0.36), k * k);
	ALBEDO = mix(hot * (0.72 + 0.4 * pw), vec3(0.17, 0.055, 0.045), crust * 0.88);
}
"""

# lava per terra: crosta scura che si muove piano, crepe accese; pieno = 1 lava fissa, meno = terreno rovente
const LAVA_SHADER := """
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
uniform float pieno = 1.0;
varying vec3 wp;
varying vec2 lc;
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lc = UV - 0.5;
}
void fragment(){
	float t = TIME * 0.02;
	vec4 a = texture(nz, wp.xz * 0.46 + vec2(t, t * 0.6));
	vec4 b = texture(nz, wp.xz * 0.23 - vec2(t * 0.7, t));
	float web = max(a.g, b.g * 0.8);
	float pulse = 0.85 + 0.15 * sin(TIME * 2.2 + b.r * 6.0);
	float g = smoothstep(0.15, 0.85, web + (b.r - 0.5) * 0.5 * pieno);
	vec3 col = mix(vec3(0.23, 0.07, 0.05), mix(vec3(0.95, 0.24, 0.03), vec3(1.0, 0.82, 0.32), g * g), g) * pulse;
	float e = max(abs(lc.x), abs(lc.y)) + (a.r - 0.5) * 0.10;
	ALBEDO = col;
	ALPHA = smoothstep(0.49, 0.42, e) * mix(g * 0.95, 1.0, pieno);
}
"""

# macchie a terra dal contorno irregolare: fango, ghiaccio, bruciato
const PATCH_SHADER := """
shader_type spatial;
render_mode shadows_disabled;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
uniform vec3 ca : source_color = vec3(0.38, 0.26, 0.15);
uniform vec3 cb : source_color = vec3(0.24, 0.15, 0.09);
uniform float gloss = 0.3;
uniform float net = 0.0;
uniform float alpha = 0.95;
varying vec3 wp;
varying vec2 lc;
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lc = UV - 0.5;
}
void fragment(){
	vec4 a = texture(nz, wp.xz * 0.33);
	vec4 b = texture(nz, wp.xz * 0.9 + 0.2);
	vec3 c = mix(cb, ca, smoothstep(0.3, 0.7, a.r * 0.6 + b.r * 0.4));
	c = mix(c, vec3(1.0), smoothstep(0.75, 1.0, a.g) * net);
	float e = pow(pow(abs(lc.x), 5.0) + pow(abs(lc.y), 5.0), 0.2) + (b.r - 0.5) * 0.12;
	ALBEDO = c;
	ALPHA = smoothstep(0.49, 0.40, e) * alpha;
	ROUGHNESS = 1.0 - gloss;
	SPECULAR = gloss;
}
"""

# sagoma tratteggiata sull'acqua dove si formera' un ponte
const GHOST_SHADER := """
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec2 ends = vec2(1.0, 1.0);
void fragment(){
	vec2 p = UV - 0.5;
	float side = smoothstep(0.445, 0.455, abs(p.x)) * step(0.45, fract(UV.y * 5.0 - 0.02));
	float en = p.y < 0.0 ? ends.x : ends.y;
	float cap = smoothstep(0.450, 0.460, abs(p.y)) * step(0.45, fract(UV.x * 4.0 + 0.22)) * en;
	float pl = 0.75 + 0.25 * sin(TIME * 2.4);
	ALBEDO = vec3(1.0, 0.93, 0.62);
	ALPHA = max(max(side, cap) * pl, 0.20);
}
"""

# corrente: frecce chiare che scorrono sull'acqua
const CURRENT_SHADER := """
shader_type spatial;
render_mode unshaded, shadows_disabled;
void fragment(){
	vec2 u = UV - 0.5;
	float f = fract(u.x * 2.4 + abs(u.y) * 2.0 - TIME * 0.75);
	float a = smoothstep(0.0, 0.12, f) * smoothstep(0.42, 0.26, f);
	a *= smoothstep(0.34, 0.26, abs(u.y)) * smoothstep(0.5, 0.3, abs(u.x));
	ALBEDO = vec3(0.90, 0.98, 1.0);
	ALPHA = a * 0.8;
}
"""

# colori del terreno mondo per mondo: erba 1/2, erba del bosco 1/2, ciuffi, terra 1/2, fiori (0-1), acqua fonda/bassa
const BIOMES := {
	2: ["2a5238", "4b8058", "1d3f2c", "35614a", "8fbf98", "5c5148", "3d3733", 0.7, "123a4e", "4f96a8"],
	3: ["54452c", "7d6a3a", "3f3323", "5c4c2c", "b59a4c", "4a3029", "2c1d1b", 0.25, "17303c", "3f8a92"],
	4: ["2f6a4a", "5a9a5c", "20503a", "3f774a", "a8d08a", "8a7450", "5d4c36", 0.6, "06314f", "2b9cb8"],
	5: ["1f4a1c", "3d6e26", "143614", "2a5320", "7aa53c", "4a3520", "2f2116", 1.0, "0e3a35", "3a8f78"],
	6: ["6d8697", "95aab9", "6d8798", "90a9b8", "d5e6f0", "7f8b96", "56616d", 0.0, "1f5876", "8fd0e4"],
	7: ["3b5533", "647a45", "2c4329", "4b6138", "a0a85c", "5a4a52", "39303a", 0.5, "1d2c4a", "5273a4"],
	8: ["82794a", "b49d68", "57683a", "7c8a4c", "d8c592", "c2a468", "8f7446", 0.8, "05506e", "35c0c6"],
	9: ["3a322f", "57483f", "2a2423", "40352f", "8a5a3a", "3a2622", "1f1615", 0.0, "3a1c1a", "8a4a30"],
	10: ["37495a", "5c7683", "2a3a4a", "465d6c", "a4c4cc", "4c4858", "2f2c3a", 0.5, "1a2350", "6a7fd0"],
}
# sabbia della riva, mondo per mondo; vene di lava nel terreno
const SANDS := {1: "d9c58a", 2: "9c9680", 3: "4b3a32", 4: "dcc992", 5: "8f7a4c", 6: "d3e2ea", 7: "8d8776", 8: "efdca4", 9: "2c2220", 10: "8b90a6"}
const VEINS := {3: 0.25, 9: 0.9}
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
var vol_mat: ShaderMaterial = null
var vol_n := 9
var vol_smoke: CPUParticles3D = null
var pad_kind := {}
var fires := {}
var grass_mats: Array = []
var tree_mat: ShaderMaterial
var biome := 0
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
	"sereno": {"sun": 0.95, "sun_col": Color(1.0, 0.96, 0.88), "amb": 0.5, "amb_col": Color(0.78, 0.86, 0.95), "sky1": Color("9fd6e6"), "sky2": Color("2b7f98"), "bg": Color(0.16, 0.37, 0.42), "fog": 0.0, "fog_col": Color(0.8, 0.86, 0.9), "wet": 0.0, "wind": 0.15, "cloud": 0.7, "rain": 0.0, "leaves": 0.0, "ice": 0.0},
	"pioggia": {"sun": 0.42, "sun_col": Color(0.74, 0.82, 0.95), "amb": 0.55, "amb_col": Color(0.6, 0.7, 0.82), "sky1": Color("5d7f92"), "sky2": Color("1c4257"), "bg": Color(0.08, 0.19, 0.26), "fog": 0.02, "fog_col": Color(0.46, 0.56, 0.64), "wet": 1.0, "wind": 0.32, "cloud": 1.0, "rain": 1.0, "leaves": 0.0, "ice": 0.0},
	"vento": {"sun": 0.92, "sun_col": Color(1.0, 0.97, 0.9), "amb": 0.52, "amb_col": Color(0.8, 0.88, 0.96), "sky1": Color("a9dde2"), "sky2": Color("2f8b9c"), "bg": Color(0.18, 0.42, 0.48), "fog": 0.0, "fog_col": Color(0.8, 0.86, 0.9), "wet": 0.0, "wind": 1.0, "cloud": 0.9, "rain": 0.0, "leaves": 1.0, "ice": 0.0},
	"nebbia": {"sun": 0.62, "sun_col": Color(0.95, 0.96, 0.98), "amb": 0.75, "amb_col": Color(0.82, 0.86, 0.9), "sky1": Color("c3d0d6"), "sky2": Color("8ba3ae"), "bg": Color(0.55, 0.64, 0.68), "fog": 0.085, "fog_col": Color(0.78, 0.84, 0.87), "wet": 0.25, "wind": 0.08, "cloud": 0.25, "rain": 0.0, "leaves": 0.0, "ice": 0.0},
	"gelo": {"sun": 0.8, "sun_col": Color(0.88, 0.94, 1.0), "amb": 0.7, "amb_col": Color(0.82, 0.9, 1.0), "sky1": Color("d3e6f2"), "sky2": Color("6f9cba"), "bg": Color(0.42, 0.55, 0.66), "fog": 0.012, "fog_col": Color(0.85, 0.92, 0.98), "wet": 0.1, "wind": 0.1, "cloud": 0.5, "rain": 0.0, "leaves": 0.0, "ice": 1.0},
}


func cp(x: float, y: float) -> Vector3:
	return Vector3(x - (W - 1) / 2.0, 0.0, y - (H - 1) / 2.0)


# ---------------------------------------------------------------- modelli fatti in Blender (strumenti/blender/modelli.py)
var _mdl := {}
var _mmats := {}


func mdl_mat(n: String) -> StandardMaterial3D:
	if _mmats.has(n):
		return _mmats[n]
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.9
	if n == "metal":
		m.roughness = 0.38
		m.metallic = 0.25
		m.metallic_specular = 0.8
	elif n == "glow":
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif n == "flat":
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if n == "mat":
		m.albedo_color = Color(0.88, 0.88, 0.9)
	_mmats[n] = m
	return m


# copia di un modello: i nodi mobili si trovano per nome (rotore, testa, tavola_0 ...)
func mdl(n: String, shadow := true) -> Node3D:
	if not _mdl.has(n):
		_mdl[n] = load("res://art/models/%s.glb" % n)
	var r: Node3D = (_mdl[n] as PackedScene).instantiate()
	for c in r.get_children():
		if c is MeshInstance3D:
			var ms: Mesh = c.mesh
			for i in ms.get_surface_count():
				var om := ms.surface_get_material(i)
				if om != null and not om in _mmats.values():
					ms.surface_set_material(i, mdl_mat(om.resource_name if om.resource_name in ["mat", "metal", "glow"] else "mat"))
			if not shadow:
				c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return r


func mdl_mesh(n: String) -> Mesh:
	var r := mdl(n)
	var m: Mesh = (r.get_child(0) as MeshInstance3D).mesh
	r.free()
	return m


func put(n: String, p: Vector3, rot := 0.0, sc := 1.0, shadow := true) -> Node3D:
	var r := mdl(n, shadow)
	r.position = p
	r.rotation.y = rot
	r.scale = Vector3(sc, sc, sc)
	add_child(r)
	return r


func _multi(n: String, xfs: Array, flat := false, over: Material = null, shadow := false, data: Array = []) -> MultiMesh:
	if xfs.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = not data.is_empty()
	mm.mesh = mdl_mesh(n)
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i])
		if not data.is_empty():
			mm.set_instance_custom_data(i, data[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	if flat:
		mi.material_override = mdl_mat("flat")
	if over != null:
		mi.material_override = over
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mm


# decorazioni piccole negli angoli delle caselle libere: solo aspetto, non contano nel gioco
func add_decor(skip: Dictionary) -> void:
	var kinds: Array = ["erba", "erba", "erba", "fiori_1", "fiori_2", "fiori_3", "sassi_1", "funghi", "tronco", "cespuglio"]
	match biome:
		2: kinds = ["erba", "erba", "sassi_1", "sassi_2", "funghi", "fiori_3", "colonna"]
		3: kinds = ["sassi_lava", "sassi_lava", "erba", "tronco", "sassi_2", "ceppo"]
		4: kinds = ["erba", "erba", "sassi_1", "fiori_1", "tronco", "cespuglio"]
		5: kinds = ["erba", "erba", "funghi", "funghi", "tronco", "ceppo", "cespuglio", "fiori_2", "sassi_2"]
		6: kinds = ["cristalli", "sassi_2", "sassi_1", "cristalli"]
		7: kinds = ["erba", "erba", "sassi_2", "colonna", "fiori_3"]
		8: kinds = ["erba", "sassi_1", "fiori_2", "fiori_1", "colonna"]
		9: kinds = ["sassi_lava", "sassi_lava", "sassi_lava", "ceppo"]
		10: kinds = ["erba", "colonna", "sassi_2", "fiori_3", "cristalli"]
	var sets := {}
	for y in H:
		for x in W:
			var c := Vector2i(x, y)
			if skip.has(c):
				continue
			var ch: String = MAP[y][x]
			if ch == "L":
				if hash2(x, y, 201) < 0.09 and not biome in [3, 4, 6, 9]:
					var q := Basis(Vector3.UP, hash2(x, y, 202) * TAU).scaled(Vector3.ONE * 1.15)
					if not sets.has("ninfea"):
						sets["ninfea"] = []
					sets["ninfea"].append(Transform3D(q, cp(x, y) + Vector3((hash2(x, y, 203) - 0.5) * 0.4, -0.05, (hash2(x, y, 204) - 0.5) * 0.4)))
				elif hash2(x, y, 205) < 0.16:
					# scogli e canne solo vicino a una riva, spostati verso di essa
					var rv := Vector2i.ZERO
					for dd in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
						if is_land(x + dd.x, y + dd.y):
							rv = dd
							break
					if rv != Vector2i.ZERO:
						var wn: String = "canne" if hash2(x, y, 206) < 0.5 and not biome in [3, 4, 6, 9, 10] else "scoglio_%d" % (1 + int(hash2(x, y, 207) * 2.0) % 2)
						if biome in [3, 6, 9] and wn.begins_with("sc"):
							wn = "cristalli" if biome == 6 else "sassi_lava"
						if not sets.has(wn):
							sets[wn] = []
						var side := (hash2(x, y, 208) - 0.5) * 0.5
						sets[wn].append(Transform3D(Basis(Vector3.UP, hash2(x, y, 209) * TAU).scaled(Vector3.ONE * (0.85 + hash2(x, y, 210) * 0.35)), cp(x, y) + Vector3(rv.x * 0.3 + rv.y * side, -0.1, rv.y * 0.3 + rv.x * side)))
				continue
			if ch != ".":
				continue
			for k in 2:
				if hash2(x, y, 210 + k) > (0.42 if k == 0 else 0.2):
					continue
				var n: String = kinds[int(hash2(x, y, 220 + k) * kinds.size()) % kinds.size()]
				var big: bool = n in ["tronco", "colonna", "cristalli", "cespuglio", "ceppo"]
				if big and k == 1:
					n = kinds[0]
				var sx: float = -1.0 if hash2(x, y, 230 + k) < 0.5 else 1.0
				# sempre verso il fondo della casella: la pedina davanti resta pulita
				var off := Vector3(sx * (0.30 + hash2(x, y, 240 + k) * 0.08), 0.0, -0.34 + hash2(x, y, 250 + k) * 0.1 if k == 0 else 0.36)
				var sc: float = (0.75 if big else 0.95) + hash2(x, y, 260 + k) * 0.35
				if not sets.has(n):
					sets[n] = []
				sets[n].append(Transform3D(Basis(Vector3.UP, hash2(x, y, 270 + k) * TAU).scaled(Vector3.ONE * sc), cp(x, y) + off))
	for n in sets.keys():
		_multi(n, sets[n], n in ["erba", "ninfea", "canne", "fiori_1", "fiori_2", "fiori_3"])


# scogliera sotto i bordi del campo e nuvole più in basso: l'isola sembra davvero in alto
func add_cliffs() -> void:
	# cielo sotto l'isola: un piano lontano con una sfumatura (una sola superficie, quasi gratis)
	var sk := MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.size = Vector2(320, 320)
	sk.mesh = pl
	sky_mat = shader_mat(SKY_SHADER)
	sk.material_override = sky_mat
	sk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sk.position = Vector3(0, -9, 0)
	add_child(sk)
	var sets := {1: [], 2: [], 3: []}
	for x in W:
		var low := -0.12 if MAP[H - 1][x] == "L" else 0.0
		sets[1 + int(hash2(x, 3, 301) * 3.0) % 3].append(Transform3D(Basis(), cp(x, H - 1) + Vector3(0, low, 0.49)))
	for y in H:
		for sx in [-1, 1]:
			var cx := 0 if sx < 0 else W - 1
			var low := -0.12 if MAP[y][cx] == "L" else 0.0
			sets[1 + int(hash2(cx, y, 302) * 3.0) % 3].append(Transform3D(Basis(Vector3.UP, sx * PI / 2.0), cp(cx, y) + Vector3(sx * 0.49, low, 0)))
	# cascate: qualche casella d'acqua del bordo si versa di sotto (mai due vicine)
	var falls := []
	var last := -9
	for x in W:
		if MAP[H - 1][x] == "L" and x - last >= 3 and (hash2(x, 7, 320) < 0.55 or x - last >= 5):
			last = x
			falls.append(Transform3D(Basis(), cp(x, H - 1) + Vector3(0, -0.095, 0.56)))
	for sx in [-1, 1]:
		last = -9
		var fx := 0 if sx < 0 else W - 1
		for y in H - 1:
			if MAP[y][fx] == "L" and y - last >= 4 and hash2(fx, y, 321) < 0.5:
				last = y
				falls.append(Transform3D(Basis(Vector3.UP, sx * PI / 2.0), cp(fx, y) + Vector3(sx * 0.56, -0.095, 0)))
	if not falls.is_empty():
		fall_mat = shader_mat(FALL_SHADER)
		if BIOMES.has(biome):
			fall_mat.set_shader_parameter("shallow", Color(BIOMES[biome][9]))
		_multi("cascata", falls, false, fall_mat)
	var all := []
	for k in sets.keys():
		_multi("scogliera_%d" % k, sets[k])
		all.append_array(sets[k])
	var fm := StandardMaterial3D.new()
	fm.vertex_color_use_as_albedo = true
	fm.roughness = 1.0
	fm.albedo_color = Color(BIOMES[biome][1]) if BIOMES.has(biome) else Color(0.32, 0.55, 0.16)
	_multi("frangia", all, false, fm)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.62), Color(1, 1, 1, 0.4), Color(1, 1, 1, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	cloud_mat = StandardMaterial3D.new()
	cloud_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cloud_mat.albedo_texture = gt
	cloud_mat.render_priority = -5
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var qm := QuadMesh.new()
	qm.orientation = PlaneMesh.FACE_Y
	mm.mesh = qm
	mm.instance_count = 63
	for i in 63:
		var grp := i / 7
		var k := i % 7
		var gx := (hash2(grp, 1, 310) - 0.5) * (W + 12.0)
		var gz := -H * 0.5 - 6.0 + (grp + 0.5) / 9.0 * (H + 13.0)
		# ogni nuvola: fila di batuffoli, più grandi al centro
		var u := (k - 3) / 3.0
		var r := (1.0 - absf(u) * 0.55) * (1.7 + hash2(i, 2, 311) * 1.1)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(r * 1.3, 1, r)), Vector3(gx + u * 2.3, -3.4 - hash2(i, 4, 313) * 0.5, gz + (hash2(i, 5, 314) - 0.5) * 0.7 - (1.0 - absf(u)) * 0.35)))
	clouds = MultiMeshInstance3D.new()
	clouds.multimesh = mm
	clouds.material_override = cloud_mat
	clouds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(clouds)


const SKY_TINT := {3: [Color("e0906a"), 0.55], 5: [Color("9fc9a0"), 0.35], 6: [Color("d6ecff"), 0.4], 7: [Color("8d86b8"), 0.55], 8: [Color("8fe0dc"), 0.4], 9: [Color("c25a3c"), 0.65], 10: [Color("8f86d8"), 0.6]}
const SKY_SHADER := """
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform vec3 top : source_color = vec3(0.6, 0.85, 0.9);
uniform vec3 bot : source_color = vec3(0.15, 0.45, 0.55);
void fragment() {
	float t = SCREEN_UV.y;
	float d = distance(SCREEN_UV, vec2(0.5, 0.45));
	ALBEDO = mix(top, bot, smoothstep(0.0, 0.85, t)) * (1.06 - d * 0.22);
}
"""
var sky_mat: ShaderMaterial = null
var fall_mat: ShaderMaterial = null
var clouds: MultiMeshInstance3D = null
var cloud_mat: StandardMaterial3D = null
var vanes: Array = []


const TRAMA := preload("res://art/fx_trama.png")
var _shaders := {}


func shader_mat(code: String) -> ShaderMaterial:
	# lo stesso codice si compila una volta sola
	if not _shaders.has(code):
		var sh := Shader.new()
		sh.code = code
		_shaders[code] = sh
	var m := ShaderMaterial.new()
	m.shader = _shaders[code]
	if code.contains("sampler2D nz"):
		m.set_shader_parameter("nz", TRAMA)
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


var goals := {}
var bridges := {}
var pads := {}


func add_extras(bridge_cells: Array, pad_cells: Array, road_cells: Array) -> void:
	for c in bridge_cells:
		var n := mdl("ponte")
		n.position = cp(c.x, c.y)
		# il ponte si orienta da solo verso la terra (o l'altro ponte) che unisce
		var lk := func(x: int, y: int) -> bool:
			return x >= 0 and y >= 0 and x < W and y < H and (MAP[y][x] != "L" or bridge_cells.has(Vector2i(x, y)))
		var hz := int(lk.call(c.x - 1, c.y)) + int(lk.call(c.x + 1, c.y))
		var vt := int(lk.call(c.x, c.y - 1)) + int(lk.call(c.x, c.y + 1))
		if hz > vt:
			n.rotation.y = PI / 2.0
		# estremi liberi: li' i paletti si vedono sempre, anche quando il ponte non c'e'
		var ax := Vector2i(1, 0) if hz > vt else Vector2i(0, 1)
		var open_a: bool = not bridge_cells.has(c - ax)
		var open_b: bool = not bridge_cells.has(c + ax)
		var parts := {"beams": [], "planks": [], "posts": [], "stay": []}
		for m in n.get_children():
			var nm := String(m.name)
			var grp := "beams" if nm.begins_with("trave") else ("planks" if nm.begins_with("tavola") else "posts")
			if nm.begins_with("palo"):
				# nel verso lungo del ponte: lato - o lato + (tenendo conto della rotazione)
				var lz: float = m.position.z
				if open_a if lz < 0.0 else open_b:
					grp = "stay"
			parts[grp].append(m)
			m.set_meta("rest", m.position)
			if grp != "stay":
				m.scale = Vector3(0.001, 0.001, 0.001)
				m.visible = false
		var gh := MeshInstance3D.new()
		var gq := QuadMesh.new()
		gq.size = Vector2(0.88, 1.0)
		gq.orientation = PlaneMesh.FACE_Y
		gh.mesh = gq
		gh.material_override = shader_mat(GHOST_SHADER)
		(gh.material_override as ShaderMaterial).set_shader_parameter("ends", Vector2(1.0 if open_a else 0.0, 1.0 if open_b else 0.0))
		gh.position = Vector3(0, -0.055, 0)
		gh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(gh)
		n.set_meta("ghost", gh)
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
	var vm3 := mdl("vulcano")
	n.add_child(vm3)
	vol_mat = shader_mat(FLOW_SHADER)
	vol_glow = vm3.get_node("lava")
	vol_glow.material_override = vol_mat
	vol_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# alone caldo per terra e sulla bocca (niente luci vere: costano)
	for q in [[Vector3(0, 0.03, 0.15), 3.6, 0.42, false], [Vector3(0, 1.12, 0), 1.0, 0.5, true]]:
		var h := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2.ONE * float(q[1])
		if not q[3]:
			qm.orientation = PlaneMesh.FACE_Y
		h.mesh = qm
		var hm := StandardMaterial3D.new()
		hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		hm.albedo_texture = _soft_tex()
		hm.albedo_color = Color(1.0, 0.36, 0.08, q[2])
		if q[3]:
			hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		h.material_override = hm
		h.position = q[0]
		h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(h)
		vol_halo.append([hm, float(q[2])])
	vol_smoke = _smoke(12, 3.4, 0.55)
	vol_smoke.position = Vector3(0, 1.12, 0)
	n.add_child(vol_smoke)
	var em := _spark_particles(9, 1.7, Color(1, 0.6, 0.2, 1), 0.10)
	em.position = Vector3(0, 1.1, 0)
	em.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	em.emission_sphere_radius = 0.14
	em.direction = Vector3(0, 1, 0)
	em.spread = 28.0
	em.initial_velocity_min = 0.5
	em.initial_velocity_max = 1.1
	em.gravity = Vector3(0, -0.35, 0)
	em.emitting = true
	n.add_child(em)
	add_child(n)
	vol_node = n


var vol_halo := []


# fumo che sale: arancio alla base, poi grigio, poi svanisce
func _smoke(amount: int, life: float, size: float) -> CPUParticles3D:
	var s := CPUParticles3D.new()
	s.amount = amount
	s.lifetime = life
	s.local_coords = false
	s.direction = Vector3(0, 1, 0)
	s.spread = 9.0
	s.initial_velocity_min = 0.32
	s.initial_velocity_max = 0.5
	s.gravity = Vector3(0.06, 0.03, -0.03)
	s.angle_max = 360.0
	var qm := QuadMesh.new()
	qm.size = Vector2.ONE * size
	s.mesh = qm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _soft_tex()
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	s.material_override = m
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cv := Curve.new()
	cv.max_value = 2.4
	cv.add_point(Vector2(0, 0.5))
	cv.add_point(Vector2(0.4, 1.2))
	cv.add_point(Vector2(1, 2.2))
	s.scale_amount_curve = cv
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.12, 0.4, 1.0])
	gr.colors = PackedColorArray([Color(1, 0.5, 0.18, 0.75), Color(0.45, 0.33, 0.3, 0.7), Color(0.33, 0.3, 0.31, 0.5), Color(0.5, 0.48, 0.5, 0)])
	s.color_ramp = gr
	s.emitting = true
	return s


func set_vol(n: int) -> void:
	vol_n = n


# eruzione: getto di scintille, colonna di fumo e massi incandescenti che cadono sulle caselle colpite
func erupt_fx(cells: Array = []) -> void:
	if vol_node == null:
		return
	var p := _spark_particles(46, 1.5, Color(1, 0.55, 0.15, 1), 0.24)
	p.position = Vector3(0, 1.15, 0)
	p.one_shot = true
	p.explosiveness = 0.9
	p.direction = Vector3(0, 1, 0)
	p.spread = 32.0
	p.initial_velocity_min = 2.6
	p.initial_velocity_max = 5.0
	p.gravity = Vector3(0, -6.0, 0)
	vol_node.add_child(p)
	p.emitting = true
	var s := _smoke(16, 2.4, 0.9)
	s.position = Vector3(0, 1.2, 0)
	s.one_shot = true
	s.explosiveness = 0.6
	s.initial_velocity_min = 0.8
	s.initial_velocity_max = 1.5
	vol_node.add_child(s)
	get_tree().create_timer(3.0).timeout.connect(func():
		if is_instance_valid(p):
			p.queue_free()
		if is_instance_valid(s):
			s.queue_free())
	var i := 0
	for c in cells:
		_lapillo(cp(c.x, c.y), i * 0.07)
		i += 1


func _lapillo(to: Vector3, delay: float) -> void:
	var b := mdl("lapillo", false)
	b.scale = Vector3.ONE * 1.3
	b.visible = false
	add_child(b)
	var from: Vector3 = vol_node.position + Vector3(0, 1.15, 0)
	var tw := b.create_tween()
	tw.tween_interval(0.05 + delay)
	tw.tween_callback(func(): b.visible = true)
	tw.tween_method(func(t: float):
		b.position = from.lerp(to, t) + Vector3(0, sin(t * PI) * 1.5, 0)
		b.rotation = Vector3(t * 9.0, t * 6.0, 0), 0.0, 1.0, 0.62)
	tw.tween_callback(func():
		var k := _spark_particles(12, 0.6, Color(1, 0.55, 0.15, 1), 0.2)
		k.position = to + Vector3(0, 0.08, 0)
		k.one_shot = true
		k.explosiveness = 1.0
		k.direction = Vector3(0, 1, 0)
		k.spread = 70.0
		k.initial_velocity_min = 1.0
		k.initial_velocity_max = 2.4
		k.gravity = Vector3(0, -6, 0)
		add_child(k)
		k.emitting = true
		var t2 := k.create_tween()
		t2.tween_interval(1.2)
		t2.tween_callback(k.queue_free))
	tw.tween_property(b, "scale", Vector3.ONE * 0.01, 0.25)
	tw.tween_callback(b.queue_free)


# quadrato a terra con uno shader suo
func _fx_quad(c: Vector2i, code: String, y: float, size := 1.0) -> MeshInstance3D:
	var m := _flat_quad(c, Color(1, 1, 1), y)
	(m.mesh as QuadMesh).size = Vector2(size, size)
	m.material_override = shader_mat(code)
	return m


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
		ash_nodes[c] = _fx_quad(c, PATCH_SHADER, 0.012, 1.02)
		for kv in [["ca", Color(0.40, 0.37, 0.36)], ["cb", Color(0.22, 0.20, 0.20)], ["gloss", 0.0], ["alpha", 0.96]]:
			(ash_nodes[c].material_override as ShaderMaterial).set_shader_parameter(kv[0], kv[1])
	elif not on and ash_nodes.has(c):
		ash_nodes[c].queue_free()
		ash_nodes.erase(c)


func set_hot(c: Vector2i, on: bool) -> void:
	if on and not hot_nodes.has(c):
		hot_nodes[c] = _fx_quad(c, LAVA_SHADER, 0.018)
		(hot_nodes[c].material_override as ShaderMaterial).set_shader_parameter("pieno", 0.15)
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
	if not trees.has(c):
		return
	var first := true
	for t in trees[c]:
		var mm: MultiMesh = t[0]
		var k: int = t[1]
		var x0: Transform3D = t[2]
		var tw := create_tween()
		tw.tween_method(func(s: float): mm.set_instance_transform(k, Transform3D(x0.basis.scaled(Vector3.ONE * s), x0.origin)), 1.0, 0.01, 0.6)
		if first:
			first = false
			var b := put("alb_bruciato_1", x0.origin, 0.0, 0.01)
			(b.get_child(0) as MeshInstance3D).material_override = tree_mat
			b.create_tween().tween_property(b, "scale", Vector3.ONE * 0.9, 0.7)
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
	var mi := mdl("moneta" if kind == "c" else "cuore", false)
	mi.scale = Vector3.ONE * (1.05 if kind == "c" else 0.9)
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
	_flat_quad(c, Color(0.9, 0.8, 0.52, 0.42), 0.02)


func unflood(c: Vector2i) -> void:
	if tide_nodes.has(c):
		tide_nodes[c].visible = false


func add_raft(c: Vector2i) -> Node3D:
	var n := Node3D.new()
	n.position = cp(c.x, c.y) + Vector3(0, 0.02, 0)
	var body := Node3D.new()
	n.add_child(body)
	body.add_child(mdl("zattera", false))
	add_child(n)
	var tw := body.create_tween().set_loops()
	tw.tween_property(body, "position:y", 0.025, 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(body, "position:y", -0.015, 1.1).set_trans(Tween.TRANS_SINE)
	return n


func move_raft(n: Node3D, c: Vector2i, dur: float) -> void:
	var tw := n.create_tween()
	tw.tween_property(n, "position", cp(c.x, c.y) + Vector3(0, 0.02, 0), dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func add_tide(cells: Array) -> void:
	var wet := {}
	for c in cells:
		wet[c] = true
	for c in cells:
		var m := MeshInstance3D.new()
		m.mesh = make_water_mesh([c], wet)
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
		var m := _fx_quad(c, PATCH_SHADER, 0.012, 1.04)
		(m.material_override as ShaderMaterial).set_shader_parameter("gloss", 0.45)
		# bolle
		for i in 3:
			var s := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.035 + hash2(c.x, c.y, 50 + i) * 0.03
			sm.height = sm.radius * 1.1
			sm.radial_segments = 8
			sm.rings = 4
			s.mesh = sm
			if _mud_mat == null:
				_mud_mat = StandardMaterial3D.new()
				_mud_mat.albedo_color = Color(0.36, 0.24, 0.14)
				_mud_mat.roughness = 0.35
			s.material_override = _mud_mat
			s.position = cp(c.x, c.y) + Vector3((hash2(c.x, c.y, 20 + i) - 0.5) * 0.6, 0.01, (hash2(c.x, c.y, 40 + i) - 0.5) * 0.6)
			s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(s)


var _mud_mat: StandardMaterial3D = null


func add_current(c: Vector2i, d: String) -> void:
	var dirs := {"E": 0.0, "O": PI, "W": PI, "N": PI / 2.0, "S": -PI / 2.0}
	var m := _fx_quad(c, CURRENT_SHADER, 0.03, 0.96)
	m.rotation = Vector3(-PI / 2.0, float(dirs.get(d, 0.0)), 0)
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
		var q := _fx_quad(c, PATCH_SHADER, 0.02)
		for kv in [["ca", Color(0.86, 0.95, 1.0)], ["cb", Color(0.55, 0.78, 0.92)], ["gloss", 0.85], ["net", 0.85], ["alpha", 0.92]]:
			(q.material_override as ShaderMaterial).set_shader_parameter(kv[0], kv[1])
	elif kind == "lava":
		_fx_quad(c, LAVA_SHADER, 0.02)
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


func add_goal(c: Vector2i, kind := "faro") -> void:
	if goals.has(c):
		return
	goals[c] = put(kind, cp(c.x, c.y), 0.0, 1.0)


# forziere trovato: saltella e sparisce
func take_goal(c: Vector2i) -> void:
	if not goals.has(c):
		return
	var n: Node3D = goals[c]
	goals.erase(c)
	var tw := n.create_tween()
	tw.tween_property(n, "position:y", 0.5, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(n, "rotation:y", TAU, 0.5)
	tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.25)
	tw.tween_callback(func(): n.visible = false)


func reset_goals(cells: Array, kind: String) -> void:
	for c in cells:
		if not goals.has(c):
			add_goal(c, kind)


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
	(n.get_meta("ghost") as Node3D).visible = not down
	for k in ["beams", "planks", "posts"]:
		for m in parts[k]:
			m.visible = true
	if down:
		# i paletti danno un colpo e poi il ponte si monta tra loro
		for m in parts.stay:
			m.visible = true
			m.scale = Vector3(1.25, 0.7, 1.25)
			tw.tween_property(m, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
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
		tw.chain().tween_callback(func():
			for k in ["beams", "planks", "posts"]:
				for m in parts[k]:
					m.visible = false)


# ponte crollato per sempre: via anche i paletti
func drop_bridge(c: Vector2i) -> void:
	if not bridges.has(c):
		return
	var n: Node3D = bridges[c]
	(n.get_meta("ghost") as Node3D).visible = false
	for m in n.get_meta("parts").stay:
		var tw: Tween = m.create_tween()
		tw.tween_property(m, "scale", Vector3(1, 0.001, 1), 0.35).set_delay(0.4)
		tw.tween_callback(func(): m.visible = false)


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


func _wet_side(x: int, y: int) -> float:
	return 1.0 if x >= 0 and y >= 0 and x < W and y < H and MAP[y][x] == "L" else 0.0


func _terrain() -> void:
	var gm := shader_mat(GRASS_SHADER)
	var gm_dark := shader_mat(GRASS_SHADER)
	gm_dark.set_shader_parameter("c1", Color(0.14, 0.31, 0.10))
	gm_dark.set_shader_parameter("c2", Color(0.22, 0.43, 0.13))
	if BIOMES.has(biome):
		var bb: Array = BIOMES[biome]
		for i in 2:
			var g2: ShaderMaterial = [gm, gm_dark][i]
			g2.set_shader_parameter("c1", Color(bb[i * 2]))
			g2.set_shader_parameter("c2", Color(bb[i * 2 + 1]))
			g2.set_shader_parameter("ctuft", Color(bb[4]))
			g2.set_shader_parameter("dirt1", Color(bb[5]))
			g2.set_shader_parameter("dirt2", Color(bb[6]))
			g2.set_shader_parameter("flor", float(bb[7]))
	grass_mats = [gm, gm_dark]
	tree_mat = shader_mat(TREE_SHADER)
	water_mat = shader_mat(WATER_SHADER)
	if BIOMES.has(biome):
		water_mat.set_shader_parameter("deep", Color(BIOMES[biome][8]))
		water_mat.set_shader_parameter("shallow", Color(BIOMES[biome][9]))
	water_mat.set_shader_parameter("goff", Vector2((W - 1) / 2.0, (H - 1) / 2.0))
	for g3 in grass_mats:
		g3.set_shader_parameter("sand", Color(SANDS.get(biome, "d9c58a")))
		g3.set_shader_parameter("veins", float(VEINS.get(biome, 0.0)))
		g3.set_shader_parameter("lum", 0.86 if biome == 6 else (1.0 if biome == 8 else 1.10))
	tree_mat.set_shader_parameter("snow", 1.0 if biome == 6 else 0.0)
	var tiles := [[], []]
	var tdata := [[], []]
	var monti := {}
	var bosco := {}
	var lake_cells: Array = []
	for y in H:
		for x in W:
			var ch: String = MAP[y][x]
			var p := cp(x, y)
			if ch != "L":
				var ti := 1 if ch == "F" else 0
				tiles[ti].append(Transform3D(Basis(Vector3.UP, (int(hash2(x, y, 8) * 4.0) % 4) * PI / 2.0), p))
				tdata[ti].append(Color(_wet_side(x - 1, y), _wet_side(x + 1, y), _wet_side(x, y - 1), _wet_side(x, y + 1)))
			if ch == "L":
				lake_cells.append(Vector2i(x, y))
			elif ch == "F":
				var n := 3 + int(hash2(x, y, 1) * 2.0)
				var names := tree_names()
				for i in n:
					var ta := (float(i) / n + hash2(x, y, 9)) * TAU
					var tp := Vector3(cos(ta) * 0.27 + (hash2(x, y, 10 + i) - 0.5) * 0.12, 0, sin(ta) * 0.25 + (hash2(x, y, 30 + i) - 0.5) * 0.12)
					var tn: String = "alb_" + names[int(hash2(x, y, 50 + i) * names.size()) % names.size()]
					var sc := 0.78 + hash2(x, y, 70 + i) * 0.3
					if not bosco.has(tn):
						bosco[tn] = []
					bosco[tn].append([Transform3D(Basis(Vector3.UP, hash2(x, y, 110 + i) * TAU).scaled(Vector3.ONE * sc), p + tp), Vector2i(x, y)])
			elif ch == "M":
				var mn := "montagna_lava_%d" % (1 + int(hash2(x, y, 5) * 2.0) % 2) if biome in [3, 9] else "montagna_%d" % (1 + int(hash2(x, y, 5) * 3.0) % 3)
				if not monti.has(mn):
					monti[mn] = []
				monti[mn].append(Transform3D(Basis(Vector3.UP, (hash2(x, y, 6) - 0.5) * 1.6).scaled(Vector3.ONE * (0.98 + hash2(x, y, 7) * 0.12)), p + Vector3(0, 0, -0.04)))
			elif ch == "S":
				make_station(p, Vector2i(x, y))
			elif ch == "1" or ch == "2":
				make_base(p, ch == "1")
	_multi("zolla", tiles[0], false, gm, false, tdata[0])
	_multi("zolla", tiles[1], false, gm_dark, false, tdata[1])
	for bk in bosco.keys():
		var mb := _multi(bk, bosco[bk].map(func(q): return q[0]), false, tree_mat, true)
		for i in bosco[bk].size():
			var bc: Vector2i = bosco[bk][i][1]
			if not trees.has(bc):
				trees[bc] = []
			trees[bc].append([mb, i, bosco[bk][i][0]])
	for mk in monti.keys():
		_multi(mk, monti[mk], false, null, true)
	if lake_cells.size() > 0:
		var wmi := MeshInstance3D.new()
		wmi.mesh = make_water_mesh(lake_cells)
		wmi.material_override = water_mat
		wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(wmi)


# una griglia per casella; colore: r = vicinanza alla riva (schiuma), g = profondita' (distanza dalla terra)
func make_water_mesh(cells: Array, wet := {}) -> ArrayMesh:
	var N := 6
	var vv := PackedVector3Array()
	var nn := PackedVector3Array()
	var cc := PackedColorArray()
	var ii := PackedInt32Array()
	for c in cells:
		var near: Array = []
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				if is_land(c.x + dx, c.y + dy) and not wet.has(c + Vector2i(dx, dy)):
					near.append(Vector2(dx, dy))
		var o := cp(c.x, c.y)
		var b0 := vv.size()
		for j in N + 1:
			for i in N + 1:
				var q := Vector2(float(i) / N - 0.5, float(j) / N - 0.5)
				var d := 2.0
				for k in near:
					var e := (q - k as Vector2).abs() - Vector2(0.5, 0.5)
					d = minf(d, Vector2(maxf(e.x, 0.0), maxf(e.y, 0.0)).length())
				vv.append(Vector3(o.x + q.x, -0.10, o.z + q.y))
				nn.append(Vector3.UP)
				cc.append(Color(clampf(1.0 - d / 0.42, 0.0, 1.0), clampf(d / 1.5, 0.0, 1.0) if wet.is_empty() else minf(0.4, d), 0, 1))
		for j in N:
			for i in N:
				var a := b0 + j * (N + 1) + i
				ii.append_array([a, a + 1, a + N + 1, a + 1, a + N + 2, a + N + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vv
	arr[Mesh.ARRAY_NORMAL] = nn
	arr[Mesh.ARRAY_COLOR] = cc
	arr[Mesh.ARRAY_INDEX] = ii
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am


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
	var b := put("base", p)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.98, 0.78, 0.22) if gold else Color(0.35, 0.55, 0.95)
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = 0.45
	(b.get_node("anello") as MeshInstance3D).material_override = m


func make_station(p: Vector3, cell: Vector2i) -> void:
	var n := put("stazione", p)
	var pm_ := StandardMaterial3D.new()
	pm_.albedo_color = Color(0.62, 0.64, 0.66)
	pm_.roughness = 0.7
	pm_.emission_enabled = true
	pm_.emission = Color(0, 0, 0)
	(n.get_node("anello") as MeshInstance3D).material_override = pm_
	station_discs[cell] = pm_
	spinners.append(n.get_node("rotore"))
	vanes.append(n.get_node("banderuola"))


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
	m.emission_energy_multiplier = 0.7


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
	if sky_mat != null:
		var bt: Array = SKY_TINT.get(biome, [Color(1, 1, 1), 0.0])
		var s1: Color = (p.sky1 as Color).lerp(bt[0], bt[1])
		sky_mat.set_shader_parameter("top", s1)
		sky_mat.set_shader_parameter("bot", (p.sky2 as Color).lerp((bt[0] as Color).darkened(0.55), bt[1]))
	if cloud_mat != null:
		var bc: Array = SKY_TINT.get(biome, [Color(1, 1, 1), 0.0])
		var cc: Color = (p.sky1 as Color).lerp(bc[0], bc[1]).lerp(Color(1, 1, 1), 0.6)
		cloud_mat.albedo_color = Color(cc.r, cc.g, cc.b, 1.0)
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
	water_mat.set_shader_parameter("rain", p.rain)
	water_mat.set_shader_parameter("wind", p.wind)
	water_mat.set_shader_parameter("ice", p.get("ice", 0.0))
	if fall_mat != null:
		fall_mat.set_shader_parameter("ice", p.get("ice", 0.0))
		fall_mat.set_shader_parameter("light", 0.45 + p.sun * 0.55)


func wind_strength() -> float:
	return cur.get("wind", 0.15)


func set_weather(kind: String, dir: Vector2) -> void:
	weather = kind
	wdir = dir
	for v in vanes:      # la freccia guarda da dove arriva il vento
		var to := atan2(-dir.y, dir.x)
		v.create_tween().tween_property(v, "rotation:y", lerp_angle(v.rotation.y, to, 1.0), 1.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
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
	if clouds != null:
		clouds.position.x = sin(Time.get_ticks_msec() / 14000.0) * 1.2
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
		var lk := 0.5 + base * 0.28 + 0.16 * sin(tt2 * sp)
		vol_mat.set_shader_parameter("pw", clampf(lk * 1.1 - 0.2, 0.2, 1.2))
		for hq in vol_halo:
			(hq[0] as StandardMaterial3D).albedo_color.a = hq[1] * lk * 1.5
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
		wf_burnt[c] = _fx_quad(c, PATCH_SHADER, 0.02)
		for kv in [["ca", Color(0.16, 0.13, 0.12)], ["cb", Color(0.07, 0.055, 0.05)], ["gloss", 0.0], ["alpha", 0.75]]:
			(wf_burnt[c].material_override as ShaderMaterial).set_shader_parameter(kv[0], kv[1])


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


# ---------------------------------------------------------------- barili, balista
var balls := {}


func add_barrel(c: Vector2i) -> Node3D:
	var n := put("barile", cp(c.x, c.y), hash2(c.x, c.y, 90) * 0.8 - 0.4, 1.25)
	var sp: Node3D = n.get_node("scintilla")
	var tw := sp.create_tween().set_loops()
	tw.tween_property(sp, "scale", Vector3.ONE * 1.7, 0.12)
	tw.tween_property(sp, "scale", Vector3.ONE * 0.8, 0.16)
	return n


func add_balista(c: Vector2i) -> void:
	var n := put("balista", cp(c.x, c.y) + Vector3(0, 0, -0.12), 0.0, 0.95)
	for k in ["testa", "dardo"]:
		(n.get_node(k) as Node3D).rotation.y = PI
	balls[c] = n


func bal_load(c: Vector2i, on: bool) -> void:
	if balls.has(c):
		(balls[c].get_node("dardo") as Node3D).visible = on


func bal_shot(c: Vector2i, to: Vector2i) -> void:
	var n: Node3D = balls[c]
	var d := cp(to.x, to.y) - cp(c.x, c.y)
	var ang := atan2(d.x, d.z)
	var tw := create_tween().set_parallel(true)
	for k in ["testa", "dardo"]:
		var h: Node3D = n.get_node(k)
		tw.tween_property(h, "rotation:y", h.rotation.y + angle_difference(h.rotation.y, ang), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tw.finished
	(n.get_node("dardo") as Node3D).visible = false
	var a := mdl("dardo", false)
	add_child(a)
	var p0 := cp(c.x, c.y) + Vector3(0, 0.5, 0)
	var p1 := cp(to.x, to.y) + Vector3(0, 0.45, 0)
	var arc := 0.25 + d.length() * 0.07
	var pos := func(t: float) -> Vector3: return p0.lerp(p1, t) + Vector3(0, sin(t * PI) * arc, 0)
	var t2 := create_tween()
	t2.tween_method(func(t: float):
		var here: Vector3 = pos.call(t)
		var nx: Vector3 = pos.call(t + 0.03)
		a.look_at_from_position(here, here - (nx - here).normalized(), Vector3.UP), 0.0, 1.0, 0.09 * d.length())
	await t2.finished
	a.queue_free()


# scoppio: palla di fuoco, scintille, fumo e bruciatura a terra
func boom(c: Vector2i) -> void:
	var p := cp(c.x, c.y)
	var soft := _soft_tex()
	# lampo
	var fl := Sprite3D.new()
	fl.texture = soft
	fl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	fl.shaded = false
	fl.no_depth_test = true
	fl.render_priority = 6
	fl.modulate = Color(1, 0.92, 0.65)
	fl.pixel_size = 3.6 / 64.0
	fl.position = p + Vector3(0, 0.4, 0)
	fl.scale = Vector3.ONE * 0.3
	add_child(fl)
	var tf := fl.create_tween().set_parallel(true)
	tf.tween_property(fl, "scale", Vector3.ONE, 0.09)
	tf.tween_property(fl, "modulate:a", 0.0, 0.3).set_delay(0.06)
	tf.chain().tween_callback(fl.queue_free)
	# palle di fuoco che diventano fumo, doghe e scintille
	for k in ["fuoco", "doghe", "scintille"]:
		var s := CPUParticles3D.new()
		s.one_shot = true
		s.explosiveness = 0.96
		s.direction = Vector3(0, 1, 0)
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.position = p + Vector3(0, 0.25, 0)
		var qm := QuadMesh.new()
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		if k == "doghe":
			var bx := BoxMesh.new()
			bx.size = Vector3(0.07, 0.26, 0.025)
			s.mesh = bx
			m.albedo_color = Color(0.62, 0.36, 0.16)
			s.amount = 9
			s.lifetime = 0.9
			s.spread = 60.0
			s.initial_velocity_min = 2.2
			s.initial_velocity_max = 4.2
			s.gravity = Vector3(0, -9, 0)
			s.angular_velocity_min = -500.0
			s.angular_velocity_max = 500.0
		else:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
			m.billboard_keep_scale = true
			m.albedo_texture = soft
			var fire: bool = k == "fuoco"
			qm.size = Vector2.ONE * (1.15 if fire else 0.13)
			s.mesh = qm
			s.amount = 16 if fire else 24
			s.lifetime = 0.95 if fire else 0.75
			s.spread = 95.0
			s.initial_velocity_min = 0.5 if fire else 2.5
			s.initial_velocity_max = 2.0 if fire else 5.0
			s.damping_min = 2.0 if fire else 0.0
			s.damping_max = 3.0 if fire else 0.0
			s.gravity = Vector3(0, 0.8, 0) if fire else Vector3(0, -7, 0)
			var cv := Curve.new()
			cv.add_point(Vector2(0, 0.35))
			cv.add_point(Vector2(0.3, 1.0))
			cv.add_point(Vector2(1, 0.75 if fire else 0.1))
			s.scale_amount_curve = cv
			var gr := Gradient.new()
			gr.offsets = PackedFloat32Array([0.0, 0.25, 0.55, 1.0])
			gr.colors = PackedColorArray([Color(1, 0.95, 0.6, 1), Color(1, 0.55, 0.12, 1), Color(0.36, 0.29, 0.26, 0.7), Color(0.3, 0.29, 0.29, 0)]) if fire else PackedColorArray([Color(1, 1, 0.8, 1), Color(1, 0.85, 0.35, 1), Color(1, 0.6, 0.2, 1), Color(1, 0.4, 0.1, 0)])
			s.color_ramp = gr
		s.material_override = m
		add_child(s)
		s.emitting = true
		var tt := s.create_tween()
		tt.tween_interval(1.6)
		tt.tween_callback(s.queue_free)
	var q := _flat_quad(c, Color(0.08, 0.05, 0.04, 0.6), 0.016)
	(q.mesh as QuadMesh).size = Vector2(1.7, 1.7)
	(q.material_override as StandardMaterial3D).albedo_texture = soft
	var tq := q.create_tween()
	tq.tween_interval(14.0)
	tq.tween_property(q.material_override, "albedo_color:a", 0.0, 4.0)
	tq.tween_callback(q.queue_free)


var _soft: GradientTexture2D = null


func _soft_tex() -> GradientTexture2D:
	if _soft == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.7), Color(1, 1, 1, 0)])
		_soft = GradientTexture2D.new()
		_soft.gradient = g
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.width = 64
		_soft.height = 64
	return _soft


# ---------------------------------------------------------------- colpi: frecce, sfere magiche, fendente
func shot(from: Vector3, to: Vector3, kind: String) -> void:
	var n: Node3D
	if kind == "freccia":
		n = mdl("dardo", false)
		n.scale = Vector3.ONE * 1.5
	else:
		var s := Sprite3D.new()
		s.texture = _soft_tex()
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.shaded = false
		s.pixel_size = 0.55 / 64.0
		s.modulate = Color(0.55, 0.9, 1.0) if kind == "magia" else Color(0.55, 0.5, 0.45)
		s.render_priority = 7
		n = s
	add_child(n)
	var arc := 0.28 + from.distance_to(to) * 0.1
	var pos := func(t: float) -> Vector3: return from.lerp(to, t) + Vector3(0, sin(t * PI) * arc, 0)
	var tw := n.create_tween()
	tw.tween_method(func(t: float):
		var here: Vector3 = pos.call(t)
		var nx: Vector3 = pos.call(t + 0.03)
		n.position = here
		if kind == "freccia":
			var sc := n.scale
			n.look_at_from_position(here, here - (nx - here).normalized(), Vector3.UP)
			n.scale = sc, 0.0, 1.0, 0.16 + from.distance_to(to) * 0.06)
	await tw.finished
	n.queue_free()


func slash(p: Vector3, dir: Vector3, col := Color(1, 0.97, 0.85)) -> void:
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 15:
		var t := i / 14.0
		var a := lerpf(-1.25, 1.25, t)
		var th := sin(t * PI) * 0.2
		for r in [0.62, 0.62 - th]:
			im.surface_set_color(Color(col.r, col.g, col.b, (0.25 + 0.75 * t) if r > 0.6 else 0.0))
			im.surface_add_vertex(Vector3(sin(a) * r, 0, cos(a) * r))
	im.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = im
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = true
	m.render_priority = 7
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = p + Vector3(0, 0.55, 0) + dir * 0.15
	var ry := atan2(dir.x, dir.z)
	mi.rotation = Vector3(0.35, ry - 0.9, 0)
	add_child(mi)
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(mi, "rotation:y", ry + 0.7, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.14).set_delay(0.12)
	tw.chain().tween_callback(mi.queue_free)


# mossa del boss: un lampo su ogni casella segnata
func strike(cells: Array, col := Color(0.9, 0.55, 1.0)) -> void:
	for i in cells.size():
		var c: Vector2i = cells[i]
		var s := Sprite3D.new()
		s.texture = _soft_tex()
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.shaded = false
		s.no_depth_test = true
		s.render_priority = 6
		s.modulate = Color(col.r, col.g, col.b, 0.0)
		s.pixel_size = 1.5 / 64.0
		s.position = cp(c.x, c.y) + Vector3(0, 0.35, 0)
		s.scale = Vector3(0.5, 1.7, 0.5)
		add_child(s)
		var tw := s.create_tween()
		tw.tween_interval((i % 7) * 0.03)
		tw.tween_property(s, "modulate:a", 0.95, 0.06)
		tw.set_parallel(true)
		tw.tween_property(s, "modulate:a", 0.0, 0.35).set_delay(0.08)
		tw.tween_property(s, "scale", Vector3(1.1, 0.5, 1.1), 0.35)
		tw.chain().tween_callback(s.queue_free)
