extends RefCounted
## The steps of an origin: T25 to T40 and T49 of hub/specs/wizard-and-origins.md, and
## row 19 of section 11 of hub/specs/rules-code.md.

const ORIGINS_PATH := "res://assets/data/origins.json"

## O2 and O3, written out here so that the data is checked too.
const SCENES := {
	"urchin": ["urchin_city", "urchin_alley", "citadel_years"],
	"devotee": ["devotee_gate", "devotee_infirmary", "citadel_years"],
}
const CHOICES := {
	"urchin_city": {"unguarded": "potence", "company": "charisma", "others": "foresight"},
	"urchin_alley": {"rope": "potence", "haggle": "charisma", "notice": "foresight"},
	"devotee_gate": {"voices": "potence", "truth": "charisma", "monastic": "foresight"},
	"devotee_infirmary": {"stand": "potence", "hope": "charisma", "ask": "foresight"},
	"citadel_years": {"refuse": "potence", "missed": "charisma", "examiners": "foresight"},
}
const ORDERS: Array[String] = ["indago", "ars", "aedilis"]
const TRAITS: Array[String] = ["potence", "charisma", "foresight"]


func test_t25_only_three_orders_can_be_chosen() -> String:
	var state := _played("urchin", ["unguarded", "haggle", "examiners"])
	for order: String in ["verum", "vendex", "rutilis", "nobody", ""]:
		var problem := _refused(state, OriginFlow.choose_order.bind(order), "unknown")
		if problem != "":
			return "%s: %s" % [order, problem]
	return _compare([
		["step", OriginFlow.read(state)["step"], "choose_order"],
		["order", state.wizard.order, ""],
	])


func test_t26_to_t31_finished_wizards() -> String:
	for row: Array in [
		["T26", "urchin", ["unguarded", "haggle", "examiners"], [3, 3, 3], "indago", 1, 1, 0],
		["T27", "urchin", ["unguarded", "rope", "refuse"], [5, 2, 2], "ars", 1, 0, 1],
		["T28", "urchin", ["others", "haggle", "missed"], [2, 4, 3], "aedilis", 3, 0, 0],
		["T29", "devotee", ["voices", "stand", "examiners"], [4, 2, 3], "indago", 1, 1, 0],
		["T30", "devotee", ["truth", "hope", "missed"], [2, 5, 2], "ars", 1, 0, 1],
		["T31", "devotee", ["monastic", "ask", "refuse"], [3, 2, 4], "aedilis", 3, 0, 0],
	]:
		var state := _played(row[1], row[2], row[4])
		var wizard := state.wizard
		var problem := _compare([
			["step", OriginFlow.read(state)["step"], "done"],
			["traits", _traits(state), row[3]],
			["Magery", wizard.magery(), 3],
			["order", wizard.order, row[4]],
			["Apprenti", [wizard.apprenti, wizard.busy], [row[5], 0]],
			["dice on Magery", wizard.order_dice("magery"), row[6]],
			["more when gathering", wizard.gather_bonus(), row[7]],
			["Backgrounds", [wizard.aether, wizard.allies, wizard.prestige, wizard.resources],
					[3, 1, 2, 2]],
			["Influence in the Order", state.arenas.of("player", row[4]), 2],
		])
		if problem != "":
			return "%s %s" % [row[0], problem]
	return ""


func test_t32_all_162_combinations() -> String:
	var played := 0
	for origin: String in SCENES:
		var scenes: Array = SCENES[origin]
		for first: String in CHOICES[scenes[0]]:
			for second: String in CHOICES[scenes[1]]:
				for third: String in CHOICES[scenes[2]]:
					for order in ORDERS:
						var problem := _play_checked(origin, [first, second, third], order)
						if problem != "":
							return "%s %s %s: %s" % [origin, [first, second, third], order, problem]
						played += 1
	return _compare([["combinations", played, 162]])


func test_t33_steps_of_urchin() -> String:
	return _compare([["steps", _steps("urchin", ["unguarded", "rope", "refuse"]), [
		"choose_origin", "scene urchin_city", "scene urchin_alley", "scene citadel_years",
		"after citadel_years", "choose_order", "done",
	]]])


func test_t34_steps_of_devotee() -> String:
	return _compare([["steps", _steps("devotee", ["voices", "stand", "refuse"]), [
		"choose_origin", "scene devotee_gate", "scene devotee_infirmary",
		"after devotee_infirmary", "scene citadel_years", "after citadel_years",
		"choose_order", "done",
	]]])


func test_t35_refused_in_a_scene() -> String:
	var state := _played("urchin", [])
	return _first([
		_refused(state, OriginFlow.choose.bind("haggle"), "unknown"),
		_refused(state, OriginFlow.choose.bind("nothing"), "unknown"),
		_refused(state, OriginFlow.continue_on, "wrong_step"),
		_refused(state, OriginFlow.choose_order.bind("ars"), "wrong_step"),
		_refused(state, OriginFlow.choose_origin.bind("Ada", "devotee"), "wrong_step"),
		_compare([
			["scene", OriginFlow.read(state)["scene"], "urchin_city"],
			["step", OriginFlow.read(state)["step"], "scene"],
			["traits", _traits(state), [2, 2, 2]],
		]),
	])


func test_t36_a_choice_is_made_once() -> String:
	var state := _new()
	OriginFlow.choose_origin(state, "", "devotee")
	OriginFlow.choose(state, "voices")
	OriginFlow.choose(state, "stand")
	return _first([
		_compare([["step", OriginFlow.read(state)["step"], "after"]]),
		_refused(state, OriginFlow.choose.bind("stand"), "wrong_step"),
		_refused(state, OriginFlow.choose_order.bind("ars"), "wrong_step"),
		_refused(state, OriginFlow.choose_origin.bind("", "urchin"), "wrong_step"),
		_compare([["Potence", state.wizard.potence, 4]]),
	])


func test_t37_unknown_origin() -> String:
	var state := _new()
	return _first([
		_refused(state, OriginFlow.choose_origin.bind("Ada", "verath"), "unknown"),
		_refused(state, OriginFlow.choose_origin.bind("Ada", ""), "unknown"),
		_refused(state, OriginFlow.choose.bind("unguarded"), "wrong_step"),
		_refused(state, OriginFlow.continue_on, "wrong_step"),
		_refused(state, OriginFlow.choose_order.bind("ars"), "wrong_step"),
		_compare([
			["step", OriginFlow.read(state)["step"], "choose_origin"],
			["wizard", state.wizard, null],
		]),
	])


## Both while the step is over and once Season has gone on to the offer of an Agenda,
## which is still at `setup`.
func test_t38_nothing_is_accepted_when_done() -> String:
	var state := _played("urchin", ["unguarded", "haggle", "examiners"], "indago")
	for over: bool in [true, false]:
		state.step_over = over
		var problem := _all_refused(state, "wrong_step")
		if problem != "":
			return "step_over %s: %s" % [over, problem]
	return ""


func test_t39_nothing_is_carried_over() -> String:
	_played("urchin", ["unguarded", "rope", "refuse"], "ars")
	var state := _played("devotee", [])
	return _compare([["wizard", state.wizard.snapshot(), {
		"name": "Maren Tallis", "people": "human", "order": "",
		"potence": 2, "charisma": 2, "foresight": 2,
		"aether": 3, "allies": 1, "apprenti": 1, "prestige": 2, "resources": 2, "busy": 0,
	}], ["Magery", state.wizard.magery(), 2], ["log", state.game_log.public_count(), 0]])


func test_t40_nothing_is_drawn() -> String:
	var state := _new()
	var before := state.rng.state
	_play(state, "urchin", ["unguarded", "haggle", "examiners"], "indago")
	return _compare([
		["step", OriginFlow.read(state)["step"], "done"],
		["generator", state.rng.state, before],
	])


## Its last scene has no closing text in the second part, which no shipped origin does.
func test_t49_a_third_origin_is_played() -> String:
	for scenes: Array in [
		["test_one", "test_two", "citadel_years"], ["citadel_years", "test_one", "test_two"],
	]:
		var origins: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ORIGINS_PATH))
		for id: String in ["test_one", "test_two"]:
			origins["scenes"].append({
				"id": id, "title": "Test", "text": ["In {kem}."],
				"choices": [
					{"id": "one", "text": "One", "trait": "potence"},
					{"id": "two", "text": "Two", "trait": "foresight"},
				],
			})
		origins["origins"].append({
			"id": "test", "name": "Test", "summary": "A test.", "people": "verath",
			"scenes": scenes,
		})
		var data := Fixtures.data({"origins": JSON.stringify(origins)})
		if not data.faults.is_empty():
			return str(data.faults)
		var choices := scenes.map(func(scene: String) -> String:
			return "missed" if scene == "citadel_years" else "two")
		var state := _new(data)
		var offered: Array = OriginFlow.read(state)["origins"]
		_play(state, "test", choices, "ars")
		var problem := _compare([
			["offered", offered, ["urchin", "devotee", "test"]],
			["step", OriginFlow.read(state)["step"], "done"],
			["traits", _traits(state), [2, 3, 4]],
			["people", state.wizard.people, "verath"],
		])
		if problem != "":
			return "%s: %s" % [scenes, problem]
	return ""


## W6, through the command.
func test_the_name_is_settled_with_the_origin() -> String:
	for row: Array in [
		["", "Maren Tallis"], ["   ", "Maren Tallis"], ["  Ada  ", "Ada"],
		["a".repeat(25), "a".repeat(24)], ["{kem} [b]x[/b]", "{kem} [b]x[/b]"],
	]:
		var state := _new()
		var answer := OriginFlow.choose_origin(state, row[0], "urchin")
		var problem := _compare([
			["answer", answer, {"ok": true, "reason": ""}],
			["name", state.wizard.name, row[1]],
		])
		if problem != "":
			return "'%s' %s" % [row[0], problem]
	return ""


## Row 19: `game_over` comes before `wrong_step`, and that before `unknown`.
func test_the_order_of_reasons() -> String:
	for choices: Array in [[], ["voices", "stand"], ["voices", "stand", "refuse"]]:
		var state := _played("devotee", choices)
		state.finish("expelled")
		var problem := _all_refused(state, "game_over")
		if problem != "":
			return problem
	var early := _new()
	var later := _played("urchin", ["unguarded", "haggle", "examiners"], "ars")
	later.enter(1, "income")
	return _first([
		_refused(early, OriginFlow.choose.bind("nothing"), "wrong_step"),
		_refused(early, OriginFlow.choose_order.bind("nobody"), "wrong_step"),
		_refused(_played("urchin", []), OriginFlow.choose_origin.bind("", "nobody"), "wrong_step"),
		_all_refused(later, "wrong_step"),
	])


func test_read_gives_only_what_the_step_offers() -> String:
	var state := _new()
	var nothing := {
		"default_name": "Maren Tallis", "origins": [], "scene": "", "choices": [], "orders": [],
	}
	var rows := [["choose_origin", OriginFlow.read(state), nothing.merged({
		"step": "choose_origin", "origins": ["urchin", "devotee"],
	}, true)]]
	OriginFlow.choose_origin(state, "", "devotee")
	OriginFlow.choose(state, "voices")
	rows.append(["scene", OriginFlow.read(state), nothing.merged({
		"step": "scene", "scene": "devotee_infirmary", "choices": [
			{"id": "stand", "trait_id": "potence", "amount": 1},
			{"id": "hope", "trait_id": "charisma", "amount": 1},
			{"id": "ask", "trait_id": "foresight", "amount": 1},
		],
	}, true)])
	OriginFlow.choose(state, "stand")
	rows.append(["after", OriginFlow.read(state),
			nothing.merged({"step": "after", "scene": "devotee_infirmary"}, true)])
	OriginFlow.continue_on(state)
	OriginFlow.choose(state, "refuse")
	OriginFlow.continue_on(state)
	rows.append(["choose_order", OriginFlow.read(state), nothing.merged({
		"step": "choose_order", "orders": ["indago", "ars", "aedilis"],
	}, true)])
	OriginFlow.choose_order(state, "ars")
	rows.append(["done", OriginFlow.read(state), nothing.merged({"step": "done"}, true)])
	return _compare(rows)


func test_reading_gives_copies_and_changes_nothing() -> String:
	for state: GameState in [
		_new(), _played("urchin", []), _played("urchin", ["others", "notice", "missed"]),
	]:
		var before := state.snapshot()
		var read := OriginFlow.read(state)
		var expected := read.duplicate(true)
		for key: String in ["origins", "choices", "orders"]:
			for item: Variant in read[key]:
				if item is Dictionary:
					item["amount"] = 9
			read[key].clear()
		var problem := _compare([
			["read again", OriginFlow.read(state), expected],
			["state", state.snapshot(), before],
		])
		if problem != "":
			return problem
	return ""


## Plays one combination and checks each choice as it is made, then the whole log.
func _play_checked(origin: String, choices: Array, order: String) -> String:
	var state := _new()
	OriginFlow.choose_origin(state, "", origin)
	var log_lines: Array[String] = []
	var expected := {"potence": 2, "charisma": 2, "foresight": 2}
	for i in choices.size():
		var scene: String = SCENES[origin][i]
		var trait_id: String = CHOICES[scene][choices[i]]
		var found := OriginFlow.read(state)
		var answer := OriginFlow.choose(state, choices[i])
		log_lines.append("%s %d to %d origin:%s" % [
			trait_id, expected[trait_id], expected[trait_id] + 1, choices[i]])
		expected[trait_id] += 1
		var problem := _compare([
			["scene", found["scene"], scene],
			["answer", answer, {"ok": true, "reason": ""}],
			["traits after " + choices[i], _traits(state), expected.values()],
			["log", Fixtures.entries(state), log_lines],
		])
		if problem != "":
			return problem
		if OriginFlow.read(state)["step"] == "after":
			OriginFlow.continue_on(state)
	if state.step_over:
		return "the step is over before an Order is taken"
	if order == "aedilis":
		log_lines.append("apprenti 1 to 3 order:aedilis")
	return _compare([
		["answer to the Order", OriginFlow.choose_order(state, order), {"ok": true, "reason": ""}],
		["step", OriginFlow.read(state)["step"], "done"],
		["step_over", state.step_over, true],
		["season and step", [state.season, state.step], [0, "setup"]],
		["order", state.wizard.order, order],
		["sum of traits", _traits(state).reduce(func(a: int, b: int) -> int: return a + b), 9],
		["Magery", state.wizard.magery(), 3],
		["log", Fixtures.entries(state), log_lines],
		["secret log", state.game_log.secret_entries(), []],
	])


func _new(data: GameData = Fixtures.data()) -> GameState:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	return GameState.make(data, rng)


## A new game with that origin and those choices, and the Order if one is given.
func _played(origin: String, choices: Array, order: String = "") -> GameState:
	var state := _new()
	_play(state, origin, choices, order)
	return state


## Gives each step gone through, with its scene.
func _play(state: GameState, origin: String, choices: Array, order: String = "") -> Array[String]:
	var steps: Array[String] = [_place(state)]
	OriginFlow.choose_origin(state, "", origin)
	steps.append(_place(state))
	for choice: String in choices:
		OriginFlow.choose(state, choice)
		steps.append(_place(state))
		if OriginFlow.read(state)["step"] == "after":
			OriginFlow.continue_on(state)
			steps.append(_place(state))
	if order != "":
		OriginFlow.choose_order(state, order)
		steps.append(_place(state))
	return steps


func _steps(origin: String, choices: Array) -> Array[String]:
	return _play(_new(), origin, choices, "ars")


func _place(state: GameState) -> String:
	var read := OriginFlow.read(state)
	return ("%s %s" % [read["step"], read["scene"]]).strip_edges()


func _traits(state: GameState) -> Array:
	return TRAITS.map(func(id: String) -> int: return state.wizard.value(id))


## "" if the command, given the state, is refused for that reason and changes nothing.
## The snapshot has both logs and the generator.
func _refused(state: GameState, command: Callable, reason: String) -> String:
	var before := state.snapshot()
	var over := state.step_over
	var answer: Dictionary = command.call(state)
	return _compare([
		["answer of %s" % command.get_method(), answer, {"ok": false, "reason": reason}],
		["state after %s" % command.get_method(), state.snapshot(), before],
		["step_over after %s" % command.get_method(), state.step_over, over],
	])


## Every command, with ids that exist and ids that do not.
func _all_refused(state: GameState, reason: String) -> String:
	return _first([
		_refused(state, OriginFlow.choose_origin.bind("Ada", "devotee"), reason),
		_refused(state, OriginFlow.choose_origin.bind("Ada", "nobody"), reason),
		_refused(state, OriginFlow.choose.bind("refuse"), reason),
		_refused(state, OriginFlow.choose.bind("nothing"), reason),
		_refused(state, OriginFlow.continue_on, reason),
		_refused(state, OriginFlow.choose_order.bind("ars"), reason),
		_refused(state, OriginFlow.choose_order.bind("nobody"), reason),
	])


func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""
