extends RefCounted
## The parts of the island that change now and then: things on the ground, builds, stashes, picked spots, notebooks.
## They are sent when something in them changes, one entry at a time, and always arrive. Only people and the clock go
## out 20 times a second, so that update fits in one network packet: an update cut in five is lost with any one of them.

const T = preload("res://scripts/tune.gd")

const LISTS := ["ground", "builds", "stashes", "corpses", "alarms", "graves"]   # entries with an id
const TABLES := ["picked", "stock", "wreck", "bags", "legacy", "notebooks", "wash"]
const BOOK := ["known", "made", "xp"]   # of each survivor, sent as the table "books"

var _whole := {}     # host: part -> hash of all of it when last looked at
var _sent := {}      # host: part -> {entry key: its hash when last sent}


static func has(part: String) -> bool:
	return part in LISTS or part in TABLES


## The people as they go out 20 times a second: without their notebooks.
static func light(players: Dictionary) -> Dictionary:
	var out := {}
	for nm in players:
		var p: Dictionary = players[nm].duplicate()
		for k in BOOK + ["home_at", "home_in", "cosy_lv", "cosy_left", "slept"]:   # your cosy bonus is told to you alone
			p.erase(k)
		out[nm] = p
	return out


static func _books(players: Dictionary) -> Dictionary:
	var out := {}
	for nm in players:
		var book := {}
		for k in BOOK:
			book[k] = players[nm].get(k, {})
		out[nm] = book
	return out


static func _tables(S: Dictionary) -> Dictionary:
	var out := {"books": _books(S.players)}
	for part in TABLES:
		out[part] = S.get(part, {})
	for part in LISTS:
		var by_id := {}
		for e in S.get(part, []):
			by_id[e.id] = e
		out[part] = by_id
	return out


## Everything there is now, for somebody who has just joined.
static func all(S: Dictionary) -> Dictionary:
	var out := {}
	var now := _tables(S)
	for part in now:
		out[part] = {"set": now[part], "gone": []}
	return out


## What decides whether an entry is worth sending again. A fire burning down or a pool filling up changes a little
## in every step: only a real difference counts.
static func _mark(part: String, e: Variant) -> int:
	if part == "stock":
		return int(e + 0.0001)
	if e is Dictionary and (float(e.get("fuel", 0.0)) > 0.0 or float(e.get("embers", 0.0)) > 0.0 or e.has("burn") or e.has("fall") or e.has("item") and e.item.has("left")):
		var rough: Dictionary = e.duplicate(true)
		if rough.has("fuel"):
			rough.fuel = ceilf(rough.fuel / T.PART_FUEL_STEP)
		if rough.has("embers"):
			rough.embers = ceilf(rough.embers / T.PART_FUEL_STEP)
		if rough.has("logs"):
			rough.logs = rough.logs.size()   # their clocks tick in every step; the picture only needs how many
		if rough.has("burn"):
			rough.burn = ceilf(rough.burn / T.PART_BURN_STEP)
		if rough.has("fall"):
			rough.fall = 1   # its picture only needs to know that it creaks
		if rough.has("item") and rough.item.has("left"):
			rough.item.left = ceilf(rough.item.left / T.PART_BURN_STEP)
		return rough.hash()
	return hash(e)


## Host: what changed since the last call, {part: {set: {key: entry}, gone: [keys]}}. Empty when nothing did.
func changes(S: Dictionary) -> Dictionary:
	var out := {}
	var now := _tables(S)
	for part in now:
		var table: Dictionary = now[part]
		var whole := table.hash()
		if _whole.get(part, 0) == whole and _sent.has(part):
			continue
		_whole[part] = whole
		var sent: Dictionary = _sent.get_or_add(part, {})
		var put := {}
		for key in table:
			var mark := _mark(part, table[key])
			if not sent.has(key) or sent[key] != mark:
				sent[key] = mark
				put[key] = table[key]
		var gone: Array = []
		if sent.size() > table.size():
			gone = sent.keys().filter(func(key): return not table.has(key))
			for key in gone:
				sent.erase(key)
		if not put.is_empty() or not gone.is_empty():
			out[part] = {"set": put, "gone": gone}
	return out


# --- a player's side -------------------------------------------------------------

var tables := {}     # part -> {key: entry}
var ready := false   # nothing can be drawn before the first full set is here


func take(news: Dictionary, everything: bool) -> void:
	if everything:
		tables = {}
		ready = true
	for part in news:
		var table: Dictionary = tables.get_or_add(part, {})
		for key in news[part].gone:
			table.erase(key)
		table.merge(news[part].set, true)


## Puts the parts back into a state that came without them.
func fill(S: Dictionary) -> void:
	for part in TABLES:
		S[part] = tables.get(part, {})
	for part in LISTS:
		S[part] = tables.get(part, {}).values()
	for nm in S.players:
		var book: Dictionary = tables.get("books", {}).get(nm, {})
		for k in BOOK:
			S.players[nm][k] = book.get(k, {})


static func pack(news: Dictionary) -> PackedByteArray:
	return var_to_bytes(news).compress(FileAccess.COMPRESSION_DEFLATE)


static func unpack(bytes: PackedByteArray) -> Dictionary:
	return bytes_to_var(bytes.decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
