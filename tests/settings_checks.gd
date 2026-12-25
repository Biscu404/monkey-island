extends RefCounted
## The settings file, the changeable keys, the Esc menu and "Text and menu size". Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Settings = preload("res://scripts/settings.gd")
const Keys = preload("res://scripts/keys.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Wheel = preload("res://scripts/wheel.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_settings.save"
const CFG := "user://selftest_settings.cfg"

var t          # the self-test (check)
var w


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	var old_path := Settings.path
	Settings.path = CFG
	Settings.windows = false
	_file()
	_keys()
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)
	w.set_process(false)
	_presses()
	_escape()
	_apply_button()
	_texts()
	_sizes()
	w.queue_free()
	Keys.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CFG))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	Settings.path = old_path
	Settings.load_file()


func _apply_button() -> void:
	w.open_menu()
	w.pause.open_settings()
	var win = w.pause.window
	win.show_tab(2)
	var was: bool = Settings.get_value("access.calm")
	win.choices["access.calm"][not was].pressed.emit()
	check(Settings.get_value("access.calm") == was and not win.apply_btn.disabled, "settings: a choice waits for Apply")
	win.back.pressed.emit()
	w.pause.open_settings()
	win = w.pause.window
	win.show_tab(2)
	check(Settings.get_value("access.calm") == was and win.pending.is_empty(), "settings: leaving drops what was not applied")
	win.choices["access.calm"][not was].pressed.emit()
	win.show_tab(0)
	check(not win.apply_btn.disabled, "settings: Apply stays for a choice on another tab")
	win.apply_btn.pressed.emit()
	check(Settings.get_value("access.calm") != was and win.apply_btn.disabled, "settings: Apply uses the choices")
	Settings.set_value("access.calm", was)
	w.close_menu()


func _write(text: String) -> void:
	var f := FileAccess.open(CFG, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _file() -> void:
	_write("[[[ this is not a settings file")
	Settings.load_file()
	check(Settings.get_value("access.ui_scale") == 100, "settings: a broken file is the normal settings")
	_write("[player]\nname=\"Ann\"\nkey=\"abc\"\n[access]\nui_scale=9000\nshake=7\n[keys]\nuse=\"x\"\n")
	Settings.load_file()
	check(Settings.get_value("access.ui_scale") == 100 and Settings.get_value("access.shake") == "full",
		"settings: out of range is the normal thing")
	Settings.set_value("access.calm", true)
	Settings.bind("use", KEY_F)
	var cf := ConfigFile.new()
	cf.load(CFG)
	check(cf.get_value("player", "name", "") == "Ann" and cf.get_value("player", "key", "") == "abc",
		"settings: changing one keeps the name and the key")
	Keys.reset()
	Settings.load_file()
	check(Keys.binding("use") == KEY_F and Settings.get_value("access.calm") == true, "settings: kept after a restart")
	Settings.set_value("access.calm", false)
	Settings.reset_keys()


func _keys() -> void:
	check(Keys.bind("use", KEY_Q) == "drop" and Keys.binding("use") == KEY_Q and Keys.binding("drop") == KEY_E,
		"keys: a used key swaps")
	Keys.reset()
	Keys.bind("strike", KEY_G)
	Keys.bind("use", -MOUSE_BUTTON_LEFT)
	check(Keys.action_of(KEY_G) == "strike" and Keys.action_of(-MOUSE_BUTTON_LEFT) == "use",
		"keys: strike on a key, an action on a mouse button")
	check(Keys.bind("use", KEY_ESCAPE) == "" and Keys.binding("use") == -MOUSE_BUTTON_LEFT, "keys: Esc stays Esc")
	Keys.reset()
	check(Keys.action_of(KEY_F) == "strike" and Keys.action_of(KEY_UP) == "up", "keys: the second ways")
	Keys.bind("use", KEY_F)
	check(Keys.action_of(KEY_F) == "use" and Keys.second("strike") == 0, "keys: a reassigned second way is let go")
	Keys.reset()


func _key(code: int, pressed := true) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = pressed
	return e


func _mouse(button: int, pressed := true, at := Vector2.ZERO) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = at
	return e


func _me() -> Dictionary:
	return w.S.players["Ann"]


func _presses() -> void:
	Keys.bind("strike", KEY_G)
	w._unhandled_input(_key(KEY_G))
	var held: bool = _me().want_strike or _me().cs == "wind"
	w._unhandled_input(_key(KEY_G, false))
	check(held and not _me().want_strike, "keys: a strike held and let go on a key")
	_me().cs = ""
	Keys.bind("guard", -MOUSE_BUTTON_XBUTTON1)
	w._unhandled_input(_mouse(MOUSE_BUTTON_XBUTTON1))
	check(_me().want_guard, "keys: guard held on a mouse button")
	w._unhandled_input(_mouse(MOUSE_BUTTON_XBUTTON1, false))
	check(not _me().want_guard, "keys: and let go")
	Keys.reset()

	Settings.set_value("access.guard_toggle", true)
	w._unhandled_input(_key(KEY_V))
	w._unhandled_input(_key(KEY_V, false))
	check(w.guard_on and _me().want_guard, "guard press on/off: stays up after letting go")
	w._unhandled_input(_key(KEY_V))
	check(not w.guard_on and not _me().want_guard, "guard press on/off: the next press lowers it")
	w._unhandled_input(_key(KEY_V))
	w.open_menu()
	check(not w.guard_on and not _me().want_guard, "guard press on/off: the menu lets go")
	w.close_menu()
	Settings.set_value("access.guard_toggle", false)

	Settings.set_value("access.sprint_toggle", true)
	w._unhandled_input(_key(KEY_SHIFT))
	w._unhandled_input(_key(KEY_SHIFT, false))
	check(w.sprint_on, "sprint press on/off: stays on")
	w.open_menu()
	check(not w.sprint_on, "sprint press on/off: the menu lets go")
	w.close_menu()
	Settings.set_value("access.sprint_toggle", false)


func _escape() -> void:
	var esc := _key(KEY_ESCAPE)
	w.wheel_open = true
	w._unhandled_input(esc)
	check(not w.wheel_open and w.pause == null, "Esc: closes the wheel first")
	w.build_mode = "campfire"
	w._unhandled_input(esc)
	check(w.build_mode == "" and w.pause == null, "Esc: closes a blueprint first")
	w.table_id = 1
	w._unhandled_input(esc)
	check(w.table_id == 0 and w.pause == null, "Esc: closes the table first")
	w._unhandled_input(esc)
	check(w.pause != null and not w.ui_layer().visible, "Esc: with nothing open, the menu; the HUD goes")
	w.pause._unhandled_input(esc)
	check(w.pause == null and w.ui_layer().visible, "Esc: again closes it")
	w._unhandled_input(_key(KEY_H))
	check(w.pause != null and w.pause.window != null and w.pause.window.tab == 1, "H: opens the list of keys")
	w.pause.window._input(_key(KEY_H))
	check(w.pause == null, "H: and puts it away")
	w.open_menu()
	w.pause.open_settings()
	w.pause.window._input(esc)
	check(w.pause != null and w.pause.window == null, "Esc: from settings, one step back")
	_me().hurt = 0.5
	w.pause._process(0.1)
	check(w.pause == null, "menu: being hit closes it")
	_me().hurt = 0.0


func _texts() -> void:
	Keys.bind("use", KEY_F)
	var said: String = Keys.fill("Press {use} at charcoal")
	check(said == "Press F at charcoal", "keys: texts name the real key, got " + said)
	Keys.bind("wheel", KEY_Z)
	var left := []
	for kind in T.ITEM_USE:
		var s: String = Keys.fill(T.ITEM_USE[kind])
		if s.contains("{") or s.contains("(B") or s.contains("Press E"):
			left.append(kind)
	Keys.reset()
	check(left.is_empty(), "keys: no fixed key left in item notes: %s" % str(left))


## Clicks on the slots and the wheel land at every "Text and menu size".
func _sizes() -> void:
	for f in [1.0, 1.25, 1.5]:
		UiScale.fit(w.ui_layer(), w.ui_root, f)
		var xform: Transform2D = w.hud.get_global_transform_with_canvas()
		var at: Vector2 = xform * w.slot_rect(2, 5, w.hud.size).get_center()
		check(is_equal_approx(xform.get_scale().x, f) and w.slot_at(w._hud_point(at), 5, w.hud.size) == 2,
			"size %d%%: a click on a slot lands" % roundi(f * 100))
		var item: Dictionary = Wheel.layout(w.hud.size, 0).items[0]
		var hit: Dictionary = Wheel.hit(w.hud.size, 0, w._hud_point(xform * Vector2(item.at)))
		check(hit.get("item", "") == item.id, "size %d%%: a click on the wheel lands" % roundi(f * 100))
	UiScale.fit(w.ui_layer(), w.ui_root, 1.0)
