extends RefCounted
## The player's own settings: read once, checked, applied, and saved the moment one changes. They live in
## the same user://settings.cfg as the name and key, in their own sections.

const Keys = preload("res://scripts/keys.gd")

class Bus:
	signal changed(key: String)

const UI_SCALES := [100, 125, 150]
const FPS_CHOICES := [30, 60, 120, 144, 0]   # 0: no limit
const SHAKES := ["full", "half", "off"]
const LEVELS := [0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100]
## key -> [normal value, allowed values (empty: any of the same type)]
const DEFAULTS := {
	"screen.fullscreen": [false, []],
	"screen.monitor": [-1, []],          # -1: wherever the window already is
	"screen.vsync": [true, []],
	"screen.max_fps": [0, FPS_CHOICES],
	"screen.show_fps": [false, []],
	"access.ui_scale": [100, UI_SCALES],
	"access.shake": ["full", SHAKES],
	"access.calm": [false, []],
	"access.colours": [false, []],
	"access.waves": [true, []],   # moving, or still
	"access.guard_toggle": [false, []],
	"access.sprint_toggle": [false, []],
	"sound.volume": [80, LEVELS],
	"sound.mute": [false, []],
	"sound.effects": [100, LEVELS],
	"sound.background": [100, LEVELS],
	"sound.music": [100, LEVELS],
	"ui.tab": [0, [0, 1, 2, 3, 4, 5, 6]],
	# the phone test version only: a PC never reads these
	"test.building": [true, []],      # the experimental building system, on new and saved islands
	"test.thick": [true, []],         # the thick forests, read when an island is opened
}

## What differs on a phone until the player chooses: bigger text, a limit of 60 and the FPS shown.
const PHONE := {"access.ui_scale": 150, "screen.max_fps": 60, "screen.show_fps": true}

static var phone := false
static var path := "user://settings.cfg"
static var bus := Bus.new()
static var values := {}
static var windows := false     # only a real player's game may open or change its window
static var _saved := {}         # keys that came from the file or were set here
static var _was_full := false
static var _windowed_size := Vector2i.ZERO


static func get_value(key: String) -> Variant:
	return values.get(key, PHONE[key] if phone and PHONE.has(key) else DEFAULTS[key][0])


static func _ok(key: String, v: Variant) -> bool:
	var d: Array = DEFAULTS[key]
	return typeof(v) == typeof(d[0]) and (d[1].is_empty() or d[1].has(v))


## Read the file. Anything missing, broken or out of range is quietly the normal thing.
static func load_file() -> void:
	values.clear()
	_saved.clear()
	var cf := ConfigFile.new()
	if cf.load(path) != OK:
		cf = ConfigFile.new()
	for key in DEFAULTS:
		var at: PackedStringArray = key.split(".")
		if cf.has_section_key(at[0], at[1]):
			var v: Variant = cf.get_value(at[0], at[1])
			if _ok(key, v):
				values[key] = v
				_saved[key] = true
	var bound := {}
	if cf.has_section("keys"):
		for id in cf.get_section_keys("keys"):
			bound[id] = cf.get_value("keys", id)
	Keys.restore(bound)


static func set_value(key: String, v: Variant) -> void:
	if not _ok(key, v) or (values.has(key) and values[key] == v):
		return
	values[key] = v
	_saved[key] = true
	var at: PackedStringArray = key.split(".")
	var cf := ConfigFile.new()
	cf.load(path)   # keep the name, the key and everything that isn't ours
	cf.set_value(at[0], at[1], v)
	cf.save(path)
	_apply(key)
	bus.changed.emit(key)


static func save_keys() -> void:
	var cf := ConfigFile.new()
	cf.load(path)
	if cf.has_section("keys"):
		cf.erase_section("keys")
	for id in Keys.custom:
		cf.set_value("keys", id, Keys.custom[id])
	cf.save(path)
	bus.changed.emit("keys")


static func bind(id: String, code: int) -> String:
	var other := Keys.bind(id, code)
	save_keys()
	return other


static func reset_keys() -> void:
	Keys.reset()
	save_keys()


## Put the saved settings on the window. Called once, at the start of a real game.
static func apply_all() -> void:
	windows = DisplayServer.get_name() != "headless"
	for key in _saved:
		_apply(key)
	if phone and not _saved.has("screen.max_fps"):
		_apply("screen.max_fps")


static func _apply(key: String) -> void:
	if not windows:
		return
	match key:
		"screen.monitor":
			var m: int = get_value(key)
			if m >= 0:
				_to_monitor(m if m < DisplayServer.get_screen_count() else DisplayServer.get_primary_screen())
		"screen.fullscreen": set_fullscreen(get_value(key))
		"screen.vsync": DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if get_value(key) else DisplayServer.VSYNC_DISABLED)
		"screen.max_fps": Engine.max_fps = get_value(key)


static func is_fullscreen() -> bool:
	var m := DisplayServer.window_get_mode()
	return m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


static func set_fullscreen(on: bool) -> void:
	if not windows or on == is_fullscreen():
		return
	if on:
		_windowed_size = DisplayServer.window_get_size()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		_place(DisplayServer.window_get_current_screen(), _windowed_size)


static func _to_monitor(screen: int) -> void:
	if screen == DisplayServer.window_get_current_screen():
		return
	var full := is_fullscreen()
	var size := _windowed_size if full else DisplayServer.window_get_size()
	if full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	_place(screen, size)
	if full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


## A window of a sensible size in the middle of `screen`.
static func _place(screen: int, size: Vector2i) -> void:
	var area := DisplayServer.screen_get_usable_rect(screen)
	if size.x < 640 or size.y < 360 or size.x > area.size.x or size.y > area.size.y:
		size = Vector2i(1280, 720).min(area.size - Vector2i(16, 48))
	DisplayServer.window_set_size(size)
	DisplayServer.window_set_position(area.position + (area.size - size) / 2)


## Alt+Enter changes the window behind our back: the switch follows it.
static func follow_window() -> void:
	if windows and is_fullscreen() != bool(get_value("screen.fullscreen")):
		set_value("screen.fullscreen", is_fullscreen())
