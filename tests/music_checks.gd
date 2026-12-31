extends RefCounted
## Music: every song loads and is credited, and each plays only where and when it should. Run by selftest.gd.

const Music = preload("res://scripts/music.gd")
const Table = preload("res://scripts/music_table.gd")
const Settings = preload("res://scripts/settings.gd")


func run(t) -> void:
	for id in Table.SONGS:
		var s: Dictionary = Table.SONGS[id]
		var stream = load(Table.DIR + id + ".ogg")
		t.check(stream is AudioStream and stream.get_length() > 20.0, "%s: its file loads" % id)
		t.check(s.title != "" and s.artist != "" and s.licence != "" and s.link.begins_with("https://"), "%s: is credited" % id)
		t.check(s.gain <= 0.0, "%s: is never turned up" % id)
	var was := Settings.values.duplicate()
	Settings.values.clear()
	var m := Music.new()
	t.root.add_child(m)
	var here := func(over := {}) -> Dictionary:
		var out := {"screen": "island", "look": "day", "ground": "grass", "fight": false, "work": false}
		out.merge(over, true)
		return out
	var pool := func() -> String: return Table.SONGS[m.song].pool if m.song != "" else ""
	var over := func() -> void: m._ended(m.player)
	for kind in ["day", "night", "sunset"]:
		m.step(0.1, {"screen": "title", "kind": kind})
		t.check(pool.call() == "title_" + kind, "the %s title has its own song" % kind)

	t.check(not "beach" in Music.pools_for("day", "grass", false, 0.5), "no beach song off the sand")
	t.check("beach" in Music.pools_for("day", "sand", false, 0.5), "the beach song can come on the sand")
	t.check(Music.pools_for("night", "sand", false, 0.5) == ["night"] and Music.pools_for("night", "grass", false, 0.01) == ["night_rare"],
		"the night has its own songs, the tribal one rarely")
	t.check(Music.pools_for("day", "forest", true, 0.5) == ["work_forest"] and Music.pools_for("day", "grass", true, 0.5) == ["work"],
		"work has its songs, the forest its own")

	m.step(0.1, here.call())
	t.check(m.song == "" and m.quiet > 0.0, "washing up, the title song leaves and it is quiet a while")
	m.step(Music.ARRIVE.y, here.call())
	t.check(pool.call() == "day", "then a day song plays")
	var first: String = m.song
	over.call()
	m.step(Music.QUIET.x - 1.0, here.call())
	t.check(m.song == "", "after a song it stays quiet for minutes")
	m.step(Music.QUIET.y, here.call())
	t.check(m.song != "" and m.song != first, "the next song is another one")

	m.step(0.1, here.call({"fight": true}))
	t.check(pool.call() == "fight", "a blow close by starts the fight song")
	m.step(Music.FIGHT_HOLD + 0.1, here.call())
	t.check(m.song == "" and m.quiet > 0.0, "it fades once nobody hits, into quiet")

	m.step(Music.QUIET.y, here.call({"look": "sunrise"}))
	m.quiet = 100.0
	over.call() if m.song != "" else null
	m._sunrise_done = false
	m.step(0.1, here.call({"look": "sunrise"}))
	t.check(m.song == "sunrise_ukulele", "the ukulele comes at sunrise")
	over.call()
	m.quiet = 0.0
	m.step(0.1, here.call({"look": "sunrise"}))
	t.check(m.song != "sunrise_ukulele", "only once each sunrise")

	m._stop(0.1)
	m.quiet = 100.0
	m.step(0.1, here.call({"look": "sunset"}))
	t.check(m.song == "sunset_enchanted_tiki_86", "the island's sunset has its song")
	over.call()
	m.quiet = 0.0
	m.step(0.1, here.call({"look": "sunset"}))
	t.check(m.song != "sunset_enchanted_tiki_86" and pool.call() != "cave", "once each sunset")

	m._stop(0.1)
	m._start("beach_slow_heat", 0.0)
	m.step(1.0, here.call({"ground": "sand"}))
	m.step(Music.OFF_BEACH + 0.1, here.call({"ground": "forest"}))
	t.check(m.song == "", "leaving the beach fades its song")

	m.quiet = 100.0
	for i in 25:
		m.step(1.0, here.call({"work": true, "ground": "forest"}))
	t.check(m.song == "", "work does not break the quiet time")
	m.quiet = 0.0
	m.step(0.1, here.call({"work": true, "ground": "forest"}))
	t.check(m.song == "work_forest_krakatoa", "steady work in the forest picks its song")

	m.died()
	m.step(0.1, {"screen": "title", "kind": "day"})
	t.check(m.song == "death_die_in_the_forest", "dying plays the death song")
	m.step(30.0, {"screen": "title", "kind": "day"})
	t.check(m.song == "death_die_in_the_forest", "the whole of it")
	over.call()
	m.step(0.1, {"screen": "title", "kind": "day"})
	t.check(pool.call() == "title_day", "then the title song")

	var bus := AudioServer.get_bus_index("music")
	Settings.values["sound.music"] = 0
	m.apply_level()
	t.check(AudioServer.is_bus_mute(bus) and Music.Sound.channel_level("effects") > 0.0, "the music slider changes only music")
	Settings.values.assign(was)
	m.apply_level()
	m.queue_free()
