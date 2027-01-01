extends RefCounted
## The arenas panel alone: section 7.2 and F3 of hub/specs/play-screen.md, with R7 and
## R10 of hub/specs/arenas-and-influence.md.

const PanelScene := preload("res://scenes/ui/arenas_panel.tscn")
const WINDOW := Vector2i(1280, 720)
const PANEL := Vector2(350, 544)
const MAGI: Array[String] = ["player", "verum", "vendex", "rutilis"]
const NAMES := {
	"kem": "Kemish Lowlands", "roth": "Roth", "ithgar": "Ithgar",
	"koinon": "Koinon", "ocelots": "Obsidian Ocelots", "alisei": "i Alisei",
	"indago": "Ordo Indago", "verum": "Ordo Verum", "ars": "Ordo Ars",
	"vendex": "Ordo Vendex", "aedilis": "Ordo Aedilis", "rutilis": "Ordo Rutilis",
}
const BADGES := {
	"indago": "In", "verum": "Ve", "ars": "Ar", "vendex": "Vx", "aedilis": "Ae", "rutilis": "Ru",
}
const BENEFITS := {
	"kem": "+1 Resource each season", "roth": "+1 Influence each season",
	"ithgar": "-1 Scrutiny each season", "koinon": "+1 die on Foresight",
	"ocelots": "+1 die on Potence", "alisei": "+1 Resource each season",
}

var _window_before: Vector2i


## The numbers are those at the first choice of season 1.
func test_f3_r10a_a_new_game() -> String:
	var panel := await _open(_picture(Fixtures.state("G", {"season": 1})))
	var problem := _differs(panel, {"ars": [2, 0, 0, 0], "verum": [0, 2, 0, 0],
			"vendex": [0, 0, 2, 0], "rutilis": [0, 0, 0, 2]}, {}, {})
	_close(panel)
	return problem


func test_f3_r10b_to_r10d_roth_over_three_seasons() -> String:
	var others := {"ars": [2, 0, 0, 0], "verum": [0, 2, 0, 0],
			"vendex": [0, 0, 2, 0], "rutilis": [0, 0, 0, 2]}
	var state := Fixtures.state("G")
	state.change_arena("player", "roth", 3, "test")
	state.change_arena("rutilis", "roth", 1, "test")
	state.change_arena("player", "roth", -1, "test")
	_next_season(state)
	var panel := await _open(_picture(state))
	var b := _differs(panel, others.merged({"roth": [2, 0, 0, 1]}), {"roth": [2, 0, 0, 1]}, {})
	state.change_arena("player", "roth", 2, "test")
	panel.present(_picture(state))
	var c := _differs(panel, others.merged({"roth": [4, 0, 0, 1]}), {"roth": [2, 0, 0, 1]},
			{"roth": "player"})
	_next_season(state)
	panel.present(_picture(state))
	var d := _differs(panel, others.merged({"roth": [4, 0, 0, 1]}), {"roth": [2, 0, 0, 0]},
			{"roth": "player"})
	_close(panel)
	for row: Array in [["R10b", b], ["R10c", c], ["R10d", d]]:
		if row[1] != "":
			return "%s: %s" % row
	return ""


func test_a_rival_leads_and_a_loss_is_shown() -> String:
	var state := Fixtures.state("G", {"kem": [3, 0, 0, 0], "ocelots": [3, 0, 3, 0]})
	state.change_arena("player", "kem", -1, "test")
	state.change_arena("rutilis", "kem", 4, "test")
	_next_season(state)
	var panel := await _open(_picture(state))
	var kem := _line(panel, "kem")
	var note := _note(panel, "kem")
	var framed := [_framed(panel, "kem"), _framed(panel, "ocelots")]
	_close(panel)
	if kem != ["Kemish Lowlands", "2", "(-1)", "0", "0", "4", "(+4)"]:
		return "the line is %s" % [kem]
	if note != "+1 Resource each season. Casimir leads.":
		return "the note is '%s'" % note
	return "" if framed == [["4"], []] else "these have a frame: %s" % [framed]


func test_orders_that_follow_the_player() -> String:
	# Indago follows and is led, Aedilis follows, and then neither does.
	var panel := await _open(_picture(Fixtures.state("G",
			{"indago": [3, 0, 0, 0], "aedilis": [2, 1, 0, 0]})))
	var with := [_note(panel, "indago"), _note(panel, "aedilis"), _note(panel, "ars")]
	panel.present(_picture(Fixtures.state("G",
			{"indago": [1, 0, 0, 0], "aedilis": [2, 2, 0, 0]})))
	var without := [_note(panel, "indago"), _note(panel, "aedilis"), _note(panel, "ars")]
	_close(panel)
	if with != ["No benefit. You lead. Votes with you.", "No benefit. Votes with you.",
			"No benefit."]:
		return "with the player: %s" % [with]
	return "" if without == ["No benefit.", "No benefit.", "No benefit."] else "%s" % [without]


## It is read, not worked out: the open meeting first, and otherwise the tribunal.
func test_where_the_role_is_read() -> String:
	var picture := _picture(Fixtures.state("G"))
	picture["meeting"] = {"orders": [{"order": "ars", "role": "player"},
			{"order": "indago", "role": "follows"}]}
	picture["tribunal"] = {"orders": [{"order": "ars", "role": "player"},
			{"order": "aedilis", "role": "follows"}]}
	var panel := await _open(picture)
	var council := [_note(panel, "indago"), _note(panel, "aedilis")]
	picture["meeting"] = {}
	panel.present(picture)
	var later := [_note(panel, "indago"), _note(panel, "aedilis")]
	_close(panel)
	var follows := "No benefit. Votes with you."
	if council != [follows, "No benefit."] or later != ["No benefit.", follows]:
		return "during a Council %s, later %s" % [council, later]
	return ""


func test_heading_has_each_magus_above_their_numbers() -> String:
	for order in Balance.PLAYER_ORDERS:
		var panel := await _open(_picture(Fixtures.state("G", {"order": order})))
		var heading := _texts(panel.get_node("Parts/Heading"))
		var tops := panel.get_node("Parts/Heading").get_children().slice(1)
		var columns := panel.get_node("Parts/Rows/verum").get_child(0).get_children().slice(-4)
		var apart := ""
		for i in 4:
			if tops[i].global_position.x != columns[i].global_position.x:
				apart = "column %d is at %s and its heading at %s" % [
						i, columns[i].global_position, tops[i].global_position]
		_close(panel)
		if heading != ["You", BADGES[order], "Ve", "Vx", "Ru"]:
			return "the heading is %s" % [heading]
		if apart != "":
			return apart
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _highest()
	var second := _picture(Fixtures.state("G", {"order": "indago"}))
	var fresh := await _open(second)
	var want := _texts(fresh)
	_close(fresh)
	var panel := await _open(first)
	var once := _texts(panel)
	panel.present(first)
	var twice := _texts(panel)
	panel.present(second)
	var got := _texts(panel)
	_close(panel)
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	return "" if got == want else "expected %s, got %s" % [want, got]


func test_everything_fits_with_the_highest_numbers() -> String:
	# With each leader in turn, since their names differ in length.
	for leader in MAGI:
		for change: int in [Balance.ARENA_MAX, -Balance.ARENA_MAX]:
			var picture := _highest()
			for report: Dictionary in picture["arenas"]:
				report["leader"] = leader
				for magus in MAGI:
					report["last_season"][magus] = change
			for entry: Dictionary in picture["tribunal"]["orders"]:
				if entry["role"] == "unled":
					entry["role"] = "follows"
			var panel := await _open(picture)
			var problem := _misfit(panel)
			_close(panel)
			if problem != "":
				return "%s leads, %+d: %s" % [leader, change, problem]
	return ""


# --- helpers ---

func _picture(state: GameState) -> Dictionary:
	var game_data := state.data
	return {
		"page": "actions", "arenas": ArenaReport.read(state),
		"meeting": Council.meeting(state), "tribunal": Tribunal.read(state),
		"library": Library.make({
			"names": game_data.names, "origins": game_data.origins,
			"motions": game_data.motions, "rivals": game_data.rivals,
			"agendas": game_data.agendas, "tribunal": game_data.tribunal,
			"challenges": game_data.challenges,
		}),
	}


func _highest() -> Dictionary:
	var picture := _picture(Fixtures.state("G"))
	for report: Dictionary in picture["arenas"]:
		report["leader"] = "vendex"
		for magus in MAGI:
			report["influence"][magus] = Balance.ARENA_MAX
			report["last_season"][magus] = Balance.ARENA_MAX
	return picture


## What Season does, as far as arenas are concerned.
func _next_season(state: GameState) -> void:
	state.enter(state.season + 1, "actions")
	state.arenas.begin_season()


## Compares all twelve arenas. An arena that is not named has zeros and no leader.
func _differs(panel: ArenasPanel, numbers: Dictionary, changes: Dictionary,
		leaders: Dictionary) -> String:
	var shown := panel.get_node("Parts/Rows").get_children().filter(
			func(row: Node) -> bool: return row.get_child_count() > 0).map(
			func(row: Node) -> String: return str(row.name))
	if shown != Array(Balance.ARENAS):
		return "the arenas are %s" % [shown]
	for arena in Balance.ARENAS:
		var line := [BADGES[arena]] if BADGES.has(arena) else []
		line.append(NAMES[arena])
		var framed := []
		for i in MAGI.size():
			var number := str(numbers.get(arena, [0, 0, 0, 0])[i])
			line.append(number)
			if changes.get(arena, [0, 0, 0, 0])[i] != 0:
				line.append("(%+d)" % changes[arena][i])
			if leaders.get(arena, "") == MAGI[i]:
				framed.append(number)
		if _line(panel, arena) != line:
			return "%s: expected %s, got %s" % [arena, line, _line(panel, arena)]
		if _framed(panel, arena) != framed:
			return "%s: these have a frame: %s" % [arena, _framed(panel, arena)]
		var note: String = BENEFITS.get(arena, "No benefit") + "."
		if leaders.get(arena, "") == "player":
			note += " You lead."
		if _note(panel, arena) != note:
			return "%s: expected '%s', got '%s'" % [arena, note, _note(panel, arena)]
	return ""


func _open(picture: Dictionary) -> ArenasPanel:
	_window_before = _root().size
	_root().size = WINDOW
	var panel: ArenasPanel = PanelScene.instantiate()
	_root().add_child(panel)
	panel.size = PANEL
	panel.present(picture)
	await _frame()
	await _frame()
	return panel


func _close(panel: ArenasPanel) -> void:
	panel.free()
	_root().size = _window_before


func _labels(part: Node) -> Array:
	return part.find_children("*", "Label", true, false).filter(
			func(label: Label) -> bool: return label.is_visible_in_tree())


func _texts(part: Node) -> Array:
	return _labels(part).map(func(label: Label) -> String: return label.text)


func _line(panel: ArenasPanel, arena: String) -> Array:
	return _texts(panel.get_node("Parts/Rows/" + arena).get_child(0))


func _note(panel: ArenasPanel, arena: String) -> String:
	return panel.get_node("Parts/Rows/" + arena).get_child(1).text


## The texts of an arena with a frame around them, badges left out.
func _framed(panel: ArenasPanel, arena: String) -> Array:
	var framed := []
	for label: Label in _labels(panel.get_node("Parts/Rows/" + arena)):
		var box := label.get_theme_stylebox("normal") as StyleBoxFlat
		if box != null and box.get_border_width_min() > 0:
			framed.append(label.text)
	return framed


func _misfit(panel: ArenasPanel) -> String:
	var least := panel.get_combined_minimum_size()
	if least.x > PANEL.x or least.y > PANEL.y or panel.size != PANEL:
		return "the panel needs %s and is %s" % [least, panel.size]
	for label: Label in _labels(panel):
		if not panel.get_global_rect().encloses(label.get_global_rect()):
			return "'%s' is at %s" % [label.text, label.get_global_rect()]
		if label.get_theme_font_size("font_size") < 14:
			return "'%s' is too small" % label.text
	# No column may be pushed out of its place.
	var heading := panel.get_node("Parts/Heading").get_children().slice(1)
	for row in panel.get_node("Parts/Rows").get_children():
		if row.get_child_count() == 0:
			continue
		var columns := row.get_child(0).get_children().slice(-4)
		for i in 4:
			if columns[i].get_global_rect().position.x != heading[i].global_position.x:
				return "%s has column %d at %s" % [row.name, i, columns[i].get_global_rect()]
	return ""


func _frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root
