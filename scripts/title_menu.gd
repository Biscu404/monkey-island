extends Control
## The title menu: the beach by day, the sea at sunset or the campfire by night, the logo, your name and four hanging planks.
## It only draws and asks; main.gd does the starting. Art in art/title/, 1 art pixel = 2 screen units.

signal wake       # play on the island
signal solo
signal host
signal join(address: String)
signal settings
signal leave

const Widgets = preload("res://scripts/menu_widgets.gd")
const Pix = preload("res://scripts/pix.gd")
const UiTheme = preload("res://scripts/ui_theme.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Touch = preload("res://scripts/touch.gd")
const Settings = preload("res://scripts/settings.gd")
const Lang = preload("res://scripts/lang.gd")
const Night = preload("res://scripts/night.gd")
const CreditsPage = preload("res://scripts/credits_page.gd")
const T = preload("res://scripts/tune.gd")
const BEACH := preload("res://art/title/beach_4_frames.png")
const CLEARING := preload("res://art/title/night.png")
const LOGO := preload("res://art/title/logo.png")
const LOGO_NIGHT := preload("res://art/title/logo_night.png")
const PalmArt = preload("res://scripts/palm_art.gd")
const Decor = preload("res://scripts/island_decor.gd")
const GULL_DOWN := preload("res://art/things/gull_down.png")
const SMOKE := preload("res://art/builds/smoke.png")
const CRAB := preload("res://art/animals/crab.png")
const GULL := preload("res://art/things/gull_up.png")
const GULL_SHADOW := preload("res://art/things/gull_shadow.png")
const DOWN := preload("res://art/survivor/down.png")
const FIRE := preload("res://art/builds/campfire_lit.png")
const FLAMES := preload("res://art/builds/fire_big.png")
const SPARK := preload("res://art/ui/spark.png")

## The sunset pictures, "b" the usual one and "c" the rare one: four frames of 640x360 under each other, and
## a palm sheet laid out like the game's own. Without the "b" picture the menu has no sunset.
const SUNSET_PICTURE := "res://art/title/sunset_%s_4_frames.png"
const SUNSET_PALM_SHEET := "res://art/title/palms_%s.png"
## [palm picture of the game, its foot] and where the gulls start, for each sunset picture
const SUNSET_PALMS := {"b": [[4, Vector2(626, 290)], [2, Vector2(30, 300)], [5, Vector2(622, 346)]],
	"c": [[4, Vector2(622, 284)], [2, Vector2(34, 306)], [5, Vector2(620, 344)]]}
const SUNSET_GULLS := {"b": [Vector2(300, 84), Vector2(322, 92), Vector2(356, 70)], "c": []}
const SUNSET_FIRE := Vector2(392, 271)   # the flames of the fire painted into "c"
const GULL_DUSK := Color(0.28, 0.16, 0.32)
const ART := Vector2(640, 360)
## [palm picture of the game, its foot], back to front; tools/title_art/beach.py paints their shade
const PALM_AT := [[0, Vector2(96, 204)], [4, Vector2(612, 214)], [4, Vector2(58, 232)], [2, Vector2(108, 286)], [5, Vector2(28, 298)], [0, Vector2(540, 326)]]
const ENGINE_SMOKE := Vector2(588, 236)
const Z_AT := Vector2(180, 204)   # over the sleeper's head
const CRAB_AT := [Vector2(190, 262), Vector2(418, 216), Vector2(208, 316)]
const GULL_AT := [Vector2(128, 92), Vector2(150, 104), Vector2(520, 52)]
const FIRE_AT := Vector2(362, 250)
const NIGHT_SHIFT := -182     # art pixels: the night menu stands on the left
const FADE := 1.0

var forced := ""              # "day", "sunset" or "night" from the command line
var remembered := {}          # {sky, at, runs} from the last island; empty if never
var kind := "day"
var sunset_look := "b"        # which sunset picture, rolled each time the sunset comes up
var _sunset_art := {}         # path -> texture: held, or it is freed before it reaches the screen
var name_edit: LineEdit
var message := ""
var t := 0.0
var fade := 1.0
var old_kind := "day"
var old_scene: Control
var scene: Control
var ropes: Control
var logo: Control
var stack: Control
var status_paper: PanelContainer
var status_text: Widgets.Text
var name_paper: PanelContainer
var planks: Array[Widgets.Plank] = []
var link: Button
var credits_link: Button
var credits: CreditsPage
var version: Widgets.Text
var dim: ColorRect
var friend: Control
var mode_pick: Widgets.Picker
var refill_pick: Widgets.Picker
var start_pick: Widgets.Picker
var island_pick: Widgets.Picker
var ip_edit: LineEdit
var host_btn: Widgets.Plank
var join_btn: Widgets.Plank
var friend_back: Widgets.Plank
var _covered := false        # the settings window lies over the picture


## "day", "sunset" or "night" for an island whose sky clock showed `sky` `secs` real seconds ago. Without
## `sunsets` the evening is split between day and night by how dark it is.
static func picture_at(sky: float, secs: float, sunsets := true) -> String:
	var then := {"sky": sky + maxf(secs, 0.0)}
	if sunsets and Night.look(then) == "sunset":
		return "sunset"
	return "night" if Night.darkness(then) >= 0.5 else "day"


## The picture for what was remembered of the last island (never played or broken: the beach).
static func picture_of(last: Dictionary, now: float, sunsets := true) -> String:
	var sky: Variant = last.get("sky")
	var at: Variant = last.get("at")
	var runs: Variant = last.get("runs")
	if not (sky is float or sky is int) or not (at is float or at is int) or not runs is bool:
		return "day"
	if is_nan(sky) or is_inf(sky):
		return "day"
	return picture_at(sky, now - at if runs else 0.0, sunsets)


static func has_sunset(look: String) -> bool:
	return ResourceLoader.exists(SUNSET_PICTURE % look)


## The sunset picture for a throw of the dice from 0 to 1.
static func sunset_of(roll: float) -> String:
	return "c" if roll < T.SUNSET_RARE_CHANCE else "b"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	theme = UiTheme.get_theme()
	kind = _picture()
	_roll_sunset()
	old_scene = _layer(_draw_scene.bind(true))
	scene = _layer(_draw_scene.bind(false))
	move_child(scene, 0)        # the old picture lies over the new one and fades away
	dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.047, 0.1, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.hide()
	add_child(dim)
	ropes = _layer(_draw_ropes)
	logo = _layer(_draw_logo)
	_build_stack()
	version = Widgets.Text.new(Lang.t("title.version"), Widgets.LIGHT)
	version.edge = true
	add_child(version)
	_build_friend()
	_build_credits()
	old_scene.hide()
	resized.connect(_place)
	Settings.bus.changed.connect(func(_key): _place())
	_place()
	planks[0].grab_focus.call_deferred()


func _picture() -> String:
	var sunsets := has_sunset("b")
	if forced != "":
		return "day" if forced == "sunset" and not sunsets else forced
	return picture_of(remembered, Time.get_unix_time_from_system(), sunsets)


func _roll_sunset() -> void:
	sunset_look = sunset_of(randf())
	if not has_sunset(sunset_look):
		sunset_look = "b"


func _layer(cb: Callable) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): cb.call())
	add_child(c)
	return c


func _paper() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiTheme.paper())
	return p


func _field(edit: LineEdit) -> LineEdit:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Widgets.FIELD
	sb.border_color = Widgets.FIELD_RIM
	sb.set_border_width_all(2)
	sb.set_content_margin_all(2)
	sb.content_margin_left = 8
	edit.add_theme_stylebox_override("normal", sb)
	var on := sb.duplicate()
	on.border_color = Widgets.GOLD
	edit.add_theme_stylebox_override("focus", on)
	edit.add_theme_color_override("font_color", Widgets.INK)
	edit.add_theme_color_override("caret_color", Widgets.INK)
	edit.add_theme_font_size_override("font_size", 18)
	return edit


func _plank_at(parent: Control, label: String, rect: Rect2, cb: Callable) -> Widgets.Plank:
	var b := Widgets.Plank.new(label, rect.size.x, rect.size.y)
	b.position = rect.position
	b.pressed.connect(cb)
	b.mouse_entered.connect(b.grab_focus)
	parent.add_child(b)
	return b


func _build_stack() -> void:
	stack = Control.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stack)
	status_paper = _paper()
	status_text = Widgets.Text.new("", Color("9c3a30"), true)
	status_text.align = HORIZONTAL_ALIGNMENT_CENTER
	status_text.custom_minimum_size.x = 440
	status_paper.add_child(status_text)
	status_paper.hide()
	stack.add_child(status_paper)
	name_paper = _paper()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	name_paper.add_child(col)
	col.add_child(Widgets.Text.new(Lang.t("title.name"), Widgets.SOFT))
	name_edit = _field(LineEdit.new())
	name_edit.max_length = 16
	name_edit.text_submitted.connect(func(_t): planks[1 if Touch.wanted() else 0].pressed.emit())
	col.add_child(name_edit)
	stack.add_child(name_paper)
	for entry in [["title.wake", wake.emit], ["title.solo", solo.emit], ["title.settings", settings.emit], ["title.leave", leave.emit]]:
		planks.append(_plank_at(stack, Lang.t(entry[0]), Rect2(0, 0, 344, 48), entry[1]))
	# the online server runs an older version: a phone can only practise until both are updated
	planks[0].visible = not Touch.wanted()
	link = FriendLink.new()
	link.label = Lang.t("title.friend")
	link.size = Vector2(344, 44)
	link.pressed.connect(open_friend)
	link.mouse_entered.connect(link.grab_focus)
	link.visible = not Touch.wanted()   # its words are about a PC, and phones practise alone for now
	stack.add_child(link)


## The small line under the planks: no wood, gold letters when picked.
class FriendLink extends Button:
	var label := ""

	func _init() -> void:
		for look in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			add_theme_stylebox_override(look, StyleBoxEmpty.new())

	func _draw() -> void:
		var w: float = load("res://scripts/menu_widgets.gd").text_width(label)
		var at := Vector2(roundf((size.x - w) / 2.0), roundf(size.y / 2.0) - 12.0)
		var col: Color = Color("ffd884") if has_focus() or is_hovered() else Color("f0e2c4")
		load("res://scripts/menu_widgets.gd").write(self, at, label, col, true)


# --- the friend page ----------------------------------------------------------

func _build_friend() -> void:
	friend = Control.new()
	friend.size = Vector2(600, 560)
	friend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiTheme.frame())
	frame.size = friend.size
	friend.add_child(frame)
	frame.add_child(_paper())
	_text(friend, Lang.t("title.friend"), Vector2(52, 40), Widgets.HEAD)
	var rows := [Lang.t("friend.mode"), Lang.t("friend.refill"), Lang.t("friend.start"), Lang.t("friend.island")]
	for i in rows.size():
		_text(friend, rows[i], Vector2(52, 98 + i * 56), Widgets.INK)
	var hours: Array = T.AP_REFILL_CHOICES
	mode_pick = Widgets.Picker.new([0, 1], [Lang.t("friend.mode.ap"), Lang.t("friend.mode.real")], 292)
	refill_pick = Widgets.Picker.new(hours, hours.map(func(h): return Lang.t("friend.refill.hours") % h), 292)
	start_pick = Widgets.Picker.new([0, 1], [Lang.t("friend.start.spread"), Lang.t("friend.start.together")], 292)
	island_pick = Widgets.Picker.new(["small", "big", "sector1"],
		[Lang.t("friend.island.small"), Lang.t("friend.island.big"), Lang.t("friend.island.sector1")], 292)
	var picks := [mode_pick, refill_pick, start_pick, island_pick]
	for i in picks.size():
		picks[i].position = Vector2(256, 90 + i * 56)
		friend.add_child(picks[i])
	mode_pick.picked.connect(func(v): refill_pick.set_greyed(v == 1))
	host_btn = _plank_at(friend, Lang.t("friend.host"), Rect2(100, 318, 400, 48), host.emit)
	_text(friend, Lang.t("friend.address"), Vector2(52, 396), Widgets.INK)
	ip_edit = _field(LineEdit.new())
	ip_edit.text = "127.0.0.1"
	ip_edit.position = Vector2(256, 390)
	ip_edit.size = Vector2(292, 36)
	ip_edit.text_submitted.connect(func(_t): join_btn.pressed.emit())
	friend.add_child(ip_edit)
	join_btn = _plank_at(friend, Lang.t("friend.join"), Rect2(52, 448, 244, 48), func(): join.emit(ip_edit.text.strip_edges()))
	friend_back = _plank_at(friend, Lang.t("friend.back"), Rect2(304, 448, 244, 48), close_friend)
	friend.hide()
	add_child(friend)


func _text(parent: Control, text: String, at: Vector2, col: Color) -> void:
	var l := Widgets.Text.new(text, col)
	l.position = at
	parent.add_child(l)


# --- the credits page ----------------------------------------------------------

func _build_credits() -> void:
	credits_link = FriendLink.new()
	credits_link.label = Lang.t("title.credits")
	credits_link.size = Vector2(120, 44)
	credits_link.pressed.connect(open_credits)
	credits_link.mouse_entered.connect(credits_link.grab_focus)
	add_child(credits_link)
	credits = CreditsPage.new()
	credits.closed.connect(func():
		_show_parts()
		credits_link.grab_focus())
	add_child(credits)


func open_credits() -> void:
	credits.open()
	_show_parts()


## The saved choices, filled in from the settings file by main.gd.
func set_choice(on: bool, hours: int, together: bool) -> void:
	mode_pick.show_value(0 if on else 1)
	refill_pick.show_value(hours if T.AP_REFILL_CHOICES.has(hours) else T.AP_REFILL_HOURS)
	start_pick.show_value(1 if together else 0)
	island_pick.show_value("sector1")   # where the new things are
	refill_pick.set_greyed(not on)


func choice() -> Dictionary:
	return {"on": mode_pick.value == 0, "hours": refill_pick.value, "together": start_pick.value == 1}


func open_friend() -> void:
	friend.show()
	_show_parts()
	host_btn.grab_focus()


func close_friend() -> void:
	friend.hide()
	_show_parts()
	link.grab_focus()


## The settings window lies over the picture, darker, and takes the place of the planks.
func cover(on: bool) -> void:
	_covered = on
	_show_parts()
	if not on:
		planks[2].grab_focus()


func _show_parts() -> void:
	var away := _covered or friend.visible or credits.visible
	for c in [stack, logo, ropes, version, credits_link]:
		c.visible = not away
	dim.visible = away


func _unhandled_input(event: InputEvent) -> void:
	if friend.visible and not _covered and is_visible_in_tree() and event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode == KEY_ESCAPE:
		close_friend()
		get_viewport().set_input_as_handled()


# --- what is written on it ----------------------------------------------------

func say(text: String) -> void:
	message = text
	status_text.text = text
	status_paper.visible = text != ""
	if text != "" and friend.visible:
		close_friend()
	if text != "" and credits.visible:
		credits.close()
	_place()


## Everything is laid out in screen units on a 1280x720 middle. The logo and the pictures stay at whole art
## pixels; the paper and planks grow with "Text and menu size" as far as the window has room.
func _place() -> void:
	var view := size
	if view.x <= 0.0:
		return
	var left := kind != "day"   # the sunset and the night keep their right side for the picture
	var top := maxf(floorf((view.y - 720.0) / 2.0), 0.0)
	var mid: float = (320 + NIGHT_SHIFT) * 2.0 if left else floorf(view.x / 2.0)
	var f := UiScale.factor()
	var gap := 14.0 if f <= 1.0 else 8.0
	var said := 0.0
	if message != "":
		status_paper.size = Vector2(472, 0)
		status_text.size.x = 444
		said = status_paper.get_combined_minimum_size().y + 8.0
	var shown := float(planks.filter(func(b): return b.visible).size())
	var from := top + (232.0 if message == "" else 184.0)
	var tall := said + name_paper.get_combined_minimum_size().y + 14.0 + shown * 48.0 + (shown - 1.0) * gap + 12.0 + 44.0
	var k := clampf((view.y - 36.0 - from) / tall, 0.6, f)
	stack.scale = Vector2(k, k)
	stack.position = Vector2(roundf(mid - 172.0 * k), from)
	status_paper.position = Vector2(-64, 0)
	status_paper.size = Vector2(472, maxf(said - 8.0, 0.0))
	name_paper.position = Vector2(0, said)
	var paper_tall := name_paper.get_combined_minimum_size().y
	name_paper.size = Vector2(344, paper_tall)
	var y := said + paper_tall + 14.0
	for b in planks.filter(func(x): return x.visible):
		b.position = Vector2(0, y)
		b.size = b.custom_minimum_size
		y += 48.0 + gap
	link.position = Vector2(0, y - gap + 12.0)
	version.position = Vector2(12, view.y - 30.0)
	var fk := minf(f, minf(view.x / 612.0, view.y / 572.0))
	friend.scale = Vector2(fk, fk)
	friend.position = ((view - friend.size * fk) / 2.0).floor()
	credits_link.position = Vector2(view.x - 132.0, view.y - 52.0)
	var ck := minf(f, minf(view.x / 772.0, view.y / 612.0))
	credits.scale = Vector2(ck, ck)
	credits.position = ((view - credits.size * ck) / 2.0).floor()
	logo.queue_redraw()
	ropes.queue_redraw()


# --- the picture ----------------------------------------------------------------

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		var on := is_visible_in_tree()
		set_process(on)        # nothing runs or draws while you are on the island
		if on and scene != null:
			_turn(_picture(), false)   # back from the island: the right picture at once
			say(message)


func _process(dt: float) -> void:
	t += dt
	var now := _picture()
	if now != kind:
		_turn(now, not Settings.get_value("access.calm"))
	if fade < 1.0:
		fade = minf(fade + dt / FADE, 1.0)
		old_scene.modulate.a = 1.0 - fade
		old_scene.queue_redraw()
		if fade >= 1.0:
			old_scene.hide()
	scene.queue_redraw()


func _turn(to: String, slowly: bool) -> void:
	old_kind = kind
	kind = to
	if to == "sunset":
		_roll_sunset()
	fade = 0.0 if slowly and old_kind != to else 1.0
	old_scene.visible = fade < 1.0
	old_scene.modulate.a = 1.0
	old_scene.queue_redraw()
	scene.queue_redraw()
	_place()


## Art pixels to screen units: covers the window, cut at the sides, never stretched.
func _art_view() -> Array:
	var s := maxf(size.x / ART.x, size.y / ART.y)
	return [((size - ART * s) / 2.0).floor(), s]


func _draw_logo() -> void:
	var top := maxf(floorf((size.y - 720.0) / 2.0), 0.0)
	var x: float = 199.0 * 2.0 + floorf((size.x - 1280.0) / 2.0)
	if kind != "day":
		x = 18.0 * 2.0
	var tex: Texture2D = LOGO if kind == "day" else LOGO_NIGHT
	logo.draw_texture_rect(tex, Rect2(Vector2(x, top + 32.0), tex.get_size() * 2.0), false)


## Two ropes from behind the logo down to the last plank.
func _draw_ropes() -> void:
	var top := maxf(floorf((size.y - 720.0) / 2.0), 0.0) + 144.0
	var k := stack.scale.x
	var bottom := stack.position.y + (planks[-1].position.y + 24.0) * k
	for x in [32.0, 310.0]:
		ropes.draw_set_transform(Vector2(stack.position.x + x * k, top), 0.0, Vector2(k, 1))
		Widgets.rope(ropes, 0.0, 0.0, bottom - top)
	ropes.draw_set_transform(Vector2.ZERO)


func _draw_scene(old: bool) -> void:
	var c := old_scene if old else scene
	var av := _art_view()
	c.draw_set_transform(av[0], 0.0, Vector2(av[1], av[1]))
	match old_kind if old else kind:
		"night":
			_draw_night(c)
		"sunset":
			_draw_sunset(c)
		_:
			_draw_day(c)
	c.draw_set_transform(Vector2.ZERO)


func _draw_day(c: Control) -> void:
	var calm: bool = Settings.get_value("access.calm")
	var surf := int(t * (1.0 if calm else 3.0)) % 4
	c.draw_texture_rect_region(BEACH, Rect2(Vector2.ZERO, ART), Rect2(0, surf * ART.y, ART.x, ART.y))
	var move := 0.0 if calm else t
	for i in CRAB_AT.size():
		# a few steps to one side, a rest, then back again
		var round := int(move / 4.0 + i * 0.37)
		var into := fposmod(move + i * 1.5, 4.0)
		var walking := not calm and into < 1.6
		var went := clampf(into / 1.6, 0.0, 1.0) * 14.0
		var off: float = went if round % 2 == 0 else 14.0 - went
		var frame := int(t * 8.0) % 4 if walking else 0
		c.draw_texture_rect_region(CRAB, Rect2((CRAB_AT[i] + Vector2(0.0 if calm else off, 0)).round(), Vector2(18, 14)),
			Rect2(frame * 18, 14 if walking else 0, 18, 14))
	c.draw_texture(DOWN, Vector2(166, 204))
	# the sleeper's z's, and what still smoulders in the engine
	var z_time := 0.5 if calm else t * 0.45
	for i in 3:
		var k := fmod(z_time + i / 3.0, 1.0)
		var size := 3 + int(k * 4.0)
		var at := (Z_AT + Vector2(k * 14.0 + sin(k * 5.0) * 2.0, -k * 26.0)).round()
		_draw_z(c, at + Vector2.ONE, size, Color(0.11, 0.06, 0.19, 0.7 * (1.0 - k * 0.7)))
		_draw_z(c, at, size, Color(1, 1, 1, 1.0 - k * 0.7))
	var puff_time := 0.6 if calm else t * 0.22
	for i in 5:
		var k := fmod(puff_time + i / 5.0, 1.0)
		var size := (SMOKE.get_size() * (0.7 + 1.3 * k)).round()
		var at := ENGINE_SMOKE + Vector2(sin(k * 5.0 + i) * 4.0 + k * 16.0, -k * 70.0)
		c.draw_texture_rect(SMOKE, Rect2((at - size / 2.0).round(), size), false, Color(0.42, 0.4, 0.45, 0.85 * (1.0 - k)))
	for i in PALM_AT.size():
		_draw_palm(c, PALM_AT[i][0], PALM_AT[i][1], 2 if calm else Decor.palm_frame(i * 2.1, t * 1.6))
	for i in GULL_AT.size():
		var at: Vector2 = GULL_AT[i]
		at.x = fposmod(at.x + move * 9.0 + 20.0, ART.x + 40.0) - 20.0
		var bob := 0.0 if calm else sin(t * 1.4 + i * 2.0) * 3.0
		var wings := GULL if calm or fmod(t + i * 0.7, 2.4) > 1.2 or int(t * 6.0) % 2 == 0 else GULL_DOWN
		c.draw_texture(GULL_SHADOW, (at + Vector2(6, 22)).round())
		c.draw_texture(wings, (at + Vector2(0, bob)).round())


## One of the game's own palms, in its wind frame `k`, with its coconuts.
func _draw_palm(c: Control, picture: int, foot: Vector2, k: int) -> void:
	var art: Dictionary = PalmArt.PALMS[picture]
	var r: Rect2 = art.frame
	r.position.x += r.size.x * k
	c.draw_texture_rect_region(PalmArt.ATLAS, Rect2(foot - art.foot, r.size), r)
	var nut: Rect2 = PalmArt.LITTLE_NUT if art.small else PalmArt.NUT
	for i in (2 if art.small else 3):
		var at: Vector2 = foot + art.nuts[i] + Vector2(art.sway[k], 0)
		c.draw_texture_rect_region(PalmArt.ATLAS, Rect2((at - nut.size / 2.0).round(), nut.size), nut)


func _draw_z(c: Control, at: Vector2, size: int, col: Color) -> void:
	c.draw_rect(Rect2(at, Vector2(size, 1)), col)
	c.draw_rect(Rect2(at + Vector2(0, size - 1), Vector2(size, 1)), col)
	for i in range(1, size - 1):
		c.draw_rect(Rect2(at + Vector2(size - 1 - i, i), Vector2.ONE), col)


func _draw_night(c: Control) -> void:
	var calm: bool = Settings.get_value("access.calm")
	c.draw_texture(CLEARING, Vector2.ZERO)
	c.draw_texture(FIRE, FIRE_AT)
	_draw_flames(c, FIRE_AT + Vector2(0, -1), 0.55, calm)
	if calm:
		return
	for i in 14:
		var at := Vector2(210 + (i * 137) % 410, 90 + (i * 89) % 250)
		at += Vector2(sin(t * 0.4 + i) * 4.0, cos(t * 0.3 + i * 2.0) * 3.0)
		var blink := clampf(sin(t * 1.3 + i * 2.4) * 2.0, 0.0, 1.0)
		c.draw_rect(Rect2(at.round(), Vector2.ONE), Color(0.84, 0.94, 0.55, blink))


## The flames over a painted or drawn campfire, `at` their top left corner, and the sparks that rise from it.
func _draw_flames(c: Control, at: Vector2, strength: float, calm: bool) -> void:
	var frame := int(t * (3.0 if calm else 8.0)) % 3
	c.draw_texture_rect_region(FLAMES, Rect2(at, Vector2(24, 20)), Rect2(frame * 24, 0, 24, 20), Color(1, 0.8, 0.6, strength))
	if calm:
		return
	for i in 12:
		var k := fmod(t * 0.3 + i * 0.173, 1.0)
		var p := at + Vector2(12.0 + sin(i * 4.7 + k * 5.0) * (3.0 + 14.0 * k), 7.0 - k * 80.0)
		c.draw_texture_rect(SPARK, Rect2(p.round(), Vector2(1, 2)), false, Color(1, 1, 1, 1.0 - k))


func _sunset_texture(path: String) -> Texture2D:
	if not _sunset_art.has(path):
		_sunset_art[path] = load(path)
	return _sunset_art[path]


func _draw_sunset(c: Control) -> void:
	var calm: bool = Settings.get_value("access.calm")
	var picture := _sunset_texture(SUNSET_PICTURE % sunset_look)
	var frames := maxi(int(picture.get_height() / ART.y), 1)
	var frame := int(t * (1.0 if calm else 3.0)) % frames
	c.draw_texture_rect_region(picture, Rect2(Vector2.ZERO, ART), Rect2(0, frame * ART.y, ART.x, ART.y))
	if sunset_look == "c":
		_draw_flames(c, SUNSET_FIRE, 0.7, calm)
	if ResourceLoader.exists(SUNSET_PALM_SHEET % sunset_look):
		var sheet := _sunset_texture(SUNSET_PALM_SHEET % sunset_look)
		var palms: Array = SUNSET_PALMS[sunset_look]
		for i in palms.size():
			var art: Dictionary = PalmArt.PALMS[palms[i][0]]
			var r: Rect2 = art.frame
			r.position.x += r.size.x * (2 if calm else Decor.palm_frame(i * 2.1, t * 1.6))
			c.draw_texture_rect_region(sheet, Rect2(palms[i][1] - art.foot, r.size), r)
	var move := 0.0 if calm else t
	var gulls: Array = SUNSET_GULLS[sunset_look]
	for i in gulls.size():
		var at: Vector2 = gulls[i]
		at.x = fposmod(at.x + move * 9.0 + 20.0, ART.x + 40.0) - 20.0
		at.y += 0.0 if calm else sin(t * 1.4 + i * 2.0) * 3.0
		var wings := GULL if calm or fmod(t + i * 0.7, 2.4) > 1.2 or int(t * 6.0) % 2 == 0 else GULL_DOWN
		c.draw_texture(wings, at.round(), GULL_DUSK)
