extends RefCounted
## The gate of the new building system: a wall square that is closed and tied, closed and untied, or open. The owner
## and whoever the owner has shown open and close it at once; a stranger holds E to untie it, which can be heard.
## A gate that stands keeps working with the building switch off. The host decides; clients use the same checks for
## their hints. Who has been shown lives in S.gate_known {build id: [names]} and never goes to the other players:
## each one only hears which gates know them (world.known_gates).

const T = preload("res://scripts/tune.gd")
const Fire = preload("res://scripts/fire.gd")
const Improve = preload("res://scripts/improvements.gd")

const KIND := "gate"
const HELD := ["gate_untie", "gate_show"]   # acts that stop when E is let go
const PRESSED := ["gate_open", "gate_shut", "gate_rope"]   # done at once
const KNIFE := "flint_knife"


static func is_open(b: Dictionary) -> bool:
	return b.get("open", false)


static func tied(b: Dictionary) -> bool:
	return not is_open(b) and b.get("tied", true)


## Its rope was cut through: it can't be tied until a new one is put in.
static func cut(b: Dictionary) -> bool:
	return b.get("cut", false)


## Does the gate let `name` straight through?
static func knows(w, name: String, b: Dictionary) -> bool:
	if b.owner == name:
		return true
	if w.is_host:
		return name in w.S.get("gate_known", {}).get(b.id, [])
	return name == w.my_name and b.id in w.known_gates


## What a press of E does at this finished gate: {act, slot}.
static func use(w, p: Dictionary, b: Dictionary) -> Dictionary:
	var known := knows(w, p.name, b)
	var sel: int = w._sel(p)
	var held: String = "" if sel < 0 or p.slots[sel] == null else p.slots[sel].type
	if known and cut(b) and held == "rope":
		return {"act": "gate_rope", "slot": sel}
	if is_open(b):
		return {"act": "gate_shut", "slot": -1}
	if known or not tied(b):
		return {"act": "gate_open", "slot": -1}
	return {"act": "gate_untie", "slot": sel if held == KNIFE else -1}


## The other awake survivor `p` could show this gate to by holding E, or {}.
static func showable(w, p: Dictionary, b: Dictionary) -> Dictionary:
	var best := {}
	if b.owner != p.name or p.pos.distance_to(b.pos) >= T.INTERACT_RANGE:
		return best
	var bd: float = T.GATE_SHOW_REACH
	for q in w.S.players.values():
		if q.name == p.name or q.asleep or q.down or q.has("drift") or knows(w, q.name, b):
			continue
		var d: float = p.pos.distance_to(q.pos)
		if d <= bd:
			bd = d
			best = q
	return best


## What holding E does here: "gate_untie", "gate_show" or "".
static func hold_act(w, p: Dictionary, b: Dictionary) -> String:
	if b.get("kind", "") != KIND or not b.done:
		return ""
	if w.build_use(p, b).get("act", "") == "gate_untie":
		return "gate_untie"
	return "" if showable(w, p, b).is_empty() else "gate_show"


## E held down long enough to count as a hold.
static func hold(w, p: Dictionary, b: Dictionary) -> void:
	var act := hold_act(w, p, b)
	if act == "gate_show":
		var q := showable(w, p, b)
		w._start(p, act, T.GATE_SHOW_SECS - T.HOLD_TAP, "Showing %s" % q.name, {"id": b.id, "name": q.name})
	elif act == "gate_untie":
		var slot: int = use(w, p, b).slot
		var secs: float = T.GATE_CUT_SECS if slot >= 0 else T.GATE_UNTIE_SECS
		w._start(p, act, secs - T.HOLD_TAP, "Cutting the rope" if slot >= 0 else "Untying the gate", {"id": b.id, "knife": slot})


## A press that is done at once.
static func press(w, p: Dictionary, b: Dictionary, u: Dictionary) -> void:
	if u.act == "gate_rope":
		p.slots[u.slot] = null
		w._emptied(p, u.slot)
		b.erase("cut")
		b.cost["rope"] = b.cost.get("rope", 0) + 1
		b["tied"] = not is_open(b)
		return
	if u.act == "gate_shut":
		if w._someone_in(b.pos):
			w._tell(p, "Someone is standing there.")
			return
		b["open"] = false
		b["tied"] = knows(w, p.name, b) and not cut(b)
	else:
		_open(b)
		if not knows(w, p.name, b):
			Improve.ring(w, b, p)
	w._index_walls()


static func _open(b: Dictionary) -> void:
	b["open"] = true
	b["tied"] = false


## While somebody works at the knot it can be heard.
static func noise_tick(w, p: Dictionary, dt: float) -> void:
	var b: Dictionary = w._find_by_id(w.S.builds, p.act_target.id)
	if not b.is_empty() and (p.act_t == 0.0 or int(p.act_t / T.GATE_NOISE_EVERY) != int((p.act_t - dt) / T.GATE_NOISE_EVERY)):
		w.noise("knot", b.pos, p)


## A held act that ran its full time. Checked again: things change while you work.
static func finish(w, p: Dictionary, act: String) -> void:
	var t: Dictionary = p.act_target
	var b: Dictionary = w._find_by_id(w.S.builds, t.id)
	if b.is_empty() or p.pos.distance_to(b.pos) >= T.INTERACT_RANGE * 1.5:
		return
	if act == "gate_show":
		var q: Dictionary = w.S.players.get(t.name, {})
		if q.is_empty() or q.asleep or q.down or p.pos.distance_to(q.pos) > T.GATE_SHOW_REACH * 1.5:
			w._tell(p, "Too late: %s is gone." % t.name)
			return
		var list: Array = w.S.gate_known.get(b.id, [])
		if not q.name in list:
			w.S.gate_known[b.id] = list + [q.name]
		for x in [p, q]:
			w._tell(x, "%s can pass this now." % q.name)
		return
	if not tied(b) or knows(w, p.name, b):
		return
	var k: int = t.get("knife", -1)
	if k >= 0 and k < p.slots.size() and p.slots[k] != null and p.slots[k].type == KNIFE:
		b["cut"] = true
		b.cost["rope"] -= 1
		if b.cost.rope <= 0:
			b.cost.erase("rope")
		w._knife_job(p, t)
	_open(b)
	Improve.ring(w, b, p)
	w._index_walls()


## Someone died: the next survivor with that name is a stranger again.
static func forget(w, name: String) -> void:
	for id in w.S.gate_known.keys():
		w.S.gate_known[id] = w.S.gate_known[id].filter(func(n): return n != name)


## Which gates know `name`, for that player only. Lists of gates that are gone are dropped.
static func known_to(w, name: String) -> Array:
	var out: Array = []
	for id in w.S.gate_known.keys():
		if w._find_by_id(w.S.builds, id).is_empty():
			w.S.gate_known.erase(id)
		elif name in w.S.gate_known[id]:
			out.append(id)
	return out


## The E line of the hint for `u`, with what holding would do after it.
static func hint(w, me: Dictionary, b: Dictionary, u: Dictionary) -> String:
	if u.act == "gate_untie":
		return "hold E: cut the rope" if u.slot >= 0 else "hold E: untie the gate"
	var out: String = {"gate_open": "E: open the gate", "gate_shut": "E: close the gate", "gate_rope": "E: put a rope in"}[u.act]
	var q := showable(w, me, b)
	if not q.is_empty():
		out += "  ·  hold E: show %s" % q.name
	elif cut(b) and knows(w, me.name, b) and u.act != "gate_rope":
		out += " (the rope is cut)"
	return out
