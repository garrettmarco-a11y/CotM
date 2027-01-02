extends RefCounted
## The roll panel alone: 3.3, 6.9, E13 and E14 of hub/specs/play-screen.md, with R8 of
## hub/specs/dice-and-boosts.md. The static helpers at the end are also used by the tests
## of the result panel, the approach list and the pages of events and opportunities.

const PanelScene := preload("res://scenes/ui/roll_panel.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")
const Shared := preload("res://tests/test_ui_library.gd")
const WIDTHS: Array[float] = [400.0, 640.0]
## One of each kind of roll in 6.9.
const KINDS: Array[String] = [
	"approach", "assess", "court", "gather_allies", "public_service", "step", "culmination", "invest",
]
const CONTEST := [
	["", "Contested by Casimir, who has 2 there"],
	["If you win", "3 go in, 1 becomes 4. You lead Roth: +1 Influence each season"],
	["If you lose", "1 goes in, 1 becomes 2. 2 are wasted"],
	["Either way", "Casimir's Regard falls from 0 to -1"],
]

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


## Each number of boosts is chosen by a click. Then Roll is clicked, which sends it.
func test_e13_each_kind_of_roll_with_each_number_of_boosts() -> String:
	for kind in KINDS:
		var state := _state_of(kind)
		var before := state.snapshot()
		var rng_before := state.rng.state
		var picture := _picture_of(kind, state)
		var preview: Dictionary = picture["entry"]["preview"]
		var panel := await _open(picture)
		var numbers := panel.get_node("Lines/Boosts/Numbers").get_children()
		var problem := ""
		if numbers.size() != preview["options"].size() or numbers.size() < 2:
			problem = "%d numbers of boosts" % numbers.size()
		for option: Dictionary in preview["options"]:
			if problem != "":
				break
			_sent.clear()
			await Alone.click(numbers[option["boosts"]])
			problem = _shows_option(panel, preview, option)
			if problem == "" and _sent != []:
				problem = "choosing sent %s" % [_sent]
			await Alone.click(panel.get_node("Lines/Foot/Commit"))
			if problem == "" and _sent != [["commit", [option["boosts"]]]]:
				problem = "Roll sent %s" % [_sent]
		panel.free()
		if problem == "" and (state.rng.state != rng_before or state.snapshot() != before):
			problem = "looking changed the state"
		if problem != "":
			return "%s: %s" % [kind, problem]
	return ""


## The sketch in 6.9, but with the chance and dice of R8.
func test_the_whole_panel() -> String:
	var state := Fixtures.state("K", {"table": ["legions_unpaid"], "stance": "aggressive"})
	var panel := await _open(approach(_library, state, 1))
	var want := [
		"Win over the officers", "Chance 0%", "Charisma 3", "Aggressive -1", "2 dice",
		"Needs 3 successes. Each 4, 5 or 6 is one", "This cannot succeed.",
		"Boost with Allies", "0", "1", "2", "",
		"Price", "1 action, 2 unused Influence",
		"If it works", "+4 Influence in Roth, +1 Ally", "If it fails", "-1 Prestige",
		"Roll: 0%", "Back", "",
	]
	var got := Alone.texts(panel)
	var disabled: bool = panel.get_node("Lines/Foot/Commit").disabled
	await Alone.click(panel.get_node("Lines/Boosts/Numbers").get_child(2))
	var boosted := Alone.texts(panel)
	panel.free()
	if got != want or disabled:
		return "expected %s, got %s" % [want, got]
	want[1] = "Chance 31%"
	want[4] = "Allies +2"
	want.insert(5, "4 dice")
	want.erase("This cannot succeed.")
	want[want.find("")] = "spends 2 Allies"
	want[want.find("Roll: 0%")] = "Roll: 31%"
	return "" if boosted == want else "expected %s, got %s" % [want, boosted]


func test_the_parts_of_the_dice_by_name() -> String:
	# Kind, changes, parts, sum.
	var rows := [
		["step", {"order": "indago", "stance": "studious"},
				["Magery 3", "Ordo Indago +1", "Studious +1"], "5 dice"],
		["assess", {"koinon": [3, 0, 0, 0]}, ["Foresight 3", "Wary +2", "the Koinon +1"], "6 dice"],
		["court", {"charisma": 1, "stance": "studious"},
				["Charisma 1", "Studious -1", "at least one die +1"], "1 die"],
	]
	for row: Array in rows:
		var panel := await _open(_picture_of(row[0], _state_of(row[0], row[1])))
		var got := Alone.texts(panel.get_node("Lines/Pool"))
		panel.free()
		if got != row[2] + [row[3]]:
			return "%s: expected %s, got %s" % [row[0], row[2], got]
	return ""


func test_an_opposed_roll_has_the_rivals_dice_and_the_lines_of_its_caller() -> String:
	var panel := await _open(_picture_of("invest", _state_of("invest")))
	var got := Alone.texts(panel)
	panel.free()
	var want := [
		"Invest 3 in Roth", "Chance 50%", "Charisma 3", "3 dice",
		"Against Casimir's 4 dice. Reach their successes; a tie is yours",
		"Boost with Allies", "0", "1", "2", "", "Price", "1 action, 3 unused Influence",
	]
	for line: Array in CONTEST:
		want.append_array(line.filter(func(text: String) -> bool: return text != ""))
	want.append_array(["Roll: 50%", "Back", ""])
	return "" if got == want else "expected %s, got %s" % [want, got]


func test_e14_backlash() -> String:
	# Kind, Scrutiny, the line.
	var rows := [
		["approach", 2, "Backlash 7%: two or more 1s. +1 Scrutiny, from 2 to 3, whether or not it works"],
		["approach", 6, "Backlash 7%: two or more 1s. +1 Scrutiny, but it is 6 and can go no higher"],
		["step", 1, "Backlash 7%: two or more 1s. +1 Scrutiny, from 3 to 4, whether or not it works"],
		["court", 2, ""],
	]
	for row: Array in rows:
		var panel := await _open(_picture_of(row[0], _state_of(row[0], {"scrutiny": row[1]})))
		var found := Alone.texts(panel).filter(
				func(text: String) -> bool: return text.begins_with("Backlash"))
		panel.free()
		if found != ([] if row[2] == "" else [row[2]]):
			return "%s with %d: got %s" % [row[0], row[1], found]
	return ""


func test_a_change_cut_short_by_a_limit() -> String:
	# Challenge, approach, changes, number of boosts, success, failure.
	var rows := [
		["vault_of_vendex", 2, {"aether": 9}, 0, "+5 Æther (only 2 fit), +1 Scrutiny", "+2 Scrutiny"],
		["vault_of_vendex", 2, {"aether": 9}, 2, "+5 Æther (only 4 fit), +1 Scrutiny", "+2 Scrutiny"],
		["vault_of_vendex", 2, {"scrutiny": 6}, 0,
				"+5 Æther, +1 Scrutiny (it can go no higher)", "+2 Scrutiny (it can go no higher)"],
		["vault_of_vendex", 2, {"scrutiny": 5}, 0, "+5 Æther, +1 Scrutiny", "+2 Scrutiny (only 1 fits)"],
		["ithgar_restrictions", 2, {"prestige": 0, "ithgar": [2, 0, 0, 0]}, 0,
				"+1 Ally, +1 Resource, +2 Prestige, +6 Influence in Ithgar",
				"-1 Prestige (it can go no lower), -1 Ally, -4 Influence in Ithgar (only 2 can be lost)"],
	]
	for row: Array in rows:
		var state := Fixtures.state("K", ({"table": [row[0]]} as Dictionary).merged(row[2]))
		var panel := await _open(approach(_library, state, row[1]))
		await Alone.click(panel.get_node("Lines/Boosts/Numbers").get_child(row[3]))
		var got := [_term(panel, "If it works"), _term(panel, "If it fails")]
		panel.free()
		if got != [row[4], row[5]]:
			return "%s with %s: got %s" % [row[0], row[2], got]
	return ""


## The same for the other actions. Each is found in the list of its rules.
func test_every_action_cut_short_by_a_limit() -> String:
	var ends := "Your Agenda is completed, and the game ends"
	var full := "+1 Scrutiny (it can go no higher)"
	# Kind, changes, number of boosts, success, failure.
	var rows := [
		["gather_allies", {"allies": 9}, 0, "+2 Allies (only 1 fits)", "Nothing"],
		["gather_allies", {"allies": 9}, 1, "+2 Allies", "Nothing"],
		["gather_allies", {"allies": 10}, 0, "+2 Allies (it can go no higher)", "Nothing"],
		["public_service", {"prestige": 9}, 0, "+1 Prestige", "Nothing"],
		["public_service", {"prestige": 10}, 0, "+1 Prestige (it can go no higher)", "Nothing"],
		["assess", {}, 0, "+1 Evidence on Ilvaren", "Nothing"],
		["court", {}, 2, "+1 Regard with Ilvaren", "Nothing"],
		["court", {"regard": [3, 0, 0]}, 0, "+1 Regard with Ilvaren (it can go no higher)", "Nothing"],
		["step", {"scrutiny": 5}, 1, "1 step of your Agenda done", "Nothing"],
		["culmination", {"scrutiny": 5}, 0, ends, "+1 Scrutiny"],
		["culmination", {"scrutiny": 6}, 0, ends, full],
		["culmination", {"scrutiny": 6}, 3, ends, full],
	]
	for row: Array in rows:
		var panel := await _open(_picture_of(row[0], _state_of(row[0], row[1])))
		if row[2] > 0:
			await Alone.click(panel.get_node("Lines/Boosts/Numbers").get_child(row[2]))
		var got := [_term(panel, "If it works"), _term(panel, "If it fails")]
		panel.free()
		if got != [row[3], row[4]]:
			return "%s: got %s" % [row, got]
	return ""


## The page has a table for the vote (6.7). The words for its two ways come from here.
func test_the_rows_of_the_vote() -> String:
	for row: Array in [[4, "-1 Prestige"], [0, "-1 Prestige (it can go no lower)"]]:
		var state := Fixtures.state("N", {"agenda": "grand_councilor", "steps": 4, "prestige": row[0]})
		var got := RollPanel.outcome_rows(
				_library, _action("vote", Agenda.entries(state)[0], {}), 0)
		var want := [["If it works", "Your Agenda is completed, and the game ends"],
				["If it fails", row[1]]]
		if got != want:
			return "expected %s, got %s" % [want, got]
	return ""


## Before there is a wizard every list of outcomes is empty.
func test_an_empty_list_of_outcomes() -> String:
	var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
	var entries := GeneralActions.entries(state) + RivalActions.entries(state) + Agenda.entries(state)
	for entry: Dictionary in entries:
		var panel := await _open(_action(entry["id"], entry, {}))
		var got := _term(panel, "It gives")
		var disabled: bool = panel.get_node("Lines/Foot/Commit").disabled
		panel.free()
		if entry["outcomes"] != [] or got != "Nothing" or not disabled:
			return "%s: got '%s'" % [entry, got]
	return "" if entries.size() == 13 else "%d entries" % entries.size()


## Each reason of R5, and the words for Apprenti.
func test_why_nothing_can_be_added() -> String:
	var none := Fixtures.state("K", {"table": ["legions_unpaid"], "allies": 0})
	var busy := Fixtures.state("K", {"table": ["koinon_price"], "busy": 1})
	var price := Fixtures.state("K", {"event": "sealed_granary", "aether": 1})
	var barred := approach(_library, Fixtures.state("K", {"table": ["legions_unpaid"]}), 1)
	barred["entry"]["preview"] = Dice.preview({"trait_id": "charisma", "base": 3, "difficulty": 3,
			"held": 5, "boost_limit": 0, "on_success": {"allies": 1}})
	var rows := [
		[approach(_library, none, 1), "You have no Allies to add."],
		[approach(_library, busy, 1), "All your Apprenti are busy until next season."],
		[approach(_library, price, 0), "What Æther you have goes on the price."],
		[barred, "Nothing can be added to this roll."],
	]
	for row: Array in rows:
		var panel := await _open(row[0])
		var texts := Alone.texts(panel)
		var boosts: bool = panel.get_node("Lines/Boosts").visible
		var commit: Button = panel.get_node("Lines/Foot/Commit")
		_sent.clear()
		await Alone.click(commit)
		panel.free()
		if row[1] not in texts or boosts or _sent != [["commit", [0]]]:
			return "expected '%s', got %s, sent %s" % [row[1], texts, _sent]
	return ""


func test_what_boosts_cost() -> String:
	var state := Fixtures.state("K", {"table": ["koinon_price"], "apprenti": 3})
	var panel := await _open(approach(_library, state, 1))
	var got := []
	for button: Button in panel.get_node("Lines/Boosts/Numbers").get_children():
		await Alone.click(button)
		got.append(panel.get_node("Lines/Boosts/Cost").text)
	panel.free()
	var want := ["", "keeps 1 Apprenti busy until next season", "keeps 2 Apprenti busy until next season"]
	return "" if got == want else "got %s" % [got]


func test_without_a_roll() -> String:
	var granary := Fixtures.state("K", {"table": ["legions_unpaid"], "roth": [8, 0, 0, 0]})
	var general := Fixtures.state("G", {"aether": 9})
	var lie_low := _general(general, "lie_low", "")
	var rows := [
		[approach(_library, granary, 0), "Pay the arrears",
				"1 action, 2 unused Influence, 2 Resources", "+4 Influence in Roth (only 2 fit)"],
		[_general(general, "gather", "aether"), "gather", "1 action", "+3 Æther (only 1 fits)"],
		[lie_low, "lie_low", "1 action", "-2 Scrutiny"],
	]
	for row: Array in rows:
		var panel := await _open(row[0])
		var want := [row[1], "No roll. This always works", "Price", row[2], "It gives", row[3],
				"Do it", "Back", ""]
		var got := Alone.texts(panel)
		await Alone.click(panel.get_node("Lines/Foot/Commit"))
		await Alone.click(panel.get_node("Lines/Foot/Back"))
		panel.free()
		if got != want:
			return "expected %s, got %s" % [want, got]
		if _sent != [["commit", [0]], ["back", []]]:
			return "sent %s" % [_sent]
	return ""


## Every reason that an entry of these kinds can have, with the facts it needs.
func test_what_cannot_be_done_has_its_reason_and_sends_nothing() -> String:
	var rows := [
		["approach", {"aether": 0}, "You are short of 1 Æther."],
		["approach", {"actions": 0}, "You have no actions left this season."],
		["assess", {"finished": [true, false, false]},
				"Ilvaren has finished. There is nothing left to find out."],
		["court", {"regard": [3, 0, 0]}, "Ilvaren could not like you better."],
		["gather_allies", {"allies": 10}, "You have 10 Allies, and can have no more."],
		["public_service", {"prestige": 10}, "You have 10 Prestige, and can have no more."],
		["step", {"vendex": [2, 0, 0, 0]}, "You need 3 Influence in Ordo Vendex. You have 2."],
		["step", {"aether": 0}, "This step costs 1 Æther, and you have none."],
		["invest", {"influence": 2}, "You have 2 unused Influence, and this is 3."],
	]
	for row: Array in rows:
		var panel := await _open(_picture_of(row[0], _state_of(row[0], row[1])))
		var commit: Button = panel.get_node("Lines/Foot/Commit")
		var got: String = panel.get_node("Lines/Foot/Reason").text
		await Alone.click(commit)
		var disabled := commit.disabled
		var dice: bool = panel.get_node("Lines/Pool").visible
		panel.free()
		if got != row[2] or not disabled or not dice or _sent != []:
			return "%s: got '%s', sent %s" % [row, got, _sent]
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var pictures: Array = KINDS.map(
			func(kind: String) -> Dictionary: return _picture_of(kind, _state_of(kind)))
	pictures.append(approach(_library, Fixtures.state("K", {"table": ["legions_unpaid"]}), 0))
	pictures.append(approach(_library, Fixtures.state("K",
			{"table": ["legions_unpaid"], "allies": 0, "actions": 0}), 1))
	var fresh := []
	for picture: Dictionary in pictures:
		var panel := await _open(picture)
		fresh.append(Alone.texts(panel))
		panel.free()
	for i in pictures.size():
		var panel := await _open(pictures[i])
		var problem := ""
		for next: int in [i, (i + 1) % pictures.size(), (i + 4) % pictures.size()]:
			var numbers := panel.get_node("Lines/Boosts/Numbers").get_children()
			if numbers.size() > 1 and panel.get_node("Lines/Boosts").visible:
				await Alone.click(numbers[1])
			panel.present(pictures[next])
			if Alone.texts(panel) != fresh[next]:
				problem = "%d after %d: expected %s, got %s" % [
					next, i, fresh[next], Alone.texts(panel)]
			var chosen := panel.get_node("Lines/Boosts/Numbers").get_children().filter(
					func(button: Button) -> bool: return button.button_pressed)
			if chosen.any(func(button: Button) -> bool: return button.text != "0"):
				problem = "a boost is still chosen"
			_sent.clear()
			if not panel.get_node("Lines/Foot/Commit").disabled:
				await Alone.click(panel.get_node("Lines/Foot/Commit"))
				if _sent != [["commit", [0]]]:
					problem = "it sends %s" % [_sent]
		panel.free()
		if problem != "":
			return problem
	return ""


## Every approach and every kind of roll, at both widths, with the most boosts.
func test_it_fits_and_tab_reaches_every_button() -> String:
	var pictures: Array = KINDS.map(
			func(kind: String) -> Dictionary: return _picture_of(kind, _state_of(kind)))
	for challenge: Dictionary in Fixtures.data().challenges:
		for changes: Dictionary in [fullest(), poorest()]:
			var state := with_challenge(challenge["id"], changes)
			for place: int in challenge["approaches"].size():
				pictures.append(approach(_library, state, place))
	for picture: Dictionary in pictures:
		for width in WIDTHS:
			var panel := await _open(picture, width)
			var numbers := panel.get_node("Lines/Boosts/Numbers").get_children()
			if not numbers.is_empty() and panel.get_node("Lines/Boosts").visible:
				await Alone.click(numbers[-1])
				panel.size = Vector2(width, 0)
				await Wide.frames(2)
			var problem := unfit(panel, width)
			if problem == "":
				problem = await unreached(panel)
			panel.free()
			if problem != "":
				return "%s at %d: %s" % [picture["title"], width, problem]
	return ""


# --- the kinds of roll ---

func _state_of(kind: String, changes: Dictionary = {}) -> GameState:
	match kind:
		"approach":
			return Fixtures.state("K", {"event": "sealed_granary"}.merged(changes))
		"step":
			return Fixtures.state("N", {"agenda": "forbidden_arts", "foundation": true}.merged(changes))
		"culmination":
			return Fixtures.state("N", {
				"agenda": "canto_magica", "foundation": true, "steps": 4}.merged(changes))
		"invest":
			return Fixtures.state("G", {"roth": [1, 0, 0, 2]}.merged(changes))
	return Fixtures.state("G", {"apprenti": 3}.merged(changes))


func _picture_of(kind: String, state: GameState) -> Dictionary:
	match kind:
		"approach":
			return approach(_library, state, 0)
		"assess", "court":
			return _action(kind, _entry(RivalActions.entries(state), kind, "verum"),
					{"rival": "verum", "facts": {"rival": "verum"}})
		"gather_allies":
			return _general(state, kind, "")
		"public_service":
			return _general(state, kind, "foresight")
		"step", "culmination":
			var entry: Dictionary = Agenda.entries(state)[0]
			return _action(kind, entry, {"place": state.agenda.id, "facts": entry["foundation"]})
	var invest := _entry(Invest.entries(state), "invest", "roth:3")
	return _action("Invest 3 in Roth", invest, {"rival": invest["contested_by"], "lines": CONTEST,
			"facts": {"have": state.influence, "need": 3}})


func _general(state: GameState, id: String, choice: String) -> Dictionary:
	var what := "allies" if id == "gather_allies" else "prestige"
	return _action(id, _entry(GeneralActions.entries(state), id, choice), {"facts": {"what": what}})


func _action(title: String, entry: Dictionary, more: Dictionary) -> Dictionary:
	return {"library": _library, "title": title, "entry": entry, "actions": 1}.merged(more)


func _entry(entries: Array, id: String, choice: String) -> Dictionary:
	return entries.filter(func(entry: Dictionary) -> bool:
			return entry["id"] == id and entry["choice"] == choice)[0]


# --- helpers ---

func _open(picture: Dictionary, width: float = 640.0) -> RollPanel:
	_sent = []
	return await open_part(PanelScene, width, picture, _sent)


## The chance, the dice and their parts, and the Backlash, as read from the texts.
func _shows_option(panel: RollPanel, preview: Dictionary, option: Dictionary) -> String:
	var chance := Dice.percent_text(option["chance"])
	if panel.get_node("Lines/Head/Chance").text != "Chance " + chance:
		return "%s is not %s" % [panel.get_node("Lines/Head/Chance").text, chance]
	if panel.get_node("Lines/Foot/Commit").text != "Roll: " + chance:
		return "the button has '%s'" % panel.get_node("Lines/Foot/Commit").text
	var sum := 0
	for text: String in Alone.texts(panel.get_node("Lines/Pool/Parts")):
		sum += text.get_slice(" ", text.get_slice_count(" ") - 1).to_int()
	var shown: int = panel.get_node("Lines/Pool/Sum").text.to_int()
	if sum != option["dice"] or shown != option["dice"]:
		return "the parts add up to %d, the sum is %d, not %d" % [sum, shown, option["dice"]]
	var backlash := Alone.texts(panel).filter(
			func(text: String) -> bool: return text.begins_with("Backlash "))
	if preview["trait_id"] != "magery":
		return "" if backlash.is_empty() else "there is %s" % [backlash]
	var want := "Backlash %s:" % Dice.percent_text(option["backlash_chance"])
	return "" if backlash.size() == 1 and backlash[0].begins_with(want) else "no '%s'" % want


## What stands behind a name among the lines.
func _term(panel: RollPanel, title: String) -> String:
	var texts := Alone.texts(panel)
	return texts[texts.find(title) + 1]


# --- helpers for every test of a challenge ---

## K with that challenge waiting, or on the table.
static func with_challenge(id: String, changes: Dictionary = {}) -> GameState:
	for challenge: Dictionary in Fixtures.data().challenges:
		if challenge["id"] == id and challenge["kind"] == "event":
			return Fixtures.state("K", {"event": id}.merged(changes))
	return Fixtures.state("K", {"table": [id]}.merged(changes))


## The one challenge of a state made by with_challenge(), as the rules show it.
static func shown(state: GameState) -> Dictionary:
	var event := Challenges.event(state)
	return Challenges.table(state)[0] if event.is_empty() else event


## The picture of one of its approaches.
static func approach(library: Library, state: GameState, place: int) -> Dictionary:
	var challenge := shown(state)
	return {
		"library": library, "title": library.approach_label(challenge["id"], place),
		"entry": challenge["entries"][place], "actions": 1,
	}


## Changes with which every line is long: many boosts, many dice, limits everywhere.
static func fullest() -> Dictionary:
	return {
		"aether": 9, "allies": 9, "apprenti": 9, "resources": 9, "prestige": 10, "scrutiny": 6,
		"stance": "aggressive", "regard": [3, 3, 3],
		"koinon": [9, 0, 0, 0], "ocelots": [9, 0, 0, 0], "kem": [9, 0, 0, 0],
	}


static func poorest() -> Dictionary:
	return {"aether": 0, "allies": 0, "apprenti": 0, "resources": 0, "prestige": 0, "influence": 0}


## A component that is as wide as its page lets it be, and as high as it needs.
static func open_part(scene: PackedScene, width: float, picture: Dictionary, sent: Array) -> Control:
	var part := await Alone.open(scene, Vector2(width, 0), picture, sent)
	part.size = Vector2(width, 0)
	await Alone.frame()
	return part


## Names what reaches out of a component or is cut off in it.
static func unfit(part: Control, width: float) -> String:
	if part.size.x != width:
		return "it is %s wide" % part.size.x
	for control: Control in Alone.in_sight(part):
		if not part.get_global_rect().grow(0.5).encloses(control.get_global_rect()):
			return "%s is at %s, outside %s" % [
				control.name, control.get_global_rect(), part.get_global_rect()]
		if control is Label and control.get_visible_line_count() < control.get_line_count():
			return "'%s' is cut off" % control.text
	return ""


## Moves the focus with Tab past everything, and names an enabled button it missed.
static func unreached(part: Node) -> String:
	var left := Alone.buttons(part).filter(func(button: Button) -> bool: return not button.disabled)
	for i in Alone.buttons(part).size() + Alone.badges(part).size() + 2:
		await Wide.press(KEY_TAB)
		left.erase(Alone.root().gui_get_focus_owner())
	return "" if left.is_empty() else "Tab does not reach '%s'" % left[0].text
