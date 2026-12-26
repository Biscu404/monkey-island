extends Node
## The sound of an axe on a tree, one for each kind. The host says who hears a chop (noise.gd), how far off it
## was and from which side; this screen plays it. Volume and mute are the player's own settings.

const Settings = preload("res://scripts/settings.gd")

const SMALL := preload("res://art/sounds/chop/small.wav")
const MEDIUM := preload("res://art/sounds/chop/medium.wav")
const BIG := preload("res://art/sounds/chop/big.wav")
const FALLEN := preload("res://art/sounds/chop/fallen.wav")
## tree size (T.TREE_SIZES) -> its sound. Palms sound like the tree of their thickness.
const BY_SIZE := {"fallen": FALLEN, "small": SMALL, "medium": MEDIUM, "big": BIG, "thin_palm": SMALL, "thick_palm": MEDIUM}

const VOICES := 6          # most chops sounding at once
const FAR_DB := -18.0      # at the edge of hearing, against one beside you
const PAN := 0.8           # hard to one side
const PITCH := 0.05        # each hit differs a little
const DB_UNDER := -1.5
const DB_OVER := 0.5

var voices: Array[AudioStreamPlayer] = []
var near := []             # each voice: how far off its chop was, 0..1


## What `q` is told about a chop at `pos` that carries `far`, or {} if they can't hear it. Rounded, so that it
## gives no exact spot away.
static func event_for(q: Dictionary, pos: Vector2, far: float) -> Dictionary:
	var d: float = q.pos.distance_to(pos)
	if d > far:
		return {}
	return {"far": snappedf(d / far, 0.125), "pan": snappedf(clampf((pos.x - q.pos.x) / maxf(d, 200.0), -1.0, 1.0) * PAN, 0.1)}


## The loudness of a chop `far` off (0..1) with the slider at `volume` (0..100), before the small change per hit.
static func level_db(far: float, volume: int) -> float:
	return linear_to_db(volume / 100.0) + FAR_DB * far


func _ready() -> void:
	for i in VOICES:
		var bus := "chop%d" % i
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			var at := AudioServer.bus_count - 1
			AudioServer.set_bus_name(at, bus)
			AudioServer.add_bus_effect(at, AudioEffectPanner.new())
		var v := AudioStreamPlayer.new()
		v.bus = bus
		add_child(v)
		voices.append(v)
		near.append(1.0)


## A free voice; when all are busy, the one with the farthest chop, unless this one is farther still (-1).
func _voice(far: float) -> int:
	var worst := 0
	for i in voices.size():
		if not voices[i].playing:
			return i
		if near[i] > near[worst]:
			worst = i
	return worst if far <= near[worst] else -1


func play(size: String, far: float, pan: float) -> void:
	var volume: int = Settings.get_value("sound.volume")
	if Settings.get_value("sound.mute") or volume <= 0 or not BY_SIZE.has(size):
		return
	var i := _voice(far)
	if i < 0:
		return
	var v := voices[i]
	near[i] = far
	v.stream = BY_SIZE[size]
	v.volume_db = level_db(far, volume) + randf_range(DB_UNDER, DB_OVER)
	v.pitch_scale = randf_range(1.0 - PITCH, 1.0 + PITCH)
	(AudioServer.get_bus_effect(AudioServer.get_bus_index(v.bus), 0) as AudioEffectPanner).pan = pan
	v.play()
