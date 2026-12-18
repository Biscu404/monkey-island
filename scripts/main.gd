extends Node
## Title menu: type your name, press Play, you're on the shared island.
## The island lives on an always-on server (this same game run with --server).
##
## Command-line flags (after `--`):
##   --server [--port N] [--save PATH] [--speed N]   run the headless island server
##   --connect ADDR[:PORT]   join that server instead of the built-in one
##   --solo | --host | --join IP   offline / LAN testing
##   --artkit   open the art kit showcase straight away (client only)
##   --name N   --bot   --quit-after SEC   --shot file.png

const T = preload("res://scripts/tune.gd")
const World = preload("res://scripts/world.gd")
const ArtKit = preload("res://scripts/art_kit.gd")
const SETTINGS_PATH := "user://settings.cfg"

var menu: Control
var name_edit: LineEdit
var play_btn: Button
var ip_edit: LineEdit
var status: Label
var world: Node
var server_addr := ""
var player_key := ""


func _ready() -> void:
	get_tree().set_auto_accept_quit(true)
	var args := OS.get_cmdline_user_args()
	if args.has("--server") or OS.has_feature("dedicated_server"):
		_run_server(args)
		return

	_load_settings()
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
	elif args.has("--artkit"):
		var at := _arg(args, "--at", "").split(",")      # optional: start at cell x,y with zoom z (for screenshots)
		_open_art_kit(Vector2(float(at[0]), float(at[1])) if at.size() == 2 else Vector2.ZERO, float(_arg(args, "--zoom", "1")), args.has("--rain"), args.has("--labels"))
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
	world.setup_server(_arg(args, "--save", World.SAVE_PATH), float(_arg(args, "--speed", "0")))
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
	var cf := ConfigFile.new()
	cf.load(SETTINGS_PATH)
	return cf.get_value("player", "name", "")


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
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(center)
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
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Monkey Island"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color("e2584d"))
	box.add_child(title)
	var sub := Label.new()
	sub.text = "Your plane went down. Food and water are scarce."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color("7a5c3a"))
	box.add_child(sub)

	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Your name"
	var saved := _saved_name()
	name_edit.text = saved if saved != "" else "Survivor"
	name_edit.max_length = 16
	name_edit.text_submitted.connect(func(_t): _start("join", server_addr))
	box.add_child(_labeled("Your name", name_edit))

	play_btn = _button("Play", func(): _start("join", server_addr))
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

	# Test on one PC with two copies of the game: copy 1 hosts, copy 2 joins 127.0.0.1 (use different names).
	var test_lbl := Label.new()
	test_lbl.text = "Test with a friend or a second window (use different names):"
	test_lbl.add_theme_color_override("font_color", Color("9a8466"))
	test_lbl.add_theme_font_size_override("font_size", 12)
	box.add_child(test_lbl)
	var host_btn := _button("Host a test island on this PC", func(): _start("host", ""))
	box.add_child(host_btn)
	ip_edit = LineEdit.new()
	ip_edit.text = "127.0.0.1"
	ip_edit.placeholder_text = "Host's address (127.0.0.1 = this PC)"
	box.add_child(ip_edit)
	box.add_child(_button("Join a test island at that address", func(): _start("join", ip_edit.text.strip_edges())))

	var kit_btn := _button("View art kit", func(): _open_art_kit())
	kit_btn.flat = true
	kit_btn.add_theme_color_override("font_color", Color("9a8466"))
	box.add_child(kit_btn)

	if server_addr == "":
		status.text = "The island server isn't set up yet. You can practice offline for now."
	name_edit.grab_focus.call_deferred()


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


func _start(mode: String, addr: String, as_bot := false) -> void:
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
	world.leave.connect(_on_leave)
	add_child(world)
	menu.hide()


## Showcase of the island art kit (art/kit/): every map piece placed in a small walkable island. Client only.
func _open_art_kit(start_cell := Vector2.ZERO, zoom := 1.0, rain := false, names := false) -> void:
	var kit := ArtKit.new()
	kit.start_cell = start_cell
	kit.start_zoom = zoom
	kit.rain_on = rain
	kit.start_labels = names
	kit.name = "ArtKit"
	kit.leave.connect(func(_r: String):
		kit.queue_free()
		menu.show())
	add_child(kit)
	menu.hide()


func _on_leave(reason: String) -> void:
	if world:
		world.queue_free()
		world = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	menu.show()
	status.text = reason
