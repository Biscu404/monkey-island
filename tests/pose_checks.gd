extends RefCounted
## The survivor's animations (scripts/pose.gd) are drawing only. Run by selftest.gd.

const Art = preload("res://scripts/art.gd")
const Pose = preload("res://scripts/pose.gd")


func run(t) -> void:
	var p := {"cs": "", "cs_t": 0.1, "cs_len": 0.3, "act": "", "act_label": "", "swing": 0.0, "heavy": false, "face": 1.0, "step_dir": Vector2.RIGHT}

	# standing still is today's picture, cell for cell
	var today := {}
	var rows: Array = Art.BODY + Art.LEGS[0]
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != ".":
				today[Vector2i(x, y)] = rows[y][x]
	t.check(Pose.cells(Pose.of(p, false, 0, 0.0, false), Art.LEGS) == today, "a standing survivor looks exactly as before")

	var same := true
	var drawn := true
	for state in [["", ""], ["wind", ""], ["recover", ""], ["guard", ""], ["step", ""], ["stagger", ""], ["", "eat"], ["", "take"],
			["", "add"], ["", "palm"], ["", "give"], ["", "fish"], ["", "break"]]:
		for heavy in [false, true]:
			var q := p.duplicate()
			q.cs = state[0]
			q.act = state[1]
			q.heavy = heavy
			var before := q.duplicate()
			for i in 12:
				var pose: Dictionary = Pose.of(q, i % 2 == 0, i % 4, i * 0.17, true, -1.0 if i < 10 else (i - 10) * 0.5)
				var cells := Pose.cells(pose, Art.LEGS)
				for c in cells:
					drawn = drawn and Art.SKIN.merged({"T": Color.WHITE, "t": Color.WHITE}).has(cells[c])
				drawn = drawn and cells.has(Pose.hand(pose))
			same = same and q == before
	t.check(same, "posing a survivor changes nothing about them")
	t.check(drawn, "every pose uses the survivor's own colours and has a hand")
