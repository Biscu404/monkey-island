extends Node
## Title menu: type your name, press Play, you're on the shared island.
## The island lives on an always-on server (this same game run with --server).
##
## Command-line flags (after `--`):
##   --server [--port N] [--save PATH] [--speed N]   run the headless island server
##   --connect ADDR[:PORT]   join that server instead of the built-in one
##   --solo | --host | --join IP   offline / LAN testing
##   --island small|big|sector1   which island to run (default big; the menu's Host button defaults to small)
##   --name N   --bot   --quit-after SEC   --shot file.png   --menu day|night (which title picture)
##   --bots N   N computer survivors, on the small test island only (an online server allows 4 at most)

const T = preload("res://scripts/tune.gd")
const World = preload("res://scripts/world.gd")
const TitleMenu = preload("res://scripts/title_menu.gd")
const Settings = preload("res://scripts/settings.gd")
const SettingsWindow = preload("res://scripts/settings_window.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Lang = preload("res://scripts/lang.gd")
const Music = preload("res://scripts/music.gd")
const Touch = preload("res://scripts/touch.gd")

var menu: TitleMenu
var music: Music
var options: CanvasLayer   # the settings window over the title menu, while it is open
var island_arg := ""
var bots_arg := 0
var world: Node
var world_runs_without_us := false
var server_addr := ""
var player_key := ""


func _ready() -> void:
	if Touch.wanted():   # a phone's scale is never whole: blended pixel letters come out soft
		get_tree().root.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	get_tree().set_auto_accept_quit(true)
	var args := OS.get_cmdline_user_args()
	island_arg = _arg(args, "--island", "")
	bots_arg = int(_arg(args, "--bots", "0"))
	if args.has("--server") or OS.has_feature("dedicated_server"):
		_run_server(args)
		return

	_load_settings()
	Settings.phone = Touch.wanted()
	Settings.load_file()
	if not args.has("--bot"):
		Settings.apply_all()
		get_viewport().size_changed.connect(Settings.follow_window)
	server_addr = _arg(args, "--connect", _configured_server())
	music = Music.new()
	add_child(music)
	_build_menu(_arg(args, "--menu", ""))
	var nm := _arg(args, "--name", "")
	if nm != "":
		menu.name_edit.text = nm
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
	cf.load(Settings.path)
	player_key = cf.get_value("player", "key", "")
	if player_key == "":
		var crypto := Crypto.new()
		player_key = crypto.generate_random_bytes(16).hex_encode()
		cf.set_value("player", "key", player_key)
		cf.save(Settings.path)


func _save_name(nm: String) -> void:
	var cf := ConfigFile.new()
	cf.load(Settings.path)
	cf.set_value("player", "name", nm)
	cf.set_value("player", "key", player_key)
	cf.save(Settings.path)


func _saved_name() -> String:
	return _saved("player", "name", "")


func _saved(section: String, key: String, fallback: Variant) -> Variant:
	var cf := ConfigFile.new()
	cf.load(Settings.path)
	return cf.get_value(section, key, fallback)


## The mode and refill time picked on the friend page, remembered for next time.
func _island_choice() -> Dictionary:
	var choice := menu.choice()
	var cf := ConfigFile.new()
	cf.load(Settings.path)
	cf.set_value("island", "ap_on", choice.on)
	cf.set_value("island", "ap_hours", choice.hours)
	cf.set_value("island", "together", choice.together)
	cf.save(Settings.path)
	return choice


## What the title menu needs to show day or night: the island's sky clock as you last saw it, when, and
## whether that island goes on without you. Its own section, so the name and the key are never touched.
func _remember_sky() -> void:
	if world == null or world.S.is_empty() or not world.S.has("sky"):
		return
	var cf := ConfigFile.new()
	cf.load(Settings.path)
	cf.set_value("last_island", "sky", float(world.S.sky))
	cf.set_value("last_island", "at", Time.get_unix_time_from_system())
	cf.set_value("last_island", "runs", world_runs_without_us)
	cf.save(Settings.path)
	menu.remembered = {"sky": float(world.S.sky), "at": Time.get_unix_time_from_system(), "runs": world_runs_without_us}


func _notification(what: int) -> void:
	if (what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED) and menu != null:
		_remember_sky()
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and menu != null:
		_go_back()


## Android's back button: Esc, and from the bare title screen it leaves the game.
func _go_back() -> void:
	if menu.visible and options == null and not menu.friend.visible and not menu.credits.visible:
		_remember_sky()
		get_tree().quit()
		return
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ESCAPE
		key.physical_keycode = KEY_ESCAPE
		key.pressed = down
		Input.parse_input_event(key)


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

func _build_menu(forced := "") -> void:
	menu = TitleMenu.new()
	menu.forced = forced if forced in ["day", "sunset", "night"] else ""
	for key in ["sky", "at", "runs"]:
		var v: Variant = _saved("last_island", key, "")
		if not (v is String):
			menu.remembered[key] = v
	add_child(menu)
	var saved := _saved_name()
	menu.name_edit.text = saved if saved != "" else "Survivor"
	menu.set_choice(_saved("island", "ap_on", T.AP_DEFAULT_ON), int(_saved("island", "ap_hours", T.AP_REFILL_HOURS)),
		_saved("island", "together", false))
	menu.wake.connect(_wake_up)
	menu.solo.connect(func(): _start("solo", "", false, "sector1"))   # the big map isn't ready
	menu.host.connect(func(): _start("host", "", false, menu.island_pick.value))
	menu.join.connect(func(addr): _start("join", addr))
	menu.settings.connect(_open_options)
	menu.leave.connect(func(): get_tree().quit())
	if server_addr == "":
		menu.say("The island server isn't set up yet. You can practice offline for now.")


## "Wake up on the island": everyone joins the shared island on the online server.
func _wake_up() -> void:
	# building the island freezes the game for a while: say so, and let that reach the screen first
	menu.say("Waking up... this takes a little while.")
	for i in 2:
		await get_tree().process_frame
	_start("join", server_addr)


func _open_options() -> void:
	options = CanvasLayer.new()
	var root := Control.new()
	options.add_child(root)
	var window := SettingsWindow.new()
	window.tab = Settings.get_value("ui.tab")
	window.closed.connect(_close_options)
	window.dismissed.connect(_close_options)
	root.add_child(window)
	add_child(options)
	UiScale.fit(options, root, UiScale.factor())
	Settings.bus.changed.connect(_refit_options)
	menu.cover(true)


func _refit_options(_key: String) -> void:
	if options != null:
		UiScale.fit(options, options.get_child(0), UiScale.factor())


func _close_options() -> void:
	Settings.bus.changed.disconnect(_refit_options)
	options.queue_free()
	options = null
	menu.cover(false)


## `island`: what the menu picked. Practice and the command line use the big one unless --island says otherwise.
func _start(mode: String, addr: String, as_bot := false, island := "big") -> void:
	menu.say("")
	var nm: String = menu.name_edit.text.strip_edges()
	if nm == "":
		menu.say("Type a name first.")
		return
	_save_name(nm)
	var networked := false
	if mode == "host":
		var peer := ENetMultiplayerPeer.new()
		var err := peer.create_server(T.PORT, T.MAX_PLAYERS)
		if err != OK:
			menu.say("Couldn't host (port %d busy?). Error %d" % [T.PORT, err])
			return
		multiplayer.multiplayer_peer = peer
		networked = true
	elif mode == "join":
		if addr == "":
			menu.say("The island server isn't set up yet. You can practice offline for now.")
			return
		var hp := _split_addr(addr)
		var peer := ENetMultiplayerPeer.new()
		var err := peer.create_client(hp[0], hp[1])
		if err != OK:
			menu.say("Couldn't start connecting. Error %d" % err)
			return
		multiplayer.multiplayer_peer = peer
	world = World.new()
	world.name = "World"
	world.setup(mode != "join", nm, networked, as_bot)
	world.player_key = player_key
	if mode == "join":
		# build the island the server runs before connecting: built afterwards, it froze the game long
		# enough for the server to drop the player
		world.island_id = "sector1"
	if mode != "join":
		world.ap_choice = _island_choice()
		world.bots_wanted = bots_arg
		world.island_id = island_arg if World.SAVE_PATHS.has(island_arg) else island
		world.save_path = World.SAVE_PATHS[world.island_id]
	world_runs_without_us = mode == "join"
	world.leave.connect(_on_leave)
	add_child(world)
	menu.hide()


func _on_leave(reason: String) -> void:
	if reason != "":
		print("[mi] left the island: ", reason)
	_remember_sky()
	if reason.begins_with("You died:"):
		music.died()
	if world:
		world.queue_free()
		world = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	menu.message = reason
	menu.show()
