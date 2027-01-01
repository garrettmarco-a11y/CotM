extends RefCounted
## The result panel alone: 6.9 and E15 of hub/specs/play-screen.md, with R10 of
## hub/specs/dice-and-boosts.md.

const PanelScene := preload("res://scenes/ui/result_panel.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")
const Shared := preload("res://tests/test_ui_library.gd")
const BACKLASH := "For a moment everything near you leans the wrong way."
## R10: trait, base, boosts, difficulty or "opposed", faces, the other side's, then the
## count, whether there is a Backlash, and the 1s that are underlined.
const ROWS := [
	["magery", 4, 0, 2, [1, 1, 5, 6], [], "2 successes of 2 needed: it works.", true, 2],
	["magery", 3, 0, 2, [1, 1, 1], [], "0 successes of 2 needed: it fails.", true, 3],
	["magery", 3, 0, 2, [1, 3, 5], [], "1 success of 2 needed: it fails.", false, 1],
	["magery", 2, 2, 1, [1, 4, 1, 2], [], "1 success of 1 needed: it works.", true, 2],
	["charisma", 3, 0, 2, [1, 1, 5], [], "1 success of 2 needed: it fails.", false, 0],
	["foresight", 2, 1, 2, [4, 2, 6], [], "2 successes of 2 needed: it works.", false, 0],
	["charisma", 3, 0, "opposed", [4, 5, 2], [1, 1, 6, 2],
			"2 successes to Casimir's 1: it works.", false, 0],
]

var _library: Library = Library.make(Shared.shipped_data())


func test_e15_every_row_of_r10() -> String:
	for row: Array in ROWS:
		var panel := await _open(_picture(row))
		var problem := _shows(panel, row)
		panel.free()
		if problem != "":
			return "%s: %s" % [row, problem]
	return ""


## Dice, count, Backlash, story and changes, in this order. Entries that are not told of
## stay away.
func test_the_order_of_the_parts() -> String:
	var picture := _picture(ROWS[3])
	picture["title"] = "What you did"
	picture["text"] = "The story."
	picture["log"] = [_change("prestige", 1, 2)] + picture["log"] + [
		_change("aether", 9, 10, 3), _change("scrutiny", 2, 3)]
	picture["places"] = [1, 2, 3]
	var panel := await _open(picture)
	var got := Alone.texts(panel)
	panel.free()
	var want := [
		"What you did", "1", "4", "Boosts", "1", "2", "1 success of 1 needed: it works.",
		_library.tribunal_text("backlash"), "The story.",
		"Æther 9 to 10 (+1 of +3): Gather Æther or Resources.",
		"Scrutiny 2 to 3 (+1): Gather Æther or Resources.",
	]
	return "" if got == want else "expected %s, got %s" % [want, got]


func test_without_a_roll() -> String:
	var panel := await _open({"library": _library, "log": [_change("aether", 3, 5)], "places": [0]})
	var got := Alone.texts(panel)
	panel.free()
	var want := ["Æther 3 to 5 (+2): Gather Æther or Resources."]
	return "" if got == want else "got %s" % [got]


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	for first: Array in ROWS:
		var picture := _picture(first)
		picture["title"] = "A title"
		picture["text"] = "A story."
		picture["log"].append(_change("aether", 3, 5))
		picture["places"].append(1)
		var panel := await _open(picture)
		var once := Alone.texts(panel)
		panel.present(picture)
		var problem := "" if Alone.texts(panel) == once else "the same picture gave other texts"
		for second: Array in ROWS:
			panel.present(_picture(second))
			if problem == "":
				problem = _shows(panel, second)
		panel.free()
		if problem != "":
			return "%s: %s" % [first, problem]
	return ""


func test_it_fits() -> String:
	var faces := []
	faces.resize(20)
	faces.fill(1)
	var longest := _picture(["magery", 17, 3, 4, faces, [], "", true, 20])
	var opposed := _picture(["charisma", 20, 0, "opposed", faces, [1, 4, 6, 2], "", false, 0])
	longest["text"] = _library.approach_result("device_of_ars", 0, true)
	longest["title"] = _library.approach_label("device_of_ars", 1)
	longest["log"].append(_change("apprenti", 9, 10, 3))
	longest["places"].append(1)
	for picture: Dictionary in [longest, opposed]:
		for width: float in Parts.WIDTHS:
			var panel := await _open(picture, width)
			var problem := Parts.unfit(panel, width)
			panel.free()
			if problem != "":
				return "at %d: %s" % [width, problem]
	return ""


# --- helpers ---

func _open(picture: Dictionary, width: float = 640.0) -> ResultPanel:
	return await Parts.open_part(PanelScene, width, picture, [])


func _picture(row: Array) -> Dictionary:
	var request := {"trait_id": row[0], "base": row[1], "held": 9, "boost_limit": 3}
	if row[3] is String:
		request["opponent"] = {"base": row[5].size()}
	else:
		request["difficulty"] = row[3]
	var entry := {
		"kind": "roll", "season": 2, "step": "actions", "who": "player", "why": "action:court",
		"result": Fixtures.given(Dice.preview(request), row[2], row[4], row[5]),
	}
	if row[3] is String:
		entry["opponent"] = "rutilis"
	return {"library": _library, "log": [entry], "places": [0]}


func _change(what: String, before: int, after: int, due: int = after - before) -> Dictionary:
	return {
		"kind": "change", "season": 2, "step": "actions", "who": "player", "why": "action:gather",
		"what": what, "where": "", "before": before, "after": after,
		"amount": after - before, "due": due,
	}


func _shows(panel: ResultPanel, row: Array) -> String:
	var faces: Array = row[4].map(str)
	if row[2] > 0:
		faces.insert(faces.size() - row[2], "Boosts")
	var opposed := row[3] is String
	var want := (["You"] if opposed else []) + faces
	if opposed:
		want += ["Casimir"] + row[5].map(str)
	want.append(row[6])
	if row[7]:
		want.append(_library.tribunal_text("backlash"))
	var got := Alone.texts(panel)
	if got != want:
		return "expected %s, got %s" % [want, got]
	if row[7] and not got[-1].begins_with(BACKLASH):
		return "the Backlash is '%s'" % got[-1]
	var underlined := 0
	for die: Node in panel.find_children("*", "PanelContainer", true, false):
		var face: int = die.get_child(0).text.to_int()
		var filled: bool = die.get_theme_stylebox("panel").bg_color.a == 1.0
		if filled != (face >= 4):
			return "a %d is %s" % [face, "filled" if filled else "an outline"]
		if die.has_node("Underline"):
			underlined += 1
			if face != 1:
				return "a %d is underlined" % face
	return "" if underlined == row[8] else "%d are underlined" % underlined
