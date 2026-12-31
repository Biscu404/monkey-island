extends Node
## Plays the sounds of sound_table.gd on this screen. The host says who hears a sound (noise.gd), how far off it
## was and from which side; here it gets its loudness, its side and a small change each time, and when it is busy
## the sounds that matter least give way. One background loop plays under it all. The volumes are the player's
## own settings.

const Settings = preload("res://scripts/settings.gd")
const Table = preload("res://scripts/sound_table.gd")

const VOICES := 12         # most one-off sounds at once
const FAR_DB := -18.0      # at the edge of hearing, against one beside you
const PAN := 0.8           # hard to one side
const PITCH := 0.05        # each time differs a little
const DB_UNDER := -1.5
const DB_OVER := 0.5
const FADE_SECS := 2.0     # one background loop into the next
const SILENT_DB := -60.0
const CHANNELS := ["effects", "background", "music"]   # each has a bus and a "sound.<name>" slider

var voices: Array[AudioStreamPlayer] = []
var now_on: Array[Dictionary] = []   # each voice: {prio, far, group} of what it plays
var table: Dictionary = Table.SOUNDS
var groups: Dictionary = Table.GROUPS
var loops: Dictionary = Table.LOOPS
var loop_players: Array[AudioStreamPlayer] = []
var loop_now := 0          # which of the two players holds the wanted loop
var loop_file := ""
var _last := {}            # sound id -> the version played last
var _fade: Tween
var beds := {}            # id -> the player of a bed (Table.BEDS)


## What `q` is told about a sound at `pos` that carries `reach`, or {} if they can't hear it. Rounded, so that it
## gives no exact spot away.
static func event_for(q: Dictionary, pos: Vector2, reach: float) -> Dictionary:
	var d: float = q.pos.distance_to(pos)
	if d > reach:
		return {}
	return {"far": snappedf(d / reach, 0.125), "pan": snappedf(clampf((pos.x - q.pos.x) / maxf(d, 200.0), -1.0, 1.0) * PAN, 0.1)}


## How loud a channel is (0..1): its own slider under the main one, nothing when muted.
static func channel_level(channel: String) -> float:
	if Settings.get_value("sound.mute"):
		return 0.0
	return Settings.get_value("sound.volume") / 100.0 * (Settings.get_value("sound." + channel) / 100.0)


## The loudness of a sound `far` off (0..1), before its own "db" and the small change each time.
static func distance_db(far: float) -> float:
	return FAR_DB * far


func _ready() -> void:
	for channel in CHANNELS:
		_bus(channel, "Master")
	for i in VOICES:
		var bus := "voice%d" % i
		if _bus(bus, "effects"):
			AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), AudioEffectPanner.new())
		voices.append(_player(bus))
		now_on.append({})
	for i in 2:
		var p := _player("background")
		p.volume_db = SILENT_DB
		loop_players.append(p)
	Settings.bus.changed.connect(_on_setting)
	apply_levels()


## Adds the bus if it isn't there yet; true when it was added.
func _bus(bus: String, into: String) -> bool:
	if AudioServer.get_bus_index(bus) >= 0:
		return false
	AudioServer.add_bus()
	var at := AudioServer.bus_count - 1
	AudioServer.set_bus_name(at, bus)
	AudioServer.set_bus_send(at, into)
	return true


func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func _on_setting(key: String) -> void:
	if key.begins_with("sound."):
		apply_levels()


func apply_levels() -> void:
	for channel in CHANNELS:
		var at := AudioServer.get_bus_index(channel)
		var level := channel_level(channel)
		AudioServer.set_bus_mute(at, level <= 0.0)
		AudioServer.set_bus_volume_db(at, linear_to_db(maxf(level, 0.001)))


## The voice for a new sound, or -1 if everything sounding matters more. A full group gives up one of its own;
## otherwise a free voice, or the least important one. Among equals the farthest goes first.
func _voice(prio: int, far: float, group: String) -> int:
	var mates: Array[int] = []
	var free := -1
	for i in voices.size():
		if not voices[i].playing:
			free = i
		elif group != "" and now_on[i].group == group:
			mates.append(i)
	var full: bool = group != "" and mates.size() >= groups.get(group, VOICES)
	if not full and free >= 0:
		return free
	var among: Array = mates if full else range(voices.size())
	var worst: int = among[0]
	for i in among:
		var a: Dictionary = now_on[i]
		var b: Dictionary = now_on[worst]
		if a.prio > b.prio or (a.prio == b.prio and a.far > b.far):
			worst = i
	var w: Dictionary = now_on[worst]
	return worst if prio < w.prio or (prio == w.prio and far <= w.far) else -1


## One of the versions, never the same one twice running.
func _version(id: String) -> String:
	var files: Array = table[id].files
	var i := 0
	if files.size() > 1:
		i = randi() % (files.size() - 1)
		if i >= _last.get(id, -1) and _last.has(id):
			i += 1
	_last[id] = i
	return files[i]


## `far` is 0..1 of the sound's reach, `pan` left to right. `mine`: you made it yourself.
func play(id: String, far := 0.0, pan := 0.0, mine := false) -> void:
	if not table.has(id) or channel_level("effects") <= 0.0:
		return
	var def: Dictionary = table[id]
	var prio: int = mini(def.prio, 2) if mine else def.prio
	var group: String = def.get("group", "")
	var i := _voice(prio, far, group)
	if i < 0:
		return
	apply_levels()
	var v := voices[i]
	now_on[i] = {"prio": prio, "far": far, "group": group}
	v.stream = load(_version(id))
	v.volume_db = def.db + distance_db(far) + randf_range(DB_UNDER, DB_OVER)
	v.pitch_scale = randf_range(1.0 - PITCH, 1.0 + PITCH)
	(AudioServer.get_bus_effect(AudioServer.get_bus_index(v.bus), 0) as AudioEffectPanner).pan = pan
	v.play()


## The player is in `area`: fade to its background loop. Nothing changes while the file stays the same.
func set_area(area: String) -> void:
	var def: Dictionary = loops.get(area, loops.get("", {}))
	var file: String = def.get("file", "")
	if file == loop_file:
		return
	loop_file = file
	var old := loop_players[loop_now]
	loop_now = 1 - loop_now
	var new := loop_players[loop_now]
	if _fade != null:
		_fade.kill()
	new.stop()
	new.volume_db = SILENT_DB
	if file != "":
		new.stream = _looped(load(file))
		new.play()
	_fade = create_tween().set_parallel()
	if file != "":
		_fade.tween_property(new, "volume_db", float(def.get("db", 0.0)), FADE_SECS)
	_fade.tween_property(old, "volume_db", SILENT_DB, FADE_SECS)
	_fade.chain().tween_callback(old.stop)


## A bed that goes on beside the others, `level` 0..1 of its own loudness. It eases there, and stops at nothing.
func bed(id: String, level: float) -> void:
	var p: AudioStreamPlayer = beds.get(id)
	if p == null:
		if level <= 0.0:
			return
		p = _player("background")
		p.stream = _looped(load(Table.BEDS[id].file))
		p.volume_db = SILENT_DB
		beds[id] = p
	var to := SILENT_DB if level <= 0.0 else float(Table.BEDS[id].db) + linear_to_db(clampf(level, 0.01, 1.0))
	p.volume_db = lerpf(p.volume_db, to, 0.35)
	if level > 0.0 and not p.playing:
		p.play(randf() * p.stream.get_length())
	elif level <= 0.0 and p.volume_db < SILENT_DB + 8.0:
		p.stop()


func beds_off() -> void:
	for p in beds.values():
		p.stop()
		p.volume_db = SILENT_DB


## A copy of the stream that starts again at its end.
static func _looped(stream: AudioStream) -> AudioStream:
	var s: AudioStream = stream.duplicate()
	if s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = int(s.get_length() * s.mix_rate)
	else:
		s.set("loop", true)
	return s
