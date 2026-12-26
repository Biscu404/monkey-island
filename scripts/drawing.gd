extends Node
## Drawing on your own map and on signs. The host keeps every picture and decides every line. A screen gets the
## whole picture when it opens one, then only the lines as they are made: nothing is in the 20 Hz snapshots.
## Numbers are in tune.gd. The screen itself is draw_screen.gd.

const T = preload("res://scripts/tune.gd")
const Graves = preload("res://scripts/graves.gd")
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
		if pix.has(T.CLOTH_CUT):
			for i in pix.size():
				if pix[i] != T.CLOTH_CUT:
					pix[i] = 0
		else:
			pix.fill(0)
		_packed = PackedByteArray()

	## What a cut along `points` (picture pixels, may lie outside) would take away: {cut: [indexes], error}.
	## Whatever is no longer joined to the pole side (column 0) falls, and the line with it. Nothing falls:
	## nothing is cut. `error` says why a cut is refused.
	func cut_along(points: PackedVector2Array) -> Dictionary:
		var line := PackedByteArray()
		line.resize(pix.size())
		for n in points.size():
			var a := Vector2(Vector2i(points[maxi(n - 1, 0)].floor()))
			var b := Vector2(Vector2i(points[n].floor()))
			var steps := maxi(int(maxf(absf(b.x - a.x), absf(b.y - a.y))), 1)
			for k in steps + 1:
				var at := Vector2i(a.lerp(b, k / float(steps)).round())
				if at.x >= 0 and at.y >= 0 and at.x < wide and at.y < high:
					line[at.y * wide + at.x] = 1
		var seen := PackedByteArray()
		seen.resize(pix.size())
		var open: Array[int] = []
		for y in high:
			var i := y * wide
			if line[i] == 0 and pix[i] != T.CLOTH_CUT:
				seen[i] = 1
				open.append(i)
		var on_pole := open.size()
		var left := 0
		while not open.is_empty():
			var i: int = open.pop_back()
			left += 1
			var x := i % wide
			for j in [i - 1 if x > 0 else -1, i + 1 if x < wide - 1 else -1, i - wide, i + wide]:
				if j >= 0 and j < pix.size() and seen[j] == 0 and line[j] == 0 and pix[j] != T.CLOTH_CUT:
					seen[j] = 1
					open.append(j)
		var cut: Array = []
		var falls := false
		for i in pix.size():
			if seen[i] == 0 and pix[i] != T.CLOTH_CUT:
				cut.append(i)
				falls = falls or line[i] == 0
		if not falls:
			return {"cut": [], "error": ""}
		if left < T.CUT_MIN_LEFT or on_pole < T.CUT_MIN_POLE:
			return {"cut": [], "error": "Too little cloth would be left."}
		return {"cut": cut, "error": ""}

	func cut(indexes: Array) -> void:
		for i in indexes:
			pix[i] = T.CLOTH_CUT
		if not indexes.is_empty():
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
					if pix[i] == value or pix[i] == T.CLOTH_CUT or (value != 0 and used >= budget):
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
var views := {}        # host: peer -> {key, name, write, tool, dirty, told}
var wanted := {}       # host: peer -> [cloth ids it asked for and has not been sent]
var allow := {}        # host: peer -> how many pictures may go to it now
var _last_ms := 0
var screen: Control    # this computer's drawing screen (none on the server)


static func size_of(key: String) -> Vector2i:
	if key.begins_with("cloth:"):
		return T.FLAG_PIXELS
	if key.begins_with("grave:"):
		return T.GRAVE_PIXELS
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


func send_cut(points: PackedVector2Array) -> void:
	if w.is_host:
		_on_cut(1, points)
	else:
		srv_cut.rpc_id(1, points)


func ask_cloth(cloth: int) -> void:
	if w.is_host:
		_on_want(1, cloth)
	else:
		srv_cloth.rpc_id(1, cloth)


@rpc("any_peer", "call_remote", "reliable")
func srv_cut(points: PackedVector2Array) -> void:
	if w.is_host:
		_on_cut(multiplayer.get_remote_sender_id(), points)


@rpc("any_peer", "call_remote", "reliable")
func srv_cloth(cloth: int) -> void:
	if w.is_host:
		_on_want(multiplayer.get_remote_sender_id(), cloth)


@rpc("authority", "call_remote", "reliable")
func cl_cloth(cloth: int, rev: int, packed: PackedByteArray) -> void:
	var key := pic_key(flag_of(cloth)) if not flag_of(cloth).is_empty() else ""
	if key != "":
		w.flags.got(cloth, rev, Picture.new(size_of(key), packed))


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


## The name of the picture a flag or a grave marker carries.
static func pic_key(b: Dictionary) -> String:
	return ("grave:%d" if b.kind == "grave_marker" else "cloth:%d") % b.cloth


## A new board is closed to the pen outside its planks.
static func _blank(key: String) -> Picture:
	var pic := Picture.new(size_of(key))
	if key.begins_with("grave:"):
		pic.pix = Graves.mask().duplicate()
	return pic


## The standing flag or grave marker that carries the picture of this number, or {}.
func flag_of(cloth: int) -> Dictionary:
	for b in w.S.builds:
		if b.kind in ["flag", "grave_marker"] and b.get("cloth", 0) == cloth:
			return b if b.done else {}
	return {}


## The build or rock a picture is on, or {}.
func _on_what(key: String) -> Dictionary:
	return flag_of(int(key.get_slice(":", 1))) if _has_cloth(key) else _sign_of(key)


static func _has_cloth(key: String) -> bool:
	return key.begins_with("cloth:") or key.begins_with("grave:")


## The slot with snips in this survivor's hand, or -1.
func snips_slot(p: Dictionary) -> int:
	var i: int = w._sel(p)
	return i if i >= 0 and p.slots[i] != null and p.slots[i].type == "snips" else -1


## A cloth's picture changed: everyone who sees the pole fetches it again. `by` is the name who did it.
func changed_cloth(b: Dictionary, by := "") -> void:
	b["rev"] = int(b.get("rev", 0)) + 1
	if by != "":
		b["by"] = by


## The view's picture changed. Others are told when the screen closes, and now and then before that.
func _mark(peer: int) -> void:
	var view: Dictionary = views[peer]
	var on := _on_what(view.key)
	if not on.is_empty() and not view.key.begins_with("rock:"):
		on["by"] = view.name
	if _has_cloth(view.key):
		view["dirty"] = true


func _tell_rev(view: Dictionary) -> void:
	if view.get("dirty", false):
		var b := flag_of(int(view.key.get_slice(":", 1)))
		if not b.is_empty():
			changed_cloth(b)
		view["dirty"] = false
		view["told"] = Time.get_ticks_msec()


## E with resin in hand: nobody draws on this flag or cuts it again.
func seal(p: Dictionary, b: Dictionary) -> void:
	var i: int = w._sel(p)
	if b.kind not in ["flag", "grave_marker"] or not b.done or b.get("sealed", false) or i < 0 or p.slots[i] == null or p.slots[i].type != "resin":
		return
	b["sealed"] = true
	p.slots[i] = null
	w._emptied(p, i)
	w._tell(p, "Sealed. Nobody can draw on it now." if b.kind == "grave_marker" else "Sealed. Nobody can draw on it or cut it now.")
	for peer in _viewers(pic_key(b)):
		_tell_rev(views[peer])
		_show(peer)


func _on_cut(peer: int, points: PackedVector2Array) -> void:
	if not views.has(peer) or not views[peer].write or views[peer].tool != "snips":
		return
	var key: String = views[peer].key
	var p: Dictionary = w._player_of(peer)
	if p.is_empty() or p.name != views[peer].name or points.is_empty() or points.size() > T.CUT_POINTS:
		return
	var b := flag_of(int(key.get_slice(":", 1)))
	if snips_slot(p) < 0 or b.is_empty() or b.get("sealed", false) or p.pos.distance_to(b.pos) > T.INTERACT_RANGE * 1.5:
		_show(peer)
		return
	for at in points:
		if not at.is_finite() or at.x < -256.0 or at.y < -256.0 or at.x > 320.0 or at.y > 320.0:
			return
	var pic := _picture(key)
	var out := pic.cut_along(points)
	if out.error != "":
		w._tell(p, out.error)
		return
	if out.cut.is_empty():
		return
	pic.cut(out.cut)
	_mark(peer)
	for other in _viewers(key):
		_show(other)


func _on_want(peer: int, cloth: int) -> void:
	if not wanted.has(peer):
		wanted[peer] = []
		allow[peer] = float(T.FLAG_SEND_PER_SEC)
	if cloth not in wanted[peer] and wanted[peer].size() < T.FLAG_TEXTURES:
		wanted[peer].append(cloth)
	_send_cloths(peer)


func _send_cloths(peer: int) -> void:
	var p: Dictionary = w._player_of(peer)
	if p.is_empty():
		wanted.erase(peer)
		return
	while not wanted[peer].is_empty() and allow[peer] >= 1.0:
		var cloth: int = wanted[peer].pop_front()
		var b := flag_of(cloth)
		if b.is_empty() or p.pos.distance_to(b.pos) > T.FLAG_SEND_RANGE:
			continue
		allow[peer] -= 1.0
		_to(peer, &"cl_cloth", [cloth, int(b.get("rev", 0)), _picture(pic_key(b)).packed()])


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
	elif what == "flag":
		var f: Dictionary = w._find_by_id(w.S.builds, id)
		if f.get("kind", "") not in ["flag", "grave_marker"] or Graves.falling(w, f) or not f.done or p.pos.distance_to(f.pos) >= T.INTERACT_RANGE:
			return
		key = pic_key(f)
	elif what != "map":
		return
	close(peer)
	p.act = ""
	p.input = Vector2.ZERO
	views[peer] = {"key": key, "name": p.name, "write": false, "tool": "", "dirty": false, "told": 0}
	_show(peer)


## Sends the whole picture, with what this survivor may do on it right now.
func _show(peer: int) -> void:
	var view: Dictionary = views[peer]
	var p: Dictionary = w._player_of(peer)
	var i := pen_slot(p)
	var other := writer_of(view.key, peer)
	var cloth: bool = view.key.begins_with("cloth:")
	var sealed: bool = _has_cloth(view.key) and _on_what(view.key).get("sealed", false)
	view.tool = "pen" if i >= 0 else ("snips" if cloth and snips_slot(p) >= 0 else "")
	view.write = view.tool != "" and other == "" and not sealed
	var note := ""
	if sealed:
		note = "Sealed with resin. Nobody can change it."
	elif other != "":
		note = "%s is drawing on it." % other
	elif view.tool == "":
		note = "You need a dipped pen to draw, or snips to cut." if cloth else "You need a dipped pen in your hand to draw."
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
		pics[key] = _blank(key)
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
	var key: String = views[peer].key
	if i < 0 or (_has_cloth(key) and _on_what(key).get("sealed", false)):
		_show(peer)
		return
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
	_mark(peer)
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
	if _has_cloth(key) and _on_what(key).get("sealed", false):
		return
	_picture(key).wipe()
	_mark(peer)
	for other in _viewers(key):
		_show(other)


## Closes this peer's screen. Whoever else looks at the same picture may now get to draw.
func close(peer: int, msg := "") -> void:
	if not views.has(peer):
		return
	var view: Dictionary = views[peer]
	_tell_rev(view)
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
	var ms := Time.get_ticks_msec()
	var passed := clampf((ms - _last_ms) / 1000.0, 0.0, 1.0)
	_last_ms = ms
	for peer in wanted.keys():
		allow[peer] = minf(allow[peer] + passed * T.FLAG_SEND_PER_SEC, T.FLAG_SEND_PER_SEC)
		_send_cloths(peer)
	for peer in views.keys():
		if not views.has(peer):
			continue
		var view: Dictionary = views[peer]
		var p: Dictionary = w._player_of(peer)
		if p.is_empty() or p.name != view.name or p.asleep or p.down:
			close(peer)
			continue
		if not view.key.begins_with("map:"):
			var b := _on_what(view.key)
			if b.is_empty():
				close(peer, "The flag is gone." if view.key.begins_with("cloth:") else "The grave is gone." if view.key.begins_with("grave:") else "The sign is gone.")
				continue
			if p.pos.distance_to(b.pos) > T.INTERACT_RANGE * 1.5:
				close(peer)
				continue
		var has := pen_slot(p) >= 0 if view.tool == "pen" else snips_slot(p) >= 0
		if view.write and not has:
			_show(peer)
		elif view.dirty and ms - view.told >= T.FLAG_REV_EVERY * 1000.0:
			_tell_rev(view)


# --- saving ---------------------------------------------------------------------------

## What goes in the save file. Pictures of signs that are gone are left out.
func to_save() -> Dictionary:
	var out := {}
	for key in pics.keys():
		if (key.begins_with("sign:") and _sign_of(key).is_empty()) or (_has_cloth(key) and not _has_pole(int(key.get_slice(":", 1)))):
			pics.erase(key)
		else:
			out[key] = pics[key].packed()
	return out


func _has_pole(cloth: int) -> bool:
	return w.S.builds.any(func(b): return b.kind in ["flag", "grave_marker"] and b.get("cloth", 0) == cloth)


func from_save(saved: Dictionary) -> void:
	pics.clear()
	for key in saved:
		pics[key] = Picture.new(size_of(key), saved[key])


func clear() -> void:
	for peer in views.keys():
		close(peer)
	pics.clear()
	wanted.clear()


## A player who comes back under another name keeps their map.
func move_map(from: String, to: String) -> void:
	if pics.has("map:" + from) and not pics.has("map:" + to):
		pics["map:" + to] = pics["map:" + from]
		pics.erase("map:" + from)
