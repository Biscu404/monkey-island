extends RefCounted
## Where the phone's buttons are (scripts/touch.gd draws them, scripts/touch_editor.gd moves them). The player
## keeps three layouts. Each is a start ("normal", "big" or "left") and only what was changed since, so a button
## added by an update lands at its normal place and never moves the others. Saved in user://settings.cfg,
## section "touch", never in the island's save.

const T = preload("res://scripts/tune.gd")
const Hud = preload("res://scripts/hud.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Settings = preload("res://scripts/settings.gd")

## [corner, x, y, across] in units of a 720 high screen, from the corner of the safe area.
const PLACES := {
	"move": ["bl", 190.0, -190.0, 240.0],
	"attack": ["br", -155.0, -155.0, 200.0],
	"use": ["br", -325.0, -85.0, 112.0],
	"guard": ["br", -130.0, -325.0, 112.0],
	"dash": ["br", -322.0, -205.0, 100.0],
	"throw": ["br", -250.0, -318.0, 84.0],
	"extra1": ["br", -432.0, -180.0, 84.0],
	"extra2": ["br", -432.0, -285.0, 84.0],
	"cancel": ["br", -520.0, -420.0, 100.0],   # only while the throw is held
	"place": ["br", -155.0, -155.0, 150.0],    # while an outline is out: in the attack stick's place ...
	"stop": ["br", -130.0, -325.0, 112.0],     # ... and its Cancel in Guard's
	"build": ["bl", 362.0, -205.0, 92.0],      # Make
	"crouch": ["bl", 330.0, -75.0, 88.0],
	"drop": ["bc", 165.0, -60.0, 74.0],        # either side of the item slots
	"give": ["bc", -165.0, -60.0, 74.0],
	"store": ["bc", -165.0, -145.0, 74.0],     # takes give's place when there is nobody to give to
	"chat": ["tr", -55.0, 152.0, 68.0],        # under the clock
	"map": ["tr", -135.0, 152.0, 68.0],
	"skills": ["tr", -215.0, 152.0, 68.0],
	"menu": ["tr", -295.0, 152.0, 68.0],
	"close": ["bl", 80.0, -52.0, 84.0],
}
## Parts of the HUD that can be moved and resized. Untouched, they stay where the HUD puts them.
const HUD_PARTS := ["slots", "bars", "clock"]
## What the Buttons screen shows. Place and Cancel of an outline go where Attack and Guard are.
const EDITABLE := ["move", "attack", "use", "guard", "dash", "crouch", "build", "throw", "cancel", "extra1", "extra2",
	"drop", "give", "store", "chat", "map", "skills", "menu", "slots", "bars", "clock"]
const NAMES := {"move": "Walk", "attack": "Attack", "use": "Use", "guard": "Guard", "dash": "Dash", "crouch": "Crouch",
	"build": "Make", "throw": "Throw", "cancel": "No throw", "extra1": "Extra 1", "extra2": "Extra 2", "drop": "Drop",
	"give": "Give", "store": "Store", "chat": "Talk", "map": "Map", "skills": "Skills", "menu": "Menu",
	"slots": "Items", "bars": "Bars", "clock": "Clock"}
const FOLLOWS := {"place": "attack", "stop": "guard"}
const NO_HIDE := ["move", "attack", "use", "menu", "slots", "bars", "clock"]
const BASES := ["normal", "big", "left"]
const CORNERS := ["tl", "tc", "tr", "bl", "bc", "br"]
## "Big buttons": the two thumbs' own are 1.2 times as large and further apart, so none lies on another.
const BIG := 1.2
const BIG_PLACES := {"move": [217.0, -247.0], "attack": [-179.0, -199.0], "use": [-346.0, -109.0], "guard": [-159.0, -396.0],
	"dash": [-393.0, -250.0], "throw": [-305.0, -388.0], "cancel": [-634.0, -512.0], "extra1": [-527.0, -225.0],
	"extra2": [-527.0, -348.0], "build": [442.0, -250.0], "crouch": [348.0, -96.0], "drop": [160.0, -45.0],
	"give": [-165.0, -50.0], "store": [-165.0, -145.0]}
const UNDER_CLOCK := 112.0 # the small ones at the top stay below the clock, also where they are drawn smaller
const FULL_WIDE := 1200.0 # a narrower clear screen shrinks the controls, down to 3/4
const SIZE_MIN := 0.5
const SIZE_MAX := 2.0
const SEE_MAX := 0.9
const LAYOUTS := 3

static var current := 0
static var all: Array = [_fresh(), _fresh(), _fresh()]


static func _fresh(base := "normal") -> Dictionary:
	return {"base": base, "set": {}}


static func active() -> Dictionary:
	return all[current]


## The part of the screen clear of the camera hole and rounded corners.
static func safe_area(on: CanvasItem) -> Rect2:
	var full := Rect2(Vector2.ZERO, on.get_viewport_rect().size)
	if not OS.has_feature("mobile"):
		return full
	var area := DisplayServer.get_display_safe_area()
	var window := Vector2(DisplayServer.window_get_size())
	if not area.has_area() or window.x <= 0.0 or window.y <= 0.0:
		return full
	var k := full.size / window
	var clear := Rect2(Vector2(area.position) * k, Vector2(area.size) * k).intersection(full)
	return clear if clear.has_area() else full


## Read the file. Anything missing, broken or out of range is quietly the normal thing.
static func load_file() -> void:
	current = 0
	all = [_fresh(), _fresh(), _fresh()]
	var cf := ConfigFile.new()
	if cf.load(Settings.path) != OK:
		return
	var n: Variant = cf.get_value("touch", "current", 0)
	if n is int and n >= 0 and n < LAYOUTS:
		current = n
	for i in LAYOUTS:
		all[i] = clean(cf.get_value("touch", "layout%d" % i, {}))


static func clean(v: Variant) -> Dictionary:
	var out := _fresh()
	if not v is Dictionary:
		return out
	var base: Variant = v.get("base", "normal")
	if base is String and base in BASES:
		out.base = base
	var changed: Variant = v.get("set", {})
	if not changed is Dictionary:
		return out
	for id in changed:
		var e: Variant = changed[id]
		if id in EDITABLE and e is Dictionary and e.get("c") is String and e.c in CORNERS \
				and _number(e.get("x")) and _number(e.get("y")) and _number(e.get("s")) and _number(e.get("t")) and e.get("on") is bool:
			out.set[id] = {"c": e.c, "x": float(e.x), "y": float(e.y), "s": clampf(e.s, SIZE_MIN, SIZE_MAX),
				"t": clampf(e.t, 0.0, SEE_MAX), "on": e.on or id in NO_HIDE}
	return out


static func _number(v: Variant) -> bool:
	return (v is float or v is int) and is_finite(v)


static func save_file() -> void:
	var cf := ConfigFile.new()
	cf.load(Settings.path)   # keep everything that isn't ours
	cf.set_value("touch", "current", current)
	for i in LAYOUTS:
		cf.set_value("touch", "layout%d" % i, all[i])
	cf.save(Settings.path)


## Where `id` is in a start layout: corner, x, y and how much larger.
static func base_entry(base: String, id: String) -> Dictionary:
	var p: Array = PLACES.get(id, ["bc", 0.0, 0.0, 0.0])
	var e := {"c": p[0], "x": p[1], "y": p[2], "s": 1.0, "t": 0.0, "on": true}
	if base == "normal" or id in HUD_PARTS or id == "close" or p[0][0] != "b":
		return e   # the small ones at the top stay
	if base == "left":
		e.c = p[0][0] + {"l": "r", "r": "l", "c": "c"}[p[0][1]]
		e.x = -p[1]
	elif base == "big" and BIG_PLACES.has(id):
		e.x = BIG_PLACES[id][0]
		e.y = BIG_PLACES[id][1]
		if p[0][1] != "c":
			e.s = BIG   # the ones by the item slots have no room to grow
	return e


static func entry(layout: Dictionary, id: String) -> Dictionary:
	id = FOLLOWS.get(id, id)
	return layout.set[id] if layout.set.has(id) else base_entry(layout.base, id)


static func shrink(room: Rect2) -> float:
	return clampf(room.size.x / FULL_WIDE, 0.75, 1.0)


static func corner_at(room: Rect2, corner: String) -> Vector2:
	var at := Vector2(room.position.x, room.end.y if corner[0] == "b" else room.position.y)
	if corner[1] == "r":
		at.x = room.end.x
	elif corner[1] == "c":
		at.x = room.get_center().x
	return at


static func radius(layout: Dictionary, id: String, room: Rect2) -> float:
	return PLACES[id][3] / 2.0 * shrink(room) * entry(layout, id).s


## The middle of button `id`. Nothing leaves the screen: a place from a wider phone is pushed back in.
static func centre(layout: Dictionary, id: String, room: Rect2) -> Vector2:
	var e := entry(layout, id)
	var off := Vector2(e.x, e.y) * shrink(room)
	var r := radius(layout, id, room)
	if e.c[0] == "t" and not layout.set.has(id):
		off.y = maxf(off.y, UNDER_CLOCK + r)
	return inside(room, corner_at(room, e.c) + off, Vector2.ONE * r)


static func inside(room: Rect2, at: Vector2, half: Vector2) -> Vector2:
	var low := room.position + half
	return at.clamp(low, (room.end - half).max(low))


## Where the HUD itself puts one of its parts, in screen units. `f` is "Text and menu size".
static func hud_normal(id: String, room: Rect2, f: float) -> Rect2:
	var k := T.UI_SCALE * f
	match id:
		"bars": return Rect2(room.position + Hud.NEEDS.position * k, Hud.NEEDS.size * k)
		"clock": return Rect2(Vector2(room.end.x - (12.0 + Hud.CLOCK_SIZE.x) * k, room.position.y + 12.0 * k), Hud.CLOCK_SIZE * k)
	var wide := (80.0 * T.HAND_SLOTS - 12.0) * k
	return Rect2(Vector2(room.get_center().x - wide / 2.0, room.end.y - 106.0 * k), Vector2(wide, 68.0 * k))


## Where that part is in this layout.
static func hud_rect(layout: Dictionary, id: String, room: Rect2, f: float) -> Rect2:
	var normal := hud_normal(id, room, f)
	if not layout.set.has(id):
		return normal
	var e: Dictionary = layout.set[id]
	var size: Vector2 = normal.size * e.s
	var mid := inside(room, corner_at(room, e.c) + Vector2(e.x, e.y) * shrink(room), size / 2.0)
	return Rect2(mid - size / 2.0, size)


## The entry that puts the middle of `id` at `at`: measured from the nearest corner.
static func moved(e: Dictionary, room: Rect2, at: Vector2) -> Dictionary:
	var across := (at.x - room.position.x) / room.size.x
	var corner := ("t" if at.y < room.get_center().y else "b") + ("l" if across < 1.0 / 3.0 else ("r" if across > 2.0 / 3.0 else "c"))
	var off := (at - corner_at(room, corner)) / shrink(room)
	var out := e.duplicate()
	out.c = corner
	out.x = off.x
	out.y = off.y
	return out


## The area a shown item covers, round for buttons.
static func rect_of(layout: Dictionary, id: String, room: Rect2, f: float) -> Rect2:
	if id in HUD_PARTS:
		return hud_rect(layout, id, room, f)
	var r := radius(layout, id, room)
	return Rect2(centre(layout, id, room) - Vector2(r, r), Vector2(r, r) * 2.0)


## Pairs of items lying on top of each other. Allowed, but the Buttons screen rings them red.
static func overlaps(layout: Dictionary, room: Rect2, f: float) -> Array:
	var out: Array = []
	var ids := EDITABLE.filter(func(id): return id in HUD_PARTS or entry(layout, id).on)
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var a: String = ids[i]
			var b: String = ids[j]
			var hit: bool
			if a in HUD_PARTS or b in HUD_PARTS:
				var ra := rect_of(layout, a, room, f)
				var rb := rect_of(layout, b, room, f)
				if a in HUD_PARTS and b in HUD_PARTS:
					hit = ra.grow(-2.0).intersects(rb)
				else:
					var box := ra if a in HUD_PARTS else rb
					var id: String = b if a in HUD_PARTS else a
					var c := centre(layout, id, room)
					hit = c.distance_to(c.clamp(box.position, box.end)) < radius(layout, id, room) - 3.0
			else:
				hit = centre(layout, a, room).distance_to(centre(layout, b, room)) < radius(layout, a, room) + radius(layout, b, room) - 3.0
			if hit:
				out.append([a, b])
	return out
