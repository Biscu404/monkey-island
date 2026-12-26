extends RefCounted
## Host only: a small record of how fast skills are learned, to see later whether the daily XP numbers are right.
## One line of JSON per player, bar and XP_LOG_BLOCK seconds in user://stats/xp-YYYY-MM-DD.jsonl (UTC).
## Never sent to a screen and never shown. The fields are explained in server/README.md.

const T = preload("res://scripts/tune.gd")

var dir := "user://stats"
var _blocks := {}   # [name, bar] -> the line being collected
var _last := {}     # name -> when they last earned skill XP
var _failed := false


func add(nm: String, bar: String, plain: float, got: int, low: int, gained: float, lv: int, now: float) -> void:
	var t: int = int(now / T.XP_LOG_BLOCK) * T.XP_LOG_BLOCK
	var key := [nm, bar]
	if _blocks.has(key) and _blocks[key].t != t:
		_write(key)
	var b: Dictionary = _blocks.get_or_add(key, {"t": t, "secs": 0.0, "plain": 0.0, "got": 0, "low": 100})
	if _last.has(nm):   # the time since their last gain goes to the bar that earns now
		b.secs += clampf(now - _last[nm], 0.0, T.XP_LOG_GAP)
	_last[nm] = now
	b.plain += plain
	b.got += got
	b.low = mini(b.low, low)
	b.gained = gained
	b.lv = lv


## Writes the blocks that are over.
func flush(now: float) -> void:
	for key in _blocks.keys():
		if _blocks[key].t + T.XP_LOG_BLOCK <= now:
			_write(key)


func flush_player(nm: String) -> void:
	for key in _blocks.keys():
		if key[0] == nm:
			_write(key)
	_last.erase(nm)


func close() -> void:
	for key in _blocks.keys():
		_write(key)


## Deletes the files older than XP_LOG_DAYS.
func clean(now: float) -> void:
	var oldest := "xp-%s.jsonl" % Time.get_date_string_from_unix_time(int(now) - T.XP_LOG_DAYS * 86400)
	for f in DirAccess.get_files_at(dir):
		if f.begins_with("xp-") and f.ends_with(".jsonl") and f < oldest:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(dir.path_join(f)))


func _write(key: Array) -> void:
	var b: Dictionary = _blocks[key]
	_blocks.erase(key)
	var line := JSON.stringify({"t": b.t, "who": String(key[0]).sha256_text().substr(0, 8), "bar": key[1],
		"mins": snappedf(b.secs / 60.0, 0.1), "plain": roundi(b.plain), "got": b.got, "low": b.low,
		"gained": snappedf(b.gained, 0.01), "lv": b.lv}, "", false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var path := dir.path_join("xp-%s.jsonl" % Time.get_date_string_from_unix_time(b.t))
	var f := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if f == null:
		if not _failed:
			_failed = true
			print("[mi] the XP record can't be written: ", error_string(FileAccess.get_open_error()))
		return
	f.seek_end()
	f.store_line(line)
	f.close()
