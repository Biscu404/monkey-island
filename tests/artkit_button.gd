extends SceneTree
## Presses the real "View art kit" button on the title menu, checks the showcase opens, then leaves it.
##   godot --headless --path . -s res://tests/artkit_button.gd

func _initialize() -> void:
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var btn: Button = _find_button(main, "View art kit")
	if btn == null:
		printerr("FAIL no 'View art kit' button on the menu")
		quit(1)
		return
	btn.pressed.emit()
	await process_frame
	await process_frame
	var kit: Node = main.get_node_or_null("ArtKit")
	if kit == null or main.menu.visible:
		printerr("FAIL art kit did not open")
		quit(1)
		return
	for i in 20:
		await process_frame
	kit.leave.emit("")
	await process_frame
	await process_frame
	if not main.menu.visible or main.get_node_or_null("ArtKit") != null:
		printerr("FAIL could not leave the art kit")
		quit(1)
		return
	print("art kit button ok: opens, runs, and returns to the menu")
	quit(0)


func _find_button(n: Node, text: String) -> Button:
	if n is Button and n.text == text:
		return n
	for c in n.get_children():
		var r := _find_button(c, text)
		if r:
			return r
	return null
