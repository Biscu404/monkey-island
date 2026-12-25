extends CanvasLayer
## The Esc menu: the island falls into dusk, a small campfire burns low on the left and three driftwood
## planks hang over it. Only on your own screen; the island keeps running. Made when it opens and freed
## when it closes, so a closed menu costs nothing.

signal closed
signal left

const Settings = preload("res://scripts/settings.gd")
const Keys = preload("res://scripts/keys.gd")
const T = preload("res://scripts/tune.gd")
const Lang = preload("res://scripts/lang.gd")
const UiTheme = preload("res://scripts/ui_theme.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Ui = preload("res://scripts/ui_art.gd")
const Pix = preload("res://scripts/pix.gd")
const SettingsWindow = preload("res://scripts/settings_window.gd")
const DRIFT := preload("res://art/ui/drift.png")
const DRIFT_HOT := preload("res://art/ui/drift_hot.png")
const ROPE := preload("res://art/ui/rope.png")
const SPARK := preload("res://art/ui/spark.png")
const FLAMES := preload("res://art/builds/fire_big.png")

const FADE := 0.3
const DUSK := """
shader_type canvas_item;
uniform float fade = 0.0;
uniform vec2 rect = vec2(1280.0, 720.0);
uniform vec2 fire = vec2(120.0, 620.0);
uniform float reach = 260.0;

float bayer(vec2 c) {
	vec2 a = mod(c, 2.0);
	vec2 b = mod(floor(c / 2.0), 2.0);
	return (4.0 * mod(2.0 * a.x + 3.0 * a.y, 4.0) + mod(2.0 * b.x + 3.0 * b.y, 4.0) + 0.5) / 16.0;
}

void fragment() {
	vec2 p = floor(UV * rect / 2.0) * 2.0;
	float d = bayer(p / 2.0);
	float warm = clamp(1.0 - length((p - fire) * vec2(1.0, 1.35)) / reach, 0.0, 1.0);
	warm = floor(warm * 5.0 + d) / 5.0;
	float deep = clamp(1.0 - p.x / rect.x * 1.4, 0.0, 1.0);
	deep = floor(deep * 4.0 + d) / 4.0;
	vec3 night = mix(vec3(0.13, 0.19, 0.42), vec3(0.05, 0.08, 0.22), deep);
	float a = mix(0.48, 0.66, deep);
	COLOR = vec4(mix(night, vec3(1.0, 0.56, 0.18), warm), mix(a, 0.3, warm) * fade);
}
"""

var world           # the island this stands over
var root: Control
var sky: ColorRect
var fire: Control
var page: Control   # title, diary, planks
var window: Control
var planks: Array[Button] = []
var diary := ""
var hosting := false
var t := 0.0
var from_help := false


func _ready() -> void:
	layer = 5
	diary = _diary()
	root = Control.new()
	root.theme = UiTheme.get_theme()
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	sky = ColorRect.new()
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = DUSK
	mat.shader = sh
	sky.material = mat
	root.add_child(sky)
	fire = _layer(_draw_fire)
	page = _layer(_draw_page)
	for entry in [["menu.stay", close], ["menu.settings", open_settings.bind(-1)], ["menu.leave", func(): left.emit()]]:
		var b := Button.new()
		b.custom_minimum_size = Vector2(360, 48)
		b.size = b.custom_minimum_size
		b.set_meta("text", Lang.t(entry[0]))
		b.tooltip_text = ""
		for look in ["normal", "hover", "pressed", "hover_pressed"]:
			b.add_theme_stylebox_override(look, _plank(DRIFT if look == "normal" else DRIFT_HOT))
		b.add_theme_stylebox_override("focus", UiTheme.outline(Ui.GOLD))
		b.pressed.connect(entry[1])
		b.draw.connect(_draw_plank.bind(b))
		b.focus_entered.connect(b.queue_redraw)
		b.focus_exited.connect(b.queue_redraw)
		b.mouse_entered.connect(b.grab_focus)
		page.add_child(b)
		planks.append(b)
	_fit()
	_process(0.0)
	if window == null:
		planks[0].grab_focus()


func _layer(cb: Callable) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(cb)
	root.add_child(c)
	return c


static func _plank(tex: Texture2D) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 48
	sb.texture_margin_right = 48
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return sb


func _draw_plank(b: Button) -> void:
	var lit := b.has_focus() or b.is_hovered()
	Pix.centred(b, Vector2(b.size.x / 2.0, b.size.y / 2.0), b.get_meta("text"), Ui.INK if lit else Ui.LIGHT, not lit)


func _fit() -> void:
	UiScale.fit(self, root, UiScale.factor())
	var mat: ShaderMaterial = sky.material
	mat.set_shader_parameter("rect", root.size)
	mat.set_shader_parameter("fire", _fire_at() - Vector2(0, 30))


func _fire_at() -> Vector2:
	return Vector2(104, root.size.y - 44)


func _calm() -> bool:
	return Settings.get_value("access.calm")


func _process(dt: float) -> void:
	t += dt
	_fit()
	var mat: ShaderMaterial = sky.material
	mat.set_shader_parameter("fade", clampf(t / FADE, 0.0, 1.0))
	mat.set_shader_parameter("reach", 260.0 if _calm() else 260.0 + 10.0 * floorf(2.0 * sin(t * 7.0) * sin(t * 3.1)))
	for i in planks.size():
		var sway := 0.0 if _calm() else roundf(sin(t * 0.9 + i * 0.7)) * 2.0
		planks[i].position = Vector2(44 + sway, 168 + i * 68)
		planks[i].size = planks[i].custom_minimum_size
	fire.queue_redraw()
	page.queue_redraw()
	if world != null and _struck():
		close()


## Has something happened to your survivor that needs your hands?
func _struck() -> bool:
	var me: Dictionary = world.S.players.get(world.my_name, {}) if not world.S.is_empty() else {}
	return not me.is_empty() and (me.hurt > 0.0 or me.down) and not world.starving(me)


func _draw_fire() -> void:
	var at := _fire_at()
	var w := FLAMES.get_width() / 3.0
	var s := Vector2(w, FLAMES.get_height()) * 4.0
	var frame := int(t * (3.0 if _calm() else 8.0)) % 3
	fire.draw_texture_rect_region(FLAMES, Rect2((at - Vector2(s.x / 2.0, s.y)).round(), s), Rect2(w * frame, 0, w, FLAMES.get_height()))
	if _calm():
		return
	for i in 5:
		var k := fmod(t * 0.45 + i * 0.37, 1.0)
		var p := at + Vector2(sin(i * 4.7 + k * 5.0) * (8.0 + 30.0 * k), -s.y * 0.7 - k * 110.0)
		fire.draw_texture_rect(SPARK, Rect2((p / 2.0).round() * 2.0, SPARK.get_size()), false, Color(1, 1, 1, 1.0 - k))


## Lines no wider than `width`, in pixel letters.
static func _lines(text: String, width: float) -> Array:
	var lines := [""]
	for word in text.split(" "):
		var with: String = word if lines[-1] == "" else lines[-1] + " " + word
		if Pix.width(with) <= width or lines[-1] == "":
			lines[-1] = with
		else:
			lines.append(word)
	return lines


func _draw_page() -> void:
	if not page.visible:
		return
	page.draw_set_transform(Vector2(44, 28), 0.0, Vector2(2, 2))
	Pix.draw(page, Vector2.ZERO, Lang.t("menu.title"), Ui.GOLD)
	page.draw_set_transform(Vector2.ZERO)
	var y := 86.0
	for line in _lines(diary, 360):
		Pix.draw(page, Vector2(46, y), line, Ui.LIGHT)
		y += 22.0
	# the ropes come down out of the sky to the top plank, then from plank to plank
	for i in planks.size():
		var b := planks[i]
		var top := 140.0 if i == 0 else planks[i - 1].position.y + 26.0
		for x in [32.0, b.size.x - 34.0]:
			var r := Rect2(b.position.x + x - 4.0, top, 8.0, b.position.y + 24.0 - top)
			page.draw_texture_rect(ROPE, r, true)
	if hosting:
		var hy := planks[-1].position.y + 58.0
		for line in _lines(Lang.t("menu.hosting"), 360):
			Pix.draw(page, Vector2(46, hy), line, Color("ffd9a8"))
			hy += 22.0
	Pix.draw(page, Vector2(190, root.size.y - 34), Lang.t("menu.footer"), Ui.LIGHT)


func open_settings(tab := -1) -> void:
	if window != null:
		return
	page.hide()
	window = SettingsWindow.new()
	window.tab = tab if tab >= 0 else int(Settings.get_value("ui.tab"))
	if world != null:
		window.admin = world.admin_on()
		window.may_admin = world.may_admin()
	window.closed.connect(_close_settings)
	window.dismissed.connect(close)
	root.add_child(window)


func _close_settings() -> void:
	if from_help:
		close()
		return
	window.queue_free()
	window = null
	page.show()
	planks[1].grab_focus()


func close() -> void:
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventMouseButton) or not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey and event.physical_keycode == KEY_ESCAPE and window == null:
		close()
	elif window == null and Keys.of_event(event) == "help":
		open_settings(SettingsWindow.CONTROLS)
		from_help = true
	get_viewport().set_input_as_handled()   # nothing goes on to the island


## One line about how things stand, out of what your own screen already shows.
func _diary() -> String:
	var keys := ["diary.any1", "diary.any2", "diary.any3", "diary.any4"]
	var day := 1
	if world != null and not world.S.is_empty():
		var me: Dictionary = world.S.players.get(world.my_name, {})
		day = int(world.S.time / T.DAY) + 1
		var hour := fmod(world.S.time, T.DAY) / 3600.0
		var mood: Array = []
		if not me.is_empty():
			if me.hp < 50.0:
				mood.append_array(["diary.hurt1", "diary.hurt2"])
			if me.thirst < 30.0:
				mood.append_array(["diary.thirst1", "diary.thirst2"])
			if me.hunger < 30.0:
				mood.append_array(["diary.hunger1", "diary.hunger2"])
			if mood.is_empty():
				for b in world.S.builds:
					if world.fire_lit(b) and me.pos.distance_to(b.pos) < 130.0:
						mood.append_array(["diary.fire1", "diary.fire2", "diary.fire3"])
						break
				if world.map.decor.ground_at(me.pos) == "sand":
					mood.append_array(["diary.beach1", "diary.beach2"])
		var time := "night" if hour < 6.0 or hour >= 20.0 else ("morning" if hour < 11.0 else ("dusk" if hour >= 17.0 else "day"))
		keys = mood if not mood.is_empty() else ["diary.%s1" % time, "diary.%s2" % time, "diary.any1", "diary.any2"]
	return Lang.t("diary.day") % day + " " + Lang.t(keys[randi() % keys.size()])
