extends SceneTree
## One stage run of the bots on a fresh small test island, as fast as the PC allows:
##   godot --headless --path . -s res://tools/bot_stages.gd -- --bots 4 --seed 1 --days 3 --out result.json [--near]
## Writes a JSON report. Not part of tools/check.py. Use a throwaway user folder (APPDATA) so no real save is touched.
## --near makes every bot think as often as with a player close (3 a second).

const World = preload("res://scripts/world.gd")
const Bots = preload("res://scripts/bots/bots.gd")
const Traps = preload("res://scripts/traps.gd")
const T = preload("res://scripts/tune.gd")

const DT := 1.0 / 60.0

var w


func _arg(key: String, fallback: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(key)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else fallback


func _initialize() -> void:
	_run.call_deferred()


func _world_state() -> Dictionary:
	var share: float = w._mat_share()
	var mats := {}
	var total := {}
	var wide: bool = not w.map.sector.is_empty()
	var inside := {}   # a wide island: only what is inside the line, and no list of materials (it takes too long)
	var water := {}
	if wide:
		for th in w.map.usable:
			if th.has("key") and w.map.inside(th.stand):
				inside[th.key] = true
		inside[w.map.lake_key] = true
	for s in ([] if wide else w.spots_near(w.map.bounds.get_center(), 1.0e5)):
		total[s.item] = total.get(s.item, 0) + 1
		if s.ready:
			mats[s.item] = mats.get(s.item, 0) + 1
	var food_spots := 0
	var bare := 0
	var water_dry := 0
	for key in w.map.stocks:
		if wide and not inside.has(key):
			continue
		if w.map.stocks[key].res == "water":
			water_dry += int(w.stock_left(key) <= 0)
			water[key] = w.stock_left(key)
		else:
			food_spots += 1
			bare += int(w.stock_left(key) <= 0)
	var loose := 0
	var kinds := {}
	for g in w.S.ground:
		loose += int(g.item.type != "empty_can")
		kinds[g.item.type] = kinds.get(g.item.type, 0) + 1
	return {"food_points": snappedf(w.food_held(), 1.0), "food_limit": snappedf(w.food_limit(), 1.0), "food_spots_bare": bare, "food_spots": food_spots,
		"water_spots_dry": water_dry, "water_left": water, "materials_ready": mats, "materials_spots": total, "things_on_ground": loose, "ground_kinds": kinds, "wreck_left": w._wreck_left(), "share": share}


## How many other bots are within 200 of each, on average: are they crowding?
func _crowding(list: Array) -> float:
	var n := 0
	var live: Array = list.filter(func(b): return b.alive)
	if live.is_empty():
		return 0.0
	for a in live:
		for b in live:
			if a != b and a.body().pos.distance_to(b.body().pos) < 200.0:
				n += 1
	return float(n) / live.size()


func _run() -> void:
	await process_frame
	var n := int(_arg("--bots", "4"))
	var run_seed := int(_arg("--seed", "1"))
	var days := int(_arg("--days", "3"))
	seed(run_seed)
	w = World.new()
	w.island_id = _arg("--island", "small")
	w.setup_server("user://stage.save", float(_arg("--speed", "60")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://stage.save"))
	root.add_child(w)
	w.set_physics_process(false)
	Bots._ensure(w)
	w.bots.seed_base = T.BOT_SEED + run_seed * 100003
	w.bots.think_all_near = OS.get_cmdline_user_args().has("--near")
	var t0 := Time.get_ticks_msec()
	w.bots.set_count(n)
	var setup_ms := Time.get_ticks_msec() - t0

	var per_day := roundi(T.DAY / w.S.speed / DT)
	var steps := per_day * days
	var times := PackedInt32Array()
	times.resize(steps)
	var states: Array = [_world_state()]
	var samples := 0
	var hunger := 0.0
	var thirst := 0.0
	var crowd := 0.0
	var crowd_max := 0.0
	var snap_sum := 0
	var snap_max := 0
	var mem_max := 0
	var trace := _arg("--trace", "")
	var lines := PackedStringArray()
	for i in steps:
		if trace != "" and i % 1800 == 0:   # every half game hour
			for b in w.bots.list:
				var p: Dictionary = b.body()
				if p.is_empty():
					lines.append("%.1fh %s dead" % [i / 3600.0, b.name])
					continue
				lines.append("%.1fh %s hp %d hunger %d thirst %d at %s goal %s (%s) doing %s slots %s" % [i / 3600.0, b.name, p.hp, p.hunger, p.thirst,
					p.pos.round(), b.goal, b.why, b.doing, p.slots.map(func(it): return "-" if it == null else it.type)])
		var a := Time.get_ticks_usec()
		w._simulate(DT)
		times[i] = Time.get_ticks_usec() - a
		if i % 3600 == 3599:   # every game hour
			var snap: int = w.snapshot().size()
			snap_sum += snap
			snap_max = maxi(snap_max, snap)
			mem_max = maxi(mem_max, OS.get_static_memory_usage())
			var c := _crowding(w.bots.list)
			crowd += c
			crowd_max = maxf(crowd_max, c)
			samples += 1
			for b in w.bots.list:
				if b.alive:
					hunger += b.body().hunger
					thirst += b.body().thirst
		if i % per_day == per_day - 1:
			states.append(_world_state())
			print("[stage] bots %d seed %d day %d done, %d alive" % [n, run_seed, (i + 1) / per_day, w.bots.list.filter(func(b): return b.alive).size()])

	var st: Dictionary = w.bots.stats
	var sorted := Array(times)
	sorted.sort()
	var total := 0
	for v in sorted:
		total += v
	var died_names := {}
	var causes := {}
	for d in st.deaths:
		died_names[d.name] = true
		causes[d.cause] = causes.get(d.cause, 0) + 1
	var live_samples := 0
	var goal_total := 0.0
	for g in st.goal_secs:
		goal_total += st.goal_secs[g]
	var goal_share := {}
	for g in st.goal_secs:
		goal_share[g if g != "" else "none"] = snappedf(st.goal_secs[g] / maxf(1.0, goal_total) * 100.0, 0.1)
	var trust_low := 0
	var trust_high := 0
	var grudges := 0
	var records := 0
	for b in w.bots.list:
		for nm in b.mem.people:
			var r: Dictionary = b.mem.person(nm, w.S.time)
			records += 1
			trust_low += int(r.trust < -20.0)
			trust_high += int(r.trust > 20.0)
			grudges += int(r.grudge > 20.0)
	var strange := {}
	for s in st.strange:
		if not strange.has(s.what):
			strange[s.what] = []
		if strange[s.what].size() < 6:
			strange[s.what].append("%.0fs %s: %s" % [s.t, s.name, s.text])
	var live_count: int = w.bots.list.filter(func(b): return b.alive).size()
	# average hunger and thirst over the living, sampled every game hour
	var avg_h := hunger / maxf(1.0, samples * n)
	var avg_t := thirst / maxf(1.0, samples * n)
	var out := {
		"bots": n, "seed": run_seed, "days": days, "near": w.bots.think_all_near, "setup_ms": setup_ms,
		"speed": {"steps": steps, "avg_ms": total / float(steps) / 1000.0, "p99_ms": sorted[int(steps * 0.99)] / 1000.0, "worst_ms": sorted[steps - 1] / 1000.0,
			"think_ms_per_step": st.think_usec / float(steps) / 1000.0, "thinks": st.thinks, "waits": st.waits,
			"wait_avg_s": st.wait_secs / maxf(1.0, st.waits), "wait_max_s": st.wait_max,
			"memory_mb": mem_max / 1048576.0, "snapshot_avg_kb": snap_sum / maxf(1.0, samples) / 1024.0, "snapshot_max_kb": snap_max / 1024.0},
		"life": {"alive_at_end": live_count, "never_died": n - died_names.size(), "deaths": st.deaths.size(), "causes": causes,
			"avg_hunger_all_slots": avg_h, "avg_thirst_all_slots": avg_t, "goal_share_percent": goal_share},
		"world": states,
		"people": {"events": st.events, "records": records, "trust_low": trust_low, "trust_high": trust_high, "grudges": grudges,
			"crowd_avg": crowd / maxf(1.0, samples), "crowd_max": crowd_max},
		"trouble": {"stuck": st.stuck, "stuck_max_s": st.stuck_max, "replans": st.replans, "strange": strange},
	}
	var f := FileAccess.open(_arg("--out", "user://stage.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(out, "  "))
	f.close()
	if trace != "":
		var tf := FileAccess.open(trace, FileAccess.WRITE)
		tf.store_string("\n".join(lines))
		tf.close()
	print("[stage] done: bots %d seed %d avg %.3f ms" % [n, run_seed, out.speed.avg_ms])
	quit()
