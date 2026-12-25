extends Node
## Title menu: type your name, press Play, you're on the shared island.
## The island lives on an always-on server (this same game run with --server).
##
## Command-line flags (after `--`):
##   --server [--port N] [--save PATH] [--speed N]   run the headless island server
##   --connect ADDR[:PORT]   join that server instead of the built-in one
##   --solo | --host | --join IP   offline / LAN testing
##   --island small|big|sector1   which island to run (default big; the menu's Host button defaults to small)
##   --name N   --bot   --quit-after SEC   --shot file.png
##   --bots N   N computer survivors, on the small test island only (an online server allows 4 at most)

const T = preload("res://scripts/tune.gd")
const World = preload("res://scripts/world.gd")
const Settings = preload("res://scripts/settings.gd")
const SettingsWindow = preload("res://scripts/settings_window.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Lang = preload("res://scripts/lang.gd")
const SETTINGS_PATH := "user://settings.cfg"

var menu: Control
var options: CanvasLayer   # the settings window over the title menu, while it is open
var name_edit: LineEdit
var play_btn: Button
var ip_edit: LineEdit
var status: Label
var mode_box: OptionButton
var refill_box: OptionButton
var island_box: OptionButton
var start_box: OptionButton
var island_arg := ""
var bots_arg := 0
var world: Node
var server_addr := ""
var player_key := ""


func _ready() -> void:
	get_tree().set_auto_accept_quit(true)
	var args := OS.get_cmdline_user_args()
	island_arg = _arg(args, "--island", "")
	bots_arg = int(_arg(args, "--bots", "0"))
	if args.has("--server") or OS.has_feature("dedicated_server"):
		_run_server(args)
		return

	_load_settings()
	Settings.load_file()
	if not args.has("--bot"):
		Settings.apply_all()
		get_viewport().size_changed.connect(Settings.follow_window)
	server_addr = _arg(args, "--connect", _configured_server())
	_build_menu()
	var nm := _arg(args, "--name", "")
	if nm != "":
		name_edit.text = nm
	var quit_after := float(_arg(args, "--quit-after", "0"))
	if quit_after > 0:
		get_tree().create_timer(quit_after).timeout.connect(get_tree().quit)
	var shot := _arg(args, "--shot", "")
	if shot != "":
		_screenshot_later(shot)
	var as_bot := args.has("--bot")
	if args.has("--solo"):
		_start("solo", "", as_bot)
	elif args.has("--host"):
		_start("host", "", as_bot)
	elif args.has("--join"):
		_start("join", _arg(args, "--join", "127.0.0.1"), as_bot)
	elif args.has("--connect") or args.has("--play"):
		_start("join", server_addr, as_bot)


func _arg(args: PackedStringArray, key: String, fallback: String) -> String:
	var i := args.find(key)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else fallback


# ---------------------------------------------------------------------
#  Dedicated server
# ---------------------------------------------------------------------

func _run_server(args: PackedStringArray) -> void:
	var port := int(_arg(args, "--port", str(T.PORT)))
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, T.MAX_PLAYERS)
	if err != OK:
		printerr("[mi] couldn't open UDP port %d (error %d)" % [port, err])
		get_tree().quit(1)
		return
	multiplayer.multiplayer_peer = peer
	world = World.new()
	world.name = "World"
	world.island_id = island_arg if World.SAVE_PATHS.has(island_arg) else "big"
	world.setup_server(_arg(args, "--save", World.SAVE_PATHS[world.island_id]), float(_arg(args, "--speed", "0")))
	world.bots_wanted = bots_arg
	add_child(world)
	print("[mi] island server running on UDP port %d (protocol %d)" % [port, T.PROTOCOL])


# ---------------------------------------------------------------------
#  Settings: remembered name + a secret key that proves a body is yours
# ---------------------------------------------------------------------

func _load_settings() -> void:
	var cf := ConfigFile.new()
	cf.load(SETTINGS_PATH)
	player_key = cf.get_value("player", "key", "")
	if player_key == "":
		var crypto := Crypto.new()
		player_key = crypto.generate_random_bytes(16).hex_encode()
		cf.set_value("player", "key", player_key)
		cf.save(SETTINGS_PATH)


func _save_name(nm: String) -> void:
	var cf := ConfigFile.new()
	cf.load(SETTINGS_PATH)
	cf.set_value("player", "name", nm)
	cf.set_value("player", "key", player_key)
	cf.save(SETTINGS_PATH)


func _saved_name() -> String:
	return _saved("player", "name", "")


func _saved(section: String, key: String, fallback: Variant) -> Variant:
	var cf := ConfigFile.new()
	cf.load(SETTINGS_PATH)
	return cf.get_value(section, key, fallback)


## The mode and refill time picked in the menu, remembered for next time.
func _island_choice() -> Dictionary:
	var choice := {"on": mode_box.selected == 0, "hours": refill_box.get_selected_id(), "together": start_box.selected == 1}
	var cf := ConfigFile.new()
	cf.load(SETTINGS_PATH)
	cf.set_value("island", "ap_on", choice.on)
	cf.set_value("island", "ap_hours", choice.hours)
	cf.set_value("island", "together", choice.together)
	cf.save(SETTINGS_PATH)
	return choice


func _configured_server() -> String:
	# server.txt next to the .exe (or in the project folder when run from Godot) wins.
	var dirs := [OS.get_executable_path().get_base_dir(), ProjectSettings.globalize_path("res://")]
	for d in dirs:
		var f: String = d.path_join("server.txt")
		if FileAccess.file_exists(f):
			var s := FileAccess.get_file_as_string(f).strip_edges()
			if s != "":
				return s
	return T.SERVER_ADDRESS


func _split_addr(addr: String) -> Array:
	var host := addr
	var port := T.PORT
	var c := addr.rfind(":")
	if c > 0 and addr.substr(c + 1).is_valid_int():
		host = addr.substr(0, c)
		port = int(addr.substr(c + 1))
	return [host, port]


func _screenshot_later(path: String) -> void:
	await get_tree().create_timer(3.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("[mi] screenshot saved ", path)


# ---------------------------------------------------------------------
#  Menu
# ---------------------------------------------------------------------

func _build_menu() -> void:
	menu = Control.new()
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	var bg := ColorRect.new()
	bg.color = Color("4cbfe6")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(bg)
	var scroll := ScrollContainer.new()   # at a big text size the panel is taller than the window
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.follow_focus = true
	menu.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("fff6e0")
	sb.set_corner_radius_all(18)
	sb.set_content_margin_all(28)
	sb.border_color = Color("e7c98f")
	sb.set_border_width_all(4)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(360, 0)
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Beyond the Reef"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color("e2584d"))
	box.add_child(title)
	var test_note := Label.new()
	test_note.text = "EXPERIMENTAL 0.10: Play opens your own island on this PC."
	test_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	test_note.add_theme_color_override("font_color", Color("e2584d"))
	box.add_child(test_note)
	var sub := Label.new()
	sub.text = "Your plane went down. Find food, water and each other."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color("7a5c3a"))
	box.add_child(sub)

	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Your name"
	var saved := _saved_name()
	name_edit.text = saved if saved != "" else "Survivor"
	name_edit.max_length = 16
	name_edit.text_submitted.connect(func(_t): play_btn.pressed.emit())
	box.add_child(_labeled("Your name", name_edit))

	# the online server runs an older version, so Play hosts here
	play_btn = _button("Play", func(): _start("host", "", false, ["small", "big", "sector1"][island_box.selected]))
	play_btn.custom_minimum_size = Vector2(0, 52)
	play_btn.add_theme_font_size_override("font_size", 22)
	box.add_child(play_btn)

	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD
	status.custom_minimum_size = Vector2(360, 0)
	status.add_theme_color_override("font_color", Color("b0413e"))
	box.add_child(status)

	var solo := _button("Practice offline (your own island)", func(): _start("solo", ""))
	solo.flat = true
	solo.add_theme_color_override("font_color", Color("9a8466"))
	box.add_child(solo)
	box.add_child(_button(Lang.t("menu.settings"), _open_options))

	# Test on one PC with two copies of the game: copy 1 hosts, copy 2 joins 127.0.0.1 (use different names).
	var test_lbl := Label.new()
	test_lbl.text = "Test with a friend or a second window (use different names):"
	test_lbl.add_theme_color_override("font_color", Color("9a8466"))
	test_lbl.add_theme_font_size_override("font_size", 12)
	box.add_child(test_lbl)
	mode_box = OptionButton.new()
	mode_box.add_item("Action points")
	mode_box.add_item("Real time")
	mode_box.selected = 0 if _saved("island", "ap_on", T.AP_DEFAULT_ON) else 1
	box.add_child(_labeled("Your island's mode (hosting or practising)", mode_box))
	refill_box = OptionButton.new()
	for h in T.AP_REFILL_CHOICES:
		refill_box.add_item("Every %d hours" % h, h)
	refill_box.selected = maxi(0, T.AP_REFILL_CHOICES.find(int(_saved("island", "ap_hours", T.AP_REFILL_HOURS))))
	box.add_child(_labeled("Points refill", refill_box))
	refill_box.disabled = mode_box.selected == 1
	mode_box.item_selected.connect(func(i): refill_box.disabled = i == 1)
	start_box = OptionButton.new()
	start_box.add_item("Spread out")
	start_box.add_item("All together")
	start_box.selected = 1 if _saved("island", "together", false) else 0
	box.add_child(_labeled("First start (Sector 1)", start_box))
	island_box = OptionButton.new()
	island_box.add_item("Small test island")
	island_box.add_item("Big island")
	island_box.add_item("Sector 1")
	island_box.selected = 2   # Sector 1, where the new things are
	box.add_child(_labeled("Island to host", island_box))
	var host_btn := _button("Host a test island on this PC", func(): _start("host", "", false, ["small", "big", "sector1"][island_box.selected]))
	box.add_child(host_btn)
	ip_edit = LineEdit.new()
	ip_edit.text = "127.0.0.1"
	ip_edit.placeholder_text = "Host's address (127.0.0.1 = this PC)"
	box.add_child(ip_edit)
	box.add_child(_button("Join a test island at that address", func(): _start("join", ip_edit.text.strip_edges())))

	menu.set_anchors_preset(Control.PRESET_TOP_LEFT)
	get_viewport().size_changed.connect(_fit_menu)
	Settings.bus.changed.connect(func(_key): _fit_menu())
	_fit_menu()

	if server_addr == "":
		status.text = "The island server isn't set up yet. You can practice offline for now."
	name_edit.grab_focus.call_deferred()


## "Text and menu size" for the title menu.
func _fit_menu() -> void:
	var f := UiScale.factor()
	menu.scale = Vector2(f, f)
	menu.size = (get_viewport().get_visible_rect().size / f).floor()


func _open_options() -> void:
	options = CanvasLayer.new()
	var root := Control.new()
	options.add_child(root)
	var bg := ColorRect.new()
	bg.color = Color("4cbfe6")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var window := SettingsWindow.new()
	window.tab = Settings.get_value("ui.tab")
	window.closed.connect(_close_options)
	window.dismissed.connect(_close_options)
	root.add_child(window)
	add_child(options)
	UiScale.fit(options, root, UiScale.factor())
	Settings.bus.changed.connect(_refit_options)
	menu.hide()


func _refit_options(_key: String) -> void:
	if options != null:
		UiScale.fit(options, options.get_child(0), UiScale.factor())


func _close_options() -> void:
	Settings.bus.changed.disconnect(_refit_options)
	options.queue_free()
	options = null
	menu.show()
	play_btn.grab_focus()


func _labeled(text: String, c: Control) -> Control:
	var v := VBoxContainer.new()
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color("7a5c3a"))
	v.add_child(l)
	v.add_child(c)
	return v


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 38)
	b.pressed.connect(cb)
	return b


## `island`: what the menu picked. Practice and the command line use the big one unless --island says otherwise.
func _start(mode: String, addr: String, as_bot := false, island := "big") -> void:
	status.text = ""
	var nm := name_edit.text.strip_edges()
	if nm == "":
		status.text = "Type a name first."
		return
	_save_name(nm)
	var networked := false
	if mode == "host":
		var peer := ENetMultiplayerPeer.new()
		var err := peer.create_server(T.PORT, T.MAX_PLAYERS)
		if err != OK:
			status.text = "Couldn't host (port %d busy?). Error %d" % [T.PORT, err]
			return
		multiplayer.multiplayer_peer = peer
		networked = true
	elif mode == "join":
		if addr == "":
			status.text = "The island server isn't set up yet. You can practice offline for now."
			return
		var hp := _split_addr(addr)
		var peer := ENetMultiplayerPeer.new()
		var err := peer.create_client(hp[0], hp[1])
		if err != OK:
			status.text = "Couldn't start connecting. Error %d" % err
			return
		multiplayer.multiplayer_peer = peer
	world = World.new()
	world.name = "World"
	world.setup(mode != "join", nm, networked, as_bot)
	world.player_key = player_key
	if mode != "join":
		world.ap_choice = _island_choice()
		world.bots_wanted = bots_arg
		world.island_id = island_arg if World.SAVE_PATHS.has(island_arg) else island
		world.save_path = World.SAVE_PATHS[world.island_id]
	world.leave.connect(_on_leave)
	add_child(world)
	menu.hide()


func _on_leave(reason: String) -> void:
	if world:
		world.queue_free()
		world = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	menu.show()
	status.text = reason
