extends Node2D
## The island.
## Host: owns the whole game state `S`, simulates it, and broadcasts it ~20x/sec.
## Client: sends keys to the host and draws the latest `S` it received.
## Dedicated server: a host with no local player and nothing drawn (runs headless, always on).
## Solo play is just hosting with nobody else connected.

signal leave(reason: String)

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Forest = preload("res://scripts/forest.gd")
const CanopyShader = preload("res://scripts/canopy.gdshader")
const SkillTree = preload("res://scripts/skill_tree.gd")
const Sk = preload("res://scripts/skills.gd")

# Walking under the trees: the leaves fade in a circle around you (your screen only).
const REVEAL_RADIUS := 100.0      # world units
const REVEAL_EDGE := 28.0
const SAVE_PATH := "user://island.save"

var is_host := false
var dedicated := false
var save_path := SAVE_PATH
var player_key := ""    # client: secret that proves the sleeping body with our name is ours
var show_ip := false
var wanted_name := ""
var my_name := ""
var bot := false
var is_admin := false   # may change the island's time speed (T)
var admins := []        # host only: names allowed to change the time speed (server/admins.txt)

var S := {}             # the whole game state (host: authoritative, client: last snapshot)
var peer_names := {}    # host only: peer id -> player name
var respawn_at := {}    # host only: player name -> real ms when they may start a new survivor
var keys := {}          # host only: player name -> secret key (kept out of the snapshots)

# presentation only
var disp := {}          # name -> smoothed draw position
var walk := {}          # name -> walk animation phase
var bubbles := {}       # name -> {text, until}
var toasts := []        # [{text, until}]
var decor := []
var clock := 0.0
var help_until := 25.0
var ips := ""

var send_timer := 0.0
var last_dir := Vector2.ZERO
var snap_timer := 0.0
var save_timer := 0.0
var spoil_timer := 0.0
var bot_timer := 0.0
var bot_dir := Vector2.ZERO

var cam: Camera2D
var canopy_node: Node2D
var overlay: Node2D
var reveal := 0.0     # 0..1, grows while you stand under the leaves
var hud: Control
var chat: LineEdit
var skill_ui: Control


func setup(host: bool, player_name: String, networked: bool, as_bot := false) -> void:
	is_host = host
	wanted_name = player_name
	show_ip = host and networked
	bot = as_bot


func setup_server(path: String, speed: float) -> void:
	is_host = true
	dedicated = true
	save_path = path
	if speed > 0:
		set_meta("speed_override", speed)


func _ready() -> void:
	if dedicated:
		_load_or_new()
		_load_admins()
		if has_meta("speed_override"):
			S.speed = float(get_meta("speed_override"))
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
		print("[mi] island day %d, time speed x%d, %d survivors on file" % [int(S.time / T.DAY) + 1, int(S.speed), S.players.size()])
		return
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	canopy_node = Node2D.new()
	canopy_node.z_index = 5
	canopy_node.material = ShaderMaterial.new()
	canopy_node.material.shader = CanopyShader
	canopy_node.draw.connect(func(): Art.canopy(canopy_node))
	add_child(canopy_node)
	overlay = Node2D.new()
	overlay.z_index = 6
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	overlay.draw.connect(_draw_overlay)
	add_child(overlay)
	cam = Camera2D.new()
	cam.zoom = Vector2(1.5, 1.5)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 6.0
	add_child(cam)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(_draw_hud)
	layer.add_child(hud)
	chat = LineEdit.new()
	chat.placeholder_text = "Say something... (Enter to send, Esc to cancel)"
	chat.max_length = 70
	chat.anchor_top = 1.0
	chat.anchor_bottom = 1.0
	chat.offset_left = 16
	chat.offset_right = 436
	chat.offset_top = -52
	chat.offset_bottom = -18
	chat.hide()
	chat.text_submitted.connect(_on_chat_submitted)
	layer.add_child(chat)
	skill_ui = SkillTree.new()
	skill_ui.world = self
	layer.add_child(skill_ui)
	decor = Art.make_decor()

	if show_ip:
		var list := []
		for a in IP.get_local_addresses():
			if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254"):
				list.append(a)
		ips = ", ".join(list.slice(0, 2))

	if is_host:
		_load_or_new()
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
		my_name = _join_player(1, wanted_name)
		print("[mi] hosting as ", my_name)
	else:
		multiplayer.connected_to_server.connect(_on_connected)
		multiplayer.connection_failed.connect(_on_connection_failed)
		multiplayer.server_disconnected.connect(_on_server_disconnected)


func _exit_tree() -> void:
	if is_host:
		_save()


func _notification(what: int) -> void:
	if (what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE) and is_host:
		_save()


# =====================================================================
#  Networking glue
# =====================================================================

func _on_connected() -> void:
	srv_hello.rpc_id(1, wanted_name, player_key, T.PROTOCOL)


func _on_connection_failed() -> void:
	leave.emit("Couldn't reach the island. The server may be restarting for an update. Try again in a minute.")


func _on_server_disconnected() -> void:
	if kicked == "":
		leave.emit("Lost connection to the island (the server may have been switched off). Your survivor is asleep there; press Play to wake up.")


func _on_peer_disconnected(id: int) -> void:
	if not peer_names.has(id):
		return
	var p: Dictionary = S.players[peer_names[id]]
	p.asleep = true
	p.peer = 0
	p.input = Vector2.ZERO
	p.act = ""
	_tell_all("%s fell asleep." % p.name)
	print("[mi] ", p.name, " left")
	peer_names.erase(id)


@rpc("any_peer", "call_remote", "reliable")
func srv_hello(want: String, key: String, protocol: int) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	if protocol != T.PROTOCOL:
		cl_kick.rpc_id(id, "Your game is a different version from the island server. Download the latest Monkey Island zip and try again.")
		print("[mi] refused peer ", id, ": protocol ", protocol, " (server has ", T.PROTOCOL, ")")
		get_tree().create_timer(1.0).timeout.connect(func():
			if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
				multiplayer.multiplayer_peer.disconnect_peer(id))
		return
	var nm := _join_player(id, want, key)
	if nm == "":
		var who := want.strip_edges().substr(0, 16)
		var left := int(ceil((respawn_at.get(who, 0) - Time.get_ticks_msec()) / 1000.0))
		cl_kick.rpc_id(id, "You died. You can start a new survivor in %d s." % maxi(left, 1))
		return
	cl_welcome.rpc_id(id, nm, _is_admin(nm))
	print("[mi] ", nm, " joined (peer ", id, ")")


@rpc("any_peer", "call_remote", "unreliable_ordered")
func srv_input(dir: Vector2) -> void:
	if not is_host:
		return
	var p := _player_of(multiplayer.get_remote_sender_id())
	if not p.is_empty():
		p.input = dir.limit_length(1.0)


@rpc("any_peer", "call_remote", "reliable")
func srv_cmd(cmd: String, arg: int) -> void:
	if is_host:
		_on_cmd(multiplayer.get_remote_sender_id(), cmd, arg)


@rpc("any_peer", "call_remote", "reliable")
func srv_chat(msg: String) -> void:
	if is_host:
		_on_chat(multiplayer.get_remote_sender_id(), msg)


@rpc("authority", "call_remote", "unreliable_ordered")
func cl_state(packed: PackedByteArray) -> void:
	var state: Dictionary = bytes_to_var(packed.decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	if S.is_empty():
		print("[mi] got island state: ", state.players.size(), " survivors")
	S = state


@rpc("authority", "call_remote", "reliable")
func cl_welcome(nm: String, admin: bool) -> void:
	my_name = nm
	is_admin = admin
	if nm != wanted_name:
		_toast("Someone else already owns the name %s here, so you're %s." % [wanted_name, nm])
	if admin:
		_toast("You're an island admin: T / Shift+T changes the time speed for everyone.")


var kicked := ""

@rpc("authority", "call_remote", "reliable")
func cl_kick(reason: String) -> void:
	kicked = reason
	leave.emit(reason)


@rpc("authority", "call_remote", "reliable")
func cl_died(msg: String) -> void:
	kicked = msg
	leave.emit(msg)


@rpc("authority", "call_remote", "reliable")
func cl_toast(msg: String) -> void:
	_toast(msg)


@rpc("authority", "call_remote", "reliable")
func cl_bubble(who: String, msg: String) -> void:
	_bubble(who, msg)


# Local player -> host. On the host these call straight in.
func _send_cmd(cmd: String, arg := 0) -> void:
	if is_host:
		_on_cmd(1, cmd, arg)
	else:
		srv_cmd.rpc_id(1, cmd, arg)


func _send_chat(msg: String) -> void:
	if is_host:
		_on_chat(1, msg)
	else:
		srv_chat.rpc_id(1, msg)


# =====================================================================
#  Host: state, save, joining
# =====================================================================

func _new_world() -> Dictionary:
	var palms := []
	for i in T.PALMS.size():
		palms.append(T.PALM_START)
	return {
		"version": T.SAVE_VERSION,
		"time": T.START_HOUR * 3600.0,
		"speed": T.DEFAULT_SPEED,
		"players": {},
		"palms": palms,
		"spring": T.SPRING_START,
		"wreck": T.WRECK_LOOT.duplicate(),
		"stashes": [],
		"corpses": [],
		"legacy": {},
		"ground": [],
		"next_id": 1,
		"food_acc": 0.0,
		"water_acc": 0.0,
	}


func _load_or_new() -> void:
	S = _new_world()
	if not FileAccess.file_exists(save_path):
		return
	var v = str_to_var(FileAccess.get_file_as_string(save_path))
	if v is Dictionary and v.get("version", 0) == T.SAVE_VERSION:
		S = v
		for p in S.players.values():
			p.asleep = true
			p.peer = 0
			p.input = Vector2.ZERO
			p.act = ""
		if not S.has("corpses"):
			S["corpses"] = []
		if not S.has("legacy"):
			S["legacy"] = {}
		keys = S.get("keys", {})
		S.erase("keys")
		print("[mi] loaded island, day ", int(S.time / T.DAY) + 1)


func _save() -> void:
	if S.is_empty():
		return
	# keys live in the save file but never in the snapshots sent to players
	var out := S.duplicate()
	out["keys"] = keys
	var real := ProjectSettings.globalize_path(save_path)
	DirAccess.make_dir_recursive_absolute(real.get_base_dir())
	var f := FileAccess.open(real + ".tmp", FileAccess.WRITE)
	if f:
		f.store_string(var_to_str(out))
		f.close()
		DirAccess.rename_absolute(real + ".tmp", real)   # never leaves a half-written save


func _join_player(peer: int, want: String, key := "") -> String:
	var base := want.strip_edges().substr(0, 16)
	if base == "":
		base = "Survivor"
	# A name is yours if nobody owns it yet, or you hold its key. Otherwise try Name2, Name3...
	var nm := base
	var k := 2
	while not _can_take(nm, key):
		nm = "%s%d" % [base, k]
		k += 1
	if peer != 1 and not S.players.has(nm) and respawn_at.get(nm, 0) > Time.get_ticks_msec():
		return ""   # still in the respawn cooldown: the caller turns this into a message
	if keys.get(nm, "") == "":
		keys[nm] = key
	if S.players.has(nm):
		var p: Dictionary = S.players[nm]
		if not p.asleep and p.peer != peer:
			peer_names.erase(p.peer)   # same owner reconnecting before the old link timed out
		p.asleep = false
		p.peer = peer
		p.input = Vector2.ZERO
		_tell_all("%s woke up." % nm)
	else:
		S.players[nm] = {
			"name": nm,
			"pos": T.SPAWN_POS + Vector2(randf_range(-40, 40), randf_range(-20, 20)),
			"color": T.COLORS[S.players.size() % T.COLORS.size()],
			"hunger": T.START_FOOD, "thirst": T.START_WATER, "hp": 100.0,
			"slots": [null, null],
			"asleep": false, "peer": peer, "input": Vector2.ZERO, "face": 1.0,
			"act": "", "act_t": 0.0, "act_len": 0.0, "act_label": "", "act_target": {},
			"cd": 0.0, "hurt": 0.0, "swing": 0.0, "stash": 0,
			"xp": {},
		}
		var np: Dictionary = S.players[nm]
		if S.legacy.has(nm):   # a respawn: random beach, a quarter of the old skills
			np.xp = S.legacy[nm]
			S.legacy.erase(nm)
			var a: float = T.RESPAWN_ANGLES.pick_random()
			np.pos = Vector2.from_angle(a) * (Art.island_r(a) - T.RESPAWN_EDGE)
			_tell_all("%s washed up on a beach." % nm)
		else:
			_tell_all("%s crawled out of the wreck." % nm)
	peer_names[peer] = nm
	return nm


## Admins may change the time speed. The local player on your own island always can.
## On the server: a name listed in server/admins.txt, and only once that name is tied
## to a secret key (so nobody else can play under it).
func _is_admin(nm: String, peer := 0) -> bool:
	if peer == 1 and not dedicated:
		return true
	return nm in admins and keys.get(nm, "") != ""


func _load_admins() -> void:
	admins.clear()
	for path in ["res://server/admins.txt", save_path.get_base_dir().path_join("admins.txt")]:
		if not FileAccess.file_exists(path):
			continue
		for line in FileAccess.get_file_as_string(path).split("\n"):
			var nm := line.strip_edges()
			if nm != "" and not nm.begins_with("#") and nm not in admins:
				admins.append(nm)
	if not admins.is_empty():
		print("[mi] admins: ", ", ".join(admins))


func _can_take(nm: String, key: String) -> bool:
	var owner_key: String = keys.get(nm, "")
	if owner_key != "":   # a name stays tied to its key, even after that survivor died
		return owner_key == key
	if not S.players.has(nm):
		return true
	return S.players[nm].asleep   # old saves / local players: first come


func _player_of(peer: int) -> Dictionary:
	if peer == 0:
		peer = 1
	if not peer_names.has(peer):
		return {}
	return S.players.get(peer_names[peer], {})


func _tell(p: Dictionary, msg: String) -> void:
	if p.asleep or p.peer == 0:
		return
	if p.peer == 1:
		_toast(msg)
	else:
		cl_toast.rpc_id(p.peer, msg)


func _tell_all(msg: String) -> void:
	for p in S.players.values():
		_tell(p, msg)


## Tell everyone within shouting range of p (not p).
func _tell_near(p: Dictionary, msg: String) -> void:
	for q in S.players.values():
		if q.name != p.name and p.pos.distance_to(q.pos) <= T.CHAT_RANGE:
			_tell(q, msg)


## "a coconut", "a big fish", "canned beans"
func _a(kind: String) -> String:
	var l: String = T.ITEMS[kind].label.to_lower()
	return l if l.ends_with("s") else ("an " if l[0] in "aeiou" else "a ") + l


# =====================================================================
#  Host: simulation
# =====================================================================

func _simulate(dt: float) -> void:
	var gdt: float = dt * S.speed
	S.time += gdt
	for p in S.players.values():
		_tick_player(p, dt, gdt)
	_grow(gdt)
	spoil_timer -= dt
	if spoil_timer <= 0:
		spoil_timer = 1.0
		_spoil()
	snap_timer -= dt
	if snap_timer <= 0:
		snap_timer = 1.0 / T.SNAPSHOT_HZ
		if multiplayer.get_peers().size() > 0:
			cl_state.rpc(var_to_bytes(S).compress(FileAccess.COMPRESSION_DEFLATE))
	save_timer += dt
	if save_timer > T.SAVE_EVERY:
		save_timer = 0
		_save()


func _tick_player(p: Dictionary, dt: float, gdt: float) -> void:
	if p.asleep:
		return
	p.cd = maxf(0.0, p.cd - dt)
	p.hurt = maxf(0.0, p.hurt - dt)
	p.swing = maxf(0.0, p.swing - dt)
	var dir: Vector2 = p.input
	if dir.length() > 0.1:
		p.act = ""   # moving cancels whatever you were doing
		p.pos = _clamp_island(p.pos + dir.normalized() * T.MOVE_SPEED * dt)
		if absf(dir.x) > 0.1:
			p.face = signf(dir.x)
	elif p.act != "":
		p.act_t += dt
		if p.act_t >= p.act_len:
			_finish(p)
	# survival runs on world time
	p.hunger = maxf(0.0, p.hunger - T.HUNGER_PER_DAY / T.DAY * gdt)
	p.thirst = maxf(0.0, p.thirst - T.THIRST_PER_DAY / T.DAY * gdt)
	var empty := int(p.hunger <= 0.0) + int(p.thirst <= 0.0)
	if empty > 0:
		p.hp -= T.STARVE_HP_PER_DAY / T.DAY * gdt * empty
	elif p.hunger > T.REGEN_ABOVE and p.thirst > T.REGEN_ABOVE:
		p.hp = minf(100.0, p.hp + T.REGEN_HP_PER_DAY / T.DAY * gdt)
	if p.hp <= 0:
		_die(p, "hunger and thirst")


func _clamp_island(pos: Vector2) -> Vector2:
	var max_r := Art.island_r(pos.angle()) - 26.0
	if pos.length() > max_r:
		return pos.normalized() * max_r
	return pos


func _grow(gdt: float) -> void:
	var awake := 0
	for p in S.players.values():
		if not p.asleep:
			awake += 1
	# supply formula: per day = awake players * daily need * season multiplier
	S.food_acc += awake * T.HUNGER_PER_DAY * T.SEASON_MULT / T.DAY * gdt
	var per_nut: float = T.ITEMS.coconut.food
	while S.food_acc >= per_nut:
		S.food_acc -= per_nut
		var open := []
		for i in S.palms.size():
			if S.palms[i] < T.PALM_MAX:
				open.append(i)
		if not open.is_empty():
			S.palms[open.pick_random()] += 1
	S.water_acc += awake * T.THIRST_PER_DAY * T.SEASON_MULT / T.DAY * gdt
	while S.water_acc >= T.SPRING_SIP:
		S.water_acc -= T.SPRING_SIP
		S.spring = mini(T.SPRING_MAX, S.spring + 1)


## World seconds this item keeps before it rots (0 = never).
func _shelf_life(it: Dictionary) -> float:
	return T.ITEMS[it.type].spoil_days * T.DAY * float(it.get("keep", 1.0))


func _rotten(it) -> bool:
	if it == null:
		return false
	var life := _shelf_life(it)
	return life > 0.0 and S.time - it.born > life


func _spoil() -> void:
	for p in S.players.values():
		for i in 2:
			if _rotten(p.slots[i]):
				_tell(p, "Your %s went rotten. Yuck." % T.ITEMS[p.slots[i].type].label.to_lower())
				p.slots[i] = null
	for st in S.stashes:
		st.items = st.items.filter(func(it): return not _rotten(it))
	S.ground = S.ground.filter(func(g): return not _rotten(g.item))
	S.corpses = S.corpses.filter(func(c): return S.time - c.died < T.CORPSE_DAYS * T.DAY)


func _new_item(kind: String) -> Dictionary:
	return {"type": kind, "born": S.time}


func _free_slot(p: Dictionary) -> int:
	for i in 2:
		if p.slots[i] == null:
			return i
	return -1


func _held_slot(p: Dictionary) -> int:
	for i in 2:
		if p.slots[i] != null:
			return i
	return -1


func _drop_at(pos: Vector2, it: Dictionary) -> void:
	S.ground.append({"id": S.next_id, "pos": pos + Vector2(randf_range(-14, 14), randf_range(-8, 8)), "item": it})
	S.next_id += 1


## Permanent death. The survivor is gone for good: skills, XP and name-bound body are
## deleted. Their items drop where they fell and a corpse marks the spot (others can loot).
## The player has to start a new survivor from the menu.
func _die(p: Dictionary, cause: String) -> void:
	for i in 2:
		if p.slots[i] != null:
			_drop_at(p.pos, p.slots[i])
			p.slots[i] = null
	S.corpses.append({"id": S.next_id, "name": p.name, "pos": p.pos, "color": p.color, "died": S.time})
	S.next_id += 1
	var peer: int = p.peer
	var msg := "You died: %s. Your skills are gone for good. Press Play to start a new survivor." % cause
	if peer != 0:
		peer_names.erase(peer)
		if peer == 1 and not dedicated:
			leave.emit.call_deferred(msg)
		else:
			cl_died.rpc_id(peer, msg)
	# the next survivor with this name keeps a small part of the skills (the pain, not the wipe)
	var kept := {}
	for id in p.get("xp", {}):
		var v := int(float(p.xp[id]) * T.KEEP_XP)
		if v > 0:
			kept[id] = v
	S.legacy[p.name] = kept
	respawn_at[p.name] = Time.get_ticks_msec() + int(T.RESPAWN_COOLDOWN * 1000.0)
	S.players.erase(p.name)   # keys[p.name] stays, so only the same player can reuse the name
	_tell_all("%s died (%s)." % [p.name, cause])
	print("[mi] ", p.name, " died: ", cause)


## What's the closest thing this position could interact with? Shared by host
## (to act) and every client (to show the "[E] ..." hint).
func find_target(pos: Vector2) -> Dictionary:
	var best := {}
	var bd: float = T.INTERACT_RANGE
	for g in S.ground:
		var d := pos.distance_to(g.pos)
		if d < bd:
			bd = d
			best = {"kind": "ground", "id": g.id}
	for st in S.stashes:
		var d := pos.distance_to(st.pos)
		if d < bd:
			bd = d
			best = {"kind": "stash", "id": st.id}
	for i in T.PALMS.size():
		var d := pos.distance_to(T.PALMS[i])
		if d < bd:
			bd = d
			best = {"kind": "palm", "id": i}
	var dw := pos.distance_to(T.WRECK_POS)
	if dw < bd + 40.0:   # the wreck is big
		bd = dw - 40.0
		best = {"kind": "wreck", "id": 0}
	var ds := pos.distance_to(T.SPRING_POS)
	if ds < bd + 30.0:
		bd = ds - 30.0
		best = {"kind": "spring", "id": 0}
	if pos.distance_to(T.FISH_SPOT) < bd:
		best = {"kind": "fish", "id": 0}
	return best


## Your level in a skill (0 if you never trained it).
func level(p: Dictionary, id: String) -> int:
	return Sk.level_of(int(p.get("xp", {}).get(id, 0)))


## The closest awake survivor you could hand something to.
func give_target(p: Dictionary) -> Dictionary:
	var best := {}
	var bd: float = T.GIVE_RANGE
	for q in S.players.values():
		if q.name == p.name or q.asleep:
			continue
		var d: float = p.pos.distance_to(q.pos)
		if d < bd:
			bd = d
			best = q
	return best


func _find_by_id(list: Array, id: int) -> Dictionary:
	for e in list:
		if e.id == id:
			return e
	return {}


func _start(p: Dictionary, kind: String, secs: float, label: String, target := {}) -> void:
	p.act = kind
	p.act_t = 0.0
	p.act_len = secs
	p.act_label = label
	p.act_target = target


func _on_cmd(peer: int, cmd: String, arg: int) -> void:
	var p := _player_of(peer)
	if p.is_empty() or p.asleep:
		return
	match cmd:
		"attack":
			_attack(p)
		"drop":
			var i := _held_slot(p)
			if i >= 0:
				_drop_at(p.pos, p.slots[i])
				p.slots[i] = null
		"use":
			var i := clampi(arg, 0, 1)
			var it = p.slots[i]
			if it == null:
				_tell(p, "Slot %d is empty." % (i + 1))
			else:
				var drink: bool = T.ITEMS[it.type].water > T.ITEMS[it.type].food
				_start(p, "eat", T.TIME_EAT, "Drinking" if drink else "Eating", {"slot": i})
		"interact":
			var t := find_target(p.pos)
			if t.is_empty():
				return
			if t.kind != "spring" and _free_slot(p) < 0:
				_tell(p, "Your hands are full! (2 slots) Eat something, drop (Q) or store (R).")
				return
			match t.kind:
				"ground": _start(p, "ground", T.TIME_GROUND, "Picking up", t)
				"palm":
					if S.palms[t.id] <= 0:
						_tell(p, "No coconuts on this palm right now.")
					else:
						_start(p, "palm", T.TIME_PICK, "Climbing palm", t)
				"wreck":
					if _wreck_left() <= 0:
						_tell(p, "The wreck has been picked clean.")
					else:
						_start(p, "wreck", T.TIME_SEARCH, "Searching wreck", t)
				"spring":
					if S.spring <= 0:
						_tell(p, "The spring is just mud right now. It refills slowly.")
					else:
						_start(p, "spring", T.TIME_SPRING, "Drinking", t)
				"fish":
					_start(p, "fish", Sk.fish_time(T.FISH_TIME, level(p, "fishing")), "Fishing", t)
				"stash":
					var st := _find_by_id(S.stashes, t.id)
					if st.items.is_empty():
						_tell(p, "This stash is empty.")
					else:
						_start(p, "take", T.TIME_TAKE, "Rummaging", t)
		"store":
			var t := find_target(p.pos)
			if t.get("kind", "") != "stash":
				_tell(p, "Stand next to a stash to store things.")
				return
			if _held_slot(p) < 0:
				_tell(p, "You're not holding anything.")
				return
			var st := _find_by_id(S.stashes, t.id)
			if st.items.size() >= T.STASH_SLOTS:
				_tell(p, "That stash is full.")
				return
			_start(p, "store", T.TIME_STORE, "Storing", t)
		"give":
			var i := _held_slot(p)
			if i < 0:
				_tell(p, "You're not holding anything to give.")
				return
			var q := give_target(p)
			if q.is_empty():
				_tell(p, "Nobody close enough to hand it to.")
				return
			if _free_slot(q) < 0:
				_tell(p, "%s's hands are full." % q.name)
				return
			_start(p, "give", T.TIME_GIVE, "Giving to %s" % q.name, {"to": q.name, "slot": i})
			_tell(q, "%s is handing you %s..." % [p.name, _a(p.slots[i].type)])
		"build":
			if not _find_by_id(S.stashes, p.stash).is_empty():
				_tell(p, "You already have a stash. (One each for now.)")
				return
			if not _clear_spot(p.pos):
				_tell(p, "Too close to something. Find an open spot.")
				return
			_start(p, "build", T.TIME_BUILD, "Building stash")
		"speed":
			if not _is_admin(p.name, peer):
				_tell(p, "Only an island admin can change the time speed.")
				return
			var i := T.SPEEDS.find(S.speed)
			var step := -1 if arg < 0 else 1
			if i < 0:
				i = T.SPEEDS.find(T.DEFAULT_SPEED)
			S.speed = T.SPEEDS[(i + step + T.SPEEDS.size()) % T.SPEEDS.size()]
			_tell_all("%s set time to x%d." % [p.name, int(S.speed)])
			print("[mi] speed x%d set by %s" % [int(S.speed), p.name])


func _clear_spot(pos: Vector2) -> bool:
	if pos.distance_to(T.WRECK_POS) < T.STASH_GAP + 50 or pos.distance_to(T.SPRING_POS) < T.STASH_GAP + 30:
		return false
	for q in T.PALMS:
		if pos.distance_to(q) < T.STASH_GAP:
			return false
	for st in S.stashes:
		if pos.distance_to(st.pos) < T.STASH_GAP:
			return false
	return true


func _wreck_left() -> int:
	var n := 0
	for k in S.wreck:
		n += S.wreck[k]
	return n


func _finish(p: Dictionary) -> void:
	var kind: String = p.act
	var t: Dictionary = p.act_target
	p.act = ""
	var slot := _free_slot(p)
	match kind:
		"ground":
			var g := _find_by_id(S.ground, t.id)
			if g.is_empty() or slot < 0:
				_tell(p, "Someone got there first.")
				return
			p.slots[slot] = g.item
			S.ground.erase(g)
		"palm":
			if S.palms[t.id] <= 0 or slot < 0:
				_tell(p, "No coconuts left up there.")
				return
			S.palms[t.id] -= 1
			p.slots[slot] = _new_item("coconut")
			_tell(p, "Got a coconut!")
		"wreck":
			var kinds := []
			for k in S.wreck:
				for n in S.wreck[k]:
					kinds.append(k)
			if kinds.is_empty() or slot < 0:
				_tell(p, "Nothing left in there.")
				return
			var k: String = kinds.pick_random()
			S.wreck[k] -= 1
			p.slots[slot] = _new_item(k)
			_tell(p, "Found: %s! (%d things left in the wreck)" % [T.ITEMS[k].label, _wreck_left()])
		"fish":
			if slot < 0:
				_tell(p, "Your hands are full.")
				return
			var lv := level(p, "fishing")
			if randf() >= Sk.fish_chance(T.FISH_CHANCE, lv):
				_tell(p, "Nothing bit. Press E to cast again.")
				return
			var fish_kind := "big_fish" if randf() < Sk.big_fish_chance(lv) else "fish"
			var it := _new_item(fish_kind)
			if Sk.fish_keep(lv) != 1.0:
				it["keep"] = Sk.fish_keep(lv)
			p.slots[slot] = it
			if not p.has("xp"):
				p["xp"] = {}
			var lv_change := Sk.add_xp(p.xp, "fishing", T.FISH_XP)
			_tell(p, "%s! +%d Fishing XP" % ["A big fish" if fish_kind == "big_fish" else "Caught a fish", T.FISH_XP])
			if lv_change[1] > lv_change[0]:
				var d: Array = Sk.SKILLS.fishing.levels[lv_change[1] - 1]
				_tell(p, "Fishing level %d!  %s: %s" % [lv_change[1], d[1], d[2]])
				_tell_near(p, "%s reached Fishing %d." % [p.name, lv_change[1]])
			print("[mi] fish %s %s (Fishing %d)" % [p.name, fish_kind, lv_change[1]])
		"give":
			var q: Dictionary = S.players.get(t.to, {})
			var it = p.slots[t.slot]
			if it == null:
				return
			if q.is_empty() or q.asleep or p.pos.distance_to(q.pos) > T.GIVE_RANGE * 1.5:
				_tell(p, "%s walked away." % t.to)
				return
			var qs := _free_slot(q)
			if qs < 0:
				_tell(p, "%s's hands are full." % q.name)
				return
			q.slots[qs] = it
			p.slots[t.slot] = null
			_tell(p, "You gave %s %s." % [q.name, _a(it.type)])
			_tell(q, "%s gave you %s." % [p.name, _a(it.type)])
			print("[mi] give %s -> %s %s" % [p.name, q.name, it.type])
		"spring":
			if S.spring <= 0:
				_tell(p, "The spring ran dry.")
				return
			S.spring -= 1
			p.thirst = minf(100.0, p.thirst + T.SPRING_SIP)
		"take":
			var st := _find_by_id(S.stashes, t.id)
			if st.is_empty() or st.items.is_empty() or slot < 0:
				_tell(p, "Nothing to take.")
				return
			p.slots[slot] = st.items.pop_front()
		"store":
			var st := _find_by_id(S.stashes, t.id)
			var i := _held_slot(p)
			if st.is_empty() or i < 0 or st.items.size() >= T.STASH_SLOTS:
				return
			st.items.append(p.slots[i])
			p.slots[i] = null
		"eat":
			var it = p.slots[t.slot]
			if it == null:
				return
			p.hunger = minf(100.0, p.hunger + T.ITEMS[it.type].food)
			p.thirst = minf(100.0, p.thirst + T.ITEMS[it.type].water)
			p.slots[t.slot] = null
		"build":
			var st := {"id": S.next_id, "pos": p.pos, "owner": p.name, "items": []}
			S.next_id += 1
			S.stashes.append(st)
			p.stash = st.id
			_tell(p, "Stash built. Press R next to it to store. Anyone can open it...")


func _attack(p: Dictionary) -> void:
	if p.cd > 0:
		return
	p.cd = T.ATTACK_COOLDOWN
	p.swing = 0.25
	var target := {}
	var bd: float = T.ATTACK_RANGE
	for q in S.players.values():
		if q.name == p.name or q.asleep:
			continue
		var d: float = p.pos.distance_to(q.pos)
		if d < bd:
			bd = d
			target = q
	if target.is_empty():
		return
	target.hp -= T.ATTACK_DAMAGE
	target.hurt = 0.3
	var push: Vector2 = (target.pos - p.pos).normalized()
	if push == Vector2.ZERO:
		push = Vector2(p.face, 0)
	target.pos = _clamp_island(target.pos + push * T.KNOCKBACK)
	if target.act != "":
		target.act = ""
		_tell(target, "%s hit you! Your %s was interrupted." % [p.name, String(target.act_label).to_lower()])
	else:
		_tell(target, "%s hit you!" % p.name)
	if target.hp <= 0:
		_tell(p, "You killed %s." % target.name)
		_die(target, "killed by %s" % p.name)


func _on_chat(peer: int, msg: String) -> void:
	var p := _player_of(peer)
	msg = msg.strip_edges().substr(0, 70)
	if p.is_empty() or p.asleep or msg == "":
		return
	print("[mi] chat ", p.name, ": ", msg)
	for q in S.players.values():
		if q.asleep or q.peer == 0 or p.pos.distance_to(q.pos) > T.CHAT_RANGE:
			continue
		if q.peer == 1:
			_bubble(p.name, msg)
		else:
			cl_bubble.rpc_id(q.peer, p.name, msg)


# =====================================================================
#  Everyone: input, presentation
# =====================================================================

func _toast(msg: String) -> void:
	toasts.append({"text": msg, "until": clock + 4.0})
	if toasts.size() > 4:
		toasts.pop_front()


func _bubble(who: String, msg: String) -> void:
	bubbles[who] = {"text": msg, "until": clock + 6.0}


func _physics_process(dt: float) -> void:
	if is_host and not S.is_empty():
		_simulate(dt)
	if dedicated:
		return
	var dir := Vector2.ZERO
	if not chat.has_focus() and not skill_ui.visible:
		dir.x = float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		dir.y = float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
	if bot:
		dir = _bot_think(dt)
	if is_host:
		var me := _player_of(1)
		if not me.is_empty():
			me.input = dir
	elif my_name != "":
		send_timer -= dt
		if dir != last_dir or send_timer <= 0:
			srv_input.rpc_id(1, dir)
			last_dir = dir
			send_timer = 0.15


func _bot_think(dt: float) -> Vector2:
	# test helper: wander, poke at things, chat
	bot_timer -= dt
	if bot_timer <= 0 and my_name != "":
		bot_timer = randf_range(0.8, 2.0)
		bot_dir = Vector2.from_angle(randf() * TAU) if randf() < 0.6 else Vector2.ZERO
		match randi() % 4:
			0: _send_cmd("interact")
			1: _send_cmd("attack")
			2: _send_chat("hello from %s" % my_name)
	return bot_dir


func _unhandled_input(event: InputEvent) -> void:
	if dedicated or not (event is InputEventKey and event.pressed and not event.echo):
		return
	var k: Key = event.physical_keycode
	match k:
		KEY_E: _send_cmd("interact")
		KEY_R: _send_cmd("store")
		KEY_1: _send_cmd("use", 0)
		KEY_2: _send_cmd("use", 1)
		KEY_Q: _send_cmd("drop")
		KEY_B: _send_cmd("build")
		KEY_G: _send_cmd("give")
		KEY_F, KEY_SPACE: _send_cmd("attack")
		KEY_T:
			if is_host or is_admin:
				_send_cmd("speed", -1 if event.shift_pressed else 1)
			else:
				_toast("Only island admins can change the time speed.")
		KEY_K: skill_ui.toggle()
		KEY_H: help_until = clock + 25.0 if help_until < clock else 0.0
		KEY_ENTER, KEY_KP_ENTER:
			if event.alt_pressed:
				return # Godot 4.8: Alt+Enter is the built-in fullscreen toggle, don't also open chat
			chat.show()
			chat.grab_focus()
		KEY_ESCAPE:
			leave.emit("")
		_: return
	get_viewport().set_input_as_handled()


func _on_chat_submitted(msg: String) -> void:
	if msg.strip_edges() != "":
		_send_chat(msg)
	chat.text = ""
	chat.release_focus()
	chat.hide()


func _input(event: InputEvent) -> void:
	if chat.visible and event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		chat.text = ""
		chat.release_focus()
		chat.hide()
		get_viewport().set_input_as_handled()


func _process(dt: float) -> void:
	clock += dt
	if dedicated:
		return
	if not S.is_empty():
		var k := 1.0 - exp(-14.0 * dt)
		for nm in S.players:
			var target: Vector2 = S.players[nm].pos
			var cur: Vector2 = disp.get(nm, target)
			var nxt := target if cur.distance_to(target) > 200 else cur.lerp(target, k)
			walk[nm] = walk.get(nm, 0.0) + (cur.distance_to(nxt) * 0.25)
			disp[nm] = nxt
		if disp.has(my_name):
			cam.position = disp[my_name]
			var inside := Art.under_canopy(disp[my_name])
			reveal = move_toward(reveal, 1.0 if inside else 0.0, dt * 3.0)
			var mat: ShaderMaterial = canopy_node.material
			mat.set_shader_parameter("player_px", (disp[my_name] + Vector2(0, -16) - Forest.ORIGIN) / Forest.UNIT)
			mat.set_shader_parameter("radius", REVEAL_RADIUS / Forest.UNIT * reveal)
			mat.set_shader_parameter("edge", REVEAL_EDGE / Forest.UNIT * reveal + 0.01)
	toasts = toasts.filter(func(x): return x.until > clock)
	queue_redraw()
	overlay.queue_redraw()
	hud.queue_redraw()


func _draw() -> void:
	if dedicated:
		return
	Art.island(self, clock, decor)
	if S.is_empty():
		return
	Art.spring(self, T.SPRING_POS, S.spring, clock)
	Art.jetty(self, T.FISH_SPOT, T.FISH_WATER, clock)
	for c in S.corpses:
		Art.survivor(self, c.pos, c.color, 1.0, true, 0.0, 0.0, false, 0.0, clock, true)
		Art.text(self, c.pos + Vector2(0, -30), c.name + " (died)", 11, Color(1, 1, 1, 0.8))
	for g in S.ground:
		Art.ellipse(self, g.pos + Vector2(0, 7), 7, 3, Art.SHADOW)
		Art.item(self, g.pos, g.item.type)
	# y-sorted props and survivors
	var things := []
	for i in T.PALMS.size():
		things.append([T.PALMS[i].y, "palm", i])
	for i in Forest.TREES.size():
		things.append([Forest.TREES[i][0].y, "tree", i])
	things.append([T.WRECK_POS.y + 20, "wreck", 0])
	for st in S.stashes:
		things.append([st.pos.y, "stash", st])
	for nm in S.players:
		things.append([disp.get(nm, S.players[nm].pos).y, "player", nm])
	things.sort_custom(func(a, b): return a[0] < b[0])
	for th in things:
		match th[1]:
			"palm": Art.palm(self, T.PALMS[th[2]], S.palms[th[2]], clock)
			"tree":
				var mine: Vector2 = disp.get(my_name, Vector2(99999, 99999))
				Art.tree_trunk(self, th[2], Art.trunk_rect(th[2]).grow(4).has_point(mine + Vector2(0, -16)))
			"wreck": Art.wreck(self, T.WRECK_POS, _wreck_left(), clock)
			"stash": Art.stash(self, th[2].pos, th[2].owner, th[2].items.size())
			"player":
				var p: Dictionary = S.players[th[2]]
				var moving: bool = p.input.length() > 0.1 and not p.asleep
				Art.survivor(self, disp.get(th[2], p.pos), p.color, p.face, p.asleep, p.hurt, walk.get(th[2], 0.0), moving, p.swing, clock)
				if p.act == "fish":
					Art.fishing_line(self, disp.get(th[2], p.pos), T.FISH_WATER, p.act_t / p.act_len, clock)


## Is this survivor hidden from me by the leaves? Under the trees you only see
## people inside your own see-through circle.
func _hidden_from_me(nm: String) -> bool:
	if nm == my_name:
		return false
	var pos: Vector2 = disp.get(nm, S.players[nm].pos)
	if not Art.under_canopy(pos + Vector2(0, -16)):
		return false
	var mine: Vector2 = disp.get(my_name, Vector2(99999, 99999))
	return mine.distance_to(pos) > REVEAL_RADIUS * reveal + 6.0


## Drawn above the leaves: the interact arrow, names, action bars, chat bubbles.
func _draw_overlay() -> void:
	if S.is_empty():
		return
	var ci := overlay
	# what you'd interact with
	var me: Dictionary = S.players.get(my_name, {})
	if not me.is_empty() and me.act == "":
		var t := find_target(me.pos)
		if not t.is_empty():
			var at := _target_pos(t) + Vector2(0, -8 + sin(clock * 5.0) * 3.0)
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-6, -10), at + Vector2(6, -10), at]), Color(1, 1, 1, 0.9))
	# labels on top of everything
	for nm in S.players:
		var p: Dictionary = S.players[nm]
		if _hidden_from_me(nm):
			continue
		var head: Vector2 = disp.get(nm, p.pos) + Vector2(0, -40)
		Art.text(ci, head, nm + (" (asleep)" if p.asleep else ""), 10, Color.WHITE)
		if p.act != "":
			var w := 40.0
			var r := Rect2(head + Vector2(-w / 2, -22), Vector2(w, 6))
			Art.round_rect(ci, r.grow(1.5), Color(0, 0, 0, 0.5), 4)
			Art.round_rect(ci, Rect2(r.position, Vector2(w * clampf(p.act_t / p.act_len, 0, 1), 6)), Color("ffd166"), 3)
			Art.text(ci, head + Vector2(0, -26), p.act_label + "...", 9, Color("fff3c4"))
		if bubbles.has(nm) and bubbles[nm].until > clock:
			Art.bubble(ci, head + Vector2(0, -12 - (26 if p.act != "" else 0)), bubbles[nm].text)


func _target_pos(t: Dictionary) -> Vector2:
	match t.kind:
		"ground": return _find_by_id(S.ground, t.id).get("pos", Vector2.ZERO)
		"stash": return _find_by_id(S.stashes, t.id).get("pos", Vector2.ZERO) + Vector2(0, -44)
		"palm": return T.PALMS[t.id] + Vector2(10, -88)
		"wreck": return T.WRECK_POS + Vector2(0, -36)
		"spring": return T.SPRING_POS + Vector2(0, -32)
		"fish": return T.FISH_SPOT + Vector2(0, -26)
	return Vector2.ZERO


func _hint(me: Dictionary) -> String:
	if me.act != "":
		return "Move to cancel"
	var h := _target_hint(me)
	var held := _held_slot(me)
	var q := give_target(me)
	if held >= 0 and not q.is_empty():
		var g := "[G] Give %s to %s" % [_a(me.slots[held].type), q.name]
		h = g if h == "" else h + "      " + g
	return h


func _target_hint(me: Dictionary) -> String:
	var t := find_target(me.pos)
	if t.is_empty():
		if _clear_spot(me.pos) and _find_by_id(S.stashes, me.stash).is_empty():
			return "[B] Build your stash here"
		return ""
	match t.kind:
		"ground": return "[E] Pick up %s" % T.ITEMS[_find_by_id(S.ground, t.id).item.type].label
		"palm": return "[E] Pick a coconut (%d up there)" % S.palms[t.id] if S.palms[t.id] > 0 else "No coconuts yet. They regrow over time."
		"wreck": return "[E] Search the wreck (%d things left)" % _wreck_left() if _wreck_left() > 0 else "The wreck is empty."
		"spring": return "[E] Drink from the spring (%d sips)" % S.spring if S.spring > 0 else "The spring is dry. It refills slowly."
		"stash": return "[E] Take   [R] Store"
		"fish":
			var lv := level(me, "fishing")
			return "[E] Fish   (Fishing %d: %d s a cast, %d%% catch)" % [lv, roundi(Sk.fish_time(T.FISH_TIME, lv)), roundi(Sk.fish_chance(T.FISH_CHANCE, lv) * 100)]
	return ""


# =====================================================================
#  HUD
# =====================================================================

func _draw_hud() -> void:
	var size := hud.size
	if S.is_empty() or not S.players.has(my_name):
		Art.text(hud, size / 2.0, "Paddling to the island...", 22, Color.WHITE)
		return
	var me: Dictionary = S.players[my_name]

	# needs
	Art.round_rect(hud, Rect2(14, 14, 250, 92), Color(0.1, 0.15, 0.2, 0.55), 10)
	_bar(Vector2(30, 34), me.hunger, Color("f0a23b"), "food")
	_bar(Vector2(30, 60), me.thirst, Color("4fb3ff"), "water")
	_bar(Vector2(30, 86), me.hp, Color("ff5d73"), "heart")

	# clock & speed
	var hours: float = fmod(S.time, T.DAY) / 3600.0
	var clock_s := "Day %d   %02d:%02d" % [int(S.time / T.DAY) + 1, int(hours), int(fmod(hours * 60.0, 60.0))]
	Art.round_rect(hud, Rect2(size.x - 244, 14, 230, 58 + (22 if show_ip else 0)), Color(0.1, 0.15, 0.2, 0.55), 10)
	Art.text(hud, Vector2(size.x - 129, 38), clock_s, 18, Color.WHITE)
	Art.text(hud, Vector2(size.x - 129, 60), "Time speed x%d%s" % [int(S.speed), "  (T)" if is_host or is_admin else ""], 13, Color("ffe7a3"))
	if show_ip:
		Art.text(hud, Vector2(size.x - 129, 82), "Friends join: " + (ips if ips != "" else "your IP"), 12, Color("b8f0ff"))

	# hands
	var base := Vector2(size.x / 2.0 - 74, size.y - 92)
	for i in 2:
		var r := Rect2(base + Vector2(i * 80, 0), Vector2(68, 68))
		Art.round_rect(hud, r, Color(1, 0.97, 0.9, 0.9), 12, Color("c9a46b"), 3)
		Art.text(hud, r.position + Vector2(10, 16), str(i + 1), 13, Color("8a6a3a"), Color(0, 0, 0, 0))
		var it = me.slots[i]
		if it != null:
			Art.item(hud, r.get_center() + Vector2(0, -2), it.type, 2.6)
			var label: String = T.ITEMS[it.type].label
			var life := _shelf_life(it)
			if life > 0 and S.time - it.born > life * 0.66:
				label += " (going off)"
			Art.text(hud, r.position + Vector2(34, 84), label, 11, Color.WHITE)
	Art.text(hud, base + Vector2(74, -12), "[1]/[2] eat/drink   [Q] drop   [G] give   [K] skills", 11, Color(1, 1, 1, 0.75))

	# context hint
	var hint := _hint(me)
	if hint != "":
		Art.text(hud, Vector2(size.x / 2.0, size.y - 130), hint, 17, Color("fff3c4"))

	# stash contents when standing next to one
	var t := find_target(me.pos)
	if t.get("kind", "") == "stash":
		var st := _find_by_id(S.stashes, t.id)
		var w := 30.0 * T.STASH_SLOTS + 16
		var r := Rect2(Vector2(size.x / 2.0 - w / 2, size.y - 196), Vector2(w, 44))
		Art.round_rect(hud, r, Color(0.35, 0.22, 0.1, 0.8), 8)
		for i in T.STASH_SLOTS:
			var c := r.position + Vector2(23 + i * 30, 22)
			hud.draw_circle(c, 12, Color(1, 1, 1, 0.12))
			if i < st.items.size():
				Art.item(hud, c, st.items[i].type, 1.3)

	# toasts
	var y := 130.0
	for tt in toasts:
		Art.text(hud, Vector2(size.x / 2.0, y), tt.text, 16, Color.WHITE, Color(0.1, 0.1, 0.2, 0.8))
		y += 24

	# help
	if help_until > clock:
		var lines := [
			"WASD / arrows  move",
			"E  interact (pick, search, drink, take, fish)",
			"1 / 2  eat or drink what's in that hand",
			"R  store in stash     B  build your stash",
			"Q  drop     G  give to the nearest survivor",
			"F / Space  hit",
			"Enter  talk (only people nearby hear you)",
			"K  skills",
			"T  time speed (admins)     H  this help     Esc  menu",
		]
		var r := Rect2(14, 118, 330, 22 + lines.size() * 19)
		Art.round_rect(hud, r, Color(0.1, 0.15, 0.2, 0.55), 10)
		for i in lines.size():
			hud.draw_string(ThemeDB.fallback_font, r.position + Vector2(14, 24 + i * 19), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)


func _bar(at: Vector2, value: float, col: Color, icon: String) -> void:
	match icon:
		"food": Art.icon_food(hud, at)
		"water": Art.icon_water(hud, at)
		"heart": Art.icon_heart(hud, at)
	var r := Rect2(at + Vector2(18, -8), Vector2(190, 16))
	Art.round_rect(hud, r, Color(0, 0, 0, 0.35), 8)
	if value > 0.5:
		Art.round_rect(hud, Rect2(r.position, Vector2(maxf(16, r.size.x * value / 100.0), 16)), col, 8)
	Art.text(hud, r.get_center() + Vector2(0, 5), str(int(ceilf(value))), 12, Color.WHITE)
