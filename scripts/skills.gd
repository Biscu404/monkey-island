extends RefCounted
## The seven skills and the Survival level: names and texts, the XP maths, one small function per effect, and the one place XP is given.
## Numbers are in tune.gd. The server decides everything here; clients only show it.
##
## Fighting is one skill with two XP bars, "melee" and "ranged". There is no third number:
## the Fighting level is the higher of the two. To go back to one bar, change BARS and fight_level().

const T = preload("res://scripts/tune.gd")
const Craft = preload("res://scripts/craft.gd")
const Traps = preload("res://scripts/traps.gd")

const ORDER := ["foraging", "fishing", "building", "crafting", "fighting", "defence", "sneaking"]
const BARS := {"fighting": ["melee", "ranged"]}   # skills whose XP is kept in more than one bar
const BAR_NAMES := {"melee": "Melee", "ranged": "Ranged", "survival": "Survival level"}
# acts that the Survival level's faster hands shorten (felling is in felling.gd)
const HAND_ACTS := ["gather", "palm", "berries", "ground", "fish", "cook", "add", "pile_put", "pile_take"]
const OLD_SKILLS := ["gathering", "scavenging", "hunting", "fighting", "medicine", "sneaking", "endurance"]
# what a level made better, for the one line said on reaching it
const GAINS := {
	"foraging": "quicker picking, fresher fruit, more luck",
	"fishing": "quicker casts, better odds, fresher fish",
	"building": "quicker felling and breaking, sturdier builds",
	"crafting": "longer-lasting tools and torches, more spare parts",
	"melee": "harder hits, quicker recovery, cheaper swings",
	"ranged": "harder hits, quicker wind-up",
	"defence": "a wider, quicker, cheaper shield",
	"sneaking": "faster sneaking, harder to see, quicker taking",
}

const SKILLS := {
	"foraging": {"name": "Foraging", "color": Color("8c9a55"), "blurb": "Materials, fruit and the wreck."},
	"fishing": {"name": "Fishing", "color": Color("6f97ab"), "blurb": "Casting at the fishing spots."},
	"building": {"name": "Building", "color": Color("b08a5c"), "blurb": "Trees, builds, and breaking them."},
	"crafting": {"name": "Crafting", "color": Color("a88a62"), "blurb": "Things made on the ground or at the table."},
	"fighting": {"name": "Fighting", "color": Color("a85f52"), "blurb": "Strikes, throws and shots."},
	"defence": {"name": "Defence", "color": Color("7b8794"), "blurb": "Blocks and parries."},
	"sneaking": {"name": "Sneaking", "color": Color("77708f"), "blurb": "Crouch with Ctrl: quiet steps, and hidden under leaves."},
}


# --- Levels ----------------------------------------------------------------------

## XP needed to go from `level` to `level + 1`.
static func xp_to_next(level: int) -> int:
	return T.XP_BASE + T.XP_STEP * level


## Total XP needed to reach `level` from 0.
static func xp_for_level(level: int) -> int:
	var total := 0
	for l in clampi(level, 0, T.SKILL_MAX):
		total += xp_to_next(l)
	return total


static func level_of(xp: int) -> int:
	var lv := 0
	while lv < T.SKILL_MAX and xp >= xp_for_level(lv + 1):
		lv += 1
	return lv


## The highest level a bar can reach.
static func bar_max(bar: String) -> int:
	return T.COMBAT_BAR_MAX if bar in BARS.fighting else T.SKILL_MAX


static func bar_level(xp: Dictionary, bar: String) -> int:
	return mini(level_of(int(xp.get(bar, 0))), bar_max(bar))


## The level of a skill, or of one of the two fighting bars.
static func skill_level(xp: Dictionary, id: String) -> int:
	if not BARS.has(id):
		return bar_level(xp, id)
	var best := 0
	for bar in BARS[id]:
		best = maxi(best, bar_level(xp, bar))
	return best


static func skill_of(bar: String) -> String:
	return "fighting" if bar in BARS.fighting else bar


# --- Survival level (the code calls it "survivor" in places: p.sxp) --------------------------------------------------------------

static func survivor_xp_for(level: int) -> int:
	var total := 0
	for l in clampi(level, 0, T.SURVIVOR_MAX):
		total += T.SURVIVOR_XP_BASE + T.SURVIVOR_XP_STEP * l
	return total


static func survivor_level(sxp: int) -> int:
	var lv := 0
	while lv < T.SURVIVOR_MAX and sxp >= survivor_xp_for(lv + 1):
		lv += 1
	return lv


## Action points a refill gives at this Survival level.
static func refill(level: int) -> int:
	return T.AP_REFILL + T.SURVIVOR_REFILL_AT.filter(func(at): return level >= at).size()


## The line naming the next big reward, or "" when there is none left.
static func next_reward(level: int) -> String:
	for at in T.SURVIVOR_REFILL_AT:
		if at > level:
			return "At level %d refills give %d." % [at, refill(at)]
	return ""


# --- Effects: `lv` is the level of the skill named in each block --------------------

static func _f(lv: int) -> float:
	return float(clampi(lv, 0, T.SKILL_MAX)) / T.SKILL_MAX


# foraging
static func pick_time(base: float, lv: int) -> float:
	return base * (1.0 - T.FORAGE_TIME_CUT * _f(lv))

static func fruit_keep(lv: int) -> float:
	return 1.0 + T.FORAGE_KEEP * _f(lv)

static func luck(lv: int) -> float:
	return T.FORAGE_LUCK * _f(lv)

# fishing
static func cast_time(base: float, lv: int) -> float:
	return base * (1.0 - T.FISH_TIME_CUT * _f(lv))

static func catch_chance(base: float, lv: int) -> float:
	return minf(1.0, base + T.FISH_CHANCE_ADD * _f(lv))

static func fish_keep(lv: int) -> float:
	return 1.0 + T.FISH_KEEP * _f(lv)

# building
## Trees are cut by swings, so "40% less time" is each swing cutting that much more.
static func cut_mult(lv: int) -> float:
	return 1.0 / (1.0 - T.FELL_TIME_CUT * _f(lv))

## `breaker` is the level of who breaks, `builder` of who placed it (0 for your own).
static func break_time(base: float, breaker: int, builder: int) -> float:
	return base * (1.0 - T.BREAK_TIME_CUT * _f(breaker)) * (1.0 + T.BUILD_STURDY * _f(builder))

# crafting
static func tool_uses(base: int, lv: int) -> int:
	return int(round(base * (1.0 + T.CRAFT_USES * _f(lv))))

static func part_saved_chance(lv: int) -> float:
	return T.CRAFT_SAVE_PART * _f(lv)

static func torch_secs(base: float, lv: int) -> float:
	return base * (1.0 + T.CRAFT_TORCH * _f(lv))

# fighting: `lv` is the melee level for a strike, the ranged level for a throw or a shot
## The roll, moved part of the way to the highest number of that hit. Never above it.
static func roll_up(rolled: float, highest: float, lv: int) -> float:
	return rolled + (highest - rolled) * T.FIGHT_ROLL_UP * _f(lv)

static func recover_time(base: float, melee: int) -> float:
	return base * (1.0 - T.FIGHT_RECOVER_CUT * _f(melee))

static func windup_time(base: float, ranged: int) -> float:
	return base * (1.0 - T.FIGHT_WINDUP_CUT * _f(ranged))

## Strikes, heavy hits, throws and shots. `lv` is the Fighting level (the higher bar).
static func strike_cost(base: float, lv: int) -> float:
	return base * (1.0 - T.FIGHT_STAM_CUT * _f(lv))

## How long a strike is held before it charges into a heavy. `lv` is the Fighting level.
static func heavy_hold(lv: int) -> float:
	if lv >= T.COMBAT_BAR_MAX:
		return T.HEAVY_HOLD_MASTER
	return lerpf(T.HEAVY_HOLD, T.HEAVY_HOLD_SKILLED, float(maxi(lv, 0)) / (T.COMBAT_BAR_MAX - 1))

# defence
static func guard_arc(base: float, lv: int) -> float:
	return base + T.DEF_ARC_ADD * _f(lv)

static func guard_relower(base: float, lv: int) -> float:
	return maxf(0.0, base - T.DEF_RELOWER_CUT * _f(lv))

static func guard_turn(base: float, lv: int) -> float:
	return base * (1.0 + T.DEF_TURN * _f(lv))

static func block_cost(base: float, lv: int) -> float:
	return base * (1.0 - T.DEF_COST_CUT * _f(lv))

# sneaking
static func sneak_mult(lv: int) -> float:
	return T.CROUCH_MULT + T.SNEAK_SPEED_ADD * _f(lv)

static func seen_distance(lv: int) -> float:
	return T.SNEAK_SEEN * (1.0 - T.SNEAK_SEEN_CUT * _f(lv))

static func steal_time(base: float, lv: int) -> float:
	return base * (1.0 - T.SNEAK_TAKE_CUT * _f(lv))

# the Survival level (`lv` 0..SURVIVOR_MAX). A new small bonus is one line here plus one in bonuses()
static func _s(lv: int) -> float:
	return float(clampi(lv, 0, T.SURVIVOR_MAX)) / T.SURVIVOR_MAX

static func need_mult(lv: int) -> float:
	return 1.0 - T.SURV_NEED_CUT * _s(lv)

static func regen_mult(lv: int) -> float:
	return 1.0 + T.SURV_REGEN * _s(lv)

static func fuel_mult(lv: int) -> float:
	return 1.0 + T.SURV_FUEL * _s(lv)

static func stam_max(lv: int) -> float:
	return T.STAM_MAX * (1.0 + T.SURV_STAM * _s(lv))

static func walk_mult(lv: int) -> float:
	return 1.0 + T.SURV_WALK * _s(lv)

## Time of work done by hand, as a share of the usual.
static func hands_mult(lv: int) -> float:
	return 1.0 - T.SURV_HANDS * _s(lv)


## For the K book: every bonus of the Survival level, at level `lv`.
static func bonuses(lv: int) -> Array:
	return [["Hunger, thirst", _cut(1.0 - need_mult(lv))], ["Health returns", _add(regen_mult(lv) - 1.0)],
		["Fuel lasts", _add(fuel_mult(lv) - 1.0)], ["Stamina", "%d" % roundi(stam_max(lv))],
		["Walking", _fine("+", walk_mult(lv) - 1.0)], ["Hand work", _fine("-", 1.0 - hands_mult(lv))]]


# --- XP --------------------------------------------------------------------------

## How much of `amount` may still come from this other survivor today, and counts it.
## `given` is saved with the island: {"day": n, "n": {receiver: {other: {skill: xp}}}}.
static func allow(given: Dictionary, day: int, who: String, other: String, skill: String, amount: int) -> int:
	if given.get("day", -1) != day:
		given["day"] = day
		given["n"] = {}
	var mine: Dictionary = given.n.get_or_add(who, {})
	var theirs: Dictionary = mine.get_or_add(other, {})
	var add := clampi(T.XP_FROM_ONE - int(theirs.get(skill, 0)), 0, amount)
	theirs[skill] = int(theirs.get(skill, 0)) + add
	return add


## Add XP to one bar. Returns [level before, level after]. A full bar takes no more.
static func add_to_bar(xp: Dictionary, bar: String, amount: int) -> Array:
	var cur := int(xp.get(bar, 0))
	var most := xp_for_level(bar_max(bar))
	var now := mini(cur + amount, maxi(cur, most))
	xp[bar] = now
	return [mini(level_of(cur), bar_max(bar)), mini(level_of(now), bar_max(bar))]


## Once for a save from before the eight skills: Fishing stays, and counts as survivor XP too.
static func convert_old(xp: Dictionary) -> int:
	for id in OLD_SKILLS:
		xp.erase(id)
	return int(xp.get("fishing", 0))


## The share a new survivor keeps after one with this much Survival XP (T.KEEP_XP_AT).
static func keep_share(sxp: int) -> float:
	var lv := survivor_level(sxp)
	var at := float(lv)
	if lv < T.SURVIVOR_MAX:
		at += float(sxp - survivor_xp_for(lv)) / (survivor_xp_for(lv + 1) - survivor_xp_for(lv))
	var from: Array = T.KEEP_XP_AT[0]
	for to in T.KEEP_XP_AT:
		if at <= to[0]:
			return to[1] if to[0] == from[0] else lerpf(from[1], to[1], (at - from[0]) / (to[0] - from[0]))
		from = to
	return from[1]


## What is left of one bar or of the Survival XP at that share.
static func kept(v: int, share: float) -> int:
	return int(float(v) * share + 0.001)


static func real_day() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)


static func title(bar: String) -> String:
	return BAR_NAMES[bar] if BAR_NAMES.has(bar) else SKILLS[bar].name


## The one place XP is given. Call it only when an action really finished. `bar` is a skill id,
## "melee" / "ranged", or "survival" for what goes straight to the Survival level. `other` names the survivor
## it came from, for the daily limit. `full` skips the variety rule (a new item). `w` is the World.
static func earn(w, p: Dictionary, bar: String, amount: int, other := "", full := false) -> void:
	if p.is_empty() or p.get("dummy", false):
		return
	if other != "":
		if w.S.players.get(other, {}).get("dummy", false):
			return
		amount = allow(w.given, real_day(), p.name, other, skill_of(bar), amount)
	if amount <= 0:
		return
	if bar != "survival":
		if not p.has("xp"):
			p["xp"] = {}
		if not full:
			amount = _lesson(w, p, bar, amount)
		var lv := add_to_bar(p.xp, bar, amount)
		if lv[1] > lv[0]:
			w._tell(p, "%s %d: %s." % [title(bar), lv[1], GAINS[bar]])
	p["sxp"] = int(p.get("sxp", 0)) + amount
	pay(w, p)


# --- XP variety: saved per player, so dying does not reset it ----------------------

static func variety_of(w, nm: String) -> Dictionary:
	var v: Dictionary = w.variety.get_or_add(nm, {"day": -1, "n": {}, "carry": {}, "bonus": "", "left": 0.0})
	v.get_or_add("gained", {})   # levels gained today in each bar, with the fraction
	v.get_or_add("told", {})
	if v.day != real_day():
		v.day = real_day()
		v.n = {}
		v.gained = {}
		v.told = {}
	return v


## The share of XP a bar gives, after `gained` levels in it today. Always full below XP_DAY_FREE_LEVEL.
static func day_share(gained: float, level: int) -> float:
	if level < T.XP_DAY_FREE_LEVEL:
		return 1.0
	return 1.0 - (1.0 - T.XP_DAY_LOW) * clampf((gained - T.XP_DAY_LEVELS) / (T.XP_DAY_LOW_AT - T.XP_DAY_LEVELS), 0.0, 1.0)


static func percent(share: float) -> int:
	return 100 if share > 0.99999 else mini(99, roundi(share * 100))


## A bar's level with the part of the next one. Past its highest level, each last level's cost counts as one more.
static func _level_with_part(bar: String, xp: int) -> float:
	var top := bar_max(bar)
	if xp >= xp_for_level(top):
		return top + float(xp - xp_for_level(top)) / xp_to_next(top - 1)
	var lv := level_of(xp)
	return lv + float(xp - xp_for_level(lv)) / xp_to_next(lv)


## `amount` for an XP bar after the bonus and today's drop. Counts the levels it makes, and records it.
static func _lesson(w, p: Dictionary, bar: String, amount: int) -> int:
	var v := variety_of(w, p.name)
	var had := int(p.xp.get(bar, 0))
	var count := float(v.gained.get(bar, 0.0))
	var share := day_share(count, bar_level(p.xp, bar))   # from before this gain, for all of it
	var r := vary(v, skill_of(bar), bar, amount, share)
	var got: int = r[0]
	var free := float(T.XP_DAY_FREE_LEVEL)
	count += maxf(0.0, _level_with_part(bar, had + got) - free) - maxf(0.0, _level_with_part(bar, had) - free)
	v.gained[bar] = count
	var level := mini(level_of(had + got), bar_max(bar))
	if not v.told.has(bar) and percent(day_share(count, level)) < 100:
		v.told[bar] = true
		w._tell(p, "You've learned a lot of %s today. It gives less XP until tomorrow." % title(bar))
	if w.xp_log != null and not p.get("bot", false):
		w.xp_log.add(p.name, bar, r[1], got, percent(share), count, level, Time.get_unix_time_from_system())
	_show_variety(w, p)
	return got


## What `amount` of XP in `skill` is worth today at `share`: [XP given, XP without the drop]. Also moves the
## +30% bonus on every XP_BONUS_EVERY of a skill. `bar` keeps the fractions.
static func vary(v: Dictionary, skill: String, bar: String, amount: int, share: float) -> Array:
	var before := int(v.n.get(skill, 0))
	var after := before + amount
	v.n[skill] = after
	var boosted := clampi(T.XP_BONUS_EVERY - before, 0, amount) if v.bonus == skill else 0
	var plain: float = amount + boosted * T.XP_BONUS
	var worth: float = plain * share + float(v.carry.get(bar, 0.0))
	var out := int(worth + 0.0001)
	v.carry[bar] = maxf(0.0, worth - out)
	if v.bonus == skill and after >= T.XP_BONUS_EVERY:
		v.bonus = ""
	@warning_ignore("integer_division")
	if after / T.XP_BONUS_EVERY > before / T.XP_BONUS_EVERY:
		var pool: Array = T.XP_BONUS_POOL.filter(func(k): return k != skill and int(v.n.get(k, 0)) < T.XP_BONUS_EVERY)
		if not pool.is_empty():
			v.bonus = pool.pick_random()
			v.left = T.XP_BONUS_SECS
	return [out, plain]


## Every step of a survivor who is playing: the bonus runs out, and a new real day starts.
static func variety_tick(w, p: Dictionary, dt: float) -> void:
	if not w.variety.has(p.name):
		p.erase("var")
		return
	var v := variety_of(w, p.name)
	if v.bonus != "":
		v.left -= dt
		if v.left <= 0.0:
			v.bonus = ""
	_show_variety(w, p)


## What the screens are told: the bonus and its time left; for each bar used today, its percent and the
## tenths of a level still full; and the minutes to the new day.
static func _show_variety(w, p: Dictionary) -> void:
	var v := variety_of(w, p.name)
	var day := {}
	for bar in v.gained:
		var count := float(v.gained[bar])
		var pc := percent(day_share(count, bar_level(p.get("xp", {}), bar)))
		day[bar] = [pc, maxi(1, int((T.XP_DAY_LEVELS - count) * 10.0 + 0.0001)) if pc == 100 else 0]
	p["var"] = {"bonus": v.bonus, "left": int(ceil(v.left)) if v.bonus != "" else 0, "day": day,
		"reset": int(ceil((86400.0 - fmod(Time.get_unix_time_from_system(), 86400.0)) / 60.0))}


## Action points for Survival levels this player has not been paid for yet, ever.
static func pay(w, p: Dictionary) -> void:
	var lv := survivor_level(int(p.get("sxp", 0)))
	var done := int(w.paid.get(p.name, 0))
	if lv <= done:
		return
	w.paid[p.name] = lv
	var n: int = (lv - done) * T.SURVIVOR_AP
	w.points[p.name] = int(w.points.get(p.name, 0)) + n
	w._tell(p, "Survival level %d: +%d action points. %s" % [lv, n, next_reward(lv)])


## Before a refill: everyone alive who played since the last one.
static func refill_played(w) -> void:
	for p in w.S.players.values():
		if p.get("played", false):
			p["played"] = false
			earn(w, p, "survival", T.XP_REFILL)


# --- what the World asks, one line at a time --------------------------------------

## Walking speed of a survivor as a share of the usual (a sprint can go in here too).
static func pace(p: Dictionary) -> float:
	if p.get("sneaking", false):
		return crouch_speed(p)
	# walking only: guarding, striking and charging are the same speed for everyone (a side step never comes here)
	return walk_mult(survivor_level(int(p.get("sxp", 0)))) if p.get("cs", "") == "" else 1.0


## Walking speed while crouched, as a share of walking. The Sneaking skill raises it.
static func crouch_speed(p: Dictionary) -> float:
	return sneak_mult(skill_level(p.get("xp", {}), "sneaking"))


## Crouching (p.sneaking). The player asks for down or up; every change then stands for CROUCH_SHOW, so other
## screens see each one. Fighting, being hit, knocked down, tied or snared stand you up.
static func crouch_ask(p: Dictionary, down: bool) -> void:
	var q: Array = p.get("crouch_q", [])
	if down == (q.back() if not q.is_empty() else bool(p.get("sneaking", false))):
		return
	q.append(down)
	if q.size() > T.CROUCH_QUEUE:
		q.pop_front()
		q.pop_front()
	p["crouch_q"] = q
	_crouch_next(p)


static func _crouch_next(p: Dictionary) -> void:
	var q: Array = p.get("crouch_q", [])
	if float(p.get("crouch_wait", 0.0)) > 0.0001 or q.is_empty() or _must_stand(p):
		return
	p["sneaking"] = q.pop_front()
	p["crouch_wait"] = T.CROUCH_SHOW
	if p.sneaking:
		var now := float(p.get("crouch_clock", 0.0))
		var dips: Array = p.get("crouch_dips", []).filter(func(at): return now - at < T.CROUCH_WIGGLE_SECS)
		dips.append(now)
		if dips.size() >= T.CROUCH_WIGGLE:
			p["wiggles"] = int(p.get("wiggles", 0)) + 1   # the event "wiggle"
			dips.clear()
		p["crouch_dips"] = dips


static func _must_stand(p: Dictionary) -> bool:
	return p.get("asleep", false) or p.get("down", false) or Traps.tied(p) or float(p.get("snared", 0.0)) > 0.0 \
		or float(p.get("hurt", 0.0)) > 0.0 or String(p.get("cs", "")) in ["wind", "throw", "guard", "step"]


static func sneak_tick(p: Dictionary, dt: float) -> void:
	p["crouch_clock"] = float(p.get("crouch_clock", 0.0)) + dt
	p["crouch_wait"] = maxf(0.0, float(p.get("crouch_wait", 0.0)) - dt)
	if _must_stand(p):
		break_sneak(p)
	else:
		_crouch_next(p)


static func break_sneak(p: Dictionary) -> void:
	p["sneaking"] = false
	p["crouch_q"] = []


## Is `q` sneaking where someone at `from` can't see them: under a tree or palm, or in tall grass, far enough off.
static func unseen(w, from: Vector2, q: Dictionary, at := Vector2.INF) -> bool:
	if not q.get("sneaking", false):
		return false
	if q.slots.any(func(it): return it != null and it.type == "torch_lit"):
		return false   # a light can be seen
	var pos: Vector2 = q.pos if at == Vector2.INF else at
	if from.distance_to(pos) <= seen_distance(skill_level(q.get("xp", {}), "sneaking")):
		return false
	return w.map.decor.under_canopy(pos + Vector2(0, -16)) or w.map.decor.grass.covers(pos) \
		or w.map.decor.under_palm(pos, T.SNEAK_CROWN)


## One picked-up material: perhaps something extra drops at your feet.
static func luck_drop(w, p: Dictionary, item: String) -> void:
	if T.LUCK_DROPS.has(item) and randf() < luck(skill_level(p.get("xp", {}), "foraging")):
		w._drop_at(p.pos, w._new_item(T.LUCK_DROPS[item]))
		w._tell(p, "Luck: %s at your feet." % w._a(T.LUCK_DROPS[item]))


## Seconds to break `b`: quicker for a skilled breaker, slower if a skilled builder placed it.
static func break_secs(w, p: Dictionary, b: Dictionary, base: float) -> float:
	var owner: String = b.get("owner", "")
	if owner == p.name:
		return base
	var builder: int = skill_level(w.S.players.get(owner, {}).get("xp", {}), "building")
	return break_time(base, skill_level(p.get("xp", {}), "building"), builder)


## A build somebody placed is finished.
static func built(w, b: Dictionary) -> void:
	earn(w, w.S.players.get(b.owner, {}), "building", T.XP_BUILD_POINT * int(Craft.build_def(b.kind).points))


## Something was made. `maker` gets the XP, and their Crafting level shapes what was made. Returns one
## part that turned out not to be used up, or {}.
static func crafted(w, maker: String, r: Dictionary, made: Array, parts: Array) -> Dictionary:
	var q: Dictionary = w.S.players.get(maker, {})
	if q.is_empty():
		return {}
	var lv := skill_level(q.get("xp", {}), "crafting")
	for it in made:
		if T.TOOLS.has(it.type) and it.type != "shell_water":
			it["uses"] = tool_uses(int(T.TOOLS[it.type].uses), lv)
			it["max"] = it.uses
		elif it.type == "torch":
			it["long"] = torch_secs(1.0, lv)
	var spare := {}
	var can: Array = parts.filter(func(it): return it.type != r.get("keep", "") and it.type != r.get("onto", ""))
	if not can.is_empty() and randf() < part_saved_chance(lv):
		spare = can.pick_random()
		w._tell(q, "A part was left over: %s." % T.ITEMS[spare.type].label.to_lower())
	var cost := int(r.get("points", 0))
	earn(w, q, "crafting", T.XP_CRAFT_POINT * cost if cost > 0 else T.XP_CRAFT_FREE)
	return spare


## For the K book: the things a skill improves, at bar levels `xp` plus `more`.
static func stats(xp: Dictionary, id: String, more := 0) -> Array:
	var lv := mini(skill_level(xp, id) + more, T.SKILL_MAX)
	match id:
		"foraging": return [["Picking time", _cut(1.0 - pick_time(1.0, lv))], ["Picked fruit stays fresh", _add(fruit_keep(lv) - 1.0)], ["Luck", "%d%%" % roundi(luck(lv) * 100)]]
		"fishing": return [["Cast time", _cut(1.0 - cast_time(1.0, lv))], ["Catch chance", "%d%%" % roundi(catch_chance(T.FISH_CHANCE, lv) * 100)], ["My fish stay fresh", _add(fish_keep(lv) - 1.0)]]
		"building": return [["Felling time", _cut(T.FELL_TIME_CUT * _f(lv))], ["Breaking others' builds", _cut(1.0 - break_time(1.0, lv, 0))], ["My builds hold", _add(break_time(1.0, 0, lv) - 1.0)]]
		"crafting": return [["Uses of tools I make", _add(T.CRAFT_USES * _f(lv))], ["Chance a part is left", "%d%%" % roundi(part_saved_chance(lv) * 100)], ["My torches burn", _add(torch_secs(1.0, lv) - 1.0)]]
		"defence": return [["Shield covers", "%d deg" % roundi(guard_arc(T.GUARD_ARC, lv))], ["Shield turns", _add(guard_turn(1.0, lv) - 1.0)], ["Block stamina", _cut(1.0 - block_cost(1.0, lv))]]
		"sneaking": return [["Sneak speed", "%d%%" % roundi(sneak_mult(lv) * 100)], ["Seen from", "%d" % roundi(seen_distance(lv))], ["Taking from a stash", _cut(1.0 - steal_time(1.0, lv))]]
	var m := mini(bar_level(xp, "melee") + more, T.COMBAT_BAR_MAX)
	var r := mini(bar_level(xp, "ranged") + more, T.COMBAT_BAR_MAX)
	return [["Melee: harder hits", "%d%%" % roundi(T.FIGHT_ROLL_UP * _f(m) * 100)], ["Melee: ready again", _cut(1.0 - recover_time(1.0, m))],
		["Ranged: harder hits", "%d%%" % roundi(T.FIGHT_ROLL_UP * _f(r) * 100)], ["Ranged: wind-up", _cut(1.0 - windup_time(1.0, r))],
		["Stamina per strike", _cut(1.0 - strike_cost(1.0, maxi(m, r)))],
		["Heavy hit charges in", "%.2f s" % heavy_hold(maxi(m, r))]]


## With one decimal, for the bonuses that grow by a quarter of a percent a level.
static func _fine(mark: String, f: float) -> String:
	var t := ("%.1f" % (f * 100.0 + 0.0001)).trim_suffix(".0")   # so 1.75 reads 1.8 either way
	return "0%" if t == "0" else mark + t + "%"


static func _add(f: float) -> String:
	var n := roundi(f * 100)
	return "0%" if n == 0 else "+%d%%" % n


static func _cut(f: float) -> String:
	var n := roundi(f * 100)
	return "0%" if n == 0 else "-%d%%" % n


## A save from before the eight skills: once.
static func upgrade(w) -> void:
	if w.S.has("skills"):
		return
	w.S["skills"] = 1
	for p in w.S.players.values():
		if not p.has("xp"):
			p["xp"] = {}
		p["sxp"] = convert_old(p.xp)
		pay(w, p)
	for nm in w.S.legacy:
		var sxp := convert_old(w.S.legacy[nm])
		if sxp > 0:
			w.S.legacy[nm]["_sxp"] = sxp


## What the next survivor of this player keeps: a share of each bar, and of the Survival XP (under "_sxp").
static func legacy(p: Dictionary) -> Dictionary:
	var out := {}
	var share := keep_share(int(p.get("sxp", 0)))
	for bar in p.get("xp", {}):
		if kept(int(p.xp[bar]), share) > 0:
			out[bar] = kept(int(p.xp[bar]), share)
	if kept(int(p.get("sxp", 0)), share) > 0:
		out["_sxp"] = kept(int(p.sxp), share)
	return out


static func inherit(p: Dictionary, old: Dictionary) -> void:
	p["sxp"] = int(old.get("_sxp", 0))
	old.erase("_sxp")
	p["xp"] = old


## Action points a refill gives this player: by the level of the survivor they have now.
static func refill_for(w, nm: String) -> int:
	return refill(survivor_level(int(w.S.players.get(nm, {}).get("sxp", 0))))


## Fruit just picked: a skilled forager's stays fresh longer.
static func picked(p: Dictionary, it: Dictionary) -> Dictionary:
	var keep := fruit_keep(skill_level(p.get("xp", {}), "foraging"))
	if keep != 1.0:
		it["keep"] = keep
	return it


## Something was taken from a stash: XP if it was somebody else's and nobody was around to see.
static func stole(w, p: Dictionary, owner: String) -> void:
	if owner == p.name or w.S.players.values().any(func(q): return q.name != p.name and not q.asleep and q.pos.distance_to(p.pos) <= T.XP_STEAL_CLEAR):
		return
	earn(w, p, "sneaking", T.XP_STEAL, owner)


## A strike, throw or shot that did damage. `bar` is "melee" or "ranged": the weapon in flight decides.
static func hit(w, a: Dictionary, t: Dictionary, bar: String, heavy: bool) -> void:
	earn(w, a, bar, T.XP_HEAVY if heavy else T.XP_QUICK, t.name)
	if t.hp <= 0.0:
		earn(w, a, bar, T.XP_KNOCKDOWN, t.name)
