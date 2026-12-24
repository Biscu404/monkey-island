extends Node
## Drawing on your own map and on signs. The host keeps every picture and decides every line. A screen gets the
## whole picture when it opens one, then only the lines as they are made: nothing is in the 20 Hz snapshots.
## Numbers are in tune.gd. The screen itself is draw_screen.gd.

const T = preload("res://scripts/tune.gd")
const DrawScreen = preload("res://scripts/draw_screen.gd")


## One picture: a byte per pixel, 0 = blank, else which dye (T.DYES index + 1).
class Picture extends RefCounted:
	var wide: int
	var high: int
	var pix := PackedByteArray()
	var _packed := PackedByteArray()   # pix compressed, empty after a change

	func _init(of: Vector2i, packed := PackedByteArray()) -> void:
		wide = of.x
		high = of.y
		if not packed.is_empty():
			pix = packed.decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE)
		if of == T.MAP_PIXELS and pix.size() == T.LEGACY_MAP.x * T.LEGACY_MAP.y:
			var old := pix
			pix = PackedByteArray()
			pix.resize(T.MAP_OLD.x * T.MAP_OLD.y)
			for y in T.MAP_OLD.y:
				for x in T.MAP_OLD.x:
					pix[y * T.MAP_OLD.x + x] = old[(y >> 1) * T.LEGACY_MAP.x + (x >> 1)]
		if of == T.MAP_PIXELS and pix.size() == T.MAP_OLD.x * T.MAP_OLD.y:
			var small := pix
			var edge: Vector2i = (T.MAP_PIXELS - T.MAP_OLD) / 2
			pix = PackedByteArray()
			pix.resize(wide * high)
			for y in T.MAP_OLD.y:
				for x in T.MAP_OLD.x:
					pix[(y + edge.y) * wide + x + edge.x] = small[y * T.MAP_OLD.x + x]
		if pix.size() != wide * high:   # nothing yet, or saved when the canvas was another size
			pix = PackedByteArray()
			pix.resize(wide * high)

	func packed() -> PackedByteArray:
		if _packed.is_empty():
			_packed = pix.compress(FileAccess.COMPRESSION_DEFLATE)
		return _packed

	func wipe() -> void:
		pix.fill(0)
		_packed = PackedByteArray()

	## A square brush dragged from `a` to `b`. `value` 0 erases, free. Each pixel that turns into `value` costs 1,
	## and no more than `budget` are painted. Returns what it cost; `changed` collects the pixels that changed.
	func stroke(a: Vector2i, b: Vector2i, brush: int, value: int, budget: int, changed: Array = []) -> int:
		var used := 0
		var half := brush / 2
		var steps := maxi(maxi(absi(b.x - a.x), absi(b.y - a.y)), 1)
		for n in steps + 1:
			var at := Vector2i(Vector2(a).lerp(Vector2(b), n / float(steps)).round())
			for y in range(maxi(at.y - half, 0), mini(at.y - half + brush, high)):
				for x in range(maxi(at.x - half, 0), mini(at.x - half + brush, wide)):
					var i := y * wide + x
					if pix[i] == value or (value != 0 and used >= budget):
						continue
					pix[i] = value
					changed.append(i)
					if value != 0:
						used += 1
		if not changed.is_empty():
			_packed = PackedByteArray()
		return used


var w                  # the world
var pics := {}         # host: "map:<name>" or "sign:<id>" -> Picture
var views := {}        # host: peer -> {key, name, write}
var screen: Control    # this computer's drawing screen (none on the server)


static func size_of(key: String) -> Vector2i:
	return T.MAP_PIXELS if key.begins_with("map:") else T.SIGN_PIXELS


## The pixel value the pen `kind` draws with, 0 if it isn't a dipped pen.
static func dye_of(kind: String) -> int:
	kind = T.PEN_SAME_INK.get(kind, kind)
	for i in T.DYES.size():
		if T.DYES[i].pen == kind:
			return i + 1
	return 0


func make_screen(layer: Node) -> void:
	screen = DrawScreen.new()
	screen.drawing = self
	screen.world = w
	layer.add_child(screen)


func is_open() -> bool:
	return screen != null and screen.visible


# --- this computer -> host (on the host these call straight in) ----------------------

func ask_map() -> void:
	if w.is_host:
		_on_open(1, "map", 0)
	else:
		srv_open.rpc_id(1, "map", 0)


func send_close() -> void:
	if w.is_host:
		close(1)
	else:
		srv_close.rpc_id(1)


func send_stroke(a: Vector2i, b: Vector2i, size: int, erase: bool, colour := 1) -> void:
	if w.is_host:
		_on_stroke(1, a, b, size, erase, colour)
	else:
		srv_stroke.rpc_id(1, a, b, size, erase, colour)


func send_wipe() -> void:
	if w.is_host:
		_on_wipe(1)
	else:
		srv_wipe.rpc_id(1)


@rpc("any_peer", "call_remote", "reliable")
func srv_open(what: String, id: int) -> void:
	if w.is_host:
		_on_open(multiplayer.get_remote_sender_id(), what, id)


@rpc("any_peer", "call_remote", "reliable")
func srv_close() -> void:
	if w.is_host:
		close(multiplayer.get_remote_sender_id())


@rpc("any_peer", "call_remote", "reliable")
func srv_stroke(a: Vector2i, b: Vector2i, size: int, erase: bool, colour := 1) -> void:
	if w.is_host:
		_on_stroke(multiplayer.get_remote_sender_id(), a, b, size, erase, colour)


@rpc("any_peer", "call_remote", "reliable")
func srv_wipe() -> void:
	if w.is_host:
		_on_wipe(multiplayer.get_remote_sender_id())


# --- host -> a screen ----------------------------------------------------------------

@rpc("authority", "call_remote", "reliable")
func cl_picture(key: String, packed: PackedByteArray, write: bool, left: int, dye: int, note: String, palette: bool) -> void:
	if screen != null:
		screen.show_picture(key, Picture.new(size_of(key), packed), write, left, dye, note, palette)


@rpc("authority", "call_remote", "reliable")
func cl_stroke(a: Vector2i, b: Vector2i, brush: int, value: int, budget: int) -> void:
	if screen != null:
		screen.other_stroke(a, b, brush, value, budget)


@rpc("authority", "call_remote", "reliable")
func cl_closed(msg: String) -> void:
	if screen != null:
		screen.hide()
	if msg != "":
		w._toast(msg)


func _local(peer: int) -> bool:
	return peer == 1 and not w.dedicated


func _to(peer: int, method: StringName, args: Array) -> void:
	if _local(peer):
		callv(method, args)
	elif peer in multiplayer.get_peers():
		callv("rpc_id", [peer, method] + args)


# --- host: the rules -----------------------------------------------------------------

## The slot with the dipped pen in this survivor's hand, or -1.
func pen_slot(p: Dictionary) -> int:
	var i: int = w._sel(p)
	return i if i >= 0 and p.slots[i] != null and dye_of(p.slots[i].type) > 0 else -1


func _sign_of(key: String) -> Dictionary:
	if key.begins_with("rock:"):   # a flat rock is a sign that was always there
		var i := int(key.get_slice(":", 1))
		return {"pos": w.map.rocks[i]} if i >= 0 and i < w.map.rocks.size() else {}
	var b: Dictionary = w._find_by_id(w.S.builds, int(key.get_slice(":", 1)))
	return b if b.get("kind", "") == "sign" and b.done else {}


## Who is drawing on this picture, "" for nobody.
func writer_of(key: String, but := 0) -> String:
	for peer in views:
		if peer != but and views[peer].key == key and views[peer].write:
			return views[peer].name
	return ""


func _on_open(peer: int, what: String, id: int) -> void:
	var p: Dictionary = w._player_of(peer)
	if p.is_empty() or p.asleep or p.down:
		return
	if p.cs != "":
		w._tell(p, "Not while fighting.")
		return
	var key := "map:%s" % p.name
	if what == "sign":
		key = "sign:%d" % id
		var b := _sign_of(key)
		if b.is_empty() or p.pos.distance_to(b.pos) >= T.INTERACT_RANGE:
			return
	elif what == "rock":
		key = "rock:%d" % id
		var r := _sign_of(key)
		if r.is_empty() or p.pos.distance_to(r.pos) >= T.INTERACT_RANGE:
			return
	elif what != "map":
		return
	close(peer)
	p.act = ""
	p.input = Vector2.ZERO
	views[peer] = {"key": key, "name": p.name, "write": false}
	_show(peer)


## Sends the whole picture, with what this survivor may do on it right now.
func _show(peer: int) -> void:
	var view: Dictionary = views[peer]
	var p: Dictionary = w._player_of(peer)
	var i := pen_slot(p)
	var other := writer_of(view.key, peer)
	view.write = i >= 0 and other == ""
	var note := ""
	if other != "":
		note = "%s is drawing on it." % other
	elif i < 0:
		note = "You need a dipped pen in your hand to draw."
	var packed := PackedByteArray()
	if pics.has(view.key):
		packed = pics[view.key].packed()
	var personal: bool = view.key.begins_with("map:")
	var left := _budget(p.slots[i], personal) if i >= 0 else 0
	var palette: bool = personal and w._is_admin(p.name, peer)
	var dye := dye_of(p.slots[i].type) if i >= 0 else 0
	_to(peer, &"cl_picture", [view.key, packed, view.write, left, dye, note, palette])


func _viewers(key: String) -> Array:
	return views.keys().filter(func(peer): return views[peer].key == key)


func _picture(key: String) -> Picture:
	if not pics.has(key):
		pics[key] = Picture.new(size_of(key))
	return pics[key]


# Keep whole uses for inventory and signs. Carry spent quarters on the pen through saves and trades.
func _budget(pen: Dictionary, personal: bool) -> int:
	return int(pen.uses) * T.MAP_INK - int(pen.get("ink_spent", 0)) if personal else int(pen.uses)


func _on_stroke(peer: int, a: Vector2i, b: Vector2i, size: int, erase: bool, colour := 1) -> void:
	if not views.has(peer) or not views[peer].write:
		return
	var p: Dictionary = w._player_of(peer)
	if p.is_empty():
		return
	var i := pen_slot(p)
	if i < 0:
		_show(peer)
		return
	var key: String = views[peer].key
	var personal := key.begins_with("map:")
	if not (T.MAP_SIZES if personal else T.PEN_SIZES).has(size) or p.name != views[peer].name:
		return
	var own := dye_of(p.slots[i].type)   # the pen's own ink (its place is the same in DYES and MAP_COLOURS)
	if colour != 1 and colour != own and (not personal or colour < 2 or colour > T.MAP_COLOURS.size() or not w._is_admin(p.name, peer)):
		return
	var last := size_of(key) - Vector2i.ONE
	a = a.clamp(Vector2i.ZERO, last)
	b = b.clamp(Vector2i.ZERO, last)
	var pen: Dictionary = p.slots[i]
	var brush := size * T.ERASER_MULT if erase else size
	var value := 0 if erase else (own if not personal or colour == 1 else colour)
	var budget := _budget(pen, personal)
	var changed: Array = []
	var spent := _picture(key).stroke(a, b, brush, value, budget, changed)
	if personal:
		spent += int(pen.get("ink_spent", 0))
		pen.ink_spent = spent % T.MAP_INK
		spent = spent / T.MAP_INK
	pen.uses -= spent
	if changed.is_empty():
		return
	for other in _viewers(key):
		if other != peer:
			_to(other, &"cl_stroke", [a, b, brush, value, budget])
	if pen.uses <= 0:
		p.slots[i] = null
		w._emptied(p, i)
		w._tell(p, "Your pen broke.")
		_show(peer)


func _on_wipe(peer: int) -> void:
	if not views.has(peer) or not views[peer].write:
		return
	var p: Dictionary = w._player_of(peer)
	if p.is_empty() or p.name != views[peer].name or pen_slot(p) < 0:
		return
	var key: String = views[peer].key
	_picture(key).wipe()
	for other in _viewers(key):
		_show(other)


## Closes this peer's screen. Whoever else looks at the same picture may now get to draw.
func close(peer: int, msg := "") -> void:
	if not views.has(peer):
		return
	var view: Dictionary = views[peer]
	views.erase(peer)
	_to(peer, &"cl_closed", [msg])
	if view.write:
		for other in _viewers(view.key):
			_show(other)


## A hit landed on this survivor: their screen closes. What was drawn stays.
func interrupt(p: Dictionary, by: String) -> void:
	if views.has(p.peer) and views[p.peer].name == p.name:
		close(p.peer, "%s hit you! The drawing closed." % by)


## Every step: close what can't stay open.
func tick() -> void:
	for peer in views.keys():
		if not views.has(peer):
			continue
		var view: Dictionary = views[peer]
		var p: Dictionary = w._player_of(peer)
		if p.is_empty() or p.name != view.name or p.asleep or p.down:
			close(peer)
			continue
		if view.key.begins_with("sign:") or view.key.begins_with("rock:"):
			var b := _sign_of(view.key)
			if b.is_empty():
				close(peer, "The sign is gone.")
				continue
			if p.pos.distance_to(b.pos) > T.INTERACT_RANGE * 1.5:
				close(peer)
				continue
		if view.write and pen_slot(p) < 0:
			_show(peer)


# --- saving ---------------------------------------------------------------------------

## What goes in the save file. Pictures of signs that are gone are left out.
func to_save() -> Dictionary:
	var out := {}
	for key in pics.keys():
		if key.begins_with("sign:") and _sign_of(key).is_empty():
			pics.erase(key)
		else:
			out[key] = pics[key].packed()
	return out


func from_save(saved: Dictionary) -> void:
	pics.clear()
	for key in saved:
		pics[key] = Picture.new(size_of(key), saved[key])


func clear() -> void:
	for peer in views.keys():
		close(peer)
	pics.clear()


## A player who comes back under another name keeps their map.
func move_map(from: String, to: String) -> void:
	if pics.has("map:" + from) and not pics.has("map:" + to):
		pics["map:" + to] = pics["map:" + from]
		pics.erase("map:" + from)
