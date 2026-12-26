extends RefCounted
## Axe sounds: each tree size picks its own, who hears a chop and how, and the two settings. Run by selftest.gd.

const Chop = preload("res://scripts/chop_sound.gd")
const Settings = preload("res://scripts/settings.gd")
const T = preload("res://scripts/tune.gd")


func run(t) -> void:
	for size in T.TREE_SIZES:
		t.check(Chop.BY_SIZE.has(size), "a %s tree has a chop sound" % size)
	t.check([Chop.BY_SIZE.fallen, Chop.BY_SIZE.small, Chop.BY_SIZE.medium, Chop.BY_SIZE.big].all(func(s): return s != null and s.get_length() > 0.1),
		"the four chop sounds load")
	t.check(Chop.BY_SIZE.small != Chop.BY_SIZE.medium and Chop.BY_SIZE.medium != Chop.BY_SIZE.big
		and Chop.BY_SIZE.big != Chop.BY_SIZE.fallen and Chop.BY_SIZE.fallen != Chop.BY_SIZE.small, "each tree size picks its own sound")
	var q := {"pos": Vector2.ZERO}
	var far: float = T.CHOP_NOISE_RANGE
	var right := Chop.event_for(q, Vector2(600, 0), far)
	var left := Chop.event_for(q, Vector2(-600, 0), far)
	var own := Chop.event_for(q, Vector2(20, 0), far)
	t.check(right.pan > 0.3 and left.pan < -0.3 and absf(own.pan) <= 0.1, "a chop comes from its own side, your own from the middle")
	t.check(Chop.level_db(right.far, 80) < Chop.level_db(own.far, 80), "a farther chop is quieter")
	t.check(Chop.event_for(q, Vector2(far + 1.0, 0), far).is_empty(), "past the range of the chop mark nothing is heard")
	var chop := Chop.new()
	t.root.add_child(chop)
	var was := Settings.values.duplicate()
	Settings.values["sound.mute"] = true
	chop.play("small", 0.0, 0.0)
	t.check(not chop.voices.any(func(v): return v.playing), "muted: nothing plays")
	Settings.values["sound.mute"] = false
	for i in Chop.VOICES + 3:
		chop.play("big", 0.5, 0.0)
	t.check(chop.voices.size() == Chop.VOICES, "no more than %d chops at once" % Chop.VOICES)
	Settings.values = was
	chop.queue_free()
