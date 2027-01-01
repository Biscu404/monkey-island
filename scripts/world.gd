extends Node2D
## The island.
## Host: owns the whole game state `S`, simulates it, and broadcasts it ~20x/sec.
## Client: sends keys to the host and draws the latest `S` it received.
## Dedicated server: a host with no local player and nothing drawn (runs headless, always on).
## Solo play is just hosting with nobody else connected.

signal leave(reason: String)

const PalmArt := preload("res://scripts/palm_art.gd")
const T = preload("res://scripts/tune.gd")
const Keys = preload("res://scripts/keys.gd")
const Settings = preload("res://scripts/settings.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Touch = preload("res://scripts/touch.gd")
const PauseMenu = preload("res://scripts/pause_menu.gd")
const DUST := preload("res://art/fx/dust.png")   # three 6x6 frames, tools/gen_dust_art.py
const Art = preload("res://scripts/art.gd")
const PlaneLayout = preload("res://scripts/plane_layout.gd")
const IslandMap = preload("res://scripts/island_map.gd")
const Zones = preload("res://scripts/islands/zones.gd")
const CanopyShader = preload("res://scripts/canopy.gdshader")
const Washup = preload("res://scripts/washup.gd")
const SkillTree = preload("res://scripts/skill_tree.gd")
const Sk = preload("res://scripts/skills.gd")
const XpLog = preload("res://scripts/xp_log.gd")
const Debug = preload("res://scripts/debug.gd")
const Craft = preload("res://scripts/craft.gd")
const Wheel = preload("res://scripts/wheel.gd")
const Building = preload("res://scripts/building.gd")
const BuildArt = preload("res://scripts/build_art.gd")
const Damage = preload("res://scripts/damage.gd")
const Improve = preload("res://scripts/improvements.gd")
const Home = preload("res://scripts/home.gd")
const Stockpile = preload("res://scripts/stockpile.gd")
const Roof = preload("res://scripts/roof.gd")
const Gate = preload("res://scripts/gate.gd")
const TableMenu = preload("res://scripts/table_menu.gd")
const Workshop = preload("res://scripts/workshop.gd")
const Ui = preload("res://scripts/ui_art.gd")
const Hud = preload("res://scripts/hud.gd")
const Pix = preload("res://scripts/pix.gd")
const Fire = preload("res://scripts/fire.gd")
const FireArt = preload("res://scripts/fire_art.gd")
const Plants = preload("res://scripts/plants.gd")
const TallGrass = preload("res://scripts/tall_grass.gd")
const Drawing = preload("res://scripts/drawing.gd")
const Flag = preload("res://scripts/flag.gd")
const Bridge = preload("res://scripts/bridge.gd")
const Currents = preload("res://scripts/currents.gd")
const SwimView = preload("res://scripts/swim_view.gd")
## All a swimmer can still ask for (chat has its own door). Picking another slot is allowed too.
const SWIM_CMDS := ["drop", "speed", "tp", "ap_give", "ap_zero", "strike_up", "guard_up", "unhold"]
const Traps = preload("res://scripts/traps.gd")
const Hills = preload("res://scripts/hills.gd")
const Graves = preload("res://scripts/graves.gd")
const Holes = preload("res://scripts/holes.gd")
const Sounds = preload("res://scripts/noise.gd")
const DebugMenu = preload("res://scripts/debug_menu.gd")
const Animals = preload("res://scripts/animals.gd")
const Chickens = preload("res://scripts/chickens.gd")
const Lizards = preload("res://scripts/lizards.gd")
const ChickenView = preload("res://scripts/chicken_view.gd")
const Night = preload("res://scripts/night.gd")
const Shots = preload("res://scripts/shots.gd")
const Pose = preload("res://scripts/pose.gd")
const Parts = preload("res://scripts/island_parts.gd")
const FALL_SECS := 0.4   # the knocked-down animation, drawing only
const Felling = preload("res://scripts/felling.gd")
const Mining = preload("res://scripts/mining.gd")
const FallView = preload("res://scripts/fall_view.gd")
const Vines = preload("res://scripts/vines.gd")
const Bots = preload("res://scripts/bots/bots.gd")
const BotPanel = preload("res://scripts/bots/panel.gd")

const SAVE_PATH := "user://island.save"
const SAVE_PATHS := {"big": SAVE_PATH, "small": "user://test_island.save", "sector1": "user://sector1.save"}   # each island keeps its own save

var island_id := "big"   # host: which island this is; a client learns it from the first snapshot

var flags := Flag.new()      # how flags look on this screen
var graves := Graves.new()   # how graves look on this screen
var drawing := Drawing.new()   # maps and signs: its own file, with its own calls between host and screens
var is_host := false
var dedicated := false
var save_path := SAVE_PATH
var dug_view := {"holes": [], "earth": []}   # client: the holes and fresh earth this player was told of
var _dug_sent := {}   # host: peer -> hash of what they were last told
var e_down := -1.0    # when E went down on something that can also be held
var e_holding := false
var player_key := ""    # client: secret that proves the sleeping body with our name is ours
var show_ip := false
var wanted_name := ""
var my_name := ""
var bot := false
var is_admin := false   # may change the island's time speed (T)
var is_owner := false   # listed in admins.txt (or hosting): may make others admins
var admins := []        # host only: names allowed to change the time speed (server/admins.txt)
var bots                # host only: the computer survivors (scripts/bots/bots.gd), null until there are any
var bots_wanted := 0    # --bots N

var plants := {}        # planted things as this screen knows them: id -> public record (plants.gd)
var e_hold := {}        # client: E held on a plant {id, t, sent}
var S := {}             # the whole game state (host: authoritative, client: last snapshot)
var seen: Array = []    # the animals near this screen's survivor, as the host last sent them (animals.gd)
var anims := {}         # animal id -> {draw, st, since}: smoothing and animation, presentation only
var deck := {}          # square -> what is laid there (bridge.gd). Host: S.deck. Never in a snapshot
var line_from := Vector2.INF   # client: the first end of the alarm being strung
var coco: Dictionary = {}   # palms that are not full: key -> {"n": missing, "t": since}. S.coco on the host
var felled := {}        # client: trees down (the host's are S.cut and S.big). Never in a snapshot
var felled_big := {}
var broken := {}        # client: rocks mined away (the host's are S.broken). Never in a snapshot
var treeless := {}      # client: trees kept away (the host's are S.treeless)
var told_big := {}      # host: tree -> who was told it takes two
var fall_view: Node2D   # trees shaking and falling, above the leaf roof
var fire_view := FireArt.new()
var reveal_radius := REVEAL_RADIUS
var peer_names := {}    # host only: peer id -> player name
var respawn_at := {}    # host only: player name -> real ms when they may start a new survivor
var serving := false    # hosting from inside the game with the door open: the island outlives the host's survivor
var back_as := ""       # the host's dead survivor, waiting to wash up again ("" = not waiting)
var back_at := 0        # real ms when they do
var back_why := ""      # what killed them
var keys := {}          # host only: player name -> secret key (kept out of the snapshots)
var points := {}        # host only: player name -> action points (private: never in the snapshots)
var paid := {}          # host only: player name -> highest Survival level already paid out in points
var variety := {}       # host only: player name -> today's XP per skill, levels gained and the bonus (skills.gd)
var xp_log: XpLog       # a server or a hosted game only: the hidden record of XP
var given := {}         # host only: today's XP from each other survivor (skills.gd allow)
var known_gates: Array = []   # client: the gates that let you through (gate.gd)
var _gates_sent := {}        # host: peer id -> hash of that list as last sent
var points_sent := {}   # host only: peer id -> the balance that peer was last told
var my_points := -1     # client: my own balance, -1 until the server says
var homes_here: Array = []   # host: {pos, lv} of the fires that make a home (home.gd)
var home_secs := 0.0
var home_sent := {}          # host: peer -> the icon numbers it was last told
var my_home: Array = [0, false, 0]   # client: [level, at home, how full]
var ap_choice := {}     # host only: {on, hours} picked in the menu, empty = keep what the save says

# presentation only
var disp := {}          # name -> smoothed draw position
var walk := {}          # name -> walk animation phase
var grass_view := {}    # square -> burning: what this PC knows of burnt tall grass
var fell := {}          # name -> when this screen saw them go down
var stood := {}         # name -> when they were last drawn on their feet
var bubbles := {}       # name -> {text, until}
var sounds: Node         # who hears what, and the marks on screen (noise.gd)
var near_fx: Array = []  # client: markers sent only to me, waiting to be shown
var toasts := []        # [{text, until}]
var warned := {}        # client: how far each low bar has warned (Hud.warning)
var drift_dark: ColorRect  # black while you drift ashore
var _sea_got := 0.0        # `clock` when the last state came
var swimmers := {}         # name -> how this screen is drawing them in the water (swim_view.gd)
var blink: Control      # the slow blink over a bar that is nearly empty
var low_bars: Array = []   # the rows of the needs board under T.WARN_BAD
var map                 # the island: where you can walk, what places are called, how they are drawn (scripts/island_map.gd)
var clock := 0.0
var pointed := {}       # client: the item under the mouse (see _pointed), {} = none
var looked_id := 0      # client: the stash opened under the mouse, 0 = none
var drag_slot := -1     # client: the slot whose item is being dragged, -1 = none
var drag_from := Vector2.ZERO
var ui_root: Control      # everything on the HUD layer, blown up by "Text and menu size"
var pause: CanvasLayer    # the Esc menu, while it is open
var guard_on := false     # "press on/off": guard and sprint stay until pressed again
var sprint_on := false
var fight_until := 0.0  # client: in a fight until then, so item hints stay out of the way
var aiming := false     # client: Z is held, the throw line shows
var flights := {}       # client: things in the air, to draw (shots.gd)
var ips := ""

var send_timer := 0.0
var last_dir := Vector2.ZERO
var last_shift := false
var last_aim := Vector2.ZERO
var my_aim := Vector2(1, 0)
var fx_seen := {}       # snapshot marker id -> true (so each hit/miss shows once on this screen)
var fx_ready := false
var shake := 0.0         # screen shake from nearby hits (presentation only)
var floats := []        # [{text, pos, color, t0}] rising hit/miss/block words
var snap_timer := 0.0
var parts := Parts.new()   # what is only sent when it changes
var land_timer := 0.0      # until the next look at which land will be needed soon
var save_timer := 0.0
var lamp_secs := 0.0   # real seconds not yet taken off the lit lamps (they burn in whole ones)
var spoil_at := -1.0   # world time of the last _spoil, for a lizard in a stash
var spoil_timer := 0.0
var bot_timer := 0.0
var bot_dir := Vector2.ZERO
# test build (T.TEST_BUILD): the S1 -> S4 walk timer, the spawn-jump key, and the automatic walker used to time the route
var walk_state := 0          # 0 idle, 1 ready at S1, 2 running, 3 done
var walk_t := 0.0           # real seconds since leaving S1
var walk_dist := 0.0        # units walked since leaving S1
var walk_last := Vector2.ZERO
var walk_msg := ""
var walk_test := false      # --walk-test: the local survivor walks the S1 -> S4 route by itself, prints the time, quits
var wt_i := 1               # next route point the walker heads for
var wt_ms0 := 0
var wt_ticks := 0
var wt_dist := 0.0
var dbg_done := false
const ROOF_STEP := 64.0
const PANEL_STEP := 0.05      # of a hundred: a bar is 190 pixels wide
const SMALL_REACH := 160.0    # things lying about, with the name over them
const BUILD_REACH := 200.0
const VIEW_MARGIN := 300.0    # how far past the screen _view_rect reaches
# How far past the screen's edge a thing can stand and still show on it (the largest picture of its kind).
const GROUND_REACH := 100.0   # island_map.draw adds its own margins to this
const SPOT_REACH := 64.0
const TREE_REACH_SIDE := 250.0
const TREE_REACH_UP := 75.0
const TREE_REACH_DOWN := 530.0   # the biggest crown's top is this far above its foot
# the leaf roof sits above its trunk: how much of the view's margin it can do without, on each side
const ROOF_SPARE_SIDE := 55.0
const ROOF_SPARE_UP := 140.0
const ROOF_SPARE_DOWN := -130.0   # a big crown reaches far up from a foot below the screen
const REVEAL_RADIUS := 100.0   # world units: the see-through circle in the leaves
const REVEAL_EDGE := 28.0
var fps_test := 0.0         # --fps-test=S: measure the frame rate for S seconds, print it, quit
var fps_times := PackedFloat32Array()
var fps_last := 0
var fps_t := 0.0

var cam: Camera2D
var overlay: Node2D
var roofs := {}                # which squares are roofed (roof.gd); emptied whenever a build changes
var wall_cells := {}           # which squares wall pictures join to (build_art.gd); emptied with `roofs`
var canopy_node: Node2D      # the leaf roof, above everyone
var panels: Control          # the corner panels, a layer of the HUD
var panels_key: Array = []   # what they were last drawn showing
var roof_rect := Rect2()     # what the leaf roof was last drawn for
var roof_key: Array = []     # ...and everything else that decides how it looks
var flyer_node: Node2D
var hidden_node: Node2D     # your own survivor, faded, while the tall grass hides them
var reveal := 0.0            # 0..1, how open the see-through circle is
var zoom_target := ZOOM_PLAY # one of the three views; admins may go on out to see more of the land
var admin_map := false       # admins: the plain map of the whole island, opened and closed with M only
var zoom_land := ZOOM_PLAY   # the view of the land to go back to when the admin map closes
var zoom_admin := false      # was admin mode on last frame? Leaving it goes back to the normal view
# this screen's Ctrl: is it held, were you down when it went down, when, and what you asked for last
var crouch_held := false
var crouch_was := false
var crouch_at := 0.0
var my_crouch := false
var my_crouch_until := -1.0
var zoom_now := ZOOM_PLAY
const ZOOM_PLAY := T.ZOOM_NORMAL   # the view you start with
const ZOOM_MAP_MAX := 0.69    # the closest the admin map zooms in
const ZOOM_STEP := 1.35      # one step of the view
const ZOOM_NOTCHES := 3       # wheel notches for one step, so a brushed wheel does nothing
const ZOOM_PAUSE := 600       # ms: notches further apart than this don't add up
const ZOOM_GLIDE := 9.0       # how fast the camera glides to the new view
var _notches := 0.0           # notches so far, in (+) or out (-)
var _notched := 0             # ms of the last one
var hud: Control
var build_mode := ""     # client: the kind whose outline follows the mouse, "" = not building
var glow_node: Node2D    # warm light round lit fires
var glow_tex: GradientTexture2D
var sky := Night.new()     # the dark layer and what goes with it (night.gd)
var wheel_open := false      # client: B
var wheel_pick := ""          # client, fingers: the thing on the wheel tapped once
var menu_press := Vector2.INF # client, fingers: where the finger came down on the wheel or outside the table
var wheel_group := 0         # client: the group showing on the wheel, kept between openings
var table_id := 0            # client: the crafting table whose menu is open, 0 = none
var table_pick := "rope"     # client: the recipe clicked in that menu
var chat: LineEdit
var skill_ui: Control
var debug_ui: Control   # the F1 menu, made the first time it is opened
var wash_view := Washup.new()   # this screen's junk and gulls
var dbg_info := false   # debug menu: frame rate, position and nearby spots on screen
var hide_boxes := false # debug menu: no grey boxes at the top of this screen (needs, clock, points, area name)
var touch: Touch       # the phone's sticks and buttons, only on a phone or with --touch


func setup(host: bool, player_name: String, networked: bool, as_bot := false) -> void:
	is_host = host
	wanted_name = player_name
	show_ip = host and networked
	serving = host and networked
	bot = as_bot


func setup_server(path: String, speed: float) -> void:
	is_host = true
	dedicated = true
	save_path = path
	if speed > 0:
		set_meta("speed_override", speed)


func _ready() -> void:
	if Settings.phone:
		Settings.bus.changed.connect(_on_setting)
	drawing.w = self
	flags.w = self
	graves.w = self
	drawing.name = "Drawing"
	add_child(drawing)
	sounds = Sounds.new()
	sounds.w = self
	sounds.name = "Sounds"
	add_child(sounds)
	map = IslandMap.get_map(island_id)
	if dedicated:
		_load_or_new()
		_load_admins()
		_start_xp_log()
		if has_meta("speed_override"):
			S.speed = float(get_meta("speed_override"))
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
		print("[mi] island day %d, time speed x%d, %d survivors on file" % [int(S.time / T.DAY) + 1, int(S.speed), S.players.size()])
		if bots_wanted > 0:
			Bots.start_from_line(self, bots_wanted)
		return
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map.build_overview()
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED   # the ground grain and the sea tile
	canopy_node = Node2D.new()
	canopy_node.z_index = 5
	canopy_node.material = ShaderMaterial.new()
	canopy_node.material.shader = CanopyShader
	canopy_node.draw.connect(func(): map.decor.draw_canopy(canopy_node, roof_rect))
	hidden_node = Node2D.new()
	hidden_node.modulate.a = 0.55
	hidden_node.draw.connect(_draw_own_hidden)
	add_child(hidden_node)
	add_child(canopy_node)
	flyer_node = Node2D.new()   # insects and falling leaves, over the leaf roof
	flyer_node.z_index = 5
	flyer_node.draw.connect(func():
		if not admin_map:
			map.decor.scenery.draw_flyers(flyer_node, _view_rect(), clock)
			for e in seen:   # parrots sit in the tree tops, so they are over the leaves too
				if Animals.is_parrot(e.kind) and anims.has(e.id):
					_draw_animal(e, flyer_node))
	add_child(flyer_node)
	fall_view = FallView.new()
	fall_view.w = self
	fall_view.z_index = 5
	add_child(fall_view)
	sky.make(self)   # over everything added so far, under the names
	walk_test = T.TEST_BUILD and map.route.size() > 1 and OS.get_cmdline_user_args().has("--walk-test")
	if T.TEST_BUILD:
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--fps-test="):
				fps_test = float(a.get_slice("=", 1))
	var fade := Gradient.new()
	fade.set_color(0, Color(1.0, 0.62, 0.26, 1.0))
	fade.set_color(1, Color(1.0, 0.45, 0.15, 0.0))
	glow_tex = GradientTexture2D.new()
	glow_tex.gradient = fade
	glow_tex.fill = GradientTexture2D.FILL_RADIAL
	glow_tex.fill_from = Vector2(0.5, 0.5)
	glow_tex.fill_to = Vector2(0.5, 0.0)
	glow_node = Node2D.new()
	glow_node.z_index = 4   # over the ground and people, under the leaf roof
	glow_node.material = CanvasItemMaterial.new()
	glow_node.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow_node.draw.connect(_draw_glow)
	add_child(glow_node)
	overlay = Node2D.new()
	overlay.z_index = 6
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	overlay.draw.connect(_draw_overlay)
	add_child(overlay)
	cam = Camera2D.new()
	cam.zoom = Vector2(ZOOM_PLAY, ZOOM_PLAY)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 6.0
	add_child(cam)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sharp := ShaderMaterial.new()
	sharp.shader = preload("res://scripts/hud_sharp.gdshader")
	hud.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hud.material = sharp
	hud.draw.connect(_draw_hud)
	panels = Control.new()
	panels.set_anchors_preset(Control.PRESET_FULL_RECT)
	panels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panels.show_behind_parent = true
	panels.draw.connect(_draw_panels)
	panels.use_parent_material = true
	hud.add_child(panels)
	drift_dark = ColorRect.new()
	drift_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	drift_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drift_dark.color = Color(0, 0, 0, 0)
	layer.add_child(drift_dark)
	blink = Control.new()
	blink.set_anchors_preset(Control.PRESET_FULL_RECT)
	blink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blink.visible = false
	blink.draw.connect(_draw_blink)
	panels.add_child(blink)
	ui_root = Control.new()
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui_root)
	ui_root.add_child(hud)
	chat = LineEdit.new()
	chat.placeholder_text = "Say something... (Enter to send, Esc to cancel)"
	chat.max_length = 70
	chat.anchor_top = 1.0
	chat.anchor_bottom = 1.0
	chat.offset_left = 16
	chat.offset_right = 436
	chat.offset_top = -52
	chat.offset_bottom = -18
	var wooden := StyleBoxTexture.new()
	wooden.texture = Ui.TRAY
	wooden.set_texture_margin_all(16)
	wooden.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	wooden.set_content_margin_all(10)
	for look in ["normal", "focus"]:
		chat.add_theme_stylebox_override(look, wooden)
	chat.add_theme_color_override("font_color", Ui.LIGHT)
	chat.add_theme_color_override("font_placeholder_color", Ui.LIGHT_SOFT)
	chat.hide()
	chat.text_submitted.connect(_on_chat_submitted)
	ui_root.add_child(chat)
	skill_ui = SkillTree.new()
	skill_ui.world = self
	ui_root.add_child(skill_ui)
	drawing.make_screen(ui_root)
	if Touch.wanted() and not bot:
		touch = Touch.new()
		touch.world = self
		add_child(touch)
		# the keyboard covers the lower half of a phone: the chat line is typed at the top
		chat.anchor_left = 0.5
		chat.anchor_right = 0.5
		chat.anchor_top = 0.0
		chat.anchor_bottom = 0.0
		chat.offset_left = -210
		chat.offset_right = 210
		chat.offset_top = 16
		chat.offset_bottom = 50
		chat.placeholder_text = "Say something..."
	_fit_ui()

	if show_ip:
		var list := []
		for a in IP.get_local_addresses():
			if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254"):
				list.append(a)
		ips = ", ".join(list.slice(0, 2))

	if is_host:
		_load_or_new()
		if serving:
			_start_xp_log()
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
		my_name = _join_player(1, wanted_name)
		print("[mi] hosting as ", my_name)
		if bots_wanted > 0:
			Bots.start_from_line(self, bots_wanted)
	else:
		multiplayer.connected_to_server.connect(_on_connected)
		multiplayer.connection_failed.connect(_on_connection_failed)
		multiplayer.server_disconnected.connect(_on_server_disconnected)


func _exit_tree() -> void:
	map.decor.finish()   # background tree work ends before the game does
	if is_host:
		_save()
		if xp_log != null:
			xp_log.close()


func _start_xp_log() -> void:
	xp_log = XpLog.new()
	xp_log.clean(Time.get_unix_time_from_system())


func _notification(what: int) -> void:
	if (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED) and touch != null:
		touch.drop_all()
	if what == NOTIFICATION_APPLICATION_PAUSED and is_host and not S.is_empty():
		_save()   # a phone may close the app without asking once you have left it
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not dedicated and not S.is_empty():
		_release_combat()
		_drop_toggles()
		crouch_release()
	if (what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE) and is_host:
		_save()
		if xp_log != null:
			xp_log.close()


# =====================================================================
#  Networking glue
# =====================================================================

func _on_connected() -> void:
	srv_hello.rpc_id(1, wanted_name, player_key, T.PROTOCOL)


func _on_connection_failed() -> void:
	leave.emit("Couldn't reach the island. The server may be restarting for an update. Try again in a minute.")


func _on_server_disconnected() -> void:
	if kicked == "":
		leave.emit("Lost connection to the island (the server may have been switched off). Your survivor is asleep there; press Play to wake up.")


func _on_peer_disconnected(id: int) -> void:
	if not peer_names.has(id):
		return
	drawing.close(id)
	var p: Dictionary = S.players[peer_names[id]]
	if xp_log != null:
		xp_log.flush_player(p.name)
	p.asleep = true
	p.peer = 0
	_wash_up(p)
	p.input = Vector2.ZERO
	p.shift = false
	p.run = false
	p.act = ""
	p.want_strike = false
	p.want_guard = false
	p.buf = ""
	Debug.set_mode(self, p, false)
	if p.cs in ["guard", "wind", "throw"] or charging(p):
		p.cs = ""
		p.charge = -1.0
	_tell_all("%s fell asleep." % p.name)
	print("[mi] ", p.name, " left")
	peer_names.erase(id)
	points_sent.erase(id)


@rpc("any_peer", "call_remote", "reliable")
func srv_hello(want: String, key: String, protocol: int) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	if protocol != T.PROTOCOL:
		cl_kick.rpc_id(id, "Your game is a different version from the island server. Download the latest Beyond the Reef zip and try again.")
		print("[mi] refused peer ", id, ": protocol ", protocol, " (server has ", T.PROTOCOL, ")")
		get_tree().create_timer(1.0).timeout.connect(func():
			if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
				multiplayer.multiplayer_peer.disconnect_peer(id))
		return
	var nm := _join_player(id, want, key)
	if nm == "":
		var who := want.strip_edges().substr(0, 16)
		var left := int(ceil((respawn_at.get(who, 0) - Time.get_ticks_msec()) / 1000.0))
		cl_kick.rpc_id(id, "You died. You can start a new survivor in %d s." % maxi(left, 1))
		return
	cl_welcome.rpc_id(id, nm, _is_admin(nm), _is_owner(nm))
	cl_parts.rpc_id(id, Parts.pack(Parts.all(S)), true)
	cl_deck.rpc_id(id, deck_packed())
	cl_grass.rpc_id(id, grass_now())
	cl_felled.rpc_id(id, S.cut, S.big)
	cl_coco.rpc_id(id, S.coco)
	cl_broken.rpc_id(id, S.broken)
	cl_plants.rpc_id(id, Plants.all_public(self))
	cl_treeless.rpc_id(id, S.treeless)
	points_sent.erase(id)   # tell them their balance with the next snapshot
	_gates_sent.erase(id)
	print("[mi] ", nm, " joined (peer ", id, ")")


@rpc("any_peer", "call_remote", "unreliable_ordered")
func srv_input(dir: Vector2, aim: Vector2, shift := false) -> void:
	if not is_host:
		return
	var p := _player_of(multiplayer.get_remote_sender_id())
	if not p.is_empty():
		p.input = dir.limit_length(1.0)
		p.shift = shift
		if aim.length() > 0.1:
			_set_aim(p, aim.normalized())


@rpc("any_peer", "call_remote", "reliable")
func srv_cmd(cmd: String, arg: int) -> void:
	if is_host:
		_on_cmd(multiplayer.get_remote_sender_id(), cmd, arg)


func _send_throw(at: Vector2) -> void:
	if is_host:
		_on_throw(1, at)
	else:
		srv_throw.rpc_id(1, at)


@rpc("any_peer", "call_remote", "reliable")
func srv_throw(at: Vector2) -> void:
	if is_host:
		_on_throw(multiplayer.get_remote_sender_id(), at)


func _on_throw(peer: int, at: Vector2) -> void:
	var p := _player_of(peer)
	if not p.is_empty() and Chickens.carrying(p):
		_tell(p, "Your hands are full.")
	elif not p.is_empty() and not map.swimming(p.pos):
		Shots.press(self, p, at)


## Host: something is in the air / is not any more. Every screen is told once.
func shot_started(id: int, from: Vector2, dir: Vector2, dist: float, kind: String) -> void:
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_shot.rpc(id, from, dir, dist, kind)
	cl_shot(id, from, dir, dist, kind)


func shot_ended(id: int) -> void:
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_shot_end.rpc(id)
	cl_shot_end(id)


@rpc("authority", "call_remote", "reliable")
func cl_shot(id: int, from: Vector2, dir: Vector2, dist: float, kind: String) -> void:
	if not dedicated:
		flights[id] = {"from": from, "dir": dir, "dist": dist, "kind": kind, "t0": clock}


@rpc("authority", "call_remote", "reliable")
func cl_shot_end(id: int) -> void:
	flights.erase(id)


@rpc("any_peer", "call_remote", "reliable")
func srv_chat(msg: String) -> void:
	if is_host:
		_on_chat(multiplayer.get_remote_sender_id(), msg)


@rpc("authority", "call_remote", "unreliable_ordered")
func cl_state(packed: PackedByteArray) -> void:
	if not parts.ready:
		return
	var state: Dictionary = bytes_to_var(packed.decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	parts.fill(state)
	if S.is_empty():
		print("[mi] got island state: ", state.players.size(), " survivors")
		_use_island(state.get("island", "big"))
	S = state
	_sea_got = clock
	map.decor.cut = felled
	map.decor.big = felled_big
	map.decor.broken = broken
	map.decor.gone = treeless
	map.decor.grass.burnt = grass_view
	map.deck = deck


## What changed in the slow parts of the island (island_parts.gd), or all of them for someone who has just joined.
@rpc("authority", "call_remote", "reliable")
func cl_parts(packed: PackedByteArray, everything: bool) -> void:
	parts.take(Parts.unpack(packed), everything)
	roofs = {}
	wall_cells = {}
	if not S.is_empty():
		parts.fill(S)


## A client draws and names the same island the host is on.
func _use_island(which: String) -> void:
	island_id = which
	if map.id == which:
		return
	map.decor.finish()
	map = IslandMap.get_map(which)
	map.deck = deck
	_wet.clear()
	map.build_overview()
	map.decor.cut = felled
	map.decor.big = felled_big
	map.decor.broken = broken
	map.decor.gone = treeless


## The whole deck, as x, y, kind triples: sent once, to someone who has just joined.
@rpc("authority", "call_remote", "reliable")
func cl_deck(packed: PackedInt32Array) -> void:
	deck.clear()
	for i in range(0, packed.size(), 3):
		deck[Vector2i(packed[i], packed[i + 1])] = packed[i + 2]
	if not deck.is_empty():
		print("[mi] bridges and floors: %d squares" % deck.size())


## One square laid (kind) or taken up (0).
@rpc("authority", "call_remote", "reliable")
func cl_deck_change(c: Vector2i, kind: int) -> void:
	if kind == 0:
		deck.erase(c)
	else:
		deck[c] = kind


func deck_packed() -> PackedInt32Array:
	var out := PackedInt32Array()
	for c in deck:
		out.append_array([c.x, c.y, deck[c]])
	return out


func _send_deck(c: Vector2i, kind: int) -> void:
	if bots != null:
		bots.terrain_changed(Bridge.centre(c))
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_deck_change.rpc(c, kind)


## Which tall grass has burned (true while still burning): sent on joining and when it changes.
@rpc("authority", "call_remote", "reliable")
func cl_grass(now: Dictionary) -> void:
	grass_view = now
	map.decor.grass.burnt = now


func grass_now() -> Dictionary:
	var out := {}
	for k in S.get("burnt", {}):
		out[k] = S.burnt[k].left > 0.0
	return out


func _grass_changed() -> void:
	grass_view = grass_now()
	map.decor.grass.burnt = grass_view
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_grass.rpc(grass_view)


## Set a patch alight. `fire` counts the patches one fire has taken, shared between them.
func light_grass(k: Vector2i, fire := {"n": 0}) -> void:
	if not S.has("burnt"):
		S["burnt"] = {}
	var g: Dictionary = map.decor.grass.patch(k)
	if g.is_empty() or S.burnt.has(k) or fire.n >= T.GRASS_FIRE_MOST:
		return
	fire.n += 1
	S.burnt[k] = {"left": T.GRASS_BURN, "at": S.time, "fire": fire, "spread": false}
	for e in S.builds + S.stashes:   # leaf walls and leaf stashes inside catch by the usual rules
		var kind: String = e.get("kind", "leaf_stash")
		if kind in ["leaf_wall", "leaf_stash", "leaf_shade", "gate", "hut_roof"] and e.get("done", true) and TallGrass.inside(g, e.pos) and Fire.burnable(self, e):
			e["burn"] = T.BURN_SECS[kind]
	_grass_changed()


func _grass_tick(secs: float) -> void:
	var changed: bool = S.get("burnt", {}).size() != grass_view.size()   # a loaded or reset island
	for k in S.get("burnt", {}).keys():
		var b: Dictionary = S.burnt[k]
		if b.left > 0.0:
			b.left = maxf(0.0, b.left - secs)
			changed = changed or b.left <= 0.0
			if not b.spread and b.left < T.GRASS_BURN * 0.7:
				b.spread = true
				var g: Dictionary = map.decor.grass.patch(k)
				for other in map.decor.grass.patches_in(Rect2(g.pos, Vector2.ZERO).grow(g.rx + T.GRASS_SPREAD)):
					var gap: float = g.pos.distance_to(other.pos) - (g.rx + g.ry + other.rx + other.ry) * 0.5
					if gap <= T.GRASS_SPREAD:
						light_grass(other.key, b.fire)
		elif S.time - b.at > T.GRASS_REGROW * T.DAY:
			S.burnt.erase(k)
			changed = true
	if changed:
		_grass_changed()


## Something lying in tall grass or under the leaves that I am too far off to see.
func _concealed(pos: Vector2) -> bool:
	var mine: Vector2 = disp.get(my_name, Vector2.INF)
	if Roof.hides(self, pos, mine):
		return true
	return mine.distance_to(pos) > T.GRASS_SEE and (map.decor.grass.covers(pos) or map.decor.under_canopy(pos))


## Every felled tree, sent once to someone who has just joined, and again if the island is reset.
@rpc("authority", "call_remote", "reliable")
func cl_felled(cut: Dictionary, big: Dictionary) -> void:
	felled.clear()
	felled.merge(cut)
	felled_big.clear()
	felled_big.merge(big)


## Every mined rock, sent like the felled trees.
@rpc("authority", "call_remote", "reliable")
func cl_broken(rocks: Dictionary) -> void:
	broken.clear()
	broken.merge(rocks)


## One rock mined away (time >= 0) or back (-1).
@rpc("authority", "call_remote", "reliable")
func cl_broken_change(key: Vector2i, time: float) -> void:
	if time < 0.0:
		broken.erase(key)
	else:
		broken[key] = time


func set_broken(key: Vector2i, time: float) -> void:
	S.broken[key] = time
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_broken_change.rpc(key, time)


func clear_broken(key: Vector2i) -> void:
	S.broken.erase(key)
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_broken_change.rpc(key, -1.0)


## Trees kept away because something of a survivor's is where they stand.
@rpc("authority", "call_remote", "reliable")
func cl_treeless(keys: Dictionary) -> void:
	treeless.clear()
	treeless.merge(keys)


## One tree down (time >= 0) or grown back (-1).
@rpc("authority", "call_remote", "reliable")
func cl_felled_change(key: Vector2i, time: float, giant: bool) -> void:
	if time < 0.0:
		felled.erase(key)
		felled_big.erase(key)
		return
	felled[key] = time
	if giant:
		felled_big[key] = true


# --- coconuts: a palm holds what its place gives (island_decor.gd); only the ones picked from are remembered ---

func _coco_book() -> Dictionary:
	return S.coco if S.has("coco") else coco


## Coconuts hanging on the palm at `key` now. They come back one at a time, all of them in FOOD_REFILL_HOURS.
func coconuts(key: Vector2i) -> int:
	var t: Array = map.decor.tree_at(key)
	return 0 if t.is_empty() or not map.decor.is_palm(t) else coconuts_of(t)


func coconuts_of(t: Array) -> int:
	var key := Vector2i(t[0])
	if (S.cut if S.has("cut") else felled).has(key) or S.get("falls", []).any(func(f): return f.key == key):
		return 0
	var cap: int = map.decor.coconut_cap(t)
	var rec: Dictionary = _coco_book().get(key, {})
	return cap if rec.is_empty() else cap - ceili(_missing(rec, cap) - 0.001)


func _missing(rec: Dictionary, cap: int) -> float:
	return maxf(0.0, rec.n - (S.time - rec.t) * cap / (T.FOOD_REFILL_HOURS * 3600.0))


# --- berry bushes: the same memory as the palms; a bush's key is its own foot, clear of every trunk ---

## Handfuls on the bush at `key` now.
func berries_on(key: Vector2i) -> int:
	var cap: int = map.decor.bush_cap(key)
	var rec: Dictionary = _coco_book().get(key, {})
	return cap if cap == 0 or rec.is_empty() else cap - ceili(_missing(rec, cap) - 0.001)


## Is something of a survivor's standing where the bush at `p` grows?
func bush_hidden(p: Vector2) -> bool:
	var near := func(e): return p.distance_to(e.pos) < T.BUSH_HIDE
	return S.builds.any(func(b): return b.done and b.kind != Roof.KIND and near.call(b)) or S.stashes.any(near) or plants.values().any(near)


func _food_cap(key: Vector2i) -> int:
	var cap: int = map.decor.bush_cap(key)
	if cap > 0:
		return cap
	var t: Array = map.decor.tree_at(key)
	return 0 if t.is_empty() else map.decor.coconut_cap(t)


## Host: one coconut or one handful is picked.
func take_coconut(key: Vector2i) -> void:
	var cap := _food_cap(key)
	var missing: float = _missing(S.coco[key], cap) if S.coco.has(key) else 0.0
	_set_coco(key, {"n": missing + 1.0, "t": S.time})


## Host: `rec` empty means the palm is full again.
func _set_coco(key: Vector2i, rec: Dictionary) -> void:
	if rec.is_empty():
		if not S.coco.erase(key):
			return
	else:
		S.coco[key] = rec
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_coco_change.rpc(key, rec)


func _refill_palms() -> void:
	for key in S.coco.keys():
		var cap := _food_cap(key)
		if cap == 0 or _missing(S.coco[key], cap) <= 0.001:
			_set_coco(key, {})


## Every palm and bush that is not full, sent to someone who has just joined.
@rpc("authority", "call_remote", "reliable")
func cl_coco(all: Dictionary) -> void:
	coco.clear()
	coco.merge(all)


@rpc("authority", "call_remote", "reliable")
func cl_coco_change(key: Vector2i, rec: Dictionary) -> void:
	if rec.is_empty():
		coco.erase(key)
	else:
		coco[key] = rec


## Host: a tree comes down.
func set_cut(key: Vector2i, time: float, giant: bool) -> void:
	S.cut[key] = time
	if giant:
		S.big[key] = true
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_felled_change.rpc(key, time, giant)
	Plants.tick(self)   # light may have changed


## Host: it has grown back.
func clear_cut(key: Vector2i) -> void:
	S.cut.erase(key)
	S.big.erase(key)
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_felled_change.rpc(key, -1.0, false)
	Plants.tick(self)


## Every plant, sent once to someone who has just joined (and if the island is reset); after that only changes.
@rpc("authority", "call_remote", "reliable")
func cl_plants(list: Array) -> void:
	plants.clear()
	for rec in list:
		plants[rec.id] = rec


@rpc("authority", "call_remote", "reliable")
func cl_plant(rec: Dictionary) -> void:
	plants[rec.id] = rec


@rpc("authority", "call_remote", "reliable")
func cl_plant_gone(id: int) -> void:
	plants.erase(id)


## What goes to the players 20 times a second: people, the clock and what is happening right now. The deck, the felled
## trees, the burnt grass and everything in island_parts.gd are sent when they change.
func snapshot() -> PackedByteArray:
	var out := S.duplicate()
	out.erase("deck")
	out.erase("homes")   # animals go to each player separately, only the ones near them
	out.erase("loose")
	out.erase("cut")
	out.erase("big")
	out.erase("broken")
	out.erase("flotsam")   # what the sea holds is nobody's business
	out.erase("coco")
	out.erase("burnt")
	out.erase("wash_last")   # the host's own memory
	out.erase("gate_known")   # each player only hears which gates know them
	for part in Parts.LISTS + Parts.TABLES:
		out.erase(part)
	out.players = Parts.light(S.players)
	out.erase("shots")   # sent once each, by cl_shot
	out.erase("holes")   # secret: see holes.gd
	out.erase("earth")
	out.erase("plants")   # sent on their own, only what changed
	if out.has("fx"):
		out.fx = out.fx.filter(func(f): return not f.kind in T.LOCAL_FX)
	return var_to_bytes(out).compress(FileAccess.COMPRESSION_DEFLATE)


@rpc("authority", "call_remote", "unreliable_ordered")
func cl_animals(list: Array) -> void:
	_see(list)


func _see(list: Array) -> void:
	seen = Animals.unpack(list)
	var now := {}
	for e in seen:
		var d: Dictionary = anims.get(e.id, {"draw": e.pos, "st": e.st, "since": clock})
		if d.st != e.st:
			d.st = e.st
			d.since = clock
		now[e.id] = d
	anims = now


## Each player is sent the animals near them; this computer's own survivor is just told.
func _send_animals() -> void:
	for peer in multiplayer.get_peers():
		if peer_names.has(peer) and S.players.has(peer_names[peer]):
			cl_animals.rpc_id(peer, Animals.view(self, S.players[peer_names[peer]].pos))
	if not dedicated and S.players.has(my_name):
		_see(Animals.view(self, S.players[my_name].pos))


@rpc("authority", "call_remote", "reliable")
func cl_dug(view: Dictionary) -> void:
	dug_view = view


func _send_dug() -> void:
	for peer in multiplayer.get_peers():
		if peer_names.has(peer) and S.players.has(peer_names[peer]):
			var view := Holes.view(self, peer_names[peer], S.players[peer_names[peer]].pos)
			var mark := hash(view)
			if _dug_sent.get(peer, 0) != mark:
				_dug_sent[peer] = mark
				cl_dug.rpc_id(peer, view)
	for peer in _dug_sent.keys():
		if not peer_names.has(peer):
			_dug_sent.erase(peer)
	if not dedicated and S.players.has(my_name):
		dug_view = Holes.view(self, my_name, S.players[my_name].pos)


@rpc("authority", "call_remote", "reliable")
func cl_gates(ids: Array) -> void:
	known_gates = ids


func _send_gates() -> void:
	for peer in multiplayer.get_peers():
		if peer_names.has(peer):
			var ids := Gate.known_to(self, peer_names[peer])
			var mark := hash(ids)
			if _gates_sent.get(peer, 0) != mark:
				_gates_sent[peer] = mark
				cl_gates.rpc_id(peer, ids)
	for peer in _gates_sent.keys():
		if not peer_names.has(peer):
			_gates_sent.erase(peer)


@rpc("authority", "call_remote", "reliable")
func cl_welcome(nm: String, admin: bool, owner: bool) -> void:
	my_name = nm
	is_admin = admin
	is_owner = owner
	if nm != wanted_name:
		_toast("Someone else already owns the name %s here, so you're %s." % [wanted_name, nm])
	if admin:
		_toast("You're an island admin: F1 switches admin mode on.")


var kicked := ""

@rpc("authority", "call_remote", "reliable")
func cl_kick(reason: String) -> void:
	kicked = reason
	leave.emit(reason)


@rpc("authority", "call_remote", "reliable")
func cl_died(msg: String) -> void:
	kicked = msg
	leave.emit(msg)


@rpc("authority", "call_remote", "reliable")
func cl_toast(msg: String) -> void:
	_toast(msg)


@rpc("authority", "call_remote", "reliable")
func cl_points(n: int) -> void:
	my_points = n


@rpc("authority", "call_remote", "reliable")
func cl_home(v: Array) -> void:
	my_home = v


@rpc("authority", "call_remote", "reliable")
func cl_bubble(who: String, msg: String) -> void:
	_bubble(who, msg)


# Local player -> host. On the host these call straight in.
func _send_cmd(cmd: String, arg := 0) -> void:
	sounds.scape.did(cmd)
	if is_host:
		_on_cmd(1, cmd, arg)
	else:
		srv_cmd.rpc_id(1, cmd, arg)


func _send_chat(msg: String) -> void:
	if is_host:
		_on_chat(1, msg)
	else:
		srv_chat.rpc_id(1, msg)


## Admins and the host: click the zoomed-out map to be put there. The server decides.
func _send_teleport(at: Vector2) -> void:
	if is_host:
		_on_teleport(1, at)
	else:
		srv_teleport.rpc_id(1, at)


@rpc("any_peer", "call_remote", "reliable")
func srv_teleport(at: Vector2) -> void:
	if is_host:
		_on_teleport(multiplayer.get_remote_sender_id(), at)


func _on_teleport(peer: int, at: Vector2) -> void:
	var p := _player_of(peer)
	if p.is_empty() or p.asleep or p.down or Traps.tied(p) or not at.is_finite():
		return
	if not _may_cheat(p, peer, "Only an island admin can teleport."):
		return
	var to: Vector2 = map.near_walkable(at, 60.0)   # water or rock: the closest ground, up to about 2,400 units away
	if not map.walkable(to):
		_tell(p, "Nowhere to stand there: pick a place closer to land.")
		return
	p.pos = to
	p.act = ""
	p.input = Vector2.ZERO


## The debug menu. Checked here, on the host: a changed client can ask, but only the host or an admin is obeyed.
func _send_debug(what: String, arg: Variant = null) -> void:
	if is_host:
		_on_debug(1, what, arg)
	else:
		srv_debug.rpc_id(1, what, arg)


@rpc("any_peer", "call_remote", "reliable")
func srv_debug(what: String, arg: Variant) -> void:
	if is_host:
		_on_debug(multiplayer.get_remote_sender_id(), what, arg)


func _on_debug(peer: int, what: String, arg: Variant) -> void:
	var p := _player_of(peer)
	if p.is_empty() or p.asleep:
		return
	var refusal := "Only the host or an island admin can use the debug menu."
	if what == "grant":
		_on_grant(p, peer, arg)
		return
	if what == "mode":   # the one request that works in player mode
		if not _is_admin(p.name, peer):
			_tell(p, refusal)
		elif arg is bool:
			Debug.set_mode(self, p, arg)
		return
	if _may_cheat(p, peer, refusal):
		if what == "swirl":
			S["called_swirl"] = {"x": p.pos.x + 180.0, "y": p.pos.y, "t0": float(S.get("sea_t", 0.0))}
		elif what == "bots" or what == "bot_panel":
			Bots.from_menu(self, p, peer, what, arg)
		else:
			Debug.run(self, p, what, arg)


# =====================================================================
#  Host: state, save, joining
# =====================================================================

func _new_world() -> Dictionary:
	return {
		"version": T.SAVE_VERSION,
		"skills": 1,          # the eight skills: a save without this is converted once
		"hills": 1,           # a save without this is moved off the new rock once (hills.gd)
		"time": T.START_HOUR * 3600.0,
		"speed": map.D.get("speed", T.DEFAULT_SPEED) if map else T.DEFAULT_SPEED,
		"players": {},
		"coco": {},           # palms that are not full (see coconuts())
		"stock": {},          # what is at each food and water place (map.stocks), shared by all its spots
		"granted": [],        # names an owner made admin in the game (debug menu)
		"wreck": T.WRECK_LOOT.duplicate(),
		"fire_secs": true,    # campfires are counted in real seconds (older islands are converted once)
		"stashes": [],
		"corpses": [],
		"legacy": {},
		"ground": [],
		"next_id": 1,
		"fx": [],
		"builds": [],         # outlines, campfires and walls (finished stashes are in "stashes")
		"bags": {},           # wreck bags already searched (name -> true)
		"wash": {},           # what has washed ashore, or when the next does (washup.gd)
		"wash_last": [],      # where the last three lay
		"deck": {},           # plank tiles and bridge supports, by square (bridge.gd)
		"alarms": [],         # finished rattle alarms (traps.gd)
		"shots": [],          # things in the air (shots.gd)
		"holes": [],          # dug holes (holes.gd), secret
		"earth": [],          # fresh earth, {id, pos, until}
		"graves": [],         # graves.gd
		"homes": {},          # flocks and crab places, and the animals in them (animals.gd)
		"loose": [],          # chickens out of their flock or pen (chickens.gd)
		"picked": {},         # material spot (Vector2i) -> world time it was picked
		"plants": [],         # what survivors have planted (plants.gd)
		"cut": {},            # tree (Vector2i of its foot) -> world time it was felled
		"big": {},            # the big trees among them
		"treeless": {},       # trees kept away while something is where they would stand (Vector2i of the foot)
		"tree_layout": T.TREE_LAYOUT,
		"snapped_pines": true,
		"chips": {},          # trees part cut, and trees on their way down (felling.gd)
		"falls": [],
		"broken": {},         # rocks mined away: Vector2i of the foot -> world time
		"mines": {},          # rocks part mined (mining.gd)
		"prices": "A",        # which set of building costs (T.PRICES_B)
		"building": "old",    # "new" = the experimental building system (building.gd)
		"gate_known": {},     # gate build id -> who its owner has shown (gate.gd)
		"together": false,    # sector 1: every first survivor on Crash Beach (the host's choice)
		"died_at": {},        # name -> where they died, until their next survivor starts
		"ap_on": T.AP_DEFAULT_ON,
		"ap_hours": T.AP_REFILL_HOURS,
		"ap_clock": 0.0,      # seconds counted towards the next refill
		"ap_real": 0.0,       # wall-clock time of the last save, so refills count while the island is closed
	}


## Host only: which pens are being disturbed (chickens.gd).
var pen_t := {}


func _load_or_new() -> void:
	S = _new_world()
	if FileAccess.file_exists(save_path):
		_load_save()
	_fresh_island()
	Felling.finish_all(self)


## The phone test version: its switch decides which building system the island has, saved islands too.
func _phone_building() -> void:
	S["building"] = "new" if Settings.get_value("test.building") else "old"


func _on_setting(key: String) -> void:
	if key != "test.building" or not is_host or S.is_empty():
		return
	var before: String = S.get("building", "old")
	_phone_building()
	if S.building != before:
		_tell_all("The new building system is on." if S.building == "new" else "Building is back to normal.")


## What every island needs after it is made or loaded.
func _fresh_island() -> void:
	S["island"] = island_id
	if not S.has("sky"):   # an island from before night starts in the morning
		S["sky"] = T.SKY_START
	deck = S.deck
	map.deck = deck
	if is_inside_tree() and multiplayer.get_peers().size() > 0:   # a reset island: everyone starts its deck again
		cl_deck.rpc(deck_packed())
	if not S.get("prize_made", false) and not map.islet.is_empty():   # one, once, ever
		var middle := Vector2.ZERO
		for at in map.islet.poly:
			middle += at / map.islet.poly.size()
		S.ground.append({"id": S.next_id, "pos": map.near_walkable(middle), "item": {"type": "cutlass", "born": 0.0}})
		S.next_id += 1
		S["prize_made"] = true
	for key in S.stock.keys():   # places that are gone: the old coconut groves
		if not map.stocks.has(key):
			S.stock.erase(key)
	_fill_new_spots()
	if not S.has("wash"):   # an island saved before anything washed ashore
		S["wash"] = {}
		S["wash_last"] = []
	if map.D.get("washup", false):
		Washup.spots(map)   # the coast is worked out once, now
	Animals.init_homes(self)
	if S.get("weapons_seeded", false) and not S.get("starts_seeded", false):   # an island from before the other starts
		for th in map.things:
			if th.get("extra_start", false):
				S.ground.append({"id": S.next_id, "pos": map.near_walkable(th.pos), "item": {"type": th.def.item, "born": 0.0}})
				S.next_id += 1
	S["starts_seeded"] = true
	if not S.get("weapons_seeded", false):   # new island, or an old one that never had weapons
		for th in map.things:
			if th.def.look == "item":
				S.ground.append({"id": S.next_id, "pos": map.near_walkable(th.pos), "item": {"type": th.def.item, "born": 0.0}})
				S.next_id += 1
		S["weapons_seeded"] = true
	if not ap_choice.is_empty():
		set_ap(ap_choice.on, ap_choice.hours)
		S.together = ap_choice.get("together", false)
	map.decor.cut = S.cut
	map.decor.big = S.big
	map.decor.gone = S.treeless
	map.decor.broken = S.broken
	_index_walls()
	var thick := Zones.thick_wanted()   # the phone's switch moves the trees like a new layout does
	if int(S.get("tree_layout", 0)) < T.TREE_LAYOUT or bool(S.get("thick", true)) != thick:
		_relay_trees()
	elif not S.get("snapped_pines", false):   # saved before they stood: none grows where a survivor has something
		_keep_trees_off(["snapped_tree"])
	S["snapped_pines"] = true
	S["thick"] = thick
	if Settings.phone:
		_phone_building()
	if is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_felled.rpc(S.cut, S.big)
		cl_coco.rpc(S.coco)
		cl_treeless.rpc(S.treeless)
		cl_broken.rpc(S.broken)
	Plants.reset(self)
	_index_walls()


## The trees have moved since this island was saved: all of them stand again, and none where a survivor has
## something. Logs, builds, stashes and survivors stay as they are.
func _relay_trees() -> void:
	S.cut.clear()
	S.big.clear()
	S.chips.clear()
	S.falls.clear()
	S.treeless.clear()
	_keep_trees_off([])
	S["tree_layout"] = T.TREE_LAYOUT


## No tree (of these kinds; all kinds if none are named) where a survivor has something.
func _keep_trees_off(kinds: Array) -> void:
	var places: Array = []
	for e in S.builds + S.stashes + S.ground:
		places.append(e.pos)
	for p in S.players.values():
		if p.asleep:
			places.append(p.pos)
	for c in deck:
		places.append(Bridge.centre(c))
	for at in places:
		for tree in map.decor.trees_near(at, 160.0):
			if (kinds.is_empty() or map.decor.tree_at(tree.key)[1] in kinds) and _tree_taken(tree.circles, T.TREE_SIZES[tree.size].room):
				S.treeless[tree.key] = true


## Is something where a tree with these circles stands? A build or stash within `room` of its foot, or anything
## else (planks, a dropped item, a sleeping body) touching its trunk.
func _tree_taken(circles: Array, room: float) -> bool:
	var foot: Vector2 = circles[circles.size() / 2][0]
	for e in S.builds + S.stashes:
		if circles.any(func(c): return c[0].distance_to(e.pos) < maxf(room, c[1] + 8.0)):
			return true
	for c in circles:
		var r: float = c[1] + 6.0
		for g in S.ground:
			if c[0].distance_to(g.pos) < r:
				return true
		for q in S.players.values():
			if q.asleep and c[0].distance_to(q.pos) < r + 8.0:
				return true
		for off in [Vector2.ZERO, Vector2(c[1], 0), Vector2(-c[1], 0), Vector2(0, c[1]), Vector2(0, -c[1])]:
			if deck.has(Bridge.cell(c[0] + off)):
				return true
	return deck.has(Bridge.cell(foot))


## A save this build can't read is moved out of the way: the new island would be written over it within a minute.
func _keep_unreadable() -> void:
	var real := ProjectSettings.globalize_path(save_path)
	var aside := real + ".unreadable"
	if FileAccess.file_exists(aside):   # never over an earlier one
		aside += "-%d" % int(Time.get_unix_time_from_system())
	var err := DirAccess.rename_absolute(real, aside)
	print("[mi] couldn't read the island save, kept it as %s (%s)" % [aside, error_string(err)])


func _load_save() -> void:
	var v = str_to_var(FileAccess.get_file_as_string(save_path))
	if not (v is Dictionary and v.get("version", 0) == T.SAVE_VERSION):
		_keep_unreadable()
	else:
		S = v
		S["fx"] = []
		_rename_old_items()
		if not S.wreck.has("steel"):   # islands from before fire: the plane steel is still in the wreck
			S.wreck["steel"] = T.WRECK_LOOT.steel
		for k in ["palms", "spring", "food_acc", "water_acc"]:   # from before the food and water spots
			S.erase(k)
		for p in S.players.values():
			p["seen"] = p.get("seen", S.time)
			p.asleep = true
			p.peer = 0
			p.input = Vector2.ZERO
			p.act = ""
			_combat_init(p)
			p.cs = ""
			p.want_strike = false
			p.want_guard = false
			p.buf = ""
			p.erase("snared")
			p.erase("throw_item")
		S.erase("paused")
		# coconuts are cracked by hand now: a blueprint for it left in an old save gives its parts back
		for b in S.get("builds", []).filter(func(x): return x.kind == "half_coconut"):
			for k in b.cost:
				for n in b.cost[k] - b.need.get(k, 0):
					S.ground.append({"id": S.next_id, "pos": b.pos, "item": _new_item(k)})
					S.next_id += 1
			S.builds.erase(b)
		Debug.remove_dummies(self)
		for p in S.players.values():
			Debug.set_mode(self, p, false)
		if not S.has("corpses"):
			S["corpses"] = []
		if not S.has("legacy"):
			S["legacy"] = {}
		keys = S.get("keys", {})
		S.erase("keys")
		drawing.from_save(S.get("pics", {}))
		S.erase("pics")
		points = S.get("points", {})
		S.erase("points")
		paid = S.get("paid", {})
		S.erase("paid")
		variety = S.get("variety", {})
		S.erase("variety")
		given = S.get("given", {})
		S.erase("given")
		var blank := _new_world()   # saves from before action points
		for k in ["ap_on", "ap_hours", "ap_clock", "ap_real", "builds", "picked", "cut", "broken", "big", "falls", "stock", "prices", "building", "gate_known", "bags", "deck", "alarms", "homes", "loose", "together", "died_at", "granted", "shots", "plants", "holes", "earth", "graves", "treeless", "coco"]:
			if not S.has(k):
				S[k] = blank[k]
		for p in S.players.values():   # nobody holds a chicken through a restart: it is on the ground
			p["up_t"] = 0.0
			Chickens.put_down(self, p)
		S["chips"] = {}   # unfinished cuts don't outlive a restart
		S["mines"] = {}
		Shots.settle(self)
		Fire.convert_old(S)
		Craft.unmake_old(self)   # half-made things in hands, from the dragging system
		# blueprints of things that are only made on the table now: what went in comes back, and the points
		for b in S.builds.duplicate():
			if Craft.is_build(b.kind) or Craft.recipe(b.kind).get("at", "") == "ground":
				continue
			var cost: Dictionary = b.get("cost", T.OLD_COSTS.get(b.kind, Craft.recipe(b.kind).get("parts", {})))
			for k in b.need:
				for n in int(cost.get(k, 0)) - int(b.need[k]):
					_drop_at(b.pos, _new_item(k))
			if points.has(b.owner):
				points[b.owner] += int(b.get("paid", 0))
			S.builds.erase(b)
		for p in S.players.values():   # survivors from before the notebook: they know what they have and built
			if p.has("known"):
				continue
			Craft.notice(self, p, true)
			for st in S.stashes:
				if st.owner == p.name:
					p.made[st.get("kind", "leaf_stash")] = true
					for it in st.items:
						p.known[it.type] = true
			for b in S.builds:
				if b.owner == p.name:
					p.made[b.kind] = true
		for b in S.builds:   # blueprints from before they remembered their own price
			if not b.has("cost"):
				b["cost"] = T.OLD_COSTS.get(b.kind, Craft.parts(self, b.kind)).duplicate()
				b["paid"] = Craft.points(self, b.kind) if not b.done else 0
				b["placed"] = S.time
		for nm in S.players:
			_points_init(nm)
		Sk.upgrade(self)
		if not S.has("hills"):
			Hills.migrate(self)
			S["hills"] = 1
		if S.ap_real > 0.0:   # the time the island was closed (a clock set backwards counts as nothing)
			_advance_points(maxf(0.0, Time.get_unix_time_from_system() - S.ap_real))
		print("[mi] loaded island, day ", int(S.time / T.DAY) + 1)


## Sticks became branches and rocks became stones: in hands, stashes, on the ground.
func _rename_old_items() -> void:
	var items: Array = []
	for p in S.players.values():
		items.append_array(p.get("slots", []))
	for st in S.get("stashes", []) + S.get("holes", []):
		items.append_array(st.items)
	for g in S.get("ground", []):
		items.append(g.item)
	for it in items:
		if it != null and T.RENAMED_ITEMS.has(it.type):
			it.type = T.RENAMED_ITEMS[it.type]


func _save() -> void:
	if S.is_empty():
		return
	if xp_log != null:
		xp_log.flush(Time.get_unix_time_from_system())
	# keys live in the save file but never in the snapshots sent to players
	S.ap_real = Time.get_unix_time_from_system()
	var out := S.duplicate()
	out["keys"] = keys
	out["points"] = points
	out["paid"] = paid
	out["variety"] = variety
	out["given"] = given
	out["pics"] = drawing.to_save()
	if bots != null:
		bots.leave_out_of(out)
	var real := ProjectSettings.globalize_path(save_path)
	DirAccess.make_dir_recursive_absolute(real.get_base_dir())
	var f := FileAccess.open(real + ".tmp", FileAccess.WRITE)
	if not f:
		push_error("[mi] couldn't save the island to %s: %s" % [real, error_string(FileAccess.get_open_error())])
		return
	f.store_string(var_to_str(out))
	f.close()
	var err := DirAccess.rename_absolute(real + ".tmp", real)   # never leaves a half-written save
	if err != OK:
		push_error("[mi] couldn't save the island to %s: %s" % [real, error_string(err)])


func _join_player(peer: int, want: String, key := "") -> String:
	var base := want.strip_edges().substr(0, 16)
	if base == "":
		base = "Survivor"
	# A name is yours if nobody owns it yet, or you hold its key. Otherwise try Name2, Name3...
	var nm := base
	var k := 2
	while not _can_take(nm, key):
		nm = "%s%d" % [base, k]
		k += 1
	if peer != 1 and not S.players.has(nm) and respawn_at.get(nm, 0) > Time.get_ticks_msec():
		return ""   # still in the respawn cooldown: the caller turns this into a message
	if keys.get(nm, "") == "":
		keys[nm] = key
	_move_points(nm, key)
	_points_init(nm)
	if S.players.has(nm):
		var p: Dictionary = S.players[nm]
		if not p.asleep and p.peer != peer:
			peer_names.erase(p.peer)   # same owner reconnecting before the old link timed out
		p.asleep = false
		p["seen"] = S.time
		p.peer = peer
		p.input = Vector2.ZERO
		Debug.set_mode(self, p, false)   # every visit starts in player mode
		_combat_init(p)
		_tell_all("%s woke up." % nm)
	else:
		var first: bool = not (S.legacy.has(nm) or S.died_at.has(nm))
		var start := _pick_start(nm)
		S.players[nm] = _new_survivor(nm, _spawn_pos(start), peer)
		var np: Dictionary = S.players[nm]
		np["start"] = start
		S.died_at.erase(nm)
		var book: Dictionary = S.get("notebooks", {}).get(nm, {})
		if not book.is_empty():
			np.known = book.known
			np.made = book.made
		if S.legacy.has(nm):   # a respawn: random beach, part of the old skills
			Sk.inherit(np, S.legacy[nm])
			S.legacy.erase(nm)
		_tell_all(("%s survived the crash." if first else "%s turned up on the island.") % nm)   # never where
	var joined: Dictionary = S.players[nm]
	if map.decor.in_rock(joined.pos):   # saved there before boulders blocked
		joined.pos = map.near_walkable(joined.pos, 10.0)
	peer_names[peer] = nm
	home_sent.erase(peer)
	if joined.erase("slept"):
		_tell(joined, "You slept well.")
	return nm


func _new_survivor(nm: String, at: Vector2, peer: int) -> Dictionary:
	var p := {
		"name": nm,
		"born": S.time,
		"pos": at,
		"color": T.COLORS[S.players.size() % T.COLORS.size()],
		"hunger": T.START_FOOD, "thirst": T.START_WATER, "hp": 100.0,
		"slots": _empty_hands(),
		"asleep": false, "seen": S.time, "peer": peer, "input": Vector2.ZERO, "face": 1.0,
		"act": "", "act_t": 0.0, "act_len": 0.0, "act_label": "", "act_target": {},
		"hurt": 0.0, "swing": 0.0, "stash": 0,
		"xp": {}, "known": {}, "made": {},   # the notebook (craft.gd)
	}
	_combat_init(p)
	return p


## Which spawn a new survivor called `nm` gets. After a death: one away from the body. A first survivor on an island
## with its starts apart (sector 1): where the fewest awake survivors started, or Crash Beach if the host said so.
func _pick_start(nm: String) -> int:
	if S.died_at.has(nm):
		return _start_away_from(S.died_at[nm])
	if S.legacy.has(nm) or not map.D.has("starts_apart"):
		return randi() % map.spawns.size()
	if S.together:
		return 0
	var count: Array = []
	count.resize(map.spawns.size())
	count.fill(0)
	for p in S.players.values():
		var at: int = p.get("start", -1)   # survivors from before the starts aren't counted
		if not p.asleep and at >= 0 and at < count.size():
			count[at] += 1
	var least: int = count.min()
	return range(count.size()).filter(func(i): return count[i] == least).pick_random()


## A random spawn at least RESPAWN_FROM_BODY from `body`, or the farthest one there is.
func _start_away_from(body: Vector2) -> int:
	var far := range(map.spawns.size()).filter(func(i): return map.spawns[i].distance_to(body) >= T.RESPAWN_FROM_BODY)
	if not far.is_empty():
		return far.pick_random()
	var best := 0
	for i in map.spawns.size():
		if map.spawns[i].distance_to(body) > map.spawns[best].distance_to(body):
			best = i
	return best


## Spawn `start`, with a little spread so two arrivals don't stand on each other.
func _spawn_pos(start: int) -> Vector2:
	var base: Vector2 = map.spawns[start]
	var spread: float = map.D.get("spawn_spread", 120.0)
	var at := base
	for n in 30:
		at = map.near_walkable(base + Vector2(randf_range(-spread, spread), randf_range(-spread, spread)))
		if not map.D.has("spawn_spread") or S.players.values().all(func(q): return q.pos.distance_to(at) >= T.SECTOR_SPAWN_APART):
			break
	return at


## Every testing key and button: you must be allowed to (below) and have admin mode switched on.
func _may_cheat(p: Dictionary, peer: int, refusal: String) -> bool:
	if not _is_admin(p.name, peer):
		_tell(p, refusal)
		return false
	if not p.get("admin_mode", false):
		_tell(p, "Switch to admin mode first (F1).")
		return false
	return true


## Who may switch admin mode on. The local player on your own island always can.
## On the server: an owner (below), or a name an owner made admin in the game.
func _is_admin(nm: String, peer := 0) -> bool:
	return _is_owner(nm, peer) or (nm in S.get("granted", []) and keys.get(nm, "") != "")


## Who may make others admins and can never lose it: the local player on your own island, and on the server a
## name listed in server/admins.txt, only once that name is tied to a secret key (so nobody else can play under it).
func _is_owner(nm: String, peer := 0) -> bool:
	if peer == 1 and not dedicated:
		return true
	return nm in admins and keys.get(nm, "") != ""


## An owner gives admin to another survivor, or takes it back. arg = [name, true or false].
func _on_grant(p: Dictionary, peer: int, arg: Variant) -> void:
	if not _is_owner(p.name, peer):
		_tell(p, "Only the island's owner can give or take admin.")
		return
	if not _may_cheat(p, peer, "") or not (arg is Array and arg.size() == 2 and arg[0] is String and arg[1] is bool):
		return
	var nm: String = arg[0]
	if nm == p.name or not S.players.has(nm) or _is_owner(nm):
		return
	if arg[1]:
		if keys.get(nm, "") == "":
			_tell(p, "%s has no key to tie admin to." % nm)
			return
		if not nm in S.granted:
			S.granted.append(nm)
	else:
		S.granted.erase(nm)
	var q: Dictionary = S.players[nm]
	if not arg[1]:
		Debug.set_mode(self, q, false)
	if not q.asleep:
		if int(q.peer) == 1:
			is_admin = arg[1]
		elif int(q.peer) > 1 and multiplayer.get_peers().has(int(q.peer)):
			cl_admin.rpc_id(int(q.peer), arg[1])
		_tell(q, "You're an island admin now: F1 switches admin mode on." if arg[1] else "You're no longer an island admin.")
	_tell(p, "%s is %s admin." % [nm, "now an" if arg[1] else "no longer an"])


@rpc("authority", "call_remote", "reliable")
func cl_admin(on: bool) -> void:
	is_admin = on
	if not on and debug_ui != null:
		debug_ui.visible = false


func _load_admins() -> void:
	admins.clear()
	for path in ["res://server/admins.txt", save_path.get_base_dir().path_join("admins.txt")]:
		if not FileAccess.file_exists(path):
			continue
		for line in FileAccess.get_file_as_string(path).split("\n"):
			var nm := line.strip_edges()
			if nm != "" and not nm.begins_with("#") and nm not in admins:
				admins.append(nm)
	if not admins.is_empty():
		print("[mi] admins: ", ", ".join(admins))


func _can_take(nm: String, key: String) -> bool:
	var owner_key: String = keys.get(nm, "")
	if owner_key != "":   # a name stays tied to its key, even after that survivor died
		return owner_key == key
	if not S.players.has(nm):
		return true
	return S.players[nm].asleep   # old saves / local players: first come


func _player_of(peer: int) -> Dictionary:
	if peer == 0:
		peer = 1
	if not peer_names.has(peer):
		return {}
	return S.players.get(peer_names[peer], {})


func _tell(p: Dictionary, msg: String) -> void:
	if p.asleep or p.peer <= 0:   # 0: nobody there. Below 0: a bot (an rpc_id of -n would reach everyone else)
		return
	if p.peer == 1:
		_toast(msg)
	else:
		cl_toast.rpc_id(p.peer, msg)


func _tell_all(msg: String) -> void:
	for p in S.players.values():
		_tell(p, msg)


## Tell everyone within shouting range of p (not p).
func _tell_near(p: Dictionary, msg: String) -> void:
	for q in S.players.values():
		if q.name != p.name and p.pos.distance_to(q.pos) <= T.CHAT_RANGE:
			_tell(q, msg)


## "a coconut", "a big fish", "canned beans"
func _a(kind: String) -> String:
	var l: String = T.ITEMS[kind].label.to_lower()
	return l if l.ends_with("s") else ("an " if l[0] in "aeiou" else "a ") + l


# =====================================================================
#  Action points: the host keeps every balance; a player only ever learns their own
# =====================================================================

## Picked in the menu by whoever hosts.
func set_ap(on: bool, hours: int) -> void:
	S.ap_on = on
	S.ap_hours = hours
	S.ap_clock = fmod(S.ap_clock, _refill_secs())   # a shorter refill time must not pay out at once


func _refill_secs() -> float:
	return S.ap_hours * 3600.0


func _points_init(nm: String) -> void:
	if not points.has(nm):
		points[nm] = T.AP_START


## One balance per PC: joining under another name brings your points along instead of
## starting at T.AP_START again. The local host has no key, so two-window tests are unaffected.
func _move_points(nm: String, key: String) -> void:
	if key == "":
		return
	for other in keys:
		if other != nm and keys[other] == key:
			drawing.move_map(other, nm)
			if points.has(other):
				points[nm] = int(points.get(nm, 0)) + int(points[other])
				points.erase(other)
			if paid.has(other):
				paid[nm] = maxi(int(paid.get(nm, 0)), int(paid[other]))
				paid.erase(other)
			if variety.has(other):
				variety[nm] = variety.get(nm, variety[other])
				variety.erase(other)


## Counts `secs` towards the next refill and pays everyone, awake or not, for each one passed.
func _advance_points(secs: float) -> void:
	S.ap_clock += secs
	var n := int(S.ap_clock / _refill_secs())
	if n <= 0:
		return
	S.ap_clock -= n * _refill_secs()
	Sk.refill_played(self)
	for nm in points:
		points[nm] += n * Sk.refill_for(self, nm)


func ap_cost(kind: String) -> int:
	if not S.ap_on:
		return 0
	return int(Craft.build_def(kind).points) if Craft.is_build(kind) else int(T.AP_COSTS.get(kind, 0))


func _can_pay(p: Dictionary, kind: String) -> bool:
	var cost := ap_cost(kind)
	if Debug.on(p, "ap") or Debug.on(p, "free") and Craft.is_build(kind):
		return true
	if cost <= int(points.get(p.name, 0)):
		return true
	_tell(p, "Not enough points: that costs %d, you have %d. Next refill in %s." % [cost, int(points.get(p.name, 0)), _refill_in()])
	return false


func _send_points() -> void:
	for peer in peer_names:
		if peer == 1:
			continue
		var n := int(points.get(peer_names[peer], 0))
		if points_sent.get(peer) != n and peer in multiplayer.get_peers():
			points_sent[peer] = n
			cl_points.rpc_id(peer, n)


## Each survivor is told their own cosy bonus, only when the icon would change.
func _send_home() -> void:
	for peer in peer_names:
		if peer == 1 or not S.players.has(peer_names[peer]):
			continue
		var v := Home.view(S.players[peer_names[peer]])
		if home_sent.get(peer) != v and peer in multiplayer.get_peers():
			home_sent[peer] = v
			cl_home.rpc_id(peer, v)


func shown_home() -> Array:
	return Home.view(S.players[my_name]) if is_host and S.players.has(my_name) else my_home


## My own balance, on any screen.
func shown_points() -> int:
	return int(points.get(my_name, 0)) if is_host else my_points


## Real time left until the next refill, at the current time speed.
func _refill_in() -> String:
	var s := int(ceil((_refill_secs() - S.ap_clock) / S.speed))
	if s >= 3600:
		return "%d h %02d min" % [s / 3600, s % 3600 / 60]
	if s >= 60:
		return "%d min %02d s" % [s / 60, s % 60]
	return "%d s" % s


# =====================================================================
#  Host: simulation
# =====================================================================

func _simulate(dt: float) -> void:
	_host_return()
	var gdt: float = 0.0 if S.get("paused", false) else dt * S.speed
	S.time += gdt
	if not S.get("paused", false):
		S["sea_t"] = float(S.get("sea_t", 0.0)) + dt   # the currents' clock: real seconds
		_flotsam_tick(dt)
	Night.tick(S, 0.0 if S.get("paused", false) else dt)
	sounds.tick(dt)
	Holes.tick(self, dt)
	Graves.tick(self)
	_look_ahead(dt)
	_advance_points(gdt)   # refills follow the time speed, like everything else
	if bots != null and gdt > 0.0:
		bots.step(dt)
	for p in S.players.values():
		var was: Vector2 = p.pos
		_tick_player(p, dt, gdt)
		if p.pos != was:
			sounds.stepped(p)
			Traps.walked(self, was, p.pos, p)
			if S.players.has(p.name):
				Animals.walked(self, p, was, p.pos)
	for f in S.fx:
		f.ttl -= dt
	S.fx = S.fx.filter(func(f): return f.ttl > 0.0)
	_grow(gdt)
	Washup.tick(self)
	Animals.tick(self, 0.0 if S.get("paused", false) else dt, gdt)
	Chickens.tick(self, 0.0 if S.get("paused", false) else dt)
	_burn(0.0 if S.get("paused", false) else dt)
	Shots.tick(self, 0.0 if S.get("paused", false) else dt)
	Felling.tick(self, 0.0 if S.get("paused", false) else dt)
	Mining.tick(self, 0.0 if S.get("paused", false) else dt)
	Fire.tick(self, 0.0 if S.get("paused", false) else dt)
	Roof.tick(self, 0.0 if S.get("paused", false) else dt)
	home_secs -= dt
	if home_secs <= 0.0:
		home_secs = 1.0
		Home.tick(self)
		_send_home()
	lamp_secs += 0.0 if S.get("paused", false) else dt
	if lamp_secs >= 1.0:
		Improve.burn(self, int(lamp_secs))
		lamp_secs -= int(lamp_secs)
	_grass_tick(0.0 if S.get("paused", false) else dt)
	drawing.tick()
	spoil_timer -= dt
	if spoil_timer <= 0:
		spoil_timer = 1.0
		_spoil()
	snap_timer -= dt
	if snap_timer <= 0:
		snap_timer = 1.0 / T.SNAPSHOT_HZ
		if multiplayer.get_peers().size() > 0:
			var news := parts.changes(S)
			if not news.is_empty():
				cl_parts.rpc(Parts.pack(news), false)
			cl_state.rpc(snapshot())
		_send_animals()
		_send_dug()
		_send_gates()
		_send_points()
	save_timer += dt
	if save_timer > T.SAVE_EVERY:
		save_timer = 0
		_save()


## The land people and animals are about to walk on is worked out on other threads (a square takes 34 ms on
## average, 470 at worst): when it was done inside the step, everyone on the island froze for that long.
func _look_ahead(dt: float) -> void:
	land_timer -= dt
	if land_timer > 0.0:
		return
	land_timer = T.LAND_CHECK
	var decor = map.decor
	decor.collect()
	for at in map.spawns:   # somebody may arrive here...
		decor.ask(Rect2(at, Vector2.ZERO).grow(T.LAND_AHEAD))
	for p in S.players.values():   # ...or wake up where they fell asleep
		decor.ask(Rect2(p.pos, Vector2.ZERO).grow(T.LAND_AHEAD))
		if p.asleep:
			continue
		for home in S.homes.values():   # animals start to move at T.HOME_WAKE
			if p.pos.distance_to(home.pos) < T.HOME_WAKE + T.LAND_AHEAD:
				decor.ask(Rect2(home.pos, Vector2.ZERO).grow(T.CHICKEN_LEASH))


func _tick_player(p: Dictionary, dt: float, gdt: float) -> void:
	Craft.notice(self, p)
	if not p.has("cs"):
		_combat_init(p)
	if not p.down:   # time without a fight: after enough of it, the time to be saved is the long one again
		p.calm_t += dt
		if p.calm_t >= T.BLEED_CALM:
			p.downs = 0
	p.hand = maxf(0.0, p.hand - dt)
	if p.down:   # the time to be saved keeps ticking even if the player left (no escaping by logging off)
		p.down_t += dt
		if p.down_t >= bleed_time(p):
			_die(p, "hunger and thirst" if starving(p) else "bled out")
			return
	Traps.tick(self, p, dt)
	var snared := float(p.get("snared", 0.0))
	if snared > 0.0:
		p["snared"] = snared - dt
	Sk.sneak_tick(p, dt)
	if p.has("drift"):   # carried ashore: nothing else happens to them, and the bleeding waits
		_drift(p, dt)
		return
	var needs: float = Sk.need_mult(level(p, "survival"))
	if p.asleep:   # offline: hungry and thirsty at a third of the speed, never below the floor, never fatal
		var k: float = T.OFFLINE_RATE / T.DAY * gdt * needs
		p.hunger = maxf(minf(p.hunger, T.OFFLINE_FLOOR), p.hunger - T.HUNGER_PER_DAY * k)
		p.thirst = maxf(minf(p.thirst, T.OFFLINE_FLOOR), p.thirst - T.THIRST_PER_DAY * k)
		Home.sleep_heal(self, p, gdt)
		return
	p["played"] = true
	Sk.variety_tick(self, p, dt)
	p.hurt = maxf(0.0, p.hurt - dt)
	p.swing = maxf(0.0, p.swing - dt)
	if p.get("dummy", false):
		if p.get("dummy_mode", "") == "chop":
			Felling.dummy_tick(self, p, dt)
		else:
			Debug.dummy_tick(self, p, dt)
	_swim_tick(p, dt)
	if p.has("drift"):
		return
	_tick_combat(p, dt)
	var dir: Vector2 = p.input
	if p.get("bot", false) and map.swimming(p.pos):
		dir = (map.ashore(p.pos) - p.pos).normalized()   # bots don't swim: straight out
	if p.down or p.cs == "step" or Traps.tied(p) or snared > 0.0:
		dir = Vector2.ZERO
	var walking := dir.length() > 0.1
	# the part of this tick left for walking: less than all of it on the tick a sprint dash ends
	var mdt: float = dt if p.carry < 0.0 else p.carry
	var pace := _pace(p, walking and snared <= 0.0, mdt)
	if walking:
		if p.act != "fish":
			p.act = ""   # moving cancels whatever you were doing, except fishing: see below
		if p.peer < 0:   # bots walk round burning fires
			dir = Fire.round_fires(self, p.pos, dir.normalized())
		var skill := 1.0 if p.run else Sk.pace(p)   # a sprint starts from the plain walk, not the Survival-raised one
		_move(p, dir.normalized() * T.MOVE_SPEED * pace * skill * _slope_mult(p) * map.wade_mult(p.pos) * Debug.walk_mult(p) * mdt)
		if absf(dir.x) > 0.1 and (p.cs == "" or p.cs == "recover" and p.dash):
			p.face = signf(dir.x)
	if p.act == "fish" and p.pos.distance_to(map.thing("fish", p.act_target.id).stand) > T.FISH_AREA:
		p.act = ""
		_tell(p, "You walked away from the water.")
	if p.act != "" and (not walking or p.act == "fish"):
		if p.act == "break":
			if not _break_noise(p, dt):
				return
		elif p.act == "gate_untie":
			Gate.noise_tick(self, p, dt)
		p.act_t += dt
		if p.act == "break" and p.act_target.has("step"):
			Improve.prick(self, p, _find_by_id(S.builds, p.act_target.id), dt)
			Damage.tick(self, p, dt)
		if p.act != "" and p.act_t >= p.act_len:
			_finish(p)
	if p.cs != "" and absf(p.aim.x) > 0.2:
		p.face = signf(p.aim.x)   # fighters look where they aim
	if p.get("dummy", false):
		return
	Home.tick_player(self, p, dt, gdt)
	# survival runs on world time
	var fed := Debug.on(p, "nohunger")
	var watered := Debug.on(p, "nothirst")
	if not fed:
		p.hunger = maxf(0.0, p.hunger - T.HUNGER_PER_DAY / T.DAY * gdt * Home.need_mult(p, needs, "food"))
	if not watered:
		var salty := float(p.get("salt", 0.0))
		if salty > 0.0:
			p["salt"] = salty - gdt
		p.thirst = maxf(0.0, p.thirst - T.THIRST_PER_DAY / T.DAY * gdt * Home.need_mult(p, needs, "water") * (T.SALT_THIRST if salty > 0.0 else 1.0))
	if p.down:
		return
	var empty := int(p.hunger <= 0.0 and not fed) + int(p.thirst <= 0.0 and not watered)
	if empty > 0:
		if not Debug.on(p, "god"):
			p.hp -= T.STARVE_HP_PER_DAY / T.DAY * gdt * empty
	elif p.hunger > T.REGEN_ABOVE and p.thirst > T.REGEN_ABOVE:
		p.hp = minf(100.0, p.hp + T.REGEN_HP_PER_DAY / T.DAY * gdt * Home.heal_mult(p, Sk.regen_mult(level(p, "survival"))))
	if p.hp <= 0:
		_collapse(p)


## Every food and water place fills up on its own.
func _grow(gdt: float) -> void:
	for p in S.players.values():
		if not p.asleep:
			p["seen"] = S.time
	for key in map.stocks:
		var cap := stock_cap(key)
		var hours := T.WATER_REFILL_HOURS if map.stocks[key].res == "water" else T.FOOD_REFILL_HOURS
		S.stock[key] = minf(cap, S.stock[key] + cap * gdt / (hours * 3600.0))


## Food points in one portion at a food spot.
func portion_food(key: String) -> float:
	match map.stocks[key].res:
		"coconut": return T.ITEMS.coconut.food
		"berries": return T.ITEMS.berries.food
	return T.ITEMS.cooked_fish.food   # a fish counts as the meal it becomes on a fire


## Food points lying at all the spots.
func food_held() -> float:
	var out := 0.0
	for key in map.stocks:
		if map.stocks[key].res != "water":
			out += S.stock.get(key, 0.0) * portion_food(key)
	return out


## Portions a place holds when full.
func stock_cap(key: String) -> float:
	return map.stocks[key].portions


## New island, or one saved before a spot existed: it starts full.
func _fill_new_spots() -> void:
	for key in map.stocks:
		if not S.stock.has(key):
			S.stock[key] = stock_cap(key)


## Empty hands at the sea's edge, or standing in it: the only water there is the salt kind.
func at_sea(p: Dictionary) -> bool:
	return map.shore != null and _held_type(p) == "" and map.shore.coast(p.pos) > -40.0 and not map.at_lake(p.pos) and not map.at_river(p.pos)


## The stock a drinking place draws from. -1 is the lake shore, -2 any river bank.
func water_key(id: int) -> String:
	if id == -2:
		return map.river_key
	return map.lake_key if id < 0 else map.thing("water", id).key


## Whole portions there to take.
func stock_left(key: String) -> int:
	return int(S.stock.get(key, 0.0) + 0.0001)


func _take_stock(key: String, n := 1) -> void:
	S.stock[key] = maxf(0.0, S.stock[key] - n)


## World seconds this item keeps before it rots (0 = never).
func _shelf_life(it: Dictionary) -> float:
	return T.ITEMS[it.type].spoil_days * T.DAY * float(it.get("keep", 1.0))


func _rotten(it) -> bool:
	if it == null:
		return false
	var life := _shelf_life(it)
	return life > 0.0 and S.time - it.born > life


func _spoil() -> void:
	if spoil_at >= 0.0:
		Lizards.keep_food(self, S.time - spoil_at)
		Roof.keep_food(self, S.time - spoil_at)
	spoil_at = S.time
	for p in S.players.values():
		for i in p.slots.size():
			if _rotten(p.slots[i]):
				_tell(p, "Your %s went rotten. Yuck." % T.ITEMS[p.slots[i].type].label.to_lower())
				p.slots[i] = null
	for st in S.stashes:
		st.items = st.items.filter(func(it): return it.has("guard") or not _rotten(it))   # a guard is kept alive by feeding
	S.ground = S.ground.filter(func(g): return not _rotten(g.item))
	for b in S.builds:
		if b.has("shelf"):
			b.shelf = b.shelf.filter(func(it): return not _rotten(it))
		if b.kind == Chickens.PEN and b.done:
			var fresh: Array = b.get("eggs", []).filter(func(born): return S.time - born < T.ITEMS.egg.spoil_days * T.DAY)
			if fresh.size() != b.get("eggs", []).size():
				b.eggs = fresh
	for h in S.holes:
		h.items = h.items.filter(func(it): return not _rotten(it))
	S.corpses = S.corpses.filter(func(c): return S.time - c.died < T.CORPSE_DAYS * T.DAY)
	for b in S.builds.duplicate():   # blueprints nobody ever put anything into
		if not b.done and b.need == b.cost and S.time - float(b.get("placed", S.time)) >= T.BLUEPRINT_DAYS * T.DAY:
			_call_off(b)
	var slowest := T.MAT_REGROW_DAYS   # wild carrots and pumpkins take longer than the rest
	for m in T.MATERIALS.values():
		slowest = maxf(slowest, m.get("regrow", 0.0))
	for k in S.picked.keys():
		if S.time - S.picked[k] >= slowest * T.DAY and not Plants.near(self, Vector2(k), T.PLANT_ON):
			S.picked.erase(k)
	for k in S.cut.keys():
		var t: Array = map.decor.tree_at(k)
		if t.is_empty():
			clear_cut(k)
			continue
		var size: String = map.decor.size_of(t)
		var rule: Dictionary = T.TREE_SIZES[size]
		if S.time - S.cut[k] >= rule.days * T.DAY and _room_to_grow(t, size):
			clear_cut(k)
	_refill_palms()
	Mining.grow(self)
	var back := false
	for k in S.treeless.keys():
		var t: Array = map.decor.tree_at(k)
		if t.is_empty() or not _tree_taken(map.decor.circles(t), T.TREE_SIZES[map.decor.size_of(t)].room):
			S.treeless.erase(k)
			back = true
	if back and is_inside_tree() and multiplayer.get_peers().size() > 0:
		cl_treeless.rpc(S.treeless)
	Plants.tick(self)


## A tree never comes back on top of anything of a survivor's: it waits until the place is free. A survivor awake
## there doesn't stop it (they can walk out), but a fallen tree only comes back where nobody can see it appear.
func _room_to_grow(t: Array, size: String) -> bool:
	if Plants.near(self, t[0], T.TREE_SIZES[size].room):
		return false
	if size == "fallen":
		for q in S.players.values():
			if not q.asleep and q.pos.distance_to(t[0]) < T.FALLEN_UNSEEN:
				return false
	return not _tree_taken(map.decor.circles(t), T.TREE_SIZES[size].room)


func _new_item(kind: String) -> Dictionary:
	var it := {"type": kind, "born": S.time}
	if T.TOOLS.has(kind):
		it["uses"] = T.TOOLS[kind].uses
	if kind == "torch_lit":
		it["left"] = T.TORCH_SECS
	return it


## The tool in the selected slot, "" if what is selected is not one.
func _tool(p: Dictionary) -> String:
	var k := _held_type(p)
	return k if T.TOOLS.has(k) else ""


static func _is_rod(kind: String) -> bool:
	return kind == "fishing_rod" or kind == "hook_rod"


## A rod, or a spear to stab at them with.
static func _fishes(kind: String) -> bool:
	return _is_rod(kind) or kind == "flint_spear"


static func _is_axe(kind: String) -> bool:
	return T.TOOLS.has(kind) and T.TOOLS[kind].has("cut")


## One use off the selected tool; it breaks at zero.
func _wear(p: Dictionary) -> void:
	_wear_slot(p, _sel(p))


## The same for the tool in slot `i`, if there is one.
func _wear_slot(p: Dictionary, i: int) -> void:
	var it = null if i < 0 or i >= p.slots.size() else p.slots[i]
	if it == null or not T.TOOLS.has(it.type):
		return
	it["uses"] = int(it.get("uses", T.TOOLS[it.type].uses)) - 1
	if it.uses <= 0:
		p.slots[i] = null
		_emptied(p, i)
		_tell(p, "Your %s broke." % T.ITEMS[it.type].label.to_lower())


func _empty_hands() -> Array:
	var a := []
	a.resize(T.HAND_SLOTS)
	return a


## The selected slot, which may be empty, or -1 for none (both are bare hands).
func _sel(p: Dictionary) -> int:
	return clampi(int(p.get("sel", 0)), -1, p.slots.size() - 1)


## Slot `i` was just dropped or used up. If it was the selected one, the first slot that still holds
## something is selected instead.
func _emptied(p: Dictionary, i: int) -> void:
	if i != _sel(p) or p.slots[i] != null:
		return
	var other := _first_filled(p)
	if other >= 0:
		p.sel = other


## What is in the selected slot, "" for bare hands.
func _held_type(p: Dictionary) -> String:
	var i := -1 if Chickens.carrying(p) else _sel(p)   # a chicken takes both hands
	var it = null if i < 0 else p.slots[i]
	return "" if it == null else it.type


## What `p` fights with. A swing under way keeps the item it started with.
func _fight_item(p: Dictionary) -> String:
	if p.get("cs", "") in ["wind", "throw"] or charging(p) or p.get("swing", 0.0) > 0.0:
		return p.get("swing_item", "")
	return _held_type(p)


static func _usable(it) -> bool:
	return it != null and not T.ITEMS[it.type].get("crack", false) and (T.ITEMS[it.type].food > 0.0 or T.ITEMS[it.type].water > 0.0)


static func _is_drink(it) -> bool:
	return T.ITEMS[it.type].water > T.ITEMS[it.type].food


func _free_slot(p: Dictionary) -> int:
	for i in p.slots.size():
		if p.slots[i] == null:
			return i
	return -1


## The first slot with something in it (what a robber takes).
func _first_filled(p: Dictionary) -> int:
	for i in p.slots.size():
		if p.slots[i] != null:
			return i
	return -1


func _drop_at(pos: Vector2, it: Dictionary) -> void:
	if it.type == "lizard":   # never an item on the ground, however it gets there
		Lizards.loose(self, pos, it)
		return
	if it.type == "lizard_tail":
		it["landed"] = S.time
	if map.swimming(pos):   # lost at sea: the water brings it in later
		_adrift(pos, it)
		return
	var at := pos + Vector2(randf_range(-14, 14), randf_range(-8, 8))
	if map.hills != null and map.hills.in_rock(at):
		at = map.near_walkable(at, 10.0)
	S.ground.append({"id": S.next_id, "pos": at, "item": it})
	S.next_id += 1


## Permanent death. The survivor is gone for good: skills, XP and name-bound body are
## deleted. Their items drop where they fell and a corpse marks the spot (others can loot).
## The player has to start a new survivor from the menu.
func _die(p: Dictionary, cause: String) -> void:
	Chickens.jump(self, p)
	Plants.orphan(self, p.name)
	Gate.forget(self, p.name)
	for i in p.slots.size():
		if p.slots[i] != null:
			_drop_at(p.pos, p.slots[i])
			p.slots[i] = null
	if p.get("dummy", false):
		S.players.erase(p.name)
		return
	S.corpses.append({"id": S.next_id, "name": p.name, "pos": map.ashore(p.pos) if map.in_water(p.pos) else p.pos, "color": p.color, "died": S.time, "bot": p.get("bot", false),
		"days": int((S.time - p.born) / T.DAY) + 1 if p.has("born") else 0})
	S.next_id += 1
	var peer: int = p.peer
	var msg := "You died: %s. A new survivor keeps %d%% of your XP. Press Play to start one." % [cause, roundi(Sk.keep_share(int(p.get("sxp", 0))) * 100.0)]
	if peer != 0:
		drawing.close(peer)
		peer_names.erase(peer)
		if peer == 1 and serving:
			_host_waits(p.name, cause)
		elif peer == 1 and not dedicated:
			leave.emit.call_deferred(msg)
		elif peer > 0:
			cl_died.rpc_id(peer, msg)
	# the next survivor with this name keeps a small part of the skills (the pain, not the wipe)
	S.legacy[p.name] = Sk.legacy(p)
	S.died_at[p.name] = p.pos
	if T.KEEP_NOTEBOOK:
		if not S.has("notebooks"):
			S["notebooks"] = {}
		S.notebooks[p.name] = {"known": p.get("known", {}), "made": p.get("made", {})}
	points[p.name] = maxi(int(points.get(p.name, 0)), T.AP_AFTER_DEATH)
	respawn_at[p.name] = Time.get_ticks_msec() + int(T.RESPAWN_COOLDOWN * 1000.0)
	S.players.erase(p.name)   # keys[p.name] stays, so only the same player can reuse the name
	if bots != null:
		bots.died(p.name, cause)
	_tell_all("%s died (%s)." % [p.name, cause])
	print("[mi] ", p.name, " died: ", cause)


## The host's survivor died with others able to be here: closing would drop them all, so the island carries on
## and the host washes up again after the same wait as anyone else.
func _host_waits(nm: String, cause: String) -> void:
	back_as = nm
	back_at = Time.get_ticks_msec() + int(T.RESPAWN_COOLDOWN * 1000.0)
	_close_crafting()
	skill_ui.visible = false
	back_why = cause


func _host_return() -> void:
	if back_as == "" or Time.get_ticks_msec() < back_at:
		return
	var nm := back_as
	back_as = ""
	my_name = _join_player(1, nm)


## What's the closest thing this position could interact with? Shared by host
## (to act) and every client (to show the "[E] ..." hint).
func find_target(pos: Vector2, me_name := "", point := {}) -> Dictionary:
	if not point.is_empty():   # pointed at something within reach: exactly that one
		var picked := _pointed(pos, point)
		if not picked.is_empty():
			return picked
	var holder: Dictionary = S.players.get(me_name, {})
	if not holder.is_empty() and Chickens.carrying(holder):   # both hands full: only a pen is of any use
		var pen := Chickens.pen_near(self, pos)
		return {} if pen.is_empty() else {"kind": "build", "id": pen.id}
	var hole := Holes.open_at(self, pos, me_name)
	if not hole.is_empty():
		return {"kind": "hole", "id": hole.id, "pos": hole.pos}
	var best := {}
	var bd: float = T.INTERACT_RANGE
	var dragger: Dictionary = S.players.get(me_name, {})
	if not dragger.is_empty() and dragger.get("drag", 0) != 0:   # E lets go
		return {"kind": "body", "id": dragger.drag, "pos": dragger.pos}
	for q in S.players.values():   # a downed or tied survivor can be robbed
		if q.name != me_name and (q.get("down", false) or Traps.tied(q)):
			var d := pos.distance_to(q.pos)
			if d < bd:
				bd = d
				best = {"kind": "downed", "id": 0, "name": q.name}
	var litter := {}   # an empty can at your feet only when there is nothing else there
	for g in S.ground:
		var d := pos.distance_to(g.pos)
		if g.item.type == "empty_can":
			if d < T.INTERACT_RANGE:
				litter = {"kind": "ground", "id": g.id}
		elif d < bd:
			bd = d
			best = {"kind": "ground", "id": g.id}
	for st in S.stashes:
		var d := pos.distance_to(st.pos)
		if d < bd:
			bd = d
			best = {"kind": "stash", "id": st.id}
	for c in S.corpses:   # after what lies on the ground: dropped things are picked up first
		var d := pos.distance_to(c.pos)
		if d < bd and c.get("by", "") == "":
			bd = d
			best = {"kind": "body", "id": c.id, "pos": c.pos}
	var me: Dictionary = S.players.get(me_name, {})
	if not me.is_empty() and _is_axe(_held_type(me)):   # trees only get in the way of E when you hold an axe
		for tree in map.decor.trees_near(pos, bd + 110.0):
			if tree.size.ends_with("_palm") and map.decor.coconut_cap([tree.pos, "palm", tree.look]) > 0:
				continue   # E climbs it (below), and a swing cuts it all the same
			var near := Felling.nearest(tree, pos)
			var d: float = maxf(0.0, near.d + 9.0)
			if d < bd and map.inside(tree.pos):
				bd = d
				best = {"kind": "tree", "id": 0, "key": tree.key, "pos": near.at, "size": tree.size}
	var table := {}
	for b in S.builds:   # an outline to fill, or a campfire (a finished wall has nothing to use)
		var d := pos.distance_to(b.pos)
		if b.kind == Chickens.PEN and b.done:
			d = Chickens.pen_dist(b.pos, pos)
			if d < T.PEN_REACH and d < bd:
				bd = d
				best = {"kind": "build", "id": b.id}
			continue
		if d >= T.INTERACT_RANGE or (b.done and b.kind not in ["campfire", "sign", "flag", "grave_marker", "stockpile", "gate"] and (me.is_empty() or build_use(me, b).is_empty())):
			continue
		if not b.done and not me.is_empty() and build_use(me, b).is_empty():
			d += T.IDLE_BLUEPRINT   # one you can't add to never gets in front of one you can
		if b.kind == Roof.KIND:
			d += T.IDLE_BLUEPRINT   # nor does a roof in front of what stands under it
		if best.is_empty() or d < bd:
			bd = d
			best = {"kind": "build", "id": b.id}
	for e in S.get("alarms", []):   # only one with something to do to it, so a rope never gets in the way
		var d := Traps.distance(e, pos)
		if d < bd and not me.is_empty() and not Traps.use(self, me, e).is_empty():
			bd = d
			best = {"kind": "alarm", "id": e.id}
	for s in spots_near(pos, minf(bd, T.INTERACT_RANGE)):
		var d := pos.distance_to(s.pos)
		if s.ready and d < bd:
			bd = d
			best = {"kind": "spot", "id": 0, "key": s.key, "item": s.item, "pos": s.pos}
	var hen := Chickens.near(self, pos)
	if not hen.is_empty() and pos.distance_to(hen.pos) < bd:
		bd = pos.distance_to(hen.pos)
		best = {"kind": "hen", "id": hen.id, "pos": hen.pos}
	for r in plants.values():   # one with nothing to do to it never gets in front of one you can use
		var d := pos.distance_to(r.pos)
		if d >= T.INTERACT_RANGE:
			continue
		if not Plants.useful(self, me, r):
			d += T.IDLE_BLUEPRINT
		if best.is_empty() or d < bd:
			bd = d
			best = {"kind": "plant", "id": r.id}
	for tree in map.decor.palms_near(pos, T.INTERACT_RANGE):   # one that never has coconuts offers nothing
		if map.decor.coconut_cap([tree.pos, "palm", tree.look]) == 0:
			continue
		var d := pos.distance_to(tree.pos)
		if d <= T.PALM_TOUCH:
			d = -1.0   # at the trunk the coconuts come first; further out, whatever lies closer
		if d < bd:
			bd = d
			best = {"kind": "palm", "id": 0, "key": tree.key, "pos": tree.pos}
	for bush in map.decor.bushes_near(pos, T.INTERACT_RANGE):
		var d := pos.distance_to(bush.pos)
		if berries_on(bush.key) <= 0:
			d += T.BUSH_EMPTY_LAST
		if d < bd and not bush_hidden(bush.pos):
			bd = d
			best = {"kind": "berries", "id": 0, "key": bush.key, "pos": bush.pos}
	for th in map.usable:    # the wreck, the spring, the fishing spot (objects.gd: reach)
		var d: float = pos.distance_to(th.stand) - th.reach
		if d < bd:
			bd = d
			best = {"kind": th.use, "id": th.id}
	var ashore := Washup.target(S.get("wash", {}), pos)
	if not ashore.is_empty() and ashore.far < bd:
		bd = ashore.far
		best = ashore
	if not me.is_empty() and _held_type(me) == "":   # a crab is caught with an empty hand
		var lizard := Lizards.near(self, pos)
		if not lizard.is_empty() and pos.distance_to(lizard.pos) < bd:
			bd = pos.distance_to(lizard.pos)
			best = {"kind": "lizard", "id": lizard.id, "pos": lizard.pos}
		var crab := Animals.crab_near(self, pos)
		if not crab.is_empty() and pos.distance_to(crab.pos) < bd:
			bd = pos.distance_to(crab.pos)
			best = {"kind": "crab", "id": crab.id, "pos": crab.pos}
	if not me.is_empty() and _held_type(me) == "torch_lit" and (best.is_empty() or best.kind == "spot"):
		var tg: Dictionary = map.decor.grass.at(pos, 30.0)
		if not tg.is_empty() and not grass_view.has(tg.key):
			return {"kind": "grass", "id": 0, "key": tg.key}
	for i in map.rocks.size():
		if pos.distance_to(map.rocks[i]) < T.INTERACT_RANGE and (best.is_empty() or (best.kind == "spot" and not me.is_empty() and drawing.pen_slot(me) >= 0)):
			return {"kind": "rock", "id": i}
	var at_shore: bool = map.at_lake(pos)   # fresh water anywhere along the lake or a river, not a spot of its own
	var lake := {"kind": "water", "id": -1 if at_shore else -2}
	at_shore = at_shore or map.at_river(pos)
	if best.is_empty() and at_shore and (me.is_empty() or not _fishes(_tool(me))):
		return lake
	# anywhere round a fishing spot. With a rod in hand, fishing also beats the clay and moss growing on the bank
	if best.is_empty() or (best.kind == "spot" and not me.is_empty() and _fishes(_held_type(me))):
		for th in map.usable:
			if th.use == "fish" and pos.distance_to(th.stand) < T.FISH_AREA:
				return {"kind": "fish", "id": th.id}
	# a shell in hand, like a rod, beats what grows on the bank
	if (best.is_empty() or (best.kind == "spot" and not me.is_empty() and _held_type(me) == "shell")) and at_shore:
		return lake
	# the crafting table last, so nothing lying by it is hidden by it. But what you couldn't pick up anyway, or
	# don't need while you carry something for the table, doesn't stand in its way
	var loose: bool = best.get("kind", "") in ["spot", "ground"] and not me.is_empty() and _table_first(me)
	if best.is_empty() or loose:
		for b in S.builds:
			if b.kind == "crafting_table" and b.done and pos.distance_to(b.pos) < T.INTERACT_RANGE:
				table = {"kind": "table", "id": b.id}
		if not table.is_empty():
			return table
	if not me.is_empty() and (best.is_empty() or best.kind == "spot"):
		if _held_type(me) in Holes.COVERS and not Holes.earth_at(self, pos).is_empty():
			return {"kind": "earth", "id": 0, "pos": Holes.earth_at(self, pos).pos}
		if best.is_empty() and _held_type(me) == "digging_stick" and Holes.soft(self, pos):
			return {"kind": "dig", "id": 0, "pos": pos}
	return litter if best.is_empty() else best


## Full hands, or something in them that the table takes.
func _table_first(me: Dictionary) -> bool:
	if _free_slot(me) < 0:
		return true
	if Building.on(self) and Workshop.in_hands(me):
		return true
	return _slot_with(me, func(k): return Craft.table_ids().any(func(id): return Craft.parts(self, id).has(k))) >= 0


## What `point` stands for, if it is still there and within reach, else {}. It comes from a client, so every
## part is checked.
func _pointed(pos: Vector2, point: Dictionary) -> Dictionary:
	match str(point.get("kind", "")):
		"table":
			var id = point.get("id")
			if id is int:
				var b := _find_by_id(S.builds, id)
				if not b.is_empty() and b.kind == "crafting_table" and b.done and pos.distance_to(b.pos) < T.INTERACT_RANGE:
					return {"kind": "table", "id": id}
		"ground":
			var id = point.get("id")
			if id is int:
				var g := _find_by_id(S.ground, id)
				if not g.is_empty() and pos.distance_to(g.pos) < T.INTERACT_RANGE:
					return {"kind": "ground", "id": id}
		"spot":
			var key = point.get("key")
			if key is Vector2i:
				for s in spots_near(pos, T.INTERACT_RANGE):
					if s.key == key and s.ready:
						return {"kind": "spot", "id": 0, "key": s.key, "item": s.item, "pos": s.pos}
		"plant":
			var id = point.get("id")
			if id is int and plants.has(id) and pos.distance_to(plants[id].pos) < T.INTERACT_RANGE:
				return {"kind": "plant", "id": id}
		"stash":
			var id = point.get("id")
			var i = point.get("i")
			if id is int and i is int:
				var st := _find_by_id(S.stashes, id)
				if not st.is_empty() and pos.distance_to(st.pos) < T.INTERACT_RANGE and i >= 0 and i < st.items.size():
					return {"kind": "stash", "id": id, "i": i}
	return {}


## The item lying on the ground (or material spot) under the mouse that you can reach: what `_pointed` takes, or {}.
func point_at_ground(pos: Vector2, mouse: Vector2) -> Dictionary:
	var best := {}
	var bd: float = T.POINT_RANGE
	for g in S.ground:
		var d := mouse.distance_to(g.pos)
		if d < bd and pos.distance_to(g.pos) < T.INTERACT_RANGE and not Roof.hides(self, g.pos, pos):
			bd = d
			best = {"kind": "ground", "id": g.id}
	for r in plants.values():
		var d := mouse.distance_to(r.pos + Vector2(0, -12))
		if d < bd and pos.distance_to(r.pos) < T.INTERACT_RANGE:
			bd = d
			best = {"kind": "plant", "id": r.id}
	var spots := spots_near(mouse, T.POINT_RANGE) if mouse.distance_to(pos) < T.POINT_RANGE + T.INTERACT_RANGE else []
	for s in spots:
		var d := mouse.distance_to(s.pos)
		if s.ready and d < bd and pos.distance_to(s.pos) < T.INTERACT_RANGE:
			bd = d
			best = {"kind": "spot", "key": s.key}
	if best.is_empty():   # the mouse on the vines of a trunk
		for tree in map.decor.trees_near(mouse, Vines.REACH_UP * T.OLD_FOREST_TREE_SIZE + 20.0):
			if not tree.size in ["big", "medium"] or not Vines.on_trunk(mouse, tree.key, tree.block, map.decor.tree_scale(tree.pos)):
				continue
			for m in Vines.spots(map.decor, tree.key):
				if pos.distance_to(m[0]) < T.INTERACT_RANGE and _spot_ready(Vector2i(m[0]), m[2], _mat_share(), m[1]):
					return {"kind": "spot", "key": Vector2i(m[0])}
	return best


## E on this screen. With the mouse on an item, that one is taken.
func _interact() -> void:
	var me: Dictionary = S.players.get(my_name, {}) if not S.is_empty() else {}
	if not me.is_empty() and me.cs == "" and not me.down and not Traps.tied(me):
		var t := find_target(me.pos, my_name, pointed)
		if t.get("kind", "") == "table":
			_open_table(t.id)
			return
	if pointed.is_empty():
		_send_cmd("interact")
	elif is_host:
		_on_cmd(1, "interact", pointed)
	else:
		srv_take.rpc_id(1, pointed)


@rpc("any_peer", "call_remote", "reliable")
func srv_take(point: Dictionary) -> void:
	if is_host:
		_on_cmd(multiplayer.get_remote_sender_id(), "interact", point)


## The stash under the mouse that you stand close enough to look into, or {}.
func hover_stash(pos: Vector2, mouse: Vector2) -> Dictionary:
	for st in S.stashes:
		if pos.distance_to(st.pos) < T.INTERACT_RANGE and Art.build_rect(st.pos, st.get("kind", "leaf_stash")).has_point(mouse):
			return st
	return {}


## Your level in a skill, or in "melee" / "ranged" (0 if you never trained it).
func level(p: Dictionary, id: String) -> int:
	if id == "survival":
		return Sk.survivor_level(int(p.get("sxp", 0)))
	return Sk.skill_level(p.get("xp", {}), id)


## The closest awake survivor you could hand something to.
func give_target(p: Dictionary) -> Dictionary:
	var best := {}
	var bd: float = T.GIVE_RANGE
	for q in S.players.values():
		if q.name == p.name or q.asleep:
			continue
		var d: float = p.pos.distance_to(q.pos)
		if d < bd:
			bd = d
			best = q
	return best


func _find_by_id(list: Array, id: int) -> Dictionary:
	for e in list:
		if e.id == id:
			return e
	return {}


func _start(p: Dictionary, kind: String, secs: float, label: String, target := {}) -> void:
	if not _can_pay(p, kind):
		return
	p.act = kind
	p.act_t = 0.0
	p.act_len = secs * (Sk.hands_mult(level(p, "survival")) if kind in Sk.HAND_ACTS else 1.0)
	p.act_label = label
	p.act_target = target


## `arg` is a number, except "interact" with something pointed at: {kind, id or key, i}.
func _on_cmd(peer: int, cmd: String, arg: Variant) -> void:
	var p := _player_of(peer)
	if p.is_empty() or p.asleep or p.has("drift"):
		return
	if p.down:
		if cmd == "revive":
			_call_help(p)
		if cmd != "slot" or not starving(p):   # someone who collapsed can still eat what they carry
			return
	if Traps.tied(p):
		return
	if map.swimming(p.pos) and cmd not in SWIM_CMDS and not (cmd == "slot" and arg != _sel(p)):
		return   # your arms are busy keeping you up
	if p.cs != "" and cmd not in ["strike_down", "strike_up", "guard_down", "guard_up", "step", "crouch", "slot", "speed", "tp", "ap_give", "ap_zero"]:
		return   # busy fighting
	if Chickens.carrying(p) and cmd not in ["tp", "crouch", "step", "interact", "hold", "unhold", "speed", "ap_give", "ap_zero", "guard_up", "strike_up"]:
		_tell(p, "Your hands are full.")
		return
	match cmd:
		"tp":
			if not _may_cheat(p, peer, "Only an island admin can jump between spawns."):
				return
			if T.TEST_BUILD and not map.spawns.is_empty():
				p.pos = map.spawns[posmod(arg, map.spawns.size())]
				p.act = ""
				p.input = Vector2.ZERO
		"strike_down":
			_press_strike(p)
		"strike_up":
			p.want_strike = false
		"guard_down":
			p.want_guard = true
			_cancel_attack(p)
			if p.cs == "" and p.guard_cd <= 0.0:
				_raise_guard(p)
		"crouch":
			Sk.crouch_ask(p, arg == 1)
		"guard_up":
			p.want_guard = false
			if p.cs == "guard":
				_lower_guard(p)
		"step":
			if float(p.get("snared", 0.0)) <= 0.0:
				_press_step(p)
		"revive", "finish":
			var q := downed_near(p)
			if not q.is_empty() and Traps.tied(q):
				if cmd == "revive":
					var secs := T.TIME_SNIP if _held_type(p) == "snips" else T.TIME_CUT
					var target := {"name": q.name}
					if _held_type(p) == "flint_knife":
						secs *= T.KNIFE_WORK
						target["knife"] = _sel(p)
					_start(p, "cut", secs, "Cutting %s loose" % q.name, target)
					return
				q = {}   # a tied survivor can't be finished off
			if q.is_empty():
				var b := break_target(p) if cmd == "finish" else {}
				if not b.is_empty():
					if b.has("cell") and Bridge.break_error(self, b.cell) != "":
						_tell(p, Bridge.break_error(self, b.cell))
						return
					var secs := Sk.break_secs(self, p, b, float(Craft.def(b.kind).get("break", T.TIME_BREAK)))
					if _snipped(p, b):
						secs = T.TIME_SNIP
					var whole: bool = b.done and not Building.removable(p, b)
					_start(p, "break", secs if whole else T.TIME_ADD, "Breaking" if whole else "Removing", {"id": b.id} if not b.has("cell") else {"id": -1, "cell": b.cell})
					if whole and p.act == "break" and not _snipped(p, b) and not _find_by_id(S.builds, b.id).is_empty():
						Damage.begin(self, p, b)
				else:
					_tell(p, "Nobody downed within reach.")
			elif cmd == "revive" and starving(q):
				if _sel(p) < 0 or not _usable(p.slots[_sel(p)]):
					_tell(p, "Hold food or water to save %s." % q.name)
					return
				_start(p, "revive", T.REVIVE_TIME, "Feeding %s" % q.name, {"name": q.name, "slot": _sel(p)})
			elif cmd == "revive":
				_start(p, "revive", T.REVIVE_TIME, "Reviving %s" % q.name, {"name": q.name})
			else:
				_start(p, "finish", T.FINISH_TIME, "Finishing off %s" % q.name, {"name": q.name})
		"drop":
			var i := _sel(p)
			if i >= 0 and p.slots[i] != null:
				_drop_at(p.pos, p.slots[i])
				p.slots[i] = null
				_emptied(p, i)
		"slot":   # a number key: select that slot. Again: eat or drink what is in it, or else select nothing
			if arg < 0 or arg >= p.slots.size():
				return
			if arg != _sel(p):
				p.sel = arg
				return
			var it = p.slots[arg]
			if it != null and T.ITEMS[it.type].get("crack", false):
				_tell(p, "Put it down and hit it with a stone first.")
			if it != null and it.type == "head_band" and p.cs == "":
				_start(p, "wear", T.TIME_WEAR, "Putting it on", {"slot": arg, "item": it})
			elif not _usable(it):
				p.sel = -1
			elif p.cs == "":
				_start(p, "eat", T.TIME_EAT, "Drinking" if _is_drink(it) else "Eating", {"slot": arg, "item": it})
		"add_to":   # an item dragged onto a blueprint: build * 100 + slot
			if arg is int and arg >= 0:
				_add_to(p, arg / 100, arg % 100)
		"table":   # the crafting table's menu: {id, do, slot, recipe, n}
			if arg is Dictionary:
				_use_table(p, arg)
		"pull":
			if arg is int:
				Plants.start_pull(self, p, arg)
		"pull_stop":
			Plants.stop_pull(p)
		"interact":
			if Chickens.carrying(p):
				Chickens.put(self, p)
				return
			var t := find_target(p.pos, p.name, arg if arg is Dictionary else {})
			if t.is_empty():
				if at_sea(p):
					_start(p, "seawater", T.TIME_SPRING, "Drinking seawater")
				return
			if t.kind == "stash" and not t.has("i"):
				var burn_st := _find_by_id(S.stashes, t.id)
				var feed := Animals.feed_use(self, p, burn_st)
				if not feed.is_empty():
					_start(p, feed.act, T.TIME_ADD, "Giving it water" if feed.act == "crab_drink" else "Feeding the crab", {"id": burn_st.id})
					return
				var u := Fire.use(self, p, burn_st)
				if not u.is_empty():
					Fire.start(self, p, burn_st, u)
					return
			if t.kind == "wreck" and _held_type(p) == "torch" and Fire.plane_smoulders(self):
				_start(p, "torch_plane", T.TIME_ADD, "Lighting the torch", t)
				return
			if t.kind not in ["water", "build", "tree", "table", "alarm", "downed", "dig", "earth", "hole", "body", "plant", "hen", "lizard"] and _free_slot(p) < 0:   # logs fall on the ground
				_tell(p, "Your hands are full! (%d slots) Eat something, drop it or stash it." % p.slots.size())
				return
			match t.kind:
				"dig": _start(p, "dig", T.DIG_SECS, "Digging")
				"earth": Holes.cover(self, p)
				"body": Graves.grab(self, p, t.id)
				"hole":
					var h := Holes.by_id(self, t.id)
					if h.items.is_empty():
						_tell(p, "The hole is empty. R: put something in. Hold E: fill it in.")
					elif _free_slot(p) < 0:
						_tell(p, "Your hands are full!")
					else:
						_start(p, "hole_take", T.TIME_TAKE, "Taking", t)
				"downed":
					var q: Dictionary = S.players.get(t.name, {})
					if not q.is_empty() and q.down and not starving(q) and _held_type(p) == "rope":
						_start(p, "tie", T.TIME_TIE, "Tying %s up" % t.name, {"name": t.name, "slot": _sel(p)})
					elif _free_slot(p) < 0:
						_tell(p, "Your hands are full! (%d slots) Eat something, drop it or stash it." % p.slots.size())
					elif q.is_empty() or _first_filled(q) < 0:
						_tell(p, "%s has nothing on them." % t.name)
					else:
						_start(p, "rob", T.TIME_ROB, "Robbing %s" % t.name, {"name": t.name})
				"plant": Plants.interact(self, p, t.id)
				"ground": _start(p, "ground", T.TIME_GROUND, "Picking up", t)
				"rock": drawing._on_open(p.peer, "rock", t.id)
				"grass": _start(p, "light_grass", T.TIME_ADD, "Setting the grass alight", t)
				"tree": _tell(p, "Swing your axe at it.")
				"spot":
					var secs: float = T.MATERIALS[t.item].secs
					if _held_type(p) == "flint_knife" and t.item in T.KNIFE_PICKS:
						secs *= T.KNIFE_WORK
						t["knife"] = _sel(p)
					_start(p, "gather", Sk.pick_time(secs, level(p, "foraging")), "Picking up %s" % T.ITEMS[t.item].label.to_lower(), t)
				"build": _use_build(p, _find_by_id(S.builds, t.id))
				"hen": _start(p, "hen_pick", T.HEN_PICK_SECS, Chickens.ACTS.hen_pick, {"id": t.id})
				"crab": Animals.press_crab(self, p, t.id)
				"lizard": Lizards.press(self, p, t.id)
				"alarm":
					var u := Traps.use(self, p, _find_by_id(S.alarms, t.id))
					if not u.is_empty():
						_start(p, u.act, T.TIME_ALARM if u.act == "reset" else T.TIME_ADD, Traps.LABELS[u.act], {"id": t.id})
				"palm":
					if coconuts(t.key) <= 0:
						_tell(p, "No coconuts on this palm right now.")
					else:
						_start(p, "palm", Sk.pick_time(T.TIME_PICK, level(p, "foraging")), "Climbing palm", t)
				"berries":
					if berries_on(t.key) <= 0:
						_tell(p, "This bush is picked bare. Berries grow back over time.")
					else:
						_start(p, "berries", Sk.pick_time(T.TIME_PICK, level(p, "foraging")), "Picking berries", t)
				"wreck":
					if _wreck_left() <= 0:
						_tell(p, "The wreck has been picked clean.")
					else:
						_start(p, "wreck", T.TIME_SEARCH, "Searching wreck", t)
				"wash":
					Washup.search(self, p)
				"wash_heavy":
					Washup.pull(self, p)
				"bag":
					if S.bags.has(map.thing("bag", t.id).name):
						_tell(p, "This bag is empty.")
					else:
						_start(p, "bag", T.TIME_SEARCH, "Searching bag", t)
				"water":
					if stock_left(water_key(t.id)) <= 0:
						_tell(p, "It's just mud right now. It fills up again in a few hours.")
					else:
						var fill := _held_type(p) == "shell"
						_start(p, "fill" if fill else "water", T.TIME_SPRING, "Filling the shell" if fill else "Drinking", t)
				"fish":
					if not _fishes(_tool(p)):
						_tell(p, "You need a fishing rod or a spear in your selected slot.")
					elif stock_left(map.thing("fish", t.id).key) <= 0:
						_tell(p, "This water is fished out. The fish come back over time.")
					else:
						_start(p, "fish", Sk.cast_time(T.FISH_TIME, level(p, "fishing")), "Fishing", t)
				"stash":
					var st := _find_by_id(S.stashes, t.id)
					if st.items.is_empty():
						_tell(p, "This stash is empty.")
					else:
						if t.has("i"):   # the one pointed at, not just the next
							t["item"] = st.items[t.i]
						_start(p, "take", Sk.steal_time(T.TIME_TAKE, level(p, "sneaking")), "Rummaging", t)
		"hold":   # E held down, for what a tap does not do
			var t := find_target(p.pos, p.name)
			var gate := _find_by_id(S.builds, t.id) if t.get("kind", "") == "build" else {}
			if gate.get("kind", "") == Gate.KIND:
				Gate.hold(self, p, gate)
				return
			var pen := Chickens.pen_of(self, t)
			if not pen.is_empty():
				Chickens.press(self, p, pen, true)
			elif Chickens.carrying(p):
				return
			elif t.get("kind", "") == "hole":
				_start(p, "hole_close", T.HOLE_CLOSE_SECS, "Filling it in", t)
			else:
				Graves.start_burying(self, p)
		"unhold":
			if p.act == "bury" or p.act in Gate.HELD:
				p.act = ""
		"store":
			var t := find_target(p.pos, p.name)
			if t.get("kind", "") == "hole":
				var h := Holes.by_id(self, t.id)
				if _sel(p) < 0 or p.slots[_sel(p)] == null:
					_tell(p, "Your selected slot is empty.")
				elif h.items.size() >= T.HOLE_PLACES:
					_tell(p, "The hole is full.")
				elif _held_type(p) == "torch_lit":
					_tell(p, "Not with that fire.")
				else:
					_start(p, "hole_store", T.TIME_STORE, "Storing", {"id": t.id, "slot": _sel(p)})
				return
			if t.get("kind", "") != "stash":
				_tell(p, "Stand next to a stash to store things.")
				return
			if _sel(p) < 0 or p.slots[_sel(p)] == null:
				_tell(p, "Your selected slot is empty.")
				return
			var st := _find_by_id(S.stashes, t.id)
			if st.items.size() >= stash_slots(st):
				_tell(p, "That stash is full.")
				return
			if _held_type(p) == "torch_lit" or Fire.burning(st):
				_tell(p, "Not with that fire.")
				return
			_start(p, "store", T.TIME_STORE, "Storing", {"id": t.id, "slot": _sel(p)})
		"give":
			var i := _sel(p)
			if i < 0 or p.slots[i] == null:
				_tell(p, "Your selected slot is empty.")
				return
			var q := give_target(p)
			if q.is_empty():
				_tell(p, "Nobody close enough to hand it to.")
				return
			if _free_slot(q) < 0:
				_tell(p, "%s's hands are full." % q.name)
				return
			_start(p, "give", T.TIME_GIVE, "Giving to %s" % q.name, {"to": q.name, "slot": i})
			_tell(q, "%s is handing you %s..." % [p.name, _a(p.slots[i].type)])
		"ap_give", "ap_zero":
			if not _may_cheat(p, peer, "Only an island admin can change points."):
				return
			points[p.name] = int(points.get(p.name, 0)) + T.AP_TEST_GRANT if cmd == "ap_give" else 0
			_tell(p, "Test: you now have %d points." % points[p.name])
		"speed":
			if not _may_cheat(p, peer, "Only an island admin can change the time speed."):
				return
			var i := T.SPEEDS.find(S.speed)
			var step := -1 if arg < 0 else 1
			if i < 0:
				i = T.SPEEDS.find(T.DEFAULT_SPEED)
			S.speed = T.SPEEDS[(i + step + T.SPEEDS.size()) % T.SPEEDS.size()]
			_tell_all("%s set time to x%d." % [p.name, int(S.speed)])
			print("[mi] speed x%d set by %s" % [int(S.speed), p.name])


# =====================================================================
#  Materials and building. The host decides; clients use the same checks to draw outlines and hints.
# =====================================================================

## The material spots within `radius` of `pos`: [{key, item, pos, ready}]. Where they are never changes
## (island_decor.gd grows them); the world only remembers which were picked, and when.
func spots_near(pos: Vector2, radius: float) -> Array:
	var out: Array = []
	for m in map.decor.mats_in(Rect2(pos - Vector2(radius, radius), Vector2(radius, radius) * 2.0)):
		if pos.distance_to(m[0]) <= radius:
			var key := Vector2i(m[0])
			out.append({"key": key, "item": m[1], "pos": m[0], "ready": _spot_ready(key, m[2], _mat_share(), m[1])})
	return out


## How many of the spots have something on them: more survivors awake, more to find.
func _mat_share() -> float:
	var awake := 0
	for p in S.players.values():
		if not p.asleep and not p.get("dummy", false):
			awake += 1
	return minf(1.0, T.MAT_SHARE_BASE + T.MAT_SHARE_PER_PLAYER * maxi(0, awake - 1))


## A third of the loose branches and stones look like something you pull apart. Same spot, same item: only looks.
var _looks := {}   # [spot, item] -> its look: the ground never changes


func _breakable_look(pos: Vector2, item: String) -> String:
	var key := [pos, item]
	if not _looks.has(key):
		_looks[key] = _work_out_look(pos, item)
	return _looks[key]


func _work_out_look(pos: Vector2, item: String) -> String:
	if item != "branch" and item != "stone":
		return ""
	var h := Vector2i(pos)
	if map.decor._rand(h.x, h.y, 390) >= 1.0 / 3.0:
		return ""
	if item == "stone":
		return "rock_pile"
	var g: String = map.decor.ground_at(pos)
	if g != "forest":
		return "driftwood" if g == "sand" else ""
	return "branch_pine" if map.decor.zones != null and map.decor.zones.area(pos) == "The Pines" else "branch_leaves"


func _draw_breakable(look: String, pos: Vector2, ready: bool) -> void:
	var piece := look + ("" if ready else "_broken")
	if look == "driftwood" and ready:
		piece = "driftwood_%d" % (1 + (int(pos.x) & 1))
	var working: Array = S.players.values().filter(func(p): return p.act == "gather" and p.act_target.get("key") == Vector2i(pos))
	var shake := roundf(sin(clock * 30.0) * 2.0) if ready and not working.is_empty() else 0.0
	var r: Rect2 = map.decor.Scenery.regions[piece]
	draw_texture_rect_region(map.decor.Scenery.atlas, Rect2(Vector2(shake - r.size.x, 6.0 - r.size.y * 2.0).round(), r.size * 2.0), r)
	if not working.is_empty():   # a few bits fly
		for i in 4:
			var k := fmod(clock * 2.0 + i * 0.25, 1.0)
			draw_rect(Rect2(Vector2((i - 1.5) * 14.0 * k, -8.0 - 18.0 * sin(k * PI)), Vector2(3, 3)), Color(0.5, 0.42, 0.3, 1.0 - k))


func _spot_ready(key: Vector2i, rank: float, share: float, item: String) -> bool:
	var last: float = maxf(S.picked.get(key, -INF), S.get("emptied", -INF))
	if S.picked.has(key) and Plants.near(self, Vector2(key), T.PLANT_ON):
		return false   # it waits while a plant is in its place
	return rank < share and S.time - last >= T.MATERIALS[item].get("regrow", T.MAT_REGROW_DAYS) * T.DAY


func _is_wall(kind: String) -> bool:
	return Craft.def(kind).get("wall", false)


## What a stash or chest holds.
func stash_slots(st: Dictionary) -> int:
	return int(T.BUILDS[st.get("kind", "leaf_stash")].stash)


## What a blueprint of `kind` costs if it is placed now.
func cost_of(kind: String) -> Dictionary:
	return Craft.parts(self, kind)


## Where an outline really goes: walls snap to squares so they line up.
func snap_build(kind: String, at: Vector2) -> Vector2:
	if kind == "grave_marker" and not Graves.free_mound(self, at).is_empty():
		return Graves.free_mound(self, at).pos
	if kind == Chickens.PEN:
		return Chickens.snap(at)
	if kind == Roof.KIND:
		return Roof.snap(at)
	if not Building.on_grid(kind) and not Craft.def(kind).has("deck"):
		return at.round()
	return (at / T.WALL_SIZE).floor() * T.WALL_SIZE + Vector2.ONE * T.WALL_SIZE * 0.5


## Why `p` can't put an outline of `kind` at `at`, or "" if they can (points aside).
func place_error(p: Dictionary, kind: String, at: Vector2) -> String:
	if p.pos.distance_to(at) > T.BUILD_REACH:
		return "Too far away: place it closer to you."
	if map.steep(at) and not Debug.on(p, "free"):
		return "Too steep to build here."
	if kind == "grave_marker":
		return "" if not Graves.free_mound(self, at).is_empty() else "A marker goes on a grave mound that has none."
	if kind == "snare" and Animals.snares_of(self, p.name) >= T.SNARE_MAX:
		return "You already have %d snares. Take one down first." % T.SNARE_MAX
	if kind == Stockpile.KIND and S.builds.filter(func(b): return b.kind == kind and b.owner == p.name).size() >= int(T.NEW_BUILDS[kind].each):
		return "You already have %d stockpiles." % int(T.NEW_BUILDS[kind].each)
	if kind == "flag" and S.builds.filter(func(b): return b.kind == "flag" and b.owner == p.name).size() >= T.FLAG_MAX:
		return "You already have %d flags. Break one first." % T.FLAG_MAX
	if kind == Chickens.PEN:
		if map.build_banned(at) and not Debug.on(p, "free"):
			return "You can't build here: this place stays open for everyone."
		if Chickens.pen_cells(at).any(func(c): return Plants.near(self, (Vector2(c) + Vector2(0.5, 0.5)) * T.WALL_SIZE, T.PLANT_ON)):
			return "Too close to a plant."
		return Chickens.place_error(self, p, at)
	if kind == Roof.KIND:   # it goes over things, so what stands below is not in its way
		return Roof.place_error(self, at, Debug.on(p, "free"))
	if Plants.near(self, at, T.PLANT_ON):
		return "Too close to a plant."
	var def := Craft.def(kind)
	var small: bool = def.has("item")   # a small thing may go anywhere you can stand, the start beach too
	if def.has("deck"):
		var c := Bridge.cell(at)
		if S.builds.any(func(b): return Craft.def(b.kind).has("deck") and Bridge.cell(b.pos) == c):
			return "There is already an outline there."
		return Bridge.place_error(self, def.deck, c)
	if def.has("stash"):
		var field := "chest" if kind == "chest" else "stash"
		var id: int = p.get(field, 0)
		if not _find_by_id(S.stashes, id).is_empty() or _find_by_id(S.builds, id).get("kind", "") == kind:
			return "You already have a %s. (One each for now.)" % ("chest" if kind == "chest" else "stash")
	if map.build_banned(at) and not small and not Debug.on(p, "free"):
		return "You can't build here: this place stays open for everyone."
	if not map.walkable(at):
		return "Nothing can stand there."
	if map.shore != null and map.shore.washed(at):
		return "The waves would wash it away."
	var gap: float = def.gap
	if not small:
		if map.decor.near_trunk(at, maxf(16.0, T.WALL_BLOCK + 2.0)):
			return "Too close to a tree."
		for th in map.things:
			if at.distance_to(th.pos) < th.def.get("build_gap", 0.0):
				return "Too close to something. Find an open spot."
	for st in S.stashes:
		if Building.on_grid(kind):
			if _wall_crowds(at, st.pos):
				return "Too close to a stash."
		elif at.distance_to(st.pos) < (gap if small else maxf(gap, T.BUILDS.leaf_stash.gap)):
			return "Too close to a stash."
	for b in S.builds:
		if b.kind == Roof.KIND or not b.done and b.owner != p.name:
			continue   # somebody else's blueprint is never in the way
		if b.kind == Chickens.PEN and Chickens.pen_rect(b.pos).grow(8.0).has_point(at):
			return "Too close to something already there."
		var other := Craft.def(b.kind)
		var mine_grid := Building.on_grid(kind)
		if mine_grid and other.has("stash") or def.has("stash") and Building.on_grid(b.kind):
			if _wall_crowds(at if mine_grid else b.pos, b.pos if mine_grid else at):
				return "Too close to something already there."
			continue
		var apart: float = T.ITEM_BLUEPRINT_GAP if small or other.has("item") else maxf(gap, other.gap)
		if at.distance_to(b.pos) < apart:
			return "Too close to something already there."
	return ""


## Would a stash or chest at `at` stand in the wall at `wall`? Anything outside that may touch it.
func _wall_crowds(wall: Vector2, at: Vector2) -> bool:
	var d := (at - wall).abs()
	return maxf(d.x, d.y) < T.WALL_SIZE * 0.5 + T.STASH_HALF


func _send_plant(at: Vector2) -> void:
	if is_host:
		_on_plant(1, at)
	else:
		srv_plant.rpc_id(1, at)


@rpc("any_peer", "call_remote", "reliable")
func srv_plant(at: Vector2) -> void:
	if is_host:
		_on_plant(multiplayer.get_remote_sender_id(), at)


func _on_plant(peer: int, at: Vector2) -> void:
	var p := _player_of(peer)
	if p.is_empty() or p.asleep or p.down or Traps.tied(p) or p.cs != "" or not at.is_finite():
		return
	if Chickens.carrying(p):
		_tell(p, "Your hands are full.")
		return
	Plants.start_plant(self, p, at.round())


func _send_build(kind: String, at: Vector2, to := Vector2.INF) -> void:
	if is_host:
		_on_build(1, kind, at, to)
	else:
		srv_build.rpc_id(1, kind, at, to)


@rpc("any_peer", "call_remote", "reliable")
func srv_build(kind: String, at: Vector2, to: Vector2) -> void:
	if not is_host or not _placeable(kind):
		return
	var p := _player_of(multiplayer.get_remote_sender_id())
	if not p.is_empty() and Craft.discovered(self, p, kind):
		_on_build(multiplayer.get_remote_sender_id(), kind, at, to)


## Can a blueprint of `kind` be put on the ground? Buildings, and every small thing that is not table work.
func _placeable(kind: String) -> bool:
	return Craft.is_build(kind) or Craft.recipe(kind).get("at", "") == "ground"


## Puts a blueprint on the ground. Whoever places it pays the points; anyone can then fill it.
func _on_build(peer: int, kind: String, at: Vector2, to := Vector2.INF) -> void:
	var p := _player_of(peer)
	if p.is_empty() or p.asleep or p.down or Traps.tied(p) or p.cs != "" or not _placeable(kind) or not Building.offered(self, kind) or not at.is_finite():
		return
	if Chickens.carrying(p):
		_tell(p, "Your hands are full.")
		return
	var line: bool = Craft.def(kind).has("line")
	if line and not to.is_finite():
		return
	var from := at.round()
	at = ((at + to) / 2.0).round() if line else snap_build(kind, at)
	var why := Traps.line_error(self, p, from, to.round()) if line else place_error(p, kind, at)
	if why != "":
		_tell(p, why)
		return
	var free := Debug.on(p, "free")
	var paid := 0 if free or Debug.on(p, "ap") else Craft.points(self, kind)
	if paid > int(points.get(p.name, 0)):
		_tell(p, "Not enough points: that costs %d, you have %d. Next refill in %s." % [paid, int(points.get(p.name, 0)), _refill_in()])
		return
	if paid > 0:
		points[p.name] = int(points.get(p.name, 0)) - paid
	var b := {"id": S.next_id, "kind": kind, "pos": at, "owner": p.name, "cost": cost_of(kind).duplicate(), "need": cost_of(kind).duplicate(),
		"parts": [], "paid": paid, "placed": S.time, "done": false, "fuel": 0.0, "out": false}
	# a flat rock close by does for the stone: none goes in and none comes back
	if Craft.recipe(kind).get("keep", "") == "stone" and map.rocks.any(func(r): return r.distance_to(at) <= T.ROCK_AS_STONE):
		b.cost.erase("stone")
		b.need.erase("stone")
	if line:
		b["a"] = from
		b["b"] = to.round()
	S.next_id += 1
	if kind == "grave_marker":
		b["grave"] = Graves.free_mound(self, at).id
	if kind in ["flag", "grave_marker"]:   # its picture has a number of its own
		b["cloth"] = S.next_id
		b["rev"] = 0
		S.next_id += 1
	S.builds.append(b)
	Craft.made(self, p, kind)
	if kind == "leaf_stash":
		p.stash = b.id
	if kind == "chest":
		p["chest"] = b.id
	if not free:
		_tell(p, "Blueprint placed. Now add each part to it.")
	elif Craft.def(kind).has("item"):
		b.need = {}
		Craft.finish(self, p, b)
	elif not (_is_wall(kind) and _someone_in(at)):   # never a wall on top of somebody
		b.need = {}
		_complete(b)


## "2 branches, 1 dry grass"
func need_text(b: Dictionary) -> String:
	var out: Array = []
	var need: Dictionary = b.fit.need if b.has("fit") else b.need
	for k in need:
		var n: int = need[k]
		if n > 0 and k == "stone" and Craft.takes_knife(b.kind):
			out.append("a stone or flint knife")
		elif n > 0:
			var word: String = Building.word(k)
			if n > 1 and not T.GROUPS.has(k):
				word = {"branch": "branches", "palm_leaf": "palm leaves", "shell": "coconut shells", "empty_can": "empty cans"}.get(k, word if k in ["moss", "dry_grass", "fibre", "flint", "resin"] else word + "s")
			out.append("%d %s" % [n, word])
	return ", ".join(out)


## The pictures of an unfinished build that are filled in, back to front.
func build_parts(b: Dictionary) -> Array:
	return Art.part_files(b.kind, b.cost, b.need)


## "stone 1/2 · dry grass 0/1": what is still missing, as put in / wanted.
func missing_text(b: Dictionary) -> String:
	var out: Array = []
	var cost: Dictionary = b.fit.cost if b.has("fit") else b.cost
	var need: Dictionary = b.fit.need if b.has("fit") else b.need
	# the recipe's order, also after a save has re-sorted `need`
	var order: Array = (Building.fit(b.fit.id).parts if b.has("fit") else Craft.parts(self, b.kind)).keys()
	order.append_array(cost.keys().filter(func(k): return not order.has(k)))
	for k in order:
		if need.get(k, 0) > 0:
			var total: int = cost[k]
			out.append("%s %d/%d" % [Building.word(k), total - need[k], total])
	return " · ".join(out)


## The one outline that shows its count: the nearest one you are standing close to.
func count_target(pos: Vector2) -> Dictionary:
	var best := {}
	var bd: float = T.BUILD_COUNT_RANGE
	for b in S.builds:
		var d: float = pos.distance_to(b.pos) + (T.IDLE_BLUEPRINT if b.kind == Roof.KIND else 0.0)
		if (not b.done or b.has("fit")) and d < bd:
			bd = d
			best = b
	return best


## The slot holding a kind of item that passes `wanted`: the selected one first. -1 if none.
func _slot_with(p: Dictionary, wanted: Callable) -> int:
	var order: Array = [_sel(p)] + range(p.slots.size())
	for i in order:
		if i >= 0 and p.slots[i] != null and wanted.call(p.slots[i].type):
			return i
	return -1


func fire_lit(b: Dictionary) -> bool:
	return b.kind == "campfire" and b.done and not b.out


func _fire_has_room(b: Dictionary, secs: float = T.FUEL.branch) -> bool:
	return b.fuel + secs <= T.FIRE_MAX_SECS + 0.001


## What E would do at this blueprint, campfire or wall with what you carry: {act, slot}, or {} for nothing.
## A crafting table has a menu of its own (table_menu.gd).
func build_use(p: Dictionary, b: Dictionary) -> Dictionary:
	return Building.use(self, p, b)


func _use_build(p: Dictionary, b: Dictionary) -> void:
	if b.done and b.kind == Chickens.PEN:
		Chickens.press(self, p, b, false)
		return
	if b.done and b.kind == "sign":
		drawing._on_open(p.peer, "sign", b.id)
		return
	if b.done and b.kind == "grave_marker":
		if Graves.falling(self, b):
			return
		if _held_type(p) == "resin" and not b.get("sealed", false):
			drawing.seal(p, b)
		else:
			Graves.visit(self, b)
			drawing._on_open(p.peer, "flag", b.id)
		return
	if b.done and b.kind == "flag":
		if _held_type(p) == "resin" and not b.get("sealed", false):
			drawing.seal(p, b)
		else:
			drawing._on_open(p.peer, "flag", b.id)
		return
	var use := build_use(p, b)
	if b.done and b.kind == "snare":
		if use.is_empty():
			_tell(p, "The snare is set. Berries make it catch faster.")
		else:
			_start(p, use.act, T.TIME_ADD, {"snare_take": "Taking it out", "snare_set": "Setting the snare", "snare_bait": "Baiting"}[use.act], {"id": b.id})
		return
	if use.is_empty():
		if b.done and b.kind == Stockpile.KIND:
			_tell(p, Stockpile.nothing_text(b))
		elif not b.done:
			_tell(p, "%s needs %s." % [Craft.def(b.kind).label, need_text(b)])
		elif b.kind == "campfire":
			_tell(p, _unlit_text(b) if b.out else "Hold raw food to cook it, or a branch to feed the fire.")
		elif b.kind != "crafting_table":
			_tell(p, "That doesn't go there.")
		return
	if use.act in Gate.PRESSED:
		Gate.press(self, p, b, use)
	elif use.act == "gate_untie":
		_tell(p, "It's tied. Hold E to untie it.")
	elif use.act == "add":
		_start(p, "add", T.TIME_ADD, "Adding", {"id": b.id})
	elif use.act == "repair":
		_start(p, "repair", T.TIME_ADD, "Repairing", {"id": b.id})
	elif Improve.LABELS.has(use.act):
		Improve.start(self, p, b, use)
	elif Stockpile.LABELS.has(use.act):
		_start(p, use.act, T.TIME_ADD, Stockpile.LABELS[use.act], {"id": b.id})
	else:
		Fire.start(self, p, b, use)


## Puts the thing in slot `i` into blueprint `id`, the same as selecting it and pressing E there.
func _add_to(p: Dictionary, id: int, i: int) -> void:
	if i >= p.slots.size() or p.slots[i] == null or p.cs != "" or p.down or p.asleep or Traps.tied(p):
		return
	var b := _find_by_id(S.builds, id)
	if b.is_empty() or b.done and not b.has("fit"):
		return
	if p.pos.distance_to(b.pos) >= T.INTERACT_RANGE:
		_tell(p, "Get closer to the blueprint first.")
		return
	var fitting: bool = Building.need_key(b.fit.need, p.slots[i].type) != "" if b.done else Craft.fits(self, b, p.slots[i].type) != ""
	if not fitting:
		_tell(p, "%s doesn't need %s." % [Building.started_label(b) if b.done else Craft.def(b.kind).label, T.ITEMS[p.slots[i].type].label.to_lower()])
		return
	p.sel = i
	_start(p, "add", T.TIME_ADD, "Adding", {"id": b.id})


## The blueprint under this spot on the island, {} if there is none.
func blueprint_at(at: Vector2) -> Dictionary:
	var best := {}
	var reach := T.WALL_SIZE * 0.8
	for b in S.builds:
		var over := 1 if b.kind == Roof.KIND else 0
		var d: float = at.distance_to(b.pos)
		if (not b.done or b.has("fit")) and d < T.WALL_SIZE * 0.8 and (best.is_empty() or over < int(best.kind == Roof.KIND) or over == int(best.kind == Roof.KIND) and d < reach):
			reach = d
			best = b
	return best


## The button came up with an item on the mouse: a click if it hardly moved, else a drop on what is under it.
func _drop_dragged(at: Vector2, on_island: Vector2) -> void:
	var i := drag_slot
	drag_slot = -1
	var moved := at.distance_to(drag_from) >= T.DRAG_MOVE
	if table_id != 0:
		var b := _find_by_id(S.builds, table_id)
		var me: Dictionary = S.players.get(my_name, {})
		if b.is_empty() or me.is_empty():
			return
		var l := TableMenu.layout(self, b, hud.size, table_pick, me.slots.size())
		if (not moved and l.slots[i].has_point(at)) or (moved and l.board.has_point(at)):
			_put_on_table(b, i)
	elif moved:
		var b := blueprint_at(on_island)
		if not b.is_empty():
			_send_cmd("add_to", b.id * 100 + i)


## A click in a table's menu. `arg` comes from a client: {id, do, slot, recipe, n}.
func _use_table(p: Dictionary, arg: Dictionary) -> void:
	var id = arg.get("id")
	var act := str(arg.get("do", ""))
	if not (id is int and act in TableMenu.ACTS):
		return
	var b := _find_by_id(S.builds, id)
	if b.is_empty() or b.kind != "crafting_table" or not b.done:
		return
	if p.pos.distance_to(b.pos) > T.TABLE_MENU_RANGE:
		_tell(p, "Get closer first.")
		return
	var slot = arg.get("slot", -1)
	var n = arg.get("n", -1)
	var target := {"id": id, "slot": slot if slot is int else -1, "recipe": str(arg.get("recipe", "")), "n": n if n is int else -1}
	if act == "put":
		var why := Craft.put_error(self, p, b, target.slot, target.recipe)
		if why != "":
			_tell(p, why)
			return
	_start(p, act, T.TIME_ADD, {"put": "Putting it on the table", "takeback": "Taking it back", "pickup": "Picking it up"}[act], target)


## What an unlit campfire is still waiting for.
func _unlit_text(b: Dictionary) -> String:
	if b.fuel <= 0.0:
		return "Needs wood to burn."
	return "Light it with a fire bow." if b.get("tinder", false) else "Needs tinder or a lit torch."


## An add or a break that ran its full time. Checked again: things change while you work.
func _finish_build(p: Dictionary, kind: String, b: Dictionary) -> void:
	if b.is_empty():
		_tell(p, "It's gone.")
		return
	if kind == "break":
		_break(p, b)
		return
	if kind == "repair":
		var mend := build_use(p, b)
		if mend.get("act", "") == "repair":
			Damage.repair(self, p, b, mend)
		return
	if kind != "add":
		Craft.table_finish(self, p, b, kind, p.act_target)
		return
	var use := build_use(p, b)
	if use.get("act", "") != "add":   # also: the stockpile it would have come from is empty now
		_tell(p, "Not needed any more." if b.done else "%s needs %s." % [Craft.def(b.kind).label, need_text(b)])
		return
	if b.done:
		Building.add(self, p, b, use)
		return
	var thing := Building.part(self, p, use)
	var item: String = thing.type
	var left := 0
	for k in b.need:
		left += b.need[k]
	if left == 1 and (_is_wall(b.kind) and _someone_in(b.pos) or b.kind == Chickens.PEN and S.players.values().any(func(q): return Chickens.pen_rect(b.pos).grow(T.WALL_BLOCK * 0.5).has_point(q.pos))):
		_tell(p, "Someone is standing there.")
		return
	if left == 1 and Craft.def(b.kind).has("deck"):   # the bridge may have changed since the outline
		var why := Bridge.place_error(self, Craft.def(b.kind).deck, Bridge.cell(b.pos))
		if why != "":
			_tell(p, why)
			return
	if left == 1 and b.kind == Roof.KIND and Roof.finish_error(self, b) != "":
		_tell(p, Roof.finish_error(self, b))
		return
	Craft.adapt(self, b, item)
	if not b.has("parts"):
		b["parts"] = []
	b.parts.append(thing)
	Building.spend(self, p, use)
	Building.take(b.cost, b.need, item)
	if b.owner != p.name:
		Sk.earn(self, p, "building", T.XP_PART)
	if left == 1:
		if Craft.def(b.kind).has("item"):
			Craft.finish(self, p, b)
		else:
			_complete(b)
			Sk.built(self, b)


func _someone_in(at: Vector2) -> bool:
	for q in S.players.values():
		var d: Vector2 = (q.pos - at).abs()
		if d.x < T.WALL_BLOCK and d.y < T.WALL_BLOCK:
			return true
	return false


func _complete(b: Dictionary) -> void:
	b.done = true
	b.erase("parts")   # they are the thing now
	var def: Dictionary = Craft.def(b.kind)
	for o in S.builds.duplicate():   # somebody else's blueprint right under it makes way: nothing of theirs is lost
		if not o.done and o.owner != b.owner and Roof.KIND not in [o.kind, b.kind] and b.pos.distance_to(o.pos) < def.gap * 0.5:
			_call_off(o)
	if def.has("deck"):
		S.builds.erase(b)
		Bridge.lay(self, Bridge.cell(b.pos), def.deck)
		return
	if def.has("line"):
		S.builds.erase(b)
		Traps.string_up(self, b)
		return
	if b.kind == "snare":   # a trap is nobody else's business
		b["armed"] = true
		b["wait"] = 0.0
		for q in S.players.values():
			if q.name == b.owner:
				_tell(q, "Your snare is set.")
		return
	_tell_all("%s's %s is finished." % [b.owner, def.label.to_lower()])
	if b.kind == "campfire":
		b.fuel = b.cost.branch * T.FUEL.branch * Sk.fuel_mult(level(S.players.get(b.owner, {}), "survival"))
		b.out = true   # the wood is laid; lighting it is a job of its own
	elif def.has("stash"):   # from here on it is a stash like any other
		S.builds.erase(b)
		S.stashes.append({"id": b.id, "kind": b.kind, "pos": b.pos, "owner": b.owner, "items": []})
	elif b.kind == Stockpile.KIND:
		b["items"] = []
	elif def.get("wall", false) or b.kind in ["frame", Roof.KIND]:
		_index_walls()
	elif b.kind == Chickens.PEN:
		Chickens.stock(self, b)
		_index_walls()


## Tells the island which squares have a finished wall on them.
func _index_walls() -> void:
	roofs = {}
	wall_cells = {}
	map.walls.clear()
	for b in S.builds:
		if _is_wall(b.kind) and b.done and not Gate.is_open(b):
			map.walls[Vector2i((b.pos / T.WALL_SIZE).floor())] = true
		elif b.kind == Chickens.PEN and b.done:
			for c in Chickens.pen_cells(b.pos):
				map.walls[c] = true
	if bots != null:
		bots.walls_changed()


## What X would break: a campfire or wall within reach, or your own unfinished blueprint.
func break_target(p: Dictionary) -> Dictionary:
	var best := {}
	var bd: float = T.INTERACT_RANGE
	var roof := {}   # only when nothing under it is in reach
	for b in S.builds:
		var may: bool = Craft.def(b.kind).breakable and not Graves.falling(self, b) if b.done else b.owner == p.name
		var d: float = p.pos.distance_to(b.pos)
		if b.kind == Chickens.PEN and b.done:
			d = Chickens.pen_dist(b.pos, p.pos) + T.INTERACT_RANGE - T.PEN_REACH
		if may and b.kind == Roof.KIND:
			if d < T.INTERACT_RANGE and (roof.is_empty() or d < p.pos.distance_to(roof.pos)):
				roof = b
		elif may and d < bd:
			bd = d
			best = b
	if not best.is_empty():
		return best
	for e in S.get("alarms", []):
		if Traps.distance(e, p.pos) < bd:
			bd = Traps.distance(e, p.pos)
			best = {"id": e.id, "kind": e.kind, "pos": e.pos, "done": true}
	if best.is_empty():
		best = roof
	return best if not best.is_empty() else Bridge.target(self, p)


func _break(p: Dictionary, b: Dictionary) -> void:
	if b.has("cell"):
		Bridge.take_up(self, p, b.cell)
		return
	if not _find_by_id(S.alarms, b.id).is_empty():
		var alarm := _find_by_id(S.alarms, b.id)
		if alarm.owner != p.name:
			Sk.earn(self, p, "building", T.XP_BREAK)
		Traps.take_down(self, p, alarm)
		return
	if break_target(p).get("id", -1) != b.id:
		return
	if not b.done:
		_call_off(b)
		return
	if Building.removable(p, b):   # what was started on it comes off first
		Building.call_off(self, b)
		return
	if b.has("fit"):
		Building.call_off(self, b)
	if b.kind == "snare":
		Animals.empty_snare(self, b)
	S.builds.erase(b)
	if b.kind == Chickens.PEN:
		Chickens.broken(self, b)
	for k in Damage.back(b, Building.on(self) and b.owner == p.name):
		_drop_at(b.pos, _new_item(k))
	for it in b.get("on", []) + b.get("ready", []) + b.get("items", []) + Improve.contents(self, b):   # what was lying on a table or a stockpile
		_drop_at(b.pos, it)
	_index_walls()
	if b.owner != p.name:
		Sk.earn(self, p, "building", T.XP_BREAK)
	if not _snipped(p, b):
		_tell_near(p, "%s broke a %s." % [p.name, Craft.label(b.kind).to_lower()])


## A blueprint goes away: what was put in drops there, and whoever placed it gets their points back.
func _call_off(b: Dictionary) -> void:
	S.builds.erase(b)
	var dropped := {}
	for it in b.get("parts", []):   # the very things that went in, as old as they were
		_drop_at(b.pos, it)
		dropped[it.type] = dropped.get(it.type, 0) + 1
	for k in b.need:   # a blueprint from a save that only counted them
		for n in b.cost[k] - b.need[k] - dropped.get(k, 0):
			_drop_at(b.pos, _new_item(k))
	var back := int(b.get("paid", 0))
	if back <= 0 or not points.has(b.owner):
		return
	points[b.owner] += back
	for q in S.players.values():
		if q.name == b.owner:
			_tell(q, "%s blueprint removed: %d point%s back." % [Craft.label(b.kind), back, "" if back == 1 else "s"])


## Snips take a snare or an alarm down quickly and without a sound.
func _snipped(p: Dictionary, b: Dictionary) -> bool:
	return _held_type(p) == "snips" and (b.kind == "snare" or Craft.def(b.kind).has("line"))


## Breaking is loud: a crack everyone around sees, and a warning when it starts.
func _break_noise(p: Dictionary, dt: float) -> bool:
	var b := _break_subject(p.act_target)
	if b.is_empty() or not b.done or _snipped(p, b) or Building.removable(p, b):
		return true
	if b.has("cell") and Bridge.stood_on(self, b.cell):   # never under somebody's feet
		p.act = ""
		_tell(p, "Someone is standing on it.")
		return false
	if int(p.act_t / T.BREAK_NOISE_EVERY) != int((p.act_t - dt) / T.BREAK_NOISE_EVERY) or p.act_t == 0.0:
		_fx("crack", b.pos)
		noise("bridge" if b.has("cell") else "break", b.pos, p)
	return true


## What a running break is working on: a build, an alarm or a laid square.
func _break_subject(t: Dictionary) -> Dictionary:
	if t.has("cell"):
		var kind: int = deck.get(t.cell, 0)
		return {} if kind == 0 else {"id": -1, "cell": t.cell, "kind": Bridge.build_name(kind), "pos": Bridge.centre(t.cell), "done": true}
	var b := _find_by_id(S.builds, t.id)
	return b if not b.is_empty() else _find_by_id(S.alarms, t.id).merged({"done": true}) if not _find_by_id(S.alarms, t.id).is_empty() else {}


## Campfires burn their wood in real seconds (fire.gd).
func _burn(secs: float) -> void:
	Fire.burn(self, secs)


func _wreck_left() -> int:
	var n := 0
	for k in S.wreck:
		n += S.wreck[k]
	return n


func _finish(p: Dictionary) -> void:
	var kind: String = p.act
	var t: Dictionary = p.act_target
	p.act = ""
	if not _can_pay(p, kind):
		return
	var slot := _free_slot(p)
	if Chickens.ACTS.has(kind):
		Chickens.finish(self, p, kind, t)
		return
	match kind:
		"gather":
			var there := spots_near(t.pos, 1.0).filter(func(s): return s.key == t.key and s.ready)
			if there.is_empty() or slot < 0:
				_tell(p, "Someone got there first." if there.is_empty() else "Your hands are full.")
				return
			_knife_job(p, t)
			p.slots[slot] = _new_item(t.item)
			S.picked[t.key] = S.time
			Sk.luck_drop(self, p, t.item)
			Sk.earn(self, p, "foraging", T.XP_MATERIAL)
			if t.item == "clay" and _held_type(p) == "digging_stick" and _free_slot(p) >= 0:
				p.slots[_free_slot(p)] = _new_item("clay")
			if t.item in ["dry_grass", "moss"]:
				Plants.seed_chance(self, p)
		"dig":
			Holes.dig(self, p)
			noise("dig", p.pos, p)
		"bury": Graves.bury(self, p, t.id)
		"hole_take": Holes.take(self, p, t.id)
		"hole_store": Holes.store(self, p, t.id, t.slot)
		"hole_close":
			var h := Holes.by_id(self, t.id)
			if not h.is_empty() and h.open and p.pos.distance_to(h.pos) < T.INTERACT_RANGE:
				Holes.close(self, h)
		"add", "repair", "put", "takeback", "pickup":
			_finish_build(p, kind, _find_by_id(S.builds, t.id))
		"lamp_fill", "lamp_light", "bell_muffle", "shelf_put", "shelf_take":
			Improve.finish(self, p, _find_by_id(S.builds, t.id), kind)
		"pile_put", "pile_take":
			var pile := _find_by_id(S.builds, t.id)
			if not pile.is_empty():
				Stockpile.finish(self, p, pile, kind)
		"break":
			_finish_build(p, kind, _break_subject(t))
		"gate_untie", "gate_show":
			Gate.finish(self, p, kind)
		"reset", "muffle":
			if not Traps.finish(self, p, kind, t.id):
				return
		"catch":
			if not Animals.finish_catch(self, p, t.id):
				return
		"lizard_catch":
			if not Lizards.finish(self, p, t.id):
				return
		"snare_take", "snare_set", "snare_bait":
			if not Animals.finish_snare(self, p, kind, t.id):
				return
		"crab_feed", "crab_drink":
			if not Animals.finish_feed(self, p, kind, t.id):
				return
		"tie", "cut":
			var q: Dictionary = S.players.get(t.name, {})
			if q.is_empty() or p.pos.distance_to(q.pos) > T.INTERACT_RANGE * 1.5:
				_tell(p, "Too late: %s is gone." % t.name)
				return
			if kind == "tie":
				Traps.tie(self, p, q, t.slot)
			elif Traps.tied(q):
				Traps.release(self, q, p.name)
				_tell(p, "You cut %s loose." % q.name)
				_knife_job(p, t)
		"cook", "feed", "tinder", "ignite", "torch", "burn", "douse", "clay", "resin", "charcoal", "dip":
			if not Fire.finish(self, p, kind, t.id):
				return
		"light_grass":
			if _held_type(p) != "torch_lit":
				return
			light_grass(t.key)
		"torch_plane":
			if _held_type(p) != "torch" or not Fire.plane_smoulders(self):
				return
			Fire.light_torch(self, p, _sel(p))
		"fill":
			var key := water_key(t.id)
			if _held_type(p) != "shell" or stock_left(key) <= 0:
				_tell(p, "Nothing to fill it with." if _held_type(p) == "shell" else "Keep the shell selected.")
				return
			var sips := mini(int(T.TOOLS.shell_water.uses), stock_left(key))
			_take_stock(key, sips)
			p.slots[_sel(p)] = _new_item("shell_water")
			p.slots[_sel(p)].uses = sips
		"ground":
			var g := _find_by_id(S.ground, t.id)
			if g.is_empty() or slot < 0:
				_tell(p, "Someone got there first.")
				return
			p.slots[slot] = g.item
			S.ground.erase(g)
		"palm":
			if coconuts(t.key) <= 0 or slot < 0:
				_tell(p, "Someone got there first.")
				return
			take_coconut(t.key)
			p.slots[slot] = Sk.picked(p, _new_item("coconut"))
			Sk.earn(self, p, "foraging", T.XP_FRUIT)
			_tell(p, "Got a coconut!")
		"berries":
			if berries_on(t.key) <= 0 or slot < 0 or bush_hidden(t.pos):
				_tell(p, "Someone got there first.")
				return
			take_coconut(t.key)
			p.slots[slot] = Sk.picked(p, _new_item("berries"))
			Sk.earn(self, p, "foraging", T.XP_FRUIT)
			_tell(p, "Got a handful of berries!")
			Plants.seed_chance(self, p)
		"wash_search":
			Washup.finish_search(self, p, t)
		"wash_pull":
			Washup.finish_pull(self, p, t)
		"wreck":
			var kinds := []
			for k in S.wreck:
				for n in S.wreck[k]:
					kinds.append(k)
			if kinds.is_empty() or slot < 0:
				_tell(p, "Nothing left in there.")
				return
			var k: String = kinds.pick_random()
			S.wreck[k] -= 1
			p.slots[slot] = _new_item(k)
			_tell(p, "Found: %s! (%d things left in the wreck)" % [T.ITEMS[k].label, _wreck_left()])
			Sk.earn(self, p, "foraging", T.XP_WRECK)
		"fish":
			if not _fishes(_tool(p)):
				_tell(p, "Keep the rod or spear selected while you fish.")
				return
			if slot < 0:
				_tell(p, "Your hands are full.")
				return
			var key: String = map.thing("fish", t.id).key
			if stock_left(key) <= 0:
				_tell(p, "Someone fished it out before you.")
				return
			_land_fish(p, slot, key)
			_wear(p)
		"give":
			var q: Dictionary = S.players.get(t.to, {})
			var it = p.slots[t.slot]
			if it == null:
				return
			if q.is_empty() or q.asleep or p.pos.distance_to(q.pos) > T.GIVE_RANGE * 1.5:
				_tell(p, "%s walked away." % t.to)
				return
			var qs := _free_slot(q)
			if qs < 0:
				_tell(p, "%s's hands are full." % q.name)
				return
			q.slots[qs] = it
			p.slots[t.slot] = null
			_emptied(p, t.slot)
			_tell(p, "You gave %s %s." % [q.name, _a(it.type)])
			_tell(q, "%s gave you %s." % [p.name, _a(it.type)])
			if bots != null:
				bots.event("given", p.name, q.name)
			print("[mi] give %s -> %s %s" % [p.name, q.name, it.type])
		"bag":
			var bag: String = map.thing("bag", t.id).name
			if S.bags.has(bag) or slot < 0:
				_tell(p, "Someone got there first." if slot >= 0 else "Your hands are full.")
				return
			S.bags[bag] = true
			p.slots[slot] = _new_item(T.SECTOR_BAGS[bag])
			_tell(p, "Found: %s!" % T.ITEMS[T.SECTOR_BAGS[bag]].label)
			Sk.earn(self, p, "foraging", T.XP_WRECK)
		"seawater":
			p.hp = maxf(1.0, p.hp - T.SALT_HURT)
			p["salt"] = T.SALT_HOURS * T.DAY / 24.0
			_tell(p, "Salt. That was a bad idea.")
		"water":
			var key := water_key(t.id)
			if stock_left(key) <= 0:
				_tell(p, "It ran dry.")
				return
			_take_stock(key)
			p.thirst = minf(100.0, p.thirst + T.SPRING_SIP)
		"take":
			var st := _find_by_id(S.stashes, t.id)
			if st.is_empty() or st.items.is_empty() or slot < 0:
				_tell(p, "Nothing to take.")
				return
			var at := 0
			if t.has("item"):
				at = -1
				for n in st.items.size():
					if is_same(st.items[n], t.item):
						at = n
				if at < 0:
					_tell(p, "Someone got there first.")
					return
			var taken: Dictionary = st.items[at]
			if is_same(Animals.thief(self, p, st), taken):   # the guard itself: it pinches and is gone
				return
			for n in st.items.size():
				if is_same(st.items[n], taken):
					st.items.remove_at(n)
					break
			Animals.unstored(self, taken)
			p.slots[slot] = taken
			Sk.stole(self, p, st.owner)
		"store":
			var st := _find_by_id(S.stashes, t.id)
			var i: int = t.slot
			if st.is_empty() or p.slots[i] == null or st.items.size() >= stash_slots(st):
				return
			st.items.append(p.slots[i])
			if Animals.guard_of(st).is_empty():
				Animals.stored(p, st.items[-1])
			p.slots[i] = null
			_emptied(p, i)
		"wear":
			if is_same(p.slots[t.slot], t.item):
				var old: String = p.get("band", "")
				p["band"] = t.item.get("color", "white")
				p.slots[t.slot] = null
				if old != "":   # the one you take off stays in your hand
					p.slots[t.slot] = _new_item("head_band")
					p.slots[t.slot]["color"] = old
				else:
					_emptied(p, t.slot)
		"eat":
			if t.has("item") and not is_same(p.slots[t.slot], t.item):
				return   # it left your hand mid-meal: whatever is in that slot now is not your food
			var had: bool = _usable(p.slots[t.slot])   # robbed mid-bite, there is nothing left to stand up on
			Fire.consume(self, p, t.slot)
			if had and starving(p):
				_stand(p)
		"plant", "water_plant", "pick_plant", "pull", "uproot":
			if not Plants.finish(self, p, kind, t):
				return
		"rob", "revive", "finish":
			_finish_downed(p, kind, t, slot)
	if ap_cost(kind) > 0 and not Debug.on(p, "ap"):   # reached only if it happened: an interrupted or failed action costs nothing
		points[p.name] = int(points.get(p.name, 0)) - ap_cost(kind)


## A job the knife halved (picking, cutting loose) wears it, if it is still in that slot.
func _knife_job(p: Dictionary, t: Dictionary) -> void:
	var i: int = t.get("knife", -1)
	if i >= 0 and i < p.slots.size() and p.slots[i] != null and p.slots[i].type == "flint_knife":
		_wear_slot(p, i)


## One cast that ran its full time: a fish, or nothing.
func _land_fish(p: Dictionary, slot: int, key: String) -> void:
	var lv := level(p, "fishing")
	var chance := T.SPEAR_FISH_CHANCE if _held_type(p) == "flint_spear" else T.FISH_CHANCE
	var rod = null if _sel(p) < 0 else p.slots[_sel(p)]
	if rod != null and int(rod.get("lure", 0)) > 0:   # a tied-on feather, for its next casts
		chance = T.LURE_CHANCE
		rod.lure -= 1
		if rod.lure <= 0:
			rod.erase("lure")
			_tell(p, "The feather came off your rod.")
	if randf() >= Sk.catch_chance(chance, lv):
		_tell(p, "Nothing bit. Cast again.")
		Sk.earn(self, p, "fishing", T.XP_EMPTY_CAST)
		return
	var it := _new_item("fish")
	_take_stock(key)
	if Sk.fish_keep(lv) != 1.0:
		it["keep"] = Sk.fish_keep(lv)
	p.slots[slot] = it
	_tell(p, "Caught a fish!")
	Sk.earn(self, p, "fishing", T.XP_CATCH)
	print("[mi] fish %s (Fishing %d)" % [p.name, lv])


# =====================================================================
#  Host: combat (strike / guard / step). The server decides every hit.
#  Per survivor: cs = "" | "wind" | "recover" | "guard" | "step" | "stagger"
# =====================================================================

func _combat_defaults() -> Dictionary:
	return {
		"cs": "", "cs_t": 0.0, "cs_len": 0.0, "heavy": false,
		"want_strike": false, "heavy_hold": T.HEAVY_HOLD, "want_guard": false, "guard_t": 0.0, "guard_cd": 0.0, "charge": -1.0,
		"shift": false, "run": false, "winded": false, "dash": false, "ease": 0.0, "carry": -1.0,
		"stam": stam_max({}), "stam_wait": 0.0, "aim": Vector2(1, 0), "step_dir": Vector2.ZERO,
		"buf": "", "buf_t": 0.0,
		"sel": 0, "swing_item": "",
		"down": false, "down_t": 0.0, "down_by": "", "downs": 0, "bleed": T.BLEED_OUT[0], "calm_t": 0.0,
		"down_cause": "", "starve_downs": 0, "starve_at": 0.0, "hand": 0.0,   # "starving", its own count, and the raised hand
		"want_aim": Vector2.ZERO,
	}


## Fills in any combat fields a survivor (new, or from an older save) doesn't have yet.
func _combat_init(p: Dictionary) -> void:
	var d := _combat_defaults()
	for k in d:
		if not p.has(k):
			p[k] = d[k]


## The weapon you'd fight with: the selected item if it is one, else your fists.
func _weapon(p: Dictionary) -> Dictionary:
	return T.WEAPONS.get(_fight_item(p), T.FIST)


## 1.0 when well fed and watered, down to 0 when starving or parched.
func _need_factor(p: Dictionary) -> float:
	return clampf(minf(p.hunger, p.thirst) / T.STAM_NEED_FULL, 0.0, 1.0)


func _stam_cap(p: Dictionary) -> float:
	return stam_max(p) * lerpf(T.STAM_HUNGRY_FLOOR, 1.0, _need_factor(p))


## How much of the front the shield covers, in degrees.
func guard_arc(p: Dictionary) -> float:
	return Sk.guard_arc(T.GUARD_ARC, level(p, "defence"))


## How fast you can turn while guarding, in degrees a second.
func guard_turn(p: Dictionary) -> float:
	return Sk.guard_turn(T.GUARD_TURN, level(p, "defence"))


## Stamina a strike or the charge into a heavy takes from this survivor.
func _swing_cost(p: Dictionary, base: float) -> float:
	return Sk.strike_cost(base, level(p, "fighting"))


## Seconds this survivor has to be saved, now that they are down.
func bleed_time(p: Dictionary) -> float:
	return float(p.get("bleed", T.BLEED_OUT[0]))


## Where the player points. A raised shield and a weapon mid-swing follow it at their own speed (_tick_combat);
## anything else at once. The server turns them, so a quick mouse or a good ping buys nothing.
func _set_aim(p: Dictionary, aim: Vector2) -> void:
	p["want_aim"] = aim
	if not p.get("cs", "") in ["guard", "wind", "recover"] and not charging(p):
		p.aim = aim


## Slopes and banks: walking and sprinting are slower, up and down alike. Step and knockback keep their speed.
func _slope_mult(p: Dictionary) -> float:
	return T.SLOPE_PACE if map.hills != null and map.hills.is_slow(p.pos) else 1.0


func _move_mult(p: Dictionary) -> float:
	match p.cs:
		"guard": return T.MOVE_GUARD
		"wind", "throw": return T.MOVE_WIND
		"recover": return T.MOVE_RECOVER
		"stagger": return T.MOVE_STAGGER
	return T.DRAG_SPEED if p.get("drag", 0) != 0 else 1.0


## Stamina a second a sprint costs, and the size of the full bar (hunger and thirst shrink it, _stam_cap).
func sprint_cost(_p: Dictionary) -> float:
	return T.SPRINT_COST


## The full stamina bar of this survivor.
func stam_max(p: Dictionary) -> float:
	return float(p["stam_max"]) if p.has("stam_max") else Sk.stam_max(level(p, "survival"))


## The speed of a sprint dash: a step's, but always clearly over the sprint.
func dash_speed(p: Dictionary) -> float:
	return maxf(T.STEP_DIST / T.STEP_TIME, T.MOVE_SPEED * T.SPRINT_MULT * T.SPRINT_DASH_MULT) * Debug.walk_mult(p)


## How fast this survivor walks this tick, as a multiple of walking speed. Decides p.run (sprinting, which
## noise, animals and the picture read) and pays for the `dt` seconds of it.
func _pace(p: Dictionary, walking: bool, dt: float) -> float:
	if p.stam <= 0.0:
		p.winded = true
	elif p.stam >= T.SPRINT_RESTART:
		p.winded = false
	var out: bool = p.dash and p.cs == "recover"   # coming out of a sprint dash: nothing slows you down
	p.run = p.dash and p.cs == "step"
	p.ease = maxf(0.0, p.ease - dt)
	var mult := 1.0 if out else _move_mult(p)
	var held: bool = p.shift and walking and (p.cs == "" or out) and not p.down and not Traps.tied(p) \
		and p.act != "fish" and not p.get("sneaking", false) and not p.get("swim", false)
	if not held:
		return mult
	if p.stam > 0.0 and not p.winded:
		p.run = true
		p.stam -= sprint_cost(p) * dt
		p.stam_wait = T.STAM_REGEN_DELAY
		if p.stam <= 0.001:
			p.stam = 0.0
			p.winded = true
			if out:
				p.ease = T.SPRINT_EASE
		return T.SPRINT_MULT
	if p.ease > 0.0:
		return lerpf(1.0, T.SPRINT_MULT, p.ease / T.SPRINT_EASE)
	return mult


## A step by a survivor: stopped by the island, unless "walk through walls" is on.
func _move(p: Dictionary, delta: Vector2) -> void:
	if p.get("bot", false) and not map.swimming(p.pos) and map.swimming(p.pos + delta):
		return
	p.pos = (p.pos + delta).clamp(map.bounds.position, map.bounds.end) if Debug.on(p, "noclip") else map.move(p.pos, delta, true)


func _enter(p: Dictionary, state: String, secs: float) -> void:
	p.cs = state
	p.cs_t = 0.0
	p.cs_len = secs
	if state != "recover":
		p.dash = false
	if not state in ["step", "wind"]:
		p.charge = -1.0
	if not state in ["guard", "recover"] and float(p.get("charge", -1.0)) < 0.0:
		_face_wanted(p)


## Turns the aim toward where the player points, no faster than `speed` degrees a second.
func _turn(p: Dictionary, speed: float, dt: float) -> void:
	if p.get("want_aim", Vector2.ZERO) != Vector2.ZERO:
		var most := deg_to_rad(speed) * dt
		p.aim = p.aim.rotated(clampf(p.aim.angle_to(p.want_aim), -most, most))


## Out of a guard you face where you point again.
func _face_wanted(p: Dictionary) -> void:
	if p.get("want_aim", Vector2.ZERO) != Vector2.ZERO:
		p.aim = p.want_aim


func _spend(p: Dictionary, amount: float) -> void:
	p.stam = maxf(0.0, p.stam - amount)
	p.stam_wait = T.STAM_REGEN_DELAY


func _fx(kind: String, pos: Vector2, n := 0) -> void:
	S.fx.append({"id": S.next_id, "kind": kind, "pos": pos, "n": n, "ttl": T.FX_TTL})
	S.next_id += 1
	if kind in T.LOCAL_FX:
		sounds.show_fx(S.fx[-1])
	if bots != null:
		bots.noise(kind, pos)


## Somebody, or something, made a sound here. Those who can hear it see it.
func noise(kind: String, pos: Vector2, maker := {}, skip: Array = []) -> void:
	sounds.make(kind, pos, maker, skip)


func _tick_combat(p: Dictionary, dt: float) -> void:
	p.carry = -1.0
	p.guard_t += dt
	p.guard_cd = maxf(0.0, p.guard_cd - dt)
	p.buf_t -= dt
	if p.buf_t <= 0.0:
		p.buf = ""
	# stamina: capped by hunger and thirst, refills when you are not guarding or winding up
	p.stam_wait = maxf(0.0, p.stam_wait - dt)
	p.stam = minf(p.stam, _stam_cap(p))
	if p.stam_wait <= 0.0 and p.cs != "guard" and p.cs != "wind":
		p.stam = minf(_stam_cap(p), p.stam + T.STAM_REGEN * lerpf(0.5, 1.0, _need_factor(p)) * dt)
	if p.down or Traps.tied(p):
		return
	match p.cs:
		"wind":
			p.cs_t += dt
			_turn(p, T.STRIKE_TURN, dt)
			var w := _weapon(p)
			if not p.heavy:
				if p.want_strike and p.cs_t >= p.get("heavy_hold", T.HEAVY_HOLD) and p.stam >= _swing_cost(p, T.HEAVY_EXTRA):
					_spend(p, _swing_cost(p, T.HEAVY_EXTRA))   # held long enough: it charges into a heavy
					p.heavy = true
					p.cs_len = T.HEAVY_MAX_HOLD + T.HEAVY_RELEASE_WIND
					_fx("charge", p.pos)
				elif p.cs_t >= w.wind and (not p.want_strike or p.cs_t >= p.get("heavy_hold", T.HEAVY_HOLD)):
					_resolve_strike(p)   # a tap, or a hold that is too tired to go heavy
			else:
				if not p.want_strike and p.cs_len > p.cs_t + T.HEAVY_RELEASE_WIND:
					p.cs_len = p.cs_t + T.HEAVY_RELEASE_WIND   # let go: swing shortly
				if p.cs_t >= p.cs_len:
					_resolve_strike(p)
		"throw":
			p.cs_t += dt
			if p.cs_t >= p.cs_len:
				Shots.release(self, p)
		"recover", "stagger":
			p.cs_t += dt
			if p.cs == "recover":
				_turn(p, T.STRIKE_TURN, dt)
			if p.cs_t >= p.cs_len:
				p.cs = ""
				p.dash = false
				_face_wanted(p)
		"step":
			if p.dash:
				_tick_dash(p, dt)
			else:
				p.cs_t += dt
				_move(p, p.step_dir * (T.STEP_DIST / T.STEP_TIME) * map.wade_mult(p.pos) * dt)
				if charging(p):
					_turn(p, T.STRIKE_TURN, dt)
				if p.cs_t >= p.cs_len:
					if charging(p):
						_resume_charge(p)
					else:
						_enter(p, "recover", T.STEP_RECOVER)
		"guard":
			if not p.want_guard:
				_lower_guard(p)
			else:
				_turn(p, guard_turn(p), dt)
	if p.cs == "":
		if p.buf == "strike":
			p.buf = ""
			_begin_strike(p)
		elif p.buf == "step":
			p.buf = ""
			_begin_step(p)
			if p.dash:   # out of one dash into the next: not a tick stands still
				_tick_dash(p, dt)
		elif p.want_guard and p.guard_cd <= 0.0:
			_raise_guard(p)


## A step out of a sprint. The tick it ends is split: dash first, the rest walked (p.carry).
func _tick_dash(p: Dictionary, dt: float) -> void:
	var left := clampf(p.cs_len - p.cs_t, 0.0, dt)
	p.cs_t += dt
	_move(p, p.step_dir * dash_speed(p) * left * (_slope_mult(p) if p.dash else 1.0) * map.wade_mult(p.pos))
	if p.cs_t >= p.cs_len - 0.0001:
		_enter(p, "recover", T.STEP_RECOVER)
		p.carry = dt - left
		if p.stam <= 0.0:
			p.ease = T.SPRINT_EASE


func _raise_guard(p: Dictionary) -> void:
	Sk.break_sneak(p)
	p.act = ""
	_enter(p, "guard", 0.0)
	p.guard_t = 0.0


func _lower_guard(p: Dictionary) -> void:
	p.cs = ""
	p.guard_cd = Sk.guard_relower(T.GUARD_RELOWER, level(p, "defence"))
	_face_wanted(p)


## A dash taken out of a wind-up: the attack is still charging under it.
func charging(p: Dictionary) -> bool:
	return p.get("cs", "") == "step" and float(p.get("charge", -1.0)) >= 0.0


## The dash is over: back to the wind-up, with the time spent dashing counted toward the charge.
func _resume_charge(p: Dictionary) -> void:
	var charged: float = p.charge + p.cs_len
	_enter(p, "wind", T.WEAPONS.get(p.swing_item, T.FIST).wind)
	p.cs_t = charged
	p.charge = -1.0


## Right click: an attack that has not landed yet is dropped for the shield. The stamina it took stays spent.
func _cancel_attack(p: Dictionary) -> void:
	if p.cs in ["wind", "throw"]:
		p.cs = ""
		_face_wanted(p)
	elif charging(p):
		p.charge = -1.0   # the dash finishes, then the shield comes up
	else:
		return
	p.heavy = false
	p.want_strike = false
	p.buf = ""


func _press_strike(p: Dictionary) -> void:
	p.want_strike = true
	if charging(p):
		return   # holding again: the same attack goes on
	if p.cs != "" and p.cs != "guard":
		p.buf = "strike"
		p.buf_t = T.INPUT_BUFFER
		return
	_begin_strike(p)


func _begin_strike(p: Dictionary) -> void:
	var cost := _swing_cost(p, T.WEAPONS.get(_held_type(p), T.FIST).get("cost", T.STRIKE_COST))
	if p.stam < cost:
		_tell(p, "Out of breath! Wait a moment.")
		return
	Sk.break_sneak(p)
	_spend(p, cost)
	p.act = ""
	p.heavy = false
	p.swing_item = _held_type(p)   # changing slot mid-swing only counts from the next one
	p.charge = -1.0
	p.heavy_hold = Sk.heavy_hold(level(p, "fighting"))   # kept on the survivor, so every screen draws their own time
	_enter(p, "wind", T.WEAPONS.get(p.swing_item, T.FIST).wind)


func _press_step(p: Dictionary) -> void:
	if p.cs != "" and p.cs != "guard" and not (p.cs == "wind" and not p.heavy):
		p.buf = "step"
		p.buf_t = T.INPUT_BUFFER
		return
	_begin_step(p)


func _begin_step(p: Dictionary) -> void:
	if p.stam < T.STEP_COST:
		_tell(p, "Out of breath! Wait a moment.")
		return
	Sk.break_sneak(p)
	_spend(p, T.STEP_COST)
	p.act = ""
	p.step_dir = p.input.normalized() if p.input.length() > 0.1 else -p.aim
	p.charge = p.cs_t if p.cs == "wind" else -1.0   # a dash mid-charge keeps the attack
	var sprinting: bool = p.run and p.charge < 0.0
	_enter(p, "step", T.STEP_TIME)
	p.dash = sprinting
	Chickens.dashed(self, p)


func _resolve_strike(p: Dictionary) -> void:
	var w := _weapon(p)
	var heavy: bool = p.heavy
	var reach: float = w.reach
	var range_: Array = w.heavy if heavy else w.quick
	var melee := level(p, "melee")
	_enter(p, "recover", Sk.recover_time(w.recover * (T.HEAVY_RECOVER_MULT if heavy else 1.0), melee))
	p.guard_cd = maxf(p.guard_cd, p.cs_len + T.STRIKE_GUARD_DELAY)   # no parry the instant you have swung
	p.swing = 0.2
	var aim: Vector2 = p.aim
	var any := false
	for q in S.players.values():
		if q.name == p.name or q.asleep or q.down or Traps.tied(q):
			continue
		var v: Vector2 = q.pos - p.pos
		var d := v.length()
		if d > reach:
			continue
		if d > 8.0 and absf(aim.angle_to(v)) > deg_to_rad(w.arc) * 0.5:
			continue
		any = true
		p["fought"] = T.FOUGHT_SECS
		q["fought"] = T.FOUGHT_SECS
		p.calm_t = 0.0
		q.calm_t = 0.0
		_land(p, q, Sk.roll_up(float(randi_range(range_[0], range_[1])), float(range_[1]), melee), heavy)
	if Animals.strike(self, p, reach, w.arc):
		any = true
	var chopped: bool = _is_axe(p.swing_item) and Felling.strike(self, p, any)
	if _is_axe(p.swing_item) and not chopped and not any:
		Plants.swung_at_palm(self, p, reach)
	var mined: bool = T.TOOLS.get(p.swing_item, {}).has("mine") and Mining.strike(self, p, any)
	var cracked: bool = p.swing_item == "stone" and not any and _crack_coconut(p, reach, w.arc)
	if not any and not chopped and not mined and not cracked:
		_fx("miss", p.pos + aim * reach * 0.8)


## A stone in the hand breaks the coconut on the ground in front of you into two halves, and an empty shell
## into husk. Nothing else opens them by hitting.
func _crack_coconut(p: Dictionary, reach: float, arc: float) -> bool:
	var best := {}
	var bd := reach
	for g in S.ground:
		if g.item.type not in ["coconut", "shell"]:
			continue
		var v: Vector2 = g.pos - p.pos
		var d := v.length()
		if d <= bd and (d <= T.AT_FEET or absf(p.aim.angle_to(v)) <= deg_to_rad(arc) * 0.5):
			bd = d
			best = g
	if best.is_empty():
		return false
	S.ground.erase(best)
	var side: Vector2 = p.aim.orthogonal() * 9.0
	for piece in ([["husk", Vector2.ZERO]] if best.item.type == "shell" else [["half_coconut", -side], ["half_coconut", side]]):
		var it := _new_item(piece[0])
		if piece[0] == "half_coconut":
			it.born = best.item.born   # cracking a coconut doesn't make it keep longer
		var at: Vector2 = best.pos + piece[1]
		_drop_at(at if map.walkable(at) else best.pos, it)
	_fx("crack", best.pos)
	noise("crack", best.pos)
	return true


## One strike reaching one target. guard beats strike, heavy beats guard, step beats heavy.
## `flight` = the way a thrown thing was going when it reached them; then it is not `a` in front of them.
func _land(a: Dictionary, t: Dictionary, dmg: float, heavy: bool, flight := Vector2.ZERO) -> void:
	if Debug.on(t, "god"):
		_fx("immune", t.pos)
		return
	var thrown := flight != Vector2.ZERO
	var to_a: Vector2 = a.pos - t.pos
	var dir: Vector2 = -flight if thrown else (to_a.normalized() if to_a.length() > 1.0 else -a.aim)
	var push := T.THROW_KNOCK if thrown else 1.0
	var spot: Vector2 = t.pos
	if t.cs == "step" and t.cs_t < T.STEP_IFRAMES:
		_fx("dodge", spot)
		return
	Sk.break_sneak(t)
	noise("fight", spot, a, [t.name])   # the two in it need no telling
	var facing: float = t.aim.dot(dir)
	if t.cs == "guard" and absf(t.aim.angle_to(dir)) <= deg_to_rad(guard_arc(t)) * 0.5:
		if t.guard_t <= T.PARRY_WINDOW:   # a guard raised just in time stops a heavy too
			if not thrown:
				_enter(a, "stagger", T.PARRY_STAGGER)   # parry: the attacker is staggered
				a.want_strike = false
				a.buf = ""
			t.stam = minf(_stam_cap(t), t.stam + T.PARRY_REFUND)
			_fx("parry", spot)
			_tell(t, "Parry!" if thrown else "Parry! %s is staggered." % a.name)
			_tell(a, "%s parried you." % t.name)
			Sk.earn(self, t, "defence", T.XP_PARRY, a.name)
			return
		var cost: float = Sk.block_cost(T.BLOCK_COST, level(t, "defence"))
		if not heavy and t.stam > cost:
			_spend(t, cost)
			t.pos = map.move(t.pos, -dir * T.BLOCK_PUSH * push, true)
			_fx("block", spot)
			Sk.earn(self, t, "defence", T.XP_BLOCK, a.name)
			return
		# a heavy strike, or a guard with no stamina left, breaks the guard
		_spend(t, T.GUARD_BREAK_STAM)
		_enter(t, "stagger", T.GUARD_BREAK_STAGGER)
		t.want_strike = false
		t.buf = ""
		_fx("guardbreak", spot)
		_tell(t, "%s broke your guard!" % a.name)
		return
	var behind: bool = facing < T.BACK_DOT
	var back: float = T.BACK_MULT if thrown else float(_weapon(a).get("back", T.BACK_MULT))
	var amount: float = dmg * (back if behind else 1.0)
	t.hp -= amount
	t.hurt = T.HURT_FLASH
	drawing.interrupt(t, a.name)
	t.pos = map.move(t.pos, -dir * T.KNOCKBACK * push * (T.HEAVY_KNOCK_MULT if heavy else 1.0), true)
	if t.act != "":
		_tell(t, "%s hit you! Your %s was interrupted." % [a.name, String(t.act_label).to_lower()])
		t.act = ""
	if t.cs in ["wind", "guard", "throw"] or charging(t):   # a hit interrupts a wind-up (and punishes a guard that faced away)
		_enter(t, "stagger", T.HEAVY_HIT_STUN if heavy else T.HIT_STUN)
		t.want_strike = false
		t.buf = ""
	_fx("back" if behind else ("heavy" if heavy else "hit"), spot, int(round(amount)))
	if bots != null:
		bots.event("hit", a.name, t.name)
	Sk.hit(self, a, t, "ranged" if thrown else "melee", heavy)
	if t.hp <= 0.0:
		_down(t, a)


## 0 HP in a fight: downed, not dead. Anyone can rob, revive or finish them off; they bleed out if nobody does.
func _down(t: Dictionary, a: Dictionary) -> void:
	var by: String = a.get("name", "")   # nobody: burned by a fire
	_knock(t, by)
	t.down_cause = ""
	t.bleed = T.BLEED_OUT[mini(t.downs, T.BLEED_OUT.size() - 1)]
	t.downs += 1
	t.calm_t = 0.0
	_fx("down", t.pos)
	_tell(t, "You're down! Bleeding out in %d s unless someone helps you." % int(bleed_time(t)))
	if by == "":
		_tell_near(t, "%s collapsed in the flames." % t.name)
	else:
		_tell(a, "You knocked %s down. Rob them, help them up, or finish them off." % t.name)
		_tell_near(t, "%s was knocked down by %s." % [t.name, by])
		if bots != null:
			bots.event("downed", by, t.name)
	print("[mi] down %s by %s" % [t.name, by if by != "" else "fire"])


func _knock(t: Dictionary, by: String) -> void:
	t.hp = 0.0
	t.down = true
	t.down_t = 0.0
	t.down_by = by
	t.hand = 0.0
	t.cs = ""
	t.act = ""
	t.want_strike = false
	t.want_guard = false
	t.buf = ""
	t.input = Vector2.ZERO
	_wash_up(t)


## In the water and unable to stand: the body drifts to the nearest dry sand. Nobody can touch it on the way.
func _wash_up(p: Dictionary) -> void:
	if not map.in_water(p.pos):
		return
	var to: Vector2 = map.ashore(p.pos)
	p["drift"] = {"from": p.pos, "to": to, "t": 0.0, "len": clampf(p.pos.distance_to(to) / T.DRIFT_SPEED, T.DRIFT_LEAST, T.DRIFT_MOST)}


func _drift(p: Dictionary, dt: float) -> void:
	var d: Dictionary = p.drift
	d.t += dt
	var wait: float = d.get("wait", 0.0)   # someone going under stays where they are first
	p.pos = d.from.lerp(d.to, smoothstep(0.0, 1.0, maxf(0.0, d.t - wait) / (d.len - wait)))
	if d.t >= d.len:
		p.pos = d.to
		p.erase("drift")
		if d.get("faint", false):
			_came_ashore(p)


# --- Swimming ------------------------------------------------------------------

## Stamina a second in the water. The one place for a later skill that makes it cheaper.
func swim_cost(_p: Dictionary) -> float:
	return T.SWIM_STAM


func _swim_tick(p: Dictionary, dt: float) -> void:
	var swim: bool = map.swimming(p.pos) and not Debug.on(p, "noclip")
	if swim and not p.get("swim", false):
		_start_swimming(p)
	p["swim"] = swim
	if not swim:
		return
	p.act = ""
	if p.cs != "":
		p.cs = ""
		p.dash = false
		p.want_guard = false
	p.stam_wait = T.STAM_REGEN_DELAY   # nothing comes back in the water
	p.stam = maxf(0.0, minf(p.stam, _stam_cap(p)) - swim_cost(p) * dt)
	if not p.down:
		_move(p, Currents.push(p.pos, S.get("sea_t", 0.0), map.shore.coast, S.get("called_swirl", {})) * dt)
	if p.stam <= 0.0 and map.swimming(p.pos):
		var to: Vector2 = map.ashore(p.pos)
		p["drift"] = {"from": p.pos, "to": to, "t": 0.0, "wait": T.UNDER_SECS, "faint": true,
			"len": T.UNDER_SECS + clampf(p.pos.distance_to(to) / T.DRIFT_SPEED, T.DRIFT_LEAST, T.DRIFT_MOST)}
		p["swim"] = false


## From wading to swimming: whatever you were doing stops, a torch goes out, a chicken gets away.
func _start_swimming(p: Dictionary) -> void:
	p.act = ""
	p["drag"] = 0
	Sk.break_sneak(p)
	Chickens.jump(self, p)
	for it in p.slots:
		if it != null and it.type == "torch_lit":
			it.type = "torch"
			it.erase("left")


## Washed up after going under.
func _came_ashore(p: Dictionary) -> void:
	var full: Array = range(p.slots.size()).filter(func(i): return p.slots[i] != null)
	if not full.is_empty():
		var i: int = full.pick_random()
		_adrift(_along_coast(p.pos), p.slots[i])
		p.slots[i] = null
		_emptied(p, i)
	p.thirst = maxf(0.0, p.thirst - T.FAINT_WATER)
	p.stam = minf(T.FAINT_STAM, _stam_cap(p))
	p.stam_wait = T.STAM_REGEN_DELAY
	if p.hp <= T.FAINT_HP:
		_collapse(p)   # never sudden death
	else:
		p.hp -= T.FAINT_HP


## Dry sand by the water, a few hundred units along from `from`.
func _along_coast(from: Vector2) -> Vector2:
	for i in 200:
		var q := from + Vector2.from_angle(randf() * TAU) * randf_range(T.WASH_ALONG[0], T.WASH_ALONG[1])
		if map.walkable(q) and map.shore.coast(q) > -90.0:
			return q
	return from


func _adrift(pos: Vector2, it: Dictionary) -> void:
	if not S.has("flotsam"):
		S["flotsam"] = []
	S.flotsam.append({"t": T.WASH_BACK_SECS, "pos": pos, "item": it})


## Things lost at sea come ashore on the nearest beach, a little spread out.
func _flotsam_tick(dt: float) -> void:
	var list: Array = S.get("flotsam", [])
	for i in range(list.size() - 1, -1, -1):
		var f: Dictionary = list[i]
		f.t -= dt
		if f.t > 0.0:
			continue
		var at: Vector2 = map.ashore(f.pos)
		var spread := at + Vector2(randf_range(-40, 40), randf_range(-40, 40))
		S.ground.append({"id": S.next_id, "pos": spread if map.walkable(spread) else at, "item": f.item})
		S.next_id += 1
		list.remove_at(i)


## The currents' clock on this screen, between two words from the server.
func sea_time() -> float:
	return float(S.get("sea_t", 0.0)) + (0.0 if is_host or S.get("paused", false) else clock - _sea_got)


static func starving(p: Dictionary) -> bool:
	return p.get("down", false) and p.get("down_cause", "") == "starving"


## Hunger or thirst took the last of your health: down, not dead, and quicker to die each time in one game day.
func _collapse(p: Dictionary) -> void:
	if S.time - p.starve_at > T.STARVE_DOWN_RESET:
		p.starve_downs = 0
	_knock(p, "")
	p.tied = 0.0   # no rope holds someone who has collapsed, and it would stop them being fed
	p.down_cause = "starving"
	p.bleed = T.STARVE_DOWN[mini(p.starve_downs, T.STARVE_DOWN.size() - 1)]
	p.starve_downs += 1
	p.starve_at = S.time
	_fx("down", p.pos)
	_tell(p, "You collapsed. %d s to eat or drink something." % int(p.bleed))
	_tell_near(p, "%s collapsed." % p.name)
	print("[mi] collapse %s" % p.name)


## Back on your feet after collapsing: a little health, and a little in both bars.
func _stand(p: Dictionary) -> void:
	p.down = false
	p.down_cause = ""
	p.hand = 0.0
	p.act = ""
	p.cs = ""
	p.hp = T.STARVE_SAVE_HP
	p.hunger = maxf(p.hunger, T.STARVE_SAVE_NEED)
	p.thirst = maxf(p.thirst, T.STARVE_SAVE_NEED)
	p.stam = stam_max(p) * T.REVIVE_STAM_FRAC


## C while down: a sound others can hear and follow, and a hand in the air. No name goes with it.
func _call_help(p: Dictionary) -> void:
	if p.hand > 0.0:
		return
	p.hand = T.NOISE.help.again
	noise("help", p.pos, p)


## The closest downed survivor (not you) you could rob, revive or finish off.
func downed_near(p: Dictionary) -> Dictionary:
	var best := {}
	var bd: float = T.INTERACT_RANGE
	for q in S.players.values():
		if q.name == p.name or q.has("drift") or not (q.get("down", false) or Traps.tied(q)):
			continue
		var d: float = p.pos.distance_to(q.pos)
		if d < bd:
			bd = d
			best = q
	return best


func _finish_downed(p: Dictionary, kind: String, t: Dictionary, slot: int) -> void:
	var q: Dictionary = S.players.get(t.name, {})
	if q.is_empty() or not (q.down or (kind == "rob" and Traps.tied(q))) or p.pos.distance_to(q.pos) > T.INTERACT_RANGE * 1.5:
		_tell(p, "Too late: %s isn't down any more." % t.name)
		return
	match kind:
		"rob":
			var i := _first_filled(q)
			if i < 0:
				_tell(p, "%s has nothing on them." % q.name)
			elif slot < 0:
				_tell(p, "Your hands are full.")
			else:
				p.slots[slot] = q.slots[i]
				q.slots[i] = null
				if bots != null:
					bots.event("robbed", p.name, q.name)
				print("[mi] rob %s took from downed %s" % [p.name, q.name])
		"revive":
			if starving(q):
				var i: int = t.get("slot", -1)
				if i < 0 or i >= p.slots.size() or i != _sel(p) or not _usable(p.slots[i]):
					_tell(p, "Keep the food or water in your hand.")
					return
				Fire.consume(self, p, i, q)
				_stand(q)
				Sk.earn(self, p, "survival", T.XP_REVIVE, q.name)
				_tell(q, "%s saved you." % p.name)
				_tell(p, "You saved %s." % q.name)
				if bots != null:
					bots.event("revived", p.name, q.name)
				print("[mi] saved %s by %s" % [q.name, p.name])
				return
			q.down = false
			q.down_cause = ""
			q.hand = 0.0
			q.hp = T.REVIVE_HP
			q.stam = stam_max(q) * T.REVIVE_STAM_FRAC
			q.cs = ""
			q.calm_t = 0.0
			Sk.earn(self, p, "survival", T.XP_REVIVE, q.name)
			_tell(q, "%s revived you." % p.name)
			_tell(p, "You revived %s." % q.name)
			if bots != null:
				bots.event("revived", p.name, q.name)
			print("[mi] revive %s by %s" % [q.name, p.name])
		"finish":
			_tell(p, "You finished off %s." % q.name)
			_die(q, "finished off by %s" % p.name)


func _on_chat(peer: int, msg: String) -> void:
	var p := _player_of(peer)
	msg = msg.strip_edges().substr(0, 70)
	if p.is_empty() or p.asleep or msg == "":
		return
	print("[mi] chat ", p.name, ": ", msg)
	for q in S.players.values():
		if q.asleep or q.peer <= 0 or p.pos.distance_to(q.pos) > T.CHAT_RANGE:
			continue
		if q.peer == 1:
			_bubble(p.name, msg)
		else:
			cl_bubble.rpc_id(q.peer, p.name, msg)
	noise("talk", p.pos, p)   # further off: only that someone spoke
	Animals.heard(self, p, msg)


# =====================================================================
#  Everyone: input, presentation
# =====================================================================

func _toast(msg: String) -> void:
	if touch != null:
		msg = Keys.fill(msg)   # the host does not know who plays on a phone
	toasts = toasts.filter(func(x): return x.text != msg)   # said again: once, with its time renewed
	toasts.append({"text": msg, "until": clock + clampf(2.5 + msg.length() * 0.09, T.MESSAGE_SECS.x, T.MESSAGE_SECS.y)})
	if toasts.size() > T.MESSAGES_MAX:
		toasts.pop_front()


func _bubble(who: String, msg: String) -> void:
	bubbles[who] = {"text": msg, "until": clock + 6.0}


## Are the movement keys the game's right now (no menu or typing in the way)?
func dir_keys_free() -> bool:
	return pause == null and not _typing() and not skill_ui.visible and not drawing.is_open()


func _physics_process(dt: float) -> void:
	if is_host and not S.is_empty():
		_simulate(dt)
	if dedicated:
		return
	var dir := Vector2.ZERO
	var shift := false
	if touch != null and touch.playing() and dir_keys_free():
		dir = touch.walk.normalized()   # any tilt is full pace, as a key is
		shift = touch.sprinting
	if dir_keys_free() and dir == Vector2.ZERO:
		shift = (sprint_on if Settings.get_value("access.sprint_toggle") else Keys.down("sprint")) \
				and not wheel_open and table_id == 0 and get_window().has_focus()
		dir.x = float(Keys.down("right")) - float(Keys.down("left"))
		dir.y = float(Keys.down("down")) - float(Keys.down("up"))
	if walk_test and is_host:
		dir = _walk_test_dir(dt)
	elif bot:
		dir = _bot_think(dt)
	elif touch != null:
		if touch.playing() and touch.aim() != Vector2.ZERO:
			my_aim = touch.aim()
	elif disp.has(my_name):
		var v: Vector2 = get_global_mouse_position() - (disp[my_name] + Vector2(0, -18))
		if v.length() > 6.0:
			my_aim = v.normalized()
	if is_host:
		var me := _player_of(1)
		if not me.is_empty():
			me.input = dir
			me.shift = shift
			_set_aim(me, my_aim)
	elif my_name != "":
		send_timer -= dt
		if dir != last_dir or shift != last_shift or send_timer <= 0 or (my_aim.distance_to(last_aim) > 0.08 and send_timer <= 0.1):
			srv_input.rpc_id(1, dir, my_aim, shift)
			last_dir = dir
			last_shift = shift
			last_aim = my_aim
			send_timer = 0.15


## TEST BUILD: the S1 -> S4 stopwatch. It arms at the west beach (S1), starts when you walk away from it
## and stops when you reach the east beach (S4). `walk_t` counts real seconds on the walk.
func _walk_timer_tick(dt: float, pos: Vector2) -> void:
	var s1: Vector2 = map.spawns[0]
	var s4: Vector2 = map.spawns[3]
	if walk_last.distance_to(pos) > 150.0:   # a jump (J key, teleport, respawn), never a walked frame: start over
		walk_last = pos
		walk_state = 0
		walk_msg = ""
	match walk_state:
		0:
			if pos.distance_to(s1) < T.TEST_ZONE:
				walk_state = 1
				walk_t = 0.0
				walk_dist = 0.0
				walk_msg = "Ready at S1. Walk to S4 (east beach)."
		1:
			if pos.distance_to(s1) > T.TEST_ZONE:
				walk_state = 2
		2:
			walk_t += dt
			walk_dist += walk_last.distance_to(pos)
			if pos.distance_to(s4) < T.TEST_ZONE:
				walk_state = 3
				walk_msg = "S1 to S4: %s  (%d units walked)" % [_mmss(walk_t), int(walk_dist)]
				_toast(walk_msg)
	walk_last = pos


## `--fps-test=S`: after a 3 s warm-up, time every frame for S seconds, print the result and quit.
func _fps_tick() -> void:
	var now := Time.get_ticks_usec()
	var ms := (now - fps_last) / 1000.0
	fps_last = now
	if clock < 3.0:
		return
	fps_times.append(ms)
	fps_t += ms / 1000.0
	if fps_t >= fps_test:
		var sorted := fps_times.duplicate()
		sorted.sort()
		var sum := 0.0
		for v in sorted:
			sum += v
		print("[mi] FPS-TEST: %.1f fps avg, %.2f ms avg, %.2f ms 99th percentile, %.2f ms worst, %d frames, %d draw calls" % [
			1000.0 * sorted.size() / sum, sum / sorted.size(), sorted[int(sorted.size() * 0.99)], sorted[-1], sorted.size(),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
		fps_test = 0.0
		get_tree().quit()


## `--jump-spawn N` / `--jump-at X,Y` (plan units): a test build starts at that place (used for screenshots).
func _debug_jump() -> void:
	if dbg_done or not is_host:
		return
	dbg_done = true
	var me := _player_of(1)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--jump-spawn="):
			me.pos = map.spawns[int(a.get_slice("=", 1))]
		elif a.begins_with("--jump-at="):
			var xy := a.get_slice("=", 1).split(",")
			me.pos = map.near_walkable(Vector2(float(xy[0]), float(xy[1])) * map.scale)
	disp[my_name] = me.pos
	if OS.get_cmdline_user_args().has("--map-view"):
		_on_debug(1, "mode", true)
		toggle_map()
	for a in OS.get_cmdline_user_args():
		if T.TEST_BUILD and a.begins_with("--land-zoom="):   # see the land from this far out (with --fps-test)
			_on_debug(1, "mode", true)
			zoom_target = float(a.get_slice("=", 1))
			zoom_now = zoom_target


func _mmss(t: float) -> String:
	return "%d:%04.1f" % [int(t) / 60, fmod(t, 60.0)]


## `--walk-test`: the local survivor walks the S1 -> S4 route by itself and prints how long it took.
func _walk_test_dir(dt: float) -> Vector2:
	var me := _player_of(1)
	if me.is_empty():
		return Vector2.ZERO
	if wt_ticks == 0:
		me.pos = map.spawns[0]
		wt_i = 1
		wt_ms0 = Time.get_ticks_msec()
		wt_dist = 0.0
	wt_ticks += 1
	me.hunger = T.START_FOOD
	me.thirst = T.START_WATER
	me.hp = 100.0
	var target: Vector2 = map.route[wt_i]
	while me.pos.distance_to(target) < 25.0:
		wt_i += 1
		if wt_i >= map.route.size():
			var secs := (Time.get_ticks_msec() - wt_ms0) / 1000.0
			print("[mi] WALK-TEST: %.1f real s, %.1f sim s (%d ticks), %d units, route %d units" % [secs, wt_ticks * dt, wt_ticks, int(wt_dist), int(map.route_len)])
			get_tree().quit()
			return Vector2.ZERO
		target = map.route[wt_i]
	var d: Vector2 = (target - me.pos).normalized()
	wt_dist += minf(me.pos.distance_to(target), T.MOVE_SPEED * dt)
	return d


func _bot_think(dt: float) -> Vector2:
	# test helper: wander, poke at things, chat
	bot_timer -= dt
	if bot_timer <= 0 and my_name != "":
		bot_timer = randf_range(0.8, 2.0)
		bot_dir = Vector2.from_angle(randf() * TAU) if randf() < 0.6 else Vector2.ZERO
		match randi() % 4:
			0: _send_cmd("interact")
			1:
				var target := _nearest_other()
				if not target.is_empty():
					my_aim = (target.pos - S.players[my_name].pos).normalized()
				_send_cmd("strike_down")
				get_tree().create_timer(0.1).timeout.connect(func(): _send_cmd("strike_up"))
			2: _send_chat("hello from %s" % my_name)
	return bot_dir


func _nearest_other() -> Dictionary:
	var best := {}
	var bd := 99999.0
	if S.is_empty():
		return best   # not joined yet
	var me: Dictionary = S.players.get(my_name, {})
	if me.is_empty():
		return best
	for q in S.players.values():
		if q.name != my_name and not q.asleep and me.pos.distance_to(q.pos) < bd:
			bd = me.pos.distance_to(q.pos)
			best = q
	return best


## Is a text box taking the keyboard (chat, or the debug menu's search)? No game key acts while one is.
func _typing() -> bool:
	return is_inside_tree() and get_viewport().gui_get_focus_owner() is LineEdit


## Let go of strike and guard (opening a menu, chat, or leaving the window must not leave them stuck on).
func _release_combat() -> void:
	aiming = false
	guard_on = false
	if my_name != "":
		_send_cmd("strike_up")
		_send_cmd("guard_up")


func _unhandled_input(event: InputEvent) -> void:
	if dedicated or pause != null:
		return
	if drawing.is_open():   # the drawing screen has the mouse itself; keys do nothing else while it is up
		if event is InputEventKey:
			if event.pressed and not event.echo:
				drawing.screen.key_press(event)
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		if wheel_open and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			wheel_group = posmod(wheel_group + (1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1), Craft.wheel(self).size())
			get_viewport().set_input_as_handled()
			return
		if event.pressed and not skill_ui.visible and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_wheel(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1, event.factor, Time.get_ticks_msec())
			get_viewport().set_input_as_handled()
			return
		if admin_map and can_zoom() and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_send_teleport(make_input_local(event).position)
			walk_state = 0   # a teleport is never part of a timed walk
			walk_msg = ""
			_close_admin_map()
			get_viewport().set_input_as_handled()
			return
		if _craft_click(event):
			get_viewport().set_input_as_handled()
			return
		if build_mode != "" and event.pressed and not skill_ui.visible and not chat.visible:
			if event.button_index == MOUSE_BUTTON_LEFT:
				place_build(make_input_local(event).position)
				get_viewport().set_input_as_handled()
				return
			if event.button_index == MOUSE_BUTTON_RIGHT:
				build_mode = ""
				get_viewport().set_input_as_handled()
				return
		if aiming and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:   # call the throw off
			aiming = false
			get_viewport().set_input_as_handled()
			return
		if touch != null and event.device == InputEvent.DEVICE_ID_EMULATION:
			return   # a finger on a menu is no strike and no guard
		var on_mouse := Keys.of_event(event)
		if on_mouse != "":
			if event.pressed and (skill_ui.visible or chat.visible):
				return
			if event.pressed:
				_act(on_mouse, event)
			else:
				_act_up(on_mouse)
			get_viewport().set_input_as_handled()
		return
	if not event is InputEventKey or event.pressed and (_typing() or event.echo):
		return
	var id := Keys.of_event(event)
	if not event.pressed:
		_act_up(id)
		return
	var k: Key = Keys.code_of(event)
	match k:
		KEY_ESCAPE:
			if build_mode != "" or wheel_open or table_id != 0:
				_close_crafting()
			elif debug_ui != null and debug_ui.visible:
				debug_ui.hide()
			else:
				open_menu()
		KEY_T:
			if admin_on():
				_send_cmd("speed", -1 if event.shift_pressed else 1)
			elif may_admin():
				_toast("Switch to admin mode first (F1).")
			else:
				_toast("Only island admins can change the time speed.")
		KEY_F1:
			toggle_debug()
		KEY_MINUS, KEY_KP_SUBTRACT:
			zoom_step(-1)
		KEY_EQUAL, KEY_KP_ADD:
			zoom_step(1)
		KEY_P, KEY_O:
			if can_zoom() and S.get("ap_on", false):
				_send_cmd("ap_give" if k == KEY_P else "ap_zero")
		KEY_J:
			jump_beach(-1 if event.shift_pressed else 1)
		KEY_ENTER, KEY_KP_ENTER:
			if event.alt_pressed:
				return # Godot 4.8: Alt+Enter is the built-in fullscreen toggle, don't also open chat
			open_chat()
		_:
			if id == "":
				return
			_act(id, event)
	get_viewport().set_input_as_handled()


## Put the outline down at `spot` on the island: a left click, or the phone's Place.
func place_build(spot: Vector2) -> void:
	if build_mode == "plant":
		_send_plant(spot)
		build_mode = ""
		return
	if Craft.def(build_mode).has("line"):   # two clicks: one end, then the other
		if not line_from.is_finite():
			line_from = spot
			return
		_send_build(build_mode, line_from, spot)
		line_from = Vector2.INF
	else:
		_send_build(build_mode, spot)
	if not (Building.on_grid(build_mode) or Craft.def(build_mode).has("deck")):   # walls and tiles come in rows: keep placing
		build_mode = ""


## The mouse on the island. With fingers: what was last tapped or aimed at (NOWHERE if nothing), and the
## mouse only while a menu is up (then a finger is the mouse).
func pointer() -> Vector2:
	return touch.point if touch != null and touch.playing() else get_global_mouse_position()


func pointer_hud() -> Vector2:
	if touch == null or not touch.playing():
		return hud.get_local_mouse_position()
	return Touch.NOWHERE if touch.point == Touch.NOWHERE else _world_to_hud() * touch.point


## Enter, or the phone's Talk: the line to type in.
func open_chat() -> void:
	_release_combat()
	chat.show()
	chat.grab_focus()


## Turn at once, so the hit that follows goes the way the attack stick points.
func aim_now(dir: Vector2) -> void:
	my_aim = dir
	if is_host:
		var me := _player_of(1)
		if not me.is_empty():
			_set_aim(me, dir)
	elif my_name != "":
		srv_input.rpc_id(1, last_dir, dir, last_shift)
		last_aim = dir


## Android's back button and the phone's Close: what Esc does.
func back() -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ESCAPE
		key.physical_keycode = KEY_ESCAPE
		key.pressed = down
		Input.parse_input_event(key)


## A player's action, from whichever key or button it is on.
func _act(id: String, _event: InputEvent) -> void:
	if id.begins_with("slot"):
		var slot := int(id.substr(4)) - 1
		if slot < (S.players[my_name].slots.size() if S.get("players", {}).has(my_name) else T.HAND_SLOTS):
			_send_cmd("slot", slot)
		return
	match id:
		"crouch": crouch_press()
		"use": _press_e()
		"store": _send_cmd("store")
		"drop": _send_cmd("drop")
		"wheel":
			var opening := build_mode == "" and not wheel_open and table_id == 0
			_close_crafting()
			wheel_open = opening and not skill_ui.visible
			wheel_pick = ""
			menu_press = Vector2.INF
			if wheel_open:
				_release_combat()
		"give": _send_cmd("give")
		"throw": aiming = not skill_ui.visible and build_mode == "" and not wheel_open and table_id == 0 \
			and S.get("players", {}).has(my_name) and _held_type(S.players[my_name]) != ""
		"strike": _send_cmd("strike_down")
		"guard":
			if Settings.get_value("access.guard_toggle"):
				guard_on = not guard_on
				_send_cmd("guard_down" if guard_on else "guard_up")
			else:
				_send_cmd("guard_down")
		"sprint": sprint_on = not sprint_on   # only read when sprint is press on/off
		"step": _send_cmd("step")
		"revive": _send_cmd("revive")
		"finish": _send_cmd("finish")
		"map":   # your own map; in admin mode, the admin map
			if can_zoom():
				toggle_map()
			else:
				drawing.ask_map()
		"skills":
			_release_combat()
			_close_crafting()
			skill_ui.toggle()
		"help":
			open_menu(true)


## The same key or button coming up.
func _act_up(id: String) -> void:
	match id:
		"crouch": crouch_release()
		"strike": _send_cmd("strike_up")
		"guard":
			if not Settings.get_value("access.guard_toggle"):
				_send_cmd("guard_up")
		"throw":
			if aiming:
				aiming = false
				_send_throw(pointer())


## Esc with nothing else open (or H, straight to the list of keys). The island goes on behind it.
func open_menu(help := false) -> void:
	if pause != null:
		return
	_release_combat()
	_drop_toggles()
	_close_crafting()
	e_hold = {}
	e_down = -1.0
	pause = PauseMenu.new()
	pause.world = self
	pause.hosting = is_host and show_ip
	pause.closed.connect(close_menu)
	pause.left.connect(func(): leave.emit(""))
	add_child(pause)
	ui_layer().hide()
	if help:
		pause.open_settings(PauseMenu.SettingsWindow.CONTROLS)
		pause.from_help = true


func close_menu() -> void:
	if pause == null:
		return
	pause.hide()
	pause.queue_free()
	pause = null
	ui_layer().show()


func ui_layer() -> CanvasLayer:
	return ui_root.get_parent()


## Is your survivor crouched, as this screen shows it: what you just asked for, then what the island says.
func crouched_now() -> bool:
	if clock < my_crouch_until:
		return my_crouch
	return S.get("players", {}).get(my_name, {}).get("sneaking", false)


## Ctrl goes down: down at once. Coming up it was either a tap, which switches, or a hold, which ends.
func crouch_press() -> void:
	if crouch_held or skill_ui.visible:
		return
	crouch_was = crouched_now()
	crouch_held = true
	crouch_at = clock
	if not crouch_was:
		_ask_crouch(true)


func crouch_release() -> void:
	if not crouch_held:
		return
	crouch_held = false
	if crouch_was or clock - crouch_at >= T.CROUCH_TAP:
		_ask_crouch(false)


func _ask_crouch(down: bool) -> void:
	my_crouch = down
	my_crouch_until = clock + 0.3   # until the island has had time to answer
	_send_cmd("crouch", int(down))


## Let go of whatever "press on/off" is holding down.
func _drop_toggles() -> void:
	sprint_on = false
	if guard_on:
		guard_on = false
		_send_cmd("guard_up")


## "Text and menu size" on the HUD layer. A wheel, table or skill screen that would not fit gets less of it.
func _fit_ui() -> void:
	var f := UiScale.factor()
	if f > 1.0 and (wheel_open or table_id != 0 or skill_ui.visible):
		f = minf(f, maxf(1.0, get_viewport_rect().size.y / 540.0))
	if touch == null:
		UiScale.fit(ui_layer(), ui_root, f)
		return
	var safe: Rect2 = touch.safe_rect()   # the HUD stays clear of the camera hole
	if f > 1.0 and (wheel_open or table_id != 0):
		f = minf(f, maxf(1.0, safe.size.x / 800.0))   # the wheel's Make and the table's sides stay on screen
	if skill_ui.visible:   # the book is 1280x720 and has no smaller page
		f = minf(f, minf(safe.size.x / 1280.0, safe.size.y / 720.0))
	if drawing.is_open():   # the drawing screen makes its own buttons finger sized
		f = minf(f, 1.0)
	if ui_layer().scale.x != f:
		ui_layer().scale = Vector2(f, f)
	var at := (safe.position / f).ceil()
	var room := (safe.size / f).floor()
	if ui_root.position != at or ui_root.size != room:
		ui_root.position = at
		ui_root.size = room


## Where a click landed, in the HUD's own units.
func _hud_point(at: Vector2) -> Vector2:
	return hud.get_global_transform_with_canvas().affine_inverse() * at


## The island's own coordinates to the HUD's.
func _world_to_hud() -> Transform2D:
	return hud.get_global_transform_with_canvas().affine_inverse() * get_viewport().get_canvas_transform()


## Take `id` off the wheel: its outline, to be put down.
func _wheel_choose(me: Dictionary, id: String) -> void:
	if id == "plant" and Plants.kind_of(_held_type(me)) == "":
		wheel_open = false
		_toast("Hold something that grows.")
	elif Craft.discovered(self, me, id):
		wheel_open = false
		build_mode = id


## A finger can't hover: the first tap on a thing shows its label, the second (or Make) takes it. A swipe
## turns to the next group.
func _wheel_finger(me: Dictionary, at: Vector2, pressed: bool) -> void:
	if pressed:
		menu_press = at
		return
	if not menu_press.is_finite():
		return
	var by := at - menu_press
	menu_press = Vector2.INF
	var groups := Craft.wheel(self)
	if absf(by.x) >= T.SWIPE and absf(by.x) > absf(by.y):
		wheel_group = posmod(wheel_group + (1 if by.x < 0.0 else -1), groups.size())
		wheel_pick = ""
		return
	if wheel_pick != "" and Wheel.make_rect(hud.size, wheel_group, groups).has_point(at):
		_wheel_choose(me, wheel_pick)
		return
	var h := Wheel.hit(hud.size, wheel_group, at, groups)
	if h.has("tab"):
		wheel_group = h.tab
		wheel_pick = ""
	elif h.has("item"):
		if wheel_pick == h.item:
			_wheel_choose(me, h.item)
		else:
			wheel_pick = h.item
	elif not h.has("inside"):
		wheel_open = false


## The mouse on anything to do with making things: the wheel, the table's menu and the item slots. True if
## this click was for that, so it is not also a strike or a placed blueprint.
func _craft_click(event: InputEventMouseButton) -> bool:
	var me: Dictionary = S.players.get(my_name, {}) if not S.is_empty() else {}
	if me.is_empty() or admin_map or skill_ui.visible:
		return false
	var left := event.button_index == MOUSE_BUTTON_LEFT
	if left and not event.pressed and drag_slot >= 0:
		_drop_dragged(_hud_point(event.position), make_input_local(event).position)
		return true
	if not left and event.button_index != MOUSE_BUTTON_RIGHT:
		return false
	var at := _hud_point(event.position)
	var finger := touch != null and event.device == InputEvent.DEVICE_ID_EMULATION
	if finger and (wheel_open or table_id != 0) and touch.on_close(event.position):
		return true   # the Close button's own
	if wheel_open:
		if finger:
			_wheel_finger(me, at, event.pressed)
		elif event.pressed:
			var h := Wheel.hit(hud.size, wheel_group, at, Craft.wheel(self)) if left else {}
			if h.has("tab"):
				wheel_group = h.tab
			elif h.has("item"):
				_wheel_choose(me, h.item)
			elif not h.has("inside"):
				wheel_open = false
		return true
	if table_id != 0:
		var b := _find_by_id(S.builds, table_id)
		if event.pressed and not b.is_empty():
			var h := TableMenu.hit(self, b, hud.size, table_pick, me.slots.size(), at) if left else {}
			if h.has("recipe"):
				table_pick = h.recipe
			elif h.has("on"):
				_send_table({"id": table_id, "do": "takeback", "n": h.on})
			elif h.has("ready"):
				_send_table({"id": table_id, "do": "pickup", "n": h.ready})
			elif h.has("slot"):
				if me.slots[h.slot] == null:
					_send_cmd("slot", h.slot)
				else:   # put on when the button comes up, over the slot or over the table
					drag_slot = h.slot
					drag_from = at
			elif not h.has("inside"):
				if finger:
					menu_press = at   # closes when the finger lifts, so it can't land on a button underneath
				else:
					_close_crafting()
		elif finger and menu_press.is_finite():
			menu_press = Vector2.INF
			if not event.pressed:
				_close_crafting()
		return true
	var over := slot_at(at, me.slots.size(), hud.size)
	if over < 0:
		return false
	if left and event.pressed:
		if over != _sel(me):
			_send_cmd("slot", over)
		if me.slots[over] != null:
			drag_slot = over
			drag_from = at
	return true


func _close_crafting() -> void:
	menu_press = Vector2.INF
	wheel_pick = ""
	drag_slot = -1
	build_mode = ""
	wheel_open = false
	table_id = 0


func _open_table(id: int) -> void:
	_close_crafting()
	_release_combat()
	table_id = id


func _put_on_table(b: Dictionary, slot: int) -> void:
	_send_table({"id": table_id, "do": "put", "slot": slot, "recipe": TableMenu.shown(self, b, table_pick)})


## E with the table's menu open: take what it made, else put a part on, else (empty hand) take one back.
func _table_e() -> void:
	var me: Dictionary = S.players.get(my_name, {})
	var b := _find_by_id(S.builds, table_id)
	if me.is_empty() or b.is_empty() or me.act in TableMenu.ACTS:
		return
	if not b.get("ready", []).is_empty():
		_send_table({"id": table_id, "do": "pickup", "n": 0})
		return
	var id := TableMenu.shown(self, b, table_pick)
	var i := Craft.put_slot(self, me, b, id)
	var sel := _sel(me)
	if i >= 0:
		_put_on_table(b, i)
	elif (sel < 0 or me.slots[sel] == null) and not b.get("on", []).is_empty():
		_send_table({"id": table_id, "do": "takeback", "n": b.on.size() - 1})
	else:
		_toast("Nothing in your hands needs mending." if id == Workshop.MEND else "Nothing in your hands goes into %s." % Craft.label(id).to_lower())


func _send_table(arg: Dictionary) -> void:
	sounds.scape.did("table_" + str(arg.get("do", "")))
	if is_host:
		_on_cmd(1, "table", arg)
	else:
		srv_table.rpc_id(1, arg)


@rpc("any_peer", "call_remote", "reliable")
func srv_table(arg: Dictionary) -> void:
	if is_host:
		_on_cmd(multiplayer.get_remote_sender_id(), "table", arg)


## Where item slot `i` of `count` is on screen.
func slot_rect(i: int, count: int, size: Vector2) -> Rect2:
	var k := T.UI_SCALE
	var r := Rect2(Vector2(size.x / 2.0 + (i * 80 - (80 * count - 12) / 2.0) * k, size.y - 106.0 * k), Vector2(68, 68) * k)
	return r if touch == null else touch.hud_xform("slots") * r


func slot_at(at: Vector2, count: int, size: Vector2) -> int:
	for i in count:
		if slot_rect(i, count, size).has_point(at):
			return i
	return -1


func _press_e() -> void:
	if table_id != 0:
		_table_e()
		return
	var me: Dictionary = S.players.get(my_name, {}) if not S.is_empty() else {}
	if not me.is_empty() and me.act == "" and find_target(me.pos, my_name, pointed).get("kind", "") in ["hole", "body"] \
			or not me.is_empty() and me.act == "" and me.slots[me.sel] != null and me.slots[me.sel].type == "digging_stick" \
			and not Graves.corpse_near(self, me.pos, my_name).is_empty():
		e_down = clock   # a tap takes, holding fills it in: decided in _process
	elif not me.is_empty() and me.act == "" and not Chickens.carrying(me) and not Chickens.pen_of(self, find_target(me.pos, my_name, pointed)).is_empty() \
			and Chickens.choose(self, me, Chickens.pen_of(self, find_target(me.pos, my_name, pointed))).hold != "":
		e_down = clock   # a tap does one thing, holding lifts a chicken out
	elif not me.is_empty() and me.act == "" and not Chickens.carrying(me) and _gate_hold(me) != "":
		e_down = clock   # a tap opens or closes, holding unties or shows
	elif not me.is_empty() and me.cs == "" and not me.down and not Traps.tied(me) and find_target(me.pos, my_name, pointed).get("kind", "") == "plant":
		e_hold = {"id": find_target(me.pos, my_name, pointed).id, "t": clock, "sent": false}
	else:
		_interact()


func _gate_hold(me: Dictionary) -> String:
	var t := find_target(me.pos, my_name, pointed)
	return "" if t.get("kind", "") != "build" else Gate.hold_act(self, me, _find_by_id(S.builds, t.id))


func _tick_e_hold() -> void:
	if e_hold.is_empty():
		return
	if Keys.down("use"):
		if not e_hold.sent and clock - e_hold.t >= T.PLANT_HOLD:
			e_hold.sent = true
			_send_cmd("pull", e_hold.id)
		return
	if e_hold.sent:
		_send_cmd("pull_stop")
	else:
		_interact()
	e_hold = {}


func _tap_or_hold() -> void:
	var down := Keys.down("use")
	if e_down >= 0.0:
		if not down:
			e_down = -1.0
			_interact()
		elif clock - e_down >= T.HOLD_TAP:
			e_down = -1.0
			e_holding = true
			_send_cmd("hold")
	elif e_holding and not down:
		e_holding = false
		_send_cmd("unhold")


## The F1 menu is for whoever may use it: the host of a test island, and admins.
func toggle_debug() -> void:
	if not may_admin():
		_toast("Only the host or an island admin has the debug menu.")
		return
	if debug_ui == null:
		debug_ui = DebugMenu.new()
		debug_ui.world = self
		skill_ui.get_parent().add_child(debug_ui)
	debug_ui.toggle()
	_release_combat()


func toggle_map() -> void:
	if admin_map:
		_close_admin_map()
	elif can_zoom():
		zoom_land = zoom_target
		admin_map = true
		_set_zoom(_zoom_whole())


## Straight back to the view you had, without gliding over the island.
func _close_admin_map() -> void:
	admin_map = false
	zoom_target = zoom_land
	zoom_now = zoom_land


func jump_beach(step: int) -> void:
	if T.TEST_BUILD and admin_on() and disp.has(my_name) and not map.spawns.is_empty():
		_send_cmd("tp", posmod(map.nearest_spawn(disp[my_name]) + step, map.spawns.size()))
		walk_state = 0


## The debug menu's list of places.
func go_to(at: Vector2) -> void:
	_send_teleport(at)
	walk_state = 0
	walk_msg = ""


func _on_chat_submitted(msg: String) -> void:
	if msg.strip_edges() != "":
		_send_chat(msg)
	chat.text = ""
	chat.release_focus()
	chat.hide()


func _input(event: InputEvent) -> void:
	if chat == null:
		return   # no screen: the server, or a test's island without one
	if chat.visible and event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		chat.text = ""
		chat.release_focus()
		chat.hide()
		get_viewport().set_input_as_handled()
		return
	var box := get_viewport().gui_get_focus_owner()
	if not box is LineEdit or box == chat:
		return
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		box.release_focus()   # Esc leaves the search box, not the island
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and not box.get_global_rect().has_point(event.position):
		box.release_focus()


func _process(dt: float) -> void:
	clock += dt
	if dedicated:
		return
	_fit_ui()
	_tap_or_hold()
	if crouch_held and not Keys.down("crouch"):
		crouch_release()
	if build_mode == "":
		line_from = Vector2.INF
	_tick_e_hold()
	_animate_slots(dt)
	var self_now: Dictionary = S.players.get(my_name, {}) if not S.is_empty() else {}
	if not self_now.is_empty() and (self_now.cs != "" or self_now.hurt > 0.0 or self_now.down) and not starving(self_now):
		fight_until = clock + T.FIGHT_LINE_SECS
	if not self_now.is_empty() and self_now.down:
		_drop_toggles()
	if fps_test > 0.0:
		_fps_tick()
	if not S.is_empty():
		var k := 1.0 - exp(-14.0 * dt)
		for nm in S.players:
			var target: Vector2 = S.players[nm].pos
			var cur: Vector2 = disp.get(nm, target)
			var nxt := target if cur.distance_to(target) > 200 else cur.lerp(target, k)
			walk[nm] = walk.get(nm, 0.0) + (cur.distance_to(nxt) * 0.25)
			disp[nm] = nxt
		for e in seen:
			var d: Dictionary = anims[e.id]
			d.draw = e.pos if d.draw.distance_to(e.pos) > 200.0 else d.draw.lerp(e.pos, k)
		if disp.has(my_name):
			wash_view.fly(map, S.get("wash", {}), disp[my_name], dt)
			_zoom_tick(dt, disp[my_name])
			var watching: bool = fall_view.watching(disp[my_name])
			reveal = move_toward(reveal, 1.0 if watching or fall_view.cutting(disp[my_name]) or map.decor.under_canopy(disp[my_name] + Vector2(0, -16)) else 0.0, dt * 3.0)
			reveal_radius = move_toward(reveal_radius, 240.0 if watching else REVEAL_RADIUS, dt * 400.0)
			var mat: ShaderMaterial = canopy_node.material
			mat.set_shader_parameter("player_pos", disp[my_name] + Vector2(0, -16))
			mat.set_shader_parameter("radius", reveal_radius * reveal)
			var holes: PackedVector2Array = map.decor.holes_in(_view_rect())
			mat.set_shader_parameter("hole_count", holes.size())
			mat.set_shader_parameter("holes", holes)
			mat.set_shader_parameter("edge", REVEAL_EDGE * reveal + 0.5)
			if T.TEST_BUILD:
				if map.route.size() > 1:   # only an island with a route has the S1 -> S4 stopwatch
					_walk_timer_tick(dt, disp[my_name])
				_debug_jump()
	_collect_fx()
	fire_view.step(dt, S.get("builds", []))
	fall_view.update(dt)
	map.decor.cracks = Mining.cracks(S)
	_update_pointing()
	shake = move_toward(shake, 0.0, dt * 22.0)
	cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * {"full": 1.0, "half": 0.5, "off": 0.0}[Settings.get_value("access.shake")]
	toasts = toasts.filter(func(x): return x.until > clock)
	floats = floats.filter(func(f): return clock - f.t0 < 1.0)
	queue_redraw()
	overlay.queue_redraw()
	overlay.visible = not admin_map
	canopy_node.visible = overlay.visible
	fall_view.visible = overlay.visible
	glow_node.visible = overlay.visible
	glow_node.queue_redraw()
	sky.update(dt, overlay.visible)
	if overlay.visible:
		map.decor.prefetch(_view_rect())
		for nm in S.get("players", {}):
			if disp.has(nm):
				var q: Dictionary = S.players[nm]
				var busy: bool = q.swing > 0.0 or q.hurt > 0.0 or q.act != "" or (bubbles.has(nm) and bubbles[nm].until > clock) or q.slots.any(func(it): return it != null and it.type == "torch_lit")
				map.decor.grass.watch(nm, disp[nm], busy, clock)
		var people := {}
		for nm in disp:
			if S.get("players", {}).has(nm) and (nm == my_name or not _hidden_from_me(nm)):
				people[nm] = disp[nm]
		map.decor.scenery.moved(people, clock)
	_redraw_roof()
	flyer_node.queue_redraw()
	hidden_node.queue_redraw()
	_warn_tick()
	hud.queue_redraw()
	var shown := _panels_key()
	if shown != panels_key:
		panels_key = shown
		panels.queue_redraw()


## The leaf roof is hundreds of pictures that stay put, so it is only drawn again when the screen has moved on
## to another step of the grid or a tree is shaking, falling or gone.
func _redraw_roof() -> void:
	var view := _view_rect()
	var from := (view.position / ROOF_STEP).floor() * ROOF_STEP
	var rect := Rect2(from, (view.end / ROOF_STEP).ceil() * ROOF_STEP - from)
	rect = rect.grow_individual(-ROOF_SPARE_SIDE, -ROOF_SPARE_UP, -ROOF_SPARE_SIDE, -ROOF_SPARE_DOWN)
	var key := [rect, map.decor.cut.hash(), map.decor.big.hash(), map.decor.gone.hash(), map.decor.now.hash()]
	if key != roof_key:
		roof_key = key
		roof_rect = rect
		canopy_node.queue_redraw()


## What the mouse is on: a stash to look into, an item in it, or an item on the ground.
func _update_pointing() -> void:
	pointed = {}
	if S.get("players", {}).has(my_name):
		var me_now: Dictionary = S.players[my_name]
		if me_now.down or Traps.tied(me_now):
			_close_crafting()
		elif table_id != 0:   # walked off, or the table is gone
			var table := _find_by_id(S.builds, table_id)
			if table.is_empty() or me_now.pos.distance_to(table.pos) > T.TABLE_MENU_RANGE:
				table_id = 0
	var was := looked_id
	looked_id = 0
	if S.is_empty() or not S.players.has(my_name) or admin_map or build_mode != "" or wheel_open or table_id != 0 or skill_ui.visible or drawing.is_open():
		return
	var me: Dictionary = S.players[my_name]
	var mouse := pointer_hud()
	var st := hover_stash(me.pos, pointer())
	if st.is_empty() and was != 0:   # stays open while the mouse is on the opened view, or on its way there
		st = _find_by_id(S.stashes, was)
		if not st.is_empty() and (me.pos.distance_to(st.pos) >= T.INTERACT_RANGE or not _stash_area(st).has_point(mouse)):
			st = {}
	if st.is_empty():
		pointed = point_at_ground(me.pos, pointer())
		if pointed.is_empty():
			for b in S.builds:   # a table under the mouse: E opens it, whatever lies around
				if b.kind == "crafting_table" and b.done and me.pos.distance_to(b.pos) < T.INTERACT_RANGE and Art.build_rect(b.pos, b.kind).has_point(pointer()):
					pointed = {"kind": "table", "id": b.id}
		return
	looked_id = st.id
	var cells := stash_view_cells(st, hud.size)
	for i in mini(st.items.size(), cells.size()):
		if cells[i].has_point(mouse):
			pointed = {"kind": "stash", "id": st.id, "i": i}


## Screen space from a stash's picture to its opened view.
func _stash_area(st: Dictionary) -> Rect2:
	var art := Art.build_rect(st.pos, st.get("kind", "leaf_stash"))
	var area: Rect2 = _world_to_hud() * art
	for r in stash_view_cells(st, hud.size):
		area = area.merge(r)
	return area.grow(12.0)


## New hit / miss / block / parry / guard break / dodge markers from the server become rising words.
func _collect_fx() -> void:
	if S.is_empty() or not S.has("fx"):
		return
	var mine := near_fx
	near_fx = []
	for f in S.fx + mine:
		if fx_seen.has(f.id):
			continue
		fx_seen[f.id] = true
		if not fx_ready:
			continue   # the first snapshot only marks what already happened
		var text := ""
		var col := Color.WHITE
		match f.kind:
			"charge": text = "HEAVY!"; col = Color("ff6b35")
			"hit": text = "-%d" % f.n; col = Color("ff6b6b")
			"heavy": text = "HEAVY -%d" % f.n; col = Color("ff3b30")
			"back": text = "BACK HIT -%d" % f.n; col = Color("ff9f1c")
			"miss": text = "miss"; col = Color(0.85, 0.85, 0.85)
			"block": text = "Block"; col = Color("7ec8ff")
			"parry": text = "PARRY!"; col = Color("ffe45e")
			"guardbreak": text = "GUARD BREAK!"; col = Color("ff9f1c")
			"dodge": text = "dodge"; col = Color.WHITE
			"immune": text = "immune"; col = Color("b8f0ff")
			"down": text = "DOWN!"; col = Color("ff3b30")
			"crack": text = "CRACK!"; col = Color("e0b072")
			"chop": text = "CHOP!"; col = Color("e0b072")
			"fall": text = "TIMBER!"; col = Color("e0b072")
			"bounce": text = "clunk"; col = Color(0.85, 0.85, 0.85)
			"rockfall": text = "CRUNCH!"; col = Color("c9c6b8")
			"rattle": text = "rattle!"; col = Color("fff3c4")
			"clank": text = "CLANK CLANK!"; col = Color("ffd166")
			"cluck": text = "SQUAWK!"; col = Color("fff3c4")
			"pinch": text = "PINCH!"; col = Color("ff6b6b")
			"snap": text = "SNAP!"; col = Color("ffd166")
		if Settings.get_value("access.colours") and col.r > 0.9 and col.g < 0.5:
			col = Color("ff8a00")   # red words turn orange
		var near_me: bool = disp.has(my_name) and disp[my_name].distance_to(f.pos) < 320.0
		if near_me:
			match f.kind:
				"hit": shake = maxf(shake, 3.0)
				"heavy", "back", "guardbreak": shake = maxf(shake, 7.0)
				"parry": shake = maxf(shake, 4.0)
				"charge", "crack", "chop", "mine": shake = maxf(shake, 2.0)
				"rockfall": shake = maxf(shake, 3.0)
				"fall": shake = maxf(shake, 3.0)
		if f.kind == "crash" and disp.has(my_name) and disp[my_name].distance_to(f.pos) < 700.0:
			shake = maxf(shake, 14.0)
		sounds.scape.on_fx(f)
		fall_view.on_fx(f)
		fire_view.on_fx(f)
		if text != "":
			floats.append({"text": text, "pos": f.pos, "color": col, "t0": clock})
	fx_ready = true
	if fx_seen.size() > 400:
		fx_seen.clear()


const WATER_TINT := Color(0.47, 0.71, 0.66)


## A body lying or drifting in the water (those standing and swimming are drawn by swim_view.gd).
func _draw_wading(p: Dictionary, at: Vector2) -> void:
	if map.water_dist(at) > 0.0 or p.has("drift") and map.in_water(at):
		Art.ellipse(self, Vector2(0, -2), 22, 9, Color(WATER_TINT, 0.55))


func _draw() -> void:
	if dedicated:
		return
	var view := _view_rect()
	if admin_map:
		_draw_far(view)
		return
	# `view` reaches far past the screen. What only has to look right is drawn from how far its own picture reaches.
	var screen := view.grow(-VIEW_MARGIN)
	map.waves = Settings.get_value("access.waves")
	map.draw(self, screen.grow(GROUND_REACH), clock, view)
	SwimView.swirls(self, screen)
	map.decor.scenery.draw_clouds(self, view, clock)
	map.decor.scenery.draw_prints(self, view, clock)
	if S.is_empty():
		return
	_draw_deck(view)
	for e in S.get("alarms", []):
		if view.grow(T.ALARM_MAX).has_point(e.pos):
			_draw_alarm(e)
	var near := view.grow(400.0)
	var here: Array = []   # the usable things near the screen
	for th in map.usable:
		if near.has_point(th.pos):
			here.append(th)
	for th in here:        # flat on the ground, under everyone
		match th.def.look:
			"spring":
				_local(th.pos)
				Art.spring(self, Vector2.ZERO, stock_left(th.key), int(map.stocks[th.key].portions), clock)
				_local(Vector2.ZERO)
			"water":
				_draw_place(th, "water_pool")
			"fishing":
				if stock_left(th.key) > 0:
					_draw_fish_spot(th.pos)
				else:
					_draw_place(th, "fish")
	var fishing: Dictionary = S.players.get(my_name, {})
	if fishing.get("act", "") == "fish":   # how far you can wander without losing the cast
		_local(map.thing("fish", fishing.act_target.id).stand)
		draw_arc(Vector2.ZERO, T.FISH_AREA, 0.0, TAU, 48, Color(1, 1, 1, 0.3), 2.0)
		_local(Vector2.ZERO)
	var share := _mat_share()
	for m in map.decor.mats_in(screen.grow(SPOT_REACH)):   # materials to pick up
		if Vines.on_tree(m):
			continue   # drawn on its trunk (island_decor.gd)
		var look := _breakable_look(m[0], m[1])
		var ready := _spot_ready(Vector2i(m[0]), m[2], share, m[1])
		if ready or (look != "" and S.picked.has(Vector2i(m[0])) and S.time - S.picked[Vector2i(m[0])] < T.MAT_REGROW_DAYS * T.DAY):
			_local(m[0])
			if look == "":
				Art.spot(self, Vector2.ZERO, m[1])
			else:
				_draw_breakable(look, m[0], ready)
			_local(Vector2.ZERO)
	var littered := screen.grow(SMALL_REACH)
	_draw_dug(littered)
	for c in S.corpses:
		var lies := Graves.where(self, c)
		if littered.has_point(lies):
			_local(lies)
			Art.survivor(self, Vector2.ZERO, c.color, 1.0, true, 0.0, 0.0, false, 0.0, clock, true)
			_local(Vector2.ZERO)
			Art.text(self, lies + Vector2(0, -30), c.name + " (died)", 11, Color(1, 1, 1, 0.8))
	for g in S.ground:
		if littered.has_point(g.pos) and not _concealed(g.pos):
			_local(g.pos)
			Art.ellipse(self, Vector2(0, 11), 11, 4, Art.SHADOW)
			if g.item.type == "branch":
				Art.spot(self, Vector2.ZERO, "branch")   # as big as the ones that grew there
			else:
				var wriggle := Vector2.ZERO
				if g.item.type == "lizard_tail" and S.time - float(g.item.get("landed", g.item.born)) < T.LIZARD_WRIGGLE_SECS:
					wriggle = Vector2(roundf(sin(clock * 22.0) * 1.5) * 2.0, 0)
				Art.item(self, wriggle, Art.pic(g.item), T.GROUND_ITEM_SCALE)
			if map.in_water(g.pos):   # lying on the bottom
				Art.ellipse(self, Vector2.ZERO, 17, 14, Color(WATER_TINT, 0.5))
			_local(Vector2.ZERO)
	# y-sorted props and survivors (only the ones near the screen)
	var things := []
	for th in map.landmarks + map.bags:
		if near.has_point(th.pos):
			things.append([th.pos.y, th.def.look, th])
	var mine: Vector2 = disp.get(my_name, Vector2.INF)
	for th in map.things:
		if map.D.get("wreck_parts", {}).has(th.get("name", "")) and near.has_point(th.pos):
			things.append([th.pos.y, "wreck_part", th])
	# trees stand up from their foot: far more of one below the screen can show than of one above it
	map.decor.gather(screen.grow_individual(TREE_REACH_SIDE, TREE_REACH_UP, TREE_REACH_SIDE, TREE_REACH_DOWN), things)
	for th in here:
		match th.def.look:
			"wreck":   # each piece of the plane is sorted on its own, so you can walk between them
				for piece in PlaneLayout.PIECES:
					var line: float = -200.0 if piece[0] == "shadow" else piece[3] * Art.PLANE_UNIT
					things.append([th.pos.y + line, "plane", th, piece])
				things.append([th.pos.y + 80, "crates", th])
	var wash: Dictionary = S.get("wash", {})
	wash_view.draw_ground(self, screen, (S.builds + S.stashes).map(func(b): return b.pos), Art.DEBRIS, clock)
	if wash.has("pos") and near.has_point(wash.pos):
		things.append([wash.pos.y, "washed", wash])
		if wash.heavy:
			things.append([wash.heavy_pos.y, "washed_heavy", wash])
	for st in S.stashes:
		if near.has_point(st.pos):
			if not _concealed(st.pos):
				things.append([st.pos.y, "stash", st])
			if st.get("owner", "") == my_name and map.decor.grass.covers(st.pos):
				things.append([st.pos.y + 200.0, "own_stash", st])
	for tg in map.decor.grass.patches_in(screen):
		if not screen.intersects(Rect2(tg.pos - Vector2(tg.rx + 40.0, tg.ry + 90.0), Vector2(tg.rx + 40.0, tg.ry + 90.0) * 2.0)):
			continue
		for row in map.decor.grass.rows(tg):
			things.append([row[0], "grass", tg, row[1]])
	for r in plants.values():
		if near.has_point(r.pos):
			things.append([r.pos.y, "plant", r])
	var built := screen.grow(BUILD_REACH)
	for b in S.builds:
		if (built.has_point(b.pos) or b.kind == "flag" and built.grow(T.FLAG_POLE).has_point(b.pos)) and not (not b.done and b.kind == "leaf_stash" and b.owner != my_name and _concealed(b.pos)):
			if b.kind == Roof.KIND and b.done:   # sorted by its front edge: it covers everything that stands under it
				things.append([b.pos.y + T.WALL_SIZE, "roof", b])
			else:   # a mat lies flat: under anybody who stands on it
				things.append([b.pos.y - (T.WALL_SIZE * 2.0 if b.kind == "mat" else 0.0), "build", b])
	for g in S.get("graves", []):
		if built.has_point(g.pos):
			things.append([g.pos.y - 0.5, "grave", g])
	for nm in S.players:
		var at: Vector2 = disp.get(nm, S.players[nm].pos)
		if near.has_point(at):
			things.append([_sort_y(at, mine), "player", nm])
	for e in seen:
		if near.has_point(anims[e.id].draw) and not Animals.is_parrot(e.kind) and not Roof.hides(self, anims[e.id].draw, mine):
			things.append([anims[e.id].draw.y, "animal", e])
	if build_mode != "":
		_draw_reach()   # on the ground, so trees and people stand over it
	things.sort_custom(func(a, b): return a[0] < b[0])
	for th in things:
		match th[1]:
			"trunk":
				map.decor.draw_trunk(self, th[2], mine)
			"decor_palm":
				map.decor.draw_wild_palm(self, th[2], clock, mine)
				_hanging(th[2])
			"berry_bush":
				var bush: Array = th[2]
				if not bush_hidden(bush[0]):
					_local(bush[0])
					Art.place(self, Vector2.ZERO, "berry_bush" if berries_on(Vector2i(bush[0])) > 0 else "berry_bush_empty")
					_local(Vector2.ZERO)
			"young":
				map.decor.draw_young(self, th[2], mine)
			"landmark":
				_local(th[2].pos)
				Art.landmark(self, th[2].kind, me_under(th[2].pos, mine))
				_local(Vector2.ZERO)
			"bag":
				_local(th[2].pos)
				Art.bag(self, S.bags.has(th[2].name))
				_local(Vector2.ZERO)
			"grass":   # one row of a patch: it shakes while someone moves through it
				var g: Dictionary = th[2]
				var shake := 0.0
				for nm in disp:
					if map.decor.grass.still_for(nm, clock) < 0.3 and absf(disp[nm].y - th[0]) < 26.0 and TallGrass.inside(g, disp[nm], 10.0):
						shake = roundf(sin(clock * 24.0 + th[0]) * 2.0)
				map.decor.grass.draw_row(self, g, th[3], shake)
				if grass_view.get(g.key, false):
					for k in [-2, -1, 0, 1, 2]:
						var foot := Vector2(g.pos.x + k * g.rx * 0.38 + 7.0 * sin(th[0] + k), th[0])
						if not TallGrass.inside(g, foot):
							continue
						_local(foot)
						var lick := 3.0 * sin(clock * 11.0 + foot.x)
						draw_colored_polygon(PackedVector2Array([Vector2(-9, -4), Vector2(lick, -28 - lick), Vector2(9, -4)]), Color(1.0, 0.45, 0.1, 0.85))
						draw_colored_polygon(PackedVector2Array([Vector2(-4, -4), Vector2(-lick * 0.5, -15), Vector2(4, -4)]), Color(1.0, 0.85, 0.3, 0.9))
					_local(Vector2.ZERO)
			"own_stash":
				_local(th[2].pos)
				draw_arc(Vector2(0, -6), 18.0, 0.0, TAU, 20, Color(1, 1, 1, 0.35), 1.5)
				_local(Vector2.ZERO)
			"wreck_part":
				_local(th[2].pos)
				Art.plane_piece(self, Vector2.ZERO, [map.D.wreck_parts[th[2].name], 0, 0, 0], false, clock)
				_local(Vector2.ZERO)
			"plane":
				_local(th[2].pos)
				Art.plane_piece(self, Vector2.ZERO, th[3], Fire.plane_smoulders(self), clock)
				_local(Vector2.ZERO)
			"washed":
				Art.washed_piece(self, th[2].pos, Washup.PIECES[th[2].piece], th[2].flip, th[2].angle)
			"washed_heavy":
				Washup._sprite(self, Art.DEBRIS.wing_sheet, th[2].heavy_pos, 2.0, th[2].flip, -th[2].angle)
			"crates":
				_local(th[2].pos)
				Art.wreck_crates(self, Vector2.ZERO, _wreck_left())
				_local(Vector2.ZERO)
			"stash":
				_local(th[2].pos)
				Art.stash(self, Vector2.ZERO, th[2].get("kind", "leaf_stash"))
				_draw_coating(th[2], th[2].get("kind", "leaf_stash"))
				_local(Vector2.ZERO)
			"plant":
				_local(th[2].pos)
				Plants.draw(self, th[2], mine)
				_local(Vector2.ZERO)
			"build":
				_draw_build(th[2])
			"roof":
				_draw_roof_panel(th[2], mine)
			"grave":
				_local(th[2].pos)
				graves.draw(th[2])
				_local(Vector2.ZERO)
			"animal":
				_draw_animal(th[2])
			"player":
				if _hidden_from_me(th[2]):
					continue
				var p: Dictionary = S.players[th[2]]
				var moving: bool = p.input.length() > 0.1 and not p.asleep
				var at: Vector2 = disp.get(th[2], p.pos)
				_local(at)
				var tied := Traps.tied(p)
				if th[2] == my_name and map.decor.grass.hides(my_name, at, clock):
					_local(Vector2.ZERO)
					continue   # drawn faded over the grass by hidden_node
				var pose := _pose(th[2], p, moving, tied)
				var lying: bool = p.asleep or tied or p.down and pose.is_empty()
				var wet := SwimView.draw(self, th[2], p, at, lying, moving, pose)
				if not wet:
					Art.survivor(self, Vector2.ZERO, p.color, p.face, lying, p.hurt, walk.get(th[2], 0.0), moving, 0.0, clock, false, p.down or tied, tied, pose)
					_draw_wading(p, at)
				_local(at)
				if not map.swimming(at):
					_draw_combat(p, Vector2.ZERO, pose)
				ChickenView.held(self, self, p, at)
				_local(at)
				if p.down and p.get("hand", 0.0) > 0.0:
					Art.raised_hand(self, Vector2.ZERO, p.color, clock)
				# a burning torch in the other slot shows too (the selected one is drawn in the hand)
				if not Chickens.carrying(p) and _fight_item(p) != "torch_lit" and p.slots.any(func(it): return it != null and it.type == "torch_lit"):
					Art.item(self, Vector2(-14.0 * p.face, -20), "torch_lit", 1.0)
				if p.act == "fish" and _held_type(p) != "flint_spear":   # a spear has no line
					Art.fishing_line(self, Vector2.ZERO, map.thing("fish", p.act_target.id).pos - at, p.act_t / p.act_len, clock)
				_local(Vector2.ZERO)
	if dbg_info:   # F1: what each animal is doing and how far it notices somebody walking or creeping
		for e in seen:
			var at: Vector2 = anims[e.id].draw
			draw_arc(at, T.NOTICE_WALK, 0.0, TAU, 48, Color(1, 0.8, 0.3, 0.35), 1.0)
			draw_arc(at, T.NOTICE_CREEP, 0.0, TAU, 32, Color(1, 0.4, 0.3, 0.5), 1.0)
			Art.text(self, at + Vector2(0, -26), e.st, 10)
	if build_mode != "":
		_draw_ghost()


func _draw_own_hidden() -> void:
	if S.is_empty() or not S.players.has(my_name):
		return
	var p: Dictionary = S.players[my_name]
	var at: Vector2 = disp.get(my_name, p.pos)
	if map.decor.grass.hides(my_name, at, clock):
		hidden_node.draw_set_transform(at)
		var tied := Traps.tied(p)
		var pose := _pose(my_name, p, false, tied)   # eating or working in the grass still moves
		Art.survivor(hidden_node, Vector2.ZERO, p.color, p.face, p.asleep or tied or p.down and pose.is_empty(), p.hurt, walk.get(my_name, 0.0), false, 0.0, clock, false, p.down or tied, tied, pose)
		ChickenView.held(self, hidden_node, p, at)


## Is my survivor behind the crown of something tall standing at `at`? Then it is drawn faint.
func me_under(at: Vector2, me: Vector2) -> bool:
	return me.y < at.y and me.y > at.y - 190.0 and absf(me.x - at.x) < 90.0


## Plank tiles and supports: only the squares on screen are looked at, however many the island has.
func _draw_deck(view: Rect2) -> void:
	if deck.is_empty():
		return
	var low := Bridge.cell(view.position)
	var high := Bridge.cell(view.end)
	var size := Vector2.ONE * T.WALL_SIZE
	var found := {"plank_floor": [], "plank_bridge": [], "bridge_support": []}
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			var c := Vector2i(x, y)
			var kind: int = deck.get(c, 0)
			if kind != 0:
				found["bridge_support" if kind == Bridge.SUPPORT else ("plank_bridge" if _wet_square(c) else "plank_floor")].append(Vector2(c) * T.WALL_SIZE)
	for art in found:   # one picture at a time, so the renderer draws each lot in one go
		var tex: Texture2D = Art.DECK_ART[art]
		for at in found[art]:
			var high_px: float = size.x * tex.get_height() / tex.get_width()   # a support stands taller than its square
			draw_texture_rect(tex, Rect2(at.x, at.y + size.y - high_px, size.x, high_px), false)


var _wet := {}   # square -> is it water (asked once: the island never changes)


func _wet_square(c: Vector2i) -> bool:
	if not _wet.has(c):
		_wet[c] = Bridge.wet(map, c)
	return _wet[c]


func _draw_alarm(e: Dictionary) -> void:
	_local(e.a)
	var to: Vector2 = e.b - e.a
	draw_line(Vector2(0, -8), to + Vector2(0, -8), Art.ROPE, 2.0)
	Art.alarm_part(self, Vector2.ZERO, "alarm_post")
	Art.alarm_part(self, to, "alarm_post")
	var count := maxi(3, int(to.length() / 17.0))   # hung close together
	for i in count:
		var at := to * ((i + 0.5) / count) + Vector2(0, -4)
		if e.quiet:
			Art.alarm_part(self, at, "alarm_moss")
		else:
			Art.alarm_part(self, at + Vector2(0, 0.0 if e.left > 0 else 6.0), "alarm_shell" if e.noise == "shell" else "alarm_can")
	_local(Vector2.ZERO)


func _draw_animal(e: Dictionary, ci: CanvasItem = null) -> void:
	if ci == null:
		ci = self
	var d: Dictionary = anims[e.id]
	var at: Vector2 = d.draw.round()
	var up := Vector2.ZERO
	if Animals.is_parrot(e.kind):
		up = Vector2(0, -T.PARROT_PERCH_UP * (1.8 if e.st == "fly" else 1.0))
	if not Animals.is_parrot(e.kind):
		_local(d.draw)
		Art.ellipse(self, Vector2(0, 1), 9, 3, Art.SHADOW)
		_local(Vector2.ZERO)
	var lizard: bool = e.kind == "lizard"
	if lizard and e.st == "sleep":
		return   # under its stone
	var tag := Animals.tag_of(e.kind, e.st)
	var t: float = clock - d.since
	if tag == "idle" or tag == "perch":
		var idle := Animals.idle_of(e.kind, e.id, t)
		tag = idle[0]
		t = idle[1]
	if e.kind == "crab" and (tag == "idle" or tag == "hide") and hash(e.id) % 2 == 1:
		tag += "_d"   # its look at you, for life: half the crabs have the tall eyes
	Animals.draw_frame(ci, Lizards.sheet(e.look, e.tail or e.st == "shed") if lizard else e.kind, tag, t, at + up, e.face)
	if e.kind == "chicken" and e.st == "sleep":
		ci.draw_set_transform(Vector2.ZERO)
		ChickenView.zed(ci, at, clock + e.id)


func _build_art(b: Dictionary) -> String:
	if b.kind == "snare" and b.done and not b.get("armed", false):
		return "snare_sprung"
	return "campfire_out" if b.kind == "campfire" and b.done else b.kind   # the flames are drawn over the ring


## Somebody under a roof that I am not under, but close enough to see, is drawn over it.
func _sort_y(at: Vector2, mine: Vector2) -> float:
	var group := Roof.group_at(self, at)
	if group < 0 or group == Roof.group_at(self, mine):
		return at.y
	var front := at.y
	for b in Roof.data(self).cells[Roof.square(at)]:
		front = maxf(front, b.pos.y + T.WALL_SIZE + 0.5)
	return front


## A finished roof panel: see-through for me if it is part of the roof I stand under, shaking while it creaks.
func _draw_roof_panel(b: Dictionary, mine: Vector2) -> void:
	var under := Roof.group_at(self, mine) == Roof.group_at(self, b.pos - Vector2.ONE)
	var shake := Vector2(roundf(sin(clock * 40.0) * 1.5), 0) if b.has("fall") else Vector2.ZERO
	_local(b.pos + shake)
	Roof.draw(self, Vector2.ZERO, Color(1, 1, 1, 0.35) if under else Color.WHITE, Roof.look(self, b.pos))
	Improve.draw(self, self, b, Color(1, 1, 1, 0.35) if under else Color.WHITE)
	if b.has("fit"):
		Building.draw_started(self, b)
	_local(Vector2.ZERO)


## A finished campfire or wall, or an outline that fills in as materials go into it.
func _draw_build(b: Dictionary) -> void:
	if b.done and b.kind == "grave_marker":
		return   # drawn with its mound (graves.gd)
	_local(b.pos)
	if b.done and b.kind == "flag":
		flags.draw(b, clock)
	elif b.done and b.kind == "chicken_pen":
		ChickenView.pen(self, b)
	elif b.done:
		Improve.draw_under(self, b)
		var under: bool = b.kind == "leaf_shade" and disp.get(my_name, Vector2.INF).distance_to(b.pos) < T.SHADE_REACH
		if b.kind == Gate.KIND:
			BuildArt.gate(self, self, b, Vector2.ZERO, Gate.is_open(b), Gate.tied(b), Gate.cut(b))
		elif BuildArt.uses(self, b.kind):
			BuildArt.wall(self, self, b, Vector2.ZERO)
		elif b.kind == Stockpile.KIND:
			BuildArt.put_at(self, b.kind, b.kind + "_part_branch_1")   # the back rail; the front one goes over the pieces
		elif b.kind == "bed":
			BuildArt.bed(self, b)
		else:
			Art.build(self, Vector2.ZERO, _build_art(b), Color(1, 1, 1, 0.45) if under else Color.WHITE)
		if b.kind == "campfire" and b.out and b.get("tinder", false):
			Art.spot(self, Vector2(0, -2), "tinder")
		_draw_coating(b, b.kind)
		Improve.draw(self, self, b)
		if b.kind == "campfire":
			fire_view.ground(self, b, clock)
			Improve.draw_above(self, b)
		if b.has("fit"):
			Building.draw_started(self, b)
		if b.kind == "crafting_table":
			_draw_table_top(b)
		if b.kind == Stockpile.KIND:
			Art.stocked(self, b.get("items", []))
			BuildArt.put_at(self, b.kind, b.kind + "_part_branch_2")
		if b.kind == "snare" and b.get("prey", false):
			Animals.draw_frame(self, "chicken", "dead", 0.0, b.pos, 1.0)
			_local(b.pos)
		elif b.kind == "snare" and b.get("bait", false):
			Art.item(self, Vector2(0, -2), "berries", 0.6)
	elif Craft.def(b.kind).has("item"):   # a small thing: its own picture as a yellow ghost, filling in
		Art.half_made(self, Vector2.ZERO, b.kind, b.cost, b.need, 2.0 / 1.15)
	else:
		if Building.on_grid(b.kind):   # the square it will stand on, to line the next one up
			draw_rect(Rect2(Vector2.ONE * -T.WALL_SIZE / 2.0, Vector2.ONE * T.WALL_SIZE), Color(1, 0.95, 0.7, 0.35), false, 1.0)
		if Craft.def(b.kind).has("deck"):
			draw_rect(Rect2(Vector2.ONE * -T.WALL_SIZE / 2.0, Vector2.ONE * T.WALL_SIZE), Color(1, 0.95, 0.7, 0.35), false, 1.0)
		if b.has("a"):
			draw_dashed_line(b.a - b.pos, b.b - b.pos, Color(1, 0.95, 0.7, 0.8), 2.0, 6.0)
		if BuildArt.uses(self, b.kind):
			BuildArt.started(self, self, b, Vector2.ZERO, b.kind, b.cost, b.need)
		elif b.kind == Roof.KIND:
			Roof.draw_outline(self, self, b)
		elif b.kind in ["seat", "mat", "bed", Stockpile.KIND]:
			BuildArt.home_started(self, b)
		else:
			Art.build_layer(self, Vector2.ZERO, b.kind, b.kind + "_outline", Color(1, 1, 1, 0.6))
			for part in build_parts(b):
				Art.build_layer(self, Vector2.ZERO, b.kind, part)
	_local(Vector2.ZERO)


## What lies on a crafting table: the parts, and above them what it has made and nobody has picked up.
func _draw_table_top(b: Dictionary) -> void:
	var on: Array = b.get("on", [])
	for i in on.size():
		Art.item(self, Vector2((i - (on.size() - 1) / 2.0) * 12.0, -18), Art.pic(on[i]), 0.8)
	var ready: Array = b.get("ready", [])
	for i in ready.size():
		Art.item(self, Vector2((i - (ready.size() - 1) / 2.0) * 18.0, -34 + sin(clock * 3.0 + i) * 2.0), Art.pic(ready[i]), 1.1)


## Clay and resin on a wall.
func _draw_coating(e: Dictionary, kind: String) -> void:
	if Fire.clayed(self, e):
		Art.coating(self, kind, "clay")
	if e.get("resin", false):
		Art.coating(self, kind, "resin")


## How far from my feet the blueprint in hand can be put down: the server's circle, drawn in square pixels.
func _draw_reach() -> void:
	var me: Dictionary = S.players.get(my_name, {})
	if me.is_empty():
		return
	var mid: Vector2 = disp.get(my_name, me.pos).snapped(Vector2.ONE * REACH_PIXEL)
	var strips := reach_strips(T.BUILD_REACH)
	for s in strips:   # s = (y of the row, half its width)
		draw_rect(Rect2(mid + Vector2(-s.y, s.x), Vector2(s.y * 2.0, REACH_PIXEL)), Color(1.0, 0.95, 0.7, 0.05))
	for c in reach_edge(T.BUILD_REACH):
		if posmod(int(floorf((c.angle() + PI) / TAU * 72.0)), 3) != 2:   # gaps, like a line pegged out on the ground
			draw_rect(Rect2(mid + c - Vector2.ONE * REACH_PIXEL * 0.5, Vector2.ONE * REACH_PIXEL), Color(1.0, 0.95, 0.7, 0.45))


const REACH_PIXEL := 4.0


## The circle of radius `r` as rows of pixels. -> [(top of the row, half width)]
static func reach_strips(r: float) -> Array:
	var out := []
	var y := -ceilf(r / REACH_PIXEL) * REACH_PIXEL
	while y < r:
		var mid := y + REACH_PIXEL * 0.5
		if absf(mid) < r:
			out.append(Vector2(y, snappedf(sqrt(r * r - mid * mid), REACH_PIXEL)))
		y += REACH_PIXEL
	return out


## The pixels of its rim, from both directions so there are no holes. -> their middles
static func reach_edge(r: float) -> Array:
	var out := {}
	var half := Vector2.ONE * REACH_PIXEL * 0.5
	var k := -ceilf(r / REACH_PIXEL)
	while k * REACH_PIXEL < r:
		var u := k * REACH_PIXEL + half.x
		if absf(u) < r:
			var v := floorf(sqrt(r * r - u * u) / REACH_PIXEL) * REACH_PIXEL + half.x
			for side in [-1.0, 1.0]:
				out[Vector2(u, v * side)] = true
				out[Vector2(v * side, u)] = true
		k += 1.0
	return out.keys()


# The look of what you are about to put down (docs/art-direction.md: light, shape and pose, never red against
# green alone). -> [can stand, can't]; the second pair is for "Colorblind colours".
const GHOST_TINT := [Color(0.95, 1.3, 0.9, 0.85), Color(0.45, 0.12, 0.12, 0.7)]
const GHOST_TINT_BLUE := [Color(0.75, 1.0, 1.35, 0.85), Color(0.5, 0.27, 0.03, 0.7)]
const GHOST_TIP := 14.0          # degrees a thing that can't stand tips over, round its foot
const GHOST_LEAN_TIME := 0.1     # seconds to get there; at once with Calm effects
const RING_REFUSED := [Color(1.0, 0.35, 0.35), Color("e05a00")]   # [usual, Colorblind colours]
const RING_HAPPY := [Color(0.45, 1.0, 0.45), Color("3d8fe0")]
const RING_POOR := Color(1.0, 0.85, 0.2)
const SEEDLING_ALPHA := 0.85

var ghost_lean := 0.0            # 0 upright .. 1 fully tipped
var ghost_lean_at := 0.0


static func ghost_tint(ok: bool) -> Color:
	var pair: Array = GHOST_TINT_BLUE if Settings.get_value("access.colours") else GHOST_TINT
	return pair[0 if ok else 1]


## Whether this one tips over when it can't go there. Flat things only go dark.
static func ghost_tips(kind: String, ok: bool) -> bool:
	return not ok and not Craft.def(kind).has("deck")


## Can what `me` is building go at `at`? For a line, its second end once the first is set.
func ghost_ok(me: Dictionary, kind: String, at: Vector2) -> bool:
	var paid := Debug.on(me, "ap") or Debug.on(me, "free")
	if not (paid or Craft.points(self, kind) <= maxi(0, shown_points())):
		return false
	if not Craft.def(kind).has("line"):
		return place_error(me, kind, at) == ""
	if line_from.is_finite():
		return Traps.line_error(self, me, line_from, at) == ""
	return me.pos.distance_to(at) <= T.BUILD_REACH and map.walkable(at)


## The outline under the mouse while building: upright and bright where it can go, dark and tipping where it can't.
func _draw_ghost() -> void:
	var me: Dictionary = S.players.get(my_name, {})
	if me.is_empty():
		return
	if build_mode != "plant" and not Building.offered(self, build_mode):   # the switch was thrown meanwhile
		build_mode = ""
		return
	if build_mode == "plant":
		_draw_plant_ghost(me)
		return
	var line: bool = Craft.def(build_mode).has("line")
	var at := pointer() if line else snap_build(build_mode, pointer())
	var ok := ghost_ok(me, build_mode, at)
	var tint := ghost_tint(ok)
	if line and line_from.is_finite():
		_local(line_from)
		draw_polyline(ghost_line(at - line_from, ok), Color(tint, 0.9), 2.0)
		Art.alarm_part(self, Vector2.ZERO, "alarm_post")
	var target := 1.0 if ghost_tips(build_mode, ok) else 0.0
	var step := 1.0 if Settings.get_value("access.calm") else (clock - ghost_lean_at) / GHOST_LEAN_TIME
	ghost_lean = move_toward(ghost_lean, target, step)
	ghost_lean_at = clock
	var foot := Vector2(0, Art.BUILD_FOOT.get(build_mode, 6.0))
	draw_set_transform(at + foot, deg_to_rad(GHOST_TIP) * smoothstep(0.0, 1.0, ghost_lean))
	if BuildArt.uses(self, build_mode):
		BuildArt.put(self, -foot, build_mode + BuildArt.shape(self, at), tint)
	else:
		Art.build(self, -foot, build_mode, tint)
	if build_mode == "chicken_pen":
		Art.build_layer(self, -foot, build_mode, "chicken_pen_front", tint)
	_local(Vector2.ZERO)


## The alarm line to be strung: tight where it's allowed, sagging where it isn't. From its first end.
static func ghost_line(to: Vector2, ok: bool) -> PackedVector2Array:
	var out := PackedVector2Array()
	var sag := 0.0 if ok else clampf(to.length() * 0.18, 8.0, 28.0)
	for i in 13:
		var k := i / 12.0
		out.append(to * k + Vector2(0, sag * 4.0 * k * (1.0 - k)))
	return out


## The preview of a plant: which seedling and what ring. Flat on the ground where it can't go; else standing tall
## or drooping for what you know about it (only after you have grown one of its kind to full), plain otherwise.
func plant_look(me: Dictionary, kind: String, at: Vector2, ok: bool) -> Dictionary:
	var strong := 1 if Settings.get_value("access.colours") else 0
	if not ok:
		return {"art": "sprout_flat", "ring": RING_REFUSED[strong]}
	if kind != "strange" and me.get("learned", {}).has(kind):
		var mood := Plants.mood(self, kind, at)
		if mood == Plants.HAPPY:
			return {"art": "sprout_good", "ring": RING_HAPPY[strong]}
		if mood == Plants.SAD:
			return {"art": "sprout_poor", "ring": RING_POOR}
	return {"art": "sprout", "ring": Color.WHITE}


## Where the plant would go: the seedling says it by its pose, the ring under it by its colour.
func _draw_plant_ghost(me: Dictionary) -> void:
	var at := pointer().round()
	var item := _held_type(me)
	var kind := Plants.kind_of(item)
	var paid := Debug.on(me, "ap") or Debug.on(me, "free")
	var ok := kind != "" and (paid or Craft.points(self, "plant") <= maxi(0, shown_points())) and Plants.place_error(self, me, at, item) == ""
	var look := plant_look(me, kind, at, ok)
	_local(at)
	draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 24, look.ring, 2.0)
	var tex: Texture2D = Art.PLANT_ART[look.art]
	var size := tex.get_size() * 2.0
	draw_texture_rect(tex, Rect2(Vector2(-size.x / 2.0, 6.0 - size.y).round(), size), false, Color(1, 1, 1, SEEDLING_ALPHA))
	_local(Vector2.ZERO)


## Firelight: a faint warm glow. In the dark the light itself comes from night.gd, so this turns down.
func _draw_glow() -> void:
	if S.is_empty():
		return
	var night := Night.darkness(S)
	var near := _view_rect().grow(T.FIRE_LIGHT)
	for b in S.builds:
		var r := Fire.light_radius(b)
		if r > 0.0 and near.has_point(b.pos):
			if b.kind == "campfire" and not b.get("out", true) and not Fire.burning(b):   # it flares and sinks with the flames
				r = lerpf(T.FIRE_LOW_LIGHT, T.FIRE_BIG_LIGHT, fire_view.size.get(b.id, 0.0))
			var cosy: bool = b.kind == "campfire" and Home.level(int(b.get("home", 0))) >= T.HOME_HUNGER_FROM
			_glow(b.pos + Vector2(0, -8), r, night, b.id, Color(1.0, 0.86, 0.68) if cosy else Color.WHITE)
	for st in S.stashes:
		if Fire.burning(st) and near.has_point(st.pos):
			_glow(st.pos + Vector2(0, -8), Fire.light_radius(st), night, st.id)
	for g in S.ground:
		if g.item.type == "torch_lit" and near.has_point(g.pos):
			_glow(g.pos, T.TORCH_LIGHT, night, g.id)
	for nm in S.players:
		var p: Dictionary = S.players[nm]
		var at: Vector2 = disp.get(nm, p.pos)
		if near.has_point(at) and not Chickens.carrying(p) and p.slots.any(func(it): return it != null and it.type == "torch_lit") and not _hidden_from_me(nm):
			_glow(at + Vector2(0, -18), T.TORCH_LIGHT, night, nm.hash() % 100)


func _glow(at: Vector2, radius: float, night: float, seed_: int, warm := Color.WHITE) -> void:
	var r: float = radius * (1.0 + 0.04 * sin(clock * 9.0 + seed_) + 0.025 * sin(clock * 23.0))
	glow_node.draw_texture_rect(glow_tex, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(warm, lerpf(0.16, T.GLOW_NIGHT, night)))


## Zoomed out: the plain map, and only you on it.
func _draw_far(view: Rect2) -> void:
	map.draw_overview(self, view, zoom_now)
	if admin_on():
		_draw_far_people()
	if disp.has(my_name):
		draw_set_transform(disp[my_name], 0.0, Vector2.ONE / zoom_now)
		draw_circle(Vector2.ZERO, 7.0, Color.BLACK)
		draw_circle(Vector2.ZERO, 5.0, Color("ff5d73"))
		draw_set_transform(Vector2.ZERO)


## Admin mode only: everyone else on the zoomed-out map. Survivors in their own colour, bots square, sleepers faint.
func _draw_far_people() -> void:
	for nm in S.players:
		if nm == my_name:
			continue
		var p: Dictionary = S.players[nm]
		var at: Vector2 = disp.get(nm, p.pos)
		var fade := 0.45 if p.asleep else 1.0
		var col := Color(p.color, fade)
		draw_set_transform(at, 0.0, Vector2.ONE / zoom_now)
		if p.get("bot", false):
			draw_rect(Rect2(-6, -6, 12, 12), Color(0, 0, 0, fade))
			draw_rect(Rect2(-4, -4, 8, 8), col)
		else:
			draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, fade))
			draw_circle(Vector2.ZERO, 4.0, col)
		draw_string(ThemeDB.fallback_font, Vector2(9, 4), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, fade))
		draw_set_transform(Vector2.ZERO)


## Whoever may switch admin mode on: the host of an island, and admins.
func may_admin() -> bool:
	return is_host or is_admin


## Is admin mode on for this screen? The host's copy of the island says so (p.admin_mode).
func admin_on() -> bool:
	return may_admin() and S.get("players", {}).get(my_name, {}).get("admin_mode", false)


## Zooming out past the three views, and the admin map with its teleport, are for admin mode.
func can_zoom() -> bool:
	return admin_on()


## The mouse wheel over the island. A touchpad sends parts of a notch in `factor`.
func zoom_wheel(dir: int, factor: float, now: int) -> void:
	if now - _notched > ZOOM_PAUSE or _notches * dir < 0.0:
		_notches = 0.0
	_notched = now
	_notches += dir * (factor if factor > 0.0 else 1.0)
	# an admin looking over the whole island keeps one step a notch
	var need := 1.0 if zoom_target < T.ZOOM_OUT - 0.001 else float(ZOOM_NOTCHES)
	if absf(_notches) >= need - 0.001:
		_notches = 0.0
		zoom_step(dir)


## One step of the view (- and =, or enough of the wheel): the next of the three views. Admins go on outwards from OUT
## over the land, as far as ADMIN_ZOOM_FAR. On the admin map the same keys zoom the map.
func zoom_step(dir: int) -> void:
	var z := zoom_target
	if dir > 0:
		if z < T.ZOOM_OUT - 0.001:
			z *= ZOOM_STEP
			if z >= T.ZOOM_OUT * 0.97:
				z = T.ZOOM_OUT
		else:
			z = T.ZOOM_NORMAL if z < T.ZOOM_NORMAL - 0.001 else T.ZOOM_IN
	elif z > T.ZOOM_OUT + 0.001:
		z = T.ZOOM_NORMAL if z > T.ZOOM_NORMAL + 0.001 else T.ZOOM_OUT
	elif can_zoom():
		z /= ZOOM_STEP
	_set_zoom(z)


## The zoom at which the whole island fits on the screen.
func _zoom_whole() -> float:
	var room: Vector2 = get_viewport_rect().size / (map.bounds.size * 1.08)
	return minf(room.x, room.y)


func _set_zoom(z: float) -> void:
	if admin_map:
		zoom_target = clampf(z, _zoom_whole(), maxf(_zoom_whole(), ZOOM_MAP_MAX))
	else:
		zoom_target = clampf(z, T.ADMIN_ZOOM_FAR if can_zoom() else T.ZOOM_OUT, T.ZOOM_IN)


## Glide to the wanted zoom. The camera stays on you over the land. On the admin map it slides towards the middle
## of the island as you zoom out, so the whole of it fits at the far end.
func _zoom_tick(dt: float, me: Vector2) -> void:
	var admin := can_zoom()
	if not admin:
		dbg_info = false
		if zoom_admin or admin_map or zoom_target < T.ZOOM_OUT - 0.001:
			admin_map = false
			zoom_target = ZOOM_PLAY
			zoom_now = ZOOM_PLAY   # no gliding over the island on the way down
	zoom_admin = admin
	zoom_now = exp(lerpf(log(zoom_now), log(zoom_target), 1.0 - exp(-ZOOM_GLIDE * dt)))
	if absf(zoom_now - zoom_target) < zoom_target * 0.002:
		zoom_now = zoom_target
	cam.zoom = Vector2(zoom_now, zoom_now)
	var f := clampf((1.0 / zoom_now - 1.0 / T.ZOOM_OUT) / (1.0 / _zoom_whole() - 1.0 / T.ZOOM_OUT), 0.0, 1.0)
	cam.position_smoothing_enabled = not admin_map
	cam.position = me.lerp(map.bounds.get_center(), f) if admin_map else me


## The coconuts on a palm that grows here: as many as can be picked, swinging with its leaves and with each chop.
func _hanging(t: Array) -> void:
	var key := Vector2i(t[0])
	var n := coconuts_of(t)
	if n <= 0 or map.decor.now.get(key, {}).get("gone", false):
		return
	var art: Dictionary = PalmArt.PALMS[PalmArt.picture(t[2], t[0])]
	var sway := Vector2(art.sway[map.decor.palm_frame(t[3], clock)], 0)
	var hit: float = clock - fall_view.shaken_at.get(key, -1000.0)
	var nut: Rect2 = PalmArt.LITTLE_NUT if art.small else PalmArt.NUT
	for i in mini(n, art.nuts.size()):
		var at: Vector2 = t[0] + (art.nuts[i] + sway) * 2.0
		if hit < T.COCONUT_JIGGLE_SECS:
			at.x += roundf(sin(hit * (38.0 + i * 7.0) + i * 2.4) * 1.5) * 2.0
		draw_texture_rect_region(PalmArt.ATLAS, Rect2(at - (nut.size * 0.5).floor() * 2.0, nut.size * 2.0), nut)


## Is this survivor hidden from me by the leaves? Under the trees you only see people inside your own circle.
func _hidden_from_me(nm: String) -> bool:
	if nm == my_name:
		return false
	var pos: Vector2 = disp.get(nm, S.players[nm].pos)
	# Off my screen: nothing of them is drawn, and asking about the leaves over them would work out land far away
	# in the middle of a frame.
	if not _view_rect().grow(T.FIRE_LIGHT).has_point(pos):
		return true
	var mine: Vector2 = disp.get(my_name, Vector2.INF)
	if Roof.hides(self, pos, mine):
		return true
	if map.decor.grass.hides(nm, pos, clock) and mine.distance_to(pos) > T.GRASS_SEE:
		return true
	if not map.decor.under_canopy(pos + Vector2(0, -16)):
		return false
	return mine.distance_to(pos) > reveal_radius * reveal + 6.0


## Draw the next things around `at` instead of around the world origin. The island is huge, and far from (0, 0) the
## engine's polygon triangulator can reject small shapes (the coordinates lose precision): drawing near the origin is safe.
func _local(at: Vector2) -> void:
	draw_set_transform(at)


## What the camera sees, in world units (plus a margin).
func _view_rect() -> Rect2:
	var c: Vector2 = cam.get_screen_center_position()
	var half: Vector2 = get_viewport_rect().size / cam.zoom * 0.5
	return Rect2(c - half, half * 2.0).grow(VIEW_MARGIN)


## A berry patch, a drinking pool or a fished-out spot: one picture when there is something, another when not.
func _draw_place(th: Dictionary, art: String) -> void:
	_local(th.pos)
	Art.place(self, Vector2.ZERO, art if stock_left(th.key) > 0 else art + "_empty")
	_local(Vector2.ZERO)


## A fishing spot: bubbling water by the shore (no pier), with rings where the fish are.
func _draw_fish_spot(at: Vector2) -> void:
	var f := int(clock * 4.0) % 4
	draw_texture_rect_region(Art.FISH_SPOT, Rect2((at - Vector2(48, 24)).round(), Vector2(96, 48)), Rect2(f * 48, 0, 48, 24))


## What a survivor's body is doing on this screen (pose.gd), or {} while lying down.
func _pose(nm: String, p: Dictionary, moving: bool, tied: bool) -> Dictionary:
	if not p.down:
		fell.erase(nm)
		stood[nm] = clock
	elif not fell.has(nm):   # seen going down: play the fall (not for someone already down when they come into view)
		fell[nm] = clock if clock - stood.get(nm, -9.0) < 0.25 else -9.0
	if p.asleep or tied:
		return {}
	var fall := -1.0
	if p.down:
		var k: float = (clock - fell[nm]) / FALL_SECS
		if k >= 1.0:
			return {}
		fall = k
	var frame := int(fmod(walk.get(nm, 0.0) / 4.0, 4.0)) if moving else 0
	if nm == my_name and crouched_now() != bool(p.get("sneaking", false)):   # your own pose changes at once
		p = p.duplicate()
		p["sneaking"] = crouched_now()
	return Pose.of(p, moving, frame, clock, _fight_item(p) != "", fall)


## Placeholder combat visuals everyone sees: the wind-up wedge, the guard shield, the step streak.
func _draw_combat(p: Dictionary, at: Vector2, pose := {}) -> void:
	if p.asleep or p.down:
		return
	if p.get("band", "") != "":   # across the forehead, with its feather at the back
		var head: Vector2i = pose.upper + pose.get("head", Vector2i.ZERO) if not pose.is_empty() else Vector2i.ZERO   # crouching, bending and running move both
		var on := at + Vector2(head.x * 2.0 * p.face, head.y * 2.0 - 30.0)
		var tone: Color = T.BAND_COLORS[p.band]
		draw_rect(Rect2(on + Vector2(-6, 0), Vector2(12, 3)), tone)
		draw_rect(Rect2(on + Vector2(-8 if p.face > 0 else 6, -6), Vector2(2, 7)), tone)
	_draw_dust(p, at)
	var held := "" if Chickens.carrying(p) else _fight_item(p)   # everyone sees what you have in your hand
	var in_hand = p.slots[_sel(p)] if held != "" and _sel(p) >= 0 else null
	var mended: bool = in_hand != null and in_hand.type == held and int(in_hand.get("mends", 0)) > 0
	if held == "lizard" and in_hand != null and p.cs != "throw":   # alive in the hand
		var hand := Vector2(14.0 * p.face, -12)
		if not pose.is_empty():
			var h: Vector2i = Pose.hand(pose)
			hand = Vector2((h.x * 2.0 - 11.0) * p.face, h.y * 2.0 - 33.0)
		var body: Vector2 = disp.get(p.name, p.pos)
		Animals.draw_frame(self, Lizards.sheet(Lizards.look_of(in_hand), Lizards.tailed(in_hand, S.time)), "held", clock, body + hand + Vector2(0, 8), p.face)   # draw_frame sets its own transform
		_local(body)
		held = ""
	elif held == "lizard_tail" and in_hand != null:
		held = Art.pic(in_hand)
	if p.cs == "throw":   # drawn back over the shoulder, further as it gets ready
		var drawn := clampf(p.cs_t / maxf(p.cs_len, 0.01), 0.0, 1.0)
		Art.held(self, at + Vector2(0, -34) - p.aim * (6.0 + 12.0 * drawn), held, p.face, 1.1, false, mended)
	elif held != "":
		var spot := Vector2(14.0 * p.face, -12)
		if not pose.is_empty():   # in the hand, wherever the pose has it
			var h: Vector2i = Pose.hand(pose)
			spot = Vector2((h.x * 2.0 - 11.0) * p.face, h.y * 2.0 - 33.0)
		Art.held(self, at + spot, held, p.face, 0.65 if p.act == "eat" else 1.0, true, mended)
	if not sky.on():
		_draw_signs(self, p, at)


## In the dark the fight signs are drawn again above it, on their own layer (night.gd). Anything else that
## must warn in the dark (a boar's charge path) can be drawn here too.
func _draw_signs_above(ci: CanvasItem) -> void:
	if S.is_empty():
		return
	for nm in S.players:
		var p: Dictionary = S.players[nm]
		if p.asleep or p.down or _hidden_from_me(nm):
			continue
		var at: Vector2 = disp.get(nm, p.pos)
		if nm == my_name and map.decor.grass.hides(nm, at, clock):
			continue
		ci.draw_set_transform(at)   # near the origin, as _local does
		_draw_signs(ci, p, Vector2.ZERO)
		ci.draw_set_transform(Vector2.ZERO)


## The wind-up wedge, the shield, the step streak, the dizzy stars and the swing itself.
func _draw_signs(ci: CanvasItem, p: Dictionary, at: Vector2) -> void:
	var c := at + Vector2(0, -18)
	var aim: Vector2 = p.aim
	var a0 := aim.angle()
	var w := _weapon(p)
	var dashing_charge := charging(p)   # a dash mid-charge: the wedge stays up, so it can still be read
	var held: float = p.charge + p.cs_t if dashing_charge else p.cs_t
	match "wind" if dashing_charge else p.cs:
		"wind":
			# The wedge is the hit area. Its fill grows from you to the edge as the strike gets ready;
			# red and pulsing = a charged heavy. The little weapon marks where the hit will land.
			var half := deg_to_rad(w.arc) * 0.5
			var k := 1.0 if p.heavy else clampf(held / maxf(w.wind, 0.01), 0.0, 1.0)
			var col := Color(1.0, 0.3, 0.15) if p.heavy else Color(1.0, 0.93, 0.6)
			var pulse := (0.5 if Settings.get_value("access.calm") else 0.5 + 0.5 * sin(clock * 22.0)) if p.heavy else 0.0
			if Settings.get_value("access.colours") and p.heavy:
				col = Color(1.0, 0.55, 0.0)
			var fill_r: float = w.reach * k
			var pts := PackedVector2Array([c])
			for i in 9:
				pts.append(c + Vector2.from_angle(a0 - half + half * 2.0 * i / 8.0) * fill_r)
			ci.draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.25 + 0.2 * pulse))
			ci.draw_arc(c, w.reach, a0 - half, a0 + half, 12, Color(col.r, col.g, col.b, 0.5 + 0.4 * pulse), 3.0 if p.heavy else 2.0)
			if p.heavy:   # its own shape, not only its own colour: a second rim with teeth
				ci.draw_arc(c, w.reach + 6.0, a0 - half, a0 + half, 12, Color(col.r, col.g, col.b, 0.9), 2.0)
				for i in 5:
					var tooth := Vector2.from_angle(a0 - half + half * 2.0 * i / 4.0)
					ci.draw_line(c + tooth * w.reach, c + tooth * (w.reach + 11.0), Color(col.r, col.g, col.b, 0.9), 3.0)
			ci.draw_line(c, c + Vector2.from_angle(a0 - half) * w.reach, Color(col.r, col.g, col.b, 0.35), 1.5)
			ci.draw_line(c, c + Vector2.from_angle(a0 + half) * w.reach, Color(col.r, col.g, col.b, 0.35), 1.5)
			if not p.heavy and held > 0.2 and p.get("want_strike", true):   # how close the heavy is
				var charge := clampf(held / p.get("heavy_hold", T.HEAVY_HOLD), 0.0, 1.0)
				ci.draw_arc(at + Vector2(0, -18), 18.0, -PI / 2.0, -PI / 2.0 + TAU * charge, 24, Color(1.0, 0.55, 0.2, 0.9), 3.0)
			var hold_item := _fight_item(p)
			if T.WEAPONS.has(hold_item):
				Art.item(ci, c + aim * (w.reach * 0.6) - Vector2(0, 2), hold_item, 1.1)
			else:
				ci.draw_circle(c + aim * (w.reach * 0.6), 5.0, Color(1, 0.85, 0.7))
			var since_charged: float = held - p.get("heavy_hold", T.HEAVY_HOLD)
			if p.heavy and since_charged < 0.3:   # the "charged!" burst
				var bk := maxf(since_charged, 0.0) / 0.3
				ci.draw_arc(at + Vector2(0, -18), 14.0 + bk * 40.0, 0.0, TAU, 24, Color(1.0, 0.45, 0.2, 1.0 - bk), 4.0)
		"guard":
			var half := deg_to_rad(guard_arc(p)) * 0.5
			var ready: bool = p.guard_t <= T.PARRY_WINDOW   # bright while a hit would be a parry
			ci.draw_arc(c, 26.0, a0 - half, a0 + half, 14, Color(1, 0.95, 0.5, 0.95) if ready else Color(0.45, 0.75, 1.0, 0.85), 5.0)
			if ready:   # and by shape: the ends of the shield hook outwards
				for end in [a0 - half, a0 + half]:
					ci.draw_line(c + Vector2.from_angle(end) * 22.0, c + Vector2.from_angle(end) * 38.0, Color(1, 0.95, 0.5), 3.0)
		"stagger":
			for i in 3:
				ci.draw_circle(at + Vector2(0, -44) + Vector2(cos(clock * 9.0 + i * 2.1) * 12.0, sin(clock * 9.0 + i * 2.1) * 4.0), 2.5, Color("ffe45e"))
	if p.swing > 0.0:   # the hit itself
		var half := deg_to_rad(w.arc) * 0.5
		ci.draw_arc(c, w.reach * 0.85, a0 - half, a0 + half, 12, Color(1, 1, 1, p.swing / 0.2 * 0.8), 5.0)


## Puffs behind the feet on sand and grass when sprinting or dashing, a panting puff when spent.
func _draw_dust(p: Dictionary, at: Vector2) -> void:
	var moving: bool = p.input.length() > 0.1
	var dash: bool = p.cs == "step"
	if (dash or p.get("run", false) and moving) and map.natural_ground(p.pos) and not map.in_crossing(p.pos):
		var back: Vector2 = -(p.step_dir if dash else p.input.normalized())
		for i in (4 if dash else 2):
			var age := float(i) / 4.0 if dash else fposmod(clock * 3.0 + i * 0.5, 1.0)
			var spot := at + back * (10.0 + age * (44.0 if dash else 18.0)) + Vector2(-6, -8.0 - age * 4.0)
			draw_texture_rect_region(DUST, Rect2(spot.snapped(Vector2(2, 2)), Vector2(12, 12)),
				Rect2(mini(int(age * 3.0), 2) * 6, 0, 6, 6))
	if p.stam <= 0.0 and p.cs == "":
		var breath := fposmod(clock * 1.4, 1.0)
		if breath < 0.6:
			var spot := at + Vector2(p.face * (10.0 + breath * 14.0) - 6.0, -30.0)
			draw_texture_rect_region(DUST, Rect2(spot.snapped(Vector2(2, 2)), Vector2(12, 12)),
				Rect2(int(breath * 5.0) * 6, 0, 6, 6), Color(1.3, 1.35, 1.4, 0.8))


## The burning campfire under the mouse, or the one I stand at, or {}.
func _home_fire(at: Vector2, mouse: Vector2) -> Dictionary:
	for b in S.builds:
		if Home.makes_home(b) and (mouse.distance_to(b.pos) < 26.0 or at.distance_to(b.pos) < T.INTERACT_RANGE):
			return b
	return {}


## Drawn above everything: the interact arrow, names, action bars, chat bubbles.
func _draw_overlay() -> void:
	if S.is_empty():
		return
	var ci := overlay
	Shots.draw_flights(self, ci)
	wash_view.draw_above(ci, _view_rect(), clock)
	if aiming and disp.has(my_name):
		Shots.draw_aim(ci, disp[my_name], pointer())
	if drag_slot >= 0 and table_id == 0:   # where the dragged item would go in
		var under := blueprint_at(pointer())
		if not under.is_empty():
			ci.draw_arc(under.pos, 30.0, 0.0, TAU, 32, Color(1.0, 0.85, 0.4, 0.9), 2.0)
	var me: Dictionary = S.players.get(my_name, {})
	for e in S.builds + S.stashes:   # fire and smoke, over the leaf roof so everyone near sees them
		if Fire.burning(e):
			ci.draw_set_transform(e.pos)
			Art.flames(ci, clock)
			Art.smoke(ci, Vector2(0, -24), clock + float(e.id))
			ci.draw_set_transform(Vector2.ZERO)
	for b in S.builds:
		if b.kind == "campfire" and b.done:
			ci.draw_set_transform(b.pos)
			fire_view.air(ci, b, clock)
	fire_view.air_shows(ci)
	_draw_floats(ci)
	if not me.is_empty() and Building.on(self):
		var fire := _home_fire(disp.get(my_name, me.pos), pointer())
		if not fire.is_empty():
			ci.draw_set_transform(fire.pos)
			Home.draw_row(ci, Vector2(0, -58), me, int(fire.get("home", 0)))
			ci.draw_set_transform(Vector2.ZERO)
	var outline := count_target(disp.get(my_name, me.pos)) if not me.is_empty() else {}
	if not outline.is_empty():
		# on the far side of the outline from you, so it never covers your survivor or their name
		ci.draw_set_transform(outline.pos + Vector2(0, -62 if disp.get(my_name, me.pos).y >= outline.pos.y else 34))
		_pill(ci, Vector2.ZERO, missing_text(outline), 10, Color("fff3c4"))
		if outline.has("fit"):
			Building.draw_wanted(ci, Vector2(0, -20), me, outline)
		ci.draw_set_transform(Vector2.ZERO)
	var mark := marker(me) if not me.is_empty() else {}
	if not mark.is_empty():
		_draw_marker(ci, mark.at)
	# labels on top of everything
	for nm in S.players:
		if _hidden_from_me(nm):
			continue
		var p: Dictionary = S.players[nm]
		# drawn around the head (see _local): far from (0, 0) the bubble and bar shapes would fail to triangulate
		ci.draw_set_transform(disp.get(nm, p.pos) + Vector2(0, -40))
		var head := Vector2.ZERO
		var label: String = nm + (" (asleep)" if p.asleep else "") + (" (DOWN)" if p.down else "") + (" (tied up)" if Traps.tied(p) else "")
		Art.text(ci, head, label, 10, Color("ff8a80") if p.down else Color.WHITE)
		if p.get("bot", false):
			BotPanel.mark(ci, head, label)
		if p.down:
			var bw := 40.0
			var br := Rect2(head + Vector2(-bw / 2, -22), Vector2(bw, 6))
			Art.round_rect(ci, br.grow(1.5), Color(0, 0, 0, 0.5), 4)
			Art.round_rect(ci, Rect2(br.position, Vector2(bw * clampf(1.0 - p.down_t / bleed_time(p), 0, 1), 6)), Color("e8943a") if starving(p) else Color("ff3b30"), 3)
			Art.text(ci, head + Vector2(0, -26), "starving" if starving(p) else "bleeding out", 9, Color("ffd9a8") if starving(p) else Color("ffb4ab"))
		if p.act != "":
			var w := 40.0
			var r := Rect2(head + Vector2(-w / 2, -44 if p.down else -22), Vector2(w, 6))   # above the bar of the time left
			Art.round_rect(ci, r.grow(1.5), Color(0, 0, 0, 0.5), 4)
			Art.round_rect(ci, Rect2(r.position, Vector2(w * clampf(p.act_t / p.act_len, 0, 1), 6)), Color("ffd166"), 3)
			Art.text(ci, head + Vector2(0, -48 if p.down else -26), p.act_label + "...", 9, Color("fff3c4"))
		if bubbles.has(nm) and bubbles[nm].until > clock:
			Art.bubble(ci, head + Vector2(0, -12 - (26 if p.act != "" else 0)), bubbles[nm].text)
		ci.draw_set_transform(Vector2.ZERO)
	sounds.draw_world(ci, cam.get_screen_center_position(), get_viewport_rect().size / 2.0, cam.zoom.x)


## Text on its own dark backing, so it stays readable over anything behind it. `at` is the text's baseline.
func _pill(ci: CanvasItem, at: Vector2, s: String, size: int, col: Color) -> void:
	var half := Art.text_width(s, size) / 2.0 + 7.0
	Art.round_rect(ci, Rect2(at + Vector2(-half, -size - 1.0), Vector2(half * 2.0, size + 6.0)), Color("4f3624"), 4, Color("241811"), 1)
	Art.text(ci, at, s, size, col, Color(0, 0, 0, 0))


## Rising combat words.
func _draw_floats(ci: CanvasItem) -> void:
	for f in floats:
		var k: float = (clock - f.t0) / 1.0
		var col: Color = f.color
		col.a = 1.0 - k * k
		Art.text(ci, f.pos + Vector2(0, -52 - k * 26.0), f.text, 13, col, Color(0, 0, 0, 0.35 * col.a))


func _target_pos(t: Dictionary) -> Vector2:
	match t.kind:
		"downed": return disp.get(t.name, S.players[t.name].pos) + Vector2(0, -52)
		"ground": return _find_by_id(S.ground, t.id).get("pos", Vector2.ZERO)
		"stash": return _find_by_id(S.stashes, t.id).get("pos", Vector2.ZERO) + Vector2(0, -44)
		"build", "table": return _find_by_id(S.builds, t.id).get("pos", Vector2.ZERO) + Vector2(0, -40)
		"alarm": return _find_by_id(S.alarms, t.id).get("pos", Vector2.ZERO) + Vector2(0, -24)
		"spot": return t.pos + Vector2(0, -16)
		"dig", "earth", "hole", "body": return t.pos + Vector2(0, -16)
		"crab": return t.pos + Vector2(0, -24)
		"lizard": return t.pos + Vector2(0, -24)
		"tree": return t.pos + Vector2(0, -84 if t.size in ["big", "medium"] else -48)
		"rock": return map.rocks[t.id] + Vector2(0, -24)
		"grass": return map.decor.grass.patch(t.key).pos + Vector2(0, -40)
		"palm": return t.pos + Vector2(0, -88)
		"water":
			if t.id < 0:
				var me_at: Vector2 = disp.get(my_name, S.players[my_name].pos)
				return map.lake_edge(me_at) if t.id == -1 else map.river_edge(me_at)
			return map.thing("water", t.id).stand + Vector2(0, -32)
		"plant": return plants.get(t.id, {}).get("pos", Vector2.ZERO) + Vector2(0, -90 if plants.get(t.id, {}).get("kind", "") == "palm" else -30)
		"berries": return t.pos + Vector2(0, -32)
		"bag": return map.thing("bag", t.id).pos + Vector2(0, -30)
		"wreck": return map.wreck + Vector2(0, -36)
		"wash": return S.wash.get("pos", Vector2.ZERO) + Vector2(0, -40)
		"wash_heavy": return S.wash.get("heavy_pos", Vector2.ZERO) + Vector2(0, -30)
		"fish": return map.thing("fish", t.id).stand + Vector2(0, -26)
	return Vector2.ZERO


## The one mark on screen: over the thing E would act on now. -> {at} in the world, or {}
func marker(me: Dictionary) -> Dictionary:
	if me.act != "" or me.down or Traps.tied(me) or build_mode != "" or wheel_open or table_id != 0 or drawing.is_open():
		return {}
	var t := _seen_target(me, pointed)
	if t.is_empty() or fight_until > clock and t.kind != "downed":   # in a fight only a downed survivor is marked
		return {}
	_hud_target = t
	var does_e := _target_hint(me).contains("E: ")
	_hud_target = null
	if not does_e:
		return {}
	var at := _target_pos(t)
	if t.kind == "ground":
		at.y -= 16.0
	elif t.kind == "water" and t.id < 0:   # the shore point slides as you walk: hold it to a square
		at = at.snapped(Vector2.ONE * T.WALL_SIZE)
	return {"at": at.round()}


## A small arrow of square pixels, pointing down at `at`. It never moves by itself.
func _draw_marker(ci: CanvasItem, at: Vector2) -> void:
	var rows := [5, 3, 1]
	for pass_i in 2:   # the dark edge first, then the light arrow on it
		var grow := 2.0 if pass_i == 0 else 0.0
		var col := Color("38261a") if pass_i == 0 else Color("fff3c4")
		for i in rows.size():
			var wide: float = rows[i] * 2.0
			ci.draw_rect(Rect2(at + Vector2(-wide / 2.0, i * 2.0 - 6.0), Vector2(wide, 2.0)).grow(grow), col)


func _sentence(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1)


## A big word across the upper middle, in the pixel letters at double size.
func _headline(size: Vector2, s: String, col: Color) -> void:
	hud.draw_set_transform(Vector2(size.x / 2.0, size.y * 0.3 - 16.0), 0.0, Vector2.ONE * 2.0)
	Pix.centred(hud, Vector2.ZERO, s, col)
	hud.draw_set_transform(Vector2.ZERO)


## The one prompt on screen: the nearest thing you can use, in one short line. "" = nothing to say.
func _draw_dug(seen_rect: Rect2) -> void:
	var me: Vector2 = disp.get(my_name, Vector2.INF)
	for e in dug_view.earth:
		if seen_rect.has_point(e.pos):
			_local(e.pos)
			Art.thing(self, Vector2.ZERO, Art.EARTH)
			_local(Vector2.ZERO)
	for h in dug_view.holes:
		if not seen_rect.has_point(h.pos):
			continue
		_local(h.pos)
		if h.open:
			Art.thing(self, Vector2.ZERO, Art.HOLE)
			for i in h.items.size():
				Art.item(self, Vector2((i - 1) * 9, 0), Art.pic(h.items[i]), 0.6)
		if h.owner == my_name and me.distance_to(h.pos) < T.HOLE_MARK:   # only its owner sees this
			draw_colored_polygon(PackedVector2Array([Vector2(-4, -16), Vector2(4, -16), Vector2(0, -10)]), Color(1, 0.95, 0.7, 0.9))
		_local(Vector2.ZERO)


func _hint(me: Dictionary) -> String:
	if me.act != "" or Traps.tied(me):
		return ""   # the bar over your head says what you are doing
	var h := _target_hint(me)
	if h != "":
		return h
	var held := _held_type(me)
	var q := give_target(me)
	if held != "" and not q.is_empty():
		return Keys.fill("{give}: give %s to %s") % [T.ITEMS[held].label.to_lower(), q.name]
	return ""


func _target_hint(me: Dictionary) -> String:
	var t := _my_target(me)
	if t.is_empty() and not Chickens.carrying(me) and at_sea(me):
		return "E: drink seawater (bad idea)"
	if Chickens.carrying(me):
		if not t.is_empty():
			var pen := Chickens.pen_of(self, t)
			if not pen.is_empty() and Chickens.choose(self, me, pen).tap == "pen_in":
				return "E: put the chicken in"
		return "E: put the chicken down"
	if t.is_empty():
		var b := break_target(me)
		if b.is_empty():
			return ""
		return "X: break %s" % Craft.def(b.kind).label.to_lower() if b.done else "X: remove blueprint"
	match t.kind:
		"plant": return Plants.hint(self, me, plants[t.id]) if plants.has(t.id) else ""
		"hen": return "E: pick up the chicken"
		"spot": return "E: pick up %s" % T.ITEMS[t.item].label.to_lower()
		"tree":
			var kind: String = T.TREE_SIZES[t.size].ap
			return "Swing to chop%s" % (_cost_note(kind) if kind != "" else "")
		"build": return _build_hint(me, _find_by_id(S.builds, t.id))
		"table": return "E: use the crafting table"
		"crab": return "E: catch the crab"
		"lizard": return "E: catch the lizard" if me.get("sneaking", false) else "E: grab the lizard"
		"downed":
			var q: Dictionary = S.players[t.name]
			if Traps.tied(q):
				return "E: rob · C: cut loose"
			if starving(q):
				var can: bool = _sel(me) >= 0 and _usable(me.slots[_sel(me)])
				return "E: rob · C: %s · X: finish off" % ("feed" if can else "needs food or water")
			if _held_type(me) == "rope":
				return "E: tie up · C: revive · X: finish off"
			return "E: rob · C: revive · X: finish off"
		"alarm":
			var u := Traps.use(self, me, _find_by_id(S.alarms, t.id))
			return "" if u.is_empty() else ("E: stuff with moss" if u.act == "muffle" else "E: set the alarm")
		"grass": return "E: set the grass alight"
		"rock": return "E: the flat rock"
		"dig": return "E: dig"
		"body":
			if me.get("drag", 0) != 0:
				return "E: let go" + ("  ·  hold E: bury" if _held_type(me) == "digging_stick" else "")
			return "E: drag" + ("  ·  hold E: bury" if _held_type(me) == "digging_stick" else "  ·  hold E: bury (needs a digging stick)")
		"earth": return "E: cover the fresh earth"
		"hole":
			var h := Holes.by_id(self, t.id)
			return "R: put in · hold E: fill in" if h.items.is_empty() else "E: take %s · R: put in · hold E: fill in" % T.ITEMS[h.items.back().type].label.to_lower()
		"ground": return "E: pick up %s" % T.ITEMS[_find_by_id(S.ground, t.id).item.type].label.to_lower()
		"palm":
			var n := coconuts(t.key)
			var hint := "E: pick coconut (%d)" % n if n > 0 else "No coconuts yet"
			if _is_axe(_held_type(me)):
				var tree: Array = map.decor.tree_at(t.key)
				hint += "  ·  Swing to chop" + _cost_note(T.TREE_SIZES[map.decor.size_of(tree)].ap)
			return hint
		"berries":
			var n := berries_on(t.key)
			return "E: pick berries (%d)" % n if n > 0 else "Picked bare"
		"wreck":
			if _held_type(me) == "torch" and Fire.plane_smoulders(self):
				return "E: light torch"
			return "E: search wreck (%d)" % _wreck_left() if _wreck_left() > 0 else "Wreck is empty"
		"wash":
			var n := Washup.left(S.wash) - int(S.wash.heavy)
			return "E: search it (%d)" % n if n > 0 else "Nothing left"
		"wash_heavy":
			if not S.ap_on:
				return "E: pull free"
			return "E: pull free (%d points, or free with a second person)" % T.WASH_PULL_COST
		"bag": return "Empty bag" if S.bags.has(map.thing("bag", t.id).name) else "E: search bag"
		"water":
			var n := stock_left(water_key(t.id))
			if n > 0 and _held_type(me) == "shell":
				return "E: fill the shell"
			return "E: drink (%d)" % n if n > 0 else "Dry for now"
		"stash":
			var st := _find_by_id(S.stashes, t.id)
			var feed := Animals.feed_use(self, me, st)
			if not feed.is_empty() and not t.has("i"):
				return "E: give the crab water" if feed.act == "crab_drink" else "E: feed the crab"
			var u := Fire.use(self, me, st)
			if not u.is_empty() and not t.has("i"):
				return _fire_hint(me, st, u)
			return "E: take · R: store (%s, %d/%d)" % [st.owner, st.items.size(), stash_slots(st)]
		"fish":
			if stock_left(map.thing("fish", t.id).key) <= 0:
				return "Fished out"
			if not _fishes(_tool(me)):
				return "Needs a fishing rod or a spear"
			return "E: fish%s" % _cost_note("fish")
	return ""


func _build_hint(me: Dictionary, b: Dictionary) -> String:
	if b.done and b.kind == "chicken_pen":
		var c := Chickens.choose(self, me, b)
		var lines: Array = []
		if c.tap != "":
			lines.append("E: " + Chickens.HINTS[c.tap])
		if c.hold != "":
			lines.append("hold E: " + Chickens.HINTS[c.hold])
		if not lines.is_empty():
			return "  ·  ".join(lines)
	var use := build_use(me, b)
	if b.done and b.kind == Stockpile.KIND:
		var lines: Array = []
		var items: Array = b.get("items", [])
		if use.get("act", "") == "pile_put":
			lines.append("E: add %s" % T.ITEMS[me.slots[use.slot].type].label.to_lower())
		elif not use.is_empty():
			lines.append("E: take %s" % T.ITEMS[items.back().type].label.to_lower())
		if break_target(me).get("id", -1) == b.id:
			lines.append("X: break")
		var what := "empty" if items.is_empty() else "%s %d/%d" % [T.ITEMS[items[0].type].label.to_lower(), items.size(), Stockpile.holds()]
		return "%s (%s, %s)" % ["  ·  ".join(lines) if not lines.is_empty() else "Stockpile", b.owner, what]
	if use.has("pile"):
		return "E: add %s (from the stockpile)" % T.ITEMS[Building.part(self, me, use).type].label.to_lower()
	if Improve.LABELS.has(use.get("act", "")):
		var out := Improve.hint(self, me, b, use)
		return out + "  ·  X: break" if break_target(me).get("id", -1) == b.id else out
	if b.done and b.kind == "snare" and not use.is_empty():
		return {"snare_take": "E: take the chicken", "snare_set": "E: set the snare", "snare_bait": "E: bait with berries"}[use.act]
	if str(use.get("act", "")).begins_with("gate_"):
		return Gate.hint(self, me, b, use)
	if use.has("fit"):
		var row := Building.fit(use.fit)
		var cost := int(row.points) if S.ap_on else 0
		var what: String = "a " + Craft.label(row.into).to_lower() if row.has("into") else str(row.get("label", row.id))
		return "E: start %s%s" % [what, "" if cost == 0 else " (%d point%s)" % [cost, "" if cost == 1 else "s"]]
	if not use.is_empty():
		return _fire_hint(me, b, use)
	if b.done and b.kind == "crafting_table":
		return "E: use the crafting table"
	if b.done and b.kind == "campfire" and b.out:
		return _unlit_text(b)
	if b.done and b.kind == "sign":
		return "E: draw on the sign" if drawing.pen_slot(me) >= 0 else "E: look at the sign"
	if b.done and b.kind == "flag":
		return _flag_hint(me, b)
	if b.done and b.kind == "grave_marker":
		if Graves.falling(self, b):
			return ""
		if _held_type(me) == "resin" and not b.get("sealed", false):
			return "E: seal it with resin"
		var by := " · last changed by %s" % b.by if is_admin and b.get("by", "") != "" else ""
		return ("E: draw on the board" if drawing.pen_slot(me) >= 0 else "E: look at the grave") + by
	if break_target(me).get("id", -1) == b.id:
		if Building.removable(me, b):
			return "X: take off the unfinished %s" % Building.started_label(b).to_lower()
		return "X: break %s" % Craft.def(b.kind).label.to_lower() if b.done else "X: remove blueprint"
	return ""


func _flag_hint(me: Dictionary, b: Dictionary) -> String:
	var out := "E: look at the flag"
	if b.get("sealed", false):
		out += " (sealed)"
	elif _held_type(me) == "resin":
		out = "E: seal it with resin"
	elif drawing.pen_slot(me) >= 0:
		out = "E: draw on the flag"
	elif drawing.snips_slot(me) >= 0:
		out = "E: cut the flag"
	if is_admin and b.get("by", "") != "":
		out += " · last changed by %s" % b.by
	return out


## "E: ..." for what `u` (from build_use or Fire.use) would do at `e`.
func _fire_hint(me: Dictionary, e: Dictionary, u: Dictionary) -> String:
	if u.act == "charcoal":
		return "E: take charcoal"
	var item: String = T.ITEMS[me.slots[u.slot].type].label.to_lower()
	match u.act:
		"add": return "E: add %s" % item
		"repair": return "E: repair with %s" % item
		"dip": return "E: dip the pen"
		"cook":
			if Improve.has(e, "spit"):
				return "E: cook everything"
			return "E: cook %s" % ("fish" if item.ends_with("fish") else item)
		"feed": return "E: add %s" % item
		"tinder": return "E: lay tinder"
		"ignite": return "E: light fire%s" % _cost_note("ignite")
		"torch": return "E: light torch"
		"burn": return "E: set it alight"
		"douse": return "E: put it out"
		"clay": return "E: smear clay"
		"resin": return "E: smear resin"
	return ""


## " (1 point)" next to an action that costs something, nothing next to a free one.
func _cost_note(kind: String) -> String:
	var cost := ap_cost(kind)
	return "" if cost == 0 else " (%d point%s)" % [cost, "" if cost == 1 else "s"]


# =====================================================================
#  HUD
# =====================================================================

const SLOT_GROW := 5.0
const SLOT_BORDER := Color("c9a46b")
const SLOT_BORDER_SEL := Color("ffd884")   # the same tan, brighter
const SLOT_ANIM := 0.12                    # seconds to grow or shrink

var slot_glow: Array[float] = []           # per slot, 0 = plain, 1 = selected


func _going_off(it: Dictionary) -> bool:
	var life := _shelf_life(it)
	return life > 0 and S.time - it.born > life * 0.66


## How worn a tool is: a small bar along the bottom of its slot.
func _wear_bar(it: Dictionary, r: Rect2, at: Vector2, s: float) -> void:
	var left := 0.0
	if it.type == "torch_lit":
		left = clampf(float(it.get("left", T.TORCH_SECS)) / (T.TORCH_SECS * float(it.get("long", 1.0))), 0.0, 1.0)
	elif T.TOOLS.has(it.type):
		left = clampf(float(it.get("uses", T.TOOLS[it.type].uses)) / float(it.get("max", T.TOOLS[it.type].uses)), 0.0, 1.0)
	else:
		return
	Workshop.wrap(hud, it, at, s)
	var bar := Rect2(r.position + Vector2(9, r.size.y - 12), Vector2(r.size.x - 18, 5))
	hud.draw_rect(bar, Color(0, 0, 0, 0.35))
	hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * left, bar.size.y)), Color("ff8a00" if Settings.get_value("access.colours") else "ff5d73") if left < 0.25 else Color("3d8fe0" if Settings.get_value("access.colours") else "7ab648"))



func _animate_slots(dt: float) -> void:
	var me: Dictionary = S.players.get(my_name, {}) if not S.is_empty() else {}
	if me.is_empty():
		return
	if slot_glow.size() != me.slots.size():
		slot_glow.resize(me.slots.size())
		for i in slot_glow.size():
			slot_glow[i] = 1.0 if i == _sel(me) else 0.0
	for i in slot_glow.size():
		slot_glow[i] = move_toward(slot_glow[i], 1.0 if i == _sel(me) else 0.0, dt / SLOT_ANIM)


func _slot_glow(i: int) -> float:
	return smoothstep(0.0, 1.0, slot_glow[i]) if i < slot_glow.size() else 0.0


func _draw_hud() -> void:
	if not S.is_empty() and S.players.has(my_name):
		var me: Dictionary = S.players[my_name]
		_hud_target = _seen_target(me, pointed)
	_draw_hud_now()
	_hud_target = null
	seen_targets.clear()   # the HUD draws last: whatever comes next looks again


## find_target, worked out once a frame for everything that draws: nothing moves between the markers above
## the world and the HUD. Never for acting on a key press.
func _seen_target(me: Dictionary, point: Dictionary) -> Dictionary:
	var frame := Engine.get_process_frames()
	if frame != seen_frame:
		seen_frame = frame
		seen_targets.clear()
	if not seen_targets.has(point):
		seen_targets[point.duplicate()] = find_target(me.pos, my_name, point)
	return seen_targets[point]


var seen_frame := -1
var seen_targets := {}   # pointed at (or {}) -> the target


## What E is about. While the HUD is being drawn that was already worked out.
func _my_target(me: Dictionary) -> Dictionary:
	return _hud_target if _hud_target != null else find_target(me.pos, my_name, pointed)


var _hud_target = null   # Dictionary, only while the HUD draws


func _draw_hud_now() -> void:
	var size := hud.size
	if S.is_empty() or not S.players.has(my_name):
		var wait := "Paddling to the island..."
		if back_as != "":
			wait = "You died: %s. Washing up again in %d s" % [back_why, maxi(0, ceili((back_at - Time.get_ticks_msec()) / 1000.0))]
		Art.text(hud, size / 2.0, wait, 22, Color.WHITE)
		return
	var me: Dictionary = S.players[my_name]
	if admin_map:   # the map view: nothing in the way but how to get back
		var how: String = "Tap to teleport" if touch != null else Keys.fill("Click to teleport     {map}  back to your survivor     mouse wheel or - =  zoom")
		Art.text(hud, Vector2(size.x / 2.0, size.y - 16), how, 13, Color.WHITE)
		return

	if me.down:
		var left := maxi(0, int(ceil(bleed_time(me) - me.down_t)))
		_headline(size, "STARVING" if starving(me) else "YOU'RE DOWN", Color("f0a85a") if starving(me) else Color("ff8a80"))
		var line := ("%d s left" if starving(me) else "Bleeding out in %d s") % left + " · %s: call for help" % Keys.name_of("revive")
		if starving(me):
			for i in me.slots.size():
				if _usable(me.slots[i]):   # one press if it is already the selected slot
					line += " · %d%s: %s" % [i + 1, "" if _sel(me) == i else " twice", "drink" if _is_drink(me.slots[i]) else "eat"]
					break
		Hud.message(hud, size, size.y * 0.3 + 30, line)

	if Traps.tied(me):
		_headline(size, "TIED UP", Ui.GOLD)
		Hud.message(hud, size, size.y * 0.3 + 30, "Free in %d s, or when someone cuts you loose. %s." % [maxi(0, int(ceil(float(me.tied)))), "Talk still works" if touch != null else "Enter still talks"])

	var card: Array = []   # the lines about the item under the mouse (item_card)
	var mouse := pointer_hud()

	# hands: a wooden tray, the selected slot a bit bigger and gold
	var count: int = me.slots.size()
	var base := slot_rect(0, count, size).position
	var mid := base.x + (80 * count - 12) / 2.0
	var slot_k: float = 1.0 if touch == null else touch.hud_xform("slots").get_scale().x
	if table_id == 0:   # the table menu shows them itself
		Ui.tray(hud, range(count).map(func(i): return slot_rect(i, count, size)))
	for i in (0 if table_id != 0 else count):
		var k := _slot_glow(i)
		var r := slot_rect(i, count, size).grow(SLOT_GROW * k)
		Ui.slot(hud, slot_rect(i, count, size), i + 1, i == _sel(me), k, T.UI_SCALE * slot_k)
		var c := r.get_center()
		var it = me.slots[i]
		if it != null and drag_slot != i:
			if r.has_point(mouse) and drag_slot < 0:
				card = item_card(it.type, it)
			Art.item(hud, c + Vector2(0, -1), Art.pic(it), lerpf(2.6, 2.9, k) * T.UI_SCALE * slot_k)
			_wear_bar(it, r, c + Vector2(0, -1), lerpf(2.6, 2.9, k) * T.UI_SCALE * slot_k)
			if _going_off(it):   # a small mark, so the warning stays without words
				hud.draw_circle(r.position + Vector2(r.size.x - 11, 11), 5.0, Color("8a7a2a"))
	if T.TEST_BUILD and not hide_boxes:
		_draw_test_hud(me, size)
	_draw_debug_hud(me)
	var cosy := shown_home()
	if cosy[0] > 0 and not hide_boxes:
		Hud.begin(hud, Vector2.ZERO)
		Hud.wood(hud, Home.icon_rect())
		Home.draw_icon(hud, cosy)
		Hud.end(hud)
		if Home.icon_rect().has_point(mouse / T.UI_SCALE):
			Hud.message(hud, size, Home.icon_rect().end.y * T.UI_SCALE + 8.0, Home.says(cosy))

	# the prompt: a sign at the thing, your hand's actions by the slots (the wheel and table have the screen)
	var last := slot_rect(count - 1, count, size)
	var top := size.y - 136.0 * T.UI_SCALE   # messages stand on this, clear of the number tabs
	var looked := _find_by_id(S.stashes, looked_id)
	if not looked.is_empty():
		_draw_stash_view(looked, size)
		if pointed.get("kind", "") == "stash" and pointed.i < looked.items.size():
			card = item_card(looked.items[pointed.i].type, looked.items[pointed.i])
	var table := _find_by_id(S.builds, table_id) if table_id != 0 else {}
	if not table.is_empty():
		hud.draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.08, 0.1, 0.45))
		TableMenu.draw(self, hud, me, table, size, table_pick, mouse)
		card = []
	if wheel_open:
		hud.draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.08, 0.1, 0.3))
		Wheel.draw(self, hud, me, size, wheel_group, mouse)
		card = []
	# messages: over the menus, and above the messages nothing is written across a stash's items
	if looked.is_empty():
		var above := not table.is_empty() or wheel_open or drawing.is_open()
		var shown: Array = toasts.map(func(x): return x.text)
		if above:
			var y := 16.0
			for msg in shown:
				Hud.message(hud, size, y, msg)
				y += Hud.message_high(msg, size) + 4.0
		else:
			var y := top - 4.0
			for i in shown.size():   # newest nearest the slots
				var msg: String = shown[shown.size() - 1 - i]
				y -= Hud.message_high(msg, size)
				Hud.message(hud, size, y, msg)
				y -= 4.0
	if drag_slot >= 0 and drag_slot < count and me.slots[drag_slot] != null:
		Art.item(hud, mouse, Art.pic(me.slots[drag_slot]), 2.9 * T.UI_SCALE)
		card = []
	_draw_card(card, mouse, size)

	if Settings.get_value("screen.show_fps"):
		var fps := "%d FPS" % Engine.get_frames_per_second()
		hud.draw_string_outline(ThemeDB.fallback_font, Vector2(size.x - 90, size.y - 10), fps, HORIZONTAL_ALIGNMENT_RIGHT, 80, 14, 4, Color.BLACK)
		hud.draw_string(ThemeDB.fallback_font, Vector2(size.x - 90, size.y - 10), fps, HORIZONTAL_ALIGNMENT_RIGHT, 80, 14, Color.WHITE)
	_draw_smoke(size)   # late, so no panel hides it
	var taken := _hud_boxes(size)
	var gull_box := wash_view.draw_edge(hud, size, cam.get_screen_center_position(), cam.zoom.x / ui_layer().scale.x, taken, clock)
	if gull_box.has_area():
		taken.append(gull_box)
	sounds.draw_edge(hud, size, cam.get_screen_center_position(), cam.zoom.x / ui_layer().scale.x, taken)


## The parts of the screen an edge mark stays out of: the bars, the clock, the area name and the item slots.
func _hud_boxes(size: Vector2) -> Array:
	var out: Array = []
	var k := T.UI_SCALE
	if not hide_boxes:
		var bars := (Hud.POINTS.end.y if S.ap_on else Hud.NEEDS.end.y) * k + 8.0 + (56.0 if admin_on() else 0.0)
		out = [Hud.place.get("bars", Transform2D.IDENTITY) * Rect2(0, 0, Hud.NEEDS.end.x * k + 8.0, bars),
			Hud.place.get("clock", Transform2D.IDENTITY) * Rect2(size.x - 196.0 * k, 0, 196.0 * k, 116)]
		if T.TEST_BUILD:
			out.append(Rect2(size.x / 2.0 - 195, 0, 390, 60))
	elif admin_on():
		out = [Rect2(0, 0, 140, _debug_y() + 56.0)]   # the ADMIN and "Debug on" signs
	var count := Debug.slot_count(S.players.get(my_name, {}))
	out.append(slot_rect(0, count, size).merge(slot_rect(count - 1, count, size)).grow(20.0))
	return out


## The panels in the corners. Their numbers move a few times a second at most, so they are drawn on their own
## layer under the rest of the HUD, and only again when something on them changed.
func _draw_panels() -> void:
	if S.is_empty() or not S.players.has(my_name):
		return
	var size := hud.size
	var me: Dictionary = S.players[my_name]
	if S.ap_on and not hide_boxes:
		_draw_points(panels)
	if admin_on():
		_pill(panels, Vector2(70, _debug_y()), "ADMIN", T.ADMIN_LABEL_SIZE, T.ADMIN_LABEL_COLOR)

	if admin_map or hide_boxes:
		return

	Hud.needs(panels, {"food": me.hunger, "water": me.thirst, "heart": me.hp}, me.stam, _stam_cap(me), stam_max(me),
			_low_rows(me, T.WARN_LOW), _numbered())
	var hours: float = fmod(S.time, T.DAY) / 3600.0
	var extra: Array = []
	var bonus: Dictionary = me.get("var", {})
	if bonus.get("bonus", "") != "":
		extra.append("%s +%d%% XP  %d min" % [Sk.SKILLS[bonus.bonus].name, roundi(T.XP_BONUS * 100), ceili(bonus.left / 60.0)])
	if S.get("paused", false):
		extra.append("Time paused")
	elif admin_on():
		extra.append("Time speed x%s  (T)" % DebugMenu.speed_text(S.speed))
	if show_ip:
		extra.append("Friends join: " + (ips if ips != "" else "your IP"))
	if clock < 20.0 and touch == null:   # for the first moments only: where the keys went
		extra.append(Keys.fill("{help}: the keys"))
	var hour_text := "%02d:%02d" % [int(hours), int(fmod(hours * 60.0, 60.0))] if admin_on() else ""   # the sky tells players the time
	Hud.clock(panels, size, "Day %d" % (int(S.time / T.DAY) + 1), hour_text, extra, Night.sky_picture(S))


## The rows of the needs board under `mark`.
func _low_rows(me: Dictionary, mark: float) -> Array:
	var values := {"food": me.hunger, "water": me.thirst, "heart": me.hp}
	return values.keys().filter(func(k): return values[k] < mark)


## The bar showing its number: the one under the mouse.
func _numbered() -> Array:
	var k := Hud.bar_at(pointer_hud())
	return [] if k == "" else [k]


## Says a low bar once, and runs the slow blink over a nearly empty one (on its own node, so the panels
## are not drawn again for it).
func _warn_tick() -> void:
	var me: Dictionary = S.players.get(my_name, {}) if not S.is_empty() else {}
	if me.is_empty():
		blink.visible = false
		return
	for bar in [["food", me.hunger], ["water", me.thirst]]:
		var msg := Hud.warning(warned, bar[0], bar[1])
		if msg != "":
			_toast(msg)
	var bad := _low_rows(me, T.WARN_BAD)
	if bad != low_bars:
		low_bars = bad
		blink.queue_redraw()
	var dark := drift_dark.color.a
	drift_dark.color.a = move_toward(dark, 1.0 if _going_dark(me) else 0.0, get_process_delta_time() / (T.DRIFT_DARK if _going_dark(me) else T.DRIFT_LIGHT))
	drift_dark.visible = drift_dark.color.a > 0.0
	blink.visible = not bad.is_empty() and not hide_boxes and not admin_map and (fmod(clock, 1.6) < 0.8 or Settings.get_value("access.calm"))


func _draw_blink() -> void:
	Hud.begin(blink, Vector2.ZERO, "bars")
	for k in low_bars:
		blink.draw_rect(Rect2(Hud.NEEDS.position.x + 6, Hud.ROW_Y[k] - 16, Hud.NEEDS.size.x - 12, 32), Color(1.0, 0.55, 0.4, 0.3))
	Hud.end(blink)


## Everything the panels show, fine enough that a change too small to move a pixel is skipped.
func _panels_key() -> Array:
	if S.is_empty() or not S.players.has(my_name):
		return []
	if touch != null:
		for part in ["bars", "clock"]:
			Hud.place[part] = touch.hud_xform(part)
	var me: Dictionary = S.players[my_name]
	var points: Array = []
	if S.ap_on:
		points = [shown_points(), Debug.on(me, "ap"), _refill_in()]
	return [hud.size, admin_map, admin_on(), points, snappedf(me.hunger, PANEL_STEP), snappedf(me.thirst, PANEL_STEP),
		snappedf(me.hp, PANEL_STEP), snappedf(me.stam, PANEL_STEP), snappedf(_stam_cap(me), PANEL_STEP), int(S.time / 60.0), Night.sky_step(S),
		S.get("paused", false), S.speed, show_ip, ips, clock < 20.0, hide_boxes, admin_on(), _numbered(), Hud.place.hash()]


## Where the "ADMIN" label sits, with the "Debug on" sign and the info box under it.
func _debug_y() -> float:
	if hide_boxes:
		return 24.0
	return (Hud.POINTS.end.y if S.ap_on else Hud.NEEDS.end.y) * T.UI_SCALE + 30.0


## The "Debug on" sign, and what the debug menu's info switch shows.
func _draw_debug_hud(me: Dictionary) -> void:
	var y := _debug_y() + (28.0 if admin_on() else 0.0)
	if Debug.active(S, me):
		_pill(hud, Vector2(70, y), "Debug on", 16, Color("ff8a80"))
		y += 28.0
	if not dbg_info:
		return
	var lines := ["%d fps" % Engine.get_frames_per_second(), "Position %d, %d" % [int(me.pos.x), int(me.pos.y)]]
	for th in map.usable:
		if me.pos.distance_to(th.stand) > T.DEBUG_INFO_RANGE:
			continue
		var left: int = _wreck_left() if th.use == "wreck" else stock_left(th.key)
		lines.append("%s (%s): %d" % [th.get("name", th.use), th.use, left])
	var found := {}
	for s in spots_near(me.pos, T.DEBUG_INFO_RANGE):
		if s.ready:
			found[s.item] = int(found.get(s.item, 0)) + 1
	for k in found:
		lines.append("%s: %d" % [T.ITEMS[k].label, found[k]])
	var sizes := {}
	for tree in map.decor.trees_near(me.pos, T.DEBUG_INFO_RANGE):
		sizes[tree.size] = int(sizes.get(tree.size, 0)) + 1
	for size in ["fallen", "small", "medium", "big"]:
		if sizes.has(size):
			lines.append("%s trees: %d" % [size.capitalize(), sizes[size]])
	var palms: Array = map.decor.palms_near(me.pos, T.DEBUG_INFO_RANGE)
	if not palms.is_empty():
		var nuts := 0
		for tree in palms:
			nuts += coconuts(tree.key)
		lines.append("Palms: %d, coconuts: %d" % [palms.size(), nuts])
	var trees: int = map.decor.young_near(me.pos, T.DEBUG_INFO_RANGE).size()
	if trees > 0:
		lines.append("Small trees: %d" % trees)
	var ashore := Washup.info(S.get("wash", {}), S.time)
	if ashore != "":
		lines.append(ashore)
	Art.round_rect(hud, Rect2(14, y - 8, 250, 14 + lines.size() * 17), Color(0.1, 0.15, 0.2, 0.55), 8)
	for i in lines.size():
		hud.draw_string(ThemeDB.fallback_font, Vector2(24, y + 9 + i * 17), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)


## What the card says about an item or a recipe: its name, what it is for, damage and uses left.
## `it` is the item itself when there is one, null for a recipe in a menu.
func item_card(kind: String, it = null) -> Array:
	if Craft.is_build(kind):   # a building
		return [Craft.label(kind), Keys.fill(Craft.def(kind).use)]
	if not T.ITEMS.has(kind):   # a recipe that is not the item's own name (the kinds of tinder)
		kind = Craft.makes(kind)
	var def: Dictionary = T.ITEMS[kind]
	var out: Array = [def.label, Keys.fill(T.ITEM_USE[kind])]
	var gives: Array = []
	for need in [["Food", def.food], ["Water", def.water]]:
		if need[1] > 0.0:
			gives.append("%s +%s" % [need[0], str(need[1]).trim_suffix(".0")])
	if not gives.is_empty():
		out.append(", ".join(gives))
	if T.WEAPONS.has(kind):
		var w: Dictionary = T.WEAPONS[kind]
		out.append("Damage %d-%d, heavy %d-%d" % [w.quick[0], w.quick[1], w.heavy[0], w.heavy[1]])
	if T.TOOLS.has(kind):
		var most: int = T.TOOLS[kind].uses if it == null else int(it.get("max", T.TOOLS[kind].uses))
		out.append("Uses left: %d of %d" % [mini(int(it.get("uses", most)), most), most] if it != null else "Uses: %d" % most)
		if it != null and int(it.get("mends", 0)) > 0:
			out.append("Mended %d of %d times" % [it.mends, T.MEND_TIMES])
	if it != null and _going_off(it):
		out.append("Going off")
	return out


func _draw_card(lines: Array, at: Vector2, size: Vector2) -> void:
	if lines.is_empty():
		return
	var w: float = Pix.width(lines[0])
	for line in lines.slice(1):
		w = maxf(w, Art.text_width(line, 14))
	var box := Vector2(w + 28.0, lines.size() * 20.0 + 20.0)
	var pos := at + Vector2(14.0, -box.y - 8.0)
	pos = pos.clamp(Vector2.ONE * 8.0, size - box - Vector2.ONE * 8.0).round()
	Ui.paper(hud, Rect2(pos, box))
	Pix.draw(hud, pos + Vector2(14, 6), lines[0], Hud.INK, false)
	for i in range(1, lines.size()):
		hud.draw_string(ThemeDB.fallback_font, pos + Vector2(14, 29 + i * 20), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("5a4636"))


const VIEW_BOX := 64.0
const VIEW_STEP := 70.0


## Where the opened view of a stash is on screen, and how big. Items stored before the stash got smaller still show.
func stash_view(st: Dictionary, size: Vector2) -> Dictionary:
	var slots := maxi(stash_slots(st), st.items.size())
	var cols := 3 if slots <= 6 else 4
	var rows := ceili(slots / float(cols))
	var whole := Vector2(cols, rows) * VIEW_STEP - Vector2.ONE * (VIEW_STEP - VIEW_BOX) + Vector2(20, 20)
	var art := Art.build_rect(st.pos, st.get("kind", "leaf_stash"))
	var screen := _world_to_hud()
	var above: Vector2 = screen * Vector2(st.pos.x, art.position.y)
	var at := above - Vector2(whole.x / 2.0, whole.y + 46.0)   # clear of the arrow and names
	if at.y < 8.0:   # no room over it: open below
		at.y = (screen * Vector2(st.pos.x, art.end.y)).y + 10.0
	at = at.clamp(Vector2.ONE * 8.0, size - whole - Vector2.ONE * 8.0)
	return {"rect": Rect2(at, whole), "slots": slots, "cols": cols}


func stash_view_cells(st: Dictionary, size: Vector2) -> Array:
	var v := stash_view(st, size)
	var out: Array = []
	for i in v.slots:
		out.append(Rect2(v.rect.position + Vector2(10, 10) + Vector2(i % v.cols, i / v.cols) * VIEW_STEP, Vector2(VIEW_BOX, VIEW_BOX)))
	return out


## The stash under the mouse, opened up: every space, drawn as big as your hands.
func _draw_stash_view(st: Dictionary, size: Vector2) -> void:
	var cells := stash_view_cells(st, size)
	Art.round_rect(hud, stash_view(st, size).rect, Color(0.35, 0.22, 0.1, 0.94), 14, SLOT_BORDER, 3)
	for i in cells.size():
		var r: Rect2 = cells[i]
		var full: bool = i < st.items.size()
		Art.round_rect(hud, r, Color(1, 0.97, 0.9, 0.9 if full else 0.14), 10)
		if full:
			var it = st.items[i]
			if it.type == "lizard":   # it blinks, and yawns now and then
				var yawn := fmod(clock, 9.0)
				Animals.draw_frame(hud, Lizards.sheet(Lizards.look_of(it), Lizards.tailed(it, S.time)), "yawn" if yawn < 2.2 else "idle", yawn, r.get_center() + Vector2(0, 16), 1.0, Color.WHITE, 1.6)
			else:
				Art.item(hud, r.get_center(), Art.pic(it), 2.8)
			_wear_bar(it, r, r.get_center(), 2.8)
			if _going_off(it):
				hud.draw_circle(r.position + Vector2(VIEW_BOX - 10, 10), 5.0, Color("8a7a2a"))
			if pointed.get("kind", "") == "stash" and pointed.i == i:
				Art.round_rect(hud, r.grow(2.0), Color(1, 1, 1, 0.0), 10, Color.WHITE, 3)
	if Lizards.in_stash(st):
		var under: Rect2 = stash_view(st, size).rect
		Art.text(hud, Vector2(under.get_center().x, under.end.y + 18.0), "Eats the flies. Food here keeps twice as long.", 14, Color.WHITE)


## My action points and the wait for the next refill, under the needs bars.
func _draw_points(ci: CanvasItem) -> void:
	var n := shown_points()
	var endless := Debug.on(S.players.get(my_name, {}), "ap")
	var wait := _refill_in()
	if wait.contains(" min ") and not wait.contains(" h "):   # seconds only in the last minute
		wait = wait.left(wait.find(" min ") + 4)
	Hud.points(ci, "-" if n < 0 and not endless else "all" if endless else str(n), "+%d in %s" % [T.AP_REFILL, wait], n == 0 and not endless)


## TEST BUILD: area name, S1 -> S4 stopwatch and the spawn-jump hint.
## Where the smoke of each burning campfire too far off to see shows at the screen's edge: [{at, alpha}], in HUD
## pixels. `centre` is the world point in the middle of the screen.
func smoke_marks(size: Vector2, centre: Vector2, zoom: float) -> Array:
	var out: Array = []
	if not map.D.get("smoke", false):
		return out
	var half := size / 2.0
	var room := half - Vector2.ONE * T.SMOKE_EDGE
	for b in S.builds:
		if b.kind != "campfire" or not b.done or b.out and float(b.get("embers", 0.0)) <= 0.0:
			continue
		var d: Vector2 = (b.pos - centre) * zoom
		if absf(d.x) <= half.x and absf(d.y) <= half.y:
			continue   # on screen: you see the fire itself
		var alpha: float = T.SMOKE_ALPHA * (1.0 - centre.distance_to(b.pos) / T.SMOKE_RANGE)
		if alpha > 0.02:
			out.append({"at": half + d * minf(room.x / maxf(absf(d.x), 0.001), room.y / maxf(absf(d.y), 0.001)), "alpha": alpha})
	return out


func _draw_smoke(size: Vector2) -> void:
	for m in smoke_marks(size, cam.get_screen_center_position(), cam.zoom.x):
		for i in 4:
			var k := fmod(clock * 0.3 + i / 4.0, 1.0)
			var at: Vector2 = m.at + Vector2(sin(clock * 1.3 + i * 2.0) * 4.0 + k * 8.0, 14.0 - k * 34.0)
			hud.draw_circle(at, 4.0 + k * 9.0, Color(0.82, 0.83, 0.84, m.alpha * (1.0 - k * 0.75)))


## The area's name changes only once most of the screen is the new area, so it never flickers at a border.
var _area_name := ""


func _area_on_screen(at: Vector2, size: Vector2) -> String:
	var here: String = map.area_at(at)
	if map.zones == null or not map.zones.sector or _area_name == "":
		_area_name = here
		return here
	if here != _area_name:
		var same := 0
		for y in 3:
			for x in 5:
				if map.area_at(at + Vector2((x - 2) * 0.2, (y - 1) * 0.33) * size) == here:
					same += 1
		if same > 7:
			_area_name = here
	return _area_name


func _draw_test_hud(me: Dictionary, size: Vector2) -> void:
	var where: String = _area_on_screen(me.pos, size)
	var line: String = "Walk timer: start at S1" if map.route.size() > 1 else map.D.get("title", "Small test island")
	match walk_state:
		1: line = "Walk timer ready (S1). Walk to S4."
		2: line = "Walk timer  %s   %d units" % [_mmss(walk_t), int(walk_dist)]
		3: line = walk_msg
	var cx := size.x / 2.0
	Hud.wood(hud, Rect2(cx - 148, 10, 296, 44))
	Art.text(hud, Vector2(cx, 28), where if where != "" else "Open ground", 15, Ui.LIGHT)
	Art.text(hud, Vector2(cx, 46), line, 12, Ui.GOLD)


## Does my screen go black now? Going under, not for a moment yet.
func _going_dark(me: Dictionary) -> bool:
	return me.has("drift") and not (me.drift.get("faint", false) and me.drift.t < T.UNDER_DARK)
