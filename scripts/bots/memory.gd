extends RefCounted
## What one bot knows: places (with how old the sight of them is) and a record for every person it has met,
## trust, fear and grudge from -100 to 100. Everything fades with world time. Nothing here is saved or sent.

const T = preload("res://scripts/tune.gd")

var places := {}   # key -> {kind, pos, t, has}: kind water | coconut | berries | wreck | stone | danger
var people := {}   # name -> {trust, fear, grudge, gifts, t, pos, seen, held, down, cs, met}
var grudge_holding := 0.5   # the bot's trait: slows how fast a grudge fades


func see_place(key: String, kind: String, pos: Vector2, has: bool, now: float) -> void:
	places[key] = {"kind": kind, "pos": pos, "t": now, "has": has}


## The places of one kind still worth believing: the freshest, nearest first. `known_full` drops ones seen bare.
func find(kind: String, from: Vector2, now: float, known_full := true) -> Array:
	var out: Array = []
	for key in places:
		var m: Dictionary = places[key]
		if m.kind != kind:
			continue
		var age: float = now - m.t
		if known_full and not m.has and age < 6.0 * 3600.0:   # bare for a while, after that worth another look
			continue
		out.append({"key": key, "pos": m.pos, "d": from.distance_to(m.pos) * (1.0 + 0.3 * age / (T.BOT_PLACE_HALF * 3600.0)), "has": m.has, "age": age})
	out.sort_custom(func(a, b): return a.d < b.d)
	return out


## The record for a person, made on first meeting, faded up to `now`.
func person(nm: String, now: float) -> Dictionary:
	if not people.has(nm):
		people[nm] = {"trust": 0.0, "fear": 0.0, "grudge": 0.0, "gifts": 0.0, "t": now, "pos": Vector2.ZERO,
			"seen": -INF, "held": "", "down": false, "cs": "", "tied": false}
	var r: Dictionary = people[nm]
	var dt: float = now - r.t
	if dt > 0.0:
		r.t = now
		r.trust *= pow(0.5, dt / (T.BOT_TRUST_HALF * 3600.0))
		r.fear *= pow(0.5, dt / (T.BOT_FEAR_HALF * 3600.0))
		r.grudge *= pow(0.5, dt / (T.BOT_GRUDGE_HALF * 3600.0 * (0.5 + 1.5 * grudge_holding)))
		r.gifts *= pow(0.5, dt / (T.BOT_TRUST_HALF * 3600.0))
	return r


func _add(r: Dictionary, key: String, v: float) -> void:
	r[key] = clampf(r[key] + v, -100.0, 100.0)


## Something `who` did to the bot: "hit", "downed", "robbed", "given" or "revived".
func remember(what: String, who: String, now: float, courage: float) -> void:
	var r := person(who, now)
	var scared := 1.4 - courage
	match what:
		"hit":
			_add(r, "trust", T.BOT_HIT_TRUST)
			_add(r, "fear", T.BOT_HIT_FEAR * scared)
			_add(r, "grudge", T.BOT_HIT_GRUDGE * (0.5 + grudge_holding))
		"downed":
			_add(r, "trust", T.BOT_HIT_TRUST * 1.5)
			_add(r, "fear", T.BOT_HIT_FEAR * 2.0 * scared)
			_add(r, "grudge", T.BOT_HIT_GRUDGE * 1.5 * (0.5 + grudge_holding))
		"robbed":
			_add(r, "trust", T.BOT_ROB_TRUST)
			_add(r, "grudge", T.BOT_ROB_GRUDGE * (0.5 + grudge_holding))
		"given":
			_add(r, "trust", T.BOT_GIFT_TRUST / (1.0 + r.gifts))   # repeated gifts count less
			_add(r, "fear", -5.0)
			r.gifts += 1.0
		"revived":
			_add(r, "trust", T.BOT_REVIVE_TRUST)
			_add(r, "grudge", -30.0)
			_add(r, "fear", -20.0)
