extends RefCounted
## Deciding what to do. Every goal is scored 0..1 by multiplying its considerations; the goal being done gets a
## small bonus; one of those within a few percent of the best is chosen at random. The words in `why` are what
## the reason panel shows.

const T = preload("res://scripts/tune.gd")
const Traps = preload("res://scripts/traps.gd")

const GOALS := ["drink", "eat", "find_food", "crack", "explore", "rest", "flee", "fight", "take_food", "help"]
const LABELS := {"drink": "Drink", "eat": "Eat", "find_food": "Find food", "crack": "Crack a coconut",
	"explore": "Explore", "rest": "Rest", "flee": "Flee", "fight": "Fight back", "take_food": "Take food",
	"help": "Help a friend", "": "Nothing"}
const DANGER := ["flee", "fight"]


## The six traits from a seed, each 0..1.
static func traits(seed_: int) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = seed_
	var out := {}
	for k in ["greed", "courage", "kindness", "grudge", "curiosity", "skill"]:
		out[k] = r.randf()
	return out


## How badly something is wanted as a bar empties: nothing above 75, everything below about 20.
static func want(bar: float) -> float:
	return smoothstep(0.0, 1.0, clampf((75.0 - bar) / 55.0, 0.0, 1.0))


static func near_factor(d: float, half := T.BOT_DISTANCE) -> float:
	return 1.0 / (1.0 + d / half)


## The one who is a danger now: the last to hurt us, or somebody feared, in sight. {name, level} or {}.
static func threat(b, p: Dictionary) -> Dictionary:
	var best := {}
	var bl := 0.0
	for nm in b.mem.people:
		var r: Dictionary = b.mem.person(nm, b.w.S.time)
		var q: Dictionary = b.w.S.players.get(nm, {})
		if q.is_empty() or q.down or not b.in_sight.has(nm) or Traps.tied(q):
			continue
		var d: float = p.pos.distance_to(r.pos)
		if d > 320.0:
			continue
		var level: float = clampf(r.fear / 60.0, 0.0, 1.0) * 0.7
		if nm == b.hit_by and b.mgr.now - b.hit_at < 12.0:
			level = 1.0
		elif r.held != "" and T.WEAPONS.has(r.held) and r.trust < -20.0 and d < 150.0:
			level = maxf(level, 0.6)
		level *= 1.0 - 0.4 * d / 320.0
		if level > bl:
			bl = level
			best = {"name": nm, "level": level}
	return best


## Fills b.scores, b.goal, b.target and b.why. Reads only what this bot has: its own body, what it has seen, heard
## and remembers.
static func decide(b, p: Dictionary) -> void:
	var w = b.w
	var tr: Dictionary = b.tr
	var now: float = w.S.time
	var hunger := want(p.hunger)
	var thirst := want(p.thirst)
	var scores := {}
	var why := {}
	var target := {}

	var food: int = b.slot_with(p, "food")
	var drink: int = b.slot_with(p, "drink")
	var coconut: int = b.slot_with(p, "coconut")
	var stone: int = b.slot_with(p, "stone")
	var blocked := func(goal: String) -> bool: return b.blocked_until.get(goal, 0.0) > b.mgr.now
	var half: float = T.BOT_WIDE_DISTANCE if b.mgr.wide() else T.BOT_DISTANCE

	# drink
	if drink >= 0:
		scores.drink = thirst
		why.drink = "thirsty (%d) and carrying something to drink" % int(p.thirst)
	else:
		var places: Array = b.mem.find("water", p.pos, now)
		places = places.filter(func(m): return not b.is_blocked(m.key))
		if not places.is_empty():
			scores.drink = thirst * near_factor(places[0].d, half)
			target.drink = places[0]
			why.drink = "thirsty (%d) and knows water %d away" % [int(p.thirst), int(p.pos.distance_to(places[0].pos))]

	# eat
	if food >= 0 and p.hunger < 80.0:
		scores.eat = maxf(0.05, hunger)
		why.eat = "hungry (%d) and carrying food" % int(p.hunger)

	# crack a coconut
	var down: bool = b.coconut_down()   # ours already lies on the ground: it still wants the stone
	if (coconut >= 0 or down) and p.hunger < 75.0:
		var stones: Array = b.mem.find("stone", p.pos, now)
		if stone >= 0 or not stones.is_empty():
			scores.crack = clampf(hunger * 0.95 + 0.04, 0.0, 1.0) * (1.0 if stone >= 0 else near_factor(stones[0].d))
			why.crack = "has a coconut and %s" % ("a stone" if stone >= 0 else "knows where a stone lies")

	# find food
	if food < 0 and not (down and stone >= 0) and (coconut < 0 or stone < 0 and b.mem.find("stone", p.pos, now).is_empty()):
		var sources: Array = []
		for f in b.food_seen:
			if f.type != "coconut" or coconut < 0:
				sources.append({"kind": "item", "pos": f.pos, "point": f.point, "d": p.pos.distance_to(f.pos), "key": "item:%d" % int(f.point.id)})
		for kind in ["coconut", "berries", "wreck"]:
			if kind == "coconut" and coconut >= 0:
				continue
			for m in b.mem.find(kind, p.pos, now):
				m["kind"] = kind
				sources.append(m)
		sources = sources.filter(func(m): return not b.is_blocked(m.key))
		if not sources.is_empty():
			sources.sort_custom(func(x, y): return x.d < y.d)
			scores.find_food = hunger * near_factor(sources[0].d, half)
			target.find_food = sources[0]
			why.find_food = "hungry (%d), nothing to eat, knows %s %d away" % [int(p.hunger),
				{"item": "of food on the ground", "coconut": "a coconut palm", "berries": "berries", "wreck": "the wreck"}[sources[0].kind], int(p.pos.distance_to(sources[0].pos))]

	# explore: curiosity, and a need with nowhere known to meet it
	var lost := 0.0
	if thirst > 0.3 and not scores.has("drink") and b.mem.find("water", p.pos, now, false).is_empty():   # known but dry: nothing to look for
		lost = thirst
	if hunger > 0.3 and not scores.has("eat") and not scores.has("find_food") and not scores.has("crack"):
		lost = maxf(lost, hunger)
	scores.explore = maxf(0.10 + 0.2 * tr.curiosity, lost * 0.85)
	why.explore = "needs something it has not found yet" if lost > 0.0 else "curious (%d%%)" % int(tr.curiosity * 100)

	# rest
	if p.hp < 70.0 and p.hunger > T.REGEN_ABOVE and p.thirst > T.REGEN_ABOVE:
		scores.rest = (1.0 - p.hp / 100.0) * 0.9
		why.rest = "hurt (%d) and fed, so it heals standing still" % int(p.hp)
	else:
		scores.rest = 0.08 * (1.0 - tr.curiosity)
		why.rest = "nothing pressing"

	# danger
	var th := threat(b, p)
	if not th.is_empty():
		var level: float = th.level
		var weak: float = 1.0 - p.hp / 100.0
		scores.flee = clampf(level * (1.0 - 0.8 * tr.courage) * (1.0 + weak), 0.0, 1.0)
		scores.fight = clampf(level * (0.2 + 0.8 * tr.courage) * (1.0 - 0.7 * weak), 0.0, 1.0)
		target.flee = {"name": th.name}
		target.fight = {"name": th.name}
		why.flee = "%s is a danger and it is not brave (%d%%)" % [th.name, int(tr.courage * 100)]
		why.fight = "%s is a danger and it is brave (%d%%)" % [th.name, int(tr.courage * 100)]
	else:   # an old grudge against somebody close by
		for nm in b.in_sight:
			var r: Dictionary = b.mem.person(nm, now)
			var q: Dictionary = w.S.players.get(nm, {})
			if r.grudge > 40.0 and not q.is_empty() and not q.down and p.pos.distance_to(r.pos) < 200.0:
				var s: float = (r.grudge / 100.0) * tr.courage * tr.grudge
				if s > scores.get("fight", 0.0):
					scores.fight = s
					target.fight = {"name": nm}
					why.fight = "holds a grudge against %s (%d)" % [nm, int(r.grudge)]

	# take food from somebody: only when very hungry and greedy
	if food < 0 and hunger > 0.55 and tr.greed > 0.55 and not blocked.call("take_food"):
		for nm in b.in_sight:
			var r: Dictionary = b.mem.person(nm, now)
			var q: Dictionary = w.S.players.get(nm, {})
			if q.is_empty() or r.trust > 30.0:
				continue
			var has_food: bool = r.held != "" and (T.ITEMS[r.held].food > 0.0)
			if not (has_food or r.down or r.tied):
				continue
			var s: float = hunger * tr.greed * (1.0 - 0.6 * tr.kindness) * (1.0 - clampf(r.fear / 80.0, 0.0, 1.0)) * near_factor(p.pos.distance_to(r.pos))
			if s > scores.get("take_food", 0.0):
				scores.take_food = s
				target.take_food = {"name": nm}
				why.take_food = "very hungry and greedy, and sees %s %s" % [nm, "lying down" if r.down or r.tied else "holding food"]

	# help a downed friend
	for nm in b.in_sight:
		var r: Dictionary = b.mem.person(nm, now)
		var q: Dictionary = w.S.players.get(nm, {})
		if q.is_empty() or not q.down or r.grudge > 25.0 or (r.trust < 5.0 and tr.kindness < 0.6) or blocked.call("help"):
			continue
		var s: float = clampf(tr.kindness * (0.8 + r.trust / 100.0), 0.0, 1.0) * near_factor(p.pos.distance_to(r.pos))
		if s > scores.get("help", 0.0):
			scores.help = s
			target.help = {"name": nm}
			why.help = "%s is down and it is kind (%d%%)" % [nm, int(tr.kindness * 100)]

	for g in scores.keys():
		if blocked.call(g):
			scores.erase(g)

	_choose(b, p, scores, why, target)


static func _choose(b, p: Dictionary, scores: Dictionary, why: Dictionary, target: Dictionary) -> void:
	if scores.is_empty():
		b.set_goal("rest", {}, "nothing it can do", [])
		return
	var ranked: Array = []
	for g in scores:
		var v: float = scores[g] + (T.BOT_GOAL_BONUS if g == b.goal and scores[g] > 0.0 else 0.0)
		ranked.append([g, v])
	ranked.sort_custom(func(x, y): return x[1] > y[1])
	var best: float = ranked[0][1]
	var close: Array = ranked.filter(func(x): return x[1] >= best * (1.0 - T.BOT_NEAR_BEST))
	var pick: Array = close[b.rng.randi_range(0, close.size() - 1)]
	# a fumbled choice: an unskilled one sometimes takes the second best, never when in danger
	if ranked.size() > 1 and not (pick[0] in DANGER) and b.rng.randf() < T.BOT_MISTAKE * (1.0 - b.tr.skill) * 0.3:
		pick = ranked[1]
	var goal: String = pick[0]
	var t: Dictionary = target.get(goal, {})
	b.set_goal(goal, t, why.get(goal, ""), ranked.slice(0, 3))
