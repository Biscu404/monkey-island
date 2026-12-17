extends SceneTree
## Loads every .gd and .tscn under res:// so parse errors show up. Used by tools/check.py.
##   godot --headless --path . -s res://tests/check_scripts.gd

var bad := 0
var count := 0


func _initialize() -> void:
	_walk("res://")
	print("CHECKED %d files, %d bad" % [count, bad])
	quit(1 if bad > 0 else 0)


func _walk(dir: String) -> void:
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with("."):
			_walk(dir.path_join(d))
	for f in DirAccess.get_files_at(dir):
		var p := dir.path_join(f)
		if f.ends_with(".gd") and p != "res://tests/check_scripts.gd":
			count += 1
			var s = load(p)
			if s == null or (s is GDScript and not s.can_instantiate() and not s.is_tool() and s.get_instance_base_type() == &""):
				printerr("BAD SCRIPT: ", p)
				bad += 1
		elif f.ends_with(".tscn"):
			count += 1
			if load(p) == null:
				printerr("BAD SCENE: ", p)
				bad += 1
