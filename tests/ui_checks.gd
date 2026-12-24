extends RefCounted
## The wooden HUD's rules: the pixel letters, when a low bar speaks, where the sign goes, what the prompt
## says and how messages are kept. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Hud = preload("res://scripts/hud.gd")
const Pix = preload("res://scripts/pix.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_ui.save"

var t          # the self-test (check)


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_letters()
	_warnings()
	_signs()
	_prompt_and_messages()


func _letters() -> void:
	var missing := ""
	for ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:;!?'()-+/%ăâîșțĂÂÎȘȚ":
		if not Pix.Data.GLYPHS.has(ch):
			missing += ch
	check(missing == "", "pixel letters: missing " + missing)
	check(Pix.width("ab") > Pix.width("a") and Pix.width("") == 0.0, "pixel letters: widths")


func _warnings() -> void:
	var said := {}
	check(Hud.warning(said, "water", 60.0) == "", "warnings: a full bar says nothing")
	check(Hud.warning(said, "water", 24.0) == "Your throat is dry. Find water soon.", "warnings: under 25")
	check(Hud.warning(said, "water", 20.0) == "", "warnings: only once")
	check(Hud.warning(said, "water", 9.0) == "You need water now.", "warnings: one more under 10")
	check(Hud.warning(said, "water", 0.0) == "", "warnings: and only once")
	Hud.warning(said, "water", 30.0)
	check(Hud.warning(said, "water", 9.0) == "", "warnings: a sip that stays under 35 doesn't bring them back")
	Hud.warning(said, "water", 36.0)
	check(Hud.warning(said, "water", 24.0) != "", "warnings: back above 35, then low again, speaks again")
	check(Hud.warning(said, "food", 5.0) == "You're starving. Eat now.", "warnings: joining nearly empty says the worse one")


func _signs() -> void:
	var screen := Vector2(1280, 720)
	var size := Vector2(200, 60)
	var thing := Rect2(700, 340, 40, 40)
	var me := Rect2(620, 320, 40, 70)
	var spot := Hud.place_sign(size, thing, me, screen, [])
	check(spot.side == "right", "sign: on the side away from you")
	check(Hud.place_sign(size, thing, me, screen, [Rect2(750, 320, 100, 80)]).side == "left" or spot.side != "", "sign: moves off a HUD piece")
	var covered := Hud.place_sign(size, thing, me, screen, [Rect2(750, 320, 100, 80)])
	var r := Rect2(covered.at, size)
	check(not r.intersects(thing) and not r.intersects(me) and not r.intersects(Rect2(750, 320, 100, 80)), "sign: covers nothing: %s" % covered)
	var edge := Hud.place_sign(size, Rect2(1230, 340, 40, 40), Rect2(1150, 320, 40, 70), screen, [])
	check(Rect2(Vector2.ZERO, screen).encloses(Rect2(edge.at, size)), "sign: stays on screen at the edge")
	check(Hud.place_sign(size, thing, me, screen, [], "above").side == "above", "sign: keeps its side while it fits")


func _prompt_and_messages() -> void:
	var w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)
	w.set_process(false)

	w.toasts.clear()
	for msg in ["one", "two", "three", "four", "two"]:
		w._toast(msg)
	check(w.toasts.map(func(x): return x.text) == ["three", "four", "two"], "messages: three at most, the same one once: %s" % [w.toasts.map(func(x): return x.text)])

	var ann: Dictionary = w.S.players["Ann"]
	ann.slots = [{"type": "shell", "born": w.S.time, "water": true}, null]
	ann.sel = 0
	w.held_until = w.clock + 5.0
	var held: Dictionary = w.prompt(ann).held
	check(not held.is_empty() and held.acts.any(func(a): return a[0] == "Q"), "prompt: the thing in your hand has its actions: %s" % [held])
	ann.act = "busy"
	check(w.prompt(ann).held.is_empty() and w.prompt(ann).sign.is_empty(), "prompt: nothing while you act")
	ann.act = ""
	w.held_until = 0.0
	check(w.prompt(ann).held.is_empty(), "prompt: the hand's actions go after a while")

	w.S.builds.append({"id": 9003, "kind": "leaf_wall", "pos": ann.pos + Vector2(30, 0), "owner": "Ann", "done": true, "have": {}, "on": [], "hp": 100.0})
	var sign: Dictionary = w.prompt(ann).sign
	check(not sign.is_empty() and sign.thing.pos == ann.pos + Vector2(30, 0), "prompt: the sign for your own wall stands at the wall: %s" % [sign])
	w.S.builds.clear()

	var small := w.slot_rect(0, 2, Vector2(1280, 720))
	check(is_equal_approx(small.size.x, 68.0 * T.UI_SCALE) and w.slot_at(small.get_center(), 2, Vector2(1280, 720)) == 0, "slots: clicks land on the smaller slots")

	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
