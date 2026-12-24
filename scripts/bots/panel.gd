extends Node2D
## Host only: why the chosen bot does what it does (a panel on the left), and its route drawn on the ground.
## Also draws the small mark beside every bot's name.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Brain = preload("res://scripts/bots/brain.gd")

var bots              # bots.gd
var _layer: CanvasLayer
var _text: Label
var _box: PanelContainer


## A little robot face right of the name, `head` being where the name's baseline is centred.
static func mark(ci: CanvasItem, head: Vector2, name_text: String) -> void:
	var at := head + Vector2(Art.text_width(name_text, 10) / 2.0 + 9.0, -4.0)
	ci.draw_rect(Rect2(at + Vector2(-5, -5), Vector2(10, 9)), Color(0, 0, 0, 0.65))
	ci.draw_rect(Rect2(at + Vector2(-4, -4), Vector2(8, 7)), Color("9fd8ff"))
	ci.draw_rect(Rect2(at + Vector2(-3, -2), Vector2(2, 2)), Color(0.1, 0.15, 0.2))
	ci.draw_rect(Rect2(at + Vector2(1, -2), Vector2(2, 2)), Color(0.1, 0.15, 0.2))
	ci.draw_rect(Rect2(at + Vector2(-1, -7), Vector2(2, 3)), Color("9fd8ff"))


func _ready() -> void:
	z_index = 4
	_layer = CanvasLayer.new()
	add_child(_layer)
	_box = PanelContainer.new()
	_box.position = Vector2(12, 212)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.15, 0.2, 0.88)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(8)
	_box.add_theme_stylebox_override("panel", sb)
	_text = Label.new()
	_text.add_theme_font_size_override("font_size", 13)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(300, 0)
	_box.add_child(_text)
	_layer.add_child(_box)


func _bot():
	return null if bots == null or bots.panel_bot == "" else bots.by_name.get(bots.panel_bot)


func _process(_dt: float) -> void:
	var b = _bot()
	_box.visible = b != null and b.alive
	queue_redraw()
	if not _box.visible:
		return
	var p: Dictionary = b.body()
	var lines: Array = ["%s  (bot)" % b.name, "Goal: %s" % Brain.LABELS[b.goal], "Why: %s" % b.why, "Now: %s" % b.doing]
	lines.append("")
	for s in b.top:
		lines.append("  %.2f  %s" % [s[1], Brain.LABELS[s[0]]])
	lines.append("")
	lines.append("greed %d  courage %d  kindness %d" % [_pc(b.tr.greed), _pc(b.tr.courage), _pc(b.tr.kindness)])
	lines.append("grudges %d  curiosity %d  skill %d" % [_pc(b.tr.grudge), _pc(b.tr.curiosity), _pc(b.tr.skill)])
	lines.append("health %d  food %d  water %d" % [int(p.hp), int(p.hunger), int(p.thirst)])
	var near: Array = b.in_sight.keys().filter(func(nm): return b.mem.people.has(nm))
	if not near.is_empty():
		lines.append("")
		lines.append("Thinks of those nearby (trust / fear / grudge):")
		for nm in near.slice(0, 5):
			var r: Dictionary = b.mem.person(nm, b.w.S.time)
			lines.append("  %s  %d / %d / %d" % [nm, int(r.trust), int(r.fear), int(r.grudge)])
	_text.text = "\n".join(lines)


func _pc(v: float) -> int:
	return int(v * 100.0)


func _draw() -> void:
	var b = _bot()
	if b == null or not b.alive or b.path.is_empty():
		return
	var p: Dictionary = b.body()
	var at: Vector2 = p.pos
	draw_set_transform(at)   # near the origin: far from it the engine's triangulator loses precision
	var prev := Vector2.ZERO
	for i in range(b.path_i, b.path.size()):
		var q: Vector2 = b.path[i] - at
		draw_line(prev, q, Color(1.0, 0.82, 0.3, 0.8), 3.0)
		draw_circle(q, 3.0, Color(1.0, 0.82, 0.3, 0.9))
		prev = q
