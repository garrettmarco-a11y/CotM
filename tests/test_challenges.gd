extends RefCounted
## Events and opportunities. Each test is named by its id in hub/specs/challenges.md;
## those of other specs have the short name of the spec first: `scrutiny` is
## scrutiny-and-tribunals.md and `arenas` is arenas-and-influence.md. Approaches count
## from 0 (row 24 of section 11 in hub/specs/rules-code.md).

const FindSeed := preload("res://tests/find_seed.gd")

const DATA_PATH := "res://assets/data/challenges.json"
const SCRIPTS_PATH := "res://scripts"
const OK := {"ok": true, "reason": ""}
const WIN := 4
const LOSE := 2
const CHANGE_FIELDS: Array[String] = ["who", "what", "where", "before", "after", "amount", "due"]
const EVENTS: Array[String] = [
	"master_and_apprentice", "sealed_granary", "ocelot_contract",
	"child_from_lothren", "colleague_dines", "reality_snaps_back",
]

## D5. A challenge that is in no shipped file.
const BRIDGE := {
	"id": "test_bridge",
	"title": "The Bridge at {roth}",
	"kind": "event",
	"arena": "own_order",
	"source": "test",
	"cost": {"influence": 1},
	"text": "A bridge your Order built is leaning. It has asked for you by name.",
	"approaches": [
		{
			"label": "Hold it up",
			"trait": "potence",
			"difficulty": 1,
			"cost": {},
			"boost_limit": 1,
			"success": {"invest": 2},
			"success_text": "It stands. It would like you to visit more.",
			"failure": {"invest": -3},
			"failure_text": "It was a good bridge.",
		},
		{
			"label": "Ask a colleague to hold it up",
			"trait": "none",
			"difficulty": 0,
			"cost": {"resources": 2},
			"success": {"regard": 3, "clue": 1},
			"success_text": "They talk the whole time, and mean some of it.",
			"failure": {},
			"failure_text": "",
		},
	],
}

## H12. Approach to [trait, difficulty, what differs from K after a success, and after
## a failure]. `evidence` and `regard` are those of vendex. Null where there is no roll.
const WORKED := {
	"ithgar_restrictions:0": ["foresight", 2, {"influence": 0, "ithgar": 3}, {"influence": 0}],
	"ithgar_restrictions:1": ["magery", 3, {"influence": 0, "aether": 2, "ithgar": 4},
		{"influence": 0, "aether": 2, "allies": 1, "resources": 1, "scrutiny": 3}],
	"ithgar_restrictions:2": ["charisma", 5,
		{"influence": 0, "allies": 1, "prestige": 4, "resources": 3, "ithgar": 6},
		{"influence": 0, "allies": 0, "prestige": 1}],
	"master_and_apprentice:0": ["charisma", 2, {"allies": 3, "apprenti": 2}, {}],
	"master_and_apprentice:1": ["foresight", 3, {"allies": 3, "apprenti": 2, "prestige": 4},
		{"apprenti": 0, "prestige": 1}],
	"device_of_ars:0": ["charisma", 3, {"influence": 1, "allies": 1, "aether_income": 1, "ars": 4},
		{"influence": 1, "allies": 1, "prestige": 1}],
	"device_of_ars:1": ["charisma", 3,
		{"influence": 1, "allies": 1, "prestige": 3, "resources": 4, "ars": 4},
		{"influence": 1, "allies": 1, "prestige": 1}],
	"device_of_ars:2": ["potence", 2, {"influence": 1, "aether": 6}, {"influence": 1, "scrutiny": 4}],
	"sealed_granary:0": ["magery", 2, {"aether": 2, "prestige": 3, "kem": 2},
		{"aether": 2, "scrutiny": 3}],
	"sealed_granary:1": ["potence", 2, {"resources": 3, "kem": 1}, {"apprenti": 0}],
	"legions_unpaid:0": ["none", 0, {"influence": 1, "resources": 0, "roth": 4}, null],
	"legions_unpaid:1": ["charisma", 3, {"influence": 1, "allies": 3, "roth": 4},
		{"influence": 1, "prestige": 1}],
	"legions_unpaid:2": ["potence", 3, {"influence": 1, "scrutiny": 3, "roth": 5},
		{"influence": 1, "allies": 1, "scrutiny": 3}],
	"koinon_price:0": ["none", 0, {"influence": 2, "resources": 0, "koinon": 2, "evidence": 1}, null],
	"koinon_price:1": ["foresight", 2, {"influence": 2, "koinon": 1, "evidence": 1},
		{"influence": 2, "resources": 1}],
	"ocelot_contract:0": ["none", 0, {"resources": 0, "ocelots": 2}, null],
	"ocelot_contract:1": ["potence", 3, {"prestige": 3, "ocelots": 3}, {"allies": 1, "apprenti": 0}],
	"ocelot_contract:2": ["charisma", 3, {"evidence": 1}, {"prestige": 1}],
	"alisei_ledger:0": ["charisma", 2, {"influence": 2, "resources": 4, "alisei": 2},
		{"influence": 2, "resources": 1}],
	"alisei_ledger:1": ["foresight", 3, {"influence": 2, "resources": 3, "alisei": 4}, {"influence": 2}],
	"child_from_lothren:0": ["magery", 2, {"apprenti": 2, "aedilis": 1}, {"aether": 2, "scrutiny": 3}],
	"child_from_lothren:1": ["charisma", 2, {"apprenti": 2, "prestige": 3}, {}],
	"colleague_dines:0": ["charisma", 2, {"regard": 1}, {"regard": -2}],
	"colleague_dines:1": ["foresight", 2, {"evidence": 1}, {"regard": -2}],
	"vault_of_vendex:0": ["potence", 2, {"influence": 1, "prestige": 3, "vendex": 3},
		{"influence": 1, "resources": 1}],
	"vault_of_vendex:1": ["foresight", 3, {"influence": 1, "aether": 5, "vendex": 2},
		{"influence": 1, "scrutiny": 3}],
	"vault_of_vendex:2": ["magery", 3, {"influence": 1, "aether": 7, "scrutiny": 3},
		{"influence": 1, "aether": 2, "scrutiny": 4}],
	"reality_snaps_back:0": ["magery", 3, {"aether": 2, "prestige": 4}, {"aether": 1, "scrutiny": 3}],
	"reality_snaps_back:1": ["none", 0, {"resources": 1, "scrutiny": 1}, null],
	"reality_snaps_back:2": ["foresight", 2, {"aether": 5}, {"prestige": 1}],
}

## The shipped data and the bridge, loaded once.
static var _with_bridge: GameData = null


# --- H1. Drawing ---

func test_h1a_draws_from_the_file_in_order() -> String:
	var state := Fixtures.state("K", {"step": "diplomacy"})
	var other := _generator(1)
	var expected: String = state.data.challenges[other.randi_range(0, 11)]["id"]
	Challenges.begin(state)
	return _compare([
		["drawn", state.challenges.drawn, [expected]],
		["generator", state.rng.state, other.state],
	])


func test_h1b_twelve_different() -> String:
	var state := Fixtures.state("K", {"step": "diplomacy"})
	var other := _generator(1)
	var left := _ids()
	for size in range(12, 0, -1):
		var expected: String = left.pop_at(other.randi_range(0, size - 1))
		Challenges.begin(state)
		if state.challenges.event != "":
			Challenges.decline(state)
		var problem := _compare([
			["draw from %d" % size, state.challenges.drawn[-1], expected],
			["generator", state.rng.state, other.state],
			["step over", state.step_over, true],
		])
		if problem != "":
			return problem
		state.enter(state.season, "diplomacy")
	return _compare([["left", left, []], ["drawn", state.challenges.drawn.size(), 12]])


func test_h1c_every_one_can_come_first() -> String:
	var found := {}
	for seed_value in range(1, 201):
		var state := Fixtures.state("K", {"step": "diplomacy", "seed": seed_value})
		Challenges.begin(state)
		found[state.challenges.drawn[0]] = true
	return _compare([["different first draws", found.size(), 12]])


func test_h1d_none_left() -> String:
	var state := Fixtures.state("K", {"step": "diplomacy", "challenges_drawn": _ids()})
	var generator := state.rng.state
	Challenges.begin(state)
	return _compare([
		["at delegate", Fixtures.at(state, "delegate"), true],
		["actions", state.actions_left, 3],
		["generator", state.rng.state, generator],
		["log", Fixtures.entries(state), []],
	])


# --- H2. Events ---

func test_h2a_decline() -> String:
	var state := _k("sealed_granary")
	var generator := state.rng.state
	var before := _numbers(state)
	return _compare([
		["answer", Challenges.decline(state), OK],
		["changed", _changed(state, before), {}],
		["at delegate", Fixtures.at(state, "delegate"), true],
		["generator", state.rng.state, generator],
		["waits", state.challenges.event, ""],
		["still drawn", "sealed_granary" in state.challenges.drawn, true],
	])


func test_h2b_answer_without_a_roll() -> String:
	var state := _k("reality_snaps_back")
	var before := _numbers(state)
	return _compare([
		["answer", Challenges.answer(state, "reality_snaps_back:1", 0), OK],
		["changed", _changed(state, before), {"actions": 2, "resources": 1, "scrutiny": 1}],
		["at delegate", Fixtures.at(state, "delegate"), true],
	])


func test_h2c_only_one_approach() -> String:
	var state := _k("sealed_granary")
	var problem := _play(state, "sealed_granary:1", 0, {"success": false})
	if problem != "":
		return problem
	return _first([
		_compare([["Apprenti, actions", [state.wizard.apprenti, state.actions_left], [0, 2]]]),
		_refused(state, Challenges.answer.bind("sealed_granary:0", 0), "wrong_step"),
	])


func test_h2d_no_approach_can_be_paid_for() -> String:
	var state := _k("test_bridge", {"influence": 0})
	var rows := []
	for entry: Dictionary in Challenges.event(state)["entries"].slice(0, 2):
		rows.append([entry["choice"], [entry["available"], entry["reason"], entry["missing"]],
			[false, "cannot_pay", {"influence": 1}]])
	rows.append_array([
		["waits", [state.step, state.step_over], ["diplomacy", false]],
		["decline", Challenges.decline(state), OK],
		["actions", state.actions_left, 3],
	])
	return _compare(rows)


func test_h2e_unknown_approaches() -> String:
	return _first(["sealed_granary:2", "sealed_granary:-1", "ocelot_contract:0"].map(
			func(choice: String) -> String:
				return _refused(_k("sealed_granary"), Challenges.answer.bind(choice, 0), "unknown")))


func test_h2f_every_event_has_a_free_approach() -> String:
	var events := _ids().filter(func(id: String) -> bool: return _challenge(id)["kind"] == "event")
	var rows := [["events", events, EVENTS]]
	for id: String in events:
		var state := _k(id, {"aether": 0, "allies": 0, "apprenti": 0, "prestige": 0,
			"resources": 0, "influence": 0})
		var free: Array = Challenges.event(state)["entries"].slice(0, -1).filter(
				func(entry: Dictionary) -> bool: return entry["available"])
		rows.append([id, free.is_empty(), false])
	return _compare(rows)


# --- H3. Opportunities ---

func test_h3c_seasons_left_on_arrival() -> String:
	var rows := []
	for row: Array in [[1, 3], [5, 3], [6, 3], [7, 2], [8, 1]]:
		var state := _about_to_draw("legions_unpaid", {"season": row[0]})
		Challenges.begin(state)
		rows.append(["season %d" % row[0], state.challenges.table,
			[{"id": "legions_unpaid", "seasons_left": row[1]}]])
	return _compare(rows)


func test_h3d_gone_after_a_failure() -> String:
	var state := _k("vault_of_vendex")
	var problem := _play(state, "vault_of_vendex:0", 0, {"success": false})
	if problem != "":
		return problem
	return _first([
		_compare([
			["table", state.challenges.table, []],
			["still drawn", "vault_of_vendex" in state.challenges.drawn, true],
		]),
		_refused(state, _act("vault_of_vendex:0"), "unknown"),
	])


func test_h3e_two_on_the_table() -> String:
	var state := Fixtures.state("K", {"table": ["legions_unpaid", "koinon_price"]})
	var answer := Challenges.act(state, "take_opportunity", "legions_unpaid:0", 0)
	var entry := _entry(state, "koinon_price:0")
	return _compare([
		["answer", answer, OK],
		["actions", state.actions_left, 2],
		["table", state.challenges.table, [{"id": "koinon_price", "seasons_left": 3}]],
		["the step goes on", state.step_over, false],
		["choices", _choices(Challenges.entries(state)), ["koinon_price:0", "koinon_price:1"]],
		["reason", entry["reason"], "cannot_pay"],
		["missing", entry["missing"], {"resources": 2}],
	])


func test_h3f_arrives() -> String:
	var state := _about_to_draw("legions_unpaid")
	Challenges.begin(state)
	return _compare([
		["at delegate", Fixtures.at(state, "delegate"), true],
		["actions", state.actions_left, 3],
		["table", state.challenges.table, [{"id": "legions_unpaid", "seasons_left": 3}]],
		["event", state.challenges.event, ""],
	])


func test_h3h_only_in_the_action_step() -> String:
	return _first(["delegate", "stance"].map(func(step: String) -> String:
		return _refused(_k("legions_unpaid", {"step": step}), _act("legions_unpaid:0"), "wrong_step")))


## H3a and H3b wait for Season. This is what they ask of end_season() alone.
func test_end_season_counts_down() -> String:
	var state := Fixtures.state("K", {"step": "rivals", "table": [
		{"id": "alisei_ledger", "seasons_left": 1}, {"id": "koinon_price", "seasons_left": 3},
		{"id": "legions_unpaid", "seasons_left": 1}]})
	var before := _numbers(state)
	Challenges.end_season(state)
	var lost: Dictionary = state.game_log.public_entries()[0]
	return _compare([
		["table", state.challenges.table, [{"id": "koinon_price", "seasons_left": 2}]],
		["log", Fixtures.entries(state), [
			"challenge_lost challenge:alisei_ledger", "challenge_lost challenge:legions_unpaid"]],
		["entry", [lost["who"], lost["challenge"]], ["player", "alisei_ledger"]],
		["numbers", _changed(state, before), {}],
		["the step is not ended here", state.step_over, false],
	])


# --- H4. The price ---

func test_h4a_shared_cost_missing() -> String:
	var rows := []
	for entry in Challenges.entries(_k("ithgar_restrictions", {"influence": 2})):
		rows.append([entry["choice"], [entry["available"], entry["reason"], entry["missing"]],
			[false, "cannot_pay", {"influence": 1}]])
	return _compare([["entries", rows.size(), 3]] + rows)


func test_h4b_two_things_missing() -> String:
	var state := _k("ithgar_restrictions", {"influence": 1, "aether": 0, "allies": 1})
	return _compare([
		["missing", _entry(state, "ithgar_restrictions:1")["missing"], {"influence": 2, "aether": 1}],
	])


func test_h4c_exactly_enough() -> String:
	var state := _k("ithgar_restrictions", {"allies": 1, "aether": 1})
	var before := _numbers(state)
	var problem := _play(state, "ithgar_restrictions:1", 0, {"success": false, "backlash": false})
	return problem if problem != "" else _compare([["changed", _changed(state, before), {
		"actions": 2, "influence": 0, "allies": 0, "aether": 0, "resources": 1, "scrutiny": 3}]])


func test_h4d_what_is_paid_cannot_boost() -> String:
	var rows := []
	for row: Array in [[2, 1, "", "", {}], [1, 0, "needed_for_price", "", {}],
			[0, 0, "none_held", "cannot_pay", {"allies": 1}]]:
		var entry := _entry(_k("device_of_ars", {"allies": row[0]}), "device_of_ars:0")
		rows.append(["%d Allies" % row[0],
			[entry["preview"]["boosts_available"], entry["preview"]["boost_blocked"],
				entry["reason"], entry["missing"]], row.slice(1)])
	return _compare(rows)


func test_h4e_boost_with_the_price() -> String:
	return _refused(_k("device_of_ars", {"allies": 1}), _act("device_of_ars:0", 1), "bad_boosts")


func test_h4f_costs_are_added() -> String:
	var list := _file()
	for challenge: Dictionary in list:
		if challenge["id"] == "vault_of_vendex":
			challenge["cost"] = {"influence": 2, "aether": 1}
	var changed := _data_of(list)
	var table := {"data": changed, "table": ["vault_of_vendex"]}
	var state := Fixtures.state("K", table)
	var entry := _entry(state, "vault_of_vendex:2")
	table["aether"] = 1
	var poor := _entry(Fixtures.state("K", table), "vault_of_vendex:2")
	_resolve(state, "vault_of_vendex:2", 1, LOSE)
	return _compare([
		["price", entry["price"], {"influence": 2, "aether": 2}],
		["boosts", entry["preview"]["boosts_available"], 1],
		["missing", poor["missing"], {"aether": 1}],
		["paid one after the other", Fixtures.entries(state).slice(1, 5), [
			"influence 3 to 1 challenge:vault_of_vendex", "aether 3 to 2 challenge:vault_of_vendex",
			"aether 2 to 1 challenge:vault_of_vendex", "aether 1 to 0 boost:vault_of_vendex"]],
	])


func test_h4g_influence_in_the_place_pays_nothing() -> String:
	var state := _k("legions_unpaid", {"influence": 0, "roth": [5, 0, 0, 0]})
	var rows := []
	for entry in Challenges.entries(state):
		rows.append([entry["choice"], [entry["reason"], entry["missing"]], ["cannot_pay", {"influence": 2}]])
	return _compare(rows)


func test_h4h_no_actions_comes_first() -> String:
	var state := _k("legions_unpaid", {"actions": 0, "influence": 0})
	var entry := _entry(state, "legions_unpaid:1")
	return _first([
		_compare([
			["reason", entry["reason"], "no_actions"],
			["missing all the same", entry["missing"], {"influence": 2}],
		]),
		_refused(state, _act("legions_unpaid:1"), "no_actions"),
	])


func test_h4i_hopeless_can_be_chosen() -> String:
	var state := _k("ithgar_restrictions", {"allies": 0})
	var entry := _entry(state, "ithgar_restrictions:2")
	return _compare([
		["available", entry["available"], true],
		["dice, difficulty", [entry["preview"]["base_dice"], entry["preview"]["difficulty"]], [3, 5]],
		["chance", entry["preview"]["options"][0]["chance"], 0.0],
		["taken", Challenges.act(state, "take_opportunity", "ithgar_restrictions:2", 0), OK],
	])


# --- H5. The order of resolution ---

func test_h5a_success_with_backlash() -> String:
	var state := _k("vault_of_vendex")
	_resolve_dice(state, "vault_of_vendex:2", 2, [4, 4, 4, 1, 1])
	return _compare([
		["log", Fixtures.entries(state), [
			"actions 3 to 2 challenge:vault_of_vendex",
			"influence 3 to 1 challenge:vault_of_vendex",
			"aether 3 to 2 challenge:vault_of_vendex",
			"aether 2 to 0 boost:vault_of_vendex",
			"roll challenge:vault_of_vendex",
			"scrutiny 2 to 3 backlash",
			"aether 0 to 5 challenge:vault_of_vendex",
			"scrutiny 3 to 4 challenge:vault_of_vendex",
			"challenge_done challenge:vault_of_vendex",
		]],
		["success", _last(state)["success"], true],
	])


func test_h5b_failure_with_backlash() -> String:
	var state := _k("vault_of_vendex")
	_resolve_dice(state, "vault_of_vendex:2", 2, [1, 1, 2, 2, 2])
	return _compare([
		["Æther", state.wizard.aether, 0],
		["Scrutiny", _changes(state, "scrutiny").map(
				func(entry: Dictionary) -> int: return entry["after"]), [3, 5]],
		["success", _last(state)["success"], false],
		["step", [state.step, state.step_over], ["actions", false]],
		["tribunal", [state.scrutiny.sitting, state.ending], [false, ""]],
	])


func test_h5c_nothing_left_to_lose() -> String:
	var state := _k("ithgar_restrictions", {"allies": 3})
	_resolve(state, "ithgar_restrictions:2", 3, LOSE)
	var changes := _changes(state, "allies")
	return _compare([
		["changes", changes.size(), 2],
		["boosts", [changes[0]["before"], changes[0]["after"]], [3, 0]],
		["loss", [changes[1]["due"], changes[1]["amount"]], [-1, 0]],
	])


func test_h5e_worked_with_a_roll() -> String:
	var why := " challenge:ithgar_restrictions"
	var changes := {"season": 4, "order": "indago", "aether": 4, "allies": 1,
		"ithgar": [1, 0, 0, 2], "table": [{"id": "ithgar_restrictions", "seasons_left": 2}]}
	var state := Fixtures.state("K", changes)
	var entry := _entry(state, "ithgar_restrictions:1")
	var rows := [
		["price", entry["price"], {"influence": 3, "allies": 1, "aether": 1}],
		["missing", entry["missing"], {}],
		["parts", entry["preview"]["parts"], [
			{"source": "magery", "amount": 3}, {"source": "order:indago", "amount": 1}]],
		["options", _near_options(entry["preview"], [[4, 5.0 / 16, 19.0 / 144],
			[5, 0.5, 763.0 / 3888], [6, 42.0 / 64, 12281.0 / 46656]]), ""],
	]
	var before := _numbers(state)
	_resolve_dice(state, "ithgar_restrictions:1", 2, [1, 5, 4, 1, 6, 2])
	rows.append_array([
		["changed", _changed(state, before), {
			"actions": 2, "influence": 0, "aether": 1, "scrutiny": 3, "ithgar": 5}],
		["table", state.challenges.table, []],
		["leads", state.arenas.leader("ithgar"), "player"],
		["log", Fixtures.entries(state), [
			"actions 3 to 2" + why, "influence 3 to 0" + why, "allies 1 to 0" + why,
			"aether 4 to 3" + why, "aether 3 to 1 boost:ithgar_restrictions", "roll" + why,
			"scrutiny 2 to 3 backlash", "allies 0 to 1" + why, "influence ithgar 1 to 5" + why,
			"challenge_done" + why]],
		["done", [_last(state)["approach"], _last(state)["success"]], [1, true]],
	])

	var failed := Fixtures.state("K", changes)
	_resolve_dice(failed, "ithgar_restrictions:1", 2, [2, 5, 4, 3, 1, 2])
	rows.append(["changed by a failure", _changed(failed, before), {
		"actions": 2, "influence": 0, "aether": 1, "allies": 0, "resources": 1, "scrutiny": 3}])
	return _compare(rows)


func test_h5e_worked_without_a_roll() -> String:
	var why := " challenge:koinon_price"
	var state := Fixtures.state("K", {"season": 5, "actions": 2, "influence": 2,
		"regard": [0, -1, -1], "koinon": [2, 0, 4, 0], "table": ["koinon_price"]})
	var generator := state.rng.state
	var before := _numbers(state)
	var entry := _entry(state, "koinon_price:0")
	var rows := [
		["price", entry["price"], {"influence": 1, "resources": 2}],
		["gives", entry["gives"], {"invest": 2, "clue": 1}],
		["concerns", entry["outcomes"][0]["success"][1]["who"], "vendex"],
		["answer", Challenges.act(state, "take_opportunity", "koinon_price:0", 0), OK],
		["changed", _changed(state, before), {
			"actions": 1, "influence": 1, "resources": 0, "koinon": 4, "evidence": 1}],
		["known", state.rivals.of("vendex")["known"], 1],
		["table", state.challenges.table, []],
		["generator", state.rng.state, generator],
		["leads", state.arenas.leader("koinon"), ""],
		["log", Fixtures.entries(state), [
			"actions 2 to 1" + why, "influence 2 to 1" + why, "resources 2 to 0" + why,
			"influence koinon 2 to 4" + why, "vendex evidence 0 to 1" + why, "learned vendex" + why,
			"challenge_done" + why]],
		["learned", state.game_log.public_entries()[5]["value"], "actuative"],
		["done", [_last(state)["approach"], _last(state)["success"]], [0, true]],
	]
	return _compare(rows)


# --- H6. With a roll and without ---

func test_h6a_without_a_roll() -> String:
	var state := _k("legions_unpaid")
	var generator := state.rng.state
	return _compare([
		["answer", Challenges.act(state, "take_opportunity", "legions_unpaid:0", 0), OK],
		["success", _last(state)["success"], true],
		["generator", state.rng.state, generator],
		["rolls", _of_kind(state, "roll"), []],
	])


func test_h6b_no_boost_without_a_roll() -> String:
	return _refused(_k("legions_unpaid"), _act("legions_unpaid:0", 1), "bad_boosts")


func test_h6c_a_higher_limit() -> String:
	var preview: Dictionary = _entry(_k("ithgar_restrictions", {"allies": 7}),
			"ithgar_restrictions:2")["preview"]
	var options: Array = preview["options"]
	return _compare([
		["boosts", preview["boosts_available"], 5],
		["dice", options.map(func(option: Dictionary) -> int: return option["dice"]), [3, 4, 5, 6, 7, 8]],
		["no boosts", options[0]["chance"], 0.0],
		["five", is_equal_approx(options[5]["chance"], 93.0 / 256), true],
		["five, written", Dice.percent_text(options[5]["chance"]), "36%"],
	])


func test_h6d_no_more_than_held_or_allowed() -> String:
	var preview: Dictionary = _entry(_k("ithgar_restrictions", {"allies": 4}),
			"ithgar_restrictions:2")["preview"]
	return _first([
		_compare([["4 Allies", preview["boosts_available"], 4]]),
		_refused(_k("ithgar_restrictions", {"allies": 7}), _act("ithgar_restrictions:2", 6), "bad_boosts"),
	])


func test_h6e_the_usual_limit() -> String:
	var entry := _entry(_k("legions_unpaid", {"allies": 5}), "legions_unpaid:1")
	return _compare([["boosts", entry["preview"]["boosts_available"], 2]])


func test_h6f_modifiers() -> String:
	var state := _k("sealed_granary", {"order": "indago", "stance": "studious"})
	var preview: Dictionary = _entry(state, "sealed_granary:0")["preview"]
	return _compare([
		["parts", preview["parts"], [{"source": "magery", "amount": 3},
			{"source": "order:indago", "amount": 1}, {"source": "stance:studious", "amount": 1}]],
		["dice, difficulty", [preview["base_dice"], preview["difficulty"]], [5, 2]],
		["chance", is_equal_approx(preview["options"][0]["chance"], 26.0 / 32), true],
	])


func test_h6g_stance_dice() -> String:
	var state := _k("legions_unpaid", {"stance": "aggressive"})
	return _compare([
		["Charisma", _entry(state, "legions_unpaid:1")["preview"]["base_dice"], 2],
		["Potence", _entry(state, "legions_unpaid:2")["preview"]["base_dice"], 4],
	])


func test_h6h_wary_is_only_for_assess() -> String:
	var entry := _entry(_k("reality_snaps_back"), "reality_snaps_back:2")
	return _compare([["dice", entry["preview"]["base_dice"], 3]])


# --- H7. Where, and who ---

func test_h7a_own_order() -> String:
	var rows := []
	for order: String in ["ars", "indago", "aedilis"]:
		var state := _k("test_bridge", {"order": order})
		var expected: Dictionary = state.arenas.influence.duplicate(true)
		expected[order]["player"] = 4
		_resolve(state, "test_bridge:0", 0, WIN)
		rows.append([order, state.arenas.influence, expected])
	return _compare(rows)


func test_h7b_about_a_rival() -> String:
	var event := Challenges.event(_k("colleague_dines"))
	return _compare([["place, rival", [event["place"], event["rival"]], ["ars", "vendex"]]])


func test_h7c_the_lowest_regard() -> String:
	var rows := []
	for row: Array in [
		[[1, -1, 0], [false, false, false], [1, 1, 0]],
		[[0, 0, 0], [false, false, false], [2, 0, 0]],
		[[1, -2, -2], [false, false, false], [1, 0, -2]],
		[[-1, 2, -1], [false, false, false], [1, 2, -1]],
		[[-1, 0, 1], [true, false, false], [1, 0, 1]],
	]:
		var state := _k("colleague_dines", {"regard": row[0], "finished": row[1]})
		_resolve(state, "colleague_dines:0", 0, WIN)
		rows.append([str(row[0]), _field(state, "regard"), row[2]])
	return _compare(rows)


func test_h7d_not_who_leads_the_place() -> String:
	var state := _k("koinon_price", {"koinon": [0, 5, 0, 0]})
	Challenges.act(state, "take_opportunity", "koinon_price:0", 0)
	return _compare([["Evidence", _field(state, "evidence"), [0, 1, 0]]])


func test_h7f_one_rival_for_all_effects() -> String:
	var state := _k("test_bridge")
	return _compare([
		["answer", Challenges.answer(state, "test_bridge:1", 0), OK],
		["Regard", _field(state, "regard"), [1, 2, 0]],
		["Evidence", _field(state, "evidence"), [0, 1, 0]],
		["lowest now", state.rivals.least(), "rutilis"],
	])


# --- H8. What each effect does ---

func test_h8a_gain_past_ten() -> String:
	var state := _k("vault_of_vendex", {"aether": 9})
	_resolve(state, "vault_of_vendex:2", 0, WIN)
	return _compare([["Æther", _short(state, "aether"), [[9, 8, -1, -1], [8, 10, 5, 2]]]])


func test_h8b_limits_of_an_arena() -> String:
	var high := _k("ithgar_restrictions", {"ithgar": [8, 0, 0, 0]})
	_resolve(high, "ithgar_restrictions:2", 2, WIN)
	var low := _k("ithgar_restrictions", {"ithgar": [2, 0, 0, 0]})
	_resolve(low, "ithgar_restrictions:2", 2, LOSE)
	return _compare([
		["success", _short(high, "influence", "ithgar"), [[8, 10, 6, 2]]],
		["failure", _short(low, "influence", "ithgar"), [[2, 0, -4, -2]]],
	])


func test_h8c_never_contested() -> String:
	var state := _k("legions_unpaid", {"roth": [0, 0, 0, 5]})
	Challenges.act(state, "take_opportunity", "legions_unpaid:0", 0)
	return _compare([
		["Roth", [state.arenas.of("player", "roth"), state.arenas.of("rutilis", "roth")], [4, 5]],
		["rolls", _of_kind(state, "roll"), []],
		["Regard", _field(state, "regard"), [1, -1, 0]],
	])


func test_h8d_a_busy_apprenti_is_lost() -> String:
	var state := _k("master_and_apprentice", {"prestige": 0})
	_resolve(state, "master_and_apprentice:1", 1, LOSE)
	return _compare([
		["Apprenti, busy", [state.wizard.apprenti, state.wizard.busy], [0, 0]],
		["Prestige", _short(state, "prestige"), [[0, 0, -1, 0]]],
	])


func test_h8e_both_at_ten() -> String:
	var state := _k("master_and_apprentice", {"allies": 10, "apprenti": 10})
	_resolve(state, "master_and_apprentice:0", 0, WIN)
	return _compare([
		["Allies", _short(state, "allies"), [[10, 10, 1, 0]]],
		["Apprenti", _short(state, "apprenti"), [[10, 10, 1, 0]]],
	])


func test_h8f_highest_scrutiny() -> String:
	var state := _k("vault_of_vendex", {"scrutiny": 5})
	_resolve(state, "vault_of_vendex:2", 0, LOSE)
	return _compare([["Scrutiny", _short(state, "scrutiny"), [[5, 6, 2, 1]]]])


func test_h8g_nothing_to_gain() -> String:
	var state := _k("reality_snaps_back", {"scrutiny": 0})
	return _compare([
		["answer", Challenges.answer(state, "reality_snaps_back:1", 0), OK],
		["Resources", state.wizard.resources, 1],
		["Scrutiny", _short(state, "scrutiny"), [[0, 0, -1, 0]]],
	])


func test_h8h_limits_of_regard() -> String:
	var high := _k("colleague_dines", {"regard": [3, 2, 3]})
	_resolve(high, "colleague_dines:0", 0, WIN)
	var low := _k("colleague_dines", {"regard": [-3, -3, -3]})
	_resolve(low, "colleague_dines:0", 0, LOSE)
	return _compare([
		["success", [_changes(high, "regard")[0]["who"], _short(high, "regard")], ["vendex", [[2, 3, 2, 1]]]],
		["failure", [_changes(low, "regard")[0]["who"], _short(low, "regard")], ["verum", [[-3, -3, -1, 0]]]],
	])


func test_h8i_a_clue_teaches() -> String:
	var state := _k("ocelot_contract")
	_resolve(state, "ocelot_contract:2", 0, WIN)
	var learned := _of_kind(state, "learned")
	return _compare([
		["Evidence", _field(state, "evidence"), [0, 1, 0]],
		["entries", learned.size(), 1],
		["learned", [learned[0]["who"], learned[0]["value"]], ["vendex", "actuative"]],
	])


func test_h8j_nothing_to_learn_of_a_finished_rival() -> String:
	var state := _k("colleague_dines", {"finished": [false, true, false]})
	_resolve(state, "colleague_dines:1", 0, WIN)
	return _compare([
		["Evidence", _field(state, "evidence"), [0, 1, 0]],
		["learned", _of_kind(state, "learned"), []],
		["known", _field(state, "known"), [0, 0, 0]],
	])


func test_h9d_lasting_income_adds_up() -> String:
	var state := _k("device_of_ars", {"aether_income": 2})
	_resolve(state, "device_of_ars:0", 0, WIN)
	return _compare([
		["lasting income", state.challenges.aether_income, 3],
		["Æther now", state.wizard.aether, 3],
	])


# --- H10. What is shown ---

func test_h10a_with_a_roll() -> String:
	var state := _k("legions_unpaid")
	var shown := Challenges.table(state)[0]
	var entry := _entry(state, "legions_unpaid:1")
	var preview: Dictionary = entry["preview"]
	var outcomes: Array = entry["outcomes"]
	return _compare([
		["the challenge", [shown["id"], shown["kind"], shown["place"], shown["rival"],
			shown["seasons_left"], shown["cost"]],
			["legions_unpaid", "opportunity", "roth", "", 3, {"influence": 2}]],
		["id", entry["id"], "take_opportunity"],
		["available", [entry["available"], entry["reason"], entry["missing"]], [true, "", {}]],
		["price", [entry["price"], preview["price"]], [{"influence": 2}, {"influence": 2}]],
		["parts", preview["parts"], [{"source": "charisma", "amount": 3}]],
		["boosts", preview["boosts_available"], 2],
		["options", _near_options(preview, [[3, 1.0 / 8, 0.0], [4, 5.0 / 16, 0.0], [5, 0.5, 0.0]]), ""],
		["on success", preview["on_success"], {"invest": 4, "allies": 1}],
		["on failure", preview["on_failure"], {"prestige": -1}],
		["no gives or after", entry.has("gives") or entry.has("after"), false],
		["outcomes", outcomes.size(), 3],
		["success", outcomes[0]["success"], [
			_change("player", "influence", "roth", 0, 4, 4), _change("player", "allies", "", 2, 3, 1)]],
		["success with 2", outcomes[2]["success"][1], _change("player", "allies", "", 0, 1, 1)],
		["failure", outcomes[0]["failure"], [_change("player", "prestige", "", 2, 1, -1)]],
	])


func test_h10b_without_a_roll() -> String:
	var entry := _entry(_k("legions_unpaid"), "legions_unpaid:0")
	return _compare([
		["preview", entry.has("preview"), false],
		["gives", entry["gives"], {"invest": 4}],
		["after", entry["after"], {"influence": 1, "resources": 0, "invest": 4}],
		["outcomes", entry["outcomes"], [{"success": [_change("player", "influence", "roth", 0, 4, 4)]}]],
	])


func test_h10c_cannot_be_paid_for() -> String:
	var entry := _entry(_k("legions_unpaid", {"resources": 1}), "legions_unpaid:0")
	return _compare([
		["available", [entry["available"], entry["reason"]], [false, "cannot_pay"]],
		["missing", entry["missing"], {"resources": 1}],
		["gives", entry["gives"], {"invest": 4}],
		["after", entry["after"], {"influence": 1, "resources": 0, "invest": 4}],
	])


func test_h10d_an_event() -> String:
	var event := Challenges.event(_k("colleague_dines"))
	var list: Array = event["entries"]
	var outcome: Dictionary = list[0]["outcomes"][0]
	return _compare([
		["the challenge", [event["id"], event["kind"], event["place"], event["rival"],
			event["seasons_left"], event["cost"]], ["colleague_dines", "event", "ars", "vendex", 0, {}]],
		["ids", list.map(func(entry: Dictionary) -> String: return entry["id"]),
			["answer_event", "answer_event", "decline_event"]],
		["choices", _choices(list), ["colleague_dines:0", "colleague_dines:1", ""]],
		["decline", [list[2]["available"], list[2]["reason"]], [true, ""]],
		["success", outcome["success"], [_change("vendex", "regard", "", -1, 1, 2)]],
		["failure", outcome["failure"], [_change("vendex", "regard", "", -1, -2, -1)]],
	])


func test_h10e_backlash_is_shown() -> String:
	var entry := _entry(_k("vault_of_vendex"), "vault_of_vendex:2")
	return _compare([
		["price", entry["price"], {"influence": 2, "aether": 1}],
		["boosts", entry["preview"]["boosts_available"], 2],
		["options", _near_options(entry["preview"], [[3, 1.0 / 8, 2.0 / 27],
			[4, 5.0 / 16, 19.0 / 144], [5, 0.5, 763.0 / 3888]]), ""],
	])


func test_h10f_nothing_on_the_table() -> String:
	var problems := []
	for row: Array in [[3, "none_on_table"], [0, "no_actions"]]:
		var state := Fixtures.state("K", {"actions": row[0]})
		problems.append(_compare([
			["entries", Challenges.entries(state), [{"id": "take_opportunity", "choice": "",
				"available": false, "reason": row[1], "missing": {}, "price": {}}]],
			["table", Challenges.table(state), []],
			["event", Challenges.event(state), {}],
		]))
		problems.append(_refused(state, _act(""), row[1]))
	return _first(problems)


## With every number of boosts, and again where the limits cut something off.
func test_h10g_what_is_shown_happens() -> String:
	for changes: Dictionary in [{}, {"scrutiny": 6, "prestige": 0, "allies": 9, "apprenti": 9,
			"aether": 9, "resources": 9, "regard": [3, 3, 3], "ars": [9, 0, 0, 0]}]:
		for choice: String in WORKED:
			var shown := _entry(_k(_id_of(choice), changes), choice)
			for boosts: int in shown["outcomes"].size():
				for outcome: String in shown["outcomes"][boosts]:
					var state := _k(_id_of(choice), changes)
					_resolve(state, choice, boosts, WIN if outcome == "success" else LOSE)
					if _last(state)["success"] != (outcome == "success"):
						# Too few dice for the difficulty, whatever they show.
						if shown["preview"]["options"][boosts]["chance"] == 0.0:
							continue
						return "%s with %d boosts: no %s" % [choice, boosts, outcome]
					var expected: Array = shown["outcomes"][boosts][outcome]
					var problem := _compare([["%s, %d boosts, %s" % [choice, boosts, outcome],
						_effects_logged(state, choice, boosts), expected]])
					if problem != "":
						return problem
	return ""


func test_h10h_reading_changes_nothing() -> String:
	var rows := []
	for id: String in _ids():
		var state := _k(id)
		var before := state.snapshot()
		var generator := state.rng.state
		var first := [Challenges.event(state), Challenges.table(state), Challenges.entries(state)]
		var again := first.duplicate(true)
		# What is given is a copy: spoiling it reaches neither the state nor the data.
		_spoil(first)
		rows.append_array([
			[id, state.snapshot(), before],
			[id + ", generator", state.rng.state, generator],
			[id + ", read again",
				[Challenges.event(state), Challenges.table(state), Challenges.entries(state)], again],
		])
	return _compare(rows)


## The list can be read at any step, and says why nothing in it can be done.
func test_entries_outside_their_step() -> String:
	var event := Challenges.event(_k("sealed_granary", {"actions": 0}))
	var late := _k("legions_unpaid", {"step": "stance"})
	var over := _k("sealed_granary")
	over.finish("expelled")
	return _compare([
		["no actions", _reasons(event["entries"]), ["no_actions", "no_actions", ""]],
		["at stance", _reasons(Challenges.entries(late)), ["wrong_step", "wrong_step", "wrong_step"]],
		["game over", _reasons(Challenges.event(over)["entries"]), ["game_over", "game_over", "game_over"]],
		["game over, no table", _reasons(Challenges.entries(over)), ["game_over"]],
	])


# --- H11. State and log ---

func test_h11a_the_log() -> String:
	var state := _k("legions_unpaid")
	_resolve(state, "legions_unpaid:1", 1, WIN)
	var done := _last(state)
	return _compare([
		["log", Fixtures.entries(state), [
			"actions 3 to 2 challenge:legions_unpaid", "influence 3 to 1 challenge:legions_unpaid",
			"allies 2 to 1 boost:legions_unpaid", "roll challenge:legions_unpaid",
			"influence roth 0 to 4 challenge:legions_unpaid", "allies 1 to 2 challenge:legions_unpaid",
			"challenge_done challenge:legions_unpaid"]],
		["done", [done["who"], done["challenge"], done["approach"], done["success"]],
			["player", "legions_unpaid", 1, true]],
	])


func test_h11b_declined_and_drawn() -> String:
	var declined := _k("sealed_granary")
	Challenges.decline(declined)
	var drawn := _about_to_draw("legions_unpaid")
	Challenges.begin(drawn)
	return _compare([
		["declined", Fixtures.entries(declined), ["challenge_declined challenge:sealed_granary"]],
		["declined, fields", [_last(declined)["who"], _last(declined)["challenge"]],
			["player", "sealed_granary"]],
		["drawn", Fixtures.entries(drawn), ["challenge_drawn challenge:legions_unpaid"]],
		["drawn, fields", [_last(drawn)["who"], _last(drawn)["challenge"]], ["player", "legions_unpaid"]],
	])


func test_h11c_a_failure_without_effects() -> String:
	var state := _k("alisei_ledger")
	_resolve(state, "alisei_ledger:1", 0, LOSE)
	return _compare([
		["log", Fixtures.entries(state), [
			"actions 3 to 2 challenge:alisei_ledger", "influence 3 to 2 challenge:alisei_ledger",
			"roll challenge:alisei_ledger", "challenge_done challenge:alisei_ledger"]],
		["success", _last(state)["success"], false],
	])


# --- Every approach, both ways ---

func test_h12_every_approach_both_ways() -> String:
	var resolved := 0
	for choice: String in WORKED:
		var row: Array = WORKED[choice]
		var id := _id_of(choice)
		var number := choice.get_slice(":", 1).to_int()
		var approach: Dictionary = _challenge(id)["approaches"][number]
		for success: bool in [true, false]:
			var expected: Variant = row[2 if success else 3]
			if expected == null:
				continue
			var state := _k(id)
			var before := _numbers(state)
			_resolve(state, choice, 2 if choice == "ithgar_restrictions:2" else 0, WIN if success else LOSE)
			var wanted := {"actions": 2}
			wanted.merge(expected)
			var done := _last(state)
			var problem := _compare([
				["the roll", [approach["trait"], approach["difficulty"]], row.slice(0, 2)],
				["changed", _changed(state, before), wanted],
				["done", [done["kind"], done["approach"], done["success"]], ["challenge_done", number, success]],
				["gone", [state.challenges.event, state.challenges.table], ["", []]],
				["step over", state.step_over, _challenge(id)["kind"] == "event"],
				["text", approach["success_text" if success else "failure_text"] != "", true],
			])
			if problem != "":
				return "%s, success %s: %s" % [choice, success, problem]
			resolved += 1
	return _compare([["resolutions", resolved, 56]])


func test_h14_no_approach_is_left_out() -> String:
	var found := []
	for challenge: Dictionary in _file():
		for number: int in challenge["approaches"].size():
			found.append("%s:%d" % [challenge["id"], number])
	return _compare([["approaches", found, WORKED.keys()]])


# --- D4 and D5. Data alone ---

func test_d4e_difficulties_as_floats() -> String:
	var text := JSON.stringify(_file(), "", false)
	var floats := 0
	for difficulty in 6:
		floats += text.count('"difficulty":%d.0' % difficulty)
	var data := Fixtures.data({"challenges": text})
	var rows := [["written as floats", floats, 30], ["faults", data.faults, []]]
	for id: String in _ids():
		rows.append([id, _shown(_k(id, {"data": data})), _shown(_k(id))])
	return _compare(rows)


func test_d5a_loads() -> String:
	var data := _bridge_data()
	return _compare([
		["faults", data.faults, []],
		["challenges", data.challenges.size(), 13],
		["title", Names.fill(data.names, data.challenges[12]["title"]), "The Bridge at Roth"],
	])


func test_d5b_is_drawn() -> String:
	var state := _about_to_draw("test_bridge")
	Challenges.begin(state)
	var event := Challenges.event(state)
	return _compare([
		["waits", state.challenges.event, "test_bridge"],
		["still at diplomacy", [state.step, state.step_over], ["diplomacy", false]],
		["table", state.challenges.table, []],
		["place, rival", [event["place"], event["rival"]], ["ars", ""]],
	])


func test_d5c_is_shown() -> String:
	var entry := _entry(_k("test_bridge"), "test_bridge:0")
	var preview: Dictionary = entry["preview"]
	return _compare([
		["price", entry["price"], {"influence": 1}],
		["dice, difficulty", [preview["base_dice"], preview["difficulty"]], [3, 1]],
		["boosts", preview["boosts_available"], 1],
		["options", _near_options(preview, [[3, 7.0 / 8, 0.0], [4, 15.0 / 16, 0.0]]), ""],
	])


func test_d5d_both_ways() -> String:
	var won := _k("test_bridge")
	var before := _numbers(won)
	_resolve(won, "test_bridge:0", 0, WIN)
	var lost := _k("test_bridge")
	_resolve(lost, "test_bridge:0", 0, LOSE)
	return _compare([
		["success", _changed(won, before), {"actions": 2, "influence": 2, "ars": 4}],
		["failure", _changed(lost, before), {"actions": 2, "influence": 2, "ars": 0}],
		["the loss", _short(lost, "influence", "ars"), [[2, 0, -3, -2]]],
	])


func test_d5e_without_a_roll() -> String:
	var state := _k("test_bridge")
	var before := _numbers(state)
	return _compare([
		["answer", Challenges.answer(state, "test_bridge:1", 0), OK],
		["changed", _changed(state, before), {
			"actions": 2, "influence": 2, "resources": 0, "regard": 2, "evidence": 1}],
		["known", state.rivals.public_part(state)[1]["agenda_kind"], "actuative"],
	])


func test_d5f_only_data_was_added() -> String:
	var before := _hashes(SCRIPTS_PATH)
	var problem := _first([test_d5a_loads(), test_d5b_is_drawn(), test_d5c_is_shown(),
		test_d5d_both_ways(), test_d5e_without_a_roll()])
	var named := []
	for path: String in before:
		if path.ends_with(".gd") and FileAccess.get_file_as_string(path).contains(BRIDGE["id"]):
			named.append(path)
	return _first([problem, _compare([
		["scripts were found", before.has(SCRIPTS_PATH + "/sim/challenges.gd"), true],
		["scripts", _hashes(SCRIPTS_PATH), before],
		["scripts that name it", named, []],
	])])


# --- scrutiny-and-tribunals.md ---

func test_scrutiny_b3b_v3d_failure_with_backlash() -> String:
	var state := _granary()
	_resolve_dice(state, "sealed_granary:0", 0, [1, 1, 5])
	return _compare([
		["log", Fixtures.entries(state), [
			"actions 3 to 2 challenge:sealed_granary", "aether 4 to 3 challenge:sealed_granary",
			"roll challenge:sealed_granary", "scrutiny 2 to 3 backlash",
			"scrutiny 3 to 4 challenge:sealed_granary", "challenge_done challenge:sealed_granary"]],
		["success", _last(state)["success"], false],
	])


## Also the path of section 8.1 of rules-code.md, from call 8 on.
func test_scrutiny_b3c_success_with_backlash() -> String:
	var state := _granary()
	_resolve_dice(state, "sealed_granary:0", 1, [1, 1, 5, 6])
	return _compare([
		["log", Fixtures.entries(state), [
			"actions 3 to 2 challenge:sealed_granary", "aether 4 to 3 challenge:sealed_granary",
			"aether 3 to 2 boost:sealed_granary", "roll challenge:sealed_granary",
			"scrutiny 2 to 3 backlash", "prestige 2 to 3 challenge:sealed_granary",
			"influence kem 0 to 2 challenge:sealed_granary", "challenge_done challenge:sealed_granary"]],
		["done", [_last(state)["approach"], _last(state)["success"]], [0, true]],
		["at delegate", Fixtures.at(state, "delegate"), true],
	])


func test_scrutiny_b3d_held_to_six() -> String:
	var state := Fixtures.state("T", {"step": "actions", "scrutiny": 4, "table": ["vault_of_vendex"]})
	_resolve_dice(state, "vault_of_vendex:2", 0, [1, 1, 2])
	return _compare([["Scrutiny", _short(state, "scrutiny"), [[4, 5, 1, 1], [5, 6, 2, 1]]]])


func test_scrutiny_b3e_backlash_at_six() -> String:
	return _forgiving(6, [[6, 6, 1, 0], [6, 5, -1, -1]])


func test_scrutiny_b3f_backlash_at_zero() -> String:
	return _forgiving(0, [[0, 1, 1, 1], [1, 0, -1, -1]])


func test_scrutiny_b4c_b4d_chance_of_backlash() -> String:
	var state := Fixtures.state("T", {"step": "actions", "table": ["vault_of_vendex"]})
	var magery: Dictionary = _entry(state, "vault_of_vendex:2")["preview"]
	var foresight: Dictionary = _entry(state, "vault_of_vendex:1")["preview"]
	return _compare([
		["B4c", _near_options(magery, [[3, 1.0 / 8, 2.0 / 27], [4, 5.0 / 16, 19.0 / 144],
			[5, 0.5, 763.0 / 3888]]), ""],
		["B4d", foresight["options"].map(
				func(option: Dictionary) -> float: return option["backlash_chance"]), [0.0, 0.0]],
	])


# --- arenas-and-influence.md ---

func test_arenas_r2c_two_kinds_of_influence() -> String:
	var state := Fixtures.state("G", {"table": ["legions_unpaid"]})
	var before := _numbers(state)
	Challenges.act(state, "take_opportunity", "legions_unpaid:0", 0)
	return _compare([["changed", _changed(state, before),
		{"influence": 1, "resources": 0, "roth": 4, "actions": 2}]])


func test_arenas_r5a_direct_change() -> String:
	var state := Fixtures.state("G", {"roth": [0, 0, 0, 5], "table": ["legions_unpaid"]})
	Challenges.act(state, "take_opportunity", "legions_unpaid:0", 0)
	return _compare([
		["Roth", state.arenas.influence["roth"], {"player": 4, "verum": 0, "vendex": 0, "rutilis": 5}],
		["rolls", _of_kind(state, "roll"), []],
		["Regard of rutilis", state.rivals.of("rutilis")["regard"], 0],
	])


func test_arenas_r5b_the_king() -> String:
	var rows := []
	for row: Array in [[WIN, 8], [LOSE, 0]]:
		var state := Fixtures.state("G", {"ithgar": [2, 0, 0, 6], "table": ["ithgar_restrictions"]})
		_resolve(state, "ithgar_restrictions:2", 2, row[0])
		rows.append_array([
			["Ithgar", [state.arenas.of("player", "ithgar"), state.arenas.of("rutilis", "ithgar")], [row[1], 6]],
			["rolls", _of_kind(state, "roll").size(), 1],
			["Regard", _field(state, "regard"), [1, -1, 0]],
		])
	return _compare(rows)


func test_arenas_r7h_leading_the_ocelots() -> String:
	var rows := []
	for row: Array in [
		[3, [{"source": "potence", "amount": 3}, {"source": "arena:ocelots", "amount": 1}], 4, 11.0 / 16],
		[2, [{"source": "potence", "amount": 3}], 3, 0.5],
	]:
		var state := Fixtures.state("G", {"step": "diplomacy", "event": "sealed_granary",
			"ocelots": [row[0], 0, 0, 0]})
		var preview: Dictionary = _entry(state, "sealed_granary:1")["preview"]
		rows.append_array([
			["parts", preview["parts"], row[1]],
			["dice, difficulty", [preview["base_dice"], preview["difficulty"]], [row[2], 2]],
			["chance", is_equal_approx(preview["options"][0]["chance"], row[3]), true],
			["boosts", preview["boosts_available"], 2],
		])
	return _compare(rows)


func test_arenas_r8f_a_lead_helps_the_next_roll() -> String:
	var state := Fixtures.state("G", {"step": "diplomacy", "event": "ocelot_contract",
		"ocelots": [2, 0, 0, 0]})
	var problem := _play(state, "ocelot_contract:1", 0, {"success": true})
	if problem != "":
		return problem
	return _compare([
		["dice of that roll", _of_kind(state, "roll")[0]["result"]["dice"].size(), 3],
		["Ocelots", state.arenas.of("player", "ocelots"), 5],
		["dice of the next", Rolls.preview(state, "potence", {"difficulty": 2})["base_dice"], 4],
	])


# --- Refusals ---

## Every reason of every command, and which comes first. _refused() compares the
## snapshot, the generator and both logs.
func test_every_refusal_changes_nothing() -> String:
	var answer := func(choice: String, boosts: int = 0) -> Callable:
		return Challenges.answer.bind(choice, boosts)
	var other := func(state: GameState) -> Dictionary:
		return Challenges.act(state, "gather", "legions_unpaid:0", 0)
	var granary := "sealed_granary"
	var legions := "legions_unpaid"
	var rows := [
		# answer
		["", {"step": "diplomacy"}, answer.call("sealed_granary:0"), "wrong_step"],
		["", {"step": "diplomacy"}, answer.call(""), "wrong_step"],
		[granary, {"step": "delegate"}, answer.call("sealed_granary:0"), "wrong_step"],
		[granary, {"actions": 0}, answer.call("nothing"), "unknown"],
		[granary, {}, answer.call(""), "unknown"],
		[granary, {}, answer.call("sealed_granary"), "unknown"],
		[granary, {}, answer.call("sealed_granary:00"), "unknown"],
		[granary, {"actions": 0, "aether": 0}, answer.call("sealed_granary:0"), "no_actions"],
		[granary, {"aether": 0}, answer.call("sealed_granary:0", 9), "cannot_pay"],
		[granary, {}, answer.call("sealed_granary:0", 3), "bad_boosts"],
		[granary, {}, answer.call("sealed_granary:0", -1), "bad_boosts"],
		["reality_snaps_back", {}, answer.call("reality_snaps_back:1", 1), "bad_boosts"],
		# decline
		["", {"step": "diplomacy"}, Challenges.decline, "wrong_step"],
		[granary, {"step": "actions"}, Challenges.decline, "wrong_step"],
		[legions, {"step": "diplomacy"}, Challenges.decline, "wrong_step"],
		# act
		[legions, {}, other, "unknown"],
		[legions, {"step": "stance"}, other, "wrong_step"],
		[legions, {}, _act(""), "unknown"],
		[legions, {}, _act("koinon_price:0"), "unknown"],
		[legions, {"actions": 0}, _act("legions_unpaid:3"), "unknown"],
		[legions, {"actions": 0, "influence": 0}, _act("legions_unpaid:0"), "no_actions"],
		[legions, {"influence": 1}, _act("legions_unpaid:0", 4), "cannot_pay"],
		[legions, {}, _act("legions_unpaid:1", 3), "bad_boosts"],
		[legions, {}, _act("legions_unpaid:1", -1), "bad_boosts"],
		["", {}, _act("legions_unpaid:0"), "unknown"],
		["", {}, _act(""), "none_on_table"],
		[granary, {"step": "actions"}, _act("sealed_granary:0"), "unknown"],
	]
	for i in rows.size():
		var row: Array = rows[i]
		var state := Fixtures.state("K", row[1]) if row[0] == "" else _k(row[0], row[1])
		var problem := _refused(state, row[2], row[3])
		if problem != "":
			return "row %d: %s" % [i, problem]
	# After the end, and once the step is over.
	for id: String in ["", granary, legions]:
		var over := Fixtures.state("K") if id == "" else _k(id)
		over.finish("expelled")
		var done := Fixtures.state("K") if id == "" else _k(id)
		done.step_over = true
		for command: Callable in [answer.call("sealed_granary:0"), Challenges.decline,
				_act("legions_unpaid:0"), _act(""), other]:
			var problem := _first([_refused(over, command, "game_over"), _refused(done, command, "wrong_step")])
			if problem != "":
				return "'%s': %s" % [id, problem]
	return ""


# --- Helpers ---

## "K with" a challenge, which waits or is on the table. The bridge brings its data.
func _k(id: String, changes: Dictionary = {}) -> GameState:
	var all := {"data": _bridge_data()} if id == BRIDGE["id"] else {}
	if id == BRIDGE["id"] or _challenge(id)["kind"] == "event":
		all["event"] = id
	else:
		all["table"] = [id]
	all.merge(changes, true)
	return Fixtures.state("K", all)


## K at the start of step `diplomacy`, with only that challenge left.
func _about_to_draw(id: String, changes: Dictionary = {}) -> GameState:
	var drawn := _ids()
	var all := {"step": "diplomacy"}
	if id == BRIDGE["id"]:
		all["data"] = _bridge_data()
	drawn.erase(id)
	all["challenges_drawn"] = drawn
	all.merge(changes, true)
	return Fixtures.state("K", all)


## T at `diplomacy` with the event of B3b and B3c.
func _granary() -> GameState:
	return Fixtures.state("T", {"step": "diplomacy", "scrutiny": 2, "event": "sealed_granary"})


## B3e and B3f. A made-up Magery approach that lowers Scrutiny.
func _forgiving(scrutiny: int, expected: Array) -> String:
	var made := BRIDGE.duplicate(true)
	made["cost"] = {}
	made["approaches"][0].merge({"trait": "magery", "difficulty": 2, "success": {"scrutiny": -1}}, true)
	var state := Fixtures.state("T", {"step": "diplomacy", "scrutiny": scrutiny,
		"event": made["id"], "data": _data_of(_file() + [made])})
	_resolve_dice(state, "test_bridge:0", 1, [1, 1, 5, 6])
	return _compare([
		["Scrutiny", _short(state, "scrutiny"), expected],
		["success", _last(state)["success"], true],
	])


func _bridge_data() -> GameData:
	if _with_bridge == null:
		_with_bridge = _data_of(_file() + [BRIDGE])
	return _with_bridge


func _data_of(challenges: Array) -> GameData:
	return Fixtures.data({"challenges": JSON.stringify(challenges, "", false)})


## The shipped file as it is, read afresh.
func _file() -> Array:
	return JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))


func _ids() -> Array:
	return Fixtures.data().challenges.map(func(challenge: Dictionary) -> String: return challenge["id"])


func _challenge(id: String) -> Dictionary:
	for challenge: Dictionary in Fixtures.data().challenges:
		if challenge["id"] == id:
			return challenge
	return {}


func _generator(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _id_of(choice: String) -> String:
	return choice.get_slice(":", 0)


func _shown(state: GameState) -> Array:
	return [Challenges.event(state), Challenges.table(state)]


func _entry(state: GameState, choice: String) -> Dictionary:
	for entry: Dictionary in Challenges.event(state).get("entries", []) + Challenges.entries(state):
		if entry["choice"] == choice:
			return entry
	return {}


func _choices(list: Array) -> Array:
	return list.map(func(entry: Dictionary) -> String: return entry["choice"])


func _reasons(list: Array) -> Array:
	return list.map(func(entry: Dictionary) -> String: return entry["reason"])


## Resolves with every die showing one face.
func _resolve(state: GameState, choice: String, boosts: int, face: int) -> void:
	var preview: Dictionary = _entry(state, choice).get("preview", {})
	_settle(state, choice, {} if preview.is_empty() else Fixtures.all_of(preview, boosts, face))


func _resolve_dice(state: GameState, choice: String, boosts: int, dice: Array) -> void:
	_settle(state, choice, Fixtures.given(_entry(state, choice)["preview"], boosts, dice))


func _settle(state: GameState, choice: String, result: Dictionary) -> void:
	if state.challenges.event != "":
		Challenges.resolve(state, _id_of(choice), choice.get_slice(":", 1).to_int(), result)
	else:
		Challenges.apply(state, "take_opportunity", choice, result)


## Sends the command itself, with the first seed that gives the wanted result.
func _play(state: GameState, choice: String, boosts: int, wanted: Dictionary) -> String:
	var found: int = FindSeed.find(_entry(state, choice)["preview"], boosts, wanted)
	if found == 0:
		return "no seed for %s" % choice
	state.rng.seed = found
	var answer := (Challenges.answer(state, choice, boosts) if state.challenges.event != ""
			else Challenges.act(state, "take_opportunity", choice, boosts))
	return _compare([
		["answer", answer, OK],
		["success", _last(state)["success"], wanted["success"]],
	])


func _act(choice: String, boosts: int = 0) -> Callable:
	return Challenges.act.bind("take_opportunity", choice, boosts)


func _refused(state: GameState, command: Callable, reason: String) -> String:
	var before := state.snapshot()
	var generator := state.rng.state
	var public := state.game_log.public_entries()
	var secret := state.game_log.secret_entries()
	var over := state.step_over
	return _compare([
		["answer", command.call(state), {"ok": false, "reason": reason}],
		["state", state.snapshot(), before],
		["generator", state.rng.state, generator],
		["log", state.game_log.public_entries(), public],
		["secret log", state.game_log.secret_entries(), secret],
		["step over", state.step_over, over],
	])


## Every number a challenge could reach, by name. An arena's id is the player's
## Influence there; `regard` and `evidence` are those of vendex.
func _numbers(state: GameState) -> Dictionary:
	var numbers := {
		"actions": state.actions_left,
		"influence": state.influence,
		"scrutiny": state.scrutiny.value,
		"aether_income": state.challenges.aether_income,
		"agenda_steps": state.agenda.steps,
		"busy": state.wizard.busy,
	}
	for id: String in Wizard.TRAITS + Wizard.BACKGROUNDS:
		numbers[id] = state.wizard.get(id)
	for arena in Balance.ARENAS:
		for magus in Arenas.magi():
			numbers[arena if magus == "player" else magus + " in " + arena] = state.arenas.of(magus, arena)
	for record in state.rivals.records:
		for field: String in ["regard", "evidence", "plan"]:
			numbers[field if record["id"] == "vendex" else "%s of %s" % [field, record["id"]]] = record[field]
	return numbers


## The numbers that are not what they were, as they are now.
func _changed(state: GameState, before: Dictionary) -> Dictionary:
	var now := _numbers(state)
	var changed := {}
	for id: String in now:
		if now[id] != before[id]:
			changed[id] = now[id]
	return changed


func _field(state: GameState, field: String) -> Array:
	return state.rivals.records.map(func(record: Dictionary) -> int: return record[field])


func _of_kind(state: GameState, kind: String) -> Array:
	return state.game_log.public_entries().filter(
			func(entry: Dictionary) -> bool: return entry["kind"] == kind)


func _last(state: GameState) -> Dictionary:
	return state.game_log.public_entries()[-1]


func _changes(state: GameState, what: String, where: String = "") -> Array:
	return _of_kind(state, "change").filter(func(entry: Dictionary) -> bool:
		return entry["what"] == what and entry["where"] == where)


## The changes of one number, each as [before, after, due, amount].
func _short(state: GameState, what: String, where: String = "") -> Array:
	return _changes(state, what, where).map(func(entry: Dictionary) -> Array:
		return [entry["before"], entry["after"], entry["due"], entry["amount"]])


func _change(who: String, what: String, where: String, before: int, after: int, due: int) -> Dictionary:
	return {"who": who, "what": what, "where": where, "before": before, "after": after,
		"amount": after - before, "due": due}


## The logged changes after the action, the price and the boosts, without Backlash and
## without a fall of `busy`, in the form of `outcomes`.
func _effects_logged(state: GameState, choice: String, boosts: int) -> Array:
	var challenge := _challenge(_id_of(choice))
	var own: Dictionary = challenge["approaches"][choice.get_slice(":", 1).to_int()]["cost"]
	var first: int = 1 + challenge["cost"].size() + own.size() + (1 if boosts > 0 else 0)
	var found := []
	for entry: Dictionary in _of_kind(state, "change").slice(first):
		if entry["why"] == "backlash" or entry["what"] == "busy":
			continue
		var change := {}
		for field in CHANGE_FIELDS:
			change[field] = entry[field]
		found.append(change)
	return found


## Compares the options of a preview with rows of [dice, chance, chance of Backlash].
func _near_options(preview: Dictionary, expected: Array) -> String:
	var options: Array = preview["options"]
	if options.size() != expected.size():
		return "%d options" % options.size()
	for i in expected.size():
		var option: Dictionary = options[i]
		if (option["dice"] != expected[i][0] or absf(option["chance"] - expected[i][1]) > 0.000001
				or absf(option["backlash_chance"] - expected[i][2]) > 0.000001):
			return "option %d is %s" % [i, option]
	return ""


## Empties everything in it, from the inside out.
func _spoil(value: Variant) -> void:
	if value is Dictionary:
		for key: Variant in value:
			_spoil(value[key])
		value.clear()
	elif value is Array:
		for item: Variant in value:
			_spoil(item)
		value.clear()


## Path to hash of every file below a folder.
func _hashes(folder: String) -> Dictionary:
	var found := {}
	for file in DirAccess.get_files_at(folder):
		found[folder + "/" + file] = FileAccess.get_sha256(folder + "/" + file)
	for inner in DirAccess.get_directories_at(folder):
		found.merge(_hashes(folder + "/" + inner))
	return found


func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""


## Each row is [what, found, expected].
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""
