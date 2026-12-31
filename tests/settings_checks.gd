extends RefCounted
## The settings file, the changeable keys, the Esc menu and "Text and menu size". Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const TitleMenu = preload("res://scripts/title_menu.gd")
const Credits = preload("res://scripts/credits.gd")
const Pix = preload("res://scripts/pix.gd")
const Main = preload("res://scripts/main.gd")
const Settings = preload("res://scripts/settings.gd")
const Keys = preload("res://scripts/keys.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Wheel = preload("res://scripts/wheel.gd")
const T = preload("res://scripts/tune.gd")
const Night = preload("res://scripts/night.gd")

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
	_ends()
	_title()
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
	win.choices["access.calm"].pressed.emit()
	check(Settings.get_value("access.calm") == was and not win.apply_btn.disabled, "settings: a choice waits for Apply")
	win.back.pressed.emit()
	w.pause.open_settings()
	win = w.pause.window
	win.show_tab(2)
	check(Settings.get_value("access.calm") == was and win.pending.is_empty(), "settings: leaving drops what was not applied")
	win.choices["access.calm"].pressed.emit()
	win.show_tab(0)
	check(not win.apply_btn.disabled, "settings: Apply stays for a choice on another tab")
	win.apply_btn.pressed.emit()
	check(Settings.get_value("access.calm") != was and win.apply_btn.disabled, "settings: Apply uses the choices")
	Settings.set_value("access.calm", was)
	w.close_menu()


func _ends() -> void:
	w.open_menu()
	w.pause.open_settings()
	var win = w.pause.window
	win.show_tab(2)
	var shake = win.choices["access.shake"]
	shake.show_value(Settings.SHAKES[0])
	shake.step(-1)
	var low: bool = shake.value == Settings.SHAKES[0]
	for i in 6:
		shake.step(1)
	check(low and shake.value == Settings.SHAKES[-1] and win.pending.get("access.shake") == Settings.SHAKES[-1],
		"settings: a box stops at both ends")
	w.close_menu()


func _credits(menu) -> void:
	var songs := 0
	var fine := true
	for a in Credits.MUSIC:
		songs += a.songs.size()
		for text in [a.artist, a.licence] + a.songs + a.sources:
			fine = fine and Pix.has(text)
		for url in [a.licence_url] + a.sources:
			fine = fine and url.begins_with("https://")
	check(songs == 24 and fine, "credits: 24 songs, each with letters the font has and https links")
	menu.open_credits()
	check(menu.credits.visible and not menu.stack.visible and not menu.credits_link.visible, "credits: the page opens over the menu")
	menu.credits.close()
	check(not menu.credits.visible and menu.stack.visible and menu.credits_link.visible, "credits: and closes again")


func _title() -> void:
	var now := 100000.0
	var last := {"sky": 1000.0, "at": now - 4200.0, "runs": true}
	check(TitleMenu.picture_of(last, now) == "night", "title: the online island goes on while you are away")
	last.runs = false
	check(TitleMenu.picture_of(last, now) == "day", "title: your own island stands still")
	check(TitleMenu.picture_of({}, now) == "day" and TitleMenu.picture_of({"sky": "x", "at": 1.0, "runs": true}, now) == "day"
		and TitleMenu.picture_of({"sky": NAN, "at": 1.0, "runs": false}, now) == "day", "title: nothing or broken is the beach")
	var dusk := {"sky": Night.starts().sunset + 1.0, "at": now, "runs": false}
	check(TitleMenu.picture_of(dusk, now) == "sunset" and TitleMenu.picture_of(dusk, now, false) == "day",
		"title: an island left at sunset shows the sunset, or the beach while there is no picture")
	check(TitleMenu.sunset_of(0.0) == "c" and TitleMenu.sunset_of(T.SUNSET_RARE_CHANCE) == "b" and TitleMenu.sunset_of(0.99) == "b",
		"title: the campfire sunset is the rare one")

	var m = Main.new()
	m.menu = TitleMenu.new()
	t.root.add_child(m.menu)
	m.menu.set_choice(true, T.AP_REFILL_HOURS, false)
	var first: Dictionary = m.menu.choice()
	check(first == {"on": true, "hours": T.AP_REFILL_HOURS, "together": false} and m.menu.island_pick.value == "sector1",
		"friend page: starts as before")
	m.menu.mode_pick.step(1)
	m.menu.start_pick.step(1)
	m._island_choice()
	var cf := ConfigFile.new()
	cf.load(CFG)
	check(cf.get_value("island", "ap_on") == false and cf.get_value("island", "together") == true
		and cf.get_value("island", "ap_hours") == T.AP_REFILL_HOURS, "friend page: saves mode, refill and start")
	_credits(m.menu)
	m.menu.name_edit.text = "  "
	m._start("solo", "")
	check(m.menu.message == "Type a name first." and m.world == null, "title: an empty name says so")

	Settings.set_value("access.calm", false)
	cf.load(CFG)
	cf.set_value("player", "name", "Ann")
	cf.set_value("player", "key", "abc")
	cf.save(CFG)
	m.world = w
	m._remember_sky()
	m.world = null
	cf.load(CFG)
	check(cf.get_value("player", "name", "") == "Ann" and cf.get_value("player", "key", "") == "abc"
		and cf.has_section_key("last_island", "sky"), "title: remembering the sky keeps name and key")

	m.menu.cover(true)
	m.menu.cover(false)
	check(m.menu.planks[2].has_focus() and m.menu.stack.visible, "title: back from settings, Settings is picked")
	m.menu.queue_free()
	m.free()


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
	_write("[access]\ncolours=true\n")   # written while the choice was still called "Stronger colours"
	Settings.load_file()
	check(Settings.get_value("access.colours") == true, "settings: the colour choice of an old file is kept")
	Settings.set_value("access.colours", false)
	Settings.reset_keys()


func _keys() -> void:
	check(Keys.bind("use", KEY_Q) == "give" and Keys.binding("use") == KEY_Q and Keys.binding("give") == KEY_E,
		"keys: a used key swaps")
	Keys.reset()
	check(Keys.binding("drop") == KEY_G and Keys.binding("give") == KEY_Q, "keys: G drops, Q gives")
	Keys.restore({"strike": KEY_G, "give": -MOUSE_BUTTON_LEFT})
	check(Keys.binding("strike") == KEY_G and Keys.binding("drop") == KEY_Q, "keys: a chosen G stays, drop takes Q")
	Keys.restore({"use": KEY_Q, "drop": KEY_E})
	check(Keys.binding("use") == KEY_Q and Keys.binding("drop") == KEY_E and Keys.binding("give") == KEY_G,
		"keys: a chosen Q stays, give takes G")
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
