extends RefCounted
## Damage, repair, tools and taking down in the new building system. Breaking keeps its progress in eighths
## (b.hurt, only changed when an eighth is full), one piece of the wall's own material repairs half, the right tool
## breaks faster, and your own build gives back everything. With the switch off the damage is kept but not used.
## The host decides; clients use the same checks for their hints and pictures.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const BuildArt = preload("res://scripts/build_art.gd")
const Roof = preload("res://scripts/roof.gd")

const EIGHTHS := 8


static func _on(w) -> bool:
	return w.S.get("building", "old") == "new"


## 0 whole (or not shown), 1 damaged from a third, 2 from two thirds.
static func look(w, b: Dictionary) -> int:
	if not _on(w):
		return 0
	var h := int(b.get("hurt", 0))
	return 2 if h * 3 >= EIGHTHS * 2 else (1 if h * 3 >= EIGHTHS else 0)


## The slot of the tool in hand that breaks `b` faster, or -1.
static func _tool_slot(w, p: Dictionary, b: Dictionary) -> int:
	var i: int = w._sel(p)
	var does: String = T.BREAK_TOOLS.get(b.kind, "")
	if does == "" or i < 0 or p.slots[i] == null or not T.TOOLS.get(p.slots[i].type, {}).has(does):
		return -1
	return i


## `p` has just started to break `b`: the right tool shortens it, and only what is still standing takes time.
static func begin(w, p: Dictionary, b: Dictionary) -> void:
	if not _on(w):
		return
	var slot := _tool_slot(w, p, b)
	var whole: float = p.act_len / (T.TOOL_BREAK if slot >= 0 else 1.0)
	if w.Improve.has(b, "stone_foot"):
		whole *= T.FOOT_TOUGHER
	p.act_target["step"] = whole / EIGHTHS
	p.act_target["tool"] = slot
	p.act_len = whole / EIGHTHS * (EIGHTHS - mini(int(b.get("hurt", 0)), EIGHTHS - 1))


## A tick of that work. Each full eighth goes onto the build, so two people add up and a repair counts. The act
## ends when the build is through, or stops (p.act "") when the tool leaves the hand or the switch is thrown.
static func tick(w, p: Dictionary, dt: float) -> void:
	var t: Dictionary = p.act_target
	var b: Dictionary = w._find_by_id(w.S.builds, t.id)
	if b.is_empty():
		return
	if not _on(w):
		p.act = ""
		return
	var full := int(p.act_t / t.step + 0.001) - int((p.act_t - dt) / t.step + 0.001)
	for i in full:
		if t.tool >= 0 and _tool_slot(w, p, b) != t.tool:
			p.act = ""
			return
		b["hurt"] = int(b.get("hurt", 0)) + 1
		if t.tool >= 0 and int(b.hurt) % T.BREAK_WEAR_EVERY == 0:
			w._wear_slot(p, t.tool)
		if b.hurt >= EIGHTHS:
			p.act_t = p.act_len
			return
	if p.act_t >= p.act_len - 0.001:   # it was repaired meanwhile: there is more to do
		p.act_len = p.act_t + t.step * (EIGHTHS - int(b.get("hurt", 0)))


## {act: "repair", slot} if the thing in the selected slot mends this damaged build, or {}.
static func repair_use(w, p: Dictionary, b: Dictionary) -> Dictionary:
	if not _on(w) or int(b.get("hurt", 0)) <= 0 or float(b.get("burn", 0.0)) > 0.0 or not T.REPAIRS.has(b.kind):
		return {}
	if b.kind == w.Gate.KIND and not w.Gate.knows(w, p.name, b):
		return {}
	var i: int = w._sel(p)
	if i < 0 or p.slots[i] == null or w.Building.need_key({T.REPAIRS[b.kind]: 1}, p.slots[i].type) == "":
		return {}
	return {"act": "repair", "slot": i}


## Half of the wall is good again. No points, no XP, and the piece does not count as part of the build.
static func repair(w, p: Dictionary, b: Dictionary, u: Dictionary) -> void:
	w.Building.spend(w, p, u)
	b["hurt"] = int(b.hurt) - EIGHTHS / 2
	if b.hurt <= 0:
		b.erase("hurt")


## The pieces that drop when `b` is broken. Your own gives back all of it, anybody else's every other piece.
## Wood a campfire has burned is gone.
static func back(b: Dictionary, own: bool) -> Array:
	var used: Array = []
	for k in b.cost:
		var n: int = b.cost[k]
		if own and b.kind == "campfire" and k == "branch":   # the spit's branch is not firewood
			var fitted := 0
			for place in b.get("fit_cost", {}):
				fitted += int(b.fit_cost[place].get(k, 0))
			n = mini(n - fitted, int(float(b.get("fuel", 0.0)) / T.FUEL.branch + 0.001)) + fitted
		for i in n:
			used.append(k)
	if own:
		return used
	var half: Array = []
	for i in used.size() / 2:
		half.append(used[i * 2])
	return half


## The two damaged looks. A frame has no picture of its own: its stand-in is pieces of it broken off at its foot.
static func draw(ci: CanvasItem, w, b: Dictionary, tint := Color.WHITE) -> void:
	var how := look(w, b)
	if how == 0 or not T.REPAIRS.has(b.kind):
		return
	if b.kind == Roof.KIND:   # the panel only: the front strip has no damaged picture
		Roof._put(ci, Vector2.ZERO, "%s_damage_%d" % [Roof.look(w, b.pos)[0], how], 0.0, tint)
	elif b.kind != "frame":
		BuildArt.put(ci, Vector2.ZERO, "%s_damage_%d" % [BuildArt.face(w, b), how], tint)
	else:
		for at in [Vector2(-12, 4), Vector2(13, 1), Vector2(2, 8)].slice(0, 1 if how == 1 else 3):
			Art.item(ci, at, T.REPAIRS[b.kind], 0.55)
