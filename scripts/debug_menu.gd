extends PanelContainer
## The F1 menu: a panel on the right, the game keeps running behind it. It only asks; the host decides
## (debug.gd). Switches show what the host says is on, so they can't drift from the truth. At the top is the
## player / admin mode switch; in player mode that is all there is.

const T = preload("res://scripts/tune.gd")
const Sounds = preload("res://scripts/noise.gd")
const Sk = preload("res://scripts/skills.gd")
const Debug = preload("res://scripts/debug.gd")
const BotMenu = preload("res://scripts/bots/menu.gd")

const WIDTH := 292.0
const HEIGHT := 440.0       # admin mode; it scrolls inside
const FONT := 12

var world
var mode_buttons := {}   # admin mode on? -> Button
var foot: HBoxContainer
var tabs: TabContainer
var toggles := {}        # p.dbg key -> switch
var skill_sliders := {}   # skill bar -> [slider, label]
var walk_slider: HSlider
var marks_label: Label
var walk_label: Label
var slots_slider: HSlider
var slots_label: Label
var speed_buttons := {}  # speed -> Button
var pause_button: Button
var sky_fast_button: Button
var hurt_button: Button
var price_buttons := {}   # price set -> Button
var building_buttons := {}
var dummy_buttons := {}   # test survivor mode -> Button
var item_rows := {}       # item -> its row in the Items tab
var search: LineEdit
var info_button: Button
var boxes_button: Button
var admins_box: VBoxContainer
var admins_of := []       # what the admin rows were made for
var points_buttons: Array = []
var places_box: VBoxContainer
var places_of := ""      # which island the list of places was made for
var reset_ask: Button
var reset_row: HBoxContainer


func _ready() -> void:
	visible = false
	anchor_left = 1.0
	anchor_right = 1.0
	offset_left = -WIDTH - 12.0
	offset_right = -12.0
	offset_top = 104.0   # under the clock
	offset_bottom = offset_top
	var font := FONT
	if world.touch != null:   # fingers: bigger letters and taller buttons, from the top of the screen
		font = 16
		offset_top = 8.0
		offset_bottom = offset_top
	if world.touch != null:
		offset_left = -400.0 - 12.0
		grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var look := Theme.new()
	look.default_font_size = font
	for kind in ["Button", "Label", "TabContainer", "TabBar", "LineEdit"]:
		look.set_font_size("font_size", kind, font)
	for state in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color("2b3a49") if state != "hover" else Color("3a4d60")
		if state.ends_with("pressed"):
			bs.bg_color = Color("3f5a38")
		bs.set_corner_radius_all(5)
		bs.content_margin_left = 6.0
		bs.content_margin_right = 6.0
		bs.content_margin_top = 2.0 if world.touch == null else 11.0
		bs.content_margin_bottom = bs.content_margin_top
		look.set_stylebox(state, "Button", bs)
	theme = look
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.15, 0.2, 0.92)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(8)
	sb.border_color = Color("c9a46b")
	sb.set_border_width_all(2)
	add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	add_child(box)
	var modes := _row(box)
	for admin in [false, true]:
		mode_buttons[admin] = _button(modes, "Admin mode" if admin else "Player mode", world._send_debug.bind("mode", admin))
		mode_buttons[admin].toggle_mode = true
	tabs = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.get_tab_bar().focus_mode = Control.FOCUS_NONE
	box.add_child(tabs)
	_player_tab(_tab("Player"))
	_items_tab(_tab("Items"))
	_world_tab(_tab("World"))
	places_box = _tab("Places")
	_sounds_tab(_tab("Sounds"))
	_skills_tab(_tab("Skills"))
	foot = HBoxContainer.new()
	box.add_child(foot)
	_button(foot, "Turn all cheats off", func():
		world.dbg_info = false
		world.hide_boxes = false
		world._send_debug("all_off"))
	_button(foot, "Close (F1)", func(): visible = false)
	_show_mode()


## The whole menu in admin mode; only the switch, in a panel no taller than it, in player mode.
func _show_mode() -> void:
	var on_now: bool = world.admin_on()
	for admin in mode_buttons:
		mode_buttons[admin].set_pressed_no_signal(admin == on_now)
	tabs.visible = on_now
	foot.visible = on_now
	var tall := HEIGHT
	if world.touch != null:
		tall = world.ui_root.size.y - offset_top - 8.0
	offset_bottom = offset_top + (tall if on_now else 0.0)


func _tab(title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	return box


## Buttons never take the keyboard, so Space, Enter and the arrows stay with the game.
func _button(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if cb.is_valid():
		b.pressed.connect(cb)
	parent.add_child(b)
	return b


## A button that stays in and says so: ON in green, or off.
func _switch(parent: Control, text: String, cb: Callable) -> Button:
	var b := _button(parent, "", Callable())
	b.toggle_mode = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.set_meta("label", text)
	for c in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, Color("9be38c"))
	b.toggled.connect(cb)
	_show(b, false)
	return b


func _show(b: Button, on_now: bool) -> void:
	b.set_pressed_no_signal(on_now)
	b.text = "%s   %s" % ["[ON]" if on_now else "[off]", b.get_meta("label")]


func _row(parent: Control, label := "") -> HBoxContainer:
	var row := HBoxContainer.new()
	parent.add_child(row)
	if label != "":
		var l := Label.new()
		l.text = label
		l.custom_minimum_size = Vector2(92, 0)
		row.add_child(l)
	return row


func _cheat(parent: Control, key: String, text: String) -> void:
	toggles[key] = _switch(parent, text, func(v): world._send_debug(key, v))


## A slider with its name before it and its value after it.
func _slider(parent: Control, text: String, lo: float, hi: float, step: float, cb: Callable) -> Array:
	var row := _row(parent, text)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.focus_mode = Control.FOCUS_NONE
	s.scrollable = false   # the wheel scrolls the menu, not the value
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(cb)
	row.add_child(s)
	var l := Label.new()
	l.custom_minimum_size = Vector2(30, 0)
	row.add_child(l)
	return [s, l]


func _player_tab(box: VBoxContainer) -> void:
	# only this screen changes, so the host is not asked
	boxes_button = _switch(box, "Hide the wooden boards (food, clock...)", func(v): world.hide_boxes = v)
	var cheats := GridContainer.new()
	cheats.columns = 2
	box.add_child(cheats)
	_cheat(cheats, "god", "Can't be hurt")
	_cheat(cheats, "ap", "Endless points")
	_cheat(cheats, "nohunger", "No hunger")
	_cheat(cheats, "nothirst", "No thirst")
	_cheat(cheats, "noclip", "Walk through")
	_cheat(cheats, "alone", "One axe fells")
	var walk := _slider(box, "Walking speed", 1.0, T.DEBUG_WALK_MAX, 0.5, func(v): world._send_debug("walk", v))
	walk_slider = walk[0]
	walk_label = walk[1]
	var slots := _slider(box, "Item slots", T.HAND_SLOTS, T.DEBUG_SLOTS, 1, func(v): world._send_debug("slots", int(v)))
	slots_slider = slots[0]
	slots_label = slots[1]
	var marks := _slider(box, "Sound mark size", 0.5, 2.0, 0.1, func(v):
		Sounds.size_mult = v
		marks_label.text = "%.1f" % v)
	marks[0].set_value_no_signal(Sounds.size_mult)
	marks_label = marks[1]
	marks_label.text = "%.1f" % Sounds.size_mult
	for need in [["Food", "food"], ["Water", "water"], ["Health", "health"]]:
		var row := _row(box, need[0])
		_button(row, "Fill", world._send_debug.bind("need", [need[1], true]))
		_button(row, "Empty", world._send_debug.bind("need", [need[1], false]))
	_button(box, "Starve me (collapse)", world._send_debug.bind("starve"))
	var dummy := _row(box, "Test survivor")
	_button(dummy, "Starve it", world._send_debug.bind("dummy_starve"))
	dummy_buttons["save"] = _button(dummy, "Saves you", world._send_debug.bind("dummy_mode", "save"))
	dummy_buttons["save"].toggle_mode = true
	var pts := _row(box, "Points")
	points_buttons = [
		_button(pts, "+%d (P)" % T.AP_TEST_GRANT, world._send_cmd.bind("ap_give", 0)),
		_button(pts, "Set to 0 (O)", world._send_cmd.bind("ap_zero", 0)),
	]
	_button(box, "Give held item to the nearest (Q)", world._send_cmd.bind("give", 0))


func _skills_tab(box: VBoxContainer) -> void:
	for id in Sk.ORDER:
		for bar in Sk.BARS.get(id, [id]):
			skill_sliders[bar] = _slider(box, Sk.title(bar), 0, Sk.bar_max(bar), 1, func(v): world._send_debug("skill", [bar, int(v)]))
	skill_sliders["survival"] = _slider(box, Sk.title("survival"), 0, T.SURVIVOR_MAX, 1, func(v): world._send_debug("skill", ["survival", int(v)]))


func _items_tab(box: VBoxContainer) -> void:
	_cheat(box, "free", "Free building (done when placed)")
	var homes := _row(box, "Build a home here")
	for n in T.HOME_LEVELS:
		_button(homes, "%d kinds" % n, world._send_debug.bind("home_build", n))
	_button(box, "Set cosy time to 1 minute", world._send_debug.bind("home_minute"))
	_button(box, "Remove the build closest to me", world._send_debug.bind("remove_build", null))
	_button(box, "Place finished flag (with snips, pens, resin)", world._send_debug.bind("flag_kit", null))
	_button(box, "Clear nearest drawing", world._send_debug.bind("clear_drawing", null))
	_button(box, "Place a body", world._send_debug.bind("grave_body", null))
	_button(box, "Place a marked grave", world._send_debug.bind("grave_marked", null))
	_button(box, "Make nearest grave 20 days older", world._send_debug.bind("grave_age", null))
	_button(box, "Let nearest grave fall now", world._send_debug.bind("grave_fall", null))
	search = LineEdit.new()
	search.placeholder_text = "Search items..."
	search.clear_button_enabled = true
	search.text_changed.connect(filter_items)
	search.text_submitted.connect(func(_text): search.release_focus())
	search.focus_entered.connect(func(): world._release_combat())
	box.add_child(search)
	for kind in Debug.item_list():
		var row := _row(box, T.ITEMS[kind].label)
		item_rows[kind] = row
		row.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.get_child(0).mouse_filter = Control.MOUSE_FILTER_PASS   # so its card can show
		row.get_child(0).tooltip_text = "\n".join(world.item_card(kind))
		_button(row, "x1", world._send_debug.bind("give", [kind, 1])).size_flags_horizontal = Control.SIZE_FILL
		_button(row, "x10", world._send_debug.bind("give", [kind, 10])).size_flags_horizontal = Control.SIZE_FILL


## Shows the items whose name holds `text`.
func filter_items(text: String) -> void:
	var want := text.strip_edges().to_lower()
	for kind in item_rows:
		item_rows[kind].visible = want == "" or T.ITEMS[kind].label.to_lower().contains(want)


func _world_tab(box: VBoxContainer) -> void:
	var bot_menu := BotMenu.new()
	bot_menu.world = world
	box.add_child(bot_menu)
	var l := Label.new()
	l.text = "Time speed (T)"
	box.add_child(l)
	var speeds := _row(box)
	for s in T.DEBUG_SPEEDS:
		speed_buttons[s] = _button(speeds, "x%s" % speed_text(s), world._send_debug.bind("time", s))
		speed_buttons[s].toggle_mode = true
	pause_button = _switch(box, "Pause the world clock", func(v): world._send_debug("pause", v))
	_button(box, "Call a small swirl", world._send_debug.bind("swirl", 0))
	var hens := Label.new()
	hens.text = "Chickens"
	box.add_child(hens)
	var hen_row := _row(box)
	_button(hen_row, "Sleeping one", world._send_debug.bind("hen_give"))
	_button(hen_row, "Stocked pen here", world._send_debug.bind("hen_pen"))
	_button(_row(box), "Next morning now", world._send_debug.bind("hen_morning"))
	var health_row := _row(box)
	for pair in [["Nearest pen: sad", 1], ["sick", 2], ["healthy", 0]]:
		_button(health_row, pair[0], world._send_debug.bind("hen_health", pair[1]))
	var sky := Label.new()
	sky.text = "Sky (the light outside)"
	box.add_child(sky)
	var looks := _row(box)
	for entry in T.SKY_LOOKS:
		_button(looks, entry[0].capitalize(), world._send_debug.bind("sky", entry[0]))
	sky_fast_button = _switch(box, "Fast sky (%d times)" % int(T.SKY_FAST), func(v): world._send_debug("sky_fast", v))
	var clock_label := Label.new()
	clock_label.text = "World time (food, regrowth)"
	box.add_child(clock_label)
	var hours := _row(box)
	for h in T.DEBUG_HOURS:
		_button(hours, h[0], world._send_debug.bind("hour", h[1]))
	var prices := _row(box, "Prices")
	for key in T.PRICE_SETS:
		price_buttons[key] = _button(prices, T.PRICE_SETS[key], world._send_debug.bind("prices", key))
		price_buttons[key].toggle_mode = true
	var building := _row(box, "Building")
	for entry in [["old", "Today's"], ["new", "Experimental"]]:
		building_buttons[entry[0]] = _button(building, entry[1], world._send_debug.bind("building", entry[0]))
		building_buttons[entry[0]].toggle_mode = true
	var wash_row := _row(box, "Wash ashore")
	var wash := HFlowContainer.new()   # four buttons don't fit on one line: they wrap
	wash.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wash_row.add_child(wash)
	for b in [["Random", "random"], ["Near me", "near"], ["Go there", "goto"], ["Take it away", "away"]]:
		_button(wash, b[0], world._send_debug.bind("wash", b[1]))
	var spots := _row(box, "All spots")
	_button(spots, "Refill", world._send_debug.bind("spots", true))
	_button(spots, "Empty", world._send_debug.bind("spots", false))
	var dummy := _row(box, "Test survivor")
	_button(dummy, "Place", world._send_debug.bind("dummy", true))
	_button(dummy, "Remove", world._send_debug.bind("dummy", false))
	var doing := _row(box, "It does")
	var modes := HFlowContainer.new()   # five choices don't fit on one line: they wrap
	modes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doing.add_child(modes)
	for mode in T.DUMMY_MODES:
		if mode == "save":
			continue   # on the Player tab, next to "Starve me"
		dummy_buttons[mode] = _button(modes, T.DUMMY_MODES[mode], world._send_debug.bind("dummy_mode", mode))
		dummy_buttons[mode].toggle_mode = true
	var regrow := _row(box, "Regrow")
	_button(regrow, "Trees", world._send_debug.bind("regrow", null))
	_button(regrow, "Grass", world._send_debug.bind("grass", true))
	hurt_button = _switch(box, "Falling trees hurt", func(v): world._send_debug("tree_hurt", v))
	_animal_rows(box)
	admins_box = VBoxContainer.new()
	box.add_child(admins_box)
	info_button = _switch(box, "Show frame rate, position, spots, animals", func(v): world.dbg_info = v)
	info_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not world.is_host:
		return
	reset_ask = _button(box, "Reset the test island...", func():
		reset_ask.hide()
		reset_row.show())
	reset_row = _row(box, "Are you sure?")
	_button(reset_row, "Yes, wipe it", func():
		world._send_debug("reset")
		_unask())
	_button(reset_row, "No", _unask)
	reset_row.hide()


## The animals' buttons, on their own so they can move to another tab.
## One row per survivor, for the island's owner: give admin, or take it back.
func _fill_admins() -> void:
	var granted: Array = world.S.get("granted", [])
	var names: Array = world.S.players.values().filter(func(p): return not p.get("bot", false) and not p.get("dummy", false) and p.name != world.my_name).map(func(p): return p.name)
	var made := [names, granted.duplicate()]
	if made == admins_of:
		return
	admins_of = made
	for c in admins_box.get_children():
		c.queue_free()
	for nm in names:
		var has: bool = nm in granted
		var row := _row(admins_box, nm)
		_button(row, "Take admin" if has else "Make admin", world._send_debug.bind("grant", [nm, not has]))


func _animal_rows(box: VBoxContainer) -> void:
	for kind in world.Animals.KINDS:
		var row := _row(box, kind.capitalize())
		_button(row, "Spawn", world._send_debug.bind("animal_add", kind))
		_button(row, "Bring here", world._send_debug.bind("animal_here", kind))
	for way in [["5 lizards here", "lizard_five"], ["Lizards lose their tails", "lizard_notails"], ["Startle the lizards", "lizard_startle"]]:
		_button(box, way[0], world._send_debug.bind(way[1], null))
	_button(box, "Put all animals back home", world._send_debug.bind("animal_reset", null))
	_button(box, "Parrots forget what they heard", world._send_debug.bind("parrots_forget", null))


func _sounds_tab(box: VBoxContainer) -> void:
	_button(box, "Ten at once", world._send_debug.bind("noise", ["ten", 0]))
	for kind in T.NOISE:
		var row := _row(box, kind.capitalize())
		for way in [["Left", 8], ["Right", 0], ["Up", 12], ["Down", 4], ["Here", -1]]:
			_button(row, way[0], world._send_debug.bind("noise", [kind, way[1]]))
		row.get_child(0).custom_minimum_size.x = 44


func _unask() -> void:
	if reset_ask != null:
		reset_row.hide()
		reset_ask.show()


func _fill_places() -> void:
	places_of = world.map.id
	for c in places_box.get_children():
		c.queue_free()
	_button(places_box, "Open the map and click to teleport (M)", func():
		visible = false
		world.toggle_map())
	if world.map.spawns.size() > 1:
		var beach := _row(places_box)
		_button(beach, "Previous start (Shift+J)", world.jump_beach.bind(-1))
		_button(beach, "Next start (J)", world.jump_beach.bind(1))
	for place in Debug.places(world.map):
		_button(places_box, place.name, world.go_to.bind(place.pos))


static func speed_text(s: float) -> String:
	return str(int(s)) if s == floorf(s) else str(s)


func toggle() -> void:
	visible = not visible
	_unask()
	_show_mode()


func _process(_dt: float) -> void:
	if not visible or world.S.is_empty() or not world.S.players.has(world.my_name):
		return
	_show_mode()
	if places_of != world.map.id:
		_fill_places()
	var me: Dictionary = world.S.players[world.my_name]
	for key in toggles:
		_show(toggles[key], Debug.on(me, key))
	walk_slider.set_value_no_signal(Debug.walk_mult(me))
	walk_label.text = "x%s" % speed_text(Debug.walk_mult(me))
	slots_slider.set_value_no_signal(Debug.slot_count(me))
	slots_label.text = str(Debug.slot_count(me))
	for s in speed_buttons:
		speed_buttons[s].set_pressed_no_signal(world.S.speed == s)
	_show(pause_button, world.S.get("paused", false))
	_show(sky_fast_button, world.S.get("sky_fast", false))
	for key in price_buttons:
		price_buttons[key].set_pressed_no_signal(world.S.get("prices", "A") == key)
	for key in building_buttons:
		building_buttons[key].set_pressed_no_signal(world.S.get("building", "old") == key)
	for bar in skill_sliders:
		var lv: int = world.level(me, bar)
		skill_sliders[bar][0].set_value_no_signal(lv)
		skill_sliders[bar][1].text = str(lv)
	_show(info_button, world.dbg_info)
	_show(boxes_button, world.hide_boxes)
	admins_box.visible = world.is_host or world.is_owner
	if admins_box.visible:
		_fill_admins()
	_show(hurt_button, not world.S.get("trees_safe", false))
	var doing: String = world.S.players.get(Debug.DUMMY, {}).get("dummy_mode", "")
	for mode in dummy_buttons:
		dummy_buttons[mode].set_pressed_no_signal(doing == mode)
	for b in points_buttons:
		b.disabled = not world.S.get("ap_on", false)
