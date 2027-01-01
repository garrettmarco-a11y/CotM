extends RefCounted
## The page of the nine actions and of what came of the last one: 6.7, E7, E10 to E13 and
## B6 of hub/specs/play-screen.md, with A1 and A2 of hub/specs/season-and-stances.md, R9
## and W4 of hub/specs/arenas-and-influence.md and G4 to G10 of hub/specs/agendas.md.
##
## The entries of some actions may or may not have `outcomes`. _picture() makes either
## kind from whatever the rules give, and what is said must not depend on it.

const PageScene := preload("res://scenes/ui/actions_page.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Approaches := preload("res://tests/test_ui_approach_list.gd")
const Council := preload("res://tests/test_ui_council_page.gd")
const FindSeed := preload("res://tests/find_seed.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")
const Shared := preload("res://tests/test_ui_library.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")
const SIZE := Vector2(660, 492)
const LINES := "Parts/Columns/Chosen/Lines/"
const ROLL := LINES + "Roll/Lines/"
const COMMIT := ROLL + "Foot/Commit"
const BACK := ROLL + "Foot/Back"
const VOTE := LINES + "Vote/Foot/Commit"
const END := "Parts/Foot/End"
const CONTINUE := "Parts/Foot/Continue"
## In the order of A1.
const NAMES := {
	"invest": "Invest",
	"take_opportunity": "Take an opportunity",
	"further_agenda": "Further your Agenda",
	"assess": "Assess a rival",
	"court": "Court a rival",
	"gather": "Gather Æther or Resources",
	"gather_allies": "Gather Allies",
	"public_service": "Do a public service",
	"lie_low": "Lie low",
}
const NO_ACTIONS := "You have no actions left this season."
const ASK := "Choose an action. You will see what it costs and what can follow before you do it."
const W4 := {"roth": [1, 0, 0, 2]}
const G7A := {
	"agenda": "grand_councilor", "steps": 2, "regard": [2, -1, 0],
	"indago": [2, 0, 0, 0], "aedilis": [2, 0, 0, 0],
}
const G7B := {
	"agenda": "grand_councilor", "steps": 2, "regard": [2, 0, 0], "indago": [2, 0, 0, 0],
}
## Fixture, changes, action, choice, boosts. One for each kind of roll and of choice.
const EVERY_ACTION := [
	["G", W4, "invest", "roth:3", 1],
	["G", {}, "invest", "kem:2", 0],
	["K", {"table": ["legions_unpaid", "alisei_ledger"]}, "take_opportunity", "alisei_ledger:0", 1],
	["K", {"table": ["legions_unpaid"]}, "take_opportunity", "legions_unpaid:0", 0],
	["N", {"agenda": "canto_magica", "foundation": true}, "further_agenda", "", 1],
	["N", {"agenda": "forbidden_arts", "foundation": true, "steps": 1}, "further_agenda", "", 0],
	["N", {"agenda": "imperium", "foundation": true, "steps": 2}, "further_agenda", "charisma", 1],
	["N", {"agenda": "imperium", "foundation": true, "steps": 3}, "further_agenda", "potence", 2],
	["N", {"agenda": "grand_councilor"}, "further_agenda", "", 0],
	["N", {"agenda": "canto_magica", "foundation": true, "steps": 4}, "further_agenda", "", 3],
	["N", {"agenda": "imperium", "foundation": true, "steps": 4}, "further_agenda", "charisma", 3],
	["N", {"agenda": "imperium", "foundation": true, "steps": 4}, "further_agenda", "potence", 2],
	["G", {"evidence": [1, 0, 0], "known": [1, 0, 0]}, "assess", "verum", 1],
	["G", {}, "court", "vendex", 2],
	["G", {}, "gather", "aether", 0],
	["G", {}, "gather", "resources", 0],
	["G", {}, "gather_allies", "", 0],
	["G", {}, "public_service", "charisma", 0],
	["G", {}, "public_service", "foresight", 1],
	["G", {}, "lie_low", "", 0],
]

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []
## Whether _picture() gives the entries their `outcomes`.
var _listed := false


# --- the rows ---

func test_e10_the_nine_rows() -> String:
	var page := await _open(GameFixtures.game("F", {"step": "actions", "influence": 3}))
	var got := Alone.texts(page.get_node("Parts/Columns/List"))
	var want := []
	for id: String in NAMES:
		want.append_array(["", NAMES[id]])
		if id == "take_opportunity":
			want.append("There is no opportunity on the table.")
		elif id == "further_agenda":
			want.append("You need 4 Influence in one region. The most you have in any is 0.")
	var problem := _first([
		_differs("the rows", got, want),
		_differs("the end", _text(page, END), "End your actions: 3 left will be lost"),
		_differs("the right column", _right(page), [ASK]),
	])
	page.free()
	if problem != "":
		return problem

	page = await _open(GameFixtures.game("F", {"step": "actions", "actions": 0}))
	want = []
	for id: String in NAMES:
		want.append_array(["", NAMES[id], NO_ACTIONS])
	var end: Button = page.get_node(END)
	problem = _first([
		_differs("with no actions", Alone.texts(page.get_node("Parts/Columns/List")), want),
		_differs("the end", end.text, "End your actions"),
		_differs("the ways forward", _forward(page), [end]),
	])
	for id: String in NAMES:
		if not _is_dimmed(page, id):
			problem = "%s is not dimmed" % id
	await _click(page, END)
	page.free()
	return _first([problem, _differs("it sent", _sent, [["end_actions", []]])])


## B6. Each action with a reason of its own, and every action with none left.
func test_b6_what_is_not_available() -> String:
	var rows := [
		["G", {"influence": 0}, "invest", "kem:1", "You have no unused Influence."],
		["K", {"table": ["alisei_ledger"], "influence": 0}, "take_opportunity", "alisei_ledger:0",
				"You are short of 1 unused Influence."],
		["N", {"agenda": "canto_magica", "verum": [2, 2, 0, 0]}, "further_agenda", "",
				"You need 2 Influence in each of 2 Orders besides your own. You have that in 1."],
		["N", {"agenda": "forbidden_arts", "foundation": true, "aether": 0}, "further_agenda", "",
				"This step costs 1 Æther, and you have none."],
		["N", {"agenda": "imperium", "foundation": true, "done": ["further_agenda"]},
				"further_agenda", "charisma", "You have already worked on your Agenda this season."],
		["N", G7A.merged({"prestige": 3}), "further_agenda", "", "You need 4 Prestige. You have 3."],
		["G", {"finished": [true, true, true]}, "assess", "verum",
				"Ilvaren has finished. There is nothing left to find out."],
		["G", {"regard": [3, 3, 3]}, "court", "verum", "Ilvaren could not like you better."],
		["G", {"aether": 10, "resources": 10}, "gather", "aether",
				"You have 10 Æther, and can have no more."],
		["G", {"allies": 10}, "gather_allies", "", "You have 10 Allies, and can have no more."],
		["G", {"prestige": 10}, "public_service", "charisma",
				"You have 10 Prestige, and can have no more."],
		["G", {"scrutiny": 0}, "lie_low", "", "Nobody is watching you. Your Scrutiny is 0."],
	]
	for action: Array in EVERY_ACTION:
		rows.append([action[0], action[1].merged({"actions": 0}), action[2], action[3], NO_ACTIONS])
	for row: Array in rows:
		for listed: bool in [false, true]:
			_listed = listed
			var problem := await _cannot(row)
			if problem != "":
				return "%s, outcomes %s: %s" % [row, listed, problem]
	return ""


func _cannot(row: Array) -> String:
	var game := GameFixtures.game(row[0], row[1])
	var before := game.snapshot()
	var page := await _open(game)
	var problem := "" if _is_dimmed(page, row[2]) else "it is not dimmed"
	# Nothing left is the reason of the first choice too, whichever that is.
	if row[4] not in Alone.texts(_row(page, row[2])):
		problem = "its row has %s" % [Alone.texts(_row(page, row[2]))]
	await _choose(page, row[2], row[3])
	var commit := _commit(page, row[2])
	if not commit.is_visible_in_tree() or not commit.disabled:
		problem = "it is not open, or can be done"
	if row[4] not in _right(page):
		problem = "the reason is not among %s" % [_right(page)]
	await _click_it(page, commit)
	page.free()
	return _first([problem, _differs("it sent", _sent, []),
		"" if game.snapshot() == before else "the state changed"])


func test_nothing_on_the_table_can_be_opened() -> String:
	var page := await _open(GameFixtures.game("G"))
	await _click_it(page, _row(page, "take_opportunity").get_node("Press"))
	var got := _right(page)
	page.free()
	return _differs("the right column", got, ["There is no opportunity on the table."])


## One choice that cannot be made among others that can.
func test_a_choice_that_is_not_available_says_why() -> String:
	var game := GameFixtures.game("G", {
		"influence": 1, "aedilis": [10, 0, 0, 0], "aether": 10, "regard": [3, 0, 0],
		"finished": [false, true, false],
	})
	# Action, the choice, its button, its reason.
	var rows := [
		["invest", "aedilis:1", "Choices/Options/aedilis",
				"You have 10 Influence in Ordo Aedilis, and can have no more."],
		["invest", "kem:3", "Amounts/Options/3", "You have 1 unused Influence, and this is 3."],
		["gather", "aether", "Choices/Options/aether", "You have 10 Æther, and can have no more."],
		["court", "verum", "Choices/Options/verum", "Ilvaren could not like you better."],
		["assess", "vendex", "Choices/Options/vendex",
				"Hesh-Karu has finished. There is nothing left to find out."],
	]
	var page := await _open(game)
	var quiet := page.get_theme_color("font_color", "QuietLabel")
	for row: Array in rows:
		await _choose(page, row[0], row[1])
		var button: Button = page.get_node(LINES + row[2])
		var commit: Button = page.get_node(COMMIT)
		var right: bool = (not _is_dimmed(page, row[0]) and commit.disabled
				and button.get_theme_color("font_color") == quiet and row[3] in _right(page))
		await _click(page, COMMIT)
		if not right or _sent != []:
			var got := _right(page)
			page.free()
			return "%s: got %s, sent %s" % [row, got, _sent]
	page.free()
	return ""


# --- investing ---

func test_e11_roth_with_3() -> String:
	var game := GameFixtures.game("G", W4)
	var before := game.snapshot()
	var page := await _open(game)
	await _choose(page, "invest", "roth:3")
	var problem := _differs("the lines", Alone.texts(page.get_node(ROLL + "Terms")), [
		"Price", "1 action, 3 unused Influence",
		"Contested by Casimir, who has 2 there",
		"If you win", "3 go in, 1 becomes 4. You lead Roth: +1 Influence each season",
		"If you lose", "1 goes in, 1 becomes 2. 2 are wasted",
		"Either way", "Casimir's Regard falls from 0 to -1",
	])
	if _text(page, ROLL + "Difficulty") != "Against Casimir's 4 dice. Reach their successes; a tie is yours":
		problem = "the difficulty is '%s'" % _text(page, ROLL + "Difficulty")
	for boosts in 3:
		await _boost(page, boosts)
		problem = _first([problem, _differs("with %d boosts" % boosts,
				_text(page, COMMIT), "Roll: %s" % ["50%", "64%", "75%"][boosts])])
	page.free()
	return _first([problem, _differs("it sent", _sent, []),
		"" if game.snapshot() == before else "looking changed the state"])


func test_what_an_investment_would_do() -> String:
	# Changes to G, choice, the lines under the price.
	var rows := [
		[{"aedilis": [9, 0, 5, 0]}, "aedilis:3",
				["It gives", "1 goes in, 9 becomes 10. 2 are wasted. You lead Ordo Aedilis"]],
		[{}, "kem:2", ["It gives", "2 go in, 0 becomes 2. Nobody leads the Kemish Lowlands"]],
		[{"koinon": [2, 0, 0, 0]}, "koinon:1",
				["It gives", "1 goes in, 2 becomes 3. You lead the Koinon: +1 die on Foresight"]],
		[{}, "verum:1", ["Contested by Ilvaren, who has 2 there",
				"If you win", "1 goes in, 0 becomes 1", "If you lose", "0 go in, it stays 0. 1 is wasted",
				"Either way", "Ilvaren's Regard falls from 1 to 0"]],
		[{"ocelots": [0, 0, 0, 4], "regard": [1, -1, -3]}, "ocelots:3",
				["Contested by Casimir, who has 4 there",
				"If you win", "3 go in, 0 becomes 3. Casimir leads the Obsidian Ocelots",
				"If you lose", "1 goes in, 0 becomes 1. 2 are wasted. Casimir leads the Obsidian Ocelots",
				"Either way", "Casimir's Regard stays -3"]],
	]
	for row: Array in rows:
		var page := await _open(GameFixtures.game("G", row[0]))
		await _choose(page, "invest", row[1])
		var got := Alone.texts(page.get_node(ROLL + "Terms"))
		page.free()
		var price := "1 action, %s unused Influence" % row[1].get_slice(":", 1)
		if got != ["Price", price] + row[2]:
			return "%s: got %s" % [row, got]
	return ""


func test_investments_carried_out() -> String:
	return await _in_turn([
		[["G", {"aedilis": [9, 0, 5, 0]}, "invest", "aedilis:3", 0], null,
				["You invest 3 in Ordo Aedilis: 1 goes in, 2 are wasted.",
				"Your Influence in Ordo Aedilis 9 to 10 (+1 of +3): Invest."]],
		[["G", W4, "invest", "roth:3", 0], true,
				["You invest 3 in Roth, against Casimir, and win: 3 go in.",
				"Your Influence in Roth 1 to 4 (+3): Invest.", "Regard of Casimir 0 to -1 (-1): Invest."]],
		[["G", W4, "invest", "roth:3", 2], false,
				["You invest 3 in Roth, against Casimir, and lose: 1 goes in, 2 are wasted.",
				"Your Influence in Roth 1 to 2 (+1): Invest.", "Allies 2 to 0 (-2): a boost for Invest."]],
	])


# --- the Agenda ---

func test_e12_the_vote() -> String:
	var rows := [
		[G7A, "4 to 1, passes",
				"4 to 1. It needs at least 4 for, and more for than against. It would pass.",
				{"indago": ["No leader", "For, 1 vote", "Votes as you do"],
				"verum": ["Ilvaren", "For, 1 vote", "Regard 2"], "ars": ["You", "For, 1 vote"],
				"vendex": ["Hesh-Karu", "Against, 1 vote", "Regard -1"],
				"aedilis": ["No leader", "For, 1 vote", "Votes as you do"],
				"rutilis": ["Casimir", "Abstains, 1 vote", "Regard 0"]}],
		[G7B, "3 to 0, fails",
				"3 to 0. It needs at least 4 for, and more for than against. It would fail.",
				{"aedilis": ["No leader", "Abstains, 1 vote", "Nobody leads it"],
				"vendex": ["Hesh-Karu", "Abstains, 1 vote", "Regard 0"]}],
		[G7A.merged({"regard": [2, -1, -2], "finished": [false, true, true]}, true),
				"4 to 4, a tie, fails",
				"4 to 4, a tie. It needs at least 4 for, and more for than against. It would fail.",
				{"vendex": ["Hesh-Karu", "Against, 2 votes", "Regard -1"]}],
	]
	for row: Array in rows:
		for listed: bool in [false, true]:
			_listed = listed
			var game := GameFixtures.game("N", row[0])
			var before := game.snapshot()
			var page := await _open(game)
			await _choose(page, "further_agenda", "")
			var problem := _first([
				_differs("the button", _text(page, VOTE), "Put it to the table: " + row[1]),
				_differs("the count", _text(page, LINES + "Vote/Count"), row[2]),
				_differs("what follows", _text(page, LINES + "Vote/Follows"), "If it passes, your Agenda"
						+ " is completed and the game ends. If it fails: -1 Prestige."),
				_differs("the price", _text(page, LINES + "Vote/Price"), "Price: 1 action"),
				"the button is disabled" if page.get_node(VOTE).disabled else "",
				"a roll is shown" if page.get_node(LINES + "Roll").visible else "",
			])
			for order: String in row[3]:
				var seat := page.get_node(LINES + "Vote/Table/%s/%s" % [Council.SEATS[order], order])
				problem = _first([problem,
						_differs(order, Alone.texts(seat).slice(1), row[3][order])])
			await _click(page, VOTE)
			page.free()
			problem = _first([problem, _differs("it sent", _sent, [["act", ["further_agenda", "", 0]]]),
					"" if game.snapshot() == before else "looking changed the state"])
			if problem != "":
				return "%s: %s" % [row[1], problem]
	return ""


## The story is that of what was tried, and the last roll ends the game.
func test_the_agenda_carried_out() -> String:
	var canto := {"agenda": "canto_magica", "foundation": true}
	var imperium := {"agenda": "imperium", "foundation": true}
	return await _in_turn([
		[["N", canto, "further_agenda", "", 0], true,
				[_library.agenda_step("canto_magica", 0, "success"),
				"Steps of your Agenda 0 to 1 (+1): Further your Agenda."]],
		[["N", canto.merged({"steps": 2}), "further_agenda", "", 1], false,
				[_library.agenda_step("canto_magica", 2, "failure")]],
		[["N", canto.merged({"steps": 3}), "further_agenda", "", 2], true,
				[_library.agenda_step("canto_magica", 3, "success")]],
		[["N", canto.merged({"steps": 4}), "further_agenda", "", 3], false,
				[_library.agenda_culmination("canto_magica", "failure")]],
		[["N", canto.merged({"steps": 4}), "further_agenda", "", 3], true,
				[_library.agenda_completed("canto_magica", "player"), "You complete Canto Magica."]],
		[["N", imperium, "further_agenda", "charisma", 1], false,
				[_library.agenda_step("imperium", 0, "failure")]],
		[["N", imperium.merged({"steps": 1}), "further_agenda", "potence", 2], true,
				[_library.agenda_step("imperium", 1, "success")]],
		[["N", imperium.merged({"steps": 4}), "further_agenda", "potence", 3], true,
				[_library.agenda_completed("imperium", "player"),
				"You complete Imperium, in the Kemish Lowlands."]],
		[["N", G7A, "further_agenda", "", 0], null,
				[_library.agenda_completed("grand_councilor", "player"),
				"Grand Councilor: 4 for, 1 against. It passes."]],
		[["N", G7B, "further_agenda", "", 0], null,
				[_library.agenda_culmination("grand_councilor", "failure"),
				"Grand Councilor: 3 for, 0 against. It fails.",
				"Prestige 4 to 3 (-1): Further your Agenda."]],
	])


func test_imperium_with_both_traits() -> String:
	var page := await _open(GameFixtures.game("N",
			{"agenda": "imperium", "foundation": true, "steps": 1, "potence": 2, "allies": 0}))
	await _click_it(page, _row(page, "further_agenda").get_node("Press"))
	var got := _right(page)
	await _click(page, LINES + "Choices/Options/charisma")
	var charisma := [_text(page, COMMIT), "You have no Allies to add." in _right(page)]
	await _click(page, LINES + "Choices/Options/potence")
	var potence := [_text(page, COMMIT), "Boost with Resources" in _right(page)]
	page.free()
	return _first([
		_differs("the right column", got, [_library.agenda_step("imperium", 1, "text"),
				"Steps done: 1 of 4", "How?", "Charisma, 50%", "Potence, 25%"]),
		_differs("Charisma", charisma, ["Roll: 50%", true]),
		_differs("Potence", potence, ["Roll: 25%", true]),
	])


# --- opportunities ---

## E7, for what is on the table: every approach, both ways.
func test_e7_every_approach_of_every_opportunity() -> String:
	var seen := 0
	for challenge: Dictionary in Fixtures.data().challenges:
		if challenge["kind"] != "opportunity":
			continue
		for place: int in challenge["approaches"].size():
			for success: bool in [true, false]:
				if not success and challenge["approaches"][place]["trait"] == "none":
					continue
				seen += 1
				var problem := await _takes(challenge, place, success)
				if problem != "":
					return "%s:%d %s: %s" % [challenge["id"], place, success, problem]
	return "" if seen > 20 else "only %d were played" % seen


func _takes(challenge: Dictionary, place: int, success: bool) -> String:
	var id: String = challenge["id"]
	var choice := "%s:%d" % [id, place]
	var boosts := 2 if success and choice == Approaches.NEEDS_BOOSTS else 0
	var other := "koinon_price" if id != "koinon_price" else "legions_unpaid"
	var changes := {"table": [other, id]}
	var game := GameFixtures.game("K", changes)
	var before := game.snapshot()
	var page := await _open(game)
	await _choose(page, "take_opportunity", choice)
	var list: ApproachList = page.get_node(LINES + "Approaches")
	var problem := _first([
		Approaches.before(Approaches._rows(list)[place], challenge, place,
				Fixtures.state("K", changes), _library),
		"" if challenge["text"] == "" or _library.challenge_text(id) in _right(page) else "no text",
		_differs("its button", _text(page, LINES + "Choices/Options/" + id),
				"%s\n3 seasons left, counting this one" % _library.challenge_title(id)),
		"" if game.snapshot() == before else "looking changed the state",
	])
	if problem != "":
		page.free()
		return problem
	if boosts > 0:
		await _click_it(page, list.get_node("RollPanel/Lines/Boosts/Numbers").get_child(boosts))
	await _click_it(page, list.get_node("RollPanel/Lines/Foot/Commit"))
	problem = _differs("it sent", _sent, [["act", ["take_opportunity", choice, boosts]]])
	if problem == "":
		_fix(game, "take_opportunity", choice, boosts, success)
		problem = await _obeys(page, game)
	if problem == "":
		problem = _first([
			Approaches.after(_right(page), challenge, place, success,
					game.view()["log"].slice(game.log_from()), _library),
			_differs("the title", _right(page)[0], "%s: %s" % [
					challenge["title"], _library.approach_label(id, place)]),
		])
	page.free()
	return problem


func test_the_only_opportunity_is_open_at_once() -> String:
	var page := await _open(GameFixtures.game("K",
			{"table": [{"id": "legions_unpaid", "seasons_left": 1}]}))
	await _click_it(page, _row(page, "take_opportunity").get_node("Press"))
	var got := _right(page)
	page.free()
	return _differs("the right column", got.slice(0, 5), ["Which one?",
			"The Unpaid Legion\n1 season left, counting this one", "Where: Roth",
			_library.challenge_text("legions_unpaid"), ""])


# --- every action ---

## E13. What stands there for each number of boosts is what the entry says.
func test_e13_each_kind_of_roll_with_each_number_of_boosts() -> String:
	var panels := Parts.new()
	var seen := 0
	for row: Array in EVERY_ACTION:
		for listed: bool in [false, true]:
			_listed = listed
			var game := GameFixtures.game(row[0], row[1])
			var before := game.snapshot()
			var rng_before := game._state.rng.state
			var entry := _entry(game, row[2], row[3])
			var page := await _open(game)
			await _choose(page, row[2], row[3])
			var problem := ""
			if RollPanel.has_roll(entry):
				seen += 1
				var panel: RollPanel = _commit(page, row[2]).get_node("../../..")
				if entry["preview"]["options"].size() < 2:
					problem = "it has no boosts"
				for option: Dictionary in entry["preview"]["options"]:
					await _click_it(page,
							panel.get_node("Lines/Boosts/Numbers").get_child(option["boosts"]))
					problem = _first([problem, panels._shows_option(panel, entry["preview"], option)])
			elif "No roll. This always works" not in _right(page):
				problem = "it does not say that it always works"
			page.free()
			problem = _first([problem, _differs("it sent", _sent, []),
				"" if game.snapshot() == before else "looking changed the state",
				"" if game._state.rng.state == rng_before else "looking drew from the generator"])
			if problem != "":
				return "%s: %s" % [row, problem]
	return "" if seen > 20 else "only %d rolls were seen" % seen


## Chosen and committed by clicks, carried out by the rules, and told of.
func test_each_action_carried_out() -> String:
	var rows := []
	for row: Array in EVERY_ACTION:
		var rolls := RollPanel.has_roll(_entry(GameFixtures.game(row[0], row[1]), row[2], row[3]))
		for success: Variant in ([true, false] if rolls else [null]):
			rows.append([row, success, []])
	return await _in_turn(rows)


## Each of `rows` is [[fixture, changes, action, choice, boosts], success, texts that the
## result must have]. Without a roll, success is null.
func _in_turn(rows: Array) -> String:
	for row: Array in rows:
		for listed: bool in [false, true]:
			_listed = listed
			var problem := await _carries_out(row[0], row[1], row[2])
			if problem != "":
				return "%s, %s: %s" % [row[0], row[1], problem]
	return ""


func _carries_out(row: Array, success: Variant, wanted: Array) -> String:
	var id: String = row[2]
	var game := GameFixtures.game(row[0], row[1])
	# Something was logged before, and is not told again.
	game._state.change_influence(1, "stance:wary")
	var page := await _open(game)
	await _choose(page, id, row[3])
	if row[4] > 0:
		await _click_it(page, _commit(page, id).get_node("../../Boosts/Numbers").get_child(row[4]))
	await _click_it(page, _commit(page, id))
	var problem := _differs("it sent", _sent, [["act", [id, row[3], row[4]]]])
	if problem == "" and success != null:
		_fix(game, id, row[3], row[4], success)
	if problem == "":
		problem = await _obeys(page, game)
	if problem != "":
		page.free()
		return problem

	var got := _right(page)
	var log_entries: Array = game.view()["log"]
	var changes := 0
	for place in range(game.log_from(), log_entries.size()):
		if log_entries[place]["kind"] == "change":
			changes += 1
			wanted = wanted + [LogLines.line(_library, log_entries, place)]
	for text: String in wanted:
		if got.count(text) != 1:
			problem = "'%s' is not there once: %s" % [text, got]
	var over: bool = game.view()["ending"] != ""
	var counts := got.filter(func(text: String) -> bool:
			return " success" in text and (text.ends_with("it works.") or text.ends_with("it fails.")))
	if success != null and (counts.size() != 1
			or counts[0].ends_with("it works.") != success):
		problem = "the count is %s" % [counts]
	if changes == 0 or got.any(func(text: String) -> bool: return text.contains(": Wary.")):
		problem = "it tells of the wrong changes: %s" % [got]
	if id != "take_opportunity" and got[0] != NAMES[id]:
		problem = "the title is '%s'" % got[0]
	if over:
		problem = _first([problem,
			_differs("the way forward", _forward(page), [page.get_node(CONTINUE)]),
			_differs("the buttons", Alone.buttons(page).size(), 1),
			_differs("Continue", _text(page, CONTINUE), "See how it ends")])
	else:
		# The left column was read again, and any action takes the place of the result.
		problem = _first([problem, _differs("the end", _text(page, END),
				"End your actions: 2 left will be lost")])
		await _click_it(page, _row(page, "invest").get_node("Press"))
		if page.get_node(LINES + "Result").is_visible_in_tree():
			problem = "the result is still there"
	page.free()
	return problem


# --- changes cut off by a limit ---

func test_gather_at_9_with_outcomes() -> String:
	var shown := _picture(GameFixtures.game("G", {"aether": 9}))
	for entry: Dictionary in shown["actions"]:
		if entry["id"] == "gather" and entry["choice"] == "aether":
			entry["outcomes"] = [{"success": [{
				"who": "player", "what": "aether", "where": "", "before": 9, "after": 10,
				"amount": 1, "due": 3,
			}]}]
			# So that it can only have been read from there.
			entry.erase("gives")
			entry.erase("after")
	var page := await _open_picture(shown)
	await _choose(page, "gather", "aether")
	var got := _right(page)
	page.free()
	return _differs("the right column", got, ["What?", "Æther", "Resources", "Gather Æther",
			"No roll. This always works", "Price", "1 action", "It gives",
			"+3 Æther (only 1 fits), 9 to 10", "Do it", "Back", ""])


func test_before_and_after_without_a_roll() -> String:
	# Changes to G, action, choice, what it gives.
	var rows := [
		[{}, "gather", "aether", "+3 Æther, 3 to 6"],
		[{"order": "indago"}, "gather", "aether", "+2 Æther, 3 to 5"],
		[{"aether": 9}, "gather", "aether", "+3 Æther (only 1 fits), 9 to 10"],
		[{}, "gather", "resources", "+2 Resources, 2 to 4"],
		[{}, "lie_low", "", "-2 Scrutiny, 2 to 0"],
		[{"scrutiny": 1}, "lie_low", "", "-2 Scrutiny (only 1 can be lost), 1 to 0"],
	]
	for row: Array in rows:
		for listed: bool in [false, true]:
			_listed = listed
			var page := await _open(GameFixtures.game("G", row[0]))
			await _choose(page, row[1], row[2])
			var got := Alone.texts(page.get_node(ROLL + "Terms"))
			page.free()
			if got != ["Price", "1 action", "It gives", row[3]]:
				return "%s, outcomes %s: got %s" % [row, listed, got]
	return ""


# --- what is known of the rivals ---

func test_the_rivals_to_choose_from() -> String:
	var page := await _open(GameFixtures.game("G", {
		"evidence": [1, 2, 0], "known": [1, 2, 0], "finished": [false, false, true],
	}))
	await _click_it(page, _row(page, "assess").get_node("Press"))
	var assess := _right(page)
	await _click_it(page, _row(page, "court").get_node("Press"))
	var court := _right(page)
	page.free()
	return _first([
		_differs("Assess", assess, ["Whom?", "Ilvaren\nEvidence 1. What they want is Scholarly.",
				"Hesh-Karu\nEvidence 2. They are working on Grand Councilor.",
				"Casimir\nEvidence 0. They have finished Forbidden Arts. They have 2 votes.",
				"Casimir has finished. There is nothing left to find out."]),
		_differs("Court", court,
				["Whom?", "Ilvaren\nRegard 1", "Hesh-Karu\nRegard -1", "Casimir\nRegard 0"]),
	])


# --- results ---

func test_no_result_after_delegate() -> String:
	for command: Array in [["delegate", ["aether"]], ["skip_delegate", []]]:
		var game := GameFixtures.game("F", {"step": "delegate"})
		game._state.change_influence(1, "stance:wary")
		var answer: Dictionary = game.callv(command[0], command[1])
		var page := await _open(game)
		var got := _right(page)
		page.free()
		if not answer["ok"] or game.view()["step"] != "actions" or got != [ASK]:
			return "after %s: %s, %s" % [command, answer, got]
	return ""


func test_action_result_and_continue() -> String:
	for ends: bool in [true, false]:
		var game := GameFixtures.game("N", G7A)
		game.act("further_agenda")
		var shown := _picture(game)
		shown["ends_next"] = ends
		var page := await _open_picture(shown)
		var problem := _first([
			_differs("the page", shown["page"], "action_result"),
			_differs("Continue", _text(page, CONTINUE), "See how it ends" if ends else "Continue"),
			_differs("the buttons", Alone.buttons(page), [page.get_node(CONTINUE)]),
			_differs("the ways forward", _forward(page), [page.get_node(CONTINUE)]),
			_misfit(page), await Parts.unreached(page),
		])
		await _click(page, CONTINUE)
		page.free()
		problem = _first([problem, _differs("it sent", _sent, [["next_page", []]])])
		if problem != "":
			return problem
	return ""


# --- choosing and going back ---

func test_back_leads_to_the_choice_before() -> String:
	# Action, choice, the button that has the focus after Back.
	var rows := [
		["invest", "roth:3", LINES + "Amounts/Options/3"],
		["court", "vendex", LINES + "Choices/Options/vendex"],
		["lie_low", "", "Parts/Columns/List/Rows/lie_low/Press"],
	]
	var page := await _open(GameFixtures.game("G", W4))
	var problem := ""
	for row: Array in rows:
		await _choose(page, row[0], row[1])
		await _click(page, BACK)
		var button: Button = page.get_node(row[2])
		if page.get_node(LINES + "Roll").visible or button.button_pressed:
			problem = "%s: it is still open" % [row]
		if Alone.root().gui_get_focus_owner() != button:
			problem = "%s: the focus is at %s" % [row, Alone.root().gui_get_focus_owner()]
	page.free()
	return _first([problem, _differs("it sent", _sent, [])])


## Another arena with the same amount, and the amount is then that of the command.
func test_arenas_can_be_compared() -> String:
	var page := await _open(GameFixtures.game("G", W4))
	await _choose(page, "invest", "roth:3")
	await _boost(page, 1)
	await _click(page, LINES + "Choices/Options/kem")
	var title := _text(page, ROLL + "Head/Title")
	await _click(page, LINES + "Amounts/Options/2")
	await _wait()
	await _click(page, COMMIT)
	page.free()
	return _first([_differs("the title", title, "Invest 3 in the Kemish Lowlands"),
		_differs("it sent", _sent, [["act", ["invest", "kem:2", 0]]])])


## With the keyboard alone, the focus is at the action that was taken.
func test_the_focus_after_an_action() -> String:
	var game := GameFixtures.game("G")
	var page := await _open(game)
	_row(page, "lie_low").get_node("Press").grab_focus()
	await Wide.press(KEY_ENTER)
	page.get_node(COMMIT).grab_focus()
	await Wide.press(KEY_ENTER)
	var problem := _differs("it sent", _sent, [["act", ["lie_low", "", 0]]])
	if problem == "":
		problem = await _obeys(page, game)
	var focused := Alone.root().gui_get_focus_owner()
	if problem == "" and focused != _row(page, "lie_low").get_node("Press"):
		problem = "the focus is at %s" % focused
	page.free()
	return problem


# --- present, size and Tab ---

func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var acted := GameFixtures.game("G", W4)
	acted.act("court", "vendex", 1)
	var completed := GameFixtures.game("N", G7A)
	completed.act("further_agenda")
	var pictures := [
		_picture(GameFixtures.game("G", W4)),
		_picture(GameFixtures.game("N", {"agenda": "imperium", "foundation": true, "actions": 0})),
		_picture(acted), _picture(completed),
	]
	for first: Dictionary in pictures:
		for second: Dictionary in pictures:
			var fresh := await _open_picture(second)
			var want := Alone.texts(fresh)
			fresh.free()
			var untouched: Dictionary = first["view"].duplicate(true)
			var page := await _open_picture(first)
			var once := Alone.texts(page)
			page.present(first)
			var twice := Alone.texts(page)
			if first["page"] == "actions":
				await _choose(page, "invest", "roth:2")
				if page.get_node(ROLL + "Boosts").visible:
					await _boost(page, 1)
			page.present(second)
			var got := Alone.texts(page)
			var opened := Alone.buttons(page).filter(
					func(button: Button) -> bool: return button.button_pressed)
			page.free()
			if once != twice:
				return "the same picture gave %s, then %s" % [once, twice]
			if got != want or not opened.is_empty():
				return "expected %s, got %s with %s open" % [want, got, opened]
			if first["view"] != untouched or _sent != []:
				return "the picture was changed, or it sent %s" % [_sent]
	return ""


## Each action open in turn, with much and with nothing, each Agenda and each opportunity.
func test_it_fits_and_everything_can_be_reached() -> String:
	var opportunities := []
	for challenge: Dictionary in Fixtures.data().challenges:
		if challenge["kind"] == "opportunity":
			opportunities.append(challenge["id"])
	var rows := []
	for changes: Dictionary in [Parts.fullest(), Parts.poorest()]:
		for id: String in NAMES:
			if id not in ["take_opportunity", "further_agenda"]:
				rows.append(["G", changes.merged({"evidence": [2, 2, 2], "known": [2, 2, 2],
						"finished": [true, true, false], "ocelots": [9, 0, 0, 10],
						"vendex": [0, 0, 10, 0]}, true), id])
		for id: String in opportunities:
			rows.append(["K", changes.merged({"table": [id] + opportunities.filter(
					func(other: String) -> bool: return other != id)}), "take_opportunity"])
		for agenda: String in Balance.AGENDAS:
			for steps: int in [0, 1, Balance.AGENDAS[agenda]["steps"]]:
				for foundation: bool in [true, false]:
					rows.append(["N", changes.merged({"agenda": agenda, "steps": steps,
							"foundation": foundation}), "further_agenda"])
	for row: Array in rows:
		_listed = not _listed
		var problem := await _fits_open(row)
		if problem != "":
			return "%s: %s" % [row, problem]
	return ""


func _fits_open(row: Array) -> String:
	var game := GameFixtures.game(row[0], row[1])
	var page := await _open(game)
	var problem := _misfit(page)
	# The last choice of each action, and for Invest a contested arena with a long name.
	var choice := ""
	for entry: Dictionary in game.actions():
		if entry["id"] == row[2]:
			choice = entry["choice"]
	if row[2] == "invest":
		choice = "ocelots:3"
	elif row[2] == "take_opportunity":
		choice = "%s:1" % row[1]["table"][0]
	await _choose(page, row[2], choice)
	await _wait()
	var commit := _commit(page, row[2])
	var body: Control = page.get_node("Parts/Columns/Chosen")
	problem = _first([problem, _misfit(page)])
	# What was opened by a choice comes into sight by itself.
	if problem == "" and page.get_node(LINES + "Choices").visible and not (
			body.get_global_rect().grow(0.5).encloses(commit.get_global_rect())):
		problem = "the button is at %s, out of sight" % commit.get_global_rect()
	if problem == "":
		problem = await Parts.unreached(page)
	page.free()
	return problem


func test_a_long_result_fits() -> String:
	for id: String in ["ithgar_restrictions", "vault_of_vendex", "alisei_ledger"]:
		var game := GameFixtures.game("K", {"table": [id]})
		var choice := ""
		for entry: Dictionary in game.table()[0]["entries"]:
			if entry["available"] and entry.has("preview"):
				choice = entry["choice"]
		var answer := game.act("take_opportunity", choice, 2 if id != "alisei_ledger" else 1)
		var page := await _open(game)
		var problem := _misfit(page) if answer["ok"] else "%s: %s" % [choice, answer]
		if problem == "":
			problem = await Parts.unreached(page)
		page.free()
		if problem != "":
			return "%s: %s" % [id, problem]
	return ""


# --- helpers ---

## What the session will give the page, as Game and Pages have it.
func _picture(game: Game) -> Dictionary:
	var view := game.view()
	var page: Dictionary = Pages.after(view["log"], game.log_from(), view)[0]
	return {
		"library": _library,
		"page": page["page"],
		"page_season": page["page_season"],
		"page_entries": page["page_entries"],
		"page_from": game.log_from(),
		"ends_next": page["ends_next"],
		"added_from": game.log_from(),
		"view": view,
		"actions": game.actions().map(_with_or_without.bind(game._state)),
		"table": game.table(),
		"arenas": game.arenas(),
	}


## The entry with `outcomes` in the form of H10, its own if the rules give them, or without.
func _with_or_without(entry: Dictionary, state: GameState) -> Dictionary:
	if entry["id"] in ["invest", "take_opportunity"] or (_listed and entry.has("outcomes")):
		return entry
	var made := entry.duplicate(true)
	made.erase("outcomes")
	if not _listed:
		return made
	var preview: Dictionary = entry.get("preview", {})
	var source := entry if preview.is_empty() else preview
	var success: Dictionary = source.get("gives", source.get("on_success", {}))
	var outcomes := []
	for boosts: int in preview.get("boosts_available", 0) + 1:
		var paid: Dictionary = preview.get("price", {}).duplicate()
		if boosts > 0:
			var background: String = preview["boost_background"]
			paid[background] = paid.get(background, 0) + boosts
		outcomes.append({"success": _foreseen(state, success, entry["choice"], paid)})
		if source.has("on_failure"):
			outcomes[-1]["failure"] = _foreseen(state, source["on_failure"], entry["choice"], paid)
	made["outcomes"] = outcomes
	return made


func _foreseen(state: GameState, effects: Dictionary, rival: String, paid: Dictionary) -> Array:
	if effects.has("agenda_completed"):
		return [{"who": "player", "what": "agenda_completed", "where": "",
				"before": 0, "after": 1, "amount": 1, "due": 1}]
	return Effects.foresee(state, Effects.steps(effects, "", rival), paid)


func _open(game: Game) -> ActionsPage:
	return await _open_picture(_picture(game))


func _open_picture(picture: Dictionary) -> ActionsPage:
	_sent = []
	return await Alone.open(PageScene, SIZE, picture, _sent)


## Carries out what the page sent, and shows what the rules then give.
func _obeys(page: ActionsPage, game: Game) -> String:
	var args: Array = _sent[0][1]
	var answer := game.act(args[0], args[1], args[2])
	if not answer["ok"]:
		return "the rules refuse it: %s" % answer["reason"]
	page.present(_picture(game))
	await _wait()
	return ""


## Sets the seed with which the next roll has that outcome.
static func _fix(game: Game, id: String, choice: String, boosts: int, success: bool) -> void:
	var preview: Dictionary = _entry(game, id, choice).get("preview", {})
	if not preview.is_empty():
		game._state.rng.seed = FindSeed.find(preview, boosts, {"success": success})


static func _entry(game: Game, id: String, choice: String) -> Dictionary:
	return game.actions().filter(func(entry: Dictionary) -> bool:
			return entry["id"] == id and entry["choice"] == choice)[0]


## Opens an action and everything of a choice in it, by clicks.
static func _choose(page: ActionsPage, id: String, choice: String) -> void:
	await _click_it(page, _row(page, id).get_node("Press"))
	var first := choice.get_slice(":", 0)
	if first != "":
		await _click(page, LINES + "Choices/Options/" + first)
	if id == "invest":
		await _click(page, LINES + "Amounts/Options/" + choice.get_slice(":", 1))
	elif id == "take_opportunity":
		var list: ApproachList = page.get_node(LINES + "Approaches")
		await _click_it(page, Approaches._rows(list)[choice.get_slice(":", 1).to_int()].get_node("Press"))
	await _wait()


static func _boost(page: ActionsPage, boosts: int) -> void:
	await _click_it(page, page.get_node(ROLL + "Boosts/Numbers").get_child(boosts))


## The button that commits to what is open.
static func _commit(page: ActionsPage, id: String) -> Button:
	if id == "take_opportunity":
		return page.get_node(LINES + "Approaches/RollPanel/Lines/Foot/Commit")
	return page.get_node(VOTE if page.get_node(LINES + "Vote").visible else COMMIT)


static func _click(page: ActionsPage, path: String) -> void:
	await _click_it(page, page.get_node(path))


## Through the window, after it is brought into sight.
static func _click_it(page: ActionsPage, button: Button) -> void:
	await _wait()
	for body: ScrollContainer in _columns(page):
		if body.is_ancestor_of(button):
			body.ensure_control_visible(button)
			await Alone.frame()
	await Alone.click(button)


static func _wait() -> void:
	await Wide.frames(3)


static func _columns(page: ActionsPage) -> Array:
	return page.get_node("Parts/Columns").get_children()


static func _row(page: ActionsPage, id: String) -> Control:
	return page.get_node("Parts/Columns/List/Rows/" + id)


static func _is_dimmed(page: ActionsPage, id: String) -> bool:
	var title: Label = _row(page, id).find_children("*", "Label", true, false)[0]
	return title.get_theme_color("font_color") == page.get_theme_color("font_color", "QuietLabel")


static func _right(page: ActionsPage) -> Array:
	return Alone.texts(page.get_node("Parts/Columns/Chosen"))


static func _text(page: ActionsPage, path: String) -> String:
	return page.get_node(path).text


static func _forward(page: ActionsPage) -> Array:
	return Alone.buttons(page).filter(func(button: Button) -> bool:
			return button.is_in_group("forward") and not button.disabled)


## Names what is wider than the page or its column, cut off, or out of sight in the foot.
static func _misfit(page: ActionsPage) -> String:
	if page.size != SIZE:
		return "the page is %s" % page.size
	if Wide.too_wide(page) != "":
		return Wide.too_wide(page)
	for body: ScrollContainer in _columns(page):
		if body.is_visible_in_tree() and (
				body.get_h_scroll_bar().visible or Wide.too_wide(body) != ""):
			return "%s scrolls sideways: %s" % [body.name, Wide.too_wide(body)]
	for control: Control in Alone.in_sight(page.get_node("Parts/Foot")):
		if not page.get_global_rect().encloses(control.get_global_rect()):
			return "%s in the foot is at %s" % [control.name, control.get_global_rect()]
	for control: Control in Alone.in_sight(page):
		if control is Label and control.get_visible_line_count() < control.get_line_count():
			return "'%s' is cut off" % control.text
		if control is Label and control.clip_text and control.get_theme_font("font").get_string_size(
				control.text, 0, -1, control.get_theme_font_size("font_size")).x > control.size.x:
			return "'%s' is clipped" % control.text
	return ""


static func _differs(what: String, got: Variant, want: Variant) -> String:
	return "" if got == want else "%s: expected %s, got %s" % [what, want, got]


static func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""
