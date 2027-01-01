extends CanvasLayer
## Playing with fingers: a walking stick on the left, an attack stick on the right, the buttons round it, the
## item slots, and the island itself (tap a thing to use it, two fingers zoom). Made only on a phone, or with
## `--touch`. A button does exactly what its key does (world._act and friends), so no rule lives here. While a
## menu is open the layer steps aside and fingers act as the mouse.

const Keys = preload("res://scripts/keys.gd")
const T = preload("res://scripts/tune.gd")
const Ui = preload("res://scripts/ui_art.gd")
const Settings = preload("res://scripts/settings.gd")
const Craft = preload("res://scripts/craft.gd")
const Layout = preload("res://scripts/touch_layout.gd")
const Hud = preload("res://scripts/hud.gd")
const Art = preload("res://scripts/art.gd")
const UiScale = preload("res://scripts/ui_scale.gd")

## Where nothing is pointed at: a mouse place left over from a menu must not keep choosing a target.
const NOWHERE := Vector2(-1000000, -1000000)

const PLACES := Layout.PLACES
const DEAD := 30.0          # the attack stick's middle
const WALK_DEAD := 0.2      # of the walking stick's radius
const SPRINT_ON := 1.15     # past the ring: sprint ...
const SPRINT_OFF := 1.0     # ... until the thumb is back inside it
const TOUCH_SPARE := 10.0   # a button is a little easier to hit than it looks
const AIM_KEEP := 0.35      # the hit keeps its direction this long after the stick is let go
const TAP_STRIKE := 0.1     # a tap on the attack stick holds the strike this long
const THROW_PULL := 110.0   # this far past the middle of Throw is a full-length throw
const TAP_SLACK := 20.0     # a finger that moved less than this, and lifted soon, was a tap
const TAP_SECS := 0.35
const PINCH_STEP := 1.25    # two fingers this much further apart (or closer) is one step of the view
const GHOST_AHEAD := 52.0   # a new outline appears this far in front of you
const GHOST_FAR := 60.0     # and can be slid this much past building reach, no further
## Keys a hint may start with, and the button each is on. Give's is asked of Keys.
const HINT_KEYS := {"E: ": "use", "hold E: ": "hold", "C: ": "revive", "X: ": "finish", "R: ": "store"}
## The first word of an extra button's hint decides what it says.
const EXTRA_WORDS := {"revive": "Revive", "feed": "Feed", "cut": "Cut loose", "finish": "Finish off", "break": "Break",
	"remove": "Remove", "take": "Take off", "call": "Help"}

static var forced := false   # the tests' switch

var world
var pad: Control
var fingers := {}            # finger index -> {role, from, at}
var safe_override := Rect2() # the tests' camera hole
var walk := Vector2.ZERO     # -1..1 either way, 0 in the middle
var sprinting := false
var move_centre := Vector2.ZERO
var pushed := false          # the attack stick has left its middle in this touch
var push_dir := Vector2.ZERO # the last way it was pushed, zero in the middle
var kept_dir := Vector2.ZERO
var kept_until := 0.0
var tap_up_at := -1.0
var guard_dir := Vector2.ZERO   # the way the shield was dragged, zero: stay as you are
var throw_dir := Vector2.ZERO
var throw_pull := 0.0           # 0..1 of the throw's full length
var point := NOWHERE            # what is pointed at on the island: a tap, or where the throw goes
var pinch := 0.0                # how far apart the two fingers were at the last step
var ghost_for := ""             # the kind whose outline is out
var ghost_off := Vector2.ZERO   # where that outline is, from you: it walks along, as under a mouse
var use_word := "Use"           # stays while a hold goes on and the hint is gone
var fade := 1.0                 # how solid the button being drawn is


static func wanted() -> bool:
	return forced or OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--touch")


func _ready() -> void:
	layer = 3   # over the HUD, under the Esc menu
	Layout.load_file()
	pad = Control.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pad.draw.connect(_draw_pad)
	add_child(pad)
	Input.emulate_mouse_from_touch = false
	Keys.touch = true
	Art.least = 15
	Keys.version += 1


func _exit_tree() -> void:
	drop_all()
	Input.emulate_mouse_from_touch = true
	Hud.place.clear()
	Keys.touch = false
	Art.least = 12
	Keys.version += 1


## The part of the screen clear of the camera hole and rounded corners.
func safe_rect() -> Rect2:
	return safe_override if safe_override.has_area() else Layout.safe_area(pad)


## Smaller controls on a narrow screen.
func scale_now() -> float:
	return Layout.shrink(safe_rect())


func centre(id: String) -> Vector2:
	if id == "close" and world.chat.visible:   # the keyboard covers the bottom: beside the line being typed
		var line: Rect2 = world.chat.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, world.chat.size)
		return Vector2(line.end.x + radius(id) + 12.0, line.get_center().y)
	return Layout.centre(Layout.active(), id, safe_rect())


func radius(id: String) -> float:
	return Layout.radius(Layout.active(), id, safe_rect())


## Not hidden on the Buttons screen.
func wanted_on(id: String) -> bool:
	return Layout.entry(Layout.active(), id).on


## Moves what the HUD draws of its part `id` to where the layout has it, in the HUD's own units.
func hud_xform(id: String) -> Transform2D:
	var layout := Layout.active()
	if not layout.set.has(id):
		return Transform2D.IDENTITY
	var room := safe_rect()
	var f: float = world.ui_layer().scale.x
	var normal := Layout.hud_normal(id, room, f)
	var now := Layout.hud_rect(layout, id, room, f)
	var from: Vector2 = normal.get_center() / f - world.ui_root.position
	var to: Vector2 = now.get_center() / f - world.ui_root.position
	var k: float = layout.set[id].s
	return Transform2D(0.0, Vector2(k, k), 0.0, to - from * k)


## Are the fingers on the island (no menu, wheel, table or drawing in the way)?
func playing() -> bool:
	return world.pause == null and not world.wheel_open and world.table_id == 0 and not world.skill_ui.visible \
		and not world.drawing.is_open() and not world.chat.visible and not world.admin_map \
		and not (world.debug_ui != null and world.debug_ui.visible) and not world.S.is_empty()


## Is this finger on Close? Then it is no tap "outside" the wheel or the table.
func on_close(at: Vector2) -> bool:
	return at.distance_to(centre("close")) <= radius("close") + TOUCH_SPARE


## A menu that has no Close of its own on a phone gets ours.
func _close_shown() -> bool:
	return world.pause == null and not world.S.is_empty() and not playing()


## The word on the Use button: what it would do to the first thing offered.
static func verb(words: String) -> String:
	var w := words.trim_prefix("hold: ").get_slice(" (", 0)
	for two in ["pick up", "let go"]:
		if w.begins_with(two):
			return two.capitalize().left(1) + two.substr(1)
	var first := w.get_slice(" ", 0)
	if first in ["", "the"]:
		return "Use"
	return first.left(1).to_upper() + first.substr(1)


## What can be done right now: decides which buttons are there and what they say.
func offers() -> Dictionary:
	var out := {"held": false, "give": false, "store": false, "use": [], "plain": [], "extras": [], "building": world.build_mode != ""}
	var me: Dictionary = world.S.get("players", {}).get(world.my_name, {})
	if me.is_empty():
		return out
	if me.down:
		out.extras = [["revive", "Help"]]
		return out
	var held: String = world._held_type(me)
	out.held = held != ""
	if out.held:
		out.give = not world.give_target(me).is_empty()
		out.store = world.find_target(me.pos, world.my_name, world.pointed).get("kind", "") in ["stash", "hole"]
	var keys := HINT_KEYS.duplicate()
	keys[Keys.name_of("give") + ": "] = "give"
	var extras := {}
	for part in world._hint(me).split(" · ", false):
		var text: String = part.strip_edges()
		var mark := ""
		for k in keys:
			if text.to_lower().begins_with(k.to_lower()):
				mark = k
		if mark == "":
			out.plain.append(text)
			continue
		var words := text.substr(mark.length())
		match keys[mark]:
			"use": out.use.append(words)
			"hold": out.use.append("hold: " + words)
			"revive", "finish":
				var first := words.get_slice(" ", 0)
				if EXTRA_WORDS.has(first):
					extras[keys[mark]] = EXTRA_WORDS[first]
				else:
					out.plain.append(words)   # "needs food or water" is no button
	for id in ["revive", "finish"]:
		if extras.has(id):
			out.extras.append([id, extras[id]])
	return out


## Is button `id` there at the moment?
func shown(id: String, can: Dictionary) -> bool:
	if not Layout.FOLLOWS.has(id) and id != "close" and not wanted_on(id):
		return false
	match id:
		"attack", "guard": return not can.building
		"place", "stop": return can.building
		"build": return not can.building
		"throw": return can.held and not can.building
		"drop": return can.held
		"give": return can.give
		"store": return can.store
		"extra1": return can.extras.size() > 0
		"extra2": return can.extras.size() > 1
		"cancel": return _taken("throw")
		"use": return not can.use.is_empty() or Keys.touch_down.has("use")   # only with something to use
		"close": return false
	return true


func _at_button(id: String, can: Dictionary) -> Vector2:
	# Store stands in Give's place while there is nobody to give to, unless the player put it somewhere
	var borrows: bool = id == "store" and not can.give and not Layout.active().set.has("store") and wanted_on("give")
	return centre("give") if borrows else centre(id)


func _over(id: String, at: Vector2) -> bool:
	return at.distance_to(_at_button(id, offers()) if id == "store" else centre(id)) <= radius(id) + TOUCH_SPARE


## What a finger landing at `at` takes hold of.
func role_at(at: Vector2) -> String:
	var can := offers()
	for id in ["menu", "chat", "map", "skills", "place", "stop", "build", "use", "attack", "guard", "dash", "throw", "extra1", "extra2", "crouch", "drop", "give", "store"]:
		if shown(id, can) and at.distance_to(_at_button(id, can)) <= radius(id) + TOUCH_SPARE:
			return "" if _taken(id) else id
	var me: Dictionary = world.S.get("players", {}).get(world.my_name, {})
	if not me.is_empty():
		var to_screen: Transform2D = world.hud.get_global_transform_with_canvas()
		for i in me.slots.size():
			if (to_screen * world.slot_rect(i, me.slots.size(), world.hud.size)).grow(4.0).has_point(at):
				return "slot%d" % (i + 1)
	# the walking stick comes to the thumb, anywhere low on its own side of the screen
	var room := safe_rect()
	var home := centre("move")
	var near: bool = at.x < room.position.x + room.size.x * 0.45 if home.x < room.get_center().x else at.x > room.end.x - room.size.x * 0.45
	if not _taken("move") and (at.distance_to(home) <= radius("move") or near and at.y > room.position.y + room.size.y * 0.3):
		return "move"
	return "island"


func _taken(role: String) -> bool:
	return fingers.values().any(func(f): return f.role == role)


## The fingers resting on the island itself, not on any control.
func _on_island() -> Array:
	return fingers.values().filter(func(f): return f.role in ["island", "thing", "pinch"])


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_down(event.index, event.position)
		elif fingers.has(event.index):
			_up(event.index, event.position, event.canceled)
	elif event is InputEventScreenDrag and fingers.has(event.index):
		_drag(event.index, event.position)


func _down(index: int, at: Vector2) -> void:
	var role := ""
	if playing():
		role = role_at(at)
		get_viewport().set_input_as_handled()
	elif _close_shown() and on_close(at):
		role = "close"
		get_viewport().set_input_as_handled()
	var second := not _on_island().is_empty()
	fingers[index] = {"role": role, "from": at, "at": at, "t": world.clock, "far": 0.0}
	match role:
		"move":
			var room := safe_rect().grow(-radius("move"))
			move_centre = at.clamp(room.position, room.end)
			fingers[index].from = move_centre
			fingers[index]["landed"] = at
			_drag(index, at)
		"attack":
			pushed = false
			push_dir = Vector2.ZERO
		"use":
			Keys.touch_down["use"] = true
			world._act("use", null)
		"guard":
			_start_guard(index)
		"dash":
			world._act("step", null)
		"crouch":
			Keys.touch_down["crouch"] = true
			world._act("crouch", null)
		"throw":
			throw_dir = Vector2.ZERO
			point = NOWHERE
			world._act("throw", null)
		"island":
			if second:
				_start_pinch()
			elif world.build_mode == "" and _point_at(at):   # with an outline out, a finger here slides it
				fingers[index].role = "thing"
				Keys.touch_down["use"] = true
				world._act("use", null)
		_:
			if role.begins_with("slot"):
				world._act(role, null)


func _drag(index: int, at: Vector2) -> void:
	var f: Dictionary = fingers[index]
	var moved: Vector2 = at - f.at
	f.at = at
	f.far = maxf(f.far, at.distance_to(f.get("landed", f.from)))
	match f.role:
		"move":
			var v: Vector2 = (at - move_centre) / radius("move")
			walk = v.limit_length(1.0) if v.length() > WALK_DEAD else Vector2.ZERO
			sprinting = v.length() > (SPRINT_OFF if sprinting else SPRINT_ON)
		"attack":
			var v: Vector2 = at - f.from
			if v.length() <= DEAD:
				push_dir = Vector2.ZERO
				return
			push_dir = v.normalized()
			kept_dir = push_dir
			world.aim_now(push_dir)
			if not pushed:
				pushed = true
				_finish_tap()
				world._send_cmd("strike_down")
		"guard":
			var v: Vector2 = at - centre("guard")
			if v.length() > DEAD + radius("guard") / 2.0:
				guard_dir = v.normalized()
				f["turned"] = true
		"throw":
			var v: Vector2 = at - centre("throw")
			if v.length() <= DEAD:
				throw_dir = Vector2.ZERO
				point = NOWHERE
				return
			throw_dir = v.normalized()
			throw_pull = clampf((v.length() - DEAD) / THROW_PULL, 0.25, 1.0)
			_aim_throw()
		"island", "thing", "pinch":
			if f.role == "island" and world.build_mode != "":
				_slide(moved)
			_pinching()
		_:
			if f.role.begins_with("slot"):
				_drag_item(f, int(f.role.substr(4)) - 1)


## Slide the outline by as much as the finger moved, so the finger never has to cover it.
func _slide(by: Vector2) -> void:
	var zoom: Vector2 = world.get_viewport().get_canvas_transform().get_scale()
	ghost_off = (ghost_off + by / zoom).limit_length(T.BUILD_REACH + GHOST_FAR)
	_hold_ghost()


func _hold_ghost() -> void:
	if ghost_for != "" and world.disp.has(world.my_name):
		point = world.disp[world.my_name] + ghost_off


## A new outline starts in front of you, the way you face.
func _watch_ghost() -> void:
	if world.build_mode == ghost_for:
		return
	if ghost_for == "":
		var me: Dictionary = world.S.get("players", {}).get(world.my_name, {})
		var ahead: Vector2 = me.get("aim", Vector2.ZERO)
		if ahead == Vector2.ZERO:
			ahead = Vector2(me.get("face", 1.0), 0.0)
		ghost_off = ahead.normalized() * GHOST_AHEAD
	ghost_for = world.build_mode
	if ghost_for == "":
		point = NOWHERE


## A thing dragged out of its slot, onto a blueprint on the island.
func _drag_item(f: Dictionary, i: int) -> void:
	var me: Dictionary = world.S.get("players", {}).get(world.my_name, {})
	if world.drag_slot != i:
		if f.far <= TAP_SLACK or me.is_empty() or i >= me.slots.size() or me.slots[i] == null or not playing():
			return
		world.drag_slot = i
		world.drag_from = world._hud_point(f.from)
	point = world.get_viewport().get_canvas_transform().affine_inverse() * f.at


func _up(index: int, at: Vector2, canceled: bool) -> void:
	if not canceled:
		_drag(index, at)
	var f: Dictionary = fingers[index]
	var role: String = f.role
	var tapped: bool = not canceled and f.far <= TAP_SLACK and world.clock - f.t <= TAP_SECS
	var inside: bool = not canceled and PLACES.has(role) and _over(role, at)
	fingers.erase(index)
	if role.begins_with("slot") and world.drag_slot == int(role.substr(4)) - 1:
		if canceled or not playing():
			world.drag_slot = -1
		else:
			world._drop_dragged(world._hud_point(at), point)
		point = NOWHERE
		_hold_ghost()
	match role:
		"move":
			walk = Vector2.ZERO
			sprinting = false
			if tapped and playing() and _on_island().is_empty() and not _taken("use") and _point_at(at):
				Keys.touch_down["use"] = true
				world._act("use", null)
				Keys.touch_down.erase("use")
		"attack":
			if pushed and (push_dir == Vector2.ZERO or canceled):
				_call_off()
			elif pushed:
				world._send_cmd("strike_up")
				kept_until = world.clock + AIM_KEEP
			elif not canceled and playing():   # a tap: hit where you face
				_finish_tap()
				world._send_cmd("strike_down")
				tap_up_at = world.clock + TAP_STRIKE
			pushed = false
			push_dir = Vector2.ZERO
		"use", "thing":
			if not _taken("use") and not _taken("thing"):
				Keys.touch_down.erase("use")
		"guard":
			_end_guard(f)
		"crouch":
			Keys.touch_down.erase("crouch")
			world._act_up("crouch")
		"throw":
			# back on the middle, or onto Cancel, calls it off
			if canceled or throw_dir == Vector2.ZERO or wanted_on("cancel") and at.distance_to(centre("cancel")) <= radius("cancel") + TOUCH_SPARE:
				world.aiming = false
			else:
				_aim_throw()
				world.aim_now(throw_dir)
				world._act_up("throw")
				kept_dir = throw_dir
				kept_until = world.clock + AIM_KEEP
			throw_dir = Vector2.ZERO
			point = NOWHERE
		"place":
			if inside and playing() and world.build_mode != "":
				_watch_ghost()
				_hold_ghost()
				world.place_build(point)
		"stop":
			if inside and playing():
				world.build_mode = ""
		"build":
			if inside and playing():
				world._act("wheel", null)
		"extra1", "extra2":
			var extras: Array = offers().extras
			var n := 0 if role == "extra1" else 1
			if inside and playing() and n < extras.size():
				world._act(extras[n][0], null)
		"drop", "give", "store":
			if inside and playing():
				world._act(role, null)
		"chat":
			if inside and playing():
				world.open_chat()
		"map", "skills":
			if inside and playing():
				world._act(role, null)
		"menu":
			if inside and playing():
				world.open_menu()
		"close":
			if not canceled and on_close(at):
				if world.admin_map:
					world.toggle_map()
				else:
					world.back()


## Point at whatever lies under a finger. True if there is something there to use.
func _point_at(at: Vector2) -> bool:
	point = world.get_viewport().get_canvas_transform().affine_inverse() * at
	world._update_pointing()
	return not world.pointed.is_empty()


func _aim_throw() -> void:
	if throw_dir == Vector2.ZERO or not world.disp.has(world.my_name):
		return
	point = world.disp[world.my_name] + throw_dir * T.THROW_RANGE * throw_pull


func _start_guard(index: int) -> void:
	# guard pressed while an attack is held calls it off, as right click does
	for f in fingers.values():
		if f.role == "attack":
			f.role = ""
			pushed = false
			push_dir = Vector2.ZERO
	_finish_tap()
	kept_until = 0.0
	if Settings.get_value("access.guard_toggle") and world.guard_on:
		fingers[index]["lower"] = true   # a tap lowers it; a drag only turns it
	else:
		guard_dir = Vector2.ZERO
		world._act("guard", null)


func _end_guard(f: Dictionary) -> void:
	if not Settings.get_value("access.guard_toggle"):
		world._act_up("guard")
	elif f.get("lower", false) and not f.get("turned", false):
		world._act("guard", null)


func _start_pinch() -> void:
	var two := _on_island()
	if two.size() != 2:
		return
	if two.any(func(f): return f.role == "thing") and not _taken("use"):
		Keys.touch_down.erase("use")
		world.e_hold = {}   # the first finger was the start of a zoom, not a hold on a thing
		world.e_down = -1.0
	for f in two:
		f.role = "pinch"
	pinch = two[0].at.distance_to(two[1].at)


func _pinching() -> void:
	var two := _on_island()
	if two.size() != 2 or two[0].role != "pinch" or pinch <= 0.0:
		return
	var apart: float = two[0].at.distance_to(two[1].at)
	if apart > pinch * PINCH_STEP or apart < pinch / PINCH_STEP:
		world.zoom_step(1 if apart > pinch else -1)
		pinch = apart


## What right click does during an attack.
func _call_off() -> void:
	world._send_cmd("guard_down")
	world._send_cmd("guard_up")
	kept_until = 0.0
	if _taken("guard") or world.guard_on:
		world._send_cmd("guard_down")   # the shield that was up stays up


func _finish_tap() -> void:
	if tap_up_at >= 0.0:
		tap_up_at = -1.0
		world._send_cmd("strike_up")


## Let go of every finger: the app lost the screen, or a menu took it.
func drop_all() -> void:
	if world == null or world.my_name == "" or world.S.is_empty():
		fingers.clear()
	else:
		if pushed:
			_call_off()
		_finish_tap()
		for f in fingers.values():
			match f.role:
				"guard":
					if not Settings.get_value("access.guard_toggle"):
						world._send_cmd("guard_up")
				"crouch": world.crouch_release()
				"throw": world.aiming = false
			if f.role.begins_with("slot"):
				world.drag_slot = -1
			f.role = ""
	pushed = false
	push_dir = Vector2.ZERO
	kept_until = 0.0
	walk = Vector2.ZERO
	sprinting = false
	throw_dir = Vector2.ZERO
	point = NOWHERE
	Keys.touch_down.clear()


## Which way the survivor should face: the attack stick, then the throw, the shield, the hit still landing,
## then the way you walk. Zero: stay as you are.
func aim() -> Vector2:
	if pushed:
		return push_dir if push_dir != Vector2.ZERO else kept_dir
	if _taken("throw") and throw_dir != Vector2.ZERO:
		return throw_dir
	if _taken("guard") or world.guard_on:
		return guard_dir
	if world.clock < kept_until:
		return kept_dir
	return walk.normalized()


func _process(_dt: float) -> void:
	if tap_up_at >= 0.0 and world.clock >= tap_up_at:
		_finish_tap()
	var on := playing()
	var held := fingers.values().any(func(f): return not f.role in ["", "close"])
	if not on and (held or pushed or walk != Vector2.ZERO or not Keys.touch_down.is_empty()):
		drop_all()
	_watch_ghost()
	if _taken("throw"):
		_aim_throw()   # it goes where the stick says from wherever you have walked to
	elif world.drag_slot >= 0:
		pass   # the finger carrying it is what is pointed at
	elif ghost_for != "":
		_hold_ghost()
	elif not _taken("thing") and not world.aiming and world.looked_id == 0:
		point = NOWHERE   # nothing keeps being pointed at once the finger is gone, but an opened stash
	# Godot gets this wrong if it changes under a finger, so it waits for all of them to lift
	if fingers.is_empty() and Input.emulate_mouse_from_touch == on:
		Input.emulate_mouse_from_touch = not on
	pad.queue_redraw()


# --- the pictures: plain wood with a word on it until the real buttons are drawn ---------------------

func _wood(at: Vector2, r: float, held: bool) -> void:
	var box := Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0).abs()
	var tint := Color(1.3, 1.2, 0.9, 0.9) if held else Color(1, 1, 1, 0.75)
	pad.draw_texture_rect(Ui.TRAY, box, false, Color(tint, tint.a * fade))


## `side`: -1 starting at `at`, 0 centred on it, 1 ending there. A word wider than `limit` gets smaller.
func _word(at: Vector2, text: String, big := 24, col: Color = Ui.LIGHT, side := 0, limit := INF) -> void:
	var font := ThemeDB.fallback_font
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
	if wide > limit:
		big = int(big * limit / wide)
		wide = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
	var from := (at + Vector2(-wide * (side + 1) / 2.0, big * 0.35)).round()
	pad.draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, 5, Color(Ui.INK, fade))
	pad.draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, Color(col, col.a * fade))


func _see(id: String) -> void:
	fade = 1.0 - Layout.entry(Layout.active(), id).t


func _button(id: String, text: String, held: bool, at := Vector2.INF) -> void:
	if not Layout.FOLLOWS.has(id) and not wanted_on(id):
		return
	_see(id)
	var c := at if at.is_finite() else centre(id)
	_wood(c, radius(id), held)
	_word(c, text, 28 if radius(id) > 50.0 else 22, Ui.LIGHT, 0, radius(id) * 2.0 + 14.0)
	fade = 1.0


## A ring of pixel blocks.
func _ring(at: Vector2, r: float, alpha: float) -> void:
	for i in 40:
		var p := (at + Vector2.from_angle(TAU * i / 40.0) * r).snapped(Vector2(4, 4))
		pad.draw_rect(Rect2(p - Vector2(4, 4), Vector2(8, 8)), Color(Ui.INK, alpha * fade))


func _draw_pad() -> void:
	fade = 1.0
	if _close_shown():
		_button("close", "Close", _taken("close"))
	if not playing():
		return
	var can := offers()
	var k := scale_now()
	var at := move_centre if _taken("move") else centre("move")
	var grow: float = k * Layout.entry(Layout.active(), "move").s
	_see("move")
	_ring(at, radius("move"), 0.55 if _taken("move") else 0.3)
	_wood(at + walk * radius("move"), 44.0 * grow, sprinting)
	_word(at + walk * radius("move"), "Run" if sprinting else "Walk")
	fade = 1.0

	if can.building:
		var line: bool = Craft.def(world.build_mode).has("line")
		_button("place", ("Place end" if world.line_from.is_finite() else "Place start") if line else "Place", _taken("place"))
		_button("stop", "Cancel", _taken("stop"))
	else:
		var hit := centre("attack")
		grow = k * Layout.entry(Layout.active(), "attack").s
		_see("attack")
		_ring(hit, radius("attack"), 0.55 if _taken("attack") else 0.3)
		var knob := hit + push_dir * (radius("attack") - 44.0 * grow)
		_wood(knob, 52.0 * grow, pushed)
		_word(knob, "Attack", 28)
		fade = 1.0
		if pushed and push_dir != Vector2.ZERO:
			_wedge(push_dir)
		_button("guard", "Guard", _taken("guard") or world.guard_on)
		if _taken("guard") and guard_dir != Vector2.ZERO:
			_word(centre("guard") + guard_dir * (radius("guard") + 8.0), "•", 34, Ui.GOLD)
		_button("build", "Make", _taken("build"))

	if shown("use", can):
		if not can.use.is_empty():
			use_word = verb(can.use[0])
		_button("use", use_word, Keys.touch_down.has("use"))
	_button("dash", "Dash", _taken("dash"))
	_button("crouch", "Crouch", world.crouched_now())
	for id in ["chat", "map", "skills", "menu"]:
		_button(id, Layout.NAMES[id], _taken(id))
	if shown("throw", can):
		_button("throw", "Throw", _taken("throw"))
	if can.held:
		_button("drop", "Drop", _taken("drop"))
	if can.give:
		_button("give", "Give", _taken("give"))
	if can.store:
		_button("store", "Store", _taken("store"), _at_button("store", can))
	for i in mini(can.extras.size(), 2):
		var id := "extra%d" % (i + 1)
		_button(id, can.extras[i][1], _taken(id))
	if _taken("throw"):
		var over: bool = fingers.values().any(func(f): return f.role == "throw" and f.at.distance_to(centre("cancel")) <= radius("cancel") + TOUCH_SPARE)
		_button("cancel", "Cancel", over)

	# what that button (and the rest) would do, in words, over the buttons on the attack stick's side
	var lines: Array = []
	if not can.use.is_empty():
		lines.append([" · ".join(can.use), Ui.GOLD])
	for text in can.plain:
		lines.append([text, Ui.LIGHT])
	var room := safe_rect()
	var right := centre("attack").x >= room.get_center().x
	for i in lines.size():
		var y := room.end.y - 405.0 * k - (lines.size() - 1 - i) * 30.0
		_word(Vector2(room.end.x - 20.0 if right else room.position.x + 20.0, y), lines[i][0], 24, lines[i][1], 1 if right else -1)


## Where the hit will go, in blocks on the ground in front of you.
func _wedge(dir: Vector2) -> void:
	if not world.disp.has(world.my_name):
		return
	var to_screen: Transform2D = pad.get_viewport().get_canvas_transform()
	var me: Vector2 = world.disp[world.my_name] + Vector2(0, -4)
	for row in range(1, 5):
		for i in range(-row, row + 1):
			var p: Vector2 = to_screen * (me + dir.rotated(i * 0.14) * (14.0 + row * 11.0))
			p = p.snapped(Vector2(3, 3))
			pad.draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 6)), Color(Ui.GOLD, 0.85 - row * 0.12))
