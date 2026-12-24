extends VBoxContainer
## The bot switches in the F1 menu, one small block that any version of the menu can hold: add_child(it) and set
## `world`. Shown only to the host of the small test island. It only asks; the host decides (bots.gd from_menu).

const T = preload("res://scripts/tune.gd")

var world
var _choices := {}
var _reasons: Button


func _ready() -> void:
	var l := Label.new()
	l.text = "Bots"
	add_child(l)
	var row := HBoxContainer.new()
	add_child(row)
	for n in T.BOT_CHOICES:
		_choices[n] = _button(row, str(n), func(): world._send_debug("bots", n))
		_choices[n].toggle_mode = true
	_reasons = _button(self, "", func(): world._send_debug("bot_panel"))


func _button(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _process(_dt: float) -> void:
	if not is_visible_in_tree() and visible:
		return
	visible = world.is_host and not world.dedicated and world.island_id in preload("res://scripts/tune.gd").BOT_ISLANDS
	if not visible:
		return
	var count: int = 0 if world.bots == null else world.bots.list.size()
	for n in _choices:
		_choices[n].set_pressed_no_signal(count == n)
	var watching: String = "" if world.bots == null else world.bots.panel_bot
	_reasons.text = "Bot reasons: %s (next)" % (watching if watching != "" else "off")
