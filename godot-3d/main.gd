extends Node3D
## Isole al Vento · livello 1-1 «Primi passi» in Godot (3D, completo).
## Grafica delle pedine, interfaccia ed effetti: di Muse. Terreno 3D, acqua, alberi, montagne, meteo: generati dal codice.

const WorldScript := preload("res://world.gd")
const Sty := preload("res://sty.gd")

var ROUNDS := 14
var HOLD_NEEDED := 2
var level_id := "1-1"
var LV: Dictionary = {}
var MAP: Array = []
var VMAP: Array = []
var LEVEL_NAME := ""
var LEVEL_DESC := ""
var LEVEL_TIP := ""
var goal_t := "stations"
var allow: Array = []
var can_rec := false
var e_rec := false
var base_fall := false
var wild := false
var maxu := 8
var coins := 0
var ecoins := 0
var kills := 0
var uid_n := 1
var wx: Array = []
var waves: Array = []
var pads: Array = []
var sectors: Array = []
var vm := {}
var sec_nodes: Array = []
var bridge_down := {}
var wind_br: Array = []
var wf := {}
var burnt := {}
var bases := {}
var rec_open := false
var diff := 1
var vol = null
var erupt_every := 0
var ash := {}
var hot := {}
var dr = null
var wear := {}
var wlabels := {}
var no_undo := false
var lbl_erupt: Label = null
var fixed_br := []
var tide := {}
var tide_done := {}
var curs := {}
var mud_c := []
var pick_sel := {}
var pick_on := false
var stealth_n := 0
var big_ui := false
var spk := {}
var draws := {}
var draw_open := {}
var draw_every := 1
var fl_n := 0
var got := []
var thawed_n := 0
var held_all := false
var rec_n := 0
var sea := false
var fog_r := 0
var fire_on := {}
var item = null
var dlv := 0
var carry_n := 1
var crystal: Sprite3D = null
var btn_abil: Control = null
var btn_tame: Control = null
const TAME_COST := 3
var ai_skip := 0.0
var ai_rec := 0.5
var rf = null
var rf_mode := false
var aid_mode := false
var relic_mode := false
var xp_d: Dictionary = {}
var kt: Dictionary = {}
var rel_hp := 0
var rel_atk := 0
var rel_mv := 0
var relic_ch: Array = []
const RELICS := {"hp": ["Elmo del Capitano", "+1 vita a tutte le tue unità, anche a quelle che recluterai"], "atk": ["Spada affilata", "+1 attacco a tutte le tue unità"], "mv": ["Stivali di vento", "+1 passo a tutte le tue unità"], "gold": ["Borsa piena", "+6 monete subito"], "heal": ["Cuore antico", "Cura del tutto le tue unità"]}
var aid_n := 0
var aid_used := {}
var aid_video := false
const DIFFN := ["Facile", "Medio", "Alta"]
const RFW := {
	"sereno": {"G": 1, "A": 1, "E": 1, "K": 1, "W": 1, "L": 1, "H": 1, "B": 1, "R": 1},
	"vento": {"G": 1, "A": 1, "E": 1.6, "K": 1.8, "W": 1.5, "L": 1, "H": 1, "B": 0.6, "R": 1.5},
	"pioggia": {"G": 2, "A": 1.4, "E": 0.8, "K": 0.8, "W": 1, "L": 1.6, "H": 1.5, "B": 0.5, "R": 1},
	"nebbia": {"G": 1.6, "A": 0.5, "E": 2, "K": 1, "W": 1, "L": 1.2, "H": 1, "B": 0.3, "R": 1.2},
	"gelo": {"G": 2, "A": 1, "E": 0.8, "K": 1.5, "W": 0.8, "L": 1.5, "H": 1.4, "B": 0.8, "R": 1},
}
var next_level := ""
var LEVEL_ORDER: Array = []
var vip_id := 0
var pickups: Dictionary = {}
# caselle mobili: zattere che scorrono, maree, terreno che crolla
var rafts: Array = []
var crumb: Dictionary = {}
var ebb: Dictionary = {}
var ebb_every := 2
# macchine e altezze: barili di polvere, baliste (cella -> round in cui è di nuovo carica), torri di guardia
var barrels: Dictionary = {}
var bal: Dictionary = {}
var towers: Dictionary = {}
const TOWER_H := 0.42
const BARREL_DMG := 4
const BAL_DMG := 5
const BAL_MIN := 2
const BAL_MAX := 5
var explored: Dictionary = {}
var rep_log: Array = []
var rep_on := false
var rep_i := 0
var rep_layer: Control = null
var rep_timer: Timer = null
var wxpick_used := false
var vip_hit := 0
var vip_name := ""
const UT := {
	"G": {"n": "Guerriero", "hp": 10, "atk": 4, "mv": 2, "rg": 1, "img": "guerriero", "cost": 3},
	"A": {"n": "Arciere", "hp": 6, "atk": 4, "mv": 2, "rg": 2, "img": "arciere", "cost": 3},
	"E": {"n": "Esploratore", "hp": 6, "atk": 3, "mv": 4, "rg": 1, "img": "esploratore", "cost": 2},
	"L": {"n": "Lanciere", "hp": 9, "atk": 3, "mv": 2, "rg": 1, "img": "lanciere", "cost": 3},
	"W": {"n": "Sciamano", "hp": 6, "atk": 2, "mv": 2, "rg": 2, "img": "sciamano", "cost": 4},
	"Z": {"n": "Goblin", "hp": 3, "atk": 2, "mv": 3, "rg": 1, "img": "goblin", "cost": 99},
	"U": {"n": "Lupo", "hp": 5, "atk": 3, "mv": 4, "rg": 1, "img": "lupo", "cost": 99},
	"K": {"n": "Cavaliere", "hp": 8, "atk": 5, "mv": 4, "rg": 1, "img": "cavaliere", "cost": 5},
	"H": {"n": "Guaritore", "hp": 6, "atk": 1, "mv": 3, "rg": 1, "img": "guaritore", "cost": 4},
	"O": {"n": "Orso", "hp": 14, "atk": 5, "mv": 2, "rg": 1, "img": "orso", "cost": 99},
	"B": {"n": "Balestriere", "hp": 5, "atk": 5, "mv": 1, "rg": 3, "img": "balestriere", "cost": 5},
	"R": {"n": "Alfiere", "hp": 7, "atk": 2, "mv": 3, "rg": 1, "img": "alfiere", "cost": 4},
	"T": {"n": "Troll", "hp": 16, "atk": 4, "mv": 2, "rg": 1, "img": "troll", "cost": 99},
	"C": {"n": "Orco", "hp": 8, "atk": 4, "mv": 2, "rg": 1, "img": "orco", "cost": 99},
	"Q": {"n": "Golem", "hp": 20, "atk": 4, "mv": 1, "rg": 1, "img": "golem", "cost": 99},
	"D": {"n": "Drago", "hp": 22, "atk": 5, "mv": 4, "rg": 1, "img": "drago", "cost": 99},
}
const UPP := {"G": "hahhah", "L": "hhahha", "K": "hahahh", "A": "hhahah", "E": "hhahha", "W": "hahhah", "H": "hhhhha", "R": "hhahhh", "B": "hahahh"}
const UPW := [1, 2, 3, 5, 7, 9]
const PMULT := [0.6, 1.0, 1.5]


func upb(t: String, k: int) -> Dictionary:
	var p: String = str(UPP.get(t, "")).substr(0, k)
	return {"hp": p.count("h"), "atk": p.count("a")}


func up_level(t: String) -> int:
	var sv := ConfigFile.new()
	sv.load("user://save.cfg")
	return int(sv.get_value("up", t, 0))


const BOSSN := {"Il Pescatore": "pescatore", "Il Mercante": "mercante", "Capitano Burrasca": "burrasca", "Il Lupo Alfa": "lupo_alfa", "Il Troll del ponte": "troll_ponte", "Signora della Nebbia": "nebbia", "Re del Vulcano": "vulcano", "Il Gigante di cenere": "gigante", "sentinella": "sentinella", "ladro": "ladro", "spirito_nebbia": "spirito_nebbia", "cinghiale": "cinghiale", "lupo_alfa": "lupo_alfa", "Il Re Orso": "re_orso", "Druido Antico": "druido", "Ammiraglio Fulmine": "fulmine", "Il Costruttore di ponti": "costruttore", "Il Vulcanologo": "vulcanologo", "Il Guardiano del faro": "guardiano_faro", "granchio": "granchio", "serpente_mare": "serpente_mare", "Regina del Gelo": "gelo", "Signore dei Tuoni": "tuoni", "Re delle Maree": "maree", "Titano di Magma": "titano", "Generale Bora": "bora", "Signore dei Venti": "venti", "mercante": "mercante"}
const AB := {
	"E": {"n": "Scatto", "cd": 4, "inst": true, "d": "+2 passi questo turno (se non ti sei ancora mosso)"},
	"G": {"n": "Grido", "cd": 5, "inst": true, "d": "Tu e gli amici entro 2 caselle: +2 attacco questo turno"},
	"A": {"n": "Raffica", "cd": 3, "inst": false, "d": "Il prossimo colpo fa +2 danni"},
	"K": {"n": "Carica", "cd": 4, "inst": false, "d": "Il prossimo colpo fa +3 danni e il nemico non contrattacca"},
	"B": {"n": "Tiro mirato", "cd": 4, "inst": false, "d": "Il prossimo colpo fa +3 danni"},
	"W": {"n": "Onda", "cd": 5, "inst": false, "d": "Il prossimo colpo fa +1 e stordisce il nemico: salta il suo turno"},
	"L": {"n": "Muro di scudi", "cd": 4, "inst": true, "d": "Fino al tuo prossimo turno subisce 2 danni in meno"},
	"H": {"n": "Benedizione", "cd": 3, "inst": true, "d": "Cura di 3 punti vita gli amici entro 2 caselle"},
	"R": {"n": "Stendardo", "cd": 4, "inst": true, "d": "Gli amici entro 2 caselle che non si sono mossi: +2 passi"},
}
const UDESC := {
	"L": "Contrattacca con tutta la forza.",
	"K": "Veloce e forte, ma il bosco lo frena (3 passi).",
	"H": "A inizio turno cura di 2 vita le unità amiche vicine.",
	"W": "Da 2 caselle (la spinta arriva più avanti).",
	"Z": "Selvatico, fragile: arriva a sciami.",
	"U": "Branco: +1 attacco per ogni altro lupo vicino.",
	"O": "Furia: con metà vita o meno fa +2 danni.",
	"B": "Colpisce da 3 caselle, ma si muove di una sola.",
	"R": "Le unità amiche vicine a lui fanno 1 passo in più.",
	"T": "Selvatico. Rigenera 2 vita a ogni suo turno.",
	"C": "Selvatico, brutale: ogni volta che abbatte qualcuno si cura di 3 vita.",
	"Q": "Di roccia: -1 a ogni colpo subito, immune a fuoco e cenere.",
	"D": "Vola sopra tutto. Prepara un soffio di fuoco su una striscia di caselle.",
}
const WE := {
	"sereno": {"n": "Sereno", "d": "Nessun effetto."},
	"pioggia": {"n": "Pioggia", "d": "Passi −1 e danno da lontano −1."},
	"vento": {"n": "Vento", "d": "A fine round spinge le unità di una casella. I boschi riparano. Gli arcieri tirano 1 casella più lontano con il vento a favore e 1 meno con il vento contro."},
	"nebbia": {"n": "Nebbia", "d": "Vedi solo a 2 caselle. Gli arcieri colpiscono solo da vicino."},
	"gelo": {"n": "Gelo", "d": "Laghi percorribili. Se il gelo finisce, torni a riva."},
}
const WCYCLE := ["sereno", "pioggia", "vento", "nebbia"]
const WDIRS := {"E": Vector2i(1, 0), "O": Vector2i(-1, 0), "N": Vector2i(0, -1), "S": Vector2i(0, 1)}
const DIRN := {"E": "(E)", "O": "(O)", "N": "(N)", "S": "(S)"}
const TERRAIN := {
	"P": ["Prato", "Nessun effetto."],
	"F": ["Bosco", "Costa 2 passi, −1 ai colpi ricevuti, ripara dal vento."],
	"L": ["Lago", "Invalicabile."],
	"M": ["Monte", "Invalicabile."],
	"S": ["Stazione meteo", "Chi la occupa a fine round prende +1 moneta e vede un round di meteo in più."],
	"1": ["La tua base", "Qui compaiono le unità reclutate. Occuparla non fa vincere."],
	"2": ["Base nemica", "Qui compaiono le sue unità. Occuparla non fa vincere."],
	"R": ["Strada", "Chi parte da qui senza essersi mosso ha +1 passo."],
	"T": ["Faro", "La meta: porta qui chi devi scortare."],
	"q": ["Ponte levatoio", "Si abbassa solo mentre una tua pedina preme la pedana."],
}
const HELP := "Tocca una tua unità, poi una casella chiara per muoverla."
const SFX := ["sel", "move", "hit", "kill", "win", "lose", "tap", "w_sereno", "w_pioggia", "w_vento", "w_nebbia"]
const ART := ["arciere_blu_normale.webp", "arciere_blu_stanca.webp", "arciere_oro_normale.webp", "arciere_oro_stanca.webp", "attacco.webp", "eff_colpo.webp", "eff_foglia_a.webp", "eff_foglia_b.webp", "eff_fumo.webp", "eff_goccia.webp", "eff_nebbia.webp", "eff_onda_vento.webp", "eff_scintilla.webp", "esploratore_blu_normale.webp", "esploratore_blu_stanca.webp", "esploratore_oro_normale.webp", "esploratore_oro_stanca.webp", "gittata.webp", "guerriero_blu_normale.webp", "guerriero_blu_stanca.webp", "guerriero_oro_normale.webp", "guerriero_oro_stanca.webp", "icona_meteo_nebbia.webp", "icona_meteo_pioggia.webp", "icona_meteo_sereno.webp", "icona_meteo_vento.webp", "icona_moneta.webp", "passi.webp", "stazione_0.webp", "stazione_40.webp", "stazione_80.webp", "ui_anello_selezione.webp", "ui_bottone_oro_disattivo.webp", "ui_bottone_oro_normale.webp", "ui_bottone_oro_premuto.webp", "ui_casella_attacco.webp", "ui_casella_libera.webp", "ui_casella_pericolo.webp", "ui_hp_barra.webp", "ui_hud_obiettivo.webp", "ui_pannello_info.webp", "ui_pannello_meteo.webp", "vita.webp", "lanciere_blu_normale.webp", "lanciere_blu_stanca.webp", "lanciere_oro_normale.webp", "lanciere_oro_stanca.webp", "sciamano_blu_normale.webp", "sciamano_blu_stanca.webp", "sciamano_oro_normale.webp", "sciamano_oro_stanca.webp", "goblin_selvatico_normale.webp", "goblin_selvatico_stanca.webp", "lupo_selvatico_normale.webp", "lupo_selvatico_stanca.webp", "orso_selvatico_normale.webp", "orso_selvatico_stanca.webp", "boss_re_orso_normale.webp", "boss_re_orso_stanca.webp", "boss_cinghiale_normale.webp", "boss_cinghiale_stanca.webp", "cavaliere_blu_normale.webp", "cavaliere_blu_stanca.webp", "cavaliere_oro_normale.webp", "cavaliere_oro_stanca.webp", "boss_mercante_normale.webp", "boss_mercante_stanca.webp", "boss_burrasca_normale.webp", "boss_burrasca_stanca.webp", "pedana_ponte_su.webp", "pedana_ponte_giu.webp", "balestriere_blu_normale.webp", "balestriere_blu_stanca.webp", "balestriere_oro_normale.webp", "balestriere_oro_stanca.webp", "alfiere_blu_normale.webp", "alfiere_blu_stanca.webp", "alfiere_oro_normale.webp", "alfiere_oro_stanca.webp", "guaritore_blu_normale.webp", "guaritore_blu_stanca.webp", "guaritore_oro_normale.webp", "guaritore_oro_stanca.webp", "troll_selvatico_normale.webp", "troll_selvatico_stanca.webp", "boss_sentinella_normale.webp", "boss_sentinella_stanca.webp", "boss_spirito_nebbia_normale.webp", "boss_spirito_nebbia_stanca.webp", "boss_ladro_normale.webp", "boss_ladro_stanca.webp", "boss_nebbia_normale.webp", "boss_nebbia_stanca.webp", "boss_troll_ponte_normale.webp", "boss_troll_ponte_stanca.webp", "icona_meteo_gelo.webp", "cristallo_terra.webp", "cristallo_portato.webp", "braciere_acceso_1.webp", "braciere_acceso_2.webp", "braciere_acceso_3.webp", "braciere_acceso_4.webp", "braciere_spento.webp", "pedana_fuoco_giu.webp", "pedana_fuoco_su.webp", "golem_selvatico_normale.webp", "golem_selvatico_stanca.webp", "drago_selvatico_normale.webp", "drago_selvatico_stanca.webp", "boss_gigante_normale.webp", "boss_gigante_stanca.webp", "boss_vulcano_normale.webp", "boss_vulcano_stanca.webp", "boss_lupo_alfa_normale.webp", "boss_lupo_alfa_stanca.webp", "boss_pescatore_normale.webp", "boss_pescatore_stanca.webp", "terreno_cenere_a.webp", "orco_selvatico_normale.webp", "orco_selvatico_stanca.webp", "boss_druido_normale.webp", "boss_druido_stanca.webp", "boss_fulmine_normale.webp", "boss_fulmine_stanca.webp", "boss_costruttore_normale.webp", "boss_costruttore_stanca.webp", "boss_vulcanologo_normale.webp", "boss_vulcanologo_stanca.webp", "boss_guardiano_faro_normale.webp", "boss_guardiano_faro_stanca.webp", "boss_granchio_normale.webp", "boss_granchio_stanca.webp", "boss_serpente_mare_normale.webp", "boss_serpente_mare_stanca.webp", "boss_gelo_normale.webp", "boss_gelo_stanca.webp", "boss_tuoni_normale.webp", "boss_tuoni_stanca.webp", "boss_maree_normale.webp", "boss_maree_stanca.webp", "boss_titano_normale.webp", "boss_titano_stanca.webp", "boss_bora_normale.webp", "boss_bora_stanca.webp", "boss_venti_normale.webp", "boss_venti_stanca.webp"]

var W := 7
var H := 9
var tex := {}
var font: FontFile
var world: Node3D
var cam: Camera3D
var units: Array = []
var stations: Array = []
var round_n := 1
var hold_p := 0
var hold_e := 0
var lost := 0
var selected = null
var reach := {}
var reach_prev := {}
var busy := false
var over := false
var started := false
var weather := "sereno"
var wdir_name := "E"
var history: Array = []
var muted := false
var t_all := 0.0

# camera
const PITCH := 58.0
var cam_target := Vector3(0, 0, 0.6)
var cam_home_z := 0.6
var cam_goal := Vector3(0, 0, 0.6)
var cam_dist := 15.5
var cam_dist_goal := 12.0
var shake := 0.0

# input
var pointers := {}
var press_pos := {}
var drag_moved := false
var pinch_prev := 0.0
var tap_ok := false
var active_until := 0.0

# nodi
var board: Node3D
var hl_layer: Node3D
var fx_layer: Node3D
var ui: CanvasLayer
var lbl_round: Label
var lbl_goal: Label
var lbl_info: Label
var lbl_weather: Label
var lbl_wsub: Label
var ico_weather: TextureRect
var btn_end: Control
var btn_undo: Control
var btn_rec: Control
var lbl_coins: Label
var overlay: Control
var banner: Label
var rects := {}
var sfx := {}
var music: AudioStreamPlayer
var sprite_dot: Texture2D
var bar_tex_cache := {}


func apply_diff(o: Dictionary, d: int) -> Dictionary:
	var ord := ["facile", "normale", "difficile"]
	var base: int = max(0, ord.find(str(o.get("lvl", "normale"))))
	var rules: Dictionary = o.rules
	var gt: String = o.goal.t
	var skip := 0.35
	var rec := 0.5
	if d == 0:
		o["lvl"] = "facile"
		skip = 0.45
	elif d == 1:
		if base == 0:
			o["lvl"] = "facile"
			skip = 0.45
		else:
			o["lvl"] = "normale"
			skip = 0.1 if gt == "survive" else 0.4
			rec = 0.6 if gt == "survive" else 0.5
	else:
		o["lvl"] = "normale"
		skip = 0.05
		rec = 1.0
		var sc: bool = gt == "stations" or gt == "elim"
		var wi: int = clampi(int(o.world) - 1, 0, 9)
		var ab: int = int(o.get("aBoost", 0))
		var abh: int = ([1, 1, 2, 2, 2, 3, 3, 3, 4, 4][wi] + ab) if sc else 1
		var aba: int = ([0, 0, 0, 1, 1, 1, 1, 2, 2, 2][wi] + int(ceil(ab / 2.0))) if sc else 0
		for u in o.e:
			if u.size() < 4:
				u.append({})
			if not u[3].has("boss"):
				u[3]["bh"] = int(u[3].get("bh", 0)) + abh
				if aba != 0:
					u[3]["ba"] = int(u[3].get("ba", 0)) + aba
		for w in o.get("waves", []):
			for u in w.u:
				if u.size() < 2:
					u.append({})
				u[1]["bh"] = int(u[1].get("bh", 0)) + abh
				if aba != 0:
					u[1]["ba"] = int(u[1].get("ba", 0)) + aba
	if d == 2:
		for u in o.e:
			if u[3].has("boss"):
				u[3]["bh"] = roundi(float(u[3].get("bh", 0)) * 1.25) + 2
	if d == 1:
		o.coins[0] = int(o.coins[0]) + 2
	if d == 0:
		o.coins[0] = int(o.coins[0]) + 3
		if gt != "survive":
			o["rounds"] = int(o.rounds) + 2
		for u in o.e:
			if u.size() < 4:
				u.append({})
			if u[3].has("boss"):
				u[3]["bh"] = roundi(float(u[3].get("bh", 0)) * 0.75)
			else:
				u[3]["bh"] = int(u[3].get("bh", 0)) - 1
		for w in o.get("waves", []):
			for u in w.u:
				if u.size() < 2:
					u.append({})
				u[1]["bh"] = int(u[1].get("bh", 0)) - 1
	ai_skip = skip
	ai_rec = rec
	if o.lvl == "facile":
		o.rules["eNoRec"] = true
	return o


func load_level() -> void:
	level_id = str(Engine.get_meta("level", "1-1"))
	var f := FileAccess.open("res://data/levels.json", FileAccess.READ)
	var all: Dictionary = JSON.parse_string(f.get_as_text())
	if level_id in ["daily", "week", "tower", "inf", "sec", "lab", "cap"] and Engine.has_meta("level_def"):
		all = {level_id: Engine.get_meta("level_def")}
	if not all.has(level_id):
		level_id = "1-1"
	var sv := ConfigFile.new()
	sv.load("user://settings.cfg")
	diff = int(sv.get_value("game", "diff", 1))
	big_ui = bool(sv.get_value("ui", "big", false))
	var xs := Shared.load_save()
	xp_d = {}
	if xs.has_section("xp"):
		for k in xs.get_section_keys("xp"):
			xp_d[k] = int(xs.get_value("xp", k, 0))
	var cf := FileAccess.open("res://data/campagna.json", FileAccess.READ)
	LEVEL_ORDER = (JSON.parse_string(cf.get_as_text()).levels as Array).map(func(l): return str(l.id))
	LV = apply_diff((all[level_id] as Dictionary).duplicate(true), diff)
	LEVEL_NAME = LV.name
	LEVEL_DESC = LV.desc
	LEVEL_TIP = LV.tip
	if bool(LV.rules.get("noUndo", false)):
		LEVEL_TIP = "%s %s\n%s" % [LV.rules.noUndoTitle, LV.rules.noUndoShort, LV.tip]
	MAP = conv_map(LV.map)
	ROUNDS = int(LV.rounds)
	goal_t = LV.goal.t
	HOLD_NEEDED = int(LV.goal.get("hold", 2))
	allow = LV.allow
	maxu = int(LV.maxu)
	var rules: Dictionary = LV.rules
	can_rec = not bool(rules.get("norec", false))
	e_rec = not bool(rules.get("eNoRec", false)) and can_rec
	base_fall = bool(rules.get("baseFall", false))
	wild = bool(rules.get("wild", false))
	sea = bool(rules.get("sea", false))
	no_undo = bool(rules.get("noUndo", false))
	stealth_n = int(rules.get("stealth", 0))
	erupt_every = int(LV.get("erupt", 0))
	fog_r = int(rules.get("fog", 0))
	carry_n = int(LV.goal.get("n", 1))
	for d in LV.p:
		if d.size() > 3 and d[3].has("vip"):
			vip_name = str(d[3].get("name", "Il protetto"))
	W = MAP[0].length()
	H = MAP.size()
	VMAP = []
	for y in H:
		var row := ""
		for x in W:
			var ch: String = MAP[y][x]
			if ebb.has(Vector2i(x, y)):
				row += "."
				continue
			if raft_start(x, y):
				row += "L"
				continue
			row += "L" if (ch == "q" or ch == "=") else ("." if (ch == "R" or ch == "T" or ch == "V" or ch == "B" or ch == "a" or ch == "b" or ch == "c") else ("L" if (ch == "d" or ch == "e") else ch))
		VMAP.append(row)


func _ready() -> void:
	TrEN.apply()
	load_level()
	font = load("res://font/fredoka.ttf")
	font.fallbacks = [load("res://font/simboli.ttf")]
	for f in ART:
		tex[f.get_basename()] = load("res://art/" + f)
	Sty.init_from_cfg()
	var cf := ConfigFile.new()
	cf.load("user://settings.cfg")
	muted = cf.get_value("audio", "muted", false)
	get_viewport().scaling_3d_scale = clampf(float(cf.get_value("gfx", "scale", 1.0)), 0.6, 1.0)
	world = WorldScript.new()
	world.skin = Shared.skin_cur(Shared.load_save())
	add_child(world)
	world.biome = int(LV.get("world", 1))
	world.setup(VMAP, tex)
	var bc := []
	var pc := []
	var rc := []
	for y in H:
		for x in W:
			var ch: String = MAP[y][x]
			if ch == "S":
				stations.append(Vector2i(x, y))
			elif ch == "q":
				bc.append(Vector2i(x, y))
			elif ch == "=":
				bc.append(Vector2i(x, y))
				fixed_br.append(Vector2i(x, y))
			elif ch == "V":
				vol = Vector2i(x, y)
			elif ch == "R":
				rc.append(Vector2i(x, y))
			elif ch == "d" or ch == "e":
				draws[Vector2i(x, y)] = 0 if ch == "d" else 1
				bc.append(Vector2i(x, y))
			elif ch == "B":
				mud_c.append(Vector2i(x, y))
			elif ch == "a" or ch == "b" or ch == "c":
				tide[Vector2i(x, y)] = ch.unicode_at(0) - 96
			elif ch == "T" and goal_t != "carry":
				world.add_goal(Vector2i(x, y), "forziere" if bool(LV.goal.get("all", false)) else "faro")
			elif ch == "1":
				bases[0] = Vector2i(x, y)
			elif ch == "2":
				bases[1] = Vector2i(x, y)
	for p in LV.get("pads", []):
		pc.append(Vector2i(p.at[0], p.at[1]))
	for p in LV.get("pads", []):
		world.pad_kind[Vector2i(p.at[0], p.at[1])] = str(p.get("fx", "bridge"))
		if str(p.get("fx", "bridge")) == "fire":
			for c in p.cells:
				world.add_fire(Vector2i(int(c[0]), int(c[1])))
	if tide.size() > 0:
		var tr: Dictionary = LV.rules.get("tide", {})
		var tf: int = int(tr.get("from", 4))
		var te: int = int(tr.get("every", 3))
		for k in tide.keys():
			tide[k] = tf + (int(tide[k]) - 1) * te
		world.add_tide(tide.keys())
	draw_every = maxi(1, int(LV.rules.get("draw", {}).get("every", 1)))
	for sp in LV.get("sp", []):
		var sk := Vector2i(int(sp[0]), int(sp[1]))
		if str(sp[2]) == "cur":
			curs[sk] = str(sp[3])
			world.add_current(sk, str(sp[3]))
		else:
			spk[sk] = {"k": str(sp[2]), "id": int(sp[3]) if sp.size() > 3 else 0}
			world.add_special(sk, str(sp[2]), int(sp[3]) if sp.size() > 3 else 0)
	if LV.has("flood"):
		var fc := []
		for y in range(int(LV.flood.get("stop", 2)) + 1, H):
			for x in W:
				if VMAP[y][x] != "L":
					fc.append(Vector2i(x, y))
		world.add_tide(fc)
	world.add_mud(mud_c)
	world.add_tide(crumb.keys())
	world.add_tide(ebb.keys())
	for cc in crumb.keys():
		world.add_crumb(cc)
	for ec in ebb.keys():
		world.add_ebb_deco(ec)
	world.add_extras(bc, pc, rc)
	for c in LV.get("towers", []):
		towers[Vector2i(int(c[0]), int(c[1]))] = true
		world.put("torre", cp(int(c[0]), int(c[1])))
	for c in LV.get("baliste", []):
		bal[Vector2i(int(c[0]), int(c[1]))] = 0
		world.add_balista(Vector2i(int(c[0]), int(c[1])))
	world.add_ambience(bases[0], bases[1])
	world.add_decor(decor_skip())
	world.add_cliffs()
	if vol != null:
		world.add_volcano(vol)
	board = Node3D.new()
	add_child(board)
	hl_layer = Node3D.new()
	add_child(hl_layer)
	fx_layer = Node3D.new()
	add_child(fx_layer)
	_make_dot()
	_make_camera()
	_make_audio()
	build_ui()
	new_game()
	show_intro()


# caselle con qualcosa di importante: niente fiori o sassi sopra
func decor_skip() -> Dictionary:
	var r := {}
	for d in [draws, tide, crumb, ebb, spk, curs]:
		for k in d.keys():
			r[k] = true
	for p in LV.get("pads", []):
		r[Vector2i(int(p.at[0]), int(p.at[1]))] = true
		for c in p.cells:
			r[Vector2i(int(c[0]), int(c[1]))] = true
	for rd in LV.get("rafts", []):
		for i in int(rd.len) + 1:
			r[Vector2i(int(rd.x) + int(rd.dx) * i, int(rd.y) + int(rd.dy) * i)] = true
	for l in [LV.goal.get("cells", []), LV.get("towers", []), LV.get("baliste", []), LV.get("barili", [])]:
		for c in l:
			r[Vector2i(int(c[0]), int(c[1]))] = true
	for y in H:
		for x in W:
			if MAP[y][x] != "." and MAP[y][x] != "L":
				r[Vector2i(x, y)] = true
	return r


func tx(n: String) -> Texture2D:
	return tex[n]


func cp(x: float, y: float) -> Vector3:
	return world.cp(x, y)


func _make_dot() -> void:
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
	sprite_dot = gt


# ---------------------------------------------------------------- camera
func _make_camera() -> void:
	cam = Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.fov = 35.0
	cam.near = 0.5
	cam.far = 80.0
	cam.v_offset = -1.35
	add_child(cam)
	_place_camera()


func _place_camera() -> void:
	var pitch := deg_to_rad(PITCH)
	var off := Vector3(0, sin(pitch), cos(pitch)) * cam_dist
	var sh := Vector3(randf() - 0.5, randf() - 0.5, 0.0) * shake
	cam.position = cam_target + off + sh
	cam.look_at(cam_target + sh, Vector3.UP)


func clamp_cam() -> void:
	cam_dist_goal = clampf(cam_dist_goal, 6.5, maxf(14.0, cam_fit()))
	var vis_x: float = cam_dist_goal * 0.315
	var vis_z: float = cam_dist_goal * 0.75
	var rx: float = maxf(0.0, W / 2.0 - vis_x + 1.0)
	var rz: float = maxf(0.0, H / 2.0 - vis_z + 2.0)
	cam_goal.x = clampf(cam_goal.x, -rx, rx)
	cam_goal.z = clampf(cam_goal.z, minf(0.6 - rz, cam_home_z), maxf(0.6 + rz, cam_home_z))


func vis_rows() -> Vector2i:
	if vm.is_empty():
		return Vector2i(0, H - 1)
	var ya := H
	var yb := -1
	for y in H:
		for x in W:
			if not vm.has(y * 100 + x):
				ya = mini(ya, y)
				yb = y
				break
	return Vector2i(0, H - 1) if yb < 0 else Vector2i(ya, yb)


func view_rows_n() -> int:
	if sectors.is_empty():
		return H
	var v := vis_rows()
	return mini(int(LV.get("viewRows", 15)), v.y - v.x + 1)


func cam_fit() -> float:
	var d: float = maxf(12.0, (W + 0.8) / 0.63)
	var hh := view_rows_n()
	if hh > 16:
		d = maxf(d, hh * 1.25 + 0.5)
	return d


func reset_camera() -> void:
	var cz := 0.0
	if not sectors.is_empty():
		var v := vis_rows()
		var n := view_rows_n()
		var ctr: float = v.y - (n - 1) / 2.0
		cz = ctr - (H / 2.0 - 0.5)
	cam_goal = Vector3(0, 0, 0.6 + cz)
	cam_dist_goal = cam_fit()
	active_until = t_all + 2.0
	# centra il campo nello spazio libero tra obiettivo e riquadro in basso
	if cam.is_inside_tree() and view_rows_n() <= 16:
		var t0 := cam_target
		var d0 := cam_dist
		cam_target = cam_goal
		cam_dist = cam_dist_goal
		_place_camera()
		var z1 := cz - view_rows_n() / 2.0
		var y1 := cam.unproject_position(Vector3(0, 0.6, z1)).y
		var y2 := cam.unproject_position(Vector3(0, 0, -z1 + cz * 2.0)).y
		var ppu := cam.unproject_position(Vector3(0, 0, cam_goal.z + 0.5)).y - cam.unproject_position(Vector3(0, 0, cam_goal.z - 0.5)).y
		if ppu > 1.0:
			cam_goal.z += clampf(((y1 + y2) / 2.0 - 396.0) / ppu, -3.0, 3.0)
		cam_target = t0
		cam_dist = d0
		_place_camera()
	cam_home_z = cam_goal.z


func ground_at(pos: Vector2) -> Vector3:
	var o := cam.project_ray_origin(pos)
	var dr := cam.project_ray_normal(pos)
	if absf(dr.y) < 0.0001:
		return Vector3(cam_target.x, 0, cam_target.z)
	var t := -o.y / dr.y
	return o + dr * t


func settle_cam() -> void:
	cam_target = cam_goal
	cam_dist = cam_dist_goal
	_place_camera()
	active_until = t_all + 1.5


func drag_cam(pos: Vector2, rel: Vector2) -> void:
	var a := ground_at(pos - rel)
	var b := ground_at(pos)
	cam_goal.x += a.x - b.x
	cam_goal.z += a.z - b.z
	clamp_cam()
	settle_cam()


func pinch_cam(prev_mid: Vector2, mid: Vector2, f: float) -> void:
	var anchor := ground_at(prev_mid)
	cam_dist_goal = cam_dist_goal * clampf(f, 0.85, 1.18)
	clamp_cam()
	cam_dist = cam_dist_goal
	cam_target = cam_goal
	_place_camera()
	var b := ground_at(mid)
	cam_goal.x += anchor.x - b.x
	cam_goal.z += anchor.z - b.z
	clamp_cam()
	settle_cam()


func zoom_by(f: float, at := Vector2(-1, -1)) -> void:
	if at.x < 0:
		at = Vector2(205, 420)
	pinch_cam(at, at, f)


func _process(delta: float) -> void:
	t_all += delta
	if tut_on:
		tut_poll(delta)
	hud_tick()
	perf_tick(delta)
	news_t += delta
	if news_t > 12.0:
		news_t = 0.0
		news_check()
	cam_target = cam_target.lerp(cam_goal, clampf(delta * 8.0, 0.0, 1.0))
	cam_dist = lerpf(cam_dist, cam_dist_goal, clampf(delta * 5.0, 0.0, 1.0))
	shake = maxf(0.0, shake - delta * 0.9)
	_place_camera()
	# animazioni di riposo: le pedine «respirano»
	var i := 0
	for u in units:
		var n: Node3D = u.node
		var s: Sprite3D = n.get_node_or_null("spr")
		if s != null and not u.get("anim", false):
			var b := 1.0 + sin(t_all * 2.3 + i * 1.7) * 0.014
			s.scale = Vector3(1.0 + (1.0 - b) * 0.5, b, 1.0)
		i += 1
	# per non scaldare il telefono: 30 fps a riposo, 60 quando serve
	var hot: bool = busy or t_all < active_until or world.weather == "pioggia" or world.weather == "vento"
	Engine.max_fps = 60 if hot else 30


# ---------------------------------------------------------------- audio
func _make_audio() -> void:
	for n in SFX:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://audio/%s.mp3" % n)
		p.volume_db = -4.0
		add_child(p)
		sfx[n] = p
	for n in ["tame", "free", "open", "rank", "alarm", "boom", "bal", "moneta", "cura", "ponte", "forz_apri"]:
		var p2 := AudioStreamPlayer.new()
		p2.stream = load("res://audio/%s.wav" % n)
		p2.volume_db = -5.0
		add_child(p2)
		sfx[n] = p2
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


func start_music() -> void:
	if not muted and not music.playing:
		music.play()


# ---------------------------------------------------------------- interfaccia
func panel(parent: Node, n: String, r: Rect2, _margin: int) -> Control:
	var big: bool = n == "ui_pannello_info" and r.size.y > 150.0
	var p := Sty.panel(parent, r, Sty.ST.blue, Sty.ST.gold, 24 if big else int(minf(r.size.y * 0.32, 18.0)), 4 if big else 3)
	Sty.gloss(p, r.size, 20 if big else int(minf(r.size.y * 0.26, 14.0)), 0.10)
	return p


func label(parent: Node, txt: String, r: Rect2, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.text = txt
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", int(round(size * (1.12 if big_ui else 1.0))))
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(r.size.x, 0)
	parent.add_child(l)
	l.position = r.position
	l.size = r.size
	return l


func button(parent: Node, name_: String, txt: String, r: Rect2, size: int, _margin := 36, icon := "") -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = r.position
	c.size = r.size
	c.pivot_offset = r.size / 2.0
	parent.add_child(c)
	var b: Control
	if Sty.classic() and r.size.y >= 40.0 and r.size.x / r.size.y > 2.4:
		var t := TextureRect.new()
		t.texture = load("res://art/m_menu_bottone_oro_normale.webp")
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_SCALE
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.size = r.size
		c.add_child(t)
		b = t
	else:
		b = Sty.panel(c, Rect2(Vector2.ZERO, r.size), Sty.ST.goldf, Color(0.72, 0.45, 0.1), int(minf(r.size.y * 0.3, 16.0)), 3)
		Sty.gloss(b, r.size, int(minf(r.size.y * 0.24, 12.0)), 0.38)
	b.name = "bg"
	var ix := 0.0
	if icon != "":
		var iz := minf(r.size.y * 0.62, 40.0)
		var only := txt == ""
		ix = 0.0 if only else iz + 4.0
		icon_at(c, "res://art/hud/%s.png" % icon, Rect2((r.size.x - iz) / 2.0 if only else 10.0, (r.size.y - iz) / 2.0 - 1.0, iz, iz)).name = "ico"
	var l := label(c, txt, Rect2(ix, -1, r.size.x - ix, r.size.y), size, Color(0.2, 0.12, 0.02) if Sty.classic() else Sty.ST.seltxt)
	l.name = "txt"
	rects[name_] = r
	return c


# pulsante blu con sola icona (barra in alto)
func icon_button(parent: Node, name_: String, icon: String, r: Rect2) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = r.position
	c.size = r.size
	c.pivot_offset = r.size / 2.0
	parent.add_child(c)
	var b := Sty.panel(c, Rect2(Vector2.ZERO, r.size), Sty.ST.toff, Sty.ST.gold, 14, 3)
	Sty.gloss(b, r.size, 11, 0.16)
	b.name = "bg"
	var iz := minf(r.size.x, r.size.y) * 0.66
	icon_at(c, "res://art/hud/%s.png" % icon, Rect2((r.size - Vector2(iz, iz)) / 2.0, Vector2(iz, iz))).name = "ico"
	rects[name_] = r
	return c


var ico_cache := {}


func icon_at(parent: Node, path: String, r: Rect2, col := Color(1, 1, 1)) -> TextureRect:
	if not ico_cache.has(path):
		ico_cache[path] = load(path)
	var t := TextureRect.new()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture = ico_cache[path]
	t.modulate = col
	parent.add_child(t)
	t.position = r.position
	t.size = r.size
	return t


func outline(l: Label, w := 5, col := Color(0.03, 0.12, 0.24, 0.9)) -> Label:
	l.add_theme_color_override("font_outline_color", col)
	l.add_theme_constant_override("outline_size", w)
	return l


func dim_bg(parent: Node, a := 0.6) -> void:
	var dim := ColorRect.new()
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0, 0.05, 0.1, a)
	dim.position = Vector2(-20, -20)
	dim.size = Vector2(451, 931)
	parent.add_child(dim)


func build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var white := Color(1, 1, 1)
	var soft := Color(0.85, 0.95, 1)
	# --- barra in alto: meteo (con quello del prossimo round), round, aiuti, pausa
	panel(ui, "ui_pannello_meteo", Rect2(8, 10, 146, 52), 40)
	rects["meteo"] = Rect2(8, 10, 146, 52)
	ico_weather = icon_at(ui, "res://art/icona_meteo_sereno.webp", Rect2(14, 17, 38, 38))
	lbl_weather = outline(label(ui, "Sereno", Rect2(54, 13, 98, 26), 17, white, HORIZONTAL_ALIGNMENT_LEFT))
	lbl_wsub = label(ui, "Tocca!" if level_id == "1-1" else "poi", Rect2(55, 36, 60, 20), 12, soft, HORIZONTAL_ALIGNMENT_LEFT)
	ico_next = icon_at(ui, "res://art/icona_meteo_sereno.webp", Rect2(84, 36, 21, 21))
	ico_next.visible = level_id != "1-1"
	panel(ui, "ui_pannello_meteo", Rect2(160, 10, 119, 52), 40)
	lbl_round = outline(label(ui, "Round 1", Rect2(162, 13, 115, 28), 18, white))
	var rb0 := ColorRect.new()
	rb0.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rb0.color = Color(0.03, 0.14, 0.28, 0.85)
	rb0.position = Vector2(174, 44)
	rb0.size = Vector2(91, 7)
	ui.add_child(rb0)
	bar_round = ColorRect.new()
	bar_round.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_round.color = Color(1, 0.82, 0.3)
	bar_round.position = rb0.position
	bar_round.size = Vector2(0, 7)
	ui.add_child(bar_round)
	var ba_ := icon_button(ui, "aiuti", "aiuti", Rect2(285, 10, 56, 52))
	ba_.visible = level_id != "1-1"
	icon_button(ui, "menu", "pausa", Rect2(347, 10, 56, 52))
	# --- obiettivo
	panel(ui, "ui_hud_obiettivo", Rect2(8, 68, 395, 42), 36)
	icon_at(ui, "res://art/hud/ob_%s.png" % (goal_t if goal_t in ["stations", "elim", "survive", "boss", "reach", "carry"] else "elim"), Rect2(16, 73, 32, 32))
	label(ui, goal_text(), Rect2(54, 69, 262, 38), 15 if goal_text().length() < 36 else 12, white, HORIZONTAL_ALIGNMENT_LEFT)
	Sty.panel(ui, Rect2(322, 74, 74, 30), Color(0.04, 0.17, 0.33, 0.9), Color(1, 1, 1, 0.16), 12, 1)
	lbl_goal = label(ui, "0/2", Rect2(322, 74, 74, 30), 19, Color(1, 0.9, 0.5))
	lbl_goal.pivot_offset = Vector2(37, 15)
	icon_button(ui, "centra", "centra", Rect2(359, 116, 44, 40)).modulate.a = 0.85
	rects["suono"] = Rect2(-500, -500, 1, 1)
	# --- riquadro informazioni / scheda della pedina scelta
	panel(ui, "ui_pannello_info", Rect2(8, 716, 395, 90), 40)
	rects["info"] = Rect2(8, 716, 395, 90)
	card = Control.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.visible = false
	ui.add_child(card)
	lbl_info = label(ui, HELP, Rect2(24, 722, 363, 78), 15, white)
	# --- azioni
	btn_undo = icon_button(ui, "annulla", "annulla", Rect2(8, 814, 70, 66))
	(btn_undo.get_node("ico") as Control).position.y -= 7
	outline(label(btn_undo, "Annulla", Rect2(0, 43, 70, 18), 12, white), 4)
	btn_undo.visible = not no_undo
	var ex := 84.0 if btn_undo.visible else 8.0
	if can_rec:
		btn_rec = icon_button(ui, "recluta", "recluta", Rect2(ex, 814, 112, 66))
		(btn_rec.get_node("ico") as Control).position = Vector2(8, 2)
		icon_at(btn_rec, "res://art/icona_moneta.webp", Rect2(54, 13, 24, 24))
		outline(label(btn_rec, "Recluta", Rect2(0, 43, 112, 18), 12, white), 4)
		lbl_coins = outline(label(btn_rec, "0", Rect2(76, 9, 34, 32), 21, Color(1, 0.92, 0.55)))
		ex += 118.0
	btn_end = button(ui, "fine", "Fine turno", Rect2(ex, 814, 403 - ex, 66), 25)

	btn_abil = button(ui, "abil", "Abilità", Rect2(243, 668, 160, 42), 16, 18, "abil")
	btn_abil.visible = false
	btn_tame = button(ui, "doma", "Doma · %d" % TAME_COST, Rect2(76, 668, 160, 42), 16, 18)
	btn_tame.visible = false
	banner = label(ui, "", Rect2(0, 330, 411, 80), 40, Color(1, 0.95, 0.7))
	banner.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0, 0.9))
	banner.add_theme_constant_override("outline_size", 12)
	banner.modulate.a = 0.0

	overlay = Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.visible = false
	ui.add_child(overlay)


var card: Control = null
var card_txt := ""
var ico_next: TextureRect = null
var bar_round: ColorRect = null


# scheda con ritratto, vita e statistiche; sparisce da sola quando il riquadro cambia testo
func show_card(u: Dictionary, hint: String) -> void:
	if not is_instance_valid(u.node):
		return
	for c in card.get_children():
		c.queue_free()
	card.visible = true
	card_txt = hint
	var foe: bool = u.o == 1
	Sty.panel(card, Rect2(16, 723, 74, 76), Color(0.45, 0.16, 0.18, 0.95) if foe else Color(0.05, 0.2, 0.38, 0.95), Color(1, 0.6, 0.5, 0.8) if foe else Sty.ST.gold, 14, 2)
	var spr: Sprite3D = u.node.get_node("spr")
	var pt := TextureRect.new()
	pt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pt.texture = spr.texture
	card.add_child(pt)
	pt.position = Vector2(19, 725)
	pt.size = Vector2(68, 72)
	outline(label(card, uname(u), Rect2(98, 719, 168, 26), 18 if uname(u).length() < 16 else 14, Color(1, 0.72, 0.62) if foe else Color(1, 0.9, 0.5), HORIZONTAL_ALIGNMENT_LEFT))
	# barra della vita
	var mx: int = maxi(1, mhp(u))
	Sty.panel(card, Rect2(272, 725, 122, 17), Color(0.03, 0.12, 0.22, 0.95), Color(0, 0, 0, 0), 8, 0)
	var k: float = clampf(float(u.hp) / mx, 0.0, 1.0)
	if k > 0.0:
		Sty.panel(card, Rect2(274, 727, maxf(10.0, 118.0 * k), 13), Color(0.3, 0.8, 0.36) if k > 0.5 else (Color(0.95, 0.75, 0.2) if k > 0.25 else Color(0.92, 0.3, 0.25)), Color(0, 0, 0, 0), 6, 0)
	outline(label(card, "%d/%d" % [u.hp, mx], Rect2(272, 723, 122, 20), 13, Color(1, 1, 1)), 4)
	var rg := int(UT[u.t].rg)
	if rg > 1 and towers.has(Vector2i(u.x, u.y)):
		rg += 1
	var vals := [["attacco", atk_of(u)], ["passi", mv_eff(u)], ["gittata", rg]]
	for i in 3:
		icon_at(card, "res://art/%s.webp" % vals[i][0], Rect2(98 + i * 66, 746, 25, 25))
		outline(label(card, str(vals[i][1]), Rect2(126 + i * 66, 745, 34, 26), 18, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT))
	if towers.has(Vector2i(u.x, u.y)):
		label(card, "In torre", Rect2(300, 746, 94, 24), 13, Color(0.75, 1, 0.7))
	elif tile(u.x, u.y) == "F":
		label(card, "Al riparo", Rect2(300, 746, 94, 24), 13, Color(0.75, 1, 0.7))
	lbl_info.text = hint
	place_info(Rect2(98, 772, 296, 32), 13 if hint.length() < 48 else 11, HORIZONTAL_ALIGNMENT_LEFT)


func place_info(q: Rect2, fs: int, al: int) -> void:
	lbl_info.add_theme_font_size_override("font_size", int(round(fs * (1.12 if big_ui else 1.0))))
	lbl_info.horizontal_alignment = al
	lbl_info.custom_minimum_size = Vector2(q.size.x, 0)
	lbl_info.position = q.position
	lbl_info.size = q.size


func hide_card() -> void:
	card.visible = false
	card_txt = ""
	place_info(Rect2(24, 722, 363, 78), 15, HORIZONTAL_ALIGNMENT_CENTER)


# controlli leggeri dell'interfaccia: scheda da chiudere, «Fine turno» che pulsa quando non resta niente da fare
func hud_tick() -> void:
	if card_txt != "" and lbl_info.text != card_txt:
		hide_card()
	hud_f += 1
	if hud_f % 15 != 0:
		return
	var idle: bool = started and not over and not busy and units.any(func(u): return u.o == 0) and not units.any(func(u): return u.o == 0 and not u.done and not u.has("capt") and not u.has("follow"))
	if idle and end_tw == null:
		end_tw = btn_end.create_tween().set_loops()
		end_tw.tween_property(btn_end, "scale", Vector2(1.045, 1.07), 0.42).set_trans(Tween.TRANS_SINE)
		end_tw.tween_property(btn_end, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_SINE)
	elif not idle and end_tw != null:
		end_tw.kill()
		end_tw = null
		btn_end.scale = Vector2.ONE


var hud_f := 0
var end_tw: Tween = null


func show_banner(txt: String) -> void:
	banner.text = txt
	banner.modulate.a = 0.0
	banner.scale = Vector2(0.85, 0.85)
	banner.pivot_offset = banner.size / 2.0
	var tw := banner.create_tween()
	tw.set_parallel(true)
	tw.tween_property(banner, "modulate:a", 1.0, 0.18)
	tw.tween_property(banner, "scale", Vector2(1, 1), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(0.7)
	tw.chain().tween_property(banner, "modulate:a", 0.0, 0.35)


func set_btn(c: Control, on: bool) -> void:
	c.modulate = Color(1, 1, 1) if on else Color(0.62, 0.68, 0.76, 0.9)


func star_poly(center: Vector2, r: float, on: bool) -> Polygon2D:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + i * PI / 5.0
		var rr := r if i % 2 == 0 else r * 0.45
		pts.append(center + Vector2(cos(a), sin(a)) * rr)
	var p := Polygon2D.new()
	p.polygon = pts
	p.color = Color(1.0, 0.82, 0.2) if on else Color(0.25, 0.3, 0.35)
	return p


func goal_text() -> String:
	match goal_t:
		"survive":
			return "Resisti fino alla fine del round %d e non farti prendere la base" % ROUNDS
		"elim":
			return "Sconfiggi tutti i nemici"
		"reach":
			if bool(LV.goal.get("all", false)):
				return "Trova i forzieri nascosti (%d)" % LV.goal.cells.size()
			if not bool(LV.goal.get("vip", false)):
				return "Raggiungi il faro"
			if str(LV.get("mk", "")) == "ostaggio":
				return "Libera il prigioniero e portalo alla casella dorata"
			var vnm := vip_name if vip_name != "" else str(LV.p[0][3].get("name", "il protetto")) if LV.p.size() > 0 and LV.p[0].size() > 3 else vip_name
			return "Porta %s al faro" % ("il " + vnm.substr(3) if vnm.begins_with("Il ") else vnm)
		"boss":
			return "Sconfiggi il boss"
		"carry":
			return ("Porta alla tua base le casse (%d)" if str(LV.get("mk", "")) == "contrabbando" else "Porta alla tua base i cristalli (%d)") % carry_n
	return "Una pedina su ogni stazione per %d round" % HOLD_NEEDED


func show_intro() -> void:
	started = false
	rects.erase("pkgo")
	for c in overlay.get_children():
		c.queue_free()
	overlay.visible = true
	dim_bg(overlay)
	var free := is_free_mode()
	var top := 120.0 if not free else 190.0
	var hh := 610.0 if not free else 430.0
	panel(overlay, "ui_pannello_info", Rect2(18, top, 375, hh), 40)
	label(overlay, ("Mondo %d · Livello %d" % [int(LV.world), int(LV.n)]) if not free else ("Prima partita" if bool(LV.get("tut", false)) else str(SFN.get(level_id, "Partita libera"))), Rect2(30, top + 10, 351, 26), 16, Color(0.85, 0.95, 1))
	outline(label(overlay, LEVEL_NAME, Rect2(28, top + 34, 355, 48), 33 if LEVEL_NAME.length() < 17 else (27 if LEVEL_NAME.length() < 22 else 22), Color(1, 0.9, 0.5)), 6)
	label(overlay, LEVEL_DESC, Rect2(38, top + 86, 335, 104), 16, Color(1, 1, 1))
	# obiettivo
	var y := top + 198.0
	Sty.panel(overlay, Rect2(34, y, 343, 52), Color(0.04, 0.17, 0.33, 0.85), Color(1, 0.85, 0.4, 0.5), 14, 2)
	icon_at(overlay, "res://art/hud/ob_%s.png" % (goal_t if goal_t in ["stations", "elim", "survive", "boss", "reach", "carry"] else "elim"), Rect2(44, y + 7, 38, 38))
	label(overlay, goal_text(), Rect2(92, y + 2, 276, 48), 16 if goal_text().length() < 32 else 14, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT)
	y += 66.0
	if not free:
		var sv := Shared.load_save()
		for i in 3:
			overlay.add_child(star_poly(Vector2(44, y + 13 + i * 28), 11, i < int(sv.get_value("stars", level_id, 0))))
		var tl := ["Vinci il livello"]
		for sd in LV.stars:
			tl.append(str(sd.txt))
		for i in mini(3, tl.size()):
			label(overlay, tl[i], Rect2(66, y + i * 28, 300, 26), 15, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT)
		if int(sv.get_value("stars", level_id, 0)) == 0:
			var pr: int = int(round((50 + int(LV.get("rb", 0))) * PMULT[diff]))
			icon_at(overlay, "res://art/premi/perla.webp", Rect2(300, y + 2, 28, 28))
			outline(label(overlay, "+%d" % pr, Rect2(328, y, 52, 32), 18, Color(1, 0.92, 0.55)))
			label(overlay, "prima vittoria", Rect2(290, y + 32, 90, 18), 11, Color(0.85, 0.95, 1))
		y += 94.0
	label(overlay, ("Consiglio: " + LEVEL_TIP) if LEVEL_TIP != "" else str(SFT.get(level_id, "")), Rect2(38, y, 335, 130 if not free else 80), 14 if LEVEL_TIP.length() < 170 else 13, Color(0.85, 0.95, 1))
	var br := Rect2(60, top + hh - 74, 291, 60)
	button(overlay, "inizia", "Inizia", br, 28)


# ---------------------------------------------------------------- partita
func clear_units() -> void:
	for u in units:
		u.node.queue_free()
	units.clear()


func new_game() -> void:
	clear_units()
	for c in fx_layer.get_children():
		c.queue_free()
	round_n = 1
	hold_p = 0
	hold_e = 0
	lost = 0
	kills = 0
	vip_hit = 0
	vip_id = 0
	uid_n = 1
	coins = int(LV.coins[0])
	ecoins = int(LV.coins[1])
	selected = null
	enemy_turn = false
	busy = false
	kills_sv = 0
	Shared.novita(Shared.load_save())       # quello che è già pronto non va annunciato
	boss_clear()
	over = false
	rec_open = false
	rf_mode = false
	rf = null
	history.clear()
	for n in sec_nodes:
		if is_instance_valid(n):
			n.queue_free()
	sec_nodes.clear()
	sectors = []
	vm = {}
	for q in LV.get("sectors", []):
		var cc: Array = q.cells
		var sd := {"c": cc, "pad": int(q.get("pad", -1)), "txt": str(q.get("txt", "")), "open": false}
		for yy in range(int(cc[1]), int(cc[3]) + 1):
			for xx in range(int(cc[0]), int(cc[2]) + 1):
				vm[yy * 100 + xx] = true
		sd["node"] = world.add_cover(int(cc[0]), int(cc[1]), int(cc[2]), int(cc[3]))
		sec_nodes.append(sd.node)
		sectors.append(sd)
	kt = {}
	aid_n = 0
	aid_video = false
	aid_used = {}
	wxpick_used = false
	explored.clear()
	rep_log.clear()
	rep_stop()
	clear_pickups()
	aid_mode = false
	relic_mode = false
	rel_hp = 0
	rel_atk = 0
	rel_mv = 0
	build_weather_seq()
	set_weather(wx[0].t, false)
	pick_on = LV.has("pick")
	pick_sel = {}
	if pick_on:
		for t in LV.pick.def:
			pick_sel[t] = int(pick_sel.get(t, 0)) + 1
	for d in ([] if pick_on else LV.p):
		var pex: Dictionary = d[3] if d.size() > 3 else {}
		spawn(d[0], 0, int(d[1]), int(d[2]), pex, true, int(pex.get("hp", -1)))
		if d.size() > 3 and d[3].has("vip"):
			vip_id = uid_n - 1
			vip_name = str(d[3].get("name", "Il protetto"))
	for d in LV.e:
		spawn(d[0], 1, int(d[1]), int(d[2]), d[3] if d.size() > 3 else {}, true)
	if level_id.contains("-"):
		for pt in Shared.load_save().get_value("pets", "list", []):
			var pc = free_near(bases[0])
			if pc != null and UT.has(str(pt)):
				spawn(str(pt), 0, pc.x, pc.y, {"pet": true}, true)
	if extra_unit:
		extra_unit = false
		var xc = free_near(bases[0])
		if xc != null:
			spawn("G", 0, xc.x, xc.y, {}, true)
	note_bestiary()
	if units.any(func(u): return u.has("capt")):
		tip_once("capt", "Ostaggio: avvicinati al prigioniero con una tua unità per liberarlo, poi portalo alla casella dorata.")
	elif not sectors.is_empty():
		tip_once("sect", "Le zone coperte si aprono premendo le pedane o avvicinandoti: i nemici dentro restano fermi.")
	elif stealth_n > 0:
		tip_once("stealth", "Missione silenziosa: '?' = guardia vicina, '!' = sei a un passo dall'allarme. Stai lontano.")
	elif units.any(func(u): return u.has("ch")):
		tip_once("ch", "Lupi e goblin hanno carattere: quelli azzurrini sono prudenti, quelli rossicci audaci.")
	elif LV.has("rafts"):
		tip_once("raft", "Le zattere scorrono di una casella a ogni round: il riquadro dorato mostra dove andranno. Chi ci sta sopra viaggia con loro.")
	elif not ebb.is_empty():
		tip_once("ebb", "La marea sale e scende: le caselle azzurre lampeggianti si allagano al round dopo. Chi resta sopra finisce in mare.")
	elif not bal.is_empty():
		tip_once("bal", "Balista: porta una pedina sul basamento e tocca un nemico tra 2 e 5 caselle. Fa 5 danni, poi si ricarica per un round.")
	elif not barrels.is_empty():
		tip_once("barrel", "Barili di polvere: seleziona chi ha il barile a tiro e toccalo. Scoppia su tutte le caselle intorno: 4 danni, anche ai tuoi.")
	elif not towers.is_empty():
		tip_once("tower", "Torre di guardia: chi ci sale tira 1 casella più lontano e subisce 1 danno in meno. Salire costa 2 passi.")
	elif not crumb.is_empty():
		tip_once("crumb", "Il terreno crepato cede dopo il tuo passaggio: appena una pedina lo lascia, a fine round diventa acqua.")
	for fu in units:
		if fu.has("follow") or fu.has("capt"):
			fu.done = true
			fu.moved = true
			update_unit_visual(fu)
	waves = []
	for w in LV.get("waves", []):
		var c: Dictionary = w.duplicate(true)
		c["done"] = false
		waves.append(c)
	spawn_waves(true)
	pads = []
	for p in LV.get("pads", []):
		pads.append({"x": int(p.at[0]), "y": int(p.at[1]), "cells": p.cells, "on": false, "fx": str(p.get("fx", "bridge")), "inv": bool(p.get("inv", false)), "keep": bool(p.get("keep", false)), "vipo": bool(p.get("vip", false))})
	for c in bridge_down.keys():
		world.set_bridge(c, false)
	bridge_down = {}
	for k in fire_on.keys():
		world.set_fire(k, false)
	fire_on = {}
	for p in pads:
		world.set_pad(Vector2i(p.x, p.y), false)
	MAP = conv_map((LV.map as Array).duplicate())
	wf = {}
	burnt = {}
	world.clear_wf()
	tide_done = {}
	world.reset_tide()
	dyn_reset()
	fl_n = 0
	set_barrels(LV.get("barili", []).map(func(c): return Vector2i(int(c[0]), int(c[1]))))
	for k in bal.keys():
		bal[k] = 0
		world.bal_load(k, true)
	got = []
	if goal_t == "reach" and bool(LV.goal.get("all", false)) and not bool(LV.goal.get("hidden", false)):
		world.reset_goals(LV.goal.cells.map(func(c): return Vector2i(int(c[0]), int(c[1]))), "forziere")
	thawed_n = 0
	held_all = false
	rec_n = 0
	draw_open = {}
	for k in draws.keys():
		var op := draw_is_open(int(draws[k]), 1)
		draw_open[k] = op
		MAP[k.y] = MAP[k.y].substr(0, k.x) + ("L" if op else "=") + MAP[k.y].substr(k.x + 1)
		world.set_bridge(k, not op)
	world.set_mark("draw", [], Color.WHITE)
	world.set_mark("draw", draw_changes(1), Color(1, 0.6, 0.15, 0.4))
	for k in ash.keys():
		world.set_ash(k, false)
	for k in hot.keys():
		world.set_hot(k, false)
	ash = {}
	hot = {}
	world.clear_warn()
	for k in wlabels.keys():
		wlabels[k].queue_free()
	wlabels = {}
	wear = {}
	for c in fixed_br:
		world.set_bridge(c, true)
	dr = null
	if LV.has("dragon"):
		dr = {"from": 2, "every": 3, "len": 10, "dmg": 3, "warn": null, "unit": false}
		dr.merge(LV.dragon, true)
	elif units.any(func(u): return u.t == "D" and u.o == 1):
		dr = {"from": 2, "every": 3, "len": 10, "dmg": 3, "warn": null, "unit": true}
	item = null
	dlv = 0
	if crystal != null:
		crystal.visible = false
	if goal_t == "carry":
		var c0: Array = LV.goal.cells[0]
		item = {"x": int(c0[0]), "y": int(c0[1]), "held": 0}
		update_crystal()
	update_pads(true)
	world.set_tide_warn(tide, tide_done, round_n)
	make_pickups()
	rep_snap("Inizio")
	refresh()
	deselect()
	reset_camera()
	cam_dist = cam_fit() + 3.0
	refresh_visibility()


func build_weather_seq() -> void:
	wx = []
	var wcfg: Dictionary = LV.weather
	for k in wcfg.get("seq", []):
		var parts: PackedStringArray = str(k).split(":")
		wx.append({"t": parts[0], "d": ("O" if parts[1] == "W" else parts[1]) if parts.size() > 1 else "E"})
	var rng := RandomNumberGenerator.new()
	rng.seed = int(LV.seed) * 17 + 5
	var pool: Array = wcfg.get("pool", ["sereno"])
	if wx.is_empty():
		wx.append({"t": "sereno", "d": "E"})
	var capw := str(LV.get("cap", ""))
	if capw in ["vento", "pioggia", "nebbia", "gelo"]:
		pool = [capw]
		wx = [{"t": capw, "d": "E"}]
	while wx.size() < ROUNDS + 3:
		var t: String = pool[rng.randi() % pool.size()]
		var tr := 0
		while t == wx[wx.size() - 1].t and pool.size() > 1 and tr < 50:
			t = pool[rng.randi() % pool.size()]
			tr += 1
		wx.append({"t": t, "d": ["N", "E", "S", "O"][rng.randi() % 4]})


func apply_round_weather() -> void:
	var w: Dictionary = wx[min(round_n - 1, wx.size() - 1)]
	for ev in LV.get("events", []):
		if int(ev.r) == round_n:
			w = {"t": ev.wx, "d": str(ev.get("dir", "E"))}
			wx[min(round_n - 1, wx.size() - 1)] = w
			show_banner(str(ev.msg))
	wdir_name = w.d
	set_weather(w.t, false)       # niente suoni a inizio turno


func spawn_waves(first := false) -> void:
	for w in waves:
		if w.done or round_n < int(w.r):
			continue
		w.done = true
		var at: Array = w.at if w.has("at") and w.at.size() > 0 else [[bases[1].x, bases[1].y]]
		var i := 0
		for ud in w.u:
			var a: Array = at[i % at.size()]
			i += 1
			var c = null
			if wild:
				c = wood_near(a)
			if c == null:
				c = free_near(Vector2i(int(a[0]), int(a[1])))
			if c == null:
				continue
			spawn(ud[0], 1, c.x, c.y, ud[1] if ud.size() > 1 else {}, true)
			if not first:
				float_text("Arrivano!", c.x, c.y, Color(1, 0.8, 0.5))


func wood_near(a: Array):
	var best = null
	var bd := 1e9
	for y in range(int(ceil(H * 0.6))):
		for x in W:
			if tile(x, y) != "F" or unit_at(x, y) != null:
				continue
			var near := false
			for u in units:
				if u.o == 0 and abs(u.x - x) + abs(u.y - y) <= 2:
					near = true
			if near:
				continue
			var d: float = abs(x - int(a[0])) * 1.2 + abs(y - int(a[1]))
			if d < bd:
				bd = d
				best = Vector2i(x, y)
	return best


func free_near(b: Vector2i):
	if unit_at(b.x, b.y) == null and walkable(b.x, b.y):
		return b
	var seen := {b: true}
	var q := [b]
	while q.size() > 0:
		var c: Vector2i = q.pop_front()
		for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if seen.has(n) or n.x < 0 or n.y < 0 or n.x >= W or n.y >= H:
				continue
			seen[n] = true
			if not walkable(n.x, n.y):
				continue
			if unit_at(n.x, n.y) == null:
				return n
			q.append(n)
	return null


func free_captives(quiet := false) -> void:
	for c in units.duplicate():
		if c.o != 0 or not c.has("capt"):
			continue
		for a in units:
			if a.o == 0 and not a.has("capt") and absi(a.x - c.x) + absi(a.y - c.y) <= 1:
				c.erase("capt")
				if not quiet:
					float_text("%s libero!" % uname(c), c.x, c.y, Color(0.75, 0.95, 0.75))
					play("free")
					c.done = true
					c.moved = true
				update_unit_visual(c)
				break


func update_pads(quiet := false) -> void:
	free_captives(quiet)
	var need := {}
	for p in pads:
		var occ = unit_at(p.x, p.y)
		var on: bool = occ != null and (not p.vipo or occ.has("vip"))
		if p.keep and p.on:
			on = true
		if on != p.on:
			p.on = on
			world.set_pad(Vector2i(p.x, p.y), on)
			if on and not quiet:
				float_text("Pedana premuta", p.x, p.y, Color(1, 0.9, 0.55))
		for c in p.cells:
			var k := Vector2i(int(c[0]), int(c[1]))
			need[k] = need.get(k, true) and on
	for p in pads:
		if p.fx != "fire":
			continue
		for c in p.cells:
			var fk := Vector2i(int(c[0]), int(c[1]))
			var burning: bool = not (unit_at(p.x, p.y) != null) if p.inv else (unit_at(p.x, p.y) != null)
			if burning and not fire_on.has(fk):
				fire_on[fk] = true
				world.set_fire(fk, true)
			elif not burning and fire_on.has(fk):
				fire_on.erase(fk)
				world.set_fire(fk, false)
				if not quiet:
					float_text("Fiamme spente", fk.x, fk.y, Color(1, 0.9, 0.55))
	for k in need.keys():
		if pads.any(func(p): return p.fx == "fire" and p.cells.any(func(c): return int(c[0]) == k.x and int(c[1]) == k.y)):
			continue
		var down: bool = need[k]
		var cur: bool = bridge_down.has(k)
		if down and not cur:
			bridge_down[k] = true
			world.set_bridge(k, true)
			if not quiet:
				play("ponte")
				Shared.vibra(25)
				float_text("Si abbassa", k.x, k.y, Color(1, 0.9, 0.55))
		elif not down and cur and unit_at(k.x, k.y) == null:
			bridge_down.erase(k)
			world.set_bridge(k, false)
			if not quiet:
				float_text("Si alza", k.x, k.y, Color(1, 0.9, 0.55))
	for q in sectors:
		if q.open or int(q.pad) < 0 or int(q.pad) >= pads.size():
			continue
		if pads[int(q.pad)].on:
			q["open"] = true
			for yy in range(int(q.c[1]), int(q.c[3]) + 1):
				for xx in range(int(q.c[0]), int(q.c[2]) + 1):
					vm.erase(yy * 100 + xx)
			var cn: Node3D = q.node
			var twc := cn.create_tween()
			twc.tween_property(cn, "scale:y", 0.01, 0.9)
			twc.tween_callback(cn.queue_free)
			if not quiet:
				show_banner("Nuova zona!")
				play("open")
				reset_camera()
			refresh_visibility()


func spawn(t: String, o: int, x: int, y: int, ex := {}, drop := false, hp := -1, done := false, moved := false) -> void:
	var u := {"t": t, "o": o, "x": x, "y": y, "done": done, "moved": moved, "id": ex.get("id", uid_n), "rk": -1}
	uid_n += 1
	for k in ["bh", "ba", "mode", "anchor", "wake", "spr", "name", "boss", "rec", "vip", "follow", "capt", "pet", "abR", "arm", "shield", "bm", "tb", "stun", "pad", "padWhen", "vuln", "p2", "ch", "bcd"]:
		if ex.has(k):
			u[k] = ex[k]
	if o == 1 and not ex.has("id") and (t == "Z" or t == "U") and not u.has("boss") and not u.has("vip") and not u.has("capt") and int(LV.world) >= 2:
		var chv: int = (uid_n * 7 + int(LV.seed)) % 3
		if chv > 0:
			u["ch"] = chv
	if o == 0 and diff == 0 and not ex.has("id"):
		u["bh"] = int(u.get("bh", 0)) + 1
	if not ex.has("id") and hp < 0:
		if o == 0 and UPP.has(t):
			var ub := upb(t, up_level(t))
			var rbn := Shared.rank_bonus(Shared.rank_of_xp(int(xp_d.get(t, 0))))
			u["bh"] = int(u.get("bh", 0)) + int(ub.hp) + rbn.x
			u["ba"] = int(u.get("ba", 0)) + int(ub.atk) + rbn.y
		elif o == 1 and int(LV.world) >= 2:
			var wk := 0
			for w in UPW:
				if w <= int(LV.world):
					wk += 1
			var fb := upb(t if UPP.has(t) else "G", wk)
			u["bh"] = int(u.get("bh", 0)) + int(floor(0.25 * int(fb.hp)))
			u["ba"] = int(u.get("ba", 0)) + int(floor(0.25 * int(fb.atk)))
	u["hp"] = mhp(u) if hp < 0 else hp
	var n := Node3D.new()
	board.add_child(n)
	n.position = cp(x, y)
	var sh := Sprite3D.new()
	sh.name = "shadow"
	sh.texture = sprite_dot
	sh.pixel_size = 0.9 / 64.0
	sh.axis = Vector3.AXIS_Y
	sh.double_sided = false
	sh.shaded = false
	sh.transparent = true
	sh.position = Vector3(0, 0.02, 0)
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
	if drop:
		n.position.y = 5.0
		var tw := n.create_tween()
		tw.tween_interval(0.1 * units.size())
		tw.tween_property(n, "position:y", 0.0, 0.55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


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


func mhp(u: Dictionary) -> int:
	return maxi(1, int(UT[u.t].hp) + int(u.get("bh", 0)) + (rel_hp if u.o == 0 else 0))


func atk_of(u: Dictionary) -> int:
	var v: int = int(UT[u.t].atk) + int(u.get("ba", 0)) + int(u.get("tb", 0)) + (rel_atk if u.o == 0 else 0)
	if u.t == "O" and u.hp * 2 <= mhp(u):
		v += 2
	if u.t == "U":
		for a in units:
			if a.id != u.id and a.o == u.o and a.t == "U" and dist_u(a, u) <= 1:
				v += 1
	return v


func sprite_name(u: Dictionary) -> String:
	var pose := "stanca" if (u.done and u.o == 0 and not u.has("follow")) else "normale"
	var spr: String = str(u.get("spr", ""))
	var nm: String = str(u.get("name", ""))
	var bk := ""
	if (u.has("boss") or u.has("vip") or nm != "") and BOSSN.has(nm):
		bk = BOSSN[nm]
	elif BOSSN.has(spr):
		bk = BOSSN[spr]
	if bk != "":
		return "boss_%s_%s" % [bk, pose]
	if (u.o == 1 or u.has("pet")) and (u.t == "Z" or u.t == "U" or u.t == "O" or u.t == "T" or u.t == "Q" or u.t == "D" or u.t == "C"):
		return "%s_selvatico_%s" % [UT[u.t].img, pose]
	var team := "oro" if u.o == 0 else "blu"
	return "%s_%s_%s" % [UT[u.t].img, team, pose]


func uname(u: Dictionary) -> String:
	if u.has("name"):
		return u.name
	if str(u.get("spr", "")) == "cinghiale":
		return "Cinghiale"
	return UT[u.t].n


var _rk_tex: ImageTexture


func rank_tex() -> ImageTexture:
	if _rk_tex == null:
		var im := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for y in 16:
			for x in 16:
				var dd := Vector2(x - 7.5, y - 7.5).length()
				im.set_pixel(x, y, Color(1, 1, 1, 1) if dd < 6.0 else (Color(0, 0, 0, 0.9) if dd < 7.6 else Color(0, 0, 0, 0)))
		_rk_tex = ImageTexture.create_from_image(im)
	return _rk_tex


func update_unit_visual(u: Dictionary) -> void:
	if not is_instance_valid(u.node):
		return
	var n: Node3D = u.node
	var s: Sprite3D = n.get_node("spr")
	s.texture = tx(sprite_name(u))
	var tint := Color(1, 1, 1)
	if u.has("pet"):
		tint = Color(1.0, 0.93, 0.6)
	elif u.get("p2", false):
		tint = Color(1.0, 0.72, 0.66)
	elif int(u.get("ch", 0)) == 1:
		tint = Color(0.8, 0.9, 1.0)
	elif int(u.get("ch", 0)) == 2:
		tint = Color(1.0, 0.82, 0.78)
	s.modulate = tint
	var big := 1.18
	if u.has("boss") or u.get("name", "") == "Il Mercante" or str(u.get("spr", "")) == "Il Re Orso":
		big = 1.55
	elif u.t == "O" or str(u.get("spr", "")) == "cinghiale":
		big = 1.35
	elif u.t == "Z":
		big = 1.0
	var lift: float = TOWER_H if towers.has(Vector2i(u.x, u.y)) and u.t != "D" else 0.0
	s.position = Vector3(0, lift, 0.16)
	(n.get_node("shadow") as Node3D).position.y = 0.02 + lift
	s.pixel_size = big / float(s.texture.get_width())
	s.offset = Vector2(0, s.texture.get_height() * 0.5)
	var hgt: float = s.texture.get_height() * s.pixel_size
	var bar: Sprite3D = n.get_node("bar")
	bar.texture = bar_texture(float(u.hp) / float(mhp(u)))
	bar.position = Vector3(0, hgt * 0.98 + lift, 0.18)
	var lb: Label3D = n.get_node("num")
	lb.text = str(u.hp)
	lb.position = Vector3(0, hgt * 0.98 + lift, 0.19)
	for rd in n.get_children():
		if rd.has_meta("rank"):
			rd.position.y = hgt * 0.98 + 0.22 + lift
	if u.o == 0 and not u.has("boss") and u.get("rk", -1) < 0:
		var rk := Shared.rank_of_xp(int(xp_d.get(u.t, 0)))
		u["rk"] = rk
		for i in rk:
			var d := Sprite3D.new()
			d.texture = rank_tex()
			d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			d.shaded = false
			d.no_depth_test = true
			d.render_priority = 7
			d.modulate = Color(1, 0.82, 0.2)
			d.pixel_size = 0.14 / 16.0
			d.set_meta("rank", true)
			d.position = Vector3((i - (rk - 1) * 0.5) * 0.19, hgt * 0.98 + 0.22 + lift, 0.2)
			n.add_child(d)


func unit_at(x: int, y: int):
	for u in units:
		if u.x == x and u.y == y:
			return u
	return null


func tile(x: int, y: int) -> String:
	if not vm.is_empty() and vm.has(y * 100 + x):
		return "L"
	return MAP[y][x]


func walkable(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= W or y >= H:
		return false
	var ch := tile(x, y)
	if ch == "q":
		return bridge_down.has(Vector2i(x, y))
	if fire_on.has(Vector2i(x, y)) or barrels.has(Vector2i(x, y)):
		return false
	if ch == "L":
		return weather == "gelo"
	return ch != "M" and ch != "V"


func step_cost(x: int, y: int, u = null) -> int:
	if u != null and u.t == "D":
		return 1
	if tile(x, y) == "B" or towers.has(Vector2i(x, y)):
		return 2
	if tile(x, y) == "F":
		return 3 if (u != null and u.t == "K") else 2
	return 1


# ---------------------------------------------------------------- regole (meteo incluso)
func mv_eff(u: Dictionary) -> int:
	if u.has("capt"):
		return 0
	var m: int = int(UT[u.t].mv)
	if tile(u.x, u.y) == "R" and not u.moved:
		m += 1
	if u.t == "U" and u.get("howl", false):
		m += 1
	m += int(u.get("bm", 0)) + (rel_mv if u.o == 0 else 0)
	if str(LV.get("cap", "")) == "veloci":
		m += 1
	if u.t != "R":
		for a in units:
			if a.o == u.o and a.t == "R" and a.id != u.id and dist_u(a, u) <= 1:
				m += 1
				break
	if item != null and item.held == u.id:
		m = max(1, m - 1)
	if weather == "pioggia":
		m = max(1, m - 1)
	return m


func rg_eff(a: Dictionary, d: Dictionary) -> int:
	var r: int = int(UT[a.t].rg)
	if weather == "nebbia":
		return 1
	if r > 1 and towers.has(Vector2i(a.x, a.y)):
		r += 1
	if a.t != "A":
		return r
	if weather == "vento":
		var w: Vector2i = WDIRS[wdir_name]
		var dx: int = d.x - a.x
		var dy: int = d.y - a.y
		var dot: int = w.x * dx + w.y * dy
		if dot > 0:
			r += 1
		elif dot < 0:
			r = max(1, r - 1)
	return r


func dist_u(a: Dictionary, b: Dictionary) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)


func visible_to_player(u: Dictionary) -> bool:
	if not vm.is_empty() and vm.has(u.y * 100 + u.x):
		return false
	var fr: int = fog_r if fog_r > 0 else (2 if weather == "nebbia" else 0)
	if u.o == 0 or fr == 0:
		return true
	for p in units:
		if p.o == 0 and dist_u(p, u) <= fr:
			return true
	return false


func dijkstra(u: Dictionary, ignore_moved := false) -> Dictionary:
	var dist := {Vector2i(u.x, u.y): 0}
	var prev := {}
	if u.moved and not ignore_moved:
		return {"dist": {}, "prev": prev}
	var mv := mv_eff(u)
	var open := [Vector2i(u.x, u.y)]
	while open.size() > 0:
		var bi := 0
		for i in open.size():
			if dist[open[i]] < dist[open[bi]]:
				bi = i
		var c: Vector2i = open.pop_at(bi)
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nb: Vector2i = c + d
			if barrels.has(nb):
				continue
			if not walkable(nb.x, nb.y) and not (u.t == "D" and nb.x >= 0 and nb.y >= 0 and nb.x < W and nb.y < H and tile(nb.x, nb.y) != "V"):
				continue
			var o = unit_at(nb.x, nb.y)
			if o != null and o.o != u.o:
				continue
			var nd: int = dist[c] + step_cost(nb.x, nb.y, u)
			if nd > mv:
				continue
			if not dist.has(nb) or nd < dist[nb]:
				dist[nb] = nd
				prev[nb] = c
				if not open.has(nb):
					open.append(nb)
	var res := {}
	for k in dist.keys():
		if unit_at(k.x, k.y) == null or (k.x == u.x and k.y == u.y):
			res[k] = dist[k]
	return {"dist": res, "prev": prev}


func targets_of(u: Dictionary) -> Array:
	var r := []
	for e in units:
		if e.o != u.o and (dist_u(u, e) <= rg_eff(u, e) or bal_hits(u, e)) and visible_to_player(e):
			r.append(e)
	return r


# ---------------------------------------------------------------- balista e barili
func bal_ready(c: Vector2i) -> bool:
	return bal.has(c) and round_n >= int(bal[c])


func bal_hits(u: Dictionary, d: Dictionary) -> bool:
	return bal_ready(Vector2i(u.x, u.y)) and dist_u(u, d) >= BAL_MIN and dist_u(u, d) <= BAL_MAX


func bal_fire(a: Dictionary, to: Vector2i) -> void:
	busy = true
	hl_layer.visible = false
	var c := Vector2i(a.x, a.y)
	play("bal")
	await world.bal_shot(c, to)
	bal[c] = round_n + 2
	world.bal_load(c, false)
	hl_layer.visible = true
	busy = enemy_turn


# attacco normale se è a tiro, altrimenti con la balista
func attack_any(a: Dictionary, d: Dictionary) -> void:
	if dist_u(a, d) <= rg_eff(a, d) or not bal_hits(a, d):
		await do_attack(a, d)
		return
	await bal_fire(a, Vector2i(d.x, d.y))
	if d.has("vip") and d.o == 0:
		vip_hit += 1
	env_damage(d, maxi(1, BAL_DMG - int(d.get("shield", 0))))
	if units.has(d):
		boss_phase(d)
	elif a.o == 0:
		kt[a.t] = int(kt.get(a.t, 0)) + 1
	busy = true
	await get_tree().create_timer(0.35).timeout
	busy = enemy_turn
	update_stations()
	update_pads()


func set_barrels(cells: Array) -> void:
	for c in barrels.keys():
		if is_instance_valid(barrels[c]):
			barrels[c].queue_free()
	barrels = {}
	for c in cells:
		barrels[c] = world.add_barrel(c)


func blast_cells(c: Vector2i) -> Array:
	var out := []
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var k := c + Vector2i(dx, dy)
			if k.x >= 0 and k.y >= 0 and k.x < W and k.y < H:
				out.append(k)
	return out


# tutte le caselle colpite, barili vicini compresi
func blast_all(c: Vector2i) -> Dictionary:
	var out := {}
	var q := [c]
	var seen := {c: true}
	while not q.is_empty():
		for k in blast_cells(q.pop_front()):
			out[k] = true
			if barrels.has(k) and not seen.has(k):
				seen[k] = true
				q.append(k)
	return out


func barrel_targets(u: Dictionary) -> Array:
	var out := []
	for c in barrels.keys():
		var d := {"x": c.x, "y": c.y}
		if dist_u(u, d) <= rg_eff(u, d) or bal_hits(u, d):
			out.append(c)
	return out


# vale la pena restare attivi solo se lo scoppio prende un nemico
func barrel_worth(u: Dictionary) -> bool:
	for c in barrel_targets(u):
		var a := blast_all(c)
		if units.any(func(e): return e.o != u.o and a.has(Vector2i(e.x, e.y)) and visible_to_player(e)):
			return true
	return false


func shoot_barrel(a: Dictionary, c: Vector2i) -> void:
	var d := {"x": c.x, "y": c.y}
	if dist_u(a, d) > rg_eff(a, d) and bal_hits(a, d):
		await bal_fire(a, c)
	busy = true
	hl_layer.visible = false
	var q := [c]
	while not q.is_empty():
		var k: Vector2i = q.pop_front()
		if not barrels.has(k):
			continue
		barrels[k].queue_free()
		barrels.erase(k)
		Shared.vibra(50)
		world.boom(k)
		play("boom")
		shake = 0.3
		for u in units.duplicate():
			if u.t != "Q" and absi(u.x - k.x) <= 1 and absi(u.y - k.y) <= 1:
				if u.has("vip") and u.o == 0:
					vip_hit += 1
				env_damage(u, maxi(1, BARREL_DMG - int(u.get("shield", 0))))
				if units.has(u):
					boss_phase(u)
				elif a.o == 0 and u.o == 1:
					kt[a.t] = int(kt.get(a.t, 0)) + 1
		for n in blast_cells(k):
			if barrels.has(n) and not q.has(n):
				q.append(n)
		await get_tree().create_timer(0.32).timeout
	update_stations()
	update_pads()
	hl_layer.visible = true
	busy = enemy_turn


func dmg(a: Dictionary, d: Dictionary) -> int:
	var v: int = atk_of(a)
	if tile(d.x, d.y) == "F" or towers.has(Vector2i(d.x, d.y)):
		v -= 1
	if weather == "pioggia" and dist_u(a, d) >= 2:
		v -= 1
	if d.t == "Q":
		v -= 1
	if d.get("vuln", 0) != 0 and erupt_every > 0 and int(ceil(float(round_n) / erupt_every)) * erupt_every - round_n <= 1:
		v += 2
	return max(1, v)


func counter(d: Dictionary, a: Dictionary) -> int:
	var v: int = atk_of(d) - (0 if d.t == "L" else 1)
	if tile(a.x, a.y) == "F" or towers.has(Vector2i(a.x, a.y)):
		v -= 1
	if weather == "pioggia" and dist_u(a, d) >= 2:
		v -= 1
	return max(1, v)


# ---------------------------------------------------------------- input: tocco, trascinamento, zoom
var touch_seen := false
var pinch_mid := Vector2.ZERO
var after_pinch := false
var pinch_ms := 0


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag:
		touch_seen = true
	if touch_seen and (ev is InputEventMouseButton or ev is InputEventMouseMotion):
		return
	if ev is InputEventScreenTouch:
		if ev.pressed:
			pointer_down(ev.index, ev.position)
		else:
			pointer_up(ev.index, ev.position)
	elif ev is InputEventScreenDrag:
		pointer_move(ev.index, ev.position, ev.relative)
	elif ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				pointer_down(-1, ev.position)
			else:
				pointer_up(-1, ev.position)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_by(0.92, ev.position)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_by(1.08, ev.position)
	elif ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		pointer_move(-1, ev.position, ev.relative)


func pointer_down(id: int, pos: Vector2) -> void:
	start_music()
	pointers[id] = pos
	press_pos[id] = pos
	if pointers.size() == 1:
		drag_moved = false
		tap_ok = true
	else:
		tap_ok = false
		pinch_start()


func pinch_start() -> void:
	var ks := pointers.keys()
	pinch_prev = (pointers[ks[0]] as Vector2).distance_to(pointers[ks[1]])
	pinch_mid = ((pointers[ks[0]] as Vector2) + (pointers[ks[1]] as Vector2)) * 0.5


# app in secondo piano: le dita appoggiate non contano piu'
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		pointers.clear()
		press_pos.clear()
		tap_ok = false
		after_pinch = false


func pointer_move(id: int, pos: Vector2, rel: Vector2) -> void:
	if not pointers.has(id):
		return
	# spostamento calcolato qui: sul web quello dell'evento si riferisce a un altro dito
	# appena uno dei due si alza, e la telecamera saltava
	rel = pos - (pointers[id] as Vector2)
	pointers[id] = pos
	if pointers.size() == 1:
		if after_pinch:
			# dopo uno zoom il dito rimasto non trascina finche' non si muove apposta
			if Time.get_ticks_msec() - pinch_ms < 150:
				press_pos[id] = pos
				return
			if pos.distance_to(press_pos[id]) < 26.0:
				return
			after_pinch = false
			drag_moved = true
			rel = Vector2.ZERO
		if pos.distance_to(press_pos[id]) > 12.0:
			drag_moved = true
		if drag_moved and not over and not overlay.visible:
			drag_cam(pos, rel)
	elif pointers.size() >= 2:
		var ks := pointers.keys()
		var p0: Vector2 = pointers[ks[0]]
		var p1: Vector2 = pointers[ks[1]]
		var d := p0.distance_to(p1)
		var mid := (p0 + p1) * 0.5
		if pinch_prev > 8.0 and d > 8.0:
			pinch_cam(pinch_mid, mid, pinch_prev / d)
		pinch_prev = d
		pinch_mid = mid


func pointer_up(id: int, pos: Vector2) -> void:
	var was_tap := tap_ok and not drag_moved and pointers.size() == 1 and pointers.has(id)
	pointers.erase(id)
	press_pos.erase(id)
	if pointers.size() == 0:
		tap_ok = false
		after_pinch = false
	elif pointers.size() == 1:
		after_pinch = true
		pinch_ms = Time.get_ticks_msec()
		var k = pointers.keys()[0]
		press_pos[k] = pointers[k]
	else:
		pinch_start()
	if was_tap:
		handle_tap(pos)


func handle_tap(pos: Vector2) -> void:
	if tut_on and tut_tap(pos):
		return
	if rep_on:
		play("tap")
		rep_stop()
		return
	if overlay.visible:
		if over and rects.has("share") and (rects["share"] as Rect2).has_point(pos):
			play("tap")
			var rr := Shared.share_text(share_msg)
			if rr == 2:
				lbl_info.text = "Testo copiato."
				float_text("Testo copiato", 5, 5, Color(1, 0.9, 0.5))
			return
		if over and rects.has("replay") and (rects["replay"] as Rect2).has_point(pos):
			play("tap")
			rep_start()
			return
		if over and rects.has("menu2") and (rects["menu2"] as Rect2).has_point(pos):
			play("tap")
			Ads.inter(self, to_menu)
		elif over and rects.has("avanti") and (rects["avanti"] as Rect2).has_point(pos):
			play("tap")
			if level_id == "tower":
				Shared.tower_start(false)
			else:
				Engine.set_meta("level", next_level)
			rects.erase("avanti")
			Ads.inter(self, func(): get_tree().change_scene_to_file("res://main.tscn"))
		elif over and rects.has("adv") and (rects["adv"] as Rect2).has_point(pos):
			play("tap")
			ad_reward()
		elif over and rects.has("rigioca") and (rects["rigioca"] as Rect2).has_point(pos):
			play("tap")
			new_game()
			show_intro()
		elif pick_on and not over and rects.has("pkgo"):
			pick_tap(pos)
		elif not over and rects.has("inizia") and (rects["inizia"] as Rect2).has_point(pos) and pick_on:
			play("tap")
			show_pick()
		elif not over and rects.has("inizia") and (rects["inizia"] as Rect2).has_point(pos):
			play("tap")
			overlay.visible = false
			started = true
			show_banner("Round 1")
			if tip_msg != "":
				lbl_info.text = tip_msg
				tip_msg = ""
			if bool(LV.get("tut", false)):
				tut_begin()
		return
	if not started or over:
		return
	if pause_on:
		pause_tap(pos)
		return
	if rec_open:
		handle_recruit_tap(pos)
		return
	if rects.has("aiuti") and (rects["aiuti"] as Rect2).has_point(pos) and level_id != "1-1" and not busy:
		play("tap")
		open_aids()
		return
	if (rects["centra"] as Rect2).has_point(pos):
		play("tap")
		reset_camera()
		return
	if (rects["menu"] as Rect2).has_point(pos) and not busy:
		play("tap")
		open_pause()
		return
	if enemy_turn:
		if (rects["fine"] as Rect2).has_point(pos):
			play("tap")
			fast = not fast
			Engine.time_scale = FAST_K if fast else 1.0
			end_label()
		return
	if busy:
		return
	# un tocco su «Veloce» arrivato tardi non deve chiudere il turno appena iniziato
	if (rects["fine"] as Rect2).has_point(pos) and Time.get_ticks_msec() - turn_ms < 800:
		return
	if (rects["fine"] as Rect2).has_point(pos):
		play("tap")
		end_turn()
		return
	if (rects["annulla"] as Rect2).has_point(pos):
		undo()
		return
	if (rects["meteo"] as Rect2).has_point(pos):
		cycle_weather()
		return
	if btn_tame != null and btn_tame.visible and (rects["doma"] as Rect2).has_point(pos) and selected != null:
		do_tame()
		return
	if btn_abil != null and btn_abil.visible and (rects["abil"] as Rect2).has_point(pos) and selected != null:
		use_ab(selected)
		return
	if can_rec and (rects["recluta"] as Rect2).has_point(pos):
		play("tap")
		open_recruit()
		return
	var c := pick_cell(pos)
	if c.x < 0 or c.y < 0 or c.x >= W or c.y >= H:
		deselect()
		return
	tap_cell(c.x, c.y)


func to_menu() -> void:
	busy = true
	Engine.set_meta("menu_to", "hub")
	# da una sfida si torna alle sfide (settimana e segreti alla loro pagina), non alla campagna
	if level_id in ["daily", "week", "tower", "inf", "sec", "lab", "cap"] and not bool(LV.get("tut", false)):
		Engine.set_meta("menu_tab", "sfida")
		Engine.set_meta("menu_sub", 2 if level_id in ["week", "cap"] else (3 if level_id in ["sec", "lab"] else 0))
	Engine.max_fps = 60
	var f := ColorRect.new()
	f.color = Color(0.03, 0.08, 0.1, 0.0)
	f.size = Vector2(411, 891)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(f)
	var tw := f.create_tween()
	tw.tween_property(f, "color:a", 1.0, 0.3)
	tw.tween_callback(func(): get_tree().change_scene_to_file("res://menu.tscn"))


var pause_on := false


func star_lines(parent: Node, y: float, res: Array) -> float:
	var txt := ["Vinci il livello"]
	for sd in LV.stars:
		txt.append(str(sd.txt))
	for i in txt.size():
		var ok: bool = i < res.size() and res[i]
		icon_at(parent, "res://art/hud/%s.png" % ("ok" if ok else "no"), Rect2(58, y + i * 28, 23, 23))
		label(parent, txt[i], Rect2(90, y + i * 28 - 2, 280, 27), 16, Color(1, 1, 1) if ok or res.is_empty() else Color(0.75, 0.85, 0.95), HORIZONTAL_ALIGNMENT_LEFT)
	return y + txt.size() * 28


func open_pause() -> void:
	deselect()
	pause_on = true
	if rec_layer != null:
		rec_layer.queue_free()
	rec_layer = Control.new()
	rec_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(rec_layer)
	dim_bg(rec_layer)
	panel(rec_layer, "ui_pannello_info", Rect2(30, 190, 351, 500), 40)
	outline(label(rec_layer, "Pausa", Rect2(40, 200, 331, 42), 31, Color(1, 0.9, 0.5)))
	label(rec_layer, LEVEL_NAME, Rect2(40, 240, 331, 26), 17, Color(0.85, 0.95, 1))
	var y := star_lines(rec_layer, 282.0, []) if not is_free_mode() else 282.0
	y = maxf(y + 14.0, 380.0)
	button(rec_layer, "pz_play", "Riprendi", Rect2(56, y, 299, 58), 25)
	button(rec_layer, "pz_re", "Ricomincia", Rect2(56, y + 68, 299, 48), 20)
	button(rec_layer, "pz_snd", "Suono: no" if muted else "Suono: sì", Rect2(56, y + 124, 299, 48), 20)
	button(rec_layer, "pz_out", "Esci dal livello", Rect2(56, y + 180, 299, 48), 20)


const SFN := {"daily": "Sfida del giorno", "week": "Settimana di prove", "cap": "Campo capriccioso", "tower": "Torre delle Prove", "inf": "Infinita", "sec": "Livello segreto", "lab": "Laboratorio"}
const SFT := {"daily": "Un campo nuovo ogni giorno, uguale per tutti.", "week": "Prove nuove ogni lunedì, uguali per tutti.", "cap": "Prove nuove ogni lunedì, uguali per tutti.",
	"tower": "I feriti recuperano solo 3 vita tra un piano e l'altro, i caduti non tornano.", "inf": "Ogni 4 round scegli una reliquia. Ogni round e ogni nemico sconfitto fa punti."}


func is_free_mode() -> bool:
	return level_id in ["daily", "week", "tower", "inf", "sec", "lab", "cap"]


func pause_tap(pos: Vector2) -> void:
	var hit := ""
	for k in ["pz_play", "pz_re", "pz_snd", "pz_out"]:
		if (rects[k] as Rect2).has_point(pos):
			hit = k
	if hit == "" and Rect2(30, 190, 351, 500).has_point(pos):
		return
	play("tap")
	if hit == "pz_snd":
		muted = not muted
		if muted:
			music.stop()
		else:
			music.play()
		open_pause()
		return
	pause_on = false
	rec_layer.queue_free()
	rec_layer = null
	if hit == "pz_out":
		to_menu()
	elif hit == "pz_re":
		if level_id in ["tower", "week", "cap"]:
			lbl_info.text = "Questa prova non si può ricominciare a metà."
			return
		new_game()
		show_intro()


func pick_cell(pos: Vector2) -> Vector2i:
	var gp := ground_at(pos)
	var gc := Vector2i(int(floor(gp.x + W / 2.0)), int(floor(gp.z + H / 2.0)))
	var inside: bool = gc.x >= 0 and gc.y >= 0 and gc.x < W and gc.y < H
	if inside:
		# casella evidenziata raggiungibile, o con dentro un'unità: vale la casella toccata
		if selected != null and reach.has(gc) and unit_at(gc.x, gc.y) == null:
			return gc
		var ug = unit_at(gc.x, gc.y)
		if ug != null and (ug.o == 0 or visible_to_player(ug)):
			return gc
	# altrimenti: il corpo di una pedina (alto) può cadere sulla casella dietro
	var px: float = cam.unproject_position(cp(W / 2.0, H / 2.0)).distance_to(cam.unproject_position(cp(W / 2.0 + 1.0, H / 2.0)))
	var best = null
	var bd: float = clampf(px * 0.55, 14.0, 40.0)
	for u in units:
		if u.o == 1 and not visible_to_player(u):
			continue
		var sp := cam.unproject_position((u.node.get_node("spr") as Node3D).global_position + Vector3(0, 0.7, 0))
		var d := pos.distance_to(sp)
		if d < bd:
			bd = d
			best = u
	if best != null:
		return Vector2i(best.x, best.y)
	return gc


# ---------------------------------------------------------------- meteo (prova)
var rec_layer: Control


func open_recruit() -> void:
	var b: Vector2i = bases[0]
	if round_n < 2:
		lbl_info.text = "Dal secondo round: nel primo turno si muove soltanto."
		return
	if unit_at(b.x, b.y) != null:
		lbl_info.text = "La base è occupata: sposta l'unità che c'è sopra."
		return
	if units.filter(func(u): return u.o == 0).size() >= maxu:
		lbl_info.text = "Hai già %d unità." % maxu
		return
	deselect()
	rec_open = true
	if rec_layer != null:
		rec_layer.queue_free()
	rec_layer = Control.new()
	rec_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(rec_layer)
	var dim := ColorRect.new()
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0, 0.05, 0.08, 0.55)
	dim.size = Vector2(411, 891)
	rec_layer.add_child(dim)
	var n: int = allow.size()
	var ph := 130 + n * 62
	var top := 250.0
	panel(rec_layer, "ui_pannello_info", Rect2(20, top, 371, ph), 40)
	label(rec_layer, "Recluta (monete: %d)" % coins, Rect2(30, top + 14, 351, 40), 26, Color(1, 0.9, 0.5))
	var i := 0
	for t in allow:
		var r := Rect2(40, top + 62 + i * 62, 331, 54)
		set_btn(unit_row(rec_layer, "rc_" + t, t, r, str(int(UT[t].cost))), coins >= int(UT[t].cost))
		i += 1
	var rc := Rect2(110, top + 70 + n * 62, 191, 44)
	button(rec_layer, "rc_close", "Chiudi", rc, 20, 22)


const UART := {"G": "guerriero", "A": "arciere", "E": "esploratore", "L": "lanciere", "K": "cavaliere", "W": "sciamano", "H": "guaritore", "R": "alfiere", "B": "balestriere"}


# riga con ritratto, nome, statistiche e costo
func unit_row(parent: Node, name_: String, t: String, r: Rect2, cost: String) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = r.position
	c.size = r.size
	parent.add_child(c)
	var b := Sty.panel(c, Rect2(Vector2.ZERO, r.size), Sty.ST.toff, Sty.ST.gold, 16, 3)
	Sty.gloss(b, r.size, 13, 0.14)
	icon_at(c, "res://art/%s_oro_normale.webp" % UART.get(t, "guerriero"), Rect2(8, 3, 48, r.size.y - 6))
	outline(label(c, UT[t].n, Rect2(64, 1, 170, 27), 18, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT))
	var v := [["vita", UT[t].hp], ["attacco", UT[t].atk], ["passi", UT[t].mv], ["gittata", UT[t].rg]]
	for i in 4:
		icon_at(c, "res://art/%s.webp" % v[i][0], Rect2(64 + i * 46, 28, 20, 20))
		label(c, str(int(v[i][1])), Rect2(86 + i * 46, 26, 22, 24), 15, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT)
	if cost != "":
		icon_at(c, "res://art/icona_moneta.webp", Rect2(r.size.x - 74, r.size.y / 2.0 - 15, 30, 30))
		outline(label(c, cost, Rect2(r.size.x - 42, 0, 34, r.size.y), 23, Color(1, 0.92, 0.55)))
	rects[name_] = r
	return c


func rf_make() -> void:
	rf = null
	if bool(LV.rules.get("norf", false)):
		return
	if round_n <= 3 or (round_n - 1) % 3 != 0 or round_n >= ROUNDS - 1:
		return
	var w: Dictionary = RFW.get(weather, RFW["sereno"])
	var pool := []
	for t in w.keys():
		if LV.lvl == "facile" and not "GAE".contains(t):
			continue
		if not allow.has(t):
			continue
		pool.append(t)
	if pool.size() < 2:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(LV.seed) * 2654 + round_n * 40503
	var ch := []
	while ch.size() < 2:
		var tot := 0.0
		for t in pool:
			if not ch.has(t):
				tot += w[t]
		var r := rng.randf() * tot
		for t in pool:
			if ch.has(t):
				continue
			if r < w[t]:
				ch.append(t)
				break
			r -= w[t]
	rf = {"ch": ch, "done": [false, false]}
	if not bool(LV.rules.get("eNoRf", false)):
		var hold := 0
		for st in stations:
			var su = unit_at(st.x, st.y)
			if su != null and su.o == 1:
				hold += 1
		var best: String = ch[0]
		var bs := -1.0
		for t in ch:
			var sc: float = {"E": 3.0 if hold < stations.size() else 1.0, "K": 2.5, "G": 2.0, "A": 2.4, "W": 1.2}.get(t, 1.5) + randf() * 0.6
			if sc > bs:
				bs = sc
				best = t
		if units.filter(func(u): return u.o == 1).size() < maxu:
			var c = free_near(bases[1])
			if c != null:
				spawn(best, 1, c.x, c.y, {}, true, -1, true, true)
				float_text("Rinforzo!", c.x, c.y, Color(1, 0.85, 0.5))
	if units.filter(func(u): return u.o == 0).size() >= maxu:
		rf = null


func open_rf() -> void:
	if rf == null or over:
		return
	deselect()
	rec_open = true
	rf_mode = true
	if rec_layer != null:
		rec_layer.queue_free()
	rec_layer = Control.new()
	rec_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(rec_layer)
	var dim := ColorRect.new()
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0, 0.05, 0.08, 0.55)
	dim.size = Vector2(411, 891)
	rec_layer.add_child(dim)
	var top := 250.0
	panel(rec_layer, "ui_pannello_info", Rect2(20, top, 371, 290), 40)
	label(rec_layer, "Rinforzo gratuito!", Rect2(30, top + 14, 351, 40), 28, Color(1, 0.9, 0.5))
	label(rec_layer, "Scegli chi arriva alla tua base:", Rect2(30, top + 52, 351, 24), 15, Color(0.85, 0.95, 1))
	for i in 2:
		var t: String = rf.ch[i]
		var r := Rect2(40, top + 84 + i * 62, 331, 54)
		unit_row(rec_layer, "rf_%d" % i, t, r, "")
	button(rec_layer, "rf_skip", "Non ora", Rect2(110, top + 222, 191, 44), 20, 22)


func open_aids() -> void:
	deselect()
	rec_open = true
	aid_mode = true
	if rec_layer != null:
		rec_layer.queue_free()
	rec_layer = Control.new()
	rec_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(rec_layer)
	var dim := ColorRect.new()
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0, 0.05, 0.08, 0.55)
	dim.size = Vector2(411, 891)
	rec_layer.add_child(dim)
	var top := 150.0
	panel(rec_layer, "ui_pannello_info", Rect2(16, top, 379, 540), 40)
	label(rec_layer, "Aiuti", Rect2(30, top + 12, 351, 40), 30, Color(1, 0.9, 0.5))
	label(rec_layer, "Ognuno una volta per livello.", Rect2(30, top + 50, 351, 24), 15, Color(0.85, 0.95, 1))
	var sv := Shared.load_save()
	for i in 3:
		var k: String = Shared.AIDS[i]
		var y := top + 84 + i * 100
		icon_at(rec_layer, "res://art/premi/aiuto_%s.webp" % k, Rect2(28, y + 8, 62, 62))
		outline(label(rec_layer, "%s  ×%d" % [Shared.AIDN[k], Shared.boost_get(sv, k)], Rect2(98, y, 180, 28), 18, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT))
		var d := label(rec_layer, str(Shared.AIDD[k]), Rect2(98, y + 28, 172, 60), 12, Color(0.85, 0.95, 1), HORIZONTAL_ALIGNMENT_LEFT)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var used: bool = aid_used.has(k)
		var have: bool = Shared.boost_get(sv, k) > 0
		button(rec_layer, "aid_" + k, "Usato" if used else ("Usa" if have else ("▶ Video" if Ads.on() and not aid_video else "Finito")), Rect2(278, y + 14, 100, 46), 17, 24)
	var scripted: bool = LV.weather.get("seq", []).size() > 0 or str(LV.get("cap", "")) != ""
	if wxpick_used:
		label(rec_layer, "Meteo del prossimo round: già scelto.", Rect2(30, top + 388, 351, 24), 14, Color(0.85, 0.95, 1))
	elif scripted:
		label(rec_layer, "Meteo fisso in questo livello.", Rect2(30, top + 388, 351, 24), 14, Color(0.85, 0.95, 1))
	else:
		label(rec_layer, "Scegli il meteo del prossimo round (una volta):", Rect2(30, top + 388, 351, 24), 14, Color(0.85, 0.95, 1))
		var wi := 0
		for wk in ["sereno", "vento", "pioggia", "nebbia", "gelo"]:
			icon_button(rec_layer, "wp_" + wk, "no", Rect2(28 + wi * 72, top + 414, 66, 56)).get_node("ico").queue_free()
			icon_at(rec_layer, "res://art/icona_meteo_%s.webp" % wk, Rect2(28 + wi * 72 + 17, top + 417, 32, 32))
			label(rec_layer, str(WE[wk].n), Rect2(28 + wi * 72, top + 449, 66, 18), 12, Color(1, 1, 1))
			wi += 1
	button(rec_layer, "aid_close", "Chiudi", Rect2(110, top + 482, 191, 46), 20, 22)


func open_relic() -> void:
	if over:
		return
	deselect()
	rec_open = true
	relic_mode = true
	var ks: Array = RELICS.keys()
	ks.shuffle()
	relic_ch = ks.slice(0, 3)
	if rec_layer != null:
		rec_layer.queue_free()
	rec_layer = Control.new()
	rec_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(rec_layer)
	var dim := ColorRect.new()
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0, 0.05, 0.08, 0.55)
	dim.size = Vector2(411, 891)
	rec_layer.add_child(dim)
	var top := 220.0
	panel(rec_layer, "ui_pannello_info", Rect2(16, top, 379, 400), 40)
	label(rec_layer, "Reliquia antica!", Rect2(30, top + 12, 351, 40), 30, Color(1, 0.9, 0.5))
	label(rec_layer, "Round %d: scegline una, resta con te." % round_n, Rect2(30, top + 52, 351, 24), 15, Color(0.85, 0.95, 1))
	for i in 3:
		var k: String = relic_ch[i]
		var y := top + 90 + i * 98
		button(rec_layer, "rel_%d" % i, str(RELICS[k][0]), Rect2(36, y, 339, 50), 20, 24)
		var d := label(rec_layer, str(RELICS[k][1]), Rect2(40, y + 50, 331, 38), 12, Color(0.9, 0.97, 1))
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func relic_tap(pos: Vector2) -> void:
	for i in 3:
		if rects.has("rel_%d" % i) and (rects["rel_%d" % i] as Rect2).has_point(pos):
			var k: String = relic_ch[i]
			close_recruit()
			match k:
				"hp":
					rel_hp += 1
					for a in units:
						if a.o == 0:
							a.hp += 1
							update_unit_visual(a)
				"atk":
					rel_atk += 1
				"mv":
					rel_mv += 1
				"gold":
					coins += 6
				"heal":
					for a in units:
						if a.o == 0:
							a.hp = mhp(a)
							update_unit_visual(a)
			play("open")
			refresh()
			lbl_info.text = "Reliquia: %s." % RELICS[k][0]
			return


func aid_tap(pos: Vector2) -> void:
	for wk in ["sereno", "vento", "pioggia", "nebbia", "gelo"]:
		if rects.has("wp_" + wk) and (rects["wp_" + wk] as Rect2).has_point(pos):
			var ix := mini(round_n, wx.size() - 1)
			wx[ix] = {"t": wk, "d": ["N", "E", "S", "O"][randi() % 4]}
			wxpick_used = true
			close_recruit()
			play("sel")
			lbl_info.text = "Meteo del prossimo round: %s." % WE[wk].n
			return
	if rects.has("aid_close") and (rects["aid_close"] as Rect2).has_point(pos):
		play("tap")
		close_recruit()
		return
	for k in Shared.AIDS:
		if rects.has("aid_" + k) and (rects["aid_" + k] as Rect2).has_point(pos):
			var sv := Shared.load_save()
			if not aid_used.has(k) and Shared.boost_get(sv, k) < 1 and Ads.on() and not aid_video:
				play("tap")
				Ads.video(self, "Premio: 1 aiuto «%s»" % Shared.AIDN[k], func():
					aid_video = true
					Shared.boost_add(k, 1)
					open_aids())
				return
			if aid_used.has(k) or Shared.boost_get(sv, k) < 1:
				play("tap")
				return
			if k == "rinforzo":
				var c = free_near(bases[0])
				if c == null or units.filter(func(u): return u.o == 0).size() >= maxu:
					lbl_info.text = "Non c'è posto per un rinforzo."
					close_recruit()
					return
				close_recruit()
				spawn("G", 0, c.x, c.y, {}, true, -1, true, true)
				update_pads()
			elif k == "cura":
				close_recruit()
				for a in units:
					if a.o == 0 and a.hp < mhp(a):
						var add: int = mini(3, mhp(a) - int(a.hp))
						a.hp += add
						float_text("+%d" % add, a.x, a.y, Color(0.6, 1, 0.6))
						update_unit_visual(a)
			else:
				close_recruit()
				wx[min(round_n - 1, wx.size() - 1)] = {"t": "sereno", "d": wdir_name}
				set_weather("sereno", true)
			aid_used[k] = true
			aid_n += 1
			Shared.boost_add(k, -1)
			Shared.stat_add("aids", 1)
			play("cura" if k == "cura" else "open")
			news_check()
			refresh()
			lbl_info.text = "Aiuto usato: %s." % Shared.AIDN[k]
			return


func note_bestiary() -> void:
	var c := Shared.load_save()
	var all: Array = []
	for d in LV.e:
		all.append(d)
	for w in LV.get("waves", []):
		for ud in w.u:
			all.append([ud[0], 0, 0, ud[1] if ud.size() > 1 else {}])
	for d in LV.p:
		if d.size() > 3 and d[3].has("name"):
			all.append(["", 0, 0, d[3]])
	for d in all:
		if str(d[0]) != "" and UT.has(d[0]):
			c.set_value("bs", str(d[0]), 1)
		var ex: Dictionary = d[3] if d.size() > 3 else {}
		var nm := str(ex.get("name", ex.get("spr", "")))
		if BOSSN.has(nm):
			c.set_value("bs", "x:" + str(BOSSN[nm]), 1)
	c.save(Shared.SAVE)


func rf_tap(pos: Vector2) -> void:
	if (rects["rf_skip"] as Rect2).has_point(pos):
		play("tap")
		rf = null
		close_recruit()
		return
	for i in 2:
		if (rects["rf_%d" % i] as Rect2).has_point(pos):
			var t: String = rf.ch[i]
			var c = free_near(bases[0])
			if c == null or units.filter(func(u): return u.o == 0).size() >= maxu:
				lbl_info.text = "Non c'è posto per un rinforzo."
				rf = null
				close_recruit()
				return
			rf = null
			close_recruit()
			spawn(t, 0, c.x, c.y, {}, true, -1, true, true)
			play("move")
			update_pads()
			refresh()
			lbl_info.text = "%s è arrivato. Si muoverà dal prossimo round." % UT[t].n
			return


func close_recruit() -> void:
	aid_mode = false
	relic_mode = false
	for i in 3:
		rects.erase("rel_%d" % i)
	for k in Shared.AIDS:
		rects.erase("aid_" + k)
	rects.erase("aid_close")
	for wk in ["sereno", "vento", "pioggia", "nebbia", "gelo"]:
		rects.erase("wp_" + wk)
	rf_mode = false
	rec_open = false
	if rec_layer != null:
		rec_layer.queue_free()
		rec_layer = null
	for t in allow:
		rects.erase("rc_" + t)
	rects.erase("rc_close")
	rects.erase("rf_0")
	rects.erase("rf_1")
	rects.erase("rf_skip")


func handle_recruit_tap(pos: Vector2) -> void:
	if relic_mode:
		relic_tap(pos)
		return
	if aid_mode:
		aid_tap(pos)
		return
	if rf_mode:
		rf_tap(pos)
		return
	if (rects["rc_close"] as Rect2).has_point(pos):
		play("tap")
		close_recruit()
		return
	for t in allow:
		if (rects["rc_" + t] as Rect2).has_point(pos):
			var cost: int = int(UT[t].cost)
			if coins < cost:
				play("tap")
				lbl_info.text = "Monete insufficienti."
				return
			push_history()
			coins -= cost
			var b: Vector2i = bases[0]
			close_recruit()
			rec_n += 1
			spawn(t, 0, b.x, b.y, {}, true, -1, true, true)
			play("move")
			update_pads()
			refresh()
			lbl_info.text = "%s reclutato. Potrà muoversi dal prossimo round." % UT[t].n
			return


func cycle_weather() -> void:
	if level_id == "1-1":
		var i := WCYCLE.find(weather)
		var nxt: String = WCYCLE[(i + 1) % WCYCLE.size()]
		if nxt == "vento":
			var ks := WDIRS.keys()
			wdir_name = ks[randi() % ks.size()]
		set_weather(nxt, true)
		lbl_info.text = "%s. %s" % [WE[nxt].n + (" " + DIRN[wdir_name] if nxt == "vento" else ""), WE[nxt].d]
		refresh_visibility()
		return
	var nw: Dictionary = wx[min(round_n, wx.size() - 1)]
	var nm: String = WE[nw.t].n + (" " + DIRN[nw.d] if nw.t == "vento" else "")
	lbl_info.text = "Ora: %s. %s Prossimo round: %s." % [WE[weather].n, WE[weather].d, nm]


func set_weather(kind: String, with_sound: bool) -> void:
	weather = kind
	var wv: Vector2i = WDIRS[wdir_name]
	world.set_weather(kind, Vector2(wv.x, wv.y))
	lbl_weather.text = WE[kind].n + (" " + DIRN[wdir_name] if kind == "vento" else "")
	ico_weather.texture = tx("icona_meteo_" + kind)
	if with_sound:
		play("w_" + kind)
	if selected != null:
		select(selected)


func refresh_visibility() -> void:
	for u in units:
		var vis := visible_to_player(u)
		var n: Node3D = u.node
		var tw := n.create_tween()
		tw.tween_property(n, "visible", vis, 0.0)
	for c in pickups.keys():
		(pickups[c].node as Node3D).visible = not vm.has(c.y * 100 + c.x)
	update_fog_mem()
	if selected != null:
		draw_highlights()


func update_fog_mem() -> void:
	if fog_r <= 0 or world == null:
		return
	var seen := {}
	for p in units:
		if p.o != 0:
			continue
		for dy in range(-fog_r, fog_r + 1):
			for dx in range(-fog_r, fog_r + 1):
				if abs(dx) + abs(dy) <= fog_r:
					var c := Vector2i(p.x + dx, p.y + dy)
					if c.x >= 0 and c.y >= 0 and c.x < W and c.y < H:
						seen[c] = true
						explored[c] = true
	var m := {}
	for y in H:
		for x in W:
			var c := Vector2i(x, y)
			m[c] = 0.0 if seen.has(c) else (0.3 if explored.has(c) else 0.62)
	world.set_fog(m, W, H)


# ---------------------------------------------------------------- oggetti a terra
func clear_pickups() -> void:
	for c in pickups.keys():
		if is_instance_valid(pickups[c].node):
			pickups[c].node.queue_free()
	pickups.clear()


func rebuild_pickups(arr: Array) -> void:
	clear_pickups()
	for a in arr:
		var c := Vector2i(int(a[0]), int(a[1]))
		pickups[c] = {"k": str(a[2]), "node": world.add_pickup(c, str(a[2]))}


func make_pickups() -> void:
	clear_pickups()
	if not level_id.contains("-") or level_id == "1-1" or W < 8 or H < 10:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(level_id) + int(LV.seed) * 3
	var cand: Array = []
	for y in range(int(H * 0.22), int(H * 0.78)):
		for x in range(1, W - 1):
			if tile(x, y) != "." or unit_at(x, y) != null or not vm.is_empty() and vm.has(y * 100 + x):
				continue
			var bad := false
			for u in units:
				if abs(u.x - x) + abs(u.y - y) <= 1:
					bad = true
			for s2 in stations:
				if abs(s2.x - x) + abs(s2.y - y) <= 1:
					bad = true
			for pd in pads:
				if abs(pd.x - x) + abs(pd.y - y) <= 1:
					bad = true
			for b in bases.values():
				if abs(b.x - x) + abs(b.y - y) <= 2:
					bad = true
			if not bad:
				cand.append(Vector2i(x, y))
	var n := 3 if W * H >= 150 else 2
	var kinds := ["c", "h", "c"]
	for i in n:
		if cand.is_empty():
			break
		var ix: int = rng.randi() % cand.size()
		var c: Vector2i = cand[ix]
		cand.remove_at(ix)
		pickups[c] = {"k": kinds[i], "node": world.add_pickup(c, kinds[i])}


func pick_up(u: Dictionary) -> void:
	var c := Vector2i(u.x, u.y)
	if u.o != 0 or not pickups.has(c):
		return
	var pk: Dictionary = pickups[c]
	if pk.k == "h":
		if u.hp >= mhp(u):
			return
		var add: int = mini(3, mhp(u) - int(u.hp))
		u.hp += add
		float_text("+%d" % add, u.x, u.y, Color(0.6, 1, 0.6))
		update_unit_visual(u)
	else:
		coins += 1
		float_text("+1 moneta", u.x, u.y, Color(1, 0.9, 0.4))
	play("cura" if pk.k == "h" else "moneta")
	Shared.vibra(15)
	var nd: Node3D = pk.node
	var tw := nd.create_tween()
	tw.tween_property(nd, "scale", Vector3(0.01, 0.01, 0.01), 0.18)
	tw.tween_callback(nd.queue_free)
	pickups.erase(c)
	refresh()
	tip_once("pk", "Monete e cure a terra: raccoglile passandoci sopra con una tua unità.")


# ---------------------------------------------------------------- selezione e azioni del giocatore
func snapshot() -> Dictionary:
	var arr := []
	for u in units:
		var c: Dictionary = u.duplicate()
		c.erase("node")
		arr.append(c)
	var pk := []
	for c in pickups.keys():
		pk.append([c.x, c.y, pickups[c].k])
	return {"br": barrels.keys(), "bl": bal.duplicate(), "units": arr, "lost": lost, "coins": coins, "kills": kills, "vh": vip_hit, "pk": pk, "cr": crumb.duplicate()}


func push_history() -> void:
	if no_undo:
		return
	history.append(snapshot())
	set_btn(btn_undo, true)


func undo() -> void:
	if history.is_empty():
		show_banner("Niente da annullare")
		return
	play("tap")
	var s: Dictionary = history.pop_back()
	clear_units()
	for d in s.units:
		spawn(d.t, d.o, d.x, d.y, d, false, d.hp, d.done, d.moved)
	lost = s.lost
	coins = s.coins
	kills = s.kills
	vip_hit = s.vh
	rebuild_pickups(s.get("pk", []))
	set_barrels(s.get("br", []))
	bal = s.get("bl", {}).duplicate()
	for k in bal.keys():
		world.bal_load(k, bal_ready(k))
	for cc in s.get("cr", {}).keys():
		if int(crumb.get(cc, 2)) < 2 and int(crumb[cc]) != int(s.cr[cc]):
			crumb[cc] = int(s.cr[cc])
			world.crumb_state(cc, int(s.cr[cc]))
	deselect()
	update_stations()
	update_pads(true)
	set_btn(btn_undo, not history.is_empty())
	refresh()
	refresh_visibility()


func tap_cell(x: int, y: int) -> void:
	var u = unit_at(x, y)
	if selected != null:
		if u != null and u.o == 1 and targets_of(selected).has(u):
			push_history()
			var a: Dictionary = selected
			await attack_any(a, u)
			a.done = true
			a.moved = true
			if units.has(a):
				update_unit_visual(a)
			deselect()
			check_end()
			return
		if u == null and barrel_targets(selected).has(Vector2i(x, y)):
			push_history()
			var ab: Dictionary = selected
			await shoot_barrel(ab, Vector2i(x, y))
			ab.done = true
			ab.moved = true
			if units.has(ab):
				update_unit_visual(ab)
			deselect()
			check_end()
			return
		if u == null and reach.has(Vector2i(x, y)) and not (x == selected.x and y == selected.y):
			push_history()
			var a2: Dictionary = selected
			await move_unit(a2, x, y, path_to(reach_prev, Vector2i(a2.x, a2.y), Vector2i(x, y)))
			a2.moved = true
			update_stations()
			update_pads()
			pick_up(a2)
			check_end()
			if over:
				return
			if targets_of(a2).is_empty() and not barrel_worth(a2):
				a2.done = true
				update_unit_visual(a2)
				deselect()
			else:
				select(a2)
			return
	if u != null and u.o == 0 and u.has("capt"):
		deselect()
		lbl_info.text = "%s è prigioniero: avvicinati con una tua unità per liberarlo." % uname(u)
	elif u != null and u.o == 0 and u.has("follow"):
		deselect()
		lbl_info.text = "%s ti segue da solo: apri la strada e non lasciarlo senza scorta." % uname(u)
	elif u != null and u.o == 0 and not u.done:
		select(u)
		play("sel")
	elif u != null and u.o == 1:
		deselect()
		show_card(u, boss_hint(u) if u.has("boss") else (str(UDESC[u.t]) if UDESC.has(u.t) else "Rosso: dove può arrivare e colpire."))
		draw_threat(u)
		play("sel")
	else:
		deselect()
		var pc := Vector2i(x, y)
		if barrels.has(pc):
			lbl_info.text = "Barile di polvere. Colpiscilo con una pedina che lo ha a tiro: 4 danni a chi sta intorno."
			return
		if bal.has(pc):
			lbl_info.text = "Balista carica. Chi ci sale colpisce da 2 a 5 caselle: 5 danni." if bal_ready(pc) else "Balista in ricarica: sarà pronta al prossimo round."
			return
		if towers.has(pc):
			lbl_info.text = "Torre di guardia. Costa 2 passi, +1 gittata a chi tira da lontano, −1 ai colpi ricevuti."
			return
		var t := tile(x, y)
		var key := "P" if t == "." else t
		var info: Array = TERRAIN[key]
		lbl_info.text = "%s. %s" % [info[0], info[1]]


func path_to(prev: Dictionary, from: Vector2i, to: Vector2i) -> Array:
	var p := [to]
	var c := to
	var guard := 0
	while c != from and prev.has(c) and guard < 40:
		c = prev[c]
		p.push_front(c)
		guard += 1
	return p


func select(u: Dictionary) -> void:
	if not units.has(u) or not is_instance_valid(u.node):
		deselect()
		return
	selected = u
	var r := dijkstra(u)
	reach = r.dist
	reach_prev = r.prev
	draw_highlights()
	update_abil()
	if u.moved:
		show_card(u, "Tocca il nemico in rosso per attaccarlo.")
	else:
		show_card(u, "Tocca una casella chiara per muoverti." if targets_of(u).is_empty() else "Muoviti, o tocca un nemico in rosso.")


func deselect() -> void:
	selected = null
	reach = {}
	reach_prev = {}
	draw_highlights()
	update_abil()
	if not busy:
		lbl_info.text = HELP


func quad_tex(p: Vector3, size: float, t: Texture2D, col := Color(1, 1, 1, 1)) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.orientation = PlaneMesh.FACE_Y
	m.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = t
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
		if k.x == selected.x and k.y == selected.y:
			continue
		var q := quad_tex(cp(k.x, k.y) + Vector3(0, 0.035, 0), 0.98, tx("ui_casella_libera"), Color(1, 1, 1, 0.0))
		hl_layer.add_child(q)
		var tw := q.create_tween()
		tw.tween_property(q.material_override, "albedo_color:a", 0.95, 0.18)
	var ring := quad_tex(cp(selected.x, selected.y) + Vector3(0, 0.04, 0), 1.1, tx("ui_anello_selezione"))
	hl_layer.add_child(ring)
	var rt := ring.create_tween().set_loops()
	rt.tween_property(ring, "scale", Vector3(1.08, 1, 1.08), 0.55).set_trans(Tween.TRANS_SINE)
	rt.tween_property(ring, "scale", Vector3(0.96, 1, 0.96), 0.55).set_trans(Tween.TRANS_SINE)
	for c in barrel_targets(selected):
		var bt := quad_tex(cp(c.x, c.y) + Vector3(0, 0.045, 0), 1.05, tx("ui_casella_attacco"))
		hl_layer.add_child(bt)
		for k in blast_all(c).keys():
			if k != c:
				hl_layer.add_child(quad_tex(cp(k.x, k.y) + Vector3(0, 0.042, 0), 0.96, tx("ui_casella_pericolo"), Color(1, 1, 1, 0.45)))
	for e in targets_of(selected):
		var t := quad_tex(cp(e.x, e.y) + Vector3(0, 0.045, 0), 1.05, tx("ui_casella_attacco"))
		hl_layer.add_child(t)
		var bow: bool = dist_u(selected, e) > rg_eff(selected, e) and bal_hits(selected, e)
		var dv: int = BAL_DMG if bow else dmg(selected, e)
		var dl := Label3D.new()
		dl.text = "KO" if dv >= int(e.hp) else "−%d" % dv
		dl.font = font
		dl.font_size = 64
		dl.pixel_size = 0.0075
		dl.outline_size = 18
		dl.modulate = Color(1, 0.86, 0.3) if dv >= int(e.hp) else Color(1, 0.55, 0.45)
		dl.outline_modulate = Color(0.2, 0.03, 0.02)
		dl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		dl.no_depth_test = true
		dl.render_priority = 12
		dl.outline_render_priority = 11
		dl.position = cp(e.x, e.y) + Vector3(0, 1.45 + (TOWER_H if towers.has(Vector2i(e.x, e.y)) else 0.0), 0.2)
		hl_layer.add_child(dl)
		var tw2 := t.create_tween().set_loops()
		tw2.tween_property(t.material_override, "albedo_color:a", 0.45, 0.4)
		tw2.tween_property(t.material_override, "albedo_color:a", 1.0, 0.4)


static var tile_tex: ImageTexture = null


# casella bianca con bordo più forte, da colorare
func _tile_tex() -> ImageTexture:
	if tile_tex == null:
		var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		im.fill(Color(1, 1, 1, 0.62))
		for i in 32:
			for k in 2:
				for q in [Vector2i(i, k), Vector2i(i, 31 - k), Vector2i(k, i), Vector2i(31 - k, i)]:
					im.set_pixel(q.x, q.y, Color(1, 1, 1, 1))
		tile_tex = ImageTexture.create_from_image(im)
	return tile_tex


# dove può muoversi (rosso pieno) e colpire (rosso chiaro) il nemico toccato
func draw_threat(e: Dictionary) -> void:
	var rc: Dictionary = dijkstra(e, true).dist
	var hit := {}
	for c in rc.keys():
		var pb := {"x": c.x, "y": c.y, "t": e.t, "o": e.o}
		var mr := int(UT[e.t].rg) + 1
		for dy in range(-mr, mr + 1):
			for dx in range(-mr, mr + 1):
				var k := Vector2i(c.x + dx, c.y + dy)
				if rc.has(k) or hit.has(k) or k.x < 0 or k.y < 0 or k.x >= W or k.y >= H or tile(k.x, k.y) in ["M", "V", "L"]:
					continue
				if absi(dx) + absi(dy) <= rg_eff(pb, {"x": k.x, "y": k.y}):
					hit[k] = true
	for k in rc.keys():
		if k != Vector2i(e.x, e.y):
			hl_layer.add_child(quad_tex(cp(k.x, k.y) + Vector3(0, 0.036, 0), 0.94, _tile_tex(), Color(0.95, 0.16, 0.1, 0.62)))
	for k in hit.keys():
		hl_layer.add_child(quad_tex(cp(k.x, k.y) + Vector3(0, 0.036, 0), 0.94, _tile_tex(), Color(1, 0.5, 0.35, 0.3)))
	hl_layer.add_child(quad_tex(cp(e.x, e.y) + Vector3(0, 0.04, 0), 1.1, tx("ui_anello_selezione"), Color(1, 0.45, 0.4)))


# ---------------------------------------------------------------- animazioni di azione
func move_unit(u: Dictionary, x: int, y: int, path: Array) -> void:
	busy = true
	hl_layer.visible = false
	play("move")
	u["anim"] = true
	u.x = x
	u.y = y
	if not crumb.is_empty() and u.t != "D":
		for pc in path:
			if crumb.has(pc) and int(crumb[pc]) == 0:
				crumb[pc] = 1
				world.crumb_state(pc, 1)
	if int(LV.rules.get("crack", 0)) > 0:
		for i in range(1, path.size()):
			var wk: Vector2i = path[i]
			if tile(wk.x, wk.y) == "=" and not draws.has(wk):
				wear[wk] = int(wear.get(wk, 0)) + 1
		update_wear_labels()
	var vor_to = null
	var lastc := Vector2i(u.x, u.y)
	if spk.has(lastc) and spk[lastc].k == "ice" and path.size() > 1:
		var pv: Vector2i = path[path.size() - 2]
		var dxs: int = signi(u.x - pv.x)
		var dys: int = signi(u.y - pv.y)
		var slid := 0
		for i in 3:
			if not (spk.has(Vector2i(u.x, u.y)) and spk[Vector2i(u.x, u.y)].k == "ice"):
				break
			var nx: int = u.x + dxs
			var ny: int = u.y + dys
			if nx < 0 or ny < 0 or nx >= W or ny >= H or not walkable(nx, ny) or unit_at(nx, ny) != null:
				break
			u.x = nx
			u.y = ny
			path.append(Vector2i(nx, ny))
			slid += 1
		if slid > 0:
			float_text("Scivola!", u.x, u.y, Color(0.75, 0.92, 1))
	lastc = Vector2i(u.x, u.y)
	if spk.has(lastc) and spk[lastc].k == "vor":
		for k in spk.keys():
			if k != lastc and spk[k].k == "vor" and spk[k].id == spk[lastc].id and unit_at(k.x, k.y) == null:
				vor_to = k
	var n: Node3D = u.node
	var spr: Sprite3D = n.get_node("spr")
	spr.scale = Vector3.ONE
	if spr.position.y > 0.1 and not towers.has(Vector2i(u.x, u.y)):
		update_unit_visual(u)
	for i in range(1, path.size()):
		var a: Vector3 = cp(path[i - 1].x, path[i - 1].y)
		var b: Vector3 = cp(path[i].x, path[i].y)
		var tw := create_tween()
		tw.tween_method(func(t: float):
			if is_instance_valid(u.node):
				u.node.position = a.lerp(b, t) + Vector3(0, sin(t * PI) * 0.18, 0), 0.0, 1.0, 0.17)
		await tw.finished
		if not is_instance_valid(u.node):
			hl_layer.visible = true
			busy = enemy_turn
			return
		n.position = b
	if vor_to != null:
		u.x = vor_to.x
		u.y = vor_to.y
		n.position = cp(vor_to.x, vor_to.y)
		float_text("Vortice!", vor_to.x, vor_to.y, Color(0.85, 0.72, 1))
		await get_tree().create_timer(0.25).timeout
	u["anim"] = false
	if towers.has(Vector2i(u.x, u.y)):
		update_unit_visual(u)
	hl_layer.visible = true
	busy = enemy_turn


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
	l.position = cp(x, y) + Vector3(0, 1.3, 0)
	fx_layer.add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y + 0.8, 0.9)
	tw.tween_property(l, "modulate:a", 0.0, 0.45).set_delay(0.45)
	tw.chain().tween_callback(l.queue_free)


func fx_sprite(tname: String, p: Vector3, size: float, dur: float, grow := 1.6) -> void:
	var s := Sprite3D.new()
	s.texture = tx(tname)
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.no_depth_test = true
	s.render_priority = 8
	s.pixel_size = size / float(s.texture.get_width())
	s.position = p
	s.scale = Vector3(0.4, 0.4, 0.4)
	fx_layer.add_child(s)
	var tw := s.create_tween()
	tw.set_parallel(true)
	tw.tween_property(s, "scale", Vector3(grow, grow, grow), dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "modulate:a", 0.0, dur * 0.6).set_delay(dur * 0.4)
	tw.chain().tween_callback(s.queue_free)


# il colpo a distanza si vede volare: frecce, dardi, magie, sassi
func fire_shot(a: Dictionary, d: Dictionary) -> void:
	if not is_instance_valid(a.node) or not is_instance_valid(d.node):
		return
	var up := Vector3(0, 0.55, 0)
	var k: String = "freccia" if a.t in ["A", "B", "E", "G", "L"] else ("sasso" if a.t in ["Q", "T", "Z", "C"] else "magia")
	await world.shot(a.node.position + up + Vector3(0, TOWER_H if towers.has(Vector2i(a.x, a.y)) else 0.0, 0), d.node.position + up, k)


func hit_anim(u: Dictionary, push := Vector3.ZERO) -> void:
	if not is_instance_valid(u.node):
		return
	var n: Node3D = u.node
	var s: Sprite3D = n.get_node("spr")
	var tw := s.create_tween()
	tw.tween_property(s, "modulate", Color(1, 0.45, 0.4), 0.08)
	tw.tween_property(s, "modulate", Color(1, 1, 1), 0.18)
	fx_sprite("eff_colpo", cp(u.x, u.y) + Vector3(0, 0.55, 0), 0.9, 0.35)
	shake = maxf(shake, 0.12)
	play("hit")
	if push != Vector3.ZERO and not u.get("anim", false):
		var p0 := cp(u.x, u.y)
		var kt2 := n.create_tween()
		kt2.tween_property(n, "position", p0 + push * 0.2, 0.06).set_ease(Tween.EASE_OUT)
		kt2.tween_property(n, "position", p0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func do_attack(a: Dictionary, d: Dictionary) -> void:
	if not is_instance_valid(a.node) or not is_instance_valid(d.node):
		return
	busy = true
	hl_layer.visible = false
	var an: Node3D = a.node
	a["anim"] = true
	var from: Vector3 = an.position
	var far: bool = dist_u(a, d) > 1
	var dirv := (cp(d.x, d.y) - from).normalized() * (0.08 if far else 0.24)
	var tw := create_tween()
	tw.tween_property(an, "position", from - dirv * 0.5, 0.08)
	tw.tween_property(an, "position", from + dirv, 0.07).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if not far:
		tw.tween_callback(func(): world.slash(from, dirv.normalized()))
	tw.tween_property(an, "position", from, 0.12)
	await tw.finished
	a["anim"] = false
	if far:
		await fire_shot(a, d)
	var dm := dmg(a, d)
	var ak: String = str(a.get("arm", ""))
	var nocounter := false
	if ak != "":
		a.erase("arm")
		match ak:
			"A":
				dm += 2
			"K":
				dm += 3
				nocounter = true
			"B":
				dm += 3
			"W":
				dm += 1
				d["stun"] = true
				float_text("Stordito!", d.x, d.y, Color(0.8, 0.9, 1))
		float_text(str(AB[ak].n) + "!", a.x, a.y, Color(1, 0.9, 0.5))
	dm = max(1, dm - int(d.get("shield", 0)))
	d.hp -= dm
	if d.has("vip") and d.o == 0:
		vip_hit += 1
	float_text("−%d" % dm, d.x, d.y, Color(1, 0.55, 0.48))
	if d.hp <= 0:
		shake = 0.22
	hit_anim(d, dirv.normalized())
	await get_tree().create_timer(0.35).timeout
	if d.hp <= 0:
		kill(d)
		if a.o == 0 and d.o == 1:
			kt[a.t] = int(kt.get(a.t, 0)) + 1
		if a.t == "C" and a.hp > 0:
			var hn: int = mini(3, mhp(a) - a.hp)
			if hn > 0:
				a.hp += hn
				float_text("+%d (banchetto)" % hn, a.x, a.y, Color(0.55, 0.95, 0.6))
				update_unit_visual(a)
	else:
		update_unit_visual(d)
		boss_phase(d)
		if dist_u(a, d) <= rg_eff(d, a) and not nocounter:
			var c: int = maxi(1, counter(d, a) - int(a.get("shield", 0)))
			if dist_u(a, d) > 1:
				await fire_shot(d, a)
			else:
				world.slash(cp(d.x, d.y), -dirv.normalized(), Color(1, 0.8, 0.6))
			a.hp -= c
			if a.has("vip"):
				vip_hit += 1
			float_text("−%d" % c, a.x, a.y, Color(1, 0.75, 0.45))
			hit_anim(a, -dirv.normalized())
			await get_tree().create_timer(0.35).timeout
			if a.hp <= 0:
				kill(a)
				if d.o == 0 and a.o == 1:
					kt[d.t] = int(kt.get(d.t, 0)) + 1
			else:
				update_unit_visual(a)
				boss_phase(a)
	update_stations()
	update_pads()
	hl_layer.visible = true
	busy = enemy_turn


# ---------------------------------------------------------------- mosse dei boss
# Ogni boss ha la sua: le caselle viola si vedono un turno prima, così c'è tempo di spostarsi.
# giro = intorno a lui; mira = sulle tue pedine; fila = righe o colonne intere
const BOSSM := {
	"Capitano Burrasca": ["Spazzata", "giro", 1, 2],
	"Il Troll del ponte": ["Colpo a terra", "giro", 1, 3],
	"Signora della Nebbia": ["Maledizione", "mira", 2, 2],
	"Il Gigante di cenere": ["Colpo a terra", "giro", 1, 3],
	"Re del Vulcano": ["Pioggia di lava", "mira", 3, 3],
	"Ammiraglio Fulmine": ["Fulmini", "mira", 3, 3],
	"Druido Antico": ["Radici", "mira", 3, 2],
	"Regina del Gelo": ["Lama di ghiaccio", "fila", 1, 3],
	"Signore dei Tuoni": ["Tuoni", "mira", 4, 3],
	"Il Principe delle Maree": ["Onda", "fila", 1, 3],
	"Re delle Maree": ["Onda", "fila", 2, 3],
	"Il Gigante dei tizzoni": ["Colpo a terra", "giro", 1, 4],
	"Titano di Magma": ["Terremoto", "giro", 2, 3],
	"Generale Bora": ["Raffica", "fila", 2, 3],
	"Signore dei Venti": ["Tempesta", "tutto", 2, 3],
}
const BOSSC := Color(0.78, 0.2, 0.95, 0.55)
var bm_now := {}


func the_boss() -> Variant:
	for u in units:
		if u.o == 1 and u.has("boss"):
			return u
	return null


func boss_cells(b: Dictionary, kind: String, n: int) -> Array:
	var out := []
	var mine := units.filter(func(u): return u.o == 0)
	if mine.is_empty():
		return out
	if kind == "tutto":
		kind = ["fila", "mira", "giro"][(round_n / 3) % 3]
		n = {"fila": 2, "mira": 4, "giro": 2}[kind]
	match kind:
		"giro":
			for dy in range(-n, n + 1):
				for dx in range(-n, n + 1):
					if (dx != 0 or dy != 0) and (n == 1 or absi(dx) + absi(dy) <= n + 1):
						out.append(Vector2i(b.x + dx, b.y + dy))
		"mira":
			mine.sort_custom(func(p, q): return dist_u(p, b) < dist_u(q, b))
			for i in mini(n, mine.size()):
				var c := Vector2i(mine[i].x, mine[i].y)
				var add := [c]
				if int(LV.world) >= 4:
					add.append_array([c + Vector2i(1, 0), c + Vector2i(-1, 0), c + Vector2i(0, 1), c + Vector2i(0, -1)])
				for k in add:
					if not out.has(k):
						out.append(k)
		"fila":
			var cnt := {}
			for u in mine:
				cnt[["r", u.y]] = int(cnt.get(["r", u.y], 0)) + 1
				cnt[["c", u.x]] = int(cnt.get(["c", u.x], 0)) + 1
			var ks := cnt.keys()
			ks.sort_custom(func(p, q): return cnt[p] > cnt[q])
			for i in mini(n, ks.size()):
				for j in (W if ks[i][0] == "r" else H):
					var c2 := Vector2i(j, ks[i][1]) if ks[i][0] == "r" else Vector2i(ks[i][1], j)
					if not out.has(c2):
						out.append(c2)
	return out.filter(func(c): return c.x >= 0 and c.y >= 0 and c.x < W and c.y < H and not tile(c.x, c.y) in ["M", "V"])


func boss_clear() -> void:
	bm_now = {}
	world.set_mark("boss", [], BOSSC)


func boss_end() -> void:
	if goal_t != "boss" or over:
		return
	var bv: Variant = the_boss()
	var b: Dictionary = bv if bv != null else {}
	if b.is_empty() or not BOSSM.has(str(b.get("name", ""))):
		if not bm_now.is_empty():
			boss_clear()
		return
	var mv: Array = BOSSM[str(b.name)]
	if not bm_now.is_empty():
		var cells: Array = bm_now.cells
		boss_clear()
		show_banner(str(mv[0]) + "!")
		play("alarm")
		Shared.vibra(50)
		world.strike(cells)
		shake_cam()
		await get_tree().create_timer(0.55).timeout
		var hits := 0
		for u in units.duplicate():
			if u.o == 0 and cells.has(Vector2i(u.x, u.y)):
				hits += 1
				env_damage(u, maxi(1, int(mv[3]) + (1 if diff == 2 else 0) - (1 if diff == 0 else 0) - int(u.get("shield", 0))))
		if str(b.name) == "Druido Antico" and hits > 0:
			b.hp = mini(mhp(b), b.hp + hits * 2)
			float_text("+%d" % (hits * 2), b.x, b.y, Color(0.6, 1, 0.6))
			update_unit_visual(b)
		if hits == 0:
			float_text("Schivato!", b.x, b.y, Color(0.75, 1, 0.75))
		check_end()
		b["bcd"] = round_n + (1 if b.get("p2", false) else 2)
		return
	# si prepara: solo se la battaglia con lui è cominciata
	if round_n < int(b.get("bcd", 0)):
		return
	var wk := int(b.get("wake", 4)) + 1
	if b.hp >= mhp(b) and not units.any(func(u): return u.o == 0 and dist_u(u, b) <= wk):
		return
	var cl := boss_cells(b, str(mv[1]), int(mv[2]))
	if cl.is_empty():
		return
	bm_now = {"cells": cl}
	world.set_mark("boss", cl, BOSSC)
	float_text(str(mv[0]) + "...", b.x, b.y, Color(0.95, 0.7, 1))
	play("alarm")
	tip_once("bossm", "Il boss prepara una mossa: spostati dalle caselle viola prima di finire il turno.")


func boss_hint(u: Dictionary) -> String:
	if BOSSM.has(str(u.get("name", ""))):
		return "Mossa: %s. Spostati dalle caselle viola!" % str(BOSSM[str(u.name)][0])
	return "Rosso: dove può arrivare e colpire."


# a metà vita chiama rinforzi accanto a sé
func boss_call(b: Dictionary) -> void:
	var w := int(LV.world)
	var n := (0 if w == 1 else (1 if w <= 4 else 2)) + (1 if diff == 2 else 0) - (1 if diff == 0 else 0)
	var kinds := []
	for q in LV.e:
		if not (q.size() > 3 and q[3].has("boss")) and str(q[0]) != "H" and not kinds.has(q[0]):
			kinds.append(q[0])
	if kinds.is_empty():
		return
	for i in n:
		var c = free_near(Vector2i(b.x, b.y))
		if c == null or dist_u(b, {"x": c.x, "y": c.y}) > 4:
			return
		spawn(str(kinds[i % kinds.size()]), 1, c.x, c.y, {"mode": "hunt"}, true, -1, true, true)


func boss_phase(b: Dictionary) -> void:
	if not b.has("boss") or b.o != 1 or b.get("p2", false) or b.hp <= 0 or b.hp * 2 > mhp(b) or level_id == "1-1":
		return
	b["p2"] = true
	b["ba"] = int(b.get("ba", 0)) + 1
	b["bm"] = int(b.get("bm", 0)) + 1
	float_text("Furia!", b.x, b.y, Color(1, 0.45, 0.35))
	show_banner("Il boss si infuria!")
	play("alarm")
	var nm := str(b.get("name", b.get("spr", "")))
	var k := "pioggia"
	if nm.contains("Vent") or nm.contains("Bora") or nm.contains("Vulcan") or nm.contains("Magma") or nm.contains("Cenere"):
		k = "vento"
	elif nm.contains("Gelo"):
		k = "gelo"
	elif nm.contains("Nebbia"):
		k = "nebbia"
	var ix := mini(round_n, wx.size() - 1)
	wx[ix] = {"t": k, "d": ["N", "E", "S", "O"][randi() % 4]}
	update_unit_visual(b)
	boss_call(b)
	tip_once("p2", "A metà vita il boss si infuria: +1 attacco, +1 passo, chiama le guardie e cambia il meteo.")


# imprese, missioni e forzieri diventati pronti durante la partita: avviso subito, senza fermare il gioco
var kills_sv := 0
var news_t := 0.0


func news_check() -> void:
	if bool(LV.get("tut", false)):
		return
	var c := Shared.load_save()
	# le uccisioni di questa partita contano subito: se servono a un'impresa vengono salvate ora
	if kills > kills_sv and not over:
		var k0 := int(c.get_value("stats", "kills", 0))
		var dn := kills - kills_sv
		var hit := Shared.ACH.any(func(a): return a[3] == "kills" and k0 < int(a[4]) and k0 + dn >= int(a[4]))
		if hit or Shared.dm_def_kills(c, dn):
			kills_sv = kills
			Shared.stat_add("kills", dn)
			c = Shared.load_save()
	Avviso.manda(self, Shared.novita(c))


func kill(u: Dictionary) -> void:
	if not units.has(u):
		return
	if u.o == 0:
		lost += 1
	else:
		kills += 1
		news_check.call_deferred()
	units.erase(u)
	if selected != null and selected.id == u.id:
		deselect()
	play("kill")
	var n: Node3D = u.node
	var s: Sprite3D = n.get_node("spr")
	fx_sprite("eff_fumo", cp(u.x, u.y) + Vector3(0, 0.5, 0), 1.4, 0.7, 1.4)
	var tw := s.create_tween()
	tw.set_parallel(true)
	tw.tween_property(s, "modulate:a", 0.0, 0.4)
	tw.tween_property(s, "scale", Vector3(1.0, 0.2, 1.0), 0.4)
	tw.chain().tween_callback(n.queue_free)


func check_end() -> void:
	if over:
		return
	if tut_on and tut_i < TUT.size() - 2:
		return
	carry_check()
	if over:
		return
	if stealth_n > 0:
		for p in units:
			if p.o == 0:
				for e in units:
					if e.o == 1 and dist_u(p, e) <= stealth_n:
						finish(false, "Sei stato scoperto: le guardie hanno dato l'allarme.")
						return
	if not units.any(func(u): return u.o == 0):
		finish(false, "Tutte le tue unità sono cadute.")
		return
	if vip_id != 0 and not units.any(func(u): return u.id == vip_id):
		finish(false, vip_name + " è caduto: la missione è fallita.")
		return
	if goal_t == "reach":
		var gall: bool = bool(LV.goal.get("all", false))
		for u in units:
			if u.o == 0 and (vip_id == 0 or u.id == vip_id):
				for c in LV.goal.cells:
					if int(c[0]) == u.x and int(c[1]) == u.y:
						if gall:
							var gk := "%d,%d" % [u.x, u.y]
							if not got.has(gk):
								got.append(gk)
								float_text("Forziere %d/%d" % [got.size(), LV.goal.cells.size()], u.x, u.y, Color(1, 0.9, 0.5))
								if bool(LV.goal.get("hidden", false)):
									world.add_goal(Vector2i(u.x, u.y), "forziere")
								world.take_goal(Vector2i(u.x, u.y))
								play("forz_apri")
								Shared.vibra(60)
						else:
							finish(true, (vip_name if vip_id != 0 else "La squadra") + " è arrivato a destinazione.")
							return
		if gall and got.size() >= LV.goal.cells.size():
			finish(true, "Hai trovato tutti i forzieri.")
			return
	if goal_t == "boss" and not units.any(func(u): return u.o == 1 and u.has("boss")):
		finish(true, "Il boss è stato sconfitto.")
		return
	if goal_t == "elim" and not units.any(func(u): return u.o == 1) and not waves.any(func(w): return not w.done):
		finish(true, "Tutti i nemici sono stati sconfitti.")


func update_stations() -> void:
	if stations.size() > 1 and stations.all(func(s): var uu = unit_at(s.x, s.y); return uu != null and uu.o == 0):
		held_all = true
	for s in stations:
		var u = unit_at(s.x, s.y)
		world.set_station_owner(s, u.o if u != null else -1)


# ---------------------------------------------------------------- turno del computer
func end_turn() -> void:
	busy = true
	rep_snap("Tuo turno")
	history.clear()
	set_btn(btn_undo, false)
	deselect()
	lbl_info.text = "Turno del computer. Guarda cosa fa, poi tocca a te."
	set_enemy_turn(true)
	show_banner("Turno del computer")
	await get_tree().create_timer(0.7).timeout
	for f in units.filter(func(u): return u.o == 0 and u.has("follow")):
		await follow_step(f)
		check_end()
		if over:
			return
	if e_rec:
		await enemy_recruit()
	heal_side(1)
	for tr in units.filter(func(u): return u.t == "T" and u.o == 1 and u.hp < mhp(u)):
		tr.hp = min(mhp(tr), tr.hp + 2)
		float_text("+2", tr.x, tr.y, Color(0.6, 1, 0.6))
		update_unit_visual(tr)
	for e in units.duplicate():
		if over:
			return
		if e.o != 1 or not units.has(e) or e.done:
			continue
		if not vm.is_empty() and vm.has(e.y * 100 + e.x):
			continue
		if e.get("stun", false):
			e.erase("stun")
			float_text("Stordito", e.x, e.y, Color(0.8, 0.9, 1))
			continue
		if randf() < ai_skip and not e.has("vip"):
			continue
		await ai_unit(e)
	if over:
		return
	if weather == "vento":
		await wind_push()
		if over:
			return
	await cur_end()
	update_stations()
	update_pads()
	await volcano_end()
	await dragon_end()
	await boss_end()
	if over:
		return
	crack_end()
	if base_fall:
		var bu = unit_at(bases[0].x, bases[0].y)
		if bu != null and bu.o == 1:
			finish(false, "Il nemico ha conquistato la tua base.")
			return
	check_end()
	if over:
		return
	if goal_t == "stations":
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
	var inc := 1
	for s in stations:
		var su = unit_at(s.x, s.y)
		if su != null and su.o == 0:
			inc += 1
	coins += inc
	ecoins += 1
	if round_n >= ROUNDS:
		if goal_t == "survive":
			finish(true, "Hai resistito per %d round." % ROUNDS)
		else:
			finish(false, "Il tempo è scaduto.")
		return
	wildfire_end()
	rep_snap("Turno nemico")
	round_n += 1
	for u in units:
		u.done = u.has("follow") or u.has("capt")
		u.moved = u.has("follow") or u.has("capt")
		u["howl"] = round_n >= 4 and round_n % 4 == 0 and u.t == "U"
		update_unit_visual(u)
	for u in units:
		if u.o == 0:
			for k in ["bm", "tb", "shield"]:
				u.erase(k)
	heal_side(0)
	busy = false
	set_enemy_turn(false)
	apply_round_weather()
	wind_round()
	wildfire_round()
	tide_round()
	draw_round()
	ebb_round()
	crumble_round()
	raft_round()
	flood_round()
	gelo_shore()
	spawn_waves()
	rf_make()
	refresh()
	deselect()
	show_banner("Round %d" % round_n)
	refresh_visibility()
	if level_id == "inf":
		rf = null
	if level_id == "inf" and round_n % 4 == 0:
		await get_tree().create_timer(0.9).timeout
		open_relic()
	if rf != null:
		await get_tree().create_timer(0.9).timeout
		open_rf()


# durante il turno del computer «Fine turno» diventa «Veloce»: la scelta resta per i turni dopo
const FAST_K := 2.4
var enemy_turn := false
var turn_ms := -10000
static var fast := false


func set_enemy_turn(on: bool) -> void:
	if on == enemy_turn:
		return
	enemy_turn = on
	if not on:
		turn_ms = Time.get_ticks_msec()
	if fast:
		Engine.time_scale = FAST_K if on else 1.0
	set_btn(btn_end, true)
	end_label()


func end_label() -> void:
	(btn_end.get_node("txt") as Label).text = "Fine turno" if not enemy_turn else ("▶▶ Veloce" if fast else "▶ Normale")


func _exit_tree() -> void:
	Engine.time_scale = 1.0


# telefoni che faticano: si abbassa un po' solo la risoluzione del 3D, mai i menu e le scritte
var perf_t := 0.0
var perf_n := 0
var perf_step := 0


func perf_tick(delta: float) -> void:
	if not started or Engine.max_fps != 60 or delta > 0.5 or perf_step >= 3:
		return
	perf_t += delta / maxf(0.01, Engine.time_scale)
	perf_n += 1
	if perf_t < 5.0:
		return
	var fps := perf_n / perf_t
	perf_t = 0.0
	perf_n = 0
	if fps < 36.0:
		perf_step += 1
		var v := get_viewport()
		v.scaling_3d_scale = maxf(0.6, v.scaling_3d_scale - 0.13)
		var c := ConfigFile.new()
		c.load("user://settings.cfg")
		c.set_value("gfx", "scale", v.scaling_3d_scale)
		c.save("user://settings.cfg")


func follow_step(u: Dictionary) -> void:
	var g: Array = LV.goal.cells[0]
	var dm := dist_map(Vector2i(int(g[0]), int(g[1])))
	var allies := units.filter(func(a): return a.o == 0 and a.id != u.id and not a.has("follow"))
	var du: int = dm.get(Vector2i(u.x, u.y), 99)
	var front := du
	var lead = null
	var lbest := 999
	for a in allies:
		var da: int = dm.get(Vector2i(a.x, a.y), 99)
		front = min(front, da) if lead != null else da
		var md_: int = abs(a.x - int(g[0])) + abs(a.y - int(g[1]))
		if md_ < lbest:
			lbest = md_
			lead = a
	var near := allies.filter(func(a): return dm.get(Vector2i(a.x, a.y), 99) <= du + 1)
	if near.is_empty():
		near = allies
	var foes := units.filter(func(e): return e.o == 1)
	var r := dijkstra(u, true)
	var best := Vector2i(u.x, u.y)
	var bs := -1e9
	# traguardo a portata e scorta vicina: ci entra (altrimenti si fermerebbe sempre una casella prima)
	var gcell := Vector2i(int(g[0]), int(g[1]))
	var finish_now: bool = r.dist.has(gcell) and unit_at(gcell.x, gcell.y) == null and front <= 2
	if finish_now:
		best = gcell
		bs = 1e9
	for c in r.dist.keys():
		if finish_now:
			break
		var d: int = dm.get(c, 99)
		var sc := -float(max(0, d - (front + 1))) * 1.5 - float(max(0, (front + 1) - d)) * 3.0
		for p in pads:
			if p.x == c.x and p.y == c.y:
				sc -= 0.6
		for e in foes:
			if abs(c.x - e.x) + abs(c.y - e.y) <= int(UT[e.t].mv) + int(UT[e.t].rg):
				sc -= float(atk_of(e)) * float(e.hp) / float(mhp(e)) * 1.2
		if near.size() > 0:
			var mn := 99
			for a in near:
				mn = min(mn, abs(a.x - c.x) + abs(a.y - c.y))
			sc -= float(max(0, mn - 2)) * 2.0
		if front >= 60 and lead != null:
			sc -= float(abs(c.x - lead.x) + abs(c.y - lead.y)) * 0.8
		# non si ferma su un ponte marcio: potrebbe cedere proprio sotto di lui
		if int(LV.rules.get("crack", 0)) > 0 and tile(c.x, c.y) == "=" and int(wear.get(c, 0)) + 1 >= int(LV.rules.crack):
			sc -= 9.0
		sc -= float(r.dist[c]) * 0.05
		if sc > bs:
			bs = sc
			best = c
	if best != Vector2i(u.x, u.y):
		await move_unit(u, best.x, best.y, path_to(r.prev, Vector2i(u.x, u.y), best))
		update_pads()
		update_stations()
	u.moved = true
	u.done = true
	update_unit_visual(u)
	refresh()


func enemy_recruit() -> void:
	if round_n < 2 or ecoins < 3 or randf() > ai_rec:
		return
	if units.filter(func(u): return u.o == 1).size() >= maxu:
		return
	var b: Vector2i = bases[1]
	if unit_at(b.x, b.y) != null:
		return
	var pool: Array = []
	for t in allow:
		if UT[t].cost <= ecoins and t != "W":
			pool.append(t)
	if pool.is_empty():
		return
	var t: String = pool[randi() % pool.size()]
	ecoins -= int(UT[t].cost)
	spawn(t, 1, b.x, b.y, {}, true, -1, true, true)
	float_text("Rinforzi!", b.x, b.y, Color(1, 0.85, 0.5))
	await get_tree().create_timer(0.5).timeout


func ab_left(u: Dictionary) -> int:
	if not AB.has(u.t) or u.o != 0:
		return 99
	if not u.has("abR"):
		return 0
	return max(0, int(AB[u.t].cd) - (round_n - int(u.abR)))


func ab_world_ok() -> bool:
	return int(LV.world) >= 2


func ab_can(u: Dictionary) -> bool:
	if not ab_world_ok() or not AB.has(u.t) or u.o != 0 or u.done or u.has("follow") or u.has("arm"):
		return false
	if ab_left(u) > 0:
		return false
	if u.t == "E" and u.moved:
		return false
	return true


func tame_target() -> Dictionary:
	var u = selected
	if u == null or busy or over or u.o != 0 or u.done or not units.has(u) or coins < TAME_COST:
		return {}
	for e in units:
		if e.o == 1 and "OUZTQD".contains(e.t) and dist_u(u, e) == 1 and e.hp * 10 <= mhp(e) * 3 and visible_to_player(e):
			return e
	return {}


func do_tame() -> void:
	var e: Dictionary = tame_target()
	if e.is_empty():
		return
	push_history()
	coins -= TAME_COST
	e.o = 0
	e["pet"] = true
	e.hp = maxi(e.hp, int(ceil(mhp(e) * 0.4)))
	e.erase("flee")
	e.erase("mode")
	e.moved = true
	e.done = true
	selected.moved = true
	selected.done = true
	float_text("Domato!", e.x, e.y, Color(1, 0.85, 0.3))
	play("tame")
	Shared.stat_add("tamed", 1)
	update_unit_visual(e)
	update_unit_visual(selected)
	deselect()
	check_end()
	refresh()
	lbl_info.text = "%s ora combatte per te." % UT[e.t].n


func update_abil() -> void:
	if btn_tame != null:
		var tt: Dictionary = tame_target()
		btn_tame.visible = not tt.is_empty()
		if not tt.is_empty():
			tip_once("tame", "Doma: costa 3 monete; una bestia con poca vita passa dalla tua parte e ti segue nel livello dopo.")
			set_btn(btn_tame, true)
	if btn_abil == null:
		return
	var u = selected
	if u == null or u.o != 0 or not ab_world_ok() or not AB.has(u.t) or u.has("follow"):
		btn_abil.visible = false
		return
	btn_abil.visible = true
	var l: Label = btn_abil.get_node("txt")
	if u.has("arm"):
		l.text = "Pronta!"
	elif ab_left(u) > 0:
		l.text = "%s (%d)" % [AB[u.t].n, ab_left(u)]
	else:
		l.text = str(AB[u.t].n)
	set_btn(btn_abil, ab_can(u))


func use_ab(u: Dictionary) -> void:
	if not ab_can(u):
		if u.has("arm"):
			lbl_info.text = "%s è già pronto: attacca!" % AB[u.t].n
		elif ab_left(u) > 0:
			lbl_info.text = "%s sarà pronto tra %d round." % [AB[u.t].n, ab_left(u)]
		elif u.t == "E" and u.moved:
			lbl_info.text = "Lo Scatto va usato prima di muoverti."
		return
	play("sel")
	history.clear()
	set_btn(btn_undo, false)
	u["abR"] = round_n
	match u.t:
		"E":
			u["bm"] = 2
		"G":
			for a in units:
				if a.o == 0 and dist_u(a, u) <= 2:
					a["tb"] = 2
					float_text("+2 attacco", a.x, a.y, Color(1, 0.8, 0.45))
		"L":
			u["shield"] = 2
		"H":
			for a in units:
				if a.o == 0 and a.id != u.id and dist_u(a, u) <= 2 and a.hp < mhp(a):
					a.hp = min(mhp(a), a.hp + 3)
					float_text("+3", a.x, a.y, Color(0.6, 1, 0.6))
					update_unit_visual(a)
		"R":
			for a in units:
				if a.o == 0 and a.id != u.id and not a.moved and dist_u(a, u) <= 2:
					a["bm"] = int(a.get("bm", 0)) + 2
					float_text("+2 passi", a.x, a.y, Color(0.8, 0.95, 1))
		_:
			u["arm"] = u.t
	float_text(str(AB[u.t].n) + "!", u.x, u.y, Color(1, 0.9, 0.5))
	select(u)
	lbl_info.text = "%s: %s" % [AB[u.t].n, AB[u.t].d]


func update_crystal() -> void:
	if item == null:
		return
	if crystal == null:
		crystal = Sprite3D.new()
		crystal.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		crystal.shaded = false
		crystal.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		crystal.pixel_size = 0.7 / 256.0
		add_child(crystal)
	var held: bool = item.held != 0
	crystal.texture = tx("cristallo_portato" if held else "cristallo_terra")
	crystal.pixel_size = (0.5 if held else 0.7) / float(crystal.texture.get_width())
	crystal.position = cp(item.x, item.y) + Vector3(0.18 if held else 0.0, 0.62 if held else 0.4, -0.05)
	crystal.visible = true
	crystal.modulate = Color(0.85, 0.6, 0.35) if str(LV.get("mk", "")) == "contrabbando" else Color(1, 1, 1)


func item_name() -> String:
	return "La cassa" if str(LV.get("mk", "")) == "contrabbando" else "Il cristallo"


func carry_check() -> void:
	if goal_t != "carry" or item == null:
		return
	if item.held != 0:
		var holder = null
		for u in units:
			if u.id == item.held and u.o == 0:
				holder = u
		if holder == null:
			item.held = 0
			float_text("%s cade" % item_name(), item.x, item.y, Color(1, 0.8, 1))
		else:
			item.x = holder.x
			item.y = holder.y
			if holder.x == bases[0].x and holder.y == bases[0].y:
				dlv += 1
				float_text("Consegnato %d/%d" % [dlv, carry_n], holder.x, holder.y, Color(1, 0.9, 0.5))
				if dlv >= carry_n:
					update_crystal()
					finish(true, "Hai consegnato tutto il carico.")
					return
				item.held = 0
				var nc: Array = LV.goal.cells[dlv % LV.goal.cells.size()]
				item.x = int(nc[0])
				item.y = int(nc[1])
	if item.held == 0:
		for u in units:
			if u.o == 0 and u.x == item.x and u.y == item.y:
				item.held = u.id
				float_text("%s preso!" % item_name(), u.x, u.y, Color(1, 0.8, 1))
				break
	update_crystal()


func draw_is_open(ph: int, r: int) -> bool:
	return ((int(floor((r - 1) / float(draw_every))) + ph) % 2) == 1


func draw_changes(r: int) -> Array:
	var out := []
	for k in draws.keys():
		if draw_is_open(int(draws[k]), r) != draw_is_open(int(draws[k]), r - 1 if r > 1 else 1) and r > 1:
			out.append(k)
	return out


func draw_round() -> void:
	if draws.is_empty():
		return
	for k in draws.keys():
		var op := draw_is_open(int(draws[k]), round_n)
		if op == draw_open.get(k, false):
			continue
		draw_open[k] = op
		if op:
			var u = unit_at(k.x, k.y)
			MAP[k.y] = MAP[k.y].substr(0, k.x) + "L" + MAP[k.y].substr(k.x + 1)
			world.set_bridge(k, false)
			float_text("Si alza!", k.x, k.y, Color(1, 0.88, 0.5))
			if u != null and u.t != "D":
				float_text("In mare!", k.x, k.y, Color(0.7, 0.85, 1))
				kill(u)
		else:
			MAP[k.y] = MAP[k.y].substr(0, k.x) + "=" + MAP[k.y].substr(k.x + 1)
			world.set_bridge(k, true)
			play("ponte")
			float_text("Si abbassa", k.x, k.y, Color(1, 0.88, 0.5))
	world.set_mark("draw", draw_changes(round_n + 1), Color(1, 0.6, 0.15, 0.4))
	check_end()


func flood_round() -> void:
	if not LV.has("flood"):
		return
	var every: int = int(LV.flood.every)
	if round_n < every or round_n % every != 0:
		return
	var row: int = H - 1 - fl_n
	if row <= int(LV.flood.get("stop", 2)):
		return
	fl_n += 1
	show_banner("Sale la marea!")
	for x in W:
		if MAP[row][x] == "V":
			continue
		MAP[row] = MAP[row].substr(0, x) + "L" + MAP[row].substr(x + 1)
		world.flood(Vector2i(x, row))
	for u in units.duplicate():
		if u.y == row and u.t != "D":
			env_damage(u, 2)
			if u.hp > 0:
				var dest = free_near(Vector2i(u.x, u.y))
				if dest != null:
					u.x = dest.x
					u.y = dest.y
					u.node.position = cp(dest.x, dest.y)
	check_end()


func raft_start(x: int, y: int) -> bool:
	for rd in LV.get("rafts", []):
		if int(rd.x) == x and int(rd.y) == y:
			return true
	return false


func set_map(c: Vector2i, ch: String) -> void:
	MAP[c.y] = MAP[c.y].substr(0, c.x) + ch + MAP[c.y].substr(c.x + 1)


func ebb_flooded(c: Vector2i, r: int) -> bool:
	var ph: int = int(floor((r - 1) / float(ebb_every))) % 2
	return ph == 1 if str(ebb[c]) == "m" else ph == 0


func raft_cell(r: Dictionary, i: int) -> Vector2i:
	return Vector2i(int(r.x0) + int(r.dx) * i, int(r.y0) + int(r.dy) * i)


func raft_plan(r: Dictionary) -> Array:
	var d: int = int(r.dir)
	var i2: int = int(r.i) + d
	if i2 < 0 or i2 > int(r.len):
		d = -d
		i2 = int(r.i) + d
	if i2 < 0 or i2 > int(r.len):
		return [int(r.i), d]
	return [i2, d]


func dyn_reset() -> void:
	ebb_every = maxi(1, int(LV.rules.get("ebb", {}).get("every", 2)))
	for c in crumb.keys():
		crumb[c] = 0
		world.crumb_reset(c)
	for c in ebb.keys():
		var fl := ebb_flooded(c, 1)
		set_map(c, "L" if fl else ".")
		if fl:
			world.flood(c)
	for r in rafts:
		if is_instance_valid(r.node):
			r.node.queue_free()
	rafts = []
	for d in LV.get("rafts", []):
		var r := {"x0": int(d.x), "y0": int(d.y), "dx": int(d.dx), "dy": int(d.dy), "len": int(d.len), "i": 0, "dir": 1}
		r["node"] = world.add_raft(Vector2i(r.x0, r.y0))
		rafts.append(r)
	dyn_marks()


func dyn_marks() -> void:
	var rm := []
	for r in rafts:
		var p := raft_plan(r)
		if p[0] != int(r.i):
			rm.append(raft_cell(r, p[0]))
	world.set_mark("raft", rm, Color(1.0, 0.85, 0.4, 0.4))
	var em := []
	if not ebb.is_empty() and round_n % ebb_every == 0:
		for c in ebb.keys():
			if ebb_flooded(c, round_n + 1) and MAP[c.y][c.x] != "L":
				em.append(c)
	world.set_mark("ebbw", em, Color(0.25, 0.6, 1.0, 0.55))


func ebb_round() -> void:
	if ebb.is_empty():
		return
	var up := false
	for c in ebb.keys():
		var fl := ebb_flooded(c, round_n)
		if fl == (MAP[c.y][c.x] == "L"):
			continue
		set_map(c, "L" if fl else ".")
		if fl:
			world.flood(c)
			up = true
			var u = unit_at(c.x, c.y)
			if u != null and u.t != "D":
				float_text("In mare!", c.x, c.y, Color(0.7, 0.85, 1))
				kill(u)
		else:
			world.unflood(c)
	if up:
		check_end()


func crumble_round() -> void:
	var any := false
	for c in crumb.keys():
		if int(crumb[c]) != 1 or unit_at(c.x, c.y) != null:
			continue
		crumb[c] = 2
		set_map(c, "L")
		world.crumb_fall(c)
		float_text("Crolla!", c.x, c.y, Color(1, 0.8, 0.5))
		any = true
	if any:
		play("hit")


func raft_round() -> void:
	for r in rafts:
		var p := raft_plan(r)
		r.dir = p[1]
		if p[0] == int(r.i):
			continue
		var from := raft_cell(r, int(r.i))
		var to := raft_cell(r, p[0])
		if unit_at(to.x, to.y) != null:
			continue
		var rider = unit_at(from.x, from.y)
		set_map(from, "L")
		set_map(to, ".")
		r.i = p[0]
		world.move_raft(r.node, to, 0.5)
		if rider != null:
			var rd: Dictionary = rider
			rd.x = to.x
			rd.y = to.y
			rd["anim"] = true
			var rn: Node3D = rd.node
			var tw := create_tween()
			tw.tween_property(rn, "position", cp(to.x, to.y), 0.5).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(func(): rd["anim"] = false)
	dyn_marks()


func conv_map(m: Array) -> Array:
	wind_br = []
	crumb = {}
	ebb = {}
	var out: Array = []
	for y in m.size():
		var row: String = m[y]
		if row.contains("k") or row.contains("m") or row.contains("n"):
			var nr := ""
			for x in row.length():
				var c1: String = row[x]
				if c1 == "k":
					crumb[Vector2i(x, y)] = 0
					c1 = "."
				elif c1 == "m" or c1 == "n":
					ebb[Vector2i(x, y)] = c1
					c1 = "."
				nr += c1
			row = nr
		if row.contains("w"):
			for x in row.length():
				if row[x] == "w":
					wind_br.append(Vector2i(x, y))
			row = row.replace("w", "q")
		out.append(row)
	for rd in LV.get("rafts", []):
		var rx: int = int(rd.x)
		var ry: int = int(rd.y)
		out[ry] = out[ry].substr(0, rx) + "." + out[ry].substr(rx + 1)
	return out


func wx_at(r: int) -> Dictionary:
	return wx[clampi(r - 1, 0, wx.size() - 1)]


func wind_round() -> void:
	if wind_br.is_empty():
		return
	var windy: bool = wx_at(round_n).t == "vento"
	var killed := false
	for k in wind_br:
		if not windy and not bridge_down.has(k):
			bridge_down[k] = true
			world.set_bridge(k, true)
		elif windy and bridge_down.has(k):
			bridge_down.erase(k)
			world.set_bridge(k, false)
			var u = unit_at(k.x, k.y)
			if u != null and u.t != "D":
				float_text("Il ponte crolla!", k.x, k.y, Color(1, 0.7, 0.5))
				kill(u)
				killed = true
	if killed:
		check_end()
	var warn: Array = []
	if wx_at(round_n + 1).t == "vento" and not windy:
		warn = wind_br.duplicate()
	world.set_wf_warn("w", warn)


func wf_next(r: int) -> Array:
	var out: Array = []
	var w: Dictionary = wx_at(r)
	if w.t == "pioggia":
		return out
	var dm := {"N": Vector2i(0, -1), "S": Vector2i(0, 1), "E": Vector2i(1, 0), "O": Vector2i(-1, 0)}
	var wd = dm.get(str(w.d)) if w.t == "vento" else null
	for k in wf.keys():
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = k + d
			if n.x < 0 or n.y < 0 or n.x >= W or n.y >= H or wf.has(n) or burnt.has(n) or out.has(n):
				continue
			var t: String = MAP[n.y][n.x]
			if t == "F" or (wd != null and d == wd and t == "."):
				out.append(n)
	return out


func wf_ignite(k: Vector2i, life: int) -> void:
	wf[k] = life
	world.fire_cell(k, true)
	float_text("Fuoco!", k.x, k.y, Color(1, 0.6, 0.3))


func wf_out(k: Vector2i) -> void:
	wf.erase(k)
	burnt[k] = true
	world.fire_cell(k, false)
	world.mark_burnt(k)
	if MAP[k.y][k.x] == "F":
		MAP[k.y] = MAP[k.y].substr(0, k.x) + "." + MAP[k.y].substr(k.x + 1)
		world.burn_tree(k)


func wildfire_round() -> void:
	var R: Dictionary = LV.rules.get("wildfire", {})
	if R.is_empty():
		return
	var lf := int(R.get("life", 3))
	if wx_at(round_n).t == "pioggia":
		for k in wf.keys():
			if (k.x + k.y) % 2 == 0:
				wf.erase(k)
				world.fire_cell(k, false)
				float_text("Spento!", k.x, k.y, Color(0.6, 0.85, 1))
			else:
				wf[k] -= 1
				if wf[k] <= 0:
					wf_out(k)
	else:
		var nx := wf_next(round_n)
		for k in wf.keys():
			wf[k] -= 1
			if wf[k] <= 0:
				wf_out(k)
		if round_n == int(R.get("from", 2)):
			for c in R.get("start", []):
				var k := Vector2i(int(c[0]), int(c[1]))
				if not burnt.has(k) and not wf.has(k):
					wf_ignite(k, lf)
		for k in nx:
			if not burnt.has(k) and not wf.has(k):
				wf_ignite(k, lf)
	var warn: Array = []
	for k in wf_next(round_n + 1):
		warn.append(k)
	if round_n + 1 == int(R.get("from", 2)):
		for c in R.get("start", []):
			warn.append(Vector2i(int(c[0]), int(c[1])))
	world.set_wf_warn("f", warn)


func wildfire_end() -> void:
	var D := int(LV.rules.get("wildfire", {}).get("dmg", 2))
	for k in wf.keys():
		var u = unit_at(k.x, k.y)
		if u != null and u.t != "D" and u.t != "Q":
			float_text("Bruciato! -%d" % D, k.x, k.y, Color(1, 0.6, 0.3))
			env_damage(u, D)


func tide_round() -> void:
	var any := false
	for k in tide.keys():
		if tide_done.has(k) or int(tide[k]) != round_n:
			continue
		tide_done[k] = true
		var u = unit_at(k.x, k.y)
		MAP[k.y] = MAP[k.y].substr(0, k.x) + "L" + MAP[k.y].substr(k.x + 1)
		world.flood(k)
		any = true
		if u != null and u.t != "D":
			float_text("In mare!", k.x, k.y, Color(0.7, 0.85, 1))
			kill(u)
	if any:
		show_banner("Sale la marea!")
		check_end()
	world.set_tide_warn(tide, tide_done, round_n)


func cur_end() -> void:
	if curs.is_empty() and spk.is_empty():
		return
	for u in units.duplicate():
		var lk := Vector2i(u.x, u.y)
		if spk.has(lk) and spk[lk].k == "lava" and u.t != "D" and u.t != "Q":
			env_damage(u, 1)
	var DIRC := {"E": Vector2i(1, 0), "O": Vector2i(-1, 0), "W": Vector2i(-1, 0), "N": Vector2i(0, -1), "S": Vector2i(0, 1)}
	var moved_any := false
	for u in units.duplicate():
		var k := Vector2i(u.x, u.y)
		if not curs.has(k) or u.t == "D":
			continue
		var d: Vector2i = DIRC.get(curs[k], Vector2i.ZERO)
		var nx: int = u.x + d.x
		var ny: int = u.y + d.y
		if nx < 0 or ny < 0 or nx >= W or ny >= H:
			continue
		if sea and weather != "gelo" and tile(nx, ny) == "L":
			float_text("In mare!", u.x, u.y, Color(0.7, 0.85, 1))
			kill(u)
		elif walkable(nx, ny) and unit_at(nx, ny) == null:
			u.x = nx
			u.y = ny
			moved_any = true
			var tw := create_tween()
			tw.tween_property(u.node, "position", cp(nx, ny), 0.35).set_trans(Tween.TRANS_SINE)
			float_text("Corrente", nx, ny, Color(0.65, 0.88, 1))
	if moved_any:
		await get_tree().create_timer(0.5).timeout
	check_end()


func pick_cost() -> int:
	var c := 0
	for t in pick_sel.keys():
		c += int(pick_sel[t]) * int(UT[t].cost)
	return c


func pick_count() -> int:
	var n := 0
	for t in pick_sel.keys():
		n += int(pick_sel[t])
	return n


func show_pick() -> void:
	for c in overlay.get_children():
		c.queue_free()
	overlay.visible = true
	var dim := ColorRect.new()
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0, 0.05, 0.08, 0.7)
	dim.size = Vector2(411, 891)
	overlay.add_child(dim)
	panel(overlay, "ui_pannello_info", Rect2(14, 110, 383, 660), 40)
	label(overlay, "Scegli le tue truppe", Rect2(24, 124, 363, 40), 28, Color(1, 0.9, 0.5))
	var cap: int = int(LV.pick.cap)
	var mx: int = int(LV.pick.max)
	label(overlay, "Punti %d/%d  ·  Pedine %d/%d" % [pick_cost(), cap, pick_count(), mx], Rect2(24, 166, 363, 28), 19, Color(1, 1, 1))
	rects = rects.duplicate()
	var y := 206.0
	for t in LV.pick.types:
		var cnt: int = int(pick_sel.get(t, 0))
		label(overlay, "%s  (%d pt)" % [UT[t].n, int(UT[t].cost)], Rect2(34, y, 200, 44), 19, Color(0.95, 0.98, 1), HORIZONTAL_ALIGNMENT_LEFT)
		button(overlay, "pk-" + t, "−", Rect2(244, y, 48, 44), 26, 16)
		rects["pk-" + t] = Rect2(244, y, 48, 44)
		label(overlay, str(cnt), Rect2(296, y, 40, 44), 24, Color(1, 0.9, 0.5))
		button(overlay, "pk+" + t, "+", Rect2(340, y, 48, 44), 26, 16)
		rects["pk+" + t] = Rect2(340, y, 48, 44)
		y += 56.0
	button(overlay, "pkgo", "Schiera!", Rect2(70, 700, 271, 56), 28)
	rects["pkgo"] = Rect2(70, 700, 271, 56)


func pick_tap(pos: Vector2) -> void:
	for t in LV.pick.types:
		if (rects["pk-" + t] as Rect2).has_point(pos):
			if int(pick_sel.get(t, 0)) > 0:
				pick_sel[t] = int(pick_sel[t]) - 1
				play("tap")
				show_pick()
			return
		if (rects["pk+" + t] as Rect2).has_point(pos):
			if pick_count() < int(LV.pick.max) and pick_cost() + int(UT[t].cost) <= int(LV.pick.cap):
				pick_sel[t] = int(pick_sel.get(t, 0)) + 1
				play("tap")
				show_pick()
			return
	if (rects["pkgo"] as Rect2).has_point(pos) and pick_count() > 0:
		play("tap")
		var slots: Array = LV.pick.slots
		var i := 0
		for t in LV.pick.types:
			for n in int(pick_sel.get(t, 0)):
				var sl: Array = slots[i % slots.size()]
				spawn(t, 0, int(sl[0]), int(sl[1]), {}, true)
				i += 1
		pick_on = false
		overlay.visible = false
		started = true
		refresh()
		refresh_visibility()
		show_banner("Round 1")


func env_damage(u: Dictionary, dm: int, msg := "") -> void:
	u.hp -= dm
	float_text("-%d" % dm, u.x, u.y, Color(1, 0.55, 0.45))
	if u.hp <= 0:
		kill(u)
	else:
		hit_anim(u)
		update_unit_visual(u)


func update_hazard_label() -> void:
	if lbl_erupt == null:
		lbl_erupt = outline(label(ui, "", Rect2(10, 112, 340, 24), 15, Color(1, 0.78, 0.45), HORIZONTAL_ALIGNMENT_LEFT), 6, Color(0.25, 0.05, 0, 0.95))
		ui.move_child(lbl_erupt, overlay.get_index())
	var t := ""
	if vol != null and erupt_every > 0:
		var n: int = int(ceil(float(round_n) / erupt_every)) * erupt_every - round_n
		t = "Il vulcano erutta a fine round!" if n == 0 else "Eruzione tra %d round" % n
		world.set_vol(n)
	if dr != null and dr.warn != null:
		t = ("Soffio di fuoco in arrivo!  " + t).strip_edges()
	lbl_erupt.text = t


func volcano_end() -> void:
	if hot.size() > 0:
		for u in units.duplicate():
			if u.t != "Q" and u.t != "D" and hot.has(Vector2i(u.x, u.y)):
				env_damage(u, 1)
		for k in hot.keys():
			world.set_hot(k, false)
		hot = {}
	if vol == null or erupt_every <= 0 or round_n % erupt_every != 0:
		return
	Shared.stat_add("erupt", 1)
	Shared.vibra(90)
	news_check()
	show_banner("Il vulcano erutta!")
	var hit_c := []
	for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var hc: Vector2i = vol + dd
		if hc.x >= 0 and hc.y >= 0 and hc.x < W and hc.y < H and tile(hc.x, hc.y) != "M":
			hit_c.append(hc)
	world.erupt_fx(hit_c)
	play("kill")
	shake_cam()
	await get_tree().create_timer(0.9).timeout
	for u in units.duplicate():
		var d: int = abs(u.x - vol.x) + abs(u.y - vol.y)
		var dm: int = 3 if d == 1 else (1 if d == 2 else 0)
		if dm > 0 and u.t != "Q" and u.t != "D":
			env_damage(u, dm)
	for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var c: Vector2i = vol + dd
		if c.x >= 0 and c.y >= 0 and c.x < W and c.y < H and tile(c.x, c.y) == ".":
			ash[c] = true
			hot[c] = true
			world.set_ash(c, true)
			world.set_hot(c, true)
	check_end()


func shake_cam() -> void:
	var base: Vector3 = cam.position
	var tw := create_tween()
	for i in 8:
		tw.tween_property(cam, "position", base + Vector3(randf_range(-0.12, 0.12), randf_range(-0.08, 0.08), 0), 0.05)
	tw.tween_property(cam, "position", base, 0.05)


func dragon_cells(r2: int) -> Array:
	var cells := []
	if dr.unit:
		var dd = null
		for u in units:
			if u.t == "D" and u.o == 1:
				dd = u
		var pl := units.filter(func(u): return u.o == 0)
		if dd == null or pl.is_empty():
			return cells
		var b = pl[0]
		for u in pl:
			if dist_u(dd, u) < dist_u(dd, b):
				b = u
		var dx: int = b.x - dd.x
		var dy: int = b.y - dd.y
		var horiz: bool = abs(dx) >= abs(dy)
		var sx: int = (signi(dx) if signi(dx) != 0 else 1) if horiz else 0
		var sy: int = 0 if horiz else (signi(dy) if signi(dy) != 0 else 1)
		for i in range(1, int(dr.len) + 1):
			var c := Vector2i(dd.x + sx * i, dd.y + sy * i)
			if c.x < 0 or c.y < 0 or c.x >= W or c.y >= H:
				break
			cells.append(c)
		return cells
	var horiz2: bool = randf() < 0.5
	var N: int = W if horiz2 else H
	var ln: int = mini(int(dr.len), N)
	var pl2 := units.filter(func(u): return u.o == 0)
	var line: int
	if not pl2.is_empty() and randf() < 0.6:
		var pu = pl2[randi() % pl2.size()]
		line = pu.y if horiz2 else pu.x
	else:
		line = randi() % (H if horiz2 else W)
	var s0: int = randi() % (N - ln + 1)
	for i in ln:
		var a: int = s0 + i
		cells.append(Vector2i(a, line) if horiz2 else Vector2i(line, a))
	return cells


func dragon_end() -> void:
	if dr == null:
		return
	if dr.unit and not units.any(func(u): return u.t == "D" and u.o == 1):
		dr.warn = null
		world.clear_warn()
		return
	if dr.warn != null and int(dr.warn.r) == round_n:
		show_banner("Soffio di fuoco!")
		var wcells: Array = dr.warn.cells
		world.fire_breath(wcells)
		play("kill")
		await get_tree().create_timer(0.8).timeout
		for u in units.duplicate():
			if u.t != "Q" and u.t != "D" and wcells.has(Vector2i(u.x, u.y)):
				env_damage(u, int(dr.dmg))
		for c in wcells:
			var ch := tile(c.x, c.y)
			if ch == "." or ch == "F":
				if ch == "F":
					MAP[c.y] = MAP[c.y].substr(0, c.x) + "." + MAP[c.y].substr(c.x + 1)
					world.burn_tree(c)
				ash[c] = true
				world.set_ash(c, true)
		dr.warn = null
		world.clear_warn()
		check_end()
	var r2: int = round_n + 1
	if r2 >= int(dr.from) and (r2 - int(dr.from)) % int(dr.every) == 0 and not over:
		var cl := dragon_cells(r2)
		if not cl.is_empty():
			dr.warn = {"r": r2, "cells": cl}
			world.set_warn(cl)


func update_wear_labels() -> void:
	var n: int = int(LV.rules.get("crack", 0))
	for k in wear.keys():
		var left: int = n - int(wear[k])
		if not wlabels.has(k):
			var l := Label3D.new()
			l.font = font
			l.font_size = 64
			l.pixel_size = 0.006
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.no_depth_test = true
			l.render_priority = 9
			l.outline_size = 14
			l.outline_modulate = Color(0, 0, 0, 0.9)
			l.position = cp(k.x, k.y) + Vector3(0, 0.55, 0)
			add_child(l)
			wlabels[k] = l
		wlabels[k].text = str(max(0, left))
		wlabels[k].modulate = Color(1, 0.4, 0.35) if left <= 1 else Color(1, 0.9, 0.5)


func crack_end() -> void:
	var n: int = int(LV.rules.get("crack", 0))
	if n <= 0:
		return
	for k in wear.keys():
		if int(wear[k]) < n or tile(k.x, k.y) != "=":
			continue
		var u = unit_at(k.x, k.y)
		MAP[k.y] = MAP[k.y].substr(0, k.x) + "L" + MAP[k.y].substr(k.x + 1)
		world.set_bridge(k, false)
		world.drop_bridge(k)
		float_text("Il ponte cede!", k.x, k.y, Color(1, 0.88, 0.5))
		if u != null and u.t != "D":
			float_text("In mare!", k.x, k.y, Color(0.7, 0.85, 1))
			kill(u)
		wlabels[k].queue_free()
		wlabels.erase(k)
		wear.erase(k)
	check_end()


func heal_side(o: int) -> void:
	for hu in units.filter(func(u): return u.t == "H" and u.o == o):
		for a in units:
			if a.o == o and a.id != hu.id and dist_u(a, hu) <= 1 and a.hp < mhp(a):
				a.hp = min(mhp(a), a.hp + 2)
				float_text("+2", a.x, a.y, Color(0.6, 1, 0.6))
				update_unit_visual(a)


func gelo_shore() -> void:
	if weather == "gelo":
		return
	for u in units.duplicate():
		if tile(u.x, u.y) != "L":
			continue
		if u.o == 0:
			thawed_n += 1
		var c = free_near(Vector2i(u.x, u.y))
		if c == null:
			kill(u)
			continue
		u.x = c.x
		u.y = c.y
		u.node.position = cp(c.x, c.y)
		float_text("Torna a riva", c.x, c.y, Color(0.85, 0.95, 1))


func wind_push() -> void:
	var w: Vector2i = WDIRS[wdir_name]
	var order := units.duplicate()
	order.sort_custom(func(a, b): return (a.x * w.x + a.y * w.y) > (b.x * w.x + b.y * w.y))
	var moved_any := false
	for u in order:
		if tile(u.x, u.y) == "F":
			continue
		var nx: int = u.x + w.x
		var ny: int = u.y + w.y
		if sea and weather != "gelo" and nx >= 0 and ny >= 0 and nx < W and ny < H and tile(nx, ny) == "L":
			float_text("Annega!", u.x, u.y, Color(0.7, 0.85, 1))
			kill(u)
			continue
		if not walkable(nx, ny) or unit_at(nx, ny) != null:
			continue
		u.x = nx
		u.y = ny
		moved_any = true
		var n: Node3D = u.node
		var tw := create_tween()
		tw.tween_property(n, "position", cp(nx, ny), 0.35).set_trans(Tween.TRANS_SINE)
		float_text("Vento!", nx, ny, Color(0.85, 0.95, 1))
	if moved_any:
		await get_tree().create_timer(0.5).timeout
		if not towers.is_empty():
			for u in units:
				update_unit_visual(u)
	update_stations()


func dist_map(target: Vector2i) -> Dictionary:
	var d := {target: 0}
	var open := [target]
	while open.size() > 0:
		var bi := 0
		for i in open.size():
			if d[open[i]] < d[open[bi]]:
				bi = i
		var c: Vector2i = open.pop_at(bi)
		for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nb: Vector2i = c + dd
			if nb.x < 0 or nb.y < 0 or nb.x >= W or nb.y >= H:
				continue
			var ch := tile(nb.x, nb.y)
			if ch == "M" or ch == "V" or ch == "L" or (ch == "q" and not bridge_down.has(nb)) or barrels.has(nb):
				continue
			var nd: int = d[c] + (2 if ch == "F" else 1)
			if not d.has(nb) or nd < d[nb]:
				d[nb] = nd
				if not open.has(nb):
					open.append(nb)
	return d


func ai_unit(e: Dictionary) -> void:
	if e.get("flee", false) and e.hp * 2 <= mhp(e):
		float_text("Fugge!", e.x, e.y, Color(1, 0.88, 0.5))
		kill(e)
		check_end()
		return
	var mode: String = str(e.get("mode", LV.ai.get("mode", "stations")))
	var foes := units.filter(func(p): return p.o == 0)
	var ch: int = int(e.get("ch", 0))
	if mode == "guard":
		var wk: int = int(e.get("wake", LV.ai.get("wake", 5))) + (2 if ch == 2 else 0)
		for p in foes:
			if dist_u(p, e) <= wk:
				mode = "hunt"
		if mode == "guard" and not e.has("anchor"):
			mode = "stations"
	if mode == "stations" and stations.is_empty():
		mode = "hunt"
	if ch == 2 and mode == "stations":
		for p in foes:
			if dist_u(p, e) <= 6:
				mode = "hunt"
				break
	var pad_stay := false
	var hunt_to = null
	var pad_goal = null
	if e.has("pad") and int(e.pad) < pads.size():
		var pd: Dictionary = pads[int(e.pad)]
		var occ = unit_at(pd.x, pd.y)
		var need := true
		if str(e.get("padWhen", "always")) == "near":
			need = foes.any(func(f): return pd.cells.any(func(c): return abs(f.x - int(c[0])) + abs(f.y - int(c[1])) <= 3))
		if not need:
			mode = "guard"
		elif occ != null and occ.id != e.id:
			if occ.o != e.o:
				mode = "hunt"
				hunt_to = occ
			else:
				mode = "guard"
		else:
			mode = "pad"
			pad_goal = Vector2i(pd.x, pd.y)
			pad_stay = occ != null
	if pad_stay:
		var bt = null
		for p in foes:
			if dist_u(p, e) <= rg_eff(e, p) and (bt == null or p.hp < bt.hp):
				bt = p
		if bt != null:
			await do_attack(e, bt)
			await get_tree().create_timer(0.15).timeout
			check_end()
		return
	var r := dijkstra(e, true)
	var rc: Dictionary = r.dist
	var best_score := -1000.0
	var best_cell := Vector2i(e.x, e.y)
	var best_target = null
	for c in rc.keys():
		for p in foes:
			var d: int = abs(p.x - c.x) + abs(p.y - c.y)
			var probe: Dictionary = e.duplicate()
			probe.x = c.x
			probe.y = c.y
			if d <= rg_eff(probe, p):
				var sc := float(dmg(probe, p)) * 3.0 + (10.0 if dmg(probe, p) >= p.hp else 0.0) + (4.0 if p.has("vip") else 0.0) - float(counter(p, probe)) * 0.6 + (1.5 if stations.has(c) else 0.0)
				if sc > best_score:
					best_score = sc
					best_cell = c
					best_target = p
	# macchine: un barile vicino ai tuoi o una balista carica possono valere più di un colpo normale
	var best_barrel = null
	var use_bal := false
	if not barrels.is_empty() or not bal.is_empty():
		for c in rc.keys():
			var pb: Dictionary = e.duplicate()
			pb.x = c.x
			pb.y = c.y
			if bal_ready(c) and weather != "nebbia":
				for p in foes:
					if bal_hits(pb, p):
						var s2 := BAL_DMG * 3.0 + (10.0 if BAL_DMG >= p.hp else 0.0) + (4.0 if p.has("vip") else 0.0)
						if s2 > best_score:
							best_score = s2
							best_cell = c
							best_target = p
							best_barrel = null
							use_bal = true
			for bc2 in barrel_targets(pb):
				var area := blast_all(bc2)
				var s3 := 0.0
				for q in units:
					var qc := Vector2i(c.x, c.y) if q.id == e.id else Vector2i(q.x, q.y)
					if area.has(qc):
						s3 += (1.0 if q.o == 0 else -1.4) * (BARREL_DMG * 3.0 + (10.0 if BARREL_DMG >= q.hp else 0.0))
				if s3 > 0.0 and s3 > best_score:
					best_score = s3
					best_cell = c
					best_target = null
					best_barrel = bc2
	if best_barrel != null:
		if best_cell != Vector2i(e.x, e.y):
			await move_unit(e, best_cell.x, best_cell.y, path_to(r.prev, Vector2i(e.x, e.y), best_cell))
			update_pads()
		await shoot_barrel(e, best_barrel)
		check_end()
		return
	if best_target != null:
		if best_cell != Vector2i(e.x, e.y):
			await move_unit(e, best_cell.x, best_cell.y, path_to(r.prev, Vector2i(e.x, e.y), best_cell))
			update_pads()
		if use_bal:
			await attack_any(e, best_target)
		else:
			await do_attack(e, best_target)
		await get_tree().create_timer(0.15).timeout
		check_end()
		return
	var goal = null
	if mode == "pad":
		goal = pad_goal
	elif mode == "hunt" and hunt_to != null:
		goal = Vector2i(hunt_to.x, hunt_to.y)
	elif mode == "hunt":
		var bd0 := 999
		for p in foes:
			var dd0 := dist_u(p, e)
			if dd0 < bd0:
				bd0 = dd0
				goal = Vector2i(p.x, p.y)
		if goal == null:
			goal = bases[0]
	elif mode == "guard":
		goal = Vector2i(int(e.anchor[0]), int(e.anchor[1]))
	else:
		goal = nearest_station(e)
	if goal != null:
		var dm := dist_map(goal)
		var bc := Vector2i(e.x, e.y)
		var bd: int = dm.get(bc, 999)
		for c in rc.keys():
			var dd: int = dm.get(c, 999)
			if ch == 1 and c != Vector2i(e.x, e.y) and exposure(c, foes) >= 2:
				continue
			if dd < bd:
				bd = dd
				bc = c
		if bc != Vector2i(e.x, e.y):
			await move_unit(e, bc.x, bc.y, path_to(r.prev, Vector2i(e.x, e.y), bc))
			update_stations()
			update_pads()
			await get_tree().create_timer(0.1).timeout


func exposure(c: Vector2i, foes: Array) -> int:
	var n := 0
	for f in foes:
		if abs(f.x - c.x) + abs(f.y - c.y) <= mv_eff(f) + int(UT[f.t].rg):
			n += 1
	return n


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


# ---------------------------------------------------------------- HUD e fine partita
var tip_msg := ""


func tip_once(key: String, text: String) -> void:
	var c := Shared.load_save()
	if bool(c.get_value("tut", key, false)):
		return
	c.set_value("tut", key, true)
	c.save(Shared.SAVE)
	lbl_info.text = text
	tip_msg = text


func stealth_marks() -> void:
	if stealth_n <= 0:
		return
	for e in units:
		if e.o != 1 or not e.has("node"):
			continue
		var n: Node3D = e.node
		var al: Label3D = n.get_node_or_null("alert")
		var dmin := 99
		for p in units:
			if p.o == 0:
				dmin = mini(dmin, dist_u(p, e))
		var txt := ""
		var col := Color(1, 0.9, 0.3)
		if dmin <= stealth_n + 1:
			txt = "!"
			col = Color(1, 0.25, 0.2)
			if al == null or al.text != "!" or not al.visible:
				play("alarm")
		elif dmin <= stealth_n + 3:
			txt = "?"
		if txt == "":
			if al != null:
				al.visible = false
			continue
		if al == null:
			al = Label3D.new()
			al.name = "alert"
			al.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			al.no_depth_test = true
			al.render_priority = 9
			al.font_size = 90
			al.pixel_size = 0.008
			al.outline_size = 18
			al.position = Vector3(0, 1.9, 0.2)
			n.add_child(al)
		al.visible = true
		al.text = txt
		al.modulate = col


func refresh() -> void:
	stealth_marks()
	update_hazard_label()
	for k in bal.keys():
		world.bal_load(k, bal_ready(k))
	lbl_round.text = "Round %d/%d" % [round_n, ROUNDS]
	bar_round.size.x = 91.0 * clampf(float(round_n) / maxf(1.0, ROUNDS), 0.0, 1.0)
	bar_round.color = Color(1, 0.45, 0.3) if ROUNDS - round_n <= 2 and goal_t != "survive" else Color(1, 0.82, 0.3)
	if ico_next.visible and wx.size() > 0:
		ico_next.texture = tx("icona_meteo_" + str(wx[min(round_n, wx.size() - 1)].t))
	var g0 := lbl_goal.text
	match goal_t:
		"stations":
			lbl_goal.text = "%d/%d" % [hold_p, HOLD_NEEDED]
		"survive":
			lbl_goal.text = "%d/%d" % [round_n, ROUNDS]
		"elim":
			lbl_goal.text = str(units.filter(func(u): return u.o == 1).size())
		"carry":
			lbl_goal.text = "%d/%d" % [dlv, carry_n]
		"boss":
			var bs = units.filter(func(u): return u.o == 1 and u.has("boss"))
			lbl_goal.text = str(bs[0].hp) if bs.size() > 0 else "0"
		"reach":
			var gc: Array = LV.goal.cells[0]
			var vu = units.filter(func(u): return u.id == vip_id)
			if bool(LV.goal.get("all", false)):
				lbl_goal.text = "%d/%d" % [got.size(), LV.goal.cells.size()]
			elif vip_id == 0:
				var bdd := 99
				var dmg0 := dist_map(Vector2i(int(gc[0]), int(gc[1])))
				for pu in units.filter(func(u): return u.o == 0):
					bdd = mini(bdd, int(dmg0.get(Vector2i(pu.x, pu.y), 99)))
				lbl_goal.text = "%d" % bdd if bdd < 99 else "?"
			elif vu.size() > 0:
				var dd: int = dist_map(Vector2i(int(gc[0]), int(gc[1]))).get(Vector2i(vu[0].x, vu[0].y), 99)
				lbl_goal.text = "%d" % dd if dd < 99 else "?"
	if g0 != lbl_goal.text and g0 != "0/2":
		var gt := lbl_goal.create_tween()
		gt.tween_property(lbl_goal, "scale", Vector2(1.4, 1.4), 0.12)
		gt.tween_property(lbl_goal, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if lbl_coins != null:
		lbl_coins.text = str(coins)
		var cheap := 99
		for t in allow:
			cheap = mini(cheap, int(UT[t].cost))
		set_btn(btn_rec, round_n >= 2 and coins >= cheap)
	set_btn(btn_end, true)
	set_btn(btn_undo, not history.is_empty())
	update_stations()


var rew: Array = []


# premi del livello: compaiono uno alla volta, le perle contano fino al totale
func draw_rewards() -> void:
	if rew.is_empty():
		if not is_free_mode():
			var tip: String = LEVEL_TIP if LEVEL_TIP != "" else "Se è dura: potenzia le unità nell'Arsenale, usa gli aiuti, oppure abbassa la difficoltà dal menu Campagna."
			Sty.panel(overlay, Rect2(30, 448, 351, 162), Color(0.04, 0.17, 0.33, 0.85), Color(1, 0.85, 0.4, 0.45), 18, 2)
			label(overlay, "Consiglio", Rect2(30, 452, 351, 24), 15, Color(1, 0.9, 0.5))
			label(overlay, tip, Rect2(42, 476, 327, 130), 14 if tip.length() < 200 else 12, Color(0.9, 0.96, 1))
		return
	Sty.panel(overlay, Rect2(30, 462, 351, 128), Color(0.04, 0.17, 0.33, 0.85), Color(1, 0.85, 0.4, 0.45), 18, 2)
	label(overlay, "Premi", Rect2(30, 464, 351, 22), 14, Color(1, 0.9, 0.5))
	var n := mini(rew.size(), 5)
	var w := minf(86.0, 336.0 / n)
	for i in n:
		var d: Array = rew[i]
		var h := Control.new()
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.position = Vector2(205.5 - n * w / 2.0 + i * w, 486)
		h.size = Vector2(w, 100)
		h.pivot_offset = Vector2(w / 2.0, 40)
		overlay.add_child(h)
		icon_at(h, "res://art/premi/%s.webp" % d[0], Rect2(w / 2.0 - 29, 0, 58, 58))
		var nl := outline(label(h, "+%d" % int(d[1]), Rect2(0, 54, w, 24), 19, Color(1, 0.92, 0.55)))
		label(h, str(d[2]), Rect2(0, 76, w, 24), 11, Color(0.85, 0.95, 1))
		h.scale = Vector2(0.01, 0.01)
		var tw := h.create_tween()
		tw.tween_interval(1.1 + i * 0.28)
		tw.tween_callback(play.bind("sel"))
		tw.tween_property(h, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if d[0] == "perla":
			var tot := int(d[1])
			nl.text = "+0"
			var t2 := nl.create_tween()
			t2.tween_interval(1.3 + i * 0.28)
			t2.tween_method(func(v: float): nl.text = "+%d" % int(round(v)), 0.0, float(tot), 0.7)


var share_msg := ""
var ad_kind := ""
var ad_n := 0
var ad_btn: Control = null
var extra_unit := false


# premi dei video (di prova) a fine partita
func ad_reward() -> void:
	var k := ad_kind
	rects.erase("adv")
	Ads.video(self, "Premio: +1 Guerriero in questa partita" if k == "unit" else "Premio: +%d perle" % ad_n, func():
		if k == "unit":
			extra_unit = true
			new_game()
			show_intro()
			return
		var c := Shared.load_save()
		c.set_value("wallet", "pearls", int(c.get_value("wallet", "pearls", 0)) + ad_n)
		c.save(Shared.SAVE)
		play("open")
		ad_btn.queue_free()
		label(overlay, "+%d perle dal video!" % ad_n, Rect2(50, 762, 311, 52), 18, Color(1, 0.9, 0.5)))


func finish(win: bool, why: String) -> void:
	var was_tut := tut_on
	if tut_on:
		tut_end()
	over = true
	busy = false
	rep_snap("Fine")
	set_enemy_turn(false)
	if rec_open:
		close_recruit()
	pause_on = false
	hide_card()
	play("win" if win else "lose")
	for c in overlay.get_children():
		c.queue_free()
	overlay.visible = true
	rew = []
	dim_bg(overlay)
	var ffree := is_free_mode()
	panel(overlay, "ui_pannello_info", Rect2(16, 110, 379, 592), 40)
	var ttl := outline(label(overlay, "Vittoria!" if win else ("Fine corsa" if level_id == "inf" else "Sconfitta"), Rect2(20, 122, 371, 60), 44, Color(1, 0.88, 0.4) if win else Color(0.8, 0.88, 1)), 8)
	ttl.pivot_offset = Vector2(185, 30)
	ttl.scale = Vector2(0.4, 0.4)
	ttl.create_tween().tween_property(ttl, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	label(overlay, why, Rect2(36, 184, 339, 40), 16, Color(1, 1, 1))
	var stars := [win, false, false]
	var si := 1
	for sd in LV.stars:
		var ok := false
		match sd.t:
			"rounds":
				ok = win and round_n <= int(sd.v)
			"lost":
				ok = win and lost <= int(sd.v)
			"kills":
				ok = win and kills >= int(sd.v)
			"vipsafe":
				ok = win and vip_hit <= int(sd.v)
			"nothaw":
				ok = win and thawed_n == 0
			"together":
				ok = held_all
			"norec":
				ok = win and rec_n == 0
			"noaid":
				ok = win and aid_n == 0
			"erupt":
				ok = win and erupt_every > 0 and round_n % erupt_every == 0
		if si < 3:
			stars[si] = ok
		si += 1
	for i in 3:
		if ffree and LV.stars.is_empty():
			break
		var st := star_poly(Vector2(110 + i * 95, (278 if i != 1 else 268)), 38, false)
		overlay.add_child(st)
		if stars[i]:
			var on := star_poly(Vector2.ZERO, 36, true)
			on.scale = Vector2(0.01, 0.01)
			on.position = Vector2(110 + i * 95, (278 if i != 1 else 268))
			overlay.add_child(on)
			var tw := on.create_tween()
			tw.tween_interval(0.3 + i * 0.35)
			tw.tween_property(on, "scale", Vector2(1, 1), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not ffree or not LV.stars.is_empty():
		star_lines(overlay, 330.0, stars)
	var nxt := ""
	var li := LEVEL_ORDER.find(level_id)
	if win and li >= 0 and li + 1 < LEVEL_ORDER.size():
		nxt = LEVEL_ORDER[li + 1]
		if nxt.ends_with("-1") and not Shared.stars_enough(int(nxt.split("-")[0])):
			nxt = ""          # il mondo dopo è ancora chiuso: si torna alla mappa
	var tw_res := ""
	if level_id == "tower":
		tw_res = tower_result(win)
	if tw_res != "":
		button(overlay, "menu2", "Menu", Rect2(30, 628, 170, 58), 23)
		button(overlay, "avanti", "Piano %d" % (int(LV.fl) + 1) if tw_res == "next" else "Nuova scalata", Rect2(211, 628, 170, 58), 22 if tw_res == "next" else 18)
		rects.erase("rigioca")
		next_level = "tower"
	elif nxt != "":
		button(overlay, "rigioca", "Rigioca", Rect2(26, 628, 112, 58), 19, 28)
		button(overlay, "menu2", "Menu", Rect2(150, 628, 112, 58), 19, 28)
		button(overlay, "avanti", "Avanti", Rect2(274, 628, 112, 58), 19, 28)
		next_level = nxt
	else:
		button(overlay, "rigioca", "Rigioca", Rect2(30, 628, 170, 58), 23)
		button(overlay, "menu2", "Menu", Rect2(211, 628, 170, 58), 23)
		rects.erase("avanti")
	rects.erase("adv")
	if Ads.on() and not win and level_id.contains("-") and LV.allow.size() > 0:
		ad_kind = "unit"
		ad_btn = button(overlay, "adv", "▶ Riprova con +1 Guerriero", Rect2(50, 762, 311, 52), 18, 24)
	if rep_log.size() > 2:
		button(overlay, "replay", "Rivedi la partita", Rect2(16, 710, 185, 42), 15, 20, "play")
	else:
		rects.erase("replay")
	var is_free: bool = level_id in ["daily", "week", "tower", "inf", "sec", "lab", "cap"]
	var n_st := int(stars[0]) + int(stars[1]) + int(stars[2])
	var sv := ConfigFile.new()
	sv.load("user://save.cfg")
	var prev_st := int(sv.get_value("stars", level_id, 0))
	if level_id != "daily":
		pass
	if not bool(LV.get("tut", false)):
		Shared.stat_add("plays", 1)
	if kills > kills_sv:
		Shared.stat_add("kills", kills - kills_sv)
		kills_sv = kills
	sv = Shared.load_save()
	if win and level_id.contains("-"):
		var pnew: Array = []
		for pu in units:
			if pu.o == 0 and pu.has("pet") and pnew.size() < 2:
				pnew.append(pu.t)
		var cp := Shared.load_save()
		cp.set_value("pets", "list", pnew)
		cp.save(Shared.SAVE)
	if win and not bool(LV.get("tut", false)):
		Shared.stat_add("wins", 1)
		if lost == 0:
			Shared.stat_add("perfect", 1)
		if round_n <= 6:
			Shared.stat_add("fast", 1)
		Shared.stat_add("wx_" + weather, 1)
		if diff == 2 and not is_free:
			sv = Shared.load_save()
			sv.set_value("hard", level_id, 1)
			sv.save(Shared.SAVE)
		if goal_t == "boss" and prev_st == 0 and not is_free:
			Shared.stat_add("boss", 1)
		if level_id == "daily":
			var dv := Shared.load_save()
			if str(dv.get_value("daily", "done", "")) != Shared.today():
				var sn := Shared.touch_streak(dv)
				var dp: int = int(Shared.DREW[(sn - 1) % 7])
				dv.set_value("daily", "done", Shared.today())
				dv.set_value("wallet", "pearls", int(dv.get_value("wallet", "pearls", 0)) + dp)
				dv.set_value("stats", "daily", int(dv.get_value("stats", "daily", 0)) + 1)
				Shared.dm_add(dv, "daily", 1)
				dv.save(Shared.SAVE)
				if (sn - 1) % 7 == 6:
					for ak in Shared.AIDS:
						Shared.boost_add(ak, 1)
				label(overlay, "Serie di sfide: %d giorni" % sn, Rect2(30, 425, 351, 26), 16, Color(0.8, 0.93, 1))
				rew.append(["perla", dp, "Sfida"])
				if (sn - 1) % 7 == 6:
					for ak in Shared.AIDS:
						rew.append(["aiuto_" + ak, 1, Shared.AIDN[ak]])
				if Ads.on():
					ad_kind = "daily"
					ad_n = dp
					ad_btn = button(overlay, "adv", "▶ Raddoppia: +%d perle" % dp, Rect2(50, 762, 311, 52), 18, 24)
	sv = Shared.load_save()
	if level_id == "week":
		week_result(win)
	if level_id == "inf":
		inf_result()
	if level_id == "sec":
		sec_result(win)
	if level_id == "cap":
		cap_result(win)
	if level_id == "lab" and not bool(LV.get("tut", false)):
		free_summary("Campo di prova: nessun premio. Riprova quando vuoi.")
	if bool(LV.get("tut", false)):
		label(overlay, "Hai visto tutto! Nella campagna sbloccherai nuovi personaggi strada facendo. Buona fortuna!", Rect2(36, 330, 339, 100), 15, Color(0.8, 0.93, 1))
	if win and prev_st == 0 and not is_free:
		var pr: int = int(round((50 + int(LV.get("rb", 0))) * PMULT[diff]))
		sv.set_value("wallet", "pearls", int(sv.get_value("wallet", "pearls", 0)) + pr)
		var pq: Array = sv.get_value("story", "pend", [])
		pq.append(level_id)
		sv.set_value("story", "pend", pq)
		rew.append(["perla", pr, "Vittoria"])
		sv.save("user://save.cfg")
	if n_st > prev_st and not is_free:
		sv.set_value("stars", level_id, n_st)
		sv.save("user://save.cfg")
	if not is_free:
		xp_apply()
	if win and not is_free:
		campaign_extras(n_st, prev_st)
	draw_rewards()
	if win:
		confetti()
	get_tree().create_timer(1.4).timeout.connect(news_check)
	if win and not is_free and (n_st >= 3 or str(LV.goal.t) == "boss"):
		button(overlay, "share", "Condividi", Rect2(210, 710, 185, 42), 15, 20, "condividi")
		share_msg = "Ho completato «%s» (%s) %s in Isole al Vento! Riesci a fare meglio? %s" % [str(LV.name), level_id, "⭐".repeat(n_st), Shared.GAME_URL]
	else:
		rects.erase("share")


func xp_apply() -> void:
	if kt.is_empty():
		return
	var c := Shared.load_save()
	var notes: Array = []
	for t in kt:
		var before := int(c.get_value("xp", t, 0))
		var after: int = before + int(kt[t])
		c.set_value("xp", t, after)
		var r0 := Shared.rank_of_xp(before)
		var r1 := Shared.rank_of_xp(after)
		if r1 > r0:
			var b := Shared.rank_bonus(r1) - Shared.rank_bonus(r1 - 1)
			notes.append("%s sale a Grado %s%s" % [UT[t].n, Shared.RKN[r1], ": +1 vita per sempre" if b.x > 0 else (": +1 attacco per sempre" if b.y > 0 else "")])
			play("rank")
	c.save(Shared.SAVE)
	if not notes.is_empty():
		var l := label(overlay, "\n".join(notes), Rect2(30, 592, 351, 32), 12, Color(1, 0.92, 0.55))
		l.autowrap_mode = TextServer.AUTOWRAP_OFF


func campaign_extras(n_st: int, prev_st: int) -> void:
	var sv := Shared.load_save()
	var msg := ""
	if n_st == 3 and prev_st < 3:
		var k: String = Shared.AIDS[randi() % 3]
		Shared.boost_add(k, 1)
		rew.append(["aiuto_" + k, 1, Shared.AIDN[k]])
	var ct := ""
	if goal_t == "boss" and prev_st == 0:
		ct = "magico"
	elif n_st >= 3:
		ct = "oro"
	elif n_st == 2:
		ct = "argento"
	elif prev_st == 0 or n_st > prev_st or randf() < 0.4:
		ct = "legno"
	if ct != "":
		if Shared.chest_give(ct):
			rew.append(["forziere_" + ct, 1, Shared.CHT[ct].n])
		else:
			msg = "Forzieri pieni: aprine uno nel menu Sfida."
	sv = Shared.load_save()
	var f := FileAccess.open("res://data/campagna.json", FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text())
	var w := int(LV.world)
	var all_done := true
	for l in d.levels:
		if int(l.world) == w and int(sv.get_value("stars", str(l.id), 0)) < 1:
			all_done = false
	if all_done and not bool(sv.get_value("wd", str(w), false)):
		sv.set_value("wd", str(w), true)
		sv.set_value("wallet", "pearls", int(sv.get_value("wallet", "pearls", 0)) + 100)
		sv.save(Shared.SAVE)
		for ak in Shared.AIDS:
			Shared.boost_add(ak, 1)
		rew.append(["perla", 100, "Mondo finito"])
		msg = "Mondo completato! Un aiuto di ogni tipo in regalo."
	if msg != "":
		var ml := label(overlay, msg, Rect2(30, 434, 351, 26), 13, Color(1, 0.92, 0.55))
		ml.autowrap_mode = TextServer.AUTOWRAP_OFF


# modalità libere: tre numeri della partita e il testo dell'esito
func free_summary(txt: String) -> void:
	var top := 236.0 if LV.stars.is_empty() else 330.0
	if LV.stars.is_empty():
		var d := [["Round", round_n], ["Nemici battuti", kills], ["Unità perse", lost]]
		for i in 3:
			var x := 34.0 + i * 116.0
			Sty.panel(overlay, Rect2(x, top, 111, 74), Color(0.04, 0.17, 0.33, 0.85), Color(1, 0.85, 0.4, 0.45), 16, 2)
			outline(label(overlay, str(d[i][1]), Rect2(x, top + 4, 111, 42), 30, Color(1, 0.92, 0.55)))
			label(overlay, str(d[i][0]), Rect2(x, top + 46, 111, 22), 12, Color(0.85, 0.95, 1))
		top += 88.0
	label(overlay, txt.strip_edges(), Rect2(36, top, 339, 450.0 - top), 16, Color(0.9, 0.96, 1))


func inf_result() -> void:
	var c := Shared.load_save()
	var rd := maxi(1, round_n)
	var score := (rd - 1) * 10 + kills * 3
	var best := int(c.get_value("inf", "best", 0))
	var newrec := score > best
	if newrec:
		c.set_value("inf", "best", score)
	if rd > int(c.get_value("inf", "bestR", 0)):
		c.set_value("inf", "bestR", rd)
	var plays := int(c.get_value("inf", "plays", 0)) + 1
	c.set_value("inf", "plays", plays)
	var day := Shared.today()
	if str(c.get_value("inf", "day", "")) != day:
		c.set_value("inf", "day", day)
		c.set_value("inf", "n", 0)
	var n := int(c.get_value("inf", "n", 0))
	var perle := 0
	var txt := "%d punti · round %d · nemici %d" % [score, rd, kills]
	if newrec:
		txt += "\nNuovo record!"
	else:
		txt += "\nRecord: %d punti" % best
	if n < 3:
		c.set_value("inf", "n", n + 1)
		perle = mini(60, int(rd * 1.2)) + (15 if newrec and plays > 1 else 0)
		c.set_value("wallet", "pearls", int(c.get_value("wallet", "pearls", 0)) + perle)
		rew.append(["perla", perle, "Premio"])
	else:
		txt += "\nPerle già incassate oggi (3 partite)"
	c.save(Shared.SAVE)
	free_summary(txt)


func week_result(win: bool) -> void:
	var i := int(LV.get("wk", 0))
	var T: Dictionary = Shared.week_trials(Shared.week_id())[i]
	var surv: bool = str(LV.get("fk", "")) == "surv"
	var ok: bool = win or (surv and round_n >= 12)
	var c := Shared.load_save()
	var st := Shared.week_state(c)
	var done: Array = st.done
	var txt := ""
	if surv:
		txt = "Round raggiunto: %d. La prova si supera arrivando al round 12." % mini(round_n, 20)
	if ok and not bool(done[i]):
		done[i] = true
		var perle: int = int(T.rew)
		var all: bool = done.all(func(x): return bool(x))
		if all and not bool(st.bonus):
			st.bonus = true
			perle += 40
			c.set_value("stats", "weeks", int(c.get_value("stats", "weeks", 0)) + 1)
			txt += "\nSettimana completata: bonus incluso!"
		c.set_value("wallet", "pearls", int(c.get_value("wallet", "pearls", 0)) + perle)
		txt = "Prova superata!\n" + txt
		rew.append(["perla", perle, "Prova"])
	elif ok:
		txt = "Prova già completata: nessuna altra ricompensa.\n" + txt
	c.set_value("week", "id", st.id)
	c.set_value("week", "done", done)
	c.set_value("week", "bonus", st.bonus)
	c.save(Shared.SAVE)
	free_summary(txt)


func tower_result(win: bool) -> String:
	var c := Shared.load_save()
	var run: Dictionary = c.get_value("tower", "run", {})
	var f := int(LV.fl)
	var best := int(c.get_value("tower", "best", 0))
	var res := "again"
	var txt := ""
	var perle := 0
	if win and not run.is_empty():
		if f > best:
			perle = 150 if f == 10 else 10 + f * 2
			c.set_value("tower", "best", f)
			best = f
		if f >= 10:
			c.set_value("tower", "run", {})
			txt = "Hai conquistato la Torre delle Prove!"
		else:
			var army: Array = []
			for u in units:
				if u.o == 0 and not u.has("vip") and army.size() < 8:
					army.append([u.t, mini(mhp(u), int(u.hp) + 3), int(u.get("bh", 0)), int(u.get("ba", 0))])
			run["floor"] = f + 1
			run["army"] = army
			c.set_value("tower", "run", run)
			txt = "Piano %d superato. Ti restano %d soldati." % [f, army.size()]
			res = "next"
	else:
		c.set_value("tower", "run", {})
		txt = "La scalata finisce al piano %d. Record: piano %d." % [f, best]
	if perle > 0:
		c.set_value("wallet", "pearls", int(c.get_value("wallet", "pearls", 0)) + perle)
		rew.append(["perla", perle, "Torre"])
	c.save(Shared.SAVE)
	free_summary(txt)
	return res


func confetti() -> void:
	var p := CPUParticles3D.new()
	p.amount = 90
	p.lifetime = 2.2
	p.one_shot = true
	p.explosiveness = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(3.0, 0.2, 3.0)
	p.position = Vector3(0, 6.0, 0.5)
	p.direction = Vector3(0, -1, 0)
	p.spread = 40.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 4.0
	p.gravity = Vector3(0, -3.2, 0)
	p.angular_velocity_min = -300.0
	p.angular_velocity_max = 300.0
	p.color_ramp = null
	var qm := QuadMesh.new()
	qm.size = Vector2(0.14, 0.2)
	p.mesh = qm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	p.material_override = m
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 0.85, 0.2), Color(0.95, 0.35, 0.4), Color(0.3, 0.75, 1.0), Color(0.5, 0.9, 0.4)])
	g.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
	p.color_initial_ramp = g
	fx_layer.add_child(p)
	p.emitting = true


func cap_result(win: bool) -> void:
	var c := Shared.load_save()
	var wid := Shared.week_id()
	var txt := ""
	if win and str(c.get_value("week", "cap", "")) != wid:
		c.set_value("week", "cap", wid)
		c.set_value("wallet", "pearls", int(c.get_value("wallet", "pearls", 0)) + 30)
		c.save(Shared.SAVE)
		txt = "Campo capriccioso superato!"
		rew.append(["perla", 30, "Premio"])
	elif win:
		txt = "Premio già ritirato: questo era allenamento."
	else:
		txt = "Puoi riprovare quante volte vuoi."
	free_summary(txt)


# ---------------------------------------------------------------- replay
func rep_snap(ph: String) -> void:
	if rep_log.size() > 150:
		return
	var arr := []
	for u in units:
		arr.append([str(u.t), int(u.o), int(u.x), int(u.y), int(u.hp), mhp(u), u.has("boss"), u.has("vip") or u.has("pet")])
	rep_log.append({"r": round_n, "ph": ph, "u": arr})


func rep_start() -> void:
	if rep_log.is_empty():
		return
	rep_on = true
	rep_i = 0
	if rep_layer != null:
		rep_layer.queue_free()
	rep_layer = Control.new()
	rep_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rep_layer.size = Vector2(411, 891)
	rep_layer.draw.connect(rep_draw)
	ui.add_child(rep_layer)
	if rep_timer == null:
		rep_timer = Timer.new()
		rep_timer.wait_time = 0.85
		rep_timer.timeout.connect(rep_step)
		add_child(rep_timer)
	rep_timer.start()
	rep_layer.queue_redraw()


func rep_step() -> void:
	rep_i += 1
	if rep_i >= rep_log.size():
		rep_i = 0
	if rep_layer != null:
		rep_layer.queue_redraw()


func rep_stop() -> void:
	rep_on = false
	if rep_timer != null:
		rep_timer.stop()
	if rep_layer != null:
		rep_layer.queue_free()
		rep_layer = null


func rep_draw() -> void:
	if rep_layer == null or rep_log.is_empty():
		return
	var L := rep_layer
	L.draw_rect(Rect2(0, 0, 411, 891), Color(0, 0.05, 0.08, 0.92))
	var f := ThemeDB.fallback_font
	var snap: Dictionary = rep_log[rep_i]
	var title := "%s %d · %s" % [tr("Round"), int(snap.r), tr(str(snap.ph))]
	if snap.ph == "Inizio" or snap.ph == "Fine":
		title = tr(str(snap.ph))
	L.draw_string(f, Vector2(0, 90), tr("Rivedi la partita"), HORIZONTAL_ALIGNMENT_CENTER, 411, 30, Color(1, 0.9, 0.5))
	L.draw_string(f, Vector2(0, 126), title, HORIZONTAL_ALIGNMENT_CENTER, 411, 20, Color(0.85, 0.95, 1))
	var cs: float = minf(360.0 / W, 560.0 / H)
	var ox: float = (411.0 - cs * W) / 2.0
	var oy := 160.0
	for y in H:
		for x in W:
			var t := tile(x, y)
			var col := Color(0.42, 0.45, 0.48)
			if t == ".":
				col = Color(0.36, 0.62, 0.3)
			elif t == "F":
				col = Color(0.18, 0.42, 0.22)
			elif t == "V":
				col = Color(0.15, 0.4, 0.62)
			elif t == "R":
				col = Color(0.62, 0.5, 0.32)
			L.draw_rect(Rect2(ox + x * cs, oy + y * cs, cs - 1, cs - 1), col)
	for st in stations:
		L.draw_rect(Rect2(ox + st.x * cs + 2, oy + st.y * cs + 2, cs - 5, cs - 5), Color(1, 0.9, 0.4, 0.55), false, 2.0)
	for u in snap.u:
		var cx: float = ox + (int(u[2]) + 0.5) * cs
		var cy: float = oy + (int(u[3]) + 0.5) * cs
		var r: float = cs * (0.42 if bool(u[6]) else 0.33)
		var c: Color = Color(0.35, 0.65, 1.0) if int(u[1]) == 0 else Color(0.95, 0.35, 0.3)
		if bool(u[7]) and int(u[1]) == 0:
			c = Color(1.0, 0.85, 0.35)
		L.draw_circle(Vector2(cx, cy), r, c)
		L.draw_arc(Vector2(cx, cy), r, 0, TAU, 20, Color(0, 0, 0, 0.6), 1.5)
		L.draw_string(f, Vector2(cx - cs * 0.3, cy + cs * 0.13), str(UT[u[0]].n).substr(0, 1), HORIZONTAL_ALIGNMENT_CENTER, cs * 0.6, int(cs * 0.45), Color(1, 1, 1))
		var fr: float = clampf(float(u[4]) / float(u[5]), 0.0, 1.0)
		L.draw_rect(Rect2(cx - r, cy + r + 1, r * 2.0 * fr, 3), Color(0.5, 1, 0.5))
	var py := oy + cs * H + 24.0
	L.draw_rect(Rect2(40, py, 331, 8), Color(1, 1, 1, 0.2))
	L.draw_rect(Rect2(40, py, 331.0 * float(rep_i + 1) / float(rep_log.size()), 8), Color(1, 0.85, 0.3))
	L.draw_string(f, Vector2(0, py + 44), tr("Tocca per chiudere"), HORIZONTAL_ALIGNMENT_CENTER, 411, 18, Color(0.8, 0.93, 1))


func sec_result(win: bool) -> void:
	var i := int(LV.get("sec", 0))
	var q: Dictionary = Shared.SEC[i]
	var ok: bool = win or (str(LV.get("fk", "")) == "surv" and round_n >= 12)
	var c := Shared.load_save()
	var txt := ""
	if ok and not bool(c.get_value("sec", q.id, false)):
		c.set_value("sec", q.id, true)
		c.set_value("wallet", "pearls", int(c.get_value("wallet", "pearls", 0)) + int(q.perle))
		c.save(Shared.SAVE)
		var got := Shared.chest_give(str(q.chest))
		txt = "Campo segreto superato!"
		rew.append(["perla", int(q.perle), "Premio"])
		if got:
			rew.append(["forziere_" + str(q.chest), 1, "Forziere"])
		else:
			txt += "\nForzieri pieni: il forziere non è stato dato."
	elif ok:
		txt = "Premio già ritirato: questo era allenamento."
	else:
		txt = "Puoi riprovare quante volte vuoi."
	free_summary(txt)




# ---------------------------------------------------------------- campo di prova guidato
var tut_on := false
var tut_i := 0
var tut_layer: Control
var tut_wait := 0.0
var tut_hp0 := 0
const TUT := [
	{"t": "Benvenuto! Questo è un campo di prova: qui non perdi niente. Ti mostro le basi in un minuto; tocca «Avanti».", "k": "none"},
	{"t": "Questi sono i tuoi tre personaggi, color oro: Guerriero, Arciere ed Esploratore.", "k": "mine"},
	{"t": "Questo è un nemico, con i colori blu. Il computer muove le sue unità quando finisci il turno.", "k": "foes"},
	{"t": "Le due caselle con la torre sono le stazioni meteo. Per conquistarle porta una tua pedina sopra e restaci per qualche round: servono due pedine, una per stazione.", "k": "stations"},
	{"t": "GUERRIERO: prima linea. Vita 10, attacco 4, colpisce solo da vicino. Tocca il Guerriero per sceglierlo.", "k": "G", "inter": true},
	{"t": "Le caselle chiare sono dove può andare: tocca una per muoverlo. Un albero costa 2 passi invece di 1.", "k": "G", "inter": true},
	{"t": "ARCIERE: colpisce da 2 caselle di distanza (vita 6, attacco 4). Tocca l'Arciere.", "k": "A", "inter": true},
	{"t": "Avvicina l'Arciere finché il nemico è a tiro, poi toccalo per attaccare. Da 2 caselle non può contrattaccare!", "k": "foes", "inter": true},
	{"t": "ESPLORATORE: velocissimo (4 passi) ma fragile. Ottimo per arrivare per primo alle stazioni. Tocca l'Esploratore e muovilo dove vuoi.", "k": "E", "inter": true},
	{"t": "Hai cambiato idea? «Annulla» riporta l'unità dov'era, finché non attacca.", "k": "none"},
	{"t": "In alto a sinistra c'è il meteo del round: il vento spinge, la pioggia rallenta e indebolisce chi tira da lontano, la nebbia nasconde, il gelo apre i laghi. Toccalo per vedere il prossimo.", "k": "none"},
	{"t": "Le monete arrivano ogni round. Con «Recluta» (dal 2° round) scegli nuove unità, che compaiono sulla tua base e agiscono dal turno dopo. Ogni 3 round c'è anche un rinforzo gratuito.", "k": "none"},
	{"t": "Quando hai finito di muovere, tocca «Fine turno»: poi gioca il computer. Provaci!", "k": "none", "inter": true},
	{"t": "Ora gioca tu! Sono arrivati altri due nemici: sconfiggili tutti. Muovi, attacca e tocca «Fine turno».", "k": "foes", "inter": true},
	{"t": "Hai visto tutto! Nella campagna sbloccherai nuovi personaggi strada facendo. Buona fortuna!", "k": "none"},
]


func tut_begin() -> void:
	tut_on = true
	tut_i = 0
	tut_draw()


func tut_cells(k: String) -> Array:
	var out := []
	match k:
		"mine":
			for u in units:
				if u.o == 0:
					out.append(Vector2i(u.x, u.y))
		"foes":
			for u in units:
				if u.o == 1:
					out.append(Vector2i(u.x, u.y))
		"stations":
			for c in stations:
				out.append(c)
		"G", "A", "E":
			for u in units:
				if u.o == 0 and u.t == k:
					out.append(Vector2i(u.x, u.y))
	return out


func tut_unit(t: String):
	for u in units:
		if u.o == 0 and u.t == t:
			return u
	return null


func tut_draw() -> void:
	if tut_layer != null:
		tut_layer.queue_free()
	tut_layer = Control.new()
	tut_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(tut_layer)
	var st: Dictionary = TUT[tut_i]
	world.set_warn(tut_cells(str(st.k)))
	panel(tut_layer, "ui_pannello_info", Rect2(14, 626, 383, 178), 40)
	var tl := label(tut_layer, str(st.t), Rect2(34, 640, 343, 96), 15, Color(1, 1, 1))
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rects.erase("tut_next")
	if not bool(st.get("inter", false)):
		var last: bool = tut_i == TUT.size() - 1
		button(tut_layer, "tut_next", "Fine" if last else "Avanti", Rect2(110, 748, 191, 44), 22, 24)
		rects["tut_next"] = Rect2(110, 748, 191, 44)
	var sk := label(tut_layer, "Salta", Rect2(318, 634, 70, 24), 13, Color(1, 0.9, 0.6))
	rects["tut_skip"] = Rect2(318, 632, 70, 28)
	if tut_i == 7:
		tut_hp0 = 0
		for u in units:
			if u.o == 1:
				tut_hp0 += int(u.hp)


func tut_end() -> void:
	tut_on = false
	world.clear_warn()
	if tut_layer != null:
		tut_layer.queue_free()
		tut_layer = null
	rects.erase("tut_next")
	rects.erase("tut_skip")
	var c := Shared.load_save()
	c.set_value("tut", "prova", true)
	c.save(Shared.SAVE)


func tut_next() -> void:
	tut_i += 1
	if tut_i >= TUT.size():
		tut_end()
		if not over:
			finish(true, "Hai finito il campo di prova.")
		return
	if tut_i == 13:
		spawn("A", 1, 4, 6, {"mode": "guard", "wake": 1, "anchor": [4, 6]}, true)
		spawn("E", 1, 7, 5, {"mode": "guard", "wake": 1, "anchor": [7, 5]}, true)
	tut_draw()
	play("tap")


func tut_tap(pos: Vector2) -> bool:
	if over:
		return false
	if rects.has("tut_skip") and (rects["tut_skip"] as Rect2).has_point(pos):
		tut_end()
		if not over:
			finish(true, "Campo di prova finito.")
		return true
	var st: Dictionary = TUT[tut_i]
	if rects.has("tut_next") and (rects["tut_next"] as Rect2).has_point(pos):
		tut_next()
		return true
	if not bool(st.get("inter", false)):
		# solo «Avanti»: il resto è bloccato
		return true
	return false


func tut_poll(delta: float) -> void:
	if over or busy or tut_i >= TUT.size():
		return
	var st: Dictionary = TUT[tut_i]
	if not bool(st.get("inter", false)):
		return
	var ok := false
	match tut_i:
		4:
			ok = selected != null and selected.t == "G"
		5:
			var g = tut_unit("G")
			ok = g == null or g.moved
		6:
			ok = selected != null and selected.t == "A"
		7:
			var hp := 0
			for u in units:
				if u.o == 1:
					hp += int(u.hp)
			ok = hp < tut_hp0 or kills > 0
		8:
			var e = tut_unit("E")
			ok = e == null or e.moved
		12:
			ok = round_n >= 2
		13:
			ok = false
	if ok:
		tut_wait += delta
		if tut_wait > 0.5:
			tut_wait = 0.0
			tut_next()
	else:
		tut_wait = 0.0
