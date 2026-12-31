extends Node
## The music of this screen: which song of music_table.gd plays where and when. Songs always play to their end,
## with quiet minutes between them; only a fight, leaving the beach or going to another screen fades one out.
## All of it is decided from what this screen already knows, so the host and the protocol are untouched.

const Table = preload("res://scripts/music_table.gd")
const Sound = preload("res://scripts/sound.gd")
const Settings = preload("res://scripts/settings.gd")
const Night = preload("res://scripts/night.gd")

const QUIET := Vector2(240.0, 480.0)     # between two songs on the island
const ARRIVE := Vector2(20.0, 40.0)      # before the first one, after you wash up
const TITLE_GAP := 5.0                   # before the title song starts over
const RARE := 1.0 / 8.0                  # a night pick that is a rare song
const WORK_AFTER := 20.0                 # steady work before work music is picked
const WORK_HOLD := 6.0                   # a pause this short is still the same work
const FIGHT_HOLD := 10.0                 # nobody has hit for this long: the fight is over
const OFF_BEACH := 8.0                   # this long off the sand fades the beach song
const SILENT_DB := -60.0
const WORK_ACTS := ["gather", "break", "cut", "finish", "add", "dig", "palm", "wreck", "ground"]

var songs: Dictionary = Table.SONGS
var song := ""             # the song playing now, "" in the quiet
var screen := ""           # "title" or "island"
var quiet := 0.0           # seconds until the next song may start
var last := ""             # never twice in a row
var fighting := 0.0
var worked := 0.0
var player: AudioStreamPlayer
var _busy := 0.0
var _off_sand := 0.0
var _sunrise_done := false
var _sunset_done := false
var _dying := false        # the death song is due, or playing
var _seen := {}            # soundscape.gd's counters when last looked at
var _was_back := false
var _fade_in: Tween


func _ready() -> void:
	if AudioServer.get_bus_index("music") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "music")
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	Settings.bus.changed.connect(func(key: String): if key.begins_with("sound."): apply_level())
	apply_level()


func apply_level() -> void:
	var at := AudioServer.get_bus_index("music")
	var level := Sound.channel_level("music")
	AudioServer.set_bus_mute(at, level <= 0.0)
	AudioServer.set_bus_volume_db(at, linear_to_db(maxf(level, 0.001)))


func _process(dt: float) -> void:
	var main := get_parent()
	if main != null and "menu" in main and main.menu != null:
		step(dt, look_around(main.menu, main.world))


## What the music needs to know of this screen. "screen" is "" while neither the title nor your survivor shows
## (the island is loading), and nothing changes then.
func look_around(menu: Control, world: Node) -> Dictionary:
	if world == null:
		_seen.clear()
		_was_back = false
		return {"screen": "title", "kind": menu.kind}
	var back: bool = world.back_as != ""      # the host's survivor died and the island carries on
	if back and not _was_back:
		died()
	_was_back = back
	if back:
		return {"screen": "title", "kind": menu.kind}
	if world.S.is_empty() or not world.S.players.has(world.my_name) or not world.disp.has(world.my_name):
		return {"screen": ""}
	var me: Dictionary = world.S.players[world.my_name]
	var scape = world.sounds.scape
	var here := {"screen": "island", "look": Night.look(world.S),
		"ground": world.map.decor.ground_at(world.disp[world.my_name]),
		"fight": scape.fights > int(_seen.get("fights", scape.fights)),
		"work": me.get("act", "") in WORK_ACTS or scape.works > int(_seen.get("works", scape.works))}
	_seen = {"fights": scape.fights, "works": scape.works}
	return here


## Your survivor died: the death song plays once on the screen that follows.
func died() -> void:
	_dying = true
	_stop(0.5)
	quiet = 0.0


func step(dt: float, here: Dictionary) -> void:
	if here.screen == "":
		return
	if here.screen != screen:
		_come_to(here.screen)
	quiet = maxf(0.0, quiet - dt)
	if screen == "title":
		_title(here)
	else:
		_island(dt, here)


func _come_to(to: String) -> void:
	screen = to
	fighting = 0.0
	worked = 0.0
	_busy = 0.0
	_off_sand = 0.0
	_sunrise_done = false
	_sunset_done = false
	if to == "island":
		_dying = false
		_stop(3.0)
		quiet = randf_range(ARRIVE.x, ARRIVE.y)
	else:
		if not _dying:
			_stop(1.0)
		quiet = 0.0


func _title(here: Dictionary) -> void:
	if _dying:
		if _pool() != "death":
			_start(pick(["death"]), 0.0)
		return
	var want := "title_" + str(here.kind)
	if song != "" and _pool() != want:
		_stop(2.0)          # the picture turned to night
		quiet = 0.0
	if song == "" and quiet <= 0.0:
		_start(pick([want]), 1.0)


func _island(dt: float, here: Dictionary) -> void:
	_busy = WORK_HOLD if here.work else maxf(0.0, _busy - dt)
	worked = worked + dt if _busy > 0.0 else 0.0
	fighting = FIGHT_HOLD if here.fight else maxf(0.0, fighting - dt)
	if here.look != "sunrise":
		_sunrise_done = false
	if here.look != "sunset":
		_sunset_done = false
	if fighting > 0.0:
		if _pool() != "fight":
			_stop(1.0)
			_start(pick(["fight"]), 1.0)
		return
	if _pool() == "fight":
		_stop(6.0)
		quiet = randf_range(QUIET.x, QUIET.y)
	if _pool() == "beach":
		_off_sand = 0.0 if here.ground == "sand" else _off_sand + dt
		if _off_sand >= OFF_BEACH:
			_stop(5.0)
			quiet = randf_range(QUIET.x, QUIET.y)
	if song != "":
		return
	if here.look == "sunrise" and not _sunrise_done:     # its own song, once each sunrise, quiet time or not
		_sunrise_done = true
		_start(pick(["sunrise"]), 2.0)
	elif here.look == "sunset" and not _sunset_done:     # likewise
		_sunset_done = true
		_start(pick(["sunset"]), 2.0)
	elif quiet <= 0.0:
		_off_sand = 0.0
		_start(pick(pools_for(here.look, here.ground, worked >= WORK_AFTER, randf())), 2.0)


## Which pools the next song comes from. `roll` 0..1 decides the rare one.
static func pools_for(look: String, ground: String, working: bool, roll: float) -> Array:
	if working:
		return ["work_forest"] if ground == "forest" else ["work"]
	if look == "night":
		return ["night_rare"] if roll < RARE else ["night"]
	return ["day", "beach"] if ground == "sand" else ["day"]


## One song of `pools` by weight, not the last one if there is another.
func pick(pools: Array) -> String:
	var ids := songs.keys().filter(func(id): return songs[id].pool in pools)
	if ids.size() > 1:
		ids.erase(last)
	var total := 0.0
	for id in ids:
		total += float(songs[id].get("weight", 1))
	var roll := randf() * total
	for id in ids:
		roll -= float(songs[id].get("weight", 1))
		if roll <= 0.0:
			return id
	return ids[-1] if not ids.is_empty() else ""


func _pool() -> String:
	return songs[song].pool if song != "" else ""


func _start(id: String, fade: float) -> void:
	if id == "":
		return
	song = id
	last = id
	player = AudioStreamPlayer.new()
	player.bus = "music"
	player.stream = load(Table.DIR + id + ".ogg")
	player.volume_db = SILENT_DB if fade > 0.0 else float(songs[id].gain)
	player.finished.connect(_ended.bind(player))
	add_child(player)
	player.play()
	if fade > 0.0:
		_fade_in = player.create_tween()
		_fade_in.tween_method(_fader.bind(player, float(songs[id].gain)), 0.0, 1.0, fade)


## Fades by loudness, not by dB, so that it is heard the whole way.
func _fader(k: float, p: AudioStreamPlayer, gain: float) -> void:
	p.volume_db = maxf(SILENT_DB, gain + linear_to_db(maxf(k, 0.001)))


## Lets the song playing now fade away; the next one has its own player, so they can cross.
func _stop(fade: float) -> void:
	if song == "":
		return
	var old := player
	song = ""
	player = null
	if _fade_in != null:
		_fade_in.kill()
	var tween := old.create_tween()
	tween.tween_method(_fader.bind(old, old.volume_db), 1.0, 0.0, fade)
	tween.tween_callback(old.queue_free)


## A song came to its own end.
func _ended(p: AudioStreamPlayer) -> void:
	p.queue_free()
	if p != player:
		return
	var was := _pool()
	song = ""
	player = null
	if was == "death":
		_dying = false
	elif screen == "title":
		quiet = TITLE_GAP
	elif was != "fight":
		quiet = randf_range(QUIET.x, QUIET.y)
