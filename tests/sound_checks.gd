extends RefCounted
## Sounds: the table is complete, who hears a sound and how, who wins when it is busy, the background loop and
## the volume settings. Run by selftest.gd.

const Sound = preload("res://scripts/sound.gd")
const Table = preload("res://scripts/sound_table.gd")
const Settings = preload("res://scripts/settings.gd")
const T = preload("res://scripts/tune.gd")


func run(t) -> void:
	for id in Table.SOUNDS:
		var def: Dictionary = Table.SOUNDS[id]
		t.check(def.files.size() > 0 and def.files.all(func(f): return load(f) is AudioStream and load(f).get_length() > 0.1),
			"%s: its files load" % id)
		t.check(def.range > 0.0 and def.prio >= 1 and def.prio <= 5, "%s: has a reach and a priority" % id)
		t.check(not def.has("group") or Table.GROUPS.has(def.group), "%s: its group has a cap" % id)
	for size in T.TREE_SIZES:
		t.check(Table.SOUNDS.has(Table.CHOP_BY_SIZE.get(size, "")), "a %s tree has a chop sound" % size)
	var chops := ["fallen", "small", "medium", "big"].map(func(s): return Table.SOUNDS[Table.CHOP_BY_SIZE[s]].files[0])
	t.check(chops.all(func(f): return chops.count(f) == 1), "each tree size picks its own sound")

	var q := {"pos": Vector2.ZERO}
	var reach: float = T.CHOP_NOISE_RANGE
	var right := Sound.event_for(q, Vector2(600, 0), reach)
	var left := Sound.event_for(q, Vector2(-600, 0), reach)
	var own := Sound.event_for(q, Vector2(20, 0), reach)
	t.check(right.pan > 0.3 and left.pan < -0.3 and absf(own.pan) <= 0.1, "a sound comes from its own side, your own from the middle")
	t.check(Sound.distance_db(right.far) < Sound.distance_db(own.far), "a farther sound is quieter")
	t.check(Sound.event_for(q, Vector2(reach + 1.0, 0), reach).is_empty(), "past its reach nothing is heard")

	var was := Settings.values.duplicate()
	Settings.values.clear()
	var s := Sound.new()
	t.root.add_child(s)
	var on := func() -> int: return s.voices.filter(func(v): return v.playing).size()
	Settings.values["sound.mute"] = true
	s.play("chop_small")
	t.check(on.call() == 0, "muted: nothing plays")
	Settings.values["sound.mute"] = false
	Settings.values["sound.effects"] = 0
	s.play("chop_small")
	t.check(on.call() == 0 and Sound.channel_level("background") > 0.0, "effects at 0: no effects, the background stays")
	Settings.values["sound.effects"] = 50
	Settings.values["sound.volume"] = 50
	t.check(is_equal_approx(Sound.channel_level("effects"), 0.25), "a channel's slider sits under the main one")
	for i in Table.GROUPS.chop + 3:
		s.play("chop_big", 0.5)
	t.check(on.call() == Table.GROUPS.chop, "no more than %d chops at once" % Table.GROUPS.chop)

	# a made-up table, to fill every voice: far animals, then things that matter more or less
	var file: String = Table.SOUNDS.chop_small.files[0]
	for v in s.voices:
		v.stop()
	s.table = {}
	for p in [1, 4, 5]:
		s.table["p%d" % p] = {"files": [file], "db": 0.0, "range": 900.0, "prio": p}
	for i in Sound.VOICES:
		s.play("p4", 0.5)
	var held := func(prio: int) -> int: return s.now_on.filter(func(n): return n.get("prio", 0) == prio).size()
	s.play("p5", 0.0)
	t.check(held.call(5) == 0, "when busy, wind does not push out an animal")
	s.play("p4", 0.75)
	t.check(s.now_on.all(func(n): return n.far == 0.5), "when busy, a farther animal does not push out a nearer one")
	s.play("p1", 1.0)
	t.check(held.call(1) == 1 and on.call() == Sound.VOICES, "danger takes a voice from an animal")
	s.play("p4", 0.0, 0.0, true)
	t.check(held.call(2) == 1, "what you do yourself ranks above others")

	s.table.p5.files = [file, Table.SOUNDS.chop_big.files[0], Table.SOUNDS.chop_medium.files[0]]
	var last := ""
	var repeats := 0
	for i in 40:
		var f := s._version("p5")
		repeats += int(f == last)
		last = f
	t.check(repeats == 0, "no version plays twice running")

	s.loops = {"shore": {"file": file}}
	s.set_area("shore")
	var loop := s.loop_players[s.loop_now]
	t.check(loop.playing and loop.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.bus == "background",
		"an area's loop plays, round and round, on the background slider")
	s.set_area("nowhere")
	t.check(s.loop_file == "", "an area without a loop fades to quiet")
	Settings.values = was
	s.queue_free()
