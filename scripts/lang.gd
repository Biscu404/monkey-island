extends RefCounted
## All the game's menu text, in one table: lang/game.csv (key, then one column per language).

const PATH := "res://lang/game.csv"

static var columns: Array[String] = []   # language codes, in the order of the file


static func load_table() -> void:
	if not columns.is_empty():
		return
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var head := f.get_csv_line()
	var tables: Array = []
	for i in range(1, head.size()):
		var tr_ := Translation.new()
		tr_.locale = head[i]
		tables.append(tr_)
		columns.append(head[i])
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < 2 or row[0] == "":
			continue
		for i in tables.size():
			if i + 1 < row.size() and row[i + 1] != "":
				tables[i].add_message(row[0], row[i + 1])
	for tr_ in tables:
		TranslationServer.add_translation(tr_)
	TranslationServer.set_locale("en")


## The text for `key` in the game's language.
static func t(key: String) -> String:
	load_table()
	return String(TranslationServer.translate(key))
