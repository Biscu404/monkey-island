extends Node
## Title menu: Play solo / Host / Join. Also reads command-line flags for quick testing:
##   --solo | --host | --join <ip>    --name <name>    --bot    --quit-after <sec>    --shot <file.png>

const T = preload("res://scripts/tune.gd")
const World = preload("res://scripts/world.gd")

var menu: Control
var name_edit: LineEdit
var ip_edit: LineEdit
var status: Label
var world: Node


func _ready() -> void:
	get_tree().set_auto_accept_quit(true)
	_build_menu()
	var args := OS.get_cmdline_user_args()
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


func _arg(args: PackedStringArray, key: String, fallback: String) -> String:
	var i := args.find(key)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else fallback


func _screenshot_later(path: String) -> void:
	await get_tree().create_timer(3.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("[mi] screenshot saved ", path)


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
	name_edit.text = "Survivor"
	name_edit.max_length = 16
	box.add_child(_labeled("Name", name_edit))

	box.add_child(_button("Play solo", func(): _start("solo", "")))
	box.add_child(_button("Host a game (friends join you)", func(): _start("host", "")))
	ip_edit = LineEdit.new()
	ip_edit.text = "127.0.0.1"
	ip_edit.placeholder_text = "Host's IP address"
	var row := HBoxContainer.new()
	ip_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(ip_edit)
	row.add_child(_button("Join", func(): _start("join", ip_edit.text.strip_edges())))
	box.add_child(_labeled("Join a friend", row))

	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD
	status.custom_minimum_size = Vector2(360, 0)
	status.add_theme_color_override("font_color", Color("b0413e"))
	box.add_child(status)

	var reset := _button("Start a fresh island (deletes your save)", _reset_save)
	reset.flat = true
	reset.add_theme_color_override("font_color", Color("9a8466"))
	box.add_child(reset)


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


func _reset_save() -> void:
	if FileAccess.file_exists(World.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(World.SAVE_PATH))
	status.text = "Fresh island ready. Next time you play solo or host, it starts over."


func _start(mode: String, ip: String, as_bot := false) -> void:
	status.text = ""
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
		var peer := ENetMultiplayerPeer.new()
		var err := peer.create_client(ip if ip != "" else "127.0.0.1", T.PORT)
		if err != OK:
			status.text = "Couldn't start connecting. Error %d" % err
			return
		multiplayer.multiplayer_peer = peer
	world = World.new()
	world.name = "World"
	world.setup(mode != "join", name_edit.text, networked, as_bot)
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
