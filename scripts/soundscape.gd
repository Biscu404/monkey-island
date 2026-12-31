extends Node
## Decides what this screen plays besides the axe (noise.sound): the markers and noise marks the host already
## sends, what moves near you, your own hands, and the beds of the place you are in. All of it happens on this
## screen only, from what it is already told, so the host and the protocol are untouched.

const T = preload("res://scripts/tune.gd")
const Sound = preload("res://scripts/sound.gd")
const Table = preload("res://scripts/sound_table.gd")
const Bridge = preload("res://scripts/bridge.gd")
const Night = preload("res://scripts/night.gd")

const STRIDE := 34.0      # units walked for one step
const NEAR := 450.0       # steps and small animals are heard this far
const FIGHT_NEAR := 160.0 # a blow this close counts as your fight
const WORK_NEAR := 120.0  # a chop or strike this close counts as your work

var w                     # world.gd
var fights := 0           # blows struck close to you, for the music (music.gd)
var works := 0            # chops and pick strikes right by you, likewise
var sounds                # sound.gd
var _walked := {}         # name -> [last spot, units since the last step]
var _animals := {}        # id -> [state, seconds until it may sound again]
var _mine := {}           # my own hunger, thirst and things, to hear them change
var _bed_wait := 0.0
var _gull_wait := 2.0


func _me() -> Vector2:
	if w == null or w.S.is_empty() or not w.disp.has(w.my_name):
		return Vector2.INF
	return w.disp[w.my_name]


## Plays `id` at `pos` if you are close enough. `quiet` 0..1 pushes it further off.
func at(id: String, pos: Vector2, mine := false, quiet := 0.0) -> void:
	var me := _me()
	if me == Vector2.INF:
		return
	var ev := Sound.event_for({"pos": me}, pos, Table.SOUNDS[id].range)
	if not ev.is_empty():
		sounds.play(id, clampf(ev.far + quiet, 0.0, 1.0), ev.pan, mine)


## A marker of world.gd (hit, miss, crack ...), once each.
func on_fx(f: Dictionary) -> void:
	var off := _me().distance_to(f.pos)
	if f.kind in ["hit", "heavy", "back", "block", "parry", "guardbreak"] and off < FIGHT_NEAR:
		fights += 1
	elif f.kind in ["chop", "mine"] and off < WORK_NEAR:
		works += 1
	for id in Table.FX.get(f.kind, []):
		at(id, f.pos, _me().distance_to(f.pos) < 40.0)


## A noise mark this screen was told of (noise.gd): a spot, or only a direction and how strong.
func on_mark(ev: Dictionary) -> void:
	var kind: String = ev.k
	# these are also markers, which play them while the spot is on your screen
	if Table.NOISE_AS_FX.has(kind) and (ev.has("at") or ev.get("own", false)):
		return
	for id in Table.NOISE.get(kind, []):
		if ev.get("own", false):
			sounds.play(id, 0.0, 0.0, true)
		elif ev.has("at"):
			at(id, ev.at)
		else:
			var far: float = [0.85, 0.55, 0.25][int(ev.s) - 1]
			sounds.play(id, far, snappedf(cos(ev.d * TAU / 16.0) * Sound.PAN, 0.1))


## A command this screen sends (world.gd): the ones you can hear yourself doing.
func did(cmd: String) -> void:
	if Table.DID.has(cmd):
		sounds.play(Table.DID[cmd], 0.0, 0.0, true)


func _process(dt: float) -> void:
	var me := _me()
	if me == Vector2.INF:
		_walked.clear()
		_animals.clear()
		_mine.clear()
		sounds.beds_off()
		return
	_steps(me)
	_creatures(dt)
	_hands()
	_bed_wait -= dt
	if _bed_wait <= 0.0:
		_bed_wait = 0.4
		_beds(me)
	_gull_wait -= dt
	if _gull_wait <= 0.0:
		_gull_wait = randf_range(2.5, 6.0)
		var wash: Dictionary = w.S.get("wash", {})
		if w.wash_view.gulls >= 0.5 and wash.has("pos"):
			var d: Vector2 = wash.pos - me
			sounds.play("gull", clampf(d.length() / 3000.0, 0.0, 0.9), clampf(d.x / 800.0, -1.0, 1.0) * Sound.PAN)


## The ground under somebody at `pos`: the step it makes.
func step_at(pos: Vector2) -> String:
	if w.map.in_water(pos):
		return "step_water" if w.map.depth(pos) == "wade" else "swim"
	if not w.map.deck.is_empty() and w.map.deck.has(Bridge.cell(pos)):
		return "step_wood"
	match w.map.decor.ground_at(pos):
		"sand": return "step_sand"
		"grass": return "step_grass"
		"forest": return "step_forest"
	return "step_rock"


## You and whoever you can see. Those hidden under the leaves are heard through noise marks alone.
func _steps(me: Vector2) -> void:
	for name in w.S.players:
		if not w.disp.has(name):
			continue
		var pos: Vector2 = w.disp[name]
		var mine: bool = name == w.my_name
		var last: Array = _walked.get(name, [pos, 0.0])
		var moved: float = last[0].distance_to(pos)
		var so_far: float = last[1] + moved
		if moved > 200.0 or (not mine and (pos.distance_to(me) > NEAR or w.map.decor.under_canopy(pos + Vector2(0, -16)))):
			so_far = 0.0
		if so_far >= STRIDE:
			so_far = 0.0
			var p: Dictionary = w.S.players[name]
			if not p.get("down", false) and not p.get("asleep", false):
				var soft: bool = w.crouched_now() if mine else p.get("sneaking", false)
				at(step_at(pos), pos, mine, 0.6 if soft else 0.0)
		_walked[name] = [pos, so_far]


func _creatures(dt: float) -> void:
	var now := {}
	for a in w.seen:
		var was: Array = _animals.get(a.id, [a.st, randf_range(0.0, 1.0)])
		var wait: float = was[1] - dt
		var new: bool = was[0] != a.st
		match a.kind:
			"crab":
				if a.st in ["walk", "flee"] and wait <= 0.0:
					at("crab_scuttle", a.pos)
					wait = 0.7 if a.st == "flee" else 1.6
			"lizard":
				if a.st == "flee" and (new or wait <= 0.0):
					at("lizard_scurry", a.pos)
					wait = 1.2
			"parrot_red", "parrot_blue":
				if a.st == "talk" and new:
					at("parrot_chatter", a.pos)
		now[a.id] = [a.st, wait]
	_animals = now


func _hands() -> void:
	var p: Dictionary = w.S.players.get(w.my_name, {})
	if p.is_empty():
		return
	var things := 0
	for it in p.get("slots", []):
		if it != null:
			things += int(it.get("n", 1))
	var now := {"hunger": p.get("hunger", 0.0), "thirst": p.get("thirst", 0.0), "things": things}
	if not _mine.is_empty():
		if now.hunger > _mine.hunger + 1.0:
			sounds.play("eat", 0.0, 0.0, true)
		elif now.thirst > _mine.thirst + 1.0:
			sounds.play("drink", 0.0, 0.0, true)
		if now.things > _mine.things:
			sounds.play("pickup", 0.0, 0.0, true)
	_mine = now


## The sounds that go on: the sea by how near it is, the air of the place, fires close by.
func _beds(me: Vector2) -> void:
	var dark: bool = Night.is_night(w.S)
	var ground: String = w.map.decor.ground_at(me)
	var sea: float = 1.0
	if w.map.shore != null:
		sea = clampf(1.0 - absf(w.map.shore.coast(me)) / 600.0, 0.0, 1.0)
		if not w.map.in_water(me):
			sea = 0.0
			for r in [60.0, 180.0, 350.0, 550.0]:
				if sea > 0.0:
					break
				for i in 8:
					if w.map.in_water(me + Vector2.from_angle(i * TAU / 8.0) * r):
						sea = 1.0 - r / 700.0
						break
	sounds.bed("waves", sea)
	sounds.bed("wind", 0.6 if ground == "forest" else 1.0)
	sounds.bed("forest", 1.0 if ground == "forest" else 0.0)
	sounds.bed("night", 1.0 if dark else 0.0)
	var river := 0.0
	for r in [20.0, 100.0, 220.0]:
		for i in 8:
			var q: Vector2 = me + Vector2.from_angle(i * TAU / 8.0) * r
			if river <= 0.0 and w.map.in_water(q) and not w.map._is_sea(q):
				river = 1.0 - r / 280.0
	sounds.bed("river", river)
	var camp := 0.0
	for b in w.S.get("builds", []):
		if b.kind == "campfire" and b.done and not b.get("out", true):
			camp = maxf(camp, 1.0 - b.pos.distance_to(me) / 350.0)
	sounds.bed("campfire", camp)
	var grass := 0.0
	for k in w.grass_view:
		if w.grass_view[k] and k is Vector2i:
			grass = maxf(grass, 1.0 - ((Vector2(k) + Vector2(.5, .5)) * T.GRASS_GRID).distance_to(me) / 600.0)
	sounds.bed("grassfire", grass)
