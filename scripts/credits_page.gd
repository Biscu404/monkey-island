extends Control
## The Credits page of the title menu: every song's artist, licence and source, from credits.gd.

signal closed

const Widgets = preload("res://scripts/menu_widgets.gd")
const UiTheme = preload("res://scripts/ui_theme.gd")
const Lang = preload("res://scripts/lang.gd")
const Credits = preload("res://scripts/credits.gd")

const WIDE := 660.0   # of the text inside the frame

var scroll: ScrollContainer
var list: VBoxContainer
var back: Widgets.Plank


## A line that opens a web page: brown letters, gold when picked.
class WebLine extends Button:
	var label := ""
	var url := ""

	func _init(text: String, to: String) -> void:
		label = text
		url = to
		custom_minimum_size.y = 24
		for look in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			add_theme_stylebox_override(look, StyleBoxEmpty.new())
		pressed.connect(func(): OS.shell_open(url))
		mouse_entered.connect(grab_focus)
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)

	func _draw() -> void:
		var W = load("res://scripts/menu_widgets.gd")
		W.write(self, Vector2.ZERO, label, W.GOLD if has_focus() else W.HEAD)


func _init() -> void:
	size = Vector2(760, 600)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiTheme.frame())
	frame.size = size
	add_child(frame)
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", UiTheme.paper())
	frame.add_child(paper)
	var title := Widgets.Text.new(Lang.t("title.credits"), Widgets.HEAD)
	title.position = Vector2(50, 36)
	add_child(title)
	scroll = ScrollContainer.new()
	scroll.position = Vector2(50, 72)
	scroll.size = Vector2(WIDE, 440)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	# the bar in the game's own wood, not Godot's plain grey strip
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 16
	bar.add_theme_stylebox_override("scroll", StyleBoxEmpty.new())
	for look in ["grabber", "grabber_highlight", "grabber_pressed"]:
		bar.add_theme_stylebox_override(look, UiTheme.tab_box(look != "grabber"))
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 2)
	scroll.add_child(list)
	_fill()
	back = Widgets.Plank.new(Lang.t("friend.back"), 244, 48)
	back.position = Vector2((size.x - 244) / 2.0, 524)
	back.pressed.connect(close)
	back.mouse_entered.connect(back.grab_focus)
	add_child(back)
	hide()


func _line(text: String, col: Color) -> void:
	var l := Widgets.Text.new(text, col, true)
	l.custom_minimum_size.x = WIDE - 24.0
	list.add_child(l)


func _gap() -> void:
	var c := Control.new()
	c.custom_minimum_size.y = 14
	list.add_child(c)


func _fill() -> void:
	_line(Lang.t("credits.music"), Widgets.INK)
	for a in Credits.MUSIC:
		_gap()
		_line(a.artist, Widgets.HEAD)
		_line(", ".join(a.songs), Widgets.INK)
		list.add_child(WebLine.new(a.licence, a.licence_url))
		for url in a.sources:
			list.add_child(WebLine.new(url.trim_prefix("https://"), url))
	_gap()
	_line(Lang.t("credits.sounds"), Widgets.INK)


func open() -> void:
	scroll.scroll_vertical = 0
	show()
	back.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()
