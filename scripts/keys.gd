extends RefCounted
## Which key or mouse button does what. Everything that reacts to a player's key asks here, and every prompt
## takes its key name from here. A binding is one int: a physical keycode, or minus a mouse button.

const Lang = preload("res://scripts/lang.gd")

const MOUSE_L := -MOUSE_BUTTON_LEFT
const MOUSE_R := -MOUSE_BUTTON_RIGHT

## [id, group, normal binding, second way that works while nothing else has it]
const TABLE := [
	["up", "moving", KEY_W, KEY_UP], ["left", "moving", KEY_A, KEY_LEFT],
	["down", "moving", KEY_S, KEY_DOWN], ["right", "moving", KEY_D, KEY_RIGHT],
	["sprint", "moving", KEY_SHIFT, 0], ["step", "moving", KEY_SPACE, 0],
	["crouch", "moving", KEY_CTRL, 0],
	["use", "hands", KEY_E, 0], ["store", "hands", KEY_R, 0], ["drop", "hands", KEY_G, 0],
	["give", "hands", KEY_Q, 0], ["wheel", "hands", KEY_B, 0],
	["slot1", "hands", KEY_1, 0], ["slot2", "hands", KEY_2, 0], ["slot3", "hands", KEY_3, 0],
	["slot4", "hands", KEY_4, 0], ["slot5", "hands", KEY_5, 0], ["slot6", "hands", KEY_6, 0],
	["slot7", "hands", KEY_7, 0], ["slot8", "hands", KEY_8, 0], ["slot9", "hands", KEY_9, 0],
	["slot10", "hands", KEY_0, 0],
	["strike", "fighting", MOUSE_L, KEY_F], ["guard", "fighting", MOUSE_R, KEY_V],
	["throw", "fighting", KEY_Z, 0], ["revive", "fighting", KEY_C, 0], ["finish", "fighting", KEY_X, 0],
	["skills", "other", KEY_K, 0], ["map", "other", KEY_M, 0], ["help", "other", KEY_H, 0],
]
const GROUPS := ["moving", "hands", "fighting", "other"]
## Keys that always mean what they mean, and can't be given to anything else.
const RESERVED := [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_F1, KEY_T, KEY_J, KEY_P, KEY_O,
	KEY_MINUS, KEY_EQUAL, KEY_KP_SUBTRACT, KEY_KP_ADD,
	-MOUSE_BUTTON_WHEEL_UP, -MOUSE_BUTTON_WHEEL_DOWN, -MOUSE_BUTTON_WHEEL_LEFT, -MOUSE_BUTTON_WHEEL_RIGHT]

static var custom := {}   # id -> binding, only where it is not the normal one
static var touch_down := {}   # id -> true while a touch button holds it (scripts/touch.gd)
static var touch := false   # playing with fingers: prompts name the button, not the key
const TOUCH_NAMES := {"use": "Use", "store": "Store", "drop": "Drop", "give": "Give", "wheel": "Make", "throw": "Throw",
	"revive": "Help", "finish": "Finish", "skills": "Skills", "map": "Map", "help": "Menu", "guard": "Guard",
	"step": "Dash", "crouch": "Crouch", "sprint": "the stick", "strike": "Attack"}
## What a phone says instead of the host's messages that name keys.
const TOUCH_SAYS := [["Press its number again", "Tap its slot again"], ["R: put something in.", "Tap Store to put something in."],
	["Hold E", "Hold Use"], ["Press Use", "Tap Use"], ["F1 switches admin mode on", "the Debug menu is under Menu"],
	["Switch to admin mode first (F1).", "Switch to admin mode first (Menu, Debug menu)."]]
static var version := 0    # goes up on every change, for anything that caches a prompt


static var _rows := {}      # id -> its row
static var _by_code := {}   # key or button -> id, rebuilt when `version` moves
static var _built := -1


static func row(id: String) -> Array:
	if _rows.is_empty():
		for r in TABLE:
			_rows[r[0]] = r
	return _rows.get(id, [])


static func normal(id: String) -> int:
	var r := row(id)
	return r[2] if not r.is_empty() else 0


static func binding(id: String) -> int:
	return int(custom.get(id, normal(id)))


static func code_of(event: InputEvent) -> int:
	if event is InputEventKey:
		return event.physical_keycode if event.physical_keycode != 0 else event.keycode
	if event is InputEventMouseButton:
		return -event.button_index
	return 0


static func _primary(code: int) -> String:
	if _built != version:
		_built = version
		_by_code.clear()
		for r in TABLE:
			_by_code[binding(r[0])] = r[0]
	return _by_code.get(code, "")


## The second way for `id` (an arrow, F, V), or 0 if something else has taken it.
static func second(id: String) -> int:
	var also: int = row(id)[3]
	return also if also != 0 and _primary(also) == "" else 0


## Which action this key or button does, "" for none.
static func action_of(code: int) -> String:
	if code == 0:
		return ""
	var id := _primary(code)
	if id != "":
		return id
	for r in TABLE:
		if r[3] == code:
			return r[0]
	return ""


static func of_event(event: InputEvent) -> String:
	return action_of(code_of(event))


static func _held(code: int) -> bool:
	if code == 0:
		return false
	return Input.is_mouse_button_pressed(-code) if code < 0 else Input.is_physical_key_pressed(code)


static func down(id: String) -> bool:
	return touch_down.has(id) or _held(binding(id)) or _held(second(id))


static func may_bind(code: int) -> bool:
	return code != 0 and not RESERVED.has(code)


## Give `id` the key or button `code`. Whoever had it gets the old one: returns that action's id, or "".
static func bind(id: String, code: int) -> String:
	if not may_bind(code) or row(id).is_empty():
		return ""
	var old := binding(id)
	var other := _primary(code)
	if other == id:
		return ""
	_put(id, code)
	if other != "":
		_put(other, old)
	version += 1
	return other


static func _put(id: String, code: int) -> void:
	if code == normal(id):
		custom.erase(id)
	else:
		custom[id] = code


static func reset() -> void:
	custom.clear()
	version += 1


## Take bindings read from the settings file, dropping anything that makes no sense.
static func restore(saved: Dictionary) -> void:
	custom.clear()
	var taken := {}
	for id in saved:
		var code: Variant = saved[id]
		if typeof(code) != TYPE_INT or row(str(id)).is_empty() or not may_bind(code) or taken.has(code):
			continue
		taken[code] = true
		_put(str(id), code)
	# drop and give traded their normal keys (G and Q). A key chosen earlier may sit on one of the new ones: it
	# stays, and drop or give takes whichever of the two is free
	for id in ["drop", "give"]:
		if custom.has(id) or not custom.values().has(normal(id)):
			continue
		for code in [KEY_Q, KEY_G]:
			if not TABLE.any(func(r): return r[0] != id and binding(r[0]) == code):
				_put(id, code)
				break
	# two actions on one key (a file edited by hand): that file is not believed
	var seen := {}
	for r in TABLE:
		var code := binding(r[0])
		if seen.has(code):
			custom.clear()
			break
		seen[code] = true
	version += 1


## The name on the key, as this keyboard prints it.
static func code_name(code: int) -> String:
	if code < 0:
		match -code:
			MOUSE_BUTTON_LEFT: return Lang.t("key.mouse_left")
			MOUSE_BUTTON_RIGHT: return Lang.t("key.mouse_right")
			MOUSE_BUTTON_MIDDLE: return Lang.t("key.mouse_middle")
		return Lang.t("key.mouse_other") % (-code - 4)
	var label := 0
	if DisplayServer.get_name() != "headless":
		label = DisplayServer.keyboard_get_label_from_physical(code)
	var s := OS.get_keycode_string(label if label != 0 else code)
	return s if s != "" else "?"


static func name_of(id: String) -> String:
	if touch and TOUCH_NAMES.has(id):
		return TOUCH_NAMES[id]
	return code_name(binding(id))


## Writes the real keys into a sentence: "Press {use} to cast." -> "Press E to cast."
static func fill(text: String) -> String:
	if "{" in text:
		for r in TABLE:
			var token := "{%s}" % r[0]
			if token in text:
				text = text.replace(token, name_of(r[0]))
	if touch:   # after the names, so "Press {use}" is caught too
		for s in TOUCH_SAYS:
			text = text.replace(s[0], s[1])
	return text
