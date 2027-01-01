extends RefCounted
## The list of approaches alone: 3.3 (B6), 6.5 and E7 of hub/specs/play-screen.md, the
## part of E7 that is about opportunities, with H10 of hub/specs/challenges.md.

const ListScene := preload("res://scenes/ui/approach_list.tscn")
const ResultScene := preload("res://scenes/ui/result_panel.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")
const Shared := preload("res://tests/test_ui_library.gd")
## Faces of every die for a success and for a failure, as in H12.
const WIN := 4
const LOSE := 2
## The one approach that 3 dice cannot win.
const NEEDS_BOOSTS := "ithgar_restrictions:2"

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


## Every approach of every opportunity: its row and its panel before, and both results.
func test_e7_every_approach_of_every_opportunity() -> String:
	var seen := 0
	for challenge: Dictionary in Fixtures.data().challenges:
		if challenge["kind"] != "opportunity":
			continue
		for place: int in challenge["approaches"].size():
			for face: int in [WIN, LOSE]:
				if face == LOSE and challenge["approaches"][place]["trait"] == "none":
					continue
				seen += 1
				var problem := await _plays(challenge, place, face)
				if problem != "":
					return "%s:%d with %d: %s" % [challenge["id"], place, face, problem]
	return "" if seen > 20 else "only %d were played" % seen


func test_the_rows_in_words() -> String:
	var list := await _open(_picture(Parts.with_challenge("legions_unpaid", {"resources": 1})))
	var got := Alone.texts(list).filter(func(text: String) -> bool: return text != "")
	list.free()
	var want := [
		"Pay the arrears", "Always works", "Price: 1 action, 2 unused Influence, 2 Resources",
		"It gives: +4 Influence in Roth", "You are short of 1 Resource.",
		"Win over the officers", "Charisma, 13%", "Price: 1 action, 2 unused Influence",
		"If it works: +4 Influence in Roth, +1 Ally", "If it fails: -1 Prestige",
		"Break the general in front of them", "Potence, 13%", "Price: 1 action, 2 unused Influence",
		"If it works: +5 Influence in Roth, +1 Scrutiny", "If it fails: -1 Ally, +1 Scrutiny",
	]
	return "" if got == want else "expected %s, got %s" % [want, got]


func test_one_is_open_at_a_time_and_nothing_is_sent() -> String:
	var list := await _open(_picture(Parts.with_challenge("legions_unpaid")))
	var rows := _rows(list)
	var panel: RollPanel = list.get_node("RollPanel")
	var problem := "it opens with a panel" if panel.visible else ""
	for place: int in [0, 2, 1]:
		await Alone.click(rows[place].get_node("Press"))
		await Alone.frame()
		var title: String = panel.get_node("Lines/Head/Title").text
		if not panel.visible or title != _library.approach_label("legions_unpaid", place):
			problem = "after a click on %d the panel has '%s'" % [place, title]
		if panel.get_index() != rows[place].get_index() + 1:
			problem = "the panel is not under row %d" % place
		for i in rows.size():
			if rows[i].get_node("Press").button_pressed != (i == place):
				problem = "row %d looks wrong with %d open" % [i, place]
	await Alone.click(panel.get_node("Lines/Foot/Back"))
	if panel.visible or Alone.root().gui_get_focus_owner() != rows[1].get_node("Press"):
		problem = "Back does not lead to the row"
	await Alone.click(rows[1].get_node("Press"))
	await Alone.click(rows[1].get_node("Press"))
	if panel.visible:
		problem = "pressing the open row does not close it"
	list.free()
	return problem if problem != "" or _sent == [] else "it sent %s" % [_sent]


func test_b6_what_cannot_be_chosen_can_be_opened_and_sends_nothing() -> String:
	var rows := [
		["sealed_granary", 0, {"aether": 0}, "You are short of 1 Æther."],
		["legions_unpaid", 0, {"resources": 1}, "You are short of 1 Resource."],
		["ithgar_restrictions", 1, {"influence": 1, "aether": 0},
				"You are short of 2 unused Influence and 1 Æther."],
		["sealed_granary", 1, {"actions": 0}, "You have no actions left this season."],
	]
	for row: Array in rows:
		var state := Parts.with_challenge(row[0], row[2])
		var before := state.snapshot()
		var list := await _open(_picture(state))
		var card: Control = _rows(list)[row[1]]
		var labels := card.find_children("*", "Label", true, false)
		var problem := ""
		if labels[-1].text != row[3]:
			problem = "the reason is '%s'" % labels[-1].text
		if labels[0].get_theme_color("font_color") == Alone.root().get_theme_color("font_color", "Label"):
			problem = "it is not dimmed"
		await Alone.click(card.get_node("Press"))
		await Alone.frame()
		var commit: Button = list.get_node("RollPanel/Lines/Foot/Commit")
		if not commit.is_visible_in_tree() or not commit.disabled:
			problem = "it is not open, or can be chosen"
		if list.get_node("RollPanel/Lines/Foot/Reason").text != row[3]:
			problem = "the panel does not have the reason"
		await Alone.click(commit)
		list.free()
		if problem == "" and (_sent != [] or state.snapshot() != before):
			problem = "it sent %s" % [_sent]
		if problem != "":
			return "%s: %s" % [row, problem]
	return ""


func test_read_only() -> String:
	var picture := _picture(Parts.with_challenge("legions_unpaid",
			{"resources": 1, "actions": 0, "step": "diplomacy"}))
	picture["read_only"] = true
	var list := await _open(picture)
	var texts := Alone.texts(list)
	var buttons := Alone.buttons(list)
	list.free()
	if not buttons.is_empty():
		return "there are buttons: %s" % [buttons]
	if texts.count("You are short of 1 Resource.") != 1 or texts.any(
			func(text: String) -> bool: return text.begins_with("You can") or text.begins_with("You have")):
		return "the reasons are in %s" % [texts]
	return ""


## The actions page may give approaches that are about no challenge.
func test_approaches_of_an_action() -> String:
	var state := Fixtures.state("G")
	var entries := GeneralActions.entries(state).filter(
			func(entry: Dictionary) -> bool: return entry["id"] == "public_service")
	var list := await _open({"library": _library, "approaches": entries.map(
			func(entry: Dictionary) -> Dictionary:
				return {"title": _library.name_of(entry["choice"]), "entry": entry, "actions": 1})})
	await Alone.click(_rows(list)[1].get_node("Press"))
	await Alone.frame()
	await Alone.click(list.get_node("RollPanel/Lines/Boosts/Numbers").get_child(1))
	await Alone.click(list.get_node("RollPanel/Lines/Foot/Commit"))
	list.free()
	return "" if _sent == [["commit", ["foresight", 1]]] else "it sent %s" % [_sent]


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _picture(Parts.with_challenge("legions_unpaid"))
	var second := _picture(Parts.with_challenge("sealed_granary", {"aether": 2}))
	var fresh := []
	for picture: Dictionary in [first, second]:
		var alone := await _open(picture)
		fresh.append(Alone.texts(alone))
		alone.free()
	var list := await _open(first)
	var problem := ""
	for next in [0, 1]:
		await _choose(list, 1, 1)
		list.present([first, second][next])
		if Alone.texts(list) != fresh[next]:
			problem = "expected %s, got %s" % [fresh[next], Alone.texts(list)]
		await Alone.frame()
	await _choose(list, 0, 0)
	_sent.clear()
	await Alone.click(list.get_node("RollPanel/Lines/Foot/Commit"))
	list.free()
	if problem == "" and _sent != [["commit", ["sealed_granary:0", 0]]]:
		problem = "it sent %s" % [_sent]
	return problem


func test_it_fits_and_tab_reaches_every_button() -> String:
	for challenge: Dictionary in Fixtures.data().challenges:
		for changes: Dictionary in [Parts.fullest(), Parts.poorest()]:
			for width: float in Parts.WIDTHS:
				var list := await _open(_picture(Parts.with_challenge(challenge["id"], changes)), width)
				await Alone.click(_rows(list)[0].get_node("Press"))
				list.size.y = 0
				await Alone.frame()
				await Alone.frame()
				list.size.y = 0
				await Alone.frame()
				var problem := Parts.unfit(list, width)
				if problem == "":
					problem = await Parts.unreached(list)
				list.free()
				if problem != "":
					return "%s at %d: %s" % [challenge["id"], width, problem]
	return ""


# --- helpers ---

func _open(picture: Dictionary, width: float = 640.0) -> ApproachList:
	_sent = []
	return await Parts.open_part(ListScene, width, picture, _sent)


func _picture(state: GameState) -> Dictionary:
	return {"library": _library, "approaches": EventPage.approaches(_library, Parts.shown(state))}


static func _rows(list: ApproachList) -> Array:
	return list.get_children().filter(func(child: Node) -> bool: return child is not RollPanel)


static func _choose(list: ApproachList, place: int, boosts: int) -> void:
	await Alone.click(_rows(list)[place].get_node("Press"))
	await Alone.frame()
	if boosts > 0:
		await Alone.click(list.get_node("RollPanel/Lines/Boosts/Numbers").get_child(boosts))


func _plays(challenge: Dictionary, place: int, face: int) -> String:
	var choice := "%s:%d" % [challenge["id"], place]
	var state := Parts.with_challenge(challenge["id"])
	var list := await _open(_picture(state))
	var problem := before(_rows(list)[place], challenge, place, state, _library)
	if problem == "":
		problem = await rolls(list, place, _boosts(choice, face))
	list.free()
	if problem == "" and _sent != [["commit", [choice, _boosts(choice, face)]]]:
		problem = "it sent %s" % [_sent]
	if problem != "":
		return problem

	var from := state.game_log.public_count()
	resolve(state, place, _boosts(choice, face), face)
	var entries := state.game_log.public_entries()
	var places := range(from, entries.size()).filter(
			func(i: int) -> bool: return entries[i]["kind"] != "challenge_done")
	var panel: ResultPanel = await Parts.open_part(ResultScene, 640, {
		"library": _library, "log": entries, "places": places,
		"text": _library.approach_result(challenge["id"], place, face == WIN),
	}, [])
	var got := Alone.texts(panel)
	panel.free()
	return after(got, challenge, place, face == WIN, entries.slice(from), _library)


static func _boosts(choice: String, face: int) -> int:
	return 2 if choice == NEEDS_BOOSTS and face == WIN else 0


# --- E7, also for events ---

## Takes an approach with every die showing one face.
static func resolve(state: GameState, place: int, boosts: int, face: int) -> void:
	var challenge := Parts.shown(state)
	var result := {}
	if challenge["entries"][place].has("preview"):
		result = Fixtures.all_of(challenge["entries"][place]["preview"], boosts, face)
	Challenges.resolve(state, challenge["id"], place, result)


## Opens an approach, chooses the boosts and commits, all by clicks.
static func rolls(list: ApproachList, place: int, boosts: int) -> String:
	await Alone.click(_rows(list)[place].get_node("Press"))
	await Alone.frame()
	await Alone.frame()
	if boosts > 0:
		await Alone.click(list.get_node("RollPanel/Lines/Boosts/Numbers").get_child(boosts))
	var commit: Button = list.get_node("RollPanel/Lines/Foot/Commit")
	if commit.disabled or not commit.is_visible_in_tree():
		return "it cannot be committed"
	await Alone.click(commit)
	return ""


## The texts of a row, held against the data and the numbers of K.
static func before(row: Control, challenge: Dictionary, place: int, state: GameState,
		library: Library) -> String:
	var option: Dictionary = challenge["approaches"][place]
	var arena: String = challenge["arena"]
	if arena in ["own_order", "rival"]:
		arena = state.wizard.order
	var price: Dictionary = challenge["cost"].duplicate()
	for id: String in option["cost"]:
		price[id] = price.get(id, 0) + option["cost"][id]
	var want := [option["label"], "Always works", "Price: " + Words.price(library, price, 1)]
	# Ordo Vendex has the lowest Regard in K.
	var success := Words.effects(library, option["success"], arena, "vendex")
	if option["trait"] == "none":
		want.append("It gives: " + success)
	else:
		var chance := Dice.chance(state.wizard.value(option["trait"]), option["difficulty"])
		want[1] = "%s, %s" % [library.name_of(option["trait"]), Dice.percent_text(chance)]
		want.append("If it works: " + success)
		want.append("If it fails: " + Words.effects(library, option["failure"], arena, "vendex"))
		# The one loss of something that K has none of.
		if option["failure"].get("invest", 0) < 0:
			want[-1] += " (it can go no lower)"
	var got := Alone.texts(row).filter(func(text: String) -> bool: return text != "")
	return "" if got == want else "before: expected %s, got %s" % [want, got]


## The texts of a result: the story, then one line for each change that was logged.
static func after(got: Array, challenge: Dictionary, place: int, success: bool, added: Array,
		library: Library) -> String:
	var option: Dictionary = challenge["approaches"][place]
	var want := [option["success_text" if success else "failure_text"]]
	for i in added.size():
		if added[i]["kind"] not in ["roll", "challenge_done"]:
			want.append(LogLines.line(library, added, i))
	if got.slice(-want.size()) != want:
		return "after: expected %s, got %s" % [want, got]
	var count: String = got[-want.size() - 1] if got.size() > want.size() else ""
	if option["trait"] != "none" and not count.ends_with("it works." if success else "it fails."):
		return "after: the count is '%s'" % count
	return ""
