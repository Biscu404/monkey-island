extends RefCounted
## The skills book (K) without a screen. Run by selftest.gd (alone: --only=book_checks).

const Book = preload("res://scripts/skill_tree.gd")
const Sk = preload("res://scripts/skills.gd")
const T = preload("res://scripts/tune.gd")
const Pix = preload("res://scripts/pix.gd")

class FakeWorld extends Node:
	var my_name := "Ann"
	var S := {"players": {"Ann": {"xp": {}, "sxp": 0}}}

var t          # the self-test (check)
var book
var w := FakeWorld.new()


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func _me() -> Dictionary:
	return w.S.players.Ann


func _pics() -> Array:
	return book.items().filter(func(i): return i.has("pic")).map(func(i): return i.pic)


func _texts() -> Array:
	return book.items().filter(func(i): return i.has("text")).map(func(i): return i.text)


## Every picture exists and every text stays on its page.
func _fits(what: String) -> void:
	for it in book.items():
		if it.has("pic"):
			check(ResourceLoader.exists(Book.ART % it.pic), "%s: no picture %s" % [what, it.pic])
			continue
		var end: float = it.at.x + Pix.width(it.text) / Book.PX * it.scale
		var limit := Book.LEFT_END if it.at.x < 320 else Book.RIGHT_END
		check(end <= limit, "%s: '%s' ends at %d, past %d" % [what, it.text, end, limit])
		check(Pix.has(it.text), "%s: a letter is missing in '%s'" % [what, it.text])


func run(selftest) -> void:
	t = selftest
	book = Book.new()
	book.world = w
	book.toggle()
	check(book.page == "survival", "opens on Survival")
	for row in [[0, 0], [1, 0], [2, 2], [7, 6], [39, 38], [40, 40]]:
		_me().sxp = Sk.survivor_xp_for(row[0])
		check("camp_%02d" % row[1] in _pics(), "camp at level %d" % row[0])
		_fits("Survival %d" % row[0])
	check(not "arrow_green" in _pics() and not "xp_line" in _pics(), "nothing ahead at the last Survival level")
	_me().sxp = Sk.survivor_xp_for(40) - 1
	_fits("Survival with four-digit XP")

	for id in Sk.ORDER:
		book.page = id
		_me().xp = {}
		_fits(id + " 0")
		check("arrow_green" in _pics() and "xp_line" in _pics(), id + " at level 0 shows what is next")
		var full := {}
		var almost := {}
		for bar in Sk.BARS.get(id, [id]):
			full[bar] = Sk.xp_for_level(Sk.bar_max(bar))
			almost[bar] = full[bar] - 1
		_me()["var"] = {"bonus": id, "left": 1199, "reset": 1439, "day": {bar_of(id): [65, 0]}}
		_me().xp = almost
		_fits(id + " nearly full")
		_me().xp = full
		_fits(id + " full")
		var p := _pics()
		check(not "arrow_green" in p and not "arrow_rust" in p and not "xp_line" in p, id + " at its last level shows nothing ahead")
		_me()["var"] = {}

	book.page = "fighting"
	_me().xp = {"melee": Sk.xp_for_level(5), "ranged": Sk.xp_for_level(2)}
	check(_pics().count("xp_line") == 2 and "Melee 5" in _texts() and "Ranged 2" in _texts(), "Fighting has two bars")
	_me().xp = {"melee": Sk.xp_for_level(T.COMBAT_BAR_MAX), "ranged": 0}
	check(_pics().count("xp_line") == 1 and _pics().count("arrow_rust") == 2, "a full melee bar: only ranged goes on")

	for id in Book.PAGES:
		book.click(Book.tab_rect(id).get_center())
		check(book.page == id and book.visible, "tab " + id)
	book.page = "survival"
	book.click(Book._hand_at(1) + Vector2(30, 5))
	check(book.page == "fishing", "clicking a skill's name opens its page")
	book.click(Vector2(200, 200))
	check(book.visible, "a click in the book leaves it open")
	book.click(Vector2(-5, 100))
	check(not book.visible, "a click beside the book closes it")

	check(Sk.bonuses(7)[4][1] == "+1.8%" and Sk.bonuses(7)[5][1] == "-1.8%" and Sk.bonuses(8)[4][1] == "+2%" and Sk.bonuses(0)[5][1] == "0%", "quarter percents show")
	book.free()
	w.free()


func bar_of(id: String) -> String:
	return Sk.BARS[id][0] if Sk.BARS.has(id) else id
